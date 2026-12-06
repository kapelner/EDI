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

MIGRATION_MAP = utils::read.csv("/home/kapelner/workspace/EDI/R/EDI/inst/extdata/unified_api_migration_map.csv",
	stringsAsFactors = FALSE, na.strings = character())
MC_FAMILIES = c("bootstrap", "param_bootstrap", "subsampling", "randomization", "rand_bootstrap", "asymp")

parse_arg_map = function(s) {
	if (!nzchar(s)) return(list())
	parts = strsplit(strsplit(s, ";", fixed = TRUE)[[1]], "=", fixed = TRUE)
	stats::setNames(lapply(parts, `[`, 2L), vapply(parts, `[`, character(1), 1L))
}

# Phase 2: a target may carry a value map in brackets, `where:what[old->new|old->new]`. `new` is a literal
# value, or `spec:<arg>` to route that value to another spec argument (e.g. the KK CLMM classes'
# `type = "score"` -> edi_randomization(statistic = "score")). Returns the bare target and the map.
split_value_map = function(target) {
	m = regmatches(target, regexec("^([^\\[]*)\\[(.*)\\]$", target))[[1]]
	if (!length(m)) return(list(target = target, map = NULL))
	pairs = strsplit(strsplit(m[3L], "|", fixed = TRUE)[[1]], "->", fixed = TRUE)
	list(target = m[2L], map = stats::setNames(vapply(pairs, `[`, character(1), 2L), vapply(pairs, `[`, character(1), 1L)))
}

#' Translate one golden case into the verb call the migration map names, and run it.
translate_golden_case = function(case, inf) {
	row = MIGRATION_MAP[MIGRATION_MAP$old_method == case$method & MIGRATION_MAP$kind == "method", , drop = FALSE]
	if (nrow(row) != 1L) stop("no migration-map row for ", case$method)
	am = parse_arg_map(row$arg_map)
	spec_args = if (nzchar(row$spec_fixed)) eval(parse(text = paste0("list(", row$spec_fixed, ")"))) else list()
	verb_args = list(); ctrl_args = list(); passthrough = list(); ctrl_numerics = list()
	for (nm in names(case$args)) {
		vm = split_value_map(am[[nm]] %||% "unmapped")
		target = vm$target
		val = case$args[[nm]]
		where = sub(":.*$", "", target); what = sub("^[^:]*:", "", target)
		if (!is.null(vm$map) && is.character(val) && length(val) == 1L && val %in% names(vm$map)) {
			new_val = vm$map[[val]]
			if (startsWith(new_val, "spec:")) what = sub("^spec:", "", new_val) else val = new_val
		}
		if (where == "spec") {
			if (is.null(val)) next
			if (what == "resample" && is.null(val)) next
			if (what == "type" && identical(row$family, "randomization") && is.null(val)) next
			spec_args[[what]] = val
		} else if (where == "spec_se") {
			spec_args$se = do.call(edi_jackknife, stats::setNames(list(val), what))
		} else if (where == "verb") {
			verb_args[[what]] = val
		} else if (where == "control" && startsWith(what, "numerics$")) {
			ctrl_numerics[[sub("^numerics\\$", "", what)]] = val
		} else if (where == "control") {
			ctrl_args[[what]] = val
		} else if (where == "passthrough") {
			passthrough[[nm]] = val
		} else if (where %in% c("drop", "dropped")) {
			next
		} else {
			stop("argument `", nm, "` of ", case$method, " has no target in the migration map (", target, ")")
		}
	}
	setters = case$setters
	if (!is.null(setters$estimate_type)) verb_args$estimate_type = setters$estimate_type
	if (!is.null(setters$estimand)) verb_args$estimand = setters$estimand
	family = row$family
	if (identical(family, "asymp_switch")) {
		tt = setters$testing_type %||% "wald"
		sup = edi_unified_class_support(inf)
		if (identical(tt, "wald")) {
			family = if (isTRUE(sup$asymp_native)) "asymp" else "wald"
			if (identical(family, "asymp")) spec_args$test = "native"
		} else {
			family = "asymp"; spec_args$test = tt
		}
	}
	if (!is.null(setters$information_preference) && family %in% c("wald", "asymp")) {
		spec_args$information = if (identical(setters$information_preference, "auto")) "adaptive" else setters$information_preference
	}
	if (family %in% MC_FAMILIES) spec_args$seed = case$seed
	if (length(ctrl_numerics)) ctrl_args$numerics = do.call(edi_numerics, ctrl_numerics)
	ctrl = do.call(edi_control, ctrl_args)
	# DECISION-v1.1.0-TODO-299l: on a class whose old delta was on a ratio scale (no-effect value 1), the
	# verb's delta is the shift from no effect: old delta = 1 -> 0; any other old value is refused.
	# Only for old methods whose delta defaulted to NULL (resolved by default_null_value()).
	if (!is.null(verb_args$delta)) {
		sup = edi_unified_class_support(inf)
		d = sup$method_defaults[[case$method]]
		if ("delta" %in% names(d) && is.null(d[["delta"]])) {
			verb_args$delta = verb_args$delta - (sup$no_effect_by_estimand[[verb_args$estimand %||% "conditional"]] %||% 0)
		}
	}
	spec = if (!nzchar(family)) NULL else do.call(get(EDI_UNIFIED_FAMILY_SCHEMA[[family]]$constructor), spec_args)
	res = switch(row$verb,
		estimate = {
			if (identical(case$method, "compute_estimate")) {
				do.call(inf$compute_estimate, c(list(estimate_type = verb_args$estimate_type %||% "auto",
					estimand = verb_args$estimand %||% "auto"), list(control = ctrl)))
			} else {
				et = if (identical(family, "param_bootstrap")) "param_bootstrap" else "jackknife_bc"
				inf$compute_estimate(estimate_type = et, estimand = verb_args$estimand %||% "auto", procedure = spec, control = ctrl)
			}
		},
		se = inf$compute_se(procedure = spec, estimate_type = verb_args$estimate_type %||% "auto", estimand = verb_args$estimand %||% "auto", control = ctrl),
		pval = do.call(inf$compute_pval, c(verb_args, list(procedure = spec, control = ctrl))),
		ci = do.call(inf$compute_ci, c(verb_args, list(procedure = spec, control = ctrl))),
		sensitivity = do.call(inf$get_subsampling_sensitivity, c(list(procedure = spec, control = ctrl), passthrough)),
		stop("unknown verb ", row$verb))
	switch(row$result, draws = resampled_draws(res), bias = estimated_bias(res), res)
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
