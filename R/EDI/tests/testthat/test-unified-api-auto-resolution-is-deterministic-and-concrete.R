# v1.1.0-TODO-299 (unified_procedure_api.md TODO-2, §5): for every exported inference class and every
# verb, procedure = "auto" (and every "auto" inside the default spec) resolves through the registry to
# a concrete spec, and resolving twice gives the same spec. Classes with no default for a verb refuse
# it the same way both times.

contains_auto = function(x) {
	if (inherits(x, "edi_spec")) return(contains_auto(x$args))
	if (is.list(x)) return(any(vapply(x, contains_auto, logical(1))))
	is.character(x) && length(x) == 1L && identical(x, "auto")
}

resolve_twice = function(inf, verb) {
	one = function() tryCatch(EDI:::edi_validate_call(verb, inf, list(procedure = "auto")), error = function(e) e)
	list(one(), one())
}

test_that("auto resolves to a concrete, identical spec for every exported class and verb", {
	skip_on_cran()
	classes = names(EDI:::EDI_UNIFIED_CLASS_SUPPORT)
	expect_gt(length(classes), 90L)
	built = 0L
	for (cl in classes) {
		inf = unified_api_fixture_object(cl)
		if (is.null(inf)) next
		built = built + 1L
		for (verb in c("se", "pval", "ci")) {
			r = resolve_twice(inf, verb)
			if (inherits(r[[1]], "error")) {
				expect_s3_class(r[[2]], "error")
				expect_identical(class(r[[1]]), class(r[[2]]), info = paste(cl, verb))
				expect_true(inherits(r[[1]], "edi_unsupported_procedure"), info = paste(cl, verb, conditionMessage(r[[1]])))
				next
			}
			expect_identical(r[[1]]$spec, r[[2]]$spec, info = paste(cl, verb))
			expect_false(contains_auto(r[[1]]$spec), info = paste(cl, verb, format(r[[1]]$spec)))
			expect_identical(r[[1]]$estimate_type, "raw")
			expect_identical(r[[1]]$estimand, "conditional")
		}
		e = EDI:::edi_validate_call("estimate", inf, list(estimate_type = "auto"))
		expect_identical(e$estimate_type, "raw", info = cl)
		expect_null(e$spec)
	}
	# every class in the table finds a fixture design it accepts
	expect_equal(built, length(classes))
})

test_that("pval / ci default procedures follow the registry's default_procedure", {
	skip_on_cran()
	sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT
	ols = unified_api_fixture_object("InferenceContinOLS")
	expect_identical(EDI:::edi_validate_call("ci", ols, list(procedure = "auto"))$spec$family, "wald")
	mn = unified_api_fixture_object("InferenceIncidMiettinenNurminenRiskDiff")
	s = EDI:::edi_validate_call("pval", mn, list(procedure = "auto"))$spec
	expect_identical(s$family, "asymp"); expect_identical(s$args$test, "native")
	fisher = unified_api_fixture_object("InferenceIncidExactFisher")
	expect_identical(EDI:::edi_validate_call("pval", fisher, list(procedure = "auto"))$spec$args$type, "Fisher")
	expect_identical(sup$InferenceRandCustom$default_procedure, "randomization")
})

test_that("seed = \"auto\" is the object's seed, else one drawn once per object", {
	ols = unified_api_fixture_object("InferenceContinOLS")
	ols$set_seed(123L)
	expect_identical(EDI:::edi_validate_call("ci", ols, list(procedure = edi_bootstrap()))$spec$args$seed, 123L)
	ols2 = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	ols2$.__enclos_env__$private$seed = NULL
	s1 = EDI:::edi_validate_call("ci", ols2, list(procedure = edi_bootstrap()))$spec$args$seed
	s2 = EDI:::edi_validate_call("pval", ols2, list(procedure = edi_randomization()))$spec$args$seed
	expect_true(is.integer(s1))
	expect_identical(s1, s2)
})

test_that("auto values resolve to today's 1.0.x defaults (before the DECISION-v1.1.0-TODO-299g changes)", {
	ols = unified_api_fixture_object("InferenceContinOLS")
	b = EDI:::edi_validate_call("ci", ols, list(procedure = edi_bootstrap()))$spec
	expect_identical(b$args$B, 501L)
	expect_identical(b$args$type, tolower(ols$.__enclos_env__$private$get_bootstrap_type(NULL)))
	r = EDI:::edi_validate_call("pval", ols, list(procedure = edi_randomization()))$spec
	expect_identical(r$args$r, 501L); expect_identical(r$args$type, "standard")
	p = EDI:::edi_validate_call("ci", ols, list(procedure = edi_param_bootstrap()))$spec
	expect_identical(p$args$B, 199L)
	a = EDI:::edi_validate_call("ci", ols, list(procedure = edi_asymp()))$spec
	expect_identical(a$args$test, "lik_ratio")
	j = EDI:::edi_validate_call("se", ols, list(procedure = edi_jackknife()))$spec
	expect_identical(j$args$unit, ols$.__enclos_env__$private$resolve_jackknife_unit("auto"))
})
