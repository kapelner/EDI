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

test_that("compute_estimate() under each type equals that type's named method", {
	des_c <- make_typed_estimate_design("continuous")
	des_i <- make_typed_estimate_design("incidence")

	for (spec in list(list(gen = InferenceContinOLS, des = des_c), list(gen = InferenceIncidLogRegr, des = des_i))) {
		a <- new_typed_inf(spec$gen, spec$des)
		b <- new_typed_inf(spec$gen, spec$des)
		cls <- class(a)[1]
		raw <- a$compute_estimate()

		expect_identical(b$get_estimate_type(), "raw", info = cls)
		expect_identical(b$compute_estimate(), raw, info = cls)

		# Parametric bootstrap (default B on both sides, same seed).
		set.seed(1); pb_named <- edi_result_strip(a$compute_estimate(estimate_type = "param_bootstrap", procedure = edi_param_bootstrap(statistic = "estimate")))
		set.seed(1); pb_typed <- edi_result_strip(b$compute_estimate(estimate_type = "param_bootstrap"))
		expect_true(is.finite(pb_named), info = cls)
		expect_identical(pb_typed, pb_named, info = cls)
		# The named methods keep returning their own (raw-based) results under a type.
		set.seed(1); expect_identical(edi_result_strip(b$compute_estimate(estimate_type = "param_bootstrap", procedure = edi_param_bootstrap(statistic = "estimate"))), pb_named, info = cls)

		# Jackknife: the bias-corrected estimate, raw minus the jackknife bias; no recursion
		# (the jackknife's theta_hat and leave-out fits are raw under the type).
		jk_named <- edi_result_strip(a$compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife()))
		b$set_estimate_type("jackknife_bc")
		expect_identical(edi_result_strip(b$compute_estimate(estimate_type = "jackknife_bc")), jk_named, info = cls)
		expect_identical(b$compute_estimate(estimate_only = TRUE), jk_named, info = cls)
		expect_identical(edi_result_strip(b$compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife())), jk_named, info = cls)
		expect_equal(jk_named, raw - estimated_bias(a$compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife())), tolerance = 1e-10, info = cls)

		expect_identical(b$compute_estimate(), raw, info = cls)
	}
})

test_that("an unsupported or unknown estimate type errors, names the supported ones and changes nothing", {
	des_c <- make_typed_estimate_design("continuous")
	des_n <- make_typed_estimate_design("count")

	ad <- new_typed_inf(InferenceAllSimpleAverageDiff, des_c)
	err <- expect_error(ad$set_estimate_type("param_bootstrap"), class = "edi_estimate_type_not_supported")
	expect_match(conditionMessage(err), "does not support estimate_type = \"param_bootstrap\"", fixed = TRUE)
	expect_match(conditionMessage(err), "\"raw\", \"jackknife_bc\"", fixed = TRUE)
	expect_identical(err$supported, c("raw", "jackknife_bc"))
	expect_identical(ad$get_estimate_type(), "raw")

	nb <- new_typed_inf(InferenceCountNegBin, des_n)
	expect_error(nb$set_estimate_type("jackknife_bc"), class = "edi_estimate_type_not_supported")

	wx <- new_typed_inf(InferenceAllSimpleWilcox, des_c)
	expect_error(wx$set_estimate_type("jackknife_bc"), "Supported values are: \"raw\"", fixed = TRUE)

	ols <- new_typed_inf(InferenceContinOLS, des_c)
	ols$set_estimate_type("jackknife_bc")
	err <- expect_error(ols$set_estimate_type("cox_snell"), class = "edi_estimate_type_not_supported")
	expect_match(conditionMessage(err), "has no estimate_type = \"cox_snell\"", fixed = TRUE)
	# Firth is a different fit, not a type.
	expect_error(ols$set_estimate_type("firth"), class = "edi_estimate_type_not_supported")
	expect_error(ols$set_estimate_type(c("raw", "jackknife_bc")), "single character string")
	expect_error(ols$set_estimate_type(NA_character_), "single character string")
	expect_error(ols$set_estimate_type(1), "single character string")
	# A failed set leaves the previous type in place.
	expect_identical(ols$get_estimate_type(), "jackknife_bc")
	# compute_typed_estimate() was removed: compute_estimate() is the estimate for the current type.
	expect_null(ols$compute_typed_estimate)
})
