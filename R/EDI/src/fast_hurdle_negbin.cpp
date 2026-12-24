#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#include <Rmath.h>
#endif
#include "internal_fn_decls.h"
#include <unordered_map>
#include <stdexcept>
#include "_negbin_boundary_convergence.h"
#include "likelihood_sandwich_parts.h"

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif
using namespace Eigen;

namespace {

class TruncatedNegBinCount;

void validate_truncated_negbin_inputs(const Eigen::Ref<const MatrixXd>& X,
									  const Eigen::Ref<const VectorXd>& y,
									  const std::optional<Eigen::VectorXd>& warm_start_params,
									  const std::optional<Eigen::MatrixXd>& warm_start_fisher_info,
									  const std::optional<Eigen::VectorXi>& fixed_idx,
									  const std::optional<Eigen::VectorXd>& fixed_values) {
	if (X.rows() != y.size()) {
		throw std::invalid_argument("X and y must have compatible dimensions");
	}
	if (!X.allFinite()) {
		throw std::invalid_argument("X must contain only finite values");
	}
	if (!y.allFinite()) {
		throw std::invalid_argument("y must contain only finite values");
	}
	for (int i = 0; i < y.size(); ++i) {
		if (y[i] <= 0.0) {
			throw std::invalid_argument("y must contain only positive counts for truncated negative binomial regression");
		}
		const double y_round = std::round(y[i]);
		if (std::fabs(y[i] - y_round) > 1e-8) {
			throw std::invalid_argument("y must contain only integer-valued counts for truncated negative binomial regression");
		}
	}

	const int n_params = (int)X.cols() + 1;
	if (warm_start_params.has_value()) {
		const Eigen::VectorXd& warm = *warm_start_params;
		if (warm.size() != n_params) {
			throw std::invalid_argument("warm_start_params must have length ncol(X) + 1");
		}
		for (int i = 0; i < warm.size(); ++i) {
			if (!std::isfinite(warm[i])) {
				throw std::invalid_argument("warm_start_params must contain only finite values");
			}
		}
	}
	if (warm_start_fisher_info.has_value()) {
		const Eigen::MatrixXd& warm_info = *warm_start_fisher_info;
		if (warm_info.rows() != n_params || warm_info.cols() != n_params) {
			throw std::invalid_argument("warm_start_fisher_info must be a square matrix with ncol(X) + 1 rows");
		}
		for (int j = 0; j < warm_info.cols(); ++j) {
			for (int i = 0; i < warm_info.rows(); ++i) {
				if (!std::isfinite(warm_info(i, j))) {
					throw std::invalid_argument("warm_start_fisher_info must contain only finite values");
				}
			}
		}
	}

	make_fixed_param_spec(n_params, fixed_idx, fixed_values);
}

bool validate_start_vector(const Eigen::Ref<const VectorXd>& params,
						   int expected_size,
						   std::string* reason = nullptr) {
	auto fail = [&](const std::string& msg) {
		if (reason != nullptr) *reason = msg;
		return false;
	};
	if (params.size() != expected_size) {
		return fail("start vector has incompatible length");
	}
	if (!params.allFinite()) {
		return fail("start vector must contain only finite values");
	}
	const double log_theta = params[expected_size - 1];
	// Fits at the theta -> 0 limit stop near log(theta) = -23, and their parameters are the starts of later refits.
	// Poisson-limit fits can stop anywhere on the flat side (log(theta) up to 77.5 was seen); 700 is where the
	// large-theta forms cap log(theta) (large_theta()), so no finite fit of this kernel is refused as a start.
	if (!std::isfinite(log_theta) || log_theta < -40.0 || log_theta > 700.0) {
		return fail("start vector log-theta is outside the supported range");
	}
	return true;
}

double smart_truncated_negbin_theta_start_from_beta(const Eigen::Ref<const MatrixXd>& X,
													const Eigen::Ref<const VectorXi>& y,
													const Eigen::Ref<const VectorXd>& beta,
													double legacy_theta_start) {
	const int n = (int)X.rows();
	const int p = (int)X.cols();
	const int df = std::max(1, n - p);
	if (beta.size() != p || !beta.allFinite()) return legacy_theta_start;

	VectorXd eta = (X * beta).array().min(700.0).matrix();
	VectorXd mu = eta.array().exp().max(1e-8).matrix();
	double alpha_sum = 0.0;

	for (int i = 0; i < n; ++i) {
		const double yi = static_cast<double>(y[i]);
		const double mui = mu[i];
		alpha_sum += ((yi - mui) * (yi - mui) - mui) / (mui * mui);
	}

	const double alpha_hat = alpha_sum / static_cast<double>(df);
	if (!std::isfinite(alpha_hat) || alpha_hat <= 0.0) return legacy_theta_start;

	const double theta_hat = 1.0 / alpha_hat;
	if (!std::isfinite(theta_hat) || theta_hat <= 0.0) return legacy_theta_start;
	return std::max(0.1, theta_hat);
}

struct TruncatedNegBinMomentStart {
	double theta;
	VectorXd beta;
};

TruncatedNegBinMomentStart truncated_negbin_moment_start(
	const Eigen::Ref<const MatrixXd>& X_pos, const VectorXd& y_double) {
	const int p = static_cast<int>(X_pos.cols());
	const double mean_y = y_double.mean();
	const double var_y = (y_double.array() - mean_y).square().sum() /
		static_cast<double>(std::max(1, static_cast<int>(y_double.size()) - 1));
	const double theta_start = (var_y > mean_y && mean_y > 0.0) ?
		std::max(0.1, mean_y * mean_y / (var_y - mean_y)) : 10.0;

	VectorXd legacy_beta = VectorXd::Zero(p);
	if (p > 0 && X_pos.col(0).array().isApprox(ArrayXd::Ones(X_pos.rows()), 1e-12)) {
		legacy_beta[0] = std::log(std::max(mean_y, 1e-8));
	}
	return {theta_start, std::move(legacy_beta)};
}

VectorXd make_truncated_negbin_start(const Eigen::Ref<const MatrixXd>& X_pos, const Eigen::Ref<const VectorXi>& y_pos) {
	const int p = (int)X_pos.cols();
	const VectorXd y_double = y_pos.cast<double>();
	const auto moment_start = truncated_negbin_moment_start(X_pos, y_double);
	VectorXd beta_smart = ols_smart_cold_start_beta_on_log1p(X_pos, y_double);
	VectorXd beta_start = vector_is_usable_start(beta_smart, p) ? beta_smart : moment_start.beta;
	VectorXd params = VectorXd::Zero(p + 1);
	params.head(p) = beta_start;
	params[p] = std::log(smart_truncated_negbin_theta_start_from_beta(X_pos, y_pos, beta_start, moment_start.theta));
	return params;
}

std::vector<VectorXd> make_truncated_negbin_candidate_starts(const Eigen::Ref<const MatrixXd>& X_pos, const Eigen::Ref<const VectorXi>& y_pos) {
	const int p = (int)X_pos.cols();
	const VectorXd y_double = y_pos.cast<double>();
	const auto moment_start = truncated_negbin_moment_start(X_pos, y_double);
	const double theta_moment = moment_start.theta;

	std::vector<VectorXd> beta_candidates;
	beta_candidates.push_back(moment_start.beta);

	VectorXd beta_log1p = ols_smart_cold_start_beta_on_log1p(X_pos, y_double);
	if (vector_is_usable_start(beta_log1p, p)) beta_candidates.push_back(beta_log1p);

	VectorXd beta_log = safe_ols_solve(X_pos, y_double.array().max(1.0).log().matrix());
	if (vector_is_usable_start(beta_log, p)) beta_candidates.push_back(beta_log);

	std::vector<VectorXd> starts;
	auto add_start = [&](const VectorXd& beta, double theta_hint) {
		if (!vector_is_usable_start(beta, p) || !std::isfinite(theta_hint) || theta_hint <= 0.0) return;
		VectorXd candidate(p + 1);
		candidate.head(p) = beta;
		candidate[p] = std::log(theta_hint);
		for (const auto& existing : starts) {
			if (existing.size() == candidate.size() && existing.isApprox(candidate, 1e-8)) return;
		}
		starts.push_back(candidate);
	};

	for (const VectorXd& beta : beta_candidates) {
		const double theta_smart = smart_truncated_negbin_theta_start_from_beta(X_pos, y_pos, beta, theta_moment);
		add_start(beta, theta_smart);
		add_start(beta, theta_moment);
		add_start(beta, 10.0);
		add_start(beta, 25.0);
	}

	if (starts.empty()) {
		starts.push_back(make_truncated_negbin_start(X_pos, y_pos));
	}
	return starts;
}

// An attempt that is already past the Poisson boundary can stop where log(theta) is so large that rounding
// (of lgamma(y + theta) - lgamma(theta)) hides whether the coefficients have converged. If the likelihood still
// rises toward the Poisson limit at the boundary itself, where it is accurate, refit the coefficients with
// log(theta) held at kSafeLogTheta: far enough out that they no longer depend on theta (about 1 / theta), close
// enough in that the likelihood keeps its precision.
template <typename Likelihood>
void finish_at_safe_poisson_limit(Likelihood& fun, const FixedParamSpec& fixed_spec, int maxit, double tol,
								  LikelihoodFitResult& fit) {
	constexpr double kSafeLogTheta = 14.0;
	const int k = (int)fit.params.size() - 1;
	if (fit.converged || k < 1 || !fit.params.allFinite() || fit.params[k] < kNegBinPoissonBoundaryLogTheta ||
		!negbin_parameter_is_free(fixed_spec, k)) return;
	VectorXd at_boundary = fit.params;
	at_boundary[k] = kNegBinPoissonBoundaryLogTheta;
	VectorXd gradient(k + 1);
	if (!std::isfinite(fun(at_boundary, gradient)) || !gradient.allFinite() || !(gradient[k] < 0.0)) return;

	std::vector<int> held;
	std::vector<double> held_values;
	for (int j = 0; j <= k; ++j) {
		if (j < k && negbin_parameter_is_free(fixed_spec, j)) continue;
		held.push_back(j + 1);  // make_fixed_param_spec() takes one-based indices
		held_values.push_back(j == k ? kSafeLogTheta : fit.params[j]);
	}
	if ((int)held.size() > k) return;
	const FixedParamSpec spec = make_fixed_param_spec(k + 1,
		Eigen::VectorXi(Eigen::Map<const Eigen::VectorXi>(held.data(), (Eigen::Index)held.size())),
		Eigen::VectorXd(Eigen::Map<const Eigen::VectorXd>(held_values.data(), (Eigen::Index)held_values.size())));
	VectorXd start = fit.params;
	start[k] = kSafeLogTheta;
	LikelihoodFitResult limit = optimize_fixed_likelihood(fun, start, spec, maxit, tol, "newton_raphson", "lbfgs");
	if (!limit.converged) return;
	limit.niter += fit.niter;
	limit.hit_iteration_cap = false;
	limit.dispersion_at_poisson_boundary = true;
	fit = limit;
}

LikelihoodFitResult fit_truncated_negbin_with_fallback(TruncatedNegBinCount& fun,
														const Eigen::Ref<const VectorXd>& params,
														const FixedParamSpec& fixed_spec,
														int maxit,
														double tol,
														const std::string& optimization_alg,
														const Eigen::MatrixXd* info_start_ptr = nullptr,
														const VectorXd* fallback_start = nullptr,
														const std::vector<VectorXd>* extra_starts = nullptr,
														std::string* failure_message = nullptr) {
	LikelihoodFitResult best;
	best.params = params;
	best.value = std::numeric_limits<double>::infinity();
	std::string last_error;
	const int expected_size = (int)params.size();

	if (!validate_start_vector(params, expected_size, &last_error)) {
		throw std::invalid_argument(last_error);
	}

	auto maybe_keep = [&](const LikelihoodFitResult& candidate) {
		if (candidate.params.size() == 0 || !candidate.params.allFinite()) return;
		if (candidate.converged && !best.converged) {
			best = candidate;
			return;
		}
		if (candidate.converged == best.converged &&
			std::isfinite(candidate.value) &&
			(!std::isfinite(best.value) || candidate.value < best.value)) {
			best = candidate;
		}
	};

	auto try_alg = [&](const std::string& alg_try,
					   const VectorXd& start_try,
					   const Eigen::MatrixXd* warm_info_try = nullptr) -> bool {
		std::string start_reason;
		if (!validate_start_vector(start_try, expected_size, &start_reason)) {
			last_error = start_reason;
			return false;
		}
		try {
			LikelihoodFitResult fit = optimize_fixed_likelihood(
				fun,
				start_try,
				fixed_spec,
				maxit,
				tol,
				alg_try,
				"lbfgs",
				0,
				warm_info_try
			);
			// Judge the Poisson limit on each attempt, before attempts are compared. Without overdispersion
			// log(theta) is a flat direction, so no attempt passes the shared rule (DECISION-v1.1.0-TODO-325);
			// later attempts then drift past log(theta) ~ 20, where the likelihood has lost all precision, and
			// a corrupted objective would win maybe_keep() and fail the boundary check after the loop.
			if (!accept_negbin_poisson_boundary_convergence(fun, fixed_spec, expected_size - 1, tol, fit))
				finish_at_safe_poisson_limit(fun, fixed_spec, maxit, tol, fit);
			flag_negbin_converged_past_poisson_boundary(fixed_spec, expected_size - 1, fit);
			maybe_keep(fit);
			return fit.converged;
		} catch (const std::exception& e) {
			last_error = e.what();
			return false;
		}
	};

	const bool has_distinct_fallback_start =
		fallback_start != nullptr &&
		fallback_start->size() == params.size() &&
		!fallback_start->isApprox(params, 1e-8);

	auto try_extra_starts = [&]() -> bool {
		if (extra_starts == nullptr) return false;
		for (const auto& start_try : *extra_starts) {
			if (start_try.size() != params.size()) continue;
			if (start_try.isApprox(params, 1e-8)) continue;
			if (has_distinct_fallback_start && start_try.isApprox(*fallback_start, 1e-8)) continue;
			if (try_alg("newton_raphson", start_try, nullptr)) return true;
			if (try_alg("lbfgs", start_try, nullptr)) return true;
		}
		return false;
	};

	if (optimization_alg == "lbfgs") {
		if (try_alg("lbfgs", params, info_start_ptr)) return best;
		VectorXd retry_start = (best.params.size() == params.size() && best.params.allFinite()) ? best.params : params.matrix();
		if (try_alg("newton_raphson", retry_start, info_start_ptr)) return best;
		if (has_distinct_fallback_start) {
			if (try_alg("newton_raphson", *fallback_start, nullptr)) return best;
			if (try_alg("lbfgs", *fallback_start, nullptr)) return best;
		}
		if (try_extra_starts()) return best;
	} else {
		if (try_alg("newton_raphson", params, info_start_ptr)) return best;
		if (has_distinct_fallback_start && try_alg("newton_raphson", *fallback_start, nullptr)) return best;
		if (try_extra_starts()) return best;
	}

	if (failure_message != nullptr) {
		*failure_message = last_error;
	}
	return best;
}

// Smallest mean the likelihood is evaluated at (its square must not underflow).
constexpr double kHnbMinMu = 1e-100;

// P(0) = p0 and P(> 0) = q0 of the untruncated NB from log(p0).
struct HnbZeroProb {
	double p0;
	double q0;
};

// True where 1 - p0 would lose digits: theta or mu is tiny.
inline bool hnb_zero_prob_near_one(double log_p0) { return log_p0 > -1e-4; }

// v1.1.0-TODO-344: with overdispersion beyond what the null hypothesis can fit, the constrained maximum lies at
// theta -> 0 and mu -> 0 with mu / theta fixed (the log-series limit), where q0 -> 0. Flooring mu at 1e-10 and q0 at
// 1e-12 there made the likelihood forget the linear predictor (every row had the same mu), so null fits ended at a
// spuriously high likelihood that did not depend on the tested effect. q0 is computed without cancellation instead;
// away from that limit the arithmetic is unchanged.
inline HnbZeroProb hnb_zero_prob(double log_p0) {
	double p0 = std::exp(log_p0);
	if (hnb_zero_prob_near_one(log_p0)) return {p0, std::max(-std::expm1(log_p0), 1e-300)};
	p0 = std::max(p0, 1e-12);
	return {p0, 1.0 - p0};
}

// Longest row (estimated number of terms) that expected_hessian() still sums term by term.
constexpr double kHnbMaxSeriesTerms = 1000.0;

struct HnbExpectedRow {
	double eta_eta;      // E[-d^2 log f / d eta^2]
	double eta_log_r;    // E[-d^2 log f / d eta d log r]
	double log_r_log_r;  // E[-d^2 log f / d (log r)^2]
	int n_nodes;
};

// v1.1.0-TODO-344: one row's expected information of the zero-truncated NB without enumerating y, whose number of
// terms grows like (1 + mu / r) and has no bound as r -> 0. With d = r + mu, p0 = (r / d)^r, q0 = 1 - p0 and
// L = d log p0 / d r = log(r / d) + mu / d:
//   E[y] = mu / q0 and E[digamma(y + r)] - digamma(r) = log(d / r) / q0 (the NB score for r has mean zero), so
//   eta_eta     = r mu / (d q0) - (r mu / d)^2 p0 / q0^2,
//   eta_log_r   = r^2 mu p0 L / (d q0^2),
//   log_r_log_r = r^2 ((D - mu / (r d)) / q0 - p0 L^2 / q0^2), D = E[trigamma(r) - trigamma(y + r)] over the
//                 untruncated NB (y = 0 adds nothing).
// From trigamma(x) = int_0^inf s e^(-x s) / (1 - e^-s) ds and the NB generating function, with u = 1 - e^-s,
//   D - mu / (r d) = int_0^inf e^(-r s) [ (s / u - 1)(1 - G) + e^(-mu s) - G ] ds,  G = (1 + mu u / r)^(-r).
// In log(s) the integrand is analytic in a strip of half-width pi / 2 and vanishes at both ends, so the trapezoid
// rule at step 1/4 is accurate to rounding. The two terms are evaluated without cancellation at small s.
inline HnbExpectedRow hnb_expected_row_long(double r, double mu) {
	constexpr double kStep = 0.25;
	const double d = r + mu;
	const double log_d_over_r = mu > r ? std::log(d) - std::log(r) : std::log1p(mu / r);
	const double log_p0 = -r * log_d_over_r;
	const double p0 = std::exp(log_p0);
	const double q0 = -std::expm1(log_p0);
	const double mu_over_d = mu / d;
	const double L = mu_over_d - log_d_over_r;

	const double log_s_min = std::log(1e-9) - std::log(d + 1.0);
	const double log_s_max = std::log(45.0) - std::log(r);
	const int n_nodes = static_cast<int>(std::ceil((log_s_max - log_s_min) / kStep)) + 1;
	double integral = 0.0;
	for (int k = 0; k < n_nodes; ++k) {
		const double s = std::exp(log_s_min + kStep * k);
		const double u = -std::expm1(-s);
		const bool small_s = s < 1e-3;
		const double s_minus_u = small_s ? s * s * (0.5 - s * (1.0 / 6.0 - s / 24.0)) : s - u;
		const double weight_minus_1 = small_s ? s * (0.5 + s / 12.0) : s_minus_u / u;
		const double x = mu * u / r;
		const double x_minus_log1p = x < 1e-3 ? x * x * (0.5 - x * (1.0 / 3.0 - x * (0.25 - x / 5.0))) : x - std::log1p(x);
		const double neg_log_G = r * std::log1p(x);
		const double mu_s = mu * s;
		const double exp_minus_G = mu_s < 1.0 ? -std::exp(-mu_s) * std::expm1(mu * s_minus_u + r * x_minus_log1p)
			: std::exp(-mu_s) - std::exp(-neg_log_G);
		integral += s * std::exp(-r * s) * (weight_minus_1 * -std::expm1(-neg_log_G) + exp_minus_G);
	}
	integral *= kStep;

	const double c_eta = r * mu_over_d;
	return {c_eta / q0 - (c_eta / q0) * (c_eta / q0) * p0,
		r * c_eta * p0 * L / (q0 * q0),
		r * r * (integral / q0 - p0 * (L / q0) * (L / q0)),
		n_nodes};
}

class TruncatedNegBinCount {
private:
	const MatrixXd m_X;
	const VectorXi m_y;
	const int m_n;
	const int m_p;

	// Distinct-y precomputation (built once at construction)
	std::vector<int>    m_y_slot;
	std::vector<double> m_distinct_y;
	std::vector<double> m_lgamma_y1;        // lgamma(y+1) per distinct y — constant
	std::vector<double> m_lgamma_yptheta;   // preallocated; filled per operator() call
	std::vector<double> m_digamma_yptheta;  // preallocated; filled per operator() and hessian()
	std::vector<double> m_trigamma_yptheta; // preallocated; filled per hessian() call
	// v1.1.0-TODO-321: optional case weights (empty = unit weights). Each row's
	// log-likelihood, score and Hessian contribution is multiplied by its weight
	// (glmmTMB's `weights =` convention).
	const VectorXd m_wt;
	// Terms (series) plus nodes (quadrature) evaluated by expected_hessian() so far: the work measure returned as
	// `expected_information_terms`.
	double m_expected_terms = 0.0;

	// v1.0.7-TODO-281: theta past 1e4 (see nb_use_large_theta_forms()). The same functions as below, rearranged so that
	// no terms of order theta * log(theta) are subtracted; 1 - P(0) comes from expm1, so it needs no clamp.
	struct LargeThetaRow {
		double wi, yi, mu, eta, t, mu_ratio;  // t = theta / (theta + mu), mu_ratio = mu / (theta + mu)
		double log_p0, p0, q0;                // P(Y = 0), 1 - P(Y = 0)
		double l1;                            // d log p0 / d log(theta)
		int slot;
	};
	static double large_theta(const Eigen::Ref<const VectorXd>& params, int index) {
		return std::exp(std::min(params[index], 700.0));
	}
	LargeThetaRow large_theta_row(int i, double theta, double eta_i) const {
		LargeThetaRow r;
		r.wi = m_wt.size() ? m_wt[i] : 1.0;
		r.slot = m_y_slot[i];
		r.yi = m_distinct_y[r.slot];
		// operator()'s bounds: eta at most 700, mu at least kHnbMinMu.
		r.mu = std::max(std::exp(std::min(eta_i, 700.0)), kHnbMinMu);
		r.eta = std::log(r.mu);
		r.t = theta / (theta + r.mu);
		r.mu_ratio = r.mu / (theta + r.mu);
		r.log_p0 = nb_log_phi_large(theta, r.mu);
		r.p0 = std::exp(r.log_p0);
		r.q0 = -std::expm1(r.log_p0);
		r.l1 = nb_dlogp0_dlogtheta_large(theta, r.mu);
		return r;
	}
	std::vector<NbLargeThetaCountTerms> count_terms_large_theta(double theta) const {
		std::vector<NbLargeThetaCountTerms> terms(m_distinct_y.size());
		for (std::size_t k = 0; k < terms.size(); ++k) terms[k] = nb_count_terms_large(m_distinct_y[k], theta);
		return terms;
	}
	static double eta_score_large_theta(const LargeThetaRow& r) {
		return r.t * ((r.yi - r.mu) - r.mu * (r.p0 / r.q0));
	}
	static double log_theta_score_large_theta(const LargeThetaRow& r, const NbLargeThetaCountTerms& c) {
		return c.d1 + r.l1 + r.yi * r.mu_ratio + (r.p0 / r.q0) * r.l1;
	}

	EDI_NB_NOINLINE double value_gradient_large_theta(const Eigen::Ref<const VectorXd>& params, Eigen::Ref<VectorXd> grad) const {
		const double theta = large_theta(params, m_p);
		const VectorXd eta = m_X * params.head(m_p);
		const std::vector<NbLargeThetaCountTerms> terms = count_terms_large_theta(theta);
		VectorXd eta_score = VectorXd::Zero(m_n);
		double neg_ll = 0.0, score_log_theta = 0.0;
		for (int i = 0; i < m_n; ++i) {
			const LargeThetaRow r = large_theta_row(i, theta, eta[i]);
			if (r.wi == 0.0) continue;
			const double log_q0 = r.p0 < 0.5 ? std::log1p(-r.p0) : std::log(r.q0);
			neg_ll -= r.wi * (nb_pos_loglik_large(r.yi, theta, r.mu, r.eta, terms[r.slot].sum_log1p) - m_lgamma_y1[r.slot] - log_q0);
			eta_score[i] = r.wi * eta_score_large_theta(r);
			score_log_theta += r.wi * log_theta_score_large_theta(r, terms[r.slot]);
		}
		grad.head(m_p) = -(m_X.transpose() * eta_score);
		grad[m_p] = -score_log_theta;
		return neg_ll;
	}

	EDI_NB_NOINLINE MatrixXd score_contributions_large_theta(const Eigen::Ref<const VectorXd>& params) const {
		const double theta = large_theta(params, m_p);
		const VectorXd eta = m_X * params.head(m_p);
		const std::vector<NbLargeThetaCountTerms> terms = count_terms_large_theta(theta);
		MatrixXd S = MatrixXd::Zero(m_n, m_p + 1);
		for (int i = 0; i < m_n; ++i) {
			const LargeThetaRow r = large_theta_row(i, theta, eta[i]);
			if (r.wi == 0.0) continue;
			S.row(i).head(m_p) = (r.wi * eta_score_large_theta(r)) * m_X.row(i);
			S(i, m_p) = r.wi * log_theta_score_large_theta(r, terms[r.slot]);
		}
		return S;
	}

	// Observed information, or (expected) its mean over the zero-truncated NB distribution of y: E(y) = mu / q0, and
	// the log(theta) entry is the mean squared log(theta) score.
	EDI_NB_NOINLINE MatrixXd information_large_theta(const Eigen::Ref<const VectorXd>& params, bool expected) {
		const double theta = large_theta(params, m_p);
		const VectorXd eta = m_X * params.head(m_p);
		const std::vector<NbLargeThetaCountTerms> terms = count_terms_large_theta(theta);
		VectorXd beta_weights = VectorXd::Zero(m_n), cross_weights = VectorXd::Zero(m_n);
		double h_tt = 0.0;
		for (int i = 0; i < m_n; ++i) {
			LargeThetaRow r = large_theta_row(i, theta, eta[i]);
			if (r.wi == 0.0) continue;
			if (expected) r.yi = r.mu / r.q0;
			const double odds0 = r.p0 / r.q0;
			const double c_eta = r.t * r.mu;
			beta_weights[i] = r.wi * c_eta * ((r.yi + theta) / (theta + r.mu) + odds0 * (r.t - c_eta / r.q0));
			// The first term's expectation is 0.
			cross_weights[i] = -r.wi * r.t * ((expected ? 0.0 : r.mu_ratio * ((r.yi - r.mu) - r.mu * odds0)) - r.mu * odds0 * r.l1 / r.q0);
			if (expected) {
				h_tt += r.wi * nb_expected_sq_dispersion_score_large(theta, r.mu, odds0 * r.l1, 1, &m_expected_terms) / r.q0;
			} else {
				const double l2 = nb_d2logp0_dlogtheta2_large(theta, r.mu, r.l1);
				h_tt -= r.wi * (terms[r.slot].d2 + l2 - r.yi * r.t * r.mu_ratio + odds0 * (l2 + r.l1 * r.l1 / r.q0));
			}
		}
		MatrixXd H(m_p + 1, m_p + 1);
		H.topLeftCorner(m_p, m_p) = weighted_crossprod(m_X, beta_weights);
		H.topRightCorner(m_p, 1).noalias() = m_X.transpose() * cross_weights;
		H.bottomLeftCorner(1, m_p) = H.topRightCorner(m_p, 1).transpose();
		H(m_p, m_p) = h_tt;
		return H;
	}

public:
	double expected_terms() const { return m_expected_terms; }

	TruncatedNegBinCount(const MatrixXd& X, const VectorXi& y, const VectorXd& weights = VectorXd())
		: m_X(X), m_y(y), m_n((int)X.rows()), m_p((int)X.cols()), m_y_slot(X.rows(), -1),
		  m_wt(weights.size() == X.rows() ? weights : VectorXd())
	{
		std::unordered_map<int, int> seen;
		for (int i = 0; i < m_n; ++i) {
			const int yi = m_y[i];
			auto it = seen.find(yi);
			if (it == seen.end()) {
				const int slot = (int)m_distinct_y.size();
				seen[yi] = slot;
				m_distinct_y.push_back((double)yi);
				m_lgamma_y1.push_back(std::lgamma((double)yi + 1.0));
				m_y_slot[i] = slot;
			} else {
				m_y_slot[i] = it->second;
			}
		}
		const int nd = (int)m_distinct_y.size();
		m_lgamma_yptheta.resize(nd);
		m_digamma_yptheta.resize(nd);
		m_trigamma_yptheta.resize(nd);
	}

	double operator()(const Eigen::Ref<const VectorXd>& params, Eigen::Ref<VectorXd> grad) {
		if (nb_use_large_theta_forms(params[m_p])) return value_gradient_large_theta(params, grad);
		const VectorXd beta = params.head(m_p);
		const double theta = std::exp(params[m_p]);
		const double log_r = std::log(theta);
		const double lgamma_r = std::lgamma(theta);
		const double digamma_r = fast_digamma(theta);

		VectorXd eta = (m_X * beta).array().min(700.0).matrix();
		VectorXd mu = eta.array().exp().max(kHnbMinMu).matrix();

		// Fill per-call distinct-y tables
		const int nd = (int)m_distinct_y.size();
		for (int k = 0; k < nd; ++k) {
			const double ypt = m_distinct_y[k] + theta;
			m_lgamma_yptheta[k]  = std::lgamma(ypt);
			m_digamma_yptheta[k] = fast_digamma(ypt);
		}

		double neg_ll = 0.0;
		VectorXd eta_score = VectorXd::Zero(m_n);
		double score_log_theta = 0.0;

		for (int i = 0; i < m_n; ++i) {
			const double wi = m_wt.size() ? m_wt[i] : 1.0;
			if (wi == 0.0) continue;
			const double neg_ll_before = neg_ll, score_before = score_log_theta;
			const double mu_i = mu[i];
			const double yi = m_distinct_y[m_y_slot[i]];
			const int slot = m_y_slot[i];
			const double denom = theta + mu_i;
			const double log_denom = std::log(denom);

			const HnbZeroProb zero = hnb_zero_prob(theta * (log_r - log_denom));
			const double p0 = zero.p0;
			const double trunc_denom = zero.q0;
			// log(1-p0) ≈ -p0 when p0 < 1e-7 (error < 5e-15); avoids std::log
			const double log_trunc_denom = (p0 < 1e-7) ? -p0 : std::log(trunc_denom);

			// Explicit NB log-PMF — replaces R::dnbinom_mu overhead
			const double log_mu_i = std::log(mu_i);
			neg_ll -= m_lgamma_yptheta[slot] - lgamma_r - m_lgamma_y1[slot]
			        + theta * (log_r - log_denom)
			        + yi * (log_mu_i - log_denom)
			        - log_trunc_denom;

			const double standard_eta_score = yi - mu_i * (yi + theta) / denom;
			const double trunc_eta_corr = -mu_i * p0 * theta / (trunc_denom * denom);
			eta_score[i] = standard_eta_score + trunc_eta_corr;

			const double dlogf_dr =
				m_digamma_yptheta[slot] - digamma_r +
				log_r - log_denom +
				1.0 - (yi + theta) / denom;
			const double dlogp0_dr = log_r - log_denom + 1.0 - theta / denom;
			score_log_theta += theta * (dlogf_dr + (p0 * dlogp0_dr) / trunc_denom);
			if (wi != 1.0) {
				neg_ll = neg_ll_before + wi * (neg_ll - neg_ll_before);
				score_log_theta = score_before + wi * (score_log_theta - score_before);
				eta_score[i] *= wi;
			}
		}

		grad.resize(m_p + 1);
		grad.head(m_p) = -(m_X.transpose() * eta_score);
		grad[m_p] = -score_log_theta;

		return neg_ll;
	}

	// v1.1.0-TODO-294, plan TODO-17: per-unit log-likelihood scores of the zero-truncated
	// NB count part in (beta, log theta), one row per positive count (the rows this object
	// was built on), times the case weight: row i is d log f_i / d(beta, log theta), so the
	// column sums are minus operator()'s gradient (same guards on mu and p0).
	MatrixXd score_contributions(const Eigen::Ref<const VectorXd>& params) const {
		if (nb_use_large_theta_forms(params[m_p])) return score_contributions_large_theta(params);
		const double theta = std::exp(params[m_p]);
		const double log_r = std::log(theta);
		const double digamma_r = fast_digamma(theta);
		const VectorXd eta = (m_X * params.head(m_p)).array().min(700.0).matrix();
		MatrixXd S = MatrixXd::Zero(m_n, m_p + 1);
		for (int i = 0; i < m_n; ++i) {
			const double wi = m_wt.size() ? m_wt[i] : 1.0;
			if (wi == 0.0) continue;
			const double mu_i = std::max(std::exp(eta[i]), kHnbMinMu);
			const double yi = m_distinct_y[m_y_slot[i]];
			const double denom = theta + mu_i;
			const double log_denom = std::log(denom);
			const HnbZeroProb zero = hnb_zero_prob(theta * (log_r - log_denom));
			const double p0 = zero.p0;
			const double trunc_denom = zero.q0;
			const double eta_score = yi - mu_i * (yi + theta) / denom - mu_i * p0 * theta / (trunc_denom * denom);
			const double dlogf_dr = fast_digamma(yi + theta) - digamma_r + log_r - log_denom + 1.0 - (yi + theta) / denom;
			const double dlogp0_dr = log_r - log_denom + 1.0 - theta / denom;
			S.row(i).head(m_p) = (wi * eta_score) * m_X.row(i);
			S(i, m_p) = wi * theta * (dlogf_dr + (p0 * dlogp0_dr) / trunc_denom);
		}
		return S;
	}

	MatrixXd hessian(const Eigen::Ref<const VectorXd>& params) {
		if (nb_use_large_theta_forms(params[m_p])) return information_large_theta(params, false);
		const int total_p = m_p + 1;
		MatrixXd H = MatrixXd::Zero(total_p, total_p);
		const VectorXd beta = params.head(m_p);
		const double r = std::exp(params[m_p]);
		const double log_r = std::log(r);
		const double digamma_r = fast_digamma(r);
		const double trigamma_r = fast_trigamma(r);
		VectorXd eta = (m_X * beta).array().min(700.0).matrix();
		VectorXd beta_weights = VectorXd::Zero(m_n);
		VectorXd cross_weights = VectorXd::Zero(m_n);

		// Fill per-call distinct-y tables for hessian
		const int nd = (int)m_distinct_y.size();
		Eigen::ArrayXd ypt_arr(nd);
		for (int k = 0; k < nd; ++k) {
			const double ypt = m_distinct_y[k] + r;
			ypt_arr[k] = ypt;
			m_digamma_yptheta[k] = fast_digamma(ypt);
		}
		Eigen::Map<Eigen::ArrayXd>(m_trigamma_yptheta.data(), nd) = fast_trigamma_vec(ypt_arr);

		for (int i = 0; i < m_n; ++i) {
			const double wi = m_wt.size() ? m_wt[i] : 1.0;
			if (wi == 0.0) continue;
			const double mu_i = std::max(std::exp(eta[i]), kHnbMinMu);
			const double yi = m_distinct_y[m_y_slot[i]];
			const int slot = m_y_slot[i];
			const double denom = r + mu_i;
			const double denom_sq = denom * denom;
			const double log_denom = std::log(denom);

			const HnbZeroProb zero = hnb_zero_prob(r * (log_r - log_denom));
			const double p0 = zero.p0;
			const double q0 = zero.q0;

			const double c_eta = r * mu_i / denom;
			const double dlogp0_dr = log_r - log_denom + 1.0 - r / denom;

			const double d_score_eta_d_eta =
				- (yi + r) * r * mu_i / denom_sq
				- r * r * mu_i * p0 / (denom_sq * q0)
				+ c_eta * c_eta * p0 / (q0 * q0);
			beta_weights[i] = -wi * d_score_eta_d_eta;

			const double d_score_eta_d_log_r =
				r * mu_i * (yi - mu_i) / denom_sq
				- r * mu_i * mu_i * p0 / (denom_sq * q0)
				- r * r * mu_i * p0 * dlogp0_dr / (denom * q0 * q0);
			cross_weights[i] = -wi * d_score_eta_d_log_r;

			const double dlogf_dr =
				m_digamma_yptheta[slot] - digamma_r +
				log_r - log_denom +
				1.0 - (yi + r) / denom;
			const double d2logf_dr2 =
				m_trigamma_yptheta[slot] - trigamma_r +
				1.0 / r - 1.0 / denom + (yi - mu_i) / denom_sq;
			const double d2logp0_dr2 = 1.0 / r - 1.0 / denom - mu_i / denom_sq;
			const double p0_over_q0 = p0 / q0;
			const double d_score_log_r_d_log_r =
				r * (dlogf_dr + p0_over_q0 * dlogp0_dr) +
				r * r * (
					d2logf_dr2 +
					p0 * dlogp0_dr * dlogp0_dr / (q0 * q0) +
					p0_over_q0 * d2logp0_dr2
				);
			H(m_p, m_p) -= wi * d_score_log_r_d_log_r;
		}

		H.topLeftCorner(m_p, m_p).noalias() = weighted_crossprod(m_X, beta_weights);
		H.topRightCorner(m_p, 1).noalias() = m_X.transpose() * cross_weights;
		H.bottomLeftCorner(1, m_p) = H.topRightCorner(m_p, 1).transpose();
		return H;
	}

	// Expected information: the observed one-row Hessian (hessian() above) averaged over the
	// zero-truncated NB distribution of y at each row's mu. That Hessian is linear in y except
	// through digamma(y + r) and trigamma(y + r), so the series only needs four scalar sums per
	// row (sum p, sum p*y, sum p*digamma(y + r), sum p*trigamma(y + r)) over the same truncated
	// terms and stopping rule. v1.0.6-TODO-229: this used to build a one-row model and a full
	// Hessian for every term, and the Newton-decrement finish calls it whenever the observed
	// Hessian is not positive definite, so randomization-CI bound searches over extreme shifts
	// (large mu, long series) took minutes to hours.
	// v1.1.0-TODO-344: only short rows are summed; a row whose series would be long (or p0 near 1) uses
	// hnb_expected_row_long(), which gives the same quantities. Short rows cover the Poisson limit (large theta), where rounding decides
	// whether this matrix is positive definite: they keep the series so that those fits do not change.
	MatrixXd expected_hessian(const Eigen::Ref<const VectorXd>& params) {
		if (nb_use_large_theta_forms(params[m_p])) return information_large_theta(params, true);
		const int total_p = m_p + 1;
		MatrixXd H = MatrixXd::Zero(total_p, total_p);
		const VectorXd beta = params.head(m_p);
		const double r = std::exp(params[m_p]);
		const double log_r = std::log(r);
		const double digamma_r = fast_digamma(r);
		const double trigamma_r = fast_trigamma(r);
		VectorXd eta = (m_X * beta).array().min(700.0).matrix();
		VectorXd beta_weights = VectorXd::Zero(m_n);
		VectorXd cross_weights = VectorXd::Zero(m_n);
		double h_rr = 0.0;

		for (int i = 0; i < m_n; ++i) {
			const double wi = m_wt.size() ? m_wt[i] : 1.0;
			if (wi == 0.0) continue;
			const double mu_i = std::max(std::exp(eta[i]), kHnbMinMu);
			// Series weights (unchanged): zero-truncated NB probabilities.
			const double p0_series = std::pow(r / (r + mu_i), r);
			const double q_pos = std::max(1.0 - p0_series, 1e-12);
			const double sd = std::sqrt(mu_i + mu_i * mu_i / r);
			// About where the tail (geometric with ratio mu / (mu + r)) has fallen below 1e-10.
			if (!(mu_i + 12.0 * sd + 23.0 * (1.0 + mu_i / r) <= kHnbMaxSeriesTerms) ||
				hnb_zero_prob_near_one(r * (log_r - std::log(r + mu_i)))) {
				const HnbExpectedRow row = hnb_expected_row_long(r, mu_i);
				m_expected_terms += row.n_nodes;
				beta_weights[i] = wi * row.eta_eta;
				cross_weights[i] = wi * row.eta_log_r;
				h_rr += wi * row.log_r_log_r;
				continue;
			}
			// Bound in double before the int cast: at eta near 700, mu_i + 12 sd overflows int.
			const double soft_bound = std::min(std::ceil(mu_i + 12.0 * sd), 1e6);
			const int soft_min_y = std::max(20, static_cast<int>(soft_bound));
			const int max_y = std::max(soft_min_y, 10000);
			double cum = 0.0, s_y = 0.0, s_dig = 0.0, s_trig = 0.0;
			for (int yv = 1; yv <= max_y; ++yv) {
				m_expected_terms += 1.0;
				const double prob = fast_dnbinom_mu(static_cast<double>(yv), r, mu_i, false) / q_pos;
				if (prob > 0.0 && std::isfinite(prob)) {
					const double ypt = static_cast<double>(yv) + r;
					cum += prob;
					s_y += prob * yv;
					s_dig += prob * fast_digamma(ypt);
					s_trig += prob * fast_trigamma(ypt);
				}
				// Past mu + 12 sd the remaining terms are negligible; at a huge theta rounding can
				// stall cum just short of 1 - 1e-10, which ran every row to max_y.
				if (yv >= soft_min_y && (1.0 - cum < 1e-10 || !(prob > 1e-16))) break;
			}
			if (!(cum > 0.0)) continue;

			// hessian()'s row terms with y replaced by the sums above.
			const double denom = r + mu_i;
			const double denom_sq = denom * denom;
			const double log_denom = std::log(denom);
			double p0 = std::exp(r * (log_r - log_denom));
			p0 = std::min(std::max(p0, 1e-12), 1.0 - 1e-12);
			const double q0 = 1.0 - p0;
			const double c_eta = r * mu_i / denom;
			const double dlogp0_dr = log_r - log_denom + 1.0 - r / denom;
			const double p0_over_q0 = p0 / q0;

			// -d score_eta / d eta = (y + r) r mu / denom^2 + r^2 mu p0 / (denom^2 q0) - c_eta^2 p0 / q0^2
			beta_weights[i] = wi * ((s_y + r * cum) * r * mu_i / denom_sq +
				cum * (r * r * mu_i * p0 / (denom_sq * q0) - c_eta * c_eta * p0 / (q0 * q0)));
			// -d score_eta / d log r
			cross_weights[i] = -wi * (
				r * mu_i * (s_y - mu_i * cum) / denom_sq -
				cum * (r * mu_i * mu_i * p0 / (denom_sq * q0) + r * r * mu_i * p0 * dlogp0_dr / (denom * q0 * q0))
			);
			const double d2logp0_dr2 = 1.0 / r - 1.0 / denom - mu_i / denom_sq;
			const double e_dlogf_dr = s_dig - cum * digamma_r + cum * (log_r - log_denom + 1.0) - (s_y + r * cum) / denom;
			const double e_d2logf_dr2 = s_trig - cum * trigamma_r + cum * (1.0 / r - 1.0 / denom) + (s_y - mu_i * cum) / denom_sq;
			h_rr -= wi * (r * (e_dlogf_dr + cum * p0_over_q0 * dlogp0_dr) +
				r * r * (e_d2logf_dr2 + cum * (p0 * dlogp0_dr * dlogp0_dr / (q0 * q0) + p0_over_q0 * d2logp0_dr2)));
		}

		H.topLeftCorner(m_p, m_p).noalias() = weighted_crossprod(m_X, beta_weights);
		H.topRightCorner(m_p, 1).noalias() = m_X.transpose() * cross_weights;
		H.bottomLeftCorner(1, m_p) = H.topRightCorner(m_p, 1).transpose();
		H(m_p, m_p) = h_rr;
		return (H + H.transpose()) / 2.0;
	}
};

}

// Rcpp-free internal-only carrier (never returned to R) -- ResultMap's
// variant has no Eigen::VectorXi alternative, so y_pos travels as a
// VectorXd and every consumer below casts it back to VectorXi.
static edi::ResultMap build_positive_hurdle_negbin_data(const Eigen::Ref<const MatrixXd>& X,
											  const Eigen::Ref<const VectorXd>& y) {
	std::vector<int> pos_rows;
	for (int i = 0; i < X.rows(); ++i) {
		if (y[i] > 0.0) pos_rows.push_back(i);
	}

	const int p = (int)X.cols();
	MatrixXd X_pos((int)pos_rows.size(), p);
	VectorXd y_pos((int)pos_rows.size());
	for (size_t k = 0; k < pos_rows.size(); ++k) {
		const int i = pos_rows[k];
		X_pos.row(k) = X.row(i);
		y_pos[k] = y[i];
	}
	return edi::ResultMap().set("X_pos", X_pos).set("y_pos", y_pos);
}

// Portable core. Unifies fast_hurdle_negbin_cpp (plain fit) and
// fast_hurdle_negbin_with_var_cpp (fit + ssq_b_j/ssq_b_2 for both the count
// and hurdle components) below into one call -- the with-var branch reuses
// the SAME fit results (observed_information / hurdle_XtWX) computed in this
// same call instead of round-tripping through an R list and potentially
// re-fitting the hurdle logistic regression a second time, as the original
// R-facing fast_hurdle_negbin_with_var_cpp did.
// v1.1.0-TODO-321: case-weighted hurdle NB (weights == nullptr is the unweighted fit;
// zero-weight rows drop out of both parts). fast_hurdle_negbin_internal below keeps
// its signature (the Python binding declares it).
edi::ResultMap fast_hurdle_negbin_weighted_internal(
	const Eigen::Ref<const Eigen::MatrixXd>& X,
	const Eigen::Ref<const Eigen::VectorXd>& y,
	const Eigen::Ref<const Eigen::MatrixXd>& X_hurdle,
	std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
	bool smart_cold_start = true,
	int maxit = 1000,
	double tol = 1e-8,
	std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
	std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
	std::string optimization_alg = "lbfgs",
	std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt,
	std::optional<Eigen::MatrixXd> warm_start_hurdle_fisher_info = std::nullopt,
	bool estimate_only = false,
	int j = 2,
	const Eigen::VectorXd* weights = nullptr
) {
	const int n = (int)X.rows();
	if (weights != nullptr && weights->size() != n) weights = nullptr;
	auto row_weight = [&](int i) { return weights != nullptr ? (*weights)[i] : 1.0; };
	const int p = (int)X.cols();
	const int p_hurdle = (int)X_hurdle.cols();
	if (warm_start_params.has_value()) {
		if (warm_start_params->size() != p + 1)
			throw std::invalid_argument("warm_start_params must have length ncol(X) + 1");
		if (!warm_start_params->allFinite())
			throw std::invalid_argument("warm_start_params must contain only finite values");
	}
	if (warm_start_fisher_info.has_value()) {
		if (warm_start_fisher_info->rows() != p + 1 || warm_start_fisher_info->cols() != p + 1)
			throw std::invalid_argument("warm_start_fisher_info must be square with ncol(X) + 1 rows");
		if (!warm_start_fisher_info->allFinite())
			throw std::invalid_argument("warm_start_fisher_info must contain only finite values");
	}
	std::string alg = normalize_optimizer_algorithm(optimization_alg, "lbfgs", false);
	FixedParamSpec count_fixed_spec = make_fixed_param_spec(p + 1, fixed_idx, fixed_values);

	VectorXd y_pos_ind = (y.array() > 0.0).cast<double>();
	// Variation among the rows that carry weight.
	double pos_w = 0.0, zero_w = 0.0;
	for (int i = 0; i < n; ++i) (y_pos_ind[i] > 0.0 ? pos_w : zero_w) += row_weight(i);
	Eigen::VectorXd hurdle_b = Eigen::VectorXd::Constant(p_hurdle, std::numeric_limits<double>::quiet_NaN());
	Eigen::MatrixXd hurdle_XtWX;
	Eigen::MatrixXd hurdle_vcov;
	bool hurdle_converged = false;
	const bool hurdle_has_variation = weights != nullptr ? (pos_w > 0.0 && zero_w > 0.0)
		: (y_pos_ind.size() > 0 && y_pos_ind.minCoeff() < y_pos_ind.maxCoeff());

	if (hurdle_has_variation) {
		// Fit the binary part on a well-conditioned basis. Centering requires
		// an intercept; without one, rescaling alone preserves the model.
		Eigen::MatrixXd scaled, to_original, to_fit;
		if (X_hurdle.allFinite() && n > 1) {
			int intercept = -1;
			for (int k = 0; k < p_hurdle && intercept < 0; ++k) {
				const double first = X_hurdle(0, k);
				if (first != 0.0 && (X_hurdle.col(k).array() == first).all()) intercept = k;
			}
			for (int k = 0; k < p_hurdle; ++k) {
				const auto column = X_hurdle.col(k).array();
				const double mean = column.mean();
				const double sd = (column - mean).matrix().stableNorm() / std::sqrt(n - 1.0);
				if (!std::isfinite(sd) || sd <= 1e-12 * std::max(1.0, std::abs(mean))) continue;
				if (sd >= 0.01 && sd <= 100.0 && std::abs(mean) <= 100.0 * std::max(1.0, sd)) continue;
				if (scaled.size() == 0) {
					scaled = X_hurdle;
					to_original = Eigen::MatrixXd::Identity(p_hurdle, p_hurdle);
					to_fit = to_original;
				}
				const double center = intercept >= 0 ? mean : 0.0;
				const double scale = intercept >= 0 ? sd : std::hypot(sd, mean);
				scaled.col(k).array() = (column - center) / scale;
				to_original(k, k) = 1.0 / scale;
				to_fit(k, k) = scale;
				if (intercept >= 0) {
					const double shift = center / X_hurdle(0, intercept);
					to_original(intercept, k) = -shift / scale;
					to_fit(intercept, k) = shift;
				}
			}
		}
		const bool rescaled = scaled.size() != 0;
		const Eigen::Ref<const Eigen::MatrixXd> hurdle_design = rescaled
			? Eigen::Ref<const Eigen::MatrixXd>(scaled) : X_hurdle;
		if (rescaled && warm_start_hurdle_fisher_info.has_value()) {
			require_square_matrix(warm_start_hurdle_fisher_info, p_hurdle, "warm_start_fisher_info");
			*warm_start_hurdle_fisher_info =
				(to_original.transpose() * *warm_start_hurdle_fisher_info * to_original).eval();
		}
		ModelResult hurdle_res = fast_logistic_regression_internal(
			hurdle_design, y_pos_ind, weights != nullptr ? Eigen::VectorXd(*weights) : Eigen::VectorXd(),
			std::nullopt, true, 100, 1e-8, std::nullopt, std::nullopt, alg, std::nullopt,
			warm_start_hurdle_fisher_info,
			estimate_only);
		hurdle_b = hurdle_res.b;
		hurdle_XtWX = hurdle_res.XtWX;
		hurdle_converged = hurdle_res.converged;
		if (rescaled) {
			hurdle_b = (to_original * hurdle_b).eval();
			if (hurdle_XtWX.rows() == p_hurdle) {
				// Invert before returning to the potentially ill-conditioned input basis.
				bool invertible = false;
				hurdle_vcov = invert_free_information(hurdle_XtWX, invertible);
				if (invertible) hurdle_vcov = (to_original * hurdle_vcov * to_original.transpose()).eval();
				hurdle_XtWX = (to_fit.transpose() * hurdle_XtWX * to_fit).eval();
			}
		}
	}

	std::vector<int> pos_rows;
	for (int i = 0; i < n; ++i) {
		if (y[i] > 0.0 && row_weight(i) > 0.0) pos_rows.push_back(i);
	}

	auto add_hurdle_variance = [&](edi::ResultMap& rm) {
		double hurdle_ssq_b_j = std::numeric_limits<double>::quiet_NaN();
		double hurdle_ssq_b_2 = std::numeric_limits<double>::quiet_NaN();
		if (hurdle_vcov.size() != 0) {
			if (j > 0 && j <= p_hurdle) hurdle_ssq_b_j = hurdle_vcov(j - 1, j - 1);
			if (p_hurdle >= 2) hurdle_ssq_b_2 = hurdle_vcov(1, 1);
			rm.set("hurdle_vcov", hurdle_vcov);
		} else if (hurdle_has_variation && hurdle_XtWX.allFinite() && hurdle_XtWX.rows() == p_hurdle) {
			FixedParamSpec hurdle_spec = make_fixed_param_spec(p_hurdle, std::nullopt, std::nullopt);
			MatrixXd info_free = subset_matrix(hurdle_XtWX, hurdle_spec.free_idx, hurdle_spec.free_idx);
			auto hurdle_free_idx_of = [&](int k) -> int {
				for (int jj = 0; jj < (int)hurdle_spec.free_idx.size(); ++jj)
					if (hurdle_spec.free_idx[jj] == k) return jj + 1;
				return -1;
			};
			int hfree_j = (j > 0 && j <= p_hurdle) ? hurdle_free_idx_of(j - 1) : -1;
			if (hfree_j > 0) hurdle_ssq_b_j = compute_diagonal_inverse_entry(info_free, hfree_j);
			int hfree_2 = (p_hurdle >= 2) ? hurdle_free_idx_of(1) : -1;
			if (hfree_2 > 0) hurdle_ssq_b_2 = compute_diagonal_inverse_entry(info_free, hfree_2);
		}
		rm.set("hurdle_ssq_b_j", hurdle_ssq_b_j);
		rm.set("hurdle_ssq_b_2", hurdle_ssq_b_2);
	};

	if (static_cast<int>(pos_rows.size()) <= p) {
		edi::ResultMap rm = edi::ResultMap()
			.set("b", Eigen::VectorXd::Constant(p, std::numeric_limits<double>::quiet_NaN()))
			.set("theta_hat", std::numeric_limits<double>::quiet_NaN())
			.set("converged", false)
			.set("hit_iteration_cap", false)
			.set("dispersion_at_poisson_boundary", false)
			.set("hurdle_b", hurdle_b)
			.set("hurdle_converged", hurdle_converged)
			.set("failure_message", std::string("fewer positive observations than count-model parameters"));
		if (!estimate_only) {
			rm.set("ssq_b_j", std::numeric_limits<double>::quiet_NaN());
			rm.set("ssq_b_2", std::numeric_limits<double>::quiet_NaN());
			add_hurdle_variance(rm);
		}
		return rm;
	}

	MatrixXd X_pos((int)pos_rows.size(), p);
	VectorXi y_pos((int)pos_rows.size());
	VectorXd w_pos = weights != nullptr ? VectorXd((int)pos_rows.size()) : VectorXd();
	for (size_t k = 0; k < pos_rows.size(); ++k) {
		const int i = pos_rows[k];
		X_pos.row(k) = X.row(i);
		y_pos[k] = static_cast<int>(y[i]);
		if (weights != nullptr) w_pos[k] = (*weights)[i];
	}

	std::vector<VectorXd> start_candidates = make_truncated_negbin_candidate_starts(X_pos, y_pos);
	VectorXd params = start_candidates.front();
	if (warm_start_params.has_value()) {
		params = *warm_start_params;
	} else if (!smart_cold_start) {
		params.setZero();
		params[p] = std::log(1.0);
	}

	TruncatedNegBinCount fun(X_pos, y_pos, w_pos);

	Eigen::MatrixXd info_start;
	const Eigen::MatrixXd* info_start_ptr = nullptr;
	if (warm_start_fisher_info.has_value()) {
		info_start = *warm_start_fisher_info;
		info_start_ptr = &info_start;
	}

	std::string failure_message;
	LikelihoodFitResult fit = fit_truncated_negbin_with_fallback(
		fun,
		params,
		count_fixed_spec,
		maxit,
		tol,
		alg,
		info_start_ptr,
		nullptr,
		&start_candidates,
		&failure_message
	);
	const bool accepted_poisson_boundary = accept_negbin_poisson_boundary_convergence(
		fun, count_fixed_spec, p, tol, fit);
	if (accepted_poisson_boundary) failure_message.clear();
	params = fit.params;
	double neg_ll = fit.value;
	bool converged = fit.converged;

	VectorXd beta = params.head(p);
	double theta_hat = std::exp(params[p]);

	if (estimate_only) {
		return edi::ResultMap()
			.set("b", beta)
			.set("theta_hat", theta_hat)
			.set("converged", converged)
			.set("num_iter", fit.niter)
			.set("hit_iteration_cap", fit.hit_iteration_cap)
			.set("gradient_norm", fit.gradient_norm)
			.set("min_eigenvalue_information", fit.min_eigenvalue_information)
			.set("dispersion_at_poisson_boundary", fit.dispersion_at_poisson_boundary)
			.set("hurdle_b", hurdle_b)
			.set("hurdle_converged", hurdle_converged)
			.set("neg_ll", neg_ll)
			.set("failure_message", failure_message);
	}

	MatrixXd observed_information = fun.hessian(params);
	MatrixXd neg_observed_information = -observed_information;
	// DECISION-v1.1.0-TODO-311a: `fisher_information` is the expected information of the
	// zero-truncated NB count part (expected_hessian(): the observed one-row Hessian averaged over
	// the truncated NB distribution of y at each row's mu, at these parameters). It used to hold
	// the observed matrix under the Fisher name. Standard errors stay on the observed information.
	MatrixXd expected_information = fun.expected_hessian(params);

	edi::ResultMap rm = edi::ResultMap()
		.set("b", beta)
		.set("theta_hat", theta_hat)
		.set("converged", converged)
		.set("num_iter", fit.niter)
		.set("hit_iteration_cap", fit.hit_iteration_cap)
		.set("gradient_norm", fit.gradient_norm)
		.set("min_eigenvalue_information", fit.min_eigenvalue_information)
		.set("dispersion_at_poisson_boundary", fit.dispersion_at_poisson_boundary)
		.set("hurdle_b", hurdle_b)
		.set("hurdle_converged", hurdle_converged)
		.set("observed_information", observed_information)
		.set("fisher_information", expected_information)
		.set("expected_information", expected_information)
		.set("expected_information_terms", fun.expected_terms())
		.set("information", observed_information)
		.set("information_type", std::string("observed"))
		.set("hessian", neg_observed_information)
		.set("hurdle_fisher_information", hurdle_XtWX)
		.set("failure_message", failure_message);

	double ssq_b_j = std::numeric_limits<double>::quiet_NaN();
	double ssq_b_2 = std::numeric_limits<double>::quiet_NaN();
	if (std::isfinite(theta_hat) && p >= j && observed_information.allFinite() && observed_information.rows() == p + 1) {
		FixedParamSpec information_spec = negbin_information_spec(
			count_fixed_spec, p, fit.dispersion_at_poisson_boundary);
		MatrixXd H_free = subset_matrix(observed_information, information_spec.free_idx, information_spec.free_idx);
		auto cnt_free_idx_of = [&](int k) -> int {
			for (int jj = 0; jj < (int)information_spec.free_idx.size(); ++jj)
				if (information_spec.free_idx[jj] == k) return jj + 1;
			return -1;
		};
		int cfree_j = (j > 0 && j <= p + 1) ? cnt_free_idx_of(j - 1) : -1;
		if (cfree_j > 0) ssq_b_j = compute_diagonal_inverse_entry(H_free, cfree_j);
		int cfree_2 = (p >= 2) ? cnt_free_idx_of(1) : -1;
		if (cfree_2 > 0) ssq_b_2 = compute_diagonal_inverse_entry(H_free, cfree_2);
	}
	rm.set("ssq_b_j", ssq_b_j);
	rm.set("ssq_b_2", ssq_b_2);
	add_hurdle_variance(rm);

	return rm;
}

edi::ResultMap fast_hurdle_negbin_internal(
	const Eigen::Ref<const Eigen::MatrixXd>& X,
	const Eigen::Ref<const Eigen::VectorXd>& y,
	const Eigen::Ref<const Eigen::MatrixXd>& X_hurdle,
	std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
	bool smart_cold_start = true,
	int maxit = 1000,
	double tol = 1e-8,
	std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
	std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
	std::string optimization_alg = "lbfgs",
	std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt,
	std::optional<Eigen::MatrixXd> warm_start_hurdle_fisher_info = std::nullopt,
	bool estimate_only = false,
	int j = 2
) {
	return fast_hurdle_negbin_weighted_internal(X, y, X_hurdle, warm_start_params, smart_cold_start, maxit, tol,
		fixed_idx, fixed_values, optimization_alg, warm_start_fisher_info, warm_start_hurdle_fisher_info,
		estimate_only, j, nullptr);
}

// Portable core for the count-only truncated negative binomial fit (no
// hurdle component), mirroring fast_truncated_negbin_count_cpp below. Its
// final "score" field reuses the same TruncatedNegBinCount `fun` object
// already built here, instead of the original's approach of re-parsing X/y
// from SEXP a second time via get_hurdle_negbin_count_score_cpp.
edi::ResultMap fast_truncated_negbin_count_internal(
	const Eigen::Ref<const Eigen::MatrixXd>& X,
	const Eigen::Ref<const Eigen::VectorXd>& y,
	std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
	bool smart_cold_start = true,
	bool estimate_only = false,
	int maxit = 1000,
	double tol = 1e-8,
	std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
	std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
	std::string optimization_alg = "lbfgs",
	std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt
) {
	optimization_alg = normalize_optimizer_algorithm(optimization_alg, "lbfgs", false);
	validate_truncated_negbin_inputs(X, y, warm_start_params, warm_start_fisher_info, fixed_idx, fixed_values);

	edi::ResultMap pos = build_positive_hurdle_negbin_data(X, y);
	MatrixXd X_pos = *pos.get_if<Eigen::MatrixXd>("X_pos");
	VectorXi y_pos = pos.get_if<Eigen::VectorXd>("y_pos")->cast<int>();
	const int p = (int)X_pos.cols();
	if (X_pos.rows() <= p) {
		return edi::ResultMap()
			.set("b", Eigen::VectorXd::Constant(p, std::numeric_limits<double>::quiet_NaN()))
			.set("params", Eigen::VectorXd::Constant(p + 1, std::numeric_limits<double>::quiet_NaN()))
			.set("converged", false)
			.set("hit_iteration_cap", false)
			.set("dispersion_at_poisson_boundary", false)
			.set("neg_ll", std::numeric_limits<double>::quiet_NaN());
	}

	std::vector<VectorXd> start_candidates = make_truncated_negbin_candidate_starts(X_pos, y_pos);
	VectorXd heuristic_start = start_candidates.front();
	VectorXd params = heuristic_start;
	if (warm_start_params.has_value()) {
		params = *warm_start_params;
	} else if (!smart_cold_start) {
		params.setZero();
		params[p] = std::log(1.0);
	}
	std::string start_error;
	if (!validate_start_vector(params, p + 1, &start_error)) {
		throw std::invalid_argument(start_error);
	}

	FixedParamSpec fixed_spec = make_fixed_param_spec(p + 1, fixed_idx, fixed_values);
	TruncatedNegBinCount fun(X_pos, y_pos);

	Eigen::MatrixXd info_start;
	const Eigen::MatrixXd* info_start_ptr = nullptr;
	if (warm_start_fisher_info.has_value()) {
		info_start = *warm_start_fisher_info;
		info_start_ptr = &info_start;
	}

	std::string failure_message;
	LikelihoodFitResult fit = fit_truncated_negbin_with_fallback(
		fun,
		params,
		fixed_spec,
		maxit,
		tol,
		optimization_alg,
		info_start_ptr,
		&heuristic_start,
		&start_candidates,
		&failure_message
	);
	const bool accepted_poisson_boundary = accept_negbin_poisson_boundary_convergence(
		fun, fixed_spec, p, tol, fit);
	if (accepted_poisson_boundary) failure_message.clear();
	if (!fit.converged && fit.params.size() == params.size()) {
		if (!fit.params.allFinite()) {
			fit.params = params;
		}
	}
	if (fit.params.size() != p + 1 || !fit.params.allFinite()) {
		return edi::ResultMap()
			.set("b", Eigen::VectorXd::Constant(p, std::numeric_limits<double>::quiet_NaN()))
			.set("params", Eigen::VectorXd::Constant(p + 1, std::numeric_limits<double>::quiet_NaN()))
			.set("converged", false)
			.set("hit_iteration_cap", false)
			.set("dispersion_at_poisson_boundary", false)
			.set("neg_ll", std::numeric_limits<double>::quiet_NaN())
			.set("failure_message", failure_message);
	}

	params = fit.params;
	VectorXd beta = params.head(p);
	if (estimate_only) {
		return edi::ResultMap()
			.set("b", beta)
			.set("params", params)
			.set("converged", fit.converged)
			.set("num_iter", fit.niter)
			.set("hit_iteration_cap", fit.hit_iteration_cap)
			.set("gradient_norm", fit.gradient_norm)
			.set("min_eigenvalue_information", fit.min_eigenvalue_information)
			.set("dispersion_at_poisson_boundary", fit.dispersion_at_poisson_boundary)
			.set("neg_ll", fit.value)
			.set("failure_message", failure_message);
	}

	MatrixXd observed_information = fun.hessian(params);
	MatrixXd neg_observed_information = -observed_information;
	// DECISION-v1.1.0-TODO-311a: the expected information of the truncated NB at these
	// parameters (the null fit when fixed_idx is given), which the score test uses by default.
	MatrixXd expected_information = fun.expected_hessian(params);
	edi::ResultMap out = edi::ResultMap()
		.set("b", beta)
		.set("params", params)
		.set("converged", fit.converged)
		.set("num_iter", fit.niter)
		.set("hit_iteration_cap", fit.hit_iteration_cap)
		.set("gradient_norm", fit.gradient_norm)
		.set("min_eigenvalue_information", fit.min_eigenvalue_information)
		.set("dispersion_at_poisson_boundary", fit.dispersion_at_poisson_boundary)
		.set("neg_ll", fit.value)
		.set("observed_information", observed_information)
		.set("fisher_information", expected_information)
		.set("expected_information", expected_information)
		.set("expected_information_terms", fun.expected_terms())
		.set("information", observed_information)
		.set("information_type", std::string("observed"))
		.set("hessian", neg_observed_information)
		.set("failure_message", failure_message);
	if (!fit.converged) {
		return out;
	}

	VectorXd grad(params.size());
	fun(params, grad);
	out.set("score", VectorXd(-grad));
	return out;
}

#ifndef EDI_CORE_ONLY
namespace {
// v1.0.6-TODO-140 (4), 2026-11-19: argument checks for the exported hurdle
// negative-binomial fits. Without them a y of length 0 or an X_hurdle with fewer
// rows than X read past the end of y / X_hurdle and returned a "converged" fit of
// garbage. Named hnb_* because a unity build puts several kernels' anonymous
// namespaces in one translation unit.
inline void hnb_check_kernel_inputs(SEXP y, Eigen::Index n_X, Eigen::Index n_X_hurdle, const char* kernel) {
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
	if (n_X_hurdle >= 0 && n_X_hurdle != n_X) {
		Rcpp::stop("%s: X_hurdle has %d rows but X has %d rows", kernel, (int)n_X_hurdle, (int)n_X);
	}
}

// v1.1.0-TODO-294, plan TODO-17: sandwich_parts of a hurdle NB fit (likelihood_sandwich_parts.h)
// over (beta, log theta, gamma): the count part's per-unit zero-truncated NB scores (zero on
// the y = 0 rows), the zero part's logistic scores w_i (1{y_i > 0} - p_i) x_i, and the joint
// bread. The hurdle likelihood factorizes, so the joint observed information is
// block-diagonal and the bread joins the two blocks the fit already inverts: the count
// part's free block (log theta dropped where the fit's own variance drops it: fixed, or at
// the Poisson boundary) and the zero part's logistic covariance (hurdle_vcov when the zero
// part was fitted on a rescaled basis, else the inverse of hurdle_fisher_information).
List hnb_sandwich_parts(const Eigen::Ref<const Eigen::MatrixXd>& X, const Eigen::Ref<const Eigen::VectorXd>& y,
                        const Eigen::Ref<const Eigen::MatrixXd>& X_hurdle, const edi::ResultMap& res,
                        const std::optional<Eigen::VectorXi>& fixed_idx,
                        const std::optional<Eigen::VectorXd>& fixed_values,
                        const Eigen::VectorXd* weights) {
	const std::string model = "hurdle_negbin";
	auto unavailable = [&](const std::string& reason) {
		return edi::to_rcpp_list(edi_lik_sandwich::likelihood_sandwich_parts_unavailable(model, reason));
	};
	const int n = (int)X.rows(), p = (int)X.cols(), p_h = (int)X_hurdle.cols();
	const Eigen::VectorXd* b = res.get_if<Eigen::VectorXd>("b");
	const double* theta_hat = res.get_if<double>("theta_hat");
	const Eigen::VectorXd* hurdle_b = res.get_if<Eigen::VectorXd>("hurdle_b");
	const Eigen::MatrixXd* count_info = res.get_if<Eigen::MatrixXd>("observed_information");
	const bool* at_boundary = res.get_if<bool>("dispersion_at_poisson_boundary");
	if (b == nullptr || theta_hat == nullptr || count_info == nullptr || !b->allFinite() || !std::isfinite(*theta_hat))
		return unavailable("the count part was not fitted");
	if (hurdle_b == nullptr || !hurdle_b->allFinite())
		return unavailable("the zero part was not fitted (no variation in y > 0)");

	// Zero part: covariance and information in the original basis.
	Eigen::MatrixXd hurdle_vcov, hurdle_info;
	if (const Eigen::MatrixXd* hv = res.get_if<Eigen::MatrixXd>("hurdle_vcov")) hurdle_vcov = *hv;
	if (const Eigen::MatrixXd* hi = res.get_if<Eigen::MatrixXd>("hurdle_fisher_information")) hurdle_info = *hi;
	if (hurdle_info.rows() != p_h || hurdle_info.cols() != p_h || !hurdle_info.allFinite())
		return unavailable("the zero part's information is not available");
	if (hurdle_vcov.size() == 0) {
		bool invertible = false;
		hurdle_vcov = invert_free_information(hurdle_info, invertible);
		if (!invertible) return unavailable("the zero part's information is not invertible");
	}
	if (!hurdle_vcov.allFinite()) return unavailable("the zero part's information is not invertible");

	// Count part: the free block of the observed information and its inverse.
	const FixedParamSpec count_fixed_spec = make_fixed_param_spec(p + 1, fixed_idx, fixed_values);
	const FixedParamSpec information_spec = negbin_information_spec(
		count_fixed_spec, p, at_boundary != nullptr && *at_boundary);
	if (count_info->rows() != p + 1 || !count_info->allFinite())
		return unavailable("the count part's information is not available");
	const Eigen::MatrixXd H_free = subset_matrix(*count_info, information_spec.free_idx, information_spec.free_idx);
	bool count_invertible = false;
	const Eigen::MatrixXd cov_free = invert_free_information(H_free, count_invertible);
	if (!count_invertible || !cov_free.allFinite())
		return unavailable("the count part's observed information is not invertible");

	// Per-unit scores over all p + 1 + p_h parameters.
	auto row_weight = [&](int i) { return weights != nullptr ? (*weights)[i] : 1.0; };
	std::vector<int> pos_rows;
	for (int i = 0; i < n; ++i)
		if (y[i] > 0.0 && row_weight(i) > 0.0) pos_rows.push_back(i);
	MatrixXd X_pos((int)pos_rows.size(), p);
	VectorXi y_pos((int)pos_rows.size());
	VectorXd w_pos = weights != nullptr ? VectorXd((int)pos_rows.size()) : VectorXd();
	for (size_t k = 0; k < pos_rows.size(); ++k) {
		X_pos.row(k) = X.row(pos_rows[k]);
		y_pos[k] = static_cast<int>(y[pos_rows[k]]);
		if (weights != nullptr) w_pos[k] = (*weights)[pos_rows[k]];
	}
	const TruncatedNegBinCount count_fun(X_pos, y_pos, w_pos);
	const Eigen::VectorXd count_params = (Eigen::VectorXd(p + 1) << *b, std::log(*theta_hat)).finished();
	const MatrixXd count_scores = count_fun.score_contributions(count_params);
	MatrixXd S = MatrixXd::Zero(n, p + 1 + p_h);
	for (size_t k = 0; k < pos_rows.size(); ++k) S.row(pos_rows[k]).head(p + 1) = count_scores.row(k);
	const Eigen::VectorXd eta_h = X_hurdle * (*hurdle_b);
	for (int i = 0; i < n; ++i) {
		const double wi = row_weight(i);
		if (wi == 0.0) continue;
		const double pr = 1.0 / (1.0 + std::exp(-eta_h[i]));
		S.row(i).tail(p_h) = (wi * ((y[i] > 0.0 ? 1.0 : 0.0) - pr)) * X_hurdle.row(i);
	}

	// Joint index, information and bread (block-diagonal).
	const int k_c = (int)information_spec.free_idx.size();
	Eigen::VectorXi free_idx(k_c + p_h);
	free_idx.head(k_c) = information_spec.free_idx;
	for (int k = 0; k < p_h; ++k) free_idx[k_c + k] = p + 1 + k;
	Eigen::MatrixXd information = Eigen::MatrixXd::Zero(k_c + p_h, k_c + p_h);
	Eigen::MatrixXd bread = Eigen::MatrixXd::Zero(k_c + p_h, k_c + p_h);
	information.topLeftCorner(k_c, k_c) = H_free;
	information.bottomRightCorner(p_h, p_h) = hurdle_info;
	bread.topLeftCorner(k_c, k_c) = cov_free;
	bread.bottomRightCorner(p_h, p_h) = hurdle_vcov;
	return edi::to_rcpp_list(edi_lik_sandwich::likelihood_sandwich_parts(model, S, free_idx, information, bread));
}
} // namespace

// [[Rcpp::export]]
Eigen::VectorXd get_hurdle_negbin_count_score_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXd>& params) {
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());

	if (X_r.rows() != y_r_vec_coerced.size()) {
		Rcpp::stop("Dimension mismatch: X_r has %d rows, y_r has %d elements",
		           (int)X_r.rows(), (int)y_r_vec_coerced.size());
	}
	if (params.size() != X_r.cols() + 1) {
		Rcpp::stop("params must have length ncol(X_r) + 1 (got %d, expected %d)",
		           (int)params.size(), (int)X_r.cols() + 1);
	}

	edi::ResultMap pos = build_positive_hurdle_negbin_data(X_r, y_r_vec_coerced);
	MatrixXd X_pos = *pos.get_if<Eigen::MatrixXd>("X_pos");
	VectorXi y_pos = pos.get_if<Eigen::VectorXd>("y_pos")->cast<int>();
	TruncatedNegBinCount fun(X_pos, y_pos);
	VectorXd grad(params.size());
	fun(params, grad);
	return -grad;
}

// Per-unit scores of the hurdle NegBin count part (v1.1.0-TODO-25 of the HC sandwich plan):
// the n x (p+1) matrix whose row i is d log f_i / d [beta, log_theta] of the zero-truncated
// NB count likelihood at `params`; zero counts contribute nothing (zero rows), so the column
// sums equal get_hurdle_negbin_count_score_cpp(). Feeds the robust (Boos / Kent) score and
// LR tests at a null-restricted fit. Internal (no R documentation).
// [[Rcpp::export]]
Eigen::MatrixXd get_hurdle_negbin_count_score_contributions_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXd>& params) {
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());
	if (X_r.rows() != y_r_vec_coerced.size()) {
		Rcpp::stop("Dimension mismatch: X_r has %d rows, y_r has %d elements",
		           (int)X_r.rows(), (int)y_r_vec_coerced.size());
	}
	if (params.size() != X_r.cols() + 1) {
		Rcpp::stop("params must have length ncol(X_r) + 1 (got %d, expected %d)",
		           (int)params.size(), (int)X_r.cols() + 1);
	}
	const int n = (int)X_r.rows();
	const int p = (int)X_r.cols();
	std::vector<int> pos_rows;
	for (int i = 0; i < n; ++i) if (y_r_vec_coerced[i] > 0.0) pos_rows.push_back(i);
	MatrixXd S = MatrixXd::Zero(n, p + 1);
	if (pos_rows.empty()) return S;
	MatrixXd X_pos((int)pos_rows.size(), p);
	VectorXi y_pos((int)pos_rows.size());
	for (size_t k = 0; k < pos_rows.size(); ++k) {
		X_pos.row(k) = X_r.row(pos_rows[k]);
		y_pos[k] = static_cast<int>(y_r_vec_coerced[pos_rows[k]]);
	}
	const TruncatedNegBinCount fun(X_pos, y_pos);
	const MatrixXd S_pos = fun.score_contributions(params);
	for (size_t k = 0; k < pos_rows.size(); ++k) S.row(pos_rows[k]) = S_pos.row(k);
	return S;
}

// [[Rcpp::export]]
Eigen::MatrixXd get_hurdle_negbin_count_hessian_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXd>& params) {
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());

	if (X_r.rows() != y_r_vec_coerced.size()) {
		Rcpp::stop("Dimension mismatch: X_r has %d rows, y_r has %d elements",
		           (int)X_r.rows(), (int)y_r_vec_coerced.size());
	}
	if (params.size() != X_r.cols() + 1) {
		Rcpp::stop("params must have length ncol(X_r) + 1 (got %d, expected %d)",
		           (int)params.size(), (int)X_r.cols() + 1);
	}

	edi::ResultMap pos = build_positive_hurdle_negbin_data(X_r, y_r_vec_coerced);
	MatrixXd X_pos = *pos.get_if<Eigen::MatrixXd>("X_pos");
	VectorXi y_pos = pos.get_if<Eigen::VectorXd>("y_pos")->cast<int>();
	TruncatedNegBinCount fun(X_pos, y_pos);
	return -fun.hessian(params);
}

// [[Rcpp::export]]
List fast_hurdle_negbin_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::MatrixXd>& X_hurdle_r, Rcpp::Nullable<Rcpp::NumericVector> warm_start_params = R_NilValue, bool smart_cold_start = true, int maxit = 1000, double tol = 1e-8, Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue, std::string optimization_alg = "lbfgs", Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue, Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_hurdle_fisher_info = R_NilValue, bool estimate_only = false, Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
	hnb_check_kernel_inputs(y_r, X_r.rows(), X_hurdle_r.rows(), "fast_hurdle_negbin_cpp");
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());
	// v1.1.0-TODO-321: optional case weights (finite, nonnegative, positive sum).
	std::optional<Eigen::VectorXd> weights_opt = nullable_to_optional<Eigen::VectorXd>(weights);
	if (weights_opt.has_value()) {
		if (weights_opt->size() != X_r.rows())
			Rcpp::stop("fast_hurdle_negbin_cpp: weights must have one entry per row of X");
		if (!weights_opt->allFinite() || (weights_opt->array() < 0.0).any() || weights_opt->sum() <= 0.0)
			Rcpp::stop("fast_hurdle_negbin_cpp: weights must be finite, nonnegative and have a positive sum");
	}

	edi::ResultMap res = fast_hurdle_negbin_weighted_internal(
		X_r, y_r_vec_coerced, X_hurdle_r,
		nullable_to_optional<Eigen::VectorXd>(warm_start_params),
		smart_cold_start, maxit, tol,
		nullable_to_optional<Eigen::VectorXi>(fixed_idx),
		nullable_to_optional<Eigen::VectorXd>(fixed_values),
		optimization_alg,
		nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info),
		nullable_to_optional<Eigen::MatrixXd>(warm_start_hurdle_fisher_info),
		estimate_only,
		2,
		weights_opt.has_value() ? &(*weights_opt) : nullptr);

	const bool* conv = res.get_if<bool>("converged");
	const std::string* fmsg = res.get_if<std::string>("failure_message");
	if (conv && !*conv && fmsg && !fmsg->empty()) {
		Rcpp::warning(*fmsg);
	}
	List out = edi::to_rcpp_list(res);
	if (estimate_only) return out;
	// v1.1.0-TODO-294, plan TODO-17: scores and joint bread for the HC0 / HC1 sandwich.
	out.push_back(hnb_sandwich_parts(X_r, y_r_vec_coerced, X_hurdle_r, res,
		nullable_to_optional<Eigen::VectorXi>(fixed_idx), nullable_to_optional<Eigen::VectorXd>(fixed_values),
		weights_opt.has_value() ? &(*weights_opt) : nullptr), "sandwich_parts");
	return out;
}

//' Fast Hurdle Negative-Binomial Regression, with Variance (C++ Backend)
//'
//' Fits a two-part hurdle negative-binomial model for count data with excess
//' zeros: (1) a \strong{hurdle part} — logistic regression of the binary
//' indicator \eqn{I(Y_i > 0)} on \code{X_hurdle} — models whether the hurdle is
//' crossed at all, and (2) a \strong{count part} — a zero-truncated
//' negative-binomial regression fit only on the subset of subjects with
//' \eqn{Y_i > 0}, using \code{X} — models the count \emph{given} the hurdle is
//' crossed. Unlike a zero-inflated model (which mixes a point mass at zero with
//' an \emph{untruncated} count distribution that can itself also produce zeros),
//' the hurdle model's two parts are a clean partition: every zero comes from the
//' hurdle part, and every positive count's distribution is exactly the
//' negative-binomial conditional on being positive (left-truncated at 1).
//'
//' @details
//' \strong{Hurdle part.} Fit via \code{\link{fast_logistic_regression_cpp}}'s
//' internal engine on \code{y_pos_ind = as.numeric(y > 0)} regressed on
//' \code{X_hurdle}; if \code{y_pos_ind} has no variation (all-zero or
//' all-positive \code{y}), the hurdle part is skipped (\code{hurdle_b} is all
//' \code{NA}, \code{hurdle_converged = FALSE}) rather than erroring.
//'
//' \strong{Count part.} Fit on the positive-count subset
//' (\eqn{n_+ = \sum_i I(y_i > 0)} rows) via maximum likelihood on the
//' zero-truncated negative-binomial density with mean-parameterized dispersion
//' \eqn{\theta}: parameter vector \code{c(beta, log(theta))} (length
//' \code{p + 1}), with \eqn{\theta} optimized on the log scale for positivity
//' and reported back as \code{theta_hat = exp(params[p+1])}. If \eqn{n_+ \le p}
//' (too few positive observations to identify the count-model coefficients), the
//' count part returns \code{b} as all \code{NA} and \code{converged = FALSE}
//' with an explanatory \code{failure_message}, while the hurdle part (which does
//' not depend on \eqn{n_+}) is still fit and returned normally.
//'
//' \strong{Variance.} \code{ssq_b_j}/\code{ssq_b_2} are the variances of the
//' \code{j}-th and 2nd count-model coefficients (from the count part's observed
//' information, restricted to free/non-\code{fixed_idx} parameters);
//' \code{hurdle_ssq_b_j}/\code{hurdle_ssq_b_2} are the analogous variances for
//' the hurdle-model coefficients (index \code{j} into \emph{that} model's own
//' coefficient vector, from the hurdle logistic regression's own information
//' matrix — no \code{fixed_idx} applies to the hurdle part). Both use a targeted
//' diagonal-entry inversion rather than a full matrix inverse, and are \code{NA}
//' if the relevant coefficient was fixed, out of range, or its model failed to
//' converge/produce a finite information matrix.
//'
//' @param X_r Numeric matrix of predictors for the count component (the
//'   zero-truncated negative-binomial part), \eqn{n \times p}.
//' @param y_r Numeric vector of length \eqn{n}: observed non-negative integer
//'   counts (zeros are handled by the hurdle part; only the positive subset is
//'   passed to the truncated count part).
//' @param X_hurdle_r Numeric matrix of predictors for the hurdle (zero-vs-
//'   positive) logistic component, \eqn{n \times p_{\mathrm{hurdle}}}; may differ
//'   from \code{X_r} (a different covariate set for "does an event occur at
//'   all" vs. "how many, given at least one").
//' @param j 1-based index (into the count model's \eqn{p} coefficients) of the
//'   coefficient to report \code{ssq_b_j} for.
//' @param warm_start_params Optional starting values for the count model's full
//'   \code{c(beta, log(theta))} parameter vector. If provided, \code{smart_cold_start} is ignored.
//' @param smart_cold_start Logical. If TRUE, use an initial OLS-based guess when starting from scratch (a "cold start") with no prior knowledge. This is ignored if a warm start is provided.
//' @param maxit Maximum number of count-model optimizer iterations.
//' @param tol Convergence tolerance (count model).
//' @param fixed_idx Optional integer indices (into the count model's
//'   \code{c(beta, log(theta))} layout) of parameters to hold fixed rather than
//'   estimate.
//' @param fixed_values Optional values to fix the parameters named by
//'   \code{fixed_idx} at.
//' @param optimization_alg Optimization algorithm for the count model; the
//'   hurdle logistic part always uses the same algorithm internally.
//' @param warm_start_fisher_info Optional initial Fisher Information matrix for
//'   the count model's first optimizer iteration.
//' @param warm_start_hurdle_fisher_info Optional initial Fisher Information
//'   matrix for the hurdle logistic model's first optimizer iteration.
//' @return A list with components \code{b} (count-model coefficients
//'   \eqn{\hat\beta}), \code{theta_hat} (the zero-truncated NB dispersion),
//'   \code{converged} (count model), \code{hurdle_b} (hurdle logistic
//'   coefficients), \code{hurdle_converged}, \code{ssq_b_j}/\code{ssq_b_2}
//'   (count-model coefficient variances), \code{hurdle_ssq_b_j}/
//'   \code{hurdle_ssq_b_2} (hurdle-model coefficient variances),
//'   \code{observed_information}/\code{information} (the count model's observed
//'   information, over \code{c(beta, log(theta))}), \code{fisher_information}/
//'   \code{expected_information} (the count model's expected information, the
//'   zero-truncated negative-binomial observed information averaged over \eqn{y};
//'   used by the score test), \code{information_type = "observed"},
//'   \code{hessian} (the negative of the observed information),
//'   \code{hurdle_fisher_information} (the hurdle model's own information
//'   matrix), and \code{failure_message} (empty on success, otherwise an
//'   explanatory string for a degenerate count-part fit). Unless
//'   \code{estimate_only}, the list ends with
//'   \code{sandwich_parts}, the pieces of the HC0 / HC1 sandwich: \code{model},
//'   \code{available}, \code{param_idx} (1-based positions of the parameters
//'   covered), \code{scores} (per-unit log-likelihood scores, one row per
//'   observation), \code{information} (the observed information over
//'   \code{param_idx}) and \code{bread} (its inverse); when \code{available} is
//'   \code{FALSE} only \code{reason} is given. The parameters are \code{c(beta,
//'   log(theta), hurdle_b)}; the bread is block-diagonal (the likelihood
//'   factorizes).
//' @seealso \code{\link{fast_logistic_regression_cpp}} for the hurdle
//'   component's fitting engine.
//'   \href{https://en.wikipedia.org/wiki/Negative_binomial_distribution}{Negative
//'   binomial distribution} for orientation. Analogous Python API:
//'   \href{https://www.statsmodels.org/stable/discretemod.html}{statsmodels
//'   discrete models} (\code{HurdleCountModel} with a negative-binomial count
//'   distribution).
//' @export
//' @keywords internal
// [[Rcpp::export]]
List fast_hurdle_negbin_with_var_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::MatrixXd>& X_hurdle_r, int j = 2, Rcpp::Nullable<Rcpp::NumericVector> warm_start_params = R_NilValue, bool smart_cold_start = true, int maxit = 1000, double tol = 1e-8, Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue, std::string optimization_alg = "lbfgs", Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue, Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_hurdle_fisher_info = R_NilValue) {
	hnb_check_kernel_inputs(y_r, X_r.rows(), X_hurdle_r.rows(), "fast_hurdle_negbin_with_var_cpp");
	if (j < 1 || j > X_r.cols()) {
		Rcpp::stop("fast_hurdle_negbin_with_var_cpp: j must be between 1 and ncol(X) = %d (got %d)", (int)X_r.cols(), j);
	}
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());


	

	

	

	edi::ResultMap res = fast_hurdle_negbin_internal(
		X_r, y_r_vec_coerced, X_hurdle_r,
		nullable_to_optional<Eigen::VectorXd>(warm_start_params),
		smart_cold_start, maxit, tol,
		nullable_to_optional<Eigen::VectorXi>(fixed_idx),
		nullable_to_optional<Eigen::VectorXd>(fixed_values),
		optimization_alg,
		nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info),
		nullable_to_optional<Eigen::MatrixXd>(warm_start_hurdle_fisher_info),
		false,
		j);
	List out = edi::to_rcpp_list(res);
	// v1.1.0-TODO-294, plan TODO-17: scores and joint bread for the HC0 / HC1 sandwich.
	out.push_back(hnb_sandwich_parts(X_r, y_r_vec_coerced, X_hurdle_r, res,
		nullable_to_optional<Eigen::VectorXi>(fixed_idx), nullable_to_optional<Eigen::VectorXd>(fixed_values),
		nullptr), "sandwich_parts");
	return out;
}

// [[Rcpp::export]]
List fast_truncated_negbin_count_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, Nullable<NumericVector> warm_start_params = R_NilValue, bool smart_cold_start = true, bool estimate_only = false, int maxit = 1000, double tol = 1e-8, Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue, std::string optimization_alg = "lbfgs", Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue) {
	hnb_check_kernel_inputs(y_r, X_r.rows(), -1, "fast_truncated_negbin_count_cpp");
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());


    

    

    edi::ResultMap res = fast_truncated_negbin_count_internal(
        X_r, y_r_vec_coerced,
        nullable_to_optional<Eigen::VectorXd>(warm_start_params),
        smart_cold_start, estimate_only, maxit, tol,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values),
        optimization_alg,
        nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info));

    const bool* conv = res.get_if<bool>("converged");
    const std::string* fmsg = res.get_if<std::string>("failure_message");
    if (conv && !*conv && fmsg && !fmsg->empty()) {
        Rcpp::warning(*fmsg);
    }
    return edi::to_rcpp_list(res);
}
#endif // EDI_CORE_ONLY
