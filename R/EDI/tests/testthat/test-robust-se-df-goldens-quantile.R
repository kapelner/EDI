# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) plan TODO-12: test 8's tier-4 quantile row, goldens
# leg. For the four quantile-regression classes on a cluster-randomized design (non-KK classes) and a KK design (all
# four; KK pairs as clusters, or each stacked row its own cluster for the OneLik classes), every kernel (gaussian,
# uniform) x bandwidth (hall_sheather, bofinger) x CR type (CR0a, CR0b, CR1) with df "clusters": edi_wald(se = , df = ,
# quantile_kernel = , quantile_bandwidth = ) gives the estimate, SE, df, t statistic, p-value and 95% CI of the stored
# reference, to 1e-8 relative (the live test's tolerance). The reference is quantreg::rq() on the class's rows rebuilt
# in R plus Parente & Santos Silva's (2016) cluster sandwich coded in R at quantreg's coefficients; it is stored in
# fixtures/robust_se_df_goldens_quantile.R (generator
# R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_quantile.R), so the first block needs no reference
# package call (but EDI's quantile classes fit with quantreg::rq() themselves, a Suggests of EDI, so both blocks skip
# without quantreg). The live parity test is test-quantile-regr-cluster-robust-se-parente-santos-silva.R.

test_that("every quantile-class CR cell matches the stored quantreg / Parente & Santos Silva goldens", {
	skip_on_cran()
	skip_if_not_installed("quantreg")  # the classes' own fitter, not the reference
	g = rseg_load("robust_se_df_goldens_quantile")
	expect_setequal(unique(g$cells$class), c("InferenceContinQuantileRegr", "InferencePropQuantileRegr",
		"InferenceContinKKQuantileRegrOneLik", "InferencePropKKQuantileRegrOneLik"))
	expect_setequal(names(g$data), names(RSGQ_CASES))
	expect_setequal(unique(g$cells$se_type), c("CR0a", "CR0b", "CR1"))
	expect_setequal(unique(g$cells$quantile_kernel), c("gaussian", "uniform"))
	expect_setequal(unique(g$cells$quantile_bandwidth), c("hall_sheather", "bofinger"))
	for (case in names(g$data)) rseg_check_data(rsgq_frame(case), g$data[[case]], case)
	rseg_check_cells(g$cells, rsgq_build)
})

test_that("the stored quantile goldens agree with a live recomputation of the references", {
	skip_on_cran()
	skip_if_not_installed("quantreg")
	g = rseg_load("robust_se_df_goldens_quantile")
	live = suppressMessages(suppressWarnings(rsgq_reference_table()))
	for (case in names(g$data)) rseg_check_data(live$data[[case]], g$data[[case]], paste("live", case))
	rseg_check_live(live$cells, g$cells)
})
