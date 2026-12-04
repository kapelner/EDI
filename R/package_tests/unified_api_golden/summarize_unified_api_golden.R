#!/usr/bin/env Rscript
# v1.1.0-TODO-299, Phase 0 of unified_procedure_api.md: prints the coverage tables for README.md
# from unified_api_golden_cases.csv (method x status counts, classes per method, nondeterministic
# cases). Pure base R; does not load EDI.
dir = "/home/kapelner/workspace/EDI/R/package_tests/unified_api_golden"
idx = utils::read.csv(file.path(dir, "unified_api_golden_cases.csv"), stringsAsFactors = FALSE)
st = c("ok", "error", "timeout", "timeout_hard", "unsupported", "skipped_budget", "not_run")
md_table = function(df) {
	cat("| ", paste(names(df), collapse = " | "), " |\n", sep = "")
	cat("|", paste(rep("---", ncol(df)), collapse = "|"), "|\n", sep = "")
	for (i in seq_len(nrow(df))) cat("| ", paste(df[i, ], collapse = " | "), " |\n", sep = "")
}
cat(sprintf("Cases: %d; classes: %d; (class, response type) fixtures: %d; methods: %d\n\n",
	nrow(idx), length(unique(idx$class)), nrow(unique(idx[, c("class", "response_type")])), length(unique(idx$method))))
cat("Status totals:\n\n")
tt = table(factor(idx$status, levels = st)); md_table(data.frame(status = names(tt), cases = as.integer(tt))); cat("\n")
cat("Per method: cases by status, and number of classes with at least one ok case\n\n")
rows = lapply(sort(unique(idx$method)), function(m) {
	x = idx[idx$method == m, ]
	c(method = paste0("`", m, "`"),
	  classes = length(unique(x$class)),
	  classes_ok = length(unique(x$class[x$status == "ok"])),
	  vapply(st[1:6], function(s) as.character(sum(x$status == s)), ""))
})
md_table(as.data.frame(do.call(rbind, rows), stringsAsFactors = FALSE)); cat("\n")
nd = idx[idx$nondeterministic, ]
cat(sprintf("Rerun cases: %d; nondeterministic: %d\n\n", sum(idx$rerun), nrow(nd)))
if (nrow(nd)) md_table(nd[, c("class", "response_type", "method", "setters", "args")])
