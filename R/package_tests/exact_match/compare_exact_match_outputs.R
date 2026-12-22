#!/usr/bin/env Rscript
# Compares the outputs that run_exact_match_outputs.R recorded with the base
# branch's EDI and with a PR's EDI (v1.1.0-TODO-284 and v1.1.0-TODO-285).
#
# Every output is compared with identical(): no tolerance. The verdict is
#   exact-match         every output of every unit is bit-identical (and both
#                       sides ran the same units on the same datasets and
#                       thread counts). Only this verdict lets an agent's PR
#                       auto-merge (.github/workflows/agent-auto-merge.yml).
#   needs-owner-review  anything else: an output differs, exists on one side
#                       only, or timed out on either side. The PR waits for the
#                       owner (v1.1.0-TODO-285): a new solver, quadrature, start
#                       or summation order that is "close" is still a change,
#                       and tolerance differences pile up in the hard cases.
#   harness-error       the two runs are not comparable (different datasets,
#                       seeds or thread counts), or nothing was recorded. Units
#                       on one side only (a class the PR adds or removes) are
#                       not a harness error: their outputs exist on one side
#                       only, which is needs-owner-review.
#
# For needs-owner-review the report lists, per output and per dataset, the
# number of differing calls and the largest absolute and relative difference
# over every number in the returned objects (values, attributes, draws), with
# the hard-case datasets first. A difference in kind (an error on one side, a
# different length) is reported as a structural difference. With --rerun-base,
# outputs where the base branch's EDI did not reproduce itself are marked
# "base not reproducible": the difference is not the PR's, but it is still not
# an exact match.
#
# Usage:
#   Rscript compare_exact_match_outputs.R --base <rds or dir> --head <rds or dir>
#     [--rerun-base <rds or dir>] [--report <report.md>] [--csv <diffs.csv>]
#     [--verdict <verdict.json>] [--units-out <units.txt>] [--max-rows 200]
# A directory means every *.rds in it (one per shard), merged.
# Exit status: 0 exact-match, 1 needs-owner-review, 2 harness-error.
# Base R only.

args = commandArgs(trailingOnly = TRUE)
opt = function(name, default = NULL) {
	i = match(paste0("--", name), args)
	if (is.na(i) || i == length(args)) default else args[[i + 1L]]
}
base_path = opt("base"); head_path = opt("head")
if (is.null(base_path) || is.null(head_path)) {
	cat("usage: compare_exact_match_outputs.R --base <rds|dir> --head <rds|dir> [--rerun-base <rds|dir>] [--report f] [--csv f] [--verdict f]\n", file = stderr())
	quit(status = 2L, save = "no")
}
max_rows = as.integer(opt("max-rows", "200"))

read_side = function(path) {
	files = if (dir.exists(path)) sort(list.files(path, pattern = "\\.rds$", full.names = TRUE)) else path
	runs = lapply(files, readRDS)
	outputs = do.call(c, lapply(runs, `[[`, "outputs"))
	metas = lapply(runs, `[[`, "meta")
	list(outputs = if (is.null(outputs)) list() else outputs, metas = metas,
		units = sort(unlist(lapply(metas, `[[`, "units"))),
		hard_case = if (length(metas)) metas[[1L]]$hard_case else character())
}

lines = character()
emit = function(...) lines <<- c(lines, paste0(...))
finish = function(verdict, status, extra = list()) {
	report = opt("report")
	if (!is.null(report)) writeLines(lines, report)
	step_summary = Sys.getenv("GITHUB_STEP_SUMMARY")
	if (nzchar(step_summary)) cat(lines, file = step_summary, sep = "\n", append = TRUE)
	cat(lines, sep = "\n")
	vfile = opt("verdict")
	if (!is.null(vfile)) {
		fields = c(list(verdict = verdict), extra)
		json = paste0("{", paste(vapply(names(fields), function(k) {
			v = fields[[k]]
			paste0("\"", k, "\": ", if (is.character(v)) paste0("\"", gsub("\"", "\\\\\"", v), "\"") else format(v))
		}, character(1)), collapse = ", "), "}")
		writeLines(json, vfile)
	}
	quit(status = status, save = "no")
}

emit("## Exact-match check (v1.1.0-TODO-284)")
emit("")
read_or_fail = function(path, side) tryCatch(read_side(path), error = function(e) {
	emit("**Verdict: harness-error.** Cannot read the ", side, " outputs (", path, "): ", conditionMessage(e))
	finish("harness-error", 2L)
})
base = read_or_fail(base_path, "base")
head = read_or_fail(head_path, "PR")
# The two runs must be comparable: same harness inputs, same units, same thread counts.
harness_problems = character()
meta_field = function(side, f) unique(lapply(side$metas, `[[`, f))
for (f in c("dataset_md5", "set_version", "threads", "threads_obtained", "seeds")) {
	if (!identical(meta_field(base, f), meta_field(head, f))) harness_problems = c(harness_problems, paste0("`", f, "` differs between the base and PR runs"))
}
if (!length(base$outputs)) harness_problems = c(harness_problems, "the base run recorded no outputs")
if (length(harness_problems)) {
	emit("**Verdict: harness-error.** The two runs cannot be compared:")
	emit("")
	for (p in harness_problems) emit("- ", p)
	finish("harness-error", 2L)
}

# ---- comparison -------------------------------------------------------------------------------------
# Every number in an object, with a path, attributes included.
numeric_leaves = function(x, path = "") {
	out = list()
	if (is.numeric(x) || is.logical(x)) out[[if (nzchar(path)) path else "."]] = as.numeric(unclass(x))
	if (is.list(x)) {
		nms = names(x)
		for (i in seq_along(x)) out = c(out, numeric_leaves(x[[i]], paste0(path, "$", if (!is.null(nms) && nzchar(nms[i])) nms[i] else i)))
	}
	a = attributes(x)
	for (nm in setdiff(names(a), c("names", "class", "dim", "dimnames", "row.names"))) out = c(out, numeric_leaves(a[[nm]], paste0(path, "@", nm)))
	out
}
is_error = function(rec) is.list(rec) && is.list(rec$value) && !is.null(rec$value$error)

describe = function(rec) {
	if (identical(rec, "<timeout>")) return("timeout")
	if (is.null(rec)) return("missing")
	if (is_error(rec)) return(paste0("error: ", substr(rec$value$error, 1L, 120L)))
	"value"
}

diff_numbers = function(b, h) {
	lb = numeric_leaves(b); lh = numeric_leaves(h)
	if (!identical(names(lb), names(lh))) return(list(structural = "different structure (fields or attributes)", abs = NA_real_, rel = NA_real_))
	max_abs = 0; max_rel = 0; structural = NA_character_
	for (p in names(lb)) {
		x = lb[[p]]; y = lh[[p]]
		if (length(x) != length(y)) { structural = paste0("length of ", p, " differs"); next }
		if (!length(x)) next
		same_na = is.na(x) == is.na(y)
		if (!all(same_na)) { structural = paste0("NA pattern of ", p, " differs"); next }
		ok = !is.na(x) & !is.na(y)
		inf = ok & (is.infinite(x) | is.infinite(y))
		if (any(inf & x != y)) { structural = paste0("infinite value in ", p, " differs"); next }
		ok = ok & !inf
		if (!any(ok)) next
		d = abs(x[ok] - y[ok])
		max_abs = max(max_abs, d)
		max_rel = max(max_rel, d / pmax(abs(x[ok]), abs(y[ok]), .Machine$double.xmin))
	}
	list(structural = structural, abs = max_abs, rel = max_rel)
}

keys = sort(union(names(base$outputs), names(head$outputs)))
rerun = if (!is.null(opt("rerun-base"))) read_or_fail(opt("rerun-base"), "base rerun") else NULL
rows = list()
n_match = 0L
for (k in keys) {
	b = base$outputs[[k]]; h = head$outputs[[k]]
	if (!is.null(b) && !is.null(h) && identical(b, h) && !identical(b, "<timeout>")) { n_match = n_match + 1L; next }
	parts = strsplit(k, "|", fixed = TRUE)[[1L]]
	kind = describe(b); kind_h = describe(h)
	status = if (identical(b, "<timeout>") || identical(h, "<timeout>")) "timeout"
		else if (is.null(b)) "only in PR run" else if (is.null(h)) "only in base run" else "differs"
	note = NA_character_; dabs = NA_real_; drel = NA_real_
	if (status == "differs") {
		if (kind != "value" || kind_h != "value") {
			note = paste0("base: ", kind, "; PR: ", kind_h)
		} else {
			d = diff_numbers(b$value, h$value)
			dabs = d$abs; drel = d$rel
			if (!is.na(d$structural)) note = d$structural
			else if (!identical(b$warnings, h$warnings)) note = if (identical(dabs, 0)) "warnings differ" else "values and warnings differ"
			else if (identical(dabs, 0)) note = "non-numeric part differs"
		}
	}
	if (!is.null(rerun) && k %in% names(rerun$outputs) && !identical(rerun$outputs[[k]], b)) {
		note = paste(c(if (!is.na(note)) note, "base not reproducible"), collapse = "; ")
	}
	output = parts[[length(parts)]]
	rows[[length(rows) + 1L]] = data.frame(key = k, kind = parts[[1L]], dataset = parts[[2L]], subject = parts[[3L]],
		output = output, hard_case = if (parts[[2L]] %in% names(base$hard_case)) base$hard_case[[parts[[2L]]]] else NA_character_,
		status = status, max_abs = dabs, max_rel = drel, note = note, stringsAsFactors = FALSE)
}

emit(length(keys), " outputs compared: ", n_match, " identical, ", length(rows), " not.")
only_base = setdiff(base$units, head$units); only_head = setdiff(head$units, base$units)
if (length(only_base) || length(only_head)) {
	# A class or design one side has and the other lacks (its outputs are "only in" one run below).
	emit("")
	emit("Units run on one side only: ", length(only_base), " base, ", length(only_head), " PR (e.g. ",
		paste(utils::head(c(only_base, only_head), 5L), collapse = ", "), ").")
}
emit("")
if (!length(rows)) {
	emit("**Verdict: exact-match.** Every output is bit-identical to the base branch at every seed and thread count (",
		paste(unique(unlist(meta_field(base, "threads"))), collapse = ", "), " threads).")
	finish("exact-match", 0L, list(outputs = length(keys), differing = 0L))
}

diffs = do.call(rbind, rows)
csv = opt("csv")
if (!is.null(csv)) utils::write.csv(diffs, csv, row.names = FALSE)
# The units that differ, one id per line, for run_exact_match_outputs.R --units (the gate
# reruns the base on them to tell a PR's change from a base that does not reproduce).
units_out = opt("units-out")
if (!is.null(units_out)) writeLines(unique(paste(diffs$kind, diffs$dataset, diffs$subject, sep = "|")), units_out)

# Summary: one row per (dataset, subject, output), hard cases first, then the largest relative difference.
grp = split(diffs, paste(diffs$dataset, diffs$subject, diffs$output, sep = "\r"))
summary_rows = do.call(rbind, lapply(grp, function(g) {
	fin = function(v) if (all(is.na(v))) NA_real_ else max(v, na.rm = TRUE)
	data.frame(dataset = g$dataset[1L], hard_case = g$hard_case[1L], subject = g$subject[1L], output = g$output[1L],
		calls = nrow(g), status = paste(sort(unique(g$status)), collapse = ", "), max_abs = fin(g$max_abs), max_rel = fin(g$max_rel),
		note = paste(sort(unique(stats::na.omit(g$note))), collapse = "; "), stringsAsFactors = FALSE)
}))
is_hard = !is.na(summary_rows$hard_case) & summary_rows$hard_case != "none"
rel_key = ifelse(is.na(summary_rows$max_rel), Inf, summary_rows$max_rel)
summary_rows = summary_rows[order(!is_hard, -rel_key, summary_rows$dataset, summary_rows$subject, summary_rows$output), , drop = FALSE]

n_timeout = sum(diffs$status == "timeout")
n_unrepro = sum(grepl("base not reproducible", diffs$note, fixed = TRUE))
emit("**Verdict: needs-owner-review.** ", nrow(diffs), " output(s) are not bit-identical",
	if (n_timeout) paste0(" (", n_timeout, " timed out)") else "",
	if (n_unrepro) paste0("; ", n_unrepro, " of them do not reproduce on the base branch itself") else "", ".")
emit("This PR will not auto-merge; the owner reviews it (v1.1.0-TODO-285).")
emit("")
emit("Largest differences per output and dataset, hard cases first",
	if (nrow(summary_rows) > max_rows) paste0(" (first ", max_rows, " of ", nrow(summary_rows), "; the full list is in the artifact)") else "", ":")
emit("")
emit("| dataset | hard case | class / design | output | calls | max abs diff | max rel diff | status / note |")
emit("|---|---|---|---|---|---|---|---|")
fmt = function(v) ifelse(is.na(v), "–", formatC(v, format = "g", digits = 3))
for (i in seq_len(min(nrow(summary_rows), max_rows))) {
	r = summary_rows[i, ]
	emit("| ", r$dataset, " | ", r$hard_case, " | ", r$subject, " | ", r$output, " | ", r$calls, " | ", fmt(r$max_abs), " | ",
		fmt(r$max_rel), " | ", r$status, if (nzchar(r$note)) paste0("; ", r$note) else "", " |")
}
finish("needs-owner-review", 1L, list(outputs = length(keys), differing = nrow(diffs), timeouts = n_timeout,
	base_not_reproducible = n_unrepro))
