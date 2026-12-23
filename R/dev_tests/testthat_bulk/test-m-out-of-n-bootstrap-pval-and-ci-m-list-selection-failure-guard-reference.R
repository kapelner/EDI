library(testthat)
library(EDI)

# edi_test_removed_method(InferenceNonParamBootstrap, "compute_m_out_of_n_bootstrap_two_sided_pval")()/compute_m_out_of_n_bootstrap_confidence_interval():
# each has its OWN copy of the m-as-list data-adaptive-selection guard (distinct from the already-tested copy on
# approximate_m_out_of_n_bootstrap_distribution_beta_hat_T(), which hard stop()s -- these two instead cache the
# "m_out_of_n_m_selection_failed" nonestimable reason under either harden setting and return NA either way,
# never throwing). Neither method had any test calling it with m as a list.

fx <- function(seed = 1L, n = 60L) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); des$assign_w_to_all_subjects()
	w <- des$get_w(); des$add_all_subject_responses(rnorm(n) + 0.5 * w)
	InferenceAllSimpleAverageDiff$new(des, verbose = FALSE)
}

stub_failed_selection <- function(inf, m_optimal = NA_real_) {
	unlockBinding("select_optimal_m_out_of_n_bootstrap", inf)
	inf$select_optimal_m_out_of_n_bootstrap <- function(...) list(m_optimal = m_optimal)
	invisible(inf)
}

test_that("a real (unstubbed) list-m call succeeds end to end for both methods", {
	inf <- fx()
	# v1.1.0-TODO-299 (DECISION-v1.1.0-TODO-299ad (c)): the list-valued selector form was dropped; select the size
	# first, then pass it to the spec. Values differ from the 1.0.x list call by the seed stream only (the selector
	# draws from the session RNG, the verb from the object seed), so only the shape and finiteness are checked.
	m <- inf$select_optimal_m_out_of_n_bootstrap(B = 30, alpha = 0.1, show_progress = FALSE)$m_optimal
	pv <- inf$compute_pval(delta = 0, procedure = edi_bootstrap(m = m, B = 30), control = edi_control(show_progress = FALSE))
	expect_true(is.finite(pv) && pv >= 0 && pv <= 1)

	inf2 <- fx()
	m2 <- inf2$select_optimal_m_out_of_n_bootstrap(B = 30, alpha = 0.1, show_progress = FALSE)$m_optimal
	ci <- inf2$compute_ci(alpha = 0.1, procedure = edi_bootstrap(m = m2, B = 30), control = edi_control(show_progress = FALSE))
	expect_true(all(is.finite(ci)))
})
