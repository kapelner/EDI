# v1.1.0-TODO-311 (DECISION-v1.1.0-TODO-311a, -311b, -311d): the information matrices behind the score test.
# - 311a InferenceCountHurdleNegBin: the score test uses the expected information of the zero-truncated NB count
#   part (the kernels' `expected_information` field, which `fisher_information` now also holds); the observed
#   information (Wald SE) is unchanged.
# - 311b InferenceIncidLogBinomial / InferenceIncidBinomialIdentityRiskDiff: the score test uses the closed-form
#   expected information X'WX on interior null fits and keeps the Kuhn-Tucker information at boundary fits.
# - 311d InferenceIncidProbitRegr: the spec's observed information is the true observed Hessian (with y); the
#   default score test (expected information) does not move.
# These tests need the C++ from this change (the owner's rebuild); without it the new kernels are missing.

score_stat_from_spec = function(spec, fit, info) {
	s = spec$score(fit); j = spec$j; info = as.matrix(info); nj = setdiff(seq_along(s), j)
	v = info[j, j] - info[j, nj, drop = FALSE] %*% solve(info[nj, nj, drop = FALSE], info[nj, j])
	s[j]^2 / as.numeric(v)
}

test_that("the truncated-NB kernels return the expected information under the Fisher name", {
	set.seed(311)
	n = 40
	X = cbind(1, rep(0:1, n / 2), stats::rnorm(n))
	mu = exp(0.8 + 0.2 * X[, 2] + 0.1 * X[, 3])
	y = vapply(mu, function(m) { repeat { v = stats::rnbinom(1, size = 2, mu = m); if (v > 0) return(v) } }, numeric(1))
	fit = fast_truncated_negbin_count_cpp(X, y)
	params = as.numeric(fit$params)
	expect_true(is.matrix(fit$expected_information))
	expect_identical(fit$fisher_information, fit$expected_information)
	expect_equal(fit$observed_information, -get_hurdle_negbin_count_hessian_cpp(X, y, params), tolerance = 1e-10)
	expect_false(isTRUE(all.equal(fit$observed_information, fit$expected_information)))
	expect_true(all(eigen(fit$expected_information, symmetric = TRUE, only.values = TRUE)$values > 0))
	# the expected information: the one-row observed information averaged over the zero-truncated NB of y
	r = exp(params[4L])
	info_enum = matrix(0, 4L, 4L)
	for (i in seq_len(n)) {
		m = exp(sum(X[i, ] * params[1:3]))
		ys = 1:400
		pr = stats::dnbinom(ys, size = r, mu = m) / (1 - stats::dnbinom(0, size = r, mu = m))
		for (k in which(pr > 1e-14)) info_enum = info_enum + pr[k] * (-get_hurdle_negbin_count_hessian_cpp(X[i, , drop = FALSE], ys[k], params))
	}
	expect_equal(fit$expected_information, info_enum, tolerance = 1e-8)
	# the hurdle fit: same count-part matrices
	hfit = fast_hurdle_negbin_with_var_cpp(X, y, X)
	expect_identical(hfit$fisher_information, hfit$expected_information)
	expect_equal(hfit$observed_information, -get_hurdle_negbin_count_hessian_cpp(X, y, c(as.numeric(hfit$b), log(hfit$theta_hat))), tolerance = 1e-8)
})

test_that("InferenceCountHurdleNegBin: the score test defaults to the expected information", {
	skip_on_cran()
	set.seed(3111)
	n = 50
	X = data.frame(x1 = stats::rnorm(n), x2 = rep(c(0, 1, 1, 0), length.out = n))
	des = DesignFixediBCRD$new(response_type = "count", n = n, seed = 3111, design_formula = ~ x1 + x2)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(stats::rnbinom(n, size = 2, mu = exp(0.3 + 0.3 * X$x1)))
	fresh = function() suppressWarnings(InferenceCountHurdleNegBin$new(des))
	expect_true("fisher" %in% EDI:::EDI_UNIFIED_CLASS_SUPPORT$InferenceCountHurdleNegBin$information)
	pv = function(info) as.numeric(edi_result_strip(suppressWarnings(fresh()$compute_pval(procedure = edi_asymp(test = "score", information = info, variance = "model")))))
	p_auto = pv("auto"); p_fisher = pv("fisher"); p_obs = pv("observed")
	expect_equal(p_auto, p_fisher)
	expect_false(isTRUE(all.equal(p_fisher, p_obs)))
	inf = fresh()
	spec = inf$.__enclos_env__$private$get_likelihood_test_spec()
	nf = spec$fit_null(0)
	expect_identical(spec$fisher_information(nf), as.matrix(nf$expected_information))
	expect_equal(stats::pchisq(score_stat_from_spec(spec, nf, spec$fisher_information(nf)), 1, lower.tail = FALSE), p_fisher, tolerance = 1e-6)
	expect_equal(stats::pchisq(score_stat_from_spec(spec, nf, spec$observed_information(nf)), 1, lower.tail = FALSE), p_obs, tolerance = 1e-6)
	# the class's own Wald SE stays on the observed information of the full fit (its default edi_wald() is HC1 since tier 3
	# shipped, v1.1.0-TODO-294 TODO-5)
	full = spec$full_fit
	vc = solve(as.matrix(spec$observed_information(full)))
	expect_equal(as.numeric(edi_result_strip(suppressWarnings(fresh()$compute_se(procedure = edi_wald(se = "class_default"))))), sqrt(vc[spec$j, spec$j]), tolerance = 1e-5)
})

test_that("the binomial expected-information kernels are the closed form X'WX", {
	set.seed(3112)
	X = cbind(1, rep(0:1, 20), stats::rnorm(40))
	b_log = c(-1.2, 0.3, 0.2)
	mu = exp(as.numeric(X %*% b_log))
	expect_equal(get_log_binomial_regression_expected_information_cpp(X, b_log), crossprod(X, X * (mu / (1 - mu))), tolerance = 1e-12)
	b_id = c(0.4, 0.1, 0.05)
	mu = as.numeric(X %*% b_id)
	expect_equal(get_identity_binomial_regression_expected_information_cpp(X, b_id), crossprod(X, X / (mu * (1 - mu))), tolerance = 1e-12)
	# a fitted probability on the bound: not finite (the R side keeps the Kuhn-Tucker information)
	expect_false(all(is.finite(get_log_binomial_regression_expected_information_cpp(X, c(0, 0.3, 0)))))
	expect_false(all(is.finite(get_identity_binomial_regression_expected_information_cpp(X, c(1, 0, 0)))))
})

test_that("log / identity binomial: the score test uses the expected information on interior fits", {
	skip_on_cran()
	des = suppressWarnings(unified_api_fixture_design("incidence", "ibcrd"))
	# score statistics at delta = 0 on this fixture: expected information (the new default) and observed (1.0.x)
	s_fisher = c(InferenceIncidLogBinomial = 0.1096704, InferenceIncidBinomialIdentityRiskDiff = 0.5577114)
	s_observed = c(InferenceIncidLogBinomial = 0.09615742, InferenceIncidBinomialIdentityRiskDiff = 0.5646303)
	stat = function(p) stats::qchisq(as.numeric(edi_result_strip(p)), 1, lower.tail = FALSE)
	for (cl in names(s_fisher)) {
		fresh = function() suppressWarnings(get(cl, envir = asNamespace("EDI"))$new(des))
		expect_true("fisher" %in% EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]$information, label = cl)
		p_auto = suppressWarnings(fresh()$compute_pval(procedure = edi_asymp(test = "score")))
		p_obs = suppressWarnings(fresh()$compute_pval(procedure = edi_asymp(test = "score", information = "observed")))
		expect_equal(stat(p_auto), s_fisher[[cl]], tolerance = 1e-5, label = cl)
		expect_equal(stat(p_obs), s_observed[[cl]], tolerance = 1e-5, label = cl)
		spec = fresh()$.__enclos_env__$private$get_likelihood_test_spec()
		nf = spec$fit_null(0)
		expected = if (cl == "InferenceIncidLogBinomial") get_log_binomial_regression_expected_information_cpp(spec$X, as.numeric(nf$b)) else
			get_identity_binomial_regression_expected_information_cpp(spec$X, as.numeric(nf$b))
		expect_equal(spec$fisher_information(nf), expected, label = cl)
	}
})

test_that("identity binomial: at a boundary (Kuhn-Tucker) null fit the expected information is not used", {
	skip_on_cran()
	# TODO-181 (c) calibration rep 23 (see test-binomial-identity-null-mle-boundary-kkt-score-reference.R): the null
	# MLE at delta = 0.2198793 has a subject on the bound.
	set.seed(1e6 * 2L + 7L * 200L + 23L)
	X = data.frame(x1 = stats::rnorm(200), x2 = stats::rbinom(200, 1L, 0.5))
	des = DesignFixedBernoulli$new(n = 200, response_type = "incidence")
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(ys = stats::rbinom(200, 1L, stats::plogis(-0.5 + 0.5 * X$x1 + 0.5 * X$x2)))
	spec = InferenceIncidBinomialIdentityRiskDiff$new(des)$.__enclos_env__$private$get_likelihood_test_spec()
	f = spec$fit_null(0.2198793)
	expect_gte(f$n_active_bounds, 1L)
	expect_identical(spec$fisher_information(f), spec$observed_information(f))
})

test_that("InferenceIncidProbitRegr: the observed information is the Hessian with y; the score test does not move", {
	skip_if_not_installed("numDeriv")
	skip_on_cran()
	set.seed(3113)
	X = cbind(1, rep(0:1, 24), stats::rnorm(48))
	b = c(-0.3, 0.4, 0.5)
	y = stats::rbinom(48, 1, stats::pnorm(as.numeric(X %*% b)))
	nll = function(bb) { eta = as.numeric(X %*% bb); -sum(y * stats::pnorm(eta, log.p = TRUE) + (1 - y) * stats::pnorm(-eta, log.p = TRUE)) }
	expect_equal(get_probit_regression_observed_information_cpp(X, y, b), numDeriv::hessian(nll, b), tolerance = 1e-6)
	des = suppressWarnings(unified_api_fixture_design("incidence", "ibcrd"))
	fresh = function() suppressWarnings(InferenceIncidProbitRegr$new(des))
	stat = function(p) stats::qchisq(as.numeric(edi_result_strip(p)), 1, lower.tail = FALSE)
	p_auto = fresh()$compute_pval(procedure = edi_asymp(test = "score"))
	p_fisher = fresh()$compute_pval(procedure = edi_asymp(test = "score", information = "fisher"))
	p_obs = fresh()$compute_pval(procedure = edi_asymp(test = "score", information = "observed"))
	expect_equal(as.numeric(p_auto), as.numeric(p_fisher))
	expect_equal(stat(p_auto), 0.4164586, tolerance = 1e-5)
	expect_equal(stat(p_obs), 0.4133391, tolerance = 1e-5)
	spec = fresh()$.__enclos_env__$private$get_likelihood_test_spec()
	full = spec$full_fit
	expect_equal(spec$fisher_information(full), -get_probit_regression_hessian_cpp(spec$X, as.numeric(full$b)))
	expect_equal(spec$observed_information(full), get_probit_regression_observed_information_cpp(spec$X, spec$y, as.numeric(full$b)))
})

# DECISION-v1.1.0-TODO-311e (and its 2026-12-12 addendum): the probit class SE, and the weighted refit's SE, invert the
# observed information, so the reported SE, the Wald CI and the p-value agree.
test_that("InferenceIncidProbitRegr: the class SE and the weighted-refit information are the observed information", {
	skip_if_not_installed("numDeriv")
	skip_on_cran()
	set.seed(3114)
	X = cbind(1, rep(0:1, 30), stats::rnorm(60))
	y = stats::rbinom(60, 1, stats::pnorm(as.numeric(X %*% c(-0.2, 0.4, 0.5))))
	fit = fast_probit_regression_with_var_cpp(X, y)
	obs = get_probit_regression_observed_information_cpp(X, y, as.numeric(fit$b))
	expect_identical(fit$information_type, "observed")
	expect_equal(fit$ssq_b_2, solve(obs)[2, 2], tolerance = 1e-10)
	# the fit's weights use log-space Mills ratios, the standalone kernel pnorm_fast(): equal to ~1e-9
	expect_equal(fit$fisher_information, -get_probit_regression_hessian_cpp(X, as.numeric(fit$b)), tolerance = 1e-6)
	w = stats::rexp(60)
	wfit = fast_probit_regression_weighted_cpp(X, y, w)
	nllw = function(bb) { eta = as.numeric(X %*% bb); -sum(w * (y * stats::pnorm(eta, log.p = TRUE) + (1 - y) * stats::pnorm(-eta, log.p = TRUE))) }
	expect_equal(wfit$observed_information, numDeriv::hessian(nllw, as.numeric(wfit$b)), tolerance = 1e-6)
	des = suppressWarnings(unified_api_fixture_design("incidence", "ibcrd"))
	inf = suppressWarnings(InferenceIncidProbitRegr$new(des))
	se = as.numeric(edi_result_strip(inf$compute_se(procedure = edi_wald(se = "class_default"))))
	expect_equal(se, 0.3837783, tolerance = 1e-6)
	ci = as.numeric(edi_result_strip(inf$compute_ci(procedure = edi_wald(se = "class_default"))))
	expect_equal(diff(ci) / 2 / stats::qnorm(0.975), se, tolerance = 1e-8)
})

# DECISION-v1.1.0-TODO-311g: the class Wald SE of the log- and identity-binomial classes is the inverse observed
# information at an interior MLE; edi_wald(information = "fisher") gives the expected (IRLS) information.
test_that("log / identity binomial: the class Wald SE is the observed information, fisher the expected", {
	skip_on_cran()
	des = suppressWarnings(unified_api_fixture_design("incidence", "ibcrd"))
	want = list(InferenceIncidLogBinomial = c(observed = 0.25546, fisher = 0.26632),
		InferenceIncidBinomialIdentityRiskDiff = c(observed = 0.13550, fisher = 0.13369))
	se_of = function(cl, sp) as.numeric(edi_result_strip(suppressWarnings(get(cl, envir = asNamespace("EDI"))$new(des)$compute_se(procedure = sp))))
	for (cl in names(want)) {
		s_auto = se_of(cl, edi_wald(se = "class_default"))
		expect_equal(s_auto, want[[cl]][["observed"]], tolerance = 1e-4, label = cl)
		expect_equal(se_of(cl, edi_wald(se = "class_default", information = "observed")), s_auto, label = cl)
		expect_equal(se_of(cl, edi_wald(se = "class_default", information = "fisher")), want[[cl]][["fisher"]], tolerance = 1e-4, label = cl)
		inf = suppressWarnings(get(cl, envir = asNamespace("EDI"))$new(des))
		ci = as.numeric(edi_result_strip(suppressWarnings(inf$compute_ci(procedure = edi_wald(se = "class_default")))))
		expect_equal(diff(ci) / 2 / stats::qnorm(0.975), s_auto, tolerance = 1e-8, label = cl)
	}
})
