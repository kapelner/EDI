# v1.0.7-TODO-132: error, warning and help text must not send a user to the repository's planning files or cite a
# roadmap / decision id. All code and data in the namespace is checked (function bodies and defaults, R6 methods,
# and data such as the class registry, whose notes are pasted into refusal messages and help pages), so a message
# built from several pieces is covered whichever piece holds the reference. Comments are free to cite ids.

internal_reference_pattern = paste("package_metadata", "metadata/", "release_v[0-9]", "future_release_plans",
	"new_feature_plans", "TODO-[0-9]", "DECISION-v[0-9]", sep = "|")

# Text reachable from `x`: character data, and the deparsed code of functions (deparsing without the source reference
# drops the comments), through lists, R6 generators and environments (each visited once).
collect_strings = function(x, seen = new.env(parent = emptyenv())) {
	if (is.character(x)) return(as.character(x))
	if (is.primitive(x)) return(character())
	if (is.function(x) || is.language(x)) return(deparse(x, width.cutoff = 500L, control = NULL))
	if (is.environment(x)) {
		if (isNamespace(x) || identical(x, globalenv()) || identical(x, baseenv()) || identical(x, emptyenv()) ||
				any(vapply(seen$envs, identical, logical(1), x))) return(character())
		seen$envs = c(seen$envs, list(x))
		fields = if (inherits(x, "R6ClassGenerator")) {
			c("public_methods", "private_methods", "active", "public_fields", "private_fields")
		} else ls(x, all.names = TRUE)
		return(unlist(lapply(fields, function(f) collect_strings(x[[f]], seen)), use.names = FALSE))
	}
	if (is.list(x)) return(unlist(lapply(unclass(x), collect_strings, seen), use.names = FALSE))
	character()
}

test_that("the string collector sees messages in functions, R6 methods, lists and defaults", {
	f = function(a = "default metadata/x") stop("see ", "release_v1_0_7.md")
	gen = R6::R6Class("G", public = list(m = function() warning("TODO-12 is open")))
	found = collect_strings(list(f, gen, list(note = "DECISION-v1.0.0-TODO-1")))
	expect_identical(sum(grepl(internal_reference_pattern, found)), 4L)
	commented = eval(parse(text = "function() {\n# TODO-12: a comment may cite an id\n1\n}", keep.source = TRUE))
	expect_false(any(grepl(internal_reference_pattern, collect_strings(commented))))
})

test_that("no string in the package cites an internal file path, roadmap item or decision id", {
	ns = asNamespace("EDI")
	ns$populate_inference_class_registry()
	seen = new.env(parent = emptyenv())
	bad = character()
	n = 0L
	for (nm in ls(ns, all.names = TRUE)) {
		if (nm %in% c(".__NAMESPACE__.", ".__S3MethodsTable__.")) next
		s = collect_strings(get(nm, envir = ns), seen)
		n = n + length(s)
		hit = unique(s[grepl(internal_reference_pattern, s)])
		if (length(hit) > 0L) bad = c(bad, paste0(nm, ": ", substr(hit, 1L, 300L)))
	}
	expect_gt(n, 10000L)
	expect_true(length(bad) == 0L, info = paste(bad, collapse = "\n"))
})
