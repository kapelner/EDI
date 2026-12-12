#!/usr/bin/env Rscript
# v1.1.0-TODO-299 (unified_procedure_api.md, Phase 3): run ONE testthat file in its own R process (helpers and
# setup files of its directory loaded, as test_dir() does) and write one row per test_that() block to a CSV.
# Used for the before / after comparison of the testthat rewrite (run_test_shards.sh drives it).
#
# Usage (from the repo's R/ directory):
#   Rscript package_tests/unified_api_migration/run_one_test_file.R <test file> <out csv>
#
# Never builds anything: the package is loaded with pkgload::load_all(compile = FALSE) (CLAUDE.md).

args = commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L)
path = normalizePath(args[1])
out = args[2]

suppressMessages(pkgload::load_all("EDI", compile = FALSE, quiet = TRUE))
library(testthat)

name = sub("^test-?", "", sub("\\.[rR]$", "", basename(path)))
filter = paste0("^", gsub("([.\\\\+*?^$(){}|\\[\\]])", "\\\\\\1", name), "$")
t0 = proc.time()[["elapsed"]]
res = tryCatch(
	testthat::test_dir(dirname(path), filter = filter, reporter = "silent", stop_on_failure = FALSE,
		stop_on_warning = FALSE),
	error = function(e) e)
elapsed = proc.time()[["elapsed"]] - t0

if (inherits(res, "error")) {
	df = data.frame(file = basename(path), test = "<file error>", nb = 0L, failed = 0L, skipped = FALSE,
		error = TRUE, warning = 0L, passed = 0L, message = conditionMessage(res), stringsAsFactors = FALSE)
} else {
	df = as.data.frame(res)
	msgs = vapply(res, function(r) {
		bad = Filter(function(e) inherits(e, c("expectation_failure", "expectation_error")), r$results)
		if (!length(bad)) return("")
		paste(substr(vapply(bad, conditionMessage, ""), 1, 300), collapse = " || ")
	}, "")
	if (!nrow(df)) {
		df = data.frame(file = basename(path), test = "<no tests>", nb = 0L, failed = 0L, skipped = FALSE,
			error = FALSE, warning = 0L, passed = 0L, message = "", stringsAsFactors = FALSE)
	} else {
		df = data.frame(file = df$file, test = df$test, nb = df$nb, failed = df$failed, skipped = df$skipped,
			error = df$error, warning = df$warning, passed = df$passed, message = gsub("[\r\n]+", " ", msgs),
			stringsAsFactors = FALSE)
	}
}
df$elapsed_file = round(elapsed, 2)
utils::write.csv(df, out, row.names = FALSE)
