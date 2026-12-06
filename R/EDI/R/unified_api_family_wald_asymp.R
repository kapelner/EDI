# v1.1.0-TODO-299 Phase 2 family file (a): Wald, the asymptotic / likelihood tests and the parametric
# bootstrap. Owned by the Wald + likelihood family agent (R/package_tests/unified_api_golden/
# PHASE2_FILE_OWNERSHIP.md). Registers the families' schema entries, constructors and hooks with
# edi_register_unified_family() (unified_api_schema.R); the core files need no edit to change them.

EDI_UNIFIED_ASYMP_TEST_ARG = edi_schema_arg("choice", c("score", "gradient", "lik_ratio", "lik_ratio_bartlett", "lik_ratio_bartlett_approx",
	"lik_ratio_bartlett_exact", "lik_ratio_bartlett_approx_design_conservative", "native", "log_rank"), verbs = c("pval", "ci"),
	not_likelihood = c("native", "log_rank"), monte_carlo = c("lik_ratio_bartlett", "lik_ratio_bartlett_approx"),
	named_method = c("score", "gradient", "lik_ratio", "lik_ratio_bartlett", "lik_ratio_bartlett_approx", "lik_ratio_bartlett_exact"),
	# plan §4b: the tests with a signed root (one-sided p-values, robust variance); the Bartlett variants have none
	signed_root = c("score", "gradient", "lik_ratio"),
	# the Bartlett tests the 1.0.x testing_type switch names ("lik_ratio_bartlett" is the verbs' exact-else-approx choice)
	bartlett_testing_types = c("lik_ratio_bartlett_approx", "lik_ratio_bartlett_exact"))
EDI_UNIFIED_INFORMATION_ARG_VALUES = c("adaptive", "fisher", "observed")
EDI_UNIFIED_LIK_VARIANCE_ARG_VALUES = c("model", "robust")
# The likelihood tests and the Monte Carlo (approximate Bartlett) ones, from the schema's `test` entry.
EDI_UNIFIED_LIKELIHOOD_TESTS = setdiff(EDI_UNIFIED_ASYMP_TEST_ARG$values, EDI_UNIFIED_ASYMP_TEST_ARG$not_likelihood)
EDI_UNIFIED_BARTLETT_MC_TESTS = EDI_UNIFIED_ASYMP_TEST_ARG$monte_carlo

# ---- the 1.0.x vocabularies, read from the schema (plan §4c) ----------------------------------------------
# The old methods and setters of this family (set_testing_type(), set_information_preference(),
# set_likelihood_test_variance(), the supported-type lists, the likelihood-test machinery) validate
# against these, so the old and the new entry points cannot drift (v1.1.0-TODO-299 Phase 2, family a).

#' 1.0.x testing types: "wald" plus every likelihood test the schema names except the verbs-only
#' "lik_ratio_bartlett" (exact-else-approximate) choice.
#' @keywords internal
#' @noRd
EDI_LIKELIHOOD_TESTING_TYPES = c("wald", setdiff(EDI_UNIFIED_LIKELIHOOD_TESTS, "lik_ratio_bartlett"))
#' The likelihood tests with a signed root (score, gradient, LR).
#' @keywords internal
#' @noRd
EDI_LIKELIHOOD_SIGNED_ROOT_TESTING_TYPES = EDI_UNIFIED_ASYMP_TEST_ARG$signed_root
#' The Bartlett-corrected likelihood-ratio testing types.
#' @keywords internal
#' @noRd
EDI_LIKELIHOOD_BARTLETT_TESTING_TYPES = EDI_UNIFIED_ASYMP_TEST_ARG$bartlett_testing_types
#' 1.0.x information preferences: the schema's `information` values with "adaptive" spelled "auto".
#' @keywords internal
#' @noRd
EDI_LIKELIHOOD_INFORMATION_PREFERENCES = sub("^adaptive$", "auto", EDI_UNIFIED_INFORMATION_ARG_VALUES)
#' 1.0.x likelihood-test variances (set_likelihood_test_variance()): the schema's `variance` values.
#' @keywords internal
#' @noRd
EDI_LIKELIHOOD_TEST_VARIANCES = EDI_UNIFIED_LIK_VARIANCE_ARG_VALUES

#' match.arg() against a registry vocabulary: the full vocabulary (an untouched default) gives its
#' first value, a single legal value is returned, anything else stops with match.arg()'s message.
#' @keywords internal
#' @noRd
edi_match_registry_choice = function(x, choices, name) {
	if (identical(x, choices)) return(choices[1L])
	if (is.character(x) && length(x) == 1L && !is.na(x) && x %in% choices) return(x)
	stop("'", name, "' should be one of ", paste0("\u201c", choices, "\u201d", collapse = ", "), call. = FALSE)
}

# ---- one-sided p-values (plan §4b, DECISION-v1.1.0-TODO-299a) -------------------------------------------

#' The one-sided p-value of a test whose statistic is signed with a symmetric continuous reference
#' distribution (Wald z / t, the signed likelihood roots), from the class's own two-sided p-value and
#' the sign of the statistic (positive <=> the estimate lies above delta). With t the observed signed
#' statistic and p_two = P(|T| >= |t|): P(T >= t) = p_two / 2 when t > 0 and 1 - p_two / 2 when t < 0,
#' exactly; so each class's reference distribution and df carry over, p_greater + p_less = 1 and
#' 2 min(p_greater, p_less) = p_two.
#' @keywords internal
#' @noRd
edi_one_sided_pval_from_signed = function(p_two, direction, alternative) {
	p_two = suppressWarnings(as.numeric(p_two)[1L])
	direction = suppressWarnings(as.numeric(direction)[1L])
	if (identical(alternative, "two.sided")) return(p_two)
	if (length(p_two) != 1L || !is.finite(p_two) || length(direction) != 1L || is.na(direction)) return(NA_real_)
	p_two = min(1, max(0, p_two))
	toward = if (identical(alternative, "greater")) direction >= 0 else direction <= 0
	if (toward) p_two / 2 else 1 - p_two / 2
}

#' A one-sided call on a class whose 1.0.x p-values combine the model test with a design-based Wald
#' test (InferenceCountPoisson: the larger of the two two-sided p-values) is refused: the combination
#' has no single signed statistic (an owner ruling is pending on the one-sided rule, see the family
#' report).
#' @keywords internal
#' @noRd
edi_unified_refuse_one_sided_combined = function(self, private, spec, alternative) {
	if (!is.function(private$design_conservative_pval)) return(invisible(NULL))
	edi_unified_raise(self, spec$family, "one_sided_not_supported",
		why = sprintf("alternative = \"%s\" with %s: this class combines the model test with a design-based Wald test (the larger two-sided p-value), which has no single signed statistic",
			alternative, format(spec)), label = "a one-sided p-value")
}

#' Apply the likelihood-test variance of an edi_asymp() call (DECISION-v1.1.0-TODO-299k,
#' v1.1.0-TODO-174) to the object for the duration of `fn()`, restoring the stored value afterwards.
#' @keywords internal
#' @noRd
edi_unified_with_lik_variance = function(self, private, variance, fn) {
	if (!(is.character(variance) && length(variance) == 1L && variance %in% EDI_LIKELIHOOD_TEST_VARIANCES) ||
			!is.function(self$set_likelihood_test_variance)) return(fn())
	prev = private$likelihood_test_variance %||% EDI_LIKELIHOOD_TEST_VARIANCES[1L]
	if (identical(prev, variance)) return(fn())
	self$set_likelihood_test_variance(variance)
	on.exit(self$set_likelihood_test_variance(prev), add = TRUE)
	fn()
}

#' The likelihood-test variances a class supports: the class-support table's
#' `likelihood_test_variances` when the generator records it, else the class's own gate
#' (supports_robust_likelihood_tests(), today InferenceCountHurdlePoisson and
#' InferenceCountZeroInflatedPoisson).
#' @keywords internal
#' @noRd
edi_unified_lik_variance_support = function(inf, support) {
	if (!is.null(support$likelihood_test_variances)) return(support$likelihood_test_variances)
	priv = inf$.__enclos_env__$private
	robust = is.function(priv$supports_robust_likelihood_tests) &&
		isTRUE(tryCatch(priv$supports_robust_likelihood_tests(), error = function(e) FALSE))
	c(EDI_LIKELIHOOD_TEST_VARIANCES[1L], if (robust) "robust")
}

#' Diagnostics of a parametric-bootstrap LR interval: how each bound was found. The inversion first
#' evaluates the bootstrap p-value at the Wald bound and accepts that bound when the p-value is within
#' Monte Carlo tolerance of alpha (max(1 / (B + 1), sqrt(alpha (1 - alpha) / B)), at or below alpha), so
#' a bound equal to the Wald bound is a checked bootstrap root, not a fallback; `bound_note` says so.
#' @keywords internal
#' @noRd
edi_unified_lik_ratio_bootstrap_ci_diagnostics = function(private) {
	srch = private$cached_values$last_lik_ratio_bootstrap_ci_search
	if (is.null(srch)) return(list())
	src = srch$bound_source
	seeded = names(src)[!is.na(src) & startsWith(src, "wald_seed")]
	list(ci_bound_source = src,
		bound_note = if (length(seeded)) sprintf(paste0("the %s %s the Wald %s: the bootstrap p-value there was within Monte Carlo ",
			"tolerance (%.3g) of alpha, so the search accepted it without refining it"), paste(seeded, collapse = " and "),
			if (length(seeded) > 1L) "bounds are" else "bound is", if (length(seeded) > 1L) "bounds" else "bound", srch$pval_mc_tolerance))
}

#' The class's default likelihood-test variance, which variance = "auto" resolves to (DECISION-v1.1.0-TODO-174:
#' "robust" for InferenceCountHurdlePoisson, "model" elsewhere): the class-support table's
#' `likelihood_test_variance_default` when the generator records it, else the R6 class default of the
#' private field (never the object's stored value, so a call does not depend on earlier setter calls).
#' @keywords internal
#' @noRd
edi_unified_lik_variance_default = function(inf, support) {
	d = support$likelihood_test_variance_default
	if (is.character(d) && length(d) == 1L) return(d)
	ns = asNamespace("EDI")
	for (cl in class(inf)) {
		gen = get0(cl, envir = ns, inherits = FALSE)
		if (!inherits(gen, "R6ClassGenerator")) gen = get0(cl, envir = globalenv(), inherits = FALSE)
		if (!inherits(gen, "R6ClassGenerator")) next
		v = gen$private_fields$likelihood_test_variance
		if (is.character(v) && length(v) == 1L && v %in% EDI_LIKELIHOOD_TEST_VARIANCES) return(v)
	}
	EDI_LIKELIHOOD_TEST_VARIANCES[1L]
}

#' test_statistic() of a likelihood-test p-value (plan §3b, §6): the chi-square(1) statistic, its
#' signed root and df, from the likelihood-test cache (the value the p-value was computed from). When
#' the class computed the p-value its own way (no cache entry), the statistic is the chi-square(1)
#' quantile of that p-value and the sign comes from the estimate.
#' @keywords internal
#' @noRd
edi_unified_lik_test_statistic = function(self, private, test, delta, p_two) {
	st = if (is.function(private$get_likelihood_test_eval_entry)) tryCatch(edi_likelihood_test_statistic(private, delta, test), error = function(e) NULL)
	name = switch(test, score = "score", gradient = "gradient", lik_ratio = "LR", lik_ratio_bartlett_exact = , lik_ratio_bartlett_approx = ,
		lik_ratio_bartlett = "LR (Bartlett-corrected)", test)
	p_two = suppressWarnings(as.numeric(p_two)[1L])
	if (!is.null(st) && is.finite(p_two) && abs(stats::pchisq(st$statistic, df = 1, lower.tail = FALSE) - p_two) > 1e-8 * max(1, p_two)) st = NULL
	if (is.null(st)) {
		if (!is.finite(p_two)) return(NULL)
		stat = stats::qchisq(p_two, df = 1, lower.tail = FALSE)
		est = tryCatch(as.numeric(self$compute_estimate())[1L], error = function(e) NA_real_)
		st = list(statistic = stat, signed_root = if (test %in% EDI_LIKELIHOOD_SIGNED_ROOT_TESTING_TYPES) edi_signed_root(stat, est - delta) else NA_real_, df = 1)
	}
	list(statistic = st$statistic, df = 1, name = name, reference = "chisq",
		signed_root = if (test %in% EDI_LIKELIHOOD_SIGNED_ROOT_TESTING_TYPES) st$signed_root else NULL)
}

#' The Wald standard error the class computes today (s_beta_hat_T after a full fit, else
#' get_standard_error()).
#' @keywords internal
#' @noRd
edi_unified_wald_se = function(self, private) {
	self$compute_estimate(estimate_only = FALSE)
	se = private$cached_values$s_beta_hat_T
	if (is.null(se) && is.function(private$get_standard_error)) se = tryCatch(private$get_standard_error(), error = function(e) NULL)
	se = suppressWarnings(as.numeric(se))
	if (length(se) != 1L) NA_real_ else se
}

#' test_statistic() of a Wald p-value: z or t = (estimate - delta) / SE with its df, from the fit the
#' p-value used (the jackknife summary for the jackknife-Wald). NULL when unavailable or when it does
#' not reproduce the class's two-sided p-value `p_two` (a class that tests on another scale or combines
#' tests), so a reported statistic always matches its p-value.
#' @keywords internal
#' @noRd
edi_unified_wald_statistic = function(self, private, jk, a, delta, run, p_two = NULL) {
	if (jk) {
		js = tryCatch(run(function() private$compute_jackknife_summary(unit = private$normalize_jackknife_unit(a$se$args$unit))), error = function(e) NULL)
		est = suppressWarnings(as.numeric(js$estimate)[1L]); se = suppressWarnings(as.numeric(js$std_error)[1L])
		df = suppressWarnings(as.numeric(js$df)[1L])
	} else {
		cv = private$cached_values
		est = suppressWarnings(as.numeric(cv$beta_hat_T)[1L]); se = suppressWarnings(as.numeric(cv$s_beta_hat_T)[1L])
		df = suppressWarnings(as.numeric(cv$df)[1L])
	}
	if (!(length(est) == 1L && length(se) == 1L && is.finite(est) && is.finite(se) && se > 0)) return(NULL)
	finite_df = length(df) == 1L && is.finite(df)
	z = (est - delta) / se
	p_two = suppressWarnings(as.numeric(p_two)[1L])
	if (length(p_two) == 1L && is.finite(p_two)) {
		p_z = if (finite_df) 2 * stats::pt(-abs(z), df = df) else 2 * stats::pnorm(-abs(z))
		if (abs(p_z - p_two) > 1e-6 * max(1e-3, p_two)) return(NULL)
	}
	list(statistic = z, df = if (finite_df) df else Inf, name = if (finite_df) "t" else "z",
		reference = if (finite_df) "t" else "normal")
}

# ---- analytic procedures that need a data condition (plan §4c named predicates, §5) -------------------
# EDI_INFERENCE_ANALYTIC_DATA_REQUIREMENTS (inference_class_registry.R): the Wald test and the class's own
# asymptotic test of InferenceSurvivalKMDiff / InferenceSurvivalRestrictedMeanDiff need right-censored
# data. On left- or interval-censored data their 1.0.x compute_asymp_*() returned the nonparametric
# bootstrap: procedure = "auto" resolves to edi_bootstrap() there (procedure_used() says so), and an
# explicit edi_wald() (class SE) or edi_asymp(test = "native") is refused here.

#' Named predicate no_interval_censoring: the object's response has no left- or interval-censored rows.
#' @keywords internal
#' @noRd
edi_unified_predicate_no_interval_censoring = list(
	doc = "a response with no left- or interval-censored rows (a Turnbull NPMLE contrast has no analytic standard error)",
	fn = function(inf, value) !isTRUE(inf$.__enclos_env__$private$has_general_censoring))

#' The class's analytic-procedure requirement: the registry entry of the class or of its nearest
#' registered ancestor (user and test subclasses). NULL when the class has none.
#' @keywords internal
#' @noRd
edi_unified_analytic_requirement = function(inf, support = NULL) {
	for (cl in class(inf)) {
		e = EDI_INFERENCE_ANALYTIC_DATA_REQUIREMENTS[[cl]]
		if (!is.null(e)) return(e)
	}
	NULL
}

#' The data-dependent default procedure of a verb (plan §5: "auto" reproduces the 1.0.x default): when
#' the class's analytic requirement fails on this object's data, list(spec, control) with the procedure
#' the 1.0.x compute_asymp_*() returned and the edi_control() values it passed; else NULL (the
#' class-support table's default_procedure / default_se_procedure applies). Called by
#' edi_unified_default_procedure() (unified_api_registry.R).
#' @keywords internal
#' @noRd
edi_unified_data_default_procedure = function(inf, verb, support = NULL) {
	unmet = edi_unified_analytic_requirement_unmet(inf, support)
	if (is.null(unmet)) return(NULL)
	list(spec = edi_as_spec(unmet$otherwise), control = unmet$control %||% list())
}

#' The unmet requirement of an analytic call on this object (its data), or NULL when it is met or the
#' class has none.
#' @keywords internal
#' @noRd
edi_unified_analytic_requirement_unmet = function(inf, support) {
	req = edi_unified_analytic_requirement(inf, support)
	if (is.null(req)) return(NULL)
	pred = get(req$requires, envir = EDI_UNIFIED_PREDICATES, inherits = FALSE)
	if (isTRUE(pred$fn(inf, NULL))) NULL else c(req, list(doc = pred$doc))
}

#' Refuse an explicit analytic call whose data requirement fails, naming the supported alternatives:
#' the procedure "auto" resolves to there (the 1.0.x compute_asymp_*() result) and, where the class has
#' the jackknife, the jackknife-Wald.
#' @keywords internal
#' @noRd
edi_unified_refuse_analytic_unmet = function(inf, family, verb, spec, unmet, support) {
	alt = paste0(EDI_UNIFIED_FAMILY_SCHEMA[[edi_as_spec(unmet$otherwise)$family]]$constructor, "()")
	jk = if (identical(family, "wald") && edi_unified_has_capability(inf, "jackknife")) "edi_wald(se = edi_jackknife())"
	edi_unified_raise(inf, family, paste0(unmet$requires, "_not_met"),
		why = sprintf("%s for compute_%s() on this object's data: it needs %s. Supported here: %s (what procedure = \"auto\" resolves to on these data, the 1.0.x compute_asymp_*() result)%s",
			format(spec), verb, unmet$doc, alt, if (!is.null(jk)) paste0(", ", jk) else ""),
		label = paste0("this ", EDI_UNIFIED_FAMILY_SCHEMA[[family]]$label %||% family, " procedure"))
}

#' Mark resolved arguments as depending on the object's data (a class with an analytic data
#' requirement), so the family's design_free hook keeps the resolution out of the cross-object cache
#' (edi_unified_validate_cached(): that cache is keyed on the class, design class and response type,
#' not on the censoring type).
#' @keywords internal
#' @noRd
edi_unified_mark_data_dependent = function(a, inf, support) {
	if (!is.null(edi_unified_analytic_requirement(inf, support))) attr(a, "edi_data_dependent") = TRUE
	a
}

edi_unified_info_source = function(self) {
	if (!is.function(self$get_information_source_used)) return(list())
	list(information_source_used = tryCatch(self$get_information_source_used(), error = function(e) NULL))
}

# ---- edi_wald() ---------------------------------------------------------------------------------------

edi_register_unified_family("wald",
	schema = list(
		constructor = "edi_wald", label = "Wald", verbs = c("se", "pval", "ci"),
		args = list(
			se = edi_schema_arg("choice", EDI_UNIFIED_SE_VALUES, aliases = EDI_UNIFIED_SE_ALIASES, object_ok = TRUE,
				doc = "standard error; an edi_jackknife() spec is accepted and means \"jackknife\" with that unit"),
			df = edi_schema_arg("choice", c("class_default", "bell_mccaffrey", "imbens_kolesar", "clusters", "residual", "normal"),
				number_ok = TRUE, lower = 0, doc = "reference distribution degrees of freedom; a positive number or Inf"),
			information = edi_schema_arg("choice", EDI_UNIFIED_INFORMATION_ARG_VALUES, resolved_only = "not_applicable",
				doc = "information matrix")
		),
		check = function(out, where) {
			if (inherits(out$se, "edi_spec") && !identical(out$se$family, "jackknife")) {
				edi_stop_invalid_argument(where, "se", out$se, "an edi_jackknife() spec", "Only an edi_jackknife() spec is accepted as `se`.")
			}
		}
	),
	hooks = list(
		# Wald with a jackknife SE is today's jackknife-Wald procedure: it needs the jackknife.
		capability = function(verb, mode, spec) if (inherits(spec$args$se, "edi_spec")) "jackknife" else "wald",
		supported_values = function(arg, ctx) switch(arg,
			se = ctx$support$wald_se_types, df = ctx$support$wald_df_types, information = ctx$info_vals, NULL),
		resolve = function(ctx) {
			a = ctx$args; is_auto = ctx$is_auto
			if (is_auto(a$se)) a$se = "class_default"
			if (identical(a$se, "jackknife")) a$se = edi_jackknife()
			if (inherits(a$se, "edi_spec")) a$se = edi_resolve_spec(ctx$inf, a$se, "se", ctx$support, ctx$estimand)
			if (is_auto(a$df)) a$df = "class_default"
			if (is_auto(a$information)) a$information = ctx$info_default()
			list(args = edi_unified_mark_data_dependent(a, ctx$inf, ctx$support), seed_needed = FALSE,
				method = if (identical(ctx$verb, "ci")) "compute_wald_confidence_interval" else "compute_wald_two_sided_pval")
		},
		# The class SE needs the class's analytic data requirement (EDI_INFERENCE_ANALYTIC_DATA_REQUIREMENTS);
		# the jackknife-Wald does not.
		post_validate = function(inf, spec, verb, support) {
			if (inherits(spec$args$se, "edi_spec")) return(invisible(NULL))
			unmet = edi_unified_analytic_requirement_unmet(inf, support)
			if (!is.null(unmet)) edi_unified_refuse_analytic_unmet(inf, "wald", verb, spec, unmet, support)
		},
		# plan §4b: every Wald test (every SE type, the jackknife-Wald) has the signed z / t statistic.
		one_sided = function(spec, support, ...) TRUE,
		estimate_type_rule = function(inf, spec, verb, et, info) {
			if (isTRUE(info$supplies_se) && !inherits(spec$args$se, "edi_spec")) return(NULL)
			edi_estimate_type_condition(inf, c("edi_estimate_type_wald_unsupported", "edi_estimate_type_procedure_unsupported"),
				sprintf("%s: %s is not available under estimate_type = \"%s\": that type has no standard error of its own (class registry).",
					class(inf)[1L], format(spec), et), et, procedure = format(spec))
		},
		call_state = function(self, call, st) {
			# An explicit information choice runs the asymptotic method under testing_type = "wald", the 1.0.x
			# path that honours set_information_preference().
			if (!inherits(call$spec$args$se, "edi_spec") && isTRUE(call$spec$args$information %in% c("fisher", "observed"))) st$testing_type = "wald"
			st
		},
		old_args = function(ctx) ctx$scalar,
		dispatch = function(ctx) {
			self = ctx$self; private = ctx$private; call = ctx$call; a = ctx$a; verb = ctx$verb; run = ctx$run
			jk = inherits(a$se, "edi_spec")
			old_delta = call$old_delta %||% call$delta
			value = if (identical(verb, "se")) {
				if (jk) run(function() self$compute_jackknife_std_error(unit = a$se$args$unit))
				else run(function() edi_unified_wald_se(self, private))
			} else if (jk) {
				run(function() if (identical(verb, "ci")) self$compute_jackknife_wald_confidence_interval(alpha = call$alpha, unit = a$se$args$unit)
					else self$compute_jackknife_wald_two_sided_pval(delta = old_delta, unit = a$se$args$unit))
			} else if (a$information %in% c("fisher", "observed")) {
				run(function() if (identical(verb, "ci")) self$compute_asymp_confidence_interval(alpha = call$alpha) else self$compute_asymp_two_sided_pval(delta = old_delta))
			} else {
				ctx$old()
			}
			statistic = NULL
			if (identical(verb, "pval")) {
				alt = call$alternative %||% "two.sided"
				# The class's own signed statistic first (family d's protocol, unified_api_family_exact_jackknife.R):
				# the model-free classes' Wald tests and the jackknife-Wald (which refuses one-sided p-values on
				# classes that compute it on their own scale); else the generic rule below.
				own = if (jk) run(function() edi_unified_jackknife_wald_pval(self, private, old_delta, a$se$args$unit, alt))
					else run(function() edi_unified_class_procedure_pval(self, private, "wald", old_delta, alt))
				if (!is.null(own)) {
					statistic = own$statistic
					if (!identical(alt, "two.sided")) value = own$value
				} else {
					statistic = edi_unified_wald_statistic(self, private, jk, a, old_delta, run, value)
					if (!identical(alt, "two.sided")) {
						edi_unified_refuse_one_sided_combined(self, private, call$spec, alt)
						direction = if (!is.null(statistic)) statistic$statistic else
							run(function() tryCatch(as.numeric(self$compute_estimate())[1L], error = function(e) NA_real_)) - old_delta
						value = edi_one_sided_pval_from_signed(value, direction, alt)
					}
				}
			}
			list(value = value, statistic = statistic, diagnostics = edi_unified_info_source(self))
		},
		draws_plan = function(call) {
			a = call$spec$args
			if (inherits(a$se, "edi_spec")) list("approximate_jackknife_distribution_beta_hat_T", list(unit = a$se$args$unit))
		},
		design_free = function(spec) !inherits(spec$args$se, "edi_spec") && !isTRUE(attr(spec$args, "edi_data_dependent", exact = TRUE))
	),
	shorthands = list(wald = list("wald")),
	predicates = list(no_interval_censoring = edi_unified_predicate_no_interval_censoring)
)

#' Procedure specifications for the unified inference verbs
#'
#' Each constructor names one procedure family and its tuning (unified_procedure_api.md §4 and §4a,
#' v1.1.0-TODO-299). Every argument is validated against the package's family schema; whether a given
#' inference class supports a value is checked against the class registry when the verb runs.
#' \code{"auto"} values are resolved deterministically by the verb and recorded in the result (see
#' \code{procedure_used()}).
#'
#' @param se Standard error: \code{"auto"}, \code{"class_default"} (the class's own SE today),
#'   \code{"jackknife"} or an \code{edi_jackknife()} spec, \code{"bootstrap"}, or one of the
#'   v1.1.0-TODO-294 HC / CR names (legal, not yet supported by any class).
#' @param df Degrees of freedom: \code{"auto"}, \code{"class_default"}, a named rule or a number.
#' @param information \code{"auto"}, \code{"adaptive"} (1.0.x \code{information_preference = "auto"}),
#'   \code{"fisher"} or \code{"observed"}.
#' @return An object of class \code{edi_spec}.
#' @export
edi_wald = function(se = "auto", df = "auto", information = "auto") {
	edi_new_spec("wald", edi_spec_args_from_frame(formals(sys.function()), environment()))
}

# ---- edi_asymp() ---------------------------------------------------------------------------------------

edi_register_unified_family("asymp",
	schema = list(
		constructor = "edi_asymp", label = "asymptotic test", verbs = c("pval", "ci"),
		args = list(
			test = EDI_UNIFIED_ASYMP_TEST_ARG,
			information = edi_schema_arg("choice", EDI_UNIFIED_INFORMATION_ARG_VALUES, resolved_only = "not_applicable", verbs = c("pval", "ci")),
			B = edi_schema_arg("count", lower = 1, verbs = c("pval", "ci"), resolved_only = "not_applicable",
				doc = "draws for the approximate Bartlett factor (lik_ratio_bartlett, lik_ratio_bartlett_approx only)"),
			seed = edi_schema_arg("seed", verbs = c("pval", "ci")),
			# DECISION-v1.1.0-TODO-299k: 1.0.x set_likelihood_test_variance(); "robust" where the class supports
			# it (edi_unified_lik_variance_support()), for the score, gradient and LR tests only.
			variance = edi_schema_arg("choice", EDI_UNIFIED_LIK_VARIANCE_ARG_VALUES, verbs = c("pval", "ci"), resolved_only = "not_applicable",
				doc = "variance of the likelihood test statistic: \"model\" or \"robust\" (v1.1.0-TODO-174)")
		)
	),
	hooks = list(
		mode = function(spec) if (spec$args$test %in% EDI_UNIFIED_LIKELIHOOD_TESTS) "likelihood" else "native",
		capability = function(verb, mode, spec) if (identical(mode, "likelihood")) "likelihood_tests" else "wald",
		supported_values = function(arg, ctx) switch(arg,
			information = ctx$info_vals,
			test = {
				tt = setdiff(ctx$testing_types %||% character(), "wald")
				if (!("likelihood_tests" %in% ctx$caps)) tt = character()
				c(tt, if (any(grepl("^lik_ratio_bartlett", tt))) "lik_ratio_bartlett",
					if (isTRUE(ctx$support$asymp_native)) "native", if (isTRUE(ctx$support$has_log_rank_test)) "log_rank")
			},
			variance = edi_unified_lik_variance_support(ctx$inf, ctx$support),
			NULL),
		resolve = function(ctx) {
			a = ctx$args; is_auto = ctx$is_auto; verb = ctx$verb; ci = identical(verb, "ci")
			if (is_auto(a$test)) {
				tt = edi_unified_supported_values(ctx$inf, ctx$support, ctx$spec, "test", verb, ctx$estimand)
				a$test = if ("lik_ratio" %in% tt) "lik_ratio" else if ("score" %in% tt) "score" else if ("native" %in% tt) "native" else
					if ("log_rank" %in% tt) "log_rank" else "unresolved"
			}
			test = a$test
			method = if (identical(test, "log_rank")) "compute_asymp_log_rank_two_sided_pval_for_treatment_effect"
				else if (identical(test, "lik_ratio_bartlett")) if (ci) "compute_lik_ratio_bartlett_confidence_interval" else "compute_lik_ratio_bartlett_two_sided_pval"
				else if (identical(test, "lik_ratio_bartlett_approx")) if (ci) "compute_lik_ratio_bartlett_approx_confidence_interval" else "compute_lik_ratio_bartlett_approx_two_sided_pval"
				else if (ci) "compute_asymp_confidence_interval" else "compute_asymp_two_sided_pval"
			not_lik = test %in% EDI_UNIFIED_ASYMP_TEST_ARG$not_likelihood
			if (is_auto(a$information)) a$information = if (not_lik) "not_applicable" else ctx$info_default()
			# The variance applies to the signed-root tests only (the Bartlett factors and the native tests ignore it).
			if (is_auto(a$variance)) a$variance = if (test %in% EDI_LIKELIHOOD_SIGNED_ROOT_TESTING_TYPES) edi_unified_lik_variance_default(ctx$inf, ctx$support) else "not_applicable"
			seed_needed = TRUE
			if (test %in% EDI_UNIFIED_BARTLETT_MC_TESTS) {
				if (is_auto(a$B)) a$B = as.integer(ctx$method_default(method, "B") %||% 99L)
			} else {
				a$B = "not_applicable"; a$seed = "not_applicable"; seed_needed = FALSE
			}
			list(args = edi_unified_mark_data_dependent(a, ctx$inf, ctx$support), seed_needed = seed_needed, method = method)
		},
		post_validate = function(inf, spec, verb, support) {
			if (identical(spec$args$test, "unresolved")) edi_unified_refuse(inf, "asymp", verb, "test", "auto", character(), "asymp_no_test_available")
			# The class's own asymptotic test needs the class's analytic data requirement (registry
			# EDI_INFERENCE_ANALYTIC_DATA_REQUIREMENTS), as the Wald test does.
			if (identical(spec$args$test, "native")) {
				unmet = edi_unified_analytic_requirement_unmet(inf, support)
				if (!is.null(unmet)) edi_unified_refuse_analytic_unmet(inf, "asymp", verb, spec, unmet, support)
			}
			if (identical(spec$args$variance, "robust") && !(spec$args$test %in% EDI_LIKELIHOOD_SIGNED_ROOT_TESTING_TYPES)) {
				edi_unified_refuse(inf, "asymp", verb, "variance", "robust", EDI_LIKELIHOOD_TEST_VARIANCES[1L], "asymp_variance_not_supported")
			}
		},
		# plan §4b: one-sided for the signed roots of the score, gradient and LR tests; the Bartlett variants
		# (no signed analogue: v2.0.0-TODO-11, r*) and the native / log-rank tests are refused.
		# The native / log-rank tests are the model-free class tests' own (family d's class files): the class gives
		# the signed statistic (private$unified_one_sided_pval()), else the call is refused at dispatch.
		one_sided = function(spec, support, ...) spec$args$test %in% c(EDI_LIKELIHOOD_SIGNED_ROOT_TESTING_TYPES, EDI_UNIFIED_ASYMP_TEST_ARG$not_likelihood),
		estimate_type_rule = function(inf, spec, verb, et, info) {
			if (spec$args$test %in% EDI_UNIFIED_LIKELIHOOD_TESTS) return(NULL)
			if (isTRUE(info$supplies_se)) return(NULL)
			edi_estimate_type_condition(inf, c("edi_estimate_type_wald_unsupported", "edi_estimate_type_procedure_unsupported"),
				sprintf("%s: %s is not available under estimate_type = \"%s\": that type has no standard error of its own (class registry).",
					class(inf)[1L], format(spec), et), et, procedure = format(spec))
		},
		ignores_estimate_type = function(spec) spec$args$test %in% EDI_UNIFIED_LIKELIHOOD_TESTS,
		call_state = function(self, call, st) {
			test = call$spec$args$test
			if (identical(test, "native") && is.function(self$get_testing_type)) st$testing_type = "wald"
			else if (test %in% setdiff(EDI_UNIFIED_LIKELIHOOD_TESTS, EDI_UNIFIED_ASYMP_TEST_ARG$named_method)) st$testing_type = test
			st
		},
		old_args = function(ctx) {
			x = ctx$scalar
			if (ctx$a$test %in% EDI_UNIFIED_BARTLETT_MC_TESTS) x = ctx$add(x, "B", ctx$a$B, ctx$ex("B"))
			# edi_numerics(root_tolerance) (DECISION-v1.1.0-TODO-299k): the root tolerance of a class's own
			# asymptotic interval whose 1.0.x method takes one as `pval_epsilon` (today
			# InferenceIncidMiettinenNurminenRiskDiff: the score-test inversion of mn_ci_cpp(), default 1e-7).
			# "auto" leaves the method's own default.
			if (identical(ctx$verb, "ci") && identical(ctx$a$test, "native") &&
					"pval_epsilon" %in% names(ctx$support$method_defaults[[ctx$method]] %||% list())) {
				x = ctx$add(x, "pval_epsilon", ctx$numerics$root_tolerance, !is.null(ctx$numerics$root_tolerance))
			}
			x
		},
		dispatch = function(ctx) {
			self = ctx$self; private = ctx$private; call = ctx$call; verb = ctx$verb; test = ctx$a$test; run = ctx$run
			old_delta = call$old_delta %||% call$delta
			alt = call$alternative %||% "two.sided"
			if (identical(verb, "pval") && !identical(alt, "two.sided") && !(test %in% EDI_UNIFIED_ASYMP_TEST_ARG$not_likelihood)) {
				edi_unified_refuse_one_sided_combined(self, private, call$spec, alt)
			}
			# DECISION-v1.1.0-TODO-299k: the call's variance, applied for the call only
			with_var = function(fn) edi_unified_with_lik_variance(self, private, ctx$a$variance, fn)
			value = if (test %in% c("native", "log_rank", "lik_ratio_bartlett", "lik_ratio_bartlett_approx")) {
				ctx$old()
			} else {
				named = switch(test, score = "score", gradient = "gradient", lik_ratio = "lik_ratio",
					lik_ratio_bartlett_exact = "lik_ratio_bartlett_exact", NULL)
				if (!is.null(named)) {
					m = paste0("compute_", named, if (identical(verb, "ci")) "_confidence_interval" else "_two_sided_pval")
					run(function() with_var(function() edi_unified_call_old(self, m, if (identical(verb, "ci")) list(alpha = call$alpha) else list(delta = old_delta), ctx$support)))
				} else {
					run(function() with_var(function() if (identical(verb, "ci")) self$compute_asymp_confidence_interval(alpha = call$alpha) else self$compute_asymp_two_sided_pval(delta = old_delta)))
				}
			}
			statistic = NULL
			if (identical(verb, "pval") && test %in% EDI_UNIFIED_ASYMP_TEST_ARG$not_likelihood) {
				own = run(function() edi_unified_class_procedure_pval(self, private, test, old_delta, alt))
				if (!is.null(own)) {
					statistic = own$statistic
					if (!identical(alt, "two.sided")) value = own$value
				} else if (!identical(alt, "two.sided")) {
					edi_unified_refuse_one_sided(self, "asymp", sprintf("%s has no signed statistic for edi_asymp(test = \"%s\")", class(self)[1L], test))
				}
			} else if (identical(verb, "pval")) {
				# test_statistic(), and the signed root a one-sided p-value is the tail of (plan §4b)
				tt = if (identical(test, "lik_ratio_bartlett")) {
					if (isTRUE(tryCatch(private$supports_bartlett_likelihood_ratio_exact(), error = function(e) FALSE))) "lik_ratio_bartlett_exact" else "lik_ratio_bartlett_approx"
				} else test
				statistic = run(function() edi_unified_lik_test_statistic(self, private, tt, old_delta, value))
				if (!identical(alt, "two.sided")) value = edi_one_sided_pval_from_signed(value, statistic$signed_root %||% NA_real_, alt)
			}
			list(value = value, statistic = statistic, diagnostics = edi_unified_info_source(self))
		},
		design_free = function(spec) !(spec$args$test %in% EDI_UNIFIED_BARTLETT_MC_TESTS) && !isTRUE(attr(spec$args, "edi_data_dependent", exact = TRUE))
	),
	shorthands = list(asymp = list("asymp"), score = list("asymp", test = "score"), gradient = list("asymp", test = "gradient"),
		lik_ratio = list("asymp", test = "lik_ratio"), lik_ratio_bartlett = list("asymp", test = "lik_ratio_bartlett"),
		lik_ratio_bartlett_approx = list("asymp", test = "lik_ratio_bartlett_approx"),
		lik_ratio_bartlett_exact = list("asymp", test = "lik_ratio_bartlett_exact"),
		log_rank = list("asymp", test = "log_rank"), native = list("asymp", test = "native"))
)

#' @rdname edi_wald
#' @param test Likelihood test: \code{"auto"}, \code{"score"}, \code{"gradient"}, \code{"lik_ratio"},
#'   the Bartlett variants, \code{"native"} (the class's own asymptotic test) or \code{"log_rank"}.
#' @param B Number of resampling draws (\code{"auto"}: today's default for the method).
#' @param seed \code{"auto"} (the object's seed) or an integer.
#' @param variance Variance the score, gradient and likelihood-ratio tests are calibrated with
#'   (1.0.x \code{set_likelihood_test_variance()}): \code{"model"} (model-based information) or
#'   \code{"robust"} (the sandwich variance at the null-restricted fit: Kent 1982, Boos 1992), where the
#'   class supports it (today \code{InferenceCountHurdlePoisson} and
#'   \code{InferenceCountZeroInflatedPoisson}). \code{"auto"} is the class default (\code{"robust"}
#'   for \code{InferenceCountHurdlePoisson}, \code{"model"} elsewhere). The Bartlett-corrected and the
#'   native tests ignore it (it resolves to \code{"not_applicable"}) and refuse \code{"robust"}.
#' @details \strong{One-sided p-values} (\code{compute_pval(alternative = "greater" / "less")}):
#'   \code{edi_wald()} uses the signed z or t statistic, \code{edi_asymp()} the signed roots of the
#'   score, gradient and likelihood-ratio statistics (positive when the estimate lies above
#'   \code{delta}), so \code{p_greater + p_less = 1} and twice the smaller is the two-sided p-value;
#'   \code{edi_param_bootstrap()} the single tail of the parametric-bootstrap distribution of the signed
#'   likelihood-ratio root (\code{statistic = "lik_ratio"}) or of the reflected estimate
#'   (\code{statistic = "estimate"}). The Bartlett-corrected tests refuse one-sided p-values (the
#'   correction does not fix the signed root's one-sided error), as do classes whose p-values combine
#'   the model test with a design-based Wald test (\code{InferenceCountPoisson}). The model-free
#'   classes' Wald and native / log-rank tests and the jackknife-Wald use the class's own signed
#'   statistic; a class that computes its jackknife-Wald p-value on its own scale refuses.
#'   \code{test_statistic()} of these p-values gives the statistic, its df and the signed root.
#' @export
edi_asymp = function(test = "auto", information = "auto", B = "auto", seed = "auto", variance = "auto") {
	edi_new_spec("asymp", edi_spec_args_from_frame(formals(sys.function()), environment()))
}

# ---- edi_param_bootstrap() -----------------------------------------------------------------------------

edi_register_unified_family("param_bootstrap",
	schema = list(
		constructor = "edi_param_bootstrap", label = "parametric bootstrap", verbs = c("pval", "ci"),
		args = list(
			statistic = edi_schema_arg("choice", c("lik_ratio", "estimate"), default = "lik_ratio", verbs = c("pval", "ci", "estimate")),
			B = edi_schema_arg("count", lower = 1, verbs = c("pval", "ci", "estimate")),
			seed = edi_schema_arg("seed", verbs = c("pval", "ci", "estimate")),
			max_attempts_per_replicate = edi_schema_arg("count", lower = 1, default = 2L, verbs = c("pval", "ci", "estimate"))
		)
	),
	hooks = list(
		capability = function(verb, mode, spec) "parametric_likelihood_bootstrap",
		supported_values = function(arg, ctx) switch(arg, statistic = ctx$sch$statistic$values, NULL),
		# plan §4b: the tail of the signed LR root's (or the estimate's) parametric-bootstrap distribution.
		one_sided = function(spec, support, ...) TRUE,
		resolve = function(ctx) {
			a = ctx$args; verb = ctx$verb; ci = identical(verb, "ci")
			method = if (identical(a$statistic, "estimate")) {
				if (ci) "compute_param_bootstrap_confidence_interval" else if (identical(verb, "estimate")) "compute_param_bootstrap_estimate" else "compute_param_bootstrap_pval"
			} else if (identical(verb, "estimate")) "compute_param_bootstrap_estimate" else {
				if (ci) "compute_lik_ratio_bootstrap_confidence_interval" else "compute_lik_ratio_bootstrap_two_sided_pval"
			}
			if (ctx$is_auto(a$B)) a$B = as.integer(ctx$method_default(method, "B") %||% 199L)
			list(args = a, seed_needed = TRUE, method = method)
		},
		estimate_type_rule = function(inf, spec, verb, et, info) if (identical(spec$args$statistic, "lik_ratio")) NULL else "other",
		old_args = function(ctx) {
			x = c(ctx$scalar, list(show_progress = ctx$ctrl$show_progress))
			x = ctx$add(x, "min_number_usable_samples", ctx$ctrl$min_number_usable_samples, !is.null(ctx$ctrl$min_number_usable_samples))
			x = ctx$add(x, "B", ctx$a$B, ctx$ex("B"))
			x = ctx$add(x, "max_attempts_per_replicate", ctx$a$max_attempts_per_replicate, ctx$ex("max_attempts_per_replicate"))
			# edi_numerics(): the LR interval's root finding
			if (identical(ctx$verb, "ci") && identical(ctx$a$statistic, "lik_ratio")) {
				x = ctx$add(x, "root_tolerance", ctx$numerics$root_tolerance, !is.null(ctx$numerics$root_tolerance))
				x = ctx$add(x, "max_root_iterations", ctx$numerics$max_root_iterations, !is.null(ctx$numerics$max_root_iterations))
			}
			x
		},
		dispatch = function(ctx) {
			private = ctx$private; call = ctx$call
			alt = call$alternative %||% "two.sided"
			if (identical(ctx$verb, "ci") && identical(ctx$a$statistic, "lik_ratio")) {
				private$cached_values$last_lik_ratio_bootstrap_ci_search = NULL
				value = ctx$old()
				return(list(value = value, diagnostics = edi_unified_lik_ratio_bootstrap_ci_diagnostics(private)))
			}
			# statistic = "estimate": the result carries the replicate estimates the interval / p-value
			# used (the finite, non-extreme ones of the batch; DECISION-v1.1.0-TODO-299s), read from the
			# run's diagnostics before the call's isolation restores the object (family (e), 2026-12-06).
			est_stat = identical(ctx$a$statistic, "estimate")
			if (est_stat) private$cached_values$last_param_bootstrap_estimate_diagnostics = NULL
			est_draws = function() {
				if (!est_stat) return(NULL)
				reps = private$cached_values$last_param_bootstrap_estimate_diagnostics$replicate_estimates
				if (is.null(reps)) NULL else as.numeric(reps[is.finite(reps)])
			}
			if (!identical(ctx$verb, "pval")) {
				value = ctx$old()
				return(if (est_stat) list(value = value, draws = est_draws(),
					draws_note = "no parametric-bootstrap replicates were recorded") else list(value = value))
			}
			private$cached_values$last_param_bootstrap_statistic = NULL
			value = if (identical(alt, "two.sided")) ctx$old() else {
				if (identical(ctx$a$statistic, "lik_ratio")) edi_unified_refuse_one_sided_combined(ctx$self, private, call$spec, alt)
				edi_param_boot_with_alternative(private, alt, ctx$old)
			}
			out = list(value = value, statistic = private$cached_values$last_param_bootstrap_statistic)
			if (est_stat) {
				out["draws"] = list(est_draws())
				out$draws_note = "no parametric-bootstrap replicates were recorded"
			}
			out
		}
	),
	shorthands = list(param_bootstrap = list("param_bootstrap"))
)

#' @rdname edi_wald
#' @param statistic Parametric bootstrap statistic: \code{"lik_ratio"} or \code{"estimate"};
#'   randomization statistic: \code{"auto"}, \code{"estimate"}, \code{"score"}, \code{"studentized"}.
#' @param max_attempts_per_replicate Refit attempts per parametric-bootstrap replicate.
#' @export
edi_param_bootstrap = function(statistic = "lik_ratio", B = "auto", seed = "auto", max_attempts_per_replicate = 2L) {
	edi_new_spec("param_bootstrap", edi_spec_args_from_frame(formals(sys.function()), environment()))
}
