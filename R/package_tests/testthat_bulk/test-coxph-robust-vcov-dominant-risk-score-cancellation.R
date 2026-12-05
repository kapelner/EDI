# Numerical-robustness review audit, 2026-12-05: compute_robust_vcov builds the risk-set sums S0/S1
# by a forward running subtraction (r_exp = total; r_exp -= exp_eta[j]), the cancellation-prone
# scheme the comment at lines 112-119 says was removed from compute_cox_neg_ll_only. When one
# early-failing subject dominates exp(eta - max_eta) (an outlying covariate value), r_exp becomes
# exactly 0 once that subject leaves the risk set. safe_r is then clamped to 1e-100, so dk/R_k is
# about 1e100 and e_k is 0. The cluster-robust vcov comes out astronomically large or Inf instead of
# about 0.03.
# Where: R/EDI/src/fast_coxph_regression.cpp:582 (kind: other_numerical).
# On commit 50b927ec8608 this test failed with: Expected `v` to equal `ref`. Differences: 1/1
# mismatches [1] 5.23e+294 - 0.0959 == 5.23e+294
# Remove the skip() once a release TODO covers this finding, and cite that TODO here
# (v<version>-TODO-<n>).

test_that("cluster-robust Cox vcov stays accurate when one early event dominates the risk score", {
	skip("open a release TODO for this")
		set.seed(1)
		n0 = 30
		x0 = rnorm(n0)
		y0 = rexp(n0, rate = exp(x0))
		x = c(x0, 60)
		y = c(y0, min(y0) / 2)
		d = rep(1, length(y))
		N = length(y)
		X = matrix(x, ncol = 1)
		fit_robust = EDI:::fast_coxph_regression_cpp(X, y, d, cluster = seq_len(N))
		b = as.numeric(fit_robust$coefficients)[1]
		eta = x * b
		info = 0
		U = numeric(N)
		for (i in seq_len(N)) {
			u = 0
			for (k in seq_len(N)) {
				if (d[k] == 1 && y[k] <= y[i]) {
					risk = y >= y[k]
					wts = exp(eta[risk] - max(eta[risk]))
					xbar = sum(wts * x[risk]) / sum(wts)
					ratio = 1 / sum(exp(eta[risk] - eta[i]))
					u = u - ratio * (x[i] - xbar)
				}
			}
			risk_i = y >= y[i]
			wi = exp(eta[risk_i] - max(eta[risk_i]))
			xbar_i = sum(wi * x[risk_i]) / sum(wi)
			u = u + d[i] * (x[i] - xbar_i)
			U[i] = u
			if (d[i] == 1) info = info + (sum(wi * x[risk_i]^2) / sum(wi) - xbar_i^2)
		}
		ref = sum(U^2) / info^2
		v = as.numeric(fit_robust$vcov)[1]
		expect_true(is.finite(v))
		expect_equal(v, ref, tolerance = 1e-4)
})
