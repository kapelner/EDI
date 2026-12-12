# v1.1.0-TODO-305: compute_ci(edi_wald()) / compute_pval(edi_wald()) run the 1.0.x
# compute_wald_confidence_interval() / compute_wald_two_sided_pval(), which take the SE from the class's
# private get_standard_error(). Two classes inherited StandardModelCache's version (the information-matrix
# SE first), so their Wald interval disagreed with compute_se() and with compute_asymp_confidence_interval():
#  - InferencePropZeroOneInflatedBetaRegr under estimand = "marginal_mean_diff" used the conditional
#    coefficient's SE instead of the delta-method SE of the marginal mean difference;
#  - InferenceSurvivalCoxPHRegr with a diverged nuisance coefficient and an unstable treatment variance
#    (DECISION-v1.0.7-TODO-240) gave a finite interval from the plain inverse of the near-singular
#    information instead of NA with the reason coxph_treatment_variance_unstable.
# Each verb interval is now estimate +/- q * compute_se() of the same call, or NA with the SE's reason.

wald_ci_zoib_design = function(seed, n = 250L, endpoints = TRUE) {
	set.seed(seed)
	des = DesignSeqOneByOneBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
	x1 = rnorm(n)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = x1[i]))
	w = des$get_w()
	mu = plogis(0.3 + 0.6 * w + 0.4 * x1)
	y = rbeta(n, mu * 8, (1 - mu) * 8)
	if (endpoints) {
		u = runif(n)
		y[u < plogis(-2 - 0.2 * w)] = 0
		y[u > 1 - plogis(-2 + 0.1 * w)] = 1
	}
	des$add_all_subject_responses(y)
	des
}

test_that("ZOIB marginal_mean_diff: the Wald CI and p-value use the delta-method SE that compute_se() reports", {
	des = wald_ci_zoib_design(11L)
	inf = InferencePropZeroOneInflatedBetaRegr$new(des)
	est = edi_result_strip(inf$compute_estimate(estimand = "marginal_mean_diff"))
	se = edi_result_strip(inf$compute_se(procedure = edi_wald(), estimand = "marginal_mean_diff"))
	expect_true(is.finite(est) && is.finite(se) && se > 0)
	ci = edi_result_strip(inf$compute_ci(procedure = edi_wald(), estimand = "marginal_mean_diff"))
	expect_equal(unname(ci), est + c(-1, 1) * stats::qnorm(0.975) * se, tolerance = 1e-8)
	pv = edi_result_strip(inf$compute_pval(procedure = edi_wald(), estimand = "marginal_mean_diff"))
	expect_equal(pv, 2 * stats::pnorm(-abs(est / se)), tolerance = 1e-8)

	# The two 1.0.x Wald methods agree (they used to differ: [0.0476, 0.1940] vs [-0.0733, 0.3149]).
	old = InferencePropZeroOneInflatedBetaRegr$new(des)
	edi_test_set_estimand(old, "marginal_mean_diff")
	expect_equal(edi_test_removed_method(old, "compute_wald_confidence_interval")(), edi_test_removed_method(old, "compute_asymp_confidence_interval")(), tolerance = 1e-10)
	expect_equal(edi_test_removed_method(old, "compute_wald_two_sided_pval")(), edi_test_removed_method(old, "compute_asymp_two_sided_pval")(), tolerance = 1e-10)
	expect_equal(unname(edi_test_removed_method(old, "compute_wald_confidence_interval")()), unname(ci), tolerance = 1e-8)

	# The conditional estimand is unchanged: the observed-information SE of the treatment coefficient.
	cond = InferencePropZeroOneInflatedBetaRegr$new(des)
	expect_equal(edi_test_removed_method(cond, "compute_wald_confidence_interval")(), edi_test_removed_method(cond, "compute_asymp_confidence_interval")(), tolerance = 1e-10)
})

test_that("ZOIB marginal_mean_diff with no delta-method SE: the Wald CI is NA with the SE's reason, not the conditional SE's interval", {
	# No responses at 0 or 1: the zero / one submodels are degenerate and the marginal delta-method SE is unavailable.
	des = wald_ci_zoib_design(5L, n = 48L, endpoints = FALSE)
	inf = InferencePropZeroOneInflatedBetaRegr$new(des)
	se = suppressWarnings(inf$compute_se(procedure = edi_wald(), estimand = "marginal_mean_diff"))
	skip_if(is.finite(edi_result_strip(se)), "the delta-method SE is available on this fixture")
	ci = suppressWarnings(inf$compute_ci(procedure = edi_wald(), estimand = "marginal_mean_diff"))
	expect_true(all(is.na(edi_result_strip(ci))))
	expect_match(attr(ci, "nonestimable_reason", exact = TRUE), "zoib_marginal_mean_diff", fixed = TRUE)
	pv = suppressWarnings(inf$compute_pval(procedure = edi_wald(), estimand = "marginal_mean_diff"))
	expect_true(is.na(edi_result_strip(pv)))
	old = InferencePropZeroOneInflatedBetaRegr$new(des)
	edi_test_set_estimand(old, "marginal_mean_diff")
	expect_true(all(is.na(suppressWarnings(edi_test_removed_method(old, "compute_wald_confidence_interval")()))))
	expect_true(all(is.na(suppressWarnings(edi_test_removed_method(old, "compute_asymp_confidence_interval")()))))
})

wald_ci_cox_diverged_design = function(seed = 20261126, n = 80) {
	set.seed(seed)
	w = rep(c(0, 1), each = n / 2)
	x1 = rnorm(n)
	dead = rbinom(n, 1, 0.7)
	# x_rare = 1 only for censored subjects: its level has no events, so its coefficient diverges.
	x_rare = as.numeric(dead == 0 & runif(n) < 0.5)
	y = rexp(n, rate = exp(0.3 * w + 0.2 * x1))
	des = DesignFixedBernoulli$new(n = n, response_type = "survival")
	des$add_all_subjects_to_experiment(data.frame(x1 = x1, x_rare = x_rare))
	des$assign_w_to_all_subjects(w_precomputed = w)
	des$add_all_subject_responses(ys = ifelse(dead == 1, y, NA), y_Ls = ifelse(dead == 1, NA, y), y_Rs = ifelse(dead == 1, NA, Inf))
	des
}

test_that("Cox with an unstable treatment variance: every Wald value is NA with coxph_treatment_variance_unstable", {
	des = wald_ci_cox_diverged_design()
	local_mocked_bindings(cox_partial_likelihood_treatment_variance_generalized = function(...)
		list(var = NA_real_, reason = "coxph_treatment_variance_unstable"))
	reason = "standard error is unavailable (coxph_treatment_variance_unstable)"
	inf = InferenceSurvivalCoxPHRegr$new(des)
	ci = suppressWarnings(inf$compute_ci(procedure = edi_wald()))
	expect_true(all(is.na(edi_result_strip(ci))))
	expect_identical(attr(ci, "nonestimable_reason", exact = TRUE), reason)
	pv = suppressWarnings(inf$compute_pval(procedure = edi_wald()))
	expect_true(is.na(edi_result_strip(pv)))
	expect_identical(attr(pv, "nonestimable_reason", exact = TRUE), reason)
	se = suppressWarnings(inf$compute_se(procedure = edi_wald()))
	expect_true(is.na(edi_result_strip(se)))
	expect_identical(attr(se, "nonestimable_reason", exact = TRUE), reason)
	expect_true(is.finite(edi_result_strip(suppressWarnings(inf$compute_estimate()))))

	# The 1.0.x Wald method now matches the 1.0.x asymptotic one (it gave the finite [-0.3244, 0.8044]).
	old = InferenceSurvivalCoxPHRegr$new(des)
	expect_true(all(is.na(suppressWarnings(edi_test_removed_method(old, "compute_wald_confidence_interval")()))))
	expect_identical(old$get_nonestimable_reason(), "coxph_treatment_variance_unstable")
	expect_true(is.na(suppressWarnings(edi_test_removed_method(old, "compute_wald_two_sided_pval")())))
})

test_that("Cox with a diverged nuisance coefficient and a stable treatment variance: the Wald CI is the generalized-inverse interval", {
	des = wald_ci_cox_diverged_design()
	inf = InferenceSurvivalCoxPHRegr$new(des)
	est = edi_result_strip(suppressWarnings(inf$compute_estimate()))
	se = edi_result_strip(suppressWarnings(inf$compute_se(procedure = edi_wald())))
	expect_true(is.finite(se) && se > 0)
	ci = edi_result_strip(suppressWarnings(inf$compute_ci(procedure = edi_wald())))
	expect_equal(unname(ci), est + c(-1, 1) * stats::qnorm(0.975) * se, tolerance = 1e-8)
	old = InferenceSurvivalCoxPHRegr$new(des)
	expect_equal(suppressWarnings(edi_test_removed_method(old, "compute_wald_confidence_interval")()),
		suppressWarnings(edi_test_removed_method(old, "compute_asymp_confidence_interval")()), tolerance = 1e-10)
})
