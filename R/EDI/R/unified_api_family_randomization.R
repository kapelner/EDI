# v1.1.0-TODO-299 Phase 2 family file (c): randomization and bootstrap-randomization. Owned by the
# randomization family agent (R/dev_tests/unified_api_golden/PHASE2_FILE_OWNERSHIP.md). Registers
# schema entries, constructors and hooks with edi_register_unified_family().

# DECISION-v1.1.0-TODO-299t (c) (Phase 4 item R2): neither spec takes a `shift` (1.0.x transform_responses).
# The sharp-null shift is the response type's, as released 1.0.x (edi_estimand_rand_shift(), unified_api_estimand.R;
# DECISION-v1.1.0-TODO-299ah revised ruling): count and survival additively after the log transform, proportion after
# the logit transform, continuous additively; refused (delta != 0 and the intervals) on ordinal responses. The
# resolved shift rides on the resolved spec as its "rand_shift" attribute. The verb's delta is a real-line
# shift on that scale, null 0 (DECISION-v1.1.0-TODO-299l): a difference, a log ratio or a log odds ratio.
# The shift's domain is the estimand registry's named predicate rand_shift_domain.

# edi_randomization(type = ): "standard" is 1.0.x type = NULL (DECISION-v1.1.0-TODO-299j).
EDI_UNIFIED_RANDOMIZATION_TYPES = c("standard", "Zhang")
# DECISION-v1.1.0-TODO-299o (owner 2026-12-04): what a randomization CI returns when its search cannot
# bracket the interval (1.0.x ci_search_control$fallback). "fallback" (the default, 1.0.x) returns the
# Wald / asymptotic interval and the result's procedure_used() names that procedure; "na" an NA
# interval; "error" a classed edi_rand_ci_search_failed error.
EDI_UNIFIED_RANDOMIZATION_ON_SEARCH_FAILURE = c("fallback", "na", "error")

# ---- the draws a randomization-family result used ---------------------------------------------------
# Task 5 of Phase 2 (c): a result carries the draws its own computation used, captured from that
# computation (never computed first), so resampled_draws() needs no reference to the inference object.
# The old p-value code reports its reference draws and observed statistic through
# edi_rand_draws_sink_record() (compute_two_sided_randomization_pval_from_t0s(), the studentized BRT
# p-value) and the CIs their delta = 0 draws through edi_rand_draws_sink_record_ci(); both are no-ops
# unless a unified verb call has opened a sink. Draws are recorded only for the call's own object (the
# owner), not for the duplicates a CI search evaluates on; notes (the CI fallback) for any.

#' @keywords internal
#' @noRd
EDI_RAND_DRAWS_SINK = new.env(parent = emptyenv())

#' Open a sink for one verb call on `owner` (an object's private environment); returns the sink.
#' @keywords internal
#' @noRd
edi_rand_draws_sink_open = function(owner) {
	sink = new.env(parent = emptyenv())
	sink$owner = owner
	sink$previous = EDI_RAND_DRAWS_SINK$active
	EDI_RAND_DRAWS_SINK$active = sink
	sink
}

edi_rand_draws_sink_close = function(sink) {
	EDI_RAND_DRAWS_SINK$active = sink$previous
	sink$owner = NULL
	invisible(NULL)
}

#' Record a p-value's reference draws and observed statistic (the last call wins: the final draws).
#' @keywords internal
#' @noRd
edi_rand_draws_sink_record = function(private, t0s, t, se = NULL) {
	sink = EDI_RAND_DRAWS_SINK$active
	if (is.null(sink) || !identical(sink$owner, private)) return(invisible(NULL))
	d = as.numeric(t0s)
	if (!is.null(se)) attr(d, "se") = as.numeric(se)
	sink$t0s = d
	sink$t = as.numeric(t)[1L]
	sink$studentized = !is.null(se)
	invisible(NULL)
}

#' Record an interval's delta = 0 reference draws.
#' @keywords internal
#' @noRd
edi_rand_draws_sink_record_ci = function(private, t0s) {
	sink = EDI_RAND_DRAWS_SINK$active
	if (is.null(sink) || !identical(sink$owner, private)) return(invisible(NULL))
	sink$ci_draws = as.numeric(t0s)
	invisible(NULL)
}

# Refs: DECISION-v1.1.0-TODO-299o
#' Note that a randomization CI returned its fallback interval.
#' @keywords internal
#' @noRd
edi_rand_ci_fallback_note = function(source, alpha, reason) {
	sink = EDI_RAND_DRAWS_SINK$active
	if (is.null(sink)) return(invisible(NULL))
	sink$ci_fallback = list(source = source %||% NA_character_, alpha = alpha, reason = reason)
	invisible(NULL)
}

# ---- shared hooks -------------------------------------------------------------------------------------

#' The 1.0.x "auto" shift of this object's response type (what the old methods' transform_responses = "none" means).
#' @keywords internal
#' @noRd
edi_unified_auto_shift_for = function(inf) {
	edi_rand_auto_shift(inf$.__enclos_env__$private$des_obj_priv_int$response_type)
}

#' The sharp-null shift of a resolved randomization-family spec (its "rand_shift" attribute, set from the
#' call's estimand when the spec was resolved).
#' @keywords internal
#' @noRd
edi_unified_spec_shift = function(spec) attr(spec, "rand_shift", exact = TRUE)

# Refs: DECISION-v1.1.0-TODO-299ah
#' The call's resolved shift reaches the private implementations as the object's
#' call-scoped `rand_call_shift` (edi_unified_with_state(), read by edi_rand_call_auto_transform() wherever they
#' resolved 1.0.x transform_responses = "none"). A shift the ruling refuses (NA: ordinal)
#' refuses a nonzero delta here; at delta = 0 every shift is the identity, so delta = 0 p-values run unchanged.
#' @keywords internal
#' @noRd
edi_unified_check_rand_shift_delta = function(ctx) {
	sh = edi_unified_spec_shift(ctx$spec)
	delta = ctx$call$old_delta %||% ctx$call$delta %||% 0
	# incidence keeps its 1.0.x refusals (v1.0.6-TODO-81 / -110: the implementations' own nonzero-delta reason)
	if (identical(ctx$private$des_obj_priv_int$response_type, "incidence")) return(invisible(NULL))
	if (is.character(sh) && is.na(sh) && (identical(ctx$verb, "ci") || !isTRUE(all.equal(as.numeric(delta), 0)))) {
		edi_unified_refuse_rand_shift(ctx$self, ctx$spec$family, ctx$verb, ctx$call$estimand)
	}
	invisible(NULL)
}

#' The call state of the randomization families: the resolved shift (NULL when it is refused or absent).
#' @keywords internal
#' @noRd
edi_unified_rand_call_state = function(self, call, st) {
	sh = edi_unified_spec_shift(call$spec)
	if (is.character(sh) && !is.na(sh)) st$rand_shift = sh
	# DECISION-v1.1.0-TODO-299g: exact (every assignment) or Monte Carlo draws, for the randomization family only
	en = call$spec$args$enumeration
	if (identical(call$spec$family, "randomization") && is.character(en)) st$rand_enumeration = identical(en, "exact")
	st
}

# Refs: DECISION-v1.1.0-TODO-299ah
#' The refusal of a randomization interval, or a delta != 0 randomization p-value,
#' whose sharp null has no shift on the estimand's scale.
#' @keywords internal
#' @noRd
edi_unified_refuse_rand_shift = function(inf, family, verb, estimand = "conditional") {
	rt = inf$.__enclos_env__$private$des_obj_priv_int$response_type
	edi_unified_raise(inf, family, "rand_shift_undefined_for_response_type",
		# DECISION-v1.1.0-TODO-299ah
		why = sprintf("an %s response has no sharp-null shift (its levels cannot be shifted); %s",
			rt,
			if (identical(verb, "ci")) "its randomization intervals are not offered" else "only delta = 0 is tested"),
		label = if (identical(verb, "ci")) "a randomization interval" else "a nonzero delta")
}

# Refs: DECISION-v1.1.0-TODO-299t (c); DECISION-v1.1.0-TODO-299as (amended 2026-12-15): the removed `shift` /
# 1.0.x `transform_responses` are no longer special-cased.
#' Any argument given in a randomization spec's `...` is an unknown argument (edi_invalid_argument), as for
#' every spec.
#' @keywords internal
#' @noRd
edi_stop_removed_spec_arguments = function(where, dots) {
	if (!length(dots)) return(invisible(NULL))
	nm = names(dots) %||% rep("", length(dots))
	bad = if (any(!nzchar(nm))) "an unnamed argument" else nm[1L]
	stop(edi_invalid_argument_condition(where, bad, dots[[1L]], character(), sprintf("%s has no argument %s.", where, bad)))
}

# Refs: DECISION-v1.1.0-TODO-299t (c)
#' Resolve the call's sharp-null shift from its estimand: the resolve hooks
#' return it as the spec's "rand_shift" attribute.
#' @keywords internal
#' @noRd
edi_unified_resolve_rand_shift = function(ctx) {
	edi_estimand_rand_shift(ctx$inf, ctx$estimand %||% "conditional")$shift
}

#' The estimand's shift must suit the response (the estimand registry's named predicate rand_shift_domain):
#' refused before any draw otherwise.
#' @keywords internal
#' @noRd
edi_unified_check_rand_shift_domain = function(inf, spec, verb) {
	sh = edi_unified_spec_shift(spec)
	if (!is.character(sh) || is.na(sh) || identical(sh, "additive")) return(invisible(NULL))
	pred = get("rand_shift_domain", envir = EDI_UNIFIED_PREDICATES, inherits = FALSE)
	if (isTRUE(pred$fn(inf, sh))) return(invisible(NULL))
	edi_unified_raise(inf, spec$family, "rand_shift_domain_not_met",
		why = sprintf("%s for compute_%s(): the estimand's sharp-null shift is %s, and %s", format(spec), verb, sh, pred$doc),
		label = paste0("this ", EDI_UNIFIED_FAMILY_SCHEMA[[spec$family]]$label %||% spec$family, " procedure"))
}

#' The transform for an approximate_*_distribution draw plan (lazy draws only): "none" is additive there.
#' @keywords internal
#' @noRd
edi_unified_shift_draws_arg = function(shift, delta) {
	if (!is.character(shift) || is.na(shift) || isTRUE(all.equal(as.numeric(delta %||% 0), 0)) || identical(shift, "additive")) return(NULL)
	unname(EDI_RAND_SHIFT_TRANSFORM[[shift]])
}

# Refs: DECISION-v1.1.0-TODO-299o; v1.1.0-TODO-299
#' The fallback procedure as a spec: edi_wald(), or the asymptotic test of
#' the call's context (edi_call_testing_type()), resolved on the object when the registry allows.
#' @keywords internal
#' @noRd
edi_unified_rand_ci_fallback_spec = function(ctx, note) {
	inf = ctx$self
	spec = if (identical(note$source, "asymptotic")) {
		tt = edi_unified_current_switch(inf, inf$.__enclos_env__$private, "testing_type")
		if (is.character(tt) && tt %in% EDI_UNIFIED_FAMILY_SCHEMA$asymp$args$test$values) edi_asymp(test = tt) else edi_asymp()
	} else edi_wald()
	resolved = tryCatch(edi_resolve_spec(inf, spec, "ci", ctx$support, ctx$call$estimand %||% "conditional"), error = function(e) spec)
	attr(resolved, "fallback_for") = ctx$spec
	attr(resolved, "fallback_alpha") = note$alpha
	resolved
}

#' Dispatch for both families: run the old method with a draws sink open on the call's object, and
#' return the value with the draws, statistic and diagnostics the computation produced.
#' @keywords internal
#' @noRd
edi_unified_rand_family_dispatch = function(ctx, draws_after = NULL) {
	sink = edi_rand_draws_sink_open(ctx$private)
	on.exit(edi_rand_draws_sink_close(sink), add = TRUE)
	value = ctx$old()
	out = list(value = value, diagnostics = list())
	stat_name = if (identical(ctx$spec$family, "randomization") && is.character(ctx$a$statistic)) ctx$a$statistic else "estimate"
	if (identical(ctx$verb, "pval")) {
		if (!is.null(sink$t0s)) {
			out$draws = sink$t0s
			out$statistic = stats::setNames(sink$t, if (isTRUE(sink$studentized)) "studentized_pivot" else stat_name)
		} else if (identical(ctx$a$type, "Zhang")) {
			out$diagnostics$draws_note = "the Zhang exact combined test does not use randomization draws"
		}
	} else {
		d = sink$ci_draws
		if (is.null(d) && is.function(draws_after)) d = tryCatch(draws_after(), error = function(e) NULL)
		if (!is.null(d)) out$draws = d
		out$diagnostics$draws_meaning = "the delta = 0 reference draws on the interval's common draws (seed)"
		note = sink$ci_fallback
		if (!is.null(note)) {
			out$procedure_used = edi_unified_rand_ci_fallback_spec(ctx, note)
			out$diagnostics$ci_search_fallback = sprintf(paste0("the randomization CI search failed (%s), so on_search_failure = \"fallback\" ",
				"returned the %s interval at level %g instead of a randomization interval"),
				note$reason, if (identical(note$source, "asymptotic")) "asymptotic" else "Wald", 1 - note$alpha)
		}
	}
	out
}

#' The smallest r for which a two-sided randomization interval at level alpha can reject a shift: the smallest
#' attainable p-value 2 / (r + 1) must be strictly below alpha, so r = floor(2 / alpha - 1) + 1 (40 at alpha = 0.05,
#' 200 at alpha = 0.01). The 1e-8 keeps 2 / alpha - 1 = 39 from flooring to 38.
#' @keywords internal
#' @noRd
edi_randomization_ci_min_r = function(alpha) {
	as.integer(max(1, floor(2 / alpha - 1 + 1e-8) + 1))
}

edi_unified_randomization_statistic = function(inf) {
	priv = inf$.__enclos_env__$private
	is_est = tryCatch(isTRUE(priv$randomization_statistic_is_estimate()), error = function(e) TRUE)
	if (is_est) "estimate" else "class_statistic"
}

# DECISION-v1.1.0-TODO-300w (c) (owner 2026-12-11): statistic = "auto" resolves to the score statistic wherever the
# score path runs for this verb and call, and to the class's refit statistic (edi_unified_randomization_statistic())
# everywhere else. Each condition below is one the score path would refuse at run time, so the default never
# refuses where the refit statistic would not. Per verb: a class with a score p-value but no score CI (delta = 0
# hooks such as Cox; the hurdle classes, DECISION-v1.1.0-TODO-300v) gets the score p-value and the refit interval.
# Revisit after the power study (randomization_score_statistic_all_classes.md TODO-10).
edi_unified_auto_randomization_statistic = function(ctx, a) {
	if (isTRUE(edi_unified_score_statistic_by_default(ctx, a))) "score" else edi_unified_randomization_statistic(ctx$inf)
}

edi_unified_score_statistic_by_default = function(ctx, a) {
	inf = ctx$inf; priv = ctx$private; call = ctx$call %||% list()
	if (!is.function(priv$rand_score_residuals)) return(FALSE)
	# the score statistic is a "standard" randomization test of the estimate-free statistic
	if (!(is_auto_or(a$type, "standard"))) return(FALSE)
	et = call$estimate_type %||% "raw"
	if (!identical(et, "raw") && !identical(et, "auto")) return(FALSE)
	delta = as.numeric(call$delta %||% 0)
	ci = identical(ctx$verb, "ci")
	fixed_delta = ci || !isTRUE(all.equal(delta, 0))
	if (fixed_delta) {
		# a shift of the sharp null (delta != 0, or the CI) needs a hook that takes delta
		if (!rand_score_hook_takes_delta(priv)) return(FALSE)
		if (ci && class(inf)[1L] %in% EDI_RAND_SCORE_CI_REFUSED_CLASSES) return(FALSE)
		# the shifted null is the conditional estimand's only (rand_score_at_delta())
		if (!identical(ctx$estimand %||% "conditional", "conditional")) return(FALSE)
		# a proportion with exact 0 / 1 cannot be shifted (rand_score_check_shift_domain())
		if (identical(priv$des_obj_priv_int$response_type, "proportion") &&
				isTRUE(tryCatch(inference_randomization_ci_exact_zero_one_refusal("proportion", TRUE, priv$y), error = function(e) TRUE)))
			return(FALSE)
	}
	# class-specific refusals of the score hook itself (found by the DECISION-v1.1.0-TODO-300w (c) test sweep: the default
	# raised them where the refit statistic runs): the Cox and Weibull frailty hooks score right-censored data only
	# (rand_score_cox_requires_right_censoring / rand_score_frailty_requires_right_censoring). The KK quantile classes at
	# tau != 0.5 keep the refit statistic as their default; only reservoir-only designs get here, since the constructor
	# refuses that tau with matched pairs (DECISION-v1.0.7-TODO-286)
	if (isTRUE(priv$has_general_censoring) && class(inf)[1L] %in% EDI_RAND_SCORE_RIGHT_CENSORED_ONLY_CLASSES) return(FALSE)
	if (class(inf)[1L] %in% c("InferenceContinKKQuantileRegrOneLik", "InferencePropKKQuantileRegrOneLik") &&
			isTRUE(priv$has_match_structure) && !isTRUE(all.equal(as.numeric(priv$tau), 0.5))) return(FALSE)
	# a one-sided p-value: the stereotype class may score by a quadratic form, which has no sign
	if (!identical(call$alternative %||% "two.sided", "two.sided") && inherits(inf, "InferenceOrdinalStereotypeLogitRegr")) return(FALSE)
	# designs that replay their draws (rand_score_draw_matrix()): only KK21's pairs are w-free, and only at a fixed delta
	replays = priv$rand_draws_depend_on_delta
	if (is.function(replays) && isTRUE(tryCatch(replays(), error = function(e) TRUE))) {
		kk21 = inherits(priv$des_obj, "DesignSeqOneByOneKK21") && !inherits(priv$des_obj, "DesignSeqOneByOneKK21stepwise")
		if (!kk21 || fixed_delta) return(FALSE)
	} else {
		# supplied draws that carry their own pairings (a list; a plain assignment matrix has none, and `[[` on a
		# matrix with a name errors)
		p = a$permutations
		if (is.list(p) && (!is.null(p[["m_mat"]]) || (is.null(names(p)) &&
				any(vapply(p, function(d) is.list(d) && !is.null(d[["m_vec"]]), logical(1L)))))) return(FALSE)
	}
	TRUE
}

is_auto_or = function(x, value) is.character(x) && length(x) == 1L && x %in% c("auto", value)

# The classes whose score hook refuses left- / interval-censored data (cox_rand_score_refuse_general_censoring(),
# kk_frailty_rand_score_refuse_general_censoring()).
EDI_RAND_SCORE_RIGHT_CENSORED_ONLY_CLASSES = c("InferenceSurvivalCoxPHRegr",
	"InferenceSurvivalGLMMWeibullFrailtyNormalOneLik", "InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik")

#' The ci_search_control list for compute_ci(procedure = edi_randomization()) from edi_numerics() (NULL when
#' every entry is "auto": today's default control).
#' @keywords internal
#' @noRd
edi_unified_ci_search_control = function(numerics, on_search_failure = "fallback") {
	out = list()
	# 1.0.x default "fallback" is left to the old method (so its call is unchanged); DECISION-v1.1.0-TODO-299o.
	if (is.character(on_search_failure) && !(on_search_failure %in% c("fallback", "not_applicable"))) out$fallback = on_search_failure
	for (old in names(EDI_UNIFIED_CI_SEARCH_ENTRIES)) {
		v = numerics[[EDI_UNIFIED_CI_SEARCH_ENTRIES[[old]]]]
		if (!is.null(v)) out[[old]] = v
	}
	if (length(out)) out else NULL
}

edi_unified_estimate_type_rule_randomization = function(inf, spec, verb, et, info) {
	parent = "edi_estimate_type_procedure_unsupported"
	if (isTRUE(info$nests_resampling)) {
		return(edi_estimate_type_condition(inf, c("edi_estimate_type_nested_resampling", parent),
			# DECISION-v1.1.0-TODO-5e
			sprintf("%s: %s is refused under estimate_type = \"%s\": that estimate is itself a resampling estimate.",
				class(inf)[1L], format(spec), et), et, procedure = format(spec)))
	}
	# Phase 4 item R3: the families whose statistic reads the type (vocabulary `families`)
	if (!("randomization" %in% info$families)) return("other")
	if (!identical(spec$args$statistic, "estimate")) {
		return(edi_estimate_type_condition(inf, parent, sprintf("%s: %s is refused under estimate_type = \"%s\": the randomization statistic is not the estimate.",
			class(inf)[1L], format(spec), et), et, procedure = format(spec)))
	}
	NULL
}

# ---- edi_randomization() ------------------------------------------------------------------------------

edi_register_unified_family("randomization",
	schema = list(
		constructor = "edi_randomization", label = "randomization", verbs = c("pval", "ci"),
		args = list(
			r = edi_schema_arg("count", lower = 1, verbs = c("pval", "ci")),
			type = edi_schema_arg("choice", EDI_UNIFIED_RANDOMIZATION_TYPES, verbs = c("pval", "ci")),
			# DECISION-v1.1.0-TODO-299g
			enumeration = edi_schema_arg("choice", EDI_UNIFIED_RAND_ENUMERATION_VALUES, verbs = c("pval", "ci"),
				doc = "\"exact\": every assignment the design can make; \"monte_carlo\": r random draws"),
			# DECISION-v1.1.0-TODO-299aq
			max_N_W_exact_enumeration = edi_schema_arg("count", lower = 2, default = EDI_RAND_DEFAULT_MAX_N_W_EXACT_ENUMERATION, verbs = c("pval", "ci"),
				doc = "the largest number of design assignments N_W that enumeration = \"auto\" enumerates exactly"),
			statistic = edi_schema_arg("choice", c("estimate", "score", "studentized"), resolved_only = "class_statistic", verbs = c("pval", "ci")),
			permutations = edi_schema_arg("object", default = NULL, null_ok = TRUE, verbs = c("pval", "ci")),
			seed = edi_schema_arg("seed", verbs = c("pval", "ci")),
			pval_epsilon = edi_schema_arg("number", lower = .Machine$double.xmin, upper = 1, verbs = "ci"),  # 1.0.x: (double.xmin, 1)
			on_search_failure = edi_schema_arg("choice", EDI_UNIFIED_RANDOMIZATION_ON_SEARCH_FAILURE, default = "fallback", verbs = "ci",
				# DECISION-v1.1.0-TODO-299o
				doc = "what a randomization CI returns when its search cannot bracket the interval"),
			se = edi_schema_arg("choice", EDI_UNIFIED_SE_VALUES, aliases = EDI_UNIFIED_SE_ALIASES, verbs = c("pval", "ci"))
		)
	),
	hooks = list(
		# Plan TODO-13 (randomization_score_statistic_all_classes.md): the score CI is offered wherever the class's score
		# hook takes delta (the `statistic` value check), on the score test's own capability; it does not need the
		# default CI's randomization_ci (InferencePropGCompMeanDiff lacks it: its default CI's delta bounds are not on
		# its mean-difference scale, while the score CI maps them there, DECISION-v1.1.0-TODO-300f amended).
		capability = function(verb, mode, spec) if (identical(verb, "ci") && !identical(spec$args$statistic, "score")) "randomization_ci" else "randomization_test",
		call_state = edi_unified_rand_call_state,
		# The randomization interval needs 2 / (r + 1) < alpha, i.e. r > 2 / alpha - 1 (edi_randomization_ci_min_r()),
		# for every class and statistic: the smallest attainable two-sided randomization p-value is 2 / (r + 1) and the
		# search rejects a delta only when p < alpha, so with fewer draws no delta can be rejected and the interval is
		# unbounded (the score CI returned (-Inf, Inf), the refit CI its search radius as if it were a finite interval;
		# both at r = 39, alpha = 0.05, where 2 / 40 = alpha). Refused here, before any draws, as
		# edi_param_bootstrap(statistic = "lik_ratio") refuses a too-small B (v1.0.6-TODO-151). A p-value with a small
		# r is valid (only coarse), so it is not refused.
		check_verb_args = function(inf, spec, verb, out, where) {
			if (!identical(verb, "ci")) return(invisible(NULL))
			r = spec$args$r; alpha = out$alpha
			if (!is.numeric(r) || length(r) != 1L || !is.finite(r)) return(invisible(NULL))
			if (!is.numeric(alpha) || length(alpha) != 1L || !is.finite(alpha)) return(invisible(NULL))
			min_r = edi_randomization_ci_min_r(alpha)
			if (r < min_r) {
				edi_stop_invalid_argument(where, "r", r, sprintf("an integer >= %d", min_r), sprintf(
					"edi_randomization() for compute_ci(alpha = %s) needs r >= %d: the smallest attainable two-sided randomization p-value is 2 / (r + 1), and with r = %d it is not below alpha, so no shift can be rejected and the interval would be unbounded.",
					format(alpha), min_r, as.integer(r)))
			}
			invisible(NULL)
		},
		# v1.1.0-TODO-299 Phase 4 review: statistic = "studentized" is in the schema for v1.1.0-TODO-289 (the
		# studentized weak-null statistic, the default of its in-scope classes once that TODO ships, Phase 5); until a
		# class offers it the refusal says so.
		pre_validate = function(inf, spec, verb, support) {
			if (identical(spec$args$statistic, "studentized") && !identical(edi_unified_randomization_statistic(inf), "studentized")) {
				edi_unified_raise(inf, "randomization", "randomization_studentized_statistic_not_yet_available",
					# v1.1.0-TODO-289
					why = sprintf("edi_randomization(statistic = \"studentized\") for compute_%s(): the studentized weak-null statistic (Wu & Ding 2021) is planned for EDI v1.1.0 (see the EDI roadmap on GitHub) and no class offers it yet; use statistic = \"estimate\" (or \"auto\")",
						verb), label = "this randomization procedure")
			}
			# v1.1.0-TODO-294 TODO-7: an explicit sandwich (or jackknife) se this call cannot use, with the reason
			edi_unified_studentized_refuse_unsupported(inf, spec, verb, support, "studentized", type_arg = "statistic")
		},
		post_validate = function(inf, spec, verb, support) {
			edi_unified_check_rand_shift_domain(inf, spec, verb)
			if (!identical(verb, "ci")) return(invisible(NULL))
			if (identical(spec$args$statistic, "score")) return(invisible(NULL))
			# v1.0.7-TODO-284: an interval that draws its own sign flips and permutations (the quantile classes' exact
			# combined interval) cannot use the caller's assignments; edi_unified_call_old() would drop them silently.
			if (!is.null(spec$args$permutations) && !("permutations" %in%
					names(formals(edi_procedure_impl(inf, "randomization:ci") %||% function(permutations) NULL)))) {
				edi_unified_raise(inf, "randomization", "randomization_ci_supplied_permutations_not_supported",
					why = "edi_randomization(permutations = ) for compute_ci(): this class's interval combines an exact matched-pair sign-flip test and a reservoir permutation test that draw their own reassignments, so supplied assignments cannot be used; leave permutations = NULL (a p-value does use them)",
					label = "a randomization interval on supplied permutations")
			}
			response_type = inf$get_response_type()
			if (!(response_type %in% c("count", "proportion"))) return(invisible(NULL))
			if (!("randomization_ci" %in% get_effective_capabilities(class(inf)[1L]))) return(invisible(NULL))
			reason = inference_randomization_ci_scale_mismatch(class(inf), response_type,
				inference_uses_model_scale_randomization_transform(inf))
			if (!is.null(reason)) {
				inference_stop_rand_ci_scale_mismatch(inf, response_type, reason, "compute_pval(procedure = edi_randomization())")
			}
		},
		supported_values = function(arg, ctx) switch(arg,
			type = if (identical(ctx$verb, "ci")) ctx$support$rand_ci_types else ctx$support$rand_pval_types,
			statistic = c(edi_unified_randomization_statistic(ctx$inf),
				# v1.1.0-TODO-300 (DECISION-v1.1.0-TODO-267 (a), generalized): the opt-in score statistic of every
				# class with the score hook (1.0.x compute_rand_two_sided_pval(type = "score"), dispatched to the
				# shared private compute_score_rand_pval()); and the score CI (plan TODO-13) where the hook takes delta
				# (the additive-shift classes).
				if (is.function(ctx$inf$.__enclos_env__$private$rand_score_residuals) && (identical(ctx$verb, "pval") ||
					rand_score_hook_takes_delta(ctx$inf$.__enclos_env__$private))) "score"),
			# v1.1.0-TODO-294 TODO-7: the studentized statistic (v1.1.0-TODO-289) takes edi_wald()'s values; the other
			# statistics divide by no SE
			se = if (identical(ctx$spec$args$statistic, "studentized")) edi_unified_studentized_se_values(ctx, TRUE) else "not_applicable",
			# DECISION-v1.1.0-TODO-299g: "exact" where the design's assignment law is uniform over a set it can list
			enumeration = c("monte_carlo", if (is.numeric(n <- edi_design_assignment_count(ctx$inf$.__enclos_env__$private$des_obj)) &&
				is.finite(n) && n >= 2) "exact"),
			NULL),
		resolve = function(ctx) {
			a = ctx$args; is_auto = ctx$is_auto; ci = identical(ctx$verb, "ci")
			method = if (ci) "randomization:ci" else "randomization:pval"
			if (is_auto(a$type)) a$type = "standard"
			if (is_auto(a$statistic)) a$statistic = edi_unified_auto_randomization_statistic(ctx, a)
			# DECISION-v1.1.0-TODO-299g: 999 draws for a p-value, 1999 for an interval, or every assignment of the
			# design where that is no more costly (edi_resolve_rand_enumeration()); the statistic is resolved first
			# because the cost guard reads it.
			en = edi_resolve_rand_enumeration(ctx$inf, ctx$verb, a, is_auto, a$statistic, alpha = ctx$call$alpha)
			if (identical(en$enumeration, "exact") && !(is.numeric(en$r) && is.finite(en$r))) {
				edi_unified_raise(ctx$inf, "randomization", "randomization_enumeration_not_available",
					why = sprintf("edi_randomization(enumeration = \"exact\") needs a design whose assignments are equally likely and can be listed (complete randomization, a fair Bernoulli design, blocks or clusters with a fixed number treated, matched pairs) with at most N_W = %s assignments; %s is not one",
						format(max(EDI_RAND_ENUMERATION_EXACT_MAX, edi_rand_max_N_W_exact_enumeration(a)), big.mark = ",", scientific = FALSE), class(ctx$inf$.__enclos_env__$private$des_obj)[1L]),
					label = "an exact randomization test")
			}
			a$enumeration = en$enumeration
			a$r = en$r
			if (ci) {
				if (is_auto(a$pval_epsilon)) a$pval_epsilon = ctx$method_default(method, "pval_epsilon") %||% 0.005
			} else {
				a$pval_epsilon = "not_applicable"
				a$on_search_failure = "not_applicable"
			}
			# v1.1.0-TODO-294 TODO-7: the studentized statistic's "auto" SE is edi_wald()'s (once the resampling flip is on)
			if (is_auto(a$se)) a$se = if (identical(a$statistic, "studentized")) edi_unified_studentized_auto_se(ctx) else "not_applicable"
			edi_unified_studentized_refuse_estimand(ctx$inf, list(family = "randomization", args = a), ctx$verb, ctx$estimand)
			list(args = a, seed_needed = TRUE, method = method, attrs = list(rand_shift = edi_unified_resolve_rand_shift(ctx)))
		},
		value_predicates = list(list(arg = "type", values = "Zhang", requires = "zhang_incidence_randomization"),
			# v1.1.0-TODO-294 TODO-7: the design dependence of the sandwich types, as for edi_wald()
			list(arg = "se", values = EDI_UNIFIED_WALD_CR_SE, requires = "cluster_design"),
			list(arg = "se", values = EDI_UNIFIED_WALD_UNIT_ONLY_SE, requires = "no_cluster_design")),
		# One-sided p-values (§4b): wired today for the standard randomization test.
		one_sided = function(spec, support) isTRUE(support$randomization_one_sided) && identical(spec$args$type, "standard"),
		estimate_type_rule = edi_unified_estimate_type_rule_randomization,
		old_args = function(ctx) {
			a = ctx$a; add = ctx$add; ex = ctx$ex; call = ctx$call
			edi_unified_check_rand_shift_delta(ctx)
			x = c(ctx$scalar, ctx$ctrl[intersect(names(ctx$ctrl), c("show_progress", "na.rm"))])
			# DECISION-v1.1.0-TODO-299g: the resolved r always (its "auto" is no longer the old method's default)
			x = add(x, "r", a$r, is.numeric(a$r))
			if (identical(ctx$verb, "pval")) {
				x = add(x, "type", "Zhang", identical(a$type, "Zhang"))
				x = add(x, "type", "score", identical(a$statistic, "score"))
				x = add(x, "alternative", call$alternative, !identical(call$alternative, "two.sided"))
				x = add(x, "permutations", a$permutations, !is.null(a$permutations))
				x = add(x, "zero_one_logit_clamp", ctx$numerics$zero_one_logit_clamp, !is.null(ctx$numerics$zero_one_logit_clamp))
			} else {
				x$na.rm = NULL
				x = add(x, "pval_epsilon", a$pval_epsilon, ex("pval_epsilon"))
				cs = edi_unified_ci_search_control(ctx$numerics, a$on_search_failure)
				x = add(x, "ci_search_control", cs, !is.null(cs))
				# v1.0.7-TODO-284: the interval inverts the test on the caller's draws (it silently drew its own)
				x = add(x, "permutations", a$permutations, !is.null(a$permutations))
			}
			x
		},
		dispatch = function(ctx) {
			a = ctx$a
			# A CI search records no delta = 0 draws of its own: they are drawn after it, on the same object
			# and seed (the same assignment draws), and do not affect the interval.
			after = function() ctx$run(function() ctx$private$approximate_randomization_distribution_beta_hat_T_private(r = a$r, delta = 0,
				show_progress = FALSE, permutations = a$permutations))
			# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-3): a class whose old
			# compute_rand_two_sided_pval() has no `type` argument (DECISION-v1.1.0-TODO-300c: none is added) gets the
			# score statistic straight from the shared private compute_score_rand_pval(), with the arguments it takes;
			# edi_unified_call_old() would otherwise drop type = "score" and silently run the default statistic.
			if (identical(ctx$verb, "pval") && identical(a$statistic, "score") &&
					!edi_unified_procedure_takes(ctx$support, "randomization:pval", "type")) {
				ctx$old = function() {
					oc = edi_unified_old_call(ctx$self, ctx$private, ctx$call, ctx$support)
					f = ctx$private$compute_score_rand_pval
					ctx$run(function() do.call(f, oc$args[intersect(names(oc$args), names(formals(f)))]))
				}
			}
			# Plan TODO-13: the score CI always goes straight to the shared private method (the old CI method's
			# `type = "score"` does the same), with the verb's permutations; it records its own delta = 0 draws.
			if (identical(ctx$verb, "ci") && identical(a$statistic, "score")) {
				ctx$old = function() {
					oc = edi_unified_old_call(ctx$self, ctx$private, ctx$call, ctx$support)
					f = ctx$private$compute_score_rand_confidence_interval
					args = oc$args[intersect(names(oc$args), names(formals(f)))]
					if (!is.null(a$permutations)) args$permutations = a$permutations
					ctx$run(function() do.call(f, args))
				}
			}
			edi_unified_rand_family_dispatch(ctx, draws_after = after)
		},
		# Used only when a result carries no captured draws (verbs without the family-draws hand-off).
		draws_plan = function(call) {
			a = call$spec$args
			delta = if (identical(call$verb, "pval")) (call$old_delta %||% call$delta) else 0
			list("randomization:draws", c(list(r = a$r, delta = delta, permutations = a$permutations,
				transform_responses = edi_unified_shift_draws_arg(edi_unified_spec_shift(call$spec), delta)), list(show_progress = FALSE)))
		}
	),
	shorthands = list(randomization = list("randomization")),
	# rand_shift_domain is the estimand registry's (unified_api_estimand.R, DECISION-v1.1.0-TODO-299t (c))
	predicates = list(zhang_incidence_randomization = list(
		doc = "randomization type = \"Zhang\" needs an incidence response on a Bernoulli or matched design (should_use_zhang_incidence_randomization())",
		fn = function(inf, value) {
			priv = inf$.__enclos_env__$private
			is.function(priv$should_use_zhang_incidence_randomization) &&
				isTRUE(tryCatch(priv$should_use_zhang_incidence_randomization(), error = function(e) FALSE))
		}))
)

# Refs: DECISION-v1.1.0-TODO-299t (c); DECISION-v1.1.0-TODO-299ah
#' @rdname edi_wald
#' @param r Number of randomization draws. \code{"auto"}: 999 for a p-value, 1999 for an interval, or under an
#'   exact test (\code{enumeration}) every assignment of the design but the realized one (\eqn{N_W - 1}).
#' @param enumeration \code{"exact"}: use every assignment the design can make (its randomization distribution
#'   exactly; with \eqn{N_W} the number of assignments the design can make, the p-value is \eqn{b / N_W});
#'   \code{"monte_carlo"}: \code{r} random draws. \code{"auto"} (the default) is \code{"exact"} when the call
#'   gives no \code{r} and no \code{permutations}, the design's assignments are equally likely and can be listed
#'   (complete randomization, a fair Bernoulli design, blocks or clusters with a fixed number treated, matched
#'   pairs; not sequential, KK, rerandomized or optimized designs), and \eqn{N_W} is at most
#'   \code{max_N_W_exact_enumeration} when the statistic is cheap per assignment (the score statistic, or a
#'   closed-form class statistic), or at most the smaller of \code{max_N_W_exact_enumeration} and the Monte Carlo
#'   \code{r} it replaces otherwise; an interval also needs enough assignments to reject at \code{alpha}. Else
#'   \code{"monte_carlo"}. \code{"exact"} on a design that cannot be listed, or with \eqn{N_W} above 100,000 (or
#'   above \code{max_N_W_exact_enumeration}, if that is larger), is refused.
#' @param max_N_W_exact_enumeration The largest \eqn{N_W} that \code{enumeration = "auto"} enumerates exactly
#'   (default 10,000). The enumeration is held in memory as an \eqn{n \times N_W}{n x N_W} matrix.
#' @param permutations Optional pre-drawn assignments, used for the p-value and the interval in place of the design's
#'   own draws: a 0/1 matrix with one row per subject and at least \code{r} columns, or a list with that matrix as
#'   \code{w_mat}. An interval of the legacy IVWC quantile classes draws its own sign flips and refuses it.
#' @param pval_epsilon Tolerance of the CI inversion (\code{"auto"}: the class's default).
#' @details \strong{Low counts.} A randomization interval, or a p-value at a nonzero \code{delta}, is not
#'   reliable for a count response whose mean is about 1 or less, because small counts cannot be shifted by a
#'   factor: a count of 1 stays 1 or becomes 0. In simulations with 30 Poisson counts per arm and a rate ratio of
#'   1.65, 95\% intervals covered 0.92 to 0.93 (\code{statistic = "estimate"}) at a control mean of 1, and 0.92
#'   (\code{statistic = "score"}) at 0.5. The hurdle Poisson class was much worse, because its count part describes
#'   only the positive counts: 0.48 (estimate) and 0.84 (score) at a control mean of 1. At a control mean of 2.7 the Poisson and
#'   hurdle Poisson classes covered 0.94 or more. The p-value at \code{delta = 0} shifts nothing and is not affected.
#'
#'   \code{edi_randomization()} and \code{edi_rand_bootstrap()} take no shift argument
#'   (1.0.x \code{transform_responses} is removed). The
#'   sharp-null shift follows the
#'   response type, as released 1.0.x and whatever the estimand: count and survival responses shift additively
#'   after the log transform (\eqn{y e^{\delta w}}{y exp(delta w)}, counts rounded, so the count null is
#'   approximate; see \strong{Low counts} above), proportions after the logit
#'   transform, continuous responses additively. The score statistic (\code{statistic = "score"}) tests the same
#'   shift at \code{delta != 0}, and its CI is offered, where the class's score model has that sharp null
#'   (continuous, Weibull AFT survival, proportion and count classes; see each class's "Score randomization test"
#'   section); the proportion g-computation class reports it on its mean-difference scale. On a
#'   \code{DesignSeqOneByOneKK21} replay design (\code{condition_on_ws_for_rand_tests = FALSE}) the score statistic is
#'   exact at \code{delta = 0} (KK21's pairs never depend on the assignment, so the observed pairs serve every replayed
#'   assignment) and its \code{delta != 0} p-value and CI are refused (reason
#'   \code{rand_score_replay_requires_delta_zero}); on a \code{DesignSeqOneByOneKK21stepwise} replay design it is
#'   refused. On an ordinal response no shift is defined, so a nonzero
#'   \code{delta} and the randomization and bootstrap-randomization intervals are refused (class
#'   \code{edi_unsupported_procedure}, reason \code{rand_shift_undefined_for_response_type}); incidence keeps its
#'   1.0.x refusals; \code{delta = 0} p-values run everywhere. The verb's
#'   \code{delta} is on the shift's scale (a
#'   difference, log ratio or log odds ratio; null 0). The CI search's tuning (1.0.x
#'   \code{ci_search_control}) is in \code{edi_control(numerics = edi_numerics())}. The search's starting bracket
#'   is the class's Wald (else asymptotic) interval at level \eqn{1 - \min(2\alpha, 0.99)}{1 - min(2 alpha, 0.99)};
#'   the cap at 0.99 keeps that seed, and the Wald fallback interval, available for \code{alpha >= 0.5}.
#' @param ... Not used: any argument given here is an error of class \code{edi_invalid_argument}.
#' @param on_search_failure What a randomization confidence interval returns when its search cannot
#'   bracket the interval (\code{compute_ci()} only): \code{"fallback"} (default, as 1.0.x) the Wald or
#'   asymptotic interval the search was seeded with, and the result's \code{procedure_used()} then names
#'   that procedure; \code{"na"} an \code{NA} interval; \code{"error"} an error of class
#'   \code{edi_rand_ci_search_failed}.
#' @export
edi_randomization = function(r = "auto", type = "auto", statistic = "auto", permutations = NULL, seed = "auto",
                             pval_epsilon = "auto", on_search_failure = "fallback", se = "auto", enumeration = "auto",
                             max_N_W_exact_enumeration = 10000L, ...) {
	edi_stop_removed_spec_arguments("edi_randomization()", list(...))
	edi_new_spec("randomization", edi_spec_args_from_frame(formals(sys.function())[setdiff(names(formals(sys.function())), "...")], environment()))
}

# ---- edi_rand_bootstrap() -----------------------------------------------------------------------------

edi_register_unified_family("rand_bootstrap",
	schema = list(
		constructor = "edi_rand_bootstrap", label = "bootstrap randomization", verbs = c("pval", "ci"),
		args = list(
			type = edi_schema_arg("choice", EDI_RAND_BOOTSTRAP_TYPES, verbs = c("pval", "ci")),
			B = edi_schema_arg("count", lower = 1, verbs = c("pval", "ci")),
			resample = edi_schema_arg("choice", c("design_default", "within_blocks", "resample_blocks"), verbs = c("pval", "ci")),
			seed = edi_schema_arg("seed", verbs = c("pval", "ci")),
			pval_epsilon = edi_schema_arg("number", lower = .Machine$double.xmin, upper = 1, verbs = "ci"),  # 1.0.x: (double.xmin, 1)
			se = edi_schema_arg("choice", EDI_UNIFIED_SE_VALUES, aliases = EDI_UNIFIED_SE_ALIASES, verbs = c("pval", "ci"))
		)
	),
	hooks = list(
		capability = function(verb, mode, spec) if (identical(verb, "ci")) "randomization_bootstrap_ci" else "randomization_bootstrap",
		call_state = edi_unified_rand_call_state,
		# v1.1.0-TODO-294 TODO-7: an explicit sandwich se this call cannot use, with the registry's reason
		pre_validate = function(inf, spec, verb, support) {
			edi_unified_studentized_refuse_unsupported(inf, spec, verb, support, intersect(EDI_UNIFIED_STUDENTIZED_TYPES, EDI_RAND_BOOTSTRAP_TYPES))
		},
		post_validate = function(inf, spec, verb, support) {
			edi_unified_check_rand_shift_domain(inf, spec, verb)
		},
		supported_values = function(arg, ctx) switch(arg,
			type = if (identical(ctx$verb, "ci")) ctx$support$rand_bootstrap_ci_types else ctx$support$rand_bootstrap_pval_types,
			resample = ctx$sch$resample$values,
			# v1.1.0-TODO-294 TODO-7: edi_wald()'s values on the studentized types (sandwich types per null draw)
			se = edi_unified_studentized_se_values(ctx, isTRUE(ctx$spec$args$type %in% EDI_UNIFIED_STUDENTIZED_TYPES)),
			NULL),
		resolve = function(ctx) {
			a = ctx$args; is_auto = ctx$is_auto; ci = identical(ctx$verb, "ci")
			method = if (ci) "rand_bootstrap:ci" else "rand_bootstrap:pval"
			# DECISION-v1.1.0-TODO-299g: 999 draws for a p-value, 1999 for an interval (inverted over the same draws)
			if (is_auto(a$B)) a$B = edi_default_randomization_draws(ctx$verb)
			if (is_auto(a$type)) a$type = ctx$method_default(method, "type") %||% ctx$sch$type$values[1L]
			if (is_auto(a$resample)) a$resample = "design_default"
			if (ci) {
				if (is_auto(a$pval_epsilon)) a$pval_epsilon = ctx$method_default(method, "pval_epsilon") %||% 0.005
			} else a$pval_epsilon = "not_applicable"
			# v1.1.0-TODO-294 TODO-7: "auto" through the edi_wald() resolver once the resampling flip is on
			if (is_auto(a$se)) a$se = if (a$type %in% EDI_UNIFIED_STUDENTIZED_TYPES) edi_unified_studentized_auto_se(ctx) else "not_applicable"
			edi_unified_studentized_refuse_estimand(ctx$inf, list(family = "rand_bootstrap", args = a), ctx$verb, ctx$estimand)
			list(args = a, seed_needed = TRUE, method = method, attrs = list(rand_shift = edi_unified_resolve_rand_shift(ctx)))
		},
		value_predicates = list(list(arg = "resample", values = c("within_blocks", "resample_blocks"), requires = "blocking_design_resample"),
			# v1.1.0-TODO-294 TODO-7: the design dependence of the sandwich types, as for edi_wald()
			list(arg = "se", values = EDI_UNIFIED_WALD_CR_SE, requires = "cluster_design"),
			list(arg = "se", values = EDI_UNIFIED_WALD_UNIT_ONLY_SE, requires = "no_cluster_design"),
			# v1.1.0-TODO-299 Phase 4 review: the smoothed type's data requirement, refused in validation as the
			# implementation's assert_rand_bootstrap_smoothing_supported() does
			list(arg = "type", values = "smoothed", requires = "rand_bootstrap_smoothing")),
		# One-sided p-values (§4b): the signed null statistics / pivots; the symmetric pivot is refused.
		# One-sided needs a signed type and an implementation that takes `alternative` (a class override without it
		# would return the two-sided p-value); the class-support table says which do (method_defaults).
		one_sided = function(spec, support) !(spec$args$type %in% EDI_RAND_BOOTSTRAP_SYMMETRIC_TYPES) &&
			edi_unified_procedure_takes(support, "rand_bootstrap:pval", "alternative"),
		old_args = function(ctx) {
			a = ctx$a; add = ctx$add; ex = ctx$ex
			edi_unified_check_rand_shift_delta(ctx)
			x = c(ctx$scalar, ctx$ctrl)
			x = add(x, "B", a$B, is.numeric(a$B)); x = add(x, "type", a$type, ex("type"))
			x = add(x, "bootstrap_type", ctx$resample_arg(a$resample), ex("resample") && !identical(a$resample, "design_default"))
			x = add(x, "zero_one_logit_clamp", ctx$numerics$zero_one_logit_clamp, !is.null(ctx$numerics$zero_one_logit_clamp))
			if (identical(ctx$verb, "pval")) {
				x = add(x, "alternative", ctx$call$alternative, !identical(ctx$call$alternative %||% "two.sided", "two.sided"))
			}
			if (identical(ctx$verb, "ci")) {
				x = add(x, "pval_epsilon", a$pval_epsilon, ex("pval_epsilon"))
				x = add(x, "max_expansions", ctx$numerics$max_expansions, !is.null(ctx$numerics$max_expansions))
				x$na.rm = NULL; x$min_fraction_usable_samples = NULL; x$min_number_usable_samples = NULL
			}
			x
		},
		# v1.1.0-TODO-294 TODO-7: the resolved se reaches the worker hooks for this call only
		dispatch = function(ctx) edi_with_studentized_se(ctx$private, ctx$a$se, function() edi_unified_rand_family_dispatch(ctx)),
		# Used only when a result carries no captured draws (verbs without the family-draws hand-off).
		draws_plan = function(call) {
			a = call$spec$args
			delta = if (identical(call$verb, "pval")) (call$old_delta %||% call$delta) else 0
			list("rand_bootstrap:draws", c(list(B = a$B, delta = delta,
				bootstrap_type = if (identical(a$resample, "design_default")) NULL else a$resample,
				transform_responses = edi_unified_shift_draws_arg(edi_unified_spec_shift(call$spec), delta)), list(show_progress = FALSE)))
		}
	),
	shorthands = list(rand_bootstrap = list("rand_bootstrap")),
	predicates = list(rand_bootstrap_smoothing = list(
		doc = "edi_rand_bootstrap(type = \"smoothed\") needs exact times (no left- or interval-censored subjects) and a continuous statistic the class can refit (rand_bootstrap_smoothing_supported())",
		fn = function(inf, value) isTRUE(tryCatch(rand_bootstrap_smoothing_supported(inf, inf$.__enclos_env__$private$des_obj_priv_int$response_type),
			error = function(e) TRUE)),
		reason = function(inf, value) {
			rt = inf$.__enclos_env__$private$des_obj_priv_int$response_type
			if (isTRUE(rand_bootstrap_smoothing_has_general_censoring(inf))) "smoothed_rand_bootstrap_general_censoring_not_supported"
			else paste0("smoothed_rand_bootstrap_", rt, "_not_supported")
		},
		why = function(inf, value) {
			rt = inf$.__enclos_env__$private$des_obj_priv_int$response_type
			if (isTRUE(rand_bootstrap_smoothing_has_general_censoring(inf))) "censored subjects have no exact time to smooth"
			else paste0("smoothing needs a continuous ", rt, " response this class can refit")
		}))
)

#' @rdname edi_wald
#' @details \code{edi_rand_bootstrap()} offers \code{alternative = "less"} / \code{"greater"} on
#'   \code{compute_pval()} for its signed types (percentile, smoothed, studentized: the single tail of
#'   the null statistics or pivots, \eqn{(1 + b)/(1 + B)}); \code{type = "symmetric-percentile-t"} is
#'   two-sided only.
#' @export
edi_rand_bootstrap = function(type = "auto", B = "auto", resample = "auto", seed = "auto", pval_epsilon = "auto",
                              se = "auto", ...) {
	edi_stop_removed_spec_arguments("edi_rand_bootstrap()", list(...))
	edi_new_spec("rand_bootstrap", edi_spec_args_from_frame(formals(sys.function())[setdiff(names(formals(sys.function())), "...")], environment()))
}
