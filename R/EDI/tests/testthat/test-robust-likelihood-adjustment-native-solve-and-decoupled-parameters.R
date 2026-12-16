# DECISION-v1.1.0-TODO-325f: edi_robust_likelihood_adjustment() runs in C++
# (edi_robust_likelihood_adjustment_cpp, src/robust_likelihood_adjustment.cpp). Checks:
#   * a nonsingular information matches the closed form a = row j of A^{-1}, V = meat_scale * a' S' S a;
#   * a parameter with nil information and nil score contributions (DECISION-v1.1.0-TODO-325, a
#     nuisance coefficient run off to +-Inf) is dropped and the answer is the reduced computation;
#   * a truly singular information returns NULL, and the C++ solve accepts and refuses exactly where
#     base solve() does (reciprocal condition number against .Machine$double.eps).

rla_reference = function(U, A, S, j, meat_scale) {
	A_inv = solve((A + t(A)) / 2)
	a = A_inv[j, ]
	V = meat_scale * sum(as.numeric(S %*% a)^2)
	list(score_statistic = sum(a * U)^2 / V, variance_ratio = A_inv[j, j] / V, signed_score = sum(a * U) / sqrt(V))
}

rla_inputs = function(n, k, seed) {
	set.seed(seed)
	S = matrix(stats::rnorm(n * k), n, k) %*% matrix(stats::runif(k * k, -0.5, 0.5) + diag(k), k, k)
	list(U = stats::rnorm(k), A = crossprod(S) * 1.3 + diag(0.1, k), S = S)
}

test_that("a nonsingular information matches the closed-form sandwich", {
	for (seed in 1:5) {
		x = rla_inputs(n = 40L, k = 4L, seed = seed)
		for (j in 1:4) {
			got = EDI:::edi_robust_likelihood_adjustment(x$U, x$A, x$S, j, meat_scale = 40 / 36)
			expect_named(got, c("score_statistic", "variance_ratio", "signed_score"))
			expect_equal(got, rla_reference(x$U, x$A, x$S, j, 40 / 36), tolerance = 1e-12, info = paste(seed, j))
		}
	}
	# a slightly asymmetric information is symmetrized first, as before
	x = rla_inputs(n = 30L, k = 3L, seed = 9L)
	A = x$A + matrix(c(0, 1e-6, 0, 0, 0, 2e-6, 0, 0, 0), 3, 3)
	expect_equal(EDI:::edi_robust_likelihood_adjustment(x$U, A, x$S, 2L), rla_reference(x$U, A, x$S, 2L, 1), tolerance = 1e-12)
})

test_that("a decoupled parameter (nil information and nil score contributions) is dropped", {
	x = rla_inputs(n = 50L, k = 4L, seed = 11L)
	S = x$S
	S[, 3] = S[, 3] * 1e-30 # a coefficient that has run off: no information, no score contributions
	A = crossprod(S)
	expect_error(solve(A)) # the singular case the fallback exists for
	keep = c(1L, 2L, 4L)
	for (j in keep) {
		got = EDI:::edi_robust_likelihood_adjustment(x$U, A, S, j, meat_scale = 1.1)
		ref = rla_reference(x$U[keep], A[keep, keep], S[, keep], match(j, keep), 1.1)
		expect_equal(got, ref, tolerance = 1e-12, info = j)
	}
	# the decoupled parameter ahead of the tested one shifts its index in the reduced problem
	S1 = x$S
	S1[, 1] = 0
	A1 = crossprod(S1)
	expect_equal(EDI:::edi_robust_likelihood_adjustment(x$U, A1, S1, 4L),
		rla_reference(x$U[-1], A1[-1, -1], S1[, -1], 3L, 1), tolerance = 1e-12)
	# the tested parameter itself is never dropped: nil information there leaves A singular
	expect_null(EDI:::edi_robust_likelihood_adjustment(x$U, A, S, 3L))
})

test_that("a truly singular information returns NULL, and the solve refuses exactly where base solve() does", {
	x = rla_inputs(n = 40L, k = 3L, seed = 21L)
	S = x$S
	S[, 3] = 2 * S[, 1] - S[, 2] # collinear, but no parameter has nil information
	A = crossprod(S)
	for (j in 1:3) expect_null(EDI:::edi_robust_likelihood_adjustment(x$U, A, S, j))
	expect_null(EDI:::edi_robust_likelihood_adjustment(x$U, matrix(0, 3, 3), matrix(0, 40, 3), 1L))
	expect_null(EDI:::edi_robust_likelihood_adjustment(1, matrix(0, 1, 1), matrix(0, 5, 1), 1L))
	# reciprocal condition numbers just above and just below .Machine$double.eps (the second
	# parameter's score contributions are not nil, so the fallback does not apply)
	Sd = cbind(stats::rnorm(40), stats::rnorm(40))
	for (tiny in c(1e-15, 1e-17)) {
		Ad = diag(c(1, tiny))
		base_ok = !inherits(try(solve(Ad), silent = TRUE), "try-error")
		got = EDI:::edi_robust_likelihood_adjustment(c(0.3, -0.2), Ad, Sd, 1L)
		expect_identical(!is.null(got), base_ok, info = tiny)
		if (base_ok) expect_equal(got, rla_reference(c(0.3, -0.2), Ad, Sd, 1L, 1), tolerance = 1e-12)
	}
	# invalid inputs are refused by the R wrapper
	expect_null(EDI:::edi_robust_likelihood_adjustment(x$U, x$A, x$S[, 1:2], 1L))
	expect_null(EDI:::edi_robust_likelihood_adjustment(x$U, x$A, x$S, 4L))
	expect_null(EDI:::edi_robust_likelihood_adjustment(x$U, x$A, x$S, 1L, meat_scale = 0))
	A_na = x$A
	A_na[1, 2] = NA
	expect_null(EDI:::edi_robust_likelihood_adjustment(x$U, A_na, x$S, 1L))
})
