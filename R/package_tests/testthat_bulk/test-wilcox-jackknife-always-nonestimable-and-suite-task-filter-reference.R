library(testthat)
library(EDI)

# The "jackknife is never estimable" declaration: the per-class constant
# jackknife_always_nonestimable() (FALSE in the base, TRUE for the Wilcox
# Hodges-Lehmann classes), the registry helper that walks the class hierarchy to find it,
# the suite's method planner that drops the jackknife task for such classes, and the
# Wilcox class's five public jackknife methods (NA plus a cached reason and stage).

Z <- function(x) get(x, envir = asNamespace("EDI"))

wilcox_fx <- function(n = 30L) {
	set.seed(1)
	des <- DesignFixediBCRD$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n))); des$assign_w_to_all_subjects()
	des$add_all_subject_responses(des$get_w() + rnorm(n))
	inf <- InferenceAllSimpleWilcox$new(des, verbose = FALSE)
	list(inf = inf, p = inf$.__enclos_env__$private, des = des)
}

test_that("the constant is FALSE by default and TRUE for the Wilcox classes", {
	f <- wilcox_fx()
	expect_true(f$p$jackknife_always_nonestimable())
	ols <- InferenceContinOLS$new(f$des, verbose = FALSE)
	expect_false(ols$.__enclos_env__$private$jackknife_always_nonestimable())
})

test_that("the registry helper resolves the constant through the class hierarchy without constructing objects", {
	h <- Z("inference_class_jackknife_always_nonestimable")
	expect_true(h("InferenceAllSimpleWilcox"))
	expect_true(h("InferenceAllKKWilcoxIVWC"))
	expect_false(h("InferenceContinOLS"))
	expect_false(h("InferenceCountPoisson"))
	expect_false(h("NoSuchClassAnywhere"))                                          # unknown name -> not flagged
})

test_that("the suite drops the jackknife method for always-nonestimable classes and keeps it elsewhere", {
	f <- wilcox_fx()
	plan <- Z("run_all_inference_class_applicable_methods")
	m_all <- c("asymptotic", "jackknife")
	got_w <- plan("InferenceAllSimpleWilcox", m_all, des_obj = f$des)
	expect_false("jackknife" %in% got_w)
	got_o <- plan("InferenceContinOLS", m_all, des_obj = f$des)
	expect_true("jackknife" %in% got_o)
})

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

test_that("every jackknife method raises the registry's classed error (wilcox_hl_jackknife_not_supported) and leaves the fit alone", {
	inf <- wilcox_fx()$inf
	est <- suppressWarnings(inf$compute_estimate())
	expect_false(inf$supports("jackknife"))
	# v1.1.0-TODO-299: through the verbs.
	calls <- list(
		estimate = function() inf$compute_estimate(estimate_type = "jackknife_bc"),
		se = function() inf$compute_se(procedure = edi_jackknife()),
		pval = function() inf$compute_pval(procedure = edi_wald(se = edi_jackknife())),
		ci = function() inf$compute_ci(procedure = edi_wald(se = edi_jackknife())))
	# The verbs refuse from the class registry (no jackknife capability) with the class's own reason
	# (wilcox_hl_jackknife_not_supported; the registry's generic jackknife_not_supported is kept in
	# `registry_reason`), and for the bias-corrected estimate the estimate-type refusal.
	expect_error(calls$estimate(), class = "edi_estimate_type_not_supported")
	for (m in c("se", "pval", "ci")) {
		err = expect_unsupported_error(calls[[m]](), "wilcox_hl_jackknife_not_supported")
		expect_identical(err$registry_reason, "jackknife_not_supported")
	}
	expect_identical(suppressWarnings(inf$compute_estimate()), est)
})
