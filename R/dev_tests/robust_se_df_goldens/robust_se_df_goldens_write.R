# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) test 8: shared by the tier-3 / tier-4 / random-effects /
# quantile golden generators (generate_robust_se_df_goldens_{likelihood,cluster,random_effects,quantile}.R). Loads EDI
# without compiling (its designs build the KK pairs the references are computed on; no EDI SE is used), sources the
# testthat helpers that hold the data builders and the reference code, and writes a fixture as R source.
#
# Never compiles: pkgload::load_all(compile = FALSE) only (EDI/CLAUDE.md).

rseg_td = "R/EDI/tests/testthat"

rseg_setup = function(tier_helper, packages) {
	for (pk in packages) if (!requireNamespace(pk, quietly = TRUE)) stop("needs ", pk)
	suppressMessages(pkgload::load_all("R/EDI", compile = FALSE, quiet = TRUE, helpers = FALSE, export_all = TRUE))
	# testthat::test_path() resolves against the tests directory when called from outside a test
	options(testthat.default_path = rseg_td)
	# DesignFixedTestFixture (the unit designs) lives in a testthat helper
	sys.source(file.path(rseg_td, "helper-fixed-design-test-fixture.R"), envir = globalenv())
	sys.source(file.path(rseg_td, "helper-robust-se-tier3-4-goldens.R"), envir = globalenv())
	sys.source(file.path(rseg_td, tier_helper), envir = globalenv())
}

rseg_meta = function(packages, script) {
	list(generated = format(Sys.time(), "%Y-%m-%d %H:%M %Z"), R = R.version.string,
		packages = vapply(packages, function(p) as.character(utils::packageVersion(p)), character(1)), script = script)
}

# Writes `obj` as fixtures/<name>.R (dput, hex doubles, so values round-trip exactly; *.rds is gitignored).
rseg_write_r_fixture = function(obj, name, header) {
	con = file(file.path(rseg_td, "fixtures", paste0(name, ".R")), "w")
	on.exit(close(con))
	writeLines(c(header, "# Doubles are written in hex so they round-trip exactly. Generated, do not edit by hand.", paste0(name, " = ")), con)
	dput(obj, con, control = c("keepNA", "keepInteger", "niceNames", "showAttributes", "hexNumeric"))
}

rseg_report = function(tab, meta) {
	cat(sprintf("wrote %d cells (%d cases, %d classes); packages: %s\n", nrow(tab), length(unique(tab$case)), length(unique(tab$class)),
		paste(names(meta$packages), meta$packages, collapse = ", ")))
	print(table(tab$class))
}
