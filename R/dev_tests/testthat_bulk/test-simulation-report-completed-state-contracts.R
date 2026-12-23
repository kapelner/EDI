library(testthat)
library(EDI)

# Build a framework, then install a completed worker state without running
# simulations. This isolates report construction from statistical fitting.
completed_report_fixture <- function(rows = list(), combos = list(), errors = list()) {
  sim <- SimulationFramework$new(
    response_type = "continuous", design_classes_and_params = list(DesignFixedBernoulli),
    inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
    inference_procedures = "wald", quantities = c("estimate", "pval", "ci"),
    n = 20L, p = 1L, Nrep_W = 1L, Nrep_Y_w = 1L, betaT = 0,
    results_filename = tempfile(fileext = ".csv"), continue_from_last_result_row = FALSE,
    verbose = FALSE, turn_off_asserts_for_speed = FALSE)
  p <- sim$.__enclos_env__$private
  p$has_run <- TRUE
  p$raw_results <- rows
  p$results_idx <- length(rows)
  p$valid_combos <- combos
  p$error_log <- errors
  p$alpha <- .1
  p$inf_types <- c("wald_ci", "wald_pval")
  p$design_labels <- c("balanced", "unobserved")
  p$design_params <- list(list(prob_T = .5, strata_cols = c("site", "age")), list())
  p$inference_labels <- "mean"
  p$inference_constructor_params <- list(list(covariate_formula = ~ x))
  # v1.1.0-TODO-299: procedure requests keyed "<id>_<quantity>"; only the p-value one is configured here.
  p$inference_type_params <- list(wald_pval = list(key = "wald_pval", id = "wald", quantity = "pval", spec = edi_wald(df = 10)))
  sim
}

completed_report_combo <- function(design = "balanced", type = "wald_pval", rep = NULL) {
  combo <- list(response_type = "continuous", cond_exp_func_model = "linear", n = 20L,
    p = 1L, betaT = 0, design = design, inference = "mean", inference_type = type,
    simulation_mode = "standard")
  if (!is.null(rep)) combo$rep <- rep
  combo
}

test_that("completed frameworks with no valid cells retain errors and an empty typed result table", {
  errors <- list(list(stage = "design", message = "incompatible configuration", rep = 1L))
  report <- SimulationFrameworkReport$new(completed_report_fixture(errors = errors))
  raw <- report$get_results()
  expect_s3_class(raw, "data.table")
  expect_equal(nrow(raw), 0L)
  expect_identical(typeof(raw$rep), "integer")
  # DECISION-v1.1.0-TODO-299y: the long schema, one row per call.
  expect_identical(names(raw), EDI:::EDI_SIM_RESULT_COLUMNS)
  expect_identical(typeof(raw$value), "double")
  expect_identical(typeof(raw$inference_class), "character")
  expect_identical(report$get_errors(), errors)
  expect_message(expect_null(report$summarize()), "No results")
})

test_that("completed frameworks with no successful results report every valid cell without invented observations", {
  combos <- list(completed_report_combo(type = "wald_ci"), completed_report_combo(type = "wald_pval"))
  report <- SimulationFrameworkReport$new(completed_report_fixture(combos = combos))
  summary <- report$summarize()
  # One summary row per request (its CI and p-value metrics side by side).
  expect_equal(nrow(summary), 1L)
  expect_identical(summary$request, "wald")
  expect_equal(summary$n_est, 0L)
  expect_equal(summary$n_cov, 0L)
  expect_equal(summary$n_pow, 0L)
  expect_equal(summary$n_size, 0L)
  for (col in c("MSE", "coverage", "ci_length", "coverage_pval", "power", "size", "size_pval")) {
    expect_true(col %in% names(summary))
    expect_true(all(is.na(summary[[col]])))
  }
  expect_output(report$print(), "Summary \\(alpha = 0.1\\)")
})

test_that("completed framework reports preserve unobserved cells and annotate supplied parameters", {
  combos <- list(completed_report_combo(rep = 1L), completed_report_combo(rep = 2L),
    completed_report_combo("unobserved", "wald_ci"))
  long_row <- function(rep, quantity, value) list(response_type = "continuous", cond_exp_func_model = "linear",
    n = 20L, p = 1L, betaT = 0, rep = rep, design = "balanced", inference_class = "mean", simulation_mode = "standard",
    request = if (quantity == "estimate") NA_character_ else "wald", quantity = quantity, value = value,
    lower = NA_real_, upper = NA_real_, status = "ok", truth = 2)
  rows <- lapply(1:2, function(rep) data.table::rbindlist(list(long_row(rep, "estimate", c(1, 3)[rep]),
    long_row(rep, "pval", c(.08, .2)[rep]))))
  sim <- completed_report_fixture(rows, combos)
  report <- SimulationFrameworkReport$new(sim)
  summary <- report$summarize()
  observed <- summary[summary$design == "balanced", ]
  missing <- summary[summary$design == "unobserved", ]
  expect_equal(nrow(summary), 2L) # replicate IDs do not duplicate reference cells
  expect_equal(observed$MSE, 1)
  expect_equal(observed$n_est, 2L)
  expect_equal(observed$size, .5) # framework alpha .1 is inherited
  expect_equal(observed$n_size, 2L)
  expect_identical(observed$design_params, 'prob_T=0.5, strata_cols=c("site", "age")')
  expect_identical(observed$inference_params, "covariate_formula=~x")
  expect_identical(observed$procedure, format(edi_wald(df = 10)))
  expect_identical(missing$design_params, "")
  expect_identical(missing$procedure, format(edi_wald(df = 10)))  # the request's spec, whatever the design
  expect_equal(missing$n_est, 0L)
  expect_equal(missing$n_cov, 0L)
  expect_equal(missing$n_size, 0L)
  expect_true(is.na(missing$coverage))
  override <- SimulationFrameworkReport$new(sim, alpha = .05)$summarize()
  expect_equal(override$size[override$design == "balanced"], 0)
})
