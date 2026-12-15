library(testthat)
library(EDI)

# compute_variance_from_information_matrix() (inference_ext_information_matrix.R) takes entry (j, j) of the inverse
# information from one native call, edi_inverse_information_diagonal_entry_cpp() (src/fast_ols.cpp): finiteness,
# R's qr()$rank precheck (shared dqrdc2 port, tol 1e-7), then LDLT when the matrix is positive definite and a
# partial-pivoting LU (R's solve() algorithm) otherwise. The former R fallbacks, solve() and then
# qr.solve(), are gone (owner policy: no silent fallback to another engine): a failure is NA with a reason.
# Golden references: base solve() / qr(). Covers PD, indefinite (including a zero diagonal, where Eigen's LDLT
# without 2x2 pivots breaks down), singular, near-singular-by-tolerance, non-symmetric (symmetrized first,
# DECISION-v1.1.0-TODO-321m), integer-storage, 1 x 1 and non-finite information matrices.

ns <- asNamespace("EDI")
native_inverse_information_entry_available <- function() {
	!inherits(tryCatch(getNativeSymbolInfo("_EDI_edi_inverse_information_diagonal_entry_cpp", PACKAGE = "EDI"),
		error = function(e) e), "error")
}
skip_unless_native_inverse_information_entry <- function() {
	skip_if_not(native_inverse_information_entry_available(), "EDI.so predates the native inverse-information kernel (rebuild EDI)")
}
inv_entry <- function(M, j) get("edi_inverse_information_diagonal_entry_cpp", envir = ns)(M, as.integer(j))

information_priv <- function(seed = 1L, n = 60L) {
	set.seed(seed)
	des <- DesignFixediBCRD$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(n, 1, 0.4))
	InferenceIncidLogRegr$new(des, verbose = FALSE)$.__enclos_env__$private
}

test_that("positive definite information: every diagonal entry matches solve()", {
	skip_unless_native_inverse_information_entry()
	set.seed(1)
	for (p in c(2L, 3L, 6L)) {
		A <- matrix(rnorm(p * p), p, p)
		M <- crossprod(A) + diag(p)
		for (j in seq_len(p)) {
			got <- inv_entry(M, j)
			expect_equal(got$value, solve(M)[j, j], tolerance = 1e-12)
			expect_identical(got$reason, "")
		}
	}
})

test_that("indefinite but invertible information matches solve(), including a zero diagonal", {
	skip_unless_native_inverse_information_entry()
	swap <- matrix(c(0, 1, 1, 0), 2)                          # inverse is itself: diagonal 0
	expect_equal(inv_entry(swap, 1L)$value, 0, tolerance = 1e-15)
	zero_diag <- matrix(c(0, 2, 1, 2, 0, 3, 1, 3, 0), 3)      # LDLT without 2x2 pivots breaks down here
	for (j in 1:3) expect_equal(inv_entry(zero_diag, j)$value, solve(zero_diag)[j, j], tolerance = 1e-12)
	tiny_pivot <- matrix(c(1e-12, 1, 1, 1e-12), 2)
	for (j in 1:2) expect_equal(inv_entry(tiny_pivot, j)$value, solve(tiny_pivot)[j, j], tolerance = 1e-10)
	neg <- matrix(c(1, 2, 2, 1), 2)                           # inverse diagonal is negative: returned as is
	expect_equal(inv_entry(neg, 1L)$value, solve(neg)[1, 1], tolerance = 1e-14)
	expect_lt(inv_entry(neg, 1L)$value, 0)
})

test_that("non-symmetric information is symmetrized, (M + t(M)) / 2, before both branches", {
	# DECISION-v1.1.0-TODO-321m (owner 2026-12-15): before, the PD branch read only the lower triangle and the LU
	# branch the whole matrix; now both see (M + t(M)) / 2.
	skip_unless_native_inverse_information_entry()
	sym <- function(M) (M + t(M)) / 2
	M <- matrix(c(4, 1, 0.5, 2, 3, 0.2, 0.1, 0.7, 5), 3)      # symmetric part positive definite: LDLT branch
	expect_true(all(eigen(sym(M), symmetric = TRUE)$values > 0))
	for (j in 1:3) expect_equal(inv_entry(M, j)$value, solve(sym(M))[j, j], tolerance = 1e-12)
	N <- matrix(c(1, 3, 0.5, 2, 1, 0.2, 0.1, 0.7, 2), 3)      # symmetric part indefinite: LU branch
	expect_true(any(eigen(sym(N), symmetric = TRUE)$values < 0))
	for (j in 1:3) expect_equal(inv_entry(N, j)$value, solve(sym(N))[j, j], tolerance = 1e-12)
	# M and t(M) give the same answer
	for (j in 1:3) expect_identical(inv_entry(N, j)$value, inv_entry(t(N), j)$value)
})

test_that("singular and rank-deficient-by-tolerance information is NA with a rank reason", {
	skip_unless_native_inverse_information_entry()
	singular <- list(matrix(1, 2, 2), matrix(c(1, 2, 2, 4), 2), cbind(c(1, 0, 1), c(0, 1, 1), c(1, 1, 2)),
		matrix(c(1, 1, 1, 1 + 1e-9), 2))   # last: dependent to within dqrdc2's tol 1e-7
	for (M in singular) {
		expect_identical(qr(M)$rank < nrow(M), TRUE)
		got <- inv_entry(M, 1L)
		expect_true(is.na(got$value))
		expect_match(got$reason, "rank-deficient")
	}
	# just above dqrdc2's tolerance: full rank, finite (large) value, as solve() gives
	M <- matrix(c(1, 1, 1, 1 + 1e-6), 2)
	expect_identical(qr(M)$rank, 2L)
	expect_equal(inv_entry(M, 2L)$value, solve(M)[2, 2], tolerance = 1e-8)
})

test_that("1 x 1, non-finite and out-of-range inputs", {
	skip_unless_native_inverse_information_entry()
	expect_equal(inv_entry(matrix(4), 1L)$value, 0.25)
	expect_true(is.na(inv_entry(matrix(-4), 1L)$value))
	expect_true(is.na(inv_entry(matrix(0), 1L)$value))
	got <- inv_entry(matrix(c(1, NaN, NaN, 1), 2), 1L)
	expect_true(is.na(got$value))
	expect_match(got$reason, "non-finite")
	expect_match(inv_entry(diag(2), 3L)$reason, "out of range")
	expect_match(inv_entry(diag(2), 0L)$reason, "out of range")
})

test_that("the R helper uses only the native result: no solve() or qr.solve() call, NA carries the reason", {
	skip_unless_native_inverse_information_entry()
	priv <- information_priv()
	solve_calls <- 0L
	local_mocked_bindings(solve = function(...) { solve_calls <<- solve_calls + 1L; stop("solve() must not be called") },
		qr.solve = function(...) { solve_calls <<- solve_calls + 1L; stop("qr.solve() must not be called") },
		.package = "base")
	info <- matrix(c(4, 1, 1, 3), 2)
	expect_equal(priv$compute_variance_from_information_matrix(info, 2L), 4 / 11, tolerance = 1e-14)
	zero_diag <- matrix(c(0, 2, 1, 2, 0, 3, 1, 3, 0), 3)
	expect_equal(priv$compute_variance_from_information_matrix(zero_diag, 2L), -1 / 12, tolerance = 1e-12)
	bad <- priv$compute_variance_from_information_matrix(matrix(1, 2, 2), 1L)
	expect_true(is.na(bad))
	expect_match(attr(bad, "reason"), "rank-deficient")
	# integer storage is accepted (it used to make the native call error and drop to solve())
	expect_equal(priv$compute_variance_from_information_matrix(matrix(c(4L, 1L, 1L, 3L), 2), 1L), 3 / 11, tolerance = 1e-14)
	expect_identical(solve_calls, 0L)
	# an indefinite information has no standard error (negative variance -> NA)
	expect_true(is.na(priv$compute_standard_error_from_information_matrix(
		spec = list(full_fit = list(fisher_information = matrix(c(1, 2, 2, 1), 2)), j = 1L))))
})
