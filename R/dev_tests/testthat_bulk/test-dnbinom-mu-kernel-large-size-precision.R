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

test_that("fast_dnbinom_mu_vec_cpp matches dnbinom in the large-size (near-Poisson) limit", {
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

test_that("fast_dnbinom_mu_vec_cpp matches dnbinom from ordinary sizes to the Poisson limit", {
		x = as.numeric(c(0:12, 50, 400))
		# 1e4 is where the kernel changes formula; check both sides of it. mu stays moderate because for
		# x < 1e-10 * size dnbinom() itself drops a term of about mu^2 / (2 size).
		for (size in c(0.3, 2.5, 50, 1e3, 1e4, 1e4 * (1 + 1e-12), 1e5, 1e8, 1e12, 1e15, 1e100, Inf)) {
			for (mu in c(1e-3, 0.7, 3, 60)) {
				expect_equal(
					EDI:::fast_dnbinom_mu_vec_cpp(x, size = size, mu = mu, return_log = TRUE),
					stats::dnbinom(x, size = size, mu = mu, log = TRUE),
					tolerance = 1e-8, info = paste("size", size, "mu", mu)
				)
			}
		}
})
