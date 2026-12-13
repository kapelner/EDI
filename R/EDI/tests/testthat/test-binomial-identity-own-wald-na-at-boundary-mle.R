# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md TODO-26; DECISION-v1.0.6-TODO-371 / DECISION-v1.0.7-TODO-7b)
# DECISION-v1.0.7-TODO-7b, covered by DECISION-v1.1.0-TODO-294l (v1.0.7-TODO-7 part (c)): at a covariate-adjusted
# boundary MLE (some fitted probability within 1e-6 of 0 or 1, the edi_binomial_mle_n_on_boundary() rule of the
# class's boundary warning and of InferenceIncidLogBinomial) InferenceIncidBinomialIdentityRiskDiff's own Wald
# (se = "class_default") p-value and confidence interval are NA with reason "wald_mle_on_parameter_space_boundary",
# as edi_wald(se = <"classical", HC, CR>) already were, with a classed warning (edi_wald_mle_boundary_unavailable)
# pointing to the likelihood-ratio test / interval. The estimate and its SE are unchanged. In a five-covariate null
# study the adjusted Wald rejected 13.7% of boundary fits at n = 50. The unadjusted (treatment-only) model's
# exact-zero / exact-one arm keeps its Wald numbers (that rule is set separately).

biw_collect = function(expr) {
	cls = character(); msg = character()
	value = withCallingHandlers(force(expr), warning = function(w) {
		cls <<- c(cls, class(w)[1L]); msg <<- c(msg, conditionMessage(w))
		invokeRestart("muffleWarning")
	})
	list(value = value, classes = cls, messages = msg)
}

biw_cl = "InferenceIncidBinomialIdentityRiskDiff"

test_that("adjusted boundary MLE: the own Wald CI and p-value are NA with the boundary reason; estimate and SE kept", {
	skip_on_cran()
	inf = rse_glm_new(biw_cl, rse_glm_pair_design(biw_cl))
	est = suppressWarnings(inf$compute_estimate())
	expect_true(is.finite(est))
	priv = inf$.__enclos_env__$private
	mod = priv$cached_mod
	expect_gt(ncol(mod$X), 2L)
	expect_gte(EDI:::edi_binomial_mle_n_on_boundary(mod$X, mod$b, "identity"), 1L)

	cond = tryCatch(edi_result_strip(inf$compute_pval(procedure = edi_wald(se = "class_default"))), edi_wald_mle_boundary_unavailable = function(w) w)
	expect_s3_class(cond, "edi_wald_mle_boundary_unavailable")
	expect_identical(cond$testing_type, "wald")
	expect_identical(cond$substitute, "lik_ratio")
	expect_gte(cond$n_on_boundary, 1L)
	expect_match(conditionMessage(cond), "lik_ratio", fixed = TRUE)

	# the class's own Wald: since hc_sandwich_standard_errors_all_classes.md TODO-10 the default edi_wald(se = "class_default") is HC2 / CR2
	# (its boundary NA is test-binomial-identity-wald-sandwich-na-at-boundary-mle.R)
	for (p in list(edi_wald(se = "class_default"))) {
		got = biw_collect(list(
			ci = edi_result_strip(if (is.null(p)) inf$compute_ci() else inf$compute_ci(procedure = p)),
			ci90 = edi_result_strip(if (is.null(p)) inf$compute_ci(alpha = 0.1) else inf$compute_ci(alpha = 0.1, procedure = p)),
			p = edi_result_strip(if (is.null(p)) inf$compute_pval() else inf$compute_pval(procedure = p)),
			p_d = edi_result_strip(if (is.null(p)) inf$compute_pval(delta = 0.1) else inf$compute_pval(delta = 0.1, procedure = p))
		))
		expect_identical(unname(got$value$ci), c(NA_real_, NA_real_))
		expect_identical(names(got$value$ci), c("2.5%", "97.5%"))
		expect_identical(unname(got$value$ci90), c(NA_real_, NA_real_))
		expect_true(is.na(got$value$p))
		expect_true(is.na(got$value$p_d))
		expect_true("edi_wald_mle_boundary_unavailable" %in% got$classes)
	}
	cv = priv$cached_values
	expect_identical(cv$procedure_failure_reason[["wald"]], "wald_mle_on_parameter_space_boundary")
	expect_match(cv$wald_unavailable_reason, "boundary of the parameter space", fixed = TRUE)
	expect_identical(inf$compute_estimate(), est)
	expect_true(is.finite(as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = "class_default"))))))
	expect_false(inf$is_nonestimable())
})

test_that("adjusted boundary MLE: the marginal-estimand Wald is NA too; the likelihood-ratio interval stays finite", {
	skip_on_cran()
	inf = rse_glm_new(biw_cl, rse_glm_pair_design(biw_cl))
	got = biw_collect(list(
		ci = edi_result_strip(inf$compute_ci(procedure = edi_wald(se = "class_default"), estimand = "marginal_mean_diff")),
		p = edi_result_strip(inf$compute_pval(procedure = edi_wald(se = "class_default"), estimand = "marginal_mean_diff"))
	))
	expect_true(all(is.na(got$value$ci)))
	expect_true(is.na(got$value$p))
	expect_true("edi_wald_mle_boundary_unavailable" %in% got$classes)
	lr = biw_collect(edi_result_strip(inf$compute_ci(procedure = edi_asymp(test = "lik_ratio"))))
	expect_true(all(is.finite(lr$value)))
	expect_false("edi_wald_mle_boundary_unavailable" %in% lr$classes)
})

test_that("the boundary NA is silent inside a resampling operation but still NA", {
	skip_on_cran()
	inf = rse_glm_new(biw_cl, rse_glm_pair_design(biw_cl))
	suppressWarnings(inf$compute_estimate())
	priv = inf$.__enclos_env__$private
	priv$active_resampling_operation = "jackknife"
	got = biw_collect(edi_result_strip(inf$compute_pval(procedure = edi_wald(se = "class_default"))))
	priv$active_resampling_operation = NULL
	expect_true(is.na(got$value))
	expect_false("edi_wald_mle_boundary_unavailable" %in% got$classes)
})

test_that("interior MLE: the own Wald is unchanged and there is no boundary-NA warning", {
	skip_on_cran()
	inf = rse_glm_new(biw_cl, rse_glm_unit_design(biw_cl))
	got = biw_collect(list(
		est = inf$compute_estimate(),
		ci = edi_result_strip(inf$compute_ci(procedure = edi_wald(se = "class_default"))),
		p = edi_result_strip(inf$compute_pval(procedure = edi_wald(se = "class_default")))
	))
	expect_false("edi_wald_mle_boundary_unavailable" %in% got$classes)
	se = inf$.__enclos_env__$private$cached_values$s_beta_hat_T
	expect_equal(unname(got$value$ci), got$value$est + c(-1, 1) * stats::qnorm(0.975) * se, tolerance = 1e-12)
	expect_equal(got$value$p, 2 * stats::pnorm(-abs(got$value$est / se)), tolerance = 1e-12)
	expect_null(inf$.__enclos_env__$private$cached_values$procedure_failure_reason[["wald"]])
})

test_that("unadjusted model with an exact-zero arm keeps its Wald numbers (that rule is separate)", {
	skip_on_cran()
	set.seed(1L); n = 30L
	w = rep(0:1, n / 2L)
	y = ifelse(w == 1, stats::rbinom(n, 1L, 0.4), 0)
	des = DesignFixedTestFixture$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = stats::rnorm(n)))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	inf = InferenceIncidBinomialIdentityRiskDiff$new(des, model_formula = ~ 1, verbose = FALSE)
	got = biw_collect(list(
		ci = edi_result_strip(inf$compute_ci(procedure = edi_wald(se = "class_default"))),
		p = edi_result_strip(inf$compute_pval(procedure = edi_wald(se = "class_default")))
	))
	mod = inf$.__enclos_env__$private$cached_mod
	expect_gte(EDI:::edi_binomial_mle_n_on_boundary(mod$X, mod$b, "identity"), 1L)
	expect_true(all(is.finite(got$value$ci)))
	expect_true(is.finite(got$value$p))
	expect_false("edi_wald_mle_boundary_unavailable" %in% got$classes)
})

# DECISION-v1.1.0-TODO-294p (b): the 294l edi_wald(se = <classical, HC, CR>) boundary NA gets the same unadjusted
# exemption as the own Wald, so every SE type follows one rule: an intercept + treatment fit whose boundary is a 0% /
# 100% arm is not withheld by the boundary rule (the adjusted-fit NA of 294l is unchanged).
test_that("unadjusted model with an exact-zero arm: classical and HC types are not withheld by the boundary rule either", {
	skip_on_cran()
	set.seed(1L); n = 30L
	w = rep(0:1, n / 2L)
	y = ifelse(w == 1, stats::rbinom(n, 1L, 0.4), 0)
	des = DesignFixedTestFixture$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = stats::rnorm(n)))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	inf = InferenceIncidBinomialIdentityRiskDiff$new(des, model_formula = ~ 1, verbose = FALSE)
	for (se in c("classical", "HC0", "HC1")) {
		got = biw_collect(list(
			ci = edi_result_strip(inf$compute_ci(procedure = edi_wald(se = se))),
			p = edi_result_strip(inf$compute_pval(procedure = edi_wald(se = se)))
		))
		reason = inf$.__enclos_env__$private$cached_values$procedure_failure_reason
		expect_false(identical(unname(unlist(reason)), "wald_mle_on_parameter_space_boundary") &&
			!all(is.finite(got$value$ci)), info = se)
		expect_true(all(is.finite(got$value$ci)), info = se)
		expect_true(is.finite(got$value$p), info = se)
	}
})
