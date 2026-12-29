# v1.1.0-TODO-299, Phase 1 (unified_procedure_api.md TODO-4 and TODO-5, §3, §8): the four verbs and
# get_summary(), dispatching to TODAY's implementations (the old public procedure methods), with
# memoization keyed on the resolved request.
#
# Phase 1 dispatch rule: each verb validates and resolves its arguments from the registry
# (edi_validate_call()), then calls the old public method that names the same procedure, passing only
# the tuning the caller gave explicitly (an "auto" value is left to the old method's own default,
# which is exactly what edi_resolve_spec() records). The per-call estimate_type and estimand run as
# the call's estimate context (TODO-6, unified_api_family_estimate.R: never written to the stored
# switches, caches partitioned by context); the per-call information preference and testing type are
# the call's asymptotic context (edi_enter_asymp_call_context(), call-scoped, restored after; the
# objects store no testing type or information preference since v1.1.0-TODO-299 Phase 4).

# ---- per-call object state ----------------------------------------------------------------------------

#' Apply the per-call state (estimand, estimate type, information preference, testing type, cores,
#' seed) for the duration of `fn()`, restoring every one of them afterwards.
#' @keywords internal
#' @noRd
edi_unified_with_state = function(self, private, state, fn) {
	# Fast path (the common case on the caller's own context): nothing to apply, so no restore closures.
	if (is.null(state$num_cores) && !is.numeric(state$seed) && is.null(state$rand_shift) && is.null(state$rand_enumeration) &&
		edi_unified_state_matches(self, private, state)) return(fn())
	restore = list()
	on.exit({
		for (r in rev(restore)) try(r(), silent = TRUE)
	}, add = TRUE)
	# TODO-6: the call's estimate type and estimand are its estimate context, not the stored switches;
	# a call in another context is isolated from the object (its fit and caches are restored after).
	ctx_restore = edi_estimate_context_enter(private, state$estimate_type,
		if (is.function(private$get_supported_estimands_impl)) state$estimand, self = self)
	if (is.function(ctx_restore)) restore[[length(restore) + 1L]] = ctx_restore
	# v1.1.0-TODO-299: the call's information preference and testing type (from its resolved spec) as the
	# call-scoped asymptotic context, restored after
	asymp_restore = edi_enter_asymp_call_context(private, testing_type = state$testing_type, information_preference = state$information_preference)
	if (is.function(asymp_restore)) restore[[length(restore) + 1L]] = asymp_restore
	# DECISION-v1.1.0-TODO-299ah: the randomization sharp-null shift of the call (the response type's)
	if (!is.null(state$rand_shift)) {
		prev_shift = private$rand_call_shift
		private$rand_call_shift = state$rand_shift
		restore[[length(restore) + 1L]] = function() private$rand_call_shift <- prev_shift
	}
	# DECISION-v1.1.0-TODO-299g: an exact randomization test (every assignment of the design) for this call
	if (!is.null(state$rand_enumeration)) {
		prev_enum = private$rand_call_enumeration
		private$rand_call_enumeration = isTRUE(state$rand_enumeration)
		restore[[length(restore) + 1L]] = function() private$rand_call_enumeration <- prev_enum
	}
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
	if (!is.null(state$estimand) && is.function(private$get_supported_estimands_impl) && !identical(edi_effective_estimand(private), state$estimand)) return(FALSE)
	for (nm in names(EDI_UNIFIED_CONTEXT_SWITCHES)) {
		target = state[[nm]]
		if (is.null(target)) next
		cur = edi_unified_current_switch(self, private, nm)
		if (is.null(cur)) next
		if (!identical(cur, target)) return(FALSE)
	}
	TRUE
}

#' The private implementation of a procedure key on an object (NULL when the object has none).
#' @keywords internal
#' @noRd
edi_procedure_impl = function(self, method) {
	priv = self$.__enclos_env__$private
	f = priv[[edi_procedure_private_name(method)]]
	if (is.function(f)) f else NULL
}

#' Call a procedure's private implementation with the arguments it accepts (its formals as harvested in
#' the class-support table; all of them when the method takes `...`).
#' @keywords internal
#' @noRd
edi_unified_call_old = function(self, method, args, support) {
	f = edi_procedure_impl(self, method)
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
	# v1.1.0-TODO-299 (Phase 3 residue): min_fraction_usable_samples is kept for intervals too: the 1.0.x
	# subsampling / m-out-of-n CIs take it (v1.0.6-TODO-204); edi_unified_call_old() drops it for a method
	# without that formal. (It was dropped for every CI, so the CI ignored an explicit cap.)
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
		mode = edi_unified_spec_mode(spec), method = attr(spec, "procedure_key", exact = TRUE),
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
	ref$state_key = edi_unified_state_key(private)
	ref$key = paste0("draws:", digest::digest(list(class(self)[1L], plan, state$seed, call$estimate_type, edi_estimand_key(call$estimand_spec) %||% call$estimand,
		ref$data_signature, ref$state_key), algo = "xxhash64"))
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
	# v1.1.0-TODO-299 Phase 4 review: a recomputation runs under the object's current model state (e.g. after
	# set_optimization_alg()); when that is not the state the result was computed under, the draws would not be
	# its draws (and would be memoized under the old state's key), so they are refused like a data change.
	if (is.null(hit) && !identical(edi_unified_state_key(priv), ref$state_key)) {
		stop(structure(class = c("edi_no_draws", "error", "condition"), list(call = NULL,
			message = "The inference object's model state (e.g. its optimizer) changed after this result was computed, so its draws cannot be recomputed.")))
	}
	d = if (!is.null(hit)) hit$value else {
		v = edi_unified_draws_compute(edi_unified_work_object(obj), NULL, ref$plan, ref$state, ref$support)
		edi_unified_memo_put(priv, ref$key, v, ref$limit)
		v
	}
	ref$draws = d
	rm(list = c("obj", "support", "state_key"), envir = ref)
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
	# v1.1.0-TODO-299: no asymptotic call context carried over from a call running on the original
	if (edi_has_asymp_call_context(wp)) { wp$call_testing_type = NULL; wp$call_information_preference = NULL; wp$call_likelihood_test_variance = NULL }
	# A work object starts as a freshly constructed object would: no fit, no warm start (the caller's
	# fit history would otherwise move iterative solvers to a slightly different optimum).
	if (is.function(wp$clear_fit_warm_start)) wp$clear_fit_warm_start()
	if (exists("cached_mod", envir = wp, inherits = FALSE)) wp$cached_mod = NULL
	work
}

# The switches of a call's asymptotic context (edi_enter_asymp_call_context()), in the order the golden
# snapshot applied its setters. estimand and estimate_type are not among them since TODO-6: they are the
# call's estimate context.
EDI_UNIFIED_CONTEXT_SWITCHES = c(information_preference = "information_preference", testing_type = "testing_type")

# Refs: v1.1.0-TODO-299
#' The value of a switch in effect on an object: the asymptotic call context of the call running on it, or
#' the default outside a call (nothing is stored); NULL for an object without the
#' likelihood tier, which has no such switch.
#' @keywords internal
#' @noRd
edi_unified_current_switch = function(self, private, nm) {
	if (!edi_has_asymp_call_context(private)) return(NULL)
	switch(nm, testing_type = edi_call_testing_type(private), information_preference = edi_call_information_preference(private), NULL)
}

# Refs: unified_procedure_api.md TODO-6
#' The object a call computes on (Phase 1 performance design, keeping the isolation guarantees).
#'  * When the call's information preference and testing type are the ones in effect on the object (the
#'    defaults, or an enclosing call's context), the caller's object itself: exactly what the old method did, so its fit and caches are reused across
#'    calls (a new alpha / delta does not refit). The call's estimate type and estimand never need
#'    another object: they run as its estimate context on whichever object computes, with
#'    the context-dependent caches partitioned by context.
#'  * Otherwise a work object from a small per-object pool keyed by (the call's switches, from its
#'    resolved spec, the call's estimand, data signature, the subclass state key): built once by
#'    duplicate() with empty result caches, the switches checked for it once, then reused (each call
#'    applies its switches as the call's context, edi_unified_with_state()), so fits built under that
#'    context are reused but never reach the caller's object or another context.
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
	# information), never the caller's values, so the pool key and the work object do not depend on the
	# caller's switches (Phase 1 review round 3). The call's estimand is in the key because the testing
	# type is checked under it.
	ctx = list()
	for (nm in names(EDI_UNIFIED_CONTEXT_SWITCHES)) {
		if (is.null(edi_unified_current_switch(self, private, nm)) && is.null(state[[nm]])) next
		ctx[[nm]] = state[[nm]] %||% EDI_UNIFIED_CONTEXT_DEFAULTS[[nm]]
	}
	call_estimand = if (is.function(private$get_supported_estimands_impl)) state$estimand
	key = digest::digest(list(ctx, call_estimand, edi_unified_data_signature(private), edi_unified_state_key(private)),
		algo = "xxhash64")
	pool = private$unified_pool %||% list(objects = list(), order = character())
	work = pool$objects[[key]]
	if (is.null(work)) {
		work = edi_unified_work_object(self)
		wp = work$.__enclos_env__$private
		# v1.1.0-TODO-299: the switches are checked once here, the information preference then the testing
		# type, under the call's estimand (its estimate context, so the stored estimand of the work object is
		# not written); every call on the work object applies them as its call context. A non-default
		# information preference starts with no information source recorded (as the 1.0.x setter left it).
		steps = list(c("information_preference", ctx$information_preference), c("testing_type", ctx$testing_type))
		if (edi_has_asymp_call_context(wp) && !is.null(ctx$information_preference) && !identical(ctx$information_preference, edi_unified_current_switch(work, wp, "information_preference"))) {
			wp$information_source_used = NULL
		}
		edi_with_estimate_context(wp, NULL, call_estimand, function() for (st in steps) {
			nm = st[1L]; target = if (length(st) > 1L) st[2L] else NULL
			if (is.null(target) || is.null(ctx[[nm]]) || identical(edi_unified_current_switch(work, wp, nm), target)) next
			check = wp[[paste0("check_", nm, "_private")]]
			tryCatch(check(target), error = function(e) {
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

# ---- per-subject data roles (Phase 4 item R4) ------------------------------------------------------------
# The data signature in every memo, pool, draws and resolution key hashes the registered per-subject data
# roles, in registration order. A new role (exposure, event_type, treatment_received, a mediator, an
# observed-outcome indicator) is one edi_register_data_role() call here; nothing else changes.

EDI_UNIFIED_DATA_ROLES = new.env(parent = emptyenv())

#' Register a per-subject data role for the data signature: `getter(private)` returns the role's data for
#' an inference object (NULL where the object has none). Re-registering a name replaces its getter and
#' keeps its position.
#' @keywords internal
#' @noRd
edi_register_data_role = function(name, getter) {
	if (!is.character(name) || length(name) != 1L || !nzchar(name) || startsWith(name, ".")) stop("a data role needs a name", call. = FALSE)
	if (!is.function(getter) || length(formals(getter)) < 1L) stop("a data role's getter is function(private)", call. = FALSE)
	ord = get0(".order", envir = EDI_UNIFIED_DATA_ROLES, inherits = FALSE) %||% character()
	assign(name, getter, envir = EDI_UNIFIED_DATA_ROLES)
	assign(".order", union(ord, name), envir = EDI_UNIFIED_DATA_ROLES)
	invisible(NULL)
}

#' The registered data roles' names, in registration order.
#' @keywords internal
#' @noRd
edi_data_role_names = function() get0(".order", envir = EDI_UNIFIED_DATA_ROLES, inherits = FALSE) %||% character()

edi_register_data_role("y", function(private) private$y)
edi_register_data_role("w", function(private) private$w)
edi_register_data_role("X", function(private) private$X)
edi_register_data_role("dead", function(private) private$dead)
edi_register_data_role("y_L", function(private) private$y_L)
edi_register_data_role("y_R", function(private) private$y_R)
# Cluster ids of a cluster-randomized design (the design's cluster column, which is kept out of X).
edi_register_data_role("cluster_ids", function(private) {
	dp = private$des_obj_priv_int
	col = if (is.environment(dp)) dp$cluster_col
	if (length(col) != 1L || is.null(dp$Xraw)) return(NULL)
	dp$Xraw[[col]]
})
# Per-subject analysis weights: no design or inference class stores them yet (DesignSeqOneByOnePocockSimon's
# `weights` weigh stratification factors, KK21's covariate_weights weigh covariates); the role is
# registered here when a weighted analysis is added.

#' Data signature of the registered per-subject data roles (edi_register_data_role()), cached against the
#' values it was computed from (identical() is a pointer comparison when they are unchanged, so a repeat
#' call does not re-hash).
#' @keywords internal
#' @noRd
edi_unified_data_signature = function(private) {
	roles = edi_data_role_names()
	cur = lapply(roles, function(r) get(r, envir = EDI_UNIFIED_DATA_ROLES, inherits = FALSE)(private))
	names(cur) = roles
	sc = private$unified_sig_cache
	if (!is.null(sc) && identical(sc$ref, cur)) return(sc$sig)
	sig = private$stable_signature(cur)
	private$unified_sig_cache = list(ref = cur, sig = sig)
	sig
}

# ---- model-defining object state (Phase 4 item R5) --------------------------------------------------------
# Every constructor argument or object-level option that changes fitted values, declared once: the name
# (the constructor argument / option) maps to the private field(s) that hold it, or to a getter
# function(private, self). edi_unified_model_state() reads them (a field only where the object has it), the
# default private$unified_state_key() returns that state, and edi_unified_state_key() puts it in the memo
# key, the work-object pool key, the per-object and cross-object resolution caches and the draws key.
# A new constructor argument of any exported inference class must appear either here or in
# EDI_UNIFIED_NON_MODEL_CTOR_ARGS (test-unified-api-model-state-and-data-roles-in-memo-key.R checks it).

#' A key-stable form of a state value: formulas by their text (their environment is not hashed), R
#' functions by their text and their environment's identity, external pointers by their address.
#' @keywords internal
#' @noRd
edi_unified_state_value = function(x) {
	if (inherits(x, "formula")) return(paste(deparse(x, width.cutoff = 500L), collapse = " "))
	if (is.function(x)) return(list(paste(deparse(x), collapse = "\n"), format(environment(x))))
	if (typeof(x) == "externalptr") return(paste(utils::capture.output(print(x)), collapse = " "))
	x
}

# Classes whose fit itself reads the object's seed (the log-gamma frailty fit jitters its start with
# effective_draw_seed()), so set_seed() changes their estimate.
EDI_UNIFIED_SEEDED_FIT_CLASSES = c("InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC", "InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik")

#' The declared model-defining state: name = private field name(s), or function(private, self).
#' @keywords internal
#' @noRd
EDI_UNIFIED_MODEL_STATE = list(
	# root constructor arguments and options (Inference)
	harden = "harden",
	optimization_alg = "optimization_alg", # constructor argument and set_optimization_alg()
	# DECISION-v1.1.0-TODO-325: the optimizers' stopping rule (constructor argument, set_convergence_tol() or the
	# package-wide policy): the effective value, so a policy change also changes the key.
	convergence_tol = function(private, self) private$convergence_tol %||% edi_convergence_tol_policy(),
	smart_cold_start_default = "smart_cold_start_default",
	model_formula = "model_formula",
	# class constructor arguments
	tau = c("tau", "rmst_tau"),
	max_resample_attempts = "max_resample_attempts",
	max_abs_log_sigma = "max_abs_log_sigma",
	max_abs_reasonable_coef = "max_abs_reasonable_coef",
	max_abs_reasonable_treatment_coef = "max_abs_reasonable_treatment_coef",
	max_abs_reasonable_se = "max_abs_reasonable_se",
	model_formula_hurdle = "model_formula_hurdle",
	model_formula_zero = "model_formula_zero",
	model_formula_zero_one = "model_formula_zero_one",
	method = "rlm_method",
	nonparallel = "nonparallel",
	prob_clip_eps = "prob_clip_eps",
	prob_clip_strong_eps = "prob_clip_strong_eps",
	reference = "reference",
	se_est_num_vectors = "se_est_num_vectors",
	block_variance_divisor = "block_variance_divisor", # InferenceIncidExtendedRobins
	use_gls_fast_path = "use_gls_fast_path",
	use_gls_fast_path_bootstrap = "use_gls_fast_path_bootstrap",
	variance_fallback_methods = "variance_fallback_methods",
	custom_randomization_statistic_function = "custom_randomization_statistic_function",
	custom_randomization_statistic_cpp = function(private, self) private$compiled_cpp_stat_src %||% private$compiled_cpp_stat_fn,
	# object options that are not constructor arguments
	fit_seed = function(private, self) if (inherits(self, EDI_UNIFIED_SEEDED_FIT_CLASSES)) private$effective_draw_seed()
)

#' Constructor arguments of exported inference classes that do not change fitted values, with why; with
#' EDI_UNIFIED_MODEL_STATE this is the complete list the registry test checks constructors against.
#' @keywords internal
#' @noRd
EDI_UNIFIED_NON_MODEL_CTOR_ARGS = c(
	des_obj = "the data: hashed through the registered data roles (edi_register_data_role())",
	verbose = "messages only",
	seed = "resampling seed: enters the key as the resolved spec's seed (fit_seed for classes whose fit reads it)",
	# unified_procedure_api.md TODO-6 (removed in v1.1.0-TODO-299 Phase 4)
	estimate_type = "the per-call estimate context; no longer a constructor argument",
	`...` = "forwarded to the parent constructor, whose arguments are checked in turn",
	inference_params = "InferenceSuite only (not an inference class)"
)

#' The object's model-defining state (EDI_UNIFIED_MODEL_STATE): a named list of the declared values the
#' object has, in declaration order.
#' @keywords internal
#' @noRd
edi_unified_model_state = function(private) {
	self = NULL
	out = list()
	for (nm in names(EDI_UNIFIED_MODEL_STATE)) {
		src = EDI_UNIFIED_MODEL_STATE[[nm]]
		if (is.function(src)) {
			if (is.null(self)) self = tryCatch(environment(private$unified_state_key)$self, error = function(e) NULL)
			v = tryCatch(src(private, self), error = function(e) NULL)
			if (!is.null(v)) out[[nm]] = edi_unified_state_value(v)
			next
		}
		for (f in src) {
			if (!exists(f, envir = private, inherits = FALSE)) next
			v = get(f, envir = private, inherits = FALSE)
			if (is.function(v) && !identical(nm, "custom_randomization_statistic_function")) next
			out[[f]] = if (is.null(v)) list(NULL) else edi_unified_state_value(v)
		}
	}
	out
}

#' Memo / pool / resolution key material for the object's state: its declared model-defining state
#' (returned by the default private$unified_state_key()), plus whatever a subclass's own
#' unified_state_key() override returns.
#' @keywords internal
#' @noRd
edi_unified_state_key = function(private) {
	f = private$unified_state_key
	if (!is.function(f)) return(edi_unified_model_state(private))
	extra = f()
	if (isTRUE(attr(extra, "edi_model_state"))) return(extra)
	list(edi_unified_model_state(private), extra)
}

# Refs: v1.1.0-TODO-299
#' edi_validate_call() with its result cached per object on the raw call (verb, arguments) and
#' everything resolution reads from the object (its seeds, subclass state key, data signature; the testing
#' type and information preference are in the call's own arguments), so a
#' repeated or warm call (new alpha / delta) skips re-validation. Refusals are not cached.
#' @keywords internal
#' @noRd
edi_unified_validate_cached = function(verb, self, private, args) {
	# delta (and alpha outside an interval) do not change the resolution: they are checked against the schema on
	# every call and kept out of the key, so a warm call with a new delta is a cache hit.
	# DECISION-v1.1.0-TODO-299g: an interval's "auto" draws depend on alpha (B = 25 / (alpha / 2) - 1 per tail; whether
	# an exact randomization test has enough assignments to reject), so a CI's alpha is in the key.
	keyed = args[setdiff(names(args), c(if (!identical(verb, "ci")) "alpha", "delta"))]
	# DECISION-v1.1.0-TODO-300w (c): the randomization statistic's "auto" reads whether delta is 0 (the score
	# statistic's shifted null needs a hook that takes delta), so that one bit of delta is in the key.
	keyed$.delta_is_zero = tryCatch(isTRUE(all.equal(as.numeric(args$delta %||% 0), 0)), error = function(e) NA)
	# The data signature is in the per-object key (Phase 2, family (c)): a data-dependent predicate
	# (the randomization shift domain) must not be served stale when the object's response changes.
	key = digest::digest(list(verb, lapply(keyed, function(v) if (inherits(v, "edi_spec")) unclass(v) else v),
		private$seed, private$unified_seed, edi_unified_design_session_seed(private), edi_unified_state_key(private),
		edi_unified_data_signature(private)), algo = "xxhash64")
	cache = private$unified_call_cache %||% list()
	hit = cache[[key]]
	# Across objects (a simulation loop builds a new object per draw): a call whose resolution reads only
	# the class, the design class and the response type (Wald with the class SE, the asymptotic and exact
	# tests, the plain estimate) is cached package-wide on those.
	des = private$des_obj
	xkey = digest::digest(list(class(self), class(des)[1L], tryCatch(des$get_response_type(), error = function(e) NULL),
		verb, lapply(keyed, function(v) if (inherits(v, "edi_spec")) unclass(v) else v), edi_unified_state_key(private)), algo = "xxhash64")
	if (is.null(hit)) hit = EDI_UNIFIED_RESOLUTION_CACHE[[xkey]]
	if (is.null(hit)) {
		# v1.1.0-TODO-299 (Phase 3 residue): a refused or invalid call leaves the caller's RNG stream and the
		# object untouched, as the 1.0.x validation did: resolving seed = "auto" may draw the object's seed from
		# the session RNG (edi_unified_object_seed()), so undo that draw when validation then fails.
		# DECISION-v1.1.0-TODO-328: the draw is stored on the design (shared by its Inference objects), so a
		# failed call that made it clears it there; a seed the design already held is left alone.
		rng_had = exists(".Random.seed", envir = globalenv(), inherits = FALSE)
		rng_old = if (rng_had) get(".Random.seed", envir = globalenv(), inherits = FALSE)
		useed_old = private$unified_seed
		dseed_old = edi_unified_design_session_seed(private)
		hit = withCallingHandlers(edi_validate_call(verb, self, args), error = function(e) {
			drew_obj = is.null(useed_old) && !is.null(private$unified_seed)
			drew_des = is.null(dseed_old) && !is.null(edi_unified_design_session_seed(private))
			if (drew_obj) private$unified_seed = NULL
			if (drew_des) private$des_obj_priv_int$unified_session_seed = NULL
			if (drew_obj || drew_des) {
				if (rng_had) assign(".Random.seed", rng_old, envir = globalenv())
				else if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) rm(".Random.seed", envir = globalenv())
			}
		})
		if (length(cache) >= 64L) cache = cache[-1L]
		cache[[key]] = hit
		private$unified_call_cache = cache
		# v1.1.0-TODO-294 TODO-5: a class whose edi_wald() "auto" reads its fit (private$wald_sandwich_default_unavailable():
		# no sandwich on a ZINB separation ridge, an interval-censored Cox fit, a PPO backend without parameters) is not
		# cached across objects
		if (edi_unified_resolution_is_design_free(hit) && !is.function(private$wald_sandwich_default_unavailable)) {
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
	# the family's checks of the spec against the verb arguments (e.g. B vs alpha) see this call's alpha / delta
	if (!is.null(hit$spec)) edi_unified_family_hook(hit$spec$family, "check_verb_args")(self, hit$spec, verb, hit, where)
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

# Refs: DECISION-v1.1.0-TODO-5i
#' The memo key: a hash of the resolved request (verb, resolved spec, the resolved estimand spec with its
#' arguments (Phase 4 item R2), estimate type, seed,
#' alpha / delta / alternative, the result-changing controls, the fit spec), the data signature (the registered data roles, R4)
#' and the object state that changes a result (the declared model-defining state, edi_unified_state_key(), Phase 4 item R5;
#' the likelihood-test variance until its setter goes in Phase 4, R7).
#' @keywords internal
#' @noRd
edi_unified_memo_key = function(self, private, call) {
	sp = call$spec
	spec_part = if (inherits(sp, "edi_spec")) list(sp$family, lapply(sp$args, function(v) if (inherits(v, "edi_spec")) unclass(v) else v)) else NULL
	data_sig = edi_unified_data_signature(private)
	ctrl = call$control[EDI_UNIFIED_RESULT_CHANGING_CONTROLS]
	# A worker intentionally suppresses procedure-NA warnings. Its memo
	# entries must not replace (or replay) a public call's warnings.
	digest::digest(list(class(self)[1L], call$verb, spec_part, edi_estimand_key(call$estimand_spec) %||% call$estimand, call$estimate_type,
		# v1.1.0-TODO-299 R7: the likelihood-test variance is a per-call spec argument (edi_asymp(variance = ),
		# in spec_part) since set_likelihood_test_variance() was removed, so the stored slot is not in the key.
		call$alpha, call$delta, call$alternative, ctrl, data_sig, edi_unified_fit_key(call$fit),
		edi_unified_state_key(private),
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

# Warnings that describe the data or the fit but do not say why a result is NA.
EDI_UNIFIED_NOT_NA_WARNINGS = c("edi_cluster_independence_warning", "edi_cluster_col_in_model_formula_warning",
	"edi_covariate_dropped_warning", "edi_no_covariates_left_warning", "edi_zero_part_separation_warning",
	"edi_perfect_predictor_warning", "edi_binomial_mle_boundary_warning",
	"edi_dep_cens_rho_boundary_warning", "edi_rand_bootstrap_high_dimension_warning", "edi_kk_no_matched_pairs_warning")

edi_warnings_explain_na = function(classes) any(startsWith(classes, "edi_") & !(classes %in% EDI_UNIFIED_NOT_NA_WARNINGS))

# Refs: v1.0.7-TODO-230; DECISION-v1.0.7-TODO-234 (a)
#' The same check for a plain compute_estimate() call: an NA that no warning of this call (`classes`) explains warns
#' through edi_estimate_unavailable_na(). Called from the installed wrapper only, never inside resampling; silent when
#' another method of an inference object made the call (that method explains its own result).
#' @keywords internal
#' @noRd
edi_explain_silent_na_estimate = function(self, private, classes) {
	if (edi_warnings_explain_na(classes)) return(invisible(NULL))
	wrapper_frame = sys.parent()
	for (i in seq_len(wrapper_frame - 1L)) {
		fn = sys.function(i)
		if (!is.null(attr(fn, "inference_lazy_component_stub", exact = TRUE))) next # the stub that installed this method
		env = environment(fn)
		if (is.environment(env) && inherits(get0("self", envir = env, inherits = FALSE), "Inference")) return(invisible(NULL))
	}
	edi_estimate_unavailable_na(self, private)
	invisible(NULL)
}

# Refs: v1.0.7-TODO-230; DECISION-v1.0.7-TODO-234 (a)
#' The last check of a verb: a result that is NA although nothing raised during the call says why gets one
#' `edi_procedure_na_warning` naming the recorded reason (e.g. a score test on a fit whose estimate is not
#' estimable). Silent inside resampling. Returns `warnings`, with the new one added so a memo hit replays it.
#' @keywords internal
#' @noRd
edi_unified_explain_silent_na = function(self, private, call, out, warnings) {
	value = suppressWarnings(as.numeric(out$value))
	if ((length(value) && !anyNA(value)) || !is.null(private$active_resampling_operation)) return(warnings)
	if (edi_warnings_explain_na(vapply(warnings, function(w) class(w)[1L], ""))) return(warnings)
	reason = as.character(c(out[["nonest", exact = TRUE]], unlist(out[["diagnostics", exact = TRUE]]$procedure_failure_reason),
		"no_reason_recorded"))[1L]
	a = call$spec$args
	arg = intersect(c("test", "statistic", "type"), names(a))[1L]
	procedure = if (is.null(call$spec)) sprintf("compute_%s()", call$verb) else sprintf("compute_%s(procedure = edi_%s(%s))", call$verb, call$spec$family,
		if (is.na(arg) || !is.character(a[[arg]])) "" else sprintf("%s = \"%s\"", arg, a[[arg]][1L]))
	w = structure(class = c("edi_procedure_na_warning", "warning", "condition"), list(
		message = paste0(class(self)[1L], ": ", procedure, " returned NA (reason: ", reason,
			"). Suppress with suppressWarnings(expr, classes = \"edi_procedure_na_warning\")."),
		call = NULL, procedure = procedure, reason = reason))
	warning(w)
	c(warnings, list(w))
}

# ---- the verbs -----------------------------------------------------------------------------------------

#' The shared body of compute_se() / compute_pval() / compute_ci().
#' @keywords internal
#' @noRd
edi_unified_verb = function(self, private, verb, procedure, estimate_type, estimand, alpha = NULL, delta = NULL,
                            alternative = NULL, control = NULL, fit = NULL) {
	# DECISION-v1.1.0-TODO-5i (c): the per-call fit spec (edi_ml() only in v1.1.0), validated here and keyed in the memo.
	fit = edi_as_fit(fit %||% edi_ml(), paste0(class(self)[1L], "$compute_", verb, "()"))
	args = list(procedure = procedure, estimate_type = estimate_type, estimand = estimand, control = control %||% edi_control())
	if (!is.null(alpha)) args$alpha = alpha
	if (!is.null(delta)) args$delta = delta
	if (!is.null(alternative)) args$alternative = alternative
	call = edi_unified_validate_cached(verb, self, private, args)
	call$fit = fit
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
	rec$warnings = edi_unified_explain_silent_na(self, private, call, out, rec$warnings)
	spec = call$spec
	lik_test = isTRUE(edi_unified_family_hook(spec$family, "ignores_estimate_type")(spec))
	# Phase 2 (families (b), (c)): a dispatch may report that another procedure produced the value
	# (DECISION-v1.1.0-TODO-299o fallback), and may hand over its own draws and bias. Exact matching
	# throughout: `out$draws` would partially match `draws_note`.
	res = new_edi_result(out$value, quantity = verb, spec = out[["procedure_used", exact = TRUE]] %||% spec, estimand = call$estimand,
		estimand_spec = call$estimand_spec,
		estimate_type = if (lik_test) paste0(call$estimate_type, " (ignored by this test)") else call$estimate_type,
		seed = spec$args$seed, alpha = call$alpha, delta = call$delta, alternative = call$alternative,
		control = call$control[EDI_UNIFIED_RESULT_CHANGING_CONTROLS],
		nonestimable_reason = out[["nonest", exact = TRUE]],
		diagnostics = out[["diagnostics", exact = TRUE]], draws = out[["draws", exact = TRUE]],
		statistic = out[["statistic", exact = TRUE]], bias = out[["bias", exact = TRUE]],
		inference_class = class(self)[1L], fit = fit)
	edi_unified_memo_put(private, key, res, call$control$cache_limit, rec$warnings)
	res
}

#' The body of one verb computation on its execution object (a top-level function, so it is
#' byte-compiled once rather than as a fresh closure per call).
#' @keywords internal
#' @noRd
edi_unified_verb_compute = function(self, private, work, wp, call, state, support, plan) {
	verb = call$verb
	# v1.0.7-TODO-290: a log rate ratio with no events in one arm.
	if (identical(call$estimand, "conditional") && edi_count_arm_without_events_refuses(call) &&
			edi_count_log_ratio_arm_without_events(work, wp) &&
			# a class that already reports no estimate there keeps its own, more specific reason
			edi_reports_finite_estimate_quietly(work, wp)) {
		reason = "count_arm_without_events"
		na_value = if (identical(verb, "ci")) edi_na_ci(call$alpha) else NA_real_
		if (identical(call$spec$family, "wald")) edi_wald_unavailable_na(work, wp, reason = reason)
		else edi_warn_procedure_na(work, wp, procedure = sprintf("compute_%s(procedure = edi_%s())", verb, call$spec$family),
			reason = reason, detail = COUNT_ARM_WITHOUT_EVENTS_DETAIL)
		return(list(value = na_value, nonest = reason, diagnostics = list(procedure_failure_reason = stats::setNames(list(reason), call$spec$family)),
			draws = NULL))
	}
	draws = NULL
	# compute_se() with the bootstrap is the SD of the draws: drawn here, in this call's isolation.
	if (identical(verb, "se") && identical(call$spec$family, "bootstrap") && !is.null(plan)) {
		args = plan[[2L]]
		args = args[!vapply(args, is.null, logical(1))]
		d = edi_unified_call_old(work, plan[[1L]], args, support)
		draws = if (is.list(d) && !is.null(d$distribution)) d$distribution else d
	}
	out = edi_unified_dispatch(work, wp, call, support, draws)
	# DECISION-v1.1.0-TODO-272d (b′): a family's own reason (a Wald-type NA from an unusable SE) first,
	# else the fit's recorded one.
	out$nonest = out[["nonest", exact = TRUE]] %||% (if (isTRUE(wp$cached_values$nonestimable)) wp$cached_values$nonestimable_reason else NULL)
	# A procedure failure recorded during the call (edi_record_procedure_failure(), e.g. "rand_ci_search_bounds_failed")
	# lives on the work object, which an isolated call restores afterwards; carry it on the result instead.
	fr = wp$cached_values$procedure_failure_reason
	if (length(fr)) out$diagnostics$procedure_failure_reason = fr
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
edi_unified_verb_estimate = function(self, private, estimate_type = "auto", estimand = "auto", procedure = "auto", control = NULL, fit = NULL) {
	fit = edi_as_fit(fit %||% edi_ml(), paste0(class(self)[1L], "$compute_estimate()"))
	call = edi_unified_validate_cached("estimate", self, private, list(procedure = procedure, estimate_type = estimate_type,
		estimand = estimand, control = control %||% edi_control()))
	call$fit = fit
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
			edi_estimate_context_enter(wp, et, if (is.function(work$.__enclos_env__$private$get_supported_estimands_impl)) call$estimand, self = work)
		if (is.function(iso)) on.exit(iso(), add = TRUE)
		if (identical(et, "param_bootstrap")) {
			wp$cached_values$last_param_bootstrap_diagnostics = NULL
			wp$cached_values$last_param_bootstrap_estimate_diagnostics = NULL
		}
		value = if (identical(et, "raw") || !explicit) {
			edi_unified_with_state(work, wp, state, raw_fn)
		} else {
			# Phase 4 item R3: the type's private method with its tuning spec's arguments (vocabulary entry)
			info = edi_estimate_type_info(wp, et)
			edi_unified_with_state(work, wp, utils::modifyList(state, list(estimate_type = "raw")), function() {
				do.call(wp[[info$private_method]], info$tuning_args(spec, call$control))
			})
		}
		nonest = if (isTRUE(wp$cached_values$nonestimable)) wp$cached_values$nonestimable_reason else NULL
		bias = NULL
		if (identical(et, "jackknife_bc")) {
			# v1.1.0-TODO-299 (Phase 3 residue): the bias reads the same jackknife summary as the estimate, whose
			# NA (e.g. jackknife_extreme_summary) the estimate call already announced; one warning per call, as in 1.0.x.
			bias = tryCatch(suppressWarnings(edi_unified_with_state(work, wp, utils::modifyList(state, list(estimate_type = "raw")),
				function() work$.__enclos_env__$private$estimate_type_jackknife_bias(unit = spec$args$unit)), classes = "edi_procedure_na_warning"),
				error = function(e) NA_real_)
		} else if (identical(et, "param_bootstrap")) {
			raw = tryCatch(edi_unified_with_state(work, wp, list(estimand = call$estimand, estimate_type = "raw"), raw_fn),
				error = function(e) NA_real_)
			bias = as.numeric(raw)[1L] - as.numeric(value)[1L]
		}
		# A procedure failure recorded during the call (e.g. param_bootstrap_estimate_too_few_usable_replicates) is
		# carried on the result, as for the other verbs (the isolated call restores the object afterwards).
		fr = wp$cached_values$procedure_failure_reason
		diagnostics = if (length(fr)) list(procedure_failure_reason = fr) else list()
		# DECISION-v1.1.0-TODO-299ad (b): the parametric-bootstrap run diagnostics (param_bootstrap_estimate).
		if (identical(et, "param_bootstrap")) diagnostics = c(diagnostics, edi_unified_param_bootstrap_run_diagnostics(wp))
		list(value = value, bias = bias, nonest = nonest, diagnostics = diagnostics)
	}))
	out = rec$value
	rec$warnings = edi_unified_explain_silent_na(self, private, call, out, rec$warnings)
	res = new_edi_result(out$value, quantity = "estimate", spec = spec, estimand = call$estimand, estimand_spec = call$estimand_spec, estimate_type = et,
		seed = seed, control = call$control[EDI_UNIFIED_RESULT_CHANGING_CONTROLS],
		nonestimable_reason = out$nonest, bias = out$bias, diagnostics = out$diagnostics, inference_class = class(self)[1L], fit = fit)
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
	wrapper = function(estimate_type = "auto", estimand = "auto", procedure = "auto", control = NULL, fit = NULL, ...) {
		if (missing(estimate_type) && missing(estimand) && missing(procedure) && missing(control) && missing(fit)) {
			if (!is.null(private$active_resampling_operation)) return(private$compute_estimate_impl(...)) # inner loops: no NA check
			classes = character()
			est = withCallingHandlers(private$compute_estimate_impl(...), warning = function(w) classes <<- c(classes, class(w)[1L]))
			if (length(est) == 1L && is.na(est)) asNamespace("EDI")$edi_explain_silent_na_estimate(self, private, classes)
			else asNamespace("EDI")$edi_warn_count_arm_without_events_once(self, private, est)
			return(est)
		}
		# 1.0.x positional form compute_estimate(TRUE) / compute_estimate(FALSE): estimate_only.
		if (!missing(estimate_type) && is.logical(estimate_type) && length(estimate_type) == 1L && !is.na(estimate_type) &&
				missing(estimand) && missing(procedure) && missing(control) && missing(fit) && !...length()) {
			return(private$compute_estimate_impl(estimate_only = estimate_type))
		}
		ns = asNamespace("EDI")
		if (...length()) {
			stop(ns$edi_invalid_argument_condition(paste0(class(self)[1L], "$compute_estimate()"), "...", list(...),
				c("estimate_type", "estimand", "procedure", "control", "fit"), "estimate_only cannot be combined with the verb arguments."))
		}
		ns$edi_unified_verb_estimate(self, private, estimate_type, estimand, procedure, control, fit)
	}
	environment(wrapper) = environment(orig)
	if (bindingIsLocked("compute_estimate", self)) edi_unlock_binding_cpp("compute_estimate", self)
	self[["compute_estimate"]] = wrapper
	invisible(NULL)
}

# Refs: v1.4.0-TODO-24 (beta_j rows for the Bayesian and m-out-of-n bootstraps)
#' get_summary() refuses a Bayesian or m-out-of-n bootstrap on a class with a full coefficient fit: their beta_j rows
#' (percentile intervals of the replicate coefficient vectors) are not built yet (planned for EDI v1.4.0), and a table without
#' them, or with Wald rows under a bootstrap label, would mislead. Classes without a full fit (one-row table) are not
#' affected. Raises an `edi_unsupported_procedure` error; returns NULL otherwise.
#' @keywords internal
#' @noRd
edi_summary_refuse_unbuilt_bootstrap = function(self, private, sp) {
	if (!inherits(sp, "edi_spec") || !identical(sp$family, "bootstrap")) return(invisible(NULL))
	mode = tryCatch(edi_unified_spec_mode(sp), error = function(e) "ordinary")
	if (!(mode %in% c("bayesian", "m_out_of_n"))) return(invisible(NULL))
	if (is.null(tryCatch(edi_full_fit_pieces(self, private), error = function(e) NULL))) return(invisible(NULL))
	what = if (identical(mode, "bayesian")) "Bayesian" else "m-out-of-n"
	stop(structure(
		class = c("edi_unsupported_procedure_error", "edi_unsupported_procedure", "error", "condition"),
		list(message = paste0("get_summary(procedure = ) does not support the ", what, " bootstrap yet: the intercept and covariate (beta_j) rows ",
			"need the coefficient vector of every ", what, " replicate, planned for EDI v1.4.0 (see the EDI roadmap on GitHub). Use compute_se() / compute_ci() with this procedure for ",
			"the treatment effect, or get_summary(procedure = edi_bootstrap()) for the ordinary bootstrap (unsupported procedure, reason \"beta_j_bootstrap_",
			if (identical(mode, "bayesian")) "bayesian" else "m_out_of_n", "_not_built\")"), call = NULL, procedure = sp$family)))
}

# Refs: unified_procedure_api.md section 7, TODO-8; v1.1.0-TODO-298 part 3
#' get_summary() with the unified arguments: the `treatment` row
#' (Estimate, SE, p-value, CI and the procedure) is built from the four verbs with the same procedure; when the
#' class has a full fit (get_coefficients()) the intercept and covariate (beta_j) rows follow it, built by
#' edi_summary_beta_rows(), and a class without one keeps the one-row table.
#' @keywords internal
#' @noRd
edi_unified_summary = function(self, private, alpha, procedure, estimate_type, estimand, control, fit = NULL) {
	fit = fit %||% edi_ml()
	edi_summary_refuse_unbuilt_bootstrap(self, private, procedure)
	est = self$compute_estimate(estimate_type = estimate_type, estimand = estimand, control = control, fit = fit)
	safe = function(expr) tryCatch(expr, error = function(e) e)
	ci = safe(self$compute_ci(alpha = alpha, procedure = procedure, estimate_type = estimate_type, estimand = estimand, control = control, fit = fit))
	pv = safe(self$compute_pval(procedure = procedure, estimate_type = estimate_type, estimand = estimand, control = control, fit = fit))
	sp = if (inherits(ci, "edi_result")) procedure_used(ci) else if (inherits(pv, "edi_result")) procedure_used(pv) else NULL
	se_proc = if (!is.null(sp) && sp$family %in% c("wald", "bootstrap", "jackknife") && !identical(edi_unified_spec_mode(sp), "m_out_of_n")) edi_unified_se_spec_of(sp) else "auto"
	se = safe(self$compute_se(procedure = se_proc, estimate_type = estimate_type, estimand = estimand, control = control, fit = fit))
	num = function(x, i = 1L) if (inherits(x, "edi_result")) as.numeric(x)[i] else NA_real_
	tab = data.frame(Estimate = num(est), `Std. Error` = num(se), `p-value` = num(pv), lower = num(ci, 1L), upper = num(ci, 2L),
		procedure = if (is.null(sp)) NA_character_ else format(sp), check.names = FALSE, row.names = "treatment", stringsAsFactors = FALSE)
	names(tab)[4:5] = sprintf(c("%g%% lower", "%g%% upper"), 100 * (1 - alpha))
	notes = c(if (inherits(ci, "error")) paste0("CI: ", conditionMessage(ci)), if (inherits(pv, "error")) paste0("p-value: ", conditionMessage(pv)),
		if (inherits(se, "error")) paste0("SE: ", conditionMessage(se)))
	# the beta_j rows (never an error: a failure leaves the one-row table with a note)
	et = if (inherits(est, "edi_result")) attr(est, "estimate_type") %||% "raw" else "raw"
	beta = tryCatch({
		corrected = if (!identical(et, "raw")) edi_summary_corrected_vector(self, private, et) else NULL
		edi_summary_beta_rows(self, private, alpha, sp, et, names(tab), corrected = corrected, control = control)
	}, error = function(e) if (inherits(e, "edi_unsupported_procedure")) stop(e) else list(rows = NULL, notes = paste0("covariate rows: ", conditionMessage(e))))
	notes = c(notes, beta$notes)
	# DECISION-v1.1.0-TODO-313a: the information choice did not matter for this class (registry provenance)
	inote = unique(unlist(lapply(list(ci, pv), function(r) if (inherits(r, "edi_result")) attr(r, "diagnostics", exact = TRUE)$information_note)))
	if (length(inote)) notes = c(notes, paste0("information: ", inote))
	if (!is.null(beta$rows)) {
		rows = beta$rows
		tn = beta$tn
		for (j in seq_len(ncol(tab))) rows[tn, j] = tab[1L, j]
		rownames(rows)[match(tn, rownames(rows))] = "treatment"
		tab = rows
	}
	attr(tab, "notes") = notes
	print(tab)
	if (length(notes)) cat(paste0("Note: ", notes, collapse = "\n"), "\n", sep = "")
	invisible(tab)
}

#' The corrected coefficient vector of an estimate type whose vocabulary entry has `returns_vector`
#' (named, the treatment entry being the estimate), or NULL (every type today returns the treatment only).
#' @keywords internal
#' @noRd
edi_summary_corrected_vector = function(self, private, et) {
	info = private$estimate_type_vocabulary()[[et]]
	if (!isTRUE(info$returns_vector)) return(NULL)
	restore = edi_estimate_context_enter(private, et, NULL, self = self)
	if (is.function(restore)) on.exit(restore(), add = TRUE)
	v = tryCatch(edi_typed_estimate(self, private, et), error = function(e) NULL)
	if (is.numeric(v) && length(v) > 1L && !is.null(names(v))) v else NULL
}

#' The sandwich covariance of a Wald fit `f` (edi_unified_wald_sandwich_fit()) on the coefficient vector `cf`'s
#' names, or NULL when it keeps no full matrix or its parameters cannot be matched to the coefficients.
#' @keywords internal
#' @noRd
edi_summary_align_vcov = function(f, cf) {
	V = f$vcov
	if (!is.matrix(V) || !all(is.finite(diag(V)))) return(NULL)
	nm = f$vcov_names
	if (is.null(nm) && !is.null(f$vcov_param_idx) && length(f$vcov_param_idx) == length(cf) && all(f$vcov_param_idx == seq_along(cf))) nm = names(cf)
	if (is.null(nm) || length(nm) != nrow(V)) return(NULL)
	dimnames(V) = list(nm, nm)
	if (!all(names(cf) %in% nm)) return(NULL)
	V[names(cf), names(cf), drop = FALSE]
}

# Refs: v1.1.0-TODO-298 part 3
#' The replicate coefficient vectors of the ordinary bootstrap call `sp`: the same
#' resamples as the treatment's (the call's resolved B, seed and resampling scheme drive the same draw
#' generator as the nonparametric bootstrap distribution, approximate_bootstrap_distribution_beta_hat_T_private()), each refitted on a copy of
#' the object, keeping the whole coefficient vector (the treatment's column is the call's own replicate
#' estimate). Returns a B x k matrix (columns named like `cf_names`, NA rows for a failed replicate).
#' @keywords internal
#' @noRd
edi_summary_bootstrap_coefficients = function(self, private, sp, cf_names) {
	a = sp$args
	B = as.integer(a$B)
	seed = a$seed
	if (!is.numeric(seed) || length(seed) != 1L || !is.finite(B) || B < 1L || !is.function(private$bootstrap_subset_inference)) stop("the bootstrap resamples are not reproducible for this class")
	resample = if (is.character(a$resample) && !(a$resample %in% c(EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_default, "not_applicable"))) a$resample
	w = self$duplicate(verbose = FALSE, make_fork_cluster = FALSE)
	wp = w$.__enclos_env__$private
	had_seed = exists(".Random.seed", envir = globalenv(), inherits = FALSE)
	old_rng = if (had_seed) get(".Random.seed", envir = globalenv(), inherits = FALSE)
	on.exit(if (had_seed) assign(".Random.seed", old_rng, envir = globalenv()) else if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) rm(".Random.seed", envir = globalenv()), add = TRUE)
	wp$active_resampling_operation = "non_param_boot"
	wp$seed = seed
	set.seed(seed)
	draws = replicate(B, wp$bootstrap_sample_indices(wp$n, resample), simplify = FALSE)
	out = matrix(NA_real_, B, length(cf_names), dimnames = list(NULL, cf_names))
	for (b in seq_len(B)) {
		sub = tryCatch(wp$bootstrap_subset_inference(draws[[b]]), error = function(e) NULL)
		if (is.null(sub)) next
		v = tryCatch(suppressWarnings({
			sub$compute_estimate(estimate_only = FALSE)
			pc = edi_full_fit_pieces(sub, sub$.__enclos_env__$private, ensure = FALSE)
			if (!is.null(pc) && all(cf_names %in% names(pc$coef))) pc$coef[cf_names] else NULL
		}), error = function(e) NULL)
		if (!is.null(v)) out[b, ] = v
	}
	out
}

# Refs: unified_procedure_api.md section 7; v1.1.0-TODO-298 part 3; DECISION-v1.1.0-TODO-298b
#' The intercept and covariate (beta_j) rows of get_summary(),
#' as a data frame with the columns `cn` (Estimate, Std. Error, p-value, lower, upper,
#' procedure) and one row per coefficient of get_coefficients(); the `treatment` row is a placeholder the caller
#' replaces with the verbs' values. Returns list(rows, tn, notes), rows = NULL when the class has no full fit.
#'  * Wald (the class's own procedure, or any procedure without a coefficient-level version): the SE is the
#'    square root of the fit's covariance diagonal; under edi_wald(se = <HC / CR type>) it is the sandwich
#'    matrix's, from the same fit as the treatment's SE. A coefficient-specific df (Bell-McCaffrey, Imbens-Kolesar)
#'    is each coefficient's own; any other df is the treatment's.
#'  * edi_bootstrap() (ordinary weights, raw estimate): percentile intervals of the replicate coefficient
#'    vectors from the treatment's resamples; SE = the replicates' SD; no p-value.
#'  * a corrected vector (`corrected`, from an estimate type with returns_vector) replaces the Estimate.
#'  * Never a randomization, exact, likelihood-ratio, score, gradient or Bartlett result on a beta_j row.
#' @keywords internal
#' @noRd
edi_summary_beta_rows = function(self, private, alpha, sp, et, cn, corrected = NULL, control = NULL) {
	pieces = edi_full_fit_pieces(self, private)
	if (is.null(pieces)) return(list(rows = NULL, tn = NULL, notes = character()))
	cf = pieces$coef
	V = pieces$vcov
	tn = pieces$tn
	k = length(cf)
	notes = character()
	# the coefficient table must be on the treatment estimate's scale (a G-computation class's risk difference
	# is not its logit coefficient): its treatment entry reproduces the class's raw estimate
	bt = suppressWarnings(as.numeric(private$cached_values$beta_hat_T))
	if (length(bt) != 1L) bt = tryCatch(suppressWarnings(as.numeric(private$compute_raw_estimate(estimate_only = TRUE))[1L]), error = function(e) NA_real_)
	if (!isTRUE(all.equal(unname(cf[tn]), bt, tolerance = 1e-6))) {
		return(list(rows = NULL, tn = NULL, notes = "covariate rows: not shown, the class's coefficient table is not on the scale of its treatment estimate"))
	}
	fam = if (is.null(sp)) NA_character_ else sp$family
	a = if (is.null(sp)) list() else sp$args
	est = cf
	if (!identical(et, "raw")) {
		if (is.numeric(corrected) && !is.null(names(corrected)) && any(names(cf) %in% names(corrected))) {
			hit = intersect(names(cf), names(corrected))
			est[hit] = corrected[hit]
		} else {
			notes = c(notes, sprintf("covariate rows: estimate_type = \"%s\" corrects the treatment estimate only; the covariate estimates are the uncorrected fit's", et))
		}
	}
	se_of = function(M) {
		dv = if (is.matrix(M)) diag(M) else rep(NA_real_, k)
		stats::setNames(ifelse(is.finite(dv) & dv > 0, sqrt(dv), NA_real_), names(cf))
	}
	se = se_of(V)
	df_cls = suppressWarnings(as.numeric(private$cached_values$df))
	ref = if (length(df_cls) == 1L && is.finite(df_cls) && df_cls > 0) df_cls else Inf
	label = "wald"
	boot = NULL
	# the Wald SE and reference distribution of a resolved edi_wald() spec `wsp` (the call's own when it is a Wald
	# call, else the default Wald procedure's): its sandwich covariance diagonal for an HC / CR type, the class's
	# own model-based diagonal otherwise
	apply_wald = function(wsp) {
		wa = wsp$args
		se_type = wa$se
		if (is.character(se_type) && se_type %in% EDI_UNIFIED_WALD_ENGINE_SE) {
			f = tryCatch(edi_unified_wald_sandwich_fit(self, private, se_type, wa$nuisance %||% "held_fixed", density = edi_unified_wald_quantile_options(wa)), error = function(e) NULL)
			Vh = if (is.null(f)) NULL else edi_summary_align_vcov(f, cf)
			if (is.null(Vh)) {
				notes <<- c(notes, sprintf("covariate rows: the %s covariance matrix is not available for this class; the model-based Wald SEs are shown", se_type))
			} else {
				se <<- se_of(Vh)
				label <<- sprintf("wald(se = %s)", se_type)
				dfv = if (is.character(wa$df)) edi_unified_wald_sandwich_df(f, wa$df) else as.numeric(wa$df)
				ref <<- if (length(dfv) == 1L && !is.na(dfv)) dfv else Inf
				# DECISION-v1.1.0-TODO-298b (c): a coefficient-specific df is each coefficient's own
				if (is.character(wa$df) && wa$df %in% c("bell_mccaffrey", "imbens_kolesar") && is.function(f$df_for_contrast)) {
					nm = f$vcov_names %||% names(cf)
					dj = vapply(names(cf), function(cn_j) {
						cv = as.numeric(nm == cn_j)
						if (sum(cv) != 1) return(NA_real_)
						r = tryCatch(f$df_for_contrast(cv), error = function(e) NULL)
						v = if (is.null(r)) NA_real_ else suppressWarnings(as.numeric(r[[if (identical(wa$df, "bell_mccaffrey")) "df_bell_mccaffrey" else "df_imbens_kolesar"]]))
						if (length(v) == 1L && is.finite(v) && v > 0) v else NA_real_
					}, numeric(1))
					if (any(is.na(dj))) {
						notes <<- c(notes, sprintf("covariate rows: a coefficient's own %s df is unavailable for %s; the treatment's df (%.3g) is used there", wa$df, paste(names(cf)[is.na(dj)], collapse = ", "), ref))
						dj[is.na(dj)] = ref
					}
					ref <<- dj
					notes <<- c(notes, sprintf("covariate rows: each coefficient's own %s df (the treatment row's is %.3g)", wa$df, dfv))
				} else if (is.character(wa$df) && wa$df %in% c("bell_mccaffrey", "imbens_kolesar", "clusters")) {
					notes <<- c(notes, sprintf("covariate rows: the reference distribution is the treatment's (df = %s, %.3g)", wa$df, ref[1L]))
				}
			}
		} else if (identical(se_type, "jackknife")) {
			notes <<- c(notes, "covariate rows: the jackknife gives a treatment SE only; the model-based Wald SEs are shown")
		} else if (is.numeric(wa$df)) {
			ref <<- as.numeric(wa$df)
		} else if (identical(wa$df, "normal")) {
			ref <<- Inf
		}
	}
	# a procedure with no coefficient-level version: the default Wald procedure (edi_wald(), resolved)
	default_wald = function() {
		wsp = tryCatch(procedure_used(self$compute_ci(alpha = alpha, procedure = edi_wald())), error = function(e) NULL)
		if (!is.null(wsp) && identical(wsp$family, "wald")) apply_wald(wsp)
	}
	if (identical(fam, "wald")) {
		apply_wald(sp)
	} else if (identical(fam, "bootstrap")) {
		mode = edi_unified_spec_mode(sp)
		edi_summary_refuse_unbuilt_bootstrap(self, private, sp)
		why = if (!identical(mode, "ordinary")) sprintf("the %s bootstrap keeps the treatment's replicate only", if (identical(mode, "bayesian")) "Bayesian" else "m-out-of-n") else
			if (!identical(et, "raw")) "a corrected estimate type has no per-replicate coefficient vector" else
			if (isTRUE(control$reimpute_missing_vals_each_resample)) "reimpute_missing_vals_each_resample = TRUE is not replayed for the covariates" else NULL
		if (is.null(why)) {
			draws = tryCatch(edi_summary_bootstrap_coefficients(self, private, sp, names(cf)), error = function(e) conditionMessage(e))
			if (is.character(draws)) why = draws
			else if (sum(stats::complete.cases(draws)) < 10L) why = "fewer than 10 usable replicates"
			else boot = draws[stats::complete.cases(draws), , drop = FALSE]
		}
		if (is.null(boot)) {
			default_wald()
			notes = c(notes, sprintf("covariate rows: %s (percentile bootstrap intervals are not available: %s)", label, why))
		} else {
			label = "bootstrap(type = percentile)"
			if (!identical(a$type, "percentile")) notes = c(notes, sprintf("covariate rows: percentile intervals only (the treatment row's type is \"%s\")", a$type))
			notes = c(notes, sprintf("covariate rows: percentile intervals from the %d usable replicates of the treatment's resamples; SE = their SD; no p-value", nrow(boot)))
		}
	} else if (!is.na(fam)) {
		# DECISION-v1.1.0-TODO-298c (c) (owner 2026-12-15): a procedure with no coefficient-level version
		# (randomization, exact, likelihood tests, jackknife, ...) fills the treatment row only; the covariate rows
		# would otherwise be another procedure's (Wald) under this procedure's name
		return(list(rows = NULL, tn = NULL, notes = c(notes, sprintf(
			"covariate rows: not shown; a %s procedure has no result for the intercept and covariates (get_summary() without a procedure, or with edi_wald(), shows their Wald rows)", fam))))
	} else {
		default_wald()
	}
	ref = if (length(ref) == 1L) rep(ref, k) else unname(ref)
	q = ifelse(is.finite(ref), stats::qt(1 - alpha / 2, df = ifelse(is.finite(ref), ref, 1)), stats::qnorm(1 - alpha / 2))
	if (!is.null(boot)) {
		se = apply(boot, 2L, edi_sd)
		lo = apply(boot, 2L, edi_quantile, probs = alpha / 2, names = FALSE, type = 8)
		hi = apply(boot, 2L, edi_quantile, probs = 1 - alpha / 2, names = FALSE, type = 8)
		p = rep(NA_real_, k)
	} else {
		lo = est - q * se
		hi = est + q * se
		z = est / se
		p = ifelse(is.finite(ref), 2 * stats::pt(-abs(z), df = ifelse(is.finite(ref), ref, 1)), 2 * stats::pnorm(-abs(z)))
	}
	rows = data.frame(Estimate = unname(est), `Std. Error` = unname(se), `p-value` = unname(p), lower = unname(lo), upper = unname(hi),
		procedure = label, check.names = FALSE, row.names = names(cf), stringsAsFactors = FALSE)
	names(rows) = cn
	list(rows = rows, tn = tn, notes = unique(notes))
}

# Refs: v1.1.0-TODO-298 part 1; DECISION-v1.1.0-TODO-294u
#' get_coefficients(): the Estimate column of the get_summary() coefficient table, NULL without a full fit; never
#' an error. (get_vcov() is below.)
#' @keywords internal
#' @noRd
edi_unified_get_coefficients = function(self, private) {
	p = tryCatch(edi_full_fit_pieces(self, private), error = function(e) NULL)
	if (is.null(p)) NULL else p$coef
}

# Refs: DECISION-v1.1.0-TODO-298d (c) (owner 2026-12-15: "it should be the same as what the user actually ran in the test")
#' get_vcov(procedure = ): the covariance matrix of the coefficients behind the Wald SE of `procedure` ("auto" = the
#' default edi_wald(), as the verbs resolve it): the engine's sandwich for an HC / CR type, the fit's own covariance
#' for the class's own SE. Its treatment diagonal entry is checked against compute_se(procedure = ) for the same
#' resolved spec, so the matrix is always the one behind the SE the verbs report; a type whose full matrix is not
#' available is refused (edi_unsupported_procedure) rather than answered with another matrix. NULL without a full fit.
#' @keywords internal
#' @noRd
edi_unified_get_vcov = function(self, private, procedure = "auto") {
	where = paste0(class(self)[1L], "$get_vcov()")
	if (identical(procedure, "auto")) procedure = edi_wald()
	if (!inherits(procedure, "edi_spec") || !identical(procedure$family, "wald")) {
		edi_stop_invalid_argument(where, "procedure", procedure, c("\"auto\"", "an edi_wald() spec, such as edi_wald(se = \"HC3\")"))
	}
	p = tryCatch(edi_full_fit_pieces(self, private), error = function(e) NULL)
	if (is.null(p) || !is.matrix(p$vcov)) return(NULL)
	sp = edi_validate_call("se", self, list(procedure = procedure))$spec
	se_type = sp$args$se
	refuse = function(why) edi_unified_raise(self, "wald", "vcov_matrix_not_available", why = why,
		label = sprintf("the covariance matrix of edi_wald(se = \"%s\")", se_type))
	cf = p$coef
	V = if (is.character(se_type) && se_type %in% EDI_UNIFIED_WALD_ENGINE_SE) {
		f = tryCatch(suppressWarnings(edi_unified_wald_sandwich_fit(self, private, se_type, sp$args$nuisance %||% "held_fixed", density = edi_unified_wald_quantile_options(sp$args))), error = function(e) NULL)
		if (is.null(f)) NULL else edi_summary_align_vcov(f, cf)
	} else p$vcov
	if (!is.matrix(V)) refuse(sprintf("this class computes the %s standard error of the treatment effect only, not the full coefficient covariance matrix", se_type))
	# the matrix must be the one behind the SE the verbs report for this spec
	se_verb = suppressWarnings(tryCatch(as.numeric(self$compute_se(procedure = procedure)), error = function(e) NA_real_))
	se_mat = sqrt(V[p$tn, p$tn])
	if (!(length(se_verb) == 1L && is.finite(se_verb) && is.finite(se_mat) && isTRUE(all.equal(se_mat, se_verb, tolerance = 1e-6)))) {
		refuse(sprintf("the coefficient covariance matrix this class keeps does not give the standard error compute_se() reports for edi_wald(se = \"%s\")", se_type))
	}
	V
}

# Refs: v1.1.0-TODO-299 Phase 4 review
#' The compute_se() spec of a resolved CI / p-value spec: the same family with
#' only the arguments the schema applies to compute_se() (B, seed, weights, resample, se, unit, ...), as resolved;
#' an argument that does not apply to compute_se() (the bootstrap `type`, the Wald `df`) or that resolved to
#' "not_applicable" is left at its default, so compute_se() resolves it itself instead of refusing the CI's value.
#' @keywords internal
#' @noRd
edi_unified_se_spec_of = function(sp) {
	sch = EDI_UNIFIED_FAMILY_SCHEMA[[sp$family]]
	args = list()
	for (nm in names(sp$args)) {
		a = sch$args[[nm]]
		if (is.null(a) || !("se" %in% a$verbs)) next
		v = sp$args[[nm]]
		if (identical(v, "not_applicable") || identical(v, a$default)) next
		args[nm] = list(if (inherits(v, "edi_spec")) edi_unified_se_spec_of(v) else v)
	}
	do.call(get(sch$constructor, envir = asNamespace("EDI")), args)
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

