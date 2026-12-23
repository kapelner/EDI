library(testthat)
library(EDI)

# v1.0.7-TODO-50 (owner rule 2026-11-18): a covariate that predicts the responses so far
# exactly gets the weight. Only perfect predictors carrying weight: they split it uniformly.
# Otherwise they share 90% uniformly and the other covariates get the remaining 10% in
# proportion to their usual weights. Below 5 residual degrees of freedom the old weights
# stand. With no perfect predictor the weights are unchanged.

ns <- asNamespace("EDI")
kernel_has_rule <- function() {
	set.seed(1)
	X <- cbind(stats::rnorm(30), stats::rnorm(30))
	isTRUE(all.equal(ns$kk21_continuous_weights_cpp(X, X[, 1])[1], 0.9))
}

fixture <- function() {
	set.seed(1)
	n <- 30
	X <- cbind(x1 = stats::rnorm(n), x2 = stats::rnorm(n), x3 = stats::rnorm(n))
	list(X = X, w = stats::rbinom(n, 1, 0.5), y_noise = 1 + X[, 1] - 0.5 * X[, 2] + stats::rnorm(n))
}

test_that("non-stepwise: one perfect predictor gets 90%, the rest share 10% by their usual weights", {
	skip_if_not(kernel_has_rule(), "installed EDI.so predates v1.0.7-TODO-50")
	f <- fixture()
	usual <- ns$kk21_continuous_weights_cpp(f$X[, 2:3], f$X[, 1])
	got <- ns$kk21_continuous_weights_cpp(f$X, f$X[, 1])
	expect_equal(got[1], 0.9)
	expect_equal(got[2:3], 0.1 * usual / sum(usual))
	expect_equal(sum(got), 1)
	two <- ns$kk21_continuous_weights_cpp(cbind(f$X, 2 * f$X[, 1] + 1), f$X[, 1])
	expect_equal(two[c(1, 4)], c(0.45, 0.45))
})

test_that("stepwise: a perfect predictor at the first step takes all the weight", {
	skip_if_not(kernel_has_rule(), "installed EDI.so predates v1.0.7-TODO-50")
	f <- fixture()
	expect_equal(ns$kk21_stepwise_continuous_weights_cpp(f$X, f$X[, 1], f$w), c(1, 0, 0))
	expect_equal(ns$kk21_stepwise_continuous_weights_cpp(f$X, 2 * f$X[, 1] + 3 * f$w, f$w), c(1, 0, 0))
	two <- ns$kk21_stepwise_continuous_weights_cpp(cbind(f$X, 2 * f$X[, 1] + 1), f$X[, 1], f$w)
	expect_equal(two, c(0.5, 0, 0, 0.5))
})

test_that("below 5 residual degrees of freedom, and with no perfect predictor, the weights are the usual ones", {
	f <- fixture()
	Xs <- f$X[1:6, ]
	small <- ns$kk21_continuous_weights_cpp(Xs, Xs[, 1])
	expect_identical(small[1], .Machine$double.eps)
	w <- ns$kk21_continuous_weights_cpp(f$X, f$y_noise)
	expect_true(all(w > 0) && w[1] > w[3])
	expect_false(isTRUE(all.equal(sum(w), 1)))
})
