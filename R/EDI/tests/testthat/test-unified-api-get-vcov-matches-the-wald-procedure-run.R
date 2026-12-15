# DECISION-v1.1.0-TODO-298d (c) (owner 2026-12-15: "it should be the same as what the user actually ran in the test"):
# get_vcov(procedure = ) is the coefficient covariance behind the Wald SE of that procedure, so its treatment entry
# is compute_se(procedure = )^2 for the same procedure; "auto" is the default edi_wald() of the verbs.

test_that("get_vcov(procedure) has compute_se(procedure)^2 as its treatment entry, for the default, model-based and HC3 SEs", {
	skip_on_cran()
	for (cl in c("InferenceContinOLS", "InferenceIncidLogRegr", "InferenceCountPoisson")) {
		inf = unified_api_fixture_object(cl)
		for (pr in list("auto", edi_wald(se = "class_default"), edi_wald(se = "HC3"), edi_wald(se = "HC0"))) {
			V = inf$get_vcov(pr)
			se = if (identical(pr, "auto")) inf$compute_se() else inf$compute_se(procedure = pr)
			expect_equal(sqrt(V["treatment", "treatment"]), as.numeric(se), tolerance = 1e-8, info = paste(cl, format(pr)))
			expect_equal(V, t(V), tolerance = 1e-10, info = cl)
			expect_identical(rownames(V), names(inf$get_coefficients()), info = cl)
		}
		# the default is the sandwich on these (tier 1-2) classes, so it differs from the model-based matrix
		expect_false(isTRUE(all.equal(inf$get_vcov(), inf$get_vcov(edi_wald(se = "class_default")))), info = cl)
	}
})

test_that("get_vcov() on OLS: model-based is vcov(lm()), HC3 is the textbook sandwich", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")
	priv = ols$.__enclos_env__$private
	V0 = ols$get_vcov(edi_wald(se = "class_default"))
	p = EDI:::edi_full_fit_pieces(ols, priv)
	expect_equal(V0, p$vcov)
	V3 = ols$get_vcov(edi_wald(se = "HC3"))
	expect_equal(sqrt(diag(V3))[["treatment"]], as.numeric(ols$compute_se(procedure = edi_wald(se = "HC3"))), tolerance = 1e-10)
})

test_that("a standard error the class does not offer is refused; a non-Wald procedure is an invalid argument", {
	skip_on_cran()
	wb = unified_api_fixture_object("InferenceSurvivalWeibullRegr")
	expect_error(wb$get_vcov(edi_wald(se = "HC3")), class = "edi_unsupported_procedure")
	expect_equal(sqrt(wb$get_vcov()["treatment", "treatment"]), as.numeric(wb$compute_se()), tolerance = 1e-8)
	ols = unified_api_fixture_object("InferenceContinOLS")
	expect_error(ols$get_vcov(edi_bootstrap()), class = "edi_invalid_argument")
	expect_error(ols$get_vcov("HC3"), class = "edi_invalid_argument")
})

test_that("no matrix that would disagree with the reported SE: a G-computation class is refused, a model-free class is NULL", {
	skip_on_cran()
	g = unified_api_fixture_object("InferenceIncidGCompRiskDiff")
	expect_error(g$get_vcov(), class = "edi_unsupported_procedure")
	expect_null(unified_api_fixture_object("InferenceSurvivalLogRank")$get_vcov())
})
