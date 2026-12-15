// Zero-Inflated Negative Binomial (ZINB) regression.
//
// Model:
//   P(Y=0)   = pi + (1-pi) * (theta/(theta+mu))^theta
//   P(Y=y>0) = (1-pi) * NegBin(y; mu, theta)
//
// Parameter vector: [beta_cond(p_cond), beta_zi(p_zi), log_theta]
//   mu  = exp(eta_cond),  pi = sigmoid(eta_zi),  theta = exp(log_theta)
//
// Analytic gradient; numerical Hessian (numerical_hessian).

#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#include <Rmath.h>
#endif
#include <cmath>
#include <cstdlib>
#include <unordered_map>
#include <stdexcept>
#include "_negbin_boundary_convergence.h"

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

namespace {

class ZeroInflatedNegBin {
    const Eigen::Ref<const Eigen::VectorXd> m_y;
    const Eigen::Ref<const Eigen::MatrixXd> m_Xc;
    const Eigen::Ref<const Eigen::MatrixXd> m_Xz;
    const int m_n, m_pc, m_pz;
    // v1.1.0-TODO-321: optional case weights (nullptr = unit weights). Each row's
    // log-likelihood and score is multiplied by its weight (glmmTMB's `weights =`
    // convention); the Hessians here are numerical, so they follow. Zero-weight
    // rows are skipped.
    const Eigen::VectorXd* m_wt;

    // Precomputed at construction from fixed data y.
    // m_y_slot[i]: index into m_distinct_y for obs i (or -1 if y_i == 0).
    // m_distinct_y: sorted unique positive y values (as double).
    // m_lgamma_y1: lgamma(y+1) for each entry of m_distinct_y — constant across calls.
    std::vector<int>    m_y_slot;
    std::vector<double> m_distinct_y;
    std::vector<double> m_lgamma_y1;
    std::vector<double> m_lgamma_yptheta;   // preallocated; filled per operator() call
    std::vector<double> m_digamma_yptheta;  // preallocated; filled per operator() call

    // Preallocated scratch vectors — avoid heap allocation on every operator() call.
    // operator() is non-const, so mutating members across calls is safe (matches ZeroAugmentedPoisson).
    Eigen::VectorXd m_eta_c, m_eta_z, m_w_c, m_w_z;

    // TODO-67 prototype: batched transcendental precompute buffers (vectorized when the package
    // is built with Eigen SIMD, i.e. without EIGEN_DONT_VECTORIZE; see Makevars).
    Eigen::ArrayXd m_mu, m_logden, m_p, m_lse, m_phi, m_ld0;

public:
    ZeroInflatedNegBin(const Eigen::Ref<const Eigen::VectorXd>& y,
                       const Eigen::Ref<const Eigen::MatrixXd>& Xc,
                       const Eigen::Ref<const Eigen::MatrixXd>& Xz,
                       const Eigen::VectorXd* weights = nullptr)
        : m_y(y), m_Xc(Xc), m_Xz(Xz),
          m_n(y.size()), m_pc(Xc.cols()), m_pz(Xz.cols()),
          m_wt((weights != nullptr && weights->size() == y.size()) ? weights : nullptr),
          m_y_slot(y.size(), -1),
          m_eta_c(m_n), m_eta_z(m_n), m_w_c(m_n), m_w_z(m_n),
          m_mu(m_n), m_logden(m_n), m_p(m_n), m_lse(m_n), m_phi(m_n), m_ld0(m_n)
    {
        std::unordered_map<int, int> seen;
        for (int i = 0; i < m_n; ++i) {
            if (m_y[i] <= 0.0) continue;
            const int yi_int = static_cast<int>(m_y[i]);
            auto it = seen.find(yi_int);
            if (it == seen.end()) {
                const int slot = static_cast<int>(m_distinct_y.size());
                seen[yi_int] = slot;
                m_distinct_y.push_back(static_cast<double>(yi_int));
                m_lgamma_y1.push_back(std::lgamma(static_cast<double>(yi_int) + 1.0));
                m_y_slot[i] = slot;
            } else {
                m_y_slot[i] = it->second;
            }
        }
        const int nd = static_cast<int>(m_distinct_y.size());
        m_lgamma_yptheta.resize(nd);
        m_digamma_yptheta.resize(nd);
    }

    double operator()(const Eigen::VectorXd& par, Eigen::VectorXd& grad) {
        const double log_theta = par[m_pc + m_pz];
        const double theta     = std::exp(std::min(log_theta, 700.0));

        m_eta_c.noalias() = m_Xc * par.head(m_pc);
        m_eta_z.noalias() = m_Xz * par.segment(m_pc, m_pz);

        // TODO-67: batch all per-observation transcendentals into vectorized Eigen array
        // passes (SIMD packet exp/log when built with Eigen SIMD enabled). The branchy
        // accumulation loop below then uses these precomputed values with no transcendental calls.
        m_mu     = m_eta_c.array().exp();                          // mu = exp(eta_c)
        m_logden = (theta + m_mu).log();                          // log(theta + mu)
        m_p      = 1.0 / (1.0 + (-m_eta_z.array()).exp());        // sigmoid(eta_z)
        m_lse    = m_eta_z.array().max(0.0)
                 + (1.0 + (-(m_eta_z.array().abs())).exp()).log();// softplus(eta_z) = log(1+exp(eta_z))
        m_phi    = (theta * (log_theta - m_logden)).exp();        // (theta/(theta+mu))^theta
        m_ld0    = (m_p + (1.0 - m_p) * m_phi).log();             // log(p + (1-p)*phi), y==0 branch

        // Hoist theta-only special functions out of the observation loop.
        const double digamma_theta = fast_digamma(theta);
        const double lgamma_theta  = std::lgamma(theta);

        // Fill preallocated per-distinct-y tables.
        const int nd = static_cast<int>(m_distinct_y.size());
        for (int k = 0; k < nd; ++k) {
            const double ypt = m_distinct_y[k] + theta;
            m_lgamma_yptheta[k]  = std::lgamma(ypt);
            m_digamma_yptheta[k] = fast_digamma(ypt);
        }

        double nll = 0.0;
        double d_log_theta = 0.0;
        m_w_c.setZero();
        m_w_z.setZero();

        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (wi == 0.0) continue;
            const double nll_before = nll, dlt_before = d_log_theta;
            const double yi        = m_y[i];
            const double ec        = m_eta_c[i];
            const double mu        = m_mu[i];
            const double p         = m_p[i];
            const double denom     = theta + mu;
            const double log_denom = m_logden[i];

            if (yi <= 0.0) {
                const double phi = m_phi[i];
                nll -= m_ld0[i];                                 // log(p + (1-p)*phi)

                const double den     = p + (1.0 - p) * phi;
                const double inv_den = 1.0 / den;
                m_w_z[i] = -(p * (1.0 - p) * (1.0 - phi)) * inv_den;

                const double d_phi_d_ec = -mu * theta * phi / denom;
                m_w_c[i] = -((1.0 - p) * d_phi_d_ec) * inv_den;

                const double d_phi_d_theta = phi * (log_theta - log_denom + 1.0 - theta / denom);
                d_log_theta -= (1.0 - p) * d_phi_d_theta * theta * inv_den;
            } else {
                const int slot = m_y_slot[i];
                nll -= -m_lse[i]  // log(1-p)
                     + m_lgamma_yptheta[slot] - lgamma_theta - m_lgamma_y1[slot]
                     + theta * (log_theta - log_denom) + yi * (ec - log_denom);

                m_w_z[i] = p;
                m_w_c[i] = -(yi - mu * (yi + theta) / denom);

                d_log_theta -= (m_digamma_yptheta[slot] - digamma_theta + log_theta - log_denom + 1.0 - (yi + theta) / denom) * theta;
            }
            if (wi != 1.0) {
                nll = nll_before + wi * (nll - nll_before);
                d_log_theta = dlt_before + wi * (d_log_theta - dlt_before);
                m_w_c[i] *= wi;
                m_w_z[i] *= wi;
            }
        }

        grad.head(m_pc).noalias()          = m_Xc.transpose() * m_w_c;
        grad.segment(m_pc, m_pz).noalias() = m_Xz.transpose() * m_w_z;
        grad[m_pc + m_pz]                  = d_log_theta;
        return nll;
    }

    Eigen::MatrixXd hessian(const Eigen::VectorXd& par) {
        return numerical_hessian(*this, par);
    }

    const Eigen::VectorXd* weights() const { return m_wt; }

    // Evaluate the exact theta -> infinity (Poisson) limit without ever
    // forming the enormous theta values that make the NegBin expression
    // suffer lgamma/cancellation overflow.  The final coordinate in par is
    // intentionally ignored; callers use it only to verify that the failed
    // optimizer was travelling toward this boundary.
    bool poisson_limit_value_gradient(const Eigen::VectorXd& par,
                                      Eigen::VectorXd& grad,
                                      double& nll) const {
        if (par.size() != m_pc + m_pz + 1 || !par.allFinite()) return false;
        Eigen::VectorXd eta_c = m_Xc * par.head(m_pc);
        Eigen::VectorXd eta_z = m_Xz * par.segment(m_pc, m_pz);
        Eigen::VectorXd w_c = Eigen::VectorXd::Zero(m_n);
        Eigen::VectorXd w_z = Eigen::VectorXd::Zero(m_n);
        nll = 0.0;

        auto softplus = [](double x) {
            return x > 0.0 ? x + std::log1p(std::exp(-x)) : std::log1p(std::exp(x));
        };
        auto log_add_exp = [](double a, double b) {
            const double hi = std::max(a, b);
            const double lo = std::min(a, b);
            return hi + std::log1p(std::exp(lo - hi));
        };

        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (wi == 0.0) continue;
            const double nll_before = nll;
            const double ec = eta_c[i];
            const double ez = eta_z[i];
            if (!std::isfinite(ec) || !std::isfinite(ez)) return false;
            const double mu = std::exp(ec);
            if (!std::isfinite(mu)) return false;
            const double log_pi = -softplus(-ez);
            const double log_q = -softplus(ez);
            const double pi = std::exp(log_pi);
            const double q = std::exp(log_q);

            if (m_y[i] <= 0.0) {
                const double exp_neg_mu = std::exp(-mu);
                const double log_p0 = log_add_exp(log_pi, log_q - mu);
                const double p0 = std::exp(log_p0);
                if (!std::isfinite(log_p0) || !(p0 > 0.0)) return false;
                nll -= log_p0;
                // d[-log{pi + (1-pi) exp(-mu)}]/d eta_c and d eta_z.
                w_c[i] = q * mu * exp_neg_mu / p0;
                w_z[i] = -pi * q * (1.0 - exp_neg_mu) / p0;
            } else {
                const double yi = m_y[i];
                nll += -log_q - yi * ec + mu + std::lgamma(yi + 1.0);
                // Poisson count score and zero-inflation score.
                w_c[i] = mu - yi;
                w_z[i] = pi;
            }
            if (wi != 1.0) {
                nll = nll_before + wi * (nll - nll_before);
                w_c[i] *= wi;
                w_z[i] *= wi;
            }
            if (!std::isfinite(nll) || !std::isfinite(w_c[i]) || !std::isfinite(w_z[i])) return false;
        }
        grad.resize(m_pc + m_pz + 1);
        grad.head(m_pc).noalias() = m_Xc.transpose() * w_c;
        grad.segment(m_pc, m_pz).noalias() = m_Xz.transpose() * w_z;
        grad[m_pc + m_pz] = 0.0;
        return grad.head(m_pc + m_pz).allFinite() && std::isfinite(nll);
    }
};

// Reduced ZIP likelihood used only when the ZINB boundary diagnostics reject
// the finite-theta evaluation.  Parameters contain [beta_cond, beta_zi]; the
// stable Poisson-limit evaluator supplies the exact objective and gradient.
class ZipLimitLikelihood {
    ZeroInflatedNegBin& m_zinb;
    const int m_p;
    Eigen::VectorXd full_params(const Eigen::VectorXd& p) const {
        Eigen::VectorXd full(p.size() + 1);
        full.head(m_p) = p;
        full[m_p] = kNegBinPoissonBoundaryLogTheta;
        return full;
    }
public:
    ZipLimitLikelihood(ZeroInflatedNegBin& zinb, int p) : m_zinb(zinb), m_p(p) {}
    double operator()(const Eigen::VectorXd& p, Eigen::VectorXd& grad) {
        Eigen::VectorXd full_grad;
        double value = std::numeric_limits<double>::quiet_NaN();
        if (!m_zinb.poisson_limit_value_gradient(full_params(p), full_grad, value)) {
            grad = Eigen::VectorXd::Constant(p.size(), std::numeric_limits<double>::quiet_NaN());
            return std::numeric_limits<double>::quiet_NaN();
        }
        grad = full_grad.head(m_p);
        return value;
    }
    Eigen::MatrixXd hessian(const Eigen::VectorXd& p) {
        const int k = p.size();
        Eigen::MatrixXd H = Eigen::MatrixXd::Zero(k, k);
        const double step = 1e-5;
        for (int j = 0; j < k; ++j) {
            Eigen::VectorXd lo = p, hi = p, glo, ghi;
            lo[j] -= step; hi[j] += step;
            double vlo = (*this)(lo, glo), vhi = (*this)(hi, ghi);
            if (!std::isfinite(vlo) || !std::isfinite(vhi) || !glo.allFinite() || !ghi.allFinite())
                return Eigen::MatrixXd::Constant(k, k, std::numeric_limits<double>::quiet_NaN());
            H.col(j) = (ghi - glo) / (2.0 * step);
        }
        return 0.5 * (H + H.transpose());
    }
};

// Reduced (zero-inflation-collapsed) plain-NegBin likelihood used only when
// the ZINB zero-inflation submodel's boundary diagnostics accept that pi has
// collapsed to ~0 for every observation. Parameters are [beta_cond,
// log_theta]; the zero-inflation submodel contributes nothing once pi == 0
// identically, so this needs none of ZeroInflatedNegBin's zero/positive
// case-split machinery -- it is the ordinary single-part NegBin log-density,
// which (unlike the theta -> infinity Poisson limit) has no numerical
// landmine at this boundary and can simply be refit directly.
class NegBinNoZiLikelihood {
    const Eigen::Ref<const Eigen::VectorXd> m_y;
    const Eigen::Ref<const Eigen::MatrixXd> m_Xc;
    const int m_n, m_pc;
    const Eigen::VectorXd* m_wt;  // v1.1.0-TODO-321: optional case weights (nullptr = unit)
public:
    NegBinNoZiLikelihood(const Eigen::Ref<const Eigen::VectorXd>& y,
                          const Eigen::Ref<const Eigen::MatrixXd>& Xc,
                          const Eigen::VectorXd* weights = nullptr)
        : m_y(y), m_Xc(Xc), m_n(static_cast<int>(y.size())), m_pc(static_cast<int>(Xc.cols())),
          m_wt((weights != nullptr && weights->size() == y.size()) ? weights : nullptr) {}

    double operator()(const Eigen::VectorXd& par, Eigen::VectorXd& grad) {
        if (par.size() != m_pc + 1) {
            grad = Eigen::VectorXd::Constant(par.size(), std::numeric_limits<double>::quiet_NaN());
            return std::numeric_limits<double>::quiet_NaN();
        }
        const double log_theta = par[m_pc];
        const double theta = std::exp(log_theta);
        Eigen::VectorXd eta = m_Xc * par.head(m_pc);
        const double digamma_theta = fast_digamma(theta);
        const double lgamma_theta  = std::lgamma(theta);

        double nll = 0.0;
        double d_log_theta = 0.0;
        Eigen::VectorXd w_c(m_n);
        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (wi == 0.0) { w_c[i] = 0.0; continue; }
            const double yi        = m_y[i];
            const double mu        = std::exp(eta[i]);
            const double denom     = theta + mu;
            const double log_denom = std::log(denom);
            nll -= wi * (std::lgamma(yi + theta) - lgamma_theta - std::lgamma(yi + 1.0)
                 + theta * (log_theta - log_denom) + yi * (eta[i] - log_denom));
            w_c[i] = -wi * (yi - mu * (yi + theta) / denom);
            d_log_theta -= wi * (fast_digamma(yi + theta) - digamma_theta + log_theta - log_denom + 1.0 - (yi + theta) / denom) * theta;
        }
        grad.resize(m_pc + 1);
        grad.head(m_pc).noalias() = m_Xc.transpose() * w_c;
        grad[m_pc] = d_log_theta;
        return nll;
    }

    Eigen::MatrixXd hessian(const Eigen::VectorXd& par) {
        return numerical_hessian(*this, par);
    }
};

// Zero-inflation logit intercept magnitude beyond this bound corresponds to
// pi < ~4.5e-5 for every observation -- treated as "no observation-level
// zero-inflation left to estimate" for the purposes of accepting an
// optimizer run that has settled at an arbitrary large-magnitude point
// rather than a genuinely identified finite MLE. Calibrated empirically:
// with no true zero-inflation, the primary optimizer's own gradient-norm
// stopping rule reports "converged" at intercepts as shallow as -15 (the
// vanishing sigmoid derivative satisfies the tolerance long before the true
// unconstrained optimum at -infinity), so the threshold has to sit below
// the smallest such spuriously-converged value observed in practice, not
// just below an exact-zero-gradient point. Only the pi -> 0 direction is
// handled below (see fit_zinb_zi_boundary_fallback): pi -> 1 for every
// observation is a much rarer degeneracy (every observation would have to
// be an "excess zero") not observed in practice and intentionally left to
// the ordinary finite-parameter fit path.
constexpr double kZinbZiBoundaryLogitEta = 10.0;

#ifndef EDI_CORE_ONLY
// Opt-in runtime diagnostic tracing for the CI-only ZINB non-convergence
// investigated 2026-09-23 (run 35855652901 shard 27, InferenceCountZeroInflatedNegBin
// under no true zero-inflation): the primary optimizer's own final iterate and
// which (if any) boundary fallback below accepts/rejects it are otherwise
// invisible outside a local debugger, and this failure has never reproduced
// locally. No-op unless EDI_ZINB_DEBUG=1 is set in the environment at
// runtime -- no special compile flag or rebuild needed, same opt-in pattern
// as zzz.R's EDI_ONLOAD_TRACE.
inline bool zinb_debug_enabled() {
    static const bool enabled = (std::getenv("EDI_ZINB_DEBUG") != nullptr);
    return enabled;
}
#endif

// Drops the entire zero-inflation coefficient block (p_zi contiguous
// indices) from the free-parameter set used to build the information
// matrix, mirroring negbin_information_spec()'s single-index version for
// the dispersion boundary. Needed here because the zi submodel is not
// identified once pi has collapsed to 0 -- the same non-identifiability
// argument the theta-boundary path applies to just the dispersion index.
FixedParamSpec zinb_zi_information_spec(const FixedParamSpec& optimization_spec,
                                        int p_cond, int p_zi,
                                        bool zero_inflation_at_boundary) {
    if (!zero_inflation_at_boundary) return optimization_spec;
    FixedParamSpec information_spec = optimization_spec;
    std::vector<int> kept;
    kept.reserve(optimization_spec.free_idx.size());
    for (int i = 0; i < optimization_spec.free_idx.size(); ++i) {
        const int idx = optimization_spec.free_idx[i];
        if (idx < p_cond || idx >= p_cond + p_zi) kept.push_back(idx);
    }
    information_spec.free_idx.resize(kept.size());
    for (size_t i = 0; i < kept.size(); ++i) information_spec.free_idx[i] = kept[i];
    information_spec.has_fixed = true;
    return information_spec;
}

// Zero-inflation-boundary analog of accept_zinb_poisson_boundary_convergence
// (and fit_zip_reduced_fallback). Unlike the theta boundary -- where a
// runaway optimizer reliably reports hit_iteration_cap/!converged -- a
// runaway zero-inflation intercept usually does NOT: sigmoid'(x) -> 0 as
// x -> -infinity, so the analytic score in that block vanishes exponentially
// and the optimizer's own gradient-norm stopping rule is satisfied at an
// arbitrary large-but-finite intercept long before anything resembling
// convergence in a strict likelihood sense. This is deliberately checked
// regardless of fit.converged: the boundary predicate below (a uniformly
// very negative zi linear predictor plus a near-zero non-zi score) is what
// identifies the degenerate case, not the solver's own verdict. Refits the
// stable reduced (zi-off) NegBin likelihood directly -- no generic "accept
// the point as-is" path is needed because, unlike the theta limit, this
// reduced likelihood has no numerical landmine to work around.
bool fit_zinb_zi_boundary_fallback(
    const Eigen::Ref<const Eigen::MatrixXd>& Xc,
    const Eigen::Ref<const Eigen::MatrixXd>& Xz,
    const Eigen::Ref<const Eigen::VectorXd>& y_vec,
    ZeroInflatedNegBin& obj,
    const FixedParamSpec& zinb_spec,
    int maxit, double tol,
    const std::string& optimization_alg,
    LikelihoodFitResult& fit) {

    const int p_cond = static_cast<int>(Xc.cols());
    const int p_zi   = static_cast<int>(Xz.cols());
#ifndef EDI_CORE_ONLY
    if (zinb_debug_enabled()) {
        Rcpp::Rcout << "DEBUG entry: params_size=" << fit.params.size() << " expected=" << (p_cond+p_zi+1)
                    << " finite=" << fit.params.allFinite()
                    << " converged=" << fit.converged << " hit_cap=" << fit.hit_iteration_cap
                    << " gnorm=" << fit.gradient_norm
                    << " params=" << fit.params.transpose() << std::endl;
    }
#endif
    if (fit.params.size() != p_cond + p_zi + 1 || !fit.params.allFinite()) return false;

    const Eigen::VectorXd eta_z = Xz * fit.params.segment(p_cond, p_zi);
#ifndef EDI_CORE_ONLY
    if (zinb_debug_enabled()) {
        Rcpp::Rcout << "DEBUG eta_z: size=" << eta_z.size() << " finite=" << eta_z.allFinite()
                    << " max=" << (eta_z.size() ? eta_z.maxCoeff() : std::numeric_limits<double>::quiet_NaN())
                    << " threshold=" << (-kZinbZiBoundaryLogitEta) << std::endl;
    }
#endif
    if (eta_z.size() == 0 || !eta_z.allFinite() || eta_z.maxCoeff() > -kZinbZiBoundaryLogitEta) return false;

    Eigen::VectorXd raw_gradient(fit.params.size());
    const double raw_value = obj(fit.params, raw_gradient);
#ifndef EDI_CORE_ONLY
    if (zinb_debug_enabled()) {
        Rcpp::Rcout << "DEBUG raw: value=" << raw_value << " grad_finite=" << raw_gradient.allFinite()
                    << " grad=" << raw_gradient.transpose() << std::endl;
    }
#endif
    if (!std::isfinite(raw_value) || !raw_gradient.allFinite()) return false;
    double non_zi_gradient_sq = 0.0;
    for (int i = 0; i < zinb_spec.free_idx.size(); ++i) {
        const int index = zinb_spec.free_idx[i];
        if (index < p_cond || index >= p_cond + p_zi) non_zi_gradient_sq += raw_gradient[index] * raw_gradient[index];
    }
    // Empirically (see fast_zinb.cpp git history / #18 investigation), a
    // ZINB fit that has "converged" per the primary optimizer's own
    // stopping rule near this boundary routinely still shows a non-zi
    // gradient magnitude comparable to fit.gradient_norm itself, not
    // anywhere near an absolute tolerance like tol -- the vanishing
    // zero-inflation score lets the overall gradient norm satisfy the
    // stopping criterion well before the beta_cond/log_theta block has
    // tightly converged. Comparing against a multiple of the primary fit's
    // own reported gradient norm (rather than a fixed absolute constant)
    // is what actually distinguishes "this looks like the same boundary
    // fit LBFGS already accepted" from "this is an unrelated, still
    // materially non-stationary point" that merely wandered through a very
    // negative eta_z.
    const double reference_gradient_norm = std::isfinite(fit.gradient_norm) ? fit.gradient_norm : 0.0;
    const double coefficient_tol = std::max({10.0 * tol, 1e-6, 5.0 * reference_gradient_norm});
#ifndef EDI_CORE_ONLY
    if (zinb_debug_enabled()) {
        Rcpp::Rcout << "DEBUG grad_check: non_zi_grad=" << std::sqrt(non_zi_gradient_sq)
                    << " tol=" << coefficient_tol << " fit.gradient_norm=" << fit.gradient_norm << std::endl;
    }
#endif
    if (std::sqrt(non_zi_gradient_sq) > coefficient_tol) return false;

    // A fixed (held-out) zi coefficient cannot be represented in the reduced
    // no-zi parameterization -- bail rather than silently drop the caller's
    // constraint.
    for (int i = 0; i < zinb_spec.fixed_idx.size(); ++i) {
        const int idx = zinb_spec.fixed_idx[i];
        if (idx >= p_cond && idx < p_cond + p_zi) return false;
    }

    const int reduced_n = p_cond + 1;
    Eigen::VectorXd start(reduced_n);
    start.head(p_cond) = fit.params.head(p_cond);
    start[p_cond] = fit.params[p_cond + p_zi];

    FixedParamSpec reduced_spec;
    if (zinb_spec.has_fixed) {
        std::vector<int> fi, fv_idx;
        std::vector<double> fv;
        for (int i = 0; i < zinb_spec.fixed_idx.size(); ++i) {
            const int idx = zinb_spec.fixed_idx[i];
            const int mapped = (idx == p_cond + p_zi) ? p_cond : idx; // log_theta shifts down by p_zi
            fi.push_back(mapped + 1); // make_fixed_param_spec() takes one-based indices
            fv.push_back(zinb_spec.fixed_values[i]);
        }
        Eigen::VectorXi fi_e(fi.size());
        Eigen::VectorXd fv_e(fv.size());
        for (size_t i = 0; i < fi.size(); ++i) { fi_e[i] = fi[i]; fv_e[i] = fv[i]; }
        reduced_spec = make_fixed_param_spec(reduced_n, fi_e, fv_e);
    } else {
        reduced_spec.free_idx.resize(reduced_n);
        for (int i = 0; i < reduced_n; ++i) reduced_spec.free_idx[i] = i;
    }

    NegBinNoZiLikelihood reduced(y_vec, Xc, obj.weights());
    LikelihoodFitResult reduced_fit = optimize_fixed_likelihood(
        reduced, start, reduced_spec, maxit, tol, optimization_alg, "lbfgs", 0, nullptr);
#ifndef EDI_CORE_ONLY
    if (zinb_debug_enabled()) {
        Rcpp::Rcout << "DEBUG zi-boundary: eta_z_max=" << eta_z.maxCoeff()
                    << " non_zi_grad=" << std::sqrt(non_zi_gradient_sq)
                    << " reduced_converged=" << reduced_fit.converged
                    << " reduced_hit_cap=" << reduced_fit.hit_iteration_cap
                    << " reduced_gnorm=" << reduced_fit.gradient_norm
                    << " reduced_params_size=" << reduced_fit.params.size()
                    << " reduced_finite=" << reduced_fit.params.allFinite() << std::endl;
    }
#endif
    if (!reduced_fit.converged || reduced_fit.params.size() != reduced_n || !reduced_fit.params.allFinite())
        return false;

    Eigen::VectorXd full(p_cond + p_zi + 1);
    full.head(p_cond) = reduced_fit.params.head(p_cond);
    full.segment(p_cond, p_zi).setZero();
    // Anchor the zero-inflation intercept (column 0 of Xz is always the
    // intercept -- guaranteed by build_component_matrix() on the R side)
    // at the boundary constant so the returned params vector remains a
    // valid, evaluable point in the full ZINB parameterization, mirroring
    // fit_zip_reduced_fallback anchoring log_theta at
    // kNegBinPoissonBoundaryLogTheta.
    full[p_cond] = -kZinbZiBoundaryLogitEta;
    full[p_cond + p_zi] = reduced_fit.params[p_cond];

    fit = reduced_fit;
    fit.params = full;
    fit.zero_inflation_at_boundary = true;
    fit.reduced_model = "NegBinNoZI";
    fit.value = reduced_fit.value;
    return true;
}

// 2026-09-24: generic near-stationary-point acceptance, added after tracing
// (EDI_ZINB_DEBUG) pinned down a specific, deterministic CI-only failure
// (runs 35921934011/35954909878, InferenceCountZeroInflatedNegBin, no true
// zero-inflation, always the exact same params to 6 decimal places): a
// treatment-covariate-conditional separation in the zi submodel (beta_zi's
// intercept and w coefficient nearly cancel for the w=1 subgroup, ~-2.5,
// while driving w=0's implied eta_z to ~-30.5) makes the Newton step's
// Hessian numerically singular right at that boundary -- the log-
// likelihood's curvature vanishes there for the same reason its score does
// (sigmoid'(x) -> 0 as x -> -infinity, see kZinbZiBoundaryLogitEta's comment
// above). Newton breaks early with gradient_norm ~1e-6 (not exactly
// converged by the strict `tol`, but unambiguously near-stationary); the
// LBFGS restart from that same flat point cannot improve on it either
// (optimize_likelihood_newton_then_lbfgs falls back to Newton's own struct).
// None of the three shape-specific fallbacks above catch this because they
// all pattern-match a UNIFORM boundary shape (every observation's eta_z, or
// the dispersion parameter, walking the same direction) -- this one is
// split by a covariate level instead, so eta_z.maxCoeff() (driven by the
// well-identified w=1 subgroup) never crosses fit_zinb_zi_boundary_fallback's
// own threshold. Rather than enumerate more parameter-shape patterns, accept
// the primary optimizer's own (unmodified) point directly whenever its
// overall gradient is already this small -- the same "close enough" order
// of magnitude (1e-6) already established by fit_zinb_zi_boundary_fallback's
// own coefficient_tol above, just applied to the whole gradient instead of a
// reduced-model comparison.
bool accept_zinb_near_stationary_gradient(double tol, LikelihoodFitResult& fit) {
	if (fit.converged) return false;
	const double gradient_floor = std::max(100.0 * tol, 1e-5);
	if (!fit.params.allFinite() || !std::isfinite(fit.value) ||
			!std::isfinite(fit.gradient_norm) || fit.gradient_norm >= gradient_floor) {
		return false;
	}
	fit.converged = true;
	fit.hit_iteration_cap = false;
	return true;
}

bool fit_zip_reduced_fallback(ZeroInflatedNegBin& zinb, const FixedParamSpec& zinb_spec,
                              int dispersion_index, int maxit, double tol,
                              const std::string& optimization_alg, LikelihoodFitResult& fit) {
    if (fit.params.size() <= dispersion_index || !fit.params.allFinite()) return false;
    if (!negbin_parameter_is_free(zinb_spec, dispersion_index)) return false;
    // A reduced ZIP model is appropriate only for the Poisson-limit failure:
    // do not replace an ordinary finite-dispersion ZINB fit merely because a
    // different diagnostic happened to reject it.
    if (fit.params[dispersion_index] < kNegBinPoissonBoundaryLogTheta &&
        std::isfinite(fit.value)) return false;
    const int k = dispersion_index;
    Eigen::VectorXd start = fit.params.head(k);
    FixedParamSpec zip_spec;
    zip_spec.free_idx.resize(k);
    for (int i = 0; i < k; ++i) zip_spec.free_idx[i] = i;
    if (zinb_spec.has_fixed) {
        std::vector<int> fi;
        std::vector<double> fv;
        for (int i = 0; i < zinb_spec.fixed_idx.size(); ++i) {
            if (zinb_spec.fixed_idx[i] == dispersion_index) continue;
            fi.push_back(zinb_spec.fixed_idx[i]);
            fv.push_back(zinb_spec.fixed_values[i]);
        }
        Eigen::VectorXi fi_e(fi.size());
        Eigen::VectorXd fv_e(fv.size());
        for (int i = 0; i < static_cast<int>(fi.size()); ++i) {
            // zinb_spec.fixed_idx is already zero-based, but make_fixed_param_spec()
            // takes one-based indices (it subtracts 1). Convert back, otherwise the
            // reduced ZIP fit pins the parameter *before* the requested one (e.g.
            // the intercept instead of the treatment coefficient).
            fi_e[i] = fi[i] + 1;
            fv_e[i] = fv[i];
        }
        zip_spec = make_fixed_param_spec(k, fi_e, fv_e);
    }
    ZipLimitLikelihood zip(zinb, k);
    LikelihoodFitResult reduced = optimize_fixed_likelihood(
        zip, start, zip_spec, maxit, tol, optimization_alg, "lbfgs", 0, nullptr);
    if (!reduced.converged || reduced.params.size() != k || !reduced.params.allFinite()) return false;
    Eigen::VectorXd full(k + 1);
    full.head(k) = reduced.params;
    full[k] = kNegBinPoissonBoundaryLogTheta;
    fit = reduced;
    fit.params = full;
    fit.dispersion_at_poisson_boundary = true;
    fit.reduced_model = "ZIP";
    fit.value = reduced.value;
    return true;
}

// ZINB-specific extension of the generic boundary acceptance rule.  The
// generic helper needs the finite NegBin objective at the final iterate; at
// very large theta that objective can be NaN even when the exact Poisson limit
// and all treatment/zero-inflation scores are finite.  Keep this fallback
// local to ZINB so no other likelihood is allowed to reinterpret a nonfinite
// objective as convergence.
bool accept_zinb_poisson_boundary_convergence(
    ZeroInflatedNegBin& fun,
    const FixedParamSpec& fixed_spec,
    int dispersion_index,
    double tol,
    LikelihoodFitResult& fit) {
    if (fit.converged || fit.params.size() <= dispersion_index ||
        !fit.params.allFinite() || !std::isfinite(fit.params[dispersion_index]) ||
        fit.params[dispersion_index] < kNegBinPoissonBoundaryLogTheta ||
        !negbin_parameter_is_free(fixed_spec, dispersion_index)) return false;

    Eigen::VectorXd limit_gradient;
    double limit_value = std::numeric_limits<double>::quiet_NaN();
    if (!fun.poisson_limit_value_gradient(fit.params, limit_gradient, limit_value)) return false;

    const double coefficient_tol = std::max(10.0 * tol, 1e-6);
    double non_dispersion_gradient_sq = 0.0;
    for (int i = 0; i < fixed_spec.free_idx.size(); ++i) {
        const int index = fixed_spec.free_idx[i];
        if (index != dispersion_index) non_dispersion_gradient_sq += limit_gradient[index] * limit_gradient[index];
    }
    if (std::sqrt(non_dispersion_gradient_sq) > coefficient_tol) return false;

    // Require the original analytic dispersion score to point toward larger
    // theta.  Its objective value may be NaN, but the score remains useful in
    // the observed failure mode and is checked for finiteness independently.
    Eigen::VectorXd raw_gradient(fit.params.size());
    (void)fun(fit.params, raw_gradient);
    if (!raw_gradient.allFinite() || !(raw_gradient[dispersion_index] < 0.0)) return false;

    // Compare with a finite, conservative anchor at theta = 1e4.  This keeps
    // the fallback from accepting an unrelated failed fit merely because its
    // final dispersion coordinate is large.
    Eigen::VectorXd anchor = fit.params;
    anchor[dispersion_index] = kNegBinPoissonBoundaryLogTheta;
    Eigen::VectorXd anchor_gradient(anchor.size());
    const double anchor_value = fun(anchor, anchor_gradient);
    if (!std::isfinite(anchor_value) || !anchor_gradient.allFinite() ||
        !(anchor_gradient[dispersion_index] <= 0.0)) return false;
    const double slack = 64.0 * std::numeric_limits<double>::epsilon() *
        std::max(1.0, std::fabs(anchor_value));
    if (limit_value > anchor_value + slack) return false;

    fit.value = limit_value;
    fit.gradient_norm = std::sqrt(non_dispersion_gradient_sq);
    fit.converged = true;
    fit.hit_iteration_cap = false;
    fit.dispersion_at_poisson_boundary = true;
    return true;
}

} // namespace

namespace {

struct ZinbScaling {
    Eigen::MatrixXd count_design, zi_design;
    Eigen::MatrixXd to_original, to_fit;

    bool active() const { return to_original.size() != 0; }
};

// Fit in a better conditioned basis, keeping each fixed coordinate unchanged.
// A free intercept can absorb a column's center. A fixed slope can be
// centered but keeps unit scale, so its prescribed value stays valid.
Eigen::MatrixXd scale_zinb_block(const Eigen::Ref<const Eigen::MatrixXd>& X,
                               int offset, int n_par, const FixedParamSpec& fixed,
                               ZinbScaling& scaling) {
    if (X.rows() < 2 || X.cols() == 0 || !X.allFinite()) return {};
    const int p = X.cols();
    std::vector<bool> is_fixed(p, false);
    for (int i = 0; i < fixed.fixed_idx.size(); ++i) {
        const int index = fixed.fixed_idx[i];
        if (index >= offset && index < offset + p) is_fixed[index - offset] = true;
    }
    int intercept = -1;
    Eigen::VectorXd centers = Eigen::VectorXd::Zero(p);
    Eigen::VectorXd scales = Eigen::VectorXd::Ones(p);
    bool needs_scaling = false;
    for (int j = 0; j < p; ++j) {
        const double first = X(0, j);
        if (first != 0.0 && (X.col(j).array() == first).all()) {
            intercept = j;
            break;
        }
    }
    const bool can_center = intercept >= 0 && !is_fixed[intercept];
    for (int j = 0; j < p; ++j) {
        if (j == intercept || (is_fixed[j] && !can_center)) continue;
        const double mean = X.col(j).mean();
        const double sd = (X.col(j).array() - mean).matrix().stableNorm() / std::sqrt(X.rows() - 1.0);
        if (!std::isfinite(sd) || sd <= 1e-12 * std::max(1.0, std::abs(mean))) continue;
        centers[j] = can_center ? mean : 0.0;
        if (!is_fixed[j]) scales[j] = can_center ? sd : std::hypot(sd, mean);
        needs_scaling = needs_scaling || scales[j] < 0.25 || scales[j] > 4.0 ||
                        std::abs(centers[j]) > 1.0;
    }
    if (!needs_scaling) return {};
    if (!scaling.active()) {
        scaling.to_original = Eigen::MatrixXd::Identity(n_par, n_par);
        scaling.to_fit = Eigen::MatrixXd::Identity(n_par, n_par);
    }
    Eigen::MatrixXd design = X;
    for (int j = 0; j < p; ++j) {
        design.col(j).array() = (X.col(j).array() - centers[j]) / scales[j];
        scaling.to_original(offset + j, offset + j) = 1.0 / scales[j];
        scaling.to_fit(offset + j, offset + j) = scales[j];
        if (centers[j] != 0.0) {
            const double shift = centers[j] / X(0, intercept);
            scaling.to_original(offset + intercept, offset + j) = -shift / scales[j];
            scaling.to_fit(offset + intercept, offset + j) = shift;
        }
    }
    return design;
}

void finish_scaled_zinb(ZeroInflatedNegBin& obj, const FixedParamSpec& fixed, int maxit,
                        double tol, LikelihoodFitResult& fit) {
    if (fixed.free_idx.size() == 0 || !fit.params.allFinite()) return;
    const Eigen::VectorXd full = fit.params;
    FixedParameterFunctor<ZeroInflatedNegBin> free_obj(obj, fixed, full);
    fit.params = subset_vector(full, fixed.free_idx);
    Eigen::VectorXd grad(fit.params.size());
    fit.value = free_obj(fit.params, grad);
    fit.gradient_norm = grad.norm();
    // A small relative change in the objective alone is insufficient on a
    // poorly identified surface. Refine the interior fit on the scaled basis.
    if (std::isfinite(fit.value) && fit.gradient_norm < tol) {
        fit.converged = true;
    } else {
        lbfgs_finish_with_newton_decrement(free_obj, fit, grad, std::min(tol, 1e-10),
                                           false, maxit - fit.niter);
        if (!fit.converged) {
            fit.converged = likelihood_newton_decrement_converged(free_obj, fit.params, tol);
        }
    }
    fit.hit_iteration_cap = !fit.converged && fit.niter >= maxit;
    fit.params = free_obj.expand(fit.params);
}

// One fit from `par`: the optimizer, then the boundary acceptance and
// reduced-model fallbacks, in their original order.
LikelihoodFitResult run_zinb_fit_from(ZeroInflatedNegBin& obj,
                                      const Eigen::Ref<const Eigen::MatrixXd>& Xc,
                                      const Eigen::Ref<const Eigen::MatrixXd>& Xz,
                                      const Eigen::Ref<const Eigen::VectorXd>& y_vec,
                                      const Eigen::VectorXd& par,
                                      const FixedParamSpec& fixed_spec, int maxit, double tol,
                                      const std::string& optimization_alg,
                                      const Eigen::MatrixXd* info_ptr, bool scaled,
                                      bool stop_at_zip_limit = false) {
    const int n_par = static_cast<int>(par.size());
    LikelihoodFitResult fit = optimize_fixed_likelihood(
        obj, par, fixed_spec, maxit, tol, optimization_alg, "lbfgs", 0, info_ptr);
    if (scaled) finish_scaled_zinb(obj, fixed_spec, maxit, tol, fit);
    // DECISION-v1.1.0-TODO-321f restart: an optimizer run that went back to the
    // ZIP limit cannot replace the incumbent, so skip the boundary refits.
    if (stop_at_zip_limit && (!fit.params.allFinite() ||
                              !(fit.params[n_par - 1] < kNegBinPoissonBoundaryLogTheta))) {
        fit.converged = false;
        return fit;
    }
#ifndef EDI_CORE_ONLY
    if (zinb_debug_enabled()) {
        Rcpp::Rcout << "DEBUG primary fit: converged=" << fit.converged
                    << " hit_cap=" << fit.hit_iteration_cap
                    << " gnorm=" << fit.gradient_norm
                    << " finite=" << fit.params.allFinite()
                    << " value=" << fit.value
                    << " params=" << fit.params.transpose() << std::endl;
    }
#endif
    const bool primary_accepted = accept_zinb_poisson_boundary_convergence(obj, fixed_spec, n_par - 1, tol, fit);
    bool zip_fallback_used = false;
    bool negbin_boundary_used = false;
    if (!primary_accepted) {
        // Prefer a direct stable ZIP fit whenever the finite-theta ZINB
        // predicates fail.  Retain the generic boundary acceptance only as a
        // final compatibility path if the reduced fit itself cannot run.
        zip_fallback_used = fit_zip_reduced_fallback(obj, fixed_spec, n_par - 1, maxit, tol, optimization_alg, fit);
        if (!zip_fallback_used)
            negbin_boundary_used = accept_negbin_poisson_boundary_convergence(obj, fixed_spec, n_par - 1, tol, fit);
    }
    // Attempted regardless of fit.converged -- see fit_zinb_zi_boundary_fallback's
    // own comment for why the primary solver's convergence flag does not
    // reliably flag this particular boundary.
    const bool zi_boundary_used = fit_zinb_zi_boundary_fallback(Xc, Xz, y_vec, obj, fixed_spec, maxit, tol, optimization_alg, fit);
    // Last resort, after every shape-specific fallback above has had its
    // chance: accept the primary fit's own point if it's already
    // unambiguously near-stationary (see accept_zinb_near_stationary_gradient's
    // comment). Never overrides a fit any earlier step already fixed up
    // (accept_zinb_near_stationary_gradient no-ops when fit.converged is
    // already true).
    const bool near_stationary_accepted = accept_zinb_near_stationary_gradient(tol, fit);
#ifndef EDI_CORE_ONLY
    if (zinb_debug_enabled()) {
        Rcpp::Rcout << "DEBUG final fit: primary_accepted=" << primary_accepted
                    << " zip_fallback_used=" << zip_fallback_used
                    << " negbin_boundary_used=" << negbin_boundary_used
                    << " zi_boundary_used=" << zi_boundary_used
                    << " near_stationary_accepted=" << near_stationary_accepted
                    << " converged=" << fit.converged
                    << " finite=" << fit.params.allFinite()
                    << " params=" << fit.params.transpose() << std::endl;
    }
#endif
    return fit;
}

// DECISION-v1.1.0-TODO-321f: iteration cap for the full-ZINB restart below.
constexpr int kZinbRestartMaxit = 100;

// DECISION-v1.1.0-TODO-321f: moment estimate of log(theta) given fitted
// count means mu and zero-inflation probabilities pi.  Under ZINB,
// Var(y) = (1 - pi) mu (1 + pi mu) + (1 - pi) mu^2 / theta, so theta is the
// (weighted) sum of (1 - pi) mu^2 over the excess of the squared residuals
// beyond the ZIP variance.  Clamped to a moderate range: the value only seeds
// the optimizer away from the theta -> infinity boundary.
double zinb_moment_log_theta(const Eigen::Ref<const Eigen::VectorXd>& y_vec,
                             const Eigen::VectorXd& mu, const Eigen::VectorXd& pi,
                             const Eigen::VectorXd* weights) {
    double excess = 0.0, scale = 0.0;
    for (int i = 0; i < y_vec.size(); ++i) {
        const double wi = (weights != nullptr) ? (*weights)[i] : 1.0;
        if (wi == 0.0) continue;
        const double q = 1.0 - pi[i];
        const double resid = y_vec[i] - q * mu[i];
        excess += wi * (resid * resid - q * mu[i] * (1.0 + pi[i] * mu[i]));
        scale += wi * q * mu[i] * mu[i];
    }
    const double lo = std::log(0.1), hi = std::log(50.0);
    if (!std::isfinite(excess) || !std::isfinite(scale) || !(scale > 0.0)) return 0.0;
    if (!(excess > 0.0)) return hi;
    return std::min(hi, std::max(lo, std::log(scale / excess)));
}

// DECISION-v1.1.0-TODO-321f: a start inside the full ZINB model (finite
// theta), in the fitted basis, for a fit that ended at the ZIP limit: the
// ZIP-limit coefficients with a moment estimate of theta. Fixed coordinates are
// reset by the optimizer. (A second, negative-binomial start -- pi = 0.05 for
// every row, count intercept at log(mean y), theta by moments -- was tried in
// the 2026-12-15 stress of 1,016 fits and never improved on this one, so it was
// dropped to keep the extra cost to one fit.)
std::vector<Eigen::VectorXd> zinb_full_model_starts(ZeroInflatedNegBin& obj,
                                                    const Eigen::Ref<const Eigen::MatrixXd>& Xc,
                                                    const Eigen::Ref<const Eigen::MatrixXd>& Xz,
                                                    const Eigen::Ref<const Eigen::VectorXd>& y_vec,
                                                    const Eigen::VectorXd& zip_limit_params) {
    const int p_cond = static_cast<int>(Xc.cols()), p_zi = static_cast<int>(Xz.cols());
    const int n_par = p_cond + p_zi + 1;
    const Eigen::VectorXd* weights = obj.weights();
    std::vector<Eigen::VectorXd> starts;
    if (p_cond == 0 || p_zi == 0 || y_vec.size() == 0) return starts;

    Eigen::VectorXd mu = (Xc * zip_limit_params.head(p_cond)).array().min(700.0).exp().matrix();
    Eigen::VectorXd pi = (1.0 / (1.0 + (-(Xz * zip_limit_params.segment(p_cond, p_zi)).array()).exp())).matrix();
    if (mu.allFinite() && pi.allFinite()) {
        Eigen::VectorXd start = zip_limit_params;
        start[n_par - 1] = zinb_moment_log_theta(y_vec, mu, pi, weights);
        starts.push_back(start);
    }

    return starts;
}

// DECISION-v1.1.0-TODO-321f: a restart replaces the ZIP-limit incumbent only
// when it is a converged, finite fit inside the full model (theta below the
// Poisson boundary) whose negative log-likelihood is lower by more than an
// optimizer-tolerance margin, or when the incumbent did not converge.  A
// restart that also ends at the ZIP limit is the same model and never
// replaces it (its likelihood differs only at the tolerance level), and ties
// keep the incumbent, so results are unchanged when both agree.
bool zinb_restart_wins(const LikelihoodFitResult& alt, const LikelihoodFitResult& incumbent, int n_par) {
    if (!alt.converged || alt.params.size() != n_par || !alt.params.allFinite() || !std::isfinite(alt.value) ||
        alt.dispersion_at_poisson_boundary || alt.params[n_par - 1] >= kNegBinPoissonBoundaryLogTheta)
        return false;
    if (!incumbent.converged || !std::isfinite(incumbent.value)) return true;
    const double margin = 1e-6 * std::max(1.0, std::fabs(incumbent.value));
    return alt.value < incumbent.value - margin;
}

// v1.1.0-TODO-326: deterministic multistart. The ZINB likelihood is often
// multimodal on small samples: besides the interior optimum it has suprema on
// the zero-inflation-off boundary (pi = 0, the NegBinNoZI refit), at the ZIP
// limit (theta -> infinity), and on "split" boundaries where pi -> 0 for one
// level of a zero-part covariate but not the other. In the 2026-12-15 stress of
// 1,016 fits, 43 ended more than 1e-4 below the best pscl / glmmTMB likelihood
// (another 49 NegBinNoZI fits only looked worse because their returned zero
// intercept is anchored at -10 rather than -infinity); every one of the 43 had
// a fitted zero probability outside [0.0067, 0.9933] for some row or ended at a
// boundary, so the extra starts below run only for such fits (about 70% of
// the stress fits; running them for every fit improved none). With them, 1 of
// the 1,016 stays more than 1e-4 below (by 0.0019, a ZIP-limit fit).
constexpr double kZinbMultistartEtaTrigger = 5.0;
// Split starts: pi = kZinbSplitStartPi at one end of a zero-part column and
// logit^-1(kZinbSplitStartFloorEta) at the other.
constexpr double kZinbSplitStartPi = 0.03;
constexpr double kZinbSplitStartFloorEta = -12.0;
// At most this many zero-part columns get split starts (two starts each), so the
// cost stays bounded for wide zero-part designs.
constexpr int kZinbMaxSplitColumns = 3;
// A candidate replaces the incumbent only if its negative log-likelihood is
// lower by more than this relative margin (ties keep the incumbent).
constexpr double kZinbMultistartMargin = 1e-7;

bool zinb_fit_suggests_multimodality(const LikelihoodFitResult& fit,
                                     const Eigen::Ref<const Eigen::MatrixXd>& Xz, int p_cond, int p_zi) {
    const int n_par = p_cond + p_zi + 1;
    if (!fit.converged || fit.params.size() != n_par || !fit.params.allFinite() || !std::isfinite(fit.value))
        return true;
    if (!fit.reduced_model.empty() || fit.dispersion_at_poisson_boundary || fit.zero_inflation_at_boundary ||
        fit.params[n_par - 1] >= kNegBinPoissonBoundaryLogTheta)
        return true;
    const Eigen::VectorXd eta_z = Xz * fit.params.segment(p_cond, p_zi);
    return !eta_z.allFinite() || (eta_z.size() > 0 && eta_z.cwiseAbs().maxCoeff() > kZinbMultistartEtaTrigger);
}

// Weighted logistic regression of a [0, 1] response on Xz by a few damped IRLS
// steps; used only to build a start, so it gives up quietly (returns false).
bool zinb_logistic_start(const Eigen::Ref<const Eigen::MatrixXd>& Xz, const Eigen::VectorXd& tau,
                         const Eigen::VectorXd* weights, Eigen::VectorXd& beta) {
    const int n = static_cast<int>(Xz.rows()), p = static_cast<int>(Xz.cols());
    beta = Eigen::VectorXd::Zero(p);
    for (int it = 0; it < 25; ++it) {
        Eigen::MatrixXd XtWX = Eigen::MatrixXd::Zero(p, p);
        Eigen::VectorXd XtWz = Eigen::VectorXd::Zero(p);
        const Eigen::VectorXd eta = (Xz * beta).cwiseMax(-30.0).cwiseMin(30.0);
        for (int i = 0; i < n; ++i) {
            const double wi = (weights != nullptr) ? (*weights)[i] : 1.0;
            if (wi == 0.0) continue;
            const double pr = 1.0 / (1.0 + std::exp(-eta[i]));
            const double v = std::max(pr * (1.0 - pr), 1e-10);
            const double z = eta[i] + (tau[i] - pr) / v;
            XtWX.noalias() += (wi * v) * Xz.row(i).transpose() * Xz.row(i);
            XtWz.noalias() += (wi * v * z) * Xz.row(i).transpose();
        }
        XtWX.diagonal().array() += 1e-8;
        const Eigen::VectorXd next = XtWX.ldlt().solve(XtWz);
        if (!next.allFinite()) return false;
        const double change = (next - beta).cwiseAbs().maxCoeff();
        beta = next;
        if (change < 1e-8) break;
    }
    return beta.allFinite();
}

int zinb_intercept_column(const Eigen::Ref<const Eigen::MatrixXd>& X) {
    for (int j = 0; j < X.cols(); ++j) {
        const double first = X(0, j);
        if (first != 0.0 && (X.col(j).array() == first).all()) return j;
    }
    return -1;
}

// The multistart's starts, in the fitted basis, all keeping the count
// coefficients of `base` and log(theta) clamped to [-2, 4]:
//   1. an EM-style start: zero-part coefficients from a logistic regression of
//      each row's posterior probability of being an excess zero (pi = 0.1 with
//      the base count fit);
//   2. split starts: for each of the first kZinbMaxSplitColumns non-intercept,
//      non-fixed zero-part columns, pi = 0.03 at the column's maximum and ~0
//      at its minimum, and the reverse.
std::vector<Eigen::VectorXd> zinb_multistart_starts(ZeroInflatedNegBin& obj,
                                                    const Eigen::Ref<const Eigen::MatrixXd>& Xc,
                                                    const Eigen::Ref<const Eigen::MatrixXd>& Xz,
                                                    const Eigen::Ref<const Eigen::VectorXd>& y_vec,
                                                    const Eigen::VectorXd& base, const FixedParamSpec& fixed) {
    const int p_cond = static_cast<int>(Xc.cols()), p_zi = static_cast<int>(Xz.cols());
    const int n_par = p_cond + p_zi + 1;
    std::vector<Eigen::VectorXd> starts;
    if (base.size() != n_par || !base.head(p_cond).allFinite()) return starts;
    std::vector<bool> is_fixed(n_par, false);
    for (int i = 0; i < fixed.fixed_idx.size(); ++i) is_fixed[fixed.fixed_idx[i]] = true;

    Eigen::VectorXd start = base;
    const double lt = std::isfinite(base[n_par - 1]) ? base[n_par - 1] : 0.0;
    start[n_par - 1] = std::min(4.0, std::max(-2.0, lt));
    start.segment(p_cond, p_zi).setZero();

    const Eigen::VectorXd mu = (Xc * start.head(p_cond)).array().min(700.0).exp().matrix();
    const double log_theta = start[n_par - 1], theta = std::exp(log_theta);
    Eigen::VectorXd tau(y_vec.size());
    for (int i = 0; i < y_vec.size(); ++i) {
        const double f0 = std::exp(theta * (log_theta - std::log(theta + mu[i])));
        tau[i] = (y_vec[i] <= 0.0) ? 0.1 / (0.1 + 0.9 * f0) : 0.0;
    }
    Eigen::VectorXd zi;
    if (tau.allFinite() && zinb_logistic_start(Xz, tau, obj.weights(), zi)) {
        Eigen::VectorXd s = start;
        s.segment(p_cond, p_zi) = zi;
        starts.push_back(s);
    }

    const int c = zinb_intercept_column(Xz);
    if (c < 0 || is_fixed[p_cond + c]) return starts;
    const double hi_eta = std::log(kZinbSplitStartPi / (1.0 - kZinbSplitStartPi));
    int used = 0;
    for (int j = 0; j < p_zi && used < kZinbMaxSplitColumns; ++j) {
        if (j == c || is_fixed[p_cond + j]) continue;
        const double lo = Xz.col(j).minCoeff(), hi = Xz.col(j).maxCoeff();
        if (!std::isfinite(lo) || !std::isfinite(hi) || !(hi - lo > 1e-12)) continue;
        ++used;
        const double slope = (hi_eta - kZinbSplitStartFloorEta) / (hi - lo);
        for (int side = 0; side < 2; ++side) {
            // side 0: eta = floor at x = lo, hi_eta at x = hi; side 1 the reverse.
            Eigen::VectorXd s = start;
            s[p_cond + j] = side == 0 ? slope : -slope;
            s[p_cond + c] = (side == 0 ? kZinbSplitStartFloorEta - slope * lo
                                       : kZinbSplitStartFloorEta + slope * hi) / Xz(0, c);
            starts.push_back(s);
        }
    }
    return starts;
}

// A multistart candidate (any model: interior, ZIP limit or NegBinNoZI, whose
// fit.value is each model's own supremum) replaces the incumbent only when it
// converged with a finite likelihood that is better by more than the margin,
// or when the incumbent did not converge.
bool zinb_candidate_wins(const LikelihoodFitResult& alt, const LikelihoodFitResult& incumbent, int n_par) {
    if (!alt.converged || alt.params.size() != n_par || !alt.params.allFinite() || !std::isfinite(alt.value))
        return false;
    if (!incumbent.converged || !std::isfinite(incumbent.value)) return true;
    const double margin = kZinbMultistartMargin * std::max(1.0, std::fabs(incumbent.value));
    return alt.value < incumbent.value - margin;
}

LikelihoodFitResult fit_zinb(const Eigen::Ref<const Eigen::MatrixXd>& original_count,
                            const Eigen::Ref<const Eigen::MatrixXd>& original_zi,
                            const Eigen::Ref<const Eigen::VectorXd>& y_vec,
                            const std::optional<Eigen::VectorXd>& warm_start_params,
                            int maxit, double tol, const FixedParamSpec& fixed_spec,
                            const std::string& optimization_alg, bool smart_cold_start,
                            const std::optional<Eigen::MatrixXd>& warm_start_fisher_info,
                            ZinbScaling& scaling,
                            const Eigen::VectorXd* weights = nullptr) {
    const int n_par = original_count.cols() + original_zi.cols() + 1;
    require_square_matrix(warm_start_fisher_info, n_par, "warm_start_fisher_info");
    scaling.count_design = scale_zinb_block(original_count, 0, n_par, fixed_spec, scaling);
    scaling.zi_design = scale_zinb_block(original_zi, original_count.cols(), n_par, fixed_spec, scaling);
    const Eigen::Ref<const Eigen::MatrixXd> Xc = scaling.count_design.size()
        ? Eigen::Ref<const Eigen::MatrixXd>(scaling.count_design) : original_count;
    const Eigen::Ref<const Eigen::MatrixXd> Xz = scaling.zi_design.size()
        ? Eigen::Ref<const Eigen::MatrixXd>(scaling.zi_design) : original_zi;
    ZeroInflatedNegBin obj(y_vec, Xc, Xz, weights);
    Eigen::VectorXd par = Eigen::VectorXd::Zero(n_par);

    if (warm_start_params.has_value()) {
        par = *warm_start_params;
        if (par.size() != n_par) throw std::invalid_argument("warm_start_params must have length equal to the number of model parameters");
        if (scaling.active()) par = (scaling.to_fit * apply_fixed_values(par, fixed_spec)).eval();
    } else if (smart_cold_start) {
        if (Xc.cols() > 0) par[0] = std::log(std::max(y_vec.mean(), 1e-8));
    }

    Eigen::MatrixXd info;
    const Eigen::MatrixXd* info_ptr = nullptr;
    if (warm_start_fisher_info.has_value()) {
        info = *warm_start_fisher_info;
        if (scaling.active()) info = (scaling.to_original.transpose() * info * scaling.to_original).eval();
        info_ptr = &info;
    }

    LikelihoodFitResult fit = run_zinb_fit_from(obj, Xc, Xz, y_vec, par, fixed_spec, maxit, tol,
                                                optimization_alg, info_ptr, scaling.active());
    // DECISION-v1.1.0-TODO-321f: a fit that ends at the ZIP limit (theta ->
    // infinity) may be a worse local optimum than a finite-theta ZINB fit. Only
    // in that case, also fit from a full-ZINB start and keep the higher
    // likelihood; a tie keeps the ZIP-limit fit.
    const int dispersion_index = n_par - 1;
    if (negbin_parameter_is_free(fixed_spec, dispersion_index) &&
        fit.params.size() == n_par && fit.params.allFinite() &&
        fit.params[dispersion_index] >= kNegBinPoissonBoundaryLogTheta) {
        const std::vector<Eigen::VectorXd> starts = zinb_full_model_starts(obj, Xc, Xz, y_vec, fit.params);
        // The restart's iterations are capped: in the 2026-12-15 stress every
        // winning restart converged within 30 iterations, while a restart that
        // climbs back to the ZIP limit can use all of maxit (it then loses
        // anyway, since a restart at the ZIP limit never replaces the fit).
        const int restart_maxit = std::min(maxit, kZinbRestartMaxit);
        for (const Eigen::VectorXd& start : starts) {
            LikelihoodFitResult alt = run_zinb_fit_from(obj, Xc, Xz, y_vec, start, fixed_spec, restart_maxit, tol,
                                                        optimization_alg, nullptr, scaling.active(), true);
#ifndef EDI_CORE_ONLY
            if (zinb_debug_enabled()) {
                Rcpp::Rcout << "DEBUG full-ZINB restart: converged=" << alt.converged
                            << " value=" << alt.value << " incumbent=" << fit.value
                            << " params=" << alt.params.transpose() << std::endl;
            }
#endif
            if (zinb_restart_wins(alt, fit, n_par)) fit = std::move(alt);
        }
    }
    // v1.1.0-TODO-326: when the fit ended at a boundary, near one (some fitted
    // zero probability outside [0.0067, 0.9933]) or did not converge, also run
    // the fixed set of starts from zinb_multistart_starts() through the same
    // pipeline (so each start can also end in a boundary model, NegBinNoZI or
    // ZIP, which then competes on likelihood instead of being accepted
    // outright), and keep the lowest negative log-likelihood. Explicit
    // NegBinNoZI / ZIP refits from the incumbent were also tried in the
    // 2026-12-15 stress; they never won and cost about a third of the extra
    // time, so they were dropped. Candidates are tried in a fixed order and must improve by
    // more than kZinbMultistartMargin, so the result does not depend on thread
    // count and is unchanged when the incumbent is already best.
    const int p_cond = static_cast<int>(Xc.cols()), p_zi = static_cast<int>(Xz.cols());
    if (p_cond > 0 && p_zi > 0 && zinb_fit_suggests_multimodality(fit, Xz, p_cond, p_zi)) {
        const Eigen::VectorXd base = (fit.params.size() == n_par && fit.params.allFinite()) ? fit.params : par;
        const int restart_maxit = std::min(maxit, kZinbRestartMaxit);
        const std::vector<Eigen::VectorXd> starts = zinb_multistart_starts(obj, Xc, Xz, y_vec, base, fixed_spec);
        for (const Eigen::VectorXd& start : starts) {
            LikelihoodFitResult alt = run_zinb_fit_from(obj, Xc, Xz, y_vec, start, fixed_spec, restart_maxit, tol,
                                                        optimization_alg, nullptr, scaling.active());
#ifndef EDI_CORE_ONLY
            if (zinb_debug_enabled()) {
                Rcpp::Rcout << "DEBUG multistart: converged=" << alt.converged << " reduced=" << alt.reduced_model
                            << " value=" << alt.value << " incumbent=" << fit.value
                            << " params=" << alt.params.transpose() << std::endl;
            }
#endif
            if (zinb_candidate_wins(alt, fit, n_par)) fit = std::move(alt);
        }
    }
    return fit;
}

// TODO-4 ZINB note (release_v1_0_5.md, 2026-10-22): when the free information
// block is exactly singular because the zero-inflation block is unidentified
// (e.g. zi intercept and zi treatment columns exactly collinear: zi only in one
// arm), invert_free_information() correctly rejects it, but the COUNT-model
// standard errors are still estimable and equal pscl's. This returns the
// symmetric pseudo-inverse of the information (eigenvalues with
// |lambda| <= rel_tol * max|lambda| dropped) with every row/column of a
// coordinate that loads on the dropped (null) eigenvectors set to NaN: a
// coordinate e_i orthogonal to the null space is an estimable function, so its
// covariance is the same under any generalized inverse, whereas the
// pseudo-inverse would otherwise return a finite but meaningless (min-norm)
// variance for a genuinely non-identified coordinate (e.g. a duplicated
// column). `null_load_tol` is on the squared loading sum_k u_k[i]^2.
static inline Eigen::MatrixXd identified_pseudo_inverse_free_information(
        const Eigen::MatrixXd& info,
        const Eigen::MatrixXd& to_original,
        double rel_tol = 1e-10,
        double null_load_tol = 1e-6) {
    const double nan = std::numeric_limits<double>::quiet_NaN();
    if (info.rows() != info.cols() || info.rows() == 0 || !info.allFinite()) {
        return Eigen::MatrixXd::Constant(info.rows(), info.cols(), nan);
    }
    const int m = static_cast<int>(info.rows());
    Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(0.5 * (info + info.transpose()));
    if (es.info() != Eigen::Success) {
        return Eigen::MatrixXd::Constant(m, m, nan);
    }
    const Eigen::VectorXd evals = es.eigenvalues();
    const double max_abs = evals.cwiseAbs().maxCoeff();
    if (!(max_abs > 0.0)) return Eigen::MatrixXd::Constant(m, m, nan);
    Eigen::MatrixXd directions = es.eigenvectors();
    if (to_original.size()) directions = (to_original.rowwise().normalized() * directions).eval();
    Eigen::VectorXd inv_evals = Eigen::VectorXd::Zero(m);
    Eigen::VectorXd null_load = Eigen::VectorXd::Zero(m);
    for (int k = 0; k < m; ++k) {
        if (std::abs(evals[k]) > rel_tol * max_abs) {
            inv_evals[k] = 1.0 / evals[k];
        } else {
            null_load += directions.col(k).cwiseAbs2();
        }
    }
    Eigen::MatrixXd pinv = es.eigenvectors() * inv_evals.asDiagonal() * es.eigenvectors().transpose();
    if (to_original.size()) pinv = (to_original * pinv * to_original.transpose()).eval();
    pinv = (0.5 * (pinv + pinv.transpose())).eval();
    for (int i = 0; i < m; ++i) {
        if (null_load[i] > null_load_tol) {
            pinv.row(i).setConstant(nan);
            pinv.col(i).setConstant(nan);
        }
    }
    return pinv;
}

struct ZinbInformation {
    Eigen::MatrixXd hessian, vcov;
    Eigen::VectorXd score;
    bool invertible;
};

ZinbInformation zinb_information(const Eigen::Ref<const Eigen::MatrixXd>& original_count,
                                 const Eigen::Ref<const Eigen::MatrixXd>& original_zi,
                                 const Eigen::Ref<const Eigen::VectorXd>& y,
                                 const LikelihoodFitResult& fit, const FixedParamSpec& fixed,
                                 const ZinbScaling& scaling, bool with_score,
                                 const Eigen::VectorXd* weights = nullptr) {
    const Eigen::Ref<const Eigen::MatrixXd> Xc = scaling.count_design.size()
        ? Eigen::Ref<const Eigen::MatrixXd>(scaling.count_design) : original_count;
    const Eigen::Ref<const Eigen::MatrixXd> Xz = scaling.zi_design.size()
        ? Eigen::Ref<const Eigen::MatrixXd>(scaling.zi_design) : original_zi;
    const int p_cond = Xc.cols(), p_zi = Xz.cols();
    const int dispersion = p_cond + p_zi;
    const int n_par = dispersion + 1;
    ZeroInflatedNegBin obj(y, Xc, Xz, weights);
    ZinbInformation out;
    if (fit.reduced_model == "ZIP") {
        ZipLimitLikelihood zip(obj, dispersion);
        out.hessian = Eigen::MatrixXd::Zero(n_par, n_par);
        out.hessian.topLeftCorner(dispersion, dispersion) = zip.hessian(fit.params.head(dispersion));
        if (with_score) {
            Eigen::VectorXd grad(dispersion);
            zip(fit.params.head(dispersion), grad);
            out.score = Eigen::VectorXd::Zero(n_par);
            out.score.head(dispersion) = -grad;
        }
    } else {
        out.hessian = obj.hessian(fit.params);
        if (with_score) out.score = likelihood_score(obj, fit.params);
    }
    FixedParamSpec information_spec = negbin_information_spec(fixed, dispersion, fit.dispersion_at_poisson_boundary);
    information_spec = zinb_zi_information_spec(information_spec, p_cond, p_zi, fit.zero_inflation_at_boundary);
    const auto& free = information_spec.free_idx;
    const Eigen::MatrixXd H_free = subset_matrix(out.hessian, free, free);
    const Eigen::MatrixXd to_original = scaling.active()
        ? subset_matrix(scaling.to_original, free, free) : Eigen::MatrixXd();
    Eigen::MatrixXd cov_free = invert_free_information(H_free, out.invertible);
    if (!out.invertible) {
        cov_free = identified_pseudo_inverse_free_information(H_free, to_original);
    } else if (scaling.active()) {
        cov_free = (to_original * cov_free * to_original.transpose()).eval();
    }
    out.vcov = expand_free_covariance(n_par, information_spec, cov_free, true);
    if (scaling.active()) {
        // Invert in the well-conditioned fitted basis. Report the derivatives
        // and covariance in the original basis, including the intercept shift.
        out.hessian = (scaling.to_fit.transpose() * out.hessian * scaling.to_fit).eval();
        if (with_score) out.score = (scaling.to_fit.transpose() * out.score).eval();
    }
    return out;
}

Eigen::VectorXd zinb_original_params(const LikelihoodFitResult& fit, const FixedParamSpec& fixed,
                                     const ZinbScaling& scaling) {
    if (!scaling.active()) return fit.params;
    return apply_fixed_values(scaling.to_original * fit.params, fixed);
}

} // namespace

LikelihoodFitResult fast_zinb_internal(const Eigen::Ref<const Eigen::MatrixXd>& Xc,
                                       const Eigen::Ref<const Eigen::MatrixXd>& Xz,
                                       const Eigen::Ref<const Eigen::VectorXd>& y_vec,
                                       std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
                                       int maxit = 1000, double tol = 1e-8,
                                       std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
                                       std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
                                       std::string optimization_alg = "lbfgs",
                                       bool smart_cold_start = true,
                                       std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt) {
    const FixedParamSpec fixed = make_fixed_param_spec(Xc.cols() + Xz.cols() + 1, fixed_idx, fixed_values);
    ZinbScaling scaling;
    LikelihoodFitResult fit = fit_zinb(Xc, Xz, y_vec, warm_start_params, maxit, tol, fixed,
                                       optimization_alg, smart_cold_start, warm_start_fisher_info, scaling);
    fit.params = zinb_original_params(fit, fixed, scaling);
    return fit;
}

// Portable variance path for Python, sharing the fit and information
// calculation with the R wrapper. fast_zinb_internal is the point-only path.
edi::ResultMap fast_zinb_with_var_internal(const Eigen::Ref<const Eigen::MatrixXd>& Xc,
                                           const Eigen::Ref<const Eigen::MatrixXd>& Xz,
                                           const Eigen::Ref<const Eigen::VectorXd>& y_vec,
                                           std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
                                           int maxit = 1000, double tol = 1e-8,
                                           std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
                                           std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
                                           std::string optimization_alg = "lbfgs",
                                           bool smart_cold_start = true,
                                           std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt) {
    const FixedParamSpec fixed = make_fixed_param_spec(Xc.cols() + Xz.cols() + 1, fixed_idx, fixed_values);
    ZinbScaling scaling;
    const LikelihoodFitResult fit = fit_zinb(Xc, Xz, y_vec, warm_start_params, maxit, tol, fixed,
                                             optimization_alg, smart_cold_start, warm_start_fisher_info, scaling);
    const ZinbInformation info = zinb_information(Xc, Xz, y_vec, fit, fixed, scaling, false);
    const bool information_invertible = info.invertible;

    edi::ResultMap out;
    out.set("params", zinb_original_params(fit, fixed, scaling))
        .set("vcov", info.vcov)
        .set("information_invertible", information_invertible)
        .set("converged", fit.converged)
        .set("neg_ll", fit.value)
        .set("fisher_information", info.hessian)
        .set("num_iter", fit.niter)
            .set("hit_iteration_cap", fit.hit_iteration_cap)
            .set("gradient_norm", fit.gradient_norm)
            .set("min_eigenvalue_information", fit.min_eigenvalue_information)
            .set("dispersion_at_poisson_boundary", fit.dispersion_at_poisson_boundary)
            .set("zero_inflation_at_boundary", fit.zero_inflation_at_boundary)
            .set("reduced_model", fit.reduced_model);
    // Same labels, same branches as the R-facing fast_zinb_cpp() below, so a
    // caller of either binding reads the returned covariance the same way.
    // Left unset when the information block is invertible away from a
    // boundary, which is the ordinary observed-information covariance.
    if (!information_invertible) {
        out.set("covariance_type", std::string("pseudo_inverse_identified_coordinates"));
    } else if (fit.dispersion_at_poisson_boundary || fit.zero_inflation_at_boundary) {
        out.set("covariance_type", std::string(fit.zero_inflation_at_boundary
            ? "observed_conditional_on_zero_inflation_boundary"
            : "observed_conditional_on_poisson_boundary"));
    }
    return out;
}

#ifndef EDI_CORE_ONLY
//' @title Fast Zero-Inflated Negative Binomial Regression (C++)
//' @description High-performance zero-inflated negative binomial model fitting via L-BFGS.
//' @param X Numeric matrix of predictors for the count component (including intercept).
//' @param Xzi Numeric matrix of predictors for the zero-inflation component (including intercept).
//' @param y Numeric vector of non-negative integer count responses.
//' @param warm_start_params Optional starting values for all parameters.
//' @param maxit Maximum number of iterations.
//' @param tol Convergence tolerance.
//' @param fixed_idx Optional indices of fixed parameters.
//' @param fixed_values Optional values for fixed parameters.
//' @param optimization_alg Optimization algorithm (default "lbfgs").
//' @param smart_cold_start Logical. If TRUE, use a heuristic initial guess.
//' @param warm_start_fisher_info Optional initial Fisher Information matrix.
//' @param estimate_only Logical. If TRUE, skip variance computation and return only coefficients.
//' @param weights Optional nonnegative case weights, one per observation (\code{NULL}, the
//'   default, is the unweighted fit). Each observation's log-likelihood and score is
//'   multiplied by its weight, so integer weights equal row replication.
//' @return A list containing coefficients, convergence status, and, when
//'   \code{estimate_only = FALSE}, \code{information_invertible}. A singular or
//'   non-finite free information block sets that field to \code{FALSE} and
//'   returns a \code{NaN} free-parameter covariance block.
//' @export
//' @keywords internal
// [[Rcpp::export]]
List fast_zinb_cpp(const Eigen::Map<Eigen::MatrixXd>& X, const Eigen::Map<Eigen::MatrixXd>& Xzi, SEXP y,
                   Rcpp::Nullable<Rcpp::NumericVector> warm_start_params = R_NilValue,
                   int maxit = 1000, double tol = 1e-8,
                   Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
                   Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
                   std::string optimization_alg = "lbfgs",
                   bool smart_cold_start = true,
                   Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
                   bool estimate_only = false,
                   Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
    NumericVector y_r(y);
    Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    // v1.1.0-TODO-321: optional case weights (finite, nonnegative, positive sum).
    std::optional<Eigen::VectorXd> weights_opt = nullable_to_optional<Eigen::VectorXd>(weights);
    if (weights_opt.has_value()) {
        if (weights_opt->size() != y_vec.size())
            Rcpp::stop("fast_zinb_cpp: weights must have one entry per element of y");
        if (!weights_opt->allFinite() || (weights_opt->array() < 0.0).any() || weights_opt->sum() <= 0.0)
            Rcpp::stop("fast_zinb_cpp: weights must be finite, nonnegative and have a positive sum");
    }
    const Eigen::VectorXd* weights_ptr = weights_opt.has_value() ? &(*weights_opt) : nullptr;

    const int p_cond = X.cols();
    const int p_zi = Xzi.cols();
    const FixedParamSpec fixed = make_fixed_param_spec(
        p_cond + p_zi + 1, nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values));
    ZinbScaling scaling;
    const LikelihoodFitResult fit = fit_zinb(
        X, Xzi, y_vec, nullable_to_optional<Eigen::VectorXd>(warm_start_params),
        maxit, tol, fixed, optimization_alg, smart_cold_start,
        nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info), scaling, weights_ptr);
    const Eigen::VectorXd params = zinb_original_params(fit, fixed, scaling);
    if (estimate_only) {
        List out = edi::to_rcpp_list(edi::ResultMap()
            .set("params", params)
            .set("converged", fit.converged)
            .set("num_iter", fit.niter)
        .set("hit_iteration_cap", fit.hit_iteration_cap)
        .set("gradient_norm", fit.gradient_norm)
        .set("min_eigenvalue_information", fit.min_eigenvalue_information)
        .set("dispersion_at_poisson_boundary", fit.dispersion_at_poisson_boundary)
        .set("zero_inflation_at_boundary", fit.zero_inflation_at_boundary)
        .set("reduced_model", fit.reduced_model));
        out["coefficients"] = List::create(
            Named("cond") = params.head(p_cond),
            Named("zi") = params.segment(p_cond, p_zi)
        );
        return out;
    }

    const ZinbInformation info = zinb_information(X, Xzi, y_vec, fit, fixed, scaling, true, weights_ptr);
    Rcpp::List out = make_uniform_likelihood_fit_result(
        params, fit.value, fit.converged, info.score, info.hessian, false);
    if (scaling.active() || !info.invertible || fit.dispersion_at_poisson_boundary || fit.zero_inflation_at_boundary) {
        out["vcov"] = info.vcov;
    }
    if (!info.invertible) {
        out["covariance_type"] = "pseudo_inverse_identified_coordinates";
    } else if (fit.dispersion_at_poisson_boundary || fit.zero_inflation_at_boundary) {
        out["covariance_type"] = fit.zero_inflation_at_boundary
            ? "observed_conditional_on_zero_inflation_boundary"
            : "observed_conditional_on_poisson_boundary";
    }
    out["information_invertible"] = info.invertible;
    out["dispersion_at_poisson_boundary"] = fit.dispersion_at_poisson_boundary;
    out["zero_inflation_at_boundary"] = fit.zero_inflation_at_boundary;
    out["reduced_model"] = fit.reduced_model;
    out["coefficients"] = List::create(
        Named("cond") = params.head(p_cond),
        Named("zi") = params.segment(p_cond, p_zi)
    );
    return out;
}
#endif // EDI_CORE_ONLY
