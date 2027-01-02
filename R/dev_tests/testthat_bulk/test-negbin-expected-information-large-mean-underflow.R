# Numerical-robustness review audit, 2027-01-02: expected_trigamma_y_plus_theta seeds the NB
# probability recurrence with pk = exp(theta*log(theta/(theta+mu))), which underflows to exactly 0
# once theta*log(1+mu/theta) > ~745 (e.g. theta = 1000, mu = 1e4, still on the small-theta path).
# Every later pk stays 0, so E[trigamma(Y+theta)] comes back as 0 and the log-theta entry of the
# expected information is about 91 per observation instead of about 0.4.
# Where: R/EDI/src/fast_negbin_regression.cpp:354 (kind: exp_overflow).
# On commit 43174cd4c1e2 this test failed with: Expected `H[2, 2]` to equal `reference(mu, theta)`.
# Differences: 1/1 mismatches [1] 91.4 - 0.413 == 91
# Remove the skip() once a release TODO covers this finding, and cite that TODO here
# (v<version>-TODO-<n>).

test_that("negbin expected information dispersion entry is right when the NB(0) probability underflows", {
	skip("open a release TODO for this")
		mu = 1e4
		theta = 1000
		reference = function(mu, theta) {
			y = 0:ceiling(mu + 60 * sqrt(mu + mu^2 / theta) + 400 * (1 + mu / theta))
			drop_y = c(0, cumsum(1 / (theta + y[-length(y)])^2))
			theta^2 * sum(dnbinom(y, size = theta, mu = mu) * drop_y) - theta * mu / (theta + mu)
		}
		H = EDI:::get_negbin_regression_expected_hessian_cpp(matrix(1, 1, 1), 10000L, c(log(mu), log(theta)))
		expect_true(is.finite(H[2, 2]))
		expect_equal(H[2, 2], reference(mu, theta), tolerance = 1e-6)
})
