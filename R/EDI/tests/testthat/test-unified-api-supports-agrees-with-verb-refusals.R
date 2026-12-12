# v1.1.0-TODO-299 (unified_procedure_api.md §14, Phase 4 gate): `inf$supports(capability)` and
# `inf$capabilities()` must agree with what the verbs refuse. For every exported class, on a valid fixture
# of each of its response types, a capability is supported exactly when the verb call that uses it is not
# refused. "Refused" means the call stops in validation or in the family's argument hooks with a refusal
# condition (edi_unsupported_procedure, edi_estimate_type_*, edi_invalid_argument, ...); the implementation
# itself is never run here (edi_unified_verb_compute is mocked to stop with a sentinel once the call has
# been validated and its old-method arguments built), so the test costs no fits beyond the fixture's.
# DECISION-v1.1.0-TODO-299ah (revised 2026-12-07): ordinal responses refuse the randomization and
# bootstrap-randomization intervals, so they must not advertise randomization_ci / randomization_bootstrap_ci.
# Phase 4 review: because the implementation is mocked, the first test cannot see a refusal raised only inside an
# implementation (the incidence bootstrap-randomization interval was advertised and refused by every call). The
# second test runs the real bootstrap-randomization CI implementation up to the point where its up-front
# refusals are done (edi_rand_call_auto_transform(), mocked to stop with the sentinel), so such a refusal must be
# declared in the registry (inference_response_type_excluded_capabilities() / edi_unified_specific_refusal()).

EDI_SUPPORTS_VERB_CALLS = list(
	randomization_test = function(inf) inf$compute_pval(procedure = edi_randomization(r = 19L, seed = 1L)),
	# randomization_ci is the refit statistic's interval (the family's capability hook gates the score interval on
	# randomization_test), so the statistic is pinned: the default is the score statistic wherever its interval runs
	# (DECISION-v1.1.0-TODO-300w (c)), including classes without randomization_ci (e.g. InferencePropGCompMeanDiff)
	# ("class_statistic" cannot be passed; it is only ever resolved from "auto")
	randomization_ci = function(inf) inf$compute_ci(procedure = edi_randomization(r = 19L, seed = 1L,
		statistic = if (identical(EDI:::edi_unified_randomization_statistic(inf), "estimate")) "estimate" else "auto")),
	randomization_bootstrap = function(inf) inf$compute_pval(procedure = edi_rand_bootstrap(B = 19L, seed = 1L)),
	randomization_bootstrap_ci = function(inf) inf$compute_ci(procedure = edi_rand_bootstrap(B = 19L, seed = 1L)),
	nonparametric_bootstrap = function(inf) inf$compute_ci(procedure = edi_bootstrap(B = 19L, seed = 1L)),
	bayesian_bootstrap = function(inf) inf$compute_ci(procedure = edi_bootstrap(weights = "bayesian", B = 19L, seed = 1L)),
	jackknife = function(inf) inf$compute_se(procedure = edi_jackknife()),
	exact_test = function(inf) inf$compute_pval(procedure = edi_exact()),
	# DECISION-v1.1.0-TODO-299am: `wald` is a Wald standard error (the class's own SE); `asymptotic_inference` is the
	# class's asymptotic inference: its own test (native, log-rank), else the Wald test.
	wald = function(inf) inf$compute_se(procedure = edi_wald()),
	asymptotic_inference = list(function(inf) inf$compute_pval(procedure = edi_asymp(test = "native")),
		function(inf) inf$compute_pval(procedure = edi_asymp(test = "log_rank")),
		function(inf) inf$compute_pval(procedure = edi_wald())),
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

test_that("the bootstrap-randomization CI's implementation-level refusals are declared: supports() agrees with the real implementation", {
	skip_on_cran()
	local_mocked_bindings(
		edi_rand_call_auto_transform = function(private) stop(structure(class = c("edi_test_reached_implementation", "error", "condition"),
			list(message = "past the up-front refusals", call = NULL))),
		.package = "EDI")
	cls = names(EDI:::EDI_UNIFIED_CLASS_SUPPORT)
	cls = cls[vapply(cls, function(cl) "randomization_bootstrap_ci" %in% EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]$capabilities, logical(1))]
	expect_gt(length(cls), 20L)
	mismatches = character(); checked = 0L; incidence_checked = 0L
	for (cl in cls) {
		for (rt in EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]$response_types %||% "continuous") {
			inf = unified_api_fixture_object(cl, rt)
			if (is.null(inf)) next
			offered = inf$supports("randomization_bootstrap_ci")[[1L]]
			out = edi_supports_test_outcome(inf, EDI_SUPPORTS_VERB_CALLS$randomization_bootstrap_ci)
			if (startsWith(out, "error: ")) { mismatches = c(mismatches, sprintf("%s [%s]: %s", cl, rt, out)); next }
			checked = checked + 1L
			if (identical(rt, "incidence")) incidence_checked = incidence_checked + 1L
			if (!identical(offered, out %in% c("reached", "computed"))) {
				mismatches = c(mismatches, sprintf("%s [%s]: supports() = %s, real implementation %s", cl, rt, offered, out))
			}
			if (!offered) expect_length(inf$get_supported_values("rand_bootstrap", "type", "ci"), 0L)
		}
	}
	expect_gt(checked, 20L)
	expect_gt(incidence_checked, 3L)
	expect(length(mismatches) == 0L, paste(c("supports() disagrees with the bootstrap-randomization CI implementation:", mismatches), collapse = "\n"))
})

test_that("incidence responses do not advertise the bootstrap-randomization interval and refuse it with the implementation's reason", {
	skip_on_cran()
	inf = unified_api_fixture_object("InferenceIncidLogRegr", "incidence")
	skip_if(is.null(inf))
	expect_false(inf$supports("randomization_bootstrap_ci")[[1L]])
	expect_false("randomization_bootstrap_ci" %in% inf$capabilities())
	expect_true(inf$supports("randomization_bootstrap")[[1L]])
	expect_length(inf$get_supported_values("rand_bootstrap", "type", "ci"), 0L)
	expect_gt(length(inf$get_supported_values("rand_bootstrap", "type", "pval")), 0L)
	err = tryCatch(inf$compute_ci(procedure = edi_rand_bootstrap(B = 19L, seed = 1L)), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "randomization_bootstrap_ci_incidence_not_supported")
	expect_false("randomization_bootstrap_ci" %in% EDI:::get_effective_capabilities_for_response_type("InferenceIncidLogRegr", "incidence"))
})
