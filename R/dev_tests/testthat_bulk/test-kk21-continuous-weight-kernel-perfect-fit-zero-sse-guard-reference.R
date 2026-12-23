library(testthat)
library(EDI)

# kk21_continuous_weights_cpp (kk21_weights.cpp) has a distinct degenerate branch from the already-
# tested "constant column" (varx <= eps) case: when the univariate OLS fit of y on column j is
# EXACTLY perfect (sse <= 0.0, i.e. every residual is exactly zero in floating point), sigma2/se_b1
# are never computed and the column gets the minimal eps weight instead of a (nonsensical,
# division-by-zero) infinite t-statistic. The existing reference test
# (test-kk21-univariate-weight-kernels-continuous-logistic-ordinal-references-and-ordinal-ssq-key-
# bug.R) only exercises the constant-column and tiny-n degenerate branches; this "perfectly fitting
# column" branch had no test reference anywhere. A column that is an exact integer-arithmetic affine
# function of an integer y reliably drives the accumulated sum-of-squares to exact floating-point
# zero (verified directly below); a column with real-valued noise-free correlation does NOT reliably
# hit this branch, since floating-point rounding in the running sums usually leaves a tiny positive
# residual instead of an exact zero.

# v1.0.7-TODO-50 (owner rule 2026-11-18, kk21_apply_perfect_predictor_rule() in kk21_weights.cpp): a covariate whose
# fit leaves a relative SSE of at most 1e-10 (with >= 5 residual df) is a "perfect predictor"; perfect predictors
# split the weight uniformly when they are the only ones carrying weight, else they share 90% and the other columns
# get the remaining 10% in proportion to their usual weights. Both a floating-point-near-perfect and an exact
# (sse == 0) fit are perfect under that rule, so neither gets the eps weight (or a huge t-statistic) any more.

K <- function(x) get(x, envir = asNamespace("EDI"))
eps <- .Machine$double.eps

test_that("an inexact (non-integer) perfect linear relationship is a perfect predictor and carries all the weight", {
	set.seed(1); n <- 20L
	x1 <- rnorm(n)
	y <- 3 + 2 * x1
	w <- K("kk21_continuous_weights_cpp")(cbind(x1), y)
	expect_equal(w, 1)
})

test_that("an exact integer-arithmetic perfect fit is a perfect predictor: all the weight alone, 90% beside another column", {
	n <- 20L
	x2 <- 1:n
	y2 <- 3 + 2 * x2
	w2 <- K("kk21_continuous_weights_cpp")(cbind(x2), y2)
	expect_equal(w2, 1)

	# a second, unrelated column in the same call gets the remaining 10%
	set.seed(2); x3 <- rnorm(n)
	W <- K("kk21_continuous_weights_cpp")(cbind(x2, x3), y2)
	expect_equal(W, c(0.9, 0.1))
})
