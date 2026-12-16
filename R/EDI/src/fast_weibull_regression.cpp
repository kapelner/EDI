#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include "survival_rand_bootstrap_rcpp.h"
#include <RcppEigen.h>
#include <Rmath.h>
#endif
#include "edi_distributions.h"
#include <map>
#ifdef _OPENMP
#include <omp.h>
#endif

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

namespace {

// Terms needed at one interval bound w (= (log(bound) - eta) / sigma) for the
// censored-branch log-likelihood/gradient/Hessian below. S = survivor value
// exp(-exp(w)); the "u"-weighted terms are exactly the quantities that appear
// (always multiplied together, never alone) in the derivatives of
// log(S(y_L) - S(y_R)) -- see interval_censored_survival_response.md TODO-3
// for the derivation. Bundling them here means the two degenerate limits
// (y_L = 0, i.e. w -> -Inf; y_R = Inf, i.e. w -> +Inf) can be special-cased
// as "all these vanish" without ever forming an Inf * 0 / -Inf * 0 product:
// S itself is safe to compute literally at either infinity (exp(-Inf) = 0,
// exp(-0) = 1), but e.g. w * exp(w) * S is only safe away from the limits.
struct BoundTerms {
    double S;
    double uS, wuS, w2uS, u2S, wu2S, w2u2S;
};

inline BoundTerms bound_terms_finite(double w) {
    const double u = std::exp(w);
    const double S = std::exp(-u);
    BoundTerms t;
    t.S = S;
    t.uS = u * S;
    t.wuS = w * t.uS;
    t.w2uS = w * t.wuS;
    t.u2S = u * t.uS;
    t.wu2S = w * t.u2S;
    t.w2u2S = w * t.wu2S;
    return t;
}

inline BoundTerms bound_terms_degenerate(double S_limit) {
    BoundTerms t;
    t.S = S_limit;
    t.uS = 0.0; t.wuS = 0.0; t.w2uS = 0.0;
    t.u2S = 0.0; t.wu2S = 0.0; t.w2u2S = 0.0;
    return t;
}

// The shared WeibullAFTLikelihood in _helper_functions_core.h is the fast
// exact/right-censoring path.  Keep this general path only for left/interval
// censoring (see TODO-3 in
// interval_censored_survival_response.md). Optimized per TODO-28: exact
// rows use the same vectorized Eigen-array strategy as WeibullAFTLikelihood
// above (arithmetic-blended via m_is_exact_d, not .select(), which measured
// faster); only censored rows pay the CensoredRow/BoundTerms cost, in a
// scalar loop over just those rows. All scratch is preallocated as member
// variables (see constructor), reused in place every call rather than
// heap-allocated fresh each time LBFGS's line search invokes operator().
class WeibullAFTLikelihoodGeneral {
private:
    const Eigen::Ref<const Eigen::VectorXd> m_y;
    const Eigen::Ref<const Eigen::VectorXd> m_y_L;
    const Eigen::Ref<const Eigen::VectorXd> m_y_R;
    const Eigen::Ref<const Eigen::MatrixXd> m_X;
    const int m_n;
    const int m_p;
    Eigen::VectorXd m_eta;
    // Preallocated scratch, reused (overwritten) every call -- avoids a
    // fresh heap allocation per operator()/hessian() call, which LBFGS line
    // search invokes many times per outer iteration. See TODO-28.
    Eigen::Array<bool, Eigen::Dynamic, 1> m_is_exact;
    Eigen::ArrayXd m_is_exact_d;  // 0/1 double weights, arithmetic-blend style (see WeibullAFTLikelihood above)
    Eigen::ArrayXd m_y_safe, m_log_y_safe, m_w, m_exp_w;
    Eigen::VectorXd m_d_eta, m_beta_weights, m_cross_weights;

    // Per-row censored-branch derivative pieces, valid uniformly for
    // right-censored (y_R = Inf), left-censored (y_L = 0), and
    // interval-censored (both finite) rows -- exact rows (m_y[i] finite)
    // never reach this. See interval_censored_survival_response.md TODO-3.
    struct CensoredRow {
        double D, D_eta, D_logsigma, D_aa, D_bb;
        BoundTerms L, U;
    };

    CensoredRow censored_row_terms(int i, double eta_i, double sigma) const {
        const bool left = m_y_L[i] <= 0.0;
        const bool right = !std::isfinite(m_y_R[i]);
        const double a = left ? 0.0 : std::min((std::log(m_y_L[i]) - eta_i) / sigma, 700.0);
        const double b = right ? 0.0 : std::min((std::log(m_y_R[i]) - eta_i) / sigma, 700.0);
        CensoredRow r;
        r.L = left ? bound_terms_degenerate(1.0) : bound_terms_finite(a);
        r.U = right ? bound_terms_degenerate(0.0) : bound_terms_finite(b);
        r.D = r.L.S - r.U.S;
        r.D_eta = (r.L.uS - r.U.uS) / sigma;
        r.D_logsigma = r.L.wuS - r.U.wuS;
        r.D_aa = r.L.u2S - r.L.uS;
        r.D_bb = r.U.uS - r.U.u2S;
        return r;
    }

public:
    WeibullAFTLikelihoodGeneral(const Eigen::Ref<const Eigen::VectorXd>& y,
                         const Eigen::Ref<const Eigen::VectorXd>& y_L,
                         const Eigen::Ref<const Eigen::VectorXd>& y_R,
                         const Eigen::Ref<const Eigen::MatrixXd>& X) :
        m_y(y), m_y_L(y_L), m_y_R(y_R), m_X(X), m_n(y.size()), m_p(X.cols()),
        m_eta(m_n), m_is_exact(y.array().isFinite()),
        m_is_exact_d(m_is_exact.template cast<double>()),
        // y (hence is_exact/y_safe/its log) never changes across calls --
        // precompute once here rather than every operator()/hessian() call.
        m_y_safe(m_is_exact.select(y.array(), 1.0)),
        m_log_y_safe(m_y_safe.log()),
        m_w(m_n), m_exp_w(m_n), m_d_eta(m_n), m_beta_weights(m_n),
        m_cross_weights(m_n) {}

    double operator()(const Eigen::VectorXd& params, Eigen::VectorXd& grad) {
        // params: [beta (p), log_sigma (1)]
        const auto beta = params.head(m_p);
        double log_sigma = params[m_p];
        double sigma = std::exp(log_sigma);

        m_eta.noalias() = m_X * beta;

        // Vectorized exact-row path (the common case): Eigen's array .log()/
        // .exp() are SIMD-batched, unlike a scalar std::log/std::exp per row
        // -- a scalar per-row loop over ALL rows (exact included) cost a
        // real, measured ~3x slowdown vs. WeibullAFTLikelihood's fully-
        // vectorized implementation (interval_censored_survival_response.md
        // TODO-28). Arithmetic-blended via m_is_exact_d (0/1 weights, same
        // style as WeibullAFTLikelihood's `dead`-weighted formula) rather
        // than .select(), which measured slower. Bit-identical to the
        // scalar formula on exact rows -- only the vectorization strategy
        // changed.
        m_w = ((m_log_y_safe - m_eta.array()) / sigma).min(700.0);
        m_exp_w = m_w.exp();

        double loglik = (m_is_exact_d * (m_w - log_sigma - m_log_y_safe - m_exp_w)).sum();
        m_d_eta = (m_is_exact_d * (m_exp_w - 1.0) / sigma).matrix();
        double d_ll_d_log_sigma = (m_is_exact_d * (m_exp_w * m_w - (m_w + 1.0))).sum();

        // Scalar pass, censored rows only (typically the minority).
        for (int i = 0; i < m_n; ++i) {
            if (!m_is_exact[i]) {
                const CensoredRow r = censored_row_terms(i, m_eta[i], sigma);
                loglik += std::log(r.D);
                m_d_eta[i] = r.D_eta / r.D;
                d_ll_d_log_sigma += r.D_logsigma / r.D;
            }
        }

        grad.setZero();
        grad.head(m_p).noalias() = -m_X.transpose() * m_d_eta;
        grad[m_p] = -d_ll_d_log_sigma;

        return -loglik;
    }

    // Per-unit score of the log-likelihood (n x (p+1), columns [beta, log_sigma]):
    // row i is d log L_i / d params, the same per-row terms operator() sums, so
    // colSums equal minus its gradient (v1.1.0-TODO-294 plan TODO-20). Exact
    // rows: x_i (e^w - 1)/sigma and e^w w - (w + 1); censored rows (right, left
    // or interval): x_i D_eta / D and D_logsigma / D.
    Eigen::MatrixXd score_contributions(const Eigen::VectorXd& params) {
        const auto beta = params.head(m_p);
        const double sigma = std::exp(params[m_p]);
        m_eta.noalias() = m_X * beta;
        m_w = ((m_log_y_safe - m_eta.array()) / sigma).min(700.0);
        m_exp_w = m_w.exp();
        Eigen::ArrayXd s_eta = m_is_exact_d * (m_exp_w - 1.0) / sigma;
        Eigen::ArrayXd s_logsigma = m_is_exact_d * (m_exp_w * m_w - (m_w + 1.0));
        for (int i = 0; i < m_n; ++i) {
            if (!m_is_exact[i]) {
                const CensoredRow r = censored_row_terms(i, m_eta[i], sigma);
                s_eta[i] = r.D_eta / r.D;
                s_logsigma[i] = r.D_logsigma / r.D;
            }
        }
        Eigen::MatrixXd U(m_n, m_p + 1);
        U.leftCols(m_p) = m_X.array().colwise() * s_eta;
        U.col(m_p) = s_logsigma.matrix();
        return U;
    }

    Eigen::MatrixXd hessian(const Eigen::VectorXd& params) {
        int total_p = params.size();
        Eigen::MatrixXd H = Eigen::MatrixXd::Zero(total_p, total_p);
        const auto beta = params.head(m_p);
        double sigma = std::exp(params[m_p]);
        m_eta.noalias() = m_X * beta;

        m_w = ((m_log_y_safe - m_eta.array()) / sigma).min(700.0);
        m_exp_w = m_w.exp();

        m_beta_weights = (m_is_exact_d * m_exp_w / (sigma * sigma)).matrix();
        m_cross_weights =
            (m_is_exact_d * (m_exp_w * (m_w + 1.0) - 1.0) / sigma).matrix();
        double diag_logsigma =
            (m_is_exact_d * (m_exp_w * (m_w.square() + m_w) - m_w)).sum();

        for (int i = 0; i < m_n; ++i) {
            const double eta_i = m_eta[i];
            if (!m_is_exact[i]) {
                const CensoredRow r = censored_row_terms(i, eta_i, sigma);
                const double d2ll_deta2 =
                    -(r.D_eta * r.D_eta) / (r.D * r.D) + (r.D_aa + r.D_bb) / (sigma * sigma * r.D);
                const double bracket_eta_logsigma =
                    (r.L.wu2S - r.L.wuS - r.L.uS) + (r.U.wuS - r.U.wu2S + r.U.uS);
                const double d2ll_deta_dlogsigma =
                    -(r.D_eta * r.D_logsigma) / (r.D * r.D) + bracket_eta_logsigma / (sigma * r.D);
                const double bracket_logsigma2 =
                    (r.L.w2u2S - r.L.w2uS - r.L.wuS) + (r.U.w2uS - r.U.w2u2S + r.U.wuS);
                const double d2ll_dlogsigma2 =
                    -(r.D_logsigma * r.D_logsigma) / (r.D * r.D) + bracket_logsigma2 / r.D;

                m_beta_weights[i] = -d2ll_deta2;
                m_cross_weights[i] = -d2ll_deta_dlogsigma;
                diag_logsigma += -d2ll_dlogsigma2;
            }
        }

        H.topLeftCorner(m_p, m_p).noalias() = weighted_crossprod(m_X, m_beta_weights);
        H.topRightCorner(m_p, 1).noalias() = m_X.transpose() * m_cross_weights;
        H(m_p, m_p) = diag_logsigma;
        H.bottomLeftCorner(1, m_p) = H.topRightCorner(m_p, 1).transpose();
        return H;
    }
};

// OLS-on-log-scale smart-start needs one number per subject; left-censored
// rows have no usable lower bound and are excluded by the start heuristic.
void general_to_effective(const Eigen::Ref<const Eigen::VectorXd>& y,
                           const Eigen::Ref<const Eigen::VectorXd>& y_L,
                           const Eigen::Ref<const Eigen::VectorXd>& y_R,
                           Eigen::VectorXd& y_eff,
                           Eigen::VectorXd& dead_eff) {
    const int n = (int)y.size();
    y_eff.resize(n);
    dead_eff.resize(n);
    for (int i = 0; i < n; ++i) {
        if (std::isfinite(y[i])) {
            y_eff[i] = y[i];
            dead_eff[i] = 1.0;
        } else {
            y_eff[i] = y_L[i];
            dead_eff[i] = 0.0;
        }
    }
}

// Internal column standardization for the Weibull AFT fitters
// (v1.0.6-TODO-112). With covariates on their raw scale (age in years,
// lymph-node counts, ...) next to an intercept, the likelihood is badly
// conditioned and both L-BFGS and Newton-Raphson hit maxit far from the
// optimum, so callers saw non-convergence (and dropped covariates). The fit
// therefore runs on X_s = X A, where A rescales (and, when an intercept
// column is present and free, centers) every column that is far from unit
// scale. eta = X beta = X_s theta with beta = A theta, so the original-scale
// parameters are a linear map of the standardized ones:
//   params_orig = T params_s,  T = blockdiag(A, 1)  (log_sigma unchanged).
// Column j transformed with mean m_j, sd s_j, intercept column k holding the
// constant c:  A(j,j) = 1/s_j,  A(k,j) = -m_j / (c s_j);  inverse
// Ainv(j,j) = s_j,  Ainv(k,j) = m_j / c.
//
// Columns left alone: the intercept, other constant columns, columns
// already near unit scale (sd in [0.25, 4] and, when centering is possible,
// |mean| <= 1; this keeps a balanced 0/1 treatment column untouched while a
// rare 0/1 indicator such as a missingness dummy, sd ~0.15, is rescaled),
// and any column whose coefficient is
// fixed via fixed_idx. If the intercept itself is fixed, columns are scaled
// but not centered. With those rules every fixed parameter maps to itself
// (its row of T is a unit row), so fixed values carry over unchanged. Data
// that need no transformation run exactly the code path used before.
struct WeibullColumnScaling {
    bool active = false;
    Eigen::MatrixXd Xs;    // standardized design, n x p
    Eigen::MatrixXd T;     // (p+1) x (p+1): params_orig = T * params_s
    Eigen::MatrixXd Tinv;  // params_s = Tinv * params_orig
};

inline WeibullColumnScaling make_weibull_column_scaling(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                                        const FixedParamSpec& fixed_spec) {
    WeibullColumnScaling sc;
    const int n = (int)X.rows();
    const int p = (int)X.cols();
    if (n < 2 || p < 1 || !X.allFinite()) return sc;

    std::vector<char> is_fixed(p + 1, 0);
    if (fixed_spec.has_fixed) {
        for (int i = 0; i < fixed_spec.fixed_idx.size(); ++i) is_fixed[fixed_spec.fixed_idx[i]] = 1;
    }

    // Intercept: the first constant, nonzero column.
    int k = -1;
    double c = 0.0;
    for (int j = 0; j < p && k < 0; ++j) {
        const double v0 = X(0, j);
        if (v0 != 0.0 && (X.col(j).array() == v0).all()) { k = j; c = v0; }
    }
    const bool can_center = (k >= 0) && !is_fixed[k];

    Eigen::VectorXd m = Eigen::VectorXd::Zero(p), s = Eigen::VectorXd::Ones(p);
    std::vector<char> transform(p, 0);
    bool any = false;
    for (int j = 0; j < p; ++j) {
        if (j == k || is_fixed[j]) continue;
        const auto col = X.col(j).array();
        const double mean = col.mean();
        const double sd = std::sqrt((col - mean).square().sum() / (n - 1));
        if (!(sd > 1e-12 * std::max(1.0, std::abs(mean)))) continue;  // constant
        const bool scale_off = sd < 0.25 || sd > 4.0;
        const bool center_off = can_center && std::abs(mean) > 1.0;
        if (!scale_off && !center_off) continue;
        transform[j] = 1;
        any = true;
        s[j] = sd;
        m[j] = can_center ? mean : 0.0;
    }
    if (!any) return sc;

    sc.active = true;
    sc.T = Eigen::MatrixXd::Identity(p + 1, p + 1);
    sc.Tinv = Eigen::MatrixXd::Identity(p + 1, p + 1);
    sc.Xs = X;
    for (int j = 0; j < p; ++j) {
        if (!transform[j]) continue;
        sc.Xs.col(j) = (X.col(j).array() - m[j]) / s[j];
        sc.T(j, j) = 1.0 / s[j];
        sc.Tinv(j, j) = s[j];
        if (m[j] != 0.0) {
            sc.T(k, j) = -m[j] / (c * s[j]);
            sc.Tinv(k, j) = m[j] / c;
        }
    }
    return sc;
}

// Shared optimizer step of the two Weibull AFT fitters below: starting
// values, the (possibly standardized) optimization, and mapping the
// optimizer's params, gradient norm and minimum information eigenvalue back
// to the original scale. `fun` is the original-scale likelihood;
// `make_fun_s(Xs)` builds the same likelihood on a standardized design.
// `start_fun(Xfit)` returns the cold-start params for design Xfit.
template <typename Fun, typename MakeFun, typename StartFun>
LikelihoodFitResult fit_weibull_aft_with_column_scaling(
    Fun& fun,
    MakeFun make_fun_s,
    StartFun start_fun,
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const FixedParamSpec& fixed_spec,
    const std::optional<Eigen::VectorXd>& warm_start_params,
    int maxit,
    double tol,
    const std::string& optimization_alg,
    const std::optional<Eigen::MatrixXd>& warm_start_fisher_info,
    double convergence_tol = kEdiDefaultConvergenceTol) {
    const int p = (int)X.cols();
    Eigen::VectorXd params;
    if (warm_start_params.has_value()) {
        params = *warm_start_params;
        if (params.size() != p + 1) throw std::invalid_argument("warm_start_params must have length equal to ncol(X) + 1");
    }

    WeibullColumnScaling sc = make_weibull_column_scaling(X, fixed_spec);
    if (!sc.active) {
        if (!warm_start_params.has_value()) params = start_fun(Eigen::MatrixXd(X));
        params = apply_fixed_values(params, fixed_spec);
        Eigen::MatrixXd info;
        const Eigen::MatrixXd* info_ptr = nullptr;
        if (warm_start_fisher_info.has_value()) {
            info = *warm_start_fisher_info;
            info_ptr = &info;
        }
        // DECISION-v1.1.0-TODO-325: converged iff the gradient in SE units is <= convergence_tol.
        return optimize_fixed_likelihood(fun, params, fixed_spec, maxit, tol, optimization_alg, "lbfgs", 0, info_ptr,
                                         convergence_tol);
    }

    // Standardized scale. Fixed parameters map to themselves (see
    // make_weibull_column_scaling), so apply_fixed_values works on either scale.
    params = warm_start_params.has_value() ? Eigen::VectorXd(sc.Tinv * params) : start_fun(sc.Xs);
    params = apply_fixed_values(params, fixed_spec);
    Eigen::MatrixXd info;
    const Eigen::MatrixXd* info_ptr = nullptr;
    if (warm_start_fisher_info.has_value()) {
        // l_s(theta) = l(T theta)  =>  I_s = T' I T.
        info = sc.T.transpose() * (*warm_start_fisher_info) * sc.T;
        info_ptr = &info;
    }
    auto fun_s = make_fun_s(sc.Xs);
    LikelihoodFitResult fit = optimize_fixed_likelihood(fun_s, params, fixed_spec, maxit, tol, optimization_alg, "lbfgs", 0, info_ptr,
                                                        convergence_tol);
    if (fit.params.size() != p + 1) return fit;

    // Newton polish on the standardized scale. L-BFGS stops on its relative
    // function-decrease rule (delta = tol on a log-likelihood in the
    // thousands) while coefficients are still ~1e-3 off, and the damped
    // Newton path falls back to L-BFGS when its start is outside the concave
    // region. Once on the well-conditioned standardized scale and next to the
    // optimum, a few full Newton steps reach gradient ~tol. A step is taken
    // only when the free information block is positive definite and the step
    // lowers the gradient norm without raising the objective beyond rounding.
    // DECISION-v1.1.0-TODO-325b (owner ruling 2026-12-16): the polish sets converged only when the free block passes
    // the shared rule, lambda = sqrt(g' H^-1 g) <= convergence_tol (lambda is invariant to the standardization, so
    // it is judged on the standardized scale); ||g|| < tol alone no longer certifies. Otherwise the driver's verdict
    // stands.
    if (fit.params.allFinite()) {
        const Eigen::VectorXi& free = fixed_spec.free_idx;
        const double ctol = edi_sanitize_convergence_tol(convergence_tol);
        Eigen::VectorXd grad(p + 1);
        double value = fun_s(fit.params, grad);
        double gnorm = subset_vector(grad, free).norm();
        bool certified = false;
        double lambda = std::numeric_limits<double>::quiet_NaN();
        for (int it = 0; it <= 5 && std::isfinite(value) && std::isfinite(gnorm); ++it) {
            const Eigen::MatrixXd H_free = subset_matrix(fun_s.hessian(fit.params), free, free);
            const NewtonDecrementResult nd = newton_decrement(subset_vector(grad, free), H_free);
            lambda = nd.ok ? newton_decrement_lambda(nd.lambda2) : std::numeric_limits<double>::quiet_NaN();
            certified = nd.ok && lambda <= ctol;
            // Keep polishing while ||g|| >= tol (as before the ruling) or lambda is above convergence_tol.
            if ((certified && gnorm < tol) || it == 5) break;
            Eigen::LLT<Eigen::MatrixXd> llt(H_free);
            if (llt.info() != Eigen::Success) break;
            const Eigen::VectorXd step = llt.solve(subset_vector(grad, free));
            if (!step.allFinite()) break;
            Eigen::VectorXd cand = fit.params;
            for (int i = 0; i < free.size(); ++i) cand[free[i]] -= step[i];
            Eigen::VectorXd cand_grad(p + 1);
            const double cand_value = fun_s(cand, cand_grad);
            const double cand_gnorm = subset_vector(cand_grad, free).norm();
            if (!std::isfinite(cand_value) || !std::isfinite(cand_gnorm) || cand_gnorm >= gnorm ||
                cand_value > value + 1e-10 * std::max(1.0, std::abs(value))) break;
            fit.params = cand;
            grad = cand_grad;
            value = cand_value;
            gnorm = cand_gnorm;
        }
        if (std::isfinite(value)) fit.value = value;  // objective at fit.params
        if (certified) {
            fit.converged = true;
            fit.hit_iteration_cap = false;
            fit.newton_decrement = lambda;
            fit.decrement_plateau = false;
        }
    }
    fit.params = sc.T * fit.params;
    fit.params = apply_fixed_values(fit.params, fixed_spec);  // exact, no round-off drift
    if (fit.params.allFinite()) {
        // Report the free-parameter gradient norm on the original scale.
        Eigen::VectorXd grad(p + 1);
        fun(fit.params, grad);
        if (grad.allFinite()) fit.gradient_norm = subset_vector(grad, fixed_spec.free_idx).norm();
        if (std::isfinite(fit.min_eigenvalue_information)) {
            const Eigen::MatrixXd H = fun.hessian(fit.params);
            Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(
                subset_matrix(H, fixed_spec.free_idx, fixed_spec.free_idx), Eigen::EigenvaluesOnly);
            if (es.info() == Eigen::Success) fit.min_eigenvalue_information = es.eigenvalues().minCoeff();
        }
    }
    return fit;
}

// Case-weighted exact/right-censored Weibull AFT negative log-likelihood
// (v1.1.0-TODO-320, Bayesian-bootstrap refits): WeibullAFTLikelihood's
// per-row log-likelihood, score and information each multiplied by the row's
// case weight, the likelihood survival::survreg(dist = "weibull", weights =)
// maximizes. Parameters are [beta, log(sigma)].
class EdiCaseWeightedWeibullAFTLikelihood {
private:
    const Eigen::Ref<const Eigen::VectorXd> m_y;
    const Eigen::Ref<const Eigen::VectorXd> m_dead;
    const Eigen::Ref<const Eigen::MatrixXd> m_X;
    const Eigen::Ref<const Eigen::VectorXd> m_wt;
    const int m_n;
    const int m_p;
    const Eigen::VectorXd m_log_y;
    Eigen::VectorXd m_eta;
    Eigen::ArrayXd m_w;
    Eigen::ArrayXd m_exp_w;
    Eigen::VectorXd m_d_eta;
    Eigen::VectorXd m_beta_weights;
    Eigen::VectorXd m_cross_weights;

public:
    EdiCaseWeightedWeibullAFTLikelihood(const Eigen::Ref<const Eigen::VectorXd>& y,
                                        const Eigen::Ref<const Eigen::VectorXd>& dead,
                                        const Eigen::Ref<const Eigen::MatrixXd>& X,
                                        const Eigen::Ref<const Eigen::VectorXd>& wt) :
        m_y(y), m_dead(dead), m_X(X), m_wt(wt), m_n(y.size()), m_p(X.cols()),
        m_log_y(y.array().log().matrix()), m_eta(m_n), m_w(m_n),
        m_exp_w(m_n), m_d_eta(m_n), m_beta_weights(m_n),
        m_cross_weights(m_n) {}

    double operator()(const Eigen::VectorXd& params, Eigen::VectorXd& grad) {
        const auto beta = params.head(m_p);
        const double log_sigma = params[m_p];
        const double sigma = std::exp(log_sigma);
        const auto wt = m_wt.array();

        m_eta.noalias() = m_X * beta;
        m_w = ((m_log_y - m_eta) / sigma).array().min(700.0);
        m_exp_w = m_w.exp();
        const auto dead = m_dead.array();
        const double loglik = (wt * (dead * (m_w - log_sigma - m_log_y.array()) - m_exp_w)).sum();
        m_d_eta = (wt * (m_exp_w - dead) / sigma).matrix();
        const double d_ll_d_log_sigma = (wt * (m_exp_w * m_w - dead * (m_w + 1.0))).sum();

        grad.setZero();
        grad.head(m_p).noalias() = -m_X.transpose() * m_d_eta;
        grad[m_p] = -d_ll_d_log_sigma;
        return -loglik;
    }

    Eigen::MatrixXd hessian(const Eigen::VectorXd& params) {
        const int total_p = params.size();
        Eigen::MatrixXd H = Eigen::MatrixXd::Zero(total_p, total_p);
        const auto beta = params.head(m_p);
        const double sigma = std::exp(params[m_p]);
        const auto wt = m_wt.array();
        m_eta.noalias() = m_X * beta;
        m_w = ((m_log_y - m_eta) / sigma).array().min(700.0);
        m_exp_w = m_w.exp();
        m_beta_weights = (wt * m_exp_w / (sigma * sigma)).matrix();
        m_cross_weights =
            (wt * (m_exp_w * (m_w + 1.0) - m_dead.array()) / sigma).matrix();

        H.topLeftCorner(m_p, m_p).noalias() = m_X.transpose() * m_beta_weights.asDiagonal() * m_X;
        H.topRightCorner(m_p, 1).noalias() = m_X.transpose() * m_cross_weights;
        H(m_p, m_p) = (wt * (m_exp_w * (m_w.square() + m_w) - m_dead.array() * m_w)).sum();
        H.bottomLeftCorner(1, m_p) = H.topRightCorner(m_p, 1).transpose();
        return H;
    }

    // Per-row score of the log-likelihood times the case weight (n x (p+1)),
    // the rows survival::residuals.survreg(type = "dfbeta") is built from
    // before the vcov multiply (weighted, as survreg(robust = TRUE) uses them).
    Eigen::MatrixXd weighted_score_rows(const Eigen::VectorXd& params) {
        const auto beta = params.head(m_p);
        const double sigma = std::exp(params[m_p]);
        const auto wt = m_wt.array();
        m_eta.noalias() = m_X * beta;
        m_w = ((m_log_y - m_eta) / sigma).array().min(700.0);
        m_exp_w = m_w.exp();
        const auto dead = m_dead.array();
        const Eigen::ArrayXd s_eta = wt * (m_exp_w - dead) / sigma;
        Eigen::MatrixXd U(m_n, m_p + 1);
        U.leftCols(m_p) = m_X.array().colwise() * s_eta;
        U.col(m_p) = (wt * (m_exp_w * m_w - dead * (m_w + 1.0))).matrix();
        return U;
    }
};

// Full Newton steps on the original scale until the free-parameter score norm
// is below `gtol` (v1.1.0-TODO-320): the weighted refits are compared with
// survreg's Newton optimum, so the L-BFGS stopping rule (relative objective
// decrease) is not tight enough on its own. A step is taken only when the
// free information block is positive definite and the step lowers the score
// norm without raising the objective beyond rounding.
template <typename Fun>
void edi_weibull_newton_polish(Fun& fun, LikelihoodFitResult& fit, const FixedParamSpec& fixed_spec, double gtol, int max_steps = 25) {
    if (!fit.params.allFinite()) return;
    const int np = (int)fit.params.size();
    const Eigen::VectorXi& free = fixed_spec.free_idx;
    Eigen::VectorXd grad(np);
    double value = fun(fit.params, grad);
    double gnorm = subset_vector(grad, free).norm();
    for (int it = 0; it < max_steps && std::isfinite(value) && std::isfinite(gnorm) && gnorm >= gtol; ++it) {
        Eigen::LLT<Eigen::MatrixXd> llt(subset_matrix(fun.hessian(fit.params), free, free));
        if (llt.info() != Eigen::Success) break;
        const Eigen::VectorXd step = llt.solve(subset_vector(grad, free));
        if (!step.allFinite()) break;
        Eigen::VectorXd cand = fit.params;
        for (int i = 0; i < free.size(); ++i) cand[free[i]] -= step[i];
        Eigen::VectorXd cand_grad(np);
        const double cand_value = fun(cand, cand_grad);
        const double cand_gnorm = subset_vector(cand_grad, free).norm();
        if (!std::isfinite(cand_value) || !std::isfinite(cand_gnorm) || cand_gnorm >= gnorm ||
            cand_value > value + 1e-10 * std::max(1.0, std::abs(value))) break;
        fit.params = cand;
        grad = cand_grad;
        value = cand_value;
        gnorm = cand_gnorm;
    }
    if (std::isfinite(value)) fit.value = value;
    if (std::isfinite(gnorm)) {
        fit.gradient_norm = gnorm;
        if (gnorm < gtol) {
            fit.converged = true;
            fit.hit_iteration_cap = false;
        }
    }
}

// Error distribution of a location-scale AFT model log(T) = X beta + sigma W.
enum class EdiAFTErrorDist { extreme_value, gaussian, logistic };

// Exact/right-censored location-scale AFT negative log-likelihood in
// survival::survreg's parameterization: parameters [beta, log(sigma)], W
// standard minimum extreme value (dist = "weibull"), standard normal
// ("lognormal") or standard logistic ("loglogistic"). Each event contributes
// log f0(z) - log(sigma) - log(t) (the -log(t) Jacobian of the log
// transform, which survreg's reported loglik includes), each censored row
// log S0(z), z = (log(t) - x'beta) / sigma. Writing l(z) for a row's log f0 or
// log S0 and l', l'' for its z-derivatives, dz/dbeta = -x / sigma and
// dz/dlog(sigma) = -z give the analytic score and observed information below:
//   d(-ll)/dbeta          = sum (l' / sigma) x
//   d(-ll)/dlog(sigma)    = sum (l' z + delta)
//   d2(-ll)/dbeta dbeta'  = sum (-l'' / sigma^2) x x'
//   d2(-ll)/dbeta dlog(s) = sum (-(l'' z + l') / sigma) x
//   d2(-ll)/dlog(s)^2     = sum (-(l'' z^2 + l' z)).
// The extreme-value case is the same likelihood as WeibullAFTLikelihood.
class EdiLocationScaleAFTLikelihood {
private:
    const Eigen::Ref<const Eigen::VectorXd> m_y;
    const Eigen::Ref<const Eigen::VectorXd> m_dead;
    const Eigen::Ref<const Eigen::MatrixXd> m_X;
    const EdiAFTErrorDist m_dist;
    const int m_n;
    const int m_p;
    const Eigen::VectorXd m_log_y;
    Eigen::VectorXd m_eta;
    Eigen::VectorXd m_z;
    Eigen::VectorXd m_d1;
    Eigen::VectorXd m_d2;

    static double softplus(double z) {  // log(1 + exp(z)) without overflow
        return z > 0.0 ? z + std::log1p(std::exp(-z)) : std::log1p(std::exp(z));
    }

    // Row log-likelihood term l(z) and its first two z-derivatives.
    double row_terms(double z, bool event, double& d1, double& d2) const {
        switch (m_dist) {
        case EdiAFTErrorDist::extreme_value: {
            const double ez = std::exp(std::min(z, 700.0));
            d2 = -ez;
            if (event) { d1 = 1.0 - ez; return z - ez; }
            d1 = -ez;
            return -ez;
        }
        case EdiAFTErrorDist::gaussian: {
            if (event) {
                d1 = -z;
                d2 = -1.0;
                return -0.5 * z * z - 0.918938533204672741780329736406;  // log(sqrt(2 pi))
            }
            const double log_s = edi_pnorm(z, false, true);
            const double lambda = std::exp(edi_dnorm(z, true) - log_s);  // inverse Mills ratio
            d1 = -lambda;
            d2 = -lambda * (lambda - z);
            return log_s;
        }
        case EdiAFTErrorDist::logistic:
        default: {
            const double F = z >= 0.0 ? 1.0 / (1.0 + std::exp(-z)) : std::exp(z) / (1.0 + std::exp(z));
            const double Fbar = z >= 0.0 ? std::exp(-z) / (1.0 + std::exp(-z)) : 1.0 / (1.0 + std::exp(z));
            const double sp = softplus(z);
            if (event) {
                d1 = Fbar - F;
                d2 = -2.0 * F * Fbar;
                return z - 2.0 * sp;
            }
            d1 = -F;
            d2 = -F * Fbar;
            return -sp;
        }
        }
    }

    // Fills m_z, m_d1, m_d2 at params; returns the log-likelihood.
    double evaluate(const Eigen::VectorXd& params) {
        const double log_sigma = params[m_p];
        const double sigma = std::exp(log_sigma);
        m_eta.noalias() = m_X * params.head(m_p);
        double ll = 0.0;
        for (int i = 0; i < m_n; ++i) {
            const bool event = m_dead[i] > 0.5;
            m_z[i] = (m_log_y[i] - m_eta[i]) / sigma;
            double d1 = 0.0, d2 = 0.0;
            ll += row_terms(m_z[i], event, d1, d2);
            if (event) ll -= log_sigma + m_log_y[i];
            m_d1[i] = d1;
            m_d2[i] = d2;
        }
        return ll;
    }

public:
    EdiLocationScaleAFTLikelihood(const Eigen::Ref<const Eigen::VectorXd>& y,
                                  const Eigen::Ref<const Eigen::VectorXd>& dead,
                                  const Eigen::Ref<const Eigen::MatrixXd>& X,
                                  EdiAFTErrorDist dist) :
        m_y(y), m_dead(dead), m_X(X), m_dist(dist), m_n(y.size()), m_p(X.cols()),
        m_log_y(y.array().log().matrix()), m_eta(m_n), m_z(m_n), m_d1(m_n), m_d2(m_n) {}

    double operator()(const Eigen::VectorXd& params, Eigen::VectorXd& grad) {
        const double ll = evaluate(params);
        const double sigma = std::exp(params[m_p]);
        grad.setZero();
        grad.head(m_p).noalias() = m_X.transpose() * (m_d1 / sigma);
        grad[m_p] = (m_d1.array() * m_z.array() + m_dead.array()).sum();
        return -ll;
    }

    Eigen::MatrixXd hessian(const Eigen::VectorXd& params) {
        evaluate(params);
        const double sigma = std::exp(params[m_p]);
        const int total_p = params.size();
        Eigen::MatrixXd H = Eigen::MatrixXd::Zero(total_p, total_p);
        const Eigen::VectorXd beta_weights = (-m_d2.array() / (sigma * sigma)).matrix();
        const Eigen::VectorXd cross_weights = (-(m_d2.array() * m_z.array() + m_d1.array()) / sigma).matrix();
        H.topLeftCorner(m_p, m_p).noalias() = m_X.transpose() * beta_weights.asDiagonal() * m_X;
        H.topRightCorner(m_p, 1).noalias() = m_X.transpose() * cross_weights;
        H(m_p, m_p) = -(m_d2.array() * m_z.array().square() + m_d1.array() * m_z.array()).sum();
        H.bottomLeftCorner(1, m_p) = H.topRightCorner(m_p, 1).transpose();
        return H;
    }
};

inline EdiAFTErrorDist edi_aft_error_dist_from_name(const std::string& dist) {
    if (dist == "weibull") return EdiAFTErrorDist::extreme_value;
    if (dist == "lognormal") return EdiAFTErrorDist::gaussian;
    if (dist == "loglogistic") return EdiAFTErrorDist::logistic;
    throw std::invalid_argument("dist must be one of \"weibull\", \"lognormal\" or \"loglogistic\".");
}

} // namespace

template <typename WeibullLikelihood>
static edi::ResultMap weibull_aft_fit_result(WeibullLikelihood& fun, const LikelihoodFitResult& fit,
    const FixedParamSpec& fixed_spec, int p, bool estimate_only) {
    if (estimate_only) {
        return edi::ResultMap()
            .set("b", fit.params.head(p))
            .set("log_sigma", fit.params[p])
            .set("converged", fit.converged)
            .set("num_iter", fit.niter)
            .set("hit_iteration_cap", fit.hit_iteration_cap)
            .set("gradient_norm", fit.gradient_norm)
            .set("newton_decrement", fit.newton_decrement)
            .set("decrement_plateau", fit.decrement_plateau)
            .set("min_eigenvalue_information", fit.min_eigenvalue_information);
    }

    Eigen::MatrixXd hess = fun.hessian(fit.params);
    Eigen::VectorXd score = -likelihood_score(fun, fit.params);
    Eigen::MatrixXd neg_hess = -hess;
    // Fixed coefficients have no estimated covariance. Keep full information
    // for likelihood tests, but invert only the free-parameter block here.
    Eigen::MatrixXd vcov = fixed_spec.has_fixed
        ? expand_free_covariance(p + 1, fixed_spec,
            covariance_from_information(subset_matrix(hess, fixed_spec.free_idx, fixed_spec.free_idx)), true)
        : covariance_from_information(hess);
    return edi::ResultMap()
        .set("params", fit.params)
        .set("neg_loglik", fit.value)
        .set("neg_ll", fit.value)
        .set("loglik", std::isfinite(fit.value) ? -fit.value : std::numeric_limits<double>::quiet_NaN())
        .set("converged", fit.converged)
        .set("num_iter", fit.niter)
        .set("hit_iteration_cap", fit.hit_iteration_cap)
        .set("gradient_norm", fit.gradient_norm)
        .set("newton_decrement", fit.newton_decrement)
        .set("decrement_plateau", fit.decrement_plateau)
        .set("min_eigenvalue_information", fit.min_eigenvalue_information)
        .set("score", score)
        .set("observed_information", hess)
        .set("hessian", neg_hess)
        .set("information", hess)
        .set("information_type", std::string("observed"))
        .set("vcov", vcov);
}

// Portable core: same fit as fast_weibull_regression_cpp below, but built
// directly on edi::ResultMap rather than _helper_functions.h's Rcpp-coupled
// make_uniform_likelihood_fit_result (params/neg_loglik/converged/score/
// observed_information/hessian/information/information_type/vcov -- same
// field set, information_type fixed at "observed" since fisher_information
// is never passed here, matching that helper's own default). Fast path:
// exact/right-censored responses only -- see WeibullAFTLikelihood's own
// comment and TODO-28. For left-/interval-censored responses, use
// fast_weibull_regression_left_interval_censoring_internal below instead.
edi::ResultMap fast_weibull_regression_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXd>& dead,
    std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
    bool smart_cold_start = true,
    bool estimate_only = false,
    int maxit = 100,
    double tol = 1e-8,
    std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
    std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
    std::string optimization_alg = "lbfgs",
    std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt,
    double convergence_tol = kEdiDefaultConvergenceTol
) {
    int p = (int)X.cols();
    require_square_matrix(warm_start_fisher_info, p + 1, "warm_start_fisher_info");
    FixedParamSpec fixed_spec = make_fixed_param_spec(p + 1, fixed_idx, fixed_values);
    WeibullAFTLikelihood fun(y, dead, X);

    // Fit on internally standardized columns when X is badly scaled, results
    // mapped back to X's scale (v1.0.6-TODO-112; see make_weibull_column_scaling).
    LikelihoodFitResult fit = fit_weibull_aft_with_column_scaling(
        fun,
        [&](const Eigen::MatrixXd& Xs) { return WeibullAFTLikelihood(y, dead, Xs); },
        [&](const Eigen::MatrixXd& Xfit) {
            WeibullStart legacy_start;
            legacy_start.beta = Eigen::VectorXd::Zero(p);
            legacy_start.log_sigma = 0.0;
            WeibullStart start = smart_cold_start ? weibull_aft_start_or_legacy(Xfit, y, dead, legacy_start, fixed_spec) : legacy_start;
            return weibull_start_to_params(start);
        },
        X, fixed_spec, warm_start_params, maxit, tol, optimization_alg, warm_start_fisher_info, convergence_tol);

    return weibull_aft_fit_result(fun, fit, fixed_spec, p, estimate_only);
}

// Portable core: exact/right-censored location-scale AFT fit (Weibull,
// lognormal or log-logistic errors) in survival::survreg's parameterization,
// [beta on the columns of X, log(sigma)]. X carries its own intercept column.
// Cold start: OLS of log(y) on X, sigma from the event rows' residual SD
// (clamped to [0.01, 10]); damped Newton then L-BFGS on the shared optimizer
// (on standardized columns when X is badly scaled, see
// make_weibull_column_scaling), then full Newton steps to a score norm below
// `tol`. vcov is the inverse observed information, survreg's default
// (non-robust) variance. Same result fields as fast_weibull_regression_internal.
edi::ResultMap fast_location_scale_aft_regression_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXd>& dead,
    const std::string& dist,
    int maxit = 100,
    double tol = 1e-8
) {
    const int n = (int)X.rows();
    const int p = (int)X.cols();
    if (y.size() != n || dead.size() != n) throw std::invalid_argument("y and dead must have one entry per row of X.");
    if (!y.allFinite() || !(y.array() > 0.0).all()) throw std::invalid_argument("y must be finite and positive.");
    const EdiAFTErrorDist err = edi_aft_error_dist_from_name(dist);
    FixedParamSpec fixed_spec = make_fixed_param_spec(p + 1);
    EdiLocationScaleAFTLikelihood fun(y, dead, X, err);
    const Eigen::VectorXd log_y = y.array().log().matrix();

    LikelihoodFitResult fit = fit_weibull_aft_with_column_scaling(
        fun,
        [&](const Eigen::MatrixXd& Xs) { return EdiLocationScaleAFTLikelihood(y, dead, Xs, err); },
        [&](const Eigen::MatrixXd& Xfit) {
            Eigen::VectorXd params = Eigen::VectorXd::Zero(p + 1);
            double sse = 0.0, n_events = 0.0;
            if (p > 0) {
                Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr(Xfit);
                if (qr.rank() == p) {
                    params.head(p) = qr.solve(log_y);
                    const Eigen::VectorXd r = log_y - Xfit * params.head(p);
                    for (int i = 0; i < n; ++i) if (dead[i] > 0.5) { sse += r[i] * r[i]; n_events += 1.0; }
                }
            }
            const double s = n_events > p ? std::sqrt(sse / (n_events - p)) : 1.0;
            params[p] = std::log(std::max(0.01, std::min(10.0, (std::isfinite(s) && s > 0.0) ? s : 1.0)));
            return params;
        },
        X, fixed_spec, std::nullopt, maxit, tol, "newton_raphson", std::nullopt);
    edi_weibull_newton_polish(fun, fit, fixed_spec, tol);
    return weibull_aft_fit_result(fun, fit, fixed_spec, p, false);
}

#ifndef EDI_CORE_ONLY
//' @title Compute Weibull Regression Score
//' @description Calculates the score vector (gradient of the log-likelihood) for a Weibull AFT regression model.
//' @param X A numeric matrix of predictors.
//' @param y A numeric vector of survival times.
//' @param dead A numeric vector of event indicators.
//' @param params A numeric vector of parameters [beta, log_sigma].
//' @return A numeric vector representing the score.
//' @export
//' @keywords internal
// [[Rcpp::export]]
Eigen::VectorXd get_weibull_regression_score_cpp(SEXP X,
                                                 SEXP y,
                                                 SEXP dead,
                                                 SEXP params) {
    NumericMatrix X_r(X);
    NumericVector y_r(y);
    NumericVector dead_r(dead);
    NumericVector params_r(params);
    Eigen::Map<const Eigen::MatrixXd> X_mat(X_r.begin(), X_r.nrow(), X_r.ncol());
    Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    Eigen::Map<const Eigen::VectorXd> dead_vec(dead_r.begin(), dead_r.size());
    Eigen::Map<const Eigen::VectorXd> params_vec(params_r.begin(), params_r.size());

    WeibullAFTLikelihood fun(y_vec, dead_vec, X_mat);
    Eigen::VectorXd grad(params_vec.size());
    fun(params_vec, grad);
    return -grad;
}

//' @title Compute Weibull Regression Hessian
//' @description Calculates the Hessian matrix (second derivatives of the log-likelihood) for a Weibull AFT regression model.
//' @param X A numeric matrix of predictors.
//' @param y A numeric vector of survival times.
//' @param dead A numeric vector of event indicators.
//' @param params A numeric vector of parameters [beta, log_sigma].
//' @return A numeric matrix representing the Hessian.
//' @export
//' @keywords internal
// [[Rcpp::export]]
Eigen::MatrixXd get_weibull_regression_hessian_cpp(SEXP X,
                                                   SEXP y,
                                                   SEXP dead,
                                                   SEXP params) {
    NumericMatrix X_r(X);
    NumericVector y_r(y);
    NumericVector dead_r(dead);
    NumericVector params_r(params);
    Eigen::Map<const Eigen::MatrixXd> X_mat(X_r.begin(), X_r.nrow(), X_r.ncol());
    Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    Eigen::Map<const Eigen::VectorXd> dead_vec(dead_r.begin(), dead_r.size());
    Eigen::Map<const Eigen::VectorXd> params_vec(params_r.begin(), params_r.size());

    WeibullAFTLikelihood fun(y_vec, dead_vec, X_mat);
    return -fun.hessian(params_vec);
}

// Per-unit Weibull AFT scores, exact / right-censored responses (v1.1.0-TODO-294
// plan TODO-20): the n x (p+1) matrix whose row i is d log L_i / d [beta,
// log_sigma] at `params` (survreg's log-scale parameterization). colSums equal
// get_weibull_regression_score_cpp(); the sandwich meat of
// SurvivalWeibullRegr / SurvivalKKWeibullMarginal is built from these rows.
// Internal (no R documentation): the sandwich-parts input of the robust SEs.
// [[Rcpp::export]]
Eigen::MatrixXd get_weibull_regression_score_contributions_cpp(const Eigen::Map<Eigen::MatrixXd>& X,
                                                               const Eigen::Map<Eigen::VectorXd>& y,
                                                               const Eigen::Map<Eigen::VectorXd>& dead,
                                                               const Eigen::Map<Eigen::VectorXd>& params) {
    const int n = (int)X.rows();
    const int p = (int)X.cols();
    if (y.size() != n || dead.size() != n) Rcpp::stop("y and dead must have one entry per row of X.");
    if (params.size() != p + 1) Rcpp::stop("params must have length ncol(X) + 1 ([beta, log_sigma]).");
    const Eigen::VectorXd unit_w = Eigen::VectorXd::Ones(n);
    EdiCaseWeightedWeibullAFTLikelihood fun(y, dead, X, unit_w);
    return fun.weighted_score_rows(params);
}

//' @title Fast Weibull AFT Regression (C++)
//' @description Weibull Accelerated Failure Time model fitting, exact/
//'   right-censored responses only. See fast_weibull_regression_general_cpp
//'   for the left-/interval-censored extension.
//' @param X A numeric matrix of predictors.
//' @param y A numeric vector of survival times.
//' @param dead A numeric vector of event indicators (1=event, 0=censored).
//' @param warm_start_params Optional starting values for the full
//'   \eqn{[\beta, \log\sigma]} parameter vector (length \code{ncol(X) + 1}).
//' @param smart_cold_start Logical. If TRUE, use an initial OLS-based guess.
//' @param estimate_only Logical. If TRUE, do not compute variance-covariance.
//' @param maxit Maximum number of iterations.
//' @param convergence_tol Stopping tolerance of the likelihood optimizer in standard-error units: the fit is converged when the Newton decrement \eqn{\sqrt{g^\top H^{-1} g}}{sqrt(g' H^-1 g)} is at most this value (default \code{1e-6}). The returned \code{newton_decrement} is the value reached (\code{NA} when it could not be judged) and \code{decrement_plateau} is \code{TRUE} when the fit was accepted on the rounding-plateau rule (above \code{convergence_tol} but at most \code{1e-4}).
//' @param tol Convergence tolerance.
//' @param fixed_idx Optional indices of fixed parameters.
//' @param fixed_values Optional values for fixed parameters.
//' @param optimization_alg Optimization algorithm: \code{"lbfgs"} (default) or \code{"newton_raphson"}.
//' @param warm_start_fisher_info Optional initial Fisher Information matrix.
//' @return A list. If \code{estimate_only = TRUE}: \code{b} (the coefficients
//'   \eqn{\hat\beta} on the columns of \code{X}), \code{log_sigma}, \code{converged},
//'   \code{num_iter}, \code{hit_iteration_cap}, \code{gradient_norm} and
//'   \code{min_eigenvalue_information}. Otherwise: \code{params} (the full
//'   \eqn{[\hat\beta, \log\hat\sigma]} vector), \code{neg_loglik}/\code{neg_ll} (two
//'   aliases for the negative log-likelihood), \code{loglik}, the same convergence fields,
//'   \code{score}, \code{observed_information}/\code{information} (the observed
//'   information matrix), \code{hessian} (its negative), \code{information_type}
//'   (\code{"observed"}) and \code{vcov} (the covariance matrix of \code{params}).
//' @export
//' @keywords internal
// [[Rcpp::export]]
List fast_weibull_regression_cpp(const Eigen::Map<Eigen::MatrixXd>& X,
                                 SEXP y,
                                 SEXP dead,
                                 Nullable<NumericVector> warm_start_params = R_NilValue,
                                 bool smart_cold_start = true,
                                 bool estimate_only = false,
                                 int maxit = 100,
                                 double tol = 1e-8,
                                 Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
                                 Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
                                 std::string optimization_alg = "lbfgs",
                                 Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
                                 Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue,
                                 Rcpp::Nullable<Rcpp::IntegerVector> cluster = R_NilValue,
                                 double convergence_tol = 1e-6) {
    NumericVector y_r(y);
    NumericVector dead_r(dead);
    Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    Eigen::Map<const Eigen::VectorXd> dead_vec(dead_r.begin(), dead_r.size());

    if (weights.isNotNull() || cluster.isNotNull()) {
        // Case-weighted fit and/or cluster-robust vcov (v1.1.0-TODO-320): the
        // likelihood of survival::survreg(dist = "weibull", weights =), polished
        // by Newton steps to a score norm below `tol`. With `cluster`, the
        // result also carries `robust_vcov` = V B V, B = sum over clusters of
        // the outer product of the summed weighted score rows (survreg(robust =
        // TRUE, cluster =)); `vcov` stays the model-based inverse information.
        const int n = (int)y_r.size();
        const int p = (int)X.cols();
        Eigen::VectorXd w = Eigen::VectorXd::Ones(n);
        if (weights.isNotNull()) {
            NumericVector w_r(weights);
            if ((int)w_r.size() != n) Rcpp::stop("weights must have one entry per row of X.");
            for (int i = 0; i < n; ++i) {
                if (!std::isfinite(w_r[i]) || w_r[i] < 0.0) Rcpp::stop("weights must be finite and non-negative.");
                w[i] = w_r[i];
            }
        }
        std::vector<int> cl;
        if (cluster.isNotNull()) {
            IntegerVector cl_r(cluster);
            if ((int)cl_r.size() != n) Rcpp::stop("cluster must have one entry per row of X.");
            cl.assign(cl_r.begin(), cl_r.end());
        }
        const std::optional<Eigen::MatrixXd> info0 = nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info);
        require_square_matrix(info0, p + 1, "warm_start_fisher_info");
        FixedParamSpec fixed_spec = make_fixed_param_spec(
            p + 1, nullable_to_optional<Eigen::VectorXi>(fixed_idx), nullable_to_optional<Eigen::VectorXd>(fixed_values));
        EdiCaseWeightedWeibullAFTLikelihood fun(y_vec, dead_vec, X, w);
        LikelihoodFitResult fit = fit_weibull_aft_with_column_scaling(
            fun,
            [&](const Eigen::MatrixXd& Xs) { return EdiCaseWeightedWeibullAFTLikelihood(y_vec, dead_vec, Xs, w); },
            [&](const Eigen::MatrixXd& Xfit) {
                WeibullStart legacy_start;
                legacy_start.beta = Eigen::VectorXd::Zero(p);
                legacy_start.log_sigma = 0.0;
                WeibullStart start = smart_cold_start ? weibull_aft_start_or_legacy(Xfit, y_vec, dead_vec, legacy_start, fixed_spec) : legacy_start;
                return weibull_start_to_params(start);
            },
            X, fixed_spec, nullable_to_optional<Eigen::VectorXd>(warm_start_params), maxit, tol, optimization_alg, info0,
            convergence_tol);
        edi_weibull_newton_polish(fun, fit, fixed_spec, tol);
        edi::ResultMap res = weibull_aft_fit_result(fun, fit, fixed_spec, p, estimate_only);
        if (!estimate_only && !cl.empty()) {
            const Eigen::MatrixXd* V = res.get_if<Eigen::MatrixXd>("vcov");
            Eigen::MatrixXd robust = Eigen::MatrixXd::Constant(p + 1, p + 1, std::numeric_limits<double>::quiet_NaN());
            if (V != nullptr && V->allFinite() && fit.params.allFinite()) {
                const Eigen::MatrixXd U = fun.weighted_score_rows(fit.params);
                std::map<int, Eigen::VectorXd> per_cluster;
                for (int i = 0; i < n; ++i) {
                    auto [it, inserted] = per_cluster.try_emplace(cl[i], U.row(i).transpose());
                    if (!inserted) it->second += U.row(i).transpose();
                }
                Eigen::MatrixXd B = Eigen::MatrixXd::Zero(p + 1, p + 1);
                for (const auto& kv : per_cluster) B.noalias() += kv.second * kv.second.transpose();
                robust = (*V) * B * (*V);
            }
            res.set("robust_vcov", robust);
        }
        return edi::to_rcpp_list(res);
    }

    return edi::to_rcpp_list(fast_weibull_regression_internal(
        X, y_vec, dead_vec,
        nullable_to_optional<Eigen::VectorXd>(warm_start_params),
        smart_cold_start, estimate_only, maxit, tol,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values),
        optimization_alg,
        nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info),
        convergence_tol));
}

// Fast location-scale AFT regression, R entry point of
// fast_location_scale_aft_regression_internal() above (internal, not exported):
// exact/right-censored fit with Weibull, lognormal or log-logistic errors in
// survival::survreg's parameterization, log(T) = X beta + sigma W. X includes
// the intercept column; dead is 1 = event, 0 = right-censored; dist is
// "weibull", "lognormal" or "loglogistic". Returns params ([beta, log(sigma)]),
// loglik (with the -log(t) term of each event, as survreg reports it),
// neg_loglik, converged, vcov (inverse observed information),
// observed_information, score and the optimizer diagnostics.
// [[Rcpp::export]]
List fast_location_scale_aft_regression_cpp(const Eigen::Map<Eigen::MatrixXd>& X,
                                            SEXP y,
                                            SEXP dead,
                                            std::string dist = "lognormal",
                                            int maxit = 100,
                                            double tol = 1e-8) {
    NumericVector y_r(y);
    NumericVector dead_r(dead);
    Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    Eigen::Map<const Eigen::VectorXd> dead_vec(dead_r.begin(), dead_r.size());
    return edi::to_rcpp_list(fast_location_scale_aft_regression_internal(X, y_vec, dead_vec, dist, maxit, tol));
}
#endif // EDI_CORE_ONLY

// Portable core, left-/interval-/right-censored responses (see TODO-3 in
// interval_censored_survival_response.md). Built directly on edi::ResultMap
// rather than _helper_functions.h's Rcpp-coupled
// make_uniform_likelihood_fit_result (params/neg_loglik/converged/score/
// observed_information/hessian/information/information_type/vcov -- same
// field set, information_type fixed at "observed" since fisher_information
// is never passed here, matching that helper's own default).
edi::ResultMap fast_weibull_regression_left_interval_censoring_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXd>& y_L,
    const Eigen::Ref<const Eigen::VectorXd>& y_R,
    std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
    bool smart_cold_start = true,
    bool estimate_only = false,
    int maxit = 100,
    double tol = 1e-8,
    std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
    std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
    std::string optimization_alg = "lbfgs",
    std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt,
    double convergence_tol = kEdiDefaultConvergenceTol
) {
    int p = (int)X.cols();
    require_square_matrix(warm_start_fisher_info, p + 1, "warm_start_fisher_info");
    FixedParamSpec fixed_spec = make_fixed_param_spec(p + 1, fixed_idx, fixed_values);
    WeibullAFTLikelihoodGeneral fun(y, y_L, y_R, X);

    // Same optimizer as the exact/right-censored path, same conditioning
    // problem on raw-scale covariates: same internal standardization
    // (v1.0.6-TODO-112; see make_weibull_column_scaling).
    LikelihoodFitResult fit = fit_weibull_aft_with_column_scaling(
        fun,
        [&](const Eigen::MatrixXd& Xs) { return WeibullAFTLikelihoodGeneral(y, y_L, y_R, Xs); },
        [&](const Eigen::MatrixXd& Xfit) {
            WeibullStart legacy_start;
            legacy_start.beta = Eigen::VectorXd::Zero(p);
            legacy_start.log_sigma = 0.0;
            Eigen::VectorXd y_eff, dead_eff;
            general_to_effective(y, y_L, y_R, y_eff, dead_eff);
            WeibullStart start = smart_cold_start ? weibull_aft_start_or_legacy(Xfit, y_eff, dead_eff, legacy_start, fixed_spec) : legacy_start;
            return weibull_start_to_params(start);
        },
        X, fixed_spec, warm_start_params, maxit, tol, optimization_alg, warm_start_fisher_info, convergence_tol);

    return weibull_aft_fit_result(fun, fit, fixed_spec, p, estimate_only);
}

#ifndef EDI_CORE_ONLY
//' @title Compute Weibull Regression Score (General Censoring)
//' @description Score vector for the Weibull AFT log-likelihood extended to
//'   left-, right-, and interval-censored responses. Each subject is either exact
//'   (\code{y[i]} finite, \code{y_L[i]} and \code{y_R[i]} \code{NA}) or censored
//'   (\code{y[i]} \code{NA}, \code{y_L[i]} finite, \code{y_R[i]} finite or \code{Inf}).
//' @param X A numeric matrix of predictors.
//' @param y Exact survival times, \code{NA} for censored subjects.
//' @param y_L Censored-interval lower bounds, \code{NA} for exact subjects;
//'   \code{0} for left-censored.
//' @param y_R Censored-interval upper bounds, \code{NA} for exact subjects;
//'   \code{Inf} for right-censored.
//' @param params A numeric vector of parameters [beta, log_sigma].
//' @return A numeric vector representing the score.
//' @export
//' @keywords internal
// [[Rcpp::export]]
Eigen::VectorXd get_weibull_regression_general_score_cpp(const Eigen::Map<Eigen::MatrixXd>& X,
                                                          SEXP y,
                                                          SEXP y_L,
                                                          SEXP y_R,
                                                          const Eigen::Map<Eigen::VectorXd>& params) {
    NumericVector y_r(y);
    NumericVector y_L_r(y_L);
    NumericVector y_R_r(y_R);
    Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    Eigen::Map<const Eigen::VectorXd> y_L_vec(y_L_r.begin(), y_L_r.size());
    Eigen::Map<const Eigen::VectorXd> y_R_vec(y_R_r.begin(), y_R_r.size());

    WeibullAFTLikelihoodGeneral fun(y_vec, y_L_vec, y_R_vec, X);
    Eigen::VectorXd grad(params.size());
    fun(params, grad);
    return -grad;
}

//' @title Compute Weibull Regression Hessian (General Censoring)
//' @description Hessian matrix for the Weibull AFT log-likelihood extended
//'   to left-, right-, and interval-censored responses. See
//'   \code{get_weibull_regression_general_score_cpp()} for the input
//'   convention.
//' @param X A numeric matrix of predictors.
//' @param y Exact survival times, \code{NA} for censored subjects.
//' @param y_L Censored-interval lower bounds, \code{NA} for exact subjects;
//'   \code{0} for left-censored.
//' @param y_R Censored-interval upper bounds, \code{NA} for exact subjects;
//'   \code{Inf} for right-censored.
//' @param params A numeric vector of parameters [beta, log_sigma].
//' @return A numeric matrix representing the Hessian.
//' @export
//' @keywords internal
// [[Rcpp::export]]
Eigen::MatrixXd get_weibull_regression_general_hessian_cpp(const Eigen::Map<Eigen::MatrixXd>& X,
                                                            SEXP y,
                                                            SEXP y_L,
                                                            SEXP y_R,
                                                            const Eigen::Map<Eigen::VectorXd>& params) {
    NumericVector y_r(y);
    NumericVector y_L_r(y_L);
    NumericVector y_R_r(y_R);
    Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    Eigen::Map<const Eigen::VectorXd> y_L_vec(y_L_r.begin(), y_L_r.size());
    Eigen::Map<const Eigen::VectorXd> y_R_vec(y_R_r.begin(), y_R_r.size());

    WeibullAFTLikelihoodGeneral fun(y_vec, y_L_vec, y_R_vec, X);
    return -fun.hessian(params);
}

// Per-unit Weibull AFT scores under general censoring (v1.1.0-TODO-294 plan
// TODO-20): same input convention as get_weibull_regression_general_score_cpp()
// (exact rows: y finite; censored rows: y NA, [y_L, y_R] with y_L = 0 left- and
// y_R = Inf right-censored). Returns the n x (p+1) matrix of d log L_i / d
// [beta, log_sigma]; colSums equal get_weibull_regression_general_score_cpp().
// [[Rcpp::export]]
Eigen::MatrixXd get_weibull_regression_general_score_contributions_cpp(const Eigen::Map<Eigen::MatrixXd>& X,
                                                                       SEXP y,
                                                                       SEXP y_L,
                                                                       SEXP y_R,
                                                                       const Eigen::Map<Eigen::VectorXd>& params) {
    NumericVector y_r(y);
    NumericVector y_L_r(y_L);
    NumericVector y_R_r(y_R);
    const int n = (int)X.rows();
    if (y_r.size() != n || y_L_r.size() != n || y_R_r.size() != n) Rcpp::stop("y, y_L and y_R must have one entry per row of X.");
    if (params.size() != X.cols() + 1) Rcpp::stop("params must have length ncol(X) + 1 ([beta, log_sigma]).");
    Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    Eigen::Map<const Eigen::VectorXd> y_L_vec(y_L_r.begin(), y_L_r.size());
    Eigen::Map<const Eigen::VectorXd> y_R_vec(y_R_r.begin(), y_R_r.size());

    WeibullAFTLikelihoodGeneral fun(y_vec, y_L_vec, y_R_vec, X);
    return fun.score_contributions(params);
}

//' @title Fast Weibull AFT Regression, General Censoring (C++)
//' @description Weibull Accelerated Failure Time model fitting extended to
//'   left-, right-, and interval-censored responses. Zero-regression by
//'   construction: exact/right-censored-only input uses the same likelihood
//'   contributions as the corresponding \code{survival::Surv()} response.
//' @param X A numeric matrix of predictors.
//' @param y Exact survival times, \code{NA} for censored subjects.
//' @param y_L Censored-interval lower bounds, \code{NA} for exact subjects;
//'   \code{0} for left-censored.
//' @param y_R Censored-interval upper bounds, \code{NA} for exact subjects;
//'   \code{Inf} for right-censored.
//' @param warm_start_params Optional starting values for the full
//'   \eqn{[\beta, \log\sigma]} parameter vector (length \code{ncol(X) + 1}).
//' @param smart_cold_start Logical. If TRUE, use an initial OLS-based guess.
//' @param estimate_only Logical. If TRUE, do not compute variance-covariance.
//' @param maxit Maximum number of iterations.
//' @param convergence_tol Stopping tolerance of the likelihood optimizer in standard-error units: the fit is converged when the Newton decrement \eqn{\sqrt{g^\top H^{-1} g}}{sqrt(g' H^-1 g)} is at most this value (default \code{1e-6}). The returned \code{newton_decrement} is the value reached (\code{NA} when it could not be judged) and \code{decrement_plateau} is \code{TRUE} when the fit was accepted on the rounding-plateau rule (above \code{convergence_tol} but at most \code{1e-4}).
//' @param tol Convergence tolerance.
//' @param fixed_idx Optional indices of fixed parameters.
//' @param fixed_values Optional values for fixed parameters.
//' @param optimization_alg Optimization algorithm: \code{"lbfgs"} (default) or \code{"newton_raphson"}.
//' @param warm_start_fisher_info Optional initial Fisher Information matrix.
//' @return A list. If \code{estimate_only = TRUE}: \code{b} (the coefficients
//'   \eqn{\hat\beta} on the columns of \code{X}), \code{log_sigma}, \code{converged},
//'   \code{num_iter}, \code{hit_iteration_cap}, \code{gradient_norm} and
//'   \code{min_eigenvalue_information}. Otherwise: \code{params} (the full
//'   \eqn{[\hat\beta, \log\hat\sigma]} vector), \code{neg_loglik}/\code{neg_ll} (two
//'   aliases for the negative log-likelihood), \code{loglik}, the same convergence fields,
//'   \code{score}, \code{observed_information}/\code{information} (the observed
//'   information matrix), \code{hessian} (its negative), \code{information_type}
//'   (\code{"observed"}) and \code{vcov} (the covariance matrix of \code{params}).
//' @export
//' @keywords internal
// [[Rcpp::export]]
List fast_weibull_regression_general_cpp(const Eigen::Map<Eigen::MatrixXd>& X,
                                         SEXP y,
                                         SEXP y_L,
                                         SEXP y_R,
                                         Nullable<NumericVector> warm_start_params = R_NilValue,
                                         bool smart_cold_start = true,
                                         bool estimate_only = false,
                                         int maxit = 100,
                                         double tol = 1e-8,
                                         Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
                                         Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
                                         std::string optimization_alg = "lbfgs",
                                         Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
                                         double convergence_tol = 1e-6) {
    NumericVector y_r(y);
    NumericVector y_L_r(y_L);
    NumericVector y_R_r(y_R);
    Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    Eigen::Map<const Eigen::VectorXd> y_L_vec(y_L_r.begin(), y_L_r.size());
    Eigen::Map<const Eigen::VectorXd> y_R_vec(y_R_r.begin(), y_R_r.size());

    return edi::to_rcpp_list(fast_weibull_regression_left_interval_censoring_internal(
        X, y_vec, y_L_vec, y_R_vec,
        nullable_to_optional<Eigen::VectorXd>(warm_start_params),
        smart_cold_start, estimate_only, maxit, tol,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values),
        optimization_alg,
        nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info),
        convergence_tol));
}

// [[Rcpp::export]]
NumericVector compute_weibull_rand_bootstrap_parallel_cpp(
    const NumericVector& y0,
    const IntegerVector& dead,
    const NumericMatrix& Xc,
    const IntegerMatrix& i_mat,
    const IntegerMatrix& w_mat,
    double delta,
    Rcpp::Nullable<Rcpp::NumericMatrix> noise_mat,
    int num_cores)
{
    const int n_params = 3 + Xc.ncol();
    const FixedParamSpec fspec = make_fixed_param_spec(n_params);
    return survival_rand_bootstrap(y0, dead, Xc, i_mat, w_mat, delta, noise_mat, num_cores, 1, n_params,
        [&](const Eigen::MatrixXd& X_b, const Eigen::VectorXd& y_b,
            const Eigen::VectorXd& dead_b, Eigen::VectorXd& params0) {
            params0.setZero();
            // Bootstrap replicates are always exact/right-censored by
            // construction (never interval/left-censored) -- route through
            // the fast kernel per TODO-28's routing principle, no
            // y_exact/y_L/y_R conversion needed. Raw-scale covariates are
            // standardized for the fit and the treatment coefficient mapped
            // back (v1.0.6-TODO-112; see make_weibull_column_scaling).
            WeibullColumnScaling sc = make_weibull_column_scaling(X_b, fspec);
            WeibullAFTLikelihood fun(y_b, dead_b, sc.active ? sc.Xs : X_b);
            LikelihoodFitResult fit = optimize_fixed_likelihood(
                fun, params0, fspec, 100, 1e-8, "lbfgs", "", 0, nullptr);
            if (sc.active && fit.params.size() == n_params) fit.params = sc.T * fit.params;
            if (fit.converged && fit.params.size() > 1 && std::isfinite(fit.params[1]))
                return fit.params[1];
            return NA_REAL;
        });
}

#endif // EDI_CORE_ONLY
