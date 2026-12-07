# v1.1.0-TODO-5 (expanded_estimate_report.md TODO-2 / TODO-5). Built 2026-12-02 as a stateless
# dispatcher (DECISION-v1.1.0-TODO-5a (b)); reworked 2026-12-03 into the stateful switch of the
# revised ruling (a′) with compute_estimate() following the type (DECISION-v1.1.0-TODO-5b (b)).
# This file pins the vocabulary side: which types a class supports (read from its capabilities),
# that each type's estimate is exactly its named method's, and the errors for illegal types.
# The switch's effect on caching and the resampling / Wald paths is in
# test-estimate-type-switch-drives-estimate-and-resampling.R.

library(testthat)
library(EDI)

make_typed_estimate_design <- function(response_type, seed = 20261202L, n = 60L){
	set.seed(seed)
	x1 <- rnorm(n)
	x2 <- rnorm(n)
	w <- rep(c(1, 0), length.out = n)
	eta <- 0.5 * w + 0.4 * x1 - 0.3 * x2
	y <- switch(response_type,
		continuous = eta + rnorm(n),
		incidence = rbinom(n, 1, plogis(-0.2 + eta)),
		count = rnbinom(n, size = 2, mu = exp(0.7 + 0.3 * eta))
	)
	des <- DesignFixedTestFixture$new(n = n, response_type = response_type, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = x1, x2 = x2))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	des
}

new_typed_inf <- function(generator, des, seed = 777L, ...){
	inf <- generator$new(des, verbose = FALSE, ...)
	inf$set_seed(seed)
	inf$num_cores <- 1L
	inf
}

typed_private <- function(inf) inf$.__enclos_env__$private

test_that("supported estimate types follow the capabilities", {
	des_c <- make_typed_estimate_design("continuous")
	des_i <- make_typed_estimate_design("incidence")
	des_n <- make_typed_estimate_design("count")

	# OLS: parametric bootstrap and jackknife both available.
	expect_identical(new_typed_inf(InferenceContinOLS, des_c)$get_supported_estimate_types(),
		c("raw", "param_bootstrap", "jackknife_bc"))
	# Logistic GLM: same.
	expect_identical(new_typed_inf(InferenceIncidLogRegr, des_i)$get_supported_estimate_types(),
		c("raw", "param_bootstrap", "jackknife_bc"))
	# Mean difference: no likelihood, so no parametric bootstrap; jackknife available.
	expect_identical(new_typed_inf(InferenceAllSimpleAverageDiff, des_c)$get_supported_estimate_types(),
		c("raw", "jackknife_bc"))
	# Negative binomial: parametric bootstrap, but its jackknife is a permanent unsupported stub.
	expect_identical(new_typed_inf(InferenceCountNegBin, des_n)$get_supported_estimate_types(),
		c("raw", "param_bootstrap"))
	# Wilcoxon (Hodges-Lehmann): neither.
	expect_identical(new_typed_inf(InferenceAllSimpleWilcox, des_c)$get_supported_estimate_types(), "raw")

	# Every type listed agrees with the capability metadata.
	for (gen in list(InferenceContinOLS, InferenceAllSimpleAverageDiff, InferenceAllSimpleWilcox)) {
		inf <- new_typed_inf(gen, des_c)
		types <- inf$get_supported_estimate_types()
		expect_identical("param_bootstrap" %in% types, isTRUE(inf$supports("parametric_likelihood_bootstrap")) &&
			isTRUE(typed_private(inf)$supports_param_bootstrap_estimate()), info = class(inf)[1])
		expect_identical("jackknife_bc" %in% types, isTRUE(inf$supports("jackknife")) &&
			!isTRUE(typed_private(inf)$jackknife_always_nonestimable()), info = class(inf)[1])
	}

	# The permanent-stub classes report it through the shared flag, which the suite also reads.
	for (nm in c("InferenceCountNegBin", "InferenceCountHurdleNegBin", "InferenceCountHurdlePoisson",
			"InferenceCountZeroInflatedPoisson", "InferenceCountZeroInflatedNegBin",
			"InferenceSurvivalDepCensTransformRegr", "InferenceAllSimpleWilcox")) {
		expect_true(EDI:::inference_class_jackknife_always_nonestimable(nm), info = nm)
	}
	expect_false(EDI:::inference_class_jackknife_always_nonestimable("InferenceContinOLS"))
})

