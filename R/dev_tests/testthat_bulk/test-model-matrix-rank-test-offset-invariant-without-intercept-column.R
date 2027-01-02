# Numerical-robustness review audit, 2027-01-02: create_model_matrix_from_features() drops the
# intercept before drop_linearly_dependent_cols(), so edi_rank_test_scaled_copy() finds no constant
# column and does not centre the copy. The rank test then depends on covariate offsets. Two
# covariates with a large common offset, such as epoch-millisecond timestamps (about 1e13) spread
# over a minute, become nearly parallel unit vectors. One of them is silently dropped, although the
# model fitted later has its own intercept and the same columns without the offset are kept. The
# documentation says the test is offset-independent.
# Where: R/EDI/R/helper_model_matrix.R:259 (kind: other_numerical).
# On commit 43174cd4c1e2 this test failed with: Expected `ncol(X_offset)` to equal `ncol(X_plain)`.
# Differences: 1/1 mismatches [1] 1 - 2 == -1
# Remove the skip() once a release TODO covers this finding, and cite that TODO here
# (v<version>-TODO-<n>).

test_that("covariate model matrix rank reduction does not depend on a common covariate offset", {
	skip("open a release TODO for this")
		set.seed(1)
		n = 60
		a = stats::runif(n, 0, 6e4)
		b = stats::runif(n, 0, 6e4)
		X_plain = EDI:::create_model_matrix_from_features(~ x1 + x2, data.frame(x1 = a, x2 = b))
		X_offset = EDI:::create_model_matrix_from_features(~ x1 + x2, data.frame(x1 = 1e13 + a, x2 = 1e13 + b))
		expect_equal(ncol(X_plain), 2L)
		expect_equal(ncol(X_offset), ncol(X_plain))
})
