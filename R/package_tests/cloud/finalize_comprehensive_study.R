#!/usr/bin/env Rscript
# Finishes a cloud comprehensive-study campaign (.github/workflows/comprehensive-study.yml, last
# wave; release_v1_1_0.md TODO-194). For each response type it joins every wave's rows
# (<campaign-dir>/rows/<response>/wave-*.csv.xz), keeps the newest row per `id` (a re-planned
# call can repeat a piece; later waves win), and writes
#   <results-dir>/comprehensive_tests_results_nc_1_<response>.csv   for the audits, and
#   <campaign-dir>/rows/<response>.csv.xz                           the published raw rows,
# then removes the per-wave files. It also rebuilds the cost table from the campaign's own rows
# (<campaign-dir>/costs.csv), which the next campaign plans with.
#
# Usage: finalize_comprehensive_study.R --campaign-dir <dir> --results-dir <R/package_tests> [--audit-only true]
# --audit-only true reruns only the rep-variation audit on the joined results already in --results-dir
# (the per-wave files are gone after the first run), rewriting <campaign-dir>/audit/.

suppressPackageStartupMessages(library(data.table))

# Estimates must vary across reps. Before the 2026-11-12 per-case seeding, a single-rep run drew the
# first rep's data whatever rep it asked for, so "different" reps were byte-identical copies and
# every rate rested on a few draws. Each rep of a cell (class x dataset x design x beta_T) gets a
# fingerprint of all its deterministic results (estimate, asymptotic / Wald / jackknife p-values and
# CI bounds, 10 significant digits); replayed data gives identical fingerprints. A cell with a finite
# estimate on at least 10 reps FAILS when one fingerprint covers more than half of its reps. The old
# rule (fewer than half of the estimates distinct) flagged 434 cells in the v1.0.5 release cut
# (2026-12-06), all lattice-valued estimators that repeat legitimately: Hodges-Lehmann on integer
# outcomes, risk differences and exact log odds ratios on binary ones (8 distinct values in 44 reps on
# cars), while every other class in those cells varied and no value covered more than a third of the
# reps. Randomization and bootstrap results are left out, so random draws cannot hide replayed data.
rep_variation_runs = "^compute_(estimate|asymp_|wald_|jackknife_)"
rep_variation_check = function(d) {
	e = d[status == "ok" & grepl(rep_variation_runs, function_run)]
	if (!nrow(e)) return(NULL)
	num = function(x) if (is.null(x)) NA_real_ else signif(suppressWarnings(as.numeric(x)), 10)
	e[, `:=`(v1 = num(result_1), v2 = num(e[["result_2"]]))]
	fp = e[, .(fp = paste(sort(paste(function_run, v1, v2)), collapse = "|"),
		has_est = any(function_run == "compute_estimate" & is.finite(v1))),
		by = .(response_type, inference_class, dataset, design, beta_T, rep)]
	fp[(has_est), .(reps = .N, distinct = uniqueN(fp), most_common = max(table(fp))),
		by = .(response_type, inference_class, dataset, design, beta_T)][reps >= 10L & most_common > reps / 2]
}

write_rep_variation = function(variation, campaign_dir) {
	variation = rbindlist(variation)
	adir = file.path(campaign_dir, "audit"); dir.create(adir, recursive = TRUE, showWarnings = FALSE)
	fwrite(variation, file.path(adir, "rep_variation_failures.csv"))
	writeLines(as.character(nrow(variation)), file.path(adir, "rep_variation.count"))
	if (nrow(variation)) {
		cat(sprintf("::warning title=Comprehensive study::%d cell(s) whose results barely vary across reps (see audit/rep_variation_failures.csv)\n", nrow(variation)))
		print(head(variation, 20L))
	} else cat("rep variation: every cell's results vary across reps\n")
}

if (sys.nframe() == 0L) {
args = commandArgs(trailingOnly = TRUE)
opt = list()
for (i in seq(1L, length(args), by = 2L)) opt[[gsub("-", "_", sub("^--", "", args[[i]]))]] = args[[i + 1L]]
stopifnot(!is.null(opt$campaign_dir), !is.null(opt$results_dir))
rows_dir = file.path(opt$campaign_dir, "rows")
summary = list(); variation = list()

if (identical(opt$audit_only, "true")) {
	cols = c("rep", "response_type", "inference_class", "dataset", "design", "beta_T", "function_run", "status", "result_1", "result_2")
	for (f in Sys.glob(file.path(opt$results_dir, "comprehensive_tests_results_nc_1_*.csv")))
		variation[[f]] = rep_variation_check(fread(f, select = cols, colClasses = "character"))
	write_rep_variation(variation, opt$campaign_dir)
	quit(status = 0L)
}

for (rt in list.dirs(rows_dir, full.names = FALSE, recursive = FALSE)) {
	waves = sort(list.files(file.path(rows_dir, rt), pattern = "^wave-[0-9]+\\.csv\\.xz$", full.names = TRUE))
	if (!length(waves)) next
	d = rbindlist(lapply(waves, function(f) fread(cmd = paste("xz -dc", shQuote(f)), colClasses = "character")), fill = TRUE)
	n_all = nrow(d)
	d = d[!duplicated(id, fromLast = TRUE)]
	out = file.path(opt$results_dir, sprintf("comprehensive_tests_results_nc_1_%s.csv", rt))
	fwrite(d, out, na = "NA")
	pub = file.path(rows_dir, paste0(rt, ".csv"))
	file.copy(out, pub, overwrite = TRUE)
	unlink(paste0(pub, ".xz"))
	if (system2("xz", c("-T0", "-6", shQuote(pub))) != 0L) stop("xz failed on ", pub)
	unlink(file.path(rows_dir, rt), recursive = TRUE)
	variation[[rt]] = rep_variation_check(d)
	summary[[rt]] = data.table(response_type = rt, rows = nrow(d), duplicates_dropped = n_all - nrow(d),
		ok = sum(d$status == "ok", na.rm = TRUE), errors = sum(d$status == "error", na.rm = TRUE),
		timeouts = sum(grepl("timeout", d$skip_reason), na.rm = TRUE))
}
summary = rbindlist(summary)
fwrite(summary, file.path(opt$campaign_dir, "rows_summary.csv"))
print(summary)
write_rep_variation(variation, opt$campaign_dir)
here = dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L]))
st = system2("Rscript", c(shQuote(file.path(here, "build_comprehensive_study_costs.R")), shQuote(opt$results_dir),
	shQuote(file.path(opt$campaign_dir, "costs.csv"))))
if (st != 0L) stop("rebuilding the cost table failed")
}
