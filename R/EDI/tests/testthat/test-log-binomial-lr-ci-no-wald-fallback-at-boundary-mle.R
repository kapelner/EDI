# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md TODO-26; DECISION-v1.0.6-TODO-371 / DECISION-v1.0.7-TODO-7b)
# DECISION-v1.0.7-TODO-7a (b) (v1.0.7-TODO-7 part (b)): on InferenceIncidLogBinomial the likelihood-ratio CI root
# search keeps its Wald seeds, but when the inversion fails on a boundary-MLE fit (some linear predictor within
# 1e-8 + 1e-6 of 0, edi_binomial_mle_n_on_boundary(), the rule of the class's Wald NA and of
# DECISION-v1.1.0-TODO-294l) the LR interval is NA with reason "lik_ratio_ci_inversion_failed_at_boundary_mle"
# (procedure_failure_reason[["lik_ratio"]]) and a classed warning pointing to the parametric-bootstrap LR, instead
# of the warned Wald fallback (the Wald interval is NA there itself). Interior fits keep the warned Wald fallback.
# In the null study the fallback happened in 64/321 boundary fits at n = 50; here the failure is forced by a
# likelihood specification whose null refit always fails.

lrb_boundary_design = function(seed = 20261022L, n = 120L) {
	set.seed(seed)
	X = data.frame(x1 = stats::rnorm(n), x2 = stats::rnorm(n), x3 = stats::rnorm(n), x4 = stats::rnorm(n))
	X = as.data.frame(scale(X) / ncol(X))
	des = DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = des$get_w()
	eta = stats::qlogis(0.35) + 2 * X$x1 - 1.5 * X$x2 + X$x3 + 0.3 * w + stats::rnorm(n, 0, 0.5)
	des$add_all_subject_responses(stats::rbinom(n, 1, stats::plogis(eta)))
	des
}

lrb_interior_design = function() {
	set.seed(11L)
	n = 200L
	X = data.frame(x1 = stats::rnorm(n))
	des = DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(stats::rbinom(n, 1, exp(-1.5 + 0.2 * X$x1)))
	des
}

# The object's likelihood specification with a null refit that always fails, so the LR root search cannot invert.
lrb_break_null_refit = function(inf) {
	priv = inf$.__enclos_env__$private
	orig = priv$get_likelihood_test_spec
	broken = function() {
		spec = orig()
		if (!is.null(spec)) spec$fit_null = function(delta, start = NULL) NULL
		spec
	}
	unlockBinding("get_likelihood_test_spec", priv)
	assign("get_likelihood_test_spec", broken, envir = priv)
	lockBinding("get_likelihood_test_spec", priv)
	invisible(priv)
}

lrb_collect = function(expr) {
	cls = character(); msg = character()
	value = withCallingHandlers(force(expr), warning = function(w) {
		cls <<- c(cls, class(w)[1L]); msg <<- c(msg, conditionMessage(w))
		invokeRestart("muffleWarning")
	})
	list(value = value, classes = cls, messages = msg)
}

test_that("boundary MLE: a failed LR inversion gives NA with a reason, not the Wald fallback", {
	skip_on_cran()
	inf = InferenceIncidLogBinomial$new(lrb_boundary_design(), model_formula = ~ ., verbose = FALSE)
	inf$num_cores = 1L
	est = suppressWarnings(inf$compute_estimate())
	priv = inf$.__enclos_env__$private
	expect_gte(priv$cached_values$logbin_mle_n_on_boundary, 1L)
	lrb_break_null_refit(inf)
	got = lrb_collect(edi_result_strip(inf$compute_ci(procedure = edi_asymp(test = "lik_ratio"))))
	expect_identical(unname(got$value), c(NA_real_, NA_real_))
	expect_false("edi_lik_ci_wald_fallback" %in% got$classes)
	expect_true("edi_lik_ci_wald_fallback_withheld" %in% got$classes)
	expect_true(any(grepl("edi_param_bootstrap()", got$messages, fixed = TRUE)))
	expect_identical(priv$cached_values$procedure_failure_reason[["lik_ratio"]], "lik_ratio_ci_inversion_failed_at_boundary_mle")
	expect_false("lik_ratio" %in% names(priv$cached_values$ci_fallback_reason))
	# the estimate and the Wald state are untouched
	expect_identical(inf$compute_estimate(), est)
	expect_false(inf$is_nonestimable())
	cond = tryCatch(edi_result_strip(inf$compute_ci(alpha = 0.1, procedure = edi_asymp(test = "lik_ratio"))),
		edi_lik_ci_wald_fallback_withheld = function(w) w)
	if (inherits(cond, "condition")) {
		expect_identical(cond$testing_type, "lik_ratio")
		expect_identical(cond$substitute, "param_bootstrap")
		expect_gte(cond$n_on_boundary, 1L)
	}
})

test_that("boundary MLE: a successful LR inversion is unchanged (a real LR interval)", {
	skip_on_cran()
	inf = InferenceIncidLogBinomial$new(lrb_boundary_design(), model_formula = ~ ., verbose = FALSE)
	inf$num_cores = 1L
	got = lrb_collect(edi_result_strip(inf$compute_ci(procedure = edi_asymp(test = "lik_ratio"))))
	expect_true(all(is.finite(got$value)))
	expect_false("edi_lik_ci_wald_fallback_withheld" %in% got$classes)
	expect_null(inf$.__enclos_env__$private$cached_values$procedure_failure_reason[["lik_ratio"]])
})

test_that("interior MLE: a failed LR inversion still returns the warned Wald fallback", {
	skip_on_cran()
	inf = InferenceIncidLogBinomial$new(lrb_interior_design(), model_formula = ~ ., verbose = FALSE)
	inf$num_cores = 1L
	suppressWarnings(inf$compute_estimate())
	priv = inf$.__enclos_env__$private
	expect_identical(priv$cached_values$logbin_mle_n_on_boundary, 0L)
	# the fallback is the class's own Wald interval (the default edi_wald() is HC2 since
	# hc_sandwich_standard_errors_all_classes.md TODO-10)
	wald = as.numeric(edi_result_strip(inf$compute_ci(procedure = edi_wald(se = "class_default"))))
	lrb_break_null_refit(inf)
	got = lrb_collect(edi_result_strip(inf$compute_ci(procedure = edi_asymp(test = "lik_ratio"))))
	expect_true(all(is.finite(got$value)))
	expect_true("edi_lik_ci_wald_fallback" %in% got$classes)
	expect_false("edi_lik_ci_wald_fallback_withheld" %in% got$classes)
	expect_equal(as.numeric(got$value), wald, tolerance = 1e-6)
	expect_true("lik_ratio" %in% names(priv$cached_values$ci_fallback_reason))
})

# DECISION-v1.1.0-TODO-294s: the rule covers every inverted likelihood interval, not only the LR one. A test whose
# own p-value is unavailable at the estimate is NA by the earlier "test unavailable" rule; either way no Wald
# interval comes back under the likelihood label at a boundary MLE.
test_that("boundary MLE: score and gradient intervals never return the Wald fallback either", {
	skip_on_cran()
	for (tt in c("score", "gradient")) {
		inf = InferenceIncidLogBinomial$new(lrb_boundary_design(), model_formula = ~ ., verbose = FALSE)
		inf$num_cores = 1L
		suppressWarnings(inf$compute_estimate())
		priv = inf$.__enclos_env__$private
		expect_gte(priv$cached_values$logbin_mle_n_on_boundary, 1L)
		lrb_break_null_refit(inf)
		got = lrb_collect(tryCatch(edi_result_strip(inf$compute_ci(procedure = edi_asymp(test = tt))),
			error = function(e) e))
		if (inherits(got$value, "error")) next # the test is not offered on this class: nothing to fall back from
		expect_identical(unname(as.numeric(got$value)), c(NA_real_, NA_real_), info = tt)
		expect_false("edi_lik_ci_wald_fallback" %in% got$classes, info = tt)
		expect_false(tt %in% names(priv$cached_values$ci_fallback_reason), info = tt)
	}
})

test_that("the withheld-fallback hook fires for every likelihood test label at a boundary MLE, not for Wald", {
	skip_on_cran()
	inf = InferenceIncidLogBinomial$new(lrb_boundary_design(), model_formula = ~ ., verbose = FALSE)
	inf$num_cores = 1L
	suppressWarnings(inf$compute_estimate())
	priv = inf$.__enclos_env__$private
	for (tt in c("score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx", "lik_ratio_bartlett_exact")) {
		w = NULL
		res = withCallingHandlers(priv$inverted_ci_wald_fallback_withheld(tt, "the root search returned no finite bounds"),
			edi_lik_ci_wald_fallback_withheld = function(c) { w <<- c; invokeRestart("muffleWarning") })
		expect_true(res, info = tt)
		expect_identical(priv$cached_values$procedure_failure_reason[[tt]], paste0(tt, "_ci_inversion_failed_at_boundary_mle"), info = tt)
		expect_true(!is.null(w) && identical(w$testing_type, tt), info = tt)
	}
	expect_false(priv$inverted_ci_wald_fallback_withheld("wald", "x"))
	inf2 = InferenceIncidLogBinomial$new(lrb_interior_design(), model_formula = ~ ., verbose = FALSE)
	suppressWarnings(inf2$compute_estimate())
	expect_false(inf2$.__enclos_env__$private$inverted_ci_wald_fallback_withheld("score", "x"))
})
