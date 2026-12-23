# v1.0.6-TODO-238: with no matched pair (a KK design whose design formula has no covariate puts every
# subject in the reservoir, so every random-intercept group is a singleton) the random-intercept variance
# of the ordinal KK CLMM / GLMM is not identified (for probit not at all). The Bayesian-bootstrap weighted
# refit used to slide along that ridge to a large sigma and rescale beta_T, so the percentile CI sat
# 0.6-0.9 away from the class's own estimate. Owner ruling DECISION-v1.0.6-TODO-238 (b) (2026-12-15): with no
# matched pair every procedure, the weighted refit included, fits sigma_b = 0 (the fixed-effects cumulative-link
# model), so a weighted refit equals ordinal::clm(weights = ) (singleton groups: weighting outside the integral is
# weighting each row).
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

kk_ordinal_bb_draws <- function(inf, n_draws = 8L, seed = 11L) {
  priv <- inf$.__enclos_env__$private
  ctx <- priv$build_bayesian_bootstrap_context()
  priv$current_bayesian_bootstrap_context <- ctx
  withr::local_seed(seed)
  vapply(seq_len(n_draws), function(b) {
    wts <- stats::rgamma(ctx$n_units, shape = 1)
    suppressWarnings(inf$compute_estimate_with_bootstrap_weights(wts / mean(wts), estimate_only = TRUE))
  }, numeric(1))
}

test_that("singleton-group detector", {
  expect_true(EDI:::kk_ordinal_groups_all_singletons(1:5))
  expect_false(EDI:::kk_ordinal_groups_all_singletons(c(1L, 1L, 2L, 3L)))
  expect_false(EDI:::kk_ordinal_groups_all_singletons(integer(0)))
})

test_that("no-pair KK ordinal mixed-model Bayesian-bootstrap refits stay centred on the estimate", {
  skip_on_cran()
  des <- kk_ordinal_no_pairs_fixture()
  m <- des$.__enclos_env__$private$m
  expect_true(all(is.na(m) | m == 0L))
  for (cls in c("InferenceOrdinalKKCLMM", "InferenceOrdinalKKCLMMProbit", "InferenceOrdinalKKGLMM")) {
    inf <- get(cls)$new(des, model_formula = ~ 1, verbose = FALSE)
    est <- suppressWarnings(inf$compute_estimate())
    expect_true(is.finite(est), info = cls)
    draws <- kk_ordinal_bb_draws(inf)
    expect_true(all(is.finite(draws)), info = cls)
    # The weighted refits are sigma_b = 0 fits (the fixed-effects model), as the estimate is.
    expect_true(inf$.__enclos_env__$private$kk_ordinal_no_pairs, info = cls)
    expect_lt(abs(stats::median(draws) - est), 0.25)
    expect_lt(max(abs(draws - est)), 1.5)
  }
})

test_that("a no-pair weighted refit equals the weighted fixed-effects fit", {
  skip_on_cran()
  skip_if_not_installed("ordinal")
  des <- kk_ordinal_no_pairs_fixture()
  inf <- InferenceOrdinalKKCLMMProbit$new(des, model_formula = ~ 1, verbose = FALSE)
  suppressWarnings(inf$compute_estimate())
  priv <- inf$.__enclos_env__$private
  ctx <- priv$build_bayesian_bootstrap_context()
  priv$current_bayesian_bootstrap_context <- ctx
  withr::local_seed(8)
  wts <- stats::rgamma(ctx$n_units, shape = 1)
  wts <- wts / mean(wts)
  b <- suppressWarnings(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE))
  rw <- priv$expand_subject_or_block_weights_to_row_weights(wts)
  y <- factor(priv$y)
  wv <- priv$w
  ref <- suppressWarnings(ordinal::clm(y ~ wv, link = "probit", weights = rw))
  expect_equal(b, unname(coef(ref)[["wv"]]), tolerance = 1e-4)
})

test_that("near-constant weights reproduce the probit estimate when no pair exists", {
  skip_on_cran()
  # Probit with singleton groups: P(Y <= k) = Phi((alpha_k - eta) / sqrt(1 + sigma^2)), a flat ridge in
  # sigma; without holding sigma the refit lands at another point of the ridge (another beta_T scale).
  des <- kk_ordinal_no_pairs_fixture()
  inf <- InferenceOrdinalKKCLMMProbit$new(des, model_formula = ~ 1, verbose = FALSE)
  est <- suppressWarnings(inf$compute_estimate())
  priv <- inf$.__enclos_env__$private
  ctx <- priv$build_bayesian_bootstrap_context()
  priv$current_bayesian_bootstrap_context <- ctx
  withr::local_seed(3)
  wts <- 1 + stats::runif(ctx$n_units, -0.05, 0.05)
  expect_equal(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE), est, tolerance = 0.05)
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
  inf <- InferenceOrdinalKKCLMM$new(des, model_formula = ~ 1, verbose = FALSE)
  priv <- inf$.__enclos_env__$private
  expect_true(any(duplicated(priv$clmm_group_id())))
  expect_false(priv$kk_ordinal_no_pairs)
})
