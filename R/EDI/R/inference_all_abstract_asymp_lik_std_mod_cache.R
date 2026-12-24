#' GLM and Kaplan-Meier Inference
#'
#' Abstract class providing MLE/KM-based inference methods for GLM and survival models.
#'
#' @keywords internal
StandardModelCacheSource = list(
	public = list(
		#' @description Computes the treatment estimate using the underlying model.
		#' @param estimate_only If TRUE, skip variance component calculations.
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		supports_likelihood_tests = function(){
			TRUE
		},
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		generate_mod = function(estimate_only = FALSE) stop(class(self)[1], " must implement generate_mod()"),
		create_bootstrap_worker_state = function(){
			private$create_design_backed_bootstrap_worker_state()
		},
		load_bootstrap_sample_into_worker = function(worker_state, indices){
			private$load_bootstrap_sample_into_design_backed_worker(worker_state, indices)
		},
		# v1.0.6-TODO-164: a ratio estimand's degenerate subsampling / m-out-of-n draw is NaN
		# (unusable); a no-op for every other class and operation.
		compute_bootstrap_worker_estimate = function(worker_state){
			edi_mark_degenerate_resampling_worker_draw(self, private,
				private$compute_bootstrap_worker_estimate_via_compute_treatment_estimate(worker_state), worker_state)
		},
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			if (identical(private$cached_values$nonestimable_reason, "ordinal_cumulative_separation")) return(NA_real_)
			if (isTRUE(private$supports_information_preference())) {
				se = private$compute_standard_error_from_information_matrix()
				if (is.finite(se)) return(se)
			}
			private$cached_values$s_beta_hat_T
		},
		get_degrees_of_freedom = function(){
			private$shared(estimate_only = FALSE)
			private$cached_values$df
		},
		compute_score_two_sided_pval_impl = function(delta){
			private$compute_likelihood_test_two_sided_pval(delta = delta, testing_type = "score")
		},
		compute_gradient_two_sided_pval_impl = function(delta){
			private$compute_likelihood_test_two_sided_pval(delta = delta, testing_type = "gradient")
		},
		compute_lik_ratio_two_sided_pval_impl = function(delta){
			private$compute_likelihood_test_two_sided_pval(delta = delta, testing_type = "lik_ratio")
		},
		get_likelihood_test_spec = function(){
			NULL
		},
		make_warm_fit_null_wrapper = function(spec, cache_key){
			last_start = NULL
			last_delta = NULL
			# CI inversion probes null effects in a non-sequential order; reusing a
			# nonlinear optimizer's previous solution can make p(delta) path-dependent.
			ci_inversion = grepl("_ci$", as.character(cache_key)[1L])
			fit_null_formals = tryCatch(names(formals(spec$fit_null)), error = function(e) character())
			accepts_start = "start" %in% fit_null_formals
			function(delta){
				warm_enabled = isTRUE(private$null_fit_warm_start_enabled) && !ci_inversion
				cache_state = if (warm_enabled) private$get_likelihood_null_warm_state(cache_key) else NULL
				start = if (warm_enabled) last_start else NULL
				if (warm_enabled && is.null(start) && !is.null(cache_state)) start = cache_state$start
				# TODO-177 (2026-11-07): a failed warm-started refit is retried
				# from start = NULL (as a fresh object), and a failed refit
				# (NULL / converged = FALSE) never overwrites the stored start.
				# Before, a failure stored as.numeric(NULL$b) = numeric(0), which
				# `start %||% ...` passed on, so every later refit failed too.
				fit = edi_fit_null_with_warm_retry(private, spec, cache_key, delta, start, accepts_start)
				extract_start = spec$extract_start %||% function(fit_obj) NULL
				last_delta <<- delta
				if (warm_enabled && accepts_start && edi_null_refit_usable(fit)) {
					new_start = tryCatch(extract_start(fit), error = function(e) NULL)
					if (!edi_warm_start_usable(new_start)) new_start = NULL
					last_start <<- new_start
					private$set_likelihood_null_warm_state(cache_key, delta = delta, start = new_start)
				}
				fit
			}
		},
		compute_likelihood_test_two_sided_pval = function(delta, testing_type, bartlett_B = NULL){
			standard_model_likelihood_test_pval(self, private, delta, testing_type, bartlett_B)
		},
		shared = function(estimate_only = FALSE){
			standard_model_cache_shared(private, estimate_only, self = self)
		},
		# Helper for subclasses to extract the policy-driven warm start arguments for C++ calls.
			get_backend_warm_start_args = function(expected_length, expected_fisher_dim = expected_length) {
				private$get_optimal_warm_start_config(expected_length, expected_fisher_dim)
			},
		# @description Computes an asymptotic confidence interval using the configured test.
		#   Wald inference always uses the observed information; the
		#   information preference (the call's \code{information} argument) applies to
		#   score tests and score confidence intervals only.
		# @param alpha Significance level; the interval has confidence level 1 - \code{alpha}. Default 0.05.
		# @return A confidence interval.
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (should_run_asserts()) assert_open_unit_interval(alpha)
			if (edi_call_testing_type(private) == "wald") {
				private$shared(estimate_only = FALSE)
				if (is.finite(private$cached_values$s_beta_hat_T %||% NA_real_)) {
					return(private$compute_z_or_t_ci_from_s_and_df(alpha))
				}
			}
			# 2026-08-20 (fix_inference_hierarchy.md "Base Deletion" / per-class
			# migration ladders): was `super$compute_asymp_confidence_interval_private(alpha)`,
			# which relied on classic R6 inheritance reaching InferenceAsympLik's
			# real switch-by-testing_type dispatch (the deep ladder this class used
			# to sit on top of). Composed classes have no such `super$` chain --
			# `inherit = Inference` for every migrated class, whose own stub always
			# throws "Asymptotic inference is not implemented" -- so this silently
			# broke every non-wald testing_type CI for every class composing this
			# component (found migrating InferenceIncidLogRegr; confirmed the same
			# live bug pre-existed on already-migrated InferenceOrdinalPropOddsRegr).
			# Replaced with the same dispatch InferenceAsympLik's own public method
			# implements (LikelihoodTests component, still transitively composed by
			# every consumer of this component), called directly rather than via a
			# broken inheritance link.
			edi_likelihood_asymp_ci(private, alpha, private$compute_wald_confidence_interval_impl(alpha), unsupported = NULL)
		},
		# @description Computes an asymptotic two-sided p-value using the configured test.
		#   Wald inference always uses the observed information; the
		#   information preference (the call's \code{information} argument) applies to
		#   score tests and score confidence intervals only.
		# @param delta Null treatment effect to test against. Default 0.
		# @return The asymptotic p-value.
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (edi_call_testing_type(private) == "wald") {
				private$shared(estimate_only = FALSE)
				if (is.finite(private$cached_values$s_beta_hat_T %||% NA_real_)) {
					return(private$compute_z_or_t_two_sided_pval_from_s_and_df(delta))
				}
			}
			# See compute_asymp_confidence_interval()'s comment above -- same fix,
			# same reason.
			edi_likelihood_asymp_pval(private, delta, private$compute_wald_two_sided_pval_impl(delta), unsupported = NULL)
		}
	)
)

# Retained legacy ladder generators (fix_inference_hierarchy.md "Base Deletion"
# / "Static Cleanup", 2026-08-23): mounted directly from the canonical
# StandardModelCacheSource above (no more hoisted intermediate list objects).
# Kept only as the `inherit =` target of the in-file legacy R6 definitions that
# serve as component sources for the ordinal cumulative-link classes and of the
# migration golden tests' legacy generators; zero concrete registered classes
# descend from them (enforced by test-inference-class-registry.R).
InferenceAsympLikStdModCache = R6::R6Class("InferenceAsympLikStdModCache",
		lock_objects = FALSE,
		inherit = InferenceParamBootstrap,
	public = StandardModelCacheSource$public,
	private = c(StandardModelCacheSource$private, list(
		is_a_asymp_lik_std_mod_cache = function() TRUE
	))
)

#' GLM and Kaplan-Meier Inference Without Parametric LR Bootstrap
#'
#' Abstract class parallel to \code{InferenceAsympLikStdModCache} that retains
#' the same asymptotic and likelihood-test behavior while not exposing the
#' parametric LR bootstrap API.
#'
#' @keywords internal
#' @noRd
InferenceAsympLikStdModCacheNoParamBootstrap = R6::R6Class("InferenceAsympLikStdModCacheNoParamBootstrap",
	lock_objects = FALSE,
	inherit = InferenceAsympLik,
	public = StandardModelCacheSource$public,
	private = c(StandardModelCacheSource$private, list(
		is_a_asymp_lik_std_mod_cache_no_param_bootstrap = function() TRUE
	))
)

# v1.0.7-TODO-145: the full-data treatment estimate is not estimable. One
# classed warning (edi_nonestimable_estimate_warning, also an
# edi_procedure_na_warning; v1.0.6-TODO-191 convention) naming the reason, so
# the NA estimate is never silent. DECISION-v1.0.7-TODO-234 (a): on every public
# call that reaches it, once per call (edi_warn_procedure_na()), with no
# per-object flag. Silent inside resampling, and a no-op when self is NULL.
#' @keywords internal
#' @noRd
edi_warn_nonestimable_estimate_once = function(self, private, reason = NULL, detail = NULL) {
	if (is.null(self)) return(invisible(FALSE))
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	# A class-specific warning that already explained this NA estimate in this call (e.g. CoxPH's,
	# naming the diverged column) marks this key; the generic one would only repeat it.
	if (!edi_na_warning_first_in_call(self, "edi_nonestimable_estimate_warning|explained")) return(invisible(FALSE))
	reason = as.character(reason %||% private$cached_values$nonestimable_reason %||% "not_estimable")[1L]
	warning_class = "edi_nonestimable_estimate_warning"
	if (identical(reason, "stereotype_treatment_only_fit_not_identified")) {
		warning_class = c("edi_estimate_unavailable_warning", warning_class)
	}
	warned = edi_warn_procedure_na(self, private, procedure = "estimate", reason = reason,
		detail = detail %||% edi_nonestimable_estimate_detail(reason),
		warning_class = warning_class)
	invisible(warned)
}

# The cache-hit half of DECISION-v1.0.7-TODO-234 (a) for classes with their own shared(): warns when
# the cached estimate is a recorded non-estimable NA (a no-op otherwise, and once per public call).
#' @keywords internal
#' @noRd
edi_warn_cached_nonestimable_estimate = function(self, private) {
	if (!is.finite(private$cached_values$beta_hat_T %||% NA_real_) && isTRUE(private$cached_values$nonestimable)) {
		edi_warn_nonestimable_estimate_once(self, private)
	}
	invisible(NULL)
}

# Caches the NA estimate with its reason (cache_nonestimable_estimate()) and
# warns (edi_warn_nonestimable_estimate_once(), once per call).
#' @keywords internal
#' @noRd
edi_cache_nonestimable_estimate_and_warn = function(self, private, reason, detail = NULL) {
	private$cache_nonestimable_estimate(reason)
	edi_warn_nonestimable_estimate_once(self, private, reason, detail)
	invisible(NULL)
}

# Advice for the warning above, keyed on the reason.
#' @keywords internal
#' @noRd
edi_nonestimable_estimate_detail = function(reason) {
	reason = as.character(reason)[1L]
	if (identical(reason, "stereotype_treatment_only_fit_not_identified")) {
		return(paste0("With three or more outcome categories, treatment alone leaves the stereotype ",
			"loadings unidentified under the null. Include a usable covariate or choose another ordinal model."))
	}
	if (identical(reason, "zip_only_binary_counts")) {
		return(paste0("Every observed count is 0 or 1. The count rate and structural-zero probability ",
			"cannot be estimated separately on these data. Consider an incidence model for the probability of a positive count."))
	}
	if (identical(reason, "log_binomial_arm_without_events")) {
		return(paste0("A treatment arm has no events, so the maximum likelihood estimate of the log risk ratio is ",
			"infinite. Use an exact test and interval (InferenceIncidExactFisher) or a risk difference ",
			"(e.g. InferenceIncidNewcombeRiskDiff) instead."))
	}
	if (grepl("^kk_clogit_combined_extreme_treatment_coefficient|^joint_likelihood_extreme_treatment_coefficient", reason)) {
		return(paste0("The treatment log odds ratio diverges, as when the treated (or control) subjects have no ",
			"events; its maximum likelihood estimate is not finite. Use an exact test (InferenceIncidExactZhang or ",
			"InferenceIncidExactFisher) or a risk difference (InferenceIncidKKNewcombeRiskDiff) instead."))
	}
	if (reason %in% c("kk_weibull_frailty_extreme_treatment_coefficient", "kk_glmm_extreme_treatment_coefficient",
			"kk_clmm_extreme_treatment_coefficient", "dep_cens_extreme_treatment_coefficient")) { # v1.0.7-TODO-287
		return(paste0("The treatment separates the responses (for example, no events in one arm, or every treated subject in a ",
			"higher category than every control), so the likelihood keeps rising as the treatment coefficient grows and has no ",
			"maximum. Use a randomization test (compute_pval(procedure = edi_randomization(statistic = \"score\"))) or a rank test."))
	}
	if (identical(reason, "ordinal_kk_gee_association_infinite")) {
		return(paste0("Within the matched pairs the two responses are perfectly ordered (for example, one member of ",
			"every pair is in the top category), so the local odds ratio of the GEE's working association is ",
			"infinite and the model cannot be fitted. Merge sparse categories, or use another ordinal class ",
			"(e.g. InferenceOrdinalKKGLMM)."))
	}
	if (identical(reason, "ordinal_single_category")) {
		return("Every subject is in the same response category, so there is no treatment contrast to estimate.")
	}
	"Inference built on this estimate (standard error, confidence interval, p-value) is NA as well."
}

# The shared() model-cache state machine of StandardModelCacheSource, also used
# by InferenceIncidRiskDiff, which cannot compose the StandardModelCache
# component (v1.0.7-TODO-54, code-duplication audit dup-fb4cd2ec3279). Fits
# private$generate_mod() once, caches the estimate / SE / df and the warm start,
# and records the non-estimable reason.
#' @keywords internal
#' @noRd
# self (optional) lets a non-estimable estimate warn (v1.0.7-TODO-145); callers
# that pass none keep their old silent NA.
standard_model_cache_shared = function(private, estimate_only = FALSE, self = NULL){
	has_cached_se = !is.null(private$cached_values$s_beta_hat_T) &&
		length(private$cached_values$s_beta_hat_T) == 1L &&
		isTRUE(is.finite(private$cached_values$s_beta_hat_T))
	if ((estimate_only && !is.null(private$cached_values$beta_hat_T)) ||
			(!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) ||
			isTRUE(!is.null(private$cached_values$beta_hat_T) && (estimate_only || has_cached_se))) {
		# DECISION-v1.0.7-TODO-234 (a): a cached non-estimable fit warned when it was fitted; a later public
		# call that hands back the same cached NA says why again (once per call, silent inside resampling).
		if (!is.null(self) && !is.finite(private$cached_values$beta_hat_T %||% NA_real_) && isTRUE(private$cached_values$nonestimable)) {
			edi_warn_nonestimable_estimate_once(self, private)
		}
		return(invisible(NULL))
	}
	
	# Abstract function implemented by daughter classes.
	# Should return a list with 'b' (coeff vector), 'params' (full vector if diff from b),
	# 'fisher_information' (Hessian matrix), and either 'ssq_b_2' or 'ssq_b_j'
	# for the treatment-effect variance.
	# A class may name a more specific reason for a NULL fit in
	# generate_mod_nonestimable_reason; clear any value left by an earlier fit.
	private$cached_values$generate_mod_nonestimable_reason = NULL
	model_output = private$generate_mod(estimate_only = estimate_only)

	private$cached_mod = model_output
	if (is.null(model_output)) {
		private$cache_nonestimable_estimate(private$cached_values$generate_mod_nonestimable_reason %||% "model_fit_unavailable")
		private$cached_values$df = NA_real_
		edi_warn_nonestimable_estimate_once(self, private) # v1.0.7-TODO-145
		return(invisible(NULL))
	}
	beta_hat_T = as.numeric(model_output$beta_hat_T %||% model_output$b[2])[1L]
	if (!is.finite(beta_hat_T)) {
		private$cache_nonestimable_estimate("model_treatment_estimate_unavailable")
		private$cached_values$df = NA_real_
		edi_warn_nonestimable_estimate_once(self, private) # v1.0.7-TODO-145
		return(invisible(NULL))
	}
	private$cached_values$beta_hat_T = beta_hat_T
	
	if (!is.null(model_output$b)) {
		private$set_fit_warm_start(
			as.numeric(model_output$params %||% model_output$b),
			type = if (!is.null(model_output$params)) "params" else "beta",
			fisher = model_output$fisher_information %||% model_output$XtWX,
			weights = model_output$w %||% model_output$mu,
			force_pd = TRUE
		)
	}
	if (estimate_only) return(invisible(NULL))
	ssq = model_output$ssq_b_2 %||% model_output$ssq_b_j
	ssq = if (length(ssq) >= 1L) as.numeric(ssq)[1L] else NA_real_
	private$cached_values$df = model_output$df %||% NA_real_
	if (is.finite(ssq) && ssq > 0) {
		private$cached_values$s_beta_hat_T = sqrt(ssq)
		private$clear_nonestimable_state()
	} else {
		# A fit may name why its SE is NA (e.g. CoxPH icenReg, DECISION-v1.0.7-TODO-240b).
		private$cache_nonestimable_se(model_output$se_na_reason %||% "model_standard_error_unavailable")
	}
}

standard_model_likelihood_test_pval = function(self, private, delta, testing_type, bartlett_B, check_support = TRUE) {
	edi_warn_cluster_independence_once(self, private, "likelihood")
	spec = private$get_likelihood_test_spec()
	if (is.null(spec)) {
		if (check_support && !isTRUE(private$supports_likelihood_tests())) {
			stop(class(self)[1], " does not expose a likelihood-test specification.", call. = FALSE)
		}
		edi_warn_lik_test_unavailable_once(self, private, testing_type, delta, reason = "get_likelihood_test_spec() returned NULL (the model fit exposes no likelihood specification)")
		if (!isTRUE(self$is_nonestimable())) {
			edi_record_procedure_failure(self, private, "likelihood_test_spec_unavailable", stage = "estimate", procedure = edi_lik_test_procedure(testing_type)) # TODO-116 (2026-10-22): spec missing with a valid Wald fit is a lik-test failure
		}
		return(NA_real_)
	}
	p_value = private$get_memoized_likelihood_test_pval(
		delta = delta,
		testing_type = testing_type,
		spec = spec,
		warm_cache_key = paste0("likelihood_test:", testing_type),
		bartlett_B = bartlett_B,
		robust_na_fallback = TRUE # v1.1.0-TODO-294 plan TODO-25
	)
	if (!is.finite(p_value)) edi_warn_lik_test_unavailable_once(self, private, testing_type, delta)
	if (!is.finite(p_value) && !isTRUE(self$is_nonestimable("estimate"))) {
		edi_record_procedure_failure(self, private, paste0(testing_type, "_test_unavailable"), stage = "se") # TODO-116 (2026-10-22): keeps the Wald state
	}
	p_value
}
