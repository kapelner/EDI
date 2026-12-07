library(testthat)
library(EDI)

# run_all_inference_build_display_table(results_table): builds the shared display data.frame behind both the text and HTML result tables, from the
# wide view of the results (DECISION-v1.1.0-TODO-299y). Rows are sorted by (estimand, inference_class) -- the RAW registry names, before either is
# abbreviated for display. Each display column is an already-tested formatting helper applied to the raw column (run_all_inference_sigfig for
# est/se/ci_lower/ci_upper/pval/weight, inference_class_short_label/estimand_short_label for the two label columns, run_all_inference_side_label (the
# request's short label where that call ran) for pval/ci method), so those helpers are used directly here as the reference. attr(results_table,
# "compute_conf_intervals") controls whether ci_lower/ci_upper/ci method columns appear at all; the "ci method (if different)" column itself only
# appears when at least one row's ci method differs from its pval method (blank elsewhere). An empty results_table returns NULL.

ns <- asNamespace("EDI")
build_display <- get("run_all_inference_build_display_table", envir = ns)
sig <- get("run_all_inference_sigfig", envir = ns)
side_label <- get("run_all_inference_side_label", envir = ns)
cov_display <- get("cov_model_display", envir = ns)

mk_tbl <- function() data.frame(
	inference_class = c("InferenceContinOLS", "InferenceAllSimpleMeanDiffPooledVar", "InferenceIncidLogRegr"),
	cov_model = c("y ~ x1 + x2", NA, "y ~ x1 + x2"),
	estimand = c("mean_difference", "mean_difference", "log_odds_ratio_marginal"),
	tau = c(NA_real_, NA_real_, NA_real_), request = c("wald", "wald", "wald"),
	estimate = c(1.2345, 2.5, -0.5), se = c(0.2, 0.3, 0.1),
	ci_lower = c(0.8, 2.0, -0.7), ci_upper = c(1.7, 3.0, -0.3), ci_status = c("ok", "ok", "ok"),
	pval = c(0.045, 0.2, 0.01), pval_status = c("ok", "ok", "ok"),
	weight = c(0.5, 0.5, 1), status = c("ok", "ok", "ok"), stringsAsFactors = FALSE
)

test_that("rows are sorted by (estimand, inference_class) raw names, and every column matches its own tested formatting helper applied directly", {
	tbl <- mk_tbl()
	out <- build_display(tbl)
	expect_identical(out$display[["inference class"]], c("Logist Regr", "Avg Δ Pooled Var", "OLS"))   # log_odds... < mean_difference; within it, Pooled Var < ContinOLS by class name
	ord <- order(tbl$estimand, tbl$inference_class)
	expect_identical(out$tbl, tbl[ord, , drop = FALSE])
	expect_identical(out$display[["est"]], sig(tbl$estimate, 3L)[ord])
	expect_identical(out$display[["se"]], sig(tbl$se, 3L)[ord])
	expect_identical(out$display[["ci_lower"]], sig(tbl$ci_lower, 3L)[ord])
	expect_identical(out$display[["ci_upper"]], sig(tbl$ci_upper, 3L)[ord])
	expect_identical(out$display[["pval"]], sig(tbl$pval, 3L, scientific = TRUE)[ord])
	expect_identical(out$display[["weight"]], sig(tbl$weight, 2L)[ord])
	expect_identical(out$display[["pval method"]], side_label(tbl$pval_status, tbl$request)[ord])
	expect_identical(out$display[["status"]], tbl$status[ord])
	cov <- cov_display(tbl$cov_model[ord])
	expect_identical(out$display[["cov mod"]], cov$disp); expect_identical(out$cov_key, cov$key)
})

test_that("the 'ci method (if different)' column is dropped entirely when every row's CI and p-value calls ran", {
	out <- build_display(mk_tbl())
	expect_false("ci method (if different)" %in% names(out$display))
})

test_that("the 'ci method (if different)' column appears (blank where they agree) when at least one row's ci method genuinely differs", {
	# With one request per row the two sides differ only when one of them was refused: here the
	# p-value of row 2 was refused, so its pval method is NA and its ci method shows.
	tbl <- mk_tbl(); tbl$request[2] <- "rand_bootstrap"; tbl$pval_status[2] <- "refused"; tbl$pval[2] <- NA
	out <- build_display(tbl)
	expect_true("ci method (if different)" %in% names(out$display))
	ord <- order(tbl$estimand, tbl$inference_class)
	row_of_2 <- which(ord == 2L)
	expect_identical(out$display[["ci method (if different)"]][row_of_2], "rand boot")
	expect_identical(out$display[["pval method"]][row_of_2], "NA")
	expect_true(all(out$display[["ci method (if different)"]][-row_of_2] == ""))
})

test_that("compute_conf_intervals = FALSE omits ci_lower/ci_upper/ci-method columns entirely, keeping pval/pval method", {
	tbl <- mk_tbl(); attr(tbl, "compute_conf_intervals") <- FALSE
	out <- build_display(tbl)
	expect_false(any(c("ci_lower", "ci_upper", "ci method (if different)") %in% names(out$display)))
	expect_true(all(c("pval", "pval method", "est", "se", "weight", "status") %in% names(out$display)))
})

test_that("an empty results_table returns NULL", {
	expect_null(build_display(mk_tbl()[0, ]))
})

# docs-claims audit, finding docs-claims-d3906c9d4 (rewritten for DECISION-v1.1.0-TODO-299y): without the CI
# quantity a real run makes no CI calls, while the wide view keeps its CI columns, all NA.
test_that("a real run without the CI quantity has no CI rows; the wide view keeps ci_lower/ci_upper/ci_status, all NA", {
	set.seed(1)
	des <- DesignSeqOneByOneBernoulli$new(n = 20L, response_type = "continuous", verbose = FALSE)
	for (i in 1:20) des$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
	des$add_all_subject_responses(rnorm(20))
	res <- NULL
	suite <- InferenceSuite$new(des)
	capture.output(res <- suite$run_all_inference(screen = TRUE, plots = FALSE,
		classes = c("InferenceAllSimpleAverageDiff", "InferenceContinOLS"), procedures = c("wald", "rand"), r = 19,
		quantities = c("estimate", "se", "pval")))
	expect_false(any(res$results$quantity == "ci"))
	tbl <- suite$get_results(wide = TRUE)
	expect_gt(nrow(tbl), 0L)
	expect_true(all(c("ci_lower", "ci_upper", "ci_status") %in% names(tbl)))
	expect_true(all(is.na(tbl$ci_lower)))
	expect_true(all(is.na(tbl$ci_upper)))
	expect_true(all(is.na(tbl$ci_status)))
	expect_false(attr(tbl, "compute_conf_intervals"))
	expect_setequal(tbl$request, c("wald", "rand"))

	capture.output(res <- suite$run_all_inference(screen = TRUE, plots = FALSE,
		classes = "InferenceContinOLS", procedures = "wald"))
	tbl <- suite$get_results(wide = TRUE)
	expect_identical(tbl$ci_status, "ok")
	expect_true(all(is.finite(c(tbl$ci_lower, tbl$ci_upper))))
})
