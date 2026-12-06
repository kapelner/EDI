library(testthat)
library(EDI)

test_that("run_all_inference: procedures takes a list of specs, one row per (class, spec), each recording its resolved spec", {
	# v1.1.0-TODO-299: specs replaced the TODO-22 list-of-types `methods` shape.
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
			procedures = list(edi_bootstrap(type = "percentile"), edi_bootstrap(type = "bca"), edi_wald()),
			# CIs on: with the default FALSE, ci_procedure is NA by design (v1.0.7-TODO-115).
			compute_conf_intervals = TRUE
		)
	})
	tbl = res$results_table
	expect_identical("type" %in% names(tbl), TRUE)
	# Exactly 3 tasks requested: bootstrap x {percentile, bca}, plus wald
	# (no type axis) -- one row each, all against a class that supports all
	# three.
	expect_identical(nrow(tbl), 3L)
	expect_setequal(
		paste(tbl$method, tbl$type),
		c("bootstrap percentile", "bootstrap bca", "wald NA")
	)
	expect_true(all(tbl$status == "ok"))
	expect_setequal(names(res$results), c("InferenceAllSimpleAverageDiff{bootstrap:percentile}",
		"InferenceAllSimpleAverageDiff{bootstrap:bca}", "InferenceAllSimpleAverageDiff{wald}"))
	# ci_procedure / pval_procedure hold the resolved spec (every "auto" filled in, the task's seed
	# included); the sentinel label stays in `method`, the type in `type`.
	boot_rows = tbl[tbl$method == "bootstrap", , drop = FALSE]
	expect_true(all(startsWith(boot_rows$ci_procedure, "edi_bootstrap(type = ")))
	expect_true(all(startsWith(boot_rows$pval_procedure, "edi_bootstrap(type = ")))
	expect_false(any(grepl("\"auto\"", c(boot_rows$ci_procedure, boot_rows$pval_procedure), fixed = TRUE)))
	expect_true(all(mapply(grepl, sprintf("type = \"%s\"", boot_rows$type), boot_rows$pval_procedure, fixed = TRUE)))
	expect_setequal(boot_rows$type, c("percentile", "bca"))
	expect_identical(tbl$estimate_type, rep("raw", 3L))
})
