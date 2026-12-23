library(testthat)
library(EDI)

# InferenceCountNegBin's five compute_jackknife_*() overrides (estimate, bias_estimate, std_error,
# wald_two_sided_pval, wald_confidence_interval): the class's own documentation states delete-one refits
# of the negative-binomial model are numerically unstable, so every one of these always short-circuits to
# NA and flags "negbin_jackknife_not_supported" -- never attempting a refit. The identical pattern on the
# sibling InferenceCountHurdleNegBin class is now covered elsewhere in this suite; this single-part
# InferenceCountNegBin's own five overrides had no test anywhere calling them.

fx <- function(seed = 1L, n = 40L) {
	set.seed(seed)
	X <- data.frame(x1 = rnorm(n))
	d <- DesignFixedBernoulli$new(response_type = "count", n = n, seed = seed, verbose = FALSE)
	d$add_all_subjects_to_experiment(X); d$assign_w_to_all_subjects()
	w <- d$get_w(); y <- rnbinom(n, mu = exp(0.5 + 0.4 * w + 0.3 * X$x1), size = 2)
	d$add_all_subject_responses(y)
	InferenceCountNegBin$new(d, verbose = FALSE)
}

# TODO-116: the stubs now signal a classed `edi_unsupported_procedure` warning, record
# cached_values$unsupported_procedure_reason, and leave is_nonestimable() / the Wald caches alone.
unsup <- function(inf, expr) {
	val <- NULL
	expect_warning(val <- expr, class = "edi_unsupported_procedure")
	val
}

# Owner ruling 2026-12-03: the inference registry declares this procedure unsupported for the class, so it is not
# advertised and every call raises an error of class edi_unsupported_procedure_error carrying the reason (it used
# to warn and return NA). The fit's estimate and state are left alone.
expect_unsupported_error <- function(expr, reason) {
	err <- tryCatch(expr, error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure_error")
	if (inherits(err, "edi_unsupported_procedure_error")) expect_identical(err$reason, reason)
	invisible(err)
}

test_that("every jackknife method raises the registry's classed error (negbin_jackknife_not_supported) and leaves the fit alone", {
	inf <- fx()
	est <- suppressWarnings(inf$compute_estimate())
	expect_false(inf$supports("jackknife"))
	# v1.1.0-TODO-299 Phase 4: the five removed methods are reached through their verb replacements
	expect_unsupported_error(inf$compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife()), "negbin_jackknife_not_supported")
	expect_unsupported_error(estimated_bias(inf$compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife())), "negbin_jackknife_not_supported")
	expect_unsupported_error(inf$compute_se(procedure = edi_jackknife()), "negbin_jackknife_not_supported")
	expect_unsupported_error(inf$compute_pval(procedure = edi_wald(se = edi_jackknife())), "negbin_jackknife_not_supported")
	expect_unsupported_error(inf$compute_ci(procedure = edi_wald(se = edi_jackknife())), "negbin_jackknife_not_supported")
	expect_identical(suppressWarnings(inf$compute_estimate()), est)
})
