# Numerical-robustness review audit, 2026-11-19 (v1.0.7-TODO-89): the Cox null-refit helper must not
# report convergence it did not reach. v1.1.0-TODO-321 deleted the coxph.fit adapter this file first
# tested (.fit_survival_coxph_kernel()) and moved .fit_survival_coxph_fixed_kernel() onto the C++ Cox
# kernel; the checks below are on that helper.

test_that("C++ Cox null refit: converged on a regular fit, at the supremum on a monotone likelihood", {
	# Each event subject has the strictly largest covariate in its risk set, so the
	# Breslow partial loglik increases toward 0 as beta -> Inf (monotone likelihood).
	X = matrix(c(4, 3, 2, 1), ncol = 1, dimnames = list(NULL, "x1"))
	y = c(1, 2, 3, 4)
	dead = c(1, 1, 1, 1)
	# The kernel follows the diverging nuisance coefficient until the gradient vanishes, so it reports
	# convergence at the supremum of the partial likelihood (neg-loglik ~ 0).
	X_fixed = cbind(fixed = c(0, 1, 0, 1), X)
	f_fixed = EDI:::.fit_survival_coxph_fixed_kernel(X_fixed, y, dead)
	expect_true(f_fixed$neg_ll < 1e-6)
	expect_true(abs(f_fixed$b[2]) > 10)
	expect_true(EDI:::.fit_survival_coxph_fixed_kernel(X, y, dead)$converged)
})
