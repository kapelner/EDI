library(testthat)
library(EDI)

# EDI's closed-form least-squares kernels (fast_ols_cpp / fast_ols_with_var_cpp: normal equations
# solved by Eigen LDLT, ColPivHouseholderQR fallback) against stats::lm.fit / lm.wfit (LINPACK
# Householder QR, dqrdc2 with tolerance 1e-7) on the design shapes EDI's call sites build: an
# intercept, the treatment indicator, and covariates (raw, centered, with treatment interactions
# as in Lin's estimator, and sqrt(weight)-scaled rows as in the Bayesian-bootstrap WLS paths).
#
# What this pins (and why the remaining stats::lm.fit call sites were NOT switched):
#   * On full-rank designs the coefficients agree to roughly kappa(X)^2 * 1e-16 (normal equations
#     square the condition number), i.e. <= 1e-10 relative for kappa <= 1e3 -- close, but not the
#     bit-identical results lm.fit gives, so swapping an estimate path would shift frozen
#     references by more than the 1e-12 allowed.
#   * On rank-deficient designs lm.fit returns NA for the aliased column (pivoting it out), which
#     EDI's callers test with is.finite(coef[j]); fast_ols_cpp returns finite numbers there instead.
# The paths that already use the native kernel (OLS Bayesian-bootstrap draws, risk-difference
# weighted fits, KK OLS weighted fits) check full rank with qr() first and keep lm.wfit as the
# fallback; the weighted test below checks that pairing.

ns <- asNamespace("EDI")
fast_ols_cpp <- get("fast_ols_cpp", envir = ns)

make_design <- function(n, p, kind) {
	w <- rbinom(n, 1, 0.5)
	Xc <- matrix(rnorm(n * p), n) %*% diag(10^runif(p, -1, 1), p)
	if (kind == "centered") Xc <- scale(Xc, scale = FALSE)
	X <- cbind(1, w, Xc)
	if (kind == "lin") {
		Xc <- scale(Xc, scale = FALSE)
		X <- cbind(1, w, Xc, w * Xc)
	}
	X
}

test_that("full-rank designs: fast_ols_cpp coefficients agree with lm.fit to kappa^2 * eps", {
	set.seed(20261214)
	worst_scaled <- 0
	worst_treat <- 0
	for (rep in 1:300) {
		n <- sample(c(12, 40, 200, 1000), 1); p <- sample(1:5, 1)
		X <- make_design(n, p, c("raw", "centered", "lin")[rep %% 3 + 1])
		if (qr(X)$rank < ncol(X)) next
		y <- drop(X %*% rnorm(ncol(X))) + rnorm(n)
		a <- stats::lm.fit(X, y)$coefficients
		b <- as.numeric(fast_ols_cpp(X, y)$b)
		k <- kappa(X, exact = TRUE)
		err <- max(abs(b - a)) / max(abs(a))
		worst_scaled <- max(worst_scaled, err / (k^2 * .Machine$double.eps))
		worst_treat <- max(worst_treat, abs(b[2] - a[2]) / max(abs(a)))
	}
	expect_lt(worst_scaled, 10)
	expect_lt(worst_treat, 1e-9)
})

test_that("sqrt-weight scaling of fast_ols_cpp reproduces lm.wfit on full-rank weighted designs", {
	set.seed(7)
	for (rep in 1:100) {
		n <- sample(c(20, 100, 500), 1)
		X <- make_design(n, sample(1:3, 1), "raw")
		if (qr(X)$rank < ncol(X)) next
		y <- drop(X %*% rnorm(ncol(X))) + rnorm(n)
		wts <- rexp(n)
		a <- stats::lm.wfit(X, y, wts)$coefficients
		b <- as.numeric(fast_ols_cpp(X * sqrt(wts), y * sqrt(wts))$b)
		expect_lt(max(abs(b - a)) / max(abs(a)), 1e-10)
	}
})

test_that("rank-deficient designs: lm.fit aliases the redundant column (NA), the native kernel does not", {
	set.seed(3)
	X <- cbind(1, rbinom(30, 1, 0.5), rnorm(30))
	X <- cbind(X, 2 * X[, 3])
	y <- rnorm(30)
	a <- stats::lm.fit(X, y)$coefficients
	expect_true(is.na(a[4]))
	b <- tryCatch(as.numeric(fast_ols_cpp(X, y)$b), error = function(e) NULL)
	expect_true(is.null(b) || all(is.finite(b)))
})
