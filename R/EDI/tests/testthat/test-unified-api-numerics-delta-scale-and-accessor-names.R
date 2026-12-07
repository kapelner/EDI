# v1.1.0-TODO-299 (unified_procedure_api.md §4a; DECISION-v1.1.0-TODO-299j, -299k, -299l, -299m):
# edi_numerics() validates from its schema and reaches the memo key; na_policy is gone (NA handling
# is edi_control(na.rm = )); a nonzero delta is refused where the estimand is on a ratio scale, and
# delta = 0 there means no effect; the result accessors have their ruled names.

test_that("edi_numerics() is schema-validated and carried by edi_control()", {
	expect_s3_class(edi_numerics(), "edi_numerics")
	expect_error(edi_numerics(max_expansions = -1), class = "edi_invalid_argument")
	expect_error(edi_numerics(ci_search_seed = "nope"), class = "edi_invalid_argument")
	expect_error(edi_control(numerics = list(max_expansions = 3)), class = "edi_invalid_argument")
	ctl = edi_control(numerics = edi_numerics(max_expansions = 3L, zero_one_logit_clamp = 1e-6))
	expect_identical(EDI:::edi_unified_numerics_set(ctl), list(zero_one_logit_clamp = 1e-6, max_expansions = 3L))
	expect_identical(EDI:::edi_unified_ci_search_control(EDI:::edi_unified_numerics_set(ctl)), list(max_expansions = 3L))
	expect_false("fallback" %in% names(EDI:::EDI_UNIFIED_NUMERICS_SCHEMA))
})

test_that("numerics are part of the memo key", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	ols$clear_cache()
	invisible(ols$compute_ci(procedure = edi_wald()))
	n = ols$cache_size()["entries"]
	invisible(ols$compute_ci(procedure = edi_wald(), control = edi_control(numerics = edi_numerics(max_expansions = 3L))))
	expect_gt(ols$cache_size()["entries"], n)
})

test_that("na_policy is not a spec argument any more", {
	expect_false("na_policy" %in% names(formals(edi_bootstrap)))
	expect_false("na_policy" %in% names(EDI:::EDI_UNIFIED_FAMILY_SCHEMA$bootstrap$args))
	expect_true("na.rm" %in% names(formals(edi_control)))
})

test_that("a nonzero delta is refused on a ratio-scale estimand, and delta = 0 means no effect", {
	skip_on_cran()
	rr = unified_api_fixture_object("InferenceIncidGCompRiskRatio")
	skip_if(is.null(rr), "InferenceIncidGCompRiskRatio fixture unavailable")
	sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT$InferenceIncidGCompRiskRatio
	expect_false(sup$delta_shift_by_estimand$conditional)
	expect_identical(sup$no_effect_by_estimand$conditional, 1)
	err = tryCatch(rr$compute_pval(delta = 0.2, procedure = edi_jackknife_wald <- edi_wald(se = edi_jackknife())), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(rr$.__enclos_env__$private$cached_values$unsupported_procedure_reason, "delta_not_a_real_line_shift")
	p0 = rr$duplicate()$compute_pval(procedure = edi_wald(se = edi_jackknife()))
	expect_equal(as.numeric(p0), edi_test_removed_method(rr$duplicate(), "compute_jackknife_wald_two_sided_pval")(delta = 1))
	# a real-line class still takes any delta
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	expect_s3_class(ols$compute_pval(delta = 0.3, procedure = edi_wald()), "edi_result")
})

test_that("the accessors have their ruled names and the old names are not exported", {
	ex = getNamespaceExports("EDI")
	expect_true(all(c("procedure_used", "resampled_draws", "test_statistic", "estimated_bias", "edi_numerics") %in% ex))
	expect_false(any(c("spec", "draws", "statistic", "bias") %in% ex))
})
