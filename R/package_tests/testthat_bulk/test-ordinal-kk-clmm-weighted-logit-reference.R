library(testthat)
library(EDI)

# DECISION-v1.1.0-TODO-321c (owner, 2026-12-15): the native weighted CLMM refit multiplies each pair's (and each
# reservoir subject's) integrated log-likelihood by its weight; ordinal::clmm(weights = ) weights each row inside the
# integral, so they differ under these non-uniform weights. Per DECISION-v1.1.0-TODO-321h the estimate and SE are
# pinned to the native values computed 2026-12-15, and the package golden fits ordinal::clmm to the unit-replicated
# data (these weights are integers, so that is the same likelihood); clmm's SE is unavailable there (its Hessian is
# not positive definite at its sigma ~ 0 fit), so only the estimate is compared with it.
# Old pins (clmm weighted): beta 1.16937747485 / SE 0.470449585833 (first and third tests, tolerance 1e-6 / 2e-5),
# beta 1.07506303393 / SE 0.477645708752 (zero-weight test).

kk_clmm_weighted_logit_fixture <- function() {
  withr::local_seed(715)
  y <- rep(1:3, length.out = 37L)
  des <- DesignSeqOneByOneKK14$new(n = length(y), response_type = "ordinal",
                                  verbose = FALSE)
  for (i in seq_along(y)) {
    des$add_one_subject_to_experiment_and_assign(data.frame(x = sin(i)))
    des$add_one_subject_response(i, y[i])
  }
  inf <- InferenceOrdinalKKCLMM$new(des, model_formula = ~ 1, verbose = FALSE)
  private <- inf$.__enclos_env__$private
  context <- private$build_bayesian_bootstrap_context()
  private$current_bayesian_bootstrap_context <- context
  list(inf = inf, private = private, context = context, y = y,
       w = des$get_w(), weights = rep(c(1, 2, 3, 2), length.out = context$n_units))
}

# ordinal::clmm on the data with each matched unit replicated weights[u] times (integer weights).
kk_clmm_weighted_logit_reference <- function(fixture, weights) {
  members <- lapply(seq_along(weights), function(u) which(fixture$context$row_to_unit == u))
  copies <- rep(seq_along(weights), as.integer(weights))
  dat <- data.frame(y = ordered(fixture$y), w = fixture$w)[unlist(members[copies]), ]
  dat$group_id <- factor(rep(seq_along(copies), lengths(members[copies])))
  ordinal::clmm(y ~ w + (1 | group_id), data = dat, link = "logit", nAGQ = 20L, Hess = FALSE)
}

test_that("KK CLMM logit expands matched-unit weights and retains the random intercept", {
  skip_if_not_installed("ordinal")
  fixture <- kk_clmm_weighted_logit_fixture()
  sizes <- tabulate(fixture$context$row_to_unit)
  expect_true(any(sizes == 2L))
  expect_true(any(sizes == 1L))
  expect_true(all(sizes %in% c(1L, 2L)))
  beta <- 1.08621451009
  se <- 0.445826116801
  expect_equal(fixture$inf$compute_estimate_with_bootstrap_weights(fixture$weights),
               beta, tolerance = 1e-6)
  expect_equal(fixture$private$last_weighted_refit$s_beta_hat_T, se, tolerance = 1e-6)
  expect_equal(fixture$inf$compute_estimate_with_bootstrap_weights(
    fixture$weights, estimate_only = TRUE), beta, tolerance = 2e-5)
  # Golden: observed gap 1.0e-5 (fixed vs adaptive 20-node quadrature).
  reference <- kk_clmm_weighted_logit_reference(fixture, fixture$weights)
  expect_equal(beta, unname(coef(reference)["w"]), tolerance = 1e-4)
  expect_true(is.na(fixture$private$last_weighted_refit$s_beta_hat_T))
})

test_that("KK CLMM logit excludes whole zero-weight pairs and reservoir subjects", {
  skip_if_not_installed("ordinal")
  fixture <- kk_clmm_weighted_logit_fixture()
  sizes <- tabulate(fixture$context$row_to_unit)
  zero_units <- c(which(sizes == 2L)[1L], which(sizes == 1L)[1L])
  weights <- fixture$weights
  weights[zero_units] <- 0
  expect_equal(sum(weights[fixture$context$row_to_unit] == 0), 3L)
  beta <- fixture$inf$compute_estimate_with_bootstrap_weights(weights)
  expect_equal(beta, 0.997662362717, tolerance = 1e-6)
  expect_equal(fixture$private$last_weighted_refit$s_beta_hat_T, 0.456981159166, tolerance = 2e-5)
  # Golden: observed gap 9.1e-6.
  reference <- kk_clmm_weighted_logit_reference(fixture, weights)
  expect_equal(beta, unname(coef(reference)["w"]), tolerance = 1e-4)
  expect_true(is.na(fixture$inf$compute_estimate_with_bootstrap_weights(weights * 0)))
  expect_true(is.na(fixture$private$last_weighted_refit$s_beta_hat_T))
})

test_that("KK CLMM logit can reuse an ordinal coefficient and information warm start", {
  skip_if_not_installed("ordinal")
  fixture <- kk_clmm_weighted_logit_fixture()
  # The warm start is ordinal::clmm's row-weighted fit (a nearby point with a positive-definite information).
  row_weights <- fixture$weights[fixture$context$row_to_unit]
  dat <- data.frame(y = ordered(fixture$y), w = fixture$w,
                    group_id = factor(fixture$private$clmm_group_id()), weight = row_weights)
  start_fit <- ordinal::clmm(y ~ w + (1 | group_id), data = dat, weights = weight, link = "logit",
                             nAGQ = 20L, Hess = TRUE)
  params <- unname(coef(start_fit))
  fisher <- solve(vcov(start_fit))
  fixture$private$set_fit_warm_start(params, "params", fisher = fisher)
  expect_equal(fixture$private$get_fit_warm_start_for_length("params", 3L), params)
  expect_equal(fixture$inf$compute_estimate_with_bootstrap_weights(fixture$weights),
               1.08621451009, tolerance = 1e-6)
  expect_equal(fixture$private$last_weighted_refit$s_beta_hat_T, 0.445826116801, tolerance = 2e-5)
  expect_equal(fixture$private$get_fit_warm_start_for_length("params", 3L), params)
})
