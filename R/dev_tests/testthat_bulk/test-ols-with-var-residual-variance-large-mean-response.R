# Numerical-robustness review audit, 2027-01-02: fast_ols_with_var_cpp computes the residual sum of
# squares as yTy - beta'X'y. When y has a large mean relative to its spread (e.g. y = 1e8 + N(0,1)),
# both terms are about n*1e16 and the difference loses all precision. sigma2_hat, and with it ssq_b_j
# / ssq_b_2, come back as 0 or off by multiples of the ulp, instead of about 1.
# Where: R/EDI/src/fast_ols.cpp:424 (kind: other_numerical).
# On commit 43174cd4c1e2 this test failed with: Expected `res$sigma2_hat` to equal `sigma2_ref`.
# Differences: 1/1 mismatches [1] 0 - 0.615 == -0.615
# Remove the skip() once a release TODO covers this finding, and cite that TODO here
# (v<version>-TODO-<n>).

test_that("OLS with-variance kernel sigma2 is accurate for a response with a large mean", {
	skip("open a release TODO for this")
		set.seed(11)
		n = 40
		w = rep(0:1, each = 20)
		X = cbind(1, w)
		y = 1e8 + 0.5 * w + rnorm(n)
		res = EDI:::fast_ols_with_var_cpp(X, y, j = 2L)
		fit = stats::lm.fit(X, y)
		sigma2_ref = sum(fit$residuals^2) / (n - 2)
		ssq_ref = sigma2_ref * solve(crossprod(X))[2, 2]
		expect_equal(res$sigma2_hat, sigma2_ref, tolerance = 1e-6)
		expect_equal(res$ssq_b_2, ssq_ref, tolerance = 1e-6)
})
