# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md TODO-10): edi_wald(se = "auto", df = "auto"), the
# default Wald procedure, resolves to the ruled robust type of DECISION-v1.1.0-TODO-294 (and -294d, -295) on the
# classes whose tier has shipped it, read from the robust-SE registry (se_type_default / df_type_default on a design
# without clusters, cr_type_default / cr_df_type_default on a cluster or KK-pair design):
#   tier 1 (least squares): HC2 with the Bell-McCaffrey df; tier 2 (GLM, G-computation): HC2 on the weighted hat
#   matrix with the normal reference; on cluster designs both: CR2 (= CR2b) with the Bell-McCaffrey df;
#   InferenceAllSimpleMeanDiffPooledVar keeps its pooled SE ("classical", t(n - p)).
# Every other class keeps its own SE ("class_default") until its tier ships, and se = "class_default" still gives
# the 1.0.x numbers (test-robust-se-tier1/2-class-default-unchanged.R pin those).

rse_default_expect_same = function(inf, sp_auto, sp_explicit, info) {
	g = function(fn) tryCatch(suppressWarnings(as.numeric(fn())), error = function(e) structure(NA_real_, error = conditionMessage(e)))
	pairs = list(
		se = function(sp) inf$compute_se(procedure = sp),
		ci = function(sp) inf$compute_ci(procedure = sp, alpha = 0.05),
		ci10 = function(sp) inf$compute_ci(procedure = sp, alpha = 0.1),
		pval0 = function(sp) inf$compute_pval(procedure = sp),
		pval_greater = function(sp) inf$compute_pval(procedure = sp, alternative = "greater"))
	for (nm in names(pairs)) {
		a = g(function() pairs[[nm]](sp_auto)); b = g(function() pairs[[nm]](sp_explicit))
		expect_null(attr(a, "error"), info = paste(info, nm))
		expect_equal(a, b, tolerance = 1e-12, info = paste(info, nm))
	}
	# compute_ci() / compute_pval() / compute_se() with no procedure use the same default where the class's
	# default procedure is the Wald one (InferencePropGCompMeanDiff's default interval and test are its native
	# asymptotic procedure, which se does not change)
	if (!identical(procedure_used(suppressWarnings(inf$compute_ci()))$family, "wald")) return(invisible())
	expect_equal(g(function() inf$compute_se()), g(function() inf$compute_se(procedure = sp_explicit)), tolerance = 1e-12, info = paste(info, "no-procedure se"))
	expect_equal(g(function() inf$compute_ci()), g(function() inf$compute_ci(procedure = sp_explicit)), tolerance = 1e-12, info = paste(info, "no-procedure ci"))
	expect_equal(g(function() inf$compute_pval()), g(function() inf$compute_pval(procedure = sp_explicit)), tolerance = 1e-12, info = paste(info, "no-procedure pval"))
}

rse_default_expected = function(cl, clustered) {
	e = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES[[cl]]
	# DECISION-v1.1.0-TODO-295: the pooled SE; on a cluster design the class's own Wald (same pooled numbers, with its
	# cluster-independence warning)
	if (identical(cl, "InferenceAllSimpleMeanDiffPooledVar")) return(if (clustered) c(se = "class_default", df = "class_default") else c(se = "classical", df = "residual"))
	if (clustered) return(c(se = "CR2b", df = "bell_mccaffrey"))
	# DECISION-v1.1.0-TODO-294t (c): its own Welch interval on a design without clusters
	if (identical(cl, "InferenceAllSimpleAverageDiff")) return(c(se = "class_default", df = "class_default"))
	c(se = "HC2", df = if (identical(e$sandwich_fit, "ols")) "bell_mccaffrey" else "normal")
}

rse_default_check = function(cl, des, clustered, info) {
	inf = rse_glm_new(cl, des)
	want = rse_default_expected(cl, clustered)
	p = suppressWarnings(inf$compute_pval(procedure = edi_wald()))
	used = procedure_used(p)$args
	expect_identical(used$se, want[["se"]], info = paste(info, "resolved se"))
	expect_identical(used$df, want[["df"]], info = paste(info, "resolved df"))
	rse_default_expect_same(inf, edi_wald(), edi_wald(se = want[["se"]], df = want[["df"]]), info)
}

test_that("the registry records the ruled default: HC2 for tiers 1-2, CR2 on clusters, PooledVar classical", {
	props = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES
	for (nm in names(props)) {
		e = props[[nm]]
		for (f in c("se_type_default", "df_type_default", "cr_type_default", "cr_df_type_default")) {
			expect_true(is.character(e[[f]]) && length(e[[f]]) == 1L, info = paste(nm, f))
		}
		ok = c(e$hc_types_applicable, e$cr_types_applicable, "classical", e$robust_se_current)
		expect_true(is.na(e$se_type_default) || e$se_type_default %in% ok, info = nm)
		expect_true(is.na(e$cr_type_default) || e$cr_type_default %in% ok, info = nm)
		expect_identical(is.na(e$se_type_default), identical(e$robust_se_current, "none"), info = nm)
		if (is.na(e$sandwich_fit)) {
			# not shipped: the class's own SE
			expect_identical(e$se_type_default, if (identical(e$robust_se_current, "none")) NA_character_ else e$robust_se_current, info = nm)
			expect_true(is.na(e$cr_type_default), info = nm)
			next
		}
		if (identical(e$sandwich_fit, "cluster")) {
			# v1.1.0-TODO-294 TODO-6 / TODO-10 (tier-4 flip): tier 4 keeps its own SE on a design without clusters
			# (edi_unified_wald_auto_se() resolves its robust_se_current to "class_default"); on KK pairs / clusters CR2b
			# with the Bell-McCaffrey df where it has the H_gg blocks, else CR1 with t(G - 1); InferenceCountPoissonKKGEE
			# keeps its own Wald while DECISION-v1.1.0-TODO-334 is pending
			# and InferenceCountKKGLMM its max(model SE, one-step jackknife SE) (DECISION-v1.1.0-TODO-294ak)
			expect_identical(e$se_type_default, e$robust_se_current, info = nm)
			if (nm %in% c("InferenceCountPoissonKKGEE", "InferenceCountKKGLMM")) {
				expect_true(is.na(e$cr_type_default), info = nm)
			} else if ("CR2b" %in% e$cr_types_supported) {
				expect_identical(c(e$cr_type_default, e$cr_df_type_default), c("CR2b", "bell_mccaffrey"), info = nm)
			} else {
				expect_identical(c(e$cr_type_default, e$cr_df_type_default), c("CR1", "clusters"), info = nm)
			}
			next
		}
		if (e$sandwich_fit %in% c("likelihood", "m_estimator")) {
			# v1.1.0-TODO-294 TODO-5 / TODO-10 (tier-3 flip): HC1 + normal; CR1 + t(G - 1) on cluster / KK-pair designs
			expect_identical(unlist(e[c("se_type_default", "df_type_default", "cr_type_default", "cr_df_type_default")], use.names = FALSE),
				c("HC1", "normal", "CR1", "clusters"), info = nm)
			next
		}
		if (identical(nm, "InferenceAllSimpleMeanDiffPooledVar")) {
			# DECISION-v1.1.0-TODO-295: the one tier-1 class whose default is not HC2
			expect_identical(unlist(e[c("se_type_default", "df_type_default", "cr_type_default", "cr_df_type_default")], use.names = FALSE),
				c("classical", "residual", "pooled", "class_default"))
			next
		}
		if (identical(nm, "InferenceAllSimpleAverageDiff")) {
			# DECISION-v1.1.0-TODO-294t (c): its own Welch interval on unit designs, CR2 on cluster designs
			expect_identical(unlist(e[c("se_type_default", "df_type_default")], use.names = FALSE), c("unpooled", "class_default"))
		} else {
			expect_identical(e$se_type_default, "HC2", info = nm)
			expect_identical(e$df_type_default, if (identical(e$sandwich_fit, "ols")) "bell_mccaffrey" else "normal", info = nm)
		}
		expect_identical(e$cr_type_default, "CR2b", info = nm)
		expect_identical(e$cr_df_type_default, "bell_mccaffrey", info = nm)
	}
	shipped = names(Filter(function(e) e$sandwich_fit %in% c("ols", "glm"), props))
	expect_length(shipped, 18L)
	expect_setequal(names(Filter(function(e) e$sandwich_fit %in% c("ols", "glm") && !identical(e$se_type_default, "HC2"), props)),
		c("InferenceAllSimpleMeanDiffPooledVar", "InferenceAllSimpleAverageDiff"))
})

test_that("tier 1: edi_wald() equals the ruled type (HC2 + Bell-McCaffrey; CR2 + Bell-McCaffrey on clusters and pairs)", {
	skip_on_cran()
	for (cl in names(RSE_LIN_CLASSES)) {
		rt = RSE_LIN_CLASSES[[cl]]
		rse_default_check(cl, rse_lin_unit_design(rt), FALSE, paste(cl, "unit"))
		rse_default_check(cl, rse_lin_cluster_design(rt), TRUE, paste(cl, "cluster"))
		if (identical(rt, "continuous")) rse_default_check(cl, rse_lin_pair_design(), TRUE, paste(cl, "pair"))
	}
})

test_that("tier 2: edi_wald() equals the ruled type (HC2 + normal; CR2 + Bell-McCaffrey on clusters and pairs)", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	for (cl in names(RSE_GLM_CLASSES)) for (dk in c("unit", "cluster", "pair")) {
		if (paste(cl, dk, sep = "__") %in% RSE_GLM_BOUNDARY_CASES) next
		rse_default_check(cl, rse_glm_design(cl, dk), !identical(dk, "unit"), paste(cl, dk))
	}
	# InferenceCountNegBin (theta held at its estimate, DECISION-v1.1.0-TODO-294f / -294n)
	for (dk in c("unit", "cluster")) {
		d = rse_glm_data(dk)
		des = if (identical(dk, "unit")) {
			rse_glm_fill(DesignFixedTestFixture$new(n = nrow(d), response_type = "count", verbose = FALSE), data.frame(x = d$x), d$w, d$yc)
		} else {
			rse_glm_fill(DesignFixedCluster$new(n = nrow(d), response_type = "count", cluster_col = "cl", verbose = FALSE),
				data.frame(x = d$x, z = d$z, cl = factor(d$cl)), d$w, d$yc)
		}
		rse_default_check("InferenceCountNegBin", des, identical(dk, "cluster"), paste("InferenceCountNegBin", dk))
	}
})

test_that("on the boundary-MLE pair fits the ruled default is NA, as every sandwich type (DECISION-v1.1.0-TODO-294l)", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	for (cl in c("InferenceIncidLogBinomial", "InferenceIncidBinomialIdentityRiskDiff")) {
		inf = rse_glm_new(cl, rse_glm_design(cl, "pair"))
		expect_identical(procedure_used(suppressWarnings(inf$compute_pval()))$args$se, "CR2b", info = cl)
		expect_true(is.na(suppressWarnings(inf$compute_se())), info = cl)
		expect_true(all(is.na(suppressWarnings(inf$compute_ci()))), info = cl)
	}
})

test_that("se = \"class_default\" still gives the class's own SE, which differs from the new default", {
	skip_on_cran()
	inf = rse_lin_new("InferenceContinOLS", rse_lin_unit_design("continuous"))
	m = stats::lm(y ~ w + x, data = rse_lin_unit_data())
	expect_equal(as.numeric(inf$compute_se(procedure = edi_wald(se = "class_default"))), summary(m)$coefficients["w", 2], tolerance = 1e-8)
	expect_equal(as.numeric(inf$compute_se(procedure = edi_wald(se = "classical"))), summary(m)$coefficients["w", 2], tolerance = 1e-8)
	expect_equal(as.numeric(inf$compute_se()), sqrt(sandwich::vcovHC(m, type = "HC2")["w", "w"]), tolerance = 1e-8)
	expect_false(isTRUE(all.equal(as.numeric(inf$compute_se()), summary(m)$coefficients["w", 2], tolerance = 1e-6)))
})

test_that("classes whose tier has not shipped keep their own SE under edi_wald()", {
	skip_on_cran()
	# (InferencePropBetaRegr and InferenceCountHurdlePoisson shipped with tier 3, v1.1.0-TODO-294 TODO-5: their default is
	# HC1, test-robust-se-df-parity-likelihood-tier.R)
	for (case in list(
		list(cl = "InferenceContinQuantileRegr", rt = "continuous"),
		list(cl = "InferenceAllSimpleWilcox", rt = "continuous"),
		list(cl = "InferenceOrdinalRidit", rt = "ordinal"))) {
		des = unified_api_fixture_design(case$rt)
		inf = suppressWarnings(suppressMessages(get(case$cl, envir = asNamespace("EDI"))$new(des, verbose = FALSE)))
		p = tryCatch(suppressWarnings(inf$compute_pval(procedure = edi_wald())), error = function(e) NULL)
		if (is.null(p)) next # the class has no Wald procedure on this fixture
		expect_identical(procedure_used(p)$args$se, "class_default", info = case$cl)
		expect_identical(procedure_used(p)$args$df, "class_default", info = case$cl)
	}
})

test_that("a non-raw estimate type keeps the type's own Wald procedure as the default", {
	g = function(e) tryCatch(e, error = function(err) err)
	expect_identical(EDI:::edi_unified_wald_auto_se(NULL, list(), "bias_corrected")$se, "class_default")
	inf = rse_lin_new("InferenceContinOLS", rse_lin_unit_design("continuous"))
	sup = EDI:::edi_unified_class_support(inf) %||% EDI:::edi_unified_live_support(inf)
	expect_identical(EDI:::edi_unified_wald_auto_se(inf, sup, "raw"), list(se = "HC2", df = "bell_mccaffrey"))
	expect_identical(EDI:::edi_unified_wald_auto_se(inf, sup, "some_other_type")$se, "class_default")
})

test_that("a non-conditional estimand keeps the class's own Wald procedure as the default", {
	skip_on_cran()
	expect_identical(EDI:::edi_unified_wald_auto_se(NULL, list(), "raw", "marginal_mean_diff")$se, "class_default")
	o = unified_api_fixture_object("InferenceCountPoisson")
	skip_if(is.null(o), "InferenceCountPoisson fixture unavailable")
	m = suppressWarnings(o$compute_ci(estimand = "marginal_mean_diff"))
	expect_identical(procedure_used(m)$args$se, "class_default")
	expect_equal(as.numeric(m), as.numeric(suppressWarnings(o$compute_ci(estimand = "marginal_mean_diff", procedure = edi_wald(se = "class_default")))), tolerance = 1e-12)
	expect_identical(procedure_used(suppressWarnings(o$compute_ci()))$args$se, "HC2")
})
