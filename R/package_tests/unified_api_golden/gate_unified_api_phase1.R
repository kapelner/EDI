#!/usr/bin/env Rscript
# v1.1.0-TODO-299, Phase 1 gate (unified_procedure_api.md §14): every golden case, translated through
# the old -> new migration map (R/EDI/inst/extdata/unified_api_migration_map.csv) into a verb call
# with an explicit spec, must reproduce the snapshot under the D2 rule (compare_to_unified_api_golden.R)
# for every `ok` case and refuse every recorded `error` case.
#
# Usage (repo root, 2 cores):
#   OMP_NUM_THREADS=2 nice taskset -c 0,1 Rscript R/package_tests/unified_api_golden/gate_unified_api_phase1.R \
#       <out_dir> [stratified|all] [--per 3] [--max-old-elapsed 60]
# Resumable: finished chunks in <out_dir>/chunk_*.rds are skipped. Summarize with
#   Rscript gate_unified_api_phase1.R <out_dir> summary

suppressPackageStartupMessages(pkgload::load_all("/home/kapelner/workspace/EDI/R/EDI", compile = FALSE, quiet = TRUE))
source("/home/kapelner/workspace/EDI/R/package_tests/unified_api_golden/compare_to_unified_api_golden.R")
`%||%` = function(x, y) if (is.null(x)) y else x

#' Translate one golden case into the verb call the migration map names, and run it. Since the R7 recapture
#' (v1.1.0-TODO-299 Phase 4 gate) the translation lives in capture_unified_api_golden.R (golden_verb_call()),
#' shared with the verb-keyed snapshot.
if (!exists("golden_verb_call", mode = "function")) sys.source(file.path(UNIFIED_API_GOLDEN_DIR, "capture_unified_api_golden.R"), envir = globalenv())
translate_golden_case = function(case, inf) {
	tr = golden_verb_call(case, edi_unified_class_support(inf))
	if (identical(tr$family, "wald")) tr$call = gate_pin_class_default_se(tr$call)
	golden_post(golden_eval_verb_call(tr$call, inf), tr$post)
}

#' hc_sandwich_standard_errors_all_classes.md TODO-10 (2026-12-12) made edi_wald(se = "auto") the robust default
#' (HC2, or CR2b on cluster / KK-pair designs) on the tier-1/2 classes. This gate checks the verbs against the 1.0.x
#' numbers, which used the class's own SE, so a translated edi_wald() call with no `se` pins se = "class_default"
#' (a no-op on every other class, where "auto" resolves to it). The verb-keyed capture (golden_verb_call()) is unchanged.
gate_pin_class_default_se = function(cl) {
	i = match("procedure", names(cl))
	if (is.na(i)) return(cl)
	sp = cl[[i]]
	if (is.call(sp) && identical(sp[[1L]], as.name("edi_wald")) && !("se" %in% names(sp))) {
		sp$se = "class_default"
		cl[[i]] = sp
	}
	cl
}

select_cases = function(golden, mode, per = 3L, max_old_elapsed = 60) {
	idx = golden$index
	idx = idx[idx$status %in% c("ok", "error"), , drop = FALSE]
	if (identical(mode, "all")) return(idx$case_id)
	if (startsWith(mode, "sample:")) {
		set.seed(11L)
		keys = paste(idx$class, idx$method, sep = "::")
		first = vapply(split(seq_len(nrow(idx)), keys), function(ii) ii[1L], integer(1))
		n = as.integer(sub("sample:", "", mode))
		return(idx$case_id[sort(sample(first, min(n, length(first))))])
	}
	idx = idx[is.na(idx$elapsed) | idx$elapsed <= max_old_elapsed, , drop = FALSE]
	set.seed(4L)
	keys = paste(idx$class, idx$method, sep = "::")
	pick = unlist(lapply(split(seq_len(nrow(idx)), keys), function(ii) {
		# one error case if any, the cheapest ok case, then random others (setters varied first)
		err = ii[idx$status[ii] == "error"]; ok = ii[idx$status[ii] == "ok"]
		chosen = c(if (length(err)) err[1L], if (length(ok)) ok[which.min(idx$elapsed[ok])])
		withset = setdiff(ok[nzchar(idx$setters[ok])], chosen)
		if (length(withset)) chosen = c(chosen, withset[sample.int(length(withset), 1L)])
		rest = setdiff(c(ok, err), chosen)
		if (length(chosen) < per && length(rest)) chosen = c(chosen, rest[sample.int(length(rest), min(per - length(chosen), length(rest)))])
		chosen
	}), use.names = FALSE)
	idx$case_id[sort(unique(pick))]
}

#' DECISION-v1.1.0-TODO-299i: golden cases where the verbs' (correct) behaviour differs from the old
#' method on purpose, recorded in accepted_golden_exceptions.csv; reported as "accepted_exception".
GATE_ACCEPTED_EXCEPTIONS_FILE = file.path(UNIFIED_API_GOLDEN_DIR, "accepted_golden_exceptions.csv")
gate_apply_accepted_exceptions = function(cmp, file = GATE_ACCEPTED_EXCEPTIONS_FILE) {
	if (!file.exists(file) || !nrow(cmp)) return(cmp)
	ex = utils::read.csv(file, stringsAsFactors = FALSE)
	hit = cmp$verdict == "fail" & cmp$case_id %in% ex$case_id
	cmp$verdict[hit] = "accepted_exception"
	cmp$detail[hit] = paste0(cmp$detail[hit], " [", ex$decision[match(cmp$case_id[hit], ex$case_id)], ": ",
		ex$reason[match(cmp$case_id[hit], ex$case_id)], "]")
	cmp
}

run_gate = function(out_dir, mode = "stratified", per = 3L, max_old_elapsed = 60, chunk_size = 50L, exclude_dir = "") {
	dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
	if (!exists("golden_cap_threads", mode = "function")) sys.source(file.path(UNIFIED_API_GOLDEN_DIR, "capture_unified_api_golden.R"), envir = globalenv())
	golden_cap_threads()
	golden = load_unified_api_golden()
	ids_file = file.path(out_dir, "ids.rds")
	ids = if (file.exists(ids_file)) readRDS(ids_file) else {
		x = select_cases(golden, mode, per, max_old_elapsed)
		# --exclude-dir: skip cases already compared in another gate run (e.g. "all" after "stratified")
		if (length(exclude_dir) && nzchar(exclude_dir)) {
			done = unlist(lapply(list.files(exclude_dir, pattern = "^chunk_.*\\.rds$", full.names = TRUE), function(f) readRDS(f)$case_id))
			x = setdiff(x, done)
		}
		saveRDS(x, ids_file); x
	}
	chunks = split(ids, ceiling(seq_along(ids) / chunk_size))
	cat(sprintf("[gate] %d cases in %d chunks (mode %s)\n", length(ids), length(chunks), mode))
	for (k in seq_along(chunks)) {
		f = file.path(out_dir, sprintf("chunk_%04d.rds", k))
		if (file.exists(f)) next
		t0 = Sys.time()
		these = chunks[[k]]
		cmp = gate_apply_accepted_exceptions(compare_to_unified_api_golden(translate_golden_case, golden, case_filter = function(cs) cs$case_id %in% these, verbose = FALSE))
		saveRDS(cmp, f)
		cat(sprintf("[gate] chunk %d/%d: %s (%.0f s)\n", k, length(chunks),
			paste(names(table(cmp$verdict)), table(cmp$verdict), sep = "=", collapse = " "), as.numeric(difftime(Sys.time(), t0, units = "secs"))))
	}
	invisible(summarize_gate(out_dir))
}

summarize_gate = function(out_dir) {
	fs = list.files(out_dir, pattern = "^chunk_.*\\.rds$", full.names = TRUE)
	cmp = gate_apply_accepted_exceptions(do.call(rbind, lapply(fs, readRDS)))
	utils::write.csv(cmp, file.path(out_dir, "gate_results.csv"), row.names = FALSE)
	cat(sprintf("[gate] %d cases compared, %d classes, %d methods, %d class x method pairs\n", nrow(cmp),
		length(unique(cmp$class)), length(unique(cmp$method)), nrow(unique(cmp[, c("class", "method")]))))
	print_golden_comparison(cmp, max_rows = 200)
	invisible(cmp)
}

if (!interactive() && identical(sys.nframe(), 0L)) {
	argv = commandArgs(trailingOnly = TRUE)
	out_dir = argv[1]
	mode = if (length(argv) >= 2) argv[2] else "stratified"
	gi = function(flag, default) { i = match(flag, argv); if (is.na(i)) default else as.numeric(argv[i + 1L]) }
	ex = match("--exclude-dir", argv); ex = if (is.na(ex)) "" else argv[ex + 1L]
	if (identical(mode, "summary")) summarize_gate(out_dir) else run_gate(out_dir, mode, per = gi("--per", 3L), max_old_elapsed = gi("--max-old-elapsed", 60), exclude_dir = ex)
}
