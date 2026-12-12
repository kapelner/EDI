#!/usr/bin/env Rscript
# v1.1.0-TODO-299 Phase 4 (unified_procedure_api.md §4c, DECISION-v1.1.0-TODO-299w): the argument contracts of the
# unified verbs and procedure specs, derived from the family schema (EDI_UNIFIED_VERB_SCHEMA,
# EDI_UNIFIED_FAMILY_SCHEMA, EDI_UNIFIED_CONTROL_SCHEMA), in the columns of checkmate_argument_contracts.csv
# (class_name "": a verb or spec argument is the same for every class). The checks themselves happen in
# edi_validate_call(); this CSV is what python/tests/test_input_checks.py compares its kernel rules with.
#
# Usage (repo root, 2 cores; loads EDI with compile = FALSE, never builds):
#   OMP_NUM_THREADS=2 nice taskset -c 0,1 Rscript R/package_tests/extract_unified_api_schema_contracts.R
# Writes R/package_tests/unified_api_schema_contracts.csv.

script = sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])
repo_r = normalizePath(file.path(dirname(script), ".."))
suppressMessages(pkgload::load_all(file.path(repo_r, "EDI"), compile = FALSE, quiet = TRUE))
ns = asNamespace("EDI")

fmt = function(x) if (is.null(x) || (is.numeric(x) && !is.finite(x))) "" else format(x, digits = 17)
row = function(api_name, method, arg, a) {
	assertion = switch(a$kind, choice = "assertChoice", number = "assertNumeric", count = "assertCount", flag = "assertFlag",
		seed = "assertCount", object = "assertClass", a$kind)
	data.frame(api_name = api_name, api_kind = "unified_schema", class_name = "", method_name = method, arg = arg,
		default_expr = paste(deparse(a$default), collapse = " "), assertion = assertion,
		choices = if (identical(a$kind, "choice")) paste(a$values, collapse = ";") else "",
		lower = if (a$kind %in% c("number")) fmt(a$lower) else "", upper = if (a$kind %in% c("number")) fmt(a$upper) else "",
		len = if (a$kind %in% c("number", "count", "flag", "seed")) "1" else "", min_len = "", max_len = "",
		positive = if (a$kind %in% c("count", "seed")) toupper(as.character(isTRUE((a$lower %||% 0) >= 1))) else "",
		null_ok = toupper(as.character(isTRUE(a$null_ok))), any_missing = "FALSE",
		source_file = "EDI/R/unified_api_schema.R", source_line = NA_integer_, coverage_scope = "unified_schema",
		inside_should_run_asserts = FALSE, stringsAsFactors = FALSE)
}
rows = list()
for (arg in names(ns$EDI_UNIFIED_VERB_SCHEMA)) {
	a = ns$EDI_UNIFIED_VERB_SCHEMA[[arg]]
	for (v in a$verbs) rows[[length(rows) + 1L]] = row(paste0("compute_", v), paste0("compute_", v), arg, a)
}
for (fam in sort(ls(ns$EDI_UNIFIED_FAMILY_SCHEMA))) {
	sch = get(fam, envir = ns$EDI_UNIFIED_FAMILY_SCHEMA)
	ctor = paste0("edi_", fam)
	for (arg in names(sch$args)) rows[[length(rows) + 1L]] = row(ctor, ctor, arg, sch$args[[arg]])
}
for (arg in names(ns$EDI_UNIFIED_CONTROL_SCHEMA)) rows[[length(rows) + 1L]] = row("edi_control", "edi_control", arg, ns$EDI_UNIFIED_CONTROL_SCHEMA[[arg]])
out = do.call(rbind, rows)
f = file.path(repo_r, "package_tests", "unified_api_schema_contracts.csv")
utils::write.csv(out, f, row.names = FALSE)
message("Wrote ", nrow(out), " unified-schema contract rows to ", f)
