library(testthat)
library(EDI)

# helper_robust_sandwich.R: robust_sandwich_meat_from_residuals (X' diag(e^2) X), robust_sandwich_vcov (bread * meat * bread),
# robust_sandwich_variance (element j, NA below the absolute variance floor or when invalid) and
# robust_sandwich_variance_from_xtwx (composition). References: sandwich::vcovHC(type = "HC0") on an lm fit, and hand
# matrix algebra for the guard branches.
#
# These R helpers were ported to C++ (src/robust_sandwich_engine.cpp; hc_sandwich_standard_errors_all_classes.md
# TODO-13, fc14c6d9): robust_sandwich_meat_cpp() and robust_sandwich_variance_from_xtwx_cpp() are exported to R;
# robust_sandwich_vcov() and robust_sandwich_variance() are now internal steps of the latter and have no R entry
# point. Their former standalone guard blocks ("vcov guards", most of "variance: index validation ...") were removed
# from this file; the guards that can still be reached are checked through the composition below. The C++ meat no
# longer accepts a data.frame (it takes a numeric matrix; every caller passes one), so that assertion was dropped.

Z <- function(x) get(x, envir = asNamespace("EDI"))
meat_f <- Z("robust_sandwich_meat_cpp"); comp_f <- Z("robust_sandwich_variance_from_xtwx_cpp")

set.seed(1); n <- 50L
X <- cbind(1, rnorm(n), rbinom(n, 1, 0.5)); y <- X %*% c(1, 0.5, -1) + rnorm(n) * (1 + abs(X[, 2]))
fit <- lm(y ~ X - 1); res <- residuals(fit)

test_that("meat equals X' diag(e^2) X; HC0 sandwich from the pieces equals sandwich::vcovHC(type = 'HC0')", {
	skip_if_not_installed("sandwich")
	meat <- meat_f(X, res)
	expect_equal(unname(meat), unname(t(X) %*% diag(res^2) %*% X), tolerance = 1e-10)
	expect_true(isSymmetric(unname(meat)))
	bread <- solve(crossprod(X))
	vc <- bread %*% meat %*% bread
	expect_equal(unname(vc), unname(sandwich::vcovHC(fit, type = "HC0")), tolerance = 1e-8)
	for (j in 1:3) {
		expect_equal(comp_f(X, res, crossprod(X), j), unname(sandwich::vcovHC(fit, type = "HC0")[j, j]), tolerance = 1e-8)
	}
})

test_that("meat guards: empty, length mismatch, non-finite entries give NULL", {
	expect_null(meat_f(matrix(0, 0, 2), numeric(0)))
	expect_null(meat_f(matrix(0, 3, 0), c(1, 2, 3)))
	expect_null(meat_f(X, res[-1]))
	Xn <- X; Xn[2, 2] <- NA; expect_null(meat_f(Xn, res))
	rn <- res; rn[3] <- Inf; expect_null(meat_f(X, rn))
})

test_that("variance index validation through the composition: out of range or non-positive j gives NA", {
	expect_true(is.na(comp_f(X, res, crossprod(X), 0)))
	expect_true(is.na(comp_f(X, res, crossprod(X), -1)))
	expect_true(is.na(comp_f(X, res, crossprod(X), NA)))
	expect_equal(comp_f(X, res, crossprod(X), 2.0), comp_f(X, res, crossprod(X), 2L))
	expect_true(is.na(comp_f(X, res * 1e-10, crossprod(X), 2)))   # below the absolute variance floor
})

test_that("perfect fit (all-zero residuals) is reported as NA rather than a zero-width interval", {
	expect_true(is.na(comp_f(X, rep(0, n), crossprod(X), 2)))
})

test_that("composition guards: singular XtWX, bad residual length, non-finite inputs give NA", {
	expect_true(is.na(comp_f(X, res, matrix(0, 3, 3), 2)))
	expect_true(is.na(comp_f(X, res[-1], crossprod(X), 2)))
	rn <- res; rn[1] <- NA; expect_true(is.na(comp_f(X, rn, crossprod(X), 2)))
	expect_true(is.na(comp_f(X, res, crossprod(X), 9)))
})

test_that("the RobustSandwichSource private methods delegate to the helpers", {
	src <- Z("RobustSandwichSource")$private
	expect_named(src, c("robust_sandwich_meat_from_residuals", "robust_sandwich_variance_from_xtwx"))
	expect_equal(src$robust_sandwich_meat_from_residuals(X, res), meat_f(X, res))
	expect_equal(src$robust_sandwich_variance_from_xtwx(X, res, crossprod(X), 3), comp_f(X, res, crossprod(X), 3))
})
