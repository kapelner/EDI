# Shared by InferencePropBetaRegr (below) and
# InferencePropZeroOneInflatedBetaRegr (inference_proportion_zero_one_inflated_beta.R,
# collated after this file), which composed the same components and declared the
# same overrides inline (v1.1.0-TODO-272 class-architecture audit). ZOIB adds
# "get_bootstrap_worker_spec" to the private overrides. Override names are used
# as sets by define_inference_class(), so their order does not matter. The
# `components =` vectors stay literal in each define_inference_class() call:
# test-registry-component-drift.R reads them statically from the source.
prop_beta_family_overrides = list(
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
		"get_complexity_tier", "get_supported_estimands_impl"
	)
)

# Shared private get_supported_estimands_impl for both classes: every class
# composing MarginalEstimand supports only "conditional" by default; these two
# add the g-computation marginal mean difference on the response's natural
# (proportion) scale. See each class's private list for why only
# "marginal_mean_diff" is wired.
prop_beta_family_get_supported_estimands_impl = function(){
	c("conditional", "marginal_mean_diff")
}

# Refs: DECISION-v1.1.0-TODO-300f
#' Beta Regression Inference for Proportion Responses
#'
#' Fits Ferrari and Cribari-Neto's (2004) beta regression for proportion
#' responses \eqn{Y_i \in (0, 1)}: \eqn{\mathrm{logit}(E[Y_i \mid w_i, x_i]) =
#' \beta_0 + \beta_T w_i + x_i^\top \gamma}, \eqn{Y_i \mid w_i, x_i \sim
#' \mathrm{Beta}(\mu_i \phi, (1-\mu_i)\phi)} for fitted mean \eqn{\mu_i} and a
#' single (constant, not covariate-dependent) precision parameter \eqn{\phi},
#' by maximum likelihood (\code{\link{fast_beta_regression_cpp}}/
#' \code{\link{fast_beta_regression_weighted_cpp}}). \eqn{\hat\beta_T} is a
#' log-odds-ratio on the conditional-mean scale: \eqn{\exp(\hat\beta_T)} is
#' the odds ratio for the expected proportion. Unlike
#' \code{\link[EDI:InferencePropFractionalLogit]{InferencePropFractionalLogit}}'s
#' quasi-likelihood (which specifies only the conditional mean), beta
#' regression also specifies the conditional variance/shape via \eqn{\phi} —
#' a correctly specified beta model yields a fully efficient likelihood-based
#' fit and genuine likelihood-ratio/score/gradient tests, at the cost of
#' requiring the beta-distribution shape assumption to actually hold.
#' \code{likelihood_tier = "full"}: likelihood-ratio, score, gradient, and
#' Wald tests are all available when the model converges, plus
#' parametric-likelihood-bootstrap calibration of the likelihood-ratio test.
#'
#' \strong{Responses of exactly 0 or 1.} The standard beta likelihood uses responses in the open interval.
#' When at least one recorded \eqn{Y_i} is exactly 0 or 1, the class replaces
#' \emph{every} response, the interior ones too, by the Smithson-Verkuilen
#' (2006) squeeze \eqn{Y_i' = \{Y_i (n - 1) + 1/2\} / n}, where \eqn{n} is the
#' number of subjects, and fits the model to \eqn{Y'} (values still at 0 or 1
#' after that are clamped to machine epsilon from the boundary). When every
#' \eqn{Y_i} lies strictly inside \eqn{(0, 1)}, the responses are used unchanged.
#' The same rule is applied each time the class fits the model to recorded
#' responses: the estimate, the Wald and likelihood tests, and the bootstrap and
#' randomization refits (each on the responses that refit uses). The constructor
#' warns when the recorded responses contain exact endpoints. With many boundary values it can move the estimate far from a
#' fit to the interior responses alone, and even change its sign, because the
#' 0s and 1s become extreme but finite observations of the beta mean. For data
#' with exact 0s or 1s, prefer
#' \code{\link[EDI:InferencePropFractionalLogit]{InferencePropFractionalLogit}},
#' whose quasi-likelihood fits 0 and 1 as they are, or
#' \code{\link[EDI:InferencePropZeroOneInflatedBetaRegr]{InferencePropZeroOneInflatedBetaRegr}},
#' which models the boundary values separately.
#'
#' \strong{Known limitation: many covariates relative to \eqn{n}.} With a
#' large adjustment set the model-based standard error is anti-conservative.
#' In EDI's comprehensive simulations on a 33-covariate dataset with
#' \eqn{n = 148} (\code{model_formula = ~ .}), the Wald and other
#' model-based intervals covered about 0.79-0.85 at nominal 0.95, while the
#' resampling-based intervals over-covered. No small-sample SE
#' correction is applied; with many covariates relative to \eqn{n}, prefer a
#' smaller adjustment set or a resampling interval.
#'
#' \strong{Estimand.} Composes
#' \code{\link[EDI:InferenceMarginalEstimand]{MarginalEstimand}}
#' (the verbs' \code{estimand} argument, \code{attr(result, "estimand")} and \code{get_supported_estimands()}).
#' Under the default \code{estimand = "conditional"}, \eqn{\hat\beta_T} is the
#' log-odds-ratio above. Under \code{estimand = "marginal_mean_diff"}, the
#' reported quantity is instead the g-computation marginal mean difference
#' \eqn{\frac{1}{n}\sum_i \{\mathrm{plogis}(\hat\beta_0 + \hat\beta_T +
#' X_i^\top \hat\gamma) - \mathrm{plogis}(\hat\beta_0 + X_i^\top
#' \hat\gamma)\}} (the precision parameter \eqn{\phi} does not enter the
#' mean, so it plays no role in this functional). Only
#' \code{"marginal_mean_diff"} is supported — a ratio of two mean
#' proportions, both bounded in \eqn{[0,1]}, is not the standard estimand
#' for a beta-regression treatment effect the way a rate ratio is for count
#' data. Because there is no latent submodel for this family (unlike e.g.
#' \code{\link[EDI:InferencePropZeroOneInflatedBetaRegr]{InferencePropZeroOneInflatedBetaRegr}}'s
#' zero/one-inflation mixture), the marginal mean function is exactly the
#' model's own fitted mean; no separate standardization step beyond the
#' g-computation average is needed. Standard errors under the marginal
#' estimand use the delta method against the mean-submodel coefficient
#' covariance (degrees of freedom \code{Inf}); \code{testing_type} is
#' restricted to \code{"wald"} whenever the estimand is non-conditional. The
#' underlying model fit is identical regardless of estimand — switching
#' \code{estimand} is a pure post-fit transform, never a refit.
#'
#' @references Ferrari, S., and Cribari-Neto, F. (2004). "Beta regression for
#'   modelling rates and proportions." \emph{Journal of Applied Statistics},
#'   31(7), 799-815, \doi{10.1080/0266476042000214501}.
#'
#'   Smithson, M., and Verkuilen, J. (2006). "A better lemon squeezer?
#'   Maximum-likelihood regression with beta-distributed dependent variables."
#'   \emph{Psychological Methods}, 11(1), 54-71, \doi{10.1037/1082-989X.11.1.54},
#'   for the squeeze applied to responses of exactly 0 or 1.
#'
#' @seealso \code{\link[EDI:InferencePropFractionalLogit]{InferencePropFractionalLogit}}
#'   for a quasi-likelihood proportion model that specifies only the
#'   conditional mean. Comparable Python API: no direct beta-regression
#'   equivalent in \pkg{statsmodels}; see
#'   \href{https://www.statsmodels.org/stable/glm.html}{statsmodels GLM} for
#'   the general exponential-family GLM framework. See also:
#'   \href{https://en.wikipedia.org/wiki/Beta_distribution}{Beta
#'   distribution} (Wikipedia).
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'proportion')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(runif(10))
#' inf = InferencePropBetaRegr$new(seq_des)
#' inf$compute_estimate()
#' }
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' the treatment term removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged). At \code{delta != 0} it tests the logit-shift sharp null \eqn{\mathrm{logit}\, Y_i(1)
#' = \mathrm{logit}\, Y_i(0) + \delta}, the one the default randomization CI inverts:
#' the null fit is refit on the imputed control outcomes \eqn{\mathrm{expit}(\mathrm{logit}\, Y_i - \delta W_i)},
#' which do not depend on the assignment either; refused when any response is exactly 0 or 1 (no logit).
#' Transformed responses are refused.
#' Here the null fit is the beta regression on the intercept and covariates,
#' with \eqn{\phi} estimated in it, on the same responses the class fits (the
#' squeezed \eqn{Y'} when any \eqn{Y_i} is exactly 0 or 1), and
#' \eqn{r_i = \phi (y^*_i - \mu^*_i) \mu_i (1 - \mu_i)}, with
#' \eqn{y^*_i = \mathrm{logit}(y_i)} and \eqn{\mu^*_i = \psi(\mu_i \phi) -
#' \psi((1 - \mu_i) \phi)}. Under \code{estimand = "marginal_mean_diff"} the
#' same scores are used: at \eqn{\beta_T = 0} the mean difference's gradient
#' points along \eqn{\beta_T}.
#'
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))} inverts this test on
#' one set of \code{r} reference allocations shared by every \eqn{\delta} (all \code{r} draws at every
#' \eqn{\delta}; a \eqn{\delta} costs one null fit and a dot product per draw). The scores are not linear in
#' \eqn{\delta}, so each bound is searched: outward from the estimate by doubling steps, then bisection to
#' \code{pval_epsilon} times a standard-error guess, reporting the rejected end of the final bracket. The
#' interval is for the logit shift \eqn{\delta} (the scale the default randomization CI reports; it is not mapped
#' to the model coefficient); exact 0 or 1 responses refuse it.
#' @inheritSection InferenceContinOLS Blocking designs
#' @eval rd_small_sample_section("InferencePropBetaRegr")
#' @export
InferencePropBetaRegr = define_inference_class(
	classname = "InferencePropBetaRegr",
	inherit = Inference,
	# 2026-08-20 (fix_inference_hierarchy.md "Base Deletion" / per-class
	# migration ladders): unlike its 10 AsympLikStdModCache siblings, this
	# class has no pre-registered per-class component (no `*Source`
	# extraction line existed in this file before this migration), so its
	# public=/private= content is declared inline directly rather than
	# hoisted into a separate registered component.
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
	overrides = prop_beta_family_overrides,
	public = list(
		#' @description Initialize inference for the beta regression model
		#'   \eqn{\mathrm{logit}(E[Y_i \mid w_i, x_i]) = \beta_0 + \beta_T w_i +
		#'   x_i^\top \gamma}, \eqn{Y_i \sim \mathrm{Beta}(\mu_i \phi, (1-\mu_i)
		#'   \phi)}; see
		#'   \code{\link[EDI:InferencePropBetaRegr]{InferencePropBetaRegr}} for the
		#'   model form. Does not fit the model; the fit is deferred to the first
		#'   call to \code{compute_estimate()} or a method that requires it.
		#' @param des_obj A completed \code{Design} object with a proportion response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose Whether to print progress messages.
		#' @param smart_cold_start_default Whether to use smart cold start values by default.
		#' @param optimization_alg Character scalar specifying the optimization algorithm. 
		#'   Default is dispatched via policy.
		#' @param convergence_tol Stopping tolerance of the likelihood optimizer, in standard-error units (see
		#'   \code{set_convergence_tol()}); \code{NULL} (default) follows the package-wide value (\code{1e-6}).
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL, optimization_alg = NULL, convergence_tol = NULL){
			if (should_run_asserts()) {
				assertFormula(model_formula, null.ok = TRUE)
			}
			self$set_optimization_alg(optimization_alg, allow_irls = FALSE)
			self$set_convergence_tol(convergence_tol)
			super$initialize(des_obj, model_formula = model_formula, verbose = verbose, smart_cold_start_default = smart_cold_start_default)
			n_zero = sum(private$y == 0, na.rm = TRUE)
			n_one = sum(private$y == 1, na.rm = TRUE)
			if (n_zero + n_one > 0L) {
				warning(sprintf(paste0("Beta regression found %d exact 0 responses and %d exact 1 responses. ",
					"The Smithson–Verkuilen adjustment moves all responses into (0, 1). ",
					"Consider InferencePropFractionalLogit or InferencePropZeroOneInflatedBetaRegr for endpoint data."),
					n_zero, n_one), call. = FALSE)
			}
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		#' @description Fits the beta regression model by maximum likelihood
		#'   (jointly estimating the mean coefficients and the precision parameter
		#'   \eqn{\phi}). Under the default \code{estimand = "conditional"},
		#'   returns the log-odds-ratio estimate \eqn{\hat\beta_T} on the
		#'   conditional-mean scale. Under \code{estimand = "marginal_mean_diff"}
		#'   (given by the call's \code{estimand} argument), returns the g-computation
		#'   marginal mean difference instead — see the "Estimand" paragraph
		#'   of the class description for the formula. The underlying model fit is
		#'   identical either way (a pure post-fit transform of the same
		#'   cached fit, no refit).
		#' @param estimate_only If TRUE, skip standard-error computation and cache
		#'   only the point estimate; used by randomization and bootstrap resampling
		#'   paths.
		#' @return The treatment estimate, a numeric scalar: the log-odds ratio \eqn{\hat\beta_T} under the default conditional estimand, or the g-computation marginal mean difference
		#'   under \code{estimand = "marginal_mean_diff"}; \code{NA_real_} when the fit fails. The value is cached on the object.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			compute_cached_mean_difference_estimate(self, private, estimate_only,
				function(mod) 2L, function(mod) mod$ssq_b_2 %||% mod$ssq_b_j)
		},
		#' @description Refits the beta model with subject/block-level weights
		#'   applied to the fitting log-likelihood (Bayesian-bootstrap or
		#'   nonparametric-bootstrap draw weights, expanded to row level via
		#'   \code{private$expand_subject_or_block_weights_to_row_weights()}) via
		#'   \code{\link{fast_beta_regression_weighted_cpp}}, and returns the
		#'   reweighted estimate \eqn{\hat\beta_T^{(w)}}. Uses the same QR
		#'   column-dropping hardening as \code{compute_estimate()}. Only a converged
		#'   weighted beta fit is used: when the fit fails or does not converge, the
		#'   estimate is \code{NA} and the draw is recorded as nonestimable (reason
		#'   \code{"beta_weighted_fit_failed"}); no other model is fitted in its place.
		#' @param subject_or_block_weights Bootstrap weights at the subject or block level.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = as.numeric(private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights))
			X_full = private$build_design_matrix()
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = 2L,
				fit_fun = function(X_fit, keep){
					y_fit = sanitize_beta_response(as.numeric(private$y))
					res = tryCatch({
						n_params = ncol(X_fit) + 1L
						ws_args = private$get_backend_warm_start_args(n_params)
						start_params = ws_args$start_params
						start_beta = private$beta_regr_warm_start_beta(ws_args, ncol(X_fit))
						start_phi = if (!is.null(start_params) && length(start_params) >= n_params) {
							exp(start_params[n_params])
						} else {
							10
						}
						edi_call_kernel_ct(fast_beta_regression_weighted_cpp,
							X = X_fit,
							y = y_fit,
							weights = row_weights,
							warm_start_beta = start_beta,
							warm_start_fisher_info = ws_args$warm_start_fisher_info,
							smart_cold_start = private$smart_cold_start_default,
							start_phi = start_phi,
							estimate_only = estimate_only,
							optimization_alg = private$optimization_alg, convergence_tol = private$convergence_tol %||% edi_convergence_tol_policy()
						)
					}, error = function(e) NULL)
					# DECISION-v1.1.0-TODO-321g: only a converged native weighted beta fit is used (the kernel's
					# `converged` now means a small gradient in standard-error units). A failed fit returns NULL and
					# the draw is nonestimable; no weighted least-squares fit of logit(y) (a different model) is
					# substituted.
					if (!is.null(res) && isTRUE(res$converged)) {
						coef_vec = as.numeric(res$coefficients)
						if (all(is.finite(coef_vec)) && is.finite(as.numeric(res$phi)[1L])) {
							ssq_b_2 = NA_real_
							if (!estimate_only && !is.null(res$fisher_information) &&
							    is.matrix(res$fisher_information) && nrow(res$fisher_information) >= 2L) {
								inv_fi = tryCatch(solve(res$fisher_information), error = function(e) NULL)
								if (!is.null(inv_fi) && is.finite(inv_fi[2L, 2L]) && inv_fi[2L, 2L] > 0) {
									ssq_b_2 = inv_fi[2L, 2L]
								}
							}
							return(list(
								b = coef_vec,
								phi = as.numeric(res$phi),
								fisher_information = res$fisher_information,
								ssq_b_2 = ssq_b_2
							))
						}
					}
					NULL
				},
				fit_ok = function(mod, X_fit, keep){
					!is.null(mod) && length(mod$b) >= 2L && is.finite(mod$b[2L])
				}
			)
			private$cached_mod = attempt$fit
			if (is.null(attempt$fit) || is.null(attempt$fit$b) || length(attempt$fit$b) < 2L || !is.finite(attempt$fit$b[2L])) {
				private$cache_nonestimable_estimate("beta_weighted_fit_failed")
				private$cached_values$df = NA_real_
				return(NA_real_)
			}
			private$clear_nonestimable_state()
			private$cached_values$beta_hat_T = as.numeric(attempt$fit$b[2L])
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$df = NA_real_
			private$set_fit_warm_start(
				c(as.numeric(attempt$fit$b), if (is.finite(attempt$fit$phi)) log(as.numeric(attempt$fit$phi)) else 0),
				"params",
				fisher = attempt$fit$fisher_information
			)
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# v1.1.0-TODO-294 plan TODO-5: edi_wald(se = "HC0" / "HC1" / CR0a / CR0b / CR1): the with-variance fit's C++
		# sandwich_parts (plan TODO-17: per-unit scores in (beta, log phi), inverse observed information), kept on the
		# cached model; the treatment is the fit's coefficient j_treat.
		wald_likelihood_parts = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			sp = if (is.list(private$cached_mod)) private$cached_mod$sandwich_parts else NULL
			edi_wald_likelihood_parts(private, sp, j = as.integer(ctx$j_treat %||% 2L)[1L], coef_names = c(colnames(ctx$X), ".log_phi"))
		},
		# 2026-08-20 (fix_inference_hierarchy.md "Base Deletion" / per-class
		# migration ladders): see inference_incid_log_regr_private's
		# cached_mod entry (inference_incidence_logit.R) for the eager-NULL-
		# dropping explanation this applies to as well. cached_vc_params was
		# previously undeclared entirely (created dynamically on first
		# assignment, harmless only because lock_objects=FALSE let it spring
		# into existence) -- declared explicitly for the same reason.
		cached_mod = NULL,
		cached_vc_params = NULL,
		# 2026-08-24 (marginal_estimand_report.md TODO-9): every class
		# composing MarginalEstimand supports only "conditional" by default;
		# overridden here to add the g-computation marginal mean difference on
		# the response's natural (proportion) scale. Only "marginal_mean_diff"
		# is wired (not "marginal_ratio") -- a ratio of two mean proportions,
		# both bounded in [0,1], is not the standard estimand for a beta-
		# regression treatment effect the way a rate ratio is for count data.
		# There is no latent submodel to standardize over for a plain beta
		# GLM, so the "marginal" mean function is exactly the model's own
		# fitted mean plogis(X %*% beta) (the precision parameter phi does not
		# enter the mean), unlike the ZOIB mixture family (TODO-4) where the
		# marginal mean also has to fold in separate zero/one-inflation
		# submodels.
		get_supported_estimands_impl = prop_beta_family_get_supported_estimands_impl,
		# Standard error of beta_hat_T under the current estimand. Under
		# "conditional", prefers the information-matrix-based SE when
		# available; under a marginal estimand, always the delta-method SE
		# cached by compute_estimate(). Calls self$compute_estimate() first so
		# the estimand-aware cache is always current regardless of call order.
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
		# Degrees of freedom under the current estimand (Inf for a
		# delta-method marginal SE). Calls self$compute_estimate() first so
		# the estimand-aware cache is always current regardless of call order.
		get_degrees_of_freedom = function(){
			edi_estimand_degrees_of_freedom(self, private)
		},
		# Model-implied mean E[Y | w, x] = plogis(X %*% beta) (the beta
		# regression mean submodel; phi does not enter the mean).
		beta_regr_mean_from_coefs = function(beta, X){
			plogis(as.numeric(X %*% beta))
		},
		# G-computation average over the empirical covariate distribution,
		# with every subject plugged in at treatment column (column 2, per
		# build_design_matrix()'s fixed convention) = 1 and = 0.
		beta_regr_marginal_functional = function(beta, X){
			edi_estimand_mean_difference(beta, X, private$beta_regr_mean_from_coefs)
		},
		# Full-fit marginal path for compute_estimate(): reuses the single
		# cached ML fit (private$cached_mod, populated by private$shared() via
		# generate_mod()) -- a pure post-fit transform, no refit. SE via
		# marginal_estimand_delta_se() against the fitted (mean-submodel-only)
		# vcov generate_mod() now retains. Degrees of freedom: Inf, same
		# convention as every other delta-method/sandwich Wald path in this
		# package.
		compute_marginal_estimand_estimate = function(estimand, estimate_only = FALSE){
			cache_delta_method_marginal_estimate(private, private$cached_mod,
				private$beta_regr_marginal_functional, estimate_only, reason_prefix = "beta_regr")
		},
		best_X_colnames = NULL,
		get_complexity_tier = function() "heavy",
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
				X = cbind(`(Intercept)` = 1, treatment = private$w)
			} else {
				X_cov = X_data[, intersect(X_cols, colnames(X_data)), drop = FALSE]
				X = cbind(`(Intercept)` = 1, treatment = private$w, X_cov)
			}
			n_params = ncol(X) + 1L
			ws_args = private$get_backend_warm_start_args(n_params)
			start_beta = private$beta_regr_warm_start_beta(ws_args, ncol(X))
			# v1.0.6-TODO-135: under estimand = "marginal_mean_diff" the statistic is
			# the g-computation mean difference (below), and the reused worker computes
			# it through compute_estimate(), which refits phi; refit phi here too so the
			# randomization and BRT slow paths match the worker. The conditional path
			# keeps its fixed log(phi), unchanged.
			is_marginal = identical(edi_effective_estimand(private), "marginal_mean_diff")
			has_vc = !is_marginal && isTRUE(is.finite(private$cached_vc_params))
			res = edi_call_kernel_ct(fast_beta_regression_cpp,
				X = X, y = sanitize_beta_response(as.numeric(private$y)),
				warm_start_beta = start_beta,
				warm_start_fisher_info = ws_args$warm_start_fisher_info,
				compute_std_errs = FALSE,
				smart_cold_start = private$smart_cold_start_default,
				optimization_alg = private$optimization_alg,
				fixed_idx    = if (has_vc) as.integer(ncol(X) + 1L) else NULL,
				fixed_values = if (has_vc) as.numeric(private$cached_vc_params) else NULL, convergence_tol = private$convergence_tol %||% edi_convergence_tol_policy()
			)

			if (is.null(res) || !is.finite(res$coefficients[2])){
				return(NA_real_)
			}
			private$set_fit_warm_start(c(as.numeric(res$coefficients), log(as.numeric(res$phi))), "params", fisher = res$fisher_information)
			if (!is_marginal) return(as.numeric(res$coefficients[2]))
			# v1.0.6-TODO-135: return the statistic on the estimand's own scale; the
			# randomization test, the BRT and their reused worker all compare it with
			# compute_estimate(), the marginal mean difference here.
			point = tryCatch(private$beta_regr_marginal_functional(as.numeric(res$coefficients), X), error = function(e) NA_real_)
			if (is.finite(point)) as.numeric(point) else NA_real_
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
		# DECISION-v1.1.0-TODO-306: the score test's "auto" information is the expected (Fisher)
		# information (get_likelihood_test_spec()$fisher_information); Wald SEs stay observed. Offered
		# through the registry's provenance (v1.1.0-TODO-313), not a supports_fisher_information() override.
		simulate_under_lik_null = function(spec, delta, null_fit){
			b_null = as.numeric(null_fit$b)
			phi    = as.numeric(null_fit$phi)
			if (!is.finite(phi) || phi <= 0) return(NULL)
			mu     = pmin(pmax(plogis(as.numeric(spec$X %*% b_null)), 1e-8), 1 - 1e-8)
			y_sim  = rbeta(length(mu), shape1 = mu * phi, shape2 = (1 - mu) * phi)
			y_sim  = pmin(pmax(y_sim, 1e-8), 1 - 1e-8)
			X_fit  = spec$X
			j      = spec$j

			# Parametric bootstrap: use observed fit as anchor for the full fit.
			ws_args = private$get_backend_warm_start_args(ncol(X_fit) + 1L)
			start_beta_full = private$beta_regr_warm_start_beta(ws_args, ncol(X_fit))
			full_res = tryCatch(
				edi_call_kernel_ct(fast_beta_regression_cpp,
					X = X_fit, y = y_sim,
					warm_start_beta = start_beta_full,
					warm_start_fisher_info = ws_args$warm_start_fisher_info,
					smart_cold_start = private$smart_cold_start_default,
					optimization_alg = private$optimization_alg, convergence_tol = private$convergence_tol %||% edi_convergence_tol_policy()
				),
				error = function(e) NULL
			)
			if (is.null(full_res) || length(full_res$coefficients) < j || !is.finite(full_res$coefficients[j])) return(NULL)
			full_fit_boot = list(
				b          = as.numeric(full_res$coefficients),
				phi        = as.numeric(full_res$phi),
				neg_loglik = as.numeric(full_res$neg_loglik)
			)
			list(
				full_fit = full_fit_boot,
				fit_null = function(d, start = NULL){
					ws_args_null = private$get_backend_warm_start_args(ncol(X_fit) + 1L)
					res = tryCatch(
						edi_call_kernel_ct(fast_beta_regression_cpp,
							X = X_fit, y = y_sim,
							warm_start_beta = (if (!is.null(start)) start[seq_len(ncol(X_fit))] else full_fit_boot$b),
							warm_start_fisher_info = ws_args_null$warm_start_fisher_info,
							fixed_idx = j, fixed_values = d,
							smart_cold_start = TRUE,
							optimization_alg = private$optimization_alg, convergence_tol = private$convergence_tol %||% edi_convergence_tol_policy()
						),
						error = function(e) NULL
					)
					if (is.null(res)) return(NULL)
					list(b = as.numeric(res$coefficients), phi = as.numeric(res$phi), neg_loglik = as.numeric(res$neg_loglik))
				},
				neg_loglik = function(fit) as.numeric(fit$neg_loglik)
			)
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X_fit = ctx$X
			y = sanitize_beta_response(as.numeric(private$y))
			j_treat = as.integer(ctx$j_treat)
			list(
				X = X_fit, y = y, j = j_treat,
				full_fit = private$cached_mod,
				fit_null = function(delta, start = NULL){
					ws_args = private$get_backend_warm_start_args(ncol(X_fit) + 1L)
					ws_start_beta = private$beta_regr_warm_start_beta(ws_args, ncol(X_fit))
					res = edi_call_kernel_ct(fast_beta_regression_cpp,
						X_fit, y,
						fixed_idx = j_treat, fixed_values = delta,
						warm_start_beta = if (!is.null(start)) start[1:ncol(X_fit)] else ws_start_beta,
						warm_start_fisher_info = ws_args$warm_start_fisher_info,
						smart_cold_start = private$smart_cold_start_default,
						optimization_alg = private$optimization_alg, convergence_tol = private$convergence_tol %||% edi_convergence_tol_policy()
					)
					if (is.null(res)) return(NULL)
					list(b = as.numeric(res$coefficients), phi = res$phi, neg_loglik = res$neg_loglik, fisher_information = res$fisher_information,
						expected_information = res$expected_information)
				},
				# Fit fields are read by exact name (`[[`), never `$`: `$` partially
				# matches list names, and generate_mod()'s full-fit wrapper carries
				# `information_invertible` but no `information`, so `fit$information`
				# returned that flag instead of falling through to the Fisher information.
				extract_start = function(fit){
					c(as.numeric(fit[["b"]]), log(as.numeric(fit[["phi"]])))
				},
				score = function(fit){
					params = c(as.numeric(fit[["b"]]), log(as.numeric(fit[["phi"]])))
					get_beta_regression_score_cpp(X_fit, y, params)
				},
				# v1.1.0-TODO-25: per-unit scores at `fit` for the robust score / LR (edi_asymp(variance = "robust")),
				# from the C++ per-unit export at the given parameters.
				score_contributions = function(fit){
					params = c(as.numeric(fit[["b"]]), log(as.numeric(fit[["phi"]])))
					get_beta_regression_score_contributions_cpp(X_fit, y, params)
				},
				observed_information = function(fit){
					params = c(as.numeric(fit[["b"]]), log(as.numeric(fit[["phi"]])))
					-get_beta_regression_hessian_cpp(X_fit, y, params)
				},
				# DECISION-v1.1.0-TODO-306: the expected (Fisher) information of the C++ fit
				# (Ferrari and Cribari-Neto 2004), which the score test and score CI use by default
				# ("auto" -> "fisher", supports_fisher_information()). The fit's `fisher_information`
				# field is the observed information (v1.0.7-TODO-59; it feeds vcov and the Wald SE);
				# NULL when the kernel predates the `expected_information` field.
				fisher_information = function(fit){
					fit[["expected_information"]]
				},
				information = function(fit){
					fit[["information"]] %||% fit[["fisher_information"]] %||% {
						params = c(as.numeric(fit[["b"]]), log(as.numeric(fit[["phi"]])))
						-get_beta_regression_hessian_cpp(X_fit, y, params)
					}
				},
				neg_loglik = function(fit){ as.numeric(fit[["neg_loglik"]]) }
			)
		},
		generate_mod = function(estimate_only = FALSE){
			X_full = private$build_design_matrix()
			y_san = sanitize_beta_response(as.numeric(private$y))
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = 2L,
				fit_fun = function(X_fit){
					n_params = ncol(X_fit) + 1L
					ws_args = private$get_backend_warm_start_args(n_params)
					# No "params" prefix here (unchanged behavior): only an exact-length
					# start_beta is used; see beta_regr_warm_start_beta().
					start_beta = private$beta_regr_warm_start_beta(ws_args, ncol(X_fit), use_params_prefix = FALSE)
					if (estimate_only) {
						res = edi_call_kernel_ct(fast_beta_regression_cpp,
							X_fit, y_san,
							warm_start_beta = start_beta,
							warm_start_fisher_info = ws_args$warm_start_fisher_info,
							compute_std_errs = FALSE,
							smart_cold_start = private$smart_cold_start_default,
							optimization_alg = private$optimization_alg, convergence_tol = private$convergence_tol %||% edi_convergence_tol_policy()
						)
						if (is.null(res)) return(NULL)
						list(b = res$coefficients, ssq_b_2 = NA_real_, phi = res$phi, neg_loglik = res$neg_loglik, fisher_information = res$fisher_information,
						     expected_information = res$expected_information)
					} else {
						res = edi_call_kernel_ct(fast_beta_regression_with_var_cpp,
							X_fit, y_san,
							warm_start_beta = start_beta,
							warm_start_fisher_info = ws_args$warm_start_fisher_info,
							smart_cold_start = private$smart_cold_start_default,
							optimization_alg = private$optimization_alg, convergence_tol = private$convergence_tol %||% edi_convergence_tol_policy()
						)
						if (is.null(res)) return(NULL)
						list(b = res$coefficients,
						     ssq_b_2 = if (!is.null(res$vcov) && nrow(res$vcov) >= 2L) res$vcov[2L, 2L] else NA_real_,
						     phi = res$phi, neg_loglik = res$neg_loglik, fisher_information = res$fisher_information,
						     expected_information = res$expected_information,
						     information_invertible = res$information_invertible %||% NA,
						     # v1.1.0-TODO-294 plan TODO-5: per-unit scores in (beta, log phi) and the bread (plan TODO-17)
						     sandwich_parts = res$sandwich_parts)
					}
				},

				fit_ok = function(mod, X_fit, keep){
					!is.null(mod) && length(mod$b) >= 2L && is.finite(mod$b[2L]) && max(abs(mod$b), na.rm = TRUE) <= 100
				}
			)
			if (isFALSE(attempt$fit_accepted)) {
				private$cached_values$generate_mod_nonestimable_reason = "beta_regression_coefficients_unusable"
				attempt["fit"] = list(NULL)
			}
			if (!is.null(attempt$fit)){
				private$best_X_colnames = setdiff(colnames(attempt$X), c("(Intercept)", "treatment"))
				log_phi = log(as.numeric(attempt$fit$phi))
				if (isTRUE(is.finite(log_phi))) private$cached_vc_params = log_phi
				private$set_fit_warm_start(c(as.numeric(attempt$fit$b), log_phi), "params", fisher = attempt$fit$fisher_information)
				private$cached_values$likelihood_test_context = list(
					X = attempt$X,
					j_treat = which(attempt$keep == 2L)
				)
				# Keep the fitting design and mean-coefficient covariance for
				# marginal g-computation without refitting the model.
				attempt$fit$X = attempt$X
				attempt$fit$vcov = if (!is.null(attempt$fit$fisher_information)) {
					tryCatch({
						fi = attempt$fit$fisher_information
						diagonal = diag(fi)
						# Check conditioning after removing parameter units. Invert the
						# joint [b, log_phi] information before taking the mean block
						# so the covariance accounts for the fitted precision.
						if (all(is.finite(diagonal) & diagonal > 0)) {
							scaled_information = stats::cov2cor(fi)
							reciprocal_condition = rcond(scaled_information)
							if (is.finite(reciprocal_condition) && reciprocal_condition >= sqrt(.Machine$double.eps)) {
								mean_indices = seq_along(attempt$fit$b)
								v = solve(scaled_information)[mean_indices, mean_indices, drop = FALSE] /
									tcrossprod(sqrt(diagonal[mean_indices]))
								if (all(is.finite(v))) v else NULL
							}
						}
					}, error = function(e) NULL)
				} else NULL
			} else {
				private$cached_values$likelihood_test_context = NULL
			}
			attempt$fit
		},
		# The mean-coefficient warm start for a fit on n_coef columns, from
		# ws_args = get_backend_warm_start_args(n_coef + 1). That lookup can return
		# the "params" cache (coefficients with log(phi) appended, length n_coef + 1),
		# which is sliced to its coefficient prefix (use_params_prefix = TRUE), or a
		# "beta" cache of length n_coef + 1: the coefficients of a fit with ONE MORE
		# column (the parent's full design when QR dropped a column on a resampled
		# draw, whose warm-start writes are blocked). fast_beta_regression_cpp()
		# stops on a warm_start_beta that is not exactly ncol(X) long, so any other
		# length is no warm start (NULL). Without that guard a leave-one-block-out
		# jackknife draw fitted x only, not x + s (2026-11-18, generate_mod()), and a
		# bootstrap-randomization draw that made a rare covariate constant errored
		# in the randomization refit, the likelihood-test null fit and the
		# parametric null simulation (v1.1.0-TODO-272).
		beta_regr_warm_start_beta = function(ws_args, n_coef, use_params_prefix = TRUE){
			start_params = ws_args$start_params
			start_beta = if (isTRUE(use_params_prefix) && !is.null(start_params) && length(start_params) >= n_coef) {
				start_params[seq_len(n_coef)]
			} else {
				ws_args$start_beta
			}
			if (length(start_beta) != n_coef) return(NULL)
			start_beta
		},
		build_design_matrix = function(){
			intercept_treatment_covariate_design_matrix(private$get_X(), private$w)
		},
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-7): the score randomization hook read by the
		# shared compute_score_rand_pval(). Beta regression without the treatment column (phi estimated in the null fit)
		# on the class's (squeezed) response; r_i = d log f(y_i) / d eta_i at the null fit (prop_rand_score_beta()).
		# Single-index model: the marginal mean difference's gradient at beta_T = 0 points along beta_T, so both
		# estimands share these scores.
		rand_score_residuals = function(delta = 0) rand_score_at_delta(self, private, "prop_beta", function() prop_rand_score_beta(private), delta),
		# @description Wald confidence interval, dispatched by
		#   \code{testing_type} for the conditional estimand (score/gradient/
		#   likelihood-ratio/Bartlett available; see
		#   \code{\link[EDI:InferenceAsympLik]{InferenceAsympLik}}); under a
		#   marginal estimand \code{testing_type} is always \code{"wald"} (the
		#   only value \code{set_estimand()} permits there), so this always
		#   resolves to the delta-method interval. Calls
		#   \code{self$compute_estimate()} first (not \code{private$shared()}
		#   directly) so the estimand-aware cache is always current
		#   regardless of call order.
		# @param alpha Two-sided miscoverage rate; the returned interval
		#   targets \code{1 - alpha} coverage.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			compute_mean_difference_estimand_ci(self, private, alpha)
		},
		# @description Wald two-sided p-value, dispatched by
		#   \code{testing_type} exactly as
		#   \code{compute_asymp_confidence_interval()}; see that method's
		#   description for the marginal-estimand always-Wald note.
		# @param delta Null treatment-effect value under the current estimand
		#   (conditional log-odds-ratio, or marginal mean difference).
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			compute_mean_difference_estimand_pval(self, private, delta)
		}
	)
)

# ---- v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-7): the proportion classes' score ----
# randomization statistic. Each class's private rand_score_residuals() hook (read by the shared
# InferenceRand$compute_score_rand_pval()) returns the per-unit scores r_i of its treatment coefficient at the null
# fit, so T(w) = sum_i w_i r_i. The null fit drops every term that contains w (for the zero/one-inflated beta: from
# all three parts) and runs on w-free null designs, [1 | X] reduced to full column rank without looking at w
# (count_rand_score_null_design(), shared with the count family). The class's kernel gives the start; the C++ cores
# (proportion_null_unit_scores_cpp(), zoib_null_unit_scores_cpp(), src/rand_score_proportion.cpp) polish the null fit
# by damped Newton and return the per-unit scores (DECISION-v1.1.0-TODO-300q rules). These helpers only build the
# designs, call the kernels and the cores, and cache (count_rand_score_cached()). Any failure, including an export the
# loaded EDI.so does not have yet, returns NULL, which the shared method reports as the null fit unavailable (NA with
# a warning); no R fallback (DECISION-v1.1.0-TODO-300b). The two quantile classes reuse the continuous family's
# rank-score helpers on logit(y) (their hooks are in their own class sources).
#
# Responses of exactly 0 or 1 are handled as each class's own model handles them: the beta class squeezes every
# response first (sanitize_beta_response(), w-free), the fractional logit (and the g-computation working model) fits
# 0 and 1 as they are, the zero/one-inflated beta puts them in its multinomial part, and the quantile classes use their
# clamped logit(y).

# The covariate columns of one of the class's own design matrices (intercept and treatment columns removed); the
# candidate set before any fit-based column selection, which would read w.
prop_rand_score_covariates = function(X_full) {
	X_full = as.matrix(X_full)
	nms = colnames(X_full)
	drop = if (is.null(nms)) 1:2 else which(nms %in% c("(Intercept)", "treatment"))
	X = X_full[, -drop, drop = FALSE]
	if (ncol(X) == 0L) NULL else X
}

# InferencePropBetaRegr: beta regression (mean expit(x' beta), precision phi estimated in the null fit) of the
# class's response (squeezed when any y is exactly 0 or 1) on [1 | X]; r_i = phi (y*_i - mu*_i) mu_i (1 - mu_i).
prop_rand_score_beta = function(private, detail = FALSE) {
	y = sanitize_beta_response(as.numeric(private$y))
	X0 = count_rand_score_null_design(private, count_rand_score_covariates(private))
	fit = tryCatch(suppressWarnings(edi_call_kernel_ct(fast_beta_regression_cpp, X0, y, smart_cold_start = TRUE, estimate_only = TRUE, convergence_tol = private$convergence_tol %||% edi_convergence_tol_policy())),
		error = function(e) NULL)
	start = if (is.null(fit)) NULL else c(as.numeric(fit$coefficients), log(as.numeric(fit$phi)))
	if (length(start) != ncol(X0) + 1L || !all(is.finite(start))) start = NULL
	out = proportion_null_unit_scores_cpp("beta", X0, y, start = start)
	if (!detail) return(if (isTRUE(out$accepted)) as.numeric(out$unit_scores) else NULL)
	c(out, list(X_null = X0, y = y, start = start))
}

# InferencePropFractionalLogit and InferencePropGCompMeanDiff (its fractional-logit working model): the Bernoulli
# quasi-likelihood fit of y on [1 | X]; r_i = y_i - mu_i. For the g-computation mean difference, at beta_T = 0 the
# estimand's gradient in the coefficients is (mean mu_i (1 - mu_i)) e_T (the other coordinates cancel), so it scores
# beta_T too.
prop_rand_score_fractional_logit = function(private, detail = FALSE) {
	y = as.numeric(private$y)
	X0 = count_rand_score_null_design(private, count_rand_score_covariates(private))
	fit = tryCatch(suppressWarnings(fast_logistic_regression_cpp(X = X0, y = y, smart_cold_start = TRUE, estimate_only = TRUE)),
		error = function(e) NULL)
	start = if (is.null(fit)) NULL else as.numeric(fit$b)
	if (length(start) != ncol(X0) || !all(is.finite(start))) start = NULL
	out = proportion_null_unit_scores_cpp("fractional_logit", X0, y, start = start)
	if (!detail) return(if (isTRUE(out$accepted)) as.numeric(out$unit_scores) else NULL)
	c(out, list(X_null = X0, y = y, start = start))
}

# InferencePropZeroOneInflatedBetaRegr: the beta part (model_formula) on the interior rows and the zero/one
# multinomial part (model_formula_zero_one), neither with w. Plan rule 4: the conditional estimand scores the beta
# part's beta_T (interior units' beta scores, boundary units 0; the likelihood factorizes, so the multinomial part is
# not needed); "marginal_mean_diff" scores the information-weighted direction of the g-computation mean difference
# (DECISION-v1.1.0-TODO-300n (b) carried over; see zoib_null_unit_scores_internal()).
prop_rand_score_zoib = function(private, detail = FALSE) {
	y = as.numeric(private$y)
	interior = which(y > 0 & y < 1)
	if (!length(interior)) return(NULL)
	direction = if (identical(edi_effective_estimand(private), "conditional")) "conditional" else "marginal"
	Xb = count_rand_score_null_design(private, prop_rand_score_covariates(private$build_component_matrix(private$model_formula)),
		rows = interior)
	Xz = if (identical(direction, "marginal")) {
		count_rand_score_null_design(private, prop_rand_score_covariates(private$build_component_matrix(private$model_formula_zero_one)))
	} else matrix(1, nrow = length(y), ncol = 1L)
	fit = tryCatch(suppressWarnings(edi_call_kernel_ct(fast_beta_regression_cpp, Xb[interior, , drop = FALSE], y[interior], smart_cold_start = TRUE,
		estimate_only = TRUE, convergence_tol = private$convergence_tol %||% edi_convergence_tol_policy())), error = function(e) NULL)
	start = if (is.null(fit)) NULL else c(as.numeric(fit$coefficients), log(as.numeric(fit$phi)))
	if (length(start) != ncol(Xb) + 1L || !all(is.finite(start))) start = NULL
	out = zoib_null_unit_scores_cpp(y, Xb, Xz, direction = direction, start_beta = start)
	if (!detail) return(if (isTRUE(out$accepted)) as.numeric(out$unit_scores) else NULL)
	c(out, list(X_beta = Xb, X_zero_one = Xz, direction = direction, start = start))
}
