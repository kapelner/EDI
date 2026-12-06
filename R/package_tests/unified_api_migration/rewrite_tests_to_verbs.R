#!/usr/bin/env Rscript
# v1.1.0-TODO-299 (unified_procedure_api.md §14, Phase 3): rewrite testthat files from the 1.0.x procedure
# methods / setters / getters to the unified verbs (unified_api_rewriter.R). Does not load the package.
#
# Usage (from the repo's R/ directory):
#   Rscript package_tests/unified_api_migration/rewrite_tests_to_verbs.R [--apply] [--report=<csv>]
#       [--files-from=<list>] [file ...]
# Without --apply it is a dry run: nothing is written, the report lists every rewrite and every residue entry
# (file, line, type, method, detail, old, new). With --apply the rewritten files are written in place (a file
# whose rewrite would not parse is never written).

args = commandArgs(trailingOnly = TRUE)
apply = "--apply" %in% args
report = sub("^--report=", "", grep("^--report=", args, value = TRUE))
from = sub("^--files-from=", "", grep("^--files-from=", args, value = TRUE))
files = args[!startsWith(args, "--")]
if (length(from)) files = c(files, readLines(from, warn = FALSE))
files = files[nzchar(trimws(files))]

here = file.path("package_tests", "unified_api_migration")
source(file.path(here, "unified_api_rewriter.R"))
rules = uar_load_map()
facts = uar_load_facts(here)

all_ev = list()
n_changed = 0L
for (f in files) {
	res = uar_rewrite_file(f, rules, facts, apply = apply)
	if (isTRUE(res$changed)) n_changed = n_changed + 1L
	if (nrow(res$events)) all_ev[[f]] = res$events
}
ev = if (length(all_ev)) do.call(rbind, all_ev) else data.frame()
if (length(report)) utils::write.csv(ev, report, row.names = FALSE)
if (nrow(ev)) print(table(ev$type))
cat(sprintf("%d files, %d %s\n", length(files), n_changed, if (apply) "rewritten" else "would change"))
