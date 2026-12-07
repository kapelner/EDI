# v1.1.0-TODO-299 (unified_procedure_api.md §4b, DECISION-v1.1.0-TODO-299a), Phase 2 family (b): one-sided
# p-values of the nonparametric bootstrap family. compute_pval(alternative = "greater" / "less") is the
# single tail of the signed statistic for the percentile, studentized / bootstrap-t, bca, Bayesian
# wald and m-out-of-n / subsampling centered types, and is refused (classed edi_unsupported_procedure,
# reason one_sided_not_supported) for the symmetric types, for a ratio estimand's symmetric centred
# p-value, and for a class whose own p-value method has no `alternative`. Checked on one class per
# type: direction consistency (the two tails move in opposite directions as delta crosses the
# estimate), duality between the tails and the two-sided p-value, and duality with the interval of
# the same type (a one-sided p-value at an interval endpoint is alpha / 2).

library(testthat)

bs1_object = function(class_name = "InferenceContinOLS") {
	inf = unified_api_fixture_object(class_name)
	inf$set_seed(20261204L)
	inf
}

bs1_pvals = function(inf, proc, delta) {
	vapply(c("two.sided", "greater", "less"), function(a)
		as.numeric(suppressWarnings(inf$compute_pval(procedure = proc, delta = delta, alternative = a))), numeric(1))
}

bs1_expect_refused_one_sided = function(expr) {
	err = tryCatch(expr, error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_match(conditionMessage(err), "one_sided_not_supported", fixed = TRUE)
}

# The signed types, with their B (BCa needs a larger B to stay off its order-statistic boundary).
bs1_signed_procs = function() list(
	percentile = edi_bootstrap(type = "percentile", B = 99L),
	studentized = edi_bootstrap(type = "studentized", B = 99L),
	bca = edi_bootstrap(type = "bca", B = 299L),
	bayesian_percentile = edi_bootstrap(weights = "bayesian", type = "percentile", B = 99L),
	bayesian_wald = edi_bootstrap(weights = "bayesian", type = "wald", B = 199L),
	bayesian_studentized = edi_bootstrap(weights = "bayesian", type = "bootstrap-t", B = 99L),
	bayesian_bca = edi_bootstrap(weights = "bayesian", type = "bca", B = 299L),
	m_out_of_n = edi_bootstrap(m = "auto", B = 99L),
	subsampling = edi_subsampling(B = 99L))

test_that("one-sided p-values move in opposite directions as delta crosses the estimate, for every signed type", {
	inf = bs1_object()
	est = as.numeric(inf$compute_estimate())
	se = as.numeric(inf$compute_se())
	for (nm in names(bs1_signed_procs())) {
		proc = bs1_signed_procs()[[nm]]
		lo = bs1_pvals(inf, proc, est - 1.5 * se)
		hi = bs1_pvals(inf, proc, est + 1.5 * se)
		expect_true(all(is.finite(c(lo, hi))), info = nm)
		# delta below the estimate: evidence for "greater", none for "less"; and the reverse above
		expect_lt(lo[["greater"]], 0.5, label = paste(nm, "p_greater below"))
		expect_gt(lo[["less"]], 0.5, label = paste(nm, "p_less below"))
		expect_lt(hi[["less"]], 0.5, label = paste(nm, "p_less above"))
		expect_gt(hi[["greater"]], 0.5, label = paste(nm, "p_greater above"))
		expect_lt(lo[["greater"]], hi[["greater"]], label = paste(nm, "p_greater increases with delta"))
		expect_gt(lo[["less"]], hi[["less"]], label = paste(nm, "p_less decreases with delta"))
	}
})

test_that("the two one-sided p-values are dual to each other and to the two-sided p-value", {
	inf = bs1_object()
	est = as.numeric(inf$compute_estimate())
	se = as.numeric(inf$compute_se())
	procs = bs1_signed_procs()
	B = vapply(procs, function(p) as.numeric(p$args$B), numeric(1))
	# tail-count types: (1 + count) / (1 + n), so p_greater + p_less = 1 + (1 + ties) / (1 + n)
	count_types = c("percentile", "studentized", "bayesian_percentile", "bayesian_studentized", "m_out_of_n", "subsampling")
	# normal-tail types: Phi(z) + Phi(-z) = 1 exactly, and twice the smaller tail is the two-sided p-value
	normal_types = c("bca", "bayesian_wald", "bayesian_bca")
	for (d in est + c(-0.5, 0.25) * se) {
		for (nm in names(procs)) {
			p = bs1_pvals(inf, procs[[nm]], d)
			step = 1 / (B[[nm]] + 1)
			if (nm %in% count_types) {
				expect_gte(p[["greater"]] + p[["less"]], 1 + step - 1e-12, label = paste(nm, "tail sum"))
				expect_lte(p[["greater"]] + p[["less"]], 1 + 4 * step, label = paste(nm, "tail sum"))
				# the studentized two-sided p-value is the symmetric |t| one (Hall 1992), not twice a tail
				if (!grepl("studentized", nm)) expect_equal(min(1, 2 * min(p[["greater"]], p[["less"]])), p[["two.sided"]], tolerance = 3 * step,
					label = paste(nm, "2 x min tail vs two-sided"))
			} else {
				expect_equal(p[["greater"]] + p[["less"]], 1, tolerance = 1e-10, label = paste(nm, "tail sum"))
				expect_equal(2 * min(p[["greater"]], p[["less"]]), p[["two.sided"]], tolerance = 1e-10,
					label = paste(nm, "2 x min tail vs two-sided"))
			}
		}
	}
})

test_that("a one-sided p-value at an endpoint of the same type's interval is alpha / 2 (duality with the CI)", {
	inf = bs1_object()
	alpha = 0.1
	# type pairs that invert into each other: the p-value type and the CI type of the same pivot
	pairs = list(
		studentized = list(edi_bootstrap(type = "studentized", B = 199L), edi_bootstrap(type = "studentized", B = 199L)),
		bca = list(edi_bootstrap(type = "bca", B = 399L), edi_bootstrap(type = "bca", B = 399L)),
		bayesian_wald = list(edi_bootstrap(weights = "bayesian", type = "wald", B = 199L), edi_bootstrap(weights = "bayesian", type = "wald", B = 199L)),
		m_out_of_n = list(edi_bootstrap(m = "auto", B = 199L, type = "centered"), edi_bootstrap(m = "auto", B = 199L, type = "basic")),
		subsampling = list(edi_subsampling(B = 199L, type = "centered"), edi_subsampling(B = 199L, type = "basic")))
	for (nm in names(pairs)) {
		ci = as.numeric(suppressWarnings(inf$compute_ci(procedure = pairs[[nm]][[2]], alpha = alpha)))
		expect_true(all(is.finite(ci)), info = nm)
		tol = if (nm == "bayesian_wald") 1e-8 else 0.02
		p_lo = as.numeric(inf$compute_pval(procedure = pairs[[nm]][[1]], delta = ci[1], alternative = "greater"))
		p_hi = as.numeric(inf$compute_pval(procedure = pairs[[nm]][[1]], delta = ci[2], alternative = "less"))
		expect_equal(p_lo, alpha / 2, tolerance = tol, label = paste(nm, "p_greater at the lower bound"))
		expect_equal(p_hi, alpha / 2, tolerance = tol, label = paste(nm, "p_less at the upper bound"))
	}
})

test_that("the two-sided p-value is unchanged and equals the old method", {
	inf = bs1_object()
	old = inf$duplicate()
	old$set_seed(20261204L)
	for (type in c("percentile", "symmetric", "studentized", "bca")) {
		B = if (type == "bca") 399L else 99L
		v = as.numeric(suppressWarnings(inf$compute_pval(procedure = edi_bootstrap(type = type, B = B), delta = 0.1)))
		o = suppressWarnings(edi_test_removed_method(old, "compute_bootstrap_two_sided_pval")(delta = 0.1, B = B, type = type, show_progress = FALSE))
		expect_equal(v, o, tolerance = 1e-12, info = type)
	}
})

test_that("symmetric types are refused one-sided, through the registry and in the old methods", {
	inf = bs1_object()
	for (proc in list(edi_bootstrap(type = "symmetric", B = 49L), edi_bootstrap(weights = "bayesian", type = "symmetric", B = 49L))) {
		bs1_expect_refused_one_sided(inf$compute_pval(procedure = proc, alternative = "greater"))
		bs1_expect_refused_one_sided(inf$compute_pval(procedure = proc, alternative = "less"))
		expect_true(is.finite(as.numeric(inf$compute_pval(procedure = proc))))
	}
	bs1_expect_refused_one_sided(edi_test_removed_method(inf, "compute_bootstrap_two_sided_pval")(B = 49L, type = "symmetric", alternative = "greater", show_progress = FALSE))
	bs1_expect_refused_one_sided(edi_test_removed_method(inf, "compute_bayesian_bootstrap_two_sided_pval")(B = 49L, type = "symmetric", alternative = "less", show_progress = FALSE))
})

test_that("a ratio estimand's symmetric centred p-value is refused one-sided", {
	inf = bs1_object("InferenceIncidLogRegr")
	expect_false(is.null(EDI:::edi_ratio_resampling_degenerate_rule(inf, inf$.__enclos_env__$private)))
	bs1_expect_refused_one_sided(inf$compute_pval(procedure = edi_subsampling(B = 49L), alternative = "greater"))
	bs1_expect_refused_one_sided(inf$compute_pval(procedure = edi_bootstrap(m = "auto", B = 49L), alternative = "less"))
})

test_that("a class whose own p-value method has no `alternative` is refused instead of answering two-sided", {
	inf = bs1_object("InferenceIncidGCompRiskDiff")
	priv_formals = names(formals(edi_test_removed_method(inf, "compute_bootstrap_two_sided_pval")))
	skip_if("alternative" %in% priv_formals, "the class's own bootstrap p-value now takes `alternative`")
	bs1_expect_refused_one_sided(inf$compute_pval(procedure = edi_bootstrap(type = "percentile", B = 49L), alternative = "greater"))
	expect_true(is.finite(as.numeric(suppressWarnings(inf$compute_pval(procedure = edi_bootstrap(type = "percentile", B = 49L))))))
})
