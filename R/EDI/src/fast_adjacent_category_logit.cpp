#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <Rcpp.h>
#include <RcppEigen.h>
#endif
#include "ordinal_scale_guard.h"
#include <algorithm>
#include <vector>
#include <stdexcept>

// [[Rcpp::depends(RcppEigen)]]

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif
using namespace Eigen;

namespace {

class AdjacentCategoryLogitNegLogLik {
private:
    const Eigen::Ref<const MatrixXd> m_X;
    const std::vector<int>& m_y;
    int m_n;
    int m_p;
    int m_K;
    // Optional per-row weights (v1.1.0-TODO-320): nullptr = unweighted. The weighted
    // log-likelihood is sum_i w_i l_i; a zero-weight row is skipped (it contributes
    // nothing, and its y may lie outside the positive-weight category set). With
    // w == nullptr every factor below is exactly 1.0, so the unweighted objective,
    // gradient and Hessian are bit-identical to the pre-weights kernel.
    const double* m_w;

public:
    AdjacentCategoryLogitNegLogLik(const Eigen::Ref<const MatrixXd>& X, const std::vector<int>& y, int K,
                                   const double* w = nullptr) :
        m_X(X), m_y(y), m_n(X.rows()), m_p(X.cols()), m_K(K), m_w(w) {}

    double operator()(const VectorXd& params, VectorXd& grad) const {
        const int n_alpha = m_K - 1;
        Eigen::Map<const VectorXd> beta(params.data() + n_alpha, m_p);

        grad.setZero(params.size());

        double neg_ll = 0.0;
        // log_unnorm[k] = sum_{j=k}^{n_alpha-1} (alpha[j] - eta), log_unnorm[n_alpha] = 0
        // (additive recurrence -- unlike the old prob[k] = prob[k+1] * exp(alpha[k]) *
        // exp(-eta) multiplicative recurrence, this can never overflow on its own: it's
        // a sum of the raw, unexponentiated parameters/eta). Normalized via a standard
        // log-sum-exp so every exp() call below sees an argument <= 0, bounding prob[k]
        // to [0, 1] regardless of how extreme alpha/eta get during a line search step --
        // the previous version's raw exp(alpha[k])/exp(-eta) could each individually
        // overflow to Inf long before normalization, corrupting prob (and therefore the
        // objective/gradient) to Inf/NaN and leaving the L-BFGS line search unable to
        // recover (confirmed via direct testing: the old code reliably failed to
        // converge -- niter == maxit -- on ordinary synthetic data at every n/seed
        // tried, and diverged outright to NaN parameters from an all-zero start).
        std::vector<double> log_unnorm(m_K);
        std::vector<double> prob(m_K);
        std::vector<double> cdf(n_alpha);

        for (int i = 0; i < m_n; ++i) {
            const double wi = m_w ? m_w[i] : 1.0;
            if (wi == 0.0) continue;
            const double eta = (m_p > 0) ? m_X.row(i).dot(beta) : 0.0;

            log_unnorm[n_alpha] = 0.0;
            for (int k = n_alpha - 1; k >= 0; --k) {
                log_unnorm[k] = log_unnorm[k + 1] + (params[k] - eta);
            }
            double max_log = log_unnorm[0];
            for (int k = 1; k < m_K; ++k) if (log_unnorm[k] > max_log) max_log = log_unnorm[k];
            double sum_exp = 0.0;
            for (int k = 0; k < m_K; ++k) {
                const double e = std::exp(log_unnorm[k] - max_log);
                prob[k] = e;
                sum_exp += e;
            }
            const double log_total = max_log + std::log(sum_exp);
            // prob[k] = exp(log_unnorm[k] - max_log) / sum_exp == exp(log_unnorm[k] - log_total);
            // reusing the first pass's exp() values halves the per-row libm calls.
            for (int k = 0; k < m_K; ++k) prob[k] /= sum_exp;

            const int y_i = m_y[i];
            neg_ll -= wi * (log_unnorm[y_i - 1] - log_total);

            // CDF and E[Y] in one pass
            double running_cdf = 0.0, ey = 0.0;
            for (int k = 0; k < m_K; ++k) {
                ey += static_cast<double>(k + 1) * prob[k];
                if (k < n_alpha) { running_cdf += prob[k]; cdf[k] = running_cdf; }
            }

            // Alpha gradient: split at y_i to avoid branch inside hot inner loop
            const int thresh = y_i - 1;
            for (int j = 0;      j < thresh;  ++j) grad[j] += wi * cdf[j];
            for (int j = thresh; j < n_alpha; ++j) grad[j] -= wi * (1.0 - cdf[j]);

            if (m_p > 0)
                grad.tail(m_p).noalias() -= m_X.row(i).transpose() * (wi * (static_cast<double>(y_i) - ey));
        }

        return neg_ll;
    }

    // v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md TODO-18): per-unit scores, row i =
    // w_i * d log P(Y_i = y_i) / d params (n x (K - 1 + p), params order [alpha, beta]), the per-row terms of
    // operator()'s gradient with the sign flipped, so the column sums are the total score. Zero-weight rows are 0.
    MatrixXd score_contributions(const VectorXd& params) const {
        const int n_alpha = m_K - 1;
        Eigen::Map<const VectorXd> beta(params.data() + n_alpha, m_p);
        MatrixXd S = MatrixXd::Zero(m_n, params.size());
        std::vector<double> log_unnorm(m_K);
        std::vector<double> prob(m_K);
        for (int i = 0; i < m_n; ++i) {
            const double wi = m_w ? m_w[i] : 1.0;
            if (wi == 0.0) continue;
            const double eta = (m_p > 0) ? m_X.row(i).dot(beta) : 0.0;
            log_unnorm[n_alpha] = 0.0;
            for (int k = n_alpha - 1; k >= 0; --k) log_unnorm[k] = log_unnorm[k + 1] + (params[k] - eta);
            double max_log = log_unnorm[0];
            for (int k = 1; k < m_K; ++k) if (log_unnorm[k] > max_log) max_log = log_unnorm[k];
            double sum_exp = 0.0;
            for (int k = 0; k < m_K; ++k) { prob[k] = std::exp(log_unnorm[k] - max_log); sum_exp += prob[k]; }
            for (int k = 0; k < m_K; ++k) prob[k] /= sum_exp;
            const int y_i = m_y[i];
            double running_cdf = 0.0, ey = 0.0;
            for (int k = 0; k < m_K; ++k) {
                ey += static_cast<double>(k + 1) * prob[k];
                if (k < n_alpha) {
                    running_cdf += prob[k];
                    S(i, k) = (k < y_i - 1) ? -wi * running_cdf : wi * (1.0 - running_cdf);
                }
            }
            const double r = wi * (static_cast<double>(y_i) - ey);
            for (int b = 0; b < m_p; ++b) S(i, n_alpha + b) = r * m_X(i, b);
        }
        return S;
    }

    MatrixXd hessian(const VectorXd& params) const {
        const int n_alpha = m_K - 1;
        Eigen::Map<const VectorXd> beta(params.data() + n_alpha, m_p);

        MatrixXd hess = MatrixXd::Zero(params.size(), params.size());

        // Same log-space stabilization as operator() above -- see its comment
        // for why the old multiplicative exp(alpha[k]) * exp(-eta) recurrence
        // could overflow.
        std::vector<double> log_unnorm(m_K);
        std::vector<double> prob(m_K);
        std::vector<double> cdf(n_alpha);
        std::vector<double> prefix_first_moment(n_alpha);
        const int total_p = params.size();
        double* H_data = hess.data();

        for (int i = 0; i < m_n; ++i) {
            const double wi = m_w ? m_w[i] : 1.0;
            if (wi == 0.0) continue;
            const double eta = (m_p > 0) ? m_X.row(i).dot(beta) : 0.0;

            log_unnorm[n_alpha] = 0.0;
            for (int k = n_alpha - 1; k >= 0; --k) {
                log_unnorm[k] = log_unnorm[k + 1] + (params[k] - eta);
            }
            double max_log = log_unnorm[0];
            for (int k = 1; k < m_K; ++k) if (log_unnorm[k] > max_log) max_log = log_unnorm[k];
            double sum_exp = 0.0;
            for (int k = 0; k < m_K; ++k) {
                const double e = std::exp(log_unnorm[k] - max_log);
                prob[k] = e;
                sum_exp += e;
            }
            // prob[k] = exp(log_unnorm[k] - max_log) / sum_exp == exp(log_unnorm[k] - log_total);
            // reusing the first pass's exp() values (as operator() does) drops K exp() calls
            // and the log() call per row.
            for (int k = 0; k < m_K; ++k) prob[k] /= sum_exp;

            double ey = 0.0, ey2 = 0.0;
            double running_cdf = 0.0, running_first_moment = 0.0;
            for (int k = 0; k < m_K; ++k) {
                const double kp1 = static_cast<double>(k + 1);
                ey  += kp1 * prob[k];
                ey2 += kp1 * kp1 * prob[k];
                if (k < n_alpha) {
                    running_cdf += prob[k];
                    running_first_moment += kp1 * prob[k];
                    cdf[k] = running_cdf;
                    prefix_first_moment[k] = running_first_moment;
                }
            }
            const double var_y = wi * std::max(0.0, ey2 - ey * ey);

            // Alpha-alpha block: val = cdf[j] * (1 - cdf[k])  (since k >= j => cdf[j]=min)
            for (int j = 0; j < n_alpha; ++j) {
                for (int k = j; k < n_alpha; ++k) {
                    const double val = wi * cdf[j] * (1.0 - cdf[k]);
                    hess(j, k) += val;
                    if (j != k) hess(k, j) += val;
                }
            }

            if (m_p > 0) {
                const double* xi = m_X.data() + i;
                for (int j = 0; j < n_alpha; ++j) {
                    const double cov_ind_y = wi * (prefix_first_moment[j] - ey * cdf[j]);
                    for (int b = 0; b < m_p; ++b) {
                        const double val = cov_ind_y * xi[b * m_n];
                        H_data[j + (n_alpha + b) * total_p] += val;
                        H_data[(n_alpha + b) + j * total_p] += val;
                    }
                }
                for (int c = 0; c < m_p; ++c) {
                    const double s = var_y * xi[c * m_n];
                    for (int r = 0; r <= c; ++r)
                        H_data[(n_alpha + r) + (n_alpha + c) * total_p] += s * xi[r * m_n];
                }
            }
        }

        if (m_p > 0) {
            for (int c = 0; c < m_p; ++c)
                for (int r = 0; r < c; ++r)
                    H_data[(n_alpha + c) + (n_alpha + r) * total_p] = H_data[(n_alpha + r) + (n_alpha + c) * total_p];
        }

        return hess;
    }
};

} // namespace

// External linkage (unlike the rest of this file's helpers) so a Python
// binding can call these directly to replicate the same y -> (levels, 1..K
// mapping) prep the exported wrapper below does.
std::vector<double> get_levels(const Eigen::Ref<const VectorXd>& y) {
    std::vector<double> levels(y.data(), y.data() + y.size());
    std::sort(levels.begin(), levels.end());
    levels.erase(std::unique(levels.begin(), levels.end()), levels.end());
    return levels;
}

std::vector<int> map_y_to_1K(const Eigen::Ref<const VectorXd>& y, const std::vector<double>& levels) {
    int n = y.size();
    std::vector<int> y_mapped(n);
    for (int i = 0; i < n; ++i) {
        double yi = y[i];
        auto it = std::lower_bound(levels.begin(), levels.end(), yi);
        y_mapped[i] = static_cast<int>(std::distance(levels.begin(), it)) + 1;
    }
    return y_mapped;
}

// v1.1.0-TODO-320: checks optional row weights (length n, finite, >= 0, at least one
// positive). Zero weights are allowed: those rows contribute nothing.
static void adjacent_category_check_weights(const std::optional<Eigen::VectorXd>& weights, Eigen::Index n) {
	if (!weights.has_value()) return;
	const Eigen::VectorXd& w = *weights;
	if (w.size() != n) throw std::invalid_argument("weights must have one entry per row of X");
	bool any_positive = false;
	for (Eigen::Index i = 0; i < w.size(); ++i) {
		if (!std::isfinite(w[i]) || w[i] < 0.0) throw std::invalid_argument("weights must be finite and nonnegative");
		if (w[i] > 0.0) any_positive = true;
	}
	if (!any_positive) throw std::invalid_argument("weights must include at least one positive entry");
}

// Category levels of y among the rows that carry weight (all rows when unweighted), so a
// category observed only on zero-weight rows does not add an unidentified intercept and
// zero-weight rows are equivalent to dropping them.
std::vector<double> get_levels_weighted(const Eigen::Ref<const VectorXd>& y, const std::optional<Eigen::VectorXd>& weights) {
	if (!weights.has_value()) return get_levels(y);
	std::vector<double> levels;
	levels.reserve(y.size());
	for (Eigen::Index i = 0; i < y.size(); ++i) if ((*weights)[i] > 0.0) levels.push_back(y[i]);
	std::sort(levels.begin(), levels.end());
	levels.erase(std::unique(levels.begin(), levels.end()), levels.end());
	return levels;
}

LikelihoodFitResult fast_adjacent_category_logit_internal(
		const Eigen::Ref<const Eigen::MatrixXd>& X,
		const std::vector<int>& y_mapped,
		int K,
		int maxit = 100,
		double tol = 1e-8,
		bool smart_cold_start = true,
		std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
		std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
		std::string optimization_alg = "lbfgs",
		std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt,
		std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
		std::optional<Eigen::VectorXd> warm_start_beta = std::nullopt,
		std::optional<Eigen::VectorXd> weights = std::nullopt) {
	// weights (v1.1.0-TODO-320): optional per-row weights; std::nullopt is the unweighted
	// fit, unchanged. y_mapped must then be coded on the positive-weight levels
	// (get_levels_weighted()); zero-weight rows are skipped by the likelihood.
	adjacent_category_check_weights(weights, X.rows());
	AdjacentCategoryLogitNegLogLik fun(X, y_mapped, K, weights.has_value() ? weights->data() : nullptr);

	int n_alpha = K - 1;
	int p = X.cols();
	int n_par = n_alpha + p;
	require_length(warm_start_beta, p, "warm_start_beta");
	require_square_matrix(warm_start_fisher_info, n_par, "warm_start_fisher_info");
	VectorXd params = VectorXd::Zero(n_par);

	if (warm_start_params.has_value()) {
		params = *warm_start_params;
		if (params.size() != n_par) throw std::invalid_argument("warm_start_params size mismatch");
	} else if (warm_start_beta.has_value()) {
		const Eigen::VectorXd& sb = *warm_start_beta;
		if (sb.size() == p) {
			params.tail(p) = sb;
		}
	} else if (smart_cold_start) {
		// Smart warm_start_params: OLS on y_mapped
		Eigen::VectorXd y_double(y_mapped.size());
		for(size_t i=0; i<y_mapped.size(); ++i) y_double[i] = (double)y_mapped[i];
		if (weights.has_value()) {
			// Weighted OLS (rows scaled by sqrt(w)), so integer weights give the same start
			// as replicating rows; zero-weight rows drop out.
			const Eigen::VectorXd sw = weights->array().sqrt().matrix();
			for (Eigen::Index i = 0; i < y_double.size(); ++i) if ((*weights)[i] == 0.0) y_double[i] = 0.0;
			Eigen::MatrixXd X_w = sw.asDiagonal() * X;
			Eigen::VectorXd y_w = sw.cwiseProduct(y_double);
			params.tail(p) = ols_smart_cold_start_beta(X_w, y_w);
		} else {
			params.tail(p) = ols_smart_cold_start_beta(X, y_double);
		}
	}

	FixedParamSpec fixed_spec = make_fixed_param_spec(n_par, fixed_idx, fixed_values);

	Eigen::MatrixXd info_start;
	const Eigen::MatrixXd* info_start_ptr = nullptr;
	if (warm_start_fisher_info.has_value()) {
		info_start = *warm_start_fisher_info;
		info_start_ptr = &info_start;
	}

	LikelihoodFitResult fit = optimize_fixed_likelihood(fun, params, fixed_spec, maxit, tol, optimization_alg, "lbfgs", 0, info_start_ptr);
	if (fit.converged && ordinal_covariates_badly_scaled(X) &&
		!ordinal_newton_decrement_ok(fun, fit.params, fixed_spec, tol)) fit.converged = false;
	return fit;
}

#ifndef EDI_CORE_ONLY
// [[Rcpp::export]]
Eigen::VectorXd get_adjacent_category_logit_score_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, const Eigen::Map<Eigen::VectorXd>& params, Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
    NumericVector y_r_coerced(y);
    if (X.rows() != y_r_coerced.size()) Rcpp::stop("y length must equal nrow(X)");
    Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());
    const std::optional<Eigen::VectorXd> w_opt = nullable_to_optional<Eigen::VectorXd>(weights);
    try { adjacent_category_check_weights(w_opt, X.rows()); } catch (const std::invalid_argument& e) { Rcpp::stop(e.what()); }
    const auto levels = get_levels_weighted(y_vec_coerced, w_opt);
    const Eigen::Index categories = levels.size();
    if (categories < 2) Rcpp::stop("y must contain at least two categories");
    if (params.size() != X.cols() + categories - 1) {
        Rcpp::stop("params length must equal ncol(X) plus the number of category intercepts");
    }
    std::vector<int> y_mapped = map_y_to_1K(y_vec_coerced, levels);
    AdjacentCategoryLogitNegLogLik fun(X, y_mapped, levels.size(), w_opt.has_value() ? w_opt->data() : nullptr);
    VectorXd grad(params.size());
    fun(params, grad);
    return -grad;
}

// [[Rcpp::export]]
Eigen::MatrixXd get_adjacent_category_logit_hessian_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, const Eigen::Map<Eigen::VectorXd>& params, Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
    NumericVector y_r_coerced(y);
    if (X.rows() != y_r_coerced.size()) Rcpp::stop("y length must equal nrow(X)");
    Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());
    const std::optional<Eigen::VectorXd> w_opt = nullable_to_optional<Eigen::VectorXd>(weights);
    try { adjacent_category_check_weights(w_opt, X.rows()); } catch (const std::invalid_argument& e) { Rcpp::stop(e.what()); }
    const auto levels = get_levels_weighted(y_vec_coerced, w_opt);
    const Eigen::Index categories = levels.size();
    if (categories < 2) Rcpp::stop("y must contain at least two categories");
    if (params.size() != X.cols() + categories - 1) {
        Rcpp::stop("params length must equal ncol(X) plus the number of category intercepts");
    }
    std::vector<int> y_mapped = map_y_to_1K(y_vec_coerced, levels);
    AdjacentCategoryLogitNegLogLik fun(X, y_mapped, levels.size(), w_opt.has_value() ? w_opt->data() : nullptr);
    return -fun.hessian(params);
}

//' Adjacent-Category Logit Sandwich Parts, Standalone (C++)
//'
//' Per-unit scores and the bread of the adjacent-category logit model of
//' \code{\link{fast_adjacent_category_logit_cpp}},
//' \eqn{\log P(Y_i = k) / P(Y_i = k + 1) = \alpha_k - x_i^\top\beta}, at
//' caller-supplied \code{params}, for sandwich (heteroskedasticity- or
//' cluster-robust) variances.
//'
//' @param X A numeric matrix of predictors (no intercept column).
//' @param y A numeric vector of ordinal responses.
//' @param params A numeric vector \eqn{[\alpha, \beta]}.
//' @param weights Optional nonnegative row weights (\code{NULL}, the default, is
//'   unweighted), as in \code{\link{get_adjacent_category_logit_score_cpp}}.
//' @return A list as \code{\link{get_ordinal_regression_sandwich_parts_cpp}}
//'   returns; the column sums of \code{scores} are
//'   \code{\link{get_adjacent_category_logit_score_cpp}}.
//' @export
//' @keywords internal
// [[Rcpp::export]]
Rcpp::List get_adjacent_category_logit_sandwich_parts_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y,
                                                          const Eigen::Map<Eigen::VectorXd>& params,
                                                          Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
    NumericVector y_r_coerced(y);
    if (X.rows() != y_r_coerced.size()) Rcpp::stop("y length must equal nrow(X)");
    Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());
    const std::optional<Eigen::VectorXd> w_opt = nullable_to_optional<Eigen::VectorXd>(weights);
    try { adjacent_category_check_weights(w_opt, X.rows()); } catch (const std::invalid_argument& e) { Rcpp::stop(e.what()); }
    const auto levels = get_levels_weighted(y_vec_coerced, w_opt);
    const Eigen::Index categories = levels.size();
    if (categories < 2) Rcpp::stop("y must contain at least two categories");
    if (params.size() != X.cols() + categories - 1) {
        Rcpp::stop("params length must equal ncol(X) plus the number of category intercepts");
    }
    std::vector<int> y_mapped = map_y_to_1K(y_vec_coerced, levels);
    AdjacentCategoryLogitNegLogLik fun(X, y_mapped, levels.size(), w_opt.has_value() ? w_opt->data() : nullptr);
    const VectorXd par = params;
    const MatrixXd info = fun.hessian(par);
    const MatrixXd bread = covariance_from_information(info);
    return List::create(
        Named("scores") = fun.score_contributions(par),
        Named("bread") = bread,
        Named("information") = info,
        Named("params") = par,
        Named("n_alpha") = static_cast<int>(categories - 1),
        Named("n_beta") = static_cast<int>(X.cols()),
        Named("n_gamma") = 0,
        Named("parameterization") = std::string("log P(Y = k) / P(Y = k + 1) = alpha_k - x'beta"));
}


static LikelihoodFitResult fit_adjacent_category_logit_from_r(
    const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, int maxit, double tol,
    bool smart_cold_start, Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx,
    Rcpp::Nullable<Rcpp::NumericVector> fixed_values, const std::string& optimization_alg,
    Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info,
    Rcpp::Nullable<Rcpp::NumericVector> warm_start_params,
    Rcpp::Nullable<Rcpp::NumericVector> warm_start_beta,
    const std::optional<Eigen::VectorXd>& weights,
    int& K, std::vector<int>& y_mapped) {
    NumericVector y_r(y);
    Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    if (y_r.size() != X.rows()) stop("y length must equal nrow(X)");
    try { adjacent_category_check_weights(weights, X.rows()); } catch (const std::invalid_argument& e) { stop(e.what()); }
    const auto levels = get_levels_weighted(y_vec, weights);
    K = levels.size();
    if (K < 2) {
        stop("Adjacent-category logits require at least two observed outcome categories.");
    }
    y_mapped = map_y_to_1K(y_vec, levels);
    return fast_adjacent_category_logit_internal(
        X, y_mapped, K, maxit, tol, smart_cold_start,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values),
        optimization_alg,
        nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info),
        nullable_to_optional<Eigen::VectorXd>(warm_start_params),
        nullable_to_optional<Eigen::VectorXd>(warm_start_beta),
        weights);
}

//' Fast Adjacent-Category Logit Regression, Direct MLE (C++ Backend)
//'
//' Fits the adjacent-category logit ordinal regression model
//' \deqn{\log\frac{\Pr(Y = k+1)}{\Pr(Y = k)} = \alpha_k + \beta^\top x, \quad k = 1, \dots, K-1,}
//' by direct maximum likelihood on the full multinomial likelihood of \code{y},
//' rather than via the stacked-binary / stratified-conditional-logit reduction
//' implemented by \code{expand_adjacent_category_data_cpp()} elsewhere in the
//' package. \eqn{\beta} (the covariate effects, shared across all \code{K - 1} cuts)
//' and the \code{K - 1} cut-specific intercepts \eqn{\alpha_k} are estimated jointly
//' by numerically optimizing the exact multinomial log-likelihood, which is
//' generally more accurate and can be faster than fitting the row-stacked expansion
//' as a stratified logistic regression, at the cost of a custom (rather than reused)
//' optimizer implementation.
//'
//' @details
//' \strong{Category coding.} \code{y} need not already be coded \code{1:K}: the
//' distinct values of \code{y} are extracted and sorted (\code{get_levels()}), and
//' each observation is remapped to its 1-based \strong{rank} among those sorted
//' distinct values (\code{map_y_to_1K()}) — e.g. \code{y = c(10, 30, 20, 10)} is
//' treated identically to \code{y = c(1, 3, 2, 1)}, with \code{K = 3}. \code{K} is
//' therefore the number of \emph{distinct observed} values, not any externally
//' supplied category count, and requires at least 2 (an error is raised otherwise).
//'
//' \strong{Parameterization and likelihood.} Internally, category probabilities are
//' computed via a numerically stable log-space recurrence: unnormalized
//' log-probabilities \eqn{\log \tilde p_k = \sum_{j=k}^{K-2} (\alpha_j - \eta)}
//' (\eqn{\eta = x^\top \beta}) are accumulated additively — never by exponentiating
//' \eqn{\alpha_k} or \eqn{-\eta} directly — and normalized with a standard
//' log-sum-exp, so every \code{exp()} call sees an argument \eqn{\le 0} and
//' \eqn{\Pr(Y = k)} is bounded to \eqn{[0, 1]} regardless of how extreme
//' \eqn{\alpha}/\eqn{\eta} get during optimization (fixed 2026-08-27: the prior
//' right-to-left \emph{product} recurrence in terms of raw \eqn{e^{-\eta}} and
//' \eqn{e^{\alpha_k}} could each individually overflow to \code{Inf} before
//' normalization, corrupting the objective/gradient to \code{Inf}/\code{NaN} and
//' leaving the optimizer's line search unable to recover — confirmed via direct
//' testing to reliably exhaust the full iteration budget without converging on
//' ordinary synthetic data at every sample size and seed tried, and to diverge
//' outright to \code{NaN} parameters from an all-zero start). The returned
//' \code{neg_loglik} is the resulting exact multinomial negative log-likelihood
//' (\eqn{-\sum_i \log \Pr(Y_i = y_i)}), with the analytic gradient computed in the
//' same pass and used internally for optimization. See
//' \code{\link{fast_adjacent_category_logit_with_var_cpp}} for the variant that
//' additionally returns the variance-covariance matrix of the estimates.
//'
//' \strong{Parameter vector layout.} The optimizer's parameter vector (returned as
//' \code{params}) is \code{c(alpha_1, ..., alpha_{K-1}, beta_1, ..., beta_p)} — the
//' \code{K - 1} cut intercepts first, then the \code{p} shared covariate
//' coefficients (\code{p = ncol(X)}).
//'
//' \strong{Optimization.} Optimized via \code{optimization_alg} (\code{"lbfgs"}
//' default; see \code{\link{.normalize_optimizer_algorithm}} for the supported set),
//' for at most \code{maxit} iterations at tolerance \code{tol}. When no warm start is
//' supplied, \code{smart_cold_start = TRUE} (default) seeds the optimizer from an
//' OLS-based initial guess rather than a naive zero/arbitrary start; supplying
//' \code{warm_start_params} (the full parameter vector) or \code{warm_start_beta}
//' (just the covariate coefficients, with cut intercepts initialized separately)
//' overrides \code{smart_cold_start} entirely. \code{fixed_idx}/\code{fixed_values}
//' allow holding specific parameters (by index into the layout above) fixed at
//' supplied values during optimization rather than estimating them, and
//' \code{warm_start_fisher_info} allows reusing a previously computed Fisher
//' information matrix to warm-start curvature information for faster convergence.
//'
//' @param X A numeric matrix of predictors, \eqn{n \times p}, with \strong{no}
//'   intercept column (the model's cut-specific intercepts \eqn{\alpha_k} serve that
//'   role).
//' @param y A numeric vector of length \eqn{n} giving each subject's ordinal
//'   category; need not be pre-coded \code{1:K} (see Details for the rank-based
//'   remapping).
//' @param maxit Maximum number of optimizer iterations.
//' @param tol Convergence tolerance.
//' @param smart_cold_start Logical. If TRUE, use an initial OLS-based guess when starting from scratch (a "cold start") with no prior knowledge. This is ignored if a warm start is provided.
//' @param fixed_idx Optional integer indices (into the
//'   \code{c(alpha, beta)} parameter layout described in Details) of parameters to
//'   hold fixed rather than estimate.
//' @param fixed_values Optional values to fix the parameters named by
//'   \code{fixed_idx} at; must be the same length as \code{fixed_idx}.
//' @param optimization_alg Optimization algorithm; see Details.
//' @param warm_start_fisher_info Optional initial Fisher Information matrix (over
//'   the full \code{c(alpha, beta)} parameter vector) to warm-start curvature
//'   information.
//' @param warm_start_params Optional starting values for the full parameter vector
//'   \code{c(alpha, beta)}. If provided, \code{smart_cold_start} is ignored.
//' @param warm_start_beta Optional starting values for just the covariate
//'   coefficients \eqn{\beta} (cut intercepts \eqn{\alpha} are still initialized
//'   separately). If provided, \code{smart_cold_start} is ignored.
//' @param weights Optional nonnegative row weights, one per row of \code{X}. The fit then
//'   maximizes the weighted log-likelihood \eqn{\sum_i w_i \log \Pr(Y_i = y_i)}, with the
//'   score and information weighted the same way, so integer weights give the fit on the
//'   correspondingly replicated rows. Rows with weight zero contribute nothing and are
//'   equivalent to dropping them (the categories are those observed on positive-weight
//'   rows). \code{NULL} (default) is the unweighted fit.
//' @return A list with components \code{b} (the shared covariate coefficients
//'   \eqn{\hat\beta}, length \code{p}), \code{alpha} (the \code{K - 1} estimated
//'   cut intercepts \eqn{\hat\alpha_k}), \code{params} (the full
//'   \code{c(alpha, b)} parameter vector, as optimized), \code{neg_loglik} (the
//'   multinomial negative log-likelihood at convergence), and \code{converged}
//'   (logical).
//' @seealso \code{\link{fast_adjacent_category_logit_with_var_cpp}} for the
//'   variance-augmented variant; \code{expand_adjacent_category_data_cpp()} for the
//'   alternative stacked-binary reduction of the same model.
//'   \href{https://en.wikipedia.org/wiki/Ordinal_regression}{Ordinal regression} for
//'   orientation.
//' @export
//' @keywords internal
// [[Rcpp::export]]
List fast_adjacent_category_logit_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, int maxit = 100, double tol = 1e-8, bool smart_cold_start = true, Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue, std::string optimization_alg = "lbfgs", Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> warm_start_params = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> warm_start_beta = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
    int K;
    std::vector<int> y_mapped;
    const auto fit = fit_adjacent_category_logit_from_r(X, y, maxit, tol, smart_cold_start,
        fixed_idx, fixed_values, optimization_alg, warm_start_fisher_info,
        warm_start_params, warm_start_beta, nullable_to_optional<Eigen::VectorXd>(weights), K, y_mapped);

    return edi::to_rcpp_list(edi::ResultMap()
        .set("b", fit.params.tail(X.cols()))
        .set("alpha", fit.params.head(K - 1))
        .set("params", fit.params)
        .set("neg_loglik", fit.value)
        .set("converged", fit.converged)
        .set("num_iter", fit.niter)
        .set("hit_iteration_cap", fit.hit_iteration_cap)
        .set("gradient_norm", fit.gradient_norm)
        .set("min_eigenvalue_information", fit.min_eigenvalue_information));
}

//' Fast Adjacent-Category Logit Regression with Variance, Direct MLE (C++ Backend)
//'
//' Fits the same adjacent-category logit model as
//' \code{\link{fast_adjacent_category_logit_cpp}} (see that page for the model,
//' category-coding/remapping, parameter layout, and optimizer contract, all shared
//' unchanged here) and additionally computes the observed-information-based
//' variance-covariance matrix of the fitted parameters.
//'
//' @details
//' \strong{Variance computation.} The observed Fisher information (the Hessian of the
//' negative log-likelihood, via \code{AdjacentCategoryLogitNegLogLik::hessian()}) is
//' evaluated at the fitted parameter vector over \emph{all} \code{n_alpha + p}
//' parameters (returned in full as \code{fisher_information}), then restricted to the
//' free (non-\code{fixed_idx}) parameters and inverted via a rank-aware
//' (\code{symmetric_pseudo_inverse()}, not a plain Cholesky/LDLT solve) inverse
//' before being expanded back to full \code{(n_alpha + p) x (n_alpha + p)} size as
//' \code{vcov}. The pseudo-inverse is used deliberately: adjacent-category fits can
//' have an estimable treatment effect even when nuisance columns make the full
//' information matrix rank-deficient, a case where a standard Cholesky/LDLT solve
//' can report spurious success with an invalid (sometimes negative) variance rather
//' than failing cleanly. \code{vcov} is only populated when \code{converged} is
//' \code{TRUE}; otherwise it is \code{NULL}.
//'
//' \strong{First-covariate variance shortcut.} \code{ssq_b_1} (aliased as
//' \code{ssq_b_j} for interface consistency with the package's other
//' \code{fast_*_with_var_cpp} functions) is the variance of \eqn{\hat\beta_1}, the
//' coefficient on the \strong{first} column of \code{X} — by the package's usual
//' convention, the treatment-effect column — extracted directly from the free-parameter
//' covariance block rather than requiring the caller to index into the full
//' \code{vcov} matrix; it is \code{NA} if \code{X} has no columns, if that
//' coefficient was fixed (via \code{fixed_idx}), if the free-parameter covariance
//' block is not all finite, or if its estimated variance is non-finite or
//' non-positive.
//'
//' @inheritParams fast_adjacent_category_logit_cpp
//' @return A list with all the components of
//'   \code{\link{fast_adjacent_category_logit_cpp}} (\code{b}, \code{alpha},
//'   \code{params}, \code{neg_loglik}, \code{converged}), plus \code{ssq_b_1}
//'   (equivalently \code{ssq_b_j}, the variance of the first covariate's
//'   coefficient), \code{vcov} (the full parameter variance-covariance matrix, or
//'   \code{NULL} if not converged), \code{fisher_information} (the full observed
//'   information matrix at the fitted parameters, over all parameters regardless of
//'   \code{fixed_idx}), and the optimizer diagnostics \code{num_iter},
//'   \code{hit_iteration_cap}, \code{gradient_norm} and
//'   \code{min_eigenvalue_information}.
//' @seealso \code{\link{fast_adjacent_category_logit_cpp}} for the estimate-only
//'   variant and the full model/parameterization documentation.
//' @export
//' @keywords internal
// [[Rcpp::export]]
List fast_adjacent_category_logit_with_var_cpp( const Eigen::Map<Eigen::MatrixXd>& X,
		SEXP y,
		int maxit = 100,
		double tol = 1e-8,
		bool smart_cold_start = true,
		Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
		Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
		std::string optimization_alg = "lbfgs",
		Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
		Rcpp::Nullable<Rcpp::NumericVector> warm_start_params = R_NilValue,
		Rcpp::Nullable<Rcpp::NumericVector> warm_start_beta = R_NilValue,
		Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
    int K;
    std::vector<int> y_mapped;
    const std::optional<Eigen::VectorXd> w_opt = nullable_to_optional<Eigen::VectorXd>(weights);
    const auto fit = fit_adjacent_category_logit_from_r(X, y, maxit, tol, smart_cold_start,
        fixed_idx, fixed_values, optimization_alg, warm_start_fisher_info,
        warm_start_params, warm_start_beta, w_opt, K, y_mapped);
    const int n_alpha = K - 1;
    const int p = X.cols();
    const int n_par = n_alpha + p;

    AdjacentCategoryLogitNegLogLik fun(X, y_mapped, K, w_opt.has_value() ? w_opt->data() : nullptr);
    FixedParamSpec fixed_spec = make_fixed_param_spec(
        n_par,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values));

    MatrixXd info = fun.hessian(fit.params);
    MatrixXd info_free = subset_matrix(info, fixed_spec.free_idx, fixed_spec.free_idx);
    int free_j = -1;
    for (int jj = 0; jj < (int)fixed_spec.free_idx.size(); ++jj)
        if (fixed_spec.free_idx[jj] == n_alpha) { free_j = jj; break; }

    // Adjacent-category fits can have estimable treatment effects even when
    // nuisance columns make the information matrix rank deficient.  LDLT may
    // report success for such matrices while returning a finite but invalid
    // (often negative) diagonal entry, so use the rank-aware inverse here.
    MatrixXd cov_free = symmetric_pseudo_inverse(info_free);
    double ssq_b_1 = NA_REAL;
    if (X.cols() >= 1 && free_j >= 0 && cov_free.allFinite()) {
        const double treatment_variance = cov_free(free_j, free_j);
        if (R_finite(treatment_variance) && treatment_variance > 0.0) {
            ssq_b_1 = treatment_variance;
        }
    }

    edi::ResultValue vcov_value = std::monostate{};
    if (fit.converged) {
        vcov_value = Eigen::MatrixXd(expand_free_covariance(n_par, fixed_spec, cov_free, true));
    }
    return edi::to_rcpp_list(edi::ResultMap()
        .set("b", fit.params.tail(X.cols()))
        .set("alpha", fit.params.head(K - 1))
        .set("params", fit.params)
        .set("neg_loglik", fit.value)
        .set("ssq_b_1", ssq_b_1)
        .set("ssq_b_j", ssq_b_1)
        .set("vcov", vcov_value)
        .set("fisher_information", info)
        .set("converged", fit.converged)
        .set("num_iter", fit.niter)
        .set("hit_iteration_cap", fit.hit_iteration_cap)
        .set("gradient_norm", fit.gradient_norm)
        .set("min_eigenvalue_information", fit.min_eigenvalue_information));
}

#ifdef _OPENMP
#include <omp.h>
#endif

// [[Rcpp::plugins(openmp)]]

// [[Rcpp::export]]
NumericVector compute_adj_cat_logit_distr_parallel_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, const Rcpp::IntegerMatrix& w_mat, double delta, int num_cores) {
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    

    int nsim = w_mat.cols();
    int n = y_vec_coerced.size();
    int p_covars = X.cols();
    int p_full = p_covars + 1;

    std::vector<double> results(nsim, NA_REAL);
    const int* w_ptr = w_mat.begin();

#pragma omp parallel for schedule(static) num_threads(EDI_KERNEL_NUM_THREADS(num_cores))
    for (int b = 0; b < nsim; ++b) {
        const int* w_col = w_ptr + (size_t)b * n;

        Eigen::MatrixXd X_full(n, p_full);
        Eigen::VectorXd y_shifted(n);

        for (int i = 0; i < n; ++i) {
            X_full(i, 0) = (double)w_col[i];
            for (int k = 0; k < p_covars; ++k) {
                X_full(i, 1 + k) = X(i, k);
            }
            y_shifted[i] = (w_col[i] == 1) ? y_vec_coerced[i] + delta : y_vec_coerced[i];
        }

        std::vector<double> levels = get_levels(y_shifted);
        int K = levels.size();
        if (K < 2) continue;

        std::vector<int> y_mapped = map_y_to_1K(y_shifted, levels);
        AdjacentCategoryLogitNegLogLik fun(X_full, y_mapped, K);
        VectorXd params = VectorXd::Zero((K - 1) + p_full);

        LikelihoodFitResult fit = optimize_likelihood(fun, params, 100, 1e-8, "newton_raphson", "newton_raphson");

        int n_alpha = K - 1;
        if ((int)fit.params.size() >= n_alpha + 1 && std::isfinite(fit.params[n_alpha])) {
            results[b] = fit.params[n_alpha];
        }
    }

    return wrap(results);
}
#endif // EDI_CORE_ONLY
