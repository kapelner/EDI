#!/usr/bin/env Rscript
# v1.1.0-TODO-299, Phase 0 of R/package_metadata/new_feature_plans/v1_1_0/unified_procedure_api.md:
# compare results of the new verbs (compute_estimate / compute_se / compute_pval / compute_ci)
# against the golden snapshot of the old per-procedure methods
# (unified_api_golden.rds, written by capture_unified_api_golden.R).
#
# Usage from a later phase (in an R session that has EDI loaded):
#   source("R/package_tests/unified_api_golden/compare_to_unified_api_golden.R")
#   golden = load_unified_api_golden()
#   cmp = compare_to_unified_api_golden(function(case, inf) {
#     # `case` is the golden case (class, response_type, design_kind, method, args, setters,
#     # seed); `inf` is a fresh inference object on the same fixture design with the case's
#     # seed set, built by build_golden_case_object(). Return the new verb's numeric result
#     # (or let it throw; the error is recorded).
#     translate_old_call_to_verb(case, inf)
#   }, golden, case_filter = function(case) case$family == "compute_wald_confidence_interval")
#   print_golden_comparison(cmp)
#
# Self-check (replays the OLD methods through this comparator; should be all pass):
#   Rscript compare_to_unified_api_golden.R selfcheck [--n 200]
#
# ---- Tolerances: the owner's numerical-equivalence rule D2 (2026-10-15) -----------------------
# D2 (canonical text: new_feature_plans/cross_platform_reproducibility.md, "Release-to-release
# equivalence") is tiered, not bit-for-bit:
#   * integers / discrete outcomes (status ok vs error, condition class, number of values, which
#     values are NA, integer-valued outputs) must match EXACTLY;
#   * closed-form floats: |new - old| <= 1e-10 * max(1, |old|)                   -> tol_closed
#   * iterative-solver floats: within 10x the class's documented solver tolerance. Classes
#     document tolerances between ~1e-8 and ~1e-6 (optim / IRLS / Newton reltol), so 10x the
#     loosest is 1e-5; we use 1e-6 * max(1, |old|) as the default ceiling and REPORT
#     every value that needed more than tol_closed (verdict "pass_solver_tol") so a reviewer can
#     check it against that class's own tolerance.                              -> tol_solver
#   * Monte Carlo outputs (bootstrap, randomization, subsampling, parametric bootstrap,
#     Bartlett-approx (B draws) and the approximate_*_distribution draws) with the SAME seed and
#     the same B / r: the draws are identical, so values must agree to tol_solver; a p-value may
#     additionally move only through near-tied replicates, i.e. by a multiple of 1/(B+1)
#     (or 1/(r+1)), at most tol_mc_ties such steps (verdict "pass_mc_tie"). A CI bound from a
#     Monte Carlo procedure may move to an adjacent order statistic for the same reason; that is
#     not auto-passed (verdict "fail") because it is visible and should be looked at.
#   * The D2 cross-platform tolerance (REPRO_FLOAT_TOL = 1e-8) is NOT used here: this
#     comparison is same-machine, release-to-release.
#   * Cases flagged nondeterministic = TRUE in the snapshot (a fresh-process rerun of the old
#     method differed) are skipped by default (verdict "skip_nondeterministic"); pass
#     include_nondeterministic = TRUE to compare them with tol_solver instead.
#   * Cases whose old status was "unsupported" (the registry said the class lacks the
#     capability, so the method was not called) are not compared (verdict "skip_unsupported");
#     if the new verb returns a value there it is reported as "new_supports".
#   * Old error -> new must also error ("pass_both_error"); same condition class is not required
#     because the new verbs raise registry-built classed conditions (plan §4c); the old and new
#     classes are both reported. Old "timeout" / "timeout_hard" cases are skipped.

`%||%` = function(x, y) if (is.null(x)) y else x

UNIFIED_API_GOLDEN_DIR = "/home/kapelner/workspace/EDI/R/package_tests/unified_api_golden"

golden_tolerances = function(tol_closed = 1e-10, tol_solver = 1e-6, tol_mc_ties = 2L) {
	list(tol_closed = tol_closed, tol_solver = tol_solver, tol_mc_ties = tol_mc_ties)
}

# Families whose outputs are Monte Carlo (depend on B / r draws).
GOLDEN_MC_METHOD_RX = paste0(
	"bootstrap|rand|subsampling|param_bootstrap|lik_ratio_bartlett_approx|",
	"lik_ratio_bartlett_(two_sided_pval|confidence_interval)$|^approximate_")

load_unified_api_golden = function(dir = UNIFIED_API_GOLDEN_DIR) {
	readRDS(file.path(dir, "unified_api_golden.rds"))
}

# Fresh inference object for a golden case, exactly as the capture built it: same fixture design,
# same setters, seed set (global RNG and the object's own) immediately before returning. Needs the
# capture script's helpers (sourced on demand).
build_golden_case_object = function(case, apply_setters = TRUE) {
	if (!exists("golden_new_inference", mode = "function")) {
		sys.source(file.path(UNIFIED_API_GOLDEN_DIR, "capture_unified_api_golden.R"), envir = globalenv())
	}
	des = golden_get_design(case$response_type, case$design_kind)
	if (!identical(golden_design_signature(des), case$design_signature)) {
		stop("fixture design changed since the snapshot: ", case$response_type, "/", case$design_kind)
	}
	try(des$.__enclos_env__$private$permutations_cache <- list(), silent = TRUE)
	inf = golden_new_inference(case$class, des)
	if (apply_setters) golden_apply_setters(inf, case$setters)
	set.seed(case$seed); inf$set_seed(case$seed)
	inf
}

# Compare one new outcome with one golden result. `new` is list(status, value, cond_class).
golden_compare_one = function(case, old, new, nondet, tol, include_nondeterministic = FALSE) {
	v = function(verdict, detail = "", max_abs = NA_real_, max_rel = NA_real_) {
		list(verdict = verdict, detail = detail, max_abs_diff = max_abs, max_rel_diff = max_rel)
	}
	if (is.null(old)) return(v("skip_not_captured"))
	if (old$status == "unsupported") {
		return(if (identical(new$status, "ok") && length(new$value)) v("new_supports") else v("skip_unsupported"))
	}
	if (old$status %in% c("timeout", "timeout_hard")) return(v("skip_timeout"))
	if (old$status == "skipped_budget") return(v("skip_budget"))
	if (isTRUE(nondet) && !include_nondeterministic) return(v("skip_nondeterministic"))
	if (old$status == "error") {
		if (new$status == "error") {
			return(v("pass_both_error", sprintf("old=%s new=%s", old$cond_class, new$cond_class %||% "")))
		}
		return(v("fail", sprintf("old errored (%s: %s); new returned a value", old$cond_class, substr(old$cond_msg %||% "", 1, 120))))
	}
	if (new$status != "ok") {
		return(v("fail", sprintf("old ok; new %s (%s: %s)", new$status, new$cond_class %||% "", substr(new$cond_msg %||% "", 1, 160))))
	}
	a = as.numeric(old$value); b = as.numeric(new$value)
	if (length(a) != length(b)) return(v("fail", sprintf("length old=%d new=%d", length(a), length(b))))
	if (!identical(is.na(a), is.na(b))) return(v("fail", "NA pattern differs"))
	if (!identical(is.infinite(a) & !is.na(a), is.infinite(b) & !is.na(b)) ||
		any(a[is.infinite(a)] != b[is.infinite(b)])) return(v("fail", "Inf pattern differs"))
	ok = is.finite(a)
	if (!any(ok)) return(v("pass_exact"))
	d = abs(a[ok] - b[ok]); scale = pmax(1, abs(a[ok]))
	rel = max(d / scale)
	if (all(d == 0)) return(v("pass_exact", max_abs = 0, max_rel = 0))
	# integer-valued old output (counts, sizes, flags) must be exact
	if (all(a[ok] == round(a[ok])) && all(abs(a[ok]) < 2^31) && !grepl("pval|confidence|estimate|std_error|distribution", case$method)) {
		return(v("fail", "integer-valued output differs", max(d), rel))
	}
	if (rel <= tol$tol_closed) return(v("pass_closed_tol", max_abs = max(d), max_rel = rel))
	if (rel <= tol$tol_solver) return(v("pass_solver_tol", max_abs = max(d), max_rel = rel))
	is_mc = grepl(GOLDEN_MC_METHOD_RX, case$method)
	if (is_mc && grepl("pval", case$method) && length(a) == 1L) {
		draws = case$args$B %||% case$args$r %||% NA_real_
		if (is.finite(draws)) {
			step = 1 / (draws + 1)
			k = d / step
			if (abs(k - round(k)) < 1e-6 && round(k) <= tol$tol_mc_ties) {
				return(v("pass_mc_tie", sprintf("p moved by %d/(%d+1)", round(k), draws), max(d), rel))
			}
		}
	}
	v("fail", if (is_mc) "Monte Carlo value differs beyond tie rule" else "float differs beyond tol_solver", max(d), rel)
}

# Evaluate `fn(case, inf)` with errors captured, returning list(status, value, cond_class, cond_msg).
golden_eval_new = function(fn, case) {
	tryCatch({
		inf = build_golden_case_object(case, apply_setters = FALSE)
		val = suppressWarnings(suppressMessages(fn(case, inf)))
		# same flattening as the capture (numeric / logical leaves only, in order)
		list(status = "ok", value = golden_flatten_value(val)$value)
	}, error = function(e) list(status = "error", cond_class = paste(class(e), collapse = ","), cond_msg = conditionMessage(e)))
}

#' Run `new_result_fn` over golden cases and compare under D2. `new_result_fn(case, inf)` gets the
#' golden case and a fresh object WITHOUT the old setters applied (the new API has none; read
#' case$setters to build the verb's arguments). Returns a data.frame, one row per compared case.
compare_to_unified_api_golden = function(new_result_fn, golden = load_unified_api_golden(),
                                         case_filter = NULL, tol = golden_tolerances(),
                                         include_nondeterministic = FALSE, verbose = TRUE) {
	ids = golden$index$case_id
	if (is.function(case_filter)) ids = ids[vapply(ids, function(id) isTRUE(case_filter(golden$cases[[id]])), logical(1))]
	nondet = setNames(golden$index$nondeterministic, golden$index$case_id)
	rows = vector("list", length(ids))
	for (i in seq_along(ids)) {
		id = ids[i]; case = golden$cases[[id]]; old = golden$results[[id]]
		new = if (!is.null(old) && old$status %in% c("unsupported", "timeout", "timeout_hard", "skipped_budget")) list(status = "not_run") else golden_eval_new(new_result_fn, case)
		cmp = golden_compare_one(case, old, new, nondet[[id]], tol, include_nondeterministic)
		rows[[i]] = data.frame(case_id = id, class = case$class, response_type = case$response_type,
			method = case$method, args = golden_args_str_cmp(case$args), setters = golden_args_str_cmp(case$setters),
			old_status = old$status %||% NA_character_, new_status = new$status,
			verdict = cmp$verdict, detail = cmp$detail, max_abs_diff = cmp$max_abs_diff, max_rel_diff = cmp$max_rel_diff,
			stringsAsFactors = FALSE)
		if (verbose && i %% 200 == 0) cat(sprintf("[compare] %d / %d\n", i, length(ids)))
	}
	out = do.call(rbind, rows)
	attr(out, "tolerances") = tol
	out
}

golden_args_str_cmp = function(args) {
	if (!length(args)) return("")
	paste(vapply(names(args), function(nm) paste0(nm, "=", paste(deparse(args[[nm]]), collapse = "")), character(1)), collapse = ", ")
}

print_golden_comparison = function(cmp, max_rows = 50) {
	cat("Verdicts:\n"); print(table(cmp$verdict))
	bad = cmp[cmp$verdict == "fail", , drop = FALSE]
	if (nrow(bad)) {
		cat(sprintf("\n%d mismatches (first %d):\n", nrow(bad), min(max_rows, nrow(bad))))
		print(utils::head(bad[, c("class", "response_type", "method", "args", "setters", "detail", "max_rel_diff")], max_rows), row.names = FALSE)
	}
	solver = cmp[cmp$verdict == "pass_solver_tol", , drop = FALSE]
	if (nrow(solver)) cat(sprintf("\n%d values passed only at tol_solver (check against each class's solver tolerance).\n", nrow(solver)))
	invisible(bad)
}

# Self-check: replay the OLD method for a sample of cases and compare with the snapshot.
golden_selfcheck = function(n = 200L, dir = UNIFIED_API_GOLDEN_DIR) {
	golden = load_unified_api_golden(dir)
	sys.source(file.path(dir, "capture_unified_api_golden.R"), envir = globalenv())
	golden_cap_threads()
	ok_ids = golden$index$case_id[golden$index$status %in% c("ok", "error")]
	set.seed(7L); pick = sample(ok_ids, min(n, length(ok_ids)))
	old_method = function(case, inf) {
		golden_apply_setters(inf, case$setters)
		set.seed(case$seed); inf$set_seed(case$seed)
		do.call(inf[[case$method]], case$args)
	}
	cmp = compare_to_unified_api_golden(old_method, golden, case_filter = function(cs) cs$case_id %in% pick)
	print_golden_comparison(cmp)
	invisible(cmp)
}

if (!interactive() && identical(sys.nframe(), 0L)) {
	argv = commandArgs(trailingOnly = TRUE)
	if (length(argv) && argv[1] == "selfcheck") {
		suppressPackageStartupMessages(pkgload::load_all("/home/kapelner/workspace/EDI/R/EDI", compile = FALSE, quiet = TRUE, export_all = FALSE))
		i = match("--n", argv)
		golden_selfcheck(if (is.na(i)) 200L else as.integer(argv[i + 1L]))
	}
}
