OrdinalOrderedProbitLikelihoodSource = list(
	public = list(
		# @description Initialize inference for the ordered probit model; see
		#   \code{\link[EDI:InferenceOrdinalOrderedProbitRegr]{InferenceOrdinalOrderedProbitRegr}}
		#   for the model form. Does not fit the model; the fit is deferred to the
		#   first call to \code{compute_estimate()} or a method that requires it.
		# @param des_obj A completed \code{Design} object with an ordinal response.
		# @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#   the formula from the design object is used and its pre-computed design matrix is
		#   reused. If a formula is provided, a new design matrix is constructed from the
		#   design's imputed covariates.
		# @param verbose Whether to print progress messages.
		# @param smart_cold_start_default Whether to use smart cold start values by default.
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			ordinal_cumlink_initialize(super, private, des_obj, model_formula, verbose, smart_cold_start_default)
		},
		# @description Recomputes the treatment estimate under subject/block-level
		#   bootstrap weights (Bayesian-bootstrap or nonparametric-bootstrap draw
		#   weights) via \code{weighted_ordinal_bootstrap_surrogate_fit()}, a fast
		#   weighted ordinal-probit surrogate fit on the raw design matrix, as an
		#   approximation to the weighted ordered-probit likelihood. No standard
		#   error is computed (\code{s_beta_hat_T} is always \code{NA}); the
		#   surrogate returns \code{NA} if the fit fails.
		# @param subject_or_block_weights Subject-, block-, cluster-, or matched-set
		#   bootstrap weights.
		# @param estimate_only If \code{TRUE}, compute only the weighted point
		#   estimate.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			ordinal_surrogate_estimate_with_bootstrap_weights(private, subject_or_block_weights, method = "probit")
		}
	),
	private = list(
		best_X_colnames = NULL,
		get_complexity_tier = function() "heavy",
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-6): the score randomization hook read by
		# the shared compute_score_rand_pval(). Null fit: the cumulative-probit model on the w-free covariates (the
		# kernel's fit polished in C++); r_i = d log P(Y_i = y_i) / d eta_i in the reported direction
		# (ordinal_null_unit_scores_cpp("cumulative")).
		rand_score_residuals = function() ordinal_rand_score_cached(private, "cumulative|probit",
			function() ordinal_rand_score_cumulative(private, "probit")),
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			ordinal_cumlink_rand_estimate(self, private, estimate_only, fast_ordinal_probit_regression_cpp,
				warm_start_args = private$get_backend_warm_start_args)
		},
		supports_reusable_bootstrap_worker = function(){
			TRUE
		},
		supports_lik_ratio_param_bootstrap = function(){
			TRUE
		},
		supports_likelihood_tests = function(){
			TRUE
		},
		simulate_under_lik_null = function(spec, delta, null_fit){
			ordinal_cumlink_simulate_under_lik_null(private, spec, null_fit, fast_ordinal_probit_regression_cpp, stats::pnorm)
		},
		get_likelihood_test_spec = function(){
			ordinal_cumlink_likelihood_test_spec(private, fast_ordinal_probit_regression_cpp,
				score_fn = get_ordinal_probit_regression_score_cpp,
				hessian_fn = get_ordinal_probit_regression_hessian_cpp, link = "probit",
				sandwich_parts_fn = get_ordinal_probit_regression_sandwich_parts_cpp)
		},
		generate_mod = function(estimate_only = FALSE){
			ordinal_cumlink_generate_mod(self, private, estimate_only, function(X_fit){
				n_params = ncol(X_fit) + length(sort(unique(private$y))) - 1L
				ws_args = private$get_backend_warm_start_args(n_params)
				if (estimate_only) {
					ws_fisher = ws_args$warm_start_fisher_info
					res = ordinal_fit_scaled(fast_ordinal_probit_regression_cpp,
						X_fit, private$y,
						warm_start_params = ws_args$start_params,
						warm_start_fisher_info = ws_fisher,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = TRUE
					)
					if (is.null(res) || length(res) == 0) return(NULL)
					list(converged = res$converged, b = res$b, ssq_b_j = NA_real_, params = res$params, observed_information = ws_fisher)
				} else {
					res = ordinal_fit_scaled(fast_ordinal_probit_regression_with_var_cpp,
						X_fit, private$y,
						warm_start_params = ws_args$start_params,
						warm_start_fisher_info = ws_args$warm_start_fisher_info,
						smart_cold_start = private$smart_cold_start_default
					)
					if (is.null(res) || length(res$b) == 0 || is.na(res$b[1])) return(NULL)
					list(converged = res$converged, b = res$b, ssq_b_j = res$ssq_b_j, params = res$params, neg_loglik = res$neg_loglik, observed_information = res$observed_information)
				}
			}, require_convergence = TRUE, link = "probit")
		},
		build_design_matrix = function(){
			ordinal_cumlink_design_matrix(private)
		}
	)
)

ordinal_likelihood_leaf_overrides = function(extra_before = character(), extra_after) {
	list(
		public = c(
			"compute_estimate", 
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_two_sided_pval_private",
			"compute_rand_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"get_supported_testing_types_private",
			"check_testing_type_private",
			extra_before,
			"compute_treatment_estimate_during_randomization_inference",
			"supports_likelihood_tests", "supports_reusable_bootstrap_worker",
			"generate_mod", "get_likelihood_test_spec",
			"supports_lik_ratio_param_bootstrap", "simulate_under_lik_null",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"create_bootstrap_worker_state", "load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate", "get_supported_testing_types_impl",
			"get_standard_error", "get_degrees_of_freedom", "make_warm_fit_null_wrapper",
			"compute_likelihood_test_two_sided_pval", "compute_score_two_sided_pval_impl",
			"compute_gradient_two_sided_pval_impl", "compute_lik_ratio_two_sided_pval_impl",
			"supports_bartlett_likelihood_ratio_approx", "get_bartlett_factor_approx",
			"get_complexity_tier", extra_after
		)
	)
}


#' Ordered Probit Regression Inference for Ordinal Responses
#'
#' Fits a cumulative-probit ("ordered probit") model for ordinal responses:
#' \eqn{\Phi^{-1}(P(Y_i \le k)) = \alpha_k - (\beta_T W_i + X_i^\top \gamma)},
#' for cutpoints \eqn{\alpha_1 < \cdots < \alpha_{K-1}}, where \eqn{\Phi} is
#' the standard normal CDF, \eqn{W_i} is the treatment indicator, and
#' \eqn{X_i} are optional recorded covariates, by maximum likelihood
#' (\code{\link{fast_ordinal_probit_regression_cpp}}/
#' \code{\link{fast_ordinal_probit_regression_with_var_cpp}}). As with binary
#' probit regression, \eqn{\hat\beta_T} is not an odds-ratio-scale parameter:
#' it is the treatment's effect on the latent standard-normal index
#' underlying the ordinal categories. \code{likelihood_tier = "full"}:
#' likelihood-ratio, score, gradient, and Wald tests are all available when
#' the model converges, plus parametric-likelihood-bootstrap calibration of
#' the likelihood-ratio test. Validity requires the proportional/parallel
#' cutpoints assumption (a single \eqn{\beta_T} shared across all cutpoints)
#' in addition to the usual latent-normal-index assumption.
#'
#' A response with fewer than two observed levels has no cutpoints to fit, so
#' the estimate (and every test and interval built on it) is \code{NA}.
#' Bootstrap and other resampling draws whose response has a single level are
#' unusable and are dropped from the resampling distribution, as for
#' \code{\link[EDI:InferenceOrdinalCauchitRegr]{InferenceOrdinalCauchitRegr}}
#' and \code{\link[EDI:InferenceOrdinalCloglogRegr]{InferenceOrdinalCloglogRegr}}.
#' (Before v1.0.6 this class returned an estimate of 0 in that case, and such
#' draws entered the bootstrap distribution as exact zeros.)
#'
#' @references McCullagh, P. (1980). "Regression Models for Ordinal Data."
#'   \emph{Journal of the Royal Statistical Society, Series B}, 42(2),
#'   109-127, \doi{10.1111/j.2517-6161.1980.tb01109.x}, for the cumulative-link
#'   ordinal model family this class's probit link instantiates.
#'
#' @seealso \code{\link[EDI:InferenceOrdinalCauchitRegr]{InferenceOrdinalCauchitRegr}},
#'   \code{\link[EDI:InferenceOrdinalCloglogRegr]{InferenceOrdinalCloglogRegr}}
#'   for other cumulative-link function choices on the same ordinal model
#'   family. See also:
#'   \href{https://en.wikipedia.org/wiki/Ordinal_regression}{Ordinal
#'   regression} and \href{https://en.wikipedia.org/wiki/Probit_model}{Probit
#'   model} (Wikipedia).
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'ordinal')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(sample(1:4, 10, replace = TRUE))
#' inf = InferenceOrdinalOrderedProbitRegr$new(seq_des)
#' inf$compute_estimate()
#' }
#' @inheritSection InferenceContinOLS Blocking designs
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged); p-values at \code{delta = 0} only, so
#' \code{delta != 0} and transformed responses are refused.
#' Here the null fit is the cumulative-probit model on the covariates (the kernel's fit,
#' polished by Newton steps to a stationary point), and \eqn{r_i = (f(z_{i,y_i-1}) -
#' f(z_{i,y_i})) / \hat P(Y_i = y_i)} with \eqn{z_{ik} = \hat\alpha_k - x_i^\top\hat\gamma}
#' and \eqn{f} the link density (the derivative of unit \eqn{i}'s log-likelihood in
#' its linear predictor).
#' @eval rd_small_sample_section("InferenceOrdinalOrderedProbitRegr")
#' @export
InferenceOrdinalOrderedProbitRegr = define_inference_class(
	classname = "InferenceOrdinalOrderedProbitRegr",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"OrdinalOrderedProbitLikelihood"
	),
	metadata = list(likelihood_tier = "full", response_types = "ordinal"),
	overrides = ordinal_likelihood_leaf_overrides(extra_after = character()),
	public = list(
	),
	private = list(
		# v1.1.0-TODO-294 plan TODO-5: edi_wald(se = "HC0" / "HC1" / CR0a / CR0b / CR1): the per-unit scores and inverse
		# observed information of the full fit (get_likelihood_test_spec()$sandwich_parts, plan TODO-18).
		wald_likelihood_parts = function() edi_wald_likelihood_parts_from_spec(private),
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private
	)
)


#' @R6method InferenceOrdinalOrderedProbitRegr$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

#' @R6method InferenceOrdinalOrderedProbitRegr$compute_estimate_with_bootstrap_weights
#' @description Refits the ordered-probit cumulative-link model under subject/block
#'   resampling weights and returns the re-estimated treatment coefficient on the
#'   probit-link scale. Used to build the nonparametric- and Bayesian-bootstrap
#'   distributions of the treatment effect. The fit is a weighted-likelihood
#'   surrogate (\code{weighted_ordinal_bootstrap_surrogate_fit()}) on the
#'   design columns kept by the full fit, not a full refit from a cold start.
#'   No standard error is computed (the standard error and degrees of freedom
#'   are always \code{NA}); if the surrogate fit fails or gives a non-finite
#'   estimate the replicate's estimate is \code{NA}.
#' @return The weighted treatment coefficient, or \code{NA_real_} on failure.
#' @param subject_or_block_weights Numeric vector of resampling weights, one per
#'   subject or resampling block (expanded to one weight per row internally).
#' @param estimate_only Accepted for interface compatibility; no standard error is
#'   computed for a bootstrap replicate regardless of this flag.
NULL

#' @R6method InferenceOrdinalOrderedProbitRegr$initialize
#' @description Initialize a ordered-probit inference object for a completed design
#'   with an ordinal, uncensored response. Does not fit the model; the fit is
#'   deferred to the first call that needs it (for example \code{compute_estimate()}).
#' @param des_obj A completed \code{Design} object with an ordinal response.
#' @param model_formula Optional formula for covariate adjustment. If \code{NULL}
#'   (default), the formula from the design object is used and its pre-computed
#'   design matrix is reused. If a formula is provided, a new design matrix is
#'   constructed from the design's imputed covariates.
#' @param verbose Whether to print progress messages. Default \code{FALSE}.
#' @param smart_cold_start_default Whether to use smart cold start values by default
#'   for the likelihood fit. \code{NULL} (default) consults the global cold-start
#'   dispatch policy.
#' @return A new \code{InferenceOrdinalOrderedProbitRegr} object.
NULL

# Shared cumulative-link ordinal helpers (v1.0.7-TODO-54; code-duplication
# audit dup-4ca7ca9c9237 and dup-86f70c0a1fbe). The ordered-probit,
# proportional-odds and cauchit classes repeated these bodies, differing only in
# the C++ fitter / score / Hessian, the link CDF and (cauchit) how the warm start
# is read. Each class keeps its private/public method as a one-line wrapper.

#' @keywords internal
#' @noRd
ordinal_cumlink_initialize = function(super, private, des_obj, model_formula, verbose, smart_cold_start_default) {
	if (should_run_asserts()) {
		assertFormula(model_formula, null.ok = TRUE)
	}
	super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
	if (should_run_asserts()) {
		assertNoCensoring(private$any_censoring)
	}
}

# compute_estimate_with_bootstrap_weights(): the weighted surrogate fit
# (weighted_ordinal_bootstrap_surrogate_fit()) on the columns the full fit kept.
# No standard error is computed.
#' @keywords internal
#' @noRd
ordinal_surrogate_estimate_with_bootstrap_weights = function(private, subject_or_block_weights, method,
                                                               colnames_field = "best_X_colnames",
                                                               fit_is_usable = is.finite, failure_reason = NULL) {
	row_weights = as.numeric(private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights))
	X_fit = private$build_design_matrix()
	kept_columns = private[[colnames_field]]
	if (!is.null(kept_columns)) {
		keep = c("treatment", intersect(kept_columns, colnames(X_fit)))
		X_fit = X_fit[, keep, drop = FALSE]
	}
	fit = weighted_ordinal_bootstrap_surrogate_fit(X_fit, private$y, row_weights, method = method)
	if (is.null(fit) || !fit_is_usable(fit$beta_hat)) {
		if (is.null(failure_reason)) {
			private$cached_values$beta_hat_T = NA_real_
			private$cached_values$s_beta_hat_T = NA_real_
		} else {
			private$cache_nonestimable_estimate(failure_reason)
		}
		private$cached_values$df = NA_real_
		return(NA_real_)
	}
	private$cached_values$beta_hat_T = as.numeric(fit$beta_hat)
	private$cached_values$s_beta_hat_T = NA_real_
	private$cached_values$df = NA_real_
	private$cached_values$full_coefficients = fit$coefficients
	private$cached_values$summary_table = NULL
	if (!is.null(failure_reason)) private$clear_nonestimable_state()
	private$cached_values$beta_hat_T
}

# compute_treatment_estimate_during_randomization_inference(): refit on the
# columns the full fit kept, estimate only. warm_start_args(n_params) returns
# list(start_params, warm_start_fisher_info).
#' @keywords internal
#' @noRd
ordinal_cumlink_rand_estimate = function(self, private, estimate_only, fit_fn, warm_start_args) {
	if (is.null(private$best_X_colnames)){
		private$shared(estimate_only = TRUE)
	}
	if (is.null(private$best_X_colnames)){
		return(self$compute_estimate(estimate_only = estimate_only))
	}
	X_cols = private$best_X_colnames
	X_data = private$get_X()
	if (length(X_cols) == 0L){
		X = matrix(private$w, ncol = 1L)
		colnames(X) = "treatment"
	} else {
		X_cov = X_data[, intersect(X_cols, colnames(X_data)), drop = FALSE]
		X = cbind(treatment = private$w, X_cov)
	}
	n_params = ncol(X) + length(sort(unique(private$y))) - 1L
	ws_args = warm_start_args(n_params)
	ws_fisher = ws_args$warm_start_fisher_info
	res = ordinal_fit_scaled(fit_fn,
		X = X, y = as.numeric(private$y),
		warm_start_params = ws_args$start_params,
		warm_start_fisher_info = ws_fisher,
		smart_cold_start = private$smart_cold_start_default,
		estimate_only = TRUE
	)
	# treatment is X's first column (cbind(treatment = ..., X_cov) above), and
	# res$b follows X's column order: b[1] is the treatment slope, matching
	# generate_mod()'s own extraction. res$b[length(res$b)] (the last
	# covariate's slope whenever design_formula includes covariates) fed the
	# randomization test a covariate's coefficient instead of treatment's.
	if (is.null(res) || length(res$b) < 1L || !is.finite(res$b[1])){
		return(NA_real_)
	}
	private$set_fit_warm_start(as.numeric(res$params), "params", fisher = ws_fisher)
	as.numeric(res$b[1])
}

# simulate_under_lik_null(): parametric-bootstrap draw from the null fit through
# the link CDF, then the full refit (anchored at the policy warm start) and the
# null refit closure.
#' @keywords internal
#' @noRd
ordinal_cumlink_simulate_under_lik_null = function(private, spec, null_fit, fit_fn, cdf) {
	params_null = as.numeric(null_fit$params)
	y_sim       = private$simulate_param_boot_ordinal_y(spec$X, params_null, spec$y, cdf)
	if (is.null(y_sim)) return(NULL)
	X_fit    = spec$X
	j        = spec$j
	# Parametric bootstrap: use observed fit as anchor
	ws_args = private$get_backend_warm_start_args(length(params_null))
	full_res = tryCatch(
		ordinal_fit_scaled(fit_fn,
			X_fit, y_sim,
			warm_start_params = ws_args$start_params,
			warm_start_fisher_info = ws_args$warm_start_fisher_info,
			smart_cold_start = private$smart_cold_start_default
		),
		error = function(e) NULL
	)
	if (is.null(full_res) || length(full_res$params) == 0L) return(NULL)
	full_fit_boot = list(params = as.numeric(full_res$params), neg_loglik = as.numeric(full_res$neg_loglik))
	if (!is.finite(full_fit_boot$neg_loglik)) return(NULL)
	list(
		worker_data = list(y = y_sim),
		full_fit = full_fit_boot,
		fit_null = function(d, start = NULL){
			ws_args_null = private$get_backend_warm_start_args(length(params_null))
			res = tryCatch(
				ordinal_fit_scaled(fit_fn,
					X_fit, y_sim,
					warm_start_params = start %||% full_fit_boot$params,
					warm_start_fisher_info = ws_args_null$warm_start_fisher_info,
					fixed_idx = j, fixed_values = d,
					smart_cold_start = TRUE
				),
				error = function(e) NULL
			)
			if (is.null(res) || length(res) == 0L) return(NULL)
			list(params = as.numeric(res$params), neg_loglik = as.numeric(res$neg_loglik))
		},
		neg_loglik = function(fit) as.numeric(fit$neg_loglik)
	)
}

# CDF and density of each cumulative link, matching the C++ kernels in
# ordinal_fixed_link_helpers.h (cloglog: F(z) = 1 - exp(-exp(z))).
#' @keywords internal
#' @noRd
ordinal_cumlink_link_cdf_pdf = function(link) {
	switch(link,
		logit = list(cdf = stats::plogis, pdf = stats::dlogis),
		probit = list(cdf = stats::pnorm, pdf = stats::dnorm),
		cauchit = list(cdf = stats::pcauchy, pdf = stats::dcauchy),
		cloglog = list(cdf = function(z) -expm1(-exp(z)), pdf = function(z) exp(z - exp(z))),
		stop("unknown cumulative link: ", link, call. = FALSE)
	)
}

# Expected (Fisher) information of the cumulative-link ordinal model
# P(Y_i <= k | x_i) = F(z_ik), z_ik = alpha_k + eta_sign * x_i'beta, k = 1..K-1,
# in the solvers' native parameterization params = c(alpha, beta) (raw,
# increasing thresholds; eta_sign = -1 for logit/probit/cauchit, +1 for the
# cloglog solver). With pi_ik = F(z_ik) - F(z_i,k-1) (F(z_i0) = 0,
# F(z_iK) = 1) and f = F', the information is
#   I = sum_i sum_k (d pi_ik / d par)(d pi_ik / d par)' / pi_ik,
# which in blocks is
#   I[a_m, a_m]     = sum_i f_im^2 (1 / pi_im + 1 / pi_i,m+1)
#   I[a_m, a_m+1]   = -sum_i f_im f_i,m+1 / pi_i,m+1      (tridiagonal)
#   I[a_m, beta]    = eta_sign * sum_i f_im (d_im / pi_im - d_i,m+1 / pi_i,m+1) x_i'
#   I[beta, beta]   = sum_i x_i x_i' sum_k d_ik^2 / pi_ik
# with d_ik = f_ik - f_i,k-1 (f_i0 = f_iK = 0). It does not depend on y beyond
# its level set (the K categories), and it is the y-expectation of the
# observed information -hessian_fn(X, y, params). Verified against the exact
# expectation of the C++ score outer product and of the C++ negative Hessian
# (relative error < 1e-14) for all four links, v1.0.6-TODO-142; see
# R/package_metadata/audits/research_findings/2026-11-19-ordinal-cumulative-link-expected-information.md.
# Category probabilities are floored at 1e-12, as in the C++ likelihood.
# Returns NULL when params are not a valid (finite, increasing-threshold) point.
#' @keywords internal
#' @noRd
ordinal_cumlink_expected_information = function(X, y, params, link, eta_sign = -1) {
	X = as.matrix(X)
	params = as.numeric(params)
	K = length(unique(as.numeric(y)))
	n_alpha = K - 1L
	p = ncol(X)
	if (n_alpha < 1L || length(params) != n_alpha + p || any(!is.finite(params))) return(NULL)
	a = seq_len(n_alpha)
	b = n_alpha + seq_len(p)
	alpha = params[a]
	if (n_alpha > 1L && any(diff(alpha) <= 0)) return(NULL)
	cf = ordinal_cumlink_link_cdf_pdf(link)
	Z = outer(eta_sign * as.numeric(X %*% params[b]), alpha, "+")
	Fz = matrix(cf$cdf(Z), nrow(X))
	fz = matrix(cf$pdf(Z), nrow(X))
	Fext = cbind(0, Fz, 1)
	fext = cbind(0, fz, 0)
	pi_ik = pmax(Fext[, -1L, drop = FALSE] - Fext[, -(K + 1L), drop = FALSE], 1e-12)
	d_ik = fext[, -1L, drop = FALSE] - fext[, -(K + 1L), drop = FALSE]
	ratio = d_ik / pi_ik
	info = matrix(0, n_alpha + p, n_alpha + p)
	info[cbind(a, a)] = colSums(fz^2 * (1 / pi_ik[, a, drop = FALSE] + 1 / pi_ik[, a + 1L, drop = FALSE]))
	if (n_alpha > 1L) {
		off = -colSums(fz[, -n_alpha, drop = FALSE] * fz[, -1L, drop = FALSE] / pi_ik[, 2:n_alpha, drop = FALSE])
		info[cbind(1:(n_alpha - 1L), 2:n_alpha)] = off
		info[cbind(2:n_alpha, 1:(n_alpha - 1L))] = off
	}
	info_ab = eta_sign * crossprod(fz * (ratio[, a, drop = FALSE] - ratio[, a + 1L, drop = FALSE]), X)
	info[a, b] = info_ab
	info[b, a] = t(info_ab)
	info[b, b] = crossprod(X, X * rowSums(d_ik^2 / pi_ik))
	info
}

# get_likelihood_test_spec(): the score / gradient / LR spec on the columns the
# full fit kept, from the class's fitter, score and Hessian. `link` names the
# cumulative link for the expected (Fisher) information, which is computed in R
# (v1.0.6-TODO-142); the C++ fits return only the observed information
# (`observed_information` / `information`, information_type "observed";
# v1.0.6-TODO-156).
#' @keywords internal
#' @noRd
ordinal_cumlink_likelihood_test_spec = function(private, fit_fn, score_fn, hessian_fn, link, sandwich_parts_fn = NULL) {
	private$shared(estimate_only = FALSE)
	ctx = private$cached_values$likelihood_test_context
	if (is.null(ctx)) return(NULL)
	X_fit = ctx$X
	y = as.numeric(private$y)
	j_treat = as.integer(ctx$j_treat)
	full_fit = list(params = ctx$full_params, neg_loglik = ctx$full_neg_loglik)
	list(
		X = X_fit, y = y, j = j_treat,
		full_fit = full_fit,
		fit_null = function(delta, start = NULL){
			n_params = length(ctx$full_params)
			ws_args = private$get_backend_warm_start_args(n_params)
			res = tryCatch(
				ordinal_fit_scaled(fit_fn,
					X_fit, y,
					warm_start_params = start %||% ws_args$start_params,
					warm_start_fisher_info = ws_args$warm_start_fisher_info,
					fixed_idx = j_treat, fixed_values = delta,
					smart_cold_start = private$smart_cold_start_default
				),
				error = function(e) NULL
			)
			if (is.null(res) || length(res) == 0) return(NULL)
			list(params = as.numeric(res$params), neg_loglik = as.numeric(res$neg_loglik), observed_information = res$observed_information)
		},
		extract_start = function(fit){
			as.numeric(fit$params)
		},
		score = function(fit){
			score_fn(X_fit, y, as.numeric(fit$params))
		},
		observed_information = function(fit){
			-hessian_fn(X_fit, y, as.numeric(fit$params))
		},
		# Per-unit log-likelihood scores, observed information and bread in the kernel's parameterization at
		# fit$params (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-18).
		sandwich_parts = function(fit){
			if (is.null(sandwich_parts_fn)) return(NULL)
			sandwich_parts_fn(X_fit, y, as.numeric(fit$params))
		},
		fisher_information = function(fit){
			ordinal_cumlink_expected_information(X_fit, y, fit$params, link)
		},
		information = function(fit){
			fit$information %||% fit$observed_information %||% -hessian_fn(X_fit, y, as.numeric(fit$params))
		},
		neg_loglik = function(fit){ as.numeric(fit$neg_loglik) }
	)
}

# v1.0.7-TODO-124 (2026-11-27): TRUE when a full cumulative-link fit sits on a
# separation boundary, so its parameters must not seed later refits. For each
# subject the cumulative probabilities at the two cutpoints that bound its
# observed category, F(alpha_k + linpred_sign * x'beta), are checked; one within
# `tol` of 0 or 1 means the fit is running off to infinity (complete or
# quasi-complete separation). A null refit warm-started there stays stuck: on a
# quasi-separated n = 32 fixture the probit and cloglog null fits stopped at
# neg_loglik 387 from the full-fit start against 24 from a cold start, and the
# logit one returned NaN. `linpred_sign` is -1 for the logit / probit / cauchit
# solvers and +1 for cloglog (see ordinal_fit_scaled()). The heavy-tailed cauchit
# link practically never crosses `tol`, and its null refits recovered from the
# boundary start in that check, so it keeps its full start.
#' @keywords internal
#' @noRd
ordinal_cumlink_start_on_boundary = function(params, X, y, link, linpred_sign, tol = 1e-10) {
	params = as.numeric(params)
	p = ncol(X)
	n_alpha = length(params) - p
	if (n_alpha < 1L || !all(is.finite(params))) return(TRUE)
	k = match(as.numeric(y), sort(unique(as.numeric(y))))
	if (anyNA(k) || length(k) != nrow(X) || max(k) > n_alpha + 1L) return(FALSE)
	cdf = switch(link,
		logit = stats::plogis,
		probit = stats::pnorm,
		cauchit = stats::pcauchy,
		cloglog = function(g) -expm1(-exp(g)),
		stop("unknown cumulative link: ", link, call. = FALSE)
	)
	alpha = params[seq_len(n_alpha)]
	eta = linpred_sign * as.numeric(X %*% params[n_alpha + seq_len(p)])
	upper = k <= n_alpha
	lower = k >= 2L
	cum_p = cdf(c(alpha[k[upper]] + eta[upper], alpha[k[lower] - 1L] + eta[lower]))
	any(!is.finite(cum_p)) || any(pmin(cum_p, 1 - cum_p) < tol)
}

ordinal_cumlink_generate_mod = function(self, private, estimate_only, fit_fun, negate = FALSE,
		require_convergence = FALSE, cast_context = FALSE, link = "logit") {
	X_full = private$build_design_matrix()
	attempt = private$fit_with_hardened_qr_column_dropping(implicit_intercept = TRUE,
		X_full = X_full,
		required_cols = 1L,
		fit_fun = fit_fun,
		fit_ok = function(mod, X_fit, keep){
			if (is.null(mod) || length(mod$b) < 1L || !is.finite(mod$b[1])) return(FALSE)
			if (require_convergence && !is.null(mod$converged) && !isTRUE(mod$converged)) return(FALSE)
			if (estimate_only) return(TRUE)
			ssq = mod$ssq_b_j
			!is.null(ssq) && is.finite(ssq) && ssq > 0
		}
	)
	# Keep a converged point estimate if the suitability check failed only on variance.
	if (isFALSE(attempt$fit_accepted) && !is.null(attempt$fit) && (!is.finite(as.numeric(attempt$fit$b)[1L]) ||
			(require_convergence && !is.null(attempt$fit$converged) && !isTRUE(attempt$fit$converged)))) {
		private$cached_values$generate_mod_nonestimable_reason = "ordinal_cumulative_fit_unusable"
		attempt["fit"] = list(NULL)
	}
	if (!is.null(attempt$fit)){
		private$set_fit_warm_start(attempt$fit$params, "params", fisher = attempt$fit$observed_information)
		private$best_X_colnames = setdiff(colnames(attempt$X), "treatment")
		if (!estimate_only) {
			n_alpha = length(attempt$fit$params) - ncol(attempt$X)
			private$cached_values$likelihood_test_context = list(
				X = attempt$X,
				j_treat = as.integer(n_alpha + 1L),
				full_params = if (cast_context) as.numeric(attempt$fit$params) else attempt$fit$params,
				full_neg_loglik = if (cast_context) as.numeric(attempt$fit$neg_loglik) else attempt$fit$neg_loglik
			)
		}
		treatment = if (negate) -attempt$fit$b[1] else attempt$fit$b[1]
		# v1.0.7-TODO-124 (2026-11-27): hand the full native start (alphas then
		# betas) and its information matrix to standard_model_cache_shared(),
		# which stores the warm start from this return value. Returning only
		# b = c(0, treatment) made it overwrite the full start set above with a
		# length-2 "beta" start that no later "params" refit could use.
		# A start on a separation boundary is not handed on (see
		# ordinal_cumlink_start_on_boundary()); the cache then keeps the old
		# unusable length-2 start, so those fits cold-start exactly as before.
		on_boundary = ordinal_cumlink_start_on_boundary(attempt$fit$params, attempt$X, private$y,
			link = link, linpred_sign = if (negate) 1 else -1)
		if (!estimate_only && isTRUE(edi_ordinal_cumulative_data_separated(attempt$X, private$y))) {
			edi_warn_separation_once(self, private, "the cumulative-link data have a separating direction",
				link = link, advice = "Consider a likelihood-ratio p-value or a randomization test.")
			return(list(b = c(0, treatment), ssq_b_2 = NA_real_, se_na_reason = "ordinal_cumulative_separation"))
		}
		if (on_boundary) return(list(b = c(0, treatment), ssq_b_2 = attempt$fit$ssq_b_j))
		list(b = c(0, treatment), ssq_b_2 = attempt$fit$ssq_b_j,
			params = attempt$fit$params, fisher_information = attempt$fit$observed_information)
	} else {
		private$cached_values$likelihood_test_context = NULL
		NULL
	}
}

ordinal_cumlink_design_matrix = function(private) {
	X_cov = private$get_X()
	if (is.null(X_cov) || ncol(X_cov) == 0) {
		X = matrix(private$w, ncol = 1L)
		colnames(X) = "treatment"
	} else {
		X = cbind(treatment = private$w, X_cov)
	}
	X
}

# ---- v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-6): the ordinal classes' score ----
# randomization statistic. Each model class's private rand_score_residuals() hook (read by the shared
# InferenceRand$compute_score_rand_pval()) returns the per-unit scores r_i of its treatment coefficient at the null
# fit, so T(w) = sum_i w_i r_i. The null model drops every term containing w (rule-3 corollary of the plan; the
# partial proportional-odds class's treatment is always parallel, so its null keeps the nonparallel covariates'
# threshold-specific coefficients). Null design: the class's covariates, reduced to full column rank together with an
# intercept (the cutpoints play its role; count_rand_score_null_design(), a w-free choice), then centred and scaled
# (the scores are invariant to that affine map: the cutpoints / category intercepts absorb it). The class's own C++
# kernel fits the null model as the start; the C++ cores (src/rand_score_ordinal.cpp) polish it by damped Newton to
# max |null score| <= 1e-10 n and compute the per-unit scores. A null fit that does not reach max |null score| <=
# 1e-6 n is not used (NULL: the shared method reports the null fit unavailable). Any failure, including an export the
# loaded EDI.so does not have yet, returns NULL; no R fallback (DECISION-v1.1.0-TODO-300b).

# The scores, cached on the object under `key` (they depend on y, X and the design structure, never on w). A matrix
# with attribute rand_score_quadratic (the stereotype sup statistic) is kept as it is.
ordinal_rand_score_cached = function(private, key, compute) {
	cache = private$cached_values$rand_score_null_scores_by_key
	if (!is.null(cache[[key]])) return(cache[[key]])
	res = tryCatch(compute(), error = function(e) {
		if (inherits(e, "edi_unsupported_procedure")) stop(e)
		NULL
	})
	if (is.null(res) || NROW(res) != private$n || !all(is.finite(res))) return(NULL)
	if (!is.matrix(res)) res = as.numeric(res)
	cache[[key]] = res
	private$cached_values$rand_score_null_scores_by_key = cache
	res
}

# The w-free null design: covariates only (no treatment, no intercept), full column rank, centred and scaled.
ordinal_rand_score_null_X = function(private) {
	X0 = count_rand_score_null_design(private, count_rand_score_covariates(private))
	X = X0[, -1L, drop = FALSE]
	if (ncol(X) > 0L) {
		m = colMeans(X)
		s = apply(X, 2L, edi_sd)
		s[!is.finite(s) | s < 1e-12] = 1
		X = sweep(sweep(X, 2L, m, "-"), 2L, s, "/")
	}
	storage.mode(X) = "double"
	X
}

ordinal_rand_score_accepted = function(out, detail, extra = list()) {
	if (!isTRUE(out$accepted)) return(NULL)
	if (!detail) return(as.numeric(out$unit_scores))
	c(out, extra)
}

# Cumulative links (InferenceOrdinalPropOddsRegr "logit", ...OrderedProbitRegr "probit", ...CloglogRegr "cloglog",
# ...CauchitRegr "cauchit", InferenceOrdinalGCompMeanDiff "logit"; InferenceOrdinalPartialProportionalOddsRegr
# "logit" with its nonparallel covariates). Start: the link's kernel on the null design with every covariate parallel
# (the nonparallel covariates' threshold coefficients start at that common value). The scores use the reported sign
# (P(Y <= k) = F(alpha_k - x'beta - beta_T w); the cloglog kernel's coefficients are negated).
ordinal_rand_score_cumulative = function(private, link, nonparallel = character(0), detail = FALSE) {
	y = as.numeric(private$y)
	K = length(unique(y))
	if (K < 2L) return(NULL)
	X = ordinal_rand_score_null_X(private)
	np = intersect(as.character(nonparallel), colnames(X))
	Xp = X[, setdiff(colnames(X), np), drop = FALSE]
	Xn = X[, np, drop = FALSE]
	start = NULL
	if (ncol(X) > 0L) {
		fn = switch(link, logit = fast_ordinal_regression_cpp, probit = fast_ordinal_probit_regression_cpp,
			cloglog = fast_ordinal_cloglog_regression_cpp, cauchit = fast_ordinal_cauchit_regression_cpp,
			stop("ordinal_rand_score_cumulative: unknown link ", link))
		sgn = if (identical(link, "cloglog")) 1 else -1
		Xs = cbind(Xp, Xn)
		fit = tryCatch(suppressWarnings(ordinal_fit_scaled(fn, X = Xs, y = y, linpred_sign = sgn,
			smart_cold_start = TRUE, estimate_only = TRUE)), error = function(e) NULL)
		par = as.numeric(fit$params)
		if (length(par) == K - 1L + ncol(Xs) && all(is.finite(par))) {
			b = -sgn * par[K - 1L + seq_len(ncol(Xs))]
			start = c(par[seq_len(K - 1L)], b[seq_len(ncol(Xp))], rep(b[ncol(Xp) + seq_len(ncol(Xn))], K - 1L))
		}
	}
	out = ordinal_null_unit_scores_cpp("cumulative", y, Xp, starts = if (!is.null(start)) matrix(start, nrow = 1L),
		link = link, X_nonparallel = if (length(np)) Xn)
	ordinal_rand_score_accepted(out, detail, list(X = Xp, X_nonparallel = Xn, link = link, start = start))
}

# Adjacent-category logit (InferenceOrdinalAdjCatLogitRegr) and continuation-ratio logit
# (InferenceOrdinalContRatioRegr), each started from its own kernel on the null design.
ordinal_rand_score_adjcat_contratio = function(private, model = c("adjacent_category", "continuation_ratio"), detail = FALSE) {
	model = match.arg(model)
	y = as.numeric(private$y)
	K = length(unique(y))
	if (K < 2L) return(NULL)
	X = ordinal_rand_score_null_X(private)
	start = NULL
	if (ncol(X) > 0L) {
		fit = tryCatch(suppressWarnings(if (identical(model, "adjacent_category")) {
			ordinal_fit_scaled(fast_adjacent_category_logit_cpp, linpred_sign = -1, X = X, y = y)
		} else {
			ordinal_fit_scaled(fast_continuation_ratio_regression_cpp, linpred_sign = 1, warm_arg = "warm_start_beta", X = X, y = y)
		}), error = function(e) NULL)
		par = as.numeric(fit$params %||% fit$beta_full)
		if (length(par) == K - 1L + ncol(X) && all(is.finite(par))) start = par
	}
	out = ordinal_null_unit_scores_cpp(model, y, X, starts = if (!is.null(start)) matrix(start, nrow = 1L))
	ordinal_rand_score_accepted(out, detail, list(X = X, start = start))
}

# InferenceOrdinalStereotypeLogitRegr (DECISION-v1.1.0-TODO-300g). With covariates the null model identifies phi
# through phi_k x' beta: r_i = phi_{y_i} - sum_k phi_k p_ik at the null fit (the "phi" branch). With no covariates,
# or a null fit that does not determine phi (not stationary, information in phi not positive definite, or an interior
# phi_k with standard error above ORDINAL_STEREOTYPE_PHI_SE_BOUND), the statistic is the maximum standardized score
# over phi, U(w)' V^+ U(w) (the "sup" branch; about a Pearson chi-square of w by y): the hook then returns the n x q
# matrix R with T(w) = ||R' w||^2, flagged by the attribute rand_score_quadratic (the shared method takes the upper
# tail). Starts for the null fit: the kernel's cold fit, its adjacent-category start (loadings fixed at gamma = 0) and
# the multistart offsets of the cold fit (.stereotype_multistart_candidates()), each polished in C++; the lowest polished
# neg-loglik wins (the kernel's own stopping point is ~2e-3 short of the optimum, so screening on it would mislead).
ORDINAL_STEREOTYPE_PHI_SE_BOUND = 0.5
ordinal_rand_score_stereotype = function(private, detail = FALSE, phi_se_bound = ORDINAL_STEREOTYPE_PHI_SE_BOUND) {
	y = as.numeric(private$y)
	K = length(unique(y))
	if (K < 2L) return(NULL)
	X = ordinal_rand_score_null_X(private)
	p = ncol(X)
	starts = NULL
	if (p > 0L) {
		d = (K - 1L) + p + max(0L, K - 2L)
		prim = tryCatch(suppressWarnings(fast_stereotype_logit_cpp(X, y, estimate_only = TRUE)), error = function(e) NULL)
		cands = list()
		if (!is.null(prim) && length(prim$params) == d && all(is.finite(prim$params))) {
			cands = c(list(as.numeric(prim$params)), .stereotype_multistart_candidates(prim$params, X, y))
		}
		if (K >= 3L) {
			gidx = (K - 1L) + p + seq_len(K - 2L)
			adj = tryCatch(suppressWarnings(fast_stereotype_logit_cpp(X, y, fixed_idx = gidx, fixed_values = rep(0, K - 2L),
				estimate_only = TRUE)), error = function(e) NULL)
			if (!is.null(adj)) cands = c(list(as.numeric(adj$params)), cands)
		}
		cands = Filter(function(s) length(s) == d && all(is.finite(s)), lapply(cands, as.numeric))
		if (length(cands)) starts = do.call(rbind, cands)
	}
	out = stereotype_null_rand_scores_cpp(y, X, starts = starts, phi_se_bound = phi_se_bound)
	if (detail) return(c(out, list(X = X)))
	switch(out$branch,
		phi = as.numeric(out$unit_scores),
		sup = structure(as.matrix(out$score_matrix), rand_score_quadratic = TRUE),
		NULL)
}

# InferenceOrdinalKKCondAdjCatLogitRegr: the class's conditional adjacent-category likelihood with beta_T = 0 on the
# observed pairs (layout from the design structure, DECISION-v1.1.0-TODO-300k): only pairs whose two units sit in
# adjacent categories are informative (one discordant conditional-logit row each, lower-indexed unit first, no
# intercept, covariate differences); reservoir units are singleton strata and score 0, as in the class's own fit.
# Pair units get +-(y01 - expit(eta_k)) (kk_cond_adjcat_null_unit_scores_cpp()).
kk_cond_adjcat_rand_score_residuals = function(private, detail = FALSE) {
	y = as.numeric(private$y)
	n = length(y)
	if (length(unique(y)) < 2L) return(NULL)
	X = private$get_X()
	X = if (is.null(X) || length(X) == 0L) matrix(numeric(0), nrow = n, ncol = 0L) else as.matrix(X)
	storage.mode(X) = "double"
	if (nrow(X) != n) return(NULL)
	out = kk_cond_adjcat_null_unit_scores_cpp(y, as.integer(kk_rand_score_pair_ids(private)), X)
	ordinal_rand_score_accepted(out, detail, list(X = X))
}
