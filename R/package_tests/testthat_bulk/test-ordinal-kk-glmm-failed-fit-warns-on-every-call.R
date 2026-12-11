# v1.0.7-TODO-194: InferenceOrdinalKKGLMM returned an NA estimate with no warning when its native fit failed
# (reason "kk_glmm_rcpp_failed"; seen on diamonds, KK21stepwise, ~.). The class cached the reason with
# cache_nonestimable_estimate() alone. DECISION-v1.0.7-TODO-234 (a): an NA estimate warns on every public call.
# The fit-failure paths now use edi_cache_nonestimable_estimate_and_warn(), and compute_estimate() re-warns a
# cached non-estimable NA (edi_warn_cached_nonestimable_estimate()).

kk_glmm_failed_fit_fixture = function(n = 40L) {
	set.seed(3)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des = DesignFixedBinaryMatch$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = des$get_w()
	des$add_all_subject_responses(as.integer(cut(0.5 * w + 0.4 * X$x1 + rlogis(n), c(-Inf, -1, 0, 1, Inf))))
	InferenceOrdinalKKGLMM$new(des, verbose = FALSE)
}

capture_warning_classes = function(expr) {
	classes = character(0)
	value = withCallingHandlers(expr, warning = function(w) {
		classes <<- c(classes, class(w)[1L])
		invokeRestart("muffleWarning")
	})
	list(value = value, classes = classes)
}

test_that("a failed native KK GLMM fit gives an NA estimate with a classed warning on every call", {
	inf = kk_glmm_failed_fit_fixture()
	testthat::local_mocked_bindings(
		fast_ordinal_glmm_cpp = function(...) list(converged = FALSE, hit_iteration_cap = TRUE, gradient_norm = 1),
		.package = "EDI"
	)
	first = capture_warning_classes(inf$compute_estimate())
	expect_true(is.na(as.numeric(first$value)))
	expect_identical(first$classes, "edi_nonestimable_estimate_warning")
	expect_identical(inf$.__enclos_env__$private$cached_values$nonestimable_reason, "kk_glmm_rcpp_failed")
	second = capture_warning_classes(inf$compute_estimate())
	expect_true(is.na(as.numeric(second$value)))
	expect_identical(second$classes, "edi_nonestimable_estimate_warning")
})

test_that("a successful KK GLMM fit does not warn", {
	inf = kk_glmm_failed_fit_fixture()
	res = capture_warning_classes(inf$compute_estimate())
	expect_true(is.finite(as.numeric(res$value)))
	expect_false("edi_nonestimable_estimate_warning" %in% res$classes)
})
