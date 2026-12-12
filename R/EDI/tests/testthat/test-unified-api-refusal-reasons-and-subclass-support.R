# v1.1.0-TODO-299 (unified_procedure_api.md, Phase 3 follow-up): three verb fixes found by the testthat rewrite.
# (a) A verb refusal carries the class's (or design's) specific reason, as the 1.0.x method did, with the
#     registry's generic reason kept in `registry_reason` and in the message.
# (b) The asymptotic / Wald p-value verb raises a procedure-NA warning once per call (InferenceSurvivalKMDiff's
#     edi_km_median_not_reached_warning came twice: once from the p-value, once from the statistic).
# (c) A subclass absent from the class-support table inherits its ancestor's entry, with the testing types and
#     capabilities read live from the object (a subclass that opts in to the exact Bartlett test runs it).

refusal_of = function(expr) tryCatch(expr, error = function(e) e)

test_that("a verb refusal carries the class's specific reason and keeps the registry's generic reason", {
	set.seed(6); n = 40
	d = DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	d$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	d$assign_w_to_all_subjects()
	d$add_all_subject_responses(rexp(n))
	reasons = EDI:::EDI_INFERENCE_UNSUPPORTED_PROCEDURE_REASONS
	for (cls in c("InferenceSurvivalLogRank", "InferenceSurvivalKMDiff")) {
		inf = suppressWarnings(get(cls)$new(d, verbose = FALSE))
		err = refusal_of(inf$compute_ci(procedure = edi_randomization(r = 21), control = edi_control(show_progress = FALSE)))
		expect_s3_class(err, "edi_unsupported_procedure_error")
		expect_identical(err$reason, reasons[[cls]]$randomization_ci$reason, info = cls)
		expect_identical(err$registry_reason, "randomization_ci_not_supported", info = cls)
		expect_match(conditionMessage(err), reasons[[cls]]$randomization_ci$reason, fixed = TRUE)
		expect_match(conditionMessage(err), "randomization_ci_not_supported", fixed = TRUE)
	}
	# No class-specific reason: the generic one, in both fields.
	ols = InferenceContinOLS$new({
		dd = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
		dd$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); dd$assign_w_to_all_subjects(); dd$add_all_subject_responses(rnorm(n)); dd
	}, verbose = FALSE)
	err = refusal_of(ols$compute_pval(procedure = edi_exact()))
	expect_s3_class(err, "edi_unsupported_procedure_error")
	expect_identical(err$reason, err$registry_reason)
})

test_that("design refusals through the verbs carry the design's reason and the 1.0.x wording", {
	set.seed(7); n = 20
	obs = ObservationalDesign$new(response_type = "continuous", n = n, verbose = FALSE)
	obs$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	obs$assign_w_to_all_subjects(w_precomputed = rep(0:1, n / 2)); obs$add_all_subject_responses(rnorm(n))
	inf = InferenceContinOLS$new(obs, verbose = FALSE)
	err = refusal_of(inf$compute_pval(procedure = edi_randomization(r = 21), control = edi_control(show_progress = FALSE)))
	expect_s3_class(err, "edi_unsupported_procedure_error")
	expect_identical(err$reason, "design_has_no_randomization_draw")
	expect_identical(err$registry_reason, "randomization_test_not_supported")
	expect_match(conditionMessage(err), "no randomization mechanism to draw", fixed = TRUE)

	des = DesignSeqOneByOneEfron$new(n = n, response_type = "continuous", verbose = FALSE)
	for (i in seq_len(n)) {
		w = des$add_one_subject_to_experiment_and_assign(data.frame(x = rnorm(1)))
		des$add_one_subject_response(i, rnorm(1) + 0.3 * w)
	}
	seq_inf = InferenceContinOLS$new(des, verbose = FALSE)
	err = refusal_of(seq_inf$compute_ci(procedure = edi_bootstrap(B = 21), control = edi_control(show_progress = FALSE)))
	expect_s3_class(err, "edi_unsupported_procedure_error")
	expect_identical(err$reason, "design_restriction")
	expect_identical(err$registry_reason, "nonparametric_bootstrap_not_supported")
	expect_match(conditionMessage(err), "This method is not supported", fixed = TRUE)
})

test_that("the class's own jackknife reason is given for a jackknife SE inside edi_wald()", {
	set.seed(8); n = 30
	d = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	d$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); d$assign_w_to_all_subjects(); d$add_all_subject_responses(rnorm(n))
	inf = InferenceAllSimpleWilcox$new(d, verbose = FALSE)
	err = refusal_of(inf$compute_ci(procedure = edi_wald(se = edi_jackknife())))
	expect_s3_class(err, "edi_unsupported_procedure_error")
	expect_identical(err$reason, "wilcox_hl_jackknife_not_supported")
	expect_identical(err$registry_reason, "jackknife_not_supported")
})

test_that("an unsupported exact Bartlett test is refused with the Bartlett condition and its reason", {
	set.seed(9); n = 60
	d = DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	X = data.frame(x1 = rnorm(n)); d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
	d$add_all_subject_responses(rbinom(n, 1, plogis(0.3 + X$x1)))
	inf = InferenceIncidLogRegr$new(d, verbose = FALSE)
	err = refusal_of(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett_exact")))
	expect_s3_class(err, "edi_unsupported_procedure_error")
	expect_s3_class(err, "edi_bartlett_unsupported")
	expect_identical(err$registry_reason, "asymp_test_not_supported")
	expect_match(conditionMessage(err), "no exact (closed-form) Bartlett correction factor", fixed = TRUE)
})

test_that("the asymptotic p-value verb explains a median that is not reached once per call", {
	n_T = 10; n_C = 10; n = n_T + n_C
	des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = seq_len(n) / n))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	y = numeric(n); dead = numeric(n)
	y[w == 1] = 1:10; dead[w == 1] = c(1, 1, rep(0, 8))
	y[w == 0] = 1:10; dead[w == 0] = 1
	des$add_all_subject_responses(ys = ifelse(dead == 1, y, NA_real_), y_Ls = ifelse(dead == 1, NA_real_, y),
		y_Rs = ifelse(dead == 1, NA_real_, Inf))
	count_median_warnings = function(fn) {
		k = 0L
		withCallingHandlers(fn(), warning = function(cnd) {
			if (inherits(cnd, "edi_km_median_not_reached_warning")) k <<- k + 1L
			invokeRestart("muffleWarning")
		})
		k
	}
	inf = InferenceSurvivalKMDiff$new(des, verbose = FALSE)
	for (i in 1:2) {
		expect_identical(count_median_warnings(function() inf$compute_pval()), 1L)
		expect_identical(count_median_warnings(function() inf$compute_ci()), 1L)
	}
})

test_that("an unregistered subclass inherits its ancestor's support with its own live testing types", {
	set.seed(10); n = 80
	d = DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	X = data.frame(x1 = rnorm(n)); d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
	d$add_all_subject_responses(rbinom(n, 1, plogis(0.5 + X$x1)))
	env = new.env(parent = globalenv())
	env$R6Class = R6::R6Class
	env$InferenceIncidLogRegr = InferenceIncidLogRegr
	evalq({
		UnifiedApiBartlettUnityLogit = R6Class("UnifiedApiBartlettUnityLogit", inherit = InferenceIncidLogRegr,
			private = list(supports_bartlett_likelihood_ratio_exact = function() TRUE,
				get_bartlett_factor_exact = function(spec, delta, full_fit, null_fit) 1))
		UnifiedApiNoParamBootLogit = R6Class("UnifiedApiNoParamBootLogit", inherit = InferenceIncidLogRegr,
			private = list(supports_lik_ratio_param_bootstrap = function() FALSE))
	}, envir = env)
	expect_null(EDI:::EDI_UNIFIED_CLASS_SUPPORT[["UnifiedApiBartlettUnityLogit"]])
	inf = env$UnifiedApiBartlettUnityLogit$new(d, verbose = FALSE)
	p_lr = inf$compute_pval(procedure = edi_asymp(test = "lik_ratio"))
	p_bx = inf$compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett_exact"))
	expect_true(is.finite(p_bx))
	expect_equal(as.numeric(p_bx), as.numeric(p_lr), tolerance = 1e-8)
	ci_bx = inf$compute_ci(alpha = 0.1, procedure = edi_asymp(test = "lik_ratio_bartlett_exact"))
	expect_true(all(is.finite(ci_bx)))
	# The ancestor's other support is inherited (the Wald default, the bootstrap types).
	expect_equal(as.numeric(inf$compute_pval()), as.numeric(InferenceIncidLogRegr$new(d, verbose = FALSE)$compute_pval()))
	# A subclass that opts out of the approximate Bartlett test is refused it.
	no_pb = env$UnifiedApiNoParamBootLogit$new(d, verbose = FALSE)
	expect_error(no_pb$compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett_approx")), class = "edi_unsupported_procedure_error")
	# The registered class itself is unchanged: no exact Bartlett test.
	expect_error(InferenceIncidLogRegr$new(d, verbose = FALSE)$compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett_exact")),
		class = "edi_bartlett_unsupported")
})
