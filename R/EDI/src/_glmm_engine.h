#ifndef EDI_GLMM_ENGINE_H
#define EDI_GLMM_ENGINE_H

// See fast_gamma_functions.h for the EDI_CORE_ONLY convention this follows.
#ifdef EDI_CORE_ONLY
#include <Eigen/Dense>
#else
#include <RcppEigen.h>
#endif
#include <vector>
#include <numeric>
#include <algorithm>
#include <cmath>
#include <limits>
// _helper_functions.h is the Rcpp-glue wrapper (always pulls in RcppEigen.h);
// under EDI_CORE_ONLY, go straight to the portable core it wraps instead, so
// this file never transitively re-introduces the Rcpp dependency it just
// guarded out above.
#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#else
#include "_helper_functions.h"
#endif

namespace glmm {

struct GHRule {
    Eigen::VectorXd nodes;
    Eigen::VectorXd log_norm_weights;
};

inline GHRule gauss_hermite_rule(int n) {
    Eigen::MatrixXd J = Eigen::MatrixXd::Zero(n, n);
    for (int i = 0; i < n - 1; ++i) {
        const double v = std::sqrt((i + 1.0) / 2.0);
        J(i, i + 1) = v;
        J(i + 1, i) = v;
    }
    Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(J);
    GHRule rule;
    rule.nodes = es.eigenvalues();
    rule.log_norm_weights = (std::sqrt(M_PI) * es.eigenvectors().row(0).array().square()).log()
                            - 0.5 * std::log(M_PI);
    return rule;
}

// Soft quadratic barrier on |log_sigma| beyond `center` (value, gradient,
// Hessian). Shared by the Poisson and hurdle-Poisson GLMM kernels, which used
// to carry byte-identical per-file copies (v1.0.7-TODO-54).
inline double soft_barrier(double log_sigma, double center = 5.0, double scale = 10.0) {
    const double d = std::abs(log_sigma) - center;
    if (d <= 0.0) return 0.0;
    return scale * d * d;
}

inline double soft_barrier_grad(double log_sigma, double center = 5.0, double scale = 10.0) {
    const double d = std::abs(log_sigma) - center;
    if (d <= 0.0) return 0.0;
    return 2.0 * scale * d * (log_sigma > 0 ? 1.0 : -1.0);
}

inline double soft_barrier_hessian(double log_sigma, double center = 5.0, double scale = 10.0) {
    const double d = std::abs(log_sigma) - center;
    if (d <= 0.0) return 0.0;
    return 2.0 * scale;
}

inline double log_sum_exp(const Eigen::VectorXd& x) {
    const double m = x.maxCoeff();
    if (!std::isfinite(m)) return m;
    return m + std::log((x.array() - m).exp().sum());
}

// Fused log_sum_exp + posterior weights: computes lse(x) and fills
// weights[k] = exp(x[k] - lse) in a single pass — avoids recomputing
// exp(x[k] - lse) separately in the gradient accumulation loop.
inline double log_sum_exp_and_weights(const Eigen::VectorXd& x, Eigen::VectorXd& weights) {
    const double m = x.maxCoeff();
    if (!std::isfinite(m)) { weights.setZero(); return m; }
    weights = (x.array() - m).exp();
    const double S = weights.sum();
    weights /= S;
    return m + std::log(S);
}

// DECISION-v1.1.0-TODO-321c: case weights in every native random-effect kernel multiply each
// cluster's integrated log-likelihood, w_g * log int prod_i f(y_gi | u) phi(u) du (outside the
// integral), so an integer weight equals replicating the whole cluster and a zero weight equals
// dropping it. (glmmTMB and ordinal::clmm instead raise each row's density to its weight inside the
// integral; the two agree only when the random-effect variance is zero.) Kernels take row-level
// weights; the one rule mapping them to cluster weights, shared by all of them: rows of weight 0 are
// removed first, and a cluster's weight is the MEAN of its remaining rows' weights. Every EDI caller
// passes weights that are constant within a cluster (Bayesian-bootstrap weights are drawn per
// matched pair and per reservoir singleton, each its own cluster), where the mean is that common
// weight. `w_sorted` holds the kept rows' weights in the sorted (cluster-contiguous) row order.
inline std::vector<double> cluster_case_weights(const double* w_sorted,
                                                const std::vector<int>& grp_start,
                                                const std::vector<int>& grp_size) {
    std::vector<double> out(grp_start.size(), 0.0);
    for (std::size_t g = 0; g < grp_start.size(); ++g) {
        double acc = 0.0;
        for (int r = 0; r < grp_size[g]; ++r) acc += w_sorted[grp_start[g] + r];
        out[g] = grp_size[g] > 0 ? acc / grp_size[g] : 0.0;
    }
    return out;
}

struct GLMMData {
    Eigen::MatrixXd X_s;
    Eigen::VectorXd y_s;
    // Optional case weights (DECISION-v1.1.0-TODO-321c): each cluster's integrated log-likelihood
    // is multiplied by its cluster weight, w_g * log int prod_i f(y_gi | u) phi(u) du (outside the
    // integral), so integer weights equal replicating whole clusters. Row weights map to cluster
    // weights by cluster_case_weights() below: zero-weight rows are dropped and a cluster's weight is
    // the mean of its remaining rows' weights. grp_w is empty (and `weighted` false) when unweighted,
    // which keeps the unweighted objective bit-identical.
    std::vector<double> grp_w;
    bool weighted = false;
    std::vector<int> grp_start, grp_size;
    int n, p, G;
    GHRule gh;
    double max_abs_log_sigma;

    GLMMData(const Eigen::MatrixXd& X, 
             const Eigen::VectorXd& y, 
             const std::vector<int>& gid,
             int n_gh, double max_abs_log_sigma_,
             const Eigen::VectorXd* row_weights = nullptr)
        : n(X.rows()), p(X.cols()), gh(gauss_hermite_rule(n_gh)), max_abs_log_sigma(max_abs_log_sigma_) {
        
        std::vector<int> ord(n);
        std::iota(ord.begin(), ord.end(), 0);
        std::stable_sort(ord.begin(), ord.end(), [&](int a, int b){ return gid[a] < gid[b]; });
        weighted = row_weights != nullptr && row_weights->size() == n;
        std::vector<double> w_sorted;
        if (weighted) {
            // Zero-weight rows leave the fit (a zero-weight cluster == dropping the cluster).
            ord.erase(std::remove_if(ord.begin(), ord.end(),
                [&](int i){ return !((*row_weights)[i] > 0.0); }), ord.end());
            n = static_cast<int>(ord.size());
            w_sorted.resize(n);
            for (int i = 0; i < n; ++i) w_sorted[i] = (*row_weights)[ord[i]];
        }

        X_s.resize(n, p);
        y_s.resize(n);
        for(int i = 0; i < n; ++i) {
            X_s.row(i) = X.row(ord[i]);
            y_s[i] = y[ord[i]];
        }

        int prev = -1;
        for(int i = 0; i < n; ++i) {
            if(gid[ord[i]] != prev) {
                grp_start.push_back(i);
                grp_size.push_back(1);
                prev = gid[ord[i]];
            } else {
                grp_size.back()++;
            }
        }
        G = static_cast<int>(grp_start.size());
        if (weighted) grp_w = cluster_case_weights(w_sorted.data(), grp_start, grp_size);
    }
};

// kSigmaPenaltyCenter doubles as the variance-component boundary threshold
// used by consumers of this engine to flag a fit as having landed near/at
// the soft barrier (distinct from dat.max_abs_log_sigma, the harder wall
// above) -- named once here so that diagnostic can't drift out of sync with
// the penalty it describes.
constexpr double kSigmaPenaltyCenter = 5.0;
constexpr double kSigmaPenaltyScale = 10.0;

inline double sigma_penalty(double log_sigma, double center = kSigmaPenaltyCenter, double scale = kSigmaPenaltyScale) {
    const double d = std::abs(log_sigma) - center;
    if (d <= 0.0) return 0.0;
    return scale * d * d;
}

inline double sigma_penalty_grad(double log_sigma, double center = kSigmaPenaltyCenter, double scale = kSigmaPenaltyScale) {
    const double d = std::abs(log_sigma) - center;
    if (d <= 0.0) return 0.0;
    return 2.0 * scale * d * (log_sigma > 0 ? 1.0 : -1.0);
}

inline double sigma_penalty_hessian(double log_sigma, double center = kSigmaPenaltyCenter, double scale = kSigmaPenaltyScale) {
    const double d = std::abs(log_sigma) - center;
    if (d <= 0.0) return 0.0;
    return 2.0 * scale;
}

// Whether the fitted random-effect log-variance landed at or beyond the
// soft-barrier boundary -- a distinct pathology from separation (a
// collapsing/diverging variance component, not a diverging fixed-effect
// coefficient).
inline bool glmm_variance_boundary_hit(double log_sigma) {
    return std::isfinite(log_sigma) && std::abs(log_sigma) >= kSigmaPenaltyCenter;
}

// A generic GLMM Objective that uses Gauss-Hermite quadrature.
// Model template must provide:
// - int n_model_params() const
// - void fill_alpha(const VectorXd& par, double* buf) const
//     Precompute any per-step model parameters into caller-allocated buf (length n_model_params()).
//     Called once per optimizer step before the inner loops.
// - double log_prob(double y, double eta, const double* buf) const
// - double log_prob_derivs(double y, double eta, const double* buf, double& d_eta, VectorXd& d_par) const
template <typename Model>
class GLMMObjective {
    const GLMMData& dat;
    Model model;
    // Preallocated once at construction — written by fill_alpha before each loop,
    // only read inside the GH quadrature loop (no LICM concern; inner loop never writes it).
    mutable std::vector<double> m_alpha_buf;

public:
    GLMMObjective(const GLMMData& d, const Model& m)
        : dat(d), model(m), m_alpha_buf(m.n_model_params()) {}

    double value(const Eigen::VectorXd& par) const {
        const int nm = model.n_model_params();
        const double log_sigma = par[nm + dat.p];
        if (!std::isfinite(log_sigma) || std::abs(log_sigma) > dat.max_abs_log_sigma) return 1e100;
        const double sigma = std::exp(log_sigma);
        const double pen = sigma_penalty(log_sigma);

        model.fill_alpha(par, m_alpha_buf.data());

        const Eigen::VectorXd beta = par.segment(nm, dat.p);
        const Eigen::VectorXd b_vals = std::sqrt(2.0) * sigma * dat.gh.nodes;
        const int nn = static_cast<int>(b_vals.size());

        double total_ll = 0.0;
        for (int gi = 0; gi < dat.G; ++gi) {
            const int start = dat.grp_start[gi];
            const int sz = dat.grp_size[gi];
            const Eigen::VectorXd eta0 = dat.X_s.middleRows(start, sz) * beta;

            Eigen::VectorXd log_terms(nn);
            for (int k = 0; k < nn; ++k) {
                double ll = dat.gh.log_norm_weights[k];
                for (int r = 0; r < sz; ++r) {
                    ll += model.log_prob(dat.y_s[start + r], eta0[r] + b_vals[k], m_alpha_buf.data());
                }
                log_terms[k] = ll;
            }
            const double ll_g = log_sum_exp(log_terms);
            if (!std::isfinite(ll_g)) return 1e100;
            total_ll += dat.weighted ? dat.grp_w[gi] * ll_g : ll_g;
        }
        return -total_ll + pen;
    }

    double operator()(const Eigen::VectorXd& par, Eigen::VectorXd& grad) {
        const int nm = model.n_model_params();
        const double log_sigma = par[nm + dat.p];
        const double sigma = std::exp(log_sigma);
        const double pen = sigma_penalty(log_sigma);

        model.fill_alpha(par, m_alpha_buf.data());

        const Eigen::VectorXd beta = par.segment(nm, dat.p);
        const Eigen::VectorXd b_vals = std::sqrt(2.0) * sigma * dat.gh.nodes;
        const int nn = static_cast<int>(b_vals.size());

        double total_nll = pen;
        grad.setZero();
        grad[nm + dat.p] += sigma_penalty_grad(log_sigma);

        for (int gi = 0; gi < dat.G; ++gi) {
            const int start = dat.grp_start[gi];
            const int sz = dat.grp_size[gi];
            const auto Xg = dat.X_s.middleRows(start, sz);
            const Eigen::VectorXd eta0 = Xg * beta;

            Eigen::VectorXd log_terms(nn);
            Eigen::MatrixXd dL_dp_sum_nodes = Eigen::MatrixXd::Zero(nm, nn);
            Eigen::MatrixXd dL_de_nodes(sz, nn);
            Eigen::VectorXd dp(nm);

            for (int k = 0; k < nn; ++k) {
                double ll = dat.gh.log_norm_weights[k];
                for (int r = 0; r < sz; ++r) {
                    double de;
                    double lp = model.log_prob_derivs(dat.y_s[start + r], eta0[r] + b_vals[k], m_alpha_buf.data(), de, dp);
                    ll += lp;
                    dL_dp_sum_nodes.col(k).noalias() += dp;
                    dL_de_nodes(r, k) = de;
                }
                log_terms[k] = ll;
            }

            Eigen::VectorXd pk_vec(nn);
            const double ll_g = log_sum_exp_and_weights(log_terms, pk_vec);
            // The cluster weight scales the cluster's whole log-likelihood, hence its score.
            const double wg = dat.weighted ? dat.grp_w[gi] : 1.0;
            total_nll -= dat.weighted ? wg * ll_g : ll_g;

            for (int k = 0; k < nn; ++k) {
                if (pk_vec[k] < 1e-15) continue;
                const double pk = dat.weighted ? wg * pk_vec[k] : pk_vec[k];

                const Eigen::VectorXd dLi_db = Xg.transpose() * dL_de_nodes.col(k);
                grad.head(nm) -= pk * dL_dp_sum_nodes.col(k);
                grad.segment(nm, dat.p) -= pk * dLi_db;
                grad[nm + dat.p] -= pk * dL_de_nodes.col(k).sum() * std::sqrt(2.0) * dat.gh.nodes[k] * sigma;
            }
        }
        return total_nll;
    }

    Eigen::MatrixXd hessian(const Eigen::VectorXd& par) {
        return numerical_hessian(*this, par); // Fallback to numerical Hessian for simplicity in generic engine
    }
};

// Only bypass the variance screen when the supplied point is already stationary
// on this exact objective and is away from the flat variance boundaries.
template <typename Objective>
inline bool warm_start_at_interior_optimum(
    Objective& objective, const Eigen::VectorXd& start, const FixedParamSpec& fixed_spec,
    double tolerance, bool check_newton_decrement = true) {
    if (!start.allFinite() || std::abs(start[start.size() - 1]) >= 4.5) return false;
    Eigen::VectorXd gradient(start.size());
    const double value = objective(start, gradient);
    const Eigen::VectorXd free_gradient = subset_vector(gradient, fixed_spec.free_idx);
    if (!std::isfinite(value) || !free_gradient.allFinite()) return false;
    if (free_gradient.norm() <= tolerance) return true;
    if (!check_newton_decrement) return false;

    // The logistic and Poisson optimizers can converge by their Newton
    // decrement rule before meeting the raw gradient threshold.
    FixedParameterFunctor<Objective> fixed_objective(objective, fixed_spec, start);
    const Eigen::VectorXd free_start = subset_vector(start, fixed_spec.free_idx);
    const NewtonDecrementResult decrement = newton_decrement(free_gradient, fixed_objective.hessian(free_start));
    return decrement.ok && newton_decrement_within_tol(decrement.lambda2, value, tolerance);
}

template <typename Objective>
inline LikelihoodFitResult best_multistart_fit(
    Objective& objective, const std::vector<Eigen::VectorXd>& starts, const FixedParamSpec& fixed_spec,
    int maxit, double tolerance, const std::string& optimization_alg, const Eigen::MatrixXd* warm_start_information,
    const char* no_fit_message, std::vector<LikelihoodFitResult>* finite_fits = nullptr) {
    LikelihoodFitResult best;
    bool have_finite_fit = false;
    for (const auto& start : starts) {
        const LikelihoodFitResult fit = optimize_fixed_likelihood(
            objective, start, fixed_spec, maxit, tolerance, optimization_alg, "lbfgs", 0, warm_start_information);
        if (!std::isfinite(fit.value) || !fit.params.allFinite()) continue;
        if (finite_fits) finite_fits->push_back(fit);
        if (!have_finite_fit || fit.value < best.value) {
            best = fit;
            have_finite_fit = true;
        }
    }
    if (!have_finite_fit) throw std::runtime_error(no_fit_message);
    return best;
}

} // namespace glmm

#endif
