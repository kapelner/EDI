#!/usr/bin/env Rscript
# v1.1.0-TODO-299 Phase 4 (unified_procedure_api.md §14, removal step): delete the test_that() blocks (or whole
# files) listed in a deletions CSV (columns file, test, reason; file relative to the repo root; test the
# test_that() description, or "<whole file>"). Rows whose block is not found are reported, not guessed.
#
# Usage (repo root): Rscript R/package_tests/unified_api_migration/apply_phase4_test_deletions.R <csv> [--dry-run]
# Prints one line per row: deleted / deleted_file / not_found / special. Pure text edits; loads nothing.

args = commandArgs(trailingOnly = TRUE)
csv = args[1]; dry = "--dry-run" %in% args
rows = utils::read.csv(csv, stringsAsFactors = FALSE)
status = character(nrow(rows))
for (f in unique(rows$file)) {
	idx = which(rows$file == f)
	if (!file.exists(f)) { status[idx] = "file_missing"; next }
	if (any(rows$test[idx] == "<whole file>")) {
		if (!dry) file.remove(f)
		status[idx] = "deleted_file"
		next
	}
	lines = readLines(f, warn = FALSE)
	ex = parse(f, keep.source = TRUE)
	srcrefs = attr(ex, "srcref")
	dead = rep(FALSE, length(lines))
	for (i in idx) {
		want = rows$test[i]
		if (startsWith(want, "<")) { status[i] = "special"; next }
		hit = FALSE
		for (k in seq_along(ex)) {
			e = ex[[k]]
			if (is.call(e) && identical(e[[1]], as.name("test_that")) && is.character(e[[2]]) && identical(e[[2]], want)) {
				sr = srcrefs[[k]]
				start = sr[1]
				# keep the comment lines directly above with the block
				while (start > 1 && grepl("^\\s*#", lines[start - 1L])) start = start - 1L
				dead[start:sr[3]] = TRUE
				hit = TRUE
			}
		}
		status[i] = if (hit) "deleted" else "not_found"
	}
	if (!dry && any(dead)) {
		out = lines[!dead]
		# collapse runs of blank lines the deletions left
		keep = !(c(FALSE, out[-1] == "" & out[-length(out)] == ""))
		writeLines(out[keep], f)
	}
}
rows$status = status
print(table(status))
for (i in which(!status %in% c("deleted", "deleted_file"))) cat(status[i], rows$file[i], "|", rows$test[i], "\n")
invisible(rows)
