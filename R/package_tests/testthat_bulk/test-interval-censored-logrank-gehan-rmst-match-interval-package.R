library(testthat)
library(EDI)

# Interval-censored LogRank, Gehan-Wilcox and RMST against the interval package (ictest(),
# icfit()). Moved 2026-12-15 from the CRAN test files test-logrank-gehan-wilcox-general-censoring.R,
# test-logrank-interval-censored-sign-convention.R and test-rmst-user-settable-tau.R: interval is
# no longer in Suggests, and R CMD check warns about any interval:: call under tests/ ("'::' or
# ':::' import not declared from: 'interval'"), even behind skip_if_not_installed(). The CRAN files
# keep the checks that need no reference package. Orientation fixes: v1.0.6-TODO-71 (LogRank),
# v1.0.6-TODO-75 (Gehan-Wilcox).

make_interval_censored_design = function(seed, n = 300L, g = 0.5){
	set.seed(seed)
	X = data.frame(x1 = rnorm(n))
	des = DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = des$get_w()
	true_time = rexp(n, rate = 0.15 * exp(0.4 * w))
	y_L = floor(true_time / g) * g
	y_R = y_L + g
	des$add_all_subject_responses(y_Ls = y_L, y_Rs = y_R)
	list(des = des, w = w, y_L = y_L, y_R = y_R)
}

make_icen_logrank_design = function(seed, n = 120L, g = 0.5, first_arm = 0L){
	# draw until subject 1 is in the requested arm, so the test exercises the
	# ordering that used to flip the sign
	repeat {
		set.seed(seed)
		X = data.frame(x1 = rnorm(n))
		des = DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
		w = des$get_w()
		if (w[1L] == first_arm) break
		seed = seed + 1L
	}
	true_time = rexp(n, rate = 0.15 * exp(1.2 * w))
	y_L = floor(true_time / g) * g
	y_R = y_L + g
	des$add_all_subject_responses(y_Ls = y_L, y_Rs = y_R)
	list(des = des, w = w, y_L = y_L, y_R = y_R)
}

test_that("InferenceSurvivalLogRank matches direct interval::ictest() under interval censoring", {
	skip_if_not_installed("interval")
	setup = make_interval_censored_design(seed = 3003L)
	inf = InferenceSurvivalLogRank$new(setup$des, verbose = FALSE)
	priv = inf$.__enclos_env__$private
	expect_true(isTRUE(priv$has_general_censoring))

	est = inf$compute_estimate()
	pv = edi_result_strip(inf$compute_pval(procedure = edi_asymp(test = "log_rank")))
	ci = inf$compute_ci(procedure = edi_wald())

	fit_direct = interval::ictest(setup$y_L, setup$y_R, setup$w, scores = "logrank1")
	# ictest()'s estimate is "arm in row 1 minus the other"; EDI reports
	# treatment minus control (v1.0.6-TODO-71)
	expect_equal(est, mean(fit_direct$scores[setup$w == 1]) - mean(fit_direct$scores[setup$w == 0]))
	expect_equal(pv, as.numeric(fit_direct$p.value))
	expect_true(all(is.finite(ci)))
})

test_that("InferenceSurvivalGehanWilcox matches direct interval::ictest() under interval censoring", {
	skip_if_not_installed("interval")
	setup = make_interval_censored_design(seed = 3004L)
	inf = InferenceSurvivalGehanWilcox$new(setup$des, verbose = FALSE)
	priv = inf$.__enclos_env__$private
	expect_true(isTRUE(priv$has_general_censoring))

	est = inf$compute_estimate()
	pv = edi_result_strip(inf$compute_pval(procedure = edi_asymp(test = "native")))
	ci = inf$compute_ci(procedure = edi_asymp(test = "native"))

	fit_direct = interval::ictest(setup$y_L, setup$y_R, setup$w, scores = "wmw")
	# ictest()'s estimate is "arm in row 1 minus the other"; EDI reports
	# treatment minus control (v1.0.6-TODO-75)
	expect_equal(est, mean(fit_direct$scores[setup$w == 1]) - mean(fit_direct$scores[setup$w == 0]))
	expect_equal(pv, as.numeric(fit_direct$p.value))
	expect_true(all(is.finite(ci)))
})

test_that("InferenceSurvivalLogRank interval-censored estimate and p-value match ictest() whichever arm comes first", {
	skip_if_not_installed("interval")
	for (first_arm in c(0L, 1L)) {
		setup = make_icen_logrank_design(seed = 11700L, first_arm = first_arm)
		inf = InferenceSurvivalLogRank$new(setup$des, verbose = FALSE)
		est = inf$compute_estimate()
		fit = interval::ictest(setup$y_L, setup$y_R, setup$w, scores = "logrank1")
		t_minus_c = mean(fit$scores[setup$w == 1]) - mean(fit$scores[setup$w == 0])
		expect_equal(est, t_minus_c, tolerance = 1e-10)
		expect_equal(
			edi_result_strip(inf$compute_pval(procedure = edi_asymp(test = "log_rank"))),
			as.numeric(fit$p.value)
		)
	}
})

test_that("RMST Turnbull path integrates interval::icfit()'s NPMLE exactly to tau", {
	skip_if_not_installed("interval")
	set.seed(7)
	n = 200L
	des = DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	tt = rexp(n, rate = 0.15 * exp(0.4 * w))
	y_L = floor(tt / 0.5) * 0.5
	y_R = y_L + 0.5
	des$add_all_subject_responses(y_Ls = y_L, y_Rs = y_R)
	inf = InferenceSurvivalRestrictedMeanDiff$new(des, verbose = FALSE, tau = 3)
	est = inf$compute_estimate()
	ref_arm = function(idx){
		fit = interval::icfit(y_L[idx], y_R[idx])
		o = order(fit$intmap[1, ]); L = fit$intmap[1, o]; s = 1 - cumsum(fit$pf[o])
		t_ = c(0, L); s_ = c(1, s); k = t_ < 3
		sum(s_[k] * (c(t_[k][-1L], 3) - t_[k]))
	}
	expect_equal(est, ref_arm(w == 1) - ref_arm(w == 0), tolerance = 1e-10)
})
