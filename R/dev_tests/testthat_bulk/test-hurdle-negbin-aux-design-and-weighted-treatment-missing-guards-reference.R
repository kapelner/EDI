library(testthat)
library(EDI)

# InferenceCountHurdleNegBin (inference_count_hurdle.R) has two sibling nonestimable guards to the
# four already closed by test-hurdle-negbin-fit-and-design-unusable-guards-reference.R, neither with
# a test reference anywhere:
#   1. "hurdle_negbin_aux_design_unusable": generate_mod()'s main (count-submodel) design reduction
#      succeeds, but the hurdle-submodel design reduction returns a NULL X. Reached with a
#      call-counting override of reduce_design_matrix_preserving_treatment() -- first call (count
#      submodel) passes through to the real implementation, second call (hurdle submodel) returns
#      the NULL-X sentinel -- the same call-counting-mock technique already used for the analogous
#      "zero_augmented_poisson_aux_design_unusable" guard closed earlier this session.
#   2. "hurdle_negbin_weighted_fit_failed": compute_estimate_with_bootstrap_weights()'s native weighted fit
#      reports convergence but its treatment coefficient is not finite, or it does not converge. (Before
#      v1.1.0-TODO-321 the refit was glmmTMB's and this case was "hurdle_negbin_weighted_treatment_missing".)

hurdle_negbin_fixture <- function(seed = 1L, n = 40L) {
	set.seed(seed)
	X <- data.frame(x1 = rnorm(n))
	des <- DesignFixedBernoulli$new(response_type = "count", n = n, seed = 1L, verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rpois(n, exp(0.3 * X$x1 + 0.5 * des$get_w() + 1)))
	des
}

test_that("generate_mod() caches 'hurdle_negbin_aux_design_unusable' when only the hurdle-submodel design reduction fails", {
	des <- hurdle_negbin_fixture()
	inf <- InferenceCountHurdleNegBin$new(des, verbose = FALSE)
	p <- inf$.__enclos_env__$private
	orig <- p$reduce_design_matrix_preserving_treatment
	call_count <- 0
	unlockBinding("reduce_design_matrix_preserving_treatment", p)
	p$reduce_design_matrix_preserving_treatment <- function(...) {
		call_count <<- call_count + 1
		if (call_count == 1) orig(...) else list(X = NULL, keep = integer(0), j_treat = NA_integer_)
	}

	res <- p$generate_mod(estimate_only = TRUE)
	expect_null(res)
	expect_identical(inf$get_nonestimable_reason(), "hurdle_negbin_aux_design_unusable")
	expect_equal(call_count, 2L)
})

test_that("the weighted refit is NA with reason 'hurdle_negbin_weighted_fit_failed' when its treatment coefficient or convergence is unusable", {
	des <- hurdle_negbin_fixture(seed = 2L)
	inf <- InferenceCountHurdleNegBin$new(des, verbose = FALSE)
	p <- inf$.__enclos_env__$private
	p$current_bayesian_bootstrap_context <- p$build_bayesian_bootstrap_context()
	expect_true(is.finite(p$weighted_refit_impl(rep(1, 40L))))
	for (bad in list(function(fit) { fit$b[2L] <- NA_real_; fit }, function(fit) { fit$converged <- FALSE; fit })) {
		real <- EDI:::fast_hurdle_negbin_cpp
		calls <- 0L
		local_mocked_bindings(fast_hurdle_negbin_cpp = function(...) { calls <<- calls + 1L; bad(real(...)) }, .package = "EDI")
		res <- p$weighted_refit_impl(rep(1, 40L))
		expect_identical(calls, 1L)
		expect_true(is.na(res))
		expect_identical(p$cached_values$nonestimable_reason, "hurdle_negbin_weighted_fit_failed")
		local_mocked_bindings(fast_hurdle_negbin_cpp = real, .package = "EDI")
	}
})
