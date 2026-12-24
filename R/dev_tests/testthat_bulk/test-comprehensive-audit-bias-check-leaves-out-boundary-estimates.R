library(testthat)

# DECISION-v1.0.7-TODO-186: audit_comprehensive_results.R leaves log-ratio estimates more than 5 from the null out of the
# bias test, reports their share as its own finding, and flags other bias only above 0.1 SD. The script is run as is on
# made-up results.

audit_script <- normalizePath(test_path("..", "audit_comprehensive_results.R"), mustWork = TRUE)

run_audit <- function(estimates, response_type = "count") {
	dir <- withr::local_tempdir()
	rows <- do.call(rbind, lapply(names(estimates), function(cls) data.frame(inference_class = cls,
		function_run = "compute_estimate", status = "ok", result = estimates[[cls]], result_1 = NA_real_, result_2 = NA_real_,
		beta_T = 0, coverage_truth = 0, beta_T_in_confidence_interval = NA, error_message = NA_character_)))
	# --write-baseline wants a results file for every response type; the others hold one row, too few for any check.
	for (rt in c("continuous", "incidence", "proportion", "count", "survival", "ordinal")) {
		utils::write.csv(if (rt == response_type) rows else transform(rows[1L, ], result = 0),
			file.path(dir, sprintf("comprehensive_tests_results_nc_1_%s.csv", rt)), row.names = FALSE)
	}
	run <- function(...) withr::with_envvar(c(EDI_COMPREHENSIVE_RESULTS_DIR = dir, EDI_COMPREHENSIVE_SKIP_PRUNE_CHECK = "1"),
		suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c(shQuote(audit_script), ...), stdout = TRUE, stderr = TRUE)))
	log <- run("--write-baseline")
	path <- file.path(dir, "comprehensive_results_audit_baseline.csv")
	expect_true(file.exists(path), info = paste(log, collapse = "\n"))
	utils::read.csv(path)
}
centred <- function(n, sd, mean = 0) mean + sd * as.numeric(scale(qnorm(ppoints(n))))

test_that("boundary estimates give their own finding and no bias finding; a bias above 0.1 SD is still flagged", {
	found <- run_audit(list(
		InferenceCountPoisson = c(centred(1700, 0.5), rep(-21, 36)),          # bias only through 36 boundary fits
		InferenceCountNegBin = centred(1700, 0.5, mean = 0.15),               # 0.3 SD: a real bias
		InferenceCountRobustPoisson = centred(5000, 0.5, mean = 0.04),        # 0.08 SD: significant but small
		InferenceCountQuasiPoisson = c(centred(1700, 0.5, mean = 0.15), 21),  # both
		InferenceAllSimpleAverageDiff = centred(1700, 40, mean = 20)))        # outcome units: 5 is not a boundary
	bias <- found[found$check == "biased_estimate", ]
	boundary <- found[found$check == "boundary_estimates", ]
	expect_setequal(bias$class, c("InferenceCountNegBin", "InferenceCountQuasiPoisson", "InferenceAllSimpleAverageDiff"))
	expect_setequal(boundary$class, c("InferenceCountPoisson", "InferenceCountQuasiPoisson"))
	expect_match(boundary$detail[boundary$class == "InferenceCountPoisson"], "36 of 1736 null estimates (2.1%)", fixed = TRUE)
	expect_match(bias$detail[bias$class == "InferenceCountQuasiPoisson"], "1 boundary estimates left out", fixed = TRUE)
})

test_that("a class with only boundary estimates is reported, not dropped", {
	found <- run_audit(list(InferenceIncidLogRegr = rep(c(-20, 20), 20)), "incidence")
	expect_identical(found$check, "boundary_estimates")
	expect_match(found$detail, "40 of 40 null estimates (100.0%)", fixed = TRUE)
})
