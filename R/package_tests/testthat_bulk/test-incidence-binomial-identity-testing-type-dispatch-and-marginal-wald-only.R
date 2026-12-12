library(testthat)
library(EDI)

# docs-claims audit, finding docs-claims-dfdd8a4b7 (InferenceIncidBinomialIdentityRiskDiff):
#   - compute_asymp_confidence_interval() / compute_asymp_two_sided_pval() are
#     dispatched by testing_type for the conditional estimand;
#   - under a marginal estimand testing_type is always "wald" (the only value
#     set_estimand() permits there).

identity_fixture <- function() {
	set.seed(11); n <- 60L
	des <- DesignFixediBCRD$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n), x2 = rnorm(n)))
	des$overwrite_all_subject_assignments(rep(c(0, 1), length.out = n))
	w <- des$get_w()
	des$add_all_subject_responses(rbinom(n, 1, 0.3 + 0.2 * w))
	des
}

test_that("binomial identity: asymp p-value and CI follow testing_type (score, gradient, lik_ratio)", {
	des <- identity_fixture()
	wald <- InferenceIncidBinomialIdentityRiskDiff$new(des, verbose = FALSE)
	p_wald <- edi_result_strip(wald$compute_pval(procedure = edi_wald()))
	for (tt in c("score", "gradient", "lik_ratio")) {
		inf <- InferenceIncidBinomialIdentityRiskDiff$new(des, verbose = FALSE)
		edi_test_removed_method(inf, "set_testing_type")(tt)
		p <- edi_result_strip(inf$compute_pval(procedure = tt))
		ci <- edi_result_strip(inf$compute_ci(procedure = tt))
		expect_true(is.finite(p), info = tt)
		expect_identical(p, edi_test_removed_method(inf, paste0("compute_", tt, "_two_sided_pval"))(), info = tt)
		expect_identical(ci, edi_test_removed_method(inf, paste0("compute_", tt, "_confidence_interval"))(), info = tt)
		expect_false(isTRUE(all.equal(p, p_wald)), info = tt)
	}
})

