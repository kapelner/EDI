library(testthat)
library(EDI)

# v1.0.7-TODO-134 (docs-scenarios ds-incidence-44883784401-f9): on zero-cell incidence data the exact Fisher class has
# no finite estimate but a valid exact p-value and one-sided interval. InferenceSuite keeps both in the returned data,
# the printed table, the combined evidence, the summary count and the CI plot, and no row without a p-value of its own
# enters the combination. References: stats::fisher.test().

zero_cell_design <- function(y_of_w, n = 40L, seed = 1L) {
  set.seed(7)
  des <- DesignFixediBCRD$new(n = n, response_type = "incidence", seed = seed)
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
  des$assign_w_to_all_subjects()
  des$add_all_subject_responses(as.numeric(y_of_w(des$get_w())))
  des
}
run_suite <- function(des, classes = c("InferenceIncidExactFisher", "InferenceIncidGCompRiskRatio", "InferenceIncidLogBinomial",
                                       "InferenceIncidNewcombeRiskDiff")) {
  suppressWarnings(utils::capture.output(res <- InferenceSuite$new(des)$run_all_inference(
    plots = FALSE, classes = classes, procedures = c("wald", "exact"))))
  res
}
some_events <- function(k) as.numeric(seq_len(k) %% 3L == 0L)
cases <- list(
  no_events_treated = function(w) replace(numeric(length(w)), w == 0, some_events(sum(w == 0))),
  no_events_control = function(w) replace(numeric(length(w)), w == 1, some_events(sum(w == 1))),
  all_events_treated = function(w) replace(rep(1, length(w)), w == 0, some_events(sum(w == 0))),
  no_events = function(w) numeric(length(w)),
  all_events = function(w) rep(1, length(w))
)

for (nm in names(cases)) local({
  case <- nm
  test_that(paste("the Fisher row keeps its exact p-value, interval and weight:", case), {
    des <- zero_cell_design(cases[[case]])
    y <- factor(des$get_y(), levels = 0:1); w <- factor(des$get_w(), levels = 0:1)
    ref <- stats::fisher.test(table(w, y))
    # A table with an empty outcome column is uninformative: p = 1 and every odds ratio is accepted.
    ref_ci <- if (startsWith(case, "no_events_") || startsWith(case, "all_events_")) log(as.numeric(ref$conf.int)) else c(-Inf, Inf)
    res <- run_suite(des)
    wide <- EDI:::run_all_inference_wide(res$results)
    row <- wide[wide$inference_class == "InferenceIncidExactFisher" & wide$request == "exact", ]
    expect_equal(nrow(row), 1L)
    expect_identical(c(row$status, row$pval_status, row$ci_status), c("nonest", "ok", "ok"))
    expect_equal(row$pval, ref$p.value, tolerance = 1e-10)
    expect_identical(is.finite(c(row$ci_lower, row$ci_upper)), is.finite(ref_ci))
    expect_equal(c(row$ci_lower, row$ci_upper), ref_ci, tolerance = 1e-3)
    expect_gt(row$weight, 0)
    expect_true("InferenceIncidExactFisher{exact}" %in% res$combined_evidence$classes_used)
    # Every weighted row has a successful p-value call and a finite p-value; every other row has no weight.
    weighted <- is.finite(wide$weight) & wide$weight > 0
    expect_true(all(wide$pval_status[weighted] == "ok" & is.finite(wide$pval[weighted])))
    expect_true(all(is.na(wide$weight[!(wide$pval_status %in% "ok")])))
    expect_equal(sum(wide$weight, na.rm = TRUE), 1)
    # The summary counts rows with a valid p-value below alpha, whatever became of the estimate.
    expect_equal(summary(res)$n_significant, sum(wide$pval_status %in% "ok" & wide$pval < 0.05, na.rm = TRUE))
    printed <- utils::capture.output(print(res))
    fisher_lines <- grep("Exact Fisher", printed, value = TRUE)
    p_txt <- formatC(ref$p.value, digits = 2, format = "e")
    expect_true(any(grepl(p_txt, fisher_lines, fixed = TRUE)))
    if (ref_ci[1] == -Inf) expect_true(any(grepl("-Inf", fisher_lines, fixed = TRUE)))
  })
})

test_that("the CI plot draws one-sided and unbounded exact intervals, and no failed row", {
  skip_if_not_installed("ggplot2")
  plot_ci_forest <- EDI:::run_all_inference_plot_ci_forest
  tbl <- data.frame(
    inference_class = "InferenceIncidExactFisher", cov_model = NA_character_, estimand = "log_odds_ratio_conditional", tau = NA_real_,
    estimate = c(NA, NA, NA, 0.5, NA, NA), se = NA_real_, ci_lower = c(-Inf, 1.4, -Inf, -2, -1, -Inf),
    ci_upper = c(-1.35, Inf, Inf, 3, 1, 2), ci_status = c("ok", "ok", "ok", "ok", "nonest", "ok"), request = "exact",
    family = c(rep("exact", 5L), "wald"), pval = c(6e-5, 1e-4, 1, 0.5, NA, 0.5), pval_status = c(rep("ok", 4L), "nonest", "ok"),
    weight = 0.2, status = c("nonest", "nonest", "nonest", "ok", "nonest", "nonest"), stringsAsFactors = FALSE)
  # Row 5 has no interval of its own; row 6 is a Wald interval with an infinite endpoint.
  expect_no_warning(plots <- plot_ci_forest(tbl, 0.05))
  expect_equal(EDI:::run_all_inference_plot_n_rows(plots[[1L]]), 4L)
  # A single row without any finite estimate still gets a plot.
  expect_no_warning(one <- plot_ci_forest(tbl[1L, ], 0.05))
  expect_equal(EDI:::run_all_inference_plot_n_rows(one[[1L]]), 1L)
  expect_identical(plot_ci_forest(tbl[5:6, ], 0.05), list())
})
