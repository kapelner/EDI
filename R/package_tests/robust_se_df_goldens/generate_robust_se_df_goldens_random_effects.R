#!/usr/bin/env Rscript
# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) test 8, tier-4 LMM and GLMM / CLMM / frailty rows (plan
# TODO-11): the reference value of every (random-effects class, KK design, CR type) cell that
# test-robust-se-df-parity-random-effects-tier.R checks, from lme4 + clubSandwich (LMM), glm + sandwich / clubSandwich
# (reservoir logit, rows rebuilt in R), lme4::glmer + merDeriv (Poisson GLMM) and R-coded marginal likelihoods
# maximized here with numDeriv cluster sandwiches (ordinal GLMM, CLMM, clogit + GLMM, log-normal and Clayton frailty),
# stored with the analysis data and the reference package versions in
# R/EDI/tests/testthat/fixtures/robust_se_df_goldens_random_effects.R. EDI is loaded (compile = FALSE) only to build
# the KK designs; no EDI fit, kernel or SE enters a reference. test-robust-se-df-goldens-random-effects-tier.R checks
# EDI against the stored goldens without any reference package and, where they are installed, against a live
# recomputation. The data and reference code are in
# R/EDI/tests/testthat/helper-robust-se-random-effects-tier-goldens.R (rsgre_reference_table()).
#
# Usage (repo root, 2 cores; needs lme4, clubSandwich, sandwich, merDeriv, numDeriv, MASS, survival; no EDI build):
#   OMP_NUM_THREADS=2 OPENBLAS_NUM_THREADS=2 nice taskset -c 0,1 Rscript R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_random_effects.R

source("R/package_tests/robust_se_df_goldens/robust_se_df_goldens_write.R")
pkgs = c("lme4", "clubSandwich", "sandwich", "merDeriv", "numDeriv", "MASS", "survival")
rseg_setup("helper-robust-se-random-effects-tier-goldens.R", pkgs)
ref = suppressMessages(suppressWarnings(rsgre_reference_table()))
meta = rseg_meta(pkgs, "R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_random_effects.R")
rseg_write_r_fixture(list(meta = meta, data = ref$data, cells = ref$cells), "robust_se_df_goldens_random_effects", c(
	"# Goldens for test-robust-se-df-goldens-random-effects-tier.R (v1.1.0-TODO-294 test 8, plan TODO-11 rows): reference",
	"# values of every (random-effects class, KK design, CR type) cell from lme4 / clubSandwich / sandwich / merDeriv and",
	"# R-coded marginal likelihoods maximized by the generator, with the analysis data and the reference package versions",
	"# (R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_random_effects.R)."))
rseg_report(ref$cells, meta)
