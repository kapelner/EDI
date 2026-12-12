# v1.1.0-TODO-272: every public method of an exported R6 class must be reachable from that class's help page --
# either a method section on the page itself, or an inherited-method link to a page that has the section.
# Methods spliced in by define_inference_class()/define_design_class() used to appear on no page at all;
# R/fast_roxygenize.R now lists them in roxygen's inherited-method lists. Reads man/*.Rd and the class
# generators only (no fitting), so it is fast.
#
# A method or class that is knowingly not reachable yet is listed, with a reason, in
# rd_component_methods_unlinked_allowlist.csv ("*" in the class column = every class). An entry that no
# longer matches anything fails the test too, so the list stays honest.
#
# Every link must also point at the RIGHT section: the linked class's section must describe the function
# the class actually runs (lazy component stubs resolved with load_inference_component(), as at run
# time). It does when the two functions are the same code (identical formals and body, or the same srcref
# file and line), the class's function is a thin wrapper of the linked one, or the linked class is an R6
# ancestor whose method is an abstract stop() contract -- the rule R/fast_roxygenize.R itself uses to
# choose the link (r6_page_describes() in R/r6_method_link_rules.R, sourced here). A link to
# the wrong class's section (e.g. a quantile class's compute_rand_confidence_interval linked to
# InferenceRandCI's generic one, fixed 2026-11-28) fails and cannot be allowlisted: fix the generator.
library(testthat)
library(EDI)

rd_component_methods_man_dir = function() {
	candidates = c(file.path("..", "..", "man"), file.path("R", "EDI", "man"), "man")
	hit = candidates[dir.exists(candidates) & file.exists(file.path(candidates, "Inference.Rd"))]
	if (length(hit)) hit[[1L]] else NA_character_
}

# R/r6_method_link_rules.R sits next to R/fast_roxygenize.R, two levels above man/.
rd_component_methods_link_rules = function(man_dir) {
	path = file.path(man_dir, "..", "..", "r6_method_link_rules.R")
	if (!file.exists(path)) return(NULL)
	rules = new.env(parent = baseenv())
	sys.source(path, envir = rules)
	rules
}

# A `resolve` hook for the shared rules: a lazy component stub becomes the component's function as
# load_inference_component() returns it for `class_name`. NULL when it cannot be resolved; an error
# (e.g. a component whose optional package is not installed) propagates to the caller.
rd_component_methods_resolver = function(class_name, ns) {
	function(fn, name, gen, slot = "public") {
		depth = 0L
		while (is.function(fn) && depth < 10L) {
			comp = attr(fn, "inference_lazy_component_stub", exact = TRUE)
			if (is.null(comp)) return(fn)
			fn = ns$load_inference_component(comp, class_name = class_name)[[slot]][[name]]
			depth = depth + 1L
		}
		if (is.function(fn)) fn else NULL
	}
}

# Where method `name` of generator `gen` comes from, for messages: the defining class level and, for a
# lazy component stub, the component and its source object.
rd_component_methods_origin = function(gen, name, ns) {
	while (inherits(gen, "R6ClassGenerator")) {
		fn = gen$public_methods[[name]]
		if (!is.null(fn)) {
			comp = attr(fn, "inference_lazy_component_stub", exact = TRUE)
			if (is.null(comp)) {
				ref = utils::getSrcref(fn)
				where = if (is.null(ref)) "" else sprintf(" (%s:%s)", utils::getSrcFilename(ref), utils::getSrcLocation(ref))
				return(paste0("the version in ", gen$classname, "'s generator", where))
			}
			src = tryCatch(ns$get_inference_component(comp)$source_name, error = function(e) NULL)
			return(sprintf("component %s (source %s), spliced into %s", comp, if (is.character(src)) src else "?",
				gen$classname))
		}
		gen = gen$get_inherit()
	}
	"no function"
}

rd_component_methods_check = function(man_dir, rules, ns = asNamespace("EDI")) {
	rd_files = list.files(man_dir, pattern = "\\.Rd$", full.names = TRUE)
	# Roxygen writes at most one anchor, alias or method link per line, so match line by line (a regex over
	# whole pages with regmatches() was most of this test's runtime).
	rd_lines = lapply(rd_files, readLines, warn = FALSE)
	line_matches = function(lines, pattern) {
		hit = regexpr(pattern, lines, perl = TRUE)
		regmatches(lines, hit)
	}
	all_lines = unlist(rd_lines, use.names = FALSE)
	anchors = unique(line_matches(all_lines[grepl('<a id="method-', all_lines, fixed = TRUE)],
		'(?<=<a id="method-)[^"]+(?="></a>)'))
	aliases = lapply(rd_lines, function(l) line_matches(l[startsWith(l, "\\alias{")], "(?<=\\\\alias\\{)[^}]+"))
	link_lines = lapply(rd_lines, function(l) l[grepl("html#method-", l, fixed = TRUE)])

	exported = getNamespaceExports(ns)
	generators = sort(exported[vapply(exported, function(n) inherits(get(n, envir = ns), "R6ClassGenerator"), logical(1))])

	# The function class `cls` runs as `name` (cached; list(fn = NULL, error = msg) when loading fails).
	fn_cache = new.env(parent = emptyenv())
	class_function = function(cls, name) {
		key = paste0(cls, "$", name)
		hit = get0(key, envir = fn_cache, inherits = FALSE)
		if (!is.null(hit)) return(hit)
		gen = get0(cls, envir = ns, inherits = FALSE)
		res = if (!inherits(gen, "R6ClassGenerator")) {
			list(fn = NULL, error = NULL)
		} else {
			tryCatch(list(fn = rules$r6_generator_public_function(gen, name,
				resolve = rd_component_methods_resolver(cls, ns)), error = NULL),
				error = function(e) list(fn = NULL, error = conditionMessage(e)))
		}
		assign(key, res, envir = fn_cache)
		res
	}
	describes = function(cls, gen, name, target) {
		mine = class_function(cls, name)
		theirs = class_function(target, name)
		# A component that cannot load here (optional package missing) cannot be compared: not checked.
		if (!is.null(mine$error) || !is.null(theirs$error)) return(NA_character_)
		a = mine$fn
		b = theirs$fn
		if (is.null(a)) return(sprintf("%s has no function for it", cls))
		if (is.null(b)) return(sprintf("%s's generator has no function for it", target))
		if (rules$r6_page_describes(a, name, gen, target, b, resolve = rd_component_methods_resolver(cls, ns))) {
			return(NA_character_)
		}
		how = if (!identical(formals(a), formals(b))) "different formals" else "same formals, different body"
		sprintf("%s runs %s; %s documents %s: %s, %s's is not a thin wrapper of it, and %s's is not an abstract contract of an ancestor",
			cls, rd_component_methods_origin(gen, name, ns), target,
			rd_component_methods_origin(get(target, envir = ns), name, ns), how, cls, target)
	}

	unlinked = list()
	wrong = list()
	for (cls in generators) {
		page = which(vapply(aliases, function(a) cls %in% a, logical(1)))
		if (!length(page)) {
			unlinked[[length(unlinked) + 1L]] = data.frame(class = cls, method = "*", stringsAsFactors = FALSE)
			next
		}
		text = link_lines[[page[[1L]]]]
		gen = get(cls, envir = ns)
		methods = character()
		g = gen
		while (inherits(g, "R6ClassGenerator")) {
			methods = union(methods, names(g$public_methods))
			g = g$get_inherit()
		}
		methods = setdiff(methods, "clone")
		links = unlist(regmatches(text, gregexpr("(?<=/html/)[A-Za-z0-9._]+\\.html#method-[^']+(?=')", text, perl = TRUE)),
			use.names = FALSE)
		targets = unique(sub("^.*#method-", "", links))
		targets = targets[targets %in% anchors]
		target_class = sub("-.*$", "", targets)
		linked_methods = sub("^[^-]+-", "", targets)
		# Links into another class's section for one of this class's methods: check the target.
		check = linked_methods %in% methods & target_class != cls
		for (i in which(check)) {
			why = describes(cls, gen, linked_methods[[i]], target_class[[i]])
			if (!is.na(why)) {
				wrong[[length(wrong) + 1L]] = data.frame(class = cls, method = linked_methods[[i]],
					target = target_class[[i]], why = why, stringsAsFactors = FALSE)
			}
		}
		# A wrong link still counts as a link here: it is reported once, as wrong, not also as unlinked.
		reachable = paste0(cls, "-", methods) %in% anchors | methods %in% linked_methods
		if (any(!reachable)) {
			unlinked[[length(unlinked) + 1L]] = data.frame(class = cls, method = methods[!reachable], stringsAsFactors = FALSE)
		}
	}
	empty = data.frame(class = character(), method = character(), stringsAsFactors = FALSE)
	list(
		unlinked = if (length(unlinked)) do.call(rbind, unlinked) else empty,
		wrong = if (length(wrong)) do.call(rbind, wrong) else cbind(empty, target = character(), why = character())
	)
}

test_that("every public method of an exported class is on its help page or linked from it", {
	man_dir = rd_component_methods_man_dir()
	skip_if(is.na(man_dir), "man/ source directory not reachable from the test working directory")
	rules = rd_component_methods_link_rules(man_dir)
	skip_if(is.null(rules), "R/r6_method_link_rules.R (next to R/fast_roxygenize.R) not reachable")
	allow = utils::read.csv(test_path("rd_component_methods_unlinked_allowlist.csv"), stringsAsFactors = FALSE)
	expect_true(all(nzchar(allow$reason)))
	expect_true(all(allow$classification %in%
		c("internal", "public-needs-docs", "deliberately-public-undocumented", "broken-page")))

	res = rd_component_methods_check(man_dir, rules)
	unlinked = res$unlinked
	allowed = function(cls, meth) {
		any((allow$class == "*" | allow$class == cls) & (allow$method == "*" | allow$method == meth))
	}
	ok = mapply(allowed, unlinked$class, unlinked$method)
	bad = unlinked[!ok, , drop = FALSE]
	expect(nrow(bad) == 0L, paste0(
		nrow(bad), " public method(s) appear on neither their class's help page nor any page it links to ",
		"(rerun R/fast_roxygenize.R, document the method, or add it to rd_component_methods_unlinked_allowlist.csv ",
		"with a reason):\n", paste0("  ", bad$class, "$", bad$method, collapse = "\n")))

	wrong = res$wrong
	expect(nrow(wrong) == 0L, paste0(
		nrow(wrong), " help-page link(s) point at another class's section that does not describe the function ",
		"the class runs (fix the link choice in R/fast_roxygenize.R and regenerate man/; not allowlistable):\n",
		paste0("  ", wrong$class, "$", wrong$method, " -> ", wrong$target, "$", wrong$method, ": ", wrong$why,
			collapse = "\n")))

	used = vapply(seq_len(nrow(allow)), function(i) {
		any((allow$class[i] == "*" | unlinked$class == allow$class[i]) &
			(allow$method[i] == "*" | unlinked$method == allow$method[i]))
	}, logical(1))
	stale = allow[!used, , drop = FALSE]
	expect(nrow(stale) == 0L, paste0(
		"Stale rd_component_methods_unlinked_allowlist.csv entries (now reachable; delete them):\n",
		paste0("  ", stale$class, "$", stale$method, collapse = "\n")))
})
