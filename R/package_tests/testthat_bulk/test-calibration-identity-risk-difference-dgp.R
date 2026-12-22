# v1.0.7-TODO-272 (owner ruling DECISION-v1.0.7-TODO-272 (c), 2026-12-15): the calibration study gives
# InferenceIncidBinomialIdentityRiskDiff identity-link incidence data (CAL_DGP_BY_CLASS, dgp "incidence_identity":
# P(y = 1) = 0.29 + 0.065 eta) instead of the default logistic data, on which its covariate-adjusted MLE sat on the
# 0 <= X b <= 1 boundary and its score / LR / gradient tests were oversized. The probabilities must stay inside
# [0.01, 0.99] at every study effect without the clamp binding, the effects must be on the class's own scale, and the
# truths table must hold the class's risk difference.

library(testthat)

idrd_cal_dir = function() {
	dir = normalizePath(testthat::test_path(), mustWork = FALSE)
	for (i in 1:8) {
		d = file.path(dir, "R", "package_tests", "calibration")
		if (file.exists(file.path(d, "calibration_study_common.R"))) return(d)
		dir = dirname(dir)
	}
	NA_character_
}
cal_dir = idrd_cal_dir()
skip_if(is.na(cal_dir), "calibration scripts not found")
edi_ok = requireNamespace("EDI", quietly = TRUE)
env = NULL
if (edi_ok) {
	env = new.env()
	env$script_dir = cal_dir
	suppressPackageStartupMessages(library(EDI))
	# calibration_study_common.R source()s the fast-tier file into the global environment; load it here too so the
	# dgp helpers and constants are fields of env.
	sys.source(file.path(cal_dir, "calibration_fast_tier_common.R"), envir = env)
	sys.source(file.path(cal_dir, "calibration_study_common.R"), envir = env)
}
idrd_class = "InferenceIncidBinomialIdentityRiskDiff"

test_that("the identity-link class maps to the identity-link dgp and the other incidence classes do not", {
	skip_if_not(edi_ok, "EDI not installed")
	expect_identical(env$cal_class_dgp(idrd_class), "incidence_identity")
	expect_identical(env$cal_class_dgp("InferenceIncidLogBinomial"), "incidence_log")
	expect_identical(env$cal_class_dgp(c("InferenceIncidLogRegr", "InferenceIncidModifiedPoisson")), c("default", "default"))
	# Effects on the class's own scale: the study's power effects are rescaled, the sign check's large effect too.
	expect_equal(env$cal_dgp_effect(1, "incidence_identity", study = TRUE), 3.263)
	expect_equal(env$cal_dgp_effect(1, "incidence_identity") * env$CAL_INCID_IDENTITY_SLOPE, 0.20)
	expect_equal(env$cal_dgp_effect(0, "incidence_identity", study = TRUE), 0)
})

test_that("identity-link probabilities stay within the guards at every study effect", {
	skip_if_not(edi_ok, "EDI not installed")
	raw_p = function(eta) env$CAL_INCID_IDENTITY_INTERCEPT + env$CAL_INCID_IDENTITY_SLOPE * eta
	set.seed(272)
	X = env$cal_study_gen_X(50000L)
	eta = env$cal_study_base_eta(X)
	effects = env$cal_study_effects_table()
	p0 = raw_p(eta)
	floor = env$CAL_INCID_IDENTITY_FLOOR
	cap = env$CAL_INCID_IDENTITY_CAP
	expect_true(all(p0 > floor & p0 < cap))
	for (n in c(50L, 200L, 1000L)) for (lab in c("power20", "power50", "power80")) {
		e = env$cal_dgp_effect(env$cal_study_effect("incidence", n, lab, effects), "incidence_identity", study = TRUE)
		p1 = raw_p(eta + e)
		expect_true(all(p1 > floor & p1 < cap), info = paste(n, lab))
	}
	# The fast tier's p = 2 predictor at the sign check's large effect.
	X2 = env$cal_gen_X(50000L)
	eta2 = 0.5 * X2$x1 + 0.5 * X2$x2
	p_sign = raw_p(eta2 + env$cal_dgp_effect(env$CAL_SIGN_EFFECT[["incidence"]], "incidence_identity"))
	expect_true(all(raw_p(eta2) > floor & p_sign < cap))
})

test_that("the study's potential outcomes follow the identity-link model", {
	skip_if_not(edi_ok, "EDI not installed")
	set.seed(2721)
	n = 40000L
	X = env$cal_study_gen_X(n)
	e = env$cal_dgp_effect(env$cal_study_effect("incidence", 50L, "power80"), "incidence_identity", study = TRUE)
	po = env$cal_study_potential_outcomes("incidence", X, e, dgp = "incidence_identity")
	expect_true(all(po$y0$ys %in% 0:1) && all(po$y1$ys %in% 0:1))
	eta = env$cal_study_base_eta(X)
	expect_equal(mean(po$y0$ys), mean(env$CAL_INCID_IDENTITY_INTERCEPT + env$CAL_INCID_IDENTITY_SLOPE * eta), tolerance = 0.01)
	# Risk difference between the potential outcomes = slope x effect (no clamping).
	expect_equal(mean(po$y1$ys) - mean(po$y0$ys), env$CAL_INCID_IDENTITY_SLOPE * e, tolerance = 0.02)
	# Linear in the covariates: the identity-link least-squares slope on x1 is CAL_STUDY_COEF x slope.
	fit = stats::lm.fit(cbind(1, X$x1, X$x2, X$x3, as.integer(X$x4) - 1L, as.integer(X$x5) - 1L), po$y0$ys)
	expect_equal(unname(fit$coefficients[2:6]), rep(env$CAL_STUDY_COEF * env$CAL_INCID_IDENTITY_SLOPE, 5L), tolerance = 0.01)
})

test_that("the truths table holds the class's risk difference at each power cell", {
	skip_if_not(edi_ok, "EDI not installed")
	tr = env$cal_study_truths_table()
	skip_if(is.null(tr), "no truths table")
	tr = tr[tr$inf_class == idrd_class, ]
	expect_identical(nrow(tr), 24L) # n 50 / 200 x 3 effects x prob_T 0.2 / 0.5 x `~1` / `~.`
	expect_true(all(tr$k_ok == tr$k))
	rd = env$CAL_INCID_IDENTITY_SLOPE * env$cal_dgp_effect(tr$beta_T, "incidence_identity", study = TRUE)
	# Identity link, no interaction: the conditional and marginal risk differences coincide with slope x effect.
	expect_true(all(abs(tr$estimand_true - rd) < 0.01), info = paste(round(tr$estimand_true - rd, 4), collapse = " "))
})
