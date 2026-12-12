# v1.1.0-TODO-299 (unified_procedure_api.md §6, Phase 4 review): a result's lazy draws handle recomputes the draws
# on first access. It refused a data change but not a model-state change (e.g. set_optimization_alg()), so the
# draws were recomputed under the new state and memoized under the old state's key. A recomputation under another
# model state is now refused with edi_no_draws; draws already computed (or memoized under the result's state) are
# still returned.

test_that("resampled_draws() of a lazy handle refuses a recomputation after the model state changed", {
	skip_on_cran()
	inf = unified_api_fixture_object("InferenceIncidLogRegr", "incidence")
	skip_if(is.null(inf))
	inf = inf$duplicate()
	r = inf$compute_se(procedure = edi_jackknife(unit = "block"))
	ref = attr(r, "edi_draws")
	skip_if(!is.environment(ref) || is.null(ref$plan), "this result carries its draws, not a lazy handle")
	before = EDI:::edi_unified_state_key(inf$.__enclos_env__$private)
	inf$set_optimization_alg(if (identical(inf$get_optimization_alg(), "newton_raphson")) "lbfgs" else "newton_raphson")
	expect_false(identical(EDI:::edi_unified_state_key(inf$.__enclos_env__$private), before))
	expect_error(resampled_draws(r), class = "edi_no_draws")
	# nothing was memoized under the old state's key
	expect_null(EDI:::edi_unified_memo_get(inf$.__enclos_env__$private, ref$key))
})

test_that("draws computed before the model state changed are still returned", {
	skip_on_cran()
	inf = unified_api_fixture_object("InferenceIncidLogRegr", "incidence")
	skip_if(is.null(inf))
	inf = inf$duplicate()
	r = inf$compute_se(procedure = edi_jackknife(unit = "block"))
	d = resampled_draws(r)
	expect_gt(length(d), 1L)
	inf$set_optimization_alg(if (identical(inf$get_optimization_alg(), "newton_raphson")) "lbfgs" else "newton_raphson")
	expect_identical(resampled_draws(r), d)
	# a second result from before the change finds the memoized draws under its own state's key
	inf2 = unified_api_fixture_object("InferenceIncidLogRegr", "incidence")$duplicate()
	r1 = inf2$compute_se(procedure = edi_jackknife(unit = "block"))
	r2 = inf2$compute_pval(procedure = edi_wald(se = edi_jackknife(unit = "block")))
	d1 = resampled_draws(r1)
	inf2$set_optimization_alg(if (identical(inf2$get_optimization_alg(), "newton_raphson")) "lbfgs" else "newton_raphson")
	ref2 = attr(r2, "edi_draws")
	if (is.environment(ref2) && identical(ref2$key, attr(r1, "edi_draws")$key)) expect_identical(resampled_draws(r2), d1)
})
