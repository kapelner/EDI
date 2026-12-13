# DECISION-v1.1.0-TODO-294g (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md design point 4 and
# TODO-2): a numeric df (Inf included) and df = "normal" go with every `se` of edi_wald(), including the class's
# own SE (se = "class_default") and the jackknife SE. Such a call is a plain Wald test / interval on the estimate
# scale, estimate -/+ q * SE with q from t(df) (the normal for Inf / "normal"), in place of the class's own
# reference distribution; compute_se() does not read df, and df = "class_default" / "auto" keep the class's own
# reference distribution. The named df rules stay refused with the class's own SE.
# Since hc_sandwich_standard_errors_all_classes.md TODO-10 the default edi_wald() (and compute_se()) is the ruled robust
# type on the tier-1 / tier-2 classes, so the class's own SE is named explicitly here: edi_wald(se = "class_default").

wxd_classes = c(InferenceContinOLS = "continuous", InferenceIncidLogRegr = "incidence", InferenceCountPoisson = "count",
	InferenceSurvivalCoxPHRegr = "survival")

wxd_q = function(df, alpha = 0.05) if (is.numeric(df) && is.finite(df)) stats::qt(1 - alpha / 2, df) else stats::qnorm(1 - alpha / 2)
wxd_p = function(z, df, alternative = "two.sided") {
	F = if (is.numeric(df) && is.finite(df)) function(x) stats::pt(x, df) else stats::pnorm
	switch(alternative, two.sided = 2 * F(-abs(z)), greater = 1 - F(z), less = F(z))
}

test_that("class SE with a numeric / normal df: CI and p-value are the plain Wald of compute_estimate() and compute_se()", {
	skip_on_cran()
	for (cl in names(wxd_classes)) {
		inf = unified_api_fixture_object(cl, wxd_classes[[cl]])
		expect_false(is.null(inf), info = cl)
		est = as.numeric(inf$compute_estimate())
		se = as.numeric(inf$compute_se(procedure = edi_wald(se = "class_default")))
		expect_true(is.finite(est) && is.finite(se) && se > 0, info = cl)
		own_ci = as.numeric(inf$compute_ci(procedure = edi_wald(se = "class_default")))
		for (df in list(7.5, 30, Inf, "normal")) {
			sp = edi_wald(se = "class_default", df = df)
			info = paste(cl, format(df))
			# compute_se() does not read df
			expect_identical(as.numeric(inf$compute_se(procedure = sp)), se, info = info)
			q = wxd_q(df)
			ci = inf$compute_ci(procedure = sp)
			expect_equal(as.numeric(ci), c(est - q * se, est + q * se), tolerance = 1e-12, info = info)
			expect_identical(procedure_used(ci)$args$se, "class_default", info = info)
			expect_identical(procedure_used(ci)$args$df, df, info = info)
			ci90 = inf$compute_ci(alpha = 0.1, procedure = sp)
			expect_equal(as.numeric(ci90), est + c(-1, 1) * wxd_q(df, 0.1) * se, tolerance = 1e-12, info = info)
			for (alt in c("two.sided", "greater", "less")) {
				pv = inf$compute_pval(delta = 0.1, alternative = alt, procedure = sp)
				z = (est - 0.1) / se
				expect_equal(as.numeric(pv), wxd_p(z, df, alt), tolerance = 1e-12, info = paste(info, alt))
				st = test_statistic(pv)
				expect_equal(st$statistic, z, tolerance = 1e-12, info = info)
				expect_equal(st$df, if (identical(df, "normal")) Inf else df, info = info)
				expect_identical(st$name, if (is.numeric(df) && is.finite(df)) "t" else "z", info = info)
			}
		}
		# df = "class_default" (and "auto") is still the class's own interval, untouched by the explicit-df calls
		expect_identical(as.numeric(inf$compute_ci(procedure = edi_wald(se = "class_default", df = "class_default"))), own_ci, info = cl)
		expect_identical(as.numeric(inf$compute_ci(procedure = edi_wald(se = "class_default", df = "auto"))), own_ci, info = cl)
		# Inf and "normal" are the same reference
		expect_identical(as.numeric(inf$compute_ci(procedure = edi_wald(se = "class_default", df = Inf))),
			as.numeric(inf$compute_ci(procedure = edi_wald(se = "class_default", df = "normal"))), info = cl)
	}
})

test_that("the class's own reference distribution is replaced: a t(df) interval differs from the class's, a normal one matches a normal class", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS", "continuous")
	own = as.numeric(ols$compute_ci(procedure = edi_wald(se = "class_default")))
	# OLS uses t(n - p); the normal reference gives a narrower interval with the same centre and SE
	nrm = as.numeric(ols$compute_ci(procedure = edi_wald(se = "class_default", df = "normal")))
	expect_equal(mean(nrm), mean(own), tolerance = 1e-12)
	expect_lt(diff(nrm), diff(own))
	# logistic regression's own Wald is already the normal: df = "normal" reproduces it
	lr = unified_api_fixture_object("InferenceIncidLogRegr", "incidence")
	expect_equal(as.numeric(lr$compute_ci(procedure = edi_wald(se = "class_default", df = "normal"))), as.numeric(lr$compute_ci(procedure = edi_wald(se = "class_default"))), tolerance = 1e-12)
	expect_equal(as.numeric(lr$compute_pval(procedure = edi_wald(se = "class_default", df = Inf))), as.numeric(lr$compute_pval(procedure = edi_wald(se = "class_default"))), tolerance = 1e-12)
	# memoization keys on df: two df give two results, each reproduced on a repeat call
	a = as.numeric(ols$compute_ci(procedure = edi_wald(se = "class_default", df = 5)))
	b = as.numeric(ols$compute_ci(procedure = edi_wald(se = "class_default", df = 50)))
	expect_false(isTRUE(all.equal(a, b)))
	expect_identical(as.numeric(ols$compute_ci(procedure = edi_wald(se = "class_default", df = 5))), a)
	expect_identical(as.numeric(ols$compute_ci(procedure = edi_wald(se = "class_default", df = 50))), b)
})

test_that("jackknife SE with a numeric / normal df: centred at the jackknife-Wald's estimate, half-width q * jackknife SE", {
	skip_on_cran()
	for (cl in c("InferenceContinOLS", "InferenceIncidLogRegr", "InferenceSurvivalCoxPHRegr")) {
		inf = unified_api_fixture_object(cl, wxd_classes[[cl]])
		se_j = as.numeric(inf$compute_se(procedure = edi_wald(se = "jackknife")))
		own = inf$compute_ci(procedure = edi_wald(se = "jackknife"))
		centre = mean(as.numeric(own))
		expect_true(is.finite(se_j) && se_j > 0, info = cl)
		# the fixture's jackknife unit is the observation, whose own reference is the normal
		expect_equal(diff(as.numeric(own)) / 2, stats::qnorm(0.975) * se_j, tolerance = 1e-10, info = cl)
		expect_equal(as.numeric(inf$compute_ci(procedure = edi_wald(se = "jackknife", df = "normal"))), as.numeric(own), tolerance = 1e-12, info = cl)
		for (df in list(4, 12.5)) {
			sp = edi_wald(se = "jackknife", df = df)
			expect_identical(as.numeric(inf$compute_se(procedure = sp)), se_j, info = cl)
			ci = inf$compute_ci(procedure = sp)
			expect_equal(as.numeric(ci), centre + c(-1, 1) * stats::qt(0.975, df) * se_j, tolerance = 1e-12, info = paste(cl, df))
			pv = inf$compute_pval(procedure = sp)
			expect_equal(as.numeric(pv), 2 * stats::pt(-abs(centre / se_j), df), tolerance = 1e-12, info = paste(cl, df))
			pg = inf$compute_pval(alternative = "greater", procedure = sp)
			expect_equal(as.numeric(pg), stats::pt(centre / se_j, df, lower.tail = FALSE), tolerance = 1e-12, info = paste(cl, df))
		}
	}
})

# v1.1.0-TODO-294 (DECISION-v1.1.0-TODO-294j, ruling (c)): on the two g-computation risk-ratio classes an explicit
# df builds the Wald on the log scale, as their own Wald and the sandwich SE types do: centre log(RR), SE(log RR) =
# compute_se() / RR (compute_se() stays the delta-method SE of the ratio), interval exp(log RR -/+ q * SE / RR),
# statistic (log RR - log delta) / (SE / RR). The other classes whose own interval is not estimate -/+ q * SE keep
# the plain Wald (accepted as built).
test_that("risk-ratio classes: an explicit df gives the log-scale Wald, exponentiated, with SE(log RR) = compute_se() / RR", {
	skip_on_cran()
	for (cl in c("InferenceIncidGCompRiskRatio", "InferenceIncidKKGCompRiskRatio")) {
		inf = unified_api_fixture_object(cl, "incidence")
		expect_false(is.null(inf), info = cl)
		if (is.null(inf)) next
		est = as.numeric(inf$compute_estimate())
		se = as.numeric(inf$compute_se(procedure = edi_wald(se = "class_default")))
		expect_true(is.finite(est) && est > 0 && is.finite(se) && se > 0, info = cl)
		se_log = se / est
		own_ci = as.numeric(inf$compute_ci(procedure = edi_wald(se = "class_default")))
		own_p = as.numeric(inf$compute_pval(procedure = edi_wald(se = "class_default")))
		for (df in list(20, 7.5, Inf, "normal")) {
			sp = edi_wald(se = "class_default", df = df)
			info = paste(cl, format(df))
			# compute_se() does not read df and stays on the ratio scale
			expect_identical(as.numeric(inf$compute_se(procedure = sp)), se, info = info)
			q = wxd_q(df)
			ci = as.numeric(inf$compute_ci(procedure = sp))
			expect_equal(ci, exp(log(est) + c(-1, 1) * q * se_log), tolerance = 1e-10, info = info)
			expect_gt(ci[1L], 0)
			# not symmetric about the estimate on the ratio scale; symmetric about log(RR)
			expect_gt(abs((ci[2L] - est) - (est - ci[1L])), 1e-8 * est)
			expect_equal(mean(log(ci)), log(est), tolerance = 1e-10, info = info)
			ci90 = as.numeric(inf$compute_ci(alpha = 0.1, procedure = sp))
			expect_equal(ci90, exp(log(est) + c(-1, 1) * wxd_q(df, 0.1) * se_log), tolerance = 1e-10, info = info)
			for (alt in c("two.sided", "greater", "less")) {
				z = log(est) / se_log
				pv = inf$compute_pval(alternative = alt, procedure = sp)
				expect_equal(as.numeric(pv), wxd_p(z, df, alt), tolerance = 1e-10, info = paste(info, alt))
				st = test_statistic(pv)
				expect_equal(st$statistic, z, tolerance = 1e-10, info = info)
				expect_equal(st$df, if (identical(df, "normal")) Inf else df, info = info)
				expect_identical(st$name, if (is.numeric(df) && is.finite(df)) "t" else "z", info = info)
			}
			# the unified delta = 0 is no effect, RR = 1, i.e. log RR = 0 (a nonzero delta is refused on this scale)
			expect_equal(as.numeric(inf$compute_pval(delta = 0, procedure = sp)), wxd_p(z, df), tolerance = 1e-10, info = info)
		}
		# the class's own Wald is already the normal-reference log-scale interval: df = "normal" reproduces it
		expect_equal(as.numeric(inf$compute_ci(procedure = edi_wald(se = "class_default", df = "normal"))), own_ci, tolerance = 1e-10, info = cl)
		expect_equal(as.numeric(inf$compute_pval(procedure = edi_wald(se = "class_default", df = "normal"))), own_p, tolerance = 1e-10, info = cl)
		# a t(df) interval is wider than the normal one, still above 0
		expect_gt(diff(log(as.numeric(inf$compute_ci(procedure = edi_wald(se = "class_default", df = 5))))), diff(log(own_ci)))
		expect_identical(as.numeric(inf$compute_ci(procedure = edi_wald(se = "class_default", df = "auto"))), own_ci, info = cl)
	}
})

# v1.1.0-TODO-294 (DECISION-v1.1.0-TODO-294o (b)): the risk-ratio classes' jackknife-Wald is built on the log scale
# (edi_rr_jackknife_log_summary(): centre log RR, SE of the log replicates); with an explicit df it keeps that
# construction and only the quantile / reference distribution changes (as DECISION-v1.1.0-TODO-294i for the others).
test_that("risk-ratio classes: jackknife SE with an explicit df keeps the log-scale jackknife-Wald, swapping only the reference", {
	skip_on_cran()
	for (cl in c("InferenceIncidGCompRiskRatio", "InferenceIncidKKGCompRiskRatio")) {
		inf = unified_api_fixture_object(cl, "incidence")
		expect_false(is.null(inf), info = cl)
		if (is.null(inf)) next
		own = as.numeric(inf$compute_ci(procedure = edi_wald(se = "jackknife")))
		own_p = as.numeric(inf$compute_pval(procedure = edi_wald(se = "jackknife")))
		expect_true(all(is.finite(own)) && own[1L] > 0, info = cl)
		centre_log = mean(log(own))
		# the fixture's jackknife unit is the observation, whose own reference is the normal
		se_log = diff(log(own)) / 2 / stats::qnorm(0.975)
		expect_equal(own_p, 2 * stats::pnorm(-abs(centre_log / se_log)), tolerance = 1e-10, info = cl)
		expect_equal(as.numeric(inf$compute_ci(procedure = edi_wald(se = "jackknife", df = "normal"))), own, tolerance = 1e-10, info = cl)
		expect_equal(as.numeric(inf$compute_pval(procedure = edi_wald(se = "jackknife", df = "normal"))), own_p, tolerance = 1e-10, info = cl)
		for (df in list(20, 7.5)) {
			sp = edi_wald(se = "jackknife", df = df)
			info = paste(cl, df)
			ci = as.numeric(inf$compute_ci(procedure = sp))
			expect_equal(ci, exp(centre_log + c(-1, 1) * stats::qt(0.975, df) * se_log), tolerance = 1e-10, info = info)
			expect_gt(ci[1L], 0)
			expect_equal(as.numeric(inf$compute_pval(procedure = sp)), 2 * stats::pt(-abs(centre_log / se_log), df), tolerance = 1e-10, info = info)
			pg = inf$compute_pval(alternative = "greater", procedure = sp)
			expect_equal(as.numeric(pg), stats::pt(centre_log / se_log, df, lower.tail = FALSE), tolerance = 1e-10, info = info)
			expect_equal(test_statistic(pg)$statistic, centre_log / se_log, tolerance = 1e-10, info = info)
		}
	}
})

test_that("classes accepted with the plain Wald (DECISION-v1.1.0-TODO-294j): an explicit df gives estimate -/+ q * SE", {
	skip_on_cran()
	plain = c(InferenceAllSimpleWilcox = "continuous", InferenceCountPoisson = "count", InferenceCountPoissonKKGEE = "count")
	for (cl in names(plain)) {
		inf = unified_api_fixture_object(cl, plain[[cl]])
		expect_false(is.null(inf), info = cl)
		if (is.null(inf)) next
		est = as.numeric(inf$compute_estimate())
		se = as.numeric(inf$compute_se(procedure = edi_wald(se = "class_default")))
		expect_true(is.finite(est) && is.finite(se) && se > 0, info = cl)
		for (df in list(20, "normal")) {
			sp = edi_wald(se = "class_default", df = df)
			info = paste(cl, format(df))
			q = wxd_q(df)
			expect_equal(as.numeric(inf$compute_ci(procedure = sp)), est + c(-1, 1) * q * se, tolerance = 1e-12, info = info)
			expect_equal(as.numeric(inf$compute_pval(delta = 0.1, procedure = sp)), wxd_p((est - 0.1) / se, df), tolerance = 1e-12, info = info)
		}
	}
})

test_that("refusals: the named df rules with the class's own SE, a nonpositive df, a non-raw estimate type, and an off-scale class", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS", "continuous")
	lr = unified_api_fixture_object("InferenceIncidLogRegr", "incidence")
	for (df in c("residual", "bell_mccaffrey", "clusters")) {
		err = tryCatch(ols$compute_ci(procedure = edi_wald(se = "class_default", df = df)), error = function(e) e)
		expect_s3_class(err, "edi_unsupported_procedure")
		expect_identical(err$reason, "wald_se_df_pair_not_supported", info = df)
		err = tryCatch(ols$compute_pval(procedure = edi_wald(se = "jackknife", df = df)), error = function(e) e)
		expect_identical(err$reason, "wald_se_df_pair_not_supported", info = df)
	}
	# a class without a sandwich: the named rules are not offered at all, "normal" is
	err = tryCatch(lr$compute_ci(procedure = edi_wald(se = "class_default", df = "residual")), error = function(e) e)
	expect_identical(err$reason, "wald_df_not_supported")
	expect_true(all(is.finite(as.numeric(lr$compute_ci(procedure = edi_wald(se = "class_default", df = "normal"))))))
	err = tryCatch(ols$compute_ci(procedure = edi_wald(se = "class_default", df = 0)), error = function(e) e)
	expect_s3_class(err, "error")
	# a non-raw estimate type keeps its own Wald procedure only
	ets = setdiff(ols$get_supported_estimate_types(), "raw")
	if (length(ets)) {
		expect_error(ols$compute_ci(procedure = edi_wald(se = "class_default", df = 10), estimate_type = ets[1L]), class = "edi_estimate_type_wald_unsupported")
	}
	# the "Revisit if" clause: a class listed as having its own SE off the estimate scale refuses, naming the scale
	ns = asNamespace("EDI")
	orig = get("EDI_UNIFIED_WALD_OWN_SE_OFF_SCALE", envir = ns)
	unlockBinding("EDI_UNIFIED_WALD_OWN_SE_OFF_SCALE", ns)
	assign("EDI_UNIFIED_WALD_OWN_SE_OFF_SCALE", list(InferenceIncidLogRegr = list(class_default = "the test scale of this fixture")), envir = ns)
	on.exit({ assign("EDI_UNIFIED_WALD_OWN_SE_OFF_SCALE", orig, envir = ns); lockBinding("EDI_UNIFIED_WALD_OWN_SE_OFF_SCALE", ns) })
	fresh = unified_api_fixture_object("InferenceIncidLogRegr", "incidence")
	err = tryCatch(fresh$compute_ci(procedure = edi_wald(se = "class_default", df = 12)), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "wald_explicit_df_se_off_estimate_scale")
	expect_match(conditionMessage(err), "the test scale of this fixture", fixed = TRUE)
	# the class's own reference distribution and the jackknife are unaffected
	expect_true(all(is.finite(as.numeric(fresh$compute_ci(procedure = edi_wald(se = "class_default"))))))
	expect_true(all(is.finite(as.numeric(fresh$compute_ci(procedure = edi_wald(se = "jackknife", df = 12))))))
	# no class is listed today (2026-12-06 survey)
	expect_identical(orig, list())
})

test_that("an unusable class SE gives the Wald NA with a reason, not another procedure", {
	skip_on_cran()
	# An OLS fit whose class SE is missing on these data. (This used InferenceIncidNewcombeRiskDiff, which has no
	# class SE at all; since DECISION-v1.1.0-TODO-299al the validator refuses edi_wald(se = "class_default") there instead.)
	forced = R6::R6Class("InferenceContinOLSNoSE", inherit = InferenceContinOLS, lock_objects = FALSE,
		public = list(compute_estimate = function(estimate_only = FALSE) {
			est = super$compute_estimate(estimate_only = estimate_only)
			private$cached_values$s_beta_hat_T = NA_real_
			est
		}))
	inf = forced$new(unified_api_fixture_design("continuous", "bernoulli"), verbose = FALSE)
	inf$num_cores = 1L
	expect_false(is.finite(suppressWarnings(as.numeric(inf$compute_se(procedure = edi_wald(se = "class_default"))))))
	expect_warning(ci <- inf$compute_ci(procedure = edi_wald(se = "class_default", df = 10)), class = "edi_procedure_na_warning")
	expect_true(all(is.na(as.numeric(ci))))
	expect_true(is.character(attr(ci, "nonestimable_reason")))
})
