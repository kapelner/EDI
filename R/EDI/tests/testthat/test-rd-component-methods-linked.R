# v1.1.0-TODO-272: every public method of an exported R6 class must be reachable from that class's help page --
# either a method section on the page itself, or an inherited-method link to a page that has the section.
# Methods spliced in by define_inference_class()/define_design_class() used to appear on no page at all;
# R/fast_roxygenize.R now lists them in roxygen's inherited-method lists. Reads man/*.Rd and the class
# generators only (no fitting), so it is fast.
#
# A method or class that is knowingly not reachable yet is listed, with a reason, in
# rd_component_methods_unlinked_allowlist.csv ("*" in the class column = every class). An entry that no
# longer matches anything fails the test too, so the list stays honest.
library(testthat)
library(EDI)

rd_component_methods_man_dir = function() {
	candidates = c(file.path("..", "..", "man"), file.path("R", "EDI", "man"), "man")
	hit = candidates[dir.exists(candidates) & file.exists(file.path(candidates, "Inference.Rd"))]
	if (length(hit)) hit[[1L]] else NA_character_
}

rd_component_methods_unlinked = function(man_dir, ns = asNamespace("EDI")) {
	rd_files = list.files(man_dir, pattern = "\\.Rd$", full.names = TRUE)
	rd_text = vapply(rd_files, function(f) paste(readLines(f, warn = FALSE), collapse = "\n"), character(1))
	anchors = unique(unlist(regmatches(rd_text,
		gregexpr('(?<=<a id="method-)[^"]+(?="></a>)', rd_text, perl = TRUE)), use.names = FALSE))
	aliases = lapply(rd_text, function(t) regmatches(t, gregexpr("(?<=\\\\alias\\{)[^}]+", t, perl = TRUE))[[1L]])

	exported = getNamespaceExports(ns)
	generators = sort(exported[vapply(exported, function(n) inherits(get(n, envir = ns), "R6ClassGenerator"), logical(1))])
	out = list()
	for (cls in generators) {
		page = which(vapply(aliases, function(a) cls %in% a, logical(1)))
		if (!length(page)) {
			out[[length(out) + 1L]] = data.frame(class = cls, method = "*", stringsAsFactors = FALSE)
			next
		}
		text = rd_text[[page[[1L]]]]
		gen = get(cls, envir = ns)
		methods = character()
		while (inherits(gen, "R6ClassGenerator")) {
			methods = union(methods, names(gen$public_methods))
			gen = gen$get_inherit()
		}
		methods = setdiff(methods, "clone")
		links = regmatches(text, gregexpr("(?<=/html/)[A-Za-z0-9._]+\\.html#method-[^']+(?=')", text, perl = TRUE))[[1L]]
		targets = sub("^.*#method-", "", links)
		targets = targets[targets %in% anchors]
		linked_methods = sub("^[^-]+-", "", targets)
		reachable = paste0(cls, "-", methods) %in% anchors | methods %in% linked_methods
		if (any(!reachable)) {
			out[[length(out) + 1L]] = data.frame(class = cls, method = methods[!reachable], stringsAsFactors = FALSE)
		}
	}
	if (!length(out)) return(data.frame(class = character(), method = character(), stringsAsFactors = FALSE))
	do.call(rbind, out)
}

test_that("every public method of an exported class is on its help page or linked from it", {
	man_dir = rd_component_methods_man_dir()
	skip_if(is.na(man_dir), "man/ source directory not reachable from the test working directory")
	allow = utils::read.csv(test_path("rd_component_methods_unlinked_allowlist.csv"), stringsAsFactors = FALSE)
	expect_true(all(nzchar(allow$reason)))
	expect_true(all(allow$classification %in%
		c("internal", "public-needs-docs", "deliberately-public-undocumented", "broken-page")))

	unlinked = rd_component_methods_unlinked(man_dir)
	allowed = function(cls, meth) {
		any((allow$class == "*" | allow$class == cls) & (allow$method == "*" | allow$method == meth))
	}
	ok = mapply(allowed, unlinked$class, unlinked$method)
	bad = unlinked[!ok, , drop = FALSE]
	expect(nrow(bad) == 0L, paste0(
		nrow(bad), " public method(s) appear on neither their class's help page nor any page it links to ",
		"(rerun R/fast_roxygenize.R, document the method, or add it to rd_component_methods_unlinked_allowlist.csv ",
		"with a reason):\n", paste0("  ", bad$class, "$", bad$method, collapse = "\n")))

	used = vapply(seq_len(nrow(allow)), function(i) {
		any((allow$class[i] == "*" | unlinked$class == allow$class[i]) &
			(allow$method[i] == "*" | unlinked$method == allow$method[i]))
	}, logical(1))
	stale = allow[!used, , drop = FALSE]
	expect(nrow(stale) == 0L, paste0(
		"Stale rd_component_methods_unlinked_allowlist.csv entries (now reachable; delete them):\n",
		paste0("  ", stale$class, "$", stale$method, collapse = "\n")))
})
