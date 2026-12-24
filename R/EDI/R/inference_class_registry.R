#' Inference Class Metadata Registry
#'
#' The registry is the source of truth for structural metadata used by the
#' future shallow inference hierarchy. It is intentionally separated from R6
#' generator environments so metadata can be validated without instantiating
#' inference classes.
#'
#' @keywords internal
#' @noRd
EDI_INFERENCE_CLASS_REGISTRY = new.env(parent = emptyenv())
EDI_INFERENCE_EFFECTIVE_COMPONENTS_CACHE = new.env(parent = emptyenv())
# v1.1.0-TODO-332: get_design_class_excluded_inference_capabilities() answers, per design class vector.
EDI_DESIGN_EXCLUDED_INFERENCE_CAPABILITIES_CACHE = new.env(parent = emptyenv())
EDI_INFERENCE_EFFECTIVE_CAPABILITIES_CACHE = new.env(parent = emptyenv())
# Per-class supported estimate types (get_inference_class_estimate_types()).
EDI_INFERENCE_ESTIMATE_TYPES_CACHE = new.env(parent = emptyenv())

# Capabilities whose static, class-name-only answer (from EDI_COMPONENT_SPECS'
# provides_capabilities) can disagree with a specific constructed object,
# because the private method that actually gates the capability is
# conditional on a constructor argument rather than a fixed TRUE/FALSE (e.g.
# InferenceSurvivalCoxPHRegr's supports_likelihood_tests() is FALSE for a
# left- or interval-censored response).
# get_effective_capabilities() consults this mapping only when called with a
# live object (see below) -- never for the name-only, cached fast path, so
# it can't affect that path's cost or behavior.
#
# Deliberately a short, hand-curated, evidence-based list, not an
# auto-derived one: EDI_COMPONENT_SPECS' provides_private_methods often
# contains several "supports_*" methods per capability (e.g.
# ParametricLikelihoodBootstrap alone has five), and at least one method
# name (supports_lik_ratio_param_bootstrap) is reused by a second, unrelated
# component (CountLikelihoodPlumbing) for a *different* capability
# (count_likelihood_plumbing) -- naively matching by name would silently
# pick the wrong gate for that component. Each entry here was individually
# confirmed to be the single, unambiguous root gate for its capability.
EDI_INFERENCE_LIVE_CAPABILITY_GATES = list(
	bayesian_bootstrap = "supports_bayesian_bootstrap",
	parametric_likelihood_bootstrap = "supports_lik_ratio_param_bootstrap",
	bartlett_approximation = "supports_bartlett_likelihood_ratio_approx"
)

EDI_INFERENCE_ALLOWED_LIKELIHOOD_TIERS = c("none", "quasi", "partial", "full")

# v1.1.0-TODO-299 (unified_procedure_api.md §4c, §5): classes whose analytic procedures (the Wald test
# and the class's own asymptotic test) need a data condition, declared as a named predicate
# (EDI_UNIFIED_PREDICATES, registered in unified_api_family_wald_asymp.R). Where the predicate fails,
# the 1.0.x compute_asymp_confidence_interval() / compute_asymp_two_sided_pval() returned another
# procedure's result; `otherwise` names that procedure (a registered shorthand) and `control` the
# edi_control() values the 1.0.x call passed (compute_asymp_two_sided_pval() called the bootstrap
# p-value with na.rm = TRUE). DECISION-v1.1.0-TODO-299x (owner 2026-12-06, option (d)): there is no
# default procedure there. procedure = "auto" resolves to the class default as usual, and it and an
# explicit edi_wald() / edi_asymp(test = "native") are refused with edi_unsupported_procedure naming
# `otherwise` (the 1.0.x silent result) and the jackknife-Wald. `auto_falls_back = TRUE` would instead make
# "auto" resolve to `otherwise` with `control` (the first Phase 3 build); no class uses it.
# (edi_unified_data_default_procedure() and the families' post_validate hooks read this table).
# Both entries: a left- or interval-censored response is fitted by the Turnbull NPMLE, whose
# contrasts have no analytic standard error; the documented variance strategy is the nonparametric
# bootstrap (TODO-8 of interval_censored_survival_response.md, explicit since v1.0.6-TODO-225).
EDI_INFERENCE_ANALYTIC_DATA_REQUIREMENTS = list(
	InferenceSurvivalKMDiff = list(requires = "no_interval_censoring", otherwise = "bootstrap", control = list(na.rm = TRUE)),
	InferenceSurvivalRestrictedMeanDiff = list(requires = "no_interval_censoring", otherwise = "bootstrap", control = list(na.rm = TRUE))
)

# Transitional corrections for legacy deep-inheritance classes whose parent
# ladder supplies ParametricLikelihoodBootstrap even though the concrete class
# explicitly disables that operation. Remove each entry when the class is
# migrated to shallow component composition and no longer inherits the
# capability accidentally.
EDI_INFERENCE_LEGACY_EXCLUDED_CAPABILITIES = list(
	InferenceIncidKKCondLogitGLMMIVWC = "parametric_likelihood_bootstrap",
	InferenceIncidKKCondLogitGLMMOneLik = "parametric_likelihood_bootstrap",
	InferenceIncidModifiedPoisson = "parametric_likelihood_bootstrap"
)

# Deliberate capability opt-outs for concrete shallow-composition classes.
# Unlike EDI_INFERENCE_LEGACY_EXCLUDED_CAPABILITIES, these are not migration
# artifacts: each entry records an operation that the class must not advertise
# until its estimator-specific implementation is statistically aligned with
# the class's primary estimator.
# Ordinal estimators whose reported treatment effect is a model coefficient.
# Generic randomization-CI inversion imposes a nonzero null by adding `delta`
# to the observed ordinal category codes. That operation changes the response
# support and is not a sharp-null transformation for any of these estimands.
# Keep this list separate from genuinely randomization-compatible ordinal
# statistics (rank, sign, ridit, and marginal-mean estimands).
EDI_ORDINAL_MODEL_COEFFICIENT_INFERENCE_CLASSES = c(
	"InferenceOrdinalAdjCatLogitRegr",
	"InferenceOrdinalCauchitRegr",
	"InferenceOrdinalCloglogRegr",
	"InferenceOrdinalContRatioRegr",
	"InferenceOrdinalKKCLMM",
	"InferenceOrdinalKKCLMMCauchit",
	"InferenceOrdinalKKCLMMCloglog",
	"InferenceOrdinalKKCLMMProbit",
	"InferenceOrdinalKKCondAdjCatLogitRegr",
	"InferenceOrdinalKKGEE",
	"InferenceOrdinalKKGLMM",
	"InferenceOrdinalOrderedProbitRegr",
	"InferenceOrdinalPartialProportionalOddsRegr",
	"InferenceOrdinalPropOddsRegr",
	"InferenceOrdinalStereotypeLogitRegr"
)

inference_is_ordinal_model_coefficient_class = function(name) {
	length(name) == 1L && !is.na(name) &&
		name %in% EDI_ORDINAL_MODEL_COEFFICIENT_INFERENCE_CLASSES
}

# Survival classes whose treatment-effect estimand is a log hazard ratio.
# The generic randomization CI inverts an accelerated-failure-time sharp null
# (treated times multiplied by exp(delta); `transform_responses = "log"`), so
# its `delta` axis is a log *time* ratio. A Cox-type estimate lives on the
# log *hazard* ratio axis, and the Cox model estimates no shape parameter
# that would link the two (only a Weibull does: log HR = -shape * delta). The
# CI driver seeds and brackets the search from the estimate, i.e. on the
# wrong axis, and returns bounds that are not a CI for anything -- verified
# 2026-09-04 on a Weibull DGP (randomization_ci_construction_audit.md, section A).
# `InferenceSurvivalStratCoxPHRegr` had refused for exactly this reason since
# before that audit; the other five had not. All six are excluded from the
# `randomization_ci` capability below (so `InferenceSuite` never offers it,
# as for incidence) and refused on a direct call in
# `InferenceRandCI$compute_ci(procedure = edi_randomization())`. The randomization-
# *bootstrap* CI is untouched: it is a percentile interval of the
# resample-and-reassign distribution of the estimate, not a delta inversion,
# and stays on the estimate's own scale. Must agree with the
# `"log_hazard_ratio"` entries of `EDI_INFERENCE_ESTIMAND_TAGS` (defined later
# in this file; a test pins the agreement, since the tag table is not yet
# available when `EDI_INFERENCE_EXCLUDED_CAPABILITIES` is built below).
EDI_LOG_HAZARD_RATIO_INFERENCE_CLASSES = c(
	"InferenceSurvivalCoxPHRegr",
	"InferenceSurvivalKKLWACoxPHIVWC",
	"InferenceSurvivalKKLWACoxPHOneLik",
	"InferenceSurvivalKKStratCoxPHIVWC",
	"InferenceSurvivalKKStratCoxPHOneLik",
	"InferenceSurvivalStratCoxPHRegr"
)

inference_is_log_hazard_ratio_class = function(name) {
	length(name) == 1L && !is.na(name) &&
		name %in% EDI_LOG_HAZARD_RATIO_INFERENCE_CLASSES
}

# TODO-119 (2026-10-22): classes whose estimand is a raw-scale quantity (a mean
# difference of the proportion / count / ordinal score, or a rank / probability
# effect) for EVERY response type they support, so the generic randomization CI
# -- which inverts a logit shift (proportion), a log shift (count) or an
# additive shift of the integer levels (ordinal) -- can never return bounds on
# the estimand's own scale. Excluded from the `randomization_ci` capability and
# refused on a direct call. Classes that also serve continuous responses
# (e.g. InferenceAllSimpleAverageDiff) keep the capability and are refused per
# response type by `inference_randomization_ci_scale_mismatch()`.
EDI_RAND_CI_SHIFT_SCALE_MISMATCH_CLASSES = c(
	"InferencePropGCompMeanDiff",
	"InferenceOrdinalGCompMeanDiff",
	"InferenceOrdinalJonckheereTerpstraTest",
	"InferenceOrdinalPairedSignTest",
	"InferenceOrdinalRidit"
)

# G4-C R4A (2026-10-25): classes whose randomization-bootstrap CI (every type:
# percentile, studentized, symmetric-percentile-t, smoothed) inverts a shift on a
# different scale than compute_estimate(). For RestrictedMeanDiff the survival
# shift is multiplicative in time (transform "log"), so the bounds are for a
# log-time ratio, not the RMST difference (R4 measured the mismatch; the class
# already refuses the plain randomization CI for the same reason). No shift of
# censored times moves the RMST difference by exactly delta, so there is no
# drop-in fix. Excluded from the `randomization_bootstrap_ci` capability and
# refused on a direct call; the randomization-bootstrap p-value at delta = 0 stays.
EDI_RAND_BOOTSTRAP_CI_SCALE_MISMATCH_CLASSES = c(
	"InferenceSurvivalRestrictedMeanDiff"
)

inference_stop_rand_bootstrap_ci_scale_mismatch = function(class_name) {
	stop(structure(
		class = c("edi_rand_bootstrap_ci_scale_mismatch_refused", "edi_unsupported_procedure_error", "edi_unsupported_procedure", "error", "condition"),
		list(call = NULL, message = paste0(
			"Randomization-bootstrap confidence intervals are not supported for ", class_name,
			": the interval inverts a multiplicative (log-time) shift of the survival response, so its ",
			"bounds are for a log-time ratio, not the restricted-mean-survival-time difference this class ",
			"estimates. Use compute_ci() or compute_ci(procedure = edi_bootstrap()). ",
			"The randomization and randomization-bootstrap p-values at delta = 0 remain available."
		))
	))
}

# v1.0.6-TODO-130: under a non-conditional estimand the randomization and randomization-bootstrap CIs are
# refused. Since v1.1.0-TODO-299 (Phase 4) the refusal is the estimand registry's (edi_estimand_supports_family(),
# unified_api_estimand.R) at the verb gate; the old per-method stop is gone with the old methods.

# TODO-119 capability audit (2026-10-22): survival-only classes whose own
# compute_rand_confidence_interval() override always refuses (LogRank /
# GehanWilcox / RestrictedMeanDiff / KMDiff stop() on the unit mismatch;
# DepCensTransformRegr signals an unsupported procedure and returns NA bounds).
# Like the log-hazard-ratio classes they serve only survival responses, so
# they lose the `randomization_ci` capability at class level (below).
EDI_RAND_CI_CLASS_OVERRIDE_REFUSING_CLASSES = c(
	"InferenceSurvivalDepCensTransformRegr",
	"InferenceSurvivalGehanWilcox",
	"InferenceSurvivalKMDiff",
	"InferenceSurvivalLogRank",
	"InferenceSurvivalRestrictedMeanDiff"
)

# DECISION-v1.1.0-TODO-299g cost guard (unified_procedure_api.md R6, v1.1.0-TODO-299 Phase 5): classes whose own
# (refit) randomization statistic is closed form per assignment: a mean / rank / table statistic or a
# least-squares fit, with no iterative refit. edi_randomization(enumeration = "auto") enumerates designs with up to
# N_W = max_N_W_exact_enumeration assignments (default 10,000, DECISION-v1.1.0-TODO-299aq) for these (and for the
# score statistic on any class); every other class enumerates only up to the smaller of that and the Monte Carlo
# r the enumeration replaces. GLM / GLMM / frailty / Cox / quantile / robust refits are not
# listed (v1.1.0-TODO-302 / -304); neither is the studentized statistic (v1.1.0-TODO-289) until its
# per-assignment SE is shown to be closed form.
EDI_RAND_CHEAP_REFIT_STATISTIC_CLASSES = c(
	"InferenceAllSimpleAverageDiff",
	"InferenceAllSimpleMeanDiffPooledVar",
	"InferenceAllSimpleWilcox",
	"InferenceContinOLS",
	"InferenceContinLin",
	"InferenceIncidRiskDiff",
	"InferenceIncidWald",
	"InferenceOrdinalRidit",
	"InferenceOrdinalPairedSignTest",
	"InferenceOrdinalJonckheereTerpstraTest",
	"InferenceSurvivalLogRank",
	"InferenceSurvivalGehanWilcox"
)

# Returns a character reason when the generic randomization-CI inversion would
# put its bounds on a different scale than `compute_estimate()` for this class
# and response type, else NULL. `classes` is `class(self)`; `is_model_scale` is
# `inference_uses_model_scale_randomization_transform(self)`.
inference_randomization_ci_scale_mismatch = function(classes, resp_type, is_model_scale) {
	if (any(classes %in% EDI_RAND_CI_SHIFT_SCALE_MISMATCH_CLASSES)) {
		return(paste0(
			"its estimand is a raw-scale mean difference / rank effect, but the sharp null is imposed as ",
			switch(resp_type, proportion = "a logit shift", count = "a log (multiplicative) shift",
				ordinal = "an additive shift of the integer levels (a step-function p-value)", "a shift on another scale"),
			", so the inverted delta bounds are not bounds on the estimand"
		))
	}
	if (resp_type %in% c("proportion", "count")) {
		tags = unlist(EDI_INFERENCE_ESTIMAND_TAGS[intersect(classes, names(EDI_INFERENCE_ESTIMAND_TAGS))], use.names = FALSE)
		raw_scale = length(tags) > 0L && any(tags %in% c("mean_difference", "hodges_lehmann_shift"))
		if (!isTRUE(is_model_scale) || raw_scale) {
			return(paste0(
				"the search inverts a ", if (identical(resp_type, "proportion")) "logit" else "log",
				" shift of the ", resp_type, " response, but this class's estimate is on the raw response scale, ",
				"so the delta bounds are not on the scale of the estimate (or of its asymptotic CI)"
			))
		}
	}
	# TODO-119 audit (2026-10-22): survival responses are inverted on a log-time
	# shift, so a raw-scale (time-unit) mean-difference / Hodges-Lehmann estimate
	# is also on a different scale than the delta bounds (e.g. generic
	# InferenceAllSimpleAverageDiff on survival: asymptotic CI [-3.3, 2.7] vs rand
	# CI [-0.38, 0.93]). Model-scale survival classes (log_time_ratio) are unaffected.
	if (identical(resp_type, "survival")) {
		tags = unlist(EDI_INFERENCE_ESTIMAND_TAGS[intersect(classes, names(EDI_INFERENCE_ESTIMAND_TAGS))], use.names = FALSE)
		if (length(tags) > 0L && any(tags %in% c("mean_difference", "hodges_lehmann_shift"))) {
			return(paste0(
				"the search inverts a log-time shift of the survival response, but this class's estimate is on the raw ",
				"time scale, so the delta bounds are not on the scale of the estimate (or of its asymptotic CI)"
			))
		}
	}
	NULL
}

# TODO-119 capability audit (2026-10-22): registered lineage (the class plus its
# registry ancestors) of an inference class, for the name-only path of
# inference_response_type_excluded_capabilities(). Walks the registry env
# directly (no inference_class_registry_as_list() copy) because
# get_effective_capabilities() calls this on every des_obj-aware lookup.
inference_registered_class_lineage = function(name) {
	lineage = name
	current = name
	while (exists(current, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)) {
		parent = get(current, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)$parent
		if (is.null(parent) || parent %in% lineage) break
		lineage = c(lineage, parent)
		current = parent
	}
	lineage
}

# TODO-119 capability audit (2026-10-22): capabilities that class `name`
# (lineage `classes`, static capabilities `capabilities`) advertises at class
# level but statically refuses for `response_type`. Only `randomization_ci`
# today, for (a) incidence (compute_rand_confidence_interval() refuses every
# incidence response, 2026-08-27, incidence_randomization_cis.md) and (b) the
# shift-scale mismatches of inference_randomization_ci_scale_mismatch(), which
# is the same predicate the CI itself refuses with. The data-dependent exact-0/1
# refusal (inference_randomization_ci_exact_zero_one_refusal()) cannot be
# decided from (class, response type), so it is NOT applied here: logit-shift
# proportion classes keep advertising `randomization_ci` and refuse per data set
# with class `edi_rand_ci_exact_zero_one_refused`.
inference_response_type_excluded_capabilities = function(name, response_type, classes = NULL, capabilities = NULL) {
	if (!is.character(response_type) || length(response_type) != 1L || is.na(response_type)) return(character())
	if (is.null(capabilities)) capabilities = get_effective_capabilities(name)
	# DECISION-v1.1.0-TODO-299ah (revised ruling 2026-12-07): a response type whose randomization sharp null has no
	# shift (ordinal) refuses the randomization and bootstrap-randomization intervals (rand_shift_undefined_for_response_type,
	# edi_unified_check_rand_shift_delta()), so it does not advertise them (v1.1.0-TODO-299).
	if (response_type %in% EDI_ESTIMAND_SHIFT_REFUSED_RESPONSE_TYPES) {
		return(intersect(c("randomization_ci", "randomization_bootstrap_ci"), capabilities))
	}
	# v1.1.0-TODO-299 Phase 4 review: an incidence response refuses the bootstrap-randomization interval too (a 0/1
	# response cannot be shifted to invert the test; compute_rand_bootstrap_confidence_interval_private() raises
	# randomization_bootstrap_ci_incidence_not_supported unless the statistic is a user's custom one, and no
	# registered class with this capability takes one), so it is not advertised.
	if (identical(response_type, "incidence")) return(intersect(c("randomization_ci", "randomization_bootstrap_ci"), capabilities))
	if (!("randomization_ci" %in% capabilities)) return(character())
	if (is.null(classes)) classes = inference_registered_class_lineage(name)
	is_model_scale = inference_model_scale_randomization_transform_for(classes, capabilities)
	if (!is.null(inference_randomization_ci_scale_mismatch(classes, response_type, is_model_scale))) {
		return("randomization_ci")
	}
	character()
}

# Class-level capabilities restricted to one response type: the static
# (class-name) capabilities minus inference_response_type_excluded_capabilities().
# Used by the capability matrix and by tests; live/des_obj-aware callers get the
# same answer from get_effective_capabilities(name, des_obj).
get_effective_capabilities_for_response_type = function(name, response_type) {
	capabilities = get_effective_capabilities(name)
	setdiff(capabilities, inference_response_type_excluded_capabilities(name, response_type, capabilities = capabilities))
}

# TODO-119 / G6 (2026-10-22): the proportion randomization CI imposes the sharp
# null as a LOGIT shift (`shift_randomization_responses()`, transform "logit").
# An exact 0 or 1 response is clamped to about +-36 on the logit scale and cannot
# move for |delta| << 36, so p(delta) is flat for those units and the search hits
# its boundary or excludes the estimate. Returns TRUE when the CI search would
# use that logit shift (proportion, model-scale class) and `y` holds an exact 0/1
# (within `zero_one_logit_clamp`, the same notion `logit()` clamps with).
inference_randomization_ci_exact_zero_one_refusal = function(resp_type, is_model_scale, y, zero_one_logit_clamp = .Machine$double.eps) {
	if (!identical(resp_type, "proportion") || !isTRUE(is_model_scale)) return(FALSE)
	y = suppressWarnings(as.numeric(y))
	y = y[is.finite(y)]
	length(y) > 0L && any(y <= zero_one_logit_clamp | y >= 1 - zero_one_logit_clamp)
}

# Signals the classed refusal for the case above. Shared by the generic
# randomization CI and the Zhang-combined quantile CI so both refuse alike.
inference_stop_rand_ci_exact_zero_one = function(class_name) {
	stop(structure(
		class = c("edi_rand_ci_exact_zero_one_refused", "error", "condition"),
		list(call = NULL, message = paste0(
			"Randomization confidence intervals are not supported for ", class_name,
			" when the proportion response contains exact 0 or 1 values: the randomization CI imposes ",
			"the sharp null as a shift on the logit scale, and exact 0/1 responses cannot be shifted ",
			"there (they are clamped to about +-36 on the logit scale), so the p-value is flat in delta ",
			"for those units and the inverted bounds would be wrong. Use a likelihood-based CI ",
			"(compute_ci(procedure = edi_asymp(test = \"score\")), compute_ci(procedure = edi_asymp(test = \"gradient\")), ",
			"compute_ci(procedure = edi_asymp(test = \"lik_ratio_bartlett\"))) where the class provides them, the ",
			"asymptotic/Wald CI (compute_ci()), or a bootstrap CI ",
			"(compute_ci(procedure = edi_bootstrap()), compute_ci(procedure = edi_rand_bootstrap())). ",
			"The randomization p-value at delta = 0 remains available."
		))
	))
}

EDI_INFERENCE_EXCLUDED_CAPABILITIES = local({
	exclusions = list(
		# The local-odds-ratio GEE supplies the primary estimate, but the current non-uniform
		# weighted-refit hook uses a plain, non-clustered proportional-odds model.
		# Re-enable only after the v1.1.0 weighted ordinal-GEE plan is complete.
		InferenceOrdinalKKGEE = "bayesian_bootstrap",
		# v1.0.7-TODO-232: these links need release-grid validation of their native weighted refits.
		InferenceOrdinalKKCLMMCauchit = "bayesian_bootstrap",
		InferenceOrdinalKKCLMMCloglog = "bayesian_bootstrap",
		# (v1.1.0-TODO-320: InferenceOrdinalStereotypeLogitRegr and InferenceOrdinalAdjCatLogitRegr were here
		# while their weighted refit was a cumulative-logit surrogate; it now refits their own model with the
		# native weighted kernels, so they offer the Bayesian bootstrap again. DECISION-v1.1.0-TODO-320c.)
		# v1.0.6-TODO-158: KK compound classes with no weighted refit of their own
		# estimator. Their replicates used to come from the KK compound's generic
		# raw mean-difference fallback, a different estimator; the fallback now
		# refuses and these classes opt out (supports_bayesian_bootstrap() = FALSE).
		InferenceBaiAdjustedTKK14 = "bayesian_bootstrap",
		InferenceBaiAdjustedTKK21 = "bayesian_bootstrap",
		# (v1.0.6-TODO-169 (2): the two KK quantile IVWC classes were here; they now
		# refit both halves by weighted quantreg::rq() and support it again.)
		InferenceContinKKRobustRegrIVWC = "bayesian_bootstrap",
		InferenceSurvivalGLMMWeibullFrailtyNormalIVWC = "bayesian_bootstrap",
		# v1.0.6-TODO-169 (1): its own weighted hook was a marginal-Weibull surrogate.
		InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC = "bayesian_bootstrap",
		InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik = "bayesian_bootstrap",
		# v1.1.0 (owner ruling 2026-12-03): procedures a class never supports are declared here, with a reason in
		# EDI_INFERENCE_UNSUPPORTED_PROCEDURE_REASONS below, and calling one raises the classed error of
		# edi_stop_unsupported_procedure(). They used to be hand-written stubs that warned and returned NA.
		InferenceCountNegBin = "jackknife",
		InferenceCountHurdleNegBin = "jackknife",
		InferenceCountHurdlePoisson = "jackknife",
		InferenceCountZeroInflatedPoisson = "jackknife",
		InferenceCountZeroInflatedNegBin = "jackknife",
		InferenceAllSimpleWilcox = "jackknife",
		InferenceAllKKWilcoxIVWC = "jackknife",
		InferenceSurvivalDepCensTransformRegr = c("jackknife", "randomization_test", "bayesian_bootstrap"),
		# v1.1.0-TODO-299 (Phase 4 gate): quasi-likelihood fits (a working Poisson / fractional-logit
		# likelihood with a sandwich SE); the verbs offer them no score, likelihood-ratio or gradient test
		# (declared testing types: Wald only), so they do not advertise likelihood_tests.
		InferenceIncidModifiedPoisson = "likelihood_tests",
		InferencePropFractionalLogit = "likelihood_tests",
		# DECISION-v1.1.0-TODO-299am (owner 2026-12-11): its interval is Newcombe's hybrid score interval, not
		# estimate +/- q * SE, so it has no Wald standard error (`wald`); it keeps `asymptotic_inference` (its own
		# interval, edi_asymp(test = "native"), from the Wald component) and the jackknife-Wald (`jackknife`).
		# No EDI_INFERENCE_UNSUPPORTED_PROCEDURE_REASONS entry: edi_wald() with the class SE is refused by the wald
		# family's pre_validate (reason wald_no_standard_error_use_native) before the capability gate.
		InferenceIncidNewcombeRiskDiff = "wald"
	)
	for (class_name in EDI_ORDINAL_MODEL_COEFFICIENT_INFERENCE_CLASSES) {
		exclusions[[class_name]] = unique(c(
			exclusions[[class_name]],
			"randomization_ci",
			"randomization_bootstrap_ci"
		))
	}
	for (class_name in EDI_RAND_BOOTSTRAP_CI_SCALE_MISMATCH_CLASSES) {
		exclusions[[class_name]] = unique(c(exclusions[[class_name]], "randomization_bootstrap_ci"))
	}
	# Log-hazard-ratio estimands: the AFT-scale randomization CI is on the
	# wrong axis for them (see EDI_LOG_HAZARD_RATIO_INFERENCE_CLASSES above).
	# Only the plain randomization CI is excluded; the randomization-bootstrap
	# CI is a percentile interval on the estimate's own scale and stays.
	for (class_name in c(EDI_LOG_HAZARD_RATIO_INFERENCE_CLASSES, EDI_RAND_CI_SHIFT_SCALE_MISMATCH_CLASSES,
			EDI_RAND_CI_CLASS_OVERRIDE_REFUSING_CLASSES)) {
		exclusions[[class_name]] = unique(c(
			exclusions[[class_name]],
			"randomization_ci"
		))
	}
	exclusions
})

# v1.1.0 (owner ruling 2026-12-03): why each class never supports a procedure. The fact that it does not is
# EDI_INFERENCE_EXCLUDED_CAPABILITIES above (one source of truth: get_effective_capabilities(), $supports(),
# InferenceSuite and the capability tables read it); this table only supplies the reason code and the text of
# the error. Keys are a capability, or "bca_bootstrap" for the BCa type of the nonparametric bootstrap.
EDI_INFERENCE_UNSUPPORTED_PROCEDURE_REASONS = local({
	negbin_jackknife = list(reason = "negbin_jackknife_not_supported",
		why = "negative-binomial delete-one refits are unstable (the dispersion parameter often fails to converge on a leave-one-out sample)")
	za = list(reason = "zero_augmented_poisson_jackknife_not_supported",
		why = "delete-one refits of the two-part zero-augmented likelihood are unstable")
	za_bca = list(reason = "zero_augmented_poisson_bca_not_supported",
		why = "the BCa acceleration needs a jackknife, which this model does not support")
	wilcox = list(reason = "wilcox_hl_jackknife_not_supported",
		why = "the Hodges-Lehmann median of pairwise differences is not smooth enough for a delete-one jackknife")
	kk_clmm_bayes = list(reason = "kk_clmm_bayesian_bootstrap_link_not_validated",
		why = "the weighted CLMM refits for this link are still being validated for reliability and runtime",
		alternative = "Use the class's asymptotic inference or its randomization test instead.")
	list(
		InferenceOrdinalKKCLMMCauchit = list(bayesian_bootstrap = kk_clmm_bayes),
		InferenceOrdinalKKCLMMCloglog = list(bayesian_bootstrap = kk_clmm_bayes),
		InferenceCountNegBin = list(jackknife = negbin_jackknife),
		InferenceCountHurdleNegBin = list(jackknife = list(reason = "hurdle_negbin_jackknife_not_supported",
			why = "delete-one refits of the hurdle negative-binomial likelihood are unstable")),
		InferenceCountHurdlePoisson = list(jackknife = za, bca_bootstrap = za_bca),
		InferenceCountZeroInflatedPoisson = list(jackknife = za, bca_bootstrap = za_bca),
		InferenceCountZeroInflatedNegBin = list(jackknife = za, bca_bootstrap = za_bca),
		InferenceAllSimpleWilcox = list(jackknife = wilcox),
		InferenceAllKKWilcoxIVWC = list(jackknife = list(reason = "kk_wilcox_hl_jackknife_not_supported",
			why = "the compound Hodges-Lehmann estimator is not smooth enough for a delete-one jackknife")),
		InferenceSurvivalRestrictedMeanDiff = list(randomization_ci = list(reason = "rmst_randomization_ci_scale_mismatch",
			why = "the randomization CI shifts survival times on the log scale, but the estimate is a difference in restricted mean times")),
		InferenceSurvivalGehanWilcox = list(randomization_ci = list(reason = "gehan_wilcox_randomization_ci_scale_mismatch",
			why = "its estimate is on the Peto-Prentice score scale, not the log-time scale the randomization CI shifts on")),
		InferenceSurvivalLogRank = list(randomization_ci = list(reason = "log_rank_randomization_ci_scale_mismatch",
			why = "its estimate is on the log-rank score scale, not the log-time scale the randomization CI shifts on")),
		InferenceSurvivalKMDiff = list(randomization_ci = list(reason = "km_diff_randomization_ci_scale_mismatch",
			why = "the randomization CI shifts survival times on the log scale, but the estimate is a difference in survival quantiles")),
		InferenceSurvivalStratCoxPHRegr = list(randomization_ci = list(reason = "strat_cox_randomization_ci_scale_mismatch",
			why = "its estimate is a log hazard ratio, but the randomization CI shifts survival times on the log-time (AFT) scale")),
		InferenceSurvivalDepCensTransformRegr = list(
			jackknife = list(reason = "dep_cens_transform_jackknife_not_supported",
				why = "the dependent-censoring transform is refit per sample and its delete-one refits are unstable"),
			randomization_test = list(reason = "dep_cens_transform_randomization_not_supported",
				why = "re-randomizing the treatment changes the censoring model, so there is no sharp null to test"),
			randomization_ci = list(reason = "dep_cens_transform_randomization_not_supported",
				why = "re-randomizing the treatment changes the censoring model, so there is no sharp null to invert"),
			bayesian_bootstrap = list(reason = "dep_cens_transform_bayesian_bootstrap_not_supported",
				why = paste0("a weighted Cox fit estimates a log hazard ratio under independent censoring, not this ",
					"class's log time ratio under dependent censoring")))
	)
})

EDI_UNSUPPORTED_PROCEDURE_ALTERNATIVES = c(
	jackknife = "Use the nonparametric bootstrap (compute_ci(procedure = edi_bootstrap())) or asymptotic inference instead.",
	randomization_test = "Use the nonparametric bootstrap or asymptotic inference instead.",
	randomization_ci = "Use the nonparametric bootstrap or asymptotic inference instead.",
	bayesian_bootstrap = "Use the nonparametric bootstrap (compute_ci(procedure = edi_bootstrap())) instead.",
	bca_bootstrap = "Use type = \"percentile\", \"basic\" or \"studentized\" instead.",
	exact_test = "Use an exact-inference class (e.g. InferenceIncidExactZhang) or asymptotic inference instead.",
	wald = "Use the class's resampling methods instead.",
	asymptotic_inference = "Use the class's resampling methods instead."
)

EDI_UNSUPPORTED_PROCEDURE_LABELS = c(
	jackknife = "the jackknife", randomization_test = "randomization inference",
	randomization_ci = "the randomization confidence interval", randomization_bootstrap = "the randomization bootstrap",
	randomization_bootstrap_ci = "the randomization-bootstrap confidence interval",
	bayesian_bootstrap = "the Bayesian bootstrap", bca_bootstrap = "the BCa bootstrap",
	exact_test = "exact inference", wald = "asymptotic (Wald) inference", log_rank = "the log-rank test",
	asymptotic_inference = "asymptotic inference"
)

# v1.1.0 (owner ruling 2026-12-03): the one place that says which procedures cannot test a nonzero null `delta`.
# `classes`: per class, procedure -> why; `response_types`: per response type, procedure -> why. Read only by
# edi_stop_nonzero_delta_unsupported(), which raises edi_unsupported_procedure_error whether or not assertions are on.
# Class-level capabilities the registry declares for a class without a component that provides them
# (unioned with what define_inference_class() declared). DECISION-v1.1.0-TODO-299q:
# InferenceOrdinalJonckheereTerpstraTest offers the exact JT test through edi_exact(type =
# "Jonckheere_Terpstra"); it does not take the ExactTest component, whose public methods would clash
# with the class's own compute_exact_two_sided_pval_for_treatment_effect() (it has no exact CI; the
# root's compute_exact_confidence_interval() refuses).
# DECISION-v1.1.0-TODO-299ac (2): InferencePropGCompMeanDiff offers Wald inference with its own HC0
# delta-method sandwich (compute_asymp_confidence_interval() / compute_asymp_two_sided_pval(), the same
# values as its compute_wald_*()); it does not take the Wald component, whose private get_standard_error
# would clash in R6 with the class's public get_standard_error(). DECISION-v1.1.0-TODO-299am: it has a Wald SE
# (`wald`) and its asymptotic inference is that Wald test (`asymptotic_inference`).
EDI_INFERENCE_CLASS_CAPABILITIES = list(
	InferenceOrdinalJonckheereTerpstraTest = "exact_test",
	InferencePropGCompMeanDiff = c("wald", "asymptotic_inference")
)

EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED = list(
	classes = list(
		InferenceSurvivalLogRank = list(log_rank = "the log-rank test has no shifted-null version"),
		InferenceSurvivalGehanWilcox = list(wald = "the Gehan-Wilcoxon test has no shifted-null version"),
		InferenceSurvivalKMDiff = list(log_rank = "the log-rank test has no shifted-null version"),
		InferenceOrdinalPairedSignTest = list(wald = "the sign test has no shifted-null version"),
		# DECISION-v1.1.0-TODO-299q: edi_exact(type = "Jonckheere_Terpstra") is a permutation test of no effect.
		InferenceOrdinalJonckheereTerpstraTest = list(exact_test = "the exact Jonckheere-Terpstra test is a permutation test of no effect; it has no shifted-null version")
	),
	response_types = list(
		incidence = list(
			randomization_test = "a 0/1 response cannot be shifted by delta under a sharp null",
			randomization_bootstrap = "a 0/1 response cannot be shifted by delta under a sharp null"
		)
	)
)

#' Does the registry declare that a class never supports a procedure?
#'
#' @param class_name A registered inference class name.
#' @param procedure A capability name, or \code{"bca_bootstrap"}.
#' @return The reason entry (a list with \code{reason} and \code{why}) when the class never supports it,
#'   \code{NULL} otherwise.
#' @keywords internal
#' @noRd
edi_unsupported_procedure_entry = function(class_name, procedure) {
	reasons = EDI_INFERENCE_UNSUPPORTED_PROCEDURE_REASONS[[class_name]]
	entry = reasons[[procedure]]
	excluded = procedure %in% (EDI_INFERENCE_EXCLUDED_CAPABILITIES[[class_name]] %||% character())
	if (identical(procedure, "bca_bootstrap")) excluded = !is.null(entry)
	if (!excluded) return(NULL)
	entry %||% list(reason = paste0(procedure, "_not_supported"), why = NULL)
}

#' Refuse a procedure the registry says this class never supports
#'
#' The one gate for static refusals (owner ruling 2026-12-03): asking a class for a procedure it never supports
#' is a programming mistake, so this raises an error of class \code{edi_unsupported_procedure_error} (also
#' \code{edi_unsupported_procedure}), with fields \code{reason}, \code{procedure} and \code{inference_class}.
#' It runs whether or not assertions are on. Failures that depend on the data still warn and return \code{NA}
#' (\code{edi_record_procedure_failure()} / \code{edi_warn_procedure_na()}). Calling it for a procedure the
#' registry does not declare is an internal error, so a stub cannot drift from the registry.
#' @param self The inference object.
#' @param procedure A capability name, or \code{"bca_bootstrap"}.
#' @keywords internal
#' @noRd
edi_stop_unsupported_procedure = function(self, procedure, known_unsupported = FALSE) {
	cls = class(self)[1L]
	entry = edi_unsupported_procedure_entry(cls, procedure)
	# known_unsupported: the caller already established, from the object's own live capability gate (e.g.
	# supports_bayesian_bootstrap() FALSE), that it does not offer the procedure.
	if (is.null(entry) && isTRUE(known_unsupported)) entry = list(reason = paste0(procedure, "_not_supported"), why = NULL)
	if (is.null(entry) && !identical(procedure, "bca_bootstrap")) {
		# A capability the object does not offer at all (never composed, or removed for its design / response type /
		# live gate) is refused the same way; the registry's capability set is still the source.
		caps = tryCatch(get_effective_capabilities(self), error = function(e) NULL)
		if (is.character(caps) && !(procedure %in% caps)) {
			entry = list(reason = paste0(procedure, "_not_supported"), why = NULL)
		}
	}
	if (is.null(entry)) {
		stop(sprintf(paste0("Internal error: %s refused procedure '%s', but the registry ",
			"(EDI_INFERENCE_EXCLUDED_CAPABILITIES, get_effective_capabilities()) offers it."), cls, procedure), call. = FALSE)
	}
	edi_raise_unsupported_procedure(self, procedure, entry$reason, entry$why, alternative = entry$alternative)
}

#' Raise the classed unsupported-procedure error (the condition every static refusal uses)
#' @keywords internal
#' @noRd
edi_raise_unsupported_procedure = function(self, procedure, reason, why = NULL, label = NULL, alternative = NULL) {
	cls = class(self)[1L]
	private = tryCatch(self$.__enclos_env__$private, error = function(e) NULL)
	if (!is.null(private)) private$cached_values$unsupported_procedure_reason = reason
	label = label %||% (EDI_UNSUPPORTED_PROCEDURE_LABELS[[procedure]] %||% gsub("_", " ", procedure))
	alternative = alternative %||% (EDI_UNSUPPORTED_PROCEDURE_ALTERNATIVES[[procedure]] %||% "")
	msg = paste0(cls, " does not support ", label, if (!is.null(why)) paste0(": ", why) else "", ". ", alternative,
		" (unsupported procedure, reason \"", reason, "\")")
	stop(structure(
		class = c("edi_unsupported_procedure_error", "edi_unsupported_procedure", "error", "condition"),
		list(message = gsub("  +", " ", trimws(msg)), call = NULL, reason = reason, procedure = procedure, inference_class = cls)
	))
}

#' The classed unsupported-procedure error with a caller-written message
#'
#' For refusals whose established wording is kept (design mechanism, design restriction, argument combinations
#' a class can never honour). Same condition classes and fields as edi_raise_unsupported_procedure().
#' @keywords internal
#' @noRd
edi_raise_unsupported_procedure_message = function(self, procedure, reason, message) {
	cls = class(self)[1L]
	private = tryCatch(self$.__enclos_env__$private, error = function(e) NULL)
	if (!is.null(private)) private$cached_values$unsupported_procedure_reason = reason
	stop(structure(
		class = c("edi_unsupported_procedure_error", "edi_unsupported_procedure", "error", "condition"),
		list(message = message, call = NULL, reason = reason, procedure = procedure, inference_class = cls)
	))
}

# The registry capability a design-mechanism refusal's method family names.
edi_design_refusal_procedure = function(method_family) {
	switch(method_family,
		"Bayesian bootstrap inference" = "bayesian_bootstrap",
		"Bootstrap randomization inference" = "randomization_bootstrap",
		"Randomization inference" = "randomization_test",
		"nonparametric_bootstrap")
}

#' Refuse a nonzero null `delta` where the registry says the procedure cannot test one
#'
#' Reads EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED (by class lineage, then by response type). Runs whether or not
#' assertions are on (owner ruling 2026-12-03). Returns invisibly when \code{delta} is 0 or the procedure can test it.
#' @param exempt TRUE skips the response-type rule (a user-supplied randomization statistic defines its own null).
#' @keywords internal
#' @noRd
edi_stop_nonzero_delta_unsupported = function(self, procedure, delta, exempt = FALSE) {
	if (!isTRUE(is.numeric(delta) && length(delta) == 1L && !is.na(delta) && delta != 0)) return(invisible(NULL))
	why = NULL
	for (cl in class(self)) {
		why = EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED$classes[[cl]][[procedure]]
		if (!is.null(why)) break
	}
	if (is.null(why) && !isTRUE(exempt)) {
		rt = tryCatch(self$.__enclos_env__$private$des_obj_priv_int$response_type, error = function(e) NULL)
		if (is.character(rt) && length(rt) == 1L) why = EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED$response_types[[rt]][[procedure]]
	}
	if (is.null(why)) return(invisible(NULL))
	label = paste0(EDI_UNSUPPORTED_PROCEDURE_LABELS[[procedure]] %||% gsub("_", " ", procedure), " at a nonzero delta")
	edi_raise_unsupported_procedure(self, procedure, paste0(procedure, "_nonzero_delta_not_supported"), why, label = label,
		alternative = "Test delta = 0, or use the bootstrap or asymptotic inference for a shifted null.")
}

# Classes that require a KK matched design (`des_obj$is_a_kk_matching_capable()`)
# but whose name doesn't contain `"KK"`, so `infer_inference_requires_kk_matching_design()`'s
# name-substring fallback wouldn't otherwise catch them. A static table, not a
# generator private-method probe: every one of these components has
# `load_policy = "lazy"` (contracts_mixins.R), so `generator$private_methods$<name>`
# resolves to a lazy-install stub, not the real method -- calling it bare
# (as the `requires_blocking_design`-style safe-invoke pattern does for eager
# components) triggers `install_lazy_inference_component()` outside any R6
# instance and fails with "object 'private' not found". Renamed off the
# `KK`-prefixed convention in anticipation of `full_glmm_for_weibull_frailty.md`
# while remaining matched-design-only.
EDI_INFERENCE_REQUIRES_KK_MATCHING_DESIGN_OVERRIDES = c(
	"InferenceSurvivalGLMMWeibullFrailtyNormalIVWC",
	"InferenceSurvivalGLMMWeibullFrailtyNormalOneLik",
	"InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC",
	"InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik",
	# Requires a KK-matching design (see its design_compatibility_reason())
	# but its name doesn't contain "KK", so the grepl("KK", ...) fallback
	# misses it -- confirmed as a second instance of the same class of bug
	# that InferenceIncidKKGCompRiskDiff/RiskRatio needed this override for
	# (tune_EDI_for_this_machine()'s benchmark grid crashing on CI, this
	# time 2026-08-26).
	"InferenceOrdinalPairedSignTest",
	# Exact binomial incidence inference is restricted by its explicit
	# design_compatibility_reason() to DesignFixedBinaryMatch or KK designs.
	# Its class name has no "KK" prefix, so keep the registry requirement in
	# sync with that public constructor contract.
	"InferenceIncidExactBinomial"
)

EDI_EXACT_INCIDENCE_CLASS_NAMES = c(
	"InferenceIncidExactBinomial",
	"InferenceIncidExactFisher",
	"InferenceIncidExactZhang"
)

EDI_EXACT_INCIDENCE_TARGETS = list(
	InferenceIncidExactBinomial = list(
		intentional_capabilities = "exact_test",
		target_components = c("ExactTest", "ExactBinomialIncidence"),
		notes = "Matched-pair exact binomial inference should retain exact APIs only; inherited bootstrap, randomization, Bayesian-bootstrap, and jackknife APIs are treated as legacy surface."
	),
	InferenceIncidExactFisher = list(
		intentional_capabilities = "exact_test",
		target_components = c("ExactTest", "ExactFisherIncidence"),
		notes = "Fisher/mantelhaen exact incidence inference should retain exact APIs only; inherited bootstrap, randomization, Bayesian-bootstrap, and jackknife APIs are treated as legacy surface."
	),
	InferenceIncidExactZhang = list(
		intentional_capabilities = "exact_test",
		target_components = c("ExactTest", "ExactZhangIncidence"),
		notes = "Zhang exact incidence inference should retain exact APIs only; generic resampling-weight methods are legacy surface and are not valid exact Zhang capabilities."
	)
)

EDI_NO_LIKELIHOOD_SPECIAL_CLASSIFICATIONS = list(
	InferenceIncidCMH = list(
		classification = "wald_blocked_incidence",
		exact_test_component = FALSE,
		notes = "CMH is a blocked-incidence Wald/asymptotic class with randomization-based standard-error computation, not an exact-test class."
	)
)

EDI_CUSTOM_RANDOMIZATION_TARGETS = list(
	InferenceCustomRand = list(
		host_kind = "extension_base",
		target_parent = "Inference",
		target_components = c("RandomizationTest", "RandomizationCI"),
		class_owned_capabilities = character(),
		intentional_capabilities = c("randomization_test", "randomization_ci"),
		migration_status = "migrated",
		migration_evidence = c("method_snapshot", "golden_randomization"),
		notes = "Custom randomization extension hosts should inherit only the root Inference state and add RandomizationTest (transitively via RandomizationCI) explicitly; bootstrap APIs remain accidental unless NonparametricBootstrap is listed."
	)
)

EDI_SIMPLE_ESTIMATOR_CLASS_NAMES = c(
	"InferenceAllSimpleAverageDiff",
	"InferenceAllSimpleMeanDiffPooledVar",
	"InferenceAllKKMeanDiffIVWC",
	"InferenceAllSimpleWilcox",
	"InferenceAllKKWilcoxIVWC"
)

EDI_NO_LIKELIHOOD_MIGRATION_REQUIRED_EVIDENCE = c(
	"before_after_manifest_counts",
	"kept_dropped_optional_methods",
	"mark_inference_class_migrated",
	"golden_outputs",
	"method_availability_snapshot",
	"private_state_owner_snapshot"
)

EDI_SIMPLE_ESTIMATOR_TARGETS = list(
	InferenceAllSimpleAverageDiff = list(
		family = "simple_mean_difference",
		target_components = c(
			"RandomizationTest", "RandomizationCI", "NonparametricBootstrap",
			"RandomizationBootstrap", "RandomizationBootstrapCI",
			"BayesianBootstrap", "Jackknife", "Wald"
		),
		intentional_capabilities = c(
			"randomization_test", "randomization_ci", "nonparametric_bootstrap",
			"randomization_bootstrap", "randomization_bootstrap_ci",
			"bayesian_bootstrap", "jackknife", "wald", "asymptotic_inference"
		),
		notes = "Closed-form mean-difference estimator keeps randomization, randomization-CI, nonparametric bootstrap, randomization-bootstrap (p-value and CI), Bayesian-bootstrap, jackknife, and Wald APIs; likelihood-test and parametric-likelihood-bootstrap APIs are legacy surface."
	),
	InferenceAllSimpleMeanDiffPooledVar = list(
		family = "simple_mean_difference",
		target_components = c(
			"RandomizationTest", "RandomizationCI", "NonparametricBootstrap",
			"RandomizationBootstrap", "RandomizationBootstrapCI",
			"BayesianBootstrap", "Jackknife", "Wald"
		),
		intentional_capabilities = c(
			"randomization_test", "randomization_ci", "nonparametric_bootstrap",
			"randomization_bootstrap", "randomization_bootstrap_ci",
			"bayesian_bootstrap", "jackknife", "wald", "asymptotic_inference"
		),
		notes = "Pooled-variance mean-difference estimator keeps the same no-likelihood resampling/Wald APIs as the base simple mean-difference estimator; likelihood-test and parametric-likelihood-bootstrap APIs are legacy surface."
	),
	InferenceAllKKMeanDiffIVWC = list(
		family = "simple_mean_difference",
		target_components = c(
			"RandomizationTest", "RandomizationCI", "NonparametricBootstrap",
			"RandomizationBootstrap", "RandomizationBootstrapCI",
			"BayesianBootstrap", "Jackknife", "Wald",
			"KKPassThrough", "KKCompound"
		),
		intentional_capabilities = c(
			"randomization_test", "randomization_ci", "nonparametric_bootstrap",
			"randomization_bootstrap", "randomization_bootstrap_ci",
			"bayesian_bootstrap", "jackknife", "wald", "asymptotic_inference",
			"kk_passthrough", "kk_compound"
		),
		notes = "KK IVWC mean-difference estimator keeps no-likelihood resampling/Wald APIs plus KK pass-through and compound behavior; likelihood-test APIs are legacy surface."
	),
	InferenceAllSimpleWilcox = list(
		family = "wilcoxon_rank",
		target_components = c(
			"RandomizationTest", "RandomizationCI", "NonparametricBootstrap",
			"RandomizationBootstrap", "RandomizationBootstrapCI", "Jackknife", "Wald"
		),
		intentional_capabilities = c(
			"randomization_test", "randomization_ci", "nonparametric_bootstrap",
			"randomization_bootstrap", "randomization_bootstrap_ci", "jackknife", "wald", "asymptotic_inference"
		),
		notes = "Simple Wilcoxon/Hodges-Lehmann estimator keeps randomization, randomization-CI, nonparametric bootstrap, randomization-bootstrap (p-value and CI), jackknife stubs, and Wald/asymptotic rank APIs; Bayesian-bootstrap, likelihood-test, and parametric-likelihood-bootstrap APIs are legacy surface."
	),
	InferenceAllKKWilcoxIVWC = list(
		family = "wilcoxon_rank",
		target_components = c(
			"RandomizationTest", "RandomizationCI", "NonparametricBootstrap",
			"RandomizationBootstrap", "RandomizationBootstrapCI", "Jackknife", "Wald",
			"KKWilcoxIVWC"
		),
		intentional_capabilities = c(
			"randomization_test", "randomization_ci", "nonparametric_bootstrap",
			"randomization_bootstrap", "randomization_bootstrap_ci",
			"jackknife", "wald", "asymptotic_inference", "kk_passthrough", "kk_compound"
		),
		notes = "KK Wilcoxon IVWC estimator keeps rank randomization/resampling APIs (p-value and CI) plus KK pass-through and compound behavior; Bayesian-bootstrap and likelihood-test APIs are legacy surface."
	)
)

EDI_SIMPLE_ESTIMATOR_TARGETS = lapply(EDI_SIMPLE_ESTIMATOR_TARGETS, function(target) {
	if (is.null(target$migration_status)) {
		target$migration_status = "migrated"
	}
	if (is.null(target$migration_evidence)) {
		target$migration_evidence = EDI_NO_LIKELIHOOD_MIGRATION_REQUIRED_EVIDENCE
	}
	target
})

EDI_QUASI_ROBUST_CLASS_NAMES = c(
	"InferenceContinRobustRegr",
	"InferenceContinKKOLSIVWC",
	"InferenceContinKKRobustRegrIVWC",
	"InferenceContinKKRobustRegrOneLik",
	"InferenceCountPoissonKKGEE",
	"InferenceCountQuasiPoisson",
	"InferenceCountRobustPoisson",
	"InferenceIncidKKGEE",
	"InferenceOrdinalKKGEE",
	"InferencePropKKGEE"
)

	EDI_QUASI_ROBUST_TARGETS = list(
	InferenceContinRobustRegr = list(
		behavior = "m_estimator_variance",
		estimator_family = "continuous_robust_regression",
		notes = "Huber/Tukey M-estimator continuous regression path using its model-based asymptotic variance; no sandwich component or normalized likelihood-ratio surface should be implied by the quasi tier."
	),
	InferenceContinKKOLSIVWC = list(
		behavior = c("robust_sandwich", "kk_passthrough", "kk_compound"),
		estimator_family = "continuous_kk_ols_ivwc",
		notes = "KK IVWC least-squares estimator: OLS on matched-pair differences and on the reservoir, each with an HC2 sandwich variance, pooled by inverse-variance weighting. Declared quasi (2026-11-18); the registry used to call it full from the OLS name token."
	),
	InferenceContinKKRobustRegrIVWC = list(
		behavior = c("robust_sandwich", "kk_passthrough", "kk_compound"),
		estimator_family = "continuous_kk_robust_regression_ivwc",
		notes = "KK IVWC robust-regression estimator; keep KK pass-through/compound behavior separate from robust/sandwich estimator logic."
	),
	InferenceContinKKRobustRegrOneLik = list(
		behavior = c("robust_sandwich", "kk_passthrough", "kk_compound"),
		estimator_family = "continuous_kk_robust_regression_one_likelihood",
		notes = "KK one-likelihood robust-regression estimator; its robust/sandwich behavior must not be treated as normalized likelihood-ratio support."
	),
	InferenceCountPoissonKKGEE = list(
		behavior = c("gee", "kk_gee"),
		estimator_family = "count_poisson_kk_gee",
		notes = "KK GEE count estimator backed by InferenceMixinKKGEEShared; migrate after KKGEE host requirements are complete."
	),
	InferenceCountQuasiPoisson = list(
		behavior = c("quasi_likelihood", "composite_likelihood"),
		estimator_family = "count_quasipoisson",
		composite_likelihood_tests_component = FALSE,
		composite_likelihood_public_methods = character(),
		notes = "Count quasi-Poisson uses quasi-likelihood estimating equations while currently inheriting CountCompositeLikelihood plumbing."
	),
	InferenceCountRobustPoisson = list(
		behavior = c("robust_sandwich", "composite_likelihood"),
		estimator_family = "count_robust_poisson",
		composite_likelihood_tests_component = FALSE,
		composite_likelihood_public_methods = character(),
		notes = "Modified/robust Poisson uses sandwich variance while currently inheriting CountCompositeLikelihood plumbing."
	),
	InferenceIncidKKGEE = list(
		behavior = c("gee", "kk_gee"),
		estimator_family = "incidence_kk_gee",
		notes = "Incidence KK GEE estimator backed by InferenceMixinKKGEEShared."
	),
	InferenceOrdinalKKGEE = list(
		behavior = c("gee", "kk_gee"),
		estimator_family = "ordinal_kk_gee",
		notes = "Ordinal KK GEE estimator backed by InferenceMixinKKGEEShared."
	),
	InferencePropKKGEE = list(
		behavior = c("gee", "kk_gee"),
		estimator_family = "proportion_kk_gee",
		notes = "Proportion KK GEE estimator backed by InferenceMixinKKGEEShared."
		)
	)

	EDI_PARTIAL_LIKELIHOOD_CLASS_NAMES = c(
		"InferenceIncidKKCondLogitGLMMIVWC",
		"InferenceIncidKKCondLogitGLMMOneLik",
		"InferenceIncidKKCondLogitIVWC",
		"InferenceIncidKKCondLogitOneLik",
		"InferenceOrdinalKKCondAdjCatLogitRegr",
		"InferenceSurvivalCoxPHRegr",
		"InferenceSurvivalKKLWACoxPHIVWC",
		"InferenceSurvivalKKLWACoxPHOneLik",
		"InferenceSurvivalKKStratCoxPHIVWC",
		"InferenceSurvivalKKStratCoxPHOneLik",
		"InferenceSurvivalStratCoxPHRegr"
	)

	EDI_PARTIAL_LIKELIHOOD_TARGETS = list(
		InferenceIncidKKCondLogitGLMMIVWC = list(
			behavior = c("conditional_logit", "glmm", "kk_compound", "kk_passthrough"),
			estimator_family = "incidence_kk_conditional_logit_glmm_ivwc",
			component_family = "ConditionalLogitPartialLikelihood",
			target_direct_components = c("ConditionalLogitPartialLikelihood", "KKGLMM", "KKCompound"),
			notes = "KK incidence conditional-logit GLMM IVWC estimator; migrate only after conditional-logit and KK compound/pass-through host contracts are explicit."
		),
		InferenceIncidKKCondLogitGLMMOneLik = list(
			behavior = c("conditional_logit", "glmm", "kk_passthrough"),
			estimator_family = "incidence_kk_conditional_logit_glmm_one_likelihood",
			component_family = "ConditionalLogitPartialLikelihood",
			target_direct_components = c("ConditionalLogitPartialLikelihood", "KKGLMM"),
			notes = "KK incidence conditional-logit GLMM one-likelihood estimator; keep conditional-logit plumbing separate from GLMM package/runtime requirements."
		),
		InferenceIncidKKCondLogitIVWC = list(
			behavior = c("conditional_logit", "kk_compound", "kk_passthrough"),
			estimator_family = "incidence_kk_conditional_logit_ivwc",
			component_family = "ConditionalLogitPartialLikelihood",
			# Updated at migration time (2026-08-18) to the factory reality: the
			# estimator privates call the conditional_logit_fit_* free functions
			# directly, so no ConditionalLogitPartialLikelihood component methods
			# are composed; same treatment as the LWA Cox IVWC entry.
			target_direct_components = c("RandomizationCI", "RandomizationBootstrapCI", "BayesianBootstrap", "Jackknife", "Wald", "IncidKKCondLogitIVWC"),
			notes = "KK incidence conditional-logit IVWC estimator; depends on KK pass-through/compound behavior plus conditional-logit fit helpers."
		),
		InferenceIncidKKCondLogitOneLik = list(
			behavior = c("conditional_logit", "kk_passthrough"),
			estimator_family = "incidence_kk_conditional_logit_one_likelihood",
			component_family = "ConditionalLogitPartialLikelihood",
			# Updated at migration time (2026-08-19) to the factory reality (same
			# treatment as the IVWC entry above): BayesianBootstrap is an
			# explicit direct component and KKPassThrough/
			# ParametricLikelihoodBootstrap arrive via the new
			# IncidKKCondLogitOneLikLikelihood component's dependencies.
			target_direct_components = c("RandomizationCI", "RandomizationBootstrapCI", "BayesianBootstrap", "Jackknife", "IncidKKCondLogitOneLikLikelihood"),
			notes = "KK incidence conditional-logit one-likelihood estimator; migrate after conditional-logit null-fit and likelihood-test contracts are declared."
		),
		InferenceOrdinalKKCondAdjCatLogitRegr = list(
			behavior = c("conditional_logit", "ordinal", "kk_passthrough"),
			estimator_family = "ordinal_kk_conditional_adjacent_category_logit",
			component_family = "ConditionalLogitPartialLikelihood",
			target_direct_components = c("OrdinalConditionalLogitPartialLikelihood", "KKPassThrough"),
			notes = "Ordinal KK conditional adjacent-category logit estimator; shares conditional-logit-style matched-set likelihood behavior with incidence paths."
		),
		InferenceSurvivalCoxPHRegr = list(
			behavior = c("cox", "standard_model_cache"),
			estimator_family = "survival_cox_ph",
			component_family = "CoxPartialLikelihood",
			# BayesianBootstrap is a real direct component: the factory composes
			# c("BayesianBootstrap", "CoxPartialLikelihood") because the bootstrap
			# layer is not in the Cox chain (TODO-13; StratCox twin fixed 2026-08-17).
			# ParametricLikelihoodBootstrap added 2026-09-19, same bug/fix shape as
			# TODO-13 but for a different component -- see the factory call's own
			# comment in inference_survival_coxph.R.
			target_direct_components = c("RandomizationCI", "RandomizationBootstrapCI", "BayesianBootstrap", "Jackknife", "ParametricLikelihoodBootstrap", "CoxPartialLikelihood"),
			notes = "Non-KK Cox proportional-hazards estimator currently inherits standard-model-cache likelihood behavior."
		),
		InferenceSurvivalStratCoxPHRegr = list(
			behavior = c("cox", "stratified_cox", "standard_model_cache"),
			estimator_family = "survival_stratified_cox_ph",
			component_family = "CoxPartialLikelihood",
			# ParametricLikelihoodBootstrap added 2026-09-19: see the matching
			# InferenceSurvivalCoxPHRegr entry's comment above.
			target_direct_components = c("RandomizationCI", "RandomizationBootstrapCI", "BayesianBootstrap", "Jackknife", "ParametricLikelihoodBootstrap", "StratifiedCoxPartialLikelihood"),
			notes = "Non-KK stratified Cox PH estimator should share the Cox partial-likelihood component family while preserving stratification-specific caches."
		),
		InferenceSurvivalKKLWACoxPHIVWC = list(
			behavior = c("cox", "lwa_cox", "kk_compound", "kk_passthrough"),
			estimator_family = "survival_kk_lwa_cox_ivwc",
			component_family = "KKLWACoxPartialLikelihood",
			# Updated at migration time (2026-08-18) to the factory reality:
			# BayesianBootstrap and Wald are explicit direct components (same
			# treatment as the non-KK Cox entries), and KKCompound arrives as
			# the component's dependency rather than a direct entry.
			target_direct_components = c("RandomizationCI", "RandomizationBootstrapCI", "BayesianBootstrap", "Jackknife", "Wald", "KKLWACoxIVWCPartialLikelihood"),
			notes = "KK LWA Cox IVWC estimator combines matched cluster-robust Cox and reservoir Cox components."
		),
		InferenceSurvivalKKLWACoxPHOneLik = list(
			behavior = c("cox", "lwa_cox", "kk_passthrough"),
			estimator_family = "survival_kk_lwa_cox_one_likelihood",
			component_family = "KKLWACoxPartialLikelihood",
			# Updated at migration time (2026-08-18) to the factory reality (same
			# treatment as the LWA Cox IVWC entry above): BayesianBootstrap is an
			# explicit direct component and KKPassThrough arrives as the
			# component's dependency rather than a direct entry.
			target_direct_components = c("RandomizationCI", "RandomizationBootstrapCI", "BayesianBootstrap", "Jackknife", "KKLWACoxOneLikPartialLikelihood"),
			notes = "KK LWA Cox one-likelihood estimator uses a combined marginal Cox partial likelihood with cluster-robust variance."
		),
		InferenceSurvivalKKStratCoxPHIVWC = list(
			behavior = c("cox", "stratified_cox", "kk_compound", "kk_passthrough"),
			estimator_family = "survival_kk_stratified_cox_ivwc",
			component_family = "KKStratifiedCoxPartialLikelihood",
			notes = "KK stratified Cox IVWC estimator needs KK compound/pass-through contracts before migration."
		),
		InferenceSurvivalKKStratCoxPHOneLik = list(
			behavior = c("cox", "stratified_cox", "kk_passthrough"),
			estimator_family = "survival_kk_stratified_cox_one_likelihood",
			component_family = "KKStratifiedCoxPartialLikelihood",
			# Updated at migration time (2026-08-18) to the factory reality (same
			# treatment as the LWA Cox OneLik entry above): BayesianBootstrap is an
			# explicit direct component and KKPassThrough arrives as the
			# component's dependency rather than a direct entry.
			target_direct_components = c("RandomizationCI", "RandomizationBootstrapCI", "BayesianBootstrap", "Jackknife", "SurvivalKKStratCoxOneLikPartialLikelihood"),
			notes = "KK stratified Cox one-likelihood estimator combines matched sets and reservoir subjects in one stratified Cox partial likelihood."
		)
	)

	EDI_INFERENCE_ALGORITHM_COMPATIBILITY_BASES = c(
	"InferenceAsymp",
	"InferenceJackknife",
	"InferenceNonParamBootstrap",
	"InferenceBayesianBootstrap",
	"InferenceRand",
	"InferenceRandCI",
	"InferenceRandBootstrap",
	"InferenceRandBootstrapCI",
	"InferenceAsympLik",
	# InferenceParamBootstrap removed 2026-08-21 (fix_inference_hierarchy.md
	# "Base Deletion" / per-class migration ladders): the live ancestor-chain
	# audit (inference_class_ancestor_names() intersected against this list
	# for every non-abstract registered class) finds zero concrete
	# descendants after the InferenceContinLin/InferenceContinOLS and count-
	# family migrations. The R6 generator itself is kept (not deleted) -- it
	# still has real classic inheritors: the kept harvesting-source
	# generators InferenceAsympLikStdModCache/InferenceKKPassThroughCompound/
	# InferenceCountLikelihood (each retired from this list but kept for
	# their own consumers, see their notes), plus the
	# InferenceAbstractGLMMWeibullFrailtyNormalOneLikLegacyRaw/
	# InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLikLegacyRaw legacy-comparison
	# fixtures -- the same "real remaining consumer, just not a
	# package-source algorithmic-ancestry one" precedent as every prior
	# removal below.
	# InferenceAsympLikStdModCache removed 2026-08-20 (fix_inference_
	# hierarchy.md "Base Deletion" / per-class migration ladders): all 12
	# concrete descendants migrated to compose the already-registered
	# StandardModelCache component (plus each class's own per-class
	# *Likelihood component, or inline content for the two classes with no
	# pre-registered component) directly (InferenceIncidLogRegr/
	# IncidProbitRegr/IncidLogBinomial/IncidModifiedPoisson/
	# IncidBinomialIdentityRiskDiff/OrdinalStereotypeLogitRegr/
	# OrdinalContRatioRegr/OrdinalOrderedProbitRegr/PropBetaRegr/
	# PropZeroOneInflatedBetaRegr/SurvivalDepCensTransformRegr/
	# SurvivalWeibullRegr). `grep -rn "inherit = InferenceAsympLikStdModCache
	# \b"` still finds 4 hits, but all 4 are already-migrated classes' own
	# `...LegacyRaw`/harvesting-source objects (inference_ordinal_adj_cat_
	# logit.R/cauchit.R/proportional_odds.R/cloglog.R), the same "real
	# remaining consumer, just not a package-source algorithmic-ancestry
	# one" precedent as InferenceKKPassThroughCompound and
	# InferenceAsympLikStdModCacheNoParamBootstrap above -- generator kept,
	# only its algorithmic-compatibility-ladder membership retired.
	# InferenceAsympLikStdModCacheNoParamBootstrap removed 2026-08-20
	# (fix_inference_hierarchy.md "Base Deletion" / per-class migration
	# ladders): its only remaining concrete descendant,
	# InferencePropFractionalLogit, migrated to compose the already-
	# registered StandardModelCache component directly. `grep -rn "inherit =
	# InferenceAsympLikStdModCacheNoParamBootstrap" R/*.R` now returns
	# nothing. The R6 generator itself is kept (not deleted) -- it is still
	# used by test-incid-risk-diff-migration-golden.R as a legacy-comparison
	# fixture base, same precedent as InferenceKKPassThroughCompound (see
	# that base's own note below): a real remaining consumer, just not a
	# package-source one, so only the algorithmic-compatibility-ladder
	# membership is retired, not the generator.
	# InferenceCountLikelihood removed 2026-08-21 (fix_inference_hierarchy.md
	# "Base Deletion" / per-class migration ladders): all 6 concrete
	# descendants migrated to compose the already-registered
	# CountLikelihoodPlumbing component directly (InferenceCountPoisson/
	# CountNegBin/CountHurdleNegBin) or via the now-composed
	# InferenceCountZeroAugmentedPoissonAbstract's ZeroAugmentedCountLikelihood
	# component (InferenceCountHurdlePoisson/CountZeroInflatedNegBin/
	# CountZeroInflatedPoisson, thin leaves of that abstract). `grep -rn
	# "inherit = InferenceCountLikelihood\b" R/*.R` now returns nothing. The
	# R6 generator itself was then deleted 2026-08-23 (fix_inference_
	# hierarchy.md "Static Cleanup" / "Ban raw component splicing"): it had
	# zero inheritors, and CountLikelihoodPlumbingSource is now one plain
	# literal (the roxygen @name InferenceCountLikelihood topic anchor moved
	# onto that Source so existing cross-references stay valid) -- see
	# inference_all_abstract_count_likelihood.R.
	# InferenceKKPassThroughCompoundNoParamBootstrap removed (v1.1.0-TODO-272):
	# the generator was deleted -- no package class inherited it; the KK
	# migration golden tests rebuild it in a testthat helper.
	"InferenceMLEorKMSummaryTable"
)

EDI_INFERENCE_HIERARCHY_MIGRATION_MANIFEST = new.env(parent = emptyenv())

EDI_INFERENCE_ABSTRACT_CLASS_NAMES = c(
	"Inference",
	# v1.0.5 TODO-97 (2026-10-22): ResamplingCore's component source, the
	# ladder parent of InferenceRand.
	"InferenceResamplingCore",
	"InferenceAsymp",
	"InferenceJackknife",
	"InferenceNonParamBootstrap",
	"InferenceBayesianBootstrap",
	"InferenceRand",
	"InferenceRandCI",
	"InferenceRandBootstrap",
	"InferenceRandBootstrapCI",
	"InferenceAsympLik",
	"InferenceParamBootstrap",
	"InferenceAsympLikStdModCache",
	"InferenceAsympLikStdModCacheNoParamBootstrap",
	"InferenceMLEorKMSummaryTable"
)

is_inference_r6_generator = function(obj) {
	if (!inherits(obj, "R6ClassGenerator")) return(FALSE)
	anc = obj
	while (!is.null(anc)) {
		if (identical(anc$classname, "Inference")) return(TRUE)
		anc = anc$get_inherit()
	}
	FALSE
}

# Response types a class cannot take despite matching infer_inference_response_types()'s
# name-prefix heuristic below (most concretely the blanket "^InferenceAll classes support all
# 6 response types" rule). Keyed by class name -> excluded response_type string(s). This is the
# single source: Inference$initialize() refuses these through
# edi_assert_inference_design_registry_compatible(), and discovery never offers them.
EDI_INFERENCE_RESPONSE_TYPE_EXCLUSIONS = list(
	# Hodges-Lehmann location-shift estimator degenerates (almost always 0)
	# on 0/1 incidence data; the class's doc comment points callers at
	# InferenceAllSimpleAverageDiff or a clogit estimator instead.
	InferenceAllSimpleWilcox = "incidence",
	# Same Hodges-Lehmann degeneracy; its design_compatibility_reason() refuses
	# incidence ("wilcoxon_incidence_response_unsupported").
	InferenceAllKKWilcoxIVWC = "incidence"
)

# The construction-time gates Inference$initialize() runs from the registry: the
# response type must be one of the class's response_types, and a class flagged
# requires_kk_matching_design needs a KK-matching-capable design
# (DesignSeqOneByOneKK14 and subclasses, DesignFixedBinaryMatch). A class missing
# from the registry, or registered with no response types, is not gated.
edi_assert_inference_design_registry_compatible = function(self, des_obj) {
	cls = class(self)[1L]
	# v1.1.0-TODO-332: an exists() check instead of tryCatch() around the lookup (the lookup
	# only errors for an unregistered class); this runs on every $new().
	if (!exists(cls, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)) return(invisible(NULL))
	metadata = get_inference_class_metadata(cls)
	response_types = metadata$response_types %||% character()
	response_type = des_obj$get_response_type()
	if (length(response_types) > 0L && !(response_type %in% response_types)) {
		stop(structure(class = c("edi_inference_design_incompatible", "error", "condition"), list(call = NULL,
			inference_class = cls, reason = "response_type_not_supported", message = paste0(
			cls, " does not support response type '", response_type, "' (supports: ",
			paste(response_types, collapse = ", "), ")."))))
	}
	if (isTRUE(metadata$requires_kk_matching_design) && !isTRUE(des_obj$is_a_kk_matching_capable())) {
		stop(structure(class = c("edi_inference_design_incompatible", "error", "condition"), list(call = NULL,
			inference_class = cls, reason = "requires_kk_matching_design", message = paste0(
			cls, " requires a KK matching-on-the-fly design (DesignSeqOneByOneKK14 or subclass) ",
			"or DesignFixedBinaryMatch."))))
	}
	invisible(NULL)
}

infer_inference_response_types = function(name) {
	base = if (identical(name, "Inference") || grepl("^InferenceAll", name)) {
		c("continuous", "incidence", "count", "proportion", "survival", "ordinal")
	} else if (grepl("^InferenceContin", name) || grepl("^InferenceBai", name)) {
		"continuous"
	} else if (grepl("^InferenceCount", name)) {
		"count"
	} else if (grepl("^InferenceIncid", name) || grepl("^InferenceIncidence", name)) {
		"incidence"
	} else if (grepl("^InferenceOrdinal", name)) {
		"ordinal"
	} else if (grepl("^InferenceProp", name)) {
		"proportion"
	} else if (grepl("^InferenceSurvival", name)) {
		"survival"
	} else {
		character()
	}
	setdiff(base, EDI_INFERENCE_RESPONSE_TYPE_EXCLUSIONS[[name]] %||% character())
}

infer_inference_likelihood_tier = function(name) {
	# Zou modified Poisson uses a Poisson working likelihood only to estimate a
	# log risk ratio. Its valid variance is the cluster-robust sandwich, so the
	# Poisson score/LR families are not inference for the reported estimator.
	if (identical(name, "InferenceIncidKKModifiedPoisson")) return("none")
	if (grepl("GEE|Quasi|Robust|Composite", name)) return("quasi")
	if (grepl("Cox|CondLogit|CondAdjCat|LWA", name)) return("partial")
	# DepCensTransform: InferenceSurvivalDepCensTransformRegr fits a full
	# parametric (bivariate log-normal transformation) likelihood with real
	# score/information/LR machinery and a parametric bootstrap -- before this
	# token was added it fell through every branch to "none", which violated
	# the tier table (none permits no LR/score/parametric bootstrap). See
	# fix_inference_hierarchy.md, "Asymptotic (Wald) No-Likelihood Migration",
	# 2026-08-17 tier-fix note.
	if (grepl(
		"OLS|Lin|LogRegr|LogBinomial|Probit|Poisson|NegBin|Hurdle|ZeroInflated|Beta|Weibull|GLMM|CLMM|PropOdds|Cauchit|Cloglog|Stereotype|ContRatio|AdjCat|OrderedProbit|BinomialIdentity|FractionalLogit|CountLikelihood|AsympLik|ParamBootstrap|OneLik|Copula|Frailty|DepCensTransform",
		name
	)) {
		return("full")
	}
	"none"
}

# Audited 2026-08-19 (fix_inference_hierarchy.md, "Audit which `Inference`
# classes actually use their `model_formula` in the fit..."): per-class
# TRUE/FALSE answer to "does this class's fit path actually read
# private$X`/`private$get_X()` (i.e. is the reported estimate/SE/CI/pval a
# function of the stored `model_formula`/covariates), or does it merely
# accept-and-ignore the formula like `SimpleMeanDifferenceSource`. Determined
# by reading each concrete class's own fit-path code (compute_estimate/
# compute_asymp_confidence_interval/compute_asymp_two_sided_pval and any
# abstract parent it inherits fit logic from), not guessed from class name.
# Any concrete class not listed here was not confidently audited and stays
# `NA` (unaudited) via the fallback below -- do not add entries from pattern
# matching alone.
EDI_INFERENCE_CLASSES_IGNORING_COVARIATES = c(
	# Closed-form/nonparametric estimators whose fit never reads private$X:
	# confirmed by grep for `private$X`/`get_X()`/`model.matrix` returning zero
	# hits in the defining file, cross-checked against the class's own
	# compute_estimate()/shared() fit code.
	"InferenceAllSimpleAverageDiff", "InferenceAllSimpleMeanDiffPooledVar",
	"InferenceAllSimpleWilcox", "InferenceAllKKMeanDiffIVWC", "InferenceAllKKWilcoxIVWC",
	"InferenceIncidCMH", "InferenceIncidExtendedRobins",
	"InferenceIncidMiettinenNurminenRiskDiff", "InferenceIncidNewcombeRiskDiff",
	"InferenceIncidWald", "InferenceIncidExactFisher", "InferenceIncidExactZhang",
	"InferenceSurvivalGehanWilcox", "InferenceSurvivalKMDiff", "InferenceSurvivalLogRank",
	"InferenceSurvivalRestrictedMeanDiff", "InferenceOrdinalJonckheereTerpstraTest",
	"InferenceOrdinalRidit",
	# InferenceOrdinalPairedSignTest: sign test on within-pair y-differences
	# (private$cached_values$KKstats$y_matched_diffs); private$X/get_X() never
	# read anywhere in its shared()/compute_estimate_with_bootstrap_weights()
	# fit path (inference_ordinal_paired_sign_test.R).
	"InferenceOrdinalPairedSignTest"
)

EDI_INFERENCE_CLASSES_USING_COVARIATES = c(
	# Regression/likelihood/GEE/GLMM/Cox/quantile-regression/g-computation
	# estimators confirmed to read private$X/private$get_X() (directly or via
	# an abstract parent's shared fit code) -- the formula causally affects
	# the reported estimate. Includes KK/IVWC "matching" classes
	# (compute_zhang_match_data_cpp(private$get_X(), ...)) where covariates
	# feed the matching/weighting scheme and therefore the estimate.
	"InferenceIncidRiskDiff", "InferenceIncidKKNewcombeRiskDiff", "InferenceIncidExactBinomial",
	"InferenceContinOLS", "InferenceContinLin", "InferenceContinQuantileRegr",
	"InferenceContinRobustRegr", "InferenceContinKKOLSIVWC", "InferenceContinKKOLSOneLik",
	"InferenceContinKKQuantileRegrIVWC", "InferenceContinKKQuantileRegrOneLik",
	"InferenceContinKKRobustRegrIVWC", "InferenceContinKKRobustRegrOneLik",
	"InferenceBaiAdjustedTKK14", "InferenceBaiAdjustedTKK21",
	"InferenceCountPoisson", "InferenceCountNegBin", "InferenceCountQuasiPoisson",
	"InferenceCountRobustPoisson", "InferenceCountHurdlePoisson", "InferenceCountHurdleNegBin",
	"InferenceCountZeroInflatedPoisson", "InferenceCountZeroInflatedNegBin",
	"InferenceCountPoissonKKGEE", "InferenceCountKKCondPoissonOneLik",
	"InferenceCountKKHurdlePoissonIVWC", "InferenceCountKKHurdlePoissonOneLik",
	"InferenceIncidLogRegr", "InferenceIncidProbitRegr", "InferenceIncidLogBinomial",
	"InferenceIncidModifiedPoisson", "InferenceIncidBinomialIdentityRiskDiff",
	"InferenceIncidGCompRiskDiff", "InferenceIncidGCompRiskRatio",
	"InferenceIncidKKGCompRiskDiff", "InferenceIncidKKGCompRiskRatio",
	"InferenceIncidKKModifiedPoisson", "InferenceIncidKKCondLogitIVWC",
	"InferenceIncidKKCondLogitOneLik", "InferenceIncidKKCondLogitGLMMIVWC",
	"InferenceIncidKKCondLogitGLMMOneLik", "InferenceIncidKKGEE",
	# ContinKKGLMM/CountKKGLMM/OrdinalKKGLMM: KKGLMM component's shared fit
	# builds X_fit via private$create_design_matrix()/glmm_predictors_df()
	# (inference_continuous_KK_glmm.R, inference_count_KK_combined.R,
	# inference_ordinal_KK_combined.R) -- covariates enter the mixed-model
	# fixed effects directly.
	"InferenceContinKKGLMM", "InferenceCountKKGLMM", "InferenceOrdinalKKGLMM",
	"InferenceOrdinalAdjCatLogitRegr", "InferenceOrdinalCauchitRegr",
	"InferenceOrdinalCloglogRegr", "InferenceOrdinalContRatioRegr",
	"InferenceOrdinalStereotypeLogitRegr", "InferenceOrdinalOrderedProbitRegr",
	"InferenceOrdinalPropOddsRegr", "InferenceOrdinalPartialProportionalOddsRegr",
	"InferenceOrdinalGCompMeanDiff", "InferenceOrdinalKKGEE",
	"InferenceOrdinalKKCondAdjCatLogitRegr", "InferenceOrdinalKKCLMM",
	"InferenceOrdinalKKCLMMProbit", "InferenceOrdinalKKCLMMCauchit", "InferenceOrdinalKKCLMMCloglog",
	"InferencePropBetaRegr", "InferencePropFractionalLogit", "InferencePropZeroOneInflatedBetaRegr",
	"InferencePropQuantileRegr", "InferencePropGCompMeanDiff", "InferencePropKKGEE",
	"InferencePropKKGLMM", "InferencePropKKQuantileRegrIVWC", "InferencePropKKQuantileRegrOneLik",
	"InferenceSurvivalCoxPHRegr", "InferenceSurvivalStratCoxPHRegr", "InferenceSurvivalWeibullRegr",
	"InferenceSurvivalDepCensTransformRegr", "InferenceSurvivalKKLWACoxPHIVWC",
	"InferenceSurvivalKKLWACoxPHOneLik", "InferenceSurvivalKKStratCoxPHIVWC",
	"InferenceSurvivalKKStratCoxPHOneLik", "InferenceSurvivalKKRankRegrIVWC",
	"InferenceSurvivalKKRankRegrOneLik",
	"InferenceSurvivalKKWeibullMarginal", "InferenceSurvivalGLMMWeibullFrailtyNormalIVWC",
	"InferenceSurvivalGLMMWeibullFrailtyNormalOneLik", "InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC",
	"InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik"
)

infer_inference_adjusts_for_covariates = function(name) {
	if (name %in% EDI_INFERENCE_CLASSES_IGNORING_COVARIATES) return(FALSE)
	if (name %in% EDI_INFERENCE_CLASSES_USING_COVARIATES) return(TRUE)
	NA
}

# `likelihood_concave`, audited 2026-11-16 by tracing each concrete class's fit
# path to the objective it optimizes (the fast_*_cpp kernel, or edi_lm_fit/glm.fit/
# quantreg::rq). The source table for the kernels is
# new_feature_plans/v1_1_0/multistart_nonconcave_likelihoods.md, "The finding".
#
# TRUE means the objective is concave (or, for the check-loss and M-estimator
# objectives, convex) in SOME parametrization of the parameters the kernel fits.
# A local optimum stays a local optimum under any smooth one-to-one
# reparametrization, so TRUE means: every local optimum is global, and a single
# start is enough. Example: Weibull AFT is concave in Burridge's (beta / sigma,
# 1 / sigma), so the kernel's (beta, log sigma) fit has no spurious optima either.
# FALSE means the objective can have several local optima (variance components,
# mixtures, a jointly fitted dispersion, bilinear terms, a non-log-concave link,
# a redescending psi, or a copula dependence parameter). Those classes need a
# multistart (multistart_nonconcave_likelihoods.md). NA means "not audited". It is
# allowed only on likelihood tiers "none" and "quasi" (GEE has estimating
# equations, not an objective). Every "full" and "partial" class must appear in
# exactly one list (tests/testthat/test-inference-likelihood-concave-registry.R).
EDI_INFERENCE_CLASSES_CONCAVE_LIKELIHOOD = c(
	# Gaussian linear model, one sigma (fast_ols_cpp / edi_lm_fit).
	"InferenceContinOLS", "InferenceContinLin",
	"InferenceContinKKOLSIVWC", "InferenceContinKKOLSOneLik",
	# (The KK quantile-regression OneLik classes were listed here while the registry took
	# their tier from the name; they declare likelihood_tier = "none", which wins since
	# 2026-11-18, and a "none" class carries no likelihood_concave.)
	# GLMs with canonical or log-concave links: logistic, probit, Poisson, and
	# log/identity binomial (concave on their feasible region). The fractional
	# logit and the Zou modified-Poisson working likelihood share these kernels.
	"InferenceIncidLogRegr", "InferenceIncidProbitRegr", "InferenceIncidLogBinomial",
	"InferenceIncidBinomialIdentityRiskDiff", "InferenceIncidModifiedPoisson",
	"InferencePropFractionalLogit", "InferenceCountPoisson",
	# Hurdle Poisson: a logit for the zero part plus a zero-truncated Poisson,
	# which is an exponential family in log lambda. Both parts are concave and
	# separable (fast_zero_augmented_poisson_cpp, hurdle branch).
	"InferenceCountHurdlePoisson",
	# Conditional Poisson on pairs (a binomial logit) plus a Poisson reservoir
	# with shared beta (fast_cpoisson_combined_with_var_cpp). A sum of concave terms.
	"InferenceCountKKCondPoissonOneLik",
	# Conditional logit on discordant pairs (+ a reservoir logit). The two
	# GLMM-named incidence classes now fit this stacked logit and no GLMM
	# (TODO-187, uses_reservoir_logit() == TRUE in inference_incidence_KK_cond_logit_glmm.R).
	"InferenceIncidKKCondLogitIVWC", "InferenceIncidKKCondLogitOneLik",
	"InferenceIncidKKCondLogitGLMMIVWC", "InferenceIncidKKCondLogitGLMMOneLik",
	# Cumulative-link ordinal models whose latent density is log-concave
	# (logistic, normal, Gumbel): concave jointly in (cutpoints, beta) (Pratt 1981).
	# Adjacent-category and continuation-ratio models are logit families. Conditional
	# adjacent-category is a conditional logit on the expanded data (clogit_helper).
	"InferenceOrdinalPropOddsRegr", "InferenceOrdinalOrderedProbitRegr",
	"InferenceOrdinalCloglogRegr", "InferenceOrdinalAdjCatLogitRegr",
	"InferenceOrdinalContRatioRegr", "InferenceOrdinalKKCondAdjCatLogitRegr",
	# Cox and stratified-Cox partial likelihoods. The LWA marginal Cox uses an
	# independence working partial likelihood.
	"InferenceSurvivalCoxPHRegr", "InferenceSurvivalStratCoxPHRegr",
	"InferenceSurvivalKKLWACoxPHIVWC", "InferenceSurvivalKKLWACoxPHOneLik",
	"InferenceSurvivalKKStratCoxPHIVWC", "InferenceSurvivalKKStratCoxPHOneLik",
	# Weibull AFT: concave in Burridge's parametrization, including grouped/
	# interval-censored data (the extreme-value density is log-concave).
	# KKWeibullMarginal is the same likelihood with cluster-robust SEs.
	"InferenceSurvivalWeibullRegr", "InferenceSurvivalKKWeibullMarginal",
	# quasi tier, but the fit maximizes the Poisson log-likelihood.
	"InferenceCountQuasiPoisson", "InferenceCountRobustPoisson"
)

EDI_INFERENCE_CLASSES_NONCONCAVE_LIKELIHOOD = c(
	# Random-effect marginal likelihoods (log sigma): fast_gaussian_lmm_cpp,
	# fast_poisson_glmm_cpp, fast_ordinal_glmm_cpp, fast_ordinal_clmm_cpp,
	# fast_clogit_plus_glmm_cpp (proportion pairs keep the GLMM), fast_hurdle_poisson_glmm_cpp.
	"InferenceContinKKGLMM", "InferenceCountKKGLMM", "InferenceOrdinalKKGLMM",
	"InferenceOrdinalKKCLMM", "InferenceOrdinalKKCLMMProbit",
	"InferenceOrdinalKKCLMMCloglog", "InferenceOrdinalKKCLMMCauchit",
	"InferencePropKKGLMM",
	"InferenceCountKKHurdlePoissonIVWC", "InferenceCountKKHurdlePoissonOneLik",
	# Frailty models: normal frailty (fast_weibull_frailty_cpp), and log-gamma
	# frailty fitted as a Clayton-copula Weibull AFT (fast_clayton_weibull_aft_optim_cpp).
	"InferenceSurvivalGLMMWeibullFrailtyNormalIVWC", "InferenceSurvivalGLMMWeibullFrailtyNormalOneLik",
	"InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC", "InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik",
	# Dependence parameter of the bivariate transformation (fast_dep_cens_transform_optim_cpp).
	"InferenceSurvivalDepCensTransformRegr",
	# Negative binomial with (beta, log theta) fitted jointly, and the mixtures.
	"InferenceCountNegBin", "InferenceCountHurdleNegBin",
	"InferenceCountZeroInflatedPoisson", "InferenceCountZeroInflatedNegBin",
	# Beta regression with (beta, log phi) fitted jointly, and the zero-one-inflated beta mixture.
	"InferencePropBetaRegr", "InferencePropZeroOneInflatedBetaRegr",
	# Bilinear score-by-coefficient term with a sign symmetry (multimodal; bug_fix_plans/v1_0_5/multimodal_log_liks.md).
	"InferenceOrdinalStereotypeLogitRegr",
	# Cauchy latent density is not log-concave.
	"InferenceOrdinalCauchitRegr",
	# quasi tier: the default method = "MM" uses Tukey's bisquare, a redescending
	# psi, so the objective is nonconvex. Huber (method = "M") would be convex.
	# The registry records the class default.
	"InferenceContinRobustRegr", "InferenceContinKKRobustRegrIVWC", "InferenceContinKKRobustRegrOneLik"
)

infer_inference_likelihood_concave = function(name) {
	if (name %in% EDI_INFERENCE_CLASSES_CONCAVE_LIKELIHOOD) return(TRUE)
	if (name %in% EDI_INFERENCE_CLASSES_NONCONCAVE_LIKELIHOOD) return(FALSE)
	NA
}

# The Suggests packages without which a class cannot be constructed and fitted
# (initialize() + compute_estimate()) at its default arguments. The registry's
# `required_packages` field is read from here, and InferenceSuite / Design
# discovery excludes a class whose package is missing (reported in
# `unavailable_due_to_missing_packages`). Derived 2026-11-21 from the classes'
# own constructor guards (check_package_installed() + stop("Package 'X' is
# required ...")) and confirmed by constructing and fitting every exported
# class with all Suggests packages removed from the library path.
# Tested by test-inference-required-packages-registry.R.
EDI_INFERENCE_REQUIRED_PACKAGES = list(
	InferenceContinQuantileRegr = "quantreg",
	InferencePropQuantileRegr = "quantreg",
	InferenceContinKKQuantileRegrIVWC = "quantreg",
	InferenceContinKKQuantileRegrOneLik = "quantreg",
	InferencePropKKQuantileRegrIVWC = "quantreg",
	InferencePropKKQuantileRegrOneLik = "quantreg",
	InferenceBaiAdjustedTKK14 = "nbpMatching",
	InferenceBaiAdjustedTKK21 = "nbpMatching"
)

# Suggests packages that inference code checks for, but only on a path a class
# does not take at its default arguments, so they are not `required_packages`:
# the class constructs and fits without them and errors (or falls back) only
# when that path is asked for. Each entry says which path.
EDI_INFERENCE_OPTIONAL_PATH_PACKAGES = list(
	ordinal = paste(
		"weighted ordinal mixed-model refits;",
		"alternative fits in InferenceOrdinalPartialProportionalOdds"
	),
	VGAM = "alternative fits in InferenceOrdinalPartialProportionalOdds"
	# glmmTMB, betareg and interval left this list when their paths became native (commits a0609284 and b30ad115,
	# 2026-12-14): no inference code checks for them any more. glmmTMB and betareg stay in Suggests as test references.
)

infer_inference_required_packages = function(name) {
	EDI_INFERENCE_REQUIRED_PACKAGES[[name]] %||% character()
}

# Further likelihood properties, audited 2026-11-16 alongside `likelihood_concave`.
# Each concrete "full"/"partial" likelihood class has one entry. Parameter layouts and
# derivative sources were checked against live fits: each class was fitted on simulated
# data and its get_likelihood_test_spec() was read. The kernels' own parameter-vector
# comments were read too. The fields are:
#
# mle_nonexistence: the data configurations under which the regression coefficients
#   have no finite maximizer (the estimate diverges and the optimizer reports
#   non-convergence or a huge |beta|). character(0) means the MLE is finite whenever the
#   design matrix has full rank. Vocabulary (EDI_LIKELIHOOD_MLE_NONEXISTENCE_CAUSES):
#   "separation" (a linear combination of covariates perfectly separates outcome
#   levels: logit/probit/ordinal/zero-part models), "zero_count_arm" (an arm, or a
#   covariate-defined subgroup, has all-zero outcomes under a log link) and
#   "monotone_likelihood" (survival: an arm has no events, or event order is
#   perfectly predicted).
# boundary_parameters: nuisance parameters whose MLE (or null value) can sit on the
#   edge of the parameter space. There the Wald/LR/score null distributions are no
#   longer the usual chi-square (for one boundary parameter, typically a 50:50 chi-bar-
#   square mixture), and a log-scale parameter can run off toward -Inf. Vocabulary
#   (EDI_LIKELIHOOD_BOUNDARY_PARAMETERS): "random_effect_variance",
#   "dispersion_poisson_limit" (theta -> Inf), "inflation_probability" (zero- or one-
#   inflation probability -> 0), "probability_feasible_region" (fitted probabilities
#   at 0 or 1), "copula_dependence" (Clayton theta -> 0, independence) and
#   "correlation" (|rho| -> 1, clamped at |atanh rho| = 3 in the kernel).
# parameter_layout: the ordered blocks of the parameter vector that the likelihood
#   test spec optimizes (spec$extract_start(spec$full_fit)), as
#   list(blocks = list(<lik_param_block>...), treatment_index = "<expr>"). Block sizes
#   and treatment_index are expressions in p = ncol(spec$X) (regression columns as the
#   spec sees them, intercept included when present) and K = the number of ordinal
#   categories. NULL means the class exposes no single likelihood parameter vector:
#   either it has no get_likelihood_test_spec() (IVWC combinations, rq/quasi fits,
#   CLMM-only paths), or the vector is internal to the fit.
# derivatives: c(score = , information = ), each "analytic" (closed form, in C++ or R)
#   or "numerical" (finite differences, or a Hessian finite-differenced from an
#   analytic gradient). NULL when parameter_layout is NULL.
# nonregular_points: free-text descriptions of parameter values where the model is
#   not regular (a parameter is unidentified, or the information is singular), so the
#   asymptotic tests misbehave near those values. character(0) means none known.
EDI_LIKELIHOOD_MLE_NONEXISTENCE_CAUSES = c("separation", "zero_count_arm", "monotone_likelihood")
EDI_LIKELIHOOD_BOUNDARY_PARAMETERS = c(
	"random_effect_variance", "dispersion_poisson_limit", "inflation_probability",
	"probability_feasible_region", "copula_dependence", "correlation"
)
EDI_LIKELIHOOD_PARAMETER_ROLES = c("coefficients", "cutpoints", "nuisance")
EDI_LIKELIHOOD_PARAMETER_SCALES = c("identity", "log", "atanh", "constrained")
EDI_LIKELIHOOD_DERIVATIVE_SOURCES = c("analytic", "numerical")

lik_param_block = function(name, size, role = "nuisance", scale = "identity") {
	list(name = name, size = as.character(size), role = role, scale = scale)
}
lik_layout = function(..., treatment_index) {
	list(blocks = list(...), treatment_index = as.character(treatment_index))
}
lik_props = function(mle_nonexistence = character(), boundary_parameters = character(),
		parameter_layout = NULL, derivatives = NULL, nonregular_points = character()) {
	list(
		mle_nonexistence = mle_nonexistence,
		boundary_parameters = boundary_parameters,
		parameter_layout = parameter_layout,
		derivatives = derivatives,
		nonregular_points = nonregular_points
	)
}

EDI_INFERENCE_LIKELIHOOD_PROPERTIES = local({
	b = function(scale = "identity") lik_param_block("beta", "p", "coefficients", scale)
	cut = lik_param_block("cutpoints", "K-1", "cutpoints")
	log1 = function(nm) lik_param_block(nm, 1L, "nuisance", "log")
	exact = c(score = "analytic", information = "analytic")
	num_info = c(score = "analytic", information = "numerical")
	coef_only = function(j = "2", scale = "identity") lik_layout(b(scale), treatment_index = j)
	ordinal = function(...) lik_layout(cut, b(), ..., treatment_index = "K")
	zero_aug = lik_layout(
		lik_param_block("beta_count", "p", "coefficients"),
		lik_param_block("beta_zero", "p", "nuisance"),
		treatment_index = "2"
	)
	stereotype_np = paste(
		"beta_T = 0: the category score parameters phi multiply beta, so they are not",
		"identified when the effect is zero; the likelihood is flat in phi there and",
		"Wald/score tests near zero effect are non-regular."
	)
	zi_np = paste(
		"Inflation probability -> 0: the inflation-part coefficients are not identified",
		"(a Davies-type problem), so testing 'no inflation' is non-regular."
	)
	sep = "separation"; zc = "zero_count_arm"; mono = "monotone_likelihood"
	re = "random_effect_variance"
	gaussian_layout = lik_layout(b(), treatment_index = "2")

	props = list(
		InferenceContinOLS = lik_props(parameter_layout = gaussian_layout, derivatives = exact),
		InferenceContinLin = lik_props(parameter_layout = gaussian_layout, derivatives = exact),
		InferenceContinKKOLSOneLik = lik_props(parameter_layout = gaussian_layout, derivatives = exact),
		InferenceContinKKOLSIVWC = lik_props(),
		InferenceContinKKGLMM = lik_props(
			boundary_parameters = re,
			parameter_layout = lik_layout(b(), log1("log_sigma_e"), log1("log_sigma_b"), treatment_index = "2"),
			derivatives = exact
		),

		InferenceIncidLogRegr = lik_props(sep, parameter_layout = coef_only(), derivatives = exact),
		InferenceIncidProbitRegr = lik_props(sep, parameter_layout = coef_only(), derivatives = exact),
		InferenceIncidLogBinomial = lik_props(
			c(sep, zc), "probability_feasible_region",
			parameter_layout = coef_only(scale = "constrained"),
			derivatives = c(score = "numerical", information = "numerical")
		),
		InferenceIncidBinomialIdentityRiskDiff = lik_props(
			boundary_parameters = "probability_feasible_region",
			parameter_layout = coef_only(scale = "constrained"), derivatives = exact
		),
		InferenceIncidModifiedPoisson = lik_props(zc, parameter_layout = coef_only(), derivatives = exact),
		InferencePropFractionalLogit = lik_props(sep),
		InferenceIncidKKCondLogitIVWC = lik_props(sep),
		InferenceIncidKKCondLogitOneLik = lik_props(sep, parameter_layout = coef_only(), derivatives = exact),
		# IVWC fits the discordant-pair conditional logit alone: no intercept column,
		# so the treatment is column 1.
		InferenceIncidKKCondLogitGLMMIVWC = lik_props(sep, parameter_layout = coef_only("1"), derivatives = exact),
		InferenceIncidKKCondLogitGLMMOneLik = lik_props(sep, parameter_layout = coef_only(), derivatives = exact),

		InferenceCountPoisson = lik_props(zc, parameter_layout = coef_only(), derivatives = exact),
		InferenceCountNegBin = lik_props(
			zc, "dispersion_poisson_limit",
			parameter_layout = lik_layout(b(), log1("log_theta"), treatment_index = "2"),
			derivatives = exact
		),
		# The spec covers the truncated-negbin count part only. The zero part is a
		# separate logistic fit.
		InferenceCountHurdleNegBin = lik_props(
			c(sep, zc), "dispersion_poisson_limit",
			parameter_layout = lik_layout(b(), log1("log_theta"), treatment_index = "2"),
			derivatives = exact
		),
		InferenceCountHurdlePoisson = lik_props(c(sep, zc), parameter_layout = zero_aug, derivatives = exact),
		InferenceCountZeroInflatedPoisson = lik_props(
			c(sep, zc), "inflation_probability",
			parameter_layout = zero_aug, derivatives = exact, nonregular_points = zi_np
		),
		InferenceCountZeroInflatedNegBin = lik_props(
			c(sep, zc), c("inflation_probability", "dispersion_poisson_limit"),
			parameter_layout = lik_layout(
				lik_param_block("beta_count", "p", "coefficients"),
				lik_param_block("beta_zero", "p", "nuisance"),
				log1("log_theta"),
				treatment_index = "2"
			),
			derivatives = num_info, nonregular_points = zi_np
		),
		# KK OneLik count specs have no spec$X; p is the number of regression columns.
		InferenceCountKKCondPoissonOneLik = lik_props(zc, parameter_layout = coef_only(), derivatives = exact),
		InferenceCountKKGLMM = lik_props(
			zc, re, parameter_layout = lik_layout(b(), log1("log_sigma"), treatment_index = "2"), derivatives = exact
		),
		InferenceCountKKHurdlePoissonOneLik = lik_props(
			c(sep, zc), re, parameter_layout = lik_layout(b(), log1("log_sigma"), treatment_index = "2"), derivatives = exact
		),
		InferenceCountKKHurdlePoissonIVWC = lik_props(c(sep, zc), re),

		InferenceOrdinalPropOddsRegr = lik_props(sep, parameter_layout = ordinal(), derivatives = exact),
		InferenceOrdinalOrderedProbitRegr = lik_props(sep, parameter_layout = ordinal(), derivatives = exact),
		InferenceOrdinalCloglogRegr = lik_props(sep, parameter_layout = ordinal(), derivatives = exact),
		InferenceOrdinalCauchitRegr = lik_props(sep, parameter_layout = ordinal(), derivatives = exact),
		InferenceOrdinalAdjCatLogitRegr = lik_props(sep, parameter_layout = ordinal(), derivatives = exact),
		InferenceOrdinalContRatioRegr = lik_props(sep, parameter_layout = ordinal(), derivatives = exact),
		InferenceOrdinalStereotypeLogitRegr = lik_props(
			sep,
			parameter_layout = ordinal(lik_param_block("phi_scores", "K-2", "nuisance", "constrained")),
			derivatives = num_info, nonregular_points = stereotype_np
		),
		InferenceOrdinalKKCondAdjCatLogitRegr = lik_props(sep),
		InferenceOrdinalKKGLMM = lik_props(
			sep, re, parameter_layout = ordinal(log1("log_sigma")), derivatives = num_info
		),
		InferenceOrdinalKKCLMM = lik_props(sep, re),
		InferenceOrdinalKKCLMMProbit = lik_props(sep, re),
		InferenceOrdinalKKCLMMCloglog = lik_props(sep, re),
		InferenceOrdinalKKCLMMCauchit = lik_props(sep, re),

		InferencePropBetaRegr = lik_props(
			parameter_layout = lik_layout(b(), log1("log_phi"), treatment_index = "2"), derivatives = exact
		),
		InferencePropZeroOneInflatedBetaRegr = lik_props(
			sep, "inflation_probability",
			parameter_layout = lik_layout(
				b(), log1("log_phi"),
				lik_param_block("gamma_zero", "p", "nuisance"),
				lik_param_block("gamma_one", "p", "nuisance"),
				treatment_index = "2"
			),
			derivatives = exact
		),
		InferencePropKKGLMM = lik_props(
			boundary_parameters = re,
			parameter_layout = lik_layout(b(), log1("log_sigma"), treatment_index = "2"), derivatives = exact
		),

		InferenceSurvivalCoxPHRegr = lik_props(mono, parameter_layout = coef_only("1"), derivatives = exact),
		InferenceSurvivalStratCoxPHRegr = lik_props(mono, parameter_layout = coef_only("1"), derivatives = exact),
		InferenceSurvivalKKLWACoxPHOneLik = lik_props(mono, parameter_layout = coef_only("1"), derivatives = exact),
		InferenceSurvivalKKStratCoxPHOneLik = lik_props(mono, parameter_layout = coef_only("1"), derivatives = exact),
		InferenceSurvivalKKLWACoxPHIVWC = lik_props(mono),
		InferenceSurvivalKKStratCoxPHIVWC = lik_props(mono),
		InferenceSurvivalWeibullRegr = lik_props(
			mono, parameter_layout = lik_layout(b(), log1("log_sigma"), treatment_index = "2"), derivatives = exact
		),
		InferenceSurvivalKKWeibullMarginal = lik_props(mono),
		InferenceSurvivalDepCensTransformRegr = lik_props(
			mono, "correlation",
			parameter_layout = lik_layout(
				lik_param_block("beta_event", "p", "coefficients"),
				lik_param_block("beta_cens", "p", "nuisance"),
				log1("log_sigma_event"), log1("log_sigma_cens"),
				lik_param_block("atanh_rho", 1L, "nuisance", "atanh"),
				treatment_index = "2"
			),
			derivatives = num_info
		),
		# Normal frailty builds its design with the treatment column first.
		InferenceSurvivalGLMMWeibullFrailtyNormalOneLik = lik_props(
			mono, re,
			parameter_layout = lik_layout(b(), log1("log_sigma_eps"), log1("log_sigma_u"), treatment_index = "1"),
			derivatives = num_info
		),
		InferenceSurvivalGLMMWeibullFrailtyNormalIVWC = lik_props(mono, re),
		# Log-gamma frailty is fitted as a Clayton-copula Weibull AFT.
		InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik = lik_props(
			mono, "copula_dependence",
			parameter_layout = lik_layout(b(), log1("log_sigma"), log1("log_theta_clayton"), treatment_index = "2"),
			derivatives = num_info
		),
		InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC = lik_props(mono, "copula_dependence"),

		# quasi tier: fitted objectives, no likelihood test spec.
		InferenceCountQuasiPoisson = lik_props(zc),
		InferenceCountRobustPoisson = lik_props(zc),
		InferenceContinRobustRegr = lik_props(),
		InferenceContinKKRobustRegrIVWC = lik_props(),
		InferenceContinKKRobustRegrOneLik = lik_props()
	)
	props
})

infer_inference_likelihood_properties = function(name) {
	EDI_INFERENCE_LIKELIHOOD_PROPERTIES[[name]] %||% list(
		mle_nonexistence = NA_character_,
		boundary_parameters = NA_character_,
		parameter_layout = NULL,
		derivatives = NULL,
		nonregular_points = NA_character_
	)
}

# ---- information-matrix policy and provenance (v1.1.0-TODO-313) ----------------------------------------
# One source of truth for which information matrix each procedure uses and for what each class's
# information hooks return. Code that picks a matrix reads it from here through the accessors below
# (edi_information_policy(), edi_information_source_for(), edi_information_offers_fisher(), ...); no
# other file passes a literal "fisher" / "observed" to the information machinery
# (test-information-policy-registry-single-source.R checks this statically).
#
# EDI_INFORMATION_POLICY, one row per procedure:
#   matrix        "observed" (always that matrix) or "class_default" (the edi_asymp(information = )
#                 preference; "auto" resolves to the class default, EDI_INFORMATION_CLASS_DEFAULT_ORDER).
#   evaluated_at  where the matrix is evaluated: "mle" (the full fit, beta_w estimated), "null_fit" (beta_w
#                 fixed at delta, nuisance parameters re-estimated) or "null_fit_per_delta" (the null fit
#                 of every delta a CI search tries). v1.4.0-TODO-22 may add an opt-in "mle" for the score
#                 test; EDI_INFORMATION_EVALUATION_POINTS already lists it.
#   user_choice   whether edi_asymp(information = ) changes the matrix.
#   fallback      when the preferred matrix is missing: "configured_preference" (the call's preference,
#                 resolved as for the score test), "none" (an error, so the call reports an NA with a
#                 reason) or "observed".
#   reference     the literature behind the row (the decisions are cited in the comment below).
# Wald: observed information at the MLE by default (DECISION-v1.0.6-TODO-215a; Efron and Hinkley 1978); the
# expected (Fisher) information at the MLE on request, edi_wald(information = "fisher"), on a class whose
# provenance offers it, with the class's own SE only (DECISION-v1.1.0-TODO-313b, amending 215a). Score test and score CI: the class default, which is the expected (Fisher) information
# where the class's Fisher hook really is the expected information (or equals it everywhere by theory),
# else the observed information (DECISION-v1.0.6-TODO-215a, -306, -311a, -311b; Rao 1948). At a boundary
# (Kuhn-Tucker) fit the class's hooks apply their own boundary rule (`at_boundary` in the provenance).
EDI_INFORMATION_SOURCES = c("fisher", "observed", "legacy")
EDI_INFORMATION_EVALUATION_POINTS = c("mle", "null_fit", "null_fit_per_delta", "theta")
EDI_INFORMATION_POLICY = list(
	# `matrix` is the default; user_choice = TRUE: edi_wald(information = "fisher") asks for the Fisher hook at the MLE
	wald_se = list(matrix = "observed", evaluated_at = "mle", user_choice = TRUE,
		fallback = "configured_preference", reference = "Efron and Hinkley 1978"),
	wald_test = list(matrix = "observed", evaluated_at = "mle", user_choice = TRUE,
		fallback = "configured_preference", reference = "Efron and Hinkley 1978"),
	wald_ci = list(matrix = "observed", evaluated_at = "mle", user_choice = TRUE,
		fallback = "configured_preference", reference = "Efron and Hinkley 1978"),
	score_test = list(matrix = "class_default", evaluated_at = "null_fit", user_choice = TRUE,
		fallback = "none", reference = "Rao 1948"),
	score_ci = list(matrix = "class_default", evaluated_at = "null_fit_per_delta", user_choice = TRUE,
		fallback = "none", reference = "Rao 1948"),
	# evaluate_information_at() (off-optimum evaluation, inference_mixin_off_optimum_likelihood_eval.R)
	off_optimum = list(matrix = "class_default", evaluated_at = "theta", user_choice = FALSE,
		fallback = "observed", reference = "inference_mixin_off_optimum_likelihood_eval.R")
)
# "auto" -> the first source the class offers, in this order; "legacy" (the spec's / fit's untyped
# `information`) when it offers neither.
EDI_INFORMATION_CLASS_DEFAULT_ORDER = c("fisher", "observed", "legacy")
# A preference that names no single source (the legacy resolution): the first matrix found, in this order.
EDI_INFORMATION_UNRESOLVED_ORDER = c("fisher", "observed", "legacy")

# EDI_INFERENCE_INFORMATION_PROVENANCE: per likelihood class (every class with a parameter_layout in
# EDI_INFERENCE_LIKELIHOOD_PROPERTIES; test-information-provenance-labels.R checks the labels numerically),
# what each hook actually returns when get_information_matrix() asks for it:
#   fisher    the "fisher" source (spec$fisher_information(fit), else the fit's `fisher_information`)
#   observed  the "observed" source (spec$observed_information(fit), else the fit's `observed_information`)
#   legacy    the untyped spec$information(fit) / fit$information
# each one of EDI_INFORMATION_PROVENANCE_KINDS:
#   "expected"         the expected (Fisher) information at the fit's parameters
#   "observed"         minus the Hessian of the log-likelihood (partial likelihood for Cox)
#   "equal_by_theory"  a matrix that is both, by theory; `equal_where` says where: "everywhere" (canonical
#                      links; a beta block with sigma^2 plugged in) or "at_mle_only" (the observed cross terms
#                      vanish only at the MLE). Only "everywhere" counts as expected at a null fit.
#   "kkt_at_boundary"  the Kuhn-Tucker (face-restricted) information only
#   "hybrid"           observed blocks with an expected-style zero cross block (Gaussian LMM)
#   "none"             nothing (the source is missing)
# expected_conditioning (owner request 2026-12-12, v1.1.0-TODO-313): what an "expected" (or "equal_by_theory")
#   matrix averages over: "covariates" (conditional on the design and covariates X and w, averaging over y only:
#   every expected matrix today, X'WX, cumulative-link, beta, truncated NB), "covariates_and_censoring" (survival:
#   also conditional on the observed censoring times; reserved for the Weibull expected information of
#   v1.4.0-TODO-23, no class uses it yet) or "not_applicable" (no hook is "expected" or "equal_by_theory").
# at_boundary: what the hooks do at a boundary fit: "unchanged", "kkt_at_boundary" (face-restricted
#   information at a fitted probability on the boundary, DECISION-v1.1.0-TODO-311b) or
#   "dispersion_limit_block" (the NB dispersion row / column replaced by a unit block at the Poisson limit).
# fisher_offer_withheld: NA, or why the class does not offer "fisher" although its Fisher hook qualifies
#   (today only a class without likelihood tests).
# by_estimand: per-estimand overrides of the above (none today: the marginal estimands use the
#   conditional fit's information through the delta method).
# The class offers "fisher" (supports_fisher_information(), the class-support `information` field) only
# when its Fisher hook is "expected", or "equal_by_theory" everywhere, and nothing withholds it
# (edi_information_offers_fisher()); it offers "observed" when its observed hook is not "none".
EDI_INFORMATION_PROVENANCE_KINDS = c("expected", "observed", "equal_by_theory", "kkt_at_boundary", "hybrid", "none")
EDI_INFORMATION_EQUALITY_WHERE = c("everywhere", "at_mle_only")
EDI_INFORMATION_BOUNDARY_RULES = c("unchanged", "kkt_at_boundary", "dispersion_limit_block")
EDI_INFORMATION_EXPECTED_CONDITIONING = c("covariates", "covariates_and_censoring", "not_applicable")
EDI_INFORMATION_FISHER_OFFER_KINDS = "expected"
EDI_INFORMATION_FISHER_OFFER_EQUAL_WHERE = "everywhere"

info_provenance = function(fisher, observed, legacy, expected_conditioning, equal_where = NA_character_,
		at_boundary = "unchanged", fisher_offer_withheld = NA_character_, by_estimand = list(), note = character()) {
	list(fisher = fisher, observed = observed, legacy = legacy, expected_conditioning = expected_conditioning,
		equal_where = equal_where, at_boundary = at_boundary, fisher_offer_withheld = fisher_offer_withheld,
		by_estimand = by_estimand, note = note)
}

EDI_INFERENCE_INFORMATION_PROVENANCE = local({
	ebt = "equal_by_theory"; ex = "expected"; obs = "observed"
	everywhere = function(legacy = ebt, ...) info_provenance(ebt, ebt, legacy, "covariates", equal_where = "everywhere", ...)
	observed_only = function(legacy = obs, ...) info_provenance(obs, obs, legacy, "not_applicable", ...)
	# DECISION-v1.1.0-TODO-313a (a): the seven equal-by-theory classes below offer "fisher" and "observed" (no withheld entry)
	cumlink = info_provenance(ex, obs, obs, "covariates",
		# v1.0.6-TODO-142
		note = "ordinal_cumlink_expected_information(); the C++ fit returns only the observed information")
	list(
		InferenceContinOLS = everywhere(legacy = "none",
			note = "X'X / sigma^2 with the full-model sigma^2 plugged in"),
		InferenceContinLin = everywhere(legacy = "none",
			note = "X'X / sigma^2 with the full-model sigma^2 plugged in"),
		InferenceContinKKOLSOneLik = everywhere(
			note = "X'X / sigma^2 with the full-model sigma^2 plugged in"),
		InferenceContinKKGLMM = info_provenance("hybrid", "hybrid", "hybrid", "not_applicable",
			note = "get_gaussian_lmm_fisher_cpp(): a finite-difference observed Hessian with the beta-variance cross block set to 0"),

		InferenceIncidLogRegr = everywhere(note = "canonical link: -get_logistic_regression_hessian_cpp(X, b) has no y"),
		InferenceIncidProbitRegr = info_provenance(ex, obs, ex, "covariates",
			# DECISION-v1.1.0-TODO-311d; DECISION-v1.1.0-TODO-311e
			note = "fisher: X'WX, W = phi^2 / (Phi (1 - Phi)); observed: the true observed Hessian; the class's own Wald SE uses the observed information"),
		InferenceIncidLogBinomial = info_provenance(ex, obs, obs, "covariates", at_boundary = "kkt_at_boundary",
			# DECISION-v1.1.0-TODO-311b; DECISION-v1.1.0-TODO-311g
			note = "fisher: X'WX, W = mu / (1 - mu) on interior fits, the observed rule if non-finite; observed: finite-difference Hessian; the class's own Wald SE uses the observed information at an interior MLE"),
		InferenceIncidBinomialIdentityRiskDiff = info_provenance(ex, obs, obs, "covariates", at_boundary = "kkt_at_boundary",
			# DECISION-v1.1.0-TODO-311b; DECISION-v1.1.0-TODO-311g
			note = "fisher: X'WX, W = 1 / (mu (1 - mu)) on interior fits, the observed rule if non-finite; the class's own Wald SE uses the observed information at an interior MLE"),
		InferenceIncidModifiedPoisson = everywhere(fisher_offer_withheld = "no likelihood tests (Zou working Poisson likelihood): no information preference is offered",
			note = "canonical Poisson working likelihood"),
		InferenceIncidKKCondLogitOneLik = everywhere(
			note = "stacked conditional + reservoir logit, canonical link"),
		InferenceIncidKKCondLogitGLMMIVWC = everywhere(
			note = "clogit_reservoir_logit_information(): Z' diag(wt mu (1 - mu)) Z"),
		InferenceIncidKKCondLogitGLMMOneLik = everywhere(
			note = "clogit_reservoir_logit_information(): Z' diag(wt mu (1 - mu)) Z"),

		InferenceCountPoisson = everywhere(note = "canonical link: -get_poisson_regression_hessian_cpp(X, b) has no y"),
		InferenceCountNegBin = observed_only(at_boundary = "dispersion_limit_block",
			note = "all three hooks are -get_negbin_regression_hessian_cpp(X, y, ...)"),
		InferenceCountHurdleNegBin = info_provenance(ex, obs, obs, "covariates", at_boundary = "dispersion_limit_block",
			# DECISION-v1.1.0-TODO-311a
			note = "fisher: the C++ fit's expected_information of the zero-truncated NB count part"),
		InferenceCountHurdlePoisson = observed_only(note = "the fit's fisher_information field holds the observed Hessian"),
		InferenceCountZeroInflatedPoisson = observed_only(note = "the fit's fisher_information field holds the observed Hessian"),
		InferenceCountZeroInflatedNegBin = info_provenance("none", "observed", "observed", "not_applicable",
			note = "no Fisher hook: the spec and the fit carry the observed information only"),
		InferenceCountKKCondPoissonOneLik = observed_only(note = "the fit's fisher_information field holds the observed Hessian"),
		InferenceCountKKGLMM = observed_only(note = "-get_poisson_glmm_hessian_cpp() (Gauss-Hermite quadrature)"),
		InferenceCountKKHurdlePoissonOneLik = observed_only(note = "combined hurdle Hessian; the fit's fisher_information field is observed"),

		InferenceOrdinalPropOddsRegr = cumlink,
		InferenceOrdinalOrderedProbitRegr = cumlink,
		InferenceOrdinalCloglogRegr = cumlink,
		InferenceOrdinalCauchitRegr = cumlink,
		InferenceOrdinalAdjCatLogitRegr = everywhere(
			note = "canonical multinomial (adjacent-category logit): the Hessian does not depend on y"),
		InferenceOrdinalContRatioRegr = observed_only(note = "y sets the risk sets, so the Hessian is y-dependent"),
		InferenceOrdinalStereotypeLogitRegr = observed_only(),
		InferenceOrdinalKKGLMM = observed_only(note = "the C++ fit's fisher_information field holds obj.hessian(), read through every slot"),

		InferencePropBetaRegr = info_provenance(ex, obs, obs, "covariates",
			# DECISION-v1.1.0-TODO-306
			note = "fisher: the C++ fit's expected_information (Ferrari and Cribari-Neto 2004); the fit's fisher_information field is observed"),
		InferencePropZeroOneInflatedBetaRegr = info_provenance(ex, obs, obs, "covariates",
			# DECISION-v1.1.0-TODO-306
			note = "fisher: the C++ fit's expected_information"),
		InferencePropKKGLMM = observed_only(),

		# fisher / legacy read the fit's fisher_information field: the observed information at the MLE, but at a
		# constrained null fit the kernel returns it with the fixed coordinate's row and column set to 0 (latent:
		# "auto" reads the observed hook, which recomputes the full matrix).
		InferenceSurvivalCoxPHRegr = info_provenance("hybrid", obs, "hybrid", "not_applicable",
			note = "partial likelihood; fisher / legacy: the fit's fisher_information field, zero fixed-coordinate row / column at a null fit"),
		InferenceSurvivalStratCoxPHRegr = info_provenance("hybrid", obs, "hybrid", "not_applicable",
			note = "partial likelihood; fisher / legacy: the fit's fisher_information field, zero fixed-coordinate row / column at a null fit"),
		InferenceSurvivalKKLWACoxPHOneLik = observed_only(note = "partial likelihood"),
		InferenceSurvivalKKStratCoxPHOneLik = observed_only(note = "partial likelihood"),
		# DECISION-v1.1.0-TODO-311c; v1.4.0-TODO-23
		InferenceSurvivalWeibullRegr = observed_only(note = "no expected information under right censoring yet (planned for EDI v1.4.0; see the EDI roadmap on GitHub)"),
		InferenceSurvivalDepCensTransformRegr = observed_only(),
		InferenceSurvivalGLMMWeibullFrailtyNormalOneLik = info_provenance("none", obs, obs, "not_applicable",
			# DECISION-v1.1.0-TODO-311c
			note = "the fit's observed_information; no Fisher hook or field"),
		# DECISION-v1.1.0-TODO-311c
		InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik = observed_only(note = "Clayton-copula Weibull AFT objective Hessian")
	)
})

infer_inference_information_provenance = function(name) {
	EDI_INFERENCE_INFORMATION_PROVENANCE[[name]]
}

validate_information_provenance = function(prov, name) {
	if (is.null(prov)) return(invisible(TRUE))
	bad = function(what) stop(sprintf("Inference metadata for %s has invalid `information_provenance` (%s).", name, what), call. = FALSE)
	if (!is.list(prov) || !all(c("fisher", "observed", "legacy") %in% names(prov))) bad("needs fisher, observed and legacy")
	for (h in c("fisher", "observed", "legacy")) {
		if (!is.character(prov[[h]]) || length(prov[[h]]) != 1L || !(prov[[h]] %in% EDI_INFORMATION_PROVENANCE_KINDS)) bad(h)
	}
	uses_equal = any(c(prov$fisher, prov$observed, prov$legacy) == "equal_by_theory")
	if (uses_equal != !is.na(prov$equal_where)) bad("equal_where goes with an equal_by_theory hook")
	if (!is.na(prov$equal_where) && !(prov$equal_where %in% EDI_INFORMATION_EQUALITY_WHERE)) bad("equal_where")
	if (!(prov$at_boundary %in% EDI_INFORMATION_BOUNDARY_RULES)) bad("at_boundary")
	ec = prov$expected_conditioning
	if (!is.character(ec) || length(ec) != 1L || !(ec %in% EDI_INFORMATION_EXPECTED_CONDITIONING)) bad("expected_conditioning")
	has_expected = any(c(prov$fisher, prov$observed, prov$legacy) %in% c("expected", "equal_by_theory"))
	if (identical(ec, "not_applicable") == has_expected) bad("expected_conditioning is not_applicable iff no hook is expected or equal_by_theory")
	if (length(prov$by_estimand) && (is.null(names(prov$by_estimand)) || !all(nzchar(names(prov$by_estimand))))) bad("by_estimand")
	invisible(TRUE)
}

# Refs: v1.1.0-TODO-313
#' The information policy row of one procedure (EDI_INFORMATION_POLICY).
#' @keywords internal
#' @noRd
edi_information_policy = function(procedure) {
	row = EDI_INFORMATION_POLICY[[procedure]]
	if (is.null(row)) stop("no information policy for procedure ", procedure, call. = FALSE)
	row
}

#' The information provenance of the first of `class_names` (a class vector, most specific first) that has
#' one, from the registry record (else the table, before the registry is populated); NULL for a class with
#' no likelihood information. `estimand` applies a by_estimand override.
#' @keywords internal
#' @noRd
edi_information_provenance = function(class_names, estimand = NULL) {
	for (cl in class_names) {
		rec = get0(cl, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)
		prov = if (is.null(rec)) EDI_INFERENCE_INFORMATION_PROVENANCE[[cl]] else rec$information_provenance
		if (is.null(prov)) next
		if (!is.null(estimand) && !is.null(prov$by_estimand[[estimand]])) prov = utils::modifyList(prov, prov$by_estimand[[estimand]])
		return(prov)
	}
	NULL
}

#' Whether a class offers information = "fisher": its Fisher hook is the expected information (or equals it
#' everywhere by theory) and nothing withholds it. Derived from the provenance, never declared.
#' @keywords internal
#' @noRd
edi_information_offers_fisher = function(class_names, estimand = NULL) {
	prov = edi_information_provenance(class_names, estimand)
	if (is.null(prov) || !is.na(prov$fisher_offer_withheld)) return(FALSE)
	prov$fisher %in% EDI_INFORMATION_FISHER_OFFER_KINDS ||
		(identical(prov$fisher, "equal_by_theory") && isTRUE(prov$equal_where %in% EDI_INFORMATION_FISHER_OFFER_EQUAL_WHERE))
}

#' The information source an explicit edi_wald() / edi_asymp() `information` value names ("fisher" or "observed"),
#' or NULL for "auto" / "adaptive" / "not_applicable" (the policy default applies).
#' @keywords internal
#' @noRd
edi_information_explicit_source = function(information) {
	if (length(information) != 1L || !is.character(information) || !(information %in% c("fisher", "observed"))) return(NULL)
	information
}

# Refs: DECISION-v1.1.0-TODO-313b
#' TRUE when edi_wald(information = ) asks for the Fisher hook and the class's Fisher
#' hook is the expected information (it differs from the observed one), so the Wald SE, CI and p-value come from
#' the Fisher hook at the MLE. On an equal-by-theory class the class's own (observed) SE is the same number.
#' @keywords internal
#' @noRd
edi_information_wald_uses_fisher_hook = function(class_names, information) {
	if (!isTRUE(edi_information_policy("wald_se")$user_choice)) return(FALSE)
	if (!identical(edi_information_explicit_source(information), "fisher")) return(FALSE)
	prov = edi_information_provenance(class_names)
	!is.null(prov) && prov$fisher %in% EDI_INFORMATION_FISHER_OFFER_KINDS
}

# Refs: DECISION-v1.1.0-TODO-313a
#' The note a result carries when the information source it used equals the other one by theory for the class
#' (both hooks "equal_by_theory" everywhere: canonical links, a beta block with sigma^2 plugged in), so the user
#' sees the choice did not matter; NULL otherwise.
#' @keywords internal
#' @noRd
edi_information_equality_note = function(class_names, source_used) {
	if (length(source_used) != 1L || !(source_used %in% c("fisher", "observed"))) return(NULL)
	prov = edi_information_provenance(class_names)
	if (is.null(prov) || !identical(prov$fisher, "equal_by_theory") || !identical(prov$observed, "equal_by_theory") ||
			!identical(prov$equal_where, "everywhere")) return(NULL)
	sprintf("%s (equal to the %s information by theory for this class)", source_used,
		if (identical(source_used, "fisher")) "observed" else "Fisher")
}

#' The information preferences (edi_asymp(information = ) values, 1.0.x spelling) a class offers, given
#' whether it offers the Fisher and the observed information.
#' @keywords internal
#' @noRd
edi_information_preferences = function(offers_fisher, offers_observed = TRUE) {
	keep = c(auto = TRUE, fisher = isTRUE(offers_fisher), observed = isTRUE(offers_observed))
	intersect(EDI_LIKELIHOOD_INFORMATION_PREFERENCES_ORDER, names(keep)[keep])
}
EDI_LIKELIHOOD_INFORMATION_PREFERENCES_ORDER = c("auto", "fisher", "observed")

#' The class-support `information` field of a class with likelihood tests, derived from its provenance.
#' @keywords internal
#' @noRd
edi_information_offered = function(class_name, estimand = NULL) {
	prov = edi_information_provenance(class_name, estimand)
	if (is.null(prov)) stop("no information provenance for ", class_name, call. = FALSE)
	edi_information_preferences(edi_information_offers_fisher(class_name, estimand), !identical(prov$observed, "none"))
}

#' The class-support `information_by_estimand` field: edi_information_offered() per estimand.
#' @keywords internal
#' @noRd
edi_information_offered_by_estimand = function(class_name, estimands) {
	out = lapply(estimands, function(e) edi_information_offered(class_name, e))
	names(out) = estimands
	out
}

#' The source "auto" resolves to (the class default), given what the class offers.
#' @keywords internal
#' @noRd
edi_information_class_default = function(offers_fisher, offers_observed) {
	offered = c(fisher = isTRUE(offers_fisher), observed = isTRUE(offers_observed), legacy = TRUE)
	EDI_INFORMATION_CLASS_DEFAULT_ORDER[offered[EDI_INFORMATION_CLASS_DEFAULT_ORDER]][1L]
}

#' The preference a procedure passes to get_information_matrix(): the policy's fixed matrix, or NULL for
#' "class_default" (the call's configured preference, "auto" resolving to the class default).
#' @keywords internal
#' @noRd
edi_information_source_for = function(procedure) {
	m = edi_information_policy(procedure)$matrix
	if (identical(m, "class_default")) NULL else m
}

# Robust (sandwich) standard errors, audited 2026-12-01 (v1.1.0-TODO-294,
# new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md; the per-class SE
# audit is in new_feature_plans/v1_1_0/studentized_randomization_test_weak_null.md, section 2c).
# Every concrete class has one entry. The fields are:
#
# robust_se_current: the SE the class reports for the treatment estimate today
#   (vocabulary EDI_ROBUST_SE_CURRENT_KINDS): "classical" (model-based: inverse Fisher
#   information or homoskedastic sigma^2 (X'X)^-1), "pooled" / "unpooled" (two-sample
#   variances), "HC0" / "HC2" (heteroskedasticity-consistent sandwich of that type),
#   "CR0" / "CR2" (cluster-robust: KK pairs or GEE clusters), "delta_HC0" / "delta_CR0" /
#   "delta_classical" (delta method on a working fit's sandwich or model covariance),
#   "m_estimator" (M-estimator sandwich), "nid" (quantreg Hendricks-Koenker sandwich),
#   "jackknife_max" (max of the model SE and a jackknife SE), "rank_based" (rank,
#   placement-value or null-variance SEs), "design_based" (variance over the design's
#   own assignment distribution), "combined" (an IVWC combination of per-part SEs),
#   "none" (no SE) and "user" (the user supplies the statistic).
# hc_types_supported: the HC types (EDI_HC_SE_TYPES) the class can report today: the one
#   hard-wired type, or (classes with a sandwich_fit, v1.1.0-TODO-294 TODO-2) every type
#   edi_wald(se = ) computes for it.
# hc_types_applicable: the HC types v1.1.0-TODO-294 will offer. All seven need a
#   hat-matrix diagonal for HC2-HC5, so: linear models (exact hat matrix) and GLMs
#   (weighted hat matrix) get all seven; likelihood or M-estimators without a hat matrix
#   get HC0 and HC1 only; classes whose units are correlated (KK pairs, GEE clusters)
#   get none, because a unit-level HC sandwich ignores the correlation: they get the
#   cluster analogues instead.
# cr_types_applicable: the cluster-robust types (EDI_CR_SE_TYPES) v1.1.0-TODO-294 will
#   offer: CR0-CR3 where a hat matrix exists, CR0-CR1 otherwise.
# hc_note: why the class does or does not support each type.
EDI_HC_SE_TYPES = c("HC0", "HC1", "HC2", "HC3", "HC4", "HC4m", "HC5")
# CR0a / CR0b and CR2a / CR2b (owner 2026-12-03, DECISION-v1.1.0-TODO-294a): CR0a has no
#   small-sample factor (= clubSandwich CR0), CR0b multiplies by G/(G - 1) (= sandwich::vcovCL's
#   default); CR2a is the whitened (I - H_gg)^(-1/2) form, CR2b clubSandwich's variance-weighted form.
#   "CR0" aliases CR0a and "CR2" aliases CR2b. For OLS the CR2 forms coincide.
EDI_CR_SE_TYPES = c("CR0", "CR0a", "CR0b", "CR1", "CR2", "CR2a", "CR2b", "CR3")
EDI_ROBUST_SE_CURRENT_KINDS = c(
	"classical", "pooled", "unpooled", "HC0", "HC2", "CR0", "CR2",
	"delta_HC0", "delta_CR0", "delta_classical", "m_estimator", "nid", "jackknife_max",
	"rank_based", "design_based", "combined", "none", "user"
)

# cr_types_supported (v1.1.0-TODO-294 TODO-2): the CR types (EDI_CR_SE_TYPES) the class can report
#   through edi_wald(se = ) today, the cluster analogue of hc_types_supported; offered on cluster
#   designs only (the Wald family's cluster_design predicate). Empty until the tier TODO ships them.
# sandwich_fit (v1.1.0-TODO-294 TODO-2): which Wald sandwich implementation reads the resolved
#   edi_wald(se = , df = ) for this class: "ols" (tier 1, an unweighted least-squares fit whose
#   private$wald_linear_parts() hands X, y and the treatment column to the C++ engine hc_meat_cpp());
#   "glm" (tier 2, TODO-4: private$wald_glm_parts() hands the fit's C++ sandwich_parts and the contrast,
#   the treatment coefficient or a G-computation delta-method gradient, to hc_meat_cpp());
#   "cluster" (tier 4, v1.1.0-TODO-294 TODO-6: private$wald_cluster_parts() hands the fit's C++ sandwich_parts, one
#   cluster id per score row where the rows are not the design's subjects, and the contrast to hc_meat_cpp(); CR
#   types only, no "classical");
#   NA while the class offers only its own SE ("class_default"). The class-support generator lists
#   "classical", hc_types_supported and cr_types_supported in wald_se_types only when this is set,
#   and derives wald_df_types from it (edi_unified_wald_registry_support()).
# wald_nuisance_supported (DECISION-v1.1.0-TODO-294f): TRUE when the class's fit estimates a nuisance
#   parameter separately from the coefficients and its sandwich_parts carry the full M-estimator pieces
#   (per-unit scores and bread over the coefficients and the nuisance), so edi_wald(nuisance = "estimated")
#   (HC0 / HC1 only) is offered; read live by the Wald family (edi_unified_wald_nuisance_values()).
#   InferenceCountNegBin (log theta) only, today.
# wald_quantile_options_supported (v1.1.0-TODO-294 plan TODO-12, DECISION-v1.1.0-TODO-294z): TRUE when the class's CR types
#   are the quantile-regression cluster sandwich of Parente & Santos Silva (2016), whose bread is a kernel density
#   estimate, so edi_wald(quantile_kernel = , quantile_bandwidth = ) are offered (Gaussian / Hall-Sheather by default,
#   "uniform" / "bofinger" by choice; CR types only); read live by the Wald family
#   (edi_unified_wald_quantile_option_values()). The four quantile-regression classes only.
# se_type_default / df_type_default (v1.1.0-TODO-294 TODO-10, DECISION-v1.1.0-TODO-294): what
#   edi_wald(se = "auto", df = "auto") resolves to on a design without clusters; cr_type_default /
#   cr_df_type_default: the same on a cluster design (clusters or KK pairs; NA = as on a unit design).
#   Read only by edi_unified_wald_auto_se(). A value that is not one of the class's wald_se_types (its
#   own robust_se_current before its tier ships) resolves to "class_default"; NA means no SE.
robust_se_props = function(current, supported = character(), applicable = character(),
		cr = character(), note, cr_supported = character(), sandwich_fit = NA_character_, nuisance_supported = FALSE,
		quantile_options_supported = FALSE) {
	list(
		robust_se_current = current,
		hc_types_supported = supported,
		hc_types_applicable = applicable,
		cr_types_applicable = cr,
		hc_note = note,
		cr_types_supported = cr_supported,
		sandwich_fit = sandwich_fit,
		wald_nuisance_supported = nuisance_supported,
		wald_quantile_options_supported = quantile_options_supported,
		# v1.1.0-TODO-294 TODO-10 rollout: until a class's tier ships, its default is its own SE (NA: no SE)
		se_type_default = if (identical(current, "none")) NA_character_ else current,
		df_type_default = if (identical(current, "none")) NA_character_ else "class_default",
		cr_type_default = NA_character_,
		cr_df_type_default = NA_character_
	)
}

#' The tier-3 classes of v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md TODO-5): HC0 / HC1 and CR0 / CR1
#' from per-unit likelihood (or M-estimator) scores, no hat matrix.
#' @keywords internal
#' @noRd
EDI_ROBUST_SE_TIER3_CLASSES = c("InferencePropBetaRegr", "InferencePropZeroOneInflatedBetaRegr",
	"InferenceCountHurdlePoisson", "InferenceCountHurdleNegBin", "InferenceCountZeroInflatedPoisson",
	"InferenceCountZeroInflatedNegBin", "InferenceOrdinalPropOddsRegr", "InferenceOrdinalPartialProportionalOddsRegr",
	"InferenceOrdinalAdjCatLogitRegr", "InferenceOrdinalContRatioRegr", "InferenceOrdinalCloglogRegr",
	"InferenceOrdinalCauchitRegr", "InferenceOrdinalOrderedProbitRegr", "InferenceOrdinalStereotypeLogitRegr",
	"InferenceOrdinalGCompMeanDiff", "InferenceContinRobustRegr", "InferenceSurvivalWeibullRegr",
	"InferenceSurvivalCoxPHRegr", "InferenceSurvivalStratCoxPHRegr", "InferenceSurvivalDepCensTransformRegr")

#' The tier-4 random-effects classes of v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md TODO-11): CR types
#' from the per-cluster scores of the marginal likelihood (the LMM: its GLS cluster sandwich, CR0-CR3).
#' @keywords internal
#' @noRd
EDI_ROBUST_SE_RANDOM_EFFECT_CLASSES = c("InferenceContinKKGLMM", "InferenceIncidKKCondLogitGLMMOneLik",
	"InferenceCountKKGLMM", "InferencePropKKGLMM", "InferenceOrdinalKKGLMM", "InferenceOrdinalKKCLMM",
	"InferenceOrdinalKKCLMMCloglog", "InferenceOrdinalKKCLMMCauchit", "InferenceOrdinalKKCLMMProbit",
	"InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik", "InferenceSurvivalGLMMWeibullFrailtyNormalOneLik")

EDI_INFERENCE_ROBUST_SE_PROPERTIES = local({
	all_hc = EDI_HC_SE_TYPES
	hc01 = c("HC0", "HC1")
	all_cr = EDI_CR_SE_TYPES
	cr01 = c("CR0", "CR0a", "CR0b", "CR1")
	# Tier 1: linear models, exact hat matrix.
	lin_note = "Linear model with an exact hat matrix: all seven HC types apply (HC2-HC5 use the leverage h_ii); CR0-CR3 on cluster designs."
	# Tier 2: GLMs, weighted hat matrix W^(1/2) X (X'WX)^-1 X'W^(1/2), as in sandwich::vcovHC.glm.
	glm_note = "GLM: all seven HC types apply, using working residuals and the leverage of the weighted hat matrix (as sandwich::vcovHC.glm); CR0-CR3 on cluster designs."
	# DECISION-v1.1.0-TODO-311f (a): on the non-canonical binomial links the class SE is the observed information
	# (DECISION-v1.1.0-TODO-311e / -311g) and "classical" stays summary(glm())'s expected information.
	glm_obs_note = "Its own SE (\"class_default\") inverts the observed information; \"classical\" is summary(glm())'s inverse expected information X'WX."
	# Tier 3: likelihood / M-estimators with no hat matrix.
	lik_note = "Likelihood model with no hat matrix: only HC0 (score sandwich) and HC1 (x n/(n-p)) apply; HC2-HC5 need a leverage h_ii, which this model does not define. CR0-CR1 on cluster designs."
	# Tier 4: correlated units.
	kk_note = "Units are correlated within KK pairs (or GEE clusters): a unit-level HC sandwich would ignore that correlation, so no HC type applies; the cluster-robust analogues do."
	ivwc_note = "Legacy IVWC class: its SE is an inverse-variance combination of per-part SEs, not a single fit's covariance, so no sandwich type applies. Follows its OneLik sibling; never public."
	none_note = function(why) paste("Not applicable:", why)
	# Corrected 2026-12-02: random-effects OneLik fits were first listed "not applicable". Each pair's (or
	# reservoir subject's) random effect is integrated out on its own (Laplace / adaptive quadrature), so
	# each cluster contributes its own score of the marginal likelihood; summing those per cluster with the
	# observed information as bread is a valid cluster sandwich (merDeriv + sandwich for lme4 fits).
	glmm_note = "Random-effects (GLMM / CLMM) OneLik fit: the model SE is model-based. A unit-level HC sandwich would ignore the random-effect clustering, so no HC type applies; the robust version is a cluster sandwich on the per-cluster (KK pair or reservoir subject) scores of the marginal likelihood, with the observed information as bread (as merDeriv::estfun.glmerMod + sandwich). No hat matrix, so CR0-CR1. The treatment coefficient is cluster-specific (conditional)."
	rank_why = "the SE is rank-based or derived from the test's null distribution, not from a regression fit with residuals."
	design_why = "the SE is design-based (computed over the design's own assignment distribution), not a model sandwich."
	closed_why = "closed-form two-by-two interval or SE; it already uses unpooled arm variances where it has an SE, and has no regression residuals."
	exact_why = "exact conditional test with no SE."
	quant_why = "quantile regression has its own SE family (quantreg 'nid' sandwich, 'ker', 'iid'); HC types are defined for least-squares-type residuals and do not apply."
	props = list(
		# ---- Tier 1 ----
		# v1.1.0-TODO-294 TODO-2 / TODO-3 (2026-12-06): the five tier-1 classes below take every HC and CR type
		# through edi_wald(se = , df = ) (sandwich_fit = "ols"); InferenceContinKKOLSOneLik does not yet.
		InferenceAllSimpleAverageDiff = robust_se_props("unpooled", all_hc, all_hc, all_cr,
			paste(lin_note, "OLS on the treatment indicator alone: the class's unpooled (Neyman) variance s_T^2/n_T + s_C^2/n_C is what HC2 gives there; HC0 is the same with n_k instead of n_k - 1."),
			cr_supported = all_cr, sandwich_fit = "ols"),
		InferenceAllSimpleMeanDiffPooledVar = robust_se_props("pooled", all_hc, all_hc, all_cr,
			paste(lin_note, "Its pooled variance is the classical OLS SE on the treatment indicator; HC2 would give the unpooled (Neyman) variance."),
			cr_supported = all_cr, sandwich_fit = "ols"),
		InferenceContinOLS = robust_se_props("classical", all_hc, all_hc, all_cr,
			paste(lin_note, "Reports the homoskedastic sigma^2 (X'X)^-1 SE today (CR2 only on cluster designs)."),
			cr_supported = all_cr, sandwich_fit = "ols"),
		InferenceContinLin = robust_se_props("HC2", all_hc, all_hc, all_cr,
			paste(lin_note, "HC2 is hard-wired today (CR2 on cluster designs)."),
			cr_supported = all_cr, sandwich_fit = "ols"),
		InferenceIncidRiskDiff = robust_se_props("HC0", all_hc, all_hc, all_cr,
			paste(lin_note, "Linear probability model; HC0 is hard-wired today."),
			cr_supported = all_cr, sandwich_fit = "ols"),
		InferenceContinKKOLSOneLik = robust_se_props("HC2", "HC2", all_hc, all_cr,
			paste(lin_note, "HC2 is hard-wired on its OLS parts today; on KK designs the pair parts are correlated, so the cluster types are the right ones there.")),
		# ---- Tier 2 ----
		# v1.1.0-TODO-294 TODO-4 (2026-12-06): the GLM and G-computation classes below take every HC and CR type through
		# edi_wald(se = , df = ) (sandwich_fit = "glm", private$wald_glm_parts()); InferenceCountNegBin with theta
		# held at its estimate by default (DECISION-v1.1.0-TODO-294f; edi_wald(nuisance = "estimated") gives the full
		# M-estimator form with HC0 / HC1, wald_nuisance_supported).
		InferenceIncidLogRegr = robust_se_props("classical", all_hc, all_hc, all_cr, glm_note, cr_supported = all_cr, sandwich_fit = "glm"),
		InferenceIncidProbitRegr = robust_se_props("classical", all_hc, all_hc, all_cr, paste(glm_note, glm_obs_note), cr_supported = all_cr, sandwich_fit = "glm"),
		InferenceIncidLogBinomial = robust_se_props("classical", all_hc, all_hc, all_cr,
			# v1.0.6-TODO-179
			paste(glm_note, glm_obs_note, "At a boundary MLE (some fitted p = 1) every Wald SE type is NA, as the class's own Wald."), cr_supported = all_cr, sandwich_fit = "glm"),
		InferenceIncidModifiedPoisson = robust_se_props("HC0", all_hc, all_hc, all_cr,
			paste(glm_note, "Zou's HC0 sandwich is its class-default SE; \"classical\" is the Poisson model-based SE."), cr_supported = all_cr, sandwich_fit = "glm"),
		InferenceIncidBinomialIdentityRiskDiff = robust_se_props("classical", all_hc, all_hc, all_cr,
			# DECISION-v1.1.0-TODO-294l
			paste(glm_note, glm_obs_note, "Identity-link binomial; its inverse-information SE equals the unpooled SE only without covariates. At a boundary MLE (some fitted p within 1e-6 of 0 or 1) every edi_wald(se = <\"classical\", HC, CR>) value is NA; its own Wald (\"class_default\") keeps its boundary warning."), cr_supported = all_cr, sandwich_fit = "glm"),
		InferenceCountPoisson = robust_se_props("classical", all_hc, all_hc, all_cr, glm_note, cr_supported = all_cr, sandwich_fit = "glm"),
		InferenceCountQuasiPoisson = robust_se_props("classical", all_hc, all_hc, all_cr,
			paste(glm_note, "Reports phi (X'WX)^-1 by default (\"classical\"), which corrects overdispersion but not heteroskedasticity of unknown form; the dispersion cancels in the HC / CR types."), cr_supported = all_cr, sandwich_fit = "glm"),
		InferenceCountRobustPoisson = robust_se_props("HC0", all_hc, all_hc, all_cr,
			paste(glm_note, "HC0 is its class-default SE; at small n with heavy tails HC0 runs slightly liberal (studentized plan, section 2c), where HC2/HC3 help. \"classical\" is the Poisson model-based SE."), cr_supported = all_cr, sandwich_fit = "glm"),
		InferenceCountNegBin = robust_se_props("classical", all_hc, all_hc, all_cr,
			# DECISION-v1.1.0-TODO-294f
			paste(glm_note, "theta is held at its estimate (the sandwich-package convention); \"classical\" is the class's own SE from the inverse observed information in (beta, log theta). edi_wald(nuisance = \"estimated\") gives the full M-estimator sandwich in (beta, log theta) with HC0 / HC1 (HC1 counts log theta in k)."),
			cr_supported = all_cr, sandwich_fit = "glm", nuisance_supported = TRUE),
		InferencePropFractionalLogit = robust_se_props("classical", all_hc, all_hc, all_cr,
			paste(glm_note, "Quasi-binomial GLM; reports the Bernoulli inverse information x phi by default (\"classical\"); the HC / CR types are the usual QMLE sandwich."), cr_supported = all_cr, sandwich_fit = "glm"),
		InferenceIncidGCompRiskDiff = robust_se_props("delta_HC0", all_hc, all_hc, all_cr,
			paste(glm_note, "Delta method on the logistic working fit's HC0 covariance by default; every HC / CR type (and \"classical\", the model-based covariance) propagates through the same delta method."), cr_supported = all_cr, sandwich_fit = "glm"),
		InferenceIncidGCompRiskRatio = robust_se_props("delta_HC0", all_hc, all_hc, all_cr,
			paste(glm_note, "Delta method on the logistic working fit's HC0 covariance by default, on the log scale; every HC / CR type (and \"classical\") propagates the same way."), cr_supported = all_cr, sandwich_fit = "glm"),
		InferencePropGCompMeanDiff = robust_se_props("delta_HC0", all_hc, all_hc, all_cr,
			paste(glm_note, "Delta method on the working fit's HC0 covariance by default, with model-based fallbacks (variance_fallback_methods); every HC / CR type (and \"classical\", the dispersion-1 model-based covariance) propagates through the same delta method, without the fallbacks."), cr_supported = all_cr, sandwich_fit = "glm"),
		# ---- Tier 3 ----
		InferencePropBetaRegr = robust_se_props("classical", hc01, hc01, cr01,
			paste(lik_note, "Beta regression with a precision parameter: no standard hat matrix for the sandwich ladder.")),
		InferencePropZeroOneInflatedBetaRegr = robust_se_props("classical", hc01, hc01, cr01, lik_note),
		InferenceCountHurdlePoisson = robust_se_props("HC0", hc01, hc01, cr01,
			paste(lik_note, "Its own SE (\"class_default\") is a count-block HC0 sandwich with a model-based fallback; edi_wald(se = \"HC0\") is the full-parameter score sandwich (count and zero parts).")),
		InferenceCountZeroInflatedPoisson = robust_se_props("HC0", hc01, hc01, cr01,
			paste(lik_note, "Its own SE (\"class_default\") is an HC0 sandwich with a model-based fallback; edi_wald(se = \"HC0\") is the full-parameter score sandwich from the C++ per-unit scores.")),
		InferenceCountHurdleNegBin = robust_se_props("classical", hc01, hc01, cr01, lik_note),
		InferenceCountZeroInflatedNegBin = robust_se_props("classical", hc01, hc01, cr01,
			paste(lik_note, "The HC / CR types use the full negative-binomial zero-inflated per-unit scores (the former sandwich handled only Poisson scores and silently fell back to the model covariance). On a zero-part separation ridge or a singular information there is no sandwich: an explicit HC / CR type is NA with the reason and \"auto\" keeps the model-based SE.")),
		InferenceOrdinalPropOddsRegr = robust_se_props("classical", hc01, hc01, cr01, lik_note),
		InferenceOrdinalPartialProportionalOddsRegr = robust_se_props("classical", hc01, hc01, cr01, lik_note),
		InferenceOrdinalAdjCatLogitRegr = robust_se_props("classical", hc01, hc01, cr01, lik_note),
		InferenceOrdinalContRatioRegr = robust_se_props("classical", hc01, hc01, cr01, lik_note),
		InferenceOrdinalCloglogRegr = robust_se_props("classical", hc01, hc01, cr01, lik_note),
		InferenceOrdinalCauchitRegr = robust_se_props("classical", hc01, hc01, cr01, lik_note),
		InferenceOrdinalOrderedProbitRegr = robust_se_props("classical", hc01, hc01, cr01, lik_note),
		InferenceOrdinalStereotypeLogitRegr = robust_se_props("classical", hc01, hc01, cr01,
			paste(lik_note, "Near beta_T = 0 the score parameters are not identified, so any sandwich there is unreliable.")),
		InferenceOrdinalGCompMeanDiff = robust_se_props("delta_classical", hc01, hc01, cr01,
			paste(lik_note, "Delta method on the proportional-odds working fit: its own SE uses the model covariance (= \"classical\"); HC0 / HC1 / CR0 / CR1 replace that covariance by the score sandwich of the same fit.")),
		InferenceContinRobustRegr = robust_se_props("m_estimator", hc01, hc01, cr01,
			"M-estimator: its own SE is already a sandwich with the psi-function weights; edi_wald(se = \"HC0\") is the score sandwich (scale held at its estimate) with the signed-psi' bread, HC1 adds n/(n-p); CR0-CR1 on cluster designs. No \"classical\": the M-estimator bread is not a variance. HC2-HC5 need a leverage for the weighted fit, which robust regression does not standardly define."),
		InferenceSurvivalWeibullRegr = robust_se_props("classical", hc01, hc01, cr01,
			paste(lik_note, "Censored-data likelihood: the score sandwich is HC0; no hat matrix.")),
		InferenceSurvivalCoxPHRegr = robust_se_props("classical", hc01, hc01, cr01,
			paste(lik_note, "Partial likelihood: HC0 is the Lin-Wei (1989) robust variance (= survival::coxph(robust = TRUE)); no hat matrix. Not for the interval-censored (icenReg-type) fit, which keeps its own SE.")),
		InferenceSurvivalStratCoxPHRegr = robust_se_props("classical", hc01, hc01, cr01,
			paste(lik_note, "Stratified partial likelihood: HC0 is the Lin-Wei robust variance.")),
		# ---- Tier 4: correlated units, cluster types only ----
		# v1.1.0-TODO-294 TODO-6 (2026-12-16): the tier-4 classes below (and the three settled ones further down) take
		# their CR types through edi_wald(se = , df = ) (sandwich_fit = "cluster", private$wald_cluster_parts(), the
		# C++ engine hc_meat_cpp()); CR0-CR3 where the fit has a weighted hat matrix (the H_gg blocks), else CR0-CR1.
		# No "classical" and no HC type on these classes.
		InferenceIncidKKGEE = robust_se_props("CR0", character(), character(), all_cr,
			paste(kk_note, "GEE robust (CR0) by default; CR2a / CR3 are the Kauermann-Carroll and Mancl-DeRouen small-sample versions (whitened by the exchangeable working covariance), CR2b clubSandwich's form with that working covariance as Theta (= clubSandwich::vcovCR on geepack::geeglm)."),
			cr_supported = all_cr, sandwich_fit = "cluster"),
		InferencePropKKGEE = robust_se_props("CR0", character(), character(), all_cr,
			paste(kk_note, "GEE robust (CR0) by default; CR2a / CR2b / CR3 as for InferenceIncidKKGEE."),
			cr_supported = all_cr, sandwich_fit = "cluster"),
		InferenceCountPoissonKKGEE = robust_se_props("CR0", character(), character(), all_cr,
			paste(kk_note, "Its own Wald uses a delete-one-pair jackknife SE (its GEE fit's CR0 is computed but not used there); every CR type of the GEE fit is offered per call (CR2a / CR2b / CR3 as for InferenceIncidKKGEE). Its default is its own Wald."),
			cr_supported = all_cr, sandwich_fit = "cluster"),
		InferenceOrdinalKKGEE = robust_se_props("CR0", character(), character(), cr01,
			paste(kk_note, "native C++ local-odds-ratio GEE robust variance (CR0) by default; ordinal GEE has no hat matrix, so CR0-CR1 only."),
			cr_supported = cr01, sandwich_fit = "cluster"),
		InferenceIncidKKModifiedPoisson = robust_se_props("CR0", character(), character(), all_cr,
			paste(kk_note, "Pair-cluster sandwich (CR0) of the Poisson working fit by default; its weighted hat matrix gives CR2 / CR3."),
			cr_supported = all_cr, sandwich_fit = "cluster"),
		InferenceIncidKKGCompRiskDiff = robust_se_props("delta_CR0", character(), character(), all_cr,
			paste(kk_note, "Delta method on the logistic working fit's pair-cluster sandwich (CR0) by default; every CR type propagates through the same delta method."),
			cr_supported = all_cr, sandwich_fit = "cluster"),
		InferenceIncidKKGCompRiskRatio = robust_se_props("delta_CR0", character(), character(), all_cr,
			paste(kk_note, "Delta method on the logistic working fit's pair-cluster sandwich (CR0) by default, on the log scale; every CR type propagates the same way."),
			cr_supported = all_cr, sandwich_fit = "cluster"),
		# Settled 2026-12-16 (v1.1.0-TODO-294 TODO-6, the TODO-1 open point): the combined fit is a logistic regression
		# on independent rows (one difference row per discordant pair, one row per reservoir subject), so CR0-CR3.
		InferenceIncidKKCondLogitOneLik = robust_se_props("classical", character(), character(), all_cr,
			paste(kk_note, "Conditional logit combined with the reservoir logistic: the fit is a logistic regression on independent rows (one within-pair difference row per discordant pair, one row per reservoir subject), so each row is its own cluster and the weighted hat matrix gives 1 x 1 H_gg blocks: CR0-CR3 (CR2 / CR3 = HC2 / HC3 on the rows)."),
			cr_supported = all_cr, sandwich_fit = "cluster"),
		InferenceCountKKCondPoissonOneLik = robust_se_props("jackknife_max", character(), character(), cr01,
			paste(kk_note, "Reports max(model SE, one-step pair-jackknife SE) by default; the CR types are the per-unit score sandwich of its conditional-Poisson + reservoir-Poisson likelihood (one cluster per pair or reservoir subject in the likelihood); no hat matrix, so CR0-CR1."),
			cr_supported = cr01, sandwich_fit = "cluster"),
		InferenceCountKKHurdlePoissonOneLik = robust_se_props("jackknife_max", character(), character(), cr01,
			paste(kk_note, "Reports max(model SE, one-step pair-jackknife SE) by default; the CR types are the per-unit score sandwich of its zero-truncated Poisson GLMM + reservoir Poisson likelihood (log sigma held at its estimate when the information is not positive definite); no hat matrix, so CR0-CR1."),
			cr_supported = cr01, sandwich_fit = "cluster"),
		InferenceContinKKRobustRegrOneLik = robust_se_props("m_estimator", character(), character(), cr01,
			paste(kk_note, "M-estimator sandwich by default; the CR types cluster the stacked rows (one per pair difference, one per reservoir subject), with the signed-psi' bread. No hat matrix, so CR0-CR1."),
			cr_supported = cr01, sandwich_fit = "cluster"),
		# Corrected 2026-12-16 (TODO-6): its own SE has been the pair-cluster score sandwich (CR0a) all along.
		InferenceSurvivalKKWeibullMarginal = robust_se_props("CR0", character(), character(), cr01,
			paste(kk_note, "Marginal Weibull over pairs: its own SE is the pair-cluster score sandwich CR0 (the survreg(cluster = ) convention, no G/(G - 1)); CR1 adds the small-sample factor. No hat matrix, so CR0-CR1."),
			cr_supported = cr01, sandwich_fit = "cluster"),
		# v1.2.0-TODO-281.
		InferenceSurvivalKKRankRegrOneLik = robust_se_props("CR0", character(), character(), cr01,
			paste(kk_note, "Induced-smoothed Gehan rank regression: the SE today is already the pair-cluster CR0 sandwich A^{-1} B A^{-1} (B sums the U-statistic influence contributions per pair, reservoir subjects as singleton clusters, no G/(G-1) factor). An estimating equation with no hat matrix, so CR0-CR1.")),
		# Settled 2026-12-03 (v1.1.0-TODO-294 TODO-1). The stacked strata are pair x cut, and clogit_helper()
		# keeps only discordant 2-row strata, so each KK pair yields at most one row (only when its two
		# outcomes are adjacent) and reservoir singletons yield none. The fit is a no-intercept logistic
		# regression on independent per-pair difference rows: verified live, its SE equals glm() on those rows.
		InferenceOrdinalKKCondAdjCatLogitRegr = robust_se_props("classical", character(), character(), all_cr,
			paste(kk_note, "Conditional adjacent-category logit: the pair x cut strata keep only discordant pairs, so each KK pair contributes at most one difference row (when its outcomes are adjacent) and the fit is a no-intercept logistic regression on independent pair rows. The model SE is the valid conditional-likelihood SE (not a stacked-row SE that ignores correlation). The robust version clusters by pair; with one row per pair the weighted hat matrix of the difference-row logistic gives 1 x 1 H_gg blocks, so CR0-CR3 apply (CR2/CR3 = HC2/HC3 on the pair rows). No subject-level HC type: a subject's contribution cannot be separated from its partner's."),
			cr_supported = all_cr, sandwich_fit = "cluster"),
		# Settled 2026-12-03 (v1.1.0-TODO-294 TODO-1): the next three entries.
		InferenceSurvivalKKLWACoxPHOneLik = robust_se_props("CR0", character(), character(), cr01,
			paste(kk_note, "Lee-Wei-Amato marginal Cox: the SE today is already the pair-cluster CR0 sandwich (compute_robust_vcov() in fast_coxph_regression.cpp: Breslow score residuals summed per pair, reservoir subjects as singleton clusters, no G/(G-1) factor), equal to survival::coxph(cluster = pair, ties = 'breslow'). No hat matrix, so CR0-CR1."),
			cr_supported = cr01, sandwich_fit = "cluster"),
		# Corrected 2026-12-16 (TODO-6): fast_stratified_coxph_regression_cpp() takes `cluster` since plan TODO-20.
		InferenceSurvivalKKStratCoxPHOneLik = robust_se_props("classical", character(), character(), cr01,
			paste(kk_note, "Pair-stratified Cox (pairs as strata, all reservoir subjects in one stratum): its own SE is the model-based inverse information, equal to survival::coxph(strata(pair))'s naive SE. The CR types are the cluster score sandwich of the stratified Breslow score residuals with cluster = pair and each reservoir subject its own cluster, as survival::coxph(... + strata(pair), cluster = id) (fast_stratified_coxph_regression_cpp() / get_coxph_score_residuals_cpp() take strata and clusters). No hat matrix, so CR0-CR1."),
			cr_supported = cr01, sandwich_fit = "cluster"),
		InferenceSurvivalDepCensTransformRegr = robust_se_props("classical", hc01, hc01, cr01,
			"Fully parametric joint likelihood of log event and log censoring times (bivariate normal, dependence rho = tanh(atanh_rho)) with independent per-subject terms, all parameters estimated jointly: an M-estimator, so the HC0 score sandwich over all parameters (rho included) is valid and HC1 scales it by n/(n-p). The SE today is the model-based inverse observed information. No hat matrix, so HC2-HC5 are refused; CR0-CR1 on cluster designs. When atanh_rho sits at its +/-3 clamp the observed information can be singular (14 of 150 simulated fits at n = 150) and the sandwich must then return NA with a classed reason."),
		# ---- Random-effects OneLik fits: cluster sandwich on marginal-likelihood scores (tier 4) ----
		# v1.1.0-TODO-294 plan TODO-11 (2026-12-16): CR types through edi_wald(se = , df = ) (sandwich_fit = "cluster",
		# private$wald_cluster_parts(): the plan TODO-22 *_cluster_sandwich_parts_cpp() exports, one score row per cluster
		# of the marginal likelihood, bread = inverse observed information over every parameter; the variance component is
		# held at its estimate at its boundary, DECISION-v1.1.0-TODO-294am pending). The LMM uses its GLS pieces (variance
		# components held at their estimates, as clubSandwich::vcovCR on lmer), so CR0-CR3 there.
		InferenceContinKKGLMM = robust_se_props("classical", character(), character(), all_cr,
			paste(glmm_note, "Exception: the linear mixed model has a GLS hat matrix, so CR2-CR3 also apply; every CR type is the GLS cluster sandwich with both variance components held at their estimates (= clubSandwich::vcovCR on lme4::lmer(REML = FALSE)), CR2 in clubSandwich's form (CR2b) with the fitted exchangeable covariance as working model."),
			cr_supported = all_cr, sandwich_fit = "cluster"),
		InferenceIncidKKCondLogitGLMMOneLik = robust_se_props("classical", character(), character(), all_cr,
			paste(kk_note, "Despite its name the fit has no random effect (since v1.0.5): the discordant-pair conditional logit plus the reservoir logistic is a logistic regression on independent rows (one within-pair difference row per discordant pair, one row per reservoir subject), the likelihood of InferenceIncidKKCondLogitOneLik, so each row is its own cluster and the weighted hat matrix gives 1 x 1 H_gg blocks: CR0-CR3 (CR2 / CR3 = HC2 / HC3 on the rows)."),
			cr_supported = all_cr, sandwich_fit = "cluster"),
		InferenceCountKKGLMM = robust_se_props("jackknife_max", character(), character(), cr01,
			paste(glmm_note, "Reports max(model SE, one-step delete-one-matched-set jackknife SE) by default, on KK designs too; CR0 / CR1 per call."),
			cr_supported = cr01, sandwich_fit = "cluster"),
		InferencePropKKGLMM = robust_se_props("classical", character(), character(), cr01,
			paste(glmm_note, "Clusters: each discordant pair (a conditional-logit row) and each random-intercept group of the concordant / reservoir rows."),
			cr_supported = cr01, sandwich_fit = "cluster"),
		InferenceOrdinalKKGLMM = robust_se_props("classical", character(), character(), cr01, glmm_note, cr_supported = cr01, sandwich_fit = "cluster"),
		InferenceOrdinalKKCLMM = robust_se_props("classical", character(), character(), cr01, glmm_note, cr_supported = cr01, sandwich_fit = "cluster"),
		InferenceOrdinalKKCLMMCloglog = robust_se_props("classical", character(), character(), cr01, glmm_note, cr_supported = cr01, sandwich_fit = "cluster"),
		InferenceOrdinalKKCLMMCauchit = robust_se_props("classical", character(), character(), cr01, glmm_note, cr_supported = cr01, sandwich_fit = "cluster"),
		InferenceOrdinalKKCLMMProbit = robust_se_props("classical", character(), character(), cr01, glmm_note, cr_supported = cr01, sandwich_fit = "cluster"),
		InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik = robust_se_props("classical", character(), character(), cr01,
			paste(glmm_note, "Frailty is the random effect (log-gamma frailty as the Clayton-copula Weibull AFT; clusters are the pairs and the reservoir subjects, log theta held at its estimate at log theta <= -5 or at its clamp 6); the censored-data score sandwich is the standard frailty robust SE."),
			cr_supported = cr01, sandwich_fit = "cluster"),
		InferenceSurvivalGLMMWeibullFrailtyNormalOneLik = robust_se_props("classical", character(), character(), cr01,
			paste(glmm_note, "Frailty is the random effect; the censored-data score sandwich is the standard frailty robust SE."),
			cr_supported = cr01, sandwich_fit = "cluster"),
		# ---- Quantile regression: own SE axis; cluster version exists (Parente & Santos Silva 2016) ----
		# v1.1.0-TODO-294 plan TODO-12 (2026-12-16): the CR types are the Parente & Santos Silva cluster sandwich
		# (subgradient scores summed per cluster, Powell kernel-density bread; quantile_regr_sandwich_parts_cpp() and
		# hc_meat_cpp()) through edi_wald(se = , df = , quantile_kernel = , quantile_bandwidth = ); the HC axis stays the
		# class's own (nid, falling back to iid), so no HC type and no "classical".
		InferenceContinQuantileRegr = robust_se_props("nid", character(), character(), cr01,
			paste(quant_why, "On cluster designs (clusters or KK pairs) the cluster-robust quantile sandwich of Parente & Santos Silva (2016) applies: subgradient scores summed per cluster with the kernel-density bread (Gaussian kernel and Hall-Sheather bandwidth by default, as quantreg's se = 'ker'; the uniform kernel of Stata's qreg2 and the Bofinger bandwidth by choice), CR0 without and CR1 with the small-sample factor."),
			cr_supported = cr01, sandwich_fit = "cluster", quantile_options_supported = TRUE),
		InferencePropQuantileRegr = robust_se_props("nid", character(), character(), cr01,
			paste(quant_why, "On cluster designs (clusters or KK pairs) the cluster-robust quantile sandwich of Parente & Santos Silva (2016) applies to the logit-scale fit: subgradient scores summed per cluster with the kernel-density bread (Gaussian kernel and Hall-Sheather bandwidth by default, as quantreg's se = 'ker'; the uniform kernel of Stata's qreg2 and the Bofinger bandwidth by choice), CR0 without and CR1 with the small-sample factor."),
			cr_supported = cr01, sandwich_fit = "cluster", quantile_options_supported = TRUE),
		InferenceContinKKQuantileRegrOneLik = robust_se_props("nid", character(), character(), cr01,
			paste(quant_why, "The 'nid' SE ignores the KK pairing; the CR types are the Parente & Santos Silva (2016) cluster sandwich of the stacked fit (each pair-difference row and each reservoir row its own cluster; Gaussian kernel and Hall-Sheather bandwidth by default, the uniform kernel and the Bofinger bandwidth by choice). Hagemann's (2017) wild gradient bootstrap is the small-G alternative, not offered yet."),
			cr_supported = cr01, sandwich_fit = "cluster", quantile_options_supported = TRUE),
		InferencePropKKQuantileRegrOneLik = robust_se_props("nid", character(), character(), cr01,
			paste(quant_why, "The 'nid' SE ignores the KK pairing; the CR types are the Parente & Santos Silva (2016) cluster sandwich of the stacked logit-scale fit (each pair-difference row and each reservoir row its own cluster; Gaussian kernel and Hall-Sheather bandwidth by default, the uniform kernel and the Bofinger bandwidth by choice). Hagemann's (2017) wild gradient bootstrap is the small-G alternative, not offered yet."),
			cr_supported = cr01, sandwich_fit = "cluster", quantile_options_supported = TRUE),
		# ---- Not applicable ----
		InferenceAllSimpleWilcox = robust_se_props("rank_based", character(), character(), character(), none_note(rank_why)),
		InferenceOrdinalRidit = robust_se_props("rank_based", character(), character(), character(),
			none_note(paste(rank_why, "Its DeLong placement-value SE is already unpooled."))),
		InferenceOrdinalJonckheereTerpstraTest = robust_se_props("rank_based", character(), character(), character(), none_note(rank_why)),
		InferenceOrdinalPairedSignTest = robust_se_props("rank_based", character(), character(), character(), none_note(rank_why)),
		InferenceSurvivalLogRank = robust_se_props("rank_based", character(), character(), character(), none_note(rank_why)),
		InferenceSurvivalGehanWilcox = robust_se_props("rank_based", character(), character(), character(), none_note(rank_why)),
		InferenceSurvivalKMDiff = robust_se_props("rank_based", character(), character(), character(),
			none_note("Kaplan-Meier median difference; its SE comes from the KM variance (Greenwood), not a regression fit.")),
		InferenceSurvivalRestrictedMeanDiff = robust_se_props("rank_based", character(), character(), character(),
			none_note("RMST difference; its SE comes from the KM-based (Greenwood-type) variance of the area under the curve, not a regression fit.")),
		InferenceIncidCMH = robust_se_props("design_based", character(), character(), character(), none_note(design_why)),
		InferenceIncidExtendedRobins = robust_se_props("design_based", character(), character(), character(), none_note(design_why)),
		InferenceBaiAdjustedTKK14 = robust_se_props("design_based", character(), character(), character(),
			none_note("Bai-Romano-Shaikh adjusted variance for matched pairs, already robust to heterogeneity by construction; not a regression sandwich.")),
		InferenceBaiAdjustedTKK21 = robust_se_props("design_based", character(), character(), character(),
			none_note("Bai-Romano-Shaikh adjusted variance for matched pairs, already robust to heterogeneity by construction; not a regression sandwich.")),
		InferenceIncidWald = robust_se_props("unpooled", character(), character(), character(), none_note(closed_why)),
		InferenceIncidMiettinenNurminenRiskDiff = robust_se_props("unpooled", character(), character(), character(), none_note(closed_why)),
		InferenceIncidNewcombeRiskDiff = robust_se_props("none", character(), character(), character(),
			none_note("closed-form Wilson hybrid interval with no SE at all (get_standard_error() errors); an unpooled SE would have to be added for Wald-type use.")),
		InferenceIncidKKNewcombeRiskDiff = robust_se_props("none", character(), character(), character(),
			# studentized_randomization_test_weak_null.md TODO-7f
			none_note(paste(closed_why, "No sandwich type applies, but a pair-aware SE exists outside the HC/CR family: the paired risk-difference variance from the discordant-pair counts (Newcombe 1998 paired method; Tango 1998)."))),
		InferenceIncidExactBinomial = robust_se_props("none", character(), character(), character(), none_note(exact_why)),
		InferenceIncidExactFisher = robust_se_props("none", character(), character(), character(), none_note(exact_why)),
		InferenceIncidExactZhang = robust_se_props("none", character(), character(), character(), none_note(exact_why)),
		InferenceRandCustom = robust_se_props("user", character(), character(), character(),
			none_note("the user supplies the statistic (and any SE).")),
		InferenceCustomAsymp = robust_se_props("user", character(), character(), character(),
			none_note("internal custom-statistic class; the user supplies the statistic.")),
		InferenceCustomBoot = robust_se_props("user", character(), character(), character(),
			none_note("internal custom-statistic class; the user supplies the statistic.")),
		InferenceCustomRand = robust_se_props("user", character(), character(), character(),
			none_note("internal custom-statistic class; the user supplies the statistic."))
	)
	ivwc = c(
		"InferenceAllKKMeanDiffIVWC", "InferenceAllKKWilcoxIVWC", "InferenceContinKKOLSIVWC",
		"InferenceContinKKQuantileRegrIVWC", "InferenceContinKKRobustRegrIVWC",
		"InferenceCountKKHurdlePoissonIVWC", "InferenceIncidKKCondLogitGLMMIVWC",
		"InferenceIncidKKCondLogitIVWC", "InferencePropKKQuantileRegrIVWC",
		"InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC", "InferenceSurvivalGLMMWeibullFrailtyNormalIVWC",
		"InferenceSurvivalKKLWACoxPHIVWC", "InferenceSurvivalKKRankRegrIVWC", "InferenceSurvivalKKStratCoxPHIVWC"
	)
	for (nm in ivwc) props[[nm]] = robust_se_props("combined", character(), character(), character(), ivwc_note)
	# v1.1.0-TODO-294 TODO-5 (2026-12-16): the tier-3 likelihood / M-estimator classes take HC0 / HC1 and, on cluster
	# designs, CR0a / CR0b / CR1 through edi_wald(se = , df = ) (private$wald_likelihood_parts(): the fit's C++ per-unit
	# scores over every estimated parameter and its inverse observed information; robust regression's M-estimator
	# bread, sandwich_fit "m_estimator", which offers no "classical"). No hat matrix, so no HC2-HC5 / CR2 / CR3.
	for (nm in EDI_ROBUST_SE_TIER3_CLASSES) {
		props[[nm]]$hc_types_supported = hc01
		props[[nm]]$cr_types_supported = cr01
		props[[nm]]$sandwich_fit = if (identical(nm, "InferenceContinRobustRegr")) "m_estimator" else "likelihood"
	}
	# v1.1.0-TODO-294 TODO-10 (2026-12-12): the ruled default SE (DECISION-v1.1.0-TODO-294, -294d, -295) for the
	# tiers that have shipped their types. Tier 1 (least squares): HC2 with the Bell-McCaffrey df; tier 2 (GLM and
	# G-computation): HC2 on the weighted hat matrix with the normal reference; on cluster designs (clusters or KK
	# pairs) both tiers: CR2 (= CR2b; CR2a is the same on least squares) with the Bell-McCaffrey df. The ruled
	# exception InferenceAllSimpleMeanDiffPooledVar keeps its pooled SE ("classical", t(n - p)) everywhere
	# (DECISION-v1.1.0-TODO-295). Every other class keeps its own SE until its tier ships (robust_se_props()).
	for (nm in names(props)) {
		fit = props[[nm]]$sandwich_fit
		# tiers 1-2 only; the tier-4 cluster classes (sandwich_fit "cluster") get their defaults below
		if (is.na(fit) || !(fit %in% c("ols", "glm"))) next
		props[[nm]]$se_type_default = "HC2"
		props[[nm]]$df_type_default = if (identical(fit, "ols")) "bell_mccaffrey" else "normal"
		props[[nm]]$cr_type_default = "CR2b"
		props[[nm]]$cr_df_type_default = "bell_mccaffrey"
	}
	# v1.1.0-TODO-294 TODO-6 / TODO-10 (tier-4 flip, 2026-12-16): on KK pairs (and clusters) the tier-4 cluster classes
	# default to CR2 (= CR2b) with the Bell-McCaffrey df where they can form the H_gg blocks, else CR1 with t(G - 1)
	# (DECISION-v1.1.0-TODO-294); on a design without clusters they keep their own SE (se_type_default stays their
	# robust_se_current, which edi_unified_wald_auto_se() resolves to "class_default"). InferenceCountPoissonKKGEE keeps
	# its own Wald while DECISION-v1.1.0-TODO-334 is pending. The quantile-regression classes (plan TODO-12, 2026-12-16)
	# join the CR1 + t(G - 1) group (Parente & Santos Silva's sandwich has no hat matrix); on a design without clusters
	# they keep their own "nid" SE. The random-effects classes (plan TODO-11, step B, 2026-12-16) follow the same rule:
	# CR2b + Bell-McCaffrey for the Gaussian LMM (GLS H_gg blocks) and the reservoir-logit InferenceIncidKKCondLogitGLMMOneLik,
	# CR1 + t(G - 1) for the GLMM / CLMM / frailty fits. Exception (DECISION-v1.1.0-TODO-294ak, owner 2026-12-24):
	# InferenceCountKKGLMM keeps its own SE, max(model SE, one-step pair jackknife SE) with the normal reference; its CR1
	# intervals missed the true effect in 37 of 268 fits at random-effect SD 2, that SE in 11.
	for (nm in names(props)) {
		if (!identical(props[[nm]]$sandwich_fit, "cluster") || nm %in% c("InferenceCountPoissonKKGEE", "InferenceCountKKGLMM")) next
		cr2 = "CR2b" %in% props[[nm]]$cr_types_supported
		props[[nm]]$cr_type_default = if (cr2) "CR2b" else "CR1"
		props[[nm]]$cr_df_type_default = if (cr2) "bell_mccaffrey" else "clusters"
	}
	# v1.1.0-TODO-294 TODO-5 / TODO-10 (tier-3 flip, 2026-12-16): the tier-3 likelihood / M-estimator classes default to
	# HC1 with the normal reference, and on cluster / KK-pair designs to CR1 with t(G - 1) (DECISION-v1.1.0-TODO-294:
	# tier 3 = HC1, clusters without H_gg blocks = CR1). This includes the classes whose own SE is already a sandwich
	# (hurdle Poisson / ZIP count-block HC0, robust regression's M-estimator SE; DECISION-v1.1.0-TODO-294an pending). A
	# fit with no sandwich (private$wald_sandwich_default_unavailable()) keeps its own SE (edi_unified_wald_auto_se()).
	for (nm in names(props)) {
		if (!isTRUE(props[[nm]]$sandwich_fit %in% c("likelihood", "m_estimator"))) next
		props[[nm]][c("se_type_default", "df_type_default", "cr_type_default", "cr_df_type_default")] = list("HC1", "normal", "CR1", "clusters")
	}
	# DECISION-v1.1.0-TODO-294t (c): InferenceAllSimpleAverageDiff keeps its own Welch interval on a design without
	# clusters (its unpooled SE is HC2 already; "unpooled" is not a wald_se_types value, so "auto" resolves to
	# "class_default") and takes CR2 with the Bell-McCaffrey df on cluster / KK-pair designs.
	props$InferenceAllSimpleAverageDiff[c("se_type_default", "df_type_default")] = list("unpooled", "class_default")
	# On a cluster design it keeps its own Wald ("pooled" is not a wald_se_types value, so "auto" resolves to
	# "class_default"): the same pooled numbers, with the class's cluster-independence warning.
	props$InferenceAllSimpleMeanDiffPooledVar[c("se_type_default", "df_type_default", "cr_type_default", "cr_df_type_default")] =
		list("classical", "residual", "pooled", "class_default")
	props
})

infer_inference_robust_se_properties = function(name) {
	EDI_INFERENCE_ROBUST_SE_PROPERTIES[[name]] %||% list(
		robust_se_current = NA_character_,
		hc_types_supported = NA_character_,
		hc_types_applicable = NA_character_,
		cr_types_applicable = NA_character_,
		hc_note = NA_character_,
		cr_types_supported = NA_character_,
		sandwich_fit = NA_character_,
		wald_nuisance_supported = FALSE,
		wald_quantile_options_supported = FALSE,
		se_type_default = NA_character_,
		df_type_default = NA_character_,
		cr_type_default = NA_character_,
		cr_df_type_default = NA_character_
	)
}

validate_likelihood_parameter_layout = function(layout, name) {
	if (is.null(layout)) return(invisible(TRUE))
	bad = function(why) stop(sprintf("Inference metadata for %s has invalid `parameter_layout`: %s", name, why), call. = FALSE)
	if (!is.list(layout) || !is.list(layout$blocks) || length(layout$blocks) == 0L) bad("needs a non-empty `blocks` list")
	if (!is.character(layout$treatment_index) || length(layout$treatment_index) != 1L) bad("`treatment_index` must be a character scalar")
	for (blk in layout$blocks) {
		if (!is.character(blk$name) || length(blk$name) != 1L) bad("block `name` must be a character scalar")
		if (!is.character(blk$size) || length(blk$size) != 1L) bad("block `size` must be a character scalar")
		if (!(blk$role %in% EDI_LIKELIHOOD_PARAMETER_ROLES)) bad(sprintf("unknown role '%s'", blk$role))
		if (!(blk$scale %in% EDI_LIKELIHOOD_PARAMETER_SCALES)) bad(sprintf("unknown scale '%s'", blk$scale))
	}
	if (sum(vapply(layout$blocks, function(blk) identical(blk$role, "coefficients"), logical(1))) != 1L) {
		bad("exactly one block must have role 'coefficients' (it holds the treatment effect)")
	}
	invisible(TRUE)
}

# Evaluate a layout for concrete dimensions: total parameter length and the
# treatment index, given p (regression columns) and K (ordinal categories).
evaluate_likelihood_parameter_layout = function(layout, p, K = NA_integer_) {
	env = list(p = p, K = K)
	sizes = vapply(layout$blocks, function(blk) as.integer(eval(str2lang(blk$size), env)), integer(1))
	list(sizes = stats::setNames(sizes, vapply(layout$blocks, `[[`, character(1), "name")),
		length = sum(sizes),
		treatment_index = as.integer(eval(str2lang(layout$treatment_index), env)))
}

infer_inference_abstract = function(name) {
	identical(name, "Inference") ||
		name %in% EDI_INFERENCE_ABSTRACT_CLASS_NAMES ||
		grepl("Abstract", name, fixed = TRUE)
}

#' Whether a concrete `Inference` generator supports left-/interval-censored
#' survival data (finite `y_R`), i.e. whether `Inference$initialize()` would
#' accept construction on a design with `has_general_censoring() == TRUE`.
#'
#' Every `supports_interval_or_left_censored_data()` implementation across
#' the codebase is a trivial, argument-less, `self`/`private`-free literal
#' (`function() TRUE`/`function() FALSE`) -- confirmed by inspection of all
#' seven definitions as of 2026-08 -- so it is safe to invoke the nearest
#' ancestor's copy directly from the generator's own `private_methods` list
#' without constructing an instance (unlike private-method-name *sniffing*,
#' which this codebase is banning elsewhere, this reads the method's
#' *declared return value*, not just whether it exists).
#'
#' @keywords internal
#' @noRd
infer_inference_supports_general_censoring = function(generator) {
	current = generator
	while (!is.null(current)) {
		fn = current$private_methods$supports_interval_or_left_censored_data
		if (!is.null(fn)) return(isTRUE(fn()))
		current = current$get_inherit()
	}
	FALSE
}

#' Whether a concrete `Inference` generator requires a blocking design
#' (`Design$is_blocking_design()`), i.e. whether its constructor would
#' unconditionally reject a non-blocking design. Same safe-invoke-without-
#' construction approach as `infer_inference_supports_general_censoring()`
#' above (see that function's doc for why this is safe); currently only
#' `InferenceIncidExtendedRobins` overrides the default `FALSE`.
#'
#' @keywords internal
#' @noRd
infer_inference_requires_blocking_design = function(generator) {
	current = generator
	while (!is.null(current)) {
		fn = current$private_methods$requires_blocking_design
		if (!is.null(fn)) return(isTRUE(fn()))
		current = current$get_inherit()
	}
	FALSE
}

#' Whether a concrete `Inference` class requires even treatment allocation
#' (`des_obj$get_prob_T() == 0.5`), read from the nearest ancestor's
#' argument-less `requires_even_allocation()` private method, exactly as
#' `infer_inference_requires_blocking_design()` above. `InferenceIncidCMH` and
#' `InferenceIncidExtendedRobins` override the default `FALSE`.
#'
#' @keywords internal
#' @noRd
infer_inference_requires_even_allocation = function(generator) {
	current = generator
	while (!is.null(current)) {
		fn = current$private_methods$requires_even_allocation
		if (!is.null(fn)) return(isTRUE(fn()))
		current = current$get_inherit()
	}
	FALSE
}

#' Whether a concrete `Inference` class requires a KK matched design
#' (`des_obj$is_a_kk_matching_capable()`). Unlike
#' `infer_inference_requires_blocking_design()`/
#' `infer_inference_supports_general_censoring()` above, this does NOT probe
#' the generator's `private_methods` -- those two functions' safe-invoke
#' approach only works because their sole override lives on an eager
#' component; `EDI_INFERENCE_REQUIRES_KK_MATCHING_DESIGN_OVERRIDES`'
#' members are on `load_policy = "lazy"` components, whose
#' `private_methods` entries are lazy-install stubs, not real functions --
#' calling one bare (outside an R6 instance) throws "object 'private' not
#' found" trying to splice itself in. A static name lookup avoids the lazy
#' component machinery entirely. Falls back to the name-substring heuristic
#' (`grepl("KK", name)`) for every other class, preserving existing behavior
#' everywhere this isn't explicitly overridden.
#'
#' @keywords internal
#' @noRd
infer_inference_requires_kk_matching_design = function(name) {
	name %in% EDI_INFERENCE_REQUIRES_KK_MATCHING_DESIGN_OVERRIDES || grepl("KK", name, fixed = TRUE)
}

#' A concrete `Inference` generator's own `design_compatibility_reason(des_obj)`
#' private method, if it declares one, else `NULL`. Unlike
#' `infer_inference_supports_general_censoring()`/
#' `infer_inference_requires_blocking_design()` above, this is not safe to
#' invoke here (it needs a live `des_obj`, not a zero-arg literal) -- the raw
#' function is stored on the registry record instead, and callers invoke it
#' themselves against the actual design being fit (see
#' `inference_class_design_compatibility_reason()` in inference_suite.R).
#' This is the single reusable, introspectable predicate any class can opt
#' into for a design-*structure* requirement (blocking, block-size equality,
#' treatment-allocation probability, or a response-type restriction narrower
#' than `response_types` already expresses) that
#' `infer_inference_response_types()`/`requires_blocking_design` have no
#' vocabulary for -- e.g. "even treatment allocation" or "equal block
#' sizes", not just "blocking design or not". A class with no such
#' requirement simply doesn't define this method, and this returns `NULL`.
#'
#' @keywords internal
#' @noRd
infer_inference_design_compatibility_reason_fn = function(generator) {
	current = generator
	while (!is.null(current)) {
		fn = current$private_methods$design_compatibility_reason
		if (!is.null(fn)) return(fn)
		current = current$get_inherit()
	}
	NULL
}

# TODO-15a (inference_suite_inspect.md) audit, 2026-08-19: what scientific
# quantity each concrete class's compute_estimate() targets, read from each
# class's own fit code / @description (not guessed from name patterns), so
# EDI_INFERENCE_ESTIMAND_TAGS[[name]] can be consulted by
# infer_inference_estimand_type() below before falling back to the
# per-generator private_methods$get_estimand_type() walk (which only the two
# g-computation abstract families implement directly). Deliberately a flat
# name -> tag map, same discipline as EDI_INFERENCE_CLASSES_USING_COVARIATES
# above: distinguishes "different scientific question" (e.g. log-odds-ratio
# vs. risk difference) from "different link/model for the same question" (two
# GLM links both estimating a mean difference share one tag), and marks
# marginal vs. conditional variants separately wherever noncollapsibility makes
# them different asymptotic quantities (logistic/Poisson conditional-vs-marginal
# families; NOT linear mean-difference families, which are collapsible). Classes
# not listed here are left NA_character_ (the existing default) because their
# target quantity is genuinely undetermined, not because they were skipped:
# quantile regression across all three families that offer it (target
# is tau-indexed, not a fixed per-class scalar; get_estimand_type() is called
# argument-less on the bare generator so it cannot depend on a per-call tau),
# and InferenceSurvivalDepCensTransformRegr (bivariate transformation model
# whose treatment-coefficient scale was not confidently identified without a
# deeper model derivation than this audit's time budget covered).
# Every count class is tagged by its default estimand, the model's (or count part's) conditional treatment
# coefficient (`log_rate_ratio_conditional`), KK GEE included; the marginal estimands are chosen per call (the
# `estimand` argument), not per class. ZOIB proportion regression is tagged `log_odds_ratio_marginal`. HurdlePoisson and
# ZeroInflatedPoisson were tagged `log_rate_ratio_marginal` until DECISION-v1.1.0-TODO-300l (owner 2026-12-06),
# Poisson, QuasiPoisson, RobustPoisson, NegBin and PoissonKKGEE until DECISION-v1.0.6-TODO-340 (owner 2026-12-24). No class
# has the `log_rate_ratio_marginal` tag now; its properties (unified_api_estimand.R) stay for a class that declares it.
# History: split from a single "RR" tag into "RR" (raw risk ratio) vs.
# "log_risk_ratio" per user decision, 2026-08-23. Both groups below previously
# shared one "RR" tag.
#' Estimand-type tag for each inference class
#'
#' A named list mapping each inference class name to a tag naming the scale of
#' the treatment effect it estimates (e.g. \code{"mean_difference"} or
#' \code{"hodges_lehmann_shift"}).
#'
#' @details
#' \strong{The "RR" and "log_risk_ratio" tags.}
#' `InferenceIncidGCompRiskRatio`/
#' `InferenceIncidKKGCompRiskRatio` compute the raw ratio `risk1/risk0`
#' directly (a nonlinear function of an underlying logistic model's
#' coefficients) and only touch log space as a delta-method device to get a
#' positive-respecting CI/SE, exponentiating back before returning -- "RR" is
#' their natural, directly-computed scale. `InferenceIncidModifiedPoisson`/
#' `InferenceIncidLogBinomial`/`InferenceIncidKKModifiedPoisson` instead fit
#' a genuine log-link regression model (Zou's modified-Poisson working
#' likelihood, or a log-link binomial GLM) whose own coefficient *is*
#' log(RR) by construction, with a directly-computed (non-delta-method)
#' coefficient SE -- log(RR) is their natural scale, and "RR" is the derived
#' quantity (`exp(coefficient)`). Giving both groups one "RR" tag would put a
#' log10 x-axis and null-reference line at 1 on what are actually
#' already-log-scale estimates/CIs for the second group -- a genuine scale
#' mismatch, not just a display nicety.
#' @keywords internal
EDI_INFERENCE_ESTIMAND_TAGS = list(
	InferenceAllKKMeanDiffIVWC = "mean_difference",
	InferenceAllKKWilcoxIVWC = "hodges_lehmann_shift",
	InferenceAllSimpleAverageDiff = "mean_difference",
	InferenceAllSimpleMeanDiffPooledVar = "mean_difference",
	InferenceAllSimpleWilcox = "hodges_lehmann_shift",
	InferenceBaiAdjustedTKK14 = "mean_difference",
	InferenceBaiAdjustedTKK21 = "mean_difference",
	InferenceContinKKGLMM = "mean_difference",
	InferenceContinKKOLSIVWC = "mean_difference",
	InferenceContinKKOLSOneLik = "mean_difference",
	InferenceContinKKQuantileRegrIVWC = "quantile_regression_effect",
	InferenceContinKKQuantileRegrOneLik = "quantile_regression_effect",
	InferenceContinKKRobustRegrIVWC = "mean_difference",
	InferenceContinKKRobustRegrOneLik = "mean_difference",
	InferenceContinLin = "mean_difference",
	InferenceContinOLS = "mean_difference",
	InferenceContinQuantileRegr = "quantile_regression_effect",
	InferenceContinRobustRegr = "mean_difference",
	InferenceCountHurdleNegBin = "log_rate_ratio_conditional",
	InferenceCountHurdlePoisson = "log_rate_ratio_conditional",
	InferenceCountKKCondPoissonOneLik = "log_rate_ratio_conditional",
	InferenceCountKKGLMM = "log_rate_ratio_conditional",
	InferenceCountKKHurdlePoissonIVWC = "log_rate_ratio_conditional",
	InferenceCountKKHurdlePoissonOneLik = "log_rate_ratio_conditional",
	InferenceCountNegBin = "log_rate_ratio_conditional",
	InferenceCountPoisson = "log_rate_ratio_conditional",
	InferenceCountPoissonKKGEE = "log_rate_ratio_conditional",
	InferenceCountQuasiPoisson = "log_rate_ratio_conditional",
	InferenceCountRobustPoisson = "log_rate_ratio_conditional",
	InferenceCountZeroInflatedNegBin = "log_rate_ratio_conditional",
	InferenceCountZeroInflatedPoisson = "log_rate_ratio_conditional",
	InferenceIncidBinomialIdentityRiskDiff = "mean_difference",
	InferenceIncidCMH = "mean_difference",
	InferenceIncidExactBinomial = "log_odds_ratio_conditional",
	InferenceIncidExactFisher = "log_odds_ratio_conditional",
	InferenceIncidExactZhang = "log_odds_ratio_conditional",
	InferenceIncidExtendedRobins = "mean_difference",
	InferenceIncidGCompRiskDiff = "mean_difference",
	InferenceIncidGCompRiskRatio = "RR",
	InferenceIncidKKCondLogitGLMMIVWC = "log_odds_ratio_conditional",
	InferenceIncidKKCondLogitGLMMOneLik = "log_odds_ratio_conditional",
	InferenceIncidKKCondLogitIVWC = "log_odds_ratio_conditional",
	InferenceIncidKKCondLogitOneLik = "log_odds_ratio_conditional",
	InferenceIncidKKGCompRiskDiff = "mean_difference",
	InferenceIncidKKGCompRiskRatio = "RR",
	InferenceIncidKKGEE = "log_odds_ratio_marginal",
	InferenceIncidKKModifiedPoisson = "log_risk_ratio",
	InferenceIncidKKNewcombeRiskDiff = "mean_difference",
	InferenceIncidLogBinomial = "log_risk_ratio",
	InferenceIncidLogRegr = "log_odds_ratio_marginal",
	InferenceIncidMiettinenNurminenRiskDiff = "mean_difference",
	InferenceIncidModifiedPoisson = "log_risk_ratio",
	InferenceIncidNewcombeRiskDiff = "mean_difference",
	InferenceIncidProbitRegr = "probit_effect_marginal",
	InferenceIncidRiskDiff = "mean_difference",
	InferenceIncidWald = "mean_difference",
	InferenceOrdinalAdjCatLogitRegr = "log_odds_ratio_adjacent_category",
	InferenceOrdinalCauchitRegr = "cauchit_link_effect",
	InferenceOrdinalCloglogRegr = "cloglog_link_effect",
	InferenceOrdinalContRatioRegr = "log_odds_ratio_continuation_ratio",
	InferenceOrdinalGCompMeanDiff = "mean_difference",
	InferenceOrdinalJonckheereTerpstraTest = "stochastic_ordering_trend",
	InferenceOrdinalKKCLMM = "log_odds_ratio_proportional_conditional",
	InferenceOrdinalKKCLMMCauchit = "cauchit_link_effect_conditional",
	InferenceOrdinalKKCLMMCloglog = "cloglog_link_effect_conditional",
	InferenceOrdinalKKCLMMProbit = "probit_effect_ordinal_conditional",
	InferenceOrdinalKKCondAdjCatLogitRegr = "log_odds_ratio_adjacent_category_conditional",
	InferenceOrdinalKKGEE = "log_odds_ratio_proportional",
	InferenceOrdinalKKGLMM = "log_odds_ratio_proportional_conditional",
	InferenceOrdinalOrderedProbitRegr = "probit_effect_ordinal",
	InferenceOrdinalPairedSignTest = "sign_test_effect",
	InferenceOrdinalPartialProportionalOddsRegr = "log_odds_ratio_partial_proportional",
	InferenceOrdinalPropOddsRegr = "log_odds_ratio_proportional",
	InferenceOrdinalRidit = "mann_whitney_effect",
	InferenceOrdinalStereotypeLogitRegr = "stereotype_link_effect",
	InferencePropBetaRegr = "log_odds_ratio_marginal",
	InferencePropFractionalLogit = "log_odds_ratio_marginal",
	InferencePropGCompMeanDiff = "mean_difference",
	InferencePropKKGEE = "log_odds_ratio_marginal",
	InferencePropKKGLMM = "logit_effect_proportion_mean_conditional",
	InferencePropKKQuantileRegrIVWC = "quantile_regression_effect",
	InferencePropKKQuantileRegrOneLik = "quantile_regression_effect",
	InferencePropQuantileRegr = "quantile_regression_effect",
	InferencePropZeroOneInflatedBetaRegr = "log_odds_ratio_marginal",
	InferenceSurvivalCoxPHRegr = "log_hazard_ratio",
	InferenceSurvivalDepCensTransformRegr = "log_time_ratio",
	InferenceSurvivalGehanWilcox = "gehan_wilcoxon_statistic",
	InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC = "log_time_ratio",
	InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik = "log_time_ratio",
	InferenceSurvivalKKLWACoxPHIVWC = "log_hazard_ratio",
	InferenceSurvivalKKLWACoxPHOneLik = "log_hazard_ratio",
	InferenceSurvivalKKRankRegrIVWC = "gehan_wilcoxon_statistic",
	InferenceSurvivalKKRankRegrOneLik = "log_time_ratio",
	InferenceSurvivalKKStratCoxPHIVWC = "log_hazard_ratio",
	InferenceSurvivalKKStratCoxPHOneLik = "log_hazard_ratio",
	InferenceSurvivalGLMMWeibullFrailtyNormalIVWC = "log_time_ratio",
	InferenceSurvivalGLMMWeibullFrailtyNormalOneLik = "log_time_ratio",
	InferenceSurvivalKKWeibullMarginal = "log_time_ratio",
	InferenceSurvivalKMDiff = "survival_median_difference",
	InferenceSurvivalLogRank = "log_rank_martingale_difference",
	InferenceSurvivalRestrictedMeanDiff = "restricted_mean_survival_time_difference",
	InferenceSurvivalStratCoxPHRegr = "log_hazard_ratio",
	InferenceSurvivalWeibullRegr = "log_time_ratio"
)

# Classes whose randomization statistic is affine in an additive sharp-null
# shift for a fixed permutation set. The first four are the algebraic tier-1
# estimators; KK OLS one-likelihood is the sole tier-2 estimator that passed
# the fixed-permutation numerical identity audit to 1e-10.
EDI_INFERENCE_ADDITIVE_DELTA_SHIFT_CLASSES = c(
	"InferenceAllSimpleAverageDiff", "InferenceAllSimpleMeanDiffPooledVar",
	"InferenceContinOLS", "InferenceContinLin", "InferenceContinKKOLSOneLik"
)

# What treatment-effect quantity a concrete `Inference` generator's
# `compute_estimate()` reports (e.g. `"mean_difference"`, `"log_odds_ratio"`,
# `"log_hazard_ratio"`), for `InferenceSuite$run_all_inference()`'s Combined
# Evidence Metric to group classes by (see `inference_suite_inspect.md`'s
# "Combined Evidence Metric" section and `marginal_estimand_report.md`).
# Declare-only -- no switching capability; that is the separate `MarginalEstimand`
# component. Same safe-invoke-without-construction approach as
# `infer_inference_requires_blocking_design()` above (see that function's
# doc for why this is safe); default `NA_character_` (declaring a value is
# opt-in, not required) via `Inference$get_estimand_type()`.
#
#'
#' @keywords internal
#' @noRd
infer_inference_estimand_type = function(generator, name = generator$classname) {
	# TODO-15a audit map takes priority: covers every class this audit
	# confidently tagged, including classes with no get_estimand_type()
	# private method of their own (the vast majority -- only the two
	# g-computation abstract families implement it directly). Falls through
	# to the generator private_methods walk below so the g-computation
	# classes' own real implementation stays authoritative if this map and
	# that implementation were ever to disagree.
	if (!is.null(name) && name %in% names(EDI_INFERENCE_ESTIMAND_TAGS)) {
		return(EDI_INFERENCE_ESTIMAND_TAGS[[name]])
	}
	current = generator
	while (!is.null(current)) {
		fn = current$private_methods$get_estimand_type
		if (!is.null(fn)) {
			# Unlike requires_blocking_design()/supports_interval_or_left_censored_
			# data(), not every get_estimand_type() implementation is a trivial
			# self/private-free literal: InferenceIncidGCompAbstract's own version
			# is an intentional "abstract, must implement" stub
			# (`stop(class(self)[1], " must implement get_estimand_type()")`,
			# referencing `self`, which isn't bound outside real instantiation) for
			# its concrete subclasses to override -- calling it bare like this
			# always throws for that class's own registry entry. Treated as "no
			# declared value" (NA_character_), which is the semantically correct
			# outcome for an abstract class's own registry entry regardless of the
			# reason the call failed.
			val = tryCatch(fn(), error = function(e) NA_character_)
			return(if (is.null(val) || (length(val) == 1L && is.na(val))) NA_character_ else as.character(val)[1L])
		}
		current = current$get_inherit()
	}
	NA_character_
}

infer_inference_direct_components = function(name) {
	switch(
		name,
		InferenceResamplingCore = "ResamplingCore",
		InferenceRand = "RandomizationTest",
		InferenceRandCI = "RandomizationCI",
		InferenceNonParamBootstrap = "NonparametricBootstrap",
		InferenceRandBootstrap = "RandomizationBootstrap",
		InferenceRandBootstrapCI = "RandomizationBootstrapCI",
		InferenceBayesianBootstrap = "BayesianBootstrap",
		InferenceJackknife = "Jackknife",
		InferenceAsymp = "Wald",
		InferenceIncidExactBinomial = "ExactBinomialIncidence",
		InferenceIncidExactFisher = "ExactFisherIncidence",
		InferenceIncidExactZhang = "ExactZhangIncidence",
		InferenceAsympLik = "LikelihoodTests",
		InferenceParamBootstrap = "ParametricLikelihoodBootstrap",
		InferenceAsympLikStdModCache = "StandardModelCache",
		InferenceAsympLikStdModCacheNoParamBootstrap = "StandardModelCache",
			InferenceCountZeroAugmentedPoissonAbstract = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"ZeroAugmentedCountLikelihood"
			),
			# BayesianBootstrap added 2026-09-15: this hand-maintained switch had
			# drifted out of sync with these two classes' own define_inference_
			# class(components=...) declarations (inference_count_quasipoisson.R/
			# inference_count_robust_poisson.R both include "BayesianBootstrap",
			# which is what actually drives real method assembly via assemble_
			# public()/assemble_private() -- this switch feeds ONLY the metadata/
			# capability registry, a completely separate, independently-maintained
			# list). Found via a systematic real-vs-registry components audit
			# across all 88 classes with a components= declaration -- confirmed
			# the only 2 genuine mismatches (a 3rd apparent one,
			# InferenceSurvivalGLMMWeibullFrailtyNormalOneLik, was a false
			# positive from the audit script's own regex choking on parentheses
			# inside a code comment, not a real discrepancy).
			InferenceCountQuasiPoisson = c(
				"Jackknife",
				"Wald",
				"CountCompositeLikelihood",
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"MarginalEstimand"
			),
			InferenceCountRobustPoisson = c(
				"Jackknife",
				"Wald",
				"CountCompositeLikelihood",
				"RobustSandwich",
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap"
			),
			InferenceOrdinalPropOddsRegr = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"OrdinalProportionalOddsLikelihood"
			),
			InferenceOrdinalAdjCatLogitRegr = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"OrdinalAdjacentCategoryLikelihood"
			),
			InferenceOrdinalCloglogRegr = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"OrdinalCloglogLikelihood"
			),
			InferenceOrdinalCauchitRegr = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"OrdinalCauchitLikelihood"
			),
			InferenceOrdinalStereotypeLogitRegr = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"OrdinalStereotypeLikelihood"
			),
			InferenceOrdinalContRatioRegr = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"OrdinalContinuationRatioLikelihood"
			),
			InferenceOrdinalOrderedProbitRegr = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"OrdinalOrderedProbitLikelihood"
			),
			InferenceIncidLogRegr = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"IncidenceLogisticLikelihood",
				"MarginalEstimand"
			),
			InferenceIncidProbitRegr = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"IncidenceProbitLikelihood"
			),
			InferenceIncidLogBinomial = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"IncidenceLogBinomialLikelihood"
			),
			InferenceIncidModifiedPoisson = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"IncidenceModifiedPoissonLikelihood"
			),
			InferenceIncidBinomialIdentityRiskDiff = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"IncidenceBinomialIdentityLikelihood",
				"MarginalEstimand"
			),
			InferenceIncidGCompAbstract = "IncidenceGComputation",
			InferenceSurvivalWeibullRegr = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"SurvivalWeibullLikelihood"
			),
			InferenceSurvivalDepCensTransformRegr = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"SurvivalDepCensTransform"
			),
			InferenceSurvivalKKWeibullMarginal = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"Wald",
				"SurvivalKKWeibullMarginal"
			),
			InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"Wald",
				"SurvivalGLMMWeibullFrailtyLoggammaIVWC"
			),
			InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"SurvivalGLMMWeibullFrailtyLoggammaOneLik"
			),
			InferenceSurvivalGLMMWeibullFrailtyNormalIVWC = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"Wald",
				"SurvivalGLMMWeibullFrailtyNormalIVWC"
			),
			InferenceSurvivalGLMMWeibullFrailtyNormalOneLik = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"BayesianBootstrap",
				"Jackknife",
				"ParametricLikelihoodBootstrap",
				"SurvivalGLMMWeibullFrailtyNormalOneLikLeaf",
				"SurvivalGLMMWeibullFrailtyNormalOneLik"
			),
			InferenceCountPoissonKKGEE = c(
				"RandomizationCI",
				"RandomizationBootstrapCI",
				"Jackknife",
				"KKGEE"
			),
		InferenceIncidKKGEE = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"Jackknife",
			"KKGEE"
		),
		InferenceOrdinalKKGEE = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"Jackknife",
			"KKGEE"
		),
		InferencePropKKGEE = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"Jackknife",
			"KKGEE"
		),
		InferenceCustomRand = "RandomizationCI",
		InferenceAllSimpleAverageDiff = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"SimpleMeanDifference"
		),
		InferenceAllSimpleMeanDiffPooledVar = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"SimpleMeanDifferencePooledVar"
		),
		InferenceAllKKMeanDiffIVWC = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"KKMeanDifferenceIVWC"
		),
		InferenceIncidKKNewcombeRiskDiff = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"KKNewcombeRiskDiffIVWC"
		),
		InferenceCountKKHurdlePoissonIVWC = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"CountKKHurdlePoissonIVWC"
		),
		InferenceContinKKRobustRegrIVWC = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"ContinKKRobustRegrIVWC"
		),
		InferenceContinKKOLSIVWC = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"ContinKKOLSIVWC"
		),
		InferenceSurvivalKKRankRegrIVWC = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"SurvivalKKRankRegrIVWC"
		),
		InferenceSurvivalKKRankRegrOneLik = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"SurvivalKKRankRegrOneLik"
		),
		InferenceSurvivalKKLWACoxPHIVWC = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"KKLWACoxIVWCPartialLikelihood"
		),
		InferenceSurvivalKKLWACoxPHOneLik = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"KKLWACoxOneLikPartialLikelihood"
		),
		InferenceBaiAdjustedTKK14 = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"BaiAdjustedT"
		),
		InferenceSurvivalKKStratCoxPHIVWC = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"SurvivalKKStratCoxIVWC"
		),
		InferenceSurvivalKKStratCoxPHOneLik = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"SurvivalKKStratCoxOneLikPartialLikelihood"
		),
		InferenceContinKKOLSOneLik = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ContinKKOLSOneLikLikelihood"
		),
		InferenceContinKKRobustRegrOneLik = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"ContinKKRobustRegrOneLik"
		),
		InferenceContinKKQuantileRegrOneLik = c(
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Wald",
			"KKQuantileRegrOneLik"
		),
		InferencePropKKQuantileRegrOneLik = c(
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Wald",
			"KKQuantileRegrOneLik"
		),
		InferenceCountKKHurdlePoissonOneLik = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"CountKKHurdlePoissonOneLikLikelihood"
		),
		InferenceCountKKCondPoissonOneLik = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"CountKKCondPoissonOneLikLikelihood"
		),
		InferenceIncidKKCondLogitOneLik = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"IncidKKCondLogitOneLikLikelihood"
		),
		InferenceIncidKKCondLogitIVWC = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"IncidKKCondLogitIVWC"
		),
		InferenceIncidKKGCompRiskDiff = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"IncidenceKKGComputation"
		),
		InferenceIncidKKGCompRiskRatio = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"IncidenceKKGComputation"
		),
		InferenceContinKKQuantileRegrIVWC = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Wald",
			"KKQuantileRegrIVWC"
		),
		InferencePropKKQuantileRegrIVWC = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Wald",
			"KKQuantileRegrIVWC"
		),
		InferenceBaiAdjustedTKK21 = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"BaiAdjustedT"
		),
		# 2026-08-19 (inference_suite_inspect.md audit, RandomizationBootstrapCI
		# capability item): corrected from the stale "RandomizationBootstrap"
		# (p-value only) -- both real factory calls compose
		# "RandomizationBootstrapCI" directly (which pulls RandomizationBootstrap
		# in transitively via its own dependency), giving both classes
		# compute_rand_bootstrap_confidence_interval genuinely. Only surfaced
		# now because RandomizationBootstrapCI previously provided no
		# capability of its own, so this mismatch was invisible.
		InferenceAllSimpleWilcox = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"Jackknife",
			"Wald",
			"SimpleWilcox"
		),
		InferenceAllKKWilcoxIVWC = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"Jackknife",
			"Wald",
			"KKWilcoxIVWC"
		),
		# Both Cox entries list BayesianBootstrap explicitly: their factory calls
		# compose c("BayesianBootstrap", <cox component>) (the bootstrap layer is
		# NOT in the Cox components' dependency chains -- see the 2026-08-17
		# StratCox NULL-bootstrap-privates fix), so the registry mapping must say
		# so or effective/target components drift from the assembled reality.
		# ParametricLikelihoodBootstrap added 2026-09-19 -- see the factory
		# call's own comment in inference_survival_coxph.R.
		InferenceSurvivalCoxPHRegr = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ParametricLikelihoodBootstrap",
			"CoxPartialLikelihood"
		),
		# ParametricLikelihoodBootstrap added 2026-09-19 -- see the matching
		# InferenceSurvivalCoxPHRegr comment above.
		InferenceSurvivalStratCoxPHRegr = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ParametricLikelihoodBootstrap",
			"StratifiedCoxPartialLikelihood"
		),
		# The following classes compose components directly via their own
		# define_inference_class(components = ...) call (no intermediate
		# algorithmic abstract base), so their direct_components here must
		# mirror that call exactly -- these were omitted from this switch,
		# which silently gave them character(0) direct_components and, via
		# get_effective_capabilities(), zero capabilities (e.g. supports("wald")
		# returning FALSE despite composing the Wald component and advertising
		# "wald" from get_supported_testing_types()). Found investigating
		# spurious "every design/inference combo was filtered out" simulation
		# warnings and CMH/get_standard_error test warnings.
		InferenceContinRobustRegr = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald"
		),
		InferenceIncidWald = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"SimpleMeanDifference"
		),
		InferencePropGCompMeanDiff = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife"
		),
		InferenceSurvivalLogRank = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald"
		),
		InferencePropQuantileRegr = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Wald"
		),
		# Updated 2026-08-19 (fix_inference_hierarchy.md "KK And IVWC
		# Estimators", "Migrate KK GEE and GLMM classes"): mirrors the
		# factory reality after InferenceAbstractKKCondLogitGLMM flipped from
		# the hybrid `inherit = InferenceParamBootstrap, components =
		# "KKPassThrough"` state to composing BayesianBootstrap/
		# ParametricLikelihoodBootstrap directly (same fix as
		# InferenceContinKKGLMM/InferenceCountKKGLMM/InferenceOrdinalKKGLMM
		# earlier this stretch). Resolved transitively into
		# InferencePropKKGLMM/InferenceIncidKKCondLogitGLMMIVWC/
		# InferenceIncidKKCondLogitGLMMOneLik's own effective_components via
		# resolve_inference_components()'s parent-chain walk (none of the
		# three leaves have their own direct_components entry, by design --
		# same pattern as every other InferenceAsympLikStdModCache-style
		# leaf).
		InferenceAbstractKKCondLogitGLMM = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ParametricLikelihoodBootstrap",
			"KKPassThrough"
		),
		InferenceSurvivalGehanWilcox = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald"
		),
		InferenceIncidCMH = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"SimpleMeanDifference"
		),
		# Updated 2026-08-19 (fix_inference_hierarchy.md "Partial-Likelihood
		# Estimators", "Migrate KK partial-likelihood classes"): mirrors the
		# factory reality after flipping from `inherit = InferenceAsympLik`
		# to `inherit = Inference` with `BayesianBootstrap`/`Wald` composed
		# explicitly (same class of stale-switch-entry gap fixed repeatedly
		# this stretch for the KKGLMM family).
		InferenceOrdinalKKCondAdjCatLogitRegr = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"OrdinalConditionalLogitPartialLikelihood",
			"KKPassThrough"
		),
		InferenceOrdinalRidit = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald"
		),
		InferenceOrdinalGCompMeanDiff = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald"
		),
		InferenceSurvivalRestrictedMeanDiff = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald"
		),
		InferenceIncidExtendedRobins = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"SimpleMeanDifference"
		),
		InferenceContinQuantileRegr = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Wald"
		),
		InferenceOrdinalJonckheereTerpstraTest = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald"
		),
		InferenceIncidNewcombeRiskDiff = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald"
		),
		InferenceSurvivalKMDiff = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald"
		),
		InferenceIncidRiskDiff = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald"
		),
		InferenceOrdinalPartialProportionalOddsRegr = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald"
		),
		InferenceCustomAsymp = c("Jackknife", "Wald", "RandomizationCI"),
		InferenceCustomBoot = c("RandomizationCI", "NonparametricBootstrap"),
		# Updated 2026-08-19 (fix_inference_hierarchy.md "Partial-Likelihood
		# Estimators", "Migrate KK partial-likelihood classes"): mirrors the
		# factory reality after flipping from `inherit = InferenceAsympLik`
		# to `inherit = Inference` with `BayesianBootstrap`/`Wald` composed
		# explicitly. Resolved transitively into the four concrete leaves
		# (InferenceOrdinalKKCLMM/...Probit/...Cauchit/...Cloglog) via
		# resolve_inference_components()'s parent-chain walk (none of them
		# have their own direct_components entry, by design).
		InferenceAbstractKKOrdinalCLMM = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"KKPassThrough"
		),
		# Added 2026-08-19 (fix_inference_hierarchy.md "Full-Likelihood
		# Estimators", "ModifiedPoisson full-likelihood migration"): this
		# class was previously plain R6 (raw-splicing InferenceMixinKKPassThrough,
		# `inherit = InferenceParamBootstrap`), never registered in this
		# switch at all -- now composes registered components directly, so
		# needs an explicit entry mirroring the factory call exactly.
		# Resolved transitively into InferenceIncidKKModifiedPoisson (which
		# absorbed InferenceAbstractKKModifiedPoisson, v1.1.0-TODO-272) and InferenceIncidKKGCompAbstract
		# (both plain-R6 descendants) via resolve_inference_components()'s
		# parent-chain walk.
		InferenceAbstractKKMarginalIncid = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"KKPassThrough"
		),
		InferenceIncidMiettinenNurminenRiskDiff = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald"
		),
		InferenceIncidGCompRiskDiff = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"IncidenceGComputation"
		),
		InferenceIncidGCompRiskRatio = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"IncidenceGComputation"
		),
		# 2026-08-19 (fix_inference_hierarchy.md "KK And IVWC Estimators",
		# "Migrate KK GEE and GLMM classes"): flipped from the hybrid
		# `inherit = InferenceParamBootstrap` state (which reached
		# ParametricLikelihoodBootstrap's capabilities via inheritance,
		# needing no entry here) to composing components directly -- must
		# mirror the define_inference_class(components = ...) call exactly,
		# same rationale as the direct-composition classes documented above.
		InferenceContinKKGLMM = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ParametricLikelihoodBootstrap",
			"KKGLMM"
		),
		InferenceCountKKGLMM = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ParametricLikelihoodBootstrap",
			"KKGLMM"
		),
		InferenceOrdinalKKGLMM = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ParametricLikelihoodBootstrap",
			"KKGLMM"
		),
		# 2026-08-20 (fix_inference_hierarchy.md "Base Deletion" / per-class
		# migration ladders): flipped from `inherit =
		# InferenceAsympLikStdModCacheNoParamBootstrap` (a deep algorithmic-
		# compatibility base) to composing the already-registered
		# StandardModelCache component directly -- must mirror the
		# define_inference_class(components = ...) call exactly, same
		# rationale as every other direct-composition class documented above.
		InferencePropFractionalLogit = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"StandardModelCache"
		),
		InferencePropBetaRegr = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ParametricLikelihoodBootstrap",
			"StandardModelCache",
			"MarginalEstimand"
		),
		InferencePropZeroOneInflatedBetaRegr = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ParametricLikelihoodBootstrap",
			"StandardModelCache",
			"MarginalEstimand"
		),
		# 2026-08-23 (marginal_estimand_report.md TODO-5): direct component
		# only -- ZeroAugmentedCountLikelihood/CountLikelihoodPlumbing/etc.
		# arrive via the inherited InferenceCountZeroAugmentedPoissonAbstract
		# parent's own effective components, resolved automatically by
		# resolve_inference_components(); mirroring only the components =
		# argument these two classes' own define_inference_class() calls add,
		# same convention as every other entry in this switch.
		InferenceCountZeroInflatedPoisson = "MarginalEstimand",
		InferenceCountHurdlePoisson = "MarginalEstimand",
		InferenceCountPoisson = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ParametricLikelihoodBootstrap",
			"CountLikelihoodPlumbing",
			"MarginalEstimand"
		),
		InferenceCountNegBin = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ParametricLikelihoodBootstrap",
			"CountLikelihoodPlumbing"
		),
		InferenceCountHurdleNegBin = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ParametricLikelihoodBootstrap",
			"CountLikelihoodPlumbing"
		),
		InferenceContinLin = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ParametricLikelihoodBootstrap"
		),
		InferenceContinOLS = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ParametricLikelihoodBootstrap"
		),
		# 2026-08-21: the last per-class-ladder migration -- flipped from
		# `inherit = InferenceAsympLik, components = "KKPassThrough"` (the
		# hybrid state) to full shallow composition; must mirror the
		# define_inference_class(components = ...) call exactly.
		InferenceOrdinalPairedSignTest = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"Wald",
			"KKPassThrough"
		),
		character()
	)
}

always_compatible_inference_metadata = function(design_metadata) {
	TRUE
}

validate_inference_class_metadata = function(metadata) {
	required = c(
		"name", "parent", "abstract", "exported", "response_types",
		"design_families", "compatibility", "likelihood_tier",
		"direct_components", "required_packages"
	)
	missing = setdiff(required, names(metadata))
	if (length(missing) > 0L) {
		stop(sprintf(
			"Inference metadata for %s is missing required field(s): %s",
			metadata$name %||% "<unknown>",
			paste(missing, collapse = ", ")
		), call. = FALSE)
	}
	if ("alias_of" %in% names(metadata)) {
		stop(sprintf(
			"Inference metadata for %s contains forbidden alias metadata.",
			metadata$name
		), call. = FALSE)
	}
	if (!is.character(metadata$name) || length(metadata$name) != 1L || !nzchar(metadata$name)) {
		stop("Inference metadata field `name` must be a non-empty character scalar.", call. = FALSE)
	}
	if (!(is.null(metadata$parent) || (is.character(metadata$parent) && length(metadata$parent) == 1L && nzchar(metadata$parent)))) {
		stop(sprintf("Inference metadata for %s has invalid `parent`.", metadata$name), call. = FALSE)
	}
	if (!is.logical(metadata$abstract) || length(metadata$abstract) != 1L || is.na(metadata$abstract)) {
		stop(sprintf("Inference metadata for %s has invalid `abstract`.", metadata$name), call. = FALSE)
	}
	# NA is a valid, deliberate sentinel here (see design_class_registry.R's identical
	# note): it means "not yet resolved against the live namespace", resolved lazily by
	# get_inference_class_metadata()/inference_class_registry_as_list().
	if (!is.logical(metadata$exported) || length(metadata$exported) != 1L) {
		stop(sprintf("Inference metadata for %s has invalid `exported`.", metadata$name), call. = FALSE)
	}
	if (!is.character(metadata$response_types)) {
		stop(sprintf("Inference metadata for %s has invalid `response_types`.", metadata$name), call. = FALSE)
	}
	if (!is.character(metadata$design_families)) {
		stop(sprintf("Inference metadata for %s has invalid `design_families`.", metadata$name), call. = FALSE)
	}
	if (!is.function(metadata$compatibility)) {
		stop(sprintf("Inference metadata for %s has invalid `compatibility`.", metadata$name), call. = FALSE)
	}
	if (!is.character(metadata$likelihood_tier) ||
			length(metadata$likelihood_tier) != 1L ||
			!(metadata$likelihood_tier %in% EDI_INFERENCE_ALLOWED_LIKELIHOOD_TIERS)) {
		stop(sprintf(
			"Inference metadata for %s has invalid `likelihood_tier`: %s",
			metadata$name,
			paste(metadata$likelihood_tier, collapse = ", ")
		), call. = FALSE)
	}
	if (!is.character(metadata$direct_components)) {
		stop(sprintf("Inference metadata for %s has invalid `direct_components`.", metadata$name), call. = FALSE)
	}
	if (!is.character(metadata$required_packages)) {
		stop(sprintf("Inference metadata for %s has invalid `required_packages`.", metadata$name), call. = FALSE)
	}
	if (!is.character(metadata$excluded_capabilities %||% character())) {
		stop(sprintf("Inference metadata for %s has invalid `excluded_capabilities`.", metadata$name), call. = FALSE)
	}
	adjusts_for_covariates = metadata$adjusts_for_covariates
	if (!is.null(adjusts_for_covariates) &&
			(!is.logical(adjusts_for_covariates) || length(adjusts_for_covariates) != 1L)) {
		stop(sprintf("Inference metadata for %s has invalid `adjusts_for_covariates`.", metadata$name), call. = FALSE)
	}
	likelihood_concave = metadata$likelihood_concave
	if (!is.null(likelihood_concave) &&
			(!is.logical(likelihood_concave) || length(likelihood_concave) != 1L)) {
		stop(sprintf("Inference metadata for %s has invalid `likelihood_concave`.", metadata$name), call. = FALSE)
	}
	check_vocab = function(field, vocab) {
		val = metadata[[field]]
		if (is.null(val) || identical(val, NA_character_)) return(invisible(TRUE))
		if (!is.character(val) || !all(val %in% vocab)) {
			stop(sprintf("Inference metadata for %s has invalid `%s`: %s", metadata$name, field,
				paste(val, collapse = ", ")), call. = FALSE)
		}
	}
	check_vocab("mle_nonexistence", EDI_LIKELIHOOD_MLE_NONEXISTENCE_CAUSES)
	check_vocab("boundary_parameters", EDI_LIKELIHOOD_BOUNDARY_PARAMETERS)
	check_vocab("robust_se_current", EDI_ROBUST_SE_CURRENT_KINDS)
	check_vocab("hc_types_supported", EDI_HC_SE_TYPES)
	check_vocab("hc_types_applicable", EDI_HC_SE_TYPES)
	check_vocab("cr_types_applicable", EDI_CR_SE_TYPES)
	check_vocab("cr_types_supported", EDI_CR_SE_TYPES)
	# DECISION-v1.1.0-TODO-294f: the full M-estimator form needs a sandwich implementation (and HC0 / HC1)
	if (!is.null(metadata$wald_nuisance_supported) && (!is.logical(metadata$wald_nuisance_supported) ||
			length(metadata$wald_nuisance_supported) != 1L || is.na(metadata$wald_nuisance_supported) ||
			(isTRUE(metadata$wald_nuisance_supported) && (is.na(metadata$sandwich_fit %||% NA_character_) ||
				!all(c("HC0", "HC1") %in% metadata$hc_types_supported))))) {
		stop(sprintf("Inference metadata for %s has invalid `wald_nuisance_supported`.", metadata$name), call. = FALSE)
	}
	# v1.1.0-TODO-294 plan TODO-12: the density kernel / bandwidth belong to a cluster (CR) sandwich implementation
	if (!is.null(metadata$wald_quantile_options_supported) && (!is.logical(metadata$wald_quantile_options_supported) ||
			length(metadata$wald_quantile_options_supported) != 1L || is.na(metadata$wald_quantile_options_supported) ||
			(isTRUE(metadata$wald_quantile_options_supported) && (!identical(metadata$sandwich_fit, "cluster") ||
				!length(metadata$cr_types_supported))))) {
		stop(sprintf("Inference metadata for %s has invalid `wald_quantile_options_supported`.", metadata$name), call. = FALSE)
	}
	if (is.character(metadata$cr_types_supported) && is.character(metadata$cr_types_applicable) &&
			!identical(metadata$cr_types_applicable, NA_character_) &&
			!all(metadata$cr_types_supported %in% metadata$cr_types_applicable)) {
		stop(sprintf("Inference metadata for %s lists a CR type as supported that is not applicable.", metadata$name), call. = FALSE)
	}
	if (is.character(metadata$hc_types_supported) && is.character(metadata$hc_types_applicable) &&
			!identical(metadata$hc_types_applicable, NA_character_) &&
			!all(metadata$hc_types_supported %in% metadata$hc_types_applicable)) {
		stop(sprintf("Inference metadata for %s lists an HC type as supported that is not applicable.", metadata$name), call. = FALSE)
	}
	if (!is.null(metadata$nonregular_points) && !is.character(metadata$nonregular_points)) {
		stop(sprintf("Inference metadata for %s has invalid `nonregular_points`.", metadata$name), call. = FALSE)
	}
	validate_likelihood_parameter_layout(metadata$parameter_layout, metadata$name)
	# v1.1.0-TODO-313: the information provenance (EDI_INFERENCE_INFORMATION_PROVENANCE)
	validate_information_provenance(metadata$information_provenance, metadata$name)
	derivatives = metadata$derivatives
	if (!is.null(derivatives) && (!is.character(derivatives) ||
			!identical(sort(names(derivatives)), c("information", "score")) ||
			!all(derivatives %in% EDI_LIKELIHOOD_DERIVATIVE_SOURCES))) {
		stop(sprintf("Inference metadata for %s has invalid `derivatives`.", metadata$name), call. = FALSE)
	}
	if (xor(is.null(metadata$parameter_layout), is.null(derivatives))) {
		stop(sprintf("Inference metadata for %s must declare `parameter_layout` and `derivatives` together.", metadata$name), call. = FALSE)
	}
	design_compatibility_reason = metadata$design_compatibility_reason
	if (!is.null(design_compatibility_reason) && !is.function(design_compatibility_reason)) {
		stop(sprintf("Inference metadata for %s has invalid `design_compatibility_reason`.", metadata$name), call. = FALSE)
	}
	# v1.1.0-TODO-5: NULL = derived from the capabilities (get_inference_class_estimate_types()).
	estimate_types = metadata$estimate_types
	if (!is.null(estimate_types) && (!is.character(estimate_types) || !length(estimate_types) ||
			anyNA(estimate_types) || anyDuplicated(estimate_types) || !identical(estimate_types[[1L]], "raw"))) {
		stop(sprintf("Inference metadata for %s has invalid `estimate_types` (a character vector starting with \"raw\").",
			metadata$name), call. = FALSE)
	}
	invisible(TRUE)
}

register_inference_class = function(name, parent = NULL, metadata = list(), direct_components = character()) {
	record = utils::modifyList(
		list(
			name = name,
			parent = parent,
			abstract = FALSE,
			exported = FALSE,
			response_types = character(),
			design_families = "all",
			compatibility = always_compatible_inference_metadata,
			likelihood_tier = "none",
			direct_components = direct_components,
			required_packages = character(),
			capabilities = character(),
			excluded_capabilities = character(),
			supports_general_censoring = FALSE,
			requires_blocking_design = FALSE,
			requires_even_allocation = FALSE,
			requires_kk_matching_design = FALSE,
			estimand = NA_character_,
			adjusts_for_covariates = NA,
			likelihood_concave = NA
		),
		metadata
	)
	record$name = name
	record["parent"] = list(parent)
	record$direct_components = direct_components
	validate_inference_class_metadata(record)
	if (exists(name, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)) {
		stop(sprintf("Inference class metadata already registered for %s.", name), call. = FALSE)
	}
	assign(name, record, envir = EDI_INFERENCE_CLASS_REGISTRY)
	clear_inference_effective_metadata_cache()
	invisible(record)
}

inference_class_registry_as_list = function() {
	records = mget(ls(EDI_INFERENCE_CLASS_REGISTRY), envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)
	edi_registry_resolve_exported(records, EDI_INFERENCE_CLASS_REGISTRY)
}

validate_inference_class_registry = function(registry = inference_class_registry_as_list()) {
	if (!is.list(registry)) {
		stop("Inference class registry must be a list of metadata records.", call. = FALSE)
	}
	for (name in names(registry)) {
		validate_inference_class_metadata(registry[[name]])
		if (!identical(registry[[name]]$name, name)) {
			stop(sprintf("Inference metadata name mismatch for registry key %s.", name), call. = FALSE)
		}
		parent = registry[[name]]$parent
		if (!is.null(parent) && !(parent %in% names(registry))) {
			stop(sprintf("Inference metadata for %s has unregistered parent %s.", name, parent), call. = FALSE)
		}
	}
	invisible(TRUE)
}

get_inference_class_metadata = function(name) {
	if (!exists(name, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)) {
		stop(sprintf("No inference class metadata registered for %s.", name), call. = FALSE)
	}
	record = get(name, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)
	# `exported = NA` is a populate-time sentinel meaning "not yet resolved against the
	# live namespace" -- see the identical note on get_design_class_metadata() in
	# design_class_registry.R for why (confirmed empirically both registries share this
	# defect and fix). A non-NA value means the record was registered explicitly (e.g. a
	# test's register_inference_class() call) and is trusted as-is, not overwritten.
	# v1.1.0-TODO-332: stored back once the exports are known (edi_registry_resolve_exported() in
	# design_class_registry.R), so the export lookup runs once per class, not on every $new().
	if (is.na(record$exported)) {
		record = edi_registry_resolve_exported(stats::setNames(list(record), name), EDI_INFERENCE_CLASS_REGISTRY)[[1L]]
	}
	record
}

get_direct_components = function(name) {
	get_inference_class_metadata(name)$direct_components
}

clear_inference_effective_metadata_cache = function() {
	rm(list = ls(EDI_INFERENCE_EFFECTIVE_COMPONENTS_CACHE), envir = EDI_INFERENCE_EFFECTIVE_COMPONENTS_CACHE)
	rm(list = ls(EDI_INFERENCE_EFFECTIVE_CAPABILITIES_CACHE), envir = EDI_INFERENCE_EFFECTIVE_CAPABILITIES_CACHE)
	rm(list = ls(EDI_INFERENCE_ESTIMATE_TYPES_CACHE), envir = EDI_INFERENCE_ESTIMATE_TYPES_CACHE)
	# v1.1.0-TODO-332: the per-class cold-start policy memo (edi_cold_start_dispatch_policy()) and
	# the per-design-class excluded capabilities.
	edi_env$cold_start_dispatch_policy_memo = NULL
	rm(list = ls(EDI_DESIGN_EXCLUDED_INFERENCE_CAPABILITIES_CACHE), envir = EDI_DESIGN_EXCLUDED_INFERENCE_CAPABILITIES_CACHE)
	invisible(TRUE)
}

# The value of a class's argument-less private flag (nearest ancestor's copy) when it
# is a class-level literal, e.g. `supports_lik_ratio_param_bootstrap = function() FALSE`;
# NA when the flag reads object state (it errors without an object) or is absent, so
# the caller treats it as decided at run time.
#' @keywords internal
#' @noRd
inference_class_literal_private_flag = function(name, flag) {
	current = tryCatch(get(name, envir = getNamespace("EDI")), error = function(e) NULL)
	while (inherits(current, "R6ClassGenerator")) {
		fn = current$private_methods[[flag]]
		if (is.function(fn)) {
			if (!is.null(attr(fn, "inference_lazy_component_stub", exact = TRUE))) return(NA)
			val = tryCatch(fn(), error = function(e) NA)
			return(if (isTRUE(val)) TRUE else if (isFALSE(val)) FALSE else NA)
		}
		current = current$get_inherit()
	}
	NA
}

# Refs: DECISION-v1.1.0-TODO-5a
#' The point-estimate types a registered inference class supports
#'
#' The registry is the single source of truth for which estimate types a class
#' supports (owner ruling 2026-12-03): the
#' constructor's checkmate gate, the verbs' \code{estimate_type} check and
#' \code{get_supported_estimate_types()} all read this. A class may declare
#' \code{estimate_types} in its \code{define_inference_class()} metadata;
#' otherwise they are derived from what the class already declares:
#' \code{"raw"} always; \code{"param_bootstrap"} with the
#' \code{parametric_likelihood_bootstrap} capability; \code{"jackknife_bc"} with
#' the \code{jackknife} capability unless the class's
#' \code{jackknife_always_nonestimable()} is \code{TRUE}. Only class-level
#' support lives here; support that depends on the object (the parametric
#' bootstrap's live \code{supports_param_bootstrap_estimate()}) is refused at
#' use.
#' @param name A registered inference class name.
#' @return A character vector starting with \code{"raw"}.
#' @keywords internal
#' @noRd
get_inference_class_estimate_types = function(name) {
	if (exists(name, envir = EDI_INFERENCE_ESTIMATE_TYPES_CACHE, inherits = FALSE)) {
		return(get(name, envir = EDI_INFERENCE_ESTIMATE_TYPES_CACHE, inherits = FALSE))
	}
	declared = get_inference_class_metadata(name)$estimate_types
	types = if (!is.null(declared)) {
		unique(c("raw", as.character(declared)))
	} else {
		caps = get_effective_capabilities(name)
		c("raw",
			if ("parametric_likelihood_bootstrap" %in% caps &&
				!isFALSE(inference_class_literal_private_flag(name, "supports_lik_ratio_param_bootstrap")) &&
				!isFALSE(inference_class_literal_private_flag(name, "supports_param_bootstrap_estimate"))) "param_bootstrap",
			if ("jackknife" %in% caps && !isTRUE(inference_class_jackknife_always_nonestimable(name))) "jackknife_bc")
	}
	assign(name, types, envir = EDI_INFERENCE_ESTIMATE_TYPES_CACHE)
	types
}

resolve_inference_components = function(name) {
	metadata = get_inference_class_metadata(name)
	parent_components = if (is.null(metadata$parent)) {
		character()
	} else {
		resolve_inference_components(metadata$parent)
	}
	duplicate_components = intersect(parent_components, metadata$direct_components)
	if (length(duplicate_components) > 0L) {
		stop(sprintf(
			"%s re-lists inherited component(s): %s",
			name,
			paste(duplicate_components, collapse = ", ")
		), call. = FALSE)
	}
	direct_components = tryCatch(
		resolve_component_dependencies(
			metadata$direct_components,
			satisfied_components = parent_components
		),
		error = function(e) {
			stop(sprintf("%s: %s", name, conditionMessage(e)), call. = FALSE)
		}
	)
	c(parent_components, direct_components)
}

get_effective_components = function(name) {
	if (exists(name, envir = EDI_INFERENCE_EFFECTIVE_COMPONENTS_CACHE, inherits = FALSE)) {
		return(get(name, envir = EDI_INFERENCE_EFFECTIVE_COMPONENTS_CACHE, inherits = FALSE))
	}
	components = resolve_inference_components(name)
	assign(name, components, envir = EDI_INFERENCE_EFFECTIVE_COMPONENTS_CACHE)
	components
}

# Design restrictions apply to instances, never to the class-only cache: an
# estimator can still provide these methods for a fixed design. Descendants of
# the named design ancestor inherit the restriction, including external classes.
# The concrete sequential Bernoulli design is an exception: its assignments do
# not depend on previous subjects. Subclasses remain restricted because they may
# override that allocation rule.
# The randomization bootstrap (BRT) resamples subjects as the nonparametric
# bootstrap does, so it is excluded wherever that is (owner ruling 2026-11-12:
# "BRT cannot run on designs where bootstrap is illegal"). Before this,
# supports() reported randomization_bootstrap TRUE on KK21stepwise/SPBR while
# nonparametric_bootstrap was FALSE, contradicting the contract in
# contracts_mixins.R (randomization_bootstrap requires nonparametric_bootstrap).
EDI_INFERENCE_DESIGN_EXCLUDED_CAPABILITIES = list(
	DesignSeqOneByOne = c("nonparametric_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci")
)

# Class-name restrictions only (EDI_INFERENCE_DESIGN_EXCLUDED_CAPABILITIES):
# these are the ones apply_inference_design_restrictions() stubs out at
# construction.
get_design_class_excluded_inference_capabilities = function(des_obj) {
	# v1.1.0-TODO-332: the answer depends only on the class vector and the constant table
	# above, so it is memoized per class vector (cleared by clear_inference_effective_metadata_cache()).
	classes = class(des_obj)
	key = paste(classes, collapse = "\r")
	if (!nzchar(key)) return(character())
	hit = EDI_DESIGN_EXCLUDED_INFERENCE_CAPABILITIES_CACHE[[key]]
	if (!is.null(hit)) return(hit)
	answer = if (identical(classes[1L], "DesignSeqOneByOneBernoulli")) character() else {
		ancestors = intersect(classes, names(EDI_INFERENCE_DESIGN_EXCLUDED_CAPABILITIES))
		unique(as.character(unlist(EDI_INFERENCE_DESIGN_EXCLUDED_CAPABILITIES[ancestors], use.names = FALSE)))
	}
	assign(key, answer, envir = EDI_DESIGN_EXCLUDED_INFERENCE_CAPABILITIES_CACHE)
	answer
}

# v1.0.7-TODO-139: capabilities the design instance itself refuses, asked of the
# design rather than keyed on its class name. A design that cannot draw a fresh
# assignment (supports_randomization_draw() FALSE: ObservationalDesign, the
# abstract timing-family bases, a DesignFixedOptimal without a draw mechanism)
# cannot run the randomization test/CI; one that cannot replay its mechanism on
# resampled data (supports_resampling_replay() FALSE) cannot run the
# randomization bootstrap (BRT). Before this, supports() said TRUE for these on
# ObservationalDesign and the methods then refused. These are not stubbed: the
# methods' own assert_design_supports_*() guards already give a clear refusal.
# A design object without these methods (a test double) is treated as
# supporting them, so the answer only ever narrows for real designs.
get_design_mechanism_excluded_inference_capabilities = function(des_obj) {
	if (is.null(des_obj)) return(character())
	asks_false = function(method_name) {
		fn = tryCatch(des_obj[[method_name]], error = function(e) NULL)
		is.function(fn) && !isTRUE(tryCatch(fn(), error = function(e) TRUE))
	}
	excluded = character()
	if (asks_false("supports_randomization_draw")) {
		excluded = c(excluded, "randomization_test", "randomization_ci")
	}
	if (asks_false("supports_resampling_replay")) {
		excluded = c(excluded, "randomization_bootstrap", "randomization_bootstrap_ci")
	}
	excluded
}

get_design_excluded_inference_capabilities = function(des_obj) {
	unique(c(
		get_design_class_excluded_inference_capabilities(des_obj),
		get_design_mechanism_excluded_inference_capabilities(des_obj)
	))
}

# The refusal stub's message: names the method, the design class, the reason
# and the Bernoulli exception (v1.0.7-TODO-139; it used to say only "This method
# is not supported for DesignSeqOneByOne designs.").
inference_design_restriction_message = function(method_name, des_obj) {
	sprintf(paste0(
		"This method is not supported: %s cannot run on a %s design. The nonparametric ",
		"bootstrap and the randomization bootstrap resample subjects, which does not reproduce a ",
		"sequential (DesignSeqOneByOne) design whose assignments depend on earlier subjects; ",
		"DesignSeqOneByOneBernoulli is the only exception. Use asymptotic or randomization ",
		"inference, and check $supports() before calling."),
		method_name, class(des_obj)[1L])
}

apply_inference_design_restrictions = function(self, des_obj) {
	excluded = get_design_class_excluded_inference_capabilities(des_obj)
	if (!length(excluded)) return(invisible(NULL))
	methods = public_methods_required_for_capabilities(excluded)
	if ("nonparametric_bootstrap" %in% excluded) {
		# Additional public entry points and aliases of the same capability.
		methods = c(methods,
			"approximate_m_out_of_n_bootstrap_distribution_beta_hat_T_private",
			"select_optimal_m_out_of_n_bootstrap",
			"approximate_subsampling_distribution_beta_hat_T_private",
			"select_optimal_b_subsampling", "compute_subsampling_sensitivity_private",
			"compute_bootstrap_confidence_interval_basic_private",
			"compute_bootstrap_confidence_interval_bca_private")
	}
	# v1.1.0-TODO-299 Phase 4: the procedure methods are private (`<name>_private`); the public accessors stay.
	priv_env = self$.__enclos_env__$private
	# a public method under a removed name is a subclass's own (active bindings are left alone)
	public_names = Filter(function(m) !bindingIsActive(m, self), intersect(unique(c(methods, sub("_private$", "", methods))), names(self)))
	targets = c(lapply(public_names, function(m) list(name = m, env = self)),
		lapply(intersect(methods, names(priv_env)), function(m) list(name = m, env = priv_env)))
	for (target in targets) {
		method_name = target$name; target_env = target$env
		original = target_env[[method_name]]
		if (!is.function(original)) next
		shown_name = sub("_private$", "", method_name)
		unsupported = eval(bquote(function(...) edi_raise_unsupported_procedure_message(self, .(shown_name), "design_restriction", .(inference_design_restriction_message(paste0(shown_name, "()"), des_obj)))))
		formals(unsupported) = formals(original)
		# R6's clone() only re-locks a copied method binding when the function's
		# OWN environment (pre-copy) is (somewhere in the class chain of) the
		# object's own enclosing env -- see edi_rebind_lazy_components_after_
		# clone()'s comment for the same mechanism. `original` is not a safe
		# source for that env here: for a lazily-installed/mixin-provided
		# method (e.g. compute_bootstrap_confidence_interval on the KK
		# g-computation classes) `environment(original)` is already some
		# foreign call-frame env, not a class-chain env, so reusing it would
		# carry the same clone-unlocks-it problem forward. `self$.__enclos_env__`
		# (this, the PRE-clone object's own leaf enclosing env) is always a
		# class-chain env, so closing `unsupported` over it is what lets the
		# stub, and its lock, survive clone()/duplicate() regardless of what
		# kind of method it's replacing.
		environment(unsupported) = self$.__enclos_env__
		# R6 locks method bindings before initialize(). Preserve that lock, as
		# the lazy-component installer does. A plain (non-lazy) stub is retained
		# when another component later installs shared bootstrap infrastructure.
		# unlockBinding() goes through edi_unlock_binding_cpp() (C-level
		# R_unLockBinding()) rather than R-level unlockBinding() -- same
		# operation, but avoids R CMD check's "possibly unsafe calls" NOTE,
		# which is a syntactic name match against parsed R source and never
		# looks inside compiled code. See contracts_mixins.R's
		# edi_rebind_lazy_components_after_clone() for the fuller comment.
		was_locked = bindingIsLocked(method_name, target_env)
		if (was_locked) edi_unlock_binding_cpp(method_name, target_env)
		target_env[[method_name]] = unsupported
		if (was_locked) lockBinding(method_name, target_env)
	}
	invisible(NULL)
}

#' Effective capabilities for an inference class or instance
#'
#' @param name Either a class name (character), or an already-constructed
#'   inference object. Passing an object additionally refines the static
#'   answer with that object's own live-checkable capability gates (see
#'   EDI_INFERENCE_LIVE_CAPABILITY_GATES) -- some supports_*() private
#'   methods are conditional on constructor arguments (e.g.
#'   InferenceSurvivalCoxPHRegr's response censoring), which a class-name-only,
#'   cached lookup can never reflect. The name-only path's cost and cached
#'   result are unaffected by this -- a live object is never written into
#'   EDI_INFERENCE_EFFECTIVE_CAPABILITIES_CACHE, since the answer for one
#'   specific instance must not be silently handed to every future
#'   name-only caller for that class.
#' @param des_obj Optional design object. Capabilities the design rules out
#'   (see \code{get_design_excluded_inference_capabilities()}) are removed from
#'   the answer, as are capabilities the class refuses for the design's
#'   response type (\code{randomization_ci} on an incidence response or on a
#'   response whose randomization-CI shift scale differs from the estimand's
#'   scale). If \code{NULL} and a live inference object is available, its
#'   own design is used.
#' @param live_obj Optional: an already-constructed inference object to use
#'   for the live-gate refinement, separate from \code{name}. Use this (with
#'   \code{name} still a character string) when the correct registry key
#'   isn't simply \code{class(live_obj)[1]} -- e.g. an external/test
#'   subclass whose own leaf class isn't registered, where the caller has
#'   already resolved \code{name} to the nearest registered ancestor (see
#'   Inference$capabilities()) and passing the object as \code{name} instead
#'   would silently look up the wrong (unregistered) key. Ignored if
#'   \code{name} is itself a non-character object (that overload already
#'   derives its own live_obj).
#' @return A character vector of capability names (unique, unordered), after
#'   the design, response-type and live-gate refinements described above.
#' @keywords internal
get_effective_capabilities = function(name, des_obj = NULL, live_obj = NULL) {
	if (!is.character(name)) {
		live_obj = name
		name = class(live_obj)[1]
		if (is.null(des_obj)) {
			des_obj = tryCatch(live_obj$.__enclos_env__$private$des_obj, error = function(e) NULL)
		}
	}
	if (exists(name, envir = EDI_INFERENCE_EFFECTIVE_CAPABILITIES_CACHE, inherits = FALSE)) {
		capabilities = get(name, envir = EDI_INFERENCE_EFFECTIVE_CAPABILITIES_CACHE, inherits = FALSE)
	} else {
		metadata = get_inference_class_metadata(name)
		component_capabilities = as.character(unlist(lapply(get_effective_components(name), function(component_name) {
			get_inference_component(component_name)$provides_capabilities
		}), use.names = FALSE))
		capabilities = setdiff(
			unique(c(component_capabilities, metadata$capabilities %||% character())),
			metadata$excluded_capabilities %||% character()
		)
		assign(name, capabilities, envir = EDI_INFERENCE_EFFECTIVE_CAPABILITIES_CACHE)
	}
	capabilities = setdiff(capabilities, get_design_excluded_inference_capabilities(des_obj))
	# TODO-119 (2026-10-22): when the design fixes the response type, drop the
	# capabilities this class statically refuses for it (randomization_ci on a
	# scale-mismatched or incidence response), so $supports()/InferenceSuite/
	# SimulationFramework never offer a CI that compute_rand_confidence_interval()
	# would refuse. The name-only call (no des_obj) keeps the class-level union.
	response_type = if (is.null(des_obj)) NULL else tryCatch(des_obj$get_response_type(), error = function(e) NULL)
	if (!is.null(response_type)) {
		capabilities = setdiff(capabilities, inference_response_type_excluded_capabilities(
			name, response_type,
			classes = if (is.null(live_obj)) NULL else class(live_obj),
			capabilities = capabilities
		))
	}
	if (is.null(live_obj)) return(capabilities)
	# The live gate is authoritative for the capabilities it covers,
	# regardless of what the static/mixin-composition set said -- it can
	# both ADD a capability the static scan missed (e.g.
	# InferenceSurvivalCoxPHRegr defines supports_lik_ratio_param_
	# bootstrap() natively, not via mixin composition, so the static scan
	# of provides_capabilities never sees "parametric_likelihood_bootstrap"
	# for it at all) and REMOVE one the static scan assumed present but
	# this specific instance's constructor arguments disable.
	live_add = character()
	live_remove = character()
	for (capability in names(EDI_INFERENCE_LIVE_CAPABILITY_GATES)) {
		gate_method = EDI_INFERENCE_LIVE_CAPABILITY_GATES[[capability]]
		gate_fn = tryCatch(live_obj$.__enclos_env__$private[[gate_method]], error = function(e) NULL)
		if (!is.function(gate_fn)) next
		if (isTRUE(tryCatch(gate_fn(), error = function(e) FALSE))) {
			live_add = c(live_add, capability)
		} else {
			live_remove = c(live_remove, capability)
		}
	}
	# v1.0.6-TODO-135: under a non-conditional estimand the randomization and
	# randomization-bootstrap CIs are refused
	# (estimand registry, unified_api_estimand.R), so a live object running a call
	# under one does not advertise them.
	estimand = tryCatch(
		edi_effective_estimand(live_obj$.__enclos_env__$private),
		error = function(e) NULL
	)
	if (!is.null(estimand) && !identical(estimand, "conditional")) {
		live_remove = c(live_remove, "randomization_ci", "randomization_bootstrap_ci")
	}
	# Owner ruling 2026-12-03: a capability the registry excludes is never advertised, whatever a live gate says
	# (the registry is the one source of truth for "this class never supports it").
	setdiff(union(capabilities, live_add), c(live_remove, get_inference_class_metadata(name)$excluded_capabilities %||% character()))
}

inference_class_ancestor_names = function(name, registry = inference_class_registry_as_list()) {
	ancestors = character()
	current = registry[[name]]
	while (!is.null(current) && !is.null(current$parent)) {
		ancestors = c(ancestors, current$parent)
		current = registry[[current$parent]]
	}
	ancestors
}

target_inference_components = function(name) {
	if (identical(name, "Inference")) return(character())
	metadata = get_inference_class_metadata(name)
	if (isTRUE(metadata$abstract)) return(get_effective_components(name))
	get_effective_components(name)
}

target_inference_parent = function(name) {
	metadata = get_inference_class_metadata(name)
	if (identical(name, "Inference")) return(NULL)
	if (isTRUE(metadata$abstract)) return(metadata$parent)
	"Inference"
}

build_inference_hierarchy_migration_record = function(name) {
	metadata = get_inference_class_metadata(name)
	ancestors = inference_class_ancestor_names(name)
	algorithmic_ancestors = intersect(ancestors, EDI_INFERENCE_ALGORITHM_COMPATIBILITY_BASES)
	target_components = target_inference_components(name)
	target_capabilities = setdiff(
		unique(c(
			as.character(unlist(lapply(target_components, function(component_name) {
				get_inference_component(component_name)$provides_capabilities
			}), use.names = FALSE)),
			metadata$capabilities %||% character()
		)),
		metadata$excluded_capabilities %||% character()
	)
	migration_status = if (identical(name, "Inference")) {
		"root"
	} else if (isTRUE(metadata$abstract)) {
		"infrastructure"
	} else if (name %in% names(EDI_CUSTOM_RANDOMIZATION_TARGETS)) {
		EDI_CUSTOM_RANDOMIZATION_TARGETS[[name]]$migration_status %||% "pending"
	} else if (length(algorithmic_ancestors) == 0L && identical(metadata$parent, "Inference")) {
		"migrated"
	} else {
		"pending"
	}
	list(
		name = name,
		current_parent = metadata$parent,
		current_ancestors = ancestors,
		current_abstract = metadata$abstract,
		current_exported = metadata$exported,
		current_response_types = metadata$response_types,
		current_design_families = metadata$design_families,
		current_likelihood_tier = metadata$likelihood_tier,
		algorithmic_compatibility_ancestors = algorithmic_ancestors,
		target_parent = target_inference_parent(name),
		target_components = target_components,
		target_capabilities = target_capabilities,
		target_likelihood_tier = metadata$likelihood_tier,
		target_response_types = metadata$response_types,
		target_design_families = metadata$design_families,
		migration_status = migration_status
	)
}

validate_inference_hierarchy_migration_record = function(record) {
	required = c(
		"name", "current_parent", "current_ancestors", "current_abstract",
		"current_exported", "current_response_types", "current_design_families",
		"current_likelihood_tier", "algorithmic_compatibility_ancestors",
		"target_parent", "target_components", "target_capabilities",
		"target_likelihood_tier", "target_response_types", "target_design_families",
		"migration_status"
	)
	missing = setdiff(required, names(record))
	if (length(missing) > 0L) {
		stop(sprintf(
			"Inference hierarchy migration record for %s is missing field(s): %s",
			record$name %||% "<unknown>",
			paste(missing, collapse = ", ")
		), call. = FALSE)
	}
	if (!is.character(record$name) || length(record$name) != 1L || !nzchar(record$name)) {
		stop("Migration record `name` must be a non-empty character scalar.", call. = FALSE)
	}
	if (!(record$migration_status %in% c("root", "infrastructure", "pending", "migrated"))) {
		stop(sprintf("Invalid migration status for %s.", record$name), call. = FALSE)
	}
	if (!(record$target_likelihood_tier %in% EDI_INFERENCE_ALLOWED_LIKELIHOOD_TIERS)) {
		stop(sprintf("Invalid target likelihood tier for %s.", record$name), call. = FALSE)
	}
	unknown_components = setdiff(record$target_components, ls(EDI_INFERENCE_COMPONENTS))
	if (length(unknown_components) > 0L) {
		stop(sprintf(
			"Migration record for %s has unknown target component(s): %s",
			record$name,
			paste(unknown_components, collapse = ", ")
		), call. = FALSE)
	}
	if (any(grepl("^InferenceMixin", record$target_components))) {
		stop(sprintf("Migration record for %s contains legacy mixin component names.", record$name), call. = FALSE)
	}
	invisible(TRUE)
}

clear_inference_hierarchy_migration_manifest = function() {
	rm(list = ls(EDI_INFERENCE_HIERARCHY_MIGRATION_MANIFEST), envir = EDI_INFERENCE_HIERARCHY_MIGRATION_MANIFEST)
	invisible(TRUE)
}

populate_inference_hierarchy_migration_manifest = function() {
	clear_inference_hierarchy_migration_manifest()
	for (name in ls(EDI_INFERENCE_CLASS_REGISTRY)) {
		record = build_inference_hierarchy_migration_record(name)
		validate_inference_hierarchy_migration_record(record)
		assign(name, record, envir = EDI_INFERENCE_HIERARCHY_MIGRATION_MANIFEST)
	}
	invisible(EDI_INFERENCE_HIERARCHY_MIGRATION_MANIFEST)
}

inference_hierarchy_migration_manifest_as_list = function() {
	mget(ls(EDI_INFERENCE_HIERARCHY_MIGRATION_MANIFEST), envir = EDI_INFERENCE_HIERARCHY_MIGRATION_MANIFEST, inherits = FALSE)
}

get_inference_hierarchy_migration_record = function(name) {
	if (!exists(name, envir = EDI_INFERENCE_HIERARCHY_MIGRATION_MANIFEST, inherits = FALSE)) {
		stop(sprintf("No inference hierarchy migration record registered for %s.", name), call. = FALSE)
	}
	get(name, envir = EDI_INFERENCE_HIERARCHY_MIGRATION_MANIFEST, inherits = FALSE)
}

inference_class_generator = function(name, generator) {
	if (is.null(generator)) {
		ns = environment(populate_inference_class_registry)
		if (!exists(name, envir = ns, inherits = FALSE)) {
			stop(sprintf("No R6 generator found for inference class %s.", name), call. = FALSE)
		}
		generator = get(name, envir = ns, inherits = FALSE)
	}
	if (!inherits(generator, "R6ClassGenerator")) {
		stop(sprintf("Object for %s is not an R6 generator.", name), call. = FALSE)
	}
	generator
}

# v1.1.0-TODO-299 Phase 4: the procedure methods a capability names are private since the old public methods
# were removed, so this lists the private methods as well (the capability tables mix both).
inference_public_method_names = function(name, generator = NULL) {
	generator = inference_class_generator(name, generator)
	public_names = character()
	current = generator
	while (!is.null(current)) {
		public_names = c(public_names, names(current$public_methods) %||% character(), names(current$private_methods) %||% character())
		current = current$get_inherit()
	}
	unique(public_names)
}

inference_private_owner_names = function(name, generator = NULL) {
	generator = inference_class_generator(name, generator)
	owners = list()
	current = generator
	while (!is.null(current)) {
		private_names = unique(c(
			names(current$private_methods) %||% character(),
			names(current$private_fields) %||% character()
		))
		for (private_name in private_names) {
			owners[[private_name]] = c(owners[[private_name]] %||% character(), current$classname)
		}
		current = current$get_inherit()
	}
	owners
}

public_methods_required_for_capabilities = function(capabilities) {
	unique(as.character(unlist(
		public_methods_for_capability[intersect(names(public_methods_for_capability), capabilities)],
		use.names = FALSE
	)))
}

inference_optional_method_names_for_capabilities = function(capabilities) {
	sort(unique(public_methods_required_for_capabilities(capabilities)))
}

validate_inference_public_optional_method_presence = function(name, capabilities = get_effective_capabilities(name), public_method_names = NULL) {
	required_public_methods = public_methods_required_for_capabilities(capabilities)
	if (length(required_public_methods) == 0L) return(invisible(TRUE))
	if (is.null(public_method_names)) {
		public_method_names = inference_public_method_names(name)
	}
	missing_public_methods = setdiff(required_public_methods, public_method_names)
	if (length(missing_public_methods) > 0L) {
		stop(sprintf(
			"%s is missing public method(s) required by effective capabilities: %s",
			name,
			paste(missing_public_methods, collapse = ", ")
		), call. = FALSE)
	}
	invisible(TRUE)
}

mark_inference_class_migrated = function(name, public_method_names = NULL) {
	record = get_inference_hierarchy_migration_record(name)
	metadata = get_inference_class_metadata(name)
	if (identical(record$migration_status, "root") || identical(record$migration_status, "infrastructure") || isTRUE(metadata$abstract)) {
		stop(sprintf("%s is not a concrete inference class and cannot be marked migrated.", name), call. = FALSE)
	}
	if (!identical(metadata$parent, record$target_parent)) {
		stop(sprintf(
			"%s cannot be marked migrated: current parent `%s` does not match target parent `%s`.",
			name,
			metadata$parent %||% "<none>",
			record$target_parent %||% "<none>"
		), call. = FALSE)
	}
	current_ancestors = inference_class_ancestor_names(name)
	algorithmic_ancestors = intersect(current_ancestors, EDI_INFERENCE_ALGORITHM_COMPATIBILITY_BASES)
	if (length(algorithmic_ancestors) > 0L) {
		stop(sprintf(
			"%s cannot be marked migrated: it still descends from algorithmic compatibility base(s): %s",
			name,
			paste(algorithmic_ancestors, collapse = ", ")
		), call. = FALSE)
	}
	effective_components = get_effective_components(name)
	if (!identical(effective_components, record$target_components)) {
		stop(sprintf(
			"%s cannot be marked migrated: effective components do not match target components.",
			name
		), call. = FALSE)
	}
	effective_capabilities = get_effective_capabilities(name)
	if (!identical(effective_capabilities, record$target_capabilities)) {
		stop(sprintf(
			"%s cannot be marked migrated: effective capabilities do not match target capabilities.",
			name
		), call. = FALSE)
	}
	validate_inference_public_optional_method_presence(
		name = name,
		capabilities = effective_capabilities,
		public_method_names = public_method_names
	)
	record$migration_status = "migrated"
	validate_inference_hierarchy_migration_record(record)
	assign(name, record, envir = EDI_INFERENCE_HIERARCHY_MIGRATION_MANIFEST)
	invisible(record)
}

is_kk_inference_migration_record = function(record) {
	grepl("KK|IVWC", record$name) ||
		any(grepl("KK|IVWC", record$current_ancestors)) ||
		any(grepl("^KK", record$target_components))
}

count_inference_migration_records_by = function(records, values_fn, field_name) {
	values = as.character(unlist(lapply(records, values_fn), use.names = FALSE))
	if (length(values) == 0L) {
		return(data.frame(
			metric = character(),
			value = character(),
			n = integer(),
			row.names = NULL,
			stringsAsFactors = FALSE
		))
	}
	counts = sort(table(values), decreasing = TRUE)
	data.frame(
		metric = field_name,
		value = names(counts),
		n = as.integer(counts),
		row.names = NULL,
		stringsAsFactors = FALSE
	)
}

inference_hierarchy_migration_summary = function(manifest = inference_hierarchy_migration_manifest_as_list()) {
	pending = Filter(function(record) {
		identical(record$migration_status, "pending") && !isTRUE(record$current_abstract)
	}, manifest)
	list(
		by_current_parent = count_inference_migration_records_by(
			pending,
			function(record) record$current_parent %||% "<none>",
			"current_parent"
		),
		by_likelihood_tier = count_inference_migration_records_by(
			pending,
			function(record) record$current_likelihood_tier,
			"likelihood_tier"
		),
		by_response_type = count_inference_migration_records_by(
			pending,
			function(record) record$current_response_types,
			"response_type"
		),
		by_kk_status = count_inference_migration_records_by(
			pending,
			function(record) if (is_kk_inference_migration_record(record)) "KK_or_IVWC" else "non_KK",
			"kk_status"
		)
	)

	}

inference_hierarchy_migration_order = function(
	manifest = inference_hierarchy_migration_manifest_as_list(),
	statuses = c("pending", "migrated")
) {
	records = Filter(function(record) {
		!isTRUE(record$current_abstract) && record$migration_status %in% statuses
	}, manifest)
	if (length(records) == 0L) return(character())
	class_names = names(records)
	parent_map = stats::setNames(vapply(records, function(record) record$current_parent %||% NA_character_, character(1L)), class_names)
	children_for = function(parent_name) class_names[!is.na(parent_map) & parent_map == parent_name]
	depth_cache = new.env(parent = emptyenv())
	descendant_depth = function(name) {
		if (exists(name, envir = depth_cache, inherits = FALSE)) {
			return(get(name, envir = depth_cache, inherits = FALSE))
		}
		children = children_for(name)
		depth = if (length(children) == 0L) 0L else 1L + max(vapply(children, descendant_depth, integer(1L)))
		assign(name, depth, envir = depth_cache)
		depth
	}
	depths = vapply(class_names, descendant_depth, integer(1L))
	class_names[order(depths, class_names)]
}

edi_require_shallow_inference_hierarchy = function() {
	tolower(Sys.getenv("EDI_REQUIRE_SHALLOW_INFERENCE_HIERARCHY", unset = "false")) %in% c("1", "true", "yes")
}

assert_shallow_inference_hierarchy_complete = function(manifest = inference_hierarchy_migration_manifest_as_list(), require = edi_require_shallow_inference_hierarchy()) {
	if (!isTRUE(require)) return(invisible(TRUE))
	# Rekeyed 2026-08-21 from `migration_status == "pending"` to
	# `algorithmic_compatibility_ancestors` (fix_inference_hierarchy.md "Base
	# Deletion", the same flip as test-inference-class-registry.R's "no
	# concrete class descends from an algorithmic compatibility base" strict
	# test): "pending" was the correct proxy while the per-class ladder was
	# being drained, but the accepted terminal state deliberately leaves thin
	# classic leaves of already-composed abstracts (e.g.
	# InferenceCountHurdlePoisson under
	# InferenceCountZeroAugmentedPoissonAbstract) with status "pending" and
	# ZERO algorithmic ancestors -- exactly the shallow shape this gate
	# exists to protect, so they must not trip it. The invariant actually
	# being enforced is "no concrete class descends through any
	# EDI_INFERENCE_ALGORITHM_COMPATIBILITY_BASES member".
	deep = Filter(function(record) {
		!isTRUE(record$current_abstract) &&
			length(record$algorithmic_compatibility_ancestors %||% character()) > 0L
	}, manifest)
	if (length(deep) > 0L) {
		stop(sprintf(
			"EDI_REQUIRE_SHALLOW_INFERENCE_HIERARCHY is enabled, but %d concrete inference class(es) still descend through algorithmic compatibility bases: %s",
			length(deep),
			paste(utils::head(sort(names(deep)), 10L), collapse = ", ")
		), call. = FALSE)
	}
	invisible(TRUE)
}

inference_no_likelihood_group = function(record) {
	capabilities = record$target_capabilities %||% character()
	ancestors = record$current_ancestors %||% character()
	if ("exact_test" %in% capabilities || grepl("Exact", record$name)) {
		return("exact")
	}
	if ("randomization_test" %in% capabilities || "InferenceRand" %in% ancestors) {
		return("randomization")
	}
	if (any(c("jackknife", "wald", "asymptotic_inference") %in% capabilities) ||
			any(c("InferenceJackknife", "InferenceAsymp") %in% ancestors)) {
		return("jackknife_asymptotic")
	}
	"pure_estimator"
}

inference_no_likelihood_concrete_groups = function(manifest = inference_hierarchy_migration_manifest_as_list()) {
	no_likelihood = Filter(function(record) {
		!isTRUE(record$current_abstract) &&
			identical(record$current_likelihood_tier, "none")
	}, manifest)
	groups = list(
		exact = character(),
		randomization = character(),
		jackknife_asymptotic = character(),
		pure_estimator = character()
	)
	for (record in no_likelihood) {
		group = inference_no_likelihood_group(record)
		groups[[group]] = c(groups[[group]], record$name)
	}
	lapply(groups, sort)
}

get_no_likelihood_special_classification = function(name) {
	EDI_NO_LIKELIHOOD_SPECIAL_CLASSIFICATIONS[[name]] %||% NULL
}

build_exact_incidence_behavior_record = function(name) {
	if (!(name %in% EDI_EXACT_INCIDENCE_CLASS_NAMES)) {
		stop(sprintf("%s is not a registered exact incidence class.", name), call. = FALSE)
	}
	target = EDI_EXACT_INCIDENCE_TARGETS[[name]]
	current_public_methods = inference_public_method_names(name)
	current_optional_methods = sort(unique(intersect(
		current_public_methods,
		inference_optional_method_names_for_capabilities(c(
			"exact_test",
			"nonparametric_bootstrap",
			"randomization_test",
			"randomization_ci",
			"randomization_bootstrap",
			"bayesian_bootstrap",
			"jackknife"
		))
	)))
	intentional_methods = inference_optional_method_names_for_capabilities(target$intentional_capabilities)
	list(
		name = name,
		current_public_optional_methods = current_optional_methods,
		intentional_capabilities = target$intentional_capabilities,
		intentional_public_methods = intentional_methods,
		legacy_optional_surface = setdiff(current_optional_methods, intentional_methods),
		target_components = target$target_components,
		notes = target$notes
	)
}

exact_incidence_behavior_manifest = function() {
	stats::setNames(lapply(EDI_EXACT_INCIDENCE_CLASS_NAMES, build_exact_incidence_behavior_record), EDI_EXACT_INCIDENCE_CLASS_NAMES)
}

simple_estimator_migration_groups = function(class_names = EDI_SIMPLE_ESTIMATOR_CLASS_NAMES) {
	targets = EDI_SIMPLE_ESTIMATOR_TARGETS[class_names]
	missing_targets = setdiff(class_names, names(EDI_SIMPLE_ESTIMATOR_TARGETS))
	if (length(missing_targets) > 0L) {
		stop(sprintf(
			"Simple estimator class(es) are missing target metadata: %s",
			paste(missing_targets, collapse = ", ")
		), call. = FALSE)
	}
	families = vapply(targets, function(target) target$family, character(1L))
	list(
		simple_mean_difference = sort(class_names[families == "simple_mean_difference"]),
		wilcoxon_rank = sort(class_names[families == "wilcoxon_rank"])
	)
}

build_simple_estimator_behavior_record = function(name) {
	target = EDI_SIMPLE_ESTIMATOR_TARGETS[[name]]
	if (is.null(target)) {
		stop(sprintf("%s is not a registered simple estimator migration target.", name), call. = FALSE)
	}
	metadata = get_inference_class_metadata(name)
	private_owners = inference_private_owner_names(name)
	current_public_methods = inference_public_method_names(name)
	current_optional_methods = sort(unique(intersect(
		current_public_methods,
		inference_optional_method_names_for_capabilities(c(
			"randomization_test",
			"randomization_ci",
			"nonparametric_bootstrap",
			"randomization_bootstrap",
			# 2026-08-19 (inference_suite_inspect.md audit): added when
			# RandomizationBootstrapCI was given its own
			# "randomization_bootstrap_ci" capability (previously
			# character()) -- compute_rand_bootstrap_confidence_interval
			# was always genuinely present on every class transitively
			# composing BayesianBootstrap (which depends on
			# RandomizationBootstrapCI), but this whitelist had no
			# capability key to recognize it as accounted-for optional
			# surface until now.
			"randomization_bootstrap_ci",
			"bayesian_bootstrap",
			"jackknife",
			"wald",
			"asymptotic_inference",
			"likelihood_tests",
			"parametric_likelihood_bootstrap"
		))
	)))
	intentional_methods = inference_optional_method_names_for_capabilities(target$intentional_capabilities)
	list(
		name = name,
		family = target$family,
		current_parent = metadata$parent,
		current_effective_components = get_effective_components(name),
		current_effective_capabilities = get_effective_capabilities(name),
		current_public_methods = current_public_methods,
		current_public_optional_methods = current_optional_methods,
		private_owner_names = names(private_owners),
		duplicate_private_owner_names = names(private_owners[vapply(private_owners, length, integer(1L)) > 1L]),
		migration_status = target$migration_status %||% "pending",
		migration_evidence = target$migration_evidence %||% character(),
		target_parent = "Inference",
		target_components = target$target_components,
		intentional_capabilities = target$intentional_capabilities,
		intentional_public_methods = intentional_methods,
		legacy_optional_surface = setdiff(current_optional_methods, c(intentional_methods, "get_supported_testing_types", "set_testing_type")),
		notes = target$notes
	)
}

simple_estimator_behavior_manifest = function() {
	stats::setNames(lapply(EDI_SIMPLE_ESTIMATOR_CLASS_NAMES, build_simple_estimator_behavior_record), EDI_SIMPLE_ESTIMATOR_CLASS_NAMES)
}

simple_estimator_migration_counts = function(manifest = simple_estimator_behavior_manifest()) {
	families = sort(unique(vapply(manifest, function(record) record$family, character(1L))))
	do.call(rbind, lapply(families, function(family) {
		records = Filter(function(record) identical(record$family, family), manifest)
		data.frame(
			family = family,
			total = length(records),
			migrated = sum(vapply(records, function(record) identical(record$migration_status, "migrated"), logical(1L))),
			pending = sum(vapply(records, function(record) !identical(record$migration_status, "migrated"), logical(1L))),
			stringsAsFactors = FALSE
		)
	}))
}

mark_simple_estimator_classes_migrated = function(class_names = EDI_SIMPLE_ESTIMATOR_CLASS_NAMES) {
	for (name in class_names) {
		target = EDI_SIMPLE_ESTIMATOR_TARGETS[[name]]
		if (is.null(target)) {
			stop(sprintf("%s is not a registered simple-estimator migration target.", name), call. = FALSE)
		}
		if (!identical(target$migration_status %||% "pending", "migrated")) next
		missing_evidence = setdiff(
			EDI_NO_LIKELIHOOD_MIGRATION_REQUIRED_EVIDENCE,
			target$migration_evidence %||% character()
		)
		if (length(missing_evidence) > 0L) {
			stop(sprintf(
				"%s cannot be marked migrated: missing no-likelihood migration evidence: %s",
				name,
				paste(missing_evidence, collapse = ", ")
			), call. = FALSE)
		}
		record = build_simple_estimator_behavior_record(name)
		if (length(record$legacy_optional_surface) > 0L) {
			stop(sprintf(
				"%s cannot be marked migrated: legacy optional public method(s) remain: %s",
				name,
				paste(record$legacy_optional_surface, collapse = ", ")
			), call. = FALSE)
		}
		mark_inference_class_migrated(
			name,
			public_method_names = record$current_public_optional_methods
		)
	}
	invisible(inference_hierarchy_migration_manifest_as_list()[class_names])
}

quasi_robust_concrete_class_names = function(manifest = inference_hierarchy_migration_manifest_as_list()) {
	sort(names(Filter(function(record) {
		identical(record$current_likelihood_tier, "quasi") && !isTRUE(record$current_abstract)
	}, manifest)))
}

quasi_robust_behavior_groups = function(class_names = EDI_QUASI_ROBUST_CLASS_NAMES) {
	targets = EDI_QUASI_ROBUST_TARGETS[class_names]
	missing_targets = setdiff(class_names, names(EDI_QUASI_ROBUST_TARGETS))
	if (length(missing_targets) > 0L) {
		stop(sprintf(
			"Quasi/robust class(es) are missing target metadata: %s",
			paste(missing_targets, collapse = ", ")
		), call. = FALSE)
	}
	behaviors = sort(unique(unlist(lapply(targets, `[[`, "behavior"), use.names = FALSE)))
	stats::setNames(lapply(behaviors, function(behavior) {
		sort(names(Filter(function(target) behavior %in% target$behavior, targets)))
	}), behaviors)
}

build_quasi_robust_behavior_record = function(name) {
	target = EDI_QUASI_ROBUST_TARGETS[[name]]
	if (is.null(target)) {
		stop(sprintf("%s is not a registered quasi/robust migration target.", name), call. = FALSE)
	}
	metadata = get_inference_class_metadata(name)
	list(
		name = name,
		estimator_family = target$estimator_family,
		behavior = target$behavior,
		current_parent = metadata$parent,
		current_effective_components = get_effective_components(name),
		current_effective_capabilities = get_effective_capabilities(name),
		current_likelihood_tier = metadata$likelihood_tier,
		target_parent = "Inference",
		target_likelihood_tier = "quasi",
		composite_likelihood_tests_component = isTRUE(target$composite_likelihood_tests_component),
		composite_likelihood_public_methods = target$composite_likelihood_public_methods %||% character(),
		notes = target$notes
	)
}

quasi_robust_behavior_manifest = function() {
	manifest_names = quasi_robust_concrete_class_names()
	missing_targets = setdiff(manifest_names, names(EDI_QUASI_ROBUST_TARGETS))
	extra_targets = setdiff(names(EDI_QUASI_ROBUST_TARGETS), manifest_names)
	if (length(missing_targets) > 0L || length(extra_targets) > 0L) {
		stop(sprintf(
			"Quasi/robust migration target mismatch. Missing target(s): %s. Extra target(s): %s.",
			paste(missing_targets, collapse = ", "),
			paste(extra_targets, collapse = ", ")
		), call. = FALSE)
	}
	stats::setNames(lapply(EDI_QUASI_ROBUST_CLASS_NAMES, build_quasi_robust_behavior_record), EDI_QUASI_ROBUST_CLASS_NAMES)
}

	quasi_robust_behavior_counts = function(manifest = quasi_robust_behavior_manifest()) {
		groups = quasi_robust_behavior_groups(names(manifest))
		do.call(rbind, lapply(names(groups), function(behavior) {
			data.frame(
				behavior = behavior,
				class_count = length(groups[[behavior]]),
				stringsAsFactors = FALSE
			)
		}))
	}

	partial_likelihood_concrete_class_names = function(manifest = inference_hierarchy_migration_manifest_as_list()) {
		sort(names(Filter(function(record) {
			identical(record$current_likelihood_tier, "partial") && !isTRUE(record$current_abstract)
		}, manifest)))
	}

	partial_likelihood_behavior_groups = function(class_names = EDI_PARTIAL_LIKELIHOOD_CLASS_NAMES) {
		targets = EDI_PARTIAL_LIKELIHOOD_TARGETS[class_names]
		missing_targets = setdiff(class_names, names(EDI_PARTIAL_LIKELIHOOD_TARGETS))
		if (length(missing_targets) > 0L) {
			stop(sprintf(
				"Partial-likelihood class(es) are missing target metadata: %s",
				paste(missing_targets, collapse = ", ")
			), call. = FALSE)
		}
		behaviors = sort(unique(unlist(lapply(targets, `[[`, "behavior"), use.names = FALSE)))
		stats::setNames(lapply(behaviors, function(behavior) {
			sort(names(Filter(function(target) behavior %in% target$behavior, targets)))
		}), behaviors)
	}

	partial_likelihood_component_family_groups = function(class_names = EDI_PARTIAL_LIKELIHOOD_CLASS_NAMES) {
		targets = EDI_PARTIAL_LIKELIHOOD_TARGETS[class_names]
		missing_targets = setdiff(class_names, names(EDI_PARTIAL_LIKELIHOOD_TARGETS))
		if (length(missing_targets) > 0L) {
			stop(sprintf(
				"Partial-likelihood class(es) are missing target metadata: %s",
				paste(missing_targets, collapse = ", ")
			), call. = FALSE)
		}
		component_families = sort(unique(vapply(targets, `[[`, character(1L), "component_family")))
		stats::setNames(lapply(component_families, function(component_family) {
			sort(names(Filter(function(target) identical(target$component_family, component_family), targets)))
		}), component_families)
	}

	build_partial_likelihood_behavior_record = function(name) {
		target = EDI_PARTIAL_LIKELIHOOD_TARGETS[[name]]
		if (is.null(target)) {
			stop(sprintf("%s is not a registered partial-likelihood migration target.", name), call. = FALSE)
		}
		metadata = get_inference_class_metadata(name)
		target_components = if (length(target$target_direct_components %||% character()) > 0L) {
			resolve_component_dependencies(target$target_direct_components)
		} else {
			character()
		}
		current_capabilities = get_effective_capabilities(name)
		target_capabilities = unique(as.character(unlist(lapply(target_components, function(component_name) {
			get_inference_component(component_name)$provides_capabilities
		}), use.names = FALSE)))
		has_null_simulator = "simulate_under_lik_null" %in% names(inference_private_owner_names(name))
		list(
			name = name,
			estimator_family = target$estimator_family,
			behavior = target$behavior,
			component_family = target$component_family,
			target_direct_components = target$target_direct_components %||% character(),
			target_components = target_components,
			current_parent = metadata$parent,
			current_effective_components = get_effective_components(name),
			current_effective_capabilities = current_capabilities,
			current_likelihood_tier = metadata$likelihood_tier,
			target_parent = "Inference",
			target_likelihood_tier = "partial",
			target_effective_capabilities = target_capabilities,
			provides_parametric_likelihood_bootstrap = "parametric_likelihood_bootstrap" %in% current_capabilities,
			target_provides_parametric_likelihood_bootstrap = "parametric_likelihood_bootstrap" %in% target_capabilities,
			has_null_simulator = has_null_simulator,
			notes = target$notes
		)
	}

	partial_likelihood_parametric_bootstrap_violations = function(manifest = partial_likelihood_behavior_manifest()) {
		records = Filter(function(record) {
			(isTRUE(record$provides_parametric_likelihood_bootstrap) ||
				isTRUE(record$target_provides_parametric_likelihood_bootstrap)) &&
				!isTRUE(record$has_null_simulator)
		}, manifest)
		if (length(records) == 0L) {
			return(data.frame(
				name = character(),
				current_provides_parametric_likelihood_bootstrap = logical(),
				target_provides_parametric_likelihood_bootstrap = logical(),
				has_null_simulator = logical(),
				stringsAsFactors = FALSE
			))
		}
		do.call(rbind, lapply(records, function(record) {
			data.frame(
				name = record$name,
				current_provides_parametric_likelihood_bootstrap = isTRUE(record$provides_parametric_likelihood_bootstrap),
				target_provides_parametric_likelihood_bootstrap = isTRUE(record$target_provides_parametric_likelihood_bootstrap),
				has_null_simulator = isTRUE(record$has_null_simulator),
				stringsAsFactors = FALSE
			)
		}))
	}

	partial_likelihood_behavior_manifest = function() {
		manifest_names = partial_likelihood_concrete_class_names()
		missing_targets = setdiff(manifest_names, names(EDI_PARTIAL_LIKELIHOOD_TARGETS))
		extra_targets = setdiff(names(EDI_PARTIAL_LIKELIHOOD_TARGETS), manifest_names)
		if (length(missing_targets) > 0L || length(extra_targets) > 0L) {
			stop(sprintf(
				"Partial-likelihood migration target mismatch. Missing target(s): %s. Extra target(s): %s.",
				paste(missing_targets, collapse = ", "),
				paste(extra_targets, collapse = ", ")
			), call. = FALSE)
		}
		stats::setNames(lapply(EDI_PARTIAL_LIKELIHOOD_CLASS_NAMES, build_partial_likelihood_behavior_record), EDI_PARTIAL_LIKELIHOOD_CLASS_NAMES)
	}

	partial_likelihood_behavior_counts = function(manifest = partial_likelihood_behavior_manifest()) {
		groups = partial_likelihood_behavior_groups(names(manifest))
		do.call(rbind, lapply(names(groups), function(behavior) {
			data.frame(
				behavior = behavior,
				class_count = length(groups[[behavior]]),
				stringsAsFactors = FALSE
			)
		}))
	}

	full_likelihood_concrete_class_names = function(manifest = inference_hierarchy_migration_manifest_as_list()) {
		sort(names(Filter(function(record) {
			identical(record$current_likelihood_tier, "full") && !isTRUE(record$current_abstract)
		}, manifest)))
	}

	full_likelihood_family = function(record) {
		response_types = record$current_response_types %||% character()
		if ("continuous" %in% response_types) {
			return("glm")
		}
		for (family in c("count", "ordinal", "incidence", "proportion", "survival")) {
			if (family %in% response_types) {
				return(family)
			}
		}
		"other"
	}

	full_likelihood_behavior_groups = function(class_names = full_likelihood_concrete_class_names()) {
		manifest = inference_hierarchy_migration_manifest_as_list()[class_names]
		missing_records = class_names[!vapply(manifest, Negate(is.null), logical(1L))]
		if (length(missing_records) > 0L) {
			stop(sprintf(
				"Full-likelihood class(es) are missing migration metadata: %s",
				paste(missing_records, collapse = ", ")
			), call. = FALSE)
		}
		groups = list(
			glm = character(),
			count = character(),
			ordinal = character(),
			incidence = character(),
			proportion = character(),
			survival = character(),
			kk_or_ivwc = character(),
			non_kk = character()
		)
		for (record in manifest) {
			family = full_likelihood_family(record)
			groups[[family]] = c(groups[[family]], record$name)
			if (is_kk_inference_migration_record(record)) {
				groups$kk_or_ivwc = c(groups$kk_or_ivwc, record$name)
			} else {
				groups$non_kk = c(groups$non_kk, record$name)
			}
		}
		lapply(groups, sort)
	}

	build_full_likelihood_behavior_record = function(name) {
		metadata = get_inference_class_metadata(name)
		if (!identical(metadata$likelihood_tier, "full") || isTRUE(metadata$abstract)) {
			stop(sprintf("%s is not a concrete full-likelihood inference class.", name), call. = FALSE)
		}
		migration_record = get_inference_hierarchy_migration_record(name)
		list(
			name = name,
			family = full_likelihood_family(migration_record),
			kk_status = if (is_kk_inference_migration_record(migration_record)) "KK_or_IVWC" else "non_KK",
			current_parent = metadata$parent,
			current_effective_components = get_effective_components(name),
			current_effective_capabilities = get_effective_capabilities(name),
			current_likelihood_tier = metadata$likelihood_tier,
			current_response_types = metadata$response_types,
			target_parent = "Inference",
			target_likelihood_tier = "full"
		)
	}

	full_likelihood_behavior_manifest = function() {
		class_names = full_likelihood_concrete_class_names()
		stats::setNames(lapply(class_names, build_full_likelihood_behavior_record), class_names)
	}

	full_likelihood_behavior_counts = function(manifest = full_likelihood_behavior_manifest()) {
		families = sort(unique(vapply(manifest, function(record) record$family, character(1L))))
		family_counts = do.call(rbind, lapply(families, function(family) {
			records = Filter(function(record) identical(record$family, family), manifest)
			data.frame(
				group = family,
				class_count = length(records),
				stringsAsFactors = FALSE
			)
		}))
		kk_counts = do.call(rbind, lapply(c("KK_or_IVWC", "non_KK"), function(kk_status) {
			records = Filter(function(record) identical(record$kk_status, kk_status), manifest)
			data.frame(
				group = kk_status,
				class_count = length(records),
				stringsAsFactors = FALSE
			)
		}))
		rbind(family_counts, kk_counts)
	}

	custom_randomization_direct_host_names = function(registry = inference_class_registry_as_list()) {
	direct_inference_rand_children = names(Filter(function(metadata) {
		identical(metadata$parent, "InferenceRand") && !isTRUE(metadata$abstract)
	}, registry))
	sort(direct_inference_rand_children)
}

custom_randomization_host_names = function() {
	sort(names(EDI_CUSTOM_RANDOMIZATION_TARGETS))
}

custom_randomization_host_groups = function(registry = inference_class_registry_as_list()) {
	direct_hosts = custom_randomization_direct_host_names(registry)
	missing_targets = setdiff(direct_hosts, names(EDI_CUSTOM_RANDOMIZATION_TARGETS))
	if (length(missing_targets) > 0L) {
		stop(sprintf(
			"Custom randomization host(s) are missing target metadata: %s",
			paste(missing_targets, collapse = ", ")
		), call. = FALSE)
	}
	hosts = custom_randomization_host_names()
	targets = EDI_CUSTOM_RANDOMIZATION_TARGETS[hosts]
	host_kinds = vapply(targets, function(target) target$host_kind %||% "concrete_package_estimator", character(1L))
	list(
		extension_bases = sort(hosts[host_kinds == "extension_base"]),
		concrete_package_estimators = sort(hosts[host_kinds == "concrete_package_estimator"])
	)
}

build_custom_randomization_behavior_record = function(name) {
	target = EDI_CUSTOM_RANDOMIZATION_TARGETS[[name]]
	if (is.null(target)) {
		stop(sprintf("%s is not a registered custom randomization host.", name), call. = FALSE)
	}
	metadata = get_inference_class_metadata(name)
	current_public_methods = inference_public_method_names(name)
	current_optional_methods = sort(unique(intersect(
		current_public_methods,
		inference_optional_method_names_for_capabilities(c(
			"randomization_test",
			"randomization_ci",
			"randomization_bootstrap",
			"nonparametric_bootstrap",
			"bayesian_bootstrap",
			"jackknife"
		))
	)))
	intentional_methods = inference_optional_method_names_for_capabilities(target$intentional_capabilities)
	list(
		name = name,
		host_kind = target$host_kind,
		current_parent = metadata$parent,
		target_parent = target$target_parent,
		target_components = target$target_components,
		class_owned_capabilities = target$class_owned_capabilities,
		intentional_capabilities = unique(c(target$intentional_capabilities, target$class_owned_capabilities)),
		migration_status = target$migration_status %||% "pending",
		migration_evidence = target$migration_evidence %||% character(),
		current_public_optional_methods = current_optional_methods,
		intentional_public_methods = intentional_methods,
		legacy_optional_surface = setdiff(current_optional_methods, intentional_methods),
		notes = target$notes
	)
}

custom_randomization_behavior_manifest = function() {
	hosts = custom_randomization_host_names()
	stats::setNames(lapply(hosts, build_custom_randomization_behavior_record), hosts)
}

mark_custom_randomization_classes_migrated = function(class_names = custom_randomization_host_names()) {
	required_evidence = c("method_snapshot", "golden_randomization")
	for (name in class_names) {
		target = EDI_CUSTOM_RANDOMIZATION_TARGETS[[name]]
		if (is.null(target)) {
			stop(sprintf("%s is not a registered custom randomization host.", name), call. = FALSE)
		}
		if (!identical(target$migration_status %||% "pending", "migrated")) next
		missing_evidence = setdiff(required_evidence, target$migration_evidence %||% character())
		if (length(missing_evidence) > 0L) {
			stop(sprintf(
				"%s cannot be marked migrated: missing custom-randomization migration evidence: %s",
				name,
				paste(missing_evidence, collapse = ", ")
			), call. = FALSE)
		}
		record = build_custom_randomization_behavior_record(name)
		if (length(record$legacy_optional_surface) > 0L) {
			stop(sprintf(
				"%s cannot be marked migrated: legacy optional public method(s) remain: %s",
				name,
				paste(record$legacy_optional_surface, collapse = ", ")
			), call. = FALSE)
		}
		mark_inference_class_migrated(
			name,
			public_method_names = record$current_public_optional_methods
		)
	}
	invisible(inference_hierarchy_migration_manifest_as_list()[class_names])
}

clear_inference_class_registry = function() {
	rm(list = ls(EDI_INFERENCE_CLASS_REGISTRY), envir = EDI_INFERENCE_CLASS_REGISTRY)
	clear_inference_effective_metadata_cache()
	invisible(TRUE)
}

# The metadata and components a class was declared with by define_inference_class(), or
# NULL for a class built another way (plain R6Class, or a generator from an older build).
inference_class_declaration = function(generator) {
	d = tryCatch(generator$edi_declaration, error = function(e) NULL)
	if (is.list(d)) d else NULL
}

populate_inference_class_registry = function(ns = environment(populate_inference_class_registry)) {
	clear_inference_class_registry()
	all_names = sort(ls(ns))
	for (name in all_names) {
		obj = get(name, envir = ns)
		if (!is_inference_r6_generator(obj)) next
		if (!identical(obj$classname, name)) next
		parent_gen = obj$get_inherit()
		parent_name = if (is.null(parent_gen)) NULL else parent_gen$classname
		# What define_inference_class() was given wins; the name rules below are the
		# fallback for classes not built with the factory (see inference_class_declaration()).
		declaration = inference_class_declaration(obj)
		declared = declaration$metadata %||% list()
		register_inference_class(
			name = name,
			parent = parent_name,
			metadata = c(list(
				abstract = infer_inference_abstract(name),
				# NA sentinel: getNamespaceExports("EDI") is unreliable this early in the
				# sourcing sequence (see get_inference_class_metadata()'s note); resolved
				# lazily on read instead of computed here.
				exported = NA,
				response_types = declared$response_types %||% infer_inference_response_types(name),
				design_families = "all",
				compatibility = always_compatible_inference_metadata,
				likelihood_tier = declared$likelihood_tier %||% infer_inference_likelihood_tier(name),
				required_packages = infer_inference_required_packages(name),
				capabilities = unique(c(as.character(declared$capabilities %||% character()),
					EDI_INFERENCE_CLASS_CAPABILITIES[[name]] %||% character())),
				excluded_capabilities = unique(c(
					EDI_INFERENCE_LEGACY_EXCLUDED_CAPABILITIES[[name]] %||% character(),
					EDI_INFERENCE_EXCLUDED_CAPABILITIES[[name]] %||% character()
				)),
				supports_general_censoring = infer_inference_supports_general_censoring(obj),
				requires_blocking_design = infer_inference_requires_blocking_design(obj),
				requires_even_allocation = infer_inference_requires_even_allocation(obj),
				requires_kk_matching_design = infer_inference_requires_kk_matching_design(name),
				supports_additive_delta_shift = declared$supports_additive_delta_shift %||%
					(name %in% EDI_INFERENCE_ADDITIVE_DELTA_SHIFT_CLASSES),
				design_compatibility_reason = infer_inference_design_compatibility_reason_fn(obj),
				# NULL: derived from the capabilities (get_inference_class_estimate_types()).
				estimate_types = declared$estimate_types,
				estimand = infer_inference_estimand_type(obj, name),
				adjusts_for_covariates = infer_inference_adjusts_for_covariates(name),
				likelihood_concave = infer_inference_likelihood_concave(name),
				# v1.1.0-TODO-313: what each information hook returns (EDI_INFERENCE_INFORMATION_PROVENANCE)
				information_provenance = infer_inference_information_provenance(name)
			),
				# mle_nonexistence, boundary_parameters, parameter_layout, derivatives,
				# nonregular_points (see EDI_INFERENCE_LIKELIHOOD_PROPERTIES).
				infer_inference_likelihood_properties(name),
				# robust_se_current, hc_types_supported, hc_types_applicable,
				# cr_types_applicable, hc_note, cr_types_supported, sandwich_fit, wald_nuisance_supported
				# (see EDI_INFERENCE_ROBUST_SE_PROPERTIES).
				infer_inference_robust_se_properties(name)
			),
			direct_components = if (is.null(declaration)) infer_inference_direct_components(name) else declaration$components
		)
	}
	validate_inference_class_registry()
	populate_inference_hierarchy_migration_manifest()
	mark_custom_randomization_classes_migrated()
	mark_simple_estimator_classes_migrated()
	# Opt-in strict gate (EDI_REQUIRE_SHALLOW_INFERENCE_HIERARCHY, enabled
	# for every normal test run via tests/testthat/setup-shallow-hierarchy.R
	# since 2026-08-21): errors at registry-population time if any concrete
	# class descends through an algorithmic compatibility base. A no-op
	# unless the env var is set, so plain library(EDI) loads are unaffected.
	assert_shallow_inference_hierarchy_complete()
	invisible(EDI_INFERENCE_CLASS_REGISTRY)
}

# ---- Likelihood-test variance per class and test (v1.1.0-TODO-294 plan TODO-25) ----------------------------------
# DECISION-v1.1.0-TODO-294d: edi_asymp(variance = "auto") resolves to "robust" per class and per test once the robust
# test exists and passed the small-n calibration gate, else "model". One entry per class whose likelihood tests have
# a robust (sandwich) form through the v1.1.0-TODO-174 machinery (per-unit scores at the null fit, Kent 1982 /
# Boos 1992):
#   robust_tests                 the tests that accept edi_asymp(variance = "robust") ("score", "lik_ratio"; "gradient"
#                                only where the 1.0.x robust gradient already shipped: the robust gradient test is
#                                planned for v1.2.0, v1.2.0-TODO-272, so new classes do not offer it)
#   likelihood_variance_default  per test, what variance = "auto" resolves to (a test not named resolves to "model")
#   variance_default_reason      per test, why it is "model" (or "robust"): the calibration result or the ruling
# The Bartlett-corrected LR stays model-based everywhere (likrat_correction_bartlett.md TODO-8). A class not listed
# here falls back to its class-support declaration (likelihood_test_variances / likelihood_test_variance_default).
edi_lik_variance_props = function(robust_tests, score = "model", lik_ratio = "model", gradient = "model", reason = NULL) {
	d = c(score = score, lik_ratio = lik_ratio, gradient = gradient)
	stopifnot(all(d %in% c("model", "robust")), all(robust_tests %in% names(d)), all(names(d)[d == "robust"] %in% robust_tests))
	list(robust_tests = robust_tests, likelihood_variance_default = d, variance_default_reason = reason %||% character())
}
EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES = local({
	sl = c("score", "lik_ratio")
	not_run = "the robust form exists (edi_asymp(variance = \"robust\")) but has not passed the small-n calibration gate yet"
	grad = "the robust gradient test is planned for v1.2.0"
	pending = c(score = not_run, lik_ratio = not_run, gradient = grad)
	props = list(
		# DECISION-v1.1.0-TODO-174 (owner, 2026-11-26): robust by default for all three tests (1.0.x behaviour).
		InferenceCountHurdlePoisson = edi_lik_variance_props(c("score", "lik_ratio", "gradient"), "robust", "robust", "robust",
			reason = c(score = "robust by default, as in EDI 1.0.x", lik_ratio = "robust by default, as in EDI 1.0.x",
				gradient = "robust by default, as in EDI 1.0.x")),
		InferenceCountZeroInflatedPoisson = edi_lik_variance_props(c("score", "lik_ratio", "gradient"), reason = pending),
		InferenceCountHurdleNegBin = edi_lik_variance_props(sl, reason = pending),
		InferencePropBetaRegr = edi_lik_variance_props(sl, reason = pending),
		InferencePropZeroOneInflatedBetaRegr = edi_lik_variance_props(sl, reason = pending),
		InferenceOrdinalPropOddsRegr = edi_lik_variance_props(sl, reason = pending),
		InferenceOrdinalOrderedProbitRegr = edi_lik_variance_props(sl, reason = pending),
		InferenceOrdinalCauchitRegr = edi_lik_variance_props(sl, reason = pending),
		InferenceOrdinalCloglogRegr = edi_lik_variance_props(sl, reason = pending),
		InferenceOrdinalAdjCatLogitRegr = edi_lik_variance_props(sl, reason = pending),
		InferenceOrdinalContRatioRegr = edi_lik_variance_props(sl, reason = pending),
		InferenceOrdinalStereotypeLogitRegr = edi_lik_variance_props(sl, reason = pending),
		InferenceSurvivalWeibullRegr = edi_lik_variance_props(sl, reason = pending),
		InferenceSurvivalCoxPHRegr = edi_lik_variance_props(sl, reason = pending),
		InferenceSurvivalStratCoxPHRegr = edi_lik_variance_props(sl, reason = pending)
	)
	# ---- Step B (v1.1.0-TODO-294 plan TODO-25, flip 3 of unified-API Phase 5, DECISION-v1.1.0-TODO-299ar): the
	# calibration gate, run 2026-12-16 (R/dev_tests/calibration/robust_likelihood_variance_calibration.R: null size
	# at n = 50 and 200, ~ 1 and ~ ., the calibration study's DGPs, DesignFixedBernoulli, 784-1672 replicates per cell,
	# MC SE <= 0.008; gate: one-sided 95% Clopper-Pearson lower bound <= the study's level, 0.10 at n = 50 and 0.0625
	# at n = 200). Every robust score and LR cell of these classes passed (robust size 0.011-0.077), so
	# variance = "auto" resolves to "robust" for both; the gradient stays "model" (robust gradient: v1.2.0), except
	# ZIP's (below).
	passed = "robust score / LR passed the small-n calibration gate"
	for (cl in setdiff(names(props), "InferenceCountHurdlePoisson")) {
		props[[cl]]$likelihood_variance_default[c("score", "lik_ratio")] = "robust"
		props[[cl]]$variance_default_reason[c("score", "lik_ratio")] = passed
	}
	# v1.1.0-TODO-337 (2026-12-23): ZIP's Kent-scaled gradient (shipped in 1.0.x) is robust by default too, as hurdle
	# Poisson's is. Model-based, it rejected 0.86-0.88 of true nulls on real overdispersed counts (hnp::cbb, n = 192;
	# robust 0.047-0.055, coverage 0.96) and 0.15-0.18 on the study's ZIP data under ~ 1 (robust 0.040-0.053).
	props$InferenceCountZeroInflatedPoisson$likelihood_variance_default[["gradient"]] = "robust"
	props$InferenceCountZeroInflatedPoisson$variance_default_reason[["gradient"]] =
		"robust gradient passed the calibration check on simulated and real count data"
	# v1.1.0-TODO-25 (2026-12-18): ZINB gains the robust score / LR (zinb_score_contributions_cpp()), added after
	# the step-B loop so that "auto" stays "model" until its own default flip; NA (ridge-limit or degenerate) robust
	# p-values fall back to the model-based ones (DECISION-v1.1.0-TODO-294af still open).
	props$InferenceCountZeroInflatedNegBin = edi_lik_variance_props(sl, reason = c(score =
		"the robust form exists (edi_asymp(variance = \"robust\")); its default awaits the small-n calibration gate",
		lik_ratio = "the robust form exists (edi_asymp(variance = \"robust\")); its default awaits the small-n calibration gate",
		gradient = grad))
	# v1.1.0-TODO-25 (2026-12-18): the random-effects classes gain the robust score / LR from per-cluster scores (the
	# Wald CR sandwich's parts at the null fit, edi_robust_cluster_pieces()); "auto" stays "model": their rules for the
	# variance-component row and CR1's n are DECISION-v1.1.0-TODO-294am / -294aq (pending), and no calibration gate ran.
	re_reason = "the robust form exists (edi_asymp(variance = \"robust\"), per-cluster scores); its default awaits the small-n calibration gate"
	for (cl in c("InferenceCountKKGLMM", "InferenceOrdinalKKGLMM", "InferenceContinKKGLMM", "InferencePropKKGLMM",
		"InferenceSurvivalGLMMWeibullFrailtyNormalOneLik", "InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik"))
		props[[cl]] = edi_lik_variance_props(sl, reason = c(score = re_reason, lik_ratio = re_reason, gradient = grad))
	props
})

#' The likelihood-test variance entry of an object or class vector (the first class in `cls` that has one), else NULL.
#' @keywords internal
#' @noRd
edi_lik_variance_entry = function(cls) {
	if (R6::is.R6(cls)) cls = class(cls)
	for (cl in as.character(cls)) {
		e = EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES[[cl]]
		if (!is.null(e)) return(e)
	}
	NULL
}

populate_inference_component_registry()
populate_inference_class_registry()
