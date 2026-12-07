library(testthat)
library(EDI)

# InferenceIncidGCompRiskRatio's compute_effect_pvalue() (the shared engine behind both compute_asymp_two_sided_pval()
# and compute_wald_two_sided_pval() for the RR estimand): delta must be strictly positive on the risk-ratio scale
# (delta = 0/negative is meaningless as a ratio null), rejected with an explicit error before any z-statistic is
# computed. Had no test calling either public wrapper with a non-positive delta on this estimand.

rr_fx <- function(seed = 3L, n = 80L) {
	set.seed(seed)
	x <- rnorm(n)
	des <- DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x)); des$assign_w_to_all_subjects()
	w <- des$get_w(); y <- rbinom(n, 1, plogis(-0.6 + 0.7 * w + 0.4 * x)); des$add_all_subject_responses(y)
	InferenceIncidGCompRiskRatio$new(des, verbose = FALSE)
}

# Missing null values must fail validation before the risk-ratio comparison (the shared delta guard's message,
# edi_guard_inference_test_arguments(), since v1.1.0-TODO-299).
test_that("missing delta is rejected by both risk-ratio p-value wrappers", {
	for (method in c("compute_asymp_two_sided_pval", "compute_wald_two_sided_pval")) {
		inf <- rr_fx()
		expect_error(edi_test_removed_method(inf, method)(delta = NA_real_), "Argument 'delta' contains missing values", fixed = TRUE, info = method)
	}
})
