library(testthat)
library(EDI)

# helper_optimal_shared.R's build_optimal_design_P_H() with prior_precision = NULL computes
# M = tryCatch(solve(t(R) %*% R), error = function(e) optimal_design_pseudo_inverse(t(R) %*% R)) when
# building H -- a Moore-Penrose pseudoinverse fallback (base-R SVD with MASS::ginv()'s tolerance
# rule) for a rank-deficient design (R from the QR decomposition of
# Z0 = cbind(1, X), non-invertible when X has an exactly collinear covariate pair). Every existing
# reference to build_optimal_design_P_H() (this session's own null-prior/scalar-tau exact-value tests
# included) uses a full-rank X, so solve() always succeeds and this fallback -- confirmed via a
# zero-hit grep for "ginv" anywhere in the whole test suite -- had never actually been reached.
#   1. With an exactly collinear covariate pair, solve(t(R) %*% R) genuinely fails ("computationally
#      singular"), confirming the fallback's premise for this fixture.
#   2. optimal_design_pseudo_inverse() is invoked exactly once (a call-count probe) when building H for that same
#      rank-deficient X, and P/H exactly match an independently reconstructed pseudoinverse-based
#      computation.
#   3. On an ordinary full-rank X, optimal_design_pseudo_inverse() is never invoked (a negative control
#      confirming the fallback is genuinely conditional, not always taken).
#   4. optimal_design_pseudo_inverse() is bit-identical to MASS::ginv() (the reference implementation
#      it replaced) on full-rank, rank-deficient, all-zero and non-square inputs.

test_that("with an exactly collinear covariate pair, solve(t(R) %*% R) genuinely fails, confirming the fallback's premise", {
	set.seed(1L)
	X <- cbind(x1 = rnorm(6), x2 = NA_real_)
	X[, 2] <- 2 * X[, 1]                                                            # exactly collinear
	Z0 <- cbind(1, X)
	R <- qr.R(qr(Z0))
	# 2026-09-24: the exact wording ("computationally singular" vs "system is
	# exactly singular: U[i,j] = 0") depends on which LAPACK backend base R's
	# solve() is linked against -- confirmed to differ between this session's
	# local environment and CI (run 35960688203 shard 45), an environment
	# detail entirely outside EDI's own code (the actual fast-optimal-design
	# fallback only cares that solve() throws SOME error, not its text).
	# Matching either known variant instead of pinning one exact message.
	expect_error(solve(t(R) %*% R), "computationally singular|exactly singular")
})

test_that("the pseudoinverse fallback is invoked exactly once for a rank-deficient X, and P/H exactly match an independent pseudoinverse reconstruction", {
	set.seed(1L)
	X <- cbind(x1 = rnorm(6), x2 = NA_real_)
	X[, 2] <- 2 * X[, 1]

	ginv_calls <- 0L
	orig_ginv <- EDI:::optimal_design_pseudo_inverse
	local_mocked_bindings(optimal_design_pseudo_inverse = function(...) { ginv_calls <<- ginv_calls + 1L; orig_ginv(...) }, .package = "EDI")
	ph <- EDI:::build_optimal_design_P_H(X, "all", NULL, TRUE, need_H = TRUE)
	expect_equal(ginv_calls, 1L)

	Z0 <- cbind(1, X)
	qrZ <- qr(Z0)
	Q <- qr.Q(qrZ); R <- qr.R(qrZ)
	skip_if_not_installed("MASS")
	M_ref <- MASS::ginv(t(R) %*% R)
	# v1.0.6-TODO-21: P projects onto col(Z0), i.e. only the first rank(Z0) columns of Q
	# (the full Q Q' added an arbitrary extra direction for a rank-deficient Z0).
	expect_equal(qrZ$rank, 2L)
	P_ref <- Q[, 1:2] %*% t(Q[, 1:2])
	H_ref <- Z0 %*% (M_ref %*% M_ref) %*% t(Z0)
	expect_equal(ph$P, P_ref, tolerance = 1e-8, check.attributes = FALSE)
	expect_equal(ph$H, H_ref, tolerance = 1e-6, check.attributes = FALSE)
})

test_that("on an ordinary full-rank X, the pseudoinverse fallback is never invoked", {
	X <- cbind(x1 = c(-1, 0, 1, 2), x2 = c(2, -1, 0, 1))
	ginv_calls <- 0L
	orig_ginv <- EDI:::optimal_design_pseudo_inverse
	local_mocked_bindings(optimal_design_pseudo_inverse = function(...) { ginv_calls <<- ginv_calls + 1L; orig_ginv(...) }, .package = "EDI")
	EDI:::build_optimal_design_P_H(X, "all", NULL, TRUE, need_H = TRUE)
	expect_equal(ginv_calls, 0L)
})

test_that("optimal_design_pseudo_inverse() is bit-identical to MASS::ginv()", {
	skip_if_not_installed("MASS")
	pinv <- EDI:::optimal_design_pseudo_inverse
	set.seed(7L)
	A <- crossprod(matrix(rnorm(30), 10, 3))                                          # full rank
	B <- cbind(1, rnorm(8), NA_real_); B[, 3] <- 2 * B[, 2]; B <- crossprod(B)        # rank deficient
	C <- matrix(0, 3, 3)                                                              # all zero
	D <- matrix(rnorm(12), 3, 4)                                                      # non-square
	for (m in list(A, B, C, D)) expect_identical(pinv(m), MASS::ginv(m))
})
