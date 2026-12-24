#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include <RcppEigen.h>
#include <Rmath.h>
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#endif
#include <optional>
#include <string>
#include <limits>
#include <stdexcept>
#include <vector>
#include "glmm_cluster_sandwich_parts.h"

// [[Rcpp::depends(RcppEigen)]]

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

namespace {

// Helper for log-sum-exp trick to compute log(exp(a) + exp(b) - exp(c))
// Used for Clayton Copula logA: log(exp(theta*H1) + exp(theta*H2) - 1)
// where 1 = exp(0).
inline double log_sum_exp_clayton(double a, double b) {
    double m = a;
    if (b > m) m = b;
    if (0.0 > m) m = 0.0;
    // TODO-121 (third batch): for small theta*h the direct form below cancels
    // (e^a + e^b - 1 -> 1 + a + b, error ~1e-16/theta^2 in the loglik, NaN for
    // theta << 1e-4). log1p(expm1(a) + expm1(b)) is exact there. Gated at
    // m <= 1 so fits with larger theta*h keep the original formula (bit-identical);
    // above that threshold the subtraction of 1 loses nothing.
    if (m <= 1.0) {
        const double s = std::expm1(a) + std::expm1(b);
        if (s > -1.0) return std::log1p(s);
    }
    double inner = std::exp(a - m) + std::exp(b - m) - std::exp(-m);
    if (inner <= 0) return m + std::log(std::numeric_limits<double>::min());
    return m + std::log(inner);
}

// Match the upper limit already enforced by .fit_clayton_weibull_aft's R
// fallback.  exp(6) corresponds to Kendall's tau > 0.995 for a Clayton
// copula, so larger values are numerically indistinguishable from the
// comonotone boundary for this fitter.  The lower tail is deliberately left
// open: existing well-converged fixtures can legitimately approach the
// independence boundary with log_theta below -12.
constexpr double CLAYTON_MAX_LOG_THETA = 6.0;

inline double clamp_clayton_log_theta(double log_theta) {
    return std::min(log_theta, CLAYTON_MAX_LOG_THETA);
}

// -----------------------------------------------------------------------------
// Clayton Copula Weibull AFT
// -----------------------------------------------------------------------------

class ClaytonWeibullLikelihood {
private:
    Eigen::Ref<const Eigen::VectorXd> m_y;
    Eigen::Ref<const Eigen::VectorXd> m_dead;
    Eigen::Ref<const Eigen::MatrixXd> m_X;
    Eigen::Ref<const Eigen::MatrixXi> m_pair_idx;
    Eigen::Ref<const Eigen::VectorXi> m_singleton_rows;
    const bool m_has_pairs;
    const bool m_has_singletons;
    const int m_n;
    const int m_p;
    const Eigen::VectorXd m_log_y;
    // v1.1.0-TODO-294 plan TODO-22: per-unit scores (one row per pair, then per singleton), filled by
    // operator() only when set (post-fit; never during optimization).
    Eigen::MatrixXd* m_score_g = nullptr;

public:
    // (n_pairs + n_singletons) x (p + 2) matrix that operator() fills with each unit's log-likelihood
    // score; nullptr turns it off.
    void set_score_capture(Eigen::MatrixXd* score_g) { m_score_g = score_g; }

    ClaytonWeibullLikelihood(const Eigen::Ref<const Eigen::VectorXd>& y, 
                             const Eigen::Ref<const Eigen::VectorXd>& dead, 
                             const Eigen::Ref<const Eigen::MatrixXd>& X,
                             const Eigen::Ref<const Eigen::MatrixXi>& pair_idx,
                             const Eigen::Ref<const Eigen::VectorXi>& singleton_rows) :
        m_y(y), m_dead(dead), m_X(X), m_pair_idx(pair_idx), 
        m_singleton_rows(singleton_rows),
        m_has_pairs(pair_idx.rows() > 0),
        m_has_singletons(singleton_rows.size() > 0),
        m_n(y.size()), m_p(X.cols()),
        m_log_y(y.array().log().matrix()) {}

    double operator()(const Eigen::Ref<const Eigen::VectorXd>& params, Eigen::Ref<Eigen::VectorXd> grad) {
        double log_sigma = params[m_p];
        double log_theta_raw = params[m_p + 1];
        double log_theta = clamp_clayton_log_theta(log_theta_raw);
        double sigma = std::exp(log_sigma);
        double theta = std::exp(log_theta);
        // The objective is flat once the constrained parameter reaches its
        // upper boundary, so d(theta_clamped)/d(log_theta_raw) is zero there.
        // Multiplying by theta unconditionally was the stale-gradient bug that
        // kept LBFGS moving across a flat objective until maxit.
        double d_theta_d_log_theta =
            log_theta_raw < CLAYTON_MAX_LOG_THETA ? theta : 0.0;
        Eigen::VectorXd beta = params.head(m_p);

        Eigen::VectorXd eta = m_X * beta;
        Eigen::VectorXd log_H = (m_log_y - eta) / sigma;
        Eigen::VectorXd H(m_n);
        Eigen::VectorXd log_f(m_n);
        
        for (int i = 0; i < m_n; ++i) {
            double lH = log_H[i];
            if (lH > 700.0) lH = 700.0;
            H[i] = std::exp(lH);
            log_f[i] = lH - log_sigma - m_log_y[i] - H[i];
        }

        double loglik = 0.0;
        grad.setZero();
        
        Eigen::VectorXd d_loglik_d_eta = Eigen::VectorXd::Zero(m_n);
        double d_loglik_d_log_sigma = 0.0;
        double d_loglik_d_log_theta = 0.0;

        const int n_pairs_cap = m_has_pairs ? (int)m_pair_idx.rows() : 0;
        if (m_score_g) m_score_g->setZero(n_pairs_cap + (m_has_singletons ? (int)m_singleton_rows.size() : 0), m_p + 2);
        if (m_has_pairs) {
            for (int k = 0; k < m_pair_idx.rows(); ++k) {
                const double ls_before = d_loglik_d_log_sigma, lt_before = d_loglik_d_log_theta;
                int i1 = m_pair_idx(k, 0);
                int i2 = m_pair_idx(k, 1);
                double h1 = H[i1];
                double h2 = H[i2];
                double d1 = m_dead[i1];
                double d2 = m_dead[i2];
                
                double logA = log_sum_exp_clayton(theta * h1, theta * h2);
                // Numerically stable ratios, used in place of raw A/dA_d_h1/
                // dA_d_h2/dA_d_theta below. The only quantities every branch
                // actually needs are dA_d_h1/A, dA_d_h2/A and dA_d_theta/A
                // (loglik itself only ever uses logA, never A directly) -- so
                // rewriting them this way avoids ever forming A or dA_* as
                // standalone values. That matters because log_sum_exp_clayton
                // keeps logA itself overflow-safe, but the previous code
                // re-exponentiated it (A = std::exp(logA)) and separately
                // formed dA_d_h1/dA_d_h2/dA_d_theta via raw std::exp(theta*h),
                // both of which overflow to Inf once theta is large (e.g.
                // clamped at the CLAYTON_MAX_LOG_THETA boundary, theta =
                // exp(6) ~= 403, with any reasonable h). The flat-gradient
                // fix (d_theta_d_log_theta = 0 in that region) does not save
                // this: NaN * 0 is NaN, not 0, so the Inf-driven NaN still
                // corrupted every gradient component. theta*h1 - logA and
                // theta*h2 - logA are always <= 0 by construction of
                // log_sum_exp_clayton (logA >= max(theta*h1, theta*h2)), so
                // these ratios are always in (0, 1] and never overflow.
                double r1 = std::exp(theta * h1 - logA);
                double r2 = std::exp(theta * h2 - logA);
                double dA_d_h1_over_A = theta * r1;
                double dA_d_h2_over_A = theta * r2;
                double dA_d_theta_over_A = h1 * r1 + h2 * r2;

                if (d1 < 0.5 && d2 < 0.5) { // mask00
                    loglik -= (1.0 / theta) * logA;
                    // d/d_theta (-1/theta * logA) = 1/theta^2 * logA - 1/theta * 1/A * dA_d_theta
                    d_loglik_d_log_theta += (logA / (theta * theta) - dA_d_theta_over_A / theta) * d_theta_d_log_theta;

                    double term1 = -dA_d_h1_over_A / theta; // was d_ll_d_A * dA_d_h1
                    double term2 = -dA_d_h2_over_A / theta; // was d_ll_d_A * dA_d_h2
                    d_loglik_d_eta[i1] += term1 * (-H[i1] / sigma);
                    d_loglik_d_eta[i2] += term2 * (-H[i2] / sigma);
                    d_loglik_d_log_sigma += (term1 * (-H[i1] * log_H[i1]) +
                                             term2 * (-H[i2] * log_H[i2]));
                } else if (d1 > 0.5 && d2 < 0.5) { // mask10
                    loglik += log_f[i1] + (-1.0/theta - 1.0) * logA + (theta + 1.0) * h1;

                    d_loglik_d_log_theta += (logA / (theta * theta) + (-1.0/theta - 1.0) * dA_d_theta_over_A + h1) * d_theta_d_log_theta;

                    double d_ll_d_h1 = (theta + 1.0) + (-1.0/theta - 1.0) * dA_d_h1_over_A;
                    double d_ll_d_h2 = (-1.0/theta - 1.0) * dA_d_h2_over_A;

                    // From log_f[i1]: d/d_eta = (H[i1] - 1)/sigma, d/d_log_sigma = -1 + (H[i1] - 1)*log_H[i1]
                    d_loglik_d_eta[i1] += (H[i1] - 1.0) / sigma + d_ll_d_h1 * (-H[i1] / sigma);
                    d_loglik_d_eta[i2] += d_ll_d_h2 * (-H[i2] / sigma);
                    d_loglik_d_log_sigma += -1.0 + (H[i1] - 1.0) * log_H[i1] +
                                            d_ll_d_h1 * (-H[i1] * log_H[i1]) +
                                            d_ll_d_h2 * (-H[i2] * log_H[i2]);
                } else if (d1 < 0.5 && d2 > 0.5) { // mask01
                    loglik += log_f[i2] + (-1.0/theta - 1.0) * logA + (theta + 1.0) * h2;

                    d_loglik_d_log_theta += (logA / (theta * theta) + (-1.0/theta - 1.0) * dA_d_theta_over_A + h2) * d_theta_d_log_theta;

                    double d_ll_d_h1 = (-1.0/theta - 1.0) * dA_d_h1_over_A;
                    double d_ll_d_h2 = (theta + 1.0) + (-1.0/theta - 1.0) * dA_d_h2_over_A;

                    d_loglik_d_eta[i1] += d_ll_d_h1 * (-H[i1] / sigma);
                    d_loglik_d_eta[i2] += (H[i2] - 1.0) / sigma + d_ll_d_h2 * (-H[i2] / sigma);
                    d_loglik_d_log_sigma += -1.0 + (H[i2] - 1.0) * log_H[i2] +
                                            d_ll_d_h1 * (-H[i1] * log_H[i1]) +
                                            d_ll_d_h2 * (-H[i2] * log_H[i2]);
                } else { // mask11
                    loglik += std::log(theta + 1.0) + log_f[i1] + log_f[i2] + (-1.0/theta - 2.0) * logA + (theta + 1.0) * (h1 + h2);

                    d_loglik_d_log_theta += (1.0/(theta + 1.0) + (1.0/(theta*theta)) * logA + (-1.0/theta - 2.0) * dA_d_theta_over_A + h1 + h2) * d_theta_d_log_theta;

                    double d_ll_d_h1 = (theta + 1.0) + (-1.0/theta - 2.0) * dA_d_h1_over_A;
                    double d_ll_d_h2 = (theta + 1.0) + (-1.0/theta - 2.0) * dA_d_h2_over_A;

                    d_loglik_d_eta[i1] += (H[i1] - 1.0) / sigma + d_ll_d_h1 * (-H[i1] / sigma);
                    d_loglik_d_eta[i2] += (H[i2] - 1.0) / sigma + d_ll_d_h2 * (-H[i2] / sigma);
                    d_loglik_d_log_sigma += -2.0 + (H[i1] - 1.0) * log_H[i1] + (H[i2] - 1.0) * log_H[i2] +
                                            d_ll_d_h1 * (-H[i1] * log_H[i1]) +
                                            d_ll_d_h2 * (-H[i2] * log_H[i2]);
                }
                if (m_score_g) {
                    (*m_score_g)(k, m_p) = d_loglik_d_log_sigma - ls_before;
                    (*m_score_g)(k, m_p + 1) = d_loglik_d_log_theta - lt_before;
                }
            }
        }

        if (m_has_singletons) {
            for (int k = 0; k < m_singleton_rows.size(); ++k) {
                const double ls_before = d_loglik_d_log_sigma;
                int i = m_singleton_rows[k];
                if (m_dead[i] > 0.5) {
                    loglik += log_f[i];
                    d_loglik_d_eta[i] += (H[i] - 1.0) / sigma;
                    d_loglik_d_log_sigma += -1.0 + (H[i] - 1.0) * log_H[i];
                } else {
                    loglik -= H[i];
                    d_loglik_d_eta[i] += H[i] / sigma;
                    d_loglik_d_log_sigma += H[i] * log_H[i];
                }
                if (m_score_g) (*m_score_g)(n_pairs_cap + k, m_p) = d_loglik_d_log_sigma - ls_before;
            }
        }
        if (m_score_g) {
            // A row's eta-derivative comes only from its own unit, so the unit's beta score is the sum
            // of its rows' x_i d loglik / d eta_i.
            for (int k = 0; k < n_pairs_cap; ++k)
                m_score_g->row(k).head(m_p) = d_loglik_d_eta[m_pair_idx(k, 0)] * m_X.row(m_pair_idx(k, 0)) +
                                              d_loglik_d_eta[m_pair_idx(k, 1)] * m_X.row(m_pair_idx(k, 1));
            if (m_has_singletons)
                for (int k = 0; k < m_singleton_rows.size(); ++k)
                    m_score_g->row(n_pairs_cap + k).head(m_p) = d_loglik_d_eta[m_singleton_rows[k]] * m_X.row(m_singleton_rows[k]);
        }

        grad.head(m_p) = - m_X.transpose() * d_loglik_d_eta;
        grad[m_p] = - d_loglik_d_log_sigma;
        grad[m_p + 1] = - d_loglik_d_log_theta;

        return -loglik;
    }
    
    // Closed-form Hessian of the negative log-likelihood. As theta -> 0 the information about log(theta) shrinks like
    // theta^2, below the rounding noise of a differenced score (v1.0.7-TODO-158), so the pair terms are written in
    // forms that do not cancel there. With u_i = theta h_i, L = logA and r_i = exp(u_i - L):
    //   1 - r_1 = r_2 (1 - e^{-u_2}),  1 - r_2 = r_1 (1 - e^{-u_1}),
    //   L = u_1 + u_2 + log(1 - c),    c = (1 - e^{-u_1})(1 - e^{-u_2}).
    // A pair's log-likelihood is sum_i d_i (log h_i - log sigma - log y_i - h_i) + G(h_1, h_2, theta), with
    //   G = -(1/theta + m) L + (theta + 1) sum_i d_i h_i + 1{m = 2} log(1 + theta),  m = d_1 + d_2.
    Eigen::MatrixXd hessian(const Eigen::Ref<const Eigen::VectorXd>& params) {
        const int total_p = params.size();
        const double log_sigma = params[m_p];
        const double sigma = std::exp(log_sigma);
        const double theta = std::exp(clamp_clayton_log_theta(params[m_p + 1]));
        const bool theta_free = params[m_p + 1] < CLAYTON_MAX_LOG_THETA; // flat in log(theta) at the clamp
        const Eigen::VectorXd v = (m_log_y - m_X * params.head(m_p)) / sigma; // log h

        Eigen::VectorXd w_eta = Eigen::VectorXd::Zero(m_n);       // d2 loglik / d eta_i^2
        Eigen::VectorXd w_eta_sigma = Eigen::VectorXd::Zero(m_n); // d2 loglik / d eta_i d log(sigma)
        Eigen::VectorXd w_eta_theta = Eigen::VectorXd::Zero(m_n); // d2 loglik / d eta_i d log(theta)
        Eigen::MatrixXd cross = Eigen::MatrixXd::Zero(m_n, m_p);  // within-pair eta_1, eta_2 terms times X
        double h_ss = 0.0, h_st = 0.0, h_tt = 0.0;

        // Terms of one subject, given the first derivative f of G - sum_i d_i h_i in h_i.
        const auto add_subject = [&](int i, double h, double dead, double f) {
            w_eta[i] += f * h / (sigma * sigma);
            w_eta_sigma[i] += (f * h * (v[i] + 1.0) + dead) / sigma;
            h_ss += f * h * v[i] * (v[i] + 1.0) + dead * v[i];
        };

        if (m_has_pairs) {
            for (int k = 0; k < m_pair_idx.rows(); ++k) {
                const int i1 = m_pair_idx(k, 0), i2 = m_pair_idx(k, 1);
                const double h1 = std::exp(std::min(v[i1], 700.0)), h2 = std::exp(std::min(v[i2], 700.0));
                const double d1 = m_dead[i1] > 0.5 ? 1.0 : 0.0, d2 = m_dead[i2] > 0.5 ? 1.0 : 0.0;
                const double m = d1 + d2;
                const double u1 = theta * h1, u2 = theta * h2;
                const double L = log_sum_exp_clayton(u1, u2);
                const double r1 = std::exp(u1 - L), r2 = std::exp(u2 - L);
                const double e1 = -std::expm1(-u1), e2 = -std::expm1(-u2);
                const double q1 = r2 * e2, q2 = r1 * e1; // 1 - r1, 1 - r2
                const double c = e1 * e2;
                // Two evaluations of the same number; each is accurate to rounding on its side.
                const double log_1mc = c < 0.5 ? std::log1p(-c) : L - u1 - u2;
                const double b = 1.0 + m * theta;

                add_subject(i1, h1, d1, theta * d1 - b * r1);
                add_subject(i2, h2, d2, theta * d2 - b * r2);
                // h_i h_j d2 G / d h_i d h_j
                const double g11 = -b * r1 * (u1 * q1) * h1;
                const double g22 = -b * r2 * (u2 * q2) * h2;
                const double g12 = b * r1 * (u1 * r2) * h2;
                w_eta[i1] += g11 / (sigma * sigma);
                w_eta[i2] += g22 / (sigma * sigma);
                cross.row(i1) += (g12 / (sigma * sigma)) * m_X.row(i2);
                cross.row(i2) += (g12 / (sigma * sigma)) * m_X.row(i1);
                w_eta_sigma[i1] += (g11 * v[i1] + g12 * v[i2]) / sigma;
                w_eta_sigma[i2] += (g12 * v[i1] + g22 * v[i2]) / sigma;
                h_ss += g11 * v[i1] * v[i1] + 2.0 * g12 * v[i1] * v[i2] + g22 * v[i2] * v[i2];

                if (theta_free) {
                    // d r_i / d log(theta)
                    const double r1_t = r1 * (u1 * q1 - u2 * r2);
                    const double r2_t = r2 * (u2 * q2 - u1 * r1);
                    // h_i d2 G / d h_i d log(theta)
                    const double g1t = h1 * (theta * (d1 - m * r1) - b * r1_t);
                    const double g2t = h2 * (theta * (d2 - m * r2) - b * r2_t);
                    w_eta_theta[i1] -= g1t / sigma;
                    w_eta_theta[i2] -= g2t / sigma;
                    h_st -= g1t * v[i1] + g2t * v[i2];
                    // D = u1 r1 + u2 r2 - L and its log(theta) derivative, both of order u1 u2
                    const double D = -(u1 * q1 + u2 * q2 + log_1mc);
                    const double D_t = u1 * r1_t + u2 * r2_t;
                    h_tt += (D - D_t) / theta - m * (u1 * r1 + u2 * r2 + D_t) + d1 * u1 + d2 * u2;
                    if (m > 1.5) h_tt += theta / ((1.0 + theta) * (1.0 + theta));
                }
            }
        }
        if (m_has_singletons) {
            for (int k = 0; k < m_singleton_rows.size(); ++k) {
                const int i = m_singleton_rows[k];
                add_subject(i, std::exp(std::min(v[i], 700.0)), m_dead[i] > 0.5 ? 1.0 : 0.0, -1.0);
            }
        }

        Eigen::MatrixXd H(total_p, total_p);
        cross += w_eta.asDiagonal() * m_X;
        H.topLeftCorner(m_p, m_p) = m_X.transpose() * cross;
        H.col(m_p).head(m_p) = m_X.transpose() * w_eta_sigma;
        H.col(m_p + 1).head(m_p) = m_X.transpose() * w_eta_theta;
        H.row(m_p).head(m_p) = H.col(m_p).head(m_p).transpose();
        H.row(m_p + 1).head(m_p) = H.col(m_p + 1).head(m_p).transpose();
        H(m_p, m_p) = h_ss;
        H(m_p, m_p + 1) = H(m_p + 1, m_p) = h_st;
        H(m_p + 1, m_p + 1) = h_tt;
        H = (-0.5 * (H + H.transpose())).eval();
        return H;
    }
};

// -----------------------------------------------------------------------------
// Dependent Censoring Transformation Regression
// -----------------------------------------------------------------------------

class DepCensTransformLikelihood {
private:
    Eigen::Ref<const Eigen::VectorXd> m_y;
    Eigen::Ref<const Eigen::VectorXd> m_dead;
    Eigen::Ref<const Eigen::MatrixXd> m_X;
    const int m_n;
    const int m_p;
    const Eigen::VectorXd m_log_y;
    mutable Eigen::VectorXd m_d_ll_d_mu_event;
    mutable Eigen::VectorXd m_d_ll_d_mu_cens;

public:
    DepCensTransformLikelihood(const Eigen::Ref<const Eigen::VectorXd>& y,
                               const Eigen::Ref<const Eigen::VectorXd>& dead,
                               const Eigen::Ref<const Eigen::MatrixXd>& X) :
        m_y(y), m_dead(dead), m_X(X), m_n(y.size()), m_p(X.cols()),
        m_log_y(y.array().log().matrix()),
        m_d_ll_d_mu_event(y.size()), m_d_ll_d_mu_cens(y.size()) {}

    double operator()(const Eigen::Ref<const Eigen::VectorXd>& params, Eigen::Ref<Eigen::VectorXd> grad) {
        // params: [beta_event (p), beta_cens (p), log_sigma_event (1), log_sigma_cens (1), atanh_rho (1)]
        Eigen::VectorXd beta_event = params.head(m_p);
        Eigen::VectorXd beta_cens = params.segment(m_p, m_p);
        double log_sigma_event = params[2 * m_p];
        double log_sigma_cens = params[2 * m_p + 1];
        double atanh_rho = params[2 * m_p + 2];
        atanh_rho = std::min(std::max(atanh_rho, -3.0), 3.0);

        double sigma_event = std::exp(log_sigma_event);
        double sigma_cens = std::exp(log_sigma_cens);
        double rho = std::tanh(atanh_rho);
        double one_minus_rho_sq = std::max(1.0 - rho * rho, 1e-12);
        double sd_cond = std::sqrt(one_minus_rho_sq);

        Eigen::VectorXd mu_event = m_X * beta_event;
        Eigen::VectorXd mu_cens = m_X * beta_cens;
        Eigen::VectorXd z_event = (m_log_y - mu_event) / sigma_event;
        Eigen::VectorXd z_cens = (m_log_y - mu_cens) / sigma_cens;

        double loglik = 0.0;
        grad.setZero();

        m_d_ll_d_mu_event.setZero();
        m_d_ll_d_mu_cens.setZero();
        double d_ll_d_log_sigma_event = 0.0;
        double d_ll_d_log_sigma_cens = 0.0;
        double d_ll_d_atanh_rho = 0.0;

        const double omrs_sqrt = std::sqrt(one_minus_rho_sq);
        const double omrs_1p5  = one_minus_rho_sq * omrs_sqrt;

        for (int i = 0; i < m_n; ++i) {
            double ze = z_event[i];
            double zc = z_cens[i];
            double d = m_dead[i];

            double log_f_event = fast_log_dnorm(ze) - log_sigma_event - m_log_y[i];
            double log_f_cens  = fast_log_dnorm(zc) - log_sigma_cens  - m_log_y[i];

            double w_event = (rho * ze - zc) / sd_cond;
            double w_cens  = (rho * zc - ze) / sd_cond;

            double log_S_cond_cens  = fast_log_pnorm(w_event);
            double log_S_cond_event = fast_log_pnorm(w_cens);

            double li = d * (log_f_event + log_S_cond_cens) + (1.0 - d) * (log_f_cens + log_S_cond_event);
            loglik += li;

            // Derivatives — Mills ratio via inline log-pdf minus log-survival
            double mill_event = std::exp(fast_log_dnorm(w_event) - log_S_cond_cens);
            double mill_cens  = std::exp(fast_log_dnorm(w_cens)  - log_S_cond_event);

            // d/d_ze w_event = rho / sd_cond
            // d/d_zc w_event = -1 / sd_cond
            // d/d_rho w_event = (ze * sd_cond - (rho*ze - zc) * (-rho/sd_cond)) / (1-rho^2)
            //                = (ze * (1-rho^2) + rho*(rho*ze - zc)) / (1-rho^2)^(3/2)
            //                = (ze - rho^2*ze + rho^2*ze - rho*zc) / (1-rho^2)^(3/2)
            //                = (ze - rho*zc) / (1-rho^2)^(3/2)
            
            double d_w_event_d_rho = (ze - rho * zc) / omrs_1p5;
            double d_w_cens_d_rho  = (zc - rho * ze) / omrs_1p5;

            if (d > 0.5) {
                // d * log_f_event
                m_d_ll_d_mu_event[i] += ze / sigma_event;
                d_ll_d_log_sigma_event += (ze * ze - 1.0);

                // d * log_S_cond_cens
                m_d_ll_d_mu_event[i] += mill_event * (rho / sd_cond) * (-1.0 / sigma_event);
                m_d_ll_d_mu_cens[i]  += mill_event * (-1.0 / sd_cond) * (-1.0 / sigma_cens);
                d_ll_d_log_sigma_event += mill_event * (rho / sd_cond) * (-ze);
                d_ll_d_log_sigma_cens  += mill_event * (-1.0 / sd_cond) * (-zc);
                d_ll_d_atanh_rho += mill_event * d_w_event_d_rho * one_minus_rho_sq;
            } else {
                // (1-d) * log_f_cens
                m_d_ll_d_mu_cens[i] += zc / sigma_cens;
                d_ll_d_log_sigma_cens += (zc * zc - 1.0);

                // (1-d) * log_S_cond_event
                m_d_ll_d_mu_cens[i]  += mill_cens * (rho / sd_cond) * (-1.0 / sigma_cens);
                m_d_ll_d_mu_event[i] += mill_cens * (-1.0 / sd_cond) * (-1.0 / sigma_event);
                d_ll_d_log_sigma_cens  += mill_cens * (rho / sd_cond) * (-zc);
                d_ll_d_log_sigma_event += mill_cens * (-1.0 / sd_cond) * (-ze);
                d_ll_d_atanh_rho += mill_cens * d_w_cens_d_rho * one_minus_rho_sq;
            }
        }

        grad.head(m_p) = - m_X.transpose() * m_d_ll_d_mu_event;
        grad.segment(m_p, m_p) = - m_X.transpose() * m_d_ll_d_mu_cens;
        grad[2 * m_p] = - d_ll_d_log_sigma_event;
        grad[2 * m_p + 1] = - d_ll_d_log_sigma_cens;
        grad[2 * m_p + 2] = - d_ll_d_atanh_rho;
        // TODO-111 (fourth pass): the objective clamps atanh(rho) to [-3, 3], so
        // it is flat in that coordinate once |params[2p+2]| >= 3. The analytic
        // gradient above was not zeroed there, so LBFGS kept pushing a flat
        // coordinate, threw, and returned NaN (19% of bootstrap-like resamples).
        // Zeroing it also zeroes the matching row/column of the finite-difference
        // hessian() below (it differences this gradient).
        if (std::abs(params[2 * m_p + 2]) >= 3.0) grad[2 * m_p + 2] = 0.0;

        return -loglik;
    }

    Eigen::MatrixXd hessian(const Eigen::Ref<const Eigen::VectorXd>& params) {
        {
            int total_p = params.size();
            Eigen::MatrixXd H(total_p, total_p);
            H.setZero();
            double h = 1e-6;
            Eigen::VectorXd grad_at_params(total_p);
            operator()(params, grad_at_params);

            for (int i = 0; i < total_p; ++i) {
                Eigen::VectorXd p_plus = params;
                p_plus[i] += h;
                Eigen::VectorXd g_plus(total_p);
                operator()(p_plus, g_plus);
                H.col(i) = (g_plus - grad_at_params) / h;
            }
            H = (0.5 * (H + H.transpose())).eval();
            return H;
        }
        const int total_p = params.size();
        const Eigen::VectorXd beta_event = params.head(m_p);
        const Eigen::VectorXd beta_cens = params.segment(m_p, m_p);
        const double log_sigma_event = params[2 * m_p];
        const double log_sigma_cens = params[2 * m_p + 1];
        double atanh_rho = params[2 * m_p + 2];
        atanh_rho = std::min(std::max(atanh_rho, -3.0), 3.0);

        const double sigma_e = std::exp(log_sigma_event);
        const double sigma_c = std::exp(log_sigma_cens);
        const double rho = std::tanh(atanh_rho);
        const double omr2 = std::max(1.0 - rho * rho, 1e-12);
        const double s_cond = std::sqrt(omr2);

        const Eigen::VectorXd mu_e = m_X * beta_event;
        const Eigen::VectorXd mu_c = m_X * beta_cens;
        const Eigen::VectorXd z_e = (m_log_y - mu_e) / sigma_e;
        const Eigen::VectorXd z_c = (m_log_y - mu_c) / sigma_c;

        Eigen::MatrixXd Hess = Eigen::MatrixXd::Zero(total_p, total_p);

        const double omr2_sqrt = std::sqrt(omr2);
        const double omr2_1p5  = omr2 * omr2_sqrt;
        const double omr2_2p5  = omr2 * omr2 * omr2_sqrt;

        for (int i = 0; i < m_n; ++i) {
            const double ze = z_e[i], zc = z_c[i], d = m_dead[i];
            const double w_e = (rho * ze - zc) / s_cond;
            const double w_c = (rho * zc - ze) / s_cond;
            const double log_S_cond_c = fast_log_pnorm(w_e);
            const double log_S_cond_e = fast_log_pnorm(w_c);
            const double mill_e = std::exp(fast_log_dnorm(w_e) - log_S_cond_c);
            const double mill_c = std::exp(fast_log_dnorm(w_c) - log_S_cond_e);

            const double dm_e = -mill_e * (w_e + mill_e);
            const double dm_c = -mill_c * (w_c + mill_c);

            const double d_we_d_ze = rho / s_cond, d_we_d_zc = -1.0 / s_cond;
            const double d_wc_d_zc = rho / s_cond, d_wc_d_ze = -1.0 / s_cond;
            const double d_we_d_rho = (ze - rho * zc) / omr2_1p5;
            const double d_wc_d_rho = (zc - rho * ze) / omr2_1p5;
            const double d_rho_d_ath = omr2;
            const double d2_rho_d_ath2 = -2.0 * rho * omr2;

            const Eigen::VectorXd xi = m_X.row(i).transpose();
            auto add_h = [&](int r, int c, double v) { Hess(r, c) += v; };

            if (d > 0.5) {
                add_h(2*m_p, 2*m_p, -2.0 * ze * ze); 
                for(int j=0; j<m_p; j++) {
                    add_h(j, j, -1.0/(sigma_e*sigma_e) * xi[j] * xi[j]);
                    add_h(j, 2*m_p, -2.0*ze/sigma_e * xi[j]);
                }
                
                const double h_zeze = dm_e * d_we_d_ze * d_we_d_ze;
                const double h_zczc = dm_e * d_we_d_zc * d_we_d_zc;
                const double h_zezc = dm_e * d_we_d_ze * d_we_d_zc;
                const double d2_we_d_ze_d_rho = 1.0 / omr2_1p5;
                const double d2_we_d_zc_d_rho = -rho / omr2_1p5;
                const double d2_we_d_rho2 = (3.0 * rho * ze - (1.0 + 2.0*rho*rho)*zc) / omr2_2p5;

                const double dze_de = -1.0/sigma_e, dze_dls = -ze;
                const double dzc_dc = -1.0/sigma_c, dzc_dlsc = -zc;
                
                for(int j=0; j<m_p; j++) {
                    add_h(j, j, h_zeze * dze_de * dze_de * xi[j] * xi[j]);
                    add_h(m_p+j, m_p+j, h_zczc * dzc_dc * dzc_dc * xi[j] * xi[j]);
                    add_h(j, m_p+j, h_zezc * dze_de * dzc_dc * xi[j] * xi[j]);
                    add_h(j, 2*m_p, (h_zeze*dze_dls + mill_e*d_we_d_ze)*dze_de * xi[j]);
                    add_h(j, 2*m_p+1, h_zezc*dzc_dlsc*dze_de * xi[j]);
                    add_h(m_p+j, 2*m_p, h_zezc*dze_dls*dzc_dc * xi[j]);
                    add_h(m_p+j, 2*m_p+1, (h_zczc*dzc_dlsc + mill_e*d_we_d_zc)*dzc_dc * xi[j]);
                    add_h(j, total_p-1, (dm_e*d_we_d_ze*d_we_d_rho + mill_e*d2_we_d_ze_d_rho)*d_rho_d_ath*dze_de * xi[j]);
                    add_h(m_p+j, total_p-1, (dm_e*d_we_d_zc*d_we_d_rho + mill_e*d2_we_d_zc_d_rho)*d_rho_d_ath*dzc_dc * xi[j]);
                }
                add_h(2*m_p, 2*m_p, h_zeze*dze_dls*dze_dls + mill_e*d_we_d_ze*ze);
                add_h(2*m_p+1, 2*m_p+1, h_zczc*dzc_dlsc*dzc_dlsc + mill_e*d_we_d_zc*zc);
                add_h(2*m_p, 2*m_p+1, h_zezc*dze_dls*dzc_dlsc);
                add_h(2*m_p, total_p-1, (dm_e*d_we_d_ze*d_we_d_rho + mill_e*d2_we_d_ze_d_rho)*d_rho_d_ath*dze_dls);
                add_h(2*m_p+1, total_p-1, (dm_e*d_we_d_zc*d_we_d_rho + mill_e*d2_we_d_zc_d_rho)*d_rho_d_ath*dzc_dlsc);
                add_h(total_p-1, total_p-1, (dm_e*d_we_d_rho*d_we_d_rho + mill_e*d2_we_d_rho2)*d_rho_d_ath*d_rho_d_ath + mill_e*d_we_d_rho*d2_rho_d_ath2);

            } else {
                add_h(2*m_p+1, 2*m_p+1, -2.0 * zc * zc);
                for(int j=0; j<m_p; j++) {
                    add_h(m_p+j, m_p+j, -1.0/(sigma_c*sigma_c) * xi[j] * xi[j]);
                    add_h(m_p+j, 2*m_p+1, -2.0*zc/sigma_c * xi[j]);
                }

                const double d2_wc_d_zc_d_rho = 1.0 / omr2_1p5;
                const double d2_wc_d_ze_d_rho = -rho / omr2_1p5;
                const double d2_wc_d_rho2 = (3.0 * rho * zc - (1.0 + 2.0*rho*rho)*ze) / omr2_2p5;

                const double dze_de = -1.0/sigma_e, dze_dls = -ze;
                const double dzc_dc = -1.0/sigma_c, dzc_dlsc = -zc;
                
                for(int j=0; j<m_p; j++) {
                    add_h(m_p+j, m_p+j, dm_c*d_wc_d_zc*d_wc_d_zc * dzc_dc * dzc_dc * xi[j] * xi[j]);
                    add_h(j, j, dm_c*d_wc_d_ze*d_wc_d_ze * dze_de * dze_de * xi[j] * xi[j]);
                    add_h(j, m_p+j, dm_c*d_wc_d_zc*d_wc_d_ze * dzc_dc * dze_de * xi[j] * xi[j]);
                    add_h(m_p+j, 2*m_p+1, (dm_c*d_wc_d_zc*d_wc_d_zc*dzc_dlsc + mill_c*d_wc_d_zc)*dzc_dc * xi[j]);
                    add_h(m_p+j, 2*m_p, dm_c*d_wc_d_zc*d_wc_d_ze*dze_dls*dzc_dc * xi[j]);
                    add_h(j, 2*m_p+1, dm_c*d_wc_d_zc*d_wc_d_ze*dzc_dlsc*dze_de * xi[j]);
                    add_h(j, 2*m_p, (dm_c*d_wc_d_ze*d_wc_d_ze*dze_dls + mill_c*d_wc_d_ze)*dze_de * xi[j]);
                    add_h(m_p+j, total_p-1, (dm_c*d_wc_d_zc*d_wc_d_rho + mill_c*d2_wc_d_zc_d_rho)*d_rho_d_ath*dzc_dc * xi[j]);
                    add_h(j, total_p-1, (dm_c*d_wc_d_ze*d_wc_d_rho + mill_c*d2_wc_d_ze_d_rho)*d_rho_d_ath*dze_de * xi[j]);
                }
                add_h(2*m_p+1, 2*m_p+1, dm_c*d_wc_d_zc*d_wc_d_zc*dzc_dlsc*dzc_dlsc + mill_c*d_wc_d_zc*zc);
                add_h(2*m_p, 2*m_p, dm_c*d_wc_d_ze*d_wc_d_ze*dze_dls*dze_dls + mill_c*d_wc_d_ze*ze);
                add_h(2*m_p, 2*m_p+1, dm_c*d_wc_d_zc*d_wc_d_ze*dze_dls*dzc_dlsc);
                add_h(2*m_p+1, total_p-1, (dm_c*d_wc_d_zc*d_wc_d_rho + mill_c*d2_wc_d_zc_d_rho)*d_rho_d_ath*dzc_dlsc);
                add_h(2*m_p, total_p-1, (dm_c*d_wc_d_ze*d_wc_d_rho + mill_c*d2_wc_d_ze_d_rho)*d_rho_d_ath*dze_dls);
                add_h(total_p-1, total_p-1, (dm_c*d_wc_d_rho*d_wc_d_rho + mill_c*d2_wc_d_rho2)*d_rho_d_ath*d_rho_d_ath + mill_c*d_wc_d_rho*d2_rho_d_ath2);
            }
        }
        for(int r1=0; r1<total_p; r1++) for(int c1=0; r1>c1; c1++) Hess(r1, c1) = Hess(c1, r1);
        return -Hess;
    }
};

} // namespace

// -----------------------------------------------------------------------------
// R-exposed functions
// -----------------------------------------------------------------------------

#ifndef EDI_CORE_ONLY
// [[Rcpp::export]]
Eigen::VectorXd get_clayton_weibull_aft_score_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, SEXP dead, const Eigen::Map<Eigen::MatrixXi>& pair_idx, const Eigen::Map<Eigen::VectorXi>& singleton_rows, const Eigen::Map<Eigen::VectorXd>& params) {
	NumericVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXd> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    

    

    

    

    

    ClaytonWeibullLikelihood fun(y_vec_coerced, dead_vec_coerced, X, pair_idx, singleton_rows);
    Eigen::VectorXd grad(params.size());
    fun(params, grad);
    return -grad;
}

// [[Rcpp::export]]
Eigen::MatrixXd get_clayton_weibull_aft_hessian_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, SEXP dead, const Eigen::Map<Eigen::MatrixXi>& pair_idx, const Eigen::Map<Eigen::VectorXi>& singleton_rows, const Eigen::Map<Eigen::VectorXd>& params) {
	NumericVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXd> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    

    

    

    

    

    ClaytonWeibullLikelihood fun(y_vec_coerced, dead_vec_coerced, X, pair_idx, singleton_rows);
    return -fun.hessian(params);
}

// Refs: v1.1.0-TODO-294 plan TODO-22
//' Per-Pair Sandwich Parts of the Clayton-Copula (Log-Gamma Frailty) Weibull AFT (C++)
//'
//' The pieces of the pair-clustered (CR0 / CR1) sandwich of the likelihood of
//' \code{fast_clayton_weibull_aft_optim_cpp()} at \code{params}: one score row per matched pair (the
//' pair's bivariate Clayton-copula log-likelihood) and per singleton (its Weibull log-likelihood),
//' written by the kernel's own gradient code; the observed information (the kernel's Hessian, as the fit
//' reports it) and its inverse. log theta (the last parameter) is held at its estimate when it is at the
//' upper clamp (6, where the objective is flat), at or below -5 (the independence boundary), or when the
//' full information is not positive definite.
//'
//' @param X,y,dead,pair_idx,singleton_rows As in \code{fast_clayton_weibull_aft_optim_cpp()}.
//' @param params \code{c(beta, log_sigma, log_theta)}.
//' @return A list as \code{fast_ordinal_clmm_sandwich_parts_cpp()} (\code{model = "clayton_weibull_aft"}),
//'   with \code{cluster_ids} 1..(pairs + singletons) and \code{cluster_source} (1 = pair, row k of
//'   \code{pair_idx}; 2 = singleton, entry k of \code{singleton_rows}).
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List clayton_weibull_aft_cluster_sandwich_parts_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, SEXP dead, const Eigen::Map<Eigen::MatrixXi>& pair_idx, const Eigen::Map<Eigen::VectorXi>& singleton_rows, const Eigen::Map<Eigen::VectorXd>& params) {
	NumericVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXd> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());
	if (params.size() != X.cols() + 2) Rcpp::stop("params must have length ncol(X) + 2");
	if (y_vec_coerced.size() != X.rows() || dead_vec_coerced.size() != X.rows()) Rcpp::stop("X, y and dead must have one entry per row");
	if (pair_idx.rows() > 0 && pair_idx.cols() != 2) Rcpp::stop("pair_idx must have two columns");
	for (int k = 0; k < pair_idx.size(); ++k)
		if (pair_idx.data()[k] < 0 || pair_idx.data()[k] >= X.rows()) Rcpp::stop("pair_idx holds a row index out of range (0-based)");
	for (int k = 0; k < singleton_rows.size(); ++k)
		if (singleton_rows[k] < 0 || singleton_rows[k] >= X.rows()) Rcpp::stop("singleton_rows holds a row index out of range (0-based)");
	ClaytonWeibullLikelihood fun(y_vec_coerced, dead_vec_coerced, X, pair_idx, singleton_rows);
	const Eigen::VectorXd par = params;
	Eigen::MatrixXd score_g;
	Eigen::VectorXd grad(par.size());
	fun.set_score_capture(&score_g);
	fun(par, grad);
	fun.set_score_capture(nullptr);
	const Eigen::MatrixXd H = fun.hessian(par);
	const int n_units = (int)score_g.rows();
	Eigen::VectorXd ids(n_units), source(n_units);
	for (int k = 0; k < n_units; ++k) { ids[k] = k + 1.0; source[k] = k < pair_idx.rows() ? 1.0 : 2.0; }
	const double log_theta = par[par.size() - 1];
	const bool at_boundary = !std::isfinite(log_theta) || log_theta >= CLAYTON_MAX_LOG_THETA ||
		log_theta <= -glmm_sandwich::kVarianceComponentBoundary;
	edi::ResultMap res = glmm_sandwich::cluster_sandwich_parts("clayton_weibull_aft", score_g, H, at_boundary, ids);
	res.set("cluster_source", source);
	return edi::to_rcpp_list(res);
}

// [[Rcpp::export]]
Eigen::VectorXd get_dep_cens_transform_score_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, SEXP dead, const Eigen::Map<Eigen::VectorXd>& params) {
	NumericVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXd> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    

    

    

    DepCensTransformLikelihood fun(y_vec_coerced, dead_vec_coerced, X);
    Eigen::VectorXd grad(params.size());
    fun(params, grad);
    return -grad;
}

// [[Rcpp::export]]
Eigen::MatrixXd get_dep_cens_transform_hessian_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, SEXP dead, const Eigen::Map<Eigen::VectorXd>& params) {
	NumericVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXd> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    

    

    

    DepCensTransformLikelihood fun(y_vec_coerced, dead_vec_coerced, X);
    Eigen::MatrixXd H = -fun.hessian(params);
    Eigen::MatrixXd Hsym = (0.5 * (H + H.transpose())).eval();
    return Hsym;
}
#endif // EDI_CORE_ONLY

// Portable core for the Clayton Copula Weibull AFT fit. pair_idx (k x 2,
// 0-based row indices into X/y/dead for matched pairs) and singleton_rows
// (0-based row indices for unpaired reservoir subjects) mirror the R
// export's contract exactly -- no group_id collapsing happens here, matching
// the original SEXP-based signature's raw index-array inputs.
edi::ResultMap fast_clayton_weibull_aft_optim_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXd>& dead,
    const Eigen::Ref<const Eigen::MatrixXi>& pair_idx,
    const Eigen::Ref<const Eigen::VectorXi>& singleton_rows,
    const Eigen::Ref<const Eigen::VectorXd>& warm_start_params,
    bool estimate_only = false,
    int maxit = 2000,
    double reltol = 1e-9,
    std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
    std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
    std::string optimization_alg = "lbfgs",
    std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt
) {
    const Eigen::Index expected_params = X.cols() + 2;
    if (warm_start_params.size() != expected_params) {
        throw std::invalid_argument("warm_start_params must have length ncol(X) + 2");
    }
    require_square_matrix(warm_start_fisher_info, expected_params, "warm_start_fisher_info");
    ClaytonWeibullLikelihood fun(y, dead, X, pair_idx, singleton_rows);
    Eigen::VectorXd params = warm_start_params;
    FixedParamSpec fixed_spec = make_fixed_param_spec(params.size(), fixed_idx, fixed_values);
    params = apply_fixed_values(params, fixed_spec);

    Eigen::MatrixXd H_start;
    const Eigen::MatrixXd* h_ptr = nullptr;
    if (warm_start_fisher_info.has_value()) {
        H_start = *warm_start_fisher_info;
        h_ptr = &H_start;
    }

    const auto failed_fit = [&](const std::string& reason) {
        const Eigen::VectorXd p_fixed = apply_fixed_values(params, fixed_spec);
        double last_val = std::numeric_limits<double>::quiet_NaN();
        try {
            Eigen::VectorXd g(p_fixed.size());
            last_val = fun(p_fixed, g);
        } catch (...) {}
        return edi::ResultMap()
            .set("converged", false).set("hit_iteration_cap", false).set("error", reason)
            .set("par", p_fixed).set("params", p_fixed).set("b", p_fixed)
            .set("value", last_val).set("neg_loglik", last_val).set("neg_ll", last_val);
    };
    LikelihoodFitResult fit;
    try {
        fit = optimize_fixed_likelihood(fun, params, fixed_spec, maxit, reltol, optimization_alg, "lbfgs", 0, h_ptr);
    } catch (const std::exception& e) {
        return failed_fit(e.what());
    } catch (...) {
        return failed_fit("unknown");
    }
    params = fit.params;
    const int log_theta_idx = X.cols() + 1;
    const bool log_theta_at_upper_bound =
        params[log_theta_idx] >= CLAYTON_MAX_LOG_THETA;
    params[log_theta_idx] = clamp_clayton_log_theta(params[log_theta_idx]);
    fit.params = params;

    edi::ResultMap out;
    out.set("par", params)
       .set("params", params)
       .set("b", params)
       .set("value", fit.value)
       .set("neg_loglik", fit.value)
       .set("neg_ll", fit.value)
       .set("loglik", std::isfinite(fit.value) ? -fit.value : std::numeric_limits<double>::quiet_NaN())
       .set("niter", fit.niter)
       .set("hit_iteration_cap", fit.hit_iteration_cap)
       .set("gradient_norm", fit.gradient_norm)
       .set("min_eigenvalue_information", fit.min_eigenvalue_information)
       .set("log_theta_at_upper_bound", log_theta_at_upper_bound)
       .set("converged", fit.converged);

    if (estimate_only) {
        return out;
    }

    Eigen::MatrixXd observed_information = fun.hessian(params);
    Eigen::VectorXd score(params.size());
    fun(params, score);
    score = -score;
    Eigen::MatrixXd vcov = covariance_from_information(observed_information);
    Eigen::MatrixXd neg_observed_information = -observed_information;
    out.set("score", score)
       .set("observed_information", observed_information)
       .set("information", observed_information)
       .set("information_type", std::string("observed"))
       .set("hessian", neg_observed_information)
       .set("fisher_information", observed_information)
       .set("vcov", vcov);

    return out;
}

// Boundary handling of the dependent-censoring fit (DECISION-v1.0.7-TODO-280, after
// DECISION-v1.1.0-TODO-325). The shared optimizer calls a fit converged only where the information
// is positive definite, which cannot happen at two limits of this likelihood:
//  - atanh(rho) on the clamp [-3, 3], past which the objective is flat in it. It is then held at
//    the clamp, and only if the likelihood does not improve on moving back inside (KKT);
//  - a direction of beta_cens alone that runs to infinity (e.g. every censored subject is in one
//    arm: the other arm's censoring mean grows without bound). It is held where it stopped.
// Every other direction must pass the shared rule: positive curvature and a Newton decrement of at
// most the convergence tolerance. Curvature is judged on the information scaled to unit diagonal.
struct DepCensBoundaryFit {
    bool rho_at_boundary = false;
    bool censoring_effect_unbounded = false;
    Eigen::MatrixXd vcov; // inverse information over the directions not held (0 for the held ones)
};

inline bool dep_cens_finish_at_boundary(DepCensTransformLikelihood& fun,
                                        const FixedParamSpec& fixed_spec,
                                        int p,
                                        const Eigen::VectorXd& start,
                                        LikelihoodFitResult& fit,
                                        DepCensBoundaryFit& boundary) {
    const double ctol = edi_sanitize_convergence_tol(kEdiDefaultConvergenceTol);
    const double plateau_tol = edi_decrement_plateau_tol(ctol);
    const double kClamp = 3.0, kFlat = 1e-6, kFlatLoading = 1e-2, kFlatGain = 1e-6;
    const int total = 2 * p + 3, rho = total - 1;
    Eigen::VectorXd x = (fit.params.size() == total && fit.params.allFinite()) ? fit.params : start;
    bool rho_free = false;
    for (int k = 0; k < fixed_spec.free_idx.size(); ++k) rho_free = rho_free || fixed_spec.free_idx[k] == rho;
    if (!x.allFinite()) return false;
    bool hold_rho = false;
    auto clamp_rho = [&](Eigen::VectorXd& v) {
        if (rho_free && std::abs(v[rho]) >= kClamp - 1e-8) { v[rho] = v[rho] > 0 ? kClamp : -kClamp; return true; }
        return false;
    };
    hold_rho = clamp_rho(x);
    Eigen::VectorXd g(total);
    double value = fun(x, g);
    if (!std::isfinite(value) || !g.allFinite()) return false;

    int releases = 0;
    for (int it = 0; it < 200; ++it) {
        edi_check_R_user_interrupt_every(it);
        std::vector<int> idx;
        for (int k = 0; k < fixed_spec.free_idx.size(); ++k)
            if (!(hold_rho && fixed_spec.free_idx[k] == rho)) idx.push_back(fixed_spec.free_idx[k]);
        const int m = (int)idx.size();
        if (m == 0) return false;
        const Eigen::VectorXi free = Eigen::Map<const Eigen::VectorXi>(idx.data(), m);
        const Eigen::MatrixXd H = subset_matrix(fun.hessian(x), free, free);
        const Eigen::VectorXd gf = subset_vector(g, free);
        if (!H.allFinite()) return false;
        Eigen::VectorXd d(m);
        const double dmax = H.diagonal().cwiseAbs().maxCoeff();
        if (!(dmax > 0.0)) return false;
        for (int k = 0; k < m; ++k) d[k] = 1.0 / std::sqrt(std::max(std::abs(H(k, k)), 1e-12 * dmax));
        const Eigen::MatrixXd Hs = d.asDiagonal() * H * d.asDiagonal();
        Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(Hs);
        if (es.info() != Eigen::Success) return false;
        const Eigen::VectorXd gu = es.eigenvectors().transpose() * d.cwiseProduct(gf);

        // Newton step and decrement over the directions with curvature; flat ones must be beta_cens only.
        Eigen::VectorXd su = Eigen::VectorXd::Zero(m), inv = Eigen::VectorXd::Zero(m);
        double lambda2 = 0.0;
        bool maximum = true, any_flat = false;
        for (int k = 0; k < m; ++k) {
            const double ev = es.eigenvalues()[k];
            if (std::abs(ev) <= kFlat) {
                double outside = 0.0;
                for (int r = 0; r < m; ++r)
                    if (idx[r] < p || idx[r] >= 2 * p) outside += std::pow(es.eigenvectors()(r, k), 2);
                if (std::sqrt(outside) > kFlatLoading) { maximum = false; continue; }
                any_flat = true;
                // Moving one unit further along it must gain nothing that matters.
                Eigen::VectorXd dir = d.cwiseProduct(es.eigenvectors().col(k));
                dir /= dir.cwiseAbs().maxCoeff();
                Eigen::VectorXd cand = x, gc(total);
                for (int r = 0; r < m; ++r) cand[idx[r]] -= (gf.dot(dir) > 0.0 ? 1.0 : -1.0) * dir[r];
                const double vc = fun(cand, gc);
                if (!(std::isfinite(vc) && value - vc <= kFlatGain)) {
                    maximum = false;
                    if (std::isfinite(vc) && gc.allFinite() && vc < value) { su[k] = (gu[k] > 0.0 ? 1.0 : -1.0); }
                }
                continue;
            }
            if (ev < 0.0) maximum = false;
            su[k] = gu[k] / std::abs(ev);
            inv[k] = 1.0 / std::abs(ev);
            lambda2 += gu[k] * gu[k] / std::abs(ev);
        }
        const double lambda = std::sqrt(std::max(lambda2, 0.0));
        const Eigen::VectorXd step = d.cwiseProduct(es.eigenvectors() * su);

        bool accepted = false;
        if (!(maximum && lambda <= ctol)) {
            for (double t = 1.0; t > 1e-6; t *= 0.5) {
                Eigen::VectorXd cand = x, gc(total);
                for (int r = 0; r < m; ++r) cand[idx[r]] -= t * step[r];
                const bool now_held = clamp_rho(cand) || hold_rho;
                const double vc = fun(cand, gc);
                if (!std::isfinite(vc) || !gc.allFinite() || !(vc < value)) continue;
                x = cand; value = vc; g = gc; hold_rho = now_held; accepted = true;
                break;
            }
            if (accepted) { ++fit.niter; continue; }
            // Rounding floor: the shared rule's plateau allowance.
            if (!(maximum && lambda <= plateau_tol)) return false;
        }

        if (hold_rho) {
            // KKT: just inside the clamp the objective must fall toward the clamp.
            const double side = x[rho] > 0 ? 1.0 : -1.0;
            Eigen::VectorXd inside = x, gi(total);
            inside[rho] = side * (kClamp - 1e-6);
            fun(inside, gi);
            if (!gi.allFinite()) return false;
            if (side * gi[rho] > 0.0) {
                if (++releases > 2) return false;
                bool moved = false;
                for (double t = 0.5; t > 1e-6; t *= 0.5) {
                    Eigen::VectorXd cand = x, gc(total);
                    cand[rho] = side * (kClamp - t);
                    const double vc = fun(cand, gc);
                    if (std::isfinite(vc) && gc.allFinite() && vc < value) { x = cand; value = vc; g = gc; moved = true; break; }
                }
                // An inward slope with no measurable gain is the clamp up to rounding.
                if (moved) { hold_rho = false; continue; }
            }
        }

        fit.params = x;
        fit.value = value;
        fit.gradient_norm = gf.norm();
        fit.converged = true;
        fit.hit_iteration_cap = false;
        fit.newton_decrement = lambda;
        fit.decrement_plateau = lambda > ctol;
        boundary.rho_at_boundary = hold_rho;
        boundary.censoring_effect_unbounded = any_flat;
        boundary.vcov = Eigen::MatrixXd::Zero(total, total);
        const Eigen::MatrixXd B = d.asDiagonal() * es.eigenvectors();
        const Eigen::MatrixXd V = B * inv.asDiagonal() * B.transpose();
        for (int r = 0; r < m; ++r)
            for (int c = 0; c < m; ++c) boundary.vcov(idx[r], idx[c]) = V(r, c);
        return true;
    }
    return false;
}

// Portable core for the Dependent Censoring Transformation Regression fit.
edi::ResultMap fast_dep_cens_transform_optim_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXd>& dead,
    std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
    bool smart_cold_start = true,
    bool estimate_only = false,
    int maxit = 2000,
    double reltol = 1e-9,
    std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
    std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
    std::string optimization_alg = "lbfgs",
    std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt
) {
    int p = (int)X.cols();
    int total = 2 * p + 3;
    require_length(warm_start_params, total, "warm_start_params");
    require_square_matrix(warm_start_fisher_info, total, "warm_start_fisher_info");
    Eigen::VectorXd params(total);
    if (warm_start_params.has_value()) {
        params = *warm_start_params;
    } else if (smart_cold_start) {
        params.setZero();
        Eigen::VectorXd log_y = (y.array() + 1e-8).log().matrix();
        Eigen::VectorXd b_ols = safe_ols_solve(X, log_y);
        params.head(p) = b_ols; // beta_event
        params.segment(p, p) = b_ols; // beta_cens
        params[2 * p] = 0.0; // log_sigma_event
        params[2 * p + 1] = 0.0; // log_sigma_cens
        params[2 * p + 2] = 0.0; // atanh_rho
    } else {
        params.setZero();
    }

    DepCensTransformLikelihood fun(y, dead, X);
    FixedParamSpec fixed_spec = make_fixed_param_spec(total, fixed_idx, fixed_values);
    params = apply_fixed_values(params, fixed_spec);

    Eigen::MatrixXd H_start;
    const Eigen::MatrixXd* h_ptr = nullptr;
    if (warm_start_fisher_info.has_value()) {
        H_start = *warm_start_fisher_info;
        h_ptr = &H_start;
    }

    LikelihoodFitResult fit;
    try {
        fit = optimize_fixed_likelihood(fun, params, fixed_spec, maxit, reltol, optimization_alg, "lbfgs", 0, h_ptr);
    } catch (const std::exception& e) {
        return edi::ResultMap().set("converged", false).set("hit_iteration_cap", false).set("error", std::string(e.what()));
    } catch (...) {
        return edi::ResultMap().set("converged", false).set("hit_iteration_cap", false).set("error", std::string("unknown"));
    }
    DepCensBoundaryFit boundary;
    const bool at_boundary = !fit.converged && dep_cens_finish_at_boundary(fun, fixed_spec, p, params, fit, boundary);
    params = fit.params;

    edi::ResultMap out;
    out.set("par", params)
       .set("params", params)
       .set("b", params)
       .set("value", fit.value)
       .set("neg_loglik", fit.value)
       .set("neg_ll", fit.value)
       .set("loglik", std::isfinite(fit.value) ? -fit.value : std::numeric_limits<double>::quiet_NaN())
       .set("niter", fit.niter)
       .set("hit_iteration_cap", fit.hit_iteration_cap)
       .set("gradient_norm", fit.gradient_norm)
       .set("min_eigenvalue_information", fit.min_eigenvalue_information)
       .set("converged", fit.converged)
       .set("rho_at_boundary", boundary.rho_at_boundary)
       .set("censoring_effect_unbounded", boundary.censoring_effect_unbounded);

    if (estimate_only) {
        return out;
    }

    Eigen::MatrixXd observed_information = fun.hessian(params);
    Eigen::VectorXd score(params.size());
    fun(params, score);
    score = -score;
    // At a boundary: conditional on the held directions (see dep_cens_finish_at_boundary()).
    Eigen::MatrixXd vcov = at_boundary ? boundary.vcov : covariance_from_information(observed_information);
    Eigen::MatrixXd neg_observed_information = -observed_information;
    out.set("score", score)
       .set("observed_information", observed_information)
       .set("information", observed_information)
       .set("information_type", std::string("observed"))
       .set("hessian", neg_observed_information)
       .set("fisher_information", observed_information)
       .set("vcov", vcov);

    return out;
}

// -----------------------------------------------------------------------------
// Dependent-censoring unbounded-likelihood pre-check and OLS start
// -----------------------------------------------------------------------------
// v1.0.7-TODO-252 (DECISION (b)) check, moved from R (svd + stats::optim BFGS) to C++ under v1.1.0-TODO-321.
// For status s in {0 (censoring model), 1 (event model)}: the likelihood has no maximum when (i) X fits the
// log-times of the rows with status s exactly and (ii) some coefficient vector doing so puts every other row's
// log-time on or below that model's line, X_other beta >= log y_other. Proof and an example (Sleuth3::ex0431)
// are in InferenceSurvivalDepCensTransformRegr's R code. Returns 0 (no verdict), 1 (status 0 fits exactly:
// "dep_cens_censoring_times_fit_exactly") or 2 (status 1: "dep_cens_event_times_fit_exactly").

namespace {

// Squared hinge f(z) = sum(max(0, s - M z)^2): convex and 0 exactly when M z >= s is feasible.
class DepCensSquaredHingeObjective {
    const Eigen::MatrixXd& m_M;
    const Eigen::VectorXd& m_s;

public:
    DepCensSquaredHingeObjective(const Eigen::MatrixXd& M, const Eigen::VectorXd& s) : m_M(M), m_s(s) {}

    double operator()(const Eigen::VectorXd& z, Eigen::VectorXd& grad) {
        const Eigen::VectorXd h = (m_s - m_M * z).cwiseMax(0.0);
        grad.noalias() = -2.0 * (m_M.transpose() * h);
        return h.squaredNorm();
    }

    double value(const Eigen::VectorXd& z) const {
        return (m_s - m_M * z).cwiseMax(0.0).squaredNorm();
    }

    // Generalized Hessian 2 M_S' M_S over the active rows S = {i : s_i - (M z)_i > 0}.
    Eigen::MatrixXd hessian(const Eigen::VectorXd& z) {
        const Eigen::VectorXd r = m_s - m_M * z;
        Eigen::MatrixXd H = Eigen::MatrixXd::Zero(m_M.cols(), m_M.cols());
        for (Eigen::Index i = 0; i < r.size(); ++i) {
            if (r[i] > 0.0) H.noalias() += m_M.row(i).transpose() * m_M.row(i);
        }
        return 2.0 * H;
    }
};

// Finite Newton polish of the squared hinge (Mangasarian 2002): on the current active set the objective is the
// quadratic ||M_S z - s_S||^2, so the Newton step is its minimum-norm least-squares step; backtracking keeps the
// descent. A piecewise quadratic is minimized exactly in finitely many such steps. L-BFGS's relative-decrease
// stop is absolute once f < 1 (max(|f|, 1) in LBFGSpp), so near a zero minimum it can stop with residual
// violations near sqrt(f); stats::optim's reltol (relative to |f|) kept going. The polish closes that gap.
inline Eigen::VectorXd dep_cens_squared_hinge_polish(const DepCensSquaredHingeObjective& obj,
                                                     const Eigen::MatrixXd& M,
                                                     const Eigen::VectorXd& s,
                                                     Eigen::VectorXd z,
                                                     int max_steps) {
    double f = obj.value(z);
    for (int it = 0; it < max_steps && std::isfinite(f) && f > 0.0; ++it) {
        const Eigen::VectorXd r = s - M * z;
        std::vector<Eigen::Index> active;
        for (Eigen::Index i = 0; i < r.size(); ++i) if (r[i] > 0.0) active.push_back(i);
        if (active.empty()) break;
        Eigen::MatrixXd M_S(static_cast<Eigen::Index>(active.size()), M.cols());
        Eigen::VectorXd r_S(static_cast<Eigen::Index>(active.size()));
        for (std::size_t k = 0; k < active.size(); ++k) {
            M_S.row(static_cast<Eigen::Index>(k)) = M.row(active[k]);
            r_S[static_cast<Eigen::Index>(k)] = r[active[k]];
        }
        const Eigen::VectorXd dz = Eigen::CompleteOrthogonalDecomposition<Eigen::MatrixXd>(M_S).solve(r_S);
        if (!dz.allFinite()) break;
        bool accepted = false;
        for (double t = 1.0; t > 1e-12; t *= 0.5) {
            const Eigen::VectorXd cand = z + t * dz;
            const double f_c = obj.value(cand);
            if (std::isfinite(f_c) && f_c < f) {
                z = cand;
                f = f_c;
                accepted = true;
                break;
            }
        }
        if (!accepted) break;
    }
    return z;
}

} // namespace

inline int dep_cens_unbounded_likelihood_code_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                                       const Eigen::Ref<const Eigen::VectorXd>& y,
                                                       const Eigen::Ref<const Eigen::VectorXd>& dead) {
    const Eigen::Index n = X.rows();
    const Eigen::Index p = X.cols();
    if (y.size() != n || dead.size() != n) {
        throw std::invalid_argument("dep_cens_unbounded_likelihood_code: X, y and dead must have matching rows");
    }
    const Eigen::VectorXd log_y = y.array().log().matrix();
    if (!log_y.allFinite() || !X.allFinite()) return 0;
    constexpr double eps = std::numeric_limits<double>::epsilon();
    for (int status = 0; status <= 1; ++status) {
        std::vector<Eigen::Index> rows, other;
        for (Eigen::Index i = 0; i < n; ++i) {
            if (dead[i] == static_cast<double>(status)) rows.push_back(i); else other.push_back(i);
        }
        if (rows.empty() || p == 0) continue;
        const Eigen::Index n_s = static_cast<Eigen::Index>(rows.size());
        Eigen::MatrixXd X_s(n_s, p);
        Eigen::VectorXd b_s(n_s);
        for (Eigen::Index k = 0; k < n_s; ++k) {
            X_s.row(k) = X.row(rows[k]);
            b_s[k] = log_y[rows[k]];
        }
        // Same rank rule as the R code: d > max(dim) * eps * max(d) * 1e3.
        Eigen::JacobiSVD<Eigen::MatrixXd> svd(X_s, Eigen::ComputeFullV);
        const Eigen::VectorXd& d = svd.singularValues();
        const double d_max = d.size() ? std::max(d.maxCoeff(), 0.0) : 0.0;
        const double rank_tol = static_cast<double>(std::max(n_s, p)) * eps * d_max * 1e3;
        Eigen::Index r = 0;
        for (Eigen::Index k = 0; k < d.size(); ++k) if (d[k] > rank_tol) ++r;
        if (r == 0) continue;
        const Eigen::MatrixXd& V = svd.matrixV();
        const Eigen::MatrixXd V_r = V.leftCols(r);
        // Minimum-norm least-squares fit: beta0 = V_r diag(1 / d^2) V_r' X_s' b_s.
        const Eigen::VectorXd Xtb = X_s.transpose() * b_s;
        const Eigen::VectorXd proj = (V_r.transpose() * Xtb).cwiseQuotient(d.head(r).cwiseAbs2());
        const Eigen::VectorXd beta0 = V_r * proj;
        const Eigen::VectorXd resid = b_s - X_s * beta0;
        const double b_scale = std::max(1.0, b_s.cwiseAbs().maxCoeff());
        if (!resid.allFinite() || resid.cwiseAbs().maxCoeff() > 1e-8 * b_scale) continue;
        const int code = status + 1;
        if (other.empty()) return code;
        const Eigen::Index n_o = static_cast<Eigen::Index>(other.size());
        Eigen::MatrixXd A(n_o, p);
        Eigen::VectorXd b(n_o);
        for (Eigen::Index k = 0; k < n_o; ++k) {
            A.row(k) = X.row(other[k]);
            b[k] = log_y[other[k]];
        }
        const double tol = 1e-7 * std::max(1.0, b.cwiseAbs().maxCoeff());
        const Eigen::VectorXd slack0 = b - A * beta0;
        if (r == p) {
            if ((slack0.array() <= tol).all()) return code;
            continue;
        }
        // Feasibility of A (beta0 + N z) >= b over z, N the null-space basis of X_s.
        Eigen::MatrixXd AN = A * V.rightCols(p - r);
        // A row of A that lies in the row space of X_s has A_i N = 0 exactly, but the product carries rounding
        // of order eps * |A_i| (N has orthonormal columns). Left in, the minimum-norm Newton step of the polish
        // divides by it and "satisfies" that row with a huge z (a roundoff artifact, not feasibility; BFGS in
        // the R version never moved along such a direction because its gradient is ~1e-17). Zero entries below
        // the rounding level, using the same 1e3 * max(dim) * eps factor as the rank rule.
        for (Eigen::Index i = 0; i < AN.rows(); ++i) {
            const double cut = static_cast<double>(std::max(n_s, p)) * eps * 1e3 * A.row(i).cwiseAbs().maxCoeff();
            for (Eigen::Index j = 0; j < AN.cols(); ++j) if (std::abs(AN(i, j)) <= cut) AN(i, j) = 0.0;
        }
        DepCensSquaredHingeObjective obj(AN, slack0);
        Eigen::VectorXd z = Eigen::VectorXd::Zero(p - r);
        try {
            const FixedParamSpec no_fixed = make_fixed_param_spec(p - r, std::nullopt, std::nullopt);
            LikelihoodFitResult fit = optimize_fixed_likelihood(obj, z, no_fixed, 2000, 1e-16, "lbfgs", "lbfgs");
            if (fit.params.size() == z.size() && fit.params.allFinite() && obj.value(fit.params) <= obj.value(z)) {
                z = fit.params;
            }
#ifndef EDI_CORE_ONLY
        } catch (Rcpp::internal::InterruptedException&) {
            throw;
#endif
        } catch (...) {
            // L-BFGS failed (e.g. a line-search failure on a kink): the polish below starts from z = 0.
        }
        z = dep_cens_squared_hinge_polish(obj, AN, slack0, z, 200);
        if (((slack0 - AN * z).array() <= tol).all()) return code;
    }
    return 0;
}

// OLS start on log(y) for the dep-cens retry ladder and multistart, replacing stats::lm.fit(X, log(y)). Like
// lm.fit (LINPACK dqrdc2, tol = 1e-7) a column is aliased when its norm after projecting out the earlier kept
// columns is below 1e-7 times its own norm; lm.fit returns NA for aliased columns and the R caller then falls
// back to a zero start, so any aliased column (or a non-finite log(y) / X, where lm.fit errors) returns all NA.
// Otherwise a Householder QR solve, as in lm.fit.
inline Eigen::VectorXd dep_cens_log_time_ols_start_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                                            const Eigen::Ref<const Eigen::VectorXd>& y) {
    const Eigen::Index n = X.rows();
    const Eigen::Index p = X.cols();
    const Eigen::VectorXd na = Eigen::VectorXd::Constant(p, std::numeric_limits<double>::quiet_NaN());
    if (y.size() != n) throw std::invalid_argument("dep_cens_log_time_ols_start: X and y must have matching rows");
    const Eigen::VectorXd log_y = y.array().log().matrix();
    if (p == 0 || n < p || !log_y.allFinite() || !X.allFinite()) return na;
    Eigen::MatrixXd Q(n, p);
    Eigen::Index kept = 0;
    for (Eigen::Index j = 0; j < p; ++j) {
        const double norm_j = X.col(j).norm();
        Eigen::VectorXd v = X.col(j);
        for (int pass = 0; pass < 2; ++pass) {
            if (kept > 0) v.noalias() -= Q.leftCols(kept) * (Q.leftCols(kept).transpose() * v);
        }
        const double res_norm = v.norm();
        if (!(norm_j > 0.0) || res_norm < 1e-7 * norm_j) return na;
        Q.col(kept++) = v / res_norm;
    }
    const Eigen::VectorXd beta = Eigen::HouseholderQR<Eigen::MatrixXd>(X).solve(log_y);
    return beta.allFinite() ? beta : na;
}

#ifndef EDI_CORE_ONLY
// [[Rcpp::export]]
List fast_clayton_weibull_aft_optim_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, SEXP dead, const Eigen::Map<Eigen::MatrixXi>& pair_idx, const Eigen::Map<Eigen::VectorXi>& singleton_rows, const Eigen::Map<Eigen::VectorXd>& warm_start_params, bool estimate_only = false, int maxit = 2000, double reltol = 1e-9, Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue, std::string optimization_alg = "lbfgs", Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue) {
	NumericVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXd> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    

    

    

    

    

    edi::ResultMap out = fast_clayton_weibull_aft_optim_internal(
        X, y_vec_coerced, dead_vec_coerced, pair_idx, singleton_rows, warm_start_params,
        estimate_only, maxit, reltol,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values),
        optimization_alg,
        nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info));
    return edi::to_rcpp_list(out);
}

// [[Rcpp::export]]
List fast_dep_cens_transform_optim_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, SEXP dead, Rcpp::Nullable<Rcpp::NumericVector> warm_start_params = R_NilValue, bool smart_cold_start = true, bool estimate_only = false, int maxit = 2000, double reltol = 1e-9, Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue, std::string optimization_alg = "lbfgs", Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue) {
	NumericVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXd> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    

    

    edi::ResultMap out = fast_dep_cens_transform_optim_internal(
        X, y_vec_coerced, dead_vec_coerced,
        nullable_to_optional<Eigen::VectorXd>(warm_start_params),
        smart_cold_start, estimate_only, maxit, reltol,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values),
        optimization_alg,
        nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info));
    return edi::to_rcpp_list(out);
}

// [[Rcpp::export]]
int dep_cens_unbounded_likelihood_code_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, SEXP dead) {
    NumericVector y_r(y); Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    NumericVector dead_r(dead); Eigen::Map<const Eigen::VectorXd> dead_vec(dead_r.begin(), dead_r.size());
    return dep_cens_unbounded_likelihood_code_internal(X, y_vec, dead_vec);
}

// [[Rcpp::export]]
Eigen::VectorXd dep_cens_log_time_ols_start_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y) {
    NumericVector y_r(y); Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    return dep_cens_log_time_ols_start_internal(X, y_vec);
}
#endif // EDI_CORE_ONLY
