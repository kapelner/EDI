# v1.1.0-TODO-321: a failed native weighted refit of the zero-augmented count classes is nonestimable with a
# reason; glmmTMB is never called (it is no longer a fallback engine). A weighted refit runs isolated
# (run_isolated_weighted_refit() restores the unweighted caches), so its reason is read from last_weighted_refit.

za_weighted_reason = function(inf) inf$.__enclos_env__$private$last_weighted_refit$nonestimable_reason

za_count_calls = function(fn, pkg) {
	env = new.env()
	env$n = 0L
	suppressMessages(trace(fn, where = asNamespace(pkg), tracer = bquote(assign("n", get("n", envir = .(env)) + 1L, envir = .(env))),
		print = FALSE))
	withr::defer(suppressMessages(untrace(fn, where = asNamespace(pkg))), envir = parent.frame())
	env
}

za_count_design = function(seed, n = 80) {
	set.seed(seed)
	des = DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	X = data.frame(x1 = stats::rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = des$get_w()
	y = stats::rpois(n, exp(0.6 + 0.3 * w + 0.3 * X$x1)) * stats::rbinom(n, 1, 0.7)
	des$add_all_subject_responses(y)
	des
}

za_bb_weights = function(inf) {
	p = inf$.__enclos_env__$private
	draw = p$bayesian_bootstrap_sample_weights()
	p$current_bayesian_bootstrap_context = draw$context
	draw$subject_or_block_weights
}

for (cls in c("InferenceCountZeroInflatedPoisson", "InferenceCountHurdlePoisson", "InferenceCountZeroInflatedNegBin")) {
	test_that(paste0(cls, " Bayesian-bootstrap draw: native weighted fit, failure is nonestimable, never glmmTMB"), {
		skip_if_not_installed("glmmTMB")
		des = za_count_design(21)
		inf = get(cls)$new(des, verbose = FALSE)
		suppressWarnings(inf$compute_estimate())
		wts = za_bb_weights(inf)
		calls = za_count_calls("glmmTMB", "glmmTMB")
		expect_true(is.finite(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
		fail = function(...) list(converged = FALSE, params = rep(NA_real_, 7L))
		local_mocked_bindings(fast_zero_augmented_poisson_cpp = fail, fast_zinb_cpp = fail, .package = "EDI")
		expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
		expect_identical(za_weighted_reason(inf), "zero_augmented_poisson_weighted_fit_failed")
		expect_identical(calls$n, 0L)
	})
}

test_that("InferenceCountHurdleNegBin Bayesian-bootstrap draw: native weighted fit, failure is nonestimable, never glmmTMB", {
	skip_if_not_installed("glmmTMB")
	des = za_count_design(22)
	inf = InferenceCountHurdleNegBin$new(des, verbose = FALSE)
	suppressWarnings(inf$compute_estimate())
	wts = za_bb_weights(inf)
	calls = za_count_calls("glmmTMB", "glmmTMB")
	expect_true(is.finite(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
	local_mocked_bindings(fast_hurdle_negbin_cpp = function(...) list(converged = FALSE, b = c(NA_real_, NA_real_)), .package = "EDI")
	expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
	expect_identical(za_weighted_reason(inf), "hurdle_negbin_weighted_fit_failed")
	expect_identical(calls$n, 0L)
})
