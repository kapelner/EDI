# v1.1.0-TODO-299 (unified_procedure_api.md §5, §8; Phase 1 review fixes): a verb call's per-call
# estimand / estimate type / seed never leaks into the object's caches or into later calls, an earlier
# call's caches never leak into a verb call, results hold no copy of the object, and a memo hit
# re-raises the warnings of the original computation.

fresh_caches = function(o) {
	p = o$.__enclos_env__$private
	p$cached_values = list(rand_distr_cache = list(), m_cache = list(), likelihood_test_eval_cache = list())
	p$unified_memo = NULL
	o
}

test_that("a per-call estimand does not leak into later calls or bare methods (InferenceCountPoisson)", {
	skip_on_cran()
	base = unified_api_fixture_object("InferenceCountPoisson")
	skip_if(is.null(base), "InferenceCountPoisson fixture unavailable")
	ref_ci = suppressWarnings(fresh_caches(base$duplicate())$compute_asymp_confidence_interval())
	ref_marg = suppressWarnings(as.numeric(fresh_caches(base$duplicate())$compute_ci(estimand = "marginal_mean_diff", procedure = edi_wald())))
	o = fresh_caches(base$duplicate())
	m = suppressWarnings(as.numeric(o$compute_ci(estimand = "marginal_mean_diff", procedure = edi_wald())))
	expect_equal(m, ref_marg)
	expect_equal(suppressWarnings(as.numeric(o$compute_ci(procedure = edi_wald()))), as.numeric(ref_ci), tolerance = 1e-8)
	expect_equal(suppressWarnings(o$compute_asymp_confidence_interval()), ref_ci, tolerance = 1e-8)
	expect_identical(o$get_estimand(), "conditional")
	# the conditional fit cached first does not leak into a marginal verb call either
	o2 = fresh_caches(base$duplicate()); invisible(suppressWarnings(o2$compute_asymp_confidence_interval()))
	expect_equal(suppressWarnings(as.numeric(o2$compute_ci(estimand = "marginal_mean_diff", procedure = edi_wald()))), ref_marg)
})

test_that("a set_estimand() round trip never reads the other estimand's caches (1.0.x setter path)", {
	skip_on_cran()
	base = unified_api_fixture_object("InferenceCountPoisson")
	skip_if(is.null(base), "InferenceCountPoisson fixture unavailable")
	ref_ci = suppressWarnings(fresh_caches(base$duplicate())$compute_asymp_confidence_interval())
	o = fresh_caches(base$duplicate())
	o$set_estimand("marginal_mean_diff"); invisible(suppressWarnings(o$compute_asymp_confidence_interval()))
	o$set_estimand("conditional")
	expect_equal(suppressWarnings(o$compute_asymp_confidence_interval()), ref_ci, tolerance = 1e-8)
})

test_that("a per-call seed is honoured whatever the object cached, and does not leak into bare calls", {
	skip_on_cran()
	base = unified_api_fixture_object("InferenceContinOLS")
	base$set_seed(12L)
	cases = list(
		boot = list(spec = edi_bootstrap(B = 49, seed = 11L, type = "percentile"),
			old = function(o) o$compute_bootstrap_two_sided_pval(B = 49, type = "percentile", delta = 0.5, show_progress = FALSE)),
		rboot = list(spec = edi_rand_bootstrap(B = 49, seed = 11L),
			old = function(o) o$compute_rand_bootstrap_two_sided_pval(B = 49, delta = 0.5, show_progress = FALSE)),
		bayes = list(spec = edi_bootstrap(weights = "bayesian", B = 49, seed = 11L, type = "percentile"),
			old = function(o) o$compute_bayesian_bootstrap_two_sided_pval(B = 49, type = "percentile", delta = 0.5, show_progress = FALSE)),
		rand = list(spec = edi_randomization(r = 99, seed = 11L),
			old = function(o) o$compute_rand_two_sided_pval(r = 99, delta = 0.5, show_progress = FALSE)))
	for (nm in names(cases)) {
		cs = cases[[nm]]
		verb_fresh = as.numeric(suppressWarnings(fresh_caches(base$duplicate())$compute_pval(delta = 0.5, procedure = cs$spec)))
		old_fresh = suppressWarnings(cs$old(fresh_caches(base$duplicate())))
		g = fresh_caches(base$duplicate()); invisible(suppressWarnings(cs$old(g)))
		expect_identical(as.numeric(suppressWarnings(g$compute_pval(delta = 0.5, procedure = cs$spec))), verb_fresh, info = nm)
		h = fresh_caches(base$duplicate()); invisible(suppressWarnings(h$compute_pval(delta = 0.5, procedure = cs$spec)))
		expect_identical(suppressWarnings(cs$old(h)), old_fresh, info = nm)
	}
})

test_that("results hold no copy of the object; duplicates carry no memo", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	# the first call installs lazy components (code) once; per-call growth is what must stay flat
	invisible(suppressWarnings(ols$compute_pval(procedure = edi_bootstrap(B = 49, seed = 100L, type = "percentile"))))
	size0 = length(serialize(ols, NULL))
	for (s in 1:5) invisible(suppressWarnings(ols$compute_pval(procedure = edi_bootstrap(B = 49, seed = s, type = "percentile"))))
	expect_lt(length(serialize(ols, NULL)), 1.05 * size0)
	r = suppressWarnings(ols$compute_pval(procedure = edi_bootstrap(B = 49, seed = 99L, type = "percentile")))
	# the result holds a reference to the object until its draws are first read, then only the draws
	expect_length(resampled_draws(r), 49L)
	expect_lt(length(serialize(r, NULL)), 1e5)
	expect_length(resampled_draws(r), 49L)
	expect_null(ols$duplicate()$.__enclos_env__$private$unified_memo)
	expect_gt(unname(ols$cache_size()["entries"]), 0)
})

test_that("resampled_draws() are the draws the procedure used (same seed as a fresh old call)", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")
	r = ols$duplicate()$compute_pval(procedure = edi_bootstrap(B = 49, seed = 5L, type = "percentile"))
	o = fresh_caches(ols$duplicate()); o$set_seed(5L); set.seed(5L)
	expect_identical(resampled_draws(r), o$approximate_bootstrap_distribution_beta_hat_T(B = 49, show_progress = FALSE))
	# Phase 2 (family (b)): a studentized type records its first-level replicate estimates, the same
	# draws as the percentile type at that seed; a second-level (nested) type still records none.
	st = ols$duplicate()$compute_ci(procedure = edi_bootstrap(B = 49, seed = 5L, type = "studentized"))
	expect_identical(as.numeric(resampled_draws(st)), as.numeric(resampled_draws(r)))
	nested = suppressWarnings(ols$duplicate()$compute_ci(procedure = edi_bootstrap(B = 19, seed = 5L, type = "double-bootstrap")))
	expect_error(resampled_draws(nested), class = "edi_no_draws")
})

test_that("a memo hit re-raises the warnings of the original computation", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	spec = edi_bootstrap(B = 49, seed = 1L, type = "bca")
	expect_warning(a <- ols$compute_ci(procedure = spec), class = "edi_bootstrap_bca_boundary_warning")
	n = ols$cache_size()["entries"]
	expect_warning(b <- ols$compute_ci(procedure = spec), class = "edi_bootstrap_bca_boundary_warning")
	expect_identical(ols$cache_size()["entries"], n)
	expect_identical(a, b)
})
