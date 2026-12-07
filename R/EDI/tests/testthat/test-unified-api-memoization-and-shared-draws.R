# v1.1.0-TODO-299 (unified_procedure_api.md TODO-5, §8): verb results are memoized on the fully
# resolved request; an identical call hits the cache, any changed argument misses it, and a p-value and
# a CI from the same resampling spec and seed use the same draws.

test_that("an identical call hits the memo and a changed argument misses it", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	ols$clear_cache()
	expect_identical(unname(ols$cache_size()["entries"]), 0)
	ci1 = ols$compute_ci(procedure = edi_bootstrap(B = 49, seed = 7L, type = "percentile"))
	n1 = ols$cache_size()["entries"]
	ci2 = ols$compute_ci(procedure = edi_bootstrap(B = 49, seed = 7L, type = "percentile"))
	expect_identical(ci1, ci2)
	expect_identical(ols$cache_size()["entries"], n1)
	# "auto" written out explicitly is the same resolved request
	ols$compute_ci(alpha = 0.05, procedure = edi_bootstrap(B = 49, seed = 7L, type = "percentile"), estimate_type = "raw", estimand = "conditional")
	expect_identical(ols$cache_size()["entries"], n1)
	for (changed in list(
		list(alpha = 0.1, procedure = edi_bootstrap(B = 49, seed = 7L, type = "percentile")),
		list(procedure = edi_bootstrap(B = 59, seed = 7L, type = "percentile")),
		list(procedure = edi_bootstrap(B = 49, seed = 8L, type = "percentile")),
		list(procedure = edi_bootstrap(B = 49, seed = 7L, type = "basic")),
		list(procedure = edi_bootstrap(B = 49, seed = 7L, type = "percentile"), control = edi_control(min_number_usable_samples = 6L)))) {
		before = ols$cache_size()["entries"]
		do.call(ols$compute_ci, changed)
		expect_gt(ols$cache_size()["entries"], before)
	}
	ols$clear_cache()
	expect_identical(unname(ols$cache_size()["entries"]), 0)
	expect_gt(unname(ols$cache_size()["bytes"]), 0)
	# recomputing after clear_cache() gives the same answer (caching cannot change results)
	expect_equal(as.numeric(ols$compute_ci(procedure = edi_bootstrap(B = 49, seed = 7L, type = "percentile"))), as.numeric(ci1))
})

test_that("the memo is keyed on the data: a duplicate on other data does not reuse results", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	p1 = ols$compute_pval(procedure = edi_wald())
	k1 = EDI:::edi_unified_memo_key(ols, ols$.__enclos_env__$private,
		EDI:::edi_validate_call("pval", ols, list(procedure = edi_wald())))
	priv = ols$.__enclos_env__$private
	old_y = priv$y
	priv$y = old_y + 1
	k2 = EDI:::edi_unified_memo_key(ols, priv, EDI:::edi_validate_call("pval", ols, list(procedure = edi_wald())))
	priv$y = old_y
	expect_false(identical(k1, k2))
})

test_that("cache_limit bounds the memo, evicting the oldest entries first", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	ols$clear_cache()
	for (a in c(0.01, 0.02, 0.03, 0.04)) ols$compute_ci(alpha = a, procedure = edi_wald(), control = edi_control(cache_limit = 2L))
	expect_identical(unname(ols$cache_size()["entries"]), 2)
})

test_that("a p-value and a CI from the same resampling spec and seed share their draws", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	spec = edi_randomization(r = 99, seed = 11L)
	p = ols$compute_pval(procedure = spec)
	ci = ols$compute_ci(procedure = spec)
	expect_equal(resampled_draws(p), resampled_draws(ci))
	expect_length(resampled_draws(p), 99L)
	b = edi_bootstrap(B = 49, seed = 3L, type = "percentile")
	bp = ols$compute_pval(procedure = b)
	bc = ols$compute_ci(procedure = b)
	expect_equal(resampled_draws(bp), resampled_draws(bc))
	# bare calls use the object's seed (here none, so the design's seed, DECISION-v1.1.0-TODO-299ag), so
	# repeated bare resampling calls agree
	o2 = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	o2$.__enclos_env__$private$seed = NULL
	r1 = o2$compute_pval(procedure = edi_randomization(r = 49))
	o2$clear_cache()
	r2 = o2$compute_pval(procedure = edi_randomization(r = 49))
	expect_identical(as.numeric(r1), as.numeric(r2))
	expect_identical(attr(r1, "seed"), attr(r2, "seed"))
})

test_that("Wald p-values and intervals are dual (the p-value at a CI bound is alpha)", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	ci = ols$compute_ci(alpha = 0.1, procedure = edi_wald())
	expect_equal(as.numeric(ols$compute_pval(delta = ci[1], procedure = edi_wald())), 0.1, tolerance = 1e-8)
	expect_equal(as.numeric(ols$compute_pval(delta = ci[2], procedure = edi_wald())), 0.1, tolerance = 1e-8)
})
