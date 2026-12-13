# v1.1.0-TODO-299 Phase 2 family file (e): the cross-cutting estimate_type / estimand pieces. Owned by
# the estimate-type / estimand family agent (R/package_tests/unified_api_golden/PHASE2_FILE_OWNERSHIP.md):
# compute_estimate(procedure = ) tuning of a resampling estimate type. The per-family estimate-type
# rules are each family's `estimate_type_rule` hook; the per-estimand registry fields are the class
# declarations' (testing_types_by_estimand, families_by_estimand) and the estimand registry's
# (delta_shift_by_estimand, no_effect_by_estimand; unified_api_estimand.R, Phase 4 item R2).

#' One estimate type's vocabulary entry (private$estimate_type_vocabulary(), Phase 4 item R3), or NULL.
#' @keywords internal
#' @noRd
edi_estimate_type_info = function(private, type) {
	private$estimate_type_vocabulary()[[type]]
}

#' compute_estimate(procedure = ): the tuning spec of a resampling estimate type, the family its
#' vocabulary entry names in `tuning_family` (Phase 4 item R3: edi_param_bootstrap() for
#' "param_bootstrap", edi_jackknife() for "jackknife_bc"); a type without one takes no procedure.
#' @keywords internal
#' @noRd
edi_unified_validate_estimate_procedure = function(inf, proc, et, support, where) {
	info = edi_estimate_type_info(inf$.__enclos_env__$private, et) %||% list()
	want = info$tuning_family %||% NA_character_
	if (is.null(proc) || identical(proc, "auto")) {
		if (is.na(want)) return(NULL)
		proc = info$tuning_default()
	}
	spec = edi_as_spec(proc, where)
	if (!identical(spec$family, want)) {
		edi_stop_invalid_argument(where, "procedure", spec,
			if (is.na(want)) "\"auto\" (estimate_type = \"raw\" takes no procedure)" else EDI_UNIFIED_FAMILY_SCHEMA[[want]]$constructor,
			sprintf("The procedure of compute_estimate() is the tuning of estimate_type = \"%s\".", et))
	}
	if (identical(want, "param_bootstrap")) spec$args$statistic = "estimate"
	spec = edi_resolve_spec(inf, spec, info$tuning_verb %||% "estimate", support)
	if (identical(want, "jackknife")) {
		sv = edi_unified_supported_values(inf, support, spec, "unit", "se")
		if (!(spec$args$unit %in% sv)) edi_unified_refuse(inf, "jackknife", "estimate", "unit", spec$args$unit, sv, "jackknife_unit_not_supported")
	}
	# v1.1.0-TODO-299 Phase 4 review: the family's named predicates (e.g. the jackknife unit's design requirement)
	edi_unified_check_value_predicates(inf, want, "estimate", spec, support, "conditional")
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

# Refs: unified_procedure_api.md TODO-6
#' The result-cache slots of `cached_values` that depend on the estimate type or the estimand:
#' exactly the slots set_estimate_type() and set_estimand() dropped before the per-call estimate context (the resampling
#' distributions, the randomization statistics, the reusable workers, which are clones carrying their
#' context, the jackknife pieces and the typed estimate).
#' @keywords internal
#' @noRd
edi_estimate_context_slots = function() {
	c(vapply(EDI_RESAMPLING_DRAW_CONTRACTS, function(x) x$cache_name, character(1)),
		"t0s_rand", "t0s_rand_slopes", "t0s_rand_permutation_signature",
		"reusable_rand_worker", "reusable_bootstrap_worker",
		EDI_ESTIMAND_ONLY_CONTEXT_SLOTS, "typed_estimate")
}

# Refs: unified_procedure_api.md TODO-6
#' The context slots that depend on the estimand only: the jackknife is always built from the raw
#' estimate (set_estimate_type() kept them before the per-call estimate context, set_estimand() dropped them), so a switch of
#' estimate type alone leaves them in place. The bias of a jackknife_bc estimate is then read from the
#' same jackknife as the estimate (InferenceContinKKGLMM golden case d7af44231c775f64: a second,
#' separate jackknife gave bias 0.0069 instead of 0.0181).
#' @keywords internal
#' @noRd
EDI_ESTIMAND_ONLY_CONTEXT_SLOTS = c("jackknife_summary", "jack_distr_cache", "bayes_jack_distr_cache")

# Refs: v1.1.0-TODO-299 Phase 4
#' The estimate type in effect: the running call's, else "raw" (the stored switch and its setter were
#' removed).
#' @keywords internal
#' @noRd
edi_effective_estimate_type = function(private) {
	private$estimate_context$estimate_type %||% "raw"
}

# Refs: v1.1.0-TODO-299 Phase 4
#' The estimand in effect: the running call's, else "conditional" (the stored switch and set_estimand()
#' were removed).
#' @keywords internal
#' @noRd
edi_effective_estimand = function(private) {
	private$estimate_context$estimand %||% "conditional"
}

edi_estimate_context_key = function(estimate_type, estimand) paste0(estimate_type, "|", estimand)

#' What a stored context partition is valid for: the same pieces that key the unified verbs' work
#' objects (the data, the subclass state key, the optimizer and the likelihood settings), so a
#' partition built before the data or the fit settings changed is never loaded again.
#' @keywords internal
#' @noRd
edi_estimate_context_stamp = function(private) {
	list(edi_unified_data_signature(private), edi_unified_state_key(private))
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
	slots = edi_estimate_context_slots()
	same_estimand = identical(sub("^[^|]*\\|", "", from_key), sub("^[^|]*\\|", "", to_key))
	if (same_estimand) slots = setdiff(slots, EDI_ESTIMAND_ONLY_CONTEXT_SLOTS)
	held = cv[intersect(slots, names(cv))]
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
#'
#' `self` given (a verb call): the call is isolated from the caller's object. Every data field of the
#' object (its fit, warm starts and result caches; not the verbs' own unified_* memo) is restored on
#' exit, so what a later call on the object returns never depends on a call in another context (a
#' jackknife_bc estimate refits the caller and moved its later raw fit by ~2e-5 on
#' InferencePropZeroOneInflatedBetaRegr; the coordinator's Phase 2 check of Phase 1 review HIGH 1).
#' Without `self` (the internal pool setup) only the context and its cache partition are switched.
#' @keywords internal
#' @noRd
edi_estimate_context_enter = function(private, estimate_type = NULL, estimand = NULL, self = NULL) {
	cur_et = edi_effective_estimate_type(private)
	cur_es = edi_effective_estimand(private)
	et = estimate_type %||% cur_et
	es = estimand %||% cur_es
	if (identical(et, cur_et) && identical(es, cur_es)) return(NULL)
	# A call inside an isolated call (the raw-context pieces of a jackknife_bc estimate) is already
	# isolated by the outer one, which restores everything; it only switches the partition, so it
	# shares the outer call's estimand-only caches (its jackknife).
	if (!is.null(self) && !isTRUE(private$estimate_context$isolated)) return(edi_estimate_context_enter_isolated(self, private, et, es))
	from = edi_estimate_context_key(cur_et, cur_es)
	to = edi_estimate_context_key(et, es)
	prev = private$estimate_context
	edi_estimate_context_swap(private, from, to)
	private$estimate_context = list(estimate_type = et, estimand = es, isolated = prev$isolated)
	function() {
		edi_estimate_context_swap(private, to, from)
		private$estimate_context = prev
	}
}

#' Reset an object's fit state to what a freshly constructed object has: empty result caches
#' (cached_values), no warm start, and every other private `cached_*` fit field (cached_mod, the GLMM
#' variance-component starts cached_vc_params*, the cached design matrices, ...) at its fresh value,
#' NULL. The pieces must go together: a class refits only when cached_mod is missing, while what it
#' derives from the fit (e.g. cached_values$likelihood_test_context, read by
#' get_likelihood_test_spec()) lives in cached_values. Emptying cached_values alone after a
#' compute_estimate() made InferenceContinKKGLMM's parametric-bootstrap interval NA
#' ("param_bootstrap_estimate_spec_unavailable"); clearing the fit alone left cached_vc_params, which
#' moved its jackknife bias from 0.0181 to 0.0069. Used by the isolated estimate context, the seeded-call
#' isolation, the verbs' work objects and clear_cache().
#' @keywords internal
#' @noRd
edi_reset_fit_state = function(private) {
	# The once-per-object separation warning flag outlives a fit reset: it records a warning the user has
	# already seen, not fit state. Without it, a refit after the reset (e.g. under jackknife_bc) warns again
	# (v1.1.0-TODO-302: KK GEE separation now returns NA, so it refits).
	warned = isTRUE(private$cached_values$logistic_separation_warned)
	private$cached_values = list(rand_distr_cache = list(), m_cache = list(), likelihood_test_eval_cache = list())
	if (warned) private$cached_values$logistic_separation_warned = TRUE
	if (is.function(private$clear_fit_warm_start)) private$clear_fit_warm_start()
	for (nm in setdiff(grep("^cached_", ls(private, all.names = TRUE), value = TRUE), "cached_values")) {
		if (bindingIsLocked(nm, private) || is.function(get(nm, envir = private, inherits = FALSE))) next
		assign(nm, NULL, envir = private)
	}
	invisible(NULL)
}

#' The isolated form of edi_estimate_context_enter(): the same snapshot of the object's data fields
#' as edi_unified_run_isolated() (lazy components installed first, so a restore cannot undo an
#' install), the call's context entered on a fresh object state (the raw fit computed first under
#' jackknife_bc), and everything restored on exit.
#' @keywords internal
#' @noRd
edi_estimate_context_enter_isolated = function(self, private, et, es) {
	edi_unified_install_lazy_components(self)
	keep = function(nm) !startsWith(nm, "unified_") && !startsWith(nm, ".__") && !identical(nm, "compute_estimate_impl")
	names0 = Filter(keep, ls(private, all.names = TRUE))
	names0 = names0[!vapply(names0, function(nm) is.function(get(nm, envir = private, inherits = FALSE)), logical(1))]
	saved = mget(names0, envir = private)
	# The call starts as a freshly constructed object would (empty result caches, no fit, no warm
	# start), so its result never depends on the caller's history. Under jackknife_bc the raw estimate
	# is then fitted first, the order of the old jackknife methods (their leave-one-out refits
	# warm-start from that fit: InferenceOrdinalKKGEE's jackknife bias moved by rel 1.6e-4 without it,
	# golden case 219195d6c2ee2c8f). Other contexts are not pre-fitted: their old methods fit in
	# their own order (a pre-fit moved the parametric-bootstrap estimates and the ZOIB marginal Wald
	# results by up to rel 5.5e-3).
	edi_reset_fit_state(private)
	private$estimate_context_store = NULL
	private$estimate_context = list(estimate_type = et, estimand = es, isolated = TRUE)
	if (identical(et, "jackknife_bc")) tryCatch(private$compute_raw_estimate(estimate_only = TRUE), error = function(e) NULL)
	function() {
		for (nm in setdiff(Filter(keep, ls(private, all.names = TRUE)), names0)) {
			v = get(nm, envir = private, inherits = FALSE)
			if (!is.function(v) && !bindingIsLocked(nm, private)) assign(nm, NULL, envir = private)
		}
		for (nm in names0) {
			if (bindingIsLocked(nm, private)) next
			assign(nm, saved[[nm]], envir = private)
		}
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

# Refs: DECISION-v1.1.0-TODO-5b (b)
#' The estimate of an explicit estimate type: the class's own
#' estimate under "raw" (or while a correction is being built from the raw estimate), else the
#' vocabulary's private method for the type (Phase 4 item R3), built from the raw estimate and cached in
#' the context's typed_estimate slot. private$compute_current_typed_estimate() is this with the effective type;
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
	# The named private method builds the correction from the raw estimate, so it (and every clone it
	# makes) runs with compute_estimate() raw.
	prev = private$estimate_type_force_raw
	private$estimate_type_force_raw = TRUE
	val = tryCatch(private[[info$private_method]](), finally = private$estimate_type_force_raw <- prev)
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
