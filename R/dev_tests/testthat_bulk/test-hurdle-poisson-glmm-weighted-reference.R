library(testthat)
library(EDI)

# v1.1.0-TODO-324: the kernel integrates each pair by adaptive Gauss-Hermite quadrature (centred at the pair's
# conditional mode); the reference is the independent R implementation in
# helper-hurdle-poisson-adaptive-quadrature-reference.R. The weighting rule is unchanged: a cluster's weight is the
# mean weight of its rows with y > 0 and weight > 0, multiplying its integrated log-likelihood.
test_that("weighted hurdle GLMM uses mean positive weight per retained group", {
  skip_if_not_installed("numDeriv")
  X <- cbind(1, c(-1, 0, 1, 0.5, -0.5, 0.25, 0.75))
  y <- c(2, 0, 3, 1, 4, 2, 1)
  groups <- c(8L, 8L, 8L, 2L, 2L, 4L, 4L)
  weights <- c(2, 9, 4, 0.5, 1.5, 0, -1)
  params <- c(log(2), 0.2, log(0.3))
  n_gh <- 15L
  reference <- function(par) hp_adaptive_neg_loglik(X, y, groups, par, n_gh, weights = weights)
  expect_equal(EDI:::get_hurdle_poisson_glmm_weighted_neg_loglik_cpp(
    X, y, groups, weights, params, n_gh), reference(params), tolerance = 1e-11)
  expect_equal(as.numeric(EDI:::get_hurdle_poisson_glmm_weighted_score_cpp(
    X, y, groups, weights, params, n_gh)), -numDeriv::grad(reference, params), tolerance = 1e-7)
  expect_equal(EDI:::get_hurdle_poisson_glmm_weighted_hessian_cpp(
    X, y, groups, weights, params, n_gh), -numDeriv::hessian(reference, params), tolerance = 1e-5)
  kept <- which(y > 0 & weights > 0)
  expect_equal(EDI:::get_hurdle_poisson_glmm_weighted_neg_loglik_cpp(
    X[kept, , drop = FALSE], y[kept], groups[kept], weights[kept], params, n_gh), reference(params))
})

test_that("weighted hurdle GLMM returns zero contributions with no eligible rows", {
  X <- matrix(1, 3, 1)
  params <- c(log(2), log(0.5))
  expect_equal(EDI:::get_hurdle_poisson_glmm_weighted_neg_loglik_cpp(
    X, c(0, 1, 2), 1:3, c(1, 0, -1), params), 0)
  expect_equal(EDI:::get_hurdle_poisson_glmm_weighted_score_cpp(
    X, c(0, 1, 2), 1:3, c(1, 0, -1), params), c(0, 0))
  expect_equal(EDI:::get_hurdle_poisson_glmm_weighted_hessian_cpp(
    X, c(0, 1, 2), 1:3, c(1, 0, -1), params), matrix(0, 2, 2))
})

test_that("weighted hurdle GLMM accessors reject incorrect weights and parameter lengths", {
  accessors <- list(EDI:::get_hurdle_poisson_glmm_weighted_neg_loglik_cpp,
                    EDI:::get_hurdle_poisson_glmm_weighted_score_cpp,
                    EDI:::get_hurdle_poisson_glmm_weighted_hessian_cpp)
  for (accessor in accessors) {
    expect_error(accessor(matrix(1, 2, 1), c(1, 2), 1:2, 1, c(0, -1)), "Dimension mismatch")
    expect_error(accessor(matrix(1, 2, 1), c(1, 2), 1:2, c(1, 1), 0), "params must have length")
  }
})
