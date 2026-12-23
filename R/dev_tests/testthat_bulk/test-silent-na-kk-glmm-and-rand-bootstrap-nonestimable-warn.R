# v1.0.7-TODO-230 (silent NAs the comprehensive NA gate found once the digest recorded warning status), two of its
# sources, both against DECISION-v1.0.7-TODO-234 (a) (an NA result warns on every public call):
#  - InferenceContinKKGLMM: a failed fit (reason "kk_glmm_fit_failed") cached the NA estimate with no warning, and
#    every procedure built on it (score / LR / gradient CIs, bootstrap p-values) was NA silently too.
#  - compute_pval(procedure = edi_rand_bootstrap()) returned NA silently when the fit was non-estimable or the observed
#    statistic was not finite (seen on InferenceCountHurdlePoisson, abalone).

capture_warning_classes = function(expr) {
	classes = character(0)
	value = withCallingHandlers(expr, warning = function(w) {
		classes <<- c(classes, class(w))
		invokeRestart("muffleWarning")
	})
	list(value = value, classes = unique(classes))
}

test_that("InferenceContinKKGLMM: a failed fit's NA estimate warns on every call, and so do procedures built on it", {
	set.seed(2)
	n = 40L
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des = DesignFixedBinaryMatch$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(0.3 * des$get_w() + X$x1 + rnorm(n))
	inf = InferenceContinKKGLMM$new(des, verbose = FALSE)
	testthat::local_mocked_bindings(fast_gaussian_lmm_cpp = function(...) stop("forced failure"), .package = "EDI")
	for (k in 1:2) {
		res = capture_warning_classes(inf$compute_estimate())
		expect_true(is.na(as.numeric(res$value)))
		expect_true("edi_nonestimable_estimate_warning" %in% res$classes, info = paste("call", k))
	}
	expect_identical(inf$.__enclos_env__$private$cached_values$nonestimable_reason, "kk_glmm_fit_failed")
})

test_that("an inverted likelihood CI with no usable Wald fallback warns instead of returning a silent NA", {
	inf = InferenceContinOLS$new({
		set.seed(1)
		d = DesignFixedBernoulli$new(n = 30L, response_type = "continuous", verbose = FALSE)
		d$add_all_subjects_to_experiment(data.frame(x1 = rnorm(30)))
		d$assign_w_to_all_subjects()
		d$add_all_subject_responses(rnorm(30))
		d
	}, verbose = FALSE)
	inf$compute_estimate()
	priv = inf$.__enclos_env__$private
	# the root search found nothing and the Wald interval is not usable either
	res = capture_warning_classes(priv$finalize_inverted_ci(c(NA_real_, NA_real_), 0.05, est = 0.1,
		wald_ci = c(NA_real_, NA_real_), unavailable_reason = "lik_ratio_confidence_interval_unavailable",
		testing_type = "lik_ratio"))
	expect_true(all(is.na(res$value)))
	expect_true("edi_procedure_na_warning" %in% res$classes)
})

test_that("a randomization-bootstrap p-value on a non-estimable fit warns instead of returning a silent NA", {
	set.seed(4)
	n = 60L
	X = data.frame(x1 = rnorm(n))
	des = DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	# every positive count is 1: the hurdle count-part MLE is not finite (v1.0.6-TODO-140)
	des$add_all_subject_responses(rbinom(n, 1, 0.3))
	inf = suppressWarnings(InferenceCountHurdlePoisson$new(des, model_formula = ~ 1, verbose = FALSE))
	inf$num_cores = 1L
	inf$set_seed(1)
	for (ty in c("percentile", "studentized")) {
		res = capture_warning_classes(inf$compute_pval(procedure = edi_rand_bootstrap(B = 49L, type = ty),
			control = edi_control(show_progress = FALSE)))
		expect_true(is.na(as.numeric(res$value)), info = ty)
		expect_true("edi_procedure_na_warning" %in% res$classes, info = ty)
	}
})
