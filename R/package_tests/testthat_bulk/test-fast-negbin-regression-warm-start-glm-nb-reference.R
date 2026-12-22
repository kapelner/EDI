# Untested-code audit, 2026-12-22: covers R/EDI/R/helper_glm_fit.R:1313-1314 (fast_negbin_regression;
# region unt-747877e70674).
# Reference: MASS::glm.nb coefficients on the same data, with tolerance 2e-3 for the difference
# between two iterative optimizers. This matches the agreement level in the existing
# fast_neg_bin_cpp-vs-glm.nb kernel test.
# Verified on commit 95196c7b25d0 under pkgload::load_all(compile = FALSE): passed; executed 2 of 2
# target lines (5.7 s).

library(testthat)
library(EDI)

test_that("fast_negbin_regression() warm start matches glm.nb, and a mis-sized warm start falls back to the cold fit", {
		set.seed(42)
		n <- 150L
		X <- cbind(1, rbinom(n, 1, 0.5), rnorm(n))
		y <- rnbinom(n, size = 2, mu = exp(X %*% c(0.5, 0.3, 0.2)))
		fit <- MASS::glm.nb(y ~ X[, 2] + X[, 3])
		ref_b <- unname(coef(fit))

		# Valid warm start: p + 1 = 4 values (3 coefficients, then log theta), neutral and not the MLE.
		ws <- c(log(mean(y)), 0, 0, 0)
		res_ws <- fast_negbin_regression(X, y, warm_start_params = ws)
		expect_length(res_ws$b, 3L)
		# Iterative L-BFGS fit vs glm.nb's IRLS/theta alternation: they agree to ~1e-3 (as in the kernel's own glm.nb test).
		expect_equal(res_ws$b, ref_b, tolerance = 2e-3)
		expect_equal(dim(res_ws$fisher_information), c(4L, 4L))

		# Mis-sized warm start (length 3, not 4): the kernel throws, and the wrapper falls back to the cold fit.
		res_bad <- fast_negbin_regression(X, y, warm_start_params = c(0, 0, 0))
		expect_length(res_bad$b, 3L)
		expect_equal(res_bad$b, ref_b, tolerance = 2e-3)
})
