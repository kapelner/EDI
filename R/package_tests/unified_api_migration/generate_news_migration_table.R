#!/usr/bin/env Rscript
# v1.1.0-TODO-299 Phase 4 (unified_procedure_api.md §9, plan TODO-7 / TODO-10): write the NEWS migration table
# (old call -> new call) from the migration map R/EDI/inst/extdata/unified_api_migration_map.csv (the map
# also generated the defunct stubs until DECISION-v1.1.0-TODO-299as removed them, 2026-12-15). The table replaces the
# text between the markers
#   <!-- unified-api-migration-table:start --> ... <!-- unified-api-migration-table:end -->
# in R/EDI/NEWS.md. Pure text; loads nothing.
#
# Usage (repo root): Rscript R/package_tests/unified_api_migration/generate_news_migration_table.R

root = normalizePath(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])), "..", "..", ".."))
map = utils::read.csv(file.path(root, "R", "EDI", "inst", "extdata", "unified_api_migration_map.csv"),
	stringsAsFactors = FALSE, na.strings = character())
news_file = file.path(root, "R", "EDI", "NEWS.md")

map = map[map$old_method != "compute_estimate", , drop = FALSE]
code = function(x) paste0("`", gsub("`", "", x), "`")
old_call = ifelse(map$kind %in% c("method", "setter", "getter", "class_method"),
	paste0(code(paste0("$", sub("\\s*\\((Inference[^)]*)\\)$", "()", map$old_method), ifelse(grepl("\\(Inference", map$old_method), "", "()"))),
		ifelse(grepl("\\((Inference[^)]*)\\)$", map$old_method), paste0(" on `", sub("^.*\\((Inference[^)]*)\\)$", "\\1", map$old_method), "`"), "")),
	ifelse(map$kind == "constructor_arg", paste0("`$new(estimate_type = )`"), code(map$old_method)))
looks_like_call = grepl("^[A-Za-z_.][A-Za-z0-9_.]*\\(", map$replacement)
new_call = ifelse(looks_like_call, code(map$replacement), map$replacement)
# v1.1.0-TODO-299 Phase 4 review: the class-aware replacement of compute_asymp_*() (the map's
# replacement_asymp_native column), on the classes whose class support declares asymp_native_test = TRUE
# (read from the generated class-support file as text), placed right after the method's own row.
cs = readLines(file.path(root, "R", "EDI", "R", "unified_api_class_support.R"), warn = FALSE)
decl = grep("^edi_declare_class_support\\(\"", cs)
native_lines = grep("^\\s*asymp_native_test = TRUE", cs)
native_classes = sort(unique(vapply(native_lines, function(i) sub("^edi_declare_class_support\\(\"([^\"]+)\".*$", "\\1", cs[max(decl[decl < i])]), "")))
if (is.null(map$replacement_asymp_native)) map$replacement_asymp_native = ""
rows_old = old_call; rows_new = new_call
for (i in rev(which(!is.na(map$replacement_asymp_native) & nzchar(map$replacement_asymp_native)))) {
	extra_old = paste0(code(paste0("$", map$old_method[i], "()")), " on a class with its own asymptotic test (",
		paste0("`", native_classes, "`", collapse = ", "), ")")
	rows_old = append(rows_old, extra_old, after = i)
	rows_new = append(rows_new, code(map$replacement_asymp_native[i]), after = i)
}
old_call = rows_old; new_call = rows_new
esc = function(x) gsub("|", "\\|", x, fixed = TRUE)
table = c("| 1.0.x call | 1.1.0 call |", "|---|---|", paste0("| ", esc(old_call), " | ", esc(new_call), " |"))

news = readLines(news_file, warn = FALSE)
start = grep("<!-- unified-api-migration-table:start -->", news, fixed = TRUE)
end = grep("<!-- unified-api-migration-table:end -->", news, fixed = TRUE)
if (length(start) != 1L || length(end) != 1L || end <= start) stop("NEWS.md needs exactly one pair of unified-api-migration-table markers")
news = c(news[seq_len(start)], "", table, "", news[end:length(news)])
writeLines(news, news_file)
cat(sprintf("wrote %d migration rows into %s\n", length(old_call), news_file))
