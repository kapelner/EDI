# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) TODO-2 (HC rows) and TODO-3 (CR rows): tests 1
# and 8 for tier 1. For every tier-1 class x design x (se, df) cell, edi_wald(se = , df = ) gives the SE, df,
# t / z statistic, two-sided p-value and 95% CI of the equivalent lm() under summary(lm()), sandwich::vcovHC /
# vcovCL, clubSandwich::vcovCR / coef_test and dfadjust::dfadjustSE (SE, statistic, p, CI to 1e-8 relative;
# df to 1e-6). The references are stored in fixtures/robust_se_df_goldens_linear.R (generator
# R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_linear.R), so legs without the reference
# packages still run; where they are installed a second block recomputes them live.

rse_lin_goldens = function() {
	e = new.env()
	sys.source(test_path("fixtures", "robust_se_df_goldens_linear.R"), envir = e)
	e$robust_se_df_goldens_linear
}

rse_lin_rel = function(a, b) {
	if (is.infinite(a) && is.infinite(b) && sign(a) == sign(b)) return(0)
	abs(a - b) / max(1e-300, abs(b))
}

# EDI's value of one cell: SE, df, statistic, two-sided p, CI.
rse_lin_edi_cell = function(inf, se, df) {
	sp = edi_wald(se = se, df = df)
	s = inf$compute_se(procedure = sp)
	p = inf$compute_pval(procedure = sp)
	ci = inf$compute_ci(procedure = sp, alpha = 0.05)
	st = test_statistic(p)
	list(se = as.numeric(s), df = st$df, statistic = st$statistic, pval = as.numeric(p), ci = as.numeric(ci),
		spec = procedure_used(p))
}

rse_lin_check_table = function(tab, label) {
	cases = rse_lin_cases()
	objs = list()
	for (i in seq_len(nrow(tab))) {
		r = tab[i, ]
		inf = objs[[r$case]]
		if (is.null(inf)) inf = objs[[r$case]] = rse_lin_new(r$class, rse_lin_design_for(cases[[r$case]]))
		info = sprintf("%s: %s se = %s, df = %s", label, r$case, r$se_type, r$df_type)
		v = rse_lin_edi_cell(inf, r$se_type, r$df_type)
		expect_identical(v$spec$args$se, r$se_type, info = info)
		expect_identical(v$spec$args$df, r$df_type, info = info)
		expect_lt(rse_lin_rel(v$se, r$se), 1e-8, label = paste(info, "SE"))
		expect_lt(rse_lin_rel(v$df, r$df), 1e-6, label = paste(info, "df"))
		expect_lt(rse_lin_rel(v$statistic, r$statistic), 1e-8, label = paste(info, "statistic"))
		expect_lt(rse_lin_rel(v$pval, r$pval), 1e-8, label = paste(info, "p-value"))
		expect_lt(rse_lin_rel(v$ci[1L], r$ci_lo), 1e-8, label = paste(info, "CI lower"))
		expect_lt(rse_lin_rel(v$ci[2L], r$ci_hi), 1e-8, label = paste(info, "CI upper"))
	}
}

test_that("every tier-1 (se, df) cell matches the stored lm / sandwich / clubSandwich / dfadjust goldens", {
	g = rse_lin_goldens()
	expect_setequal(unique(g$cells$class), names(RSE_LIN_CLASSES))
	# the HC rows (TODO-2) and the CR rows on cluster designs, incl. unequal sizes and a singular I - H_gg (TODO-3)
	expect_true(all(c("HC0", "HC1", "HC2", "HC3", "HC4", "HC4m", "HC5", "CR0a", "CR0b", "CR1", "CR2a", "CR2b", "CR3") %in% g$cells$se_type))
	expect_true(all(c("residual", "normal", "bell_mccaffrey", "imbens_kolesar", "clusters") %in% g$cells$df_type))
	rse_lin_check_table(g$cells, "golden")
})

test_that("the stored goldens agree with a live recomputation of the references", {
	skip_if_not_installed("sandwich")
	skip_if_not_installed("clubSandwich")
	skip_if_not_installed("dfadjust")
	g = rse_lin_goldens()$cells
	live = suppressMessages(rse_lin_reference_table())
	expect_identical(live[, c("case", "se_type", "df_type")], g[, c("case", "se_type", "df_type")])
	for (col in c("estimate", "se", "statistic", "pval", "ci_lo", "ci_hi")) {
		# 1e-8 (was 1e-10): the goldens were stored on one machine; CI legs with another BLAS recompute them to ~2e-10.
		expect_lt(max(abs(live[[col]] - g[[col]]) / pmax(1e-300, abs(g[[col]]))), 1e-8, label = paste("golden vs live", col))
	}
	fin = is.finite(g$df)
	expect_lt(max(abs(live$df[fin] - g$df[fin]) / g$df[fin]), 1e-8, label = "golden vs live df")
	expect_identical(is.finite(live$df), fin)
})

test_that("EDI's CR conventions: CR1 is vcovCL(HC1) = clubSandwich CR1S, CR0b = G/(G - 1) CR0a, CR2a = CR2b on OLS", {
	g = rse_lin_goldens()$cells
	oc = g[g$case == "OLS_cluster" & g$df_type == "clusters", ]
	se = stats::setNames(oc$se, oc$se_type)
	G = 8
	expect_equal(se[["CR0b"]]^2, se[["CR0a"]]^2 * G / (G - 1), tolerance = 1e-12)
	d = rse_lin_cluster_data()
	n = nrow(d); p = 4
	expect_equal(se[["CR1"]]^2, se[["CR0a"]]^2 * G / (G - 1) * (n - 1) / (n - p), tolerance = 1e-12)
	expect_equal(se[["CR2a"]], se[["CR2b"]], tolerance = 1e-14)
	skip_if_not_installed("clubSandwich")
	m = stats::lm(y ~ w + x + z, data = d)
	expect_equal(se[["CR1"]], sqrt(as.matrix(clubSandwich::vcovCR(m, cluster = d$cl, type = "CR1S"))["w", "w"]), tolerance = 1e-10)
	expect_false(isTRUE(all.equal(se[["CR1"]], sqrt(as.matrix(clubSandwich::vcovCR(m, cluster = d$cl, type = "CR1"))["w", "w"]))))
})

test_that("CR2 differs from HC2 on paired data, and the pair-dummy design (singular I - H_gg) uses the pseudo-inverse", {
	g = rse_lin_goldens()$cells
	pr = g[g$case == "OLS_pair", ]
	expect_gt(abs(pr$se[pr$se_type == "CR2b" & pr$df_type == "clusters"] / pr$se[pr$se_type == "HC2" & pr$df_type == "residual"] - 1), 1e-3)
	inf = rse_lin_new("InferenceContinOLS", rse_lin_pair_fe_design())
	# the class's fit carries the 15 pair dummies, so every H_gg has an eigenvalue of 1
	parts = inf$.__enclos_env__$private$wald_linear_parts()
	expect_equal(ncol(parts$X), 17L)
	cr3 = as.numeric(inf$compute_se(procedure = edi_wald(se = "CR3")))
	expect_equal(cr3, g$se[g$case == "OLS_pairfe" & g$se_type == "CR3"], tolerance = 1e-8)
	skip_if_not_installed("clubSandwich")
	d = rse_lin_pair_data()
	m = stats::lm(y ~ w + factor(cl), data = d)
	expect_error(clubSandwich::vcovCR(m, cluster = d$cl, type = "CR3"))
	expect_equal(as.numeric(inf$compute_se(procedure = edi_wald(se = "CR2"))),
		sqrt(as.matrix(clubSandwich::vcovCR(m, cluster = d$cl, type = "CR2"))["w", "w"]), tolerance = 1e-8)
})

test_that("live parity: every HC type matches sandwich::vcovHC on lm to 1e-8, and the CR types vcovCL / clubSandwich", {
	skip_if_not_installed("sandwich")
	skip_if_not_installed("clubSandwich")
	skip_if_not_installed("dfadjust")
	live = suppressMessages(rse_lin_reference_table())
	# a stratified subset keeps this block short; the golden block above covers every cell
	keep = !duplicated(paste(live$case, live$se_type))
	rse_lin_check_table(live[keep, ], "live")
})
