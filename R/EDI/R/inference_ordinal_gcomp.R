#' G-Computation Mean-Difference Inference for Ordinal Responses
#'
#' Fits a proportional-odds working model for an ordinal outcome using
#' treatment and, optionally, all recorded covariates
#' (\code{\link{fast_ordinal_regression_with_var_cpp}}), then estimates the
#' marginal difference in \strong{expected ordinal category score} by
#' G-computation — see \code{\link{gcomp_ordinal_proportional_odds_post_fit_cpp}}
#' for the exact standardization formula (\code{mean1 - mean0}). Standard
#' errors are obtained by the \strong{delta method}: the analytic gradient of
#' the mean-difference functional with respect to the fitted
#' \eqn{[\alpha, \beta]} parameters, propagated through the model's fitted
#' variance-covariance matrix, \eqn{\widehat{\mathrm{Var}}(\widehat{\mathrm{md}}) =
#' \nabla^\top \widehat{\mathrm{Var}}(\hat\theta) \nabla}. If that delta-method
#' standard error is unavailable or non-finite, the Wald-style methods
#' (\code{$compute_ci()} and \code{$compute_pval()} with
#' \code{procedure = edi_wald()})
#' all return \code{NA}, with the reason recorded and an
#' \code{edi_wald_unavailable_warning}; no bootstrap interval or p-value is
#' substituted (they fell back to the bootstrap before EDI 1.0.6).
#' Call \code{$compute_ci(procedure = edi_bootstrap())} for a
#' bootstrap interval.
#'
#' \strong{Small samples.} With unequal allocation (\code{prob_T = 0.2}, about
#' 10 treated subjects at n = 50), the delta-method Wald test rejected a true
#' null 10.2\% of the time at a nominal 5\% level with covariate adjustment
#' (intervals covered 89.8\%) and 8.6\% treatment-only. The excess is expected
#' to shrink as n grows. With so few subjects in one arm, use a larger or more
#' balanced sample, or a randomization or bootstrap test. Source: the first
#' calibration campaign (2026-11-09-8c32d060; provisional, 1000 screening
#' replicates per cell, Monte Carlo standard error about 0.007; measured at n =
#' 50 only), \url{https://github.com/kapelner/EDI/tree/calibration-results}.
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'ordinal')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(sample(1:4, 10, replace = TRUE))
#' inf = InferenceOrdinalGCompMeanDiff$new(seq_des)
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
#' Here the null fit is the proportional-odds working model on the covariates
#' and \eqn{r_i} its score of \eqn{\beta_T} (as for
#' \code{InferenceOrdinalPropOddsRegr}): at \eqn{\beta_T = 0} the marginal mean
#' difference is 0 whatever the other coefficients, so its gradient points along
#' \eqn{\beta_T}.
#' @eval rd_small_sample_section("InferenceOrdinalGCompMeanDiff")
#' @export
InferenceOrdinalGCompMeanDiff = define_inference_class(
	classname = "InferenceOrdinalGCompMeanDiff",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald"
	),
	public = list(
		#' @description Initialize the ordinal g-computation (G-Comp) inference
		#'   object for a completed design with an ordinal, uncensored response.
		#' @param des_obj A completed \code{DesignSeqOneByOne} object with an ordinal response.
		#' @param model_formula Optional formula for covariate adjustment. If \code{NULL}
		#' (default), the formula from the design object is used and its pre-computed design
		#' matrix is reused. If a formula is provided, a new design matrix is constructed from
		#' the design's imputed covariates.
		#' @param verbose Whether to print progress messages.
		#' @param smart_cold_start_default Whether to use smart cold start values by default.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		#' @description Computes the G-computation standardized mean-difference
		#'   treatment-effect estimate (see class documentation for the full
		#'   proportional-odds-based standardization).
		#' @param estimate_only If TRUE, skip variance component calculations.
		#' @return The g-computation standardized mean difference of the ordinal response (treated minus
		#'   control, in category-score units), a numeric scalar, or \code{NA_real_} when it cannot be estimated.
		#'   The value is cached on the object for the other inference methods.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$md
		},
		#' @description Recomputes the G-computation mean-difference estimate under
		#'   subject/block bootstrap weights (via
		#'   \code{\link{fast_ordinal_regression_weighted_cpp}} plus
		#'   \code{\link{gcomp_ordinal_proportional_odds_post_fit_cpp}}), used by
		#'   the Bayesian bootstrap and related weighted-resampling machinery; see
		#'   \code{\link[EDI:InferenceNonParamBootstrap]{InferenceNonParamBootstrap}}.
		#'   Runs side-effect free: the ordinary (unweighted) cached fit, warm-start
		#'   state, and rank-reduced column selection are saved before the weighted
		#'   refit and restored afterward (\code{on.exit}), so a weighted bootstrap
		#'   replicate cannot corrupt the class's own point estimate or subsequent
		#'   fits.
		#' @param subject_or_block_weights Row weights for the bootstrap sample.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @return The mean difference refit under \code{subject_or_block_weights}, a numeric scalar on the
		#'   same scale as \code{compute_estimate()}, or \code{NA_real_} when the weighted fit fails. The object's
		#'   ordinary cached fit is left unchanged.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			# Keep weighted replicate evaluation side-effect free so it cannot poison
			# the ordinary cached fit or its warm-start / model-selection state.
			saved_cached_values = private$cached_values
			saved_best_X_colnames = private$best_X_colnames
			saved_fit_warm_start = private$fit_warm_start
			saved_fit_warm_start_type = private$fit_warm_start_type
			saved_fit_warm_start_fisher = private$fit_warm_start_fisher
			on.exit({
				private$cached_values = saved_cached_values
				private$best_X_colnames = saved_best_X_colnames
				private$fit_warm_start = saved_fit_warm_start
				private$fit_warm_start_type = saved_fit_warm_start_type
				private$fit_warm_start_fisher = saved_fit_warm_start_fisher
			}, add = TRUE)
			md_w = private$weighted_gcomp_md_from_row_weights(row_weights, with_se = !isTRUE(estimate_only))
			se_w = suppressWarnings(as.numeric(attr(md_w, "se", exact = TRUE) %||% NA_real_)[1L])
			md_w = as.numeric(md_w)[1L]
			# v1.0.6-TODO-100: the Bayesian-bootstrap studentized path reads this draw's SE
			# from last_weighted_refit$s_beta_hat_T, which the isolation wrapper
			# (run_isolated_weighted_refit) snapshots from cached_values after this call
			# returns. The restore above would hand it the unweighted cache, so while that
			# wrapper is active (it rolls the cache back itself) put this draw's own
			# estimate and SE on top of the restored cache.
			if (private$weighted_refit_depth > 0L) {
				on.exit({
					private$cached_values$beta_hat_T = md_w
					private$cached_values$s_beta_hat_T = if (length(se_w) == 1L && is.finite(se_w) && se_w > 0) se_w else NA_real_
				}, add = TRUE)
			}
			md_w
		}
	),
	private = list(
		# v1.1.0-TODO-294 plan TODO-5: edi_wald(se = "HC0" / "HC1" / CR0a / CR0b / CR1): the proportional-odds working
		# fit's per-unit scores and inverse observed information (get_ordinal_regression_sandwich_parts_cpp() at theta =
		# [alpha, beta], plan TODO-18), with the C++ delta-method gradient of md (gcomp_ordinal_proportional_odds_post_fit_cpp()'s
		# grad_md) as the contrast; "classical" is the class's own delta method on the model covariance.
		wald_likelihood_parts = function(){
			private$shared(estimate_only = FALSE)
			inp = private$cached_values$ordinal_gcomp_sandwich_inputs
			if (is.null(inp)) return(edi_wald_likelihood_parts(private, NULL))
			sp = tryCatch(get_ordinal_regression_sandwich_parts_cpp(as.matrix(inp$X), as.numeric(private$y), as.numeric(inp$theta)),
				error = function(e) NULL)
			edi_wald_likelihood_parts(private, sp, gradient = as.numeric(inp$grad))
		},
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-6): the score randomization hook read by
		# the shared compute_score_rand_pval(). The proportional-odds working model's score of beta_T: at beta_T = 0
		# the marginal mean difference is 0 for every (alpha, gamma), so its gradient points along beta_T and the PO
		# score is the statistic for the class's estimand (ordinal_rand_score_cumulative(private, "logit")).
		rand_score_residuals = function() ordinal_rand_score_cached(private, "cumulative|logit",
			function() ordinal_rand_score_cumulative(private, "logit")),
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			if (is.null(private$best_X_colnames)){
				private$shared(estimate_only = TRUE)
			}
			if (is.null(private$best_X_colnames)){
				return(self$compute_estimate(estimate_only = estimate_only))
			}
			X_cols = private$best_X_colnames
			X_data = private$get_X()
			X_fit = if (length(X_cols) == 0L){
				matrix(private$w, ncol = 1, dimnames = list(NULL, "treatment"))
			} else {
				X_cov = X_data[, intersect(X_cols, colnames(X_data)), drop = FALSE]
				cbind(treatment = private$w, X_cov)
			}
			n_params = (length(sort(unique(private$y))) - 1L) + ncol(X_fit)
			# v1.0.6-TODO-119: every proportional-odds fit goes through the shared
			# column-scaling wrapper (as InferenceOrdinalPropOddsRegr does), so the
			# estimate does not depend on covariate location/scale; warm starts
			# stay in the original parameterization.
			fit = tryCatch(
				ordinal_fit_scaled(fast_ordinal_regression_cpp,
					X = X_fit, y = as.numeric(private$y),
					warm_start_params = private$get_fit_warm_start_for_length("params", n_params),
					warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
					smart_cold_start = private$smart_cold_start_default
				),
				error = function(e) NULL
			)
			if (is.null(fit) || length(fit$b) == 0 || is.null(fit$alpha)){
				return(NA_real_)
			}
			private$set_fit_warm_start(fit$params, "params", fisher = fit$observed_information)
			res = gcomp_ordinal_proportional_odds_post_fit_cpp(
				X_fit = X_fit,
				coef_hat = as.numeric(fit$b),
				alpha_hat = as.numeric(fit$alpha),
				j_treat = 1L
			)
			as.numeric(res$md)
		},
		build_design_matrix = function(){
			intercept_treatment_covariate_design_matrix(private$get_X(), private$w)
		},
		get_covariate_names = function(){
			gcomp_covariate_names(private$get_X())
		},
		shared = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			if (estimate_only && !is.null(private$cached_values$md)) return(invisible(NULL))
			X_full = private$build_design_matrix()
			# v1.0.7-TODO-256: reduce like the weighted path below (shared helper,
			# design order, not-identified warning); the full fit used to run on the
			# unreduced, possibly aliased matrix.
			reduced = private$reduce_design_matrix_preserving_treatment(X_full)
			X_fit = if (!is.null(reduced$X) && identical(as.integer(reduced$j_treat), 2L)) reduced$X[, -1, drop = FALSE] else X_full[, -1, drop = FALSE]
			j_treat = 1
			# v1.0.6-TODO-119: shared column-scaling wrapper (see
			# ordinal_fit_scaled()); the fit, vcov and Fisher information come back
			# in the original parameterization.
			fit = tryCatch(
				if (estimate_only) {
					n_params = ncol(X_fit) + length(sort(unique(private$y))) - 1L
					ordinal_fit_scaled(fast_ordinal_regression_cpp,
						X = X_fit,
						y = as.numeric(private$y),
						warm_start_params = private$get_fit_warm_start_for_length("params", n_params),
						warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
						smart_cold_start = private$smart_cold_start_default
					)
				} else {
					ordinal_fit_scaled(fast_ordinal_regression_with_var_cpp, X = X_fit, y = as.numeric(private$y))
				},
				error = function(e) NULL
			)
			if (is.null(fit) || length(fit$b) == 0 || is.null(fit$alpha)){
				private$cached_values$mean1 = NA_real_
				private$cached_values$mean0 = NA_real_
				private$cached_values$md = NA_real_
				private$cached_values$se_md = NA_real_
				return(invisible(NULL))
			}
			private$best_X_colnames = setdiff(colnames(X_fit), "treatment")
			coef_hat = as.numeric(fit$b)
			alpha_hat = as.numeric(fit$alpha)
			res = gcomp_ordinal_proportional_odds_post_fit_cpp(
				X_fit = X_fit,
				coef_hat = coef_hat,
				alpha_hat = alpha_hat,
				j_treat = j_treat
			)
			private$cached_values$mean1 = res$mean1
			private$cached_values$mean0 = res$mean0
			private$cached_values$md = res$md
			if (estimate_only) {
				private$cached_values$beta_hat_T = private$cached_values$md
				private$cached_values$s_beta_hat_T = NA_real_
				private$set_fit_warm_start(fit$params, "params", fisher = fit$observed_information)
				return(invisible(NULL))
			}
			theta = c(alpha_hat, coef_hat)
			vcov_mat = if (!is.null(fit$vcov)) as.matrix(fit$vcov) else NULL
			if (!is.null(vcov_mat) && length(theta) > 0L &&
				 nrow(vcov_mat) == length(theta) && ncol(vcov_mat) == length(theta)){
				grad = private$compute_md_gradient(X_fit, theta, length(alpha_hat), j_treat)
				# v1.1.0-TODO-294 plan TODO-5: the working fit and the delta gradient, for edi_wald()'s sandwich types
				private$cached_values$ordinal_gcomp_sandwich_inputs = list(X = X_fit, theta = theta, grad = grad)
				var_md = as.numeric(crossprod(grad, vcov_mat %*% grad))
				private$cached_values$se_md = if (is.finite(var_md) && var_md > 0) sqrt(var_md) else NA_real_
			} else {
				private$cached_values$se_md = NA_real_
			}
			private$cached_values$beta_hat_T = private$cached_values$md
			private$cached_values$s_beta_hat_T = private$cached_values$se_md
		},
		# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md TODO-18): the delta-method gradient of md in
		# theta = [alpha, beta] is the analytic one computed in C++ (gcomp_ordinal_proportional_odds_post_fit_cpp()'s
		# grad_md); it replaced a central finite difference here (2 (K - 1 + p) post-fit calls). `base_step` is kept
		# for the old signature and ignored.
		compute_md_gradient = function(X_fit, theta, n_alpha, j_treat, base_step = 1e-6){
			alpha_vec = theta[seq_len(n_alpha)]
			coef_vec = theta[(n_alpha + 1):length(theta)]
			as.numeric(
				gcomp_ordinal_proportional_odds_post_fit_cpp(
					X_fit = X_fit,
					coef_hat = coef_vec,
					alpha_hat = alpha_vec,
					j_treat = j_treat
				)$grad_md
			)
		},
		compute_md_from_theta = function(X_fit, theta, n_alpha, j_treat){
			alpha_vec = theta[seq_len(n_alpha)]
			coef_vec = theta[(n_alpha + 1):length(theta)]
			as.numeric(
				gcomp_ordinal_proportional_odds_post_fit_cpp(
					X_fit = X_fit,
					coef_hat = coef_vec,
					alpha_hat = alpha_vec,
					j_treat = j_treat
				)$md
			)
		},
		weighted_gcomp_md_from_row_weights = function(row_weights, with_se = FALSE){
			X_full = private$build_design_matrix()
			reduced = private$reduce_design_matrix_preserving_treatment(X_full)
			if (is.null(reduced$X) || !is.finite(reduced$j_treat)) return(NA_real_)
			X_fit = reduced$X[, -1, drop = FALSE]
			j_treat = reduced$j_treat - 1L
			ok = is.finite(row_weights) & row_weights > 0 & is.finite(private$y)
			if (sum(ok) <= ncol(X_fit)) return(NA_real_)
			X_fit_ok = X_fit[ok, , drop = FALSE]
			y_ok = as.numeric(private$y[ok])
			n_params = ncol(X_fit_ok) + length(sort(unique(y_ok))) - 1L
			try_weighted_fit = function(start_params = NULL, start_fisher = NULL){
				tryCatch(
					ordinal_fit_scaled(fast_ordinal_regression_weighted_cpp,
						X = X_fit_ok,
						y = y_ok,
						weights = as.numeric(row_weights[ok]),
						warm_start_params = start_params,
						warm_start_fisher_info = start_fisher,
						smart_cold_start = private$smart_cold_start_default
					),
					error = function(e) NULL
				)
			}
			mod = NULL
			start_candidates = list(
				list(
					params = private$get_fit_warm_start_for_length("params", n_params),
					fisher = private$get_fit_warm_start_fisher(n_params)
				)
			)
			if (is.null(start_candidates[[1L]]$params)) {
				unweighted_fit = tryCatch(
					ordinal_fit_scaled(fast_ordinal_regression_cpp,
						X = X_fit_ok,
						y = y_ok,
						warm_start_params = NULL,
						warm_start_fisher_info = NULL,
						smart_cold_start = private$smart_cold_start_default
					),
					error = function(e) NULL
				)
				if (!is.null(unweighted_fit) && !is.null(unweighted_fit$params)) {
					start_candidates[[length(start_candidates) + 1L]] = list(
						params = as.numeric(unweighted_fit$params),
						fisher = unweighted_fit$observed_information %||% NULL
					)
				}
			}
			start_candidates[[length(start_candidates) + 1L]] = list(params = NULL, fisher = NULL)
			for (cand in start_candidates) {
				mod = try_weighted_fit(cand$params, cand$fisher)
				if (!is.null(mod) && !is.null(mod$b) && length(mod$b) > 0L && !is.null(mod$alpha)) break
			}
			if (is.null(mod)) return(NA_real_)
			coef_hat = as.numeric(mod$b)
			alpha_hat = as.numeric(mod$alpha)
			if (!length(coef_hat) || !length(alpha_hat) || j_treat < 1L || j_treat > length(coef_hat)) return(NA_real_)
			private$set_fit_warm_start(as.numeric(mod$params), "params", fisher = mod$observed_information)
			private$best_X_colnames = setdiff(colnames(X_fit_ok), "treatment")
			res = tryCatch(
				gcomp_ordinal_proportional_odds_post_fit_cpp(
					X_fit = X_fit_ok,
					coef_hat = coef_hat,
					alpha_hat = alpha_hat,
					j_treat = j_treat
				),
				error = function(e) NULL
			)
			if (is.null(res)) return(NA_real_)
			md = as.numeric(res$md)
			if (isTRUE(with_se)) {
				# v1.0.6-TODO-100: delta-method SE of the weighted mean difference, the
				# weighted analogue of shared()'s model-based SE. The weighted fit's vcov
				# is the inverse weighted observed information; weights are treated as
				# frequency weights rescaled to mean one over all rows (as
				# gcomp_weighted_logistic_sandwich_vcov() does), so the result does not
				# depend on their overall scale and unit weights reproduce the
				# unweighted se_md.
				attr(md, "se") = NA_real_
				w_all = as.numeric(row_weights)
				w_all[!is.finite(w_all) | w_all < 0] = 0
				w_scale = mean(w_all)
				theta = c(alpha_hat, coef_hat)
				vcov_raw = if (!is.null(mod$vcov)) tryCatch(as.matrix(mod$vcov), error = function(e) NULL) else NULL
				if (is.finite(w_scale) && w_scale > 0 && !is.null(vcov_raw) &&
					nrow(vcov_raw) == length(theta) && ncol(vcov_raw) == length(theta) && all(is.finite(vcov_raw))) {
					grad = tryCatch(private$compute_md_gradient(X_fit_ok, theta, length(alpha_hat), j_treat),
						error = function(e) NULL)
					if (!is.null(grad) && all(is.finite(grad))) {
						var_md = as.numeric(crossprod(grad, (vcov_raw * w_scale) %*% grad))
						if (is.finite(var_md) && var_md > 0) attr(md, "se") = sqrt(var_md)
					}
				}
			}
			md
		},
		has_finite_md_se = function(){
			se = private$cached_values$se_md
			is.finite(se) && se > 0
		},
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			private$cached_values$s_beta_hat_T %||% private$cached_values$se_md %||% NA_real_
		},
		get_degrees_of_freedom = function(){
			private$shared(estimate_only = FALSE)
			private$cached_values$df %||% NA_real_
		},
		# Pinned, not a function literal: a `#'` block here would land on the next method's section.
		# @description Uses the shared randomization two-sided p-value contract; see
		#   \code{\link[EDI:InferenceRand]{InferenceRand}}.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# @description Computes a \eqn{1-\alpha} confidence interval for the
		#   G-Comp mean difference using the delta-method standard error (see
		#   class documentation); \code{NA} with an
		#   \code{edi_wald_unavailable_warning} if that standard error is
		#   unavailable. Identical to \code{$compute_ci(procedure = edi_wald())}.
		# @param alpha The significance level (default 0.05).
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			edi_warn_cluster_independence_once(self, private, "wald")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			private$shared()
			if (!private$has_finite_md_se()){
				# v1.0.6-TODO-225: was a bootstrap fallback; a Wald request gets Wald or NA.
				return(edi_wald_unavailable_na(self, private, alpha = alpha))
			}
			z_val = stats::qnorm(1 - alpha / 2)
			ci = private$cached_values$md + c(-1, 1) * z_val * private$cached_values$se_md
			names(ci) = edi_ci_names(alpha)
			ci
		},
		# @description Computes a two-sided Wald p-value testing \eqn{H_0:
		#   \mathrm{md} = \code{delta}} using the delta-method standard error (see
		#   class documentation); \code{NA} with an
		#   \code{edi_wald_unavailable_warning} if that standard error is
		#   unavailable. Identical to \code{$compute_pval(procedure = edi_wald())}.
		# @param delta The null treatment effect (default 0).
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			edi_warn_cluster_independence_once(self, private, "wald")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			private$shared()
			if (!private$has_finite_md_se()){
				# v1.0.6-TODO-225: was a bootstrap fallback; a Wald request gets Wald or NA.
				return(edi_wald_unavailable_na(self, private))
			}
			z_val = (private$cached_values$md - delta) / private$cached_values$se_md
			2 * stats::pnorm(-abs(z_val))
		},
		# @description Identical to \code{$compute_ci()}
		#   (both compute the same delta-method-based Wald interval, \code{NA}
		#   when its standard error is unavailable); provided as an explicit alias for callers
		#   that want to name the Wald method directly rather than via the
		#   generic "asymptotic" dispatch.
		# @param alpha The significance level (default 0.05).
		# @template return-asymp-confidence-interval
		compute_wald_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_confidence_interval")
			edi_warn_cluster_independence_once(self, private, "wald")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			private$shared()
			if (!private$has_finite_md_se()){
				# v1.0.6-TODO-225: was a bootstrap fallback; a Wald request gets Wald or NA.
				return(edi_wald_unavailable_na(self, private, alpha = alpha))
			}
			z_val = stats::qnorm(1 - alpha / 2)
			ci = private$cached_values$md + c(-1, 1) * z_val * private$cached_values$se_md
			names(ci) = edi_ci_names(alpha)
			ci
		},
		# @description Identical to \code{$compute_pval()} (both
		#   compute the same delta-method-based Wald p-value, \code{NA} when its
		#   standard error is unavailable); provided as an explicit alias for callers that
		#   want to name the Wald method directly rather than via the generic
		#   "asymptotic" dispatch.
		# @param delta The null treatment effect (default 0).
		# @template return-asymp-two-sided-pval
		compute_wald_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_two_sided_pval")
			edi_warn_cluster_independence_once(self, private, "wald")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			private$shared()
			if (!private$has_finite_md_se()){
				# v1.0.6-TODO-225: was a bootstrap fallback; a Wald request gets Wald or NA.
				return(edi_wald_unavailable_na(self, private))
			}
			z_val = (private$cached_values$md - delta) / private$cached_values$se_md
			2 * stats::pnorm(-abs(z_val))
		}
	),
	overrides = list(
		public = c(
			"compute_estimate", "compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_two_sided_pval_private",
			"compute_wald_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"compute_wald_confidence_interval_private",
			"compute_rand_two_sided_pval_private",
			"get_standard_error", "get_degrees_of_freedom",
			"compute_treatment_estimate_during_randomization_inference",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate"
		)
	),
	metadata = list(likelihood_tier = "none")
)
