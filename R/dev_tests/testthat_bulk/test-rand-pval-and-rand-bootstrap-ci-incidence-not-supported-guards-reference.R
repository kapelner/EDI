library(testthat)
library(EDI)

# Two sibling incidence-response guards in the randomization-inference mixins:
#
# 1. compute_rand_two_sided_pval() used to refuse incidence on designs that are not Bernoulli, matched or
#    rerandomization (e.g. DesignSeqOneByOneUrn). Since DECISION-v1.0.6-TODO-303 (owner 2026-12-03) it returns
#    the draw-based p-value at delta = 0 on every design; this file checks the urn case.
#
# 2. inference_all_abstract_rand_bootstrap_ci.R's compute_rand_bootstrap_confidence_interval() has a
#    simpler, unconditional incidence guard (no Zhang escape hatch on this CI-side method) -- ANY
#    incidence-response instance with no custom randomization statistic function stop()s "Bootstrap
#    randomization confidence intervals are not supported for incidence.", even for an otherwise
#    Zhang-eligible Bernoulli design. Also had zero test references anywhere.

test_that("compute_rand_two_sided_pval(): a non-Zhang-eligible incidence design (urn) returns a p-value at delta = 0", {
	set.seed(1)
	n <- 20
	des <- DesignSeqOneByOneUrn$new(n = n, response_type = "incidence", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	des$add_all_subject_responses(rbinom(n, 1, 0.5))
	inf <- InferenceIncidRiskDiff$new(des, verbose = FALSE)

	expect_true(inf$supports_rand_pval_for_incidence())
	pv <- inf$compute_pval(procedure = edi_randomization(r = 50), control = edi_control(show_progress = FALSE))
	expect_true(is.finite(pv) && pv > 0 && pv <= 1)
})

test_that("compute_rand_two_sided_pval(): a Zhang-eligible incidence design (Bernoulli) does NOT error and reports supports = TRUE", {
	set.seed(2)
	n <- 20
	des <- DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(n, 1, 0.5))
	inf <- InferenceIncidRiskDiff$new(des, verbose = FALSE)

	expect_true(inf$supports_rand_pval_for_incidence())
	pv <- inf$compute_pval(procedure = edi_randomization(r = 50), control = edi_control(show_progress = FALSE))
	expect_true(is.finite(pv) && pv >= 0 && pv <= 1)
})

test_that("compute_rand_bootstrap_confidence_interval(): ANY incidence-response instance errors with the documented message, even a Zhang-eligible Bernoulli design", {
	set.seed(3)
	n <- 20
	des <- DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(n, 1, 0.5))
	inf <- InferenceIncidRiskDiff$new(des, verbose = FALSE)

	expect_error(
		inf$compute_ci(procedure = edi_rand_bootstrap(B = 50), control = edi_control(show_progress = FALSE)),
		class = "edi_unsupported_procedure_error"
	)

	set.seed(4)
	# A non-Bernoulli design reaches the same incidence guard. (This used the
	# sequential Urn design until 2026-11-14, when the randomization bootstrap was
	# excluded on adaptive sequential designs; Urn now refuses before the guard.)
	des2 <- DesignFixediBCRD$new(n = n, response_type = "incidence", verbose = FALSE)
	des2$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des2$assign_w_to_all_subjects()
	des2$add_all_subject_responses(rbinom(n, 1, 0.5))
	inf2 <- InferenceIncidRiskDiff$new(des2, verbose = FALSE)
	expect_error(
		inf2$compute_ci(procedure = edi_rand_bootstrap(B = 50), control = edi_control(show_progress = FALSE)),
		class = "edi_unsupported_procedure_error"
	)
	des3 <- DesignSeqOneByOneUrn$new(n = n, response_type = "incidence", verbose = FALSE)
	for (i in seq_len(n)) des3$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	des3$add_all_subject_responses(rbinom(n, 1, 0.5))
	expect_error(
		InferenceIncidRiskDiff$new(des3, verbose = FALSE)$compute_ci(procedure = edi_rand_bootstrap(B = 50), control = edi_control(show_progress = FALSE)),
		# v1.1.0-TODO-299 Phase 4 review fix (2): incidence drops randomization_bootstrap_ci, refused for the response
		# type before the sequential-design restriction is reached.
		"a 0/1 response cannot be shifted", class = "edi_unsupported_procedure_error"
	)
})

test_that("compute_rand_bootstrap_confidence_interval(): a continuous-response instance does NOT error", {
	set.seed(5)
	n <- 20
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	des$add_all_subject_responses(rnorm(n) + w)
	inf <- InferenceContinLin$new(des, verbose = FALSE)
	expect_no_error(inf$compute_ci(procedure = edi_rand_bootstrap(B = 50), control = edi_control(show_progress = FALSE)))
})
