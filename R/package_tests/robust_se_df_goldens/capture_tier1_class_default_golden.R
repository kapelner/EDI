#!/usr/bin/env Rscript
# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) TODO-2 / TODO-3, golden-first: the
# class-default Wald outputs of the tier-1 classes BEFORE edi_wald(se = , df = ) gained the HC / CR
# values (captured 2026-12-06 from the working tree). Test
# R/EDI/tests/testthat/test-robust-se-tier1-class-default-unchanged.R asserts that the default
# edi_wald() and edi_wald(se = "class_default", df = "class_default") still give these numbers, and
# that the OLS / Lin CR2 SE and df on cluster designs are unchanged.
#
# Usage (repo root, 2 cores; run only to RE-capture, which changes the golden on purpose):
#   OMP_NUM_THREADS=2 nice taskset -c 0,1 Rscript R/package_tests/robust_se_df_goldens/capture_tier1_class_default_golden.R

suppressPackageStartupMessages(pkgload::load_all("R/EDI", compile = FALSE, quiet = TRUE))
td = "R/EDI/tests/testthat"
for (f in c("helper-fixed-design-test-fixture.R", "helper-unified-api-fixtures.R", "helper-robust-se-linear-fixtures.R")) sys.source(file.path(td, f), envir = globalenv())

designs = list(
	unit = function(rt) rse_lin_unit_design(rt),
	cluster = function(rt) rse_lin_cluster_design(rt),
	pair = function(rt) if (identical(rt, "continuous")) rse_lin_pair_design() else NULL,
	kk14 = function(rt) unified_api_fixture_design(rt, "kk14"))

grab = function(fn) tryCatch(suppressWarnings(as.numeric(fn())), error = function(e) structure(NA_real_, error = conditionMessage(e)))
out = list()
for (cl in names(RSE_LIN_CLASSES)) for (dk in names(designs)) {
	rt = RSE_LIN_CLASSES[[cl]]
	des = designs[[dk]](rt)
	if (is.null(des)) next
	inf = tryCatch(rse_lin_new(cl, des), error = function(e) NULL)
	if (is.null(inf)) { out[[paste(cl, dk, sep = "__")]] = list(status = "construct_error"); next }
	inf2 = rse_lin_new(cl, des)
	r = list(status = "ok",
		estimate = grab(function() inf$compute_estimate()),
		old_ci = grab(function() inf$.__enclos_env__$private$compute_asymp_confidence_interval_private(alpha = 0.05)),
		old_pval0 = grab(function() inf$.__enclos_env__$private$compute_asymp_two_sided_pval_private(delta = 0)),
		old_pval3 = grab(function() inf$.__enclos_env__$private$compute_asymp_two_sided_pval_private(delta = 0.3)),
		se = grab(function() inf2$compute_se()),
		ci = grab(function() inf2$compute_ci(alpha = 0.05)),
		ci10 = grab(function() inf2$compute_ci(procedure = edi_wald(), alpha = 0.1)),
		pval0 = grab(function() inf2$compute_pval()),
		pval3 = grab(function() inf2$compute_pval(procedure = edi_wald(), delta = 0.3)),
		pval_greater = grab(function() inf2$compute_pval(procedure = edi_wald(), alternative = "greater")),
		df = grab(function() inf$.__enclos_env__$private$cached_values$df),
		cluster_robust_se_applied = isTRUE(inf$.__enclos_env__$private$cached_values$cluster_robust_se_applied))
	out[[paste(cl, dk, sep = "__")]] = r
}
meta = list(captured = format(Sys.time(), "%Y-%m-%d %H:%M %Z"),
	git_head = tryCatch(system("git rev-parse --short HEAD", intern = TRUE), error = function(e) "?"),
	R = R.version.string)
# Writes `obj` as fixtures/<name>.R (dput, hex doubles, so values round-trip exactly; *.rds is gitignored).
write_r_fixture = function(obj, name, header) {
	con = file(file.path(td, "fixtures", paste0(name, ".R")), "w")
	on.exit(close(con))
	writeLines(c(header, "# Doubles are written in hex so they round-trip exactly. Generated, do not edit by hand.", paste0(name, " = ")), con)
	dput(obj, con, control = c("keepNA", "keepInteger", "niceNames", "showAttributes", "hexNumeric"))
}
write_r_fixture(list(meta = meta, cases = out), "robust_se_tier1_class_default_golden", c(
	"# Golden for test-robust-se-tier1-class-default-unchanged.R (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md",
	"# TODO-2 / TODO-3): the tier-1 classes' class-default Wald outputs captured BEFORE edi_wald(se = , df = ) gained the",
	"# HC / CR values (R/package_tests/robust_se_df_goldens/capture_tier1_class_default_golden.R, 2026-12-06)."))
for (nm in names(out)) cat(sprintf("%-55s %s se=%s df=%s cr=%s\n", nm, out[[nm]]$status, format(out[[nm]]$se, digits = 6),
	format(out[[nm]]$df, digits = 6), out[[nm]]$cluster_robust_se_applied))
