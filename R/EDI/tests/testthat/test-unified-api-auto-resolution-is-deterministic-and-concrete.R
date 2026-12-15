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

# DECISION-v1.1.0-TODO-299ag (a): "auto" is the Inference seed, else the design's seed, else one
# session-RNG draw (before the ruling the design seed was skipped). DECISION-v1.1.0-TODO-328 (b): that draw
# is stored on the design and shared by every Inference object on it (it was stored per object).
test_that("seed = \"auto\" is the object's seed, else the design's seed, else one drawn once per design", {
	ols = unified_api_fixture_object("InferenceContinOLS")
	ols$set_seed(123L)
	expect_identical(EDI:::edi_validate_call("ci", ols, list(procedure = edi_bootstrap()))$spec$args$seed, 123L)
	# no Inference seed: the fixture design's seed (20261205), without a draw from the session RNG
	ols2 = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	ols2$.__enclos_env__$private$seed = NULL
	des_seed = as.integer(ols2$.__enclos_env__$private$des_obj_priv_int$seed)
	expect_identical(des_seed, 20261205L)
	set.seed(1); rng_before = .Random.seed
	s1 = EDI:::edi_validate_call("ci", ols2, list(procedure = edi_bootstrap()))$spec$args$seed
	s2 = EDI:::edi_validate_call("pval", ols2, list(procedure = edi_randomization()))$spec$args$seed
	expect_identical(.Random.seed, rng_before)
	expect_identical(s1, des_seed)
	expect_identical(s1, s2)
	# neither seed: one draw from the session RNG, stored on the design for every object on it
	set.seed(42)
	n = 30L
	X = data.frame(x1 = rnorm(n))
	d = DesignFixediBCRD$new(response_type = "continuous", n = n, verbose = FALSE)
	d$add_all_subjects_to_experiment(X)
	d$assign_w_to_all_subjects()
	d$add_all_subject_responses(rnorm(n) + 0.5 * d$get_w())
	expect_null(d$.__enclos_env__$private$seed)
	ols3 = InferenceContinOLS$new(d)
	s3 = EDI:::edi_validate_call("ci", ols3, list(procedure = edi_bootstrap()))$spec$args$seed
	s4 = EDI:::edi_validate_call("pval", ols3, list(procedure = edi_randomization()))$spec$args$seed
	expect_true(is.integer(s3))
	expect_identical(s3, s4)
	expect_identical(d$.__enclos_env__$private$unified_session_seed, s3)
	# a second object (another class) on the same design resolves the same seed, without a new draw
	rng_mid = .Random.seed
	s5 = EDI:::edi_validate_call("pval", InferenceAllSimpleMeanDiffPooledVar$new(d), list(procedure = edi_randomization()))$spec$args$seed
	expect_identical(s5, s3)
	expect_identical(.Random.seed, rng_mid)
})

# DECISION-v1.1.0-TODO-299g (Phase 5, 2026-12-13): B / r "auto" are no longer the 1.0.x 501; the type, test and unit
# rules stay 1.0.x. The B / r rules themselves are tested in test-unified-api-draw-defaults-and-exact-enumeration.R.
test_that("auto values resolve to the 1.0.x defaults, and B / r to the DECISION-v1.1.0-TODO-299g sizes", {
	ols = unified_api_fixture_object("InferenceContinOLS")
	b = EDI:::edi_validate_call("ci", ols, list(procedure = edi_bootstrap()))$spec
	expect_identical(b$args$type, tolower(ols$.__enclos_env__$private$get_bootstrap_type(NULL)))
	expect_identical(b$args$B, EDI:::edi_default_bootstrap_B("ci", b$args$type, 0.05))
	r = EDI:::edi_validate_call("pval", ols, list(procedure = edi_randomization()))$spec
	# n = 48 under complete randomization: far too many assignments to enumerate
	expect_identical(r$args$r, 999L); expect_identical(r$args$type, "standard"); expect_identical(r$args$enumeration, "monte_carlo")
	p = EDI:::edi_validate_call("ci", ols, list(procedure = edi_param_bootstrap()))$spec
	expect_identical(p$args$B, 199L)
	a = EDI:::edi_validate_call("ci", ols, list(procedure = edi_asymp()))$spec
	expect_identical(a$args$test, "lik_ratio")
	j = EDI:::edi_validate_call("se", ols, list(procedure = edi_jackknife()))$spec
	expect_identical(j$args$unit, ols$.__enclos_env__$private$resolve_jackknife_unit("auto"))
})
