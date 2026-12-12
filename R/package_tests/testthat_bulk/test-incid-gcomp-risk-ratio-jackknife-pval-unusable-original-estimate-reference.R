library(testthat)
library(EDI)

# InferenceIncidGCompRiskRatio's compute_rr_jackknife_wald_two_sided_pval() has its own "original estimate
# must be finite and positive" guard, caching "jackknife_original_risk_ratio_unavailable" and returning NA --
# the identical guard/reason on the sibling compute_rr_jackknife_wald_confidence_interval() is already tested
# (test-incid-gcomp-risk-ratio-and-related-jackknife-and-m-out-of-n-bootstrap-reference.R, which only stubs
# compute_estimate() and calls the CONFIDENCE INTERVAL method), but the p-value method's own copy of this exact
# branch -- reached only with a valid (positive) null delta, since an invalid delta short-circuits earlier on a
# DIFFERENT reason -- had no test calling it.

rr_fx <- function(seed = 3L, n = 80L) {
	set.seed(seed)
	x <- rnorm(n)
	des <- DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x)); des$assign_w_to_all_subjects()
	w <- des$get_w(); y <- rbinom(n, 1, plogis(-0.6 + 0.7 * w + 0.4 * x)); des$add_all_subject_responses(y)
	InferenceIncidGCompRiskRatio$new(des, verbose = FALSE)
}

test_that("compute_rr_jackknife_wald_two_sided_pval: an unusable (non-positive) original risk-ratio estimate is nonestimable, with a valid delta", {
	# v1.1.0-TODO-299: the valid null is the verb's delta = 0 (RR = 1); a ratio-scale null such as the old 1.2 is
	# refused under DECISION-v1.1.0-TODO-299l. The verbs run on a work object, so the reason is read off the result.
	jk <- edi_wald(se = edi_jackknife())
	for (bad in list(-0.2, NA_real_, 0)) {
		inf <- rr_fx()
		unlockBinding("compute_estimate", inf); inf$compute_estimate <- function(estimate_only = FALSE) bad
		pv <- inf$compute_pval(delta = 0, procedure = jk)
		expect_true(is.na(pv), info = format(bad))
		expect_identical(attr(pv, "nonestimable_reason"), "jackknife_original_risk_ratio_unavailable", info = format(bad))
	}
})

test_that("a usable positive original estimate does not trip this guard at all", {
	inf <- rr_fx()
	pv <- inf$compute_pval(delta = 0, procedure = edi_wald(se = edi_jackknife()))   # old null 1 = verb delta 0 (DECISION-v1.1.0-TODO-299l)
	expect_true(is.finite(pv))
	expect_false(inf$is_nonestimable("any"))
})
