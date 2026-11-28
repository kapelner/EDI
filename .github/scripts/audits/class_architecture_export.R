# Class-architecture audit, stage 1: export EDI's R6 class graph as JSON.
# Plan: R/package_metadata/new_feature_plans/v1_1_0/class_architecture_audit.md (v1.1.0-TODO-272).
#
# Usage: Rscript class_architecture_export.R <out.json>
#
# Loads the INSTALLED EDI (the audit's prepare stage installs it from the commit; never build EDI
# for this on a developer machine) and introspects the generators instead of parsing the source:
# define_inference_class() / define_design_class() splice component methods in when the class is
# defined, so only the generator knows which level a method comes from. Lazy components put stubs
# on the generator (attribute `inference_lazy_component_stub`); each stub is resolved to the real
# component method through load_inference_component(), so bodies, hashes and calls are the real
# code's.
#
# Output (sorted, deterministic):
#   classes[name]: parent, declared components (resolved), and for each method defined on this
#     level (public / private): origin ("own" or "component"), component, the id of its body in
#     `texts`, and super_only (body is just super$<same>(...) with the same arguments).
#   texts[id]: each distinct method body once: deparsed text (no srcref), line count, the
#     functions / private$ / self$ / super$ members it calls, bare_stop (body is just stop()).
#   mixins[name]: Pattern-1 mixin lists with their contract (EDI_MIXIN_CONTRACTS), method names
#     and the private$ members their methods use.
#   compositions, allowed_collisions: EDI_MIXIN_COMPOSITIONS, EDI_MIXIN_ALLOWED_COLLISIONS.
#   seconds: time taken.
t0 = proc.time()[["elapsed"]]
args = commandArgs(trailingOnly = TRUE)
if (length(args) < 1L) stop("usage: Rscript class_architecture_export.R <out.json>")
out_path = args[[1L]]
suppressPackageStartupMessages(library(EDI))
ns = asNamespace("EDI")
`%||%` = function(a, b) if (is.null(a)) b else a

body_text = function(f) {
	attributes(f) = NULL
	paste(deparse(f, width.cutoff = 500L), collapse = "\n")
}

member_name = function(x) {
	if (is.name(x) || is.character(x)) as.character(x)[1L] else NA_character_
}

walk_calls = function(f) {
	acc = list(fun = character(), private = character(), self = character(), super = character(),
		guarded = character())
	is_private_member = function(x) is.call(x) && length(x) >= 3L && identical(x[[1L]], as.name("$")) &&
		identical(x[[2L]], as.name("private")) && !is.na(member_name(x[[3L]]))
	walk = function(e) {
		if (is.call(e)) {
			fn = e[[1L]]
			if (is.name(fn)) {
				fname = as.character(fn)
				acc$fun <<- c(acc$fun, fname)
				# Optional members, as in test-inference-class-wiring-completeness.R: is.function(private$x),
				# is.null(private$x), exists(...), has_private_method("x").
				if (fname %in% c("is.function", "is.null", "exists") && length(e) >= 2L && is_private_member(e[[2L]])) {
					acc$guarded <<- c(acc$guarded, member_name(e[[2L]][[3L]]))
				}
				if (fname %in% c("has_private_method", "object_has_private_method") && length(e) >= 2L && is.character(e[[length(e)]])) {
					acc$guarded <<- c(acc$guarded, e[[length(e)]])
				}
			} else if (is.call(fn) && length(fn) >= 3L && (identical(fn[[1L]], as.name("$")) || identical(fn[[1L]], as.name("[[")))) {
				obj = fn[[2L]]
				nm = member_name(fn[[3L]])
				if (is.name(obj) && !is.na(nm)) {
					who = as.character(obj)
					if (who %in% c("private", "self", "super")) acc[[who]] <<- c(acc[[who]], nm)
					if (identical(who, "private") && identical(nm, "has_private_method") && length(e) >= 2L && is.character(e[[2L]])) {
						acc$guarded <<- c(acc$guarded, e[[2L]])
					}
				}
			}
			parts = as.list(e)
			for (i in seq_along(parts)) if (is.call(parts[[i]])) walk(parts[[i]])
		}
		invisible(NULL)
	}
	walk(body(f))
	lapply(acc, function(v) sort(unique(v)))
}

strip_braces = function(b) {
	while (is.call(b) && identical(b[[1L]], as.name("{")) && length(b) == 2L) b = b[[2L]]
	b
}

is_super_only = function(f, method) {
	b = strip_braces(body(f))
	if (!is.call(b)) return(FALSE)
	fn = b[[1L]]
	if (!(is.call(fn) && identical(fn[[1L]], as.name("$")) && identical(fn[[2L]], as.name("super")) &&
		identical(member_name(fn[[3L]]), method))) return(FALSE)
	formals_names = names(formals(f)) %||% character()
	call_args = as.list(b)[-1L]
	if (length(call_args) != length(formals_names)) return(FALSE)
	all(vapply(seq_along(call_args), function(i) {
		a = call_args[[i]]
		is.name(a) && (identical(as.character(a), formals_names[i]) || identical(as.character(a), "..."))
	}, logical(1)))
}

is_bare_stop = function(f) {
	b = strip_braces(body(f))
	is.call(b) && identical(b[[1L]], as.name("stop"))
}

# Each distinct body is stored once (component methods repeat in every class that uses them).
TEXTS = new.env(hash = TRUE, parent = emptyenv())
TEXT_INFO = list()
text_id = function(f, method) {
	txt = body_text(f)
	n = nchar(txt, type = "bytes")
	# Environment names are capped at 10,000 bytes: key on length + both ends, then compare texts.
	key = if (n <= 9000L) txt else paste0(n, "\r", substr(txt, 1L, 4000L), "\r", substr(txt, n - 3999L, n))
	ids = get0(key, envir = TEXTS, inherits = FALSE) %||% character()
	for (id in ids) if (identical(TEXT_INFO[[id]]$text, txt)) return(id)
	{
		id = sprintf("t%05d", length(TEXT_INFO) + 1L)
		assign(key, c(ids, id), envir = TEXTS)
		calls = walk_calls(f)
		TEXT_INFO[[id]] <<- list(
			text = txt,
			lines = length(strsplit(txt, "\n", fixed = TRUE)[[1L]]),
			calls = as.list(calls$fun),
			private_calls = as.list(calls$private),
			self_calls = as.list(calls$self),
			super_calls = as.list(calls$super),
			bare_stop = is_bare_stop(f)
		)
	}
	id
}

IMPL_CACHE = new.env(parent = emptyenv())
component_impl = function(comp) {
	if (!exists(comp, envir = IMPL_CACHE, inherits = FALSE)) {
		assign(comp, tryCatch(ns$load_inference_component(comp, class_name = "<class-architecture-audit>"),
			error = function(e) NULL), envir = IMPL_CACHE)
	}
	get(comp, envir = IMPL_CACHE, inherits = FALSE)
}

COMP_TEXT = new.env(parent = emptyenv())
component_method_text = function(comp, slot, method) {
	key = paste(comp, slot, method, sep = "\r")
	if (!exists(key, envir = COMP_TEXT, inherits = FALSE)) {
		cf = tryCatch(ns$get_inference_component(comp)[[slot]][[method]], error = function(e) NULL)
		assign(key, if (is.function(cf)) body_text(cf) else NA_character_, envir = COMP_TEXT)
	}
	get(key, envir = COMP_TEXT, inherits = FALSE)
}

resolve_stub = function(f, slot, method, class_name) {
	comp = attr(f, "inference_lazy_component_stub", exact = TRUE)
	if (is.null(comp)) return(list(f = f, component = NULL, unresolved = FALSE))
	impl = component_impl(comp)
	real = if (is.null(impl)) NULL else impl[[slot]][[method]]
	if (!is.function(real)) return(list(f = f, component = comp, unresolved = TRUE))
	list(f = real, component = comp, unresolved = FALSE)
}

component_slot_names = function(comp_name, slot) {
	comp = tryCatch(ns$get_inference_component(comp_name), error = function(e) NULL)
	if (is.null(comp)) return(character())
	if (identical(slot, "public")) ns$component_public_names(comp) else ns$component_private_names(comp)
}

method_info = function(f, slot, method, class_name, components) {
	r = resolve_stub(f, slot, method, class_name)
	comp = r$component
	if (is.null(comp)) {
		# An eager component method is spliced in as-is: its body equals the component's.
		for (cn in components) {
			if (method %in% component_slot_names(cn, slot)) {
				if (identical(component_method_text(cn, slot, method), body_text(f))) {
					comp = cn
					break
				}
			}
		}
	}
	list(
		origin = if (is.null(comp)) "own" else "component",
		component = comp,
		unresolved = isTRUE(r$unresolved),
		text = text_id(r$f, method),
		super_only = is_super_only(r$f, method)
	)
}

resolved_components = function(g) {
	decl = g$edi_declaration$components %||% character()
	if (!length(decl)) return(character())
	tryCatch(ns$resolve_component_dependencies(decl), error = function(e) decl)
}

names_all = ls(ns, all.names = TRUE)
gen_names = names_all[vapply(names_all, function(n) {
	inherits(get0(n, envir = ns, inherits = FALSE), "R6ClassGenerator")
}, logical(1))]

classes = list()
for (n in sort(gen_names)) {
	g = get(n, envir = ns, inherits = FALSE)
	if (!identical(g$classname, n)) next   # an alias of another generator
	comps = resolved_components(g)
	methods = list()
	for (slot in c("public", "private")) {
		fl = if (identical(slot, "public")) g$public_methods else g$private_methods
		fl = Filter(is.function, fl %||% list())
		out = list()
		for (m in sort(names(fl))) out[[m]] = method_info(fl[[m]], slot, m, n, comps)
		methods[[slot]] = out
	}
	parent = g$get_inherit()
	classes[[n]] = list(
		parent = if (is.null(parent)) NULL else parent$classname,
		declared = !is.null(g$edi_declaration),
		components = as.list(sort(comps)),
		declared_components = as.list(g$edi_declaration$components %||% character()),
		active = as.list(sort(names(g$active %||% list()))),
		methods = methods
	)
}

contracts = get0("EDI_MIXIN_CONTRACTS", envir = ns, inherits = FALSE) %||% list()
mixins = list()
for (mn in sort(names(contracts))) {
	mx = get0(mn, envir = ns, inherits = FALSE)
	ct = contracts[[mn]]
	entry = list(file = ct$file %||% "", contract_methods = as.list(ct$private_methods %||% character()),
		contract_state = as.list(ct$private_state %||% character()), exists = is.list(mx))
	if (is.list(mx)) {
		pub = Filter(is.function, mx$public %||% list())
		priv_all = mx$private %||% list()
		priv = Filter(is.function, priv_all)
		used = character()
		guarded = character()
		for (f in c(pub, priv)) {
			wc = walk_calls(f)
			used = c(used, wc$private)
			guarded = c(guarded, wc$guarded)
		}
		entry$private_guarded = as.list(sort(unique(guarded)))
		entry$public = as.list(sort(names(pub)))
		entry$private = as.list(sort(names(priv)))
		entry$private_fields = as.list(sort(setdiff(names(priv_all), names(priv))))
		entry$private_used = as.list(sort(unique(used)))   # as.list: auto_unbox would turn one name into a string
	}
	mixins[[mn]] = entry
}

as_named = function(x) if (length(x)) x else structure(list(), names = character())
res = list(
	edi_version = as.character(utils::packageVersion("EDI")),
	classes = as_named(classes),
	texts = as_named(TEXT_INFO),
	mixins = as_named(mixins),
	compositions = as_named(lapply(get0("EDI_MIXIN_COMPOSITIONS", envir = ns, inherits = FALSE) %||% list(), as.list)),
	allowed_collisions = as_named(lapply(get0("EDI_MIXIN_ALLOWED_COLLISIONS", envir = ns, inherits = FALSE) %||% list(),
		function(x) list(public = as.list(x$public %||% character()), private = as.list(x$private %||% character())))),
	seconds = round(proc.time()[["elapsed"]] - t0, 2)
)
jsonlite::write_json(res, out_path, auto_unbox = TRUE, null = "null", pretty = FALSE, digits = NA)
cat(sprintf("exported %d classes and %d mixins in %.1f s\n", length(classes), length(mixins), res$seconds))
