# DECISION-v1.1.0-TODO-299ai (b): inf$get_supported_values(family, arg, verb, ...) lists exactly the values of a
# spec's choice argument that the verbs' validator accepts for the object (registry, nearest registered ancestor for
# an unregistered subclass, object-dependent predicates). It replaces the removed get_supported_*() getters.

gsv_accepts = function(inf, family, arg, verb, value, others = list()) {
	sch = get(family, envir = EDI:::EDI_UNIFIED_FAMILY_SCHEMA)
	args = utils::modifyList(others, stats::setNames(list(value), arg))
	if ("seed" %in% names(sch$args)) args$seed = 1L
	spec = tryCatch(do.call(get(sch$constructor), args), error = function(e) NULL)
	if (is.null(spec)) return(FALSE)
	tryCatch({ EDI:::edi_validate_call(verb, inf, list(procedure = spec)); TRUE },
		edi_unsupported_procedure = function(e) FALSE, edi_invalid_argument = function(e) FALSE,
		edi_estimand_not_supported = function(e) FALSE, edi_estimate_type_procedure_unsupported = function(e) FALSE)
}

gsv_cases = list(
	list("bootstrap", "type", "ci", list()), list("bootstrap", "type", "pval", list()),
	list("bootstrap", "type", "ci", list(weights = "bayesian")), list("asymp", "test", "pval", list()),
	list("asymp", "information", "pval", list()), list("wald", "se", "ci", list()),
	list("rand_bootstrap", "type", "ci", list()), list("randomization", "statistic", "pval", list()),
	list("exact", "type", "pval", list()), list("jackknife", "unit", "se", list()))

test_that("every returned value is accepted and every omitted schema value is refused", {
	skip_on_cran()
	for (cl in c("InferenceContinOLS", "InferenceCountPoisson", "InferenceIncidLogRegr", "InferenceIncidExactFisher",
			"InferenceSurvivalLogRank", "InferenceOrdinalPropOddsRegr")) {
		inf = unified_api_fixture_object(cl)
		if (is.null(inf)) next
		inf = inf$duplicate()
		for (cs in gsv_cases) {
			vals = do.call(inf$get_supported_values, c(list(cs[[1]], cs[[2]], cs[[3]]), cs[[4]]))
			expect_type(vals, "character")
			sch = get(cs[[1]], envir = EDI:::EDI_UNIFIED_FAMILY_SCHEMA)$args[[cs[[2]]]]
			for (v in setdiff(sch$values, sch$resolved_only %||% character())) {
				expect_identical(v %in% vals, gsv_accepts(inf, cs[[1]], cs[[2]], cs[[3]], v, cs[[4]]),
					info = paste(cl, cs[[1]], cs[[2]], cs[[3]], v))
			}
		}
	}
})

test_that("an unregistered subclass answers through its nearest registered ancestor", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")
	skip_if(is.null(ols), "fixture unavailable")
	des = ols$.__enclos_env__$private$des_obj
	Sub = R6::R6Class("GsvUnregisteredOLS", inherit = InferenceContinOLS, parent_env = globalenv())
	sub = Sub$new(des, verbose = FALSE)
	expect_identical(sub$get_supported_values("bootstrap", "type", "ci"), ols$duplicate()$get_supported_values("bootstrap", "type", "ci"))
	expect_identical(sub$get_supported_values("asymp", "test", "pval"), ols$duplicate()$get_supported_values("asymp", "test", "pval"))
	for (v in sub$get_supported_values("asymp", "test", "pval")) expect_true(gsv_accepts(sub, "asymp", "test", "pval", v), info = v)
})

test_that("family, argument and verb are checked against the schema", {
	skip_on_cran()
	inf = unified_api_fixture_object("InferenceContinOLS")
	skip_if(is.null(inf), "fixture unavailable")
	expect_error(inf$get_supported_values("no_such_family", "type"), class = "edi_invalid_argument")
	expect_error(inf$get_supported_values("bootstrap", "B"), class = "edi_invalid_argument")
	expect_error(inf$get_supported_values("bootstrap", "type", "estimate"), class = "edi_invalid_argument")
	# the removed getters name it
	err = tryCatch(inf$get_supported_bootstrap_ci_types(), error = function(e) e)
	expect_s3_class(err, "edi_defunct_procedure_method")
	expect_match(conditionMessage(err), "get_supported_values(\"bootstrap\", \"type\", \"ci\")", fixed = TRUE)
})
