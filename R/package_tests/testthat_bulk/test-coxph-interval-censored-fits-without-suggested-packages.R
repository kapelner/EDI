library(testthat)
library(EDI)

# v1.2.0-TODO-282: InferenceSurvivalCoxPHRegr's left-/interval-censored fit used to need the
# Suggests package icenReg (guarded by assert_icenreg_installed()). The fit is now EDI's own C++
# port of icenReg::ic_sp(model = "ph"), so it must work with every Suggests package reported
# missing. Replaces the old icenReg package-required guard test.

general_censoring_design <- function() {
	ys    <- c(1,   NA,  NA, 2.5, NA,  NA)
	y_Ls  <- c(NA,  3,   2,  NA,  4,   3)
	y_Rs  <- c(NA,  Inf, 5,  NA,  Inf, 6)
	des <- DesignFixedBernoulli$new(n = 6L, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = seq_len(6L)))
	des$overwrite_all_subject_assignments(c(0, 0, 0, 1, 1, 1))
	des$add_all_subject_responses(ys, y_Ls, y_Rs)
	expect_true(des$has_general_censoring())
	des
}

test_that("interval-censored CoxPH estimates with every Suggests package mocked as unavailable", {
	skip_if_no_icsp_native()
	des <- general_censoring_design()
	with_mocked_bindings(
		check_package_installed = function(...) FALSE,
		.package = "EDI",
		code = {
			inf <- InferenceSurvivalCoxPHRegr$new(des, model_formula = ~1, verbose = FALSE)
			est <- inf$compute_estimate()
			expect_true(is.finite(est))
		}
	)
})

test_that("icenReg is no longer a registered optional-path package or a guarded dependency", {
	expect_null(EDI:::EDI_INFERENCE_OPTIONAL_PATH_PACKAGES[["icenReg"]])
	expect_false(exists("assert_icenreg_installed", envir = asNamespace("EDI"), inherits = FALSE))
})
