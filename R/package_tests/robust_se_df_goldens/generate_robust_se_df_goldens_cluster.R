#!/usr/bin/env Rscript
# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) test 8, tier-4 rows of the GEE / marginal /
# G-computation / conditional / survival classes (plan TODO-6): the reference value of every (class, se, df) cell on
# the KK21 design of test-robust-se-df-parity-cluster-tier.R, from an R-coded GEE fitted here, glm() + sandwich::vcovCL /
# clubSandwich::vcovCR / coef_test, survival::survreg / coxph(cluster = ) and multgee::ordLORgee, stored in
# R/EDI/tests/testthat/fixtures/robust_se_df_goldens_cluster.R with the analysis data and the reference package
# versions. test-robust-se-df-goldens-cluster-tier.R checks EDI against the stored goldens without the reference
# packages and, where they are installed, against a live recomputation. The cases, data and reference code are in
# R/EDI/tests/testthat/helper-robust-se-cluster-tier-goldens.R (rsg4_reference_table()).
#
# Usage (repo root, 2 cores; needs sandwich, clubSandwich, survival, multgee; loads EDI with compile = FALSE only,
# to build the KK designs):
#   OMP_NUM_THREADS=2 OPENBLAS_NUM_THREADS=2 nice taskset -c 0,1 Rscript R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_cluster.R

source("R/package_tests/robust_se_df_goldens/robust_se_df_goldens_write.R")
pkgs = c("sandwich", "clubSandwich", "survival", "multgee")
rseg_setup("helper-robust-se-cluster-tier-goldens.R", pkgs)
ref = suppressMessages(suppressWarnings(rsg4_reference_table()))
meta = rseg_meta(pkgs, "R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_cluster.R")
rseg_write_r_fixture(list(meta = meta, data = ref$data, cells = ref$cells), "robust_se_df_goldens_cluster", c(
	"# Goldens for test-robust-se-df-goldens-cluster-tier.R (v1.1.0-TODO-294 test 8, plan TODO-6 tier-4 rows): reference values",
	"# of every (class, se, df) cell from an R-coded GEE / glm + sandwich + clubSandwich / survival / multgee, with the",
	"# analysis data and the reference package versions (R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_cluster.R)."))
rseg_report(ref$cells, meta)
