# v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-13: golden test pinning the outputs of
# the three single-type C++ sandwiches in src/robust_post_fit_speedups.cpp -- ols_hc2_post_fit_cpp (with
# ols_hc2_setup_cpp / ols_hc2_post_fit_precomputed_cpp, the path it runs through),
# glm_sandwich_post_fit_cpp and glm_cluster_sandwich_post_fit_cpp -- across their fold-in onto the shared
# engine edi_sandwich::compute_robust_sandwich (src/robust_sandwich_engine.cpp). Results must not change.
#
# fixtures/robust_post_fit_sandwich_golden.R (dput, hex doubles) holds, per case, the inputs and every returned element as
# produced by the pre-fold-in functions (installed EDI built from the 2026-12-06 sources). Cases: OLS with a
# high-leverage point; OLS with a dummy for unit 1 (h_11 = 1) at the exact LS fit and at a perturbed
# coefficient (r_1 = 0.3) -- ols_hc2_post_fit_cpp clamps 1 - h at machine eps there (finite, huge SE) where
# hc_meat_cpp returns NA ("leverage_one"), and the clamp is kept; logistic and Poisson GLM HC0 sandwiches;
# GLM cluster (CR0) sandwiches with unequal cluster sizes, a singleton cluster and unsorted, non-contiguous
# ids; every unit its own cluster.
#
# Every element is compared at 1e-12 relative, except in the perturbed leverage-one cases. There the meat
# carries a r_1^2 / eps ~ 4e14 term, and the variances of the coefficients other than the dummy come out of
# B M B by cancelling ~1e14-sized products: they are rounding noise at the 1e-16 * max|vcov| level, and the
# pre-fold-in source itself moves them by 2% when merely recompiled with -ffp-contract=off (checked
# 2026-12-06). So those cases are compared normwise (max |V - V0| <= 1e-12 * max |V0|), with the dummy's own
# variance, the coefficients, bread and hat still compared elementwise.

golden_env = new.env()
sys.source(test_path("fixtures", "robust_post_fit_sandwich_golden.R"), envir = golden_env)
golden = golden_env$robust_post_fit_sandwich_golden
edi_ns = asNamespace("EDI")
K = function(name) get(name, envir = edi_ns, inherits = FALSE)

run_case = function(cs) {
	a = cs$args
	switch(cs$fn,
		ols = do.call(K("ols_hc2_post_fit_cpp"), a),
		glm = do.call(K("glm_sandwich_post_fit_cpp"), a),
		glmc = do.call(K("glm_cluster_sandwich_post_fit_cpp"), a),
		pre = {
			s = K("ols_hc2_setup_cpp")(a$X_fit)
			list(setup = s, fit = K("ols_hc2_post_fit_precomputed_cpp")(a$X_fit, a$y, a$coef_hat, s$bread, s$hat, a$j_treat))
		})
}

expect_same_list = function(got, want, label) {
	expect_identical(sort(names(got)), sort(names(want)), label = paste(label, "names"))
	for (nm in names(want)) {
		if (is.list(want[[nm]])) {
			expect_same_list(got[[nm]], want[[nm]], paste0(label, "$", nm))
		} else {
			expect_identical(dim(got[[nm]]), dim(want[[nm]]), label = paste0(label, "$", nm, " dim"))
			expect_equal(got[[nm]], want[[nm]], tolerance = 1e-12, label = paste0(label, "$", nm))
		}
	}
}

# Perturbed leverage-one fits: normwise comparison of the covariance (see the header).
expect_same_fit_normwise = function(got, want, label, j_dummy) {
	expect_identical(sort(names(got)), sort(names(want)), label = paste(label, "names"))
	scale = max(abs(want$vcov))
	expect_true(all(is.finite(got$vcov)), label = paste(label, "finite vcov"))
	expect_identical(dim(got$vcov), dim(want$vcov))
	expect_lte(max(abs(got$vcov - want$vcov)), 1e-12 * scale, label = paste(label, "vcov normwise"))
	expect_lte(abs(got$ssq_hat - want$ssq_hat), 1e-12 * scale, label = paste(label, "ssq_hat normwise"))
	expect_lte(max(abs(got$std_err^2 - want$std_err^2)), 1e-12 * scale, label = paste(label, "std_err^2 normwise"))
	expect_equal(got$beta_hat, want$beta_hat, tolerance = 1e-12)
	expect_equal(got$std_err[j_dummy], want$std_err[j_dummy], tolerance = 1e-12)
	expect_equal(got$z_vals[j_dummy], want$z_vals[j_dummy], tolerance = 1e-12)
	expect_equal(got$se, sqrt(got$ssq_hat), tolerance = 1e-14)
}

normwise_cases = c("ols_leverage_one_perturbed", "ols_setup_precomputed")

for (case_name in names(golden)) {
	local({
		cs = golden[[case_name]]
		test_that(paste("robust post-fit sandwich golden:", case_name), {
			got = run_case(cs)
			if (!(case_name %in% normwise_cases)) {
				expect_same_list(got, cs$expected, case_name)
			} else if (cs$fn == "pre") {
				expect_same_list(got$setup, cs$expected$setup, paste0(case_name, "$setup"))
				expect_same_fit_normwise(got$fit, cs$expected$fit, case_name, j_dummy = 4L)
			} else {
				expect_same_fit_normwise(got, cs$expected, case_name, j_dummy = 4L)
			}
		})
	})
}

test_that("ols_hc2_post_fit_cpp keeps the eps clamp on a unit of leverage one (finite, not NA)", {
	cs = golden$ols_leverage_one_perturbed
	fit = run_case(cs)
	expect_true(all(is.finite(fit$vcov)))
	expect_gt(fit$std_err[4], 1e6)
})

test_that("robust post-fit sandwich error messages are unchanged", {
	cs = golden$glm_logistic$args
	y_na = cs$y
	y_na[3] = NA
	expect_error(K("glm_sandwich_post_fit_cpp")(cs$X_fit, y_na, cs$coef_hat, cs$mu_hat, cs$working_weights, 2L),
		"non-finite covariance matrix", fixed = TRUE)
	expect_error(K("glm_cluster_sandwich_post_fit_cpp")(cs$X_fit, y_na, cs$coef_hat, cs$mu_hat, cs$working_weights,
		seq_along(y_na), 2L), "non-finite covariance matrix", fixed = TRUE)
	w0 = cs$working_weights
	w0[1] = 0
	expect_error(K("glm_sandwich_post_fit_cpp")(cs$X_fit, cs$y, cs$coef_hat, cs$mu_hat, w0, 2L),
		"non-positive working weights", fixed = TRUE)
	expect_error(K("glm_cluster_sandwich_post_fit_cpp")(cs$X_fit, cs$y, cs$coef_hat, cs$mu_hat, cs$working_weights,
		1:3, 2L), "dimension mismatch in cluster_meat", fixed = TRUE)
	expect_error(K("glm_sandwich_post_fit_cpp")(cs$X_fit, cs$y, cs$coef_hat, cs$mu_hat, cs$working_weights, 9L),
		"treatment column index is out of bounds", fixed = TRUE)
	o = golden$ols_high_leverage$args
	y_bad = o$y
	y_bad[2] = Inf
	expect_error(K("ols_hc2_post_fit_cpp")(o$X_fit, y_bad, o$coef_hat, 2L), "non-finite residuals", fixed = TRUE)
	X_bad = o$X_fit
	X_bad[1, 3] = NaN
	expect_error(K("ols_hc2_post_fit_cpp")(X_bad, o$y, o$coef_hat, 2L), "non-finite design matrix", fixed = TRUE)
})
