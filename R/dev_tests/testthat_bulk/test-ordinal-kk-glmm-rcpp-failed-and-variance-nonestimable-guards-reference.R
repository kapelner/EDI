library(testthat)
library(EDI)

# InferenceOrdinalKKGLMM's private shared_rcpp() (inference_ordinal_KK_combined.R, the class's own
# native fitter, distinct from InferenceOrdinalKKGEE's/the shared generic KK-GLMM
# mixin's already-covered "kk_glmm_fit_failed") has three distinct guards:
#   1. "kk_glmm_rcpp_failed": fast_ordinal_glmm_cpp() itself fails -- returns NULL, doesn't converge,
#      hits the iteration cap, or gives a non-finite gradient norm.
#   2. "kk_glmm_standard_error_unavailable": the fit succeeds (converged, finite coefficients), but
#      neither the direct ssq_b_T estimate nor the Fisher-information-inverse fallback gives a
#      usable (finite, positive, within-threshold) standard error. The estimate stays and Wald is NA with a
#      classed warning, as in the KK CLMM classes (DECISION-v1.0.7-TODO-244, M2).
#   3. "kk_glmm_rcpp_variance_nonestimable": a finite standard error beyond max_abs_reasonable_coef marks a diverged
#      fit, which is refused.
# Reached via InferenceOrdinalKKGLMM by mocking fast_ordinal_glmm_cpp() directly,
# the same local_mocked_bindings(..., .package = "EDI") technique already used elsewhere in this
# suite for analogous unreachable-in-practice failure paths.

ordinal_kk_glmm_fixture <- function(seed = 1L, n = 30L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	des$add_all_subject_responses(sample(1:4, n, replace = TRUE))
	InferenceOrdinalKKGLMM$new(des, verbose = FALSE)
}

test_that("'kk_glmm_rcpp_failed' fires when fast_ordinal_glmm_cpp() itself fails", {
	inf <- ordinal_kk_glmm_fixture()
	p <- inf$.__enclos_env__$private
	local_mocked_bindings(fast_ordinal_glmm_cpp = function(...) NULL, .package = "EDI")

	p$shared_rcpp(estimate_only = TRUE)
	expect_identical(inf$get_nonestimable_reason(), "kk_glmm_rcpp_failed")
})

mock_fit_without_variance <- function(b1 = 0.5, converged = TRUE, ssq = NA_real_) function(X, y, group_id, K, j_T, ...) {
	list(
		converged = converged, hit_iteration_cap = FALSE, gradient_norm = 0.001,
		alpha = rep(0, K - 1), b = c(b1, rep(0, ncol(X) - 1)), log_sigma = -3,
		ssq_b_T = ssq, fisher_information = matrix(NA_real_, ncol(X) + K, ncol(X) + K)
	)
}

test_that("a valid fit without a usable model SE keeps its estimate and reports Wald as unavailable", {
	local_mocked_bindings(fast_ordinal_glmm_cpp = mock_fit_without_variance(), .package = "EDI")
	inf <- ordinal_kk_glmm_fixture(seed = 2L)
	p <- inf$.__enclos_env__$private
	expect_equal(as.numeric(inf$compute_estimate()), 0.5)
	expect_true(is.na(p$cached_values$s_beta_hat_T))
	expect_false(inf$is_nonestimable("estimate"))
	expect_true(inf$is_nonestimable("se"))
	expect_identical(inf$get_nonestimable_reason(), "kk_glmm_standard_error_unavailable")
	# the default (CR1), the class's own SE and the explicit CR1: NA each, never an interval from the sandwich alone
	for (se in c("auto", "class_default", "CR1")) {
		fresh <- ordinal_kk_glmm_fixture(seed = 2L)
		expect_warning(pv <- fresh$compute_pval(procedure = edi_wald(se = se)), class = "edi_wald_unavailable_warning")
		expect_true(is.na(as.numeric(pv)), info = se)
		expect_warning(ci <- fresh$compute_ci(procedure = edi_wald(se = se)), class = "edi_wald_unavailable_warning")
		expect_true(all(is.na(as.numeric(ci))), info = se)
		expect_true(is.na(suppressWarnings(as.numeric(fresh$compute_se(procedure = edi_wald(se = se))))), info = se)
		expect_equal(suppressWarnings(as.numeric(fresh$compute_estimate())), 0.5, info = se)
	}
})

test_that("a missing model SE is treated as in InferenceOrdinalKKCLMM, and a failed fit is still refused", {
	des <- ordinal_kk_glmm_fixture(seed = 2L)$get_design_object()
	clmm <- InferenceOrdinalKKCLMM$new(des, verbose = FALSE)
	cp <- clmm$.__enclos_env__$private
	est <- as.numeric(clmm$compute_estimate())
	cp$cached_values$s_beta_hat_T <- NULL
	cp$max_abs_reasonable_coef <- abs(est) * (1 + 1e-6) # the estimate passes, its larger SE does not
	expect_equal(suppressWarnings(as.numeric(clmm$compute_estimate())), est, tolerance = 1e-6)
	expect_warning(cv <- clmm$compute_ci(), class = "edi_wald_unavailable_warning")
	expect_true(all(is.na(as.numeric(cv))))
	local_mocked_bindings(fast_ordinal_glmm_cpp = mock_fit_without_variance(converged = FALSE), .package = "EDI")
	inf <- InferenceOrdinalKKGLMM$new(des, verbose = FALSE)
	expect_true(is.na(suppressWarnings(as.numeric(inf$compute_estimate()))))
	expect_identical(inf$get_nonestimable_reason(), "kk_glmm_rcpp_failed")
	local_mocked_bindings(fast_ordinal_glmm_cpp = mock_fit_without_variance(b1 = 1e6), .package = "EDI")
	inf <- InferenceOrdinalKKGLMM$new(des, verbose = FALSE)
	expect_true(is.na(suppressWarnings(as.numeric(inf$compute_estimate()))))
	expect_identical(inf$get_nonestimable_reason(), "kk_glmm_rcpp_nonestimable")
	# sigma_b ran off in a simulated data set: estimate 872, sigma_b 2236, SE 3.2e5
	local_mocked_bindings(fast_ordinal_glmm_cpp = mock_fit_without_variance(b1 = 872, ssq = 1e11), .package = "EDI")
	inf <- InferenceOrdinalKKGLMM$new(des, verbose = FALSE)
	expect_true(is.na(suppressWarnings(as.numeric(inf$compute_estimate()))))
	expect_identical(inf$get_nonestimable_reason(), "kk_glmm_rcpp_variance_nonestimable")
})
