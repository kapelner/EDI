library(testthat)
library(EDI)

# fast_weibull_regression() (R/EDI/R/helper_glm_fit.R) against survival::survreg called directly
# (golden). Its own survreg engine was removed by DECISION-v1.1.0-TODO-321; the native kernel must
# reproduce survreg's Weibull MLE to optimizer tolerance.

make_weibull_fixture <- function(seed, n = 80) {
	set.seed(seed)
	X <- cbind(w = rep(0:1, n / 2), x1 = rnorm(n))
	beta_true <- c(1, 0.5, -0.3)
	lp <- cbind(1, X) %*% beta_true
	sigma <- 0.7
	y <- rweibull(n, shape = 1 / sigma, scale = exp(lp))
	cens <- rexp(n, rate = 0.02)
	dead <- as.numeric(y <= cens)
	list(X = X, y = pmin(y, cens), dead = dead)
}

test_that("the native fit reproduces an independent survival::survreg(dist='weibull') fit (golden)", {
	f <- make_weibull_fixture(1L)
	res <- EDI:::fast_weibull_regression(f$y, f$dead, f$X)

	df <- data.frame(w = f$X[, "w"], x1 = f$X[, "x1"], y = f$y, dead = f$dead)
	mod <- survival::survreg(survival::Surv(y, dead) ~ w + x1, data = df, dist = "weibull")

	expect_equal(unname(res$coefficients), unname(mod$coefficients), tolerance = 1e-5)
	expect_equal(res$log_sigma, log(mod$scale), tolerance = 1e-5)
	expect_equal(unname(res$vcov), unname(mod$var), tolerance = 1e-3)
	expect_equal(res$neg_log_lik, -mod$loglik[2], tolerance = 1e-6)
})

test_that("the native intercept-only model reproduces survreg(~1) (golden)", {
	f <- make_weibull_fixture(2L)
	res <- EDI:::fast_weibull_regression(f$y, f$dead, matrix(nrow = length(f$y), ncol = 0))

	mod <- survival::survreg(survival::Surv(f$y, f$dead) ~ 1, dist = "weibull")

	expect_equal(unname(res$coefficients), unname(mod$coefficients), tolerance = 1e-5)
	expect_equal(res$log_sigma, log(mod$scale), tolerance = 1e-5)
	expect_named(res$coefficients, "(Intercept)")
})

test_that("a caller-supplied intercept column is used as the intercept, not duplicated (golden)", {
	f <- make_weibull_fixture(3L)
	X_with_intercept <- cbind("(Intercept)" = 1, f$X)
	res <- EDI:::fast_weibull_regression(f$y, f$dead, X_with_intercept)

	df <- data.frame(w = f$X[, "w"], x1 = f$X[, "x1"], y = f$y, dead = f$dead)
	mod <- survival::survreg(survival::Surv(y, dead) ~ w + x1, data = df, dist = "weibull")

	expect_equal(unname(res$coefficients), unname(mod$coefficients), tolerance = 1e-5)
})

test_that("use_rcpp is no longer an argument (the survreg engine was removed)", {
	f <- make_weibull_fixture(4L)
	expect_error(EDI:::fast_weibull_regression(f$y, f$dead, f$X, use_rcpp = FALSE), "unused argument")
})
