# v1.1.0-TODO-299 plan TODO-8 (unified_procedure_api.md §7), the part built so far: get_summary(procedure = ) returns a
# "treatment" row whose Estimate / SE / p-value / CI come from the four verbs with the same procedure and whose
# `procedure` column names the resolved spec. The beta_j rows that follow it on a class with a full fit (v1.1.0-TODO-298
# part 3, built by TODO-8) are tested in test-unified-api-summary-beta-rows-*.R; here the treatment row is read by name
# (the table used to be one row, so these expectations were updated when the beta_j rows landed).

test_that("get_summary(procedure = edi_wald()) matches compute_estimate / se / pval / ci", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	tab = NULL
	expect_output(tab <- ols$get_summary(alpha = 0.1, procedure = edi_wald()), "treatment")
	expect_true("treatment" %in% rownames(tab))
	ci = ols$compute_ci(alpha = 0.1, procedure = edi_wald())
	expect_equal(tab["treatment", "Estimate"], as.numeric(ols$compute_estimate()))
	expect_equal(tab["treatment", "Std. Error"], as.numeric(ols$compute_se(procedure = edi_wald())))
	expect_equal(tab["treatment", "p-value"], as.numeric(ols$compute_pval(procedure = edi_wald())))
	expect_equal(c(tab["treatment", "90% lower"], tab["treatment", "90% upper"]), as.numeric(ci))
	expect_identical(tab["treatment", "procedure"], format(procedure_used(ci)))
	# no verb failed (the beta_j rows may add their own "covariate rows: ..." footnote)
	expect_false(any(grepl("^(CI|p-value|SE): ", attr(tab, "notes"))))
})

test_that("a randomization procedure fills only the treatment row, with the same seed as the verbs", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	sp = edi_randomization(r = 199, seed = 5L)
	tab = NULL
	expect_output(tab <- ols$get_summary(procedure = sp), "treatment")
	expect_true("treatment" %in% rownames(tab))
	expect_equal(tab["treatment", "p-value"], as.numeric(ols$compute_pval(procedure = sp)))
	expect_match(tab["treatment", "procedure"], "randomization")
})
