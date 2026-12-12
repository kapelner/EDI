#!/usr/bin/env Rscript
# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) test 8, tier-2 rows (TODO-4): the reference value of
# every (class, design, se, df) cell of the GLM and G-computation classes, from summary(glm()), sandwich::vcovHC /
# vcovCL and clubSandwich::vcovCR / coef_test / linear_contrast on the equivalent tightly converged glm() fit (CR2a:
# the hand-coded whitened form; G-computation: the delta method on each coefficient covariance), stored in
# R/EDI/tests/testthat/fixtures/robust_se_df_goldens_glm.R with the reference package versions.
# test-robust-se-df-parity-glm.R checks EDI against the stored goldens on every leg and, where the reference packages
# are installed, against a live recomputation. The data sets and the reference code are in
# R/EDI/tests/testthat/helper-robust-se-glm-fixtures.R (rse_glm_reference_table()).
#
# Usage (repo root, 2 cores; needs sandwich, clubSandwich; no EDI build):
#   OMP_NUM_THREADS=2 nice taskset -c 0,1 Rscript R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_glm.R

td = "R/EDI/tests/testthat"
for (pk in c("sandwich", "clubSandwich")) if (!requireNamespace(pk, quietly = TRUE)) stop("needs ", pk)
sys.source(file.path(td, "helper-robust-se-glm-fixtures.R"), envir = globalenv())
tab = suppressMessages(suppressWarnings(rse_glm_reference_table()))
meta = list(generated = format(Sys.time(), "%Y-%m-%d %H:%M %Z"), R = R.version.string,
	packages = vapply(c("sandwich", "clubSandwich"), function(p) as.character(utils::packageVersion(p)), character(1)),
	script = "R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_glm.R")
# Writes `obj` as fixtures/<name>.R (dput, hex doubles, so values round-trip exactly; *.rds is gitignored).
write_r_fixture = function(obj, name, header) {
	con = file(file.path(td, "fixtures", paste0(name, ".R")), "w")
	on.exit(close(con))
	writeLines(c(header, "# Doubles are written in hex so they round-trip exactly. Generated, do not edit by hand.", paste0(name, " = ")), con)
	dput(obj, con, control = c("keepNA", "keepInteger", "niceNames", "showAttributes", "hexNumeric"))
}
write_r_fixture(list(meta = meta, cells = tab), "robust_se_df_goldens_glm", c(
	"# Goldens for test-robust-se-df-parity-glm.R (v1.1.0-TODO-294 test 8, tier-2 rows): reference values of every",
	"# (class, design, se, df) cell from glm / sandwich / clubSandwich (CR2a hand-coded), with the reference package",
	"# versions (R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_glm.R)."))
cat(sprintf("wrote %d cells (%d cases); packages: %s\n", nrow(tab), length(unique(tab$case)),
	paste(names(meta$packages), meta$packages, collapse = ", ")))
