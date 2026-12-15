# v1.1.0-TODO-321: the ordinal KK CLMM / KK GLMM Bayesian-bootstrap refits are EDI's native kernels with
# case weights. A failed native weighted fit is nonestimable (NA with a reason), and ordinal::clmm /
# ordinal::clm are never called in its place.
# A weighted refit runs inside run_isolated_weighted_refit(), which restores the unweighted caches
# afterwards, so the refit's nonestimable reason is read from last_weighted_refit.
weighted_refit_reason = function(inf) inf$.__enclos_env__$private$last_weighted_refit$nonestimable_reason

ordinal_kk_weighted_design = function(seed = 21L, n = 60L) {
	set.seed(seed)
	des = DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
	X = data.frame(x1 = stats::rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w = des$get_w()
	y = as.integer(cut(0.6 * w + 0.4 * X$x1 + stats::rlogis(n), c(-Inf, -0.8, 0.3, 1.2, Inf)))
	add_all_subject_responses_seq(des, y)
	des
}

ordinal_call_counter = function() {
	env = new.env()
	env$n = 0L
	if (requireNamespace("ordinal", quietly = TRUE)) {
		for (fn in c("clmm", "clm")) {
			suppressMessages(trace(fn, where = asNamespace("ordinal"),
				tracer = bquote(assign("n", get("n", envir = .(env)) + 1L, envir = .(env))), print = FALSE))
		}
		withr::defer(for (fn in c("clmm", "clm")) suppressMessages(untrace(fn, where = asNamespace("ordinal"))),
			envir = parent.frame())
	}
	env
}

ordinal_bb_weights = function(inf) {
	p = inf$.__enclos_env__$private
	draw = p$bayesian_bootstrap_sample_weights()
	p$current_bayesian_bootstrap_context = draw$context
	draw$subject_or_block_weights
}

test_that("KK CLMM weighted refit (all four links): native weighted kernel; failure is nonestimable, never ordinal", {
	des = ordinal_kk_weighted_design()
	calls = ordinal_call_counter()
	for (cls in c("InferenceOrdinalKKCLMM", "InferenceOrdinalKKCLMMProbit", "InferenceOrdinalKKCLMMCauchit",
			"InferenceOrdinalKKCLMMCloglog")) {
		inf = get(cls)$new(des, verbose = FALSE)
		suppressWarnings(inf$compute_estimate())
		wts = ordinal_bb_weights(inf)
		expect_true(is.finite(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)), info = cls)
		testthat::with_mocked_bindings(
			expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)), info = cls),
			fast_ordinal_clmm_cpp = function(...) stop("forced native failure"),
			.package = "EDI")
		expect_identical(weighted_refit_reason(inf), "kk_clmm_weighted_fit_failed", info = cls)
	}
	expect_identical(calls$n, 0L)
})

test_that("KK CLMM weighted refit: a non-converged native fit (after the Newton retry) is nonestimable", {
	des = ordinal_kk_weighted_design(seed = 22L)
	inf = InferenceOrdinalKKCLMM$new(des, verbose = FALSE)
	suppressWarnings(inf$compute_estimate())
	wts = ordinal_bb_weights(inf)
	calls = ordinal_call_counter()
	testthat::with_mocked_bindings(
		expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE))),
		fast_ordinal_clmm_cpp = function(...) list(alpha = c(0, 0, 0), b = c(0.1, 0.1), log_sigma = 0,
			converged = FALSE, gradient_norm = 1, neg_loglik = 1),
		.package = "EDI")
	expect_identical(weighted_refit_reason(inf), "kk_clmm_weighted_fit_failed")
	expect_identical(calls$n, 0L)
})

test_that("KK ordinal GLMM weighted refit: native weighted kernel; failure is nonestimable, never ordinal", {
	des = ordinal_kk_weighted_design(seed = 23L)
	inf = InferenceOrdinalKKGLMM$new(des, verbose = FALSE)
	suppressWarnings(inf$compute_estimate())
	wts = ordinal_bb_weights(inf)
	calls = ordinal_call_counter()
	seen_weights = NULL
	real = get("fast_ordinal_glmm_cpp", asNamespace("EDI"))
	est = testthat::with_mocked_bindings(
		inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE),
		fast_ordinal_glmm_cpp = function(..., weights = NULL) { seen_weights <<- weights; real(..., weights = weights) },
		.package = "EDI")
	expect_true(is.finite(est))
	expect_true(length(seen_weights) > 0L && all(seen_weights > 0))
	testthat::with_mocked_bindings(
		expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE))),
		fast_ordinal_glmm_cpp = function(...) list(converged = FALSE, b = NA_real_, hit_iteration_cap = FALSE,
			gradient_norm = NA_real_),
		.package = "EDI")
	expect_identical(weighted_refit_reason(inf), "kk_glmm_weighted_fit_failed")
	expect_identical(calls$n, 0L)
})

test_that("the ordinal link-name probe and its stats::integrate() oracle are gone from the package", {
	ns = asNamespace("EDI")
	for (nm in c("weighted_ordinal_random_intercept_fit", "ordinal_clmm_link_name", "ordinal_clmm_cloglog_link_probe",
			"warn_ordinal_clmm_link_unverified", "EDI_ORDINAL_CLMM_LINK_NAME_CACHE")) {
		expect_false(exists(nm, envir = ns, inherits = FALSE), info = nm)
	}
})
