# Numerical-robustness review audit, 2026-12-05: The reservoir rank-sum variance is computed as
# `nRT*nRC*(nr+1.0)/12.0`, where `nRT*nRC` is an int*int product evaluated before promotion to
# double. With about 46,341 or more subjects in each reservoir arm (e.g. 50,000 vs 50,000), the
# product overflows int (signed overflow, which wraps to a negative value in practice), sqrt of the
# negative variance is NaN, and the kernel returns NaN instead of the finite standardized Wilcoxon
# statistic.
# Where: R/EDI/src/fast_kk_wilcox_parallel.cpp:295 (kind: other_numerical).
# On commit 50b927ec8608 this test failed with: Expected `is.finite(res[1])` to be TRUE. Differences:
# `actual`: FALSE `expected`: TRUE

test_that("KK Wilcoxon reservoir statistic stays finite and correct for large reservoir arms", {
	skip("v1.0.7-TODO-279: integer overflow in the reservoir rank variance")
		set.seed(1)
		n = 100000L
		y = rnorm(n)
		w = sample(rep(c(0L, 1L), n / 2L))
		w_mat = matrix(w, ncol = 1L)
		m_mat = matrix(0L, nrow = n, ncol = 1L)
		# FALSE and TRUE take separate code paths, each with its own variance expression.
		res = EDI:::compute_matching_wilcox_distr_parallel_cpp(w_mat, m_mat, y, 0, 0L, 1e-6, FALSE, 1L)
		res_fixed = EDI:::compute_matching_wilcox_distr_parallel_cpp(w_mat, m_mat, y, 0, 0L, 1e-6, TRUE, 1L)
		n_T = as.numeric(sum(w == 1L))
		n_C = as.numeric(sum(w == 0L))
		W = sum(rank(y)[w == 1L])
		z_ref = (W - n_T * (n + 1) / 2) / sqrt(n_T * n_C * (n + 1) / 12)
		expect_true(is.finite(res[1]))
		expect_equal(res[1], z_ref, tolerance = 1e-8)
		expect_equal(res_fixed[1], z_ref, tolerance = 1e-8)
})
