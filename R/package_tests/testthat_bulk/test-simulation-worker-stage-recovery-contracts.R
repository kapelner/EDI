library(testthat)
library(EDI)

# These fixtures isolate orchestration: no statistical optimizer or background
# worker is needed to distinguish constructor, estimate and inference failures.
stage_worker_condition <- function(stage) {
  structure(list(message = paste("fixture failed at", stage), call = NULL),
    class = c("fixture_worker_error", "error", "condition"))
}

StageWorkerInference <- R6::R6Class("StageWorkerInference", public = list(
  failure = NULL,
  initialize = function(design, failure = "none") {
    if (failure == "inference_initialize") stop(stage_worker_condition(failure))
    self$failure <- failure
  },
  supports = function(capability) stats::setNames(list(capability == "wald"), capability),
  compute_estimate = function() {
    if (self$failure == "estimate") stop(stage_worker_condition("estimate"))
    .75
  },
  # v1.1.0-TODO-299: the worker calls compute_pval() / compute_ci().
  compute_pval = function(procedure, control, ...) {
    if (self$failure == "inference_call") stop(stage_worker_condition("inference_call"))
    .125
  },
  compute_ci = function(alpha, procedure, control, ...) c(1.5, -.25)
))

StageWorkerBrokenDesign <- R6::R6Class("StageWorkerBrokenDesign", public = list(
  initialize = function(response_type, n, marker = "design-param") {
    stop(stage_worker_condition("design_build"))
  }
))

stage_worker_state <- function() {
  list(response_type = "continuous", cond_exp_func_model = "linear", n = 8L,
    p = 1L, betaT = .5, alpha = .05, Nrep_Y_w = 1L, stop_on_error = FALSE,
    custom_replication_data_generator = function(...) {
      list(X = data.frame(x = seq_len(8L)), y_linear_model = seq_len(8L))
    },
    custom_apply_treatment_and_noise = function(y_linear_model, w, ...) {
      list(y = y_linear_model + .5 * w, dead = rep(1L, length(w)))
    },
    design_classes = list(DesignFixedBernoulli), design_labels = "healthy-design",
    design_params = list(list()), inference_classes = list(StageWorkerInference),
    inference_labels = "fixture-inference", inference_ctor_params = list(list()),
    inf_types = c("estimate", "wald_pval", "wald_ci"),
    inference_type_params = EDI:::sim_parse_inference_procedures(list(wald = edi_wald())))
}

run_stage_worker <- function(state, progress_cb = NULL) {
  sim <- SimulationFramework$new(response_type = "continuous",
    design_classes_and_params = list(DesignFixedBernoulli),
    inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
    inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"), n = 8L, p = 1L,
    Nrep_W = 1L, Nrep_Y_w = 1L, results_filename = tempfile(fileext = ".csv"),
    verbose = FALSE)
  sim$.__enclos_env__$private$.run_single_replication_in_worker(3L, state, progress_cb)
}

test_that("design failures retain metadata and recover into later designs", {
  for (fatal in c(FALSE, TRUE)) {
    state <- stage_worker_state()
    state$stop_on_error <- fatal
    state$design_classes <- list(StageWorkerBrokenDesign, DesignFixedBernoulli)
    state$design_labels <- c("broken-design", "healthy-design")
    state$design_params <- list(list(marker = "design-param"), list())
    out <- run_stage_worker(state)
    expect_length(out$errors, 1L)
    err <- out$errors[[1L]]
    expect_identical(err$stage, "design_build")
    expect_identical(err$design, "broken-design")
    expect_identical(err$design_params, list(marker = "design-param"))
    expect_identical(err$metadata$design_class, "StageWorkerBrokenDesign")
    expect_identical(err$metadata$condition_class, class(stage_worker_condition("design_build")))
    expect_identical(err$rep, 3L)
    if (fatal) {
      expect_null(out$results_dt)
      expect_identical(out$fatal_error, err)
    } else {
      expect_null(out$fatal_error)
      expect_identical(out$results_dt$design, rep("healthy-design", 3L))
    }
  }
})

test_that("inference failures respect stopping mode and retain completed rows", {
  for (stage in c("inference_initialize", "estimate", "inference_call")) {
    for (fatal in c(FALSE, TRUE)) {
      state <- stage_worker_state()
      state$stop_on_error <- fatal
      state$inference_classes <- rep(list(StageWorkerInference), 2L)
      state$inference_labels <- c("completed-inference", "broken-inference")
      state$inference_ctor_params <- list(list(), list(failure = stage))
      progress <- 0L
      out <- run_stage_worker(state, function() progress <<- progress + 1L)
      expect_length(out$errors, 1L)
      err <- out$errors[[1L]]
      expect_identical(err$stage, stage)
      expect_identical(err$inference, "broken-inference")
      expect_identical(err$inference_params, list(failure = stage))
      expect_identical(err$metadata$condition_class, class(stage_worker_condition(stage)))
      expect_identical(err$error_message, paste("fixture failed at", stage))
      expect_identical(err$rep, 3L)
      # DECISION-v1.1.0-TODO-299y: one long row per call.
      completed <- out$results_dt[out$results_dt$inference_class == "completed-inference"]
      expect_identical(completed$value[completed$quantity == "estimate"], .75)
      expect_equal(completed$value[completed$quantity == "pval"], .125)
      expect_equal(completed$lower[completed$quantity == "ci"], -.25)
      expect_equal(completed$upper[completed$quantity == "ci"], 1.5)
      expect_identical(progress, nrow(out$results_dt))
      if (fatal) {
        expect_identical(out$fatal_error, err)
        # the broken object's estimate row is recorded before its failing p-value call stops the run
        expect_equal(nrow(out$results_dt), if (stage == "inference_call") 4L else 3L)
      } else {
        expect_null(out$fatal_error)
        broken <- out$results_dt[out$results_dt$inference_class == "broken-inference"]
        if (stage == "inference_initialize") expect_equal(nrow(broken), 0L)
        if (stage == "estimate") {
          expect_true(is.na(broken$value[broken$quantity == "estimate"]))
          expect_identical(broken$status[broken$quantity == "estimate"], "error")
          expect_equal(broken$value[broken$quantity == "pval"], .125)
        }
        if (stage == "inference_call") {
          expect_true(is.na(broken$value[broken$quantity == "pval"]))
          expect_identical(broken$status[broken$quantity == "pval"], "error")
          expect_equal(broken$upper[broken$quantity == "ci"], 1.5)
        }
      }
      if (stage == "inference_call") {
        expect_identical(err$inference_type, "wald_pval")
        expect_identical(err$inference_type_params, format(edi_wald()))
        expect_identical(err$metadata$procedure, format(edi_wald()))
      }
    }
  }
})

test_that("plan rejected inference constructors are skipped without worker errors", {
  state <- stage_worker_state()
  state$stop_on_error <- TRUE
  state$inference_classes <- rep(list(StageWorkerInference), 2L)
  state$inference_labels <- c("rejected-inference", "allowed-inference")
  state$inference_ctor_params <- list(list(failure = "inference_initialize"), list())
  state$valid_combo_keys <- "healthy-design|allowed-inference|wald_pval"
  out <- run_stage_worker(state)
  expect_length(out$errors, 0L)
  expect_null(out$fatal_error)
  expect_identical(out$results_dt$inference_class, rep("allowed-inference", 3L))
})

test_that("cached inference types advance progress and bypass completed estimates", {
  on.exit(EDI:::clear_result_key_store_cpp(), add = TRUE)
  for (cached in list(character(), "wald_pval", c("estimate", "wald_pval", "wald_ci"))) {
    EDI:::init_result_key_store_cpp(2L)
    state <- stage_worker_state()
    state$stop_on_error <- TRUE
    if (length(cached) > 0L) {
      EDI:::add_to_result_key_store_cpp(rep("continuous", length(cached)),
        rep("linear", length(cached)), rep(8L, length(cached)),
        rep(1L, length(cached)), rep(.5, length(cached)), rep(3L, length(cached)),
        rep("healthy-design", length(cached)), rep("fixture-inference", length(cached)),
        cached)
    }
    if (length(cached) == 3L) {
      # A completed inference must not attempt a fresh estimate on resume.
      state$inference_ctor_params <- list(list(failure = "estimate"))
    }
    progress <- 0L
    out <- run_stage_worker(state, function() progress <<- progress + 1L)
    expect_length(out$errors, 0L)
    expect_null(out$fatal_error)
    expect_equal(out$skipped_count, length(cached))
    expect_identical(progress, 3L)
    if (length(cached) == 3L) {
      expect_null(out$results_dt)
    } else {
      expect_identical(EDI:::sim_call_key(out$results_dt$request, out$results_dt$quantity), setdiff(state$inf_types, cached))
    }
  }
})
