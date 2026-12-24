library(testthat)
library(EDI)

# v1.0.7-TODO-184: optional case weights in fast_robust_regression_cpp(). A weight says how often a row counts
# (a bootstrap draw's weights), so integer weights must equal row replication, and "M" must match
# MASS::rlm(wt.method = "case").

robust_case_weight_data = function(seed, n = 70L) {
	set.seed(seed)
	X = cbind(1, rbinom(n, 1, 0.5), rnorm(n))
	list(X = X, y = as.numeric(X %*% c(1, 0.5, -0.4)) + rt(n, 3), k = as.numeric(rmultinom(1L, n, rep(1, n))), w = rexp(n))
}

test_that("no weights and weights of one give identical results", {
	for (seed in 1:3) for (method in c("M", "MM")) for (eo in c(TRUE, FALSE)) {
		d = robust_case_weight_data(seed)
		expect_identical(
			fast_robust_regression_cpp(d$X, d$y, method = method, estimate_only = eo, weights = rep(1, nrow(d$X))),
			fast_robust_regression_cpp(d$X, d$y, method = method, estimate_only = eo)
		)
	}
})

test_that("integer weights equal row replication for M and MM (estimate, scale, variance)", {
	for (seed in 1:5) for (method in c("M", "MM")) {
		d = robust_case_weight_data(seed)
		i = rep(seq_along(d$y), d$k)
		a = fast_robust_regression_cpp(d$X, d$y, method = method, weights = d$k, maxit = 500L, tol = 1e-11)
		b = fast_robust_regression_cpp(d$X[i, ], d$y[i], method = method, maxit = 500L, tol = 1e-11)
		expect_equal(a$coefficients, b$coefficients, tolerance = 1e-7)
		expect_equal(a$scale, b$scale, tolerance = 1e-7)
		expect_equal(a$ssq_b_j, b$ssq_b_j, tolerance = 1e-6)
		expect_null(a$sandwich_parts)
	}
})

test_that("M with weights matches MASS::rlm with wt.method = \"case\"", {
	skip_if_not_installed("MASS")
	for (seed in 1:5) {
		d = robust_case_weight_data(seed)
		fit = fast_robust_regression_cpp(d$X, d$y, method = "M", weights = d$w, maxit = 500L, tol = 1e-11)
		ref = MASS::rlm(d$X, d$y, weights = d$w, wt.method = "case", maxit = 500, acc = 1e-11)
		expect_equal(as.numeric(fit$coefficients), unname(coef(ref)), tolerance = 1e-7)
		expect_equal(sqrt(fit$ssq_b_j), summary(ref)$coefficients[2L, "Std. Error"], tolerance = 1e-6)
	}
})

test_that("unusable weights are errors", {
	d = robust_case_weight_data(1)
	n = length(d$y)
	expect_error(fast_robust_regression_cpp(d$X, d$y, weights = rep(1, n - 1L)))
	expect_error(fast_robust_regression_cpp(d$X, d$y, weights = c(-1, rep(1, n - 1L))), "nonnegative")
	expect_error(fast_robust_regression_cpp(d$X, d$y, weights = rep(0, n)), "positive sum")
	expect_error(fast_robust_regression_cpp(d$X, d$y, weights = c(NA, rep(1, n - 1L))), "finite")
})
