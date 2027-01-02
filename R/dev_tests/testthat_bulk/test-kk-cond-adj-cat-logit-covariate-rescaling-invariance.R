# Numerical-robustness review audit, 2027-01-02: The acceptance classifier for the conditional
# adjacent-category fit uses the default "raw" conditioning. It rejects any fit whose unscaled
# information has rcond <= sqrt(eps). That test depends on the covariates' units: rescaling one
# covariate by 1e6 (a reparametrization that must leave beta_T unchanged) gives rcond ~1e-12. The
# well-identified full fit is then rejected, and the hardened walk silently drops that covariate.
# compute_estimate() returns a different (less-adjusted) beta_T than the unit-scale model does.
# Where: R/EDI/R/inference_ordinal_KK_cond_logit_abstract.R:72 (kind: other_numerical).
# On commit 43174cd4c1e2 this test failed with: Expected `est_big` to equal `est_unit`. Differences:
# 1/1 mismatches [1] -0.189 - -0.372 == 0.184
# Remove the skip() once a release TODO covers this finding, and cite that TODO here
# (v<version>-TODO-<n>).

test_that("KK conditional adjacent-category estimate is invariant to rescaling a covariate", {
	skip("open a release TODO for this")
		set.seed(11)
		n = 120L
		X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
		des = DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
		for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		w = as.numeric(des$get_w())
		latent = 0.5 * w + 0.4 * X$x1 + 0.8 * X$x2 + rlogis(n)
		des$add_all_subject_responses(as.integer(cut(latent, c(-Inf, -0.8, 0.2, 1.2, Inf))))
		inf_unit = InferenceOrdinalKKCondAdjCatLogitRegr$new(des, verbose = FALSE, model_formula = ~ x1 + x2)
		est_unit = suppressWarnings(inf_unit$compute_estimate())
		inf_big = InferenceOrdinalKKCondAdjCatLogitRegr$new(des, verbose = FALSE, model_formula = ~ x1 + I(x2 * 1e6))
		est_big = suppressWarnings(inf_big$compute_estimate())
		expect_true(is.finite(est_unit))
		expect_true(is.finite(est_big))
		# Rescaling a covariate is a reparametrization: beta_T must not change.
		expect_equal(est_big, est_unit, tolerance = 1e-5)
})
