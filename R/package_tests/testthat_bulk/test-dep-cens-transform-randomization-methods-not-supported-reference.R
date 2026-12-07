library(testthat)
library(EDI)

# InferenceSurvivalDepCensTransformRegr's compute_rand_two_sided_pval()/compute_rand_confidence_interval()
# (inference_survival_dep_cens_transform.R) are documented as always unavailable for this model --
# each randomization draw would require a full dependent-censoring likelihood refit and isn't
# stable enough for the comprehensive suite -- so both unconditionally short-circuit to NA (or an
# all-NA CI) and flag "dep_cens_transform_randomization_not_supported". Like the analogous jackknife
# cluster on the same class (already covered), each first calls
# self$compute_estimate(estimate_only = TRUE) as a side effect (wrapped in its own tryCatch), so the
# ordinary point estimate ends up cached even though the randomization call itself still reports
# non-estimable. No test anywhere called either method.

# TODO-116: the stubs warn (`edi_unsupported_procedure`), return NA, record
# cached_values$unsupported_procedure_reason, and do not set the nonestimable flag.

fx <- function(seed = 2L, n = 60L) {
	set.seed(seed)
	des <- DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n))); des$assign_w_to_all_subjects()
	w <- des$get_w(); des$add_all_subject_responses(rexp(n, exp(0.4 * w)))
	InferenceSurvivalDepCensTransformRegr$new(des, verbose = FALSE)
}



# docs-claims audit, finding docs-claims-dce6a05a5: the third randomization method,
# approximate_randomization_distribution_beta_hat_T(), is also an unsupported stub.

# Owner ruling 2026-12-03: the inference registry declares this procedure unsupported for the class, so it is not
# advertised and every call raises an error of class edi_unsupported_procedure_error carrying the reason (it used
# to warn and return NA). The fit's estimate and state are left alone.
expect_unsupported_error <- function(expr, reason) {
	err <- tryCatch(expr, error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure_error")
	if (inherits(err, "edi_unsupported_procedure_error")) expect_identical(err$reason, reason)
	invisible(err)
}

test_that("every randomization_test method raises the registry's classed error (dep_cens_transform_randomization_not_supported) and leaves the fit alone", {
	inf <- fx()
	est <- suppressWarnings(inf$compute_estimate())
	expect_false(inf$supports("randomization_test"))
	# v1.1.0-TODO-299 Phase 4: the three removed methods are reached through their verb replacements
	expect_unsupported_error(inf$compute_pval(procedure = edi_randomization(r = 19L)), "dep_cens_transform_randomization_not_supported")
	expect_unsupported_error(inf$compute_ci(procedure = edi_randomization(r = 19L)), "dep_cens_transform_randomization_not_supported")
	expect_unsupported_error(resampled_draws(inf$compute_pval(procedure = edi_randomization(r = 19L))), "dep_cens_transform_randomization_not_supported")
	expect_identical(suppressWarnings(inf$compute_estimate()), est)
})
