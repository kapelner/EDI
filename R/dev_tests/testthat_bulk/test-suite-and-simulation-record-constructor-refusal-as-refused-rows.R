library(testthat)
library(EDI)

# v1.0.7-TODO-286: a class whose constructor refuses the design it is given (KK quantile regression at tau != 0.5 with
# matched pairs) gives `refused` rows in InferenceSuite and in SimulationFramework. The simulation's planning design has
# no pairs, so the refusal first appears in a replication; it must not stop the run, also under stop_on_error = TRUE.

skip_if_not_installed("quantreg")
refusal_reason <- "kk_quantile_pairs_require_median"

test_that("InferenceSuite's task runner records the refusal on every row", {
	set.seed(1); n <- 40L
	d <- DesignSeqOneByOneKK14$new(response_type = "continuous", n = n, verbose = FALSE)
	X <- data.frame(x = rnorm(n))
	for (i in seq_len(n)) d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	d$add_all_subject_responses(X$x + rnorm(n))
	rows <- EDI:::run_all_inference_one_class("InferenceContinKKQuantileRegrOneLik", d, list(tau = 0.25), 0.05, "kk14",
		"continuous", method = "wald")
	expect_setequal(rows$quantity, c("estimate", "se", "pval", "ci"))
	expect_true(all(rows$status == "refused"))
	expect_true(all(rows$reason == refusal_reason))
	expect_true(all(is.na(rows$value)))
})

test_that("SimulationFramework records refused rows and finishes the other classes", {
	f <- tempfile(fileext = ".csv.bz2")
	on.exit(unlink(f), add = TRUE)
	sim <- SimulationFramework$new(response_type = "continuous",
		design_classes_and_params = list(DesignSeqOneByOneKK14 = list()),
		inference_classes_and_params = list(InferenceContinKKQuantileRegrOneLik = list(tau = 0.25),
			InferenceContinQuantileRegr = list(tau = 0.25)),
		inference_procedures = list(wald = edi_wald()), n = 30, p = 2, Nrep_W = 2L, betaT = 1, stop_on_error = TRUE,
		verbose = FALSE, results_filename = f, continue_from_last_result_row = FALSE)
	capture.output(sim$run(), type = "message")
	z <- read.csv(f)
	kk <- grepl("KKQuantile", z$inference_class)
	expect_identical(sum(kk), 6L)
	expect_true(all(z$status[kk] == "refused" & z$reason[kk] == refusal_reason & is.na(z$value[kk])))
	expect_identical(sum(!kk), 6L)
	expect_true(all(z$status[!kk] == "ok"))
	expect_length(SimulationFrameworkReport$new(sim)$get_errors(), 0L)
})
