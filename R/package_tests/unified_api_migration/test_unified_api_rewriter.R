# v1.1.0-TODO-299 (unified_procedure_api.md §14, Phase 3): unit tests of the testthat rewriter.
# Run from the repo's R/ directory (no package load needed):
#   Rscript -e 'testthat::test_file("package_tests/unified_api_migration/test_unified_api_rewriter.R")'

library(testthat)
here = if (file.exists("unified_api_rewriter.R")) "." else file.path("package_tests", "unified_api_migration")
source(file.path(here, "unified_api_rewriter.R"))
rules = uar_load_map(file.path(here, "..", "..", "EDI", "inst", "extdata", "unified_api_migration_map.csv"))
facts = uar_load_facts(here)

rw = function(code) uar_rewrite_text(paste0(code, "\n"), rules, facts)
rwt = function(code) sub("\n$", "", rw(code)$text)
types = function(code) rw(code)$events$type

test_that("plain method calls become verbs with the mapped arguments", {
	expect_equal(rwt("ci = inf$compute_wald_confidence_interval(0.1)"), "ci = inf$compute_ci(alpha = 0.1, procedure = edi_wald())")
	expect_equal(rwt("p = inf$compute_score_two_sided_pval(delta = 0.2)"),
		"p = inf$compute_pval(delta = 0.2, procedure = edi_asymp(test = \"score\"))")
	expect_equal(rwt("p = inf$compute_bootstrap_two_sided_pval(B = 49, type = \"percentile\", show_progress = FALSE)"),
		"p = inf$compute_pval(procedure = edi_bootstrap(B = 49, type = \"percentile\"), control = edi_control(show_progress = FALSE))")
	expect_equal(rwt("se = inf$compute_jackknife_std_error()"), "se = inf$compute_se(procedure = edi_jackknife())")
	expect_equal(rwt("ci = inf$compute_jackknife_wald_confidence_interval(unit = \"block\")"),
		"ci = inf$compute_ci(procedure = edi_wald(se = edi_jackknife(unit = \"block\")))")
	expect_equal(rwt("b = inf$compute_jackknife_bias_estimate()"),
		"b = estimated_bias(inf$compute_estimate(estimate_type = \"jackknife_bc\", procedure = edi_jackknife()))")
	expect_equal(rwt("d = inf$approximate_bootstrap_distribution_beta_hat_T(B = 20)"),
		"d = resampled_draws(inf$compute_se(procedure = edi_bootstrap(B = 20)))")
})

test_that("multi-line calls, nested objects and pipes are rewritten", {
	expect_equal(rwt("x = fx$inf$compute_rand_two_sided_pval(\n\tr = 99,\n\tshow_progress = FALSE\n)"),
		"x = fx$inf$compute_pval(procedure = edi_randomization(r = 99), control = edi_control(show_progress = FALSE))")
	expect_equal(rwt("inf$compute_asymp_two_sided_pval() |> expect_lt(0.05)"),
		"inf$compute_pval(procedure = edi_wald()) |> expect_lt(0.05)")
})

test_that("value maps, numerics and the ci_search_control expansion", {
	# transform_responses is dropped: the shift is set by the estimand (DECISION-v1.1.0-TODO-299t (c), v1.1.0-TODO-299 Phase 4 item R2)
	expect_equal(rwt("p = inf$compute_rand_two_sided_pval(r = 9, transform_responses = \"log\")"),
		"p = inf$compute_pval(procedure = edi_randomization(r = 9))")
	expect_equal(rwt("p = inf$compute_rand_two_sided_pval(r = 9, transform_responses = \"none\")"),
		"p = inf$compute_pval(procedure = edi_randomization(r = 9))")
	expect_equal(rwt("d = inf$approximate_randomization_distribution_beta_hat_T(r = 9, transform_responses = \"none\")"),
		"d = resampled_draws(inf$compute_pval(procedure = edi_randomization(r = 9)))")
	expect_equal(rwt("p = inf$compute_rand_two_sided_pval(r = 9, type = \"score\")"),
		"p = inf$compute_pval(procedure = edi_randomization(r = 9, statistic = \"score\"))")
	expect_equal(rwt("p = inf$compute_rand_two_sided_pval(r = 9, type = NULL)"),
		"p = inf$compute_pval(procedure = edi_randomization(r = 9))")
	expect_equal(rwt("ci = inf$compute_rand_confidence_interval(r = 9, ci_search_control = list(seed = 3, max_expansions = 2, fallback = FALSE))"),
		"ci = inf$compute_ci(procedure = edi_randomization(r = 9, on_search_failure = \"na\"), control = edi_control(numerics = edi_numerics(ci_search_seed = 3, max_expansions = 2)))")
	expect_equal(rwt("p = inf$compute_exact_two_sided_pval_for_treatment_effect(type = \"Zhang\", args_for_type = list(Zhang = list(combination_method = \"Stouffer\")))"),
		"p = inf$compute_pval(procedure = edi_exact(type = \"Zhang\", combination = \"Stouffer\"))")
	expect_equal(rwt("ci = inf$compute_lik_ratio_bootstrap_confidence_interval(B = 19, root_tolerance = 1e-6)"),
		"ci = inf$compute_ci(procedure = edi_param_bootstrap(B = 19), control = edi_control(numerics = edi_numerics(root_tolerance = 1e-6)))")
})

test_that("an unmapped or unknown argument leaves the call as residue", {
	r = rw("p = inf$compute_rand_two_sided_pval(r = 9, args_for_type = x)")
	expect_equal(sub("\n$", "", r$text), "p = inf$compute_rand_two_sided_pval(r = 9, args_for_type = x)")
	expect_true("residue" %in% r$events$type)
	expect_true("residue" %in% types("p = inf$compute_asymp_two_sided_pval(bogus = 1)"))
	expect_true("residue" %in% types("p = inf$compute_bootstrap_two_sided_pval(...)"))
	expect_true("residue" %in% types("m = \"compute_asymp_two_sided_pval\"; inf[[m]]()"))
})

test_that("a literal testing-type setter becomes the per-call spec and is deleted", {
	code = "test_that(\"x\", {\n\tinf = InferenceIncidLogRegr$new(des)\n\tinf$set_testing_type(\"score\")\n\tp = inf$compute_asymp_two_sided_pval()\n\tci = inf$compute_asymp_confidence_interval(0.1)\n\texpect_lt(p, 0.5)\n})"
	out = rwt(code)
	expect_false(grepl("set_testing_type", out))
	expect_true(grepl("p = inf$compute_pval(procedure = edi_asymp(test = \"score\"))", out, fixed = TRUE))
	expect_true(grepl("ci = inf$compute_ci(alpha = 0.1, procedure = edi_asymp(test = \"score\"))", out, fixed = TRUE))
	# wald setter -> edi_wald()
	out = rwt("inf$set_testing_type(\"wald\")\np = inf$compute_asymp_two_sided_pval()")
	expect_equal(out, "p = inf$compute_pval(procedure = edi_wald())")
})

test_that("a loop variable testing type uses the character shorthand", {
	out = rwt("for (tt in c(\"score\", \"lik_ratio\")) {\n\tinf$set_testing_type(tt)\n\tp = inf$compute_asymp_two_sided_pval()\n\texpect_true(p > 0)\n}")
	expect_false(grepl("set_testing_type", out))
	expect_true(grepl("p = inf$compute_pval(procedure = tt)", out, fixed = TRUE))
})

test_that("a call that runs before the setter in a loop body is unknown: residue, setter kept", {
	r = rw("for (tt in c(\"score\", \"lik_ratio\")) {\n\tp = inf$compute_asymp_two_sided_pval()\n\tinf$set_testing_type(tt)\n}")
	expect_true(grepl("set_testing_type(tt)", r$text, fixed = TRUE))
	expect_true(all(c("residue", "setter_kept") %in% r$events$type))
})

test_that("branches that disagree make the state unknown after the if", {
	r = rw("if (a) inf$set_testing_type(\"score\") else inf$set_testing_type(\"lik_ratio\")\np = inf$compute_asymp_two_sided_pval()")
	expect_true("residue" %in% r$events$type)
	expect_true(grepl("compute_asymp_two_sided_pval", r$text, fixed = TRUE))
})

test_that("an object passed to a helper after a setter keeps the setter", {
	r = rw("inf$set_testing_type(\"score\")\np = inf$compute_asymp_two_sided_pval()\ncheck_it(inf)")
	expect_true(grepl("set_testing_type", r$text, fixed = TRUE))
	expect_true(grepl("inf$compute_pval(procedure = edi_asymp(test = \"score\"))", r$text, fixed = TRUE))
	expect_true("setter_kept" %in% r$events$type)
})

test_that("setters inside expect_error() are left alone as Phase 4 candidates", {
	r = rw("expect_error(inf$set_testing_type(\"bogus\"))\np = inf$compute_asymp_two_sided_pval()")
	expect_true(grepl("expect_error(inf$set_testing_type(\"bogus\"))", r$text, fixed = TRUE))
	expect_true(grepl("p = inf$compute_pval(procedure = edi_wald())", r$text, fixed = TRUE))
})

test_that("estimand and estimate-type setters thread into every verb and compute_estimate()", {
	out = rwt("inf$set_estimand(\"marginal_mean_diff\")\nest = inf$compute_estimate()\nci = inf$compute_wald_confidence_interval()\nexpect_true(est > 0)")
	expect_false(grepl("set_estimand", out))
	expect_true(grepl("est = inf$compute_estimate(estimand = \"marginal_mean_diff\")", out, fixed = TRUE))
	expect_true(grepl("ci = inf$compute_ci(estimand = \"marginal_mean_diff\", procedure = edi_wald())", out, fixed = TRUE))
	# a setter back to the default stops threading
	out = rwt("inf$set_estimand(\"marginal_ratio\")\na = inf$compute_estimate()\ninf$set_estimand(\"conditional\")\nb = inf$compute_estimate()\nexpect_true(a > b)")
	expect_true(grepl("b = inf$compute_estimate()\n", paste0(out, "\n"), fixed = TRUE))
	# private access after an estimand setter keeps it
	r = rw("inf$set_estimand(\"marginal_mean_diff\")\nexpect_false(inf$.__enclos_env__$private$x)")
	expect_true(grepl("set_estimand", r$text, fixed = TRUE))
})

test_that("information preference and likelihood variance become spec arguments", {
	out = rwt("inf$set_information_preference(\"observed\")\nci = inf$compute_asymp_confidence_interval()")
	expect_equal(out, "ci = inf$compute_ci(procedure = edi_wald(information = \"observed\"))")
	out = rwt("inf$set_likelihood_test_variance(\"robust\")\np = inf$compute_score_two_sided_pval()")
	expect_equal(out, "p = inf$compute_pval(procedure = edi_asymp(test = \"score\", variance = \"robust\"))")
	out = rwt("inf$set_information_preference(\"auto\")\np = inf$compute_wald_two_sided_pval()")
	expect_equal(out, "p = inf$compute_pval(procedure = edi_wald())")
})

test_that("results that reach an equality check are stripped, others are not", {
	expect_equal(rwt("expect_equal(inf$compute_wald_two_sided_pval(), 0.1)"),
		"expect_equal(edi_result_strip(inf$compute_pval(procedure = edi_wald())), 0.1)")
	out = rwt("test_that(\"a\", {\n\tp = inf$compute_wald_two_sided_pval()\n\texpect_identical(p, q)\n})")
	expect_true(grepl("p = edi_result_strip(inf$compute_pval(procedure = edi_wald()))", out, fixed = TRUE))
	out = rwt("test_that(\"a\", {\n\tp = inf$compute_wald_two_sided_pval()\n\texpect_true(p < 0.5)\n\texpect_lt(p, 1)\n})")
	expect_false(grepl("edi_result_strip", out, fixed = TRUE))
	out = rwt("test_that(\"a\", {\n\tci = suppressWarnings(inf$compute_wald_confidence_interval())\n\texpect_equal(unname(ci), c(1, 2))\n})")
	expect_true(grepl("ci = suppressWarnings(edi_result_strip(inf$compute_ci(procedure = edi_wald())))", out, fixed = TRUE))
	out = rwt("f = function(i) i$compute_wald_two_sided_pval()")
	expect_true(grepl("edi_result_strip", out, fixed = TRUE))
})

test_that("compute_asymp_*() on the classes with a native asymptotic test uses edi_asymp(test = \"native\")", {
	out = rwt("inf = InferenceSurvivalKMDiff$new(des)\np = inf$compute_asymp_two_sided_pval()")
	expect_true(grepl("p = inf$compute_pval(procedure = edi_asymp(test = \"native\"))", out, fixed = TRUE))
	out = rwt("cls = InferenceSurvivalKMDiff\np = make(cls)$compute_asymp_two_sided_pval()")
	expect_true(grepl("procedure = \"auto\"", out, fixed = TRUE))
})

test_that("registry getters stay (Phase 4 picks the public accessor) and are reported", {
	expect_equal(rwt("tt = inf$get_supported_rand_bootstrap_pval_types()"), "tt = inf$get_supported_rand_bootstrap_pval_types()")
	expect_true("residue" %in% types("tt = inf$get_supported_rand_bootstrap_pval_types()"))
	expect_true("residue" %in% types("expect_equal(inf$get_testing_type(), \"wald\")"))
})

test_that("class-internal calls are left alone", {
	expect_true("residue" %in% types("f = function() self$compute_wald_confidence_interval()"))
})

test_that("old default-valued debug / rand_bootstrap_draws are dropped, other values stay residue", {
	expect_equal(rwt("d = inf$approximate_bootstrap_distribution_beta_hat_T(B = 9, debug = FALSE)"),
		"d = resampled_draws(inf$compute_se(procedure = edi_bootstrap(B = 9)))")
	expect_true("residue" %in% types("d = inf$approximate_bootstrap_distribution_beta_hat_T(B = 9, debug = TRUE)"))
})

test_that("an unknown class in a file that uses a native-test class resolves through procedure = \"auto\"", {
	out = rwt("x = InferenceSurvivalKMDiff\np = make_inf()$compute_asymp_two_sided_pval()")
	expect_true(grepl("make_inf()$compute_pval(procedure = \"auto\")", out, fixed = TRUE))
})

test_that("a value through expect_no_warning() or from a chained constructor is still stripped", {
	out = rwt("test_that(\"a\", {\n\tp <- expect_no_warning(inf$compute_wald_two_sided_pval())\n\texpect_equal(p, q)\n})")
	expect_true(grepl("expect_no_warning(edi_result_strip(", out, fixed = TRUE))
	out = rwt("expect_equal(Cls$new(des)$compute_score_two_sided_pval(delta = d), 0.05)")
	expect_true(startsWith(out, "expect_equal(edi_result_strip(Cls$new(des)$compute_pval("))
})

test_that("when one setter of a switch must stay, the later setters of that switch stay too", {
	r = rw("expect_silent(inf$set_estimand(\"marginal_mean_diff\"))\na = inf$compute_estimate()\ninf$set_estimand(\"conditional\")\nb = inf$compute_estimate()\nexpect_true(a > b)")
	expect_true(grepl("inf$set_estimand(\"conditional\")", r$text, fixed = TRUE))
})
