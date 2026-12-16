# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) plan TODO-5: test 8's tier-3 rows, "goldens" leg. For
# every tier-3 likelihood / M-estimator class x design (unit; KK pairs with reservoir singletons) x (se, df) cell that
# test-robust-se-df-parity-likelihood-tier.R checks live, edi_wald(se = , df = ) gives the estimate, SE, df, statistic,
# p-value and 95% CI of the stored reference (fixtures/robust_se_df_goldens_likelihood.R, generator
# R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_likelihood.R, designs and reference code in
# helper-robust-se-likelihood-tier-goldens.R). The first block needs no reference package, so legs without the Suggests
# still check the numbers; the second recomputes the references where the packages are installed.
#
# References (none is EDI output): polr / pscl / betareg / clm / rlm / survreg / coxph fits with sandwich, and R-coded
# likelihoods maximized by the generator with numDeriv scores and observed information. Tolerances are the live test's:
# SE 2e-3 for the polr and pscl-started fits (numerical Hessians, optimizer stops), 1e-3 PPO nonparallel, 1e-4 beta /
# ZOIB / interval Weibull / dependent censoring, 1e-5 cauchit / adjacent-category / continuation-ratio / Weibull, 1e-6
# Cox / Huber; HC1 = HC0 n / (n - k), CR0b = CR0a G / (G - 1), CR1 = CR0a G / (G - 1) (n - 1) / (n - k), k every
# estimated parameter; df normal for classical / HC, G - 1 for CR. Left out (see the helper): stereotype logit, bisquare
# MM robust regression, ZINB, dependent censoring on the KK design.

test_that("every tier-3 (se, df) cell matches the stored reference goldens (no reference package needed)", {
	skip_on_cran()
	g = rseg_load("robust_se_df_goldens_likelihood")
	expect_setequal(names(g$data), names(RSG3_CASES))
	expect_setequal(unique(g$cells$case), names(RSG3_CASES))
	expect_true(all(c("classical", "HC0", "HC1", "CR0a", "CR0b", "CR1") %in% g$cells$se_type))
	cases = names(RSG3_CASES)
	# VGAM is a fit backend of the nonparallel partial proportional-odds class, not a reference
	if (!requireNamespace("VGAM", quietly = TRUE)) cases = setdiff(cases, "InferenceOrdinalPartialProportionalOddsRegr__unit_nonparallel")
	for (case in cases) rseg_check_data(rsg3_frame(case), g$data[[case]], case)
	rseg_check_cells(g$cells[g$cells$case %in% cases, ], rsg3_build)
})

test_that("the stored tier-3 goldens agree with a live recomputation of the references", {
	skip_on_cran()
	for (pk in c("sandwich", "betareg", "pscl", "MASS", "ordinal", "survival", "numDeriv")) skip_if_not_installed(pk)
	g = rseg_load("robust_se_df_goldens_likelihood")
	live = suppressMessages(suppressWarnings(rsg3_reference_table(frames = g$data)))
	rseg_check_live(live$cells, g$cells)
})
