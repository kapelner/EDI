library(testthat)
library(EDI)

# InferenceCountHurdleNegBin's five compute_jackknife_*() overrides (estimate, bias_estimate, std_error,
# wald_two_sided_pval, wald_confidence_interval): the class's own documentation states delete-one refits of
# this two-part jointly-estimated-dispersion model are numerically unstable, so every one of these always
# short-circuits to NA and flags "hurdle_negbin_jackknife_not_supported" -- never attempting a refit. This
# behavior was previously only asserted indirectly, via a registry exclusion-list test confirming jackknife
# is NOT offered for this class name; no test ever actually called these five methods on a real instance.

fx <- function(seed = 1L, n = 40L) {
	set.seed(seed)
	X <- data.frame(x1 = rnorm(n))
	d <- DesignFixedBernoulli$new(response_type = "count", n = n, seed = seed, verbose = FALSE)
	d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
	w <- d$get_w(); y <- rnbinom(n, mu = exp(0.5 + 0.4 * w + 0.3 * X$x1), size = 2)
	d$add_all_subject_responses(y)
	InferenceCountHurdleNegBin$new(d, verbose = FALSE)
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

test_that("every jackknife method raises the registry's classed error (hurdle_negbin_jackknife_not_supported) and leaves the fit alone", {
	inf <- fx()
	est <- suppressWarnings(inf$compute_estimate())
	expect_false(inf$supports("jackknife"))
	# v1.1.0-TODO-299 Phase 4: the jackknife methods are private; pin the class's own overrides, and the verb refuses too
	for (m in c("compute_jackknife_estimate", "compute_jackknife_bias_estimate", "compute_jackknife_std_error", "compute_jackknife_wald_two_sided_pval", "compute_jackknife_wald_confidence_interval")) expect_unsupported_error(edi_test_removed_method(inf, m)(), "hurdle_negbin_jackknife_not_supported")
	expect_s3_class(tryCatch(inf$compute_se(procedure = edi_jackknife()), error = function(e) e), "edi_unsupported_procedure_error")
	expect_identical(suppressWarnings(inf$compute_estimate()), est)
})
