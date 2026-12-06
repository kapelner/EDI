# v1.1.0-TODO-299 (unified_procedure_api.md §14, Phase 3): rewrite calls of the 1.0.x public procedure methods,
# setters and getters in R test files to the unified verbs, driven by the migration map
# (R/EDI/inst/extdata/unified_api_migration_map.csv). Parse based (utils::getParseData()), so multi-line
# calls, nested calls and pipes are found reliably; nothing is matched by regular expressions on code.
#
# What it does, per file:
#   * `obj$<old method>(...)` -> `obj$compute_<verb>(<verb args>, procedure = edi_<family>(<spec args>),
#     control = edi_control(...))` from the map row's `replacement` template and `arg_map`
#     (`old=verb:new`, `old=spec:new`, `old=spec_se:new`, `old=control:new`, `old=control:numerics$new`,
#     `old=drop|dropped`, `old=passthrough`, value maps `where:what[old->new|...]`). Positional arguments are
#     named from the old method's formals (old_method_formals.csv).
#   * Setters (`set_testing_type`, `set_information_preference`, `set_likelihood_test_variance`,
#     `set_estimand`, `set_estimate_type`) are followed through the code in source order (blocks, loops,
#     branches, test_that() scopes, helper functions); their value becomes a per-call argument of every later
#     verb call on the same object (spec `test` / `information` / `variance`, verb `estimand` /
#     `estimate_type`, including bare `compute_estimate()`), and the setter statement is deleted when every
#     later use of the object was threaded. Otherwise the setter stays and a residue entry says why.
#   * `get_supported_*` getters become the class registry lookup the map names.
#   * A rewritten call whose value reaches an equality check (expect_equal / identical / all.equal / ..., directly
#     or through a variable) is wrapped in `edi_result_strip()` so it compares as the plain number it was:
#     the verbs return an `edi_result` (a classed numeric with attributes, DECISION-v1.1.0-TODO-299h).
#   * Anything that cannot be done mechanically is left as it is and reported as residue.
#
# Entry points: uar_rewrite_text(text, ...) and uar_rewrite_file(path, apply = FALSE, ...); both return a list
# with the new text and a data.frame of events (rewrite / setter_removed / setter_kept / residue / strip).

`%||%` = function(a, b) if (is.null(a)) b else a

# ---- map, facts -----------------------------------------------------------------------------------------

uar_split_top = function(x, sep = ";") {
	chars = strsplit(x, "", fixed = TRUE)[[1L]]
	out = character(); cur = character(); depth = 0L
	for (ch in chars) {
		if (ch %in% c("[", "(")) depth = depth + 1L
		if (ch %in% c("]", ")")) depth = depth - 1L
		if (ch == sep && depth == 0L) { out = c(out, paste(cur, collapse = "")); cur = character() } else cur = c(cur, ch)
	}
	c(out, paste(cur, collapse = ""))
}

#' One arg_map entry `old=target` -> list(old, where, what, values, extra).
uar_parse_arg_entry = function(e) {
	e = trimws(e)
	k = regexpr("=", e, fixed = TRUE)
	old = substr(e, 1L, k - 1L); tgt = substr(e, k + 1L, nchar(e))
	vals = NULL
	if (grepl("\\[", tgt)) {
		inside = sub("^[^[]*\\[(.*)\\].*$", "\\1", tgt)
		tgt = sub("\\[.*$", "", tgt)
		pairs = strsplit(inside, "|", fixed = TRUE)[[1L]]
		vals = stats::setNames(sub("^.*->", "", pairs), sub("->.*$", "", pairs))
	}
	extra = NULL
	if (grepl(" \\(", tgt)) { extra = sub("^[^(]*\\((.*)\\)$", "\\1", tgt); tgt = trimws(sub(" \\(.*$", "", tgt)) }
	where = if (grepl(":", tgt, fixed = TRUE)) sub(":.*$", "", tgt) else tgt
	what = if (grepl(":", tgt, fixed = TRUE)) sub("^[^:]*:", "", tgt) else NA_character_
	list(old = old, where = where, what = what, values = vals, extra = extra)
}

uar_load_map = function(map_path = NULL) {
	map_path = map_path %||% file.path("EDI", "inst", "extdata", "unified_api_migration_map.csv")
	m = utils::read.csv(map_path, stringsAsFactors = FALSE, na.strings = character())
	rules = list()
	for (i in seq_len(nrow(m))) {
		r = as.list(m[i, ])
		r$args = list()
		if (nzchar(r$arg_map)) for (e in uar_split_top(r$arg_map)) {
			a = uar_parse_arg_entry(e)
			r$args[[a$old]] = a
		}
		r$class_name = if (grepl(" \\(", r$old_method)) sub("^.*\\((.*)\\)$", "\\1", r$old_method) else NA_character_
		r$name = sub(" .*$", "", r$old_method)
		key = if (is.na(r$class_name)) r$name else paste0(r$name, "@", r$class_name)
		rules[[key]] = r
	}
	rules
}

uar_load_facts = function(dir = NULL) {
	dir = dir %||% file.path("package_tests", "unified_api_migration")
	f = utils::read.csv(file.path(dir, "old_method_formals.csv"), stringsAsFactors = FALSE)
	cf = utils::read.csv(file.path(dir, "rewriter_class_facts.csv"), stringsAsFactors = FALSE)
	list(formals = stats::setNames(strsplit(ifelse(is.na(f$formals), "", f$formals), ",", fixed = TRUE), f$method),
		native_classes = cf$class[cf$asymp_native], registry_classes = cf$class)
}

UAR_SETTER_KIND = c(set_testing_type = "testing_type", set_information_preference = "information",
	set_likelihood_test_variance = "variance", set_estimand = "estimand", set_estimate_type = "estimate_type")
UAR_GETTER_KIND = c(get_testing_type = "testing_type", get_information_preference = "information",
	get_estimand = "estimand", get_estimate_type = "estimate_type", get_supported_testing_types = "estimand",
	get_supported_information_preferences = "estimand")
UAR_REGISTRY_GETTER_FIELD = c(get_supported_testing_types = "testing_types",
	get_supported_information_preferences = NA_character_,
	get_supported_bootstrap_ci_types = "bootstrap_ci_types", get_supported_bootstrap_pval_types = "bootstrap_pval_types",
	get_supported_bayesian_bootstrap_ci_types = "bayesian_bootstrap_ci_types",
	get_supported_bayesian_bootstrap_pval_types = "bayesian_bootstrap_pval_types",
	get_supported_rand_bootstrap_ci_types = "rand_ci_types", get_supported_rand_bootstrap_pval_types = "rand_pval_types")
# Methods on an object that never read the testing type / information / likelihood-variance switches.
UAR_TESTING_SENSITIVE_RE = "asymp|testing_type|information|likelihood|summary|^print$|duplicate|clone|^\\.__enclos_env__$|lik_ratio|score|gradient|wald"
# Methods on an object that do not read the estimand / estimate type.
UAR_ESTIMATE_INSENSITIVE = c("set_seed", "get_seed", "set_num_cores", "get_num_cores", "set_verbose", "get_design",
	"get_response_type", "is_nonestimable", "set_testing_type", "set_information_preference",
	"set_likelihood_test_variance", "get_supported_testing_types")

# Functions whose result does not depend on the attributes of an argument (so a verb result may flow in).
UAR_SAFE_FUNS = c("as.numeric", "as.double", "as.vector", "is.na", "is.finite", "is.infinite", "is.nan", "is.numeric",
	"is.double", "length", "expect_length", "expect_true", "expect_false", "expect_lt", "expect_gt", "expect_lte",
	"expect_gte", "expect_type", "expect_error", "expect_named",
	"sum", "mean", "max", "min", "abs", "round", "signif", "diff", "sign", "any", "all", "sqrt", "exp", "log", "range",
	"print", "cat", "sprintf", "paste", "paste0", "stopifnot", "names", "typeof", "is.null", "isTRUE", "isFALSE",
	"expect_null", "expect_vector", "nchar", "which", "ifelse", "pmin", "pmax", "median", "var", "sd", "quantile",
	"vapply", "sapply", "unlist", "as.integer", "floor", "ceiling", "log10", "log2", "plogis", "qlogis", "rev", "sort",
	"anyNA", "seq_along", "expect_number", "expect_numeric", "test_number", "check_number", "assert_number",
	"expect_match", "message", "warning", "stop", "skip_if", "skip_if_not", "trimws", "toString", "head", "tail",
	"cumsum", "prod", "exp", "tanh", "atanh", "qnorm", "pnorm", "is.list", "is.character", "%in%", "setdiff",
	"intersect", "union", "unique", "duplicated", "table", "tabulate", "mapply", "Map", "Reduce", "lapply")
# Functions through which the value flows unchanged (attributes kept): look at their own context.
UAR_PASS_FUNS = c("(", "expect_no_warning", "expect_silent", "expect_warning", "expect_message", "expect_no_message",
	"expect_no_error", "expect_condition", "expect_no_condition", "suppressWarnings", "suppressMessages", "invisible", "unname", "tryCatch", "withCallingHandlers",
	"try", "c", "list", "setNames", "stats::setNames", "structure", "local", "identity", "force", "withr::with_seed",
	"with_seed", "rbind", "cbind", "data.frame", "evaluate_promise", "capture_warnings", "quietly", "rlang::with_options",
	"withr::with_options", "with_options", "return", "do.call", "rev", "t")
# Equality checks: attributes take part, so the verb result must be stripped.
UAR_EQ_FUNS = c("expect_equal", "expect_identical", "expect_equivalent", "all.equal", "identical", "expect_setequal",
	"expect_mapequal", "expect_snapshot_value", "expect_known_value", "expect_reference", "class", "inherits", "attributes",
	"attr", "str", "oldClass", "dput", "deparse", "format", "expect_s3_class", "expect_s4_class", "is.object",
	"saveRDS", "expect_snapshot", "expect_output", "capture.output", "waldo::compare", "compare", "expect_no_match",
	"mode", "storage.mode", "matrix", "array", "as.data.frame", "write.csv", "utils::write.csv", "expect_equal_to_reference")

# ---- parsing ----------------------------------------------------------------------------------------------

uar_col_index = function(line) {
	ch = strsplit(line, "", fixed = TRUE)[[1L]]
	cols = integer(length(ch)); col = 1L
	for (k in seq_along(ch)) {
		cols[k] = col
		col = if (ch[k] == "\t") ((col - 1L) %/% 8L + 1L) * 8L + 1L else col + 1L
	}
	cols
}

uar_parse = function(text) {
	exprs = parse(text = text, keep.source = TRUE, srcfile = srcfilecopy("<rewrite>", text))
	pd = utils::getParseData(exprs)
	lines = strsplit(text, "\n", fixed = TRUE)[[1L]]
	if (endsWith(text, "\n")) lines = c(lines, "")
	starts = cumsum(c(1L, nchar(lines, type = "chars") + 1L))[seq_along(lines)]
	cidx = lapply(lines, uar_col_index)
	to_off = function(l, c) {
		m = match(c, cidx[[l]])
		if (is.na(m)) m = max(1L, sum(cidx[[l]] <= c))
		starts[l] + m - 1L
	}
	pd$start = mapply(to_off, pd$line1, pd$col1)
	pd$end = mapply(to_off, pd$line2, pd$col2)
	pd = pd[order(pd$start, -pd$end, pd$id), ]
	rownames(pd) = as.character(pd$id)
	kids = split(pd$id, factor(pd$parent, levels = unique(c(0L, pd$id))))
	ids = as.character(pd$id)
	list(text = text, pd = pd, kids = kids, lines = lines, line_starts = starts,
		v_tok = stats::setNames(pd$token, ids), v_txt = stats::setNames(pd$text, ids),
		v_parent = stats::setNames(pd$parent, ids), v_start = stats::setNames(pd$start, ids),
		v_end = stats::setNames(pd$end, ids), v_line1 = stats::setNames(pd$line1, ids),
		v_line2 = stats::setNames(pd$line2, ids))
}

uar_node = function(P, id) { i = as.character(id); list(start = P$v_start[[i]], end = P$v_end[[i]], line1 = P$v_line1[[i]], line2 = P$v_line2[[i]]) }
uar_kids = function(P, id) { k = P$kids[[as.character(id)]]; if (is.null(k)) integer() else k }
uar_tok = function(P, id) unname(P$v_tok[as.character(id)])
uar_txt = function(P, id) unname(P$v_txt[as.character(id)])
uar_parent = function(P, id) unname(P$v_parent[[as.character(id)]])
uar_src = function(P, id) { i = as.character(id); substr(P$text, P$v_start[[i]], P$v_end[[i]]) }

#' The called function's name of a call node, or NA ("ns::f" kept whole).
uar_call_name = function(P, id) {
	k = uar_kids(P, id)
	if (length(k) < 2L || !identical(uar_tok(P, k[2L]), "'('")) return(NA_character_)
	fk = uar_kids(P, k[1L])
	toks = uar_tok(P, fk)
	if (length(fk) == 1L && toks == "SYMBOL_FUNCTION_CALL") return(uar_txt(P, fk))
	if (length(fk) == 3L && toks[2L] == "NS_GET" && toks[3L] == "SYMBOL_FUNCTION_CALL") return(paste0(uar_txt(P, fk[1L]), "::", uar_txt(P, fk[3L])))
	if (length(fk) == 3L && toks[2L] == "'$'" && toks[3L] == "SYMBOL_FUNCTION_CALL") return(paste0("$", uar_txt(P, fk[3L])))
	NA_character_
}

#' Arguments of a call node: list of list(name, id) (name "" when positional).
uar_call_args = function(P, id) {
	k = uar_kids(P, id)
	toks = uar_tok(P, k)
	open = which(toks == "'('")[1L]
	out = list(); name = ""
	if (is.na(open)) return(out)
	for (j in seq.int(open + 1L, length(k))) {
		t = toks[j]
		if (t %in% c("SYMBOL_SUB", "STR_CONST") && j < length(k) && toks[j + 1L] == "EQ_SUB") { name = gsub("^[\"'`]|[\"'`]$", "", uar_txt(P, k[j])); next }
		if (t == "EQ_SUB") next
		if (t %in% c("','", "')'")) {
			if (nzchar(name) && (j == 1L || toks[j - 1L] == "EQ_SUB")) out[[length(out) + 1L]] = list(name = name, id = NA_integer_)
			name = ""; next
		}
		out[[length(out) + 1L]] = list(name = name, id = k[j]); name = ""
	}
	out
}

uar_is_assign = function(P, id) {
	k = uar_kids(P, id)
	length(k) == 3L && uar_tok(P, k[2L]) %in% c("EQ_ASSIGN", "LEFT_ASSIGN")
}

#' The object part of `obj$meth(...)` (node id) and the method name, or NULL.
uar_dollar_call = function(P, id) {
	k = uar_kids(P, id)
	if (length(k) < 2L || !identical(uar_tok(P, k[2L]), "'('")) return(NULL)
	fk = uar_kids(P, k[1L])
	if (length(fk) != 3L || uar_tok(P, fk[2L]) != "'$'" || uar_tok(P, fk[3L]) != "SYMBOL_FUNCTION_CALL") return(NULL)
	list(obj = fk[1L], method = uar_txt(P, fk[3L]), fun = k[1L])
}

# ---- literals ---------------------------------------------------------------------------------------------

#' Value of a literal argument node (string, number, TRUE/FALSE/NULL), or a list(ok = FALSE).
uar_literal = function(P, id) {
	if (is.na(id)) return(list(ok = FALSE))
	k = uar_kids(P, id)
	if (length(k) == 1L && uar_tok(P, k) %in% c("STR_CONST", "NUM_CONST", "NULL_CONST")) {
		v = tryCatch(eval(parse(text = uar_txt(P, k))[[1L]], baseenv()), error = function(e) NULL)
		return(list(ok = TRUE, value = v, is_null = identical(uar_tok(P, k), "NULL_CONST")))
	}
	list(ok = FALSE)
}

uar_quote = function(v) if (is.character(v)) paste0("\"", v, "\"") else deparse(v)

# ---- edits ------------------------------------------------------------------------------------------------

uar_apply_edits = function(text, edits, from = 1L, to = nchar(text)) {
	# edits: data.frame(start, end, new) in file offsets; only those inside [from, to], outermost wins.
	seg = substr(text, from, to)
	if (!length(edits$start)) return(seg)
	e = edits[edits$start >= from & edits$end <= to, , drop = FALSE]
	if (!nrow(e)) return(seg)
	e = e[order(e$start, -e$end), , drop = FALSE]
	keep = logical(nrow(e)); last_end = -1L
	for (i in seq_len(nrow(e))) if (e$start[i] > last_end) { keep[i] = TRUE; last_end = e$end[i] }
	e = e[keep, , drop = FALSE]
	out = character(); pos = from
	for (i in seq_len(nrow(e))) {
		out = c(out, substr(text, pos, e$start[i] - 1L), e$new[i])
		pos = e$end[i] + 1L
	}
	paste(c(out, substr(text, pos, to)), collapse = "")
}

# ---- the rewriter -----------------------------------------------------------------------------------------

uar_new_ctx = function(text, rules, facts, file = "<text>") {
	P = uar_parse(text)
	env = new.env()
	env$P = P; env$rules = rules; env$facts = facts; env$file = file
	env$edits = data.frame(start = integer(), end = integer(), new = character(), stringsAsFactors = FALSE)
	env$events = list()
	env$calls = list()        # annotated old-method calls (id -> info)
	env$setters = list()      # setter events (id -> info)
	env$unsafe = list()       # setter ids that must stay, with reasons
	env$methods = unique(vapply(rules, function(r) r$name, ""))
	env$file_setter_kinds = character()
	env$fn_setter_kinds = character()
	env
}

uar_event = function(cx, id, type, method, detail, new = NA_character_) {
	n = uar_node(cx$P, id)
	cx$events[[length(cx$events) + 1L]] = data.frame(file = cx$file, line = n$line1, type = type, method = method,
		detail = detail, old = substr(gsub("\\s+", " ", uar_src(cx$P, id)), 1L, 160L), new = substr(gsub("\\s+", " ", new), 1L, 200L),
		stringsAsFactors = FALSE)
}

# ---- flow: setter state -----------------------------------------------------------------------------------

UAR_KINDS = c("testing_type", "information", "variance", "estimand", "estimate_type")

uar_default_entry = function(cx, kind, in_fn) {
	if (in_fn && kind %in% cx$file_setter_kinds) list(status = "unknown", setters = integer(), why = "object may carry a setter value from its caller")
	else list(status = "default", setters = integer())
}

uar_get = function(cx, st, obj, kind) {
	e = st$objs[[obj]][[kind]]
	if (is.null(e)) {
		if (!is.null(st$objs[[obj]]$.origin_unknown) && kind %in% cx$fn_setter_kinds) {
			return(list(status = "unknown", setters = integer(), why = "object comes from a helper that may set it"))
		}
		return(uar_default_entry(cx, kind, isTRUE(st$in_fn) && is.null(st$objs[[obj]])))
	}
	e
}

uar_merge = function(a, b, kinds_objs) {
	# entry-wise merge of two states (branches); differing entries become unknown.
	out = a
	objs = union(names(a$objs), names(b$objs))
	for (o in objs) {
		for (k in UAR_KINDS) {
			ea = a$objs[[o]][[k]]; eb = b$objs[[o]][[k]]
			if (identical(ea, eb)) next
			s = unique(c(ea$setters, eb$setters))
			if (is.null(out$objs[[o]])) out$objs[[o]] = list()
			out$objs[[o]][[k]] = list(status = "unknown", setters = s, why = "value differs between branches / loop iterations")
		}
		if (!identical(a$objs[[o]]$.class, b$objs[[o]]$.class)) out$objs[[o]]$.class = NULL
	}
	out
}

uar_mark_unsafe = function(cx, setter_ids, reason) {
	for (s in setter_ids) cx$unsafe[[as.character(s)]] = unique(c(cx$unsafe[[as.character(s)]], reason))
}

#' Record a use of object `obj` (any use other than a rewritten call) against the active setters.
uar_use = function(cx, st, obj, what, kinds) {
	for (k in kinds) {
		e = st$objs[[obj]][[k]]
		if (!is.null(e) && length(e$setters)) uar_mark_unsafe(cx, e$setters, paste0(what, " reads the ", k, " switch"))
	}
}

uar_assigned_symbols = function(P, id) {
	# symbols assigned anywhere inside node id (not inside nested functions)
	out = character()
	walk = function(n) {
		if (uar_tok(P, n) == "FUNCTION" || uar_tok(P, n) == "'\\\\'") return()
		k = uar_kids(P, n)
		if (length(k) && any(uar_tok(P, k) %in% c("FUNCTION", "'\\\\'"))) return()
		if (uar_is_assign(P, n)) {
			lhs = k[1L]
			lk = uar_kids(P, lhs)
			if (length(lk) == 1L && uar_tok(P, lk) == "SYMBOL") out <<- c(out, uar_txt(P, lk))
		}
		for (c in k) walk(c)
	}
	walk(id)
	unique(out)
}

uar_walk = function(cx, id, st) {
	P = cx$P
	tok = uar_tok(P, id)
	k = uar_kids(P, id)
	if (!length(k)) {
		if (tok == "SYMBOL") {
			nm = uar_txt(P, id)
			if (!is.null(st$objs[[nm]])) {
				# a bare use of a tracked object (passed to a function, aliased, ...)
				par = uar_parent(P, id); gp = uar_parent(P, par)
				is_lhs = uar_is_assign(P, gp) && uar_kids(P, gp)[1L] == par
				is_dollar_obj = length(uar_kids(P, gp)) == 3L && uar_tok(P, uar_kids(P, gp)[2L]) == "'$'" && uar_kids(P, gp)[1L] == par
				if (!is_lhs && !is_dollar_obj) uar_use(cx, st, nm, paste0("bare use of `", nm, "`"), UAR_KINDS)
			}
		}
		return(st)
	}
	toks = uar_tok(P, k)
	# field access obj$field (not a call): a use of the object
	if (length(k) == 3L && toks[2L] == "'$'" && toks[3L] == "SYMBOL") {
		obj = uar_src(P, k[1L])
		if (!is.null(st$objs[[obj]])) uar_use(cx, st, obj, paste0("`", obj, "$", uar_txt(P, k[3L]), "`"), UAR_KINDS)
		return(uar_walk(cx, k[1L], st))
	}
	# function definition: its own scope
	if (any(toks %in% c("FUNCTION", "'\\\\'"))) {
		body = k[length(k)]
		inner = list(objs = list(), in_fn = TRUE)
		uar_walk(cx, body, inner)
		return(st)
	}
	# block
	if (toks[1L] == "'{'") {
		for (c in k[-1L]) st = uar_walk(cx, c, st)
		return(st)
	}
	# for / while / repeat
	if (toks[1L] %in% c("FOR", "WHILE", "REPEAT")) {
		body = k[length(k)]
		if (toks[1L] == "FOR") {
			fc = uar_kids(P, k[2L]); st = uar_walk(cx, fc[4L], st)
		} else if (toks[1L] == "WHILE") st = uar_walk(cx, k[3L], st)
		first = uar_walk(cx, body, st)
		entry = uar_merge(st, first)
		out = uar_walk(cx, body, entry)
		return(uar_merge(st, out))
	}
	if (toks[1L] == "IF") {
		st = uar_walk(cx, k[3L], st)
		a = uar_walk(cx, k[5L], st)
		b = if (length(k) >= 7L) uar_walk(cx, k[7L], st) else st
		return(uar_merge(a, b))
	}
	# assignment
	if (uar_is_assign(P, id)) {
		lhs = k[1L]; rhs = k[3L]
		st = uar_walk(cx, rhs, st)
		lk = uar_kids(P, lhs)
		lhs_txt = uar_src(P, lhs)
		if (!(length(lk) == 1L && uar_tok(P, lk) == "SYMBOL")) {
			# x$y = ..., x[[i]] = ...: walk the index parts only
			for (c in lk) if (uar_tok(P, c) == "expr") st = uar_walk(cx, c, st)
		}
		st$objs[[lhs_txt]] = uar_origin_state(cx, st, rhs)
		return(st)
	}
	nm = uar_call_name(P, id)
	dc = uar_dollar_call(P, id)
	if (!is.null(dc)) return(uar_walk_dollar_call(cx, id, dc, st))
	if (!is.na(nm) && nm %in% c("test_that", "describe", "it", "local", "testthat::test_that", "withr::local_seed")) {
		before = st
		for (c in k) st = uar_walk(cx, c, st)
		locals = uar_assigned_symbols(P, id)
		for (o in locals) st$objs[o] = list(before$objs[[o]])
		return(st)
	}
	# pipe: walk in order
	for (c in k) st = uar_walk(cx, c, st)
	st
}

#' Initial switch state of an object assigned from `rhs`.
uar_origin_state = function(cx, st, rhs) {
	P = cx$P
	dc = uar_dollar_call(P, rhs)
	s = list()
	if (!is.null(dc) && identical(dc$method, "new")) {
		cls = uar_src(P, dc$obj)
		if (grepl("^[A-Za-z][A-Za-z0-9_.]*$", cls)) s$.class = cls
		# constructor estimate_type = argument acts as a setter on this object
		for (a in uar_call_args(P, rhs)) if (identical(a$name, "estimate_type")) {
			lit = uar_literal(P, a$id)
			s$estimate_type = list(status = if (lit$ok) "known" else "unknown", value = uar_src(P, a$id), literal = lit,
				setters = integer(), ctor_arg = TRUE, why = "constructor estimate_type argument")
		}
		return(s)
	}
	if (!is.null(dc) && dc$method %in% c("duplicate", "clone")) {
		src = uar_src(P, dc$obj)
		s = st$objs[[src]] %||% list()
		return(s)
	}
	inner = rhs
	k = uar_kids(P, rhs)
	if (length(k) == 1L && uar_tok(P, k) == "SYMBOL") return(st$objs[[uar_txt(P, k)]] %||% list())
	s$.origin_unknown = TRUE
	s
}

uar_walk_dollar_call = function(cx, id, dc, st) {
	P = cx$P
	obj = uar_src(P, dc$obj)
	# walk the object and the arguments first
	st = uar_walk(cx, dc$obj, st)
	args = uar_call_args(P, id)
	for (a in args) if (!is.na(a$id)) st = uar_walk(cx, a$id, st)
	m = dc$method
	if (m %in% names(UAR_SETTER_KIND)) {
		if (is.null(st$objs[[obj]])) st$objs[[obj]] = list()
		kind = UAR_SETTER_KIND[[m]]
		par = uar_parent(P, id)
		standalone = par == 0L || identical(uar_tok(P, uar_kids(P, par)[1L]), "'{'")
		inside_error = uar_inside_call(P, id, c("expect_error", "expect_snapshot_error", "expect_condition", "tryCatch", "try"))
		cx$setters[[as.character(id)]] = list(id = id, obj = obj, kind = kind, standalone = standalone, error_test = inside_error,
			arg = if (length(args)) args[[1L]] else NULL, method = m)
		if (inside_error) return(st)
		lit = if (length(args)) uar_literal(P, args[[1L]]$id) else list(ok = FALSE)
		st$objs[[obj]][[kind]] = list(status = "known", value = if (length(args) && !is.na(args[[1L]]$id)) uar_src(P, args[[1L]]$id) else NA_character_,
			literal = lit, setters = id)
		if (!standalone) uar_mark_unsafe(cx, id, "setter is not a standalone statement")
		return(st)
	}
	if (m %in% cx$methods || m == "compute_estimate" || m %in% names(UAR_REGISTRY_GETTER_FIELD)) {
		snap = lapply(stats::setNames(UAR_KINDS, UAR_KINDS), function(kd) uar_get(cx, st, obj, kd))
		cx$calls[[as.character(id)]] = list(id = id, obj = obj, obj_id = dc$obj, method = m, state = snap,
			class = st$objs[[obj]]$.class %||% NA_character_)
		if (m %in% names(UAR_GETTER_KIND) && !(m %in% names(UAR_REGISTRY_GETTER_FIELD))) {
			uar_use(cx, st, obj, paste0("`", m, "()`"), UAR_GETTER_KIND[[m]])
		}
		if (m %in% names(UAR_REGISTRY_GETTER_FIELD)) uar_use(cx, st, obj, paste0("`", m, "()`"), c("estimand"))
		return(st)
	}
	# any other method: does it read the switches?
	kinds = character()
	if (grepl(UAR_TESTING_SENSITIVE_RE, m)) kinds = c(kinds, "testing_type", "information", "variance")
	if (!(m %in% UAR_ESTIMATE_INSENSITIVE)) kinds = c(kinds, "estimand", "estimate_type")
	uar_use(cx, st, obj, paste0("`", obj, "$", m, "()`"), kinds)
	st
}

uar_inside_function = function(P, id) {
	cur = uar_parent(P, id)
	while (cur != 0L) {
		k = uar_kids(P, cur)
		if (length(k) && any(uar_tok(P, k) %in% c("FUNCTION", "'\\\\'"))) return(TRUE)
		cur = uar_parent(P, cur)
	}
	FALSE
}

uar_inside_call = function(P, id, funs) {
	cur = id
	while (cur != 0L) {
		cur = uar_parent(P, cur)
		if (cur == 0L) return(FALSE)
		nm = uar_call_name(P, cur)
		if (!is.na(nm) && sub("^.*::", "", nm) %in% funs) return(TRUE)
		k = uar_kids(P, cur)
		if (length(k) && any(uar_tok(P, k) %in% c("FUNCTION", "'\\\\'"))) return(FALSE)
	}
	FALSE
}

# ---- equality context: does a verb result need edi_result_strip()? ----------------------------------------

uar_enclosing_scope = function(P, id) {
	cur = uar_parent(P, id)
	while (cur != 0L) {
		k = uar_kids(P, cur)
		# a variable assigned inside a `{` argument (expect_no_warning({ x = ... })) lives in the enclosing function
		# or test: only function bodies bound the search
		if (length(k) && any(uar_tok(P, k) %in% c("FUNCTION", "'\\\\'"))) return(cur)
		cur = uar_parent(P, cur)
	}
	0L
}

uar_needs_strip = function(cx, id, depth = 0L, seen = character()) {
	P = cx$P
	if (depth > 8L) return(TRUE)
	cur = id
	repeat {
		par = uar_parent(P, cur)
		if (par == 0L) return(FALSE)
		k = uar_kids(P, par)
		toks = uar_tok(P, k)
		if (toks[1L] == "'{'") {
			stmts = k[toks != "'{'" & toks != "'}'"]
			if (cur != stmts[length(stmts)]) return(FALSE)
			gp = uar_parent(P, par)
			if (gp == 0L) return(FALSE)
			gk = uar_kids(P, gp)
			if (any(uar_tok(P, gk) %in% c("FUNCTION", "'\\\\'"))) return(TRUE)
			cur = par; next
		}
		if (any(toks %in% c("FUNCTION", "'\\\\'"))) return(TRUE)
		if (toks[1L] %in% c("FOR", "WHILE", "REPEAT")) return(FALSE)
		if (toks[1L] == "IF") { if (cur == k[3L]) return(FALSE); cur = par; next }
		if (uar_is_assign(P, par)) {
			if (cur == k[1L]) return(FALSE)
			lk = uar_kids(P, k[1L])
			root = k[1L]
			while (length(lk) && uar_tok(P, lk[1L]) == "expr") { root = lk[1L]; lk = uar_kids(P, root) }
			if (!(length(lk) == 1L && uar_tok(P, lk) == "SYMBOL")) return(TRUE)
			var = uar_txt(P, lk)
			if (var %in% seen) return(FALSE)
			return(uar_var_needs_strip(cx, par, var, depth + 1L, c(seen, var)))
		}
		if ("PIPE" %in% toks || "SPECIAL" %in% toks && any(uar_txt(P, k) %in% c("%>%"))) {
			if (cur == k[1L]) {
				rhs = k[3L]
				nm = uar_call_name(P, rhs)
				if (is.na(nm)) return(TRUE)
				nm = sub("^.*::", "", nm)
				if (nm %in% UAR_EQ_FUNS) return(TRUE)
				if (nm %in% UAR_SAFE_FUNS) return(FALSE)
				cur = par; next
			}
			return(TRUE)
		}
		if (length(k) == 3L && toks[2L] %in% c("'+'", "'-'", "'*'", "'/'", "'^'", "LT", "GT", "LE", "GE", "EQ", "NE", "AND",
			"OR", "AND2", "OR2", "':'")) return(FALSE)
		if (length(k) == 2L && toks[1L] %in% c("'-'", "'!'", "'+'")) return(FALSE)
		if (length(k) >= 2L && toks[2L] %in% c("'['", "LBB")) return(FALSE)
		if (length(k) == 3L && toks[2L] == "SPECIAL" && !(uar_txt(P, k[2L]) %in% c("%>%", "%||%"))) return(FALSE)
		if (length(k) == 3L && toks[2L] == "'$'") return(TRUE)
		if (toks[1L] == "'('" && length(k) == 3L) { cur = par; next }
		if (length(k) >= 2L && toks[2L] == "'('") {
			nm = uar_call_name(P, par)
			if (is.na(nm)) return(TRUE)
			base = sub("^.*::", "", nm)
			if (nm %in% UAR_EQ_FUNS || base %in% UAR_EQ_FUNS) return(TRUE)
			if (base %in% UAR_SAFE_FUNS) return(FALSE)
			if (nm %in% UAR_PASS_FUNS || base %in% UAR_PASS_FUNS) {
				if (base %in% c("tryCatch", "withCallingHandlers", "try")) {
					args = uar_call_args(P, par)
					if (length(args) && !identical(args[[1L]]$id, cur) && nzchar(args[[1L]]$name %||% "")) return(FALSE)
				}
				cur = par; next
			}
			if (startsWith(nm, "$")) return(TRUE)
			if (nm %in% c("test_that", "describe", "it")) return(FALSE)
			return(TRUE)
		}
		cur = par
	}
}

uar_var_needs_strip = function(cx, assign_id, var, depth, seen) {
	P = cx$P
	scope = uar_enclosing_scope(P, assign_id)
	a_end = uar_node(P, assign_id)$end
	pd = P$pd
	cand = pd[pd$token == "SYMBOL" & pd$text == var & pd$start > a_end, , drop = FALSE]
	if (scope != 0L) {
		sn = uar_node(P, scope)
		cand = cand[cand$start >= sn$start & cand$end <= sn$end, , drop = FALSE]
	}
	for (i in seq_len(nrow(cand))) {
		e = cand$parent[i]
		gp = uar_parent(P, e)
		if (gp != 0L && uar_is_assign(P, gp) && uar_kids(P, gp)[1L] == e) next
		if (uar_needs_strip(cx, e, depth, seen)) return(TRUE)
	}
	FALSE
}

# ---- building one replacement -----------------------------------------------------------------------------

uar_rule_for = function(cx, info) {
	r = NULL
	if (!is.na(info$class)) r = cx$rules[[paste0(info$method, "@", info$class)]]
	r %||% cx$rules[[info$method]]
}

uar_fail = function(reason) structure(list(reason = reason), class = "uar_fail")

#' Build the new call text for one annotated old-method call; returns a string or a uar_fail.
uar_build = function(cx, info) {
	P = cx$P; id = info$id
	m = info$method
	if (info$obj %in% c("self", "private", "super")) return(uar_fail("class-internal call (self/private)"))
	obj_txt = uar_apply_edits(P$text, cx$edits, uar_node(P, info$obj_id)$start, uar_node(P, info$obj_id)$end)
	args = uar_call_args(P, id)
	arg_txt = function(a) uar_apply_edits(P$text, cx$edits, uar_node(P, a$id)$start, uar_node(P, a$id)$end)
	st = info$state

	# per-call estimand / estimate_type threaded from setters
	thread = list()
	for (kd in c("estimate_type", "estimand")) {
		e = st[[kd]]
		if (e$status == "unknown") return(uar_fail(paste0(kd, " switch unknown here (", e$why %||% "", ")")))
		if (e$status == "known") {
			if (is.na(e$value)) return(uar_fail(paste0(kd, " setter without a value")))
			if (isTRUE(e$literal$ok) && identical(e$literal$value, if (kd == "estimand") "conditional" else "raw")) next
			thread[[kd]] = e$value
		}
	}

	if (m == "compute_estimate") {
		if (!length(thread)) return(NULL)
		if (length(args)) return(uar_fail("compute_estimate() with arguments under a setter"))
		return(paste0(obj_txt, "$compute_estimate(", paste(paste0(names(thread), " = ", unlist(thread)), collapse = ", "), ")"))
	}

	if (m %in% names(UAR_REGISTRY_GETTER_FIELD)) {
		# The registry stores these lists only where a class differs from its family default, and the old getters
		# also apply the estimand; the map leaves the public replacement to Phase 4. So: residue.
		return(uar_fail("registry getter: Phase 4 decides the public registry accessor (migration map)"))
		field = UAR_REGISTRY_GETTER_FIELD[[m]]
		if (is.na(field)) return(uar_fail("getter with no registry field"))
		if (length(args)) return(uar_fail("registry getter called with arguments"))
		if (length(thread)) return(uar_fail("registry getter under an estimand / estimate-type setter"))
		if (!is.na(info$class) && !(info$class %in% cx$facts$registry_classes)) return(uar_fail(paste0("class ", info$class, " is not in the registry")))
		if (identical(field, "testing_types") && st$estimand$status != "default") return(uar_fail("testing types depend on the estimand"))
		return(paste0("EDI_UNIFIED_CLASS_SUPPORT[[class(", obj_txt, ")[1L]]]$", field))
	}

	rule = uar_rule_for(cx, info)
	if (is.null(rule)) return(uar_fail("no map row"))
	if (rule$kind %in% c("setter", "getter")) return(uar_fail(paste0(rule$kind, " (Phase 4 removes it)")))

	# name the positional arguments
	fm = cx$facts$formals[[m]] %||% character()
	named = list()
	for (a in args) {
		if (is.na(a$id)) return(uar_fail("empty argument"))
		if (identical(uar_src(P, a$id), "...")) return(uar_fail("passes ..."))
		if (nzchar(a$name)) named[[a$name]] = a
	}
	free = setdiff(fm, c(names(named), "..."))
	for (a in args) if (!nzchar(a$name)) {
		if (!length(free)) return(uar_fail("positional argument beyond the known formals"))
		named[[free[1L]]] = a
		free = free[-1L]
	}

	verb_args = list(); spec_args = list(); se_args = list(); control_args = list(); num_args = list()
	for (nm in names(named)) {
		a = named[[nm]]
		ent = rule$args[[nm]]
		# debug = FALSE / rand_bootstrap_draws = NULL are the old defaults: nothing to carry
		if (is.null(ent) && nm %in% c("debug", "rand_bootstrap_draws")) ent = list(where = "__default_only__")
		if (is.null(ent)) return(uar_fail(paste0("argument `", nm, "` has no arg_map entry")))
		val = arg_txt(a)
		lit = uar_literal(P, a$id)
		where = ent$where
		if (where %in% c("drop", "dropped")) next
		if (where == "__default_only__") {
			if (lit$ok && (isTRUE(lit$is_null) || identical(lit$value, FALSE))) next
			return(uar_fail(paste0("argument `", nm, "` given a non-default value and has no unified home")))
		}
		if (where == "unmapped") return(uar_fail(paste0("argument `", nm, "` is unmapped in the migration map")))
		if (where == "passthrough") { verb_args[[nm]] = val; next }
		if (nm == "ci_search_control") {
			r = uar_ci_search_control(P, a$id, lit)
			if (inherits(r, "uar_fail")) return(r)
			num_args = c(num_args, r$numerics); spec_args = c(spec_args, r$spec)
			next
		}
		if (nm == "args_for_type") {
			r = uar_args_for_type(P, a$id, lit)
			if (inherits(r, "uar_fail")) return(r)
			if (!is.null(r)) spec_args[["combination"]] = r
			next
		}
		what = ent$what
		if (!is.null(ent$values)) {
			# value map: literal values only (NULL -> the new default)
			if (!lit$ok) return(uar_fail(paste0("argument `", nm, "` needs a value map but is not a literal")))
			if (isTRUE(lit$is_null)) next
			v = as.character(lit$value)
			if (!(v %in% names(ent$values))) {
				val = val
			} else {
				to = ent$values[[v]]
				if (grepl(":", to, fixed = TRUE)) {
					w2 = sub(":.*$", "", to); what2 = sub("^[^:]*:", "", to)
					if (w2 == "spec") { spec_args[[what2]] = uar_quote(v); next }
					return(uar_fail("unsupported value-map target"))
				}
				val = uar_quote(to)
			}
		}
		if (isTRUE(lit$is_null) && where %in% c("spec", "spec_se", "control")) next
		if (where == "verb") verb_args[[what]] = val
		else if (where == "spec") spec_args[[what]] = val
		else if (where == "spec_se") se_args[[what]] = val
		else if (where == "control") {
			if (startsWith(what, "numerics$")) num_args[[sub("^numerics\\$", "", what)]] = val
			else control_args[[what]] = val
		} else return(uar_fail(paste0("unknown arg_map target `", where, "`")))
	}
	for (kd in names(thread)) if (!grepl(paste0(kd, " ="), rule$replacement, fixed = TRUE)) verb_args[[kd]] = thread[[kd]]

	# spec (template from the replacement column; asymp_switch from the testing-type state)
	tmpl = rule$replacement
	if (identical(rule$family, "asymp_switch")) {
		r = uar_asymp_switch_spec(cx, info)
		if (inherits(r, "uar_fail")) return(r)
		tmpl = sub("procedure = edi_wald\\(\\)", paste0("procedure = ", r), tmpl)
	}
	# the testing-type family settings on Wald / asymptotic specs
	if (rule$family %in% c("asymp_switch", "wald", "asymp")) {
		r = uar_lik_settings(cx, info, tmpl)
		if (inherits(r, "uar_fail")) return(r)
		spec_args = c(spec_args, r[setdiff(names(r), names(spec_args))])
	}
	# argument_rule: risk-ratio delta
	if (!is.na(info$class) && info$class %in% c("InferenceIncidGCompRiskRatio", "InferenceIncidKKGCompRiskRatio") && !is.null(verb_args$delta)) {
		d = uar_literal(P, named$delta$id)
		if (d$ok && (isTRUE(d$is_null) || identical(as.numeric(d$value), 1))) verb_args$delta = NULL
		else if (!(d$ok && identical(as.numeric(d$value), 0))) return(uar_fail("ratio-scale delta (DECISION-v1.1.0-TODO-299l)"))
	}
	if (length(num_args)) control_args[["numerics"]] = paste0("edi_numerics(", uar_join(num_args), ")")
	if (length(control_args)) verb_args[["control"]] = paste0("edi_control(", uar_join(control_args), ")")
	out = uar_fill_template(tmpl, obj_txt, verb_args, spec_args, se_args)
	out
}

uar_join = function(l) paste(paste0(names(l), " = ", unlist(l)), collapse = ", ")

#' The procedure spec text for compute_asymp_*() from the testing-type state.
uar_asymp_switch_spec = function(cx, info) {
	e = info$state$testing_type
	if (e$status == "unknown") return(uar_fail(paste0("testing type unknown here (", e$why %||% "", ")")))
	if (e$status == "default") {
		if (!is.na(info$class) && info$class %in% cx$facts$native_classes) return("edi_asymp(test = \"native\")")
		# class unknown in a file that uses a native-test class: the registry default procedure is exactly
		# today's default testing type (Wald, or the class's own test for the native classes)
		if (is.na(info$class) && any(vapply(cx$facts$native_classes, function(cl) grepl(cl, cx$P$text, fixed = TRUE), NA))) {
			return("\"auto\"")
		}
		return("edi_wald()")
	}
	lit = e$literal
	if (isTRUE(lit$ok) && is.character(lit$value)) {
		v = lit$value
		if (identical(v, "wald")) return("edi_wald()")
		return(paste0("edi_asymp(test = ", uar_quote(v), ")"))
	}
	# a variable: the character shorthand (procedure = tt) covers "wald" and every likelihood test
	if (info$state$information$status == "known" || info$state$variance$status == "known") {
		return(uar_fail("testing type is a variable and other likelihood settings are set"))
	}
	e$value
}

#' Spec arguments from the information-preference / likelihood-variance setters for Wald / asymp specs.
uar_lik_settings = function(cx, info, tmpl) {
	out = list()
	ie = info$state$information
	if (ie$status == "unknown") return(uar_fail(paste0("information preference unknown here (", ie$why %||% "", ")")))
	is_shorthand_var = !grepl("procedure = edi_", tmpl)
	if (ie$status == "known") {
		if (!(isTRUE(ie$literal$ok) && is.character(ie$literal$value))) return(uar_fail("information preference is not a literal"))
		v = ie$literal$value
		v = switch(v, auto = "adaptive", fisher = "fisher", observed = "observed", NA_character_)
		if (is.na(v)) return(uar_fail("information preference value has no unified equivalent"))
		if (is_shorthand_var) return(uar_fail("information preference with a variable testing type"))
		if (v != "adaptive" && !grepl("test = \"(native|log_rank)\"", tmpl)) out$information = uar_quote(v)
	}
	ve = info$state$variance
	if (ve$status == "unknown") return(uar_fail("likelihood test variance unknown here"))
	if (ve$status == "known") {
		if (!(isTRUE(ve$literal$ok) && is.character(ve$literal$value))) return(uar_fail("likelihood test variance is not a literal"))
		if (is_shorthand_var) return(uar_fail("likelihood test variance with a variable testing type"))
		if (grepl("edi_asymp\\(test = \"(score|gradient|lik_ratio)\"", tmpl)) out$variance = uar_quote(ve$literal$value)
	}
	out
}

uar_ci_search_control = function(P, id, lit) {
	if (isTRUE(lit$is_null)) return(list(numerics = list(), spec = list()))
	nm = uar_call_name(P, id)
	if (!identical(nm, "list")) return(uar_fail("ci_search_control is not a literal list(...)"))
	out = list(numerics = list(), spec = list())
	for (a in uar_call_args(P, id)) {
		if (!nzchar(a$name)) return(uar_fail("ci_search_control has an unnamed entry"))
		v = uar_src(P, a$id)
		if (a$name == "seed") out$numerics$ci_search_seed = v
		else if (a$name == "fallback") {
			fl = uar_literal(P, a$id)
			if (!fl$ok) return(uar_fail("ci_search_control$fallback is not a literal"))
			out$spec$on_search_failure = if (isTRUE(fl$value)) "\"fallback\"" else if (identical(fl$value, FALSE)) "\"na\"" else uar_quote(fl$value)
		}
		else out$numerics[[a$name]] = v
	}
	out
}

uar_args_for_type = function(P, id, lit) {
	if (isTRUE(lit$is_null)) return(NULL)
	# list(Zhang = list(combination_method = "x"))
	if (!identical(uar_call_name(P, id), "list")) return(uar_fail("args_for_type is not a literal list(...)"))
	a = uar_call_args(P, id)
	if (length(a) != 1L || a[[1L]]$name != "Zhang" || !identical(uar_call_name(P, a[[1L]]$id), "list")) return(uar_fail("args_for_type other than list(Zhang = list(...))"))
	b = uar_call_args(P, a[[1L]]$id)
	if (length(b) != 1L || b[[1L]]$name != "combination_method") return(uar_fail("args_for_type$Zhang other than combination_method"))
	uar_src(P, b[[1L]]$id)
}

#' Fill the replacement template: `obj$` on the innermost verb, verb args after its own, spec args into the
#' procedure spec (and the nested se = spec for spec_se).
uar_fill_template = function(tmpl, obj_txt, verb_args, spec_args, se_args) {
	e = parse(text = tmpl, keep.source = FALSE)[[1L]]
	ph = list()
	mk = function(txt) { key = paste0("UARPH", length(ph) + 1L, "X"); ph[[key]] <<- txt; as.name(key) }
	fill_spec = function(call, add, se_add) {
		if (!is.call(call)) return(call)
		for (nm in names(add)) call[[nm]] = mk(add[[nm]])
		if (length(se_add)) {
			if (is.null(call$se)) stop("template has no se = spec")
			for (nm in names(se_add)) call$se[[nm]] = mk(se_add[[nm]])
		}
		call
	}
	verbs = c("compute_estimate", "compute_se", "compute_pval", "compute_ci", "get_subsampling_sensitivity")
	walk = function(x) {
		if (!is.call(x)) return(x)
		fn = as.character(x[[1L]])
		if (length(fn) == 1L && fn %in% verbs) {
			proc = x$procedure
			x$procedure = NULL
			for (nm in setdiff(names(verb_args), "control")) if (!is.null(verb_args[[nm]])) x[[nm]] = mk(verb_args[[nm]])
			if (!is.null(proc)) {
				if (is.call(proc)) x$procedure = fill_spec(proc, spec_args, se_args)
				else if (length(spec_args) || length(se_args)) stop("shorthand procedure with spec arguments")
				else x$procedure = if (is.name(proc)) mk(as.character(proc)) else proc
			} else if (length(spec_args)) stop("no procedure to take spec arguments")
			if (!is.null(verb_args$control)) x$control = mk(verb_args$control)
			x[[1L]] = call("$", as.name("UAROBJ"), as.name(fn))
			return(x)
		}
		for (i in seq_along(x)[-1L]) x[[i]] = walk(x[[i]])
		x
	}
	res = tryCatch(walk(e), error = function(err) err)
	if (inherits(res, "error")) return(uar_fail(conditionMessage(res)))
	txt = paste(deparse(res, width.cutoff = 500L, control = c("keepNA", "keepInteger", "niceNames", "showAttributes")), collapse = " ")
	txt = sub("UAROBJ$", paste0(obj_txt, "$"), txt, fixed = TRUE)
	for (key in rev(names(ph))) txt = gsub(key, ph[[key]], txt, fixed = TRUE)
	txt
}

# ---- driver -----------------------------------------------------------------------------------------------

uar_rewrite_text = function(text, rules, facts, file = "<text>") {
	cx = uar_new_ctx(text, rules, facts, file)
	P = cx$P
	pd = P$pd
	# which setter kinds occur in the file at all (for helper-function scopes)
	sym = pd[pd$token == "SYMBOL_FUNCTION_CALL", ]
	cx$file_setter_kinds = unique(unname(UAR_SETTER_KIND[intersect(sym$text, names(UAR_SETTER_KIND))]))
	in_fn = vapply(sym$id[sym$text %in% names(UAR_SETTER_KIND)], function(i) uar_inside_function(P, i), NA)
	cx$fn_setter_kinds = unique(unname(UAR_SETTER_KIND[sym$text[sym$text %in% names(UAR_SETTER_KIND)][in_fn]]))
	st = list(objs = list(), in_fn = FALSE)
	for (top in uar_kids(P, 0L)) st = uar_walk(cx, top, st)

	# string references to old methods (inf[[m]](), do.call(...), method-name tables): residue only
	strs = pd[pd$token == "STR_CONST", ]
	for (i in seq_len(nrow(strs))) {
		v = gsub("^[\"']|[\"']$", "", strs$text[i])
		if (v %in% c(cx$methods, names(UAR_SETTER_KIND)) && !(v %in% c("compute_estimate"))) {
			uar_event(cx, strs$id[i], "residue", v, "method named in a string (dynamic call or method table)")
		}
	}

	# build call rewrites, innermost first
	calls = cx$calls
	if (length(calls)) {
		depth = vapply(calls, function(ci) { d = 0L; cur = ci$id; while (cur != 0L) { cur = uar_parent(P, cur); d = d + 1L }; d }, 0L)
		calls = calls[order(-depth)]
	}
	for (ci in calls) {
		out = uar_build(cx, ci)
		if (is.null(out)) next
		if (inherits(out, "uar_fail")) {
			if (ci$method != "compute_estimate") uar_event(cx, ci$id, "residue", ci$method, out$reason)
			for (kd in UAR_KINDS) if (length(ci$state[[kd]]$setters)) uar_mark_unsafe(cx, ci$state[[kd]]$setters, paste0("a call it governs stays old (", out$reason, ")"))
			next
		}
		is_value = !grepl("^(resampled_draws|estimated_bias)\\(", out) && grepl("\\$compute_(ci|pval|se|estimate)\\(", out)
		if (is_value && uar_needs_strip(cx, ci$id)) {
			out = paste0("edi_result_strip(", out, ")")
			uar_event(cx, ci$id, "strip", ci$method, "result reaches an equality check", out)
		}
		n = uar_node(P, ci$id)
		cx$edits = rbind(cx$edits, data.frame(start = n$start, end = n$end, new = out, stringsAsFactors = FALSE))
		uar_event(cx, ci$id, "rewrite", ci$method, "", out)
	}

	# setters: delete when safe. If any setter of an (object, switch) pair stays, all of them stay: deleting a
	# later one (e.g. a switch back to "conditional") would leave the object in the earlier, kept state.
	kept_pairs = character()
	for (s in cx$setters) if (!s$error_test && (length(cx$unsafe[[as.character(s$id)]]) || !s$standalone)) kept_pairs = c(kept_pairs, paste(s$obj, s$kind))
	for (s in cx$setters) if (!s$error_test && paste(s$obj, s$kind) %in% kept_pairs && !length(cx$unsafe[[as.character(s$id)]])) {
		uar_mark_unsafe(cx, s$id, "another setter of the same switch on this object stays")
	}
	for (s in cx$setters) {
		if (s$error_test) { uar_event(cx, s$id, "residue", s$method, "setter validation inside expect_error()/tryCatch() (Phase 4 deletion candidate)"); next }
		reasons = cx$unsafe[[as.character(s$id)]]
		if (length(reasons) || !s$standalone) {
			uar_event(cx, s$id, "setter_kept", s$method, paste(unique(reasons), collapse = "; "))
			next
		}
		uar_delete_statement(cx, s$id)
		uar_event(cx, s$id, "setter_removed", s$method, "value threaded into the later calls")
	}
	new_text = uar_apply_edits(P$text, cx$edits)
	ev = if (length(cx$events)) do.call(rbind, cx$events) else
		data.frame(file = character(), line = integer(), type = character(), method = character(), detail = character(), old = character(), new = character())
	ev = ev[order(ev$line), , drop = FALSE]
	list(text = new_text, events = ev, changed = !identical(new_text, text))
}

uar_delete_statement = function(cx, id) {
	P = cx$P
	n = uar_node(P, id)
	l1 = n$line1; l2 = n$line2
	ls = P$line_starts[l1]
	le = P$line_starts[l2] + nchar(P$lines[l2]) - 1L
	before = substr(P$text, ls, n$start - 1L)
	after = substr(P$text, n$end + 1L, le)
	if (!nzchar(trimws(before)) && grepl("^\\s*(;\\s*)?(#.*)?$", after)) {
		cx$edits = rbind(cx$edits, data.frame(start = ls, end = le + 1L, new = "", stringsAsFactors = FALSE))
	} else {
		m = regmatches(after, regexpr("^\\s*;\\s*", after))
		cx$edits = rbind(cx$edits, data.frame(start = n$start, end = n$end + nchar(if (length(m)) m else ""), new = "", stringsAsFactors = FALSE))
	}
}

uar_rewrite_file = function(path, rules, facts, apply = FALSE) {
	text = paste(readLines(path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
	text = paste0(text, "\n")
	res = tryCatch(uar_rewrite_text(text, rules, facts, file = path), error = function(e) e)
	if (inherits(res, "error")) {
		return(list(changed = FALSE, events = data.frame(file = path, line = NA_integer_, type = "residue", method = NA_character_,
			detail = paste("rewriter error:", conditionMessage(res)), old = NA_character_, new = NA_character_)))
	}
	if (res$changed) {
		ok = tryCatch({ parse(text = res$text); TRUE }, error = function(e) FALSE)
		if (!ok) {
			res$events = rbind(res$events, data.frame(file = path, line = NA_integer_, type = "residue", method = NA_character_,
				detail = "rewritten file does not parse: not written", old = NA_character_, new = NA_character_))
			res$changed = FALSE
			return(res)
		}
		if (apply) writeLines(sub("\n$", "", res$text), path, useBytes = TRUE)
	}
	res
}
