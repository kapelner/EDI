# v1.0.6-TODO-238 (owner ruling DECISION-v1.0.6-TODO-238 (b), 2026-12-15): when a KK design forms no matched pair
# (design_formula = ~ 1 puts every subject in the reservoir, so every random-intercept group is a singleton) the
# pair variance of the ordinal KK CLMM / GLMM is not identified, and the fit used to slide along that ridge
# (diamonds, KK21stepwise, beta 0.5: estimates NA, 9.86, 18.4). Every procedure now fits sigma_b = 0, the
# fixed-effects cumulative-link model (a one-node rule with log sigma held fixed), with one classed warning.
# Designs with pairs are unchanged.
library(testthat)
library(EDI)

kk_ordinal_no_pairs_fixture <- function(seed = 4L, n = 60L) {
  withr::local_seed(seed)
  x <- rnorm(n)
  des <- DesignSeqOneByOneKK21stepwise$new(response_type = "ordinal", n = n,
                                           design_formula = ~ 1, verbose = FALSE)
  for (t in seq_len(n)) {
    w <- des$add_one_subject_to_experiment_and_assign(data.frame(x1 = x[t], x2 = rnorm(1)))
    des$add_one_subject_response(t, as.integer(cut(x[t] + 0.5 * w + rlogis(1), c(-Inf, -1, 0, 1, Inf))))
  }
  des
}

kk_ordinal_no_pair_links <- c(
  InferenceOrdinalKKCLMM = "logit",
  InferenceOrdinalKKCLMMProbit = "probit",
  InferenceOrdinalKKCLMMCauchit = "cauchit",
  InferenceOrdinalKKCLMMCloglog = "cloglog",
  InferenceOrdinalKKGLMM = "logit"
)

test_that("no-pair detector reads the design's match structure", {
  expect_true(EDI:::kk_ordinal_design_has_no_pairs(c(0L, 0L, NA, 0L), 4L))
  expect_true(EDI:::kk_ordinal_design_has_no_pairs(NULL, 3L))
  expect_false(EDI:::kk_ordinal_design_has_no_pairs(c(1L, 1L, 0L, 0L), 4L))
})

test_that("with no matched pair the estimate and SE are the fixed-effects cumulative-link fit, with one warning", {
  skip_on_cran()
  skip_if_not_installed("ordinal")
  des <- kk_ordinal_no_pairs_fixture()
  for (cls in names(kk_ordinal_no_pair_links)) {
    inf <- get(cls)$new(des, model_formula = ~ 1, verbose = FALSE)
    expect_warning(est <- as.numeric(inf$compute_estimate()), class = "edi_kk_no_matched_pairs_warning")
    # once per object
    expect_no_warning(inf$compute_estimate())
    priv <- inf$.__enclos_env__$private
    expect_true(priv$kk_ordinal_no_pairs, info = cls)
    y <- factor(priv$y)
    ref <- ordinal::clm(y ~ priv$w, link = kk_ordinal_no_pair_links[[cls]])
    expect_equal(est, unname(coef(ref)[["priv$w"]]), tolerance = 1e-4, info = cls)
    se <- as.numeric(suppressWarnings(inf$compute_se()))
    expect_equal(se, sqrt(vcov(ref)["priv$w", "priv$w"]), tolerance = 1e-3, info = cls)
  }
})

test_that("with no matched pair every procedure runs on the sigma_b = 0 fit", {
  skip_on_cran()
  des <- kk_ordinal_no_pairs_fixture()
  # (the nonparametric bootstrap and the jackknife are not offered on a KK21stepwise design)
  procs <- list(
    edi_wald(),
    edi_bootstrap(weights = "bayesian", B = 19, seed = 1),
    edi_randomization(r = 19, seed = 1),
    edi_randomization(r = 19, statistic = "score", seed = 1)
  )
  lik_procs <- list(edi_asymp(test = "score"), edi_asymp(test = "lik_ratio"), edi_asymp(test = "gradient"),
    edi_param_bootstrap(B = 9, seed = 1))
  for (cls in c("InferenceOrdinalKKCLMMProbit", "InferenceOrdinalKKGLMM")) {
    inf <- get(cls)$new(des, model_formula = ~ 1, verbose = FALSE)
    est <- as.numeric(suppressWarnings(inf$compute_estimate()))
    expect_true(is.finite(est), info = cls)
    pp <- if (cls == "InferenceOrdinalKKGLMM") c(procs, lik_procs) else procs
    for (pr in pp) {
      p <- as.numeric(suppressWarnings(inf$compute_pval(procedure = pr)))
      expect_true(is.finite(p) && p >= 0 && p <= 1, info = paste(cls, pr$family))
    }
    # the percentile Bayesian-bootstrap CI is centred on the estimate (it sat 0.6-0.9 away before)
    ci <- as.numeric(suppressWarnings(inf$compute_ci(procedure = edi_bootstrap(weights = "bayesian", B = 49, seed = 2))))
    expect_true(all(is.finite(ci)) && ci[1] <= est && est <= ci[2], info = cls)
  }
})

test_that("no-pair KK GLMM likelihood-ratio statistic equals the fixed-effects one", {
  skip_on_cran()
  skip_if_not_installed("ordinal")
  des <- kk_ordinal_no_pairs_fixture()
  inf <- InferenceOrdinalKKGLMM$new(des, model_formula = ~ 1, verbose = FALSE)
  suppressWarnings(inf$compute_estimate())
  priv <- inf$.__enclos_env__$private
  y <- factor(priv$y)
  full <- ordinal::clm(y ~ priv$w)
  null <- ordinal::clm(y ~ 1)
  p_ref <- stats::pchisq(2 * (as.numeric(logLik(full)) - as.numeric(logLik(null))), 1, lower.tail = FALSE)
  p <- as.numeric(suppressWarnings(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio"))))
  expect_equal(p, p_ref, tolerance = 1e-4)
})

test_that("designs with matched pairs keep the free random-intercept variance", {
  skip_on_cran()
  withr::local_seed(5)
  n <- 40L
  des <- DesignSeqOneByOneKK14$new(response_type = "ordinal", n = n, verbose = FALSE)
  for (t in seq_len(n)) {
    des$add_one_subject_to_experiment_and_assign(data.frame(x = sin(t)))
    des$add_one_subject_response(t, (t %% 3L) + 1L)
  }
  for (cls in c("InferenceOrdinalKKCLMM", "InferenceOrdinalKKGLMM")) {
    inf <- get(cls)$new(des, model_formula = ~ 1, verbose = FALSE)
    priv <- inf$.__enclos_env__$private
    expect_false(priv$kk_ordinal_no_pairs, info = cls)
    expect_no_warning(inf$compute_estimate(), class = "edi_kk_no_matched_pairs_warning")
    args <- list(X = matrix(1), K = 3L, n_gh = 60L)
    sz <- if (cls == "InferenceOrdinalKKGLMM") priv$glmm_sigma_zero_args(args) else priv$clmm_sigma_zero_args(args)
    expect_identical(sz, args, info = cls)
  }
})
