# v1.1.0-TODO-299 (unified_procedure_api.md §14, Phase 4 gate): `inf$supports(capability)` and
# `inf$capabilities()` must agree with what the verbs refuse. For every exported class, on a valid fixture
# of each of its response types, a capability is supported exactly when the verb call that uses it is not
# refused. "Refused" means the call stops in validation or in the family's argument hooks with a refusal
# condition (edi_unsupported_procedure, edi_estimate_type_*, edi_invalid_argument, ...); the implementation
# itself is never run here (edi_unified_verb_compute is mocked to stop with a sentinel once the call has
# been validated and its old-method arguments built), so the test costs no fits beyond the fixture's.
# DECISION-v1.1.0-TODO-299ah (revised 2026-12-07): ordinal responses refuse the randomization and
# bootstrap-randomization intervals, so they must not advertise randomization_ci / randomization_bootstrap_ci.

EDI_SUPPORTS_VERB_CALLS = list(
	randomization_test = function(inf) inf$compute_pval(procedure = edi_randomization(r = 19L, seed = 1L)),
	randomization_ci = function(inf) inf$compute_ci(procedure = edi_randomization(r = 19L, seed = 1L)),
	randomization_bootstrap = function(inf) inf$compute_pval(procedure = edi_rand_bootstrap(B = 19L, seed = 1L)),
	randomization_bootstrap_ci = function(inf) inf$compute_ci(procedure = edi_rand_bootstrap(B = 19L, seed = 1L)),
	nonparametric_bootstrap = function(inf) inf$compute_ci(procedure = edi_bootstrap(B = 19L, seed = 1L)),
	bayesian_bootstrap = function(inf) inf$compute_ci(procedure = edi_bootstrap(weights = "bayesian", B = 19L, seed = 1L)),
	jackknife = function(inf) inf$compute_se(procedure = edi_jackknife()),
	exact_test = function(inf) inf$compute_pval(procedure = edi_exact()),
	# the capability covers the score, likelihood-ratio and gradient tests; a quasi-likelihood class offers only some
	likelihood_tests = list(function(inf) inf$compute_pval(procedure = edi_asymp(test = "score")),
		function(inf) inf$compute_pval(procedure = edi_asymp(test = "lik_ratio")),
		function(inf) inf$compute_pval(procedure = edi_asymp(test = "gradient"))),
	parametric_likelihood_bootstrap = function(inf) inf$compute_pval(procedure = edi_param_bootstrap(B = 19L, seed = 1L))
)

# A refusal: a condition the validator / argument hooks raise to say "this procedure is not offered here".
edi_supports_test_is_refusal = function(e) {
	inherits(e, c("edi_unsupported_procedure", "edi_unsupported_procedure_error", "edi_estimate_type_procedure_unsupported",
		"edi_estimate_type_not_supported", "edi_procedure_not_supported", "edi_family_not_supported"))
}

edi_supports_test_outcome = function(inf, fn) {
	# several calls for one capability: offered when any of them is
	if (is.list(fn)) {
		outs = vapply(fn, function(f) { inf$clear_cache(); edi_supports_test_outcome(inf, f) }, character(1))
		if (any(outs %in% c("reached", "computed"))) return("reached")
		if (all(outs == "refused")) return("refused")
		return(outs[!outs %in% c("refused")][1L])
	}
	tryCatch({ suppressWarnings(suppressMessages(fn(inf))); "computed" },
		edi_test_reached_implementation = function(e) "reached",
		error = function(e) if (edi_supports_test_is_refusal(e)) "refused" else paste0("error: ", class(e)[1L], ": ", conditionMessage(e)))
}

test_that("supports(cap) is TRUE exactly when the verb call using it is not refused (every exported class)", {
	skip_on_cran()
	local_mocked_bindings(
		edi_unified_verb_compute = function(self, private, work, wp, call, state, support, plan) {
			if (!is.null(call$spec)) EDI:::edi_unified_old_call(work, wp, call, support)
			stop(structure(class = c("edi_test_reached_implementation", "error", "condition"),
				list(message = "validated; implementation not run", call = NULL)))
		},
		.package = "EDI")
	cls = names(EDI:::EDI_UNIFIED_CLASS_SUPPORT)
	expect_gt(length(cls), 90L)
	mismatches = character(); checked = 0L; other_errors = character()
	for (cl in cls) {
		rts = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]$response_types %||% "continuous"
		for (rt in rts) {
			inf = unified_api_fixture_object(cl, rt)
			if (is.null(inf)) next
			sup = inf$supports(names(EDI_SUPPORTS_VERB_CALLS))
			for (cap in names(EDI_SUPPORTS_VERB_CALLS)) {
				inf$clear_cache()
				out = edi_supports_test_outcome(inf, EDI_SUPPORTS_VERB_CALLS[[cap]])
				if (startsWith(out, "error: ")) { other_errors = c(other_errors, sprintf("%s [%s] %s: %s", cl, rt, cap, out)); next }
				checked = checked + 1L
				offered = out %in% c("reached", "computed")
				if (!identical(unname(sup[[cap]]), offered)) {
					mismatches = c(mismatches, sprintf("%s [%s] %s: supports() = %s, verb call %s", cl, rt, cap, sup[[cap]], out))
				}
			}
		}
	}
	expect_gt(checked, 500L)
	expect(length(mismatches) == 0L, paste(c("supports() disagrees with the verbs:", mismatches), collapse = "\n"))
	expect(length(other_errors) == 0L, paste(c("unexpected errors (not a refusal, not the sentinel):", other_errors), collapse = "\n"))
})

test_that("ordinal responses do not advertise the randomization intervals the verbs refuse (DECISION-v1.1.0-TODO-299ah)", {
	skip_on_cran()
	inf = unified_api_fixture_object("InferenceOrdinalPropOddsRegr", "ordinal")
	skip_if(is.null(inf))
	expect_false(inf$supports("randomization_ci")[[1L]])
	expect_false("randomization_ci" %in% inf$capabilities())
	expect_true(inf$supports("randomization_test")[[1L]])
	expect_error(inf$compute_ci(procedure = edi_randomization(r = 19L, seed = 1L)), class = "edi_unsupported_procedure")
	expect_false("randomization_ci" %in% EDI:::get_effective_capabilities_for_response_type("InferenceOrdinalPropOddsRegr", "ordinal"))
})
