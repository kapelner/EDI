#' Marginal vs. Conditional Estimand Switch
#'
#' @name InferenceMarginalEstimand
#' @description Component scaffold providing the verbs' \code{estimand}
#' argument and \code{get_supported_estimands()} for classes whose
#' reported treatment coefficient is conditional on a latent mixture
#' component -- e.g. the interior beta submodel in zero/one-inflated beta
#' regression, or the count-process submodel in zero-augmented/hurdle
#' Poisson -- rather than the unconditional response mean \eqn{E[Y]}.
#'
#' Mirrors the \code{testing_type} switch (\code{InferenceAsympLik}) on its
#' own, orthogonal axis: default \code{"conditional"} (today's behavior,
#' fully backward compatible -- every class that does not compose this
#' component is implicitly conditional-only), with \code{"marginal_mean_diff"}
#' and \code{"marginal_ratio"} available to classes that declare support for
#' them via their own \code{get_supported_estimands_impl()} override (the
#' same override pattern already used for
#' \code{get_supported_testing_types_impl()}).
#'
#' Each inference class computes its own estimate. For an example of a
#' class that supports marginal inference, see
#' \code{\link[EDI:InferencePropZeroOneInflatedBetaRegr]{InferencePropZeroOneInflatedBetaRegr}}.
#'
#' @keywords internal
InferenceMarginalEstimand = R6::R6Class("InferenceMarginalEstimand",
	lock_objects = FALSE,
	public = list(
		#' @description Gets the estimands supported by this inference object.
		#' @return A character vector. Always includes \code{"conditional"}.
		get_supported_estimands = function(){
			private$get_supported_estimands_impl()
		}
	),
	private = list(
		# Refs: v1.1.0-TODO-299 Phase 4 item R2
		#' Canonicalizes a requested estimand value, rejecting anything the
		#' estimand registry (EDI_ESTIMAND_SCHEMA, unified_api_estimand.R) does
		#' not know -- unlike `get_supported_estimands_impl()` below
		#' (host-overridable, varies by class), this recognizes syntax, not
		#' per-class support (no literal list).
		normalize_estimand = function(estimand){
			if (length(estimand) != 1L) estimand = estimand[1L]
			estimand = tolower(as.character(edi_estimand_name_of(estimand)))
			if (is.null(edi_estimand_info(estimand))) {
				stop(
					"Unrecognized estimand \"", estimand, "\". Supported spellings: ",
					paste0("\"", edi_estimand_names(), "\"", collapse = ", "), ".",
					call. = FALSE
				)
			}
			estimand
		},
		#' Default: every class implicitly supports only the conditional
		#' estimand until it declares otherwise. Concrete classes override this
		#' private method (via `define_inference_class()`'s `overrides`
		#' argument, the same pattern `get_supported_testing_types_impl()`
		#' already uses) once they wire a marginal mean function.
		get_supported_estimands_impl = function(){
			"conditional"
		},
		#' Cache-key fragment for the current estimand, generalizing
		#' `likelihood_test_delta_key()`'s testing_type/delta pattern to this
		#' orthogonal axis. Any cache keyed partly by estimand should prefix or
		#' combine with this so a cache entry built under one estimand is never
		#' reused under another.
		marginal_estimand_cache_key = function(){
			as.character(edi_effective_estimand(private))
		}
	)
)

# Refresh the estimand-specific cache before reading its reference distribution.
edi_estimand_degrees_of_freedom = function(self, private) {
	self$compute_estimate(estimate_only = FALSE)
	private$cached_values$df %||% Inf
}

edi_estimand_mean_difference = function(beta, X, mean_from_coefs) {
	X1 = X
	X1[, 2L] = 1
	X0 = X
	X0[, 2L] = 0
	mean(mean_from_coefs(beta, X1)) - mean(mean_from_coefs(beta, X0))
}
