library(testthat)
library(EDI)

# InferenceCountKKGLMM used to accept optimization_alg = "irls", but its native Poisson-GLMM kernel
# optimizes the quadrature marginal likelihood with Newton-Raphson or L-BFGS only: with "irls" the kernel
# returned converged = FALSE on every fit, so compute_estimate() silently came back NA with nonestimable
# reason "kk_glmm_fit_failed". "irls" is now rejected at construction.

count_kk_glmm_optim_design <- function(n = 40L) {
	set.seed(5)
	des <- DesignSeqOneByOneKK14$new(response_type = "count", n = n, seed = 11L, verbose = FALSE)
	X <- data.frame(x = rnorm(n), z = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	des$add_all_subject_responses(rpois(n, exp(0.5 + 0.3 * des$get_w() + 0.3 * X$x)))
	des
}

test_that("optimization_alg = 'irls' errors at construction with the normal validation message", {
	des <- count_kk_glmm_optim_design()
	expect_error(InferenceCountKKGLMM$new(des, optimization_alg = "irls", verbose = FALSE),
		"'arg' should be one of")
	inf <- InferenceCountKKGLMM$new(des, verbose = FALSE)
	expect_error(inf$set_optimization_alg("irls"), "'arg' should be one of")
})

test_that("the default, 'lbfgs' and 'newton_raphson' still fit and agree", {
	des <- count_kk_glmm_optim_design()
	inf_default <- InferenceCountKKGLMM$new(des, verbose = FALSE)
	expect_identical(inf_default$get_optimization_alg(), "newton_raphson")
	est <- c(
		default = inf_default$compute_estimate(),
		lbfgs = InferenceCountKKGLMM$new(des, optimization_alg = "lbfgs", verbose = FALSE)$compute_estimate(),
		newton_raphson = InferenceCountKKGLMM$new(des, optimization_alg = "newton_raphson", verbose = FALSE)$compute_estimate()
	)
	expect_true(all(is.finite(est)))
	expect_identical(est[["default"]], est[["newton_raphson"]])
	expect_equal(est[["lbfgs"]], est[["newton_raphson"]], tolerance = 1e-3)
})
