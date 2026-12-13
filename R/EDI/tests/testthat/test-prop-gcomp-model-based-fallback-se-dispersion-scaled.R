# edi_wald(se = "class_default") pins the class's own Wald SE here: since hc_sandwich_standard_errors_all_classes.md TODO-10 the default
# edi_wald() is the ruled robust type (HC2 / CR2) on the tier-1 / tier-2 classes (DECISION-v1.1.0-TODO-294).
# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md TODO-26; DECISION-v1.0.6-TODO-371 / DECISION-v1.0.7-TODO-7b)
# DECISION-v1.0.6-TODO-371, covered by DECISION-v1.1.0-TODO-294k (v1.0.7-TODO-155): InferencePropGCompMeanDiff's own
# model-based variance fallbacks ("model_based", "model_based_fd", "model_based_strong_clip",
# "model_based_fd_strong_clip" in variance_fallback_methods) scale the working fractional-logit fit's inverse
# information by the Pearson dispersion phi_hat that the C++ post-fit returns (sandwich_parts$dispersion), the same
# phi_hat edi_wald(se = "classical") uses, so the class's two model-based SEs agree (quasi-binomial delta method).
# Before, the fallback used the unscaled Bernoulli information: about 2.7x to 3.5x the sandwich SE on these
# fixtures (2.5x on the v1.0.7-TODO-155 docs-scenarios repro). The default robust-first cascade is unchanged.

pgc_mb_new = function(des, methods = NULL) {
	suppressWarnings(if (is.null(methods)) InferencePropGCompMeanDiff$new(des, verbose = FALSE) else
		InferencePropGCompMeanDiff$new(des, variance_fallback_methods = methods, verbose = FALSE))
}

pgc_mb_quasi_reference = function(design) {
	d = rse_glm_data(design)
	f = rse_glm_formula("InferencePropGCompMeanDiff", design)
	fit = suppressWarnings(stats::glm(f, data = d, family = stats::quasibinomial(), control = stats::glm.control(epsilon = 1e-14, maxit = 500)))
	X = stats::model.matrix(fit); b = stats::coef(fit)
	X1 = X; X1[, "w"] = 1; X0 = X; X0[, "w"] = 0
	p1 = stats::plogis(as.numeric(X1 %*% b)); p0 = stats::plogis(as.numeric(X0 %*% b))
	g = colMeans(X1 * (p1 * (1 - p1))) - colMeans(X0 * (p0 * (1 - p0)))
	list(se = sqrt(as.numeric(crossprod(g, stats::vcov(fit) %*% g))), vcov = stats::vcov(fit), fit = fit)
}

test_that("the \"model_based\" fallback SE equals edi_wald(se = \"classical\") and the quasi-binomial delta method", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	skip_without_gcomp_dispersion()
	for (dk in c("unit", "cluster", "pair")) {
		des = rse_glm_design("InferencePropGCompMeanDiff", dk)
		inf = pgc_mb_new(des, "model_based")
		s_own = as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = "class_default"))))
		s_classical = as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = "classical"))))
		expect_equal(s_own, s_classical, tolerance = 1e-10, info = dk)
		ref = pgc_mb_quasi_reference(dk)
		expect_equal(s_own, ref$se, tolerance = 1e-7, info = dk)
		# the coefficient covariance it reports is vcov(glm(quasibinomial)) too
		full_vcov = inf$.__enclos_env__$private$cached_values$full_vcov
		expect_equal(unname(full_vcov), unname(ref$vcov), tolerance = 1e-6, info = dk)
	}
})

test_that("every model-based variant is dispersion-scaled with the same phi_hat", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	skip_without_gcomp_dispersion()
	des = rse_glm_design("InferencePropGCompMeanDiff", "unit")
	s_classical = as.numeric(suppressWarnings(pgc_mb_new(des, "model_based")$compute_se(procedure = edi_wald(se = "classical"))))
	# interior fixture: the strong clip (1e-4) is inactive, so the analytic strong-clip variant is the same number
	expect_equal(as.numeric(suppressWarnings(pgc_mb_new(des, "model_based_strong_clip")$compute_se(procedure = edi_wald(se = "class_default")))), s_classical, tolerance = 1e-10)
	# finite-difference gradients: central differences, error O(eps^(2/3))
	expect_equal(as.numeric(suppressWarnings(pgc_mb_new(des, "model_based_fd")$compute_se(procedure = edi_wald(se = "class_default")))), s_classical, tolerance = 1e-6)
	expect_equal(as.numeric(suppressWarnings(pgc_mb_new(des, "model_based_fd_strong_clip")$compute_se(procedure = edi_wald(se = "class_default")))), s_classical, tolerance = 1e-6)
})

test_that("the model-based fallback is no longer a multiple of the sandwich SE (v1.0.7-TODO-155)", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	skip_without_gcomp_dispersion()
	for (dk in c("unit", "cluster", "pair")) {
		des = rse_glm_design("InferencePropGCompMeanDiff", dk)
		s_mb = as.numeric(suppressWarnings(pgc_mb_new(des, "model_based")$compute_se(procedure = edi_wald(se = "class_default"))))
		s_rob = as.numeric(suppressWarnings(pgc_mb_new(des)$compute_se(procedure = edi_wald(se = "class_default"))))
		# unscaled it was 2.7x to 3.5x the sandwich SE here
		expect_lt(abs(log(s_mb / s_rob)), log(1.25), label = paste(dk, "model-based / sandwich SE ratio"))
	}
})

test_that("the default robust-first cascade is unchanged: its SE is the HC0 delta-method SE", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	skip_if_not_installed("sandwich")
	for (dk in c("unit", "cluster", "pair")) {
		des = rse_glm_design("InferencePropGCompMeanDiff", dk)
		inf = pgc_mb_new(des)
		ref = pgc_mb_quasi_reference(dk)
		X = stats::model.matrix(ref$fit); b = stats::coef(ref$fit)
		X1 = X; X1[, "w"] = 1; X0 = X; X0[, "w"] = 0
		p1 = stats::plogis(as.numeric(X1 %*% b)); p0 = stats::plogis(as.numeric(X0 %*% b))
		g = colMeans(X1 * (p1 * (1 - p1))) - colMeans(X0 * (p0 * (1 - p0)))
		expect_equal(as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = "class_default")))),
			sqrt(as.numeric(crossprod(g, sandwich::sandwich(ref$fit) %*% g))), tolerance = 1e-7, info = dk)
	}
})

test_that("without phi_hat from the post-fit the model-based variants are skipped, not unscaled", {
	skip_on_cran()
	des = rse_glm_design("InferencePropGCompMeanDiff", "unit")
	inf = pgc_mb_new(des, c("model_based", "model_based_fd", "model_based_strong_clip", "model_based_fd_strong_clip"))
	suppressWarnings(inf$compute_estimate())
	priv = inf$.__enclos_env__$private
	X = priv$build_named_design_matrix()
	fit = priv$fit_fractional_logit_with_sandwich(X, estimate_only = FALSE)
	comps = priv$compute_standardized_effect_components(fit$X, fit$coefficients, fit$j_treat)
	res = priv$resolve_effect_variance(fit$X, fit$coefficients, fit$j_treat, fit$vcov, comps, dispersion = NULL)
	expect_identical(res$method, "failed")
	expect_true(is.na(res$var_md))
	phi = fit$post_fit$sandwich_parts$dispersion
	skip_if(is.null(phi), "the installed EDI's post-fit does not return the dispersion")
	res_phi = priv$resolve_effect_variance(fit$X, fit$coefficients, fit$j_treat, fit$vcov, comps, dispersion = phi)
	res_one = priv$resolve_effect_variance(fit$X, fit$coefficients, fit$j_treat, fit$vcov, comps, dispersion = 1)
	expect_identical(res_phi$method, "model_based")
	expect_equal(res_phi$var_md, phi * res_one$var_md, tolerance = 1e-12)
})
