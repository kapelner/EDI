# v1.1.0-TODO-320 (DECISION-v1.1.0-TODO-320 (a)): the stereotype and adjacent-category classes' weighted
# (Bayesian-bootstrap) refit is now their own model with the native weighted kernel, so the Bayesian bootstrap,
# disabled while that refit was a cumulative-logit surrogate, is offered again (confirmation pending,
# DECISION-v1.1.0-TODO-320c). The file name predates the change; it now checks the bootstrap is offered.
test_that("ordinal native-likelihood classes advertise the Bayesian bootstrap", {
	set.seed(82401)
	y = rep(1:4, each = 3L)
	des = DesignSeqOneByOneBernoulli$new(n = length(y), response_type = "ordinal", verbose = FALSE)
	for (i in seq_along(y)) {
		des$add_one_subject_to_experiment_and_assign(
			data.frame(x1 = i / length(y), x2 = (i %% 3L) / 10)
		)
	}
	des$add_all_subject_responses(y)

	classes = list(
		InferenceOrdinalStereotypeLogitRegr$new(des, verbose = FALSE),
		InferenceOrdinalAdjCatLogitRegr$new(des, verbose = FALSE)
	)
	for (inf in classes) {
		expect_true(inf$supports("bayesian_bootstrap")[["bayesian_bootstrap"]])
		expect_true(inf$.__enclos_env__$private$supports_bayesian_bootstrap())
	}
})

test_that("continuation-ratio Bayesian bootstrap remains enabled", {
	set.seed(82402)
	y = rep(1:4, each = 3L)
	des = DesignSeqOneByOneBernoulli$new(n = length(y), response_type = "ordinal", verbose = FALSE)
	for (i in seq_along(y)) {
		des$add_one_subject_to_experiment_and_assign(data.frame(x1 = i / length(y)))
	}
	des$add_all_subject_responses(y)

	inf = InferenceOrdinalContRatioRegr$new(des, verbose = FALSE)
	expect_true(inf$supports("bayesian_bootstrap")[["bayesian_bootstrap"]])
	expect_true(inf$.__enclos_env__$private$supports_bayesian_bootstrap())
})
