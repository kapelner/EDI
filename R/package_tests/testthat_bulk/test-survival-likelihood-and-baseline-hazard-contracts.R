library(testthat)
library(EDI)

make_survival_likelihood_design <- function() {
	y <- c(2, 4, 5, 8, 3, 7, 9, 10, 4, 11, 6, 12, 7, 13, 8, 14)
	n <- length(y)
	des <- DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = seq(-1, 1, length.out = n)))
	des$overwrite_all_subject_assignments(rep(c(0, 1), length.out = n))
	des$add_all_subject_responses(y)
	des
}

test_that("Cox PH and Weibull classes expose finite likelihood inference", {
	des <- make_survival_likelihood_design()
	for (inf in list(
		InferenceSurvivalCoxPHRegr$new(des, model_formula = ~ x1, verbose = FALSE),
		InferenceSurvivalWeibullRegr$new(des, model_formula = ~ x1, verbose = FALSE)
	)) {
		expect_true(is.finite(inf$compute_estimate(estimate_only = TRUE)))
		expect_true(is.finite(inf$compute_estimate()))
		expect_length(inf$compute_ci(alpha = 0.1, procedure = edi_wald()), 2L)
		expect_true(is.finite(inf$compute_pval(procedure = edi_wald())))
	}
})

# v1.1.0-TODO-321: the R Weibull-margin and Clayton helpers were deleted (no production callers).

test_that("Weibull frailty design keeps treatment, intercept, and unique covariates", {
	w <- c(0, 1, 0, 1)
	X_cov <- cbind(w = w, `(Intercept)` = 1, x1 = 1:4, x2 = 4:1)
	X <- EDI:::.weibull_frailty_design_matrix(w, X_cov)
	expect_identical(colnames(X), c("w", "(Intercept)", "x1", "x2"))
	expect_equal(X[, "w"], w)
	expect_equal(X[, "(Intercept)"], rep(1, 4L))
})

test_that("Breslow baseline hazard is monotone and handles no-event samples", {
	y <- c(1, 2, 3, 4)
	dead <- c(1, 0, 1, 1)
	X <- cbind(x = c(-1, 0, 1, 2))
	b <- EDI:::.breslow_hazard(y, dead, X, b_null = 0.2)
	expect_equal(b$times, c(1, 3, 4))
	expect_true(all(diff(b$cumhaz) > 0))
	empty <- EDI:::.breslow_hazard(y, rep(0, 4L), X, b_null = 0.2)
	expect_length(empty$times, 0L)
	expect_length(empty$cumhaz, 0L)
})

test_that("R Breslow Cox likelihood derivatives have coherent dimensions", {
	X <- cbind(treatment = c(0, 1, 0, 1, 0, 1), x = seq(-1, 1, length.out = 6))
	y <- c(1, 2, 3, 4, 5, 6)
	dead <- c(1, 1, 0, 1, 1, 1)
	beta <- c(0.2, -0.1)
	nll <- EDI:::.cox_neg_loglik_breslow_r(X, y, dead, beta)
	score <- EDI:::.cox_score_breslow_fd_r(X, y, dead, beta)
	info <- EDI:::.cox_information_breslow_fd_r(X, y, dead, beta)
	expect_true(is.finite(nll))
	expect_length(score, ncol(X))
	expect_true(all(is.finite(score)))
	expect_identical(dim(info), c(ncol(X), ncol(X)))
	expect_equal(info, t(info), tolerance = 1e-8)
	expect_true(is.na(EDI:::.cox_neg_loglik_breslow_r(X, y, dead, beta = 0)))
})
