# v1.1.0-TODO-299 (unified_procedure_api.md §4c, Phase 4 review): argument problems a verb call can have are
# refused in validation with classed conditions, never a plain simpleError from the implementation:
#   * compute_pval(delta = NA) is edi_invalid_argument, like compute_ci(alpha = NA);
#   * the parametric-bootstrap likelihood-ratio interval needs B >= 2 / alpha - 1 (v1.0.6-TODO-151): a smaller B is
#     edi_invalid_argument (also on a repeat call with a smaller alpha, which reuses the cached resolution);
#   * edi_randomization(statistic = "studentized") (in the schema for v1.1.0-TODO-289) is refused with a reason
#     saying that no class offers it yet.

test_that("an NA delta or alpha is edi_invalid_argument", {
	ols = unified_api_fixture_object("InferenceContinOLS")
	expect_error(ols$compute_pval(delta = NA), class = "edi_invalid_argument")
	expect_error(ols$compute_pval(delta = NA_real_, procedure = edi_wald()), class = "edi_invalid_argument")
	expect_error(ols$compute_ci(alpha = NA), class = "edi_invalid_argument")
})

test_that("the likelihood-ratio parametric-bootstrap CI refuses B too small for alpha in validation", {
	skip_on_cran()
	inf = unified_api_fixture_object("InferenceIncidLogRegr", "incidence")
	skip_if(is.null(inf))
	err = tryCatch(inf$compute_ci(procedure = edi_param_bootstrap(B = 29, seed = 1L)), error = function(e) e)
	expect_s3_class(err, "edi_invalid_argument")
	expect_identical(err$argument, "B")
	expect_match(conditionMessage(err), "needs B >= 39", fixed = TRUE)
	# B = 39 suffices at alpha = 0.05, not at alpha = 0.01 (the cached resolution re-checks the call's alpha)
	ok = tryCatch(EDI:::edi_unified_validate_cached("ci", inf, inf$.__enclos_env__$private,
		list(procedure = edi_param_bootstrap(B = 39, seed = 1L), alpha = 0.05, control = edi_control())), error = function(e) e)
	expect_false(inherits(ok, "error"))
	err = tryCatch(inf$compute_ci(alpha = 0.01, procedure = edi_param_bootstrap(B = 39, seed = 1L)), error = function(e) e)
	expect_s3_class(err, "edi_invalid_argument")
	expect_match(conditionMessage(err), "needs B >= 199", fixed = TRUE)
	# the p-value and the estimate-statistic interval have no such floor
	ok = tryCatch(EDI:::edi_unified_validate_cached("ci", inf, inf$.__enclos_env__$private,
		list(procedure = edi_param_bootstrap(statistic = "estimate", B = 29, seed = 1L), alpha = 0.05, control = edi_control())), error = function(e) e)
	expect_false(inherits(ok, "error"))
})

# v1.1.0-TODO-289: the refusal names the planned release, not the TODO id
test_that("statistic = \"studentized\" is refused naming the release that plans it until a class offers it", {
	ols = unified_api_fixture_object("InferenceContinOLS")
	for (call in list(function() ols$compute_pval(procedure = edi_randomization(statistic = "studentized", r = 19L, seed = 1L)),
			function() ols$compute_ci(procedure = edi_randomization(statistic = "studentized", r = 19L, seed = 1L)))) {
		err = tryCatch(call(), error = function(e) e)
		expect_s3_class(err, "edi_unsupported_procedure")
		expect_identical(err$reason, "randomization_studentized_statistic_not_yet_available")
		expect_match(conditionMessage(err), "planned for EDI v1.1.0", fixed = TRUE)
	}
	expect_false("studentized" %in% ols$get_supported_values("randomization", "statistic"))
	expect_true("studentized" %in% EDI:::EDI_UNIFIED_FAMILY_SCHEMA$randomization$args$statistic$values)
})
