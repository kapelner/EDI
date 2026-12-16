#!/usr/bin/env Rscript
# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) test 8, tier-3 rows (plan TODO-5): the reference value of
# every (class, design, se, df) cell of the tier-3 likelihood / M-estimator classes that the live parity test
# (test-robust-se-df-parity-likelihood-tier.R) covers, on the same seeded data, stored in
# R/EDI/tests/testthat/fixtures/robust_se_df_goldens_likelihood.R with the reference package versions.
# test-robust-se-df-goldens-likelihood-tier.R checks EDI against the stored goldens without any reference package and,
# where they are installed, against a live recomputation. The designs and the reference code (package fits, and R-coded
# likelihoods maximized here, never EDI's fit) are in R/EDI/tests/testthat/helper-robust-se-likelihood-tier-goldens.R.
# EDI is loaded (compile = FALSE) only to build the designs (the KK pairs); no EDI estimate or SE is used.
#
# Usage (repo root, 2 cores; needs sandwich, betareg, pscl, MASS, ordinal, survival, numDeriv; no EDI build):
#   OMP_NUM_THREADS=2 OPENBLAS_NUM_THREADS=2 nice taskset -c 0,1 Rscript R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_likelihood.R

source("R/package_tests/robust_se_df_goldens/robust_se_df_goldens_write.R")
pkgs = c("sandwich", "betareg", "pscl", "MASS", "ordinal", "survival", "numDeriv")
rseg_setup("helper-robust-se-likelihood-tier-goldens.R", pkgs)
ref = suppressMessages(suppressWarnings(rsg3_reference_table()))
meta = rseg_meta(pkgs, "R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_likelihood.R")
rseg_write_r_fixture(list(meta = meta, data = ref$data, cells = ref$cells), "robust_se_df_goldens_likelihood", c(
	"# Goldens for test-robust-se-df-goldens-likelihood-tier.R (v1.1.0-TODO-294 test 8, tier-3 rows, plan TODO-5): the",
	"# analysis data of every case and the reference values of every (class, design, se, df) cell, from package fits",
	"# (sandwich, betareg, pscl, MASS, ordinal, survival) and R-coded likelihoods maximized by the generator (numDeriv), with",
	"# the reference package versions (R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_likelihood.R)."))
rseg_report(ref$cells, meta)
