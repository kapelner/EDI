# v1.1.0-TODO-299 (unified_procedure_api.md TODO-2, §4c): the spec constructors validate only from the
# family schema (edi_invalid_argument), and the verbs refuse values the class-support table does not
# list (edi_unsupported_procedure / edi_estimand_not_supported / edi_estimate_type_*), with messages
# built from the registry.

test_that("every choice argument of every spec constructor rejects a value outside the schema", {
	schema = EDI:::EDI_UNIFIED_FAMILY_SCHEMA
	for (family in names(schema)) {
		ctor = get(schema[[family]]$constructor, envir = asNamespace("EDI"))
		for (nm in names(schema[[family]]$args)) {
			a = schema[[family]]$args[[nm]]
			if (a$kind %in% c("choice")) {
				err = tryCatch(do.call(ctor, stats::setNames(list("not_a_legal_value"), nm)), error = function(e) e)
				expect_s3_class(err, "edi_invalid_argument")
				expect_identical(err$argument, nm)
				expect_true(all(a$values %in% err$legal), info = paste(family, nm))
			}
			if (a$kind %in% c("count", "seed")) {
				expect_error(do.call(ctor, stats::setNames(list(-3), nm)), class = "edi_invalid_argument", info = paste(family, nm))
			}
		}
		expect_error(do.call(ctor, list(not_an_argument = 1)), "unused argument|has no argument")
		# defaults construct
		expect_s3_class(ctor(), "edi_spec")
	}
	expect_error(edi_control(cache_limit = -1), class = "edi_invalid_argument")
	expect_identical(edi_wald(se = "CR2")$args$se, "CR2b")
})

test_that("the constructors' checks are the checkmate assertions generated from the schema", {
	a = EDI:::EDI_UNIFIED_FAMILY_SCHEMA$bootstrap$args$type
	chk = EDI:::edi_schema_assertion(a)
	expect_true(chk("percentile"))
	expect_true(chk("auto"))
	expect_type(chk("nope"), "character")
	expect_true(EDI:::edi_schema_assertion(EDI:::EDI_UNIFIED_FAMILY_SCHEMA$bootstrap$args$B)(99L))
})

test_that("the verbs refuse what the class registry does not list", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")
	err = tryCatch(ols$compute_ci(procedure = edi_exact()), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	err = tryCatch(ols$compute_pval(procedure = edi_asymp(test = "native")), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_match(conditionMessage(err), "class registry lists")
	expect_match(conditionMessage(err), "lik_ratio")
	expect_error(ols$compute_ci(estimand = "risk_difference"), class = "edi_estimand_not_supported")
	pooled = unified_api_fixture_object("InferenceAllSimpleMeanDiffPooledVar")
	expect_false("param_bootstrap" %in% EDI:::EDI_UNIFIED_CLASS_SUPPORT$InferenceAllSimpleMeanDiffPooledVar$estimate_types)
	expect_error(pooled$compute_ci(estimate_type = "param_bootstrap"), class = "edi_estimate_type_not_supported")
	expect_error(ols$compute_ci(estimate_type = "not_a_type"), class = "edi_invalid_argument")
	expect_error(ols$compute_ci(estimate_type = "jackknife_bc", procedure = edi_wald()), class = "edi_estimate_type_wald_unsupported")
	expect_error(ols$compute_pval(estimate_type = "jackknife_bc", procedure = edi_bootstrap(B = 19)), class = "edi_estimate_type_nested_resampling")
	expect_error(ols$compute_se(procedure = edi_randomization()), class = "edi_unsupported_procedure")
	# v1.1.0-TODO-294 TODO-2 (2026-12-06): OLS takes the HC types now; a CR type on its non-cluster
	# fixture is still refused (cluster_design predicate), and so is an HC type on a class whose tier has
	# not shipped or does not offer (tier 3 likelihood: HC0 / HC1 only since v1.1.0-TODO-294 TODO-5, so HC2 is refused).
	expect_error(ols$compute_ci(procedure = edi_wald(se = "CR1")), class = "edi_unsupported_procedure")
	lik_fit = unified_api_fixture_object("InferencePropBetaRegr")
	expect_error(lik_fit$compute_ci(procedure = edi_wald(se = "HC2")), class = "edi_unsupported_procedure")
	expect_error(ols$compute_ci(procedure = edi_bootstrap(type = "centered")), class = "edi_unsupported_procedure")
	expect_error(ols$compute_ci(procedure = edi_bootstrap(weights = "bayesian", type = "smoothed")), class = "edi_unsupported_procedure")
	expect_error(ols$compute_ci(alpha = 1.5), class = "edi_invalid_argument")
	expect_error(ols$compute_pval(alternative = "sideways"), class = "edi_invalid_argument")
	expect_error(ols$compute_ci(procedure = "not_a_procedure"), class = "edi_invalid_argument")
	expect_error(ols$compute_ci(procedure = edi_rand_bootstrap(resample = "within_blocks")), class = "edi_unsupported_procedure")
})

test_that("one-sided p-values are refused where no signed statistic exists (Bartlett) and wired elsewhere", {
	skip_on_cran()
	# Phase 2 (families (a), (d); DECISION-v1.1.0-TODO-299a): Wald is one-sided now; the Bartlett-corrected
	# likelihood-ratio tests have no signed statistic and refuse.
	lr = unified_api_fixture_object("InferenceIncidLogRegr")
	skip_if(is.null(lr), "InferenceIncidLogRegr fixture unavailable")
	err = tryCatch(lr$compute_pval(alternative = "greater", procedure = edi_asymp(test = "lik_ratio_bartlett_approx", B = 19L, seed = 1L)),
		error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(lr$.__enclos_env__$private$cached_values$unsupported_procedure_reason, "one_sided_not_supported")
	ols = unified_api_fixture_object("InferenceContinOLS")
	pw = ols$compute_pval(alternative = "greater", procedure = edi_wald())
	expect_identical(attr(pw, "alternative"), "greater")
	p = ols$compute_pval(alternative = "greater", procedure = edi_randomization(r = 99, seed = 1L))
	ols$set_seed(1L); set.seed(1L)
	expect_equal(as.numeric(p), edi_test_removed_method(ols, "compute_rand_two_sided_pval")(r = 99, alternative = "greater", show_progress = FALSE))
	expect_identical(attr(p, "alternative"), "greater")
})

test_that("the unified verbs and specs carry no literal choice lists of their own (§4c static check)", {
	files = file.path(test_path("..", "..", "R"), c("unified_api_verbs.R", "unified_api_registry.R", "unified_api_result.R"))
	files = files[file.exists(files)]
	skip_if(length(files) == 0L, "package sources not available")
	for (f in files) {
		src = readLines(f)
		expect_false(any(grepl("match\\.arg\\([^)]*c\\(|assert_?[cC]hoice\\([^,]+,\\s*c\\(", src)), info = basename(f))
	}
})
