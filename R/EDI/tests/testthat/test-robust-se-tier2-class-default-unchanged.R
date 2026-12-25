# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) TODO-4, test 2 for tier 2 (golden first): the GLM
# and G-computation classes' own Wald numbers are unchanged by the edi_wald(se = , df = ) sandwich values. The golden
# fixtures/robust_se_tier2_class_default_golden.R was captured BEFORE the change
# (R/dev_tests/robust_se_df_goldens/capture_tier2_class_default_golden.R, 2026-12-06): edi_wald(se = "class_default",
# df = "class_default") still gives it (since hc_sandwich_standard_errors_all_classes.md TODO-10 the default edi_wald() is the
# ruled robust type instead, test-robust-se-default-is-ruled-robust-type.R), and naming the class's current SE explicitly
# ("classical" on the model-based classes) gives the same SE.

rse_glm_class_default_golden = function() {
	e = new.env()
	sys.source(test_path("fixtures", "robust_se_tier2_class_default_golden.R"), envir = e)
	e$robust_se_tier2_class_default_golden$cases
}

rse_glm_grab = function(fn) tryCatch(suppressWarnings(as.numeric(fn())), error = function(e) structure(NA_real_, error = conditionMessage(e)))

# The two pair fixtures are fits with the maximum on the boundary of the parameter space, found by a constrained search: noise of
# one unit in the last place of the covariates alone moves their estimate and SE by up to 1e-10 (relative), so other compilers
# and math libraries differ by more than 1e-12 (v1.0.7-TODO-294). Every other fixture keeps 1e-12.
RSE_GLM_BOUNDARY_FITS = c("InferenceIncidLogBinomial__pair", "InferenceIncidBinomialIdentityRiskDiff__pair")

rse_glm_expect_same = function(got, want, info) {
	if (is.null(want)) return(invisible()) # a value exempted above (DECISION-v1.1.0-TODO-311d / -311e)
	if (!is.null(attr(want, "error"))) {
		expect_false(is.null(attr(got, "error")), info = info)
		return(invisible())
	}
	expect_equal(as.numeric(got), as.numeric(want), tolerance = if (sub(" .*$", "", info) %in% RSE_GLM_BOUNDARY_FITS) 1e-9 else 1e-12, info = info)
}

test_that("edi_wald(se = \"class_default\", df = \"class_default\") reproduces the pre-change tier-2 golden", {
	skip_on_cran()
	g = rse_glm_class_default_golden()
	expect_length(g, 36L)
	for (key in names(g)) {
		cl = sub("__.*$", "", key); dk = sub("^.*__", "", key)
		gc = g[[key]]
		expect_identical(gc$status, "ok", info = key)
		# DECISION-v1.0.7-TODO-7b (hc_sandwich_standard_errors_all_classes.md TODO-26): the identity-binomial pair fit is
		# a covariate-adjusted boundary MLE, so its own Wald interval and p-values are NA now (the golden predates the
		# ruling and is kept as captured); its estimate and SE are unchanged.
		if (identical(key, "InferenceIncidBinomialIdentityRiskDiff__pair")) {
			for (nm in c("ci", "ci10")) gc[[nm]] = c(NA_real_, NA_real_)
			for (nm in c("pval0", "pval_delta", "pval_greater")) gc[[nm]] = NA_real_
		}
		# DECISION-v1.1.0-TODO-311d / -311e: the probit Wald SE, CI and p-values now use the observed information (the
		# true observed Hessian; the golden used the expected matrix), so they moved slightly; the estimate did not.
		if (identical(cl, "InferenceIncidProbitRegr")) {
			for (nm in c("se", "ci", "ci10", "pval0", "pval_delta", "pval_greater")) gc[[nm]] = NULL
		}
		# DECISION-v1.1.0-TODO-311g: the same for the log- and identity-binomial class SE at an interior MLE (the unit and
		# cluster fits); the pair fits are boundary MLEs, where the SE is unchanged.
		if (key %in% c("InferenceIncidLogBinomial__unit", "InferenceIncidLogBinomial__cluster",
			"InferenceIncidBinomialIdentityRiskDiff__unit", "InferenceIncidBinomialIdentityRiskDiff__cluster")) {
			for (nm in c("se", "ci", "ci10", "pval0", "pval_delta", "pval_greater")) gc[[nm]] = NULL
		}
		for (sp in list(edi_wald(se = "class_default", df = "class_default"))) {
			inf = rse_glm_new(cl, rse_glm_design(cl, dk))
			info = paste(key, format(sp))
			rse_glm_expect_same(rse_glm_grab(function() inf$compute_se(procedure = sp)), gc$se, paste(info, "se"))
			rse_glm_expect_same(rse_glm_grab(function() inf$compute_ci(procedure = sp, alpha = 0.05)), gc$ci, paste(info, "ci"))
			rse_glm_expect_same(rse_glm_grab(function() inf$compute_ci(procedure = sp, alpha = 0.1)), gc$ci10, paste(info, "ci10"))
			rse_glm_expect_same(rse_glm_grab(function() inf$compute_pval(procedure = sp)), gc$pval0, paste(info, "pval0"))
			rse_glm_expect_same(rse_glm_grab(function() inf$compute_pval(procedure = sp, delta = gc$delta)), gc$pval_delta, paste(info, "pval_delta"))
			rse_glm_expect_same(rse_glm_grab(function() inf$compute_pval(procedure = sp, alternative = "greater")), gc$pval_greater, paste(info, "pval_greater"))
			rse_glm_expect_same(rse_glm_grab(function() inf$compute_estimate()), gc$estimate, paste(info, "estimate"))
		}
	}
})

test_that("naming the class's current SE explicitly gives its class-default SE", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	g = rse_glm_class_default_golden()
	for (key in names(g)) {
		cl = sub("__.*$", "", key); dk = sub("^.*__", "", key)
		cur = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES[[cl]]$robust_se_current
		if (!identical(cur, "classical")) next # the HC0 classes: test-robust-se-df-parity-glm.R
		inf = rse_glm_new(cl, rse_glm_design(cl, dk))
		got = rse_glm_grab(function() inf$compute_se(procedure = edi_wald(se = "classical")))
		if (key %in% c("InferenceIncidLogBinomial__pair", "InferenceIncidBinomialIdentityRiskDiff__pair")) {
			# the boundary MLE: every sandwich type is NA there, as the log-binomial class's own Wald interval (TODO-179);
			# the identity-binomial too since DECISION-v1.1.0-TODO-294l (its class_default SE keeps its number)
			expect_true(is.na(got), info = key)
			next
		}
		# DECISION-v1.1.0-TODO-311e / -311g moved the probit and the log- / identity-binomial class SE (at an interior MLE)
		# to the observed information; DECISION-v1.1.0-TODO-311f (a) keeps "classical" at summary(glm())'s expected-
		# information SE there, which is the golden (captured before 311e / 311g), so every key compares to the golden.
		# Probit's golden is its fitter's own SE and "classical" the post-fit sandwich_parts bread: they agree to ~3e-10.
		expect_equal(as.numeric(got), as.numeric(g[[key]]$se), tolerance = if (identical(cl, "InferenceIncidProbitRegr")) 1e-8 else 1e-12, info = key)
	}
})
