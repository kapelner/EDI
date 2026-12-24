# Refs: DECISION-v1.1.0-TODO-300f
#' Robust (Sandwich-Variance) Poisson Regression Inference for Count Responses
#'
#' Fits the same Poisson log-link mean model as
#' \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}} (point
#' estimate via \code{\link{fast_poisson_regression_cpp}}, maximum likelihood),
#' but computes standard errors via a \strong{Huber-White (Eicker-Huber-White)
#' sandwich} estimator instead of the model-based Poisson Fisher information or
#' the quasi-Poisson dispersion scaling used by
#' \code{\link[EDI:InferenceCountQuasiPoisson]{InferenceCountQuasiPoisson}}:
#' \eqn{\widehat{\mathrm{Var}}(\hat\beta) = B\,M\,B}, with "bread" \eqn{B =
#' (X^\top \hat W X)^{-1}} (the Poisson Fisher information at \eqn{\hat\beta})
#' and "meat" \eqn{M = X^\top \mathrm{diag}((y_i-\hat\mu_i)^2) X} (the empirical
#' score outer product), via \code{robust_sandwich_variance_from_xtwx_cpp()}. This
#' is robust to arbitrary mean-variance misspecification (not just
#' proportional overdispersion), at the cost of somewhat higher variance in the
#' SE estimate itself for small samples. This class has no likelihood-ratio/
#' score/gradient testing capability (\code{likelihood_tier = "quasi"}): only
#' Wald inference is available. Rank-deficient covariate columns are dropped
#' automatically before fitting.
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'count')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rpois(10, 2))
#' inf = InferenceCountRobustPoisson$new(seq_des)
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
#' statistic is unchanged). At \code{delta != 0} it tests the rounded log shift \eqn{Y_i(1) =
#' \mathrm{round}(Y_i(0) e^{\delta})}, the one the default randomization CI inverts:
#' the null fit is refit on the imputed control counts (\eqn{\mathrm{round}(Y_i e^{-\delta})} for treated units).
#' This null is \strong{approximate}: rounding is not invertible and zero counts never move under a
#' multiplicative shift, so with many zeros it is a poor model of a rate change. Transformed responses are
#' refused.
#' Here \eqn{r_i = y_i - \hat\mu_i} from the Poisson mean model fit on the
#' intercept and covariates (the sandwich variance does not enter \eqn{T}), the
#' same statistic as \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}}.
#'
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))} inverts this test on
#' one set of \code{r} reference allocations shared by every \eqn{\delta} (all \code{r} draws at every
#' \eqn{\delta}; a \eqn{\delta} costs one null fit and a dot product per draw). The scores are not linear in
#' \eqn{\delta}, so each bound is searched: outward from the estimate by doubling steps, then bisection to
#' \code{pval_epsilon} times a standard-error guess, reporting the rejected end of the final bracket. The
#' interval is for the log rate ratio \eqn{\delta} and is approximate, as the null is (through the rounding the
#' p-value is a step function of \eqn{\delta}).
#' @eval rd_small_sample_section("InferenceCountRobustPoisson")
#' @export
InferenceCountRobustPoisson = define_inference_class(
	classname = "InferenceCountRobustPoisson",
	inherit = Inference,
	components = c(
		"CountCompositeLikelihood",
		"RobustSandwich",
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald"
	),
	public = list(

		#' @description Initialize a robust (sandwich-variance) Poisson regression
		#'   inference object for a completed design with a count, uncensored
		#'   response.
		#' @param des_obj A completed \code{Design} object with a count response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose  		Whether to print progress messages.
		#' @param smart_cold_start_default Whether to use smart starting values for the optimizer.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		#' @description Computes the Poisson treatment coefficient \eqn{\hat\beta_T}
		#'   via \code{\link{fast_poisson_regression_cpp}} (see class documentation
		#'   for the sandwich-variance model). Rank-deficient covariate columns are
		#'   dropped before fitting.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			robust_poisson_warn_point_fit_drop(self, private)
			# v1.0.7-TODO-235: an NA estimate says why, on every call.
			edi_estimate_na_explained(self, private, private$cached_values$beta_hat_T,
				reason = private$cached_values$estimate_na_reason)
		},
		#' @description Recomputes the Poisson-mean-model treatment estimate under
		#'   subject/block bootstrap weights (via
		#'   \code{\link{fast_poisson_regression_weighted_cpp}}), used by the
		#'   Bayesian bootstrap and related weighted-resampling machinery; see
		#'   \code{\link[EDI:InferenceBayesianBootstrap]{InferenceBayesianBootstrap}}.
		#'   When \code{estimate_only = FALSE}, also computes a weighted
		#'   Huber-White sandwich standard error (fixed 2026-09-07 -- previously
		#'   always \code{NA} regardless of \code{estimate_only}, which starved
		#'   the Bayesian-bootstrap studentized/BCa variants of a per-replicate
		#'   SE and left them NA on the large majority of calls).
		#' @param subject_or_block_weights Bootstrap weights at the subject or block level.
		#' @param estimate_only If TRUE, skip the sandwich-variance computation.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = as.numeric(private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights))
			attempt = private$fit_with_hardened_qr_column_dropping(
				# DECISION-v1.0.7-TODO-235: the point fit's (possibly reduced) design, so the
				# resamples and the point estimate are fit on the same columns.
				X_full = robust_poisson_point_fit_design(private),
				required_cols = c(1L, 2L),
				fit_fun = function(X_fit, keep){
					res = tryCatch(
						fast_poisson_regression_weighted_cpp(
							X = X_fit,
							y = as.numeric(private$y),
							weights = row_weights,
							warm_start_beta = private$get_fit_warm_start_for_length("beta", ncol(X_fit)),
							smart_cold_start = private$smart_cold_start_default,
							warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X_fit))
						),
						error = function(e) {
							if (is_edi_control_condition(e)) stop(e)
							NULL
						}
					)
					if (is.null(res)) return(NULL)
					ssq_b_j = NA_real_
					if (!estimate_only && !is.null(res$mu) && !is.null(res$XtWX)) {
						# Weighted Huber-White sandwich: robust_sandwich_meat_
						# from_residuals(X, r) computes crossprod(X, X*r^2); scaling
						# the raw residuals by sqrt(row_weights) before that call
						# makes r^2 = row_weights * raw_residual^2, i.e. exactly the
						# weighted meat sum_i w_i*e_i^2*x_i x_i' -- the standard
						# weighted-HC0 sandwich, using the already-weighted XtWX
						# from this fit as the bread, same pattern already used by
						# this class's own unweighted fit_count_model_with_var().
						j_treat = match(2L, keep)
						if (!is.na(j_treat)) {
							weighted_resid = (as.numeric(private$y) - as.numeric(res$mu)) * sqrt(row_weights)
							ssq_b_j = robust_sandwich_variance_from_xtwx_cpp(
								X = X_fit,
								residuals = weighted_resid,
								XtWX = res$XtWX,
								j = j_treat
							)
						}
					}
					list(b = res$b, XtWX = res$XtWX %||% res$fisher_information, ssq_b_2 = ssq_b_j)
				},
				fit_ok = function(mod, X_fit, keep){
					!is.null(mod) && length(mod$b) >= 2L && is.finite(mod$b[2L])
				}
			)
			private$cached_mod = attempt$fit
			if (is.null(attempt$fit) || is.null(attempt$fit$b) || length(attempt$fit$b) < 2L || !is.finite(attempt$fit$b[2L])) {
				private$cached_values$beta_hat_T = NA_real_
				private$cached_values$s_beta_hat_T = NA_real_
				private$cached_values$df = NA_real_
				return(NA_real_)
			}
			private$cached_values$beta_hat_T = as.numeric(attempt$fit$b[2L])
			ssq = attempt$fit$ssq_b_2
			private$cached_values$s_beta_hat_T = if (!is.null(ssq) && is.finite(ssq) && ssq > 0) sqrt(ssq) else NA_real_
			private$cached_values$df = NA_real_
			private$set_fit_warm_start(as.numeric(attempt$fit$b), "beta", fisher = attempt$fit$XtWX)
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-5): the score randomization hook read by
		# the shared compute_score_rand_pval(). The Poisson mean model's score: null fit Poisson of y on [1 | X], r_i =
		# y_i - mu_i (C++ count_null_unit_scores_cpp()); the dispersion / sandwich only rescales T.
		rand_score_residuals = function(delta = 0) rand_score_at_delta(self, private, "poisson", function() count_rand_score_poisson(private), delta),
		# v1.0.6-TODO-216: never warm-start from a separated fit (see
		# edi_poisson_warm_start_on_boundary()).
		warm_start_on_separation_boundary = function(start) edi_poisson_warm_start_on_boundary(start),
		best_X_colnames = NULL,
		# DECISION-v1.0.7-TODO-235: the columns of the point fit's design after the hardened
		# column drop (NULL when the full design converged), and the covariates it dropped.
		# Private fields, not cached_values, so clones (bootstrap workers) keep them.
		point_fit_cols = NULL,
		point_fit_dropped = NULL,
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			if (is.null(private$best_X_colnames)){
				private$shared(estimate_only = TRUE)
			}
			robust_poisson_warn_point_fit_drop(self, private)
			if (is.null(private$best_X_colnames)){
				return(self$compute_estimate(estimate_only = estimate_only))
			}
			X_cols = private$best_X_colnames
			X_data = private$get_X()

			if (length(X_cols) == 0L){
				X = cbind(1, private$w)
			} else {
				X_cov = X_data[, intersect(X_cols, colnames(X_data)), drop = FALSE]
				X = cbind(1, treatment = private$w, X_cov)
			}
				res = tryCatch(
					fast_poisson_regression_cpp(
						X = X, y = as.numeric(private$y),
						warm_start_beta = private$get_fit_warm_start_for_length("beta", ncol(X)),
						smart_cold_start = private$smart_cold_start_default,
						warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X)),
						estimate_only = TRUE
					),
					error = function(e) {
						if (is_edi_control_condition(e)) stop(e)
						NULL
					}
				)

			if (is.null(res) || !is.finite(res$b[2])){
				return(NA_real_)
			}
			private$set_fit_warm_start(res$b, "beta", fisher = res$XtWX)
			as.numeric(res$b[2])
		},
		supports_reusable_bootstrap_worker = function(){
			TRUE
		},
		build_design_matrix = function(){
			private$create_design_matrix()
		},
		fit_count_model_with_var = function(X, estimate_only = FALSE, reduce = TRUE){
			# reduce = FALSE: X is already full rank with treatment in column 2 (the hardened walk's
			# designs), and the index-keyed reduced-design caches must not see its narrower widths.
			reduced = if (reduce) private$reduce_design_matrix_preserving_treatment_fixed_covariates(X) else
				list(X = as.matrix(X), keep = seq_len(ncol(X)), j_treat = 2L)
			X_fit = reduced$X
			j_treat = reduced$j_treat
			# v1.0.7-TODO-235: why the fit gave no estimate, for compute_estimate()'s warning.
			private$cached_values$estimate_na_reason = NULL
			if (is.null(X_fit) || !is.finite(j_treat) || nrow(X_fit) <= ncol(X_fit)){
				private$cached_values$estimate_na_reason = "robust_poisson_design_unusable"
				return(list(b = rep(NA_real_, ncol(X)), ssq_b_2 = NA_real_, X_fit = X_fit, j_treat = j_treat))
			}
			mod = tryCatch(
				fast_poisson_regression_cpp(
					X = X_fit, y = as.numeric(private$y),
					warm_start_beta = private$get_fit_warm_start_for_length("beta", ncol(X_fit)),
					smart_cold_start = private$smart_cold_start_default,
					warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X_fit)),
					estimate_only = estimate_only
				),
				error = function(e) {
					if (is_edi_control_condition(e)) stop(e)
					NULL
				}
			)

			if (is.null(mod)){
				private$cached_values$estimate_na_reason = "robust_poisson_fit_failed"
				return(list(b = rep(NA_real_, ncol(X)), ssq_b_2 = NA_real_, X_fit = X_fit, j_treat = j_treat))
			}
			coef_hat = as.numeric(mod$b)
			# v1.0.6-TODO-201: an unconverged IRLS fit (e.g. stuck at the zero start for
			# large counts) is not an estimate; do not evaluate the sandwich there.
			if (length(coef_hat) != ncol(X_fit) || any(!is.finite(coef_hat)) || isFALSE(mod$converged)){
				# e.g. covariates that drive some fitted rates to 0 (quasi-separation): no finite MLE
				private$cached_values$estimate_na_reason = "robust_poisson_fit_not_converged"
				return(list(b = rep(NA_real_, ncol(X)), ssq_b_2 = NA_real_, X_fit = X_fit, j_treat = j_treat))
			}

			b_full = rep(NA_real_, ncol(X))
			b_full[reduced$keep] = coef_hat
			names(b_full) = colnames(X)
			if (estimate_only){
				return(list(b = b_full, ssq_b_2 = NA_real_, X_fit = X_fit, j_treat = j_treat, mod = mod, XtWX = mod$XtWX))
			}

			mu_hat = as.numeric(mod$mu)
			resid = as.numeric(private$y) - mu_hat
			ssq_b_j = robust_sandwich_variance_from_xtwx_cpp(
				X = X_fit,
				residuals = resid,
				XtWX = mod$XtWX,
				j = j_treat
			)
			list(b = b_full, ssq_b_2 = ssq_b_j, mod = mod, XtWX = mod$XtWX, X_fit = X_fit, j_treat = j_treat)
		},
		# v1.1.0-TODO-294 TODO-4: the fit behind edi_wald(se = <"classical", HC, CR>), for the C++ sandwich engine
		# (edi_unified_wald_glm_sandwich_fit(), helper_robust_sandwich.R). The class fits with fast_poisson_regression_cpp(),
		# which returns no sandwich_parts, so the Poisson _with_var fitter is rerun on the same design from the converged
		# coefficients (it stops at once) to get them; the engine checks its estimate is the class's. "classical" is the
		# Poisson model-based SE (the parts' bread); the class-default SE is HC0.
		# DECISION-v1.0.7-TODO-235: the sandwich types (the default since v1.1.0-TODO-294 plan TODO-10) say that the
		# point fit dropped covariates on every call, as the class's own Wald does (called by
		# edi_unified_wald_sandwich_dispatch() before its per-object sandwich cache).
		wald_sandwich_call_notices = function(){
			private$shared(estimate_only = FALSE)
			robust_poisson_warn_point_fit_drop(self, private)
		},
		wald_glm_parts = function(){
			private$shared(estimate_only = FALSE)
			mod = private$cached_mod
			ctx = private$cached_values$likelihood_test_context
			X_fit = mod$X_fit %||% ctx$X
			b = as.numeric((mod$mod %||% mod)$b)
			if (is.null(mod) || is.null(X_fit) || length(b) != ncol(X_fit) || !all(is.finite(b))) return(NULL)
			j = as.integer(mod$j_treat %||% ctx$j_treat %||% 2L)
			na_reason = edi_poisson_treatment_na_reason(X_fit, private$y, private$w, b, j)
			if (!is.null(na_reason)) return(list(na_reason = na_reason))
			refit = tryCatch(fast_poisson_regression_with_var_cpp(X = X_fit, y = as.numeric(private$y), j = j,
				warm_start_beta = b), error = function(e) NULL)
			if (is.null(refit)) return(list(na_reason = "sandwich_fit_unavailable"))
			edi_wald_glm_parts_from_mod(private, refit, j = j)
		},
		generate_mod = function(estimate_only = FALSE){
			X_full = private$build_design_matrix()
			X_point = robust_poisson_point_fit_design(private, X_full)
			model_output = private$fit_count_model_with_var(X_point, estimate_only = estimate_only)
			# DECISION-v1.0.7-TODO-235 (owner 2026-11-29, option (b) ending in (c)): when the
			# covariate-adjusted point fit does not give a finite treatment coefficient, refit
			# through the same hardened column drop the weighted (bootstrap) refit uses, dropping
			# covariates one at a time (last first) down to the treatment-only fit; the intercept
			# and treatment are never dropped. The chosen columns are kept for every later fit
			# (Wald, randomization, bootstrap workers). Not inside resampling: draws use the
			# point fit's columns.
			if (is.null(private$point_fit_cols) && isTRUE(private$harden) && is.null(private$active_resampling_operation) &&
					ncol(X_full) > 2L && !(length(model_output$b) >= 2L && is.finite(model_output$b[2L]))) {
				refit = robust_poisson_hardened_point_refit(self, private, X_full, estimate_only)
				if (!is.null(refit)) model_output = refit
			}
			if (!is.null(model_output$b)) {
				private$cached_values$likelihood_test_context = list(
					X = model_output$X_fit %||% private$build_design_matrix(),
					j_treat = model_output$j_treat %||% 2L
				)
				private$best_X_colnames = setdiff(colnames(model_output$X_fit), c("(Intercept)", "treatment"))
			} else {
				private$cached_values$likelihood_test_context = NULL
			}
			model_output
		},
		# Pinned, not a function literal: a `#'` block here would land on the next method's section.
		# @description Uses the shared randomization two-sided p-value contract; see
		#   \code{\link[EDI:InferenceRand]{InferenceRand}}.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# @description Computes a \eqn{1-\alpha} level confidence interval for the
		#   robust Poisson treatment coefficient \eqn{\hat\beta_T}, using the
		#   Huber-White sandwich standard error (see class documentation). See
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared
		#   asymptotic confidence-interval contract this delegates to.
		# @param alpha Significance level. Default 0.05.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			private$shared(estimate_only = FALSE)
			robust_poisson_warn_point_fit_drop(self, private)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Computes a two-sided Wald p-value testing \eqn{H_0:
		#   \beta_T = \code{delta}}, from the same Huber-White sandwich standard
		#   error used by \code{$compute_ci()}. See
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared
		#   asymptotic two-sided p-value contract this delegates to.
		# @param delta Null treatment effect value.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			private$shared(estimate_only = FALSE)
			robust_poisson_warn_point_fit_drop(self, private)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		}
		),
		metadata = list(likelihood_tier = "quasi"),
		overrides = list(
			public = c(
				"compute_estimate", "compute_estimate_with_bootstrap_weights"
			),
			private = c(
				"compute_asymp_two_sided_pval_private",
				"compute_asymp_confidence_interval_private",
				"compute_rand_two_sided_pval_private",
				"best_X_colnames",
				"compute_treatment_estimate_during_randomization_inference",
				"supports_reusable_bootstrap_worker", "build_design_matrix",
				"fit_count_model_with_var", "generate_mod",
				"get_standard_error", "get_degrees_of_freedom",
				"get_supported_testing_types_impl",
				"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
				"mark_jackknife_nonestimable_if_block_unsupported",
				"create_bootstrap_worker_state", "load_bootstrap_sample_into_worker",
				"compute_bootstrap_worker_estimate"
			)
		)
	)

# DECISION-v1.0.7-TODO-235: the design the point fit uses, the full design or its
# hardened-drop columns.
robust_poisson_point_fit_design = function(private, X_full = private$build_design_matrix()) {
	cols = private$point_fit_cols
	if (is.null(cols) || !all(cols %in% colnames(X_full))) return(X_full)
	X_full[, cols, drop = FALSE]
}

# DECISION-v1.0.7-TODO-235b: TRUE when a Poisson fit sits on the zero-rate boundary,
# i.e. some fitted mean is below 1e-8 times the mean count. When a covariate pattern has
# no events the MLE is at infinity, yet IRLS stops there and reports convergence with
# fitted rates ~0 (`laryngoscope`: an 11-column fit with intercept 70). Checking the fitted
# means rather than |coef| does not depend on the covariates' units.
robust_poisson_fit_on_zero_rate_boundary = function(private, b, X_fit, rel_tol = 1e-8) {
	b = suppressWarnings(as.numeric(b))
	if (length(b) != ncol(X_fit)) return(TRUE)
	b[is.na(b)] = 0
	mu = exp(as.numeric(X_fit %*% b))
	y_bar = mean(as.numeric(private$y), na.rm = TRUE)
	if (!is.finite(y_bar) || y_bar <= 0 || !all(is.finite(mu))) return(TRUE)
	min(mu) < rel_tol * y_bar
}

# DECISION-v1.0.7-TODO-235: the hardened column-drop refit of the point fit. Runs
# fit_with_hardened_qr_column_dropping() (the weighted refit's routine; required columns
# intercept and treatment) on the unweighted fit; a candidate is accepted when its treatment
# coefficient is finite and no fitted mean sits on the zero-rate boundary. On success records the kept columns and
# the dropped covariates (beyond the QR-rank set), resets the index-keyed reduced-design
# caches (they were built for the full width), and returns the fit; NULL when even the
# treatment-only fit fails (the NA keeps its recorded reason).
robust_poisson_hardened_point_refit = function(self, private, X_full, estimate_only) {
	rank_cols = colnames(X_full)[private$reduce_design_matrix_preserving_treatment_fixed_covariates(X_full)$keep]
	# The routine's own covariate-dropped warning is once per object; this class warns on
	# every call instead (robust_poisson_warn_point_fit_drop()).
	prev_warned = private$cached_values$covariate_dropped_warned
	private$cached_values$covariate_dropped_warned = TRUE
	on.exit(private$cached_values$covariate_dropped_warned <- prev_warned, add = TRUE)
	attempt = private$fit_with_hardened_qr_column_dropping(
		X_full = X_full,
		required_cols = c(1L, 2L),
		fit_fun = function(X_fit) private$fit_count_model_with_var(X_fit, estimate_only = estimate_only, reduce = FALSE),
		# A converged fit still on the zero-rate boundary (some fitted mean ~0) is no
		# estimate either: keep dropping (DECISION-v1.0.7-TODO-235b).
		fit_ok = function(mod, X_fit, keep) !is.null(mod) && length(mod$b) >= 2L && is.finite(mod$b[2L]) &&
			!robust_poisson_fit_on_zero_rate_boundary(private, mod$b, X_fit)
	)
	fit = attempt$fit
	if (is.null(fit) || !(length(fit$b) >= 2L && is.finite(fit$b[2L])) ||
	    robust_poisson_fit_on_zero_rate_boundary(private, fit$b, attempt$X)) return(NULL)
	kept = colnames(attempt$X)
	private$point_fit_cols = kept
	private$point_fit_dropped = setdiff(rank_cols, kept)
	private$fixed_covariate_keep_cache = NULL
	private$reduced_design_keep_cache = NULL
	private$cached_reduced_X = NULL
	private$cached_X_full_for_reduced = NULL
	private$cached_keep_for_reduced = NULL
	private$cached_j_treat_for_reduced = NULL
	private$cached_values$estimate_na_reason = NULL
	fit
}

# DECISION-v1.0.7-TODO-235: every public call on a point fit that dropped covariates says
# so (once per call, silent inside resampling).
robust_poisson_warn_point_fit_drop = function(self, private) {
	dropped = private$point_fit_dropped
	if (!length(dropped)) return(invisible(FALSE))
	treatment_only = all(private$point_fit_cols %in% c("(Intercept)", "treatment"))
	edi_warn_covariate_dropped_once(self, private, dropped,
		reason = if (treatment_only) "treatment_only_fallback" else "full_fit_unusable", every_call = TRUE)
}
