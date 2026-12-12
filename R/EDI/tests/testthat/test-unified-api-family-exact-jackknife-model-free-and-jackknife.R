# v1.1.0-TODO-299 (unified_procedure_api.md §4b, §4c, §6; Phase 2 family (d)): the model-free class tests
# (log-rank, Gehan-Wilcoxon, KM difference, RMST, Wilcoxon rank-sum, paired sign test,
# Jonckheere-Terpstra) give one-sided p-values from a signed statistic (positive <=> estimate above
# delta) through the protocol the edi_wald() / edi_asymp() families call; the jackknife-Wald test is
# one-sided through its signed t; compute_estimate(estimate_type = "jackknife_bc") carries
# estimated_bias(); the family's registry entries are complete and its files carry no literal choice list.

mf_cases = function() list(
	list(cl = "InferenceSurvivalLogRank", rt = "survival", tests = c("wald", "log_rank")),
	list(cl = "InferenceSurvivalGehanWilcox", rt = "survival", tests = c("wald", "native")),
	list(cl = "InferenceSurvivalKMDiff", rt = "survival", tests = c("wald", "native", "log_rank")),
	list(cl = "InferenceSurvivalRestrictedMeanDiff", rt = "survival", tests = "wald"),
	list(cl = "InferenceAllSimpleWilcox", rt = "continuous", tests = "wald"),
	list(cl = "InferenceOrdinalPairedSignTest", rt = "ordinal", tests = "wald"),
	list(cl = "InferenceOrdinalJonckheereTerpstraTest", rt = "ordinal", tests = "wald")
)

mf_old_two_sided = function(inf, test, delta = 0) switch(test,
	wald = edi_test_removed_method(inf, "compute_wald_two_sided_pval")(delta = delta),
	native = edi_test_removed_method(inf, "compute_asymp_two_sided_pval")(delta = delta),
	log_rank = edi_test_removed_method(inf, "compute_asymp_log_rank_two_sided_pval_for_treatment_effect")(delta = delta))

test_that("each model-free class declares its signed-statistic procedures", {
	for (cs in mf_cases()) {
		inf = unified_api_fixture_object(cs$cl, cs$rt)
		skip_if(is.null(inf), cs$cl)
		expect_setequal(EDI:::edi_unified_class_one_sided_tests(inf), cs$tests)
		expect_null(EDI:::edi_unified_class_procedure_pval(inf, inf$.__enclos_env__$private, "not_a_test", 0, "greater"))
	}
	# classes outside the protocol declare nothing
	expect_identical(EDI:::edi_unified_class_one_sided_tests(unified_api_fixture_object("InferenceContinOLS")), character())
})

test_that("model-free signed statistics reproduce the two-sided p-value and satisfy the one-sided duality", {
	for (cs in mf_cases()) {
		inf = unified_api_fixture_object(cs$cl, cs$rt)
		skip_if(is.null(inf), cs$cl)
		priv = inf$.__enclos_env__$private
		for (t in cs$tests) {
			old = suppressWarnings(mf_old_two_sided(inf, t))
			r2 = suppressWarnings(EDI:::edi_unified_class_procedure_pval(inf, priv, t, 0, "two.sided"))
			rg = suppressWarnings(EDI:::edi_unified_class_procedure_pval(inf, priv, t, 0, "greater"))
			rl = suppressWarnings(EDI:::edi_unified_class_procedure_pval(inf, priv, t, 0, "less"))
			info = paste(cs$cl, t)
			skip_if_not(is.finite(old), info)
			# the class's own two-sided p-value (LogRank's Wald inverts its CI by bisection: 1e-4)
			expect_equal(r2$value, as.numeric(old), tolerance = if (cs$cl == "InferenceSurvivalLogRank" && t == "wald") 1e-4 else 1e-8, info = info)
			expect_true(is.finite(rg$statistic$statistic), info = info)
			if (cs$cl == "InferenceAllSimpleWilcox") {
				# rank-sum with continuity correction: the two tails overlap by the correction
				expect_gte(rg$value + rl$value, 1 - 1e-12)
				expect_lt(rg$value + rl$value, 1.05)
			} else {
				expect_equal(rg$value + rl$value, 1, tolerance = 1e-12, info = info)
				expect_equal(2 * min(rg$value, rl$value), r2$value, tolerance = 1e-12, info = info)
				# the smaller tail is the one the statistic points to
				expect_identical(rg$value < rl$value, rg$statistic$statistic > 0, info = info)
			}
		}
	}
})

test_that("model-free one-sided p-values move in opposite directions as delta crosses the estimate", {
	# the tests that take a nonzero delta (log-rank, Gehan and the sign test fix delta = 0)
	for (cs in list(list("InferenceSurvivalKMDiff", "survival", c("wald", "native")), list("InferenceSurvivalRestrictedMeanDiff", "survival", "wald"),
			list("InferenceAllSimpleWilcox", "continuous", "wald"), list("InferenceOrdinalJonckheereTerpstraTest", "ordinal", "wald"))) {
		inf = unified_api_fixture_object(cs[[1]], cs[[2]])
		skip_if(is.null(inf), cs[[1]])
		priv = inf$.__enclos_env__$private
		est = as.numeric(inf$compute_estimate())
		skip_if_not(is.finite(est), cs[[1]])
		for (t in cs[[3]]) {
			ds = est + c(-2, -0.5, 0.5, 2) * max(0.05, abs(est))
			pg = vapply(ds, function(d) suppressWarnings(EDI:::edi_unified_class_procedure_pval(inf, priv, t, d, "greater")$value), 0)
			pl = vapply(ds, function(d) suppressWarnings(EDI:::edi_unified_class_procedure_pval(inf, priv, t, d, "less")$value), 0)
			info = paste(cs[[1]], t)
			expect_true(all(diff(pg) >= -1e-12), info = info)
			expect_true(all(diff(pl) <= 1e-12), info = info)
			# delta below the estimate: evidence for "greater"; above: for "less"
			expect_lt(pg[1], pl[1])
			expect_gt(pg[4], pl[4])
		}
	}
})

test_that("the log-rank and Gehan-Wilcoxon tests, whose null is fixed at 0, refuse a nonzero delta", {
	inf = unified_api_fixture_object("InferenceSurvivalLogRank", "survival")
	expect_error(EDI:::edi_unified_class_procedure_pval(inf, inf$.__enclos_env__$private, "log_rank", 0.3, "greater"), class = "edi_unsupported_procedure")
	inf = unified_api_fixture_object("InferenceSurvivalGehanWilcox", "survival")
	expect_error(EDI:::edi_unified_class_procedure_pval(inf, inf$.__enclos_env__$private, "native", 0.3, "less"), class = "edi_unsupported_procedure")
})

test_that("Wald-type model-free CIs are the inversion of the one-sided tests at alpha / 2", {
	for (cl in c("InferenceOrdinalJonckheereTerpstraTest", "InferenceSurvivalRestrictedMeanDiff")) {
		inf = unified_api_fixture_object(cl)
		skip_if(is.null(inf), cl)
		priv = inf$.__enclos_env__$private
		ci = as.numeric(edi_test_removed_method(inf, "compute_asymp_confidence_interval")(alpha = 0.1))
		skip_if_not(all(is.finite(ci)), cl)
		expect_equal(EDI:::edi_unified_class_procedure_pval(inf, priv, "wald", ci[1], "greater")$value, 0.05, tolerance = 1e-8, info = cl)
		expect_equal(EDI:::edi_unified_class_procedure_pval(inf, priv, "wald", ci[2], "less")$value, 0.05, tolerance = 1e-8, info = cl)
	}
})

test_that("verbs: the model-free tests' one-sided p-values when the edi_wald() / edi_asymp() hooks route them here", {
	inf = unified_api_fixture_object("InferenceSurvivalKMDiff", "survival")
	skip_if(is.null(inf))
	pg = tryCatch(inf$compute_pval(procedure = edi_asymp(test = "log_rank"), alternative = "greater"), edi_unsupported_procedure = function(e) NULL)
	skip_if(is.null(pg), "edi_asymp(test = \"log_rank\") one-sided is not routed to the class protocol yet (family (a) hook)")
	ref = EDI:::edi_unified_class_procedure_pval(inf, inf$.__enclos_env__$private, "log_rank", 0, "greater")
	expect_equal(as.numeric(pg), ref$value, tolerance = 1e-12)
	expect_equal(test_statistic(pg)$statistic, ref$statistic$statistic, tolerance = 1e-12)
})

test_that("jackknife-Wald: one-sided p-values from the signed t, two-sided unchanged", {
	inf = unified_api_fixture_object("InferenceContinOLS")
	priv = inf$.__enclos_env__$private
	old = edi_test_removed_method(inf, "compute_jackknife_wald_two_sided_pval")()
	r2 = EDI:::edi_unified_jackknife_wald_pval(inf, priv, 0, "auto", "two.sided")
	rg = EDI:::edi_unified_jackknife_wald_pval(inf, priv, 0, "auto", "greater")
	rl = EDI:::edi_unified_jackknife_wald_pval(inf, priv, 0, "auto", "less")
	expect_equal(r2$value, old, tolerance = 1e-12)
	expect_equal(rg$value + rl$value, 1, tolerance = 1e-12)
	expect_equal(2 * min(rg$value, rl$value), old, tolerance = 1e-12)
	expect_identical(rg$value < rl$value, rg$statistic$statistic > 0)
	# the signed t of the bias-corrected jackknife estimate over the jackknife SE
	js = priv$compute_jackknife_summary(unit = "auto")
	expect_equal(rg$statistic$statistic, as.numeric(js$estimate) / js$std_error, tolerance = 1e-12)
	# duality with the jackknife-Wald CI
	ci = as.numeric(edi_test_removed_method(inf, "compute_jackknife_wald_confidence_interval")(alpha = 0.1))
	expect_equal(EDI:::edi_unified_jackknife_wald_pval(inf, priv, ci[1], "auto", "greater")$value, 0.05, tolerance = 1e-10)
	expect_equal(EDI:::edi_unified_jackknife_wald_pval(inf, priv, ci[2], "auto", "less")$value, 0.05, tolerance = 1e-10)
	# a class whose jackknife-Wald p-value is its own rule (log risk ratio) refuses one-sided
	rr = unified_api_fixture_object("InferenceIncidGCompRiskRatio")
	skip_if(is.null(rr))
	expect_false(EDI:::edi_unified_jackknife_wald_is_shared(rr))
	expect_error(EDI:::edi_unified_jackknife_wald_pval(rr, rr$.__enclos_env__$private, 0, "auto", "greater"), class = "edi_unsupported_procedure")
})

test_that("estimated_bias() of a jackknife_bc estimate is the jackknife bias (raw minus corrected)", {
	inf = unified_api_fixture_object("InferenceContinOLS")
	est = inf$compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife())
	raw = as.numeric(inf$compute_estimate(estimate_type = "raw"))
	expect_equal(estimated_bias(est), edi_test_removed_method(inf, "compute_jackknife_bias_estimate")(), tolerance = 1e-12)
	expect_equal(as.numeric(est), edi_test_removed_method(inf, "compute_jackknife_estimate")(), tolerance = 1e-12)
	expect_equal(raw - as.numeric(est), estimated_bias(est), tolerance = 1e-10)
	expect_null(estimated_bias(inf$compute_estimate(estimate_type = "raw")))
})

test_that("the exact and jackknife families' registry entries are complete and from the schema", {
	for (fam in c("exact", "jackknife")) {
		sch = EDI:::EDI_UNIFIED_FAMILY_SCHEMA[[fam]]
		ctor = get(sch$constructor, envir = asNamespace("EDI"))
		expect_setequal(names(formals(ctor)), names(sch$args))
		for (nm in names(sch$args)) {
			a = sch$args[[nm]]
			expect_true(all(c("kind", "default", "verbs") %in% names(a)), info = paste(fam, nm))
			if (identical(a$kind, "choice")) expect_gt(length(a$values), 0L)
		}
		hooks = get(fam, envir = EDI:::EDI_UNIFIED_FAMILIES)
		expect_true(all(c("capability", "supported_values", "resolve", "old_args", "dispatch") %in% names(hooks)), info = fam)
	}
	expect_true("one_sided" %in% names(get("exact", envir = EDI:::EDI_UNIFIED_FAMILIES)))
	ex = EDI:::EDI_UNIFIED_FAMILY_SCHEMA$exact$args
	expect_identical(ex$type$values, EDI:::EDI_EXACT_TYPES)
	expect_identical(ex$combination$values, EDI:::EDI_EXACT_ZHANG_COMBINATIONS)
	expect_true(all(ex$combination$one_sided %in% ex$combination$values))
	expect_true(all(ex$type$one_sided %in% ex$type$values))
	units = EDI:::EDI_UNIFIED_FAMILY_SCHEMA$jackknife$args$unit$values
	for (cl in names(EDI:::EDI_UNIFIED_CLASS_SUPPORT)) {
		s = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]
		expect_true(all(s$exact_types %in% ex$type$values), info = cl)
		expect_true(all(s$jackknife_units %in% units), info = cl)
		# every exact-test class has its exact type; every jackknife class its units
		if ("exact_test" %in% s$capabilities) expect_length(s$exact_types, 1L)
		if ("jackknife" %in% s$capabilities) expect_gt(length(s$jackknife_units), 0L)
		# the class's own declared exact type is what the table lists
		gen = get(cl, envir = asNamespace("EDI"))
		if (length(s$exact_types)) expect_identical(gen$private_fields$default_exact_type %||% s$exact_types, s$exact_types, info = cl)
	}
})

test_that("no literal choice list on a procedure argument in the family's files", {
	files = c("unified_api_family_exact_jackknife.R", "inference_all_abstract_exact.R", "inference_helpers_zhang.R",
		"inference_incidence_exact_binomial.R", "inference_incidence_exact_zhang.R", "inference_indicidence_exact_fisher.R",
		"inference_all_abstract_jackknife.R", "inference_survival_log_rank.R", "inference_survival_gehan_wilcox.R",
		"inference_survival_km_diff.R", "inference_survival_rmst.R", "inference_all_simple_wilcox.R",
		"inference_ordinal_paired_sign_test.R", "inference_ordinal_jonckheere_terpstra_test.R")
	src_dir = testthat::test_path("..", "..", "R")
	skip_if_not(dir.exists(src_dir), "package sources not available")
	for (f in files) {
		code = sub("#.*$", "", readLines(file.path(src_dir, f), warn = FALSE))
		hits = grep("(match\\.arg|assert_?[cC]hoice|checkChoice)\\([^)]*,\\s*c\\(\"", code, value = TRUE)
		expect_length(hits, 0L)
		# the exact types and Zhang combinations are named only through the registry constants
		hits = grep("assert_?[cC]hoice\\([^)]*,\\s*\"(Fisher|Binomial|Zhang)\"", code, value = TRUE)
		expect_length(hits, 0L)
	}
})
