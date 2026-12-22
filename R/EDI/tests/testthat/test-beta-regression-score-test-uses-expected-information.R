# v1.1.0-TODO-306 / DECISION-v1.1.0-TODO-306 (a): the asymptotic score test (and score CI) of
# InferencePropBetaRegr and InferencePropZeroOneInflatedBetaRegr uses the expected (Fisher) information
# at the null fit (the kernels' `expected_information` field, Ferrari and Cribari-Neto 2004), not the
# observed information. The observed-information score over-rejected (n = 48: S = 69.97 vs 18.39 with
# the expected information; LR 23.45). The Wald SE, LR and Wald test stay on the observed information.
# These tests need a kernel that returns `expected_information` (the owner's rebuild after this change);
# without it the score test has no Fisher information and the tests fail.

test_that("the beta-regression kernels return the expected information next to the observed", {
	set.seed(1)
	X = cbind(1, rep(0:1, 25), rnorm(50))
	y = stats::plogis(0.3 * X[, 3] + rnorm(50, sd = 0.5))
	fit = fast_beta_regression_with_var_cpp(X, y)
	expect_true(is.matrix(fit$expected_information))
	expect_equal(dim(fit$expected_information), c(4L, 4L))
	# fisher_information stays the observed information (what vcov inverts)
	expect_equal(fit$fisher_information, -get_beta_regression_hessian_cpp(X, y, c(fit$coefficients, log(fit$phi))), tolerance = 1e-8)
	expect_false(isTRUE(all.equal(fit$fisher_information, fit$expected_information)))
	expect_true(all(eigen(fit$expected_information, symmetric = TRUE, only.values = TRUE)$values > 0))
	expect_equal(fast_beta_regression_cpp(X, y)$expected_information, fit$expected_information, tolerance = 1e-6)
	expect_equal(fast_beta_regression_weighted_cpp(X, y, rep(1, 50))$expected_information, fit$expected_information, tolerance = 1e-6)
	expect_true(all(fast_beta_regression_cpp(X, y, estimate_only = TRUE)$expected_information == 0))
	y_zo = y; y_zo[c(3, 9)] = 0; y_zo[c(5, 12)] = 1
	zfit = fast_zero_one_inflated_beta_cpp(X, matrix(1, 50, 1), y_zo)
	expect_true(is.matrix(zfit$expected_information))
	expect_equal(dim(zfit$expected_information), dim(zfit$observed_information))
	expect_identical(zfit$fisher_information, zfit$observed_information)
})

test_that("the beta-regression score statistic uses the expected information; LR, Wald and the SE do not move", {
	skip_on_cran()
	des = suppressWarnings(unified_api_fixture_design("proportion", "ibcrd"))
	stat = function(p) stats::qchisq(as.numeric(p), 1, lower.tail = FALSE)
	# score statistics on this fixture: expected information (the new default) and observed (the 1.0.x value)
	# The two agree because the fixture has no 0 or 1; ZOIB used to be 0.01 / 0.04 lower, stopping short of the maximum.
	s_fisher = c(InferencePropBetaRegr = 18.3872, InferencePropZeroOneInflatedBetaRegr = 18.3872)
	s_observed = c(InferencePropBetaRegr = 69.9650, InferencePropZeroOneInflatedBetaRegr = 69.9650)
	# model-based statistics: variance = "auto" is the robust version since DECISION-v1.1.0-TODO-294d
	for (cl in names(s_fisher)) {
		# a fresh object per call: the ZOIB null fits are warm-started from earlier calls on the same object,
		# which moves its statistic in the second decimal
		fresh = function() { o = suppressWarnings(get(cl, envir = asNamespace("EDI"))$new(des)); o$num_cores = 1L; o }
		p_auto = suppressWarnings(fresh()$compute_pval(procedure = edi_asymp(test = "score", variance = "model")))
		p_fisher = suppressWarnings(fresh()$compute_pval(procedure = edi_asymp(test = "score", information = "fisher", variance = "model")))
		p_obs = suppressWarnings(fresh()$compute_pval(procedure = edi_asymp(test = "score", information = "observed", variance = "model")))
		inf = fresh()
		expect_equal(as.numeric(p_auto), as.numeric(p_fisher), label = cl)
		expect_lt(abs(stat(p_auto) - s_fisher[[cl]]), 1e-3, label = cl)
		expect_lt(abs(stat(p_obs) - s_observed[[cl]]), 1e-3, label = cl)
		p_lr = suppressWarnings(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio", variance = "model")))
		expect_equal(stat(p_lr), 23.4483, tolerance = 1e-4, label = cl)
		ci = suppressWarnings(inf$compute_ci(procedure = edi_asymp(test = "score", variance = "model")))
		expect_true(all(is.finite(as.numeric(ci))), label = cl)
		expect_lt(as.numeric(ci)[1L], as.numeric(inf$compute_estimate()))
		expect_gt(as.numeric(ci)[2L], as.numeric(inf$compute_estimate()))
	}
	beta = suppressWarnings(InferencePropBetaRegr$new(des))
	# the class's own (model-based) Wald SE; the default edi_wald() is HC1 since tier 3 shipped (v1.1.0-TODO-294 TODO-5)
	expect_equal(as.numeric(beta$compute_se(procedure = edi_wald(se = "class_default"))), 0.1042008956, tolerance = 1e-5)
	expect_equal(as.numeric(beta$compute_pval(procedure = edi_wald(se = "class_default"))), 3.861e-08, tolerance = 1e-3)
})
