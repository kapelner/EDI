# v1.0.6-TODO-216 (2026-11-24): when a cell has no events (e.g. every control
# count is 0) the Poisson log-link MLE does not exist; IRLS stops on the
# separation boundary with coefficients around +-20 (the observed fit was
# -22.0 / +23.1). A fit warm-started there cannot move (fitted means ~1e-10,
# zero IRLS weights, no step-halving accepted), so every randomization refit
# stayed at the observed estimate and the randomization p-value was 1. A start
# with any coefficient beyond +-POISSON_WARM_START_COEF_EDGE (a rate ratio of
# 3.3e6) is therefore never stored as a warm start, and the next fit cold-starts
# like a fresh object. Legitimate fits rarely reach it; when one does, dropping
# its warm start only costs a cold start.
POISSON_WARM_START_COEF_EDGE = 15
edi_poisson_warm_start_on_boundary = function(start) {
	start = suppressWarnings(as.numeric(start))
	length(start) > 0L && any(is.finite(start) & abs(start) > POISSON_WARM_START_COEF_EDGE)
}

# Refs: DECISION-v1.1.0-TODO-300f
#' Poisson Regression Inference for Count Responses
#'
#' Fits a Poisson log-link regression for count responses:
#' \eqn{Y_i \mid w_i, x_i \sim \mathrm{Poisson}(\mu_i)}, \eqn{\log \mu_i =
#' \beta_0 + \beta_T w_i + x_i^\top \gamma}
#' (\code{\link{fast_poisson_regression_cpp}}/
#' \code{\link{fast_poisson_regression_with_var_cpp}}). \eqn{\hat\beta_T} is a
#' log-rate-ratio: \eqn{\exp(\hat\beta_T)} is the estimated rate ratio.
#' \code{likelihood_tier = "full"}: Wald, score, gradient, and
#' likelihood-ratio tests are all available, plus parametric-likelihood
#' bootstrap calibration of the likelihood-ratio test (simulating new Poisson
#' responses under the null).
#'
#' \strong{Design-conservative testing.} Every asymptotic/likelihood test
#' method on this class does not report the raw model-based result directly.
#' Instead, it also computes a design-based jackknife-Wald test
#' (\code{compute_pval()}/\code{compute_ci()} with
#' \code{procedure = edi_wald(se = edi_jackknife())}, which do not assume
#' the Poisson mean-variance relationship) and combines the two
#' conservatively: p-values report \eqn{\max} of the model-based and
#' design-based p-values, and confidence intervals report the \emph{union} of
#' the model-based and design-based intervals. This guards against the
#' model-based test being anti-conservative when the Poisson equidispersion
#' assumption (\eqn{\mathrm{Var}(Y_i) = E[Y_i]}) fails — a real risk for count
#' data, which is frequently overdispersed (see
#' \code{\link[EDI:InferenceCountNegBin]{InferenceCountNegBin}} for a model
#' that estimates dispersion directly instead). If either component is
#' unavailable, the available one is used alone; if neither is available, the
#' result is \code{NA}. Validity requires the usual correctly-specified
#' linear predictor on the log scale; unlike the raw Poisson likelihood
#' alone, this class's actual reported inference degrades gracefully (rather
#' than becoming anti-conservative) under mean-variance misspecification.
#' This combination applies to the asymptotic likelihood methods and
#' likelihood-ratio bootstrap calibration. The Bartlett-corrected
#' likelihood-ratio test is the exception: \code{"lik_ratio_bartlett_approx"}
#' (in both \code{compute_ci()} and \code{compute_pval()}, as is the
#' best-available \code{"lik_ratio_bartlett"} test) is the model-only
#' Bartlett-corrected test, so its interval can be narrower than the
#' design-conservative \code{"lik_ratio"} one; its design-conservative version is
#' the separate testing type \code{"lik_ratio_bartlett_approx_design_conservative"}
#' (the larger of the model-only Bartlett p-value and the design jackknife-Wald
#' p-value, the union of the two intervals). Before EDI 1.0.6,
#' \code{"lik_ratio_bartlett_approx"} itself returned the design-conservative
#' result.
#' Generic estimate-resampling intervals (Bayesian bootstrap, ordinary
#' bootstrap, and the direct parametric-bootstrap estimate interval) retain
#' their standard component definitions and are not unioned with a second
#' jackknife interval; use one of the design-conservative likelihood methods
#' when robustness to Poisson equidispersion failure is required.
#'
#' \strong{Which jackknife.} The design-based half uses the automatic deletion
#' unit of \code{\link[EDI:InferenceJackknife]{InferenceJackknife}}. On a blocking
#' design whose automatic unit is the whole block (= stratum), such as
#' a \code{\link[EDI:DesignSeqOneByOneRandomBlockSize]{DesignSeqOneByOneRandomBlockSize}}
#' object saved before EDI 1.0.6,
#' that jackknife is \code{NA} when there are fewer than 5 blocks, which is the
#' usual case for a design stratified on one or two factors. The class then uses
#' the stratified delete-1 ("JKn") jackknife instead (\code{unit =
#' "observation_within_block"}; Wolter 2007, Sec. 4.5): one subject is deleted
#' at a time, and only the spread of the replicates within each stratum enters
#' the variance, because the strata are fixed by the design and treatment is
#' randomized within them. This is the estimator
#' \code{\link[EDI:DesignFixedBlocking]{DesignFixedBlocking}} uses automatically.
#' Without it the class would report the raw Poisson test alone, which is
#' anti-conservative under overdispersion: with \code{~ 1} on a 4-stratum design
#' it rejected a true null 17-19\% of the time at a nominal 5\% in a simulation,
#' against about 3-5\% with the fallback. On
#' \code{\link[EDI:DesignSeqOneByOneSPBR]{DesignSeqOneByOneSPBR}} and current
#' \code{DesignSeqOneByOneRandomBlockSize} objects the automatic unit is the permuted
#' block, or this same within-stratum jackknife when any stratum has fewer than 10
#' permuted blocks, so no fallback is needed there.
#'
#' \strong{Estimand.} Composes
#' \code{\link[EDI:InferenceMarginalEstimand]{MarginalEstimand}}
#' (the verbs' \code{estimand} argument, \code{attr(result, "estimand")} and \code{get_supported_estimands()}).
#' Under the default \code{estimand = "conditional"}, \eqn{\hat\beta_T} is the
#' log-rate-ratio above. Under \code{estimand = "marginal_mean_diff"}, the
#' reported quantity is instead the g-computation marginal rate difference
#' \eqn{\frac{1}{n}\sum_i \{\exp(\hat\beta_0 + \hat\beta_T + X_i^\top
#' \hat\gamma) - \exp(\hat\beta_0 + X_i^\top \hat\gamma)\}}. Under
#' \code{estimand = "marginal_ratio"}, the log of the corresponding marginal
#' rate ratio — \strong{which is numerically identical to the conditional
#' \eqn{\hat\beta_T} for this family}: because the log link is linear in
#' \eqn{w_i} with no treatment-by-covariate interaction term, every subject's
#' treated-vs-control mean ratio is \eqn{\exp(\hat\beta_0 + \hat\beta_T +
#' X_i^\top\hat\gamma) / \exp(\hat\beta_0 + X_i^\top\hat\gamma) =
#' \exp(\hat\beta_T)} exactly, so averaging over subjects before or after
#' taking the ratio makes no difference. \code{"marginal_ratio"} is provided
#' for estimand-API consistency with the other model families, not because it
#' differs numerically from \code{"conditional"} here; \code{"marginal_mean_diff"}
#' is the estimand where g-computation actually changes the reported number
#' for a Poisson GLM, since a difference (unlike a ratio) does not collapse
#' under a nonlinear (log) mean function. Because there is no latent submodel
#' for this family (unlike e.g.
#' \code{\link[EDI:InferenceCountZeroInflatedPoisson]{InferenceCountZeroInflatedPoisson}}'s
#' excess-zero mixture), the marginal mean function is exactly the model's
#' own fitted mean; no separate standardization step beyond the g-computation
#' average is needed. Standard errors under a marginal estimand use the delta
#' method against the model's coefficient covariance (degrees of freedom
#' \code{Inf}), including in the design-conservative union/max combination
#' above (the design-based jackknife-Wald component also refits under the
#' active estimand); \code{testing_type} is restricted to \code{"wald"}
#' whenever the estimand is non-conditional. The underlying model fit is
#' identical regardless of estimand — switching \code{estimand} is a pure
#' post-fit transform, never a refit.
#'
#' @references Cameron, A. C., and Trivedi, P. K. (2013). \emph{Regression
#'   Analysis of Count Data} (2nd ed.). Cambridge University Press, for the
#'   Poisson regression model and its maximum-likelihood theory.
#'
#' Wolter, K. M. (2007). \emph{Introduction to Variance Estimation}, 2nd ed.
#'   Springer, New York, ch. 4 "The Jackknife Method", Sec. 4.5 (stratified
#'   sampling), \doi{10.1007/978-0-387-35099-8}, for the stratified delete-1
#'   jackknife used on blocking designs.
#'
#' @seealso Comparable Python API:
#'   \href{https://www.statsmodels.org/stable/discretemod.html}{statsmodels
#'   discrete models} (\code{Poisson}). See also:
#'   \href{https://en.wikipedia.org/wiki/Poisson_regression}{Poisson
#'   regression} (Wikipedia).
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'count')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rpois(10, 2))
#' inf = InferenceCountPoisson$new(seq_des)
#' inf$compute_estimate()
#' }
#' \donttest{
#' inf$set_seed(1)
#' inf$compute_pval(delta = 0, procedure = edi_param_bootstrap(B = 9))
#' }
#' @inheritSection InferenceContinOLS Blocking designs
#' @section Subsampling and m-out-of-n:
#' At the default size \eqn{b = m = \lfloor n^{0.7} \rfloor} a draw can be
#' \emph{degenerate}: a treatment arm whose counts are all zero. Its log rate ratio then sits where the fitter stopped (about \eqn{\pm 20}),
#' not in the sampling law the pivot estimates, so the draw is \code{NaN} in
#' the \code{resampled_draws()} of the \code{edi_subsampling()} and
#' \code{edi_bootstrap(m = "auto")} procedures
#' and is not used. If fewer than \code{min_fraction_usable_samples} (default 0.8) of the \code{B} draws are usable (degenerate and failed draws both count against
#' it), the subsampling / m-out-of-n p-value or interval is \code{NA} with reason
#' \code{"subsampling_too_few_usable_draws_fraction"} or \code{"m_out_of_n_too_few_usable_draws_fraction"}
#' and one \code{edi_procedure_na_warning}. The p-value is symmetric: the share of usable pivot draws
#' \eqn{\sqrt{b}(\hat\theta^* - \hat\theta)} (subsampling also divides by \eqn{\sqrt{1 - b/n}}) at
#' least as large in absolute value as \eqn{\sqrt{n}(\hat\theta - \delta)}, floored at \eqn{1/B}, rather
#' than the equal-tailed \eqn{2\min\{\cdot\}}, because at small \eqn{b} the law of a log ratio is skewed
#' toward the observed effect and the equal-tailed rule doubles the heavy tail. The interval is the basic
#' (equal-tailed) one. Null size at \eqn{n = 80} (200 data sets, \code{B = 199}, nominal 0.05, before and
#' after): Wald 0.020; subsampling 0.010 to 0.005, m-out-of-n 0.000 to 0.010; 0.5\% of data sets are \code{NA} by the 80\% rule. The ordinary bootstrap is the better resampling method for this estimand.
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
#' Here \eqn{r_i = y_i - \hat\mu_i}, the residuals of the Poisson fit of
#' \eqn{Y} on the intercept and covariates; the same for the marginal estimands
#' (at \eqn{\beta_T = 0} their gradient points along \eqn{\beta_T}).
#'
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))} inverts this test on
#' one set of \code{r} reference allocations shared by every \eqn{\delta} (all \code{r} draws at every
#' \eqn{\delta}; a \eqn{\delta} costs one null fit and a dot product per draw). The scores are not linear in
#' \eqn{\delta}, so each bound is searched: outward from the estimate by doubling steps, then bisection to
#' \code{pval_epsilon} times a standard-error guess, reporting the rejected end of the final bracket. The
#' interval is for the log rate ratio \eqn{\delta} and is approximate, as the null is (through the rounding the
#' p-value is a step function of \eqn{\delta}).
#' @eval rd_small_sample_section("InferenceCountPoisson")
#' @export
InferenceCountPoisson = define_inference_class(
	classname = "InferenceCountPoisson",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"CountLikelihoodPlumbing",
		"MarginalEstimand"
	),
	metadata = list(likelihood_tier = "full", response_types = "count"),
	overrides = list(
		public = c(
			"compute_estimate",
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_two_sided_pval_private",
			"compute_wald_two_sided_pval_private",
			"compute_score_two_sided_pval_private",
			"compute_lik_ratio_two_sided_pval_private",
			"compute_lik_ratio_bartlett_approx_two_sided_pval_private",
			"compute_lik_ratio_bartlett_two_sided_pval_private",
			"compute_gradient_two_sided_pval_private",
			"compute_lik_ratio_bootstrap_confidence_interval_private",
			"get_supported_testing_types_private",
			"compute_asymp_confidence_interval_private",
			"compute_wald_confidence_interval_private",
			"compute_score_confidence_interval_private",
			"compute_lik_ratio_confidence_interval_private",
			"compute_lik_ratio_bartlett_approx_confidence_interval_private",
			"compute_lik_ratio_bartlett_confidence_interval_private",
			"compute_gradient_confidence_interval_private",
			"compute_lik_ratio_bootstrap_two_sided_pval_private",
			"compute_rand_two_sided_pval_private",
			"check_testing_type_private",
			"cached_mod", "supports_lik_ratio_param_bootstrap", "supports_likelihood_tests",
			"simulate_under_lik_null", "get_likelihood_test_spec",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate",
			"get_supported_testing_types_impl",
			"supports_bartlett_likelihood_ratio_approx", "get_bartlett_factor_approx",
			"get_standard_error", "get_degrees_of_freedom",
			"compute_score_two_sided_pval_impl", "compute_score_confidence_interval_impl",
			"compute_gradient_two_sided_pval_impl", "compute_gradient_confidence_interval_impl",
			"compute_lik_ratio_two_sided_pval_impl", "compute_lik_ratio_confidence_interval_impl",
			"compute_treatment_estimate_during_randomization_inference", "get_complexity_tier",
			"get_supported_estimands_impl"
		)
	),
	public = list(
		#' @description Initialize inference for the Poisson regression model
		#'   \eqn{Y_i \mid w_i, x_i \sim \mathrm{Poisson}(\mu_i)}, \eqn{\log \mu_i =
		#'   \beta_0 + \beta_T w_i + x_i^\top \gamma}; see
		#'   \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}} for the
		#'   model form and the design-conservative testing mechanism. Does not fit
		#'   the model; the fit is deferred to the first call to
		#'   \code{compute_estimate()} or a method that requires it.
		#' @param des_obj A completed \code{Design} object with a count response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose               Whether to print progress messages.
		#' @param harden                Whether to apply robustness measures.
		#' @param smart_cold_start_default Whether to use smart cold start values by default.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL, harden = TRUE){
			super$initialize(des_obj, verbose = verbose, harden = harden, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		#' @description Fits the Poisson regression model by maximum likelihood.
		#'   Under the default \code{estimand = "conditional"}, returns
		#'   \eqn{\hat\beta_T}, the treatment log-rate-ratio. Under
		#'   \code{estimand = "marginal_mean_diff"}/\code{"marginal_ratio"} (given by
		#'   the call's \code{estimand} argument), returns the g-computation marginal
		#'   rate difference/log-rate-ratio instead — see the "Estimand"
		#'   paragraph of the class description for the formula. The underlying model fit is
		#'   identical either way (a pure post-fit transform of the same
		#'   cached fit, no refit).
		#' @param estimate_only If TRUE, skip standard-error computation and
		#'   cache only the point estimate; used by randomization and
		#'   bootstrap resampling paths.
		#' @return The treatment-effect point estimate, a numeric scalar: the conditional log rate ratio
		#'   \eqn{\hat\beta_T} by default, or the g-computation marginal rate difference or log rate ratio
		#'   when the call's \code{estimand} argument selects a marginal estimand. \code{NA_real_} when the model
		#'   cannot be fit. The value is cached on the object.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			estimand = edi_effective_estimand(private)
			if (estimand %in% c("marginal_mean_diff", "marginal_ratio")) {
				return(private$compute_marginal_estimand_estimate(estimand, estimate_only = estimate_only))
			}
			# 2026-08-24 (marginal_estimand_report.md TODO-9): re-derive the
			# conditional beta_hat_T/s_beta_hat_T/df from the estimand-invariant
			# private$cached_mod every call, rather than trusting
			# private$cached_values$beta_hat_T/s_beta_hat_T to already hold the
			# conditional values -- same fix TODO-4/5 needed for the same
			# reason.
			mod = private$cached_mod
			if (!is.null(mod)) {
				private$cached_values$beta_hat_T = as.numeric(mod$beta_hat_T %||% mod$b[2L])[1L]
				if (!estimate_only) {
					ssq = mod$ssq_b_2 %||% mod$ssq_b_j
					ssq = if (length(ssq) >= 1L) as.numeric(ssq)[1L] else NA_real_
					private$cached_values$df = mod$df %||% Inf
					if (is.finite(ssq) && ssq > 0) {
						private$cached_values$s_beta_hat_T = sqrt(ssq)
						private$clear_nonestimable_state()
					} else {
						private$cache_nonestimable_se("model_standard_error_unavailable")
					}
				}
			}
			private$cached_values$beta_hat_T
		},
		#' @description Refits the Poisson model with subject/block-level weights
		#'   applied to the fitting log-likelihood (Bayesian-bootstrap or
		#'   nonparametric-bootstrap draw weights, expanded to row level via
		#'   \code{private$expand_subject_or_block_weights_to_row_weights()}) via
		#'   \code{\link{fast_poisson_regression_weighted_cpp}}, and returns the
		#'   reweighted log-rate-ratio estimate \eqn{\hat\beta_T^{(w)}}. Uses the
		#'   same QR column-dropping hardening as the unweighted fit; a hardened fit
		#'   with a non-finite treatment coefficient is cached as nonestimable and
		#'   returns \code{NA}. The weighted refit always targets the conditional
		#'   treatment coefficient, whatever the active estimand (it is not
		#'   estimand-aware).
		#' @param subject_or_block_weights Row weights for the bootstrap sample.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			X_data = private$get_X()
			if (is.null(X_data) || ncol(X_data) == 0) {
				X_full = cbind(`(Intercept)` = 1, treatment = private$w)
			} else {
				X_full = cbind(`(Intercept)` = 1, treatment = private$w, X_data)
			}
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = 2L,
				fit_fun = function(X_fit, keep){
					j_treat = which(keep == 2L)
					ws_args = private$get_backend_warm_start_args(ncol(X_fit))
					res = fast_poisson_regression_weighted_cpp(
						X = X_fit,
						y = private$y,
						weights = row_weights,
						warm_start_beta = ws_args$warm_start_beta,
						warm_start_weights = ws_args$warm_start_weights,
						warm_start_fisher_info = ws_args$warm_start_fisher_info,
						smart_cold_start = private$smart_cold_start_default
					)
					XtWX = res$XtWX
					ssq_b_j = NA_real_
					if (!estimate_only && !is.null(XtWX) && is.matrix(XtWX) && j_treat <= nrow(XtWX)) {
						inv_XtWX = tryCatch(solve(XtWX), error = function(e) NULL)
						if (!is.null(inv_XtWX) && is.finite(inv_XtWX[j_treat, j_treat]) && inv_XtWX[j_treat, j_treat] > 0) ssq_b_j = inv_XtWX[j_treat, j_treat]
					}
					list(b = res$b, XtWX = XtWX, ssq_b_j = ssq_b_j, j_treat = j_treat)
				},
				fit_ok = function(mod, X_fit, keep){
					!is.null(mod) && length(mod$b) >= mod$j_treat && is.finite(mod$b[mod$j_treat])
				}
			)
			private$cached_mod = attempt$fit
			if (is.null(attempt$fit) || is.null(attempt$fit$b)) {
				private$cached_values$beta_hat_T = NA_real_
				private$cached_values$s_beta_hat_T = NA_real_
				return(NA_real_)
			}
			j_treat = attempt$fit$j_treat %||% 2L
			private$cached_values$beta_hat_T = as.numeric(attempt$fit$b[j_treat])
			ssq = attempt$fit$ssq_b_j
			private$cached_values$s_beta_hat_T = if (!is.null(ssq) && is.finite(ssq) && ssq > 0) sqrt(ssq) else NA_real_
			private$set_fit_warm_start(
				as.numeric(attempt$fit$b),
				"beta",
				fisher = attempt$fit$XtWX
			)
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-5): the score randomization hook read by
		# the shared compute_score_rand_pval(). Null fit: Poisson of y on [1 | X] (no treatment column); r_i = y_i -
		# mu_i (C++ count_null_unit_scores_cpp()). The score is the same for the marginal estimands (single index).
		rand_score_residuals = function(delta = 0) rand_score_at_delta(self, private, "poisson", function() count_rand_score_poisson(private), delta),
		# v1.0.6-TODO-216: never warm-start from a separated fit (see
		# edi_poisson_warm_start_on_boundary()).
		warm_start_on_separation_boundary = function(start) edi_poisson_warm_start_on_boundary(start),
		cached_mod = NULL,
		# 2026-08-24 (marginal_estimand_report.md TODO-9): every class
		# composing MarginalEstimand supports only "conditional" by default;
		# overridden here to add the g-computation marginal rate difference/
		# ratio on the response's natural (count) scale -- there is no latent
		# submodel to standardize over for a plain Poisson GLM, so the
		# "marginal" mean function is exactly the model's own fitted mean
		# exp(X %*% beta), unlike the ZOIB/zero-augmented-Poisson mixture
		# families (TODO-4/5) where the marginal mean also has to fold in a
		# separate inflation/hurdle submodel.
		get_supported_estimands_impl = function(){
			c("conditional", "marginal_mean_diff", "marginal_ratio")
		},
		# Standard error of beta_hat_T under the current estimand. Under
		# "conditional", prefers the information-matrix-based SE when
		# available (InferenceAsympLik); under a marginal estimand, always the
		# delta-method SE cached by compute_estimate() (the information-matrix
		# SE is for the conditional log-rate coefficient, not the
		# g-computation functional, so it must not be substituted here). Calls
		# self$compute_estimate() first so the estimand-aware cache is always
		# current regardless of call order.
		get_standard_error = function(){
			self$compute_estimate(estimate_only = FALSE)
			if (!identical(edi_effective_estimand(private), "conditional")) {
				return(private$cached_values$s_beta_hat_T)
			}
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			if (isTRUE(private$supports_information_preference())) {
				se = tryCatch(private$compute_standard_error_from_information_matrix(), error = function(e) NA_real_)
				if (is.finite(se)) return(se)
			}
			private$cached_values$s_beta_hat_T
		},
		# Degrees of freedom under the current estimand (Inf for a
		# delta-method marginal SE, same convention as every other
		# delta-method/sandwich Wald path in this package). Calls
		# self$compute_estimate() first so the estimand-aware cache is always
		# current regardless of call order.
		get_degrees_of_freedom = function(){
			self$compute_estimate(estimate_only = FALSE)
			private$cached_values$df %||% Inf
		},
		# The marginal-estimand pieces below are shared with InferenceCountQuasiPoisson (see
		# helper_marginal_estimand.R); they stay as thin wrappers so the class keeps its private API.
		# Model-implied mean E[Y | w, x] = exp(X %*% beta).
		poisson_mean_from_coefs = function(beta, X){
			poisson_family_mean_from_coefs(beta, X)
		},
		# G-computation average over the empirical covariate distribution, with every subject plugged in at
		# treatment column (column 2, per generate_mod()'s fixed design-matrix convention) = 1 and = 0.
		poisson_marginal_functional = function(beta, X, estimand){
			poisson_family_marginal_functional(beta, X, estimand)
		},
		# Full-fit marginal path for compute_estimate(): a pure post-fit transform of the single cached ML fit
		# (private$cached_mod, populated by private$shared() via generate_mod()); the delta-method SE uses the
		# information-inverse vcov generate_mod() retains. Degrees of freedom: Inf.
		compute_marginal_estimand_estimate = function(estimand, estimate_only = FALSE){
			poisson_family_marginal_estimand_estimate(private, private$cached_mod, estimand, estimate_only, reason_prefix = "poisson")
		},
		# Pinned from InferenceParamBootstrap's own generator: composed
		# classes have no real super$ chain, so the old ladder's
		# super$compute_lik_ratio_bootstrap_two_sided_pval_private()/
		# _confidence_interval() calls above are replaced with calls to
		# these -- the real, self-contained implementations from
		# ParametricLikelihoodBootstrap's source generator, pinned under a
		# non-colliding private name (same pattern used throughout this
		# migration for compute_rand_two_sided_pval/compute_bayesian_
		# bootstrap_two_sided_pval pins).
		param_boot_compute_lik_ratio_bootstrap_two_sided_pval = InferenceParamBootstrap$private_methods$compute_lik_ratio_bootstrap_two_sided_pval_private,
		param_boot_compute_lik_ratio_bootstrap_confidence_interval = InferenceParamBootstrap$private_methods$compute_lik_ratio_bootstrap_confidence_interval_private,
		best_X_colnames = NULL,
		poisson_X_full_cache = NULL,
		poisson_w_cache = NULL,
		poisson_X_cov_cache = NULL,
		get_complexity_tier = function() "medium",
		# v1.1.0-TODO-218: the design-based half of the design-conservative rule. The automatic jackknife is
		# tried first. On a blocking design whose automatic deletion unit is still the whole block (= stratum;
		# every blocking design except DesignFixedBlocking and DesignSeqOneByOneSPBR, which v1.0.6-TODO-1 moved
		# to within-stratum units), that jackknife is NA with fewer than EDI_JACKKNIFE_MIN_DELETION_UNITS
		# blocks (v1.0.6-TODO-89). Without a fallback the class then reported the raw Poisson test alone,
		# which is anti-conservative under overdispersion (calibration: size 0.08-0.19 with ~1 on
		# DesignSeqOneByOneRandomBlockSize with 4 strata). The fallback is the stratified delete-1 ("JKn")
		# jackknife, unit = "observation_within_block" (Wolter 2007, Sec. 4.5; see InferenceJackknife), the
		# same estimator DesignFixedBlocking uses automatically: strata are fixed by the design, so one subject
		# at a time is deleted and only the within-stratum spread enters the variance.
		# Since v1.0.6-TODO-165 / v1.0.7-TODO-122 SPBR and RandomBlockSize resolve "auto" to "permuted_block"
		# or, with fewer than EDI_JACKKNIFE_MIN_PERMUTED_BLOCKS_PER_STRATUM blocks in a stratum, to
		# "observation_within_block" itself, so the fallback (which needs "block") does not fire on them.
		# v1.0.7-TODO-186: with no events in one arm every delete-one estimate also sits near -21, so the jackknife spread says
		# nothing about the treatment effect: no design-based result, and the model's own result (or NA) stands.
		design_jackknife_pval = function(delta = 0){
			if (count_arm_without_events(private$y, private$w)) return(NA_real_)
			jackknife_p = function(unit) tryCatch({
				# An NA here falls back to the model result, so its v1.0.6-TODO-67 warning is noise.
				p = suppressWarnings(private$compute_jackknife_wald_two_sided_pval_private(delta = delta, unit = unit), classes = "edi_procedure_na_warning")
				p = as.numeric(p)[1L]
				if (is.finite(p) && p >= 0 && p <= 1) p else NA_real_
			}, error = function(e) {
				if (private$is_resampling_control_condition(e)) stop(e)
				NA_real_
			})
			p = jackknife_p("auto")
			if (!is.finite(p) && private$use_within_block_jackknife_fallback()) p = jackknife_p("observation_within_block")
			p
		},
		design_jackknife_ci = function(alpha = 0.05){
			if (count_arm_without_events(private$y, private$w)) return(c(NA_real_, NA_real_))
			jackknife_ci = function(unit) tryCatch({
				ci = as.numeric(suppressWarnings(private$compute_jackknife_wald_confidence_interval_private(alpha = alpha, unit = unit), classes = "edi_procedure_na_warning"))
				if (length(ci) >= 2L && all(is.finite(ci[1:2])) && ci[1L] <= ci[2L]) ci[1:2] else c(NA_real_, NA_real_)
			}, error = function(e) {
				if (private$is_resampling_control_condition(e)) stop(e)
				c(NA_real_, NA_real_)
			})
			ci = jackknife_ci("auto")
			if (!all(is.finite(ci)) && private$use_within_block_jackknife_fallback()) ci = jackknife_ci("observation_within_block")
			ci
		},
		# TRUE when the automatic jackknife deletes whole blocks of a blocking design with at least 2 blocks
		# (see above; with one block build_jackknife_deletion_draws() already deletes single subjects).
		use_within_block_jackknife_fallback = function(){
			des = private$des_obj
			isTRUE(des$is_blocking_design()) && identical(private$resolve_jackknife_unit("auto"), "block") &&
				length(unique(stats::na.omit(des$get_block_ids()))) >= 2L
		},
		# v1.0.6-TODO-225: the base set plus the design-conservative Bartlett option
		# (get_supported_testing_types_with_bartlett() appends "lik_ratio_bartlett_approx").
		get_supported_testing_types_impl = function(){
			types = if (isTRUE(private$supports_likelihood_tests())) c("wald", "score", "gradient", "lik_ratio") else "wald"
			if (isTRUE(private$supports_bartlett_likelihood_ratio_approx())) {
				types = c(types, "lik_ratio_bartlett_approx_design_conservative")
			}
			types
		},
		design_conservative_pval = function(model_p, delta = 0){
			model_p = as.numeric(model_p)[1L]
			design_p = private$design_jackknife_pval(delta = delta)
			if (is.finite(model_p) && is.finite(design_p)) return(max(model_p, design_p))
			if (is.finite(model_p)) return(model_p)
			if (is.finite(design_p)) return(design_p)
			NA_real_
		},
		design_conservative_ci = function(model_ci, alpha = 0.05){
			model_ci = as.numeric(model_ci)
			if (length(model_ci) < 2L) model_ci = edi_na_ci(alpha)
			model_ci = model_ci[1:2]
			design_ci = private$design_jackknife_ci(alpha = alpha)
			ci = if (all(is.finite(model_ci)) && all(is.finite(design_ci))) {
				c(min(model_ci[1L], design_ci[1L]), max(model_ci[2L], design_ci[2L]))
			} else if (all(is.finite(model_ci))) {
				model_ci
			} else if (all(is.finite(design_ci))) {
				design_ci
			} else {
				edi_na_ci(alpha)
			}
			names(ci) = edi_ci_names(alpha)
			ci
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
			ws_args = private$get_backend_warm_start_args(ncol(X))
			res = tryCatch(
				fast_poisson_regression_cpp(
					X = X, y = as.numeric(private$y),
					warm_start_beta = ws_args$warm_start_beta,
					warm_start_weights = ws_args$warm_start_weights,
					warm_start_fisher_info = ws_args$warm_start_fisher_info,
					smart_cold_start = private$smart_cold_start_default,
					estimate_only = TRUE
				),
				error = function(e) NULL
			)
			if (is.null(res) || !is.finite(res$b[2])){
				return(NA_real_)
			}
			private$set_fit_warm_start(res$b, "beta", fisher = res$XtWX)
			# v1.0.6-TODO-135: under a marginal estimand return the g-computed
			# functional, the scale compute_estimate() and the reused worker use.
			estimand = edi_effective_estimand(private)
			if (identical(estimand, "conditional")) return(as.numeric(res$b[2]))
			edi_rand_statistic_marginal_point(function() private$poisson_marginal_functional(as.numeric(res$b), X, estimand))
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
			b_null     = as.numeric(null_fit$b)
			mu         = pmax(exp(as.numeric(spec$X %*% b_null)), 0)
			y_sim      = private$simulate_param_boot_poisson_y(mu)
			if (is.null(y_sim)) return(NULL)
			X_fit      = spec$X
			j          = spec$j

			# Parametric bootstrap: use observed fit as anchor
			ws_args = private$get_backend_warm_start_args(ncol(X_fit))
			full_fit_b = tryCatch(
				fast_poisson_regression_cpp(
					X = X_fit, y = y_sim,
					warm_start_beta = ws_args$warm_start_beta,
					warm_start_weights = ws_args$warm_start_weights,
					warm_start_fisher_info = ws_args$warm_start_fisher_info,
					smart_cold_start = private$smart_cold_start_default
				),
				error = function(e) NULL
			)
			if (is.null(full_fit_b) || length(full_fit_b$b) < j || !is.finite(full_fit_b$b[j])) return(NULL)
			list(
				worker_data = list(y = y_sim),
				full_fit = full_fit_b,
				fit_null = function(d, start = NULL){
					ws_args_null = private$get_backend_warm_start_args(ncol(X_fit))
					tryCatch(
						fast_poisson_regression_with_var_cpp(
							X = X_fit, y = y_sim, j = j,
							warm_start_beta = start %||% full_fit_b$b,
							warm_start_weights = ws_args_null$warm_start_weights,
							warm_start_fisher_info = ws_args_null$warm_start_fisher_info,
							fixed_idx = j, fixed_values = d,
							smart_cold_start = TRUE
						),
						error = function(e) NULL
					)
				},
				neg_loglik = function(fit){
					eta_f = as.numeric(X_fit %*% as.numeric(fit$b))
					-sum(y_sim * eta_f - exp(eta_f) - lgamma(y_sim + 1))
				}
			)
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X_fit = ctx$X
			y = as.numeric(private$y)
			j_treat = as.integer(ctx$j_treat)
			list(
				X = X_fit,
				y = y,
				j = j_treat,
				full_fit = private$cached_mod,
				fit_null = function(delta, start = NULL){
					ws_args = private$get_backend_warm_start_args(ncol(X_fit))
					fast_poisson_regression_with_var_cpp(
						X = X_fit,
						y = y,
						j = j_treat,
						warm_start_beta = start %||% ws_args$warm_start_beta,
						warm_start_weights = ws_args$warm_start_weights,
						warm_start_fisher_info = ws_args$warm_start_fisher_info,
						fixed_idx = j_treat,
						fixed_values = delta,
						smart_cold_start = private$smart_cold_start_default
					)
				},
				extract_start = function(fit){
					as.numeric(fit$b)
				},
				score = function(fit){
					get_poisson_regression_score_cpp(X_fit, y, as.numeric(fit$b))
				},
				observed_information = function(fit){
					-get_poisson_regression_hessian_cpp(X_fit, as.numeric(fit$b))
				},
				fisher_information = function(fit){
					-get_poisson_regression_hessian_cpp(X_fit, as.numeric(fit$b))
				},
				information = function(fit){
					-get_poisson_regression_hessian_cpp(X_fit, as.numeric(fit$b))
				},
				neg_loglik = function(fit){
					eta = as.numeric(X_fit %*% as.numeric(fit$b))
					-sum(y * eta - exp(eta) - lgamma(y + 1))
				}
			)
		},
		# v1.1.0-TODO-294 TODO-4: the fit behind edi_wald(se = <"classical", HC, CR>): its C++ sandwich_parts and the
		# treatment column, for the C++ sandwich engine (edi_unified_wald_glm_sandwich_fit(), helper_robust_sandwich.R).
		# "classical" is the class's own model-based SE.
		wald_glm_parts = function(){
			private$shared(estimate_only = FALSE)
			mod = private$cached_mod
			na_reason = if (is.null(mod$b)) NULL else edi_poisson_treatment_na_reason(
				mod$X %||% private$cached_values$likelihood_test_context$X, private$y, private$w, as.numeric(mod$b), mod$j_treat %||% 2L)
			if (!is.null(na_reason)) return(list(na_reason = na_reason))
			edi_wald_glm_parts_from_mod(private, mod, classical_variance = edi_wald_glm_class_variance(private))
		},
		# v1.1.0-TODO-314 (DECISION-v1.1.0-TODO-314): the same fit's parts under estimand = "marginal_mean_diff": the C++
		# gradient of the g-computation mean difference (gcomp_log_link_marginal_mean_diff_cpp()) as the sandwich
		# contrast (edi_wald_log_link_marginal_parts()), so edi_wald(se = <"classical", HC, CR>) describes the estimand.
		# "classical" is the delta method on the model-based covariance, the class's own marginal SE.
		wald_glm_marginal_parts = function(estimand){
			# the full fit (with its sandwich_parts), then the estimand's point on it
			private$shared(estimate_only = FALSE)
			point = suppressWarnings(as.numeric(self$compute_estimate(estimate_only = FALSE))[1L])
			edi_wald_log_link_marginal_parts(private, private$cached_mod, estimand, point, classical_dispersion = 1)
		},
		generate_mod = function(estimate_only = FALSE){
			X_data = private$get_X()
			if (is.null(private$poisson_X_full_cache) ||
					!identical(private$w, private$poisson_w_cache) ||
					!identical(X_data, private$poisson_X_cov_cache)) {
				private$poisson_X_full_cache = if (is.null(X_data) || ncol(X_data) == 0) {
					cbind(`(Intercept)` = 1, treatment = private$w)
				} else {
					cbind(`(Intercept)` = 1, treatment = private$w, X_data)
				}
				private$poisson_w_cache = private$w
				private$poisson_X_cov_cache = X_data
			}
			X_full = private$poisson_X_full_cache

			if (!private$harden) {
				ws_args = private$get_backend_warm_start_args(ncol(X_full))
				if (estimate_only) {
					res = fast_poisson_regression_cpp(
						X = X_full, y = private$y,
						warm_start_beta = ws_args$warm_start_beta,
						warm_start_weights = ws_args$warm_start_weights,
						warm_start_fisher_info = ws_args$warm_start_fisher_info,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = TRUE
					)
					res$ssq_b_j = NA_real_
					res$j_treat = 2L
				} else {
					res = fast_poisson_regression_with_var_cpp(
						X = X_full, y = private$y, j = 2L,
						warm_start_beta = ws_args$warm_start_beta,
						warm_start_weights = ws_args$warm_start_weights,
						warm_start_fisher_info = ws_args$warm_start_fisher_info,
						smart_cold_start = private$smart_cold_start_default
					)
					res$j_treat = 2L
				}
				private$best_X_colnames = setdiff(colnames(X_full), c("(Intercept)", "treatment"))
				private$cached_values$likelihood_test_context = list(X = X_full, j_treat = 2L, full_neg_loglik = res$neg_ll)
				# 2026-08-24 (marginal_estimand_report.md TODO-9): stash the
				# exact fitting design matrix and its coefficient covariance so
				# the marginal-estimand g-computation path (private$compute_
				# marginal_estimand_estimate()) is a pure post-fit transform, no
				# refit -- same convention as InferenceIncidLogRegr's mod$X/
				# mod$vcov.
				res$X = X_full
				info_mat = res$XtWX %||% res$fisher_information   # the with_var kernel returns only fisher_information
				res$vcov = if (!is.null(info_mat)) tryCatch(solve(info_mat), error = function(e) NULL) else NULL
				return(res)
			}

			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = 2L,
				fit_fun = function(X_fit, keep){
					j_treat = which(keep == 2L)
					ws_args = private$get_backend_warm_start_args(ncol(X_fit))
					if (estimate_only) {
						res = fast_poisson_regression_cpp(
							X = X_fit, y = private$y,
							warm_start_beta = ws_args$warm_start_beta,
							warm_start_weights = ws_args$warm_start_weights,
							warm_start_fisher_info = ws_args$warm_start_fisher_info,
							smart_cold_start = private$smart_cold_start_default,
							estimate_only = TRUE
						)
						list(b = res$b, XtWX = res$XtWX, w = res$w, ssq_b_j = NA_real_, j_treat = j_treat, neg_ll = res$neg_ll, converged = res$converged)
					} else {
						res = fast_poisson_regression_with_var_cpp(
							X = X_fit, y = private$y, j = j_treat,
							warm_start_beta = ws_args$warm_start_beta,
							warm_start_weights = ws_args$warm_start_weights,
							warm_start_fisher_info = ws_args$warm_start_fisher_info,
							smart_cold_start = private$smart_cold_start_default
						)
						res$j_treat = j_treat
						res
					}
				},
				fit_ok = function(mod, X_fit, keep){
					if (is.null(mod)) return(FALSE)
					if (!fit_has_finite_treatment_coefficient(mod)) return(FALSE)
					# v1.0.6-TODO-199: an unconverged IRLS fit (e.g. stuck at the zero start for
					# large counts) is not an estimate.
					if (isFALSE(mod$converged)) return(FALSE)
					if (estimate_only) return(TRUE)
					is.finite(mod$ssq_b_j) && mod$ssq_b_j > 0
				}
			)
			# Keep a converged point estimate if the suitability check failed only on variance.
			if (isFALSE(attempt$fit_accepted) && !is.null(attempt$fit) && (!fit_has_finite_treatment_coefficient(attempt$fit) || isFALSE(attempt$fit$converged))) {
				private$cache_nonestimable_estimate("poisson_irls_fit_unusable")
				attempt["fit"] = list(NULL)
			}
			if (!is.null(attempt$fit)){
				private$best_X_colnames = setdiff(colnames(attempt$X), c("(Intercept)", "treatment"))
				private$cached_values$likelihood_test_context = list(
					X = attempt$X,
					j_treat = which(attempt$keep == 2L),
					full_neg_loglik = attempt$fit$neg_ll
				)
				# 2026-08-24 (marginal_estimand_report.md TODO-9): see the
				# non-hardened branch's identical comment above -- same stash,
				# using the (possibly column-reduced) attempt$X actually fit
				# against attempt$fit$b, so dimensions always agree. Only valid
				# when treatment (column 2 of build_design_matrix()'s output)
				# survived hardening's column reduction -- required_cols = 2L
				# above guarantees this.
				attempt$fit$X = attempt$X
				info_mat = attempt$fit$XtWX %||% attempt$fit$fisher_information
				attempt$fit$vcov = if (!is.null(info_mat)) tryCatch(solve(info_mat), error = function(e) NULL) else NULL
			} else {
				private$cached_values$likelihood_test_context = NULL
			}
			attempt$fit
		},
		# @description Design-conservative confidence interval for \eqn{\beta_T}
		#   using whichever test type is configured
		#   (\code{edi_call_testing_type(private)}: \code{"wald"}, \code{"score"},
		#   \code{"gradient"}, \code{"lik_ratio"}, or
		#   \code{"lik_ratio_bartlett_approx_design_conservative"}; the model-only
		#   \code{"lik_ratio_bartlett_approx"} is not combined); see
		#   \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}} for the
		#   union-with-jackknife-Wald combination rule.
		# @param alpha Significance level. Default 0.05.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(private$count_likelihood_missing_ci(alpha))
			switch(
				edi_call_testing_type(private),
				wald = private$compute_wald_confidence_interval_private(alpha = alpha),
				score = private$compute_score_confidence_interval_private(alpha = alpha),
				gradient = private$compute_gradient_confidence_interval_private(alpha = alpha),
				lik_ratio = private$compute_lik_ratio_confidence_interval_private(alpha = alpha),
				# v1.0.6-TODO-208: listed by get_supported_testing_types() but had no
				# branch here, so the CI came back NULL. Same public method a direct
				# call reaches; model-only since v1.0.6-TODO-225.
				lik_ratio_bartlett_approx = private$compute_lik_ratio_bartlett_approx_confidence_interval_private(alpha = alpha),
				# v1.0.6-TODO-225: what "lik_ratio_bartlett_approx" returned before 1.0.6.
				lik_ratio_bartlett_approx_design_conservative = private$design_conservative_ci(
					private$compute_lik_ratio_bartlett_approx_confidence_interval_private(alpha = alpha), alpha = alpha),
				stop("Unsupported testing_type: ", edi_call_testing_type(private))
			)
		},
		# @description Design-conservative two-sided p-value for \eqn{H_0: \beta_T =
		#   \code{delta}} using whichever test type is configured
		#   (\code{edi_call_testing_type(private)}); see
		#   \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}} for the
		#   max-with-jackknife-Wald combination rule.
		# @param delta Null treatment effect. Default 0.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			switch(
				edi_call_testing_type(private),
				wald = private$compute_wald_two_sided_pval_private(delta = delta),
				score = private$compute_score_two_sided_pval_private(delta = delta),
				gradient = private$compute_gradient_two_sided_pval_private(delta = delta),
				lik_ratio = private$compute_lik_ratio_two_sided_pval_private(delta = delta),
				# v1.0.6-TODO-208: see compute_asymp_confidence_interval().
				lik_ratio_bartlett_approx = private$compute_lik_ratio_bartlett_approx_two_sided_pval_private(delta = delta),
				# v1.0.6-TODO-225: see compute_asymp_confidence_interval().
				lik_ratio_bartlett_approx_design_conservative = private$design_conservative_pval(
					private$compute_lik_ratio_bartlett_approx_two_sided_pval_private(delta = delta), delta = delta),
				stop("Unsupported testing_type: ", edi_call_testing_type(private))
			)
		},
		# @description Wald confidence interval for \eqn{\beta_T} using the fitted
		#   Poisson model's Fisher-information-based standard error, unioned with
		#   the design-based jackknife-Wald interval; see
		#   \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}} for the
		#   combination rule and \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}
		#   for the underlying Wald contract.
		# @param alpha Significance level. Default 0.05.
		# @template return-asymp-confidence-interval
		compute_wald_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_confidence_interval")
			count_design_conservative_ci(private, alpha, private$compute_wald_confidence_interval_impl(alpha))
		},
		# @description Wald test of \eqn{H_0: \beta_T = \code{delta}} using the
		#   fitted Poisson model's Fisher-information-based standard error, taking
		#   the max with the design-based jackknife-Wald p-value; see
		#   \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}} for the
		#   combination rule.
		# @param delta Null treatment effect. Default 0.
		# @template return-asymp-two-sided-pval
		compute_wald_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_two_sided_pval")
			count_design_conservative_pval(private, delta, private$compute_wald_two_sided_pval_impl(delta))
		},
		# @description Score-test confidence interval for \eqn{\beta_T} (inverting
		#   the Poisson score test at each candidate null, no full re-fit needed at
		#   the observed information), unioned with the design-based jackknife-Wald
		#   interval; see \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}}
		#   for the combination rule. The score test uses the configured information
		#   preference (\code{"fisher"} by default, identical to the observed
		#   information for the canonical log link); Wald inference always uses
		#   the observed information.
		# @param alpha Significance level. Default 0.05.
		# @template return-asymp-confidence-interval
		compute_score_confidence_interval_private = function(alpha = 0.05){
			count_design_conservative_ci(private, alpha, private$compute_score_confidence_interval_impl(alpha))
		},
		# @description Score test of \eqn{H_0: \beta_T = \code{delta}}, taking the
		#   max with the design-based jackknife-Wald p-value; see
		#   \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}} for the
		#   combination rule.
		# @param delta Null treatment effect. Default 0.
		# @template return-asymp-two-sided-pval
		compute_score_two_sided_pval_private = function(delta = 0){
			count_design_conservative_pval(private, delta, private$compute_score_two_sided_pval_impl(delta))
		},
		# @description Likelihood-ratio-test confidence interval for \eqn{\beta_T}
		#   (test inversion, requiring a null refit at each candidate value),
		#   unioned with the design-based jackknife-Wald interval; see
		#   \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}} for the
		#   combination rule.
		# @param alpha Significance level. Default 0.05.
		# @template return-asymp-confidence-interval
		compute_lik_ratio_confidence_interval_private = function(alpha = 0.05){
			count_design_conservative_ci(private, alpha, private$compute_lik_ratio_confidence_interval_impl(alpha))
		},
		# @description Likelihood-ratio test of \eqn{H_0: \beta_T = \code{delta}},
		#   taking the max with the design-based jackknife-Wald p-value; see
		#   \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}} for the
		#   combination rule.
		# @param delta Null treatment effect. Default 0.
		# @template return-asymp-two-sided-pval
		compute_lik_ratio_two_sided_pval_private = function(delta = 0){
			count_design_conservative_pval(private, delta, private$compute_lik_ratio_two_sided_pval_impl(delta))
		},
		# @description Approximate (Monte-Carlo) Bartlett-corrected likelihood-ratio
		#   confidence interval: the model-only test, not unioned with the
		#   design-based jackknife-Wald interval (it was unioned
		#   before EDI 1.0.6). For the union use
		#   \code{set_testing_type("lik_ratio_bartlett_approx_design_conservative")}
		#   and \code{compute_asymp_confidence_interval()}.
		# @param alpha Significance level. Default 0.05.
		# @param B Number of Monte-Carlo replicates used for the Bartlett factor.
		# @template return-asymp-confidence-interval
		compute_lik_ratio_bartlett_approx_confidence_interval_private = function(alpha = 0.05, B = 99){
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(private$count_likelihood_missing_ci(alpha))
			edi_name_ci(private$compute_lik_ratio_bartlett_approx_confidence_interval_impl(alpha, B = B), alpha)
		},
		# @description Approximate (Monte-Carlo) Bartlett-corrected likelihood-ratio
		#   p-value: the model-only test, not combined with the design-based
		#   jackknife-Wald p-value. For the larger of the two use
		#   \code{set_testing_type("lik_ratio_bartlett_approx_design_conservative")}
		#   and \code{compute_asymp_two_sided_pval()}.
		# @param delta Null treatment effect. Default 0.
		# @param B Number of Monte-Carlo replicates used for the Bartlett factor.
		# @template return-asymp-two-sided-pval
		compute_lik_ratio_bartlett_approx_two_sided_pval_private = function(delta = 0, B = 99){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			private$compute_lik_ratio_bartlett_approx_two_sided_pval_impl(delta, B = B)
		},
		# @description Best-available Bartlett-corrected likelihood-ratio confidence
		#   interval (the approximate correction for this class): model-only, like
		#   \code{compute_lik_ratio_bartlett_approx_confidence_interval()}
		#  .
		# @param alpha Significance level. Default 0.05.
		# @param B Number of Monte-Carlo replicates when the approximate correction is used.
		# @template return-asymp-confidence-interval
		compute_lik_ratio_bartlett_confidence_interval_private = function(alpha = 0.05, B = 99){
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(private$count_likelihood_missing_ci(alpha))
			private$compute_lik_ratio_bartlett_confidence_interval_impl(alpha, B = B, B_missing = missing(B))
		},
		# @description Best-available Bartlett-corrected likelihood-ratio p-value:
		#   model-only, like \code{compute_lik_ratio_bartlett_approx_two_sided_pval()}
		#  .
		# @param delta Null treatment effect. Default 0.
		# @param B Number of Monte-Carlo replicates when the approximate correction is used.
		# @template return-asymp-two-sided-pval
		compute_lik_ratio_bartlett_two_sided_pval_private = function(delta = 0, B = 99){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			private$compute_lik_ratio_bartlett_two_sided_pval_impl(delta, B = B, B_missing = missing(B))
		},
		# @description Gradient-test confidence interval for \eqn{\beta_T} (a
		#   score-test variant using the observed rather than expected
		#   information), unioned with the design-based jackknife-Wald interval;
		#   see \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}} for
		#   the combination rule.
		# @param alpha Significance level. Default 0.05.
		# @template return-asymp-confidence-interval
		compute_gradient_confidence_interval_private = function(alpha = 0.05){
			count_design_conservative_ci(private, alpha, private$compute_gradient_confidence_interval_impl(alpha))
		},
		# @description Gradient test of \eqn{H_0: \beta_T = \code{delta}}, taking
		#   the max with the design-based jackknife-Wald p-value; see
		#   \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}} for the
		#   combination rule.
		# @param delta Null treatment effect. Default 0.
		# @template return-asymp-two-sided-pval
		compute_gradient_two_sided_pval_private = function(delta = 0){
			count_design_conservative_pval(private, delta, private$compute_gradient_two_sided_pval_impl(delta))
		},
		# @description Parametric-likelihood-bootstrap-calibrated likelihood-ratio
		#   test of \eqn{H_0: \beta_T = \code{delta}} (simulating new Poisson
		#   responses from the null-constrained fit to calibrate the LR statistic's
		#   null distribution), taking the max with the design-based jackknife-Wald
		#   p-value; see \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}}
		#   for the combination rule.
		# @param delta Null treatment effect. Default 0.
		# @param B Number of bootstrap replicates. Default 199. The smallest
		#   attainable bootstrap p-value is \eqn{2 / (B + 1)}.
		# @param show_progress Whether to show progress.
		# @param min_number_usable_samples Minimum usable bootstrap samples.
		# @param max_attempts_per_replicate Maximum attempts per replicate.
		# @template return-asymp-two-sided-pval
		compute_lik_ratio_bootstrap_two_sided_pval_private = function(delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L){
			edi_estimate_type_gate(self, private, "likelihood", "compute_lik_ratio_bootstrap_two_sided_pval")
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			# Hold the model p-value's NA warning (v1.0.6-TODO-148): it is shown only when the
			# design-based fallback is NA too.
			held = edi_hold_procedure_na_warnings(private$param_boot_compute_lik_ratio_bootstrap_two_sided_pval(
				delta = delta,
				B = B,
				show_progress = show_progress,
				min_number_usable_samples = min_number_usable_samples,
				max_attempts_per_replicate = max_attempts_per_replicate
			))
			p = private$design_conservative_pval(held$value, delta = delta)
			if (!is.finite(p)) edi_resignal_warnings(held$warnings)
			p
		},
		# @description Parametric-likelihood-bootstrap-calibrated likelihood-ratio
		#   confidence interval for \eqn{\beta_T} (test inversion using the
		#   bootstrap-calibrated null distribution), unioned with the design-based
		#   jackknife-Wald interval; see
		#   \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}} for the
		#   combination rule.
		# @param alpha Significance level. Default 0.05.
		# @param B Number of bootstrap replicates. Default 199. The smallest
		#   attainable bootstrap p-value is \eqn{2 / (B + 1)}, so \code{B} must be
		#   at least \eqn{2/\alpha - 1} (39 for \code{alpha = 0.05}); smaller
		#   values error.
		# @param show_progress Whether to show progress.
		# @param min_number_usable_samples Minimum usable bootstrap samples.
		# @param max_attempts_per_replicate Maximum attempts per replicate.
		# @param root_tolerance Root tolerance.
		# @param max_root_iterations Maximum root iterations.
		# @template return-asymp-confidence-interval
		compute_lik_ratio_bootstrap_confidence_interval_private = function(alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L, root_tolerance = NULL, max_root_iterations = 8L){
			edi_estimate_type_gate(self, private, "likelihood", "compute_lik_ratio_bootstrap_confidence_interval")
			# B too small for alpha errors up front (v1.0.6-TODO-151), before the design-based fallback.
			edi_assert_lik_ratio_bootstrap_ci_B(B, alpha)
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(private$count_likelihood_missing_ci(alpha))
			# Hold the model interval's NA warning (v1.0.6-TODO-148): it is shown only when the
			# design-based fallback leaves the interval NA too.
			held = edi_hold_procedure_na_warnings(private$param_boot_compute_lik_ratio_bootstrap_confidence_interval(
				alpha = alpha,
				B = B,
				show_progress = show_progress,
				min_number_usable_samples = min_number_usable_samples,
				max_attempts_per_replicate = max_attempts_per_replicate,
				root_tolerance = root_tolerance,
				max_root_iterations = max_root_iterations
			))
			ci = private$design_conservative_ci(held$value, alpha = alpha)
			if (!all(is.finite(ci))) edi_resignal_warnings(held$warnings)
			ci
		}
	)
)

fit_has_finite_treatment_coefficient = function(mod) {
	j_treat = mod$j_treat
	length(j_treat) == 1L && isTRUE(j_treat >= 1L && j_treat <= length(mod$b)) && is.finite(mod$b[j_treat])
}

count_design_conservative_ci = function(private, alpha, model_result) {
	if (should_run_asserts()) {
		assert_open_unit_interval(alpha)
	}
	if (private$mark_count_likelihood_block_asymp_nonestimable()) return(private$count_likelihood_missing_ci(alpha))
	force(model_result)
	private$design_conservative_ci(model_result, alpha = alpha)
}

count_design_conservative_pval = function(private, delta, model_result) {
	if (should_run_asserts()) {
		assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
	}
	if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
	force(model_result)
	private$design_conservative_pval(model_result, delta = delta)
}
