# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) test 8, the "goldens" leg for tier 3 (plan TODO-5),
# tier 4 (plan TODO-6), the random-effects classes (plan TODO-11) and the quantile classes (plan TODO-12): shared
# pieces of the four golden tests (test-robust-se-df-goldens-*.R) and their generators
# (R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_*.R).
#
# A fixture (fixtures/robust_se_df_goldens_<tier>.R) is list(meta, data, cells):
#   * data:  one data frame per case, the analysis data the reference was computed on (response, treatment,
#            covariates, censoring, cluster / pair ids), so that a change in how a design is built shows up as a data
#            mismatch, not as an SE mismatch;
#   * cells: one row per (case, se, df[, quantile kernel, bandwidth]) with the reference estimate, SE and df and the
#            Wald statistic, two-sided p-value and 95% CI derived from them (t(df), normal when df is Inf), plus the
#            tolerances of the live parity test the cell comes from (tol_est, tol_se, tol_df) and `abs_est` (TRUE
#            where the live test compares |estimate|: the reference's sign convention differs from the class's).
# The reference values come from the reference packages or from R codings fitted by the generator itself; none is
# EDI output. The golden tests need no reference package.

rseg_load = function(name) {
	e = new.env()
	sys.source(test_path("fixtures", paste0(name, ".R")), envir = e)
	e[[name]]
}

# Wald pieces from an estimate, an SE and a df (Inf = normal): what each cell stores next to the reference SE.
rseg_wald = function(est, se, df) {
	q = if (is.finite(df)) stats::qt(0.975, df) else stats::qnorm(0.975)
	st = est / se
	p = if (is.finite(df)) 2 * stats::pt(-abs(st), df) else 2 * stats::pnorm(-abs(st))
	c(statistic = st, pval = p, ci_lo = est - q * se, ci_hi = est + q * se)
}

# One cell row for a generator: `ref` = list(est, se, df).
rseg_cell = function(case, class, design, se_type, df_type, est, se, df, tol_est, tol_se, tol_df = 1e-6,
		abs_est = FALSE, reference = "", quantile_kernel = NA_character_, quantile_bandwidth = NA_character_) {
	w = rseg_wald(est, se, df)
	data.frame(case = case, class = class, design = design, se_type = se_type, df_type = df_type,
		quantile_kernel = quantile_kernel, quantile_bandwidth = quantile_bandwidth,
		estimate = est, se = se, df = df, statistic = w[["statistic"]], pval = w[["pval"]], ci_lo = w[["ci_lo"]],
		ci_hi = w[["ci_hi"]], tol_est = tol_est, tol_se = tol_se, tol_df = tol_df, abs_est = abs_est,
		reference = reference, stringsAsFactors = FALSE)
}

# The CR0a / CR0b / CR1 cells from one treatment-row CR0a variance: CR0b = CR0a G / (G - 1), CR1 = CR0a G / (G - 1)
# (n - 1) / (n - k); df "clusters" = G - 1.
rseg_cr01_cells = function(case, class, design, est, v0, G, n, k, tol_est, tol_se, abs_est = FALSE, reference = "",
		types = c("CR0a", "CR0b", "CR1")) {
	fac = c(CR0 = 1, CR0a = 1, CR0b = G / (G - 1), CR1 = G / (G - 1) * (n - 1) / (n - k))
	do.call(rbind, lapply(types, function(t) rseg_cell(case, class, design, t, "clusters", est, sqrt(v0 * fac[[t]]), G - 1,
		tol_est, tol_se, abs_est = abs_est, reference = reference)))
}

# The HC0 / HC1 cells from one treatment-row HC0 variance: HC1 = HC0 n / (n - k); df "normal".
rseg_hc01_cells = function(case, class, design, est, v0, n, k, tol_est, tol_se, abs_est = FALSE, reference = "") {
	rbind(rseg_cell(case, class, design, "HC0", "normal", est, sqrt(v0), Inf, tol_est, tol_se, abs_est = abs_est, reference = reference),
		rseg_cell(case, class, design, "HC1", "normal", est, sqrt(v0 * n / (n - k)), Inf, tol_est, tol_se, abs_est = abs_est, reference = reference))
}

rseg_rel = function(a, b) {
	if (length(a) != 1L || is.na(a) || is.na(b)) return(Inf)
	if (is.infinite(a) && is.infinite(b) && sign(a) == sign(b)) return(0)
	abs(a - b) / max(1e-300, abs(b))
}

# EDI's values for one cell: edi_wald(se = , df = [, quantile_kernel = , quantile_bandwidth = ]).
rseg_edi_cell = function(inf, r) {
	args = list(se = r$se_type, df = r$df_type)
	if (!is.na(r$quantile_kernel)) args$quantile_kernel = r$quantile_kernel
	if (!is.na(r$quantile_bandwidth)) args$quantile_bandwidth = r$quantile_bandwidth
	sp = do.call(edi_wald, args)
	s = suppressWarnings(inf$compute_se(procedure = sp))
	p = suppressWarnings(inf$compute_pval(procedure = sp))
	ci = suppressWarnings(inf$compute_ci(procedure = sp, alpha = 0.05))
	st = test_statistic(p)
	list(se = as.numeric(s), df = st$df, statistic = as.numeric(st$statistic), pval = as.numeric(p), ci = as.numeric(ci),
		estimate = as.numeric(suppressWarnings(inf$compute_estimate())), spec = procedure_used(p))
}

# Checks every cell of `cells` against EDI; `build(case)` returns the (cached) inference object of a case.
# Estimate and SE to the cell's relative tolerances, df to tol_df, the statistic to tol_est + tol_se, the CI bounds to
# tol_est |est| + 2 tol_se q se (absolute), the p-value to the change the statistic's tolerance allows.
rseg_check_cells = function(cells, build, label = "golden") {
	objs = list()
	for (i in seq_len(nrow(cells))) {
		r = cells[i, ]
		inf = objs[[r$case]]
		if (is.null(inf)) inf = objs[[r$case]] = build(r$case)
		info = sprintf("%s: %s se = %s, df = %s%s", label, r$case, r$se_type, r$df_type,
			if (is.na(r$quantile_kernel)) "" else paste0(", ", r$quantile_kernel, " / ", r$quantile_bandwidth))
		v = rseg_edi_cell(inf, r)
		flip = if (isTRUE(r$abs_est)) sign(v$estimate) * sign(r$estimate) else 1
		expect_identical(v$spec$args$se, r$se_type, info = info)
		expect_identical(v$spec$args$df, r$df_type, info = info)
		expect_lt(rseg_rel(flip * v$estimate, r$estimate), r$tol_est, label = paste(info, "estimate"))
		expect_lt(rseg_rel(v$se, r$se), r$tol_se, label = paste(info, "SE"))
		expect_lt(rseg_rel(v$df, r$df), r$tol_df, label = paste(info, "df"))
		expect_lt(rseg_rel(flip * v$statistic, r$statistic), r$tol_est + r$tol_se, label = paste(info, "statistic"))
		q = if (is.finite(r$df)) stats::qt(0.975, r$df) else stats::qnorm(0.975)
		ci = sort(flip * v$ci)
		ci_tol = r$tol_est * abs(r$estimate) + 2 * r$tol_se * q * r$se + 1e-12
		expect_lt(abs(ci[1L] - r$ci_lo), ci_tol, label = paste(info, "CI lower"))
		expect_lt(abs(ci[2L] - r$ci_hi), ci_tol, label = paste(info, "CI upper"))
		z = abs(r$statistic)
		dens = if (is.finite(r$df)) stats::dt(z * (1 - r$tol_est - r$tol_se), r$df) else stats::dnorm(z * (1 - r$tol_est - r$tol_se))
		expect_lt(abs(v$pval - r$pval), 2 * dens * z * (r$tol_est + r$tol_se) * 2 + 1e-12, label = paste(info, "p-value"))
	}
	invisible(objs)
}

# The stored analysis data of a case equal the data rebuilt now (columns shared by both; numbers to 1e-12).
rseg_check_data = function(now, stored, info) {
	expect_identical(nrow(now), nrow(stored), info = info)
	cols = intersect(names(stored), names(now))
	expect_setequal(cols, names(stored))
	for (cc in cols) expect_equal(as.numeric(now[[cc]]), as.numeric(stored[[cc]]), tolerance = 1e-12, info = paste(info, cc))
}

# The stored cells agree with a live recomputation of the references (same rows; values to 1e-8, or to the cell's
# own SE tolerance where the reference is an optimizer's or a quadrature's answer that can move with the package).
rseg_check_live = function(live, stored) {
	key = c("case", "se_type", "df_type", "quantile_kernel", "quantile_bandwidth")
	expect_identical(live[, key], stored[, key])
	for (col in c("estimate", "se", "statistic", "ci_lo", "ci_hi")) {
		rel = abs(live[[col]] - stored[[col]]) / pmax(1e-300, abs(stored[[col]]))
		expect_true(all(rel < pmax(1e-8, stored$tol_se / 10)), label = paste("golden vs live", col, "max rel", signif(max(rel), 3)))
	}
	fin = is.finite(stored$df)
	expect_identical(is.finite(live$df), fin)
	expect_true(all(abs(live$df[fin] - stored$df[fin]) / stored$df[fin] < 1e-8))
}
