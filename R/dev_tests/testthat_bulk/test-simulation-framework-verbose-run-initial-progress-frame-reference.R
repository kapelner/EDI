# Untested-code audit, 2026-12-16: covers R/EDI/R/simulations_framework.R:1896-1921 (run; region
# unt-7d24195659aa).
# Reference: Progress-frame text from .draw_simulation_progress_bars
# (simulations_framework.R:3827-3839) for the counters set at 1904-1908. Estimates and p-values are
# checked against the closed-form difference in means and stats::t.test (Welch), as in
# test-simulation-serial-custom-dgp-resume-reference.R.
# Verified on commit 32bcaef6b578 under pkgload::load_all(compile = FALSE): passed; executed 17 of 21
# target lines (4.9 s).

library(testthat)
library(EDI)

test_that("a verbose serial run draws the initial multi-line progress frame at rep 1, DGP 1, task 0 and still returns Welch-exact results", {
	folder <- tempfile("edi_verbose_progress_")
	dir.create(folder)
	on.exit(unlink(folder, recursive = TRUE), add = TRUE)
	filename <- file.path(folder, "results.csv")
	n_subj <- 8L
	n_rep <- 2L
	dgp <- function(n, p, rep) {
	  list(X = data.frame(x = seq_len(n)), w = rep(c(0L, 1L), n / 2L),
	    y = as.vector(rbind(c(-1, 0, 1, 2), c(1, 3, 4, 7) + .25 * rep)),
	    true_estimand = 2)
	}
	sim <- SimulationFramework$new(response_type = "continuous",
	  design_classes_and_params = list(DesignFixedBernoulli),
	  inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
	  inference_procedures = "wald", quantities = c("estimate", "pval"),
	  alpha = .1, n = n_subj, p = 1L, betaT = 0,
	  Nrep_W = n_rep, Nrep_Y_w = 1L, num_cores = 1L, seed = 1642L,
	  custom_dgp = dgp, results_filename = filename,
	  continue_from_last_result_row = FALSE, save_to_disk_every_n_rep = 1L,
	  verbose = TRUE, turn_off_asserts_for_speed = TRUE)
	out <- capture.output(suppressMessages(sim$run()), type = "message")
	all_out <- paste(out, collapse = "\n")
	# Initial frame drawn by the verbose setup block: rep 1 of 2, the single DGP cell, no task done yet,
	# and no ETA because nothing has finished.
	expect_true(grepl("W-Rep 1/2 Overall", all_out, fixed = TRUE))
	expect_true(grepl("DGP 1/1", all_out, fixed = TRUE))
	expect_true(grepl("Des/Inf 0/[0-9]+", all_out))
	expect_true(grepl("Status: Estimating...", all_out, fixed = TRUE))
	# The final frame from .finish_run reports completion.
	expect_true(grepl("Status: Completed.", all_out, fixed = TRUE))
	expect_true(grepl("W-Rep 2/2 Overall", all_out, fixed = TRUE))
	# The progress bar does not change the results: estimate and p-value equal Welch's t-test.
	raw <- SimulationFrameworkReport$new(sim)$get_results()
	ests <- raw[raw$quantity == "estimate"][order(rep)]
	pvals <- raw[raw$quantity == "pval"][order(rep)]
	expect_identical(sort(unique(raw$rep)), seq_len(n_rep))
	expected <- lapply(seq_len(n_rep), function(r) {
	  treated <- c(1, 3, 4, 7) + .25 * r
	  control <- c(-1, 0, 1, 2)
	  list(est = mean(treated) - mean(control), p = stats::t.test(treated, control)$p.value)
	})
	# Tolerance 1e-12: both are closed-form computations on the same eight numbers.
	expect_equal(ests$value, vapply(expected, `[[`, numeric(1L), "est"), tolerance = 1e-12)
	expect_equal(pvals$value, vapply(expected, `[[`, numeric(1L), "p"), tolerance = 1e-12)
})
