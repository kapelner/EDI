library(testthat)
library(EDI)

# InferenceCountKKGLMM's private compute_weighted_glmm_bootstrap_estimate() (inference_count_KK_
# combined.R) had no test reference anywhere despite compute_estimate_with_bootstrap_weights() (its
# only caller) being explicitly documented as the mechanism in the class's own roxygen. It dispatches
# a native Poisson-GLMM weighted refit (fast_poisson_glmm_cpp with row_weights). Since v1.1.0-TODO-321 a
# failed native fit (non-convergence, error, or an unreasonably extreme coefficient) is nonestimable
# (NA, reason "kk_poisson_glmm_weighted_fit_failed"); glmmTMB is never run in its place.
#   1. With a genuinely weighted refit matches an independently re-derived call to
#      fast_poisson_glmm_cpp() with the same construction.
#   2. All-zero row weights return NA_real_ (reason "kk_poisson_glmm_weighted_no_rows").
#   3. A failed or extreme native fit returns NA_real_ with the reason set.

kk_glmm_count_fixture <- function(seed, n = 40L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "count", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	des$add_all_subject_responses(rpois(n, 3))
	inf <- InferenceCountKKGLMM$new(des, verbose = FALSE)
	inf$.__enclos_env__$private
}

test_that("with a genuinely weighted refit matches an independently re-derived fast_poisson_glmm_cpp() call", {
	priv <- kk_glmm_count_fixture(1L)
	set.seed(2L); row_weights <- runif(priv$n, 0.3, 2)
	res <- priv$compute_weighted_glmm_bootstrap_estimate(row_weights)

	m_vec <- priv$m
	if (is.null(m_vec)) m_vec <- rep(NA_integer_, priv$n)
	m_vec[is.na(m_vec)] <- 0L
	group_id <- m_vec
	reservoir_idx <- which(group_id == 0L)
	if (length(reservoir_idx) > 0L) group_id[reservoir_idx] <- max(group_id) + seq_along(reservoir_idx)
	ok <- is.finite(row_weights) & row_weights > 0 & is.finite(as.numeric(priv$y))
	X_fit <- as.matrix(priv$create_design_matrix())[ok, , drop = FALSE]
	n_params <- ncol(X_fit) + 1L
	fit_ref <- EDI:::fast_poisson_glmm_cpp(
		X = X_fit, y = as.numeric(priv$y)[ok], group_id = as.integer(group_id)[ok], j_T = 1L,
		row_weights = as.numeric(row_weights)[ok],
		warm_start_params = priv$get_fit_warm_start_for_length("params", n_params),
		smart_cold_start = priv$smart_cold_start_default, estimate_only = TRUE,
		optimization_alg = priv$optimization_alg
	)
	expect_true(fit_ref$converged)
	expect_equal(res, as.numeric(fit_ref$b[2L]), tolerance = 1e-10)
})

test_that("all-zero row weights return NA_real_", {
	priv <- kk_glmm_count_fixture(3L)
	res <- priv$compute_weighted_glmm_bootstrap_estimate(rep(0, priv$n))
	expect_true(is.na(res))
})

test_that("when the native fit fails, the draw is nonestimable with a reason (no glmmTMB refit)", {
	priv <- kk_glmm_count_fixture(4L)
	local_mocked_bindings(fast_poisson_glmm_cpp = function(...) NULL, .package = "EDI")
	res <- priv$compute_weighted_glmm_bootstrap_estimate(rep(1, priv$n))
	expect_true(is.na(res))
	expect_identical(priv$cached_values$nonestimable_reason, "kk_poisson_glmm_weighted_fit_failed")
	expect_false(exists("fit_weighted_glmm_on_data", envir = priv, inherits = FALSE))
})

test_that("when the native fit converges with too-extreme a coefficient, the draw is nonestimable, not the extreme value", {
	priv <- kk_glmm_count_fixture(5L)
	expect_equal(priv$max_abs_reasonable_coef, 10000)
	local_mocked_bindings(fast_poisson_glmm_cpp = function(X, ...) list(converged = TRUE, b = c(0, 1e6)), .package = "EDI")
	res <- priv$compute_weighted_glmm_bootstrap_estimate(rep(1, priv$n))
	expect_true(is.na(res))
	expect_identical(priv$cached_values$nonestimable_reason, "kk_poisson_glmm_weighted_fit_failed")
})
