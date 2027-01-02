# Numerical-robustness review audit, 2027-01-02: For n >= 1234, the two-sided minlike p-value uses a
# bisection search. It adds the probability of the far endpoint (P(X = n) or P(X = 0)) even when that
# endpoint is more likely than the observed x, because the search cannot return 'no qualifying
# index'. For x = 1990, n = 2000, p = 0.999 it returns about 0.135, but the minlike definition
# sum(dbinom(i)[dbinom(i) <= dbinom(x) * (1 + 1e-7)]) is about 4.6e-5. The mirror case is x = 10, n =
# 2000, p = 0.001.
# Where: R/EDI/src/edi_stats_routines.h:581 (kind: other_numerical).
# On commit 43174cd4c1e2 this test failed with: Expected `r1$p.value` to equal `minlike_ref(1990,
# 2000, 0.999)`. Differences: 1/1 mismatches [1] 0.135 - 4.58e-05 == 0.135
# Remove the skip() once a release TODO covers this finding, and cite that TODO here
# (v<version>-TODO-<n>).

test_that("binom test minlike two-sided p-value excludes an endpoint more likely than x for large n", {
	skip("open a release TODO for this")
		minlike_ref = function(x, n, p) {
			d = stats::dbinom(0:n, n, p)
			min(1, sum(d[d <= stats::dbinom(x, n, p) * (1 + 1e-7)]))
		}
		r1 = EDI:::edi_binom_test(1990, 2000, 0.999)
		expect_equal(r1$p.value, minlike_ref(1990, 2000, 0.999), tolerance = 1e-6)
		r2 = EDI:::edi_binom_test(10, 2000, 0.001)
		expect_equal(r2$p.value, minlike_ref(10, 2000, 0.001), tolerance = 1e-6)
})
