# v1.1.0-TODO-299, Phase 1 (unified_procedure_api.md TODO-2, §4c and §5): class support lookup,
# named predicates, edi_resolve_spec() (deterministic "auto" resolution) and edi_validate_call(), the
# only place the unified verbs check their arguments. Every check reads the family schema and the
# families' hooks (registered by R/EDI/R/unified_api_family_*.R) and the class-support table, declared
# per class in unified_api_class_support.R (Phase 4 item R1); no verb, spec or class carries its own list
# of legal values.

# ---- class support ----------------------------------------------------------------------------------

# Refs: DECISION-v1.1.0-TODO-299ad (a)
#' The class-support entry for an inference object: the declared entry for its class
#' (edi_declare_class_support(), unified_api_class_support.R), else its nearest declared ancestor's with
#' the live overlay (user and test subclasses), else NULL.
#' @keywords internal
#' @noRd
edi_unified_class_support = function(inf) {
	cls = class(inf)
	for (i in seq_along(cls)) {
		e = EDI_UNIFIED_CLASS_SUPPORT[[cls[i]]]
		if (is.null(e)) next
		if (i > 1L) e = edi_unified_subclass_support(inf, e)
		return(e)
	}
	NULL
}

# Refs: v1.1.0-TODO-299 Phase 3 follow-up
#' An unregistered subclass of a registered class (a user's or a test's subclass): its ancestor's entry,
#' with the support the subclass can change through its private gates read live from the object: the
#' capabilities (inf$capabilities(), the registry plus the live gates) and the testing types and
#' information preferences (the private gates edi_unified_live_testing_types() /
#' edi_unified_live_information() read; no public procedure method or getter is probed, Phase 4 item R1).
#' The conditional-estimand entries of the *_by_estimand lists are dropped so the live values apply; the
#' other estimands keep the ancestor's.
#' (A subclass opting in to the exact Bartlett test was refused.)
#' @keywords internal
#' @noRd
edi_unified_subclass_support = function(inf, e) {
	safe = function(expr) tryCatch(expr, error = function(err) NULL)
	caps = safe(inf$capabilities())
	if (is.character(caps)) e$capabilities = caps
	tt = edi_unified_live_testing_types(inf)
	if (!is.null(tt)) {
		e$testing_types = tt
		e$testing_types_by_estimand$conditional = NULL
	}
	ip = edi_unified_live_information(inf)
	if (!is.null(ip)) {
		e$information = ip
		e$information_by_estimand$conditional = NULL
	}
	e
}

#' The testing types an object's private gates offer (the value the 1.0.x get_supported_testing_types()
#' returned: the likelihood tier's Bartlett-aware list, else the Wald tier's), or NULL without either gate.
#' @keywords internal
#' @noRd
edi_unified_live_testing_types = function(inf) {
	priv = inf$.__enclos_env__$private
	f = priv$get_supported_testing_types_with_bartlett
	if (!is.function(f)) f = priv$get_supported_testing_types_impl
	if (!is.function(f)) return(NULL)
	tryCatch(f(), error = function(e) NULL)
}

#' The information preferences an object's private gate offers (1.0.x get_supported_information_preferences(),
#' which only the likelihood tier has: classes that carry the gate from a component without that tier
#' offered none), or NULL.
#' @keywords internal
#' @noRd
edi_unified_live_information = function(inf) {
	priv = inf$.__enclos_env__$private
	if (!is.function(priv$get_supported_testing_types_with_bartlett)) return(NULL)
	f = priv$get_supported_information_preferences_impl
	if (!is.function(f)) return(NULL)
	tryCatch(f(), error = function(e) NULL)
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
		# DECISION-v1.1.0-TODO-299ac (1): whether the object offers a capability on its own design, read live
		# (edi_unified_has_capability(), the same answer as the verb's capability gate). Value subsets of a
		# design-gated capability (the nonparametric bootstrap's weights and types) come from here, not from
		# the static table's capabilities, which hold only the designs the table was harvested on.
		has_cap = function(cp) edi_unified_has_capability(inf, cp, estimand),
		testing_types = support$testing_types_by_estimand[[estimand]] %||% support$testing_types,
		info_vals = if (length(information)) unique(sub("^auto$", "adaptive", information)) else "not_applicable")
	edi_unified_family_hook(spec$family, "supported_values")(arg, ctx)
}

# ---- named predicates (§4c) -------------------------------------------------------------------------
# Support that depends on the object or its data, registered once and evaluated by the validator.
# Phase 1 evaluates today's own private gate where one exists, so the predicate cannot disagree with
# the method it guards; Phase 2 moves the rule itself here.

# ---- seeds -------------------------------------------------------------------------------------------

# Refs: DECISION-v1.1.0-TODO-299ag, DECISION-v1.1.0-TODO-328 (unified_procedure_api.md §5)
#' seed = "auto": the object's seed (set_seed() / the constructor's seed), else the design's seed, else one
#' integer drawn from the session RNG once per DESIGN and stored on the design's private
#' `unified_session_seed`, so every Inference object on that design resolves the same seed (and shares its
#' cached randomization draws). With either seed set, resolving it leaves the session RNG untouched.
#' An object with no design environment (not expected) falls back to one draw stored on the object.
#' @keywords internal
#' @noRd
edi_unified_object_seed = function(private) {
	if (!is.null(private$seed)) return(as.integer(private$seed)[1L])
	des_priv = private$des_obj_priv_int
	des_seed = des_priv$seed
	if (!is.null(des_seed) && length(des_seed) >= 1L && !is.na(des_seed[1L])) return(as.integer(des_seed)[1L])
	if (is.environment(des_priv) && edi_design_can_store_session_seed(des_priv)) {
		if (is.null(des_priv$unified_session_seed)) des_priv$unified_session_seed = sample.int(.Machine$integer.max, 1L)
		return(des_priv$unified_session_seed)
	}
	if (is.null(private$unified_seed)) private$unified_seed = sample.int(.Machine$integer.max, 1L)
	private$unified_seed
}

#' Whether a design's private environment can hold the shared session seed: the field is declared on
#' Design, but a design saved before it existed, in a subclass whose private environment is locked, has
#' no binding and cannot gain one.
#' @keywords internal
#' @noRd
edi_design_can_store_session_seed = function(des_priv) {
	exists("unified_session_seed", envir = des_priv, inherits = FALSE) || !environmentIsLocked(des_priv)
}

#' The design's stored session seed for `seed = "auto"` (NULL when none has been drawn), read without drawing.
#' @keywords internal
#' @noRd
edi_unified_design_session_seed = function(private) {
	des_priv = private$des_obj_priv_int
	if (!is.environment(des_priv)) return(NULL)
	get0("unified_session_seed", envir = des_priv, inherits = FALSE)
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
edi_resolve_spec = function(inf, spec, verb, support = edi_unified_class_support(inf), estimand = "conditional",
		call_info = list()) {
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
		# the call's verb-level arguments a resolution may read (delta, alternative, estimate_type; empty when the
		# caller resolves a spec outside a verb call)
		call = call_info,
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
	attr(spec, "procedure_key") = res$method
	# resolved values that are not spec arguments (the randomization families' estimand-derived shift)
	for (nm in names(res$attrs)) attr(spec, nm) = res$attrs[[nm]]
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

#' Whether the object offers one capability: the registry's effective capabilities for the class on this
#' design (cached per class), refined by that capability's own live gate only
#' (EDI_INFERENCE_LIVE_CAPABILITY_GATES). The same answer as inf$capabilities(), without evaluating every
#' live gate (which installs lazy components). Which families an estimand supports is the class's
#' families_by_estimand (edi_estimand_supports_family(), Phase 4 item R2), checked by edi_validate_call();
#' `estimand` is kept for callers that pass it.
#' @keywords internal
#' @noRd
edi_unified_has_capability = function(inf, cap, estimand = "conditional") {
	private = inf$.__enclos_env__$private
	name = NULL
	for (cl in class(inf)) if (exists(cl, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)) { name = cl; break }
	gate = EDI_INFERENCE_LIVE_CAPABILITY_GATES[[cap]]
	if (!is.null(gate)) {
		gate_fn = tryCatch(private[[gate]], error = function(e) NULL)
		# A capability the registry excludes is never offered, whatever its live gate says (owner ruling
		# 2026-12-03, as get_effective_capabilities() / inf$capabilities(); v1.1.0-TODO-299 Phase 4 gate: e.g.
		# the Bayesian bootstrap of InferenceSurvivalDepCensTransformRegr).
		if (is.function(gate_fn)) return(isTRUE(tryCatch(gate_fn(), error = function(e) FALSE)) &&
			!(!is.null(name) && cap %in% (get_inference_class_metadata(name)$excluded_capabilities %||% character())))
	}
	# The design-level effective capabilities do not change for an object (its design is fixed), so
	# they are computed once per object.
	caps = private$unified_static_caps
	if (is.null(caps)) {
		caps = if (is.null(name)) tryCatch(inf$capabilities(), error = function(e) character()) else get_effective_capabilities(name, private$des_obj)
		private$unified_static_caps = caps
	}
	cap %in% caps
}

# ---- the validator (§4c) ----------------------------------------------------------------------------

edi_unified_refuse = function(inf, family, verb, arg, value, supported, reason) {
	cls = class(inf)[1L]
	# A refused value that is a procedure the class (or its design) declares a reason for: that reason, with
	# this generic one kept as `registry_reason` (the Bayesian bootstrap, a Bartlett-corrected test, BCa).
	if (identical(family, "bootstrap") && identical(arg, "weights") && identical(value, "bayesian") &&
			!is.null(edi_unified_specific_refusal(inf, "bayesian_bootstrap"))) {
		edi_unified_raise_capability(inf, "bayesian_bootstrap", registry_reason = reason)
	}
	if (identical(family, "bootstrap") && identical(arg, "type") && identical(value, "bca") &&
			!is.null(edi_unified_specific_refusal(inf, "bca_bootstrap"))) {
		edi_unified_raise_capability(inf, "bca_bootstrap", registry_reason = reason)
	}
	if (identical(family, "asymp") && identical(arg, "test") && is.character(value) &&
			value %in% c("lik_ratio_bartlett", EDI_UNIFIED_ASYMP_TEST_ARG$bartlett_testing_types)) {
		edi_unified_raise_bartlett(inf, value, reason)
	}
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

# Refs: v1.1.0-TODO-299 Phase 3 follow-up
#' The class's (or its design's) own reason for not offering a capability, as the 1.0.x method gave it:
#' the registry's per-class reason
#' (EDI_INFERENCE_UNSUPPORTED_PROCEDURE_REASONS, by class lineage); else a sequential design's class
#' restriction ("design_restriction", the 1.0.x stub's message); else a design without a randomization draw
#' or replay mechanism (the 1.0.x assert_design_supports_*() reason and message). NULL when there is none.
#' @keywords internal
#' @noRd
edi_unified_specific_refusal = function(inf, cap, method = NULL, estimand = "conditional") {
	cls = class(inf)[1L]
	# The randomization CIs under an estimand that is not randomization-testable (the estimand registry's
	# flag: the marginal estimands), and the RMST randomization-bootstrap CI: the 1.0.x refusals, with their
	# own condition classes (edi_rand_ci_estimand_scale_mismatch_refused,
	# edi_rand_bootstrap_ci_scale_mismatch_refused).
	if (cap %in% c("randomization_ci", "randomization_bootstrap_ci") && !isTRUE(edi_estimand_info(edi_estimand_name_of(estimand))$randomization_testable)) {
		ci_name = if (identical(cap, "randomization_ci")) "Randomization confidence intervals" else "Randomization-bootstrap confidence intervals"
		return(list(condition = structure(
			class = c("edi_rand_ci_estimand_scale_mismatch_refused", "edi_unsupported_procedure_error", "edi_unsupported_procedure", "error", "condition"),
			list(call = NULL, reason = "rand_ci_estimand_scale_mismatch", procedure = cap, inference_class = cls, message = paste0(
				ci_name, " are not supported for ", cls, " under estimand = \"", estimand,
				"\": the interval inverts a sharp-null shift on the response-transformation scale ",
				"(logit for proportion, log for count), so its bounds are not on the scale of the marginal estimand. ",
				"Use edi_wald() or edi_bootstrap(), or estimand = \"conditional\". The randomization and ",
				"randomization-bootstrap p-values at delta = 0 remain available.")))))
	}
	if (identical(cap, "randomization_bootstrap_ci") && any(class(inf) %in% EDI_RAND_BOOTSTRAP_CI_SCALE_MISMATCH_CLASSES)) {
		cond = tryCatch(inference_stop_rand_bootstrap_ci_scale_mismatch(cls), error = function(e) e)
		cond$reason = "rand_bootstrap_ci_scale_mismatch"; cond$procedure = cap; cond$inference_class = cls
		return(list(condition = cond))
	}
	# v1.1.0-TODO-299 Phase 4 review: the incidence refusal of the bootstrap-randomization interval, with the reason
	# and message the implementation raises (inference_response_type_excluded_capabilities() drops the capability).
	if (identical(cap, "randomization_bootstrap_ci") &&
			identical(tryCatch(inf$.__enclos_env__$private$des_obj_priv_int$response_type, error = function(e) NULL), "incidence")) {
		return(list(reason = "randomization_bootstrap_ci_incidence_not_supported", why = "a 0/1 response cannot be shifted to invert the test"))
	}
	for (cl in class(inf)) {
		entry = EDI_INFERENCE_UNSUPPORTED_PROCEDURE_REASONS[[cl]][[cap]]
		if (!is.null(entry)) return(list(reason = entry$reason, why = entry$why))
	}
	if (identical(cap, "bca_bootstrap")) return(NULL)
	des = tryCatch(inf$.__enclos_env__$private$des_obj, error = function(e) NULL)
	if (is.null(des)) return(NULL)
	if (cap %in% get_design_class_excluded_inference_capabilities(des)) {
		m = method %||% switch(cap, randomization_bootstrap = , randomization_bootstrap_ci = "rand_bootstrap:ci",
			"bootstrap:ci")
		return(list(reason = "design_restriction", message = inference_design_restriction_message(edi_procedure_label(m), des)))
	}
	if (cap %in% get_design_mechanism_excluded_inference_capabilities(des)) {
		draw = cap %in% c("randomization_test", "randomization_ci")
		fam = if (draw) "Randomization inference" else "Bootstrap randomization inference"
		return(list(reason = if (draw) "design_has_no_randomization_draw" else "design_has_no_resampling_replay",
			message = paste0(fam, " is not available for this design (no randomization mechanism to ",
				if (draw) "draw a fresh assignment from" else "replay against resampled data",
				"). Use asymptotic inference, plain nonparametric/Bayesian bootstrap, or a concrete design subclass with a randomization mechanism.")))
	}
	NULL
}

#' Refuse a capability the object does not offer: edi_unsupported_procedure_error with the class's or
#' design's specific reason when there is one (edi_unified_specific_refusal()), else the registry's
#' generic "<capability>_not_supported". The generic reason is kept in the condition's `registry_reason`
#' field and named in the message, so callers that match either keep working.
#' @keywords internal
#' @noRd
edi_unified_raise_capability = function(inf, cap, method = NULL, registry_reason = paste0(cap, "_not_supported"),
                                        estimand = "conditional") {
	sp = edi_unified_specific_refusal(inf, cap, method, estimand)
	err = tryCatch({
		if (is.null(sp)) edi_unified_raise(inf, cap, registry_reason)
		else if (!is.null(sp$condition)) stop(sp$condition)
		else if (!is.null(sp$message)) edi_raise_unsupported_procedure_message(inf, cap, sp$reason, sp$message)
		else edi_unified_raise(inf, cap, sp$reason, why = sp$why)
	}, edi_unsupported_procedure_error = function(e) e)
	edi_unified_stop_with_registry_reason(err, registry_reason)
}

edi_unified_stop_with_registry_reason = function(err, registry_reason) {
	err$registry_reason = registry_reason
	if (!identical(err$reason, registry_reason)) {
		msg = conditionMessage(err)
		err$message = if (grepl("\\)$", msg)) sub("\\)$", paste0("; registry reason \"", registry_reason, "\")"), msg)
			else paste0(msg, " (unsupported procedure, reason \"", err$reason, "\"; registry reason \"", registry_reason, "\")")
	}
	stop(err)
}

#' A Bartlett-corrected likelihood-ratio test the class does not implement: the 1.0.x refusal
#' (edi_unsupported_procedure_error, also edi_bartlett_unsupported, with its reason) when the class's own
#' gate says it has no such factor; else the registry's generic refusal.
#' @keywords internal
#' @noRd
edi_unified_raise_bartlett = function(inf, test, registry_reason) {
	private = inf$.__enclos_env__$private
	has_factor = function(gate) isTRUE(tryCatch(private[[gate]](), error = function(e) TRUE))
	if (identical(test, "lik_ratio_bartlett")) {
		# The "smart" Bartlett test: the 1.0.x refusal when the class has neither factor.
		if (has_factor("supports_bartlett_likelihood_ratio_exact") || has_factor("supports_bartlett_likelihood_ratio_approx")) return(invisible(NULL))
		msg = tryCatch(edi_stop_bartlett_unsupported(inf), error = function(e) conditionMessage(e))
		err = structure(class = c("edi_unsupported_procedure_error", "edi_unsupported_procedure", "edi_bartlett_unsupported", "error", "condition"),
			list(message = paste0(msg, " (unsupported procedure, reason \"bartlett_not_supported\")"), call = NULL,
				reason = "bartlett_not_supported", procedure = test, testing_type = test, inference_class = class(inf)[1L]))
		edi_unified_stop_with_registry_reason(err, registry_reason)
	}
	gate = switch(test, lik_ratio_bartlett_exact = "supports_bartlett_likelihood_ratio_exact",
		lik_ratio_bartlett_approx = "supports_bartlett_likelihood_ratio_approx", NULL)
	no_factor = !is.null(gate) && !has_factor(gate)
	if (!no_factor) return(invisible(NULL))
	err = tryCatch(edi_bartlett_unsupported_na(inf, private, test), edi_unsupported_procedure_error = function(e) e)
	edi_unified_stop_with_registry_reason(err, registry_reason)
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
		# DECISION-v1.1.0-TODO-299ad (d): the jackknife bias correction on a class with a declared jackknife
		# reason is refused as that procedure, with the class's reason (edi_unsupported_procedure_error), and
		# keeps edi_estimate_type_not_supported as an additional class.
		if (identical(et, "jackknife_bc")) {
			jk = edi_unified_specific_refusal(inf, "jackknife")
			if (!is.null(jk) && !is.null(jk$reason) && is.null(jk$condition)) {
				err = tryCatch(edi_unified_raise(inf, "jackknife", jk$reason, why = jk$why,
					label = "the jackknife bias correction (estimate_type = \"jackknife_bc\")"),
					edi_unsupported_procedure_error = function(e) e)
				class(err) = c("edi_unsupported_procedure_error", "edi_unsupported_procedure", "edi_estimate_type_not_supported", "error", "condition")
				err$estimate_type = et
				err$registry_reason = "estimate_type_not_supported"
				stop(err)
			}
		}
		stop(edi_estimate_type_condition(inf, "edi_estimate_type_not_supported",
			sprintf("%s does not support estimate_type = \"%s\"; the class registry lists: %s.", cls, et,
				paste0("\"", support$estimate_types %||% "raw", "\"", collapse = ", ")), et))
	}
	out$estimate_type = et
	# estimand (Phase 4 item R2): an edi_estimand() spec or its string shorthand, resolved against the
	# estimand registry ("auto" = the class's default_estimand) and the class's estimands
	es = edi_resolve_estimand(inf, support, args$estimand %||% "auto", where)
	out$estimand = es$estimand
	out$estimand_spec = es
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
	spec = edi_resolve_spec(inf, spec, verb, support, out$estimand,
		# alpha: DECISION-v1.1.0-TODO-299g sizes an interval's draws by its tails (bootstrap B, the exact test's cost guard)
		call_info = list(delta = out$delta %||% 0, alternative = out$alternative %||% "two.sided", estimate_type = et, alpha = out$alpha))
	edi_unified_family_hook(family, "post_validate")(inf, spec, verb, support)
	mode = edi_unified_spec_mode(spec)
	cap = edi_unified_family_capability(family, verb, mode, spec)
	has_cap = function(cp) edi_unified_has_capability(inf, cp, out$estimand)
	if (!is.na(cap) && !has_cap(cap)) {
		edi_unified_raise_capability(inf, cap, attr(spec, "procedure_key", exact = TRUE), estimand = out$estimand)
	}
	# Phase 4 item R2: the families the call's estimand supports (the class's families_by_estimand; e.g. no
	# shift-inverting randomization interval for a marginal estimand), refused with the capability's reason
	# (the 1.0.x edi_rand_ci_estimand_scale_mismatch_refused condition for the randomization intervals).
	if (!edi_estimand_supports_family(support, out$estimand, family, verb)) {
		if (!is.na(cap)) edi_unified_raise_capability(inf, cap, attr(spec, "procedure_key", exact = TRUE), estimand = out$estimand)
		edi_unified_refuse(inf, family, verb, NULL, NULL, NULL, paste0(family, "_not_for_estimand_", out$estimand))
	}
	# every choice argument against the class-support subset
	for (nm in names(spec$args)) {
		val = spec$args[[nm]]
		if (inherits(val, "edi_spec")) {
			if (!has_cap("jackknife")) edi_unified_raise_capability(inf, "jackknife")
			sv = edi_unified_supported_values(inf, support, val, "unit", "se")
			if (!(val$args$unit %in% sv)) edi_unified_refuse(inf, "jackknife", verb, "unit", val$args$unit, sv, "jackknife_unit_not_supported")
			# v1.1.0-TODO-299 Phase 4 review: the nested spec's own named predicates (the unit's design requirement)
			edi_unified_check_value_predicates(inf, val$family, verb, val, support, out$estimand)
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
	edi_unified_check_value_predicates(inf, family, verb, spec, support, out$estimand)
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
	# The spec's arguments against the verb's (r or B too small for alpha) after every refusal, so a procedure the
	# object does not offer is refused as such rather than for its draw count.
	edi_unified_family_hook(family, "check_verb_args")(inf, spec, verb, out, where)
	out$spec = spec
	if (identical(verb, "pval")) out = edi_unified_check_delta(inf, support, out)
	out
}

#' The family's named predicates (§4c) on a resolved spec: a value the object's design or data cannot support is
#' refused. A predicate may carry its own `reason(inf, value)` and `why(inf, value)` (naming the requirement, e.g.
#' the jackknife unit's design); else the refusal is the generic "<predicate>_not_met" listing the other values.
#' @keywords internal
#' @noRd
edi_unified_check_value_predicates = function(inf, family, verb, spec, support, estimand) {
	for (vp in edi_unified_family_hook(family, "value_predicates")) {
		val = spec$args[[vp$arg]]
		if (!(is.character(val) && length(val) == 1L && val %in% vp$values)) next
		pred = get(vp$requires, envir = EDI_UNIFIED_PREDICATES, inherits = FALSE)
		if (isTRUE(pred$fn(inf, val))) next
		if (is.function(pred$why)) {
			reason = if (is.function(pred$reason)) pred$reason(inf, val) else paste0(vp$requires, "_not_met")
			edi_unified_raise(inf, family, reason, why = pred$why(inf, val),
				label = paste0("this ", EDI_UNIFIED_FAMILY_SCHEMA[[family]]$label %||% family, " procedure"))
		}
		edi_unified_refuse(inf, family, verb, vp$arg, val, setdiff(edi_unified_supported_values(inf, support, spec, vp$arg, verb, estimand), vp$values),
			paste0(vp$requires, "_not_met"))
	}
	invisible(NULL)
}

# Refs: DECISION-v1.1.0-TODO-299l
#' delta: an additive shift of the sharp null on the real line, null 0.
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
	# v1.1.0-TODO-299 (Phase 3 residue): a class whose Wald-type test has no shifted-null version
	# (EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED: the sign test, Gehan-Wilcoxon) refuses a nonzero delta under
	# edi_wald() too, as its 1.0.x compute_asymp_two_sided_pval() did (compute_wald_*() never checked).
	if (identical(out$spec$family, "wald")) edi_stop_nonzero_delta_unsupported(inf, "wald", out$delta %||% 0, exempt = TRUE)
	# The no-effect value is the default null of the old methods whose delta defaults to NULL (resolved
	# by default_null_value()); methods whose delta defaults to 0 already take a real-line shift.
	method = attr(out$spec, "procedure_key", exact = TRUE)
	d = if (is.null(method)) NULL else support$method_defaults[[method]]
	takes_null = is.null(method) || ("delta" %in% names(d) && is.null(d[["delta"]]))
	out$old_delta = (out$delta %||% 0) + if (takes_null) (support$no_effect_by_estimand[[es]] %||% 0) else 0
	out
}

# Refs: DECISION-v1.1.0-TODO-5a addendum; DECISION-v1.1.0-TODO-5e
#' The registry's estimate-type rules per family: the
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

#' Fallback class support for a class with no declared ancestor at all (a user's class built on the
#' abstract bases; user and test subclasses of a declared class find their ancestor first): the object's
#' capabilities, vocabularies and private choice lists read live, and for what a declaration states
#' about a class's procedures (Zhang randomization dispatch, one-sided randomization p-values, a native
#' log-rank or asymptotic test) the base behaviour, EDI_UNIFIED_LIVE_SUPPORT_DEFAULTS. Phase 4 item R1: no
#' public procedure method or its formals is probed (the 1.0.x fallback read compute_rand_two_sided_pval()'s
#' formals and whether compute_asymp_log_rank_*() existed).
#' @keywords internal
#' @noRd
edi_unified_live_support = function(inf) {
	safe = function(expr) tryCatch(expr, error = function(e) NULL)
	caps = safe(inf$capabilities()) %||% character()
	priv = inf$.__enclos_env__$private
	bt = EDI_UNIFIED_FAMILY_SCHEMA$bootstrap$args$type
	st = EDI_UNIFIED_FAMILY_SCHEMA$subsampling$args$type
	d = EDI_UNIFIED_LIVE_SUPPORT_DEFAULTS
	# Phase 4 item R2: the estimands the object offers, each one registered in the estimand registry
	estimands = unique(c("conditional", safe(inf$get_supported_estimands())))
	estimands = estimands[vapply(estimands, function(e) !is.null(edi_estimand_info(e)), logical(1))]
	c(list(
		capabilities = caps,
		estimate_types = safe(inf$get_supported_estimate_types()) %||% "raw",
		estimands = estimands,
		default_estimand = "conditional",
		families_by_estimand = edi_estimand_families(estimands),
		testing_types = edi_unified_live_testing_types(inf),
		information = edi_unified_live_information(inf),
		bootstrap_ci_types = priv$bootstrap_ci_types, bootstrap_pval_types = priv$bootstrap_pval_types,
		bayesian_bootstrap_ci_types = priv$bayesian_bootstrap_ci_types, bayesian_bootstrap_pval_types = priv$bayesian_bootstrap_pval_types,
		rand_bootstrap_ci_types = priv$rand_bootstrap_ci_types, rand_bootstrap_pval_types = priv$rand_bootstrap_pval_types,
		m_out_of_n_ci_types = bt$m_out_of_n_by_verb$ci, m_out_of_n_pval_types = bt$m_out_of_n_by_verb$pval,
		subsampling_ci_types = st$by_verb$ci, subsampling_pval_types = st$by_verb$pval,
		exact_types = priv$default_exact_type,
		jackknife_units = if ("jackknife" %in% caps) EDI_UNIFIED_FAMILY_SCHEMA$jackknife$args$unit$values,
		rand_pval_types = d$rand_pval_types, rand_ci_types = d$rand_ci_types,
		randomization_one_sided = d$randomization_one_sided,
		asymp_log_rank_test = d$asymp_log_rank_test, asymp_native_test = d$asymp_native_test,
		# v1.1.0-TODO-294 TODO-2: from the robust-SE registry, as the generator writes them
		wald_se_types = edi_unified_wald_registry_support(inf, caps)$wald_se_types,
		wald_df_types = edi_unified_wald_registry_support(inf, caps)$wald_df_types,
		default_procedure = if ("wald" %in% caps) "wald" else if ("exact_test" %in% caps) "exact" else if ("randomization_test" %in% caps) "randomization" else NA_character_,
		default_se_procedure = if ("wald" %in% caps) "wald" else if ("jackknife" %in% caps) "jackknife" else NA_character_,
		method_defaults = list()), edi_estimand_support_fields(class(inf), estimands))
}

# ---- the public registry accessor (DECISION-v1.1.0-TODO-299ai (b)) ------------------------------------

# Refs: DECISION-v1.1.0-TODO-299ad (a)
#' inf$get_supported_values(family, arg, verb, ...): the values of one choice argument of a procedure spec that
#' this object accepts for `verb`, exactly as the validator decides: each schema value is put in the family's
#' spec (with the other spec arguments given in `...`, else their defaults, and an explicit seed so nothing is
#' drawn) and kept when edi_validate_call() accepts it. The class support comes from the registry (an
#' unregistered subclass through its nearest registered ancestor with the live capability overlay)
#' and the object-dependent predicates are evaluated on the object (§4c), as in a
#' verb call. Replaces the removed get_supported_*() getters.
#' @keywords internal
#' @noRd
edi_unified_get_supported_values = function(inf, family, arg, verb = NULL, ...) {
	where = paste0(class(inf)[1L], "$get_supported_values()")
	families = sort(ls(EDI_UNIFIED_FAMILY_SCHEMA))
	if (!is.character(family) || length(family) != 1L || !(family %in% families)) {
		stop(edi_invalid_argument_condition(where, "family", family, families))
	}
	sch = get(family, envir = EDI_UNIFIED_FAMILY_SCHEMA)
	choice_args = names(sch$args)[vapply(sch$args, function(a) identical(a$kind, "choice"), logical(1))]
	if (!is.character(arg) || length(arg) != 1L || !(arg %in% choice_args)) {
		stop(edi_invalid_argument_condition(where, "arg", arg, choice_args,
			sprintf("get_supported_values() lists the values of a choice argument of %s().", sch$constructor)))
	}
	a = sch$args[[arg]]
	if (is.null(verb)) verb = intersect(c("pval", "ci", "se", "estimate"), a$verbs)[1L]
	if (!is.character(verb) || length(verb) != 1L || !(verb %in% a$verbs)) {
		stop(edi_invalid_argument_condition(where, "verb", verb, a$verbs,
			sprintf("`%s` of %s() applies to these verbs.", arg, sch$constructor)))
	}
	others = list(...)
	ctor = get(sch$constructor, envir = asNamespace("EDI"))
	base = others
	if ("seed" %in% names(sch$args) && is.null(base$seed)) base$seed = 1L
	values = setdiff(a$values, a$resolved_only %||% character())
	refused = c("edi_unsupported_procedure", "edi_invalid_argument", "edi_estimand_not_supported",
		"edi_estimate_type_procedure_unsupported", "edi_estimate_type_not_supported")
	ok = vapply(values, function(v) {
		spec = tryCatch(do.call(ctor, utils::modifyList(base, stats::setNames(list(v), arg))), edi_invalid_argument = function(e) NULL)
		if (is.null(spec)) return(FALSE)
		res = tryCatch({ edi_validate_call(verb, inf, list(procedure = spec)); TRUE },
			error = function(e) if (inherits(e, refused)) FALSE else stop(e))
		isTRUE(res)
	}, logical(1))
	values[ok]
}
