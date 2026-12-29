# Untested-code audit, 2026-12-29: covers R/EDI/R/inference_count_poisson.R:314-314
# (compute_estimate; region unt-7e42eec44727).
# Reference: stats::glm(family = poisson()) coefficient and SE for the treatment term. For the guard,
# the documented contract: the estimate is returned, is_nonestimable('se') is TRUE, the reason is
# 'model_standard_error_unavailable' and s_beta_hat_T is NA.
# Verified on commit 7a9736e7064e under pkgload::load_all(compile = FALSE): passed; executed 1 of 1
# target lines (5.0 s).

library(testthat)
library(EDI)

test_that("Poisson compute_estimate keeps the MLE but flags model_standard_error_unavailable when the fit's variance is missing", {
		make_inf <- function() {
			set.seed(11)
			n <- 60L
			x <- rnorm(n)
			des <- DesignFixediBCRD$new(n = n, response_type = "count", verbose = FALSE)
			des$add_all_subjects_to_experiment(data.frame(x1 = x))
			des$assign_w_to_all_subjects()
			w <- des$get_w()
			y <- rpois(n, exp(0.5 + 0.4 * w + 0.3 * x))
			des$add_all_subject_responses(y)
			list(inf = InferenceCountPoisson$new(des, harden = FALSE, verbose = FALSE), x = x, w = w, y = y)
		}

		# Estimable side: the MLE and its Fisher-information SE match glm(poisson)
		f0 <- make_inf()
		ref_fit <- glm(f0$y ~ f0$w + f0$x, family = poisson())
		ref_est <- unname(coef(ref_fit)[2])
		ref_se <- unname(summary(ref_fit)$coefficients[2, 2])
		est0 <- f0$inf$compute_estimate()
		# IRLS stops on a gradient tolerance; 1e-6 is well above that and far below the effect
		expect_equal(as.numeric(est0), ref_est, tolerance = 1e-6)
		expect_equal(f0$inf$.__enclos_env__$private$cached_values$s_beta_hat_T, ref_se, tolerance = 1e-5)
		expect_false(f0$inf$is_nonestimable())

		# Guard side: the variance kernel returns no usable treatment variance
		f <- make_inf()
		real_fit <- EDI:::fast_poisson_regression_with_var_cpp
		local_mocked_bindings(
			fast_poisson_regression_with_var_cpp = function(...) {
				r <- real_fit(...)
				r$ssq_b_j <- NA_real_
				r$ssq_b_2 <- NA_real_
				r
			},
			.package = "EDI"
		)
		est <- f$inf$compute_estimate()
		expect_equal(as.numeric(est), ref_est, tolerance = 1e-6)  # the point estimate is kept
		expect_true(f$inf$is_nonestimable("se"))
		expect_false(f$inf$is_nonestimable("estimate"))
		expect_identical(f$inf$get_nonestimable_reason(), "model_standard_error_unavailable")
		expect_true(is.na(f$inf$.__enclos_env__$private$cached_values$s_beta_hat_T))
})
