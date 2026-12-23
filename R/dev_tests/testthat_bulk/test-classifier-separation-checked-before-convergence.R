# DECISION-v1.1.0-TODO-325c (a), owner 2026-12-16: since the Newton-decrement stopping rule
# (DECISION-v1.1.0-TODO-325) a separated fit, whose treatment coefficient runs off while the information goes
# numerically singular, is reported not converged. edi_classify_fit() checks divergence first: a finite
# treatment coefficient beyond the policy's max_abs_treatment_coef is `extreme_treatment_coefficient`
# (category `separation`) whether or not the fit converged. A non-converged fit with a moderate treatment
# coefficient still says not converged, and divergence confined to a nuisance coefficient is not separation.
# fast_logistic_regression_with_var_fit(keep_unusable_final = TRUE) hands such a fit back for classification
# instead of stopping; the exported fast_logistic_regression_with_var() still stops.
library(testthat)
library(EDI)

fit_of <- function(b, converged = FALSE, hit_iteration_cap = FALSE, gradient_norm = 1e-3,
		fisher_information = diag(1e-12, length(b)), ssq_b_j = NA_real_) {
	list(b = b, converged = converged, hit_iteration_cap = hit_iteration_cap, gradient_norm = gradient_norm,
		fisher_information = fisher_information, ssq_b_j = ssq_b_j)
}
capped <- EDI:::edi_fit_usability_policy(max_abs_treatment_coef = 10)

test_that("a separated fit that did not converge is classified separation", {
	cls <- EDI:::edi_classify_fit(fit_of(c(-20.5, 0.3)), j_treat = 1L, policy = capped)
	expect_false(cls$usable)
	expect_identical(cls$reason, "extreme_treatment_coefficient")
	expect_identical(cls$category, "separation")
	expect_identical(cls$diagnostics$diagnostic_category, "separation")
	expect_identical(cls$diagnostics$converged, FALSE)
	# The verdict does not depend on the stopping flags: iteration cap hit, NA converged, non-finite gradient.
	for (mod in list(fit_of(c(25, 0), hit_iteration_cap = TRUE), fit_of(c(25, 0), converged = NA),
			fit_of(c(25, 0), gradient_norm = NaN), fit_of(c(25, 0), converged = TRUE))) {
		expect_identical(EDI:::edi_classify_fit(mod, j_treat = 1L, policy = capped)$reason, "extreme_treatment_coefficient")
	}
	# The treatment need not be the first coefficient.
	expect_identical(EDI:::edi_classify_fit(fit_of(c(0.2, -40, 1)), j_treat = 2L, policy = capped)$category, "separation")
	# The ordinal conditional-logit policy (variance required, no information fallback) agrees.
	ord <- EDI:::edi_classify_fit(fit_of(c(-20.5, 0.3)), j_treat = 1L, require_variance = TRUE,
		policy = EDI:::edi_fit_usability_policy(max_abs_treatment_coef = 10, variance_from_information = FALSE))
	expect_identical(ord$reason, "extreme_treatment_coefficient")
})

test_that("a non-separated fit that did not converge still says not converged", {
	cls <- EDI:::edi_classify_fit(fit_of(c(1.5, 0.3)), j_treat = 1L, policy = capped)
	expect_false(cls$usable)
	expect_identical(cls$reason, "not_converged")
	expect_identical(cls$category, "not_converged")
	# At the ceiling is not beyond it.
	expect_identical(EDI:::edi_classify_fit(fit_of(c(10, 0)), j_treat = 1L, policy = capped)$reason, "not_converged")
	# No ceiling (the default policy): a large treatment coefficient is not separation.
	expect_identical(EDI:::edi_classify_fit(fit_of(c(1e3, 0)), j_treat = 1L)$reason, "not_converged")
	# A non-finite treatment coefficient is not a finite divergence.
	expect_identical(EDI:::edi_classify_fit(fit_of(c(Inf, 0)), j_treat = 1L, policy = capped)$reason, "not_converged")
	# check_treatment = FALSE (a fixed-null fit): the ceiling does not apply.
	expect_identical(EDI:::edi_classify_fit(fit_of(c(25, 0)), j_treat = 1L, policy = capped,
		check_treatment = FALSE)$reason, "not_converged")
	# A failed fit is still unavailable.
	expect_identical(EDI:::edi_classify_fit(NULL, j_treat = 1L, policy = capped)$reason, "fit_unavailable")
})

test_that("divergence in a nuisance coefficient alone is not separation", {
	cls <- EDI:::edi_classify_fit(fit_of(c(0.4, 60, -45)), j_treat = 1L, policy = capped)
	expect_identical(cls$reason, "not_converged")
	expect_false(identical(cls$category, "separation"))
})

test_that("the logistic walk keeps its last unconverged fit for classification only when asked", {
	diverged <- function(X, y, j = 2L, ...) list(b = c(-22, rep(0.1, ncol(X) - 1L))[seq_len(ncol(X))],
		converged = FALSE, hit_iteration_cap = FALSE, gradient_norm = 1e-4,
		fisher_information = diag(1e-12, ncol(X)), ssq_b_j = 1e9)
	local_mocked_bindings(fast_logistic_regression_with_var_cpp = diverged, .package = "EDI")
	X <- cbind(t = rep(c(-1, 1), 10))
	y <- rep(c(0, 1), 10)
	mod <- EDI:::fast_logistic_regression_with_var_fit(X, y, j = 1L, keep_unusable_final = TRUE)
	expect_identical(mod$converged, FALSE)
	expect_equal(mod$b, -22)
	expect_identical(EDI:::edi_classify_fit(mod, j_treat = 1L, policy = capped)$category, "separation")
	# Default: the walk and the exported wrapper still stop.
	expect_error(EDI:::fast_logistic_regression_with_var_fit(X, y, j = 1L), "separation")
	expect_error(fast_logistic_regression_with_var(X, y, j = 1L), "separation")
	# With covariates the walk drops them first, then returns the two-column fit.
	X3 <- cbind(t = X[, 1], a = rnorm(20), b = rnorm(20))
	mod3 <- EDI:::fast_logistic_regression_with_var_fit(X3, y, j = 1L, keep_unusable_final = TRUE)
	expect_length(mod3$b, 2L)
	# A kernel error still stops: there is no fit to classify.
	local_mocked_bindings(fast_logistic_regression_with_var_cpp = function(...) stop("kernel broke"), .package = "EDI")
	expect_error(EDI:::fast_logistic_regression_with_var_fit(X, y, j = 1L, keep_unusable_final = TRUE), "separation")
})
