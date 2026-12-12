#!/usr/bin/env Rscript
# v1.1.0-TODO-299 (unified_procedure_api.md, Phase 3): put named test_that() blocks of a rewritten test file back
# to their pre-rewrite text in git (EDI_REWRITE_BASE, default HEAD) (the 1.0.x calls), for blocks the verbs cannot carry mechanically (e.g. a test that
# reads the private caches an old method leaves on the object, while a verb runs the call on an isolated work
# object). Each reverted block is listed in the residue file given, with the reason.
#
# Usage (from the repo's R/ directory):
#   Rscript package_tests/unified_api_migration/revert_test_blocks.R <file> <residue csv to append to> <reason> \
#       <test name> [<test name> ...]
# A test name of "*" reverts the whole file.

args = commandArgs(trailingOnly = TRUE)
f = args[1]; residue = args[2]; reason = args[3]; tests = args[-(1:3)]
# The pre-rewrite version: git ref EDI_REWRITE_BASE (default HEAD; set it to the last commit before the
# rewrite landed once the rewritten files are committed).
base = Sys.getenv("EDI_REWRITE_BASE", "HEAD")
head_txt = system2("git", c("show", paste0(base, ":R/", f)), stdout = TRUE)
cur_txt = readLines(f, warn = FALSE)
blocks = function(txt) {
	p = parse(text = txt, keep.source = TRUE)
	sr = attr(p, "srcref")
	out = list()
	for (i in seq_along(p)) {
		e = p[[i]]
		if (is.call(e) && identical(as.character(e[[1L]])[1L], "test_that") && is.character(e[[2L]])) {
			out[[e[[2L]]]] = c(sr[[i]][1L], sr[[i]][3L])
		}
	}
	out
}
if (identical(tests, "*")) {
	writeLines(head_txt, f)
	tests = "<whole file>"
} else {
	hb = blocks(head_txt); cb = blocks(cur_txt)
	miss = setdiff(tests, intersect(names(hb), names(cb)))
	if (length(miss)) stop("blocks not found: ", paste(miss, collapse = " | "))
	# replace from the bottom up so earlier line numbers stay valid
	ord = order(-vapply(tests, function(t) cb[[t]][1L], 0))
	for (t in tests[ord]) {
		r = cb[[t]]; h = hb[[t]]
		cur_txt = c(cur_txt[seq_len(r[1L] - 1L)], head_txt[h[1L]:h[2L]], cur_txt[-seq_len(r[2L])])
	}
	writeLines(cur_txt, f)
}
row = data.frame(file = f, test = tests, reason = reason)
utils::write.table(row, residue, sep = ",", row.names = FALSE, col.names = !file.exists(residue), append = file.exists(residue),
	qmethod = "double")
cat("reverted", length(tests), "block(s) in", f, "\n")
