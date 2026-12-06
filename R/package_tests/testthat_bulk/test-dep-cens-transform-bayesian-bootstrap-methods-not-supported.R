library(testthat)
library(EDI)

# v1.0.6-TODO-176: InferenceSurvivalDepCensTransformRegr's Bayesian bootstrap replaced each weighted draw with a
# weighted Cox fit, whose treatment coefficient is a log hazard ratio under independent censoring, while the class
# estimates a log time ratio under dependent censoring. The joint likelihood takes no observation weights, so the
# Bayesian-bootstrap methods are unsupported, like the class's jackknife and randomization methods. Since the owner
# ruling of 2026-12-03 the inference registry declares this (the class no longer advertises `bayesian_bootstrap`) and
# each method raises an error of class `edi_unsupported_procedure_error` carrying the reason; the point estimate and
# the nonestimable flag are left alone. (Until then each warned and returned NA.)

unsup_err <- function(expr) { err <- tryCatch(expr, error = function(e) e); expect_s3_class(err, "edi_unsupported_procedure_error"); err }
reason <- "dep_cens_transform_bayesian_bootstrap_not_supported"

fx <- function(seed = 2L, n = 60L) {
	set.seed(seed)
	des <- DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n))); des$assign_w_to_all_subjects()
	w <- des$get_w(); des$add_all_subject_responses(rexp(n, exp(0.4 * w)))
	InferenceSurvivalDepCensTransformRegr$new(des, verbose = FALSE)
}

test_that("the Bayesian bootstrap is not advertised", {
	expect_false(fx()$supports("bayesian_bootstrap"))
})

test_that("compute_bayesian_bootstrap_two_sided_pval raises the classed error and keeps the estimate", {
	inf <- fx()
	est <- inf$compute_estimate()
	err <- unsup_err(edi_result_strip(inf$compute_pval(procedure = edi_bootstrap(weights = "bayesian", B = 11), control = edi_control(show_progress = FALSE))))
	expect_identical(err$reason, reason)
	expect_false(inf$is_nonestimable("any"))
	expect_identical(inf$compute_estimate(), est)
})

test_that("compute_bayesian_bootstrap_confidence_interval raises the classed error", {
	inf <- fx(seed = 3L)
	err <- unsup_err(edi_result_strip(inf$compute_ci(alpha = 0.1, procedure = edi_bootstrap(weights = "bayesian", B = 11), control = edi_control(show_progress = FALSE))))
	expect_identical(err$reason, reason)
	expect_false(inf$is_nonestimable("any"))
})

test_that("compute_estimate_with_bootstrap_weights raises the classed error and keeps the estimate", {
	inf <- fx(seed = 4L)
	est <- inf$compute_estimate()
	expect_true(is.finite(est))
	set.seed(1L)
	err <- unsup_err(inf$compute_estimate_with_bootstrap_weights(rexp(60)))
	expect_identical(err$reason, reason)
	expect_identical(inf$compute_estimate(), est)
})
