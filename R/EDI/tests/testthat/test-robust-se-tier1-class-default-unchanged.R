# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) TODO-2 / TODO-3, test 2 for tier 1 (golden first):
# the tier-1 classes' own Wald numbers are unchanged by the edi_wald(se = , df = ) sandwich values. The golden
# fixtures/robust_se_tier1_class_default_golden.R was captured BEFORE the change
# (R/package_tests/robust_se_df_goldens/capture_tier1_class_default_golden.R, 2026-12-06): edi_wald(se = "class_default",
# df = "class_default") still gives it (since hc_sandwich_standard_errors_all_classes.md TODO-10 the default edi_wald() is the
# ruled robust type instead, test-robust-se-default-is-ruled-robust-type.R), the OLS / Lin CR2 SE and
# Bell-McCaffrey df on cluster designs are unchanged, and naming the class's current SE explicitly
# (robust_se_current) reproduces it. One deliberate change: compute_se() of InferenceAllSimpleMeanDiffPooledVar
# is now the pooled SE its CI and p-value use (it returned the unpooled SE before).
# Tolerance 1e-9 (was 1e-12): the golden was captured on one machine, and the CI legs (other compiler / BLAS)
# reproduce it only to ~1e-10 relative on the cluster designs (CR2 / Bell-McCaffrey involve matrix square roots).

rse_lin_class_default_golden = function() {
	e = new.env()
	sys.source(test_path("fixtures", "robust_se_tier1_class_default_golden.R"), envir = e)
	e$robust_se_tier1_class_default_golden$cases
}

rse_lin_default_designs = list(
	unit = function(rt) rse_lin_unit_design(rt),
	cluster = function(rt) rse_lin_cluster_design(rt),
	pair = function(rt) if (identical(rt, "continuous")) rse_lin_pair_design() else NULL,
	kk14 = function(rt) unified_api_fixture_design(rt, "kk14"))

test_that("edi_wald(se = \"class_default\", df = \"class_default\") reproduces the pre-change golden", {
	skip_on_cran()
	g = rse_lin_class_default_golden()
	expect_length(g, 19L)
	for (key in names(g)) {
		cl = sub("__.*$", "", key); dk = sub("^.*__", "", key)
		gc = g[[key]]
		expect_identical(gc$status, "ok", info = key)
		des = rse_lin_default_designs[[dk]](RSE_LIN_CLASSES[[cl]])
		for (sp in list(edi_wald(se = "class_default", df = "class_default"))) {
			inf = rse_lin_new(cl, des)
			info = paste(key, format(sp))
			expect_equal(as.numeric(inf$compute_ci(procedure = sp, alpha = 0.05)), gc$ci, tolerance = 1e-9, info = info)
			expect_equal(as.numeric(inf$compute_ci(procedure = sp, alpha = 0.1)), gc$ci10, tolerance = 1e-9, info = info)
			expect_equal(as.numeric(inf$compute_pval(procedure = sp)), gc$pval0, tolerance = 1e-9, info = info)
			expect_equal(as.numeric(inf$compute_pval(procedure = sp, delta = 0.3)), gc$pval3, tolerance = 1e-9, info = info)
			expect_equal(as.numeric(inf$compute_pval(procedure = sp, alternative = "greater")), gc$pval_greater, tolerance = 1e-9, info = info)
			se = as.numeric(inf$compute_se(procedure = sp))
			if (identical(cl, "InferenceAllSimpleMeanDiffPooledVar")) {
				# the deliberate fix: the pooled SE (the classical OLS SE on [1, w]) its own CI uses
				q = stats::qt(0.975, df = length(inf$.__enclos_env__$private$y) - 2)
				expect_equal(se, diff(gc$ci) / (2 * q), tolerance = 1e-10, info = info)
			} else {
				expect_equal(se, gc$se, tolerance = 1e-9, info = info)
			}
			# the old method still agrees with the verb
			expect_equal(as.numeric(edi_test_removed_method(inf, "compute_asymp_confidence_interval")(alpha = 0.05)), gc$old_ci, tolerance = 1e-9, info = info)
			expect_equal(as.numeric(edi_test_removed_method(inf, "compute_asymp_two_sided_pval")(delta = 0.3)), gc$old_pval3, tolerance = 1e-9, info = info)
		}
	}
})

test_that("the OLS / Lin CR2 SE and Bell-McCaffrey df on cluster designs are unchanged, and edi_wald(se = \"CR2\") gives them", {
	skip_on_cran()
	g = rse_lin_class_default_golden()
	for (cl in c("InferenceContinOLS", "InferenceContinLin")) for (dk in c("cluster", "pair")) {
		key = paste(cl, dk, sep = "__")
		gc = g[[key]]
		expect_true(gc$cluster_robust_se_applied, info = key)
		inf = rse_lin_new(cl, rse_lin_default_designs[[dk]]("continuous"))
		expect_equal(as.numeric(inf$compute_se()), gc$se, tolerance = 1e-9, info = key)
		inf$compute_estimate()
		expect_equal(inf$.__enclos_env__$private$cached_values$df, gc$df, tolerance = 1e-9, info = key)
		# the engine path: CR2 (= CR2b; CR2a is the same on OLS) with its Bell-McCaffrey df
		for (se in c("CR2", "CR2a")) {
			p = inf$compute_pval(procedure = edi_wald(se = se))
			expect_identical(procedure_used(p)$args$df, "bell_mccaffrey", info = key)
			expect_equal(as.numeric(inf$compute_se(procedure = edi_wald(se = se))), gc$se, tolerance = 1e-10, info = paste(key, se))
			expect_equal(test_statistic(p)$df, gc$df, tolerance = 1e-8, info = paste(key, se))
			expect_equal(as.numeric(p), gc$pval0, tolerance = 1e-8, info = paste(key, se))
			expect_equal(as.numeric(inf$compute_ci(procedure = edi_wald(se = se))), gc$ci, tolerance = 1e-8, info = paste(key, se))
		}
	}
})

test_that("naming the class's current SE explicitly reproduces the class default", {
	skip_on_cran()
	g = rse_lin_class_default_golden()
	# (class, design, se, df) whose numbers equal the class's own Wald test
	same = list(
		list("InferenceContinOLS", "unit", "classical", "auto"),
		list("InferenceContinOLS", "kk14", "classical", "residual"),
		list("InferenceContinLin", "unit", "HC2", "residual"),
		list("InferenceIncidRiskDiff", "unit", "HC0", "normal"),
		list("InferenceIncidRiskDiff", "cluster", "HC0", "normal"),
		list("InferenceAllSimpleMeanDiffPooledVar", "unit", "classical", "auto"),
		list("InferenceAllSimpleMeanDiffPooledVar", "cluster", "classical", "residual"))
	for (s in same) {
		key = paste(s[[1]], s[[2]], sep = "__")
		gc = g[[key]]
		inf = rse_lin_new(s[[1]], rse_lin_default_designs[[s[[2]]]](RSE_LIN_CLASSES[[s[[1]]]]))
		sp = edi_wald(se = s[[3]], df = s[[4]])
		info = paste(key, format(sp))
		expect_equal(as.numeric(inf$compute_ci(procedure = sp)), gc$ci, tolerance = 1e-10, info = info)
		expect_equal(as.numeric(inf$compute_pval(procedure = sp)), gc$pval0, tolerance = 1e-10, info = info)
		expect_equal(as.numeric(inf$compute_pval(procedure = sp, delta = 0.3)), gc$pval3, tolerance = 1e-10, info = info)
		expect_equal(as.numeric(inf$compute_se(procedure = sp)), as.numeric(inf$compute_se(procedure = edi_wald(se = "class_default"))), tolerance = 1e-10, info = info)
	}
	# InferenceAllSimpleAverageDiff's SE is HC2 (the Neyman variance); its df is Welch's, which is not the
	# Bell-McCaffrey df (that one uses a homoskedastic working model), so only the SE is the same.
	for (dk in c("unit", "cluster")) {
		inf = rse_lin_new("InferenceAllSimpleAverageDiff", rse_lin_default_designs[[dk]]("continuous"))
		expect_equal(as.numeric(inf$compute_se(procedure = edi_wald(se = "HC2"))), g[[paste0("InferenceAllSimpleAverageDiff__", dk)]]$se, tolerance = 1e-10)
		expect_false(isTRUE(all.equal(test_statistic(inf$compute_pval(procedure = edi_wald(se = "HC2")))$df,
			g[[paste0("InferenceAllSimpleAverageDiff__", dk)]]$df, tolerance = 1e-6)))
	}
})
