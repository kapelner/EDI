library(testthat)
library(EDI)

# Design's private covariate_impute_if_necessary_and_then_create_model_matrix() (design_abstract.R,
# missingness_method = "impute" path). The imputation used to be missRanger() with a missForest()
# retry on failure; it is now EDI's native port of missRanger (.edi_missranger_impl(), on the forest core
# derived from ranger) with no fallback engine (owner direction: no silent fallback to another engine).
#   1. On ordinary data the native imputation fills every missing value and preserves every observed
#      value exactly, with and without recorded responses (the response is never used to impute, see
#      test-covariate-imputation-ignores-outcome.R).
#   2. When the imputation throws, the error reaches the caller: nothing else is tried and the caller's
#      RNG state is still restored.

miss_covariates <- function(n = 30L, seed = 3L) {
	set.seed(seed)
	X <- data.frame(a = rnorm(n), b = rnorm(n), cc = rep(1, n), d = sample(c("u", "v"), n, TRUE))
	X$a[c(2, 5)] <- NA
	X$d[4] <- NA
	X
}

miss_design <- function(X = miss_covariates(), response = NULL) {
	des <- DesignFixedBernoulli$new(
		n = nrow(X), response_type = "continuous", missingness_method = "impute",
		include_is_missing_as_a_new_feature = FALSE, verbose = FALSE
	)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	if (!is.null(response)) des$add_all_subject_responses(response)
	des
}

test_that("the native imputation fills every gap and preserves observed values", {
	skip_if_not(is.function(get0("edi_ranger_train_cpp", envir = asNamespace("EDI"))),
		"installed EDI predates the native forest imputation")
	X <- miss_covariates()
	des <- miss_design(X)
	priv <- des$.__enclos_env__$private
	priv$covariate_impute_if_necessary_and_then_create_model_matrix()

	expect_false(anyNA(priv$Ximp))
	obs_a <- !is.na(X$a)
	expect_equal(priv$Ximp$a[obs_a], X$a[obs_a], tolerance = 1e-12)
	expect_equal(priv$Ximp$b, X$b, tolerance = 1e-12)
	obs_d <- !is.na(X$d)
	expect_equal(as.character(priv$Ximp$d[obs_d]), X$d[obs_d])
	expect_true(as.character(priv$Ximp$d[4]) %in% c("u", "v"))

	X2 <- miss_covariates(seed = 4L)
	des2 <- miss_design(X2, response = rnorm(nrow(X2)))
	priv2 <- des2$.__enclos_env__$private
	priv2$covariate_impute_if_necessary_and_then_create_model_matrix()
	expect_false(anyNA(priv2$Ximp))
	obs_a2 <- !is.na(X2$a)
	expect_equal(priv2$Ximp$a[obs_a2], X2$a[obs_a2], tolerance = 1e-12)
})

test_that("an imputation error propagates; no other engine is tried and the RNG state is restored", {
	X <- miss_covariates()
	des <- miss_design(X)
	priv <- des$.__enclos_env__$private
	calls <- 0L
	local_mocked_bindings(
		`.edi_missranger_impl` = function(...) { calls <<- calls + 1L; stop("forced imputation failure") },
		.package = "EDI"
	)
	set.seed(99)
	before <- .Random.seed
	expect_error(priv$covariate_impute_if_necessary_and_then_create_model_matrix(), "forced imputation failure")
	expect_identical(calls, 1L)
	expect_identical(.Random.seed, before)
})
