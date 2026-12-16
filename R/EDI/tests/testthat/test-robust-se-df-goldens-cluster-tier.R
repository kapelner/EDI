# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) plan TODO-6: test 8's "goldens" leg for the tier-4
# GEE / marginal / G-computation / conditional / survival classes. For every case (class on the KK21 design of
# test-robust-se-df-parity-cluster-tier.R) x accepted CR type x df, edi_wald(se = , df = ) gives the estimate, SE, df,
# statistic, p-value and 95% CI of the stored reference: an R-coded exchangeable GEE fitted by the generator (whitened
# CR0a / CR2a / CR2b / CR3), glm() + sandwich::vcovCL / clubSandwich::vcovCR / coef_test (marginal Poisson,
# G-computation by the delta method, conditional logits on rebuilt difference rows), an R-coded conditional-Poisson
# likelihood, survival::survreg / coxph(cluster = ) and multgee::ordLORgee's robust variance. Stored in
# fixtures/robust_se_df_goldens_cluster.R (generator R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_cluster.R,
# references and data in helper-robust-se-cluster-tier-goldens.R), so this leg runs without the reference packages;
# the live parity test stays test-robust-se-df-parity-cluster-tier.R. Tolerances are the live test's: 1e-6 relative
# (survival SEs 1e-5; the ordinal GEE 1e-4, an optimizer's answer), Bell-McCaffrey df 1e-5.
# Not covered (no independent reference): the KK hurdle Poisson and the KK robust regression.

test_that("every tier-4 cluster (se, df) cell matches the stored reference goldens", {
	skip_on_cran()
	g = rseg_load("robust_se_df_goldens_cluster")
	expect_setequal(unique(g$cells$class), vapply(RSG4_CASES, `[`, "", 1L))
	objs = list()
	for (cs in names(g$data)) {
		objs[[cs]] = rsg4_build(cs)
		rseg_check_data(rsg4_frame(objs[[cs]]), g$data[[cs]], cs)
	}
	rseg_check_cells(g$cells, function(cs) objs[[cs]])
})

test_that("the stored tier-4 cluster goldens agree with a live recomputation of the references", {
	skip_on_cran()
	for (pk in c("sandwich", "clubSandwich", "survival", "multgee")) skip_if_not_installed(pk)
	g = rseg_load("robust_se_df_goldens_cluster")
	live = suppressMessages(suppressWarnings(rsg4_reference_table(g$data)))
	rseg_check_live(live$cells, g$cells)
})
