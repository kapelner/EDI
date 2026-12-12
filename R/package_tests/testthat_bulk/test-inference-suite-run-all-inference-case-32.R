library(testthat)
library(EDI)

test_that("run_all_inference: procedures takes a list of specs, one request per (class, spec), each call recording its resolved spec", {
	# v1.1.0-TODO-299 / DECISION-v1.1.0-TODO-299y: unnamed specs are named by kind (and type); the
	# long results hold one row per call with the resolved spec in `procedure`.
	set.seed(20260819)
	n = 30L
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	des$add_all_subject_responses(1 + 0.5 * w + rnorm(n))
	suite = InferenceSuite$new(des)

	capture.output({
		res <- suite$run_all_inference(
			screen = TRUE, plots = FALSE,
			classes = "InferenceAllSimpleAverageDiff",
			procedures = list(edi_bootstrap(type = "percentile"), edi_bootstrap(type = "bca"), edi_wald())
		)
	})
	tbl = suite$get_results(wide = TRUE)
	# Exactly 3 requests: bootstrap x {percentile, bca}, plus wald (no type axis) -- one wide row
	# each, all against a class that supports all three.
	expect_identical(nrow(tbl), 3L)
	expect_setequal(tbl$request, c("bootstrap_percentile", "bootstrap_bca", "wald"))
	expect_true(all(tbl$status == "ok"))
	expect_setequal(names(res$combined_evidence$weights_used), c("InferenceAllSimpleAverageDiff{bootstrap_percentile}",
		"InferenceAllSimpleAverageDiff{bootstrap_bca}", "InferenceAllSimpleAverageDiff{wald}"))
	# Every call: estimate, SE, p-value, CI (the default quantities).
	long = res$results
	expect_identical(nrow(long), 12L)
	expect_identical(long$quantity, rep(c("estimate", "se", "pval", "ci"), 3L))
	# `procedure` holds the resolved spec (every "auto" filled in, the task's seed included).
	boot = long[startsWith(long$request, "bootstrap_") & long$quantity %in% c("pval", "ci"), , drop = FALSE]
	expect_true(all(startsWith(boot$procedure, "edi_bootstrap(type = ")))
	expect_false(any(grepl("\"auto\"", boot$procedure, fixed = TRUE)))
	expect_true(all(mapply(grepl, sprintf("type = \"%s\"", sub("^bootstrap_", "", boot$request)), boot$procedure, fixed = TRUE)))
	expect_true(all(boot$family == "bootstrap"))
	expect_true(all(vapply(boot$result, inherits, logical(1L), "edi_result")))
	expect_identical(tbl$estimate_type, rep("raw", 3L))
})
