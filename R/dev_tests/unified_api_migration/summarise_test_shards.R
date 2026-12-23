#!/usr/bin/env Rscript
# v1.1.0-TODO-299 (unified_procedure_api.md, Phase 3): compare the before / after per-test CSVs written by
# migrate_and_compare.sh. Prints totals and writes <out dir>/comparison.csv with one row per (file, test):
# status before / after ("pass", "fail", "skip", "error", "timeout", "crash", "missing") and the after message.
#
# Usage: Rscript summarise_test_shards.R <out dir>

args = commandArgs(trailingOnly = TRUE)
outdir = args[1]
rd = function(sub) {
	fs = list.files(file.path(outdir, sub), pattern = "\\.csv$", full.names = TRUE)
	d = do.call(rbind, lapply(fs, function(f) {
		x = utils::read.csv(f, stringsAsFactors = FALSE)
		x$src = sub("\\.csv$", "", basename(f))
		x[, c("src", "test", "nb", "failed", "skipped", "error", "warning", "passed", "message")]
	}))
	d$status = ifelse(d$test == "<timeout>", "timeout", ifelse(d$test == "<crash>", "crash",
		ifelse(as.logical(d$error), "error", ifelse(d$failed > 0, "fail", ifelse(as.logical(d$skipped), "skip", "pass")))))
	d$key = paste(d$src, d$test, sep = " :: ")
	d[!duplicated(d$key), ]
}
b = rd("before"); a = rd("after")
a = a[a$src %in% b$src, ]
m = merge(b[, c("key", "src", "test", "status", "nb", "passed")], a[, c("key", "status", "nb", "passed", "message")],
	by = "key", all = TRUE, suffixes = c("_before", "_after"))
m$src = ifelse(is.na(m$src), sub(" :: .*$", "", m$key), m$src)
m$status_before[is.na(m$status_before)] = "missing"
m$status_after[is.na(m$status_after)] = "missing"
files_done = unique(a$src)
m = m[m$src %in% files_done, ]
cat(sprintf("files compared: %d\n", length(files_done)))
cat("tests before x after:\n"); print(table(before = m$status_before, after = m$status_after))
cat(sprintf("expectations passed: before %d, after %d\n", sum(m$passed_before, na.rm = TRUE), sum(m$passed_after, na.rm = TRUE)))
reg = m[m$status_before %in% c("pass", "skip") & !(m$status_after %in% c("pass", "skip")), ]
cat(sprintf("regressions (passed/skipped before, not after): %d tests in %d files\n", nrow(reg), length(unique(reg$src))))
utils::write.csv(m[order(m$src), ], file.path(outdir, "comparison.csv"), row.names = FALSE)
