# v1.0.7-TODO-232: the KK CLMM classes (InferenceOrdinalKKCLMM and its Cauchit / Cloglog / Probit links) returned an
# NA estimate with no warning when the native fit failed or was rejected: the release cut saw it on up to 238 of 400
# Cauchit rows per label. Their non-estimable paths cached the reason with cache_nonestimable_estimate() alone.
# DECISION-v1.0.7-TODO-234 (a): an NA estimate warns on every public call. The paths now use
# edi_cache_nonestimable_estimate_and_warn(), and compute_estimate() re-warns a cached non-estimable NA.

kk_clmm_fixture = function(cls, n = 40L) {
	set.seed(5)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des = DesignFixedBinaryMatch$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = des$get_w()
	des$add_all_subject_responses(as.integer(cut(0.5 * w + 0.4 * X$x1 + rlogis(n), c(-Inf, -1, 0, 1, Inf))))
	get(cls)$new(des, verbose = FALSE)
}

warning_classes_of = function(expr) {
	classes = character(0)
	value = withCallingHandlers(expr, warning = function(w) {
		classes <<- c(classes, class(w)[1L])
		invokeRestart("muffleWarning")
	})
	list(value = value, classes = classes)
}

test_that("a failed native KK CLMM fit gives an NA estimate with a classed warning on every call, for every link", {
	for (cls in c("InferenceOrdinalKKCLMM", "InferenceOrdinalKKCLMMCauchit", "InferenceOrdinalKKCLMMCloglog", "InferenceOrdinalKKCLMMProbit")) {
		inf = kk_clmm_fixture(cls)
		testthat::local_mocked_bindings(fast_ordinal_clmm_cpp = function(...) stop("forced failure"), .package = "EDI")
		first = warning_classes_of(inf$compute_estimate())
		expect_true(is.na(as.numeric(first$value)), info = cls)
		expect_true("edi_nonestimable_estimate_warning" %in% first$classes, info = cls)
		expect_true(nzchar(inf$.__enclos_env__$private$cached_values$nonestimable_reason %||% ""), info = cls)
		second = warning_classes_of(inf$compute_estimate())
		expect_true(is.na(as.numeric(second$value)), info = cls)
		expect_identical(sum(second$classes == "edi_nonestimable_estimate_warning"), 1L, info = cls)
	}
})
