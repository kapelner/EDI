library(testthat)
library(EDI)

# The OLS additive-delta-shift cache (compute_additive_delta_shift_slopes() in inference_all_abstract_rand.R)
# residualizes every permutation column of w_mat and the observed w against Z = cbind(1, X) and needs only
# <resid(w_b), resid(w_obs)>, <resid(w_b), resid(w_b)>, n_t, ||w_b||^2, qr(Z)$rank and max |diag(qr(Z)$qr)[1:rank]|.
# edi_qr_resid_crossprods_cpp() (src/fast_ols.cpp) computes them natively from one factorization of Z by the shared
# LINPACK dqrdc2 port (tol 1e-7). Golden reference here: base R qr() / qr.resid(), as the R code did before.
# Covers p = 0 (Z is the intercept only), B = 1, rank-deficient Z (duplicated and collinear columns, a constant
# column), a near-tolerance column, n = rank and the end-to-end slopes against the previous R formula.

ns <- asNamespace("EDI")
native_qr_resid_crossprods_available <- function() {
	!inherits(tryCatch(getNativeSymbolInfo("_EDI_edi_qr_resid_crossprods_cpp", PACKAGE = "EDI"), error = function(e) e), "error")
}
skip_unless_native_qr_resid_crossprods <- function() {
	skip_if_not(native_qr_resid_crossprods_available(), "EDI.so predates the native qr-resid crossproducts kernel (rebuild EDI)")
}
qr_resid_crossprods <- function(Z, W, y) get("edi_qr_resid_crossprods_cpp", envir = ns)(Z, W, y)

reference_crossprods <- function(Z, W, y) {
	q <- qr(Z)
	R <- qr.resid(q, W)
	ry <- as.numeric(qr.resid(q, y))
	list(
		numer = colSums(R * ry),
		denom = colSums(R * R),
		n_treated = as.integer(colSums(W == 1)),
		col_sq_norm = colSums(W * W),
		rank = q$rank,
		largest_qr_diag = if (q$rank > 0L) max(abs(diag(q$qr)[seq_len(q$rank)])) else 0
	)
}

perm_matrix <- function(w, B) vapply(seq_len(B), function(b) sample(w), numeric(length(w)))

expect_matches_qr_resid <- function(Z, W, y, label, tol = 1e-12) {
	storage.mode(Z) <- "double"
	storage.mode(W) <- "double"
	y <- as.numeric(y)
	got <- qr_resid_crossprods(Z, W, y)
	ref <- reference_crossprods(Z, W, y)
	expect_identical(got$rank, ref$rank, label = paste(label, "rank"))
	expect_identical(as.integer(got$n_treated), ref$n_treated, label = paste(label, "n_treated"))
	expect_equal(got$col_sq_norm, ref$col_sq_norm, tolerance = 1e-14, label = paste(label, "col_sq_norm"))
	expect_equal(got$largest_qr_diag, ref$largest_qr_diag, tolerance = 1e-14, label = paste(label, "largest_qr_diag"))
	scale <- max(1, abs(ref$denom))
	expect_lt(max(abs(got$denom - ref$denom)) / scale, tol, label = paste(label, "denom"))
	expect_lt(max(abs(got$numer - ref$numer)) / scale, tol, label = paste(label, "numer"))
	invisible(got)
}

test_that("well-conditioned Z: numer, denom, n_t, rank and largest |diag(R)| match qr()/qr.resid()", {
	skip_unless_native_qr_resid_crossprods()
	set.seed(1)
	for (n in c(20L, 57L)) for (p in c(0L, 1L, 3L, 10L)) {
		X <- matrix(rnorm(n * p), n, p)
		Z <- cbind(1, X)
		w <- rep(c(1, 0), length.out = n)
		W <- perm_matrix(w, 40L)
		expect_matches_qr_resid(Z, W, w, sprintf("n=%d p=%d", n, p))
	}
})

test_that("p = 0 (intercept only) reduces to centered inner products", {
	skip_unless_native_qr_resid_crossprods()
	set.seed(2)
	n <- 30L
	w <- rbinom(n, 1, 0.5)
	W <- perm_matrix(w, 25L)
	got <- expect_matches_qr_resid(matrix(1, n, 1), W, w, "p=0")
	expect_equal(got$denom, colSums(sweep(W, 2, colMeans(W))^2), tolerance = 1e-12)
	expect_equal(got$numer, colSums(sweep(W, 2, colMeans(W)) * (w - mean(w))), tolerance = 1e-12)
	expect_equal(got$largest_qr_diag, sqrt(n), tolerance = 1e-14)
})

test_that("B = 1 returns length-one vectors", {
	skip_unless_native_qr_resid_crossprods()
	set.seed(3)
	n <- 24L
	Z <- cbind(1, matrix(rnorm(n * 2), n, 2))
	w <- rep(c(0, 1), n / 2)
	got <- expect_matches_qr_resid(Z, matrix(sample(w), n, 1), w, "B=1")
	expect_length(got$numer, 1L)
	expect_length(got$denom, 1L)
})

test_that("rank-deficient Z: dqrdc2's rank and aliased set reproduce qr.resid exactly", {
	skip_unless_native_qr_resid_crossprods()
	set.seed(4)
	n <- 40L
	x1 <- rnorm(n); x2 <- rnorm(n)
	w <- rep(c(1, 0), n / 2)
	W <- perm_matrix(w, 30L)
	cases <- list(
		duplicated = cbind(1, x1, x2, x1),
		collinear = cbind(1, x1, x2, 2 * x1 - 3 * x2),
		constant_column = cbind(1, x1, rep(5, n)),
		zero_column = cbind(1, x1, 0, x2),
		near_tolerance = cbind(1, x1, x2, x1 + 1e-9 * rnorm(n)),
		above_tolerance = cbind(1, x1, x2, x1 + 1e-5 * rnorm(n))
	)
	expected_rank <- c(duplicated = 3L, collinear = 3L, constant_column = 2L, zero_column = 3L,
		near_tolerance = 3L, above_tolerance = 4L)
	for (nm in names(cases)) {
		# the above-tolerance column is kept, so the residuals are ill-conditioned in that direction
		got <- expect_matches_qr_resid(cases[[nm]], W, w, nm, tol = if (nm == "above_tolerance") 1e-6 else 1e-12)
		expect_identical(got$rank, expected_rank[[nm]], label = paste(nm, "expected rank"))
	}
})

test_that("rank n (as many independent columns as rows) leaves zero residuals", {
	skip_unless_native_qr_resid_crossprods()
	set.seed(5)
	n <- 6L
	Z <- cbind(1, matrix(rnorm(n * (n - 1)), n, n - 1))
	w <- c(1, 0, 1, 0, 1, 0)
	got <- expect_matches_qr_resid(Z, perm_matrix(w, 5L), w, "rank n")
	expect_identical(got$rank, n)
	expect_equal(got$denom, rep(0, 5), tolerance = 1e-20)
	expect_equal(got$numer, rep(0, 5), tolerance = 1e-20)
})

test_that("non-finite Z is an error, as qr() errors", {
	skip_unless_native_qr_resid_crossprods()
	Z <- cbind(1, c(1, NA, 3, 4))
	expect_error(qr_resid_crossprods(Z, matrix(c(1, 0, 1, 0), 4, 1), c(1, 0, 1, 0)), "NA/NaN/Inf")
})

test_that("OLS additive-delta-shift slopes equal the previous qr()/qr.resid() formula end to end", {
	skip_unless_native_qr_resid_crossprods()
	set.seed(6)
	n <- 50L
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n), x3 = rnorm(n))
	des <- DesignFixediBCRD$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rnorm(n) + 0.5 * des$get_w())
	inf <- InferenceContinOLS$new(des, verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	w <- as.numeric(des$get_w())
	w_mat <- perm_matrix(w, 200L)
	slopes <- priv$compute_additive_delta_shift_slopes(list(w_mat = w_mat))

	X_full <- priv$create_design_matrix()
	Z <- cbind(1, as.matrix(X_full[, -(1:2), drop = FALSE]))
	q <- qr(Z)
	w_res <- qr.resid(q, w_mat)
	w_obs_res <- as.numeric(qr.resid(q, w))
	denom <- colSums(w_res * w_res)
	numer <- colSums(w_res * w_obs_res)
	n_t <- colSums(w_mat == 1)
	rank_scale <- pmax(max(abs(diag(q$qr)[seq_len(q$rank)])), sqrt(colSums(w_mat * w_mat)))
	valid <- n_t > 0L & n_t < n & is.finite(denom) & sqrt(pmax(0, denom)) > 1e-7 * rank_scale
	ref <- rep(NA_real_, ncol(w_mat))
	ref[valid] <- 1 - numer[valid] / denom[valid]
	expect_identical(is.na(slopes), is.na(ref))
	expect_equal(slopes, ref, tolerance = 1e-12)
})
