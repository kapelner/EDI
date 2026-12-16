#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#include <Rmath.h>
#endif
#include <stdexcept>
#include "likelihood_sandwich_parts.h"

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

namespace {

// Helper for log1pexp(x) = log(1 + exp(x))
double log1pexp(double x) {
    if (x > 0) return x + std::log1p(std::exp(-x));
    return std::log1p(std::exp(x));
}

class ZeroAugmentedPoisson {
private:
    const Eigen::Ref<const Eigen::VectorXd> m_y;
    const Eigen::Ref<const Eigen::MatrixXd> m_X;
    const Eigen::Ref<const Eigen::MatrixXd> m_Xzi;
    const int m_n;
    const int m_p_cond;
    const int m_p_zi;
    const bool m_is_hurdle;
    // v1.1.0-TODO-321: optional case weights (nullptr = unit weights). Each row's
    // log-likelihood, score and Hessian contribution is multiplied by its weight
    // (glmmTMB's `weights =` convention); zero-weight rows are skipped.
    const Eigen::VectorXd* m_wt;
    // Preallocated scratch vectors — avoid heap allocation on every operator() call.
    // operator() is non-const so no mutable needed; optimizer holds functor by non-const ref.
    Eigen::VectorXd m_eta_cond, m_eta_zi, m_w_cond, m_w_zi;

public:
    ZeroAugmentedPoisson(const Eigen::Ref<const Eigen::VectorXd>& y,
                         const Eigen::Ref<const Eigen::MatrixXd>& X,
                         const Eigen::Ref<const Eigen::MatrixXd>& Xzi,
                         bool is_hurdle,
                         const Eigen::VectorXd* weights = nullptr) :
        m_y(y), m_X(X), m_Xzi(Xzi), m_n(X.rows()),
        m_p_cond(X.cols()), m_p_zi(Xzi.cols()), m_is_hurdle(is_hurdle),
        m_wt((weights != nullptr && weights->size() == X.rows()) ? weights : nullptr),
        m_eta_cond(m_n), m_eta_zi(m_n), m_w_cond(m_n), m_w_zi(m_n) {}

    double operator()(const Eigen::VectorXd& params, Eigen::VectorXd& grad) {
        m_eta_cond.noalias() = m_X   * params.head(m_p_cond);
        m_eta_zi.noalias()   = m_Xzi * params.tail(m_p_zi);

        double neg_ll = 0.0;
        m_w_cond.setZero();
        m_w_zi.setZero();

        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (wi == 0.0) continue;
            const double neg_ll_before = neg_ll;
            const double eta_c = std::min(m_eta_cond[i], 700.0);
            const double eta_z = std::max(std::min(m_eta_zi[i], 700.0), -700.0);
            const double lam   = std::exp(eta_c);
            // Compute exp(-eta_z) once; reuse for sigmoid AND log1pexp to save one exp() per obs.
            const double en    = std::exp(-eta_z);
            const double p     = 1.0 / (1.0 + en);
            // log1pexp(eta_z) via the stable identity that reuses en:
            //   eta_z > 0: eta_z + log1p(exp(-eta_z))  [exp(-eta_z) < 1]
            //   eta_z <= 0: log1p(1/exp(-eta_z))        [1/exp(-eta_z) < 1]
            const double lse   = (eta_z > 0.0)
                ? eta_z + std::log1p(en)
                : std::log1p(1.0 / en);

            if (m_is_hurdle) {
                if (m_y[i] == 0) {
                    neg_ll -= std::log(std::max(p, 1e-15));
                    m_w_zi[i] = -(1.0 - p);
                } else {
                    const double eml = std::exp(-lam);
                    const double log1m_eml = (lam > 0.6931471805599453)
                        ? std::log1p(-eml)
                        : std::log(-std::expm1(-lam));
                    neg_ll -= (-lse + m_y[i] * eta_c - lam - log1m_eml);
                    m_w_zi[i]   = p;
                    m_w_cond[i] = -(m_y[i] - lam / (1.0 - eml));
                }
            } else {
                if (m_y[i] == 0) {
                    const double eml       = std::exp(-lam);
                    const double prob_zero = p + (1.0 - p) * eml;
                    neg_ll -= std::log(std::max(prob_zero, 1e-15));
                    const double inv_pz = 1.0 / prob_zero;
                    m_w_zi[i]   = -(p * (1.0 - p) * (1.0 - eml)) * inv_pz;
                    m_w_cond[i] =  (1.0 - p) * lam * eml * inv_pz;
                } else {
                    neg_ll -= (-lse + m_y[i] * eta_c - lam);
                    m_w_zi[i]   = p;
                    m_w_cond[i] = -(m_y[i] - lam);
                }
            }
            if (wi != 1.0) {
                neg_ll = neg_ll_before + wi * (neg_ll - neg_ll_before);
                m_w_zi[i]   *= wi;
                m_w_cond[i] *= wi;
            }
        }

        grad.resize(m_p_cond + m_p_zi);
        grad.head(m_p_cond).noalias() = m_X.transpose()   * m_w_cond;
        grad.tail(m_p_zi).noalias()   = m_Xzi.transpose() * m_w_zi;

        return neg_ll;
    }

    Eigen::MatrixXd hessian(const Eigen::VectorXd& params) {
        int total_p = m_p_cond + m_p_zi;
        Eigen::MatrixXd H = Eigen::MatrixXd::Zero(total_p, total_p);
        m_eta_cond.noalias() = m_X   * params.head(m_p_cond);
        m_eta_zi.noalias()   = m_Xzi * params.tail(m_p_zi);
        const double* eta_cond = m_eta_cond.data();
        const double* eta_zi = m_eta_zi.data();

        double* H_data = H.data();
        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (wi == 0.0) continue;
            double eta_c = std::min(eta_cond[i], 700.0);
            double lambda = std::exp(eta_c);
            double eta_z = std::max(std::min(eta_zi[i], 700.0), -700.0);
            double pi = 1.0 / (1.0 + std::exp(-eta_z));
            double pi_prime = pi * (1.0 - pi);
            const double* xci = m_X.data() + i;    // xci[j * m_n] == X(i,j)
            const double* xzi = m_Xzi.data() + i;  // xzi[j * m_n] == Xzi(i,j)

            const auto add_diagonal_blocks = [&](double h_cc, double h_zz) {
                h_cc *= wi;
                h_zz *= wi;
                // cond-cond block (upper triangle)
                for (int c = 0; c < m_p_cond; ++c) {
                    const double s = h_cc * xci[c * m_n];
                    for (int r = 0; r <= c; ++r)
                        H_data[r + c * total_p] += s * xci[r * m_n];
                }
                // zi-zi block (upper triangle)
                for (int c = 0; c < m_p_zi; ++c) {
                    const double s = h_zz * xzi[c * m_n];
                    for (int r = 0; r <= c; ++r)
                        H_data[(m_p_cond + r) + (m_p_cond + c) * total_p] += s * xzi[r * m_n];
                }
            };

            if (m_is_hurdle) {
                // zi-zi block (upper triangle): rows/cols m_p_cond..total_p-1
                for (int c = 0; c < m_p_zi; ++c) {
                    const double s = wi * pi_prime * xzi[c * m_n];
                    for (int r = 0; r <= c; ++r)
                        H_data[(m_p_cond + r) + (m_p_cond + c) * total_p] += s * xzi[r * m_n];
                }
                if (m_y[i] > 0) {
                    double exp_ml = std::exp(-lambda);
                    double denom = std::max(1.0 - exp_ml, 1e-15);
                    double h_cond = wi * lambda * (denom - lambda * exp_ml) / (denom * denom);
                    // cond-cond block (upper triangle): rows/cols 0..m_p_cond-1
                    for (int c = 0; c < m_p_cond; ++c) {
                        const double s = h_cond * xci[c * m_n];
                        for (int r = 0; r <= c; ++r)
                            H_data[r + c * total_p] += s * xci[r * m_n];
                    }
                }
            } else {
                if (m_y[i] == 0) {
                    double r = std::exp(-lambda);
                    double q = std::max(pi + (1.0 - pi) * r, 1e-15);
                    double pi_second = pi_prime * (1.0 - 2.0 * pi);
                    double q_z = pi_prime * (1.0 - r);
                    double q_zz = pi_second * (1.0 - r);
                    double q_c = -(1.0 - pi) * lambda * r;
                    double q_cc = (1.0 - pi) * r * (lambda * lambda - lambda);
                    double q_zc = pi_prime * lambda * r;

                    double h_cc = q_c * q_c / (q * q) - q_cc / q;
                    double h_zz = q_z * q_z / (q * q) - q_zz / q;
                    double h_cz = q_c * q_z / (q * q) - q_zc / q;

                    add_diagonal_blocks(h_cc, h_zz);
                    // cond-zi cross block (full, not symmetric)
                    for (int c = 0; c < m_p_zi; ++c)
                        for (int r = 0; r < m_p_cond; ++r)
                            H_data[r + (m_p_cond + c) * total_p] += wi * h_cz * xci[r * m_n] * xzi[c * m_n];
                } else {
                    add_diagonal_blocks(lambda, pi_prime);
                }
            }
        }
        // Reflect upper triangle to lower (handles cond-cond, zi-zi, and cond-zi/zi-cond blocks)
        for (int c = 0; c < total_p; ++c)
            for (int r = 0; r < c; ++r)
                H_data[c + r * total_p] = H_data[r + c * total_p];
        return H;
    }

    Eigen::MatrixXd expected_hessian(const Eigen::VectorXd& params) {
        int total_p = m_p_cond + m_p_zi;
        Eigen::MatrixXd H = Eigen::MatrixXd::Zero(total_p, total_p);
        m_eta_cond.noalias() = m_X   * params.head(m_p_cond);
        m_eta_zi.noalias()   = m_Xzi * params.tail(m_p_zi);
        const double* eta_cond = m_eta_cond.data();
        const double* eta_zi = m_eta_zi.data();

        double* H_data = H.data();
        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (wi == 0.0) continue;
            double eta_c = std::min(eta_cond[i], 700.0);
            double lambda = std::exp(eta_c);
            double eta_z = std::max(std::min(eta_zi[i], 700.0), -700.0);
            double pi = 1.0 / (1.0 + std::exp(-eta_z));
            double pi_prime = pi * (1.0 - pi);
            const double* xci = m_X.data() + i;
            const double* xzi = m_Xzi.data() + i;

            if (m_is_hurdle) {
                for (int c = 0; c < m_p_zi; ++c) {
                    const double s = wi * pi_prime * xzi[c * m_n];
                    for (int r = 0; r <= c; ++r)
                        H_data[(m_p_cond + r) + (m_p_cond + c) * total_p] += s * xzi[r * m_n];
                }

                double exp_ml = std::exp(-lambda);
                double denom = std::max(1.0 - exp_ml, 1e-15);
                double h_cond = lambda * (denom - lambda * exp_ml) / (denom * denom);
                double p_positive = 1.0 - pi;
                for (int c = 0; c < m_p_cond; ++c) {
                    const double s = wi * p_positive * h_cond * xci[c * m_n];
                    for (int r = 0; r <= c; ++r)
                        H_data[r + c * total_p] += s * xci[r * m_n];
                }
            } else {
                double r0 = std::exp(-lambda);
                double q0 = std::max(pi + (1.0 - pi) * r0, 1e-15);
                double p_positive = (1.0 - pi) * (1.0 - r0);
                double pi_second = pi_prime * (1.0 - 2.0 * pi);
                double q_z = pi_prime * (1.0 - r0);
                double q_zz = pi_second * (1.0 - r0);
                double q_c = -(1.0 - pi) * lambda * r0;
                double q_cc = (1.0 - pi) * r0 * (lambda * lambda - lambda);
                double q_zc = pi_prime * lambda * r0;

                double h0_cc = q_c * q_c / (q0 * q0) - q_cc / q0;
                double h0_zz = q_z * q_z / (q0 * q0) - q_zz / q0;
                double h0_cz = q_c * q_z / (q0 * q0) - q_zc / q0;

                double h_cc = wi * (q0 * h0_cc + p_positive * lambda);
                double h_zz = wi * (q0 * h0_zz + p_positive * pi_prime);
                double h_cz = wi * (q0 * h0_cz);

                for (int c = 0; c < m_p_cond; ++c) {
                    const double s = h_cc * xci[c * m_n];
                    for (int rr = 0; rr <= c; ++rr)
                        H_data[rr + c * total_p] += s * xci[rr * m_n];
                }
                for (int c = 0; c < m_p_zi; ++c) {
                    const double s = h_zz * xzi[c * m_n];
                    for (int rr = 0; rr <= c; ++rr)
                        H_data[(m_p_cond + rr) + (m_p_cond + c) * total_p] += s * xzi[rr * m_n];
                }
                for (int c = 0; c < m_p_zi; ++c)
                    for (int rr = 0; rr < m_p_cond; ++rr)
                        H_data[rr + (m_p_cond + c) * total_p] += h_cz * xci[rr * m_n] * xzi[c * m_n];
            }
        }
        for (int c = 0; c < total_p; ++c)
            for (int r = 0; r < c; ++r)
                H_data[c + r * total_p] = H_data[r + c * total_p];
        return H;
    }
};

} // namespace

// v1.1.0-TODO-321: case-weighted fit (weights == nullptr is the unweighted fit). The
// unweighted fast_zap_internal below keeps its signature (the Python binding declares it).
LikelihoodFitResult fast_zap_weighted_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                      const Eigen::Ref<const Eigen::VectorXd>& y,
                                      const Eigen::Ref<const Eigen::MatrixXd>& Xzi,
                                      bool is_hurdle,
                                      const Eigen::VectorXd* weights,
                                      std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
                                      bool smart_cold_start = true,
                                      int maxit = 1000,
                                      double tol = 1e-8,
                                      std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
                                      std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
                                      std::string optimization_alg = "lbfgs",
                                      std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt,
                                      double convergence_tol = kEdiDefaultConvergenceTol) {
    int total_p = X.cols() + Xzi.cols();
    Eigen::VectorXd params(total_p);
    if (warm_start_params.has_value()) {
        if (warm_start_params->size() != total_p)
            throw std::invalid_argument("warm_start_params must have length ncol(X) + ncol(Xzi)");
        if (!warm_start_params->allFinite())
            throw std::invalid_argument("warm_start_params must contain only finite values");
        params = *warm_start_params;
    } else if (smart_cold_start) {
        params = edi_opt::zap_smart_cold_start(X, Xzi, y);
    } else {
        params.setZero();
        double mean_y = y.mean();
        if (mean_y > 0) params[0] = std::log(mean_y);
    }
    FixedParamSpec fixed_spec = make_fixed_param_spec(total_p, fixed_idx, fixed_values);

    ZeroAugmentedPoisson fun(y, X, Xzi, is_hurdle, weights);
    Eigen::MatrixXd H_start;
    const Eigen::MatrixXd* h_ptr = nullptr;
    if (warm_start_fisher_info.has_value()) {
        H_start = *warm_start_fisher_info;
        if (H_start.rows() != total_p || H_start.cols() != total_p)
            throw std::invalid_argument("warm_start_fisher_info must be square with ncol(X) + ncol(Xzi) rows");
        if (!H_start.allFinite())
            throw std::invalid_argument("warm_start_fisher_info must contain only finite values");
        h_ptr = &H_start;
    }

    // DECISION-v1.1.0-TODO-325: converged iff the gradient in SE units is <= convergence_tol.
    return optimize_fixed_likelihood(fun, params, fixed_spec, maxit, tol, optimization_alg, "lbfgs", 0, h_ptr,
                                     convergence_tol);
}

LikelihoodFitResult fast_zap_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                      const Eigen::Ref<const Eigen::VectorXd>& y,
                                      const Eigen::Ref<const Eigen::MatrixXd>& Xzi,
                                      bool is_hurdle,
                                      std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
                                      bool smart_cold_start = true,
                                      int maxit = 1000,
                                      double tol = 1e-8,
                                      std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
                                      std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
                                      std::string optimization_alg = "lbfgs",
                                      std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt) {
    return fast_zap_weighted_internal(X, y, Xzi, is_hurdle, nullptr, warm_start_params, smart_cold_start, maxit, tol,
        fixed_idx, fixed_values, optimization_alg, warm_start_fisher_info);
}

// Portable (EDI_CORE_ONLY-safe) sibling of fast_zero_augmented_poisson_cpp
// below: fits via fast_zap_internal, then always takes the extra
// ZeroAugmentedPoisson::hessian(params) call, guarded against a singular or
// non-finite free block and inverted into vcov, returning
// edi::ResultMap directly instead of going through SEXP/Rcpp::List, so a
// separate Python binding translation unit can call it. Covers both ZIP
// (is_hurdle=false) and hurdle-Poisson (is_hurdle=true) since both share
// this one kernel. No estimate_only flag: fast_zap_internal/
// fast_zero_augmented_poisson already is the dedicated point-estimate-only
// backend, so this sibling's only reason to exist is the variance -- an
// estimate_only branch here would just be dead weight no caller needs.
edi::ResultMap fast_zap_with_var_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                          const Eigen::Ref<const Eigen::VectorXd>& y,
                                          const Eigen::Ref<const Eigen::MatrixXd>& Xzi,
                                          bool is_hurdle,
                                          std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
                                          bool smart_cold_start = true,
                                          int maxit = 1000,
                                          double tol = 1e-8,
                                          std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
                                          std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
                                          std::string optimization_alg = "lbfgs",
                                          std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt) {
    const int total_p = (int)X.cols() + (int)Xzi.cols();
    FixedParamSpec fixed_spec = make_fixed_param_spec(total_p, fixed_idx, fixed_values);

    LikelihoodFitResult fit = fast_zap_internal(
        X, y, Xzi, is_hurdle, warm_start_params, smart_cold_start, maxit, tol,
        fixed_idx, fixed_values, optimization_alg, warm_start_fisher_info);

    Eigen::VectorXd params = fit.params;
    ZeroAugmentedPoisson fun(y, X, Xzi, is_hurdle);

    Eigen::MatrixXd observed_information = fun.hessian(params);
    Eigen::MatrixXd H_free = subset_matrix(observed_information, fixed_spec.free_idx, fixed_spec.free_idx);
    bool information_invertible = false;
    Eigen::MatrixXd cov_free = invert_free_information(H_free, information_invertible);
    Eigen::MatrixXd vcov = expand_free_covariance(total_p, fixed_spec, cov_free, true);

    return edi::ResultMap()
        .set("params", params)
        .set("vcov", vcov)
        .set("information_invertible", information_invertible)
        .set("converged", fit.converged)
        .set("num_iter", fit.niter)
        .set("hit_iteration_cap", fit.hit_iteration_cap)
        .set("neg_ll", fit.value)
        .set("fisher_information", observed_information)
        .set("gradient_norm", fit.gradient_norm)
        .set("min_eigenvalue_information", fit.min_eigenvalue_information);
}

// v1.1.0-TODO-294, plan TODO-17: per-unit score contributions (n x (p + q), one row per
// unit) of the zero-inflated Poisson or hurdle Poisson log-likelihood at
// params = c(beta_count, gamma_zero); pi = expit(Xzi gamma) is P(structural zero) for
// ZIP and P(y = 0) for the hurdle. Row i is d log f_i / d params, times the case weight
// w_i when weights are given (zero-weight rows are zero), so the column sums are the
// total score. The C++ port of the former R zero_augmented_poisson_score_contributions(),
// with its guards kept so results are unchanged: lambda = exp(min(eta, 700)), the
// hurdle's 1 - exp(-lambda) and the ZIP's P(y = 0) floored at 1e-15.
Eigen::MatrixXd zap_score_contributions(const Eigen::Ref<const Eigen::VectorXd>& params,
                                        const Eigen::Ref<const Eigen::MatrixXd>& X,
                                        const Eigen::Ref<const Eigen::MatrixXd>& Xzi,
                                        const Eigen::Ref<const Eigen::VectorXd>& y,
                                        bool is_hurdle,
                                        const Eigen::VectorXd* weights = nullptr) {
    const int n = static_cast<int>(X.rows());
    const int p = static_cast<int>(X.cols());
    const int q = static_cast<int>(Xzi.cols());
    const Eigen::VectorXd eta_c = X * params.head(p);
    const Eigen::VectorXd eta_z = Xzi * params.segment(p, q);
    Eigen::MatrixXd S = Eigen::MatrixXd::Zero(n, p + q);
    for (int i = 0; i < n; ++i) {
        const double wi = (weights != nullptr && weights->size() == n) ? (*weights)[i] : 1.0;
        if (wi == 0.0) continue;
        const double lambda = std::exp(std::min(eta_c[i], 700.0));
        const double pi = 1.0 / (1.0 + std::exp(-eta_z[i]));
        double c_count = 0.0, c_zero = 0.0;
        if (is_hurdle) {
            if (y[i] == 0.0) {
                c_zero = 1.0 - pi;
            } else {
                const double denom = std::max(1.0 - std::exp(-lambda), 1e-15);
                c_count = y[i] - lambda / denom;
                c_zero = -pi;
            }
        } else {
            if (y[i] == 0.0) {
                const double e0 = std::exp(-lambda);
                const double A = std::max(pi + (1.0 - pi) * e0, 1e-15);
                c_count = -((1.0 - pi) * e0 * lambda / A);
                c_zero = pi * (1.0 - pi) * (1.0 - e0) / A;
            } else {
                c_count = y[i] - lambda;
                c_zero = -pi;
            }
        }
        if (wi != 1.0) {
            c_count *= wi;
            c_zero *= wi;
        }
        // The hurdle's zero rows carry no count-part score (the columns stay 0).
        if (!(is_hurdle && y[i] == 0.0)) S.row(i).head(p) = c_count * X.row(i);
        S.row(i).segment(p, q) = c_zero * Xzi.row(i);
    }
    return S;
}

#ifndef EDI_CORE_ONLY
namespace {
// v1.0.6-TODO-140 (4), 2026-11-19: argument checks for the exported kernels.
// Without them a y of the wrong length (numeric(0) aborted R with a segfault; a
// short y or an Xzi with fewer rows than X read past the end of y / Xzi and
// returned a "converged" fit of garbage) and a params vector of the wrong length
// read out of bounds. A NULL y gets an explicit message instead of Rcpp's
// coercion error (or a crash, depending on the Rcpp build). Named zap_* because a
// unity build puts several kernels' anonymous namespaces in one translation unit.
inline void zap_check_kernel_inputs(SEXP y, Eigen::Index n_X, Eigen::Index n_Xzi, const char* kernel) {
    if (Rf_isNull(y)) {
        Rcpp::stop("%s: y must be a numeric vector with one entry per row of X (got NULL)", kernel);
    }
    if (!Rf_isNumeric(y) && !Rf_isLogical(y)) {
        Rcpp::stop("%s: y must be a numeric vector", kernel);
    }
    const R_xlen_t n_y = Rf_xlength(y);
    if (n_y == 0 || n_X == 0) {
        Rcpp::stop("%s: y and X must have at least one row (y has %d entries, X has %d rows)", kernel, (int)n_y, (int)n_X);
    }
    if (n_y != (R_xlen_t)n_X) {
        Rcpp::stop("%s: y has %d entries but X has %d rows", kernel, (int)n_y, (int)n_X);
    }
    if (n_Xzi != n_X) {
        Rcpp::stop("%s: Xzi has %d rows but X has %d rows", kernel, (int)n_Xzi, (int)n_X);
    }
}

inline void zap_check_params_length(Eigen::Index n_params, Eigen::Index expected, const char* kernel) {
    if (n_params != expected) {
        Rcpp::stop("%s: params must have length ncol(X) + ncol(Xzi) = %d (got %d)", kernel, (int)expected, (int)n_params);
    }
}
} // namespace

// [[Rcpp::export]]
Eigen::VectorXd get_zero_augmented_poisson_score_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, const Eigen::Map<Eigen::MatrixXd>& Xzi, const Eigen::Map<Eigen::VectorXd>& params, bool is_hurdle) {
	zap_check_kernel_inputs(y, X.rows(), Xzi.rows(), "get_zero_augmented_poisson_score_cpp");
	zap_check_params_length(params.size(), X.cols() + Xzi.cols(), "get_zero_augmented_poisson_score_cpp");
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    

    

    

	ZeroAugmentedPoisson fun(y_vec_coerced, X, Xzi, is_hurdle);
	Eigen::VectorXd grad(params.size());
	fun(params, grad);
	return -grad;
}

//' Zero-Augmented Poisson Per-Unit Score Contributions (C++)
//'
//' The n x (p + q) matrix of per-unit score contributions of the zero-inflated
//' Poisson (\code{is_hurdle = FALSE}) or hurdle Poisson (\code{is_hurdle = TRUE})
//' log-likelihood at \code{params = c(beta_count, gamma_zero)}; row i is the
//' gradient of unit i's log-likelihood (times its case weight when
//' \code{weights} is given), so the column sums are the total score. Its
//' crossproduct is the meat of the sandwich covariance.
//' @param params Numeric vector \code{c(beta_count, gamma_zero)}.
//' @param X Count-part design matrix (n x p).
//' @param Xzi Zero-part design matrix (n x q).
//' @param y Nonnegative counts, length n.
//' @param is_hurdle Logical; hurdle (\code{TRUE}) or zero-inflated mixture.
//' @param weights Optional nonnegative case weights, length n.
//' @return An n x (p + q) numeric matrix.
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
Eigen::MatrixXd zero_augmented_poisson_score_contributions_cpp(const Eigen::Map<Eigen::VectorXd>& params, const Eigen::Map<Eigen::MatrixXd>& X, const Eigen::Map<Eigen::MatrixXd>& Xzi, SEXP y, bool is_hurdle = false, Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
	zap_check_kernel_inputs(y, X.rows(), Xzi.rows(), "zero_augmented_poisson_score_contributions_cpp");
	zap_check_params_length(params.size(), X.cols() + Xzi.cols(), "zero_augmented_poisson_score_contributions_cpp");
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());
	std::optional<Eigen::VectorXd> weights_opt = nullable_to_optional<Eigen::VectorXd>(weights);
	if (weights_opt.has_value() && weights_opt->size() != X.rows())
		Rcpp::stop("zero_augmented_poisson_score_contributions_cpp: weights must have one entry per row of X");
	return zap_score_contributions(params, X, Xzi, y_vec_coerced, is_hurdle,
		weights_opt.has_value() ? &(*weights_opt) : nullptr);
}

// [[Rcpp::export]]
Eigen::MatrixXd get_zero_augmented_poisson_hessian_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, const Eigen::Map<Eigen::MatrixXd>& Xzi, const Eigen::Map<Eigen::VectorXd>& params, bool is_hurdle) {
	zap_check_kernel_inputs(y, X.rows(), Xzi.rows(), "get_zero_augmented_poisson_hessian_cpp");
	zap_check_params_length(params.size(), X.cols() + Xzi.cols(), "get_zero_augmented_poisson_hessian_cpp");
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    

    

    

	ZeroAugmentedPoisson fun(y_vec_coerced, X, Xzi, is_hurdle);
	return -fun.hessian(params);
}

//' Fast Zero-Inflated or Hurdle Poisson Regression (C++)
//'
//' Fits, by direct maximum likelihood, a two-component count model with a
//' Poisson log-link count component (\eqn{\lambda_i = \exp(x_i^\top\beta_{\mathrm{cond}})},
//' \code{X}) and a logit-link binary component
//' (\eqn{\pi_i = \mathrm{logit}^{-1}(x_{\mathrm{zi},i}^\top\beta_{\mathrm{zi}})},
//' \code{Xzi}). The two supported models differ in how \eqn{\pi_i} enters the
//' likelihood:
//' \itemize{
//'   \item \strong{Zero-inflated Poisson} (\code{is_hurdle = FALSE}): \eqn{\pi_i} is the
//'     probability of an \emph{always-zero} latent class, mixed with a Poisson count that
//'     can itself produce zeros, \eqn{\Pr(Y_i = 0) = \pi_i + (1-\pi_i) e^{-\lambda_i}} and
//'     \eqn{\Pr(Y_i = y \mid y > 0) = (1-\pi_i)\,\mathrm{Poisson}(y; \lambda_i)}.
//'   \item \strong{Hurdle Poisson} (\code{is_hurdle = TRUE}): \eqn{\pi_i = \Pr(Y_i = 0)}
//'     \emph{directly}, via a simple binary (zero vs. positive) logistic sub-model, and
//'     positive counts follow a \strong{zero-truncated} Poisson,
//'     \eqn{\Pr(Y_i = y \mid y > 0) = (1-\pi_i)\,\lambda_i^y e^{-\lambda_i} / \left(y!\,(1 -
//'     e^{-\lambda_i})\right)}.
//' }
//' Both branches share one likelihood/gradient/(analytic and expected) Hessian
//' implementation, switched at each observation by \code{is_hurdle}. Optimizes the
//' joint parameter vector \eqn{[\beta_{\mathrm{cond}}, \beta_{\mathrm{zi}}]} via
//' \code{optimization_alg} (default \code{"lbfgs"}). If the optimizer throws an
//' exception internally, this function does \strong{not} propagate an R error:
//' it returns a diagnostic list with \code{converged = FALSE}, evaluated at the
//' optimizer's starting values and including the caught \code{exception_message}
//' (see Value), so callers must check \code{converged} before using the estimates.
//'
//' @section Fixed parameters, warm starts:
//' \code{fixed_idx} (1-indexed into the joint parameter vector, \code{X}'s
//' coefficients first) and \code{fixed_values} optionally hold a subset of
//' parameters fixed at caller-supplied constant values rather than estimated.
//' \code{warm_start_params} supplies the full starting vector directly; otherwise,
//' if \code{smart_cold_start = TRUE} (the default), a model-specific heuristic
//' start is used, and if \code{FALSE}, all parameters start at zero except the
//' first conditional-model coefficient, initialized to \eqn{\log(\bar y)} (if
//' \eqn{\bar y > 0}). \code{warm_start_fisher_info}, if supplied, seeds the
//' curvature estimate used for the optimizer's first iteration.
//'
//' @param X Matrix of predictors for the conditional (Poisson count) component.
//' @param y Vector of nonnegative-integer count responses.
//' @param Xzi Matrix of predictors for the zero-inflation/hurdle (logistic) component.
//' @param is_hurdle If \code{TRUE}, fit a hurdle model; if \code{FALSE}, fit a
//'   zero-inflated model. See the description for the distinction.
//' @param warm_start_params Optional starting values for the joint
//'   \eqn{[\beta_{\mathrm{cond}}, \beta_{\mathrm{zi}}]} vector. If provided,
//'   \code{smart_cold_start} is ignored.
//' @param smart_cold_start Logical. If \code{TRUE} (the default) and no
//'   \code{warm_start_params} is supplied, use a model-specific heuristic initial guess;
//'   see the "Fixed parameters, warm starts" section.
//' @param estimate_only If \code{TRUE}, skip the post-fit Hessian/variance computation
//'   and return only \code{params}, \code{converged}, \code{neg_ll}/\code{neg_loglik}, and
//'   \code{gradient_norm}.
//' @param maxit Maximum number of optimizer iterations.
//' @param convergence_tol Stopping tolerance of the likelihood optimizer in standard-error units: the fit is converged when the Newton decrement \eqn{\sqrt{g^\top H^{-1} g}}{sqrt(g' H^-1 g)} is at most this value (default \code{1e-6}). The returned \code{newton_decrement} is the value reached (\code{NA} when it could not be judged) and \code{decrement_plateau} is \code{TRUE} when the fit was accepted on the rounding-plateau rule (above \code{convergence_tol} but at most \code{1e-4}).
//' @param tol Convergence tolerance.
//' @param fixed_idx Optional 1-indexed positions of parameters to hold fixed.
//' @param fixed_values Optional values, parallel to \code{fixed_idx}, of the fixed parameters.
//' @param optimization_alg Optimization algorithm (default \code{"lbfgs"}).
//' @param warm_start_fisher_info Optional initial curvature (Fisher/observed information) matrix.
//' @param weights Optional nonnegative case weights, one per row (\code{NULL}, the
//'   default, is the unweighted fit). Each row's log-likelihood, score and
//'   information contribution is multiplied by its weight, so integer weights equal
//'   row replication; zero-weight rows drop out.
//'
//' @return On optimizer failure (an internal exception, never an R error), and
//'   regardless of \code{estimate_only}: a list with \code{converged = FALSE},
//'   \code{num_iter = 0}, \code{hit_iteration_cap = FALSE}, \code{params} (the
//'   starting values the optimizer began from, after applying
//'   \code{fixed_idx}/\code{fixed_values}), \code{neg_ll}/\code{neg_loglik},
//'   \code{observed_information}/\code{fisher_information}/\code{information}
//'   (all evaluated at those starting values), \code{information_type} (always
//'   \code{"observed"}), \code{hessian}, \code{gradient_norm} (\code{NA} if not
//'   finite), \code{min_eigenvalue_information} (\code{NA}), \code{params_origin}
//'   (a message that terminal parameters are unavailable after the exception) and
//'   \code{exception_message} (the caught exception text).
//'   Otherwise, if \code{estimate_only = TRUE}: a list with \code{params} (the joint
//'   fitted \eqn{[\hat\beta_{\mathrm{cond}}, \hat\beta_{\mathrm{zi}}]} vector),
//'   \code{converged}, \code{neg_ll}/\code{neg_loglik} (two aliases), and
//'   \code{gradient_norm}. Otherwise, additionally: \code{vcov} (the joint
//'   variance-covariance matrix), \code{observed_information}/\code{fisher_information}/
//'   \code{information} (three aliases for the same observed-information matrix;
//'   \code{information_type} is always \code{"observed"}), \code{hessian} (the negative of
//'   that same matrix), and \code{coefficients} (a list with \code{cond} and \code{zi}
//'   sub-vectors splitting \code{params} back into its two components). The free
//'   information block is checked with \code{FullPivLU}; if it is singular or
//'   non-finite, \code{information_invertible} is \code{FALSE} and \code{vcov}
//'   contains \code{NaN} in its free-parameter block. The list ends with
//'   \code{sandwich_parts}, the pieces of the HC0 / HC1 sandwich: \code{model},
//'   \code{available}, \code{param_idx} (1-based positions of the parameters
//'   covered), \code{scores} (per-unit log-likelihood scores, one row per
//'   observation), \code{information} (the observed information over
//'   \code{param_idx}) and \code{bread} (its inverse); when \code{available} is
//'   \code{FALSE} only \code{reason} is given.
//' @export
//' @keywords internal
// [[Rcpp::export]]
List fast_zero_augmented_poisson_cpp( const Eigen::Map<Eigen::MatrixXd>& X,
		SEXP y,
		const Eigen::Map<Eigen::MatrixXd>& Xzi,
		bool is_hurdle,
		Nullable<NumericVector> warm_start_params = R_NilValue,
		bool smart_cold_start = true,
		bool estimate_only = false,
		int maxit = 1000,
		double tol = 1e-8,
		Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
		Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
		std::string optimization_alg = "lbfgs",
		Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
		Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue,
		double convergence_tol = 1e-6) {

    zap_check_kernel_inputs(y, X.rows(), Xzi.rows(), "fast_zero_augmented_poisson_cpp");
    // See fast_logistic_regression_with_var_cpp for why y is coerced here
    // rather than taken as a direct Eigen::Map.
    NumericVector y_r(y);
    Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    for (R_xlen_t i = 0; i < y_r.size(); ++i) {
        if (!std::isfinite(y_r[i]) || y_r[i] < 0.0) {
            Rcpp::stop("fast_zero_augmented_poisson_cpp: y must contain only finite nonnegative counts");
        }
    }
    // v1.1.0-TODO-321: optional case weights (finite, nonnegative, positive sum).
    std::optional<Eigen::VectorXd> weights_opt = nullable_to_optional<Eigen::VectorXd>(weights);
    if (weights_opt.has_value()) {
        if (weights_opt->size() != X.rows())
            Rcpp::stop("fast_zero_augmented_poisson_cpp: weights must have one entry per row of X");
        if (!weights_opt->allFinite() || (weights_opt->array() < 0.0).any() || weights_opt->sum() <= 0.0)
            Rcpp::stop("fast_zero_augmented_poisson_cpp: weights must be finite, nonnegative and have a positive sum");
    }
    const Eigen::VectorXd* weights_ptr = weights_opt.has_value() ? &(*weights_opt) : nullptr;
    int p_cond = X.cols();
    int p_zi = Xzi.cols();
    int total_p = p_cond + p_zi;

    FixedParamSpec fixed_spec = make_fixed_param_spec(
        total_p,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values));

    auto failed_fit_result = [&](const std::string& exception_message) {
        Eigen::VectorXd params = Eigen::VectorXd::Zero(total_p);
        std::optional<Eigen::VectorXd> supplied_start = nullable_to_optional<Eigen::VectorXd>(warm_start_params);
        if (supplied_start.has_value() && supplied_start->size() == total_p) {
            params = *supplied_start;
        } else if (smart_cold_start) {
            params = edi_opt::zap_smart_cold_start(X, Xzi, y_vec);
        } else {
            const double mean_y = y_vec.mean();
            if (mean_y > 0.0) params[0] = std::log(mean_y);
        }
        params = apply_fixed_values(params, fixed_spec);
        ZeroAugmentedPoisson diagnostic_fun(y_vec, X, Xzi, is_hurdle, weights_ptr);
        Eigen::VectorXd gradient(total_p);
        const double neg_loglik = diagnostic_fun(params, gradient);
        const Eigen::MatrixXd information = diagnostic_fun.hessian(params);
        const Eigen::MatrixXd neg_information = -information;
        return edi::to_rcpp_list(edi::ResultMap()
            .set("params", params)
            .set("converged", false)
            .set("num_iter", 0)
            .set("hit_iteration_cap", false)
            .set("neg_ll", neg_loglik)
            .set("neg_loglik", neg_loglik)
            .set("observed_information", information)
            .set("fisher_information", information)
            .set("information", information)
            .set("information_type", std::string("observed"))
            .set("hessian", neg_information)
            .set("gradient_norm", gradient.allFinite() ? gradient.norm() : NA_REAL)
            .set("min_eigenvalue_information", NA_REAL)
            .set("params_origin", std::string("optimizer entry; terminal parameters unavailable after exception"))
            .set("exception_message", exception_message));
    };

    // Argument-contract violations are errors for the R caller, like every
    // other exported kernel; the try below only converts optimizer failures
    // into the diagnostic failed-fit list.
    require_length(nullable_to_optional<Eigen::VectorXd>(warm_start_params), total_p, "warm_start_params");
    require_square_matrix(nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info), total_p, "warm_start_fisher_info");

    LikelihoodFitResult fit;
    try {
        fit = fast_zap_weighted_internal(
            X, y_vec, Xzi, is_hurdle, weights_ptr,
            nullable_to_optional<Eigen::VectorXd>(warm_start_params),
            smart_cold_start, maxit, tol,
            nullable_to_optional<Eigen::VectorXi>(fixed_idx),
            nullable_to_optional<Eigen::VectorXd>(fixed_values),
            optimization_alg,
            nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info),
            convergence_tol);
    } catch (Rcpp::internal::InterruptedException&) {
        throw;
    } catch (const std::exception& e) {
        return failed_fit_result(std::string(e.what()));
    } catch (...) {
        return failed_fit_result(std::string("unknown native exception"));
    }
    Eigen::VectorXd params = fit.params;
    ZeroAugmentedPoisson fun(y_vec, X, Xzi, is_hurdle, weights_ptr);

    if (estimate_only) {
        return edi::to_rcpp_list(edi::ResultMap()
            .set("params", params)
            .set("converged", fit.converged)
            .set("num_iter", fit.niter)
            .set("hit_iteration_cap", fit.hit_iteration_cap)
            .set("neg_ll", fit.value)
            .set("neg_loglik", fit.value)
            .set("gradient_norm", fit.gradient_norm)
            .set("newton_decrement", fit.newton_decrement)
            .set("decrement_plateau", fit.decrement_plateau)
            .set("min_eigenvalue_information", fit.min_eigenvalue_information));
    }

    Eigen::MatrixXd observed_information = fun.hessian(params);

    Eigen::MatrixXd H_free = subset_matrix(observed_information, fixed_spec.free_idx, fixed_spec.free_idx);
    bool information_invertible = false;
    Eigen::MatrixXd cov_free = invert_free_information(H_free, information_invertible);
    Eigen::MatrixXd vcov = expand_free_covariance(total_p, fixed_spec, cov_free, true);
    Eigen::MatrixXd neg_observed_information = -observed_information;

    List out = edi::to_rcpp_list(edi::ResultMap()
        .set("params", params)
        .set("vcov", vcov)
        .set("information_invertible", information_invertible)
        .set("converged", fit.converged)
        .set("num_iter", fit.niter)
        .set("hit_iteration_cap", fit.hit_iteration_cap)
        .set("neg_ll", fit.value)
        .set("neg_loglik", fit.value)
        .set("observed_information", observed_information)
        .set("fisher_information", observed_information)
        .set("information", observed_information)
        .set("information_type", std::string("observed"))
        .set("hessian", neg_observed_information)
        .set("gradient_norm", fit.gradient_norm)
        .set("newton_decrement", fit.newton_decrement)
        .set("decrement_plateau", fit.decrement_plateau)
        .set("min_eigenvalue_information", fit.min_eigenvalue_information));
    out["coefficients"] = List::create(
        Named("cond") = params.head(p_cond),
        Named("zi") = params.tail(p_zi)
    );
    // v1.1.0-TODO-294, plan TODO-17: per-unit scores over the free parameters and the
    // bread (the free block of vcov, the inverse observed information) for the HC0 / HC1
    // sandwich (likelihood_sandwich_parts.h).
    const std::string zap_model = is_hurdle ? "hurdle_poisson" : "zip";
    if (information_invertible && params.allFinite()) {
        out.push_back(edi::to_rcpp_list(edi_lik_sandwich::likelihood_sandwich_parts(zap_model,
            zap_score_contributions(params, X, Xzi, y_vec, is_hurdle, weights_ptr),
            fixed_spec.free_idx, H_free, cov_free)), "sandwich_parts");
    } else {
        out.push_back(edi::to_rcpp_list(edi_lik_sandwich::likelihood_sandwich_parts_unavailable(zap_model,
            "the observed information of the free parameters is not invertible")), "sandwich_parts");
    }
    return out;
}
#endif // EDI_CORE_ONLY
