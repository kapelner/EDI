# v1.1.0-TODO-299 (unified_procedure_api.md §8; Phase 1 performance fixes): a verb call on the
# object's own context runs on the object (a warm call with a new alpha does not refit); a call in
# another context runs on a pooled work object built once per context and reused, without leaking
# into the caller's object; seeded calls stay isolated; the pool is counted by cache_size() and
# dropped by clear_cache() and duplicate(); subclass state reaches the memo through
# private$unified_state_key().

count_fits = function(o, method = "generate_mod") {
	p = o$.__enclos_env__$private
	orig = p[[method]]
	counter = new.env(); counter$n = 0L
	wrapped = function(...) { counter$n = counter$n + 1L; orig(...) }
	environment(wrapped) = list2env(list(orig = orig, counter = counter), parent = environment(orig))
	if (bindingIsLocked(method, p)) EDI:::edi_unlock_binding_cpp(method, p)
	assign(method, wrapped, envir = p)
	counter
}

test_that("a warm Wald CI with a new alpha does not refit", {
	skip_on_cran()
	o = unified_api_fixture_object("InferenceIncidLogRegr")$duplicate()
	o$clear_cache()
	cnt = count_fits(o)
	invisible(o$compute_ci(procedure = edi_wald()))
	n1 = cnt$n
	expect_gt(n1, 0L)
	for (a in c(0.1, 0.2, 0.01)) invisible(o$compute_ci(alpha = a, procedure = edi_wald()))
	invisible(o$compute_pval(delta = 0.3, procedure = edi_wald()))
	expect_identical(cnt$n, n1)
	expect_identical(unname(o$cache_size()["pool_objects"]), 0)
})

test_that("calls under another estimand need no pooled work object and never touch the caller", {
	skip_on_cran()
	base = unified_api_fixture_object("InferenceCountPoisson")
	skip_if(is.null(base), "InferenceCountPoisson fixture unavailable")
	o = base$duplicate(); o$clear_cache()
	ref_cond = suppressWarnings(as.numeric(base$duplicate()$compute_ci(procedure = edi_wald())))
	# v1.1.0-TODO-299 TODO-6: the estimand is the call's estimate context, not a pooled object.
	m1 = suppressWarnings(as.numeric(o$compute_ci(estimand = "marginal_mean_diff", procedure = edi_wald())))
	expect_identical(unname(o$cache_size()["pool_objects"]), 0)
	m2 = suppressWarnings(as.numeric(o$compute_ci(alpha = 0.1, estimand = "marginal_mean_diff", procedure = edi_wald())))
	expect_identical(unname(o$cache_size()["pool_objects"]), 0)
	expect_true(m2[1] > m1[1] && m2[2] < m1[2])
	expect_identical(edi_test_get_estimand(o), "conditional")
	expect_equal(suppressWarnings(as.numeric(o$compute_ci(procedure = edi_wald()))), ref_cond, tolerance = 1e-8)
	# a seeded call in the pooled context is isolated too: same answer before and after a bare call
	spec = edi_bootstrap(B = 29, seed = 3L, type = "percentile")
	p1 = suppressWarnings(as.numeric(o$compute_pval(estimand = "marginal_mean_diff", procedure = spec)))
	o2 = base$duplicate(); o2$clear_cache()
	invisible(suppressWarnings(o2$compute_pval(estimand = "marginal_mean_diff", procedure = edi_bootstrap(B = 29, seed = 4L, type = "percentile"))))
	expect_identical(suppressWarnings(as.numeric(o2$compute_pval(estimand = "marginal_mean_diff", procedure = spec))), p1)
	# the pool is dropped by clear_cache() and not copied by duplicate()
	expect_null(o$duplicate()$.__enclos_env__$private$unified_pool)
	o$clear_cache()
	expect_identical(unname(o$cache_size()["pool_objects"]), 0)
})

test_that("pooled work objects keep the caller's verbose setting", {
	skip_on_cran()
	o = unified_api_fixture_object("InferenceContinOLS")$duplicate(verbose = TRUE)
	w = EDI:::edi_unified_work_object(o)
	expect_true(isTRUE(w$.__enclos_env__$private$verbose))
})

test_that("a subclass's result-affecting state reaches the memo through unified_state_key()", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")
	des = ols$.__enclos_env__$private$des_obj
	Shifted = R6::R6Class("ShiftedOLSForMemoKey", inherit = InferenceContinOLS, parent_env = globalenv(),
		public = list(
			set_shift = function(s) { private$shift = s; invisible(self) },
			compute_estimate = function(estimate_only = FALSE) super$compute_estimate(estimate_only = estimate_only) + private$shift),
		private = list(shift = 10, unified_state_key = function() private$shift))
	m = Shifted$new(des)
	e10 = as.numeric(m$compute_estimate(estimate_type = "raw"))
	m$set_shift(20)
	e20 = as.numeric(m$compute_estimate(estimate_type = "raw"))
	expect_equal(e20 - e10, 10)
})

test_that("a pooled call does not inherit the caller's stored testing type or information preference", {
	skip_on_cran()
	for (cl in c("InferenceIncidLogRegr", "InferenceCountPoisson")) {
		base = unified_api_fixture_object(cl)
		if (is.null(base)) next
		ref = suppressWarnings(as.numeric(base$duplicate()$compute_ci(estimand = "marginal_mean_diff", procedure = edi_wald())))
		o = base$duplicate(); edi_test_removed_method(o, "set_testing_type")("score")
		expect_equal(suppressWarnings(as.numeric(o$compute_ci(estimand = "marginal_mean_diff", procedure = edi_wald()))), ref, info = cl)
		expect_identical(edi_test_removed_method(o, "get_testing_type")(), "score")
		o2 = base$duplicate(); edi_test_removed_method(o2, "set_information_preference")("observed")
		expect_equal(suppressWarnings(as.numeric(o2$compute_ci(estimand = "marginal_mean_diff", procedure = edi_wald()))), ref, info = cl)
		expect_identical(edi_test_removed_method(o2, "get_information_preference")(), "observed")
	}
})
