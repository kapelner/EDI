# DECISION-v1.1.0-TODO-294k (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-4):
# edi_wald(se = "classical") on InferencePropGCompMeanDiff is the delta method on the fractional-logit working fit's
# model covariance scaled by its Pearson dispersion phi_hat = sum((y - mu)^2 / V(mu)) / (n - p), the convention of
# InferencePropFractionalLogit and of summary(glm(..., family = quasibinomial)). phi_hat is computed in C++ by
# gcomp_fractional_logit_post_fit_cpp() and appended to its sandwich_parts (the existing elements are unchanged:
# test-glm-fitters-sandwich-parts.R, test-gcomp-fractional-post-fit-native-result.R). The two logistic
# G-computation classes keep dispersion 1. A build whose post-fit lacks phi_hat gives that cell NA with reason
# "gcomp_dispersion_unavailable"; the value checks skip on such a build until the owner rebuilds.

pgc_delta_reference = function(design, vcov_fun) {
	d = rse_glm_data(design)
	f = rse_glm_formula("InferencePropGCompMeanDiff", design)
	fit = suppressWarnings(stats::glm(f, data = d, family = stats::quasibinomial(), control = stats::glm.control(epsilon = 1e-14, maxit = 500)))
	X = stats::model.matrix(fit); b = stats::coef(fit)
	X1 = X; X1[, "w"] = 1; X0 = X; X0[, "w"] = 0
	p1 = stats::plogis(as.numeric(X1 %*% b)); p0 = stats::plogis(as.numeric(X0 %*% b))
	g = colMeans(X1 * (p1 * (1 - p1))) - colMeans(X0 * (p0 * (1 - p0)))
	list(se = sqrt(as.numeric(crossprod(g, vcov_fun(fit) %*% g))), est = mean(p1) - mean(p0), fit = fit)
}

test_that("the fractional-logit post-fit returns the Pearson dispersion of InferencePropFractionalLogit's convention", {
	skip_without_gcomp_dispersion()
	post = get("gcomp_fractional_logit_post_fit_cpp", envir = asNamespace("EDI"))
	set.seed(29411)
	for (n in c(25L, 80L)) {
		X = cbind(1, rep(0:1, length.out = n), stats::rnorm(n), stats::runif(n))
		b = c(-0.2, 0.4, 0.3, -0.5)
		mu = stats::plogis(as.numeric(X %*% b))
		y = stats::rbeta(n, 4 * mu, 4 * (1 - mu))
		out = post(X_fit = X, y = y, coef_hat = b, mu_hat = mu, j_treat = 2L)
		phi = sum((y - mu)^2 / pmax(mu * (1 - mu), 1e-8)) / max(n - ncol(X), 1L)
		expect_equal(out$sandwich_parts$dispersion, phi, tolerance = 1e-12, info = n)
		# appended after every existing element
		expect_identical(utils::tail(names(out$sandwich_parts), 1L), "dispersion")
	}
	# at the quasi-binomial glm() optimum it is summary(glm)$dispersion
	d = rse_glm_data("unit")
	fit = suppressWarnings(stats::glm(yp ~ w + x, data = d, family = stats::quasibinomial(), control = stats::glm.control(epsilon = 1e-14, maxit = 500)))
	X = stats::model.matrix(fit)
	out = post(X_fit = X, y = d$yp, coef_hat = stats::coef(fit), mu_hat = stats::fitted(fit), j_treat = 2L)
	expect_equal(out$sandwich_parts$dispersion, summary(fit)$dispersion, tolerance = 1e-8)
})

test_that("edi_wald(se = \"classical\") on PropGCompMeanDiff is the delta method on summary(glm(quasibinomial))'s covariance", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	skip_without_gcomp_dispersion()
	skip_if_not_installed("sandwich")
	for (dk in c("unit", "cluster", "pair")) {
		inf = rse_glm_new("InferencePropGCompMeanDiff", rse_glm_design("InferencePropGCompMeanDiff", dk))
		ref = pgc_delta_reference(dk, stats::vcov)
		s = suppressWarnings(inf$compute_se(procedure = edi_wald(se = "classical")), classes = "edi_cluster_independence_warning")
		expect_equal(as.numeric(s), ref$se, tolerance = 1e-7, info = dk)
		# = the dispersion-1 delta-method SE x sqrt(phi_hat)
		unscaled = pgc_delta_reference(dk, function(fit) summary(fit)$cov.unscaled)
		expect_equal(as.numeric(s) / unscaled$se, sqrt(summary(ref$fit)$dispersion), tolerance = 1e-7, info = dk)
		ci = as.numeric(suppressWarnings(inf$compute_ci(procedure = edi_wald(se = "classical")), classes = "edi_cluster_independence_warning"))
		expect_equal(ci, ref$est + c(-1, 1) * stats::qnorm(0.975) * ref$se, tolerance = 1e-6, info = dk)
		# the sandwich types are unaffected by the dispersion
		expect_equal(as.numeric(inf$compute_se(procedure = edi_wald(se = "HC0"))),
			pgc_delta_reference(dk, function(fit) sandwich::sandwich(fit))$se, tolerance = 1e-7, info = dk)
	}
})

test_that("the logistic G-computation classes keep dispersion 1 for \"classical\"", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	d = rse_glm_data("unit")
	fit = suppressWarnings(stats::glm(yb ~ w + x, data = d, family = stats::binomial(), control = stats::glm.control(epsilon = 1e-14, maxit = 500)))
	X = stats::model.matrix(fit); b = stats::coef(fit)
	X1 = X; X1[, "w"] = 1; X0 = X; X0[, "w"] = 0
	p1 = stats::plogis(as.numeric(X1 %*% b)); p0 = stats::plogis(as.numeric(X0 %*% b))
	g = colMeans(X1 * (p1 * (1 - p1))) - colMeans(X0 * (p0 * (1 - p0)))
	inf = rse_glm_new("InferenceIncidGCompRiskDiff", rse_glm_unit_design("InferenceIncidGCompRiskDiff"))
	expect_equal(as.numeric(inf$compute_se(procedure = edi_wald(se = "classical"))),
		sqrt(as.numeric(crossprod(g, summary(fit)$cov.unscaled %*% g))), tolerance = 1e-7)
	parts = inf$.__enclos_env__$private$wald_glm_parts()
	expect_null(parts$classical_dispersion)
	expect_null(parts$classical_na_reason)
})

test_that("without the post-fit's dispersion, \"classical\" is NA with a reason and the HC types still run", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	inf = rse_glm_new("InferencePropGCompMeanDiff", rse_glm_unit_design("InferencePropGCompMeanDiff"))
	priv = inf$.__enclos_env__$private
	inf$compute_se(procedure = edi_wald(se = "HC0"))
	# simulate an older build's post-fit (no dispersion element) on this object's cached fit
	priv$cached_values$gcomp_wald_fit$post_fit$sandwich_parts$dispersion = NULL
	priv$cached_values$wald_sandwich = NULL
	fit = EDI:::edi_unified_wald_glm_sandwich_fit(inf, priv, "classical")
	expect_true(is.na(fit$se))
	expect_identical(fit$na_reason, "gcomp_dispersion_unavailable")
	expect_true(is.finite(EDI:::edi_unified_wald_glm_sandwich_fit(inf, priv, "HC3")$se))
})
