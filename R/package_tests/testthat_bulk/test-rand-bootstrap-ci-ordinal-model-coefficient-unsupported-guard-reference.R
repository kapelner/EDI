library(testthat)
library(EDI)

# edi_test_removed_method(InferenceRandBootstrapCI, "compute_rand_bootstrap_confidence_interval")() (inference_all_
# abstract_rand_bootstrap_ci.R:88-94) refuses immediately, before any resampling, for
# ordinal model-coefficient estimand classes (EDI_ORDINAL_MODEL_COEFFICIENT_INFERENCE_
# CLASSES, e.g. InferenceOrdinalCauchitRegr) -- the bootstrap-randomization-CI sibling of
# the plain compute_rand_confidence_interval() guard closed earlier this session
# (test-rand-ci-ordinal-model-coefficient-and-log-hazard-ratio-unsupported-guards-
# reference.R). The two guards live in different files with distinct, non-overlapping
# messages ("Randomization-bootstrap confidence intervals..." vs "Randomization confidence
# intervals..."), so covering one does not cover the other. A codebase-wide grep confirmed
# this exact bootstrap-CI message had zero test references anywhere. Exercised via the
# plain public API, no mocking needed: the refusal fires before any bootstrap-resampling
# machinery runs.

test_that("an ordinal model-coefficient class refuses the randomization-bootstrap CI with the documented 'not implemented' message", {
	set.seed(1)
	n <- 30L
	des <- DesignFixedBernoulli$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(sample(1:4, n, replace = TRUE))
	inf <- InferenceOrdinalCauchitRegr$new(des, verbose = FALSE)

	# v1.1.0-TODO-299: a registry refusal under the verbs, checked by condition class and reason (the 1.0.x
	# 'not implemented for ordinal model-coefficient estimands' text is not carried).
	err <- expect_error(
		inf$compute_ci(procedure = edi_rand_bootstrap(B = 21L), control = edi_control(show_progress = FALSE)),
		class = "edi_unsupported_procedure_error"
	)
	expect_identical(err$reason, "randomization_bootstrap_ci_not_supported")
})
