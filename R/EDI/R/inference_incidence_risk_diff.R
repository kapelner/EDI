#' Risk Difference Inference for Incidence Responses
#'
#' Fits a linear probability model \eqn{E[Y \mid w, x] = \beta_0 + \beta_T w +
#' \beta_X^\top x} via ordinary least squares for binary (incidence) responses
#' \eqn{Y \in \{0,1\}}, using the treatment indicator \eqn{w} and, optionally,
#' all recorded covariates \eqn{x} as predictors. \eqn{\hat\beta_T} is reported
#' directly as the risk-difference estimate: because \eqn{Y} is 0/1, the OLS fit
#' coincides with a saturated/linear model for the conditional risk
#' \eqn{P(Y=1\mid w,x)}, so the coefficient on \eqn{w} is already on the
#' risk-difference (probability) scale with no back-transformation needed. This
#' is a misspecified working model for a binary response (heteroskedastic,
#' errors not Gaussian: \eqn{\mathrm{Var}(Y \mid w,x) = P(w,x)(1-P(w,x))} varies
#' by treatment arm and covariates, so a single pooled residual variance is
#' the wrong variance model), so \code{likelihood_tier = "none"}: standard
#' errors and the Wald CI use the \strong{Huber-White (HC0) sandwich}
#' variance of \eqn{\hat\beta_T} -- \eqn{(X'X)^{-1} X'\,\mathrm{diag}(e_i^2)\,X\,
#' (X'X)^{-1}}, from the OLS residuals \eqn{e_i} -- not the classical
#' homoskedastic OLS variance and not a binomial likelihood, and no
#' likelihood-ratio or parametric-bootstrap methods are exposed.
#'
#' \strong{Small samples.} With unequal allocation (\code{prob_T = 0.2}, about
#' 10 treated subjects at n = 50), the HC0 Wald test rejected a true null 11\%
#' of the time at a nominal 5\% level with covariate adjustment (intervals
#' covered 89\%) and 10.2\% treatment-only. The excess is expected to shrink as
#' n grows. With so few subjects in one arm, use a larger or more balanced
#' sample, or a randomization or bootstrap test. Source: the first calibration
#' campaign (2026-11-09-8c32d060; provisional, 1000 screening replicates per
#' cell, Monte Carlo standard error about 0.007; measured at n = 50 only),
#' \url{https://github.com/kapelner/EDI/tree/calibration-results}.
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'incidence')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rbinom(10, 1, 0.5))
#' inf = InferenceIncidRiskDiff$new(seq_des)
#' inf$compute_estimate()
#' }
#' @inheritSection InferenceContinOLS Blocking designs
#' @eval rd_small_sample_section("InferenceIncidRiskDiff")
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged); p-values at \code{delta = 0} only, so
#' \code{delta != 0} and transformed responses are refused.
#' Here \eqn{r_i} are the least-squares residuals of \eqn{Y} on the intercept
#' and covariates (the linear probability model's treatment score; the HC0
#' variance only rescales \eqn{T}).
#' @export
InferenceIncidRiskDiff = define_inference_class(
	classname = "InferenceIncidRiskDiff",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald"
	),
	public = list(
		#' @description Initialize a risk-difference inference object.
		#' @param des_obj A completed \code{Design} object with an incidence response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose  		Whether to print progress messages.
		#' @param smart_cold_start_default   Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		#' @description Fits the OLS linear-probability model and returns the
		#'   risk-difference point estimate \eqn{\hat\beta_T}, the coefficient on
		#'   treatment. On a hardened design (\code{private$harden}), or when
		#'   \code{estimate_only = FALSE}, delegates to \code{fast_ols_with_var_cpp()}
		#'   via the shared model cache so the variance is available for later
		#'   confidence-interval/p-value calls without refitting.
		#' @param estimate_only If \code{TRUE}, skip the variance/degrees-of-freedom
		#'   computation and return only \eqn{\hat\beta_T} (cheaper for
		#'   simulation/randomization callers that never request inference).
		#' @return The treatment-effect point estimate, a numeric scalar on this class's estimand
		#'   scale (see the class description), or \code{NA_real_} when it cannot be estimated. The value is
		#'   cached on the object for the other inference methods.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			if (estimate_only) {
				if (!is.null(private$cached_values$beta_hat_T)) return(private$cached_values$beta_hat_T)
				if (isFALSE(private$harden)) {
					X = private$build_design_matrix()
					fit = stats::lm.fit(x = X, y = as.numeric(private$y))
					b = stats::coef(fit)
					j = 2L
					private$cached_values$beta_hat_T = if (length(b) >= j && is.finite(b[j])) {
						private$best_X_colnames = setdiff(colnames(X), c("(Intercept)", "treatment"))
						as.numeric(b[j])
					} else NA_real_
					return(private$cached_values$beta_hat_T)
				}
			}
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		#' @description Refits the linear-probability model by weighted least squares
		#'   under subject/block resampling weights (nonparametric-bootstrap replicate
		#'   weights or Bayesian-bootstrap Dirichlet weights, both expanded to row
		#'   weights via \code{expand_subject_or_block_weights_to_row_weights()}) and
		#'   returns the re-estimated treatment coefficient. Full-rank draws use the
		#'   native OLS kernel, with \code{stats::lm.wfit()} as the compatibility
		#'   fallback. Rows with non-finite or non-positive
		#'   weight are excluded; if too few positive-weight rows remain to identify
		#'   the design, the replicate estimate is \code{NA_real_}.
		#' @param subject_or_block_weights Numeric weights, one per subject or per
		#'   resampling block (matched pair/cluster), as produced by the bootstrap or
		#'   Bayesian-bootstrap resampling machinery.
		#' @param estimate_only Accepted for interface compatibility; standard errors
		#'   are never computed for a single bootstrap replicate regardless of this
		#'   flag (only the point estimate is used to build the bootstrap distribution).
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			X_full = private$build_design_matrix()
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = 1:2,
				fit_fun = function(X_fit, keep){
					w_fit = row_weights
					ok = is.finite(w_fit) & w_fit > 0 & is.finite(private$y)
					if (sum(ok) <= ncol(X_fit)) return(NULL)
					X_sub = X_fit[ok, , drop = FALSE]
					y_sub = as.numeric(private$y[ok])
					w_sub = as.numeric(w_fit[ok])
					sqrt_w = sqrt(w_sub)
					X_weighted = X_sub * sqrt_w
					y_weighted = y_sub * sqrt_w
					beta_native = tryCatch({
						if (ncol(X_weighted) > 0L && qr(X_weighted)$rank == ncol(X_weighted)) {
							fit_native = fast_ols_cpp(X_weighted, y_weighted)
							beta = as.numeric(fit_native$b)
							if (length(beta) == ncol(X_sub) && all(is.finite(beta))) beta else NULL
						} else {
							NULL
						}
					}, error = function(e) NULL)
					if (!is.null(beta_native)) {
						list(coefficients = beta_native)
					} else {
						stats::lm.wfit(x = X_sub, y = y_sub, w = w_sub)
					}
				},
				fit_ok = function(mod, X_fit, keep){
					j_treat = match(2L, keep)
					!is.null(mod) &&
						!is.na(j_treat) &&
						length(mod$coefficients) >= j_treat &&
						is.finite(mod$coefficients[j_treat])
				}
			)
			j_treat = match(2L, attempt$keep)
			if (is.null(attempt$fit) || is.na(j_treat) ||
					length(attempt$fit$coefficients) < j_treat ||
					!is.finite(attempt$fit$coefficients[j_treat])) {
				private$cache_nonestimable_estimate("risk_diff_weighted_fit_unavailable")
				return(NA_real_)
			}
			private$best_X_colnames = setdiff(colnames(attempt$X), c("(Intercept)", "treatment"))
			private$cached_values$beta_hat_T = as.numeric(attempt$fit$coefficients[j_treat])
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-4): the score randomization hook read by
		# the shared compute_score_rand_pval(). The linear probability model's treatment score at the null fit: r_i = the
		# least-squares residuals of y on [1 | X] (C++ ols_null_unit_scores_cpp(); the HC0 variance only rescales T).
		rand_score_residuals = function() count_rand_score_cached(private, "incid_lpm", function() incidence_rand_score_lpm(private)),
		supports_likelihood_tests = function(){ FALSE },
		supports_lik_ratio_param_bootstrap = function(){ FALSE },
		# Absorbed (minus likelihood-only branches) from
		# StandardModelCacheSource when this class migrated off the old
		# InferenceAsympLikStdModCacheNoParamBootstrap ladder: this class is
		# likelihood_tier "none" (its OLS linear-probability objective is a
		# misspecified Gaussian working model for binary y, hence
		# supports_likelihood_tests = FALSE above), so it cannot compose the
		# StandardModelCache component (whose standard_model_cache capability
		# requires likelihood_tests, tier >= quasi). The likelihood-free subset
		# it actually uses -- the shared() model-cache state machine (now the
		# shared standard_model_cache_shared() helper, v1.0.7-TODO-54), the
		# cached-SE/df getters, and the design-backed bootstrap-worker
		# delegation -- is small enough to own here directly. get_standard_
		# error() drops the source's information-matrix-preference branch: that
		# branch is gated on supports_information_preference(), which delegates
		# to supports_likelihood_tests() and therefore never fired for this
		# class on the old ladder either.
		shared = function(estimate_only = FALSE){
			standard_model_cache_shared(private, estimate_only)
		},
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			private$cached_values$s_beta_hat_T
		},
		get_degrees_of_freedom = function(){
			private$shared(estimate_only = FALSE)
			private$cached_values$df
		},
		# v1.1.0-TODO-294 TODO-2 / TODO-3: the linear-probability fit behind edi_wald(se = <"classical", HC,
		# CR>), rebuilt from the columns the hardened fit kept (best_X_colnames; the fitted X itself is not cached
		# until v1.1.0-TODO-294 TODO-16), with y and the treatment column, for the C++ sandwich engine
		# (edi_unified_wald_sandwich_fit(), which checks the refit reproduces this fit's estimate).
		wald_linear_parts = function(){
			private$shared(estimate_only = FALSE)
			cols = private$best_X_colnames
			if (is.null(cols)) return(NULL)
			X_full = private$build_design_matrix()
			keep = colnames(X_full) %in% c("(Intercept)", "treatment", cols)
			if (!all(c("(Intercept)", "treatment") %in% colnames(X_full)[keep])) return(NULL)
			X = X_full[, keep, drop = FALSE]
			list(X = X, y = as.numeric(private$y), j = match("treatment", colnames(X)))
		},
		create_bootstrap_worker_state = function(){
			private$create_design_backed_bootstrap_worker_state()
		},
		load_bootstrap_sample_into_worker = function(worker_state, indices){
			private$load_bootstrap_sample_into_design_backed_worker(worker_state, indices)
		},
		compute_bootstrap_worker_estimate = function(worker_state){
			private$compute_bootstrap_worker_estimate_via_compute_treatment_estimate(worker_state)
		},
		best_X_colnames = NULL,
		build_design_matrix = function(){
			intercept_treatment_covariate_design_matrix(private$get_X(), private$w)
		},
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			if (is.null(private$best_X_colnames)){
				private$shared(estimate_only = TRUE)
			}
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
			res = tryCatch(fast_ols_cpp(X = X, y = as.numeric(private$y)), error = function(e) NULL)
			if (is.null(res) || !is.finite(res$b[2])){
				return(NA_real_)
			}
			as.numeric(res$b[2])
		},
		supports_reusable_bootstrap_worker = function(){
			TRUE
		},
		get_supported_testing_types_impl = function(){
			"wald"
		},
		generate_mod = function(estimate_only = FALSE){
			finite_estimate_fallback = NULL
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = private$build_design_matrix(),
				fit_fun = function(X_fit, keep){
					j_treat = which(keep == 2L)
					if (estimate_only) {
						res = stats::lm.fit(x = X_fit, y = as.numeric(private$y))
						b = as.numeric(stats::coef(res))
						list(b = b, beta_hat_T = as.numeric(b[j_treat]), ssq_b_j = NA_real_, j_treat = j_treat)
					} else {
						res = fast_ols_with_var_cpp(X = X_fit, y = private$y, j = j_treat)
						res$j_treat = j_treat
						res$beta_hat_T = as.numeric(res$b[j_treat])
						# Huber-White (HC0) sandwich variance, not
						# `fast_ols_with_var_cpp()`'s classical homoskedastic
						# `ssq_b_j`/`ssq_b_2` (per user request, 2026-08-24):
						# `Var(y \mid w, x) = p(w,x)(1-p(w,x))` is inherently
						# heteroskedastic for a binary `y`, so the classical
						# constant-`sigma^2` OLS variance formula is
						# misspecified here -- this class's own docs already
						# claimed "sandwich" variance, but the code was only
						# ever computing the homoskedastic one.
						# `robust_sandwich_variance_from_xtwx_cpp()` (`src/
						# robust_sandwich_engine.cpp`) is called directly as a plain
						# function, not via composing the `RobustSandwich`
						# *component* -- that component's `allowed_likelihood_
						# tiers = "quasi"` would reject this class's own
						# `likelihood_tier = "none"` at class-definition time
						# (verified: `contracts_mixins.R`'s `"... uses
						# component %s with disallowed likelihood tier"`
						# check), but the underlying variance formula itself
						# has no such restriction -- it just needs `X`, the
						# residuals, and `X'X`, all already on hand here.
						resid = as.numeric(private$y) - as.numeric(X_fit %*% res$b)
						ssq_robust = robust_sandwich_variance_from_xtwx_cpp(
							X = X_fit, residuals = resid, XtWX = res$XtX, j = j_treat
						)
						res$ssq_b_j = ssq_robust
						res$ssq_b_2 = ssq_robust
						res
					}
				},
				fit_ok = function(mod, X_fit, keep){
					if (!fit_has_finite_treatment_coefficient(mod)) return(FALSE)
					if (estimate_only) return(TRUE)
					if (is.finite(mod$ssq_b_j) && mod$ssq_b_j > 0) return(TRUE)
					if (is.null(finite_estimate_fallback)) {
						finite_estimate_fallback <<- list(fit = mod, X = X_fit, keep = keep)
					}
					FALSE
				}
			)
			# v1.0.6-TODO-197: a perfect fit (e.g. y = w, RD = 1) has zero residuals, so the HC0
			# variance is 0 and every column-dropping retry was rejected, losing the finite point
			# estimate (compute_estimate() returned NA). When no attempt has a usable SE, keep the
			# first fit with a finite treatment coefficient and mark only its SE non-estimable.
			if (is.null(attempt$fit) && !is.null(finite_estimate_fallback)) {
				attempt = finite_estimate_fallback
				attempt$fit$ssq_b_j = NA_real_
				attempt$fit$ssq_b_2 = NA_real_
			}
			if (!is.null(attempt$fit)){
				private$best_X_colnames = setdiff(colnames(attempt$X), c("(Intercept)", "treatment"))
			}
			attempt$fit
		},
		# Uses the randomization-CI layer's two-sided p-value contract
		#   (\code{InferenceRandCI}'s version, not
		#   \code{InferenceRand}'s): for incidence responses it does not refuse
		#   outright; the default p-value comes from the randomization draws, and
		#   the Zhang exact randomization test is used only when
		#   \code{type = "Zhang"} is passed explicitly (where applicable). This
		#   matches this class's pre-migration old-ladder behavior of not refusing,
		#   and deliberately differs from the
		#   \code{InferenceAllSimpleAverageDiff}-family precedent of pinning
		#   \code{InferenceRand}'s version, which refused incidence responses on designs that
		#   are not Bernoulli, matched or rerandomization until DECISION-v1.0.6-TODO-303 (2026-12-03).
		compute_rand_two_sided_pval_private = InferenceRandCI$private_methods$compute_rand_two_sided_pval_private,
		# @description Wald confidence interval for the risk difference,
		#   \eqn{\hat\beta_T \pm z_{1-\alpha/2}\, \hat s(\hat\beta_T)}, using the
		#   \strong{Huber-White (HC0) sandwich} standard error from the cached
		#   model fit (see the class-level documentation) and a normal-quantile
		#   multiplier -- \code{fast_ols_with_var_cpp()} doesn't report residual
		#   degrees of freedom, so \code{private$compute_z_or_t_ci_from_s_and_df()}
		#   always falls back to its \eqn{z} branch here, never a \eqn{t}
		#   reference, regardless of \eqn{n}. Interval bounds are not clamped to
		#   \eqn{[-1, 1]}; a linear-probability model can produce out-of-range
		#   endpoints near the boundary of the covariate space.
		# @param alpha Two-sided miscoverage rate; the returned interval has nominal
		#   coverage \eqn{1-\alpha}.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Two-sided Wald test of \eqn{H_0: \beta_T = \delta} vs.
		#   \eqn{H_1: \beta_T \neq \delta}, via the Wald statistic
		#   \eqn{(\hat\beta_T - \delta) / \hat s(\hat\beta_T)} (\eqn{\hat s} the
		#   Huber-White sandwich SE) referred to a standard normal distribution
		#   -- same \eqn{z}, not \eqn{t}, reference as
		#   \code{$compute_asymp_confidence_interval()}, for the same reason
		#   (no residual degrees of freedom are ever cached for this class).
		# @param delta Null risk-difference value under \eqn{H_0} (default \code{0},
		#   no treatment effect).
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		}
	),
	overrides = list(
		public = c(
			"compute_estimate", "compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"compute_rand_two_sided_pval_private",
			"compute_treatment_estimate_during_randomization_inference",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate",
			"get_standard_error", "get_degrees_of_freedom",
			"supports_likelihood_tests", "supports_lik_ratio_param_bootstrap",
			"get_supported_testing_types_impl"
		)
	),
	metadata = list(likelihood_tier = "none")
)
