library(testthat)
library(EDI)

test_that("central gradient and marginal delta method match analytic results", {
  f <- function(theta) theta[1]^2 + 3 * theta[2]
  theta <- c(2, -1)
  grad <- EDI:::numerical_gradient_central(f, theta)
  expect_equal(grad, c(4, 3), tolerance = 1e-7)

  V <- matrix(c(0.25, 0.05, 0.05, 0.16), 2)
  got <- EDI:::marginal_estimand_delta_se(theta, V, f)
  expect_equal(got$estimate, f(theta))
  expect_equal(got$gradient, c(4, 3), tolerance = 1e-7)
  expect_equal(got$se, sqrt(drop(t(c(4, 3)) %*% V %*% c(4, 3))), tolerance = 1e-7)
})

test_that("marginal delta method returns diagnostic NA for invalid inputs", {
  bad_dim <- EDI:::marginal_estimand_delta_se(c(1, 2), diag(3), sum)
  expect_true(is.na(bad_dim$se))
  expect_true(all(is.na(bad_dim$gradient)))

  bad_function <- EDI:::marginal_estimand_delta_se(c(1, 2), diag(2), function(x) stop("boom"))
  expect_true(is.na(bad_function$estimate))
  expect_true(is.na(bad_function$se))
})

test_that("proportion response sanitizer respects boundaries", {
  expect_equal(EDI:::.sanitize_proportion_response(c(-1, 0.2, 2)), c(0, 0.2, 1))
  interior <- EDI:::.sanitize_proportion_response(c(0, 1), interior = TRUE)
  expect_true(all(interior > 0 & interior < 1))
  expect_length(EDI:::.sanitize_proportion_response(numeric()), 0L)
})

# v1.1.0-TODO-321: .weibull_aft_margin_terms() and .clayton_copula_logA() were deleted with the R optim
# fallback of .fit_clayton_weibull_aft().

test_that("survival fit helpers reject uninformative and mismatched inputs", {
  X <- cbind(w = c(0, 1, 0))
  expect_null(EDI:::.fit_standard_weibull_aft_from_matrix(c(1, 2, 3), c(0, 0, 0), X))
  # .fit_dep_cens_transform_model() was deleted as dead code (v1.1.0-TODO-321).
})

test_that("robust survival regression handles collinear predictors", {
  skip_if_not_installed("survival")
  set.seed(20260918)
  n <- 45L
  x <- rnorm(n)
  y <- exp(1 + 0.3 * x + rnorm(n, sd = 0.35))
  dead <- rep(c(1, 1, 0), length.out = n)
  fit <- robust_survreg(y, dead, cbind(x = x, duplicate = x), num_max_iter = 2)
  expect_s3_class(fit, "survreg")
  expect_true(all(is.finite(coef(fit))))
})

test_that("lean GLM summary preserves coefficient inference", {
  fit <- glm(am ~ wt + hp, data = mtcars, family = binomial())
  lean <- EDI:::summary_glm_lean(fit)
  reference <- summary(fit)
  expect_equal(lean$coefficients, reference$coefficients, tolerance = 1e-12)
  expect_equal(lean$dispersion, reference$dispersion)
  expect_identical(lean$df.residual, reference$df.residual)
})

test_that("Turnbull helpers handle insufficient groups and compute contrasts", {
  expect_warning(g <- EDI:::turnbull_npmle_group_stat(c(1, NA), c(2, 3)), "excluded 1 row")
  expect_true(is.na(g))
  expect_true(is.na(EDI:::turnbull_npmle_stat_diff(c(1, 2), c(2, 3), c(1, 1))))
  skip_if_not_installed("interval")
  L <- c(1, 2, 3, 4, 2, 3, 4, 5)
  R <- L + 1
  w <- rep(c(0, 1), each = 4)
  med_diff <- EDI:::turnbull_npmle_stat_diff(L, R, w, "median")
  rm_diff <- EDI:::turnbull_npmle_stat_diff(L, R, w, "restricted_mean")
  expect_true(is.finite(med_diff))
  expect_true(is.finite(rm_diff))
  expect_gt(med_diff, 0)
})
