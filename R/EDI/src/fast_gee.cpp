#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include "internal_fn_decls.h"
#include "gee_grouped_fit.h"
#include <cmath>
#include <vector>
#include <string>
#include <stdexcept>
#include <map>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif
using namespace Eigen;

enum class GEEFamily { GAUSSIAN, BINOMIAL, POISSON };

static GEEFamily parse_gee_family(const std::string& family) {
    if (family == "gaussian") return GEEFamily::GAUSSIAN;
    if (family == "binomial") return GEEFamily::BINOMIAL;
    if (family == "poisson") return GEEFamily::POISSON;
    throw std::invalid_argument("family_str must be 'gaussian', 'binomial', or 'poisson'.");
}

inline double gee_variance(double mu, GEEFamily family) {
    if (family == GEEFamily::BINOMIAL) return std::max(mu * (1.0 - mu), 1e-10);
    if (family == GEEFamily::POISSON)  return std::max(mu, 1e-10);
    return 1.0;
}

inline double gee_link_inv(double eta, GEEFamily family) {
    if (family == GEEFamily::BINOMIAL) return 1.0 / (1.0 + std::exp(-std::min(std::max(eta, -20.0), 20.0)));
    if (family == GEEFamily::POISSON)  return std::exp(std::min(eta, 20.0));
    return eta;
}

inline double gee_dmu_deta(double mu, GEEFamily family) {
    if (family == GEEFamily::BINOMIAL) return mu * (1.0 - mu);
    if (family == GEEFamily::POISSON)  return mu;
    return 1.0;
}

inline double gee_quasi_loglik_contrib(double y, double mu, GEEFamily family) {
    if (family == GEEFamily::BINOMIAL) return y * std::log(std::max(mu, 1e-10)) + (1.0 - y) * std::log(std::max(1.0 - mu, 1e-10));
    if (family == GEEFamily::POISSON)  return y * std::log(std::max(mu, 1e-10)) - mu;
    return -0.5 * (y - mu) * (y - mu);
}

inline double gee_obs_weight(const VectorXd& weights, int i) {
    return (weights.size() > 0) ? std::max(weights[i], 0.0) : 1.0;
}

inline VectorXd gee_solve_system(const MatrixXd& A, const VectorXd& b) {
    MatrixXd A_sym = (A + A.transpose()) / 2.0;
    Eigen::LDLT<MatrixXd> ldlt(A_sym);
    if (ldlt.info() == Eigen::Success) {
        VectorXd x = ldlt.solve(b);
        if (x.allFinite()) return x;
    }
    return A.colPivHouseholderQr().solve(b);
}

inline MatrixXd gee_inverse_system(const MatrixXd& A) {
    return covariance_from_information((A + A.transpose()) / 2.0);
}

inline double gee_estimate_exchangeable_alpha(const Eigen::Ref<const VectorXd>& resid,
                                              const Eigen::Ref<const VectorXd>& mu,
                                              const std::vector<int>& grp_start,
                                              const std::vector<int>& grp_size,
                                              GEEFamily family,
                                              const Eigen::Ref<const VectorXd>& weights,
                                              int n_params) {
    double num = 0.0, pearson = 0.0;
    int num_pairs = 0, num_rows = 0;
    const bool has_weights = weights.size() > 0;
    for (int i = 0; i < resid.size(); ++i) {
        const double ri = resid[i] / std::sqrt(gee_variance(mu[i], family));
        const double wi = has_weights ? std::max(weights[i], 0.0) : 1.0;
        pearson += wi * ri * ri;
        // A zero-weight row must count the same as an omitted one (own
        // regression test): exclude it from the dispersion row count too.
        if (wi > 0.0) num_rows++;
    }
    for (int gi = 0; gi < (int)grp_start.size(); ++gi) {
        if (grp_size[gi] < 2) continue;
        int warm_start_params = grp_start[gi];
        for (int a = 0; a < grp_size[gi]; ++a) {
            for (int b = a + 1; b < grp_size[gi]; ++b) {
                int i = warm_start_params + a;
                int j = warm_start_params + b;
                double ri = resid[i] / std::sqrt(gee_variance(mu[i], family));
                double rj = resid[j] / std::sqrt(gee_variance(mu[j], family));
                double wij = has_weights ? std::sqrt(std::max(weights[i], 0.0) * std::max(weights[j], 0.0)) : 1.0;
                num += wij * ri * rj;
                // A zero-weight pair must count the same as an omitted one
                // (its own regression test): skip it here too, not just in
                // the (zero-contribution) num accumulation above.
                if (wij > 0.0) num_pairs++;
            }
        }
    }
    // Match geepack's Pearson dispersion correction: the pairwise residual
    // correlation must be divided by phi, not merely by its pair count.
    //
    // alpha_denom uses the RAW pair count (num_pairs), not the weighted sum
    // of wij -- confirmed against geepack: scaling every weight by a common
    // positive constant c must leave alpha (and so beta, since the working
    // correlation only enters through alpha) exactly unchanged. pearson and
    // num both scale by c (so phi = pearson/phi_denom scales by c too, since
    // phi_denom is weight-independent); using the weighted sum here as
    // alpha_denom would scale it by c as well, leaving a residual c in the
    // alpha_denom*phi product that num's own c-scaling cannot cancel. Using
    // the weight-independent pair count instead makes alpha_denom*phi scale
    // by exactly c, matching num and restoring the invariance geepack has.
    const double phi_denom = static_cast<double>(num_rows - n_params);
    const double alpha_denom = static_cast<double>(num_pairs - n_params);
    if (phi_denom <= 0.0 || alpha_denom <= 0.0) return 0.0;
    const double phi = pearson / phi_denom;
    if (!std::isfinite(phi) || phi <= 0.0) return 0.0;
    return std::min(std::max(num / (alpha_denom * phi), -0.95), 0.95);
}

inline VectorXd gee_fit_independence_glm(const Eigen::Ref<const MatrixXd>& X,
                                         const Eigen::Ref<const VectorXd>& y,
                                         GEEFamily family, int maxit = 100, double tol = 1e-8) {
    ModelResult fit = (family == GEEFamily::BINOMIAL) ?
        fast_logistic_regression_internal(X, y, Eigen::VectorXd(), std::nullopt, true, maxit, tol, std::nullopt, std::nullopt, "irls", std::nullopt, std::nullopt) :
        fast_poisson_regression_internal(X, y, Eigen::VectorXd(), std::nullopt, true, maxit, tol, std::nullopt, std::nullopt, "irls", std::nullopt, std::nullopt);
    if (fit.b.size() == X.cols() && fit.b.allFinite()) {
        return fit.b;
    }
    VectorXd beta = VectorXd::Zero(X.cols());
    double y_mean = std::max(y.mean(), 1e-8);
    beta[0] = (family == GEEFamily::POISSON) ? std::log(y_mean) : std::log(std::min(std::max(y_mean, 1e-6), 1.0 - 1e-6) / (1.0 - std::min(std::max(y_mean, 1e-6), 1.0 - 1e-6)));
    return beta;
}

GEEResult gee_pairs_singletons_cpp_impl(const Eigen::Ref<const MatrixXd>& X,
                                        const Eigen::Ref<const VectorXd>& y,
                                        const std::vector<int>& grp_start,
                                        const std::vector<int>& grp_size,
                                        GEEFamily family,
                                        const Eigen::Ref<const VectorXd>& weights,
                                        std::optional<Eigen::VectorXd> warm_start_beta = std::nullopt,
                                        std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt,
                                        int maxit = 100, double tol = 1e-8) {
    const int n = (int)X.rows(), p = (int)X.cols(), G = (int)grp_start.size();
    require_length(warm_start_beta, p, "warm_start_beta");
    require_square_matrix(warm_start_fisher_info, p, "warm_start_fisher_info");
    const bool has_weights = weights.size() > 0;
    for (int gi = 0; gi < G; ++gi) {
        if (grp_size[gi] > 2) throw std::invalid_argument(
            "gee_pairs_singletons_cpp: cluster " + std::to_string(gi) + " has size " + std::to_string(grp_size[gi]) +
            " (only singletons and pairs are supported)");
    }
    VectorXd beta = VectorXd::Zero(p);
    bool use_warm_start = false;
    if (warm_start_beta.has_value() && warm_start_beta->size() == p) {
        beta = *warm_start_beta;
        use_warm_start = true;
    }
    
    if (!use_warm_start) {
        if (family == GEEFamily::GAUSSIAN) {
            MatrixXd XtX = X.transpose() * X;
            VectorXd Xty = X.transpose() * y;
            beta = gee_solve_system(XtX, Xty);
        } else {
            beta = gee_fit_independence_glm(X, y, family);
        }
    }

    double alpha = 0.0; bool converged = false; int iter = 0;
    // Score.norm() at the current beta plays the same role a gradient norm
    // plays for a likelihood optimizer (GEE solves an estimating equation,
    // Score == 0, via a Newton-type update) -- optimizer_diagnostics_report.md
    // TODO-4 applies the same uniform gradient-norm-based convergence rule
    // used elsewhere in this codebase.
    double last_grad_norm = std::numeric_limits<double>::quiet_NaN();
    for (; iter < maxit; ++iter) {
        edi_check_R_user_interrupt_every(iter);
        VectorXd mu(n), resid(n);
        for (int i = 0; i < n; ++i) { mu[i] = gee_link_inv(X.row(i).dot(beta), family); resid[i] = y[i] - mu[i]; }
        alpha = gee_estimate_exchangeable_alpha(resid, mu, grp_start, grp_size, family, weights, p);

        MatrixXd Bread = MatrixXd::Zero(p, p); VectorXd Score = VectorXd::Zero(p);
        
        if (iter == 0 && warm_start_fisher_info.has_value() &&
            warm_start_fisher_info->rows() == p && warm_start_fisher_info->cols() == p) {
            Bread = *warm_start_fisher_info;
        }
        
        bool bread_is_zero = Bread.isZero();

        for (int gi = 0; gi < G; ++gi) {
            int sz = grp_size[gi], warm_start_params = grp_start[gi];
            if (sz == 1) {
                double mui = mu[warm_start_params], vi = gee_variance(mui, family), di = gee_dmu_deta(mui, family);
                double vi_inv = 1.0 / vi;
                double wi = has_weights ? std::max(weights[warm_start_params], 0.0) : 1.0;
                double w = wi * di * di * vi_inv;
                if (bread_is_zero) {
                    for(int r=0; r<p; r++) {
                        for(int c=0; c<=r; c++) Bread(r, c) += w * X(warm_start_params, r) * X(warm_start_params, c);
                    }
                }
                for(int r=0; r<p; r++) Score[r] += wi * (di * vi_inv) * resid[warm_start_params] * X(warm_start_params, r);
            } else {
                int i1 = warm_start_params, i2 = warm_start_params + 1;
                double m1 = mu[i1], m2 = mu[i2], v1 = gee_variance(m1, family), v2 = gee_variance(m2, family);
                double d1 = gee_dmu_deta(m1, family), d2 = gee_dmu_deta(m2, family);
                double s1 = std::sqrt(v1), s2 = std::sqrt(v2), detV = v1 * v2 * (1.0 - alpha * alpha);
                double V11 = v2/detV, V22 = v1/detV, V12 = -(alpha*s1*s2)/detV;
                double r1 = resid[i1], r2 = resid[i2];
                double sw1 = has_weights ? std::sqrt(std::max(weights[i1], 0.0)) : 1.0;
                double sw2 = has_weights ? std::sqrt(std::max(weights[i2], 0.0)) : 1.0;
                for(int r=0; r<p; r++) {
                    double d1xr = sw1 * d1 * X(i1, r), d2xr = sw2 * d2 * X(i2, r);
                    if (bread_is_zero) {
                        for(int c=0; c<=r; c++) {
                            double d1xc = sw1 * d1 * X(i1, c), d2xc = sw2 * d2 * X(i2, c);
                            Bread(r, c) += V11*d1xr*d1xc + V22*d2xr*d2xc + V12*(d1xr*d2xc + d2xr*d1xc);
                        }
                    }
                    Score[r] += d1xr*(V11*(sw1 * r1) + V12*(sw2 * r2)) + d2xr*(V12*(sw1 * r1) + V22*(sw2 * r2));
                }
            }
        }
        if (bread_is_zero) {
            for(int r=0; r<p; r++) for(int c=0; c<r; c++) Bread(c, r) = Bread(r, c);
        }
        last_grad_norm = Score.norm();
        if (last_grad_norm < tol) { converged = true; break; }
        VectorXd delta = gee_solve_system(Bread, Score);
        if (!delta.allFinite()) break;
        beta += delta;
        bread_is_zero = true; // Compute Bread in subsequent iterations
    }
    // Every non-gradient-tol exit above (non-finite delta, maxit exhaustion)
    // already implies last_grad_norm >= tol -- the check above would have
    // fired first otherwise -- so no special-casing is needed here, matching
    // the pattern used in fast_logistic_regression.cpp and elsewhere.
    const bool hit_iteration_cap = (iter >= maxit) && !converged;

    MatrixXd Bread = MatrixXd::Zero(p, p); 
    MatrixXd Meat = MatrixXd::Zero(p, p);
    VectorXd ScoreFinal = VectorXd::Zero(p);
    double quasi_loglik = 0.0; VectorXd mu(n), resid(n);
    for (int i = 0; i < n; ++i) {
        mu[i] = gee_link_inv(X.row(i).dot(beta), family);
        resid[i] = y[i] - mu[i];
        double wi = has_weights ? std::max(weights[i], 0.0) : 1.0;
        quasi_loglik += wi * gee_quasi_loglik_contrib(y[i], mu[i], family);
    }
    alpha = gee_estimate_exchangeable_alpha(resid, mu, grp_start, grp_size, family, weights, p);

    for (int gi = 0; gi < G; ++gi) {
        int sz = grp_size[gi], gs = grp_start[gi];
        if (sz == 1) {
            double mui = mu[gs], vi = gee_variance(mui, family), di = gee_dmu_deta(mui, family);
            double wi = has_weights ? std::max(weights[gs], 0.0) : 1.0;
            double Vi_inv = 1.0 / vi, w = wi * di * di * Vi_inv;
            double si_val = wi * di * Vi_inv * resid[gs];
            for(int r=0; r<p; r++) {
                double sir = si_val * X(gs, r);
                ScoreFinal[r] += sir;
                for(int c=0; c<=r; c++) {
                    Bread(r, c) += w * X(gs, r) * X(gs, c);
                    Meat(r, c) += sir * si_val * X(gs, c);
                }
            }
        } else {
            int i1 = gs, i2 = gs + 1;
            double v1 = gee_variance(mu[i1], family), v2 = gee_variance(mu[i2], family), d1 = gee_dmu_deta(mu[i1], family), d2 = gee_dmu_deta(mu[i2], family);
            double s1 = std::sqrt(v1), s2 = std::sqrt(v2), detV = v1 * v2 * (1.0 - alpha * alpha);
            double V11 = v2/detV, V22 = v1/detV, V12 = -(alpha*s1*s2)/detV, r1 = resid[i1], r2 = resid[i2];
            double sw1 = has_weights ? std::sqrt(std::max(weights[i1], 0.0)) : 1.0;
            double sw2 = has_weights ? std::sqrt(std::max(weights[i2], 0.0)) : 1.0;
            for(int r=0; r<p; r++) {
                double d1xr = sw1 * d1 * X(i1, r), d2xr = sw2 * d2 * X(i2, r), sir = d1xr*(V11*(sw1 * r1) + V12*(sw2 * r2)) + d2xr*(V12*(sw1 * r1) + V22*(sw2 * r2));
                ScoreFinal[r] += sir;
                for(int c=0; c<=r; c++) {
                    double d1xc = sw1 * d1 * X(i1, c), d2xc = sw2 * d2 * X(i2, c), sic = d1xc*(V11*(sw1 * r1) + V12*(sw2 * r2)) + d2xc*(V12*(sw1 * r1) + V22*(sw2 * r2));
                    Bread(r, c) += V11*d1xr*d1xc + V22*d2xr*d2xc + V12*(d1xr*d2xc + d2xr*d1xc);
                    Meat(r, c) += sir * sic;
                }
            }
        }
    }
    for(int r=0; r<p; r++) for(int c=0; c<r; c++) { Bread(c, r) = Bread(r, c); Meat(c, r) = Meat(r, c); }
    MatrixXd BI = gee_inverse_system(Bread);
    return {beta, alpha, BI * Meat * BI, quasi_loglik, ScoreFinal, Bread, converged, std::min(maxit, iter + 1), hit_iteration_cap, last_grad_norm};
}

GEEResult fit_gee_pairs_singletons_grouped(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXi>& group_id,
    const std::string& family_str, const double* weights,
    std::optional<Eigen::VectorXd> warm_start_beta,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info, int maxit, double tol) {
    const GEEFamily family = parse_gee_family(family_str);

    const int n = static_cast<int>(y.size());
    std::vector<int> order(n);
    for (int i = 0; i < n; ++i) order[i] = i;
    std::sort(order.begin(), order.end(), [&](int a, int b) { return group_id[a] < group_id[b]; });

    MatrixXd sorted_X(n, X.cols());
    VectorXd sorted_y(n), sorted_weights(weights ? n : 0);
    std::vector<int> group_start, group_size;
    for (int i = 0; i < n; ++i) {
        sorted_X.row(i) = X.row(order[i]);
        sorted_y[i] = y[order[i]];
        if (weights) sorted_weights[i] = weights[order[i]];
        if (i == 0 || group_id[order[i]] != group_id[order[i - 1]]) {
            group_start.push_back(i);
            group_size.push_back(1);
        } else {
            ++group_size.back();
        }
    }
    return gee_pairs_singletons_cpp_impl(
        sorted_X, sorted_y, group_start, group_size, family, sorted_weights,
        std::move(warm_start_beta), std::move(warm_start_fisher_info), maxit, tol);
}

#ifndef EDI_CORE_ONLY
// v1.1.0-TODO-294 plan TODO-21: the GEE fit's sandwich_parts at the returned beta and alpha, rows in the
// caller's (input) order. Per cluster g (a pair or a singleton) with working covariance
// V_g = diag(sqrt v) R(alpha) diag(sqrt v) (v = V(mu)) and D_g = diag(sqrt w) diag(dmu/deta) X_g, the whitened
// rows Xw_g = V_g^(-1/2) D_g and residuals e_g = V_g^(-1/2) diag(sqrt w) (y_g - mu_g) (symmetric inverse square
// root) give Xw' Xw = sum_g D_g' V_g^-1 D_g (the fit's information) and Xw_g' e_g = the cluster score sum
// D_g' V_g^-1 (y_g - mu_g) (the `sir` of the fit's meat). `scores` are the per-row pieces Xw_i e_i (they sum
// within a cluster to its score `score_g`); `bread` is the inverse information, so the engine's CR0 on scores /
// cluster_ids is the fit's vcov, and its CR2a / CR3 on Xw / resid_whitened are the Kauermann-Carroll /
// Mancl-DeRouen forms. `variance` (V(mu) / weight) with `theta_rho` = alpha is CR2b's Theta (clubSandwich's
// geeglm form).
static List gee_sandwich_parts_list(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                    const Eigen::Ref<const Eigen::VectorXd>& y,
                                    const Eigen::Ref<const Eigen::VectorXi>& group_id,
                                    const std::string& family_str, const double* weights,
                                    const Eigen::VectorXd& beta, double alpha,
                                    const Eigen::MatrixXd& information) {
    const GEEFamily family = parse_gee_family(family_str);
    const int n = static_cast<int>(X.rows()), p = static_cast<int>(X.cols());
    std::map<int, std::vector<int>> clusters;
    for (int i = 0; i < n; ++i) clusters[group_id[i]].push_back(i);
    const int G = static_cast<int>(clusters.size());
    MatrixXd Xw = MatrixXd::Zero(n, p), scores = MatrixXd::Zero(n, p), score_g = MatrixXd::Zero(G, p);
    VectorXd e = VectorXd::Zero(n), theta = VectorXd::Zero(n), cluster_ids(n);
    IntegerVector cluster_index(n);
    int g = 0;
    for (const auto& kv : clusters) {
        const std::vector<int>& idx = kv.second;
        const int ng = static_cast<int>(idx.size());
        VectorXd sd(ng), r(ng);
        MatrixXd D(ng, p);
        for (int a = 0; a < ng; ++a) {
            const int i = idx[a];
            const double mu = gee_link_inv(X.row(i).dot(beta), family);
            const double v = gee_variance(mu, family);
            const double w = weights ? std::max(weights[i], 0.0) : 1.0;
            const double sw = std::sqrt(w);
            sd[a] = std::sqrt(v);
            D.row(a) = sw * gee_dmu_deta(mu, family) * X.row(i);
            r[a] = sw * (y[i] - mu);
            theta[i] = (w > 0.0) ? v / w : v;
            cluster_ids[i] = static_cast<double>(kv.first);
            cluster_index[i] = g + 1;
        }
        MatrixXd V = sd * sd.transpose() * alpha;
        V.diagonal() = sd.cwiseAbs2();
        Eigen::SelfAdjointEigenSolver<MatrixXd> es(V);
        const VectorXd lam = es.eigenvalues().cwiseMax(1e-300);
        const MatrixXd Vih = es.eigenvectors() * lam.cwiseSqrt().cwiseInverse().asDiagonal() * es.eigenvectors().transpose();
        const MatrixXd Xg = Vih * D;
        const VectorXd eg = Vih * r;
        for (int a = 0; a < ng; ++a) {
            const int i = idx[a];
            Xw.row(i) = Xg.row(a);
            e[i] = eg[a];
            scores.row(i) = Xg.row(a) * eg[a];
            score_g.row(g) += scores.row(i);
        }
        ++g;
    }
    const MatrixXd bread = gee_inverse_system(information);
    IntegerVector param_idx(p);
    for (int j = 0; j < p; ++j) param_idx[j] = j + 1;
    return List::create(
        _["scores"] = scores,
        _["score_g"] = score_g,
        _["cluster_ids"] = cluster_ids,
        _["cluster_index"] = cluster_index,
        _["Xw"] = Xw,
        _["resid_whitened"] = e,
        _["variance"] = theta,
        _["theta_rho"] = alpha,
        _["information"] = information,
        _["bread"] = bread,
        _["param_idx"] = param_idx);
}

static List run_gee_pairs_singletons_r(const Eigen::Map<Eigen::MatrixXd>& X,
                                      const Eigen::Map<const Eigen::VectorXd>& y,
                                      const Eigen::Map<const Eigen::VectorXi>& group_id,
                                      const std::string& family_str, const double* weights,
                                      Rcpp::Nullable<Rcpp::NumericVector> warm_start_beta,
                                      Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info,
                                      int maxit, double tol) {
    const GEEResult res = fit_gee_pairs_singletons_grouped(
        X, y, group_id, family_str, weights,
        nullable_to_optional<Eigen::VectorXd>(warm_start_beta),
        nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info), maxit, tol);
    List out = edi::to_rcpp_list(edi::ResultMap()
        .set("beta", res.beta)
        .set("alpha", res.alpha)
        .set("vcov", res.vcov)
        .set("quasi_loglik", res.quasi_loglik)
        .set("score", res.score)
        .set("fisher_information", res.bread)
        .set("converged", res.converged)
        .set("niter", res.niter)
        .set("hit_iteration_cap", res.hit_iteration_cap)
        .set("gradient_norm", res.gradient_norm));
    // v1.1.0-TODO-294 plan TODO-21: appended after the existing elements (not opt-in, as
    // DECISION-v1.1.0-TODO-294e); NULL when the coefficients are not finite.
    if (res.beta.size() == X.cols() && res.beta.allFinite() && res.bread.allFinite()) {
        out.push_back(gee_sandwich_parts_list(X, y, group_id, family_str, weights, res.beta, res.alpha, res.bread), "sandwich_parts");
    }
    return out;
}

// [[Rcpp::export]]
List gee_pairs_singletons_weighted_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y_r, SEXP group_id_r, std::string family_str,
                                       SEXP weights_r,
                                       Rcpp::Nullable<Rcpp::NumericVector> warm_start_beta = R_NilValue,
                                       Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
                                       int maxit = 100, double tol = 1e-8) {
    NumericVector y_vec(y_r);
    IntegerVector group_id_int(group_id_r);
    Eigen::Map<const Eigen::VectorXd> y(y_vec.begin(), y_vec.size());
    Eigen::Map<const Eigen::VectorXi> group_id(group_id_int.begin(), group_id_int.size());
    NumericVector weights_vec(weights_r);
    Eigen::Map<const Eigen::VectorXd> weights(weights_vec.begin(), weights_vec.size());

    if (weights.size() != y.size()) {
        stop("weights must have length equal to length(y)");
    }
    return run_gee_pairs_singletons_r(X, y, group_id, family_str, weights.data(),
                                     warm_start_beta, warm_start_fisher_info, maxit, tol);
}

// [[Rcpp::export]]
List gee_pairs_singletons_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y_r, SEXP group_id_r, std::string family_str,
                               Rcpp::Nullable<Rcpp::NumericVector> warm_start_beta = R_NilValue,
                               Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
                               int maxit = 100, double tol = 1e-8) {
    NumericVector y_vec(y_r);
    IntegerVector group_id_int(group_id_r);
    Eigen::Map<const Eigen::VectorXd> y(y_vec.begin(), y_vec.size());
    Eigen::Map<const Eigen::VectorXi> group_id(group_id_int.begin(), group_id_int.size());

    return run_gee_pairs_singletons_r(X, y, group_id, family_str, nullptr,
                                     warm_start_beta, warm_start_fisher_info, maxit, tol);
}
#endif // EDI_CORE_ONLY
