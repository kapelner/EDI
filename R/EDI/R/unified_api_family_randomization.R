# v1.1.0-TODO-299 Phase 2 family file (c): randomization and bootstrap-randomization. Owned by the
# randomization family agent (R/package_tests/unified_api_golden/PHASE2_FILE_OWNERSHIP.md). Registers
# schema entries, constructors and hooks with edi_register_unified_family().

# DECISION-v1.1.0-TODO-299k: `shift` replaces 1.0.x transform_responses. "auto" resolves by response
# type (EDI_RAND_AUTO_SHIFT_BY_RESPONSE in inference_all_abstract_rand.R: logit for proportion,
# multiplicative for count and survival, additive otherwise), exactly as compute_rand_two_sided_pval()
# resolves 1.0.x "none"; an explicit value always means that model (EDI_RAND_SHIFT_TRANSFORM). The
# verb's delta is a real-line shift on that scale, null 0 (DECISION-v1.1.0-TODO-299l): a difference,
# a log ratio or a log odds ratio. Domain checks are the named predicate rand_shift_domain.
EDI_UNIFIED_SHIFT_ARG = edi_schema_arg("choice", names(EDI_RAND_SHIFT_TRANSFORM), verbs = c("pval", "ci"),
	doc = "scale of the sharp-null shift (1.0.x transform_responses); delta is on this scale")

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

#' Note that a randomization CI returned its fallback interval (DECISION-v1.1.0-TODO-299o).
#' @keywords internal
#' @noRd
edi_rand_ci_fallback_note = function(source, alpha, reason) {
	sink = EDI_RAND_DRAWS_SINK$active
	if (is.null(sink)) return(invisible(NULL))
	sink$ci_fallback = list(source = source %||% NA_character_, alpha = alpha, reason = reason)
	invisible(NULL)
}

# ---- shared hooks -------------------------------------------------------------------------------------

#' The shift "auto" resolves to on this object.
#' @keywords internal
#' @noRd
edi_unified_auto_shift_for = function(inf) {
	edi_rand_auto_shift(inf$.__enclos_env__$private$des_obj_priv_int$response_type)
}

#' Shifts the class supports for a call: every shift for a p-value whose old method takes
#' transform_responses; for an interval only the response type's own scale, because the interval is on
#' the estimand's scale only there (the CI code fixes the shift per response type, TODO-119 scale checks).
#' @keywords internal
#' @noRd
edi_unified_supported_shifts = function(ctx, pval_method) {
	auto = edi_unified_auto_shift_for(ctx$inf)
	if (identical(ctx$verb, "ci")) return(auto)
	f = ctx$inf[[pval_method]]
	if (is.function(f) && "transform_responses" %in% names(formals(f))) names(EDI_RAND_SHIFT_TRANSFORM) else auto
}

#' The 1.0.x transform_responses argument for a resolved shift: passed only when it differs from what
#' the old method's "none" resolves to, so auto calls reproduce 1.0.x exactly.
#' @keywords internal
#' @noRd
edi_unified_shift_old_arg = function(ctx) {
	sh = ctx$a$shift
	if (!is.character(sh) || !(sh %in% names(EDI_RAND_SHIFT_TRANSFORM))) return(NULL)
	if (identical(sh, edi_unified_auto_shift_for(ctx$self))) return(NULL)
	unname(EDI_RAND_SHIFT_TRANSFORM[[sh]])
}

#' The transform for an approximate_*_distribution draw plan (lazy draws only): "none" is additive there.
#' @keywords internal
#' @noRd
edi_unified_shift_draws_arg = function(shift, delta) {
	if (!is.character(shift) || isTRUE(all.equal(as.numeric(delta %||% 0), 0)) || identical(shift, "additive")) return(NULL)
	unname(EDI_RAND_SHIFT_TRANSFORM[[shift]])
}

#' The fallback procedure as a spec (DECISION-v1.1.0-TODO-299o): edi_wald(), or the asymptotic test the
#' object was set to, resolved on the object when the registry allows.
#' @keywords internal
#' @noRd
edi_unified_rand_ci_fallback_spec = function(ctx, note) {
	inf = ctx$self
	spec = if (identical(note$source, "asymptotic")) {
		tt = tryCatch(inf$get_testing_type(), error = function(e) NULL)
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
				"returned the %s interval at level %g (computed with alpha = %g, the search's seed interval) instead of a randomization interval"),
				note$reason, if (identical(note$source, "asymptotic")) "asymptotic" else "Wald", 1 - 2 * note$alpha, 2 * note$alpha)
		}
	}
	out
}

#' One-sided bootstrap-randomization p-values need the old method to take `alternative` (a class
#' override without it would silently return the two-sided p-value).
#' @keywords internal
#' @noRd
edi_unified_assert_rand_bootstrap_one_sided = function(ctx) {
	alt = ctx$call$alternative %||% "two.sided"
	if (identical(alt, "two.sided")) return(invisible(NULL))
	f = ctx$self$compute_rand_bootstrap_two_sided_pval
	if (!(is.function(f) && "alternative" %in% names(formals(f)))) {
		edi_unified_raise(ctx$self, "rand_bootstrap", "one_sided_not_supported",
			why = sprintf("alternative = \"%s\": this class's bootstrap-randomization p-value has no one-sided form", alt),
			label = "a one-sided p-value")
	}
	invisible(NULL)
}

edi_unified_randomization_statistic = function(inf) {
	priv = inf$.__enclos_env__$private
	is_est = tryCatch(isTRUE(priv$randomization_statistic_is_estimate()), error = function(e) TRUE)
	if (is_est) "estimate" else "class_statistic"
}

#' The ci_search_control list for compute_rand_confidence_interval() from edi_numerics() (NULL when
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
			sprintf("%s: %s is refused under estimate_type = \"%s\": that estimate is itself a resampling estimate (DECISION-v1.1.0-TODO-5e).",
				class(inf)[1L], format(spec), et), et, procedure = format(spec)))
	}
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
			statistic = edi_schema_arg("choice", c("estimate", "score", "studentized"), resolved_only = "class_statistic", verbs = c("pval", "ci")),
			permutations = edi_schema_arg("object", default = NULL, null_ok = TRUE, verbs = c("pval", "ci")),
			seed = edi_schema_arg("seed", verbs = c("pval", "ci")),
			pval_epsilon = edi_schema_arg("number", lower = .Machine$double.xmin, upper = 1, verbs = "ci"),  # 1.0.x: (double.xmin, 1)
			shift = EDI_UNIFIED_SHIFT_ARG,
			on_search_failure = edi_schema_arg("choice", EDI_UNIFIED_RANDOMIZATION_ON_SEARCH_FAILURE, default = "fallback", verbs = "ci",
				doc = "what a randomization CI returns when its search cannot bracket the interval (DECISION-v1.1.0-TODO-299o)"),
			se = edi_schema_arg("choice", EDI_UNIFIED_SE_VALUES, aliases = EDI_UNIFIED_SE_ALIASES, verbs = c("pval", "ci"))
		)
	),
	hooks = list(
		capability = function(verb, mode, spec) if (identical(verb, "ci")) "randomization_ci" else "randomization_test",
		post_validate = function(inf, spec, verb, support) {
			if (!identical(verb, "ci")) return(invisible(NULL))
			response_type = inf$get_response_type()
			if (!(response_type %in% c("count", "proportion"))) return(invisible(NULL))
			if (!("randomization_ci" %in% get_effective_capabilities(class(inf)[1L]))) return(invisible(NULL))
			reason = inference_randomization_ci_scale_mismatch(class(inf), response_type,
				inference_uses_model_scale_randomization_transform(inf))
			if (!is.null(reason)) inference_stop_rand_ci_scale_mismatch(inf, response_type, reason)
		},
		supported_values = function(arg, ctx) switch(arg,
			type = if (identical(ctx$verb, "ci")) ctx$support$rand_ci_types else ctx$support$rand_pval_types,
			statistic = c(edi_unified_randomization_statistic(ctx$inf),
				# v1.1.0-TODO-267 (DECISION-v1.1.0-TODO-267 (a)): the KK CLMM classes' opt-in score statistic
				# (1.0.x compute_rand_two_sided_pval(type = "score")), p-values only.
				if (identical(ctx$verb, "pval") && is.function(ctx$inf$.__enclos_env__$private$compute_clmm_score_rand_pval)) "score"),
			shift = edi_unified_supported_shifts(ctx, "compute_rand_two_sided_pval"),
			se = "not_applicable",
			NULL),
		resolve = function(ctx) {
			a = ctx$args; is_auto = ctx$is_auto; ci = identical(ctx$verb, "ci")
			method = if (ci) "compute_rand_confidence_interval" else "compute_rand_two_sided_pval"
			if (is_auto(a$r)) a$r = as.integer(ctx$method_default(method, "r") %||% 501L)
			if (is_auto(a$type)) a$type = "standard"
			if (is_auto(a$statistic)) a$statistic = edi_unified_randomization_statistic(ctx$inf)
			if (ci) {
				if (is_auto(a$pval_epsilon)) a$pval_epsilon = ctx$method_default(method, "pval_epsilon") %||% 0.005
			} else {
				a$pval_epsilon = "not_applicable"
				a$on_search_failure = "not_applicable"
			}
			if (is_auto(a$shift)) a$shift = edi_unified_auto_shift_for(ctx$inf)
			if (is_auto(a$se)) a$se = "not_applicable"
			list(args = a, seed_needed = TRUE, method = method)
		},
		value_predicates = list(list(arg = "type", values = "Zhang", requires = "zhang_incidence_randomization"),
			list(arg = "shift", values = c("multiplicative", "logit"), requires = "rand_shift_domain")),
		# One-sided p-values (§4b): wired today for the standard randomization test.
		one_sided = function(spec, support) isTRUE(support$rand_pval_has_alternative) && identical(spec$args$type, "standard"),
		estimate_type_rule = edi_unified_estimate_type_rule_randomization,
		old_args = function(ctx) {
			a = ctx$a; add = ctx$add; ex = ctx$ex; call = ctx$call
			x = c(ctx$scalar, ctx$ctrl[intersect(names(ctx$ctrl), c("show_progress", "na.rm"))])
			x = add(x, "r", a$r, ex("r"))
			if (identical(ctx$verb, "pval")) {
				x = add(x, "type", "Zhang", identical(a$type, "Zhang"))
				x = add(x, "type", "score", identical(a$statistic, "score"))
				x = add(x, "alternative", call$alternative, !identical(call$alternative, "two.sided"))
				x = add(x, "permutations", a$permutations, !is.null(a$permutations))
				x = add(x, "zero_one_logit_clamp", ctx$numerics$zero_one_logit_clamp, !is.null(ctx$numerics$zero_one_logit_clamp))
				tr = edi_unified_shift_old_arg(ctx)
				x = add(x, "transform_responses", tr, !is.null(tr))
			} else {
				x$na.rm = NULL
				x = add(x, "pval_epsilon", a$pval_epsilon, ex("pval_epsilon"))
				cs = edi_unified_ci_search_control(ctx$numerics, a$on_search_failure)
				x = add(x, "ci_search_control", cs, !is.null(cs))
			}
			x
		},
		dispatch = function(ctx) {
			a = ctx$a
			# A CI search records no delta = 0 draws of its own: they are drawn after it, on the same object
			# and seed (the same assignment draws), and do not affect the interval.
			after = function() ctx$run(function() ctx$self$approximate_randomization_distribution_beta_hat_T(r = a$r, delta = 0,
				show_progress = FALSE, permutations = a$permutations))
			edi_unified_rand_family_dispatch(ctx, draws_after = after)
		},
		# Used only when a result carries no captured draws (verbs without the family-draws hand-off).
		draws_plan = function(call) {
			a = call$spec$args
			delta = if (identical(call$verb, "pval")) (call$old_delta %||% call$delta) else 0
			list("approximate_randomization_distribution_beta_hat_T", c(list(r = a$r, delta = delta, permutations = a$permutations,
				transform_responses = edi_unified_shift_draws_arg(a$shift, delta)), list(show_progress = FALSE)))
		}
	),
	shorthands = list(randomization = list("randomization")),
	predicates = list(rand_shift_domain = list(
		doc = "shift = \"multiplicative\" needs positive responses (zeros allowed for counts); \"logit\" needs responses in [0, 1]; neither on an incidence design that uses the Zhang test (additive only)",
		fn = function(inf, value) {
			priv = inf$.__enclos_env__$private
			if (is.function(priv$should_use_zhang_incidence_randomization) &&
					isTRUE(tryCatch(priv$should_use_zhang_incidence_randomization(), error = function(e) FALSE))) return(FALSE)
			y = as.numeric(priv$y)
			y = y[!is.na(y)]
			if (identical(value, "multiplicative")) {
				if (identical(priv$des_obj_priv_int$response_type, "count")) all(y >= 0) else all(y > 0)
			} else all(y >= 0 & y <= 1)
		}),
		zhang_incidence_randomization = list(
		doc = "randomization type = \"Zhang\" needs an incidence response on a Bernoulli or matched design (should_use_zhang_incidence_randomization())",
		fn = function(inf, value) {
			priv = inf$.__enclos_env__$private
			is.function(priv$should_use_zhang_incidence_randomization) &&
				isTRUE(tryCatch(priv$should_use_zhang_incidence_randomization(), error = function(e) FALSE))
		}))
)

#' @rdname edi_wald
#' @param r Number of randomization draws (\code{"auto"}: today's default).
#' @param permutations Optional pre-drawn assignment matrix.
#' @param pval_epsilon Tolerance of the CI inversion (\code{"auto"}: the class's default).
#' @param shift Scale of the sharp-null shift (1.0.x \code{transform_responses}): \code{"additive"}
#'   (\eqn{y + \delta w}), \code{"multiplicative"} (\eqn{y e^{\delta w}}{y exp(delta w)}; counts rounded;
#'   needs positive responses, zeros allowed for counts) or \code{"logit"} (\eqn{\delta} added on the
#'   logit scale; responses in \eqn{[0, 1]}). \code{"auto"}: logit for proportion, multiplicative for
#'   count and survival, additive otherwise. The verb's \code{delta} is on this scale (a difference, log
#'   ratio or log odds ratio; null 0). Confidence intervals support only the response type's own scale
#'   (the \code{"auto"} value), the scale their bounds are reported on. The CI search's tuning (1.0.x
#'   \code{ci_search_control}) is in \code{edi_control(numerics = edi_numerics())}.
#' @param on_search_failure What a randomization confidence interval returns when its search cannot
#'   bracket the interval (\code{compute_ci()} only): \code{"fallback"} (default, as 1.0.x) the Wald or
#'   asymptotic interval the search was seeded with, and the result's \code{procedure_used()} then names
#'   that procedure; \code{"na"} an \code{NA} interval; \code{"error"} an error of class
#'   \code{edi_rand_ci_search_failed}.
#' @export
edi_randomization = function(r = "auto", type = "auto", statistic = "auto", permutations = NULL, seed = "auto",
                             pval_epsilon = "auto", shift = "auto", on_search_failure = "fallback", se = "auto") {
	edi_new_spec("randomization", edi_spec_args_from_frame(formals(sys.function()), environment()))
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
			shift = EDI_UNIFIED_SHIFT_ARG,
			se = edi_schema_arg("choice", EDI_UNIFIED_SE_VALUES, aliases = EDI_UNIFIED_SE_ALIASES, verbs = c("pval", "ci"))
		)
	),
	hooks = list(
		capability = function(verb, mode, spec) if (identical(verb, "ci")) "randomization_bootstrap_ci" else "randomization_bootstrap",
		supported_values = function(arg, ctx) switch(arg,
			type = if (identical(ctx$verb, "ci")) ctx$support$rand_bootstrap_ci_types else ctx$support$rand_bootstrap_pval_types,
			resample = ctx$sch$resample$values,
			shift = edi_unified_supported_shifts(ctx, "compute_rand_bootstrap_two_sided_pval"),
			se = ctx$support$wald_se_types,
			NULL),
		resolve = function(ctx) {
			a = ctx$args; is_auto = ctx$is_auto; ci = identical(ctx$verb, "ci")
			method = if (ci) "compute_rand_bootstrap_confidence_interval" else "compute_rand_bootstrap_two_sided_pval"
			if (is_auto(a$B)) a$B = as.integer(ctx$method_default(method, "B") %||% 501L)
			if (is_auto(a$type)) a$type = ctx$method_default(method, "type") %||% ctx$sch$type$values[1L]
			if (is_auto(a$resample)) a$resample = "design_default"
			if (ci) {
				if (is_auto(a$pval_epsilon)) a$pval_epsilon = ctx$method_default(method, "pval_epsilon") %||% 0.005
			} else a$pval_epsilon = "not_applicable"
			if (is_auto(a$shift)) a$shift = edi_unified_auto_shift_for(ctx$inf)
			if (is_auto(a$se)) a$se = if (a$type %in% EDI_UNIFIED_STUDENTIZED_TYPES) "class_default" else "not_applicable"
			list(args = a, seed_needed = TRUE, method = method)
		},
		value_predicates = list(list(arg = "resample", values = c("within_blocks", "resample_blocks"), requires = "blocking_design_resample"),
			list(arg = "shift", values = c("multiplicative", "logit"), requires = "rand_shift_domain")),
		# One-sided p-values (§4b): the signed null statistics / pivots; the symmetric pivot is refused.
		one_sided = function(spec, support) !(spec$args$type %in% EDI_RAND_BOOTSTRAP_SYMMETRIC_TYPES),
		old_args = function(ctx) {
			a = ctx$a; add = ctx$add; ex = ctx$ex
			x = c(ctx$scalar, ctx$ctrl)
			x = add(x, "B", a$B, ex("B")); x = add(x, "type", a$type, ex("type"))
			x = add(x, "bootstrap_type", ctx$resample_arg(a$resample), ex("resample") && !identical(a$resample, "design_default"))
			x = add(x, "zero_one_logit_clamp", ctx$numerics$zero_one_logit_clamp, !is.null(ctx$numerics$zero_one_logit_clamp))
			if (identical(ctx$verb, "pval")) {
				x = add(x, "alternative", ctx$call$alternative, !identical(ctx$call$alternative %||% "two.sided", "two.sided"))
				tr = edi_unified_shift_old_arg(ctx)
				x = add(x, "transform_responses", tr, !is.null(tr))
			}
			if (identical(ctx$verb, "ci")) {
				x = add(x, "pval_epsilon", a$pval_epsilon, ex("pval_epsilon"))
				x = add(x, "max_expansions", ctx$numerics$max_expansions, !is.null(ctx$numerics$max_expansions))
				x$na.rm = NULL; x$min_fraction_usable_samples = NULL; x$min_number_usable_samples = NULL
			}
			x
		},
		dispatch = function(ctx) {
			edi_unified_assert_rand_bootstrap_one_sided(ctx)
			edi_unified_rand_family_dispatch(ctx)
		},
		# Used only when a result carries no captured draws (verbs without the family-draws hand-off).
		draws_plan = function(call) {
			a = call$spec$args
			delta = if (identical(call$verb, "pval")) (call$old_delta %||% call$delta) else 0
			list("approximate_rand_bootstrap_distribution_beta_hat_T", c(list(B = a$B, delta = delta,
				bootstrap_type = if (identical(a$resample, "design_default")) NULL else a$resample,
				transform_responses = edi_unified_shift_draws_arg(a$shift, delta)), list(show_progress = FALSE)))
		}
	),
	shorthands = list(rand_bootstrap = list("rand_bootstrap"))
)

#' @rdname edi_wald
#' @details \code{edi_rand_bootstrap()} offers \code{alternative = "less"} / \code{"greater"} on
#'   \code{compute_pval()} for its signed types (percentile, smoothed, studentized: the single tail of
#'   the null statistics or pivots, \eqn{(1 + b)/(1 + B)}); \code{type = "symmetric-percentile-t"} is
#'   two-sided only.
#' @export
edi_rand_bootstrap = function(type = "auto", B = "auto", resample = "auto", seed = "auto", pval_epsilon = "auto",
                              shift = "auto", se = "auto") {
	edi_new_spec("rand_bootstrap", edi_spec_args_from_frame(formals(sys.function()), environment()))
}
