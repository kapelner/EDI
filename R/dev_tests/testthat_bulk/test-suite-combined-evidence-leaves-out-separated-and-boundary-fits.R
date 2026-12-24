library(testthat)
library(EDI)

# v1.0.7-TODO-134, DECISION-v1.0.6-TODO-342 (b): every row of a model fit that raised a separation / boundary warning
# stays out of the combined p-value, but stays in the results, the printed table and the plots with the reason.

separated_fit_design <- function(response_type, y_of_w, n = 40L) {
  set.seed(7)
  des <- DesignFixediBCRD$new(n = n, response_type = response_type, seed = 1L)
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
  des$assign_w_to_all_subjects()
  des$add_all_subject_responses(as.numeric(y_of_w(des$get_w())))
  des
}
run_suite <- function(des, classes, procedures = c("wald", "exact", "score", "lik_ratio"), ...) {
  utils::capture.output(res <- InferenceSuite$new(des)$run_all_inference(plots = FALSE, classes = classes,
    procedures = procedures, ...))
  res
}
no_events_treated <- function(w) ifelse(w == 1, 0, as.numeric(cumsum(w == 0) %% 3L == 0L))
some_events <- function(w) as.numeric(seq_along(w) %% 3L == 0L)
incidence_classes <- c("InferenceIncidExactFisher", "InferenceIncidLogRegr", "InferenceIncidProbitRegr",
  "InferenceIncidGCompRiskRatio", "InferenceIncidGCompRiskDiff", "InferenceIncidNewcombeRiskDiff")
separated_classes <- c("InferenceIncidLogRegr", "InferenceIncidProbitRegr", "InferenceIncidGCompRiskRatio", "InferenceIncidGCompRiskDiff")

test_that("separated logit, probit and g-computation rows are left out; the exact and score-interval rows are combined", {
  res <- run_suite(separated_fit_design("incidence", no_events_treated), incidence_classes)
  wide <- EDI:::run_all_inference_wide(res$results)
  has_p <- wide$pval_status %in% "ok"
  sep <- wide$inference_class %in% separated_classes
  expect_true(all(wide$combined_evidence_exclusion[sep] == "separation"))
  expect_true(all(is.na(wide$combined_evidence_exclusion[!sep])))
  # the rows keep their p-values, score and likelihood ratio included
  expect_true(all(c("wald", "score", "lik_ratio") %in% wide$request[has_p & wide$inference_class == "InferenceIncidLogRegr"]))
  expect_true(all(is.na(wide$weight[sep])))
  expect_true(all(wide$weight[has_p & !sep] > 0))
  ce <- res$combined_evidence
  expect_identical(sort(ce$classes_used), c("InferenceIncidExactFisher{exact}", "InferenceIncidNewcombeRiskDiff{wald}"))
  expect_equal(length(ce$excluded), sum(has_p & sep))
  expect_true(all(ce$excluded == "separation") && "InferenceIncidGCompRiskRatio{wald}" %in% names(ce$excluded))
  # the risk-ratio and probit groups have no row left: two estimand groups share the weight
  expect_identical(ce$n_estimand_groups, 2L)
  p <- wide$pval[has_p & !sep]
  expect_equal(ce$pval, 0.5 - atan(mean(tan((0.5 - p) * pi))) / pi, tolerance = 1e-8)
})

test_that("the printed table, the HTML report and the CI plot keep the rows and say why they were left out", {
  res <- run_suite(separated_fit_design("incidence", no_events_treated), incidence_classes)
  wide <- EDI:::run_all_inference_wide(res$results)
  printed <- utils::capture.output(print(res))
  expect_true(any(grepl("excl", grep("^Probit", printed, value = TRUE), fixed = TRUE)))
  expect_true(any(grepl("Left out of the combined p-value (weight = excl):", printed, fixed = TRUE)))
  expect_true(any(grepl("Probit Regr, ~.: the model fit is separated", printed, fixed = TRUE)))
  expect_true(any(grepl("left out: separated or boundary fit", printed, fixed = TRUE)))
  expect_false(any(grepl("Estimand: risk ratio", printed, fixed = TRUE)))
  html <- EDI:::run_all_inference_format_html_table(wide)
  expect_true(grepl("<td>excl</td>", html$table_html, fixed = TRUE))
  expect_true(grepl("the model fit is separated", html$key_html, fixed = TRUE))
  skip_if_not_installed("ggplot2")
  grDevices::pdf(NULL); on.exit(grDevices::dev.off(), add = TRUE)
  plots <- EDI:::run_all_inference_plot_ci_forest(wide, 0.05)
  expect_true("RR" %in% names(plots))
  grob_labels <- function(g) {
    out <- if (!is.null(g$label)) as.character(unlist(g$label)) else character()
    for (child in c(as.list(g$children), if (inherits(g, "gtable")) g$grobs)) out <- c(out, grob_labels(child))
    out
  }
  labels <- grob_labels(plots[["RR"]])
  expect_true(any(grepl("not combined: separation", labels, fixed = TRUE)))
  expect_true(any(grepl("combined p = NA", labels, fixed = TRUE)))
})

test_that("a resampling request of a separated fit is left out whether or not a Wald request also ran", {
  des <- separated_fit_design("incidence", no_events_treated)
  boot <- edi_bootstrap(type = "percentile", B = 99L)
  for (procs in list(list(boot = boot), list(boot = boot, wald = "wald"))) {
    res <- run_suite(des, c("InferenceIncidLogRegr", "InferenceIncidExactFisher", "InferenceIncidNewcombeRiskDiff"),
      procedures = c(procs, exact = "exact"), quantities = c("estimate", "pval"))
    wide <- EDI:::run_all_inference_wide(res$results)
    row <- wide[wide$inference_class == "InferenceIncidLogRegr" & wide$request == "boot", ]
    expect_identical(row$pval_status, "ok")
    expect_identical(row$combined_evidence_exclusion, "separation")
    expect_true(is.na(row$weight))
  }
})

test_that("the finding is spread over the tasks of the same class and formula only", {
  task <- function(cls, cov, problem) {
    rows <- EDI:::run_all_inference_task_rows(list(inference_class = cls, cov_model = cov), c("estimate", "pval"))
    rows$combined_evidence_exclusion[1L] <- problem
    rows
  }
  got <- EDI:::run_all_inference_spread_fit_problems(list(task("A", "~1", NA), task("A", "~.", "boundary"), task("A", "~.", NA),
    task("A", "~.", "separation"), task("B", "~.", NA)))
  expect_identical(vapply(got, function(r) r$combined_evidence_exclusion[1L], ""), c(NA, "separation", "separation", "separation", NA))
  expect_true(all(is.na(vapply(got, function(r) r$combined_evidence_exclusion[2L], ""))))
})

test_that("with no row left the combined p-value is NA with a classed warning, and custom weights do not bring a row back", {
  des <- separated_fit_design("incidence", no_events_treated)
  classes <- c("InferenceIncidLogRegr", "InferenceIncidProbitRegr")
  expect_warning(res <- run_suite(des, classes), class = "edi_combined_evidence_unavailable_warning")
  expect_true(is.na(res$combined_evidence$pval) && is.na(res$combined_evidence$stat))
  expect_identical(res$combined_evidence$n_classes_used, 0L)
  expect_true(any(is.finite(EDI:::run_all_inference_wide(res$results)$pval)))
  expect_warning(res <- run_suite(des, classes, combined_evidence_weighting = "custom",
    combined_evidence_weights = c(InferenceIncidLogRegr = 1)), class = "edi_combined_evidence_unavailable_warning")
  expect_true(is.na(res$combined_evidence$pval))
})

test_that("nothing is left out when no fit is separated: the combined p-value is the plain Cauchy combination", {
  res <- expect_no_warning(run_suite(separated_fit_design("incidence", some_events), incidence_classes))
  wide <- EDI:::run_all_inference_wide(res$results)
  expect_true(all(is.na(wide$combined_evidence_exclusion)))
  expect_length(res$combined_evidence$excluded, 0L)
  before <- wide; before$combined_evidence_exclusion <- NULL
  w <- EDI:::run_all_inference_compute_combined_evidence_weights(before, "estimand_grouped")
  expect_identical(wide$weight, w)
  expect_identical(res$combined_evidence$pval, EDI:::run_all_inference_combine_pvalues(wide$pval, w)$pval)
  expect_false(any(grepl("left out|Left out|excl", utils::capture.output(print(res)))))
})

test_that("count and ordinal fits with an event-free arm are left out too", {
  counts <- run_suite(separated_fit_design("count", function(w) ifelse(w == 1, 0, seq_along(w) %% 4L)),
    c("InferenceCountPoisson", "InferenceCountNegBin", "InferenceAllSimpleMeanDiffPooledVar", "InferenceAllSimpleWilcox"))
  wide <- EDI:::run_all_inference_wide(counts$results)
  model <- wide$inference_class %in% c("InferenceCountPoisson", "InferenceCountNegBin")
  expect_true(any(model & wide$pval_status %in% "ok"))
  expect_true(all(wide$combined_evidence_exclusion[model] == "separation"))
  expect_true(all(is.na(wide$combined_evidence_exclusion[!model])))
  ord <- run_suite(separated_fit_design("ordinal", function(w) ifelse(w == 1, 1, 2 + seq_along(w) %% 3L)),
    c("InferenceOrdinalPropOddsRegr", "InferenceOrdinalOrderedProbitRegr", "InferenceAllSimpleMeanDiffPooledVar", "InferenceAllSimpleWilcox"))
  wide <- EDI:::run_all_inference_wide(ord$results)
  model <- startsWith(wide$inference_class, "InferenceOrdinal")
  expect_true(any(model) && all(is.na(wide$weight[model])))
  expect_true(all(wide$combined_evidence_exclusion[model] == "separation"))
})

test_that("a score-only request of a count fit at the edge, a silent ordinal fit and a silent stratified Cox fit are left out", {
  # a negative binomial fit with an event-free arm reports an estimate near +/-23 and no warning on its score test
  res <- run_suite(separated_fit_design("count", function(w) ifelse(w == 1, 0, (seq_along(w) * 7L) %% 11L)),
    c("InferenceCountNegBin", "InferenceAllSimpleMeanDiffPooledVar", "InferenceAllSimpleWilcox"),
    procedures = c("score", "wald"), quantities = list(score = c("estimate", "pval")))
  wide <- EDI:::run_all_inference_wide(res$results)
  expect_true(all(wide$combined_evidence_exclusion[wide$inference_class == "InferenceCountNegBin"] == "separation"))
  silent <- c("InferenceOrdinalAdjCatLogitRegr", "InferenceOrdinalContRatioRegr", "InferenceOrdinalPartialProportionalOddsRegr")
  res <- run_suite(separated_fit_design("ordinal", function(w) ifelse(w == 1, 1, 1 + seq_along(w) %% 4L)),
    c(silent, "InferenceAllSimpleMeanDiffPooledVar", "InferenceAllSimpleWilcox"), procedures = "wald")
  wide <- EDI:::run_all_inference_wide(res$results)
  expect_true(all(wide$combined_evidence_exclusion[wide$inference_class %in% silent] == "separation"))
  expect_identical(sort(res$combined_evidence$classes_used), c("InferenceAllSimpleMeanDiffPooledVar{wald}", "InferenceAllSimpleWilcox{wald}"))
  set.seed(7); n <- 40L
  des <- DesignFixediBCRD$new(n = n, response_type = "survival", seed = 1L)
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
  des$assign_w_to_all_subjects()
  event <- des$get_w() != 1; y <- round(rexp(n), 3) + 0.01
  des$add_all_subject_responses(ys = ifelse(event, y, NA), y_Ls = ifelse(event, NA, y), y_Rs = ifelse(event, NA, Inf))
  res <- run_suite(des, c("InferenceSurvivalStratCoxPHRegr", "InferenceSurvivalLogRank", "InferenceSurvivalRestrictedMeanDiff"), procedures = "wald")
  wide <- EDI:::run_all_inference_wide(res$results)
  expect_identical(wide$inference_class[!is.na(wide$combined_evidence_exclusion)], "InferenceSurvivalStratCoxPHRegr")
})

test_that("a warning is classified by its class and reason code, never by its text", {
  cond <- function(class, message = "", ...) structure(class = c(class, "warning", "condition"), list(message = message, call = NULL, ...))
  f <- EDI:::run_all_inference_fit_problem
  expect_identical(f(cond("edi_logistic_separation_warning")), "separation")
  expect_identical(f(cond("edi_binomial_mle_boundary_warning")), "boundary")
  expect_identical(f(cond("edi_procedure_na_warning", reason = "count_arm_without_events")), "separation")
  expect_identical(f(cond("simpleWarning", "separation: fitted probabilities numerically 0 or 1; boundary")), NA_character_)
  expect_identical(f(cond(c("edi_bootstrap_bca_boundary_warning", "edi_procedure_na_warning"), reason = "bootstrap_bca_adjustment_on_boundary")), NA_character_)
  expect_identical(f(cond("edi_perfect_predictor_warning")), NA_character_)
})

test_that("every separation / boundary warning class and reason code in the package source is classified or listed as not a fit problem", {
  dir <- c(file.path("..", "..", "EDI", "R"), file.path("R", "EDI", "R"))
  dir <- dir[file.exists(file.path(dir, "inference_suite.R"))]
  skip_if(!length(dir), "package source not available")
  src <- unlist(lapply(list.files(dir[1L], "[.]R$", full.names = TRUE), readLines, warn = FALSE))
  src <- src[!grepl("^\\s*#", src)]
  classes <- unique(unlist(regmatches(src, gregexpr("(?<=\")edi_[a-z0-9_]*(separation|boundary|diverged|not_finite)[a-z0-9_]*_warning(?=\")", src, perl = TRUE))))
  expect_setequal(setdiff(classes, names(EDI:::EDI_FIT_PROBLEM_WARNING_CLASSES)), "edi_bootstrap_bca_boundary_warning")
  # a listed class or reason that no longer exists in the source is a stale entry
  code <- src[!grepl("= \"(separation|boundary)\",?$", src)]
  for (nm in names(EDI:::EDI_FIT_PROBLEM_WARNING_CLASSES)) expect_true(any(grepl(nm, code, fixed = TRUE)), info = nm)
})
