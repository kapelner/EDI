library(testthat)
library(EDI)

# InferenceNonParamBootstrap$compute_subsampling_two_sided_pval()/compute_subsampling_confidence_interval(): each
# has its OWN copy of the b-as-list data-adaptive-selection guard (distinct from the already-tested copy on
# approximate_subsampling_distribution_beta_hat_T(), which hard stop()s -- these two instead cache the
# "subsampling_b_selection_failed" nonestimable reason under either harden setting and return NA either way,
# never throwing -- the exact same shape as the m-out-of-n bootstrap siblings covered last iteration). Neither
# method had any test calling it with b as a list.

fx <- function(seed = 1L, n = 60L) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); des$assign_w_to_all_subjects()
	w <- des$get_w(); des$add_all_subject_responses(rnorm(n) + 0.5 * w)
	InferenceAllSimpleAverageDiff$new(des, verbose = FALSE)
}

stub_failed_selection <- function(inf, b_optimal = NA_real_) {
	unlockBinding("select_optimal_b_subsampling", inf)
	inf$select_optimal_b_subsampling <- function(...) list(b_optimal = b_optimal)
	invisible(inf)
}

test_that("under harden = TRUE (the default), a failed b selection makes the p-value NA with the shared reason", {
	inf <- fx(); expect_true(inf$.__enclos_env__$private$harden)
	stub_failed_selection(inf)
	pv <- edi_result_strip(inf$compute_pval(delta = 0, procedure = edi_subsampling(B = 10, b = list()), control = edi_control(show_progress = FALSE)))
	expect_true(is.na(pv))
	expect_identical(inf$.__enclos_env__$private$cached_values$procedure_failure_reason[["subsampling"]], "subsampling_b_selection_failed")   # TODO-116: procedure failure, Wald intact
})

test_that("under harden = TRUE, a failed b selection makes the CI all-NA with the same reason, correctly-labelled alpha percentages", {
	inf <- fx()
	stub_failed_selection(inf)
	ci <- inf$compute_ci(alpha = 0.1, procedure = edi_subsampling(B = 10, b = list()), control = edi_control(show_progress = FALSE))
	expect_true(all(is.na(ci)))
	expect_identical(names(ci), c("5%", "95%"))
	expect_identical(inf$.__enclos_env__$private$cached_values$procedure_failure_reason[["subsampling"]], "subsampling_b_selection_failed")   # TODO-116: procedure failure, Wald intact
})

test_that("under harden = FALSE, both methods return typed nonestimable results", {
	inf <- fx()
	p <- inf$.__enclos_env__$private
	unlockBinding("harden", p); p$harden <- FALSE
	stub_failed_selection(inf)
	pv <- edi_result_strip(inf$compute_pval(delta = 0, procedure = edi_subsampling(B = 10, b = list()), control = edi_control(show_progress = FALSE)))
	expect_identical(pv, NA_real_)
	expect_identical(inf$.__enclos_env__$private$cached_values$procedure_failure_reason[["subsampling"]], "subsampling_b_selection_failed")   # TODO-116: procedure failure, Wald intact
	expect_false(isTRUE(inf$is_nonestimable("estimate")))

	inf2 <- fx()
	p2 <- inf2$.__enclos_env__$private
	unlockBinding("harden", p2); p2$harden <- FALSE
	stub_failed_selection(inf2)
	ci <- inf2$compute_ci(alpha = 0.1, procedure = edi_subsampling(B = 10, b = list()), control = edi_control(show_progress = FALSE))
	expect_true(all(is.na(ci)))
	expect_identical(names(ci), c("5%", "95%"))
	expect_identical(inf2$.__enclos_env__$private$cached_values$procedure_failure_reason[["subsampling"]], "subsampling_b_selection_failed")   # TODO-116: procedure failure, Wald intact
	expect_false(isTRUE(inf2$is_nonestimable("estimate")))
})

test_that("an empty selector result uses the same typed failure instead of an if-condition error", {
	for (harden in c(TRUE, FALSE)) {
		inf <- fx()
		if (!harden) {
			p <- inf$.__enclos_env__$private
			unlockBinding("harden", p); p$harden <- FALSE
		}
		stub_failed_selection(inf, numeric(0))
		expect_identical(edi_result_strip(inf$compute_pval(procedure = edi_subsampling(B = 10, b = list()), control = edi_control(show_progress = FALSE))), NA_real_)
		expect_identical(inf$.__enclos_env__$private$cached_values$procedure_failure_reason[["subsampling"]], "subsampling_b_selection_failed")   # TODO-116: procedure failure, Wald intact
	}
})

test_that("a real (unstubbed) list-b call succeeds end to end for both methods", {
	inf <- fx()
	pv <- inf$compute_pval(delta = 0, procedure = edi_subsampling(B = 30, b = list(B = 30, alpha = 0.1)), control = edi_control(show_progress = FALSE))
	expect_true(is.finite(pv) && pv >= 0 && pv <= 1)

	inf2 <- fx()
	ci <- inf2$compute_ci(alpha = 0.1, procedure = edi_subsampling(B = 30, b = list(B = 30, alpha = 0.1)), control = edi_control(show_progress = FALSE))
	expect_true(all(is.finite(ci)))
})
