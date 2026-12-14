library(testthat)
library(EDI)

# InferenceContinRobustRegr$shared() (inference_continuous_robust_regr.R) floors the fitted treatment
# SE against sqrt(.Machine$double.eps) * sd(y) (or * 1 when y has zero/non-finite sd): a perfect or
# near-perfect (noise-free) linear fit collapses the robust-regression SE toward machine epsilon,
# which would otherwise report a spuriously zero-width CI with a finite p-value, so the estimate is
# instead marked nonestimable ("model_standard_error_unavailable") while still keeping the point
# estimate itself. This SE-floor guard (fast_robust_regression_cpp backend) had no test reference
# anywhere; every
# located InferenceContinRobustRegr reference test uses a genuinely noisy response.

robust_fixture <- function(seed = 1L, n = 40L, noise_sd = 0) {
	set.seed(seed)
	X <- data.frame(x1 = rnorm(n))
	des <- DesignFixedBernoulli$new(response_type = "continuous", n = n, seed = 1L, verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	# Noise-free y depends on treatment only: with 0.5 * x1 in it the v1.0.6-TODO-108 perfect-predictor
	# guard drops x1, the fit is no longer exact and the SE floor is never reached.
	y <- 3 + 2 * w + (if (noise_sd > 0) 0.5 * X$x1 + rnorm(n, sd = noise_sd) else 0)
	des$add_all_subject_responses(y)
	des
}

test_that("a noise-free (exact linear) response collapses the SE below the floor and is marked nonestimable", {
	des <- robust_fixture()
	inf <- InferenceContinRobustRegr$new(des, method = "MM", verbose = FALSE)
	est <- inf$compute_estimate()
	expect_equal(est, 2, tolerance = 1e-6)  # the point estimate is still reported
	expect_identical(inf$get_nonestimable_reason(), "model_standard_error_unavailable")
	expect_true(is.na(inf$.__enclos_env__$private$cached_values$s_beta_hat_T))
})

test_that("a genuinely noisy response stays estimable (the guard is not simply always-on)", {
	des <- robust_fixture(seed = 2L, noise_sd = 1)
	inf <- InferenceContinRobustRegr$new(des, verbose = FALSE)
	est <- inf$compute_estimate()
	expect_true(is.finite(est))
	expect_null(inf$get_nonestimable_reason())
	expect_true(is.finite(inf$.__enclos_env__$private$cached_values$s_beta_hat_T) &&
		inf$.__enclos_env__$private$cached_values$s_beta_hat_T > 0)
})
