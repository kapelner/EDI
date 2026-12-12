# Procedure labels of the comprehensive harness and its reports (v1.1.0-TODO-299, unified_procedure_api.md
# Phase 3, plan TODO-9).
#
# Every row the comprehensive tests write is keyed by a procedure label (`function_run`). Up to 1.0.x the
# label was the name of the old public method (`compute_rand_two_sided_pval`, `..._bca` for a typed call);
# since the unified verbs it is `<verb>[:<family>[:<arg>=<value>,...]]` plus the harness's qualifiers
# `(delta=0.5)` / `(custom)`, e.g. `compute_pval:randomization(delta=0.5)`,
# `compute_ci:bootstrap:weights=bayesian,type=bca`, `compute_estimate:estimate_type=jackknife_bc`.
# The old -> new table is R/package_tests/unified_api_csv_value_rename_map.csv (one row per old method
# label; `typed` rows also take an old `_<type>` suffix, which becomes `type=<type>`).
# apply_unified_api_csv_renames.R uses the same table to rename stored CSVs in place, so old result rows
# and new ones share keys.

`%||%` = function(x, y) if (is.null(x)) y else x

.comprehensive_procedure_labels_dir = local({
	d = tryCatch(dirname(normalizePath(sys.frame(1)$ofile, mustWork = TRUE)), error = function(e) NULL)
	if (is.null(d)) {
		top = tryCatch(suppressWarnings(system2("git", c("rev-parse", "--show-toplevel"), stdout = TRUE, stderr = FALSE)), error = function(e) character())
		if (length(top)) d = file.path(top[1L], "R", "package_tests")
	}
	d
})

#' The label rename table (data frame: kind, old, new, typed, notes).
comprehensive_label_map = local({
	cache = NULL
	function(file = NULL) {
		if (is.null(file) && !is.null(cache)) return(cache)
		path = file %||% file.path(.comprehensive_procedure_labels_dir %||% ".", "unified_api_csv_value_rename_map.csv")
		m = utils::read.csv(path, stringsAsFactors = FALSE, na.strings = character(), colClasses = "character")
		m$typed = toupper(m$typed) == "TRUE"
		if (is.null(file)) cache <<- m
		m
	}
})

.comprehensive_relabel_one = function(s, labels, typed, types) {
	if (is.na(s) || !nzchar(s)) return(s)
	if (grepl("||", s, fixed = TRUE)) {
		parts = strsplit(s, "||", fixed = TRUE)[[1L]]
		return(paste(vapply(parts, .comprehensive_relabel_one, character(1L), labels = labels, typed = typed, types = types,
			USE.NAMES = FALSE), collapse = "||"))
	}
	qual = regmatches(s, regexpr("(\\([^()]*\\))+$", s))
	qual = if (length(qual)) qual else ""
	base = substr(s, 1L, nchar(s) - nchar(qual))
	hit = labels[[base]]
	if (!is.null(hit)) return(paste0(hit, qual))
	for (old in names(typed)) {
		pre = paste0(old, "_")
		if (startsWith(base, pre)) {
			t = substring(base, nchar(pre) + 1L)
			if (t %in% types) {
				new = typed[[old]]
				sep = if (grepl("=", new, fixed = TRUE)) ",type=" else ":type="
				return(paste0(new, sep, t, qual))
			}
		}
	}
	s
}

#' Map old procedure labels (or `||`-joined keys containing them) to the new labels. Vectorised;
#' strings that are not old labels come back unchanged, so applying it twice is harmless.
comprehensive_relabel = function(x, map = comprehensive_label_map()) {
	if (!length(x)) return(x)
	lab = map[map$kind == "label", , drop = FALSE]
	labels = as.list(stats::setNames(lab$new, lab$old))
	typed = lab[lab$typed, , drop = FALSE]
	typed = typed[order(-nchar(typed$old)), , drop = FALSE]
	typed = as.list(stats::setNames(typed$new, typed$old))
	types = map$old[map$kind == "type_suffix"]
	out = vapply(as.character(x), .comprehensive_relabel_one, character(1L), labels = labels, typed = typed, types = types,
		USE.NAMES = FALSE)
	out[is.na(x)] = NA_character_
	out
}

#' Rename old labels wherever they occur inside free text (regular expressions, `id` keys, case ids).
comprehensive_relabel_text = function(x, map = comprehensive_label_map()) {
	if (!length(x)) return(x)
	types = map$old[map$kind == "type_suffix"]
	hyph = types[grepl("-", types, fixed = TRUE)]
	hyph = hyph[order(-nchar(hyph))]
	pat = paste0("(compute|approximate)_[A-Za-z_]+(", paste0("_", gsub("-", "\\-", hyph, fixed = TRUE), collapse = "|"), ")?")
	vapply(as.character(x), function(s) {
		if (is.na(s) || !grepl("(compute|approximate)_", s)) return(s)
		m = gregexpr(pat, s, perl = TRUE)
		tok = regmatches(s, m)[[1L]]
		if (!length(tok)) return(s)
		regmatches(s, m) = list(comprehensive_relabel(tok, map))
		s
	}, character(1L), USE.NAMES = FALSE)
}

#' The verb of a label: "compute_estimate", "compute_se", "compute_pval", "compute_ci" or "resampled_draws".
comprehensive_label_verb = function(x) sub("[:(].*$", "", as.character(x))
comprehensive_label_is_pval = function(x) comprehensive_label_verb(x) == "compute_pval"
comprehensive_label_is_ci = function(x) comprehensive_label_verb(x) == "compute_ci"
comprehensive_label_is_estimate = function(x) comprehensive_label_verb(x) == "compute_estimate"

#' EDI_COMPREHENSIVE_SLOW_PATHS (a package constant) with any old labels in its `exact_operations` keys
#' renamed, so the rules match the new labels whether or not the package copy has been renamed yet.
comprehensive_slow_paths_relabeled = function(rules = get("EDI_COMPREHENSIVE_SLOW_PATHS", envir = asNamespace("EDI"))) {
	if (length(rules$exact_operations)) rules$exact_operations = comprehensive_relabel(rules$exact_operations)
	rules
}

#' The comprehensive label of a run_all_inference() sentinel entry (EDI_INFERENCE_SUITE_*_METHOD_PRIORITY):
#' its `harness_operation` (1.0.x `method`) key, renamed.
comprehensive_sentinel_label = function(entry) comprehensive_relabel(entry$harness_operation %||% entry$method %||% NA_character_)
