# Shared by R/fast_roxygenize.R and R/EDI/tests/testthat/test-rd-component-methods-linked.R
# (v1.1.0-TODO-272): the rule deciding whether the help-page section of class S's method <m>
# describes the function class C actually runs as <m> (r6_page_describes() at the bottom).
# fast_roxygenize.R uses it to choose which page
# C's inherited-method list links for <m>; the test re-checks every generated link with it, so a link
# to the wrong class's section fails. One copy, so the two cannot drift apart. Plain base R (plus
# utils), no roxygen2, no package code: sourcing it defines functions and nothing else.

# The function a public method really runs: lazy component stubs carry no
# srcref, so follow their component name to the registry entry's source object.
resolve_r6_component_function = function(fn, method_name, env, depth = 0L, slot = "public") {
	while (is.function(fn) && depth < 10L) {
		component_name = attr(fn, "inference_lazy_component_stub", exact = TRUE)
		if (is.null(component_name)) return(fn)
		registry = get0("EDI_INFERENCE_COMPONENTS", envir = env, inherits = TRUE)
		if (!is.environment(registry) || !exists(component_name, envir = registry, inherits = FALSE)) return(NULL)
		meta = get(component_name, envir = registry, inherits = FALSE)
		source = if (is.character(meta$source_name)) get0(meta$source_name, envir = env, inherits = TRUE) else NULL
		fn = if (inherits(source, "R6ClassGenerator")) {
			source[[paste0(slot, "_methods")]][[method_name]]
		} else if (is.list(source)) {
			source[[slot]][[method_name]]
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
#
# `resolve(fn, name, gen, slot)` turns a lazy component stub found at level
# `gen` into the function it dispatches to. The default reads the component
# registry (what fast_roxygenize.R needs: it runs on source-loaded code);
# test-rd-component-methods-linked.R passes one that loads the component the
# way the package does at run time (load_inference_component()).
r6_registry_resolve = function(fn, name, gen, slot = "public") {
	resolve_r6_component_function(fn, name, gen$parent_env, slot = slot)
}

r6_generator_public_function = function(gen, name, slot = "public", resolve = r6_registry_resolve) {
	while (inherits(gen, "R6ClassGenerator")) {
		fn = gen[[paste0(slot, "_methods")]][[name]]
		if (!is.null(fn)) return(resolve(fn, name, gen, slot))
		gen = gen$get_inherit()
	}
	NULL
}

r6_same_function_code = function(a, b) {
	if (!is.function(a) || !is.function(b) || !identical(formals(a), formals(b))) return(FALSE)
	# identical() bodies imply identical deparse() and cost far less; bodies of
	# the same code from different files differ only in srcref attributes, so
	# fall back to deparse() for those.
	identical(body(a), body(b)) || identical(deparse(body(a)), deparse(body(b)))
}

r6_body_statements = function(fn) {
	b = body(fn)
	stmts = if (is.call(b) && identical(b[[1L]], as.name("{"))) as.list(b)[-1L] else list(b)
	# The estimate-type preamble every procedure and compute_estimate() opens with
	# (v1.1.0-TODO-5: `edi_estimate_type_gate(...)`, and
	# `if (edi_estimate_type_is_active(private)) return(...)`) is not what the method
	# does, like an argument check.
	Filter(function(s) !r6_is_estimate_type_preamble(s), stmts)
}

r6_is_estimate_type_preamble = function(s) {
	if (!is.call(s)) return(FALSE)
	if (identical(s[[1L]], as.name("edi_estimate_type_gate"))) return(TRUE)
	identical(s[[1L]], as.name("if")) && length(s) == 3L && is.call(s[[2L]]) &&
		identical(s[[2L]][[1L]], as.name("edi_estimate_type_is_active"))
}

# `e` is a call of the form `<obj>$<name>(...)`: returns <obj>, else NULL.
r6_dollar_call_object = function(e, name = NULL) {
	if (!is.call(e) || !is.call(e[[1L]]) || !identical(e[[1L]][[1L]], as.name("$"))) return(NULL)
	if (!is.null(name) && !identical(e[[1L]][[3L]], as.name(name))) return(NULL)
	e[[1L]][[2L]]
}

# TRUE when `fn` (class `gen`'s method `name`) is a thin wrapper that runs
# `cand_fn` (class `cand`'s method of that name): its body holds at most three
# top-level statements and one of them calls the target's code, as
#   super$<name>(...)                 (super resolving to the same code),
#   <cand>$public_methods$<name>(...),
#   private$<m>(...)                  where the class's private <m> is the same
#                                     code as the target (a pinned copy), or
#                                     the target's whole body, argument checks
#                                     aside, is one call to private$<m>(...)
#                                     (both delegate to it).
# `resolve`: as for r6_generator_public_function().
r6_thin_wrapper_calls = function(fn, name, gen, cand, cand_fn, resolve = r6_registry_resolve) {
	if (!is.function(fn) || !is.function(cand_fn)) return(FALSE)
	stmts = r6_body_statements(fn)
	if (length(stmts) > 3L) return(FALSE)
	parent = gen$get_inherit()
	super_fn = if (inherits(parent, "R6ClassGenerator")) r6_generator_public_function(parent, name, resolve = resolve) else NULL
	# The target's argument checks (`if (should_run_asserts()) ...`) are not
	# what it does, so a target like InferenceAsymp's
	# compute_wald_confidence_interval (checks + one private$..._impl() call)
	# counts as a one-call delegate.
	# Likewise a refusal guard (`if (<cond>) return(...)`, no else: InferenceAsympLik's
	# score / lik_ratio / gradient methods refuse a testing type the instance does not
	# support, v1.0.7-TODO-221) and the CI-naming wrapper edi_name_ci(<call>, alpha) are
	# not what the target does: its delegate is the call inside.
	is_refusal_guard = function(s) {
		is.call(s) && identical(s[[1L]], as.name("if")) && length(s) == 3L &&
			is.call(s[[3L]]) && identical(s[[3L]][[1L]], as.name("return"))
	}
	cand_stmts = Filter(function(s) {
		!(is.call(s) && identical(s[[1L]], as.name("if")) && identical(s[[2L]], quote(should_run_asserts()))) && !is_refusal_guard(s)
	}, r6_body_statements(cand_fn))
	cand_stmts = lapply(cand_stmts, function(s) {
		if (is.call(s) && identical(s[[1L]], as.name("edi_name_ci")) && length(s) >= 2L) s[[2L]] else s
	})
	cand_obj = if (length(cand_stmts) == 1L) r6_dollar_call_object(cand_stmts[[1L]]) else NULL
	cand_delegate = if (identical(cand_obj, as.name("private"))) as.character(cand_stmts[[1L]][[1L]][[3L]]) else NA_character_
	calls_target = function(e) {
		if (!is.call(e)) return(FALSE)
		obj = r6_dollar_call_object(e)
		if (!is.null(obj)) {
			callee = as.character(e[[1L]][[3L]])
			if (identical(callee, name) && identical(obj, as.name("super")) && r6_same_function_code(super_fn, cand_fn)) return(TRUE)
			if (identical(callee, name) && is.call(obj) && identical(obj[[1L]], as.name("$")) &&
				identical(obj[[2L]], as.name(cand)) && identical(obj[[3L]], as.name("public_methods"))) return(TRUE)
			if (identical(obj, as.name("private"))) {
				if (identical(callee, cand_delegate)) return(TRUE)
				if (r6_same_function_code(r6_generator_public_function(gen, callee, slot = "private", resolve = resolve), cand_fn)) return(TRUE)
			}
		}
		for (i in seq_along(e)) {
			# Skip empty arguments (x[, 1]): binding one to `e` would error.
			if (!identical(e[[i]], quote(expr = )) && calls_target(e[[i]])) return(TRUE)
		}
		FALSE
	}
	any(vapply(stmts, calls_target, logical(1)))
}

# TRUE when `fn` implements nothing: its body, argument checks aside, is one
# stop(...) call (Inference's compute_estimate, compute_asymp_confidence_interval,
# ...). Its section can only describe the contract every override fulfils.
r6_abstract_contract = function(fn) {
	if (!is.function(fn)) return(FALSE)
	stmts = Filter(function(s) {
		!(is.call(s) && identical(s[[1L]], as.name("if")) && identical(s[[2L]], quote(should_run_asserts())))
	}, r6_body_statements(fn))
	length(stmts) == 1L && is.call(stmts[[1L]]) && identical(stmts[[1L]][[1L]], as.name("stop"))
}

r6_ancestor_classnames = function(gen) {
	out = character()
	gen = gen$get_inherit()
	while (inherits(gen, "R6ClassGenerator")) {
		out = c(out, gen$classname)
		gen = gen$get_inherit()
	}
	out
}

# The link rule: TRUE when class `cand`'s section for method `name` (whose
# function is `cand_fn`) describes `fn`, the function class `gen` runs as
# `name`. It does when the two are the same code (identical formals and body),
# have the same srcref (file and line), `fn` is a thin wrapper running
# `cand_fn` (r6_thin_wrapper_calls()), or `cand` is an R6 ancestor of `gen`
# whose `cand_fn` is an abstract contract (r6_abstract_contract()) that `fn`
# implements. Anything else -- a same-named method doing something else -- is
# the wrong section to link.
r6_page_describes = function(fn, name, gen, cand, cand_fn, resolve = r6_registry_resolve) {
	if (!is.function(fn) || !is.function(cand_fn)) return(FALSE)
	if (r6_same_function_code(fn, cand_fn)) return(TRUE)
	key = r6_method_srcref_key(fn)
	if (!is.na(key) && identical(key, r6_method_srcref_key(cand_fn))) return(TRUE)
	if (r6_thin_wrapper_calls(fn, name, gen, cand, cand_fn, resolve = resolve)) return(TRUE)
	cand %in% r6_ancestor_classnames(gen) && r6_abstract_contract(cand_fn)
}
