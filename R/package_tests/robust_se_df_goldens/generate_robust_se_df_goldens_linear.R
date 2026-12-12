#!/usr/bin/env Rscript
# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) test 8, tier-1 rows (TODO-2: HC rows,
# TODO-3: CR rows): the reference value of every (class, design, se, df) cell, from summary(lm()),
# sandwich::vcovHC / vcovCL, clubSandwich::vcovCR / coef_test and dfadjust::dfadjustSE on the equivalent
# lm() fit, stored in R/EDI/tests/testthat/fixtures/robust_se_df_goldens_linear.R with the reference
# package versions. test-robust-se-df-parity-linear.R checks EDI against the stored goldens on every leg and,
# where the reference packages are installed, against a live recomputation (so an upstream change shows as a
# golden / live disagreement). The data sets and the reference code are in
# R/EDI/tests/testthat/helper-robust-se-linear-fixtures.R (rse_lin_reference_table()).
#
# Usage (repo root, 2 cores; needs sandwich, clubSandwich, dfadjust; no EDI build):
#   OMP_NUM_THREADS=2 nice taskset -c 0,1 Rscript R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_linear.R

td = "R/EDI/tests/testthat"
for (pk in c("sandwich", "clubSandwich", "dfadjust")) if (!requireNamespace(pk, quietly = TRUE)) stop("needs ", pk)
sys.source(file.path(td, "helper-robust-se-linear-fixtures.R"), envir = globalenv())
tab = rse_lin_reference_table()
meta = list(generated = format(Sys.time(), "%Y-%m-%d %H:%M %Z"), R = R.version.string,
	packages = vapply(c("sandwich", "clubSandwich", "dfadjust"), function(p) as.character(utils::packageVersion(p)), character(1)),
	script = "R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_linear.R")
# Writes `obj` as fixtures/<name>.R (dput, hex doubles, so values round-trip exactly; *.rds is gitignored).
write_r_fixture = function(obj, name, header) {
	con = file(file.path(td, "fixtures", paste0(name, ".R")), "w")
	on.exit(close(con))
	writeLines(c(header, "# Doubles are written in hex so they round-trip exactly. Generated, do not edit by hand.", paste0(name, " = ")), con)
	dput(obj, con, control = c("keepNA", "keepInteger", "niceNames", "showAttributes", "hexNumeric"))
}
write_r_fixture(list(meta = meta, cells = tab), "robust_se_df_goldens_linear", c(
	"# Goldens for test-robust-se-df-parity-linear.R (v1.1.0-TODO-294 test 8, tier-1 rows): reference values of every",
	"# (class, design, se, df) cell from lm / sandwich / clubSandwich / dfadjust, with the reference package versions",
	"# (R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_linear.R)."))
cat(sprintf("wrote %d cells (%d cases); packages: %s\n", nrow(tab), length(unique(tab$case)),
	paste(names(meta$packages), meta$packages, collapse = ", ")))
