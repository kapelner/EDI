# Untested-code audit, 2026-12-29: covers R/EDI/R/inference_all_simple_wilcox.R:284-284
# (get_standard_error; region unt-071958db10ca).
# Reference: stats::wilcox.test(yT, yC, conf.int = TRUE, exact = FALSE)$conf.int, converted to an SE
# with the class's documented rule (upper - lower) / (2 * 1.96); tolerance 1e-3 relative because both
# implementations find the bounds by uniroot with tol 1e-4.
# Verified on commit 7a9736e7064e under pkgload::load_all(compile = FALSE): passed; executed 1 of 1
# target lines (4.9 s).

library(testthat)
library(EDI)

test_that("InferenceAllSimpleWilcox get_standard_error fits on demand and matches the stats::wilcox.test interval width over 2 * 1.96", {
	set.seed(20261229)
	n = 40L
	X = data.frame(x1 = rnorm(n))
	d = DesignFixediBCRD$new(response_type = "continuous", n = n, seed = 3L, verbose = FALSE)
	d$add_all_subjects_to_experiment(X)
	d$assign_w_to_all_subjects()
	w = d$get_w()
	y = rnorm(n) + 0.7 * w
	d$add_all_subject_responses(y)

	inf = InferenceAllSimpleWilcox$new(d)
	priv = inf$.__enclos_env__$private
	# fresh object: the accessor must run the shared fit itself
	se = priv$get_standard_error()

	# untied continuous data, so the class uses the plain rank-sum test-inversion interval
	expect_identical(anyDuplicated(y), 0L)
	wt = stats::wilcox.test(y[w == 1], y[w == 0], conf.int = TRUE, exact = FALSE)
	ref = unname(diff(wt$conf.int)) / (2 * 1.96)
	# both bounds come from root searches with tol.root = 1e-4 (stats and EDI's port), so
	# each bound can move by ~1e-4; divided by 3.92 that is far below 1e-3 relative on an SE ~0.3
	expect_equal(se, ref, tolerance = 1e-3)
	expect_true(is.finite(se) && se > 0)
	expect_equal(priv$cached_values$s_beta_hat_T, se)
})
