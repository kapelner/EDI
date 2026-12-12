# v1.1.0-TODO-299 (unified_procedure_api.md §3, §4c, §6; Phase 1 review fixes): compute_estimate()
# keeps its 1.0.x call forms (positional estimate_only) and works on user subclasses defined outside
# the package; arithmetic on an edi_result gives plain numbers; spec arguments that do not apply to a
# verb are refused; testing types the estimand does not support are refused through the registry.

test_that("compute_estimate(TRUE) / compute_estimate(FALSE) still mean estimate_only", {
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	expect_identical(ols$compute_estimate(TRUE), ols$compute_estimate(estimate_only = TRUE))
	expect_identical(ols$compute_estimate(FALSE), ols$compute_estimate(estimate_only = FALSE))
	expect_false(inherits(ols$compute_estimate(TRUE), "edi_result"))
})

test_that("the verb works on a user subclass closed over the global environment", {
	ols = unified_api_fixture_object("InferenceContinOLS")
	des = ols$.__enclos_env__$private$des_obj
	My = R6::R6Class("MyOLSGlobalEnv", inherit = InferenceContinOLS, parent_env = globalenv(),
		public = list(compute_estimate = function(estimate_only = FALSE) super$compute_estimate(estimate_only = estimate_only)))
	m = My$new(des)
	expect_equal(m$compute_estimate(), ols$compute_estimate())
	e = m$compute_estimate(estimate_type = "raw")
	expect_s3_class(e, "edi_result")
	expect_equal(as.numeric(e), ols$compute_estimate())
	expect_equal(as.numeric(m$compute_ci(procedure = edi_wald())), as.numeric(ols$duplicate()$compute_ci(procedure = edi_wald())))
})

test_that("arithmetic and math on an edi_result give plain numbers; comparisons, [ and c() work", {
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	pv = ols$compute_pval(procedure = edi_wald())
	ci = ols$compute_ci(procedure = edi_wald())
	est = ols$compute_estimate(estimate_type = "raw")
	for (x in list(1 - pv, ci - est, est * 2, -est, round(pv, 3), log(pv), max(ci))) {
		expect_false(inherits(x, "edi_result"))
		expect_true(is.numeric(x))
		expect_null(attr(x, "spec"))
	}
	expect_identical(pv < 0.05, as.numeric(pv) < 0.05)
	expect_equal(1 - pv, 1 - as.numeric(pv))
	expect_equal(unname(ci[2] - ci[1]), diff(as.numeric(ci)))
	expect_false(inherits(c(pv, pv), "edi_result"))
})

test_that("spec arguments that do not apply to the verb are refused, defaults are fine", {
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	expect_error(ols$compute_se(procedure = edi_bootstrap(type = "percentile", B = 19)), class = "edi_invalid_argument")
	expect_error(ols$compute_pval(procedure = edi_randomization(pval_epsilon = 0.01, r = 19)), class = "edi_invalid_argument")
	expect_s3_class(ols$compute_se(procedure = edi_bootstrap(B = 19, seed = 1L)), "edi_result")
})

test_that("testing types the estimand does not support are refused through the registry", {
	skip_on_cran()
	o = unified_api_fixture_object("InferenceCountPoisson")
	skip_if(is.null(o), "InferenceCountPoisson fixture unavailable")
	sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT$InferenceCountPoisson
	expect_identical(sup$testing_types_by_estimand$marginal_mean_diff, "wald")
	expect_error(o$compute_ci(estimand = "marginal_mean_diff", procedure = edi_asymp(test = "score")), class = "edi_unsupported_procedure")
	expect_error(o$compute_pval(estimand = "marginal_mean_diff", procedure = edi_asymp(test = "lik_ratio")), class = "edi_unsupported_procedure")
	# the conditional estimand keeps them
	expect_s3_class(suppressWarnings(o$compute_ci(procedure = edi_asymp(test = "score"))), "edi_result")
})
