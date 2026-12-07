library(testthat)
library(EDI)

serial_observational_data <- function(n, p, rep) {
  list(X = data.frame(x = seq_len(n)), w = rep(c(0L, 1L), n / 2L),
    y = as.vector(rbind(c(-1, 0, 1, 2), c(1, 3, 4, 7) + .25 * rep)),
    true_estimand = 2)
}

serial_observational_sim <- function(filename, reps, include_ci, resume) {
  # v1.1.0-TODO-299: the CI level is the framework's alpha (the 1.0.x per-type alpha = .1 is gone).
  SimulationFramework$new(response_type = "continuous",
    design_classes_and_params = list(DesignFixedBernoulli),
    inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
    inference_procedures = "wald", quantities = if (include_ci) c("estimate", "pval", "ci") else c("estimate", "pval"),
    alpha = .1, n = 8L, p = 1L, betaT = 0,
    Nrep_W = reps, Nrep_Y_w = 1L, num_cores = 1L, seed = 1642L,
    custom_dgp = serial_observational_data, results_filename = filename,
    continue_from_last_result_row = resume, save_to_disk_every_n_rep = 1L,
    verbose = FALSE, turn_off_asserts_for_speed = TRUE)
}

test_that("resume files without a simulation_mode column inherit the configured mode; pre-1.1.0 files error", {
  folder <- tempfile("edi_legacy_resume_")
  dir.create(folder)
  on.exit(unlink(folder, recursive = TRUE), add = TRUE)
  filename <- file.path(folder, "results.csv")
  # DECISION-v1.1.0-TODO-299y: long rows, one per call.
  rows <- data.table::data.table(response_type = "continuous",
    cond_exp_func_model = "linear", n = 8L, p = 1L, betaT = 0, rep = rep(1:2, each = 2L),
    design = "Bernoulli", inference_class = "mean", request = c(NA, "wald", NA, "wald"),
    quantity = c("estimate", "pval", "estimate", "pval"), value = c(3, .1, 4, .2), status = "ok", truth = 2)
  data.table::fwrite(rows, filename)
  sim <- serial_observational_sim(filename, 2L, FALSE, TRUE)
  loaded <- sim$.__enclos_env__$private$.load_existing_results()
  expect_equal(nrow(loaded), 4L)
  expect_identical(loaded$simulation_mode, rep("custom_dgp", 4L))
  expect_identical(names(loaded), EDI:::EDI_SIM_RESULT_COLUMNS)
  expect_equal(loaded$value, rows$value)
  expect_identical(loaded$request, rows$request)
  expect_true(all(is.na(loaded$procedure)))
  # A 1.0.x results file (one row per inference type) is not converted (no converter, owner ruling).
  old <- data.table::data.table(response_type = "continuous",
    cond_exp_func_model = "linear", n = 8L, p = 1L, betaT = 0, rep = 1:2,
    design = "Bernoulli", inference = "mean", inference_type = "wald_pval",
    estimate = c(3, 4), ci_lo = NA_real_, ci_hi = NA_real_,
    pval = c(.1, .2), true_estimand = 2)
  data.table::fwrite(old, filename)
  sim_old <- serial_observational_sim(filename, 2L, FALSE, TRUE)
  expect_error(sim_old$.__enclos_env__$private$.load_existing_results(), "pre-1.1.0 layout")
})

test_that("serial observational runs fill missing methods and reps on resume", {
  # Both formats use the real serial run path, native duplicate-key store,
  # statistical inference, incremental flush, and completed report collection.
  for (extension in c(".csv", ".csv.bz2")) {
    folder <- tempfile("edi_serial_resume_")
    dir.create(folder)
    on.exit(unlink(folder, recursive = TRUE), add = TRUE)
    filename <- file.path(folder, paste0("results", extension))
    set.seed(7351L)
    original_rng <- .Random.seed
    first <- serial_observational_sim(filename, 2L, FALSE, FALSE)
    first$run()
    expect_identical(.Random.seed, original_rng)
    original <- SimulationFrameworkReport$new(first)$get_results()
    # DECISION-v1.1.0-TODO-299y: one row per call (estimate + p-value per rep).
    expect_equal(nrow(original), 4L)
    expect_identical(sort(unique(original$rep)), 1:2)
    expect_identical(original$simulation_mode, rep("custom_dgp", 4L))
    expect_true(file.exists(filename))

    resumed <- serial_observational_sim(filename, 3L, TRUE, TRUE)
    resumed$run()
    expect_identical(.Random.seed, original_rng)
    report <- SimulationFrameworkReport$new(resumed, alpha = .05)  # power at .05; coverage at the CIs' .1
    raw <- report$get_results()
    expect_length(report$get_errors(), 0L)
    expect_equal(nrow(raw), 9L)
    expect_equal(nrow(unique(raw[, c("rep", "request", "quantity"), with = FALSE])), 9L)
    expect_identical(sort(unique(raw$rep)), 1:3)
    expect_identical(sort(unique(raw$quantity)), c("ci", "estimate", "pval"))
    expect_equal(raw$truth, rep(2, 9L))
    ests <- raw[raw$quantity == "estimate"][order(rep)]
    pvals <- raw[raw$quantity == "pval"][order(rep)]
    cis <- raw[raw$quantity == "ci"][order(rep)]
    expect_true(all(raw$status == "ok"))
    expect_equal(ests$value[1:2], original[original$quantity == "estimate"][order(rep)]$value)
    expect_equal(pvals$value[1:2], original[original$quantity == "pval"][order(rep)]$value)

    # Welch's test is an independent implementation of the actual estimator,
    # arm-specific variance, degrees of freedom, p-value and interval.
    expected <- lapply(1:3, function(rep) {
      treated <- c(1, 3, 4, 7) + .25 * rep
      control <- c(-1, 0, 1, 2)
      test <- stats::t.test(treated, control, conf.level = .9)
      list(estimate = mean(treated) - mean(control), pval = test$p.value,
        ci = as.numeric(test$conf.int))
    })
    estimates <- vapply(expected, `[[`, numeric(1L), "estimate")
    pv <- vapply(expected, `[[`, numeric(1L), "pval")
    ci <- do.call(rbind, lapply(expected, `[[`, "ci"))
    expect_equal(ests$value, estimates, tolerance = 1e-12)
    expect_equal(pvals$value, pv, tolerance = 1e-12)
    expect_equal(cis$lower, ci[, 1L], tolerance = 1e-12)
    expect_equal(cis$upper, ci[, 2L], tolerance = 1e-12)
    expect_identical(cis$covered, ci[, 1L] <= 2 & ci[, 2L] >= 2)
    expect_true(all(is.na(cis$value)))
    expect_true(all(is.na(pvals$lower) & is.na(pvals$upper)))
    wide <- report$get_results(wide = TRUE)
    expect_equal(nrow(wide), 3L)
    expect_equal(wide[order(rep)]$estimate, estimates, tolerance = 1e-12)
    expect_equal(wide[order(rep)]$ci_lower, ci[, 1L], tolerance = 1e-12)

    disk <- SimulationFrameworkReport$new(filename)$get_results()
    data.table::setorderv(raw, c("rep", "request", "quantity"))
    data.table::setorderv(disk, c("rep", "request", "quantity"))
    data.table::setcolorder(disk, names(raw))
    data.table::setindex(disk, NULL)
    data.table::setindex(raw, NULL)
    expect_equal(disk, raw, tolerance = 1e-12, ignore_attr = TRUE)
    summary <- report$summarize()
    expect_equal(nrow(summary), 1L)
    expect_identical(summary$request, "wald")
    expect_equal(summary$MSE, mean((estimates - 2)^2), tolerance = 1e-12)
    expect_equal(summary$n_est, 3L)
    expect_equal(summary$n_cov, 3L)
    expect_equal(summary$coverage, mean(ci[, 1L] <= 2 & ci[, 2L] >= 2))
    expect_equal(summary$ci_length, mean(ci[, 2L] - ci[, 1L]), tolerance = 1e-12)
    expect_equal(summary$n_pow, 3L)
    expect_equal(summary$power, mean(pv < .05))
    expect_equal(summary$n_size, 0L)
    expect_true(is.na(summary$size))
    expect_identical(summary$procedure, "suite kind \"wald\"")

    # A fully resumed run must collect its existing results without duplicates.
    complete <- serial_observational_sim(filename, 3L, TRUE, TRUE)
    complete$run()
    complete_raw <- SimulationFrameworkReport$new(complete)$get_results()
    data.table::setorderv(complete_raw, c("rep", "request", "quantity"))
    data.table::setcolorder(complete_raw, names(raw))
    data.table::setindex(complete_raw, NULL)
    data.table::setindex(raw, NULL)
    expect_equal(complete_raw, raw,
      tolerance = 1e-12, ignore_attr = TRUE)
  }
})
