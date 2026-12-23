# DECISION-v1.1.0-TODO-294ar: the verb-keyed golden cases moved by EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD (the
# studentized resampling specs' se = "auto"). Runs every studentized-type case whose call names no `se` (the Bayesian
# bootstrap excepted: it always keeps the class's own SE) on one copy of the package,
# with the switch off and on, and splices only the cases the switch changes, so every changed golden row traces to the flip.
#   Rscript recapture_studentized_se_auto_flip.R run off|on <work dir> [<EDI source dir with a compiled src/EDI.so>]
#   Rscript recapture_studentized_se_auto_flip.R splice <work dir>
argv = commandArgs(trailingOnly = TRUE)
here = dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])))
if (argv[1] == "run") {
	# before the harness is sourced: it loads EDI itself unless EDI is loaded, and a second load_all() would leave its
	# functions on the first copy, where the switch is not set
	pkgload::load_all(if (length(argv) > 3L) argv[4] else file.path(here, "..", "..", "EDI"), compile = FALSE, quiet = TRUE, export_all = FALSE)
	ns = asNamespace("EDI"); nm = "EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD"
	unlockBinding(nm, ns); assign(nm, argv[2] == "on", envir = ns)
}
source(file.path(here, "capture_unified_api_golden.R"))
p = file.path(here, "unified_api_golden_verbs.rds"); g = readRDS(p)
ids = g$index$case_id[grepl('type = "(studentized|bootstrap-t|symmetric-percentile-t)"', g$index$verb_call) & !grepl("\\bse = |bayesian", g$index$verb_call)]
if (argv[1] == "run") {
	rem = golden_run_ids(list(cases = g$cases), ids, file.path(argv[3], argv[2]), "stud", 1e6, fixture_budget = NULL)
	stopifnot(identical(get(nm, asNamespace("EDI")), argv[2] == "on"))
	quit(status = if (rem > 0) 3L else 0L)
}
rd = function(k) lapply(golden_read_results(file.path(argv[2], k), "stud"), golden_drop_timing)
off = rd("off"); on = rd("on"); stopifnot(setequal(names(off), ids), setequal(names(on), ids))
robust = function(x) sum(grepl('se = "(HC|CR|classical)', vapply(x, function(r) r$resolved_key %||% "", "")))
stopifnot("the off run used the switch" = robust(off) == 0L, "the on run did not use the switch" = robust(on) > 0L)
same = function(a, b) identical(a$status, b$status) && identical(a$cond_class, b$cond_class) && identical(a$value, b$value) && identical(a$resolved_key, b$resolved_key)
moved = ids[!mapply(same, off[ids], on[ids])]
stale = ids[!vapply(ids, function(i) identical(off[[i]]$status, g$results[[i]]$status) && isTRUE(all.equal(off[[i]]$value, g$results[[i]]$value, tolerance = 1e-8)), NA)]
for (id in moved) {
	r = on[[id]]; k = which(g$index$case_id == id); g$results[[id]] = r
	g$index$resolved_key[k] = r$resolved_key %||% NA_character_; g$index$status[k] = r$status; g$index$cond_class[k] = r$cond_class
	g$index$cond_msg[k] = gsub("[\r\n]+", " ", r$cond_msg %||% NA_character_); g$index$n_warnings[k] = length(r$warnings)
	g$index$nonestimable[k] = r$nonestimable; g$index$n_values[k] = length(r$value); g$index$elapsed[k] = round(r$elapsed %||% NA_real_, 3)
	g$rerun_results[[id]] = NULL; g$index$rerun[k] = FALSE
}
st = function(x) vapply(x, `[[`, "", "status")
cat(length(ids), "cases;", length(moved), "moved by the switch;", length(stale), "differ from the stored golden with the switch off (not spliced for that reason)\n")
print(table(off = st(off[moved]), on = st(on[moved]))); print(table(g$index$class[match(moved, g$index$case_id)]))
cat("values moved:", sum(!mapply(function(a, b) identical(a$value, b$value), off[moved], on[moved])), "\n")
print(table(g$index$class[match(setdiff(stale, moved), g$index$case_id)]))
g$meta$recaptures = c(g$meta$recaptures, list(list(date = as.character(Sys.Date()), n_cases = length(ids), n_changed = length(moved),
	reason = "studentized resampling se = \"auto\" follows edi_wald() (DECISION-v1.1.0-TODO-294ar)")))
saveRDS(g, p, compress = "xz")
# the CSV: only the moved rows change
cf = file.path(here, "unified_api_golden_verbs_cases.csv"); old = utils::read.csv(cf, colClasses = "character", na.strings = "NA")
m = match(moved, old$case_id); stopifnot(!anyNA(m))
new = g$index[match(moved, g$index$case_id), names(old)]; new[] = lapply(new, as.character)
lines = readLines(cf); tc = textConnection("out", "w", local = TRUE)
full = utils::read.csv(cf); full[m, ] = g$index[match(moved, g$index$case_id), names(full)]
utils::write.csv(full, tc, row.names = FALSE); close(tc)
stopifnot(length(out) == length(lines)); lines[m + 1L] = out[m + 1L]; writeLines(lines, cf)
