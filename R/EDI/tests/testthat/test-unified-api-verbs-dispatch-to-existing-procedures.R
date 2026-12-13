# v1.1.0-TODO-299 (unified_procedure_api.md TODO-3 / TODO-4, §3, §6): each verb with an explicit spec
# returns what today's method for the same procedure returns, wrapped in an edi_result that carries the
# resolved spec; compute_estimate() keeps its old behaviour for the internal callers (no verb argument)
# and becomes the verb when given one. The full golden comparison is
# R/package_tests/unified_api_golden/gate_unified_api_phase1.R.

test_that("explicit specs reproduce the old methods (Wald, likelihood tests, jackknife, bootstrap, randomization)", {
	skip_on_cran()
	inf = unified_api_fixture_object("InferenceIncidLogRegr")
	fresh = function() unified_api_fixture_object("InferenceIncidLogRegr")$duplicate()
	# the old Wald methods are the class's own SE (the default edi_wald() is HC2 since hc_sandwich_standard_errors_all_classes.md TODO-10)
	expect_equal(as.numeric(fresh()$compute_ci(procedure = edi_wald(se = "class_default"))), as.numeric(edi_test_removed_method(fresh(), "compute_wald_confidence_interval")()))
	expect_equal(as.numeric(fresh()$compute_pval(delta = 0.2, procedure = edi_wald(se = "class_default"))), edi_test_removed_method(fresh(), "compute_wald_two_sided_pval")(delta = 0.2))
	expect_equal(as.numeric(fresh()$compute_pval(procedure = "score")), edi_test_removed_method(fresh(), "compute_score_two_sided_pval")())
	expect_equal(as.numeric(fresh()$compute_ci(procedure = edi_asymp(test = "lik_ratio"))), as.numeric(edi_test_removed_method(fresh(), "compute_lik_ratio_confidence_interval")()))
	expect_equal(as.numeric(fresh()$compute_se(procedure = edi_jackknife())), edi_test_removed_method(fresh(), "compute_jackknife_std_error")())
	expect_equal(as.numeric(fresh()$compute_ci(procedure = edi_wald(se = edi_jackknife()))), as.numeric(edi_test_removed_method(fresh(), "compute_jackknife_wald_confidence_interval")()))
	o = fresh(); o$set_seed(5L); set.seed(5L)
	old = edi_test_removed_method(o, "compute_bootstrap_two_sided_pval")(B = 49, type = "percentile", show_progress = FALSE)
	expect_equal(as.numeric(fresh()$compute_pval(procedure = edi_bootstrap(B = 49, type = "percentile", seed = 5L))), old)
	ols = function() unified_api_fixture_object("InferenceContinOLS")$duplicate()
	o = ols(); o$set_seed(5L); set.seed(5L)
	old = edi_test_removed_method(o, "compute_rand_confidence_interval")(r = 99, show_progress = FALSE)
	expect_equal(as.numeric(ols()$compute_ci(procedure = edi_randomization(r = 99, seed = 5L, statistic = "estimate"))), as.numeric(old))
	# a refusal of the old method is a refusal of the verb (randomization CI on incidence)
	expect_error(fresh()$compute_ci(procedure = edi_randomization(r = 99, seed = 5L)))
	# a non-default information preference runs the asymptotic method under that preference
	o = fresh(); edi_test_removed_method(o, "set_information_preference")("observed")
	expect_equal(as.numeric(fresh()$compute_ci(procedure = edi_wald(information = "observed"))), as.numeric(edi_test_removed_method(o, "compute_asymp_confidence_interval")()))
	# the per-call state is restored afterwards
	o = fresh()
	o$compute_ci(procedure = edi_asymp(test = "score", information = "observed"))
	expect_identical(edi_test_removed_method(o, "get_information_preference")(), "auto")
	expect_identical(edi_test_removed_method(o, "get_testing_type")(), "wald")
})

test_that("edi_result behaves as a number and carries its resolved spec", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	ci = ols$compute_ci(alpha = 0.1)
	expect_s3_class(ci, "edi_result")
	expect_length(ci, 2L)
	expect_true(is.numeric(ci[2] - ci[1]))
	expect_true(all(names(attributes(as.numeric(ci))) %in% "names"))
	s = procedure_used(ci)
	expect_s3_class(s, "edi_spec_wald")
	# DECISION-v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md TODO-10): HC2 + Bell-McCaffrey df on OLS
	expect_identical(s$args$se, "HC2")
	expect_identical(s$args$df, "bell_mccaffrey")
	expect_identical(attr(ci, "alpha"), 0.1)
	expect_output(print(ci), "90% CI for the treatment effect")
	expect_output(print(ci), "edi_wald")
	p = ols$compute_pval(procedure = edi_wald())
	expect_identical(test_statistic(p)$name, "t")
	expect_equal(as.numeric(p), 2 * stats::pt(-abs(test_statistic(p)$statistic), test_statistic(p)$df))
	expect_error(resampled_draws(p), class = "edi_no_draws")
	# the class's own SE (compute_se() defaults to HC2 since hc_sandwich_standard_errors_all_classes.md TODO-10)
	se = ols$compute_se(procedure = edi_wald(se = "class_default"))
	ref = ols$duplicate(); invisible(ref$compute_estimate(estimate_only = FALSE))
	expect_equal(as.numeric(se), ref$.__enclos_env__$private$cached_values$s_beta_hat_T)
	lr = ols$compute_pval(procedure = edi_asymp(test = "lik_ratio"))
	expect_identical(attr(lr, "estimate_type"), "raw (ignored by this test)")
})

test_that("compute_estimate(): bare call unchanged, verb arguments return an edi_result with estimated_bias()", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	plain = ols$compute_estimate()
	expect_false(inherits(plain, "edi_result"))
	expect_identical(ols$compute_estimate(estimate_only = TRUE), ols$.__enclos_env__$private$compute_estimate_impl(estimate_only = TRUE))
	e = ols$compute_estimate(estimate_type = "auto")
	expect_s3_class(e, "edi_result")
	expect_equal(as.numeric(e), plain)
	expect_identical(attr(e, "estimate_type"), "raw")
	jb = ols$compute_estimate(estimate_type = "jackknife_bc")
	expect_equal(as.numeric(jb), edi_test_removed_method(ols, "compute_jackknife_estimate")())
	expect_equal(estimated_bias(jb), edi_test_removed_method(ols, "compute_jackknife_bias_estimate")())
	# the stored type is untouched by the per-call type
	expect_identical(edi_test_get_estimate_type(ols), "raw")
	expect_error(ols$compute_estimate(estimate_type = "raw", estimate_only = TRUE), class = "edi_invalid_argument")
	expect_error(ols$compute_estimate(estimate_type = "raw", procedure = edi_jackknife()), class = "edi_invalid_argument")
})

test_that("compute_estimate() is wrapped on lazily installed classes and on duplicates", {
	skip_on_cran()
	nb = unified_api_fixture_object("InferenceCountNegBin")
	skip_if(is.null(nb), "InferenceCountNegBin fixture unavailable")
	expect_false(is.null(nb$.__enclos_env__$private$compute_estimate_impl))
	expect_s3_class(nb$compute_estimate(estimate_type = "raw"), "edi_result")
	ols = unified_api_fixture_object("InferenceContinOLS")
	d = ols$duplicate()
	d$.__enclos_env__$private$y = d$.__enclos_env__$private$y * 2
	d$.__enclos_env__$private$cached_values = list()
	expect_equal(as.numeric(d$compute_estimate(estimate_type = "raw")), 2 * as.numeric(ols$compute_estimate()), tolerance = 1e-8)
})

test_that("get_summary() with unified arguments builds the treatment row from the verbs", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	tab = NULL
	expect_output(tab <- ols$get_summary(procedure = edi_wald()), "treatment")
	# (the table has the beta_j rows after the treatment row since v1.1.0-TODO-298 / unified_procedure_api.md TODO-8)
	expect_equal(tab["treatment", "Estimate"], as.numeric(ols$compute_estimate()))
	expect_equal(unname(c(tab["treatment", 4L], tab["treatment", 5L])), as.numeric(ols$compute_ci(procedure = edi_wald())))
	expect_output(ols$get_summary(), "Estimate")
})

test_that("get_subsampling_sensitivity() takes an edi_subsampling() spec", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	o2 = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	a = ols$get_subsampling_sensitivity(procedure = edi_subsampling(B = 25, seed = 9L), control = edi_control(show_progress = FALSE))
	o2$set_seed(9L); set.seed(9L)
	b = edi_test_removed_method(o2, "compute_subsampling_sensitivity")(B = 25, show_progress = FALSE)
	strip = function(x) { if (is.list(x)) { x$elapsed_sec = NULL; lapply(x, strip) } else x }
	expect_equal(strip(a), strip(b))
})
