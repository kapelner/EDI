library(testthat)
library(EDI)

# v1.1.0-TODO-299: each suite side runs the compute_pval() / compute_ci() verb with the sentinel's
# spec; these doubles expose the verbs and record the spec and control they get. The class-support
# registry entry (types, tests) is mocked through run_all_inference_object_support().
# DECISION-v1.1.0-TODO-299am (d): the suite's "wald" sentinel (the asymptotic default) is gated on the
# asymptotic_inference capability, which every class providing "wald" now also provides.

verb_double <- function(capabilities, pval = function(spec) .5, ci = function(spec) c(-1, 1), calls = new.env()) {
  list(capabilities = function() capabilities,
    compute_pval = function(procedure, estimate_type, estimand, control, ...) {
      calls$pv <- list(spec = procedure, control = control, estimate_type = estimate_type)
      pval(procedure)
    },
    compute_ci = function(alpha, procedure, estimate_type, estimand, control, ...) {
      calls$ci <- list(alpha = alpha, spec = procedure, control = control)
      ci(procedure)
    })
}

test_that("suite sides run the sentinel's spec with progress off and the verb's own delta default", {
  local_mocked_bindings(run_all_inference_object_support = function(inf_obj) list(bootstrap_ci_types = "percentile",
    bootstrap_pval_types = "studentized"), .package = "EDI")
  calls <- new.env()
  inf <- verb_double(c("wald", "asymptotic_inference", "parametric_likelihood_bootstrap", "nonparametric_bootstrap"),
    pval = function(spec) .25, ci = function(spec) c(-2, 3), calls = calls)
  res <- EDI:::run_all_inference_call_pval_for_method(inf, "wald")
  expect_identical(res[c("pval", "method")], list(pval = .25, method = "wald"))
  expect_identical(calls$pv$spec$family, "wald")
  expect_false(calls$pv$control$show_progress)
  expect_identical(calls$pv$estimate_type, "auto")
  res <- EDI:::run_all_inference_call_pval_for_method(inf, "param_boot_direct", seed = 11L)
  expect_identical(res$method, "param_boot_direct")
  expect_identical(calls$pv$spec$args$statistic, "estimate")
  expect_identical(calls$pv$spec$args$seed, 11L)
  res <- EDI:::run_all_inference_call_ci_for_method(inf, .1, "bootstrap", "percentile")
  expect_identical(res[c("lower", "upper", "method")], list(lower = -2, upper = 3, method = "bootstrap"))
  expect_identical(calls$ci$alpha, .1)
  expect_identical(calls$ci$spec$args$type, "percentile")
  res <- EDI:::run_all_inference_call_pval_for_method(inf, "bootstrap", "studentized")
  expect_identical(calls$pv$spec$args$type, "studentized")
  # The double returns plain numbers, so the row records the requested spec.
  expect_identical(res$procedure, format(calls$pv$spec))
  before <- as.list(calls)
  # v1.0.7-TODO-131: a type with no CI (no p-value) on this side is not run, so it
  # reports an NA method and says why, instead of naming the sentinel as attempted.
  expect_equal(EDI:::run_all_inference_call_ci_for_method(inf, .1, "bootstrap", "studentized"),
               list(lower = NA_real_, upper = NA_real_, method = NA_character_, procedure = NA_character_,
                    skipped = "type 'studentized' has no CI for this class"))
  expect_equal(EDI:::run_all_inference_call_pval_for_method(inf, "bootstrap", "percentile"),
               list(pval = NA_real_, method = NA_character_, procedure = NA_character_,
                    skipped = "type 'percentile' has no p-value for this class"))
  expect_identical(as.list(calls), before)
})

test_that("suite retains attempted methods and original failure diagnostics", {
  local_mocked_bindings(run_all_inference_object_support = function(inf_obj) NULL, .package = "EDI")
  inf <- verb_double(c("wald", "asymptotic_inference"), pval = function(spec) stop("p-value fixture failed"), ci = function(spec) stop("interval fixture failed"))
  wald <- format(edi_wald())
  expect_equal(EDI:::run_all_inference_call_ci_for_method(inf, .05, "wald"),
    list(lower = NA_real_, upper = NA_real_, method = "wald", procedure = wald, error = "interval fixture failed"))
  expect_equal(EDI:::run_all_inference_call_pval_for_method(inf, "wald"),
    list(pval = NA_real_, method = "wald", procedure = wald, error = "p-value fixture failed"))
  for (interval in list(c(NA_real_, 1), c(-Inf, Inf), c(-1, 0, 1), NULL)) {
    inf <- verb_double(c("wald", "asymptotic_inference"), ci = function(spec) interval)
    expect_equal(EDI:::run_all_inference_call_ci_for_method(inf, .05, "wald"),
      list(lower = NA_real_, upper = NA_real_, method = "wald", procedure = wald, error = "returned a non-finite interval"))
  }
  for (value in list(NA_real_, Inf, c(.1, .2), NULL)) {
    inf <- verb_double(c("wald", "asymptotic_inference"), pval = function(spec) value)
    expect_equal(EDI:::run_all_inference_call_pval_for_method(inf, "wald"),
      list(pval = NA_real_, method = "wald", procedure = wald, error = "returned a non-finite p-value"))
  }
})

test_that("unsupported suite requests never call alternative procedures", {
  local_mocked_bindings(run_all_inference_object_support = function(inf_obj) list(testing_types = c("wald", "score", "lik_ratio"),
    capabilities = c("likelihood_tests", "randomization_test")), .package = "EDI")
  inf <- verb_double(c("likelihood_tests", "randomization_test"),
    pval = function(spec) stop("must not be called"), ci = function(spec) stop("must not cascade"))
  inf$supports_rand_pval_for_incidence <- function() FALSE
  # An unknown sentinel has nothing to skip; a known one that is not run here
  # carries the reason in `skipped` (v1.0.7-TODO-131).
  expect_equal(EDI:::run_all_inference_call_ci_for_method(inf, .05, "unrecognized"),
    list(lower = NA_real_, upper = NA_real_, method = NA_character_, procedure = NA_character_))
  expect_equal(EDI:::run_all_inference_call_pval_for_method(inf, "unrecognized"),
    list(pval = NA_real_, method = NA_character_, procedure = NA_character_))
  expect_skipped_side <- function(res, pattern) {
    expect_true(is.na(res$method))
    expect_true(is.na(res$procedure))
    expect_true(all(is.na(unlist(res[intersect(c("lower", "upper", "pval"), names(res))]))))
    expect_match(res$skipped, pattern)
  }
  for (method in c("wald", "lik_ratio_bartlett_exact", "lik_ratio_bartlett_approx", "gradient")) {
    pattern <- switch(method, wald = "does not offer asymptotic_inference", gradient = "gradient test is not supported", "no Bartlett correction")
    expect_skipped_side(EDI:::run_all_inference_call_ci_for_method(inf, .05, method), pattern)
    expect_skipped_side(EDI:::run_all_inference_call_pval_for_method(inf, method), pattern)
  }
  expect_skipped_side(EDI:::run_all_inference_call_pval_for_method(inf, "rand"), "not available for this incidence design")
})
