# InferenceSurvivalLogRank's asymptotic (Wald) two-sided p-value is the inversion of its Wald interval. That
# interval is the symmetric z interval estimate +/- z * SE, so the alpha that puts delta on its boundary is the
# z p-value 2 * pnorm(-|estimate - delta| / SE) in closed form. It used to be found by stats::uniroot() over
# alpha (tolerance 1e-6, floored at machine epsilon); it is now computed directly.

logrank_wald_fixture = function(seed = 3L, n = 60L) {
	set.seed(seed)
	des = DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	y = rexp(n, exp(0.5 * w))
	dead = rbinom(n, 1, 0.8)
	des$add_all_subject_responses(ifelse(dead == 1, y, NA_real_), ifelse(dead == 1, NA_real_, y), ifelse(dead == 1, NA_real_, Inf))
	inf = InferenceSurvivalLogRank$new(des, verbose = FALSE)
	inf$num_cores = 1L
	inf
}

test_that("log-rank Wald p-value is the closed-form inversion of its Wald interval, without uniroot", {
	inf = logrank_wald_fixture()
	priv = inf$.__enclos_env__$private
	est = as.numeric(inf$compute_estimate())
	skip_if_not(is.finite(est))
	priv$compute_shared()
	se = priv$cached_values$s_beta_hat_T
	skip_if_not(is.finite(se) && se > 0)
	testthat::local_mocked_bindings(uniroot = function(...) stop("stats::uniroot called"), .package = "stats")
	for (delta in c(0, est, est + 0.3, est - 1)) {
		p = priv$compute_asymp_two_sided_pval_private(delta)
		expect_equal(p, 2 * stats::pnorm(-abs(est - delta) / se), tolerance = 1e-12)
		if (p > 1e-10 && p < 1 - 1e-10) {
			# delta sits on the boundary of the 1 - p interval
			ci = priv$compute_asymp_confidence_interval_private(alpha = p)
			expect_equal(min(abs(ci - delta)), 0, tolerance = 1e-8)
		}
	}
	expect_identical(priv$compute_asymp_two_sided_pval_private(est), 1)
})
