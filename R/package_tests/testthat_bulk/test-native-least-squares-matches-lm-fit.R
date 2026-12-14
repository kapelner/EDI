library(testthat)
library(EDI)

# Native least squares (edi_lm_fit() -> edi_lm_fit_cpp(), src/fast_ols.cpp) against stats::lm.fit() / lm.wfit().
# Owner decision 2026-12-14: package code uses this instead of lm.fit / lm.wfit and accepts differences of about
# kappa(X)^2 * 1e-16 on ill-conditioned full-rank designs (normal equations by Cholesky). The rank rule must give
# exactly lm.fit's aliased columns (LINPACK dqrdc2, tol 1e-7: left to right, later columns of a collinear set
# dropped); near-collinear designs go through an exact dqrdc2 port, so they agree with lm.fit to rounding.

E = asNamespace("EDI")
skip_if_not(exists("edi_lm_fit_cpp", envir = E), "this EDI build lacks the native least-squares kernel (rebuild needed)")
LMF = get("edi_lm_fit", envir = E)

rel_err = function(a, b) max(abs(a - b) / pmax(abs(b), 1e-300 + max(abs(b))))

check_against = function(X, y, w = NULL, tol, info) {
	ref = if (is.null(w)) stats::lm.fit(X, y) else stats::lm.wfit(X, y, w)
	got = LMF(X, y, w)
	expect_identical(which(is.na(got$coefficients)), which(is.na(ref$coefficients)), info = info)
	expect_identical(names(got$coefficients), names(ref$coefficients), info = info)
	expect_identical(got$rank, ref$rank, info = info)
	expect_identical(got$df.residual, ref$df.residual, info = info)
	kept = !is.na(ref$coefficients)
	if (any(kept)) expect_lte(rel_err(got$coefficients[kept], ref$coefficients[kept]), tol)
	scale_y = max(1, abs(y))
	expect_lte(max(abs(got$fitted.values - as.numeric(ref$fitted.values))) / scale_y, max(tol, 1e-10))
	expect_lte(max(abs(got$residuals - as.numeric(ref$residuals))) / scale_y, max(tol, 1e-10))
	invisible(got)
}

test_that("well-conditioned designs match lm.fit and lm.wfit to 1e-12", {
	set.seed(20261214)
	for (n in c(20L, 200L)) for (p in c(1L, 3L, 10L)) {
		X = cbind(1, matrix(rnorm(n * (p - 1L)), n, p - 1L))
		colnames(X) = paste0("c", seq_len(p))
		y = drop(X %*% rnorm(p)) + rnorm(n)
		check_against(X, y, tol = 1e-12, info = sprintf("unweighted n=%d p=%d", n, p))
		w = rexp(n)
		check_against(X, y, w, tol = 1e-12, info = sprintf("weighted n=%d p=%d", n, p))
	}
})

test_that("intercept-only, single column and unnamed columns follow lm.fit", {
	set.seed(1)
	y = rnorm(15)
	check_against(matrix(1, 15, 1), y, tol = 1e-13, info = "intercept only")
	check_against(matrix(rnorm(15), 15, 1), y, tol = 1e-13, info = "single column")
	got = LMF(cbind(1, rnorm(15)), y)
	expect_identical(names(got$coefficients), c("x1", "x2"))
})

test_that("ill-conditioned full-rank designs stay within kappa^2 * 1e-15", {
	set.seed(7)
	n = 100L
	for (target_kappa in 10^(4:8)) {
		# near-collinear column pair: kappa grows as the perturbation shrinks
		z = rnorm(n)
		X = cbind(1, z, z + rnorm(n) / target_kappa, rnorm(n))
		y = drop(X %*% c(1, 2, -1, 0.5)) + rnorm(n)
		kap = kappa(X, exact = TRUE)
		ref = stats::lm.fit(X, y)
		if (anyNA(ref$coefficients)) {
			check_against(X, y, tol = 1e-6, info = sprintf("aliased at kappa %.1e", kap))
		} else {
			check_against(X, y, tol = max(1e-12, kap^2 * 1e-15), info = sprintf("collinear kappa %.1e", kap))
		}
		# badly scaled columns (conditioning by scale only)
		Xs = cbind(1, rnorm(n) * target_kappa, rnorm(n) / sqrt(target_kappa))
		ys = drop(Xs %*% c(1, 1 / target_kappa, sqrt(target_kappa))) + rnorm(n)
		kap_s = kappa(Xs, exact = TRUE)
		check_against(Xs, ys, tol = max(1e-12, kap_s^2 * 1e-15), info = sprintf("scaled kappa %.1e", kap_s))
	}
})

test_that("exact and near-exact collinearity give lm.fit's aliased set", {
	set.seed(11)
	n = 40L
	a = rnorm(n); b = rnorm(n)
	designs = list(
		duplicate = cbind(1, a, b, a),
		combination = cbind(1, a, b, 2 * a - 3 * b),
		zero_column = cbind(1, a, 0, b),
		constant_twice = cbind(1, a, 1, b),
		first_of_set_kept = cbind(a + b, a, b, 1),
		near_below_tol = cbind(1, a, b, a + 1e-9 * rnorm(n)),
		near_above_tol = cbind(1, a, b, a + 1e-6 * rnorm(n)),
		treatment_dummies = cbind(1, rep(0:1, n / 2), rep(1:0, n / 2), a)
	)
	for (nm in names(designs)) {
		X = designs[[nm]]
		colnames(X) = paste0("v", seq_len(ncol(X)))
		y = rnorm(n)
		got = check_against(X, y, tol = 1e-8, info = nm)
		check_against(X, y, rexp(n), tol = 1e-8, info = paste(nm, "weighted"))
		expect_true(got$used_qr || !anyNA(got$coefficients), info = nm)
	}
})

test_that("random rank-deficient designs agree with lm.fit on every aliased column", {
	set.seed(99)
	for (rep in 1:200) {
		n = sample(8:60, 1); p = sample(2:12, 1); r = sample(1:p, 1)
		X = matrix(rnorm(n * r), n, r) %*% matrix(rnorm(r * p), r, p)
		if (rep %% 3 == 0) X[, 1] = 1
		y = rnorm(n)
		check_against(X, y, tol = 1e-6, info = sprintf("rep %d n=%d p=%d r=%d", rep, n, p, r))
	}
})

test_that("n < p follows lm.fit", {
	set.seed(3)
	X = matrix(rnorm(5 * 8), 5, 8)
	y = rnorm(5)
	check_against(X, y, tol = 1e-8, info = "n<p")
})

test_that("zero and non-integer weights follow lm.wfit", {
	set.seed(5)
	n = 30L
	X = cbind(1, rnorm(n), rnorm(n))
	y = rnorm(n)
	w = runif(n, 0.1, 3.7)
	w[c(2, 9, 17)] = 0
	got = check_against(X, y, w, tol = 1e-12, info = "zero weights")
	expect_identical(got$df.residual, n - 3L - 3L)
	# zero weights that make the positive-weight design rank deficient
	X2 = cbind(1, c(rep(0, 5), rnorm(n - 5)), c(rnorm(5), rep(0, n - 5)))
	w2 = c(rep(0, 5), rep(1.5, n - 5))
	check_against(X2, y, w2, tol = 1e-10, info = "zero weights alias a column")
	expect_error(LMF(X, y, -w), "negative")
	expect_error(LMF(X, replace(y, 3, NA)), "NA/NaN/Inf")
})

test_that("matrix responses match qr.coef column by column", {
	set.seed(8)
	X = cbind(1, rnorm(25), rnorm(25))
	Y = cbind(rnorm(25), rnorm(25))
	got = LMF(X, Y)
	expect_equal(unname(got$coefficients), unname(qr.coef(qr(X), Y)), tolerance = 1e-12)
	X[, 3] = X[, 2]
	got = LMF(X, Y)
	expect_identical(is.na(unname(got$coefficients)), is.na(unname(qr.coef(qr(X), Y))))
})
