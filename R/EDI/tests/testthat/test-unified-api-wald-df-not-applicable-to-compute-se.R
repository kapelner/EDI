# v1.1.0-TODO-299 (Phase 4 review), DECISION-v1.1.0-TODO-294g: compute_se() does not read edi_wald(df = ), so
# for compute_se() the df resolves to "not_applicable" whether given or not. The SE, its spec and its memo entry
# are the same for every df (an explicit df used to be ignored by the value but kept in the memo key, so each
# df recomputed and cached a separate copy).

test_that("compute_se(edi_wald(df = )) resolves df to not_applicable and shares one memo entry", {
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	ols$clear_cache()
	s0 = ols$compute_se(procedure = edi_wald())
	n0 = ols$cache_size()[["entries"]]
	for (df in list(5, 30, Inf, "normal", "class_default")) {
		s = ols$compute_se(procedure = edi_wald(df = df))
		expect_identical(as.numeric(s), as.numeric(s0), info = format(df))
		expect_identical(procedure_used(s)$args$df, "not_applicable", info = format(df))
	}
	expect_identical(ols$cache_size()[["entries"]], n0)
	# the interval still uses its df
	ci = ols$compute_ci(procedure = edi_wald(df = 5))
	expect_identical(procedure_used(ci)$args$df, 5)
})
