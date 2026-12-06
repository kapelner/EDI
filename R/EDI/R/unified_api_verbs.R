# v1.1.0-TODO-299, Phase 1 (unified_procedure_api.md TODO-4 and TODO-5, §3, §8): the four verbs and
# get_summary(), dispatching to TODAY's implementations (the old public procedure methods), with
# memoization keyed on the resolved request.
#
# Phase 1 dispatch rule: each verb validates and resolves its arguments from the registry
# (edi_validate_call()), then calls the old public method that names the same procedure, passing only
# the tuning the caller gave explicitly (an "auto" value is left to the old method's own default,
# which is exactly what edi_resolve_spec() records). The per-call estimate_type and estimand run as
# the call's estimate context (TODO-6, unified_api_family_estimate.R: never written to the stored
# switches, caches partitioned by context); the per-call information / testing type are applied to
# the object for the duration of the call and restored after (those stored switches still exist
# until Phase 4).

# ---- per-call object state ----------------------------------------------------------------------------

#' Apply the per-call state (estimand, estimate type, information preference, testing type, cores,
#' seed) for the duration of `fn()`, restoring every one of them afterwards.
#' @keywords internal
#' @noRd
edi_unified_with_state = function(self, private, state, fn) {
	# Fast path (the common case on the caller's own context): nothing to apply, so no restore closures.
	if (is.null(state$num_cores) && !is.numeric(state$seed) && edi_unified_state_matches(self, private, state)) return(fn())
	restore = list()
	on.exit({
		for (r in rev(restore)) try(r(), silent = TRUE)
	}, add = TRUE)
	set_scoped = function(getter, setter, target) {
		if (is.null(target) || !is.function(self[[setter]]) || !is.function(self[[getter]])) return(invisible(NULL))
		prev = tryCatch(self[[getter]](), error = function(e) NULL)
		if (identical(prev, target)) return(invisible(NULL))
		self[[setter]](target)
		if (!is.null(prev)) restore[[length(restore) + 1L]] <<- function() self[[setter]](prev)
		invisible(NULL)
	}
	# TODO-6: the call's estimate type and estimand are its estimate context, not the stored switches;
	# a call in another context is isolated from the object (its fit and caches are restored after).
	ctx_restore = edi_estimate_context_enter(private, state$estimate_type,
		if (is.function(self$set_estimand)) state$estimand, self = self)
	if (is.function(ctx_restore)) restore[[length(restore) + 1L]] = ctx_restore
	if (!is.null(state$information_preference)) set_scoped("get_information_preference", "set_information_preference", state$information_preference)
	if (!is.null(state$testing_type)) set_scoped("get_testing_type", "set_testing_type", state$testing_type)
	if (!is.null(state$num_cores)) {
		prev_cores = private$num_cores_override
		self$num_cores = state$num_cores
		restore[[length(restore) + 1L]] = function() private$num_cores_override <- prev_cores
	}
	if (is.numeric(state$seed)) {
		had_seed = exists(".Random.seed", envir = globalenv(), inherits = FALSE)
		old_rng = if (had_seed) get(".Random.seed", envir = globalenv(), inherits = FALSE) else NULL
		prev_obj_seed = private$seed
		restore[[length(restore) + 1L]] = function() {
			private$seed = prev_obj_seed
			if (had_seed) assign(".Random.seed", old_rng, envir = globalenv()) else if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) rm(".Random.seed", envir = globalenv())
		}
		set.seed(state$seed)
		private$seed = state$seed
	}
	fn()
}

#' Whether the object's stored switches already equal every switch `state` names.
#' @keywords internal
#' @noRd
edi_unified_state_matches = function(self, private, state) {
	if (!is.null(state$estimate_type) && !identical(edi_effective_estimate_type(private), state$estimate_type)) return(FALSE)
	if (!is.null(state$estimand) && is.function(self$set_estimand) && !identical(edi_effective_estimand(private), state$estimand)) return(FALSE)
	for (nm in names(EDI_UNIFIED_CONTEXT_SWITCHES)) {
		target = state[[nm]]
		if (is.null(target)) next
		cur = edi_unified_current_switch(self, private, nm)
		if (is.null(cur)) next
		if (!identical(cur, target)) return(FALSE)
	}
	TRUE
}

#' Call an old public method with the arguments it accepts (its formals as harvested in the
#' class-support table; all of them when the method takes `...`).
#' @keywords internal
#' @noRd
edi_unified_call_old = function(self, method, args, support) {
	f = self[[method]]
	if (!is.function(f)) {
		edi_unified_raise(self, method, paste0(method, "_not_available"),
			why = sprintf("the object has no %s() method", method))
	}
	known = names(support$method_defaults[[method]] %||% list())
	fm = names(formals(f))
	if (!identical(fm, "...") && !("..." %in% fm)) args = args[names(args) %in% fm]
	else if (length(known)) args = args[names(args) %in% c(known, "alpha", "delta")]
	do.call(f, args)
}

edi_unified_control_args = function(control, verb_is_pval = TRUE) {
	out = list()
	for (nm in EDI_UNIFIED_RESULT_CHANGING_CONTROLS) {
		v = control[[nm]]
		if (!identical(v, "auto")) out[nm] = list(v)
	}
	if (!verb_is_pval) out$min_fraction_usable_samples = NULL
	out$show_progress = if (identical(control$show_progress, "auto")) interactive() else isTRUE(control$show_progress)
	out
}

edi_unified_explicit = function(spec, nm) nm %in% (attr(spec, "explicit", exact = TRUE) %||% character())

#' Build the old-method call for a resolved procedure spec and verb: the family's `old_args` hook
#' builds the arguments from this context (only the tuning the caller set explicitly is passed on).
#' @keywords internal
#' @noRd
edi_unified_old_call = function(self, private, call, support) {
	spec = call$spec; verb = call$verb
	ctx = list(self = self, private = private, call = call, support = support, spec = spec, a = spec$args, verb = verb,
		mode = edi_unified_spec_mode(spec), method = attr(spec, "old_method", exact = TRUE),
		ex = function(nm) edi_unified_explicit(spec, nm),
		add = function(lst, nm, val, when = TRUE) { if (isTRUE(when)) lst[nm] = list(val); lst },
		scalar = if (identical(verb, "ci")) list(alpha = call$alpha) else if (identical(verb, "pval")) list(delta = call$old_delta %||% call$delta) else list(),
		ctrl = edi_unified_control_args(call$control, identical(verb, "pval")),
		numerics = edi_unified_numerics_set(call$control),
		resample_arg = function(r) if (identical(r, "design_default")) NULL else r)
	hook = edi_unified_family_hook(spec$family, "old_args")
	list(method = ctx$method, args = if (is.function(hook)) hook(ctx) else ctx$scalar)
}

# ---- the per-family state a call needs -----------------------------------------------------------------

edi_unified_call_state = function(self, private, call) {
	spec = call$spec
	st = list(estimate_type = call$estimate_type, estimand = call$estimand, num_cores = if (is.numeric(call$control$num_cores)) call$control$num_cores)
	if (is.null(spec)) return(st)
	# TODO-6: a test that ignores the estimate type (the likelihood tests, DECISION-v1.1.0-TODO-5a
	# addendum) runs under "raw", so nothing it computes (a search centre, a start value) reads the
	# corrected estimate; its result still reports the requested type as ignored.
	if (isTRUE(edi_unified_family_hook(spec$family, "ignores_estimate_type")(spec))) st$estimate_type = "raw"
	seed = spec$args$seed
	if (is.numeric(seed)) st$seed = seed
	info = spec$args$information
	if (!is.null(info) && !identical(info, "not_applicable")) st$information_preference = if (identical(info, "adaptive")) "auto" else info
	# The stored switches the family needs (e.g. the testing type of an asymptotic test).
	st = edi_unified_family_hook(spec$family, "call_state")(self, call, st)
	st
}

# ---- dispatch -------------------------------------------------------------------------------------------

#' Compute one resolved verb call through today's implementations. Returns list(value, statistic,
#' diagnostics).
#' @keywords internal
#' @noRd
edi_unified_dispatch = function(self, private, call, support, draws = NULL) {
	# `self` / `private` here are the call's execution object (the caller's object or a pooled work object).
	spec = call$spec
	state = edi_unified_call_state(self, private, call)
	ctx = list(self = self, private = private, call = call, support = support, spec = spec, a = spec$args, verb = call$verb,
		mode = edi_unified_spec_mode(spec), draws = draws, state = state,
		run = function(fn) edi_unified_with_state(self, private, state, fn),
		old = function() {
			oc = edi_unified_old_call(self, private, call, support)
			edi_unified_with_state(self, private, state, function() edi_unified_call_old(self, oc$method, oc$args, support))
		})
	hook = edi_unified_family_hook(spec$family, "dispatch")
	out = if (is.function(hook)) hook(ctx) else list(value = ctx$old())
	if (!is.list(out) || is.null(names(out)) || !("value" %in% names(out))) out = list(value = out)
	out$statistic = out$statistic %||% NULL
	out$diagnostics = out$diagnostics %||% list()
	out
}

#' The resampling-draw plan of a call (the family's `draws_plan` hook): its approximate_*_distribution
#' method and arguments, or NULL for a family with no draws.
#' @keywords internal
#' @noRd
edi_unified_draws_plan = function(call) edi_unified_family_hook(call$spec$family, "draws_plan")(call)

#' Whether the call's own procedure draws through the family's approximate_*_distribution method
#' (the family's `draws_shared` hook); resampled_draws() is not offered otherwise.
#' @keywords internal
#' @noRd
edi_unified_draws_shared = function(call) edi_unified_family_hook(call$spec$family, "draws_shared")(call)

#' Compute a call's draws on a work object with the call's seed, tuning and state.
#' @keywords internal
#' @noRd
edi_unified_draws_compute = function(work, call, plan, state, support) {
	args = plan[[2L]]
	args = args[!vapply(args, is.null, logical(1))]
	d = edi_unified_with_state(work, work$.__enclos_env__$private, state, function() edi_unified_call_old(work, plan[[1L]], args, support))
	if (is.list(d) && !is.null(d$distribution)) d$distribution else d
}

#' A lazy handle on a call's draws, stored on the result: a small environment (parent: the empty
#' environment) holding a reference to the inference object, never a copy. On first access the draws
#' are computed on a fresh work object with the call's seed, tuning and state (the same starting state
#' and seed as the call's own computation, so the draws its procedure drew: verified against the golden
#' approximate_*_distribution snapshot), memoized on the object (shared by a p-value and an interval
#' from the same spec and seed), kept in the handle, and the object reference is then dropped. Phase 2
#' replaces this with the families returning their own draws.
#' @keywords internal
#' @noRd
edi_unified_draws_ref = function(self, private, call, plan, state, support) {
	ref = new.env(parent = emptyenv())
	ref$obj = self
	ref$data_signature = edi_unified_data_signature(private)
	ref$key = paste0("draws:", digest::digest(list(class(self)[1L], plan, state$seed, call$estimate_type, call$estimand,
		ref$data_signature, private$optimization_alg, private$likelihood_test_variance, private$harden), algo = "xxhash64"))
	ref$plan = plan; ref$state = state
	ref$support = list(method_defaults = support$method_defaults[plan[[1L]]])
	ref$limit = call$control$cache_limit %||% 100L
	ref
}

edi_unified_draws_get = function(ref) {
	if (!is.null(ref$draws)) return(ref$draws)
	obj = ref$obj
	priv = obj$.__enclos_env__$private
	if (!identical(edi_unified_data_signature(priv), ref$data_signature)) {
		stop(structure(class = c("edi_no_draws", "error", "condition"), list(call = NULL,
			message = "The inference object's data changed after this result was computed, so its draws cannot be recomputed.")))
	}
	hit = edi_unified_memo_get(priv, ref$key)
	d = if (!is.null(hit)) hit$value else {
		v = edi_unified_draws_compute(edi_unified_work_object(obj), NULL, ref$plan, ref$state, ref$support)
		edi_unified_memo_put(priv, ref$key, v, ref$limit)
		v
	}
	ref$draws = d
	rm(list = c("obj", "support"), envir = ref)
	d
}

#' A fresh isolated object (used for resampled_draws() recomputation): a duplicate() of the caller's object with
#' empty result caches, no memo and no pool, keeping the caller's verbose setting.
#' @keywords internal
#' @noRd
edi_unified_work_object = function(self) {
	work = self$duplicate(verbose = isTRUE(self$.__enclos_env__$private$verbose))
	wp = work$.__enclos_env__$private
	edi_reset_fit_state(wp)
	wp$unified_memo = NULL
	wp$unified_pool = NULL
	wp$estimate_context = NULL
	wp$estimate_context_store = NULL
	# A work object starts as a freshly constructed object would: no fit, no warm start (the caller's
	# fit history would otherwise move iterative solvers to a slightly different optimum).
	if (is.function(wp$clear_fit_warm_start)) wp$clear_fit_warm_start()
	if (exists("cached_mod", envir = wp, inherits = FALSE)) wp$cached_mod = NULL
	work
}

# The stored switches a call's context sets, in the order the golden snapshot applied its setters.
# estimand and estimate_type are not among them since TODO-6: they are the call's estimate context.
EDI_UNIFIED_CONTEXT_SWITCHES = c(information_preference = "information_preference", testing_type = "testing_type")

edi_unified_current_switch = function(self, private, nm) {
	getter = self[[paste0("get_", nm)]]
	if (!is.function(getter)) return(NULL)
	tryCatch(getter(), error = function(e) NULL)
}

#' The object a call computes on (Phase 1 performance design, keeping the isolation guarantees).
#'  * When the call's information preference and testing type are the object's own stored ones, the
#'    caller's object itself: exactly what the old method did, so its fit and caches are reused across
#'    calls (a new alpha / delta does not refit). The call's estimate type and estimand never need
#'    another object (TODO-6): they run as its estimate context on whichever object computes, with
#'    the context-dependent caches partitioned by context.
#'  * Otherwise a work object from a small per-object pool keyed by (those switches, the call's
#'    estimand, data signature, the subclass state key): built once by duplicate() with empty result
#'    caches, the switches set on it permanently, then reused, so fits built under that context are
#'    reused but never reach the caller's object or another context.
#' Seeded (resampling) calls are additionally isolated by edi_unified_run_isolated().
#' @keywords internal
#' @noRd
edi_unified_exec_object = function(self, private, state) {
	need = list()
	for (nm in names(EDI_UNIFIED_CONTEXT_SWITCHES)) {
		target = state[[nm]]
		if (is.null(target)) next
		if (!identical(edi_unified_current_switch(self, private, nm), target)) need[[nm]] = target
	}
	if (!length(need)) return(self)
	# The FULL context: switches the call does not name take the class defaults (wald testing, "auto"
	# information), never the caller's stored values, so the pool key and the work object do not
	# depend on the caller's switches (Phase 1 review round 3). The call's estimand is in the key
	# because the testing type is set (and checked) under it.
	ctx = list()
	for (nm in names(EDI_UNIFIED_CONTEXT_SWITCHES)) {
		if (is.null(edi_unified_current_switch(self, private, nm)) && is.null(state[[nm]])) next
		ctx[[nm]] = state[[nm]] %||% EDI_UNIFIED_CONTEXT_DEFAULTS[[nm]]
	}
	call_estimand = if (is.function(self$set_estimand)) state$estimand
	key = digest::digest(list(ctx, call_estimand, edi_unified_data_signature(private), edi_unified_state_key(private),
		private$optimization_alg, private$likelihood_test_variance, private$harden), algo = "xxhash64")
	pool = private$unified_pool %||% list(objects = list(), order = character())
	work = pool$objects[[key]]
	if (is.null(work)) {
		work = edi_unified_work_object(self)
		wp = work$.__enclos_env__$private
		# Order matters: the testing type is first reset to "wald" (valid under every estimand), then
		# the information preference and the requested testing type, all under the call's estimand
		# (its estimate context, so the stored estimand of the work object is not written).
		steps = list(c("testing_type", "wald"), c("information_preference", ctx$information_preference),
			c("testing_type", ctx$testing_type))
		edi_with_estimate_context(wp, NULL, call_estimand, function() for (st in steps) {
			nm = st[1L]; target = if (length(st) > 1L) st[2L] else NULL
			if (is.null(target) || is.null(ctx[[nm]]) || identical(edi_unified_current_switch(work, wp, nm), target)) next
			setter = work[[paste0("set_", nm)]]
			tryCatch(setter(target), error = function(e) {
				if (inherits(e, c("edi_unsupported_procedure", "edi_estimand_not_supported", "edi_estimate_type_not_supported", "edi_invalid_argument"))) stop(e)
				edi_unified_raise(self, nm, paste0(nm, "_context_not_supported"),
					why = sprintf("%s = \"%s\" cannot be set for this call (%s)", nm, target, conditionMessage(e)),
					label = paste0("this call's ", gsub("_", " ", nm)))
			})
		})
		pool$objects[[key]] = work
		pool$order = c(pool$order, key)
		while (length(pool$order) > EDI_UNIFIED_POOL_LIMIT) {
			pool$objects[[pool$order[1L]]] = NULL
			pool$order = pool$order[-1L]
		}
		private$unified_pool = pool
	}
	work
}
EDI_UNIFIED_POOL_LIMIT = 4L
EDI_UNIFIED_CONTEXT_DEFAULTS = list(information_preference = "auto", testing_type = "wald")

#' Run `fn()` for a call on `obj`. A seeded (resampling) call runs on empty result caches and leaves
#' the object's caches and warm starts as they were: today's resampling caches are not keyed by seed,
#' so this is what keeps a per-call seed honoured and out of later calls (Phase 1 review HIGH 2).
#' Other calls run directly, so the fit they build is reused by the next call.
#' @keywords internal
#' @noRd
edi_unified_run_isolated = function(obj, state, fn) {
	op = obj$.__enclos_env__$private
	if (!is.numeric(state$seed)) return(edi_unified_with_state(obj, op, state, fn))
	# Every data field of the object (not its methods, not the verbs' own memo / pool / caches) is
	# restored afterwards: today's classes cache fit pieces in many private fields (cached_values, the
	# warm starts, cached_mod, cached_design_matrix, best_X_colnames, ...), none keyed by seed.
	# Lazy components install their constants (e.g. bootstrap_pval_types) into fields that are NULL
	# until first use; install them all first, so restoring the fields below cannot undo an install.
	edi_unified_install_lazy_components(obj)
	keep = function(nm) !startsWith(nm, "unified_") && !startsWith(nm, ".__") && !identical(nm, "compute_estimate_impl")
	names0 = Filter(keep, ls(op, all.names = TRUE))
	names0 = names0[!vapply(names0, function(nm) is.function(get(nm, envir = op, inherits = FALSE)), logical(1))]
	saved = mget(names0, envir = op)
	on.exit({
		# Fields that first appear during the call are result caches (the lazy components' constants were
		# installed before the snapshot), so they are cleared too.
		for (nm in setdiff(Filter(keep, ls(op, all.names = TRUE)), names0)) {
			v = get(nm, envir = op, inherits = FALSE)
			if (!is.function(v) && !bindingIsLocked(nm, op)) assign(nm, NULL, envir = op)
		}
		for (nm in names0) {
			if (bindingIsLocked(nm, op)) next
			assign(nm, saved[[nm]], envir = op)
		}
	}, add = TRUE)
	# v1.1.0-TODO-299 (family e): the whole fit state, not only cached_values (edi_reset_fit_state()).
	edi_reset_fit_state(op)
	edi_unified_with_state(obj, op, state, fn)
}

#' Install every lazy inference component still pending on an object (once per object).
#' @keywords internal
#' @noRd
edi_unified_install_lazy_components = function(obj) {
	op = obj$.__enclos_env__$private
	if (isTRUE(op$unified_lazy_installed)) return(invisible(NULL))
	done = character()
	for (env in list(obj, op)) for (nm in ls(env, all.names = TRUE)) {
		f = get0(nm, envir = env, inherits = FALSE)
		comp = if (is.function(f)) attr(f, "inference_lazy_component_stub", exact = TRUE) else NULL
		if (is.null(comp) || comp %in% done) next
		# Installed exactly as the stub itself would (from a frame closed over the stub's own R6
		# enclosing environment), so the installed methods keep their `super` (see
		# install_lazy_inference_component()).
		g = function() NULL
		body(g) = substitute(FN(self, private, class(self)[1L], COMP), list(FN = install_lazy_inference_component, COMP = comp))
		environment(g) = environment(f)
		g()
		done = c(done, comp)
	}
	op$unified_lazy_installed = TRUE
	invisible(NULL)
}

#' Data signature of y, w, X and censoring, cached against the vectors it was computed from
#' (identical() is a pointer comparison when they are unchanged, so a repeat call does not re-hash).
#' @keywords internal
#' @noRd
edi_unified_data_signature = function(private) {
	cur = list(private$y, private$w, private$X, private$dead, private$y_L, private$y_R)
	sc = private$unified_sig_cache
	if (!is.null(sc) && identical(sc$ref, cur)) return(sc$sig)
	sig = private$stable_signature(cur)
	private$unified_sig_cache = list(ref = cur, sig = sig)
	sig
}

#' Extra memo / pool key material from a subclass's private$unified_state_key() hook (NULL by default).
#' @keywords internal
#' @noRd
edi_unified_state_key = function(private) {
	f = private$unified_state_key
	if (is.function(f)) f() else NULL
}

#' edi_validate_call() with its result cached per object on the raw call (verb, arguments) and
#' everything resolution reads from the object (its seeds, stored switches, subclass state key), so a
#' repeated or warm call (new alpha / delta) skips re-validation. Refusals are not cached.
#' @keywords internal
#' @noRd
edi_unified_validate_cached = function(verb, self, private, args) {
	sw = lapply(names(EDI_UNIFIED_CONTEXT_SWITCHES), function(nm) edi_unified_current_switch(self, private, nm))
	# alpha and delta do not change the resolution: they are checked against the schema on every call
	# and kept out of the key, so a warm call with a new alpha / delta is a cache hit.
	keyed = args[setdiff(names(args), c("alpha", "delta"))]
	# The data signature is in the per-object key (Phase 2, family (c)): a data-dependent predicate
	# (the randomization shift domain) must not be served stale when the object's response changes.
	key = digest::digest(list(verb, lapply(keyed, function(v) if (inherits(v, "edi_spec")) unclass(v) else v),
		private$seed, private$unified_seed, sw, edi_unified_state_key(private), edi_unified_data_signature(private)), algo = "xxhash64")
	cache = private$unified_call_cache %||% list()
	hit = cache[[key]]
	# Across objects (a simulation loop builds a new object per draw): a call whose resolution reads only
	# the class, the design class and the response type (Wald with the class SE, the asymptotic and exact
	# tests, the plain estimate) is cached package-wide on those.
	des = private$des_obj
	xkey = digest::digest(list(class(self), class(des)[1L], tryCatch(des$get_response_type(), error = function(e) NULL),
		verb, lapply(keyed, function(v) if (inherits(v, "edi_spec")) unclass(v) else v), sw, edi_unified_state_key(private)), algo = "xxhash64")
	if (is.null(hit)) hit = EDI_UNIFIED_RESOLUTION_CACHE[[xkey]]
	if (is.null(hit)) {
		hit = edi_validate_call(verb, self, args)
		if (length(cache) >= 64L) cache = cache[-1L]
		cache[[key]] = hit
		private$unified_call_cache = cache
		if (edi_unified_resolution_is_design_free(hit)) {
			if (length(ls(EDI_UNIFIED_RESOLUTION_CACHE)) >= 512L) rm(list = ls(EDI_UNIFIED_RESOLUTION_CACHE), envir = EDI_UNIFIED_RESOLUTION_CACHE)
			assign(xkey, hit, envir = EDI_UNIFIED_RESOLUTION_CACHE)
		}
		return(hit)
	}
	where = paste0(class(self)[1L], "$compute_", verb, "()")
	for (nm in intersect(c("alpha", "delta"), names(args))) {
		if (!(verb %in% EDI_UNIFIED_VERB_SCHEMA[[nm]]$verbs)) next
		hit[nm] = list(edi_schema_check_arg(EDI_UNIFIED_VERB_SCHEMA[[nm]], args[[nm]], where, nm))
	}
	if (!is.null(hit$alpha) && (hit$alpha <= 0 || hit$alpha >= 1)) edi_stop_invalid_argument(where, "alpha", hit$alpha, "a number strictly between 0 and 1")
	if (identical(verb, "pval")) hit = edi_unified_check_delta(self, edi_unified_class_support(self) %||% edi_unified_live_support(self), hit)
	hit
}

EDI_UNIFIED_RESOLUTION_CACHE = new.env(parent = emptyenv())

#' Whether a resolved call depends only on the class, design class and response type (no seed, no
#' design-structure-dependent resolution such as a jackknife unit or a bootstrap type).
#' @keywords internal
#' @noRd
edi_unified_resolution_is_design_free = function(call) {
	sp = call$spec
	if (is.null(sp)) return(identical(call$estimate_type, "raw"))
	isTRUE(edi_unified_family_hook(sp$family, "design_free")(sp))
}

# ---- memoization (§8) ------------------------------------------------------------------------------------

#' The memo key: a hash of the resolved request (verb, resolved spec, estimand, estimate type, seed,
#' alpha / delta / alternative, the result-changing controls), the data signature (y, w, X, censoring)
#' and the object state that can still change a result in Phase 1 (optimizer, likelihood-test variance).
#' @keywords internal
#' @noRd
edi_unified_memo_key = function(self, private, call) {
	sp = call$spec
	spec_part = if (inherits(sp, "edi_spec")) list(sp$family, lapply(sp$args, function(v) if (inherits(v, "edi_spec")) unclass(v) else v)) else NULL
	data_sig = edi_unified_data_signature(private)
	ctrl = call$control[EDI_UNIFIED_RESULT_CHANGING_CONTROLS]
	# A worker intentionally suppresses procedure-NA warnings. Its memo
	# entries must not replace (or replay) a public call's warnings.
	digest::digest(list(class(self)[1L], call$verb, spec_part, call$estimand, call$estimate_type,
		call$alpha, call$delta, call$alternative, ctrl, data_sig,
		private$optimization_alg, private$likelihood_test_variance, private$harden, edi_unified_state_key(private),
		private$active_resampling_operation), algo = "xxhash64")
}

edi_unified_memo_get = function(private, key) {
	m = private$unified_memo
	if (is.null(m)) return(NULL)
	m$values[[key]]
}

#' Store a memo entry: the value and the warnings its computation raised, so a hit re-raises them.
#' @keywords internal
#' @noRd
edi_unified_memo_put = function(private, key, value, limit = 100L, warnings = list()) {
	m = private$unified_memo %||% list(values = list(), order = character())
	if (limit <= 0L) return(invisible(NULL))
	m$values[[key]] = list(value = value, warnings = warnings)
	m$order = c(setdiff(m$order, key), key)
	while (length(m$order) > limit) {
		drop = m$order[1L]
		m$values[[drop]] = NULL
		m$order = m$order[-1L]
	}
	private$unified_memo = m
	invisible(NULL)
}

#' Return a memo hit, re-raising the warnings the original computation raised.
#' @keywords internal
#' @noRd
edi_unified_memo_replay = function(hit) {
	for (w in hit$warnings) warning(w)
	hit$value
}

#' Run `fn()` recording (not muffling) the warnings it raises.
#' @keywords internal
#' @noRd
edi_unified_record_warnings = function(fn) {
	collected = list()
	value = withCallingHandlers(fn(), warning = function(w) collected[[length(collected) + 1L]] <<- w)
	list(value = value, warnings = collected)
}

# ---- the verbs -----------------------------------------------------------------------------------------

#' The shared body of compute_se() / compute_pval() / compute_ci().
#' @keywords internal
#' @noRd
edi_unified_verb = function(self, private, verb, procedure, estimate_type, estimand, alpha = NULL, delta = NULL,
                            alternative = NULL, control = NULL) {
	args = list(procedure = procedure, estimate_type = estimate_type, estimand = estimand, control = control %||% edi_control())
	if (!is.null(alpha)) args$alpha = alpha
	if (!is.null(delta)) args$delta = delta
	if (!is.null(alternative)) args$alternative = alternative
	call = edi_unified_validate_cached(verb, self, private, args)
	support = edi_unified_class_support(self) %||% edi_unified_live_support(self)
	key = edi_unified_memo_key(self, private, call)
	hit = edi_unified_memo_get(private, key)
	if (!is.null(hit)) return(edi_unified_memo_replay(hit))
	state = edi_unified_call_state(self, private, call)
	work = edi_unified_exec_object(self, private, state)
	wp = work$.__enclos_env__$private
	plan = edi_unified_draws_plan(call)
	rec = edi_unified_record_warnings(function() edi_unified_run_isolated(work, state,
		function() edi_unified_verb_compute(self, private, work, wp, call, state, support, plan)))
	out = rec$value
	spec = call$spec
	lik_test = isTRUE(edi_unified_family_hook(spec$family, "ignores_estimate_type")(spec))
	# Phase 2 (families (b), (c)): a dispatch may report that another procedure produced the value
	# (DECISION-v1.1.0-TODO-299o fallback), and may hand over its own draws and bias. Exact matching
	# throughout: `out$draws` would partially match `draws_note`.
	res = new_edi_result(out$value, quantity = verb, spec = out[["procedure_used", exact = TRUE]] %||% spec, estimand = call$estimand,
		estimate_type = if (lik_test) paste0(call$estimate_type, " (ignored by this test)") else call$estimate_type,
		seed = spec$args$seed, alpha = call$alpha, delta = call$delta, alternative = call$alternative,
		control = call$control[EDI_UNIFIED_RESULT_CHANGING_CONTROLS],
		nonestimable_reason = out[["nonest", exact = TRUE]],
		diagnostics = out[["diagnostics", exact = TRUE]], draws = out[["draws", exact = TRUE]],
		statistic = out[["statistic", exact = TRUE]], bias = out[["bias", exact = TRUE]],
		inference_class = class(self)[1L])
	edi_unified_memo_put(private, key, res, call$control$cache_limit, rec$warnings)
	res
}

#' The body of one verb computation on its execution object (a top-level function, so it is
#' byte-compiled once rather than as a fresh closure per call).
#' @keywords internal
#' @noRd
edi_unified_verb_compute = function(self, private, work, wp, call, state, support, plan) {
	verb = call$verb
	draws = NULL
	# compute_se() with the bootstrap is the SD of the draws: drawn here, in this call's isolation.
	if (identical(verb, "se") && identical(call$spec$family, "bootstrap") && !is.null(plan)) {
		args = plan[[2L]]
		args = args[!vapply(args, is.null, logical(1))]
		d = edi_unified_call_old(work, plan[[1L]], args, support)
		draws = if (is.list(d) && !is.null(d$distribution)) d$distribution else d
	}
	out = edi_unified_dispatch(work, wp, call, support, draws)
	out$nonest = if (isTRUE(wp$cached_values$nonestimable)) wp$cached_values$nonestimable_reason else NULL
	if ("draws" %in% names(out)) {
		# Phase 2 (families (b), (c)): the family's dispatch returned the draws its own computation
		# used, so the result needs no reference to the inference object. NULL: it recorded none and
		# says why in draws_note.
		if (is.null(out[["draws", exact = TRUE]]) && !is.null(out[["draws_note", exact = TRUE]])) {
			out$diagnostics$draws_note = out[["draws_note", exact = TRUE]]
		}
	} else {
		out$draws = if (!is.null(draws)) draws else if (!is.null(plan) && edi_unified_draws_shared(call))
			edi_unified_draws_ref(self, private, call, plan, state, support)
		if (!is.null(plan) && !edi_unified_draws_shared(call)) {
			out$diagnostics$draws_note = "this procedure resamples second-level statistics, or the class computes it without recording its draws; resampled_draws() is not offered for it yet"
		}
	}
	out
}

#' compute_estimate() with verb arguments (the instance wrapper's slow path), computed on an
#' isolated work object like the other verbs.
#' @keywords internal
#' @noRd
edi_unified_verb_estimate = function(self, private, estimate_type = "auto", estimand = "auto", procedure = "auto", control = NULL) {
	call = edi_unified_validate_cached("estimate", self, private, list(procedure = procedure, estimate_type = estimate_type,
		estimand = estimand, control = control %||% edi_control()))
	key = edi_unified_memo_key(self, private, call)
	hit = edi_unified_memo_get(private, key)
	if (!is.null(hit)) return(edi_unified_memo_replay(hit))
	et = call$estimate_type
	spec = call$spec
	seed = if (!is.null(spec) && is.numeric(spec$args$seed)) spec$args$seed else NULL
	state = list(estimand = call$estimand, estimate_type = et, seed = seed,
		num_cores = if (is.numeric(call$control$num_cores)) call$control$num_cores)
	explicit = !is.null(spec) && length(setdiff(attr(spec, "explicit", exact = TRUE) %||% character(), c("statistic", "seed"))) > 0L
	work = edi_unified_exec_object(self, private, if (explicit) utils::modifyList(state, list(estimate_type = "raw")) else state)
	wp = work$.__enclos_env__$private
	raw_fn = function() wp$compute_estimate_impl()
	rec = edi_unified_record_warnings(function() edi_unified_run_isolated(work, list(seed = seed, num_cores = state$num_cores), function() {
		# TODO-6: an estimate in another context (a corrected type, another estimand) is isolated from
		# the object as a whole, including its raw-context pieces (the jackknife bias and the
		# explicit-procedure path below refit the object), so no later call on it moves.
		iso = if (edi_unified_state_matches(work, wp, state)) NULL else
			edi_estimate_context_enter(wp, et, if (is.function(work$set_estimand)) call$estimand, self = work)
		if (is.function(iso)) on.exit(iso(), add = TRUE)
		value = if (identical(et, "raw") || !explicit) {
			edi_unified_with_state(work, wp, state, raw_fn)
		} else {
			edi_unified_with_state(work, wp, utils::modifyList(state, list(estimate_type = "raw")), function() {
				if (identical(et, "param_bootstrap")) {
					args = list(B = spec$args$B, show_progress = FALSE, max_attempts_per_replicate = spec$args$max_attempts_per_replicate)
					if (!identical(call$control$min_number_usable_samples, "auto")) args$min_number_usable_samples = call$control$min_number_usable_samples
					do.call(work$compute_param_bootstrap_estimate, args)
				} else {
					work$compute_jackknife_estimate(unit = spec$args$unit)
				}
			})
		}
		nonest = if (isTRUE(wp$cached_values$nonestimable)) wp$cached_values$nonestimable_reason else NULL
		bias = NULL
		if (identical(et, "jackknife_bc")) {
			bias = tryCatch(edi_unified_with_state(work, wp, utils::modifyList(state, list(estimate_type = "raw")),
				function() work$compute_jackknife_bias_estimate(unit = spec$args$unit)), error = function(e) NA_real_)
		} else if (identical(et, "param_bootstrap")) {
			raw = tryCatch(edi_unified_with_state(work, wp, list(estimand = call$estimand, estimate_type = "raw"), raw_fn),
				error = function(e) NA_real_)
			bias = as.numeric(raw)[1L] - as.numeric(value)[1L]
		}
		list(value = value, bias = bias, nonest = nonest)
	}))
	out = rec$value
	res = new_edi_result(out$value, quantity = "estimate", spec = spec, estimand = call$estimand, estimate_type = et,
		seed = seed, control = call$control[EDI_UNIFIED_RESULT_CHANGING_CONTROLS],
		nonestimable_reason = out$nonest, bias = out$bias, inference_class = class(self)[1L])
	edi_unified_memo_put(private, key, res, call$control$cache_limit, rec$warnings)
	res
}

#' Install the unified compute_estimate() on one object (DESIGN, Phase 1): every class keeps its own
#' compute_estimate(estimate_only = FALSE) as the implementation (moved to
#' private$compute_estimate_impl); the public binding becomes a wrapper whose fast path (no verb
#' argument given) calls the implementation unchanged, so the ~156 internal callers, the bootstrap
#' workers and every existing override behave exactly as before; any verb argument (estimate_type,
#' estimand, procedure, control) takes the verb path and returns an edi_result. A lazy-component stub
#' is not wrapped here: install_lazy_inference_component() calls back once the real method exists.
#' @keywords internal
#' @noRd
edi_unified_install_estimate_verb = function(self, private) {
	if (!is.null(private$compute_estimate_impl)) return(invisible(NULL))
	orig = self[["compute_estimate"]]
	if (!is.function(orig) || !is.null(attr(orig, "inference_lazy_component_stub", exact = TRUE))) return(invisible(NULL))
	private$compute_estimate_impl = orig
	# The wrapper is closed over the method's own R6 enclosing environment (so clone() re-binds it), whose
	# parent is the EDI namespace for package classes but the global environment for a user's subclass
	# that overrides compute_estimate(): so the package internals are reached through the namespace.
	wrapper = function(estimate_type = "auto", estimand = "auto", procedure = "auto", control = NULL, ...) {
		if (missing(estimate_type) && missing(estimand) && missing(procedure) && missing(control)) {
			return(private$compute_estimate_impl(...))
		}
		# 1.0.x positional form compute_estimate(TRUE) / compute_estimate(FALSE): estimate_only.
		if (!missing(estimate_type) && is.logical(estimate_type) && length(estimate_type) == 1L && !is.na(estimate_type) &&
				missing(estimand) && missing(procedure) && missing(control) && !...length()) {
			return(private$compute_estimate_impl(estimate_only = estimate_type))
		}
		ns = asNamespace("EDI")
		if (...length()) {
			stop(ns$edi_invalid_argument_condition(paste0(class(self)[1L], "$compute_estimate()"), "...", list(...),
				c("estimate_type", "estimand", "procedure", "control"), "estimate_only cannot be combined with the verb arguments."))
		}
		ns$edi_unified_verb_estimate(self, private, estimate_type, estimand, procedure, control)
	}
	environment(wrapper) = environment(orig)
	if (bindingIsLocked("compute_estimate", self)) edi_unlock_binding_cpp("compute_estimate", self)
	self[["compute_estimate"]] = wrapper
	invisible(NULL)
}

#' get_summary() with the unified arguments (thin first version, Phase 1): a one-row treatment table
#' (Estimate, SE, p-value, CI and the procedure) built from the four verbs with the same procedure.
#' The full §7 table (β_j rows) is v1.1.0-TODO-299 plan TODO-8.
#' @keywords internal
#' @noRd
edi_unified_summary = function(self, private, alpha, procedure, estimate_type, estimand, control) {
	est = self$compute_estimate(estimate_type = estimate_type, estimand = estimand, control = control)
	safe = function(expr) tryCatch(expr, error = function(e) e)
	ci = safe(self$compute_ci(alpha = alpha, procedure = procedure, estimate_type = estimate_type, estimand = estimand, control = control))
	pv = safe(self$compute_pval(procedure = procedure, estimate_type = estimate_type, estimand = estimand, control = control))
	sp = if (inherits(ci, "edi_result")) procedure_used(ci) else if (inherits(pv, "edi_result")) procedure_used(pv) else NULL
	se_proc = if (!is.null(sp) && sp$family %in% c("wald", "bootstrap", "jackknife") && !identical(edi_unified_spec_mode(sp), "m_out_of_n")) sp else "auto"
	se = safe(self$compute_se(procedure = se_proc, estimate_type = estimate_type, estimand = estimand, control = control))
	num = function(x, i = 1L) if (inherits(x, "edi_result")) as.numeric(x)[i] else NA_real_
	tab = data.frame(Estimate = num(est), `Std. Error` = num(se), `p-value` = num(pv), lower = num(ci, 1L), upper = num(ci, 2L),
		procedure = if (is.null(sp)) NA_character_ else format(sp), check.names = FALSE, row.names = "treatment", stringsAsFactors = FALSE)
	names(tab)[4:5] = sprintf(c("%g%% lower", "%g%% upper"), 100 * (1 - alpha))
	notes = c(if (inherits(ci, "error")) paste0("CI: ", conditionMessage(ci)), if (inherits(pv, "error")) paste0("p-value: ", conditionMessage(pv)),
		if (inherits(se, "error")) paste0("SE: ", conditionMessage(se)))
	attr(tab, "notes") = notes
	print(tab)
	if (length(notes)) cat(paste0("Note: ", notes, collapse = "\n"), "\n", sep = "")
	invisible(tab)
}

#' Drop every memoized result and the object's resampling caches (§8).
#' @keywords internal
#' @noRd
edi_unified_clear_cache = function(self, private) {
	private$unified_memo = NULL
	private$unified_pool = NULL
	private$unified_sig_cache = NULL
	private$unified_call_cache = NULL
	private$estimate_context_store = NULL
	edi_reset_fit_state(private)
	invisible(self)
}

#' Number of memoized results, pooled work objects, and the memory the caches use (§8): the memo,
#' the object's result caches and fitted model, and each pooled work object's result caches and fit.
#' @keywords internal
#' @noRd
edi_unified_cache_size = function(self, private) {
	m = private$unified_memo
	n = if (is.null(m)) 0L else length(m$order)
	fit_bytes = function(p) as.numeric(utils::object.size(p$cached_values)) +
		if (exists("cached_mod", envir = p, inherits = FALSE)) as.numeric(utils::object.size(p$cached_mod)) else 0
	pool = private$unified_pool$objects %||% list()
	pool_bytes = sum(vapply(pool, function(w) fit_bytes(w$.__enclos_env__$private), numeric(1)))
	bytes = as.numeric(utils::object.size(m)) + fit_bytes(private) + pool_bytes
	c(entries = n, pool_objects = length(pool), bytes = bytes)
}

