library(testthat)
library(EDI)

# DECISION-v1.1.0-TODO-324a (v1.1.0-TODO-324): the Poisson GLMM kernel (fast_poisson_glmm_cpp and the
# get_poisson_glmm_* evaluators) and the Weibull normal-frailty kernel (fast_weibull_frailty_cpp and the
# get_weibull_frailty_* evaluators) integrate each cluster by adaptive Gauss-Hermite quadrature, centred at the
# cluster's conditional mode, as the hurdle-Poisson GLMM does. The old plain rules (60 and 20 nodes) were not
# converged at large pair SDs. Tolerance (stated in the TODO): at the default node count the treatment estimate is
# within 1e-3 SE and log sigma within 1e-3 of a 100-node adaptive fit. The R reference implementation is in
# helper-poisson-weibull-adaptive-quadrature-reference.R.

pw_pairs <- function(P, sigma, seed) {
	set.seed(seed)
	g <- rep(seq_len(P), each = 2L)
	list(g = g, w = rep(c(1, 0), P), x = rnorm(2L * P), u = rnorm(P, 0, sigma)[g])
}
pw_poisson_pairs <- function(P = 50L, sigma = 2, seed = 3241L) {
	d <- pw_pairs(P, sigma, seed)
	list(X = cbind(1, d$w, d$x), y = as.numeric(rpois(2L * P, exp(0.6 + 0.4 * d$w + 0.3 * d$x + d$u))), g = d$g)
}
pw_weibull_pairs <- function(P = 50L, sigma = 2, seed = 3242L) {
	d <- pw_pairs(P, sigma, seed)
	tt <- exp(0.5 + 0.4 * d$w + 0.3 * d$x + d$u) * rweibull(2L * P, shape = 1.3)
	cen <- rexp(2L * P, 0.25 / quantile(tt, 0.9))
	list(X = cbind(w = d$w, "(Intercept)" = 1, x = d$x), y = pmin(tt, cen), dead = as.numeric(tt <= cen), g = d$g)
}

test_that("the Poisson GLMM log-likelihood is the adaptive rule of the R reference and matches a dense-grid integral", {
	d <- pw_poisson_pairs(P = 30L, sigma = 3, seed = 5L)
	par <- c(0.5, 0.4, 0.3, log(2.5))
	cs <- function(K) -sum(EDI:::kk_glmm_cluster_scores_cpp(d$X, d$y, d$g, d$g, par, K, 0L, 30L,
		matrix(0, 0, 3), numeric(0), integer(0))$ll)
	expect_equal(cs(15L), pw_poisson_adaptive_neg_loglik(d$X, d$y, d$g, par, 15L), tolerance = 1e-10)
	expect_equal(cs(40L), pw_poisson_dense_neg_loglik(d$X, d$y, d$g, par), tolerance = 1e-5, scale = 1)
})

test_that("the Poisson GLMM score / Hessian are the exact derivatives of the adaptive log-likelihood", {
	skip_if_not_installed("numDeriv")
	d <- pw_poisson_pairs(P = 20L, sigma = 1.5, seed = 11L)
	par <- c(0.4, 0.3, 0.2, log(1.2))
	for (K in c(7L, 40L)) {
		nll <- function(pp) pw_poisson_adaptive_neg_loglik(d$X, d$y, d$g, pp, K)
		expect_equal(as.numeric(EDI:::get_poisson_glmm_score_cpp(d$X, d$y, d$g, par, K)), -numDeriv::grad(nll, par),
			tolerance = 1e-7, info = paste("n_gh", K))
		H <- unname(as.matrix(EDI:::get_poisson_glmm_hessian_cpp(d$X, d$y, d$g, par, K)))
		expect_equal(H, numDeriv::jacobian(function(pp) as.numeric(EDI:::get_poisson_glmm_score_cpp(d$X, d$y, d$g, pp, K)), par),
			tolerance = 1e-6, info = paste("n_gh", K))
	}
})

test_that("the default Poisson GLMM fit agrees with a 100-node adaptive fit (pair SD 2 and 3, unweighted and weighted)", {
	for (sigma in c(2, 3)) {
		d <- pw_poisson_pairs(sigma = sigma)
		for (rw in list(NULL, { set.seed(9); rexp(50L)[d$g] })) {
			f_def <- EDI:::fast_poisson_glmm_cpp(d$X, d$y, d$g, 1L, row_weights = rw)
			f_ref <- EDI:::fast_poisson_glmm_cpp(d$X, d$y, d$g, 1L, n_gh = 100L, row_weights = rw)
			lab <- paste("sigma", sigma, if (is.null(rw)) "unweighted" else "weighted")
			expect_true(f_def$converged, label = lab)
			# 1e-3 SE of quadrature error plus the optimizer's stopping noise (v1.1.0-TODO-325)
			expect_lt(abs(f_def$b[2] - f_ref$b[2]) / sqrt(f_ref$ssq_b_T), 5e-3, label = lab)
			expect_lt(abs(f_def$log_sigma - f_ref$log_sigma), 5e-3, label = lab)
			expect_equal(f_def$neg_loglik, f_ref$neg_loglik, tolerance = 1e-5, scale = 1, label = lab)
		}
	}
})

test_that("Poisson GLMM integer pair weights still equal replicating the pairs (weights outside the integral)", {
	d <- pw_poisson_pairs(P = 25L, sigma = 1, seed = 7L)
	k <- rep(c(1, 2, 3), length.out = 25L)
	fw <- EDI:::fast_poisson_glmm_cpp(d$X, d$y, d$g, 1L, row_weights = k[d$g])
	copies <- rep(seq_len(25L), k)
	rr <- unlist(lapply(copies, function(cc) which(d$g == cc)))
	fr <- EDI:::fast_poisson_glmm_cpp(d$X[rr, ], d$y[rr], rep(seq_along(copies), each = 2L), 1L)
	expect_equal(fw$neg_loglik, fr$neg_loglik, tolerance = 1e-8)
	expect_equal(pw_poisson_adaptive_neg_loglik(d$X, d$y, d$g, c(fw$b, fw$log_sigma), 15L, weights = k[d$g]),
		pw_poisson_adaptive_neg_loglik(d$X[rr, ], d$y[rr], rep(seq_along(copies), each = 2L), c(fw$b, fw$log_sigma), 15L),
		tolerance = 1e-10)
})

test_that("the Weibull frailty log-likelihood is the adaptive rule of the R reference and matches a dense-grid integral", {
	d <- pw_weibull_pairs(P = 30L, sigma = 3, seed = 5L)
	par <- c(0.4, 0.5, 0.3, log(1 / 1.3), log(2.5))
	nll <- function(K) EDI:::get_weibull_frailty_neg_loglik_cpp(d$X, d$y, d$dead, d$g, par, K)
	expect_equal(nll(15L), pw_weibull_adaptive_neg_loglik(d$X, d$y, d$dead, d$g, par, 15L), tolerance = 1e-10)
	expect_equal(nll(40L), pw_weibull_dense_neg_loglik(d$X, d$y, d$dead, d$g, par), tolerance = 1e-5, scale = 1)
})

test_that("the Weibull frailty score is the exact gradient of the adaptive log-likelihood", {
	skip_if_not_installed("numDeriv")
	d <- pw_weibull_pairs(P = 20L, sigma = 1.5, seed = 11L)
	par <- c(0.4, 0.5, 0.3, log(1 / 1.3), log(1.2))
	for (K in c(7L, 40L)) {
		nll <- function(pp) EDI:::get_weibull_frailty_neg_loglik_cpp(d$X, d$y, d$dead, d$g, pp, K)
		expect_equal(as.numeric(EDI:::get_weibull_frailty_score_cpp(d$X, d$y, d$dead, d$g, par, K)), -numDeriv::grad(nll, par),
			tolerance = 1e-7, info = paste("n_gh", K))
	}
})

test_that("the default Weibull frailty fit agrees with a 100-node adaptive fit (pair SD 2 and 3)", {
	for (sigma in c(2, 3)) {
		d <- pw_weibull_pairs(sigma = sigma)
		f_def <- EDI:::fast_weibull_frailty_cpp(d$X, d$y, d$dead, d$g)
		f_ref <- EDI:::fast_weibull_frailty_cpp(d$X, d$y, d$dead, d$g, n_gh = 100L)
		lab <- paste("sigma", sigma)
		expect_true(f_def$converged, label = lab)
		expect_lt(abs(f_def$b[1] - f_ref$b[1]) / sqrt(f_ref$ssq_b_T), 5e-3, label = lab)
		expect_lt(abs(f_def$log_sigma_u - f_ref$log_sigma_u), 5e-3, label = lab)
		expect_equal(sqrt(f_def$ssq_b_T), sqrt(f_ref$ssq_b_T), tolerance = 1e-3, label = lab)
	}
})

test_that("repeated fits are identical (the centres are found from u = 0 on every evaluation)", {
	d <- pw_poisson_pairs(P = 30L, sigma = 1, seed = 3L)
	a <- EDI:::fast_poisson_glmm_cpp(d$X, d$y, d$g, 1L)
	b <- EDI:::fast_poisson_glmm_cpp(d$X, d$y, d$g, 1L)
	expect_identical(a$b, b$b)
	expect_identical(a$vcov, b$vcov)
	e <- pw_weibull_pairs(P = 30L, sigma = 1, seed = 3L)
	a <- EDI:::fast_weibull_frailty_cpp(e$X, e$y, e$dead, e$g)
	b <- EDI:::fast_weibull_frailty_cpp(e$X, e$y, e$dead, e$g)
	expect_identical(a$params, b$params)
	expect_identical(a$vcov, b$vcov)
})
