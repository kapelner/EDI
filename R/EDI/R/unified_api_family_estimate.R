# v1.1.0-TODO-299 Phase 2 family file (e): the cross-cutting estimate_type / estimand pieces. Owned by
# the estimate-type / estimand family agent (R/package_tests/unified_api_golden/PHASE2_FILE_OWNERSHIP.md):
# compute_estimate(procedure = ) tuning of a resampling estimate type. The per-family estimate-type
# rules are each family's `estimate_type_rule` hook; the per-estimand registry fields
# (testing_types_by_estimand, delta_shift_by_estimand, no_effect_by_estimand) are generated into the
# class-support table.

#' compute_estimate(procedure = ): the tuning spec of a resampling estimate type
#' (edi_param_bootstrap() for "param_bootstrap", edi_jackknife() for "jackknife_bc").
#' @keywords internal
#' @noRd
edi_unified_validate_estimate_procedure = function(inf, proc, et, support, where) {
	if (is.null(proc) || identical(proc, "auto")) {
		proc = switch(et, param_bootstrap = edi_param_bootstrap(statistic = "estimate"), jackknife_bc = edi_jackknife(), NULL)
		if (is.null(proc)) return(NULL)
	}
	spec = edi_as_spec(proc, where)
	want = switch(et, param_bootstrap = "param_bootstrap", jackknife_bc = "jackknife", NA_character_)
	if (!identical(spec$family, want)) {
		edi_stop_invalid_argument(where, "procedure", spec,
			if (is.na(want)) "\"auto\" (estimate_type = \"raw\" takes no procedure)" else EDI_UNIFIED_FAMILY_SCHEMA[[want]]$constructor,
			sprintf("The procedure of compute_estimate() is the tuning of estimate_type = \"%s\".", et))
	}
	if (identical(want, "param_bootstrap")) spec$args$statistic = "estimate"
	spec = edi_resolve_spec(inf, spec, if (identical(want, "jackknife")) "se" else "estimate", support)
	if (identical(want, "jackknife")) {
		sv = edi_unified_supported_values(inf, support, spec, "unit", "se")
		if (!(spec$args$unit %in% sv)) edi_unified_refuse(inf, "jackknife", "estimate", "unit", spec$args$unit, sv, "jackknife_unit_not_supported")
	}
	spec
}


# ---- per-call estimate_type and estimand (unified_procedure_api.md TODO-6) -------------------------------
#
# A verb computes under its own estimate_type and estimand without writing the object's stored
# switches (private$estimate_type, private$estimand): it enters an *estimate context* for the
# duration of the call (private$estimate_context, NULL outside a call) and leaves it on exit. Every
# reader of the type or the estimand reads the effective value (edi_effective_estimate_type(),
# edi_effective_estimand(), so get_estimand() / get_estimate_type() too), and every result cache that
# depends on them is partitioned by context: the slots in edi_estimate_context_slots() always hold
# the effective context's caches, and the other contexts' slots wait in
# private$estimate_context_store until that context is entered again. So no cache is dropped on a
# switch, a cached value is only ever read back under the context it was computed in, and a call
# needs no pooled work object for its estimate type or estimand. The fit (cached_mod and the raw
# beta_hat_T / s_beta_hat_T, which every class re-derives from cached_mod per estimand) is shared by
# every context, as before.
#
# The stored-switch setters (set_estimate_type(), set_estimand(), and so the constructor's
# estimate_type argument) are thin wrappers over the same partition switch
# (edi_estimate_context_set_stored()); Phase 4 deletes them (DECISION-v1.1.0-TODO-299b).

#' The result-cache slots of `cached_values` that depend on the estimate type or the estimand:
#' exactly the slots set_estimate_type() and set_estimand() dropped before TODO-6 (the resampling
#' distributions, the randomization statistics, the reusable workers, which are clones carrying their
#' context, the jackknife pieces and the typed estimate).
#' @keywords internal
#' @noRd
edi_estimate_context_slots = function() {
	c(vapply(EDI_RESAMPLING_DRAW_CONTRACTS, function(x) x$cache_name, character(1)),
		"t0s_rand", "t0s_rand_slopes", "t0s_rand_permutation_signature",
		"reusable_rand_worker", "reusable_bootstrap_worker",
		"jackknife_summary", "jack_distr_cache", "bayes_jack_distr_cache", "typed_estimate")
}

#' The estimate type in effect: the running call's, else the stored switch.
#' @keywords internal
#' @noRd
edi_effective_estimate_type = function(private) {
	private$estimate_context$estimate_type %||% private$estimate_type %||% "raw"
}

#' The estimand in effect: the running call's, else the stored switch ("conditional" on classes
#' without the MarginalEstimand component).
#' @keywords internal
#' @noRd
edi_effective_estimand = function(private) {
	private$estimate_context$estimand %||% private$estimand %||% "conditional"
}

edi_estimate_context_key = function(estimate_type, estimand) paste0(estimate_type, "|", estimand)

#' What a stored context partition is valid for: the same pieces that key the unified verbs' work
#' objects (the data, the subclass state key, the optimizer and the likelihood settings), so a
#' partition built before the data or the fit settings changed is never loaded again.
#' @keywords internal
#' @noRd
edi_estimate_context_stamp = function(private) {
	list(edi_unified_data_signature(private), edi_unified_state_key(private), private$optimization_alg,
		private$likelihood_test_variance, private$harden)
}

#' Move the context-dependent cache slots of the context `from_key` into the store and load the
#' slots of `to_key` from it (nothing to load the first time a context is entered). The stamp is
#' computed only when there is something to stash or a store to check.
#' @keywords internal
#' @noRd
edi_estimate_context_swap = function(private, from_key, to_key, stamp = NULL) {
	if (identical(from_key, to_key)) return(invisible(NULL))
	cv = private$cached_values
	if (!is.list(cv)) cv = list()
	held = cv[intersect(edi_estimate_context_slots(), names(cv))]
	held = held[!vapply(held, function(v) is.null(v) || (is.list(v) && !length(v)), logical(1))]
	store = private$estimate_context_store
	if (!length(held) && is.null(store)) return(invisible(NULL))
	stamp = stamp %||% edi_estimate_context_stamp(private)
	if (is.null(store) || !identical(store$stamp, stamp)) store = list(stamp = stamp, caches = list())
	if (length(held)) store$caches[[from_key]] = held else store$caches[[from_key]] = NULL
	for (nm in names(held)) cv[[nm]] = NULL
	incoming = store$caches[[to_key]]
	store$caches[to_key] = NULL
	for (nm in names(incoming)) cv[nm] = list(incoming[[nm]])
	if (is.null(cv$rand_distr_cache)) cv$rand_distr_cache = list()
	private$cached_values = cv
	private$estimate_context_store = if (length(store$caches)) store
	invisible(NULL)
}

#' Enter a call's estimate context (NULL keeps the effective value of that axis). Returns the
#' restore function, or NULL when the call's context is already the effective one. The values are
#' validated by the caller (edi_validate_call() for the verbs).
#' @keywords internal
#' @noRd
edi_estimate_context_enter = function(private, estimate_type = NULL, estimand = NULL) {
	cur_et = edi_effective_estimate_type(private)
	cur_es = edi_effective_estimand(private)
	et = estimate_type %||% cur_et
	es = estimand %||% cur_es
	if (identical(et, cur_et) && identical(es, cur_es)) return(NULL)
	from = edi_estimate_context_key(cur_et, cur_es)
	to = edi_estimate_context_key(et, es)
	prev = private$estimate_context
	edi_estimate_context_swap(private, from, to)
	private$estimate_context = list(estimate_type = et, estimand = es)
	function() {
		edi_estimate_context_swap(private, to, from)
		private$estimate_context = prev
	}
}

#' Run `fn()` under an estimate context, leaving it (and restoring the caches) afterwards, also on
#' error.
#' @keywords internal
#' @noRd
edi_with_estimate_context = function(private, estimate_type = NULL, estimand = NULL, fn) {
	restore = edi_estimate_context_enter(private, estimate_type, estimand)
	if (is.function(restore)) on.exit(restore(), add = TRUE)
	fn()
}

#' The body of the stored-switch setters (set_estimate_type(), set_estimand()): write the stored
#' switch and switch the cache partition when the effective context changes (it does not while a
#' call's context overrides that axis). Values are validated by the setter.
#' @keywords internal
#' @noRd
edi_estimate_context_set_stored = function(private, estimate_type = NULL, estimand = NULL) {
	from = edi_estimate_context_key(edi_effective_estimate_type(private), edi_effective_estimand(private))
	if (!is.null(estimate_type)) private$estimate_type = estimate_type
	if (!is.null(estimand)) private$estimand = estimand
	edi_estimate_context_swap(private, from,
		edi_estimate_context_key(edi_effective_estimate_type(private), edi_effective_estimand(private)))
	invisible(NULL)
}

#' The estimate of an explicit estimate type (DECISION-v1.1.0-TODO-5b (b)): the class's own
#' estimate under "raw" (or while a correction is being built from the raw estimate), else the
#' vocabulary's method for the type, built from the raw estimate and cached in the context's
#' typed_estimate slot. private$compute_current_typed_estimate() is this with the effective type;
#' the resampling worker hooks call it with the type of their call (edi_typed_worker_hook()).
#' @keywords internal
#' @noRd
edi_typed_estimate = function(self, private, type, ...) {
	if (identical(type, "raw") || isTRUE(private$estimate_type_force_raw)) {
		return(self$compute_estimate(...))
	}
	cache = private$cached_values$typed_estimate
	if (!is.null(cache) && !is.null(cache[[type]])) return(cache[[type]])
	info = private$estimate_type_vocabulary()[[type]]
	if (is.null(info)) {
		stop(edi_estimate_type_condition(self, "edi_estimate_type_not_supported",
			sprintf("%s has no estimate_type = \"%s\".", class(self)[1L], type), type))
	}
	# Support that depends on this object, not on the class (the registry part was checked by the
	# setter or by edi_validate_call()).
	if (is.function(info$available) && !isTRUE(info$available(self, private))) {
		stop(edi_estimate_type_condition(self, "edi_estimate_type_not_supported",
			sprintf("%s cannot compute estimate_type = \"%s\" for this object: %s",
				class(self)[1L], type, info$unavailable_reason %||% "not available."), type))
	}
	# The named method builds the correction from the raw estimate, so it (and every clone it makes)
	# runs with compute_estimate() raw.
	prev = private$estimate_type_force_raw
	private$estimate_type_force_raw = TRUE
	val = tryCatch(self[[info$method]](), finally = private$estimate_type_force_raw <- prev)
	if (is.null(private$cached_values$typed_estimate)) private$cached_values$typed_estimate = list()
	private$cached_values$typed_estimate[[type]] = val
	val
}

#' A resampling worker's statistic for an explicit estimate type: the worker's estimate of that
#' type, NA when the worker's fit is non-estimable.
#' @keywords internal
#' @noRd
edi_worker_typed_estimate = function(worker, type) {
	wp = worker$.__enclos_env__$private
	theta = as.numeric(edi_typed_estimate(worker, wp, type, estimate_only = TRUE))[1L]
	if (is.function(worker$is_nonestimable) && isTRUE(worker$is_nonestimable("estimate"))) return(NA_real_)
	theta
}

#' The worker hook of a resampling call, with the call's estimate type threaded in as an argument
#' (resolved once when the hook is built, never read from the worker's state): the class's own hook
#' under "raw" (unchanged behaviour), else the worker's estimate of that type.
#' @keywords internal
#' @noRd
edi_typed_worker_hook = function(private, hook, type = edi_effective_estimate_type(private)) {
	if (identical(type, "raw") || isTRUE(private$estimate_type_force_raw)) return(hook)
	function(worker_state, ...) edi_worker_typed_estimate(worker_state$worker, type)
}
