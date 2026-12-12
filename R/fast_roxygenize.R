options(keep.source = TRUE)

# Run this under a UTF-8 locale (e.g. LANG=C.UTF-8 LC_ALL=C.UTF-8 Rscript fast_roxygenize.R). Without it, the
# @eval blocks fail on non-ASCII text in the references (the em dash) and the run quietly deletes sections, such
# as "Small-sample behaviour", from the help pages.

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
	# A stub dispatching to a public method of a component source list whose
	# inline docs are hosted on one class's page (see "Inline docs in
	# InferenceExt* lists and component source lists" below) is swapped for that
	# very function, srcref and all, instead of being dropped: the class's
	# methods_df then carries it like an eagerly composed component method.
	swapped = list()
	tab = if (is.environment(x$parent_env)) r6_ext_table(x$parent_env) else NULL
	if (!is.null(tab) && nrow(tab)) {
		for (nm in lazy_stub_names) {
			fn = resolve_r6_component_function(original_public_methods[[nm]], nm, x$parent_env)
			key = r6_method_srcref_key(fn)
			if (!is.na(key) && any(tab$method == nm & tab$key == key)) swapped[[nm]] = fn
		}
	}
	kept = original_public_methods[setdiff(names(original_public_methods), setdiff(lazy_stub_names, names(swapped)))]
	for (nm in names(swapped)) kept[[nm]] = swapped[[nm]]
	x$public_methods = kept
	original_public_methods
}

# Component source-list methods a class inherits from an R6 ancestor that has
# no page of its own (e.g. InferenceCountZeroAugmentedPoissonAbstract, whose
# ZeroAugmentedCountLikelihoodSource overrides the jackknife and bootstrap-
# weight methods for the hurdle / zero-inflated classes). Roxygen only reads a
# generator's own-level public methods and the no-page ancestor renders no
# section, so those inline docs landed nowhere. They are lifted, for parsing
# only, into the class's own public methods (lazy stubs resolved), so the
# host choice below treats them like the class's own component methods: one
# page gets the section, the others link to it. Only functions in
# r6_ext_table() (a documented source list) are lifted; the walk stops at the
# first ancestor with a page, whose sections the inherited list links to.
lift_noPage_ancestor_source_methods = function(x) {
	if (!is.environment(x$parent_env)) return(NULL)
	tab = r6_ext_table(x$parent_env)
	if (!nrow(tab)) return(NULL)
	page_names = r6_page_class_ranges()$name
	own = names(x$public_methods)
	lifted = list()
	parent = x$get_inherit()
	while (inherits(parent, "R6ClassGenerator") && !(parent$classname %in% page_names)) {
		for (nm in setdiff(names(parent$public_methods), c(own, names(lifted)))) {
			fn = resolve_r6_component_function(parent$public_methods[[nm]], nm, x$parent_env)
			key = r6_method_srcref_key(fn)
			if (!is.na(key) && any(tab$method == nm & tab$key == key)) lifted[[nm]] = fn
		}
		own = union(own, names(parent$public_methods))
		parent = parent$get_inherit()
	}
	if (!length(lifted)) return(NULL)
	original = x$public_methods
	x$public_methods = c(original, lifted)
	original
}

original_extract_r6_methods = roxygen2:::extract_r6_methods
patched_extract_r6_methods = function(x) {
	restore_public_methods = strip_lazy_component_stubs(x)
	if (!is.null(restore_public_methods)) {
		on.exit(x$public_methods <- restore_public_methods, add = TRUE)
	}
	restore_unlifted = lift_noPage_ancestor_source_methods(x)
	if (!is.null(restore_unlifted) && is.null(restore_public_methods)) {
		on.exit(x$public_methods <- restore_unlifted, add = TRUE)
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
		ext_names = r6_ext_method_names_in(x, methods$name)
		record_r6_documented_methods(x, setdiff(methods$name, ext_names), ext = ext_names)
		return(methods)
	}
	classname = x$classname
	r6method_names = if (!is.null(classname) && exists(classname, envir = .fast_roxygenize_r6method_targets, inherits = FALSE)) {
		get(classname, envir = .fast_roxygenize_r6method_targets, inherits = FALSE)
	} else {
		character(0)
	}
	# Ext-list methods (see "Inline docs in InferenceExt* lists" below) stay in
	# every class that carries them for now; merge_external_r6methods() picks
	# the one host page and r6_extract_methods() drops them from the others.
	# A method an `@R6method <Class>$<method>` block documents stays this
	# class's own section, whatever list its function comes from.
	ext_names = setdiff(r6_ext_method_names_in(x, methods$name), r6method_names)
	methods = methods[is.na(methods$file) | methods$file == class_file | methods$name %in% r6method_names |
		methods$name %in% ext_names, , drop = FALSE]
	record_r6_documented_methods(x, setdiff(methods$name, ext_names), ext = ext_names)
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
# component's source class (the generic contract), but only when that page's
# function is the same code or the class's method is a thin wrapper running it
# (see r6_thin_wrapper_calls()); a same-named method doing something else is
# not linked, so no page points at the wrong text. Methods documented on no
# page are left as roxygen had them (R/EDI/tests/testthat/
# test-rd-component-methods-linked.R and its allowlist CSV list them). Added
# groups render as "+ inherited public methods from <Source>", after the real
# R6 chain, sources in alphabetical order, names ascending within a group.
#
# patched_extract_r6_methods() runs for every R6 block at parse time, before
# any Rd is formatted, so by the time r6_extract_inherited_methods() runs the
# index below holds every class's documented-method set.
.fast_roxygenize_r6_index = new.env(parent = emptyenv())

record_r6_documented_methods = function(x, method_names, ext = character()) {
	classname = x$classname
	if (is.null(classname) || is.na(classname)) return(invisible())
	own_page = get0("own_page", envir = .fast_roxygenize_current_block_file, inherits = FALSE, ifnotfound = TRUE)
	block_file = get0("file", envir = .fast_roxygenize_current_block_file, inherits = FALSE, ifnotfound = NA_character_)
	# `ext`: Ext-list methods kept in methods_df pending the host choice in
	# merge_external_r6methods(), which moves each into `documented` of its host.
	assign(classname, list(generator = x, documented = unique(method_names), ext = unique(ext),
		own_page = isTRUE(own_page), file = if (is.na(block_file)) NA_character_ else basename(block_file)),
		envir = .fast_roxygenize_r6_index)
	invisible()
}

# resolve_r6_component_function(), r6_method_srcref_key(),
# r6_generator_public_function(), r6_same_function_code() and
# r6_thin_wrapper_calls() -- the rule for "this page describes the function
# this class runs" -- live in r6_method_link_rules.R, which
# R/EDI/tests/testthat/test-rd-component-methods-linked.R sources too, so the
# test checks every generated link against the same rule that chose it.
source("r6_method_link_rules.R")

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
		# file of its own without documenting it). Fall back to a page
		# documenting a method of the same name -- the nearest R6 ancestor,
		# else an inference component's source class (InferenceAsymp,
		# InferenceRand, ...) -- but only when that page describes what this
		# class actually runs: the same code (identical formals and body), or
		# this class's method is a thin wrapper that calls it, or the ancestor's
		# method is an abstract stop() contract (r6_page_describes()). A same-named
		# method doing something else (e.g. the Zhang quantile rand CI vs.
		# InferenceRandCI's generic one) is left unlinked rather than linked to
		# the wrong text.
		by_name = setdiff(r6_documenting_classes_by_name(name), gen$classname)
		in_chain = chain[chain %in% by_name]
		sources = by_name[by_name %in% r6_component_source_classes(gen$parent_env)]
		for (cand in unique(c(in_chain, sources))) {
			cand_entry = get(cand, envir = .fast_roxygenize_r6_index, inherits = FALSE)
			cand_fn = r6_generator_public_function(cand_entry$generator, name)
			if (r6_page_describes(fn, name, gen, cand, cand_fn)) {
				return(cand)
			}
		}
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

# ---------------------------------------------------------------------------
# Inline docs in InferenceExt* lists and component source lists (v1.1.0-TODO-272).
#
# An `InferenceExt*` list (R/EDI/R/inference_ext_*.R) is a plain
# `list(public = list(...), private = list(...))` carrying part of ONE class's
# methods: either spliced into that class (`public = c(InferenceExtX$public,
# list(...))`, one host file per list, enforced by test-static-cleanup-
# guardrails.R) or registered as a component's source (QuantileRandomizationCI
# -> InferenceExtQuantileRandCI, reaching the KK quantile IVWC classes as a
# dependency of KKQuantileRegrIVWC). The list's own block is @noRd and
# roxygen folds every `#'` block inside the list into it, so the docs written
# on its public methods were silently dropped.
#
# Each inline method block of an Ext list's PUBLIC methods is now treated as
# an `@R6method <Host>$<method>` block: its tags are attached to the host
# class's block before Rd generation, so the method renders as a normal
# section on the host page, and every other class carrying the same function
# links to that section (through the component-method links above, since the
# host now documents that exact srcref). Private-method blocks stay dropped.
#
# Host: the class whose definition splices `InferenceExtX$public` in, when
# one does; otherwise (a component source) among the classes with a page that
# carry the function at their own R6 level and have no R6 ancestor that also
# does, the first alphabetically (InferenceContinKKQuantileRegrIVWC for the
# quantile rand CI; InferencePropKKQuantileRegrIVWC links to it).
#
# Component source lists get the same treatment: every plain-list
# `source_name` of the component registry (SurvivalWeibullLikelihoodSource,
# SurvivalDepCensTransformSource, ...), and the @noRd R6 classes that
# inference_component_source_parts() turns into one, carry inline `#'` docs
# that rendered on no page (a list page has no R6 method sections; its block
# folded them into its description). r6_ext_table() lists their public
# functions, except those written inside a class definition that has a page
# of its own; strip_lazy_component_stubs() swaps a lazy stub for the function
# it runs, so the composing class carries it like an eager one; and
# patched_merge_external_r6methods() moves each public method's inline tags
# from the list's (or @noRd class's) block to the host's. The host is chosen
# as above (roots only), preferring the root class whose own block is in the
# file that writes the function. A method an `@R6method Class$method` block
# documents stays that class's own section.
#
# Order on the host page: roxygen orders sections by source file and line, so
# a method from another file would land after all the class's own methods.
# Instead each Ext method is placed where it sits in the host's public method
# list: just before the first own-page method that follows it there (for a
# splice `c(InferenceExtX$public, list(...))`, ahead of the list's methods;
# for a component method, ahead of the class's own methods), else just before
# clone(). Within one Ext list, its own line order is kept.
.fast_roxygenize_ext = new.env(parent = emptyenv())

r6_ext_table = function(env) {
	hit = get0("table", envir = .fast_roxygenize_ext, inherits = FALSE)
	if (!is.null(hit)) return(hit)
	env = topenv(env)
	rows = list()
	for (ext in sort(grep("^InferenceExt[A-Za-z0-9_]+$", ls(env, all.names = TRUE), value = TRUE))) {
		obj = get(ext, envir = env, inherits = FALSE)
		if (!is.list(obj) || !is.list(obj$public)) next
		for (m in names(obj$public)) {
			if (!is.function(obj$public[[m]])) next
			rows[[length(rows) + 1L]] = data.frame(ext = ext, method = m,
				key = r6_method_srcref_key(obj$public[[m]]), stringsAsFactors = FALSE)
		}
	}
	# Component source lists: the public functions of every plain-list
	# `source_name` in the component registry, except those written inside a
	# class definition that has a page of its own (their docs render there).
	page_ranges = r6_page_class_ranges()
	seen = unique(vapply(rows, function(r) paste(r$method, r$key), character(1)))
	for (src in r6_component_source_classes(env)) {
		if (grepl("^InferenceExt[A-Za-z0-9_]+$", src)) next
		obj = get0(src, envir = env, inherits = FALSE)
		if (inherits(obj, "R6ClassGenerator") || !is.list(obj) || !is.list(obj$public)) next
		for (m in names(obj$public)) {
			if (!is.function(obj$public[[m]])) next
			key = r6_method_srcref_key(obj$public[[m]])
			if (is.na(key) || paste(m, key) %in% seen) next
			file = sub(":[0-9]+$", "", key)
			line = as.integer(sub("^.*:", "", key))
			pr = page_ranges[page_ranges$file == file, , drop = FALSE]
			if (any(pr$first <= line & line <= pr$last)) next
			seen = c(seen, paste(m, key))
			rows[[length(rows) + 1L]] = data.frame(ext = src, method = m, key = key, stringsAsFactors = FALSE)
		}
	}
	tab = if (length(rows)) do.call(rbind, rows) else
		data.frame(ext = character(), method = character(), key = character(), stringsAsFactors = FALSE)
	assign("table", tab, envir = .fast_roxygenize_ext)
	tab
}

# Line ranges (file basename, first, last) of the class definitions
# (`Name = R6::R6Class(` / `define_*class(` at top level) whose roxygen block
# gives them a page of their own: non-empty, no @noRd, no @rdname. Read from
# the source text, since it is needed while roxygen is still parsing blocks.
r6_page_class_ranges = function() {
	hit = get0("page_ranges", envir = .fast_roxygenize_ext, inherits = FALSE)
	if (!is.null(hit)) return(hit)
	rows = list()
	for (f in list.files(file.path("EDI", "R"), pattern = "\\.R$", full.names = TRUE)) {
		exprs = tryCatch(parse(f, keep.source = TRUE), error = function(e) NULL)
		if (!length(exprs)) next
		lines = readLines(f, warn = FALSE)
		refs = attr(exprs, "srcref")
		for (i in seq_along(exprs)) {
			e = exprs[[i]]
			if (!is.call(e) || !(identical(e[[1L]], as.name("=")) || identical(e[[1L]], as.name("<-")))) next
			rhs = e[[3L]]
			if (!is.call(rhs)) next
			fun = paste(deparse(rhs[[1L]]), collapse = "")
			if (!(fun %in% c("R6::R6Class", "R6Class") || grepl("^define_[A-Za-z0-9_]*class$", fun))) next
			first = refs[[i]][1L]
			last = refs[[i]][3L]
			j = first - 1L
			while (j >= 1L && grepl("^\\s*#'", lines[[j]])) j = j - 1L
			block = if (j + 1L <= first - 1L) lines[(j + 1L):(first - 1L)] else character()
			own_page = length(block) > 0L && !any(grepl("@(noRd|rdname)\\b", block))
			if (own_page) rows[[length(rows) + 1L]] = data.frame(file = basename(f), first = first, last = last,
				name = paste(deparse(e[[2L]]), collapse = ""), stringsAsFactors = FALSE)
		}
	}
	out = if (length(rows)) do.call(rbind, rows) else data.frame(file = character(), first = integer(), last = integer(),
		name = character())
	assign("page_ranges", out, envir = .fast_roxygenize_ext)
	out
}

# Which of `names` (own-level public methods of generator `x`) are Ext-list
# public methods, i.e. the very function an Ext list defines.
r6_ext_method_names_in = function(x, names) {
	if (!length(names) || !is.environment(x$parent_env)) return(character())
	tab = r6_ext_table(x$parent_env)
	if (!nrow(tab)) return(character())
	names[vapply(names, function(nm) {
		key = r6_method_srcref_key(x$public_methods[[nm]])
		!is.na(key) && any(tab$method == nm & tab$key == key)
	}, logical(1))]
}

# Class defined by the `Name = R6::R6Class(` / `define_*_class(` assignment
# that splices `<ext>$public` in, from the source text; NA when none does.
r6_ext_splice_host = function(ext) {
	files = list.files(file.path("EDI", "R"), pattern = "\\.R$", full.names = TRUE)
	def_re = "^([A-Za-z0-9._]+)\\s*(=|<-)\\s*(R6::R6Class|define_inference_class|define_design_class)\\("
	for (f in files) {
		lines = readLines(f, warn = FALSE)
		hit = grep(paste0("\\b", ext, "\\$public\\b"), lines)
		hit = hit[!grepl("^\\s*#", lines[hit])]
		if (!length(hit)) next
		defs = grep(def_re, lines)
		defs = defs[defs < hit[[1L]]]
		if (length(defs)) return(regmatches(lines[[defs[[length(defs)]]]], regexec(def_re, lines[[defs[[length(defs)]]]]))[[1L]][[2L]])
	}
	NA_character_
}

r6_ext_choose_host = function(ext, method, key) {
	candidates = character()
	for (cls in sort(ls(.fast_roxygenize_r6_index))) {
		e = get(cls, envir = .fast_roxygenize_r6_index, inherits = FALSE)
		if (!e$own_page || !(method %in% e$ext)) next
		if (!identical(r6_method_srcref_key(r6_generator_public_function(e$generator, method)), key)) next
		candidates = c(candidates, cls)
	}
	if (!length(candidates)) return(NA_character_)
	if (grepl("^InferenceExt[A-Za-z0-9_]+$", ext)) {
		splice = r6_ext_splice_host(ext)
		if (!is.na(splice)) return(if (splice %in% candidates) splice else NA_character_)
	}
	roots = candidates[vapply(candidates, function(cls) {
		parent = get(cls, envir = .fast_roxygenize_r6_index, inherits = FALSE)$generator$get_inherit()
		while (inherits(parent, "R6ClassGenerator")) {
			if (!is.null(parent$classname) && parent$classname %in% candidates) return(FALSE)
			parent = parent$get_inherit()
		}
		TRUE
	}, logical(1))]
	# A component source list: prefer the root class defined in the file that
	# writes the function (InferenceSurvivalWeibullRegr for
	# SurvivalWeibullLikelihoodSource), else the first root alphabetically.
	src_file = sub(":[0-9]+$", "", key)
	same_file = roots[vapply(roots, function(cls) identical(r6_class_block_file(cls), src_file), logical(1))]
	if (length(same_file)) same_file[[1L]] else roots[[1L]]
}

# The functions a block's object carries, for matching its inline tags:
# a list's public/private entries, or a generator's public/private methods.
r6_block_methods_df = function(b) {
	obj = b$object$value
	if (inherits(obj, "R6ClassGenerator")) {
		pub = as.list(obj$public_methods)
		priv = as.list(obj$private_methods)
	} else if (is.list(obj) && is.list(obj$public)) {
		pub = obj$public
		priv = if (is.list(obj$private)) obj$private else list()
	} else {
		return(NULL)
	}
	fns = c(pub, priv)
	is_public = c(rep(TRUE, length(pub)), rep(FALSE, length(priv)))
	ok = vapply(fns, function(f) is.function(f) && !is.null(utils::getSrcref(f)), logical(1))
	fns = fns[ok]
	is_public = is_public[ok]
	if (!length(fns)) return(NULL)
	df = data.frame(name = names(fns), public = is_public,
		file = vapply(fns, function(f) utils::getSrcFilename(utils::getSrcref(f)), character(1)),
		line = vapply(fns, function(f) as.integer(utils::getSrcLocation(utils::getSrcref(f))), integer(1)),
		key = vapply(fns, r6_method_srcref_key, character(1)),
		stringsAsFactors = FALSE)
	df[order(df$line), , drop = FALSE]
}

original_merge_external_r6methods = roxygen2:::merge_external_r6methods
patched_merge_external_r6methods = function(blocks) {
	env = NULL
	for (cls in ls(.fast_roxygenize_r6_index)) {
		env = get(cls, envir = .fast_roxygenize_r6_index, inherits = FALSE)$generator$parent_env
		if (is.environment(env)) break
	}
	tab = if (is.environment(env)) r6_ext_table(env) else NULL
	hosts = list()
	if (!is.null(tab) && nrow(tab)) {
		tab_ids = paste(tab$method, tab$key)
		class_block = list()
		for (i in seq_along(blocks)) {
			if (inherits(blocks[[i]], "roxy_block_r6class")) {
				cn = blocks[[i]]$object$value$classname
				if (!is.null(cn)) class_block[[cn]] = i
			}
		}
		for (i in seq_along(blocks)) {
			b = blocks[[i]]
			# Blocks whose inline method docs render nowhere: plain lists (Ext
			# lists, component source lists) and @noRd R6 classes (a source built
			# by inference_component_source_parts() from one).
			if (inherits(b, "roxy_block_r6class")) {
				if (!roxygen2:::block_has_tags(b, "noRd")) next
			} else if (!is.list(b$object$value)) {
				next
			} else if (!is.list(b$object$value$public)) {
				# A flat list of functions that a source list uses as its public
				# part (`ExactTestSource = list(public = exact_test_public, ...)`):
				# read it as that public part. Only functions in r6_ext_table() move.
				# Functions written elsewhere and only aliased here (e.g.
				# incidence_gcomp_generic_alias_overrides) are not this block's docs.
				val = b$object$value
				if (!length(val) || is.null(names(val)) || !all(vapply(val, is.function, logical(1)))) next
				own_file = vapply(val, function(f) identical(utils::getSrcFilename(f), basename(b$file)), logical(1))
				if (!all(own_file)) next
				b$object$value = list(public = val)
			}
			methods_df = r6_block_methods_df(b)
			if (is.null(methods_df)) next
			moved = logical(length(b$tags))
			for (t in seq_along(b$tags)) {
				tag = b$tags[[t]]
				# An inline @template stands for the method tags it expands to
				# (see patched_process_templates() below), but r6_tag_type() calls
				# it "class", so it would stay behind in this block and render
				# nowhere. Move it with the method's other tags.
				inline_template = identical(tag$tag, "template") && !is.na(tag$line) && tag$line >= b$line
				if (roxygen2:::r6_tag_type(tag, b) != "method" && !inline_template) next
				meth = roxygen2:::find_method_for_tag(methods_df, tag)
				if (is.na(meth)) next
				row = methods_df[match(meth, methods_df$name), ]
				if (!row$public) next
				hit = match(paste(meth, row$key), tab_ids)
				if (is.na(hit)) next
				host = hosts[[row$key]]
				if (is.null(host)) {
					host = r6_ext_choose_host(tab$ext[[hit]], meth, row$key)
					hosts[[row$key]] = host
					if (!is.na(host)) {
						e = get(host, envir = .fast_roxygenize_r6_index, inherits = FALSE)
						e$documented = union(e$documented, meth)
						assign(host, e, envir = .fast_roxygenize_r6_index)
					}
				}
				if (is.na(host) || is.null(class_block[[host]])) next
				tag$r6method = meth
				blocks[[class_block[[host]]]]$tags = c(blocks[[class_block[[host]]]]$tags, list(tag))
				moved[[t]] = TRUE
			}
			# The moved tags leave their own block: a source list with a page of
			# its own (keywords internal) otherwise folds them into its description.
			if (any(moved)) blocks[[i]]$tags = b$tags[!moved]
		}
	}
	assign("hosts", hosts, envir = .fast_roxygenize_ext)
	original_merge_external_r6methods(blocks)
}
unlockBinding("merge_external_r6methods", asNamespace("roxygen2"))
assign("merge_external_r6methods", patched_merge_external_r6methods, envir = asNamespace("roxygen2"))
lockBinding("merge_external_r6methods", asNamespace("roxygen2"))

# ---------------------------------------------------------------------------
# Templates inside R6 method blocks (v1.1.0-TODO-276).
#
# roxygen2's process_templates() tokenises each man-roxygen/ template with
# file = "TEMPLATE" and line offset 0, and the tags it makes carry no
# `r6method`. Template expansion runs after merge_external_r6methods() has
# stamped `r6method` on every tag of an `@R6method Class$method` block, so the
# expanded tags lose that target; find_method_for_tag() then matches them by
# file and line, which never works for "TEMPLATE". The result: a template's
# @description is dropped, its @return lands in the class-level \value{} (or
# warns "can't find matching R6 method"), and only @param survives (params are
# matched by name). This gives every expanded tag the file, line and
# `r6method` of the @template tag that pulled it in, so a template means the
# same thing as its text written at that spot: in an @R6method block it joins
# that method, and in an inline method block it joins the method below it.
# Outside R6 classes the file/line change only affects warning locations.
# Same steps as roxygen2's own process_templates() (roxygen2 8.0.0.9000),
# with each template's tags stamped right after it is parsed. (Stamping
# afterwards by walking the result cannot tell two adjacent templates' tags
# apart: both runs are file "TEMPLATE".)
patched_process_templates = function(block, base_path) {
	tags = roxygen2::block_get_tags(block, "template")
	if (length(tags) == 0L) return(block)
	templates = vapply(tags, function(x) x[["val"]], character(1))
	paths = vapply(templates, roxygen2:::template_find, character(1), base_path = base_path)
	var_tags = roxygen2::block_get_tags(block, "templateVar")
	vars = stats::setNames(lapply(var_tags, function(x) x[["val"]][["description"]]),
		vapply(var_tags, function(x) x[["val"]][["name"]], character(1)))
	vars = lapply(vars, utils::type.convert, as.is = TRUE)
	results = lapply(paths, roxygen2:::template_eval, vars = list2env(vars))
	expanded = lapply(seq_along(results), function(k) {
		parsed = roxygen2:::parse_tags(roxygen2:::tokenise_block(results[[k]], file = "TEMPLATE", offset = 0L))
		lapply(parsed, function(x) {
			x$file = tags[[k]]$file
			x$line = tags[[k]]$line
			if (!is.null(tags[[k]]$r6method)) x$r6method = tags[[k]]$r6method
			x
		})
	})
	roxygen2:::block_replace_tags(block, "template", expanded)
}
unlockBinding("process_templates", asNamespace("roxygen2"))
assign("process_templates", patched_process_templates, envir = asNamespace("roxygen2"))
lockBinding("process_templates", asNamespace("roxygen2"))

# Drop each Ext method from every class but its host (they link to the host's
# section instead), then move the host's Ext sections to their place in the
# public method list (see the order note above).
original_r6_extract_methods = roxygen2:::r6_extract_methods
patched_r6_extract_methods = function(r6data, alias, block) {
	classname = block$object$value$classname %||% NA_character_
	entry = if (is.na(classname)) NULL else get0(classname, envir = .fast_roxygenize_r6_index, inherits = FALSE)
	if (is.null(entry) || !length(entry$ext)) return(original_r6_extract_methods(r6data, alias, block))
	hosted = entry$ext[entry$ext %in% entry$documented]
	drop = setdiff(entry$ext, hosted)
	if (length(drop)) {
		r6data$self = r6data$self[!(r6data$self$type == "method" & r6data$self$name %in% drop), , drop = FALSE]
	}
	out = original_r6_extract_methods(r6data, alias, block)
	if (!length(hosted)) return(out)
	self_names = vapply(out$self, function(m) m$name, character(1))
	public_order = names(entry$generator$public_methods)
	ext_pos = which(self_names %in% hosted)
	rest = out$self[-ext_pos]
	rest_names = self_names[-ext_pos]
	for (k in ext_pos) {
		nm = self_names[[k]]
		after = public_order[seq_along(public_order) > match(nm, public_order)]
		anchor = after[after %in% setdiff(rest_names, c(hosted, "clone"))]
		at = if (length(anchor)) match(anchor[[1L]], rest_names) else {
			cl = match("clone", rest_names)
			if (is.na(cl)) length(rest_names) + 1L else cl
		}
		# Inserting before the anchor keeps several Ext methods sharing one
		# anchor in their own (line) order.
		rest = append(rest, out$self[k], after = at - 1L)
		rest_names = append(rest_names, nm, after = at - 1L)
	}
	out$self = rest
	out
}
unlockBinding("r6_extract_methods", asNamespace("roxygen2"))
assign("r6_extract_methods", patched_r6_extract_methods, envir = asNamespace("roxygen2"))
lockBinding("r6_extract_methods", asNamespace("roxygen2"))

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
	# Roxygen lists a method as inherited whenever the class has no section of
	# its own for it, also when the class runs a different function (a
	# component or mixin method, or an override in another file, that the
	# filters above keep off its page). An entry whose parent section does not
	# describe what the class runs (r6_page_describes(), e.g. Design's
	# `is_blocking_design = function() FALSE` for a blocking design, or
	# Inference's erroring set_estimand() for a MarginalEstimand class) is
	# dropped here; the missing-methods pass below re-links it to the page that
	# does describe it, if any.
	keep = rep(TRUE, nrow(rows))
	for (i in seq_len(nrow(rows))) {
		if (!identical(rows$package[i], current_package)) next
		if (documents(rows$classname[i], rows$name[i])) {
			parent_entry = get(rows$classname[i], envir = .fast_roxygenize_r6_index, inherits = FALSE)
			parent_fn = r6_generator_public_function(parent_entry$generator, rows$name[i])
			fn = r6_generator_public_function(gen, rows$name[i])
			if (!r6_page_describes(fn, rows$name[i], gen, rows$classname[i], parent_fn)) keep[i] = FALSE
			next
		}
		owner = r6_component_method_owner(gen, rows$name[i], chain)
		if (!is.na(owner)) {
			rows$classname[i] = owner
		} else {
			# No page documents it (a method the class keeps public but off every page, e.g. the
			# allowlisted get_cmh_se_w_mat / inject_cmh_se_w_mat, DECISION-v1.1.0-TODO-272f): a link
			# to the parent's page would point at an anchor that does not exist, so drop it.
			parent_entry = get0(rows$classname[i], envir = .fast_roxygenize_r6_index, inherits = FALSE)
			if (!is.null(parent_entry) && isTRUE(parent_entry$own_page)) keep[i] = FALSE
		}
	}
	rows = rows[keep, , drop = FALSE]
	# Public methods on neither the class's own page nor its inherited list.
	missing = setdiff(r6_generator_public_names(gen), c(own, rows$name))
	for (name in missing) {
		owner = r6_component_method_owner(gen, name, chain)
		if (is.na(owner)) next
		rows = rbind(rows, data.frame(package = current_package, classname = owner, name = name, stringsAsFactors = FALSE))
	}
	# Every entry dropped above: an empty list, not roxygen's original one.
	if (nrow(rows) == 0L) return(if (any(!keep)) roxygen2:::rd_r6_inherited() else inherited)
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
