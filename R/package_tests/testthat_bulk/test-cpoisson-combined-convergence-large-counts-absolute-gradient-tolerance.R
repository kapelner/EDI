# Numerical-robustness review audit, 2026-12-05: The Newton loop declares convergence only when the
# absolute score norm is below tol = 1e-8. With large reservoir counts (about 1e8), the score sum(y -
# exp(eta)) cannot get that small in double precision: one ulp of beta_0 moves the sum by about 1e-6.
# The fit reaches the exact MLE, stops on the step-size exit at line 362, and returns converged =
# FALSE.
# Where: R/EDI/src/fast_cpoisson_combined.cpp:341 (kind: other_numerical).
# On commit 50b927ec8608 this test failed with: Expected `fit$converged` to be TRUE. Differences:
# `actual`: FALSE `expected`: TRUE

test_that("combined conditional-Poisson fit reports convergence at the exact MLE with large reservoir counts", {
	skip("v1.0.7-TODO-277: false nonconvergence with large reservoir counts")
		set.seed(7)
		nd = 15
		n_k = rpois(nd, 20) + 1
		yT = rbinom(nd, n_k, 0.6)
		nR = 40
		w_r = rep(c(0, 1), each = nR / 2)
		y_r = as.numeric(rpois(nR, 1e8 * exp(0.05 * w_r)))
		fit = EDI:::fast_cpoisson_combined_with_var_cpp(as.numeric(yT), as.numeric(n_k), matrix(0, nd, 0), y_r, as.numeric(w_r), matrix(0, nR, 0))
		mu0 = mean(y_r[w_r == 0])
		S1 = sum(y_r[w_r == 1])
		n1 = sum(w_r == 1)
		f = function(bT) sum(yT - n_k * stats::plogis(bT)) + S1 - n1 * mu0 * exp(bT)
		bT_ref = stats::uniroot(f, c(-1, 1), tol = 1e-14)$root
		expect_equal(as.numeric(fit$params), c(log(mu0), bT_ref), tolerance = 1e-8)
		expect_true(fit$converged)
})

test_that("a small Newton step away from the maximum is still reported as not converged", {
		set.seed(7)
		nd = 15
		n_k = rpois(nd, 20) + 1
		yT = rbinom(nd, n_k, 0.6)
		nR = 40
		w_r = rep(c(0, 1), each = nR / 2)
		y_r = as.numeric(rpois(nR, 1e8 * exp(0.05 * w_r)))
		fit_from = function(...) EDI:::fast_cpoisson_combined_with_var_cpp(
			as.numeric(yT), as.numeric(n_k), matrix(0, nd, 0), y_r, as.numeric(w_r), matrix(0, nR, 0), ...)
		mle = fit_from()
		se_0 = sqrt(solve(mle$information)[1, 1])
		# An oversized starting information makes the first step tiny wherever the start is, so the fit stops on
		# the step-size exit without having moved. 0.001 standard errors off the maximum is already too far.
		for (offset_in_se in c(0.001, 0.1, 100)) {
			fit = fit_from(warm_start_params = as.numeric(mle$params) + c(offset_in_se * se_0, 0),
				warm_start_fisher_info = diag(1e25, 2))
			expect_false(fit$converged)
		}
})
