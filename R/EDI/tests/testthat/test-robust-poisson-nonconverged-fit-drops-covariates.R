# DECISION-v1.0.7-TODO-235 (owner ruling 2026-11-29, option (b) ending in (c)): when
# InferenceCountRobustPoisson's covariate-adjusted point fit does not converge, it is refit
# through the hardened column drop its bootstrap refit uses (covariates dropped one at a time,
# last first, down to the treatment-only fit; intercept and treatment never dropped). The
# estimate, Wald, randomization and bootstrap paths then use that one reduced design, and
# every public call warns which covariates were dropped (silent inside resampling).

rp_drop_design = function(Z, y) {
	n = nrow(Z)
	des = DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	des$add_all_subjects_to_experiment(as.data.frame(Z))
	des$assign_w_to_all_subjects(w_precomputed = rep(c(0, 1), length.out = n))
	des$add_all_subject_responses(ys = y)
	des
}

# 30 subjects, 3 events; the Poisson fit with x1..x4 does not converge (coefficients in the
# thousands), with x1..x3 it stops on the separation boundary, with x1, x2 it is fine.
rp_partial_Z = matrix(c(0.06, -0.05, -1.48, -1.39, 0.17, 1.12, -1.02, 0.49, 0.17, 0,
	1.12, 0.01, -2.51, -0.09, -0.26, 1.85, 1.72, 1.05, 0.51, -1.91,
	-1.6, 0.92, -0.27, -0.75, -1.11, 0.8, 2.02, -1.13, -0.4, -0.95,
	1.21, 0.04, -1.8, 0.42, 0.17, 0.24, 0.04, -0.46, 0.13, 0.4, 1.16,
	0.27, -1.13, 1.51, 0.07, -1.51, -1.54, -0.86, 0.15, -2.41, -1.01,
	0.54, -0.83, 1.21, -1.42, -1.43, -0.18, -0.57, 0.1, 0.43, -0.72,
	-0.53, -0.59, -0.57, 0.22, -1.38, -0.08, -0.51, -0.2, -1.97,
	-0.1, -0.13, 0.55, 0.8, 2.58, -1.07, -0.68, -0.02, -0.56, 1.11,
	-0.28, 1.06, -0.36, 1.8, -0.46, -0.7, 0.09, 0.72, -1.38, -0.02,
	-0.64, -1.09, -0.41, 1.61, 0.54, -0.04, -1.22, -2.28, -0.44,
	1.17, 0.11, -0.6, 0.62, 0.02, -0.67, -1.2, -0.55, 0.26, 0.62,
	1.52, 1.3, -0.35, -1.21, 0.38, 0.34, -1.42, -0.07, -0.71, 1.24,
	1.1), 30, 4, dimnames = list(NULL, paste0("x", 1:4)))
rp_partial_y = c(0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0,
	0, 0, 0, 0, 0, 0, 0, 0, 1, 0)

# 30 subjects, 2 events; the fit with z1..z3 does not converge and every fit with a covariate
# left is unusable or on the boundary, so only the treatment-only fit is reached.
rp_tonly_Z = matrix(c(-0.51, 0.44, 0.89, 0.34, 1.02, 1.19, -0.37, -0.47, -1.58, -0.06,
	0.48, -0.32, -2.62, -0.65, 0.9, -0.64, 2.5, 0.1, 0.53, -0.91,
	0.76, 0.65, -1.7, 0.84, -1.37, -0.12, -0.93, -0.83, -0.2, -0.15,
	1.21, -2.3, -1.76, 0.87, 1.02, 0.38, -2.44, -0.89, -0.18, -0.8,
	0.36, -0.75, -0.13, -0.76, -0.24, 1.19, -0.44, 1.17, 0.05, -1.57,
	-2.34, -0.66, -0.19, -0.79, -2.36, -0.74, -0.72, -1.08, 1.98,
	-1.08, 0.16, 0.73, 0.66, -0.69, 0.14, 0.74, -0.55, -0.68, -0.62,
	1.15, -1.58, 1.79, 0.28, -0.19, 0.78, 1.59, 0.75, -0.93, -1.52,
	-0.4, 0.42, -1.58, 0.61, 0.44, -1.27, -0.88, -0.9, -0.18, 0.03,
	-0.59), 30, 3, dimnames = list(NULL, paste0("z", 1:3)))
rp_tonly_y = c(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0,
	0, 0, 0, 0, 0, 0, 0, 1, 0, 0)

rp_drop_warnings = function(expr) {
	ws = list()
	val = withCallingHandlers(expr, warning = function(cnd) {
		if (inherits(cnd, "edi_covariate_dropped_warning")) ws[[length(ws) + 1L]] <<- cnd
		invokeRestart("muffleWarning")
	})
	list(value = val, warnings = ws)
}

test_that("a non-converged covariate fit drops covariates until it converges and equals the direct reduced fit", {
	y = rp_partial_y
	w = rep(c(0, 1), length.out = 30L)
	full = fast_poisson_regression_cpp(X = cbind(1, w, rp_partial_Z), y = y, estimate_only = FALSE)
	expect_false(isTRUE(full$converged))
	inf = InferenceCountRobustPoisson$new(rp_drop_design(rp_partial_Z, y), verbose = FALSE)
	r = rp_drop_warnings(inf$compute_estimate())
	reduced = stats::glm.fit(cbind(1, w, rp_partial_Z[, c("x1", "x2")]), y, family = stats::poisson())
	expect_true(is.finite(r$value))
	expect_equal(r$value, unname(reduced$coefficients[2L]), tolerance = 1e-6)
	expect_length(r$warnings, 1L)
	expect_identical(r$warnings[[1L]]$dropped, c("x3", "x4"))
	expect_identical(r$warnings[[1L]]$reason, "full_fit_unusable")
	expect_match(conditionMessage(r$warnings[[1L]]), "x3, x4")
	# every later public call says so again, once per call
	for (call in list(function() inf$compute_estimate(), function() edi_result_strip(inf$compute_ci(procedure = edi_wald())),
			function() edi_result_strip(inf$compute_pval(procedure = edi_wald())))) {
		expect_length(rp_drop_warnings(call())$warnings, 1L)
	}
	# the randomization statistic and the bootstrap workers use the same reduced design
	priv = inf$.__enclos_env__$private
	expect_identical(priv$point_fit_cols, c("(Intercept)", "treatment", "x1", "x2"))
	expect_equal(suppressWarnings(priv$compute_treatment_estimate_during_randomization_inference()), r$value, tolerance = 1e-6)
	worker = inf$duplicate()
	expect_equal(suppressWarnings(worker$compute_estimate()), r$value, tolerance = 1e-6)
	inf$num_cores = 1L
	inf$set_seed(1)
	rp = rp_drop_warnings(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 49, statistic = "estimate"), control = edi_control(show_progress = FALSE))))
	expect_true(is.finite(rp$value))
	expect_length(rp$warnings, 1L)
})

test_that("when no covariate subset converges the fit ends at the treatment-only model", {
	y = rp_tonly_y
	w = rep(c(0, 1), length.out = 30L)
	inf = InferenceCountRobustPoisson$new(rp_drop_design(rp_tonly_Z, y), verbose = FALSE)
	r = rp_drop_warnings(inf$compute_estimate())
	tonly = stats::glm.fit(cbind(1, w), y, family = stats::poisson())
	expect_true(is.finite(r$value))
	expect_equal(r$value, unname(tonly$coefficients[2L]), tolerance = 1e-6)
	expect_identical(inf$.__enclos_env__$private$point_fit_cols, c("(Intercept)", "treatment"))
	expect_length(r$warnings, 1L)
	expect_identical(r$warnings[[1L]]$reason, "treatment_only_fallback")
	expect_identical(r$warnings[[1L]]$dropped, c("z1", "z2", "z3"))
})

test_that("the drop warning is silent inside resampling and a converged fit is untouched", {
	inf = InferenceCountRobustPoisson$new(rp_drop_design(rp_partial_Z, rp_partial_y), verbose = FALSE)
	suppressWarnings(inf$compute_estimate())
	inf$.__enclos_env__$private$active_resampling_operation = "non_param_boot"
	expect_length(rp_drop_warnings(inf$compute_estimate())$warnings, 0L)

	set.seed(11)
	n = 40L
	Z = cbind(x1 = rnorm(n), x2 = rnorm(n))
	w = rep(c(0, 1), length.out = n)
	y = rpois(n, exp(0.5 + 0.3 * w + 0.2 * Z[, 1]))
	inf = InferenceCountRobustPoisson$new(rp_drop_design(Z, y), verbose = FALSE)
	r = rp_drop_warnings(inf$compute_estimate())
	expect_length(r$warnings, 0L)
	expect_null(inf$.__enclos_env__$private$point_fit_cols)
	expect_equal(r$value, unname(stats::glm.fit(cbind(1, w, Z), y, family = stats::poisson())$coefficients[2L]), tolerance = 1e-6)
})
