# v1.1.0-TODO-299 (unified_procedure_api.md §7, Phase 4 review): get_summary(procedure = ) takes its SE column from
# compute_se() with a spec built from the CI's procedure, keeping only the arguments the schema applies to
# compute_se() (B, seed, weights, resample, se, unit, ...). Passing the CI's whole resolved spec made compute_se()
# refuse the bootstrap `type` (the SE was NA with an "invalid `type`" note).
# (v1.1.0-TODO-298 / unified_procedure_api.md TODO-8: the table now also has the beta_j rows, so the treatment row is read by name.)

test_that("get_summary() with a typed bootstrap spec reports the bootstrap SE of the same B and seed", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	for (type in c("percentile", "basic")) {
		tab = NULL
		expect_output(tab <- ols$get_summary(procedure = edi_bootstrap(B = 99, type = type, seed = 3L)), "treatment")
		# (a CI-only type such as "basic" has no p-value, which its own note says; never an SE note)
		expect_false(any(startsWith(attr(tab, "notes") %||% character(), "SE:")), info = type)
		se = as.numeric(ols$compute_se(procedure = edi_bootstrap(B = 99, seed = 3L)))
		expect_true(is.finite(tab["treatment", "Std. Error"]), info = type)
		expect_equal(tab["treatment", "Std. Error"], se, info = type)
	}
})

test_that("get_summary() with a jackknife-Wald or explicit-df Wald spec reports the matching SE", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	tab = NULL
	expect_output(tab <- ols$get_summary(procedure = edi_wald(se = edi_jackknife(unit = "block"))), "treatment")
	expect_length(attr(tab, "notes"), 0L)
	expect_equal(tab["treatment", "Std. Error"], as.numeric(ols$compute_se(procedure = edi_wald(se = edi_jackknife(unit = "block")))))
	expect_output(tab <- ols$get_summary(procedure = edi_wald(df = 12)), "treatment")
	expect_length(attr(tab, "notes"), 0L)
	expect_equal(tab["treatment", "Std. Error"], as.numeric(ols$compute_se()))
})

test_that("the SE spec keeps the SE arguments and drops the others", {
	sp = EDI:::edi_unified_se_spec_of(edi_bootstrap(B = 99, type = "bca", seed = 5L, weights = "bayesian"))
	expect_identical(sp$args$B, 99L)
	expect_identical(sp$args$seed, 5L)
	expect_identical(sp$args$weights, "bayesian")
	expect_identical(sp$args$type, "auto")
})
