#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include "_glmm_links.h"
#include "_glmm_engine.h"
#include <limits>
#include <string>
#include <optional>
#include <stdexcept>
#include <memory>
#include <map>
#include <vector>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif
using namespace glmm;

namespace {

// v1.1.0-TODO-265 follow-up (owner 2026-11-24): coarse-to-fine quadrature. With more than this
// many Gauss-Hermite nodes (the KK CLMM classes pass 60, v1.0.6-TODO-13), the variance multistart
// runs on a 20-node objective and only its winner is refit on the requested rule, warm-started.
// The likelihood and gradient cost are linear in the node count, so the multistart costs a
// third; the reported fit (estimate, gradient test, SE) is the requested rule's optimum.
constexpr int kClmmCoarseNGH = 20;
// The R acceptance threshold (InferenceAbstractKKOrdinalCLMM's clmm_gradient_accept). A fit whose
// projected gradient is already below it is not polished and counts as converged, so a fit never
// pays for both the kernel polish and the R Newton retry.
constexpr double kClmmAcceptGradient = 1e-4;

// Ordinal model with thresholds
template <typename Link>
class OrdinalLikelihood {
    int K;
public:
    OrdinalLikelihood(int K_) : K(K_) {}

    int n_model_params() const { return K - 1; }

    // Precompute all K-1 cumulative thresholds from par once per optimizer step.
    // alpha[0] = par[0]; alpha[k] = alpha[k-1] + exp(par[k]) for k >= 1.
    void fill_alpha(const Eigen::VectorXd& par, double* alpha) const {
        if (K <= 1) return;
        alpha[0] = par[0];
        for (int k = 1; k < K - 1; ++k)
            alpha[k] = alpha[k - 1] + std::exp(par[k]);
    }

    // O(1) lookup into precomputed alpha buffer — no exp calls.
    inline void get_alpha_bounds(const double* alpha, int y_ir, double& alpha_lo, double& alpha_up) const {
        alpha_lo = (y_ir <= 1) ? 0.0 : alpha[y_ir - 2];
        alpha_up = (y_ir >= K) ? 0.0 : alpha[y_ir - 1];
    }

    double log_prob(double y_val, double eta, const double* alpha) const {
        int y_ir = static_cast<int>(y_val);
        double alpha_lo, alpha_up;
        get_alpha_bounds(alpha, y_ir, alpha_lo, alpha_up);
        double F_up = (y_ir >= K) ? 1.0 : Link::cdf(alpha_up - eta);
        double F_lo = (y_ir <= 1) ? 0.0 : Link::cdf(alpha_lo - eta);
        return std::log(std::max(1e-15, F_up - F_lo));
    }

    // v1.0.7-TODO-177: for the adaptive rule on groups larger than 2 (glmm::GLMMObjective::adaptive_group_ll()). With
    // x = alpha_up - eta, z = alpha_lo - eta and P = F(x) - F(z): l = log P and its eta-derivatives
    // l1 = P1 / P, l2 = P2 / P - l1^2, l3 = P3 / P - 3 l1 P2 / P + 2 l1^3, P1 = -(f(x) - f(z)), P2 = f'(x) - f'(z),
    // P3 = -(f''(x) - f''(z)); and the threshold-parameter derivatives of l, l1, l2 through the two cuts
    // (d alpha_k / d par_j = 1 for j = 0, alpha_j - alpha_{j-1} for 1 <= j <= k). f'' is a central difference of the
    // link's f' (it enters only the scale terms of the adaptive gradient).
    // The adaptive rule needs a strictly log-concave group posterior, so a unique mode and a smooth centre: true for the
    // logit, probit and cloglog cumulative links, not for cauchit, whose heavy tails make l'' positive in places
    // (measured: adaptive gradient off by up to 3.6 against central differences). Cauchit keeps the plain rule.
    bool adaptive_ok() const { return !std::is_same<Link, CauchitLink>::value; }

    void adaptive_row(double y_val, double eta, const double* alpha, double& l, double& l1, double& l2, double& l3,
                      Eigen::VectorXd& d_l, Eigen::VectorXd& d_l1, Eigen::VectorXd& d_l2) const {
        const int y_ir = static_cast<int>(y_val);
        const int na = K - 1;
        const bool hA = y_ir < K, hB = y_ir > 1;
        auto f2 = [](double v) { const double h = 1e-5 * std::max(1.0, std::abs(v)); return (Link::deriv_pdf(v + h) - Link::deriv_pdf(v - h)) / (2.0 * h); };
        double P = 0.0, P1 = 0.0, P2 = 0.0, P3 = 0.0;
        double PA = 0.0, P1A = 0.0, P2A = 0.0, PB = 0.0, P1B = 0.0, P2B = 0.0;
        if (hA) {
            const double x = alpha[y_ir - 1] - eta, F = Link::cdf(x), f = Link::pdf_from_cdf(x, F), fp = Link::deriv_pdf(x), fpp = f2(x);
            P += F; P1 -= f; P2 += fp; P3 -= fpp;
            PA = f; P1A = -fp; P2A = fpp;
        } else {
            P += 1.0;
        }
        if (hB) {
            const double z = alpha[y_ir - 2] - eta, F = Link::cdf(z), f = Link::pdf_from_cdf(z, F), fp = Link::deriv_pdf(z), fpp = f2(z);
            P -= F; P1 += f; P2 -= fp; P3 += fpp;
            PB = -f; P1B = fp; P2B = -fpp;
        }
        P = std::max(P, 1e-15);
        l = std::log(P);
        l1 = P1 / P;
        const double r2 = P2 / P;
        l2 = r2 - l1 * l1;
        l3 = P3 / P - 3.0 * l1 * r2 + 2.0 * l1 * l1 * l1;
        auto cut = [&](double Pc, double P1c, double P2c, double& dlc, double& dl1c, double& dl2c) {
            dlc = Pc / P;
            dl1c = P1c / P - P1 * Pc / (P * P);
            dl2c = P2c / P - P2 * Pc / (P * P) - 2.0 * l1 * dl1c;
        };
        double lA = 0, l1A = 0, l2A = 0, lB = 0, l1B = 0, l2B = 0;
        if (hA) cut(PA, P1A, P2A, lA, l1A, l2A);
        if (hB) cut(PB, P1B, P2B, lB, l1B, l2B);
        d_l.setZero(na); d_l1.setZero(na); d_l2.setZero(na);
        for (int j = 0; j < na; ++j) {
            const double dj = (j == 0) ? 1.0 : alpha[j] - alpha[j - 1];
            const double dA = (hA && j <= y_ir - 1) ? dj : 0.0;
            const double dB = (hB && j <= y_ir - 2) ? dj : 0.0;
            d_l[j] = lA * dA + lB * dB;
            d_l1[j] = l1A * dA + l1B * dB;
            d_l2[j] = l2A * dA + l2B * dB;
        }
    }

    double log_prob_derivs(double y_val, double eta, const double* alpha, double& de, Eigen::VectorXd& dp) const {
        int y_ir = static_cast<int>(y_val);
        int na = K - 1;

        double alpha_lo, alpha_up;
        get_alpha_bounds(alpha, y_ir, alpha_lo, alpha_up);

        double F_up = (y_ir >= K) ? 1.0 : Link::cdf(alpha_up - eta);
        double F_lo = (y_ir <= 1) ? 0.0 : Link::cdf(alpha_lo - eta);
        double prob = std::max(1e-15, F_up - F_lo);
        double lp = std::log(prob);

        // pdf_from_cdf avoids re-calling cdf() inside pdf() — F_up/F_lo already computed.
        const double g_up = (y_ir >= K) ? 0.0 : Link::pdf_from_cdf(alpha_up - eta, F_up) / prob;
        const double g_lo = (y_ir <= 1) ? 0.0 : Link::pdf_from_cdf(alpha_lo - eta, F_lo) / prob;

        dp.setZero(na);
        de = -(g_up - g_lo);
        if (na > 0) dp[0] = g_up - g_lo;

        if (y_ir <= 1) return lp;

        // alpha diffs replace exp(par[j]) — no exp calls here.
        const int lower_idx = y_ir - 2;
        const double base_suffix = (y_ir >= K) ? -g_lo : (g_up - g_lo);
        for (int j = 1; j <= lower_idx; ++j)
            dp[j] = base_suffix * (alpha[j] - alpha[j - 1]);
        if (y_ir < K) {
            const int upper_idx = y_ir - 1;
            dp[upper_idx] = g_up * (alpha[upper_idx] - alpha[upper_idx - 1]);
        }
        return lp;
    }
};

template <typename Link>
edi::ResultMap run_fast_ordinal_clmm(const GLMMData& dat, int K, int j_T, bool estimate_only, int maxit, double eps_g,
                           const Eigen::Ref<const Eigen::VectorXd>& start_full, const std::string& optimization_alg,
                           const FixedParamSpec& fixed_spec,
                           const Eigen::MatrixXd* info_start_ptr = nullptr,
                           bool variance_multistart = true,
                           const GLMMData* coarse_dat = nullptr,
                           bool has_warm_start = false) {
    OrdinalLikelihood<Link> model(K);
    GLMMObjective<OrdinalLikelihood<Link>> obj(dat, model);

    Eigen::VectorXd par = start_full;
    double neg_ll = std::numeric_limits<double>::quiet_NaN();
    bool converged = false;
    int niter = maxit;
    bool hit_iteration_cap = false;
    double gradient_norm = std::numeric_limits<double>::quiet_NaN();
    double lbfgs_gradient_norm = std::numeric_limits<double>::quiet_NaN();
    double tau_score = std::numeric_limits<double>::quiet_NaN();
    bool newton_polish_attempted = false;
    bool newton_polish_accepted = false;
    int newton_polish_iterations = 0;
    bool log_sigma_is_fixed = false;
    Eigen::VectorXd nll_gradient = Eigen::VectorXd::Constant(par.size(), std::numeric_limits<double>::quiet_NaN());

    try {
        const int total = par.size();
        for (int ii = 0; ii < fixed_spec.fixed_idx.size(); ++ii)
            if (fixed_spec.fixed_idx[ii] == total - 1) log_sigma_is_fixed = true;
        std::vector<Eigen::VectorXd> starts{apply_fixed_values(par, fixed_spec)};
        // v1.1.0-TODO-265: variance_multistart = false runs only the supplied start. The R
        // Newton retry (clmm_accept_fit) uses it to polish an L-BFGS multistart winner from
        // that point; rerunning Newton from four far log-sigma values was ~95% of the retry.
        const bool at_warm_optimum = has_warm_start && glmm::warm_start_at_interior_optimum(
            obj, starts.front(), fixed_spec, std::max(kClmmAcceptGradient, eps_g), false);
        if (!log_sigma_is_fixed && variance_multistart && !at_warm_optimum) {
            for (double z : std::vector<double>{-1.0, 0.0, 1.0, -dat.max_abs_log_sigma}) {
                bool duplicate = false;
                for (const auto& existing : starts)
                    if (std::abs(existing[total - 1] - z) < 1e-12) duplicate = true;
                if (!duplicate) {
                    Eigen::VectorXd candidate = par;
                    candidate[total - 1] = z;
                    starts.push_back(apply_fixed_values(candidate, fixed_spec));
                }
            }
        }

        // Coarse-to-fine (kClmmCoarseNGH): run the starts on the coarse objective, then refit on the
        // requested rule from the coarse endpoint that is best under the requested rule (one
        // evaluation each, so a mode the coarse rule misranks is not chosen). When that endpoint
        // sits at the sigma -> 0 boundary far from stationary (the loose-eps_g guard below), every
        // coarse endpoint is refit instead, so the guard sees all of them.
        int coarse_niter = 0;
        const bool lbfgs_requested = normalize_optimizer_algorithm(optimization_alg, "lbfgs", false) == "lbfgs";
        if (coarse_dat != nullptr && lbfgs_requested && !at_warm_optimum) {
            GLMMObjective<OrdinalLikelihood<Link>> coarse_obj(*coarse_dat, model);
            std::vector<LikelihoodFitResult> coarse_fits;
            for (const auto& start_candidate : starts) {
                LikelihoodFitResult fit = optimize_fixed_likelihood(
                    coarse_obj, start_candidate, fixed_spec, maxit, eps_g,
                    optimization_alg, "lbfgs", 0, info_start_ptr);
                if (std::isfinite(fit.value) && fit.params.allFinite()) coarse_fits.push_back(fit);
            }
            int best_i = -1;
            double best_fine = std::numeric_limits<double>::infinity();
            Eigen::VectorXd g_tmp(total);
            for (int ii = 0; ii < (int)coarse_fits.size(); ++ii) {
                const double v = obj(coarse_fits[ii].params, g_tmp);
                if (std::isfinite(v) && v < best_fine) { best_fine = v; best_i = ii; }
            }
            if (best_i >= 0) {
                const LikelihoodFitResult& cb = coarse_fits[best_i];
                const bool boundary_guard = !log_sigma_is_fixed && cb.params[total - 1] <= -4.5 &&
                    std::isfinite(cb.gradient_norm) && cb.gradient_norm > 1e-3 && coarse_fits.size() > 1;
                starts.clear();
                if (boundary_guard) {
                    for (const auto& f : coarse_fits) starts.push_back(f.params);
                } else {
                    starts.push_back(cb.params);
                }
                coarse_niter = cb.niter;
                info_start_ptr = nullptr;  // the warm-start information belongs to the original start
            }
        }

        std::vector<LikelihoodFitResult> finite_fits;
        LikelihoodFitResult best_fit = glmm::best_multistart_fit(
            obj, starts, fixed_spec, maxit, eps_g, optimization_alg, info_start_ptr,
            "ordinal CLMM produced no finite multistart fit", &finite_fits);
        lbfgs_gradient_norm = best_fit.gradient_norm;

        // v1.1.0-TODO-265 / clmm_sigma_collapse_false_convergence.md TODO-5 (owner 2026-11-23,
        // DECISION-v1.1.0-TODO-265 (d)), ported from fast_ordinal_glmm.cpp: the multistart
        // winner's `converged` is LBFGSpp's lenient flag (a relative-f stop counts), so
        // (1) polish the winner with a tight L-BFGS restart, (2) judge convergence by the
        // projected gradient (KKT at the lower variance bound), and (3) when that still fails,
        // take damped Newton steps on the active set.
        const bool used_lbfgs = normalize_optimizer_algorithm(optimization_alg, "lbfgs", false) == "lbfgs";
        const double polish_tol = std::min(eps_g, 1e-10);
        auto polish = [&](const LikelihoodFitResult& from) {
            LikelihoodFitResult polished = optimize_fixed_likelihood(
                obj, from.params, fixed_spec, maxit, polish_tol,
                optimization_alg, "lbfgs", 0, nullptr);
            if (std::isfinite(polished.value) && polished.params.allFinite() &&
                polished.value <= from.value + 1e-10) {
                polished.niter += from.niter;
                return polished;
            }
            return from;
        };

        // Tau-score: d nll / d tau (tau = sigma^2) from the likelihood-only log-sigma
        // derivative (the soft penalty removed). The lower bound is active, so log sigma
        // leaves the convergence norm and the Newton system, iff log sigma sits at the soft
        // bound and s > 0 (moving inward would increase the objective: KKT). With s <= 0 the
        // coordinate stays free and the polish pushes it inward. The upper bound is never active.
        // convergence_gradient_tol is where a polish aims; accept_gradient_tol decides whether a
        // polish is needed and whether the fit converged (kClmmAcceptGradient, 2026-11-24).
        const double convergence_gradient_tol = std::max(1e-5, eps_g);
        const double accept_gradient_tol = std::max(kClmmAcceptGradient, eps_g);
        auto tau_score_at = [&](const Eigen::VectorXd& params, const Eigen::VectorXd& gradient) {
            const double ls = params[total - 1];
            const double g_lik = gradient[total - 1] - sigma_penalty_grad(ls);
            return g_lik / (2.0 * std::exp(2.0 * ls));
        };
        auto active_indices_and_gradient = [&](const Eigen::VectorXd& params, const Eigen::VectorXd& gradient) {
            const bool lower_variance_kkt = !log_sigma_is_fixed &&
                params[total - 1] <= -kSigmaPenaltyCenter + 1e-4 && tau_score_at(params, gradient) > 0;
            std::vector<int> active_vec;
            for (int ii = 0; ii < fixed_spec.free_idx.size(); ++ii) {
                const int idx = fixed_spec.free_idx[ii];
                if (!(lower_variance_kkt && idx == total - 1)) active_vec.push_back(idx);
            }
            Eigen::VectorXi active_idx(active_vec.size());
            for (int ii = 0; ii < (int)active_vec.size(); ++ii) active_idx[ii] = active_vec[ii];
            return std::make_pair(active_idx, subset_vector(gradient, active_idx));
        };

        if (used_lbfgs) {
            // A winner at the sigma -> 0 boundary that is far from stationary was picked among
            // poorly converged starts (a loose eps_g): the flat boundary can hold a local optimum
            // while another start's basin holds the interior MLE. Then polish every start and
            // re-select. Otherwise polish the winner only when it fails the projected test (a
            // winner that passes is returned as is).
            if (!log_sigma_is_fixed && best_fit.params[total - 1] <= -4.5 &&
                std::isfinite(best_fit.gradient_norm) && best_fit.gradient_norm > 1e-3 &&
                finite_fits.size() > 1) {
                LikelihoodFitResult best_polished = polish(best_fit);
                for (const auto& f : finite_fits) {
                    LikelihoodFitResult pf = polish(f);
                    if (pf.value < best_polished.value) best_polished = pf;
                }
                best_fit = best_polished;
            } else {
                Eigen::VectorXd g0(total);
                const double f0 = obj(best_fit.params, g0);
                if (!(std::isfinite(f0) && g0.allFinite() &&
                      active_indices_and_gradient(best_fit.params, g0).second.norm() <= accept_gradient_tol))
                    best_fit = polish(best_fit);
            }
        }
        par = best_fit.params;
        neg_ll = obj(par, nll_gradient);
        hit_iteration_cap = std::isfinite(neg_ll) && best_fit.hit_iteration_cap;
        niter = best_fit.niter + coarse_niter;

        auto active_state = active_indices_and_gradient(par, nll_gradient);
        if (used_lbfgs && std::isfinite(neg_ll) && par.allFinite() && nll_gradient.allFinite() &&
            active_state.second.norm() > accept_gradient_tol) {
            newton_polish_attempted = true;
            Eigen::VectorXd candidate_params = par;
            Eigen::VectorXd candidate_gradient = nll_gradient;
            double candidate_value = neg_ll;
            const int polish_maxit = std::min(maxit, 50);
            int stalled_steps = 0;
            for (int iter = 0; iter < polish_maxit; ++iter) {
                edi_check_R_user_interrupt_every(iter);
                active_state = active_indices_and_gradient(candidate_params, candidate_gradient);
                const Eigen::VectorXi& active_idx = active_state.first;
                const Eigen::VectorXd& active_gradient = active_state.second;
                if (active_gradient.norm() <= convergence_gradient_tol || active_idx.size() == 0) break;

                Eigen::MatrixXd information_full = obj.hessian(candidate_params);
                if (!information_full.allFinite()) break;
                Eigen::MatrixXd information_active = subset_matrix(information_full, active_idx, active_idx);
                Eigen::LDLT<Eigen::MatrixXd> ldlt(information_active);
                if (ldlt.info() != Eigen::Success || !ldlt.isPositive()) break;
                Eigen::VectorXd step = ldlt.solve(active_gradient);
                const double predicted_decrease = active_gradient.dot(step);
                if (!step.allFinite() || !std::isfinite(predicted_decrease) || predicted_decrease <= 0) break;

                bool step_accepted = false;
                double step_scale = 1.0;
                const double prev_gnorm = active_gradient.norm();
                for (int line_iter = 0; line_iter < 30; ++line_iter) {
                    edi_check_R_user_interrupt_every(line_iter);
                    Eigen::VectorXd trial = candidate_params;
                    for (int jj = 0; jj < active_idx.size(); ++jj)
                        trial[active_idx[jj]] -= step_scale * step[jj];
                    trial = apply_fixed_values(trial, fixed_spec);
                    Eigen::VectorXd trial_gradient(total);
                    const double trial_value = obj(trial, trial_gradient);
                    if (std::isfinite(trial_value) && trial.allFinite() && trial_gradient.allFinite() &&
                        trial_value <= candidate_value - 1e-4 * step_scale * predicted_decrease) {
                        candidate_params = trial;
                        candidate_gradient = trial_gradient;
                        candidate_value = trial_value;
                        step_accepted = true;
                        ++newton_polish_iterations;
                        break;
                    }
                    step_scale *= 0.5;
                }
                if (!step_accepted) break;
                // Stop when the steps no longer shrink the gradient (two in a row by < 10%): the
                // numerical Hessian's accuracy floor, where more steps only cost Hessians. The fit
                // is then reported not converged and the R-side retry judges it.
                const double new_gnorm = active_indices_and_gradient(candidate_params, candidate_gradient).second.norm();
                stalled_steps = (new_gnorm > 0.9 * prev_gnorm) ? stalled_steps + 1 : 0;
                if (stalled_steps >= 2) break;
            }
            if (candidate_params.allFinite() && candidate_gradient.allFinite() &&
                std::isfinite(candidate_value) && candidate_value <= neg_ll + 1e-10 &&
                newton_polish_iterations > 0) {
                par = candidate_params;
                nll_gradient = candidate_gradient;
                neg_ll = candidate_value;
                niter += newton_polish_iterations;
                newton_polish_accepted = true;
            }
        }

        active_state = active_indices_and_gradient(par, nll_gradient);
        gradient_norm = active_state.second.norm();
        tau_score = tau_score_at(par, nll_gradient);
        // Never best_fit.converged (the lenient flag): converged iff the projected gradient is small.
        converged = std::isfinite(neg_ll) && par.allFinite() && nll_gradient.allFinite() &&
                    gradient_norm <= accept_gradient_tol;
        if (converged) hit_iteration_cap = false;
    } catch (...) {
        converged = false;
        hit_iteration_cap = false;
    }

    int total = par.size();
    int na = K - 1;
    int j_T_full = na + j_T;
    double ssq_b_T = std::numeric_limits<double>::quiet_NaN();
    // v1.1.0-TODO-294 plan TODO-22: the Hessian behind ssq_b_T is returned as `information` (over the
    // free parameters, `information_param_idx`), so fast_ordinal_clmm_sandwich_parts_cpp() can take it
    // as its bread instead of recomputing the numerical Hessian.
    Eigen::MatrixXd H_free_out;

    if (!estimate_only && converged) {
        FixedParameterFunctor<GLMMObjective<OrdinalLikelihood<Link>>> fixed_obj(obj, fixed_spec, par);
        Eigen::VectorXd params_free = subset_vector(par, fixed_spec.free_idx);
        Eigen::MatrixXd H_free = fixed_obj.hessian(params_free);
        H_free_out = H_free;
        Eigen::LDLT<Eigen::MatrixXd> ldlt(H_free);
        if (ldlt.info() == Eigen::Success) {
            Eigen::MatrixXd inv_free = ldlt.solve(Eigen::MatrixXd::Identity(H_free.rows(), H_free.cols()));
            if (inv_free.allFinite()) {
                Eigen::MatrixXd inv = expand_free_covariance(total, fixed_spec, inv_free, true);
                if (j_T_full < total) ssq_b_T = inv(j_T_full, j_T_full);
            }
        }
    }

    Eigen::VectorXd b_vec = par.segment(na, dat.p);
    Eigen::VectorXd alpha_vec = par.head(na);
    edi::ResultMap res = edi::ResultMap()
        .set("b", b_vec)
        .set("alpha", alpha_vec)
        .set("params", par)
        .set("log_sigma", par[total - 1])
        .set("ssq_b_T", ssq_b_T)
        .set("converged", converged)
        .set("num_iter", niter)
        .set("hit_iteration_cap", hit_iteration_cap)
        .set("gradient_norm", gradient_norm)
        .set("lbfgs_gradient_norm", lbfgs_gradient_norm)
        .set("neg_loglik", neg_ll)
        .set("variance_boundary_hit", glmm_variance_boundary_hit(par[total - 1]))
        .set("variance_boundary_tau_score", tau_score)
        .set("newton_polish_attempted", newton_polish_attempted)
        .set("newton_polish_accepted", newton_polish_accepted)
        .set("newton_polish_iterations", newton_polish_iterations);
    if (H_free_out.size() > 0) {
        Eigen::VectorXd free_one_based(fixed_spec.free_idx.size());
        for (int ii = 0; ii < fixed_spec.free_idx.size(); ++ii) free_one_based[ii] = fixed_spec.free_idx[ii] + 1.0;
        res.set("information", H_free_out).set("information_param_idx", free_one_based);
    }
    return res;
}

} // namespace

edi::ResultMap fast_ordinal_clmm_internal_vm(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXi>& y,
    const Eigen::Ref<const Eigen::VectorXi>& group_id,
    int K,
    int j_T,
    std::string link = "logit",
    bool estimate_only = false,
    int n_gh = 20,
    double max_abs_log_sigma = 8.0,
    int maxit = 300,
    double eps_g = 1e-6,
    std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
    std::string optimization_alg = "lbfgs",
    std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
    std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt,
    bool variance_multistart = true,
    std::optional<Eigen::VectorXd> weights = std::nullopt
) {
    int n = (int)X.rows();
    int p = (int)X.cols();
    int na = K - 1;
    int total = na + p + 1;
    // v1.1.0-TODO-321: optional case weights (the Bayesian-bootstrap refits). DECISION-v1.1.0-TODO-321c:
    // each cluster's integrated log-likelihood is multiplied by its cluster weight (outside the integral;
    // zero-weight rows dropped, cluster weight = mean of its rows' weights; glmm::cluster_case_weights()),
    // so integer weights equal replicating whole clusters. ordinal::clmm(weights = ) differs: it weights
    // each row's term inside the integral.
    if (weights.has_value()) {
        if (weights->size() != n)
            throw std::invalid_argument("weights must have length nrow(X)");
        if (!weights->allFinite() || (weights->array() < 0.0).any() || weights->sum() <= 0.0)
            throw std::invalid_argument("weights must be finite, nonnegative and have a positive sum");
    }
    const Eigen::VectorXd* weights_ptr = weights.has_value() ? &(*weights) : nullptr;

    require_length(warm_start_params, total, "warm_start_params");
    require_square_matrix(warm_start_fisher_info, total, "warm_start_fisher_info");

    Eigen::VectorXd y_v(n);
    std::vector<int> gid_v(n);
    for (int i = 0; i < n; ++i) {
        y_v[i] = static_cast<double>(y[i]);
        gid_v[i] = group_id[i];
    }

    GLMMData dat(X, y_v, gid_v, n_gh, max_abs_log_sigma, weights_ptr);
    std::unique_ptr<GLMMData> coarse_dat;
    if (n_gh > kClmmCoarseNGH)
        coarse_dat = std::make_unique<GLMMData>(X, y_v, gid_v, kClmmCoarseNGH, max_abs_log_sigma, weights_ptr);
    FixedParamSpec fixed_spec = make_fixed_param_spec(total, fixed_idx, fixed_values);

    Eigen::VectorXd start_full(total);
    if (warm_start_params.has_value()) {
        start_full = *warm_start_params;
    } else {
        start_full.setZero();
        start_full[total - 1] = -3.0;
    }
    start_full = apply_fixed_values(start_full, fixed_spec);

    Eigen::MatrixXd info_start;
    const Eigen::MatrixXd* info_start_ptr = nullptr;
    if (warm_start_fisher_info.has_value()) {
        info_start = *warm_start_fisher_info;
        info_start_ptr = &info_start;
    }

    const bool has_warm_start = warm_start_params.has_value();
    if (link == "logit")   return run_fast_ordinal_clmm<LogitLink>(dat, K, j_T, estimate_only, maxit, eps_g, start_full, optimization_alg, fixed_spec, info_start_ptr, variance_multistart, coarse_dat.get(), has_warm_start);
    if (link == "probit")  return run_fast_ordinal_clmm<ProbitLink>(dat, K, j_T, estimate_only, maxit, eps_g, start_full, optimization_alg, fixed_spec, info_start_ptr, variance_multistart, coarse_dat.get(), has_warm_start);
    if (link == "cauchit") return run_fast_ordinal_clmm<CauchitLink>(dat, K, j_T, estimate_only, maxit, eps_g, start_full, optimization_alg, fixed_spec, info_start_ptr, variance_multistart, coarse_dat.get(), has_warm_start);
    if (link == "cloglog") return run_fast_ordinal_clmm<CloglogLink>(dat, K, j_T, estimate_only, maxit, eps_g, start_full, optimization_alg, fixed_spec, info_start_ptr, variance_multistart, coarse_dat.get(), has_warm_start);

    throw std::invalid_argument("Unknown link: " + link);
}

// The 16-argument entry point declared by python/cpp/bindings_ordinal.cpp (always the full
// variance multistart).
edi::ResultMap fast_ordinal_clmm_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXi>& y,
    const Eigen::Ref<const Eigen::VectorXi>& group_id,
    int K,
    int j_T,
    std::string link,
    bool estimate_only,
    int n_gh,
    double max_abs_log_sigma,
    int maxit,
    double eps_g,
    std::optional<Eigen::VectorXd> warm_start_params,
    std::string optimization_alg,
    std::optional<Eigen::VectorXi> fixed_idx,
    std::optional<Eigen::VectorXd> fixed_values,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info
) {
    return fast_ordinal_clmm_internal_vm(X, y, group_id, K, j_T, link, estimate_only, n_gh, max_abs_log_sigma,
        maxit, eps_g, warm_start_params, optimization_alg, fixed_idx, fixed_values, warm_start_fisher_info, true);
}

namespace {

// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-1, rule 5): per-unit scores for
// the treatment coefficient at a (null) CLMM fit. r_i is the posterior mean, over unit i's group random
// intercept (the n_gh-node Gauss-Hermite rule of GLMMData), of d log p(y_i | eta_i) / d eta_i. The
// score for column j of X is sum_i X_ij r_i, so with j = j_T (the treatment column, w) it is
// sum_i w_i r_i, the randomization score statistic. Returned in the input row order. "total_score" is
// minus the kernel objective's gradient in b[j_T] at the same parameters, for the sum check.
template <typename Link>
edi::ResultMap run_ordinal_clmm_unit_scores(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                            const Eigen::VectorXd& y_v, const std::vector<int>& gid_v,
                                            int K, int j_T, const Eigen::VectorXd& par, int n_gh,
                                            double max_abs_log_sigma) {
    const int n = static_cast<int>(X.rows());
    const int p = static_cast<int>(X.cols());
    const int na = K - 1;
    OrdinalLikelihood<Link> model(K);
    std::vector<double> alpha(std::max(na, 1));
    model.fill_alpha(par, alpha.data());
    const Eigen::VectorXd beta = par.segment(na, p);
    const double sigma = std::exp(par[na + p]);
    const GHRule gh = gauss_hermite_rule(n_gh);
    const Eigen::VectorXd b_vals = std::sqrt(2.0) * sigma * gh.nodes;
    const Eigen::VectorXd eta0 = X * beta;

    // Rows of each group, in first-appearance order (the per-unit result does not depend on it).
    std::map<int, int> group_index;
    std::vector<std::vector<int>> groups;
    for (int i = 0; i < n; ++i) {
        auto it = group_index.find(gid_v[i]);
        if (it == group_index.end()) {
            group_index.emplace(gid_v[i], static_cast<int>(groups.size()));
            groups.emplace_back(1, i);
        } else {
            groups[it->second].push_back(i);
        }
    }

    Eigen::VectorXd r = Eigen::VectorXd::Constant(n, std::numeric_limits<double>::quiet_NaN());
    Eigen::VectorXd dp(na);
    Eigen::VectorXd log_terms(n_gh), post(n_gh);
    for (const std::vector<int>& rows : groups) {
        const int sz = static_cast<int>(rows.size());
        Eigen::MatrixXd d_eta(sz, n_gh);
        for (int k = 0; k < n_gh; ++k) {
            double lt = gh.log_norm_weights[k];
            for (int a = 0; a < sz; ++a) {
                double de = 0.0;
                lt += model.log_prob_derivs(y_v[rows[a]], eta0[rows[a]] + b_vals[k], alpha.data(), de, dp);
                d_eta(a, k) = de;
            }
            log_terms[k] = lt;
        }
        log_sum_exp_and_weights(log_terms, post);
        const Eigen::VectorXd r_g = d_eta * post;
        for (int a = 0; a < sz; ++a) r[rows[a]] = r_g[a];
    }

    // The kernel objective's own gradient at par (the negative log-likelihood), for the check.
    GLMMData dat(Eigen::MatrixXd(X), y_v, gid_v, n_gh, max_abs_log_sigma);
    GLMMObjective<OrdinalLikelihood<Link>> obj(dat, model);
    Eigen::VectorXd grad(par.size());
    obj(par, grad);
    const double total_score = (j_T >= 0 && j_T < p) ? -grad[na + j_T] : std::numeric_limits<double>::quiet_NaN();
    return edi::ResultMap()
        .set("unit_scores", r)
        .set("total_score", total_score);
}

} // namespace

edi::ResultMap fast_ordinal_clmm_unit_scores_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXi>& y,
    const Eigen::Ref<const Eigen::VectorXi>& group_id,
    int K,
    int j_T,
    const Eigen::Ref<const Eigen::VectorXd>& params,
    std::string link = "logit",
    int n_gh = 20,
    double max_abs_log_sigma = 8.0
) {
    const int n = static_cast<int>(X.rows());
    const int p = static_cast<int>(X.cols());
    if (y.size() != n || group_id.size() != n)
        throw std::invalid_argument("fast_ordinal_clmm_unit_scores: X, y and group_id must have the same number of rows");
    if (K < 2) throw std::invalid_argument("fast_ordinal_clmm_unit_scores: K must be at least 2");
    if (n_gh < 1) throw std::invalid_argument("fast_ordinal_clmm_unit_scores: n_gh must be positive");
    if (params.size() != (K - 1) + p + 1)
        throw std::invalid_argument("fast_ordinal_clmm_unit_scores: params must have length (K - 1) + ncol(X) + 1");
    Eigen::VectorXd y_v(n);
    std::vector<int> gid_v(n);
    for (int i = 0; i < n; ++i) {
        if (y[i] < 1 || y[i] > K) throw std::invalid_argument("fast_ordinal_clmm_unit_scores: y must be in 1..K");
        y_v[i] = static_cast<double>(y[i]);
        gid_v[i] = group_id[i];
    }
    const Eigen::VectorXd par = params;
    if (link == "logit")   return run_ordinal_clmm_unit_scores<LogitLink>(X, y_v, gid_v, K, j_T, par, n_gh, max_abs_log_sigma);
    if (link == "probit")  return run_ordinal_clmm_unit_scores<ProbitLink>(X, y_v, gid_v, K, j_T, par, n_gh, max_abs_log_sigma);
    if (link == "cauchit") return run_ordinal_clmm_unit_scores<CauchitLink>(X, y_v, gid_v, K, j_T, par, n_gh, max_abs_log_sigma);
    if (link == "cloglog") return run_ordinal_clmm_unit_scores<CloglogLink>(X, y_v, gid_v, K, j_T, par, n_gh, max_abs_log_sigma);
    throw std::invalid_argument("Unknown link: " + link);
}

namespace {

// v1.1.0-TODO-294 plan TODO-22: the CLMM's cluster sandwich parts at `par` (glmm_cluster_sandwich_parts.h).
// The cluster scores come from GLMMObjective::operator() with its capture matrix set; the bread is the
// inverse of `information` when given (the fit's own Hessian, fast_ordinal_clmm_cpp()$information),
// else of the objective's Hessian at `par` (the same numerical Hessian the fit uses).
template <typename Link>
edi::ResultMap run_ordinal_clmm_sandwich_parts(const GLMMData& dat, int K, const Eigen::VectorXd& par,
                                               const Eigen::VectorXd& cluster_ids,
                                               const std::optional<Eigen::MatrixXd>& information) {
    OrdinalLikelihood<Link> model(K);
    GLMMObjective<OrdinalLikelihood<Link>> obj(dat, model);
    const int P = (int)par.size();
    Eigen::MatrixXd score_g;
    Eigen::VectorXd grad(P);
    obj.set_score_capture(&score_g);
    obj(par, grad);
    obj.set_score_capture(nullptr);
    Eigen::MatrixXd H;
    if (information.has_value()) {
        if (information->rows() != P || information->cols() != P)
            throw std::invalid_argument("fast_ordinal_clmm_sandwich_parts: information must be square with length(params) rows");
        H = *information;
    } else {
        H = obj.hessian(par);
    }
    return glmm_sandwich::cluster_sandwich_parts("ordinal_clmm", score_g, H,
        glmm_sandwich::log_variance_at_boundary(par[P - 1]), cluster_ids);
}

} // namespace

edi::ResultMap fast_ordinal_clmm_sandwich_parts_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXi>& y,
    const Eigen::Ref<const Eigen::VectorXi>& group_id,
    int K,
    const Eigen::Ref<const Eigen::VectorXd>& params,
    std::string link = "logit",
    int n_gh = 20,
    double max_abs_log_sigma = 8.0,
    std::optional<Eigen::MatrixXd> information = std::nullopt
) {
    const int n = static_cast<int>(X.rows());
    const int p = static_cast<int>(X.cols());
    if (y.size() != n || group_id.size() != n)
        throw std::invalid_argument("fast_ordinal_clmm_sandwich_parts: X, y and group_id must have the same number of rows");
    if (K < 2) throw std::invalid_argument("fast_ordinal_clmm_sandwich_parts: K must be at least 2");
    if (n_gh < 1) throw std::invalid_argument("fast_ordinal_clmm_sandwich_parts: n_gh must be positive");
    if (params.size() != (K - 1) + p + 1)
        throw std::invalid_argument("fast_ordinal_clmm_sandwich_parts: params must have length (K - 1) + ncol(X) + 1");
    if (!params.allFinite()) throw std::invalid_argument("fast_ordinal_clmm_sandwich_parts: params must be finite");
    Eigen::VectorXd y_v(n);
    std::vector<int> gid_v(n);
    for (int i = 0; i < n; ++i) {
        if (y[i] < 1 || y[i] > K) throw std::invalid_argument("fast_ordinal_clmm_sandwich_parts: y must be in 1..K");
        y_v[i] = static_cast<double>(y[i]);
        gid_v[i] = group_id[i];
    }
    const GLMMData dat(X, y_v, gid_v, n_gh, max_abs_log_sigma);
    const Eigen::VectorXd ids = glmm_sandwich::sorted_unique_ids(gid_v, n);
    const Eigen::VectorXd par = params;
    if (link == "logit")   return run_ordinal_clmm_sandwich_parts<LogitLink>(dat, K, par, ids, information);
    if (link == "probit")  return run_ordinal_clmm_sandwich_parts<ProbitLink>(dat, K, par, ids, information);
    if (link == "cauchit") return run_ordinal_clmm_sandwich_parts<CauchitLink>(dat, K, par, ids, information);
    if (link == "cloglog") return run_ordinal_clmm_sandwich_parts<CloglogLink>(dat, K, par, ids, information);
    throw std::invalid_argument("Unknown link: " + link);
}

#ifndef EDI_CORE_ONLY
// v1.1.0-TODO-300: thin wrapper of fast_ordinal_clmm_unit_scores_internal(); `params` is a fit's
// `params` (raw thresholds, b, log sigma) and `j_T` the 0-based treatment column of X.
// [[Rcpp::export]]
List fast_ordinal_clmm_unit_scores_cpp(
    const Rcpp::NumericMatrix& X,
    const Rcpp::IntegerVector& y,
    const Rcpp::IntegerVector& group_id,
    int K,
    int j_T,
    const Rcpp::NumericVector& params,
    std::string link = "logit",
    int n_gh = 20,
    double max_abs_log_sigma = 8.0
) {
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), X.rows(), X.cols());
    Eigen::Map<const Eigen::VectorXi> map_y(y.begin(), y.size());
    Eigen::Map<const Eigen::VectorXi> map_group_id(group_id.begin(), group_id.size());
    Eigen::Map<const Eigen::VectorXd> map_params(params.begin(), params.size());
    edi::ResultMap res;
    try {
        res = fast_ordinal_clmm_unit_scores_internal(map_X, map_y, map_group_id, K, j_T, map_params, link, n_gh,
            max_abs_log_sigma);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

// Refs: v1.1.0-TODO-294 plan TODO-22
//' Cluster Sandwich Parts of a Random-Intercept Cumulative-Link Mixed Model (C++)
//'
//' The pieces of the cluster (CR0 / CR1) sandwich of the CLMM marginal likelihood of
//' \code{fast_ordinal_clmm_cpp()} at \code{params}: one score row per random-intercept group (the
//' group's integrated log-likelihood differentiated by the kernel's own gradient code; the soft
//' log-sigma penalty left out), the observed information and its inverse. log sigma is held at its
//' estimate (dropped from \code{param_idx}) when |log sigma| >= 5 or when the full information is
//' not positive definite.
//'
//' @param X,y,group_id,K,link,n_gh,max_abs_log_sigma As in \code{fast_ordinal_clmm_cpp()} (unweighted).
//' @param params The fit's \code{params} (raw thresholds, b, log sigma).
//' @param information Optional (K - 1 + p + 1)-square Hessian of the negative log-likelihood, e.g. the
//'   fit's \code{information}; when NULL the kernel's numerical Hessian at \code{params} is used.
//' @return A list: \code{model}, \code{available}, \code{reason} (when unavailable), \code{score_g}
//'   (groups x free parameters), \code{cluster_ids} (sorted distinct group ids), \code{param_idx}
//'   (1-based), \code{sigma_fixed}, \code{sigma_fixed_reason}, \code{information}, \code{bread},
//'   \code{score_g_full}, \code{total_score}.
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List fast_ordinal_clmm_sandwich_parts_cpp(
    const Rcpp::NumericMatrix& X,
    const Rcpp::IntegerVector& y,
    const Rcpp::IntegerVector& group_id,
    int K,
    const Rcpp::NumericVector& params,
    std::string link = "logit",
    int n_gh = 20,
    double max_abs_log_sigma = 8.0,
    Rcpp::Nullable<Rcpp::NumericMatrix> information = R_NilValue
) {
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), X.rows(), X.cols());
    Eigen::Map<const Eigen::VectorXi> map_y(y.begin(), y.size());
    Eigen::Map<const Eigen::VectorXi> map_group_id(group_id.begin(), group_id.size());
    Eigen::Map<const Eigen::VectorXd> map_params(params.begin(), params.size());
    edi::ResultMap res;
    try {
        res = fast_ordinal_clmm_sandwich_parts_internal(map_X, map_y, map_group_id, K, map_params, link, n_gh,
            max_abs_log_sigma, nullable_to_optional<Eigen::MatrixXd>(information));
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

// [[Rcpp::export]]
List fast_ordinal_clmm_cpp(
    const Rcpp::NumericMatrix& X,
    const Rcpp::IntegerVector& y,
    const Rcpp::IntegerVector& group_id,
    int K,
    int j_T,
    std::string link = "logit",
    bool estimate_only = false,
    int n_gh = 20,
    double max_abs_log_sigma = 8.0,
    int maxit = 300,
    double eps_g = 1e-6,
    Rcpp::Nullable<Rcpp::NumericVector> warm_start_params = R_NilValue,
    std::string optimization_alg = "lbfgs",
    Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
    Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
    Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
    bool variance_multistart = true,
    Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue
) {
    if (X.nrow() != y.size() || X.nrow() != group_id.size()) {
        Rcpp::stop("Dimension mismatch: X has %d rows, y has %d elements, group_id has %d elements",
                   X.nrow(), (int)y.size(), (int)group_id.size());
    }
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), X.rows(), X.cols());
    Eigen::Map<const Eigen::VectorXi> map_y(y.begin(), y.size());
    Eigen::Map<const Eigen::VectorXi> map_group_id(group_id.begin(), group_id.size());

    edi::ResultMap res = fast_ordinal_clmm_internal_vm(
        map_X, map_y, map_group_id, K, j_T, link, estimate_only, n_gh, max_abs_log_sigma,
        maxit, eps_g,
        nullable_to_optional<Eigen::VectorXd>(warm_start_params),
        optimization_alg,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values),
        nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info),
        variance_multistart,
        nullable_to_optional<Eigen::VectorXd>(weights));

    // DECISION-v1.0.7-TODO-177c: cauchit keeps the plain rule (adaptive_ok()), and no feasible node count is accurate
    // at a random-effect SD of 3 and above. The inference classes form only pairs and singletons, so they never warn.
    // python/src/edi_kernels/_checks.py gives the same warning.
    if (link == "cauchit") {
        std::map<int, int> group_size;
        bool large = false;
        for (int i = 0; i < group_id.size() && !large; ++i) large = ++group_size[group_id[i]] > 2;
        if (large)
            Rcpp::warning("With link = \"cauchit\" and groups of more than two rows the random-effect integral is "
                          "approximate, and the fit can be wrong when the random-effect standard deviation is about 1 or "
                          "more. Raise n_gh and check that the result does not change, or use another link.");
    }
    return edi::to_rcpp_list(res);
}
#endif // EDI_CORE_ONLY
