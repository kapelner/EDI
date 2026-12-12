# v1.0.7-TODO-139: capabilities()/supports() must not promise procedures the
# design refuses. Covers the randomization family on ObservationalDesign (asked
# of the design via supports_randomization_draw()/supports_resampling_replay(),
# not keyed on class name), InferenceIncidCMH's Monte Carlo SE on a design that
# cannot draw w, and the named refusal of the bootstrap on KK sequential designs.
# Each check pairs the supports() answer with what the method actually does.

supports_refusal_observational_design = function(response_type = "continuous") {
	set.seed(20261127)
	n = 20L
	des = ObservationalDesign$new(n = n, response_type = response_type)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects(w_precomputed = rep(c(0, 1), n / 2L))
	y = if (response_type == "incidence") rep(c(0, 1, 1, 0, 1), 4L) else rnorm(n)
	des$add_all_subject_responses(y)
	des
}

supports_refusal_seq_design = function(name, n = 30L) {
	set.seed(20261127)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des = getExportedValue("EDI", name)$new(response_type = "continuous", n = n, seed = 3)
	for (i in seq_len(n)) {
		w = des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		des$add_one_subject_response(i, X$x1[i] + 0.5 * w + rnorm(1))
	}
	des
}

supports_refusal_rand_caps = c("randomization_test", "randomization_ci",
	"randomization_bootstrap", "randomization_bootstrap_ci")

test_that("on ObservationalDesign supports() is FALSE for the randomization family, and those methods refuse", {
	des = supports_refusal_observational_design()
	inf = InferenceAllSimpleMeanDiffPooledVar$new(des, verbose = FALSE)
	inf$num_cores = 1L
	for (cap in supports_refusal_rand_caps) {
		expect_false(unname(inf$supports(cap)), info = cap)
		expect_false(cap %in% inf$capabilities(), info = cap)
		expect_false(cap %in% EDI:::get_effective_capabilities("InferenceAllSimpleMeanDiffPooledVar", des), info = cap)
	}
	expect_error(inf$compute_pval(procedure = edi_randomization(r = 21)), "not available for this design")
	expect_error(inf$compute_ci(procedure = edi_randomization(r = 21)), "not available for this design")
	expect_error(resampled_draws(inf$compute_pval(procedure = edi_rand_bootstrap(B = 21))), "not available for this design")
	# The plain bootstrap does not redraw w: still offered, and it runs.
	expect_true(unname(inf$supports("nonparametric_bootstrap")))
	expect_length(resampled_draws(inf$compute_se(procedure = edi_bootstrap(B = 11), control = edi_control(show_progress = FALSE))), 11L)
	# The class-only (design-free) answer is unchanged.
	expect_true(all(supports_refusal_rand_caps %in% EDI:::get_effective_capabilities("InferenceAllSimpleMeanDiffPooledVar")))
})

test_that("on a randomized design the same capabilities stay TRUE and run", {
	des = supports_refusal_seq_design("DesignSeqOneByOneBernoulli")
	inf = InferenceAllSimpleMeanDiffPooledVar$new(des, verbose = FALSE)
	inf$num_cores = 1L
	for (cap in c(supports_refusal_rand_caps, "nonparametric_bootstrap")) {
		expect_true(unname(inf$supports(cap)), info = cap)
	}
	expect_true(is.finite(inf$compute_pval(procedure = edi_randomization(r = 51), control = edi_control(show_progress = FALSE))))
	expect_true(is.finite(inf$compute_pval(procedure = edi_rand_bootstrap(B = 51L), control = edi_control(show_progress = FALSE))))
})

test_that("InferenceIncidCMH is incompatible with a non-blocking ObservationalDesign instead of failing in draw_ws_raw()", {
	des = supports_refusal_observational_design("incidence")
	reason_fn = EDI:::infer_inference_design_compatibility_reason_fn(EDI:::InferenceIncidCMH)
	expect_identical(reason_fn(des), "cmh_requires_randomization_draw")
	expect_error(InferenceIncidCMH$new(des), "supports_randomization_draw\\(\\) is FALSE")
	expect_false("InferenceIncidCMH" %in% des$applicable_inference_class_names())
	expect_identical(des$incompatible_inference_classes_due_to_design_structure()[["InferenceIncidCMH"]],
		"cmh_requires_randomization_draw")
	# A randomized non-blocking design stays compatible and its Wald p-value runs.
	set.seed(1)
	n = 20L
	fixed = DesignFixediBCRD$new(n = n, response_type = "incidence")
	fixed$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	fixed$assign_w_to_all_subjects()
	fixed$add_all_subject_responses(rep(c(0, 1, 1, 0, 1), 4L))
	expect_true(is.na(reason_fn(fixed)))
	expect_true("InferenceIncidCMH" %in% fixed$applicable_inference_class_names())
	inf = InferenceIncidCMH$new(fixed, se_est_num_vectors = 200L)
	expect_true(is.finite(inf$compute_pval(procedure = edi_wald())))
})

test_that("the bootstrap refusal on KK sequential designs names the method, the design class and the Bernoulli exception", {
	for (name in c("DesignSeqOneByOneKK14", "DesignSeqOneByOneKK21")) {
		des = supports_refusal_seq_design(name)
		for (inf in list(InferenceContinOLS$new(des, verbose = FALSE),
				InferenceContinKKOLSOneLik$new(des, verbose = FALSE))) {
			inf$num_cores = 1L
			expect_false(unname(inf$supports("nonparametric_bootstrap")), info = name)
			expect_false(unname(inf$supports("randomization_bootstrap")), info = name)
			err = tryCatch(inf$compute_ci(procedure = edi_bootstrap(B = 51), control = edi_control(show_progress = FALSE)),
				error = function(e) conditionMessage(e))
			expect_match(err, "compute_ci(procedure = edi_bootstrap())", fixed = TRUE, info = name)
			expect_match(err, name, fixed = TRUE, info = name)
			expect_match(err, "DesignSeqOneByOneBernoulli", fixed = TRUE, info = name)
			expect_error(inf$compute_pval(procedure = edi_bootstrap(B = 51), control = edi_control(show_progress = FALSE)),
				"compute_pval\\(procedure = edi_bootstrap\\(\\)\\) cannot run on a ")
		}
	}
	des = supports_refusal_seq_design("DesignSeqOneByOneBernoulli")
	inf = InferenceContinOLS$new(des, verbose = FALSE)
	inf$num_cores = 1L
	expect_true(unname(inf$supports("nonparametric_bootstrap")))
	expect_length(inf$compute_ci(procedure = edi_bootstrap(B = 51, type = "percentile"), control = edi_control(show_progress = FALSE)), 2L)
})

test_that("the small-sample method table notes where the bootstrap rows do not apply", {
	lines = EDI:::rd_small_sample_section("InferenceContinKKOLSOneLik")
	txt = paste(lines, collapse = " ")
	expect_match(txt, "DesignSeqOneByOneKK14", fixed = TRUE)
	expect_match(txt, "DesignSeqOneByOneBernoulli", fixed = TRUE)
})
