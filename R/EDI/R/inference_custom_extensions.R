#' Internal base for user-defined asymptotic inference extensions
#'
#' \code{InferenceCustomAsymp} is intentionally not exported. Extension packages
#' may retrieve it with \code{getFromNamespace("InferenceCustomAsymp", "EDI")}
#' while this API is experimental.
#'
#' Subclasses implement a public \code{fit(estimate_only = FALSE)} method and
#' return a named list with the custom-fit result contract:
#' \describe{
#'   \item{\code{estimate}}{Required numeric scalar treatment-effect estimate.}
#'   \item{\code{se}}{Optional numeric scalar standard error. Required for Wald
#'     confidence intervals and asymptotic p-values unless \code{estimate_only}
#'     is \code{TRUE}.}
#'   \item{\code{df}}{Optional numeric scalar degrees of freedom. Use
#'     \code{NA_real_} for z inference.}
#'   \item{\code{model}}{Optional fitted model object retained for
#'     \code{get_mod()} and \code{get_summary()}.}
#'   \item{\code{nonestimable_reason}}{Optional character scalar. When supplied
#'     with a non-finite estimate or standard error, EDI records the result as
#'     explicitly non-estimable.}
#' }
#'
#' Subclasses should use public accessors such as \code{get_analysis_data()},
#' \code{get_response()}, \code{get_treatment()}, and \code{get_covariates()}
#' rather than EDI private fields.
#'
#' @keywords internal
InferenceCustomAsymp = define_inference_class(
	classname = "InferenceCustomAsymp",
	inherit = Inference,
	components = c("Jackknife", "Wald", "RandomizationCI"),
	public = list(
		#' @description Calls the user-defined fit callback for this custom inference path; see
		#'   \code{\link[EDI:InferenceCustomAsymp]{InferenceCustomAsymp}}.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @return A list with fit results.
		fit = function(estimate_only = FALSE){
			stop("Custom inference subclasses must implement public$fit(estimate_only = FALSE).")
		},
		#' @description Compute the treatment-effect estimate by delegating to the
		#'   user-supplied custom estimator. See
		#'   \code{\link[EDI:InferenceCustomRand]{InferenceCustomRand}},
		#'   \code{\link[EDI:InferenceCustomAsymp]{InferenceCustomAsymp}}, and
		#'   \code{\link[EDI:InferenceCustomBoot]{InferenceCustomBoot}} for related
		#'   extension classes.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @return The treatment estimate.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$run_custom_fit(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		#' @description Compute asymptotic confidence interval.
		#' @param alpha Significance level.
		#' @return Confidence interval.
		compute_asymp_confidence_interval = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			private$run_custom_fit(estimate_only = FALSE)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		#' @description Compute asymptotic p-value.
		#' @param delta Null treatment effect.
		#' @return P-value.
		compute_asymp_two_sided_pval = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			private$run_custom_fit(estimate_only = FALSE)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		},
		# @description Computes a randomization two-sided p-value. Delegates to
		#   the `RandomizationCI`-provided dispatch (Zhang incidence support,
		#   type/args_for_type) since this class composes both
		#   `RandomizationTest` and `RandomizationCI`, and the two provide
		#   conflicting `compute_rand_two_sided_pval` implementations.
		compute_rand_two_sided_pval = InferenceRandCI$public_methods$compute_rand_two_sided_pval
	),
	private = list(
		is_a_custom_asymp = function() TRUE,
		run_custom_fit = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			result = self$fit(estimate_only = estimate_only)
			private$cache_custom_fit_result(result, estimate_only = estimate_only)
		},
		cache_custom_fit_result = function(result, estimate_only = FALSE){
			if (!is.list(result)) {
				stop("Custom inference fit() must return a named list.", call. = FALSE)
			}
			if (is.null(result$estimate) || length(result$estimate) != 1L) {
				stop("Custom inference fit() result must include numeric scalar 'estimate'.", call. = FALSE)
			}
			estimate = as.numeric(result$estimate)[1L]
			reason = result$nonestimable_reason
			if (!is.null(reason)) reason = as.character(reason)[1L]
			private$cached_values$beta_hat_T = estimate
			private$cached_mod = result$model
			if (!is.finite(estimate)) {
				private$cache_nonestimable_estimate(if (is.null(reason)) "custom_estimate_unavailable" else reason)
				return(invisible(NULL))
			}
			if (isTRUE(estimate_only)) {
				return(invisible(NULL))
			}
			se = if (is.null(result$se)) NA_real_ else as.numeric(result$se)[1L]
			df = if (is.null(result$df)) NA_real_ else as.numeric(result$df)[1L]
			private$cached_values$s_beta_hat_T = se
			private$cached_values$df = df
			if (!is.finite(se) || se <= 0) {
				private$cache_nonestimable_se(if (is.null(reason)) "custom_standard_error_unavailable" else reason)
			}
			invisible(NULL)
		},
		get_standard_error = function(){
			private$run_custom_fit(estimate_only = FALSE)
			private$cached_values$s_beta_hat_T
		},
		get_degrees_of_freedom = function(){
			private$run_custom_fit(estimate_only = FALSE)
			private$cached_values$df
		},
		# v1.0.5 TODO-97 (2026-10-22): before the component dependency rewrite
		# this class listed NonparametricBootstrap after Wald, so the
		# NonparametricBootstrap defaults of these four reusable-worker hooks
		# beat Wald's design-backed overrides: a user fit() is never run on a
		# reused design-backed worker. Wald now depends on NonparametricBootstrap
		# and therefore always composes after it, so the same defaults are
		# restated here (bodies identical to NonparametricBootstrap /
		# ResamplingCore) to keep that behavior unchanged.
		supports_reusable_bootstrap_worker = function(){
			FALSE
		},
		create_bootstrap_worker_state = function(){
			NULL
		},
		load_bootstrap_sample_into_worker = function(worker_state, indices){
			stop("Reusable bootstrap workers are not implemented for this class.")
		},
		compute_bootstrap_worker_estimate = function(worker_state){
			stop("Reusable bootstrap workers are not implemented for this class.")
		}
	),
	overrides = list(
		public = c(
			"compute_estimate", "compute_asymp_confidence_interval",
			"compute_asymp_two_sided_pval", "compute_rand_two_sided_pval"
		),
		private = c(
			"get_standard_error", "get_degrees_of_freedom",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate"
		)
	),
	metadata = list(likelihood_tier = "none")
)

#' @R6method InferenceCustomAsymp$compute_rand_two_sided_pval
#' @description Computes a randomization two-sided p-value. Delegates to
#'   the `RandomizationCI`-provided dispatch (Zhang incidence support,
#'   type/args_for_type) since `NonparametricBootstrap` pulls in both
#'   `RandomizationTest` and `RandomizationCI`, and the two provide
#'   conflicting `compute_rand_two_sided_pval` implementations.
#' @template randci-compute-rand-two-sided-pval-params
#' @return A two-sided p-value (a single-tail p-value when \code{alternative} is not \code{"two.sided"}).
NULL

#' Internal base for user-defined randomization inference extensions
#'
#' This class uses the same \code{fit()} result contract as
#' \code{InferenceCustomAsymp}, but only promises estimate/randomization/
#' randomization-CI behavior.
#'
#' @keywords internal
InferenceCustomRand = define_inference_class(
	classname = "InferenceCustomRand",
	inherit = Inference,
	components = "RandomizationCI",
	public = list(
		#' @description Calls the user-defined fit callback for this custom inference path; see
		#'   \code{\link[EDI:InferenceCustomAsymp]{InferenceCustomAsymp}}.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @return A list with fit results.
		fit = function(estimate_only = FALSE){
			stop("Custom inference subclasses must implement public$fit(estimate_only = FALSE).")
		},
		#' @description Compute the treatment-effect estimate by delegating to the
		#'   user-supplied custom estimator (the \code{$fit()} callback). See
		#'   \code{\link[EDI:InferenceRand]{InferenceRand}}.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @return The treatment estimate.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(private$cached_values$beta_hat_T)
			result = self$fit(estimate_only = estimate_only)
			if (!is.list(result) || is.null(result$estimate) || length(result$estimate) != 1L) {
				stop("Custom inference fit() result must include numeric scalar 'estimate'.", call. = FALSE)
			}
			private$cached_values$beta_hat_T = as.numeric(result$estimate)[1L]
			private$cached_mod = result$model
			if (!is.finite(private$cached_values$beta_hat_T)) {
				reason = if (is.null(result$nonestimable_reason)) "custom_estimate_unavailable" else as.character(result$nonestimable_reason)[1L]
				private$cache_nonestimable_estimate(reason)
			}
			private$cached_values$beta_hat_T
		},
		# @description Computes a randomization two-sided p-value. Delegates to
		#   the `RandomizationCI`-provided dispatch (Zhang incidence support,
		#   type/args_for_type) since `RandomizationCI` pulls in `RandomizationTest`,
		#   and the two provide conflicting `compute_rand_two_sided_pval`
		#   implementations -- the same conflict `InferenceCustomAsymp` and
		#   `InferenceCustomBoot` resolve the same way.
		compute_rand_two_sided_pval = InferenceRandCI$public_methods$compute_rand_two_sided_pval
	),
	private = list(
		is_a_custom_rand = function() TRUE
	),
	overrides = list(
		public = "compute_rand_two_sided_pval"
	),
	metadata = list(likelihood_tier = "none")
)

#' @R6method InferenceCustomRand$compute_rand_two_sided_pval
#' @description Computes a randomization two-sided p-value. Delegates to
#'   the `RandomizationCI`-provided dispatch (Zhang incidence support,
#'   type/args_for_type) since `RandomizationCI` pulls in `RandomizationTest`,
#'   and the two provide conflicting `compute_rand_two_sided_pval`
#'   implementations -- the same conflict `InferenceCustomAsymp` and
#'   `InferenceCustomBoot` resolve the same way.
#' @template randci-compute-rand-two-sided-pval-params
#' @return A two-sided p-value (a single-tail p-value when \code{alternative} is not \code{"two.sided"}).
NULL

#' Internal base for user-defined bootstrap inference extensions
#'
#' This class uses the same \code{fit()} result contract as
#' \code{InferenceCustomAsymp}, but only promises estimate/bootstrap behavior.
#'
#' @keywords internal
InferenceCustomBoot = define_inference_class(
	classname = "InferenceCustomBoot",
	inherit = Inference,
	components = c("RandomizationCI", "NonparametricBootstrap"),
	public = list(
		#' @description Calls the user-defined fit callback for this custom inference path; see
		#'   \code{\link[EDI:InferenceCustomAsymp]{InferenceCustomAsymp}}.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @return A list with fit results.
		fit = function(estimate_only = FALSE){
			stop("Custom inference subclasses must implement public$fit(estimate_only = FALSE).")
		},
		#' @description Compute the treatment-effect estimate by delegating to the
		#'   user-supplied custom estimator (the \code{$fit()} callback). See
		#'   \code{\link[EDI:InferenceCustomBoot]{InferenceCustomBoot}} and
		#'   \code{\link[EDI:InferenceNonParamBootstrap]{InferenceNonParamBootstrap}}.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @return The treatment estimate.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(private$cached_values$beta_hat_T)
			result = self$fit(estimate_only = estimate_only)
			if (!is.list(result) || is.null(result$estimate) || length(result$estimate) != 1L) {
				stop("Custom inference fit() result must include numeric scalar 'estimate'.", call. = FALSE)
			}
			private$cached_values$beta_hat_T = as.numeric(result$estimate)[1L]
			private$cached_mod = result$model
			if (!is.finite(private$cached_values$beta_hat_T)) {
				reason = if (is.null(result$nonestimable_reason)) "custom_estimate_unavailable" else as.character(result$nonestimable_reason)[1L]
				private$cache_nonestimable_estimate(reason)
			}
			private$cached_values$beta_hat_T
		},
		# @description Computes a randomization two-sided p-value. Delegates to
		#   the `RandomizationCI`-provided dispatch (Zhang incidence support,
		#   type/args_for_type) since this class composes both
		#   `RandomizationTest` and `RandomizationCI`, and the two provide
		#   conflicting `compute_rand_two_sided_pval` implementations.
		compute_rand_two_sided_pval = InferenceRandCI$public_methods$compute_rand_two_sided_pval
	),
	private = list(
		is_a_custom_boot = function() TRUE
	),
	overrides = list(
		public = "compute_rand_two_sided_pval"
	),
	metadata = list(likelihood_tier = "none")
)

#' @R6method InferenceCustomBoot$compute_rand_two_sided_pval
#' @description Computes a randomization two-sided p-value. Delegates to
#'   the `RandomizationCI`-provided dispatch (Zhang incidence support,
#'   type/args_for_type) since `NonparametricBootstrap` pulls in both
#'   `RandomizationTest` and `RandomizationCI`, and the two provide
#'   conflicting `compute_rand_two_sided_pval` implementations.
#' @template randci-compute-rand-two-sided-pval-params
#' @return A two-sided p-value (a single-tail p-value when \code{alternative} is not \code{"two.sided"}).
NULL


# v1.0.7-TODO-74: global-environment objects that user-written methods of an
# inference object need. A persistent fork cluster (or mirai daemon) holds a
# copy of the session's global environment taken when it started, and R
# serializes a reference to `.GlobalEnv`, not its contents, so a helper the user
# defined later (a statistic called from a custom `fit()`) is missing on the
# workers and every worker fit errors. This returns those objects as a named list
# so `par_lapply()` can export them. A method counts as user-written when its
# enclosing chain reaches `.GlobalEnv` before any namespace (EDI's own methods
# stop at the EDI namespace). The names are every symbol in the method (an
# over-approximation; extra names cost only their export) that is bound in
# `.GlobalEnv`; global functions found this way are scanned too, so a helper that
# calls another helper works. Returns an empty list when nothing is needed.
collect_user_global_dependencies = function(obj){
	if (!is.environment(obj)) return(list())
	reaches_global = function(env){
		while (is.environment(env) && !identical(env, emptyenv())) {
			if (identical(env, globalenv())) return(TRUE)
			if (isNamespace(env) || identical(env, baseenv())) return(FALSE)
			env = parent.env(env)
		}
		FALSE
	}
	fn_symbols = function(fn){
		syms = all.names(body(fn))
		fmls = formals(fn)
		if (length(fmls)) syms = c(syms, unlist(lapply(fmls, function(a) if (is.language(a)) all.names(a) else character(0)), use.names = FALSE))
		unique(syms)
	}
	envs = list(obj)
	priv = obj$.__enclos_env__$private
	if (is.environment(priv)) envs = c(envs, list(priv))
	queue = list()
	for (e in envs) {
		for (nm in ls(e, all.names = TRUE)) {
			if (bindingIsActive(nm, e)) next
			f = get(nm, envir = e, inherits = FALSE)
			if (is.function(f) && !is.primitive(f) && reaches_global(environment(f))) queue = c(queue, list(f))
		}
	}
	if (!length(queue)) return(list())
	gl = globalenv()
	out = list()
	seen = character(0)
	while (length(queue)) {
		f = queue[[1L]]; queue = queue[-1L]
		for (s in fn_symbols(f)) {
			if (s %in% seen) next
			seen = c(seen, s)
			if (!exists(s, envir = gl, inherits = FALSE)) next
			val = get(s, envir = gl, inherits = FALSE)
			out[[s]] = val
			if (is.function(val) && !is.primitive(val) && reaches_global(environment(val))) queue = c(queue, list(val))
		}
	}
	out
}
