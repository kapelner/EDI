library(testthat)
library(EDI)

# v1.0.7-TODO-5: the logistic / Poisson GLMM and the ordinal CLMM kernels ran
# their full log-sigma multistart screen even when handed a warm start that was
# already the optimum, so warm-started refits cost as much as cold fits. A
# supplied start that is stationary on the same objective (and away from the
# variance bounds) is now accepted after one iteration; cold fits and
# nonstationary warm starts still run the screen.

ns <- asNamespace("EDI")

paired_fixture <- function(seed = 1203L, np = 100L) {
	set.seed(seed)
	n <- 2L * np
	g <- rep(seq_len(np), each = 2L)
	w <- rep(c(0, 1), np)
	x1 <- stats::rnorm(n)
	u <- stats::rnorm(np, 0, 0.8)[g]
	list(
		g = g, X = cbind(1, w, x1), Xo = cbind(w = w, x1 = x1),
		yb = stats::rbinom(n, 1L, stats::plogis(-0.2 + 0.5 * w + 0.4 * x1 + u)),
		yp = stats::rpois(n, exp(0.3 + 0.4 * w + 0.3 * x1 + u)),
		yo = as.integer(cut(0.6 * w + 0.5 * x1 + u + stats::rlogis(n), c(-Inf, -1, 0.5, 2, Inf)))
	)
}

test_that("logistic GLMM: a warm start at the optimum is accepted after one iteration", {
	d <- paired_fixture()
	cold <- ns$fast_logistic_glmm_cpp(d$X, d$yb, d$g, 2L)
	warm <- ns$fast_logistic_glmm_cpp(d$X, d$yb, d$g, 2L, warm_start_params = cold$params)
	expect_true(cold$converged)
	expect_true(warm$converged)
	expect_gt(cold$num_iter, 1L)
	expect_identical(warm$num_iter, 1L)
	expect_equal(warm$params, cold$params, tolerance = 1e-3)
	expect_lte(warm$neg_loglik, cold$neg_loglik + 1e-8)
})

test_that("Poisson GLMM: a warm start at the optimum is accepted after one iteration", {
	d <- paired_fixture()
	cold <- ns$fast_poisson_glmm_cpp(d$X, d$yp, d$g, 2L)
	warm <- ns$fast_poisson_glmm_cpp(d$X, d$yp, d$g, 2L, warm_start_params = c(cold$b, cold$log_sigma))
	expect_true(cold$converged)
	expect_true(warm$converged)
	expect_gt(cold$num_iter, 1L)
	expect_identical(warm$num_iter, 1L)
	expect_equal(c(warm$b, warm$log_sigma), c(cold$b, cold$log_sigma), tolerance = 1e-3)
})

test_that("ordinal CLMM: a warm start at the optimum is accepted after one iteration", {
	d <- paired_fixture()
	cold <- ns$fast_ordinal_clmm_cpp(d$Xo, d$yo, d$g, 4L, 1L)
	warm <- ns$fast_ordinal_clmm_cpp(d$Xo, d$yo, d$g, 4L, 1L, warm_start_params = cold$params)
	expect_true(cold$converged)
	expect_true(warm$converged)
	expect_gt(cold$num_iter, 1L)
	expect_identical(warm$num_iter, 1L)
	expect_equal(warm$params, cold$params, tolerance = 1e-8)
})

test_that("a nonstationary warm start still reaches the cold optimum (the screen still runs)", {
	d <- paired_fixture()
	cold <- ns$fast_logistic_glmm_cpp(d$X, d$yb, d$g, 2L)
	off <- cold$params
	off[length(off)] <- off[length(off)] + 1.5
	warm <- ns$fast_logistic_glmm_cpp(d$X, d$yb, d$g, 2L, warm_start_params = off)
	expect_true(warm$converged)
	expect_gt(warm$num_iter, 1L)
	expect_equal(warm$neg_loglik, cold$neg_loglik, tolerance = 1e-6)
	cold_c <- ns$fast_ordinal_clmm_cpp(d$Xo, d$yo, d$g, 4L, 1L)
	off_c <- cold_c$params
	off_c[length(off_c)] <- off_c[length(off_c)] - 2
	warm_c <- ns$fast_ordinal_clmm_cpp(d$Xo, d$yo, d$g, 4L, 1L, warm_start_params = off_c)
	expect_gt(warm_c$num_iter, 1L)
	expect_equal(warm_c$params, cold_c$params, tolerance = 1e-4)
})
