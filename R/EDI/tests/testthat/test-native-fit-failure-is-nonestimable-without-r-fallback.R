# v1.1.0-TODO-321: a failed native (C++) fit is nonestimable, with a reason and a warning; it is never
# rescued by an R or external-package fitter (survival::coxph.fit / survreg, stats::optim / glm / glm.fit),
# and the Cox likelihood-test null refits run on the C++ kernel. Each test mocks the native kernel to fail
# (or runs the native path) and asserts the old fallback function is never called.

count_calls = function(fn, pkg) {
	env = new.env()
	env$n = 0L
	suppressMessages(trace(fn, where = asNamespace(pkg), tracer = bquote(assign("n", get("n", envir = .(env)) + 1L, envir = .(env))),
		print = FALSE))
	withr::defer(suppressMessages(untrace(fn, where = asNamespace(pkg))), envir = parent.frame())
	env
}

fallback_survival_design = function(seed = 1L, n = 60L, design = "DesignFixedBernoulli") {
	set.seed(seed)
	des = get(design)$new(n = n, response_type = "survival", verbose = FALSE)
	X = data.frame(x1 = stats::rnorm(n), x2 = factor(sample(1:2, n, TRUE)))
	if (inherits(des, "DesignSeqOneByOne")) {
		for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	} else {
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
	}
	w = des$get_w()
	t = stats::rexp(n, exp(0.4 * w + 0.3 * X$x1))
	cz = stats::rexp(n, 0.3)
	ev = t <= cz
	if (inherits(des, "DesignSeqOneByOne")) {
		for (i in seq_len(n)) {
			if (ev[i]) des$add_one_subject_response(i, t[i]) else des$add_one_subject_response(i, NULL, cz[i], Inf)
		}
	} else {
		des$add_all_subject_responses(ys = ifelse(ev, t, NA), y_Ls = ifelse(ev, NA, cz), y_Rs = ifelse(ev, NA, Inf))
	}
	des
}

test_that("CoxPH: a failed C++ fit is nonestimable (coxph_fit_failed) and survival::coxph.fit is never called", {
	skip_if_not_installed("survival")
	des = fallback_survival_design()
	calls = count_calls("coxph.fit", "survival")
	local_mocked_bindings(fast_coxph_regression_prebuilt_cpp = function(...) list(coefficients = 0.1, converged = FALSE),
		.package = "EDI")
	inf = InferenceSurvivalCoxPHRegr$new(des, verbose = FALSE)
	expect_warning(est <- inf$compute_estimate(), class = "edi_estimate_unavailable_warning")
	expect_true(is.na(est))
	expect_identical(inf$get_nonestimable_reason(), "coxph_fit_failed")
	expect_identical(calls$n, 0L)
})

test_that("StratCoxPH with strata: no survival::coxph.fit and no unstratified refit; nonestimable with a reason", {
	skip_if_not_installed("survival")
	des = fallback_survival_design(seed = 2L)
	calls = count_calls("coxph.fit", "survival")
	unstrat_calls = 0L
	fail = function(...) list(coefficients = NA_real_, converged = FALSE)
	local_mocked_bindings(fast_coxph_regression_prebuilt_cpp = fail,
		fast_coxph_regression_cpp = function(...) { unstrat_calls <<- unstrat_calls + 1L; fail() },
		fast_stratified_coxph_regression_cpp = fail, .package = "EDI")
	inf = InferenceSurvivalStratCoxPHRegr$new(des, verbose = FALSE)
	expect_warning(est <- inf$compute_estimate(), class = "edi_nonestimable_estimate_warning")
	expect_true(is.na(est))
	expect_identical(inf$get_nonestimable_reason(), "strat_cox_stratified_fit_failed")
	expect_identical(calls$n, 0L)
	expect_identical(unstrat_calls, 0L)
})

test_that("StratCoxPH with strata keeps a stratified model when the covariate fit fails (treatment-only, same strata)", {
	des = fallback_survival_design(seed = 2L)
	real = get("fast_stratified_coxph_regression_cpp", asNamespace("EDI"))
	local_mocked_bindings(
		fast_coxph_regression_prebuilt_cpp = function(...) list(coefficients = NA_real_, converged = FALSE),
		fast_stratified_coxph_regression_cpp = function(X, ...) if (ncol(as.matrix(X)) > 1L) list(converged = FALSE) else real(X, ...),
		.package = "EDI")
	inf = InferenceSurvivalStratCoxPHRegr$new(des, verbose = FALSE)
	est = suppressWarnings(inf$compute_estimate())
	ctx = inf$.__enclos_env__$private$cached_values$likelihood_test_context
	expect_true(is.finite(est))
	expect_true(isTRUE(ctx$stratified))
	expect_identical(ncol(as.matrix(ctx$X)), 1L)
})

test_that("StratCoxPH without any stratification variable fits the unstratified model (that is the model)", {
	skip_if_not_installed("survival")
	set.seed(9)
	n = 60L
	des = DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	X = data.frame(x1 = stats::rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = des$get_w()
	t = stats::rexp(n, exp(0.4 * w + 0.3 * X$x1))
	cz = stats::rexp(n, 0.3)
	des$add_all_subject_responses(ys = ifelse(t <= cz, t, NA), y_Ls = ifelse(t <= cz, NA, cz), y_Rs = ifelse(t <= cz, NA, Inf))
	inf = InferenceSurvivalStratCoxPHRegr$new(des, verbose = FALSE)
	est = inf$compute_estimate()
	ref = survival::coxph(survival::Surv(pmin(t, cz), as.numeric(t <= cz)) ~ w + X$x1, ties = "breslow")
	expect_equal(est, unname(stats::coef(ref)[1]), tolerance = 1e-6)
	expect_false(isTRUE(inf$.__enclos_env__$private$cached_values$likelihood_test_context$stratified))
})

test_that("Cox likelihood-test null refits run on the C++ kernel: no survival call, finite p-values and intervals", {
	skip_if_not_installed("survival")
	des = fallback_survival_design(seed = 3L, n = 120L)
	fit_calls = count_calls("coxph.fit", "survival")
	coxph_calls = count_calls("coxph", "survival")
	for (cls in c("InferenceSurvivalCoxPHRegr", "InferenceSurvivalStratCoxPHRegr")) {
		for (tt in c("lik_ratio", "score", "gradient")) {
			inf = get(cls)$new(des, verbose = FALSE)
			p = suppressWarnings(inf$compute_pval(procedure = edi_asymp(test = tt)))
			ci = suppressWarnings(inf$compute_ci(procedure = edi_asymp(test = tt)))
			expect_true(is.finite(p), info = paste(cls, tt))
			expect_true(all(is.finite(ci)), info = paste(cls, tt))
		}
	}
	expect_identical(fit_calls$n, 0L)
	expect_identical(coxph_calls$n, 0L)
})

test_that("the C++ Cox null refit equals survival::coxph with an offset (one and several columns, with strata)", {
	skip_if_not_installed("survival")
	set.seed(4)
	n = 150
	w = stats::rbinom(n, 1, 0.5)
	x = stats::rnorm(n)
	t = ceiling(4 * stats::rexp(n, exp(0.5 * w + 0.3 * x))) / 4
	cz = ceiling(4 * stats::rexp(n, 0.3)) / 4 + 0.25
	y = pmin(t, cz)
	d = as.numeric(t <= cz)
	s = rep(1:3, length.out = n)
	for (st in list(NULL, s)) {
		for (delta in c(-0.5, 0, 0.8)) {
			ref1 = if (is.null(st)) survival::coxph(survival::Surv(y, d) ~ offset(delta * w), ties = "breslow") else
				survival::coxph(survival::Surv(y, d) ~ offset(delta * w) + survival::strata(st), ties = "breslow")
			f1 = EDI:::.fit_survival_coxph_fixed_kernel(cbind(w = w), y, d, strata = st, fixed_idx = 1L, fixed_value = delta)
			expect_true(f1$converged)
			expect_equal(f1$neg_ll, -ref1$loglik[length(ref1$loglik)], tolerance = 1e-8)
			ref2 = if (is.null(st)) survival::coxph(survival::Surv(y, d) ~ offset(delta * w) + x, ties = "breslow") else
				survival::coxph(survival::Surv(y, d) ~ offset(delta * w) + x + survival::strata(st), ties = "breslow")
			f2 = EDI:::.fit_survival_coxph_fixed_kernel(cbind(w = w, x = x), y, d, strata = st, fixed_idx = 1L, fixed_value = delta)
			expect_equal(f2$neg_ll, -ref2$loglik[2], tolerance = 1e-8)
			expect_equal(unname(f2$b), c(delta, unname(stats::coef(ref2))), tolerance = 1e-4)
			# The information at the null includes the fixed coefficient's row (the score test needs it).
			expect_true(abs(f2$fisher_information[1, 1]) > 0)
		}
	}
})

test_that("KK Weibull frailty (log-gamma) OneLik: no stats::optim fallback; a failed multistart is nonestimable", {
	des = fallback_survival_design(seed = 5L, n = 40L, design = "DesignSeqOneByOneKK14")
	calls = count_calls("optim", "stats")
	local_mocked_bindings(fast_clayton_weibull_aft_optim_cpp = function(...) list(converged = FALSE, value = NaN, par = NA_real_),
		.package = "EDI")
	inf = InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik$new(des, verbose = FALSE)
	expect_warning(est <- inf$compute_estimate(), class = "edi_nonestimable_estimate_warning")
	expect_true(is.na(est))
	expect_identical(inf$get_nonestimable_reason(), "kk_weibull_frailty_loggamma_fit_failed")
	expect_identical(calls$n, 0L)
})

test_that("NegBin Bayesian-bootstrap draw: a failed weighted fit gives NA, not a weighted Poisson glm", {
	set.seed(6)
	n = 50
	des = DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	X = data.frame(x1 = stats::rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(stats::rnbinom(n, size = 2, mu = exp(0.5 + 0.3 * X$x1)))
	inf = InferenceCountNegBin$new(des, verbose = FALSE)
	p = inf$.__enclos_env__$private
	draw = p$bayesian_bootstrap_sample_weights()
	p$current_bayesian_bootstrap_context = draw$context
	expect_true(is.finite(inf$compute_estimate_with_bootstrap_weights(draw$subject_or_block_weights, estimate_only = TRUE)))
	calls = count_calls("glm", "stats")
	local_mocked_bindings(fast_neg_bin_weighted_cpp = function(...) list(converged = FALSE, b = c(NA_real_, NA_real_)),
		.package = "EDI")
	expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(draw$subject_or_block_weights, estimate_only = TRUE)))
	expect_identical(calls$n, 0L)
})

test_that("KK conditional Poisson: a failed combined fit is nonestimable, not refit on only the pairs or the reservoir", {
	set.seed(7)
	n = 60
	des = DesignSeqOneByOneKK14$new(n = n, response_type = "count", verbose = FALSE)
	X = data.frame(x1 = stats::rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	add_all_subject_responses_seq(des, stats::rpois(n, exp(1 + 0.3 * X$x1)))
	inf = InferenceCountKKCondPoissonOneLik$new(des, verbose = FALSE)
	ks = { suppressWarnings(inf$compute_estimate()); inf$.__enclos_env__$private$cached_values$KKstats }
	skip_if_not(isTRUE(ks$m > 0 && ks$nRT > 0 && ks$nRC > 0), "fixture needs both pairs and a two-arm reservoir")
	inf = InferenceCountKKCondPoissonOneLik$new(des, verbose = FALSE)
	half_calls = 0L
	local_mocked_bindings(
		fast_cpoisson_combined_with_var_cpp = function(...) list(converged = FALSE, b = c(NA_real_, NA_real_)),
		fast_logistic_regression_weighted_cpp = function(...) { half_calls <<- half_calls + 1L; stop("not expected") },
		fast_poisson_regression_with_var_cpp = function(...) { half_calls <<- half_calls + 1L; stop("not expected") },
		.package = "EDI")
	expect_warning(est <- inf$compute_estimate(), class = "edi_nonestimable_estimate_warning")
	expect_true(is.na(est))
	expect_identical(inf$get_nonestimable_reason(), "kk_cpoisson_onelik_combined_fit_failed")
	expect_identical(half_calls, 0L)
})

test_that("harden = FALSE estimate-only g-computation / fractional logit fits use the C++ kernel, not stats::glm.fit", {
	set.seed(8)
	n = 80
	X = data.frame(x1 = stats::rnorm(n), x2 = stats::rnorm(n))
	mk = function(rt, y_fun) {
		des = DesignFixedBernoulli$new(n = n, response_type = rt, verbose = FALSE)
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
		des$add_all_subject_responses(y_fun(des$get_w()))
		des
	}
	des_p = mk("proportion", function(w) stats::plogis(0.3 * w + 0.5 * X$x1 + stats::rnorm(n, sd = 0.5)))
	des_i = mk("incidence", function(w) stats::rbinom(n, 1, stats::plogis(0.4 * w + 0.5 * X$x1)))
	calls = count_calls("glm.fit", "stats")
	frac = InferencePropFractionalLogit$new(des_p, harden = FALSE, verbose = FALSE)$compute_estimate(estimate_only = TRUE)
	gcomp_p = InferencePropGCompMeanDiff$new(des_p, harden = FALSE, verbose = FALSE)$compute_estimate(estimate_only = TRUE)
	inf_i = InferenceIncidGCompRiskDiff$new(des_i, verbose = FALSE)
	inf_i$.__enclos_env__$private$harden = FALSE
	gcomp_i = inf_i$compute_estimate(estimate_only = TRUE)
	expect_identical(calls$n, 0L)
	w_p = des_p$get_w()
	ref_frac = stats::glm(des_p$get_y() ~ w_p + X$x1 + X$x2, family = stats::quasibinomial())
	expect_equal(frac, unname(stats::coef(ref_frac)[2]), tolerance = 1e-6)
	eta0 = drop(cbind(1, 0, X$x1, X$x2) %*% stats::coef(ref_frac))
	expect_equal(gcomp_p, mean(stats::plogis(eta0 + stats::coef(ref_frac)[2])) - mean(stats::plogis(eta0)), tolerance = 1e-6)
	w_i = des_i$get_w()
	ref_i = stats::glm(des_i$get_y() ~ w_i + X$x1 + X$x2, family = stats::binomial())
	eta0 = drop(cbind(1, 0, X$x1, X$x2) %*% stats::coef(ref_i))
	expect_equal(gcomp_i, mean(stats::plogis(eta0 + stats::coef(ref_i)[2])) - mean(stats::plogis(eta0)), tolerance = 1e-6)
})

test_that("standard Weibull AFT helper: C++ only (warm, cold and Newton attempts), NULL when all fail, never survival::survreg", {
	skip_if_not_installed("survival")
	set.seed(10)
	n = 80
	w = stats::rbinom(n, 1, 0.5)
	x = stats::rnorm(n)
	t = stats::rweibull(n, shape = 1.5, scale = exp(1 + 0.4 * w + 0.3 * x))
	cz = stats::rexp(n, 0.1)
	y = pmin(t, cz)
	d = as.integer(t <= cz)
	X = cbind(w = w, x = x)
	ref = survival::survreg(survival::Surv(y, d) ~ w + x, dist = "weibull")
	ok = EDI:::.fit_standard_weibull_aft_from_matrix(y, d, X)
	expect_equal(ok$beta, unname(stats::coef(ref)["w"]), tolerance = 1e-4)
	calls = count_calls("survreg", "survival")
	algs = character()
	local_mocked_bindings(fast_weibull_regression_cpp = function(..., optimization_alg) {
		algs <<- c(algs, optimization_alg)
		list(converged = FALSE)
	}, .package = "EDI")
	expect_null(EDI:::.fit_standard_weibull_aft_from_matrix(y, d, X, starts = list(c(1, 0.4, 0.3, 0))))
	expect_identical(algs, c("lbfgs", "lbfgs", "newton_raphson"))
	expect_identical(calls$n, 0L)
})

test_that("Weibull start values: the native fit, else the zero start; never survival::survreg", {
	skip_if_not_installed("survival")
	set.seed(11)
	n = 60
	w = stats::rbinom(n, 1, 0.5)
	t = stats::rweibull(n, shape = 1.5, scale = exp(1 + 0.4 * w))
	cz = stats::rexp(n, 0.1)
	y = pmin(t, cz)
	d = as.integer(t <= cz)
	X = cbind(w = w)
	calls = count_calls("survreg", "survival")
	st = EDI:::.weibull_aft_native_start(y, d, X)
	ref = survival::survreg(survival::Surv(y, d) ~ w, dist = "weibull")
	expect_equal(unname(st$beta), unname(stats::coef(ref)), tolerance = 1e-3)
	local_mocked_bindings(fast_weibull_regression_cpp = function(...) list(converged = FALSE), .package = "EDI")
	zero = EDI:::.weibull_aft_native_start(y, d, X)
	expect_equal(unname(zero$beta), c(0, 0))
	expect_equal(zero$log_sigma, 0)
	expect_identical(calls$n, 1L) # only the reference survreg() above
	expect_false(exists(".extract_survreg_start", envir = asNamespace("EDI"), inherits = FALSE))
})

# v1.1.0-TODO-321 (second pass): the weighted robust refits and the beta-regression fits.

# A weighted refit's cached results are rolled back after the call; its own outcome is kept in
# private$last_weighted_refit.
fallback_weighted_reason = function(inf) inf$.__enclos_env__$private$last_weighted_refit$nonestimable_reason

fallback_bb_draw = function(inf) {
	p = inf$.__enclos_env__$private
	draw = p$bayesian_bootstrap_sample_weights()
	p$current_bayesian_bootstrap_context = draw$context
	draw$subject_or_block_weights
}

test_that("RobustRegr Bayesian-bootstrap draw: a failed native weighted fit is nonestimable, never MASS::rlm", {
	skip_if_not_installed("MASS")
	set.seed(12)
	n = 60
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	X = data.frame(x1 = stats::rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(0.5 * des$get_w() + X$x1 + stats::rt(n, 3))
	inf = InferenceContinRobustRegr$new(des, verbose = FALSE)
	wts = fallback_bb_draw(inf)
	expect_true(is.finite(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
	calls = count_calls("rlm", "MASS")
	local_mocked_bindings(fast_robust_regression_cpp = function(...) stop("forced native failure"), .package = "EDI")
	expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
	expect_identical(fallback_weighted_reason(inf), "robust_weighted_fit_failed")
	expect_identical(calls$n, 0L)
})

test_that("KK robust OneLik Bayesian-bootstrap draw: a failed native weighted fit is nonestimable, never MASS::rlm or least squares", {
	skip_if_not_installed("MASS")
	set.seed(13)
	n = 60
	des = DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	X = data.frame(x1 = stats::rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	add_all_subject_responses_seq(des, 0.5 * des$get_w() + X$x1 + stats::rt(n, 3))
	inf = InferenceContinKKRobustRegrOneLik$new(des, verbose = FALSE)
	suppressWarnings(inf$compute_estimate())
	wts = fallback_bb_draw(inf)
	expect_true(is.finite(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
	calls = count_calls("rlm", "MASS")
	lm_calls = count_calls("lm.wfit", "stats")
	local_mocked_bindings(fast_robust_regression_cpp = function(...) stop("forced native failure"), .package = "EDI")
	expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
	expect_identical(fallback_weighted_reason(inf), "kk_robust_weighted_fit_failed")
	expect_identical(calls$n, 0L)
	expect_identical(lm_calls$n, 0L)
})

test_that("fast_beta_regression(_with_var): a failed native fit warns and returns NA, never betareg or OLS on logit(y)", {
	skip_if_not_installed("betareg")
	set.seed(14)
	X = cbind(1, stats::rnorm(80))
	y = stats::plogis(0.3 + 0.5 * X[, 2] + stats::rnorm(80, sd = 0.4))
	calls = count_calls("betareg", "betareg")
	ols_calls = 0L
	local_mocked_bindings(
		fast_beta_regression_cpp = function(...) stop("forced native failure"),
		fast_beta_regression_with_var_cpp = function(...) stop("forced native failure"),
		fast_ols_cpp = function(...) { ols_calls <<- ols_calls + 1L; stop("not expected") },
		fast_ols_with_var_cpp = function(...) { ols_calls <<- ols_calls + 1L; stop("not expected") },
		.package = "EDI")
	expect_warning(f1 <- fast_beta_regression(X, y), "not estimable")
	expect_true(all(is.na(f1$b)) && length(f1$b) == 2L && is.na(f1$phi))
	expect_warning(f2 <- fast_beta_regression_with_var(X, y), "fast_beta_regression_with_var_cpp failed")
	expect_true(all(is.na(c(f2$b, f2$phi, f2$ssq_b_j, f2$ssq_b_2))))
	expect_identical(calls$n, 0L)
	expect_identical(ols_calls, 0L)
})

test_that("ZOIB Bayesian-bootstrap draw: the interior beta part is the native weighted kernel; failure is nonestimable, never betareg", {
	skip_if_not_installed("betareg")
	set.seed(15)
	n = 120
	des = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
	X = data.frame(x1 = stats::rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	y = stats::plogis(0.2 + 0.4 * des$get_w() + 0.5 * X$x1 + stats::rnorm(n, sd = 0.6))
	y[sample.int(n, 10)] = 0
	y[sample.int(n, 8)] = 1
	des$add_all_subject_responses(y)
	inf = InferencePropZeroOneInflatedBetaRegr$new(des, verbose = FALSE)
	suppressWarnings(inf$compute_estimate())
	wts = fallback_bb_draw(inf)
	calls = count_calls("betareg", "betareg")
	expect_true(is.finite(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
	local_mocked_bindings(fast_beta_regression_weighted_cpp = function(...) stop("forced native failure"), .package = "EDI")
	expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)))
	expect_identical(fallback_weighted_reason(inf), "zoib_weighted_beta_fit_failed")
	expect_identical(calls$n, 0L)
})
