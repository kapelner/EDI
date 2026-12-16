#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include "survival_rand_bootstrap_rcpp.h"
#include <RcppEigen.h>
#endif
#include <memory>
#include <vector>
#include <numeric>
#include <algorithm>
#include <cmath>
#include <limits>
#include <map>
#include <unordered_map>
#ifdef _OPENMP
#include <omp.h>
#endif

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

namespace {

struct CoxData {
    Eigen::VectorXd y;
    Eigen::VectorXd dead;
    RowMajorMatrixXd X;
    std::vector<double> unique_event_times;
    std::vector<int> event_counts;
    // Case weights (v1.1.0-TODO-320, Bayesian-bootstrap refits): `wt` is empty
    // for an unweighted fit (every weight 1). `event_wsum[k]` is the weighted
    // number of events at unique_event_times[k] (== event_counts[k] when
    // unweighted), the Breslow d_k of survival::coxph(weights =, ties = "breslow").
    Eigen::VectorXd wt;
    std::vector<double> event_wsum;
    std::vector<int> input_idx;
    int n;
    int p;

    inline double weight(int i) const { return wt.size() ? wt[i] : 1.0; }

    template<typename Derived>
    CoxData(const Eigen::VectorXd& y_in, const Eigen::VectorXd& dead_in, const Eigen::MatrixBase<Derived>& X_in,
            const Eigen::VectorXd* w_in = nullptr) :
        n((int)y_in.size()), p((int)X_in.cols()) {

        input_idx.resize(n);
        std::iota(input_idx.begin(), input_idx.end(), 0);
        std::sort(input_idx.begin(), input_idx.end(), [&](int i, int j) {
            if (y_in[i] == y_in[j]) return dead_in[i] > dead_in[j];
            return y_in[i] < y_in[j];
        });

        y.resize(n);
        dead.resize(n);
        X.resize(n, p);

        for (int i = 0; i < n; ++i) {
            int id = input_idx[i];
            y[i] = y_in[id];
            dead[i] = dead_in[id];
            X.row(i) = X_in.row(id);
        }
        if (w_in != nullptr) {
            wt.resize(n);
            for (int i = 0; i < n; ++i) wt[i] = (*w_in)[input_idx[i]];
        }

        for (int i = 0; i < n; ++i) {
            if (dead[i] > 0.5) {
                if (unique_event_times.empty() || y[i] > unique_event_times.back()) {
                    unique_event_times.push_back(y[i]);
                    event_counts.push_back(0);
                }
            }
        }

        int k = -1;
        for (int i = 0; i < n; ++i) {
            if (k + 1 < (int)unique_event_times.size() && y[i] == unique_event_times[k+1])
                k++;
            if (k >= 0 && y[i] == unique_event_times[k] && dead[i] > 0.5)
                event_counts[k]++;
        }
        event_wsum.assign(event_counts.begin(), event_counts.end());
        if (wt.size()) {
            std::fill(event_wsum.begin(), event_wsum.end(), 0.0);
            k = -1;
            for (int i = 0; i < n; ++i) {
                if (k + 1 < (int)unique_event_times.size() && y[i] == unique_event_times[k+1])
                    k++;
                if (k >= 0 && y[i] == unique_event_times[k] && dead[i] > 0.5)
                    event_wsum[k] += wt[i];
            }
        }
    }

    inline const double* row(int i) const { return X.row(i).data(); }
    inline Eigen::Map<const Eigen::Matrix<double, Eigen::Dynamic, Eigen::Dynamic, Eigen::RowMajor>> matrix_map() const {
        return Eigen::Map<const Eigen::Matrix<double, Eigen::Dynamic, Eigen::Dynamic, Eigen::RowMajor>>(X.data(), n, p);
    }
};

struct CoxWorkspace {
    Eigen::VectorXd eta;
    Eigen::VectorXd exp_eta;
    Eigen::VectorXd S1;
    Eigen::MatrixXd S2;
    Eigen::VectorXd sum_x_dk;
    Eigen::VectorXd e_z;
    Eigen::VectorXd grad;
    Eigen::MatrixXd hess;

    CoxWorkspace() = default;

    CoxWorkspace(int n, int p) :
        eta(n),
        exp_eta(n),
        S1(p),
        S2(p, p),
        sum_x_dk(p),
        e_z(p),
        grad(p),
        hess(p, p) {}
};

double compute_cox_neg_ll_only(const CoxData& data, const std::vector<double>& beta, CoxWorkspace& workspace) {
    const int n = data.n;
    const int p = data.p;
    Eigen::Map<const Eigen::VectorXd> beta_map(beta.data(), p);
    workspace.eta.noalias() = data.matrix_map() * beta_map;
    const double max_eta = workspace.eta.maxCoeff();
    workspace.exp_eta.array() = (workspace.eta.array() - max_eta).exp();
    // G1 post-build 2026-10-23 (follow-up to patch 08): accumulate the risk-set
    // sum BACKWARDS, as compute_cox_ll_grad_hess_fast does. The old forward
    // running difference (r_exp = sum; r_exp -= exp_eta[j]) cancels once one
    // subject dominates (eta - max_eta = 0 for it, ~ -160 for the rest): after
    // it leaves the risk set r_exp is rounding noise, safe_r clamps to 1e-100,
    // and the step-halving line search (and patch 08's descent guard, which
    // both use this function) saw neg-ll -509 where the truth is +363.7 on the
    // Survey 2 DGP-2 fixture, so the bT = 166 step was accepted.
    double S0 = 0.0;
    double neg_ll = 0.0;
    int data_idx = n - 1;
    for (int k = (int)data.unique_event_times.size() - 1; k >= 0; --k) {
        const double tk = data.unique_event_times[k];
        while (data_idx >= 0 && data.y[data_idx] >= tk) {
            S0 += data.weight(data_idx) * workspace.exp_eta[data_idx];
            --data_idx;
        }
        double sum_eta_dk = 0.0;
        const int count_dk = data.event_counts[k];
        const double wsum_dk = data.event_wsum[k];
        for (int m = data_idx + 1; m < n && data.y[m] == tk; ++m) {
            if (data.dead[m] > 0.5) sum_eta_dk += data.weight(m) * workspace.eta[m];
        }
        if (count_dk > 0 && S0 > 0) {
            const double safe_r = std::max(S0, 1e-100);
            neg_ll -= (sum_eta_dk - wsum_dk * (std::log(safe_r) + max_eta));
        }
    }
    return neg_ll;
}

std::vector<CoxWorkspace> make_cox_workspaces(const std::vector<CoxData>& strata_data) {
    std::vector<CoxWorkspace> workspaces;
    workspaces.reserve(strata_data.size());
    for (const CoxData& sd : strata_data) {
        workspaces.emplace_back(sd.n, sd.p);
    }
    return workspaces;
};

template<bool use_mapped_updates>
double compute_cox_ll_grad_hess(
        const CoxData& data,
        const std::vector<double>& beta,
        Eigen::VectorXd& grad,
        Eigen::MatrixXd& hess,
        bool estimate_only,
        CoxWorkspace& workspace
) {
    const int n = data.n;
    const int p = data.p;
    
    Eigen::Map<const Eigen::VectorXd> beta_map(beta.data(), p);
    workspace.eta.noalias() = data.matrix_map() * beta_map;
    const double max_eta = workspace.eta.maxCoeff();
    workspace.exp_eta.array() = (workspace.eta.array() - max_eta).exp();

    grad.setZero();
    if (!estimate_only) hess.setZero();

    double neg_ll = 0.0;
    double S0 = 0.0;
    workspace.S1.setZero(); 
    if (!estimate_only) workspace.S2.setZero(); 

    int data_idx = n - 1; 

    for (int k = (int)data.unique_event_times.size() - 1; k >= 0; --k) {
        double tk = data.unique_event_times[k];
        int dk = data.event_counts[k];
        const double dk_w = data.event_wsum[k];

        int start_idx_for_tk = data_idx;
        while (data_idx >= 0 && data.y[data_idx] >= tk) {
            int id = data_idx;
            const double wi = data.weight(id) * workspace.exp_eta[id];
            const double* xi = data.row(id);
            
            S0 += wi;
            double* r_x_exp_ptr = workspace.S1.data();
            if constexpr (use_mapped_updates) {
                Eigen::Map<Eigen::ArrayXd> target(r_x_exp_ptr, p);
                target += wi * Eigen::Map<const Eigen::ArrayXd>(xi, p);
            } else {
                for (int q = 0; q < p; ++q) {
                    r_x_exp_ptr[q] += wi * xi[q];
                }
            }
            if (!estimate_only) {
                double* r_xx_exp_ptr = workspace.S2.data();
                for (int q1 = 0; q1 < p; ++q1) {
                    double w_xi_q1 = wi * xi[q1];
                    if constexpr (use_mapped_updates) {
                        Eigen::Map<Eigen::ArrayXd> target(r_xx_exp_ptr + q1 * p + q1, p - q1);
                        target += w_xi_q1 * Eigen::Map<const Eigen::ArrayXd>(xi + q1, p - q1);
                    } else {
                        for (int q2 = q1; q2 < p; ++q2) {
                            r_xx_exp_ptr[q2 + q1 * p] += w_xi_q1 * xi[q2];
                        }
                    }
                }
            }
            --data_idx;
        }
        
        double sum_eta_dk = 0.0;
        workspace.sum_x_dk.setZero();
        double* sum_x_dk_ptr = workspace.sum_x_dk.data();
        
        for (int id = data_idx + 1; id <= start_idx_for_tk; ++id) {
            if (data.dead[id] > 0.5) {
                const double cw = data.weight(id);
                sum_eta_dk += cw * workspace.eta[id];
                const double* xi = data.row(id);
                if constexpr (use_mapped_updates) {
                    Eigen::Map<Eigen::ArrayXd> target(sum_x_dk_ptr, p);
                    target += cw * Eigen::Map<const Eigen::ArrayXd>(xi, p);
                } else {
                    for (int q = 0; q < p; ++q) {
                        sum_x_dk_ptr[q] += cw * xi[q];
                    }
                }
            }
        }

        if (dk > 0 && S0 > 0) {
            double safe_r = std::max(S0, 1e-100);
            double inv_r = 1.0 / safe_r;
            neg_ll -= (sum_eta_dk - dk_w * (std::log(safe_r) + max_eta));
            
            workspace.e_z.noalias() = workspace.S1 * inv_r;
            grad.noalias() -= (workspace.sum_x_dk - dk_w * workspace.e_z);
            if (!estimate_only) {
                for (int q1 = 0; q1 < p; ++q1) {
                    const double ez_q1 = workspace.e_z[q1];
                    for (int q2 = q1; q2 < p; ++q2) {
                        const double contribution = dk_w * (
                            workspace.S2(q2, q1) * inv_r - workspace.e_z[q2] * ez_q1
                        );
                        hess(q2, q1) += contribution;
                        if (q2 != q1) hess(q1, q2) += contribution;
                    }
                }
            }
        }
    }

    return neg_ll;
}

double compute_cox_ll_grad_hess_fast(
        const CoxData& data,
        const std::vector<double>& beta,
        Eigen::VectorXd& grad,
        Eigen::MatrixXd& hess,
        bool estimate_only,
        CoxWorkspace& workspace
) {
#if defined(EIGEN_VECTORIZE_SSE2) && !defined(EIGEN_VECTORIZE_AVX)
    // The mapped SSE updates pay off on wider designs. AVX favors the original loops.
    if (data.p >= 16) {
        return compute_cox_ll_grad_hess<true>(data, beta, grad, hess, estimate_only, workspace);
    }
#endif
    return compute_cox_ll_grad_hess<false>(data, beta, grad, hess, estimate_only, workspace);
}

struct CoxFitResult {
    std::vector<double> beta;
    Eigen::MatrixXd vcov;
    Eigen::MatrixXd hess_mat;
    double neg_ll;
    bool converged;
    int num_iter;
    bool hit_iteration_cap;
    // Norm of the score at the returned beta. cox_newton_raphson's own
    // convergence check is objective-value-based (|old_ll - ll| < tol), not
    // gradient-based, so this is a genuinely independent diagnostic -- but it
    // reuses total_grad, already computed each iteration, at zero extra cost.
    double gradient_norm;
    // Fallback-path-only (optimizer_diagnostics_report.md TODO-1): minimum
    // eigenvalue of the observed information at the returned beta, computed
    // only when !converged. NaN when not computed.
    double min_eigenvalue_information;

    CoxFitResult() : neg_ll(std::numeric_limits<double>::quiet_NaN()), converged(false), num_iter(0), hit_iteration_cap(false), gradient_norm(std::numeric_limits<double>::quiet_NaN()), min_eigenvalue_information(std::numeric_limits<double>::quiet_NaN()) {}
};

CoxFitResult cox_newton_raphson(
    const std::vector<CoxData>& strata_data,
    std::optional<Eigen::VectorXd> warm_start_beta,
    bool smart_cold_start,
    const FixedParamSpec& fixed_spec,
    bool estimate_only,
    int maxit,
    double tol,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt)
{
    if (strata_data.empty()) return CoxFitResult();
    const int p = (int)strata_data[0].p;
    require_length(warm_start_beta, p, "warm_start_beta");
    require_square_matrix(warm_start_fisher_info, p, "warm_start_fisher_info");
    Eigen::VectorXd beta = Eigen::VectorXd::Zero(p);
    if (warm_start_beta.has_value()) {
        const Eigen::VectorXd& sb = *warm_start_beta;
        for (int q = 0; q < p; ++q) beta[q] = sb[q];
    } else if (smart_cold_start) {
        int total_n = 0;
        for (const auto& sd : strata_data) total_n += sd.n;
        Eigen::MatrixXd X_full(total_n, p);
        Eigen::VectorXd log_y(total_n);
        int offset = 0;
        for (const auto& sd : strata_data) {
            X_full.block(offset, 0, sd.n, p) = sd.X;
            for (int i = 0; i < sd.n; ++i) log_y[offset + i] = std::log(std::max(sd.y[i], 1e-8));
            offset += sd.n;
        }
        beta = -safe_ols_solve(X_full, log_y);
    }
    beta = apply_fixed_values(beta, fixed_spec);

    std::vector<CoxWorkspace> workspaces = make_cox_workspaces(strata_data);
    Eigen::VectorXd beta_candidate(p);
    std::vector<double> beta_cand_vec(p);
    std::vector<double> beta_vec(p);
    
    Eigen::VectorXd total_grad(p);
    Eigen::MatrixXd total_hess(p, p);

    double old_ll = 1e300;
    int iter = 0;
    // Distinguishes the true (objective-value-based, by design -- see
    // res.gradient_norm's comment below) convergence break from the failure
    // breaks further down, both of which can also fire at iter < maxit.
    // optimizer_diagnostics_report.md TODO-4.
    bool converged_by_tol = false;

    for (iter = 0; iter < maxit; ++iter) {
        edi_check_R_user_interrupt_every(iter);
        total_grad.setZero();
        total_hess.setZero();
        double ll = 0.0;

        for (int q = 0; q < p; ++q) beta_vec[q] = beta[q];

        for (std::size_t s = 0; s < strata_data.size(); ++s) {
            const CoxData& sd = strata_data[s];
            CoxWorkspace& ws = workspaces[s];
            ll += compute_cox_ll_grad_hess_fast(sd, beta_vec, ws.grad, ws.hess, false, ws);
            total_grad.noalias() += ws.grad;
            total_hess.noalias() += ws.hess;
        }

        if (std::abs(old_ll - ll) < tol) { converged_by_tol = true; break; }
        old_ll = ll;

        Eigen::MatrixXd H;
        if (iter == 0 && warm_start_fisher_info.has_value()) {
            H = *warm_start_fisher_info;
            if (H.rows() != p || H.cols() != p) {
                H = total_hess;
            }
        } else {
            H = total_hess;
        }

        if (!H.allFinite() || !total_grad.allFinite()) break;

        for (int i = 0; i < (int)fixed_spec.fixed_idx.size(); ++i) {
            int idx = fixed_spec.fixed_idx[i];
            total_grad[idx] = 0.0;
            H.row(idx).setZero();
            H.col(idx).setZero();
            H(idx, idx) = 1.0;
        }

        Eigen::LDLT<Eigen::MatrixXd> ldlt(H);
        if (ldlt.info() != Eigen::Success) break;
        const Eigen::VectorXd delta = ldlt.solve(total_grad);
        if (!delta.allFinite()) break;

        // Step-halving line search: ensure the neg log-likelihood decreases.
        static const int kMaxHalvings = 10;
        auto eval_ll_candidate = [&](double step) -> double {
            for (int q = 0; q < p; ++q) beta_candidate[q] = beta[q] - step * delta[q];
            for (int fi = 0; fi < (int)fixed_spec.fixed_idx.size(); ++fi)
                beta_candidate[fixed_spec.fixed_idx[fi]] = fixed_spec.fixed_values[fi];
            for (int q = 0; q < p; ++q) beta_cand_vec[q] = beta_candidate[q];
            double ll_c = 0.0;
            for (std::size_t s = 0; s < strata_data.size(); ++s)
                ll_c += compute_cox_neg_ll_only(strata_data[s], beta_cand_vec, workspaces[s]);
            return ll_c;
        };

        double step = 1.0;
        double ll_candidate = eval_ll_candidate(step);
        for (int h = 0; h < kMaxHalvings && ll_candidate >= ll; ++h) {
            edi_check_R_user_interrupt_every(h);
            step *= 0.5;
            ll_candidate = eval_ll_candidate(step);
        }
        // Survey 2 (optimize_likelihood_newton_false_nonconvergence.md): beta was
        // assigned unconditionally, so a candidate that did not decrease the
        // negative log-likelihood could be accepted and one DGP-2 fit diverged to
        // bT = 166 while reporting converged = TRUE. Reject a clearly
        // non-decreasing (or non-finite) candidate after the step-halving and
        // stop at the current beta (converged stays FALSE, old_ll still belongs
        // to beta). A candidate within `tol` of ll is still taken, so fits at the
        // optimum keep their previous trajectory and the |old_ll - ll| < tol
        // convergence test fires on the next pass as before.
        if (!(ll_candidate < ll + tol)) break;
        beta = beta_candidate;
    }

    CoxFitResult res;
    res.beta.assign(beta.data(), beta.data() + p);
    res.neg_ll = old_ll;
    // NOT redefined to gradient-norm-based (optimizer_diagnostics_report.md
    // TODO-4): this optimizer's own convergence check is intentionally
    // objective-value-based (|old_ll - ll| < tol), not gradient-based (see
    // res.gradient_norm's comment below) -- gradient_norm is exposed as a
    // genuinely independent diagnostic, not the convergence criterion
    // itself. `iter < maxit` alone was a real bug though: it also reported
    // converged=TRUE for the failure breaks below (non-finite
    // gradient/Hessian, singular Hessian), which can fire at iter < maxit
    // too -- fixed via the explicit converged_by_tol flag.
    res.converged = converged_by_tol;
    res.num_iter = iter;
    res.hit_iteration_cap = !converged_by_tol && (iter >= maxit);
    res.hess_mat = total_hess;
    // Reuses total_hess, already built above -- no new computation
    // (optimizer_diagnostics_report.md TODO-1).
    res.gradient_norm = total_grad.norm();

    if (!estimate_only) {
        Eigen::MatrixXd H_free = subset_matrix(res.hess_mat, fixed_spec.free_idx, fixed_spec.free_idx);
        Eigen::FullPivLU<Eigen::MatrixXd> lu(H_free);
        if (lu.isInvertible()) {
            Eigen::MatrixXd vcov_free = lu.inverse();
            res.vcov = expand_free_covariance(p, fixed_spec, vcov_free, true);
        } else {
            res.vcov = Eigen::MatrixXd::Constant(p, p, std::numeric_limits<double>::quiet_NaN());
        }
    }

    return res;
}

class StratifiedCoxObjective {
    const std::vector<CoxData>& m_strata;
    const int m_p;
    mutable std::vector<CoxWorkspace> m_workspaces;
public:
    StratifiedCoxObjective(const std::vector<CoxData>& strata, int p)
        : m_strata(strata), m_p(p), m_workspaces(make_cox_workspaces(strata)) {}

    double operator()(const Eigen::VectorXd& par, Eigen::VectorXd& grad) {
        std::vector<double> beta(par.data(), par.data() + m_p);
        double nll = 0.0;
        grad.setZero();
        for (std::size_t s = 0; s < m_strata.size(); ++s) {
            const CoxData& sd = m_strata[s];
            CoxWorkspace& ws = m_workspaces[s];
            nll += compute_cox_ll_grad_hess_fast(sd, beta, ws.grad, ws.hess, true, ws);
            grad.noalias() += ws.grad;
        }
        return nll;
    }

    Eigen::MatrixXd hessian(const Eigen::VectorXd& par) {
        std::vector<double> beta(par.data(), par.data() + m_p);
        Eigen::MatrixXd h(m_p, m_p);
        h.setZero();
        for (std::size_t s = 0; s < m_strata.size(); ++s) {
            const CoxData& sd = m_strata[s];
            CoxWorkspace& ws = m_workspaces[s];
            compute_cox_ll_grad_hess_fast(sd, beta, ws.grad, ws.hess, false, ws);
            h.noalias() += ws.hess;
        }
        return h;
    }
};

CoxFitResult cox_lbfgs(
    const std::vector<CoxData>& strata_data,
    std::optional<Eigen::VectorXd> warm_start_beta,
    bool smart_cold_start,
    const FixedParamSpec& fixed_spec,
    bool estimate_only,
    int maxit,
    double tol,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt)
{
    if (strata_data.empty()) return CoxFitResult();
    const int p = (int)strata_data[0].p;
    require_length(warm_start_beta, p, "warm_start_beta");
    require_square_matrix(warm_start_fisher_info, p, "warm_start_fisher_info");
    Eigen::VectorXd par = Eigen::VectorXd::Zero(p);
    if (warm_start_beta.has_value()) {
        const Eigen::VectorXd& sb = *warm_start_beta;
        for (int q = 0; q < p; ++q) par[q] = sb[q];
    } else if (smart_cold_start) {
        int total_n = 0;
        for (const auto& sd : strata_data) total_n += sd.n;
        Eigen::MatrixXd X_full(total_n, p);
        Eigen::VectorXd log_y(total_n);
        int offset = 0;
        for (const auto& sd : strata_data) {
            X_full.block(offset, 0, sd.n, p) = sd.X;
            for (int i = 0; i < sd.n; ++i) log_y[offset + i] = std::log(std::max(sd.y[i], 1e-8));
            offset += sd.n;
        }
        par = -safe_ols_solve(X_full, log_y);
    }
    par = apply_fixed_values(par, fixed_spec);

    StratifiedCoxObjective obj(strata_data, p);
    Eigen::MatrixXd info_start;
    Eigen::MatrixXd* info_start_ptr = nullptr;
    if (warm_start_fisher_info.has_value()) {
        info_start = *warm_start_fisher_info;
        info_start_ptr = &info_start;
    }

    LikelihoodFitResult fit = optimize_fixed_likelihood(obj, par, fixed_spec, maxit, tol, "lbfgs", "lbfgs", 0, info_start_ptr);

    CoxFitResult res;
    res.beta.assign(fit.params.data(), fit.params.data() + p);
    res.neg_ll    = fit.value;
    // Unlike cox_newton_raphson's objective-value-based criterion, this path
    // goes through the shared LBFGS machinery, so `converged` here IS
    // gradient-norm-based (optimizer_diagnostics_report.md TODO-4).
    res.converged = fit.converged;
    res.num_iter = fit.niter;
    res.hit_iteration_cap = fit.hit_iteration_cap;
    res.gradient_norm = fit.gradient_norm;

    if (!estimate_only && (fit.converged || true)) { // Always try to get Hessian if not estimate_only
        res.hess_mat = obj.hessian(fit.params);
        Eigen::MatrixXd H_free = subset_matrix(res.hess_mat, fixed_spec.free_idx, fixed_spec.free_idx);
        Eigen::FullPivLU<Eigen::MatrixXd> lu(H_free);
        if (lu.isInvertible()) {
            Eigen::MatrixXd vcov_free = lu.inverse();
            res.vcov = expand_free_covariance(p, fixed_spec, vcov_free, true);
        } else {
            res.vcov = Eigen::MatrixXd::Constant(p, p, std::numeric_limits<double>::quiet_NaN());
        }
    }
    return res;
}

CoxFitResult cox_fit(
    const std::vector<CoxData>& strata_data,
    std::optional<Eigen::VectorXd> warm_start_beta,
    bool smart_cold_start,
    const FixedParamSpec& fixed_spec,
    bool estimate_only,
    int maxit,
    double tol,
    const std::string& optimization_alg,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt)
{
    // Without events the partial likelihood is flat at every coefficient. A non-finite covariate or warm start makes
    // every risk-set sum NaN, so the likelihood terms would be skipped and the fit would "converge" on a flat zero
    // (v1.0.7-TODO-208). Both return the unavailable result: NaN coefficients, not converged.
    const bool no_events = std::none_of(strata_data.begin(), strata_data.end(), [](const CoxData& data) {
        return !data.unique_event_times.empty();
    });
    const bool non_finite_input =
        std::any_of(strata_data.begin(), strata_data.end(), [](const CoxData& data) {
            return !data.X.allFinite();
        }) ||
        (warm_start_beta.has_value() && !warm_start_beta->allFinite());
    if (!strata_data.empty() && (no_events || non_finite_input)) {
        const int p = strata_data.front().p;
        require_length(warm_start_beta, p, "warm_start_beta");
        require_square_matrix(warm_start_fisher_info, p, "warm_start_fisher_info");
        const double na = std::numeric_limits<double>::quiet_NaN();
        CoxFitResult unavailable;
        unavailable.beta.assign(p, na);
        if (!estimate_only) {
            unavailable.vcov = Eigen::MatrixXd::Constant(p, p, na);
            unavailable.hess_mat = Eigen::MatrixXd::Constant(p, p, na);
        }
        return unavailable;
    }
    CoxFitResult fit = optimization_alg == "lbfgs"
        ? cox_lbfgs(strata_data, warm_start_beta, smart_cold_start, fixed_spec,
                    estimate_only, maxit, tol, warm_start_fisher_info)
        : cox_newton_raphson(strata_data, warm_start_beta, smart_cold_start, fixed_spec,
                             estimate_only, maxit, tol, warm_start_fisher_info);
    if (!fit.converged && !fit.beta.empty() &&
        std::all_of(fit.beta.begin(), fit.beta.end(), [](double b) { return std::isfinite(b); })) {
        // The final accepted step may have changed beta after the saved
        // Hessian, so evaluate the diagnostic at the returned coefficients.
        const Eigen::Index p = static_cast<Eigen::Index>(fit.beta.size());
        const Eigen::Map<const Eigen::VectorXd> beta(fit.beta.data(), p);
        StratifiedCoxObjective obj(strata_data, p);
        const Eigen::MatrixXd information = obj.hessian(beta);
        if (information.allFinite()) {
            Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> solver(
                0.5 * (information + information.transpose()), Eigen::EigenvaluesOnly);
            if (solver.info() == Eigen::Success) {
                fit.min_eigenvalue_information = solver.eigenvalues().minCoeff();
            }
        }
    }
    return fit;
}

// Case-weighted fits only (v1.1.0-TODO-320): full Newton steps from cox_fit()'s
// solution until the score norm is below `gtol`. cox_newton_raphson stops on a
// change of the partial log-likelihood below `tol`, which can leave the
// coefficients ~1e-8 from the optimum; the weighted Bayesian-bootstrap refits
// are held to survival::coxph()'s optimum, so they get these extra steps. A
// step is kept only when it lowers the score norm without raising the negative
// log-likelihood beyond rounding. An aliased column (e.g. a covariate constant
// within every stratum, where survival::coxph() reports NA) marks the fit not
// converged: it is detected on the information at beta = 0, which is singular
// relative to its scale only under aliasing (a coefficient diverging under a
// monotone likelihood also shrinks the information at the solution, and
// survival::coxph() still returns that fit, so the check is not made there).
// Updates beta, neg_ll, hess_mat, vcov and gradient_norm.
void cox_weighted_newton_polish(const std::vector<CoxData>& strata_data, CoxFitResult& fit,
                                const FixedParamSpec& fixed_spec, bool estimate_only, double gtol = 1e-10) {
    if (strata_data.empty() || fit.beta.empty() ||
        !std::all_of(fit.beta.begin(), fit.beta.end(), [](double b) { return std::isfinite(b); })) return;
    const int p = (int)fit.beta.size();
    std::vector<CoxWorkspace> workspaces = make_cox_workspaces(strata_data);
    auto eval = [&](const std::vector<double>& beta, Eigen::VectorXd& g, Eigen::MatrixXd& h) {
        g.setZero(p); h.setZero(p, p);
        double nll = 0.0;
        for (std::size_t s = 0; s < strata_data.size(); ++s) {
            CoxWorkspace& ws = workspaces[s];
            nll += compute_cox_ll_grad_hess_fast(strata_data[s], beta, ws.grad, ws.hess, false, ws);
            g.noalias() += ws.grad;
            h.noalias() += ws.hess;
        }
        for (int i = 0; i < (int)fixed_spec.fixed_idx.size(); ++i) g[fixed_spec.fixed_idx[i]] = 0.0;
        return nll;
    };
    std::vector<double> beta = fit.beta, cand(p);
    Eigen::VectorXd g(p), g_c(p);
    Eigen::MatrixXd h(p, p), h_c(p, p);
    {
        eval(std::vector<double>(p, 0.0), g, h);
        const Eigen::MatrixXd H0 = subset_matrix(h, fixed_spec.free_idx, fixed_spec.free_idx);
        if (H0.size() > 0) {
            Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es0(0.5 * (H0 + H0.transpose()), Eigen::EigenvaluesOnly);
            if (es0.info() != Eigen::Success ||
                !(es0.eigenvalues().minCoeff() > 1e-10 * std::max(1e-300, es0.eigenvalues().maxCoeff()))) {
                fit.converged = false;
                return;
            }
        }
    }
    double nll = eval(beta, g, h);
    double gnorm = g.norm();
    for (int it = 0; it < 10 && std::isfinite(nll) && std::isfinite(gnorm) && gnorm >= gtol; ++it) {
        Eigen::MatrixXd H = h;
        for (int i = 0; i < (int)fixed_spec.fixed_idx.size(); ++i) {
            const int idx = fixed_spec.fixed_idx[i];
            H.row(idx).setZero(); H.col(idx).setZero(); H(idx, idx) = 1.0;
        }
        Eigen::LLT<Eigen::MatrixXd> llt(H);
        if (llt.info() != Eigen::Success) break;
        const Eigen::VectorXd step = llt.solve(g);
        if (!step.allFinite()) break;
        for (int q = 0; q < p; ++q) cand[q] = beta[q] - step[q];
        const double nll_c = eval(cand, g_c, h_c);
        const double gnorm_c = g_c.norm();
        if (!std::isfinite(nll_c) || !std::isfinite(gnorm_c) || gnorm_c >= gnorm ||
            nll_c > nll + 1e-12 * std::max(1.0, std::abs(nll))) break;
        beta = cand; g = g_c; h = h_c; nll = nll_c; gnorm = gnorm_c;
    }
    fit.beta = beta;
    fit.neg_ll = nll;
    fit.hess_mat = h;
    fit.gradient_norm = gnorm;
    Eigen::MatrixXd H_free = subset_matrix(h, fixed_spec.free_idx, fixed_spec.free_idx);
    if (!estimate_only) {
        Eigen::FullPivLU<Eigen::MatrixXd> lu(H_free);
        fit.vcov = lu.isInvertible()
            ? expand_free_covariance(p, fixed_spec, Eigen::MatrixXd(lu.inverse()), true)
            : Eigen::MatrixXd::Constant(p, p, std::numeric_limits<double>::quiet_NaN());
    }
}

// Lin-Wei (1989) score residuals of the Breslow partial likelihood at `beta`
// (v1.1.0-TODO-294 plan TODO-20): an n_total x p matrix, = survival's
// residuals(coxph(ties = "breslow"), type = "score") (times the case weight for a
// weighted fit, as residuals(type = "dfbeta", weighted = TRUE) / vcov). Row order:
// `row_map == nullptr` keeps the single-stratum convention (row = stratum offset +
// the subject's input index within its stratum, i.e. input order for one stratum);
// with `row_map`, row_map[s][j] is the original input row of stratum s's j-th
// input subject, so the rows come back in the caller's order across strata.
Eigen::MatrixXd compute_cox_score_residuals(
    const std::vector<CoxData>& strata_data,
    const std::vector<double>& beta,
    const std::vector<std::vector<int>>* row_map = nullptr)
{
    int n_total = 0;
    for (const CoxData& sd : strata_data) n_total += sd.n;
    const int p = (int)beta.size();
    Eigen::Map<const Eigen::VectorXd> beta_map(beta.data(), p);

    Eigen::MatrixXd U(n_total, p);
    U.setZero();

    int row_offset = 0;
    std::size_t stratum = 0;
    for (const CoxData& sd : strata_data) {
        const int ns = sd.n;
        if (row_map != nullptr && (stratum >= row_map->size() || (int)(*row_map)[stratum].size() != ns))
            throw std::invalid_argument("row_map does not match the strata.");
        Eigen::VectorXd eta = sd.X * beta_map;
        const int n_events = (int)sd.unique_event_times.size();
        Eigen::VectorXd risk_max(n_events);
        Eigen::MatrixXd ek(p, n_events);
        Eigen::VectorXd cum_A(n_events);
        Eigen::MatrixXd cum_B(p, n_events);
        double max_eta = -std::numeric_limits<double>::infinity();
        double r_exp = 0.0;
        Eigen::VectorXd r_x_exp = Eigen::VectorXd::Zero(p);

        // Add subjects in reverse time order. Subtracting a dominant early
        // subject from the full risk sum can erase the later risk sets.
        int j = ns - 1;
        for (int k = n_events - 1; k >= 0; --k) {
            double tk = sd.unique_event_times[k];
            while (j >= 0 && sd.y[j] >= tk) {
                if (eta[j] > max_eta) {
                    double rescale = std::exp(max_eta - eta[j]);
                    r_exp *= rescale;
                    r_x_exp *= rescale;
                    max_eta = eta[j];
                }
                double weight = sd.weight(j) * std::exp(eta[j] - max_eta);
                r_exp += weight;
                r_x_exp += weight * sd.X.row(j).transpose();
                --j;
            }
            risk_max[k] = max_eta;
            ek.col(k) = r_x_exp / r_exp;
            cum_A[k] = sd.event_wsum[k] / r_exp;
            cum_B.col(k) = cum_A[k] * ek.col(k);
        }

        // Store each cumulative hazard in the scale of its current risk set.
        // The maximum is nonincreasing in forward time, so this factor is <= 1.
        for (int k = 1; k < n_events; ++k) {
            double rescale = std::exp(risk_max[k] - risk_max[k - 1]);
            cum_A[k] += rescale * cum_A[k - 1];
            cum_B.col(k) += rescale * cum_B.col(k - 1);
        }

        for (int i = 0; i < ns; ++i) {
            double yi = sd.y[i];
            double di = sd.dead[i];

            int k_last = -1;
            if (n_events > 0) {
                int lo = 0, hi = n_events - 1;
                while (lo <= hi) {
                    int mid = (lo + hi) / 2;
                    if (sd.unique_event_times[mid] <= yi) { k_last = mid; lo = mid + 1; }
                    else hi = mid - 1;
                }
            }
            double ei = (k_last >= 0) ? std::exp(eta[i] - risk_max[k_last]) : 0.0;
            double A_i = (k_last >= 0) ? cum_A[k_last] : 0.0;
            // Weighted fits: the subject's score residual times its case weight,
            // as survival::residuals.coxph(type = "dfbeta", weighted = TRUE).
            const double wi = sd.weight(i);
            const int out_row = (row_map != nullptr) ? (*row_map)[stratum][sd.input_idx[i]] : row_offset + sd.input_idx[i];
            for (int q = 0; q < p; ++q) {
                double B_iq    = (k_last >= 0) ? cum_B(q, k_last) : 0.0;
                double e_yi_q  = (di > 0.5 && k_last >= 0) ? ek(q, k_last) : 0.0;
                U(out_row, q) =
                    wi * ((sd.X(i, q) - e_yi_q) * di - ei * (sd.X(i, q) * A_i - B_iq));
            }
        }
        row_offset += ns;
        ++stratum;
    }
    return U;
}

Eigen::MatrixXd compute_robust_vcov(
    const std::vector<CoxData>& strata_data,
    const std::vector<double>& beta,
    const Eigen::MatrixXd& H_inv,
    const std::vector<int>& cluster,
    const FixedParamSpec& fixed_spec,
    const std::vector<std::vector<int>>* row_map = nullptr,
    Eigen::MatrixXd* score_residuals_out = nullptr)
{
    const int p = (int)beta.size();
    const Eigen::MatrixXd U = compute_cox_score_residuals(strata_data, beta, row_map);
    const int n_total = (int)U.rows();
    if ((int)cluster.size() != n_total) throw std::invalid_argument("cluster must have one entry per row of X.");
    if (score_residuals_out != nullptr) *score_residuals_out = U;

    std::unordered_map<int, Eigen::VectorXd> cluster_scores;
    cluster_scores.reserve(cluster.size());
    for (int i = 0; i < n_total; ++i) {
        int c = cluster[i];
        auto [it, inserted] = cluster_scores.try_emplace(c, U.row(i).transpose());
        if (!inserted) it->second += U.row(i).transpose();
    }

    Eigen::MatrixXd B = Eigen::MatrixXd::Zero(p, p);
    for (auto& kv : cluster_scores) B += kv.second * kv.second.transpose();
    if (fixed_spec.has_fixed) {
        // Fixed rows of H_inv are NaN by convention. Restrict the sandwich
        // to estimated parameters so those NaNs cannot contaminate free SEs.
        Eigen::MatrixXd H_inv_free = subset_matrix(H_inv, fixed_spec.free_idx, fixed_spec.free_idx);
        Eigen::MatrixXd B_free = subset_matrix(B, fixed_spec.free_idx, fixed_spec.free_idx);
        return expand_free_covariance(p, fixed_spec, H_inv_free * B_free * H_inv_free, true);
    }
    return H_inv * B * H_inv;
}

} // namespace

// Portable core (unstratified, no cluster-robust vcov -- those two options
// stay R-facing-only for now): builds the same single-stratum CoxData cox_fit
// already needs and returns a plain edi::ResultMap. cox_fit/CoxData/
// CoxFitResult stay inside the anonymous namespace above; that's fine since
// this call happens within the same translation unit.
edi::ResultMap fast_coxph_regression_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXd>& dead,
    std::optional<Eigen::VectorXd> warm_start_beta = std::nullopt,
    bool smart_cold_start = true,
    bool estimate_only = false,
    int maxit = 100,  // Survey 2: was 20 (cap exits 1-3 iterations short)
    double tol = 1e-9,
    std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
    std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
    std::string optimization_alg = "newton_raphson",
    std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt
) {
    int p = (int)X.cols();
    FixedParamSpec fixed_spec = make_fixed_param_spec(p, fixed_idx, fixed_values);
    std::vector<CoxData> strata_data;
    strata_data.emplace_back(y, dead, X);
    CoxFitResult fit = cox_fit(
        strata_data, warm_start_beta, smart_cold_start, fixed_spec, estimate_only,
        maxit, tol, optimization_alg, warm_start_fisher_info);
    Eigen::Map<const Eigen::VectorXd> coef_r(fit.beta.data(), p);
    if (estimate_only) {
        return edi::ResultMap()
            .set("coefficients", coef_r)
            .set("converged", fit.converged)
            .set("neg_ll", fit.neg_ll)
            .set("num_iter", fit.num_iter)
            .set("hit_iteration_cap", fit.hit_iteration_cap)
            .set("fisher_information", fit.hess_mat)
            .set("gradient_norm", fit.gradient_norm)
            .set("min_eigenvalue_information", fit.min_eigenvalue_information);
    }
    return edi::ResultMap()
        .set("coefficients", coef_r)
        .set("vcov", fit.vcov)
        .set("converged", fit.converged)
        .set("neg_ll", fit.neg_ll)
        .set("num_iter", fit.num_iter)
            .set("hit_iteration_cap", fit.hit_iteration_cap)
        .set("fisher_information", fit.hess_mat)
        .set("gradient_norm", fit.gradient_norm)
        .set("min_eigenvalue_information", fit.min_eigenvalue_information);
}

// Stratified sibling of fast_coxph_regression_internal above: groups rows by
// `strata` into one CoxData per stratum (mirroring
// build_stratified_cox_data_cache_cpp's grouping below, minus the XPtr
// caching) and fits a single shared beta jointly across strata via the same
// cox_fit() used by the unstratified path -- CoxData/CoxFitResult/cox_fit
// all already live above, portably, in this file's anonymous namespace.
// External linkage (like fast_coxph_regression_internal) so a separate
// Python binding translation unit can call it.
edi::ResultMap fast_stratified_coxph_regression_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXd>& dead,
    const Eigen::Ref<const Eigen::VectorXi>& strata,
    std::optional<Eigen::VectorXd> warm_start_beta = std::nullopt,
    bool smart_cold_start = true,
    bool estimate_only = false,
    int maxit = 100,  // Survey 2: was 20 (cap exits 1-3 iterations short)
    double tol = 1e-9,
    std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
    std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
    std::string optimization_alg = "newton_raphson",
    std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt
) {
    const int p = (int)X.cols();
    const int n = (int)X.rows();
    FixedParamSpec fixed_spec = make_fixed_param_spec(p, fixed_idx, fixed_values);

    std::map<int, std::vector<int>> strata_map;
    for (int i = 0; i < n; ++i) strata_map[strata[i]].push_back(i);
    RowMajorMatrixXd X_rm = X;
    std::vector<CoxData> strata_data;
    strata_data.reserve(strata_map.size());
    for (auto const& kv : strata_map) {
        const std::vector<int>& idx = kv.second;
        const int ns = (int)idx.size();
        Eigen::VectorXd y_s(ns), dead_s(ns);
        RowMajorMatrixXd X_s(ns, p);
        for (int ii = 0; ii < ns; ++ii) {
            int id = idx[ii];
            y_s[ii] = y[id]; dead_s[ii] = dead[id]; X_s.row(ii) = X_rm.row(id);
        }
        strata_data.emplace_back(y_s, dead_s, X_s);
    }

    CoxFitResult fit = cox_fit(
        strata_data, warm_start_beta, smart_cold_start, fixed_spec, estimate_only,
        maxit, tol, optimization_alg, warm_start_fisher_info);
    Eigen::Map<const Eigen::VectorXd> coef_r(fit.beta.data(), p);
    if (estimate_only) {
        return edi::ResultMap()
            .set("coefficients", coef_r)
            .set("converged", fit.converged)
            .set("neg_ll", fit.neg_ll)
            .set("num_iter", fit.num_iter)
            .set("hit_iteration_cap", fit.hit_iteration_cap)
            .set("fisher_information", fit.hess_mat)
            .set("gradient_norm", fit.gradient_norm)
            .set("min_eigenvalue_information", fit.min_eigenvalue_information);
    }
    return edi::ResultMap()
        .set("coefficients", coef_r)
        .set("vcov", fit.vcov)
        .set("converged", fit.converged)
        .set("neg_ll", fit.neg_ll)
        .set("num_iter", fit.num_iter)
            .set("hit_iteration_cap", fit.hit_iteration_cap)
        .set("fisher_information", fit.hess_mat)
        .set("gradient_norm", fit.gradient_norm)
        .set("min_eigenvalue_information", fit.min_eigenvalue_information);
}

#ifndef EDI_CORE_ONLY
// Case weights for the R-facing fitters (v1.1.0-TODO-320): NULL = unweighted.
// Weights must be finite and non-negative, one per row.
static std::optional<Eigen::VectorXd> cox_case_weights_or_null(Nullable<NumericVector> weights, int n) {
    if (weights.isNull()) return std::nullopt;
    NumericVector w_r(weights);
    if ((int)w_r.size() != n) Rcpp::stop("weights must have one entry per row of X.");
    Eigen::VectorXd w(n);
    for (int i = 0; i < n; ++i) {
        if (!std::isfinite(w_r[i]) || w_r[i] < 0.0) Rcpp::stop("weights must be finite and non-negative.");
        w[i] = w_r[i];
    }
    return w;
}

// [[Rcpp::export]]
SEXP build_cox_data_cache_cpp(const Eigen::MatrixXd& X, const Eigen::VectorXd& y, const Eigen::VectorXd& dead) {
    // unique_ptr until XPtr owns it: a throw while filling it must not leak (v1.1.0-TODO-275).
    auto data = std::make_unique<std::vector<CoxData>>();
    data->emplace_back(y, dead, X);
    return Rcpp::XPtr<std::vector<CoxData>>(data.release(), true);
}

// [[Rcpp::export]]
SEXP build_stratified_cox_data_cache_cpp(
    const Eigen::MatrixXd& X,
    const Eigen::VectorXd& y,
    const Eigen::VectorXd& dead,
    const Rcpp::IntegerVector& strata)
{
    const int n = (int)y.size();
    const int p = (int)X.cols();
    std::map<int, std::vector<int>> strata_map;
    for (int i = 0; i < n; ++i) strata_map[strata[i]].push_back(i);
    RowMajorMatrixXd X_rm = X;
    // unique_ptr until XPtr owns it: a throw while filling it must not leak (v1.1.0-TODO-275).
    auto data = std::make_unique<std::vector<CoxData>>();
    data->reserve(strata_map.size());
    for (auto const& [sid, idx] : strata_map) {
        const int ns = (int)idx.size();
        Eigen::VectorXd y_s(ns), dead_s(ns);
        RowMajorMatrixXd X_s(ns, p);
        for (int ii = 0; ii < ns; ++ii) {
            int id = idx[ii];
            y_s[ii] = y[id]; dead_s[ii] = dead[id]; X_s.row(ii) = X_rm.row(id);
        }
        data->emplace_back(y_s, dead_s, X_s);
    }
    return Rcpp::XPtr<std::vector<CoxData>>(data.release(), true);
}

// [[Rcpp::export]]
List fast_coxph_regression_prebuilt_cpp(
    SEXP cox_data_xptr,
    Nullable<NumericVector> warm_start_beta = R_NilValue,
    bool smart_cold_start = true,
    bool estimate_only = false,
    int maxit = 100,  // Survey 2: was 20 (cap exits 1-3 iterations short)
    double tol = 1e-9,
    Nullable<IntegerVector> fixed_idx = R_NilValue,
    Nullable<NumericVector> fixed_values = R_NilValue,
    std::string optimization_alg = "newton_raphson",
    Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue)
{
    Rcpp::XPtr<std::vector<CoxData>> data_ptr(cox_data_xptr);
    const std::vector<CoxData>& strata_data = *data_ptr;
    if (strata_data.empty()) return List::create();
    const int p = strata_data[0].p;
    FixedParamSpec fixed_spec = make_fixed_param_spec(
        p,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values));
    CoxFitResult fit = cox_fit(
        strata_data,
        nullable_to_optional<Eigen::VectorXd>(warm_start_beta),
        smart_cold_start, fixed_spec, estimate_only, maxit, tol, optimization_alg,
        nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info));
    Eigen::Map<const Eigen::VectorXd> coef_r(fit.beta.data(), p);
    if (estimate_only) {
        return edi::to_rcpp_list(edi::ResultMap()
            .set("coefficients", coef_r)
            .set("converged", fit.converged)
            .set("neg_ll", fit.neg_ll)
            .set("num_iter", fit.num_iter)
            .set("hit_iteration_cap", fit.hit_iteration_cap)
            .set("fisher_information", fit.hess_mat)
            .set("gradient_norm", fit.gradient_norm)
            .set("min_eigenvalue_information", fit.min_eigenvalue_information));
    }
    return edi::to_rcpp_list(edi::ResultMap()
        .set("coefficients", coef_r)
        .set("vcov", fit.vcov)
        .set("converged", fit.converged)
        .set("neg_ll", fit.neg_ll)
        .set("num_iter", fit.num_iter)
            .set("hit_iteration_cap", fit.hit_iteration_cap)
        .set("fisher_information", fit.hess_mat)
        .set("gradient_norm", fit.gradient_norm)
        .set("min_eigenvalue_information", fit.min_eigenvalue_information));
}

// [[Rcpp::export]]
List fast_coxph_regression_cpp(const Eigen::MatrixXd& X, const Eigen::VectorXd& y, const Eigen::VectorXd& dead,
                               Nullable<NumericVector> warm_start_beta = R_NilValue,
                               bool smart_cold_start = true,
                               bool estimate_only = false,
                               int maxit = 100,  // Survey 2: was 20 (cap exits 1-3 iterations short)
                               double tol = 1e-9,
                               Nullable<IntegerVector> cluster = R_NilValue,
                               Nullable<IntegerVector> fixed_idx = R_NilValue,
                               Nullable<NumericVector> fixed_values = R_NilValue,
                               std::string optimization_alg = "newton_raphson",
                               Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
                               Nullable<NumericVector> weights = R_NilValue) {
    int p = (int)X.cols();
    FixedParamSpec fixed_spec = make_fixed_param_spec(
        p,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values));
    // `weights` (v1.1.0-TODO-320): case weights, as survival::coxph(weights =,
    // ties = "breslow"); with `cluster` the robust vcov is the weighted
    // (dfbeta, weighted = TRUE) sandwich.
    const std::optional<Eigen::VectorXd> case_w = cox_case_weights_or_null(weights, (int)y.size());
    std::vector<CoxData> strata_data;
    strata_data.emplace_back(y, dead, X, case_w.has_value() ? &(*case_w) : nullptr);
    CoxFitResult fit = cox_fit(
        strata_data,
        nullable_to_optional<Eigen::VectorXd>(warm_start_beta),
        smart_cold_start, fixed_spec, estimate_only, maxit, tol, optimization_alg,
        nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info));
    if (case_w.has_value() && fit.converged) cox_weighted_newton_polish(strata_data, fit, fixed_spec, estimate_only);
    Eigen::Map<const Eigen::VectorXd> coef_r(fit.beta.data(), p);
    if (estimate_only) {
        return edi::to_rcpp_list(edi::ResultMap()
            .set("coefficients", coef_r)
            .set("converged", fit.converged)
            .set("neg_ll", fit.neg_ll)
            .set("num_iter", fit.num_iter)
            .set("hit_iteration_cap", fit.hit_iteration_cap)
            .set("fisher_information", fit.hess_mat)
            .set("gradient_norm", fit.gradient_norm)
            .set("min_eigenvalue_information", fit.min_eigenvalue_information));
    }
    // With `cluster`: `vcov` is the Lin-Wei cluster sandwich (as before), and the
    // result also carries `vcov_model` (the inverse information) and
    // `score_residuals` (n x p Lin-Wei score residuals, input row order) for the
    // selectable robust SEs (v1.1.0-TODO-294 plan TODO-20).
    Eigen::MatrixXd score_res;
    Eigen::MatrixXd vcov_mat = fit.vcov;
    if (cluster.isNotNull()) {
        IntegerVector cl_r(cluster);
        if (cl_r.size() != y.size()) Rcpp::stop("cluster must have one entry per row of X.");
        vcov_mat = compute_robust_vcov(strata_data, fit.beta, fit.vcov, std::vector<int>(cl_r.begin(), cl_r.end()), fixed_spec,
                                       nullptr, &score_res);
    }
    edi::ResultMap res = edi::ResultMap()
        .set("coefficients", coef_r)
        .set("vcov", vcov_mat)
        .set("converged", fit.converged)
        .set("neg_ll", fit.neg_ll)
        .set("num_iter", fit.num_iter)
            .set("hit_iteration_cap", fit.hit_iteration_cap)
        .set("fisher_information", fit.hess_mat)
        .set("gradient_norm", fit.gradient_norm)
        .set("min_eigenvalue_information", fit.min_eigenvalue_information);
    if (cluster.isNotNull()) res.set("vcov_model", fit.vcov).set("score_residuals", score_res);
    return edi::to_rcpp_list(res);
}

// [[Rcpp::export]]
List fast_stratified_coxph_regression_cpp(
    const Eigen::MatrixXd& X,
    const Eigen::VectorXd& y,
    const Eigen::VectorXd& dead,
    const Rcpp::IntegerVector& strata,
    Nullable<NumericVector> warm_start_beta = R_NilValue,
    bool smart_cold_start = true,
    bool estimate_only = false,
    int maxit = 100,  // Survey 2: was 20 (cap exits 1-3 iterations short)
    double tol = 1e-9,
    Nullable<IntegerVector> fixed_idx = R_NilValue,
    Nullable<NumericVector> fixed_values = R_NilValue,
    std::string optimization_alg = "newton_raphson",
    Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
    Nullable<NumericVector> weights = R_NilValue,
    Nullable<IntegerVector> cluster = R_NilValue)
{
    const int n = (int)y.size();
    const int p = (int)X.cols();
    FixedParamSpec fixed_spec = make_fixed_param_spec(
        p,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values));
    // Case weights (v1.1.0-TODO-320), as survival::coxph(weights =, ties = "breslow") with strata().
    const std::optional<Eigen::VectorXd> case_w = cox_case_weights_or_null(weights, n);

    // Efficiently group by strata
    std::map<int, std::vector<int>> strata_map;
    for (int i = 0; i < n; ++i) strata_map[strata[i]].push_back(i);

    RowMajorMatrixXd X_rm = X;
    std::vector<CoxData> strata_data;
    strata_data.reserve(strata_map.size());
    std::vector<std::vector<int>> row_map;  // stratum -> original rows, for the score residuals
    row_map.reserve(strata_map.size());
    for (auto const& [sid, idx] : strata_map) {
        row_map.push_back(idx);
        const int ns = (int)idx.size();
        Eigen::VectorXd y_s(ns), dead_s(ns), w_s;
        RowMajorMatrixXd X_s(ns, p);
        if (case_w.has_value()) w_s.resize(ns);
        for (int ii = 0; ii < ns; ++ii) {
            int id = idx[ii];
            y_s[ii] = y[id]; dead_s[ii] = dead[id]; X_s.row(ii) = X_rm.row(id);
            if (case_w.has_value()) w_s[ii] = (*case_w)[id];
        }
        strata_data.emplace_back(y_s, dead_s, X_s, case_w.has_value() ? &w_s : nullptr);
    }

    CoxFitResult fit = cox_fit(
        strata_data,
        nullable_to_optional<Eigen::VectorXd>(warm_start_beta),
        smart_cold_start, fixed_spec, estimate_only, maxit, tol, optimization_alg,
        nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info));
    if (case_w.has_value() && fit.converged) cox_weighted_newton_polish(strata_data, fit, fixed_spec, estimate_only);
    Eigen::VectorXd coef_r(p);
    for (int q = 0; q < p; ++q) coef_r[q] = (p > 0 && !fit.beta.empty()) ? fit.beta[q] : NA_REAL;
    if (estimate_only) {
        return edi::to_rcpp_list(edi::ResultMap()
            .set("coefficients", coef_r)
            .set("converged", fit.converged)
            .set("neg_ll", fit.neg_ll)
            .set("num_iter", fit.num_iter)
            .set("hit_iteration_cap", fit.hit_iteration_cap)
            .set("fisher_information", fit.hess_mat)
            .set("gradient_norm", fit.gradient_norm)
            .set("min_eigenvalue_information", fit.min_eigenvalue_information));
    }
    // `cluster` (v1.1.0-TODO-294 plan TODO-20): as the unstratified fitter, `vcov`
    // becomes the Lin-Wei cluster sandwich summed over strata (survival::coxph(... +
    // strata(s), cluster = id)), with `vcov_model` and the n x p `score_residuals`
    // (input row order) added. Without it the result is unchanged.
    Eigen::MatrixXd score_res;
    Eigen::MatrixXd vcov_mat = fit.vcov;
    if (cluster.isNotNull()) {
        IntegerVector cl_r(cluster);
        if (cl_r.size() != n) Rcpp::stop("cluster must have one entry per row of X.");
        if (p > 0 && !fit.beta.empty())
            vcov_mat = compute_robust_vcov(strata_data, fit.beta, fit.vcov, std::vector<int>(cl_r.begin(), cl_r.end()),
                                           fixed_spec, &row_map, &score_res);
    }
    edi::ResultMap res = edi::ResultMap()
        .set("coefficients", coef_r)
        .set("vcov", vcov_mat)
        .set("converged", fit.converged)
        .set("neg_ll", fit.neg_ll)
        .set("num_iter", fit.num_iter)
            .set("hit_iteration_cap", fit.hit_iteration_cap)
        .set("fisher_information", fit.hess_mat)
        .set("gradient_norm", fit.gradient_norm)
        .set("min_eigenvalue_information", fit.min_eigenvalue_information);
    if (cluster.isNotNull()) res.set("vcov_model", fit.vcov).set("score_residuals", score_res);
    return edi::to_rcpp_list(res);
}

// Lin-Wei score residuals at a given beta (v1.1.0-TODO-294 plan TODO-20): the
// n x p matrix of survival's residuals(coxph(ties = "breslow"), type = "score"),
// rows in input order. `strata` (optional) gives the stratified partial
// likelihood (residuals of coxph(... + strata(s))); `weights` (optional case
// weights) multiplies each row by its weight, as residuals(type = "dfbeta",
// weighted = TRUE) does before the vcov multiply. colSums equal the total score
// (get_coxph_score_cpp() / get_stratified_coxph_score_cpp()). Internal.
// [[Rcpp::export]]
Eigen::MatrixXd get_coxph_score_residuals_cpp(const Eigen::MatrixXd& X, const Eigen::VectorXd& y, const Eigen::VectorXd& dead,
                                              const Eigen::VectorXd& beta,
                                              Nullable<IntegerVector> strata = R_NilValue,
                                              Nullable<NumericVector> weights = R_NilValue) {
    const int n = (int)y.size();
    const int p = (int)X.cols();
    if (X.rows() != n || dead.size() != n) Rcpp::stop("X, y and dead must have the same number of rows.");
    if (beta.size() != p) Rcpp::stop("beta must have length ncol(X).");
    const std::optional<Eigen::VectorXd> case_w = cox_case_weights_or_null(weights, n);
    std::map<int, std::vector<int>> strata_map;
    if (strata.isNotNull()) {
        IntegerVector s_r(strata);
        if (s_r.size() != n) Rcpp::stop("strata must have one entry per row of X.");
        for (int i = 0; i < n; ++i) strata_map[s_r[i]].push_back(i);
    } else {
        std::vector<int> all(n);
        std::iota(all.begin(), all.end(), 0);
        strata_map[0] = all;
    }
    RowMajorMatrixXd X_rm = X;
    std::vector<CoxData> strata_data;
    std::vector<std::vector<int>> row_map;
    strata_data.reserve(strata_map.size());
    row_map.reserve(strata_map.size());
    for (auto const& [sid, idx] : strata_map) {
        row_map.push_back(idx);
        const int ns = (int)idx.size();
        Eigen::VectorXd y_s(ns), dead_s(ns), w_s;
        RowMajorMatrixXd X_s(ns, p);
        if (case_w.has_value()) w_s.resize(ns);
        for (int ii = 0; ii < ns; ++ii) {
            const int id = idx[ii];
            y_s[ii] = y[id]; dead_s[ii] = dead[id]; X_s.row(ii) = X_rm.row(id);
            if (case_w.has_value()) w_s[ii] = (*case_w)[id];
        }
        strata_data.emplace_back(y_s, dead_s, X_s, case_w.has_value() ? &w_s : nullptr);
    }
    const std::vector<double> beta_vec(beta.data(), beta.data() + p);
    return compute_cox_score_residuals(strata_data, beta_vec, &row_map);
}

// [[Rcpp::export]]
Eigen::VectorXd get_coxph_score_cpp(const Eigen::MatrixXd& X, const Eigen::VectorXd& y, const Eigen::VectorXd& dead, const Eigen::VectorXd& beta) {
    std::vector<CoxData> strata_data; strata_data.emplace_back(y, dead, X);
    CoxWorkspace ws((int)y.size(), (int)X.cols());
    Eigen::VectorXd grad(beta.size());
    Eigen::MatrixXd hess(beta.size(), beta.size());
    std::vector<double> beta_vec(beta.data(), beta.data() + beta.size());
    compute_cox_ll_grad_hess_fast(strata_data[0], beta_vec, grad, hess, true, ws);
    return -grad;
}

// [[Rcpp::export]]
Eigen::MatrixXd get_coxph_hessian_cpp(const Eigen::MatrixXd& X, const Eigen::VectorXd& y, const Eigen::VectorXd& dead, const Eigen::VectorXd& beta) {
    std::vector<CoxData> strata_data; strata_data.emplace_back(y, dead, X);
    CoxWorkspace ws((int)y.size(), (int)X.cols());
    Eigen::VectorXd grad(beta.size());
    Eigen::MatrixXd hess(beta.size(), beta.size());
    std::vector<double> beta_vec(beta.data(), beta.data() + beta.size());
    compute_cox_ll_grad_hess_fast(strata_data[0], beta_vec, grad, hess, false, ws);
    return -hess;
}

// [[Rcpp::export]]
Eigen::VectorXd get_stratified_coxph_score_cpp(const Eigen::MatrixXd& X, const Eigen::VectorXd& y, const Eigen::VectorXd& dead, const Rcpp::IntegerVector& strata, const Eigen::VectorXd& beta) {
    const int n = (int)y.size(); const int p = (int)X.cols();
    std::map<int, std::vector<int>> strata_map; for (int i = 0; i < n; ++i) strata_map[strata[i]].push_back(i);
    std::vector<CoxData> strata_data; strata_data.reserve(strata_map.size());
    for (auto const& [sid, idx] : strata_map) {
        int ns = (int)idx.size(); Eigen::VectorXd ys(ns), ds(ns); Eigen::MatrixXd Xs(ns, p);
        for (int ii = 0; ii < ns; ++ii) { int id = idx[ii]; ys[ii] = y[id]; ds[ii] = dead[id]; Xs.row(ii) = X.row(id); }
        strata_data.emplace_back(ys, ds, Xs);
    }
    StratifiedCoxObjective obj(strata_data, p); Eigen::VectorXd grad(beta.size()); obj(beta, grad); return -grad;
}

// [[Rcpp::export]]
Eigen::MatrixXd get_stratified_coxph_hessian_cpp(const Eigen::MatrixXd& X, const Eigen::VectorXd& y, const Eigen::VectorXd& dead, const Rcpp::IntegerVector& strata, const Eigen::VectorXd& beta) {
    const int n = (int)y.size(); const int p = (int)X.cols();
    std::map<int, std::vector<int>> strata_map; for (int i = 0; i < n; ++i) strata_map[strata[i]].push_back(i);
    std::vector<CoxData> strata_data; strata_data.reserve(strata_map.size());
    for (auto const& [sid, idx] : strata_map) {
        int ns = (int)idx.size(); Eigen::VectorXd ys(ns), ds(ns); Eigen::MatrixXd Xs(ns, p);
        for (int ii = 0; ii < ns; ++ii) { int id = idx[ii]; ys[ii] = y[id]; ds[ii] = dead[id]; Xs.row(ii) = X.row(id); }
        strata_data.emplace_back(ys, ds, Xs);
    }
    StratifiedCoxObjective obj(strata_data, p); return -obj.hessian(beta);
}

//' Randomization/Bootstrap Reference Distribution of the Treatment Log-Hazard-Ratio for a
//' Treatment-Only Cox PH Model (C++ Backend, Single-Covariate)
//'
//' Builds an empirical reference (null or shifted-null) distribution of the treatment
//' log-hazard-ratio \eqn{\hat\beta_T} from a treatment-only (single-covariate, no other
//' adjustment covariates) Cox proportional-hazards model, by refitting the model on
//' \code{B = ncol(i_mat)} pre-generated resample-and-reassign draws. This backs bootstrap
//' randomization test (BRT) inversion for confidence intervals and p-values on the Cox
//' log-hazard-ratio: repeated calls at different \code{delta} values (or a single call at
//' \code{delta = 0} for a null/reference distribution) let the caller invert the empirical
//' distribution of \eqn{\hat\beta_T} against a target quantile or tail probability. This is
//' a single-covariate special case; \code{compute_coxph_rand_bootstrap_parallel_cpp} (used
//' by \code{\link{fast_coxph_regression}}'s survival inference class) generalizes this to
//' models with additional adjustment covariates and to Gaussian smoothing noise on the
//' resampled log-hazard-ratio, and is the version actually wired into
//' \code{InferenceCoxPH}; \strong{this treatment-only function currently has no in-package
//' caller and should be treated as a lighter-weight standalone utility or superseded
//' building block} rather than part of the primary inference path.
//'
//' @details
//' \strong{Per-draw model.} For each draw \eqn{b = 1, \dots, B}, this function forms a
//' resampled dataset of size \eqn{n} = \code{length(y0)} by taking row indices
//' \code{i_mat[, b]} (1-based, into the original \code{y0}/\code{dead}) and treatment
//' labels \code{w_mat[, b]}, applies the sharp-null time shift (see below), and fits an
//' unstratified, single-covariate (treatment-only) Cox partial-likelihood model — the
//' \eqn{p = 1} case of the model documented in \code{\link{build_cox_data_cache_cpp}} and
//' \code{\link{fast_coxph_regression}} — via Newton-Raphson (\code{cox_fit()} with
//' \code{estimate_only = true}, \code{maxit = 20}, \code{tol = 1e-9}, no warm start,
//' \code{smart_cold_start = false}). Only the fitted coefficient \eqn{\hat\beta_T} (the log
//' hazard ratio for treatment) is returned per draw; no variance-covariance matrix is
//' computed (this function is for building a resampling distribution, not for single-fit
//' inference).
//'
//' \strong{Sharp-null shift.} \code{delta} encodes a sharp null hypothesis of a constant
//' multiplicative shift on the time scale for treated subjects: for draw \eqn{b}, subject
//' \eqn{i} with resampled treatment label \eqn{w_i \in \{0, 1\}}, the working survival time
//' is \eqn{y_i \cdot e^{\delta}} if \eqn{w_i = 1} and \eqn{y_i} (unchanged) if \eqn{w_i = 0};
//' \code{dead} status is carried over from the original row unchanged. This is an
//' accelerated-failure-time-style sharp null (\eqn{\delta = 0} recovers the unshifted
//' resample), not a proportional-hazards sharp null; \code{delta} is on the same log-time
//' scale used elsewhere in the package's AFT/Weibull machinery, not the log-hazard-ratio
//' scale of the returned \eqn{\hat\beta_T}.
//'
//' \strong{Resampling scheme.} \code{i_mat} and \code{w_mat} are assumed pre-generated by
//' the caller (e.g. via the package's bootstrap or randomization-draw machinery) and are
//' not validated here: \code{i_mat} need not be a permutation (indices may repeat, as in a
//' nonparametric bootstrap draw with replacement, or may be a permutation, as in a
//' randomization test) and \code{w_mat} need not respect any particular design's
//' assignment-probability structure — whatever exchangeability or randomization-validity
//' properties the resulting reference distribution has are entirely a property of how the
//' caller generated \code{i_mat}/\code{w_mat}, not of this function.
//'
//' \strong{Non-convergence and missingness.} A draw's entry in the output is \code{NA} if
//' the Newton-Raphson fit fails to converge within \code{maxit} iterations or the fitted
//' coefficient is non-finite; callers must handle \code{NA} entries (e.g. by omission) when
//' computing empirical quantiles or tail probabilities from the returned vector.
//'
//' \strong{Parallelism and reproducibility.} When compiled with OpenMP support and
//' \code{num_cores > 1}, draws are processed in parallel via
//' \code{#pragma omp parallel for schedule(dynamic)}; each draw is a self-contained fit with
//' no shared mutable state across draws (aside from writing to disjoint output slots), so
//' results are deterministic given \code{i_mat}/\code{w_mat} regardless of the number of
//' threads or scheduling order — this function consumes no RNG state itself, since the
//' randomness lives entirely in how the caller generated \code{i_mat} and \code{w_mat}.
//'
//' \strong{Complexity.} \eqn{O(B \cdot n \log n)} for the \eqn{B} independent single-
//' covariate Cox fits (dominated by the per-draw \code{CoxData} sort), parallelized across
//' \code{num_cores} threads when available; memory use is \eqn{O(n)} per in-flight draw.
//'
//' @param y0 Numeric vector of original survival times (event or censoring time), length
//'   \eqn{n}; not itself resampled — \code{i_mat} indexes into this vector per draw.
//' @param dead Numeric vector of length \eqn{n} with values in \code{{0, 1}} giving the
//'   event indicator (1 = event, 0 = right-censored) for each original row, indexed by
//'   \code{i_mat} per draw.
//' @param i_mat Integer matrix (\eqn{n \times B}) of 1-based row indices into \code{y0}/
//'   \code{dead}, one resampled dataset per column.
//' @param w_mat Integer matrix (\eqn{n \times B}) of treatment assignments in \code{{0, 1}},
//'   one resampled assignment vector per column, aligned with the corresponding column of
//'   \code{i_mat}.
//' @param delta Sharp-null log-time shift applied multiplicatively (\eqn{e^\delta}) to the
//'   working survival time of treated (\code{w == 1}) resampled subjects; \code{delta = 0}
//'   leaves times unshifted. The shift is applied to event and censoring times alike, with
//'   \code{dead} carried over unchanged — the residual construction of rank-based AFT
//'   inference (Tsiatis 1990, \doi{10.1214/aos/1176347504}; Wei, Ying and Lin 1990,
//'   \doi{10.1093/biomet/77.4.845}; Jin, Lin, Wei and Ying 2003,
//'   \doi{10.1093/biomet/90.2.341}), valid under independent censoring and exact in finite
//'   samples only when censoring times share the accelerated clock. Note that \eqn{\delta}
//'   is a log time-ratio while the returned \eqn{\hat\beta_T} is a log hazard ratio; the
//'   two coincide only under a parametric link the Cox model does not supply (see
//'   \code{\link[EDI:InferenceSurvivalStratCoxPHRegr]{InferenceSurvivalStratCoxPHRegr}}).
//' @param num_cores Number of OpenMP threads to use for parallelizing across draws
//'   (ignored, and draws run sequentially, when the package is built without OpenMP
//'   support).
//' @return Numeric vector of length \code{B = ncol(i_mat)} with the fitted treatment
//'   log-hazard-ratio \eqn{\hat\beta_T} for each draw, or \code{NA_real_} for draws whose
//'   Cox fit failed to converge.
//' @seealso \code{\link{fast_coxph_regression}} for the underlying Cox partial-likelihood
//'   model and its references; \code{\link{build_cox_data_cache_cpp}} for the per-draw
//'   sorted risk-set construction each draw performs internally.
//'   See also \href{https://en.wikipedia.org/wiki/Randomization_test}{randomization test}
//'   and \href{https://en.wikipedia.org/wiki/Bootstrapping_(statistics)}{bootstrap} for
//'   background on resampling-based reference distributions.
//' @export
//' @keywords internal
// [[Rcpp::export]]
NumericVector compute_coxph_rand_bootstrap_cpp(
    const Eigen::VectorXd& y0,
    const Eigen::VectorXd& dead,
    const IntegerMatrix& i_mat,
    const IntegerMatrix& w_mat,
    double delta,
    int num_cores)
{
    const int n  = (int)y0.size();
    const int B  = i_mat.cols();
    NumericVector out(B, NA_REAL);
    const double mult = std::exp(delta);
    const int* i_ptr = i_mat.begin();
    const int* w_ptr = w_mat.begin();

#pragma omp parallel for schedule(dynamic) if(EDI_KERNEL_NUM_THREADS(num_cores) > 1) num_threads(EDI_KERNEL_NUM_THREADS(num_cores))
    for (int b = 0; b < B; ++b) {
        Eigen::VectorXd y_b(n), dead_b(n);
        RowMajorMatrixXd X_b(n, 1);
        for (int i = 0; i < n; ++i) {
            int row0 = i_ptr[b * n + i] - 1;
            int  w_i = w_ptr[b * n + i];
            double yi = y0[row0];
            if (delta != 0.0 && w_i == 1) yi *= mult;
            y_b[i]    = yi;
            dead_b[i] = dead[row0];
            X_b(i, 0) = (double)w_i;
        }
        std::vector<CoxData> strata;
        strata.emplace_back(y_b, dead_b, X_b);
        CoxFitResult fit = cox_fit(strata, std::nullopt, false, FixedParamSpec(),
                                   true, 20, 1e-9, "newton_raphson");
        if (fit.converged && !fit.beta.empty() && std::isfinite(fit.beta[0]))
            out[b] = fit.beta[0];
    }
    return out;
}

// [[Rcpp::export]]
NumericVector compute_coxph_rand_bootstrap_parallel_cpp(
    const NumericVector& y0,
    const IntegerVector& dead,
    const NumericMatrix& Xc,
    const IntegerMatrix& i_mat,
    const IntegerMatrix& w_mat,
    double delta,
    Rcpp::Nullable<Rcpp::NumericMatrix> noise_mat,
    int num_cores)
{
    const FixedParamSpec fspec = make_fixed_param_spec(1 + Xc.ncol());
    return survival_rand_bootstrap(y0, dead, Xc, i_mat, w_mat, delta, noise_mat, num_cores, 0, 0,
        [&](const Eigen::MatrixXd& X_b, const Eigen::VectorXd& y_b,
            const Eigen::VectorXd& dead_b, Eigen::VectorXd&) {
            std::vector<CoxData> strata;
            strata.emplace_back(y_b, dead_b, X_b);
            CoxFitResult fit = cox_newton_raphson(strata, std::nullopt, true, fspec,
                                                  true, 20, 1e-6);
            if (fit.converged && !fit.beta.empty() && std::isfinite(fit.beta[0]))
                return fit.beta[0];
            return NA_REAL;
        });
}
#endif // EDI_CORE_ONLY
