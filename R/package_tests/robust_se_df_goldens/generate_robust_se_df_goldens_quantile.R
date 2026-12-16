#!/usr/bin/env Rscript
# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) test 8, tier-4 quantile row (plan TODO-12): the
# reference value of every (class, design, se, df, quantile kernel, bandwidth) cell of the four quantile-regression
# classes, from quantreg::rq() on the class's rows rebuilt in R and Parente & Santos Silva's (2016) cluster sandwich
# coded in R at quantreg's coefficients, stored in R/EDI/tests/testthat/fixtures/robust_se_df_goldens_quantile.R with
# the analysis data and the reference package version. test-robust-se-df-goldens-quantile.R checks EDI against the
# stored goldens on every leg and, where quantreg is installed, against a live recomputation. The data sets and the
# reference code are in R/EDI/tests/testthat/helper-robust-se-quantile-goldens.R (rsgq_reference_table()).
#
# Usage (repo root, 2 cores; needs quantreg; loads EDI with compile = FALSE to build the designs, no EDI build):
#   OMP_NUM_THREADS=2 nice taskset -c 0,1 Rscript R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_quantile.R

source("R/package_tests/robust_se_df_goldens/robust_se_df_goldens_write.R")
pkgs = "quantreg"
rseg_setup("helper-robust-se-quantile-goldens.R", pkgs)
ref = suppressMessages(suppressWarnings(rsgq_reference_table()))
meta = rseg_meta(pkgs, "R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_quantile.R")
rseg_write_r_fixture(list(meta = meta, data = ref$data, cells = ref$cells), "robust_se_df_goldens_quantile", c(
	"# Goldens for test-robust-se-df-goldens-quantile.R (v1.1.0-TODO-294 test 8, tier-4 quantile row, plan TODO-12):",
	"# reference values of every (class, design, se, df, kernel, bandwidth) cell from quantreg::rq() and Parente & Santos",
	"# Silva's cluster sandwich coded in R, with the analysis data and the reference package version",
	"# (R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_quantile.R)."))
rseg_report(ref$cells, meta)
