library(testthat)
library(EDI)

# InferenceIncidModifiedPoisson's compute_treatment_estimate_during_randomization_inference()
# (inference_incidence_modified_poisson.R) had no test reference anywhere -- the same gap pattern
# already closed this session on InferenceIncidLogRegr/InferenceIncidProbitRegr/InferenceCountNegBin,
# but with an EXTRA guard: two distinct NA-return sites, not one.
#   1. The covariate-adjusted refit on the current (and then a permuted) w matches an independent
#      glm(family = poisson()) fit (modified/robust Poisson's point estimate is the ordinary Poisson
#      MLE; only its variance is sandwich-corrected, which this fast estimate_only path skips).
#   2. With no prior column selection (best_X_colnames still NULL), it calls shared() first.
#   3. With no covariates selected (model_formula = ~1), X = cbind(1, w) rather than
#      cbind(1, treatment = w, X_cov).
#   4. res NULL or a non-finite res$b[2] (the fitter itself fails) returns NA.
#   5. A DISTINCT site: a finite res$b[2] that still fails is_modified_poisson_fit_reasonable() also
#      returns NA.

modpois_fixture <- function(seed = 1L, n = 80L) {
	set.seed(seed)
	des <- DesignFixediBCRD$new(n = n, response_type = "incidence", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	y <- rbinom(n, 1, plogis(-1.2 + 0.5 * w + 0.3 * X$x1))
	des$add_all_subject_responses(y)
	inf <- InferenceIncidModifiedPoisson$new(des, verbose = FALSE)
	inf$num_cores <- 1L
	list(inf = inf, priv = inf$.__enclos_env__$private, X = X, y = y, w = w)
}

modpois_no_cov_fixture <- function(seed = 2L, n = 80L) {
	set.seed(seed)
	des <- DesignFixediBCRD$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	y <- rbinom(n, 1, plogis(-1.2 + 0.5 * w))
	des$add_all_subject_responses(y)
	inf <- InferenceIncidModifiedPoisson$new(des, model_formula = ~1, verbose = FALSE)
	inf$num_cores <- 1L
	list(inf = inf, priv = inf$.__enclos_env__$private, y = y, w = w)
}

test_that("the randomization-time estimate refits the treatment coefficient for a permuted assignment, matching glm(poisson)", {
	f <- modpois_fixture()
	f$inf$compute_estimate()
	expect_equal(f$priv$best_X_colnames, "x1")

	est <- f$priv$compute_treatment_estimate_during_randomization_inference()
	ref <- unname(coef(glm(f$y ~ f$w + f$X$x1, family = poisson()))[2])
	expect_equal(est, ref, tolerance = 0.01)

	set.seed(9)
	w2 <- sample(f$w)
	f$priv$w <- w2
	est2 <- f$priv$compute_treatment_estimate_during_randomization_inference()
	ref2 <- unname(coef(glm(f$y ~ w2 + f$X$x1, family = poisson()))[2])
	expect_equal(est2, ref2, tolerance = 0.01)
	expect_false(isTRUE(all.equal(est, est2, tolerance = 1e-3)))
})

test_that("without prior column selection it calls shared() first", {
	f <- modpois_fixture(seed = 3L)
	expect_null(f$priv$best_X_colnames)
	expect_true(is.finite(f$priv$compute_treatment_estimate_during_randomization_inference()))
	expect_false(is.null(f$priv$best_X_colnames))
})

test_that("with no covariates selected, the refit uses X = cbind(1, w) and matches glm(y ~ w, poisson)", {
	f <- modpois_no_cov_fixture()
	f$inf$compute_estimate()
	expect_equal(f$priv$best_X_colnames, character(0))

	est <- f$priv$compute_treatment_estimate_during_randomization_inference()
	ref <- unname(coef(glm(f$y ~ f$w, family = poisson()))[2])
	expect_equal(est, ref, tolerance = 0.01)
})

test_that("a fitter failure (res NULL or non-finite res$b[2]) returns NA", {
	f <- modpois_fixture(seed = 4L)
	f$inf$compute_estimate()
	local_mocked_bindings(fast_poisson_regression_cpp = function(...) NULL, .package = "EDI")
	expect_true(is.na(f$priv$compute_treatment_estimate_during_randomization_inference()))

	local_mocked_bindings(
		fast_poisson_regression_cpp = function(X, ...) list(b = c(0, NA_real_, rep(0, ncol(X) - 2L)), XtWX = diag(ncol(X))),
		.package = "EDI"
	)
	expect_true(is.na(f$priv$compute_treatment_estimate_during_randomization_inference()))
})

test_that("a finite-but-unreasonable fit (is_modified_poisson_fit_reasonable() FALSE) also returns NA -- distinct site", {
	f <- modpois_fixture(seed = 5L)
	f$inf$compute_estimate()
	unlockBinding("is_modified_poisson_fit_reasonable", f$priv)
	f$priv$is_modified_poisson_fit_reasonable <- function(...) FALSE

	expect_true(is.na(f$priv$compute_treatment_estimate_during_randomization_inference()))
})

test_that("modified Poisson refits propagate timeouts and interrupts", {
	f <- modpois_fixture()
	f$inf$compute_estimate()
	control <- structure(list(message = "refit timed out"), class = c("TimeoutException", "error", "condition"))
	local_mocked_bindings(fast_poisson_regression_cpp = function(...) stop(control), .package = "EDI")
	expect_error(f$priv$compute_treatment_estimate_during_randomization_inference(), class = "TimeoutException")
	expect_error(resampled_draws(f$inf$compute_pval(procedure = edi_randomization(r = 19), control = edi_control(show_progress = FALSE))),
		class = "TimeoutException")
	# v1.1.0-TODO-299: the 1.0.x randomization-CI deadline leg is gone: the verbs refuse a randomization CI on an
	# incidence response in the registry (reason randomization_ci_not_supported) before any search starts.
	err <- expect_error(f$inf$compute_ci(procedure = edi_randomization(r = 19), control = edi_control(show_progress = FALSE)),
		class = "edi_unsupported_procedure_error")
	expect_identical(err$reason, "randomization_ci_not_supported")
	control <- structure(list(message = "refit interrupted"), class = c("interrupt", "error", "condition"))
	expect_error(f$priv$compute_treatment_estimate_during_randomization_inference(), class = "interrupt")
})

test_that("the estimate-only refit agrees with the full native fit on seeded draws", {
	full_fit <- EDI:::fast_poisson_regression_cpp
	f <- modpois_fixture()
	f$inf$set_seed(698)
	f$priv$reusable_bootstrap_worker_enabled <- FALSE
	f$inf$compute_estimate()
	draws <- resampled_draws(f$inf$compute_pval(procedure = edi_randomization(r = 19), control = edi_control(show_progress = FALSE)))

	ref <- modpois_fixture()
	ref$inf$set_seed(698)
	ref$priv$reusable_bootstrap_worker_enabled <- FALSE
	ref$inf$compute_estimate()
	used_estimate_only <- FALSE
	local_mocked_bindings(fast_poisson_regression_cpp = function(..., estimate_only = FALSE) {
		used_estimate_only <<- used_estimate_only || estimate_only
		full_fit(..., estimate_only = FALSE)
	}, .package = "EDI")
	full_draws <- resampled_draws(ref$inf$compute_pval(procedure = edi_randomization(r = 19), control = edi_control(show_progress = FALSE)))
	expect_true(used_estimate_only)
	expect_true(all(is.finite(full_draws)))
	expect_equal(draws, full_draws, tolerance = 1e-8)
})
