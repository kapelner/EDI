# v1.1.0-TODO-299 Phase 2, family (a) (unified_procedure_api.md §4a, §4c, §14): edi_asymp(variance = )
# (DECISION-v1.1.0-TODO-299k, replacing set_likelihood_test_variance(), v1.1.0-TODO-174), the 1.0.x
# setters of this family reading the registry vocabulary, and the family's registry completeness.

test_that("edi_asymp(variance = 'robust') reproduces set_likelihood_test_variance('robust') and leaves the object as it was", {
	skip_on_cran()
	zip = suppressWarnings(unified_api_fixture_object("InferenceCountZeroInflatedPoisson"))
	skip_if(is.null(zip), "no ZIP fixture")
	expect_identical(edi_test_removed_method(zip, "get_likelihood_test_variance")(), "model")
	for (tt in c("score", "lik_ratio", "gradient")) {
		old = zip$duplicate()
		edi_test_removed_method(old, "set_likelihood_test_variance")("robust")
		old_p = suppressWarnings(switch(tt, score = edi_test_removed_method(old, "compute_score_two_sided_pval")(), lik_ratio = edi_test_removed_method(old, "compute_lik_ratio_two_sided_pval")(),
			gradient = edi_test_removed_method(old, "compute_gradient_two_sided_pval")()))
		p = suppressWarnings(zip$compute_pval(procedure = edi_asymp(test = tt, variance = "robust")))
		expect_equal(as.numeric(p), old_p, tolerance = 1e-8, info = tt)
		expect_identical(procedure_used(p)$args$variance, "robust")
		expect_identical(edi_test_removed_method(zip, "get_likelihood_test_variance")(), "model", info = tt)
		model_p = suppressWarnings(zip$compute_pval(procedure = edi_asymp(test = tt, variance = "model")))
		expect_false(isTRUE(all.equal(as.numeric(model_p), as.numeric(p))), info = tt)
	}
	# one-sided robust p-values split the robust two-sided one
	pg = suppressWarnings(zip$compute_pval(procedure = edi_asymp(test = "score", variance = "robust"), alternative = "greater"))
	pl = suppressWarnings(zip$compute_pval(procedure = edi_asymp(test = "score", variance = "robust"), alternative = "less"))
	expect_equal(as.numeric(pg) + as.numeric(pl), 1, tolerance = 1e-10)
})

test_that("variance = 'auto' resolves to the class default (robust for HurdlePoisson, DECISION-v1.1.0-TODO-174), not to stored state", {
	skip_on_cran()
	hp = suppressWarnings(unified_api_fixture_object("InferenceCountHurdlePoisson"))
	skip_if(is.null(hp), "no hurdle fixture")
	p = suppressWarnings(hp$compute_pval(procedure = edi_asymp(test = "score")))
	expect_identical(procedure_used(p)$args$variance, "robust")
	expect_equal(as.numeric(p), suppressWarnings(edi_test_removed_method(hp, "compute_score_two_sided_pval")()), tolerance = 1e-10)
	edi_test_removed_method(hp, "set_likelihood_test_variance")("model")
	p2 = suppressWarnings(hp$compute_pval(procedure = edi_asymp(test = "score")))
	expect_identical(procedure_used(p2)$args$variance, "robust")
	expect_equal(as.numeric(p2), as.numeric(p), tolerance = 1e-10)
	expect_identical(edi_test_removed_method(hp, "get_likelihood_test_variance")(), "model")
	logit = unified_api_fixture_object("InferenceIncidLogRegr")
	expect_identical(procedure_used(logit$compute_pval(procedure = edi_asymp(test = "lik_ratio")))$args$variance, "model")
	expect_identical(procedure_used(logit$compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett_approx", B = 19L, seed = 1L)))$args$variance, "not_applicable")
})

test_that("variance = 'robust' is refused where the class or the test does not offer it", {
	skip_on_cran()
	logit = unified_api_fixture_object("InferenceIncidLogRegr")
	err = tryCatch(logit$compute_pval(procedure = edi_asymp(test = "score", variance = "robust")), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_match(conditionMessage(err), "asymp_variance_not_supported")
	zip = suppressWarnings(unified_api_fixture_object("InferenceCountZeroInflatedPoisson"))
	skip_if(is.null(zip), "no ZIP fixture")
	err = tryCatch(zip$compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett_approx", variance = "robust")), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_match(conditionMessage(err), "asymp_variance_not_supported")
	expect_error(edi_asymp(variance = "sandwich"), class = "edi_invalid_argument")
})

test_that("the 1.0.x setters of this family validate against the registry vocabulary", {
	expect_identical(EDI:::EDI_LIKELIHOOD_TESTING_TYPES[1L], "wald")
	expect_true(all(setdiff(EDI:::EDI_LIKELIHOOD_TESTING_TYPES, "wald") %in% EDI:::EDI_UNIFIED_FAMILY_SCHEMA$asymp$args$test$values))
	expect_identical(EDI:::EDI_LIKELIHOOD_TEST_VARIANCES, EDI:::EDI_UNIFIED_FAMILY_SCHEMA$asymp$args$variance$values)
	expect_identical(EDI:::EDI_LIKELIHOOD_INFORMATION_PREFERENCES,
		sub("^adaptive$", "auto", EDI:::EDI_UNIFIED_FAMILY_SCHEMA$asymp$args$information$values))
	expect_identical(EDI:::EDI_UNIFIED_FAMILY_SCHEMA$wald$args$information$values, EDI:::EDI_UNIFIED_FAMILY_SCHEMA$asymp$args$information$values)
	skip_on_cran()
	logit = unified_api_fixture_object("InferenceIncidLogRegr")
	expect_error(edi_test_removed_method(logit, "set_likelihood_test_variance")("sandwich"), "should be one of")
	expect_error(edi_test_removed_method(logit, "set_likelihood_test_variance")("robust"), class = "edi_unsupported_procedure")
	edi_test_removed_method(logit, "set_likelihood_test_variance")()
	expect_identical(edi_test_removed_method(logit, "get_likelihood_test_variance")(), "model")
	edi_test_removed_method(logit, "set_testing_type")("lr")
	expect_identical(edi_test_removed_method(logit, "get_testing_type")(), "lik_ratio")
	expect_error(edi_test_removed_method(logit, "set_testing_type")("bogus"), "not recognized")
	expect_true(all(edi_test_removed_method(logit, "get_supported_information_preferences")() %in% EDI:::EDI_LIKELIHOOD_INFORMATION_PREFERENCES))
})

test_that("the family's old-method files carry no literal choice list on a procedure argument (§4c static check)", {
	files = file.path(test_path("..", "..", "R"), c("unified_api_family_wald_asymp.R", "inference_all_abstract_asymp.R",
		"inference_all_abstract_asymp_lik.R", "inference_all_abstract_param_boot.R", "inference_ext_likelihood_test_memoization.R",
		"inference_ext_ci_inversion.R", "inference_ext_information_matrix.R", "inference_ext_bartlett_approx.R",
		"inference_ext_param_bootstrap_estimate.R", "inference_all_abstract_asymp_lik_std_mod_cache.R"))
	files = files[file.exists(files)]
	skip_if(length(files) == 0L, "package sources not available")
	for (f in files) {
		src = readLines(f, warn = FALSE)
		src = src[!grepl("^\\s*#", src)]
		expect_false(any(grepl("match\\.arg\\([^)]*,\\s*c\\(", src)), info = basename(f))
		expect_false(any(grepl("assert_?[cC]hoice\\([^,]+,\\s*c\\(", src)), info = basename(f))
		# a formals default that is a literal choice vector for match.arg()
		expect_false(any(grepl("(testing_type|information_preference|likelihood_test_variance)\\s*=\\s*c\\(\"", src)), info = basename(f))
		expect_false(any(grepl("match\\.arg\\(", src)), info = basename(f))
	}
})

test_that("registry completeness for the Wald, asymptotic and parametric-bootstrap families", {
	sch = EDI:::EDI_UNIFIED_FAMILY_SCHEMA
	for (fam in c("wald", "asymp", "param_bootstrap")) {
		s = sch[[fam]]
		expect_false(is.null(s), info = fam)
		expect_true(is.function(get(s$constructor, envir = asNamespace("EDI"))), info = fam)
		expect_setequal(names(formals(get(s$constructor, envir = asNamespace("EDI")))), names(s$args))
		for (nm in names(s$args)) {
			a = s$args[[nm]]
			expect_true(a$kind %in% c("choice", "count", "number", "flag", "seed", "object"), info = paste(fam, nm))
			expect_true(length(a$verbs) > 0L && all(a$verbs %in% c("estimate", "se", "pval", "ci")), info = paste(fam, nm))
			if (identical(a$kind, "choice")) expect_true(length(a$values) > 0L, info = paste(fam, nm))
		}
		hooks = get(fam, envir = EDI:::EDI_UNIFIED_FAMILIES)
		for (h in c("capability", "supported_values", "resolve", "one_sided")) expect_true(is.function(hooks[[h]]), info = paste(fam, h))
	}
	sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT
	for (cl in names(sup)) {
		e = sup[[cl]]
		if ("wald" %in% e$capabilities) {
			expect_true(length(e$wald_se_types) > 0L && "class_default" %in% e$wald_se_types, info = cl)
			expect_true(length(e$wald_df_types) > 0L, info = cl)
		}
		if ("likelihood_tests" %in% e$capabilities) {
			expect_true(length(e$testing_types) > 0L, info = cl)
			expect_true(length(e$information) > 0L, info = cl)
			expect_true(all(setdiff(e$testing_types, "wald") %in% EDI:::EDI_LIKELIHOOD_TESTING_TYPES), info = cl)
			expect_true(all(sub("^auto$", "adaptive", e$information) %in% sch$asymp$args$information$values), info = cl)
		}
		if ("parametric_likelihood_bootstrap" %in% e$capabilities) {
			expect_true(all(c("param_bootstrap:lik_ratio:pval", "param_bootstrap:lik_ratio:ci",
				"param_bootstrap:estimate:pval", "param_bootstrap:estimate:ci") %in% names(e$method_defaults)), info = cl)
		}
	}
})

test_that("a parametric-bootstrap LR interval records how each bound was found (a Wald bound is a checked bootstrap root)", {
	skip_on_cran()
	logit = unified_api_fixture_object("InferenceIncidLogRegr")
	ci = logit$compute_ci(procedure = edi_param_bootstrap(statistic = "lik_ratio", B = 39L, seed = 3L))
	d = attr(ci, "diagnostics")
	expect_named(d$ci_bound_source, c("lower", "upper"))
	expect_true(all(d$ci_bound_source %in% c("wald_seed_pval_at_alpha", "wald_seed_within_mc_tolerance", "expansion_point_pval_at_alpha",
		"expansion_point_within_mc_tolerance", "estimate", "outer_bracket", "bisection_root_tolerance", "bisection_within_mc_tolerance",
		"bisection_max_iterations")))
	# the seeds are the class's own Wald bounds
	wald = as.numeric(logit$compute_ci(procedure = edi_wald(se = "class_default")))
	seeded = startsWith(d$ci_bound_source, "wald_seed")
	expect_equal(as.numeric(ci)[seeded], wald[seeded])
	expect_identical(!is.null(d$bound_note), any(seeded))
})
