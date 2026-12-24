#ifndef EDI_NEGBIN_BOUNDARY_CONVERGENCE_H
#define EDI_NEGBIN_BOUNDARY_CONVERGENCE_H

#include <algorithm>
#include <cmath>
#include <vector>

// Family-local convergence handling for the Poisson limit of negative-binomial
// likelihoods.  This deliberately lives outside _helper_functions_core.h: the
// rule is valid only for a final log(theta) coordinate in a NegBin likelihood.

constexpr double kNegBinPoissonBoundaryLogTheta = 9.210340371976184; // log(1e4)

// v1.0.6-TODO-240, DECISION-v1.0.6-TODO-240c (b): stable NegBin pieces for large theta.
// Past theta = 1e4 (kNegBinPoissonBoundaryLogTheta) the direct forms
// lgamma(y + theta) - lgamma(theta), theta * (log theta - log(theta + mu)) and the
// digamma difference cancel catastrophically: by log(theta) ~ 25 they are noise and by
// 35 they are wildly wrong (a ZINB fit reported nll -8664.5 where the true value was
// 215.85), and L-BFGS followed that noise. Above the threshold the likelihoods use these
// rearrangements (x = mu / theta); below it they keep the direct forms, bit for bit. Each
// likelihood (ZINB first; NegBin and hurdle NegBin since v1.0.7-TODO-281) branches once, at
// its top, into a separate never-inlined large-theta function, so the small-theta code is
// compiled exactly as before (restructuring it in place changed the compiler's
// floating-point contraction and moved small-theta fits in the last bits).
#if defined(__GNUC__) || defined(__clang__)
#define EDI_NB_NOINLINE __attribute__((noinline))
#else
#define EDI_NB_NOINLINE
#endif
static inline bool nb_use_large_theta_forms(double log_theta) {
    return log_theta > kNegBinPoissonBoundaryLogTheta;
}
// x - log1p(x) for x >= 0, without cancellation near 0.
static inline double nb_x_minus_log1p(double x) {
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
static inline double nb_log_phi_large(double theta, double mu) {
    return -theta * std::log1p(mu / theta);
}
// theta * d log(phi) / d theta = theta * (log theta - log(theta + mu) + 1 - theta / (theta + mu))
// = theta * (g(x) - x^2 / (1 + x)), g(x) = x - log1p(x).
static inline double nb_dlogphi_dlogtheta_large(double theta, double mu) {
    const double x = mu / theta;
    return theta * (nb_x_minus_log1p(x) - x * x / (1.0 + x));
}
// sum_{j < y} log1p(j / theta) = lgamma(y + theta) - lgamma(theta) - y log(theta).
static inline double nb_sum_log1p_j_over_theta(double y, double theta) {
    double s = 0.0;
    const int yi = static_cast<int>(y);
    for (int j = 1; j < yi; ++j) s += std::log1p(static_cast<double>(j) / theta);
    return s;
}
// -sum_{j < y} j / (theta + j) = theta * (digamma(y + theta) - digamma(theta)) - y.
static inline double nb_neg_sum_j_over_theta_plus_j(double y, double theta) {
    double s = 0.0;
    const int yi = static_cast<int>(y);
    for (int j = 1; j < yi; ++j) s -= static_cast<double>(j) / (theta + static_cast<double>(j));
    return s;
}
// NegBin log-density of y > 0 without -lgamma(y + 1), from the table value
// sum_log1p = nb_sum_log1p_j_over_theta(y, theta):
// sum_log1p - (theta + y) log1p(mu / theta) + y * eta_c.
static inline double nb_pos_loglik_large(double y, double theta, double mu, double eta_c, double sum_log1p) {
    return sum_log1p - (theta + y) * std::log1p(mu / theta) + y * eta_c;
}
// Its derivative in log(theta), from neg_sum_j = nb_neg_sum_j_over_theta_plus_j(y, theta):
// theta * (digamma(y + theta) - digamma(theta) + log theta - log(theta + mu) + 1 - (y + theta) / (theta + mu))
// = neg_sum_j + theta * g(mu / theta) - (mu - y) * mu / (theta + mu).
static inline double nb_pos_dloglik_dlogtheta_large(double y, double theta, double mu, double neg_sum_j) {
    return neg_sum_j + theta * nb_x_minus_log1p(mu / theta) - (mu - y) * mu / (theta + mu);
}

// v1.0.7-TODO-281: the y-dependent sums in closed form, for theta > 1e4 (Stirling's series for lgamma, digamma and
// trigamma with the theta * log(theta) terms cancelled analytically; the omitted terms are below 1e-14). Unlike the
// loops above they cost the same for any y, so the NegBin and hurdle NegBin kernels use them for large counts too.
struct NbLargeThetaCountTerms {
    double sum_log1p;   // sum_{j < y} log1p(j / theta)
    double d1;          // -sum_{j < y} j / (theta + j), its derivative in log(theta)
    double d2;          // theta * sum_{j < y} j / (theta + j)^2, its second derivative in log(theta)
};
static inline NbLargeThetaCountTerms nb_count_terms_large(double y, double theta) {
    const double x = y / theta;
    const double theta_g = theta * nb_x_minus_log1p(x);
    const double r = y / (theta + y), t = theta / (theta + y);
    NbLargeThetaCountTerms out;
    out.sum_log1p = (y - 0.5) * std::log1p(x) - theta_g - r / (12.0 * theta);
    out.d1 = 0.5 * r - theta_g + r * (1.0 + t) / (12.0 * theta);
    out.d2 = out.d1 + y * r - 0.5 * r * (1.0 + t) - r * (1.0 + t + t * t) / (6.0 * theta);
    return out;
}
// d log P_NB(Y = 0) / d log(theta) = theta * (x / (1 + x) - log1p(x)), x = mu / theta. Same value as
// nb_dlogphi_dlogtheta_large(), but it also keeps its precision when mu is much larger than theta.
static inline double nb_dlogp0_dlogtheta_large(double theta, double mu) {
    const double x = mu / theta;
    const double ratio = x / (1.0 + x);
    return x < 1e-2 ? theta * (nb_x_minus_log1p(x) - x * ratio) : theta * (ratio - std::log1p(x));
}
// d^2 log P_NB(Y = 0) / d log(theta)^2, from l1 = nb_dlogp0_dlogtheta_large(theta, mu).
static inline double nb_d2logp0_dlogtheta2_large(double theta, double mu, double l1) {
    const double denom = theta + mu;
    return l1 + (theta / denom) * mu * (mu / denom);
}
// Expected information about log(theta), as the mean of (score in log(theta))^2 over y >= y_min of the NB
// distribution (`shift`: a constant added to the score, for the zero-truncated distribution, whose probabilities the
// caller rescales; `n_terms`, when given, is increased by the number of terms summed). The information is of order (mu / theta)^2, so any difference of terms of order 1 / theta
// loses it, and could come out negative.
static inline double nb_expected_sq_dispersion_score_large(double theta, double mu, double shift, int y_min,
                                                           double* n_terms = nullptr) {
    const double denom = theta + mu;
    const double mu_ratio = mu / denom;
    const double base = nb_dlogp0_dlogtheta_large(theta, mu) + shift;
    const double half_width = 12.0 * std::sqrt(mu + mu * mu / theta) + 20.0;
    const double lo = std::max(static_cast<double>(y_min), std::floor(mu - half_width));
    const double hi = std::ceil(mu + half_width);
    // Wide distributions are smooth on this scale: sum every stride-th term (at least 80 per standard deviation).
    const double stride = std::max(1.0, std::floor((hi - lo) / 2000.0));
    double prob = std::exp(fast_dnbinom_mu_log_large_size(lo, theta, mu));
    double d1 = nb_count_terms_large(lo, theta).d1;
    double sum = 0.0;
    if (n_terms != nullptr) *n_terms += std::floor((hi - lo) / stride) + 1.0;
    for (double y = lo; y <= hi; y += stride) {
        if (stride > 1.0) {
            prob = std::exp(fast_dnbinom_mu_log_large_size(y, theta, mu));
            d1 = nb_count_terms_large(y, theta).d1;
        }
        const double score = d1 + base + y * mu_ratio;
        sum += prob * score * score;
        prob *= mu / (y + 1.0) * ((y + theta) / denom);
        d1 -= y / (theta + y);
    }
    return stride * sum;
}

inline bool negbin_parameter_is_free(const FixedParamSpec& fixed_spec, int parameter_index) {
    for (int i = 0; i < fixed_spec.free_idx.size(); ++i) {
        if (fixed_spec.free_idx[i] == parameter_index) return true;
    }
    return false;
}

inline FixedParamSpec negbin_information_spec(const FixedParamSpec& optimization_spec,
                                               int dispersion_index,
                                               bool dispersion_at_poisson_boundary) {
    if (!dispersion_at_poisson_boundary) return optimization_spec;

    FixedParamSpec information_spec = optimization_spec;
    int retained = 0;
    for (int i = 0; i < optimization_spec.free_idx.size(); ++i) {
        if (optimization_spec.free_idx[i] != dispersion_index) ++retained;
    }
    information_spec.free_idx.resize(retained);
    int out = 0;
    for (int i = 0; i < optimization_spec.free_idx.size(); ++i) {
        const int index = optimization_spec.free_idx[i];
        if (index != dispersion_index) information_spec.free_idx[out++] = index;
    }
    information_spec.has_fixed = true;
    return information_spec;
}

// DECISION-v1.0.7-TODO-281a: a fit that met the optimizer's own convergence rule with a free log(theta) past the
// boundary is reported at the Poisson limit, like one certified by accept_negbin_poisson_boundary_convergence() below
// (which only judges fits that did not converge). The large-theta forms above are accurate, so such fits usually pass
// the optimizer's rule; without the flag log(theta), whose information is ~0 there, would stay in the covariance.
// Only the flag changes: value, parameters and diagnostics stay the optimizer's. A fixed theta is never flagged.
// For the NegBin and hurdle NegBin kernels; fast_zinb.cpp has its own Poisson-limit (ZIP) handling.
inline void flag_negbin_converged_past_poisson_boundary(const FixedParamSpec& fixed_spec,
                                                         int dispersion_index,
                                                         LikelihoodFitResult& fit) {
    if (fit.converged && fit.params.size() > dispersion_index &&
        fit.params[dispersion_index] > kNegBinPoissonBoundaryLogTheta &&
        negbin_parameter_is_free(fixed_spec, dispersion_index)) {
        fit.dispersion_at_poisson_boundary = true;
    }
}

template <typename NegBinLikelihood>
inline bool accept_negbin_poisson_boundary_convergence(NegBinLikelihood& fun,
                                                        const FixedParamSpec& fixed_spec,
                                                        int dispersion_index,
                                                        double tol,
                                                        LikelihoodFitResult& fit,
                                                        double convergence_tol = kEdiDefaultConvergenceTol) {
    if (fit.converged || fit.params.size() <= dispersion_index ||
        !fit.params.allFinite() || !std::isfinite(fit.params[dispersion_index]) ||
        fit.params[dispersion_index] < kNegBinPoissonBoundaryLogTheta ||
        !negbin_parameter_is_free(fixed_spec, dispersion_index)) {
        return false;
    }

    Eigen::VectorXd gradient(fit.params.size());
    const double value = fun(fit.params, gradient);
    if (!std::isfinite(value) || !gradient.allFinite()) return false;

    // DECISION-v1.1.0-TODO-325: the shared optimizers judge a point by the Newton decrement over all free
    // parameters. In the Poisson limit the log(theta) direction is flat (its information -> 0, so the overall
    // decrement stalls around 1e-4 while theta drifts), which no longer passes. Certify the boundary on the
    // non-dispersion block instead: log(theta) beyond the boundary and the decrement of the coefficients with
    // log(theta) held at its value at most convergence_tol (the coefficients are then at their conditional MLE,
    // which no longer depends on theta to any printed precision).
    {
        std::vector<int> beta_free;
        for (int i = 0; i < fixed_spec.free_idx.size(); ++i)
            if (fixed_spec.free_idx[i] != dispersion_index) beta_free.push_back(fixed_spec.free_idx[i]);
        if (!beta_free.empty()) {
            const Eigen::VectorXi idx = Eigen::Map<const Eigen::VectorXi>(beta_free.data(), (Eigen::Index)beta_free.size());
            const NewtonDecrementResult nd = newton_decrement(subset_vector(gradient, idx),
                                                              subset_matrix(fun.hessian(fit.params), idx, idx));
            if (nd.ok && newton_decrement_within_se_tol(nd.lambda2, convergence_tol)) {
                fit.value = value;
                fit.converged = true;
                fit.hit_iteration_cap = false;
                fit.dispersion_at_poisson_boundary = true;
                fit.newton_decrement = newton_decrement_lambda(nd.lambda2);
                fit.decrement_plateau = false;
                return true;
            }
        }
    }

    if (!(gradient[dispersion_index] < 0.0)) return false;

    double non_dispersion_gradient_sq = 0.0;
    for (int i = 0; i < fixed_spec.free_idx.size(); ++i) {
        const int index = fixed_spec.free_idx[i];
        if (index != dispersion_index) {
            non_dispersion_gradient_sq += gradient[index] * gradient[index];
        }
    }
    // Preserve the caller's tolerance while allowing only a small absolute
    // numerical floor for likelihood implementations evaluated near the
    // Poisson limit.  This remains far tighter than coefficient-level
    // inference requires and is intentionally not scaled by sample size.
    const double coefficient_tol = std::max(10.0 * tol, 1e-6);
    if (std::sqrt(non_dispersion_gradient_sq) > coefficient_tol) return false;

    // The optimizer exposes only its final iterate.  Probe one further step
    // along +log(theta), and require both the objective and its directional
    // derivative to keep moving toward the Poisson limit.  This rejects a
    // merely large theta at an oscillating or unrelated failed fit.
    Eigen::VectorXd forward_params = fit.params;
    forward_params[dispersion_index] += std::log(2.0);
    Eigen::VectorXd forward_gradient(fit.params.size());
    const double forward_value = fun(forward_params, forward_gradient);
    const double value_slack = 64.0 * std::numeric_limits<double>::epsilon() *
        std::max(1.0, std::fabs(value));
    if (!std::isfinite(forward_value) || !forward_gradient.allFinite() ||
        forward_value > value + value_slack ||
        !(forward_gradient[dispersion_index] <= 0.0)) {
        return false;
    }

    fit.value = value;
    fit.converged = true;
    fit.hit_iteration_cap = false;
    fit.dispersion_at_poisson_boundary = true;
    return true;
}

#endif
