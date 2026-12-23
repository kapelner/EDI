library(testthat)
library(EDI)

# print.EDIInferenceSuiteResults() / summary.EDIInferenceSuiteResults() / print.summary.EDIInferenceSuiteResults(): the S3 methods a user sees when printing
# or summarizing an InferenceSuite$run_all_inference() return value. Each is checked against a hand-built EDIInferenceSuiteResults object and reconstructed
# independently from already-tested pieces: design_class_short_label() for the header line, run_all_inference_format_pretty_table() / _per_estimand_
# breakdown_lines() / _combined_evidence_summary_line() for the body (print.*), and direct table()/range()/sum() arithmetic for summary()'s own computation
# (formatC() reproduces print.summary's number formatting, including formatC's own leading-space-for-sign convention on a negative range endpoint).
# DECISION-v1.1.0-TODO-299y: the object stores long results (`results`); print / summary read their wide view (`wide_of()` below).

ns <- asNamespace("EDI")
class_label <- get("design_class_short_label", envir = ns)
format_pretty <- get("run_all_inference_format_pretty_table", envir = ns)
breakdown_lines <- get("run_all_inference_per_estimand_breakdown_lines", envir = ns)
summary_line <- get("run_all_inference_combined_evidence_summary_line", envir = ns)
wide_of <- function(x) EDI:::run_all_inference_wide(x$results)
set_status <- function(x, status) {
	x$results$status[x$results$quantity == "estimate"] <- status
	x
}

mk_results <- function() {
	tbl <- data.frame(
		inference_class = c("InferenceContinOLS", "InferenceAllSimpleMeanDiffPooledVar", "InferenceIncidLogRegr"),
		cov_model = c("y ~ x1 + x2", NA, "y ~ x1 + x2"),
		estimand = c("mean_difference", "mean_difference", "log_odds_ratio_marginal"),
		tau = c(NA_real_, NA_real_, NA_real_),
		estimate = c(1.2345, 2.5, -0.5), se = c(0.2, 0.3, 0.1),
		ci_lower = c(0.8, 2.0, -0.7), ci_upper = c(1.7, 3.0, -0.3),
		pval = c(0.045, 0.2, 0.01),
		weight = c(0.5, 0.5, 1), status = c("ok", "error", "ok"), stringsAsFactors = FALSE
	)
	structure(list(
		results = suite_wide_to_long(tbl),
		design = list(design_class = "DesignFixedBernoulli", response_type = "continuous", n = 40L),
		combined_evidence = list(weighting = "estimand_grouped", n_estimand_groups = 2L, n_classes_used = 3L, pval = 0.05),
		alpha = 0.05
	), class = "EDIInferenceSuiteResults")
}

test_that("print.EDIInferenceSuiteResults: header line, table, breakdown and combined-evidence summary match an independent reconstruction; returns x invisibly", {
	x <- mk_results()
	out <- capture.output(r <- print(x))
	# v1.0.7-TODO-133: the header reports rows and distinct classes separately (3 rows / 3 classes here).
	ref_header <- sprintf("<EDIInferenceSuiteResults> %d rows / %d classes -- Design: %s (response: %s), n = %s",
		nrow(wide_of(x)), length(unique(wide_of(x)$inference_class)), class_label(x$design$design_class),
		x$design$response_type, x$design$n)
	expect_identical(out[1], ref_header)
	expect_identical(out[2:15], format_pretty(wide_of(x)))
	bd <- breakdown_lines(wide_of(x))
	expect_identical(out[16], ""); expect_identical(out[17:18], bd)
	tail_expected <- c("", strsplit(summary_line(x$combined_evidence), "\n")[[1]])
	expect_identical(out[19:length(out)], tail_expected)
	expect_identical(withVisible(print(x))$visible, FALSE)
	invisible(capture.output(expect_identical(print(x), x)))
})

test_that("summary.EDIInferenceSuiteResults: n_classes/status_counts/estimate_range/n_significant match direct table()/range()/sum() arithmetic", {
	x <- mk_results(); s <- summary(x)
	expect_s3_class(s, "summary.EDIInferenceSuiteResults")
	tbl <- wide_of(x); ok <- tbl[tbl$status == "ok", ]
	expect_equal(s$n_classes, length(unique(tbl$inference_class)))
	expect_equal(as.integer(s$status_counts), c(2L, 0L, 0L, 1L, 0L))
	expect_identical(names(s$status_counts), c("ok", "refused", "nonest", "error", "timeout"))
	expect_equal(s$estimate_range, range(ok$estimate))
	expect_equal(s$alpha, x$alpha)
	expect_equal(s$n_significant, sum(ok$pval < x$alpha))
})

test_that("summary(): a table with no 'ok' rows gives NA estimate_range and 0 significant, without erroring", {
	x <- set_status(mk_results(), "error")
	s <- summary(x)
	expect_true(all(is.na(s$estimate_range)))
	expect_equal(s$n_significant, 0L)
})

test_that("print.summary.EDIInferenceSuiteResults: every line matches sprintf/formatC applied directly to the summary object's own fields", {
	x <- mk_results(); s <- summary(x)
	out <- capture.output(r <- print(s))
	expect_identical(out[1], "InferenceSuite$run_all_inference() summary")
	expect_identical(out[2], sprintf("  classes:            %d", s$n_classes))
	# v1.0.7-TODO-133: a "rows:" line precedes the per-row status breakdown, and the significance count says "rows".
	expect_identical(out[3], sprintf("  rows:               %d", s$n_rows))
	for (i in seq_along(s$status_counts)) {
		expect_identical(out[3 + i], sprintf("    %-13s %d", paste0(names(s$status_counts)[i], ":"), s$status_counts[[i]]))
	}
	range_line <- sprintf("  estimate range:     [%s, %s]", formatC(s$estimate_range[1], digits = 4, format = "g"), formatC(s$estimate_range[2], digits = 4, format = "g"))
	# line 9: five status lines (ok / refused / nonest / error / timeout, DECISION-v1.1.0-TODO-299y) follow "rows:".
	expect_identical(out[9], range_line)
	expect_identical(out[10], sprintf("  significant rows (alpha = %g): %d", s$alpha, s$n_significant))
	expect_identical(withVisible(print(s))$visible, FALSE)
})

test_that("print.summary.EDIInferenceSuiteResults: an all-NA estimate range prints as '[NA, NA]'", {
	x <- set_status(mk_results(), "error")
	s <- summary(x)
	out <- capture.output(print(s))
	expect_identical(out[9], "  estimate range:     [NA, NA]")   # after the "rows:" line and the five status lines
})
