# v1.1.0-TODO-299 Phase 2, family (a) (unified_procedure_api.md §4b, plan TODO-7b,
# DECISION-v1.1.0-TODO-299a): one-sided p-values for the Wald, score, gradient and likelihood-ratio
# tests (signed z / t and signed roots) and the parametric bootstrap (signed LR root, reflected
# estimate); refusals for the Bartlett variants, the native / log-rank tests and the combined
# model-plus-design tests; test_statistic() of these p-values.

one_sided_triplet = function(inf, spec, delta = 0) {
	c(two = as.numeric(inf$compute_pval(delta = delta, procedure = spec)),
		greater = as.numeric(inf$compute_pval(delta = delta, procedure = spec, alternative = "greater")),
		less = as.numeric(inf$compute_pval(delta = delta, procedure = spec, alternative = "less")))
}

test_that("Wald and the signed likelihood roots: p_greater + p_less = 1 and 2 min = p_two", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")
	logit = unified_api_fixture_object("InferenceIncidLogRegr")
	cases = list(list(ols, edi_wald()), list(logit, edi_wald()), list(logit, edi_asymp(test = "score")),
		list(logit, edi_asymp(test = "lik_ratio")), list(logit, edi_asymp(test = "gradient")))
	for (cs in cases) {
		p = one_sided_triplet(cs[[1]], cs[[2]], delta = 0.1)
		expect_true(all(is.finite(p)), info = format(cs[[2]]))
		expect_equal(unname(p["greater"] + p["less"]), 1, tolerance = 1e-10, info = format(cs[[2]]))
		expect_equal(unname(2 * min(p["greater"], p["less"])), unname(p["two"]), tolerance = 1e-10, info = format(cs[[2]]))
	}
})

test_that("direction consistency: 'greater' and 'less' move in opposite directions as delta crosses the estimate", {
	skip_on_cran()
	logit = unified_api_fixture_object("InferenceIncidLogRegr")
	est = as.numeric(logit$compute_estimate())
	for (sp in list(edi_wald(), edi_asymp(test = "score"), edi_asymp(test = "lik_ratio"), edi_asymp(test = "gradient"))) {
		below = one_sided_triplet(logit, sp, delta = est - 1.5)
		above = one_sided_triplet(logit, sp, delta = est + 1.5)
		# the estimate is above delta = est - 1.5: evidence for "greater"
		expect_lt(below["greater"], 0.5)
		expect_gt(below["less"], 0.5)
		expect_gt(above["greater"], 0.5)
		expect_lt(above["less"], 0.5)
		expect_lt(below["greater"], above["greater"])
	}
	ols = unified_api_fixture_object("InferenceContinOLS")
	est = as.numeric(ols$compute_estimate())
	expect_lt(one_sided_triplet(ols, edi_wald(), est - 1)["greater"], one_sided_triplet(ols, edi_wald(), est + 1)["greater"])
})

test_that("duality with the interval: the one-sided p-value at a CI endpoint is alpha / 2", {
	skip_on_cran()
	logit = unified_api_fixture_object("InferenceIncidLogRegr")
	for (sp in list(edi_wald(), edi_asymp(test = "lik_ratio"), edi_asymp(test = "score"))) {
		ci = as.numeric(logit$compute_ci(alpha = 0.1, procedure = sp))
		expect_equal(as.numeric(logit$compute_pval(delta = ci[1], procedure = sp, alternative = "greater")), 0.05, tolerance = 1e-4, info = format(sp))
		expect_equal(as.numeric(logit$compute_pval(delta = ci[2], procedure = sp, alternative = "less")), 0.05, tolerance = 1e-4, info = format(sp))
	}
})

test_that("the jackknife-Wald gives one-sided p-values from its own signed statistic", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")
	sp = edi_wald(se = edi_jackknife())
	p = one_sided_triplet(ols, sp, delta = 0.2)
	expect_equal(unname(p["greater"] + p["less"]), 1, tolerance = 1e-10)
	expect_equal(unname(2 * min(p["greater"], p["less"])), unname(p["two"]), tolerance = 1e-10)
	st = test_statistic(ols$compute_pval(delta = 0.2, procedure = sp))
	expect_true(st$name %in% c("z", "t"))
	expect_equal(unname(p["greater"]), if (is.finite(st$df)) stats::pt(st$statistic, st$df, lower.tail = FALSE) else stats::pnorm(st$statistic, lower.tail = FALSE), tolerance = 1e-8)
})

test_that("the parametric bootstrap: single tails of the signed LR root and of the reflected estimate", {
	skip_on_cran()
	logit = unified_api_fixture_object("InferenceIncidLogRegr")
	B = 39L
	for (stat in c("lik_ratio", "estimate")) {
		sp = edi_param_bootstrap(statistic = stat, B = B, seed = 7L)
		p = one_sided_triplet(logit, sp)
		expect_true(all(is.finite(p)), info = stat)
		expect_true(all(p > 0 & p <= 1), info = stat)
		# (1 + count) / (1 + n) tails: they overlap by the +1 corrections (and ties) only
		expect_gte(unname(p["greater"] + p["less"]), 1)
		expect_lte(unname(p["greater"] + p["less"]), 1 + 3 / (B + 1))
	}
	# the estimate statistic's two-sided p-value is twice the smaller of the same two tails
	sp = edi_param_bootstrap(statistic = "estimate", B = B, seed = 7L)
	p = one_sided_triplet(logit, sp)
	expect_equal(unname(p["two"]), min(1, 2 * min(p["greater"], p["less"])), tolerance = 1e-12)
	# the LR statistic: the observed signed root has the estimate's sign
	st = test_statistic(logit$compute_pval(procedure = edi_param_bootstrap(statistic = "lik_ratio", B = B, seed = 7L), alternative = "greater"))
	expect_identical(st$name, "LR")
	expect_equal(st$signed_root^2, st$statistic, tolerance = 1e-8)
	expect_identical(sign(st$signed_root), sign(as.numeric(logit$compute_estimate())))
	# the two-sided call is the 1.0.x method's result (the replicate draws are unchanged)
	logit$set_seed(7L)
	expect_equal(as.numeric(logit$compute_pval(procedure = edi_param_bootstrap(statistic = "lik_ratio", B = B, seed = 7L))),
		edi_test_removed_method(logit, "compute_lik_ratio_bootstrap_two_sided_pval")(B = B), tolerance = 1e-12)
})

test_that("Bartlett tests and native tests without a signed statistic refuse one-sided p-values; two-sided is unchanged", {
	skip_on_cran()
	logit = unified_api_fixture_object("InferenceIncidLogRegr")
	err = tryCatch(logit$compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett_approx", B = 19L, seed = 1L), alternative = "greater"), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_match(conditionMessage(err), "one_sided_not_supported")
	nat = unified_api_fixture_object("InferenceIncidNewcombeRiskDiff")
	skip_if(is.null(nat), "no Newcombe fixture")
	err = tryCatch(nat$compute_pval(procedure = edi_asymp(test = "native"), alternative = "less"), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_match(conditionMessage(err), "one_sided_not_supported")
	expect_true(is.finite(as.numeric(nat$compute_pval(procedure = edi_asymp(test = "native")))))
})

test_that("model-free class tests give direction-consistent one-sided p-values from their own signed statistics", {
	skip_on_cran()
	# family (d)'s private$unified_one_sided_pval() protocol, reached through edi_wald() / edi_asymp()
	cases = list(list("InferenceSurvivalLogRank", edi_asymp(test = "log_rank")), list("InferenceSurvivalGehanWilcox", edi_asymp(test = "native")),
		list("InferenceSurvivalKMDiff", edi_asymp(test = "native")), list("InferenceAllSimpleWilcox", edi_wald()))
	n_run = 0L
	for (cs in cases) {
		inf = suppressWarnings(unified_api_fixture_object(cs[[1]]))
		if (is.null(inf)) next
		p = tryCatch(suppressWarnings(one_sided_triplet(inf, cs[[2]])), error = function(e) NULL)
		if (is.null(p)) next
		n_run = n_run + 1L
		st = test_statistic(suppressWarnings(inf$compute_pval(procedure = cs[[2]], alternative = "greater")))
		expect_true(all(is.finite(p)), info = cs[[1]])
		expect_true(is.list(st) && is.finite(st$statistic), info = cs[[1]])
		# the larger the signed statistic, the smaller p_greater and the larger p_less
		if (st$statistic > 0) expect_lt(p["greater"], p["less"]) else if (st$statistic < 0) expect_gt(p["greater"], p["less"])
		# continuous references give p_greater + p_less = 1; the continuity-corrected ones exceed 1 slightly
		expect_gte(unname(p["greater"] + p["less"]), 1 - 1e-10)
		expect_lte(unname(p["greater"] + p["less"]), 1.2)
	}
	expect_gt(n_run, 0L)
})

test_that("a jackknife-Wald computed on the class's own scale refuses one-sided p-values", {
	skip_on_cran()
	nb = suppressWarnings(unified_api_fixture_object("InferenceCountHurdlePoisson"))
	skip_if(is.null(nb), "no hurdle fixture")
	err = tryCatch(suppressWarnings(nb$compute_pval(procedure = edi_wald(se = edi_jackknife()), alternative = "greater")), error = function(e) e)
	skip_if(!inherits(err, "condition"), "the class uses the shared jackknife-Wald")
	expect_s3_class(err, "edi_unsupported_procedure")
})

test_that("a class whose p-values combine the model and a design Wald test refuses one-sided p-values", {
	skip_on_cran()
	pois = unified_api_fixture_object("InferenceCountPoisson")
	# the class's own Wald (the default edi_wald() is the HC2 sandwich since hc_sandwich_standard_errors_all_classes.md
	# TODO-10, a plain Wald test, which has one-sided p-values)
	for (sp in list(edi_wald(se = "class_default"), edi_asymp(test = "lik_ratio"))) {
		err = tryCatch(pois$compute_pval(procedure = sp, alternative = "greater"), error = function(e) e)
		expect_s3_class(err, "edi_unsupported_procedure")
		expect_match(conditionMessage(err), "one_sided_not_supported")
		expect_true(is.finite(as.numeric(pois$compute_pval(procedure = sp))))
	}
})

test_that("test_statistic(): Wald z / t with df, likelihood statistics with df 1 and their signed roots", {
	skip_on_cran()
	logit = unified_api_fixture_object("InferenceIncidLogRegr")
	p = logit$compute_pval(delta = 0.1, procedure = edi_wald())
	st = test_statistic(p)
	expect_true(st$name %in% c("z", "t"))
	expect_equal(as.numeric(p), if (is.finite(st$df)) 2 * stats::pt(-abs(st$statistic), st$df) else 2 * stats::pnorm(-abs(st$statistic)), tolerance = 1e-10)
	for (tt in c("score", "gradient", "lik_ratio")) {
		p = logit$compute_pval(delta = 0.1, procedure = edi_asymp(test = tt))
		st = test_statistic(p)
		expect_identical(st$df, 1, info = tt)
		expect_identical(st$name, c(score = "score", gradient = "gradient", lik_ratio = "LR")[[tt]])
		expect_equal(as.numeric(p), stats::pchisq(st$statistic, 1, lower.tail = FALSE), tolerance = 1e-10, info = tt)
		expect_equal(st$signed_root^2, st$statistic, tolerance = 1e-10, info = tt)
		expect_identical(sign(st$signed_root), sign(as.numeric(logit$compute_estimate()) - 0.1), info = tt)
	}
	p = logit$compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett_approx", B = 19L, seed = 1L))
	st = test_statistic(p)
	expect_identical(st$name, "LR (Bartlett-corrected)")
	expect_null(st$signed_root)
	expect_equal(as.numeric(p), stats::pchisq(st$statistic, 1, lower.tail = FALSE), tolerance = 1e-10)
})
