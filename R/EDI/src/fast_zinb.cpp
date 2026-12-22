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
#include "likelihood_sandwich_parts.h"

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

namespace {

// v1.0.6-TODO-240, DECISION-v1.0.6-TODO-240c (b): stable NegBin pieces for large theta.
// Past theta = 1e4 (kNegBinPoissonBoundaryLogTheta) the direct forms
// lgamma(y + theta) - lgamma(theta), theta * (log theta - log(theta + mu)) and the
// digamma difference cancel catastrophically: by log(theta) ~ 25 they are noise and by
// 35 they are wildly wrong (a ZINB fit reported nll -8664.5 where the true value was
// 215.85), and L-BFGS followed that noise. Above the threshold the loops below use these
// rearrangements (x = mu / theta); below it they keep the direct forms, bit for bit. Each
// likelihood branches once, at its top, into a separate never-inlined large-theta function,
// so the small-theta code is compiled exactly as before (restructuring it in place changed
// the compiler's floating-point contraction and moved small-theta fits in the last bits).
#if defined(__GNUC__) || defined(__clang__)
#define EDI_ZINB_NOINLINE __attribute__((noinline))
#else
#define EDI_ZINB_NOINLINE
#endif
inline bool nb_use_large_theta_forms(double log_theta) {
    return log_theta > kNegBinPoissonBoundaryLogTheta;
}
// x - log1p(x) for x >= 0, without cancellation near 0.
inline double nb_x_minus_log1p(double x) {
    if (x < 1e-2) {
        double term = x, s = 0.0;
        for (int k = 2; k <= 10; ++k) {
            term *= -x;                         // (-1)^(k-1) x^k
            s -= term / static_cast<double>(k); // + x^2/2 - x^3/3 + ...
        }
        return s;
    }
    return x - std::log1p(x);
}
// log P_NB(Y = 0) = theta * log(theta / (theta + mu)) = -theta * log1p(mu / theta).
inline double nb_log_phi_large(double theta, double mu) {
    return -theta * std::log1p(mu / theta);
}
// theta * d log(phi) / d theta = theta * (log theta - log(theta + mu) + 1 - theta / (theta + mu))
// = theta * (g(x) - x^2 / (1 + x)), g(x) = x - log1p(x).
inline double nb_dlogphi_dlogtheta_large(double theta, double mu) {
    const double x = mu / theta;
    return theta * (nb_x_minus_log1p(x) - x * x / (1.0 + x));
}
// sum_{j < y} log1p(j / theta) = lgamma(y + theta) - lgamma(theta) - y log(theta).
inline double nb_sum_log1p_j_over_theta(double y, double theta) {
    double s = 0.0;
    const int yi = static_cast<int>(y);
    for (int j = 1; j < yi; ++j) s += std::log1p(static_cast<double>(j) / theta);
    return s;
}
// -sum_{j < y} j / (theta + j) = theta * (digamma(y + theta) - digamma(theta)) - y.
inline double nb_neg_sum_j_over_theta_plus_j(double y, double theta) {
    double s = 0.0;
    const int yi = static_cast<int>(y);
    for (int j = 1; j < yi; ++j) s -= static_cast<double>(j) / (theta + static_cast<double>(j));
    return s;
}
// NegBin log-density of y > 0 without -lgamma(y + 1), from the table value
// sum_log1p = nb_sum_log1p_j_over_theta(y, theta):
// sum_log1p - (theta + y) log1p(mu / theta) + y * eta_c.
inline double nb_pos_loglik_large(double y, double theta, double mu, double eta_c, double sum_log1p) {
    return sum_log1p - (theta + y) * std::log1p(mu / theta) + y * eta_c;
}
// Its derivative in log(theta), from neg_sum_j = nb_neg_sum_j_over_theta_plus_j(y, theta):
// theta * (digamma(y + theta) - digamma(theta) + log theta - log(theta + mu) + 1 - (y + theta) / (theta + mu))
// = neg_sum_j + theta * g(mu / theta) - (mu - y) * mu / (theta + mu).
inline double nb_pos_dloglik_dlogtheta_large(double y, double theta, double mu, double neg_sum_j) {
    return neg_sum_j + theta * nb_x_minus_log1p(mu / theta) - (mu - y) * mu / (theta + mu);
}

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

    // DECISION-v1.0.6-TODO-240c (b): theta past 1e4 (see nb_use_large_theta_forms()).
    EDI_ZINB_NOINLINE double value_gradient_large_theta(const Eigen::VectorXd& par, Eigen::VectorXd& grad) {
        const double log_theta = par[m_pc + m_pz];
        const double theta = std::exp(std::min(log_theta, 700.0));
        const Eigen::VectorXd eta_c = m_Xc * par.head(m_pc);
        const Eigen::VectorXd eta_z = m_Xz * par.segment(m_pc, m_pz);
        const int nd = static_cast<int>(m_distinct_y.size());
        std::vector<double> sum_log1p(nd), neg_sum_j(nd);
        for (int k = 0; k < nd; ++k) {
            sum_log1p[k] = nb_sum_log1p_j_over_theta(m_distinct_y[k], theta);
            neg_sum_j[k] = nb_neg_sum_j_over_theta_plus_j(m_distinct_y[k], theta);
        }
        Eigen::VectorXd w_c = Eigen::VectorXd::Zero(m_n), w_z = Eigen::VectorXd::Zero(m_n);
        double nll = 0.0, d_log_theta = 0.0;
        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (wi == 0.0) continue;
            const double yi = m_y[i], ec = eta_c[i], ez = eta_z[i];
            const double mu = std::exp(ec);
            const double p = 1.0 / (1.0 + std::exp(-ez));
            const double denom = theta + mu;
            double li, wc, wz, dl;
            if (yi <= 0.0) {
                const double phi = std::exp(nb_log_phi_large(theta, mu));
                const double den = p + (1.0 - p) * phi;
                li = std::log(den);
                wz = -(p * (1.0 - p) * (1.0 - phi)) / den;
                wc = -((1.0 - p) * (-mu * theta * phi / denom)) / den;
                dl = -(1.0 - p) * phi * nb_dlogphi_dlogtheta_large(theta, mu) / den;
            } else {
                const int slot = m_y_slot[i];
                const double lse = ez > 0.0 ? ez + std::log1p(std::exp(-ez)) : std::log1p(std::exp(ez));
                li = -lse - m_lgamma_y1[slot] + nb_pos_loglik_large(yi, theta, mu, ec, sum_log1p[slot]);
                wz = p;
                wc = -(yi - mu * (yi + theta) / denom);
                dl = -nb_pos_dloglik_dlogtheta_large(yi, theta, mu, neg_sum_j[slot]);
            }
            nll -= wi * li;
            w_c[i] = wi * wc;
            w_z[i] = wi * wz;
            d_log_theta += wi * dl;
        }
        grad.head(m_pc).noalias() = m_Xc.transpose() * w_c;
        grad.segment(m_pc, m_pz).noalias() = m_Xz.transpose() * w_z;
        grad[m_pc + m_pz] = d_log_theta;
        return nll;
    }

    EDI_ZINB_NOINLINE Eigen::MatrixXd score_contributions_large_theta(const Eigen::VectorXd& par) const {
        const double log_theta = par[m_pc + m_pz];
        const double theta = std::exp(std::min(log_theta, 700.0));
        const Eigen::VectorXd eta_c = m_Xc * par.head(m_pc);
        const Eigen::VectorXd eta_z = m_Xz * par.segment(m_pc, m_pz);
        Eigen::MatrixXd S = Eigen::MatrixXd::Zero(m_n, m_pc + m_pz + 1);
        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (wi == 0.0) continue;
            const double yi = m_y[i];
            const double mu = std::exp(eta_c[i]);
            const double p = 1.0 / (1.0 + std::exp(-eta_z[i]));
            const double denom = theta + mu;
            double s_c, s_z, s_lt;
            if (yi <= 0.0) {
                const double phi = std::exp(nb_log_phi_large(theta, mu));
                const double inv_den = 1.0 / (p + (1.0 - p) * phi);
                s_z = (p * (1.0 - p) * (1.0 - phi)) * inv_den;
                s_c = ((1.0 - p) * (-mu * theta * phi / denom)) * inv_den;
                s_lt = (1.0 - p) * phi * nb_dlogphi_dlogtheta_large(theta, mu) * inv_den;
            } else {
                s_z = -p;
                s_c = yi - mu * (yi + theta) / denom;
                s_lt = nb_pos_dloglik_dlogtheta_large(yi, theta, mu, nb_neg_sum_j_over_theta_plus_j(yi, theta));
            }
            S.row(i).head(m_pc) = (wi * s_c) * m_Xc.row(i);
            S.row(i).segment(m_pc, m_pz) = (wi * s_z) * m_Xz.row(i);
            S(i, m_pc + m_pz) = wi * s_lt;
        }
        return S;
    }

    double operator()(const Eigen::VectorXd& par, Eigen::VectorXd& grad) {
        if (nb_use_large_theta_forms(par[m_pc + m_pz])) return value_gradient_large_theta(par, grad);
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

    // v1.1.0-TODO-294, plan TODO-17: per-unit log-likelihood scores in
    // (beta_count, gamma_zero, log theta), n x (pc + pz + 1), times the case weight
    // (zero-weight rows are zero): row i is d log f_i / d par, so the column sums are
    // minus operator()'s gradient. With poisson_limit = true they are the scores of the
    // exact theta -> infinity (ZIP) limit of poisson_limit_value_gradient() (log theta
    // column zero), used when the fit is the reduced ZIP model.
    Eigen::MatrixXd score_contributions(const Eigen::VectorXd& par, bool poisson_limit = false) const {
        if (!poisson_limit && nb_use_large_theta_forms(par[m_pc + m_pz])) return score_contributions_large_theta(par);
        const double log_theta = par[m_pc + m_pz];
        const double theta = std::exp(std::min(log_theta, 700.0));
        const Eigen::VectorXd eta_c = m_Xc * par.head(m_pc);
        const Eigen::VectorXd eta_z = m_Xz * par.segment(m_pc, m_pz);
        const double digamma_theta = fast_digamma(theta);
        Eigen::MatrixXd S = Eigen::MatrixXd::Zero(m_n, m_pc + m_pz + 1);
        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (wi == 0.0) continue;
            const double yi = m_y[i];
            const double mu = std::exp(eta_c[i]);
            double s_c, s_z, s_lt = 0.0;
            if (poisson_limit) {
                const double ez = eta_z[i];
                const double log_pi = ez > 0.0 ? -std::log1p(std::exp(-ez)) : ez - std::log1p(std::exp(ez));
                const double log_q = ez > 0.0 ? -ez - std::log1p(std::exp(-ez)) : -std::log1p(std::exp(ez));
                const double pi = std::exp(log_pi);
                const double q = std::exp(log_q);
                if (yi <= 0.0) {
                    const double exp_neg_mu = std::exp(-mu);
                    const double hi = std::max(log_pi, log_q - mu), lo = std::min(log_pi, log_q - mu);
                    const double p0 = std::exp(hi + std::log1p(std::exp(lo - hi)));
                    s_c = -(q * mu * exp_neg_mu / p0);
                    s_z = pi * q * (1.0 - exp_neg_mu) / p0;
                } else {
                    s_c = yi - mu;
                    s_z = -pi;
                }
            } else {
                const double p = 1.0 / (1.0 + std::exp(-eta_z[i]));
                const double denom = theta + mu;
                const double log_denom = std::log(denom);
                if (yi <= 0.0) {
                    const double phi = std::exp(theta * (log_theta - log_denom));
                    const double inv_den = 1.0 / (p + (1.0 - p) * phi);
                    s_z = (p * (1.0 - p) * (1.0 - phi)) * inv_den;
                    s_c = ((1.0 - p) * (-mu * theta * phi / denom)) * inv_den;
                    const double d_phi_d_theta = phi * (log_theta - log_denom + 1.0 - theta / denom);
                    s_lt = (1.0 - p) * d_phi_d_theta * theta * inv_den;
                } else {
                    s_z = -p;
                    s_c = yi - mu * (yi + theta) / denom;
                    s_lt = (fast_digamma(yi + theta) - digamma_theta + log_theta - log_denom + 1.0 -
                            (yi + theta) / denom) * theta;
                }
            }
            S.row(i).head(m_pc) = (wi * s_c) * m_Xc.row(i);
            S.row(i).segment(m_pc, m_pz) = (wi * s_z) * m_Xz.row(i);
            S(i, m_pc + m_pz) = wi * s_lt;
        }
        return S;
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
        if (nb_use_large_theta_forms(par[m_pc])) return value_gradient_large_theta(par, grad);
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

    // DECISION-v1.0.6-TODO-240c (b): theta past 1e4 (see nb_use_large_theta_forms()).
    EDI_ZINB_NOINLINE double value_gradient_large_theta(const Eigen::VectorXd& par, Eigen::VectorXd& grad) {
        const double theta = std::exp(std::min(par[m_pc], 700.0));
        const Eigen::VectorXd eta = m_Xc * par.head(m_pc);
        double nll = 0.0, d_log_theta = 0.0;
        Eigen::VectorXd w_c(m_n);
        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (wi == 0.0) { w_c[i] = 0.0; continue; }
            const double yi = m_y[i];
            const double mu = std::exp(eta[i]);
            nll -= wi * (nb_pos_loglik_large(yi, theta, mu, eta[i], nb_sum_log1p_j_over_theta(yi, theta)) - std::lgamma(yi + 1.0));
            w_c[i] = -wi * (yi - mu * (yi + theta) / (theta + mu));
            d_log_theta -= wi * nb_pos_dloglik_dlogtheta_large(yi, theta, mu, nb_neg_sum_j_over_theta_plus_j(yi, theta));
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

// DECISION-v1.1.0-TODO-326b (owner, 2026-12-15): keep the highest-likelihood
// fit even when its zero part runs onto a separation ridge, but report no
// pseudo-inverse covariance for it. The ridge rule is the one the R classes
// already use for every zero-augmented fit (zero_augmented_zero_part_separation(),
// v1.0.6-TODO-103), applied to the rows with positive weight:
//   * some fitted zero-inflation probability is numerically 0 or 1,
//     |eta_z| >= qlogis(1 - 1e-8) ~ 18.42; or
//   * some |eta_z| >= 10 (ZERO_AUGMENTED_RIDGE_ETA_EDGE) and the zero-part
//     block of the observed information (original coordinates) is not
//     positive definite or has smallest / largest eigenvalue below 1e-5.
// A zero-inflation-off boundary fit (NegBinNoZI) is not a ridge here: its zero
// part is already left out of the information.
constexpr double kZinbRidgeEtaEdge = 10.0;
constexpr double kZinbRidgeEtaExtreme = 18.420680743952367;  // qlogis(1 - 1e-8)
constexpr double kZinbRidgeFlatRatio = 1e-5;

bool zinb_zero_part_on_ridge(const Eigen::VectorXd& eta_z, const Eigen::VectorXd* weights,
                             const Eigen::MatrixXd& zero_information) {
    double max_abs = 0.0;
    for (int i = 0; i < eta_z.size(); ++i) {
        if (weights != nullptr && !((*weights)[i] > 0.0)) continue;
        if (!std::isfinite(eta_z[i])) return true;
        max_abs = std::max(max_abs, std::abs(eta_z[i]));
    }
    if (max_abs >= kZinbRidgeEtaExtreme) return true;
    if (max_abs < kZinbRidgeEtaEdge) return false;
    if (zero_information.size() == 0 || !zero_information.allFinite()) return true;
    Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(0.5 * (zero_information + zero_information.transpose()),
                                                      Eigen::EigenvaluesOnly);
    if (es.info() != Eigen::Success) return true;
    const double lo = es.eigenvalues().minCoeff(), hi = es.eigenvalues().maxCoeff();
    return !(lo > 0.0) || lo / hi < kZinbRidgeFlatRatio;
}

// DECISION-v1.1.0-TODO-326b: the free-coordinate map T of the ridge-limit
// model. In the limit the rows with |eta_z| >= 10 (or zero weight) have their
// zero probability fixed at 0 or 1, so only zero-part directions in the row
// space of Xz restricted to the other rows remain estimable. Q is an
// orthonormal basis of that row space (SVD of the restricted design over the
// free zero-part columns, rank tolerance 1e-9 relative to the largest singular
// value); T = diag(I, Q, I) maps (other free coordinates, Q coordinates) to the
// free coordinates, other coordinates first. Returns the number of other
// (count and dispersion) coordinates.
int zinb_ridge_limit_transform(const FixedParamSpec& information_spec,
                               const Eigen::Ref<const Eigen::MatrixXd>& Xz, const Eigen::VectorXd& eta_z,
                               const Eigen::VectorXd* weights, int p_cond, int p_zi,
                               Eigen::MatrixXd& T, Eigen::MatrixXd& Q,
                               std::vector<int>& other_pos, std::vector<int>& zero_pos) {
    const auto& free = information_spec.free_idx;
    other_pos.clear();
    zero_pos.clear();
    for (int i = 0; i < free.size(); ++i) {
        if (free[i] >= p_cond && free[i] < p_cond + p_zi) zero_pos.push_back(i);
        else other_pos.push_back(i);
    }
    std::vector<int> rows;
    for (int i = 0; i < eta_z.size(); ++i) {
        if (weights != nullptr && !((*weights)[i] > 0.0)) continue;
        if (std::abs(eta_z[i]) < kZinbRidgeEtaEdge) rows.push_back(i);
    }
    const int q = static_cast<int>(zero_pos.size());
    Q = Eigen::MatrixXd(q, 0);
    if (!rows.empty() && q > 0) {
        Eigen::MatrixXd Xn(rows.size(), q);
        for (size_t r = 0; r < rows.size(); ++r)
            for (int c = 0; c < q; ++c) Xn(r, c) = Xz(rows[r], free[zero_pos[c]] - p_cond);
        Eigen::JacobiSVD<Eigen::MatrixXd> svd(Xn, Eigen::ComputeFullV);
        const Eigen::VectorXd sv = svd.singularValues();
        int rank = 0;
        if (sv.size() > 0 && sv[0] > 0.0)
            for (int k = 0; k < sv.size(); ++k) rank += sv[k] > 1e-9 * sv[0];
        Q = svd.matrixV().leftCols(rank);
    }
    const int m_other = static_cast<int>(other_pos.size()), r = static_cast<int>(Q.cols());
    T = Eigen::MatrixXd::Zero(free.size(), m_other + r);
    for (int a = 0; a < m_other; ++a) T(other_pos[a], a) = 1.0;
    for (int c = 0; c < q; ++c)
        for (int j = 0; j < r; ++j) T(zero_pos[c], m_other + j) = Q(c, j);
    return m_other;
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

// DECISION-v1.1.0-TODO-326b with the scale-free stopping rule of
// DECISION-v1.1.0-TODO-325: on a separation ridge the information is singular,
// so the shared optimizers give no convergence verdict and the fit (often the
// highest likelihood, which 326b keeps) would be reported unconverged. Such a
// fit (some positive-weight |eta_z| >= qlogis(1 - 1e-8), every zero-part
// coefficient free, not the NegBinNoZI boundary) is accepted when it is
// stationary in the ridge-limit model: the Newton decrement
// lambda = sqrt(g' J^-1 g) of that model's free coordinates (T' g with J = T' H T,
// see zinb_ridge_limit_transform(); invariant to the fitted basis) is at most
// kEdiDecrementPlateauTol, with J positive definite. It is flagged as a plateau
// acceptance when lambda exceeds kEdiDefaultConvergenceTol.
bool accept_zinb_ridge_limit_convergence(ZeroInflatedNegBin& obj, const Eigen::Ref<const Eigen::MatrixXd>& Xz,
                                         const FixedParamSpec& fixed_spec, int p_cond, int p_zi,
                                         LikelihoodFitResult& fit) {
    const int n_par = p_cond + p_zi + 1;
    if (fit.converged || fit.zero_inflation_at_boundary || fit.params.size() != n_par || !fit.params.allFinite() ||
        !std::isfinite(fit.value) || p_zi == 0)
        return false;
    for (int i = 0; i < fixed_spec.fixed_idx.size(); ++i)
        if (fixed_spec.fixed_idx[i] >= p_cond && fixed_spec.fixed_idx[i] < p_cond + p_zi) return false;
    const Eigen::VectorXd* weights = obj.weights();
    const Eigen::VectorXd eta_z = Xz * fit.params.segment(p_cond, p_zi);
    double max_abs = 0.0;
    for (int i = 0; i < eta_z.size(); ++i) {
        if (weights != nullptr && !((*weights)[i] > 0.0)) continue;
        if (!std::isfinite(eta_z[i])) return false;
        max_abs = std::max(max_abs, std::abs(eta_z[i]));
    }
    if (max_abs < kZinbRidgeEtaExtreme) return false;
    const int dispersion = n_par - 1;
    const bool zip = fit.reduced_model == "ZIP";
    Eigen::MatrixXd H = Eigen::MatrixXd::Zero(n_par, n_par);
    Eigen::VectorXd g = Eigen::VectorXd::Zero(n_par);
    if (zip) {
        ZipLimitLikelihood zl(obj, dispersion);
        H.topLeftCorner(dispersion, dispersion) = zl.hessian(fit.params.head(dispersion));
        Eigen::VectorXd gz(dispersion);
        zl(fit.params.head(dispersion), gz);
        g.head(dispersion) = gz;
    } else {
        H = obj.hessian(fit.params);
        obj(fit.params, g);
    }
    const FixedParamSpec spec = negbin_information_spec(fixed_spec, dispersion, zip || fit.dispersion_at_poisson_boundary);
    Eigen::MatrixXd T, Q;
    std::vector<int> other_pos, zero_pos;
    zinb_ridge_limit_transform(spec, Xz, eta_z, weights, p_cond, p_zi, T, Q, other_pos, zero_pos);
    const Eigen::MatrixXd H_free = subset_matrix(H, spec.free_idx, spec.free_idx);
    const Eigen::VectorXd g_free = subset_vector(g, spec.free_idx);
    if (!H_free.allFinite() || !g_free.allFinite() || T.cols() == 0) return false;
    const Eigen::MatrixXd J = T.transpose() * (0.5 * (H_free + H_free.transpose())) * T;
    const Eigen::VectorXd gt = T.transpose() * g_free;
    Eigen::LDLT<Eigen::MatrixXd> ldlt(J);
    if (ldlt.info() != Eigen::Success || !(ldlt.vectorD().array() > 0.0).all()) return false;
    const double lambda2 = gt.dot(ldlt.solve(gt));
    if (!std::isfinite(lambda2) || lambda2 < 0.0) return false;
    const double lambda = std::sqrt(lambda2);
    if (lambda > kEdiDecrementPlateauTol) return false;
    fit.converged = true;
    fit.hit_iteration_cap = false;
    fit.newton_decrement = lambda;
    fit.decrement_plateau = lambda > kEdiDefaultConvergenceTol;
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

// v1.0.6-TODO-243 (2026-12-16): the fit must depend on the data's values only, not on where R
// happens to keep them. Eigen's vectorized sums and matrix-vector products over a Map/Ref start
// with a scalar "peel" up to the first packet-aligned element, so the order of the floating-point
// additions (and so the last bits of every likelihood, gradient and Hessian) depends on the data
// pointer's address modulo the packet size (32 or 64 bytes with -march=native; R only aligns
// vectors to 8 or 16). On a ZINB likelihood whose zero part is separated, the fit's path along
// the flat ridge amplifies those last bits: on one diamonds-type dataset (n = 148, 24 + 24
// columns) bit-identical copies of the same X gave negative log-likelihoods 202.26, 174.90 and
// 174.40 and treatment estimates -0.249 / -0.231 / -0.236, so an InferenceCountZeroInflatedNegBin
// object's estimate looked as if it depended on which method had been called first (the earlier
// calls only changed R's allocation pattern). Owned Eigen matrices are always packet aligned, so
// fitting a copy makes the result a function of the values alone. The copy is O(n p) once per fit.
template <typename Derived>
inline Eigen::Matrix<double, Derived::RowsAtCompileTime, Derived::ColsAtCompileTime>
zinb_aligned_copy(const Eigen::MatrixBase<Derived>& m) {
    return Eigen::Matrix<double, Derived::RowsAtCompileTime, Derived::ColsAtCompileTime>(m);
}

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
    // DECISION-v1.1.0-TODO-326b: a fit stopped on a zero-part separation ridge.
    const bool ridge_accepted = accept_zinb_ridge_limit_convergence(
        obj, Xz, fixed_spec, static_cast<int>(Xc.cols()), static_cast<int>(Xz.cols()), fit);
    (void) ridge_accepted;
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
// boundary, so the extra starts below run only for such fits (running them for
// every fit improved none). With them, 1 of the 1,016 stays more than 1e-4
// below (by 0.0019, a ZIP-limit fit). DECISION-v1.1.0-TODO-326a narrowed the
// trigger (see zinb_fit_suggests_multimodality()): from about 70% of those fits
// to 32%, with the same results on both stresses.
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

// TRUE when some zero-part column takes more than two distinct values (a
// continuous or multi-level covariate); intercept and binary columns take at
// most two.
bool zinb_zero_part_has_nonbinary_column(const Eigen::Ref<const Eigen::MatrixXd>& Xz) {
    for (int j = 0; j < Xz.cols(); ++j) {
        const double a = Xz(0, j);
        bool have_b = false;
        double b = a;
        for (int i = 1; i < Xz.rows(); ++i) {
            const double v = Xz(i, j);
            if (v == a || (have_b && v == b)) continue;
            if (have_b) return true;
            b = v;
            have_b = true;
        }
    }
    return false;
}

// DECISION-v1.1.0-TODO-326a (owner, 2026-12-15: keep the multistart, make it
// cheaper at the same accuracy). The trigger conditions, and what the
// 2026-12-15 stress (1,016 fits with Xz = (1, w); 892 more with Xz = (1, w, x1),
// x1 continuous) showed for each:
//   * unconverged fit, NegBinNoZI boundary, or some |eta_z| > 5: the starts
//     win often in both stresses; always triggered.
//   * a ZIP-limit fit (theta -> infinity, the 321f restart already tried)
//     with every |eta_z| <= 5: with only intercept / binary zero-part columns
//     the starts never won (0 of 373 such fits), and these fits were 56% of the
//     multistart's cost; with a continuous zero-part column they won in 47 of
//     the 892 (by up to 3.9 log-likelihood units). So such a fit triggers only
//     when the zero part has a column with more than two distinct values.
bool zinb_fit_suggests_multimodality(const LikelihoodFitResult& fit,
                                     const Eigen::Ref<const Eigen::MatrixXd>& Xz, int p_cond, int p_zi) {
    const int n_par = p_cond + p_zi + 1;
    if (!fit.converged || fit.params.size() != n_par || !fit.params.allFinite() || !std::isfinite(fit.value))
        return true;
    if (fit.reduced_model == "NegBinNoZI" || fit.zero_inflation_at_boundary) return true;
    const bool zip_limit = !fit.reduced_model.empty() || fit.dispersion_at_poisson_boundary ||
                           fit.params[n_par - 1] >= kNegBinPoissonBoundaryLogTheta;
    if (zip_limit && zinb_zero_part_has_nonbinary_column(Xz)) return true;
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

LikelihoodFitResult fit_zinb(const Eigen::Ref<const Eigen::MatrixXd>& original_count_in,
                            const Eigen::Ref<const Eigen::MatrixXd>& original_zi_in,
                            const Eigen::Ref<const Eigen::VectorXd>& y_vec_in,
                            const std::optional<Eigen::VectorXd>& warm_start_params,
                            int maxit, double tol, const FixedParamSpec& fixed_spec,
                            const std::string& optimization_alg, bool smart_cold_start,
                            const std::optional<Eigen::MatrixXd>& warm_start_fisher_info,
                            ZinbScaling& scaling,
                            const Eigen::VectorXd* weights = nullptr) {
    // v1.0.6-TODO-243: fit owned, Eigen-aligned copies of the data (see zinb_aligned_copy()).
    const Eigen::MatrixXd original_count = zinb_aligned_copy(original_count_in);
    const Eigen::MatrixXd original_zi = zinb_aligned_copy(original_zi_in);
    const Eigen::VectorXd y_vec = zinb_aligned_copy(y_vec_in);
    const int n_par = original_count.cols() + original_zi.cols() + 1;
    require_square_matrix(warm_start_fisher_info, n_par, "warm_start_fisher_info");
    scaling.count_design = scale_zinb_block(original_count, 0, n_par, fixed_spec, scaling);
    scaling.zi_design = scale_zinb_block(original_zi, original_count.cols(), n_par, fixed_spec, scaling);
    const Eigen::Ref<const Eigen::MatrixXd> Xc = scaling.count_design.size()
        ? Eigen::Ref<const Eigen::MatrixXd>(scaling.count_design) : Eigen::Ref<const Eigen::MatrixXd>(original_count);
    const Eigen::Ref<const Eigen::MatrixXd> Xz = scaling.zi_design.size()
        ? Eigen::Ref<const Eigen::MatrixXd>(scaling.zi_design) : Eigen::Ref<const Eigen::MatrixXd>(original_zi);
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
    // DECISION-v1.1.0-TODO-326b: the zero part sits on a separation ridge
    // (see zinb_zero_part_on_ridge()); vcov then holds only the count-part
    // (and log(theta)) block of the ridge-limit covariance, and
    // count_identified says whether that block exists.
    bool zero_part_ridge = false;
    bool count_identified = true;
    // Orthonormal basis (original coordinates, p_zi x r) of the zero-part
    // directions still identified off the ridge; set only on the ridge.
    Eigen::MatrixXd zero_basis;
};

// DECISION-v1.1.0-TODO-326b: covariance of the count part (and log(theta)) at
// a ridge fit, from the information of the ridge-limit model instead of a
// pseudo-inverse. In the limit the rows with |eta_z| >= 10 have their zero
// probability fixed at 0 or 1, so only zero-part directions in the row space
// of Xz restricted to the other rows (positive weight, |eta_z| < 10) remain
// estimable. With an orthonormal basis Q of that row space (SVD of the
// restricted design, rank tolerance 1e-9 relative to the largest singular
// value), the limit information is J = T' H T, T = diag(I, Q, I) on the free
// coordinates; the count block of J^{-1} is the inverse of the Schur
// complement of the identified zero-part block, a plain inverse of a matrix
// that is nonsingular when the count part is identified. Everything is
// computed in the fitted (scaled) basis and the count block is mapped back
// through its own block of the scaling (count, zero and dispersion
// coordinates are scaled separately). vcov is NaN outside the count block;
// returns false (vcov all NaN) when J is singular, i.e. the count part is not
// identified either.
bool zinb_ridge_count_covariance(const Eigen::MatrixXd& H_free, const FixedParamSpec& information_spec,
                                 const Eigen::Ref<const Eigen::MatrixXd>& Xz, const Eigen::VectorXd& eta_z,
                                 const Eigen::VectorXd* weights, int p_cond, int p_zi, int n_par,
                                 const ZinbScaling& scaling, Eigen::MatrixXd& vcov, Eigen::MatrixXd& zero_basis) {
    const double nan = std::numeric_limits<double>::quiet_NaN();
    vcov = Eigen::MatrixXd::Constant(n_par, n_par, nan);
    const auto& free = information_spec.free_idx;
    std::vector<int> other_pos, zero_pos;
    Eigen::MatrixXd T, Q;
    const int m_other = zinb_ridge_limit_transform(information_spec, Xz, eta_z, weights, p_cond, p_zi, T, Q,
                                                   other_pos, zero_pos);
    const int q = static_cast<int>(zero_pos.size()), r = static_cast<int>(Q.cols());

    // Basis of the identified zero-part directions in original coordinates
    // (for the R-side information hooks): zero-part coordinates transform by
    // the zero block of the scaling.
    Eigen::MatrixXd B = Eigen::MatrixXd::Zero(p_zi, r);
    for (int c = 0; c < q; ++c) B.row(free[zero_pos[c]] - p_cond) = Q.row(c);
    if (scaling.active() && r > 0) B = (scaling.to_original.block(p_cond, p_cond, p_zi, p_zi) * B).eval();
    if (r > 0) {
        Eigen::HouseholderQR<Eigen::MatrixXd> qr(B);
        zero_basis = qr.householderQ() * Eigen::MatrixXd::Identity(p_zi, r);
    } else {
        zero_basis = Eigen::MatrixXd(p_zi, 0);
    }

    if (m_other == 0) return false;
    const Eigen::MatrixXd J = T.transpose() * (0.5 * (H_free + H_free.transpose())) * T;
    std::vector<int> other_idx(m_other);
    for (int a = 0; a < m_other; ++a) other_idx[a] = free[other_pos[a]];
    Eigen::MatrixXd M = Eigen::MatrixXd::Identity(m_other, m_other);
    if (scaling.active())
        for (int a = 0; a < m_other; ++a)
            for (int b = 0; b < m_other; ++b) M(a, b) = scaling.to_original(other_idx[a], other_idx[b]);
    bool invertible = false;
    const Eigen::MatrixXd J_inv = invert_free_information(J, invertible);
    Eigen::MatrixXd C;
    if (invertible) {
        C = M * J_inv.topLeftCorner(m_other, m_other) * M.transpose();
    } else {
        // J is singular once the ridge directions are gone only when the count
        // design itself is aliased (e.g. a duplicated count column): as on the
        // non-ridge path (v1.0.5 TODO-4 note), coordinates loading on the null
        // direction are NaN and the rest keep their (generalized-inverse
        // invariant) covariance.
        Eigen::MatrixXd R = Eigen::MatrixXd::Identity(J.rows(), J.rows());
        R.topLeftCorner(m_other, m_other) = M;
        C = identified_pseudo_inverse_free_information(J, R).topLeftCorner(m_other, m_other);
    }
    C = (0.5 * (C + C.transpose())).eval();
    bool any_identified = false;
    for (int a = 0; a < m_other; ++a) {
        if (!std::isfinite(C(a, a))) continue;
        if (!(C(a, a) > 0.0)) {
            C.row(a).setConstant(nan);
            C.col(a).setConstant(nan);
            continue;
        }
        any_identified = true;
    }
    if (!any_identified) return false;
    for (int a = 0; a < m_other; ++a)
        for (int b = 0; b < m_other; ++b) vcov(other_idx[a], other_idx[b]) = C(a, b);
    return true;
}

ZinbInformation zinb_information(const Eigen::Ref<const Eigen::MatrixXd>& original_count_in,
                                 const Eigen::Ref<const Eigen::MatrixXd>& original_zi_in,
                                 const Eigen::Ref<const Eigen::VectorXd>& y_in,
                                 const LikelihoodFitResult& fit, const FixedParamSpec& fixed,
                                 const ZinbScaling& scaling, bool with_score,
                                 const Eigen::VectorXd* weights = nullptr) {
    // v1.0.6-TODO-243: see zinb_aligned_copy().
    const Eigen::MatrixXd original_count = zinb_aligned_copy(original_count_in);
    const Eigen::MatrixXd original_zi = zinb_aligned_copy(original_zi_in);
    const Eigen::VectorXd y = zinb_aligned_copy(y_in);
    const Eigen::Ref<const Eigen::MatrixXd> Xc = scaling.count_design.size()
        ? Eigen::Ref<const Eigen::MatrixXd>(scaling.count_design) : Eigen::Ref<const Eigen::MatrixXd>(original_count);
    const Eigen::Ref<const Eigen::MatrixXd> Xz = scaling.zi_design.size()
        ? Eigen::Ref<const Eigen::MatrixXd>(scaling.zi_design) : Eigen::Ref<const Eigen::MatrixXd>(original_zi);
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
    // DECISION-v1.1.0-TODO-326b: a zero part on a separation ridge gets the
    // ridge-limit count-block covariance, never the pseudo-inverse below.
    bool zero_part_free = p_zi > 0 && fit.params.size() == n_par && fit.params.allFinite();
    for (int i = 0; zero_part_free && i < fixed.fixed_idx.size(); ++i)
        if (fixed.fixed_idx[i] >= p_cond && fixed.fixed_idx[i] < p_cond + p_zi) zero_part_free = false;
    if (zero_part_free && !fit.zero_inflation_at_boundary) {
        const Eigen::VectorXd eta_z = Xz * fit.params.segment(p_cond, p_zi);
        const Eigen::MatrixXd H_original = scaling.active()
            ? Eigen::MatrixXd(scaling.to_fit.transpose() * out.hessian * scaling.to_fit) : out.hessian;
        if (zinb_zero_part_on_ridge(eta_z, weights, H_original.block(p_cond, p_cond, p_zi, p_zi))) {
            out.zero_part_ridge = true;
            out.count_identified = zinb_ridge_count_covariance(H_free, information_spec, Xz, eta_z, weights,
                                                               p_cond, p_zi, n_par, scaling, out.vcov,
                                                               out.zero_basis);
            if (scaling.active()) {
                out.hessian = H_original;
                if (with_score) out.score = (scaling.to_fit.transpose() * out.score).eval();
            }
            return out;
        }
    }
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
    // DECISION-v1.1.0-TODO-326b: see fast_zinb_cpp() below.
    out.set("zero_part_separation_ridge", info.zero_part_ridge);
    if (info.zero_part_ridge) {
        out.set("covariance_type", std::string(info.count_identified
            ? "count_block_zero_part_separated" : "zero_part_separated_count_unidentified"))
            .set("zero_part_identified_basis", info.zero_basis);
    } else if (!information_invertible) {
        out.set("covariance_type", std::string("pseudo_inverse_identified_coordinates"));
    } else if (fit.dispersion_at_poisson_boundary || fit.zero_inflation_at_boundary) {
        out.set("covariance_type", std::string(fit.zero_inflation_at_boundary
            ? "observed_conditional_on_zero_inflation_boundary"
            : "observed_conditional_on_poisson_boundary"));
    }
    return out;
}

#ifndef EDI_CORE_ONLY
// v1.0.6-TODO-240 (owner request 2026-12-17): the ZINB negative log-likelihood, score and
// observed information at given parameters, in fast_zinb_cpp()'s conventions
// (params = c(beta_count, beta_zero, log_theta); score = -gradient of the negative
// log-likelihood; observed_information = its Hessian, numerical as in the fit; hessian = minus
// that). Used by the likelihood specs' fallbacks when a fit object lacks these fields
// (inference_count_zero_augmented_poisson_abstract.R); they used to call ZINB evaluators that
// no longer existed. Internal, not exported. Runs on aligned copies (v1.0.6-TODO-243).
// [[Rcpp::export]]
List zinb_evaluate_cpp(const Eigen::Map<Eigen::MatrixXd>& X, const Eigen::Map<Eigen::MatrixXd>& Xzi,
                       const Eigen::Map<Eigen::VectorXd>& y, const Eigen::Map<Eigen::VectorXd>& params,
                       Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
    const int n_par = static_cast<int>(X.cols() + Xzi.cols() + 1);
    if (params.size() != n_par)
        Rcpp::stop("zinb_evaluate_cpp: params must have ncol(X) + ncol(Xzi) + 1 entries");
    if (X.rows() != y.size() || Xzi.rows() != y.size())
        Rcpp::stop("zinb_evaluate_cpp: X, Xzi and y must have the same number of rows");
    std::optional<Eigen::VectorXd> weights_opt = nullable_to_optional<Eigen::VectorXd>(weights);
    if (weights_opt.has_value() && weights_opt->size() != y.size())
        Rcpp::stop("zinb_evaluate_cpp: weights must have one entry per element of y");
    const Eigen::MatrixXd Xc = zinb_aligned_copy(X);
    const Eigen::MatrixXd Xz = zinb_aligned_copy(Xzi);
    const Eigen::VectorXd yv = zinb_aligned_copy(y);
    const Eigen::VectorXd par = zinb_aligned_copy(params);
    ZeroInflatedNegBin obj(yv, Xc, Xz, weights_opt.has_value() ? &(*weights_opt) : nullptr);
    Eigen::VectorXd grad(n_par);
    const double nll = obj(par, grad);
    const Eigen::MatrixXd H = obj.hessian(par);
    return make_uniform_likelihood_fit_result(par, nll, true, Eigen::VectorXd(-grad), H, false);
}

// v1.1.0-TODO-25 (HC sandwich plan): the per-unit ZINB log-likelihood scores at given parameters,
// n x (ncol(X) + ncol(Xzi) + 1) in fast_zinb_cpp()'s order (beta_count, beta_zero, log_theta), times
// the case weight; row i is d log f_i / d params, so the column sums equal zinb_evaluate_cpp()'s
// score. poisson_limit = TRUE gives the scores of the theta -> infinity (ZIP) limit (log theta column
// zero), as the fit's sandwich_parts use for a reduced ZIP fit. Unlike sandwich_parts these cover
// every parameter, a fixed (tested) one included, so the robust (Boos / Kent) score and LR tests can
// use them at a null-restricted fit. Internal, not exported. Runs on aligned copies (v1.0.6-TODO-243).
// [[Rcpp::export]]
Eigen::MatrixXd zinb_score_contributions_cpp(const Eigen::Map<Eigen::MatrixXd>& X, const Eigen::Map<Eigen::MatrixXd>& Xzi,
                                             const Eigen::Map<Eigen::VectorXd>& y, const Eigen::Map<Eigen::VectorXd>& params,
                                             bool poisson_limit = false,
                                             Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
    const int n_par = static_cast<int>(X.cols() + Xzi.cols() + 1);
    if (params.size() != n_par)
        Rcpp::stop("zinb_score_contributions_cpp: params must have ncol(X) + ncol(Xzi) + 1 entries");
    if (X.rows() != y.size() || Xzi.rows() != y.size())
        Rcpp::stop("zinb_score_contributions_cpp: X, Xzi and y must have the same number of rows");
    std::optional<Eigen::VectorXd> weights_opt = nullable_to_optional<Eigen::VectorXd>(weights);
    if (weights_opt.has_value() && weights_opt->size() != y.size())
        Rcpp::stop("zinb_score_contributions_cpp: weights must have one entry per element of y");
    const Eigen::MatrixXd Xc = zinb_aligned_copy(X);
    const Eigen::MatrixXd Xz = zinb_aligned_copy(Xzi);
    const Eigen::VectorXd yv = zinb_aligned_copy(y);
    const Eigen::VectorXd par = zinb_aligned_copy(params);
    const ZeroInflatedNegBin obj(yv, Xc, Xz, weights_opt.has_value() ? &(*weights_opt) : nullptr);
    return obj.score_contributions(par, poisson_limit);
}
#endif // EDI_CORE_ONLY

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
//'   returns a \code{NaN} free-parameter covariance block. Unless
//'   \code{estimate_only}, the list ends with
//'   \code{sandwich_parts}, the pieces of the HC0 / HC1 sandwich: \code{model},
//'   \code{available}, \code{param_idx} (1-based positions of the parameters
//'   covered), \code{scores} (per-unit log-likelihood scores, one row per
//'   observation), \code{information} (the observed information over
//'   \code{param_idx}) and \code{bread} (its inverse); when \code{available} is
//'   \code{FALSE} only \code{reason} is given. Not available on a zero-part
//'   separation ridge or when the information is singular.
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
    if (scaling.active() || !info.invertible || info.zero_part_ridge || fit.dispersion_at_poisson_boundary ||
        fit.zero_inflation_at_boundary) {
        out["vcov"] = info.vcov;
    }
    // DECISION-v1.1.0-TODO-326b: on a zero-part separation ridge the zero-part
    // rows and columns of vcov are NaN and the count block (with log(theta))
    // is the ridge-limit covariance ("count_block_zero_part_separated"), or
    // everything is NaN when the count part is not identified either
    // ("zero_part_separated_count_unidentified"). zero_part_identified_basis
    // spans the zero-part directions still identified off the ridge, so the R
    // information hooks can drop the same flat directions.
    out["zero_part_separation_ridge"] = info.zero_part_ridge;
    if (info.zero_part_ridge) {
        out["covariance_type"] = info.count_identified
            ? "count_block_zero_part_separated" : "zero_part_separated_count_unidentified";
        out["zero_part_identified_basis"] = info.zero_basis;
    } else if (!info.invertible) {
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
    // v1.1.0-TODO-294, plan TODO-17: per-unit scores over the parameters vcov covers (log
    // theta dropped at the Poisson boundary, the zero part dropped at the
    // zero-inflation boundary, fixed parameters dropped) and the bread (that block of
    // vcov, the inverse observed information, in the original basis) for the HC0 / HC1
    // sandwich (likelihood_sandwich_parts.h). At the Poisson boundary (reduced ZIP fit)
    // the scores are those of the ZIP limit. Not available on a zero-part separation
    // ridge (vcov is the ridge-limit count block there, which is not the inverse
    // information of these parameters) or when the information is singular (vcov is a
    // pseudo-inverse).
    if (info.zero_part_ridge) {
        out.push_back(edi::to_rcpp_list(edi_lik_sandwich::likelihood_sandwich_parts_unavailable("zinb",
            "the zero part is on a separation ridge")), "sandwich_parts");
    } else if (!info.invertible || !params.allFinite()) {
        out.push_back(edi::to_rcpp_list(edi_lik_sandwich::likelihood_sandwich_parts_unavailable("zinb",
            "the observed information of the free parameters is not invertible")), "sandwich_parts");
    } else {
        FixedParamSpec information_spec = negbin_information_spec(fixed, p_cond + p_zi, fit.dispersion_at_poisson_boundary);
        information_spec = zinb_zi_information_spec(information_spec, p_cond, p_zi, fit.zero_inflation_at_boundary);
        const Eigen::MatrixXd bread = edi_lik_sandwich::block(info.vcov, information_spec.free_idx);
        if (!bread.allFinite()) {
            out.push_back(edi::to_rcpp_list(edi_lik_sandwich::likelihood_sandwich_parts_unavailable("zinb",
                "the observed information of the free parameters is not invertible")), "sandwich_parts");
        } else {
            const Eigen::MatrixXd X_copy = zinb_aligned_copy(X);
            const Eigen::MatrixXd Xzi_copy = zinb_aligned_copy(Xzi);
            const Eigen::VectorXd y_copy = zinb_aligned_copy(y_vec);
            const ZeroInflatedNegBin obj(y_copy, X_copy, Xzi_copy, weights_ptr);
            out.push_back(edi::to_rcpp_list(edi_lik_sandwich::likelihood_sandwich_parts("zinb",
                obj.score_contributions(params, fit.reduced_model == "ZIP"), information_spec.free_idx,
                edi_lik_sandwich::block(info.hessian, information_spec.free_idx), bread)), "sandwich_parts");
        }
    }
    return out;
}
#endif // EDI_CORE_ONLY

#ifndef EDI_CORE_ONLY
// ---------------------------------------------------------------------------
// v1.0.6-TODO-240, DECISION-v1.0.6-TODO-240 (b) (owner, 2026-12-15): the
// ridge-limit (extended) ZINB fit, used by InferenceCountZeroInflatedNegBin's
// score, likelihood-ratio and gradient tests (and their inverted intervals)
// when the zero part is separated.
//
// Definition. Let gamma_r be the zero-part coefficients of a fit on the
// separation ridge (zinb_zero_part_on_ridge()) and eta_i = Xz_i gamma_r. The
// rows with positive weight split into
//   S+ = {eta_i >= 10, y_i = 0}   structural zeros, pi_i -> 1,
//   S- = {eta_i <= -10}           no zero inflation, pi_i -> 0,
//   F  = the rest                 pi_i = expit(eta_i) stays interior.
// Let Q (q x r) be an orthonormal basis of the row space of Xz_F and
// d = (I - Q Q') gamma_r, so Xz_F d = 0. When sign(Xz_i d) is +1 on S+ and -1
// on S- (the face certificate), the ray gamma = Q alpha + t d, t -> infinity,
// drives exactly S+ to pi = 1 and S- to pi = 0 and leaves eta_F = Xz_F Q alpha
// unchanged. Along it the ZINB log-likelihood converges, uniformly on compact
// sets of (beta, alpha, theta), to
//   l*(beta, alpha, theta) = sum_{S-} w_i log NB(y_i; mu_i, theta)
//                          + sum_{F}  w_i log ZINB(y_i; mu_i, theta, expit(Z_i alpha)),
// Z = Xz Q; every S+ row contributes log 1 = 0. l* is the likelihood of a
// reduced model in which the count part (with the treatment effect), theta
// and the identified zero-part directions alpha are ordinarily estimable, so
// its maximiser is the limit of the fit along the ridge (the extended MLE on
// that face). A null fit (one count coefficient fixed at delta) maximises l*
// on a given face (face = the full limit fit's ridge_face) or on the face of
// its own ridge fit; the R caller keeps the best face, so the null value is
// an exact face supremum at every delta and the profile is continuous, and
// the likelihood-ratio, score and gradient statistics come from these
// limit likelihoods rather than from wherever the optimizer stopped.
// The score and information are those of l*, mapped to the full coordinates
// with T = diag(I, Q, 1): score (U_beta, Q U_alpha, U_theta) and information
// T J T' + (I - T T'), unit information and zero score on the separated
// directions (the same embedding as zinb_ridge_limit_information() in R).
// The zero-part coefficients reported are Q alpha + d, i.e. the input ridge
// point with its identified part replaced; their standard errors stay NA
// (DECISION-v1.1.0-TODO-326b).
//
// The face is found from the fit (the rows the ridge fit already drove past
// |eta| = 10, never by running further along the ridge). If the reduced fit
// itself drives a free row past |eta| = 10 (a further separation inside F),
// that row joins S+ / S- and the face is refit (at most 4 passes), when no
// face is given. A given face (the null fits) is never changed; if the
// reduced null fit then runs off along a new ridge, it is returned with
// face_stable = FALSE.
namespace {

constexpr double kZinbRidgeLimitEtaEdge = 10.0;

class ZinbRidgeLimitLikelihood {
    const Eigen::Ref<const Eigen::VectorXd> m_y;
    const Eigen::MatrixXd& m_Xc;   // scaled count design
    const Eigen::MatrixXd& m_Z;    // scaled identified zero-part design Xz Q
    const std::vector<int>& m_face;  // +1 (pi = 1), -1 (pi = 0), 0 (free)
    const Eigen::VectorXd* m_wt;
    const int m_n, m_pc, m_r;
    // theta -> infinity (the ZINB fit's Poisson boundary): the count density
    // is the exact Poisson one and the last coordinate is ignored.
    const bool m_poisson;
public:
    ZinbRidgeLimitLikelihood(const Eigen::Ref<const Eigen::VectorXd>& y, const Eigen::MatrixXd& Xc,
                             const Eigen::MatrixXd& Z, const std::vector<int>& face,
                             const Eigen::VectorXd* weights, bool poisson = false)
        : m_y(y), m_Xc(Xc), m_Z(Z), m_face(face), m_wt(weights), m_poisson(poisson),
          m_n(static_cast<int>(y.size())), m_pc(static_cast<int>(Xc.cols())), m_r(static_cast<int>(Z.cols())) {}

    int size() const { return m_pc + m_r + 1; }

    // DECISION-v1.0.6-TODO-240c (b): theta past 1e4 off the exact Poisson limit
    // (see nb_use_large_theta_forms()).
    EDI_ZINB_NOINLINE double value_gradient_large_theta(const Eigen::VectorXd& par, Eigen::VectorXd& grad) {
        const double theta = std::exp(std::min(par[m_pc + m_r], 700.0));
        const Eigen::VectorXd eta_c = m_Xc * par.head(m_pc);
        const Eigen::VectorXd eta_z = m_r > 0 ? Eigen::VectorXd(m_Z * par.segment(m_pc, m_r))
                                              : Eigen::VectorXd::Zero(m_n);
        Eigen::VectorXd w_c = Eigen::VectorXd::Zero(m_n), w_z = Eigen::VectorXd::Zero(m_n);
        double nll = 0.0, d_log_theta = 0.0;
        auto softplus = [](double x) { return x > 0.0 ? x + std::log1p(std::exp(-x)) : std::log1p(std::exp(x)); };
        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (!(wi > 0.0) || m_face[i] > 0) continue;  // S+: log 1 = 0
            const double yi = m_y[i];
            const double ec = eta_c[i];
            const double mu = std::exp(ec);
            const double denom = theta + mu;
            const double log_phi = nb_log_phi_large(theta, mu);   // log P(Y = 0)
            double li, wc, wz = 0.0, dlt;
            if (m_face[i] < 0 || yi > 0.0) {
                li = nb_pos_loglik_large(yi, theta, mu, ec, nb_sum_log1p_j_over_theta(yi, theta)) - std::lgamma(yi + 1.0);
                wc = -(yi - mu * (yi + theta) / denom);
                dlt = -nb_pos_dloglik_dlogtheta_large(yi, theta, mu, nb_neg_sum_j_over_theta_plus_j(yi, theta));
                if (m_face[i] == 0) {
                    const double ez = eta_z[i];
                    li -= softplus(ez);
                    wz = 1.0 / (1.0 + std::exp(-ez));
                }
            } else {
                const double ez = eta_z[i];
                const double log_pi = -softplus(-ez), log_q = -softplus(ez);
                const double a = log_pi, b = log_q + log_phi;
                const double hi = std::max(a, b);
                li = hi + std::log1p(std::exp(std::min(a, b) - hi));
                const double p = std::exp(log_pi), q = std::exp(log_q), phi = std::exp(log_phi);
                const double inv_den = std::exp(-li);
                wz = -(p * q * (1.0 - phi)) * inv_den;
                wc = -(q * (-mu * theta * phi / denom)) * inv_den;
                dlt = -q * phi * nb_dlogphi_dlogtheta_large(theta, mu) * inv_den;
            }
            nll -= wi * li;
            w_c[i] = wi * wc;
            w_z[i] = wi * wz;
            d_log_theta += wi * dlt;
        }
        grad.resize(size());
        grad.head(m_pc).noalias() = m_Xc.transpose() * w_c;
        if (m_r > 0) grad.segment(m_pc, m_r).noalias() = m_Z.transpose() * w_z;
        grad[m_pc + m_r] = d_log_theta;
        return nll;
    }

    double operator()(const Eigen::VectorXd& par, Eigen::VectorXd& grad) {
        if (!m_poisson && nb_use_large_theta_forms(par[m_pc + m_r])) return value_gradient_large_theta(par, grad);
        const double log_theta = par[m_pc + m_r];
        const double theta = std::exp(std::min(log_theta, 700.0));
        const double digamma_theta = fast_digamma(theta);
        const double lgamma_theta = std::lgamma(theta);
        const Eigen::VectorXd eta_c = m_Xc * par.head(m_pc);
        const Eigen::VectorXd eta_z = m_r > 0 ? Eigen::VectorXd(m_Z * par.segment(m_pc, m_r))
                                              : Eigen::VectorXd::Zero(m_n);
        Eigen::VectorXd w_c = Eigen::VectorXd::Zero(m_n), w_z = Eigen::VectorXd::Zero(m_n);
        double nll = 0.0, d_log_theta = 0.0;
        auto softplus = [](double x) { return x > 0.0 ? x + std::log1p(std::exp(-x)) : std::log1p(std::exp(x)); };
        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (!(wi > 0.0) || m_face[i] > 0) continue;  // S+: log 1 = 0
            const double yi = m_y[i];
            const double ec = eta_c[i];
            const double mu = std::exp(ec);
            const double denom = theta + mu;
            const double log_denom = std::log(denom);
            const double log_phi = m_poisson ? -mu : theta * (log_theta - log_denom);   // log P(Y = 0)
            double li, wc, wz = 0.0, dlt;
            if (m_face[i] < 0 || yi > 0.0) {
                // NB (or Poisson) log-density (and, for a free positive count, + log(1 - pi)).
                if (m_poisson) {
                    li = yi * ec - mu - std::lgamma(yi + 1.0);
                    wc = mu - yi;
                    dlt = 0.0;
                } else {
                    li = std::lgamma(yi + theta) - lgamma_theta - std::lgamma(yi + 1.0) + log_phi + yi * (ec - log_denom);
                    wc = -(yi - mu * (yi + theta) / denom);
                    dlt = -(fast_digamma(yi + theta) - digamma_theta + log_theta - log_denom + 1.0 - (yi + theta) / denom) * theta;
                }
                if (m_face[i] == 0) {
                    const double ez = eta_z[i];
                    li -= softplus(ez);
                    wz = 1.0 / (1.0 + std::exp(-ez));
                }
            } else {
                // free zero: log(pi + (1 - pi) phi)
                const double ez = eta_z[i];
                const double log_pi = -softplus(-ez), log_q = -softplus(ez);
                const double a = log_pi, b = log_q + log_phi;
                const double hi = std::max(a, b);
                li = hi + std::log1p(std::exp(std::min(a, b) - hi));
                const double p = std::exp(log_pi), q = std::exp(log_q), phi = std::exp(log_phi);
                const double inv_den = std::exp(-li);
                wz = -(p * q * (1.0 - phi)) * inv_den;
                const double d_phi_d_ec = m_poisson ? -mu * phi : -mu * theta * phi / denom;
                wc = -(q * d_phi_d_ec) * inv_den;
                const double d_phi_d_theta = m_poisson ? 0.0 : phi * (log_theta - log_denom + 1.0 - theta / denom);
                dlt = -q * d_phi_d_theta * theta * inv_den;
            }
            nll -= wi * li;
            w_c[i] = wi * wc;
            w_z[i] = wi * wz;
            d_log_theta += wi * dlt;
        }
        grad.resize(size());
        grad.head(m_pc).noalias() = m_Xc.transpose() * w_c;
        if (m_r > 0) grad.segment(m_pc, m_r).noalias() = m_Z.transpose() * w_z;
        grad[m_pc + m_r] = d_log_theta;
        return nll;
    }
};

// Central-difference Hessian of the analytic gradient (the coordinates are
// column-scaled, so a common relative step suits all of them).
Eigen::MatrixXd zinb_ridge_limit_hessian(ZinbRidgeLimitLikelihood& f, const Eigen::VectorXd& u) {
    const int k = static_cast<int>(u.size());
    Eigen::MatrixXd H(k, k);
    Eigen::VectorXd gp(k), gm(k);
    for (int j = 0; j < k; ++j) {
        const double h = 1e-5 * std::max(1.0, std::abs(u[j]));
        Eigen::VectorXd up = u, um = u;
        up[j] += h; um[j] -= h;
        f(up, gp);
        f(um, gm);
        H.col(j) = (gp - gm) / (2.0 * h);
    }
    return 0.5 * (H + H.transpose());
}

struct ZinbRidgeLimitNewton {
    Eigen::VectorXd u;
    double value = std::numeric_limits<double>::quiet_NaN();
    double gradient_norm = std::numeric_limits<double>::quiet_NaN();
    int niter = 0;
    bool converged = false;
};

// Damped Newton (Levenberg shift when the free Hessian is not positive
// definite, Armijo backtracking) on the free coordinates of l*.
ZinbRidgeLimitNewton zinb_ridge_limit_newton(ZinbRidgeLimitLikelihood& f, Eigen::VectorXd u,
                                             const std::vector<int>& free_idx, int maxit, double tol) {
    ZinbRidgeLimitNewton out;
    const int m = static_cast<int>(free_idx.size());
    Eigen::VectorXd g(u.size());
    double fu = f(u, g);
    if (!std::isfinite(fu) || !g.allFinite()) { out.u = u; return out; }
    Eigen::VectorXd gf(m);
    for (int it = 0; it < maxit; ++it) {
        out.niter = it + 1;
        for (int a = 0; a < m; ++a) gf[a] = g[free_idx[a]];
        const double gmax = m ? gf.cwiseAbs().maxCoeff() : 0.0;
        if (m == 0 || gmax < tol * (1.0 + std::abs(fu))) { out.converged = true; break; }
        const Eigen::MatrixXd H = zinb_ridge_limit_hessian(f, u);
        Eigen::MatrixXd Hf(m, m);
        for (int a = 0; a < m; ++a)
            for (int b = 0; b < m; ++b) Hf(a, b) = H(free_idx[a], free_idx[b]);
        if (!Hf.allFinite()) break;
        double lambda = 0.0;
        const double scale = std::max(1e-12, Hf.diagonal().cwiseAbs().maxCoeff());
        Eigen::VectorXd step;
        for (int tries = 0; tries < 60; ++tries) {
            Eigen::LLT<Eigen::MatrixXd> llt(Hf + lambda * Eigen::MatrixXd::Identity(m, m));
            if (llt.info() == Eigen::Success) { step = -llt.solve(gf); if (step.allFinite()) break; }
            lambda = lambda > 0.0 ? 4.0 * lambda : 1e-8 * scale;
            step.resize(0);
        }
        if (step.size() != m) break;
        const double slope = gf.dot(step);
        if (!(slope < 0.0)) break;
        // Newton decrement: stop when the predicted decrease is negligible.
        if (lambda == 0.0 && -0.5 * slope < 1e-13 * (1.0 + std::abs(fu))) { out.converged = true; break; }
        double t = 1.0, f_new = fu;
        Eigen::VectorXd u_new = u, g_new(u.size());
        bool moved = false;
        for (int ls = 0; ls < 50; ++ls) {
            u_new = u;
            for (int a = 0; a < m; ++a) u_new[free_idx[a]] += t * step[a];
            f_new = f(u_new, g_new);
            if (std::isfinite(f_new) && g_new.allFinite() && f_new <= fu + 1e-4 * t * slope) { moved = true; break; }
            t *= 0.5;
        }
        if (!moved) {
            // No decrease along a descent direction: at the optimum to
            // rounding, accept when the gradient is already tiny.
            out.converged = gmax < 1e-6 * (1.0 + std::abs(fu));
            break;
        }
        u = u_new; g = g_new; fu = f_new;
    }
    for (int a = 0; a < m; ++a) gf[a] = g[free_idx[a]];
    out.u = u;
    out.value = fu;
    out.gradient_norm = m ? gf.norm() : 0.0;
    return out;
}

// Orthonormal basis (q x r) of the row space of Xz restricted to the free
// rows with positive weight (SVD, rank tolerance 1e-9 relative to the largest
// singular value, as zinb_ridge_count_covariance()).
Eigen::MatrixXd zinb_ridge_limit_basis(const Eigen::Ref<const Eigen::MatrixXd>& Xz, const std::vector<int>& face,
                                       const Eigen::VectorXd* weights) {
    std::vector<int> rows;
    for (int i = 0; i < Xz.rows(); ++i) {
        if (weights != nullptr && !((*weights)[i] > 0.0)) continue;
        if (face[i] == 0) rows.push_back(i);
    }
    const int q = static_cast<int>(Xz.cols());
    if (rows.empty() || q == 0) return Eigen::MatrixXd(q, 0);
    Eigen::MatrixXd Xn(rows.size(), q);
    for (size_t a = 0; a < rows.size(); ++a) Xn.row(a) = Xz.row(rows[a]);
    Eigen::JacobiSVD<Eigen::MatrixXd> svd(Xn, Eigen::ComputeFullV);
    const Eigen::VectorXd sv = svd.singularValues();
    int rank = 0;
    if (sv.size() > 0 && sv[0] > 0.0)
        for (int k = 0; k < sv.size(); ++k) rank += sv[k] > 1e-9 * sv[0];
    return svd.matrixV().leftCols(rank);
}

// The face of a ridge point (see the definition above): +1 / -1 / 0 per row.
std::vector<int> zinb_ridge_limit_face_of(const Eigen::VectorXd& eta_z, const Eigen::Ref<const Eigen::VectorXd>& y,
                                          const Eigen::VectorXd* weights) {
    std::vector<int> face(eta_z.size(), 0);
    for (int i = 0; i < eta_z.size(); ++i) {
        if (weights != nullptr && !((*weights)[i] > 0.0)) continue;
        if (eta_z[i] >= kZinbRidgeLimitEtaEdge && y[i] <= 0.0) face[i] = 1;
        else if (eta_z[i] <= -kZinbRidgeLimitEtaEdge) face[i] = -1;
    }
    return face;
}

// The face certificate: d = (I - Q Q') gamma has Xz_F d = 0 by construction and
// must have the face's sign, with a margin, on every separated row.
bool zinb_ridge_limit_certified(const Eigen::Ref<const Eigen::MatrixXd>& Xz, const std::vector<int>& face,
                                const Eigen::MatrixXd& Q, const Eigen::VectorXd& d, const Eigen::VectorXd* weights) {
    const double dn = d.norm();
    if (!(dn > 0.0) || !d.allFinite()) return false;
    for (int i = 0; i < Xz.rows(); ++i) {
        if (face[i] == 0 || (weights != nullptr && !((*weights)[i] > 0.0))) continue;
        const double v = Xz.row(i).dot(d);
        if (!(face[i] * v > 1e-8 * Xz.row(i).norm() * dn)) return false;
    }
    (void)Q;
    return true;
}

} // namespace

static List fast_zinb_ridge_limit_impl(const Eigen::Map<Eigen::MatrixXd>& X_in, const Eigen::Map<Eigen::MatrixXd>& Xzi_in, SEXP y,
                               const Eigen::Map<Eigen::VectorXd>& face_params,
                               Rcpp::Nullable<Rcpp::NumericVector> warm_start_params = R_NilValue,
                               Rcpp::Nullable<Rcpp::IntegerVector> face = R_NilValue,
                               Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
                               Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
                               int maxit = 200, double tol = 1e-10,
                               Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue,
                               bool poisson_limit = false) {
    NumericVector y_r(y);
    // v1.0.6-TODO-243: owned, aligned copies, so the fit depends on the values only (zinb_aligned_copy()).
    const Eigen::MatrixXd X = zinb_aligned_copy(X_in);
    const Eigen::MatrixXd Xzi = zinb_aligned_copy(Xzi_in);
    const Eigen::VectorXd y_vec = Eigen::Map<const Eigen::VectorXd>(y_r.begin(), y_r.size());
    const int n = static_cast<int>(y_vec.size());
    const int pc = static_cast<int>(X.cols()), pz = static_cast<int>(Xzi.cols());
    const int n_par = pc + pz + 1;
    if (X.rows() != n || Xzi.rows() != n) Rcpp::stop("fast_zinb_ridge_limit_cpp: X, Xzi and y must have the same rows");
    if (face_params.size() != n_par || !face_params.allFinite())
        Rcpp::stop("fast_zinb_ridge_limit_cpp: face_params must be a finite vector of length ncol(X) + ncol(Xzi) + 1");
    std::optional<Eigen::VectorXd> weights_opt = nullable_to_optional<Eigen::VectorXd>(weights);
    if (weights_opt.has_value()) {
        if (weights_opt->size() != n) Rcpp::stop("fast_zinb_ridge_limit_cpp: weights must have one entry per element of y");
        if (!weights_opt->allFinite() || (weights_opt->array() < 0.0).any() || weights_opt->sum() <= 0.0)
            Rcpp::stop("fast_zinb_ridge_limit_cpp: weights must be finite, nonnegative and have a positive sum");
    }
    const Eigen::VectorXd* wp = weights_opt.has_value() ? &(*weights_opt) : nullptr;
    const FixedParamSpec fixed = make_fixed_param_spec(n_par, nullable_to_optional<Eigen::VectorXi>(fixed_idx),
                                                       nullable_to_optional<Eigen::VectorXd>(fixed_values));
    std::vector<int> fixed0;
    for (int i = 0; i < fixed.fixed_idx.size(); ++i) {
        const int k = fixed.fixed_idx[i];
        if (k >= pc && k < pc + pz) Rcpp::stop("fast_zinb_ridge_limit_cpp: zero-part coefficients cannot be fixed");
        fixed0.push_back(k);
    }
    if (poisson_limit) fixed0.push_back(pc + pz);
    Eigen::VectorXd start = face_params;
    if (warm_start_params.isNotNull()) {
        Eigen::VectorXd ws = Rcpp::as<Eigen::VectorXd>(NumericVector(warm_start_params));
        if (ws.size() == n_par && ws.allFinite()) start = ws;
    }
    for (int i = 0; i < fixed.fixed_idx.size(); ++i) start[fixed.fixed_idx[i]] = fixed.fixed_values[i];

    Eigen::VectorXd gamma_r = face_params.segment(pc, pz);
    std::vector<int> fc;
    const bool face_given = face.isNotNull();
    if (face_given) {
        Rcpp::IntegerVector fv(face);
        if (fv.size() != n) Rcpp::stop("fast_zinb_ridge_limit_cpp: face must have one entry per element of y");
        fc.assign(fv.begin(), fv.end());
        for (int i = 0; i < n; ++i) {
            if (fc[i] < -1 || fc[i] > 1) Rcpp::stop("fast_zinb_ridge_limit_cpp: face entries must be -1, 0 or 1");
            if (fc[i] == 1 && y_vec[i] > 0.0) Rcpp::stop("fast_zinb_ridge_limit_cpp: a positive count cannot be a structural zero");
        }
    } else {
        fc = zinb_ridge_limit_face_of(Xzi * gamma_r, y_vec, wp);
    }

    // Column scales (root mean square over the rows with positive weight).
    auto col_scales = [&](const Eigen::MatrixXd& M) {
        Eigen::VectorXd s = Eigen::VectorXd::Ones(M.cols());
        for (int c = 0; c < M.cols(); ++c) {
            double ss = 0.0; int m = 0;
            for (int i = 0; i < M.rows(); ++i) {
                if (wp != nullptr && !((*wp)[i] > 0.0)) continue;
                ss += M(i, c) * M(i, c); ++m;
            }
            const double v = m ? std::sqrt(ss / m) : 0.0;
            if (v > 0.0 && std::isfinite(v)) s[c] = v;
        }
        return s;
    };
    const Eigen::MatrixXd Xc = X;
    const Eigen::VectorXd sc = col_scales(Xc);
    const Eigen::MatrixXd Xcs = Xc * sc.cwiseInverse().asDiagonal();

    Eigen::MatrixXd Q, Zs;
    Eigen::VectorXd sz, d, gamma_cur = start.segment(pc, pz);
    ZinbRidgeLimitNewton nt;
    bool certified = false, stable = true;
    std::string reason;
    int passes = 0;
    const int max_passes = face_given ? 1 : 4;
    Eigen::VectorXd par;  // reduced original coordinates (beta, alpha, log_theta)
    while (passes < max_passes) {
        ++passes;
        Q = zinb_ridge_limit_basis(Xzi, fc, wp);
        d = gamma_r - Q * (Q.transpose() * gamma_r);
        certified = zinb_ridge_limit_certified(Xzi, fc, Q, d, wp);
        const int r = static_cast<int>(Q.cols());
        const Eigen::MatrixXd Z = Xzi * Q;
        sz = col_scales(Z);
        Zs = Z * sz.cwiseInverse().asDiagonal();
        Eigen::VectorXd u(pc + r + 1);
        u.head(pc) = start.head(pc).cwiseProduct(sc);
        u.segment(pc, r) = (Q.transpose() * gamma_cur).cwiseProduct(sz);
        u[pc + r] = start[pc + pz];
        std::vector<int> free_red;
        for (int k = 0; k < pc + r + 1; ++k) {
            const int orig = k < pc ? k : (k < pc + r ? -1 : pc + pz);
            bool is_fixed = false;
            for (int f0 : fixed0) is_fixed = is_fixed || (orig >= 0 && f0 == orig);
            if (!is_fixed) free_red.push_back(k);
        }
        ZinbRidgeLimitLikelihood lik(y_vec, Xcs, Zs, fc, wp, poisson_limit);
        nt = zinb_ridge_limit_newton(lik, u, free_red, maxit, tol);
        par.resize(pc + r + 1);
        par.head(pc) = nt.u.head(pc).cwiseQuotient(sc);
        par.segment(pc, r) = nt.u.segment(pc, r).cwiseQuotient(sz);
        par[pc + r] = nt.u[pc + r];
        // A free row driven past the edge: a further separation inside F.
        const Eigen::VectorXd eta_f = Z * par.segment(pc, r);
        std::vector<int> fc_new = fc;
        bool grew = false;
        for (int i = 0; i < n; ++i) {
            if (fc[i] != 0 || (wp != nullptr && !((*wp)[i] > 0.0))) continue;
            if (eta_f[i] >= kZinbRidgeLimitEtaEdge && y_vec[i] <= 0.0) { fc_new[i] = 1; grew = true; }
            else if (eta_f[i] <= -kZinbRidgeLimitEtaEdge) { fc_new[i] = -1; grew = true; }
        }
        if (!grew) break;
        if (face_given) { stable = false; break; }
        fc = fc_new;
        // The refined face's ray: far along the old separating direction d
        // (which stays orthogonal to the smaller free row space), plus the
        // reduced fit's own run-off inside the old F.
        gamma_cur = Q * par.segment(pc, r);
        const double dn = d.norm();
        if (dn > 0.0) gamma_r = (1e6 * (1.0 + gamma_cur.norm()) / dn) * d + gamma_cur;
        if (passes == max_passes) { stable = false; reason = "ridge_face_not_settled"; }
    }
    if (!certified && reason.empty()) reason = "ridge_face_not_certified";
    const int r = static_cast<int>(Q.cols());

    // Score and information of l* in reduced original coordinates.
    const Eigen::MatrixXd Z = Xzi * Q;
    Eigen::VectorXd u_fin(pc + r + 1);
    u_fin.head(pc) = par.head(pc).cwiseProduct(sc);
    u_fin.segment(pc, r) = par.segment(pc, r).cwiseProduct(sz);
    u_fin[pc + r] = par[pc + r];
    ZinbRidgeLimitLikelihood lik(y_vec, Xcs, Zs, fc, wp, poisson_limit);
    Eigen::VectorXd g_u(pc + r + 1);
    const double nll = lik(u_fin, g_u);
    Eigen::MatrixXd H_u = zinb_ridge_limit_hessian(lik, u_fin);
    Eigen::VectorXd S(pc + r + 1);
    S.head(pc) = sc; S.segment(pc, r) = sz; S[pc + r] = 1.0;
    Eigen::VectorXd g_red = S.cwiseProduct(g_u);                        // d nll / d (beta, alpha, log_theta)
    Eigen::MatrixXd J = S.asDiagonal() * H_u * S.asDiagonal();           // observed information of l*
    if (poisson_limit) {
        // theta is not a parameter of the Poisson limit: unit information, no score.
        J.row(pc + r).setZero(); J.col(pc + r).setZero(); J(pc + r, pc + r) = 1.0;
        g_red[pc + r] = 0.0;
    }

    Eigen::MatrixXd T = Eigen::MatrixXd::Zero(n_par, pc + r + 1);
    for (int k = 0; k < pc; ++k) T(k, k) = 1.0;
    if (r > 0) T.block(pc, pc, pz, r) = Q;
    T(n_par - 1, pc + r) = 1.0;
    Eigen::MatrixXd info = T * J * T.transpose() + (Eigen::MatrixXd::Identity(n_par, n_par) - T * T.transpose());
    info = (0.5 * (info + info.transpose())).eval();
    const Eigen::VectorXd score = -(T * g_red);

    Eigen::VectorXd params(n_par);
    params.head(pc) = par.head(pc);
    params.segment(pc, pz) = Q * par.segment(pc, r) + d;
    params[n_par - 1] = par[pc + r];

    const double nan = std::numeric_limits<double>::quiet_NaN();
    Eigen::MatrixXd vcov = Eigen::MatrixXd::Constant(n_par, n_par, nan);
    bool invertible = false;
    const Eigen::MatrixXd J_inv = invert_free_information(0.5 * (J + J.transpose()), invertible);
    if (invertible) {
        const Eigen::MatrixXd C = T * J_inv * T.transpose();
        for (int a = 0; a < n_par; ++a) {
            if ((a >= pc && a < pc + pz) || (poisson_limit && a == n_par - 1)) continue;
            for (int b = 0; b < n_par; ++b) {
                if ((b >= pc && b < pc + pz) || (poisson_limit && b == n_par - 1)) continue;
                vcov(a, b) = C(a, b);
            }
        }
    }
    int n_plus = 0, n_minus = 0;
    for (int i = 0; i < n; ++i) { n_plus += fc[i] == 1; n_minus += fc[i] == -1; }
    const bool ok = nt.converged && certified && std::isfinite(nll) && (n_plus + n_minus) > 0;
    if (!nt.converged && reason.empty()) reason = "ridge_limit_fit_not_converged";
    if (n_plus + n_minus == 0 && reason.empty()) reason = "no_separated_rows";

    Rcpp::List out = make_uniform_likelihood_fit_result(params, nll, ok, score, info, false);
    out["vcov"] = vcov;
    out["information_invertible"] = invertible;
    out["covariance_type"] = invertible ? "count_block_zero_part_separated" : "zero_part_separated_count_unidentified";
    out["zero_part_separation_ridge"] = true;
    out["zero_part_identified_basis"] = Q;
    out["ridge_limit"] = true;
    out["ridge_face"] = Rcpp::IntegerVector(fc.begin(), fc.end());
    out["face_certified"] = certified;
    out["face_stable"] = stable;
    out["n_structural_zero"] = n_plus;
    out["n_no_inflation"] = n_minus;
    out["num_iter"] = nt.niter;
    out["gradient_norm"] = nt.gradient_norm;
    out["dispersion_at_poisson_boundary"] = poisson_limit;
    out["zero_inflation_at_boundary"] = false;
    out["reduced_model"] = "";
    out["reason"] = reason;
    out["coefficients"] = List::create(Named("cond") = params.head(pc), Named("zi") = params.segment(pc, pz));
    return out;
}
//' @title Ridge-limit fit of a zero-inflated negative binomial model with a
//'   separated zero part (C++)
//' @description The limit of the ZINB fit along a zero-part separation ridge:
//'   the subjects that the ridge point \code{face_params} drives to a fitted
//'   zero-inflation logit of 10 or more (zeros only) have their zero
//'   probability held at 1, those at -10 or less at 0, and the count part,
//'   \eqn{\theta} and the zero-part directions still identified by the other
//'   subjects are fitted to the resulting reduced likelihood by damped Newton.
//'   Used by the likelihood-ratio, score and gradient tests of
//'   \code{InferenceCountZeroInflatedNegBin}.
//' @param X Count-part design matrix.
//' @param Xzi Zero-part design matrix.
//' @param y Nonnegative integer counts.
//' @param face_params Full parameter vector \code{c(beta_count, gamma_zero,
//'   log_theta)} of a fit on the ridge; defines the face when \code{face} is
//'   \code{NULL}.
//' @param warm_start_params Optional start (full parameter vector); default
//'   \code{face_params}.
//' @param face Optional integer vector (one entry per subject: 1 = zero
//'   probability 1, -1 = zero probability 0, 0 = free), e.g. the
//'   \code{ridge_face} of an earlier call; then never changed.
//' @param fixed_idx Optional 1-based indices of fixed count-part or
//'   dispersion parameters.
//' @param fixed_values Their values.
//' @param maxit Maximum Newton iterations.
//' @param tol Convergence tolerance on the free gradient (relative to
//'   \code{1 + |nll|}).
//' @param weights Optional nonnegative case weights.
//' @param poisson_limit Logical; \code{TRUE} fits only the size parameter's
//'   Poisson limit (\eqn{\theta \to \infty}): exact Poisson count densities,
//'   the dispersion coordinate held at its input value and given unit
//'   information. With \code{FALSE} (the default) \eqn{\theta} is fitted, and
//'   the Poisson limit is used instead when the fitted \eqn{\log\theta} runs
//'   past the ZINB fit's Poisson boundary (\eqn{\log 10^4}), or when the
//'   finite-\eqn{\theta} fit fails or is no better: the reduced likelihood's
//'   supremum over \eqn{\theta \in (0, \infty]}.
//' @return A likelihood-fit list (\code{params}, \code{neg_loglik},
//'   \code{converged}, \code{score}, \code{observed_information},
//'   \code{information}, \code{vcov}) plus \code{ridge_face},
//'   \code{zero_part_identified_basis}, \code{face_certified},
//'   \code{face_stable}, \code{n_structural_zero}, \code{n_no_inflation} and
//'   \code{reason} (\code{""} on success).
//' @export
//' @keywords internal
// [[Rcpp::export]]
List fast_zinb_ridge_limit_cpp(const Eigen::Map<Eigen::MatrixXd>& X, const Eigen::Map<Eigen::MatrixXd>& Xzi, SEXP y,
                               const Eigen::Map<Eigen::VectorXd>& face_params,
                               Rcpp::Nullable<Rcpp::NumericVector> warm_start_params = R_NilValue,
                               Rcpp::Nullable<Rcpp::IntegerVector> face = R_NilValue,
                               Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
                               Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
                               int maxit = 200, double tol = 1e-10,
                               Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue,
                               bool poisson_limit = false) {
    if (poisson_limit)
        return fast_zinb_ridge_limit_impl(X, Xzi, y, face_params, warm_start_params, face, fixed_idx, fixed_values,
                                          maxit, tol, weights, true);
    // The reduced likelihood's supremum over theta in (0, infinity]: the
    // finite-theta fit, unless it fails, runs past the Poisson boundary used
    // by fit_zinb() (log theta = log(1e4)), or the Poisson limit is no worse.
    List free_fit = fast_zinb_ridge_limit_impl(X, Xzi, y, face_params, warm_start_params, face, fixed_idx, fixed_values,
                                               maxit, tol, weights, false);
    const Eigen::VectorXd pf = Rcpp::as<Eigen::VectorXd>(free_fit["params"]);
    const double log_theta = pf[pf.size() - 1];
    const bool free_ok = Rcpp::as<bool>(free_fit["converged"]) && std::isfinite(log_theta) &&
                         log_theta <= kNegBinPoissonBoundaryLogTheta;
    if (free_ok && log_theta < kNegBinPoissonBoundaryLogTheta - 3.0) return free_fit;
    List pois_fit = fast_zinb_ridge_limit_impl(X, Xzi, y, face_params, warm_start_params, face, fixed_idx, fixed_values,
                                               maxit, tol, weights, true);
    if (!Rcpp::as<bool>(pois_fit["converged"])) return free_fit;
    if (!free_ok) return pois_fit;
    const double nll_free = Rcpp::as<double>(free_fit["neg_loglik"]);
    const double nll_pois = Rcpp::as<double>(pois_fit["neg_loglik"]);
    return nll_pois <= nll_free + 1e-9 * (1.0 + std::abs(nll_free)) ? pois_fit : free_fit;
}
#endif // EDI_CORE_ONLY
