# Numerical-robustness review audit, 2026-12-05: fast_dnbinom_mu computes size*(log(size) -
# log(size+mu)) and lgamma(x+size) - lgamma(size) by direct subtraction. When size is large (the
# near-Poisson limit, e.g. size = 1e15, mu = 3) both differences lose all their precision. The
# log-density at x = 0 comes back as 0 or about -7.1 instead of -3, and the x > 0 values are off by
# whole units. R's dnbinom_mu, which this kernel says it matches exactly, handles that limit
# accurately.
# Where: R/EDI/src/fast_gamma_functions.h:163 (kind: other_numerical).
# On commit 50b927ec8608 this test failed with: Expected `got` to equal `ref`. Differences: 5/5
# mismatches (average diff: 4.49) [1] -7.11 - -3.00 == -4.105 [2] -8.55 - -1.90 == -6.644 [3] -10.68
# - -1.50 == -9.183 [4] -1.22 - -1.50 == 0.278 [5] -4.04 - -1.78 == -2.261
# Remove the skip() once a release TODO covers this finding, and cite that TODO here
# (v<version>-TODO-<n>).

test_that("fast_dnbinom_mu_vec_cpp matches dnbinom in the large-size (near-Poisson) limit", {
	skip("open a release TODO for this")
		set.seed(1)
		size = 1e15
		mu = 3
		x = 0:4
		got = EDI:::fast_dnbinom_mu_vec_cpp(as.numeric(x), size = size, mu = mu, return_log = TRUE)
		ref = stats::dnbinom(x, size = size, mu = mu, log = TRUE)
		# In the size -> Inf limit the NB log-pmf equals the Poisson log-pmf.
		expect_equal(ref, stats::dpois(x, mu, log = TRUE), tolerance = 1e-8)
		expect_true(all(is.finite(got)))
		expect_equal(got, ref, tolerance = 1e-6)
})
