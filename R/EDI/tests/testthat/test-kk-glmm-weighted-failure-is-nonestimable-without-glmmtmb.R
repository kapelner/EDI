# v1.1.0-TODO-321: the KK GLMM Bayesian-bootstrap (weighted) refits are native only. A failed native weighted fit
# is nonestimable with a reason; glmmTMB is never called in its place (KK hurdle-Poisson IVWC matched pairs,
# KK Poisson GLMM, KK linear mixed model).
# A weighted refit runs inside run_isolated_weighted_refit(), which restores the unweighted caches
# afterwards, so the refit's nonestimable reason is read from last_weighted_refit.
weighted_refit_reason = function(inf) inf$.__enclos_env__$private$last_weighted_refit$nonestimable_reason

count_glmmtmb_calls = function() {
	env = new.env()
	env$n = 0L
	suppressMessages(trace("glmmTMB", where = asNamespace("glmmTMB"), print = FALSE,
		tracer = bquote(assign("n", get("n", envir = .(env)) + 1L, envir = .(env)))))
	withr::defer(suppressMessages(untrace("glmmTMB", where = asNamespace("glmmTMB"))), envir = parent.frame())
	env
}

kk_glmm_fixture = function(rt, seed, n = 40L) {
	set.seed(seed)
	des = DesignSeqOneByOneKK14$new(n = n, response_type = rt, verbose = FALSE)
	X = data.frame(x1 = stats::rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w = des$get_w()
	y = if (rt == "count") stats::rpois(n, exp(0.5 + 0.3 * w + 0.3 * X$x1)) else 0.5 * w + X$x1 + stats::rnorm(n)
	add_all_subject_responses_seq(des, y)
	des
}

kk_glmm_bb_draw = function(inf) {
	p = inf$.__enclos_env__$private
	draw = p$bayesian_bootstrap_sample_weights()
	p$current_bayesian_bootstrap_context = draw$context
	draw$subject_or_block_weights
}

test_that("KK hurdle-Poisson IVWC: the weighted matched-pair fit is the native kernel; failure is nonestimable, never glmmTMB", {
	skip_if_not_installed("glmmTMB")
	des = kk_glmm_fixture("count", 21L, n = 60L)
	inf = InferenceCountKKHurdlePoissonIVWC$new(des, verbose = FALSE)
	suppressWarnings(inf$compute_estimate())
	set.seed(1)
	wts = kk_glmm_bb_draw(inf)
	calls = count_glmmtmb_calls()
	seen_weights = FALSE
	real = get("fast_hurdle_poisson_glmm_cpp", asNamespace("EDI"))
	est = testthat::with_mocked_bindings(
		inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE),
		fast_hurdle_poisson_glmm_cpp = function(..., row_weights = NULL) { seen_weights <<- !is.null(row_weights); real(..., row_weights = row_weights) },
		.package = "EDI")
	expect_true(is.finite(est))
	expect_true(seen_weights)
	# Both components fail: nonestimable with the matched component's reason.
	local_mocked_bindings(
		fast_hurdle_poisson_glmm_cpp = function(...) list(converged = FALSE, b = c(NA_real_, NA_real_)),
		fast_poisson_regression_weighted_cpp = function(...) stop("forced failure"),
		.package = "EDI")
	expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
	expect_identical(weighted_refit_reason(inf), "kk_glmm_fit_failed")
	expect_identical(calls$n, 0L)
})

test_that("KK Poisson GLMM: a failed native weighted fit is nonestimable, never glmmTMB", {
	skip_if_not_installed("glmmTMB")
	des = kk_glmm_fixture("count", 22L)
	inf = InferenceCountKKGLMM$new(des, verbose = FALSE)
	suppressWarnings(inf$compute_estimate())
	set.seed(2)
	wts = kk_glmm_bb_draw(inf)
	calls = count_glmmtmb_calls()
	expect_true(is.finite(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
	local_mocked_bindings(fast_poisson_glmm_cpp = function(...) list(converged = FALSE, b = c(NA_real_, NA_real_)), .package = "EDI")
	expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
	expect_identical(weighted_refit_reason(inf), "kk_poisson_glmm_weighted_fit_failed")
	expect_identical(calls$n, 0L)
})

test_that("KK linear mixed model: a failed native weighted fit is nonestimable, never glmmTMB", {
	skip_if_not_installed("glmmTMB")
	des = kk_glmm_fixture("continuous", 23L)
	inf = InferenceContinKKGLMM$new(des, verbose = FALSE)
	suppressWarnings(inf$compute_estimate())
	set.seed(3)
	wts = kk_glmm_bb_draw(inf)
	calls = count_glmmtmb_calls()
	expect_true(is.finite(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
	local_mocked_bindings(fast_gaussian_lmm_cpp = function(...) list(converged = FALSE, b = NA_real_),
		fast_gaussian_lmm_gls_cpp = function(...) stop("forced failure"), .package = "EDI")
	expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
	expect_identical(weighted_refit_reason(inf), "kk_lmm_weighted_fit_failed")
	expect_identical(calls$n, 0L)
})

test_that("KK hurdle-Poisson IVWC matched pairs: a fit stalled at the zero-variance boundary is refit with the variance held there", {
	des = kk_glmm_fixture("count", 24L)
	inf = InferenceCountKKHurdlePoissonIVWC$new(des, verbose = FALSE)
	p = inf$.__enclos_env__$private
	X = cbind(1, w = c(0, 1, 0, 1, 1, 0))
	calls = list()
	local_mocked_bindings(fast_hurdle_poisson_glmm_cpp = function(...) {
		a = list(...)
		calls[[length(calls) + 1L]] <<- a
		if (is.null(a$fixed_idx)) {
			list(converged = FALSE, variance_boundary_hit = TRUE, log_sigma = -5.0001, params = c(0.2, 0.4, -5.0001), b = c(0.2, 0.4), ssq_b_T = NaN)
		} else {
			list(converged = TRUE, variance_boundary_hit = TRUE, log_sigma = a$fixed_values, params = c(0.2, 0.41, a$fixed_values), b = c(0.2, 0.41), ssq_b_T = 0.09)
		}
	}, edi_check_count_kernel_inputs = function(...) invisible(NULL), .package = "EDI")
	res = p$fit_hurdle_for_matched_pairs_rcpp(X, c(1, 2, 3, 1, 2, 4), c(1, 1, 2, 2, 3, 3), 2L, weights = rep(1, 6))
	expect_length(calls, 2L)
	expect_identical(calls[[2L]]$fixed_idx, 3L)
	expect_equal(calls[[2L]]$fixed_values, -5.0001)
	expect_equal(res$beta_hat, 0.41)
	expect_equal(res$se, 0.3)
	# A non-converged fit away from the boundary is not refit: NA.
	calls = list()
	local_mocked_bindings(fast_hurdle_poisson_glmm_cpp = function(...) { calls[[length(calls) + 1L]] <<- list(...);
		list(converged = FALSE, variance_boundary_hit = FALSE, log_sigma = -1, params = c(0.2, 0.4, -1), b = c(0.2, 0.4)) },
		edi_check_count_kernel_inputs = function(...) invisible(NULL), .package = "EDI")
	res = p$fit_hurdle_for_matched_pairs_rcpp(X, c(1, 2, 3, 1, 2, 4), c(1, 1, 2, 2, 3, 3), 2L)
	expect_length(calls, 1L)
	expect_true(is.na(res$beta_hat))
})
