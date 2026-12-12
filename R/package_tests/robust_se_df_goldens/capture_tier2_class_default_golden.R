#!/usr/bin/env Rscript
# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) TODO-4, golden-first: the class-default Wald
# outputs of the tier-2 (GLM and G-computation) classes BEFORE edi_wald(se = , df = ) gained the HC / CR values
# there (captured 2026-12-06 from the working tree, before any tier-2 class or Wald-family edit). Test
# R/EDI/tests/testthat/test-robust-se-tier2-class-default-unchanged.R asserts that the default edi_wald() and
# edi_wald(se = "class_default", df = "class_default") still give these numbers.
#
# Usage (repo root, 2 cores; run only to RE-capture, which changes the golden on purpose):
#   OMP_NUM_THREADS=2 nice taskset -c 0,1 Rscript R/package_tests/robust_se_df_goldens/capture_tier2_class_default_golden.R
# Set EDI_SWAP_SCRIPT to an R script that loads EDI (e.g. with sourceCpp-swapped fitters) to load it that way.

swap = Sys.getenv("EDI_SWAP_SCRIPT")
if (nzchar(swap)) source(swap) else suppressPackageStartupMessages(pkgload::load_all("R/EDI", compile = FALSE, quiet = TRUE))
td = "R/EDI/tests/testthat"
for (f in c("helper-fixed-design-test-fixture.R", "helper-robust-se-glm-fixtures.R")) sys.source(file.path(td, f), envir = globalenv())

grab = function(fn) tryCatch(suppressWarnings(as.numeric(fn())), error = function(e) structure(NA_real_, error = conditionMessage(e)))
out = list()
for (cl in names(RSE_GLM_CLASSES)) for (dk in c("unit", "cluster", "pair")) {
	des = rse_glm_design(cl, dk)
	inf = tryCatch(rse_glm_new(cl, des), error = function(e) NULL)
	if (is.null(inf)) { out[[paste(cl, dk, sep = "__")]] = list(status = "construct_error"); next }
	delta = if (identical(RSE_GLM_CLASSES[[cl]]$effect, "rr")) 1.3 else 0.3
	inf2 = rse_glm_new(cl, rse_glm_design(cl, dk))
	r = list(status = "ok", delta = delta,
		estimate = grab(function() inf$compute_estimate()),
		se = grab(function() inf2$compute_se()),
		ci = grab(function() inf2$compute_ci(alpha = 0.05)),
		ci10 = grab(function() inf2$compute_ci(procedure = edi_wald(), alpha = 0.1)),
		pval0 = grab(function() inf2$compute_pval()),
		pval_delta = grab(function() inf2$compute_pval(procedure = edi_wald(), delta = delta)),
		pval_greater = grab(function() inf2$compute_pval(procedure = edi_wald(), alternative = "greater")))
	out[[paste(cl, dk, sep = "__")]] = r
}
meta = list(captured = format(Sys.time(), "%Y-%m-%d %H:%M %Z"),
	git_head = tryCatch(system("git rev-parse --short HEAD", intern = TRUE), error = function(e) "?"),
	R = R.version.string)
write_r_fixture = function(obj, name, header) {
	con = file(file.path(td, "fixtures", paste0(name, ".R")), "w")
	on.exit(close(con))
	writeLines(c(header, "# Doubles are written in hex so they round-trip exactly. Generated, do not edit by hand.", paste0(name, " = ")), con)
	dput(obj, con, control = c("keepNA", "keepInteger", "niceNames", "showAttributes", "hexNumeric"))
}
name = Sys.getenv("EDI_GOLDEN_NAME", "robust_se_tier2_class_default_golden")
write_r_fixture(list(meta = meta, cases = out), name, c(
	"# Golden for test-robust-se-tier2-class-default-unchanged.R (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md",
	"# TODO-4): the tier-2 classes' class-default Wald outputs captured BEFORE edi_wald(se = , df = ) gained the HC / CR",
	"# values there (R/package_tests/robust_se_df_goldens/capture_tier2_class_default_golden.R, 2026-12-06)."))
for (nm in names(out)) cat(sprintf("%-55s %s est=%s se=%s p=%s ci=%s\n", nm, out[[nm]]$status, format(out[[nm]]$estimate, digits = 6),
	format(out[[nm]]$se, digits = 6), format(out[[nm]]$pval0, digits = 4), paste(format(out[[nm]]$ci, digits = 5), collapse = ",")))
