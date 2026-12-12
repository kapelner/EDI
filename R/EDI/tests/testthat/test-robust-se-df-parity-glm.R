# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) TODO-4: tests 1 and 8 for tier 2. For every GLM /
# G-computation class x design x (se, df) cell, edi_wald(se = , df = ) gives the SE, df, z / t statistic, two-sided
# p-value and 95% CI of the equivalent glm() under summary(glm()), sandwich::vcovHC (weighted hat matrix) / vcovCL,
# clubSandwich::vcovCR / coef_test / linear_contrast and the hand-coded CR2a, with the G-computation effects by the
# delta method (the risk ratio on the log scale). The references are stored in fixtures/robust_se_df_goldens_glm.R
# (generator R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_glm.R), so legs without the
# reference packages still run; where they are installed a second block recomputes them live.
#
# Tolerances: EDI's own fitters stop at their convergence tolerance while the references refit glm() to epsilon
# 1e-14, so the coefficients differ by up to ~1e-8 relative (probit / Poisson / logistic) and ~1e-6 (the constrained
# log- and identity-binomial fitters). SE to 1e-7 and statistic / p / CI to 1e-6 relative (1e-5 for the constrained
# binomials); df to 1e-6. The cells need the fitters' sandwich_parts (plan TODO-14 to TODO-16): on an EDI build
# without them the value checks skip.

rse_glm_goldens = function() {
	e = new.env()
	sys.source(test_path("fixtures", "robust_se_df_goldens_glm.R"), envir = e)
	e$robust_se_df_goldens_glm
}

rse_glm_rel = function(a, b) {
	if (length(a) != 1L || is.na(a)) return(Inf)
	if (is.infinite(a) && is.infinite(b) && sign(a) == sign(b)) return(0)
	abs(a - b) / max(1e-300, abs(b))
}

rse_glm_edi_cell = function(inf, se, df) {
	sp = edi_wald(se = se, df = df)
	s = inf$compute_se(procedure = sp)
	p = inf$compute_pval(procedure = sp)
	ci = inf$compute_ci(procedure = sp, alpha = 0.05)
	st = test_statistic(p)
	list(se = as.numeric(s), df = st$df, statistic = st$statistic, pval = as.numeric(p), ci = as.numeric(ci),
		estimate = as.numeric(inf$compute_estimate()), spec = procedure_used(p))
}

rse_glm_check_table = function(tab, label) {
	objs = list()
	# DECISION-v1.1.0-TODO-294k: InferencePropGCompMeanDiff's "classical" needs the post-fit's dispersion (C++)
	no_phi = !rse_gcomp_dispersion_available()
	for (i in seq_len(nrow(tab))) {
		r = tab[i, ]
		if (no_phi && r$class == "InferencePropGCompMeanDiff" && r$se_type == "classical") next
		inf = objs[[r$case]]
		if (is.null(inf)) inf = objs[[r$case]] = rse_glm_new(r$class, rse_glm_design(r$class, r$design))
		info = sprintf("%s: %s se = %s, df = %s", label, r$case, r$se_type, r$df_type)
		v = rse_glm_edi_cell(inf, r$se_type, r$df_type)
		loose = r$class %in% c("InferenceIncidLogBinomial", "InferenceIncidBinomialIdentityRiskDiff")
		tol_se = if (loose) 1e-5 else 1e-7
		tol = if (loose) 1e-5 else 1e-6
		expect_identical(v$spec$args$se, r$se_type, info = info)
		expect_identical(v$spec$args$df, r$df_type, info = info)
		expect_lt(rse_glm_rel(v$estimate, r$estimate), tol, label = paste(info, "estimate"))
		expect_lt(rse_glm_rel(v$se, r$se), tol_se, label = paste(info, "SE"))
		expect_lt(rse_glm_rel(v$df, r$df), max(tol, 1e-6), label = paste(info, "df"))
		expect_lt(rse_glm_rel(v$statistic, r$statistic), tol, label = paste(info, "statistic"))
		expect_lt(rse_glm_rel(v$pval, r$pval), tol, label = paste(info, "p-value"))
		expect_lt(rse_glm_rel(v$ci[1L], r$ci_lo), tol, label = paste(info, "CI lower"))
		expect_lt(rse_glm_rel(v$ci[2L], r$ci_hi), tol, label = paste(info, "CI upper"))
	}
}

test_that("every tier-2 (se, df) cell matches the stored glm / sandwich / clubSandwich goldens", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	g = rse_glm_goldens()
	expect_setequal(unique(g$cells$class), names(RSE_GLM_CLASSES))
	expect_true(all(c("classical", "HC0", "HC1", "HC2", "HC3", "HC4", "HC4m", "HC5", "CR0a", "CR0b", "CR1", "CR2a", "CR2b", "CR3") %in% g$cells$se_type))
	expect_true(all(c("normal", "bell_mccaffrey", "clusters") %in% g$cells$df_type))
	rse_glm_check_table(g$cells, "golden")
})

test_that("the stored tier-2 goldens agree with a live recomputation of the references", {
	skip_on_cran()
	skip_if_not_installed("sandwich")
	skip_if_not_installed("clubSandwich")
	g = rse_glm_goldens()$cells
	live = suppressMessages(suppressWarnings(rse_glm_reference_table()))
	expect_identical(live[, c("case", "se_type", "df_type")], g[, c("case", "se_type", "df_type")])
	for (col in c("estimate", "se", "statistic", "pval", "ci_lo", "ci_hi")) {
		expect_lt(max(abs(live[[col]] - g[[col]]) / pmax(1e-300, abs(g[[col]]))), 1e-8, label = paste("golden vs live", col))
	}
	fin = is.finite(g$df)
	expect_lt(max(abs(live$df[fin] - g$df[fin]) / g$df[fin]), 1e-8, label = "golden vs live df")
	expect_identical(is.finite(live$df), fin)
})

test_that("GLM conventions: CR2 is CR2b, CR2a differs from it, CR2 differs from HC2 on pairs, the quasi dispersion cancels", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	g = rse_glm_goldens()$cells
	inf = rse_glm_new("InferenceIncidLogRegr", rse_glm_cluster_design("InferenceIncidLogRegr"))
	se = function(obj, t) as.numeric(obj$compute_se(procedure = edi_wald(se = t)))
	expect_identical(se(inf, "CR2"), se(inf, "CR2b"))
	expect_gt(abs(se(inf, "CR2a") / se(inf, "CR2b") - 1), 1e-6)
	pr = g[g$case == "InferenceIncidLogRegr__pair", ]
	expect_gt(abs(pr$se[pr$se_type == "CR2b" & pr$df_type == "clusters"] / pr$se[pr$se_type == "HC2" & pr$df_type == "normal"] - 1), 1e-3)
	# quasi-Poisson and Poisson give the same HC / CR matrices (the dispersion cancels between bread and meat);
	# only "classical" carries phi
	qp = rse_glm_new("InferenceCountQuasiPoisson", rse_glm_cluster_design("InferenceCountQuasiPoisson"))
	po = rse_glm_new("InferenceCountPoisson", rse_glm_cluster_design("InferenceCountPoisson"))
	for (t in c("HC0", "HC3", "CR1", "CR2b", "CR3")) expect_equal(se(qp, t), se(po, t), tolerance = 1e-8, info = t)
	expect_gt(abs(se(qp, "classical") / se(po, "classical") - 1), 1e-3)
})

test_that("the hard-wired HC0 classes: the engine's HC0 is their class-default SE; the risk ratio runs on the log scale", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	for (cl in c("InferenceIncidModifiedPoisson", "InferenceCountRobustPoisson", "InferenceIncidGCompRiskDiff",
			"InferenceIncidGCompRiskRatio", "InferencePropGCompMeanDiff")) for (dk in c("unit", "cluster")) {
		inf = rse_glm_new(cl, rse_glm_design(cl, dk))
		expect_equal(as.numeric(inf$compute_se(procedure = edi_wald(se = "HC0"))),
			as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = "class_default")), classes = "edi_cluster_independence_warning")), tolerance = 1e-7, info = paste(cl, dk))
		if (identical(cl, "InferenceIncidGCompRiskRatio")) {
			# same interval as the class's own Wald (z, log scale)
			expect_equal(as.numeric(inf$compute_ci(procedure = edi_wald(se = "HC0"))),
				as.numeric(suppressWarnings(inf$compute_ci(procedure = edi_wald(se = "class_default")), classes = "edi_cluster_independence_warning")), tolerance = 1e-7, info = dk)
			expect_equal(as.numeric(inf$compute_pval(procedure = edi_wald(se = "HC0"))),
				as.numeric(suppressWarnings(inf$compute_pval(procedure = edi_wald(se = "class_default")), classes = "edi_cluster_independence_warning")), tolerance = 1e-7, info = dk)
		}
	}
})

test_that("NegBin, theta held at its estimate: every HC / CR type matches sandwich / clubSandwich on the glm.nb fit", {
	# DECISION-v1.1.0-TODO-294f: the default is sandwich::vcovHC(MASS::glm.nb)'s convention (the beta-block hat matrix
	# with W = mu / (1 + mu / theta)). EDI's NegBin fit is L-BFGS in (beta, log theta), about 1e-5 from glm.nb's
	# IRLS optimum, so the tolerance is 1e-4 relative (as test-glm-fitters-sandwich-parts.R).
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	skip_if_not_installed("MASS")
	skip_if_not_installed("sandwich")
	skip_if_not_installed("clubSandwich")
	for (dk in c("unit", "cluster")) {
		d = rse_glm_data(dk)
		des = if (identical(dk, "unit")) DesignFixedTestFixture$new(n = nrow(d), response_type = "count", verbose = FALSE) else
			DesignFixedCluster$new(n = nrow(d), response_type = "count", cluster_col = "cl", verbose = FALSE)
		rse_glm_fill(des, if (identical(dk, "unit")) data.frame(x = d$x) else data.frame(x = d$x, z = d$z, cl = factor(d$cl)), d$w, d$yc)
		inf = rse_glm_new("InferenceCountNegBin", des)
		f = stats::as.formula(paste("yc ~", if (identical(dk, "unit")) "w + x" else "w + x + z"))
		ref = suppressWarnings(MASS::glm.nb(f, data = d, control = stats::glm.control(epsilon = 1e-14, maxit = 200)))
		expect_equal(as.numeric(inf$compute_estimate()), unname(stats::coef(ref)[["w"]]), tolerance = 1e-4, info = dk)
		se = function(t) as.numeric(inf$compute_se(procedure = edi_wald(se = t)))
		types = if (identical(dk, "unit")) EDI:::EDI_HC_SE_TYPES else c("HC0", "HC1", "HC2", "HC3")
		for (t in types) expect_equal(se(t), sqrt(sandwich::vcovHC(ref, type = t)["w", "w"]), tolerance = 1e-4, info = paste(dk, t))
		# classical is the class's own SE (inverse observed information in (beta, log theta))
		expect_identical(se("classical"), as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = "class_default")), classes = "edi_cluster_independence_warning")))
		if (identical(dk, "cluster")) {
			expect_equal(se("CR0a"), sqrt(sandwich::vcovCL(ref, cluster = d$cl, type = "HC0", cadjust = FALSE)["w", "w"]), tolerance = 1e-4)
			expect_equal(se("CR1"), sqrt(sandwich::vcovCL(ref, cluster = d$cl, type = "HC1")["w", "w"]), tolerance = 1e-4)
			expect_equal(se("CR2b"), sqrt(as.matrix(clubSandwich::vcovCR(ref, cluster = d$cl, type = "CR2"))["w", "w"]), tolerance = 1e-4)
			expect_equal(se("CR3"), sqrt(as.matrix(clubSandwich::vcovCR(ref, cluster = d$cl, type = "CR3"))["w", "w"]), tolerance = 1e-4)
		}
	}
})
