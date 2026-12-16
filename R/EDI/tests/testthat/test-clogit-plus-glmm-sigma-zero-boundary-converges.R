# DECISION-v1.1.0-TODO-325 follow-up: fast_clogit_plus_glmm_cpp() on matched data with no between-pair
# heterogeneity. The GLMM part's log sigma runs past the lower max_abs_log_sigma cap (sigma -> 0), where the
# fit is the plain logistic MLE. The boundary certification must clamp log sigma to the cap (hessian() is
# NaN beyond it) and pass one-based indices to make_fixed_param_spec(); before that fix the kernel threw
# inside the certification and InferencePropKKGLMM returned NA (joint_likelihood_failed_to_converge).

test_that("InferencePropKKGLMM converges at the sigma = 0 boundary to the logistic MLE", {
	des = suppressWarnings(unified_api_fixture_design("proportion", "kk14"))
	inf = InferencePropKKGLMM$new(des_obj = des)
	est = inf$compute_estimate()
	expect_true(is.finite(est))

	# no discordant pair (no response is exactly 0 or 1): every unit is a GLMM row, and at sigma = 0 the
	# likelihood is the logistic quasi-likelihood on the same design matrix (columns: intercept, treatment, ...)
	d = inf$.__enclos_env__$private$prepare_clogit_plus_glmm_data()
	skip_if(d$has_discordant || !d$has_concordant, "fixture no longer concordant-only")
	ref = stats::coef(stats::glm.fit(d$X_conc, d$y_conc, family = stats::quasibinomial()))[[2L]]
	expect_equal(as.numeric(est), ref, tolerance = 1e-6)
})

test_that("fast_clogit_plus_glmm_cpp certifies the clamped boundary fit with a finite SE", {
	des = suppressWarnings(unified_api_fixture_design("proportion", "kk14"))
	inf = InferencePropKKGLMM$new(des_obj = des)
	d = inf$.__enclos_env__$private$prepare_clogit_plus_glmm_data()
	skip_if(d$has_discordant || !d$has_concordant, "fixture no longer concordant-only")
	for (alg in c("lbfgs", "newton")) {
		fit = EDI:::fast_clogit_plus_glmm_cpp(X_disc_r = d$X_disc, y_disc_r = d$y_disc, X_conc_r = d$X_conc,
			y_conc_r = d$y_conc, group_conc_r = d$group_conc, has_discordant = FALSE, has_concordant = TRUE,
			estimate_only = FALSE, max_abs_log_sigma = 8, optimization_alg = alg)
		expect_true(isTRUE(fit$converged), info = alg)
		expect_true(is.finite(fit$neg_loglik), info = alg)
		p = length(fit$params)
		expect_gte(fit$params[p], -8, label = paste(alg, "log sigma"))
		expect_true(is.finite(fit$se_beta_T) && fit$se_beta_T > 0, info = alg)
	}
})
