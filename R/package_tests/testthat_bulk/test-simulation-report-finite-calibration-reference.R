library(testthat)
library(EDI)

simulation_calibration_report <- function(rows, alpha = 0.05) {
  path <- tempfile(fileext = ".csv")
  on.exit(unlink(path), add = TRUE)
  data.table::fwrite(rows, path)
  SimulationFrameworkReport$new(path, alpha = alpha)
}

# DECISION-v1.1.0-TODO-299y: long rows, one per call. `quantity` "estimate" rows carry no request.
simulation_calibration_rows <- function(quantity, beta = 0, truth = 0) {
  data.frame(rep = 1:5, response_type = "continuous", cond_exp_func_model = "linear",
             n = 20L, p = 1L, betaT = beta, design = "Bernoulli", inference_class = "mean",
             request = if (identical(quantity, "estimate")) NA_character_ else "wald", quantity = quantity,
             value = if (identical(quantity, "estimate")) c(truth, truth + 1, NA, Inf, truth - 1) else NA_real_,
             lower = NA_real_, upper = NA_real_, truth = truth)
}

simulation_calibration_report_from_run_state <- function(rows, errors, nrep) {
  sim <- SimulationFramework$new(
    response_type = "continuous", design_classes_and_params = list(DesignFixedBernoulli),
    inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
    inference_procedures = "wald", quantities = c("estimate", "ci"),
    n = 20L, p = 1L, Nrep_W = nrep, Nrep_Y_w = 1L, betaT = 0,
    results_filename = tempfile(fileext = ".csv"), continue_from_last_result_row = FALSE,
    verbose = FALSE, turn_off_asserts_for_speed = FALSE, stop_on_error = FALSE
  )
  private <- sim$.__enclos_env__$private
  rows$design <- private$design_labels[[1L]]
  rows$inference_class <- private$inference_labels[[1L]]
  combo <- as.list(rows[1L, c("response_type", "cond_exp_func_model", "n", "p", "betaT", "design"), drop = FALSE])
  combo$inference <- rows$inference_class[[1L]]
  combo$inference_type <- EDI:::sim_call_key(rows$request[[1L]], rows$quantity[[1L]])
  private$has_run <- TRUE
  private$raw_results <- list(data.table::as.data.table(rows))
  private$results_idx <- 1L
  private$error_log <- errors
  private$valid_combos <- list(combo)
  private$inf_types <- unique(EDI:::sim_call_key(rows$request, rows$quantity))
  list(report = SimulationFrameworkReport$new(sim), private = private)
}

test_that("simulation calibration excludes nonfinite estimates and intervals", {
  est <- simulation_calibration_rows("estimate")
  ci <- simulation_calibration_rows("ci")
  ci$lower <- c(-1, 1, NA, -Inf, -0.5)
  ci$upper <- c(1, 2, 1, Inf, 0)
  pv <- simulation_calibration_rows("pval")
  pv$value <- c(0.01, 0.1, NA, Inf, 0.05)
  report <- simulation_calibration_report(rbind(est, ci, pv))
  sm <- report$summarize()
  # One summary row per request: the estimate rows' MSE, the CI rows' coverage and the p-value rows' size.
  expect_equal(nrow(sm), 1L)
  expect_identical(sm$request, "wald")
  raw_results <- report$get_results()
  ci_rows <- raw_results[raw_results$quantity == "ci", ]
  interval_finite <- is.finite(ci_rows$lower) & is.finite(ci_rows$upper)
  interval_covered <- interval_finite &
    ci_rows$lower <= ci_rows$truth & ci_rows$truth <= ci_rows$upper
  attempted_reps <- nrow(ci_rows)
  invalid_intervals <- sum(!interval_finite)
  covered_reps <- sum(interval_covered)
  finite_only_coverage <- covered_reps / sum(interval_finite)
  # This all-attempts rate treats every invalid interval as noncoverage; it is
  # distinct from SimulationFrameworkReport's finite-interval calibration.
  all_attempts_coverage <- covered_reps / attempted_reps
  expect_identical(sort(as.integer(ci_rows$rep)), 1:5)
  expect_identical(attempted_reps, 5L)
  expect_identical(invalid_intervals, 2L)
  expect_identical(covered_reps, 2L)
  expect_equal(finite_only_coverage, 2 / 3)
  expect_equal(all_attempts_coverage, 2 / 5)
  expect_equal(sm$MSE, 2 / 3)
  expect_equal(sm$n_est, 3)
  expect_equal(sm$coverage, finite_only_coverage)
  expect_equal(sm$n_cov, sum(interval_finite))
  expect_equal(sm$ci_length, mean(c(2, 1, 0.5)))
  expect_equal(sm$coverage_pval,
               binom.test(covered_reps, sum(interval_finite), p = 0.95)$p.value)
  expect_equal(sm$size, 1 / 3)
  expect_equal(sm$n_size, 3)
  expect_equal(sm$size_pval, binom.test(1, 3, p = 0.05)$p.value)
  expect_true(is.na(sm$power))
  expect_equal(sm$n_pow, 0)
  expect_identical(report$get_errors(), list())
  expect_equal(nrow(report$get_results()), 15L)
  wide <- report$get_results(wide = TRUE)
  expect_equal(nrow(wide), 5L)
  expect_equal(wide[order(rep)]$ci_lower, ci$lower)
})

test_that("attempt denominator includes an errored rep and a rep with no interval row", {
  ci <- simulation_calibration_rows("ci")[1:3, ]
  ci$lower <- c(-1, -2, NA_real_)
  ci$upper <- c(1, 2, 1)
  error <- list(
    list(rep = 4L, stage = "inference", inference_type = "wald_ci",
         error_message = "synthetic failed interval attempt")
  )
  fixture <- simulation_calibration_report_from_run_state(ci, error, nrep = 5L)
  report <- fixture$report
  sim_private <- fixture$private

  # SimulationFramework sets Nrep = Nrep_W * Nrep_Y_w; this expected roster
  # is independent of the result rows that happened to be recorded.
  expected_attempt_reps <- seq_len(sim_private$Nrep_W * sim_private$Nrep_Y_w)
  expect_identical(as.integer(length(expected_attempt_reps)), sim_private$Nrep)
  expect_identical(expected_attempt_reps, 1:5)

  raw_ci <- report$get_results()
  expect_identical(sort(as.integer(raw_ci$rep)), 1:3)
  finite_interval <- is.finite(raw_ci$lower) & is.finite(raw_ci$upper)
  covered <- finite_interval &
    raw_ci$lower <= raw_ci$truth & raw_ci$truth <= raw_ci$upper
  missing_result_reps <- setdiff(expected_attempt_reps, raw_ci$rep)
  errored_reps <- vapply(report$get_errors(), `[[`, integer(1), "rep")
  unclassified_missing_reps <- setdiff(missing_result_reps, errored_reps)
  all_attempt_coverage <- sum(covered) / length(expected_attempt_reps)

  expect_identical(sort(missing_result_reps), c(4L, 5L))
  expect_identical(errored_reps, 4L)
  expect_identical(unclassified_missing_reps, 5L)
  expect_equal(sum(covered), 2L)
  expect_equal(all_attempt_coverage, 2 / 5)

  ci_summary <- report$summarize()[request == "wald", ]
  expect_equal(ci_summary$n_cov, 2L)
  expect_equal(ci_summary$coverage, 1)
  # Report summaries cover recorded finite intervals only. Captured errors are
  # exposed separately, and a missing result is visible only against the
  # expected-rep roster above; neither changes the report's finite denominator.
})

test_that("custom simulation calibration uses the true estimand to identify the null", {
  custom_null <- simulation_calibration_rows("pval", beta = 3, truth = 0)
  custom_null$simulation_mode <- "custom"
  custom_null$value <- c(0.01, 0.04, 0.06, NA, Inf)
  standard_alt <- custom_null
  standard_alt$simulation_mode <- "standard"
  custom_alt <- custom_null
  custom_alt$betaT <- 0
  custom_alt$truth <- 2
  rows <- rbind(custom_null, standard_alt, custom_alt)
  summary <- simulation_calibration_report(rows)$summarize()
  null <- summary[summary$simulation_mode == "custom" & summary$betaT == 3, ]
  expect_equal(null$size, 2 / 3)
  expect_equal(null$n_size, 3)
  expect_equal(null$size_pval, binom.test(2, 3, p = 0.05)$p.value)
  expect_true(is.na(null$power))
  alt <- summary[summary$simulation_mode == "standard" | summary$betaT == 0, ]
  expect_equal(alt$power, rep(2 / 3, 2))
  expect_equal(alt$n_pow, rep(3L, 2))
  expect_true(all(is.na(alt$size)))
  expect_equal(alt$n_size, rep(0L, 2))
  expect_true(all(is.na(alt$size_pval)))
})

test_that("missing simulation modes retain legacy null classification", {
  for (beta in c(0, 1)) {
    pv <- simulation_calibration_rows("pval", beta = beta, truth = 2 - beta)
    pv$value <- c(.01, .1, NA_real_, Inf, .05)
    rows <- rbind(simulation_calibration_rows("estimate", beta = beta, truth = 2 - beta), pv)
    legacy <- simulation_calibration_report(rows)$summarize()
    rows$simulation_mode <- NA_character_
    missing_mode <- simulation_calibration_report(rows)$summarize()
    for (metric in c("MSE", "n_est", "power", "n_pow", "size", "n_size", "size_pval")) {
      expect_equal(missing_mode[[metric]], legacy[[metric]], info = metric)
    }
  }
})

test_that("simulation summaries retain nonestimable cells without fabricating counts", {
  est <- simulation_calibration_rows("estimate", beta = 1)
  est$value <- NA_real_
  rows <- rbind(est, simulation_calibration_rows("pval", beta = 1))
  summary <- simulation_calibration_report(rows)$summarize()
  expect_equal(summary$n_est, 0)
  expect_equal(summary$n_pow, 0)
  expect_true(is.na(summary$MSE))
  expect_true(is.na(summary$power))
  expect_true(is.na(summary$size))
})

test_that("compressed simulation reports preserve results and use the supplied alpha", {
  rows <- simulation_calibration_rows("pval")
  rows$value <- c(0.09, 0.11, 0.1, NA, Inf)
  path <- tempfile(fileext = ".CSV.BZ2")
  on.exit(unlink(path), add = TRUE)
  con <- bzfile(path, "wt")
  tryCatch(write.csv(rows, con, row.names = FALSE), finally = close(con))
  report <- SimulationFrameworkReport$new(path, alpha = 0.1)
  expect_equal(as.data.frame(report$get_results())[, names(rows)], rows, ignore_attr = TRUE)
  summary <- report$summarize()
  expect_equal(summary$size, 1 / 3)
  expect_equal(summary$n_size, 3)
  expect_equal(summary$size_pval, binom.test(1, 3, p = 0.1)$p.value)
  expect_identical(report$get_errors(), list())
})

test_that("empty simulation result files produce an empty report", {
  rows <- simulation_calibration_rows("pval")[FALSE, ]
  report <- simulation_calibration_report(rows)
  expect_equal(nrow(report$get_results()), 0)
  expect_message(expect_null(report$summarize()), "No results")
  expect_identical(report$get_errors(), list())
})

test_that("simulation result readers reject unsupported inputs", {
  expect_error(SimulationFrameworkReport$new(1), "must be a SimulationFramework")
  expect_error(SimulationFrameworkReport$new(tempfile(fileext = ".csv")), "File not found")
  path <- tempfile(fileext = ".txt")
  on.exit(unlink(path), add = TRUE)
  writeLines("existing but unsupported", path)
  expect_error(SimulationFrameworkReport$new(path), "Unsupported file format")
})
