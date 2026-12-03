library(testthat)
library(EDI)

# InferenceSurvivalDepCensTransformRegr's five compute_jackknife_*() overrides (estimate, bias_estimate,
# std_error, wald_two_sided_pval, wald_confidence_interval): leave-one-out bias correction is documented as
# unstable for this model's likelihood, so every one of these always short-circuits to NA and flags
# "dep_cens_transform_jackknife_not_supported" -- but unlike the analogous always-refuse jackknife clusters
# on InferenceCountNegBin/InferenceCountHurdleNegBin (covered elsewhere), each of THESE five first calls
# self$compute_estimate(estimate_only = TRUE) as a side effect (wrapped in its own tryCatch), so the ordinary
# point estimate ends up cached even though the jackknife call itself still reports non-estimable and
# returns NA. No test anywhere called any of these five methods.

fx <- function(seed = 2L, n = 60L) {
	set.seed(seed)
	des <- DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n))); des$assign_w_to_all_subjects()
	w <- des$get_w(); des$add_all_subject_responses(rexp(n, exp(0.4 * w)))
	InferenceSurvivalDepCensTransformRegr$new(des, verbose = FALSE)
}

# TODO-116: unsupported-procedure stubs signal a classed `edi_unsupported_procedure` warning, return NA, record
# cached_values$unsupported_procedure_reason, and leave is_nonestimable() and the Wald caches untouched.

# Owner ruling 2026-12-03: the inference registry declares this procedure unsupported for the class, so it is not
# advertised and every call raises an error of class edi_unsupported_procedure_error carrying the reason (it used
# to warn and return NA). The fit's estimate and state are left alone.
expect_unsupported_error <- function(expr, reason) {
	err <- tryCatch(expr, error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure_error")
	if (inherits(err, "edi_unsupported_procedure_error")) expect_identical(err$reason, reason)
	invisible(err)
}

test_that("every jackknife method raises the registry's classed error (dep_cens_transform_jackknife_not_supported) and leaves the fit alone", {
	inf <- fx()
	est <- suppressWarnings(inf$compute_estimate())
	expect_false(inf$supports("jackknife"))
	for (m in c("compute_jackknife_estimate", "compute_jackknife_bias_estimate", "compute_jackknife_std_error", "compute_jackknife_wald_two_sided_pval", "compute_jackknife_wald_confidence_interval")) expect_unsupported_error(inf[[m]](), "dep_cens_transform_jackknife_not_supported")
	expect_identical(suppressWarnings(inf$compute_estimate()), est)
})
