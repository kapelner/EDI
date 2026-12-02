# v1.1.0-TODO-5 (step 1, expanded_estimate_report.md TODO-2 / TODO-5), ruled in
# DECISION-v1.1.0-TODO-5a (b): a stateless estimate-type dispatcher on the Inference root.
# get_supported_estimate_types() is read from the class's capabilities and
# compute_typed_estimate(type, ...) only forwards `...` to the type's named method; it stores
# no state and adds no cache key, and compute_estimate() keeps returning the raw estimate.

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

new_typed_inf <- function(generator, des, seed = 777L){
	inf <- generator$new(des, verbose = FALSE)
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

test_that("each estimate type equals its named method under the same seed", {
	des_c <- make_typed_estimate_design("continuous")
	des_i <- make_typed_estimate_design("incidence")

	for (spec in list(list(gen = InferenceContinOLS, des = des_c), list(gen = InferenceIncidLogRegr, des = des_i))) {
		a <- new_typed_inf(spec$gen, spec$des)
		b <- new_typed_inf(spec$gen, spec$des)
		cls <- class(a)[1]

		expect_identical(b$compute_typed_estimate(), a$compute_estimate(), info = cls)
		expect_identical(b$compute_typed_estimate("raw", estimate_only = TRUE),
			a$compute_estimate(estimate_only = TRUE), info = cls)

		set.seed(1); pb_named <- a$compute_param_bootstrap_estimate(B = 25L)
		set.seed(1); pb_typed <- b$compute_typed_estimate("param_bootstrap", B = 25L)
		expect_true(is.finite(pb_named), info = cls)
		expect_identical(pb_typed, pb_named, info = cls)

		jk_named <- a$compute_jackknife_estimate(unit = "observation")
		jk_typed <- b$compute_typed_estimate("jackknife_bc", unit = "observation")
		expect_true(is.finite(jk_named), info = cls)
		expect_identical(jk_typed, jk_named, info = cls)
		# The jackknife type is the bias-corrected estimate: raw minus the jackknife bias.
		expect_equal(jk_typed, a$compute_estimate(estimate_only = TRUE) -
			a$compute_jackknife_bias_estimate(unit = "observation"), tolerance = 1e-10, info = cls)
	}

	ad <- new_typed_inf(InferenceAllSimpleAverageDiff, des_c)
	expect_identical(ad$compute_typed_estimate("jackknife_bc"), ad$compute_jackknife_estimate())
})

test_that("an unsupported or unknown estimate type errors and names the supported ones", {
	des_c <- make_typed_estimate_design("continuous")
	des_n <- make_typed_estimate_design("count")

	ad <- new_typed_inf(InferenceAllSimpleAverageDiff, des_c)
	err <- expect_error(ad$compute_typed_estimate("param_bootstrap"), class = "edi_estimate_type_not_supported")
	expect_match(conditionMessage(err), "does not support estimate_type = \"param_bootstrap\"", fixed = TRUE)
	expect_match(conditionMessage(err), "\"raw\", \"jackknife_bc\"", fixed = TRUE)
	expect_identical(err$supported, c("raw", "jackknife_bc"))

	nb <- new_typed_inf(InferenceCountNegBin, des_n)
	expect_error(nb$compute_typed_estimate("jackknife_bc"), class = "edi_estimate_type_not_supported")

	wx <- new_typed_inf(InferenceAllSimpleWilcox, des_c)
	expect_error(wx$compute_typed_estimate("jackknife_bc"), "Supported values are: \"raw\"", fixed = TRUE)

	ols <- new_typed_inf(InferenceContinOLS, des_c)
	err <- expect_error(ols$compute_typed_estimate("cox_snell"), class = "edi_estimate_type_not_supported")
	expect_match(conditionMessage(err), "has no estimate_type = \"cox_snell\"", fixed = TRUE)
	expect_error(ols$compute_typed_estimate("firth"), class = "edi_estimate_type_not_supported")
	expect_error(ols$compute_typed_estimate(c("raw", "jackknife_bc")), "single character string")
	expect_error(ols$compute_typed_estimate(NA_character_), "single character string")
	expect_error(ols$compute_typed_estimate(1), "single character string")
})

test_that("the dispatcher stores no state and adds no cache key", {
	des_c <- make_typed_estimate_design("continuous")
	a <- new_typed_inf(InferenceContinOLS, des_c)
	b <- new_typed_inf(InferenceContinOLS, des_c)
	raw <- a$compute_estimate()

	# Same calls through the named methods (a) and through the dispatcher (b) leave the
	# same cache entries and the same private fields.
	set.seed(2); a$compute_param_bootstrap_estimate(B = 25L)
	a$compute_jackknife_estimate()
	b$compute_estimate()
	set.seed(2); b$compute_typed_estimate("param_bootstrap", B = 25L)
	b$compute_typed_estimate("jackknife_bc")
	expect_identical(sort(names(typed_private(b)$cached_values)), sort(names(typed_private(a)$cached_values)))
	expect_identical(sort(ls(typed_private(b), all.names = TRUE)), sort(ls(typed_private(a), all.names = TRUE)))
	expect_false(any(grepl("estimate_type", ls(typed_private(b), all.names = TRUE))))
	expect_false(any(grepl("estimate_type", names(typed_private(b)$cached_values))))

	# compute_estimate() is unchanged by any earlier typed call, and the type is not remembered.
	expect_identical(b$compute_estimate(), raw)
	expect_identical(b$compute_typed_estimate(), raw)
	jk1 <- b$compute_typed_estimate("jackknife_bc")
	expect_identical(b$compute_estimate(), raw)
	expect_identical(b$compute_typed_estimate("jackknife_bc"), jk1)
	expect_identical(b$get_supported_estimate_types(), c("raw", "param_bootstrap", "jackknife_bc"))
})
