# Untested-code audit, 2026-12-29: covers R/EDI/R/inference_count_quasipoisson.R:139-139
# (compute_estimate; region unt-e6572aafcc45).
# Reference: Closed form: with only intercept and treatment, the Poisson/quasi-Poisson MLE of the
# treatment coefficient is log(mean_T / mean_C) = log(5/2). stats::glm(family = quasipoisson())
# confirms the dispersion is zero. For the guard, the documented contract: reason
# 'model_standard_error_unavailable', SE stage, s_beta_hat_T NA.
# Verified on commit 7a9736e7064e under pkgload::load_all(compile = FALSE): passed; executed 1 of 1
# target lines (4.8 s).

library(testthat)
library(EDI)

test_that("quasi-Poisson exact fit (zero Pearson dispersion) keeps log(5/2) but flags model_standard_error_unavailable", {
		set.seed(5)
		n <- 20L
		des <- DesignFixediBCRD$new(n = n, response_type = "count", verbose = FALSE)
		des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
		des$assign_w_to_all_subjects()
		w <- des$get_w()
		expect_true(any(w == 1) && any(w == 0))
		# constant within each arm: the Poisson mean model fits every count exactly
		y <- ifelse(w == 1, 5, 2)
		des$add_all_subject_responses(y)
		# independent check of the premise: glm's Pearson dispersion is (numerically) zero
		ref_fit <- glm(y ~ w, family = quasipoisson())
		expect_lt(summary(ref_fit)$dispersion, 1e-20)
		expect_equal(unname(coef(ref_fit)[2]), log(5 / 2), tolerance = 1e-8)

		inf <- InferenceCountQuasiPoisson$new(des, model_formula = ~1, harden = FALSE, verbose = FALSE)
		est <- suppressWarnings(inf$compute_estimate())
		# closed form: log of the ratio of arm means; IRLS gradient tolerance well below 1e-6
		expect_equal(as.numeric(est), log(5 / 2), tolerance = 1e-6)
		expect_true(inf$is_nonestimable("se"))
		expect_identical(inf$get_nonestimable_reason(), "model_standard_error_unavailable")
		expect_true(is.na(inf$.__enclos_env__$private$cached_values$s_beta_hat_T))
})
