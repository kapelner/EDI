# Untested-code audit, 2026-12-22: covers R/EDI/R/inference_suite.R:6300-6300 (get_results; region
# unt-7aef326acbcb).
# Reference: The documented contract of get_results(): the long table that run_all_inference()
# returned, and with drop_result = TRUE the same table minus the 'result' list column. The estimate
# is checked against the closed-form difference in arm means.
# Verified on commit 95196c7b25d0 under pkgload::load_all(compile = FALSE): passed; executed 1 of 1
# target lines (8.1 s).

library(testthat)
library(EDI)

test_that("InferenceSuite$get_results() returns the long table, and drop_result = TRUE removes only the result list column", {
	set.seed(6300L)
	n <- 40L
	X <- data.frame(x1 = rnorm(n))
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	y <- 1 + 0.7 * w + rnorm(n)
	des$add_all_subject_responses(y)
	suite <- InferenceSuite$new(des)
	invisible(utils::capture.output(res <- suppressWarnings(suppressMessages(suite$run_all_inference(
		screen = TRUE, html = FALSE, plots = FALSE, pdf = FALSE, save_results_as_JSON = FALSE,
		classes = "InferenceAllSimpleMeanDiffPooledVar", procedures = list(wald = edi_wald()), num_cores = 1L,
		output_dir = tempdir())))))

	long <- suite$get_results()
	expect_true(is.data.frame(long))
	expect_true("result" %in% names(long))
	expect_identical(long, res$results)

	dropped <- suite$get_results(drop_result = TRUE)
	expect_true(is.data.frame(dropped))
	expect_false("result" %in% names(dropped))
	expect_identical(names(dropped), setdiff(names(long), "result"))
	expect_identical(nrow(dropped), nrow(long))
	for (nm in names(dropped)) expect_identical(dropped[[nm]], long[[nm]], info = nm)

	# The estimate row is the difference in arm means (closed form).
	i_est <- which(dropped$inference_class == "InferenceAllSimpleMeanDiffPooledVar" & dropped$quantity == "estimate")
	expect_length(i_est, 1L)
	expect_equal(as.numeric(dropped$value[[i_est]]), mean(y[w == 1]) - mean(y[w == 0]), tolerance = 1e-10)
})
