#!/usr/bin/env Rscript
# v1.1.0-TODO-299 (unified_procedure_api.md, Phase 3): rewrite string literals holding OLD comprehensive-harness
# procedure labels (old method names, optionally with a `_<type>` suffix) to the new labels
# (`<verb>[:<family>[:<arg>=<value>,...]]`) with comprehensive_relabel() from
# R/package_tests/comprehensive_procedure_labels.R. Parse based: only STR_CONST tokens change.
#
# Usage (from the repo's R/ directory):
#   Rscript package_tests/unified_api_migration/relabel_comprehensive_label_literals.R [--apply] file ...

args = commandArgs(trailingOnly = TRUE)
apply = "--apply" %in% args
files = args[!startsWith(args, "--")]
source(file.path("package_tests", "comprehensive_procedure_labels.R"))
source(file.path("package_tests", "unified_api_migration", "unified_api_rewriter.R"))
map = comprehensive_label_map()
old_labels = map$old[map$kind == "label"]
for (f in files) {
	text = paste0(paste(readLines(f, warn = FALSE), collapse = "\n"), "\n")
	P = uar_parse(text)
	s = P$pd[P$pd$token == "STR_CONST", ]
	edits = data.frame(start = integer(), end = integer(), new = character(), stringsAsFactors = FALSE)
	for (i in seq_len(nrow(s))) {
		q = substr(s$text[i], 1L, 1L)
		v = substr(s$text[i], 2L, nchar(s$text[i]) - 1L)
		# every old-label token inside the literal (bare label, label plus "(delta=0.5)" / "(custom)" qualifier,
		# or a label embedded in a "||"-joined result id)
		m = gregexpr("(compute|approximate)_[A-Za-z0-9_.-]+", v)
		toks = regmatches(v, m)[[1L]]
		if (!length(toks)) next
		hit = vapply(toks, function(t) any(t == old_labels | startsWith(t, paste0(old_labels, "_"))), NA)
		if (!any(hit)) next
		new_toks = toks
		new_toks[hit] = comprehensive_relabel(toks[hit])
		if (anyNA(new_toks)) next
		nv = v
		regmatches(nv, m) = list(new_toks)
		if (identical(nv, v)) next
		edits = rbind(edits, data.frame(start = s$start[i], end = s$end[i], new = paste0(q, nv, q), stringsAsFactors = FALSE))
		cat(sprintf("%s:%d %s -> %s\n", basename(f), s$line1[i], v, nv))
	}
	if (apply && nrow(edits)) writeLines(sub("\n$", "", uar_apply_edits(text, edits)), f, useBytes = TRUE)
}
