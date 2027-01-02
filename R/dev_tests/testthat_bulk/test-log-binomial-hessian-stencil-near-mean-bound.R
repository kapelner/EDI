# Numerical-robustness review audit, 2027-01-02: The log-link Hessian is a 4-point finite-difference
# stencil with h = 1e-4 over loglik_constrained_binomial, which returns -Inf as soon as any eta >=
# -1e-8. At an interior beta where a row's eta is within 2e-4*|x_i| of 0 (e.g. a y = 1 row at eta =
# -1.5e-4), the perturbed points leave the support and the returned Hessian contains -Inf/NaN,
# although the log-likelihood is smooth there and its Hessian is finite in closed form. The R
# caller's analytic fallback only triggers when some eta >= -1e-4, so at eta = -1.5e-4 the non-finite
# matrix is returned as the observed information.
# Where: R/EDI/src/fast_log_binomial_regression.cpp:1012 (kind: na_where_defined).
# On commit 43174cd4c1e2 this test failed with: Expected `all(is.finite(H))` to be TRUE. Differences:
# `actual`: FALSE `expected`: TRUE
# Remove the skip() once a release TODO covers this finding, and cite that TODO here
# (v<version>-TODO-<n>).

test_that("log-binomial Hessian is finite and analytic at an interior point within the stencil width of the bound", {
	skip("open a release TODO for this")
		X = cbind(1, c(0, 0, 1, 1, 1, 1, 2, 2, 2, 2))
		y = c(1, 1, 0, 1, 0, 1, 0, 0, 1, 0)
		b = c(-1.5e-4, -1)
		eta = as.numeric(X %*% b)
		expect_true(all(eta < -1e-4))
		mu = exp(eta)
		w = (1 - y) * mu / (1 - mu)^2
		info_ref = crossprod(X, X * w)
		H = EDI:::get_log_binomial_regression_hessian_cpp(X, y, b)
		expect_true(all(is.finite(H)))
		expect_equal(unname(-H), unname(info_ref), tolerance = 1e-4)
		info_r = EDI:::edi_log_binomial_lik_test_information(X, y, b, 2L)
		expect_true(all(is.finite(info_r)))
})
