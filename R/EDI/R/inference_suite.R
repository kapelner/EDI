
# Normalizes a completed `Design` object into the flat metadata shape
# inference-class discovery (`InferenceSuite`, and any future `Design`-side
# discovery method built on the same normalized-design-metadata helper --
# see `fix_inference_hierarchy.md`'s "Discovery"/"Design-Side Discovery API"
# sections) filters candidate classes against. Treats censoring as two
# independent axes, matching the construction-time gate in
# `Inference$initialize()` exactly: `any_censoring` (any censored subject at
# all, right- or general-) and `has_general_censoring` (any subject with a
# finite `y_R`, i.e. left- or interval-censored) are reported separately,
# since a class can support one without the other.
#
#'
#' @keywords internal
#' @noRd
normalize_inference_design_metadata = function(des_obj) {
	list(
		response_type = des_obj$get_response_type(),
		is_kk = isTRUE(des_obj$is_a_kk_matching_capable()),
		is_blocking = isTRUE(des_obj$supports("blocking")),
		any_censoring = isTRUE(des_obj$any_censoring()),
		has_general_censoring = isTRUE(des_obj$has_general_censoring()),
		prob_T = des_obj$get_prob_T()
	)
}

#' Per-class compatibility metadata read from the inference class registry,
#' shaped for `is_inference_class_compatible_with_design_metadata()`. Kept as
#' a standalone function (not a private InferenceSuite method) so both
#' `InferenceSuite` and `Design$applicable_inference_class_names()` share
#' exactly one copy of this lookup.
#'
#' @keywords internal
#' @noRd
inference_class_compatibility_metadata = function(nm) {
	metadata = get_inference_class_metadata(nm)
	list(
		abstract = isTRUE(metadata$abstract),
		exported = isTRUE(metadata$exported),
		response_types = metadata$response_types %||% character(),
		requires_kk = isTRUE(metadata$requires_kk_matching_design),
		requires_blocking = isTRUE(metadata$requires_blocking_design),
		requires_even_allocation = isTRUE(metadata$requires_even_allocation),
		supports_general_censoring = isTRUE(metadata$supports_general_censoring)
	)
}

#' Whether inference class `nm` is compatible with normalized design metadata
#' `design_meta` (see `normalize_inference_design_metadata()`). A candidate is
#' excluded if it is abstract or not exported; if it declares no compatible
#' response types, or none match `design_meta$response_type`; if it requires
#' KK matching (`requires_kk_matching_design` metadata -- inferred from the
#' class name containing `"KK"`, or from
#' `EDI_INFERENCE_REQUIRES_KK_MATCHING_DESIGN_OVERRIDES` for a class that
#' needs a matched design without a `"KK"`-prefixed name, e.g. the
#' `InferenceSurvivalGLMMWeibullFrailty*` family) but the design isn't
#' KK-capable; if its
#' `requires_blocking_design` metadata is `TRUE` but the design doesn't
#' support blocking; if its `requires_even_allocation` metadata is `TRUE` but
#' the design's `prob_T` is not 0.5; if the design has any left-/interval-censored
#' subjects (`has_general_censoring`) but the class's
#' `supports_general_censoring` metadata is `FALSE` -- the latter two mirror
#' `Inference$initialize()`'s own construction-time gate exactly; or if its
#' name contains `"IVWC"` -- the legacy inverse-variance-weighted-combination
#' KK estimators are deprecated in favor of the `OneLik` joint-likelihood
#' variants and are never surfaced by `InferenceSuite` discovery, even though
#' they remain independently constructible/exported for backwards
#' compatibility. Ordinary right-censoring alone (`any_censoring` without
#' `has_general_censoring`) never excludes a class.
#'
#' @keywords internal
#' @noRd
is_inference_class_compatible_with_design_metadata = function(nm, design_meta) {
	if (grepl("IVWC", nm, fixed = TRUE)) return(FALSE)
	class_meta = inference_class_compatibility_metadata(nm)
	if (isTRUE(class_meta$abstract) || !isTRUE(class_meta$exported)) return(FALSE)
	if (length(class_meta$response_types) == 0L) return(FALSE)
	if (!(design_meta$response_type %in% class_meta$response_types)) {
		return(FALSE)
	}
	if (isTRUE(class_meta$requires_kk) && !isTRUE(design_meta$is_kk)) return(FALSE)
	if (isTRUE(class_meta$requires_blocking) && !isTRUE(design_meta$is_blocking)) return(FALSE)
	if (isTRUE(class_meta$requires_even_allocation) && !isTRUE(design_meta$prob_T == 0.5)) return(FALSE)
	if (isTRUE(design_meta$has_general_censoring) && !isTRUE(class_meta$supports_general_censoring)) {
		return(FALSE)
	}
	TRUE
}

#' Registered-but-unavailable packages for inference class `nm` (character(0)
#' if none or all installed).
#'
#' @keywords internal
#' @noRd
missing_required_packages_for_inference_class = function(nm) {
	required = get_inference_class_metadata(nm)$required_packages %||% character()
	if (length(required) == 0L) return(character())
	# check_package_installed() is the same (memoized) check the classes' own
	# constructor guards use, so discovery and construction agree.
	Filter(function(pkg) !check_package_installed(pkg), required)
}

#' Whether inference class `nm` has a design-*structure* incompatibility with
#' the actual `des_obj` being fit -- a requirement beyond what
#' `is_inference_class_compatible_with_design_metadata()`'s coarse,
#' registry-metadata-only filters (response type, KK, blocking, censoring)
#' can express, such as "even treatment allocation" or "equal block sizes".
#' Consults the class's own `design_compatibility_reason` metadata (see
#' `infer_inference_design_compatibility_reason_fn()` in
#' inference_class_registry.R) if it declared one; classes that don't are
#' always compatible here (`NA_character_`). Returns the reason string, or
#' `NA_character_` if compatible (mirrors `get_nonestimable_reason()`'s
#' shape).
#'
#' @keywords internal
#' @noRd
inference_class_design_compatibility_reason = function(nm, des_obj) {
	fn = get_inference_class_metadata(nm)$design_compatibility_reason
	if (is.null(fn)) return(NA_character_)
	reason = tryCatch(fn(des_obj), error = function(e) NA_character_)
	if (is.null(reason) || (length(reason) == 1L && is.na(reason))) return(NA_character_)
	as.character(reason)[1L]
}

# Splits every exported, non-abstract, design-compatible `Inference` class
# for `des_obj` into an `applicable` sorted character vector, an
# `unavailable_due_to_missing_packages` named list (class name -> missing
# package names), and an `incompatible_due_to_design_structure` named list
# (class name -> reason string, from `inference_class_design_compatibility_
# reason()`), per the `Discovery` rules in `fix_inference_hierarchy.md`. The
# latter catches design-*structure* incompatibilities (e.g. `InferenceIncidCMH`
# requiring even treatment allocation) that would otherwise pass the coarse
# response-type/KK/blocking/censoring filters and then fail at construction
# time as a `status = "error"` row -- excluded here the same way a missing-
# package class already is, rather than surfaced as a construction failure.
# The single implementation backing both `InferenceSuite` discovery and
# `Design$applicable_inference_class_names()`/
# `Design$unavailable_inference_classes_due_to_missing_packages()`/
# `Design$incompatible_inference_classes_due_to_design_structure()`.
#
#'
#' @keywords internal
#' @noRd
discover_applicable_inference_classes = function(des_obj) {
	registry = inference_class_registry_as_list()
	design_meta = normalize_inference_design_metadata(des_obj)
	candidates = names(Filter(function(metadata) {
		isTRUE(metadata$exported) && !isTRUE(metadata$abstract)
	}, registry))
	design_compatible = Filter(function(nm) {
		is_inference_class_compatible_with_design_metadata(nm, design_meta)
	}, candidates)
	unavailable = list()
	incompatible = list()
	applicable = character()
	for (nm in design_compatible) {
		reason = inference_class_design_compatibility_reason(nm, des_obj)
		missing_pkgs = missing_required_packages_for_inference_class(nm)
		if (!is.na(reason)) {
			incompatible[[nm]] = reason
		} else if (length(missing_pkgs) > 0L) {
			unavailable[[nm]] = missing_pkgs
		} else {
			applicable = c(applicable, nm)
		}
	}
	list(
		applicable = sort(applicable),
		unavailable_due_to_missing_packages = unavailable[sort(names(unavailable))],
		incompatible_due_to_design_structure = incompatible[sort(names(incompatible))]
	)
}

#' Backs `Design$applicable_inference_class_names()`.
#'
#' @keywords internal
#' @noRd
applicable_inference_class_names_for_design = function(des_obj) {
	discover_applicable_inference_classes(des_obj)$applicable
}

#' Backs `Design$unavailable_inference_classes_due_to_missing_packages()`.
#'
#' @keywords internal
#' @noRd
unavailable_inference_classes_due_to_missing_packages_for_design = function(des_obj) {
	discover_applicable_inference_classes(des_obj)$unavailable_due_to_missing_packages
}

#' Backs `Design$incompatible_inference_classes_due_to_design_structure()`.
#'
#' @keywords internal
#' @noRd
incompatible_inference_classes_due_to_design_structure_for_design = function(des_obj) {
	discover_applicable_inference_classes(des_obj)$incompatible_due_to_design_structure
}

# CI/p-value method dispatch tables backing `InferenceSuite$
# run_all_inference()`'s `methods` argument -- one row per method sentinel
# label. There is no generic `compute_ci()`/`compute_pval()` on
# `Inference` -- concrete classes expose capability-gated,
# differently-named methods -- so each table entry pairs a capability
# (checked via `obj$capabilities()`) with the method it gates and the
# sentinel label `run_all_inference()`'s `methods` argument uses to
# request it. No longer priority-ordered/cascading as of 2026-08-19 (per
# user request -- every applicable sentinel gets its own row instead of
# one row per class picking the first available); the name is kept for
# now rather than renamed mid-refactor. See `inference_suite_inspect.md`'s
# "Method Selection Policy" section for the original (now superseded)
# cascade rationale.
#
#'
#' @keywords internal
#' @noRd
# Covers every testing-procedure capability declared in
# `contracts_mixins.R`'s `public_methods_for_capability` (2026-08-19 audit,
# after user feedback that the original four-sentinel list omitted most of
# the package's actual inference machinery): asymptotic Wald, exact,
# randomization (test-statistic and randomization-bootstrap variants),
# jackknife, the three `likelihood_tests` sub-procedures (score/
# likelihood-ratio/gradient -- one capability, three independent tests),
# parametric-likelihood-bootstrap, and Bayesian-bootstrap. Deliberately
# excludes `likelihood_ratio`/`estimating_equation_likelihood_ratio` as
# separate sentinels -- both capabilities gate the exact same
# `compute_lik_ratio_*` method pair as `likelihood_tests`'s `lik_ratio`
# sub-procedure already covers, so they'd be a duplicate row, not a
# distinct test.
#
# TODO-23 (inference_suite_plan.md, unblocked 2026-08-19 once
# `fix_inference_hierarchy.md`'s `public_methods_for_capability`
# completeness audit landed a permanent regression test guaranteeing that
# registry is exhaustive): derives the CI-side/p-value-side method-priority
# specs by reading `contracts_mixins.R`'s `public_methods_for_capability`
# registry directly and asserting (via `stopifnot`, at package-load time)
# that every listed `(capability, method)` pair genuinely exists there --
# rather than a hand-typed literal with no connection to the registry.
# If a capability/method pair is ever renamed or removed from
# `contracts_mixins.R`, the package now fails to load with a clear error
# instead of `run_all_inference()` silently keeping a stale sentinel.
#
# The `(capability, method) -> label` mapping itself is still an explicit
# table -- this is deliberate, not a shortcoming: `contracts_mixins.R`'s
# registry is keyed by *capability*, and several capabilities intentionally
# contribute more than one sentinel (`likelihood_tests` -> `score`/
# `lik_ratio`/`gradient`/`lik_ratio_bartlett_approx`/
# `lik_ratio_bartlett_exact`) or a non-canonical method pair (`wald`
# capability's canonical pair is `compute_asymp_*`, not the duplicate-alias
# `compute_wald_*` pair also registered under the same capability) -- so
# "one sentinel per capability key" is not a valid auto-derivation rule on
# its own. `run_all_inference_check_sentinel_completeness()` below is the
# actual completeness guarantee: it walks every `compute_*_confidence_
# interval`/`compute_*_two_sided_pval*` method in the live registry and
# fails loudly if any of them is neither covered by this spec nor in the
# small, documented `EDI_INFERENCE_SUITE_DELIBERATELY_UNSENTINELED_METHODS`
# allowlist -- so a *new* capability/method pair added later cannot go
# silently unrepresented the way the original hand-maintained list could.
#
#' @keywords internal
#' @noRd
# v1.1.0-TODO-299 (Phase 3, unified_procedure_api.md TODO-9): each sentinel is now
# a procedure spec, not a pair of method names. The table checks only that every
# entry names a capability and a spec builder; what the class supports is the
# class registry's business (the verbs refuse anything else).
run_all_inference_derive_method_priority = function(spec) {
	lapply(spec, function(e) {
		if (!is.character(e$capability) || length(e$capability) != 1L || !nzchar(e$capability) ||
				!is.character(e$label) || is.null(EDI_INFERENCE_SUITE_SENTINEL_SPECS[[e$label]])) {
			stop(sprintf(
				"run_all_inference: sentinel '%s' needs a capability and a spec builder in EDI_INFERENCE_SUITE_SENTINEL_SPECS (inference_suite.R).",
				format(e$label)
			))
		}
		e
	})
}

#' The procedure spec each sentinel runs. `type` is the
#' typed sentinels' type (`NA` for the class default), `counts` the run's
#' `list(r, B)` (a `NULL` entry leaves the spec's own `"auto"`), `support` the
#' class-support registry entry of the class (`asymp_native_test`: the class's own
#' asymptotic test, which 1.0.x `compute_asymp_*()` ran for "wald").
#' `family` is the unified family the sentinel belongs to (completeness check).
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_SENTINEL_SPECS = local({
	cnt = function(counts, nm) if (is.null(counts[[nm]])) "auto" else as.integer(counts[[nm]])
	ty = function(type) if (is.null(type) || is.na(type)) "auto" else type
	list(
		wald = list(family = "wald", build = function(type, counts, support) {
			if (isTRUE(support$asymp_native_test)) edi_asymp(test = "native") else edi_wald()
		}),
		exact = list(family = "exact", build = function(type, counts, support) edi_exact()),
		rand = list(family = "randomization", build = function(type, counts, support) edi_randomization(r = cnt(counts, "r"))),
		rand_bootstrap = list(family = "rand_bootstrap", build = function(type, counts, support) {
			edi_rand_bootstrap(type = ty(type), B = cnt(counts, "r"))
		}),
		jackknife = list(family = "jackknife", build = function(type, counts, support) edi_wald(se = edi_jackknife())),
		score = list(family = "asymp", build = function(type, counts, support) edi_asymp(test = "score")),
		lik_ratio = list(family = "asymp", build = function(type, counts, support) edi_asymp(test = "lik_ratio")),
		gradient = list(family = "asymp", build = function(type, counts, support) edi_asymp(test = "gradient")),
		lik_ratio_bartlett_approx = list(family = "asymp", build = function(type, counts, support) edi_asymp(test = "lik_ratio_bartlett_approx")),
		lik_ratio_bartlett_exact = list(family = "asymp", build = function(type, counts, support) edi_asymp(test = "lik_ratio_bartlett_exact")),
		param_boot = list(family = "param_bootstrap", build = function(type, counts, support) {
			edi_param_bootstrap(statistic = "lik_ratio", B = cnt(counts, "B"))
		}),
		param_boot_direct = list(family = "param_bootstrap", build = function(type, counts, support) {
			edi_param_bootstrap(statistic = "estimate", B = cnt(counts, "B"))
		}),
		bayes_boot = list(family = "bootstrap", build = function(type, counts, support) {
			edi_bootstrap(type = ty(type), B = cnt(counts, "B"), weights = "bayesian")
		}),
		bootstrap = list(family = "bootstrap", build = function(type, counts, support) {
			edi_bootstrap(type = ty(type), B = cnt(counts, "B"))
		})
	)
})

# The "wald" sentinel is the class's asymptotic default (edi_asymp(test = "native") where the class has its own
# test, else edi_wald()), so it is gated on `asymptotic_inference`, not on `wald` (a Wald standard error),
# DECISION-v1.1.0-TODO-299am.
# `harness_operation`: the procedure label the comprehensive-test harness and
# `EDI_COMPREHENSIVE_SLOW_PATHS$exact_operations` use for this sentinel's
# CI / p-value side (`<verb>[:<family>[:<arg>=<value>,...]]`, v1.1.0-TODO-299;
# R/dev_tests/unified_api_csv_value_rename_map.csv maps the 1.0.x method
# names to them). Only `run_all_inference_task_is_comprehensive_slow_path()`
# reads it.
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_CI_METHOD_PRIORITY = run_all_inference_derive_method_priority(list(
	list(capability = "asymptotic_inference", harness_operation = "compute_ci:asymp_default", label = "wald"),
	list(capability = "exact_test", harness_operation = "compute_ci:exact", label = "exact"),
	list(capability = "randomization_ci", harness_operation = "compute_ci:randomization", label = "rand"),
	list(capability = "randomization_bootstrap_ci", harness_operation = "compute_ci:rand_bootstrap", label = "rand_bootstrap"),
	list(capability = "jackknife", harness_operation = "compute_ci:wald:se=jackknife", label = "jackknife"),
	list(capability = "likelihood_tests", harness_operation = "compute_ci:asymp:test=score", label = "score"),
	list(capability = "likelihood_tests", harness_operation = "compute_ci:asymp:test=lik_ratio", label = "lik_ratio"),
	list(capability = "likelihood_tests", harness_operation = "compute_ci:asymp:test=gradient", label = "gradient"),
	# Bartlett-corrected likelihood-ratio CIs (2026-08-19): gated by the coarse
	# "likelihood_tests" capability; the per-instance gate is the class
	# registry's testing types (and supports_bartlett_likelihood_ratio_exact()
	# at task planning). The auto-selecting edi_asymp(test = "lik_ratio_bartlett")
	# is deliberately not its own sentinel: it only picks one of these two.
	list(capability = "likelihood_tests", harness_operation = "compute_ci:asymp:test=lik_ratio_bartlett_approx", label = "lik_ratio_bartlett_approx"),
	list(capability = "likelihood_tests", harness_operation = "compute_ci:asymp:test=lik_ratio_bartlett_exact", label = "lik_ratio_bartlett_exact"),
	# "param_boot" is the bootstrap-calibrated likelihood-ratio test
	# (edi_param_bootstrap(statistic = "lik_ratio")); "param_boot_direct" the
	# direct parametric-bootstrap CI / p-value of the treatment coefficient
	# (statistic = "estimate").
	list(capability = "parametric_likelihood_bootstrap", harness_operation = "compute_ci:param_bootstrap:statistic=lik_ratio", label = "param_boot"),
	list(capability = "parametric_likelihood_bootstrap", harness_operation = "compute_ci:param_bootstrap:statistic=estimate", label = "param_boot_direct"),
	list(capability = "bayesian_bootstrap", harness_operation = "compute_ci:bootstrap:weights=bayesian", label = "bayes_boot"),
	list(capability = "nonparametric_bootstrap", harness_operation = "compute_ci:bootstrap", label = "bootstrap")
))

#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_PVAL_METHOD_PRIORITY = run_all_inference_derive_method_priority(list(
	list(capability = "asymptotic_inference", harness_operation = "compute_pval:asymp_default", label = "wald"),
	list(capability = "exact_test", harness_operation = "compute_pval:exact", label = "exact"),
	list(capability = "randomization_test", harness_operation = "compute_pval:randomization", label = "rand"),
	list(capability = "randomization_bootstrap", harness_operation = "compute_pval:rand_bootstrap", label = "rand_bootstrap"),
	list(capability = "jackknife", harness_operation = "compute_pval:wald:se=jackknife", label = "jackknife"),
	list(capability = "likelihood_tests", harness_operation = "compute_pval:asymp:test=score", label = "score"),
	list(capability = "likelihood_tests", harness_operation = "compute_pval:asymp:test=lik_ratio", label = "lik_ratio"),
	list(capability = "likelihood_tests", harness_operation = "compute_pval:asymp:test=gradient", label = "gradient"),
	list(capability = "likelihood_tests", harness_operation = "compute_pval:asymp:test=lik_ratio_bartlett_approx", label = "lik_ratio_bartlett_approx"),
	list(capability = "likelihood_tests", harness_operation = "compute_pval:asymp:test=lik_ratio_bartlett_exact", label = "lik_ratio_bartlett_exact"),
	list(capability = "parametric_likelihood_bootstrap", harness_operation = "compute_pval:param_bootstrap:statistic=lik_ratio", label = "param_boot"),
	list(capability = "parametric_likelihood_bootstrap", harness_operation = "compute_pval:param_bootstrap:statistic=estimate", label = "param_boot_direct"),
	list(capability = "bayesian_bootstrap", harness_operation = "compute_pval:bootstrap:weights=bayesian", label = "bayes_boot"),
	list(capability = "nonparametric_bootstrap", harness_operation = "compute_pval:bootstrap", label = "bootstrap")
))

# v1.0.5 TODO-192: every sentinel label must have a regime in
# inference_procedure_regime.R (and no stale regime entry may remain), so a new
# procedure cannot be added without deciding how the calibration gate treats it.
local({
	labels = union(
		vapply(EDI_INFERENCE_SUITE_CI_METHOD_PRIORITY, `[[`, character(1L), "label"),
		vapply(EDI_INFERENCE_SUITE_PVAL_METHOD_PRIORITY, `[[`, character(1L), "label")
	)
	registered = names(EDI_INFERENCE_PROCEDURE_REGIME)
	if (!setequal(labels, registered)) {
		stop(sprintf(
			"inference_procedure_regime.R is out of sync with the run_all_inference() sentinels: missing a regime for [%s]; stale regime entries for [%s]. Update EDI_INFERENCE_PROCEDURE_REGIME.",
			paste(setdiff(labels, registered), collapse = ", "), paste(setdiff(registered, labels), collapse = ", ")
		), call. = FALSE)
	}
	if (anyDuplicated(registered) || !all(EDI_INFERENCE_PROCEDURE_REGIME %in% EDI_INFERENCE_PROCEDURE_REGIMES)) {
		stop("EDI_INFERENCE_PROCEDURE_REGIME has duplicate labels or a value outside EDI_INFERENCE_PROCEDURE_REGIMES.", call. = FALSE)
	}
	# v1.0.5 TODO-193: the convergence-rate registry (same file) must be internally
	# consistent. Class / design names are checked in the test suite, not here: the
	# R6 generators do not exist yet when this file is collated.
	problems = inference_convergence_validate()
	if (length(problems)) {
		stop("inference_procedure_regime.R convergence registry is inconsistent: ", paste(problems, collapse = "; "), call. = FALSE)
	}
})

# The full set of method sentinel strings `run_all_inference()`'s `methods`
# argument accepts -- the union of every `label` appearing in
# `EDI_INFERENCE_SUITE_CI_METHOD_PRIORITY`/`EDI_INFERENCE_SUITE_PVAL_METHOD_PRIORITY`
# (TODO-23: computed from those two derived specs, not typed out a second
# time), which in turn covers every testing-procedure capability in
# `contracts_mixins.R`'s `public_methods_for_capability` (14 sentinels as of
# 2026-08-19, widened earlier the same day from an initial four --
# `"wald"`/`"exact"`/`"rand"`/`"bootstrap"` -- that omitted most of the
# package's actual inference machinery, per user feedback). `methods = NULL`
# (the default) initially resolves to every sentinel, replacing the earlier
# single-cascade-winner design (`run_all_inference_select_ci()`/
# `run_all_inference_select_pval()`, removed 2026-08-19); task planning then
# removes class/method/type combinations declared in
# [EDI_COMPREHENSIVE_SLOW_PATHS]. Explicit `methods` requests bypass that
# performance filter.
#
#'
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_METHOD_SENTINELS = union(
	vapply(EDI_INFERENCE_SUITE_CI_METHOD_PRIORITY, `[[`, character(1L), "label"),
	vapply(EDI_INFERENCE_SUITE_PVAL_METHOD_PRIORITY, `[[`, character(1L), "label")
)

# Unified procedure families (v1.1.0-TODO-299) deliberately not surfaced as a
# `run_all_inference()` sentinel, each with its reason, so the allowlist cannot
# silently grow. Consulted only by `run_all_inference_check_sentinel_
# completeness()`. The m-out-of-n bootstrap (`edi_bootstrap(m = )`) is a mode
# of the "bootstrap" family and is not a sentinel either (open scope question
# since 2026-08-19).
#
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_DELIBERATELY_UNSENTINELED_FAMILIES = c(
	# Politis-Romano-Wolf subsampling: never a suite sentinel (same open scope
	# question as the m-out-of-n bootstrap).
	"subsampling"
)

# Drift guard (TODO-23, rewritten for v1.1.0-TODO-299): every unified
# procedure family registered by `unified_api_family_*.R` must be run by some
# sentinel (its `EDI_INFERENCE_SUITE_SENTINEL_SPECS` entry's `family`) or be in
# `EDI_INFERENCE_SUITE_DELIBERATELY_UNSENTINELED_FAMILIES`. Returns the families
# that are neither; empty means the sentinel table is complete.
#
#' @keywords internal
#' @noRd
run_all_inference_check_sentinel_completeness = function() {
	covered = unique(vapply(EDI_INFERENCE_SUITE_SENTINEL_SPECS, `[[`, character(1L), "family"))
	covered = union(covered, EDI_INFERENCE_SUITE_DELIBERATELY_UNSENTINELED_FAMILIES)
	setdiff(sort(ls(EDI_UNIFIED_FAMILY_SCHEMA)), covered)
}

# TODO-22: sentinels that carry a second, `type`-valued fan-out axis (the
# resampling families whose CI / p-value take a `type`). The fields are the
# class-support registry's (`EDI_UNIFIED_CLASS_SUPPORT`, v1.1.0-TODO-299)
# CI-side and p-value-side type lists; the spec builder passes the type on as
# the spec's `type`.
#
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_TYPED_SENTINEL_TYPE_FIELDS = list(
	bootstrap      = c(ci = "bootstrap_ci_types", pval = "bootstrap_pval_types"),
	bayes_boot     = c(ci = "bayesian_bootstrap_ci_types", pval = "bayesian_bootstrap_pval_types"),
	rand_bootstrap = c(ci = "rand_bootstrap_ci_types", pval = "rand_bootstrap_pval_types")
)

#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_TYPED_SENTINELS = names(EDI_INFERENCE_SUITE_TYPED_SENTINEL_TYPE_FIELDS)

#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_KNOWN_TYPES_CACHE = new.env(parent = emptyenv())

#' Every `type` value any inference class accepts for typed sentinel
#' `sentinel` on either side, from the class-support
#' registry. Used only to reject a misspelled type; which types a given class
#' runs is decided per class. Cached per sentinel.
#'
#' @keywords internal
#' @noRd
run_all_inference_known_types = function(sentinel) {
	if (exists(sentinel, envir = EDI_INFERENCE_SUITE_KNOWN_TYPES_CACHE, inherits = FALSE)) {
		return(get(sentinel, envir = EDI_INFERENCE_SUITE_KNOWN_TYPES_CACHE, inherits = FALSE))
	}
	fields = EDI_INFERENCE_SUITE_TYPED_SENTINEL_TYPE_FIELDS[[sentinel]]
	if (is.null(fields)) return(character())
	types = unique(unlist(lapply(EDI_UNIFIED_CLASS_SUPPORT, function(s) unlist(s[fields], use.names = FALSE)), use.names = FALSE))
	types = as.character(types)
	assign(sentinel, types, envir = EDI_INFERENCE_SUITE_KNOWN_TYPES_CACHE)
	types
}

#' Errors when `type_requests` names a `type` no inference class accepts for
#' that sentinel (: `bootstrap = "percentil"` used to match no
#' type, fall back to a `type = NA` task and run the default flavour as `ok`).
#'
#' @keywords internal
#' @noRd
run_all_inference_check_known_types = function(type_requests) {
	for (s in intersect(names(type_requests), EDI_INFERENCE_SUITE_TYPED_SENTINELS)) {
		req = type_requests[[s]]
		if (is.null(req)) next
		known = run_all_inference_known_types(s)
		unknown = setdiff(req, known)
		if (length(unknown) > 0L) {
			stop(sprintf(
				"InferenceSuite$run_all_inference: unknown `type` value(s) for sentinel '%s': %s\n  Valid '%s' types: %s",
				s, paste(unknown, collapse = ", "), s, paste(known, collapse = ", ")
			), call. = FALSE)
		}
	}
	invisible(NULL)
}

#' The class-support registry entry of an inference object,
#' or the live support of a
#' class the generated table does not list (a user subclass).
#' @keywords internal
#' @noRd
run_all_inference_object_support = function(inf_obj) {
	edi_unified_class_support(inf_obj) %||% tryCatch(edi_unified_live_support(inf_obj), error = function(e) NULL)
}

# Class `nm`'s valid `type` values for typed sentinel `sentinel` on `side`
# ("ci"/"pval"), read from the class-support registry of a throwaway instance
# (v1.1.0-TODO-299: the registry replaces the removed
# `get_supported_*_types()` accessors). The instance is still built so that a
# class that cannot be constructed on `des_obj` contributes no typed tasks for
# this sentinel (it then gets one `type = NA` row that reports the error), the
# same outcome as before. Returns `character(0)`, never an error, if `nm` lacks
# this sentinel's capability on this side or construction fails.
#
#' @keywords internal
#' @noRd
run_all_inference_probe_supported_types = function(nm, des_obj, params, sentinel, side) {
	fields = EDI_INFERENCE_SUITE_TYPED_SENTINEL_TYPE_FIELDS[[sentinel]]
	if (is.null(fields)) return(character())
	priority = if (side == "ci") EDI_INFERENCE_SUITE_CI_METHOD_PRIORITY else EDI_INFERENCE_SUITE_PVAL_METHOD_PRIORITY
	entry = Find(function(e) identical(e$label, sentinel), priority)
	if (is.null(entry) || !(entry$capability %in% get_effective_capabilities(nm, des_obj))) return(character())
	tryCatch({
		cls = get(nm, envir = getNamespace("EDI"))
		inf_obj = do.call(cls$new, c(list(des_obj = des_obj), params))
		types = run_all_inference_object_support(inf_obj)[[fields[[side]]]]
		if (is.character(types)) types else character()
	}, error = function(e) character())
}

#' Union of CI-side and pval-side supported `type` values for class `nm`,
#' typed sentinel `sentinel`, intersected with `requested_types` (`NULL`
#' means "every valid type"). Backs `run_all_inference_build_tasks()`'s
#' `type` fan-out. A requested type this class doesn't support on *either*
#' side drops out here (no task); CI-only / pval-only support is resolved per
#' side later, inside `run_all_inference_call_ci_for_method()` /
#' `run_all_inference_call_pval_for_method()`.
#'
#' @keywords internal
#' @noRd
run_all_inference_class_typed_task_types = function(nm, des_obj, params, sentinel, requested_types, basic_only = FALSE, sides = c("ci", "pval")) {
	# v1.0.7-TODO-131: `sides` drops a side that is turned off for this run
	# (`compute_conf_intervals = FALSE` -> "pval" only), so a CI-only type gets
	# no task instead of an all-NA "ok" row.
	available = unique(unlist(lapply(sides, function(sd) {
		run_all_inference_probe_supported_types(nm, des_obj, params, sentinel, sd)
	}), use.names = FALSE))
	if (is.null(available)) available = character()
	# `basic_bootstrap = TRUE` (2026-08-19): only this class's first (default)
	# type, unless the caller named explicit types for this sentinel.
	if (basic_only && is.null(requested_types) && length(available) > 0L) {
		available = available[1L]
	}
	if (is.null(requested_types)) return(available)
	intersect(requested_types, available)
}

# Normalizes a sentinel request into `list(sentinels, type_requests)`:
# `sentinels` is the character vector of method sentinels to fit;
# `type_requests` a named list, `sentinel -> character vector of requested type
# values, or NULL for "every valid type"`. Accepts a flat character vector of
# sentinels or a named list `list(bootstrap = c("percentile", "bca"))`. `NULL`
# means every sentinel, every type. Internal since v1.1.0-TODO-299: the public
# `run_all_inference()` takes `procedures` (specs) instead; the calibration
# harness still plans its tasks by sentinel label through it.
#
#' @keywords internal
#' @noRd
run_all_inference_normalize_methods = function(methods) {
	if (is.null(methods)) {
		return(list(sentinels = EDI_INFERENCE_SUITE_METHOD_SENTINELS, type_requests = list()))
	}
	if (is.list(methods)) {
		list(sentinels = names(methods), type_requests = methods)
	} else {
		list(sentinels = methods, type_requests = list())
	}
}

#' The sentinel label and `type` of a procedure spec: the
#' row label (`method` / `type` columns) a spec passed in
#' `run_all_inference(procedures = )` runs under, so the procedure-regime
#' registry, the comprehensive slow-path rules and the display read it as they
#' read the default fan-out's rows. `type` is `NA` when the spec leaves it
#' `"auto"` (the class default). Returns `NULL` for a spec no sentinel runs
#' (the m-out-of-n bootstrap, subsampling).
#'
#' `asymp_test` resolves `edi_asymp(test = "auto")` / `"lik_ratio_bartlett"`
#' for one class (`support`: its class-support entry), the same rule the verb
#' applies (plan §5): LR, else score, else the class's own test.
#'
#' @keywords internal
#' @noRd
run_all_inference_spec_label = function(spec, support = NULL) {
	a = spec$args
	auto_na = function(x) if (is.character(x) && length(x) == 1L && !identical(x, "auto")) x else NA_character_
	switch(spec$family,
		wald = list(method = if (inherits(a$se, "edi_spec") || identical(a$se, "jackknife")) "jackknife" else "wald", type = NA_character_),
		jackknife = list(method = "jackknife", type = NA_character_),
		exact = list(method = "exact", type = NA_character_),
		randomization = list(method = "rand", type = NA_character_),
		rand_bootstrap = list(method = "rand_bootstrap", type = auto_na(a$type)),
		param_bootstrap = list(method = if (identical(a$statistic, "estimate")) "param_boot_direct" else "param_boot", type = NA_character_),
		bootstrap = if (!is.null(a$m)) NULL else
			list(method = if (identical(a$weights, "bayesian")) "bayes_boot" else "bootstrap", type = auto_na(a$type)),
		asymp = {
			test = a$test
			tests = if (is.null(support)) character() else setdiff(support$testing_types %||% character(), "wald")
			if (identical(test, "auto")) {
				test = if ("lik_ratio" %in% tests) "lik_ratio" else if ("score" %in% tests) "score" else "native"
			}
			if (identical(test, "lik_ratio_bartlett")) {
				test = if ("lik_ratio_bartlett_exact" %in% tests) "lik_ratio_bartlett_exact" else "lik_ratio_bartlett_approx"
			}
			list(method = if (test %in% c("native", "log_rank")) "wald" else test, type = NA_character_)
		},
		NULL)
}

#' A spec with its `"auto"` resampling count filled from the run's
#' `list(r, B)` (`r` for the randomization test / CI and, as its `B`, the
#' bootstrap-randomization; `B` for the bootstrap, Bayesian and parametric
#' bootstraps). An explicit count in the spec wins.
#' @keywords internal
#' @noRd
run_all_inference_fill_spec_counts = function(spec, counts) {
	if (is.null(counts)) return(spec)
	slot = switch(spec$family, randomization = c(arg = "r", count = "r"), rand_bootstrap = c(arg = "B", count = "r"),
		bootstrap = , param_bootstrap = c(arg = "B", count = "B"), NULL)
	if (is.null(slot) || is.null(counts[[slot[["count"]]]]) || !identical(spec$args[[slot[["arg"]]]], "auto")) return(spec)
	a = spec$args
	a[slot[["arg"]]] = list(as.integer(counts[[slot[["count"]]]]))
	edi_new_spec(spec$family, a)
}

#' A spec with `seed = "auto"` replaced by the task's seed, so each suite task
#' runs its resampling from its own seed and the
#' resolved spec records it. Specs without a seed, or with the caller's own
#' seed, are returned unchanged.
#' @keywords internal
#' @noRd
run_all_inference_seed_spec = function(spec, seed) {
	if (is.null(seed) || !("seed" %in% names(spec$args)) || !identical(spec$args$seed, "auto")) return(spec)
	a = spec$args
	a["seed"] = list(as.integer(seed))
	edi_new_spec(spec$family, a)
}

#' The procedure spec one suite task runs on `inf_obj`: the task's own spec
#' (from `run_all_inference(procedures = )`), else the sentinel's spec for this
#' class (`EDI_INFERENCE_SUITE_SENTINEL_SPECS`), with the run's counts and the
#' task's seed filled in. `NULL` for an unknown sentinel. Internal helper the
#' calibration harness can also call to get the spec behind a sentinel label.
#' @keywords internal
#' @noRd
run_all_inference_task_spec = function(inf_obj, method, type = NA_character_, resample_counts = NULL, procedure = NULL, seed = NULL) {
	spec = procedure
	if (is.null(spec)) {
		b = EDI_INFERENCE_SUITE_SENTINEL_SPECS[[method]]
		if (is.null(b)) return(NULL)
		spec = b$build(type, resample_counts, run_all_inference_object_support(inf_obj) %||% list())
	}
	run_all_inference_seed_spec(run_all_inference_fill_spec_counts(spec, resample_counts), seed)
}

#' The `compute_se()` spec of a task's `se` row (DECISION-v1.1.0-TODO-294x): for a request whose spec is
#' an `edi_wald()`, the request's own SE (`edi_unified_se_spec_of()` of the task spec, which keeps `se`
#' and drops the CI-only `df`); for any other request, or when the spec cannot be built, `edi_wald()`
#' (the class's default SE, as before).
#' @keywords internal
#' @noRd
run_all_inference_se_row_spec = function(inf_obj, method, type = NA_character_, resample_counts = NULL, procedure = NULL, seed = NULL) {
	if (is.null(method) || is.na(method)) return(edi_wald())
	spec = tryCatch(run_all_inference_task_spec(inf_obj, method, type, resample_counts, procedure, seed), error = function(e) NULL)
	if (!inherits(spec, "edi_spec") || !identical(spec$family, "wald")) return(edi_wald())
	tryCatch(edi_unified_se_spec_of(spec), error = function(e) edi_wald())
}

#' `TRUE` when at least one side (p-value or CI) of sentinel `method` runs on `inf_obj`
#' (`run_all_inference_side_skip_reason()` gives no reason to skip it): the `se` row of a request the
#' class does not offer keeps the class's default SE (DECISION-v1.1.0-TODO-294x).
#' @keywords internal
#' @noRd
run_all_inference_request_offered = function(inf_obj, method, type = NA_character_) {
	if (is.null(method) || is.na(method)) return(FALSE)
	sides = list(pval = EDI_INFERENCE_SUITE_PVAL_METHOD_PRIORITY, ci = EDI_INFERENCE_SUITE_CI_METHOD_PRIORITY)
	any(vapply(names(sides), function(sd) {
		entry = Find(function(e) identical(e$label, method), sides[[sd]])
		!is.null(entry) && is.null(tryCatch(run_all_inference_side_skip_reason(inf_obj, entry, method, type, sd), error = function(e) "error"))
	}, logical(1L)))
}

#' The request name a planned procedure gets when the caller did not name it:
#' the procedure kind (`"wald"`, `"rand"`,
#' `"bootstrap"`, ..., the keys of `EDI_INFERENCE_SUITE_SENTINEL_SPECS`), with
#' `"_<type>"` appended when the procedure fixes a `type` (`"bootstrap_bca"`).
#' This is also the name of every request in the default set
#' (`procedures = NULL`).
#' @keywords internal
#' @noRd
run_all_inference_default_request_name = function(kind, type = NA_character_) {
	ifelse(is.na(type), kind, paste0(kind, "_", type))
}

#' Converts `run_all_inference(procedures = )` into requests:
#' a list of
#' `list(request, method, type, procedure)`, one per element. `request` is the
#' element's name in the list (the `request` column of the results); an
#' unnamed element gets `run_all_inference_default_request_name()` of its
#' procedure. Elements are `edi_*()` specs, or a bare string as shorthand for
#' the class's default procedure of that kind (`"wald"`, `"rand"`,
#' `"bootstrap"`, ...: that kind's own spec built per class, `procedure =
#' NULL`; or another shorthand `compute_ci()` accepts). `method` / `type` are
#' the procedure's kind and type (internal: task planning, the procedure-regime
#' registry and the comprehensive slow-path rules read them). Errors (classed
#' `edi_invalid_argument`) on anything else, on a spec the suite does not run,
#' and on repeated request names.
#'
#' @keywords internal
#' @noRd
run_all_inference_normalize_procedures = function(procedures, counts = NULL) {
	where = "InferenceSuite$run_all_inference()"
	if (inherits(procedures, "edi_spec")) procedures = list(procedures)
	if (is.character(procedures)) procedures = stats::setNames(as.list(procedures), names(procedures))
	if (!is.list(procedures) || length(procedures) == 0L) {
		edi_stop_invalid_argument(where, "procedures", procedures, c("NULL", "a named list of edi_*() specs"))
	}
	nms = names(procedures) %||% rep("", length(procedures))
	nms[is.na(nms)] = ""
	out = vector("list", length(procedures))
	for (i in seq_along(procedures)) {
		# A bare kind label ("wald", "rand", "bootstrap", ...) asks for that kind's own spec, built per
		# class (so "wald" is the class's own asymptotic test where it has one, as 1.0.x methods = "wald").
		p_i = procedures[[i]]
		if (is.character(p_i) && length(p_i) == 1L && !is.na(p_i) && p_i %in% names(EDI_INFERENCE_SUITE_SENTINEL_SPECS)) {
			out[[i]] = list(request = if (nzchar(nms[[i]])) nms[[i]] else p_i, method = p_i, type = NA_character_, procedure = NULL)
			next
		}
		spec = edi_as_spec(p_i, where = where)
		if (identical(spec, "auto")) {
			edi_stop_invalid_argument(where, "procedures", "auto", "an edi_*() spec or a procedure shorthand",
				"\"auto\" names no procedure here: leave `procedures = NULL` for the default set.")
		}
		lab = run_all_inference_spec_label(spec)
		if (is.null(lab)) {
			edi_stop_invalid_argument(where, "procedures", format(spec), names(EDI_INFERENCE_SUITE_SENTINEL_SPECS),
				"The suite runs these procedure kinds; the m-out-of-n bootstrap and subsampling are not among them.")
		}
		out[[i]] = list(request = if (nzchar(nms[[i]])) nms[[i]] else run_all_inference_default_request_name(lab$method, lab$type),
			method = lab$method, type = lab$type, procedure = run_all_inference_fill_spec_counts(spec, counts))
	}
	reqs = vapply(out, `[[`, character(1L), "request")
	if (anyDuplicated(reqs)) {
		edi_stop_invalid_argument(where, "procedures", unique(reqs[duplicated(reqs)]), "distinct request names",
			"Each request name (the list name, else the procedure kind) may appear once; name repeated procedures apart.")
	}
	out
}

#' The values of `run_all_inference(estimate_type = , estimand = )`:
#' a character vector of distinct values,
#' each run for every class (`"auto"`: the class default). Values are checked
#' by the verbs against each class's registry, so an unsupported one is that
#' class's refused rows, not an error of the run. A vector named by class (the
#' provisional per-class form) errors.
#' @keywords internal
#' @noRd
run_all_inference_value_vector = function(x, argument) {
	where = "InferenceSuite$run_all_inference()"
	if (!is.character(x) || !length(x) || anyNA(x) || any(!nzchar(x)) || anyDuplicated(x)) {
		edi_stop_invalid_argument(where, argument, x, c("\"auto\"", "a character vector of distinct values"))
	}
	if (!is.null(names(x))) {
		edi_stop_invalid_argument(where, argument, x, "an unnamed character vector",
			"Every value runs for every class (a class that does not support one records refused rows); names are not used.")
	}
	x
}

#' One task per planned task x `estimate_type` value x `estimand` value
#'. A task keeps its seed; with more than one
#' value its id gains `"<estimate_type|estimand>"`.
#' @keywords internal
#' @noRd
run_all_inference_expand_value_tasks = function(tasks, estimate_type_values, estimand_values) {
	multi = length(estimate_type_values) > 1L || length(estimand_values) > 1L
	out = vector("list", length(tasks) * length(estimate_type_values) * length(estimand_values))
	k = 0L
	for (t in tasks) for (et in estimate_type_values) for (es in estimand_values) {
		t2 = t
		t2$estimate_type = et
		t2$estimand = es
		if (multi) t2$result_name = sprintf("%s<%s|%s>", t$result_name, et, es)
		k = k + 1L
		out[[k]] = t2
	}
	out
}

#' Errors when `run_all_inference(quantities = )` names a request the run does not
#' have: a name of `procedures`, or, for the default set, a procedure kind or
#' `"<kind>_<type>"` some task runs.
#' @keywords internal
#' @noRd
run_all_inference_check_quantities_names = function(quantities_for, tasks, procedure_requests = NULL) {
	named = attr(quantities_for, "named", exact = TRUE)
	if (!length(named)) return(invisible(NULL))
	known = if (!is.null(procedure_requests)) vapply(procedure_requests, `[[`, character(1L), "request") else
		c(names(EDI_INFERENCE_SUITE_SENTINEL_SPECS), unlist(lapply(tasks, `[[`, "request"), use.names = FALSE))
	unknown = setdiff(named, known)
	if (length(unknown)) {
		edi_stop_invalid_argument("InferenceSuite$run_all_inference()", "quantities", unknown, unique(stats::na.omit(known)),
			"`quantities` list names must be request names of this run.")
	}
	invisible(NULL)
}

#' Whether inference class `nm` has *any* capability (CI or p-value) for
#' method sentinel `m`, checked via the registry's
#' `get_effective_capabilities()` -- no instantiation needed, matching the
#' architecture's "discovery reads metadata, never constructors" rule (same
#' pattern `inference_class_accepts_model_formula()` uses for `formulas`).
#'
#' @keywords internal
#' @noRd
inference_class_has_method = function(nm, m, des_obj = NULL) {
	caps = get_effective_capabilities(nm, des_obj)
	entry_ci = Find(function(e) identical(e$label, m), EDI_INFERENCE_SUITE_CI_METHOD_PRIORITY)
	entry_pval = Find(function(e) identical(e$label, m), EDI_INFERENCE_SUITE_PVAL_METHOD_PRIORITY)
	(!is.null(entry_ci) && entry_ci$capability %in% caps) ||
		(!is.null(entry_pval) && entry_pval$capability %in% caps)
}

# Sentinels whose registered capability genuinely requires the *design
# instance* to support drawing alternative randomizations (`des_obj$
# supports_randomization_draw()`), derived from `EDI_INFERENCE_SUITE_CI_
# METHOD_PRIORITY`/`_PVAL_METHOD_PRIORITY`'s own `capability` field --
# not a hand-typed sentinel-label list (per user request, 2026-08-21:
# "this is a hack ... this should be handled at the Design class's own
# introspection"; a literal `c("rand", "rand_bootstrap")` here would be
# exactly the same kind of hand-maintained, driftable constant TODO-23
# already replaced `EDI_INFERENCE_SUITE_METHOD_SENTINELS` itself with a
# derivation to avoid). Every capability whose name starts with
# `"randomization"` (`"randomization_test"`, `"randomization_ci"`,
# `"randomization_bootstrap"`, `"randomization_bootstrap_ci"` today --
# confirmed by reading `contracts_mixins.R`'s registry, not assumed) is,
# by that naming convention, genuinely design-randomization-dependent;
# this derivation picks up any future capability following the same
# convention automatically, with no edit needed here. The actual
# *design-instance* check itself already lives on `Design` (`des_obj$
# supports_randomization_draw()`, `ObservationalDesign` overriding it to
# `FALSE`) -- this constant only maps sentinel labels to "does this
# sentinel's capability need that check," which has to live somewhere on
# the `InferenceSuite` side since sentinels are an `InferenceSuite`-only
# concept the `Design`/`Inference` classes don't know about.
#
#'
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_RANDOMIZATION_DEPENDENT_SENTINELS = unique(c(
	vapply(
		Filter(function(e) grepl("^randomization", e$capability), EDI_INFERENCE_SUITE_CI_METHOD_PRIORITY),
		`[[`, character(1L), "label"
	),
	vapply(
		Filter(function(e) grepl("^randomization", e$capability), EDI_INFERENCE_SUITE_PVAL_METHOD_PRIORITY),
		`[[`, character(1L), "label"
	)
))

#' Whether concrete class `nm` actually implements the exact (closed-form
#' analytic) Bartlett-corrected likelihood-ratio test/CI. Closes a real gap
#' (per user report, 2026-08-23): `"lik_ratio_bartlett_exact"`'s
#' `EDI_INFERENCE_SUITE_CI_METHOD_PRIORITY`/`_PVAL_METHOD_PRIORITY` entries
#' are gated by the coarser `"likelihood_tests"` capability shared with
#' score/lik_ratio/gradient/bartlett-approx -- true for every class with
#' *any* likelihood-test capability, even the (large majority) that never
#' override `supports_bartlett_likelihood_ratio_exact()` away from its
#' `FALSE` default -- so a task was being generated and then silently
#' NA-ing at call time for every one of them.
#'
#' Constructs a real (disposable) instance to check, rather than a bare
#' unconstructed-generator probe: an earlier version of this function tried
#' the latter (mirroring `inference_class_registry.R`'s `infer_inference_
#' requires_blocking_design()`/`infer_inference_estimand_type()`, which use
#' it safely for methods defined directly in a class's own eager `private`
#' block), but this specific method is sourced through this package's lazy
#' component-loading system for most classes -- the bare generator's
#' `private_methods` entry for it is a lazy dispatch stub, not the literal
#' body, and invoking that stub without a bound `private` environment
#' throws even for the one class (`InferenceContinKKOLSOneLik`) confirmed
#' to override it `TRUE` (verified directly: the bare-generator probe
#' returned `FALSE` for it, which is wrong). Same "pay one extra
#' construction" cost this file already accepts elsewhere for exactly this
#' reason (`run_all_inference_probe_supported_types()`'s own docs). Returns
#' `FALSE` (not an error) if construction fails for any reason -- mirrors
#' this file's established "missing capability -> empty/FALSE, never abort
#' discovery" pattern.
#'
#' Deliberately does NOT extend to `supports_bartlett_likelihood_ratio_
#' approx()`: that sentinel keeps degrading to `NA` with the method name
#' still visible (the existing, correctly-scoped rule) rather than adding a
#' second per-task construction to this already-per-class-construction path.
#'
#' @keywords internal
#' @noRd
inference_class_supports_bartlett_exact = function(nm, des_obj, params = list()) {
	tryCatch({
		cls = get(nm, envir = getNamespace("EDI"))
		inf_obj = do.call(cls$new, c(list(des_obj = des_obj), params))
		isTRUE(inf_obj$.__enclos_env__$private$supports_bartlett_likelihood_ratio_exact())
	}, error = function(e) FALSE)
}

#' The likelihood-test sentinels whose availability is a testing type the
#' class registry lists for the class (`run_all_inference_object_tests()`),
#' not only the class-level `"likelihood_tests"` capability.
#'
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_TESTING_TYPE_SENTINELS = c("score", "lik_ratio", "gradient")

#' The asymptotic tests `inf_obj` supports: the values of
#' `edi_asymp(test = )` its class registry entry allows
#' (the registry replaces the removed
#' `get_supported_testing_types()`), as testing types (`"wald"` first, when the
#' class has the Wald procedure). `NULL` when the class has no registry entry.
#'
#' @keywords internal
#' @noRd
run_all_inference_object_tests = function(inf_obj) {
	support = run_all_inference_object_support(inf_obj)
	if (is.null(support)) return(NULL)
	tests = tryCatch(edi_unified_supported_values(inf_obj, support, edi_asymp(), "test", "pval"), error = function(e) NULL)
	if (is.null(tests)) return(NULL)
	c(if ("wald" %in% (support$testing_types %||% character())) "wald", setdiff(tests, c("native", "log_rank", "lik_ratio_bartlett")))
}

#' Testing types an instance of class `nm` on `des_obj` supports
#' (`run_all_inference_object_tests()`), from a disposable instance (no fit).
#'
#' score / lik_ratio / gradient were gated only by the
#' class-level `"likelihood_tests"` capability, which every class composing the
#' likelihood-test component has, so a Wald-only instance
#' (`InferenceIncidModifiedPoisson`, `InferencePropFractionalLogit`) still got
#' those rows. Returns `NULL` (no filtering) when the class cannot be
#' constructed or has no registry entry, so discovery never aborts here.
#'
#' @keywords internal
#' @noRd
inference_class_supported_testing_types = function(nm, des_obj, params = list()) {
	tryCatch({
		cls = get(nm, envir = getNamespace("EDI"))
		# A constructor's data warning (e.g. exact 0 / 1 proportions) belongs to the class's own rows, which keep it; it
		# must not also escape from this throwaway instance.
		inf_obj = suppressWarnings(do.call(cls$new, c(list(des_obj = des_obj), params)))
		run_all_inference_object_tests(inf_obj)
	}, error = function(e) NULL)
}

#' Whether concrete class `nm` reports jackknife as *permanently*
#' unsupported (`jackknife_always_nonestimable()`, a per-class constant --
#' see `inference_all_abstract_jackknife.R`'s own docs), not merely
#' nonestimable for some particular dataset. Unlike `inference_class_
#' supports_bartlett_exact()`, safe to check via bare-generator introspection
#' (no construction needed): every real override of this method (`Inference
#' AllSimpleWilcox`/`InferenceAllKKWilcoxIVWC`, both `TRUE`) is a
#' self/private-free literal defined directly in the concrete class's own
#' eager `private = list(...)`, the same already-established "safe invoke
#' without construction" shape as `design_compatibility_reason()` in those
#' same files -- verified directly (not assumed) by calling it bare on both
#' overrides and the base `FALSE` default before wiring this in.
#'
#' @keywords internal
#' @noRd
inference_class_jackknife_always_nonestimable = function(nm) {
	# Owner ruling 2026-12-03: the inference registry is the source of truth.
	if ("jackknife" %in% (EDI_INFERENCE_EXCLUDED_CAPABILITIES[[nm]] %||% character())) return(TRUE)
	generator = tryCatch(get(nm, envir = getNamespace("EDI")), error = function(e) NULL)
	current = generator
	while (!is.null(current)) {
		fn = current$private_methods$jackknife_always_nonestimable
		if (!is.null(fn)) return(isTRUE(tryCatch(fn(), error = function(e) FALSE)))
		current = current$get_inherit()
	}
	FALSE
}

#' Which of `methods` (already validated against `EDI_INFERENCE_SUITE_METHOD_SENTINELS`)
#' class `nm` has any capability for -- backs `run_all_inference_build_tasks()`'s
#' `methods` fan-out, same registry-only, no-instantiation approach as
#' `inference_class_accepts_model_formula()` -- except for
#' `EDI_INFERENCE_SUITE_RANDOMIZATION_DEPENDENT_SENTINELS`, filtered
#' against the actual `des_obj` instance's `supports_randomization_draw()`
#' (see that constant's docs) rather than purely by class-level registry
#' metadata, since class-level capability tags can't know whether *this*
#' `des_obj` supports randomization draws at all; and `"lik_ratio_bartlett_
#' exact"`, filtered against `inference_class_supports_bartlett_exact()`
#' (see that function's own docs) for the same reason the coarser
#' `"likelihood_tests"` capability alone over-approximates it; and
#' `"jackknife"`, filtered against `inference_class_jackknife_always_
#' nonestimable()` for classes whose jackknife is permanently unsupported
#' regardless of data (the Hodges-Lehmann Wilcoxon-shift families), not
#' merely nonestimable for a particular fit.
#'
#' @param des_obj The `Design` instance being fit against. `NULL` skips the
#'   randomization-support filter entirely (treated as "supported") --
#'   only used by call sites that don't have a real `des_obj` yet (there
#'   are none in this file today; the parameter exists so this function's
#'   contract is explicit rather than silently assuming a global).
#'
#' @keywords internal
#' @noRd
run_all_inference_class_applicable_methods = function(nm, methods, des_obj = NULL, params = list()) {
	if (!is.null(des_obj)) {
		if (!isTRUE(des_obj$supports_randomization_draw())) {
			methods = setdiff(methods, EDI_INFERENCE_SUITE_RANDOMIZATION_DEPENDENT_SENTINELS)
		} else if (identical(des_obj$get_response_type(), "incidence")) {
			# `"rand"` used to be spared here (kept applicable) for a
			# Zhang-eligible design (`is_a_bernoulli_capable() ||
			# is_a_kk_matching_capable()`) because Zhang's exact-combined
			# test covered both its p-value and its CI. That CI dispatch was
			# disabled 2026-08-27 (see incidence_randomization_cis.md --
			# `zhang_ci_exact_combined()` computed one design-level CI on
			# the log-odds-ratio scale and reported it verbatim regardless
			# of the calling class's own estimand, giving wrong-scale bounds
			# for anything else), and the resulting row -- a real p-value
			# alongside a permanently-`NA` CI and an explanatory message --
			# read as noise rather than a useful result (per user request,
			# 2026-08-27: "i'd rather the rand CI attempt not show up as a
			# row at all for incidence"). So `"rand"` (and every other
			# randomization-dependent sentinel, none of which had a Zhang
			# escape hatch to begin with) is excluded for every incidence
			# design now, not just a Zhang-ineligible one -- this task is
			# never built, so no row for it ever appears, regardless of
			# whether the underlying p-value would have been computable.
			methods = setdiff(methods, EDI_INFERENCE_SUITE_RANDOMIZATION_DEPENDENT_SENTINELS)
		}
	}
	if (!is.null(des_obj) && "lik_ratio_bartlett_exact" %in% methods &&
			!inference_class_supports_bartlett_exact(nm, des_obj, params)) {
		methods = setdiff(methods, "lik_ratio_bartlett_exact")
	}
	if ("jackknife" %in% methods && inference_class_jackknife_always_nonestimable(nm)) {
		methods = setdiff(methods, "jackknife")
	}
	# v1.0.7-TODO-221: no score / lik_ratio / gradient task for an instance whose
	# registry tests (run_all_inference_object_tests()) lack that type (a Wald-only class that still
	# composes the likelihood-test component).
	if (!is.null(des_obj) && any(EDI_INFERENCE_SUITE_TESTING_TYPE_SENTINELS %in% methods)) {
		supported_types = inference_class_supported_testing_types(nm, des_obj, params)
		if (is.character(supported_types)) {
			methods = setdiff(methods, setdiff(EDI_INFERENCE_SUITE_TESTING_TYPE_SENTINELS, supported_types))
		}
	}
	Filter(function(m) inference_class_has_method(nm, m, des_obj), methods)
}

#' Whether one planned InferenceSuite task is listed in the public
#' comprehensive slow-path registry.
#'
#' A suite task computes both the CI and p-value for one sentinel/type pair.
#' Therefore a slow declaration on either side suppresses the whole task when
#' `run_all_inference()` is using its default method selection. Explicitly
#' supplied `methods` remain an opt-in escape hatch.
#'
#' @keywords internal
#' @noRd
run_all_inference_task_is_comprehensive_slow_path = function(task, response_type, rules = EDI_COMPREHENSIVE_SLOW_PATHS) {
	cls = task$cls_name
	method = task$method
	type = task$type
	has_rule = function(rule_names) {
		any(vapply(rule_names, function(rule_name) cls %in% rules[[rule_name]], logical(1L)))
	}
	type_is = function(types) !is.na(type) && type %in% types

	# Exact operation entries use the comprehensive harness's procedure
	# labels. Match both sides of the suite task, plus its always-required
	# point estimate. Typed default calls are represented by the untyped
	# label; nondefault types add the harness's `type=<t>` argument.
	ci_entry = Find(function(entry) identical(entry$label, method), EDI_INFERENCE_SUITE_CI_METHOD_PRIORITY)
	pval_entry = Find(function(entry) identical(entry$label, method), EDI_INFERENCE_SUITE_PVAL_METHOD_PRIORITY)
	operation_names = "compute_estimate"
	for (entry in Filter(Negate(is.null), list(ci_entry, pval_entry))) {
		if (is.na(type) || type %in% c("percentile", "default")) {
			operation_names = c(operation_names, entry$harness_operation)
		} else {
			# a typed call: `<label>:type=<t>`, or `<label>,type=<t>` after an argument list (the harness's
			# comprehensive_relabel() convention, R/dev_tests/comprehensive_procedure_labels.R)
			sep = if (grepl("=", entry$harness_operation, fixed = TRUE)) ",type=" else ":type="
			operation_names = c(operation_names, paste0(entry$harness_operation, sep, type))
		}
	}
	if (method %in% c("lik_ratio_bartlett_exact", "lik_ratio_bartlett_approx")) {
		operation_names = c(
			operation_names,
			"compute_ci:asymp:test=lik_ratio_bartlett",
			"compute_pval:asymp:test=lik_ratio_bartlett"
		)
	}
	exact_keys = paste(response_type, cls, unique(operation_names), sep = "||")
	if (any(exact_keys %in% rules$exact_operations)) return(TRUE)
	if (!is.null(task$model_formula)) {
		model_formula_str = paste(deparse(task$model_formula), collapse = " ")
		exact_keys_with_formula = paste(exact_keys, model_formula_str, sep = "||")
		if (any(exact_keys_with_formula %in% rules$exact_operations)) return(TRUE)
	}

	family_slow = switch(
		method,
		bootstrap = has_rule(c("bootstrap", "boot_ci")) ||
			has_rule(if (type_is("basic")) "boot_ci_basic" else character()) ||
			has_rule(if (type_is("bca")) "boot_ci_bca" else character()) ||
			has_rule(if (type_is(c("studentized", "bootstrap-t"))) c("boot_stud", "boot_pval_stud") else character()) ||
			has_rule(if (type_is("symmetric")) "boot_pval_symmetric" else character()) ||
			has_rule(if (is.na(type) || type_is(c("percentile", "default"))) "boot_ci_default" else character()),
		rand = has_rule(c("rand", "rand_ci")),
		score = has_rule("score_ci"),
		lik_ratio = has_rule("lik_ratio_ci"),
		# The comprehensive harness treats the class-level `bootstrap` bucket as
		# slow for Bayesian bootstrap as well as ordinary bootstrap.
		bayes_boot = has_rule(c("bootstrap", "bbt_pval", "bbt_ci")) ||
			has_rule(if (type_is("symmetric")) "bbt_pval_symmetric" else character()) ||
			has_rule(if (type_is("wald")) "bbt_pval_wald" else character()) ||
			has_rule(if (type_is(c("studentized", "bootstrap-t"))) "bbt_pval_studentized" else character()) ||
			has_rule(if (is.na(type) || type_is(c("percentile", "default"))) "bbt_ci_default" else character()),
		jackknife = has_rule("jack"),
		param_boot = has_rule(c("pboot_ci", "lik_ratio_bootstrap_pval")),
		param_boot_direct = has_rule(c("param_bootstrap_estimate", "param_bootstrap_pval", "param_bootstrap_ci")),
		lik_ratio_bartlett_exact = has_rule("bartlett_pval"),
		lik_ratio_bartlett_approx = has_rule("bartlett_pval"),
		# A suite task couples its bootstrap-randomization CI and p-value. The
		# harness suppresses that CI for class-level bootstrap, randomization,
		# and randomization-CI declarations, so any of those suppresses the task.
		rand_bootstrap = has_rule(c("bootstrap", "rand", "rand_ci", "brt_ci_all")) ||
			has_rule(if (type_is("smoothed")) c("brt_pval_smoothed", "brt_ci_smoothed") else character()) ||
			has_rule(if (type_is(c("studentized", "symmetric-percentile-t"))) c("brt_pval_typed", "brt_ci_typed") else character()),
		FALSE
	)
	isTRUE(family_slow)
}

# Which run_all_inference() count argument reaches which sentinel
# (v1.0.6-TODO-151 follow-up, owner 2026-11-19): `r` reaches the randomization
# procedures (the randomization test / CI as `edi_randomization(r = )`, the
# randomization bootstrap as `edi_rand_bootstrap(B = )`), `B` the bootstrap
# procedures (`edi_bootstrap(B = )`, `edi_param_bootstrap(B = )`). The specs
# are filled by `run_all_inference_fill_spec_counts()`; this table is read by
# the minimum-`B` check.
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_RESAMPLE_COUNT_ARGS = list(
	rand              = list(count = "r", formal = "r"),
	rand_bootstrap    = list(count = "r", formal = "B"),
	bootstrap         = list(count = "B", formal = "B"),
	bayes_boot        = list(count = "B", formal = "B"),
	param_boot        = list(count = "B", formal = "B"),
	param_boot_direct = list(count = "B", formal = "B")
)

#' Why `inf_obj` lacks `capability` here, for the row's
#' `message`: refused for this design / response type when the class offers it
#' at class level, else not offered by the class at all. For the
#' randomization CI the refusal names the scale-mismatch reason the
#' randomization CI itself stops with.
#'
#' @keywords internal
#' @noRd
run_all_inference_capability_refusal_reason = function(inf_obj, capability) {
	cls = class(inf_obj)[1L]
	class_level = tryCatch(get_effective_capabilities(cls), error = function(e) character())
	if (!(capability %in% class_level)) return(sprintf("this class does not offer %s", capability))
	des_obj = tryCatch(inf_obj$.__enclos_env__$private$des_obj, error = function(e) NULL)
	resp = tryCatch(des_obj$get_response_type(), error = function(e) NA_character_)
	detail = NULL
	if (identical(capability, "randomization_ci") && is.character(resp) && length(resp) == 1L && !is.na(resp)) {
		detail = if (identical(resp, "incidence")) {
			"randomization CIs are disabled for incidence responses"
		} else {
			tryCatch(inference_randomization_ci_scale_mismatch(class(inf_obj), resp,
				inference_uses_model_scale_randomization_transform(inf_obj)), error = function(e) NULL)
		}
	}
	sprintf("%s is refused for this design%s%s", capability,
		if (is.character(resp) && length(resp) == 1L && !is.na(resp)) sprintf(" (%s response)", resp) else "",
		if (is.null(detail)) "" else paste0(": ", detail))
}

#' Why `run_all_inference()` skips testing-type sentinel `method` for `inf_obj`
#'.
#'
#' @keywords internal
#' @noRd
run_all_inference_testing_type_refusal_reason = function(inf_obj, method) {
	supported = run_all_inference_object_tests(inf_obj) %||% character()
	sprintf("the %s test is not supported by this class (supported testing types: %s)",
		method, if (length(supported)) paste(supported, collapse = ", ") else "none")
}

#' Why one side (`"ci"` / `"pval"`) of sentinel `method` is not run on
#' `inf_obj`, or `NULL` when it runs. Reads the
#' capabilities and the class-support registry; the verb would refuse each of
#' these cases too, but the row then reports a skip (an `NA` procedure and the
#' reason in `message`) rather than an attempted, failed procedure.
#'
#' @keywords internal
#' @noRd
run_all_inference_side_skip_reason = function(inf_obj, entry, method, type, side) {
	if (!(entry$capability %in% inf_obj$capabilities())) {
		return(run_all_inference_capability_refusal_reason(inf_obj, entry$capability))
	}
	# The Bartlett sentinels are gated only by the coarse "likelihood_tests"
	# capability; only classes with a Bartlett correction factor list them among
	# their registry tests (2026-08-21: "why is Bartlett running for Probit?").
	if (method %in% c("lik_ratio_bartlett_exact", "lik_ratio_bartlett_approx")) {
		tests = run_all_inference_object_tests(inf_obj)
		if (!is.null(tests) && !(method %in% tests)) return("this class has no Bartlett correction")
	}
	# v1.0.7-TODO-221: the same per-instance check for score / lik_ratio / gradient.
	if (method %in% EDI_INFERENCE_SUITE_TESTING_TYPE_SENTINELS) {
		tests = run_all_inference_object_tests(inf_obj)
		if (!is.null(tests) && !(method %in% tests)) return(run_all_inference_testing_type_refusal_reason(inf_obj, method))
	}
	# The randomization p-value of an incidence design that is neither a
	# rerandomization nor has a custom statistic is not available
	# (fix_inference_hierarchy.md, 2026-08-21): a skip, not a swallowed error.
	if (identical(side, "pval") && identical(method, "rand") && is.function(inf_obj$supports_rand_pval_for_incidence) &&
			!isTRUE(inf_obj$supports_rand_pval_for_incidence())) {
		return("the randomization p-value is not available for this incidence design")
	}
	if (!is.na(type) && method %in% EDI_INFERENCE_SUITE_TYPED_SENTINELS) {
		field = EDI_INFERENCE_SUITE_TYPED_SENTINEL_TYPE_FIELDS[[method]][[side]]
		types = run_all_inference_object_support(inf_obj)[[field]] %||% character()
		if (!(type %in% types)) return(sprintf("type '%s' has no %s for this class", type, if (identical(side, "ci")) "CI" else "p-value"))
	}
	NULL
}

#' Runs one side of one suite task through the unified verbs:
#' `inf_obj$compute_ci()` / `inf_obj$compute_pval()` with the task's procedure
#' spec (`run_all_inference_task_spec()`), its seed, and the run's
#' `estimate_type` / `estimand`. No cascading to another sentinel if this one is
#' unavailable or fails.
#'
#' Returns `list(lower, upper, method, procedure)` (CI) or
#' `list(pval, method, procedure)` (p-value). `procedure` is the resolved spec,
#' `format(procedure_used(result))`, when the call returned; the requested spec
#' when it errored (its `error` text is kept, 2026-08-21: "why does Zhang
#' produce no output but status is ok?"); `NA` with a `skipped` reason when the
#' side was not run (`run_all_inference_side_skip_reason()`). `method` is the
#' sentinel label whenever an attempt was made (2026-08-19: "always print out
#' ... which method actually failed"), `NA` otherwise.
#'
#' The p-value tests compute_pval()'s default `delta = 0`, which is "no effect" on
#' every estimand, the
#' null the 1.0.x suite reached through each method's own default.
#'
#' @keywords internal
#' @noRd
run_all_inference_call_side = function(side, inf_obj, alpha, method, type = NA_character_, resample_counts = NULL,
		procedure = NULL, seed = NULL, estimate_type = "auto", estimand = "auto") {
	ci_side = identical(side, "ci")
	empty = function(...) {
		base = if (ci_side) list(lower = NA_real_, upper = NA_real_) else list(pval = NA_real_)
		c(base, list(method = NA_character_, procedure = NA_character_), list(...))
	}
	priority = if (ci_side) EDI_INFERENCE_SUITE_CI_METHOD_PRIORITY else EDI_INFERENCE_SUITE_PVAL_METHOD_PRIORITY
	entry = Find(function(e) identical(e$label, method), priority)
	if (is.null(entry)) return(empty())
	skip = run_all_inference_side_skip_reason(inf_obj, entry, method, type, side)
	if (!is.null(skip)) return(empty(skipped = skip))
	spec = run_all_inference_task_spec(inf_obj, method, type, resample_counts, procedure, seed)
	control = edi_control(show_progress = FALSE)
	res = tryCatch(if (ci_side) {
		inf_obj$compute_ci(alpha = alpha, procedure = spec, estimate_type = estimate_type, estimand = estimand, control = control)
	} else {
		inf_obj$compute_pval(procedure = spec, estimate_type = estimate_type, estimand = estimand, control = control)
	}, error = function(e) e)
	if (inherits(res, "error")) {
		out = empty(error = conditionMessage(res))
		out$method = entry$label
		out$procedure = format(spec)
		return(out)
	}
	used = tryCatch(format(procedure_used(res)), error = function(e) format(spec))
	val = suppressWarnings(as.numeric(res))
	if (ci_side && length(val) == 2L && all(is.finite(val))) {
		return(list(lower = val[[1L]], upper = val[[2L]], method = entry$label, procedure = used))
	}
	if (!ci_side && length(val) == 1L && is.finite(val)) {
		return(list(pval = val, method = entry$label, procedure = used))
	}
	out = empty(error = if (ci_side) "returned a non-finite interval" else "returned a non-finite p-value")
	out$method = entry$label
	out$procedure = used
	out
}

#' The CI side of one suite task; see `run_all_inference_call_side()`.
#' @keywords internal
#' @noRd
run_all_inference_call_ci_for_method = function(inf_obj, alpha, method, type = NA_character_, resample_counts = NULL,
		procedure = NULL, seed = NULL, estimate_type = "auto", estimand = "auto") {
	run_all_inference_call_side("ci", inf_obj, alpha, method, type, resample_counts, procedure, seed, estimate_type, estimand)
}

#' The p-value side of one suite task; see `run_all_inference_call_side()`.
#' @keywords internal
#' @noRd
run_all_inference_call_pval_for_method = function(inf_obj, method, type = NA_character_, resample_counts = NULL,
		procedure = NULL, seed = NULL, estimate_type = "auto", estimand = "auto") {
	run_all_inference_call_side("pval", inf_obj, NULL, method, type, resample_counts, procedure, seed, estimate_type, estimand)
}

#' Estimand label for `cls_name`, read from the class metadata registry's
#' `estimand` field (`inference_class_registry.R`'s
#' `infer_inference_estimand_type()`, folded in at
#' `populate_inference_class_registry()` time by walking the generator's
#' declared `get_estimand_type()` private method -- see that class's own
#' roxygen on `Inference$get_estimand_type()` for the full design). Registry
#' lookup, not instance introspection: works even for a class whose
#' construction/fit failed (no `inf_obj` needed), and matches the
#' architecture's "Discovery reads metadata, never constructors" rule.
#' `NA_character_` for any class that hasn't declared one (still the vast
#' majority as of this writing -- declaring a value is opt-in, not
#' required).
#'
#' @keywords internal
#' @noRd
# Estimand tags (the raw `EDI_INFERENCE_ESTIMAND_TAGS` values) that are
# genuinely on a **raw multiplicative** scale -- positive support, null
# effect at 1, e.g. `"RR"` (risk ratio) -- as opposed to every other
# estimand tag in the registry, which is either already a *difference*
# (`"RD"`, `"mean_difference"`, ...) or already **log-transformed** by the
# estimator itself (`"log_odds_ratio_*"`, `"log_rate_ratio_*"`,
# `"log_time_ratio"`, `"log_hazard_ratio"`, ...) -- for those, the reported
# number is already an additive effect on the log scale, so a *further*
# log10 transform of that number would be nonsensical (and can be
# negative, which log10 can't even display). Per user request, 2026-08-20
# ("for each estimand, decide if it makes sense to display on a log10
# scale") -- used by `run_all_inference_plot_ci_forest()` to pick
# `scale_x_log10()` (null
# reference line at 1) vs. linear (null at 0) per estimand, closing the
# "ratio-scale nulls would need a per-class scale declaration" known
# limitation those two functions previously documented. Cox-PH-family
# classes were tagged `"hazard_ratio"` here until 2026-08-26 despite their
# own `compute_estimate()` always returning the log-hazard-ratio
# (`beta_hat_T`, per their own roxygen) -- a raw-scale tag on a log-scale
# value, causing negative "hazard ratio" point estimates in suite output
# and a wrong (positive-support, null-at-1) log10-axis/null-value
# assumption downstream. Retagged `"log_hazard_ratio"`, consistent with the
# `"log_time_ratio"`/`"log_odds_ratio_*"` family, and removed from this set.
#
#' @keywords internal
#' @noRd
EDI_INFERENCE_LOG_SCALE_ESTIMANDS = c("RR")

#' Whether estimand `estimand` should render on a log10 x-axis, further
#' gated on every value actually being finite and strictly positive (log10
#' requires positive support -- a class that somehow reports a
#' non-positive point estimate/CI bound for a nominally ratio-scale
#' estimand falls back to linear rather than producing an unplottable
#' panel).
#'
#' @keywords internal
#' @noRd
run_all_inference_estimand_use_log10 = function(estimand, values) {
	!is.na(estimand) && estimand %in% EDI_INFERENCE_LOG_SCALE_ESTIMANDS &&
		length(values) > 0L && all(is.finite(values)) && all(values > 0)
}

# Refs: v1.1.0-TODO-299 Phase 4 item R2
#' The estimand a row targets, from the naming table keyed by (class, estimand)
#' (edi_estimand_name()): the class's registry tag for its conditional estimand, else the marginal
#' estimand's tag. `estimand` is the call's ("auto": the class's default estimand).
#' @keywords internal
#' @noRd
run_all_inference_estimand = function(cls_name, estimand = "auto") {
	tryCatch({
		if (identical(estimand, "auto") || is.null(estimand)) estimand = EDI_UNIFIED_CLASS_SUPPORT[[cls_name]]$default_estimand %||% "conditional"
		edi_estimand_name(cls_name, estimand) %||% NA_character_
	}, error = function(e) NA_character_)
}

# Whether inference class `nm`'s constructor syntactically accepts a
# `model_formula` argument. Inspect the effective `initialize()` method:
# R6 generators expose only `...` on `$new()`, and some inference classes
# use a lazy `initialize(...)` stub whose real signature is in its component.
# Purely syntactic: `TRUE` does not mean the class's fit actually reads the
# formula, only that a caller may legally pass one at construction time --
# see the `adjusts_for_covariates` registry field (audited in full in
# `fix_inference_hierarchy.md`, 2026-08-19) for that separate, harder
# question. Backs `run_all_inference_build_tasks()`'s `formulas` fan-out.
#
#'
#'
#'
#' @keywords internal
#' @noRd
inference_class_accepts_model_formula = function(nm) {
	cls = get(nm, envir = getNamespace("EDI"))
	repeat {
		initializer = cls$public_methods$initialize
		if (is.function(initializer)) {
			lazy_component = attr(initializer, "inference_lazy_component_stub", exact = TRUE)
			if (!is.null(lazy_component)) {
				initializer = get_lazy_component_dispatch(lazy_component, nm)$public$initialize
			}
			return("model_formula" %in% names(formals(initializer)))
		}
		cls = cls$get_inherit()
		if (is.null(cls)) return(FALSE)
	}
}

#' Normalizes `InferenceSuite$run_all_inference()`'s `formulas` argument
#' into `NULL` or a plain list of `formula` objects, accepting every input
#' shape a caller might reasonably pass: a single bare formula (`~ .`), a
#' character formula string (`"~ ."`), or a collection of either --
#' including `c(~ 1, ~ .)`, which base R already returns as a plain `list`
#' of two `formula` objects (formulas have no `c()` method of their own), so
#' no special-casing is needed for that shape specifically. Character
#' elements are converted via `stats::as.formula()`; formula elements pass
#' through unchanged. Does not validate -- `run_all_inference()` asserts the
#' *pre*-normalization input shape itself (so a malformed element reports
#' clearly against what the caller actually typed).
#'
#' @keywords internal
#' @noRd
run_all_inference_normalize_formulas = function(formulas) {
	if (is.null(formulas)) return(NULL)
	if (inherits(formulas, "formula")) formulas = list(formulas)
	formulas = as.list(formulas)
	lapply(formulas, function(f) if (is.character(f)) stats::as.formula(f) else f)
}

#' Why class `nm` does not run procedure kind `kind` on `des_obj`, for an
#' explicit request the task planner found inapplicable
#' (`run_all_inference_class_applicable_methods()`); the row records it as
#' refused.
#' @keywords internal
#' @noRd
run_all_inference_planning_refusal_reason = function(nm, kind, des_obj = NULL) {
	if (kind %in% EDI_INFERENCE_SUITE_RANDOMIZATION_DEPENDENT_SENTINELS && !is.null(des_obj)) {
		if (!isTRUE(des_obj$supports_randomization_draw())) return("the design does not support randomization draws")
		if (identical(des_obj$get_response_type(), "incidence")) return("randomization procedures are not run for incidence responses")
	}
	if (identical(kind, "lik_ratio_bartlett_exact")) return("this class has no exact Bartlett correction")
	if (identical(kind, "jackknife") && inference_class_jackknife_always_nonestimable(nm)) return("the jackknife is never estimable for this class")
	if (kind %in% EDI_INFERENCE_SUITE_TESTING_TYPE_SENTINELS) return(sprintf("the %s test is not supported by this class", kind))
	sprintf("this class does not offer the %s procedure", kind)
}

#' Expands `cls_names` x `formulas` x `methods` into one fitting task per
#' (class, formula, method) combination, for `InferenceSuite$
#' run_all_inference()`'s `formulas`/`methods` arguments.
#'
#' \strong{Formula dimension}: `formulas = NULL` (the default) contributes
#' one formula-slot per class with `model_formula = NULL` -- identical to
#' pre-`formulas` behavior, since `model_formula = NULL` at construction
#' already resolves to `des_obj$get_design_formula()` (default `~ .`). When
#' `formulas` is non-`NULL` (already normalized to a list of `formula`
#' objects by `run_all_inference_normalize_formulas()`): classes for which
#' `inference_class_accepts_model_formula()` is `TRUE` get one formula-slot
#' per formula in `formulas`; classes for which it is `FALSE` still get
#' exactly one formula-slot (`model_formula = NULL`, ignoring `formulas`).
#'
#' \strong{Method dimension}: for each formula-slot, one task per method
#' sentinel in `run_all_inference_class_applicable_methods(nm, methods)` --
#' i.e. only sentinels the class has *any* CI or p-value capability for
#' among the requested `methods`. A class with zero applicable methods
#' among `methods` still gets exactly one task with `method = NA_character_`
#' (mirrors the pre-`methods` "no capability -> NA" row, rather than
#' silently dropping the class from the table).
#'
#' \strong{Type dimension}: for each applicable method sentinel
#' that is one of `EDI_INFERENCE_SUITE_TYPED_SENTINELS` (`"bootstrap"`/
#' `"bayes_boot"`/`"rand_bootstrap"`), one task per `type` value in
#' `run_all_inference_class_typed_task_types(nm, des_obj, params, m,
#' type_requests[[m]])` -- i.e. every `type` this class actually supports
#' (on the CI side, the pval side, or both), intersected with
#' `type_requests[[m]]` if the caller asked for a specific subset. A typed
#' sentinel with zero resulting types (no capability, probe failed, or the
#' caller's requested types don't intersect what this class supports) still
#' gets exactly one task with `type = NA_character_` (same "no task
#' silently dropped" rule the method dimension already follows). Non-typed
#' sentinels always get exactly one task, `type = NA_character_`.
#'
#' Each task's `result_name` is the plain class name (optionally
#' `"<class>[<deparsed formula>]"` if more than one formula-slot applies)
#' when the class contributes exactly one task per formula-slot, or that
#' same base with `"{<method>}"` (or `"{<method>:<type>}"` for a typed
#' sentinel with more than one resulting type) appended when more than one
#' method/type combination is applicable for that class, so
#' `results`/the wide view row identifiers stay unique.
#'
#' @param cls_names Character vector of class names to build tasks for.
#' @param formulas `NULL`, or a list of `formula` objects (see
#'   `run_all_inference_normalize_formulas()`).
#' @param methods Character vector of method sentinels (subset of
#'   `EDI_INFERENCE_SUITE_METHOD_SENTINELS`) to fan out over.
#' @param des_obj The `Design` object being fit against -- only used to
#'   probe typed sentinels' valid `type` values (see
#'   `run_all_inference_probe_supported_types()`'s docs on why this is a
#'   deliberate, narrow exception to "discovery never constructs").
#'   `NULL` is fine when no requested `methods` are typed sentinels (no
#'   probing needed).
#' @param inference_params Named list, class name -> constructor params
#'   (`InferenceSuite$new()`'s own `inference_params`), used for the same
#'   typed-sentinel probe construction.
#' @param type_requests Named list, sentinel -> character vector of
#'   requested `type` values or `NULL` for "every valid type" (see
#'   `run_all_inference_normalize_methods()`).
#' @param exclude_comprehensive_slow_paths If `TRUE`, remove tasks declared in
#'   [EDI_COMPREHENSIVE_SLOW_PATHS].
#' @param response_type Response type used to match exact-operation rules.
#' @param procedures `NULL`, or the spec requests of
#'   `run_all_inference_normalize_procedures()`: one task per
#'   applicable request, with its spec, instead of the `methods` fan-out.
#' @return A list of `list(cls_name, model_formula, method, type, result_name,
#'   procedure)`; `procedure` is the task's spec, or `NULL` for the sentinel's
#'   own spec (`run_all_inference_task_spec()`).
#'
#' @keywords internal
#' @noRd
run_all_inference_build_tasks = function(cls_names, formulas, methods, des_obj = NULL, inference_params = list(), type_requests = list(), basic_bootstrap = FALSE, exclude_comprehensive_slow_paths = FALSE, response_type = NULL, compute_conf_intervals = TRUE, procedures = NULL,
		quantities_for = NULL) {
	# DECISION-v1.1.0-TODO-299aa (b): the quantities each request runs. `quantities_for(request)` (from
	# run_all_inference_normalize_quantities()) returns them; without it, every quantity, CI only when
	# `compute_conf_intervals`.
	if (is.null(quantities_for)) {
		all_quantities = if (isTRUE(compute_conf_intervals)) EDI_INFERENCE_SUITE_QUANTITIES else setdiff(EDI_INFERENCE_SUITE_QUANTITIES, "ci")
		quantities_for = function(request) all_quantities
	}
	# v1.0.7-TODO-131: no default-set task for a side that is turned off. Without the CI quantity only
	# the p-value side runs, so a kind (or a typed kind's type) that only has a CI here gets no row.
	sides_for = function(kind) intersect(c("ci", "pval"), quantities_for(kind))
	tasks = list()
	for (nm in cls_names) {
		formula_slots = if (is.null(formulas)) {
			list(list(model_formula = NULL, formula_tag = NULL))
		} else if (inference_class_accepts_model_formula(nm)) {
			lapply(formulas, function(f) list(model_formula = f, formula_tag = deparse1(f)))
		} else {
			list(list(model_formula = NULL, formula_tag = NULL))
		}
		applicable_methods = run_all_inference_class_applicable_methods(nm, methods, des_obj, inference_params[[nm]] %||% list())
		if (is.null(procedures)) {
			caps_nm = get_effective_capabilities(nm, des_obj)
			applicable_methods = Filter(function(m) {
				sides = sides_for(m)
				if ("ci" %in% sides) return(TRUE)
				if (!("pval" %in% sides)) return(TRUE)
				entry = Find(function(e) identical(e$label, m), EDI_INFERENCE_SUITE_PVAL_METHOD_PRIORITY)
				!is.null(entry) && entry$capability %in% caps_nm
			}, applicable_methods)
		}
		method_type_slots = list()
		# v1.1.0-TODO-299: spec requests (`run_all_inference(procedures = )`)
		# have their sentinel and type fixed by the spec: no type fan-out. A
		# typed request whose type this class has on no running side gets no row.
		# DECISION-v1.1.0-TODO-299y: every class gets a row set for every explicit request; a request the
		# class does not offer here is recorded as refused (`refusal` is the planning-time reason, used
		# when the call-time checks find none), not dropped.
		if (!is.null(procedures)) {
			for (rq in procedures) {
				refusal = if (rq$method %in% applicable_methods) NULL else run_all_inference_planning_refusal_reason(nm, rq$method, des_obj)
				method_type_slots[[length(method_type_slots) + 1L]] = list(method = rq$method, type = rq$type, procedure = rq$procedure,
					request = rq$request, refusal = refusal)
			}
			applicable_methods = character()
		}
		for (m in applicable_methods) {
			if (m %in% EDI_INFERENCE_SUITE_TYPED_SENTINELS) {
				params_nm = inference_params[[nm]] %||% list()
				sides = sides_for(m)
				if (!length(sides)) sides = c("ci", "pval")
				types = run_all_inference_class_typed_task_types(nm, des_obj, params_nm, m, type_requests[[m]], basic_only = basic_bootstrap, sides = sides)
				if (length(types) == 0L) {
					# v1.0.7-TODO-131: none of the requested types (or, with CIs
					# off, none of the p-value types) applies to this class: no
					# row. Only an unrestricted request whose probe found no type
					# on either side keeps the one `type = NA` row, so a class
					# that cannot even be constructed still reports its error.
					all_types = run_all_inference_class_typed_task_types(nm, des_obj, params_nm, m, NULL)
					if (!is.null(type_requests[[m]]) || length(all_types) > 0L) next
					method_type_slots[[length(method_type_slots) + 1L]] = list(method = m, type = NA_character_)
				} else {
					for (ty in types) {
						method_type_slots[[length(method_type_slots) + 1L]] = list(method = m, type = ty)
					}
				}
			} else {
				method_type_slots[[length(method_type_slots) + 1L]] = list(method = m, type = NA_character_)
			}
		}
		if (length(method_type_slots) == 0L) method_type_slots = list(list(method = NA_character_, type = NA_character_))
		for (fs in formula_slots) {
			for (mt in method_type_slots) {
				# DECISION-v1.1.0-TODO-299y: every task carries its request name (the default set names a
				# request by its procedure kind, and type); the task id "<class>[<formula>]{<request>}"
				# keys the task's seed and its combined-evidence weight.
				request = mt$request %||% if (is.na(mt$method)) NA_character_ else run_all_inference_default_request_name(mt$method, mt$type)
				result_name = if (is.null(fs$formula_tag)) nm else sprintf("%s[%s]", nm, fs$formula_tag)
				if (!is.na(request)) result_name = sprintf("%s{%s}", result_name, request)
				tasks[[length(tasks) + 1L]] = list(
					cls_name = nm, model_formula = fs$model_formula,
					method = mt$method, type = mt$type, request = request, result_name = result_name,
					procedure = mt$procedure, refusal = mt$refusal,
					quantities = run_all_inference_task_quantities(request, quantities = quantities_for(request))
				)
			}
		}
	}
	if (isTRUE(exclude_comprehensive_slow_paths)) {
		if (is.null(response_type) && !is.null(des_obj)) response_type = des_obj$get_response_type()
		if (length(response_type) != 1L || is.na(response_type) || !nzchar(response_type)) {
			stop("`response_type` is required when excluding comprehensive slow paths.", call. = FALSE)
		}
		tasks = Filter(function(task) {
			!run_all_inference_task_is_comprehensive_slow_path(task, response_type)
		}, tasks)
	}
	tasks
}

# Default `B` of a class's parametric-bootstrap likelihood-ratio CI
# (`edi_param_bootstrap(statistic = "lik_ratio")`, v1.0.6-TODO-151): the spec's
# `B = "auto"` resolved by the verb's own rule (`edi_resolve_spec()`) on a
# throwaway instance (v1.1.0-TODO-299; it was the 1.0.x method's formal
# default). 199 (the plan's parametric-bootstrap default, and every 1.0.x
# class's) when no instance can be built.
#
#' @keywords internal
#' @noRd
run_all_inference_param_boot_ci_default_B = function(cls_name, des_obj = NULL) {
	B = tryCatch({
		inf_obj = get(cls_name, envir = asNamespace("EDI"))$new(des_obj)
		edi_resolve_spec(inf_obj, edi_param_bootstrap(statistic = "lik_ratio"), "ci")$args$B
	}, error = function(e) NULL)
	if (is.numeric(B) && length(B) == 1L && is.finite(B)) as.numeric(B) else 199
}

# Error before any fitting when `run_all_inference()` would run the
# parametric-bootstrap LR CI (sentinel `"param_boot"`, CIs on) at a `B` (the
# spec's own `B`, else the run's `B`, else the class default) too small for
# `alpha` (v1.0.6-TODO-151): that CI can never reject when
# `2 / (B + 1) > alpha`, i.e. needs `B >= 2 / alpha - 1`.
#
#' @keywords internal
#' @noRd
run_all_inference_check_param_boot_ci_B = function(tasks, alpha, compute_conf_intervals, B = NULL, des_obj = NULL) {
	if (!isTRUE(compute_conf_intervals)) return(invisible(NULL))
	pb = Filter(function(t) identical(t$method, "param_boot") && is.null(t$refusal) && (is.null(t$quantities) || "ci" %in% t$quantities), tasks)
	if (!length(pb)) return(invisible(NULL))
	min_B = edi_lik_ratio_bootstrap_ci_min_B(alpha)
	defaults = list()
	B_eff = vapply(pb, function(t) {
		own = t$procedure$args$B
		if (is.numeric(own)) return(as.numeric(own))
		if (!is.null(B)) return(as.numeric(B))
		if (is.null(defaults[[t$cls_name]])) defaults[[t$cls_name]] <<- run_all_inference_param_boot_ci_default_B(t$cls_name, des_obj)
		defaults[[t$cls_name]]
	}, numeric(1L))
	cls = vapply(pb, `[[`, character(1L), "cls_name")
	bad = unique(cls[B_eff < min_B])
	if (!length(bad)) return(invisible(NULL))
	user_B = !is.null(B)
	stop(sprintf(paste0(
		"InferenceSuite$run_all_inference: B must be at least %d for alpha = %s (parametric-bootstrap ",
		"likelihood-ratio CI, method \"param_boot\": smallest attainable p-value is 2/(B+1)); %s for %s. ",
		"Pass B >= %d to run_all_inference() (or in the spec, edi_param_bootstrap(B = )), leave it out of ",
		"`procedures`, or leave \"ci\" out of `quantities` for it."),
		min_B, format(alpha),
		if (user_B) paste0("got B = ", paste(unique(format(B_eff[B_eff < min_B])), collapse = "/")) else
			paste0("the method default is B = ", paste(unique(format(B_eff[B_eff < min_B])), collapse = "/")),
		paste(bad, collapse = ", "), min_B), call. = FALSE)
}

#' Smallest `B` every bootstrap method in the suite accepts: each one's
#' `min_number_usable_samples` defaults to 5 and the methods reject
#' `B < min_number_usable_samples`.
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_MIN_USABLE_B = 5L

# Error before any fitting when the user's `B` is below
# `EDI_INFERENCE_SUITE_MIN_USABLE_B` and a task will pass it to a bootstrap
# procedure (`"bootstrap"`, `"bayes_boot"`, `"param_boot"`,
# `"param_boot_direct"`), instead of letting every such row fail on its own
# (v1.0.6-TODO-160).
#
#' @keywords internal
#' @noRd
run_all_inference_check_min_usable_B = function(tasks, B = NULL) {
	if (is.null(B) || as.integer(B) >= EDI_INFERENCE_SUITE_MIN_USABLE_B) return(invisible(NULL))
	b_methods = names(Filter(function(s) identical(s$count, "B"), EDI_INFERENCE_SUITE_RESAMPLE_COUNT_ARGS))
	# A request planned as refused never runs its procedure, so its B does not matter.
	used = unique(vapply(Filter(function(t) is.null(t$refusal), tasks), function(t) as.character(t$method %||% NA_character_), character(1L)))
	used = used[!is.na(used) & used %in% b_methods]
	if (!length(used)) return(invisible(NULL))
	stop(sprintf(paste0(
		"InferenceSuite$run_all_inference: B must be at least %d (the bootstrap methods' ",
		"min_number_usable_samples); got B = %d for method(s) %s. Pass a larger B or leave ",
		"those procedures out of `procedures`."),
		EDI_INFERENCE_SUITE_MIN_USABLE_B, as.integer(B), paste0("\"", used, "\"", collapse = ", ")), call. = FALSE)
}

#' built as recommended while the ruling is
#' pending: `TRUE` gives each request (class, formula, request) one seed,
#' shared by its CI and p-value calls and by every `estimate_type` /
#' `estimand` value; `FALSE` seeds each value's task on its own.
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_SEED_PER_REQUEST = TRUE

#' Per-task RNG seeds for `run_all_inference()`. One master
#' integer is drawn from the caller's RNG stream; each task's seed is that
#' master plus a hash of the task's `result_name`, so a task's draws depend
#' only on the caller's seed and on which task it is -- not on how many draws
#' earlier tasks consumed, on task order, on the number of workers, or on
#' which forked child runs it (an `mcparallel()` child otherwise reseeds
#' itself from the clock and PID).
#' @keywords internal
#' @noRd
run_all_inference_task_seeds = function(result_names) {
	if (!length(result_names)) return(integer())
	master = sample.int(.Machine$integer.max, 1L)
	m = 2147483646
	vapply(result_names, function(nm) {
		h = 0
		for (b in as.integer(charToRaw(enc2utf8(nm)))) h = (h * 31 + b) %% m
		as.integer((master + h) %% m) + 1L
	}, integer(1L), USE.NAMES = FALSE)
}

#' Run one suite task (`fn()`) with the global RNG set from `seed`, then
#' restore the caller's `.Random.seed`. The task also gets an
#' empty design-level randomization-permutation cache and no stored
#' `seed = "auto"` session seed, and the design's own are put back afterwards: unseeded randomization draws are cached on the
#' design and shared by every inference object built on it, so otherwise the
#' first randomization task in a run (or an earlier run, or a direct call) fixed
#' the permutations every later task used, whatever its seed -- and forked
#' tasks, whose cache dies with the child, drew their own instead.
#' @keywords internal
#' @noRd
run_all_inference_with_task_seed = function(seed, fn, des_obj = NULL) {
	if (is.null(seed)) return(fn())
	genv = globalenv()
	had_seed = exists(".Random.seed", envir = genv, inherits = FALSE)
	if (had_seed) old_seed = get(".Random.seed", envir = genv, inherits = FALSE)
	on.exit(
		if (had_seed) assign(".Random.seed", old_seed, envir = genv) else if (exists(".Random.seed", envir = genv, inherits = FALSE)) rm(".Random.seed", envir = genv),
		add = TRUE
	)
	des_priv = tryCatch(des_obj$.__enclos_env__$private, error = function(e) NULL)
	if (is.environment(des_priv) && exists("permutations_cache", envir = des_priv, inherits = FALSE)) {
		saved_cache = des_priv$permutations_cache
		des_priv$permutations_cache = list()
		on.exit(des_priv$permutations_cache <- saved_cache, add = TRUE)
	}
	# DECISION-v1.1.0-TODO-328: an unseeded design stores the seed = "auto" session draw (shared by its
	# Inference objects); each task draws its own from its task seed instead, so the first task does not fix
	# every later task's seed. The design's own stored draw is put back afterwards.
	if (is.environment(des_priv) && exists("unified_session_seed", envir = des_priv, inherits = FALSE)) {
		saved_session_seed = des_priv$unified_session_seed
		des_priv$unified_session_seed = NULL
		on.exit(des_priv$unified_session_seed <- saved_session_seed, add = TRUE)
	}
	set.seed(seed)
	fn()
}

# Bounded-concurrency, PID-trackable fork dispatcher for
# `InferenceSuite$run_all_inference(num_cores > 1)`
# (`parallel_fork_cluster_test_safety.md`'s TODO-5).
#
#'
#' @details
#' Deliberately does **not** use `make_configured_fork_cluster()` +
#' `parallel::clusterApply()` (the pattern every other fork-cluster user in
#' this package follows, and the one this function replaces just for this
#' call site). That pattern requires exactly what a real deadlock breaks: a
#' single blocking `clusterApply()` call that only returns once *every*
#' worker has finished, and an `on.exit(stopCluster(cl))` cleanup that itself
#' talks to the workers over the cluster's socket/pipe protocol -- so a
#' single hung worker blocks the whole call AND makes the cleanup that's
#' supposed to save you hang too (the exact 2026-08-21 CI incident this plan
#' exists to fix; see this file's `run_all_inference()` for the still-used
#' `clusterApply()` path retained for the un-timed-out common case... no --
#' see note below, this function is now the *only* fork path).
#'
#' Instead, each task is forked as its own independent, one-shot child via
#' `parallel::mcparallel()` (the same underlying `fork()` primitive
#' `makeForkCluster()` uses, but with no persistent cluster/socket layer on
#' top -- each child is a normal OS process with a real, individually
#' trackable PID). A small scheduling loop keeps at most `num_cores` children
#' alive at once, polling non-blockingly (`parallel::mccollect(wait = FALSE,
#' timeout = ...)`) for completions. A task whose child has been running
#' longer than `max_secs_per_class` is force-killed by PID
#' (`tools::pskill(pid, tools::SIGKILL)`) -- a raw OS signal delivered by the
#' kernel, which needs no cooperation or response from the (possibly
#' deadlocked) child, unlike `stopCluster()`'s protocol handshake. Because
#' there is no shared cluster object, killing one task's child has **no
#' effect on any other task**: no cluster to "poison," nothing to recreate,
#' concurrently-running or not-yet-dispatched tasks are entirely unaffected
#' and simply continue/start on their own independent children. The one
#' resource a forced kill can leak is that specific child's own open
#' handles/partially-written memory (all copy-on-write, private to that one
#' process) -- which the OS reclaims in full the instant the killed process
#' exits, exactly like any other killed process; there is nothing shared
#' with the parent or siblings to clean up.
#'
#' Each child sets the same single-thread env vars/options
#' `make_configured_fork_cluster()`'s `clusterCall()` sets on persistent
#' cluster workers (`OMP_NUM_THREADS` etc., `data.table`/`fixest` thread
#' caps) -- but does so *inside the forked child only* (`Sys.setenv()` after
#' `fork()`, before the real work starts), never mutating the parent's own
#' environment, so this needs no `clusterCall()`-style round trip at all.
#'
#' @param tasks List of task specs (see `run_all_inference_build_tasks()`).
#' @param worker_fn Function of one task, returning one result-row `list()`
#'   (same contract as the `worker_fn` closures built inline in
#'   `run_all_inference()`).
#' @param num_cores Max concurrent forked children.
#' @param max_secs_per_class Per-task wall-clock budget in seconds before a
#'   still-running child is force-killed and replaced with a timeout row.
#'   \code{NULL} disables the kill (children can still run indefinitely, same
#'   as the old `clusterApply()` path's behavior when unset) -- included as
#'   an explicit, deliberate opt-out, not an oversight: some users may prefer
#'   an unbounded run over a wrong-for-their-workload arbitrary timeout.
#' @param design_family,response_type Passed straight through into any
#'   timeout row's fields.
#' @param compute_conf_intervals Whether the tasks have a CI call (a timeout
#'   task's rows list every call it would have made).
#' @return A list of task row lists (`run_all_inference_task_rows()` shape),
#'   same length/order/names as `tasks`.
#' @keywords internal
#' @noRd
run_all_inference_fork_dispatch = function(tasks, worker_fn, num_cores, max_secs_per_class, design_family, response_type, compute_conf_intervals = TRUE) {
	n_total = length(tasks)
	# results/jobs are updated by the drain_finished()/kill_timed_out() helpers
	# below, so they live in this call's own environment object
	state = new.env(parent = emptyenv())
	state$results = vector("list", n_total)
	names(state$results) = vapply(tasks, `[[`, character(1L), "result_name")

	configured_worker_fn = function(task) {
		# Runs inside the forked child only -- see @details above.
		Sys.setenv(
			OMP_NUM_THREADS        = 1L,
			MKL_NUM_THREADS        = 1L,
			OPENBLAS_NUM_THREADS   = 1L,
			GOTO_NUM_THREADS       = 1L,
			VECLIB_MAXIMUM_THREADS = 1L,
			NUMEXPR_NUM_THREADS    = 1L
		)
		old_options = options(mc.cores = 1L)
		on.exit(options(old_options), add = TRUE)
		# v1.0.7-TODO-130: a child forked after set_num_cores(k) inherits the parent's
		# socket cluster / mirai state. Using it from the child broke the parent's workers
		# ("ignoring SIGPIPE signal"). Forget the handles in the child only (never stop
		# them: their sockets belong to the parent) and run the task serially.
		edi_env$global_fork_cluster = NULL
		edi_env$global_mirai_num_cores = NULL
		edi_env$num_cores_override = 1L
		if (requireNamespace("data.table", quietly = TRUE)) data.table::setDTthreads(1L)
		if (requireNamespace("fixest", quietly = TRUE)) suppressWarnings(try(fixest::setFixest_nthreads(1L), silent = TRUE))
		worker_fn(task)
	}

	pending = seq_len(n_total)
	# Each live entry: list(job = <mcparallel job>, start = <POSIXct>, idx = <task index>).
	state$jobs = list()
	poll_secs = 0.2

	drain_finished = function() {
		if (length(state$jobs) == 0L) return(invisible(NULL))
		job_objs = lapply(state$jobs, `[[`, "job")
		done = tryCatch(
			parallel::mccollect(job_objs, wait = FALSE, timeout = poll_secs),
			error = function(e) NULL
		)
		if (is.null(done) || length(done) == 0L) return(invisible(NULL))
		finished_pids = names(done)
		drained_pids = character()
		for (pid in finished_pids) {
			slot = which(vapply(state$jobs, function(j) identical(as.character(j$job$pid), pid), logical(1L)))
			if (length(slot) != 1L) next
			idx = state$jobs[[slot]]$idx
			val = done[[pid]]
			# mccollect() wraps a child-side error/condition as a "try-error"-like
			# object rather than propagating it -- normalize to a proper error row
			# instead of letting a malformed value corrupt the long table's rbind.
			state$results[[idx]] = if (is.list(val) && !is.null(val$status) && !is.null(val$quantity)) {
				val
			} else {
				rows = run_all_inference_fork_timeout_row(tasks[[idx]]$cls_name, design_family, response_type, NA,
					tasks[[idx]]$request %||% NA_character_, compute_conf_intervals, quantities = tasks[[idx]]$quantities)
				rows$status[] = "error"
				rows$reason[] = "worker_failed"
				rows$message[] = "fork worker returned an unrecognized/malformed value (possible child-side crash rather than an R-level error)"
				rows$secs[] = NA_real_
				rows
			}
			drained_pids = c(drained_pids, names(state$jobs)[slot])
		}
		for (pid in drained_pids) state$jobs[[pid]] = NULL
		invisible(NULL)
	}

	kill_timed_out = function() {
		if (length(state$jobs) == 0L || is.null(max_secs_per_class)) return(invisible(NULL))
		now = Sys.time()
		timed_out_pids = character()
		for (pid_chr in names(state$jobs)) {
			j = state$jobs[[pid_chr]]
			if (as.numeric(difftime(now, j$start, units = "secs")) <= max_secs_per_class) next
			# Raw OS signal by PID -- needs no cooperation from the (possibly
			# deadlocked) child, unlike stopCluster()'s protocol handshake.
			try(tools::pskill(j$job$pid, tools::SIGKILL), silent = TRUE)
			# Reap the now-dead child so it doesn't linger as a zombie; short
			# timeout since SIGKILL is immediate once delivered.
			try(parallel::mccollect(j$job, wait = TRUE, timeout = 5), silent = TRUE)
			idx = j$idx
			state$results[[idx]] = run_all_inference_fork_timeout_row(
				tasks[[idx]]$cls_name, design_family, response_type, max_secs_per_class,
				tasks[[idx]]$request %||% NA_character_, compute_conf_intervals, quantities = tasks[[idx]]$quantities
			)
			timed_out_pids = c(timed_out_pids, pid_chr)
		}
		for (pid_chr in timed_out_pids) state$jobs[[pid_chr]] = NULL
		invisible(NULL)
	}

	while (length(pending) > 0L || length(state$jobs) > 0L) {
		while (length(pending) > 0L && length(state$jobs) < num_cores) {
			i = pending[1L]
			pending = pending[-1L]
			task_i = tasks[[i]]
			job = parallel::mcparallel(configured_worker_fn(task_i), silent = TRUE)
			state$jobs[[as.character(job$pid)]] = list(job = job, start = Sys.time(), idx = i)
		}
		if (length(state$jobs) == 0L) break
		drain_finished()
		kill_timed_out()
	}
	state$results
}

# ---- Long result rows (DECISION-v1.1.0-TODO-299y) ------------------------------------------------
# run_all_inference() stores ONE ROW PER CALL: class x estimand x estimate type x quantity x request. A task
# (one class, formula and request) makes up to four calls, in this order: compute_estimate(), the Wald
# compute_se(), compute_pval() and (CIs on) compute_ci(). A task with no applicable request makes only
# the first two (`request = NA`). Each row says how its call ended (`status`: ok / refused / nonest /
# error / timeout). The wide view (one row per task) is an accessor, run_all_inference_wide().

#' The long results' columns, in order. `result` is a list column of `edi_result` (dropped on CSV / JSON
#' export); `regime`, `n_eff`, the `measured_*` columns, `weight` and `combined_evidence_exclusion` are filled on
#' estimate rows only. `cov_model` (the task's
#' covariate formula) and `tau` (the quantile a quantile-regression class targets) identify the task
#' alongside the ruling's columns.
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_LONG_COLUMNS = c(
	"inference_class", "response_type", "design_family", "likelihood_tier", "cov_model", "estimand", "tau",
	"estimate_type", "request", "quantity", "procedure", "family", "alternative", "delta", "alpha", "value", "lower",
	"upper", "status", "reason", "message", "warnings", "secs", "result", "regime", "n_eff",
	EDI_INFERENCE_SUITE_MEASURED_COLUMNS, "combined_evidence_exclusion", "weight"
)

#' Per-call status values of the long results.
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_CALL_STATUSES = c("ok", "refused", "nonest", "error", "timeout")

#' Error classes the suite records as a refusal (`status = "refused"`) rather than an error: the verbs'
#' and the classes' classed refusals (an unsupported procedure, estimand or estimate type).
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_REFUSAL_CLASSES = c("edi_unsupported_procedure", "edi_estimand_not_supported",
	"edi_estimate_type_not_supported", "edi_estimate_type_procedure_unsupported")

#' The quantities one task computes, in row order.
#' @keywords internal
#' @noRd
run_all_inference_task_quantities = function(request, compute_conf_intervals = TRUE, quantities = NULL) {
	if (is.null(quantities)) quantities = if (isTRUE(compute_conf_intervals)) EDI_INFERENCE_SUITE_QUANTITIES else setdiff(EDI_INFERENCE_SUITE_QUANTITIES, "ci")
	# The estimate row is always made: it carries the task's regime, n_eff and weight.
	quantities = intersect(EDI_INFERENCE_SUITE_QUANTITIES, union("estimate", quantities))
	if (is.na(request)) intersect(quantities, c("estimate", "se")) else quantities
}

#' The quantities of `run_all_inference()` / `SimulationFramework`, in row order.
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_QUANTITIES = c("estimate", "se", "pval", "ci")

#' Normalizes `run_all_inference(quantities = )` into a function of the
#' request name giving the quantities that request runs. `NULL`: every quantity for every request. A character
#' vector (a subset of `EDI_INFERENCE_SUITE_QUANTITIES`): those quantities for every request. A list named by
#' request (`list(rand = "pval")`): those quantities for the requests it names, every quantity for the others.
#' `"estimate"` is always run (added if missing). Errors (`edi_invalid_argument`) on anything else.
#' @keywords internal
#' @noRd
run_all_inference_normalize_quantities = function(quantities, where = "InferenceSuite$run_all_inference()") {
	check = function(v, what) {
		if (!is.character(v) || !length(v) || anyNA(v) || !all(v %in% EDI_INFERENCE_SUITE_QUANTITIES) || anyDuplicated(v)) {
			edi_stop_invalid_argument(where, what, v, EDI_INFERENCE_SUITE_QUANTITIES)
		}
		intersect(EDI_INFERENCE_SUITE_QUANTITIES, union("estimate", v))
	}
	if (is.null(quantities)) return(function(request) EDI_INFERENCE_SUITE_QUANTITIES)
	if (is.character(quantities)) {
		v = check(quantities, "quantities")
		return(function(request) v)
	}
	if (!is.list(quantities) || !length(quantities) || is.null(names(quantities)) || any(!nzchar(names(quantities))) || anyDuplicated(names(quantities))) {
		edi_stop_invalid_argument(where, "quantities", quantities, c("NULL", "a character vector of quantities", "a list of quantities named by request"))
	}
	per = lapply(stats::setNames(names(quantities), names(quantities)), function(nm) check(quantities[[nm]], sprintf("quantities$%s", nm)))
	f = function(request) if (!is.na(request) && request %in% names(per)) per[[request]] else EDI_INFERENCE_SUITE_QUANTITIES
	attr(f, "named") = names(per)
	f
}

#' The long rows of one task, as a list of columns (one element per quantity): the task-level fields from
#' `base`, every per-call field `NA` except `status` / `reason` / `message`.
#' @keywords internal
#' @noRd
run_all_inference_task_rows = function(base, quantities, status = NA_character_, reason = NA_character_, message = NA_character_) {
	n = length(quantities)
	one = function(x, na) rep(if (length(x) == 1L) x else na, n)
	list(
		inference_class = one(base$inference_class, NA_character_), response_type = one(base$response_type, NA_character_),
		design_family = one(base$design_family, NA_character_), likelihood_tier = one(base$likelihood_tier, NA_character_),
		cov_model = one(base$cov_model, NA_character_), estimand = one(base$estimand, NA_character_),
		tau = one(as.numeric(base$tau), NA_real_), estimate_type = one(base$estimate_type, NA_character_),
		request = one(base$request, NA_character_), quantity = as.character(quantities),
		procedure = rep(NA_character_, n), family = rep(NA_character_, n), alternative = rep(NA_character_, n),
		delta = rep(NA_real_, n), alpha = rep(NA_real_, n), value = rep(NA_real_, n), lower = rep(NA_real_, n),
		upper = rep(NA_real_, n), status = rep(status, n), reason = rep(reason, n), message = rep(message, n),
		warnings = rep(NA_character_, n), secs = rep(NA_real_, n), result = vector("list", n),
		regime = rep(NA_character_, n), n_eff = rep(NA_character_, n),
		measured_n = rep(NA_real_, n), measured_formula = rep(NA_character_, n), measured_size = rep(NA_real_, n), measured_size_lower = rep(NA_real_, n),
		measured_size_upper = rep(NA_real_, n), measured_coverage = rep(NA_real_, n),
		measured_coverage_lower = rep(NA_real_, n), measured_coverage_upper = rep(NA_real_, n),
		measured_campaign = rep(NA_character_, n), weight = rep(NA_real_, n),
		combined_evidence_exclusion = rep(NA_character_, n)
	)
}

#' Binds task row lists (`run_all_inference_task_rows()` shape) into the long results `data.frame`; the
#' `result` column stays a list. Zero tasks give the empty table with every column.
#' @keywords internal
#' @noRd
run_all_inference_bind_rows = function(chunks) {
	chunks = Filter(function(ch) is.list(ch) && length(ch$quantity) > 0L, chunks)
	cols = lapply(stats::setNames(EDI_INFERENCE_SUITE_LONG_COLUMNS, EDI_INFERENCE_SUITE_LONG_COLUMNS), function(col) {
		if (identical(col, "result")) return(unlist(lapply(chunks, `[[`, "result"), recursive = FALSE) %||% list())
		v = unlist(lapply(chunks, function(ch) ch[[col]]), use.names = FALSE)
		if (is.null(v)) v = if (col %in% c("tau", "delta", "alpha", "value", "lower", "upper", "secs", "weight",
			setdiff(EDI_INFERENCE_SUITE_MEASURED_COLUMNS, c("measured_formula", "measured_campaign")))) numeric() else character()
		v
	})
	n = length(cols$quantity)
	if (length(cols$result) != n) cols$result = vector("list", n)
	structure(cols, class = "data.frame", row.names = seq_len(n))
}

#' The wide view of one task's rows, as a list (the live table's row).
#' @keywords internal
#' @noRd
run_all_inference_task_wide_row = function(rows) {
	w = run_all_inference_wide(run_all_inference_bind_rows(list(rows)))
	if (!nrow(w)) return(list())
	as.list(w[1L, , drop = FALSE])
}

# DECISION-v1.0.6-TODO-342 (b): the warnings that say a model fit is separated (its likelihood has no finite
# maximum) or sits on a parameter-space boundary. All rows of such a fit stay out of Combined Evidence. A new
# separation / boundary warning class, or a new NA reason of that kind, belongs in these tables. Not listed on purpose:
# the BCa "adjustment on boundary" warning (bootstrap order statistics, not the fit), the perfect-predictor
# warning (the covariate is dropped, so the fit is ordinary), edi_no_zero_inflation_message (no fault), and an exact
# test's infinite conditional MLE (its p-value and interval stay valid).
#' @keywords internal
#' @noRd
EDI_FIT_PROBLEM_WARNING_CLASSES = c(
	edi_logistic_separation_warning = "separation",
	edi_zero_part_separation_warning = "separation",
	edi_hurdle_count_mle_not_finite_warning = "separation",
	edi_coxph_nuisance_diverged_warning = "separation",
	edi_binomial_mle_boundary_warning = "boundary",
	edi_dep_cens_rho_boundary_warning = "boundary"
)

# The same finding reported as the `reason` code of an NA-result warning (edi_procedure_na_warning and subclasses).
#' @keywords internal
#' @noRd
EDI_FIT_PROBLEM_REASONS = c(
	logistic_regression_extreme_coefficients = "separation",
	probit_regression_extreme_coefficients = "separation",
	log_binomial_arm_without_events = "separation",
	modified_poisson_separation = "separation",
	kk_clogit_ivwc_separation = "separation",
	kk_clogit_combined_extreme_treatment_coefficient = "separation",
	joint_likelihood_extreme_treatment_coefficient = "separation",
	kk_weibull_frailty_extreme_treatment_coefficient = "separation",
	kk_glmm_extreme_treatment_coefficient = "separation",
	kk_clmm_extreme_treatment_coefficient = "separation",
	dep_cens_extreme_treatment_coefficient = "separation",
	kk_gee_logistic_separation = "separation",
	count_arm_without_events = "separation",
	count_treatment_effect_separated = "separation",
	hurdle_count_mle_not_finite = "separation",
	hurdle_negbin_count_mle_not_finite = "separation",
	kk_hurdle_count_mle_not_finite = "separation",
	zero_part_separated = "separation",
	zero_part_separated_count_unidentified = "separation",
	ordinal_cumulative_separation = "separation",
	ordinal_kk_gee_separation = "separation",
	ordinal_kk_gee_association_infinite = "separation",
	coxph_extreme_coefficients = "separation",
	coxph_icenreg_extreme_coefficients = "separation",
	coxph_icenreg_nuisance_diverged = "separation",
	kk_rank_regr_onelik_treatment_arm_no_events = "separation",
	kk_weibull_marginal_treatment_arm_no_events = "separation",
	jackknife_full_data_separation = "separation",
	wald_mle_on_parameter_space_boundary = "boundary"
)

#' What a raised warning says about the model fit: `"separation"`, `"boundary"`, or `NA` for any other warning.
#' Read from the condition's class and its `reason` code, never from its text.
#' @keywords internal
#' @noRd
run_all_inference_fit_problem = function(w) {
	known = intersect(class(w), names(EDI_FIT_PROBLEM_WARNING_CLASSES))
	if (length(known)) return(EDI_FIT_PROBLEM_WARNING_CLASSES[[known[[1L]]]])
	reason = if (inherits(w, "edi_procedure_na_warning")) as.character(w$reason)[1L] else NA_character_
	if (reason %in% names(EDI_FIT_PROBLEM_REASONS)) EDI_FIT_PROBLEM_REASONS[[reason]] else NA_character_
}

#' The same finding from the fit diagnostics an inference object recorded: its once-per-object "already warned" flags
#' and the reason codes of its NA results. Catches a fit whose warning an inner call muffled, or whose NA was
#' reported under a generic reason. Returns the distinct problems (`character()` for none).
#' @keywords internal
#' @noRd
run_all_inference_object_fit_problem = function(inf_obj) {
	private = tryCatch(inf_obj$.__enclos_env__$private, error = function(e) NULL)
	cv = private$cached_values
	reasons = as.character(unlist(c(cv$nonestimable_reason, cv$generate_mod_nonestimable_reason, cv$estimate_na_reason,
		cv$wald_na_reason, cv$zero_part_nonestimable_reason, cv$procedure_failure_reason), use.names = FALSE))
	unique(c(
		if (isTRUE(cv$logistic_separation_warned)) "separation",
		if (isTRUE(cv$binomial_mle_boundary_warned) || isTRUE(private$dep_cens_rho_boundary_warned)) "boundary",
		unname(EDI_FIT_PROBLEM_REASONS[intersect(reasons, names(EDI_FIT_PROBLEM_REASONS))])
	))
}

# Model classes that can be separated but have no `mle_nonexistence` entry in EDI_INFERENCE_LIKELIHOOD_PROPERTIES (no
# likelihood of their own): the Poisson GEE, and the two ordinal classes on a cumulative-logit working fit.
EDI_SEPARABLE_CLASSES_WITHOUT_LIKELIHOOD_ENTRY = c(
	InferenceCountPoissonKKGEE = "zero_count_arm",
	InferenceOrdinalPartialProportionalOddsRegr = "separation",
	InferenceOrdinalGCompMeanDiff = "separation"
)

#' Separation read from the data, for model fits that stop at a huge coefficient without a warning (adjacent-category,
#' continuation-ratio and partial proportional odds, the stratified and KK Cox models, the KK count models, and any
#' request whose calls need no Wald result). Only for classes whose likelihood has no finite maximum in that
#' configuration, on the stored fit's own predictors; fits nothing. `estimate` is the task's estimate.
#'
#' Count: an arm without events. Survival: the same, or a Cox log hazard ratio beyond the diverged-coefficient
#' threshold. Ordinal: the exact cumulative check. The adjacent-category and continuation-ratio models are separated
#' by the same directions: each needs max(x'd | y = k) <= min(x'd | y = k + 1) for all k, that is one ordering of
#' the categories along d; partial proportional odds contains the proportional odds model.
#' @return `"separation"` or `character()`.
#' @keywords internal
#' @noRd
run_all_inference_data_separation = function(inf_obj, cls_name, estimate = NA_real_) {
	causes = c(infer_inference_likelihood_properties(cls_name)$mle_nonexistence,
		unname(EDI_SEPARABLE_CLASSES_WITHOUT_LIKELIHOOD_ENTRY[intersect(cls_name, names(EDI_SEPARABLE_CLASSES_WITHOUT_LIKELIHOOD_ENTRY))]))
	private = inf_obj$.__enclos_env__$private
	w = as.numeric(private$w)
	separated = switch(as.character(private$des_obj$get_response_type()),
		count = "zero_count_arm" %in% causes && count_arm_without_events(as.numeric(private$y), w),
		survival = "monotone_likelihood" %in% causes && (
			count_arm_without_events(as.numeric(as.numeric(private$dead) == 1 | (length(private$y_R) == length(w) & is.finite(as.numeric(private$y_R %||% NA)))), w) ||
				(identical(EDI_INFERENCE_ESTIMAND_TAGS[[cls_name]], "log_hazard_ratio") && is.finite(estimate) &&
					cox_partial_likelihood_coefficients_extreme(estimate))),
		ordinal = "separation" %in% causes && {
			X = private$cached_mod$X %||% private$cached_values$likelihood_test_context$X
			X = if (is.matrix(X) && nrow(X) == length(w) && all(is.finite(X))) cbind(w, X) else matrix(w, ncol = 1L)
			edi_ordinal_cumulative_data_separated(X, private$y)
		},
		FALSE
	)
	if (isTRUE(separated)) "separation" else character()
}

#' Runs one call, collecting its warnings and messages (muffled, so they never break the live
#' table) and timing it. Returns `list(res, warnings, fit_problem, secs)`; `res` is the condition on error,
#' `fit_problem` the distinct `run_all_inference_fit_problem()` values of its warnings.
#' @keywords internal
#' @noRd
run_all_inference_run_call = function(fn) {
	warns = character()
	fit_problem = character()
	t0 = Sys.time()
	res = withCallingHandlers(tryCatch(fn(), error = function(e) e),
		warning = function(w) {
			warns <<- c(warns, conditionMessage(w))
			fit_problem <<- c(fit_problem, run_all_inference_fit_problem(w))
			invokeRestart("muffleWarning")
		},
		# Some fit paths report through message() (e.g. the randomization CI's "bound is conservative"
		# notes, 2026-08-24): kept with the warnings, not printed over the live table.
		message = function(m) {
			warns <<- c(warns, trimws(conditionMessage(m)))
			invokeRestart("muffleMessage")
		})
	list(res = res, warnings = if (length(warns)) paste(unique(warns), collapse = "; ") else NA_character_,
		fit_problem = unique(fit_problem[!is.na(fit_problem)]), secs = as.numeric(difftime(Sys.time(), t0, units = "secs")))
}

#' `status` / `reason` / `message` of a call that raised `e`: a time limit is a timeout, a classed
#' refusal (`EDI_INFERENCE_SUITE_REFUSAL_CLASSES`, or a class ending in `_refused`) is refused, anything
#' else an error.
#' @keywords internal
#' @noRd
run_all_inference_error_outcome = function(e, max_secs_per_class = NULL) {
	msg = conditionMessage(e)
	if (!is.null(max_secs_per_class) && grepl("time limit", msg, fixed = TRUE)) {
		return(list(status = "timeout", reason = "time_limit", message = sprintf("exceeded max_secs_per_class = %s seconds", max_secs_per_class)))
	}
	cls = class(e)
	if (inherits(e, EDI_INFERENCE_SUITE_REFUSAL_CLASSES) || any(grepl("_refused$", cls))) {
		reason = if (is.character(e$reason) && length(e$reason) == 1L && !is.na(e$reason)) e$reason else cls[[1L]]
		return(list(status = "refused", reason = reason, message = msg))
	}
	list(status = "error", reason = if (cls[[1L]] %in% c("simpleError", "error")) "error" else cls[[1L]], message = msg)
}

#' An `edi_result` ready to store in the `result` column: a lazily computed draw set keeps a reference
#' to its inference object (see `procedure_used()`), which would keep every fitted object of the run
#' alive and travel back from each forked worker; that reference is dropped (`resampled_draws()` then
#' reports no draws for that result). Draws the procedure recorded itself are kept.
#' @keywords internal
#' @noRd
run_all_inference_store_result = function(res) {
	if (inherits(res, "edi_result") && is.environment(attr(res, "edi_draws", exact = TRUE))) attr(res, "edi_draws") = NULL
	res
}

#' The `timeout` rows of a fork-cluster task whose worker process was force-killed
#' because it exceeded `max_secs_per_class` without
#' returning to R's interpreter loop: a genuine OS-level hang, not a slow-but-alive computation (that
#' case is caught, per call, by `run_all_inference_one_class()`'s own `setTimeLimit()`, which still
#' applies inside each forked child). Every call of the task is a `timeout` row; built without
#' constructing the inference object, since the class that hung cannot be trusted to construct again.
#'
#' @keywords internal
#' @noRd
run_all_inference_fork_timeout_row = function(cls_name, design_family, response_type, max_secs_per_class, request = NA_character_,
		compute_conf_intervals = TRUE, cov_model = NA_character_, tau = NA_real_, quantities = NULL) {
	base = list(
		inference_class = cls_name, response_type = response_type, design_family = design_family,
		likelihood_tier = tryCatch(get_inference_class_metadata(cls_name)$likelihood_tier %||% NA_character_, error = function(e) NA_character_),
		cov_model = cov_model, estimand = tryCatch(run_all_inference_estimand(cls_name), error = function(e) NA_character_),
		tau = tau, estimate_type = NA_character_, request = request
	)
	rows = run_all_inference_task_rows(base, run_all_inference_task_quantities(request, compute_conf_intervals, quantities), status = "timeout",
		reason = "worker_killed", message = sprintf(
			"fork-cluster worker exceeded max_secs_per_class = %s seconds and was force-killed (no response from the worker process, not a slow-but-alive R computation)",
			max_secs_per_class))
	rows$secs[1L] = as.numeric(max_secs_per_class)
	rows
}

# Constructs one inference class and runs one task's calls for `InferenceSuite$run_all_inference()`,
# returning the task's long rows (`run_all_inference_task_rows()` shape, DECISION-v1.1.0-TODO-299y). Never
# throws: a construction failure makes every call row `error` (or `timeout`); a call that fails is that
# call's row only (see `inference_suite_inspect.md`'s "Per-Class Failure Isolation" section).
#
# `max_secs_per_class` (`NULL` = no limit) is enforced via `setTimeLimit(elapsed = ...)` over the whole
# task, reset via `on.exit()`; once it fires, the running call and every later one are `timeout` rows.
# Known limitation (inference_suite_inspect.md TODO-12): R checks time limits at R-level interrupt
# points only, so one very slow native call may not be interrupted (the fork dispatcher's kill covers
# that case).
#
#' @keywords internal
#' @noRd
run_all_inference_one_class = function(cls_name, des_obj, params, alpha, design_family, response_type, max_secs_per_class = NULL, method = NA_character_, type = NA_character_, compute_conf_intervals = TRUE, resample_counts = NULL,
		procedure = NULL, seed = NULL, estimate_type = "auto", estimand = "auto", request = NULL, refusal = NULL, quantities = NULL) {
	if (is.null(request)) request = if (is.na(method)) NA_character_ else run_all_inference_default_request_name(method, type)
	class_estimand = run_all_inference_estimand(cls_name, estimand)
	base = list(
		inference_class = cls_name, response_type = response_type, design_family = design_family,
		likelihood_tier = get_inference_class_metadata(cls_name)$likelihood_tier %||% NA_character_,
		cov_model = NA_character_,
		# Registry-level fact, set before fitting so an error / timeout row still says what the class targets.
		estimand = class_estimand,
		# The quantile `tau` a quantile-regression class was constructed with (2026-08-26: "median effect"
		# for the default 0.5), read from the constructor args, so it is known even if construction fails.
		tau = if (!is.null(params$tau)) as.numeric(params$tau) else if (identical(class_estimand, "quantile_regression_effect")) 0.5 else NA_real_,
		estimate_type = if (identical(estimate_type, "auto")) NA_character_ else estimate_type,
		request = request
	)
	quantities = run_all_inference_task_quantities(request, compute_conf_intervals, quantities)
	rows = run_all_inference_task_rows(base, quantities)
	if (!is.null(max_secs_per_class)) {
		setTimeLimit(elapsed = max_secs_per_class, transient = TRUE)
		on.exit(setTimeLimit(elapsed = Inf, transient = TRUE), add = TRUE)
	}
	# Fills row `i` from a run_all_inference_run_call() outcome. `ok_fn(res)` returns the row fields of a
	# returned value; NULL when the value is not usable (non-finite), which makes the row nonest.
	set_row = function(i, call, fields = list()) {
		for (nm in names(fields)) rows[[nm]][i] <<- fields[[nm]]
		rows$warnings[i] <<- call$warnings
		rows$secs[i] <<- call$secs
		note_fit_problem(call$fit_problem)
	}
	# DECISION-v1.0.6-TODO-342 (b): the finding belongs to the fit, so it goes on the task's estimate row whichever call
	# raised it; run_all_inference_spread_fit_problems() then carries it to the fit's other tasks.
	note_fit_problem = function(problem) {
		seen = c(problem, stats::na.omit(rows$combined_evidence_exclusion))
		if (length(seen)) rows$combined_evidence_exclusion[quantities == "estimate"] <<- if ("separation" %in% seen) "separation" else seen[[1L]]
	}
	timed_out = FALSE
	mark_rest_timeout = function() {
		idx = which(is.na(rows$status))
		rows$status[idx] <<- "timeout"
		rows$reason[idx] <<- "time_limit"
		rows$message[idx] <<- sprintf("not run: max_secs_per_class = %s seconds was exceeded earlier in this task", max_secs_per_class)
	}
	t0 = Sys.time()
	built = run_all_inference_run_call(function() {
		cls = get(cls_name, envir = getNamespace("EDI"))
		do.call(cls$new, c(list(des_obj = des_obj), params))
	})
	if (inherits(built$res, "error")) {
		out = run_all_inference_error_outcome(built$res, max_secs_per_class)
		# A class that cannot be built on this design reports the same failure on every call.
		rows$status = rep(out$status, length(quantities))
		rows$reason = rep(out$reason, length(quantities))
		rows$message = rep(out$message, length(quantities))
		rows$warnings[1L] = built$warnings
		rows$secs[1L] = built$secs
		return(rows)
	}
	inf_obj = built$res
	note_fit_problem(built$fit_problem)
	# What formula this instance was constructed with (always set by Inference$initialize()); blank for
	# classes whose registry `adjusts_for_covariates` is FALSE (inference_suite_inspect.md: "formula is
	# blank for classes that don't take a formula").
	if (!isFALSE(get_inference_class_metadata(cls_name)$adjusts_for_covariates)) {
		rows$cov_model[] = tryCatch(deparse1(inf_obj$get_model_formula()), error = function(e) NA_character_)
	}
	# Records a returned value or the condition it raised on row `i`.
	record = function(i, call, value_fields) {
		res = call$res
		note_fit_problem(run_all_inference_object_fit_problem(inf_obj))
		if (inherits(res, "error")) {
			out = run_all_inference_error_outcome(res, max_secs_per_class)
			set_row(i, call, out)
			if (identical(out$status, "timeout")) timed_out <<- TRUE
			return(invisible(NULL))
		}
		used = tryCatch(procedure_used(res), error = function(e) NULL)
		fields = value_fields(res)
		fields$result = list(run_all_inference_store_result(res))
		if (inherits(used, "edi_spec")) {
			fields$procedure = format(used)
			fields$family = used$family
		}
		nonest_reason = attr(res, "nonestimable_reason", exact = TRUE)
		if (isTRUE(fields$.usable)) {
			fields$status = "ok"
		} else {
			fields$status = "nonest"
			# TODO-116: an unsupported or gated procedure can return NA without flagging the fit
			# nonestimable; the recorded reason explains the NA.
			cv = tryCatch(inf_obj$.__enclos_env__$private$cached_values, error = function(e) NULL)
			rs = unique(as.character(c(nonest_reason, cv$unsupported_procedure_reason, unlist(cv$procedure_failure_reason, use.names = FALSE))))
			rs = rs[!is.na(rs) & nzchar(rs)]
			fields$reason = "nonestimable"
			fields$message = if (length(rs)) paste(rs, collapse = "; ") else "the call returned a non-finite value"
		}
		fields$.usable = NULL
		set_row(i, call, fields)
	}
	# A time limit (or any other error) firing between calls ends the task: the calls not yet run take its outcome.
	# Calls run CI before p-value (the 1.0.x order: some iterative fits depend on fit history,
	# v1.1.0-TODO-301, so the order keeps their numbers); rows stay in EDI_INFERENCE_SUITE_QUANTITIES order.
	call_order = match(intersect(c("estimate", "se", "ci", "pval"), quantities), quantities)
	tryCatch(for (i in call_order) {
		if (timed_out) break
		v = quantities[[i]]
		if (identical(v, "estimate")) {
			call = run_all_inference_run_call(function() inf_obj$compute_estimate(estimate_type = estimate_type, estimand = estimand))
			call$secs = as.numeric(difftime(Sys.time(), t0, units = "secs"))
			if (is.na(rows$warnings[i]) && !is.na(built$warnings)) call$warnings = if (is.na(call$warnings)) built$warnings else paste(built$warnings, call$warnings, sep = "; ")
			record(i, call, function(res) {
				val = suppressWarnings(as.numeric(res))
				et = attr(res, "estimate_type", exact = TRUE)
				es = attr(res, "estimand", exact = TRUE) %||% "conditional"
				# The row's estimand: the naming table's tag for (class, the call's resolved estimand)
				# (Phase 4 item R2): the class registry's label for its conditional estimand, else the
				# marginal estimand's.
				if (!is.null(et)) rows$estimate_type[] <<- et
				rows$estimand[] <<- run_all_inference_estimand(cls_name, es)
				list(value = if (length(val) == 1L) val else NA_real_, .usable = length(val) == 1L && is.finite(val))
			})
			if (is.na(request) && identical(rows$status[i], "ok")) rows$message[i] = "no requested procedure applies to this class; estimate only"
		} else if (identical(v, "se")) {
			# The Wald SE; a class without one, or an estimate type with no SE of its own
			# (DECISION-v1.1.0-TODO-5a), records the verb's refusal. DECISION-v1.1.0-TODO-294x: a Wald request
			# (its spec is an edi_wald()) uses its own `se` (edi_unified_se_spec_of(), as get_summary(procedure = )
			# does), so the SE agrees with the request's p-value and interval; every other request keeps
			# compute_se(procedure = edi_wald()), the class's default SE, and so does a request this class does
			# not offer (its p-value and CI rows are refused, so there is nothing for the SE to disagree with).
			se_proc = if (is.null(refusal) && run_all_inference_request_offered(inf_obj, method, type)) {
				run_all_inference_se_row_spec(inf_obj, method, type, resample_counts, procedure, seed)
			} else edi_wald()
			call = run_all_inference_run_call(function() inf_obj$compute_se(procedure = se_proc, estimate_type = estimate_type, estimand = estimand))
			record(i, call, function(res) {
				val = suppressWarnings(as.numeric(res))
				list(value = if (length(val) == 1L) val else NA_real_, .usable = length(val) == 1L && is.finite(val))
			})
		} else {
			ci_side = identical(v, "ci")
			priority = if (ci_side) EDI_INFERENCE_SUITE_CI_METHOD_PRIORITY else EDI_INFERENCE_SUITE_PVAL_METHOD_PRIORITY
			entry = Find(function(e) identical(e$label, method), priority)
			kind_family = EDI_INFERENCE_SUITE_SENTINEL_SPECS[[method]]$family %||% NA_character_
			skip = if (is.null(entry)) {
				sprintf("the %s procedure has no %s", method, if (ci_side) "confidence interval" else "p-value")
			} else run_all_inference_side_skip_reason(inf_obj, entry, method, type, v)
			if (is.null(skip) && !is.null(refusal)) skip = refusal
			if (!is.null(skip)) {
				# v1.0.7-TODO-131: a side this class does not offer here is a refused row saying why.
				rows$status[i] = "refused"
				rows$reason[i] = "not_offered"
				rows$message[i] = skip
				rows$family[i] = if (!is.null(procedure)) procedure$family else kind_family
				next
			}
			spec = run_all_inference_task_spec(inf_obj, method, type, resample_counts, procedure, seed)
			rows$procedure[i] = format(spec)
			rows$family[i] = spec$family
			control = edi_control(show_progress = FALSE)
			call = run_all_inference_run_call(function() if (ci_side) {
				inf_obj$compute_ci(alpha = alpha, procedure = spec, estimate_type = estimate_type, estimand = estimand, control = control)
			} else {
				# The verb's default delta = 0 is "no effect" on every estimand (RR = 1 on ratio scales,
				# DECISION-v1.1.0-TODO-299l), the null the 1.0.x suite reached through each method's default.
				inf_obj$compute_pval(procedure = spec, estimate_type = estimate_type, estimand = estimand, control = control)
			})
			record(i, call, function(res) {
				val = suppressWarnings(as.numeric(res))
				if (ci_side) {
					usable = length(val) == 2L && !anyNA(val) && val[[1L]] <= val[[2L]] &&
						(all(is.finite(val)) || (identical(spec$family, "exact") && val[[1L]] < Inf && val[[2L]] > -Inf))
					list(alpha = as.numeric(attr(res, "alpha", exact = TRUE) %||% alpha),
						lower = if (length(val) == 2L) val[[1L]] else NA_real_, upper = if (length(val) == 2L) val[[2L]] else NA_real_,
						.usable = usable)
				} else {
					list(alternative = as.character(attr(res, "alternative", exact = TRUE) %||% "two.sided"),
						delta = as.numeric(attr(res, "delta", exact = TRUE) %||% 0),
						value = if (length(val) == 1L) val else NA_real_, .usable = length(val) == 1L && is.finite(val))
				}
			})
		}
		if (timed_out) mark_rest_timeout()
	}, error = function(e) {
		out = run_all_inference_error_outcome(e, max_secs_per_class)
		idx = which(is.na(rows$status))
		rows$status[idx] <<- out$status
		rows$reason[idx] <<- out$reason
		rows$message[idx] <<- out$message
	})
	est = rows$value[quantities == "estimate"]
	note_fit_problem(tryCatch(run_all_inference_data_separation(inf_obj, cls_name, est), error = function(e) character()))
	rows
}

#' Formats a duration in seconds as `"Xd Xh Xm Xs"` (only nonzero leading
#' units shown), reusing `simulations_framework.R`'s `.fmt_secs()`
#' convention for `run_all_inference()`'s screen progress bar.
#'
#' @keywords internal
#' @noRd
run_all_inference_fmt_secs = function(secs) {
	secs = max(0, secs)
	d = floor(secs / 86400); secs = secs %% 86400
	h = floor(secs / 3600);  secs = secs %% 3600
	m = floor(secs / 60);    s = round(secs %% 60)
	parts = character()
	if (d > 0) parts = c(parts, paste0(d, "d"))
	if (h > 0) parts = c(parts, paste0(h, "h"))
	if (m > 0) parts = c(parts, paste0(m, "m"))
	parts = c(parts, paste0(s, "s"))
	paste(parts, collapse = " ")
}

#' Formats a completion-time duration for `run_all_inference()`'s final
#' "Status: Completed in ..." screen message: seconds alone under a minute
#' (`"30s"`), minutes-and-seconds at or above a minute (`"1min 30s"`) --
#' deliberately never rolls into hours/days regardless of magnitude (per
#' user request), unlike `run_all_inference_fmt_secs()`'s ETA formatting,
#' which does.
#'
#' @keywords internal
#' @noRd
run_all_inference_fmt_completed_secs = function(secs) {
	secs = max(0L, round(secs))
	if (secs < 60L) return(sprintf("%ds", secs))
	m = secs %/% 60L
	s = secs %% 60L
	sprintf("%dmin %ds", m, s)
}

#' The subset of `run_all_inference_build_display_table()`'s display columns
#' shown during `screen = TRUE` live streaming: everything except `weight`,
#' which cannot be computed per-row (it depends on the full, final
#' `estimand` grouping across every row, not knowable until every class has
#' fit). Column order/labels otherwise match the final pretty-printed table
#' (`print.EDIInferenceSuiteResults()`) exactly, per user request
#' (2026-08-19: "it should look identical to what happens on print()").
#'
#' @keywords internal
#' @noRd
# `"method"` is deliberately not a display column here (never was in
# `print()`'s pretty table either) -- per user request, 2026-08-20:
# "it's not in the print table. Let's drop." `request` (the
# *requested* sentinel, as opposed to `ci_status`/`pval_status`'s
# *actually-used-per-side* outcome) remains a real column for programmatic
# use, just not rendered.
# Deliberately omits `"weight"` (unlike `run_all_inference_build_display_
# table()`'s `display` data.frame, `print()`'s pretty table, which does
# show it) -- per user request, 2026-08-23 ("you can remove weight column
# for live printing"): `weight` is only ever known once every row has fit
# (`run_all_inference_compute_combined_evidence_weights()` runs over the
# whole table), so it can never be more than a blank placeholder cell live
# anyway. Briefly included as a blank column for exact visual parity with
# `print()` (2026-08-22), reverted per this later, more specific request.
EDI_INFERENCE_SUITE_LIVE_TABLE_HEADERS = c(
	"inference class", "cov mod", "estimand", "est", "se",
	"ci_lower", "ci_upper", "pval", "pval method", "ci method (if different)", "status"
)

#' The `compute_conf_intervals = FALSE` variant of
#' `EDI_INFERENCE_SUITE_LIVE_TABLE_HEADERS` (per user request, 2026-08-24):
#' when CI computation is skipped entirely for a run, `ci_lower`/`ci_upper`/`"ci
#' method (if different)"` would only ever be blank, so they're dropped from
#' the header rather than displayed as three permanently-empty columns.
#'
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_LIVE_TABLE_HEADERS_NO_CI = c(
	"inference class", "cov mod", "estimand", "est", "se", "pval", "pval method", "status"
)

#' Fixed per-column character-width caps for the wrapped text table (both
#' the live `screen = TRUE` table and `print()`'s pretty table share these).
#' Per user request, 2026-08-19 ("imagine a row is actually two rows but
#' each cell is wrapped -- the row length is not wrapped"): every column
#' stays present in a single logical row -- unlike the earlier "split half
#' the columns onto line 1, half onto line 2" design (which the user
#' rejected as still "not the format I want") -- and any cell whose text
#' overflows its column's cap word-wraps onto a second physical line
#' (`run_all_inference_wrap_cell_2lines()`), so the row as a whole prints as
#' two aligned physical lines but every column occupies the same x-position
#' on both. Caps chosen to force wrapping for the columns that actually
#' carry long text (`inference class`/`method`/`ci method`/`pval method`)
#' while staying tight for short numeric columns, keeping total row width
#' compact regardless of how long any single value gets.
#'
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_TABLE_COL_WIDTH_CAPS = c(
	`inference class` = 14L, `cov mod` = 7L, estimand = 10L,
	# 9 (was 8; v1.0.7-TODO-133): wide enough for any 3-significant-figure e-notation value
	# with a two-digit exponent, e.g. "-4.22e-06", so those cells line up with the column.
	est = 9L, se = 9L, ci_lower = 9L, ci_upper = 9L,
	# `ci method (if different)` needs at least 14 (its own "(if different)"
	# suffix alone is 14 chars) -- 12 hard-truncated it to "(if differen"
	# (per user report, 2026-08-25).
	pval = 9L, `pval method` = 14L, `ci method (if different)` = 14L, weight = 6L, status = 7L
)

#' Word-wraps `text` to at most 2 lines no wider than `width` characters
#' (by balanced word-count halves, not `strwrap()`; it breaks at word boundaries, not mid-word -- per
#' user request, 2026-08-19: `"inference class"` -> `"inference"` /
#' `"class"`, `"mean diff"` -> `"mean"` / `"diff"`). `NA` displays as the
#' literal string `"NA"` (this file's usual convention). Any content beyond
#' the second line is folded back onto it (space-joined) and hard-truncated
#' to `width` if it still doesn't fit -- a deliberate last resort so a
#' single very long word never breaks the table's fixed column alignment,
#' at the cost of that rare cell's tail being cut off.
#'
#' @return `c(line1, line2)`; `line2` is `""` when everything fit on line 1.
#'
#' @keywords internal
#' @noRd
# Truncates `text` to fit in one physical line of `width` characters,
# ellipsis-marking the cut (`…`) rather than silently dropping the
# overflow -- the single-line counterpart of
# `run_all_inference_wrap_cell_2lines()`'s 2-line wrap, used by
# `run_all_inference_fmt_wrapped_row(single_line = TRUE)`. `NA` displays as
# `"NA"`, matching the 2-line wrapper's convention.
#
#' @keywords internal
#' @noRd
run_all_inference_truncate_1line = function(text, width) {
	text = if (is.na(text)) "NA" else as.character(text)
	if (nchar(text) <= width) return(text)
	# Never cut a number (v1.0.7-TODO-133): an overlong numeric cell overflows its column instead.
	if (run_all_inference_is_numeric_cell(text)) return(text)
	if (width <= 1L) return(strtrim(text, max(width, 0L)))
	paste0(strtrim(text, width - 1L), "\u2026")
}
#' `TRUE` for a cell that is a formatted number (`run_all_inference_sigfig()` output such as
#' `"-4.22e-06"`, `"0.0"`, `"1230000"`). Such cells are never wrapped or truncated
#'.
#'
#' @keywords internal
#' @noRd
run_all_inference_is_numeric_cell = function(text) {
	grepl("^[-+]?([0-9]+\\.?[0-9]*|\\.[0-9]+)([eE][-+]?[0-9]+)?$", text)
}
run_all_inference_wrap_cell_2lines = function(text, width) {
	text = if (is.na(text)) "NA" else as.character(text)
	# Force these two `method_short_label()` outputs onto 2 lines even
	# though they fit within the column cap (per user request, 2026-08-24)
	# -- both are two-word compound method names that happen to be just
	# short enough to stay on one line at the current caps, but read better
	# split onto their own lines, matching the wrapped look every typed
	# sentinel (e.g. `"bayes boot (%ile)"`) already gets. An explicit
	# lookup rather than a narrower column cap: shrinking the cap enough to
	# force-wrap these two would also break the paren-split fitting check
	# for unrelated, longer `"<method> (<type>)"` combinations that
	# currently wrap correctly at the existing cap.
	if (text %in% c("LR Bartlett", "LR \u2248Bartlett")) return(c("LR", sub("^LR ", "", text)))
	# "Kaplan-Meier"/"Kaplan-Meier \u0394" (per user request, 2026-08-24):
	# splits at the hyphen (keeping it on line 1, the usual English
	# line-break convention for a hyphenated compound) rather than the
	# generic word-boundary rules below, which only ever split on spaces
	# and would either leave the whole hyphenated word on one line (it
	# fits within every current column cap) or hard-truncate it.
	if (startsWith(text, "Kaplan-Meier")) return(c("Kaplan-", sub("^Kaplan-", "", text)))
	if (identical(text, "cov mod")) return(c("cov", "mod"))
	# Force these onto 2 lines even though they fit within the column cap
	# (per user request, 2026-08-24), matching the wrapped look every typed
	# sentinel already gets:
	# - a leading pair of back-to-back all-caps acronym words (e.g. "KK
	#   CLMM Cauchit") reads as one glued design/model-family name, not
	#   three independent words -- "KK CLMM" / "Cauchit", not the generic
	#   floor-half split's "KK" / "CLMM Cauchit". Only the exact 3-word case
	#   (acronym pair + one trailing qualifier word, e.g. the CLMM
	#   link-function variants): a 2-word acronym pair alone already reads
	#   fine on one line, and 4+ words fall through to the general
	#   balanced-halves rule below.
	# - any exact 2-word "<Word> Regr" class label (e.g. "Cloglog Regr",
	#   "Cauchit Regr", "Probit Regr", and their siblings "Beta"/"Logist"/
	#   "Quantile"/"Robust"/"Weibull Regr") -- "Regr" alone on its own line
	#   reads better than packed onto one line with its model-family word.
	early_words = strsplit(text, " ", fixed = TRUE)[[1]]
	if (length(early_words) == 3L && grepl("^[A-Z0-9]+$", early_words[[1]]) && grepl("^[A-Z0-9]+$", early_words[[2]])) {
		line1 = paste(early_words[1:2], collapse = " ")
		if (nchar(line1) <= width) {
			line2 = early_words[[3]]
			if (nchar(line2) > width) line2 = substr(line2, 1L, width)
			return(c(line1, line2))
		}
	}
	if (length(early_words) == 2L && identical(early_words[[2]], "Regr")) {
		return(c(early_words[[1]], "Regr"))
	}
	if (nchar(text) <= width) return(c(text, ""))
	# Never wrap a number (v1.0.7-TODO-133): the hard-wrap below turned "-4.22e-06" into
	# "-4.22e-" + "-" / "06". A numeric cell wider than its column stays whole on line 1 and
	# overflows the column instead.
	if (run_all_inference_is_numeric_cell(text)) return(c(text, ""))
	# A `"<method> (<type>)"` cell (`method_with_type_short_label()`'s own
	# output, e.g. `"bayes boot (%ile)"`) splits at its own natural
	# boundary -- method on line 1, `"(type)"` (parens kept -- per user
	# request, 2026-08-24, reversing the initial 2026-08-22 fix's "parens
	# dropped": `"bayes boot (%ile)"` -> `"bayes boot"` / `"(%ile)"`, not
	# `"%ile"` alone) on line 2. The generic word-count-halving below had
	# split it mid-phrase and then hard-truncated the trailing `)` off
	# entirely (`"bayes boot (pctile)"` -> `"bayes"` / `"boot (pctile"`);
	# this is what actually fixed that.
	paren_match = regmatches(text, regexec("^(.*) (\\([^()]*\\))$", text))[[1]]
	if (length(paren_match) == 3L) {
		line1 = paren_match[[2]]
		line2 = paren_match[[3]]
		if (nchar(line1) <= width && nchar(line2) <= width) return(c(line1, line2))
	}
	words = strsplit(text, " ", fixed = TRUE)[[1]]
	if (length(words) < 2L) {
		# One un-splittable "word" longer than the column -- hard-wrap at
		# `width` (rare; only very long single tokens hit this). REGRESSION
		# (fixed 2026-09-22): this used to call strwrap(), which never breaks
		# mid-word, so for a single space-free token it always returned the
		# whole (overflowing) text as one line with line 2 left empty --
		# documented as "hard-wrapping at width" but never actually doing so.
		# Breaks directly at the character boundary instead, with a trailing
		# hyphen marking the break when there's room for one -- the same
		# hyphenated-compound convention this function already uses for
		# "Kaplan-Meier" above.
		break_at = if (width > 1L) width - 1L else width
		line1 = substr(text, 1L, break_at)
		if (width > 1L) line1 = paste0(line1, "-")
		line2 = substr(text, break_at + 1L, break_at + width)
		return(c(line1, line2))
	}
	# Split into two halves by word count (per user request, 2026-08-20:
	# "Mean \u0394 Pooled Var" -> "Mean \u0394" / "Pooled Var", not `strwrap()`'s
	# greedy fill-to-width, which had packed 3 of the 4 words onto line 1
	# and left the 4th stranded alone on line 2) -- same balanced-halves
	# scheme `run_all_inference_format_html_table()`'s `wrap_html()` already
	# uses for `<br>`-wrapped header/cell text.
	# Floor (not ceiling) for odd word counts -- per user request,
	# 2026-08-21: "Miettinen Risk \u0394" (3 words) should wrap "Miettinen" /
	# "Risk \u0394" (shorter half first), not "Miettinen Risk" / "\u0394". Even word
	# counts are unaffected (floor == ceiling there), e.g. "G Comp Risk \u0394"
	# still wraps "G Comp" / "Risk \u0394".
	k = floor(length(words) / 2L)
	line1 = paste(words[seq_len(k)], collapse = " ")
	line2 = paste(words[(k + 1L):length(words)], collapse = " ")
	if (nchar(line2) > width) line2 = substr(line2, 1L, width)
	c(line1, line2)
}

#' Renders one logical table row (or the header row) as two aligned
#' physical lines, each column word-wrapped independently to its own
#' `EDI_INFERENCE_SUITE_TABLE_COL_WIDTH_CAPS` cap (looked up by `headers`,
#' so the same function renders both the live table's column set -- has
#' no `"weight"` -- and the pretty table's -- has `"weight"`). Backs
#' both `run_all_inference_build_live_table_header()`/`run_all_inference_
#' print_row()` and `run_all_inference_format_pretty_table()`, so the two
#' stay visually identical (per the file's established "screen output looks
#' identical to print()" requirement).
#'
#' @param vals,headers Parallel character vectors, one value/header per
#'   column.
#' @return `c(line1, line2)`.
#'
#' @keywords internal
#' @noRd
run_all_inference_fmt_wrapped_row = function(vals, headers, single_line = FALSE) {
	widths = EDI_INFERENCE_SUITE_TABLE_COL_WIDTH_CAPS[headers]
	# `single_line = TRUE` (per user request, 2026-08-25: `compute_conf_
	# intervals = FALSE` drops 3 columns -- ci_lower/ci_upper/"ci method (if
	# different)" -- leaving enough width headroom that no remaining cell
	# needs the second physical line) returns just one physical line, no
	# trailing blank second line. Callers use this for row VALUES only; the
	# header keeps wrapping normally (2 lines) regardless, since header text
	# (e.g. "ci method (if different)") is unrelated to whether CIs were
	# computed for this run.
	#
	# Truncate directly to `width`, not via `run_all_inference_wrap_cell_
	# 2lines()` + keep-line-1 (the original approach here) -- that function
	# splits its SECOND line at a word boundary near the middle (built for a
	# genuine 2-physical-line cell), so discarding its second line silently
	# drops up to half the text with no indication, not just the small
	# overflow a width cap should truncate. Found 2026-08-27 (tau-aware
	# quantile-regression class labels, e.g. "Quantile (90%) Regr", made
	# `inference_class_short_label()`'s output long enough to hit this:
	# single-line mode was rendering it as bare "Quantile", silently
	# dropping "(90%) Regr" -- the one piece of information the tau-aware
	# rewording exists to show). Ellipsis-truncate instead, the same
	# "show truncation happened, don't just drop text" convention already
	# used for the CI forest plot's clipped segment labels.
	if (isTRUE(single_line)) {
		return(paste(
			mapply(function(v, w) {
				v = if (is.na(v)) "NA" else as.character(v)
				formatC(run_all_inference_truncate_1line(v, w), width = -w)
			}, vals, widths),
			collapse = "  "
		))
	}
	cells = mapply(run_all_inference_wrap_cell_2lines, vals, widths, SIMPLIFY = FALSE)
	fmt = function(which_line) paste(
		mapply(function(c, w) formatC(c[[which_line]], width = -w), cells, widths),
		collapse = "  "
	)
	c(fmt(1L), fmt(2L))
}

#' Short display form of a method-sentinel label (`EDI_INFERENCE_SUITE_METHOD_SENTINELS`
#' value, e.g. `"rand_bootstrap"`) for the `method`/`ci_status`/`pval_status`
#' display columns -- purely cosmetic, like `estimand_short_label()`/
#' `inference_class_short_label()`: never touches `request`/
#' `ci_status`/`pval_status` themselves, or the `methods` argument's actual
#' sentinel vocabulary, only how a sentinel is printed. `NA_character_`
#' passes through unchanged.
#'
#' @keywords internal
#' @noRd
method_short_label = function(m) {
	vapply(m, function(x) {
		if (is.na(x)) return(NA_character_)
		switch(x,
			rand_bootstrap = "rand boot",
			lik_ratio_bartlett_exact = "LR Bartlett",
			lik_ratio_bartlett_approx = "LR \u2248Bartlett",
			bayes_boot = "bayes boot",
			bootstrap = "boot",
			# "param_boot" (per user request, 2026-08-24): was falling through
			# unabbreviated as the literal underscored sentinel name
			# ("param_boot"), the one label in this switch with no space for
			# `run_all_inference_wrap_cell_2lines()`'s word-based wrapping to
			# break on at all -- unlike every other sentinel here, which
			# already gets a space-separated label. Distinct from
			# `param_boot_direct` below (a different sentinel, the direct
			# parametric-bootstrap estimate/CI/pval rather than this one's
			# bootstrap-calibrated likelihood-ratio test).
			param_boot = "param boot",
			param_boot_direct = "param boot",
			x
		)
	}, character(1L), USE.NAMES = FALSE)
}

#' Like `method_short_label()`, but appends `" (type)"` when `type` is
#' non-`NA` for that element -- used for the `ci method`/
#' `pval method` display columns, which are what actually distinguishes
#' e.g. `"boot (bca)"` from `"boot (percentile)"` on a given row (the row's
#' own `method`/`type` request may name a typed sentinel with no explicit
#' type restriction, but `ci_status`/`pval_status` always report the exact
#' sentinel *and type actually used* once fit). `method`/`type` are
#' recycled against each other via `mapply()`.
#'
#' @keywords internal
#' @noRd
# Display abbreviation for a bootstrap-family `type` value, shown inside
# the parentheses appended by `method_with_type_short_label()` (e.g.
# `"boot (%ile)"`, `"bayes boot (bayes-wald)"`). `bayes_boot`'s `type`
# values get their own `bayes-`-prefixed abbreviations since that family
# alone distinguishes `"basic"` from `"wald"`; every other typed sentinel
# (`bootstrap`, `rand_bootstrap`) shares the plain abbreviations. Falls
# back to the raw `type` string for any value not in this table (e.g.
# `"bootstrap-t"`, `"prepivoted"`, `"double-bootstrap"`, `"calibrated"`,
# `"smoothed"`).
#
#' @keywords internal
#' @noRd
type_short_label = function(method, type) {
	if (identical(method, "bayes_boot")) {
		switch(type,
			# "pctile" -> "%ile" (per user request, 2026-08-22): matches the
			# plain-bootstrap-family abbreviation below, so the two families
			# read consistently.
			percentile = "%ile",
			symmetric = "symm",
			basic = "basic",
			wald = "wald",
			bca = "bca",
			studentized = "stud",
			`bootstrap-t` = "t",
			prepivoted = "prepiv",
			`double-bootstrap` = "dbl-boot",
			calibrated = "calib",
			smoothed = "smth",
			type
		)
	} else {
		switch(type,
			percentile = "%ile",
			symmetric = "symm",
			`symmetric-percentile-t` = "symm t",
			basic = "basic",
			bca = "bca",
			studentized = "stud",
			`bootstrap-t` = "t",
			prepivoted = "prepiv",
			`double-bootstrap` = "dbl-boot",
			calibrated = "calib",
			smoothed = "smth",
			m_out_of_n_bootstrap = "m-out-n",
			subsampling = "PRW-sub",
			type
		)
	}
}

method_with_type_short_label = function(method, type) {
	mapply(function(m, ty) {
		if (is.na(m)) return(NA_character_)
		lbl = method_short_label(m)
		if (!is.na(ty)) sprintf("%s (%s)", lbl, type_short_label(m, ty)) else lbl
	}, method, type, USE.NAMES = FALSE)
}

#' Display form of a request name: a request of
#' the default set (a procedure kind, or `<kind>_<type>` for a typed kind)
#' gets the kind's short label (`"boot (bca)"`); any other (caller-chosen)
#' name is shown as given. `NA` passes through.
#'
#' @keywords internal
#' @noRd
request_short_label = function(request) {
	vapply(as.character(request), function(r) {
		if (is.na(r)) return(NA_character_)
		if (r %in% names(EDI_INFERENCE_SUITE_SENTINEL_SPECS)) return(method_short_label(r))
		for (k in EDI_INFERENCE_SUITE_TYPED_SENTINELS) {
			pre = paste0(k, "_")
			if (startsWith(r, pre)) {
				ty = substring(r, nchar(pre) + 1L)
				if (ty %in% run_all_inference_known_types(k)) return(method_with_type_short_label(k, ty))
			}
		}
		r
	}, character(1L), USE.NAMES = FALSE)
}

#' The request label to display for one side of a wide row: the request's
#' short label where that call ran (its status is set and not `"refused"`),
#' else `NA`. The resolved spec is too long for the display tables; it stays
#' in the long results' `procedure` column.
#'
#' @keywords internal
#' @noRd
run_all_inference_side_label = function(status, request) {
	if (is.null(request) || !length(request) || is.null(status)) return(rep(NA_character_, length(status)))
	lab = request_short_label(request)
	ifelse(is.na(status) | status == "refused", NA_character_, lab)
}

#' Per-task display fields known *before any class is constructed or
#' fitted* -- everything derivable from `task$cls_name`/`task$model_formula`/
#' `task$method` and registry metadata alone: `inference_class`'s short
#' label, the `method` sentinel, the raw (undisplayed-yet) `cov_model`
#' formula string, and the `estimand`. This is what makes precomputing the
#' live table's column widths *before* the fitting loop starts possible --
#' see `run_all_inference_build_live_table_header()`. `cov_model_raw`
#' mirrors `run_all_inference_one_class()`'s own construction-time
#' resolution logic (`adjusts_for_covariates == FALSE` -> blank;
#' otherwise the task's own formula, or `des_obj$get_design_formula()`
#' when the task carries none) without constructing anything.
#'
#' @keywords internal
#' @noRd
run_all_inference_static_row_fields = function(task, des_obj, inference_params = list()) {
	adjusts = get_inference_class_metadata(task$cls_name)$adjusts_for_covariates
	cov_model_raw = if (isFALSE(adjusts)) {
		NA_character_
	} else {
		f = task$model_formula %||% des_obj$get_design_formula()
		tryCatch(deparse1(f), error = function(e) NA_character_)
	}
	# Same tau lookup `run_all_inference_one_class()`'s own `tau` field uses
	# (see that comment for why): read from the per-class constructor args
	# this task will actually use, defaulting to 0.5 for a quantile-
	# regression estimand with no explicit `tau` override -- computed
	# pre-fit here since the live table's header/static fields are all
	# built before the fitting loop starts. Shared between
	# `inference_class_disp` and `estimand_disp` below (both are tau-aware).
	e_for_tau = run_all_inference_estimand(task$cls_name)
	task_params = inference_params[[task$cls_name]]
	tau = if (!is.null(task_params$tau)) {
		as.numeric(task_params$tau)
	} else if (identical(e_for_tau, "quantile_regression_effect")) {
		0.5
	} else {
		NA_real_
	}
	list(
		inference_class_disp = inference_class_short_label(task$cls_name, tau),
		cov_model_raw = cov_model_raw,
		estimand_disp = {
			e = e_for_tau
			if (is.na(e)) {
				"NA"
			} else {
				estimand_short_label(e, tau)
			}
		}
	)
}

#' Precomputes everything the live `screen = TRUE` table needs before the
#' fitting loop starts: one header line + a double (`=`) rule sized to fit
#' every task's `inference class`/`method`/`cov mod`/`estimand` values (the
#' only display columns knowable ahead of fitting -- see
#' `run_all_inference_static_row_fields()`), a fixed-width reservation for
#' the fit-time-only columns (`estimate`/`se`/`ci_lower`/`ci_upper`/`ci_status`/
#' `pval`/`pval_status`/`status`, sized from the known-in-advance value
#' vocabularies: `EDI_INFERENCE_SUITE_METHOD_SENTINELS` for the method
#' columns, the fixed `status` value set for that column), and the
#' `cov_model` letter-key legend, assigned in the exact same order
#' (`estimand`, then `inference_class`) `run_all_inference_build_display_table()`
#' uses for the final table -- so a formula that gets labeled `"(A)"` live
#' is still `"(A)"` in the final `print(res)`, not a different, independently
#' re-assigned letter.
#'
#' @param tasks The task list `run_all_inference_build_tasks()` returns.
#' @param des_obj The `Design` object being fit against.
#' @return `list(header_lines, total_width, widths, statics, cov_key)` --
#'   `statics` is a list parallel to `tasks`, each element already carrying
#'   its fully-rendered, NA-handled `cov_model` display string
#'   (`cov_model_disp`) alongside the fields from
#'   `run_all_inference_static_row_fields()`.
#'
#' @keywords internal
#' @noRd
run_all_inference_build_live_table_header = function(tasks, des_obj, compute_conf_intervals = TRUE, inference_params = list()) {
	headers = if (isTRUE(compute_conf_intervals)) EDI_INFERENCE_SUITE_LIVE_TABLE_HEADERS else EDI_INFERENCE_SUITE_LIVE_TABLE_HEADERS_NO_CI
	statics = lapply(tasks, run_all_inference_static_row_fields, des_obj = des_obj, inference_params = inference_params)
	estimands_for_sort = vapply(tasks, function(t) run_all_inference_estimand(t$cls_name) %||% NA_character_, character(1L))
	sort_idx = order(estimands_for_sort, vapply(tasks, `[[`, character(1L), "cls_name"), na.last = TRUE)
	cov = cov_model_display(vapply(statics, `[[`, character(1L), "cov_model_raw")[sort_idx])
	key = cov$key
	render_cov = function(raw) {
		if (is.na(raw)) return("")
		if (raw %in% c("~1", "~.")) return(raw)
		if (raw %in% names(key)) return(sprintf("(%s)", key[[raw]]))
		raw
	}
	statics = lapply(statics, function(s) {
		s$cov_model_disp = render_cov(s$cov_model_raw)
		s
	})

	# Wrapped-cell table (per user request, 2026-08-19: "imagine a row is
	# actually two rows but each cell is wrapped -- the row length is not
	# wrapped") -- every column stays in one logical row at a fixed
	# character-width cap (`EDI_INFERENCE_SUITE_TABLE_COL_WIDTH_CAPS`), and
	# any cell whose text overflows its cap word-wraps onto that row's
	# second physical line (`run_all_inference_fmt_wrapped_row()`). Replaces
	# two earlier, both-rejected designs: a mechanical half-the-columns
	# split, and (before that) growing each column to fit its longest
	# possible value, which -- once TODO-22's typed-sentinel `"<method>
	# (<type>)"` suffixes were accounted for -- produced a ragged, way-too-
	# wide table.
	widths = EDI_INFERENCE_SUITE_TABLE_COL_WIDTH_CAPS[headers]
	header_lines = run_all_inference_fmt_wrapped_row(headers, headers)
	total_width = max(nchar(header_lines))
	list(
		header_lines = c(header_lines, strrep("=", total_width)),
		total_width = total_width, widths = widths, statics = statics, cov_key = key,
		headers = headers
	)
}

#' Prints one `run_all_inference()` result row to the console (shared by both
#' the sequential and fork-cluster-parallel code paths in
#' `InferenceSuite$run_all_inference()`, so the two produce identically
#' formatted rows), using the exact same headers/column order/alignment as
#' `print.EDIInferenceSuiteResults()`'s final pretty table -- widths
#' precomputed once by `run_all_inference_build_live_table_header()` before
#' the fitting loop starts (per user request, 2026-08-19: "it should look
#' identical to what happens on print()"). `estimate`/`se`/`ci_lower`/`ci_upper`/
#' `pval` format via `run_all_inference_sigfig()`, same as the final table.
#'
#' @param r One `run_all_inference_one_class()` result row.
#' @param static The matching element of `run_all_inference_build_live_
#'   table_header()`'s `statics` list (same task index as `r`).
#' @param widths Unused parameter kept for call-site compatibility (column
#'   widths are now the fixed `EDI_INFERENCE_SUITE_TABLE_COL_WIDTH_CAPS`,
#'   looked up by `run_all_inference_fmt_wrapped_row()` itself).
#'
#' @keywords internal
#' @noRd
run_all_inference_print_row = function(r, static, widths, headers = EDI_INFERENCE_SUITE_LIVE_TABLE_HEADERS) {
	na_chr = function(x) if (is.na(x)) "NA" else x
	pval_disp = na_chr(run_all_inference_side_label(r$pval_status, r$request))
	compute_conf_intervals = "ci_lower" %in% headers
	vals = c(
		static$inference_class_disp,
		static$cov_model_disp,
		static$estimand_disp,
		run_all_inference_sigfig(r$estimate, 3L),
		run_all_inference_sigfig(r$se, 3L)
	)
	if (compute_conf_intervals) {
		ci_disp = na_chr(run_all_inference_side_label(r$ci_status, r$request))
		# `ci method (if different)` only displays when it actually differs
		# from `pval method` (per user request, 2026-08-24, reversing which
		# side is unconditional vs. "if different") -- blank, not "NA", when
		# it matches (the usual case) or when it's genuinely `NA`.
		if (identical(ci_disp, pval_disp)) ci_disp = ""
		vals = c(
			vals,
			run_all_inference_sigfig(r$ci_lower, 3L),
			run_all_inference_sigfig(r$ci_upper, 3L),
			run_all_inference_sigfig(r$pval, 3L, scientific = TRUE),
			pval_disp,
			ci_disp,
			r$status
		)
	} else {
		vals = c(
			vals,
			run_all_inference_sigfig(r$pval, 3L, scientific = TRUE),
			pval_disp,
			r$status
		)
	}
	# Single-line rows (per user request, 2026-08-25) when CIs were skipped
	# for this run -- see `run_all_inference_fmt_wrapped_row()`'s own
	# `single_line` doc for why this is safe here.
	lines = run_all_inference_fmt_wrapped_row(vals, headers, single_line = !compute_conf_intervals)
	if (!compute_conf_intervals) {
		cat(lines[[1L]], "\n", sep = "")
	} else {
		cat(lines[[1L]], "\n", lines[[2L]], "\n", sep = "")
	}
}

#' Prints the `cov_model` letter-key legend beneath the live table's bottom
#' rule, same format/content as `run_all_inference_format_pretty_table()`'s
#' own trailing legend -- keeps `screen = TRUE` output "identical to what
#' happens on print()" (per user request, 2026-08-19) including this piece.
#' No-op if `cov_key` is empty.
#'
#' @keywords internal
#' @noRd
run_all_inference_print_live_cov_key = function(cov_key) {
	if (length(cov_key) == 0L) return(invisible(NULL))
	cat("\nCov mod key:\n")
	for (f in names(cov_key)) {
		cat(sprintf('  (%s)  "%s"\n', cov_key[[f]], f))
	}
}

#' Prints the se / df key (DECISION-v1.1.0-TODO-294x) beneath the live table, after the cov mod key:
#' the same lines `print()` appends (`run_all_inference_se_df_key_lines()`), from the finished tasks'
#' rows (`task_rows`, a list of `run_all_inference_task_rows()` lists), in the final table's row order.
#' No-op when no task has an SE-based procedure.
#'
#' @keywords internal
#' @noRd
run_all_inference_print_live_se_df_key = function(task_rows) {
	wide = tryCatch(run_all_inference_wide(run_all_inference_bind_rows(unname(task_rows))), error = function(e) NULL)
	if (!is.data.frame(wide) || !nrow(wide)) return(invisible(NULL))
	built = run_all_inference_build_display_table(wide)
	lines = run_all_inference_se_df_key_lines(built$se_df_key)
	if (length(lines)) cat(lines, sep = "\n")
	if (length(lines)) cat("\n")
	invisible(NULL)
}

#' Renders one `run_all_inference()` progress-bar line: a bracketed
#' percent-fill bar plus an ETA estimated from the mean per-class elapsed
#' time so far, following `simulations_framework.R`'s
#' `.draw_simulation_progress_bars()` bar-rendering/ETA-estimation pattern
#' (`SimulationFramework`'s own screen progress bar). A single instance of
#' this bar lives at the bottom of the screen, redrawn in place via `\r`
#' as each class completes (per user request, 2026-08-19) -- result rows
#' print *above* it (`run_all_inference_print_row()`), never interleaved
#' with separate bar lines per row. The final "completed" message is a
#' separate, single line printed once after the loop
#' (`run_all_inference_fmt_completed_secs()`), not embedded in this
#' function -- so this function only ever renders the in-progress state
#' (`n_done < n_total`) or the just-before-final 100% frame.
#'
#' @keywords internal
#' @noRd
run_all_inference_progress_bar_line = function(n_done, n_total, elapsed_secs_so_far, label = "Classes") {
	width = getOption("width", 80L)
	if (is.null(width) || width < 40L) width = 80L
	prop = if (n_total > 0L) n_done / n_total else 1
	eta_str = if (n_done >= n_total) {
		"Estimated Time Left: 0s"
	} else if (n_done > 0L) {
		mean_secs = mean(elapsed_secs_so_far[seq_len(n_done)])
		paste0("Estimated Time Left: ", run_all_inference_fmt_secs(mean_secs * (n_total - n_done)))
	} else {
		"Status: Estimating..."
	}
	# `label` (default "Classes", the original hardcoded unit) lets other
	# long-running screens reuse this exact bar with their own unit noun --
	# tune_EDI_for_this_machine() passes "Cells" (local_machine_optimization.md,
	# Architecture: "same rolling-update progress bar as run_all_inference()").
	# Keep the noun in `label`; build the rendered "Noun i/N" string separately,
	# because label_width below must be measured from the noun + the *largest*
	# counter ("Noun N/N"), exactly as the original hardcoded version did --
	# measuring it from the already-rendered "Noun i/N N/N" string (a bug caught
	# by the tune_EDI_for_this_machine() bar-pin test, 2026-08-21) widened the
	# label column by 4 and narrowed the bar for every caller.
	label_str = sprintf("%s %d/%d", label, n_done, n_total)
	# Sized to fit `n_total` (the largest either number ever gets) in full --
	# the old fixed `label_width = 14L` combined with `substr(label, 1, 14)`
	# silently truncated the *denominator* once task counts reached 3+
	# digits (e.g. "Classes 107/187" -> "Classes 107/18", chopping the
	# trailing "7" off `n_total`), which is the real bug behind the user's
	# "the total number of classes must be >18" report, 2026-08-20 -- not a
	# logic error in how `n_total` itself was computed.
	label_width = max(14L, nchar(sprintf("%s %d/%d", label, n_total, n_total)))
	padded_label = sprintf("%-*s", label_width, label_str)
	bar_width = max(10L, width - label_width - nchar(eta_str) - 10L)
	pct_str = sprintf(" %d%% ", floor(prop * 100))
	fill = max(0L, min(bar_width, floor(prop * bar_width)))
	full_bar = paste0(strrep("=", fill), strrep(" ", bar_width - fill))
	n_pct = nchar(pct_str)
	if (bar_width >= n_pct) {
		start_pos = (bar_width - n_pct) %/% 2 + 1
		substr(full_bar, start_pos, start_pos + n_pct - 1) = pct_str
	}
	sprintf("%s[%s] %s", padded_label, full_bar, eta_str)
}

# Formats the `unavailable_due_to_missing_packages` footer text shared by
# both `screen` and `html` output (see `inference_suite_inspect.md`'s
# Output Modes section) -- one line per otherwise-applicable class listing
# its missing packages, or `character(0)` if empty -- both callers already
# guard the whole section (heading included) on a non-empty list rather
# than printing/rendering a "nothing is unavailable" section at all (per
# user request, 2026-08-23: the HTML report was missing that guard, unlike
# `screen`, and showed the section with just a "(none -- ...)" line).
#
#'
#' @keywords internal
#' @noRd
run_all_inference_unavailable_footer_lines = function(unavailable_due_to_missing_packages) {
	if (length(unavailable_due_to_missing_packages) == 0L) {
		return(character(0))
	}
	nm = names(unavailable_due_to_missing_packages)
	vapply(seq_along(unavailable_due_to_missing_packages), function(i) {
		pkgs = paste(sprintf('"%s"', unavailable_due_to_missing_packages[[i]]), collapse = ", ")
		sprintf("%s - requires install.packages(%s)", nm[[i]], pkgs)
	}, character(1L))
}

#' Renders a self-contained (no JS, no external assets) HTML report for
#' `run_all_inference()`'s `html = TRUE` mode: the results table (via
#' `run_all_inference_format_html_table()`, which shares its row order and
#' per-cell display formatting exactly with
#' `run_all_inference_format_pretty_table()`'s text/screen rendering -- see
#' `run_all_inference_build_display_table()`, the one shared builder both
#' call), the design metadata, the unavailable-classes footer, and -- when
#' `out$plots` contains built ggplot objects -- the CI forest plots embedded
#' as base64-inlined PNGs (`run_all_inference_plot_to_base64_png()`), so the
#' page stays offline-renderable. Silently omits the Visualizations section
#' if `ggplot2`/`jsonlite` weren't available to build/encode them (already
#' warned about upstream in `run_all_inference_build_plots()`), rather than
#' erroring the whole HTML render over an optional add-on.
#'
#' @keywords internal
#' @noRd
run_all_inference_render_html = function(out) {
	# DECISION-v1.1.0-TODO-299y: the report renders the wide view of the long results.
	wide = run_all_inference_wide(out$results)
	html_table = run_all_inference_format_html_table(wide)
	table_html = html_table$table_html
	cov_key_html = html_table$key_html
	combined_evidence_html = sprintf(
		"<p>%s</p>",
		gsub("\n", "<br>", htmltools_escape_or_identity(run_all_inference_combined_evidence_summary_line(out$combined_evidence)), fixed = TRUE)
	)
	# No section at all when nothing is unavailable -- matches `screen`'s
	# own `if (n_unavail > 0L)` guard (per user request, 2026-08-23: the
	# HTML report was missing this guard and rendered a "The following
	# Inference classes are unavailable" heading over a lone "(none -- ...)"
	# line).
	footer_lines = run_all_inference_unavailable_footer_lines(out$unavailable_due_to_missing_packages)
	unavailable_html = if (length(footer_lines) > 0L) {
		footer_html = paste0("<li>", vapply(footer_lines, htmltools_escape_or_identity, character(1L)), "</li>", collapse = "\n")
		unavailable_heading = sprintf(
			"The following Inference %s unavailable",
			if (length(out$unavailable_due_to_missing_packages) == 1L) "class is" else "classes are"
		)
		sprintf("<h2>%s</h2>\n<ul>\n%s\n</ul>", unavailable_heading, footer_html)
	} else {
		""
	}
	# One image per estimand (2026-08-19: matches the "one PDF per estimand"
	# split -- see `run_all_inference_plot_ci_forest()`'s docs), each sized
	# independently from its own content (`run_all_inference_plot_to_
	# base64_png()`'s `width = NULL` default; height scales from that one
	# estimand's row count only, never summed across estimands -- the fix
	# for the `ggsave()` "Dimensions exceed 50 inches" error). The former
	# separate "Estimates" image section is gone (per user request,
	# 2026-08-21) -- its box-and-whisker now lives at the bottom of each CI
	# forest plot.
	estimand_heading = function(e) {
		if (identical(e, "estimand unspecified")) return(e)
		# This estimand's representative `tau` (see `run_all_inference_
		# plot_ci_forest()`'s own `d_tau`/`estimand_short_label()` comments
		# for why) -- looked up from the wide view by the same
		# `estimand_facet` mapping the plot itself used to split rows into
		# estimands (raw `NA` estimand -> the literal "estimand unspecified"
		# facet key, already handled by the early return above).
		tbl = wide
		facet = ifelse(is.na(tbl$estimand), "estimand unspecified", tbl$estimand)
		tau_uniq = unique(stats::na.omit(tbl$tau[facet == e]))
		tau_e = if (length(tau_uniq) == 1L) tau_uniq else NA_real_
		estimand_short_label(e, tau_e)
	}
	ci_forest_html = vapply(names(out$plots$ci_forest), function(e) {
		p = out$plots$ci_forest[[e]]
		b64 = run_all_inference_plot_to_base64_png(p, height = run_all_inference_plot_height_in(p))
		if (is.null(b64)) return("")
		h = estimand_heading(e)
		sprintf(
			'<h3>%s</h3>\n<img src="data:image/png;base64,%s" alt="CI forest plot -- %s" style="max-width:100%%;">',
			htmltools_escape_or_identity(h), b64, htmltools_escape_or_identity(h)
		)
	}, character(1L), USE.NAMES = FALSE)
	# No "Confidence intervals" <h2> above the images (per user request,
	# 2026-08-22) -- each estimand's own <h3> already names it, and there's
	# only ever this one visualization now (the estimates plot was folded
	# into the forest plot's own "Estimates" subplot, 2026-08-21), so a
	# section heading above it added nothing.
	images_html = paste(ci_forest_html[nzchar(ci_forest_html)], collapse = "\n")
	# Per-estimand Cauchy-combined p-value breakdown -- same lines the
	# screen report already prints (per user request, 2026-08-22: "the HTML
	# should also print this").
	breakdown_lines = run_all_inference_per_estimand_breakdown_lines(wide)
	breakdown_html = if (length(breakdown_lines) > 0L) {
		sprintf(
			"<h2>Per-estimand breakdown</h2>\n<p>%s</p>",
			paste(vapply(breakdown_lines, function(l) htmltools_escape_or_identity(trimws(l)), character(1L)), collapse = "<br>\n")
		)
	} else {
		""
	}
	design = out$design
	sprintf('<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<title>InferenceSuite results -- %s</title>
<style>
body { font-family: -apple-system, "Segoe UI", Helvetica, Arial, sans-serif; margin: 2rem; color: #1a1a1a; }
h1 { font-size: 1.3rem; }
h2 { font-size: 1.05rem; margin-top: 2rem; }
table.results { border-collapse: collapse; width: auto; margin-left: auto; margin-right: auto; font-size: 0.85rem; }
table.results th, table.results td { border: 1px solid #ccc; padding: 4px 8px; text-align: left; white-space: nowrap; }
table.results th { background: #f0f0f0; border-bottom: 3px double #888; }
table.results tr.group-start td { border-top: 2px solid #888; }
table.se-df-key td { padding: 1px 12px 1px 0; text-align: left; white-space: nowrap; }
tr:nth-child(even) { background: #fafafa; }
.meta { color: #555; font-size: 0.9rem; }
.status-error { color: #b00020; }
.status-nonest { color: #a06800; }
</style>
</head>
<body>
<h1>InferenceSuite$run_all_inference() results</h1>
<p class="meta">
Design: %s (response: %s)&nbsp;&middot;&nbsp; n = %s&nbsp;&middot;&nbsp;
alpha = %s&nbsp;&middot;&nbsp; generated %s&nbsp;&middot;&nbsp;
total time %.2fs&nbsp;&middot;&nbsp; EDI %s
</p>
%s
%s
%s
%s
%s
%s
</body>
</html>
', out$timestamp, design_class_short_label(design$design_class), design$response_type, design$n,
		out$alpha, run_all_inference_pretty_timestamp(out$timestamp), out$total_secs, out$edi_version, table_html, cov_key_html,
		combined_evidence_html, breakdown_html, images_html, unavailable_html)
}

#' Human-readable form of `out$timestamp` (the compact
#' `"%Y%m%d_%H%M%S"` string used for filenames) for the HTML report's
#' "generated ..." line -- per user request, 2026-08-22:
#' `"generated 20260822_213314"` -> `"generated August 22, 2026 21:33:14
#' IST"`. Re-parses the compact string (in the local timezone, the same one
#' it was originally formatted in) rather than taking a fresh
#' \code{Sys.time()} reading, so this always names the exact moment the
#' report was actually generated, and reports the system's real timezone
#' abbreviation (\code{\%Z}) rather than a hardcoded one. Falls back to the
#' raw compact string, unchanged, if it doesn't parse (never errors the
#' whole HTML render over a display nicety).
#'
#' @keywords internal
#' @noRd
run_all_inference_pretty_timestamp = function(ts) {
	t = tryCatch(strptime(ts, "%Y%m%d_%H%M%S"), error = function(e) NULL)
	if (is.null(t) || is.na(t)) return(ts)
	format(t, "%B %d, %Y %H:%M:%S %Z")
}

#' Escapes `&`, `<`, `>` for embedding free text into the HTML report
#' without pulling in an `htmltools`/`xml2` dependency for one call site.
#'
#' @keywords internal
#' @noRd
htmltools_escape_or_identity = function(x) {
	x = gsub("&", "&amp;", x, fixed = TRUE)
	x = gsub("<", "&lt;", x, fixed = TRUE)
	x = gsub(">", "&gt;", x, fixed = TRUE)
	x
}

#' Excel-column-style bijective base-26 letter label for position `i`
#' (1-indexed): `1`-`26` -> `"A"`-`"Z"`, `27` -> `"AA"`, etc. -- unlike
#' `cov_model_display()`'s plain `LETTERS[i]` (which silently produces `NA`
#' past 26), this never runs out, needed here since an estimand can
#' realistically accumulate more than 26 point-estimate rows across
#' classes x formulas x methods x types.
#'
#' @keywords internal
#' @noRd
# Substitutes non-ASCII glyphs the PDF device's default font can't render
# back to plain ASCII, for any text that ends up in a `ggplot2` plot --
# per user request, 2026-08-20/21: `"\u0394"` (used by `inference_class_short_
# label()`/`estimand_short_label()`, e.g. `"Mean \u0394"`, `"risk \u0394"`) was
# rendering as `"mean ."`, and `"\u2248"` (`method_short_label()`'s
# `"LR \u2248Bartlett"`) triggered an explicit `grid.Call.graphics()`
# `"conversion failure ... in 'mbcsToSbcs'"` warning -- both because the
# PDF device's default font has no glyph for either character, so it
# either drops to a `.`-shaped tofu box or warns outright. Both render
# fine in the console/HTML table (real UTF-8 text contexts), so this is
# applied only at plot-label call sites, never inside
# `inference_class_short_label()`/`estimand_short_label()`/`method_short_
# label()` themselves -- those stay the single source of truth for the
# table's own display text.
#
#' @keywords internal
#' @noRd
run_all_inference_plot_safe_text = function(x) {
	x = gsub("\u0394", "diff", x, fixed = TRUE)
	x = gsub("\u2248", "~", x, fixed = TRUE)
	x
}

# Annotated CI forest plot for `run_all_inference()`'s `plots`/`pdf`/`html`
# output -- the merged former p-value/CI plots (user decision, 2026-08-17;
# see `inference_suite_inspect.md`'s Visualizations section): every
# row whose CI call succeeded (finite, or an exact one with an infinite endpoint), one horizontal segment each
# marked with a single letter (not per-point text -- per user request,
# 2026-08-20, "that will compress the vertical height of the PDFs
# substantially"), a `"(A) <class> (<method>): p = ..., CI width = ..."`
# key line per letter printed as the plot's caption, segment color keyed
# to significance at `alpha`, and a reference line at the null value -- drawn
# at 1 on a log10 x-axis for the one raw-ratio-scale estimand
# (`EDI_INFERENCE_LOG_SCALE_ESTIMANDS`: `"RR"`), at 0 on
# a linear axis for every other estimand (per user request, 2026-08-20;
# `run_all_inference_estimand_use_log10()`). **Remaining limitation:**
# this only covers that one estimand tag -- any estimand this package
# has not tagged as raw-ratio-scale still gets a linear axis / null-at-0,
# even if it turns out to also warrant a log transform.
#
#'
#' A thin **box-and-whisker summary of the estimate values** is stacked as
#' its own titled (`"Estimates"`) subplot directly under each forest, with
#' a *free* x-axis (same estimand x-axis label, same log10/linear choice,
#' but its own limits -- per user request, 2026-08-21: sharing the
#' forest's axis, whose wide right-hand expansion reserves room for the
#' label column, compressed the box into a sliver) -- replacing the former
#' standalone estimate-number-line plot/PDF
#' (`run_all_inference_plot_estimates()`, removed: the forest plot already
#' draws every estimate as a dot, so the separate number line was
#' redundant, and only its boxplot carried information not already on the
#' forest plot). The boxplot is built from the wide view rows that are
#' `status == "ok"` with a finite `estimate` for this estimand --
#' **collapsed over `method`/`type`**, one point per distinct
#' (`inference_class`, `cov_model`) pair: the point estimate is shared
#' across every `method` sentinel (wald/score/lik_ratio/gradient/... only
#' differ in how the CI/p-value are computed, never the estimate -- they
#' all share the same MLE) and, as of v1.0.0, across bootstrap `type` too,
#' so counting each task row would weight one class's estimate many times
#' over. (If a future estimator ever varies its estimate by `type`, the
#' dedupe key would need `type` added.) Rows without a finite CI still
#' contribute to the boxplot even though they get no forest row.
#'
#' The subplot's own content scales with how many distinct estimates that
#' collapse actually leaves (per user request, 2026-08-22): a single
#' estimate skips the subplot entirely (it would just duplicate the one dot
#' already on the forest), 2-5 shows the dots alone (a box-and-whisker over
#' that few points is a poor summary), and only more than 5 overlays a
#' box-and-whisker under the dots.
#'
#' Returns a **named list** of one forest+box `gtable` grob per `estimand`
#' (name = the raw `estimand` value, `"estimand unspecified"` for `NA`;
#' see `run_all_inference_stack_forest_and_box()` for why a grob rather than
#' a ggplot, and how to draw/size it), not a
#' single faceted plot -- per user request, 2026-08-19 ("one PDF per
#' estimand"). This also directly fixes a real bug: the old single-plot,
#' `facet_wrap(~estimand_facet)` design sized its PDF/PNG page height from
#' the row count \strong{summed across every estimand}
#' (`run_all_inference_save_plots_pdf()`'s old `n_ci_rows`), which could
#' exceed `ggplot2::ggsave()`'s 50-inch `limitsize` cap once enough classes/
#' methods/types were fit across several estimands (confirmed via the
#' `ggsave()` error the user hit, 2026-08-19) -- splitting per estimand
#' means each page's height only ever scales with \emph{that one
#' estimand's} row count. `list()` if there are no plottable rows.
#'
#' @keywords internal
#' @noRd
# Fixed, absolute (not `ggplot2`/`grid` `"null"`-relative) row height for
# one CI forest row, and fixed panel height for the "Estimates"
# box-and-whisker subplot -- both in inches, both used directly as the
# forest/box panels' own row heights by `run_all_inference_stack_forest_
# and_box()`, per user request, 2026-08-22/23 ("the CI's should have the
# same vertical space between them for all estimands ... uniform vertical
# distances"; "the ci vertical space should be the same for all images in
# the html"). Absolute units guarantee this by construction: two panels
# set to the same number of inches per row are the same number of inches
# per row, regardless of how many rows either estimand has or whether its
# plot stacks a box subplot underneath -- no calibration against a
# separately-estimated total page height (the earlier, `"null"`-unit
# design) can drift out of sync with the actual rendered layout.
#
# Bumped from `0.20` to `0.32` (per user request, 2026-08-24) to fit the
# combined "pval = ..., width = ..." label now sitting *above* each row's
# own line (`label_above`, `y + 0.32` -- see `run_all_inference_plot_ci_
# forest()`) without crowding the row above it; then brought back down to
# `0.22` (per a later user request the same day, "reduce ... further
# without running over the text") -- empirically verified via direct
# rendering: `0.22` still leaves clear separation between a row's label
# and the row above it, `0.19` visibly touches it (tested both directly,
# not guessed). Still one constant, so uniform-spacing-across-estimands
# (the 2026-08-22/23 requests above) holds at the new height exactly as
# it did at the old one.
#
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_CI_ROW_HEIGHT_IN = 0.22
#' @rdname EDI_INFERENCE_SUITE_CI_ROW_HEIGHT_IN
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_BOX_PANEL_HEIGHT_IN = 1.3
#' Height (inches) of the "Estimates" subplot when it's dots-only -- 2-5
#' distinct estimates, `n_est > 5L`'s `geom_boxplot()` layer skipped (see
#' `run_all_inference_plot_ci_forest()`'s own `box`-building comment) --
#' rather than a real box-and-whisker shape. A handful of scattered points
#' needs much less vertical room to read clearly than an actual box (body +
#' whiskers + median line), so this is smaller than
#' `EDI_INFERENCE_SUITE_BOX_PANEL_HEIGHT_IN` (per user request, 2026-08-25:
#' "decrease the vertical space of the estimates subplot especially if
#' there's no box and whisker plot").
#' @rdname EDI_INFERENCE_SUITE_CI_ROW_HEIGHT_IN
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_DOTS_PANEL_HEIGHT_IN = 0.7
run_all_inference_plot_ci_forest = function(results_table, alpha) {
	# A randomization row is excluded from the plot (PDF and HTML
	# alike, since both are built from this one function) only when its
	# p-value is actually unsupported (`pval` is `NA` -- per user
	# correction, 2026-08-23: "only if they're unsupported"), not every
	# "rand" row -- most response types compute both `rand` CI and pval
	# fine and belong in the plot same as any other row. The `NA`-pval case
	# follows a real inconsistency found in `InferenceRand`:
	# the randomization CI has a Zhang-dispatch branch for
	# matched-pair incidence designs that the randomization p-value
	# lacks, so a "rand" CI can come back for a row whose "rand" p-value
	# never can (silently `NA` from `run_all_inference_call_pval_for_
	# method()`'s incidence pre-check) -- showing that CI alone, with no
	# p-value to go with it, in the visual report is misleading.
	# the wide view/`print()`/JSON are untouched -- the row (and its CI)
	# still exists there; only the plot omits it.
	# The CI call's own status decides (v1.0.7-TODO-134): a task whose estimate alone is nonestimable keeps
	# a valid interval, and an exact interval may have an infinite endpoint (drawn to the panel edge, "...").
	ci_status = results_table$ci_status %||% results_table$status
	df = results_table[
		results_table$status %in% c("ok", "nonest") & ci_status %in% "ok" &
			!is.na(results_table$ci_lower) & !is.na(results_table$ci_upper) &
			(is.finite(results_table$ci_lower) & is.finite(results_table$ci_upper) | results_table$family %in% "exact") &
			!(results_table$family %in% "randomization" & is.na(results_table$pval)),
		, drop = FALSE
	]
	if (nrow(df) == 0L) return(list())
	df$estimand_facet = ifelse(is.na(df$estimand), "estimand unspecified", df$estimand)
	# Estimate set for the bottom box-and-whisker row: every ok/finite
	# estimate (CI or not), collapsed over method x type to one point per
	# (class, formula) pair -- see the roxygen block above.
	est_df = results_table[
		results_table$status == "ok" & is.finite(results_table$estimate),
		, drop = FALSE
	]
	est_df = est_df[!duplicated(paste(est_df$inference_class, est_df$cov_model)), , drop = FALSE]
	est_df$estimand_facet = ifelse(is.na(est_df$estimand), "estimand unspecified", est_df$estimand)
	df$significant = !is.na(df$pval) & df$pval < alpha
	pval_num = ifelse(
		is.na(df$pval), "NA",
		ifelse(df$pval < 1e-4, sprintf("%.2e", df$pval), sprintf("%.4f", df$pval))
	)
	width_num = sprintf("%.3g", df$ci_upper - df$ci_lower)
	# Same class/method abbreviations as the pretty-print table (per user
	# request, 2026-08-19).
	df$inference_class_disp = run_all_inference_plot_safe_text(mapply(inference_class_short_label, df$inference_class, df$tau, USE.NAMES = FALSE))
	ci_disp = run_all_inference_plot_safe_text(run_all_inference_side_label(df$ci_status, df$request))
	pval_disp = run_all_inference_plot_safe_text(run_all_inference_side_label(df$pval_status, df$request))
	ci_disp_na = ifelse(is.na(ci_disp), "NA", ci_disp)
	pval_disp_na = ifelse(is.na(pval_disp), "NA", pval_disp)
	# `method_with_type_short_label()` already parenthesizes a typed
	# sentinel's type ("boot (%ile)") -- since this whole thing gets
	# wrapped in its own parens below, that produced double parens
	# ("Average Diff (boot (%ile))"); per user request, 2026-08-25, the
	# inner "(<type>)" becomes ", <type>" instead, so the outer wrap is the
	# only parens left ("Average Diff (boot, %ile)").
	strip_inner_parens_to_comma = function(s) {
		ifelse(
			grepl("^.+ \\([^()]+\\)$", s),
			gsub("^(.+) \\(([^()]+)\\)$", "\\1, \\2", s),
			s
		)
	}
	# Don't print "(jackknife / jackknife)" -- only show the pval-side
	# method when it actually differs from the CI-side one (per user
	# request, 2026-08-20; same "if different" rule already applied to the
	# `pval method (if different)` table column). The equality check itself
	# stays on the untransformed strings (comma-converted "boot, %ile" vs.
	# paren-form "boot (%ile)" would never compare equal to each other).
	method_paren = ifelse(
		ci_disp_na == pval_disp_na,
		strip_inner_parens_to_comma(ci_disp_na),
		sprintf("%s / %s", strip_inner_parens_to_comma(ci_disp_na), strip_inner_parens_to_comma(pval_disp_na))
	)
	df$class_method_label = sprintf("%s (%s)", df$inference_class_disp, method_paren)
	df$combinable = run_all_inference_combinable_pvalues(df)
	left_out = run_all_inference_excluded_rows(df)
	df$class_method_label[left_out] = sprintf("%s, not combined: %s", df$class_method_label[left_out], df$combined_evidence_exclusion[left_out])
	df$pval_num = pval_num
	df$width_num = width_num
	estimands = sort(unique(df$estimand_facet))
	stats::setNames(lapply(estimands, function(e) {
		d = df[df$estimand_facet == e, , drop = FALSE]
		d = d[order(d$estimate), , drop = FALSE]
		d$y = seq_len(nrow(d))
		# Box-and-whisker subplot data (drawn as its own panel under the
		# forest, with a free x-axis -- see the stacking below).
		box_d = est_df[est_df$estimand_facet == e, , drop = FALSE]
		box_d$y = rep(0, nrow(box_d)) # may have no rows: no estimate of this estimand is finite
		# Per user request, 2026-08-21: no more letter markers (A,B,C,...)
		# and no more caption/key -- the full class/method label moves back
		# into the plot area itself, as a right-aligned column (`x = Inf,
		# hjust = 1`, so every row's label lines up flush against the
		# panel's right edge regardless of that row's own CI position)
		# rather than stacked underneath the point (the original
		# pre-letter design) or listed separately in a caption (the
		# letter+key design just before this one) -- both of those cost
		# vertical room this doesn't.
		# One combined "pval = ..., width = ..." label sits above each CI
		# line (per user request, 2026-08-24, superseding the 2026-08-24
		# split design that put width directly on the line via a
		# `geom_label()` background box and p-value above it separately --
		# now just one `geom_text()` carrying both). Anchored at each row's
		# own midpoint, not flanking the segment's ends (the original
		# `left_label`/`right_label`, positioned at `ci_lower`/`ci_upper`): those
		# went off-panel and disappeared for a long CI, exactly the
		# outlier-width case already clipped at the axis (`is_width_outlier`
		# below). `mid_x` is the point estimate itself (per user request,
		# 2026-08-25: "centered with the center of the text over the
		# estimate point") -- not the CI's own midpoint, which can differ
		# from the estimate for an asymmetric interval (e.g. a percentile
		# bootstrap CI, or any log-scale CI whose geometric-mean midpoint
		# only equals the estimate when the interval happens to be
		# symmetric on the log scale).
		d$label_above = sprintf("pval = %s, width = %s", run_all_inference_sigfig(d$pval, 3L, scientific = FALSE), d$width_num)
		d$right_full_label = d$class_method_label
		# Per-estimand Cauchy-combined p-value (per user request, 2026-08-20:
		# "each illustration gets its own cauchy combined pval since it is
		# its own estimand") -- unweighted combination over this estimand's
		# own usable rows only, the same `run_all_inference_combine_
		# pvalues()` the per-estimand breakdown lines already use
		# (`run_all_inference_per_estimand_breakdown_lines()`), just scoped
		# to this one plot's `d` instead of the whole results table.
		# A separated / boundary fit is drawn, labelled "not combined", and kept out of this p-value.
		combine_p = d$pval[d$combinable]
		combined = run_all_inference_combine_pvalues(combine_p)
		# A one-row estimand has nothing to combine: show that row's own p-value rather than the
		# combiner's NA, as the per-estimand breakdown lines do (v1.0.6-TODO-194, v1.0.7-TODO-133).
		if (length(combine_p) == 1L) combined$pval = combine_p
		combined_str = if (is.na(combined$pval)) "NA" else formatC(combined$pval, digits = 3, format = "g")
		# This estimand's representative `tau` -- same "collapse to a single
		# value if uniform, else NA" logic as `run_all_inference_per_
		# estimand_breakdown_lines()`'s own tau lookup (see that comment).
		d_tau_uniq = if (!is.null(d$tau)) unique(stats::na.omit(d$tau)) else numeric(0)
		d_tau = if (length(d_tau_uniq) == 1L) d_tau_uniq else NA_real_
		e_disp = if (identical(e, "estimand unspecified")) e else run_all_inference_plot_safe_text(estimand_short_label(e, d_tau))
		# Per user request, 2026-08-20 ("for each estimand, decide if it
		# makes sense to display on a log10 scale"): closes this function's
		# previously-documented known limitation ("the null-value reference
		# line is always drawn at zero -- ratio-scale nulls ... would need a
		# per-class scale declaration") for the two raw-ratio-scale
		# estimands (`EDI_INFERENCE_LOG_SCALE_ESTIMANDS`) -- log10 x-axis,
		# null reference line at 1 instead of 0.
		axis_values = c(d$ci_lower, d$ci_upper, d$estimate)
		use_log10 = run_all_inference_estimand_use_log10(e, axis_values[is.finite(axis_values)])
		null_x = if (use_log10) 1 else 0
		# Outlier-width CI clipping (per user request, 2026-08-23): one row's
		# CI can be so much wider than the rest that letting the x-axis
		# stretch to fit it compresses every other row's CI into an
		# unreadable sliver. Judge "wide" in the same coordinate space the
		# axis actually renders in (log10-transformed width for log-scale
		# estimands, raw width otherwise) -- that's what visually dominates
		# the panel. A row more than 2 SD above the mean width (only
		# evaluated with >= 3 finite-CI rows; meaningless below that)
		# doesn't get a vote in the axis range: the range below is computed
		# from every *other* row's estimate/CI plus the null line, and
		# `coord_cartesian(xlim = ..., clip = "on")` zooms to just that --
		# an outlier row's segment/label simply runs off the panel edge
		# (clipped there, not re-scaled to fit everyone else around it).
		finite_ci = is.finite(d$ci_lower) & is.finite(d$ci_upper)
		width_axis = ifelse(finite_ci, if (use_log10) log10(d$ci_upper) - log10(d$ci_lower) else d$ci_upper - d$ci_lower, NA_real_)
		# Leave-one-out mean/SD -- comparing row i's width against the
		# mean/SD of every *other* finite-CI row, not the full sample
		# including itself. A single extreme outlier otherwise inflates its
		# own mean+2*SD threshold enough to mask itself (e.g. one CI 100x
		# wider than the rest drags the sample SD up so far that "2 SD above
		# the mean" no longer flags it) -- leave-one-out has no such
		# self-masking, since the outlier never contributes to its own
		# comparison baseline.
		is_width_outlier = rep(FALSE, nrow(d))
		if (sum(finite_ci) >= 3L) {
			for (i in which(finite_ci)) {
				others = width_axis[finite_ci][-match(i, which(finite_ci))]
				w_mean = mean(others)
				w_sd = edi_sd(others)
				if (length(others) >= 2L && is.finite(w_sd) && w_sd > 0 && width_axis[i] > w_mean + 2 * w_sd) {
					is_width_outlier[i] = TRUE
				}
			}
		}
		# Keep a width-outlier row's own CI from dominating the axis range
		# and squashing every other row's CI into an unreadable sliver
		# (see the comment above); `panel_range` applies that same
		# outlier exclusion for the *segments actually drawn*, so an
		# outlier's line is clipped to the zoomed-in axis range (marked
		# truncated with "...") instead of being silently invisible past the
		# panel edge.
		#
		# This does NOT try to guarantee headroom for the right-hand class/
		# method label column in the general (non-outlier) case -- an
		# earlier version (2026-08-25/26) unconditionally shaved a fixed
		# fraction of the panel off the right for that, which per user
		# report (2026-08-27) started truncating CI lines with "..." far too
		# readily for long labels, when the actual fix should be giving the
		# PLOT more total width, not cutting the DATA. That headroom is
		# instead the job of `run_all_inference_plot_save_width_in()` (and
		# its siblings) sizing each estimand's image from its own longest
		# `right_full_label` -- already per-estimand/uncapped-in-practice,
		# see that formula's own comment -- combined with `x_scale`'s fixed
		# right-expansion fraction below: more total inches at a fixed
		# expansion fraction is proportionally more absolute inches for the
		# label column, with no truncation needed.
		panel_range = {
			keep = if (any(is_width_outlier)) {
				c(d$estimate, d$ci_lower[!is_width_outlier], d$ci_upper[!is_width_outlier], null_x)
			} else {
				c(d$estimate, d$ci_lower, d$ci_upper, null_x)
			}
			keep = keep[is.finite(keep)]
			if (length(keep) > 0L) range(keep) else c(null_x, null_x)
		}
		# An infinite endpoint has no position of its own: widen the panel on that side, so its segment
		# visibly runs past every finite value before the "..." marker.
		to_axis = if (use_log10) log10 else identity
		from_axis = if (use_log10) function(v) 10^v else identity
		pad = 0.15 * diff(to_axis(panel_range))
		if (pad == 0) pad = 1
		if (any(d$ci_lower == -Inf)) panel_range[1] = from_axis(to_axis(panel_range[1]) - pad)
		if (any(d$ci_upper == Inf)) panel_range[2] = from_axis(to_axis(panel_range[2]) + pad)
		xlim_clip = if (any(is_width_outlier)) panel_range else NULL
		d$ci_a_draw = pmax(d$ci_lower, panel_range[1])
		d$ci_b_draw = pmin(d$ci_upper, panel_range[2])
		d$truncated_left = d$ci_lower < panel_range[1]
		d$truncated_right = d$ci_upper > panel_range[2]
		# The label sits over the estimate, or over the drawn segment's middle when there is no estimate.
		d$mid_x = ifelse(is.finite(d$estimate), d$estimate, from_axis((to_axis(d$ci_a_draw) + to_axis(d$ci_b_draw)) / 2))
		# Right expansion reserves panel room for the right-aligned
		# class/method label column (`x = Inf, hjust = 1` below) -- per user
		# request, 2026-08-21, originally much wider (`1.6`) than the old
		# numbers-only design needed, then cut to `0.5` (per user request,
		# 2026-08-24: "a lot of horizontal whitespace between the CI lines
		# and the labels") -- which turned out too aggressive and let the
		# label text overlap the CI line itself for longer labels (per user
		# report, 2026-08-25: "leave enough horizontal space so the line
		# doesn't write over the inference class name"). `0.9` is the
		# middle ground: still a real cut from `1.6`, but restores enough
		# margin for the label to clear the line. The panel's total width
		# already scales with label length independently
		# (`run_all_inference_plot_width_for_label_chars()`), so this
		# multiplier only controls how that already-scaled width splits
		# between the data-plotting area and the label margin, not whether
		# the label fits at all -- widening the plot (per-estimand, per user
		# request 2026-08-27) is what actually guarantees the label fits,
		# not this fraction.
		x_scale = if (use_log10) {
			ggplot2::scale_x_log10(expand = ggplot2::expansion(mult = c(0.35, 0.9)))
		} else {
			ggplot2::scale_x_continuous(expand = ggplot2::expansion(mult = c(0.35, 0.9)))
		}
		forest = ggplot2::ggplot(d, ggplot2::aes(y = y)) +
			ggplot2::geom_vline(xintercept = null_x, linetype = "dashed", color = "grey40") +
			ggplot2::geom_segment(
				ggplot2::aes(x = ci_a_draw, xend = ci_b_draw, yend = y, color = significant),
				linewidth = 1
			) +
			# "..." markers where a segment was clipped short of its real
			# `ci_lower`/`ci_upper` (see the `panel_range`/`truncated_left`/
			# `truncated_right` comment above) -- `data = subset(...)` so
			# these layers contribute no rows (and no phantom legend/axis
			# influence) when nothing was truncated.
			ggplot2::geom_text(
				data = d[d$truncated_right, , drop = FALSE],
				ggplot2::aes(x = ci_b_draw, label = "...", color = significant),
				hjust = 0, size = 2.6, fontface = "bold"
			) +
			ggplot2::geom_text(
				data = d[d$truncated_left, , drop = FALSE],
				ggplot2::aes(x = ci_a_draw, label = "...", color = significant),
				hjust = 1, size = 2.6, fontface = "bold"
			) +
			ggplot2::geom_point(
				data = d[is.finite(d$estimate), , drop = FALSE],
				ggplot2::aes(x = estimate, color = significant), size = 1.6
			) +
			# One combined "pval = ..., width = ..." label above the line --
			# see this estimand-loop's own `d$label_above`/`d$mid_x` comment
			# above for why (per user request, 2026-08-24).
			ggplot2::geom_text(
				ggplot2::aes(x = mid_x, y = y + 0.32, label = label_above, color = significant),
				hjust = 0.5, size = 2.2
			) +
			# Class/method label, right-aligned in a fixed column at the
			# panel's right edge (`x = Inf, hjust = 1`) -- per user request,
			# 2026-08-21: "move the model / function name labels back into
			# the main plot... align the labels on the right". Sitting at
			# each row's own `y` (not stacked above/below it) is what lets
			# row-to-row vertical spacing stay minimal.
			ggplot2::geom_text(
				ggplot2::aes(x = Inf, label = right_full_label, color = significant),
				hjust = 1, size = 2.6
			) +
			ggplot2::scale_color_manual(
				values = c(`TRUE` = "#1a7a3c", `FALSE` = "#888888"), guide = "none"
			) +
			# Minimal top/bottom padding -- per user request, 2026-08-21:
			# "reduce the vertical space between the ci lines as much as
			# possible". Row-to-row spacing itself is governed by the
			# plot's overall height relative to row count
			# (`run_all_inference_save_plots_pdf()`/the HTML embed height,
			# both shrunk to match), not by this expansion, which only
			# controls the panel's edge padding.
			# Additive (not multiplicative) expansion -- half a row's margin
			# on each side, in absolute data units (`y` is a 1..n_rows row
			# index, so `0.5` is exactly half a row) -- a multiplicative
			# `mult` expansion shrinks toward zero as `n_rows` grows small,
			# which clipped the bottommost row's label/point right at the
			# panel edge for small estimands; an additive margin stays the
			# same physical size regardless of row count, matching the
			# panel's own absolute-inches height below (`n_rows * ROW_
			# HEIGHT_IN` panel height + 1 full row of additive margin here
			# = exactly `(n_rows + 1) * ROW_HEIGHT_IN` inches per row,
			# self-consistent by construction).
			ggplot2::scale_y_continuous(breaks = NULL, expand = ggplot2::expansion(add = c(0.5, 0.5))) +
			x_scale +
			# Minimal title (just "95% CIs", per user request, 2026-08-20 --
			# not the earlier "XX% confidence intervals -- <estimand>",
			# which is now redundant with the x-axis label carrying the
			# estimand name), and no subtitle (the significance-color
			# explanation, removed per user request, 2026-08-20) or caption
			# (the letter+key design, removed per user request, 2026-08-21 --
			# labels are back in the plot itself now).
			ggplot2::labs(
				x = e_disp, y = NULL,
				title = sprintf("%g%% CIs (combined p = %s)", 100 * (1 - alpha), combined_str)
			) +
			ggplot2::theme_minimal() +
			ggplot2::theme(
				panel.grid.major.y = ggplot2::element_blank(),
				panel.grid.minor.y = ggplot2::element_blank(),
				plot.caption = ggplot2::element_text(hjust = 0, size = 7, lineheight = 1.2),
				plot.margin = ggplot2::margin(t = 5, r = 20, b = 5, l = 25, unit = "pt")
			)
		if (!is.null(xlim_clip)) {
			forest = forest + ggplot2::coord_cartesian(xlim = xlim_clip, clip = "on")
		}
		# Box-and-whisker subplot of the (method/type-collapsed) estimates
		# -- its own panel under the forest with a *free* x-axis (per user
		# request, 2026-08-21: the forest's wide right-hand label-column
		# expansion compressed the box to a sliver when it shared the
		# forest's axis), titled "Estimates", same x-axis label as the forest.
		# Same log10/linear choice as the forest so the two axes read alike.
		# Per user request, 2026-08-22, scaled to how many distinct estimates
		# there actually are (`box_d`'s own row count -- already collapsed
		# over method/type, one point per class/formula): a single estimate
		# skips this subplot entirely (`box = NULL` below -- it would just
		# duplicate the one dot the forest itself already shows), 2-5 shows
		# the dots alone (a box-and-whisker over that few points is a poor
		# summary), and only >5 overlays a box-and-whisker under the dots.
		#
		# Near-coincident points get the same treatment as a single estimate
		# -- skip the subplot entirely, rather than trying to visually
		# separate them (an earlier version jittered the points vertically;
		# per user request, 2026-08-27, "if there are so nearly-exactly-
		# coincident points, we should not show the estimate subplot
		# whatsoever" -- a jittered cluster of dots that are actually all
		# (near-)identical reads as real scatter that isn't there, which is
		# worse than showing nothing). "Coincident" is judged at the same
		# 3-significant-figure precision the pretty-print/HTML tables
		# already round `estimate` to (`run_all_inference_sigfig()`) -- two
		# points that would display as the same number in the table
		# shouldn't need a subplot to tell them apart visually either.
		n_est = nrow(box_d)
		n_distinct_est = length(unique(signif(box_d$estimate, 3L)))
		box = if (n_est >= 2L && n_distinct_est == n_est) {
			box_x_scale = if (use_log10) ggplot2::scale_x_log10() else ggplot2::scale_x_continuous()
			p = ggplot2::ggplot(box_d, ggplot2::aes(x = estimate, y = y, group = y))
			if (n_est > 5L) {
				# `outlier.shape = NA` -- every point is drawn once via the
				# `geom_point()` below; the boxplot's own default outlier
				# markers would otherwise double-draw them.
				p = p + ggplot2::geom_boxplot(
					orientation = "y", width = 0.6, outlier.shape = NA,
					color = "grey40", fill = "grey90"
				)
			}
			p +
				ggplot2::geom_point(size = 1.2, color = "grey30", alpha = 0.7) +
				box_x_scale +
				ggplot2::scale_y_continuous(breaks = NULL, limits = c(-0.5, 0.5), expand = c(0, 0)) +
				ggplot2::labs(x = e_disp, y = NULL, title = "Estimates") +
				ggplot2::theme_minimal() +
				ggplot2::theme(
					panel.grid.major.y = ggplot2::element_blank(),
					panel.grid.minor.y = ggplot2::element_blank(),
					plot.margin = ggplot2::margin(t = 5, r = 20, b = 5, l = 25, unit = "pt")
				)
		} else {
			NULL
		}
		# `right_full_label` (class/method, at the fixed right-edge column) is
		# the only text left that needs reserved *horizontal* panel room --
		# the p-value/width labels are centered on each segment now, not
		# flanking it, so they no longer factor into page/image width sizing.
		run_all_inference_stack_forest_and_box(forest, box, n_rows = nrow(d), max_label_chars = max(nchar(d$right_full_label)), has_boxplot = n_est > 5L)
	}), estimands)
}

#' Stacks one estimand's CI forest ggplot over its estimates box-and-whisker
#' ggplot as a single `gtable` grob (forest panel on top, box panel below,
#' left/right edges aligned via `rbind(..., size = "first")` so the two
#' x-axes line up even though they're free/independent). Uses only `grid`
#' and `gtable` (a hard dependency of `ggplot2`, so no new package) -- no
#' `patchwork`/`cowplot`. Panel heights are absolute inches, not "null"
#' units: the forest panel is `(max(n_rows, 1) + 1) *
#' EDI_INFERENCE_SUITE_CI_ROW_HEIGHT_IN` and the box panel is
#' `EDI_INFERENCE_SUITE_BOX_PANEL_HEIGHT_IN` (or
#' `EDI_INFERENCE_SUITE_DOTS_PANEL_HEIGHT_IN` when `has_boxplot = FALSE`),
#' so the box stays a thin strip and every forest row has a fixed height.
#' With `box = NULL` the forest grob alone is returned.
#'
#' The result is a grob, not a ggplot: draw it with
#' `run_all_inference_draw_plot()` (`grid.newpage()` + `grid.draw()` --
#' `print()` on a gtable only prints its layout table) or pass it to
#' `ggplot2::ggsave(plot = )`, which accepts grobs. Row count / longest
#' on-panel label (which `nrow(p$data)`/`p$data` used to supply for page
#' sizing) ride along as attributes `edi_n_rows` / `edi_max_label_chars`
#' -- read them via `run_all_inference_plot_n_rows()` /
#' `run_all_inference_plot_max_label_chars()`.
#'
#' @keywords internal
#' @noRd
run_all_inference_stack_forest_and_box = function(forest, box = NULL, n_rows, max_label_chars, has_boxplot = TRUE) {
	# ggplotGrob() renders text metrics immediately (unlike building a bare
	# ggplot object, which stays lazy until printed) -- it needs an active
	# graphics device to do that measurement, even though nothing is
	# actually drawn here. Most `run_all_inference()` calls never touch a
	# graphics device at all (the caller only wants the results table/JSON),
	# so without a device already open, R's auto-open kicks in -- which in
	# a non-interactive session means `grDevices::pdf(file = "Rplots.pdf")`,
	# leaving a stray, near-blank PDF in the working directory (per user
	# report, 2026-08-22). Open a real-but-file-less null device instead
	# whenever nothing is already open, and close only the device we opened
	# -- never touch one the caller already had open (e.g. for on-screen
	# `plots = TRUE` display).
	opened_null_device = is.null(grDevices::dev.list())
	if (opened_null_device) {
		grDevices::pdf(NULL)
		on.exit(grDevices::dev.off(), add = TRUE)
	}
	gf = ggplot2::ggplotGrob(forest)
	pf = gf$layout[gf$layout$name == "panel", , drop = FALSE]
	# Absolute inches, not a "null" weight -- see
	# `EDI_INFERENCE_SUITE_CI_ROW_HEIGHT_IN`'s own docs for why.
	# `+ 0.5` rows of breathing room (not row-count-scaled, so it never
	# distorts row-to-row spacing) -- the bare `n_rows * ROW_HEIGHT_IN`
	# panel occasionally clipped the bottommost row's label/point right at
	# the panel edge.
	# Panel spans `n_rows` data-units of row index plus the y-scale's own
	# `add = c(0.5, 0.5)` expansion (see that scale's own comment) = exactly
	# `n_rows + 1` row-heights -- matches this panel's absolute height
	# below 1-for-1, so every row (including the expansion margin) really
	# is `EDI_INFERENCE_SUITE_CI_ROW_HEIGHT_IN` inches tall.
	gf$heights[pf$t] = grid::unit((max(n_rows, 1L) + 1) * EDI_INFERENCE_SUITE_CI_ROW_HEIGHT_IN, "in")
	# `box = NULL` (per user request, 2026-08-22: a single-estimate estimand
	# skips the subplot entirely) -- the forest grob alone is the result,
	# no stacking.
	g = if (is.null(box)) {
		gf
	} else {
		gb = ggplot2::ggplotGrob(box)
		pb = gb$layout[gb$layout$name == "panel", , drop = FALSE]
		# Dots-only subplots (no `geom_boxplot()` layer, `has_boxplot = FALSE`
		# -- see `EDI_INFERENCE_SUITE_DOTS_PANEL_HEIGHT_IN`'s own docs) get a
		# shorter panel than a real box-and-whisker.
		box_panel_height_in = if (isTRUE(has_boxplot)) {
			EDI_INFERENCE_SUITE_BOX_PANEL_HEIGHT_IN
		} else {
			EDI_INFERENCE_SUITE_DOTS_PANEL_HEIGHT_IN
		}
		gb$heights[pb$t] = grid::unit(box_panel_height_in, "in")
		rbind(gf, gb, size = "first")
	}
	attr(g, "edi_n_rows") = as.integer(n_rows)
	attr(g, "edi_max_label_chars") = as.integer(max_label_chars)
	# Every row of `g` is now an absolute unit (inches, or `ggplot2`'s own
	# fixed-size title/axis/margin rows) -- none left as `"null"`, so `g`'s
	# true total height can be measured directly instead of estimated by a
	# separate formula (`run_all_inference_plot_height_in()` reads this back).
	attr(g, "edi_height_in") = as.numeric(grid::convertHeight(sum(g$heights), "in"))
	g
}

#' Draws one `run_all_inference_plot_ci_forest()` grob on the current
#' device (new page + `grid.draw()`; a gtable's `print()` method only
#' prints its layout table, it does not draw).
#'
#' @keywords internal
#' @noRd
run_all_inference_draw_plot = function(p) {
	grid::grid.newpage()
	grid::grid.draw(p)
	invisible(NULL)
}

#' Number of CI rows in one `run_all_inference_plot_ci_forest()` grob (the
#' `edi_n_rows` attribute set by `run_all_inference_stack_forest_and_box()`)
#' -- used for page/image height sizing.
#'
#' @keywords internal
#' @noRd
run_all_inference_plot_n_rows = function(p) {
	as.integer(attr(p, "edi_n_rows") %||% 0L)
}

#' Builds `run_all_inference()`'s visualization. `ci_forest` is a **named
#' list** of one forest+box grob per `estimand` (see
#' `run_all_inference_plot_ci_forest()`'s own docs -- split from a single
#' faceted plot, 2026-08-19, so every estimand gets its own
#' appropriately-sized page/image), or `list(ci_forest = list())` with a
#' `warning()` (not an error -- per-feature decision) if the optional
#' `ggplot2` dependency is not installed. (The former second visualization,
#' a standalone estimate number line, was folded into the CI forest plot as
#' a bottom box-and-whisker row -- per user request, 2026-08-21.)
#'
#' @keywords internal
#' @noRd
run_all_inference_build_plots = function(results_table, alpha) {
	if (!requireNamespace("ggplot2", quietly = TRUE)) {
		warning(
			"InferenceSuite$run_all_inference: the 'ggplot2' package is not installed -- ",
			"skipping plots (CI forest). Install 'ggplot2' to enable them.",
			call. = FALSE
		)
		return(list(ci_forest = list()))
	}
	list(ci_forest = run_all_inference_plot_ci_forest(results_table, alpha))
}

#' Longest text label actually drawn on one `run_all_inference_plot_ci_
#' forest()` grob (its `edi_max_label_chars` attribute, set from the
#' forest's `right_full_label` column by `run_all_inference_stack_
#' forest_and_box()`) -- used to size a plot's page/image width from its
#' real content instead of a flat constant, per user request, 2026-08-19
#' ("the PDFs don't have to be regular width size -- they can be cropped to
#' whatever the width truly is"). Returns `0L` if the attribute is absent.
#'
#' @keywords internal
#' @noRd
run_all_inference_plot_max_label_chars = function(p) {
	as.integer(attr(p, "edi_max_label_chars") %||% 0L)
}

#' True page height (inches) of one `run_all_inference_plot_ci_forest()`
#' grob -- its `edi_height_in` attribute, measured directly by
#' `run_all_inference_stack_forest_and_box()` via `grid::convertHeight()`
#' rather than estimated by a separate formula (an earlier design's
#' `"null"`-unit panel heights made the actual rendered height a moving
#' target that a formula could only approximate; every row is an absolute
#' unit now, so the true height is knowable exactly -- per user request,
#' 2026-08-22/23, "uniform vertical distances"/"the ci vertical space
#' should be the same for all images in the html"). Shared by the PDF
#' writer and the HTML embed so the two stay in step. Capped at 48in to
#' stay under `ggsave()`-style size sanity limits even for a single
#' very-large estimand.
#'
#' @keywords internal
#' @noRd
run_all_inference_plot_height_in = function(p) {
	min(48, as.numeric(attr(p, "edi_height_in") %||% 6))
}

#' Page/image width (inches) needed to fit the longest `right_full_label`
#' (class + method, e.g. `"KK Quantile (90%) Regr (bayes boot, %ile)"`) in
#' one estimand's CI forest plot without the right-hand label column
#' crowding the data area -- `3` inches base (data-plotting area) plus
#' `0.09` inches per label character (the right-hand label column), per
#' estimand independently (per user request, 2026-08-27: "if the class
#' label is too long, you have to increase the horizontal width. I don't
#' care if the horizontal width is different among different estimands" --
#' this replaced an earlier approach that instead ellipsis-truncated the CI
#' *line* to protect a fixed-width label column, which the same user report
#' called out as truncating too eagerly). Capped at 40in purely as a sanity
#' ceiling against `ggsave()`/PDF page-size limits -- ordinary combined
#' class+method labels are nowhere near the ~400 characters that would hit
#' it, so in practice this is "as wide as the label needs," not a real cap.
#'
#' @keywords internal
#' @noRd
run_all_inference_plot_width_for_label_chars = function(max_label_chars) {
	min(40, max(6, 3 + 0.09 * as.numeric(max_label_chars)))
}

#' Saves `run_all_inference()`'s CI forest plots to one timestamped
#' multi-page PDF (one page per estimand -- per user request, 2026-08-19,
#' "one PDF per estimand for CI"). A single `pdf()` device can't vary page
#' size page-to-page (all pages drawn through one `onefile = TRUE` device
#' share one page height/width), so when the \pkg{qpdf} package is
#' installed, each estimand's page is instead rendered to its own
#' correctly-sized single-page temp PDF (`ggplot2::ggsave()`, real content
#' sizing per page -- same per-page formula the HTML embed already uses,
#' `run_all_inference_plot_to_base64_png()`) and the pages are losslessly
#' concatenated with `qpdf::pdf_combine()`, which preserves each source
#' page's own `MediaBox` rather than re-rendering to a shared size (per
#' user request, 2026-08-25: "cropped to size... I don't care if each page
#' is a different size"). Falls back to the original shared-page-size
#' behavior (sized from the *largest* estimand's height/width, so no page
#' clips) when \pkg{qpdf} isn't installed. The former second PDF (the
#' standalone estimates number line) is gone -- per user request,
#' 2026-08-21, its box-and-whisker is now a row at the bottom of the CI
#' forest plot itself.
#'
#' @param plots `run_all_inference_build_plots()`'s return value
#'   (`list(ci_forest = <named list of ggplots, one per estimand>)`,
#'   possibly empty).
#' @param path File path for the PDF.
#' @return Invisibly, `NULL`. Skips writing the file if there's nothing
#'   plottable.
#'
#' @keywords internal
#' @noRd
run_all_inference_save_plots_pdf = function(plots, path) {
	if (length(plots$ci_forest) == 0L) return(invisible(NULL))
	if (requireNamespace("qpdf", quietly = TRUE)) {
		page_paths = character(length(plots$ci_forest))
		on.exit(unlink(page_paths[nzchar(page_paths)]), add = TRUE)
		for (i in seq_along(plots$ci_forest)) {
			p = plots$ci_forest[[i]]
			page_height = run_all_inference_plot_height_in(p)
			page_width = run_all_inference_plot_width_for_label_chars(run_all_inference_plot_max_label_chars(p))
			page_paths[i] = tempfile(fileext = ".pdf")
			grDevices::pdf(page_paths[i], width = page_width, height = page_height, onefile = FALSE)
			run_all_inference_draw_plot(p)
			grDevices::dev.off()
		}
		qpdf::pdf_combine(page_paths, output = path)
		return(invisible(NULL))
	}
	# One shared page height for the whole (multi-page) file -- the
	# largest true height among this file's estimands (see
	# `run_all_inference_plot_height_in()`'s own docs); a page for a
	# shorter estimand just leaves blank space below its own content
	# (absolute-unit panels never stretch to fill extra canvas), rather
	# than distorting that estimand's row spacing to fill the shared
	# page.
	height = max(vapply(plots$ci_forest, run_all_inference_plot_height_in, numeric(1L)))
	max_chars = max(vapply(plots$ci_forest, run_all_inference_plot_max_label_chars, integer(1L)))
	width = run_all_inference_plot_width_for_label_chars(max_chars)
	grDevices::pdf(path, width = width, height = height, onefile = TRUE)
	for (p in plots$ci_forest) run_all_inference_draw_plot(p)
	grDevices::dev.off()
	invisible(NULL)
}

#' Base64-PNG-encodes one ggplot object for inline embedding into the
#' self-contained HTML report (`run_all_inference_render_html()`) -- keeps
#' the HTML offline-renderable per the no-external-assets rule. Returns
#' `NULL` (not an error) if `plot` is `NULL` or `jsonlite` (used for
#' base64 encoding) is not installed.
#'
#' @keywords internal
#' @noRd
run_all_inference_plot_to_base64_png = function(plot, width = NULL, height = 6) {
	if (is.null(plot) || !requireNamespace("jsonlite", quietly = TRUE)) return(NULL)
	if (is.null(width)) {
		# Per-image sizing from real content (unlike a shared PDF page, each
		# HTML `<img>` is its own independent `ggsave()` call, so it can be
		# cropped to exactly what this one plot needs -- per user request,
		# 2026-08-19).
		width = run_all_inference_plot_width_for_label_chars(run_all_inference_plot_max_label_chars(plot))
	}
	tmp = tempfile(fileext = ".png")
	on.exit(unlink(tmp), add = TRUE)
	ggplot2::ggsave(tmp, plot = plot, width = width, height = height, dpi = 110, bg = "white")
	jsonlite::base64_enc(readBin(tmp, "raw", file.info(tmp)$size))
}

# Combines p-values `pvals` via the Cauchy combination test (CCT):
# `T = sum(w_i * tan((0.5 - p_i) * pi))`,
# `combined_pval = 0.5 - atan(T) / pi`. Its defining property -- the reason
# it backs `run_all_inference()`'s Combined Evidence Metric rather than
# Fisher's/Stouffer's/minP -- is that the combined p-value is
# asymptotically valid under \strong{arbitrary and unknown dependence}
# among the `p_i`, with no covariance matrix to estimate and no resampling
# to calibrate it; see `inference_suite_inspect.md`'s "Combined Evidence
# Metric" section for the full union-intersection-test rationale and
# interpretation caveat.
#
# This is a flat, non-group-aware combiner: `weights` is already the final
# per-`p_i` weight vector by the time it reaches here. The
# `"estimand_grouped"` two-stage combination (within-`estimand` CCT, then
# across-group CCT) is mathematically equivalent to one flat call with a
# particular closed-form weight vector (`w_i = 1 / (G * m_i)`), so no
# separate grouped-combiner code path exists -- the caller computes that
# vector and passes it in as `weights` (see TODO-15/16 in the plan doc).
#
# Deliberately does not clip `pvals` away from exactly 0/1 or guard the
# <2-usable-p-values degenerate case -- that hardening is
# `inference_suite_inspect.md -> TODO-17`, scoped separately from this
# formula implementation.
#
#'
#'
#'
#' @references Liu, Y. and Xie, J. (2020), "Cauchy combination test: a
#'   powerful test with analytic p-value calculation under arbitrary
#'   dependency structures," \emph{Journal of the American Statistical
#'   Association}, 115(529), 393-402.
#'
#' @param pvals Numeric vector of p-values to combine, each in `(0, 1)`.
#' @param weights Numeric vector the same length as `pvals`, or `NULL`
#'   (default) for equal weights `1 / length(pvals)`. Need not sum to 1 --
#'   renormalized internally so the effective weights always do.
#' @return The combined p-value, a numeric scalar in `(0, 1)`.
#'
#' Per-row weight under the `"estimand_grouped"` Combined Evidence policy:
#' equal weight across `estimand` groups, split evenly within each group --
#' `w_i = 1 / (G * m_i)` for usable rows (a successful p-value call and a finite
#' `pval`), where `G` is the number of distinct `estimand` values among
#' usable rows and `m_i` is the size of row `i`'s own group. `NA_real_` for
#' a row without a usable p-value, since it contributes nothing to the combined p-value.
#' Feeds `cct_combine_pvalues()`/`run_all_inference_combine_pvalues()` as the
#' `weights` argument. Returns all-`NA_real_` if there are no usable rows.
#'
#' @param results_table The wide view of `run_all_inference()` results (`run_all_inference_wide()`) with
#'   `status`, `pval`, and `estimand` columns.
#' @return A numeric vector the same length/order as the wide view's rows.
#'
#' Acronyms `inference_class_wordify()` treats as atomic tokens rather than
#' splitting letter-by-letter -- both when they stand alone inside an
#' otherwise all-caps run with no case transition to key off (e.g. the `KK`
#' in `KKGLMM`, or the `T`/`KK` in `AdjustedTKK`) and as a whitelist so a
#' *known* multi-letter acronym is never itself broken apart.
#'
#' @keywords internal
#' @noRd
EDI_INFERENCE_CLASS_ACRONYMS = c("GLMM", "CLMM", "IVWC", "KK14", "KK21", "KK", "OLS", "GEE", "CMH", "RD", "RR", "LWA", "PH", "KM", "T")

#' Response-family/cross-response-type name prefixes
#' `inference_class_short_label()` strips (after the shared `"Inference"`
#' prefix), matching the same vocabulary `infer_inference_response_types()`
#' (`inference_class_registry.R`) uses to *classify* a class by response
#' type -- but tuned for "what's a redundant prefix to a human reading a
#' results table," not for response-type regex matching, so this list is
#' deliberately its own copy rather than reused from that function (e.g.
#' `Bai` needs no entry here since `InferenceBaiAdjustedTKK14` already reads
#' fine as `Bai Adjusted T KK` without stripping anything first).
#'
#' @keywords internal
#' @noRd
EDI_INFERENCE_CLASS_PREFIXES = c("Contin", "Count", "Incidence", "Incid", "Ordinal", "Prop", "Survival", "All")

#' Splits an all-caps run with no internal case transition (e.g. `"KKGLMM"`,
#' or the `"TKK"` left over from `"AdjustedTKK"`) into its constituent
#' `EDI_INFERENCE_CLASS_ACRONYMS` tokens, greedily matching the longest
#' acronym at each position. A character with no acronym match at its
#' position falls through as its own single-character token.
#'
#' @keywords internal
#' @noRd
inference_class_split_caps_run = function(run) {
	out = character(0)
	i = 1L
	n = nchar(run)
	while (i <= n) {
		matched = FALSE
		for (a in EDI_INFERENCE_CLASS_ACRONYMS) {
			la = nchar(a)
			if (i + la - 1L <= n && substr(run, i, i + la - 1L) == a) {
				out = c(out, a); i = i + la; matched = TRUE; break
			}
		}
		if (!matched) { out = c(out, substr(run, i, i)); i = i + 1L }
	}
	out
}

#' Splits a `PascalCase`/acronym-bearing class-name remainder (post
#' `"Inference"`-and-prefix stripping, e.g. `"SimpleMeanDiff"`, `"KKGLMM"`,
#' `"BaiAdjustedTKK"`) into space-separated words for display. Two boundary
#' rules run first (standard camelCase splitting: lower-to-upper, and
#' acronym-to-capitalized-word), which alone resolves most cases (e.g.
#' `"KKMeanDiff"` -> `"KK Mean Diff"`); any leftover all-caps run with no
#' case transition at all (e.g. `"GLMM"` glued directly onto another
#' acronym, or `"TKK"`) is then split via
#' `inference_class_split_caps_run()`'s acronym dictionary, since case
#' patterns alone can't disambiguate that case.
#'
#' @keywords internal
#' @noRd
inference_class_wordify = function(label) {
	parts = strsplit(label, "(?<=[a-z])(?=[A-Z])|(?<=[A-Z])(?=[A-Z][a-z])", perl = TRUE)[[1]]
	words = character(0)
	for (p in parts) {
		# `[A-Z]{2,}[0-9]*` (not plain `[A-Z]{2,}`) so a digit-suffixed
		# acronym run (e.g. "TKK14" -- "T" and "KK14" glued together with
		# no case transition for the boundary regex above to catch) still
		# gets routed through the acronym splitter, not left as one fused
		# token. Found 2026-08-19 reverting the KK14/KK21-collapsing
		# short-circuit that had been masking this: without that
		# short-circuit, "BaiAdjustedTKK14" reached here and rendered as
		# "Bai Adjusted TKK14", no space before "KK14".
		if (grepl("^[A-Z]{2,}[0-9]*$", p) && !(p %in% EDI_INFERENCE_CLASS_ACRONYMS)) {
			words = c(words, inference_class_split_caps_run(p))
		} else {
			words = c(words, p)
		}
	}
	paste(words, collapse = " ")
}

#' Short, human-readable display label for inference class `name`: strips
#' the shared `"Inference"` prefix, strips one leading
#' `EDI_INFERENCE_CLASS_PREFIXES` response-family segment if present,
#' keeps any trailing `KK14`/`KK21` design-variant suffix as is (it is
#' deliberately not collapsed to a bare `KK`; see the comment in the
#' function body), then word-splits the remainder via
#' `inference_class_wordify()`. Falls back to
#' the `"Inference"`-stripped name alone (word-split) if no known prefix
#' matches, rather than guessing at an unfamiliar naming convention. Purely
#' cosmetic: never touches `wide$inference_class` itself, which
#' stays the real, `EDI::`-resolvable class name for programmatic use.
#'
#' @keywords internal
#' @noRd
# Short display form of a `Design` class name (`class(des_obj)[[1L]]`,
# e.g. `"DesignSeqOneByOneKK21"`), used wherever `run_all_inference()`
# reports the design being fit (`print.EDIInferenceSuiteResults()`'s
# summary line, the HTML report header) -- per user request, 2026-08-19:
# `"DesignSeqOneByOneKK21"` -> `"KK21 Seq (one by one)"`, not the raw class
# name. Only the `"SeqOneByOne"`/`"Fixed"` family prefixes are recognized
# (the two design families this package actually has); anything else falls
# back to the class name with just `"Design"` stripped, matching this
# file's established "unknown input degrades gracefully, never errors"
# convention rather than guessing at an unfamiliar naming scheme.
#
#' @keywords internal
#' @noRd
design_class_short_label = function(name) {
	rest = sub("^Design", "", name)
	if (startsWith(rest, "SeqOneByOne")) {
		algo = substring(rest, nchar("SeqOneByOne") + 1L)
		return(sprintf("%s Seq (one by one)", algo))
	}
	if (startsWith(rest, "Fixed")) {
		algo = substring(rest, nchar("Fixed") + 1L)
		return(sprintf("%s Fixed", algo))
	}
	# Fallback for names with no recognized `"SeqOneByOne"`/`"Fixed"` prefix
	# (e.g. `"ObservationalDesignBlocks"`, which doesn't even start with
	# "Design") -- per user request, 2026-08-21: this was previously
	# returning the raw, unformatted class name unchanged. Word-splits on
	# camelCase boundaries the same way `inference_class_short_label()`
	# does via `inference_class_wordify()`, e.g. `"ObservationalDesignBlocks"`
	# -> `"Observational Design Blocks"`.
	label = inference_class_wordify(rest)
	# "Blocks" -> "Blocking" (per user request, 2026-08-21) -- matches the
	# terminology `DesignFixedBlocking`'s own pretty name already uses
	# ("Blocking Fixed"), so the observational analog reads consistently
	# ("Observational Design Blocking") instead of the noun form.
	label = sub("\\bBlocks\\b", "Blocking", label)
	label
}

#' Short display label for an inference class
#'
#' @param name Inference class name (character), e.g. \code{"InferenceContinOLS"}.
#' @param tau Quantile level for a quantile-regression class's display label
#'   (e.g. `"InferenceContinQuantileRegr"`, `"InferenceContinKKQuantileRegrOneLik"`
#'   -- every concrete class whose wordified label contains the bare word
#'   "Quantile" is tagged the `"quantile_regression_effect"` estimand, so this
#'   is safe as an unconditional word-level substitution rather than a
#'   per-class allowlist). `NA_real_` (default) or `0.5` renders "Quantile"
#'   as "Median" (e.g. "KK Quantile Regr" -> "KK Median Regr"); any other
#'   value renders it as "Quantile (<tau*100>%)" (e.g. "Quantile (90%) Regr")
#'   so the actual tested quantile is visible when more than one might be
#'   compared -- mirrors `estimand_short_label()`'s own tau handling (per
#'   user request, 2026-08-27: same rewording, now applied to the inference
#'   *class* name, not just the estimand label).
#' @keywords internal
inference_class_short_label = function(name, tau = NA_real_) {
	rest = sub("^Inference", "", name)
	for (p in EDI_INFERENCE_CLASS_PREFIXES) {
		if (startsWith(rest, p)) { rest = substring(rest, nchar(p) + 1L); break }
	}
	# "Simple" (e.g. the leftover from InferenceAllSimpleAverageDiff after "All"
	# is stripped above) carries no information once the response-family
	# prefix is already gone -- every remaining class name in this family is
	# implicitly "simple" relative to its KK/GEE/GLMM-adjusted counterparts.
	if (startsWith(rest, "Simple")) rest = substring(rest, nchar("Simple") + 1L)
	# Deliberately NOT collapsing a trailing KK14/KK21 suffix (e.g.
	# BaiAdjustedTKK14/BaiAdjustedTKK21) to a bare "KK" -- reverted
	# 2026-08-19 per user correction: the two design variants are only
	# guaranteed not to co-occur *within a single InferenceSuite table*
	# (mutually exclusive per design), which does not hold once results
	# from two different runs/designs are compared side by side (saved
	# JSON, two terminal sessions, etc.) -- collapsing the distinction
	# there would silently make a KK14 result and a KK21 result look
	# identical. KK14/KK21 are genuinely different designs; keep the
	# distinction in the display name unconditionally.
	# "OneLik" carries no information once IVWC classes are excluded from
	# InferenceSuite discovery entirely (2026-08-19) -- every remaining
	# KK-family class in the suite is implicitly "one likelihood," so this
	# suffix is pure noise here; a class actually named *IVWC still says so
	# (that word is never stripped).
	rest = sub("OneLik$", "", rest)
	words = strsplit(inference_class_wordify(rest), " ", fixed = TRUE)[[1]]
	# "Mean" -> "Avg" (per user request, 2026-08-24): the class-name
	# word "Mean" (e.g. "SimpleMeanDiff") reads as if it names the same
	# thing as the "mean_difference" *estimand* -- but a class name
	# describes its estimator, not its estimand, and those are not the
	# same kind of claim (a class could target the mean_difference estimand
	# via a non-mean-based estimator). "Avg" avoids that false
	# equivalence while still being immediately readable ("Average" is
	# shortened to "Avg" too).
	# "KM" -> "Kaplan-Meier" (per user request, 2026-08-24): the bare
	# acronym reads as unclear/ambiguous on its own (unlike KK/OLS/GEE/etc,
	# which are unambiguous within this package's vocabulary), so it's
	# spelled out in full rather than just correctly grouped.
	word_abbrev = c(Binomial = "Binom", Identity = "Ident", Mean = "Avg", Average = "Avg", KM = "Kaplan-Meier", Inflated = "Infl", Hurdle = "Hurd")
	words = ifelse(words %in% names(word_abbrev), word_abbrev[words], words)
	# "Nurminen" dropped entirely (not abbreviated) from
	# InferenceIncidMiettinenNurminenRiskDiff-style names, per user request
	# (2026-08-19) -- "Miettinen" alone is unambiguous within this package.
	# "Test" dropped the same way from *JonckheereTerpstraTest/*PairedSignTest
	# (per user request, 2026-08-24) -- both are already unambiguous named
	# tests without it ("Jonckheere Terpstra", "Paired Sign"), and it was
	# the only thing forcing an otherwise-clean 2-word wrap onto 3 words.
	words = words[!(words %in% c("Nurminen", "Test"))]
	# "Quantile" -> "Median" at tau = 0.5 (the default), "Quantile (<tau*100>%)"
	# otherwise -- per user request, 2026-08-27, mirroring
	# `estimand_short_label()`'s own tau-aware "quantile_regression_effect"
	# handling. Word-level substitution (not a whole-label special case)
	# because "Quantile" only ever appears as one token among others here
	# ("KK Quantile Regr", "Quantile Regr"), and every class it appears in is
	# a quantile-regression estimator (see this function's `@param tau` doc).
	if ("Quantile" %in% words) {
		tau_num = suppressWarnings(as.numeric(tau))[1]
		words[words == "Quantile"] = if (is.na(tau_num) || isTRUE(all.equal(tau_num, 0.5))) {
			"Median"
		} else {
			sprintf("Quantile (%g%%)", tau_num * 100)
		}
	}
	label = paste(words, collapse = " ")
	# "Diff" -> "\u0394" everywhere in the label (generalized 2026-08-20 from an
	# earlier "Mean Diff"-only override, per user request: "everywhere in
	# pretty print that says 'Diff' should be '\u0394' instead"), e.g. "Mean
	# Diff" -> "Mean \u0394", "G Comp Risk Diff" -> "G Comp Risk \u0394".
	label = gsub("\\bDiff\\b", "\u0394", label)
	# "Log Regr" -> "Logist Regr" (InferenceIncidLogRegr specifically, per
	# user request, 2026-08-21) -- an exact-label override, not a general
	# "Log"->"Logist" word rule: "Log Binomial"/"Log Rank" (InferenceIncid
	# LogBinomial/InferenceSurvivalLogRank) are unrelated models (log-link
	# binomial regression, the log-rank test) where "Logist" would be
	# actively wrong, not just imprecise.
	if (identical(label, "Log Regr")) label = "Logist Regr"
	label
}

#' Short display form of an `estimand` registry value: underscores to
#' spaces, then a small fixed set of word abbreviations
#' (`difference`->`diff`, `stochastic`->`stoch`, `superiority`->`super`).
#' `NA_character_` passes through unchanged. Purely cosmetic, like
#' `inference_class_short_label()` -- never touches
#' `wide$estimand` itself, which stays the canonical registry
#' string used for `"estimand_grouped"` weighting/grouping logic.
#'
#' @keywords internal
#' @noRd
estimand_short_label = function(estimand, tau = NA_real_) {
	tau = rep_len(as.numeric(tau), length(estimand))
	vapply(seq_along(estimand), function(i) {
		e = estimand[[i]]
		tau_i = tau[[i]]
		if (is.na(e)) return(NA_character_)
		# No "RD" special case: risk difference (incidence) was merged into
		# the shared "mean_difference" estimand tag (per user request,
		# 2026-08-21 -- "they're the same [formula]... merge them and call
		# them 'mean diff'": a difference of binary-response means literally
		# is a risk difference, so grouping RD-tagged classes with
		# continuous mean-difference classes in the Combined Evidence Metric
		# is now correct, not a scale mismatch) -- falls through to the
		# generic "difference" -> "diff" handling below, giving "mean diff"
		# for every one of them. EDI_INFERENCE_ESTIMAND_TAGS
		# (inference_class_registry.R) no longer emits "RD" at all.
		if (identical(e, "RR")) return("risk ratio")
		if (identical(e, "hodges_lehmann_shift")) return("HL shift")
		# "quantile regression effect" -> "median effect" at the default tau =
		# 0.5, "quantile (<tau*100>%ile)" otherwise (per user request,
		# 2026-08-26: distinguish which quantile was actually tested, in case
		# more than one gets compared) -- a whole-string special case, like
		# "RR"/"hodges_lehmann_shift" above, not a generic word substitution:
		# the tau-dependent wording only makes sense for this one estimand tag.
		# No trailing "effect" in the tau!=0.5 form (unlike "median effect") --
		# "quantile (90%ile) effect" (24 chars) hard-truncated the 2-line
		# wrap's 10-char-capped second line to "(90%ile) e", losing "ffect";
		# "quantile (90%ile)" alone wraps cleanly as "quantile" / "(90%ile)"
		# and "effect" is redundant once the quantile is already named.
		if (identical(e, "quantile_regression_effect")) {
			if (is.na(tau_i) || isTRUE(all.equal(tau_i, 0.5))) return("median effect")
			return(sprintf("quantile (%g%%ile)", tau_i * 100))
		}
		s = gsub("log_odds", "logodds", e, fixed = TRUE)
		s = gsub("_", " ", s, fixed = TRUE)
		s = gsub("difference", "diff", s, fixed = TRUE)
		s = gsub("stochastic", "stoch", s, fixed = TRUE)
		s = gsub("superiority", "super", s, fixed = TRUE)
		s = gsub("conditional", "cond", s, fixed = TRUE)
		# Per user request, 2026-08-24: "proportional" -> "prop",
		# "continuation" -> "cont" (only ever seen as "continuation ratio",
		# the continuation-ratio ordinal model family) -- both are long
		# single words that otherwise force estimand cells like "logodds
		# partial proportional"/"logodds continuation ratio" to overflow the
		# 2-line wrap.
		s = gsub("proportional", "prop", s, fixed = TRUE)
		s = gsub("continuation", "cont", s, fixed = TRUE)
		# "restricted" -> "restr" (per user request, 2026-08-26; only ever
		# seen in "restricted mean survival time diff", the RMST estimand),
		# same long-single-word-overflows-the-wrap rationale as
		# "proportional"/"continuation" above.
		s = gsub("restricted", "restr", s, fixed = TRUE)
		# Unambiguous within this package's estimand vocabulary without the
		# trailing noun (per user request, 2026-08-19): "logodds ratio ..."
		# is always the log-odds-ratio scale, and "probit effect ..." is
		# always the probit-index scale -- no other estimand family uses
		# either word, so dropping them loses no information here.
		s = gsub("logodds ratio", "logodds", s, fixed = TRUE)
		# "adjacent category" -> "adj cat" (per user request, 2026-08-24): the
		# unabbreviated form let the live/print table's 2-line-wrapped
		# `estimand` cell truncate line 2 to "adjacent c", losing "ategory"
		# off the end -- "adj cat" fits within the wrap's char cap intact.
		s = gsub("adjacent category", "adj cat", s, fixed = TRUE)
		s = gsub("probit effect", "probit", s, fixed = TRUE)
		# "logit_effect_proportion_mean_conditional" (`InferencePropKKGLMM`,
		# the only class using this tag) -> "logit effect" -- per user
		# request, 2026-08-24: "proportion mean" was pure noise (this
		# package has no other "logit effect ..." estimand to distinguish
		# it from) and, worse, made the live/print table's 2-line-wrapped
		# `estimand` cell (5 words at a 10-char column cap) overflow on
		# line 1 (`"logit effect"`, uncapped) and lose "mean cond" entirely
		# off a hard-truncated line 2. Two words fits the wrap cleanly:
		# "logit" / "effect".
		s = gsub("logit effect proportion mean cond", "logit effect", s, fixed = TRUE)
		# "diff" -> "\u0394" everywhere (per user request, 2026-08-20, matching
		# `inference_class_short_label()`'s equivalent "Diff" -> "\u0394" rule),
		# e.g. "median diff" -> "median \u0394".
		s = gsub("\\bdiff\\b", "\u0394", s)
		s
	}, character(1L), USE.NAMES = FALSE)
}

#' Short display form for a vector of `cov_model` values (deparsed formula
#' strings, or `NA`): the treatment-only (`"~1"`) and all-covariates
#' (`"~.""`) sentinels are shown as-is; every other distinct formula string
#' is assigned a letter (`"(A)"`, `"(B)"`, ...) in first-encountered order,
#' with the full mapping returned separately as `key` so the caller can
#' print a legend once rather than repeating long formula strings on every
#' row. `NA` displays as an empty string (blank), unlike every other
#' display column in `run_all_inference_format_pretty_table()`, which use
#' the literal string `"NA"` -- `cov_model` is blank specifically because a
#' missing value here means "no formula applies to this class" (e.g.
#' `SimpleMeanDiff`), a structurally different fact than "this class has a
#' formula but the value came back missing," so it reads better as an
#' absence than as an explicit `NA`.
#'
#' @param cov_models Character vector (may contain `NA`) of deparsed
#'   formula strings, e.g. `wide$cov_model`.
#' @return `list(disp = <character vector, same length as cov_models>, key
#'   = <named character vector: formula string -> letter>)`.
#'
#' @keywords internal
#' @noRd
cov_model_display = function(cov_models) {
	key = character(0)
	disp = character(length(cov_models))
	sentinels = c("~1", "~.")
	for (i in seq_along(cov_models)) {
		f = cov_models[[i]]
		if (is.na(f)) { disp[[i]] = ""; next }
		if (f %in% sentinels) { disp[[i]] = f; next }
		if (!(f %in% names(key))) {
			key[f] = LETTERS[length(key) + 1L]
		}
		disp[[i]] = sprintf("(%s)", key[[f]])
	}
	list(disp = disp, key = key)
}

#' Rounds `x` to `n` significant figures and formats as a fixed-point
#' string by default (used for e.g. the `weight` column, whose values are
#' always in `(0, 1]` and read more naturally as `"0.031"` than
#' `"3.1e-02"`), or compact scientific notation when `scientific = TRUE`
#' (used for `pval`, where fixed-point at 3 significant figures would
#' otherwise force long strings like `"0.0000120"` for a small p-value).
#' `NA` passes through as the string `"NA"` either way.
#'
#' Falls back to scientific notation even when `scientific = FALSE`, once a
#' value is close enough to zero that fixed-point would need an
#' unreasonable number of decimal places -- per user request, 2026-08-23: a
#' near-zero `ci_lower` (a genuine, if numerically tiny, randomization-test CI
#' bound) rendered as `"-0.00000000433"` in the live table (and, sharing
#' this same helper, identically in `print()`/HTML): `d` below grows
#' without bound as `v -> 0` at a fixed significant-figure count, so
#' nothing capped how many decimal places fixed-point format was allowed to
#' use. `est`/`se`/`ci_lower`/`ci_upper`/`weight` are the affected columns (`pval`
#' already always requests `scientific = TRUE`).
#'
#' @param scientific If `TRUE`, format as `<mantissa>e<exponent>` (e.g.
#'   `"1.2e-05"`) instead of fixed-point.
#'
#' @keywords internal
#' @noRd
run_all_inference_sigfig = function(x, n = 2L, scientific = FALSE) {
	vapply(x, function(v) {
		if (is.na(v)) return("NA")
		if (v == 0) return(if (scientific) "0e+00" else "0.0")
		if (scientific) return(formatC(v, digits = n - 1L, format = "e"))
		d = n - 1L - floor(log10(abs(v)))
		if (d > 6L) return(formatC(v, digits = n - 1L, format = "e"))
		formatC(round(v, d), digits = max(d, 0L), format = "f")
	}, character(1L), USE.NAMES = FALSE)
}

#' Builds the single shared display representation both
#' `run_all_inference_format_pretty_table()` (text/screen) and
#' `run_all_inference_format_html_table()` (HTML report) render from --
#' guarantees the two surfaces show identical row order and identical
#' per-cell display strings, since neither computes its own version of
#' either. Rows sorted by (real, underscored) `estimand`; every display-only
#' transform used by both renderers is applied here once: `inference_class`
#' via `inference_class_short_label()`, `estimand` via
#' `estimand_short_label()`, `cov_model` via `cov_model_display()`,
#' `estimate`/`se`/`ci_lower`/`ci_upper`/`weight` via `run_all_inference_sigfig()`
#' (3 significant figures, fixed-point; 2 for `weight`), `pval` via the same
#' helper with `scientific = TRUE` (fixed-point at 3 significant figures
#' would otherwise force long strings like `"0.0000120"` for small
#' p-values). Never mutates the wide view itself. `NA`/`NA_real_`/
#' `NA_character_` all display as the literal string `"NA"` (except
#' `cov_model`, which displays blank -- see `cov_model_display()`).
#'
#' @param results_table The wide view of `run_all_inference()` results (`run_all_inference_wide()`).
#' @return `NULL` if the wide view has zero rows, else
#'   `list(tbl = <results_table, sorted>, display = <data.frame, same
#'   sorted row order, all-character display columns>, cov_key = <named
#'   character vector: formula string -> letter, possibly empty>)`.
#'
#' @keywords internal
#' @noRd
run_all_inference_build_display_table = function(results_table) {
	tbl = results_table
	if (nrow(tbl) == 0L) return(NULL)
	ord = order(tbl$estimand, tbl$inference_class, na.last = TRUE)
	tbl = tbl[ord, , drop = FALSE]
	# DECISION-v1.1.0-TODO-294x: the resolved se / df of each row (the wide view's `se_df` attribute),
	# in the sorted order, for the key printed under the table.
	se_df = attr(results_table, "se_df", exact = TRUE)
	se_df_key = run_all_inference_se_df_key(tbl, if (length(se_df) == nrow(results_table)) se_df[ord] else NULL)

	# Defaults TRUE for any the wide view built before this attribute
	# existed (e.g. a saved/reloaded JSON round-trip) -- see
	# `InferenceSuite$run_all_inference(compute_conf_intervals = ...)`.
	compute_conf_intervals = isTRUE(attr(results_table, "compute_conf_intervals") %||% TRUE)

	cov = cov_model_display(tbl$cov_model)
	na_chr = function(x) ifelse(is.na(x), "NA", x)

	pval_disp = na_chr(run_all_inference_side_label(tbl$pval_status, tbl$request))

	display = data.frame(
		`inference class` = mapply(inference_class_short_label, tbl$inference_class, tbl$tau, USE.NAMES = FALSE),
		`cov mod`          = cov$disp,
		estimand           = na_chr(estimand_short_label(tbl$estimand, tbl$tau)),
		est                = run_all_inference_sigfig(tbl$estimate, 3L),
		se                 = run_all_inference_sigfig(tbl$se, 3L),
		check.names = FALSE, stringsAsFactors = FALSE
	)
	if (compute_conf_intervals) {
		ci_disp = na_chr(run_all_inference_side_label(tbl$ci_status, tbl$request))
		# `ci method (if different)` only displays when it actually differs
		# from `pval method` (per user request, 2026-08-24, reversing which
		# side is unconditional vs. "if different") -- blank, not "NA", when
		# it matches (the usual case) or when it's genuinely `NA`.
		ci_disp[ci_disp == pval_disp] = ""
		display[["ci_lower"]] = run_all_inference_sigfig(tbl$ci_lower, 3L)
		display[["ci_upper"]] = run_all_inference_sigfig(tbl$ci_upper, 3L)
		display[["pval"]] = run_all_inference_sigfig(tbl$pval, 3L, scientific = TRUE)
		display[["pval method"]] = pval_disp
		display[["ci method (if different)"]] = ci_disp
		# `ci method (if different)` only earns a column at all when at least
		# one row actually has something to show there -- per user request,
		# 2026-08-23 (originally for the mirror-image `pval method (if
		# different)` column, before the 2026-08-24 request swapped which
		# side carries the qualifier): a column that's blank on every single
		# row (the common case: `ci_status` almost always matches
		# `pval_status`) is dead weight on both the text and HTML tables,
		# which share this `display` (that's the whole point of building it
		# once, here).
		if (!any(nzchar(display[["ci method (if different)"]]))) {
			display[["ci method (if different)"]] = NULL
		}
	} else {
		# CI computation was skipped entirely for this run (per user request,
		# 2026-08-24: `compute_conf_intervals = FALSE` speeds up
		# `run_all_inference()` runs by never invoking the CI bisection
		# machinery at all) -- `ci_lower`/`ci_upper`/`ci_status` are always `NA` on
		# every row, so omit them entirely rather than showing three
		# permanently-blank columns.
		display[["pval"]] = run_all_inference_sigfig(tbl$pval, 3L, scientific = TRUE)
		display[["pval method"]] = pval_disp
	}
	display[["weight"]] = run_all_inference_sigfig(tbl$weight, 2L)
	display[["weight"]][run_all_inference_excluded_rows(tbl)] = "excl"
	display[["status"]] = tbl$status

	list(tbl = tbl, display = display, cov_key = cov$key, se_df_key = se_df_key,
		exclusion_key = run_all_inference_exclusion_key_lines(tbl))
}

#' Renders the wide view as an aligned, left-justified text table for
#' `print.EDIInferenceSuiteResults()`, from the shared display built by
#' `run_all_inference_build_display_table()`: a double-rule (`=`) under the
#' header, a single rule (`-`) between `estimand` groups and once more at
#' the bottom, and a `cov_model` letter-key legend appended after the table
#' when non-empty -- see `run_all_inference_build_display_table()`'s own
#' documentation for the per-column display transforms, which this function
#' does not duplicate.
#'
#' @param results_table The wide view of `run_all_inference()` results (`run_all_inference_wide()`).
#' @return A character vector, one table line per element (plus a blank
#'   line and legend lines at the end if any `cov_model` value needed a
#'   letter key). `"(no rows)"` if the wide view has zero rows.
#'
#' @keywords internal
#' @noRd
run_all_inference_format_pretty_table = function(results_table) {
	built = run_all_inference_build_display_table(results_table)
	if (is.null(built)) return("(no rows)")
	tbl = built$tbl; display = built$display; cov_key = built$cov_key

	headers = names(display)

	# Wrapped-cell table (per user request, 2026-08-19: "imagine a row is
	# actually two rows but each cell is wrapped -- the row length is not
	# wrapped") -- shares `run_all_inference_fmt_wrapped_row()`/the fixed
	# `EDI_INFERENCE_SUITE_TABLE_COL_WIDTH_CAPS` with the live table
	# (`run_all_inference_build_live_table_header()`/`run_all_inference_
	# print_row()`), so the two stay visually identical.
	header_lines = run_all_inference_fmt_wrapped_row(headers, headers)
	total_width = max(nchar(header_lines))
	lines = c(header_lines, strrep("=", total_width))
	# Single-line rows (per user request, 2026-08-25) when CIs were skipped
	# for this run -- `ci_lower` (and its sibling CI columns) only appear in
	# `display`/`headers` when `compute_conf_intervals = TRUE`; the header
	# itself keeps wrapping normally either way.
	single_line = !("ci_lower" %in% headers)
	prev_estimand = NULL
	for (i in seq_len(nrow(display))) {
		if (!is.null(prev_estimand) && !identical(tbl$estimand[[i]], prev_estimand)) {
			lines = c(lines, strrep("-", total_width))
		}
		vals = as.character(display[i, ])
		lines = c(lines, run_all_inference_fmt_wrapped_row(vals, headers, single_line = single_line))
		prev_estimand = tbl$estimand[[i]]
	}
	lines = c(lines, strrep("-", total_width))

	if (length(cov_key) > 0L) {
		lines = c(lines, "", "Cov mod key:")
		for (f in names(cov_key)) {
			lines = c(lines, sprintf('  (%s)  "%s"', cov_key[[f]], f))
		}
	}
	if (length(built$exclusion_key)) {
		lines = c(lines, "", paste0(EDI_INFERENCE_SUITE_EXCLUSION_KEY_HEADING, ":"), paste0("  ", built$exclusion_key))
	}
	c(lines, run_all_inference_se_df_key_lines(built$se_df_key))
}

#' Renders the wide view as an HTML `<table>` for
#' `run_all_inference()`'s `html = TRUE` report, from the exact same shared
#' display (`run_all_inference_build_display_table()`) and row order
#' `run_all_inference_format_pretty_table()` renders as text -- same
#' `estimand` sort, same per-column abbreviations/formatting, same
#' `cov_model` letter key. The visual equivalent of the text renderer's
#' rules: the first row of each new `estimand` group (after the first) gets
#' CSS class `group-start` (a top border, via `table.results
#' tr.group-start td` in `run_all_inference_render_html()`'s `<style>`)
#' mirroring the single `-` rule between groups in the text version; the
#' header/bottom rules are plain CSS on `table.results th`/the table's own
#' border, needing no per-row class. Every cell is HTML-escaped via
#' `htmltools_escape_or_identity()`. Returns `list(table_html, key_html)` --
#' `key_html` is `""` when no `cov_model` letter key was needed, matching
#' the text renderer's "omit the legend entirely" behavior.
#'
#' @param results_table The wide view of `run_all_inference()` results (`run_all_inference_wide()`).
#' @return `list(table_html = <character(1)>, key_html = <character(1)>)`.
#'   `table_html` is a `"(no rows)"` `<p>` and `key_html` is `""` if
#'   the wide view has zero rows.
#'
#' @keywords internal
#' @noRd
run_all_inference_format_html_table = function(results_table) {
	built = run_all_inference_build_display_table(results_table)
	if (is.null(built)) return(list(table_html = "<p>(no rows)</p>", key_html = ""))
	tbl = built$tbl; display = built$display; cov_key = built$cov_key

	esc = function(x) htmltools_escape_or_identity(as.character(x))
	# Never wraps (per user request, 2026-08-25, extending the 2026-08-24
	# `compute_conf_intervals = FALSE` case to `TRUE` as well: single-line
	# rows in the HTML table regardless) -- the whole point of the
	# fixed-width `<br>` 2-line wrap the live/print tables use is to keep a
	# narrow terminal-width column readable; an HTML table has no such
	# constraint, so every cell just renders on one line unconditionally.
	wrap_html = esc
	header_html = paste0("<th>", wrap_html(names(display)), "</th>", collapse = "")
	group_starts = vapply(seq_len(nrow(display)), function(i) {
		i > 1L && !identical(tbl$estimand[[i]], tbl$estimand[[i - 1L]])
	}, logical(1L))
	row_html = vapply(seq_len(nrow(display)), function(i) {
		group_start = group_starts[[i]]
		cls = paste(c(
			paste0("status-", tbl$status[[i]]),
			if (group_start) "group-start"
		), collapse = " ")
		cells = paste0("<td>", wrap_html(display[i, ]), "</td>", collapse = "")
		sprintf('<tr class="%s">%s</tr>', cls, cells)
	}, character(1L))
	table_html = sprintf(
		'<table class="results">\n<thead><tr>%s</tr></thead>\n<tbody>\n%s\n</tbody>\n</table>',
		header_html, paste(row_html, collapse = "\n")
	)

	key_html = if (length(cov_key) > 0L) {
		items = vapply(names(cov_key), function(f) {
			sprintf("<li>(%s)&nbsp;&nbsp;<code>%s</code></li>", esc(cov_key[[f]]), esc(f))
		}, character(1L), USE.NAMES = FALSE)
		sprintf("<h2>Cov mod key</h2>\n<ul>\n%s\n</ul>", paste(items, collapse = "\n"))
	} else {
		""
	}
	if (length(built$exclusion_key)) {
		key_html = paste0(key_html, if (nzchar(key_html)) "\n", sprintf("<h2>%s</h2>\n<ul>\n%s\n</ul>", EDI_INFERENCE_SUITE_EXCLUSION_KEY_HEADING,
			paste0("<li>", esc(built$exclusion_key), "</li>", collapse = "\n")))
	}
	# DECISION-v1.1.0-TODO-294x: the se / df key, after the cov mod key (same content as the text key).
	se_df_key = built$se_df_key
	if (length(se_df_key) > 0L) {
		# One table row per entry, one cell per field kind, so the se, df and reference fields line up.
		cols = run_all_inference_se_df_key_columns(se_df_key)
		items = vapply(seq_along(se_df_key), function(i) {
			cells = paste0("<td><code>", esc(cols$fields[i, ]), "</code></td>", collapse = "")
			sprintf("<tr><td>%s</td>%s</tr>", esc(cols$label_col[[i]]), cells)
		}, character(1L))
		key_html = paste0(key_html, if (nzchar(key_html)) "\n", sprintf("<h2>SE / df key</h2>\n<table class=\"se-df-key\">\n%s\n</table>", paste(items, collapse = "\n")))
	}
	list(table_html = table_html, key_html = key_html)
}

#' Columns of the wide view of `run_all_inference()` results, in order:
#' one row per class x formula x estimand x
#' estimate type x request. `status` is the task's overall status (`timeout`
#' when any call timed out, else the estimate call's status), `pval_status` /
#' `ci_status` those of the p-value / CI calls (`NA` when not made), `family`
#' the request's procedure family, `message` / `warnings` / `secs` collect the
#' task's calls, and `regime` / `n_eff` / the `measured_*` columns / `weight` /
#' `combined_evidence_exclusion` come from its estimate row.
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_WIDE_COLUMNS = c(
	"inference_class", "response_type", "design_family", "likelihood_tier", "cov_model", "estimand", "tau",
	"estimate_type", "request", "family", "estimate", "se", "pval", "pval_status", "ci_lower", "ci_upper", "ci_status",
	"status", "message", "warnings", "secs", "regime", "n_eff", EDI_INFERENCE_SUITE_MEASURED_COLUMNS,
	"combined_evidence_exclusion", "weight"
)

#' The task each long row belongs to: rows with the same class, formula,
#' estimand, tau, estimate type and request form one task, a new one starting
#' at each estimate row (so two tasks that differ only in an ignored formula
#' stay apart). Returns an integer group id per row, numbered in order of
#' first appearance.
#' @keywords internal
#' @noRd
run_all_inference_long_task_ids = function(long) {
	n = nrow(long)
	if (!n) return(integer())
	key = paste(long$inference_class, long$cov_model, long$estimand, long$tau, long$estimate_type, long$request, sep = "\r")
	current = new.env(parent = emptyenv())
	gid = integer(n)
	next_id = 0L
	for (i in seq_len(n)) {
		k = key[[i]]
		if (identical(long$quantity[[i]], "estimate") || !exists(k, envir = current, inherits = FALSE)) {
			next_id = next_id + 1L
			assign(k, next_id, envir = current)
		}
		gid[[i]] = get(k, envir = current, inherits = FALSE)
	}
	gid
}

#' The wide view of `run_all_inference()`'s long results:
#' one row per
#' task, in the order the tasks appear in `long`. Feeds the print table, the
#' HTML report, the plots and the combined-evidence weights;
#' `InferenceSuite$get_results(wide = TRUE)` returns it. Carries the attribute
#' `compute_conf_intervals` (whether the run made CI calls).
#'
#' @param long The `results` element of a `run_all_inference()` result.
#' @keywords internal
#' @noRd
run_all_inference_wide = function(long) {
	cols = EDI_INFERENCE_SUITE_WIDE_COLUMNS
	num_cols = c("tau", "estimate", "se", "pval", "ci_lower", "ci_upper", "secs", "weight",
		setdiff(EDI_INFERENCE_SUITE_MEASURED_COLUMNS, c("measured_formula", "measured_campaign")))
	ci_attr = attr(long, "compute_conf_intervals", exact = TRUE)
	n = if (is.data.frame(long)) nrow(long) else 0L
	if (!n) {
		empty = lapply(stats::setNames(cols, cols), function(cl) if (cl %in% num_cols) numeric() else character())
		out = as.data.frame(empty, stringsAsFactors = FALSE)
		attr(out, "compute_conf_intervals") = isTRUE(ci_attr)
		return(out)
	}
	gid = run_all_inference_long_task_ids(long)
	idx = split(seq_len(n), factor(gid, levels = unique(gid)))
	pick = function(rows, quantity, col, na) {
		j = rows[long$quantity[rows] == quantity]
		if (length(j) && !is.null(long[[col]])) long[[col]][[j[[1L]]]] else na
	}
	one_wide = function(rows) {
		first = rows[[1L]]
		st = long$status[rows]
		est_status = pick(rows, "estimate", "status", NA_character_)
		msgs = long$message[rows]
		quantities = long$quantity[rows]
		keep = !is.na(msgs) & nzchar(msgs)
		message = if (!any(keep)) NA_character_ else if (length(unique(msgs[keep])) == 1L) msgs[keep][[1L]] else {
			lab = c(estimate = "estimate", se = "SE", pval = "p-value", ci = "CI")[quantities[keep]]
			paste(sprintf("%s: %s", lab, msgs[keep]), collapse = "; ")
		}
		w = long$warnings[rows]
		w = unique(w[!is.na(w) & nzchar(w)])
		fam = long$family[rows][quantities %in% c("pval", "ci")]
		fam = fam[!is.na(fam)]
		list(
			inference_class = long$inference_class[[first]], response_type = long$response_type[[first]],
			design_family = long$design_family[[first]], likelihood_tier = long$likelihood_tier[[first]],
			cov_model = long$cov_model[[first]], estimand = long$estimand[[first]], tau = as.numeric(long$tau[[first]]),
			estimate_type = long$estimate_type[[first]], request = long$request[[first]],
			family = if (length(fam)) fam[[1L]] else NA_character_,
			estimate = as.numeric(pick(rows, "estimate", "value", NA_real_)), se = as.numeric(pick(rows, "se", "value", NA_real_)),
			pval = as.numeric(pick(rows, "pval", "value", NA_real_)), pval_status = pick(rows, "pval", "status", NA_character_),
			ci_lower = as.numeric(pick(rows, "ci", "lower", NA_real_)), ci_upper = as.numeric(pick(rows, "ci", "upper", NA_real_)),
			ci_status = pick(rows, "ci", "status", NA_character_),
			status = if (any(st %in% "timeout")) "timeout" else if (!is.na(est_status)) est_status else "error",
			message = message, warnings = if (length(w)) paste(w, collapse = "; ") else NA_character_,
			secs = if (all(is.na(long$secs[rows]))) NA_real_ else sum(long$secs[rows], na.rm = TRUE),
			regime = pick(rows, "estimate", "regime", NA_character_), n_eff = pick(rows, "estimate", "n_eff", NA_character_),
			measured_n = as.numeric(pick(rows, "estimate", "measured_n", NA_real_)),
			measured_formula = pick(rows, "estimate", "measured_formula", NA_character_),
			measured_size = as.numeric(pick(rows, "estimate", "measured_size", NA_real_)),
			measured_size_lower = as.numeric(pick(rows, "estimate", "measured_size_lower", NA_real_)),
			measured_size_upper = as.numeric(pick(rows, "estimate", "measured_size_upper", NA_real_)),
			measured_coverage = as.numeric(pick(rows, "estimate", "measured_coverage", NA_real_)),
			measured_coverage_lower = as.numeric(pick(rows, "estimate", "measured_coverage_lower", NA_real_)),
			measured_coverage_upper = as.numeric(pick(rows, "estimate", "measured_coverage_upper", NA_real_)),
			measured_campaign = pick(rows, "estimate", "measured_campaign", NA_character_),
			weight = as.numeric(pick(rows, "estimate", "weight", NA_real_)),
			combined_evidence_exclusion = pick(rows, "estimate", "combined_evidence_exclusion", NA_character_)
		)
	}
	parts = lapply(idx, one_wide)
	out = as.data.frame(lapply(stats::setNames(cols, cols), function(cl) {
		v = unlist(lapply(parts, `[[`, cl), use.names = FALSE)
		if (cl %in% num_cols) as.numeric(v) else as.character(v)
	}), stringsAsFactors = FALSE)
	rownames(out) = NULL
	attr(out, "compute_conf_intervals") = if (is.null(ci_attr)) any(long$quantity == "ci") else isTRUE(ci_attr)
	# DECISION-v1.1.0-TODO-294x: each task's resolved se / df (an attribute, not a column, so the wide
	# view's columns are unchanged); the display tables print it as the key under the table.
	attr(out, "se_df") = vapply(idx, function(rows) run_all_inference_task_se_df(long, rows), character(1L), USE.NAMES = FALSE)
	out
}

#' The resolved `se` / `df` of one task's request, as the suite's se / df key prints it
#' (DECISION-v1.1.0-TODO-294x): the `se` and `df` arguments of the resolved spec of its p-value
#' (else CI) call, as `procedure_used()` prints them (`se = "HC2", df = "bell_mccaffrey"`), plus the
#' reference distribution a df rule gave (`reference: t(30.16)`, from `edi_result_wald_reference()`).
#' Arguments that resolved to `"not_applicable"` are left out; `NA` when neither remains (a procedure
#' with no SE, such as a randomization p-value) or when no p-value / CI call returned a result. Rows
#' without the `result` column (an exported table) fall back to the `procedure` text.
#' @keywords internal
#' @noRd
run_all_inference_task_se_df = function(long, rows) {
	side = rows[long$quantity[rows] %in% c("pval", "ci") & long$status[rows] %in% c("ok", "nonest")]
	if (!length(side)) return(NA_character_)
	side = side[order(match(long$quantity[side], c("pval", "ci")))]
	res = if (is.list(long$result)) long$result[side] else vector("list", length(side))
	fmt_arg = function(nm, v) {
		txt = if (inherits(v, "edi_spec")) format(v) else if (is.character(v)) paste0("\"", v, "\"") else paste(format(v), collapse = ",")
		paste0(nm, " = ", txt)
	}
	parts = NULL
	ref = NULL
	for (k in seq_along(side)) {
		r = res[[k]]
		sp = if (inherits(r, "edi_result")) tryCatch(procedure_used(r), error = function(e) NULL) else NULL
		if (inherits(sp, "edi_spec")) {
			if (is.null(parts)) {
				a = sp$args[intersect(c("se", "df"), names(sp$args))]
				a = a[!vapply(a, function(v) is.character(v) && length(v) == 1L && v %in% c("not_applicable", "auto"), logical(1L))]
				parts = vapply(names(a), function(nm) fmt_arg(nm, a[[nm]]), character(1L), USE.NAMES = FALSE)
			}
			if (is.null(ref)) ref = edi_result_wald_reference(r, sp)
		} else if (is.null(parts)) {
			txt = if (is.null(long$procedure)) NA_character_ else long$procedure[[side[[k]]]]
			if (is.character(txt) && length(txt) == 1L && !is.na(txt)) {
				m = regmatches(txt, gregexpr("\\b(se|df) = (\"[^\"]*\"|[-+0-9.eE]+|Inf)", txt))[[1L]]
				parts = m[!grepl("\"(not_applicable|auto)\"$", m)]
			}
		}
	}
	if (!length(parts)) return(NA_character_)
	paste(c(parts, if (!is.null(ref)) paste0("reference: ", ref)), collapse = ", ")
}

#' The se / df key of a sorted wide view (DECISION-v1.1.0-TODO-294x): one entry per (class, request)
#' with a resolved `se` / `df` (`run_all_inference_task_se_df()`, the wide view's `se_df` attribute),
#' in table row order, named by the class's short label and the request's short label
#' (`"OLS / hc1"`); identical entries are listed once. Tasks with no SE-based procedure are left out,
#' and an empty key (no attribute, e.g. a hand-built table) is `character(0)`.
#' @param tbl The wide view, already in display order.
#' @param se_df Its per-row resolved se / df strings, in the same order.
#' @keywords internal
#' @noRd
run_all_inference_se_df_key = function(tbl, se_df) {
	if (is.null(se_df) || length(se_df) != nrow(tbl) || !nrow(tbl)) return(character(0))
	keep = !is.na(se_df) & nzchar(se_df)
	if (!any(keep)) return(character(0))
	cls = mapply(inference_class_short_label, tbl$inference_class[keep], tbl$tau[keep], USE.NAMES = FALSE)
	req = request_short_label(tbl$request[keep])
	lab = paste(cls, ifelse(is.na(req), "NA", req), sep = " / ")
	val = se_df[keep]
	dup = duplicated(paste(lab, val, sep = "\r"))
	stats::setNames(val[!dup], lab[!dup])
}

#' The text lines of the se / df key (DECISION-v1.1.0-TODO-294x), shared by `print()` and the live
#' `screen = TRUE` table: a blank line, `"SE / df key:"` and one aligned `"  <class> / <request>  <se, df>"`
#' line per entry. `character(0)` for an empty key.
#' @keywords internal
#' @noRd
run_all_inference_se_df_key_lines = function(se_df_key) {
	if (!length(se_df_key)) return(character(0))
	cols = run_all_inference_se_df_key_columns(se_df_key)
	pad = function(x) formatC(x, width = -max(nchar(x)))
	# Each field column is padded to its widest entry (after the ", " that ends a non-last field), so
	# the se, df and reference fields line up; trailing padding is trimmed.
	body = cols$label_col
	body = paste0("  ", pad(body), "  ")
	fields = cols$fields
	for (j in seq_len(ncol(fields))) {
		later = if (j < ncol(fields)) apply(fields[, (j + 1L):ncol(fields), drop = FALSE], 1L, function(r) any(nzchar(r))) else rep(FALSE, nrow(fields))
		cell = ifelse(nzchar(fields[, j]) & later, paste0(fields[, j], ", "), fields[, j])
		body = paste0(body, if (j < ncol(fields)) pad(cell) else cell)
	}
	c("", "SE / df key:", sub("\\s+$", "", body))
}

#' Splits the se / df key's entries into aligned columns (DECISION-v1.1.0-TODO-294x): the label and
#' one column per field kind present (`se = ...`, `df = ...`, `reference: ...`, in that order), with
#' `""` where an entry lacks that field.
#' @keywords internal
#' @noRd
run_all_inference_se_df_key_columns = function(se_df_key) {
	kinds = c(se = "^se = ", df = "^df = ", reference = "^reference: ")
	parts = strsplit(unname(se_df_key), ", (?=se = |df = |reference: )", perl = TRUE)
	fields = vapply(kinds, function(re) vapply(parts, function(p) {
		hit = p[grepl(re, p)]
		if (length(hit)) hit[[1L]] else ""
	}, character(1L)), character(length(parts)))
	if (!is.matrix(fields)) fields = matrix(fields, nrow = length(parts), dimnames = list(NULL, names(kinds)))
	fields = fields[, apply(fields, 2L, function(cl) any(nzchar(cl))), drop = FALSE]
	list(label_col = names(se_df_key), fields = fields)
}

#' The long results without the `result` list column, for CSV / JSON export.
#' @keywords internal
#' @noRd
run_all_inference_long_for_export = function(long) {
	if (!is.data.frame(long)) return(long)
	long[setdiff(names(long), "result")]
}

#' Which rows of the wide view hold a usable p-value: the p-value call itself succeeded
#' (whatever became of the estimate) and its value is finite.
#' @keywords internal
#' @noRd
run_all_inference_usable_pvalues = function(results_table) {
	status = results_table$pval_status %||% results_table$status
	status %in% "ok" & is.finite(results_table$pval)
}

# Refs: DECISION-v1.0.6-TODO-342 (b)
#' Which rows may enter the combined p-value: a usable p-value, and a fit that is not separated or on a boundary.
#' A table without the exclusion column (saved by an older EDI) excludes nothing.
#' @keywords internal
#' @noRd
run_all_inference_combinable_pvalues = function(results_table) {
	usable = run_all_inference_usable_pvalues(results_table)
	excluded = results_table$combined_evidence_exclusion
	if (is.null(excluded)) usable else usable & is.na(excluded)
}

#' Carries each fit's separation / boundary finding to every task of that fit (same class and covariate formula):
#' a request whose own calls did not raise the warning (e.g. a resampling p-value) still rests on the same fit.
#' `results` is the list of task rows (`run_all_inference_task_rows()` shape).
#' @keywords internal
#' @noRd
run_all_inference_spread_fit_problems = function(results) {
	fit_key = vapply(results, function(r) paste(r$inference_class[1L], r$cov_model[1L], r$tau[1L], sep = "\r"), character(1L))
	problem = vapply(results, function(r) c(stats::na.omit(r$combined_evidence_exclusion), NA_character_)[[1L]], character(1L))
	for (k in unique(fit_key[!is.na(problem)])) {
		in_fit = which(fit_key == k)
		value = if ("separation" %in% problem[in_fit]) "separation" else "boundary"
		for (i in in_fit) results[[i]]$combined_evidence_exclusion[results[[i]]$quantity == "estimate"] = value
	}
	results
}

#' Rows whose p-value is usable but left out of the combination because of their fit.
#' @keywords internal
#' @noRd
run_all_inference_excluded_rows = function(results_table) {
	run_all_inference_usable_pvalues(results_table) & !run_all_inference_combinable_pvalues(results_table)
}

#' The key under the results table that says why rows show `excl` as their weight: one line per fit.
#' `character(0)` when no row was left out.
#' @keywords internal
#' @noRd
run_all_inference_exclusion_key_lines = function(results_table) {
	tbl = results_table[run_all_inference_excluded_rows(results_table), , drop = FALSE]
	if (!nrow(tbl)) return(character(0))
	lab = mapply(inference_class_short_label, tbl$inference_class, tbl$tau, USE.NAMES = FALSE)
	lab = ifelse(is.na(tbl$cov_model), lab, paste0(lab, ", ", tbl$cov_model))
	why = c(separation = "the model fit is separated (a coefficient has no finite estimate)", boundary = "the model fit is on a boundary of the parameter space")
	unique(paste0(lab, ": ", unname(why[tbl$combined_evidence_exclusion])))
}

EDI_INFERENCE_SUITE_EXCLUSION_KEY_HEADING = "Left out of the combined p-value (weight = excl)"

#' @keywords internal
#' @noRd
run_all_inference_estimand_grouped_weights = function(results_table) {
	usable = run_all_inference_combinable_pvalues(results_table)
	w = rep(NA_real_, nrow(results_table))
	if (!any(usable)) return(w)
	estimands = results_table$estimand[usable]
	group_sizes = table(estimands)
	G = length(group_sizes)
	w[usable] = 1 / (G * as.numeric(group_sizes[estimands]))
	w
}

# Per-row combined-evidence weight under `run_all_inference()`'s
# user-selectable `combined_evidence_weighting` policy
# (`inference_suite_inspect.md`'s TODO-15: "the user decides, the package
# does not silently pick a policy"). A row is `"usable"` -- eligible for a
# nonzero weight -- when its p-value call succeeded, its `pval` is finite, its
# fit is not separated or on a boundary, and
# (when `estimands` is non-`NULL`) its `estimand` is in `estimands`; every
# non-usable row gets `NA_real_` regardless of policy.
#
#'
#' - `"estimand_grouped"`: `w_i = 1 / (G * m_i)` -- see
#'   `run_all_inference_estimand_grouped_weights()`'s docs for the formula's
#'   rationale; `G`/`m_i` are computed over the (possibly `estimands`-)
#'   filtered usable set.
#' - `"equal"`: flat `w_i = 1 / k` over the `k` usable rows, no grouping.
#' - `"custom"`: `custom_weights` is a named numeric vector (`inference_class`
#'   name -> weight); a usable row whose class isn't named gets weight `0`.
#'
#' @keywords internal
#' @noRd
run_all_inference_compute_combined_evidence_weights = function(results_table, weighting, estimands = NULL, custom_weights = NULL) {
	usable = run_all_inference_combinable_pvalues(results_table)
	if (!is.null(estimands)) {
		usable = usable & results_table$estimand %in% estimands
	}
	w = rep(NA_real_, nrow(results_table))
	if (!any(usable)) return(w)
	if (identical(weighting, "equal")) {
		w[usable] = 1 / sum(usable)
	} else if (identical(weighting, "estimand_grouped")) {
		# Scoped to rows with a non-NA `estimand` -- per user report,
		# 2026-08-24 ("Combined evidence ... p = NA" despite 95 seemingly-
		# usable inferences): a handful of classes (quantile regression --
		# `InferenceContinQuantileRegr`/`InferenceContinKKQuantileRegrOneLik`
		# -- deliberately have no registered `estimand` at all, since their
		# target is tau-indexed, not a fixed scalar; see `EDI_INFERENCE_
		# ESTIMAND_TAGS`'s own docs). `table()` silently drops `NA` entries,
		# so `group_sizes[est]` for such a row indexed the table by `NA`
		# and returned `NA` -- one `NA` weight among otherwise-valid ones,
		# which then poisoned `cct_combine_pvalues_full()`'s `weights /
		# sum(weights)` renormalization for *every* row, not just the
		# NA-estimand ones (an `NA`-containing `sum()` is `NA`). A row with
		# no estimand genuinely can't be placed in any estimand group, so
		# it keeps `weight = NA` (unweighted/excluded) same as any other
		# not-`usable` row -- this just stops it from also corrupting every
		# other row's weight.
		usable_grouped = usable & !is.na(results_table$estimand)
		est = results_table$estimand[usable_grouped]
		group_sizes = table(est)
		G = length(group_sizes)
		w[usable_grouped] = 1 / (G * as.numeric(group_sizes[est]))
	} else if (identical(weighting, "custom")) {
		cw = custom_weights[results_table$inference_class[usable]]
		cw[is.na(cw)] = 0
		w[usable] = as.numeric(cw)
	} else {
		stop("run_all_inference_compute_combined_evidence_weights: unknown weighting '", weighting, "'.")
	}
	w
}

#' @keywords internal
#' @noRd
cct_combine_pvalues = function(pvals, weights = NULL) {
	cct_combine_pvalues_full(pvals, weights)$pval
}

#' Same computation as `cct_combine_pvalues()`, additionally returning the
#' raw CCT statistic `T` (before the `0.5 - atan(T)/pi` transform to a
#' p-value) -- `run_all_inference()`'s `combined_evidence$stat` field needs
#' this raw value, not just the final p-value.
#'
#' @keywords internal
#' @noRd
cct_combine_pvalues_full = function(pvals, weights = NULL) {
	pvals = as.numeric(pvals)
	if (is.null(weights)) {
		weights = rep(1 / length(pvals), length(pvals))
	} else {
		weights = as.numeric(weights)
		weights = weights / sum(weights)
	}
	# v1.0.7-TODO-133: tan((0.5 - p) * pi) == cot(pi * p) == cospi(p) / sinpi(p). The cospi/sinpi
	# form keeps full relative precision for tiny p (0.5 - p rounds to 0.5 once p < ~1e-17, so the
	# old form capped every such term at tan(pi / 2) ~ 1.6e16), and is exactly 0 at p = 0.5.
	stat = sum(weights * cospi(pvals) / sinpi(pvals))
	# 0.5 - atan(T) / pi == atan(1 / T) / pi for T > 0, which avoids the cancellation that costs
	# relative precision when T is large (a combined p far below 1e-8).
	pval = if (is.finite(stat) && stat > 0) atan(1 / stat) / pi else 0.5 - atan(stat) / pi
	list(pval = pval, stat = stat)
}

# Edge-case-hardened wrapper around `cct_combine_pvalues_full()` for
# `run_all_inference()`'s Combined Evidence Metric
# (`inference_suite_inspect.md -> TODO-17`), wired into
# `run_all_inference()`'s `combined_evidence` return element:
#
#'
#' - Drops non-finite p-values -- `NA`/`NaN`/`Inf`/`-Inf` (already excluded
#'   from `pvals`/`weights` upstream in the usual case, but tolerated here
#'   too). Was `!is.na(pvals)` until 2026-08-24 (a real bug, per user
#'   report -- "p = NA" despite 95 usable-looking inferences): that let a
#'   stray `Inf`/`-Inf` `pval` (never `NA` itself) through as "usable" here
#'   even though `run_all_inference_compute_combined_evidence_weights()`'s
#'   own `usable` mask uses `is.finite()` and had already assigned that
#'   same row `weight = NA` -- one `NA` anywhere in `weights` poisons
#'   `cct_combine_pvalues_full()`'s `weights / sum(weights)` renormalization
#'   entirely (an `NA`-containing sum is `NA`), turning *every* row's
#'   weight into `NA` and the whole combined statistic into `NA`, not just
#'   that one row's contribution. Both functions now require finite p-values.
#'   The same NA-weight-poisons-everything failure mode can also
#'   arise for a reason unrelated to the p-value itself (e.g. a quantile-
#'   regression row's weight is `NA` because it has no registered
#'   `estimand` to group by, even though its p-value is perfectly finite),
#'   so `usable` also requires a finite, positive `weight` whenever
#'   `weights` is supplied.
#' - Fewer than 2 usable p-values after filtering: returns
#'   `pval = stat = NA_real_` rather than silently treating a single
#'   p-value as if it were a combined one -- a "combination" of one
#'   p-value is just that p-value, not a meaningful combined-evidence claim.
#' - Clips every usable p-value to `[pval_floor, 1 - pval_eps]` before the
#'   `cot(pi * p)` transform, avoiding the `+-Inf` a p-value of exactly 0 or 1
#'   would otherwise produce. : the lower end used to be
#'   `pval_eps = 1e-4` too, which raised every p below 1e-4 to 1e-4, so the
#'   combined p could not fall much below 1e-4 and exceeded most of its own
#'   inputs (1.05e-4 against 21 inputs, 19 of them smaller). The CCT is
#'   numerically stable for small p (Liu and Xie 2020), so the floor is now
#'   `1e-300`, which only guards an exact 0. The upper cap stays at
#'   `1 - 1e-4`: a p of exactly 1 maps to a `-Inf` term, and a p near 1 maps
#'   to a large negative one that can cancel the small-p evidence.
#'
#' @param pvals Numeric vector of p-values to combine; non-finite (`NA`/
#'   `NaN`/`Inf`/`-Inf`) entries are dropped before counting/combining.
#' @param weights Numeric vector the same length as `pvals`, aligned
#'   positionally, or `NULL` for equal weights over the usable p-values.
#'   Only finite, positive weights contribute. They are renormalized internally.
#' @param pval_eps Upper cap: p-values above `1 - pval_eps` are set to
#'   `1 - pval_eps` before combining. Default `1e-4`.
#' @param pval_floor Lower clip: p-values below `pval_floor` are raised to
#'   it. Default `1e-300` (guards only an exact 0).
#' @return `list(pval, stat, n_used)`.
#'
#' @keywords internal
#' @noRd
run_all_inference_combine_pvalues = function(pvals, weights = NULL, pval_eps = 1e-4, pval_floor = 1e-300) {
	pvals = as.numeric(pvals)
	usable = is.finite(pvals)
	if (!is.null(weights)) {
		weights = as.numeric(weights)
		usable = usable & is.finite(weights) & weights > 0
	}
	n_used = sum(usable)
	if (n_used < 2L) return(list(pval = NA_real_, stat = NA_real_, n_used = n_used))
	pvals = pvals[usable]
	if (!is.null(weights)) weights = weights[usable]
	pvals = pmin(pmax(pvals, pval_floor), 1 - pval_eps)
	full = cct_combine_pvalues_full(pvals, weights)
	list(pval = full$pval, stat = full$stat, n_used = n_used)
}

# Formats the one-line Combined Evidence summary
# `run_all_inference()`'s `screen`/`html` output, and
# `print.EDIInferenceSuiteResults()`, all print beneath the per-class table
# (`inference_suite_inspect.md`'s TODO-16 "Output wiring"):
# `"Combined evidence across G = <n> estimands (k = <n> classes,
# weighting = <weighting>): p = <value>"`.
#
#'
#' @keywords internal
#' @noRd
run_all_inference_combined_evidence_summary_line = function(combined_evidence) {
	# Display-only relabeling of the `combined_evidence_weighting` value
	# (per user request, 2026-08-19) -- the argument/return-value string
	# itself stays "estimand_grouped" (unchanged API); only this printed
	# line reads it as prose.
	weighting_disp = switch(combined_evidence$weighting,
		estimand_grouped = "uniform within estimand",
		combined_evidence$weighting
	)
	# Multi-line wording/wrap per user request, 2026-08-20.
	n_excluded = length(combined_evidence$excluded)
	sprintf(
		"Combined evidence against the sharp null across %d estimands\n(%d inferences, weighting = %s%s):\np = %s",
		combined_evidence$n_estimand_groups, combined_evidence$n_classes_used,
		weighting_disp,
		if (n_excluded) sprintf("; %d left out: separated or boundary fit", n_excluded) else "",
		if (is.na(combined_evidence$pval)) "NA" else formatC(combined_evidence$pval, digits = 3, format = "g")
	)
}

# Compact per-`estimand` breakdown lines (TODO-16a): one line per distinct
# `estimand` among usable (successful p-value call, finite `pval`, non-`NA`
# `estimand`, no separation / boundary warning on the fit) rows, showing that group's own within-group CCT
# sub-combination p-value (equal weighting within the group -- a
# generically meaningful summary regardless of the overall
# `combined_evidence_weighting` policy actually in effect). Printed
# immediately above the overall Combined Evidence summary line
# (`run_all_inference_combined_evidence_summary_line()`) in `screen`
# output and `print.EDIInferenceSuiteResults()`, so a reader sees "here's
# what each estimand group says" before "here's the one number combining
# all of them." Rows print in the same sorted `estimand` order as
# the wide view (TODO-16a).
#
#'
#' @param results_table The wide view of `run_all_inference()` results (`run_all_inference_wide()`)
#'   in any order.
#' @return A character vector, one line per `estimand` group; empty if no
#'   row is usable.
#'
#' @keywords internal
#' @noRd
run_all_inference_per_estimand_breakdown_lines = function(results_table) {
	usable = run_all_inference_combinable_pvalues(results_table) & !is.na(results_table$estimand)
	if (!any(usable)) return(character(0))
	est = results_table$estimand[usable]
	pv = results_table$pval[usable]
	tau_all = if (!is.null(results_table$tau)) results_table$tau[usable] else rep(NA_real_, sum(usable))
	groups = split(pv, est)
	tau_groups = split(tau_all, est)
	# Two passes so the p-values can be right-aligned into one column (per
	# user request, 2026-08-27, "can you align the pvalues on the right so
	# it's easier to read"): the first pass builds each line's fixed
	# "  Estimand: <label> (<n> inferences)" prefix and its own `p_str`
	# without knowing the other lines' widths yet; the second pads every
	# prefix out to the longest one and every `p_str` out to the widest one
	# (right-justified, so shorter numbers like "NA" or "0.215" line up
	# under longer ones like "0.000314" at the same trailing edge) before
	# joining them with the "p = " separator.
	prefixes = character(length(groups))
	combined_pvals = rep(NA_real_, length(groups))
	for (i in seq_along(groups)) {
		g = names(groups)[i]
		combined = run_all_inference_combine_pvalues(groups[[g]])
		combined_pvals[i] = combined$pval
		# A group with one usable p-value has nothing to combine: report that p-value itself
		# instead of the combiner's NA (v1.0.6-TODO-194).
		finite_g = groups[[g]][is.finite(groups[[g]])]
		if (length(finite_g) == 1L) combined_pvals[i] = finite_g
		# This group's representative `tau` (for the "quantile_regression_
		# effect" estimand's "median effect"/"quantile (<tau>%ile) effect"
		# wording -- see `estimand_short_label()`'s own docs): the group's
		# rows are almost always one class fit at one tau, so `unique()`
		# collapses to a single value in the common case; a genuinely mixed
		# group (multiple tau values compared side by side) falls back to
		# `NA`, which reads as the default "median effect" wording -- an
		# acceptable imprecision for a rare edge case, not a silent wrong
		# answer (the per-row table cells stay fully accurate either way).
		tau_uniq = unique(stats::na.omit(tau_groups[[g]]))
		tau_g = if (length(tau_uniq) == 1L) tau_uniq else NA_real_
		# Same abbreviated form as the main table's `estimand` column
		# (per user request, 2026-08-19) -- `names(groups)` is still the
		# raw registry `estimand` string (needed for `split()`/lookup), so
		# abbreviate only for display here, not for the grouping itself.
		prefixes[i] = sprintf("  Estimand: %s (%d inferences)", estimand_short_label(g, tau_g), length(groups[[g]]))
	}
	# Fixed decimal places across the whole block (per user request,
	# 2026-08-27: "maintain same number of digits, so p=0.210000 matches
	# the six digits of p=0.012345") -- not fixed significant figures
	# (`formatC(..., format = "g")`, the previous approach), which gives
	# each p-value its own decimal width and defeats the point of aligning
	# them into a column at all (the digits themselves wouldn't line up,
	# only the leading "0."). Instead: find how many decimal places the
	# SMALLEST finite p-value in this block needs to show 3 significant
	# figures (`2 - floor(log10(x))`, e.g. `0.000988` needs 6), then render
	# every p-value in the block -- including much larger ones that would
	# natively need far fewer -- at that same fixed decimal width, padded
	# with trailing zeros. Capped at 12 decimals purely as a sanity ceiling
	# against a degenerate near-zero combined p-value demanding an absurd
	# column width; ordinary p-values never approach it.
	finite_pvals = combined_pvals[is.finite(combined_pvals) & combined_pvals > 0]
	decimals = if (length(finite_pvals) > 0L) {
		min(12L, max(0L, max(2L - floor(log10(finite_pvals)))))
	} else {
		0L
	}
	p_strs = ifelse(is.na(combined_pvals), "NA", sprintf(paste0("%.", decimals, "f"), combined_pvals))
	prefix_width = max(nchar(prefixes))
	pval_width = max(nchar(p_strs))
	sprintf(
		"%s: p = %s",
		formatC(prefixes, width = -prefix_width),
		formatC(p_strs, width = pval_width)
	)
}


#' Inference Suite: Discover and Bundle Every Applicable Inference Class for a Design
#'
#' A lightweight coordinator (not itself an \code{Inference} subclass, and not
#' part of the \code{Inference} R6 hierarchy) that pairs a single completed
#' \code{\link[EDI:Design]{Design}} object with the full set of concrete
#' \code{Inference} classes compatible with it. On construction, the suite
#' consults package-level inference metadata to discover every exported,
#' non-abstract \code{Inference} subclass whose declared response-type,
#' matched-design (KK), blocking, and censoring requirements are all satisfied
#' by \code{des_obj}, storing the resulting sorted class-name vector in
#' \code{applicable_design_classes}. Because discovery is driven by metadata
#' lookups rather than by actually attempting to construct each candidate
#' class, the applicable list automatically stays current as new inference
#' classes are registered elsewhere in the package, without this class needing
#' any changes, and without risking side effects (e.g. an optional-package
#' load failure inside some class's constructor) from a doomed construction
#' attempt.
#'
#' @details \strong{Compatibility rules} (the same rules
#'   \code{\link[EDI:Design]{Design}}'s own
#'   \code{applicable_inference_class_names()} applies, so
#'   \code{des_obj$applicable_inference_class_names()} returns the same list,
#'   and \code{des_obj$incompatible_inference_classes_due_to_design_structure()}
#'   says why a class is missing): a candidate class is
#'   excluded if its name contains \code{"IVWC"} (the legacy KK estimators,
#'   superseded by their \code{OneLik} variants); if it is abstract or not
#'   exported; if it declares no compatible response types, or none match
#'   \code{des_obj}'s response type; if its registered
#'   \code{requires_kk_matching_design} metadata is \code{TRUE} (a
#'   matched-design-only class) but \code{des_obj} does not support KK
#'   matching; if the class requires a blocking design
#'   (currently only \code{InferenceIncidExtendedRobins} --
#'   \code{InferenceIncidCMH} works on both blocking and non-blocking designs
#'   via different standard-error estimators, so it is \strong{not} excluded)
#'   but \code{des_obj} does not support blocking; or if \code{des_obj} has any
#'   left-/interval-censored subjects (a finite \code{y_R}) but the class
#'   handles only exact or right-censored times. The last two are the same
#'   checks the class's own \code{$new()} makes, so a class excluded for
#'   either reason would also fail to construct on \code{des_obj}. Ordinary
#'   right-censoring alone never excludes a class.
#'
#'   A class that is design-compatible but whose registered
#'   \code{required_packages} are not all installed is excluded from
#'   \code{applicable_design_classes} and reported separately, by class name,
#'   in \code{unavailable_due_to_missing_packages} -- so callers can tell "not
#'   applicable to this design" apart from "applicable, but an optional
#'   dependency isn't installed". Package availability is never a
#'   reason a class is treated as design-incompatible.
#'
#'   Construction itself does not compute any estimates, p-values, or
#'   confidence intervals -- it only discovers and validates which inference
#'   classes are applicable and does not eagerly construct any of them. This
#'   class's \code{run_all_inference()} method does that: it constructs and
#'   fits every applicable class and returns a uniform
#'   comparison across them (see that method's own documentation for the
#'   output schema, the CI/p-value method selection policy, and the
#'   \code{screen}/\code{html}/\code{plots}/\code{pdf}/
#'   \code{save_results_as_JSON} output options). \code{lock_objects = FALSE}
#'   allows ad hoc fields to be attached to an instance after construction.
#'
#'   \strong{Every row this class discovers and fits is a test about the
#'   same outcome variable, by construction.} \code{response_type} is a
#'   required, immutable constructor argument on \code{\link[EDI:Design]{Design}}
#'   (read-only thereafter via \code{get_response_type()}), and this class
#'   discovers every candidate in \code{applicable_design_classes} from one
#'   attached \code{Design} object's one \code{response_type} -- there is no
#'   code path here that spans two response types in a single instance. This
#'   matters beyond bookkeeping: a planned comparison-across-classes feature
#'   (a single combined-evidence p-value summarizing every row, via a
#'   dependence-robust combination test) relies on every combined class
#'   sharing one sharp null of "no treatment effect on this outcome" --
#'   which only holds when every test concerns the same outcome variable
#'   (combining, say, a survival model's p-value with an unrelated
#'   continuous-outcome model's p-value would not be valid, since a real
#'   effect on one with none on the other is entirely plausible). That
#'   precondition is guaranteed here structurally, not by caller discipline.
#'
#'   \strong{Same-\code{Y} does not mean same estimand, and that matters for
#'   interpretation.} Rows discovered here routinely test genuinely different
#'   \eqn{\theta_i} on the same outcome -- a mean difference, a log-odds
#'   ratio under one link, a rank-based effect, a quantile shift -- each
#'   \eqn{\theta_i} its own parameterization's own null. The combined
#'   \eqn{H_0: \theta_1 = 0 \cap \dots \cap \theta_k = 0} is one coherent
#'   claim (Fisher's unit-level sharp null: no treatment effect
#'   \emph{whatsoever}) only under a randomization-based/exact procedure,
#'   where every possible summary of "effect" is simultaneously zero by
#'   construction. Asymptotic/likelihood-based procedures instead test a
#'   \emph{weak}, population-level null specific to their own
#'   parameterization, and weak nulls for genuinely different summaries are
#'   not generally nested -- treatment can shift a distribution's variance or
#'   a high quantile while leaving its mean exactly unchanged, so "mean
#'   difference = 0" does not imply "quantile effect = 0" outside
#'   location-shift-style models. This is comparatively safe across
#'   different \emph{link functions for the same latent effect} (e.g.
#'   cauchit/probit/cloglog/logit on the same binary/ordinal response, which
#'   typically share one underlying latent-variable null) and comparatively
#'   riskier across different \emph{kinds} of summary (a mean-difference test
#'   combined with a rank-based test combined with a quantile-regression
#'   test). Under that weak-null reading, a rejection is more honestly read
#'   as "at least one specific summary of this outcome's distribution
#'   differs" rather than "there is one coherent nonzero effect" -- reinforcing,
#'   not loosening, the interpretation caveat below.
#'
#' \strong{Combined Evidence interpretation caveat (read before using
#' \code{combined_evidence$pval}):} the Cauchy combination test is a
#' union-intersection test of \eqn{H_0: \theta_1 = 0 \cap \theta_2 = 0 \cap
#' \dots \cap \theta_k = 0} against the alternative that \strong{at least
#' one} \eqn{\theta_i \neq 0}. A significant \code{combined_evidence$pval}
#' is therefore \strong{evidence of an effect in at least one of these
#' senses, not evidence for a specific estimate or direction} -- it does
#' not say which class's estimand is nonzero, nor does a small combined
#' p-value imply every (or even most) constituent p-values were small. Do
#' not report \code{combined_evidence$pval} as if it estimated a single
#' effect size, and do not treat it as validating any one class's estimate
#' over another's; its only valid use is as evidence that *some* legitimate
#' way of looking for a treatment effect on this outcome found one.
#' This guarantee assumes every constituent \code{p_i} is itself valid (i.e.
#' uniform under its own null) -- the Cauchy combination's dependence-robust
#' size control says nothing about \strong{which} such \code{p_i} is small,
#' so a single miscalibrated or misspecified procedure (e.g. an asymptotic
#' approximation that breaks down for this sample) can dominate the combined
#' result the same way it would dominate a plain minimum-p-value test, even
#' when every other procedure shows nothing. A significant
#' \code{combined_evidence$pval} is worth cross-checking against the
#' per-estimand CI-forest plot (\code{plots$ci_forest}) before trusting it --
#' one outlying interval sitting apart from a cluster of concordant ones is a
#' miscalibration flag, not confirmed evidence.
#'
#' \strong{Clipping of the constituent p-values:} before combining, each
#' usable \code{p_i} is clipped to \eqn{[10^{-300}, 1 - 10^{-4}]}. The lower
#' bound only guards an exact zero, so the combined p-value follows the
#' Liu and Xie (2020) formula for small p-values. The upper cap keeps a
#' p-value of exactly 1 (or within \eqn{10^{-4}} of it) from contributing an
#' unbounded negative term that would cancel the evidence in the other
#' p-values. Before v1.0.7 the lower bound was also \eqn{10^{-4}}, which kept
#' the combined p-value from falling much below \eqn{10^{-4}}.
#' \code{combined_evidence$n_classes_used} counts the requests (rows of the
#' wide view) that enter the combination (finite \code{pval}, positive
#' \code{weight}), not distinct classes: one class can contribute several
#' (one per request).
#'
#' \strong{Fits left out of the combination:} when a model fit is separated
#' (some coefficient has no finite maximum likelihood estimate, for example
#' because one arm has no events) or its estimate is on a boundary of the
#' parameter space, every row of that fit is left out of
#' the combined p-value: its Wald, score, likelihood-ratio, randomization and
#' resampling rows, and the G-computation rows built on it. A separated Wald
#' p-value is often exactly 0, and one such row would decide the combination. The
#' rows stay in the results, the printed table (weight \code{excl}, with the
#' reason listed under the table) and the plots (labelled \dQuote{not
#' combined}); the column \code{combined_evidence_exclusion} is
#' \code{"separation"} or \code{"boundary"} for them and \code{NA} otherwise.
#' Rows of classes with no such fit, such as an exact test, stay in.
#' An estimand with no row left is dropped, and the remaining estimands share
#' its weight. When fewer than two rows are left the combined p-value is
#' \code{NA}, with a warning of class
#' \code{edi_combined_evidence_unavailable_warning}. This holds for every
#' weighting, \code{"custom"} included.
#'
#' This same-\code{Y} precondition is guaranteed \emph{within} one
#' \code{InferenceSuite} instance structurally (one \code{Design}, one
#' \code{response_type}), but the architecture cannot stop a caller from
#' manually combining raw \code{pval}s pulled from two separate
#' \code{InferenceSuite} objects' results outside
#' \code{cct_combine_pvalues()} -- doing so is outside this function's
#' validity guarantee and is not a supported use of this metric.
#' @references Madigan, D., Ryan, P. B., and Schuemie, M. (2013), "Does
#'   design matter? Systematic evaluation of the impact of analytical
#'   choices on effect estimates in observational studies," \emph{Therapeutic
#'   Advances in Drug Safety}, 4(2), 53-62, PMID 25083251 -- the motivating
#'   finding behind this class's "every legitimate way to look for an
#'   effect, compared honestly" default output.
#'
#'   Liu, Y. and Xie, J. (2020), "Cauchy combination test: a powerful test
#'   with analytic p-value calculation under arbitrary dependency
#'   structures," \emph{Journal of the American Statistical Association},
#'   115(529), 393-402 -- \code{run_all_inference()}'s Combined Evidence
#'   Metric.
#' @export
#' @examples
#' \donttest{
#' set.seed(1)
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 20, response_type = "continuous")
#' for (i in 1:20) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rnorm(20))
#'
#' suite = InferenceSuite$new(seq_des)
#' suite$applicable_design_classes
#'
#' # Compare Wald tests for two applicable estimators.
#' results = suite$run_all_inference(
#'   classes = c("InferenceAllSimpleAverageDiff", "InferenceContinOLS"),
#'   procedures = list(wald = edi_wald()), plots = FALSE
#' )
#' suite$get_results(wide = TRUE)
#' }
InferenceSuite = R6::R6Class("InferenceSuite",
	lock_objects = FALSE,
	public = list(
		#' @field applicable_design_classes Character vector of applicable inference
		#'   class names derived during initialization.
		applicable_design_classes = NULL,
		#' @field unavailable_due_to_missing_packages A named list, one entry per
		#'   otherwise-design-compatible class whose registered \code{required_packages}
		#'   are not all installed: names are class names, values are the character
		#'   vector of missing package names. These classes are excluded from
		#'   \code{applicable_design_classes} but are reported here separately from
		#'   plain design/response-type incompatibility (see the class-level
		#'   "Compatibility rules"), so callers can distinguish "not applicable to this
		#'   design" from "applicable, but an optional dependency isn't installed."
		#'   Empty named list if every design-compatible class has all required
		#'   packages available.
		unavailable_due_to_missing_packages = NULL,
		#' @description Discover every \code{Inference} class applicable to \code{des_obj}
		#'   (see the class-level documentation for the compatibility rules) and validate
		#'   any per-class constructor overrides in \code{inference_params}, storing
		#'   \code{applicable_design_classes} for later use. This constructor does
		#'   \strong{not} instantiate any \code{Inference} object itself; callers are
		#'   expected to construct the specific classes they need (optionally passing the
		#'   validated \code{inference_params}) from the discovered list.
		#' @param des_obj A completed \code{\link[EDI:Design]{Design}} object (validated via
		#'   \code{\link[methods]{is}(des_obj, "Design")} when assertions are enabled; see
		#'   \code{\link{toggle_asserts}}).
		#' @param inference_params A named list of lists supplying additional
		#'   constructor arguments for specific inference classes.  Each name
		#'   must be the name of a concrete \code{Inference} subclass that is applicable
		#'   to \code{des_obj} (checked against \code{applicable_design_classes} once
		#'   discovered -- an inapplicable class name raises an error); the
		#'   corresponding list contains keyword arguments (beyond
		#'   \code{des_obj}) forwarded to that class's \code{initialize}, and every
		#'   argument name supplied must match a formal parameter of that class's
		#'   \code{initialize} method (other than \code{des_obj} and \code{...}) or an
		#'   error is raised naming the unknown argument(s) and the valid ones.
		#'   Defaults to an empty list (no extra arguments for any class).
		#' @param model_formula Accepted for interface/future-extension purposes but
		#'   currently \strong{not used anywhere in this method's body} -- supplying a
		#'   non-\code{NULL} value has no effect on discovery, validation, or any stored
		#'   state. Do not rely on this parameter to affect covariate adjustment; a
		#'   design's own model formula and design matrix are what individual
		#'   \code{Inference} classes actually consult when later constructed from this
		#'   suite's discovered class list.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, inference_params = list()) {
			if (should_run_asserts()) {
				assertClass(des_obj, "Design")
				assertList(inference_params, names = "unique")
			}
			# -- 1. Discover applicable classes --------------------------------
			self$applicable_design_classes = des_obj$applicable_inference_class_names()
			self$unavailable_due_to_missing_packages = des_obj$unavailable_inference_classes_due_to_missing_packages()
			# -- 2. Validate inference_params ----------------------------------
			for (cls_name in names(inference_params)) {
				# Must be applicable for this design
				if (should_run_asserts()) {
					if (!(cls_name %in% self$applicable_design_classes)) {
						stop(sprintf(
							"InferenceSuite: '%s' is not applicable for this design/response_type combination.",
							cls_name))
					}
				}
				# All supplied param names must be formals of initialize
				params = inference_params[[cls_name]]
				if (should_run_asserts()) {
					if (!is.list(params)) {
						stop(sprintf(
							"InferenceSuite: params for '%s' must be a list.", cls_name))
					}
					if (length(params) > 0L) {
						cls        = get(cls_name, envir = getNamespace("EDI"))
						init_fn    = cls$public_methods$initialize
						valid_args = setdiff(names(formals(init_fn)), c("des_obj", "..."))
						unknown    = setdiff(names(params), valid_args)
						if (length(unknown) > 0L) {
							stop(sprintf(
								"InferenceSuite: unknown argument(s) for '%s': %s\n  Valid: %s",
								cls_name,
								paste(unknown,    collapse = ", "),
								paste(valid_args, collapse = ", ")))
						}
					}
				}
			}
			private$des_obj          = des_obj
			private$inference_params = inference_params
		},
		#' @description Construct and fit every class in \code{applicable_design_classes},
		#'   and report, for every requested procedure, one row per call -- estimate, SE,
		#'   p-value and CI, each with its resolved procedure, status, warnings and time
		#'.
		#'   Unlike the constructor, this method fits models and is not free; call it
		#'   explicitly when you want the comparison, not automatically.
		#'
		#'   A single class's construction or fit failure never aborts the report -- it
		#'   is caught and recorded as that class's \code{status}/\code{message}.
		#'
		#'   \strong{Side effects (v1.0.0 slice):} \code{screen} prints each row as its
		#'   class finishes fitting (computation order), not buffered to the end, with a
		#'   percent-done/estimated-time-remaining progress bar line underneath each row
		#'   (the ETA is the mean per-class elapsed time so far times classes remaining),
		#'   followed by a footer listing classes excluded for missing optional packages.
		#'   \code{html = TRUE} writes a self-contained, timestamped HTML report (the
		#'   same table plus the same footer) to \code{output_dir}
		#'   and opens it via \code{\link[utils]{browseURL}}; it requires the
		#'   \pkg{utils} package. When the optional \pkg{ggplot2} package is installed,
		#'   the HTML report also embeds the \code{plots} visualizations as inline PNGs;
		#'   \code{pdf = TRUE} saves them to a PDF file (see \code{plots} and
		#'   \code{pdf} below).
		#' @param screen Print results to the console as each class finishes. At least
		#'   one of \code{screen}/\code{html} must be \code{TRUE}. The table (here,
		#'   in \code{print()} of the result and in the HTML report) ends with a key
		#'   of the resolved \code{se} / \code{df} of each class's SE-based requests
		#'   (see \code{\link{print.EDIInferenceSuiteResults}}).
		#' @param html Render, save (\code{output_dir}, timestamped filename),
		#'   and auto-open a self-contained HTML report of the results.
		#' @param alpha Significance level: confidence intervals are computed at
		#'   \code{1 - alpha} and \code{alpha} is the significance threshold used
		#'   anywhere the report flags significance. Default \code{0.05}. With
		#'   a \code{"param_boot"} request calling the CI, the parametric-bootstrap likelihood-ratio CI runs
		#'   at \code{B} (default 199), whose smallest attainable p-value is
		#'   \eqn{2/(B+1)}; when \eqn{B < 2/\alpha - 1} the run errors before any
		#'   fitting, naming the minimum \code{B} (pass a larger \code{B}, leave
		#'   the parametric-bootstrap LR spec out of \code{procedures}, or leave
		#'   \code{"ci"} out of its \code{quantities}).
		#' @param save_results_as_JSON If \code{TRUE}, serialize the return object
		#'   (excluding plot objects) to a timestamped JSON file in \code{output_dir}.
		#'   Requires the optional \pkg{jsonlite} package; if it is not
		#'   installed, a \code{warning()} is issued and this artifact is skipped rather
		#'   than erroring. Default \code{FALSE}.
		#' @param plots If \code{TRUE}, build and display (on the current graphics
		#'   device) one visualization per estimand: an annotated confidence-interval
		#'   forest plot (a combined p-value/width label centered above each interval,
		#'   class/method label right-aligned on each row, color-keyed to
		#'   significance at \code{alpha}) stacked over its own \dQuote{Estimates}
		#'   box-and-whisker subplot -- a free x-axis (same label, same log10/linear
		#'   choice as the forest, but its own limits) summarizing the point
		#'   estimates, one point per inference class/formula, collapsed over
		#'   method/type since those share one estimate. That subplot scales with
		#'   how many distinct estimates there are: none for a single estimate
		#'   (redundant with the forest's own dot), dots alone for 2-5, and dots
		#'   over a box-and-whisker for more than 5. Built with \pkg{ggplot2} and
		#'   stacked into a single \pkg{gtable} grob (draw with
		#'   \code{grid::grid.draw()}); requires the optional \pkg{ggplot2} package;
		#'   if it is not installed, a \code{warning()} is issued and plotting is
		#'   skipped rather than erroring. Defaults to the value of \code{screen}.
		#' @param pdf If \code{TRUE}, save the visualization to one timestamped
		#'   multi-page PDF file in \code{output_dir} (one page per
		#'   estimand; page height scales with the largest estimand's number of CI
		#'   rows). Same \pkg{ggplot2} dependency and missing-package handling as
		#'   \code{plots}. Default \code{FALSE}.
		#' @param classes Optional character vector restricting which applicable
		#'   classes to fit -- e.g. re-running against only the few classes a user is
		#'   actually deciding between, without reconstructing the suite. Every name
		#'   must already be in \code{applicable_design_classes} or this errors,
		#'   naming the unknown name(s) and the valid ones. \code{NULL} (default)
		#'   fits every applicable class.
		#' @param exclude_classes Optional character vector of applicable classes to
		#'   skip, applied after \code{classes}. Same validation as \code{classes}.
		#'   Default none.
		#' @param max_secs_per_class Optional per-class elapsed-time limit in seconds
		#'   (via \code{\link{setTimeLimit}}), after which that class's row gets
		#'   \code{status = "timeout"} instead of hanging the whole report. Protects
		#'   against one pathological class (e.g. a bootstrap/randomization method
		#'   with many replicates) blocking every other class. \strong{Known
		#'   limitation:} R's time limits are checked at R-level interrupt points, so
		#'   this reliably cuts off slow R-level work but is not guaranteed to
		#'   interrupt one very slow single native (C/C++/BLAS) call with no
		#'   intervening R-level check. \code{NULL} (default) means no limit.
		#' @param num_cores If greater than \code{1}, fit classes in parallel across
		#'   this many forked workers (one \code{parallel::mcparallel()} child per task) --
		#'   Unix/Linux only; on other platforms this falls back to sequential
		#'   (\code{num_cores = 1}) with a \code{warning()}. \strong{Screen output
		#'   changes under parallel execution:} fitting is a single blocking call
		#'   that only returns once every worker has finished, so there is no
		#'   meaningful per-class ETA to show while running -- \code{screen = TRUE}
		#'   instead prints a "fitting N classes across K workers" message up front,
		#'   then every result row together once complete, then a total-elapsed-time
		#'   summary line (a deliberate design choice, not a degraded default).
		#'   Default \code{1L}
		#'   (sequential, with the normal incremental streaming/progress bar).
		#'   \strong{Reproducibility:} the run draws one integer from the global
		#'   RNG stream and runs every task (class, method and type) from its own
		#'   seed derived from it and the task's name, restoring the global stream
		#'   after each task. A run after \code{set.seed()} therefore gives the
		#'   same results every time, with any \code{num_cores}, and a task gives
		#'   the same result whichever other tasks run with it.
		#' @param formulas \code{NULL} (default), a single formula (\code{~ .}), a
		#'   single formula string (\code{"~ ."}), or a collection of either --
		#'   including \code{c(~ 1, ~ .)}, which base R already returns as a plain
		#'   \code{list} of \code{formula} objects (formulas have no \code{c()}
		#'   method of their own), or a character vector
		#'   (\code{c("~ .", "~ age + sex * smoking")}). \code{NULL}
		#'   means each class fits once with its own default formula -- identical
		#'   to omitting this argument entirely, since \code{model_formula = NULL}
		#'   at construction already resolves to \code{des_obj$get_design_formula()}
		#'   (default \code{~ .}). When non-\code{NULL}, only classes whose
		#'   constructor \strong{syntactically} accepts a \code{model_formula}
		#'   argument are fit once per formula in \code{formulas} (their own
		#'   rows, told apart by \code{cov_model}, and by task id
		#'   \code{"<class>[<formula>]{<request>}"} in \code{combined_evidence}); classes without a
		#'   \code{model_formula} constructor argument at all still fit exactly
		#'   once, ignoring \code{formulas}. Note this is a syntactic check
		#'   (does the constructor accept one), not a semantic one (does the fit
		#'   actually use it) -- some classes accept-and-ignore \code{model_formula}
		#'   (e.g. \code{InferenceAllSimpleAverageDiff}'s unadjusted Welch's t-test).
		#' @param procedures \code{NULL} (default: the default request set, below)
		#'   or a named list of procedure specs,
		#'   e.g. \code{list(wald = edi_wald(), rand =
		#'   edi_randomization(r = 999))}: \code{\link{edi_wald}()},
		#'   \code{edi_asymp()}, \code{edi_exact()}, \code{edi_randomization()},
		#'   \code{edi_rand_bootstrap()}, \code{edi_bootstrap()} (ordinary or
		#'   \code{weights = "bayesian"}), \code{edi_param_bootstrap()}, or
		#'   \code{edi_wald(se = edi_jackknife())}. The list names become the
		#'   \code{request} column of the results. A bare string is shorthand for
		#'   the class's default procedure of that kind (\code{"wald"},
		#'   \code{"exact"}, \code{"rand"}, \code{"rand_bootstrap"},
		#'   \code{"jackknife"}, \code{"score"}, \code{"lik_ratio"},
		#'   \code{"gradient"}, \code{"lik_ratio_bartlett_approx"},
		#'   \code{"lik_ratio_bartlett_exact"}, \code{"param_boot"} (the
		#'   bootstrap-calibrated likelihood-ratio test), \code{"param_boot_direct"}
		#'   (\code{statistic = "estimate"}), \code{"bayes_boot"},
		#'   \code{"bootstrap"}), built for each class (\code{"wald"} runs the
		#'   class's own asymptotic test where it has one, as 1.0.x
		#'   \code{compute_asymp_*()} did). An unnamed element is named by its kind
		#'   (and \code{"_<type>"} when the spec fixes a \code{type}, e.g.
		#'   \code{"bootstrap_bca"}); request names must be distinct. Every class
		#'   gets the calls of every request; one a class does not offer on this
		#'   design is recorded as \code{status = "refused"} with the reason. The
		#'   spec's tuning is used as given; \code{r} / \code{B} fill a count the
		#'   spec leaves \code{"auto"}, and a spec with \code{seed = "auto"} runs
		#'   from the task's own seed (see \code{num_cores}). The m-out-of-n
		#'   bootstrap and subsampling are not suite procedures.
		#'
		#'   \code{NULL} runs the default request set: every kind above that a
		#'   class offers on this design, named by its kind, and for the typed kinds
		#'   (\code{"bootstrap"}, \code{"bayes_boot"}, \code{"rand_bootstrap"})
		#'   every \code{type} the class registry lists for the class, named
		#'   \code{"<kind>_<type>"} (e.g. \code{"bootstrap_percentile"}), except
		#'   class / procedure / type combinations declared in
		#'   \code{\link{EDI_COMPREHENSIVE_SLOW_PATHS}} (supplying
		#'   \code{procedures} explicitly opts into those). A kind a class does not
		#'   offer gets no rows in the default set. A class with no applicable
		#'   procedure still gets its estimate and SE rows (\code{request = NA}).
		#'   There is no fallback to another procedure within a request.
		#' @param estimate_type \code{"auto"} (default: \code{"raw"}), or one or
		#'   more estimate types (\code{c("raw", "jackknife_bc")}, ...):
		#'   each value is the per-call
		#'   \code{estimate_type} of every call of every class (the estimate,
		#'   its SE and every procedure that reads it), one set of rows per value.
		#'   A class that does not support a value records refused rows for it.
		#'   The resolved value is the \code{estimate_type} column; under a
		#'   non-raw type the SE is refused unless the type has an SE of its own.
		#' @param estimand \code{"auto"} (default: \code{"conditional"}), or one or
		#'   more estimands a class may register (e.g. \code{"risk_difference"}),
		#'   run the same way as \code{estimate_type}. A row under a marginal
		#'   estimand reports it in the \code{estimand} column.
		#' @param basic_bootstrap \code{FALSE} (default). Convenience flag: when
		#'   \code{TRUE}, restricts every typed kind (\code{"bootstrap"}/
		#'   \code{"bayes_boot"}/\code{"rand_bootstrap"}) to just that class's
		#'   first (i.e. default) \code{type} value instead of fitting every
		#'   \code{type} it supports -- "just run the default bootstrap flavor
		#'   for nonparametric/Bayesian/randomization resampling" without
		#'   having to list the types by hand. Only takes effect with
		#'   \code{procedures = NULL}: a spec in \code{procedures} fixes its own
		#'   type. No effect on non-typed kinds
		#'   (\code{"param_boot"}/\code{"param_boot_direct"} included -- neither
		#'   has a \code{type} axis, so they already run their one procedure).
		#' @param quantities \code{NULL} (default: every quantity) or the quantities to call,
		#'   among \code{"estimate"},
		#'   \code{"se"} (the Wald SE), \code{"pval"} and \code{"ci"}: a character
		#'   vector for every request, or a list named by request for some of them
		#'   (\code{quantities = list(rand = "pval")}; requests it does not name run
		#'   every quantity). \code{"estimate"} always runs. Leaving out \code{"ci"}
		#'   can cut the run time a lot: several procedures' CI search
		#'   (Bartlett-approx, \code{"rand"}, \code{"rand_bootstrap"},
		#'   \code{"param_boot"}) re-invokes their test 15-40 times per bound. In
		#'   the default request set, a kind or type that has only a CI for a class
		#'   gets no rows when its quantities leave out the CI. When no request calls
		#'   the CI, the live / print / HTML tables omit the CI columns.
		#' @param output_dir Directory for the \code{html}/\code{pdf}/
		#'   \code{save_results_as_JSON} output files. Default \code{"~"}
		#'   (the user's home directory), not the current working directory --
		#'   these calls are routinely made from inside the package's own source
		#'   tree (a demo/dev script run from \code{R/EDI/}), and a stray
		#'   timestamped report left in \code{getwd()} there is exactly the kind
		#'   of untracked file that can end up bundled into a source tarball
		#'   (\code{R CMD build}) or committed by accident. Pass an explicit path
		#'   (e.g. the current directory, or a temp directory) to write elsewhere.
		#' @param r \code{NULL} (default: each procedure's own default, 999 for a p-value and 1999 for an interval, or an exact enumeration on a small listable design; see \code{edi_randomization()}) or a
		#'   positive integer: the number of draws for every randomization
		#'   procedure in the run whose spec leaves it \code{"auto"} -- the
		#'   randomization test and CI (\code{edi_randomization(r = )}) and the
		#'   randomization-bootstrap test and CI (\code{edi_rand_bootstrap(B = )}).
		#' @param B \code{NULL} (default: each method's own default -- 999 for a p-value, 501 for a standard error, or 25 draws per interval tail (50 for BCa and the studentized types), for the
		#'   nonparametric and Bayesian bootstrap, 199 for the parametric
		#'   bootstrap) or a positive integer: the number of replicates for every
		#'   bootstrap procedure in the run whose spec leaves \code{B = "auto"} --
		#'   nonparametric (\code{"bootstrap"}),
		#'   Bayesian (\code{"bayes_boot"}), parametric-bootstrap estimate
		#'   (\code{"param_boot_direct"}) and parametric-bootstrap
		#'   likelihood-ratio (\code{"param_boot"}) tests and CIs. The
		#'   Monte-Carlo Bartlett factor (\code{"lik_ratio_bartlett_approx"}) keeps
		#'   its own default. See \code{alpha} for the minimum \code{B} of the
		#'   \code{"param_boot"} CI. A \code{B} below 5 (the bootstrap methods'
		#'   \code{min_number_usable_samples}) errors before any fitting when the
		#'   run includes one of these methods.
		#' @param combined_evidence_estimands \code{NULL} (default: include every
		#'   declared \code{estimand}), or a character vector of \code{estimand}
		#'   values to restrict the Combined Evidence p-value/weights to.
		#'   Validated argument-time against the \code{estimand} values actually
		#'   declared among \code{classes}/\code{exclude_classes}-filtered
		#'   candidates.
		#' @param combined_evidence_weighting One of \code{"estimand_grouped"}
		#'   (default -- \code{w_i = 1 / (G * m_i)}), \code{"equal"} (flat
		#'   \code{w_i = 1/k}), or \code{"custom"} (caller supplies
		#'   \code{combined_evidence_weights}).
		#' @param combined_evidence_weights Named numeric vector
		#'   (\code{inference_class} name -> weight), required when and only
		#'   when \code{combined_evidence_weighting = "custom"}. Names must be a
		#'   subset of the classes being fit; an unnamed usable class defaults to
		#'   weight \code{0} (excluded). Need not pre-sum to 1.
		#' @return Invisibly, an object of class \code{c("EDIInferenceSuiteResults", "list")}
		#' with elements \code{results}, the long
		#'   results \code{data.frame}: one row per call (class x estimand x
		#'   estimate type x quantity x request), with columns \code{inference_class},
		#'   \code{response_type}, \code{design_family}, \code{likelihood_tier},
		#'   \code{cov_model} (the class's covariate formula; blank for classes that
		#'   do not adjust), \code{estimand}, \code{tau} (quantile-regression
		#'   classes), \code{estimate_type}, \code{request}, \code{quantity}
		#'   (\code{"estimate"}, \code{"se"} (the Wald SE: for a request whose
		#'   spec is an \code{edi_wald()}, \code{compute_se()} with that request's
		#'   own \code{se}, so it agrees with the request's p-value and interval;
		#'   for every other request the class's default Wald SE), \code{"pval"},
		#'   \code{"ci"}), \code{procedure} (the resolved spec,
		#'   \code{format(procedure_used(result))}, every \code{"auto"} filled in,
		#'   seed included), \code{family}, \code{alternative}, \code{delta},
		#'   \code{alpha}, \code{value} (estimate, SE or p-value), \code{lower} /
		#'   \code{upper} (CI), \code{status} of the call (\code{"ok"},
		#'   \code{"refused"}, \code{"nonest"}, \code{"error"},
		#'   \code{"timeout"}), \code{reason}, \code{message}, \code{warnings},
		#'   \code{secs}, \code{result} (a list column of the \code{edi_result}
		#'   each call returned; dropped on JSON export), and, on estimate rows,
		#'   procedure-validity / weighting columns: \code{regime}
		#'   (\code{"asymptotic"} or \code{"finite_sample"}, from the package's
		#'   procedure-regime registry), \code{n_eff} (the effective-sample-size
		#'   rule for this class, design and procedure and its realised value, e.g.
		#'   \code{"n_pairs = 25"}), the measured null calibration of the same
		#'   procedure from the calibration campaign shipped with EDI
		#'   (\code{measured_n}, the campaign sample size used, the largest not above
		#'   the number of subjects with a recorded response, or the smallest
		#'   available campaign \code{n} when there are fewer; \code{measured_formula},
		#'   the campaign category \code{~1} for unadjusted or \code{~.} for adjusted,
		#'   including covariate subsets. These summaries describe the campaign cell.
		#'   \code{measured_size} is the null rejection rate
		#'   at level 0.05, and \code{measured_coverage} is the coverage of the 95\%
		#'   interval, each with exact 95\% bounds \code{_lower} / \code{_upper};
		#'   \code{measured_campaign}, the campaign id and EDI commit; Monte Carlo
		#'   estimates for the same design, response type, class and covariate
		#'   formula (\code{~1} or \code{~.}), \code{NA} when the campaign has no
		#'   such cell; see \code{\link{get_inference_procedure_validity}}) and
		#'   \code{weight} (the row's combined-evidence
		#'   weight under \code{combined_evidence_weighting} /
		#'   \code{combined_evidence_estimands}) and
		#'   \code{combined_evidence_exclusion} (\code{"separation"} or
		#'   \code{"boundary"} when the row's model fit is separated or on a
		#'   boundary, so the row is left out of the combined p-value; \code{NA} otherwise).
		#'   Rows are grouped by
		#'   \code{estimand} (\code{NA} last), then \code{inference_class}; a
		#'   task's rows stay together in call order. The wide view (one row per
		#'   class x formula x estimand x estimate type x request) is
		#'   \code{$get_results(wide = TRUE)}; it is what the print table, plots
		#'   and combined evidence use. Further elements: \code{compute_conf_intervals},
		#'   \code{combined_evidence}
		#'   (\code{list(pval, stat, method = "cauchy_combination", n_classes_used,
		#'   n_estimand_groups, estimands_used, weighting, weights_used,
		#'   classes_used, excluded)} -- the Cauchy-combination-test p-value/statistic
		#'   across requests with finite p-values and finite, positive weights;
		#'   \code{weights_used}/\code{classes_used} are keyed by task id
		#'   \code{"<class>[<formula>]{<request>}"};
		#'   \code{excluded} gives, by task id, why a row with a p-value was left
		#'   out (\code{"separation"} or \code{"boundary"});
		#'   \code{pval = stat = NA_real_} if fewer than 2 are usable),
		#'   \code{design}, \code{alpha}, \code{resample_counts}
		#'   (\code{list(r, B)} as passed, \code{NULL} entries meaning method
		#'   defaults), \code{unavailable_due_to_missing_packages},
		#'   \code{plots} (\code{list(ci_forest)}; \code{ci_forest} is a named list
		#'   of one \pkg{gtable} grob per \code{estimand} -- the CI forest
		#'   stacked over its \dQuote{Estimates} box-and-whisker subplot; draw
		#'   with \code{grid::grid.draw()} or pass to \code{ggplot2::ggsave()} --
		#'   possibly empty -- rather than a single plot, since the visualization
		#'   is split one-per-estimand),
		#'   \code{files} (\code{list(html, pdf, json)}, each a
		#'   path or \code{NULL}; \code{pdf} is one multi-page PDF with one page
		#'   per estimand), \code{timestamp}, \code{total_secs}, and
		#'   \code{edi_version}. Results saved by EDI 1.0.x (wide
		#'   \code{results_table}) are not converted.
		# History: the plot list became one-per-estimand per user request
		# (2026-08-19), and the former separate `estimates` plot became the
		# box-and-whisker subplot of each CI forest (2026-08-21).
		run_all_inference = function(screen = TRUE, html = FALSE, alpha = 0.05, save_results_as_JSON = FALSE, plots = screen, pdf = FALSE,
				classes = NULL, exclude_classes = character(), max_secs_per_class = NULL, num_cores = 1L, formulas = NULL,
				procedures = NULL, quantities = NULL, basic_bootstrap = FALSE, output_dir = "~",
				r = NULL, B = NULL, estimate_type = "auto", estimand = "auto",
				combined_evidence_estimands = NULL,
				combined_evidence_weighting = c("estimand_grouped", "equal", "custom"),
				combined_evidence_weights = NULL) {
			# v1.1.0-TODO-299 (DECISION-v1.1.0-TODO-299as, amended 2026-12-15): the 1.0.x `methods` and
			# `compute_conf_intervals` arguments are gone (R's "unused argument" error); `procedures` /
			# `quantities` replace them (inst/extdata/unified_api_migration_map.csv).
			if (should_run_asserts()) {
				assertFlag(screen)
				assertFlag(html)
				assert_open_unit_interval(alpha)
				assertCharacter(output_dir, len = 1L, any.missing = FALSE)
				assertFlag(save_results_as_JSON)
				assertFlag(plots)
				assertFlag(pdf)
				assertFlag(basic_bootstrap)
				assertCharacter(classes, any.missing = FALSE, null.ok = TRUE)
				assertCharacter(exclude_classes, any.missing = FALSE)
				# Inf allowed: same as NULL (no limit). 0 is not: setTimeLimit(elapsed = 0) means
				# no limit while the fork dispatcher kills every task at once.
				# checkmate-loose: Inf means no per-class time limit.
				assertNumber(max_secs_per_class, lower = .Machine$double.xmin, null.ok = TRUE)
				assertCount(num_cores, positive = TRUE)
				assertCount(r, positive = TRUE, null.ok = TRUE)
				assertCount(B, positive = TRUE, null.ok = TRUE)
				if (!is.null(formulas)) {
					formulas_check = if (inherits(formulas, "formula")) list(formulas) else as.list(formulas)
					if (length(formulas_check) == 0L) {
						stop("InferenceSuite$run_all_inference: `formulas` must have at least one element if not NULL.")
					}
					for (f in formulas_check) {
						if (!inherits(f, "formula") && !(is.character(f) && length(f) == 1L && !is.na(f))) {
							stop(
								"InferenceSuite$run_all_inference: every element of `formulas` must be a formula ",
								"object or a single formula string, e.g. formulas = c(~ 1, ~ .) or ",
								"formulas = c(\"~ 1\", \"~ .\")."
							)
						}
					}
				}
				assertCharacter(combined_evidence_estimands, min.len = 1L, any.missing = FALSE, null.ok = TRUE)
			}
			# v1.1.0-TODO-299: `procedures` is NULL (every applicable sentinel and
			# type, minus the comprehensive slow paths) or a list of specs; each spec
			# becomes one task per applicable class.
			use_default_method_selection = is.null(procedures)
			resample_counts = list(r = if (is.null(r)) NULL else as.integer(r), B = if (is.null(B)) NULL else as.integer(B))
			procedure_requests = if (is.null(procedures)) NULL else run_all_inference_normalize_procedures(procedures, resample_counts)
			methods = if (is.null(procedure_requests)) EDI_INFERENCE_SUITE_METHOD_SENTINELS else unique(vapply(procedure_requests, `[[`, character(1L), "method"))
			type_requests = list()
			combined_evidence_weighting = match.arg(combined_evidence_weighting, c("estimand_grouped", "equal", "custom"))
			formulas = run_all_inference_normalize_formulas(formulas)
			if (!screen && !html) {
				stop("InferenceSuite$run_all_inference: at least one of `screen`/`html` must be TRUE.")
			}
			if (should_run_asserts()) {
				if (!is.null(classes)) {
					unknown = setdiff(classes, self$applicable_design_classes)
					if (length(unknown) > 0L) {
						stop(sprintf(
							"InferenceSuite$run_all_inference: unknown/inapplicable class(es) in `classes`: %s\n  Applicable: %s",
							paste(unknown, collapse = ", "), paste(self$applicable_design_classes, collapse = ", ")))
					}
				}
				if (length(exclude_classes) > 0L) {
					unknown = setdiff(exclude_classes, self$applicable_design_classes)
					if (length(unknown) > 0L) {
						stop(sprintf(
							"InferenceSuite$run_all_inference: unknown/inapplicable class(es) in `exclude_classes`: %s\n  Applicable: %s",
							paste(unknown, collapse = ", "), paste(self$applicable_design_classes, collapse = ", ")))
					}
				}
			}
			des_obj         = private$des_obj
			design_meta     = normalize_inference_design_metadata(des_obj)
			design_family   = if (isTRUE(design_meta$is_kk)) "kk_matched_pair" else "iid"
			response_type   = design_meta$response_type
			cls_names       = if (is.null(classes)) self$applicable_design_classes else classes
			cls_names       = setdiff(cls_names, exclude_classes)
			if (should_run_asserts()) {
				if (!is.null(combined_evidence_estimands)) {
					known_estimands = unique(stats::na.omit(vapply(cls_names, function(nm) {
						get_inference_class_metadata(nm)$estimand %||% NA_character_
					}, character(1L))))
					unknown_e = setdiff(combined_evidence_estimands, known_estimands)
					if (length(unknown_e) > 0L) {
						stop(sprintf(
							"InferenceSuite$run_all_inference: unknown `combined_evidence_estimands` value(s): %s\n  Declared estimands among these classes: %s",
							paste(unknown_e, collapse = ", "),
							if (length(known_estimands)) paste(known_estimands, collapse = ", ") else "(none declared)"
						))
					}
				}
				if (identical(combined_evidence_weighting, "custom")) {
					if (is.null(combined_evidence_weights) || is.null(names(combined_evidence_weights)) ||
							any(names(combined_evidence_weights) == "")) {
						stop(
							"InferenceSuite$run_all_inference: combined_evidence_weighting = \"custom\" requires ",
							"`combined_evidence_weights`, a named numeric vector (inference class name -> weight)."
						)
					}
					assertNumeric(combined_evidence_weights, finite = TRUE, any.missing = FALSE)
					if (any(combined_evidence_weights < 0)) {
						stop("InferenceSuite$run_all_inference: `combined_evidence_weights` must be non-negative.")
					}
					unknown_w = setdiff(names(combined_evidence_weights), cls_names)
					if (length(unknown_w) > 0L) {
						stop(sprintf(
							"InferenceSuite$run_all_inference: `combined_evidence_weights` names not among the classes being fit: %s",
							paste(unknown_w, collapse = ", ")
						))
					}
				} else if (!is.null(combined_evidence_weights)) {
					stop(
						"InferenceSuite$run_all_inference: `combined_evidence_weights` is only used when ",
						"combined_evidence_weighting = \"custom\"; got weighting = \"", combined_evidence_weighting, "\"."
					)
				}
			}
			# DECISION-v1.1.0-TODO-299aa (a): every estimate_type / estimand value runs for every class; a
			# class that does not support one records refused rows.
			estimate_type_values = run_all_inference_value_vector(estimate_type, "estimate_type")
			estimand_values = run_all_inference_value_vector(estimand, "estimand")
			quantities_for = run_all_inference_normalize_quantities(quantities)
			tasks = run_all_inference_build_tasks(
				cls_names, formulas, methods, des_obj, private$inference_params,
				type_requests, basic_bootstrap,
				exclude_comprehensive_slow_paths = use_default_method_selection,
				response_type = response_type,
				procedures = procedure_requests,
				quantities_for = quantities_for
			)
			run_all_inference_check_quantities_names(quantities_for, tasks, procedure_requests)
			# Whether any task makes a CI call: the live / print tables show the CI columns then.
			compute_conf_intervals = any(vapply(tasks, function(t) "ci" %in% t$quantities, logical(1L)))
			run_all_inference_check_param_boot_ci_B(tasks, alpha, compute_conf_intervals, resample_counts$B, des_obj)
			run_all_inference_check_min_usable_B(tasks, resample_counts$B)
			# v1.0.6-TODO-160: each task runs from its own seed (drawn once from the
			# caller's stream), so a seeded run is reproducible and the sequential and
			# fork paths give the same results. DECISION-v1.1.0-TODO-299aa (c): the seed is one per
			# request (class, formula, request), shared by its CI and p-value calls and by every
			# estimate_type / estimand value, so they use the same draws.
			# (pending ruling: EDI_INFERENCE_SUITE_SEED_PER_REQUEST = FALSE seeds each estimate_type /
			# estimand task on its own instead.)
			if (isTRUE(EDI_INFERENCE_SUITE_SEED_PER_REQUEST)) {
				task_seeds = run_all_inference_task_seeds(vapply(tasks, `[[`, character(1L), "result_name"))
				for (i in seq_along(tasks)) tasks[[i]]$seed = task_seeds[[i]]
				tasks = run_all_inference_expand_value_tasks(tasks, estimate_type_values, estimand_values)
			} else {
				tasks = run_all_inference_expand_value_tasks(tasks, estimate_type_values, estimand_values)
				task_seeds = run_all_inference_task_seeds(vapply(tasks, `[[`, character(1L), "result_name"))
				for (i in seq_along(tasks)) tasks[[i]]$seed = task_seeds[[i]]
			}
			n_total         = length(tasks)
			t_start         = Sys.time()
			results         = vector("list", n_total)
			names(results)  = vapply(tasks, `[[`, character(1L), "result_name")
			live_header     = if (screen && n_total > 0L) run_all_inference_build_live_table_header(tasks, des_obj, compute_conf_intervals, private$inference_params) else NULL

			# v1.0.7-TODO-130: with max_secs_per_class set, every task runs in a forked child
			# that the dispatcher can kill by PID, also at 1 core. In-process, setTimeLimit() was
			# swallowed by per-draw tryCatch()es (a 69 s ZINB reported ok at a 2 s limit) or halted
			# Rscript when it fired in native code.
			use_fork_cluster = (num_cores > 1L || (!is.null(max_secs_per_class) && is.finite(max_secs_per_class))) &&
				.Platform$OS.type == "unix"
			if (num_cores > 1L && !use_fork_cluster) {
				warning(
					"InferenceSuite$run_all_inference: num_cores > 1 is only supported via fork clusters ",
					"(Unix/Linux) -- falling back to num_cores = 1 (sequential) on this platform.",
					call. = FALSE
				)
			}

			if (use_fork_cluster && n_total > 0L) {
				# Fork clusters inherit the master process's entire memory via
				# copy-on-write, so this closure needs no clusterExport() --
				# des_obj/alpha/etc. are already in its enclosing frame. Screen
				# output cannot stream per-class as it completes here:
				# run_all_inference_fork_dispatch() is a single blocking call that returns only once
				# every worker has finished, so there is no meaningful per-row ETA
				# to show (deliberate design decision, not an oversight -- see
				# inference_suite_inspect.md's TODO-13).
				#
				# Cluster creation goes through the package's own
				# make_configured_fork_cluster() (globals.R) -- the same helper
				# set_num_cores()/get_global_fork_cluster() use -- rather than a
				# raw parallel::makeForkCluster() call, so this path gets the same
				# OMP/BLAS/data.table single-threading on every worker (avoids
				# oversubscription: num_cores forked workers each spawning their
				# own OpenMP thread pool), port-retry, and PSOCK fallback as every
				# other fork-cluster user in the package (see
				# parallel_fork_cluster_test_safety.md's TODO-4).
				if (screen) {
					cat(sprintf("Fitting %d task(s) across %d parallel workers...\n", n_total, num_cores))
					cat(live_header$header_lines, sep = "\n")
				}
				worker_fn = function(task) {
					params = private$inference_params[[task$cls_name]] %||% list()
					if (!is.null(task$model_formula)) {
						params$model_formula = task$model_formula
					}
					run_all_inference_with_task_seed(task$seed, function() run_all_inference_one_class(
						task$cls_name, des_obj, params, alpha, design_family, response_type, max_secs_per_class, task$method, task$type, compute_conf_intervals,
						resample_counts, task$procedure, task$seed, task$estimate_type, task$estimand,
						task$request, task$refusal, task$quantities
					), des_obj)
				}
				# Internal test-only escape hatch (parallel_fork_cluster_test_
				# safety.md's TODO-1): a real fork cluster is what's unsafe to
				# spin up unconditionally in CI (see TODO-4's OpenMP-after-fork
				# deadlock writeup), not this function's own task-building/
				# result-reassembly/screen-output logic around it. Setting
				# EDI_TESTING_DISABLE_FORK_CLUSTER=true (never set outside tests)
				# swaps the real makeForkCluster()/clusterApply() pair for a
				# same-process lapply() over the identical tasks/worker_fn, so
				# that surrounding logic gets safe, always-on CI coverage
				# independent of whether real OS-level forking is safe to
				# exercise here.
				if (identical(Sys.getenv("EDI_TESTING_DISABLE_FORK_CLUSTER"), "true")) {
					results_list = lapply(tasks, worker_fn)
				} else {
					# TODO-5 (parallel_fork_cluster_test_safety.md): per-task
					# mcparallel()/mccollect() scheduler with PID-level force-kill
					# on max_secs_per_class, NOT make_configured_fork_cluster() +
					# clusterApply() -- see run_all_inference_fork_dispatch()'s own
					# @details for why (a single hung worker can no longer block
					# every other task, and there is no cluster-protocol cleanup
					# step that a deadlocked worker can itself hang).
					results_list = run_all_inference_fork_dispatch(
						tasks, worker_fn, num_cores, max_secs_per_class, design_family, response_type, compute_conf_intervals
					)
				}
				names(results_list) = names(results)
				results = results_list
				if (screen) {
					for (i in seq_along(tasks)) {
						run_all_inference_print_row(run_all_inference_task_wide_row(results[[i]]), live_header$statics[[i]], live_header$widths, live_header$headers)
					}
					cat(strrep("-", live_header$total_width), "\n", sep = "")
					run_all_inference_print_live_cov_key(live_header$cov_key)
					run_all_inference_print_live_se_df_key(results)
					cat(sprintf(
						"Status: Completed in %s.\n",
						run_all_inference_fmt_completed_secs(as.numeric(difftime(Sys.time(), t_start, units = "secs")))
					))
				}
			} else {
				elapsed_secs_so_far = numeric(n_total)
				# Single progress bar lives at the bottom of the screen, redrawn
				# in place via "\r\033[K" (return to line start, clear it) as each
				# class completes; each just-finished class's result row prints
				# above it and scrolls into normal terminal history -- never a
				# separate bar line per row (per user request, 2026-08-19). The
				# header/rule print once, before the loop, using widths already
				# computed from the full task list -- estimand-grouped mid-stream
				# break lines are deliberately not attempted (rows stream in
				# completion order, not estimand order; see TODO-16a's own
				# "can't pre-sort without buffering" reasoning).
				if (screen) {
					cat(live_header$header_lines, sep = "\n")
					cat(run_all_inference_progress_bar_line(0L, n_total, elapsed_secs_so_far))
				}
				for (i in seq_along(tasks)) {
					task     = tasks[[i]]
					params   = private$inference_params[[task$cls_name]] %||% list()
					if (!is.null(task$model_formula)) {
						params$model_formula = task$model_formula
					}
					results[[i]] = run_all_inference_with_task_seed(task$seed, function() run_all_inference_one_class(
						task$cls_name, des_obj, params, alpha, design_family, response_type, max_secs_per_class, task$method, task$type, compute_conf_intervals,
						resample_counts, task$procedure, task$seed, task$estimate_type, task$estimand,
						task$request, task$refusal, task$quantities
					), des_obj)
					elapsed_secs_so_far[[i]] = sum(results[[i]]$secs, na.rm = TRUE)
					if (screen) {
						cat("\r\033[K")
						run_all_inference_print_row(run_all_inference_task_wide_row(results[[i]]), live_header$statics[[i]], live_header$widths, live_header$headers)
						cat(run_all_inference_progress_bar_line(i, n_total, elapsed_secs_so_far))
					}
				}
				if (screen) {
					cat("\r\033[K")
					if (n_total > 0L) {
						cat(strrep("-", live_header$total_width), "\n", sep = "")
						run_all_inference_print_live_cov_key(live_header$cov_key)
						run_all_inference_print_live_se_df_key(results)
					}
					cat(sprintf(
						"Status: Completed in %s.\n",
						run_all_inference_fmt_completed_secs(as.numeric(difftime(Sys.time(), t_start, units = "secs")))
					))
				}
			}
			if (screen) {
				n_unavail = length(self$unavailable_due_to_missing_packages)
				if (n_unavail > 0L) {
					cat(sprintf(
						"\nThe following Inference %s unavailable:\n",
						if (n_unavail == 1L) "class is" else "classes are"
					))
					cat(paste0("  ", run_all_inference_unavailable_footer_lines(self$unavailable_due_to_missing_packages)), sep = "\n")
				}
			}
			# DECISION-v1.1.0-TODO-299y: long storage, one row per call. Each task's estimate row gets the
			# procedure-validity columns (v1.0.5 TODO-194, read from the procedure-regime / convergence
			# registry for the task's procedure kind on this design's realised data) and, below, its
			# combined-evidence weight.
			task_kinds = vapply(tasks, function(t) as.character(t$method %||% NA_character_), character(1L))
			task_classes = vapply(tasks, `[[`, character(1L), "cls_name")
			validity = edi_inference_validity_columns(des_obj, task_classes, task_kinds)
			# v1.0.7-TODO-16 item 3: the measured null size / coverage of the same procedure from the shipped
			# calibration campaign table, next to the expected rate (NA where the campaign has no such cell).
			task_cov = vapply(results, function(r) as.character(r$cov_model[1L] %||% NA_character_), character(1L))
			measured = edi_inference_validity_measured_columns(des_obj, task_classes, task_kinds, task_cov)
			for (i in seq_along(results)) {
				est_row = which(results[[i]]$quantity == "estimate")
				if (length(est_row)) {
					results[[i]]$regime[est_row] = validity$regime[[i]]
					results[[i]]$n_eff[est_row] = validity$n_eff[[i]]
					for (mc in EDI_INFERENCE_SUITE_MEASURED_COLUMNS) results[[i]][[mc]][est_row] = measured[[mc]][[i]]
				}
			}
			results = run_all_inference_spread_fit_problems(results)
			# TODO-16a: tasks grouped by estimand (NA last), then by class; a task's rows stay together in
			# call order. `row_ids` (the task ids "<class>[<formula>]{<request>}") key the weights, since a
			# class can have several tasks.
			wide = run_all_inference_wide(run_all_inference_bind_rows(results))
			row_ids = names(results)
			sort_idx = if (nrow(wide)) order(wide$estimand, wide$inference_class, na.last = TRUE) else integer()
			wide = wide[sort_idx, , drop = FALSE]
			results = results[sort_idx]
			row_ids = row_ids[sort_idx]
			rownames(wide) = NULL
			attr(wide, "compute_conf_intervals") = compute_conf_intervals
			wide$weight = run_all_inference_compute_combined_evidence_weights(
				wide, combined_evidence_weighting,
				estimands = combined_evidence_estimands, custom_weights = combined_evidence_weights
			)
			for (i in seq_along(results)) {
				results[[i]]$weight[results[[i]]$quantity == "estimate"] = wide$weight[[i]]
			}
			long = run_all_inference_bind_rows(results)
			attr(long, "compute_conf_intervals") = compute_conf_intervals
			combined_usable = is.finite(wide$weight) & wide$weight > 0
			combined = run_all_inference_combine_pvalues(wide$pval, wide$weight)
			excluded_rows = run_all_inference_excluded_rows(wide)
			if (!is.null(combined_evidence_estimands)) excluded_rows = excluded_rows & wide$estimand %in% combined_evidence_estimands
			out = list(
				results = long,
				compute_conf_intervals = compute_conf_intervals,
				design = list(
					response_type = response_type, design_family = design_family,
					design_class = class(des_obj)[[1L]], n = des_obj$get_n()
				),
				alpha = alpha,
				resample_counts = resample_counts,
				unavailable_due_to_missing_packages = self$unavailable_due_to_missing_packages,
				combined_evidence = list(
					pval = combined$pval,
					stat = combined$stat,
					method = "cauchy_combination",
					n_classes_used = combined$n_used,
					n_estimand_groups = length(unique(stats::na.omit(wide$estimand[combined_usable]))),
					estimands_used = sort(unique(stats::na.omit(wide$estimand[combined_usable]))),
					weighting = combined_evidence_weighting,
					weights_used = stats::setNames(wide$weight, row_ids),
					classes_used = row_ids[combined_usable],
					excluded = stats::setNames(wide$combined_evidence_exclusion[excluded_rows], row_ids[excluded_rows])
				),
				plots = list(ci_forest = list()),
				files = list(html = NULL, pdf = NULL, json = NULL),
				timestamp = format(Sys.time(), "%Y%m%d_%H%M%S"),
				total_secs = as.numeric(difftime(Sys.time(), t_start, units = "secs")),
				edi_version = as.character(utils::packageVersion("EDI"))
			)
			class(out) = c("EDIInferenceSuiteResults", "list")
			if (screen) {
				breakdown = run_all_inference_per_estimand_breakdown_lines(wide)
				if (length(breakdown) > 0L) {
					cat("\n", paste(breakdown, collapse = "\n"), "\n", sep = "")
				}
				exclusion_key = run_all_inference_exclusion_key_lines(wide)
				if (length(exclusion_key)) {
					cat("\n", sub(" (weight = excl)", "", EDI_INFERENCE_SUITE_EXCLUSION_KEY_HEADING, fixed = TRUE), ":\n",
						paste0("  ", exclusion_key, collapse = "\n"), "\n", sep = "")
				}
				cat("\n", run_all_inference_combined_evidence_summary_line(out$combined_evidence), "\n", sep = "")
			}
			if (plots || pdf || html) {
				out$plots = run_all_inference_build_plots(wide, alpha)
			}
			if (plots) {
				for (p in out$plots$ci_forest) tryCatch(run_all_inference_draw_plot(p), error = function(e) invisible(NULL))
			}
			# `output_dir` defaults to `~` (per user request, 2026-08-26), not
			# `getwd()` -- these calls are routinely made from inside the
			# package's own source tree (a demo/dev script run with `Rscript`
			# from `R/EDI/`), and a stray HTML/PDF/JSON report left in `getwd()`
			# there is exactly the kind of untracked file that can accidentally
			# end up bundled into a source tarball (`R CMD build`) or committed.
			# `path.expand()` resolves `"~"` once here; every path below is
			# already absolute by construction, whatever `output_dir` was.
			output_dir_expanded = path.expand(output_dir)
			if (pdf && length(out$plots$ci_forest) > 0L) {
				pdf_path = file.path(output_dir_expanded, sprintf("inference_suite_results_ci_forest_%s.pdf", out$timestamp))
				run_all_inference_save_plots_pdf(out$plots, pdf_path)
				out$files$pdf = pdf_path
			}
			if (html) {
				html_path = file.path(output_dir_expanded, sprintf("inference_suite_results_%s.html", out$timestamp))
				writeLines(run_all_inference_render_html(out), html_path, useBytes = TRUE)
				out$files$html = html_path
				utils::browseURL(html_path)
			}
			if (save_results_as_JSON) {
				if (!requireNamespace("jsonlite", quietly = TRUE)) {
					warning(
						"InferenceSuite$run_all_inference: the 'jsonlite' package is not installed -- ",
						"skipping save_results_as_JSON. Install 'jsonlite' to enable it.",
						call. = FALSE
					)
				} else {
					json_path = file.path(output_dir_expanded, sprintf("inference_suite_results_%s.json", out$timestamp))
					json_out = out[setdiff(names(out), "plots")]
					json_out$results = run_all_inference_long_for_export(json_out$results)
					jsonlite::write_json(json_out, json_path, auto_unbox = TRUE, null = "null", na = "null")
					out$files$json = json_path
				}
			}
			private$last_results = out
			if (is.na(combined$pval) && any(excluded_rows)) {
				warning(structure(
					class = c("edi_combined_evidence_unavailable_warning", "warning", "condition"),
					list(message = sprintf(paste0(
						"InferenceSuite: the combined p-value is NA. %d p-value(s) were left out because their model fit is ",
						"separated or on a boundary of the parameter space, and %s. The results table still has every row. Suppress with ",
						"suppressWarnings(expr, classes = \"edi_combined_evidence_unavailable_warning\")."),
						sum(excluded_rows), if (combined$n_used) "only one other is left, so there is nothing to combine" else "no other is left"),
						call = NULL, n_excluded = sum(excluded_rows), n_used = combined$n_used)
				))
			}
			invisible(out)
		},
		#' @description The results of the last \code{run_all_inference()} call:
		#'   its long table (one row per call), or
		#'   with \code{wide = TRUE} the wide view, one row per class x formula x
		#'   estimand x estimate type x request.
		#' @param wide \code{FALSE} (default) for the long table, \code{TRUE} for
		#'   the wide view: the identifying columns, \code{request} and
		#'   \code{family}, then \code{estimate}, \code{se}, \code{pval},
		#'   \code{pval_status}, \code{ci_lower}, \code{ci_upper},
		#'   \code{ci_status}, the task's overall \code{status}, its
		#'   \code{message}, \code{warnings} and \code{secs}, and \code{regime},
		#'   \code{n_eff}, \code{weight}, \code{combined_evidence_exclusion}.
		#' @param drop_result \code{FALSE} (default). \code{TRUE} drops the long
		#'   table's \code{result} list column (as CSV / JSON export does).
		#' @return A \code{data.frame}; \code{NULL} before the first run.
		get_results = function(wide = FALSE, drop_result = FALSE) {
			if (should_run_asserts()) {
				assertFlag(wide)
				assertFlag(drop_result)
			}
			if (is.null(private$last_results)) return(NULL)
			long = private$last_results$results
			if (isTRUE(wide)) return(run_all_inference_wide(long))
			if (isTRUE(drop_result)) run_all_inference_long_for_export(long) else long
		}
	),
	private = list(
		des_obj          = NULL,
		inference_params = NULL,
		last_results     = NULL
	)
)

#' Print an InferenceSuite results table
#'
#' Prints the wide view of the results from an \code{\link[EDI:InferenceSuite]{InferenceSuite}}
#' \code{run_all_inference()} call -- the same table \code{screen = TRUE} prints during
#' the call itself, so a user who assigned the return value and later types its name
#' (or calls \code{print()} on it) sees a readable table rather than a raw nested list
#' dump. The table itself is rendered by
#' \code{run_all_inference_format_pretty_table()}: rows sorted by
#' \code{estimand}, with a double rule under the header and a single rule
#' between \code{estimand} groups and at the bottom, class names and
#' \code{estimand} values shortened for display (never the underlying
#' results values), and a \code{cov_model} letter-key legend
#' appended when applicable -- see that function's own documentation for
#' the exact column-by-column rendering rules. Under the table, an
#' \code{"SE / df key"} lists, one line per class and request, the resolved
#' \code{se} and \code{df} of the request as \code{\link{procedure_used}()}
#' reports them (e.g. \code{se = "HC2", df = "bell_mccaffrey", reference:
#' t(30.16)}, the reference distribution a df rule gave); requests whose
#' procedure has no standard error (e.g. a randomization test) are left out.
#' The live \code{screen = TRUE} table and the HTML report print the same key.
#' The \code{se} column of a Wald request is the standard error of that
#' request's own \code{se}.
#' @param x An \code{EDIInferenceSuiteResults} object, as returned by
#'   \code{InferenceSuite$run_all_inference()}.
#' @param ... Ignored; present for S3 consistency with the generic.
#' @return \code{x}, invisibly.
#' @export
print.EDIInferenceSuiteResults = function(x, ...) {
	# v1.0.7-TODO-133: one class can produce several rows (one per method), so the header
	# reports both counts instead of calling the row count "class(es)".
	wide = run_all_inference_wide(x$results)
	n_rows = nrow(wide)
	n_classes = length(unique(wide$inference_class))
	cat(sprintf(
		"<EDIInferenceSuiteResults> %d row%s / %d class%s -- Design: %s (response: %s), n = %s\n",
		n_rows, if (n_rows == 1L) "" else "s", n_classes, if (n_classes == 1L) "" else "es",
		design_class_short_label(x$design$design_class), x$design$response_type,
		x$design$n
	))
	cat(run_all_inference_format_pretty_table(wide), sep = "\n")
	breakdown = run_all_inference_per_estimand_breakdown_lines(wide)
	if (length(breakdown) > 0L) {
		cat("\n", paste(breakdown, collapse = "\n"), "\n", sep = "")
	}
	cat("\n", run_all_inference_combined_evidence_summary_line(x$combined_evidence), "\n", sep = "")
	invisible(x)
}

#' Summarizes an \code{\link[EDI:InferenceSuite]{InferenceSuite}} \code{run_all_inference()}
#' result: counts by \code{status}, the estimate range across \code{status == "ok"}
#' classes, and how many reject at \code{alpha}
#' @param object An \code{EDIInferenceSuiteResults} object, as returned by
#'   \code{InferenceSuite$run_all_inference()}.
#' @param ... Ignored; present for S3 consistency with the generic.
#' @return An object of class \code{summary.EDIInferenceSuiteResults}, printable via its
#'   own \code{print} method.
#' @export
summary.EDIInferenceSuiteResults = function(object, ...) {
	tbl = run_all_inference_wide(object$results)
	ok = tbl[tbl$status == "ok", , drop = FALSE]
	structure(
		list(
			# Distinct classes, not rows: `methods = NULL` (default) fans out to
			# one row per applicable request per class, so nrow(tbl) can
			# substantially exceed the number of classes actually fit.
			n_classes = length(unique(tbl$inference_class)),
			# v1.0.7-TODO-133: status_counts and n_significant count rows, so the row total is
			# reported (and printed) alongside the class count.
			n_rows = nrow(tbl),
			status_counts = table(factor(tbl$status, levels = EDI_INFERENCE_SUITE_CALL_STATUSES)),
			estimate_range = if (nrow(ok) > 0L) range(ok$estimate, na.rm = TRUE) else c(NA_real_, NA_real_),
			alpha = object$alpha,
			# v1.0.7-TODO-134: a valid p-value counts even when the estimate alone is nonestimable.
			n_significant = sum(tbl$status %in% c("ok", "nonest") & run_all_inference_usable_pvalues(tbl) & tbl$pval < object$alpha)
		),
		class = "summary.EDIInferenceSuiteResults"
	)
}

#' @param x A \code{summary.EDIInferenceSuiteResults} object, as returned by
#'   \code{\link{summary.EDIInferenceSuiteResults}}.
#' @param ... Ignored; present for S3 consistency with the generic.
#' @return \code{x}, invisibly.
#' @export
#' @rdname summary.EDIInferenceSuiteResults
print.summary.EDIInferenceSuiteResults = function(x, ...) {
	cat("InferenceSuite$run_all_inference() summary\n")
	cat(sprintf("  classes:            %d\n", x$n_classes))
	# v1.0.7-TODO-133: the status breakdown and the significance count are per row, not per
	# class; say so. `n_rows` falls back to the status total for an object built before it existed.
	n_rows = x$n_rows %||% sum(x$status_counts)
	cat(sprintf("  rows:               %d\n", n_rows))
	for (nm in names(x$status_counts)) {
		cat(sprintf("    %-13s %d\n", paste0(nm, ":"), x$status_counts[[nm]]))
	}
	cat(sprintf(
		"  estimate range:     [%s, %s]\n",
		if (is.na(x$estimate_range[1])) "NA" else formatC(x$estimate_range[1], digits = 4, format = "g"),
		if (is.na(x$estimate_range[2])) "NA" else formatC(x$estimate_range[2], digits = 4, format = "g")
	))
	cat(sprintf("  significant rows (alpha = %g): %d\n", x$alpha, x$n_significant))
	invisible(x)
}
