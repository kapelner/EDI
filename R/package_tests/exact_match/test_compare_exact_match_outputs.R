#!/usr/bin/env Rscript
# Self-test of compare_exact_match_outputs.R (v1.1.0-TODO-284 / v1.1.0-TODO-285),
# on synthetic run files: no EDI needed, a few seconds.
#
# Checks the verdicts and exit codes the merge gate relies on:
#   identical runs                      -> exact-match, exit 0
#   one number changed in its last bit  -> needs-owner-review, exit 1, reported with
#                                          its relative difference, hard case first
#   a timeout on either side            -> needs-owner-review (never a match)
#   an output on one side only          -> needs-owner-review
#   an error on one side                -> needs-owner-review, structural note
#   a different dataset md5 / thread set -> harness-error, exit 2
#   --rerun-base that disagrees         -> "base not reproducible" in the CSV
#
# Usage: Rscript R/package_tests/exact_match/test_compare_exact_match_outputs.R

here = local({
	args = commandArgs(trailingOnly = FALSE)
	f = sub("^--file=", "", args[grep("^--file=", args)])
	if (length(f)) dirname(normalizePath(f)) else file.path("R", "package_tests", "exact_match")
})
compare = file.path(here, "compare_exact_match_outputs.R")
rscript = file.path(R.home("bin"), "Rscript")
tmp = tempfile("exact_match_selftest_")
dir.create(tmp)
on.exit(unlink(tmp, recursive = TRUE), add = TRUE)

failures = 0L
check = function(ok, what) {
	cat(if (isTRUE(ok)) "ok   " else "FAIL ", what, "\n", sep = "")
	if (!isTRUE(ok)) failures <<- failures + 1L
}

meta = function(threads = c(1L, 2L), md5 = c(a = "x", b = "y")) list(
	dataset_md5 = md5, set_version = 1L, threads = threads, threads_obtained = threads, seeds = 1L,
	units = c("inference|a|C", "inference|b|C"), hard_case = c(a = "none", b = "separation"))
result = function(v) {
	x = structure(v, quantity = "estimate", diagnostics = list(df = 10.5))
	list(value = x, warnings = character())
}
outputs = list(
	"inference|a|C|seed=1|threads=1|estimate" = result(1.25),
	"inference|b|C|seed=1|threads=1|estimate" = result(0.1),
	"inference|b|C|seed=1|threads=1|ci" = result(c(-0.5, 0.7))
)
write_run = function(name, outs, m = meta()) {
	p = file.path(tmp, paste0(name, ".rds"))
	saveRDS(list(meta = m, outputs = outs), p)
	p
}
run = function(base, head, extra = character()) {
	verdict = file.path(tmp, "verdict.json")
	csv = file.path(tmp, "diffs.csv")
	unlink(c(verdict, csv))
	out = suppressWarnings(system2(rscript, c(shQuote(compare), "--base", shQuote(base), "--head", shQuote(head),
		"--verdict", shQuote(verdict), "--csv", shQuote(csv), extra), stdout = TRUE, stderr = TRUE))
	status = attr(out, "status")
	list(status = if (is.null(status)) 0L else status, out = paste(out, collapse = "\n"),
		verdict = if (file.exists(verdict)) readLines(verdict) else "",
		csv = if (file.exists(csv)) utils::read.csv(csv, stringsAsFactors = FALSE) else NULL)
}

base = write_run("base", outputs)

r = run(base, write_run("same", outputs))
check(r$status == 0L && grepl("\"exact-match\"", r$verdict), "identical runs are an exact match")

ulp = outputs
ulp[["inference|a|C|seed=1|threads=1|estimate"]]$value[1] = 1.25 * (1 + .Machine$double.eps)
ulp[["inference|b|C|seed=1|threads=1|ci"]]$value[2] = 0.7 + 1e-9
r = run(base, write_run("ulp", ulp))
check(r$status == 1L && grepl("needs-owner-review", r$verdict), "a last-bit change needs owner review")
check(nrow(r$csv) == 2L && isTRUE(r$csv$max_rel[r$csv$dataset == "a"] > 0) && r$csv$max_rel[r$csv$dataset == "a"] < 1e-15,
	"the report gives the last-bit relative difference")
table_rows = grep("^\\| [ab] \\|", strsplit(r$out, "\n")[[1L]], value = TRUE)
check(length(table_rows) == 2L && startsWith(table_rows[1L], "| b | separation"), "hard-case datasets are listed first")

attr_change = outputs
attr(attr_change[["inference|a|C|seed=1|threads=1|estimate"]]$value, "diagnostics")$df = 10.5000001
r = run(base, write_run("attr", attr_change))
check(r$status == 1L, "a changed number inside an attribute is not a match")

timeout = outputs
timeout[["inference|a|C|seed=1|threads=1|estimate"]] = "<timeout>"
r = run(base, write_run("timeout", timeout))
check(r$status == 1L && any(r$csv$status == "timeout"), "a timeout is never a match")
r = run(write_run("timeout_both", timeout), write_run("timeout_both2", timeout))
check(r$status == 1L, "a timeout on both sides is still not a match")

extra = outputs
extra[["inference|a|C|seed=1|threads=1|se"]] = result(0.3)
r = run(base, write_run("extra", extra))
check(r$status == 1L && any(r$csv$status == "only in PR run"), "an output present on one side only is not a match")

err = outputs
err[["inference|b|C|seed=1|threads=1|estimate"]] = list(value = list(error_class = "simpleError", error = "boom"), warnings = character())
r = run(base, write_run("err", err))
check(r$status == 1L && any(grepl("base: value; PR: error: boom", r$csv$note, fixed = TRUE)), "an error on one side is a structural difference")

warn = outputs
warn[["inference|a|C|seed=1|threads=1|estimate"]]$warnings = "simpleWarning: new"
r = run(base, write_run("warn", warn))
check(r$status == 1L && any(r$csv$note == "warnings differ"), "a changed warning is not a match")

r = run(base, write_run("threads", outputs, meta(threads = c(1L, 4L))))
check(r$status == 2L && grepl("harness-error", r$verdict), "different thread counts are a harness error")
r = run(base, write_run("md5", outputs, meta(md5 = c(a = "x", b = "z"))))
check(r$status == 2L, "a different dataset set is a harness error")

rerun = outputs
rerun[["inference|a|C|seed=1|threads=1|estimate"]]$value[1] = 1.26
r = run(base, write_run("ulp2", ulp), c("--rerun-base", shQuote(write_run("rerun", rerun))))
check(r$status == 1L && any(grepl("base not reproducible", r$csv$note, fixed = TRUE)), "a base that does not reproduce itself is marked")

dir.create(file.path(tmp, "shards_base")); dir.create(file.path(tmp, "shards_head"))
m1 = meta(); m1$units = "inference|a|C"; m2 = meta(); m2$units = "inference|b|C"
saveRDS(list(meta = m1, outputs = outputs[1L]), file.path(tmp, "shards_base", "1.rds"))
saveRDS(list(meta = m2, outputs = outputs[2:3]), file.path(tmp, "shards_base", "2.rds"))
invisible(file.copy(file.path(tmp, "shards_base", c("1.rds", "2.rds")), file.path(tmp, "shards_head")))
r = run(file.path(tmp, "shards_base"), file.path(tmp, "shards_head"))
check(r$status == 0L, "shard directories are merged")

if (failures) {
	cat(failures, "check(s) failed\n")
	quit(status = 1L, save = "no")
}
cat("all checks passed\n")
