library(testthat)
library(EDI)

# DECISION-v1.1.0-TODO-321e (COMPLETED_DECISIONS.md): InferenceCountHurdleNegBin's unweighted fit rejects an
# unconverged count-part kernel fit, as its native weighted refit does: the estimate and SE are NA with reason
# "hurdle_negbin_not_converged" (no treatment-only model in its place), and an unconverged randomization redraw
# gives no statistic. A converged fit is unchanged. Non-convergence is forced by running the real kernels with
# maxit = 1.

hnb_unconv_design = function(seed = 7L, n = 120L) {
	set.seed(seed)
	des = DesignFixedBernoulli$new(response_type = "count", n = n, verbose = FALSE)
	X = data.frame(x1 = stats::rnorm(n), x2 = stats::rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = des$get_w()
	y = stats::rnbinom(n, mu = exp(1 + 0.4 * w + 0.3 * X$x1), size = 1.5) * stats::rbinom(n, 1, 0.7)
	des$add_all_subject_responses(y)
	des
}

hnb_real_kernels = list(
	plain = EDI:::fast_hurdle_negbin_cpp,
	with_var = EDI:::fast_hurdle_negbin_with_var_cpp
)

# The real kernels with maxit = 1 (every other argument passed through).
hnb_mock_one_iteration = function(env = parent.frame()) {
	local_mocked_bindings(
		fast_hurdle_negbin_cpp = function(...) hnb_real_kernels$plain(..., maxit = 1L),
		fast_hurdle_negbin_with_var_cpp = function(...) hnb_real_kernels$with_var(..., maxit = 1L),
		.package = "EDI", .env = env
	)
}

test_that("a converged unweighted fit is unchanged: the estimate and SE are the kernel's", {
	des = hnb_unconv_design()
	inf = InferenceCountHurdleNegBin$new(des, model_formula = ~ x1 + x2, verbose = FALSE)
	est = inf$compute_estimate()
	se = inf$compute_se()
	expect_true(is.finite(est))
	expect_true(is.finite(se) && se > 0)
	expect_false(isTRUE(inf$is_nonestimable()))

	X = cbind(1, des$get_w(), as.matrix(des$get_X()[, c("x1", "x2")]))
	y = as.numeric(des$get_y())
	ref = hnb_real_kernels$with_var(X, y, X_hurdle = X, j = 2L)
	expect_true(isTRUE(ref$converged))
	expect_equal(est, as.numeric(ref$b[2L]), tolerance = 1e-6)
})

test_that("an unconverged unweighted fit gives NA estimate and SE with reason hurdle_negbin_not_converged", {
	des = hnb_unconv_design()
	inf = InferenceCountHurdleNegBin$new(des, model_formula = ~ x1 + x2, verbose = FALSE)
	X = cbind(1, des$get_w(), as.matrix(des$get_X()[, c("x1", "x2")]))
	# The forcing works: one iteration does not converge on these data.
	expect_false(isTRUE(suppressWarnings(hnb_real_kernels$with_var(X, as.numeric(des$get_y()), X_hurdle = X, j = 2L, maxit = 1L))$converged))

	hnb_mock_one_iteration()
	p = inf$.__enclos_env__$private
	calls = 0L
	real_try = p$try_hurdle_negbin_fit
	unlockBinding("try_hurdle_negbin_fit", p)
	p$try_hurdle_negbin_fit = function(...) { calls <<- calls + 1L; real_try(...) }

	expect_warning(est <- inf$compute_estimate(), class = "edi_nonestimable_estimate_warning")
	expect_true(is.na(est))
	expect_identical(inf$get_nonestimable_reason(), "hurdle_negbin_not_converged")
	# The full model's failure is final: the treatment-only model is not tried in its place.
	expect_identical(calls, 1L)
	expect_true(is.na(suppressWarnings(inf$compute_se())))
	expect_identical(inf$get_nonestimable_reason(), "hurdle_negbin_not_converged")
	# No likelihood context is left for the likelihood tests.
	expect_null(p$cached_values$count_likelihood_context)
})

test_that("the treatment-only formula: an unconverged fit is nonestimable with the same reason", {
	des = hnb_unconv_design(seed = 11L)
	inf = InferenceCountHurdleNegBin$new(des, model_formula = ~ 1, verbose = FALSE)
	hnb_mock_one_iteration()
	est = suppressWarnings(inf$compute_estimate())
	expect_true(is.na(est))
	expect_identical(inf$get_nonestimable_reason(), "hurdle_negbin_not_converged")
})

test_that("a randomization-redraw estimate follows the same rule", {
	des = hnb_unconv_design(seed = 13L)
	inf_ok = InferenceCountHurdleNegBin$new(des, model_formula = ~ x1, verbose = FALSE)
	expect_true(is.finite(inf_ok$.__enclos_env__$private$compute_treatment_estimate_during_randomization_inference(estimate_only = TRUE)))

	# The redraw statistic is the class's own fit (generate_mod()).
	inf = InferenceCountHurdleNegBin$new(des, model_formula = ~ x1, verbose = FALSE)
	hnb_mock_one_iteration()
	expect_true(is.na(suppressWarnings(inf$.__enclos_env__$private$compute_treatment_estimate_during_randomization_inference(estimate_only = TRUE))))
})

test_that("the warm-started redraw fit (used once the covariate set is cached) rejects an unconverged fit", {
	des = hnb_unconv_design(seed = 13L)
	inf = InferenceCountHurdleNegBin$new(des, model_formula = ~ x1, verbose = FALSE)
	expect_true(is.finite(inf$compute_estimate()))
	p = inf$.__enclos_env__$private
	p$best_X_colnames = "x1"
	p$best_hurdle_X_colnames = "x1"
	expect_true(is.finite(p$compute_treatment_estimate_during_randomization_inference(estimate_only = TRUE)))
	local_mocked_bindings(
		fast_hurdle_negbin_cpp = function(...) { r = hnb_real_kernels$plain(...); r$converged = FALSE; r },
		.package = "EDI"
	)
	expect_true(is.na(p$compute_treatment_estimate_during_randomization_inference(estimate_only = TRUE)))
})
