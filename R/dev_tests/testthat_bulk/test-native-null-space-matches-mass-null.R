library(testthat)
library(EDI)

# v1.2.0 work (no MASS::Null in package code): edi_null_space() / edi_null_space_cpp() (src/fast_ols.cpp)
# replaces MASS::Null(t(SA)) in edi_binomial_bound_kkt_core(), the binding-face basis of the constrained
# log-binomial / identity-binomial Kuhn-Tucker score. The native code runs the same LINPACK dqrdc2 QR (tol 1e-7,
# the port shared with edi_lm_fit_cpp) and the same dqrqy step as qr.Q(complete = TRUE), so it is checked here
# against MASS::Null (golden reference only) column by column, signs included, and as a subspace (projection
# matrices), on random, rank-deficient, tall, wide, rank-0 and near-tolerance matrices.
# Deliberate difference: for a rank-0 M (all zero) MASS::Null returns only the first ncol(M) columns of the
# identity (and errors when ncol(M) > nrow(M)); the complement of a zero column space is all of R^n, so the native
# code returns the n x n identity.

skip_if_not_installed("MASS")
ns <- asNamespace("EDI")
native_null_space_available <- function() {
	!inherits(tryCatch(getNativeSymbolInfo("_EDI_edi_null_space_cpp", PACKAGE = "EDI"), error = function(e) e), "error")
}
skip_unless_native_null_space <- function() {
	skip_if_not(native_null_space_available(), "EDI.so predates the native null-space kernel (rebuild EDI)")
}
edi_null_space <- function(M) get("edi_null_space", envir = ns)(M)

expect_matches_mass_null <- function(M, label, tol = 1e-12) {
	B <- edi_null_space(M)
	Bm <- MASS::Null(M)
	n <- nrow(M)
	expect_identical(dim(B), dim(Bm), label = paste(label, "dim"))
	if (ncol(B) > 0L) {
		expect_lt(max(abs(B - Bm)), tol, label = paste(label, "columns"))
		expect_lt(max(abs(tcrossprod(B) - tcrossprod(Bm))), tol, label = paste(label, "projection"))
		expect_lt(max(abs(crossprod(B) - diag(ncol(B)))), tol, label = paste(label, "orthonormal"))
		# orthogonal to the columns dqrdc2 keeps (an aliased column is in their span only to within tol)
		q <- qr(M)
		Mk <- M[, q$pivot[seq_len(q$rank)], drop = FALSE]
		expect_lt(max(abs(crossprod(Mk, B))) / max(1, max(abs(Mk))), 1e-10, label = paste(label, "orthogonal to kept columns"))
	}
	invisible(B)
}

test_that("random full-rank tall matrices: columns and projection match MASS::Null", {
	skip_unless_native_null_space()
	set.seed(20261215)
	for (rep in 1:200) {
		n <- sample(2:30, 1)
		p <- sample(1:(n - 1), 1)
		M <- matrix(rnorm(n * p), n) %*% diag(10^runif(p, -3, 3), p)
		B <- expect_matches_mass_null(M, paste("tall rep", rep))
		expect_equal(ncol(B), n - p)
	}
})

test_that("call-site shapes: t(S_A) for a few binding rows of a binomial design", {
	skip_unless_native_null_space()
	set.seed(1)
	for (rep in 1:200) {
		n <- 40
		p <- sample(2:8, 1)
		X <- cbind(1, rbinom(n, 1, 0.5), matrix(rbinom(n * (p - 2), 1, 0.4), n))
		A <- sample(n, sample(1:min(5, p), 1))
		SA <- X[A, , drop = FALSE] * sample(c(-1, 1), length(A), replace = TRUE)
		expect_matches_mass_null(t(SA), paste("call-site rep", rep))
	}
})

test_that("rank-deficient tall and wide matrices: same rank decision and columns as MASS::Null", {
	skip_unless_native_null_space()
	set.seed(2)
	for (rep in 1:200) {
		n <- sample(3:25, 1)
		p <- sample(2:30, 1)
		r <- sample(1:min(n - 1, p), 1)
		M <- matrix(rnorm(n * r), n) %*% matrix(rnorm(r * p), r)
		if (p > 2 && rep %% 3 == 0) M[, 2] <- 0
		if (p > 3 && rep %% 4 == 0) M[, 3] <- M[, 1]
		B <- expect_matches_mass_null(M, paste("deficient rep", rep))
		expect_equal(ncol(B), n - qr(M)$rank)
	}
})

test_that("full row rank (square or wide) gives an n x 0 basis, as MASS::Null", {
	skip_unless_native_null_space()
	set.seed(3)
	for (dims in list(c(4, 4), c(3, 7), c(1, 1), c(1, 5))) {
		M <- matrix(rnorm(prod(dims)), dims[1])
		B <- expect_matches_mass_null(M, paste(dims, collapse = "x"))
		expect_equal(dim(B), c(dims[1], 0))
	}
})

test_that("near the dqrdc2 tolerance (remaining norm 1e-7 x original): the rank matches qr()", {
	skip_unless_native_null_space()
	set.seed(4)
	for (rel in c(5e-7, 2e-7, 1.2e-7, 8e-8, 5e-8, 1e-9, 1e-14)) {
		for (rep in 1:20) {
			n <- 8
			a <- rnorm(n)
			e <- rnorm(n)
			e <- e - a * sum(a * e) / sum(a * a)
			e <- e / sqrt(sum(e^2))
			M <- cbind(a, a + rel * sqrt(sum(a^2)) * e, rnorm(n))
			# Kept (rel > 1e-7): the complement of a nearly dependent column set is ill-conditioned (rounding in
			# M or in the dot products moves it by ~ eps / rel), so the two codes agree to that order only.
			tol <- if (rel > 1e-7) 1e-13 / rel else 1e-12
			B <- expect_matches_mass_null(M, paste("rel", rel, "rep", rep), tol = tol)
			expect_equal(ncol(B), n - qr(M)$rank)
		}
	}
})

test_that("rank 0: the full identity (MASS::Null returns only its first ncol(M) columns)", {
	skip_unless_native_null_space()
	for (dims in list(c(4, 2), c(3, 1), c(2, 5), c(5, 0))) {
		M <- matrix(0, dims[1], dims[2])
		B <- edi_null_space(M)
		expect_identical(B, diag(dims[1]))
		if (dims[2] >= 1 && dims[2] <= dims[1]) {
			Bm <- MASS::Null(M)
			expect_identical(B[, seq_len(ncol(Bm)), drop = FALSE], Bm)
		}
	}
})

test_that("non-finite input is an error (the call site's tryCatch then reports the face as undefined)", {
	skip_unless_native_null_space()
	for (bad in c(NA, NaN, Inf, -Inf)) {
		M <- matrix(rnorm(6), 3)
		M[2, 1] <- bad
		expect_error(edi_null_space(M), "NA/NaN/Inf")
	}
	M <- matrix(c(1L, 0L, 2L, 0L, 1L, 3L), 3)
	expect_equal(edi_null_space(M), MASS::Null(M), tolerance = 1e-12)
})
