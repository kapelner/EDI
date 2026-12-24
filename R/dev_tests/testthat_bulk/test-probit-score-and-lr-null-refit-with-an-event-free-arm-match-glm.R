library(testthat)
library(EDI)

# v1.0.7-TODO-134: with no events in the control arm the full probit fit has its intercept far out. The null refit
# started there diverged without converging, so the likelihood-ratio p-value was 0 and the score p-value NA on data
# as weak as 0/25 against 1/25. References: stats::glm() (likelihood ratio) and stats::chisq.test() (score).

for (events in list(c(control = 0L, treated = 1L), c(control = 0L, treated = 4L), c(control = 3L, treated = 0L))) local({
  ev <- events
  test_that(sprintf("probit score and LR p-values, %d control and %d treated events", ev[["control"]], ev[["treated"]]), {
    for (seed in 1:5) {
      set.seed(seed)
      x <- rnorm(50L); w <- rep(1:0, each = 25L)
      y <- numeric(50L)
      y[sample(which(w == 1), ev[["treated"]])] <- 1
      y[sample(which(w == 0), ev[["control"]])] <- 1
      des <- DesignFixediBCRD$new(n = 50L, response_type = "incidence", seed = seed)
      des$add_all_subjects_to_experiment(data.frame(x = x))
      des$assign_w_to_all_subjects(w_precomputed = w)
      des$add_all_subject_responses(y)
      inf <- InferenceIncidProbitRegr$new(des, model_formula = ~1)
      lr <- suppressWarnings(as.numeric(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio"))))
      score <- suppressWarnings(as.numeric(inf$compute_pval(procedure = edi_asymp(test = "score"))))
      control <- stats::glm.control(epsilon = 1e-12, maxit = 100L)
      null <- stats::glm(y ~ 1, family = stats::binomial("probit"), control = control)
      full <- suppressWarnings(stats::glm(y ~ w, family = stats::binomial("probit"), control = control))
      expect_equal(lr, stats::pchisq(null$deviance - full$deviance, 1, lower.tail = FALSE), tolerance = 1e-5)
      # Without covariates the score test is the Pearson chi-square test of the 2 x 2 table.
      expect_equal(score, suppressWarnings(stats::chisq.test(table(w, y), correct = FALSE)$p.value), tolerance = 1e-5)
    }
  })
})
