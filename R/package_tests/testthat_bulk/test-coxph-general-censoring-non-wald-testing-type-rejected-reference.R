library(testthat)
library(EDI)

# Docs-scenario F5. Visit data include left-, interval-, and right-censored
# observations. The icenReg fit supports Wald inference on this design.
ic_fx <- function(right_censored = FALSE) {
	set.seed(7)
	n <- 120L
	X <- data.frame(age = round(rnorm(n, 60, 10)))
	des <- DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	t_event <- rweibull(n, shape = 1.5, scale = 12 * exp(0.4 * des$get_w() - 0.02 * (X$age - 60)))
	if (right_censored) {
		observed <- t_event <= 24
		des$add_all_subject_responses(ys = ifelse(observed, t_event, NA_real_),
			y_Ls = ifelse(observed, NA_real_, 24), y_Rs = ifelse(observed, NA_real_, Inf))
	} else {
		visits <- seq(3, 24, by = 3)
		y_L <- vapply(t_event, function(t) max(c(0, visits[visits < t])), numeric(1L))
		y_R <- vapply(t_event, function(t) if (t > max(visits)) Inf else min(visits[visits >= t]), numeric(1L))
		des$add_all_subject_responses(y_Ls = y_L, y_Rs = y_R)
	}
	des
}

test_that("general censoring exposes only Wald and rejects non-Wald calls before fitting", {
	inf <- InferenceSurvivalCoxPHRegr$new(ic_fx(), verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	expect_true(priv$has_general_censoring)
	expect_identical(inf$get_supported_testing_types(), "wald")
	guard <- 'not supported for left-/interval-censored survival data.*set_testing_type\\("wald"\\)'
	types <- c("score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx", "lik_ratio_bartlett_exact")
	for (type in types) {
		expect_error(inf$set_testing_type(type), guard)
		expect_identical(inf$get_testing_type(), "wald")
	}
	for (type in c(types, "lik_ratio_bartlett")) {
		expect_error(inf[[paste0("compute_", type, "_two_sided_pval")]](), guard)
		expect_error(inf[[paste0("compute_", type, "_confidence_interval")]](), guard)
	}
	expect_null(priv$cached_mod)
})

test_that("exact and right-censored Cox fits still offer and run all four tests", {
	inf <- InferenceSurvivalCoxPHRegr$new(ic_fx(right_censored = TRUE), verbose = FALSE)
	expect_identical(inf$get_supported_testing_types(), c("wald", "score", "gradient", "lik_ratio"))
	for (type in c("wald", "score", "gradient", "lik_ratio")) {
		inf$set_testing_type(type)
		expect_true(is.finite(inf$compute_asymp_two_sided_pval()), info = type)
		expect_true(all(is.finite(inf$compute_asymp_confidence_interval())), info = type)
	}
})

test_that("interval-censored Wald inference remains available", {
	skip_if_not_installed("icenReg")
	inf <- InferenceSurvivalCoxPHRegr$new(ic_fx(), verbose = FALSE)
	inf$set_seed(79L)
	inf$set_testing_type("wald")
	expect_true(is.finite(inf$compute_asymp_two_sided_pval()))
	expect_true(all(is.finite(inf$compute_asymp_confidence_interval())))
})
