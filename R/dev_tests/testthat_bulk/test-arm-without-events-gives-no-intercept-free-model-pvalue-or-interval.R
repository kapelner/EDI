library(testthat)
library(EDI)

# v1.0.7-TODO-134: when one arm has no events the model's treatment coefficient diverges. The negative binomial and
# Weibull fits then dropped the intercept, so their p-values tested the treated arm's log mean (or log time), not a
# treatment effect, although the estimate was NA. The zero-inflated classes returned a one-sided piece of an
# acceptance set that is unbounded on both sides. All of these are NA now; the randomization p-value at "no effect"
# does not need the estimate and stays.

quiet <- function(expr) suppressMessages(suppressWarnings(expr))
num <- function(x) as.numeric(quiet(x))
make_design <- function(response_type, n = 40L) {
  set.seed(7)
  des <- DesignFixediBCRD$new(n = n, response_type = response_type, seed = 1L)
  des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
  des$assign_w_to_all_subjects()
  des
}
count_design <- function(zero_arm) {
  des <- make_design("count")
  w <- des$get_w()
  des$add_all_subject_responses(ifelse(w == zero_arm, 0, stats::rpois(length(w), 1.2)))
  des
}
survival_design <- function(censored_arm) {
  des <- make_design("survival")
  w <- des$get_w(); time <- round(stats::rexp(length(w)), 3); event <- w != censored_arm
  des$add_all_subject_responses(ys = ifelse(event, time, NA), y_Ls = ifelse(event, NA, time), y_Rs = ifelse(event, NA, Inf))
  des
}
no_progress <- edi_control(show_progress = FALSE)

for (arm in 0:1) local({
  zero_arm <- arm
  for (cls in c("InferenceCountNegBin", "InferenceSurvivalWeibullRegr")) local({
    cl <- cls
    test_that(sprintf("%s: no estimate means no model-based p-value or interval (arm %d without events)", cl, zero_arm), {
      des <- if (cl == "InferenceCountNegBin") count_design(zero_arm) else survival_design(zero_arm)
      generator <- getExportedValue("EDI", cl)
      for (formula in c(~., ~1)) {
        new <- function() generator$new(des, model_formula = formula)
        expect_true(is.na(num(new()$compute_estimate())))
        for (procedure in list(edi_wald(), edi_asymp(test = "score"), edi_asymp(test = "lik_ratio"))) {
          expect_true(is.na(num(new()$compute_pval(procedure = procedure))))
          expect_true(all(is.na(num(new()$compute_ci(procedure = procedure)))))
        }
      }
      inf <- generator$new(des); inf$set_seed(1)
      expect_lt(num(inf$compute_pval(procedure = edi_randomization(r = 99L), control = no_progress)), 0.05)
    })
  })
  test_that(sprintf("zero-inflated classes: no randomization interval when only one arm has positive counts (arm %d all zero)", zero_arm), {
    des <- count_design(zero_arm)
    for (generator in list(InferenceCountZeroInflatedPoisson, InferenceCountZeroInflatedNegBin)) {
      inf <- generator$new(des); inf$set_seed(1)
      expect_warning(ci <- suppressMessages(inf$compute_ci(procedure = edi_randomization(r = 99L), control = no_progress)),
        "do not identify the count part's treatment effect")
      expect_true(all(is.na(as.numeric(ci))))
      inf <- generator$new(des); inf$set_seed(1)
      expect_lt(num(inf$compute_pval(procedure = edi_randomization(r = 99L), control = no_progress)), 0.05)
    }
  })
})

test_that("the Weibull model reports nothing when every time is right-censored", {
  des <- make_design("survival")
  des$add_all_subject_responses(y_Ls = round(stats::rexp(40L), 3), y_Rs = rep(Inf, 40L))
  for (formula in c(~., ~1)) {
    new <- function() InferenceSurvivalWeibullRegr$new(des, model_formula = formula)
    expect_true(is.na(num(new()$compute_estimate())))
    for (procedure in list(edi_wald(), edi_asymp(test = "score"), edi_asymp(test = "lik_ratio"))) {
      expect_true(is.na(num(new()$compute_pval(procedure = procedure))))
    }
  }
})

test_that("the Weibull model still fits interval-censored data without exact event times", {
  des <- make_design("survival")
  time <- stats::rexp(40L) + 0.1
  des$add_all_subject_responses(y_Ls = time * 0.8, y_Rs = time * 1.2)
  inf <- InferenceSurvivalWeibullRegr$new(des, model_formula = ~1)
  expect_true(is.finite(num(inf$compute_estimate())))
  expect_true(is.finite(num(inf$compute_pval(procedure = edi_wald()))))
})

test_that("the zero-inflated randomization interval is still returned when both arms have positive counts", {
  des <- make_design("count")
  des$add_all_subject_responses(stats::rpois(40L, 1.2))
  inf <- InferenceCountZeroInflatedPoisson$new(des); inf$set_seed(1)
  expect_true(all(is.finite(num(inf$compute_ci(procedure = edi_randomization(r = 99L), control = no_progress)))))
})
