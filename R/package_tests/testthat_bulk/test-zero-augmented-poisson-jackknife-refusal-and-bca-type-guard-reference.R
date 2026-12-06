library(testthat)
library(EDI)

# InferenceCountZeroAugmentedPoissonAbstract (composed by InferenceCountZeroInflatedPoisson/InferenceCountHurdlePoisson)
# reuses the SAME "zero_augmented_poisson_jackknife_not_supported" reason string for two distinct purposes, neither
# previously exercised by any test: (1) five trivial compute_jackknife_*() overrides that always report NA/non-
# estimable (delete-one refits are documented as too unstable for this mixture model); (2) a type = "bca" guard on
# FOUR otherwise-delegating bootstrap methods (compute_bootstrap_two_sided_pval/_confidence_interval and their
# Bayesian-bootstrap counterparts) -- BCa needs a jackknife acceleration constant this class cannot supply, so it
# is refused with the same reason, while every OTHER bootstrap type (percentile, basic, ...) still delegates
# normally to the real nonparametric/Bayesian bootstrap machinery.

fx <- function(seed = 4L, n = 60L) {
	set.seed(seed)
	X <- data.frame(x1 = rnorm(n))
	d <- DesignFixedBernoulli$new(response_type = "count", n = n, seed = 1L, verbose = FALSE)
	d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
	w <- d$get_w(); zi <- rbinom(n, 1, 0.3); y <- ifelse(zi == 1, 0L, rpois(n, exp(0.3 + 0.4 * w + 0.2 * X$x1)))
	d$add_all_subject_responses(y)
	InferenceCountZeroInflatedPoisson$new(d, verbose = FALSE)
}

# TODO-116: unsupported-procedure stubs signal a classed `edi_unsupported_procedure` warning, return NA, record
# cached_values$unsupported_procedure_reason, and leave is_nonestimable() and the Wald caches untouched.



test_that("every OTHER bootstrap type still delegates normally instead of being refused", {
	inf <- fx()
	pv <- inf$compute_pval(delta = 0, procedure = edi_bootstrap(type = "percentile", B = 30), control = edi_control(show_progress = FALSE))
	expect_true(is.finite(pv))
	expect_false(inf$is_nonestimable("any"))

	inf2 <- fx()
	pv_default <- inf2$compute_pval(delta = 0, procedure = edi_bootstrap(B = 30), control = edi_control(show_progress = FALSE))      # type = NULL default
	expect_true(is.finite(pv_default))
	expect_false(inf2$is_nonestimable("any"))
})

# docs-claims audit, finding docs-claims-d03ccf4c6: InferenceCountZeroInflatedNegBin documents the same jackknife
# refusal (inference_count_zero_inflated.R, ZINB class docs); it inherits the stubs from the shared abstract.

# Owner ruling 2026-12-03: the inference registry declares this procedure unsupported for the class, so it is not
# advertised and every call raises an error of class edi_unsupported_procedure_error carrying the reason (it used
# to warn and return NA). The fit's estimate and state are left alone.
expect_unsupported_error <- function(expr, reason) {
	err <- tryCatch(expr, error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure_error")
	if (inherits(err, "edi_unsupported_procedure_error")) expect_identical(err$reason, reason)
	invisible(err)
}

test_that("every jackknife method raises the registry's classed error (zero_augmented_poisson_jackknife_not_supported) and leaves the fit alone", {
	inf <- fx()
	est <- suppressWarnings(inf$compute_estimate())
	expect_false(inf$supports("jackknife"))
	for (m in c("compute_jackknife_estimate", "compute_jackknife_bias_estimate", "compute_jackknife_std_error", "compute_jackknife_wald_two_sided_pval", "compute_jackknife_wald_confidence_interval")) expect_unsupported_error(inf[[m]](), "zero_augmented_poisson_jackknife_not_supported")
	expect_identical(suppressWarnings(inf$compute_estimate()), est)
})

test_that("type = 'bca' is refused with the registry's classed error on all four (Bayesian-)bootstrap entry points", {
	inf <- fx()
	reason <- "zero_augmented_poisson_bca_not_supported"
	expect_unsupported_error(edi_result_strip(inf$compute_pval(delta = 0, procedure = edi_bootstrap(type = "bca", B = 20), control = edi_control(show_progress = FALSE))), reason)
	expect_unsupported_error(edi_result_strip(inf$compute_ci(alpha = 0.05, procedure = edi_bootstrap(type = "bca", B = 20), control = edi_control(show_progress = FALSE))), reason)
	expect_unsupported_error(edi_result_strip(inf$compute_pval(delta = 0, procedure = edi_bootstrap(weights = "bayesian", type = "bca", B = 20), control = edi_control(show_progress = FALSE))), reason)
	expect_unsupported_error(edi_result_strip(inf$compute_ci(alpha = 0.05, procedure = edi_bootstrap(weights = "bayesian", type = "bca", B = 20), control = edi_control(show_progress = FALSE))), reason)
	# case-insensitive
	expect_unsupported_error(edi_result_strip(inf$compute_pval(delta = 0, procedure = edi_bootstrap(type = "BCA", B = 20), control = edi_control(show_progress = FALSE))), reason)
	expect_false(inf$is_nonestimable("any"))
})
