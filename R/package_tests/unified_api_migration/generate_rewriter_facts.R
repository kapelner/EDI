#!/usr/bin/env Rscript
# v1.1.0-TODO-299 (unified_procedure_api.md, Phase 3): facts the testthat rewriter needs from the package but
# should not load the package for every run: the formal argument order of each old method in the migration map
# (to name positional arguments) and the classes whose compute_asymp_*() is their own native test.
#
# Usage (from the repo's R/ directory):
#   Rscript package_tests/unified_api_migration/generate_rewriter_facts.R
# Writes old_method_formals.csv and rewriter_class_facts.csv next to this script.

suppressMessages(pkgload::load_all("EDI", compile = FALSE, quiet = TRUE))
here = file.path("package_tests", "unified_api_migration")
map = utils::read.csv(file.path("EDI", "inst", "extdata", "unified_api_migration_map.csv"), stringsAsFactors = FALSE)
methods = unique(sub(" .*", "", map$old_method[map$kind %in% c("method", "class_method", "setter", "getter")]))
methods = c(methods, "compute_estimate")

ns = asNamespace("EDI")
gens = Filter(function(g) inherits(g, "R6ClassGenerator"), mget(ls(ns, all.names = TRUE), envir = ns))
rows = list()
for (m in methods) {
	sigs = character()
	for (g in gens) {
		f = g$public_methods[[m]]
		if (is.function(f)) sigs = c(sigs, paste(names(formals(f)), collapse = ","))
	}
	if (!length(sigs)) {
		rows[[m]] = data.frame(method = m, formals = NA_character_, n_classes = 0L, n_variants = 0L)
		next
	}
	# Public wrappers that forward `...` say nothing about positions: name positional arguments from the
	# most common signature that lists them.
	tab = sort(table(sigs), decreasing = TRUE)
	named = names(tab)[names(tab) != "..."]
	best = if (length(named)) named[1L] else names(tab)[1L]
	rows[[m]] = data.frame(method = m, formals = best, n_classes = length(sigs), n_variants = length(tab))
}
out = do.call(rbind, rows)
utils::write.csv(out, file.path(here, "old_method_formals.csv"), row.names = FALSE)

s = EDI_UNIFIED_CLASS_SUPPORT
facts = data.frame(class = names(s),
	asymp_native = vapply(s, function(x) isTRUE(x$asymp_native), NA),
	default_procedure = vapply(s, function(x) as.character(x$default_procedure %||% NA_character_)[1L], ""),
	stringsAsFactors = FALSE)
utils::write.csv(facts, file.path(here, "rewriter_class_facts.csv"), row.names = FALSE)
cat("wrote", nrow(out), "method signatures and", nrow(facts), "class facts\n")
