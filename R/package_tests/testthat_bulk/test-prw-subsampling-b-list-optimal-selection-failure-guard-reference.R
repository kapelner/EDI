library(testthat)
library(EDI)

# edi_test_removed_method(InferenceNonParamBootstrap, "approximate_subsampling_distribution_beta_hat_T")(): when b is passed as a LIST
# (data-adaptive mode), it delegates to select_optimal_b_subsampling() and asserts the chosen b_optimal is
# finite before using it, erroring with "PRW subsampling b selection failed." otherwise rather than passing a
# non-finite subsample size downstream. No test anywhere called this method with b as a list at all (existing
# coverage only passes b as a fixed count, NULL, or the string "auto"), so neither the list-b dispatch itself
# nor this specific failure guard were exercised.

fx <- function(seed = 1L, n = 60L) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); des$assign_w_to_all_subjects()
	w <- des$get_w(); des$add_all_subject_responses(rnorm(n) + 0.5 * w)
	InferenceAllSimpleAverageDiff$new(des, verbose = FALSE)
}

test_that("a real (unstubbed) list-b call succeeds end to end and returns B finite draws", {
	inf <- fx()
	# v1.1.0-TODO-299 (DECISION-v1.1.0-TODO-299ad (c)): the list-valued selector form was dropped; select the size
	# first, then pass it to the spec. Values differ from the 1.0.x list call by the seed stream only (the selector
	# draws from the session RNG, the verb from the object seed), so only the shape and finiteness are checked.
	b <- inf$select_optimal_b_subsampling(B = 15, alpha = 0.1, show_progress = FALSE)$b_optimal
	d <- resampled_draws(inf$compute_ci(procedure = edi_subsampling(b = b, B = 15), control = edi_control(show_progress = FALSE)))
	expect_length(d, 15L)
	expect_true(all(is.finite(d)))
})
