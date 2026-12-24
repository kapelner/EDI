# v1.1.0-TODO-299 Phase 2 family file (a): Wald, the asymptotic / likelihood tests and the parametric
# bootstrap. Owned by the Wald + likelihood family agent (R/dev_tests/unified_api_golden/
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
# The old methods and setters of this family (edi_asymp(test = ), the information argument,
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

# Refs: v1.1.0-TODO-299 Phase 3 follow-up
#' One procedure-NA warning per verb call: the p-value verbs compute the
#' value and then the statistic, each through the class's own procedure, and both can explain the same NA
#' (InferenceSurvivalKMDiff's edi_km_median_not_reached_warning came twice where 1.0.x warned once).
#' edi_unified_note_na_warnings() records the classes of the edi_procedure_na_warnings `fn()` raises (not
#' muffled); edi_unified_run_dedup_na_warnings() wraps a `run` so a warning of a recorded class is muffled.
#' @keywords internal
#' @noRd
edi_unified_note_na_warnings = function(seen, fn) {
	withCallingHandlers(fn(), edi_procedure_na_warning = function(w) seen$classes = c(seen$classes, class(w)[1L]))
}

edi_unified_run_dedup_na_warnings = function(run, seen) {
	force(run)
	function(fn) run(function() withCallingHandlers(fn(), edi_procedure_na_warning = function(w) {
		if (class(w)[1L] %in% seen$classes) invokeRestart("muffleWarning")
	}))
}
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

# Refs: DECISION-v1.1.0-TODO-299k; v1.1.0-TODO-174; v1.1.0-TODO-299
#' Apply the likelihood-test variance of an edi_asymp() call
#' for the duration of `fn()`, as the call's asymptotic context
#' (edi_enter_asymp_call_context(); the object stores no variance).
#' @keywords internal
#' @noRd
edi_unified_with_lik_variance = function(self, private, variance, fn) {
	if (!(is.character(variance) && length(variance) == 1L && variance %in% EDI_LIKELIHOOD_TEST_VARIANCES) ||
			!is.function(private$check_likelihood_test_variance_private)) return(fn())
	restore = edi_enter_asymp_call_context(private, likelihood_test_variance = variance)
	if (is.function(restore)) on.exit(restore(), add = TRUE)
	fn()
}

#' The likelihood-test variances a class supports: the class-support table's
#' `likelihood_test_variances` when the generator records it, else the class's own gate
#' (supports_robust_likelihood_tests(): the classes of EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES, v1.1.0-TODO-294 plan
#' TODO-25). Which tests of the class accept "robust" is that table's robust_tests (checked in post_validate).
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

# Refs: DECISION-v1.1.0-TODO-174
#' The class's default likelihood-test variance for `test`, which variance = "auto" resolves to: per test from
#' EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES where the class has an entry (v1.1.0-TODO-294 plan TODO-25), else the
#' class-support table's `likelihood_test_variance_default` when the generator records it, else the R6 class default
#' of the private field likelihood_test_variance_default (a class constant).
#' @keywords internal
#' @noRd
edi_unified_lik_variance_default = function(inf, support, test = NULL) {
	# v1.1.0-TODO-294 plan TODO-25: per class and test from EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES where the class has
	# an entry (inference_class_registry.R; a test it does not name resolves to "model")
	e = edi_lik_variance_entry(class(inf))
	if (!is.null(e) && !is.null(test)) {
		v = unname(e$likelihood_variance_default[test])
		return(if (length(v) == 1L && !is.na(v)) v else EDI_LIKELIHOOD_TEST_VARIANCES[1L])
	}
	d = support$likelihood_test_variance_default
	if (is.character(d) && length(d) == 1L) return(d)
	ns = asNamespace("EDI")
	for (cl in class(inf)) {
		gen = get0(cl, envir = ns, inherits = FALSE)
		if (!inherits(gen, "R6ClassGenerator")) gen = get0(cl, envir = globalenv(), inherits = FALSE)
		if (!inherits(gen, "R6ClassGenerator")) next
		v = gen$private_fields$likelihood_test_variance_default
		if (is.character(v) && length(v) == 1L && v %in% EDI_LIKELIHOOD_TEST_VARIANCES) return(v)
	}
	EDI_LIKELIHOOD_TEST_VARIANCES[1L]
}

#' v1.1.0-TODO-294 plan TODO-25: the variance a likelihood-test result used. A robust p-value that was NA fell
#' back to the model-based one (DECISION-v1.1.0-TODO-294d / 174b); the result then reports
#' variance_used = "model" and the reason. Empty for other tests and variances.
#' @keywords internal
#' @noRd
edi_unified_lik_variance_diagnostics = function(private, test, variance) {
	if (!identical(variance, "robust") || !(test %in% EDI_LIKELIHOOD_SIGNED_ROOT_TESTING_TYPES)) return(list())
	fb = private$cached_values$likelihood_test_variance_fallback
	reason = if (length(fb) && test %in% names(fb)) unname(fb[[test]]) else NULL
	if (is.null(reason)) return(list(variance_used = "robust"))
	list(variance_used = "model", variance_fallback_reason = paste0("the robust p-value was not available (", reason,
		"); the model-based p-value is reported"))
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
	# A class whose Wald SE is not the cached s_beta_hat_T names it (InferenceAllSimpleMeanDiffPooledVar: the
	# pooled SE its Wald CI / p-value use, while the shared mean-difference fit caches the unpooled one).
	if (is.function(private$wald_class_default_se)) {
		# the class's own warnings (e.g. InferenceIncidCMH's realized-imbalance warning) reach the caller
		se = private$wald_class_default_se()
		se = suppressWarnings(as.numeric(se))
		return(if (length(se) != 1L) NA_real_ else se)
	}
	se = private$cached_values$s_beta_hat_T
	if (is.null(se) && is.function(private$get_standard_error)) se = tryCatch(private$get_standard_error(), error = function(e) NULL)
	se = suppressWarnings(as.numeric(se))
	if (length(se) != 1L) NA_real_ else se
}

# ---- a missing, zero or non-finite SE gives NA with a reason (DECISION-v1.1.0-TODO-272d (b′)) -----------
# Every Wald-type path behind compute_se() / compute_pval() / compute_ci() (edi_wald() with the class SE
# or the jackknife SE, edi_asymp(test = "native")) returns an NA edi_result whose
# attr(, "nonestimable_reason") says why, never an error. The 1.0.x private get_standard_error() of
# InferenceAsymp (and the partial proportional-odds missing-SE methods) stop() on such an SE; those
# errors, and only those, are caught here (argument checks and refusals still raise).

EDI_UNIFIED_SE_UNAVAILABLE_ERROR_PATTERNS = c(
	"must implement get_standard_error\\(\\) to support Wald-type inference",
	"could not compute a finite model-based standard error")

#' Whether `e` is the 1.0.x "no usable standard error" error (and not a refusal or argument check).
#' @keywords internal
#' @noRd
edi_unified_is_se_unavailable_error = function(e) {
	if (inherits(e, c("edi_unsupported_procedure_error", "edi_unsupported_procedure", "edi_invalid_argument",
			"edi_estimate_type_not_supported", "edi_estimand_not_supported"))) return(FALSE)
	msg = conditionMessage(e)
	any(vapply(EDI_UNIFIED_SE_UNAVAILABLE_ERROR_PATTERNS, function(p) grepl(p, msg), logical(1)))
}

#' Why a standard error cannot be used ("standard error is zero" / "is not finite" / "is unavailable" /
#' "is negative"), or NULL when it is one finite positive number.
#' @keywords internal
#' @noRd
edi_unified_se_problem = function(se) {
	se = suppressWarnings(as.numeric(se))
	if (length(se) != 1L || (is.na(se) && !is.nan(se))) return("standard error is unavailable")
	if (!is.finite(se)) return("standard error is not finite")
	if (se == 0) return("standard error is zero")
	if (se < 0) return("standard error is negative")
	NULL
}

# Refs: v1.1.0-TODO-299 Phase 4 review
#' The nonestimable reason of a Wald-type NA: the SE problem, with the class's own diagnosis
#' (edi_wald_na_reason(), e.g. "no_outcome_variation_within_arms") in parentheses when it adds one. For a
#' jackknife SE (`jackknife = TRUE`) the diagnosis is the jackknife's recorded failure reason when there is one
#' (e.g. "jackknife_block_size_gt_one_not_supported", the reason its warning names).
#' @keywords internal
#' @noRd
edi_unified_se_reason = function(private, problem, est = NULL, se = NULL, jackknife = FALSE) {
	cv = private$cached_values
	if (isTRUE(jackknife)) {
		jr = cv$procedure_failure_reason$jackknife
		if (is.character(jr) && length(jr) == 1L && !is.na(jr) && nzchar(jr)) return(paste0(problem, " (", jr, ")"))
	}
	est = est %||% cv$beta_hat_T
	detail = tryCatch(edi_wald_na_reason(private, est, se %||% cv$s_beta_hat_T, cv$df %||% NA_real_), error = function(e) NULL)
	detail = if (is.character(detail) && length(detail) == 1L && !is.na(detail) &&
		!(detail %in% c("wald_standard_error_unavailable", "wald_standard_error_zero"))) detail else NULL
	if (is.null(detail)) problem else paste0(problem, " (", detail, ")")
}

#' Probe the SE a Wald-type value was formed from, without refitting: the jackknife SE (jackknife-Wald),
#' else the fit's cached SE, else the class's get_standard_error(). Returns list(est, se).
#' @keywords internal
#' @noRd
edi_unified_probe_wald_se = function(self, private, jk_unit = NULL, run = function(fn) fn()) {
	if (!is.null(jk_unit)) {
		# v1.1.0-TODO-299 (Phase 3 residue): the probe must not overwrite the reason the value's own call
		# recorded (e.g. the RR log-scale jackknife's "jackknife_original_risk_ratio_unavailable"): the generic
		# summary sees the estimate already flagged nonestimable and would re-cache its generic reason.
		cv0 = private$cached_values
		keep_reason = if (isTRUE(cv0$nonestimable)) cv0$nonestimable_reason
		js = tryCatch(suppressWarnings(run(function() private$compute_jackknife_summary(unit = private$normalize_jackknife_unit(jk_unit)))),
			error = function(e) NULL)
		if (!is.null(keep_reason)) private$cached_values$nonestimable_reason = keep_reason
		# the estimate is the fit's own (the jackknife summary's is NA whenever its SE is)
		est = suppressWarnings(as.numeric(private$cached_values$beta_hat_T)[1L])
		if (!length(est) || is.na(est)) est = suppressWarnings(as.numeric(js$estimate)[1L])
		return(list(est = est, se = suppressWarnings(as.numeric(js$std_error)[1L])))
	}
	cv = private$cached_values
	se = cv$s_beta_hat_T
	if (is.null(se) && is.function(private$get_standard_error)) {
		se = tryCatch(suppressWarnings(private$get_standard_error()), error = function(e) NA_real_)
	}
	list(est = suppressWarnings(as.numeric(cv$beta_hat_T)[1L]), se = suppressWarnings(as.numeric(se)))
}

#' Run a Wald-type value computation `fn()` (a p-value or an interval) under the missing-SE rule. Returns
#' list(value, nonest, se_error): on the 1.0.x missing-SE error, the NA the 1.0.x overrides returned
#' (warned once per call through edi_wald_na_explained()) with se_error = TRUE; on an all-NA value from
#' a finite estimate whose SE is unusable, that value with the SE reason; otherwise the value, nonest NULL.
#' @keywords internal
#' @noRd
edi_unified_wald_na_guard = function(self, private, verb, alpha, fn, jk_unit = NULL, run = function(f) f()) {
	se_error = FALSE
	value = tryCatch(fn(), error = function(e) {
		if (!edi_unified_is_se_unavailable_error(e)) stop(e)
		se_error <<- TRUE
		NULL
	})
	v = suppressWarnings(as.numeric(value))
	if (!se_error && length(v) && !all(is.na(v))) return(list(value = value, nonest = NULL, se_error = FALSE))
	pr = edi_unified_probe_wald_se(self, private, jk_unit, run)
	if (se_error) {
		value = edi_wald_na_explained(self, private, pr$est, pr$se, alpha = if (identical(verb, "ci")) alpha, df = private$cached_values$df %||% NA_real_)
	}
	est_ok = length(pr$est) == 1L && isTRUE(is.finite(pr$est))
	problem = edi_unified_se_problem(pr$se)
	# An NA estimate keeps the fit's own reason (the verb reads it from the fit); an NA value whose SE
	# looks fine is another procedure's NA, not this rule's.
	if (is.null(problem) && se_error) problem = "standard error is unavailable"
	cv = private$cached_values
	jk = !is.null(jk_unit)
	# a jackknife SE with a recorded failure reason says why even when the probe has no estimate (the jackknife-Wald
	# runs without the fit; v1.1.0-TODO-299 Phase 4 review)
	jk_reason = jk && is.character(cv$procedure_failure_reason$jackknife)
	nonest = if (!is.null(problem) && (est_ok || jk_reason)) edi_unified_se_reason(private, problem, pr$est, pr$se, jackknife = jk) else if (se_error) {
		(if (isTRUE(cv$nonestimable)) cv$nonestimable_reason) %||% edi_unified_se_reason(private, problem, pr$est, pr$se, jackknife = jk)
	}
	list(value = value, nonest = nonest, se_error = se_error)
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

# Refs: DECISION-v1.1.0-TODO-294w (b)
#' The reference distribution of the class's own Wald (se = "class_default") or the
#' jackknife-Wald with df = "class_default", as diagnostics list(df_type = "class_default", df = <df>, Inf for the
#' normal), so format.edi_result() prints it on the interval as on the p-value. The p-value's df is its validated test
#' statistic's (edi_unified_wald_statistic()). The interval's is the class's reference df (cached_values$df, or the
#' jackknife summary's df; Inf when not finite), recorded only when the class's interval is exactly
#' estimate -/+ q * SE with that reference; an interval with no single t / normal reference (the count classes'
#' design-conservative union, a log-scale risk ratio) fails that check and records nothing (prints as before).
#' @keywords internal
#' @noRd
edi_unified_wald_own_reference_diag = function(self, private, jk, a, run, verb, value, alpha, statistic) {
	out = function(df) list(df_type = "class_default", df = df)
	if (identical(verb, "pval")) {
		df = suppressWarnings(as.numeric(statistic$df)[1L])
		return(if (length(df) == 1L && !is.na(df) && df > 0) out(df) else NULL)
	}
	if (!identical(verb, "ci")) return(NULL)
	ci = suppressWarnings(as.numeric(value))
	if (length(ci) != 2L || !all(is.finite(ci)) || !(is.numeric(alpha) && length(alpha) == 1L)) return(NULL)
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
	df = if (length(df) == 1L && is.finite(df) && df > 0) df else Inf
	q = if (is.finite(df)) stats::qt(1 - alpha / 2, df = df) else stats::qnorm(1 - alpha / 2)
	if (max(abs(ci - c(est - q * se, est + q * se))) > 1e-6 * max(se, 1e-8 * abs(est))) return(NULL)
	out(df)
}

# ---- analytic procedures that need a data condition (plan §4c named predicates, §5) -------------------
# EDI_INFERENCE_ANALYTIC_DATA_REQUIREMENTS (inference_class_registry.R): the Wald test and the class's own
# asymptotic test of InferenceSurvivalKMDiff / InferenceSurvivalRestrictedMeanDiff need right-censored
# data. On left- or interval-censored data their 1.0.x compute_asymp_*() returned the nonparametric
# bootstrap silently. DECISION-v1.1.0-TODO-299x (d): there is no default there; "auto" and an explicit
# edi_wald() (class SE) or edi_asymp(test = "native") are refused here, naming edi_bootstrap() and the
# jackknife-Wald.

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
	# DECISION-v1.1.0-TODO-299x (d): no data-dependent default unless the entry opts in; "auto" then
	# resolves to the class default and the families' post_validate hooks refuse it.
	if (is.null(unmet) || !isTRUE(unmet$auto_falls_back)) return(NULL)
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

#' Refuse an analytic call ("auto" or explicit) whose data requirement fails, naming the supported
#' alternatives: the procedure the 1.0.x compute_asymp_*() returned silently and, where the class has
#' the jackknife, the jackknife-Wald.
#' @keywords internal
#' @noRd
edi_unified_refuse_analytic_unmet = function(inf, family, verb, spec, unmet, support) {
	alt = paste0(EDI_UNIFIED_FAMILY_SCHEMA[[edi_as_spec(unmet$otherwise)$family]]$constructor, "()")
	jk = if (identical(family, "wald") && edi_unified_has_capability(inf, "jackknife")) "edi_wald(se = edi_jackknife())"
	edi_unified_raise(inf, family, paste0(unmet$requires, "_not_met"),
		# DECISION-v1.1.0-TODO-299x
		why = sprintf("%s for compute_%s() on this object's data: it needs %s. There is no default procedure on these data; choose one: %s (what the 1.0.x compute_asymp_*() returned silently here)%s",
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

# Refs: DECISION-v1.1.0-TODO-313a; DECISION-v1.1.0-TODO-313b
#' The information diagnostics of an edi_wald() result: an explicit `information` ("fisher" / "observed") is the
#' source the Wald value used (with the equal-by-theory note); otherwise the
#' object's last recorded source, as before.
#' @keywords internal
#' @noRd
edi_unified_wald_info_diag = function(self, a) {
	src = edi_information_explicit_source(a$information)
	if (is.null(src)) return(edi_unified_info_source(self))
	out = list(information_source_used = src)
	note = edi_information_equality_note(class(self), src)
	if (!is.null(note)) out$information_note = note
	out
}

# Refs: DECISION-v1.1.0-TODO-313b
#' edi_wald(information = "fisher") on a class whose Fisher hook is the expected
#' information (edi_information_wald_uses_fisher_hook()): the SE is sqrt of the treatment entry of the inverse
#' Fisher information at the MLE (compute_standard_error_from_information_matrix() with the requested source), and
#' the CI / p-value are the plain Wald value from the estimate and that SE, with the normal reference (the class's
#' own Wald reference for every such class) or the explicit df. The conditional (coefficient) estimand only: a
#' marginal estimand's SE is a delta-method SE, not one entry of an inverse information, so it is refused.
#' @keywords internal
#' @noRd
# v1.0.7-TODO-291: at a boundary MLE the p-value and CI are NA, as for the classes' other Wald choices (compute_se()
# keeps the number, as with se = "class_default").
edi_unified_wald_fisher_dispatch = function(self, private, a, verb, call, old_delta) {
	if (!identical(edi_effective_estimand(private), "conditional")) {
		edi_unified_raise(self, "wald", "wald_information_not_applicable",
			why = sprintf("edi_wald(information = \"%s\") for compute_%s(): the Fisher-information Wald SE is the coefficient's (conditional estimand); the %s estimand's SE is a delta-method SE",
				a$information, verb, edi_effective_estimand(private)), label = "this Wald procedure")
	}
	src = edi_information_explicit_source(a$information)
	dfv = if (identical(a$df, "normal")) Inf else if (is.numeric(a$df)) as.numeric(a$df) else Inf
	diag = list(se_type = "class_default", df = dfv, information_source_used = src)
	est = suppressWarnings(as.numeric(self$compute_estimate())[1L])
	se = suppressWarnings(as.numeric(private$compute_standard_error_from_information_matrix(preference = src))[1L])
	problem = edi_unified_se_problem(se)
	if (identical(verb, "se")) {
		if (is.null(problem)) return(list(value = se, diagnostics = diag))
		return(list(value = NA_real_, nonest = edi_unified_se_reason(private, problem, est, se), diagnostics = diag))
	}
	if (is.null(problem) && edi_wald_unavailable_at_boundary_mle(self, private)) {
		reason = "wald_mle_on_parameter_space_boundary"
		value = if (identical(verb, "ci")) stats::setNames(edi_na_ci(call$alpha), edi_ci_names(call$alpha)) else NA_real_
		return(list(value = value, nonest = reason, diagnostics = diag))
	}
	if (!is.null(problem) || length(est) != 1L || !is.finite(est)) {
		reason = if (!is.null(problem)) edi_unified_se_reason(private, problem, est, se) else (private$cached_values$nonestimable_reason %||% "estimate_unavailable")
		return(list(value = edi_wald_unavailable_na(self, private, alpha = if (identical(verb, "ci")) call$alpha, reason = reason),
			nonest = reason, diagnostics = diag))
	}
	edi_unified_wald_plain_value(est, se, dfv, verb, call, old_delta, diag)
}

# The boundary rule of the two constrained binomial classes' own Wald, which records the reason and warns; FALSE elsewhere.
edi_wald_unavailable_at_boundary_mle = function(self, private) {
	if (inherits(self, "InferenceIncidLogBinomial")) return(edi_log_binomial_wald_unavailable_at_boundary(self, private))
	if (inherits(self, "InferenceIncidBinomialIdentityRiskDiff")) return(edi_binomial_identity_wald_unavailable_at_boundary(self, private))
	FALSE
}

edi_unified_info_source = function(self) {
	if (!is.function(self$get_information_source_used)) return(list())
	src = tryCatch(self$get_information_source_used(), error = function(e) NULL)
	out = list(information_source_used = src)
	# DECISION-v1.1.0-TODO-313a: where the class's Fisher and observed information are equal by theory (registry
	# provenance), the result says so
	note = edi_information_equality_note(class(self), src)
	if (!is.null(note)) out$information_note = note
	out
}

# ---- edi_wald(se = , df = ): the sandwich SE types (v1.1.0-TODO-294 TODO-2 / TODO-3) -------------------
# hc_sandwich_standard_errors_all_classes.md design points 1, 2 and 4. The per-class support comes from the
# robust-SE registry (EDI_INFERENCE_ROBUST_SE_PROPERTIES: hc_types_supported, cr_types_supported,
# sandwich_fit) through edi_unified_wald_registry_support(), which both the class-support generator and the
# live fallback read; the design dependence is the named predicate `cluster_design` (and `no_cluster_design`
# for the unit-only HC4 / HC4m / HC5), and the se / df pair rule is edi_unified_wald_check_pair(), both
# evaluated by edi_validate_call(). A later tier adds registry values (and a sandwich_fit with its
# parts hook), not checks. The numbers come from the C++ engine hc_meat_cpp() (robust_sandwich_engine.cpp);
# R only validates and dispatches.

#' The HC and CR values of the schema's `se`, the ones the C++ engine computes.
#' @keywords internal
#' @noRd
EDI_UNIFIED_WALD_HC_SE = grep("^HC", EDI_UNIFIED_SE_VALUES, value = TRUE)
EDI_UNIFIED_WALD_CR_SE = grep("^CR", EDI_UNIFIED_SE_VALUES, value = TRUE)
EDI_UNIFIED_WALD_ENGINE_SE = c(EDI_UNIFIED_WALD_HC_SE, EDI_UNIFIED_WALD_CR_SE)
#' The values a class's sandwich implementation computes: the engine types and the model-based SE.
#' @keywords internal
#' @noRd
EDI_UNIFIED_WALD_SANDWICH_SE = c("classical", EDI_UNIFIED_WALD_ENGINE_SE)
#' HC types whose weights are per-unit functions of h_ii, with no cluster version: refused on cluster designs.
#' @keywords internal
#' @noRd
EDI_UNIFIED_WALD_UNIT_ONLY_SE = c("HC4", "HC4m", "HC5")
#' The SE types the Bell-McCaffrey / Imbens-Kolesar df are defined for (design point 4).
#' @keywords internal
#' @noRd
EDI_UNIFIED_WALD_BM_SE = c("HC2", "CR2a", "CR2b")
#' The tier-3 sandwich implementations (v1.1.0-TODO-294 TODO-5): a likelihood fit with per-unit scores and the inverse
#' observed information as bread ("likelihood"), or an M-estimator whose bread is not a variance ("m_estimator",
#' robust regression). No hat matrix, so HC0 / HC1 and CR0a / CR0b / CR1 only.
#' @keywords internal
#' @noRd
EDI_UNIFIED_WALD_TIER3_KINDS = c("likelihood", "m_estimator")
#' The sandwich kinds whose robust_se_current, named as a default, means the class's own SE (tiers 3 and 4).
#' @keywords internal
#' @noRd
EDI_UNIFIED_WALD_OWN_DEFAULT_KINDS = c("cluster", EDI_UNIFIED_WALD_TIER3_KINDS)

#' The robust-SE registry entry of a class (or of the nearest registered ancestor of an object's class).
#' @keywords internal
#' @noRd
edi_unified_robust_se_entry = function(x) {
	for (cl in (if (is.character(x)) x else class(x))) {
		e = EDI_INFERENCE_ROBUST_SE_PROPERTIES[[cl]]
		if (!is.null(e)) return(e)
	}
	NULL
}

#' The class's sandwich implementation ("ols" for tier 1), or NA.
#' @keywords internal
#' @noRd
edi_unified_wald_sandwich_kind = function(x) {
	f = edi_unified_robust_se_entry(x)$sandwich_fit
	if (is.character(f) && length(f) == 1L && !is.na(f)) f else NA_character_
}

#' The class-support entries wald_se_types / wald_df_types derived from the robust-SE registry (plan design
#' point 1): "class_default" always, "jackknife" with the jackknife; and, once the class has a sandwich_fit,
#' "classical", its hc_types_supported and cr_types_supported (aliases mapped to the schema's names), with the
#' df rules design point 4 allows for them ("normal"; "residual" and "imbens_kolesar" on an unweighted OLS
#' fit; "bell_mccaffrey" with HC2 / CR2a / CR2b; "clusters" with a CR type). The supported fields, not the
#' applicable ones, so a value is accepted only once its tier TODO has shipped it. Read by the live fallback
#' (the declarations in unified_api_class_support.R carry the same values).
#' @keywords internal
#' @noRd
edi_unified_wald_registry_support = function(x, capabilities = character()) {
	se = c("class_default", if ("jackknife" %in% capabilities) "jackknife")
	df = "class_default"
	fit = edi_unified_wald_sandwich_kind(x)
	if (!is.na(fit)) {
		e = edi_unified_robust_se_entry(x)
		cr = e$cr_types_supported[!is.na(e$cr_types_supported)]
		cr = ifelse(cr %in% names(EDI_UNIFIED_SE_ALIASES), EDI_UNIFIED_SE_ALIASES[cr], cr)
		eng = intersect(EDI_UNIFIED_WALD_ENGINE_SE, c(e$hc_types_supported, cr))
		# v1.1.0-TODO-294 TODO-6: a tier-4 cluster fit ("cluster") offers its CR types only, no model-based "classical"
		# v1.1.0-TODO-294 TODO-5: a tier-3 M-estimator ("m_estimator", robust regression) has no model-based SE either:
		# its bread is not a variance
		se = EDI_UNIFIED_SE_VALUES[EDI_UNIFIED_SE_VALUES %in% c(se, if (!(fit %in% c("cluster", "m_estimator"))) "classical", eng)]
		ols = identical(fit, "ols")
		bm = any(eng %in% EDI_UNIFIED_WALD_BM_SE)
		df = c(df, "bell_mccaffrey"[bm], "imbens_kolesar"[bm && ols], "clusters"[any(eng %in% EDI_UNIFIED_WALD_CR_SE)],
			"residual"[ols], "normal")
	}
	list(wald_se_types = se, wald_df_types = df)
}

# Refs: v1.1.0-TODO-294 TODO-7
#' The `se` values of the studentized resampling specs (edi_bootstrap(), edi_rand_bootstrap(),
#' edi_randomization(statistic = "studentized")) from the class support: every value edi_wald() lists
#' (`sandwich = TRUE`: the worker hooks compute each replicate's sandwich SE, unified_api_family_bootstrap.R), or
#' those values without the sandwich types (a computation that reads no sandwich SE). The families choose per
#' type and scheme (edi_unified_studentized_se_values()).
#' @keywords internal
#' @noRd
edi_unified_studentized_se_types = function(support, sandwich = TRUE) {
	if (isTRUE(sandwich)) support$wald_se_types else setdiff(support$wald_se_types, EDI_UNIFIED_WALD_SANDWICH_SE)
}

#' Cluster ids of the object's design for the CR types: the cluster column of a cluster-randomized design,
#' else the KK pairs of a matching design (reservoir subjects as singletons, compute_cluster_ids_cpp()); NULL
#' on a design with neither.
#' @keywords internal
#' @noRd
edi_unified_wald_cluster_ids = function(inf) {
	private = inf$.__enclos_env__$private
	n = length(private$y)
	if (n < 1L) return(NULL)
	# v1.1.0-TODO-294 TODO-7: a resampled replicate's own clusters (edi_resampling_draw_cluster_ids()), set by the
	# studentized resampling worker for the duration of its sandwich computation
	rids = private$cached_values$resampling_cluster_ids
	if (!is.null(rids) && length(rids) == n) return(rids)
	ids = tryCatch(design_cluster_ids_for_inference(private$des_obj, private$des_obj_priv_int, n), error = function(e) NULL)
	if (!is.null(ids)) return(ids)
	if (!isTRUE(private$has_match_structure)) return(NULL)
	dp = private$des_obj_priv_int
	if (!is.null(dp) && is.function(dp$ensure_matching_structure_computed)) try(dp$ensure_matching_structure_computed(), silent = TRUE)
	m = private$m %||% dp$m
	if (is.null(m) || length(m) != n) return(NULL)
	m = as.integer(m)
	m[is.na(m)] = 0L
	if (!any(m > 0L)) return(NULL)
	compute_cluster_ids_cpp(m)
}

#' Named predicates of the Wald family's `se` (plan design point 1): the CR types need a cluster design,
#' HC4 / HC4m / HC5 a design without clusters.
#' @keywords internal
#' @noRd
edi_unified_predicate_cluster_design = list(
	doc = "a cluster design (a cluster-randomized design's clusters, or KK matched pairs with reservoir subjects as singletons)",
	fn = function(inf, value) !is.null(edi_unified_wald_cluster_ids(inf)))
edi_unified_predicate_no_cluster_design = list(
	doc = "a design without clusters (HC4, HC4m and HC5 weight each unit by its own leverage and have no cluster version)",
	fn = function(inf, value) is.null(edi_unified_wald_cluster_ids(inf)))

# Refs: v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md TODO-10); DECISION-v1.1.0-TODO-294; DECISION-v1.1.0-TODO-294d; DECISION-v1.1.0-TODO-295
#' What edi_wald(se = "auto") resolves to:
#' the robust-SE registry's se_type_default (cr_type_default on a cluster design: clusters or KK pairs), and the
#' df its df_type_default (cr_df_type_default) names for df = "auto". The registry is the only place the rule
#' lives. A default the class does not list in wald_se_types (its own robust_se_current before its tier ships,
#' or NA) resolves to "class_default", as does every call under a non-raw estimate_type (a sandwich SE
#' describes the raw fit only, so the type's own Wald procedure stays the default there) and every call for an
#' estimand other than "conditional" (the sandwich implementations compute the SE of the fitted contrast, the
#' coefficient or the G-computation contrast, not of a per-call marginal estimand, e.g. InferenceCountPoisson's
#' "marginal_mean_diff"). Returns list(se, df); df NULL leaves df = "auto" to edi_unified_wald_default_df().
#' @keywords internal
#' @noRd
edi_unified_wald_auto_se = function(inf, support, estimate_type = NULL, estimand = "conditional") {
	own = list(se = "class_default", df = NULL)
	if (!is.null(estimate_type) && !(estimate_type %in% c("raw", "auto"))) return(own)
	if (!is.null(estimand) && !identical(estimand, "conditional")) return(own)
	e = edi_unified_robust_se_entry(inf)
	if (is.null(e)) return(own)
	clustered = !is.na(e$cr_type_default %||% NA_character_) && !is.null(edi_unified_wald_cluster_ids(inf))
	se = if (clustered) e$cr_type_default else e$se_type_default
	df = if (clustered) e$cr_df_type_default else e$df_type_default
	if (!(is.character(se) && length(se) == 1L) || is.na(se)) return(own)
	# v1.1.0-TODO-294 TODO-6: on a tier-4 cluster class a default equal to its robust_se_current names its own SE
	# (e.g. the GEE's own "CR0" with its normal reference), so it stays "class_default" until the class's ruled
	# cr_type_default ships, and on a design without clusters, where no CR type is offered
	# v1.1.0-TODO-294 TODO-5: the same for the tier-3 likelihood / M-estimator classes (InferenceCountHurdlePoisson's and
	# InferenceCountZeroInflatedPoisson's own "HC0" is a count-block sandwich, not the full-parameter HC0 of edi_wald())
	if (isTRUE(e$sandwich_fit %in% EDI_UNIFIED_WALD_OWN_DEFAULT_KINDS) && identical(se, e$robust_se_current)) return(own)
	# v1.1.0-TODO-294 TODO-5: a fit whose sandwich parts are not available (DECISION-v1.1.0-TODO-294af: ZINB on a
	# separation ridge or with a singular information; the interval-censored Cox fit) keeps its own SE by default;
	# an explicit sandwich se is NA there with the reason
	pv = if (inherits(inf, "R6")) inf$.__enclos_env__$private else NULL
	if (is.function(pv$wald_sandwich_default_unavailable) && isTRUE(tryCatch(pv$wald_sandwich_default_unavailable(), error = function(err) TRUE))) return(own)
	if (se %in% names(EDI_UNIFIED_SE_ALIASES)) se = EDI_UNIFIED_SE_ALIASES[[se]]
	if (!(se %in% EDI_UNIFIED_WALD_SANDWICH_SE) || !(se %in% (support$wald_se_types %||% character()))) return(own)
	if (!(is.character(df) && length(df) == 1L && !is.na(df) && df %in% union(support$wald_df_types, "normal"))) df = NULL
	list(se = se, df = df)
}

# Refs: v1.1.0-TODO-314; DECISION-v1.1.0-TODO-314
#' What a class's sandwich implementation computes under each non-"conditional" estimand. The
#' sandwich types describe the fitted contrast; under a per-call marginal estimand they are offered only where that
#' contrast is the estimand:
#'   * "coefficient": the estimand equals the treatment coefficient exactly, so the coefficient's sandwich is the
#'     estimand's (a log link without interactions: log(mean exp(X1 b) / mean exp(X0 b)) = b_T; an identity link:
#'     the mean difference is b_T);
#'   * "delta": the class's private$wald_glm_marginal_parts(estimand) gives the delta-method gradient of the
#'     estimand in the coefficients (computed in C++), propagated through every sandwich type as the
#'     G-computation classes do (InferenceIncidLogRegr: gcomp_logistic_post_fit_cpp()'s grad_rd / grad_log_rr;
#'     InferenceCountPoisson / InferenceCountQuasiPoisson "marginal_mean_diff": gcomp_log_link_marginal_mean_diff_cpp()'s
#'     grad_md).
#' Any other (class, estimand) refuses the sandwich types (edi_unified_wald_refuse_sandwich_estimand()); no class
#' has such a cell today. Looked up along the class chain, as the robust-SE registry.
#' @keywords internal
#' @noRd
EDI_UNIFIED_WALD_SANDWICH_ESTIMANDS = list(
	InferenceIncidLogRegr = c(marginal_mean_diff = "delta", marginal_ratio = "delta"),
	InferenceCountPoisson = c(marginal_mean_diff = "delta", marginal_ratio = "coefficient"),
	InferenceCountQuasiPoisson = c(marginal_mean_diff = "delta", marginal_ratio = "coefficient"),
	InferenceIncidBinomialIdentityRiskDiff = c(marginal_mean_diff = "coefficient")
)

#' The sandwich rule of an object (or class name) under `estimand`: "coefficient" for "conditional" (and NULL),
#' else EDI_UNIFIED_WALD_SANDWICH_ESTIMANDS's entry ("coefficient" / "delta"), else NA (refused).
#' @keywords internal
#' @noRd
edi_unified_wald_sandwich_estimand_rule = function(x, estimand) {
	if (is.null(estimand) || identical(estimand, "conditional")) return("coefficient")
	for (cl in (if (is.character(x)) x else class(x))) {
		e = EDI_UNIFIED_WALD_SANDWICH_ESTIMANDS[[cl]]
		if (!is.null(e)) return(if (estimand %in% names(e)) e[[estimand]] else NA_character_)
	}
	NA_character_
}

# Refs: v1.1.0-TODO-314
#' Refuse an explicit sandwich `se` under an estimand whose sandwich the class does not compute:
#' the sandwich of the treatment coefficient is not the SE of a marginal estimand, and returning it paired the
#' marginal estimate with the coefficient's interval. The refusal names the `se` values offered for that estimand.
#' @keywords internal
#' @noRd
edi_unified_wald_refuse_sandwich_estimand = function(inf, se, verb, estimand, support) {
	if (!(is.character(se) && length(se) == 1L && se %in% EDI_UNIFIED_WALD_SANDWICH_SE)) return(invisible(NULL))
	if (!is.na(edi_unified_wald_sandwich_estimand_rule(inf, estimand))) return(invisible(NULL))
	ok = setdiff(support$wald_se_types %||% "class_default", EDI_UNIFIED_WALD_SANDWICH_SE)
	edi_unified_raise(inf, "wald", "wald_se_not_supported_for_estimand",
		# v1.1.0-TODO-314; DECISION-v1.1.0-TODO-314
		why = sprintf("edi_wald(se = \"%s\") for compute_%s() with estimand = \"%s\": %s's sandwich SE types are the SE of the fitted treatment coefficient, not of the per-call \"%s\" estimand, and no delta-method sandwich of that estimand is implemented. For this estimand the class registry offers se = %s (or \"auto\", which resolves to \"class_default\"); the sandwich types remain available under estimand = \"conditional\"",
			se, verb, estimand, class(inf)[1L], estimand, paste0("\"", ok, "\"", collapse = ", ")),
		label = "this Wald procedure")
}

#' The df `df = "auto"` resolves to for a resolved `se` (design point 4; the class's own SE keeps its own
#' df; the ruled defaults' df come from the registry, edi_unified_wald_auto_se()): "class_default" for the class's SE and the jackknife; HC2 / CR2a / CR2b
#' "bell_mccaffrey"; the other CR types "clusters" (t(G - 1)); "classical" and the other HC types "residual"
#' (t(n - p)) on an OLS fit, else "normal". Only values in the class's wald_df_types are chosen.
#' @keywords internal
#' @noRd
edi_unified_wald_default_df = function(se, support) {
	if (inherits(se, "edi_spec") || !(se %in% EDI_UNIFIED_WALD_SANDWICH_SE)) return("class_default")
	avail = support$wald_df_types %||% "class_default"
	pick = function(...) {
		for (d in c(...)) if (d %in% avail) return(d)
		"normal"
	}
	# v1.1.0-TODO-294 TODO-4: HC2 defaults to Bell-McCaffrey on an OLS fit only ("residual" offered); a GLM's
	# HC2 keeps the normal (design point 4, "Tiers 2-3"), its CR2 Bell-McCaffrey
	if (se %in% EDI_UNIFIED_WALD_BM_SE && (se %in% EDI_UNIFIED_WALD_CR_SE || "residual" %in% avail)) return(pick("bell_mccaffrey", if (se %in% EDI_UNIFIED_WALD_CR_SE) "clusters" else "residual"))
	if (se %in% EDI_UNIFIED_WALD_CR_SE) return(pick("clusters"))
	pick("residual")
}

# Refs: DECISION-v1.1.0-TODO-294g
#' TRUE when a resolved edi_wald() spec pairs the class's own SE (se =
#' "class_default") or the jackknife SE with an explicit df (a positive number, Inf, or "normal"). Such a call
#' replaces the class's own reference distribution by a plain Wald one on the estimate scale, estimate +/- q * SE
#' with q from t(df) (the normal for Inf / "normal"); compute_se() does not read df.
#' @keywords internal
#' @noRd
edi_unified_wald_own_se_explicit_df = function(a) {
	own = inherits(a$se, "edi_spec") || (is.character(a$se) && length(a$se) == 1L && !(a$se %in% c(EDI_UNIFIED_WALD_SANDWICH_SE, "not_applicable")))
	own && (is.numeric(a$df) || identical(a$df, "normal"))
}

# Refs: DECISION-v1.1.0-TODO-294g ("Revisit if"); DECISION-v1.1.0-TODO-294j (c)
#' The classes whose own SE (or jackknife SE) is not on the scale of
#' compute_estimate(), so estimate +/- q * SE is meaningless and an explicit df is refused with a reason naming
#' the scale, e.g. list(InferenceX = list(class_default = "the log odds-ratio scale")). Per class, per SE
#' ("class_default", "jackknife"): the scale the SE is on. Empty: a 2026-12-06 survey of every class, response
#' type and estimand on the unified-API fixtures compared each own Wald / jackknife-Wald interval with the
#' estimate and the compute_se() value and found every SE on the estimate's scale (the g-computation risk-ratio
#' classes report the delta-method SE of the ratio and build only their interval on the log scale; an explicit
#' df on them is built on the log scale too).
#' @keywords internal
#' @noRd
EDI_UNIFIED_WALD_OWN_SE_OFF_SCALE = list()

#' The off-scale entry (EDI_UNIFIED_WALD_OWN_SE_OFF_SCALE) of the object's class or nearest listed ancestor for
#' one own SE ("class_default" or "jackknife"), or NULL.
#' @keywords internal
#' @noRd
edi_unified_wald_own_se_off_scale = function(inf, se_name) {
	for (cl in class(inf)) {
		e = EDI_UNIFIED_WALD_OWN_SE_OFF_SCALE[[cl]]
		if (!is.null(e)) return(e[[se_name]])
	}
	NULL
}

# Refs: DECISION-v1.1.0-TODO-294g
#' The se / df pair rule of the Wald family (design point 4), checked after "auto" resolution, so an explicit
#' illegal pair is refused (naming both) while an "auto" df always resolves to a legal one:
#'   * "class_default" (and the jackknife) carry the class's own reference distribution with df
#'     "class_default"; a numeric df or "normal" replaces it by a plain Wald reference,
#'     refused on a class whose own SE is not on the estimate's scale (EDI_UNIFIED_WALD_OWN_SE_OFF_SCALE); the
#'     named rules ("bell_mccaffrey", "imbens_kolesar", "clusters", "residual") are refused with them;
#'   * df "class_default" only with the class's own SE or the jackknife;
#'   * "bell_mccaffrey" / "imbens_kolesar" only with HC2, CR2a, CR2b;
#'   * "clusters" (t(G - 1)) only with a CR type;
#'   * a numeric df must be positive (Inf = the normal reference).
#' Which df rules a class offers at all ("residual" only on an OLS fit, "imbens_kolesar" only unweighted) is
#' its wald_df_types (class support), checked by the validator.
#' @keywords internal
#' @noRd
edi_unified_wald_check_pair = function(inf, spec, verb) {
	se = spec$args$se; df = spec$args$df
	se_name = if (inherits(se, "edi_spec")) "jackknife" else se
	if (identical(se_name, "not_applicable") || identical(df, "not_applicable")) return(invisible(NULL))
	own = !(se_name %in% EDI_UNIFIED_WALD_SANDWICH_SE)
	why = if (is.numeric(df) && !(length(df) == 1L && !is.na(df) && df > 0)) {
		"a numeric df must be a positive number (Inf for the normal reference)"
	} else if (own && (is.numeric(df) || identical(df, "normal"))) {
		# DECISION-v1.1.0-TODO-294g: accepted, unless the class's own SE is on another scale than its estimate
		scale = edi_unified_wald_own_se_off_scale(inf, se_name)
		if (!is.null(scale)) {
			edi_unified_raise(inf, "wald", "wald_explicit_df_se_off_estimate_scale",
				why = sprintf("edi_wald(se = \"%s\", df = %s) for compute_%s(): an explicit df gives the plain Wald interval estimate +/- q * SE, but %s's %s SE is on %s, not on the scale of its estimate; leave df = \"class_default\" (or \"auto\") for the class's own reference distribution",
					se_name, if (is.character(df)) paste0("\"", df, "\"") else format(df), verb, class(inf)[1L],
					if (identical(se_name, "jackknife")) "jackknife" else "own", scale),
				label = "this Wald procedure")
		}
		NULL
	} else if (is.numeric(df)) {
		NULL
	} else if (own && !identical(df, "class_default")) {
		# DECISION-v1.1.0-TODO-294g
		sprintf("se = \"%s\" is the class's own SE: df must be \"class_default\" (its own reference distribution; or \"auto\"), \"normal\" or a positive number (a plain Wald reference); the df rules apply to the sandwich SE types (%s)",
			se_name, paste0("\"", EDI_UNIFIED_WALD_SANDWICH_SE, "\"", collapse = ", "))
	} else if (!own && identical(df, "class_default")) {
		sprintf("df = \"class_default\" is the reference distribution of the class's own SE (se = \"class_default\"); with se = \"%s\" choose a df rule or leave df = \"auto\" (it resolves to \"%s\")",
			se_name, edi_unified_wald_default_df(se_name, edi_unified_class_support(inf) %||% edi_unified_live_support(inf)))
	} else if (df %in% c("bell_mccaffrey", "imbens_kolesar") && !(se_name %in% EDI_UNIFIED_WALD_BM_SE)) {
		sprintf("the %s df is defined for %s only", if (identical(df, "bell_mccaffrey")) "Bell-McCaffrey" else "Imbens-Kolesar",
			paste0("\"", EDI_UNIFIED_WALD_BM_SE, "\"", collapse = ", "))
	} else if (identical(df, "clusters") && !(se_name %in% EDI_UNIFIED_WALD_CR_SE)) {
		"df = \"clusters\" (t(G - 1), G the number of clusters) applies to the cluster-robust (CR) types only"
	}
	if (is.null(why)) return(invisible(NULL))
	edi_unified_raise(inf, "wald", "wald_se_df_pair_not_supported",
		why = sprintf("edi_wald(se = \"%s\", df = %s) for compute_%s(): %s", se_name,
			if (is.character(df)) paste0("\"", df, "\"") else format(df), verb, why),
		label = "this Wald procedure")
}

#' Refuse an explicit `se` / `df` the class does not support, before resolution, with the registry's reason:
#' the values the class-support table lists and the class's tier note (hc_note), saying when the value is
#' applicable to the class but its tier TODO has not shipped it yet (plan design point 1, test 3).
#' @keywords internal
#' @noRd
edi_unified_wald_refuse_unsupported = function(inf, spec, verb, support) {
	for (nm in c("se", "df")) {
		v = spec$args[[nm]]
		if (!(is.character(v) && length(v) == 1L) || v %in% c("auto", "jackknife")) next
		# DECISION-v1.1.0-TODO-294g: df = "normal" (= Inf) is offered with every se, like a number; the pair rule checks it
		if (identical(nm, "df") && identical(v, "normal")) next
		sv = if (identical(nm, "se")) support$wald_se_types else support$wald_df_types
		if (is.null(sv) || v %in% sv) next
		e = edi_unified_robust_se_entry(inf)
		pending = identical(nm, "se") && !is.null(e) && v %in% c(e$hc_types_applicable, e$cr_types_applicable,
			ifelse(e$cr_types_applicable %in% names(EDI_UNIFIED_SE_ALIASES), EDI_UNIFIED_SE_ALIASES[e$cr_types_applicable], e$cr_types_applicable))
		note = if (!is.null(e) && is.character(e$hc_note) && !is.na(e$hc_note)) e$hc_note else NULL
		edi_unified_raise(inf, "wald", paste0("wald_", nm, "_not_supported"),
			why = paste0(sprintf("edi_wald(%s = \"%s\") for compute_%s(); the class registry lists %s", nm, v, verb,
				paste0("\"", sv, "\"", collapse = ", ")),
				# v1.1.0-TODO-294 (its robust-SE tier)
				if (pending) ". The type applies to this class, but EDI has not shipped it yet (planned for EDI v1.1.0; see the EDI roadmap on GitHub)",
				if (!is.null(note)) paste0(". Registry note: ", sub("\\.$", "", note))),
			label = "this Wald procedure")
	}
	invisible(NULL)
}

# Refs: DECISION-v1.1.0-TODO-299al (owner 2026-12-07); DECISION-v1.1.0-TODO-299am
#' Refuse edi_wald() with the class's own SE (se = "auto" /
#' "class_default") on a class that offers asymptotic inference but has no Wald standard error (declares the
#' `asymptotic_inference` capability without `wald`:
#' InferenceIncidNewcombeRiskDiff, whose interval is Newcombe's hybrid score interval, not estimate +/- q * SE).
#' The verbs used to return NA with "standard error is unavailable"; the call can never succeed on such a class,
#' so the validator refuses it (edi_unsupported_procedure, reason "wald_no_standard_error_use_native"), naming
#' the class's own asymptotic procedure, edi_asymp(test = "native"). The jackknife-Wald
#' (edi_wald(se = edi_jackknife())) has a standard error and is not affected; neither are the sandwich types,
#' which the class does not list (edi_unified_wald_refuse_unsupported() refuses them first).
#' @keywords internal
#' @noRd
edi_unified_wald_refuse_no_class_se = function(inf, spec, verb, support) {
	caps = support$capabilities %||% character()
	if ("wald" %in% caps || !("asymptotic_inference" %in% caps)) return(invisible(NULL))
	se = spec$args$se
	if (!(is.character(se) && length(se) == 1L && se %in% c("auto", "class_default"))) return(invisible(NULL))
	native = isTRUE(support$asymp_native_test)
	jk = edi_unified_has_capability(inf, "jackknife")
	alts = c(
		if (native && !identical(verb, "se")) sprintf("compute_%s(procedure = edi_asymp(test = \"native\")) (the class's own asymptotic %s)",
			verb, if (identical(verb, "ci")) "interval" else "test"),
		if (jk && identical(verb, "se")) "compute_se(procedure = edi_jackknife())",
		if (jk) sprintf("compute_%s(procedure = edi_wald(se = edi_jackknife()))", verb))
	why = sprintf("edi_wald(se = \"%s\") for compute_%s(): %s has no standard error of its own, so there is no Wald %s%s",
		se, verb, class(inf)[1L], switch(verb, ci = "interval", pval = "test", "standard error"),
		if (native) "; its asymptotic inference is its own test, edi_asymp(test = \"native\")" else "")
	edi_raise_unsupported_procedure(inf, "wald", "wald_no_standard_error_use_native", why = why, label = "this Wald procedure",
		alternative = if (length(alts)) paste0("Use ", paste(alts, collapse = " or "), " instead.") else "")
}

# ---- edi_wald(nuisance = ) (DECISION-v1.1.0-TODO-294f) ------------------------------------------------------

# Refs: DECISION-v1.1.0-TODO-294f
#' The `se` values edi_wald(nuisance = "estimated") goes with: the full M-estimator sandwich in (beta, nuisance)
#' has per-unit scores but no hat matrix, so no leverage-based type (HC2-HC5, HC4m); the cluster types wait for
#' their leverage question.
#' @keywords internal
#' @noRd
EDI_UNIFIED_WALD_NUISANCE_ESTIMATED_SE = c("HC0", "HC1")

#' The `nuisance` values a class offers: "held_fixed" everywhere (on a class without a separately estimated
#' nuisance parameter there is nothing to hold, and every sandwich type means what it meant before), plus
#' "estimated" where the robust-SE registry sets wald_nuisance_supported (InferenceCountNegBin). Read live from
#' the registry, so the class-support table is unchanged.
#' @keywords internal
#' @noRd
edi_unified_wald_nuisance_values = function(inf) {
	c("held_fixed", if (isTRUE(edi_unified_robust_se_entry(inf)$wald_nuisance_supported)) "estimated")
}

#' Refuse edi_wald(nuisance = "estimated") on a class whose registry does not offer it (before resolution).
#' @keywords internal
#' @noRd
edi_unified_wald_refuse_nuisance_unsupported = function(inf, spec, verb) {
	v = spec$args$nuisance
	if (!identical(v, "estimated") || v %in% edi_unified_wald_nuisance_values(inf)) return(invisible(NULL))
	edi_unified_raise(inf, "wald", "wald_nuisance_not_supported",
		why = sprintf("edi_wald(nuisance = \"estimated\") for compute_%s(): %s has no separately estimated nuisance parameter whose estimation a sandwich could account for (the class registry offers nuisance = \"held_fixed\" only; InferenceCountNegBin offers \"estimated\" for its log theta)",
			verb, class(inf)[1L]),
		label = "this Wald procedure")
}

#' The se / nuisance pair rule (after "auto" resolution): nuisance = "estimated" goes with HC0 and HC1 only.
#' @keywords internal
#' @noRd
edi_unified_wald_check_nuisance_pair = function(inf, spec, verb) {
	if (!identical(spec$args$nuisance, "estimated")) return(invisible(NULL))
	se = spec$args$se
	se_name = if (inherits(se, "edi_spec")) "jackknife" else se
	if (se_name %in% EDI_UNIFIED_WALD_NUISANCE_ESTIMATED_SE) return(invisible(NULL))
	why = if (identical(se_name, "jackknife")) {
		"the jackknife SE refits the whole model on every leave-out sample; nuisance applies to the sandwich SE only"
	} else if (identical(se_name, "classical")) {
		"the model-based SE is the class's inverse information; nuisance applies to the HC sandwich only"
	} else if (se_name %in% EDI_UNIFIED_WALD_CR_SE) {
		# DECISION-v1.1.0-TODO-294f
		"the cluster-robust types are not offered with the full M-estimator sandwich (their leverage-adjusted forms have no reference without a hat matrix)"
	} else if (se_name %in% EDI_UNIFIED_WALD_HC_SE) {
		sprintf("%s weights each unit by its leverage h_ii, which only the coefficient block's hat matrix defines; the full M-estimator sandwich in (beta, nuisance) has no hat matrix", se_name)
	} else {
		sprintf("se = \"%s\" is the class's own SE (\"auto\" resolves to it); name the sandwich type", se_name)
	}
	edi_unified_raise(inf, "wald", "wald_nuisance_se_not_supported",
		why = sprintf("edi_wald(se = \"%s\", nuisance = \"estimated\") for compute_%s(): %s. nuisance = \"estimated\" goes with se = %s only",
			se_name, verb, why, paste0("\"", EDI_UNIFIED_WALD_NUISANCE_ESTIMATED_SE, "\"", collapse = " or ")),
		label = "this Wald procedure")
}

# ---- edi_wald(quantile_kernel = , quantile_bandwidth = ) (v1.1.0-TODO-294 plan TODO-12) ----------------------

# Refs: DECISION-v1.1.0-TODO-294z
#' The kernel and bandwidth values of the density estimate in the bread of the quantile-regression cluster
#' sandwich (Parente & Santos Silva 2016): the first of each is the default (Gaussian kernel as
#' quantreg::summary.rq(se = "ker"), Hall-Sheather bandwidth).
#' @keywords internal
#' @noRd
EDI_UNIFIED_WALD_QUANTILE_KERNELS = c("gaussian", "uniform")
EDI_UNIFIED_WALD_QUANTILE_BANDWIDTHS = c("hall_sheather", "bofinger")

#' The quantile_kernel / quantile_bandwidth values a class offers (`which` = "kernel" / "bandwidth"): the default
#' everywhere (it changes nothing on a class without a kernel-density bread), every value where the robust-SE
#' registry sets wald_quantile_options_supported (the quantile-regression classes). Read live from the registry.
#' @keywords internal
#' @noRd
edi_unified_wald_quantile_option_values = function(inf, which) {
	# no match.arg() here: the family file carries no literal choice list (test-unified-api-family-wald-asymp-variance-and-registry.R)
	vals = if (identical(which, "kernel")) EDI_UNIFIED_WALD_QUANTILE_KERNELS else if (identical(which, "bandwidth")) EDI_UNIFIED_WALD_QUANTILE_BANDWIDTHS else
		stop("edi_unified_wald_quantile_option_values(): `which` must be \"kernel\" or \"bandwidth\"")
	if (isTRUE(edi_unified_robust_se_entry(inf)$wald_quantile_options_supported)) vals else vals[1L]
}

#' The call's density choice as list(kernel, bandwidth), or NULL at the defaults (the memo key and the class hooks
#' are then those of a call that names neither).
#' @keywords internal
#' @noRd
edi_unified_wald_quantile_options = function(a) {
	k = a$quantile_kernel %||% EDI_UNIFIED_WALD_QUANTILE_KERNELS[1L]
	b = a$quantile_bandwidth %||% EDI_UNIFIED_WALD_QUANTILE_BANDWIDTHS[1L]
	if (identical(k, EDI_UNIFIED_WALD_QUANTILE_KERNELS[1L]) && identical(b, EDI_UNIFIED_WALD_QUANTILE_BANDWIDTHS[1L])) return(NULL)
	list(kernel = k, bandwidth = b)
}

#' Refuse a non-default quantile_kernel / quantile_bandwidth on a class without a kernel-density bread (before
#' resolution).
#' @keywords internal
#' @noRd
edi_unified_wald_refuse_quantile_option_unsupported = function(inf, spec, verb) {
	for (w in c("kernel", "bandwidth")) {
		arg = paste0("quantile_", w)
		v = spec$args[[arg]]
		if (is.null(v) || v %in% edi_unified_wald_quantile_option_values(inf, w)) next
		edi_unified_raise(inf, "wald", "wald_quantile_option_not_supported",
			why = sprintf("edi_wald(%s = \"%s\") for compute_%s(): %s has no kernel-density estimate in its standard error (the density kernel and bandwidth belong to the cluster-robust quantile-regression sandwich of InferenceContinQuantileRegr, InferencePropQuantileRegr, InferenceContinKKQuantileRegrOneLik and InferencePropKKQuantileRegrOneLik)",
				arg, v, verb, class(inf)[1L]),
			label = "this Wald procedure")
	}
	invisible(NULL)
}

#' The se / density pair rule (after "auto" resolution): a non-default kernel or bandwidth goes with the CR types
#' only (the class's own quantile SE, "nid", keeps quantreg's own bandwidth rule).
#' @keywords internal
#' @noRd
edi_unified_wald_check_quantile_option_pair = function(inf, spec, verb) {
	d = edi_unified_wald_quantile_options(spec$args)
	if (is.null(d)) return(invisible(NULL))
	se = spec$args$se
	se_name = if (inherits(se, "edi_spec")) "jackknife" else se
	if (se_name %in% EDI_UNIFIED_WALD_CR_SE) return(invisible(NULL))
	edi_unified_raise(inf, "wald", "wald_quantile_option_se_not_supported",
		why = sprintf("edi_wald(se = \"%s\", quantile_kernel = \"%s\", quantile_bandwidth = \"%s\") for compute_%s(): the density kernel and bandwidth choose the bread of the cluster-robust quantile sandwich, so they go with se = %s on a cluster design only; se = \"%s\"%s does not use them",
			se_name, d$kernel, d$bandwidth, verb, paste0("\"", c("CR0", "CR0b", "CR1"), "\"", collapse = ", "), se_name,
			if (identical(se_name, "class_default")) " (the class's own quantreg 'nid' SE; \"auto\" resolves to it on a design without clusters)" else ""),
		label = "this Wald procedure")
}

# Refs: DECISION-v1.1.0-TODO-294f
#' The Wald estimate, SE and df of the class's sandwich implementation for one resolved `se` (plan design
#' point 2): the class's private$wald_linear_parts() gives the least-squares fit (X as fitted, y, the
#' treatment column j); the classical variance comes from fast_ols_with_var_cpp(), the bread from
#' ols_hc2_setup_cpp() and every HC / CR type, its leverage (hat diagonal or per-cluster H_gg blocks with the
#' Moore-Penrose inverse square root) and its Bell-McCaffrey / Imbens-Kolesar / G - 1 df from hc_meat_cpp().
#' Memoized per `se` (and `nuisance`) on the object's fit
#' (cached_values$wald_sandwich), so a df-only change reuses it.
#' @keywords internal
#' @noRd
edi_unified_wald_sandwich_fit = function(self, private, se, nuisance = "held_fixed", density = NULL) {
	cache = private$cached_values$wald_sandwich %||% list()
	key = if (identical(nuisance, "estimated")) paste0(se, "|nuisance_estimated") else se
	# v1.1.0-TODO-294 plan TODO-12: a non-default kernel / bandwidth of the quantile cluster sandwich
	if (!is.null(density)) key = paste0(key, "|quantile_", density$kernel, "_", density$bandwidth)
	# v1.1.0-TODO-314: the call's estimand. A "delta" estimand has its own sandwich (the gradient contrast), memoized
	# apart from the coefficient's; any other non-"conditional" estimand was refused by the validator
	# (edi_unified_wald_refuse_sandwich_estimand()), and a "coefficient" one is the coefficient's sandwich.
	estimand = edi_effective_estimand(private)
	rule = edi_unified_wald_sandwich_estimand_rule(self, estimand)
	if (is.na(rule)) stop(sprintf("edi_wald(se = \"%s\") reached the sandwich implementation under estimand = \"%s\", which it does not compute", se, estimand))
	marginal = if (identical(rule, "delta")) estimand else NULL
	if (!is.null(marginal)) key = paste0(key, "|estimand_", marginal)
	if (!is.null(cache[[key]])) return(cache[[key]])
	# v1.1.0-TODO-294 TODO-4: the tier-2 GLM classes (helper_robust_sandwich.R)
	# v1.1.0-TODO-294 TODO-6: the tier-4 cluster classes share it (private$wald_cluster_parts(), CR types only)
	kind = edi_unified_wald_sandwich_kind(self)
	# v1.1.0-TODO-294 TODO-5: the tier-3 likelihood / M-estimator classes (private$wald_likelihood_parts(), "classical"
	# where the bread is an inverse information, HC0 / HC1, CR0a / CR0b / CR1)
	if (kind %in% c("glm", "cluster", EDI_UNIFIED_WALD_TIER3_KINDS)) {
		cache[[key]] = edi_unified_wald_glm_sandwich_fit(self, private, se, nuisance, estimand = marginal, kind = kind, density = density)
		private$cached_values$wald_sandwich = cache
		return(cache[[key]])
	}
	if (!is.null(marginal)) stop("a delta-method marginal sandwich reached the least-squares sandwich implementation")
	if (identical(nuisance, "estimated")) stop("edi_wald(nuisance = \"estimated\") reached a sandwich implementation without nuisance parameters")
	if (!is.null(density)) stop("edi_wald(quantile_kernel = , quantile_bandwidth = ) reached a sandwich implementation without a kernel-density bread")
	na_fit = function(reason) list(estimate = NA_real_, se = NA_real_, na_reason = reason)
	parts = if (is.function(private$wald_linear_parts)) private$wald_linear_parts() else NULL
	out = if (is.null(parts)) na_fit("sandwich_design_unavailable") else tryCatch({
		X = as.matrix(parts$X); storage.mode(X) = "double"
		y = as.numeric(parts$y); j = as.integer(parts$j)
		n = nrow(X); k = ncol(X)
		if (n != length(y) || j < 1L || j > k || n <= k || !all(is.finite(X)) || !all(is.finite(y))) stop("sandwich_design_unusable")
		ols = fast_ols_with_var_cpp(X, y, j = j)
		b = as.numeric(ols$b)
		if (length(b) != k || !all(is.finite(b))) stop("sandwich_fit_unavailable")
		# the class's own fit must be the one the sandwich describes
		est_class = suppressWarnings(as.numeric(private$cached_values$beta_hat_T)[1L])
		if (length(est_class) == 1L && is.finite(est_class) && abs(b[j] - est_class) > 1e-8 * max(1, abs(est_class))) stop("sandwich_fit_differs_from_class_fit")
		res = list(estimate = b[j], n = n, k = k, df_residual = n - k, na_reason = NA_character_)
		if (identical(se, "classical")) {
			res$se = if (is.finite(ols$ssq_b_j) && ols$ssq_b_j > 0) sqrt(ols$ssq_b_j) else NA_real_
			if (!is.finite(res$se)) res$na_reason = "classical_variance_unavailable"
		} else {
			cluster = se %in% EDI_UNIFIED_WALD_CR_SE
			ids = if (cluster) edi_unified_wald_cluster_ids(self) else NULL
			if (cluster && is.null(ids)) stop("cluster_ids_unavailable")
			bread = ols_hc2_setup_cpp(X)$bread
			e = y - as.numeric(X %*% b)
			h = hc_meat_cpp(NULL, e, X, bread, se, cluster_ids = ids,
				contrast = if (se %in% EDI_UNIFIED_WALD_BM_SE) as.numeric(seq_len(k) == j) else NULL,
				theta = if (identical(se, "CR2b")) rep(1, n) else NULL,
				unweighted_ols = TRUE, warn = FALSE)
			v = h$vcov[j, j]
			# the full covariance, for the beta_j rows of get_summary() (v1.1.0-TODO-298 part 3)
			res$vcov = h$vcov
			res$vcov_names = colnames(X)
			# DECISION-v1.1.0-TODO-298b (c): each coefficient's own df, computed on demand by get_summary()
			if (se %in% EDI_UNIFIED_WALD_BM_SE) res$df_for_contrast = function(cv) {
				h2 = hc_meat_cpp(NULL, e, X, bread, se, cluster_ids = ids, contrast = as.numeric(cv),
					theta = if (identical(se, "CR2b")) rep(1, n) else NULL, unweighted_ols = TRUE, warn = FALSE)
				list(df_bell_mccaffrey = h2$df_bell_mccaffrey, df_imbens_kolesar = h2$df_imbens_kolesar, df_clusters = h2$df_clusters)
			}
			res$se = if (is.finite(v) && v > 0) sqrt(v) else NA_real_
			res$na_reason = if (!is.na(h$na_reason)) h$na_reason else if (!is.finite(res$se)) "sandwich_variance_unavailable" else NA_character_
			res$df_bell_mccaffrey = h$df_bell_mccaffrey
			res$df_imbens_kolesar = h$df_imbens_kolesar
			res$df_clusters = h$df_clusters
			res$n_clusters = h$n_clusters
			res$zero_block_clusters = length(h$zero_block_clusters)
			res$leverage_one_units = length(h$leverage_one_units)
		}
		res
	}, error = function(e) na_fit(conditionMessage(e)))
	cache[[se]] = out
	private$cached_values$wald_sandwich = cache
	out
}

#' The reference df of a resolved (se, df) pair on a sandwich fit `fit`; Inf is the normal reference.
#' @keywords internal
#' @noRd
edi_unified_wald_sandwich_df = function(fit, df) {
	if (is.numeric(df)) return(as.numeric(df))
	v = switch(df, normal = Inf, residual = fit$df_residual, clusters = fit$df_clusters,
		bell_mccaffrey = fit$df_bell_mccaffrey, imbens_kolesar = fit$df_imbens_kolesar, NA_real_)
	v = suppressWarnings(as.numeric(v))
	if (length(v) != 1L || is.na(v) || v <= 0) NA_real_ else v
}

#' One Wald verb on a sandwich SE type: compute_se() / compute_pval() / compute_ci() from the estimate, the
#' SE and the reference df of the resolved spec (t(df), or the normal for df = Inf). An unavailable SE or df
#' is NA with the Wald NA warning and the classed reason (e.g. "leverage_one"), never another procedure.
#' @keywords internal
#' @noRd
edi_unified_wald_sandwich_dispatch = function(self, private, a, verb, call, old_delta) {
	nuisance = a$nuisance %||% "held_fixed"
	# a class's per-call notices about its fit (InferenceCountRobustPoisson's covariate drop), raised on every call
	# like its own Wald's, whether or not the sandwich below comes from the object's cache
	if (is.function(private$wald_sandwich_call_notices)) private$wald_sandwich_call_notices()
	# v1.1.0-TODO-294 plan TODO-12: the quantile classes' density kernel / bandwidth (NULL at the defaults)
	density = edi_unified_wald_quantile_options(a)
	fit = edi_unified_wald_sandwich_fit(self, private, a$se, nuisance, density = density)
	# A response constant within each arm has every residual zero, so any HC / CR variance is zero in exact
	# arithmetic and a computed positive one is round-off (~1e-16): it would give a zero-width interval with a
	# finite p-value. Explained NA instead, as the class's own Wald does (edi_wald_na_reason()).
	if (is.finite(fit$se) && identical(edi_wald_outcome_arm_status(private), "no_outcome_variation_within_arms")) {
		fit$se = NA_real_
		fit$na_reason = "no_outcome_variation_within_arms"
	}
	dfv = if (is.finite(fit$se) && !identical(a$df, "not_applicable")) edi_unified_wald_sandwich_df(fit, a$df) else NA_real_
	diag = list(se_type = a$se, df_type = if (is.character(a$df)) a$df else "number", df = dfv)
	# compute_se() has no reference distribution (df resolves to "not_applicable" for it)
	if (identical(a$df, "not_applicable")) diag$df_type = diag$df = NULL
	# DECISION-v1.1.0-TODO-294f: recorded only off the default, so existing diagnostics are unchanged
	if (identical(nuisance, "estimated")) diag$nuisance = nuisance
	# v1.1.0-TODO-294 plan TODO-12: the kernel and bandwidth of a quantile class's cluster sandwich, always recorded there
	if (isTRUE(edi_unified_robust_se_entry(self)$wald_quantile_options_supported)) {
		diag$quantile_kernel = a$quantile_kernel %||% EDI_UNIFIED_WALD_QUANTILE_KERNELS[1L]
		diag$quantile_bandwidth = a$quantile_bandwidth %||% EDI_UNIFIED_WALD_QUANTILE_BANDWIDTHS[1L]
	}
	if (!is.null(fit$n_clusters) && !is.na(fit$n_clusters)) diag$n_clusters = fit$n_clusters
	if (isTRUE(fit$zero_block_clusters > 0)) diag$zero_block_clusters = fit$zero_block_clusters
	if (identical(verb, "se")) {
		if (!is.finite(fit$se)) return(list(value = edi_wald_unavailable_na(self, private, reason = fit$na_reason), diagnostics = diag))
		return(list(value = fit$se, diagnostics = diag))
	}
	if (!is.finite(fit$se) || !is.finite(fit$estimate) || is.na(dfv)) {
		reason = if (!is.na(fit$na_reason)) fit$na_reason else "wald_degrees_of_freedom_unavailable"
		return(list(value = edi_wald_unavailable_na(self, private, alpha = if (identical(verb, "ci")) call$alpha, reason = reason), diagnostics = diag))
	}
	# v1.1.0-TODO-294 TODO-4: a ratio (G-computation RR) runs on the log scale (helper_robust_sandwich.R)
	if (isTRUE(fit$log_scale)) return(edi_unified_wald_log_scale_value(fit, dfv, verb, call, old_delta, diag))
	edi_unified_wald_plain_value(fit$estimate, fit$se, dfv, verb, call, old_delta, diag)
}

# Refs: DECISION-v1.1.0-TODO-294g
#' The plain Wald value of a finite estimate, a finite positive SE and a reference df (Inf = the normal):
#' compute_ci() is estimate -/+ q * SE with q the 1 - alpha / 2 quantile of t(df) or the normal;
#' compute_pval() is from z = (estimate - delta) / SE with the same reference, for the call's `alternative`.
#' Shared by the sandwich SE types and the class's own / jackknife SE with an explicit df.
#' Returns list(value, diagnostics[, statistic]).
#' @keywords internal
#' @noRd
edi_unified_wald_plain_value = function(estimate, se, dfv, verb, call, delta, diag) {
	if (identical(verb, "ci")) {
		alpha = call$alpha
		q = if (is.finite(dfv)) stats::qt(1 - alpha / 2, df = dfv) else stats::qnorm(1 - alpha / 2)
		ci = c(estimate - q * se, estimate + q * se)
		names(ci) = edi_ci_names(alpha)
		return(list(value = ci, diagnostics = diag))
	}
	z = (estimate - delta) / se
	p_two = if (is.finite(dfv)) 2 * stats::pt(-abs(z), df = dfv) else 2 * stats::pnorm(-abs(z))
	alt = call$alternative %||% "two.sided"
	list(value = edi_one_sided_pval_from_signed(p_two, z, alt), diagnostics = diag,
		statistic = list(statistic = z, df = dfv, name = if (is.finite(dfv)) "t" else "z", reference = if (is.finite(dfv)) "t" else "normal"))
}

# Refs: DECISION-v1.1.0-TODO-294g; DECISION-v1.1.0-TODO-272d (b′); DECISION-v1.1.0-TODO-294j (c); DECISION-v1.1.0-TODO-294o (b)
#' compute_pval() / compute_ci() of edi_wald() with the class's own SE or the jackknife SE and an explicit df
#' (a number, Inf or "normal"): the plain Wald value from the estimate and SE the
#' class's own Wald (or jackknife-Wald) procedure uses, with t(df) / the normal in place of the class's own
#' reference distribution. The SE is the one compute_se() returns for the same spec (df does not change it);
#' the estimate is compute_estimate()'s for the class SE and the jackknife-Wald's own centre (the
#' bias-corrected jackknife estimate) for the jackknife SE. An unusable SE or estimate gives the Wald NA with
#' its reason.
#' A raw ratio estimand with the class's own SE (get_estimand_type() "RR": the g-computation risk-ratio
#' classes) runs on the log scale instead, as their own Wald and the sandwich SE types do:
#' SE(log RR) = SE / RR, interval exp(log RR -/+ q * SE(log RR)), statistic
#' (log RR - log delta) / SE(log RR) (edi_unified_wald_log_scale_value()). The other classes whose own interval
#' is not estimate -/+ q * SE (Hodges-Lehmann, Poisson, Poisson KK GEE) keep the plain Wald.
#' With the jackknife SE such a class keeps its own log-scale jackknife-Wald (centre log RR, the jackknife SE of
#' the log replicates, edi_rr_jackknife_log_summary()) and the explicit df changes only the quantile / reference.
#' @keywords internal
#' @noRd
edi_unified_wald_own_se_explicit_df_dispatch = function(self, private, a, verb, call, old_delta, run) {
	jk = inherits(a$se, "edi_spec")
	dfv = if (identical(a$df, "normal")) Inf else as.numeric(a$df)
	diag = c(list(se_type = if (jk) "jackknife" else "class_default", df_type = if (is.character(a$df)) a$df else "number", df = dfv),
		edi_unified_info_source(self))
	# DECISION-v1.1.0-TODO-294o (b): a raw ratio's own jackknife-Wald is built on the log scale
	# (edi_rr_jackknife_log_summary(): centre log RR, SE of the log replicates); the explicit df swaps only its reference
	if (jk && edi_unified_wald_raw_ratio(private)) {
		s = run(function() suppressWarnings(edi_rr_jackknife_log_summary(self, private, unit = a$se$args$unit)))
		if (!is.null(s$reason)) {
			reason = if (is.character(s$reason) && !is.na(s$reason)) s$reason else (private$cached_values$nonestimable_reason %||% "jackknife_unavailable")
			return(list(value = edi_wald_unavailable_na(self, private, alpha = if (identical(verb, "ci")) call$alpha, reason = reason),
				nonest = reason, diagnostics = diag))
		}
		return(edi_unified_wald_log_scale_value(list(log_estimate = s$log_est, log_se = s$se_log), dfv, verb, call, old_delta, diag))
	}
	if (jk) {
		se = run(function() suppressWarnings(private$compute_jackknife_std_error_private(unit = a$se$args$unit)))
		js = run(function() tryCatch(private$compute_jackknife_summary(unit = private$normalize_jackknife_unit(a$se$args$unit)), error = function(e) NULL))
		est = suppressWarnings(as.numeric(js$estimate)[1L])
	} else {
		se = run(function() edi_unified_wald_se(self, private))
		est = run(function() suppressWarnings(as.numeric(self$compute_estimate())[1L]))
	}
	se = suppressWarnings(as.numeric(se)[1L])
	problem = edi_unified_se_problem(se)
	if (!is.null(problem) || length(est) != 1L || !is.finite(est)) {
		reason = if (!is.null(problem)) edi_unified_se_reason(private, problem, est, se) else
			if (jk) "jackknife_estimate_unavailable" else (private$cached_values$nonestimable_reason %||% "estimate_unavailable")
		return(list(value = edi_wald_unavailable_na(self, private, alpha = if (identical(verb, "ci")) call$alpha, reason = reason),
			nonest = reason, diagnostics = diag))
	}
	# DECISION-v1.1.0-TODO-294j (c): a raw ratio (risk ratio) runs on the log scale; compute_se() stays the ratio's SE
	if (!jk && edi_unified_wald_raw_ratio(private)) {
		if (!(est > 0)) {
			return(list(value = edi_wald_unavailable_na(self, private, alpha = if (identical(verb, "ci")) call$alpha, reason = "ratio_estimate_not_positive"),
				nonest = "ratio_estimate_not_positive", diagnostics = diag))
		}
		return(edi_unified_wald_log_scale_value(list(log_estimate = log(est), log_se = se / est), dfv, verb, call, old_delta, diag))
	}
	edi_unified_wald_plain_value(est, se, dfv, verb, call, old_delta, diag)
}

# Refs: DECISION-v1.1.0-TODO-294j (c)
#' TRUE for a class whose estimand is a raw ratio reported on the ratio scale with a delta-method SE of the ratio
#' and a log-scale Wald (get_estimand_type() "RR": InferenceIncidGCompRiskRatio, InferenceIncidKKGCompRiskRatio;
#' the same signal as bootstrap_estimand_is_raw_ratio()).
#' @keywords internal
#' @noRd
edi_unified_wald_raw_ratio = function(private) {
	identical(tryCatch(as.character(private$get_estimand_type())[1L], error = function(e) NA_character_), "RR")
}

# Refs: DECISION-v1.1.0-TODO-272d (b′)
#' edi_wald() under an estimate type whose vocabulary entry names its own standard error (se_method; Phase 4
#' item R3): the type's estimate (compute_estimate() in the call's estimate context) and the SE its private
#' se_method returns, with the class's reference df (an explicit numeric df / "normal" where given). An
#' unusable SE or estimate gives the Wald NA with its reason.
#' @keywords internal
#' @noRd
edi_unified_wald_typed_se_dispatch = function(self, private, a, verb, call, old_delta, run, se_method) {
	est = run(function() suppressWarnings(as.numeric(self$compute_estimate())[1L]))
	se = run(function() suppressWarnings(as.numeric(private[[se_method]]())[1L]))
	dfv = if (identical(a$df, "normal")) Inf else if (is.numeric(a$df)) as.numeric(a$df) else {
		d = suppressWarnings(as.numeric(private$cached_values$df)[1L])
		if (length(d) == 1L && is.finite(d)) d else Inf
	}
	diag = c(list(se_type = paste0("estimate_type:", call$estimate_type), se_method = se_method, df = dfv), edi_unified_info_source(self))
	problem = edi_unified_se_problem(se)
	if (identical(verb, "se")) {
		if (is.null(problem)) return(list(value = se, diagnostics = diag))
		return(list(value = NA_real_, nonest = edi_unified_se_reason(private, problem, est, se), diagnostics = diag))
	}
	if (!is.null(problem) || length(est) != 1L || !is.finite(est)) {
		reason = if (!is.null(problem)) edi_unified_se_reason(private, problem, est, se) else (private$cached_values$nonestimable_reason %||% "estimate_unavailable")
		return(list(value = edi_wald_unavailable_na(self, private, alpha = if (identical(verb, "ci")) call$alpha, reason = reason),
			nonest = reason, diagnostics = diag))
	}
	edi_unified_wald_plain_value(est, se, dfv, verb, call, old_delta, diag)
}

# ---- edi_wald() ---------------------------------------------------------------------------------------

edi_register_unified_family("wald",
	schema = list(
		constructor = "edi_wald", label = "Wald", verbs = c("se", "pval", "ci"),
		args = list(
			se = edi_schema_arg("choice", EDI_UNIFIED_SE_VALUES, aliases = EDI_UNIFIED_SE_ALIASES, object_ok = TRUE,
				doc = "standard error; an edi_jackknife() spec is accepted and means \"jackknife\" with that unit",
				# v1.1.0-TODO-294 TODO-2: the design dependence of the sandwich types (the named predicates below)
				requires = list(cluster_design = EDI_UNIFIED_WALD_CR_SE, no_cluster_design = EDI_UNIFIED_WALD_UNIT_ONLY_SE)),
			df = edi_schema_arg("choice", c("class_default", "bell_mccaffrey", "imbens_kolesar", "clusters", "residual", "normal"),
				number_ok = TRUE, lower = 0, doc = "reference distribution degrees of freedom; a positive number or Inf"),
			information = edi_schema_arg("choice", EDI_UNIFIED_INFORMATION_ARG_VALUES, resolved_only = "not_applicable",
				doc = "information matrix"),
			# DECISION-v1.1.0-TODO-294f: a separately estimated nuisance parameter (NegBin's log theta) held at its
			# estimate (the sandwich-package convention, every 1.0.x SE) or estimated (the full M-estimator sandwich,
			# HC0 / HC1 only). Left out of the printed spec at its default, so procedure_used() text is unchanged.
			nuisance = edi_schema_arg("choice", c("held_fixed", "estimated"), default = "held_fixed", print_omit = "held_fixed",
				doc = "nuisance parameter in the sandwich: held at its estimate, or estimated with the coefficients (HC0 / HC1 only)"),
			# v1.1.0-TODO-294 plan TODO-12 (DECISION-v1.1.0-TODO-294z): the kernel and bandwidth of the density estimate in
			# the bread of the quantile-regression cluster sandwich (CR types on the quantile classes only). Left out of the
			# printed spec at their defaults.
			quantile_kernel = edi_schema_arg("choice", EDI_UNIFIED_WALD_QUANTILE_KERNELS, default = "gaussian", print_omit = "gaussian",
				doc = "kernel of the density estimate in the quantile-regression cluster sandwich: Gaussian (quantreg se = \"ker\") or uniform (Stata qreg2)"),
			quantile_bandwidth = edi_schema_arg("choice", EDI_UNIFIED_WALD_QUANTILE_BANDWIDTHS, default = "hall_sheather", print_omit = "hall_sheather",
				doc = "bandwidth rule of that density estimate: Hall-Sheather or Bofinger")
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
			# DECISION-v1.1.0-TODO-294g: "normal" (= Inf) goes with every se, as a number does
			# v1.1.0-TODO-314: the sandwich types only under an estimand the class's sandwich computes
			se = if (is.na(edi_unified_wald_sandwich_estimand_rule(ctx$inf, ctx$estimand))) setdiff(ctx$support$wald_se_types, EDI_UNIFIED_WALD_SANDWICH_SE) else ctx$support$wald_se_types,
			df = union(ctx$support$wald_df_types, "normal"), information = ctx$info_vals,
			# DECISION-v1.1.0-TODO-294f: read live from the robust-SE registry
			nuisance = edi_unified_wald_nuisance_values(ctx$inf),
			# v1.1.0-TODO-294 plan TODO-12: read live from the robust-SE registry
			quantile_kernel = edi_unified_wald_quantile_option_values(ctx$inf, "kernel"),
			quantile_bandwidth = edi_unified_wald_quantile_option_values(ctx$inf, "bandwidth"), NULL),
		# v1.1.0-TODO-294 TODO-2: an explicit se / df the class does not support is refused with the
		# registry's tier note (the generic refusal would list the values only).
		pre_validate = function(inf, spec, verb, support) {
			edi_unified_wald_refuse_unsupported(inf, spec, verb, support)
			# DECISION-v1.1.0-TODO-299al / 299am: no class SE (asymptotic_inference without wald) -> refused, naming edi_asymp(test = "native")
			edi_unified_wald_refuse_no_class_se(inf, spec, verb, support)
			# DECISION-v1.1.0-TODO-294f: nuisance = "estimated" only where the registry offers it
			edi_unified_wald_refuse_nuisance_unsupported(inf, spec, verb)
			# v1.1.0-TODO-294 plan TODO-12: a non-default density kernel / bandwidth only on the quantile classes
			edi_unified_wald_refuse_quantile_option_unsupported(inf, spec, verb)
		},
		# v1.1.0-TODO-294 TODO-2: the CR types need a cluster design, HC4 / HC4m / HC5 a design without clusters.
		value_predicates = list(
			list(arg = "se", values = EDI_UNIFIED_WALD_CR_SE, requires = "cluster_design"),
			list(arg = "se", values = EDI_UNIFIED_WALD_UNIT_ONLY_SE, requires = "no_cluster_design")),
		resolve = function(ctx) {
			a = ctx$args; is_auto = ctx$is_auto
			# v1.1.0-TODO-294 TODO-10: "auto" is the registry's ruled default (DECISION-v1.1.0-TODO-294)
			auto_df = NULL
			if (is_auto(a$se)) {
				# an explicit information matrix ("fisher" / "observed") belongs to the class's own SE, so it keeps it
				d = if (isTRUE(a$information %in% c("fisher", "observed"))) list(se = "class_default", df = NULL) else
					edi_unified_wald_auto_se(ctx$inf, ctx$support, ctx$call$estimate_type, ctx$estimand)
				a$se = d$se; auto_df = d$df
			}
			if (identical(a$se, "jackknife")) a$se = edi_jackknife()
			if (inherits(a$se, "edi_spec")) a$se = edi_resolve_spec(ctx$inf, a$se, "se", ctx$support, ctx$estimand)
			# v1.1.0-TODO-314: an explicit sandwich se under an estimand whose sandwich the class does not compute
			edi_unified_wald_refuse_sandwich_estimand(ctx$inf, a$se, ctx$verb, ctx$estimand, ctx$support)
			# v1.1.0-TODO-294 design point 4: df = "auto" follows the resolved se. compute_se() does not read df
			# (DECISION-v1.1.0-TODO-294g), so for it df resolves to "not_applicable", given or not: the result and
			# its memo key do not depend on a df it ignores (v1.1.0-TODO-299 Phase 4 review).
			if (identical(ctx$verb, "se")) a$df = "not_applicable"
			else if (is_auto(a$df)) a$df = auto_df %||% edi_unified_wald_default_df(a$se, ctx$support)
			sandwich = is.character(a$se) && a$se %in% EDI_UNIFIED_WALD_SANDWICH_SE
			# the information matrix belongs to the class's own (model-based) SE
			if (is_auto(a$information)) a$information = if (sandwich) "not_applicable" else ctx$info_default()
			list(args = edi_unified_mark_data_dependent(a, ctx$inf, ctx$support), seed_needed = FALSE,
				method = if (identical(ctx$verb, "ci")) "wald:ci" else "wald:pval")
		},
		# The class SE needs the class's analytic data requirement (EDI_INFERENCE_ANALYTIC_DATA_REQUIREMENTS);
		# the jackknife-Wald does not.
		post_validate = function(inf, spec, verb, support) {
			# v1.1.0-TODO-294 design point 4: the se / df pair, after "auto" resolution
			edi_unified_wald_check_pair(inf, spec, verb)
			# DECISION-v1.1.0-TODO-294f: nuisance = "estimated" with HC0 / HC1 only
			edi_unified_wald_check_nuisance_pair(inf, spec, verb)
			# v1.1.0-TODO-294 plan TODO-12: a non-default density kernel / bandwidth with a CR type only
			edi_unified_wald_check_quantile_option_pair(inf, spec, verb)
			if (is.character(spec$args$se) && spec$args$se %in% EDI_UNIFIED_WALD_SANDWICH_SE &&
					isTRUE(spec$args$information %in% c("fisher", "observed"))) {
				edi_unified_raise(inf, "wald", "wald_information_not_applicable",
					why = sprintf("edi_wald(se = \"%s\", information = \"%s\") for compute_%s(): the information matrix choice applies to the class's own SE (se = \"class_default\"), not to a sandwich SE",
						spec$args$se, spec$args$information, verb), label = "this Wald procedure")
			}
			if (inherits(spec$args$se, "edi_spec")) return(invisible(NULL))
			unmet = edi_unified_analytic_requirement_unmet(inf, support)
			if (!is.null(unmet)) edi_unified_refuse_analytic_unmet(inf, "wald", verb, spec, unmet, support)
		},
		# plan §4b: every Wald test (every SE type, the jackknife-Wald) has the signed z / t statistic.
		one_sided = function(spec, support, ...) TRUE,
		estimate_type_rule = function(inf, spec, verb, et, info) {
			# v1.1.0-TODO-294: a sandwich SE describes the raw fit only
			if (is.character(spec$args$se) && spec$args$se %in% EDI_UNIFIED_WALD_SANDWICH_SE) {
				return(edi_estimate_type_condition(inf, c("edi_estimate_type_wald_unsupported", "edi_estimate_type_procedure_unsupported"),
					sprintf("%s: %s is not available under estimate_type = \"%s\": the sandwich SE describes the raw least-squares fit only.",
						class(inf)[1L], format(spec), et), et, procedure = format(spec)))
			}
			# DECISION-v1.1.0-TODO-294g: the plain Wald of an explicit df is built from the raw estimate and its SE
			if (edi_unified_wald_own_se_explicit_df(spec$args)) {
				return(edi_estimate_type_condition(inf, c("edi_estimate_type_wald_unsupported", "edi_estimate_type_procedure_unsupported"),
					sprintf("%s: %s is not available under estimate_type = \"%s\": an explicit df gives the plain Wald interval of the raw estimate and its SE; leave df = \"class_default\" for this type's own Wald procedure.",
						class(inf)[1L], format(spec), et), et, procedure = format(spec)))
			}
			# Phase 4 item R3: a type whose vocabulary entry lists the Wald family (its own SE: se_method)
			if ("wald" %in% info$families && !inherits(spec$args$se, "edi_spec")) return(NULL)
			edi_estimate_type_condition(inf, c("edi_estimate_type_wald_unsupported", "edi_estimate_type_procedure_unsupported"),
				sprintf("%s: %s is not available under estimate_type = \"%s\": that type has no standard error of its own (class registry).",
					class(inf)[1L], format(spec), et), et, procedure = format(spec))
		},
		call_state = function(self, call, st) {
			# An explicit information choice runs the asymptotic method under testing_type = "wald", the 1.0.x
			# path that honours the information argument.
			if (!inherits(call$spec$args$se, "edi_spec") && isTRUE(call$spec$args$information %in% c("fisher", "observed"))) st$testing_type = "wald"
			st
		},
		old_args = function(ctx) ctx$scalar,
		dispatch = function(ctx) {
			self = ctx$self; private = ctx$private; call = ctx$call; a = ctx$a; verb = ctx$verb; run = ctx$run
			jk = inherits(a$se, "edi_spec")
			old_delta = call$old_delta %||% call$delta
			# Phase 4 item R3: an estimate type with its own SE (vocabulary se_method, e.g. a Cox-Snell
			# correction) gives the Wald value from that type's estimate and SE.
			se_method = if (!jk && !identical(call$estimate_type, "raw")) edi_estimate_type_info(private, call$estimate_type)$se_method
			if (is.character(se_method)) return(edi_unified_wald_typed_se_dispatch(self, private, a, verb, call, old_delta, run, se_method))
			# v1.1.0-TODO-294 TODO-2 / TODO-3: a sandwich SE type is computed by the class's sandwich
			# implementation (the C++ engine), with its own statistic and reference df.
			if (!jk && a$se %in% EDI_UNIFIED_WALD_SANDWICH_SE) {
				return(run(function() edi_unified_wald_sandwich_dispatch(self, private, a, verb, call, old_delta)))
			}
			# DECISION-v1.1.0-TODO-313b: information = "fisher" on a class whose Fisher information is the expected
			# information gives the SE, CI and p-value from the Fisher hook at the MLE (EDI_INFORMATION_POLICY$wald_*)
			if (!jk && edi_information_wald_uses_fisher_hook(class(self), a$information)) {
				return(run(function() edi_unified_wald_fisher_dispatch(self, private, a, verb, call, old_delta)))
			}
			# DECISION-v1.1.0-TODO-294g: the class's own SE (or the jackknife SE) with an explicit df is a plain
			# Wald test / interval (on the log scale for a risk ratio, DECISION-v1.1.0-TODO-294j); compute_se()
			# below does not read df.
			if (!identical(verb, "se") && edi_unified_wald_own_se_explicit_df(a)) {
				return(edi_unified_wald_own_se_explicit_df_dispatch(self, private, a, verb, call, old_delta, run))
			}
			seen = new.env(parent = emptyenv())
			# DECISION-v1.1.0-TODO-272d (b′): a missing, zero or non-finite SE gives NA with a reason, never an error.
			if (identical(verb, "se")) {
				value = edi_unified_note_na_warnings(seen, function() {
					if (jk) run(function() private$compute_jackknife_std_error_private(unit = a$se$args$unit))
					else run(function() edi_unified_wald_se(self, private))
				})
				problem = edi_unified_se_problem(value)
				if (is.null(problem)) return(list(value = value, diagnostics = edi_unified_wald_info_diag(self, a)))
				est = if (jk) NULL else suppressWarnings(as.numeric(private$cached_values$beta_hat_T)[1L])
				# an NA estimate keeps the fit's own reason
				nonest = if (jk || isTRUE(is.finite(est))) edi_unified_se_reason(private, problem, est, value, jackknife = jk)
				return(list(value = NA_real_, nonest = nonest, diagnostics = edi_unified_wald_info_diag(self, a)))
			}
			guard = edi_unified_note_na_warnings(seen, function() edi_unified_wald_na_guard(self, private, verb, call$alpha, function() if (jk) {
				run(function() if (identical(verb, "ci")) private$compute_jackknife_wald_confidence_interval_private(alpha = call$alpha, unit = a$se$args$unit)
					else private$compute_jackknife_wald_two_sided_pval_private(delta = old_delta, unit = a$se$args$unit))
			} else if (a$information %in% c("fisher", "observed")) {
				run(function() if (identical(verb, "ci")) private$compute_asymp_confidence_interval_private(alpha = call$alpha) else private$compute_asymp_two_sided_pval_private(delta = old_delta))
			} else {
				ctx$old()
			}, jk_unit = if (jk) a$se$args$unit, run = run))
			value = guard$value
			if (isTRUE(guard$se_error)) {
				# a refusal of the one-sided call still raises: it does not depend on the data
				if (identical(verb, "pval") && !identical(call$alternative %||% "two.sided", "two.sided")) {
					edi_unified_refuse_one_sided_combined(self, private, call$spec, call$alternative)
				}
				return(list(value = value, nonest = guard$nonest, diagnostics = edi_unified_wald_info_diag(self, a)))
			}
			statistic = NULL
			if (identical(verb, "pval")) {
				# The statistic below re-runs the class's own procedure: a procedure-NA warning the value's
				# call already raised is not raised again (one per call, as in 1.0.x; e.g. KMDiff's
				# edi_km_median_not_reached_warning).
				run = edi_unified_run_dedup_na_warnings(run, seen)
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
			# DECISION-v1.1.0-TODO-294w (b): the class's own (or jackknife) Wald records the reference df it used, where it has one
			diag = c(edi_unified_wald_info_diag(self, a), edi_unified_wald_own_reference_diag(self, private, jk, a, run, verb, value, call$alpha, statistic))
			list(value = value, statistic = statistic, nonest = guard$nonest, diagnostics = diag)
		},
		draws_plan = function(call) {
			a = call$spec$args
			if (inherits(a$se, "edi_spec")) list("jackknife:draws", list(unit = a$se$args$unit))
		},
		# The sandwich types' design predicates read the object's design (cluster ids), so they are not
		# cached across objects.
		design_free = function(spec) !inherits(spec$args$se, "edi_spec") && !(spec$args$se %in% EDI_UNIFIED_WALD_SANDWICH_SE) &&
			!isTRUE(attr(spec$args, "edi_data_dependent", exact = TRUE))
	),
	shorthands = list(wald = list("wald")),
	predicates = list(no_interval_censoring = edi_unified_predicate_no_interval_censoring,
		cluster_design = edi_unified_predicate_cluster_design, no_cluster_design = edi_unified_predicate_no_cluster_design)
)

# Refs: unified_procedure_api.md §4 and §4a; v1.1.0-TODO-299; v1.1.0-TODO-294; DECISION-v1.1.0-TODO-294; DECISION-v1.1.0-TODO-294d; DECISION-v1.1.0-TODO-294t; DECISION-v1.1.0-TODO-295; DECISION-v1.1.0-TODO-294u; DECISION-v1.1.0-TODO-294c; DECISION-v1.1.0-TODO-294l; DECISION-v1.1.0-TODO-294p; v1.1.0-TODO-289; DECISION-v1.1.0-TODO-294b; DECISION-v1.1.0-TODO-294g; DECISION-v1.1.0-TODO-294j; DECISION-v1.1.0-TODO-294o; v1.1.0-TODO-313; DECISION-v1.1.0-TODO-313b; DECISION-v1.0.6-TODO-215a; DECISION-v1.1.0-TODO-313a; DECISION-v1.1.0-TODO-294f; DECISION-v1.1.0-TODO-294n; DECISION-v1.1.0-TODO-294m
#' Procedure specifications for the unified inference verbs
#'
#' Each constructor names one procedure family and its tuning.
#' Every argument is validated against the package's family schema; whether a given
#' inference class supports a value is checked against the class registry when the verb runs.
#' \code{"auto"} values are resolved deterministically by the verb and recorded in the result (see
#' \code{procedure_used()}).
#'
#' @param se Standard error. The vocabulary, one meaning per name in every class:
#'   \itemize{
#'     \item \code{"auto"} (default): the class's default (robust wherever the
#'       class can compute it), from the robust-SE registry. On a design without
#'       clusters: \code{"HC2"} with the Bell-McCaffrey t reference (\code{df = "auto"}) on
#'       \code{InferenceContinOLS}, \code{InferenceContinLin} and \code{InferenceIncidRiskDiff}; \code{"HC2"} on
#'       the weighted hat matrix with the normal reference on \code{InferenceIncidLogRegr},
#'       \code{InferenceIncidProbitRegr}, \code{InferenceIncidLogBinomial}, \code{InferenceIncidModifiedPoisson},
#'       \code{InferenceIncidBinomialIdentityRiskDiff}, \code{InferenceCountPoisson},
#'       \code{InferenceCountQuasiPoisson}, \code{InferenceCountRobustPoisson}, \code{InferenceCountNegBin},
#'       \code{InferencePropFractionalLogit} and, through the delta method on their working fit,
#'       \code{InferenceIncidGCompRiskDiff}, \code{InferenceIncidGCompRiskRatio} (log scale) and
#'       \code{InferencePropGCompMeanDiff}. On a cluster design (a cluster-randomized design's clusters, or KK
#'       matched pairs with reservoir subjects as singletons) all of these resolve to \code{"CR2b"}
#'       (\code{"CR2"}) with the Bell-McCaffrey df. \code{InferenceAllSimpleAverageDiff} keeps its own Welch
#'       interval (\code{"class_default"}; its unpooled SE is already HC2) on a design without clusters and
#'       resolves to \code{"CR2b"} with the Bell-McCaffrey df on a cluster design.
#'       \code{InferenceAllSimpleMeanDiffPooledVar} keeps its pooled SE: \code{"classical"} with the
#'       \code{"residual"} t(n - p) reference, and its own Wald (\code{"class_default"}) on a cluster design.
#'       Every other class resolves to its own SE (\code{"class_default"}) until a
#'       robust type for it ships (planned for EDI v1.1.0; see the EDI roadmap on GitHub), so \code{"auto"} never names a type the class does not
#'       support. \code{"auto"} is also \code{"class_default"} under a non-raw \code{estimate_type}, for an
#'       estimand other than the conditional one, and with an explicit \code{information = "fisher"} or
#'       \code{"observed"}. The resolved value is recorded in the result (\code{procedure_used()}), and the
#'       no-argument \code{get_summary()} table uses the same default sandwich on every coefficient row.
#'       For \code{summary(lm())} / \code{summary(glm())} numbers pass \code{se = "classical"}.
#'     \item \code{"class_default"}: the class's own SE, with its own reference distribution. What it is depends
#'       on the class: the model-based SE (\code{InferenceContinOLS}), an SE that is already robust (HC2 on
#'       \code{InferenceContinLin}, HC0 on \code{InferenceIncidRiskDiff}), the unpooled Neyman SE with Welch's df
#'       (\code{InferenceAllSimpleAverageDiff}), the pooled SE, the observed-information SE
#'       (\code{InferenceIncidProbitRegr}), or a specialised estimator (e.g. \code{nid} for quantile regression,
#'       DeLong, the pair jackknife, Kaplan-Meier). Each class's help page names its own SE in its "Wald standard
#'       errors" section. It is the only SE on classes whose robust types have not shipped, and the only one on
#'       which \code{information} can choose between the observed and the expected (Fisher) information.
#'     \item \code{"classical"}: the model-based SE (\code{summary(lm())}'s \eqn{\hat\sigma^2 (X'X)^{-1}}{sigma-hat^2 (X'X)^(-1)},
#'       \code{summary(glm())}'s dispersion-scaled inverse information).
#'     \item \code{"HC0"}, \code{"HC1"} (Stata's \code{robust}), \code{"HC2"}, \code{"HC3"}, \code{"HC4"},
#'       \code{"HC4m"}, \code{"HC5"}: heteroskedasticity-consistent sandwich types, matching
#'       \code{sandwich::vcovHC(type = )} (on a GLM through the leverage of the weighted hat matrix). HC4, HC4m
#'       and HC5 weight each unit by its own leverage and are refused on cluster designs.
#'     \item On cluster designs only (a cluster-randomized design's clusters, or KK matched pairs with reservoir
#'       subjects as singletons): \code{"CR0a"} (alias \code{"CR0"}), \code{"CR0b"} (CR0a times G/(G - 1)),
#'       \code{"CR1"} (G/(G - 1) (n - 1)/(n - p), \code{sandwich::vcovCL(type = "HC1")} and clubSandwich's
#'       \code{"CR1S"}), \code{"CR2a"} (the whitened \eqn{(I - H_{gg})^{-1/2}}{(I - H_gg)^(-1/2)} adjustment on the
#'       \eqn{W^{1/2}}{W^(1/2)}-weighted rows), \code{"CR2b"} (alias \code{"CR2"}, clubSandwich's \code{"CR2"}; equal
#'       to CR2a on a least-squares fit) and \code{"CR3"}. A cluster whose whole \eqn{I - H_{gg}}{I - H_gg} block is zero
#'       contributes zero to CR2 / CR3. On the quantile-regression classes the CR types are Parente and Santos
#'       Silva's (2016) cluster sandwich with a kernel-density bread (\code{quantile_kernel},
#'       \code{quantile_bandwidth} below).
#'     \item \code{"jackknife"} or an \code{edi_jackknife()} spec: the class's jackknife SE, where the class has
#'       a jackknife.
#'     \item \code{"bootstrap"}: in the vocabulary, not accepted by any class's Wald procedure yet.
#'   }
#'   The sandwich types (\code{"classical"}, HC, CR) are supported per class, in tiers:
#'   tier 1 on the four least-squares classes above and \code{InferenceAllSimpleMeanDiffPooledVar};
#'   tier 2 on the ten GLM classes above and, through the delta method on their working fit,
#'   \code{InferenceIncidGCompRiskDiff}, \code{InferenceIncidGCompRiskRatio} (on the log scale) and
#'   \code{InferencePropGCompMeanDiff}. Other classes refuse them with the registry's reason. At a boundary MLE
#'   (some fitted probability at 0 or 1) every \code{"classical"}, HC and CR value of
#'   \code{InferenceIncidLogBinomial} and \code{InferenceIncidBinomialIdentityRiskDiff} is NA with reason
#'   \code{wald_mle_on_parameter_space_boundary}, except on an identity-binomial fit
#'   with the treatment as its only covariate. \code{se} changes only SE-based
#'   procedures: the Wald test and interval here and, through their own \code{se} argument, the studentized
#'   resampling statistics of \code{edi_bootstrap()} (types \code{"studentized"}, \code{"bootstrap-t"},
#'   \code{"symmetric-percentile-t"}) and \code{edi_rand_bootstrap()} (\code{"studentized"},
#'   \code{"symmetric-percentile-t"}). Those accept the values listed here for the class (the sandwich types
#'   with the same design restrictions) except the jackknife: each replicate's SE is the named type computed on
#'   that replicate's fit, a resampled cluster or pair counting as its own cluster each time it is drawn, and the
#'   observed estimate is studentized by the same type; \code{"auto"} resolves as it does for
#'   \code{edi_wald()} (the class's default SE on this design), and \code{"not_applicable"} for the other types, which divide by no SE (an
#'   explicit \code{se} with them is refused). The Bayesian bootstrap (\code{weights = "bayesian"}) takes the
#'   class's own SE only, since its replicates are weighted refits.
#'   \code{edi_randomization(statistic = "studentized")} is planned for EDI v1.1.0 (see the EDI roadmap on GitHub) and refused
#'   today; \code{edi_randomization()}'s \code{se} resolves to \code{"not_applicable"}. \code{se} does not
#'   change the likelihood-ratio, score and gradient tests (their variance is \code{edi_asymp(variance = )}) or
#'   the exact and rank tests.
#' @param df Degrees of freedom of the reference t distribution of the Wald test and interval:
#'   \itemize{
#'     \item \code{"auto"} (default) follows the resolved \code{se}: \code{"class_default"} for the class's own
#'       SE and the jackknife SE; \code{"bell_mccaffrey"} for HC2 on a least-squares (tier-1) fit and for CR2a /
#'       CR2b; \code{"clusters"} for the other CR types; \code{"residual"} for \code{"classical"} and the other HC
#'       types on a least-squares fit; else \code{"normal"} (so HC2 and the other HC types on a GLM use the
#'       normal reference).
#'     \item \code{"class_default"}: the class's own reference distribution.
#'     \item \code{"bell_mccaffrey"}: the Bell-McCaffrey / Satterthwaite df under working independence (Bell and
#'       McCaffrey 2002; Pustejovsky and Tipton 2018), matching \code{clubSandwich::coef_test(test =
#'       "Satterthwaite")} and \code{dfadjust::dfadjustSE(IK = FALSE)}.
#'     \item \code{"imbens_kolesar"}: Imbens and Kolesar's (2016) df under an estimated equicorrelated working
#'       model (\code{dfadjust::dfadjustSE(IK = TRUE)}); least-squares fits only, and equal to
#'       \code{"bell_mccaffrey"} for HC2.
#'     \item \code{"clusters"}: t(G - 1), G the number of clusters (Cameron and Miller 2015).
#'     \item \code{"residual"}: t(n - p), least-squares fits only.
#'     \item \code{"normal"}, or a positive number (\code{Inf} = the normal): an explicit df.
#'   }
#'   The df rules are computed in C++, with the sandwich. Illegal pairs are refused, naming both:
#'   \code{"class_default"} goes with the class's own SE and the jackknife SE only; the Bell-McCaffrey /
#'   Imbens-Kolesar df with HC2 / CR2a / CR2b only; \code{"clusters"} with a CR type only; \code{"residual"}
#'   with \code{"classical"} and the HC / CR types only. Which rules a class offers at all is in its class
#'   support (\code{"residual"} and \code{"imbens_kolesar"} only on a least-squares fit).
#'   A number (including \code{Inf}) and \code{"normal"} go with every \code{se}: with \code{se = "class_default"}
#'   or the jackknife SE they replace the class's own reference distribution by a plain Wald one for that call,
#'   the interval estimate \eqn{\pm} q \eqn{\times} SE with q from t(df) (the normal for \code{Inf} /
#'   \code{"normal"}) and the p-value from the same distribution. The estimate is
#'   \code{compute_estimate()}'s (the bias-corrected jackknife estimate for the jackknife SE, as in the
#'   jackknife-Wald) and the SE is \code{compute_se()}'s, which \code{df} does not change. On the
#'   g-computation risk-ratio classes (\code{InferenceIncidGCompRiskRatio}, \code{InferenceIncidKKGCompRiskRatio})
#'   the class's own SE with an explicit df is used on the log scale, as their own Wald interval is: the interval
#'   is \eqn{\exp(\log \widehat{RR} \pm q \cdot SE / \widehat{RR})} (it stays above 0) and the p-value tests
#'   \eqn{\log \widehat{RR} = \log \delta}; with the jackknife SE they keep their own
#'   log-scale jackknife-Wald and the df changes only its quantile. A class whose own SE is
#'   not on the scale of its estimate refuses an explicit df with a reason naming that scale, and an explicit df
#'   with the class's own SE is refused under a non-raw \code{estimate_type}.
#'   \code{compute_se()} does not use \code{df}: for it any \code{df} the class offers resolves to
#'   \code{"not_applicable"} (the se / df pair rule is not applied), so the SE and its spec are the same for every
#'   \code{df}.
#' @param information \code{"auto"}, \code{"adaptive"} (1.0.x \code{information_preference = "auto"}),
#'   \code{"fisher"} or \code{"observed"}: the information matrix of the Wald SE, test and interval (class SE only)
#'   and of the score (Rao) test and score interval. The rules are class-registry data (\code{EDI_INFORMATION_POLICY}).
#'   The Wald SE, test and interval use the observed information at the full MLE by default
#'   (\code{"auto"} / \code{"observed"}; Efron and Hinkley 1978) and, with \code{"fisher"}, the expected (Fisher)
#'   information at the MLE, on the classes that offer it, with the class's own SE only (refused with a sandwich
#'   \code{se} and for a marginal estimand). The score test uses the information at the null fit (the treatment coefficient fixed at
#'   \code{delta}, the other parameters re-estimated) and the score interval at the null fit of every \code{delta} its
#'   search tries; there \code{"auto"} is the expected (Fisher) information (conditional on the covariates and the
#'   design, averaging over the outcome only) where the class's Fisher matrix is the
#'   expected information (or equals it everywhere, as for a canonical link), else the observed information (Rao 1948;
#'   the observed information at a null fit can give a negative statistic or an inconsistent test: Morgan, Palmer and
#'   Ridout 2007; Freedman 2007; Verbeke and Molenberghs 2007). \code{"fisher"} is offered only on those classes (the
#'   class registry's \code{information} values, derived from what each class's information matrices are). At a
#'   boundary (Kuhn-Tucker) fit of the log- and identity-binomial classes the face-restricted information is used. The
#'   likelihood-ratio and gradient tests do not use \code{information}. On a class whose Fisher and observed
#'   information are equal by theory (canonical links, a least-squares beta block) both are accepted and the result
#'   says so (\code{information_note} in its diagnostics).
#' @param nuisance How a sandwich SE treats a nuisance parameter the class estimates separately from its
#'   coefficients:
#'   \itemize{
#'     \item \code{"held_fixed"} (default, accepted on every class): the nuisance parameter is held at its
#'       estimate for every \code{se}, as \code{sandwich::vcovHC(MASS::glm.nb)} does; the HC1 factor is
#'       n / (n - p) with p the number of free coefficients.
#'     \item \code{"estimated"}: the full M-estimator sandwich over the coefficients and the nuisance parameter
#'       (its per-unit scores and the inverse observed information over both). Offered only on
#'       \code{InferenceCountNegBin} (log theta), with \code{se = "HC0"} or \code{"HC1"} only; its HC1 factor
#'       is n / (n - (p + 1)), counting log theta. Refused with the other HC types
#'       (they need the leverages of a hat matrix, which the full form does not have), the CR types,
#'       \code{"classical"}, \code{"class_default"}, the jackknife (and so with an \code{se = "auto"} that
#'       resolves to one of these), and on classes without such a parameter.
#'   }
#'   Left out of the printed spec (\code{procedure_used()}) at its default.
#' @param quantile_kernel,quantile_bandwidth The density estimate in the bread of the cluster-robust
#'   quantile-regression sandwich, on \code{InferenceContinQuantileRegr}, \code{InferencePropQuantileRegr},
#'   \code{InferenceContinKKQuantileRegrOneLik} and \code{InferencePropKKQuantileRegrOneLik} with
#'   \code{se = "CR0"} (\code{"CR0a"}), \code{"CR0b"} or \code{"CR1"} on a cluster design. That sandwich is
#'   Parente and Santos Silva's (2016): the subgradient scores \eqn{x_i(\tau - 1\{r_i < 0\})}{x_i (tau - 1{r_i < 0})}
#'   summed per cluster (a residual within \eqn{\sqrt{\epsilon}}{sqrt(eps)} of zero, i.e. a point the fit
#'   interpolates, counts as not negative and is scored \eqn{\tau}{tau}), with Powell's (1991) kernel estimate
#'   \eqn{(\sum_i \hat f_i x_i x_i')^{-1}}{(sum_i f_i x_i x_i')^(-1)} of the inverse density-weighted information as bread.
#'   \itemize{
#'     \item \code{quantile_kernel = "gaussian"} (default): the Gaussian kernel of
#'       \code{quantreg::summary.rq(se = "ker")} (Koenker 2005, \emph{Quantile Regression}, Cambridge University
#'       Press, section 3.4), so on a design where every subject is its own cluster CR0 is \code{summary.rq(se = "ker")}'s
#'       covariance. \code{quantile_kernel = "uniform"}: the uniform kernel
#'       \eqn{\hat f_i = 1\{|r_i| \le c\} / (2c)}{f_i = 1{|r_i| <= c} / (2c)} of Powell (1991), Parente and Santos
#'       Silva (2016) and Stata's \code{qreg2} (Machado, Parente and Santos Silva).
#'     \item \code{quantile_bandwidth = "hall_sheather"} (default): the Hall-Sheather (1988) bandwidth, quantreg's
#'       and \code{qreg2}'s default; \code{"bofinger"}: the Bofinger (1975) bandwidth. Either is
#'       \code{quantreg::bandwidth.rq()} at \code{alpha = 0.05} (halved until \eqn{\tau \pm h}{tau +/- h} lies in
#'       (0, 1)), times \eqn{\min(sd, IQR / 1.34)}{min(sd, IQR / 1.34)} of the residuals.
#'   }
#'   Accepted with the defaults on every class; a non-default value is refused on other classes and with any
#'   \code{se} other than the CR types (the class's own quantile SE, \code{"class_default"}, is quantreg's
#'   \code{"nid"} with its own rule). Left out of the printed spec at their defaults. Only \code{edi_wald()} has
#'   them: the studentized resampling statistics use the defaults.
#'   References: Parente, P. M. D. C. and Santos Silva, J. M. C. (2016), Quantile regression with clustered
#'   data, \emph{Journal of Econometric Methods} 5(1), 1-15, \doi{10.1515/jem-2014-0011}; Powell, J. L. (1991),
#'   Estimation of monotonic regression models under quantile restrictions, in Barnett, Powell and Tauchen (eds.),
#'   \emph{Nonparametric and Semiparametric Methods in Econometrics and Statistics}, Cambridge University Press,
#'   357-384; Koenker, R. (2005), \emph{Quantile Regression}, Cambridge University Press.
#' @return An object of class \code{edi_spec}.
#' @export
edi_wald = function(se = "auto", df = "auto", information = "auto", nuisance = "held_fixed",
		quantile_kernel = "gaussian", quantile_bandwidth = "hall_sheather") {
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
				# v1.1.0-TODO-174
				doc = "variance of the likelihood test statistic: \"model\" or \"robust\"")
		)
	),
	hooks = list(
		mode = function(spec) if (spec$args$test %in% EDI_UNIFIED_LIKELIHOOD_TESTS) "likelihood" else "native",
		# DECISION-v1.1.0-TODO-299am: the class's own asymptotic test (native, log-rank) needs asymptotic inference,
		# not a Wald standard error (`wald`); InferenceIncidNewcombeRiskDiff has the first and not the second.
		capability = function(verb, mode, spec) if (identical(mode, "likelihood")) "likelihood_tests" else "asymptotic_inference",
		supported_values = function(arg, ctx) switch(arg,
			information = ctx$info_vals,
			test = {
				tt = setdiff(ctx$testing_types %||% character(), "wald")
				if (!("likelihood_tests" %in% ctx$caps)) tt = character()
				c(tt, if (any(grepl("^lik_ratio_bartlett", tt))) "lik_ratio_bartlett",
					if (isTRUE(ctx$support$asymp_native_test)) "native", if (isTRUE(ctx$support$asymp_log_rank_test)) "log_rank")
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
			method = if (identical(test, "log_rank")) "asymp:log_rank:pval"
				else if (identical(test, "lik_ratio_bartlett")) if (ci) "asymp:lik_ratio_bartlett:ci" else "asymp:lik_ratio_bartlett:pval"
				else if (identical(test, "lik_ratio_bartlett_approx")) if (ci) "asymp:lik_ratio_bartlett_approx:ci" else "asymp:lik_ratio_bartlett_approx:pval"
				else if (ci) "asymp:dispatch:ci" else "asymp:dispatch:pval"
			not_lik = test %in% EDI_UNIFIED_ASYMP_TEST_ARG$not_likelihood
			if (is_auto(a$information)) a$information = if (not_lik) "not_applicable" else ctx$info_default()
			# The variance applies to the signed-root tests only (the Bartlett factors and the native tests ignore it).
			if (is_auto(a$variance)) a$variance = if (test %in% EDI_LIKELIHOOD_SIGNED_ROOT_TESTING_TYPES) edi_unified_lik_variance_default(ctx$inf, ctx$support, test) else "not_applicable"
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
			# v1.1.0-TODO-294 plan TODO-25: per test, the registry's robust_tests (EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES);
			# the robust gradient test is planned for v1.2.0 on the classes that do not already have it
			e = edi_lik_variance_entry(class(inf))
			if (identical(spec$args$variance, "robust") && !is.null(e) && !(spec$args$test %in% e$robust_tests)) {
				if (identical(spec$args$test, "gradient")) {
					edi_unified_raise(inf, "asymp", "robust_gradient_not_available", label = "this asymptotic test procedure",
						why = sprintf(paste0("edi_asymp(test = \"gradient\", variance = \"robust\") for compute_%s(): the robust gradient test is ",
							"planned for EDI v1.2.0 (see the EDI roadmap on GitHub); the robust score and likelihood-ratio tests are available"), verb))
				}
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
			if ("asymp" %in% info$families) return(NULL)
			edi_estimate_type_condition(inf, c("edi_estimate_type_wald_unsupported", "edi_estimate_type_procedure_unsupported"),
				sprintf("%s: %s is not available under estimate_type = \"%s\": that type has no standard error of its own (class registry).",
					class(inf)[1L], format(spec), et), et, procedure = format(spec))
		},
		ignores_estimate_type = function(spec) spec$args$test %in% EDI_UNIFIED_LIKELIHOOD_TESTS,
		call_state = function(self, call, st) {
			test = call$spec$args$test
			if (identical(test, "native") && edi_has_asymp_call_context(self$.__enclos_env__$private)) st$testing_type = "wald"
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
			# v1.1.0-TODO-294 plan TODO-25: this call's robust-to-model fallback record starts empty
			if (is.list(private$cached_values) && !is.null(private$cached_values$likelihood_test_variance_fallback))
				private$cached_values$likelihood_test_variance_fallback = NULL
			seen = new.env(parent = emptyenv())
			# DECISION-v1.1.0-TODO-272d (b′): the class's own asymptotic test is a Wald test on most classes
			# (InferenceAsymp's default); a missing, zero or non-finite SE gives NA with a reason, never an error.
			if (identical(test, "native")) {
				guard = edi_unified_note_na_warnings(seen, function() edi_unified_wald_na_guard(self, private, verb, call$alpha, ctx$old, run = run))
				if (isTRUE(guard$se_error)) return(list(value = guard$value, nonest = guard$nonest, diagnostics = edi_unified_info_source(self)))
			}
			value = if (identical(test, "native")) guard$value else edi_unified_note_na_warnings(seen, function() if (test %in% c("log_rank", "lik_ratio_bartlett", "lik_ratio_bartlett_approx")) {
				ctx$old()
			} else {
				named = switch(test, score = "score", gradient = "gradient", lik_ratio = "lik_ratio",
					lik_ratio_bartlett_exact = "lik_ratio_bartlett_exact", NULL)
				if (!is.null(named)) {
					m = paste0("asymp:", named, if (identical(verb, "ci")) ":ci" else ":pval")
					run(function() with_var(function() edi_unified_call_old(self, m, if (identical(verb, "ci")) list(alpha = call$alpha) else list(delta = old_delta), ctx$support)))
				} else {
					run(function() with_var(function() if (identical(verb, "ci")) private$compute_asymp_confidence_interval_private(alpha = call$alpha) else private$compute_asymp_two_sided_pval_private(delta = old_delta)))
				}
			})
			statistic = NULL
			# The statistic below re-runs the class's own procedure: a procedure-NA warning the value's call
			# already raised is not raised again (one per call, as in 1.0.x).
			run = edi_unified_run_dedup_na_warnings(run, seen)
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
			list(value = value, statistic = statistic, nonest = if (identical(test, "native")) guard$nonest,
				diagnostics = c(edi_unified_info_source(self), edi_unified_lik_variance_diagnostics(private, test, ctx$a$variance)))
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
#' @param B Number of resampling draws. \code{"auto"}: for \code{edi_bootstrap()} and \code{edi_subsampling()},
#'   999 for a p-value, 501 for a standard error and, for an interval, enough draws for 25 in each tail
#'   (\eqn{B = 25 / (\alpha/2) - 1}{B = 25 / (alpha / 2) - 1}, so 999 at \code{alpha = 0.05}), 50 per tail for the
#'   BCa, studentized, bootstrap-t and symmetric percentile-t types (1999); for \code{edi_rand_bootstrap()} 999 for
#'   a p-value and 1999 for an interval; for \code{edi_param_bootstrap()} 199 (each replicate refits twice). The
#'   1.0.x default was 501 (199 for the parametric bootstrap). The parametric-bootstrap
#'   likelihood-ratio interval needs \code{B >= 2 / alpha - 1} (its smallest bootstrap p-value is
#'   \eqn{2/(B + 1)}); a smaller \code{B} is refused with \code{edi_invalid_argument}.
#' @param seed \code{"auto"} or an integer, for every resampling procedure (randomization, bootstrap-randomization,
#'   nonparametric, Bayesian and parametric bootstrap, subsampling, m-out-of-n bootstrap, and asymptotic tests that
#'   draw \code{B} replicates). An integer seeds this call only and overrides every other seed. \code{"auto"} is the inference
#'   object's seed (\code{set_seed()} or its constructor's \code{seed}), else the design's \code{seed}, else one
#'   integer drawn from the session RNG the first time any inference object on that design needs it, stored on the
#'   design and reused by every later call of every inference object on it. Objects on one unseeded design so
#'   share their randomization draws (drawn once, not once per object) and are tested against the same
#'   assignments. With the object's or the design's seed set, the result does not depend on the global RNG state
#'   and the call leaves \code{.Random.seed} unchanged. For independent draws per analysis, give each inference
#'   object its own seed (\code{set_seed()}) or pass \code{seed} here.
#' @param variance Variance the score, gradient and likelihood-ratio tests are calibrated with
#'   (1.0.x \code{set_likelihood_test_variance()}): \code{"model"} (model-based information) or
#'   \code{"robust"} (the sandwich variance at the null-restricted fit, from the per-unit scores: the
#'   generalized score test of Boos 1992 and the likelihood ratio rescaled by the model-based over the robust
#'   variance of the tested coefficient, Kent 1982), where the class supports it: the score and likelihood-ratio
#'   tests of \code{InferenceCountHurdlePoisson}, \code{InferenceCountZeroInflatedPoisson},
#'   \code{InferenceCountHurdleNegBin}, \code{InferencePropBetaRegr}, \code{InferencePropZeroOneInflatedBetaRegr},
#'   the ordinal regressions (proportional odds, ordered probit, cauchit, cloglog, adjacent-category,
#'   continuation-ratio, stereotype), \code{InferenceSurvivalWeibullRegr}, \code{InferenceSurvivalCoxPHRegr} and
#'   \code{InferenceSurvivalStratCoxPHRegr}; the gradient test only on the first two (a robust gradient test
#'   for the others is planned for EDI v1.2.0). \code{"auto"} is the class's default for that test
#'   (\code{"robust"} where the robust test passed the package's small-sample calibration check, else
#'   \code{"model"}). A robust p-value that cannot be computed on a degenerate fit falls back to the
#'   model-based one, and the result's diagnostics say so (\code{variance_used}, \code{variance_fallback_reason}).
#'   The Bartlett-corrected and the native tests ignore it (it resolves to \code{"not_applicable"}) and refuse
#'   \code{"robust"}.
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
				if (ci) "param_bootstrap:estimate:ci" else if (identical(verb, "estimate")) "param_bootstrap:estimate:estimate" else "param_bootstrap:estimate:pval"
			} else if (identical(verb, "estimate")) "param_bootstrap:estimate:estimate" else {
				if (ci) "param_bootstrap:lik_ratio:ci" else "param_bootstrap:lik_ratio:pval"
			}
			if (ctx$is_auto(a$B)) a$B = as.integer(ctx$method_default(method, "B") %||% 199L)
			list(args = a, seed_needed = TRUE, method = method)
		},
		estimate_type_rule = function(inf, spec, verb, et, info) if (identical(spec$args$statistic, "lik_ratio")) NULL else "other",
		# v1.1.0-TODO-299 Phase 4 review: the likelihood-ratio interval needs B >= 2 / alpha - 1 (its smallest
		# bootstrap p-value is 2 / (B + 1); v1.0.6-TODO-151), refused here rather than by the implementation's plain error.
		check_verb_args = function(inf, spec, verb, out, where) {
			if (!identical(verb, "ci") || !identical(spec$args$statistic, "lik_ratio")) return(invisible(NULL))
			B = spec$args$B; alpha = out$alpha
			if (!is.numeric(B) || !is.numeric(alpha) || length(alpha) != 1L || !is.finite(alpha)) return(invisible(NULL))
			min_B = edi_lik_ratio_bootstrap_ci_min_B(alpha)
			if (B < min_B) {
				edi_stop_invalid_argument(where, "B", B, sprintf("an integer >= %d", min_B), sprintf(
					"edi_param_bootstrap(statistic = \"lik_ratio\") for compute_ci(alpha = %s) needs B >= %d: the smallest attainable bootstrap p-value is 2 / (B + 1), so with B = %d no value can be rejected at level alpha.",
					format(alpha), min_B, as.integer(B)))
			}
			invisible(NULL)
		},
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
			# DECISION-v1.1.0-TODO-299ad (b): the run diagnostics are cleared before the call and carried on the
			# result (edi_unified_param_bootstrap_run_diagnostics()); the call's isolation restores the object.
			private$cached_values$last_param_bootstrap_diagnostics = NULL
			private$cached_values$last_param_bootstrap_estimate_diagnostics = NULL
			out = edi_unified_param_bootstrap_dispatch(ctx, private, call, alt)
			out$diagnostics = c(out$diagnostics %||% list(), edi_unified_param_bootstrap_run_diagnostics(private))
			out
		}
	),
	shorthands = list(param_bootstrap = list("param_bootstrap"))
)

# Refs: DECISION-v1.1.0-TODO-299ad (b)
#' The run diagnostics of a parametric-bootstrap verb call, for
#' attr(result, "diagnostics"):
#' \describe{
#'   \item{param_bootstrap}{the likelihood-ratio bootstrap run (edi_param_bootstrap(statistic = "lik_ratio"),
#'     and the LR-bootstrap p-values inverted by its interval): B, n_success, n_failure, success_fraction,
#'     mean_attempts, min_number_usable_samples, max_attempts_per_replicate, reason_counts, the prop_* failure
#'     shares, replicate_results, used_reusable_worker, used_deterministic_mode (the fields of 1.0.x
#'     get_last_param_bootstrap_diagnostics()).}
#'   \item{param_bootstrap_estimate}{the replicate-estimate run (edi_param_bootstrap(statistic = "estimate") and
#'     compute_estimate(estimate_type = "param_bootstrap")): B, raw_estimate, replicate_estimates, n_success,
#'     n_failure, n_extreme, used_deterministic_mode (1.0.x get_last_param_bootstrap_estimate_diagnostics()).}
#' }
#' Each is present only when the call ran that kind of replicate batch.
#' @keywords internal
#' @noRd
edi_unified_param_bootstrap_run_diagnostics = function(private) {
	out = list()
	d = private$cached_values$last_param_bootstrap_diagnostics
	if (!is.null(d)) out$param_bootstrap = d
	e = private$cached_values$last_param_bootstrap_estimate_diagnostics
	if (!is.null(e)) out$param_bootstrap_estimate = e
	out
}

edi_unified_param_bootstrap_dispatch = function(ctx, private, call, alt) {
			if (identical(ctx$verb, "ci") && identical(ctx$a$statistic, "lik_ratio")) {
				private$cached_values$last_lik_ratio_bootstrap_ci_search = NULL
				value = ctx$old()
				return(list(value = value, diagnostics = edi_unified_lik_ratio_bootstrap_ci_diagnostics(private)))
			}
			# statistic = "estimate": the result carries the replicate estimates the interval / p-value
			# used (the finite, non-extreme ones of the batch; DECISION-v1.1.0-TODO-299s), read from the
			# run's diagnostics before the call's isolation restores the object (family (e), 2026-12-06).
			est_stat = identical(ctx$a$statistic, "estimate")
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

# Refs: DECISION-v1.1.0-TODO-300w (c); v1.1.0-TODO-289
#' @rdname edi_wald
#' @param statistic Parametric bootstrap statistic: \code{"lik_ratio"} or \code{"estimate"};
#'   randomization statistic: \code{"auto"}, \code{"estimate"}, \code{"score"}, \code{"studentized"}.
#'   \code{"auto"} is the score statistic wherever the class offers it for this verb and call, else the class's
#'   refit statistic (\code{"estimate"}, or the class's own statistic). The refit
#'   statistic is used where the score would be refused: \code{type = "Zhang"}, a non-raw \code{estimate_type}, a
#'   nonzero \code{delta} or the CI on a class whose score has no shifted null (e.g. Cox), the hurdle classes' CI, a
#'   marginal estimand at a nonzero \code{delta}, a one-sided stereotype-logit p-value, replay designs (KK21 replay
#'   only at \code{delta = 0}) and supplied draws that carry pairings. The result's \code{procedure} names the
#'   statistic used. The
#'   studentized weak-null statistic is planned for EDI v1.1.0 (see the EDI roadmap on GitHub) and no class offers it yet, so it is refused
#'   (\code{edi_unsupported_procedure}, reason \code{randomization_studentized_statistic_not_yet_available}).
#' @param max_attempts_per_replicate Refit attempts per parametric-bootstrap replicate.
#' @export
edi_param_bootstrap = function(statistic = "lik_ratio", B = "auto", seed = "auto", max_attempts_per_replicate = 2L) {
	edi_new_spec("param_bootstrap", edi_spec_args_from_frame(formals(sys.function()), environment()))
}

# ---- get_summary() with no arguments: the default Wald's sandwich on every row (DECISION-v1.1.0-TODO-294u) ----

# Refs: DECISION-v1.1.0-TODO-294u (d); v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md TODO-10)
#' The no-argument get_summary() table of a class whose default Wald SE (edi_wald(se = "auto"), the robust-SE
#' registry's se_type_default / cr_type_default) is an HC / CR sandwich type: every coefficient row's SE is the
#' square-root diagonal of the same sandwich covariance (the C++ engine's full matrix, hc_meat_cpp() through
#' edi_unified_wald_sandwich_fit()), with the default df's reference distribution (the treatment's), as Stata's
#' table after vce(robust). The treatment row is the
#' default verbs' (compute_se() / compute_pval() / compute_ci()), so the table never disagrees with them. A class
#' whose coefficient table is not on its treatment estimate's scale (the G-computation classes) keeps its other rows
#' as they were and gets the default treatment row only. Returns NULL (the table prints as before) when the default
#' is the class's own SE (tiers 3-4 before they ship, InferenceAllSimpleMeanDiffPooledVar, and
#' InferenceAllSimpleAverageDiff on a design without clusters) or when the sandwich is unavailable. The result
#' carries a one-line "se_header" attribute naming the SE type and the reference distribution. Never errors.
#' @keywords internal
#' @noRd
edi_summary_default_robust_table = function(self, private, tab) {
	tryCatch(edi_summary_default_robust_table_impl(self, private, tab), error = function(e) NULL)
}

# The treatment's row in a coefficient table, or NA. The two-part count classes prefix their row names with the model part
# ("conditional:w"), which the plain name does not match (v1.0.7-TODO-296); such a row is accepted only if it is the only
# one that carries the class's own treatment estimate.
edi_summary_treatment_row = function(tab, name, estimate) {
	i = match(name, rownames(tab))
	if (is.na(i) && nrow(tab) == 1L) i = 1L
	estimate = suppressWarnings(as.numeric(estimate))
	if (is.na(i) && length(estimate) == 1L && is.finite(estimate)) {
		same = abs(tab[, 1L] - estimate) <= 1e-8 * max(1, abs(estimate))
		j = which(grepl("(^|:)(w|treatment)$", rownames(tab)) & same %in% TRUE)
		if (length(j) == 1L) i = j
	}
	i
}

edi_summary_default_robust_table_impl = function(self, private, tab) {
	if (!is.matrix(tab) || ncol(tab) < 4L) return(NULL)
	support = edi_unified_class_support(self) %||% edi_unified_live_support(self)
	d = edi_unified_wald_auto_se(self, support)
	if (!(d$se %in% EDI_UNIFIED_WALD_ENGINE_SE)) return(NULL)
	df_rule = d$df %||% edi_unified_wald_default_df(d$se, support)
	f = suppressWarnings(edi_unified_wald_sandwich_fit(self, private, d$se))
	if (is.null(f) || !is.finite(f$se %||% NA_real_)) return(NULL)
	dfv = edi_unified_wald_sandwich_df(f, df_rule)
	if (is.na(dfv)) return(NULL)
	use_t = is.finite(dfv)
	pfun = function(stat) if (use_t) 2 * stats::pt(-abs(stat), dfv) else 2 * stats::pnorm(-abs(stat))
	q = if (use_t) stats::qt(0.975, dfv) else stats::qnorm(0.975)
	out = tab[, 1:4, drop = FALSE]
	colnames(out)[3:4] = if (use_t) c("t value", "Pr(>|t|)") else c("z value", "Pr(>|z|)")
	pieces = edi_full_fit_pieces(self, private, ensure = FALSE)
	tn = private$cached_values$treatment_coef_name_used %||% "treatment"
	all_rows = FALSE
	if (!is.null(pieces)) {
		cf = pieces$coef
		tn = pieces$tn
		bt = suppressWarnings(as.numeric(private$cached_values$beta_hat_T))
		Vh = if (length(bt) == 1L && isTRUE(all.equal(unname(cf[tn]), bt, tolerance = 1e-6))) edi_summary_align_vcov(f, cf) else NULL
		rows = intersect(names(cf), rownames(out))
		if (!is.null(Vh) && length(rows)) {
			dv = diag(Vh)[rows]
			se = ifelse(is.finite(dv) & dv > 0, sqrt(dv), NA_real_)
			est = as.numeric(out[rows, 1L])
			out[rows, 2L] = se
			out[rows, 3L] = est / se
			out[rows, 4L] = pfun(est / se)
			all_rows = setequal(rows, rownames(out))
		}
	}
	out = edi_summary_add_ci_columns(out, dfv)
	# the treatment row: the default verbs themselves (the log-scale interval of a risk ratio included)
	i = edi_summary_treatment_row(out, tn, private$cached_values$beta_hat_T)
	if (!is.na(i)) {
		se_t = suppressWarnings(as.numeric(self$compute_se()))
		p_t = suppressWarnings(as.numeric(self$compute_pval()))
		ci_t = suppressWarnings(as.numeric(self$compute_ci(alpha = 0.05)))
		if (length(se_t) == 1L) {
			out[i, 2L] = se_t
			out[i, 3L] = (as.numeric(out[i, 1L])) / se_t
		}
		if (length(p_t) == 1L) out[i, 4L] = p_t
		if (length(ci_t) == 2L) out[i, ncol(out) - 1:0] = ci_t
	}
	ref = if (use_t) sprintf("t(%s), df = \"%s\"", format(signif(dfv, 4)), df_rule) else "normal"
	# v1.1.0-TODO-294 TODO-5: a fit whose sandwich covers parameters that cannot be aligned with the table's rows (tiers 3
	# and 4: nuisance parameters, kernel parameterizations) fills the treatment row only; the header says so
	where = if (all_rows || nrow(out) == 1L) "on every row" else "on the treatment row (the other rows keep the fitted model's own SEs)"
	attr(out, "se_header") = sprintf("Standard errors: %s sandwich %s (the default edi_wald(); edi_wald(se = \"class_default\") for the class's own); reference distribution: %s%s.",
		d$se, where, ref, if (!is.null(f$n_clusters) && !is.na(f$n_clusters)) sprintf(", %d clusters", as.integer(f$n_clusters)) else "")
	out
}
