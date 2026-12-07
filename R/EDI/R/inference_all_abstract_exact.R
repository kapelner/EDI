#' Exact Inference API
#'
#' Thin interface for exact inference methods, shared verbatim by the
#' `ExactTest` component (`ExactTestSource`, spliced into migrated exact-tier
#' classes via `define_inference_class()`) and by test-only legacy generators
#' that reconstruct the pre-migration shape for baseline comparison.
#'
#' @keywords internal
#' @noRd
exact_test_public = list(
		#' @description Reports that bootstrap-weighted estimation is unavailable
		#'   for exact-only inference classes.
		#' @param subject_or_block_weights Subject-, block-, cluster-, or matched-set
		#'   bootstrap weights.
		#' @param estimate_only If \code{TRUE}, compute only the weighted point
		#'   estimate.
		#' @return Does not return; raises an unsupported-operation error.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			edi_stop_unsupported_procedure(self, "bayesian_bootstrap")
		}
	)

exact_test_private = list(
		# @description Computes an exact confidence interval for the requested exact method.
		# @param alpha            Significance level.
		# @param pval_epsilon     Reserved for future exact methods that invert p-values.
		# @param type             Exact inference type. Concrete subclasses provide a default.
		# @param args_for_type    Structured per-type arguments as a list.
		compute_exact_confidence_interval_private = function(alpha = 0.05, pval_epsilon = 0.005, type = NULL, args_for_type = NULL){
			edi_estimate_type_gate(self, private, "other", "compute_exact_confidence_interval")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
				assertNumeric(pval_epsilon, len = 1, lower = .Machine$double.xmin, upper = 1, any.missing = FALSE)
			}
			exact_type = private$resolve_exact_type(type)
			exact_args = private$normalize_exact_inference_args(exact_type, args_for_type = args_for_type)
			edi_name_ci(private$compute_exact_confidence_interval_by_type(exact_type, alpha, exact_args), alpha)
		},
		# @description Computes an exact two-sided p-value for the requested exact method.
		# @param delta            Null treatment effect on the log-odds-ratio scale.
		# @param type             Exact inference type. Concrete subclasses provide a default.
		# @param args_for_type    Structured per-type arguments as a list.
		compute_exact_two_sided_pval_for_treatment_effect_private = function(delta = 0, type = NULL, args_for_type = NULL){
			edi_estimate_type_gate(self, private, "other", "compute_exact_two_sided_pval_for_treatment_effect")
			as.numeric(private$compute_exact_pval_impl(delta = delta, type = type, args_for_type = args_for_type, alternative = "two.sided"))
		},
		is_a_exact = function() TRUE,
		default_exact_type = NULL,
		# v1.1.0-TODO-299 (§4b, §4c): the exact p-value for any `alternative` ("two.sided", "greater",
		# "less"; positive direction = log odds ratio above delta). The public two-sided method and the
		# unified verbs (edi_exact()) both call this. The value may carry attribute "statistic".
		compute_exact_pval_impl = function(delta = 0, type = NULL, args_for_type = NULL, alternative = "two.sided"){
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
				assertChoice(alternative, EDI_UNIFIED_VERB_SCHEMA$alternative$values)
			}
			exact_type = private$resolve_exact_type(type)
			exact_args = private$normalize_exact_inference_args(exact_type, args_for_type = args_for_type)
			private$compute_exact_two_sided_pval_for_treatment_effect_by_type(exact_type, delta, exact_args, alternative = alternative)
		},
		# The exact types this class supports: its own default type (the registry's class-support table
		# reads the same field), never a literal list (§4c).
		supported_exact_types = function() private$default_exact_type,
		resolve_exact_type = function(type){
			if (is.null(type)) type = private$default_exact_type
			if (should_run_asserts()) {
				assertString(type, min.chars = 1)
			}
			type
		},
		normalize_exact_inference_args = function(type, args_for_type = NULL){
			if (should_run_asserts()) {
				assertList(args_for_type, null.ok = TRUE)
			}
			utils::modifyList(setNames(list(list()), type), if (is.null(args_for_type)) list() else args_for_type)
		},
		assert_exact_inference_params = function(type, args_for_type){
			if (should_run_asserts()) {
				assertString(type, min.chars = 1)
				if (should_run_asserts()) {
					assertList(args_for_type)
					if (!(type %in% names(args_for_type))) stop("args_for_type must contain a list for ", type)
				}
			}
			args = args_for_type[[type]]
			if (should_run_asserts()) {
				assertList(args)
			}
			invisible(args)
		},
		compute_exact_confidence_interval_by_type = function(type, alpha, args_for_type){
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
				private$assert_exact_inference_params(type, args_for_type)
			}
			stop("Exact confidence intervals are not implemented for this exact inference class.")
		},
		compute_exact_two_sided_pval_for_treatment_effect_by_type = function(type, delta, args_for_type, alternative = "two.sided"){
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
				private$assert_exact_inference_params(type, args_for_type)
			}
			stop("Exact p-values are not implemented for this exact inference class.")
		}
	)

# Explicit production component source.
ExactTestSource = list(public = exact_test_public, private = exact_test_private)

edi_exact_incidence_args = function(type, args_for_type, allowed_type) {
	if (should_run_asserts()) {
		assertChoice(type, allowed_type)
		assertList(args_for_type, null.ok = TRUE)
	}
	utils::modifyList(setNames(list(list()), type), if (is.null(args_for_type)) list() else args_for_type)
}

edi_validate_exact_incidence_args = function(private, type, args_for_type, allowed_type) {
	if (should_run_asserts()) {
		assertChoice(type, allowed_type)
		assertList(args_for_type)
		if (!(type %in% names(args_for_type))) stop("args_for_type must contain a list for ", type)
	}
	args = args_for_type[[type]]
	if (should_run_asserts()) {
		assertList(args)
		assertResponseType(private$des_obj$get_response_type(), "incidence")
		assertNoCensoring(private$any_censoring)
	}
	args
}
