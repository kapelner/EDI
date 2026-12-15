# DECISION-v1.1.0-TODO-17w (owner 2026-12-14, option (c)): every bound a score / gradient / exact-Bartlett CI inversion
# returns is re-checked with one cold null refit (no warm start, memo bypassed). A bound whose cold p is not within the
# crossing tolerance of alpha is searched again with cold refits only. Case that motivated it: the
# InferenceCountZeroInflatedNegBin gradient CI on the fixture of
# package_tests/testthat_bulk/test-asymp-ci-and-pval-defined-for-every-supported-testing-type.R, whose warm-started
# Brent search stopped at -0.7173 (warm p ~ 0.05, cold p 0.040) instead of the root near -0.6964.

zinb_cold_check_fixture = function() {
	# the same draws, in the same order, as asymp_tt_fixtures() in the bulk test above (its "bern_count" design)
	set.seed(100)
	n = 40L
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	ys = list(
		continuous = rnorm(n), incidence = rbinom(n, 1, 0.5), proportion = runif(n, 0.05, 0.95),
		count = c(rep(0L, 8L), rpois(n - 8L, 3)), survival = rexp(n) + 0.1, ordinal = sample(1:4, n, TRUE)
	)
	mk = function(gen, rt) {
		d = gen$new(n = n, response_type = rt, verbose = FALSE)
		d$add_all_subjects_to_experiment(X)
		d$assign_w_to_all_subjects()
		d$add_all_subject_responses(ys[[rt]])
		d
	}
	out = list()
	for (rt in names(ys)) {
		out[[paste0("bern_", rt)]] = mk(DesignFixedBernoulli, rt)
		out[[paste0("match_", rt)]] = suppressWarnings(mk(DesignFixedBinaryMatch, rt))
	}
	out[["bern_count"]]
}

cold_pval = function(gen, des, delta, test) {
	# a fresh object: its null refit at delta has no warm start
	as.numeric(edi_result_strip(suppressWarnings(gen$new(des, verbose = FALSE)$compute_pval(delta = delta, procedure = edi_asymp(test = test)))))
}

test_that("zero-inflated NegBin gradient CI: the lower bound is the cold-refit root, the upper bound is finite", {
	skip_on_cran()
	des = zinb_cold_check_fixture()
	ci = as.numeric(edi_result_strip(suppressWarnings(InferenceCountZeroInflatedNegBin$new(des, verbose = FALSE)$compute_ci(alpha = 0.05,
		procedure = edi_asymp(test = "gradient")))))
	expect_true(all(is.finite(ci)))
	# Re-pinned 2026-12-15 (DECISION-v1.1.0-TODO-321h) after the ZINB multistart (v1.1.0-TODO-326). Before it, cold
	# null refits stopped at a worse local optimum, so cold p crossed alpha between -0.700 (0.0483) and -0.695 (0.0507)
	# and the warm search's -0.7173 looked wrong. With the multistart the cold refits reach the better optimum
	# (cold p at -0.700 is 0.0576), and the cold-refit root is -0.71733, where the warm search also lands.
	expect_gt(ci[1L], -0.720)
	expect_lt(ci[1L], -0.715)
	expect_equal(cold_pval(InferenceCountZeroInflatedNegBin, des, ci[1L], "gradient"), 0.05, tolerance = 1e-3 / 0.05)
	expect_equal(cold_pval(InferenceCountZeroInflatedNegBin, des, ci[2L], "gradient"), 0.05, tolerance = 1e-3 / 0.05)
})

test_that("a bound whose cold refit agrees is returned unchanged (one cold refit per bound)", {
	skip_on_cran()
	des = suppressWarnings(unified_api_fixture_design("incidence", "ibcrd"))
	n_cold = 0L
	real_cold = EDI:::edi_cold_lik_test_pval
	for (test in c("score", "gradient")) {
		n_cold = 0L
		ci_of = function() as.numeric(edi_result_strip(suppressWarnings(InferenceIncidLogRegr$new(des)$compute_ci(alpha = 0.05,
			procedure = edi_asymp(test = test)))))
		with_check = testthat::with_mocked_bindings(ci_of(),
			edi_cold_lik_test_pval = function(...) { n_cold <<- n_cold + 1L; real_cold(...) }, .package = "EDI")
		expect_identical(n_cold, 2L, info = test)
		without_check = testthat::with_mocked_bindings(ci_of(),
			edi_ci_inversion_cold_check = function(private, ci_vals, ...) ci_vals, .package = "EDI")
		expect_identical(with_check, without_check, info = test)
	}
})

test_that("the cold evaluation neither reads nor changes the memo or the warm-start chain", {
	skip_on_cran()
	des = suppressWarnings(unified_api_fixture_design("incidence", "ibcrd"))
	inf = InferenceIncidLogRegr$new(des)
	invisible(suppressWarnings(inf$compute_ci(alpha = 0.05, procedure = edi_asymp(test = "score"))))
	priv = inf$.__enclos_env__$private
	memo_before = priv$cached_values$likelihood_test_eval_cache
	warm_before = priv$likelihood_null_warm_cache
	ws_before = priv$null_fit_warm_start_enabled
	pval_fn = function(delta) priv$get_memoized_likelihood_test_pval(delta = delta, testing_type = "score",
		spec = priv$get_likelihood_test_spec(), warm_cache_key = "likelihood_test:score")
	p = EDI:::edi_cold_lik_test_pval(priv, pval_fn, "score", 0.3)
	expect_true(is.finite(p))
	expect_equal(p, cold_pval(InferenceIncidLogRegr, des, 0.3, "score"), tolerance = 1e-6)
	expect_identical(priv$cached_values$likelihood_test_eval_cache, memo_before)
	expect_identical(priv$likelihood_null_warm_cache, warm_before)
	expect_identical(priv$null_fit_warm_start_enabled, ws_before)
})
