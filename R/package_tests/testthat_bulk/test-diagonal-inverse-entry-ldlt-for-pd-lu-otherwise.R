library(testthat)
library(EDI)

# DECISION-v1.1.0-TODO-321n and DECISION-v1.1.0-TODO-321m (owner 2026-12-15), DECISION-v1.1.0-TODO-321o (pending):
# compute_diagonal_inverse_entry() (src/_helper_functions_core.h), the variance entry of about 25 C++ fitters,
# symmetrizes its matrix, (M + t(M)) / 2, then uses the diagonally pivoted LDLT when it succeeds with no negative
# pivot (positive definite, or structurally singular: unchanged) and a partial-pivoting LU (R's solve() algorithm)
# otherwise (indefinite). Eigen's LDLT has no 2x2 pivots, so on an indefinite matrix it used to act as a silent
# pseudo-inverse ([[1e-12, 1], [1, 1e-12]] gave entry [1,1] = 0, solve() gives -1e-12). An indefinite matrix with no
# inverse gives NaN, the routine's failure signal (callers map NaN / non-positive to NA, -1 or a fallback). The
# routine is reached from R through its existing export eigen_compute_single_entry_on_diagonal_of_inverse_matrix_cpp().
# Golden reference: base solve().

ns <- asNamespace("EDI")
skip_unless_native_diagonal_inverse_entry <- function() {
	skip_if(inherits(tryCatch(getNativeSymbolInfo("_EDI_eigen_compute_single_entry_on_diagonal_of_inverse_matrix_cpp",
		PACKAGE = "EDI"), error = function(e) e), "error"), "native diagonal-inverse-entry symbol not in EDI.so")
}
diag_inv <- function(M, j) get("eigen_compute_single_entry_on_diagonal_of_inverse_matrix_cpp", envir = ns)(M, as.integer(j))

test_that("positive definite matrices: every diagonal entry matches solve()", {
	skip_unless_native_diagonal_inverse_entry()
	set.seed(11)
	for (p in c(1L, 2L, 4L, 7L)) {
		M <- crossprod(matrix(rnorm(3 * p * p), 3 * p, p)) + diag(p)
		for (j in seq_len(p)) expect_equal(diag_inv(M, j), solve(M)[j, j], tolerance = 1e-11)
	}
})

test_that("positive definite input is symmetric bit for bit, so symmetrizing does not move it", {
	skip_unless_native_diagonal_inverse_entry()
	set.seed(12)
	M <- crossprod(matrix(rnorm(50), 10, 5))
	expect_identical((M + t(M)) / 2, M)
	for (j in 1:5) expect_identical(diag_inv(M, j), diag_inv((M + t(M)) / 2, j))
})

test_that("indefinite matrices give solve()'s inverse entry, not a pseudo-inverse", {
	skip_unless_native_diagonal_inverse_entry()
	tiny_pivot <- matrix(c(1e-12, 1, 1, 1e-12), 2)
	for (j in 1:2) expect_equal(diag_inv(tiny_pivot, j), solve(tiny_pivot)[j, j], tolerance = 1e-10)
	expect_lt(diag_inv(tiny_pivot, 1L), 0)
	zero_diag <- matrix(c(0, 2, 1, 2, 0, 3, 1, 3, 0), 3)
	for (j in 1:3) expect_equal(diag_inv(zero_diag, j), solve(zero_diag)[j, j], tolerance = 1e-12)
	neg <- matrix(c(1, 2, 2, 1), 2)                            # negative variance is returned as is
	expect_equal(diag_inv(neg, 1L), solve(neg)[1, 1], tolerance = 1e-14)
	expect_equal(diag_inv(-diag(3), 2L), -1)                    # negative definite
	set.seed(13)
	Q <- qr.Q(qr(matrix(rnorm(25), 5)))
	S <- Q %*% diag(c(3, 1, 0.5, -0.2, -2)) %*% t(Q); S <- (S + t(S)) / 2
	for (j in 1:5) expect_equal(diag_inv(S, j), solve(S)[j, j], tolerance = 1e-10)
})

test_that("asymmetric input is symmetrized before both branches", {
	skip_unless_native_diagonal_inverse_entry()
	sym <- function(M) (M + t(M)) / 2
	M <- matrix(c(4, 1, 0.5, 2, 3, 0.2, 0.1, 0.7, 5), 3)       # symmetric part PD: LDLT branch
	N <- matrix(c(1, 3, 0.5, 2, 1, 0.2, 0.1, 0.7, 2), 3)       # symmetric part indefinite: LU branch
	expect_true(any(eigen(sym(N), symmetric = TRUE)$values < 0))
	for (j in 1:3) {
		expect_equal(diag_inv(M, j), solve(sym(M))[j, j], tolerance = 1e-12)
		expect_equal(diag_inv(N, j), solve(sym(N))[j, j], tolerance = 1e-12)
		expect_identical(diag_inv(N, j), diag_inv(t(N), j))
	}
})

test_that("indefinite singular and non-finite matrices give the failure signal (NaN)", {
	skip_unless_native_diagonal_inverse_entry()
	swap_plus_zero <- matrix(c(0, 1, 0, 1, 0, 0, 0, 0, 0), 3)   # indefinite and singular: no inverse
	expect_true(is.nan(diag_inv(swap_plus_zero, 3L)))
	expect_true(is.nan(diag_inv(matrix(c(1, NaN, NaN, 1), 2), 1L)))
	expect_true(is.nan(diag_inv(matrix(c(1, Inf, Inf, 1), 2), 2L)))
})

test_that("structurally singular positive semidefinite matrices keep the LDLT generalized inverse (unchanged)", {
	# DECISION-v1.1.0-TODO-321o (pending owner confirmation): an exactly duplicated or all-zero column leaves an
	# exact zero LDLT pivot; the LDLT solve zeroes that component, which gives the true variance of every coefficient
	# that is still estimable. KK21 stepwise weights rely on it (a constant assignment column duplicates the intercept).
	skip_unless_native_diagonal_inverse_entry()
	set.seed(14)
	X <- cbind(1, rnorm(30), rnorm(30))
	M <- crossprod(cbind(X, X[, 1]))                           # intercept duplicated
	for (j in 2:3) expect_equal(diag_inv(M, j), solve(crossprod(X))[j, j], tolerance = 1e-10)
	Z <- matrix(c(0, 0, 0, 0, 1, 2, 0, 2, 5), 3)                # all-zero first row and column
	expect_equal(diag_inv(Z, 2L), solve(Z[2:3, 2:3])[1, 1], tolerance = 1e-14)
})
