library(testthat)
library(EDI)

# edi_test_removed_method(InferenceNonParamBootstrap, "approximate_m_out_of_n_bootstrap_distribution_beta_hat_T")(): when m is passed as a
# LIST (data-adaptive mode), it delegates to select_optimal_m_out_of_n_bootstrap() and asserts the chosen
# m_optimal is finite before using it, erroring with "m-out-of-n bootstrap m selection failed." otherwise --
# the exact same shape as the already-tested PRW subsampling b-as-list guard
# (test-prw-subsampling-b-list-optimal-selection-failure-guard-reference.R), but this m-out-of-n sibling had no
# test calling it with m as a list at all.

fx <- function(seed = 1L, n = 60L) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); des$assign_w_to_all_subjects()
	w <- des$get_w(); des$add_all_subject_responses(rnorm(n) + 0.5 * w)
	InferenceAllSimpleAverageDiff$new(des, verbose = FALSE)
}

test_that("a real (unstubbed) list-m call succeeds end to end and returns B finite draws", {
	inf <- fx()
	# v1.1.0-TODO-299 (DECISION-v1.1.0-TODO-299ad (c)): the list-valued selector form was dropped; select the size
	# first, then pass it to the spec. Values differ from the 1.0.x list call by the seed stream only (the selector
	# draws from the session RNG, the verb from the object seed), so only the shape and finiteness are checked.
	m <- inf$select_optimal_m_out_of_n_bootstrap(B = 15, alpha = 0.1, show_progress = FALSE)$m_optimal
	d <- resampled_draws(inf$compute_ci(procedure = edi_bootstrap(m = m, B = 15), control = edi_control(show_progress = FALSE)))
	expect_length(d, 15L)
	expect_true(all(is.finite(d)))
})
