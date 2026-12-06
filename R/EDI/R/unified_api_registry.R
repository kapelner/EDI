# v1.1.0-TODO-299, Phase 1 (unified_procedure_api.md TODO-2, §4c and §5): class support lookup,
# named predicates, edi_resolve_spec() (deterministic "auto" resolution) and edi_validate_call(), the
# only place the unified verbs check their arguments. Every check reads the family schema and the
# families' hooks (registered by R/EDI/R/unified_api_family_*.R) and the class-support table
# (unified_api_class_support_generated.R); no verb, spec or class carries its own list of legal values.

# ---- class support ----------------------------------------------------------------------------------

#' The class-support entry for an inference object: the generated table's entry for its class, else
#' for its nearest registered ancestor (user and test subclasses), else NULL.
#' @keywords internal
#' @noRd
edi_unified_class_support = function(inf) {
	for (cl in class(inf)) {
		e = EDI_UNIFIED_CLASS_SUPPORT[[cl]]
		if (!is.null(e)) return(e)
	}
	NULL
}

#' Capability needed by a call (the family's `capability` hook; `mode` distinguishes e.g. the
#' bootstrap's ordinary, Bayesian and m-out-of-n schemes).
#' @keywords internal
#' @noRd
edi_unified_family_capability = function(family, verb, mode = NULL, spec = NULL) {
	edi_unified_family_hook(family, "capability")(verb, mode, spec)
}

edi_unified_spec_mode = function(spec) edi_unified_family_hook(spec$family, "mode")(spec)

#' Supported values of one choice argument for this object (class-support table subsets).
#' Returns NULL when the argument is not a choice restricted per class.
#' @keywords internal
#' @noRd
edi_unified_supported_values = function(inf, support, spec, arg, verb, estimand = "conditional") {
	# Testing types and information preferences can depend on the estimand (registry *_by_estimand).
	information = support$information_by_estimand[[estimand]] %||% support$information
	ctx = list(inf = inf, support = support, spec = spec, verb = verb, estimand = estimand,
		mode = edi_unified_spec_mode(spec), sch = EDI_UNIFIED_FAMILY_SCHEMA[[spec$family]]$args,
		caps = support$capabilities %||% character(),
		testing_types = support$testing_types_by_estimand[[estimand]] %||% support$testing_types,
		info_vals = if (length(information)) unique(sub("^auto$", "adaptive", information)) else "not_applicable")
	edi_unified_family_hook(spec$family, "supported_values")(arg, ctx)
}

# ---- named predicates (§4c) -------------------------------------------------------------------------
# Support that depends on the object or its data, registered once and evaluated by the validator.
# Phase 1 evaluates today's own private gate where one exists, so the predicate cannot disagree with
# the method it guards; Phase 2 moves the rule itself here.

# ---- seeds -------------------------------------------------------------------------------------------

#' seed = "auto": the object's seed (set_seed() / the constructor's seed); if none was set, one integer
#' drawn from the session RNG once per object and stored (§5).
#' @keywords internal
#' @noRd
edi_unified_object_seed = function(private) {
	if (!is.null(private$seed)) return(as.integer(private$seed)[1L])
	if (is.null(private$unified_seed)) private$unified_seed = sample.int(.Machine$integer.max, 1L)
	private$unified_seed
}

# ---- auto resolution (§5) ---------------------------------------------------------------------------

edi_unified_method_default = function(support, method, arg) {
	d = support$method_defaults[[method]]
	if (is.null(d) || !(arg %in% names(d))) return(NULL)
	d[[arg]]
}

#' Resolve every "auto" in a spec to a concrete value, deterministically from (class, design, data,
#' the other arguments): the family's `resolve` hook does its arguments, this function the seed and
#' the bookkeeping. Values that do not apply to this call resolve to "not_applicable".
#' @keywords internal
#' @noRd
edi_resolve_spec = function(inf, spec, verb, support = edi_unified_class_support(inf), estimand = "conditional") {
	private = inf$.__enclos_env__$private
	a = spec$args
	is_auto = function(x) is.character(x) && length(x) == 1L && identical(x, "auto")
	# The arguments the caller set to something other than the schema default: only these are passed
	# on to the old method; the others are left to its own (1.0.x) defaults, which is what they resolve to.
	sch = EDI_UNIFIED_FAMILY_SCHEMA[[spec$family]]$args
	explicit = attr(spec, "explicit", exact = TRUE) %||%
		names(a)[vapply(names(a), function(nm) !identical(a[[nm]], sch[[nm]]$default), logical(1))]
	ctx = list(inf = inf, private = private, spec = spec, args = a, verb = verb, support = support, estimand = estimand,
		sch = sch, is_auto = is_auto,
		info_default = function() if (length(support$information_by_estimand[[estimand]] %||% support$information)) "adaptive" else "not_applicable",
		method_default = function(method, arg) edi_unified_method_default(support, method, arg))
	res = edi_unified_family_hook(spec$family, "resolve")(ctx)
	a = res$args
	if ("seed" %in% names(a)) {
		if (!isTRUE(res$seed_needed)) a$seed = "not_applicable"
		else if (is_auto(a$seed)) a$seed = edi_unified_object_seed(private)
	}
	spec$args = a
	attr(spec, "explicit") = explicit
	attr(spec, "resolved") = TRUE
	attr(spec, "verb") = verb
	attr(spec, "old_method") = res$method
	spec
}

#' The default procedure for a verb (registry default_procedure / default_se_procedure).
#' @keywords internal
#' @noRd
edi_unified_default_procedure = function(inf, verb, support) {
	# §5 / §4c: a data-dependent default first (edi_unified_data_default_procedure(),
	# unified_api_family_wald_asymp.R: e.g. RMST / KM difference on interval-censored data, whose 1.0.x
	# compute_asymp_*() returned the bootstrap), with the edi_control() values the 1.0.x call passed.
	dd = edi_unified_data_default_procedure(inf, verb, support)
	if (!is.null(dd)) return(structure(dd$spec, edi_default_control = dd$control))
	key = if (identical(verb, "se")) support$default_se_procedure else support$default_procedure
	if (is.null(key) || is.na(key)) {
		edi_unified_raise(inf, paste0("compute_", verb), paste0(verb, "_no_default_procedure"),
			why = "the class registry names no default procedure for this verb", label = paste0("compute_", verb, "() with procedure = \"auto\""))
	}
	# "family" or "family:shorthand" (e.g. "asymp:native"): a registered procedure shorthand
	edi_as_spec(if (grepl(":", key, fixed = TRUE)) sub("^[^:]*:", "", key) else key)
}

#' Whether the object offers one capability for a call with this estimand: the registry's effective
#' capabilities for the class on this design (cached per class), refined by that capability's own live
#' gate only (EDI_INFERENCE_LIVE_CAPABILITY_GATES), and the non-conditional-estimand rule for the
#' randomization CIs applied to the call's estimand. The same answer as inf$capabilities() for the
#' object's own estimand, without evaluating every live gate (which installs lazy components).
#' @keywords internal
#' @noRd
edi_unified_has_capability = function(inf, cap, estimand = "conditional") {
	private = inf$.__enclos_env__$private
	gate = EDI_INFERENCE_LIVE_CAPABILITY_GATES[[cap]]
	if (!is.null(gate)) {
		gate_fn = tryCatch(private[[gate]], error = function(e) NULL)
		if (is.function(gate_fn)) return(isTRUE(tryCatch(gate_fn(), error = function(e) FALSE)))
	}
	if (!identical(estimand, "conditional") && cap %in% c("randomization_ci", "randomization_bootstrap_ci")) return(FALSE)
	# The design-level effective capabilities do not change for an object (its design is fixed), so
	# they are computed once per object.
	caps = private$unified_static_caps
	if (is.null(caps)) {
		name = NULL
		for (cl in class(inf)) if (exists(cl, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)) { name = cl; break }
		caps = if (is.null(name)) tryCatch(inf$capabilities(), error = function(e) character()) else get_effective_capabilities(name, private$des_obj)
		private$unified_static_caps = caps
	}
	cap %in% caps
}

# ---- the validator (§4c) ----------------------------------------------------------------------------

edi_unified_refuse = function(inf, family, verb, arg, value, supported, reason) {
	cls = class(inf)[1L]
	ctor = EDI_UNIFIED_FAMILY_SCHEMA[[family]]$constructor %||% family
	shown = if (inherits(value, "edi_spec")) format(value) else paste0("\"", paste(format(value), collapse = ","), "\"")
	why = if (is.null(arg)) {
		sprintf("%s() is not offered for compute_%s() on this object", ctor, verb)
	} else {
		sprintf("%s(%s = %s) for compute_%s(); the class registry lists %s", ctor, arg, shown, verb,
			if (length(supported)) paste0("\"", supported, "\"", collapse = ", ") else "no supported value")
	}
	edi_unified_raise(inf, family, reason, why = why, label = paste0("this ", EDI_UNIFIED_FAMILY_SCHEMA[[family]]$label %||% family, " procedure"))
}

#' edi_raise_unsupported_procedure() for unified-verb procedure names that have no entry in the
#' label / alternative lookups.
#' @keywords internal
#' @noRd
edi_unified_raise = function(inf, procedure, reason, why = NULL, label = NULL) {
	look = function(tab) tryCatch(tab[[procedure]], error = function(e) NULL)
	edi_raise_unsupported_procedure(inf, procedure, reason, why = why,
		label = label %||% look(EDI_UNSUPPORTED_PROCEDURE_LABELS) %||% gsub("_", " ", procedure),
		alternative = look(EDI_UNSUPPORTED_PROCEDURE_ALTERNATIVES) %||% "")
}

#' Validate one verb call against the family schema and the class-support table, resolving every
#' "auto". Returns the resolved call: list(verb, spec, estimate_type, estimand, alpha, delta,
#' alternative, control). Raises edi_invalid_argument (schema), edi_unsupported_procedure (class
#' support), edi_estimand_not_supported and the edi_estimate_type_* conditions.
#' @keywords internal
#' @noRd
edi_validate_call = function(verb, inf, args) {
	private = inf$.__enclos_env__$private
	cls = class(inf)[1L]
	where = paste0(cls, "$compute_", verb, "()")
	support = edi_unified_class_support(inf)
	if (is.null(support)) support = edi_unified_live_support(inf)
	out = list(verb = verb)
	# verb-level arguments
	for (nm in intersect(names(EDI_UNIFIED_VERB_SCHEMA), names(args))) {
		if (!(verb %in% EDI_UNIFIED_VERB_SCHEMA[[nm]]$verbs)) next
		out[nm] = list(edi_schema_check_arg(EDI_UNIFIED_VERB_SCHEMA[[nm]], args[[nm]], where, nm))
	}
	if (!is.null(out$alpha) && (out$alpha <= 0 || out$alpha >= 1)) edi_stop_invalid_argument(where, "alpha", out$alpha, "a number strictly between 0 and 1")
	# control
	control = args$control %||% edi_control()
	if (!inherits(control, "edi_control")) edi_stop_invalid_argument(where, "control", control, "an edi_control() object")
	out$control = control
	# estimate type: schema = the vocabulary; class support = the registry's list
	et = args$estimate_type %||% "auto"
	vocab = names(private$estimate_type_vocabulary())
	if (!(is.character(et) && length(et) == 1L && et %in% c("auto", vocab))) edi_stop_invalid_argument(where, "estimate_type", et, c("auto", vocab))
	if (identical(et, "auto")) et = "raw"
	if (!(et %in% (support$estimate_types %||% "raw"))) {
		stop(edi_estimate_type_condition(inf, "edi_estimate_type_not_supported",
			sprintf("%s does not support estimate_type = \"%s\"; the class registry lists: %s.", cls, et,
				paste0("\"", support$estimate_types %||% "raw", "\"", collapse = ", ")), et))
	}
	out$estimate_type = et
	# estimand
	es = args$estimand %||% "auto"
	if (!(is.character(es) && length(es) == 1L && !is.na(es))) edi_stop_invalid_argument(where, "estimand", es, c("auto", support$estimands))
	if (identical(es, "auto")) es = "conditional"
	if (!(es %in% (support$estimands %||% "conditional"))) {
		stop(structure(class = c("edi_estimand_not_supported", "error", "condition"), list(
			message = sprintf("%s does not support estimand = \"%s\"; the class registry lists: %s.", cls, es,
				paste0("\"", support$estimands %||% "conditional", "\"", collapse = ", ")),
			call = NULL, inference_class = cls)))
	}
	out$estimand = es
	# procedure
	proc = args$procedure %||% "auto"
	if (identical(verb, "estimate")) {
		out$spec = edi_unified_validate_estimate_procedure(inf, proc, et, support, where)
		return(out)
	}
	spec = edi_as_spec(proc, where)
	if (identical(spec, "auto")) {
		spec = edi_unified_default_procedure(inf, verb, support)
		# The edi_control() values the data-dependent default's 1.0.x call passed (na.rm = TRUE for the
		# bootstrap p-value), where the caller left them "auto".
		dc = attr(spec, "edi_default_control", exact = TRUE)
		for (nm in names(dc)) if (identical(out$control[[nm]], "auto")) out$control[nm] = list(dc[[nm]])
		attr(spec, "edi_default_control") = NULL
	}
	family = spec$family
	if (!(verb %in% EDI_UNIFIED_FAMILY_SCHEMA[[family]]$verbs)) {
		edi_unified_refuse(inf, family, verb, NULL, NULL, NULL, paste0(family, "_not_for_compute_", verb))
	}
	edi_unified_family_hook(family, "pre_validate")(inf, spec, verb, support)
	# Arguments the schema does not apply to this verb must be left at their default (LOW 8 of the
	# Phase 1 review: compute_se(edi_bootstrap(type = "percentile")) used to ignore `type` silently).
	sch_args = EDI_UNIFIED_FAMILY_SCHEMA[[family]]$args
	for (nm in names(spec$args)) {
		if (verb %in% sch_args[[nm]]$verbs) next
		if (identical(spec$args[[nm]], sch_args[[nm]]$default)) next
		edi_stop_invalid_argument(where, nm, spec$args[[nm]], c(if (identical(sch_args[[nm]]$default, "auto")) "auto" else format(sch_args[[nm]]$default)),
			sprintf("`%s` of %s() applies only to %s, not to compute_%s().", nm, EDI_UNIFIED_FAMILY_SCHEMA[[family]]$constructor,
				paste0("compute_", sch_args[[nm]]$verbs, "()", collapse = " / "), verb))
	}
	spec = edi_resolve_spec(inf, spec, verb, support, out$estimand)
	edi_unified_family_hook(family, "post_validate")(inf, spec, verb, support)
	mode = edi_unified_spec_mode(spec)
	cap = edi_unified_family_capability(family, verb, mode, spec)
	has_cap = function(cp) edi_unified_has_capability(inf, cp, out$estimand)
	if (!is.na(cap) && !has_cap(cap)) {
		edi_unified_raise(inf, cap, paste0(cap, "_not_supported"))
	}
	# every choice argument against the class-support subset
	for (nm in names(spec$args)) {
		val = spec$args[[nm]]
		if (inherits(val, "edi_spec")) {
			if (!has_cap("jackknife")) edi_unified_raise(inf, "jackknife", "jackknife_not_supported")
			sv = edi_unified_supported_values(inf, support, val, "unit", "se")
			if (!(val$args$unit %in% sv)) edi_unified_refuse(inf, "jackknife", verb, "unit", val$args$unit, sv, "jackknife_unit_not_supported")
			next
		}
		if (!(is.character(val) && length(val) == 1L)) next
		if (identical(val, "not_applicable")) next
		sv = edi_unified_supported_values(inf, support, spec, nm, verb, out$estimand)
		if (is.null(sv)) next
		if (identical(nm, "se") && identical(val, "jackknife")) next
		if (!(val %in% sv)) edi_unified_refuse(inf, family, verb, nm, val, sv, paste0(family, "_", nm, "_not_supported"))
	}
	# named predicates
	for (vp in edi_unified_family_hook(family, "value_predicates")) {
		val = spec$args[[vp$arg]]
		if (is.character(val) && length(val) == 1L && val %in% vp$values) {
			pred = get(vp$requires, envir = EDI_UNIFIED_PREDICATES, inherits = FALSE)
			if (!isTRUE(pred$fn(inf, val))) {
				edi_unified_refuse(inf, family, verb, vp$arg, val, setdiff(edi_unified_supported_values(inf, support, spec, vp$arg, verb, out$estimand), vp$values),
					paste0(vp$requires, "_not_met"))
			}
		}
	}
	# one-sided p-values (§4b): each family's `one_sided` hook says where they are wired
	if (identical(verb, "pval") && !identical(out$alternative %||% "two.sided", "two.sided")) {
		# Phase 2 (families (a), (d)): the hook also receives the inference object as `inf` when it
		# takes it (a `...` or an `inf` formal), for one-sided support that depends on the class or
		# the object (e.g. a signed statistic); a hook with only (spec, support) is called as before.
		os_hook = edi_unified_family_hook(family, "one_sided")
		os_ok = if (any(c("...", "inf") %in% names(formals(os_hook)))) os_hook(spec, support, inf = inf) else os_hook(spec, support)
		if (!isTRUE(os_ok)) {
			edi_unified_raise(inf, family, "one_sided_not_supported",
				why = sprintf("alternative = \"%s\" with %s: the class registry does not offer a one-sided p-value for this procedure",
					out$alternative, format(spec)), label = "a one-sided p-value")
		}
	}
	edi_unified_check_estimate_type_rules(inf, spec, verb, et)
	out$spec = spec
	if (identical(verb, "pval")) out = edi_unified_check_delta(inf, support, out)
	out
}

#' delta (DECISION-v1.1.0-TODO-299l): an additive shift of the sharp null on the real line, null 0.
#' The registry declares per class and estimand whether a nonzero delta is supported and the old
#' method's no-effect value (the RR g-computation classes: RR = 1), which delta = 0 maps to; sets
#' out$old_delta, the value handed to the old method.
#' @keywords internal
#' @noRd
edi_unified_check_delta = function(inf, support, out) {
	es = out$estimand %||% "conditional"
	shift_ok = support$delta_shift_by_estimand[[es]] %||% TRUE
	if (!isTRUE(shift_ok) && !isTRUE(all.equal(out$delta %||% 0, 0))) {
		edi_unified_raise(inf, "delta", "delta_not_a_real_line_shift",
			why = sprintf("delta = %s for estimand \"%s\": the estimate is on a ratio scale, where delta is not a shift of the sharp null on the real line; delta = 0 tests no effect",
				format(out$delta), es), label = "a nonzero delta")
	}
	# The no-effect value is the default null of the old methods whose delta defaults to NULL (resolved
	# by default_null_value()); methods whose delta defaults to 0 already take a real-line shift.
	method = attr(out$spec, "old_method", exact = TRUE)
	d = if (is.null(method)) NULL else support$method_defaults[[method]]
	takes_null = is.null(method) || ("delta" %in% names(d) && is.null(d[["delta"]]))
	out$old_delta = (out$delta %||% 0) + if (takes_null) (support$no_effect_by_estimand[[es]] %||% 0) else 0
	out
}

#' The registry's estimate-type rules per family (DECISION-v1.1.0-TODO-5a addendum / -5e): the
#' likelihood tests ignore the type; Wald (and a native asymptotic test) needs a type that supplies
#' its own SE; the n-out-of-n bootstrap (percentile / basic / symmetric) and randomization read the
#' type unless it nests resampling; every other family is refused under a non-raw type.
#' @keywords internal
#' @noRd
edi_unified_check_estimate_type_rules = function(inf, spec, verb, et) {
	if (identical(et, "raw")) return(invisible(NULL))
	private = inf$.__enclos_env__$private
	info = private$estimate_type_vocabulary()[[et]] %||% list()
	res = edi_unified_family_hook(spec$family, "estimate_type_rule")(inf, spec, verb, et, info)
	if (is.null(res)) return(invisible(NULL))
	if (inherits(res, "condition")) stop(res)
	# "other": the family does not read the estimate type yet
	label = format(spec)
	stop(edi_estimate_type_condition(inf, "edi_estimate_type_procedure_unsupported",
		sprintf("%s: %s does not use the estimate type yet, so it is refused under estimate_type = \"%s\".",
			class(inf)[1L], label, et), et, procedure = label))
}

#' Fallback class support for classes absent from the generated table (user and test subclasses of a
#' registered class find their ancestor first): derived live from the object's own accessors.
#' @keywords internal
#' @noRd
edi_unified_live_support = function(inf) {
	safe = function(expr) tryCatch(expr, error = function(e) NULL)
	caps = safe(inf$capabilities()) %||% character()
	priv = inf$.__enclos_env__$private
	bt = EDI_UNIFIED_FAMILY_SCHEMA$bootstrap$args$type
	st = EDI_UNIFIED_FAMILY_SCHEMA$subsampling$args$type
	rp = inf$compute_rand_two_sided_pval
	rp_formals = if (is.function(rp)) names(formals(rp)) else character()
	list(
		capabilities = caps,
		estimate_types = safe(inf$get_supported_estimate_types()) %||% "raw",
		estimands = c("conditional", safe(inf$get_supported_estimands())),
		testing_types = if (is.function(inf$get_supported_testing_types)) safe(inf$get_supported_testing_types()) else NULL,
		information = if (is.function(inf$get_supported_information_preferences)) safe(inf$get_supported_information_preferences()) else NULL,
		bootstrap_ci_types = priv$bootstrap_ci_types, bootstrap_pval_types = priv$bootstrap_pval_types,
		bayesian_bootstrap_ci_types = priv$bayesian_bootstrap_ci_types, bayesian_bootstrap_pval_types = priv$bayesian_bootstrap_pval_types,
		rand_bootstrap_ci_types = priv$rand_bootstrap_ci_types, rand_bootstrap_pval_types = priv$rand_bootstrap_pval_types,
		m_out_of_n_ci_types = bt$m_out_of_n_by_verb$ci, m_out_of_n_pval_types = bt$m_out_of_n_by_verb$pval,
		subsampling_ci_types = st$by_verb$ci, subsampling_pval_types = st$by_verb$pval,
		exact_types = priv$default_exact_type,
		jackknife_units = if ("jackknife" %in% caps) EDI_UNIFIED_FAMILY_SCHEMA$jackknife$args$unit$values,
		rand_pval_types = c("standard", if ("type" %in% rp_formals) "Zhang"), rand_ci_types = "standard",
		rand_pval_has_alternative = "alternative" %in% rp_formals,
		has_log_rank_test = is.function(inf$compute_asymp_log_rank_two_sided_pval_for_treatment_effect), asymp_native = FALSE,
		wald_se_types = c("class_default", if ("jackknife" %in% caps) "jackknife"), wald_df_types = "class_default",
		default_procedure = if ("wald" %in% caps) "wald" else if ("exact_test" %in% caps) "exact" else if ("randomization_test" %in% caps) "randomization" else NA_character_,
		default_se_procedure = if ("wald" %in% caps) "wald" else if ("jackknife" %in% caps) "jackknife" else NA_character_,
		method_defaults = list())
}
