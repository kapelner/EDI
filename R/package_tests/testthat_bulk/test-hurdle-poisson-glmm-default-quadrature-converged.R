library(testthat)
library(EDI)

# v1.1.0-TODO-324: the hurdle-Poisson GLMM kernels (fast_hurdle_poisson_glmm_cpp, fast_kk_combined_hurdle_poisson_cpp
# and the get_hurdle_poisson_glmm_* evaluators) integrate each matched pair by adaptive Gauss-Hermite quadrature with
# 40 nodes by default. The old default, 7 plain nodes, was not a converged quadrature: on matched pairs with a large
# pair SD or large counts it moved the treatment estimate by up to ~20 SEs (200 plain nodes still missed by ~2 SEs).
# Tolerance (stated in the TODO): at the default, the treatment estimate is within 1e-3 SE and log sigma within 1e-3
# of a 100-node adaptive fit. Measured over a 144-dataset grid (20/50/150 pairs; pair SD 0.3/1/2; low/high zero share;
# unweighted and Bayesian-bootstrap weights), the worst KK-combined gaps at 40 nodes were 5.2e-4 SE and 7.2e-4 in log
# sigma. The plain fit (fast_hurdle_poisson_glmm_cpp) stops on L-BFGS's relative-decrease rule, which leaves up to
# ~7e-3 SE of optimizer noise at any node count (v1.1.0-TODO-325), so its check here is looser.
# The R reference implementation is in helper-hurdle-poisson-adaptive-quadrature-reference.R.

hp_large_sd_pairs <- function(P = 50L, sigma = 2, seed = 324L) {
	set.seed(seed)
	g <- rep(seq_len(P), each = 2L)
	w <- rep(c(1, 0), P)
	x <- rnorm(2L * P)
	lam <- exp(0.6 + 0.4 * w + 0.3 * x + rnorm(P, 0, sigma)[g])
	y <- qpois(runif(2L * P, dpois(0, lam), 1), lam)
	y[y < 1] <- 1
	y[runif(2L * P) < 0.15] <- 0
	list(X = cbind(1, w, x), y = y, g = g)
}

test_that("the default rule's log-likelihood matches a dense-grid integral where the old plain rule did not", {
	d <- hp_large_sd_pairs(P = 30L, sigma = 2, seed = 5L)
	par <- c(0.5, 0.4, 0.3, log(1.8))
	truth <- hp_dense_grid_neg_loglik(d$X, d$y, d$g, par)
	expect_equal(EDI:::get_hurdle_poisson_glmm_neg_loglik_cpp(d$X, d$y, d$g, par), truth, tolerance = 1e-4, scale = 1)
	# the C++ value is the adaptive rule of the R reference, to rounding
	expect_equal(EDI:::get_hurdle_poisson_glmm_neg_loglik_cpp(d$X, d$y, d$g, par, 15L),
		hp_adaptive_neg_loglik(d$X, d$y, d$g, par, 15L), tolerance = 1e-10)
})

test_that("the score is the exact gradient of the adaptive log-likelihood, at any node count", {
	skip_if_not_installed("numDeriv")
	d <- hp_large_sd_pairs(P = 20L, sigma = 1.5, seed = 11L)
	par <- c(0.4, 0.3, 0.2, log(1.2))
	for (K in c(7L, 40L)) {
		nll <- function(pp) EDI:::get_hurdle_poisson_glmm_neg_loglik_cpp(d$X, d$y, d$g, pp, K)
		expect_equal(as.numeric(EDI:::get_hurdle_poisson_glmm_score_cpp(d$X, d$y, d$g, par, K)),
			-numDeriv::grad(nll, par), tolerance = 1e-7, info = paste("n_gh", K))
	}
})

test_that("the default fit agrees with a 100-node adaptive fit (large pair SD, large counts)", {
	d <- hp_large_sd_pairs()
	kk_res_X <- cbind(1, rep(0:1, 10), seq(-1, 1, length.out = 20))
	kk_res_y <- c(2, 0, 1, 3, 0, 4, 1, 1, 0, 2, 5, 0, 1, 2, 3, 0, 1, 2, 0, 6)
	f_def <- EDI:::fast_kk_combined_hurdle_poisson_cpp(d$X, d$y, d$g, kk_res_X, kk_res_y, 1L)
	f_ref <- EDI:::fast_kk_combined_hurdle_poisson_cpp(d$X, d$y, d$g, kk_res_X, kk_res_y, 1L, n_gh = 100L)
	expect_true(f_def$converged)
	expect_lt(abs(f_def$b[2] - f_ref$b[2]) / sqrt(f_ref$ssq_b_T), 1e-3)
	expect_lt(abs(f_def$log_sigma - f_ref$log_sigma), 1e-3)
	h_def <- EDI:::fast_hurdle_poisson_glmm_cpp(d$X, d$y, d$g, 1L)
	h_ref <- EDI:::fast_hurdle_poisson_glmm_cpp(d$X, d$y, d$g, 1L, n_gh = 100L)
	expect_true(h_def$converged)
	expect_lt(abs(h_def$b[2] - h_ref$b[2]) / sqrt(h_ref$ssq_b_T), 1e-2)
	expect_lt(abs(h_def$log_sigma - h_ref$log_sigma), 1e-2)
})

test_that("integer pair weights still equal replicating the pairs (weights outside the integral)", {
	d <- hp_large_sd_pairs(P = 25L, sigma = 1, seed = 7L)
	k <- rep(c(1, 2, 3), length.out = 25L)
	fw <- EDI:::fast_hurdle_poisson_glmm_cpp(d$X, d$y, d$g, 1L, row_weights = k[d$g])
	copies <- rep(seq_len(25L), k)
	rr <- unlist(lapply(copies, function(cc) which(d$g == cc)))
	fr <- EDI:::fast_hurdle_poisson_glmm_cpp(d$X[rr, ], d$y[rr], rep(seq_along(copies), each = 2L), 1L)
	expect_equal(fw$loglik, fr$loglik, tolerance = 1e-8)
	par <- fw$params
	expect_equal(EDI:::get_hurdle_poisson_glmm_weighted_neg_loglik_cpp(d$X, d$y, d$g, k[d$g], par),
		EDI:::get_hurdle_poisson_glmm_neg_loglik_cpp(d$X[rr, ], d$y[rr], rep(seq_along(copies), each = 2L), par),
		tolerance = 1e-10)
})

test_that("repeated fits are identical (the centres are found from u = 0 on every evaluation)", {
	d <- hp_large_sd_pairs(P = 30L, sigma = 1, seed = 3L)
	a <- EDI:::fast_hurdle_poisson_glmm_cpp(d$X, d$y, d$g, 1L)
	b <- EDI:::fast_hurdle_poisson_glmm_cpp(d$X, d$y, d$g, 1L)
	expect_identical(a$params, b$params)
	expect_identical(a$vcov, b$vcov)
})
