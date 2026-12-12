library(testthat)
library(EDI)

# Finite sentinel values and recorded arguments separate result dispatch from
# the numerical algorithms exercised by the inference-specific test files.
# v1.1.0-TODO-299: the worker calls the compute_pval() / compute_ci() quantities with
# procedure specs; the double records the spec's family and tuning.
# DECISION-v1.1.0-TODO-299y: the worker writes one long row per call (the estimate,
# then each request's p-value and CI), keyed internally "estimate" / "<request>_<quantity>".
row_keys <- function(dt) EDI:::sim_call_key(dt$request, dt$quantity)
DispatchWorkerInference <- R6::R6Class("DispatchWorkerInference", public = list(
  recorder = NULL, values = NULL, capabilities = NULL,
  initialize = function(design, recorder, values, capabilities) {
    self$recorder <- recorder
    self$values <- values
    self$capabilities <- capabilities
  },
  supports = function(capability) {
    stats::setNames(list(capability %in% self$capabilities), capability)
  },
  compute_estimate = function() private$record("estimate", list()),
  compute_pval = function(procedure, control, ...) private$record(private$key(procedure, "pval"), private$args(procedure, control)),
  compute_ci = function(alpha, procedure, control, ...) private$record(private$key(procedure, "ci"), c(list(alpha = alpha), private$args(procedure, control)))
), private = list(
key = function(spec, q) {
  id = switch(spec$family, wald = "wald", asymp = "wald", exact = "exact", bootstrap = "bootstrap", randomization = "rand", spec$family)
  paste0(id, "_", q)
},
args = function(spec, control) {
  a = spec$args
  out = list()
  if (!is.null(a[["B", exact = TRUE]])) out$B = a[["B", exact = TRUE]]
  if (!is.null(a[["r", exact = TRUE]])) out$r = a[["r", exact = TRUE]]
  pe = a[["pval_epsilon", exact = TRUE]]
  if (!is.null(pe) && !identical(pe, "auto")) out$pval_epsilon = pe
  if (!identical(control$na.rm, "auto")) out$na.rm = control$na.rm
  out$show_progress = control$show_progress
  out
},
record = function(type, args) {
  self$recorder$calls[[length(self$recorder$calls) + 1L]] <- list(type = type, args = args)
  self$values[[type]]
}))

dispatch_worker_fixture <- function(response_type = "continuous") {
  recorder <- new.env(parent = emptyenv())
  recorder$calls <- list()
  values <- list(estimate = .8, wald_pval = .1, wald_ci = c(-1, 1),
    exact_pval = .15, exact_ci = c(3, -3), bootstrap_pval = .2,
    bootstrap_ci = c(-2, 2), rand_pval = .25, rand_ci = c(-4, 4))
  state <- list(response_type = response_type, cond_exp_func_model = "linear",
    n = 8L, p = 1L, betaT = .5, alpha = .05, Nrep_Y_w = 1L,
    stop_on_error = TRUE, B_boot = 11L, r_rand = 13L, pval_epsilon = .002,
    custom_replication_data_generator = function(...) {
      list(X = data.frame(x = seq_len(8L)), y_linear_model = seq_len(8L))
    },
    custom_apply_treatment_and_noise = function(y_linear_model, w, ...) {
      list(y = rep(c(0, 1), 4L), dead = rep(1L, 8L))
    }, design_classes = list(DesignFixedBernoulli), design_labels = "dispatch-design",
    design_params = list(list()), inference_classes = list(DispatchWorkerInference),
    inference_labels = "dispatch-inference", inference_ctor_params = list(list(
      recorder = recorder, values = values, capabilities = c("wald", "exact_test",
        "nonparametric_bootstrap", "randomization_test", "randomization_ci"))),
    inf_types = names(EDI:::sim_parse_inference_procedures(NULL)), inference_type_params = EDI:::sim_parse_inference_procedures(NULL))
  list(state = state, recorder = recorder)
}

dispatch_worker_run <- function(state, progress_cb = NULL) {
  sim <- SimulationFramework$new(response_type = state$response_type,
    design_classes_and_params = list(DesignFixedBernoulli),
    inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
    inference_procedures = "wald", quantities = c("estimate", "pval"), n = 8L, p = 1L,
    Nrep_W = 1L, Nrep_Y_w = 1L, results_filename = tempfile(fileext = ".csv"),
    verbose = FALSE)
  sim$.__enclos_env__$private$.run_single_replication_in_worker(3L, state, progress_cb)
}

test_that("all worker inference families collect results and fill the specs' counts", {
  fixture <- dispatch_worker_fixture()
  progress <- 0L
  out <- dispatch_worker_run(fixture$state, function() progress <<- progress + 1L)
  expect_length(out$errors, 0L)
  expect_null(out$fatal_error)
  expect_identical(progress, 9L)
  expect_identical(row_keys(out$results_dt), c("estimate", "wald_pval", "wald_ci", "exact_pval", "exact_ci",
    "bootstrap_pval", "bootstrap_ci", "rand_pval", "rand_ci"))
  expect_identical(names(out$results_dt), EDI:::EDI_SIM_RESULT_COLUMNS)
  expect_true(all(out$results_dt$status == "ok"))
  expect_equal(out$results_dt[quantity == "estimate"]$value, .8)
  expect_equal(out$results_dt$truth, rep(.5, 9L))
  pvals <- out$results_dt[quantity == "pval"]
  expect_equal(pvals$value, c(.1, .15, .2, .25))
  expect_true(all(is.na(pvals$lower) & is.na(pvals$upper)))
  cis <- out$results_dt[quantity == "ci"]
  expect_equal(cis$lower, c(-1, -3, -2, -4))
  expect_equal(cis$upper, c(1, 3, 2, 4))
  expect_true(all(is.na(cis$value)))
  expect_identical(cis$covered, rep(TRUE, 4L))
  calls <- stats::setNames(lapply(fixture$recorder$calls, `[[`, "args"),
    vapply(fixture$recorder$calls, `[[`, character(1L), "type"))
  expect_identical(calls$wald_ci, list(alpha = .05, show_progress = FALSE))
  expect_identical(calls$exact_ci, list(alpha = .05, show_progress = FALSE))
  expect_identical(calls$bootstrap_pval, list(B = 11L, na.rm = TRUE, show_progress = FALSE))
  expect_identical(calls$bootstrap_ci, list(alpha = .05, B = 11L, na.rm = TRUE, show_progress = FALSE))
  expect_identical(calls$rand_pval, list(r = 13L, na.rm = TRUE, show_progress = FALSE))
  expect_identical(calls$rand_ci, list(alpha = .05, r = 13L, pval_epsilon = .002, show_progress = FALSE))
  # Each row records the spec it ran (the double returns plain numbers, so the requested spec).
  expect_true(all(grepl("^edi_", out$results_dt[quantity != "estimate"]$procedure)))
})

test_that("a user spec's own tuning wins over B_boot / r_rand", {
  fixture <- dispatch_worker_fixture()
  fixture$state$inference_type_params <- EDI:::sim_parse_inference_procedures(list(bootstrap = edi_bootstrap(B = 17L), rand = edi_randomization(r = 19L)))
  fixture$state$inf_types <- names(fixture$state$inference_type_params)
  out <- dispatch_worker_run(fixture$state)
  expect_length(out$errors, 0L)
  calls <- stats::setNames(lapply(fixture$recorder$calls, `[[`, "args"),
    vapply(fixture$recorder$calls, `[[`, character(1L), "type"))
  expect_identical(calls$bootstrap_ci$B, 17L)
  expect_identical(calls$rand_pval$r, 19L)
  expect_identical(calls$rand_ci$r, 19L)
})

test_that("empty and nonfinite successful results preserve a usable result schema", {
  fixture <- dispatch_worker_fixture()
  values <- fixture$state$inference_ctor_params[[1L]]$values
  values["estimate"] <- list(NULL)
  values["exact_pval"] <- list(numeric())
  values$bootstrap_pval <- c(.2, .3)
  values$rand_pval <- Inf
  values$wald_ci <- .1
  values$bootstrap_ci <- c(NA_real_, Inf)
  values$rand_ci <- numeric()
  fixture$state$inference_ctor_params[[1L]]$values <- values
  out <- dispatch_worker_run(fixture$state)
  expect_length(out$errors, 0L)
  expect_equal(nrow(out$results_dt), 9L)
  dt <- out$results_dt
  by_key <- function(k) dt[row_keys(dt) == k]
  expect_true(is.na(by_key("estimate")$value))
  expect_identical(by_key("estimate")$status, "nonest")
  expect_true(is.na(by_key("exact_pval")$value))
  expect_true(is.na(by_key("rand_pval")$value))
  expect_identical(by_key("rand_pval")$status, "nonest")
  expect_equal(by_key("bootstrap_pval")$value, .2)
  for (type in c("wald_ci", "rand_ci")) {
    row <- by_key(type)
    expect_true(is.na(row$lower) && is.na(row$upper))
    expect_identical(row$status, "nonest")
  }
  row <- by_key("bootstrap_ci")
  expect_true(is.na(row$lower))
  expect_identical(row$upper, Inf)
  expect_identical(row$status, "nonest")
})

test_that("unsupported capabilities and response restrictions are refused rows, never calls", {
  # DECISION-v1.1.0-TODO-299y: a request the object does not offer is a refused row, not a hole.
  fixture <- dispatch_worker_fixture()
  fixture$state$inference_ctor_params[[1L]]$capabilities <- character()
  out <- dispatch_worker_run(fixture$state)
  expect_length(out$errors, 0L)
  expect_identical(vapply(fixture$recorder$calls, `[[`, character(1L), "type"), "estimate")
  expect_equal(nrow(out$results_dt), 9L)
  expect_identical(out$results_dt[quantity != "estimate"]$status, rep("refused", 8L))
  expect_true(all(nzchar(out$results_dt[quantity != "estimate"]$message)))
  fixture <- dispatch_worker_fixture("incidence")
  out <- dispatch_worker_run(fixture$state)
  expect_length(out$errors, 0L)
  expect_identical(row_keys(out$results_dt[status == "refused"]), "rand_ci")
  expect_false("rand_ci" %in% vapply(fixture$recorder$calls, `[[`, character(1L), "type"))
})

test_that("nested response replications carry actual indices and custom estimands", {
  fixture <- dispatch_worker_fixture()
  fixture$state$Nrep_Y_w <- 3L
  fixture$state$inf_types <- c("estimate", "exact_ci")
  fixture$state$make_estimand_fn <- function(betaT) {
    function(y_linear_model, state) mean(y_linear_model) + betaT
  }
  out <- dispatch_worker_run(fixture$state)
  expect_length(out$errors, 0L)
  expect_identical(out$results_dt$rep, rep(7:9, each = 2L))
  expect_equal(out$results_dt$truth, rep(5, 6L))
  expect_equal(out$results_dt[quantity == "estimate"]$value, rep(.8, 3L))
  expect_identical(out$results_dt$simulation_mode, rep("crdg+catn+cte", 6L))
})

test_that("nonfinite and empty estimates are recorded as missing without stopping", {
  for (estimate in list(Inf, NaN, numeric())) {
    fixture <- dispatch_worker_fixture()
    fixture$state$inf_types <- c("estimate", "exact_ci")
    fixture$state$inference_ctor_params[[1L]]$values["estimate"] <- list(estimate)
    out <- dispatch_worker_run(fixture$state)
    expect_length(out$errors, 0L)
    expect_null(out$fatal_error)
    expect_identical(out$results_dt[quantity == "estimate"]$value, NA_real_)
    expect_identical(out$results_dt[quantity == "estimate"]$status, "nonest")
    expect_equal(out$results_dt[quantity == "ci"]$lower, -3)
    expect_equal(out$results_dt[quantity == "ci"]$upper, 3)
  }
})

test_that("observational DGP estimands override standard class-based estimands", {
  for (with_state in c(FALSE, TRUE)) {
    fixture <- dispatch_worker_fixture()
    fixture$state$inf_types <- "exact_ci"
    observed <- list()
    make_data <- function(n, p, rep) {
      observed <<- list(n = n, p = p, rep = rep)
      # v1.0.6-TODO-187: a DGP's w must be 0/1 (w_precomputed rejects -1).
      w <- rep(c(0L, 1L), n / 2L)
      list(X = data.frame(x = seq_len(n)), w = w,
        y = 2 * w, true_estimand = 4)
    }
    fixture$state$custom_dgp <- if (with_state) {
      function(n, p, rep, state) {
        data <- make_data(n, p, rep)
        observed$state_rep <<- state$rep
        data
      }
    } else make_data
    out <- dispatch_worker_run(fixture$state)
    worker_errors <- vapply(out$errors, function(error) error$error_message, character(1L))
    expect_true(length(out$errors) == 0L, info = paste(worker_errors, collapse = "\n"))
    expect_equal(out$results_dt$truth, 4)
    expect_equal(observed$n, 8L)
    expect_equal(observed$p, 1L)
    expect_equal(observed$rep, 3L)
    if (with_state) expect_equal(observed$state_rep, 3L)
  }
})
