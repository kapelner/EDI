# v1.1.0-TODO-299 (unified_procedure_api.md §4b, DECISION-v1.1.0-TODO-299a / 299k), Phase 3 item C: the
# class files that override the bootstrap p-value / interval methods (the four g-computation classes, the
# zero-augmented Poisson classes, Weibull, dependent censoring, the KM difference and the proportion
# g-computation class) pass `alternative` and the resampling scheme (`resample`, 1.0.x bootstrap_type)
# through to the shared implementation, so the verbs no longer refuse those combinations for them:
# - one-sided p-values in both directions, with direction consistency and the tail-count duality of
#   the shared implementation (p_greater + p_less = 1 + (1 + ties) / (1 + B));
# - a ratio estimand's symmetric m-out-of-n / subsampling p-value stays refused one-sided;
# - a non-default `resample` runs on a blocking design, and the two-sided values equal the old methods;
# - the risk-ratio g-computation classes' Bayesian-bootstrap CI types come from the family vocabulary.

library(testthat)

co_object = function(class_name, design_kind = NULL, response_type = NULL) {
	inf = if (is.null(design_kind)) unified_api_fixture_object(class_name, response_type) else {
		gen = get(class_name, envir = asNamespace("EDI"))
		x = suppressWarnings(suppressMessages(gen$new(unified_api_fixture_design(response_type, design_kind))))
		x$num_cores = 1L
		x
	}
	inf$set_seed(20261206L)
	inf
}

co_pvals = function(inf, proc, delta) {
	vapply(c("two.sided", "greater", "less"), function(a)
		as.numeric(suppressWarnings(inf$compute_pval(procedure = proc, delta = delta, alternative = a))), numeric(1))
}

co_expect_refused_one_sided = function(expr) {
	err = tryCatch(expr, error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_match(conditionMessage(err), "one_sided_not_supported", fixed = TRUE)
}

# Direction consistency and the tail-count duality for one class and one signed procedure (plan §4b).
co_check_one_sided = function(inf, proc, label) {
	est = as.numeric(inf$compute_estimate())[1L]
	draws = suppressWarnings(as.numeric(inf$compute_ci(procedure = proc, alpha = 0.2)))
	half = if (all(is.finite(draws))) diff(range(draws)) else abs(est) / 2 + 0.1
	lo = co_pvals(inf, proc, est - 1.5 * half)
	hi = co_pvals(inf, proc, est + 1.5 * half)
	expect_true(all(is.finite(c(lo, hi))), label = label)
	expect_lt(lo[["greater"]], 0.5, label = paste(label, "p_greater, delta below"))
	expect_gt(lo[["less"]], 0.5, label = paste(label, "p_less, delta below"))
	expect_lt(hi[["less"]], 0.5, label = paste(label, "p_less, delta above"))
	expect_gt(hi[["greater"]], 0.5, label = paste(label, "p_greater, delta above"))
	expect_lt(lo[["greater"]], hi[["greater"]], label = paste(label, "p_greater increases with delta"))
	expect_gt(lo[["less"]], hi[["less"]], label = paste(label, "p_less decreases with delta"))
	step = 1 / (as.numeric(proc$args$B) + 1)
	for (p in list(lo, hi)) {
		expect_gte(p[["greater"]] + p[["less"]], 1 + step - 1e-12, label = paste(label, "tail sum"))
		expect_lte(p[["greater"]] + p[["less"]], 1 + 4 * step, label = paste(label, "tail sum"))
	}
}

co_pct = function(B = 99L) edi_bootstrap(type = "percentile", B = B)
co_bayes = function(B = 99L) edi_bootstrap(weights = "bayesian", type = "percentile", B = B)

test_that("the class overrides now take `alternative` (p-values) and `bootstrap_type` (where the sampler takes it)", {
	# v1.1.0-TODO-299 Phase 4: what an implementation takes is declared (method_defaults, keyed by procedure key)
	takes = function(cl, method, arg) {
		EDI:::edi_unified_procedure_takes(EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]], EDI:::edi_procedure_key_of_legacy(method), arg)
	}
	for (cl in c("InferenceIncidGCompRiskDiff", "InferenceIncidGCompRiskRatio", "InferenceCountZeroInflatedPoisson", "InferenceCountHurdlePoisson")) {
		expect_true(takes(cl, "compute_bootstrap_two_sided_pval", "alternative"), label = cl)
		expect_true(takes(cl, "compute_bootstrap_two_sided_pval", "bootstrap_type"), label = cl)
		expect_true(takes(cl, "compute_bootstrap_confidence_interval", "bootstrap_type"), label = cl)
		expect_true(takes(cl, "compute_bayesian_bootstrap_two_sided_pval", "alternative"), label = cl)
	}
	for (cl in c("InferenceIncidKKGCompRiskDiff", "InferenceIncidKKGCompRiskRatio", "InferenceSurvivalWeibullRegr", "InferenceSurvivalKMDiff")) {
		expect_true(takes(cl, "compute_bayesian_bootstrap_two_sided_pval", "alternative"), label = cl)
	}
	for (m in c("compute_m_out_of_n_bootstrap_two_sided_pval", "compute_subsampling_two_sided_pval")) {
		expect_true(takes("InferenceIncidGCompRiskDiff", m, "alternative"), label = m)
	}
	expect_true(takes("InferenceSurvivalDepCensTransformRegr", "compute_bootstrap_confidence_interval", "bootstrap_type"))
	expect_true(takes("InferencePropGCompMeanDiff", "compute_bootstrap_two_sided_pval", "alternative"))
	# its screened resampler resamples subjects only, so `resample` stays the design default there
	expect_false(takes("InferencePropGCompMeanDiff", "compute_bootstrap_two_sided_pval", "bootstrap_type"))
})

test_that("one-sided p-values of the g-computation risk difference: both directions, consistent, dual", {
	inf = co_object("InferenceIncidGCompRiskDiff")
	co_check_one_sided(inf, co_pct(), "gcomp RD percentile")
	co_check_one_sided(inf, co_bayes(), "gcomp RD Bayesian percentile")
	co_check_one_sided(inf, edi_bootstrap(m = "auto", B = 99L), "gcomp RD m-out-of-n")
	co_check_one_sided(inf, edi_subsampling(B = 99L), "gcomp RD subsampling")
})

test_that("one-sided p-values of the KK g-computation (Bayesian bootstrap) and the zero-augmented Poisson classes", {
	co_check_one_sided(co_object("InferenceIncidKKGCompRiskDiff"), co_bayes(), "KK gcomp RD Bayesian percentile")
	inf = co_object("InferenceCountZeroInflatedPoisson")
	co_check_one_sided(inf, co_pct(), "ZIP percentile")
	co_check_one_sided(inf, co_bayes(), "ZIP Bayesian percentile")
})

test_that("one-sided Bayesian-bootstrap p-values of Weibull and the KM difference, one-sided bootstrap of proportion g-computation", {
	co_check_one_sided(co_object("InferenceSurvivalWeibullRegr"), co_bayes(), "Weibull Bayesian percentile")
	co_check_one_sided(co_object("InferenceSurvivalKMDiff"), co_bayes(), "KM difference Bayesian percentile")
	co_check_one_sided(co_object("InferencePropGCompMeanDiff"), co_pct(), "proportion gcomp percentile")
})

test_that("the risk ratio's symmetric log-pivot m-out-of-n / subsampling p-values stay refused one-sided; its bootstrap ones run", {
	inf = co_object("InferenceIncidGCompRiskRatio")
	co_expect_refused_one_sided(inf$compute_pval(procedure = edi_bootstrap(m = "auto", B = 49L), alternative = "greater"))
	co_expect_refused_one_sided(inf$compute_pval(procedure = edi_subsampling(B = 49L), alternative = "less"))
	co_expect_refused_one_sided(edi_test_removed_method(inf, "compute_m_out_of_n_bootstrap_two_sided_pval")(B = 49L, alternative = "less", show_progress = FALSE))
	expect_true(is.finite(as.numeric(suppressWarnings(inf$compute_pval(procedure = co_pct(49L), alternative = "greater")))))
	expect_true(is.finite(as.numeric(suppressWarnings(inf$compute_pval(procedure = co_bayes(49L), alternative = "less")))))
	# the symmetric type is still refused one-sided, inside the shared method
	co_expect_refused_one_sided(inf$compute_pval(procedure = edi_bootstrap(type = "symmetric", B = 49L), alternative = "greater"))
})

test_that("a non-default resample now runs for the overriding classes on a blocking design", {
	runs = list(
		list("InferenceIncidGCompRiskDiff", "incidence", "pval", edi_bootstrap(type = "percentile", B = 49L, resample = "resample_blocks")),
		list("InferenceIncidGCompRiskDiff", "incidence", "ci", edi_bootstrap(type = "percentile", B = 49L, resample = "resample_blocks")),
		list("InferenceIncidGCompRiskRatio", "incidence", "ci", edi_bootstrap(type = "basic", B = 49L, resample = "resample_blocks")),
		list("InferenceCountZeroInflatedPoisson", "count", "pval", edi_bootstrap(type = "percentile", B = 49L, resample = "resample_blocks")),
		list("InferenceCountZeroInflatedPoisson", "count", "ci", edi_bootstrap(type = "percentile", B = 49L, resample = "resample_blocks")),
		list("InferenceSurvivalDepCensTransformRegr", "survival", "ci", edi_bootstrap(type = "percentile", B = 49L, resample = "resample_blocks")))
	for (r in runs) {
		inf = co_object(r[[1]], "blocking", r[[2]])
		label = paste(r[[1]], r[[3]])
		v = if (identical(r[[3]], "pval")) suppressWarnings(inf$compute_pval(procedure = r[[4]], alternative = "greater")) else
			suppressWarnings(inf$compute_ci(procedure = r[[4]]))
		expect_true(all(is.finite(as.numeric(v))), label = label)
		# and it is the old method's value with bootstrap_type
		old = co_object(r[[1]], "blocking", r[[2]])
		o = if (identical(r[[3]], "pval")) suppressWarnings(edi_test_removed_method(old, "compute_bootstrap_two_sided_pval")(delta = 0, B = 49L, type = r[[4]]$args$type,
				bootstrap_type = "resample_blocks", alternative = "greater", show_progress = FALSE)) else
			suppressWarnings(edi_test_removed_method(old, "compute_bootstrap_confidence_interval")(B = 49L, type = r[[4]]$args$type, bootstrap_type = "resample_blocks", show_progress = FALSE))
		expect_equal(as.numeric(v), as.numeric(o), tolerance = 1e-10, label = label)
	}
	# on a design without blocks the registry's predicate still refuses it
	inf = co_object("InferenceIncidGCompRiskDiff", "ibcrd", "incidence")
	err = tryCatch(inf$compute_ci(procedure = edi_bootstrap(B = 19L, resample = "resample_blocks")), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_match(conditionMessage(err), "blocking_design_resample_not_met", fixed = TRUE)
})

test_that("the two-sided values are unchanged: verb (alternative = two.sided) equals the old method without the new arguments", {
	cases = list(
		list("InferenceIncidGCompRiskDiff", co_pct(49L), "compute_bootstrap_two_sided_pval", list(type = "percentile")),
		list("InferenceIncidGCompRiskRatio", co_bayes(49L), "compute_bayesian_bootstrap_two_sided_pval", list(type = "percentile")),
		list("InferenceCountZeroInflatedPoisson", co_pct(49L), "compute_bootstrap_two_sided_pval", list(type = "percentile")),
		list("InferenceSurvivalKMDiff", co_bayes(49L), "compute_bayesian_bootstrap_two_sided_pval", list(type = "percentile")),
		list("InferencePropGCompMeanDiff", co_pct(49L), "compute_bootstrap_two_sided_pval", list(type = "percentile")))
	for (cs in cases) {
		inf = co_object(cs[[1]])
		old = co_object(cs[[1]])
		# a ratio estimand takes only its no-effect null (DECISION-v1.1.0-TODO-299l): the default delta
		if (grepl("Ratio", cs[[1]])) {
			v = as.numeric(suppressWarnings(inf$compute_pval(procedure = cs[[2]])))
			o = suppressWarnings(do.call(edi_test_removed_method(old, cs[[3]]), c(list(B = 49L, show_progress = FALSE), cs[[4]])))
		} else {
			delta = as.numeric(inf$compute_estimate())[1L] * 0.5
			v = as.numeric(suppressWarnings(inf$compute_pval(procedure = cs[[2]], delta = delta)))
			o = suppressWarnings(do.call(edi_test_removed_method(old, cs[[3]]), c(list(delta = delta, B = 49L, show_progress = FALSE), cs[[4]])))
		}
		expect_equal(v, as.numeric(o), tolerance = 1e-12, label = cs[[1]])
	}
})

test_that("the risk-ratio g-computation classes' Bayesian-bootstrap CI types come from the family vocabulary", {
	vocab = EDI:::EDI_BOOTSTRAP_FAMILY_VOCABULARY
	expected = c(vocab$types$bayesian$ci, "symmetric-percentile-t")
	expect_identical(EDI:::gcomp_rr_bayesian_bootstrap_ci_types, expected)
	for (cl in c("InferenceIncidGCompRiskRatio", "InferenceIncidKKGCompRiskRatio")) {
		inf = co_object(cl)
		expect_identical(edi_test_removed_method(inf, "get_supported_bayesian_bootstrap_ci_types")(), expected, label = cl)
		expect_identical(EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]$bayesian_bootstrap_ci_types, expected, label = cl)
	}
	# the risk difference keeps the family default
	expect_identical(edi_test_removed_method(co_object("InferenceIncidGCompRiskDiff"), "get_supported_bayesian_bootstrap_ci_types")(), vocab$types$bayesian$ci)
})
