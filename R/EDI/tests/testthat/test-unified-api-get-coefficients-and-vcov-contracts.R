# v1.1.0-TODO-298 part 1 (release_v1_1_0.md) / unified_procedure_api.md TODO-8: the public accessors
# get_coefficients() and get_vcov() on the root inference class, and the CI columns of the no-argument
# get_summary() table. Contracts: named numeric vector / square symmetric matrix with the same names, NULL on a
# model-free class, agreement with the printed table and with the class's own fit, never an error.

gcv_classes = c("InferenceContinOLS", "InferenceIncidLogRegr", "InferenceCountPoisson", "InferenceSurvivalWeibullRegr",
	"InferenceSurvivalCoxPHRegr", "InferenceIncidKKModifiedPoisson")

test_that("get_coefficients() and get_vcov() are exported methods of the root class", {
	skip_on_cran()
	for (nm in c("get_coefficients", "get_vcov")) expect_true(is.function(Inference$public_methods[[nm]]), info = nm)
	ols = unified_api_fixture_object("InferenceContinOLS")
	expect_true(is.function(ols$get_coefficients))
	expect_true(is.function(ols$get_vcov))
})

test_that("get_coefficients() / get_vcov() return a named vector and a matching symmetric matrix", {
	skip_on_cran()
	for (cl in gcv_classes) {
		inf = unified_api_fixture_object(cl)
		cf = inf$get_coefficients()
		V = inf$get_vcov()
		expect_true(is.numeric(cf) && !is.null(names(cf)) && all(is.finite(cf)), info = cl)
		expect_true("treatment" %in% names(cf), info = cl)
		expect_true(is.matrix(V), info = cl)
		expect_identical(dim(V), c(length(cf), length(cf)), info = cl)
		expect_identical(rownames(V), names(cf), info = cl)
		expect_identical(colnames(V), names(cf), info = cl)
		expect_equal(V, t(V), tolerance = 1e-8, info = cl)
		expect_true(all(diag(V) > 0), info = cl)
	}
})

test_that("get_coefficients() / get_vcov() agree with the class's own fit and the printed table", {
	skip_on_cran()
	for (cl in gcv_classes) {
		inf = unified_api_fixture_object(cl)
		cf = inf$get_coefficients()
		V = inf$get_vcov()
		# the treatment entry is the class's estimate and its SE is the class's Wald SE
		expect_equal(unname(cf["treatment"]), as.numeric(inf$compute_estimate()), tolerance = 1e-8, info = cl)
		out = capture.output(tab <- inf$get_summary())
		expect_identical(rownames(tab), names(cf), info = cl)
		expect_equal(unname(tab[, 1L]), unname(cf), tolerance = 1e-10, info = cl)
		cov_rows = setdiff(names(cf), "treatment")
		# DECISION-v1.1.0-TODO-294u (d): where the default Wald SE is a sandwich type (the tier-1 / tier-2 classes), every
		# row of the no-argument table is that sandwich covariance's (the engine's matrix) and the header names it
		if (!is.null(attr(tab, "se_header"))) {
			sup = EDI:::edi_unified_class_support(inf) %||% EDI:::edi_unified_live_support(inf)
			fit = EDI:::edi_unified_wald_sandwich_fit(inf, inf$.__enclos_env__$private, EDI:::edi_unified_wald_auto_se(inf, sup)$se)
			V = EDI:::edi_summary_align_vcov(fit, cf)
			expect_equal(unname(tab["treatment", 2L]), as.numeric(inf$compute_se()), tolerance = 1e-8, info = cl)
		} else {
			expect_equal(unname(tab["treatment", 2L]), as.numeric(inf$compute_se(procedure = edi_wald(se = "class_default"))), tolerance = 1e-8, info = cl)
		}
		expect_equal(unname(tab[cov_rows, 2L]), unname(sqrt(diag(V))[cov_rows]), tolerance = 1e-8, info = cl)
	}
})

test_that("a Cox / Weibull / logistic fit's coefficient vector is its own fit, not a placeholder slot", {
	skip_on_cran()
	cox = unified_api_fixture_object("InferenceSurvivalCoxPHRegr")
	# no intercept in a Cox fit: the coefficient vector has no placeholder entry
	expect_false("(Intercept)" %in% names(cox$get_coefficients()))
	expect_identical(names(cox$get_coefficients()), c("treatment", "x1", "x2"))
	expect_identical(dim(cox$get_vcov()), c(3L, 3L))
	wb = unified_api_fixture_object("InferenceSurvivalWeibullRegr")
	expect_identical(names(wb$get_coefficients()), c("(Intercept)", "treatment", "x1", "x2"))
	# the Weibull vcov is the coefficient block (the log scale is not a coefficient)
	expect_identical(dim(wb$get_vcov()), c(4L, 4L))
})

test_that("get_coefficients() / get_vcov() are NULL on a model-free class and never error", {
	skip_on_cran()
	lr = unified_api_fixture_object("InferenceSurvivalLogRank")
	expect_null(lr$get_coefficients())
	expect_null(lr$get_vcov())
	km = unified_api_fixture_object("InferenceSurvivalKMDiff")
	expect_null(km$get_coefficients())
	expect_null(km$get_vcov())
	# a randomization-only class
	d = unified_api_fixture_design("continuous")
	rc = InferenceRandCustom$new(d, custom_randomization_statistic_function = function(y, w, dead) mean(y[w == 1]) - mean(y[w == 0]))
	expect_null(rc$get_coefficients())
	expect_null(rc$get_vcov())
})

test_that("the no-argument get_summary() table carries the treatment CI of the class's Wald interval", {
	skip_on_cran()
	for (cl in c("InferenceContinOLS", "InferenceIncidLogRegr", "InferenceCountPoisson", "InferenceSurvivalCoxPHRegr")) {
		inf = unified_api_fixture_object(cl)
		out = capture.output(tab <- inf$get_summary())
		expect_identical(colnames(tab)[5:6], c("95% lower", "95% upper"), info = cl)
		# the default Wald's interval where the table is the default sandwich's (DECISION-v1.1.0-TODO-294u), else the class's own
		ci = as.numeric(inf$compute_ci(alpha = 0.05, procedure = if (is.null(attr(tab, "se_header"))) edi_wald(se = "class_default") else edi_wald()))
		expect_equal(unname(tab["treatment", 5:6]), ci, tolerance = 1e-8, info = cl)
		# every other row is est -/+ q * SE with the table's own reference distribution
		expect_true(all(tab[, 5L] < tab[, 1L] & tab[, 6L] > tab[, 1L]), info = cl)
	}
})

test_that("the covariate rows' CI columns use t quantiles when the class has a finite df", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")
	out = capture.output(tab <- ols$get_summary())
	# the reference distribution of the table: the default Wald's (Bell-McCaffrey t for OLS since DECISION-v1.1.0-TODO-294u)
	df = test_statistic(ols$compute_pval())$df
	expect_true(is.finite(df))
	q = stats::qt(0.975, df)
	expect_equal(unname(tab["x1", 6L] - tab["x1", 5L]), unname(2 * q * tab["x1", 2L]), tolerance = 1e-10)
	lg = unified_api_fixture_object("InferenceIncidLogRegr")
	out = capture.output(tab <- lg$get_summary())
	expect_equal(unname(tab["x1", 6L] - tab["x1", 5L]), unname(2 * stats::qnorm(0.975) * tab["x1", 2L]), tolerance = 1e-10)
})
