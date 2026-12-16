# Refs: DECISION-v1.1.0-TODO-300f
#' Zero/One-Inflated Beta Inference for Proportion Responses
#'
#' Internal class for non-KK zero/one-inflated beta regression models. The
#' response is modeled as a three-component mixture with point masses at 0 and 1
#' plus a beta-distributed interior component on \eqn{(0, 1)}. The reported
#' treatment effect is the treatment coefficient from the beta mean submodel, on
#' the logit scale, \strong{conditional on the response falling strictly inside
#' \eqn{(0, 1)}}: it is not, and should not be read as, the effect on the
#' unconditional mean \eqn{E[Y]}, which also depends on how treatment shifts the
#' zero/one inflation probabilities. A design where treatment moves mass between
#' the point masses and the interior, with no shift in the interior beta mean,
#' will report a null treatment coefficient here even though \eqn{E[Y]} changed.
#'
#' @details
#' The beta mean submodel uses treatment plus the covariates given by
#' \code{model_formula}. The zero/one inflation submodels use
#' \code{model_formula_zero_one}; if that is \code{NULL} (default), they use
#' \code{model_formula} when it is supplied and otherwise \code{~ .}, so that
#' treatment plus all available covariates enter those auxiliary pieces.
#' See the class-level description above for what the reported coefficient does
#' and does not represent.
#'
#' \strong{Marginal estimand.} This class composes
#' \code{\link[EDI:InferenceMarginalEstimand]{MarginalEstimand}}
#' (the verbs' \code{estimand} argument, \code{attr(result, "estimand")} and \code{get_supported_estimands()});
#' in addition to the default \code{"conditional"} estimand described above, it
#' supports \code{"marginal_mean_diff"}: the model-implied unconditional mean
#' recombines all three mixture components,
#' \eqn{E[Y \mid x, w] = \pi_1(x, w) \cdot 1 + (1 - \pi_0(x, w) - \pi_1(x, w))
#' \cdot \mathrm{logit}^{-1}(x^\top \beta + \beta_T w)} (the zero mass
#' contributes nothing), where \eqn{\pi_0}/\eqn{\pi_1} are the normalized
#' zero/one-inflation mixture probabilities. The reported treatment effect
#' under \code{"marginal_mean_diff"} is the g-computation average
#' \eqn{\hat\tau = n^{-1} \sum_i [\hat E(Y \mid x_i, w=1) - \hat E(Y \mid x_i,
#' w=0)]}, on the response's natural \eqn{[0,1]} scale (not the log-odds
#' scale of the conditional estimand). Standard errors are delta-method,
#' against the joint covariance of \eqn{[\beta, \log\phi, \gamma_0, \gamma_1]}
#' already returned by \code{fast_zero_one_inflated_beta_cpp}, using a
#' numerical (central-difference) gradient of \eqn{\hat\tau}. This is a pure post-fit transform of the same
#' cached maximum-likelihood fit (no refit), so only Wald-via-delta-method
#' inference is available under a marginal estimand (no likelihood-ratio/
#' score/gradient test via \code{edi_asymp()}).
#'
#' @references Ospina, R., and Ferrari, S. L. P. (2010). "Inflated beta
#'   distributions." \emph{Statistical Papers}, 51(1), 111-126,
#'   \doi{10.1007/s00362-008-0125-4}, for the zero/one-inflated beta
#'   mixture density; Ferrari, S., and Cribari-Neto, F. (2004). "Beta
#'   regression for modelling rates and proportions." \emph{Journal of
#'   Applied Statistics}, 31(7), 799-815,
#'   \doi{10.1080/0266476042000214501}, for the interior beta-regression
#'   submodel.
#'
#' @seealso \code{\link[EDI:InferencePropBetaRegr]{InferencePropBetaRegr}}
#'   for the plain (non-inflated) beta regression model.
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'proportion')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(runif(10))
#' inf = InferencePropZeroOneInflatedBetaRegr$new(seq_des)
#' inf$compute_estimate()
#' }
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score at the null fit (the model with every term
#' containing \eqn{W} removed, from all three parts). The null fit does not
#' depend on the assignment, so it serves every redraw and each redraw is a dot
#' product; the test is exact under the sharp null of no effect. Opt-in (the
#' default statistic is unchanged). At \code{delta != 0} it tests the logit-shift sharp null
#' \eqn{\mathrm{logit}\, Y_i(1) = \mathrm{logit}\, Y_i(0) + \delta}, the one the
#' default randomization CI inverts: the null fit is refit on the imputed control outcomes
#' \eqn{\mathrm{expit}(\mathrm{logit}\, Y_i - \delta W_i)}, which do not depend on the assignment either; refused
#' when any response is exactly 0 or 1 (no logit). Transformed responses are refused.
#' Under the default conditional estimand \eqn{r_i} is the beta part's score of
#' \eqn{\beta_T}: \eqn{\phi (y^*_i - \mu^*_i) \mu_i (1 - \mu_i)} for an interior
#' response (as in
#' \code{\link[EDI:InferencePropBetaRegr]{InferencePropBetaRegr}}) and 0 for a
#' response of exactly 0 or 1 (the likelihood factorizes, so the zero/one part
#' does not enter). Under \code{estimand = "marginal_mean_diff"} it is
#' \eqn{r_i = (a_b / I_b) s^b_i + (s^0_i, s^1_i) I_{01}^{-1} (a_0, a_1)^\top},
#' where \eqn{s^b_i}, \eqn{s^0_i = 1\{Y_i = 0\} - \pi_{0i}} and
#' \eqn{s^1_i = 1\{Y_i = 1\} - \pi_{1i}} are the beta and zero/one parts'
#' scores, \eqn{(a_b, a_0, a_1)} is the mean difference's gradient in the three
#' treatment coefficients at the null fit, and \eqn{I_b}, \eqn{I_{01}} are the
#' parts' treatment information computed without the assignment (an empty
#' category, no exact 0s or no exact 1s, is left out).
#'
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))} inverts this test on
#' one set of \code{r} reference allocations shared by every \eqn{\delta} (all \code{r} draws at every
#' \eqn{\delta}; a \eqn{\delta} costs one null fit and a dot product per draw). The scores are not linear in
#' \eqn{\delta}, so each bound is searched: outward from the estimate by doubling steps, then bisection to
#' \code{pval_epsilon} times a standard-error guess, reporting the rejected end of the final bracket. The
#' interval is for the logit shift \eqn{\delta} (the scale the default randomization CI reports; it is not mapped
#' to the model coefficient); exact 0 or 1 responses refuse it, so the null fit there is the beta part's.
#' @inheritSection InferenceContinOLS Blocking designs
#' @eval rd_small_sample_section("InferencePropZeroOneInflatedBetaRegr")
#' @export
InferencePropZeroOneInflatedBetaRegr = define_inference_class(
	classname = "InferencePropZeroOneInflatedBetaRegr",
	inherit = Inference,
	# 2026-08-20 (fix_inference_hierarchy.md "Base Deletion" / per-class
	# migration ladders): like InferencePropBetaRegr, no pre-registered
	# per-class component existed for this class -- declared inline.
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"StandardModelCache",
		"MarginalEstimand"
	),
	metadata = list(likelihood_tier = "full"),
	overrides = list(
		public = prop_beta_family_overrides$public,
		private = c(prop_beta_family_overrides$private, "get_bootstrap_worker_spec")
	),
	public = list(
		#' @description Initialize inference for the three-component zero/one-inflated
		#'   beta mixture model; see
		#'   \code{\link[EDI:InferencePropZeroOneInflatedBetaRegr]{InferencePropZeroOneInflatedBetaRegr}}
		#'   for the model form and the important caveat that the reported treatment
		#'   coefficient is conditional on the interior \eqn{(0,1)} component, not an
		#'   unconditional-mean effect. Does not fit the model; the fit is deferred to
		#'   the first call to \code{compute_estimate()} or a method that requires it.
		#' @param des_obj A completed \code{Design} object with a proportion response.
		#' @param model_formula Optional formula for covariate adjustment. If \code{NULL}
		#'   (default), the formula from the design object is used and its pre-computed
		#'   design matrix is reused. If a formula is provided, a new design matrix is
		#'   constructed from the design's imputed covariates.
		#' @param model_formula_zero_one Formula for the zero/one inflation submodels.
		#'   If \code{NULL} (default), uses \code{model_formula} when it is supplied and
		#'   otherwise \code{~ .}, meaning treatment plus all available covariates.
		#' @param verbose Whether to print progress messages.
		#' @param smart_cold_start_default Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, model_formula_zero_one = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
				assertFormulaContext(model_formula_zero_one, as.data.frame(des_obj$get_X_imp()),
					context = "model_formula_zero_one")
			}
			if (is.null(model_formula_zero_one)) {
				model_formula_zero_one = if (is.null(model_formula)) ~ . else model_formula
			}
			private$model_formula_zero_one = model_formula_zero_one
		},
		#' @description Fits the zero/one-inflated beta mixture model by maximum
		#'   likelihood (jointly the beta mean submodel, the zero/one inflation
		#'   submodels, and the beta precision). Under the default
		#'   \code{estimand = "conditional"}, returns \eqn{\hat\beta_T}, the
		#'   treatment log-odds-ratio from the beta mean submodel \strong{conditional
		#'   on the interior \eqn{(0,1)} component} — see
		#'   \code{\link[EDI:InferencePropZeroOneInflatedBetaRegr]{InferencePropZeroOneInflatedBetaRegr}}'s
		#'   estimand caveat. Under \code{estimand = "marginal_mean_diff"} (given by
		#'   the call's \code{estimand} argument), returns the g-computation marginal mean
		#'   difference instead — see the class-level \code{@details} for the
		#'   formula. The underlying model fit is identical either way (a pure
		#'   post-fit transform of the same cached fit, no refit).
		#' @param estimate_only If TRUE, skip standard-error computation and cache
		#'   only the point estimate; used by randomization and bootstrap resampling
		#'   paths.
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			if (identical(edi_effective_estimand(private), "marginal_mean_diff")) {
				return(private$compute_marginal_mean_diff_estimate(estimate_only = estimate_only))
			}
			# 2026-08-23 (marginal_estimand_report.md TODO-4): re-derive the
			# conditional beta_hat_T/s_beta_hat_T/df from the estimand-invariant
			# private$cached_mod every call, rather than trusting
			# private$cached_values$beta_hat_T/s_beta_hat_T to already hold the
			# conditional values. private$shared()'s own short-circuit guard
			# checks those same cached_values fields; if a prior call under
			# estimand = "marginal_mean_diff" left them holding the marginal
			# point/SE, shared() would skip re-fitting (correctly -- cached_mod
			# doesn't need refitting when only the estimand changed) but would
			# also skip restoring the conditional values, leaving this method
			# returning stale marginal numbers after switching back to
			# "conditional". Re-deriving here is free (no refit, cached_mod
			# already holds everything needed) and makes compute_estimate()
			# correct regardless of call order across estimand switches.
			mod = private$cached_mod
			if (!is.null(mod)) {
				private$cached_values$beta_hat_T = as.numeric(mod$beta_hat_T %||% mod$b[2L])[1L]
				if (!estimate_only) {
					ssq = mod$ssq_b_2 %||% mod$ssq_b_j
					ssq = if (length(ssq) >= 1L) as.numeric(ssq)[1L] else NA_real_
					private$cached_values$df = mod$df %||% NA_real_
					se = if (is.finite(ssq) && ssq > 0) sqrt(ssq) else NA_real_
					# v1.0.7-TODO-152: get_standard_error() (used by the Wald CI/p-value
					# fallback) also tries the observed-information SE; try that same
					# rung here, so is_nonestimable() never says TRUE while the CI is
					# finite (seed 3 of the repro).
					if (!is.finite(se)) {
						se = tryCatch(as.numeric(private$compute_standard_error_from_information_matrix())[1L],
							error = function(e) NA_real_)
					}
					if (is.finite(se) && se > 0) {
						private$cached_values$s_beta_hat_T = se
						private$clear_nonestimable_state()
					} else {
						private$cache_nonestimable_se("model_standard_error_unavailable")
						# v1.0.7-TODO-152: say so instead of a silent NA. DECISION-v1.0.7-TODO-234 (a): on every
						# public call, once per call (no per-fit flag); silent inside resampling.
						if (is.null(private$active_resampling_operation) &&
								edi_na_warning_first_in_call(self, "zoib_model_standard_error_unavailable")) {
							warning("InferencePropZeroOneInflatedBetaRegr: the treatment standard error is unavailable ",
								"(the observed information of the zero/one-inflated beta fit is singular or non-finite); ",
								"the Wald confidence interval and p-value are NA. is_nonestimable() is TRUE with reason ",
								"'model_standard_error_unavailable'.", call. = FALSE)
						}
					}
				}
			}
			private$cached_values$beta_hat_T
		},
		#' @description Weighted refit for the bootstrap contract. The
		#'   subject/block-level weights (Bayesian-bootstrap or
		#'   nonparametric-bootstrap draw weights) are expanded to row level via
		#'   \code{private$expand_subject_or_block_weights_to_row_weights()}. The
		#'   zero/one-inflated beta likelihood factorizes into a three-category
		#'   multinomial part (zero / one / interior) and a beta part on the interior
		#'   rows, so the parts are refit separately:
		#'   \itemize{
		#'     \item one weighted multinomial logit of the category (zero, one,
		#'       interior) on the zero/one design matrix, with the interior as the
		#'       reference category: the same softmax parameterization the joint fit
		#'       uses;
		#'     \item a weighted beta regression on the interior rows \eqn{0 < y < 1}
		#'       only (EDI's native kernel,
		#'       \code{\link{fast_beta_regression_weighted_cpp}}; each row's
		#'       log-likelihood is multiplied by its weight). When that fit fails or
		#'       its treatment coefficient is not finite, the draw is nonestimable
		#'       (\code{NA}, reason \code{"zoib_weighted_beta_fit_failed"}); no other
		#'       fitter is substituted.
		#'   }
		#'   Under the default conditional estimand it returns the treatment
		#'   coefficient of that interior-row fit, a log-odds-ratio
		#'   \eqn{\hat\beta_T^{(w)}}. Under \code{estimand = "marginal_mean_diff"} it
		#'   returns the g-computation marginal mean difference built from the
		#'   reweighted fits (when the multinomial fit succeeds). With unit weights
		#'   this reproduces (to optimizer tolerance) the joint MLE that
		#'   \code{compute_estimate()} returns.
		#'   No standard error is computed; returns \code{NA_real_} when there are
		#'   no interior rows or every fit fails.
		#' @param subject_or_block_weights Bootstrap weights at the subject or block level.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @return The reweighted treatment effect, a numeric scalar: the interior-row beta-regression
		#'   log-odds-ratio under the default conditional estimand, or the g-computation marginal mean difference
		#'   under \code{estimand = "marginal_mean_diff"}. \code{NA_real_} when there are no interior rows
		#'   (\eqn{0 < y < 1}) or every fit fails. No standard error is computed.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = as.numeric(private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights))
			X = private$build_component_matrix(private$model_formula, private$best_X_colnames)
			X_zero_one = private$build_component_matrix(private$model_formula_zero_one, private$best_X_zero_one_colnames)
			y = as.numeric(private$y)
			is_zero = as.numeric(y == 0)
			is_one = as.numeric(y == 1)
			is_mid = y > 0 & y < 1
			# v1.0.7-TODO-98: the zero/one part is one weighted multinomial logit with
			# the interior as reference (the softmax the joint likelihood and
			# zoib_marginal_mean_diff_from_coefs() use), not two independent binary
			# logits of 1(y = 0) and 1(y = 1) against everything else.
			inflation_fit = tryCatch(
				private$zoib_weighted_inflation_softmax_fit(X_zero_one, is_zero, is_one, row_weights),
				error = function(e) NULL
			)
			zero_fit = if (!is.null(inflation_fit)) list(b = inflation_fit$b_zero) else NULL
			one_fit = if (!is.null(inflation_fit)) list(b = inflation_fit$b_one) else NULL
			if (!any(is_mid)) {
				private$cached_values$beta_hat_T = NA_real_
				private$cached_values$s_beta_hat_T = NA_real_
				private$cached_values$df = NA_real_
				return(NA_real_)
			}
			X_mid = X[is_mid, , drop = FALSE]
			y_mid = sanitize_beta_response(y[is_mid])
			w_mid = row_weights[is_mid]
			# v1.1.0-TODO-321: the interior-row beta part is EDI's native weighted beta regression (each row's
			# log-likelihood times its weight); a failed fit is nonestimable, never refit by betareg or by
			# weighted least squares on logit(y).
			beta_fit = if (sum(w_mid) > 0) tryCatch(
				fast_beta_regression_weighted_cpp(
					X = X_mid,
					y = y_mid,
					weights = w_mid,
					smart_cold_start = isTRUE(private$smart_cold_start_default %||% TRUE),
					estimate_only = TRUE,
					optimization_alg = "newton_raphson"
				),
				error = function(e) NULL
			) else NULL
			# DECISION-v1.1.0-TODO-321g: the kernel finishes every fit with Newton steps on the analytic Hessian
			# and reports converged only at a gradient below 1e-6 standard errors, so the caller-side Newton
			# restarts that used to sit here are gone.
			coef_vec = if (is.null(beta_fit)) NULL else stats::setNames(as.numeric(beta_fit$coefficients), colnames(X_mid))
			beta_hat = if (length(coef_vec) >= 2L) coef_vec[[2L]] else NA_real_
			if (is.null(beta_fit) || !isTRUE(beta_fit$converged) || !all(is.finite(coef_vec)) || !is.finite(beta_hat)) {
				private$cache_nonestimable_estimate("zoib_weighted_beta_fit_failed")
				return(NA_real_)
			}
			private$clear_nonestimable_state()
			private$cached_values$beta_hat_T = as.numeric(beta_hat)
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$df = NA_real_
			private$cached_values$full_coefficients = coef_vec
			private$cached_values$summary_table = NULL
			private$cached_values$zero_coefficients = if (!is.null(zero_fit)) zero_fit$b else NULL
			private$cached_values$one_coefficients = if (!is.null(one_fit)) one_fit$b else NULL
			# 2026-08-23 (marginal_estimand_report.md TODO-4): under a marginal
			# estimand, overwrite the point estimate with the g-computation mean
			# difference computed from these same reweighted submodel fits
			# (b_beta from beta_fit above, b_zero/b_one from zero_fit/
			# one_fit) -- point estimate only, no SE (bootstrap/randomization
			# never read s_beta_hat_T from a weighted-fit call; the outer
			# resampling loop supplies its own variability).
			if (identical(edi_effective_estimand(private), "marginal_mean_diff") &&
			    !is.null(zero_fit) && !is.null(one_fit)) {
				marginal_point = tryCatch(
					private$zoib_marginal_mean_diff_from_coefs(
						as.numeric(coef_vec), as.numeric(zero_fit$b), as.numeric(one_fit$b), X, X_zero_one
					),
					error = function(e) NA_real_
				)
				private$cached_values$beta_hat_T = marginal_point
			}
			private$cached_values$beta_hat_T
		}
		# 2026-08-20 (fix_inference_hierarchy.md "Base Deletion" / per-class
		# migration ladders): dropped the pure-passthrough
		# approximate_bootstrap_distribution_beta_hat_T override (was just
		# `super$approximate_bootstrap_distribution_beta_hat_T_private(...)`, no added
		# logic) -- composed classes have no `super$` chain, and since it
		# added no behavior, the composed NonparametricBootstrap component's
		# own version is used directly with no change in behavior.
	),
	private = list(
		# v1.1.0-TODO-294 plan TODO-5: edi_wald(se = "HC0" / "HC1" / CR0a / CR0b / CR1): the fit's C++ sandwich_parts
		# (plan TODO-17: per-unit scores in (beta, log phi, gamma0, gamma1), inverse observed information; an empty zero /
		# one submodel's fixed block dropped), computed in the standardized coordinates the class fits in and mapped back
		# to the raw ones with the fit's map M.
		wald_likelihood_parts = function(){
			private$shared(estimate_only = FALSE)
			mod = private$cached_mod
			sp = if (is.list(mod)) mod$sandwich_parts else NULL
			M = if (is.list(mod)) mod$sandwich_map else NULL
			j = as.integer(mod$j_treat %||% 2L)[1L]
			if (is.null(sp) || is.null(M) || j > nrow(M)) return(edi_wald_likelihood_parts(private, NULL))
			if (isFALSE(sp$available)) return(edi_wald_likelihood_parts(private, sp))
			# the parts in the raw coordinates (raw = M std; M is block diagonal and a fixed (empty) submodel drops a whole
			# block, so the free block of M maps the free parameters): scores S M^-1, bread M B M'. A linear
			# reparameterization of the C++ pieces; the sandwich itself is the engine's.
			idx = as.integer(sp$param_idx)
			Mf = M[idx, idx, drop = FALSE]
			sp$scores = as.matrix(sp$scores) %*% solve(Mf)
			sp$bread = Mf %*% as.matrix(sp$bread) %*% t(Mf)
			edi_wald_likelihood_parts(private, sp, j = j, estimate = as.numeric(mod$b)[j], coef_names = c(colnames(mod$X), ".log_phi",
				paste0(".zero_", colnames(mod$X_zero_one)), paste0(".one_", colnames(mod$X_zero_one))))
		},
		# 2026-08-20 (fix_inference_hierarchy.md "Base Deletion" / per-class
		# migration ladders): see inference_incid_log_regr_private's
		# cached_mod entry (inference_incidence_logit.R) for the eager-NULL-
		# dropping explanation. cached_vc_params was previously undeclared
		# entirely (created dynamically on first assignment).
		cached_mod = NULL,
		cached_vc_params = NULL,
		# Reusable-worker fallback only (TODO-1 option (a), 2026-10-22): when the
		# direct estimate_only fit on the full-rank candidate matrix was already
		# non-finite, generate_mod() skips refitting that identical matrix.
		zoib_skip_full_fit_ncol = NULL,
		best_X_colnames = NULL,
		best_X_zero_one_colnames = NULL,
		model_formula_zero_one = NULL,
		# 2026-08-23 (marginal_estimand_report.md TODO-4): every class composing
		# MarginalEstimand supports only "conditional" by default (the
		# component's own get_supported_estimands_impl()); overridden here to
		# add "marginal_mean_diff" -- the g-computation mean difference on the
		# response's natural (proportion) scale.
		get_supported_estimands_impl = prop_beta_family_get_supported_estimands_impl,
		# v1.1.0-TODO-305: estimand-aware SE, as InferencePropBetaRegr / InferenceCountPoisson. Under
		# "marginal_mean_diff" the information-matrix SE is the conditional treatment coefficient's, not
		# the g-computation functional's, so the delta-method SE that compute_estimate() cached is
		# returned (NA with its reason when unavailable). Without this the inherited StandardModelCache
		# version handed compute_wald_confidence_interval() / compute_wald_two_sided_pval() (and so
		# compute_ci(edi_wald())) the conditional SE under the marginal estimand, while
		# compute_asymp_confidence_interval() and compute_se() used the delta-method one.
		get_standard_error = function(){
			self$compute_estimate(estimate_only = FALSE)
			if (!identical(edi_effective_estimand(private), "conditional")) {
				return(private$cached_values$s_beta_hat_T)
			}
			private$shared(estimate_only = FALSE)
			if (isTRUE(private$supports_information_preference())) {
				se = tryCatch(private$compute_standard_error_from_information_matrix(), error = function(e) NA_real_)
				if (is.finite(se)) return(se)
			}
			private$cached_values$s_beta_hat_T
		},
		# The reference distribution of the current estimand (Inf for the delta-method marginal SE).
		get_degrees_of_freedom = function(){
			edi_estimand_degrees_of_freedom(self, private)
		},
		# The zero/one submodel has the likelihood's reference-category softmax:
		# alpha0/alpha1 are logits against the interior beta component, not two
		# independent Bernoulli logits. Center first so large linear predictors
		# remain finite. Keeping this helper shared with the null simulator makes
		# marginal inference and parametric-bootstrap draws use one model.
		zoib_softmax_probabilities = function(X_zero_one, b_zero, b_one){
			eta0 = as.numeric(X_zero_one %*% b_zero)
			eta1 = as.numeric(X_zero_one %*% b_one)
			shift = pmax(0, eta0, eta1)
			denom = exp(-shift) + exp(eta0 - shift) + exp(eta1 - shift)
			list(
				p0 = exp(eta0 - shift) / denom,
				p1 = exp(eta1 - shift) / denom,
				p_mid = exp(-shift) / denom
			)
		},
		# v1.0.7-TODO-98: weighted ML fit of the zero/one part alone. The ZOIB
		# likelihood factorizes into this three-category multinomial (zero / one /
		# interior, interior = reference) and the beta likelihood of the interior
		# rows, so this gives the same b_zero/b_one as the joint fit when the
		# weights are all one. Newton-Raphson with step halving on the concave
		# weighted log-likelihood; a category with no (weighted) rows sends its
		# intercept toward -Inf, which the iteration cap keeps finite (its
		# probability is then ~0, as it should be).
		zoib_weighted_inflation_softmax_fit = function(X_zero_one, is_zero, is_one, weights, maxit = 100L, tol = 1e-10){
			q = ncol(X_zero_one)
			w = as.numeric(weights)
			z0 = as.numeric(is_zero)
			z1 = as.numeric(is_one)
			zm = 1 - z0 - z1
			loglik = function(b){
				pr = private$zoib_softmax_probabilities(X_zero_one, b[seq_len(q)], b[q + seq_len(q)])
				sum(w * (z0 * log(pmax(pr$p0, 1e-300)) + z1 * log(pmax(pr$p1, 1e-300)) + zm * log(pmax(pr$p_mid, 1e-300))))
			}
			b = rep(0, 2L * q)
			# Intercept start from the weighted category frequencies (column 1 of
			# build_component_matrix() is the intercept).
			sw = sum(w)
			f0 = max(sum(w * z0), 0.5) / sw
			f1 = max(sum(w * z1), 0.5) / sw
			fm = max(sum(w * zm), 0.5) / sw
			b[1L] = log(f0 / fm)
			b[q + 1L] = log(f1 / fm)
			ll = loglik(b)
			for (iter in seq_len(maxit)) {
				pr = private$zoib_softmax_probabilities(X_zero_one, b[seq_len(q)], b[q + seq_len(q)])
				g = c(crossprod(X_zero_one, w * (z0 - pr$p0)), crossprod(X_zero_one, w * (z1 - pr$p1)))
				I00 = crossprod(X_zero_one, X_zero_one * (w * pr$p0 * (1 - pr$p0)))
				I11 = crossprod(X_zero_one, X_zero_one * (w * pr$p1 * (1 - pr$p1)))
				I01 = -crossprod(X_zero_one, X_zero_one * (w * pr$p0 * pr$p1))
				info = rbind(cbind(I00, I01), cbind(t(I01), I11))
				diag(info) = diag(info) + 1e-10
				step = tryCatch(solve(info, g), error = function(e) NULL)
				if (is.null(step) || any(!is.finite(step))) break
				t_step = 1
				repeat {
					b_new = b + t_step * step
					ll_new = loglik(b_new)
					if (is.finite(ll_new) && ll_new >= ll - 1e-12) break
					t_step = t_step / 2
					if (t_step < 1e-8) { b_new = b; ll_new = ll; break }
				}
				converged = abs(ll_new - ll) < tol * (abs(ll) + tol) || max(abs(b_new - b)) < 1e-8
				b = b_new
				ll = ll_new
				if (converged) break
			}
			if (any(!is.finite(b))) return(NULL)
			list(b_zero = b[seq_len(q)], b_one = b[q + seq_len(q)], loglik = ll)
		},
		# Model-implied unconditional mean E[Y | x, w] for the ZOIB mixture.
		# E[Y] = p1*1 + p_mid*mu + p0*0 (the zero mass contributes 0).
		zoib_mean_from_coefs = function(b_beta, b_zero, b_one, X, X_zero_one){
			mu = plogis(as.numeric(X %*% b_beta))
			probs = private$zoib_softmax_probabilities(X_zero_one, b_zero, b_one)
			probs$p1 + probs$p_mid * mu
		},
		# G-computation average mean difference: every subject plugged in at
		# w = 1 and w = 0 (column 2 of both design matrices, per
		# build_component_matrix()'s fixed "treatment" column convention),
		# averaged over the empirical covariate distribution.
		zoib_marginal_mean_diff_from_coefs = function(b_beta, b_zero, b_one, X, X_zero_one){
			X1 = X; X1[, 2L] = 1
			X0 = X; X0[, 2L] = 0
			XZ1 = X_zero_one; XZ1[, 2L] = 1
			XZ0 = X_zero_one; XZ0[, 2L] = 0
			mean(
				private$zoib_mean_from_coefs(b_beta, b_zero, b_one, X1, XZ1) -
				private$zoib_mean_from_coefs(b_beta, b_zero, b_one, X0, XZ0)
			)
		},
		# Same functional, but as a function of the full stacked parameter
		# vector theta = [b_beta(p), log_phi(1), b_zero(q), b_one(q)] -- the
		# exact layout fast_zero_one_inflated_beta_cpp()'s `params`/`vcov`
		# use -- for the delta-method gradient in marginal_estimand_delta_se().
		# log_phi does not enter the mean function, so its gradient entry is
		# (correctly) numerically ~0.
		zoib_marginal_mean_diff_functional = function(theta, X, X_zero_one, p, q){
			b_beta = theta[seq_len(p)]
			b_zero = theta[(p + 2L):(p + 1L + q)]
			b_one  = theta[(p + 2L + q):(p + 1L + 2L * q)]
			private$zoib_marginal_mean_diff_from_coefs(b_beta, b_zero, b_one, X, X_zero_one)
		},
		# Full-fit marginal path for compute_estimate(): reuses the single
		# cached ML fit (private$cached_mod, populated by private$shared() via
		# generate_mod()) -- a pure post-fit transform, no refit. SE via
		# marginal_estimand_delta_se() against the joint vcov generate_mod()
		# now retains. Degrees of freedom: Inf (open question 2 in
		# marginal_estimand_report.md, resolved as Inf -- same convention as
		# every other delta-method/sandwich Wald path in this package, e.g.
		# InferenceIncidGCompAbstract's RD/RR paths).
		compute_marginal_mean_diff_estimate = function(estimate_only = FALSE){
			mod = private$cached_mod
			if (is.null(mod) || is.null(mod$params) || is.null(mod$X) || is.null(mod$X_zero_one)) {
				private$cache_nonestimable_estimate("zoib_marginal_mean_diff_fit_unavailable")
				return(NA_real_)
			}
			p = ncol(mod$X)
			q = ncol(mod$X_zero_one)
			functional = function(theta) private$zoib_marginal_mean_diff_functional(theta, mod$X, mod$X_zero_one, p, q)
			point = tryCatch(functional(mod$params), error = function(e) NA_real_)
			if (!is.finite(point)) {
				private$cache_nonestimable_estimate("zoib_marginal_mean_diff_point_unavailable")
				return(NA_real_)
			}
			private$cached_values$beta_hat_T = point
			if (estimate_only) return(point)
			if (is.null(mod$vcov)) {
				private$cache_nonestimable_se("zoib_marginal_mean_diff_vcov_unavailable")
				return(point)
			}
			dm = marginal_estimand_delta_se(mod$params, mod$vcov, functional)
			private$cached_values$df = Inf
			if (is.finite(dm$se) && dm$se >= 0) {
				private$cached_values$s_beta_hat_T = dm$se
				private$clear_nonestimable_state()
			} else {
				private$cache_nonestimable_se("zoib_marginal_mean_diff_se_unavailable")
			}
			point
		},
		build_component_matrix = function(model_formula, selected_colnames = NULL, treatment_name = "treatment"){
			edi_build_component_matrix(private, model_formula, selected_colnames, treatment_name)
		},
		# v1.0.7-TODO-152: linear reparameterization that centres and scales every
		# covariate column (column 3 onward; column 1 is the intercept and column 2
		# the treatment, per build_component_matrix(), and both are left alone).
		# M_std = M %*% T, so coefficients map back as b_raw = T %*% b_std. Returns
		# the identity when column 1 is not an all-ones intercept.
		zoib_standardization_map = function(M){
			k = ncol(M)
			T_map = diag(k)
			if (k < 3L || nrow(M) < 2L || any(M[, 1L] != 1)) return(T_map)
			for (j in 3:k) {
				m_j = mean(M[, j])
				s_j = edi_sd(M[, j])
				if (!is.finite(s_j) || s_j <= 0) next
				T_map[j, j] = 1 / s_j
				T_map[1L, j] = -m_j / s_j
			}
			T_map
		},
		# v1.0.7-TODO-152: the variance-computing joint fit. The model is invariant
		# to an affine change of a covariate, but the optimizer and the inversion of
		# the observed information are not: with exact 1s and no 0s and an
		# uncentred covariate (age in years), the empty zero submodel drove its age
		# slope to ~-4 (linear predictor -75 to -300), its block of the information
		# collapsed to ~1e-33, the joint information was declared singular and vcov
		# came back all NA, so the Wald CI was NA even though the beta block was
		# fine. Here (a) every covariate is standardized for the fit and the
		# parameters, vcov and information are mapped back to the raw scale, and
		# (b) a submodel with no rows in its category (no exact 0s, or no exact 1s)
		# is dropped: its coefficients are held at intercept -30, slopes 0
		# (probability ~1e-13, the boundary MLE), so they leave the free parameter
		# set. Returns the C++ result list on the raw parameter scale; vcov rows of
		# a dropped submodel are 0 (held fixed).
		zoib_fit_standardized = function(X_fit, X_zero_one, y, warm_start_params, warm_start_fisher_info, estimate_only = FALSE){
			p = ncol(X_fit)
			q = ncol(X_zero_one)
			T_x = private$zoib_standardization_map(X_fit)
			T_z = private$zoib_standardization_map(X_zero_one)
			M = matrix(0, p + 1L + 2L * q, p + 1L + 2L * q)
			M[seq_len(p), seq_len(p)] = T_x
			M[p + 1L, p + 1L] = 1
			M[p + 1L + seq_len(q), p + 1L + seq_len(q)] = T_z
			M[p + 1L + q + seq_len(q), p + 1L + q + seq_len(q)] = T_z
			M_inv = solve(M)
			y = as.numeric(y)
			fixed_idx = integer(0)
			fixed_values = numeric(0)
			empty_value = c(-30, rep(0, q - 1L))
			if (!any(y == 0)) {
				fixed_idx = c(fixed_idx, p + 1L + seq_len(q))
				fixed_values = c(fixed_values, empty_value)
			}
			if (!any(y == 1)) {
				fixed_idx = c(fixed_idx, p + 1L + q + seq_len(q))
				fixed_values = c(fixed_values, empty_value)
			}
			ws = if (!is.null(warm_start_params)) as.numeric(M_inv %*% warm_start_params) else NULL
			if (!is.null(ws) && length(fixed_idx)) ws[fixed_idx] = fixed_values
			wf = if (!is.null(warm_start_fisher_info)) t(M) %*% as.matrix(warm_start_fisher_info) %*% M else NULL
			res = fast_zero_one_inflated_beta_cpp(
				X_fit %*% T_x, X_zero_one %*% T_z, y,
				warm_start_params = ws,
				smart_cold_start = private$smart_cold_start_default,
				warm_start_fisher_info = wf,
				fixed_idx = if (length(fixed_idx)) as.integer(fixed_idx) else NULL,
				fixed_values = if (length(fixed_idx)) as.numeric(fixed_values) else NULL,
				estimate_only = estimate_only
			)
			params = as.numeric(M %*% res$params)
			# v1.1.0-TODO-294 plan TODO-5: res$sandwich_parts stays in the standardized coordinates of this fit; the map M
			# (raw = M std) lets wald_likelihood_parts() map it back
			res$sandwich_map = M
			res$params = params
			res$b = params[seq_len(p)]
			res$log_phi = params[p + 1L]
			res$zero_one_b0 = params[p + 1L + seq_len(q)]
			res$zero_one_b1 = params[p + 1L + q + seq_len(q)]
			if (!is.null(res$vcov)) res$vcov = M %*% as.matrix(res$vcov) %*% t(M)
			for (nm in c("observed_information", "fisher_information", "information", "hessian", "expected_information")) {
				if (!is.null(res[[nm]])) res[[nm]] = t(M_inv) %*% as.matrix(res[[nm]]) %*% M_inv
			}
			# The likelihood factorizes into the beta part (b, log_phi) and the
			# zero/one multinomial part, so the information is block diagonal and
			# the beta-block variance is the inverse of that block alone. Use it when
			# the joint inversion failed (e.g. a near-flat inflation block).
			if (!is.null(res$vcov) && !is.null(res$observed_information) &&
					any(!is.finite(res$vcov[seq_len(p + 1L), seq_len(p + 1L)]))) {
				info_beta = as.matrix(res$observed_information)[seq_len(p + 1L), seq_len(p + 1L), drop = FALSE]
				v_beta = if (all(is.finite(info_beta))) tryCatch(solve(info_beta), error = function(e) NULL) else NULL
				if (!is.null(v_beta) && all(is.finite(v_beta))) {
					res$vcov[seq_len(p + 1L), seq_len(p + 1L)] = (v_beta + t(v_beta)) / 2
				}
			}
			res
		},
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			if (is.null(private$best_X_colnames)){
				private$shared(estimate_only = TRUE)
			}
			if (is.null(private$best_X_colnames)){
				return(self$compute_estimate(estimate_only = estimate_only))
			}
			X = private$build_component_matrix(private$model_formula, private$best_X_colnames)
			X_zero_one = private$build_component_matrix(private$model_formula_zero_one, private$best_X_zero_one_colnames)

			start_len = ncol(X) + 1L + 2L * ncol(X_zero_one)
			vc_start = ncol(X) + 1L
			n_vc = 1L + 2L * ncol(X_zero_one)
			# v1.0.6-TODO-130: under estimand = "marginal_mean_diff" the statistic is
			# the g-computation mean difference, which depends on the zero/one
			# coefficients (including their treatment coefficients). Holding those at
			# the observed fit would freeze the inflation part of the statistic across
			# permutations, so the marginal path refits every parameter (as
			# compute_estimate() and the bootstrap worker do). The conditional path
			# keeps its fixed log(phi) / zero/one values, unchanged.
			is_marginal = identical(edi_effective_estimand(private), "marginal_mean_diff")
			has_vc = !is_marginal && !is.null(private$cached_vc_params) && length(private$cached_vc_params) == n_vc && all(is.finite(private$cached_vc_params))
			res = tryCatch(
				fast_zero_one_inflated_beta_cpp(
					X, X_zero_one, private$y,
					warm_start_params = private$get_fit_warm_start_for_length("params", start_len) %||% rep(0, start_len),
					smart_cold_start = private$smart_cold_start_default,
					warm_start_fisher_info = private$get_fit_warm_start_fisher(start_len),
					fixed_idx    = if (has_vc) as.integer(vc_start:(vc_start + n_vc - 1L)) else NULL,
					fixed_values = if (has_vc) as.numeric(private$cached_vc_params) else NULL
				),
				error = function(e) NULL
			)
			if (is.null(res) || length(res$b) < 2 || !is.finite(res$b[2])) return(NA_real_)
			private$set_fit_warm_start(as.numeric(res$params), "params", fisher = res$fisher_information)
			if (!is_marginal) return(as.numeric(res$b[2]))
			# v1.0.6-TODO-130: return the statistic on the estimand's own scale (the
			# randomization test, the BRT slow path and the BRT worker all compare
			# against compute_estimate(), which is the marginal mean difference here).
			p = ncol(X)
			q = ncol(X_zero_one)
			params = as.numeric(res$params)
			if (length(params) != p + 1L + 2L * q) return(NA_real_)
			point = tryCatch(
				private$zoib_marginal_mean_diff_functional(params, X, X_zero_one, p, q),
				error = function(e) NA_real_
			)
			if (is.finite(point)) as.numeric(point) else NA_real_
		},
		supports_reusable_bootstrap_worker = function(){
			TRUE
		},
		# Materialize the two design matrices once per resampling run. The primary
		# matrix deliberately keeps all candidate columns: generate_mod() starts
		# every fold from that full matrix and may accept a column that the
		# full-sample fit dropped. Freezing its selected columns would therefore
		# change jackknife values. The zero/one matrix follows generate_mod()'s
		# existing contract and reuses its full-sample selected columns.
		get_bootstrap_worker_spec = function(){
			# Resampling callers first obtain the original estimate with
			# estimate_only=TRUE. Preserve that exact fit/warm state; upgrading it
			# to a variance fit here can move the optimizer by solver tolerance and
			# would make a performance-only worker change alter later Wald calls.
			private$shared(estimate_only = TRUE)
			X_full = private$build_component_matrix(private$model_formula)
			X_zero_one_full = private$build_component_matrix(
				private$model_formula_zero_one,
				private$best_X_zero_one_colnames
			)
			list(
				X_full = X_full,
				X_zero_one_full = X_zero_one_full,
				best_X_colnames = private$best_X_colnames,
				best_X_zero_one_colnames = private$best_X_zero_one_colnames,
				j_treat = 2L,
				valid = ncol(X_full) >= 2L && ncol(X_zero_one_full) >= 2L &&
					identical(colnames(X_full)[2L], "treatment") &&
					identical(colnames(X_zero_one_full)[2L], "treatment")
			)
		},
		create_bootstrap_worker_state = function(){
			spec = private$get_bootstrap_worker_spec()
			state = private$create_design_backed_bootstrap_worker_state()
			state$spec = spec
			state$runtime = new.env(parent = emptyenv())
			state$runtime$X = NULL
			state$runtime$X_zero_one = NULL
			state$runtime$fast_path_ready = FALSE
			state
		},
		load_bootstrap_sample_into_worker = function(worker_state, indices){
			private$load_bootstrap_sample_into_design_backed_worker(worker_state, indices)
			indices_int = if (is.list(indices)) as.integer(indices$i_b) else as.integer(indices)
			spec = worker_state$spec
			X = spec$X_full[indices_int, , drop = FALSE]
			X_zero_one = spec$X_zero_one_full[indices_int, , drop = FALSE]
			worker_state$runtime$X = X
			worker_state$runtime$X_zero_one = X_zero_one
			# Removing rows can, in unusual fixtures, reduce rank even though it
			# cannot change the columns.  Preserve correctness by falling back to
			# the ordinary hardened fit for such a draw.
			worker_state$runtime$fast_path_ready = isTRUE(spec$valid) &&
				nrow(X) >= ncol(X) && nrow(X_zero_one) >= ncol(X_zero_one) &&
				qr(X)$rank == ncol(X) && qr(X_zero_one)$rank == ncol(X_zero_one)
			invisible(worker_state)
		},
		compute_bootstrap_worker_estimate = function(worker_state){
			fallback = function(known_failed_full_fit = FALSE){
				wp = worker_state$worker_priv
				if (isTRUE(known_failed_full_fit)) {
					# The direct fit just failed on the full-rank candidate matrix with
					# the exact inputs generate_mod()'s first two attempts (rank-certificate
					# and full-keep) would use: same X, X_zero_one, y, and warm state
					# (resampling fits never update the warm state), and estimate_only only
					# skips the post-fit Hessian. Those p-column refits are deterministic
					# repeats of a non-finite fit, so skip them and enter the column-
					# dropping loop directly. Results are unchanged.
					wp$zoib_skip_full_fit_ncol = ncol(worker_state$runtime$X)
					on.exit(wp$zoib_skip_full_fit_ncol <- NULL, add = TRUE)
				}
				as.numeric(worker_state$worker$compute_estimate(estimate_only = TRUE))[1L]
			}
			if (!isTRUE(worker_state$runtime$fast_path_ready)) return(fallback())
			X = worker_state$runtime$X
			X_zero_one = worker_state$runtime$X_zero_one
			y = as.numeric(worker_state$worker_priv$y)
			j_treat = worker_state$spec$j_treat
			# Fit the worker's CURRENT w, not the treatment column snapshotted by
			# load_bootstrap_sample_into_worker(). The bootstrap randomization test
			# reuses this estimator, and its loader replaces the worker's w with a
			# fresh design draw (and y with the sharp-null responses) after the row
			# snapshot was taken. Fitting the snapshot's observed w against the null
			# y made every BRT "null" draw an ordinary bootstrap replicate centred at
			# the estimate (rand p 0.01 vs BRT p 0.85; v1.0.6-TODO-115, same bug as
			# v1.0.6-TODO-101). On the plain bootstrap path w equals the snapshot
			# column, so results there are unchanged.
			w = as.numeric(worker_state$worker_priv$w)
			if (length(w) != nrow(X) || length(y) != nrow(X)) return(fallback())
			if (!identical(w, as.numeric(X[, j_treat])) || !identical(w, as.numeric(X_zero_one[, j_treat]))) {
				X[, j_treat] = w
				X_zero_one[, j_treat] = w
				# The rank certificate in the loader was for the observed column.
				if (qr(X)$rank < ncol(X) || qr(X_zero_one)$rank < ncol(X_zero_one)) return(fallback())
			}
			start_len = ncol(X) + 1L + 2L * ncol(X_zero_one)
			res = tryCatch(
				# v1.0.7-TODO-152: the same standardized fit (empty boundary submodels
				# dropped) that generate_mod() uses, so the fast path still equals the
				# worker's full fit.
				worker_state$worker_priv$zoib_fit_standardized(
					X, X_zero_one, y,
					# The slow path duplicates the fitted parent for every fold, so each
					# fold starts from the same full-sample warm state. The design-backed
					# loader restores that base state before every reused-worker draw.
					warm_start_params = worker_state$worker_priv$get_fit_warm_start_for_length("params", start_len) %||% rep(0, start_len),
					warm_start_fisher_info = worker_state$worker_priv$get_fit_warm_start_fisher(start_len),
					estimate_only = TRUE
				),
				error = function(e) NULL
			)
			if (is.null(res)|| length(res$b) < j_treat) return(fallback())
			if (!is.finite(res$b[j_treat])) return(fallback(known_failed_full_fit = TRUE))
			if (!identical(edi_effective_estimand(worker_state$worker$.__enclos_env__$private), "marginal_mean_diff")) {
				return(as.numeric(res$b[j_treat]))
			}
			p = ncol(X)
			q = ncol(X_zero_one)
			params = as.numeric(res$params)
			if (length(params) != p + 1L + 2L * q) return(fallback())
			b_zero = params[(p + 2L):(p + 1L + q)]
			b_one = params[(p + 2L + q):(p + 1L + 2L * q)]
			point = tryCatch(
				worker_state$worker_priv$zoib_marginal_mean_diff_from_coefs(
					as.numeric(res$b), b_zero, b_one, X, X_zero_one
				),
				error = function(e) NA_real_
			)
			if (is.finite(point)) as.numeric(point) else fallback()
		},
		supports_likelihood_tests = function(){
			TRUE
		},
		# DECISION-v1.1.0-TODO-306: the score test's "auto" information is the expected (Fisher)
		# information (get_likelihood_test_spec()$fisher_information); Wald SEs stay observed. Offered
		# through the registry's provenance (v1.1.0-TODO-313), not a supports_fisher_information() override.
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X_fit = ctx$X
			X_zero_one = ctx$X_zero_one
			y = as.numeric(private$y)
			j_treat = as.integer(ctx$j_treat)
			full_params = ctx$full_params
			start_len = ncol(X_fit) + 1L + 2L * ncol(X_zero_one)
			list(
				X = X_fit, X_zero_one = X_zero_one, y = y, j = j_treat,
				full_fit = private$cached_mod,
				fit_null = function(delta, start = NULL){
					warm_start_params = start %||% private$get_fit_warm_start_for_length("params", start_len) %||% (if (!is.null(full_params)) as.numeric(full_params) else rep(0, start_len))
					warm_fisher = private$get_fit_warm_start_fisher(start_len)
					res = tryCatch(
						fast_zero_one_inflated_beta_cpp(
							X_fit,
							X_zero_one,
							y,
							warm_start_params = warm_start_params,
							smart_cold_start = private$smart_cold_start_default,
							warm_start_fisher_info = warm_fisher,
							fixed_idx = j_treat,
							fixed_values = delta
						),
						error = function(e) NULL
					)
					if (is.null(res)) return(NULL)
					res
				},
				extract_start = function(fit){
					as.numeric(fit$params)
				},
				score = function(fit){
					get_zero_one_inflated_beta_score_cpp(X_fit, X_zero_one, y, as.numeric(fit$params))
				},
				# v1.1.0-TODO-294 plan TODO-25: per-unit scores at `fit` for the robust score / LR (edi_asymp(variance = "robust")),
				# from the C++ score per unit (no per-unit export takes parameters yet).
				score_contributions = function(fit){
					params = as.numeric(fit$params)
					edi_score_contributions_by_unit(length(y), function(i)
						get_zero_one_inflated_beta_score_cpp(X_fit[i, , drop = FALSE], X_zero_one[i, , drop = FALSE], y[i], params))
				},
				observed_information = function(fit){
					as.matrix(fit$observed_information %||% -get_zero_one_inflated_beta_hessian_cpp(X_fit, X_zero_one, y, as.numeric(fit$params)))
				},
				# DECISION-v1.1.0-TODO-306: the expected (Fisher) information of the C++ fit, which the
				# score test and score CI use by default ("auto" -> "fisher", supports_fisher_information()).
				# The fit's `fisher_information` field is the observed information (vcov, Wald SE); NULL
				# when the kernel predates the `expected_information` field.
				fisher_information = function(fit){
					info = fit[["expected_information"]]
					if (is.null(info)) NULL else as.matrix(info)
				},
				information = function(fit){
					as.matrix(fit$information %||% fit$fisher_information %||% fit$observed_information %||% -get_zero_one_inflated_beta_hessian_cpp(X_fit, X_zero_one, y, as.numeric(fit$params)))
				},
				neg_loglik = function(fit){ as.numeric(fit$neg_loglik) }
			)
		},
		generate_mod = function(estimate_only = FALSE){
			X_full = private$build_component_matrix(private$model_formula)
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = 2L,
				fit_fun = function(X_fit, keep){
					if (!is.null(private$zoib_skip_full_fit_ncol) &&
							ncol(X_fit) == private$zoib_skip_full_fit_ncol) return(NULL)
					j_treat = which(keep == 2L)
					if (is.null(private$best_X_zero_one_colnames)) {
						X_zero_one_full = private$build_component_matrix(private$model_formula_zero_one)
						red_zo = private$reduce_design_matrix_preserving_treatment(X_zero_one_full)
						X_zero_one = red_zo$X
						if (is.null(X_zero_one)) return(NULL)
						colnames(X_zero_one) = colnames(X_zero_one_full)[red_zo$keep]
					} else {
						X_zero_one = private$build_component_matrix(private$model_formula_zero_one, private$best_X_zero_one_colnames)
					}
					
					start_len = ncol(X_fit) + 1L + 2L * ncol(X_zero_one)
					warm_start_params = private$get_fit_warm_start_for_length("params", start_len) %||% rep(0, start_len)
					# v1.0.7-TODO-152: standardized fit with empty boundary submodels
					# dropped; results come back on the raw parameter scale.
					res = tryCatch(
						private$zoib_fit_standardized(
							X_fit, X_zero_one, private$y,
							warm_start_params = warm_start_params,
							warm_start_fisher_info = private$get_fit_warm_start_fisher(start_len)
						),
						error = function(e) NULL
					)
					if (is.null(res)) return(NULL)
					private$set_fit_warm_start(as.numeric(res$params), "params", fisher = res$fisher_information)
					
					ssq_b_j = if (!is.null(res$vcov) && nrow(res$vcov) >= j_treat) {
						as.numeric(res$vcov[j_treat, j_treat])
					} else {
						NA_real_
					}
						list(
							b = as.numeric(res$b),
							beta_hat_T = as.numeric(res$b[j_treat]),
							ssq_b_2 = ssq_b_j,
							ssq_b_j = ssq_b_j,
							j_treat = j_treat,
							params = as.numeric(res$params),
						neg_loglik = as.numeric(res$neg_loglik),
						X_zero_one = X_zero_one,
						# 2026-08-23 (marginal_estimand_report.md TODO-4): the full
						# joint vcov of [beta, log_phi, gamma_0, gamma_1] was already
						# computed by fast_zero_one_inflated_beta_cpp() (estimate_only
						# defaults FALSE in this call) but previously discarded here;
						# retained for the marginal (g-computation/delta-method) path
						# in compute_estimate() below. No change to the conditional
						# path -- this is an additive field on the cached model_output.
						vcov = res$vcov,
						expected_information = res$expected_information,
						X = X_fit,
						# v1.1.0-TODO-294 plan TODO-5: per-unit scores and bread of the standardized fit, and its map
						sandwich_parts = res$sandwich_parts,
						sandwich_map = res$sandwich_map
					)
				},
				fit_ok = function(mod, X_fit, keep){
					j_treat = mod$j_treat
					!is.null(mod) && length(mod$b) >= j_treat && is.finite(mod$b[j_treat])
				}
			)
			if (!is.null(attempt$fit)){
				private$best_X_colnames = setdiff(colnames(attempt$X), c("(Intercept)", "treatment"))
				private$best_X_zero_one_colnames = setdiff(colnames(attempt$fit$X_zero_one), c("(Intercept)", "treatment"))
				if (!is.null(attempt$fit$params)) {
					vc_start = ncol(attempt$X) + 1L
					vc_vals = as.numeric(attempt$fit$params[vc_start:length(attempt$fit$params)])
					if (all(is.finite(vc_vals))) private$cached_vc_params = vc_vals
				}
				private$cached_values$likelihood_test_context = list(
					X = attempt$X,
					X_zero_one = attempt$fit$X_zero_one,
					j_treat = attempt$fit$j_treat,
					full_params = attempt$fit$params
				)
			} else {
				private$cached_values$likelihood_test_context = NULL
			}
			attempt$fit
		},
		supports_lik_ratio_param_bootstrap = function() TRUE,
		simulate_under_lik_null = function(spec, delta, null_fit){
			X        = spec$X
			X_zo     = spec$X_zero_one
			j        = spec$j
			n        = nrow(X)
			p        = ncol(X)
			q        = ncol(X_zo)
			params   = as.numeric(null_fit$params)
			if (length(params) < p + 1L + 2L * q) return(NULL)
			b_beta   = params[seq_len(p)]
			log_phi  = params[p + 1L]
			b_zero   = params[(p + 2L):(p + 1L + q)]
			b_one    = params[(p + 1L + q + 1L):(p + 1L + 2L * q)]
			phi_val  = exp(min(log_phi, 15))
			if (!is.finite(phi_val) || phi_val <= 0) return(NULL)
			mu_i = plogis(as.numeric(X %*% b_beta))
			probs = private$zoib_softmax_probabilities(X_zo, b_zero, b_one)
			p0_i = probs$p0; p1_i = probs$p1; p_b_i = probs$p_mid
			u = runif(n)
			y_sim = numeric(n)
			for (i in seq_len(n)){
				if (u[i] < p0_i[i]){
					y_sim[i] = 0
				} else if (u[i] < p0_i[i] + p1_i[i]){
					y_sim[i] = 1
				} else {
					a = mu_i[i] * phi_val
					b = (1 - mu_i[i]) * phi_val
					y_sim[i] = rbeta(1L, max(a, 1e-4), max(b, 1e-4))
				}
			}
			y_sim = pmin(pmax(y_sim, 0), 1)
			start_len = p + 1L + 2L * q
			ws = as.numeric(params)
			full_res = tryCatch(
				fast_zero_one_inflated_beta_cpp(
					X, X_zo, y_sim,
					warm_start_params = ws,
					smart_cold_start = private$smart_cold_start_default
				),
				error = function(e) NULL
			)
			if (is.null(full_res) || length(full_res$b) < j || !is.finite(full_res$b[j])) return(NULL)
			list(
				full_fit = full_res,
				fit_null = function(d, start = NULL){
					ws_null = start %||% as.numeric(full_res$params %||% ws)
					tryCatch(
						fast_zero_one_inflated_beta_cpp(
							X, X_zo, y_sim,
							warm_start_params = ws_null,
							smart_cold_start = private$smart_cold_start_default,
							fixed_idx = j, fixed_values = d
						),
						error = function(e) NULL
					)
				},
				neg_loglik = function(fit){ as.numeric(fit$neg_loglik) }
			)
		},
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-7): the score randomization hook read by the
		# shared compute_score_rand_pval(). Null fit: w dropped from all three parts. Plan rule 4: the conditional
		# estimand scores the beta part's beta_T (interior units' beta scores, boundary units 0); "marginal_mean_diff"
		# the information-weighted direction of the mean difference over the three parts' treatment coefficients
		# (prop_rand_score_zoib(); cached per estimand).
		rand_score_residuals = function(delta = 0) rand_score_at_delta(self, private, paste0("zoib|", edi_effective_estimand(private)),
			function() prop_rand_score_zoib(private), delta),
		# @description Wald confidence interval, dispatched by
		#   \code{testing_type} for the conditional estimand (score/gradient/
		#   likelihood-ratio/Bartlett available; see
		#   \code{\link[EDI:InferenceAsympLik]{InferenceAsympLik}}); under a
		#   marginal estimand \code{testing_type} is always \code{"wald"} (the
		#   only value \code{set_estimand()} permits there), so this always
		#   resolves to the delta-method interval. Calls
		#   \code{self$compute_estimate()} first (not
		#   \code{private$shared()} directly) so the estimand-aware cache is
		#   always current regardless of call order.
		# @param alpha Two-sided miscoverage rate; the returned interval
		#   targets \code{1 - alpha} coverage.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			self$compute_estimate(estimate_only = FALSE)
			if (edi_call_testing_type(private) == "wald") {
				if (is.finite(private$cached_values$s_beta_hat_T %||% NA_real_)) {
					return(private$compute_z_or_t_ci_from_s_and_df(alpha))
				}
			}
			edi_likelihood_asymp_ci(private, alpha, private$compute_wald_confidence_interval_impl(alpha))
		},
		# @description Wald two-sided p-value, dispatched by \code{testing_type}
		#   exactly as \code{compute_asymp_confidence_interval()}; see that
		#   method's description for the marginal-estimand always-Wald note.
		# @param delta Null treatment-effect value under the current estimand
		#   (conditional log-odds-ratio, or marginal mean difference).
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			self$compute_estimate(estimate_only = FALSE)
			if (edi_call_testing_type(private) == "wald") {
				if (is.finite(private$cached_values$s_beta_hat_T %||% NA_real_)) {
					return(private$compute_z_or_t_two_sided_pval_from_s_and_df(delta))
				}
			}
			edi_likelihood_asymp_pval(private, delta, private$compute_wald_two_sided_pval_impl(delta))
		}
	)
)
