options(keep.source = TRUE)

# The committed man/*.Rd files come from one exact roxygen2 commit, pinned as
# ROXYGEN2_REF in .github/workflows/audit.yml (the single record of it). Any
# other roxygen2, CRAN or upstream included, rewrites many Rd files while
# reporting the same version, and scripts/pre-push would commit that drift. So
# stop on a known wrong commit. A roxygen2 installed from a local source tree
# has no RemoteSha and cannot be checked: print a note (a message, not a
# warning, since scripts/pre-push aborts on any warning). EDI_ROXYGEN2_ANY=true
# skips the check (for deliberately trying a new roxygen2 before moving the pin).
local({
	if (identical(tolower(Sys.getenv("EDI_ROXYGEN2_ANY")), "true")) return(invisible())
	audit_yml = file.path("..", ".github", "workflows", "audit.yml")
	if (!file.exists(audit_yml)) {
		message("fast_roxygenize.R: note: ", audit_yml, " not found (run from R/); roxygen2 commit not checked")
		return(invisible())
	}
	pin_line = grep("^\\s*ROXYGEN2_REF:", readLines(audit_yml, warn = FALSE), value = TRUE)[1]
	if (is.na(pin_line)) stop("fast_roxygenize.R: no ROXYGEN2_REF line in ", audit_yml, call. = FALSE)
	ref = trimws(sub("^\\s*ROXYGEN2_REF:\\s*", "", pin_line))
	pinned_sha = sub("^.*@", "", ref)
	install_cmd = sprintf("Rscript -e 'remotes::install_github(\"%s\")'", ref)
	if (!requireNamespace("roxygen2", quietly = TRUE)) {
		stop("fast_roxygenize.R: roxygen2 is not installed. Install the pinned commit:\n  ", install_cmd, call. = FALSE)
	}
	have_sha = packageDescription("roxygen2")$RemoteSha
	if (is.null(have_sha) || !nzchar(have_sha)) {
		message("fast_roxygenize.R: note: installed roxygen2 has no RemoteSha, so it can't be checked against the pin ",
			ref, ". If the Rd diff is large, install the pinned commit:\n  ", install_cmd)
	} else if (!identical(have_sha, pinned_sha)) {
		stop("fast_roxygenize.R: installed roxygen2 is commit ", have_sha, " but the committed Rd files come from ",
			ref, " (ROXYGEN2_REF in .github/workflows/audit.yml). Install it:\n  ", install_cmd,
			"\n(or set EDI_ROXYGEN2_ANY=true to run anyway)", call. = FALSE)
	}
})

load_source_with_filenames = function(path) {
	env = new.env(parent = globalenv())
	methods::setPackageName("roxygen_devtest", env)

	deps = desc::desc_get_deps(path)
	pkgs = deps$package[deps$type %in% c("Depends", "Imports") & deps$package != "R"]
	lapply(pkgs, require, character.only = TRUE)

	lapply(roxygen2:::package_files(path), sys.source, envir = env, keep.source = TRUE)
	env
}

.fast_roxygenize_package_name = desc::desc_get("Package", file = file.path("EDI", "DESCRIPTION"))[[1]]

# `methods$file[1]` (the old heuristic below) picks whichever method happens to
# be first in the merged public/private list. When a class composes in mixin
# methods via `c(SomeMixin$public, list(...))`, the mixin's methods (sourced
# from a DIFFERENT file) sort first, so `methods$file[1]` names the mixin's
# file instead of the class's own file -- every method actually documented in
# the class's own file then gets filtered OUT (roxygen2 reports their doc
# blocks as "Cannot find matching R6 method"), while the undocumented mixin
# methods get kept and flagged as "Undocumented R6 method". `block$file` -- the
# file of the class-level roxygen block right above `R6::R6Class(...)` -- is
# the reliable source of truth for which file a class "belongs to", so stash
# it from `object_defaults.r6class` (which has the block in scope) and prefer
# it in `extract_r6_methods` (which only receives the class generator).
.fast_roxygenize_current_block_file = new.env(parent = emptyenv())

original_object_defaults_r6class = roxygen2:::object_defaults.r6class
patched_object_defaults_r6class = function(x, block) {
	assign("file", block$file, envir = .fast_roxygenize_current_block_file)
	# Recorded for the component-method index below: a class whose block is
	# @noRd or @rdname'd into another topic has no page of its own to link to.
	assign("own_page", !roxygen2:::block_has_tags(block, c("noRd", "rdname")), envir = .fast_roxygenize_current_block_file)
	original_object_defaults_r6class(x, block)
}
# `object_defaults` dispatches via UseMethod(), which resolves `object_defaults.r6class`
# through roxygen2's internal `.__S3MethodsTable__.`, NOT via a plain namespace lookup --
# so the namespace binding below must be patched together with the S3 methods table entry,
# or dispatch keeps calling the original (unpatched) method.
unlockBinding("object_defaults.r6class", asNamespace("roxygen2"))
assign("object_defaults.r6class", patched_object_defaults_r6class, envir = asNamespace("roxygen2"))
lockBinding("object_defaults.r6class", asNamespace("roxygen2"))

s3_methods_table = get(".__S3MethodsTable__.", envir = asNamespace("roxygen2"))
unlockBinding("object_defaults.r6class", s3_methods_table)
assign("object_defaults.r6class", patched_object_defaults_r6class, envir = s3_methods_table)
lockBinding("object_defaults.r6class", s3_methods_table)

# `@R6method Class$method` blocks (see rd-r6-external.R) intentionally match by
# NAME ONLY, regardless of which file the target method's srcref points to --
# that's the whole point for methods composed via define_inference_class() or
# pinned via `Source$public_methods$x`, whose srcref stays wherever they were
# originally defined (routinely a different file than the composing class).
# The file-scoping exclusion below would otherwise strip those methods out of
# methods_df before @R6method's name lookup ever runs. So before the exclusion
# runs, pre-scan every source file under EDI/R for `#' @R6method Class$method`
# tags and build a lookup of exactly which (class, method-name) pairs are
# explicitly targeted -- those specific methods are exempted from the file
# filter, without opening it up package-wide (which produced ~7900 warnings:
# nearly every harvested-component method that has genuinely never been
# documented for ANY composing class became visible as "Undocumented R6
# method" for EVERY class that composes it, not just the one(s) actually
# converted to @R6method).
.fast_roxygenize_r6method_targets = local({
	files = list.files(file.path("EDI", "R"), pattern = "\\.R$", full.names = TRUE)
	targets = new.env(parent = emptyenv())
	tag_re = "^\\s*#'\\s*@R6method\\s+([A-Za-z0-9._]+)\\$([A-Za-z0-9._]+)\\s*$"
	for (f in files) {
		lines = readLines(f, warn = FALSE)
		hits = grep(tag_re, lines, value = TRUE)
		if (!length(hits)) next
		m = regmatches(hits, regexec(tag_re, hits))
		for (parts in m) {
			cls = parts[2]; meth = parts[3]
			existing = if (exists(cls, envir = targets, inherits = FALSE)) get(cls, envir = targets, inherits = FALSE) else character(0)
			assign(cls, union(existing, meth), envir = targets)
		}
	}
	targets
})

# Lazy-loaded inference mixin components (see `combine_component_slot()` /
# `lazy_component_public_stub()` / `lazy_component_private_stub()` in
# R/mixin_contracts.R) install placeholder dispatch functions in place of a
# component's real methods when that component's `load_policy` is "lazy" (the
# overwhelming majority of them). Building the stub reassigns its body via
# `body(fn) <- substitute(...)`, which R silently strips the function's `srcref`
# attribute for (verified: `body<-` clears `srcref` whenever the body no longer
# matches the parsed source text). roxygen2's own (unpatched)
# `extract_r6_methods()` calls `utils::getSrcref()` on every public method of
# every R6 class it documents and `cli_abort()`s the ENTIRE `roxygenize()` run --
# not just that one class -- the moment any single method lacks a srcref. Since
# most inference mixin components are lazy, this aborts on the first
# `define_inference_class(...)`-built class roxygen2 happens to process that
# both (a) composes a lazy component and (b) doesn't override every one of that
# component's methods.
#
# The real implementation each stub dispatches to already has its own srcref
# and gets documented wherever it is genuinely (literally) defined -- the
# component's owning class (e.g. `InferenceRandBootstrap` for the
# `RandomizationBootstrap` component). The stub itself carries no documentation
# content of its own to lose, so it is correct -- not just a workaround -- to
# drop it from the method list roxygen2 sees for the *composing* class, rather
# than trying to force the component to load eagerly just to borrow a srcref
# (which would defeat the entire point of lazy loading: `combine_component_slot()`
# runs at class-definition time, i.e. package load time, so eagerly resolving a
# real srcref there would load every lazy component for every class that uses it
# on every package load, not just during documentation builds).
strip_lazy_component_stubs = function(x) {
	if (is.null(x$public_methods) || length(x$public_methods) == 0L) {
		return(NULL)
	}
	lazy_stub_names = names(x$public_methods)[vapply(x$public_methods, function(m) {
		is.function(m) && !is.null(attr(m, "inference_lazy_component_stub", exact = TRUE))
	}, logical(1))]
	if (length(lazy_stub_names) == 0L) {
		return(NULL)
	}
	original_public_methods = x$public_methods
	x$public_methods = original_public_methods[setdiff(names(original_public_methods), lazy_stub_names)]
	original_public_methods
}

original_extract_r6_methods = roxygen2:::extract_r6_methods
patched_extract_r6_methods = function(x) {
	restore_public_methods = strip_lazy_component_stubs(x)
	if (!is.null(restore_public_methods)) {
		on.exit(x$public_methods <- restore_public_methods, add = TRUE)
	}
	methods = original_extract_r6_methods(x)
	block_file = if (exists("file", envir = .fast_roxygenize_current_block_file, inherits = FALSE)) {
		get("file", envir = .fast_roxygenize_current_block_file, inherits = FALSE)
	} else {
		NA_character_
	}
	# `block$file` is an absolute path, but `methods$file` (from
	# `extract_r6_methods`) only stores the basename -- match on basename,
	# same as roxygen2's own `find_method_for_tag()` does.
	class_file = if (!is.na(block_file) && any(methods$file == basename(block_file), na.rm = TRUE)) {
		basename(block_file)
	} else if (!("initialize" %in% methods$name)) {
		methods$file[1]
	} else {
		methods$file[match("initialize", methods$name)]
	}
	if (is.na(class_file)) {
		record_r6_documented_methods(x, methods$name)
		return(methods)
	}
	classname = x$classname
	r6method_names = if (!is.null(classname) && exists(classname, envir = .fast_roxygenize_r6method_targets, inherits = FALSE)) {
		get(classname, envir = .fast_roxygenize_r6method_targets, inherits = FALSE)
	} else {
		character(0)
	}
	methods = methods[is.na(methods$file) | methods$file == class_file | methods$name %in% r6method_names, , drop = FALSE]
	record_r6_documented_methods(x, methods$name)
	methods
}

# ---------------------------------------------------------------------------
# Component methods on the composing class's page (v1.1.0-TODO-272).
#
# The two filters above (strip_lazy_component_stubs() and the own-file filter
# in patched_extract_r6_methods()) keep each component method's section on the
# ONE page that defines it (InferenceAsympLik, InferenceJackknife, ...). Their
# side effect: a class that gets those methods by splicing components in via
# define_inference_class()/define_design_class() listed them nowhere -- no
# section, no "inherited" entry, no link. Roxygen's inherited-method list only
# walks the R6 parent chain.
#
# The fix keeps the filters and extends the inherited-method list instead:
# every public method of the class that has no section on its own page is
# listed, under roxygen's own inherited-methods rendering, as coming from the
# class whose page DOES have a section for that exact function (same srcref
# file and line, lazy stubs resolved through the component registry). R6
# parent-chain entries that point at a parent page without a section for the
# method are re-pointed the same way. When no page documents that exact
# function (an undocumented class-specific override), the link falls back by
# name to the nearest R6 ancestor documenting the method, else to an inference
# component's source class (the generic contract). Methods documented on no
# page are left as roxygen had them (R/EDI/tests/testthat/
# test-rd-component-methods-linked.R and its allowlist CSV list them). Added
# groups render as "+ inherited public methods from <Source>", after the real
# R6 chain, sources in alphabetical order, names ascending within a group.
#
# patched_extract_r6_methods() runs for every R6 block at parse time, before
# any Rd is formatted, so by the time r6_extract_inherited_methods() runs the
# index below holds every class's documented-method set.
.fast_roxygenize_r6_index = new.env(parent = emptyenv())

record_r6_documented_methods = function(x, method_names) {
	classname = x$classname
	if (is.null(classname) || is.na(classname)) return(invisible())
	own_page = get0("own_page", envir = .fast_roxygenize_current_block_file, inherits = FALSE, ifnotfound = TRUE)
	block_file = get0("file", envir = .fast_roxygenize_current_block_file, inherits = FALSE, ifnotfound = NA_character_)
	assign(classname, list(generator = x, documented = unique(method_names), own_page = isTRUE(own_page),
		file = if (is.na(block_file)) NA_character_ else basename(block_file)),
		envir = .fast_roxygenize_r6_index)
	invisible()
}

# The function a public method really runs: lazy component stubs carry no
# srcref, so follow their component name to the registry entry's source object.
resolve_r6_component_function = function(fn, method_name, env, depth = 0L) {
	while (is.function(fn) && depth < 10L) {
		component_name = attr(fn, "inference_lazy_component_stub", exact = TRUE)
		if (is.null(component_name)) return(fn)
		registry = get0("EDI_INFERENCE_COMPONENTS", envir = env, inherits = TRUE)
		if (!is.environment(registry) || !exists(component_name, envir = registry, inherits = FALSE)) return(NULL)
		meta = get(component_name, envir = registry, inherits = FALSE)
		source = if (is.character(meta$source_name)) get0(meta$source_name, envir = env, inherits = TRUE) else NULL
		fn = if (inherits(source, "R6ClassGenerator")) {
			source$public_methods[[method_name]]
		} else if (is.list(source)) {
			source$public[[method_name]]
		} else {
			NULL
		}
		depth = depth + 1L
	}
	if (is.function(fn)) fn else NULL
}

r6_method_srcref_key = function(fn) {
	ref = if (is.function(fn)) utils::getSrcref(fn) else NULL
	if (is.null(ref)) return(NA_character_)
	paste0(utils::getSrcFilename(ref), ":", utils::getSrcLocation(ref))
}

# The function behind public method `name` of generator `gen` (own level
# first, then up the R6 parent chain), lazy stubs resolved.
r6_generator_public_function = function(gen, name) {
	while (inherits(gen, "R6ClassGenerator")) {
		fn = gen$public_methods[[name]]
		if (!is.null(fn)) return(resolve_r6_component_function(fn, name, gen$parent_env))
		gen = gen$get_inherit()
	}
	NULL
}

r6_generator_public_names = function(gen) {
	out = character()
	while (inherits(gen, "R6ClassGenerator")) {
		out = union(out, names(gen$public_methods))
		gen = gen$get_inherit()
	}
	setdiff(out, roxygen2:::default_r6_methods())
}

# Classes whose page has a section for method `name` with this srcref key.
.fast_roxygenize_r6_owner_cache = new.env(parent = emptyenv())
r6_documenting_classes = function(name, key) {
	if (is.na(key)) return(character())
	cache_key = paste0(name, "@", key)
	hit = get0(cache_key, envir = .fast_roxygenize_r6_owner_cache, inherits = FALSE)
	if (!is.null(hit)) return(hit)
	owners = character()
	for (cls in sort(ls(.fast_roxygenize_r6_index))) {
		entry = get(cls, envir = .fast_roxygenize_r6_index, inherits = FALSE)
		if (!entry$own_page || !(name %in% entry$documented)) next
		fn = r6_generator_public_function(entry$generator, name)
		if (identical(r6_method_srcref_key(fn), key)) owners = c(owners, cls)
	}
	assign(cache_key, owners, envir = .fast_roxygenize_r6_owner_cache)
	owners
}

# Pick the page to link for method `name` of class `gen`: an R6 ancestor that
# documents it (nearest first), else the class whose own file defines it,
# else the first alphabetically. NA when no page documents it.
r6_component_method_owner = function(gen, name, chain) {
	fn = r6_generator_public_function(gen, name)
	key = r6_method_srcref_key(fn)
	owners = setdiff(r6_documenting_classes(name, key), gen$classname)
	if (!length(owners)) {
		# No page documents this exact function (the class overrides it in a
		# file of its own without documenting it). Link the generic API doc
		# instead, by name: the nearest R6 ancestor that documents the method,
		# else an inference component's source class (InferenceAsymp,
		# InferenceRand, ...), whose section describes the shared contract.
		by_name = setdiff(r6_documenting_classes_by_name(name), gen$classname)
		in_chain = chain[chain %in% by_name]
		if (length(in_chain)) return(in_chain[[1L]])
		sources = by_name[by_name %in% r6_component_source_classes(gen$parent_env)]
		if (length(sources)) return(sources[[1L]])
		return(NA_character_)
	}
	in_chain = chain[chain %in% owners]
	if (length(in_chain)) return(in_chain[[1L]])
	src_file = sub(":[0-9]+$", "", key)
	defining = owners[vapply(owners, function(cls) {
		identical(r6_class_block_file(cls), src_file)
	}, logical(1))]
	if (length(defining)) return(defining[[1L]])
	owners[[1L]]
}

r6_documenting_classes_by_name = function(name) {
	out = character()
	for (cls in sort(ls(.fast_roxygenize_r6_index))) {
		entry = get(cls, envir = .fast_roxygenize_r6_index, inherits = FALSE)
		if (entry$own_page && name %in% entry$documented) out = c(out, cls)
	}
	out
}

r6_component_source_classes = function(env) {
	registry = get0("EDI_INFERENCE_COMPONENTS", envir = env, inherits = TRUE)
	if (!is.environment(registry)) return(character())
	sort(unique(unlist(lapply(as.list(registry), function(meta) {
		if (is.character(meta$source_name)) meta$source_name else NULL
	}), use.names = FALSE)))
}

r6_class_block_file = function(cls) {
	entry = get0(cls, envir = .fast_roxygenize_r6_index, inherits = FALSE)
	if (is.null(entry)) NA_character_ else entry$file
}
unlockBinding("extract_r6_methods", asNamespace("roxygen2"))
assign("extract_r6_methods", patched_extract_r6_methods, envir = asNamespace("roxygen2"))
lockBinding("extract_r6_methods", asNamespace("roxygen2"))

# R6 stores source-loaded local superclasses with `package = ""` in this fast
# path. roxygen2 passes that value to rdtools::topic_exists(), whose current
# implementation eventually calls exists("") and aborts. Treat the empty package
# marker as the package currently being documented, matching the normal
# roxygenize/pkgload path for local R6 inheritance.
original_r6_extract_superclasses = roxygen2:::r6_extract_superclasses
patched_r6_extract_superclasses = function(r6data, env, class) {
	super = r6data$super
	cls = unique(super$classes$classname)
	if (length(cls) == 0) {
		return(roxygen2:::rd_r6_super(class))
	}
	pkgs = super$classes$package[match(cls, super$classes$classname)]
	current_package = roxygen2:::roxy_meta_get("current_package")
	if (is.null(current_package) || is.na(current_package) || !nzchar(current_package)) {
		current_package = .fast_roxygenize_package_name
	}
	pkgs[is.na(pkgs) | !nzchar(pkgs)] = current_package
	ht = purrr::map2_lgl(cls, pkgs, roxygen2:::has_topic)
	roxygen2:::rd_r6_super(class, package = pkgs, classname = cls, has_topic = ht)
}
unlockBinding("r6_extract_superclasses", asNamespace("roxygen2"))
assign("r6_extract_superclasses", patched_r6_extract_superclasses, envir = asNamespace("roxygen2"))
lockBinding("r6_extract_superclasses", asNamespace("roxygen2"))

original_r6_extract_inherited_methods = roxygen2:::r6_extract_inherited_methods
patched_r6_extract_inherited_methods = function(r6data) {
	inherited = original_r6_extract_inherited_methods(r6data)
	current_package = roxygen2:::roxy_meta_get("current_package")
	if (is.null(current_package) || is.na(current_package) || !nzchar(current_package)) {
		current_package = .fast_roxygenize_package_name
	}
	if (length(inherited$package) > 0) {
		inherited$package[is.na(inherited$package) | !nzchar(inherited$package)] = current_package
	}
	add_component_method_links(r6data, inherited, current_package)
}

# See the "Component methods on the composing class's page" block above.
add_component_method_links = function(r6data, inherited, current_package) {
	self = r6data$self
	classname = unique(stats::na.omit(self$class))
	if (length(classname) != 1L) return(inherited)
	entry = get0(classname, envir = .fast_roxygenize_r6_index, inherits = FALSE)
	if (is.null(entry)) return(inherited)
	gen = entry$generator
	chain = as.character(r6data$super$classes$classname %||% character())
	chain_package = as.character(r6data$super$classes$package %||% character())
	chain_package[is.na(chain_package) | !nzchar(chain_package)] = current_package
	own = self$name[self$type == "method"]

	rows = data.frame(package = as.character(inherited$package), classname = as.character(inherited$classname),
		name = as.character(inherited$name), stringsAsFactors = FALSE)
	documents = function(cls, name) {
		e = get0(cls, envir = .fast_roxygenize_r6_index, inherits = FALSE)
		!is.null(e) && e$own_page && name %in% e$documented
	}
	# R6 parent-chain entries whose parent page has no section for the method.
	for (i in seq_len(nrow(rows))) {
		if (!identical(rows$package[i], current_package) || documents(rows$classname[i], rows$name[i])) next
		owner = r6_component_method_owner(gen, rows$name[i], chain)
		if (!is.na(owner)) rows$classname[i] = owner
	}
	# Public methods on neither the class's own page nor its inherited list.
	missing = setdiff(r6_generator_public_names(gen), c(own, rows$name))
	for (name in missing) {
		owner = r6_component_method_owner(gen, name, chain)
		if (is.na(owner)) next
		rows = rbind(rows, data.frame(package = current_package, classname = owner, name = name, stringsAsFactors = FALSE))
	}
	if (nrow(rows) == 0L) return(inherited)
	extra = sort(setdiff(unique(rows$classname), chain))
	# Roxygen's own order: groups root-first, names ascending within a group.
	group_order = c(rev(chain), extra)
	rows = rows[order(match(rows$classname, group_order), rows$name, method = "radix"), , drop = FALSE]
	roxygen2:::rd_r6_inherited(package = rows$package, classname = rows$classname, name = rows$name,
		chain_package = c(chain_package, rep(current_package, length(extra))),
		chain_classname = c(chain, extra))
}
unlockBinding("r6_extract_inherited_methods", asNamespace("roxygen2"))
assign("r6_extract_inherited_methods", patched_r6_extract_inherited_methods, envir = asNamespace("roxygen2"))
lockBinding("r6_extract_inherited_methods", asNamespace("roxygen2"))

# format.rd_r6_inherited() is no longer monkey-patched here: the empty/NA
# package fallback this used to provide (for superclasses loaded via
# load_source_with_filenames() below, which don't go through pkgload) is now
# handled directly in roxygen2's own format.rd_r6_inherited(), which also
# respects the deep_public_method_links option -- patching it here would
# silently freeze out that flag with a stale, hardcoded rendering.

Rcpp::compileAttributes("EDI")

# Workaround: this Rcpp version sometimes emits RcppExports.cpp without
# #include <RcppEigen.h>, even though many exported functions return/take
# Eigen types -- breaking the C++ compile ("'Eigen' does not name a type").
# Re-add it if compileAttributes() dropped it.
rcpp_exports_cpp = file.path("EDI", "src", "RcppExports.cpp")
rcpp_exports_lines = readLines(rcpp_exports_cpp)
if (!any(grepl("^#include <RcppEigen\\.h>$", rcpp_exports_lines))) {
	rcpp_include_idx = which(grepl("^#include <Rcpp\\.h>$", rcpp_exports_lines))[1]
	rcpp_exports_lines = append(rcpp_exports_lines, "#include <RcppEigen.h>", after = rcpp_include_idx - 1L)
	writeLines(rcpp_exports_lines, rcpp_exports_cpp)
}

roxygen2::roxygenize("EDI", load_code = load_source_with_filenames)

# KLUDGE, not a real fix: some "mixin" files document a plain public = list(...)
# object (spliced into multiple R6 classes elsewhere via c(SomeMixin$public,
# list(...))), not an R6::R6Class(...) call. roxygen2's R6 method-doc
# extraction (patched above for real R6 classes) doesn't apply to plain
# lists, so every per-method @param from every method in the list gets
# accumulated onto the ONE topic documenting the bare list object -- whose
# \usage{} is just that object's name, with no formals to match against.
# R CMD check's "Rd \usage sections" check then flags every one of those
# @param entries as "documented but not in usage" (correctly -- there IS no
# usage for them to be in). The @param text must stay in the source: it's
# what feeds the correctly-generated per-method \usage on the real R6
# subclasses that splice this mixin in. So instead of touching the source,
# strip the resulting (structurally unfixable) \arguments{} block from just
# these bare-object Rd pages after generation -- \name/\alias/\usage/
# \description/\value/\section/\link cross-references are untouched, so nothing
# that links to these pages breaks.
#
# The real fix is teaching fast_roxygenize.R's R6-method-doc patches (see the
# object_defaults.r6class / extract_r6_methods patches above) to also handle
# plain-list mixins, generating a proper per-method \usage the same way it
# already does for R6 classes. Until then, this keeps `R CMD check` clean.
strip_arguments_block_from_bare_object_rd = function(path) {
	lines = readLines(path)
	usage_start = which(lines == "\\usage{")
	if (length(usage_start) != 1L) return(invisible(FALSE))
	usage_end = which(lines == "}")
	usage_end = usage_end[usage_end > usage_start][1]
	if (is.na(usage_end)) return(invisible(FALSE))
	usage_body = trimws(lines[(usage_start + 1L):(usage_end - 1L)])
	usage_body = usage_body[nzchar(usage_body)]
	# A bare object (not a function call) has no usage text containing "(".
	if (length(usage_body) != 1L || grepl("(", usage_body, fixed = TRUE)) return(invisible(FALSE))
	if (!grepl("^[A-Za-z._][A-Za-z0-9._]*$", usage_body)) return(invisible(FALSE))

	args_start = which(lines == "\\arguments{")
	if (length(args_start) != 1L) return(invisible(FALSE))
	depth = 0L
	args_end = NA_integer_
	for (i in args_start:length(lines)) {
		depth = depth + lengths(regmatches(lines[i], gregexpr("\\{", lines[i]))) -
		                lengths(regmatches(lines[i], gregexpr("\\}", lines[i])))
		if (depth == 0L) { args_end = i; break }
	}
	if (is.na(args_end)) return(invisible(FALSE))
	# Also drop the blank line that roxygen2 puts before \arguments{.
	drop_start = if (args_start > 1L && !nzchar(lines[args_start - 1L])) args_start - 1L else args_start
	writeLines(lines[-(drop_start:args_end)], path)
	invisible(TRUE)
}
for (rd_file in list.files(file.path("EDI", "man"), pattern = "\\.Rd$", full.names = TRUE)) {
	strip_arguments_block_from_bare_object_rd(rd_file)
}
