# DECISION-v1.0.7-TODO-240 (owner ruling 2026-11-29, option (b) plus a warning):
# when only a nuisance coefficient of InferenceSurvivalCoxPHRegr diverges (a
# covariate level with no events), the treatment estimate and its Wald SE are
# reported, as survival::coxph() does, with an edi_coxph_nuisance_diverged_warning
# naming the column on every public call that uses the fit (never per resampling
# draw). The SE comes from the generalized inverse of the information matrix and is
# NA, with a reason, when the treatment variance is not stable.

coxph_nuisance_diverged_fixture = function(seed = 20261126, n = 80) {
	set.seed(seed)
	w = rep(c(0, 1), each = n / 2)
	x1 = rnorm(n)
	dead = rbinom(n, 1, 0.7)
	# x_rare = 1 only for censored subjects: the level has no events, so the partial
	# likelihood is monotone in its coefficient; the treatment coefficient is fine.
	x_rare = as.numeric(dead == 0 & runif(n) < 0.5)
	y = rexp(n, rate = exp(0.3 * w + 0.2 * x1))
	des = DesignFixedBernoulli$new(n = n, response_type = "survival")
	des$add_all_subjects_to_experiment(data.frame(x1 = x1, x_rare = x_rare))
	des$assign_w_to_all_subjects(w_precomputed = w)
	des$add_all_subject_responses(
		ys = ifelse(dead == 1, y, NA),
		y_Ls = ifelse(dead == 1, NA, y),
		y_Rs = ifelse(dead == 1, NA, Inf)
	)
	list(des = des, data = data.frame(y = y, dead = dead, w = w, x1 = x1, x_rare = x_rare))
}

count_nuisance_warnings = function(expr) {
	caught = list()
	value = withCallingHandlers(expr, warning = function(cnd) {
		if (inherits(cnd, "edi_coxph_nuisance_diverged_warning")) caught[[length(caught) + 1L]] <<- cnd
		invokeRestart("muffleWarning")
	})
	list(value = value, warnings = caught)
}

test_that("a nuisance level with no events: finite treatment estimate and SE matching survival::coxph, plus the warning", {
	skip_if_not_installed("survival")
	f = coxph_nuisance_diverged_fixture()
	ref = suppressWarnings(survival::coxph(survival::Surv(y, dead) ~ w + x1 + x_rare, data = f$data, ties = "breslow"))
	inf = InferenceSurvivalCoxPHRegr$new(f$des)

	res = count_nuisance_warnings(inf$compute_estimate())
	expect_equal(res$value, unname(coef(ref)["w"]), tolerance = 1e-6)
	expect_length(res$warnings, 1L)
	expect_identical(res$warnings[[1L]]$columns, "x_rare")
	expect_true(abs(res$warnings[[1L]]$coefficients[["x_rare"]]) > 20)
	expect_match(conditionMessage(res$warnings[[1L]]), "treatment estimate is still reported", fixed = TRUE)
	expect_false(inf$is_nonestimable("estimate"))

	# Wald: the SE is the generalized-inverse treatment variance, equal to survival's.
	ci = count_nuisance_warnings(edi_result_strip(inf$compute_ci(procedure = edi_wald())))
	expect_length(ci$warnings, 1L)
	se_ref = sqrt(vcov(ref)["w", "w"])
	expect_equal(inf$.__enclos_env__$private$cached_values$s_beta_hat_T, se_ref, tolerance = 1e-6)
	expect_equal(unname(ci$value), unname(coef(ref)["w"]) + c(-1, 1) * stats::qnorm(0.975) * se_ref, tolerance = 1e-6)
	pv = count_nuisance_warnings(edi_result_strip(inf$compute_pval(procedure = edi_wald())))
	expect_length(pv$warnings, 1L)
	expect_equal(pv$value, 2 * stats::pnorm(-abs(unname(coef(ref)["w"]) / se_ref)), tolerance = 1e-6)

	# A second call on the same object warns again (once per call, not once per object).
	again = count_nuisance_warnings(inf$compute_estimate())
	expect_length(again$warnings, 1L)

	# The likelihood-ratio p-value is the profile likelihood's, as in survival.
	lr = count_nuisance_warnings(edi_result_strip(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio", variance = "model"))))
	expect_length(lr$warnings, 1L)
	ref0 = suppressWarnings(survival::coxph(survival::Surv(y, dead) ~ x1 + x_rare, data = f$data, ties = "breslow"))
	expect_equal(lr$value, stats::pchisq(2 * (ref$loglik[2L] - ref0$loglik[2L]), 1, lower.tail = FALSE), tolerance = 1e-4)
})

test_that("resampling calls warn once per call, not once per draw, and keep the draws", {
	f = coxph_nuisance_diverged_fixture()
	inf = InferenceSurvivalCoxPHRegr$new(f$des)
	# v1.1.0-TODO-299: explicit seeds (the 1.0.x call with object seed 1 gives the identical interval and draws);
	# the draws come from the result, not the object's cache (the verbs run on a work object).
	boot = count_nuisance_warnings(inf$compute_ci(procedure = edi_bootstrap(B = 99, seed = 1L)))
	expect_length(boot$warnings, 1L)
	expect_true(all(is.finite(boot$value)))
	draws = resampled_draws(boot$value)
	expect_true(sum(is.finite(draws)) >= 95L)
	rand = count_nuisance_warnings(inf$compute_pval(procedure = edi_randomization(r = 39, seed = 2L, statistic = "estimate")))
	expect_length(rand$warnings, 1L)
	expect_true(is.finite(rand$value))
})

test_that("the generalized-inverse treatment variance is NA, with a reason, when the treatment is in the flat direction", {
	gv = EDI:::cox_partial_likelihood_treatment_variance_generalized
	# Nuisance-only flat direction: the treatment variance is the inverse of its own block.
	info_ok = matrix(c(4, 1, 0, 1, 3, 0, 0, 0, 1e-14), 3, 3)
	res = gv(info_ok)
	expect_null(res$reason)
	expect_equal(res$var, solve(info_ok[1:2, 1:2])[1, 1], tolerance = 1e-10)
	# The flat direction loads on the treatment: not identified.
	info_bad = matrix(c(1, 1, 1, 1), 2, 2)
	res_bad = gv(info_bad)
	expect_true(is.na(res_bad$var))
	expect_identical(res_bad$reason, "coxph_treatment_variance_not_identified")
	expect_identical(gv(matrix(NA_real_, 2, 2))$reason, "coxph_treatment_variance_information_unavailable")
})

test_that("an unstable treatment variance gives an NA Wald SE with its reason, keeping the estimate", {
	f = coxph_nuisance_diverged_fixture()
	inf = InferenceSurvivalCoxPHRegr$new(f$des)
	local_mocked_bindings(cox_partial_likelihood_treatment_variance_generalized = function(...)
		list(var = NA_real_, reason = "coxph_treatment_variance_unstable"))
	# v1.1.0-TODO-305: compute_ci(edi_wald()) is NA with the fit's reason (it used to be a finite interval
	# from the plain inverse of the near-singular information while the SE was flagged unavailable).
	res = count_nuisance_warnings(inf$compute_ci(procedure = edi_wald()))
	expect_true(all(is.na(edi_result_strip(res$value))))
	expect_identical(attr(res$value, "nonestimable_reason", exact = TRUE),
		"standard error is unavailable (coxph_treatment_variance_unstable)")
	expect_length(res$warnings, 1L)
	expect_match(conditionMessage(res$warnings[[1L]]), "coxph_treatment_variance_unstable", fixed = TRUE)
	expect_true(is.finite(edi_result_strip(suppressWarnings(inf$compute_estimate()))))
	expect_identical(inf$get_nonestimable_reason(), "coxph_treatment_variance_unstable")
})
