# v1.1.0-TODO-299, Phase 4 item R2 (unified_procedure_api.md §3, §14 "Roadmap-audit additions"): the
# estimand registry. One package-level schema of the estimands a verb's `estimand` argument can name
# (scale, no-effect value, delta rule, display / Suite tag, randomization-testable flag, argument list),
# the per-call estimand spec edi_estimand(), one naming table keyed by (class, estimand), and the sharp-null
# shift of the randomization families taken from the resolved estimand's scale
# (DECISION-v1.1.0-TODO-299t (c)). Nothing here keeps its own list of estimand names: every check reads
# EDI_ESTIMAND_SCHEMA, and what a class supports is its class-support declaration (estimands,
# default_estimand, families_by_estimand; unified_api_class_support.R).
#
# Adding an estimand: one edi_register_estimand() call below (its arguments as edi_schema_arg() entries,
# like a procedure family's), then list it in the `estimands` (and `families_by_estimand`) of the classes
# that compute it. A parameterised estimand (a time point, an RMST horizon, a quantile level, a subgroup
# level) declares its arguments here; the resolved spec, arguments included, is in every memo key and in
# procedure_used().

# ---- scales, delta rules and the sharp-null shift -----------------------------------------------------

#' Scales an estimand can be on. "additive": a difference (or a real-line coefficient read as one);
#' "ratio": the log of a ratio (rate, risk, hazard, time); "odds": a log odds ratio; "none": a rank or
#' link-scale effect with no sharp-null shift of the response.
#' @keywords internal
#' @noRd
EDI_ESTIMAND_SCALES = c("additive", "ratio", "odds", "none")

# Refs: DECISION-v1.1.0-TODO-299t (c)
#' The randomization families' sharp-null shift for each scale: additive for
#' differences, multiplicative for ratios, logit for odds ratios. "none" has no shift.
#' @keywords internal
#' @noRd
EDI_ESTIMAND_SCALE_SHIFT = c(additive = "additive", ratio = "multiplicative", odds = "logit")

# Refs: DECISION-v1.1.0-TODO-299l
#' delta rules: "real_line_shift" (any delta; null 0 is no effect) or
#' "zero_only" (the estimate is on a natural ratio scale, so only delta = 0, no effect, is offered).
#' @keywords internal
#' @noRd
EDI_ESTIMAND_DELTA_RULES = c("real_line_shift", "zero_only")

#' Scale, no-effect value and delta rule of each conditional-estimand tag of the naming table (the tags of
#' EDI_INFERENCE_ESTIMAND_TAGS). A tag missing here (or a class with no tag) is on scale "none" with no-effect
#' value 0 and a real-line delta.
#' @keywords internal
#' @noRd
EDI_ESTIMAND_TAG_PROPERTIES = list(
	mean_difference = list(scale = "additive"),
	hodges_lehmann_shift = list(scale = "additive"),
	quantile_regression_effect = list(scale = "additive"),
	survival_median_difference = list(scale = "additive"),
	restricted_mean_survival_time_difference = list(scale = "additive"),
	log_rate_ratio_conditional = list(scale = "ratio"),
	log_rate_ratio_marginal = list(scale = "ratio"),
	log_risk_ratio = list(scale = "ratio"),
	log_hazard_ratio = list(scale = "ratio"),
	log_time_ratio = list(scale = "ratio"),
	# the raw risk ratio risk1 / risk0 (g-computation): a natural ratio scale, null 1 (DECISION-v1.1.0-TODO-299l)
	RR = list(scale = "ratio", no_effect = 1, delta = "zero_only"),
	log_odds_ratio_conditional = list(scale = "odds"),
	log_odds_ratio_marginal = list(scale = "odds"),
	log_odds_ratio_adjacent_category = list(scale = "odds"),
	log_odds_ratio_adjacent_category_conditional = list(scale = "odds"),
	log_odds_ratio_continuation_ratio = list(scale = "odds"),
	log_odds_ratio_partial_proportional = list(scale = "odds"),
	log_odds_ratio_proportional = list(scale = "odds"),
	log_odds_ratio_proportional_conditional = list(scale = "odds"),
	logit_effect_proportion_mean_conditional = list(scale = "odds"),
	probit_effect_marginal = list(scale = "none"),
	probit_effect_ordinal = list(scale = "none"),
	probit_effect_ordinal_conditional = list(scale = "none"),
	cauchit_link_effect = list(scale = "none"),
	cauchit_link_effect_conditional = list(scale = "none"),
	cloglog_link_effect = list(scale = "none"),
	cloglog_link_effect_conditional = list(scale = "none"),
	stereotype_link_effect = list(scale = "none"),
	stochastic_ordering_trend = list(scale = "none"),
	sign_test_effect = list(scale = "none"),
	mann_whitney_effect = list(scale = "none"),
	gehan_wilcoxon_statistic = list(scale = "none"),
	log_rank_martingale_difference = list(scale = "none")
)

# ---- the estimand schema ------------------------------------------------------------------------------

#' The package-level estimand schema, one entry per registered estimand (edi_register_estimand()).
#' @keywords internal
#' @noRd
EDI_ESTIMAND_SCHEMA = new.env(parent = emptyenv())

#' Register an estimand. `scale`, `no_effect`, `delta` and `tag` are fixed values, or "class" for the
#' class's own coefficient ("conditional"), whose values come from its naming-table tag
#' (EDI_ESTIMAND_TAG_PROPERTIES). `randomization_testable`: whether a randomization or bootstrap-randomization
#' confidence interval (the inversion of a sharp-null shift) has its bounds on this estimand's scale; the
#' randomization p-values at delta = 0 are offered either way. `args`: the estimand's arguments, as
#' edi_schema_arg() entries (none of today's estimands takes one).
#' @keywords internal
#' @noRd
edi_register_estimand = function(name, scale, no_effect, delta, tag, randomization_testable, args = list(),
                                 label = name, doc = "") {
	if (!is.character(name) || length(name) != 1L || !nzchar(name) || identical(name, "auto")) stop("an estimand needs a name other than \"auto\"", call. = FALSE)
	if (!(identical(scale, "class") || scale %in% EDI_ESTIMAND_SCALES)) stop("unknown estimand scale ", scale, call. = FALSE)
	if (!(identical(delta, "class") || delta %in% EDI_ESTIMAND_DELTA_RULES)) stop("unknown delta rule ", delta, call. = FALSE)
	if (!is.list(args) || (length(args) && is.null(names(args)))) stop("an estimand's args are a named list of edi_schema_arg() entries", call. = FALSE)
	assign(name, list(name = name, scale = scale, no_effect = no_effect, delta = delta, tag = tag,
		randomization_testable = isTRUE(randomization_testable), args = args, label = label, doc = doc), envir = EDI_ESTIMAND_SCHEMA)
	assign(".order", union(get0(".order", envir = EDI_ESTIMAND_SCHEMA, inherits = FALSE), name), envir = EDI_ESTIMAND_SCHEMA)
	invisible(NULL)
}

#' The registered estimands' names, in registration order.
#' @keywords internal
#' @noRd
edi_estimand_names = function() get0(".order", envir = EDI_ESTIMAND_SCHEMA, inherits = FALSE) %||% character()

#' One estimand's schema entry (NULL when not registered).
#' @keywords internal
#' @noRd
edi_estimand_info = function(name) {
	if (!is.character(name) || length(name) != 1L || is.na(name) || startsWith(name, ".")) return(NULL)
	get0(name, envir = EDI_ESTIMAND_SCHEMA, inherits = FALSE)
}

edi_register_estimand("conditional", scale = "class", no_effect = "class", delta = "class", tag = "class",
	randomization_testable = TRUE, label = "the class's treatment coefficient",
	doc = "the treatment coefficient the class reports (its compute_estimate() of 1.0.x)")
edi_register_estimand("marginal_mean_diff", scale = "additive", no_effect = 0, delta = "real_line_shift", tag = "marginal_mean_diff",
	randomization_testable = FALSE, label = "marginal mean difference",
	doc = "difference of the arms' marginal (g-computation) response means")
edi_register_estimand("marginal_ratio", scale = "ratio", no_effect = 0, delta = "real_line_shift", tag = "marginal_ratio",
	randomization_testable = FALSE, label = "marginal log mean ratio",
	doc = "log ratio of the arms' marginal (g-computation) response means")

# ---- the naming table, keyed by (class, estimand) -----------------------------------------------------

#' Per-class exceptions to the naming table's defaults: list(<class> = list(<estimand> = "<tag>")). The
#' default tag of the conditional estimand is the class's registry tag (EDI_INFERENCE_ESTIMAND_TAGS, else
#' its declared get_estimand_type()); of every other estimand, the estimand schema's tag. Empty today.
#' @keywords internal
#' @noRd
EDI_ESTIMAND_NAMING_OVERRIDES = list()

#' The naming-table tag of (class, estimand): what Suite grouping, the combined evidence and the plots call
#' the estimand a result targets. `class_names` is class(obj) or one class name (the nearest named class
#' wins). NA when the class declares no tag for its conditional estimand.
#' @keywords internal
#' @noRd
edi_estimand_name = function(class_names, estimand = "conditional") {
	estimand = edi_estimand_name_of(estimand)
	for (cl in class_names) {
		ov = EDI_ESTIMAND_NAMING_OVERRIDES[[cl]][[estimand]]
		if (!is.null(ov)) return(ov)
	}
	info = edi_estimand_info(estimand)
	if (!is.null(info) && !identical(info$tag, "class")) return(info$tag)
	for (cl in class_names) {
		if (cl %in% names(EDI_INFERENCE_ESTIMAND_TAGS)) return(EDI_INFERENCE_ESTIMAND_TAGS[[cl]])
		if (exists(cl, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)) {
			tag = tryCatch(get_inference_class_metadata(cl)$estimand, error = function(e) NULL)
			return(if (is.character(tag) && length(tag) == 1L) tag else NA_character_)
		}
	}
	NA_character_
}

#' The naming table itself: one row per declared class and estimand it supports (class, estimand, tag,
#' scale).
#' @keywords internal
#' @noRd
edi_estimand_naming_table = function(support = EDI_UNIFIED_CLASS_SUPPORT) {
	rows = lapply(names(support), function(cl) {
		es = support[[cl]]$estimands %||% "conditional"
		data.frame(class = cl, estimand = es,
			tag = vapply(es, function(e) edi_estimand_name(cl, e), character(1)),
			scale = vapply(es, function(e) edi_estimand_properties(cl, e)$scale, character(1)),
			stringsAsFactors = FALSE, row.names = NULL)
	})
	do.call(rbind, rows)
}

#' The resolved properties of (class, estimand): tag, scale, no-effect value, delta rule and the
#' randomization-testable flag, the class-dependent ones from the tag's EDI_ESTIMAND_TAG_PROPERTIES.
#' @keywords internal
#' @noRd
edi_estimand_properties = function(class_names, estimand = "conditional") {
	estimand = edi_estimand_name_of(estimand)
	info = edi_estimand_info(estimand)
	if (is.null(info)) stop("unregistered estimand ", estimand, call. = FALSE)
	tag = edi_estimand_name(class_names, estimand)
	tp = if (is.character(tag) && !is.na(tag)) EDI_ESTIMAND_TAG_PROPERTIES[[tag]] else NULL
	pick = function(field, default) if (identical(info[[field]], "class")) tp[[field]] %||% default else info[[field]]
	list(estimand = estimand, tag = tag, scale = pick("scale", "none"), no_effect = pick("no_effect", 0),
		delta = pick("delta", "real_line_shift"), randomization_testable = isTRUE(info$randomization_testable))
}

# Refs: DECISION-v1.1.0-TODO-299l
#' The class-support fields the delta rules read, derived from the estimand registry for a class
#' and its estimands (they are not declared): no_effect_by_estimand (the old methods' null on the
#' estimate's scale, which the verb's delta = 0 maps to) and delta_shift_by_estimand (whether a nonzero
#' delta is a real-line shift).
#' @keywords internal
#' @noRd
edi_estimand_support_fields = function(class_name, estimands) {
	props = lapply(estimands, function(e) edi_estimand_properties(class_name, e))
	names(props) = estimands
	list(no_effect_by_estimand = lapply(props, `[[`, "no_effect"),
		delta_shift_by_estimand = lapply(props, function(p) identical(p$delta, "real_line_shift")))
}

# ---- supported families per estimand (class declarations) --------------------------------------------

#' The procedure families of each verb (the family schema's `verbs`; checked against the registered
#' families by test-unified-api-estimand-registry-and-shift-from-estimand.R). Kept as a constant because the class declarations
#' are evaluated before the family files register their schemas.
#' @keywords internal
#' @noRd
EDI_UNIFIED_FAMILIES_BY_VERB = list(
	se = c("wald", "bootstrap", "jackknife"),
	pval = c("wald", "asymp", "param_bootstrap", "bootstrap", "subsampling", "randomization", "rand_bootstrap", "exact"),
	ci = c("wald", "asymp", "param_bootstrap", "bootstrap", "subsampling", "randomization", "rand_bootstrap", "exact"))

#' The families that invert a sharp-null shift for an interval (offered only for a randomization-testable estimand).
#' @keywords internal
#' @noRd
EDI_ESTIMAND_SHIFT_INVERSION_FAMILIES = c("randomization", "rand_bootstrap")

#' A class declaration's families_by_estimand: for each estimand, per verb, the procedure families the
#' estimand supports (generalising testing_types_by_estimand). Capability gating is separate (the class's
#' capabilities); this says which families can target the estimand at all: every family, except the
#' shift-inverting intervals for an estimand that is not randomization-testable. `exclude` removes further
#' families per estimand: list(<estimand> = list(<verb> = families)).
#' @keywords internal
#' @noRd
edi_estimand_families = function(estimands, exclude = list()) {
	out = lapply(estimands, function(e) {
		info = edi_estimand_info(e)
		if (is.null(info)) stop("unregistered estimand ", e, call. = FALSE)
		fams = EDI_UNIFIED_FAMILIES_BY_VERB
		if (!isTRUE(info$randomization_testable)) fams$ci = setdiff(fams$ci, EDI_ESTIMAND_SHIFT_INVERSION_FAMILIES)
		for (v in names(exclude[[e]])) fams[[v]] = setdiff(fams[[v]], exclude[[e]][[v]])
		fams
	})
	names(out) = estimands
	out
}

#' Whether the estimand supports a family for a verb (the class's families_by_estimand; no entry: every family).
#' @keywords internal
#' @noRd
edi_estimand_supports_family = function(support, estimand, family, verb) {
	fams = support$families_by_estimand[[estimand]][[verb]]
	is.null(fams) || family %in% fams
}

# ---- the estimand spec ---------------------------------------------------------------------------------

# Refs: DECISION-v1.1.0-TODO-299t (c)
#' Estimand specification for the unified inference verbs
#'
#' The \code{estimand} argument of \code{compute_estimate()}, \code{compute_se()}, \code{compute_pval()},
#' \code{compute_ci()} and \code{get_summary()} names the quantity a call targets. It takes an
#' \code{edi_estimand()} spec; a bare string is shorthand for \code{edi_estimand(<string>)} with every
#' argument \code{"auto"}, and \code{"auto"} is the class's default estimand (\code{"conditional"} on every
#' class today). The registered estimands are \code{"conditional"} (the treatment coefficient the class
#' reports), \code{"marginal_mean_diff"} (the difference of the arms' marginal response means) and
#' \code{"marginal_ratio"} (the log ratio of those means); a class offers the ones its registry entry lists.
#' None of them takes an argument yet; estimands that select a target from one fit (a time point, an RMST
#' horizon, a quantile level, a subgroup level) will declare theirs.
#'
#' The estimand also sets the scale of the randomization families' sharp-null shift (additive for a
#' difference, multiplicative for a ratio, logit for an odds ratio), so
#' \code{delta}, randomization p-values and interval bounds are on the estimate's scale. The resolved spec is
#' part of every result's memo key and is printed by \code{print(procedure_used(result))}.
#'
#' @param name A registered estimand name (case-insensitive).
#' @param ... The estimand's arguments, by name (none for today's estimands).
#' @return An object of class \code{edi_estimand}.
#' @examples
#' edi_estimand("conditional")
#' edi_estimand("marginal_mean_diff")
#' @export
edi_estimand = function(name, ...) {
	where = "edi_estimand()"
	nm = if (is.character(name) && length(name) == 1L && !is.na(name)) tolower(name) else name
	info = edi_estimand_info(nm)
	if (is.null(info)) edi_stop_unregistered_estimand(where, "name", name)
	args = list(...)
	if (length(args) && (is.null(names(args)) || any(!nzchar(names(args))))) {
		edi_stop_invalid_argument(where, "...", args, names(info$args), "An estimand's arguments are given by name.")
	}
	unknown = setdiff(names(args), names(info$args))
	if (length(unknown)) {
		edi_stop_invalid_argument(where, unknown[1L], args[[unknown[1L]]], names(info$args),
			sprintf("Estimand \"%s\" takes %s.", nm, if (length(info$args)) paste0("the arguments ", paste(names(info$args), collapse = ", ")) else "no arguments"))
	}
	out = list()
	for (a in names(info$args)) {
		val = if (a %in% names(args)) args[[a]] else info$args[[a]]$default
		out[a] = list(edi_schema_check_arg(info$args[[a]], val, where, a))
	}
	structure(list(estimand = nm, args = out), class = c(paste0("edi_estimand_", nm), "edi_estimand"))
}

#' The estimand name of a string, an edi_estimand() spec or a resolved one.
#' @keywords internal
#' @noRd
edi_estimand_name_of = function(x) if (inherits(x, "edi_estimand")) x$estimand else x

#' Coerce a verb's `estimand` to "auto" or an edi_estimand() spec (a bare string is edi_estimand(<string>)).
#' @keywords internal
#' @noRd
edi_as_estimand = function(x, where = "estimand") {
	if (inherits(x, "edi_estimand")) return(x)
	if (is.character(x) && length(x) == 1L && !is.na(x)) {
		if (identical(x, "auto")) return("auto")
		if (!is.null(edi_estimand_info(tolower(x)))) return(edi_estimand(x))
		edi_stop_unregistered_estimand(where, "estimand", x)
	}
	edi_stop_invalid_argument(where, "estimand", x, c("auto", edi_estimand_names(), "an edi_estimand() spec"))
}

#' An estimand name the registry does not know: edi_estimand_not_supported (plan §3: "anything else is
#' refused with the existing edi_estimand_not_supported error"), also an edi_invalid_argument.
#' @keywords internal
#' @noRd
edi_stop_unregistered_estimand = function(where, argument, value) {
	cond = edi_invalid_argument_condition(where, argument, value, edi_estimand_names(), "Not a registered estimand.")
	class(cond) = c("edi_estimand_not_supported", class(cond))
	stop(cond)
}

#' Resolve a verb's `estimand` for an object: "auto" is the class's default_estimand; every "auto" argument
#' of the spec is resolved (none of today's estimands has one); a value the class does not support raises
#' edi_estimand_not_supported with the class's list. Returns the resolved spec.
#' @keywords internal
#' @noRd
edi_resolve_estimand = function(inf, support, estimand, where) {
	cls = class(inf)[1L]
	spec = edi_as_estimand(estimand %||% "auto", where)
	supported = support$estimands %||% "conditional"
	if (identical(spec, "auto")) spec = edi_estimand(support$default_estimand %||% supported[1L])
	if (!(spec$estimand %in% supported)) {
		stop(structure(class = c("edi_estimand_not_supported", "error", "condition"), list(
			message = sprintf("%s does not support estimand = \"%s\"; the class registry lists: %s.", cls, spec$estimand,
				paste0("\"", supported, "\"", collapse = ", ")),
			call = NULL, inference_class = cls)))
	}
	info = edi_estimand_info(spec$estimand)
	for (a in names(info$args)) {
		if (is.character(spec$args[[a]]) && identical(spec$args[[a]], "auto")) {
			res = info$args[[a]]$resolve
			if (!is.function(res)) edi_stop_invalid_argument(where, a, "auto", character(), sprintf("Estimand \"%s\" has no \"auto\" rule for `%s`.", spec$estimand, a))
			spec$args[a] = list(res(inf, spec))
		}
	}
	attr(spec, "resolved") = TRUE
	spec
}

#' Memo-key material of a resolved estimand spec (its name and arguments).
#' @keywords internal
#' @noRd
edi_estimand_key = function(spec) {
	if (is.null(spec)) return(NULL)
	if (!inherits(spec, "edi_estimand")) return(list(spec, list()))
	list(spec$estimand, spec$args)
}

#' @export
format.edi_estimand = function(x, ...) {
	a = x$args
	shown = vapply(names(a), function(nm) {
		v = a[[nm]]
		paste0(nm, " = ", if (is.character(v)) paste0("\"", v, "\"") else paste(format(v), collapse = ","))
	}, character(1))
	paste0("edi_estimand(", paste(c(paste0("\"", x$estimand, "\""), shown), collapse = ", "), ")")
}

#' @export
print.edi_estimand = function(x, ...) {
	cat(format(x), "\n", sep = "")
	invisible(x)
}

# ---- the randomization families' sharp-null shift (DECISION-v1.1.0-TODO-299t (c)) ---------------------

# Refs: DECISION-v1.1.0-TODO-299ah (revised ruling 2026-12-07)
#' The response types whose randomization sharp null has no
#' shift, refused for delta != 0 p-values and the randomization / bootstrap-randomization intervals (reason
#' rand_shift_undefined_for_response_type): ordinal (levels have no additive or transformed shift). Incidence keeps its
#' 1.0.x refusals inside the implementations. delta = 0 p-values are unaffected.
#' @keywords internal
#' @noRd
EDI_ESTIMAND_SHIFT_REFUSED_RESPONSE_TYPES = c("ordinal")

# Refs: DECISION-v1.1.0-TODO-299ah (revised ruling 2026-12-07)
#' The sharp-null shift of a randomization or bootstrap-randomization call on `inf` under `estimand` (a name
#' or spec): the response type's, as released 1.0.x and
#' whatever the estimand's scale: count and survival shift additively after the log transform (multiplicative,
#' counts rounded), proportion after the logit transform, continuous (and incidence) additively
#' (edi_rand_auto_shift()); NA (refused when it would be used) on an ordinal response. Returns list(shift, derived,
#' rule): `derived` is the estimand scale's shift (informational), `rule` "response_type" or
#' "rand_shift_undefined_for_response_type".
#' @keywords internal
#' @noRd
edi_estimand_rand_shift = function(inf, estimand = "conditional", response_type = NULL) {
	response_type = response_type %||% inf$.__enclos_env__$private$des_obj_priv_int$response_type
	props = edi_estimand_properties(class(inf), estimand)
	edi_estimand_rand_shift_for(response_type, props$scale)
}

#' edi_estimand_rand_shift() from a response type and an estimand scale.
#' @keywords internal
#' @noRd
edi_estimand_rand_shift_for = function(response_type, scale) {
	derived = if (scale %in% names(EDI_ESTIMAND_SCALE_SHIFT)) unname(EDI_ESTIMAND_SCALE_SHIFT[[scale]]) else NA_character_
	if ((response_type %||% "") %in% EDI_ESTIMAND_SHIFT_REFUSED_RESPONSE_TYPES) {
		return(list(shift = NA_character_, derived = derived, rule = "rand_shift_undefined_for_response_type"))
	}
	list(shift = edi_rand_auto_shift(response_type), derived = derived, rule = "response_type")
}

# The domain of a non-additive shift, moved here from the randomization family (DECISION-v1.1.0-TODO-299t (c)):
# a named predicate (§4c) the randomization families evaluate on the shift their estimand resolves to.
assign("rand_shift_domain", list(
	doc = "the estimand's shift: \"multiplicative\" needs positive responses (zeros allowed for counts); \"logit\" needs responses in [0, 1]; neither on an incidence design that uses the Zhang test (additive only)",
	fn = function(inf, value) {
		if (!(value %in% c("multiplicative", "logit"))) return(TRUE)
		priv = inf$.__enclos_env__$private
		if (is.function(priv$should_use_zhang_incidence_randomization) &&
				isTRUE(tryCatch(priv$should_use_zhang_incidence_randomization(), error = function(e) FALSE))) return(FALSE)
		y = as.numeric(priv$y)
		y = y[!is.na(y)]
		if (identical(value, "multiplicative")) {
			if (identical(priv$des_obj_priv_int$response_type, "count")) all(y >= 0) else all(y > 0)
		} else all(y >= 0 & y <= 1)
	}), envir = EDI_UNIFIED_PREDICATES)
