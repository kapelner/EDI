# v1.1.0-TODO-299 (unified_procedure_api.md, Phase 3 follow-up), owner rulings DECISION-v1.1.0-TODO-299ad:
# (b) a parametric-bootstrap verb result carries its run diagnostics in attr(result, "diagnostics")
#     (param_bootstrap for the likelihood-ratio replicate run, param_bootstrap_estimate for the replicate-estimate run);
# (c) the list-valued m / b selector form is refused with a message naming the two-step replacement;
# (d) estimate_type = "jackknife_bc" on a class with a declared jackknife reason is refused with that reason.

pb_logit_fixture = function(seed = 11L, n = 80L) {
	set.seed(seed)
	des = DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	X = data.frame(x1 = rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(n, 1, plogis(0.3 + 0.5 * des$get_w() + X$x1)))
	inf = InferenceIncidLogRegr$new(des, verbose = FALSE)
	inf$num_cores = 1L
	inf
}

test_that("an LR parametric-bootstrap p-value carries its replicate run in attr(, \"diagnostics\")$param_bootstrap", {
	inf = pb_logit_fixture()
	p = inf$compute_pval(procedure = edi_param_bootstrap(B = 9L), control = edi_control(show_progress = FALSE))
	d = attr(p, "diagnostics")$param_bootstrap
	expect_true(is.list(d))
	expect_equal(d$B, 9L)
	expect_equal(d$n_success + d$n_failure, d$B)
	expect_equal(sum(unlist(d$reason_counts, use.names = FALSE)), d$B)
	expect_true(is.logical(d$used_reusable_worker) && is.logical(d$used_deterministic_mode))
	expect_null(attr(p, "diagnostics")$param_bootstrap_estimate)
	# The object is left as it was: the 1.0.x getter is not filled by a verb call.
	expect_null(inf$get_last_param_bootstrap_diagnostics())
	# The LR interval carries the last inverted run too.
	ci = inf$compute_ci(alpha = 0.2, procedure = edi_param_bootstrap(B = 9L), control = edi_control(show_progress = FALSE))
	expect_true(is.list(attr(ci, "diagnostics")$param_bootstrap))
})

test_that("replicate-estimate runs carry attr(, \"diagnostics\")$param_bootstrap_estimate on every verb", {
	inf = pb_logit_fixture(seed = 12L)
	spec = edi_param_bootstrap(statistic = "estimate", B = 7L)
	ctl = edi_control(show_progress = FALSE, min_number_usable_samples = 1L)
	for (res in list(inf$compute_estimate(estimate_type = "param_bootstrap", procedure = spec, control = ctl),
			inf$compute_ci(alpha = 0.2, procedure = spec, control = ctl),
			inf$compute_pval(procedure = spec, control = ctl))) {
		d = attr(res, "diagnostics")$param_bootstrap_estimate
		expect_true(is.list(d))
		expect_equal(d$B, 7L)
		expect_equal(d$n_success + d$n_failure, d$B)
		expect_length(d$replicate_estimates, 7L)
		expect_true(is.finite(d$raw_estimate))
	}
	expect_null(inf$get_last_param_bootstrap_estimate_diagnostics())
})

test_that("a list-valued m or b is refused with the two-step replacement named", {
	expect_error(edi_bootstrap(m = list(B = 30, alpha = 0.1)), class = "edi_invalid_argument")
	expect_error(edi_bootstrap(m = list(B = 30)), "select_optimal_m_out_of_n_bootstrap(...)$m_optimal", fixed = TRUE)
	expect_error(edi_subsampling(b = list(B = 30)), class = "edi_invalid_argument")
	expect_error(edi_subsampling(b = list(B = 30)), "select_optimal_b_subsampling(...)$b_optimal", fixed = TRUE)
	# The two-step replacement runs.
	set.seed(3); n = 60
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rnorm(n) + 0.5 * des$get_w())
	inf = InferenceAllSimpleAverageDiff$new(des, verbose = FALSE)
	b = inf$select_optimal_b_subsampling(B = 20, alpha = 0.1, show_progress = FALSE)$b_optimal
	expect_true(is.finite(inf$compute_pval(procedure = edi_subsampling(b = b, B = 20), control = edi_control(show_progress = FALSE))))
})

test_that("jackknife_bc on a class with a declared jackknife reason is refused with that reason", {
	set.seed(4); n = 40
	d = DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	d$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); d$assign_w_to_all_subjects()
	d$add_all_subject_responses(rnbinom(n, size = 2, mu = 3))
	inf = InferenceCountNegBin$new(d, verbose = FALSE)
	err = tryCatch(inf$compute_estimate(estimate_type = "jackknife_bc"), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure_error")
	expect_s3_class(err, "edi_estimate_type_not_supported")
	expect_identical(err$reason, "negbin_jackknife_not_supported")
	expect_identical(err$estimate_type, "jackknife_bc")
	# Any verb running the jackknife_bc type is refused the same way.
	expect_error(inf$compute_ci(estimate_type = "jackknife_bc", procedure = edi_bootstrap(B = 21)), class = "edi_unsupported_procedure_error")
	# A class without a declared jackknife reason keeps the plain estimate-type refusal.
	ols = InferenceContinOLS$new({
		dd = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
		dd$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); dd$assign_w_to_all_subjects(); dd$add_all_subject_responses(rnorm(n)); dd
	}, verbose = FALSE)
	if (!("jackknife_bc" %in% ols$get_supported_estimate_types())) {
		err2 = tryCatch(ols$compute_estimate(estimate_type = "jackknife_bc"), error = function(e) e)
		expect_s3_class(err2, "edi_estimate_type_not_supported")
		expect_false(inherits(err2, "edi_unsupported_procedure_error"))
	}
})
