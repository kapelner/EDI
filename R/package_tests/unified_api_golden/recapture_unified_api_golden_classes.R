# v1.1.0-TODO-299: re-capture the golden cases of named classes after a legitimate change to their old methods
# (2026-12-04: InferenceIncidBinomialIdentityRiskDiff and InferenceIncidLogBinomial changed after the Phase 0
# capture: inference_incidence_log_binomial.R / fast_log_binomial_regression.cpp edited by another session).
# Recomputes those classes' cases in a separate work dir and splices the results and index rows into
# unified_api_golden.rds and the CSV, keeping every other case and the manual nondeterministic flags.
# Usage: Rscript recapture_unified_api_golden_classes.R <work_subdir> <class> [<class> ...]
argv = commandArgs(trailingOnly = TRUE)
here = "/home/kapelner/workspace/EDI/R/package_tests/unified_api_golden"
source(file.path(here, "capture_unified_api_golden.R"))
sub_dir = file.path(here, "work", argv[1]); classes = argv[-1]
plan = readRDS(file.path(here, "plan.rds"))
ids = names(plan$cases)[vapply(plan$cases, function(cs) cs$class %in% classes, logical(1))]
rem = golden_run_ids(plan, ids, sub_dir, "recap", budget_sec = 1e6, fixture_budget = NULL)
if (rem > 0) quit(status = 3L)
res = lapply(golden_read_results(sub_dir, "recap"), golden_drop_timing)
p = file.path(here, "unified_api_golden.rds"); g = readRDS(p)
changed = 0L
for (id in intersect(ids, names(res))) {
	r = res[[id]]; k = which(g$index$case_id == id)
	old = g$results[[id]]
	if (!identical(old$value, r$value) || !identical(old$status, r$status)) changed = changed + 1L
	g$results[[id]] = r
	g$index$status[k] = r$status; g$index$cond_class[k] = r$cond_class
	g$index$cond_msg[k] = gsub("[\r\n]+", " ", r$cond_msg %||% NA_character_)
	g$index$n_warnings[k] = length(r$warnings); g$index$nonestimable[k] = r$nonestimable
	g$index$n_values[k] = length(r$value); g$index$elapsed[k] = round(r$elapsed %||% NA_real_, 3)
}
g$meta$recaptures = c(g$meta$recaptures, list(list(date = as.character(Sys.Date()), classes = classes,
	n_cases = length(ids), n_changed = changed, git_head = tryCatch(system("git rev-parse HEAD", intern = TRUE), error = function(e) NA),
	reason = "old methods changed after the Phase 0 capture (concurrent edits); recaptured so the gate tracks today's old-method behaviour")))
saveRDS(g, p, compress = "xz")
utils::write.csv(g$index, file.path(here, "unified_api_golden_cases.csv"), row.names = FALSE)
cat(sprintf("[recapture] %d cases recomputed, %d changed\n", length(ids), changed))
