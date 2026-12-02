# v1.1.0-TODO-272 (DECISION-v1.1.0-TODO-272h, ruled 2026-11-29): every exported R6 class's own help page
# documents its constructor, `<Class>$new()`, with the arguments that class actually takes. A constructor
# written in a component or an abstract parent is documented on the concrete class's page too (an
# `@R6method <Class>$initialize` block, or a documented pass-through `initialize` for a plain
# `R6::R6Class(inherit = <abstract>)` child); a link to another class's `initialize` is not enough.

rd_constructor_man_dir = function() {
	candidates = c(file.path("..", "..", "man"), file.path("R", "EDI", "man"), "man")
	hit = candidates[dir.exists(candidates) & file.exists(file.path(candidates, "Inference.Rd"))]
	if (length(hit)) hit[[1L]] else NA_character_
}

# Argument names in the `\preformatted{<Class>$new(...)}` usage of the page's own `$new()` section,
# or NULL when the page has no such section.
rd_constructor_usage_args = function(lines, cls) {
	start = which(lines == paste0("\\subsection{\\code{", cls, "$new()}}{"))
	if (!length(start)) return(NULL)
	usage = grep(paste0("\\preformatted{", cls, "$new("), lines, fixed = TRUE)
	usage = usage[usage > start[1L]][1L]
	if (is.na(usage)) return(NULL)
	end = usage
	while (!grepl(")}", lines[end], fixed = TRUE)) end = end + 1L
	text = paste(lines[usage:end], collapse = " ")
	text = sub(paste0(".*\\Q", cls, "$new(\\E"), "", text, perl = TRUE)
	text = sub("\\)\\}\\s*$", "", text)
	if (!nzchar(trimws(text))) return(character())
	parts = trimws(strsplit(text, ",(?![^(]*\\))", perl = TRUE)[[1L]])
	sub("\\s*=.*$", "", parts[nzchar(parts)])
}

rd_constructor_documented_args = function(lines, cls) {
	start = which(lines == paste0("\\subsection{\\code{", cls, "$new()}}{"))[1L]
	end = grep("^\\\\if\\{html\\}\\{\\\\out\\{<hr>\\}\\}", lines)
	end = end[end > start][1L]
	if (is.na(end)) end = length(lines)
	sec = lines[start:end]
	# roxygen writes each argument at exactly six spaces; deeper \\item lines are nested lists in an argument's text.
	top = grep("^      \\\\item\\{\\\\code\\{", sec, value = TRUE)
	sub("^      \\\\item\\{\\\\code\\{([^}]+)\\}\\}.*$", "\\1", top)
}

test_that("every exported class's help page documents its own $new() and every argument", {
	man_dir = rd_constructor_man_dir()
	skip_if(is.na(man_dir), "man/ source directory not reachable from the test working directory")
	ns = asNamespace("EDI")
	exported = getNamespaceExports("EDI")
	generators = exported[vapply(exported, function(x) inherits(get(x, envir = ns), "R6ClassGenerator"), logical(1))]
	missing = character()
	mismatched = character()
	for (cls in sort(generators)) {
		rd = file.path(man_dir, paste0(cls, ".Rd"))
		if (!file.exists(rd)) next
		lines = readLines(rd, warn = FALSE)
		usage_args = rd_constructor_usage_args(lines, cls)
		if (is.null(usage_args)) {
			missing = c(missing, cls)
			next
		}
		documented = rd_constructor_documented_args(lines, cls)
		if (!setequal(usage_args, documented)) {
			mismatched = c(mismatched, sprintf("%s: usage [%s] vs documented [%s]", cls,
				paste(usage_args, collapse = ", "), paste(documented, collapse = ", ")))
		}
	}
	expect(length(missing) == 0L, paste0(
		"Exported classes whose help page has no own `$new()` section (document the constructor on the class's ",
		"page; see the header of this file):\n", paste0("  ", missing, collapse = "\n")))
	expect(length(mismatched) == 0L, paste0(
		"`$new()` usage and Arguments disagree:\n", paste0("  ", mismatched, collapse = "\n")))
})

# A method pinned from another class (`name = Other$public_methods$name,`) is not a function literal, so
# roxygen attaches a `#'` block written on it to the NEXT method in the list -- usually `initialize`, whose
# `$new()` section then opened with the pinned method's text (25 such blocks, fixed 2026-11-29). Keep the
# text as plain `#` comments there, or document the method with an `@R6method <Class>$<name>` block.
test_that("no roxygen block sits on a pinned (non-function) R6 method", {
	man_dir = rd_constructor_man_dir()
	skip_if(is.na(man_dir), "man/ source directory not reachable from the test working directory")
	r_dir = file.path(man_dir, "..", "R")
	skip_if(!dir.exists(r_dir), "R/ source directory not reachable")
	pin_re = "^\\s+[A-Za-z_.][A-Za-z0-9_.]*\\s*=\\s*[A-Za-z_][A-Za-z0-9_.]*\\$(public_methods|private_methods)\\$\\S+?\\s*,?\\s*$"
	offenders = character()
	for (f in list.files(r_dir, pattern = "\\.R$", full.names = TRUE)) {
		lines = readLines(f, warn = FALSE)
		pins = grep(pin_re, lines, perl = TRUE)
		pins = pins[pins > 1L]
		bad = pins[grepl("^\\s+#'", lines[pins - 1L])]
		if (length(bad)) offenders = c(offenders, paste0(basename(f), ":", bad, ": ", trimws(lines[bad])))
	}
	expect(length(offenders) == 0L, paste0(
		"Roxygen blocks on pinned methods (they land on the next method's help section; use plain `#` ",
		"comments or an @R6method block):\n", paste0("  ", offenders, collapse = "\n")))
})

# v1.1.0-TODO-276: every documented method of an exported class says what it returns, and every exported
# class except the legacy IVWC classes and InferenceRandCustom has an example. The Returns check covers the
# class's own method sections, `$new()` included (man-roxygen/return-new.R), and every inherited-method
# section the page links to on another page (e.g. Inference.Rd, InferenceAsympLik.Rd), since that is where
# a reader of the exported page lands. Only roxygen's generated `clone()` is exempt.
rd_method_section_has_returns = function(lines, cls, method) {
	starts = grep(paste0("^\\\\subsection\\{\\\\code\\{", cls, "\\$[A-Za-z0-9_.]+\\(\\)\\}\\}\\{$"), lines)
	s = starts[grepl(paste0("$", method, "()}}{"), lines[starts], fixed = TRUE)]
	if (!length(s)) return(NA)
	s = s[[1L]]
	hr = grep("^\\\\if\\{html\\}\\{\\\\out\\{<hr>\\}\\}", lines)
	e = min(c(hr[hr > s], starts[starts > s], length(lines)))
	any(grepl("\\subsection{Returns}", lines[s:e], fixed = TRUE))
}

test_that("every method section of an exported class, and every inherited section it links to, has a Returns subsection", {
	man_dir = rd_constructor_man_dir()
	skip_if(is.na(man_dir), "man/ source directory not reachable from the test working directory")
	ns = asNamespace("EDI")
	exported = getNamespaceExports("EDI")
	generators = exported[vapply(exported, function(x) inherits(get(x, envir = ns), "R6ClassGenerator"), logical(1))]
	page_cache = new.env(parent = emptyenv())
	page_lines = function(cls) {
		if (is.null(page_cache[[cls]])) {
			rd = file.path(man_dir, paste0(cls, ".Rd"))
			page_cache[[cls]] = if (file.exists(rd)) readLines(rd, warn = FALSE) else character()
		}
		page_cache[[cls]]
	}
	missing = character()
	checked = character()
	for (cls in sort(generators)) {
		lines = page_lines(cls)
		if (!length(lines)) next
		starts = grep(paste0("^\\\\subsection\\{\\\\code\\{", cls, "\\$[A-Za-z0-9_.]+\\(\\)\\}\\}\\{$"), lines)
		for (s in starts) {
			method = sub(".*\\$([A-Za-z0-9_.]+)\\(\\).*", "\\1", lines[s])
			if (method == "clone") next
			if (!isTRUE(rd_method_section_has_returns(lines, cls, method))) missing = c(missing, paste0(cls, "$", method, "()"))
		}
		# Inherited-method links: <a href='../../EDI/html/<Base>.html#method-<Base>-<method>'>
		links = regmatches(lines, regexpr("html/[A-Za-z0-9_.]+\\.html#method-[A-Za-z0-9_.]+-[A-Za-z0-9_.]+'", lines))
		for (lk in unique(links)) {
			base = sub("^html/([A-Za-z0-9_.]+)\\.html#.*$", "\\1", lk)
			method = sub(paste0("^.*#method-", base, "-([A-Za-z0-9_.]+)'$"), "\\1", lk)
			key = paste0(base, "$", method, "()")
			if (base == cls || method == "clone" || key %in% checked) next
			checked = c(checked, key)
			has = rd_method_section_has_returns(page_lines(base), base, method)
			if (!isTRUE(has)) missing = c(missing, paste0(key, if (is.na(has)) " (linked, but no such section)" else " (inherited)"))
		}
	}
	expect(length(missing) == 0L, paste0(
		"Method sections with no Returns (add @return or a man-roxygen/return-*.R @template):\n",
		paste0("  ", unique(missing), collapse = "\n")))
})

test_that("every exported class except the legacy IVWC classes has an example", {
	man_dir = rd_constructor_man_dir()
	skip_if(is.na(man_dir), "man/ source directory not reachable from the test working directory")
	ns = asNamespace("EDI")
	exported = getNamespaceExports("EDI")
	generators = exported[vapply(exported, function(x) inherits(get(x, envir = ns), "R6ClassGenerator"), logical(1))]
	generators = generators[!grepl("IVWC$", generators) & generators != "InferenceRandCustom"]
	missing = character()
	for (cls in sort(generators)) {
		rd = file.path(man_dir, paste0(cls, ".Rd"))
		if (file.exists(rd) && !any(grepl("^\\\\examples\\{", readLines(rd, warn = FALSE)))) missing = c(missing, cls)
	}
	expect(length(missing) == 0L, paste0("Exported classes with no \\examples{}:\n", paste0("  ", missing, collapse = "\n")))
})
