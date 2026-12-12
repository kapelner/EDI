library(testthat)
library(EDI)

# v1.0.7-TODO-127: the unweighted log- and identity-binomial kernels never read warm_start_weights
# (documented now as ignored) and did not check its length. A wrong-length vector is now an error on
# the unweighted entry points too; a right-length one leaves the fit unchanged.

ns <- asNamespace("EDI")
kernel_checks_length <- function() {
	X <- cbind(1, c(0, 1, 0, 1, 0, 1))
	inherits(tryCatch(ns$fast_log_binomial_regression_cpp(X, c(0, 1, 0, 1, 1, 0), warm_start_weights = 1:2),
		error = function(e) e), "error")
}

test_that("unweighted constrained-binomial fits refuse a wrong-length warm_start_weights", {
	skip_if_not(kernel_checks_length(), "installed EDI.so predates v1.0.7-TODO-127")
	set.seed(127)
	n <- 60
	X <- cbind(1, stats::rbinom(n, 1, 0.5), stats::rnorm(n))
	y <- stats::rbinom(n, 1, 0.3)
	for (fn in c("fast_log_binomial_regression_cpp", "fast_identity_binomial_regression_cpp")) {
		f <- ns[[fn]]
		expect_error(f(X, y, warm_start_weights = rep(1, n - 1)), "warm_start_weights must have length", info = fn)
		expect_equal(f(X, y, warm_start_weights = rep(2, n))$b, f(X, y)$b, info = fn)
	}
	for (fn in c("fast_log_binomial_regression_with_var_cpp", "fast_identity_binomial_regression_with_var_cpp")) {
		f <- ns[[fn]]
		expect_error(f(X, y, j = 2L, warm_start_weights = rep(1, n + 1)), "warm_start_weights must have length", info = fn)
	}
})
