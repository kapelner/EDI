#!/usr/bin/env Rscript
# Keeps only the comprehensive result rows whose (response type, inference label, design) the baseline run also
# covered, so a path-audit compare (compare_path_audits.R) measures changes rather than a wider run. A run that adds
# designs a class cannot serve (a sign test on unpaired designs) otherwise drops that class's estimable rates in
# path_audits.html although nothing regressed. v1.0.5 release cut, step 4 (DECISION-v1.0.5-TODO-206, 2026-12-06): the
# 50-rep regeneration runs every class on every design; the committed baseline came from local runs on fewer.
#
# The baseline cells come from the summary tables committed with the baseline (comprehensive_tests_{size,power,
# coverage,mse}.csv at --baseline-ref), which carry inference label x design x response type but not the dataset.
#
# Usage: filter_results_to_baseline_cells.R --results-dir DIR --out-dir DIR [--baseline-ref REF]
#   Writes DIR/comprehensive_tests_results_nc_1_<response>.csv (filtered) and DIR/baseline_cells_filter_summary.csv.

suppressPackageStartupMessages(library(data.table))

baseline_cells_from_tables = function(tables) {
	cells = rbindlist(lapply(tables, function(t) unique(t[, .(response_type, inference_class, design)])))
	unique(cells)
}

filter_rows_to_baseline_cells = function(rows, cells) {
	rows[cells, on = c("response_type", "inference_class", "design"), nomatch = NULL]
}

if (sys.nframe() == 0L) {
	args = commandArgs(trailingOnly = TRUE)
	opt = list(baseline_ref = "HEAD")
	for (i in seq(1L, length(args), by = 2L)) opt[[gsub("-", "_", sub("^--", "", args[[i]]))]] = args[[i + 1L]]
	stopifnot(!is.null(opt$results_dir), !is.null(opt$out_dir))
	top = system2("git", c("rev-parse", "--show-toplevel"), stdout = TRUE)
	tables = lapply(c("size", "power", "coverage", "mse"), function(nm) {
		txt = system2("git", c("-C", shQuote(top), "show", shQuote(sprintf("%s:R/package_tests/comprehensive_tests_%s.csv", opt$baseline_ref, nm))), stdout = TRUE)
		fread(text = paste(txt, collapse = "\n"), colClasses = "character")
	})
	cells = baseline_cells_from_tables(tables)
	dir.create(opt$out_dir, recursive = TRUE, showWarnings = FALSE)
	summary = list()
	for (f in Sys.glob(file.path(opt$results_dir, "comprehensive_tests_results_nc_1_*.csv"))) {
		rows = fread(f, colClasses = "character")
		kept = filter_rows_to_baseline_cells(rows, cells)
		fwrite(kept, file.path(opt$out_dir, basename(f)), na = "NA")
		summary[[f]] = data.table(file = basename(f), rows = nrow(rows), kept = nrow(kept),
			labels = uniqueN(rows$inference_class), labels_kept = uniqueN(kept$inference_class))
		rm(rows, kept); invisible(gc())
	}
	summary = rbindlist(summary)
	fwrite(summary, file.path(opt$out_dir, "baseline_cells_filter_summary.csv"))
	cat(sprintf("baseline %s: %d (response, label, design) cells\n", opt$baseline_ref, nrow(cells)))
	print(summary)
}
