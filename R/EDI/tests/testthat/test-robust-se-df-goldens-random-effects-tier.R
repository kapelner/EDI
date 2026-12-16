# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) plan TODO-11: test 8's tier-4 LMM and GLMM / CLMM /
# frailty rows, the "goldens" leg. For every random-effects class x CR type cell that
# test-robust-se-df-parity-random-effects-tier.R checks live, edi_wald(se = , df = ) gives the stored reference SE, df,
# estimate, Wald statistic, p-value and 95% CI. The references are in fixtures/robust_se_df_goldens_random_effects.R
# (generator R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_random_effects.R; data and reference
# code in helper-robust-se-random-effects-tier-goldens.R), all computed from the data and the KK pairs without EDI:
# lme4::lmer(REML = FALSE) + clubSandwich (LMM), glm() of the rebuilt reservoir-logit rows + sandwich / clubSandwich,
# lme4::glmer(nAGQ = 25) + merDeriv (Poisson GLMM), and R-coded marginal likelihoods maximized by the generator with
# numDeriv cluster sandwiches (ordinal GLMM, CLMM logit, clogit + GLMM, log-normal and Clayton frailty). So the first
# block needs no reference package; the second recomputes the references live where the packages are installed.
# Tolerances are the live test's: LMM 2e-4 (SE; Satterthwaite df 1e-3), reservoir logit 1e-6 (df 1e-4), Poisson GLMM
# 5e-3 (25 vs 40 adaptive nodes, lme4's finite-difference Hessian), the R-coded likelihoods 1e-4.

test_that("every random-effects (se, df) cell matches the stored lme4 / clubSandwich / merDeriv / R-coded goldens", {
	skip_on_cran()
	g = rseg_load("robust_se_df_goldens_random_effects")
	expect_setequal(unique(g$cells$class), vapply(RSGRE_CASES, `[[`, "", "class"))
	expect_setequal(names(g$data), names(RSGRE_CASES))
	objs = list()
	for (case in names(g$data)) {
		objs[[case]] = rsgre_build(case)
		rseg_check_data(rsgre_frame(objs[[case]]), g$data[[case]], case)
	}
	rseg_check_cells(g$cells, function(case) objs[[case]])
})

test_that("the stored random-effects goldens agree with a live recomputation of the references", {
	skip_on_cran()
	for (pk in c("lme4", "clubSandwich", "sandwich", "merDeriv", "numDeriv", "MASS", "survival")) skip_if_not_installed(pk)
	g = rseg_load("robust_se_df_goldens_random_effects")
	live = suppressMessages(suppressWarnings(rsgre_reference_table()))
	rseg_check_live(live$cells, g$cells)
})
