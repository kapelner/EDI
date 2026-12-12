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

test_that("exact and right-censored Cox fits still offer and run all four tests", {
	inf <- InferenceSurvivalCoxPHRegr$new(ic_fx(right_censored = TRUE), verbose = FALSE)
	expect_identical(edi_test_removed_method(inf, "get_supported_testing_types")(), c("wald", "score", "gradient", "lik_ratio"))
	for (type in c("wald", "score", "gradient", "lik_ratio")) {
		expect_true(is.finite(inf$compute_pval(procedure = type)), info = type)
		expect_true(all(is.finite(inf$compute_ci(procedure = type))), info = type)
	}
})

test_that("interval-censored Wald inference remains available", {
	skip_if_not_installed("icenReg")
	inf <- InferenceSurvivalCoxPHRegr$new(ic_fx(), verbose = FALSE)
	inf$set_seed(79L)
	expect_true(is.finite(inf$compute_pval(procedure = edi_wald())))
	expect_true(all(is.finite(inf$compute_ci(procedure = edi_wald()))))
})
