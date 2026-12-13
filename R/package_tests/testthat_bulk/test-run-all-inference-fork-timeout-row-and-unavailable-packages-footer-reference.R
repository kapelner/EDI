library(testthat)
library(EDI)

# Two standalone builders behind run_all_inference()'s results and footer, checked directly against hand-derived expectations (no fitting needed):
#  * run_all_inference_fork_timeout_row(cls_name, design_family, response_type, max_secs_per_class, request, compute_conf_intervals, ..., quantities): the
#    long rows a fork worker's force-kill produces (DECISION-v1.1.0-TODO-299y: one row per call the task would have made) -- every row status =
#    "timeout" with the documented message, secs = max_secs_per_class on the estimate row, every per-call value NA, likelihood_tier and estimand looked
#    up (via get_inference_class_metadata()/run_all_inference_estimand()) but NA (not an error) for an unrecognized class, request NA (estimate and SE
#    rows only) unless supplied, and the columns are the long results' columns (tau included, v1.0.6-TODO-179).
#  * run_all_inference_unavailable_footer_lines(unavailable_due_to_missing_packages): one "<class> - requires install.packages(<pkgs>)" line per named
#    entry, each package double-quoted and comma-separated in list order; empty input gives character(0).

ns <- asNamespace("EDI")
timeout_row <- get("run_all_inference_fork_timeout_row", envir = ns)
footer_lines <- get("run_all_inference_unavailable_footer_lines", envir = ns)

test_that("fork_timeout_row: status, secs, message and every unfitted field are as documented", {
	r <- timeout_row("InferenceContinOLS", "fixed", "continuous", 30)
	expect_identical(r$quantity, c("estimate", "se"))
	expect_true(all(r$status == "timeout"))
	expect_true(all(r$inference_class == "InferenceContinOLS"))
	expect_true(all(r$design_family == "fixed")); expect_true(all(r$response_type == "continuous"))
	expect_equal(r$secs[1L], 30)
	expect_true(all(r$message == paste(
		"fork-cluster worker exceeded max_secs_per_class = 30 seconds and was force-killed",
		"(no response from the worker process, not a slow-but-alive R computation)"
	)))
	for (fld in c("cov_model", "procedure", "family", "value", "lower", "upper", "warnings")) {
		expect_true(all(is.na(r[[fld]])), info = fld)
	}
	expect_true(all(is.na(r$request)))
	expect_setequal(names(r), get("EDI_INFERENCE_SUITE_LONG_COLUMNS", envir = ns))
	# v1.0.6-TODO-179: tau was missing, so the results build failed on any timeout row
	expect_true(all(is.na(r$tau)))
	# The rows bind into the long results table.
	long <- get("run_all_inference_bind_rows", envir = ns)(list(r))
	expect_identical(nrow(long), 2L)
})

test_that("fork_timeout_row: likelihood_tier and estimand are looked up from real class metadata; request and quantities pass through when supplied", {
	r <- timeout_row("InferenceContinOLS", "fixed", "continuous", 30)
	expect_identical(unique(r$likelihood_tier), get("get_inference_class_metadata", envir = ns)("InferenceContinOLS")$likelihood_tier)
	expect_identical(unique(r$estimand), get("run_all_inference_estimand", envir = ns)("InferenceContinOLS"))
	r2 <- timeout_row("InferenceContinOLS", "fixed", "continuous", 30, request = "bootstrap_bca")
	expect_true(all(r2$request == "bootstrap_bca"))
	expect_identical(r2$quantity, c("estimate", "se", "pval", "ci"))
	r3 <- timeout_row("InferenceContinOLS", "fixed", "continuous", 30, request = "bootstrap_bca", quantities = c("estimate", "pval"))
	expect_identical(r3$quantity, c("estimate", "pval"))
})

test_that("fork_timeout_row: an unrecognized class gives NA metadata (caught, never an error) rather than aborting the rows", {
	r <- timeout_row("NotARealInferenceClass", "fixed", "continuous", 10)
	expect_true(all(is.na(r$likelihood_tier))); expect_true(all(is.na(r$estimand)))
	expect_true(all(r$status == "timeout"))                                       # the rest of the rows still build fine
})

test_that("unavailable_footer_lines: one line per named entry, packages double-quoted and comma-separated in list order", {
	lines <- footer_lines(setNames(list("betareg", c("VGAM", "survival")), c("InferencePropBetaRegr", "InferenceOrdinalX")))
	expect_identical(lines, c(
		'InferencePropBetaRegr - requires install.packages("betareg")',
		'InferenceOrdinalX - requires install.packages("VGAM", "survival")'
	))
	expect_identical(footer_lines(setNames(list("pkgA"), "ClsA")), 'ClsA - requires install.packages("pkgA")')
})

test_that("unavailable_footer_lines: empty input gives character(0)", {
	expect_identical(footer_lines(list()), character(0))
})

# v1.0.6-TODO-179 (docs-scenarios sequential-designs F5): with num_cores = 2 and max_secs_per_class,
# a fork-timeout row had no tau, and the results_table build failed with "arguments imply differing
# number of rows: 1, 0" after the report was printed, losing every result.
test_that("run_all_inference() returns every row when a fork worker times out", {
	skip_on_os("windows")
	skip_if(parallel::detectCores() < 2L, "needs 2 cores")
	set.seed(20261118)
	n = 60
	X = data.frame(age = round(rnorm(n, 55, 10)), severity = round(rnorm(n), 2))
	y0 = 0.05 * (X$age - 55) + 1.2 * X$severity + rnorm(n)
	d = DesignSeqOneByOneKK14$new(response_type = "continuous", n = n, seed = 7041, verbose = FALSE)
	for (i in 1:n) {
		w = d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		d$add_one_subject_response(i, y0[i] + 0.6 * w)
	}
	suite = InferenceSuite$new(d)
	# The randomization task must outlast max_secs_per_class on any machine: an explicit, large r
	# keeps it far above 3 s. Speed-ups since 2026-11 had brought the default-r task under 3 s,
	# so the forced timeout no longer happened (test-only change, owner 2026-12-12).
	invisible(capture.output(res <- suppressWarnings(suite$run_all_inference(screen = TRUE, plots = FALSE,
		classes = "InferenceContinRobustRegr", num_cores = 2L, max_secs_per_class = 3, r = 50001L))))
	tab = suite$get_results(wide = TRUE)
	expect_setequal(tab$request, c("wald", "rand", "jackknife"))
	# with r = 50001 the randomization test takes far longer than 3 s, so its task is the forced timeout
	expect_identical(tab$status[tab$request == "rand"], "timeout")
	expect_true(is.na(tab$tau[tab$request == "rand"]))
	expect_identical(tab$status[tab$request == "wald"], "ok")
	expect_true(all(res$results$status[res$results$request == "rand" & res$results$quantity %in% c("pval", "ci")] == "timeout"))
})
