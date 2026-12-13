# v1.1.0-TODO-299 Phase 2 family file (d): exact tests, the jackknife, and the one-sided / test-statistic
# protocol of the model-free class tests. Owned by the exact + model-free tests family agent
# (R/package_tests/unified_api_golden/PHASE2_FILE_OWNERSHIP.md). Registers schema entries, constructors
# and hooks with edi_register_unified_family().

# ---- choice vocabularies (§4c: the one place these lists live) ------------------------------------------

#' The exact test types (edi_exact(type = )). A class supports the one its `default_exact_type` names
#' (the class-support table's `exact_types` reads the same field).
#' @keywords internal
#' @noRd
EDI_EXACT_TYPES = c("Fisher", "Binomial", "Zhang", "Jonckheere_Terpstra")
# Refs: DECISION-v1.1.0-TODO-299q
#' The exact types with an exact confidence interval; edi_exact(type = "Jonckheere_Terpstra") is a test
#' of no effect only, so compute_ci() refuses it through the registry.
#' @keywords internal
#' @noRd
EDI_EXACT_CI_TYPES = c("Fisher", "Binomial", "Zhang")
# Refs: DECISION-v1.1.0-TODO-299k
#' The exact type whose two component p-values are combined.
#' @keywords internal
#' @noRd
EDI_EXACT_ZHANG_TYPE = "Zhang"
#' How the Zhang exact test combines its matched-pairs and reservoir p-values. The order is the integer
#' code of the C++ kernels (zhang_combination_method_code(), 0-based): do not reorder.
#' @keywords internal
#' @noRd
EDI_EXACT_ZHANG_COMBINATIONS = c("Fisher", "Stouffer", "min_p")
# Refs: proposed DECISION-v1.1.0-TODO-299o
#' The combinations with a one-sided Zhang test. Stouffer is left out: a one-sided discrete component
#' p-value of 1 (an observation at the bottom of its support, e.g. no treated reservoir events under
#' "greater") gives z = qnorm(0) = -Inf and pins the combined p-value at 1 whatever the other component
#' says (valid but powerless). Fisher (log 1 = 0) and min_p have no such degeneracy. Owner decision
#' pending.
#' @keywords internal
#' @noRd
EDI_EXACT_ZHANG_ONE_SIDED_COMBINATIONS = c("Fisher", "min_p")
#' The 1.0.x default combination (args_for_type = NULL).
#' @keywords internal
#' @noRd
EDI_EXACT_ZHANG_DEFAULT_COMBINATION = "Fisher"
# Refs: DECISION-v1.1.0-TODO-299a (unified_procedure_api.md §4b)
#' The exact types with a one-sided p-value: Fisher's conditional
#' hypergeometric tail, the binomial tail, Zhang's combination of one-sided component p-values, and the
#' exact Jonckheere-Terpstra tails of the Mann-Whitney statistic.
#' @keywords internal
#' @noRd
EDI_EXACT_ONE_SIDED_TYPES = c("Fisher", "Binomial", "Zhang", "Jonckheere_Terpstra")

#' The jackknife deletion units (edi_jackknife(unit = ); "auto" resolves by design). The shared
#' normalize_jackknife_unit() (inference_all_abstract_resampling_core.R) should read this too.
#' @keywords internal
#' @noRd
EDI_JACKKNIFE_UNITS = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block")

# ---- signed statistics (§4b) ------------------------------------------------------------------------------

#' The p-value of a signed statistic for `alternative`: "greater" is the upper tail, "less" the lower
#' tail, "two.sided" twice the smaller tail, of N(0, 1) (df = Inf / NA) or t_df.
#' @keywords internal
#' @noRd
edi_unified_signed_pval = function(stat, alternative = "two.sided", df = Inf) {
	df = suppressWarnings(as.numeric(df %||% Inf)[1L])
	use_t = length(df) == 1L && is.finite(df) && df > 0
	cdf = function(q, lower.tail = TRUE) if (use_t) stats::pt(q, df, lower.tail = lower.tail) else stats::pnorm(q, lower.tail = lower.tail)
	if (!is.finite(stat)) return(NA_real_)
	switch(alternative,
		greater = cdf(stat, lower.tail = FALSE),
		less = cdf(stat),
		2 * cdf(-abs(stat)))
}

#' The Wald z / t statistic from the object's cached fit (beta_hat_T, s_beta_hat_T, df), exactly as
#' private$compute_z_or_t_two_sided_pval_from_s_and_df() builds it, with its p-value for `alternative`.
#' `normal = TRUE` ignores a cached df (classes whose two-sided Wald p-value is always normal).
#' Returns list(value, statistic); an unusable fit gives the class's explained NA.
#' @keywords internal
#' @noRd
edi_unified_cached_wald_pval = function(self, private, delta, alternative, normal = FALSE) {
	cv = private$cached_values
	est = cv$beta_hat_T; se = cv$s_beta_hat_T
	df = if (normal) NA_real_ else (cv$df %||% NA_real_)
	if (length(est) != 1L || length(se) != 1L || !is.finite(est) || !is.finite(se) || se <= 0) {
		return(list(value = edi_wald_na_explained(self, private, est, se, df = df), statistic = NULL))
	}
	stat = (est - delta) / se
	finite_df = length(df) == 1L && is.finite(df) && df > 0
	list(value = edi_unified_signed_pval(stat, alternative, if (finite_df) df else Inf),
		statistic = list(statistic = stat, df = if (finite_df) df else Inf, name = if (finite_df) "t" else "z"))
}

#' A signed standardized rank / score statistic (score / sqrt(variance)) with its normal p-value.
#' @keywords internal
#' @noRd
edi_unified_score_pval = function(score, variance, alternative, name = "z") {
	if (length(score) != 1L || length(variance) != 1L || !is.finite(score) || !is.finite(variance) || variance <= 0) return(NULL)
	z = score / sqrt(variance)
	list(value = edi_unified_signed_pval(z, alternative), statistic = list(statistic = z, df = Inf, name = name))
}

#' Refuse a one-sided p-value that this object cannot give on its data (e.g. a bootstrap-backed
#' asymptotic path under interval censoring), with the registry's classed condition.
#' @keywords internal
#' @noRd
edi_unified_refuse_one_sided = function(inf, family, why) {
	edi_unified_raise(inf, family, "one_sided_not_supported", why = why, label = "a one-sided p-value")
}

# ---- the model-free class tests (protocol for the edi_wald() / edi_asymp() hooks) ---------------------------
#
# Each model-free class (log-rank, Gehan-Wilcoxon, KM difference, RMST, Wilcoxon rank-sum, paired sign test,
# Jonckheere-Terpstra; class files owned by this family) declares
#   private$unified_one_sided_tests()  the procedures it implements here: "wald" (edi_wald(), class SE),
#                                      "native" (edi_asymp(test = "native")), "log_rank"
#   private$unified_one_sided_pval(test, delta, alternative)
#                                      list(value, statistic): the p-value for any alternative from the
#                                      test's signed statistic (positive <=> estimate above delta), and the
#                                      statistic as list(statistic, df, name).
# The edi_wald() / edi_asymp() families (file unified_api_family_wald_asymp.R, family a) call the two
# functions below: for a one-sided call the value comes from here; for a two-sided call the value stays
# the old method's and only the statistic comes from here.

#' The procedures for which this object's class implements the signed statistic (character()).
#' @keywords internal
#' @noRd
edi_unified_class_one_sided_tests = function(inf) {
	private = inf$.__enclos_env__$private
	if (!is.function(private$unified_one_sided_tests)) return(character())
	private$unified_one_sided_tests()
}

#' The class's p-value (any alternative) and signed statistic for one procedure, or NULL when the class
#' has no implementation for it (the caller then uses its own generic rule or refuses).
#' @keywords internal
#' @noRd
edi_unified_class_procedure_pval = function(self, private, test, delta, alternative) {
	if (!(test %in% edi_unified_class_one_sided_tests(self))) return(NULL)
	private$unified_one_sided_pval(test, delta, alternative)
}

# ---- the jackknife-Wald test (protocol for edi_wald(se = edi_jackknife())) -----------------------------------

#' The jackknife-Wald p-value for any alternative, with its signed statistic: list(value, statistic).
#' Uses the shared core (InferenceJackknife private$jackknife_wald_pval_core()); a class that overrides
#' the public jackknife-Wald p-value on another scale (the g-computation risk-ratio classes, the count
#' hurdle / zero-augmented and negative-binomial classes, the dependent-censoring transform) offers its
#' own private$jackknife_wald_one_sided(delta, unit, alternative) or the one-sided call is refused.
#' @keywords internal
#' @noRd
edi_unified_jackknife_wald_pval = function(self, private, delta, unit, alternative) {
	if (is.function(private$jackknife_wald_one_sided)) {
		v = private$jackknife_wald_one_sided(delta = delta, unit = unit, alternative = alternative)
	} else if (identical(alternative, "two.sided") || edi_unified_jackknife_wald_is_shared(self)) {
		if (!is.function(private$jackknife_wald_pval_core)) return(NULL)
		v = private$jackknife_wald_pval_core(delta = delta, unit = unit, alternative = alternative)
	} else {
		edi_unified_refuse_one_sided(self, "wald", sprintf(
			"%s computes its jackknife-Wald p-value with its own rule (not the shared signed statistic), so no one-sided version is offered",
			class(self)[1L]))
	}
	list(value = as.numeric(v), statistic = attr(v, "statistic", exact = TRUE))
}

#' TRUE when the class's public jackknife-Wald p-value is the shared one (so the shared core is its
#' statistic too).
#' @keywords internal
#' @noRd
edi_unified_jackknife_wald_is_shared = function(inf) {
	shared = InferenceJackknife$private_methods$compute_jackknife_wald_two_sided_pval_private
	m = inf$.__enclos_env__$private$compute_jackknife_wald_two_sided_pval_private
	is.function(m) && identical(body(m), body(shared))
}

# ---- edi_exact() --------------------------------------------------------------------------------------

#' The arguments of the old exact methods for a resolved spec: the Zhang combination as 1.0.x
#' args_for_type (only when given explicitly, so "auto" keeps the old default path).
#' @keywords internal
#' @noRd
edi_unified_exact_args_for_type = function(a, explicit = TRUE) {
	if (!identical(a$type, EDI_EXACT_ZHANG_TYPE) || !isTRUE(explicit)) return(NULL)
	stats::setNames(list(list(combination_method = a$combination)), EDI_EXACT_ZHANG_TYPE)
}

edi_register_unified_family("exact",
	schema = list(
		constructor = "edi_exact", label = "exact", verbs = c("pval", "ci"),
		args = list(
			type = edi_schema_arg("choice", EDI_EXACT_TYPES, verbs = c("pval", "ci"), one_sided = EDI_EXACT_ONE_SIDED_TYPES,
				ci_types = EDI_EXACT_CI_TYPES),
			pval_epsilon = edi_schema_arg("number", lower = .Machine$double.xmin, upper = 1, verbs = "ci"),  # 1.0.x: (double.xmin, 1)
			# DECISION-v1.1.0-TODO-299k: 1.0.x args_for_type = list(Zhang = list(combination_method = )).
			combination = edi_schema_arg("choice", EDI_EXACT_ZHANG_COMBINATIONS, verbs = c("pval", "ci"), resolved_only = "not_applicable",
				applies_to_type = EDI_EXACT_ZHANG_TYPE, default_value = EDI_EXACT_ZHANG_DEFAULT_COMBINATION,
				one_sided = EDI_EXACT_ZHANG_ONE_SIDED_COMBINATIONS,
				doc = "how the Zhang exact test combines its two p-values (Zhang type only)")
		)
	),
	hooks = list(
		capability = function(verb, mode, spec) "exact_test",
		supported_values = function(arg, ctx) switch(arg,
			type = if (identical(ctx$verb, "ci")) intersect(ctx$support$exact_types, ctx$sch$type$ci_types) else ctx$support$exact_types,
			# Every combination for the Zhang type, none for the others (refused there with the registry message).
			combination = if (identical(ctx$spec$args$type, ctx$sch$combination$applies_to_type)) ctx$sch$combination$values else "not_applicable",
			NULL),
		resolve = function(ctx) {
			a = ctx$args; is_auto = ctx$is_auto; ci = identical(ctx$verb, "ci")
			method = if (ci) "exact:ci" else "exact:pval"
			if (is_auto(a$type)) a$type = (ctx$support$exact_types %||% "unresolved")[1L]
			if (ci) {
				if (is_auto(a$pval_epsilon)) a$pval_epsilon = ctx$method_default(method, "pval_epsilon") %||% 0.005
			} else a$pval_epsilon = "not_applicable"
			cmb = ctx$sch$combination
			if (is_auto(a$combination)) a$combination = if (identical(a$type, cmb$applies_to_type)) cmb$default_value else "not_applicable"
			list(args = a, seed_needed = FALSE, method = method)
		},
		post_validate = function(inf, spec, verb, support) {
			cmb = EDI_UNIFIED_FAMILY_SCHEMA$exact$args$combination
			val = spec$args$combination
			if (!identical(val, "not_applicable") && !identical(spec$args$type, cmb$applies_to_type)) {
				edi_unified_raise(inf, "exact", "exact_combination_not_supported",
					why = sprintf("edi_exact(combination = \"%s\") applies only to type = \"%s\" (this call resolved type = \"%s\")",
						val, cmb$applies_to_type, spec$args$type), label = "this exact procedure")
			}
		},
		one_sided = function(spec, support, ...) {
			sch = EDI_UNIFIED_FAMILY_SCHEMA$exact$args
			isTRUE(spec$args$type %in% sch$type$one_sided) &&
				(identical(spec$args$combination, "not_applicable") || isTRUE(spec$args$combination %in% sch$combination$one_sided))
		},
		old_args = function(ctx) {
			x = ctx$scalar
			x = ctx$add(x, "type", ctx$a$type, ctx$ex("type"))
			if (identical(ctx$verb, "ci")) x = ctx$add(x, "pval_epsilon", ctx$a$pval_epsilon, ctx$ex("pval_epsilon"))
			aft = edi_unified_exact_args_for_type(ctx$a, ctx$ex("combination"))
			x = ctx$add(x, "args_for_type", aft, !is.null(aft))
			x
		},
		dispatch = function(ctx) {
			if (!identical(ctx$verb, "pval")) return(list(value = ctx$old()))
			private = ctx$private; call = ctx$call; a = ctx$a
			aft = edi_unified_exact_args_for_type(a)
			v = ctx$run(function() private$compute_exact_pval_impl(delta = call$old_delta %||% call$delta, type = a$type,
				args_for_type = aft, alternative = call$alternative %||% "two.sided"))
			list(value = as.numeric(v), statistic = attr(v, "statistic", exact = TRUE))
		},
		design_free = function(spec) TRUE
	),
	shorthands = list(exact = list("exact"))
)

#' @rdname edi_wald
#' @param combination How the Zhang exact test combines its matched-pairs and reservoir p-values:
#'   \code{"auto"} (\code{"Fisher"} for the Zhang type), \code{"Fisher"}, \code{"Stouffer"} or
#'   \code{"min_p"} (1.0.x \code{args_for_type}); refused for the other exact types. Under a one-sided
#'   \code{alternative} the one-sided component p-values are combined by \code{"Fisher"} or
#'   \code{"min_p"}; a one-sided \code{"Stouffer"} combination is refused.
#' @export
edi_exact = function(type = "auto", pval_epsilon = "auto", combination = "auto") {
	edi_new_spec("exact", edi_spec_args_from_frame(formals(sys.function()), environment()))
}

# ---- edi_jackknife() ----------------------------------------------------------------------------------

# Refs: v1.1.0-TODO-299 Phase 4 review
#' The design a jackknife deletion unit needs: NULL when this object's design
#' has it, else list(needs, reason). The same rules as the private assert_jackknife_supported()
#' (inference_all_abstract_resampling_core.R), evaluated whether or not package assertions are on.
#' "observation" (and "auto", which resolves by design) needs nothing.
#' @keywords internal
#' @noRd
edi_unified_jackknife_unit_requirement = function(inf, unit) {
	des = tryCatch(inf$.__enclos_env__$private$des_obj, error = function(e) NULL)
	if (is.null(des) || !is.character(unit) || length(unit) != 1L) return(NULL)
	need = function(ok, needs, reason) if (isTRUE(ok)) NULL else list(needs = needs, reason = reason)
	switch(unit,
		block = , observation_within_block = need(des$is_blocking_design(), "a blocking design",
			"jackknife_unit_requires_blocking_design"),
		permuted_block = need(inherits(des, c("DesignSeqOneByOneSPBR", "DesignSeqOneByOneRandomBlockSize")),
			"a DesignSeqOneByOneSPBR or DesignSeqOneByOneRandomBlockSize design (its permuted blocks)",
			"jackknife_unit_requires_permuted_block_design"),
		pair = , matched_set = need(des$is_matching_design(), "a matching design (its matched pairs or sets)",
			"jackknife_unit_requires_matching_design"),
		cluster = need(des$is_a_cluster_capable(), "a clustered design", "jackknife_unit_requires_cluster_design"),
		NULL)
}

#' Named predicate jackknife_unit_design (§4c): the deletion unit's design requirement
#' (edi_unified_jackknife_unit_requirement()). Its `reason` and `why` name the requirement in the refusal.
#' @keywords internal
#' @noRd
edi_unified_predicate_jackknife_unit_design = list(
	doc = "edi_jackknife(unit = ): \"block\" / \"observation_within_block\" need a blocking design, \"permuted_block\" a DesignSeqOneByOneSPBR or DesignSeqOneByOneRandomBlockSize design, \"pair\" / \"matched_set\" a matching design, \"cluster\" a clustered design",
	fn = function(inf, value) is.null(edi_unified_jackknife_unit_requirement(inf, value)),
	reason = function(inf, value) edi_unified_jackknife_unit_requirement(inf, value)$reason,
	why = function(inf, value) sprintf("edi_jackknife(unit = \"%s\") needs %s, and this object's design is a %s",
		value, edi_unified_jackknife_unit_requirement(inf, value)$needs, class(inf$.__enclos_env__$private$des_obj)[1L]))

#' The jackknife units with a design requirement (the jackknife family's value predicate).
#' @keywords internal
#' @noRd
EDI_JACKKNIFE_DESIGN_UNITS = c("block", "observation_within_block", "permuted_block", "pair", "matched_set", "cluster")

edi_register_unified_family("jackknife",
	schema = list(
		constructor = "edi_jackknife", label = "jackknife", verbs = "se",
		args = list(
			unit = edi_schema_arg("choice", EDI_JACKKNIFE_UNITS, verbs = c("se", "estimate"))
		)
	),
	hooks = list(
		capability = function(verb, mode, spec) "jackknife",
		supported_values = function(arg, ctx) switch(arg, unit = ctx$support$jackknife_units, NULL),
		resolve = function(ctx) {
			a = ctx$args; private = ctx$private
			if (ctx$is_auto(a$unit)) {
				a$unit = if (is.function(private$resolve_jackknife_unit)) {
					tryCatch(private$resolve_jackknife_unit("auto"), error = function(e) "unresolved")
				} else "unresolved"
			}
			list(args = a, seed_needed = FALSE, method = "jackknife:se")
		},
		# v1.1.0-TODO-299 Phase 4 review: a unit the design cannot delete by is refused in validation (and so left
		# out of get_supported_values("jackknife", "unit")), also as edi_wald(se = edi_jackknife(unit = )).
		value_predicates = list(list(arg = "unit", values = EDI_JACKKNIFE_DESIGN_UNITS, requires = "jackknife_unit_design")),
		old_args = function(ctx) list(unit = ctx$a$unit),
		dispatch = function(ctx) {
			value = ctx$run(function() ctx$private$compute_jackknife_std_error_private(unit = ctx$a$unit))
			# DECISION-v1.1.0-TODO-272d (b′): a missing, zero or non-finite SE is NA with a reason, as for
			# edi_wald(se = edi_jackknife()).
			problem = edi_unified_se_problem(value)
			if (is.null(problem)) list(value = value) else list(value = NA_real_, nonest = edi_unified_se_reason(ctx$private, problem, NULL, value, jackknife = TRUE))
		},
		draws_plan = function(call) list("jackknife:draws", list(unit = call$spec$args$unit))
	),
	shorthands = list(jackknife = list("jackknife")),
	predicates = list(jackknife_unit_design = edi_unified_predicate_jackknife_unit_design)
)

#' @rdname edi_wald
#' @param unit Jackknife deletion unit (\code{"auto"}: today's design rule). A unit the design does not have is
#'   refused (\code{edi_unsupported_procedure}, a reason naming the requirement, e.g.
#'   \code{jackknife_unit_requires_matching_design}) and left out of \code{get_supported_values("jackknife", "unit")}:
#'   \code{"block"} / \code{"observation_within_block"} need a blocking design, \code{"permuted_block"} a
#'   \code{DesignSeqOneByOneSPBR} or \code{DesignSeqOneByOneRandomBlockSize} design, \code{"pair"} /
#'   \code{"matched_set"} a matching design, \code{"cluster"} a clustered design. On a blocking design whose blocks
#'   hold more than one subject, the unit-level units give an \code{NA} SE whose \code{nonestimable_reason} names
#'   \code{jackknife_block_size_gt_one_not_supported}.
#' @export
edi_jackknife = function(unit = "auto") {
	edi_new_spec("jackknife", edi_spec_args_from_frame(formals(sys.function()), environment()))
}
