library(testthat)
library(EDI)

# v1.1.0-TODO-320 (DECISION-v1.1.0-TODO-320 (a)): fast_adjacent_category_logit_cpp / _with_var_cpp,
# fast_stereotype_logit_cpp / _with_var_cpp and their score / Hessian exports take optional row weights. The
# weighted log-likelihood is sum_i w_i l_i with the score and information weighted the same way, so integer
# weights equal replicating rows, zero-weight rows equal dropping them, and weights = NULL is the unweighted fit.
# References: row replication, VGAM::vglm(acat(parallel = TRUE), weights =) for the adjacent-category kernel,
# and a hand-written weighted stereotype log-likelihood differentiated by numDeriv.

K <- function(nm) get(nm, envir = asNamespace("EDI"))

# Skip on the compiled routine, not the R wrapper: a regenerated RcppExports.R can carry `weights` before
# EDI.so is rebuilt, and the old routine then rejects the extra argument.
skip_unless_weights_compiled <- function(fn_name, call) {
	ok <- tryCatch({ call(); TRUE }, error = function(e) {
		if (grepl("Incorrect number of arguments|unused argument", conditionMessage(e))) FALSE else TRUE
	})
	if (!ok) skip(paste0(fn_name, ": the installed EDI.so has no weights argument yet (rebuild needed)"))
}

set.seed(320)
n <- 80L
X <- cbind(x1 = rbinom(n, 1, 0.5), x2 = rnorm(n))
lat <- 0.7 * X[, 1] + 0.4 * X[, 2] + rlogis(n)
y <- as.integer(cut(lat, c(-Inf, -0.6, 0.4, 1.4, Inf)))
Kc <- max(y)
w_int <- sample(0:3, n, replace = TRUE)
w_int[match(seq_len(Kc), y)] <- 1L          # every category keeps a positive-weight row
rep_idx <- rep(seq_len(n), w_int)
w_cont <- rexp(n)

test_that("adjacent-category kernel: integer weights equal row replication, zero weights equal dropping rows", {
	f <- K("fast_adjacent_category_logit_cpp")
	skip_unless_weights_compiled("fast_adjacent_category_logit_cpp", function() f(X, y, weights = rep(1, n)))
	fw <- f(X, y, weights = as.numeric(w_int), tol = 1e-12, maxit = 1000L)
	fr <- f(X[rep_idx, , drop = FALSE], y[rep_idx], tol = 1e-12, maxit = 1000L)
	expect_true(fw$converged)
	expect_equal(fw$params, fr$params, tolerance = 1e-8)
	expect_equal(fw$neg_loglik, fr$neg_loglik, tolerance = 1e-8)

	w01 <- as.numeric(w_int > 0)
	fz <- f(X, y, weights = w01, tol = 1e-12, maxit = 1000L)
	fd <- f(X[w01 > 0, , drop = FALSE], y[w01 > 0], tol = 1e-12, maxit = 1000L)
	expect_equal(fz$params, fd$params, tolerance = 1e-8)

	fv <- K("fast_adjacent_category_logit_with_var_cpp")(X, y, weights = as.numeric(w_int), tol = 1e-12, maxit = 1000L)
	fvr <- K("fast_adjacent_category_logit_with_var_cpp")(X[rep_idx, , drop = FALSE], y[rep_idx], tol = 1e-12, maxit = 1000L)
	expect_equal(unname(fv$fisher_information), unname(fvr$fisher_information), tolerance = 1e-8)
	expect_equal(fv$ssq_b_j, fvr$ssq_b_j, tolerance = 1e-8)

	pp <- fw$params + 0.05
	expect_equal(as.numeric(K("get_adjacent_category_logit_score_cpp")(X, y, pp, weights = as.numeric(w_int))),
		as.numeric(K("get_adjacent_category_logit_score_cpp")(X[rep_idx, , drop = FALSE], y[rep_idx], pp)), tolerance = 1e-10)
	expect_equal(unname(K("get_adjacent_category_logit_hessian_cpp")(X, y, pp, weights = as.numeric(w_int))),
		unname(K("get_adjacent_category_logit_hessian_cpp")(X[rep_idx, , drop = FALSE], y[rep_idx], pp)), tolerance = 1e-10)
})

test_that("adjacent-category kernel: a category seen only on zero-weight rows drops out, as when those rows are dropped", {
	f <- K("fast_adjacent_category_logit_cpp")
	skip_unless_weights_compiled("fast_adjacent_category_logit_cpp", function() f(X, y, weights = rep(1, n)))
	w0 <- rep(1, n); w0[y == Kc] <- 0
	fz <- f(X, y, weights = w0)
	fd <- f(X[w0 > 0, , drop = FALSE], y[w0 > 0])
	expect_length(fz$alpha, Kc - 2L)
	expect_equal(fz$params, fd$params, tolerance = 1e-6)
})

test_that("adjacent-category kernel: weights = NULL and all-one weights give the same fit", {
	f <- K("fast_adjacent_category_logit_cpp")
	skip_unless_weights_compiled("fast_adjacent_category_logit_cpp", function() f(X, y, weights = rep(1, n)))
	expect_identical(f(X, y)$params, f(X, y, weights = rep(1, n))$params)
	fv <- K("fast_adjacent_category_logit_with_var_cpp")
	expect_identical(fv(X, y)$vcov, fv(X, y, weights = rep(1, n))$vcov)
})

test_that("adjacent-category kernel: weights are validated", {
	f <- K("fast_adjacent_category_logit_cpp")
	skip_unless_weights_compiled("fast_adjacent_category_logit_cpp", function() f(X, y, weights = rep(1, n)))
	expect_error(f(X, y, weights = rep(1, n - 1L)), "one entry per row")
	expect_error(f(X, y, weights = c(-1, rep(1, n - 1L))), "nonnegative")
	expect_error(f(X, y, weights = rep(0, n)), "positive")
})

test_that("adjacent-category kernel: continuous weights equal VGAM::vglm(acat(parallel = TRUE), weights =)", {
	skip_if_not_installed("VGAM")
	f <- K("fast_adjacent_category_logit_cpp")
	skip_unless_weights_compiled("fast_adjacent_category_logit_cpp", function() f(X, y, weights = rep(1, n)))
	dat <- data.frame(y = y, x1 = X[, 1], x2 = X[, 2], w = w_cont)
	v <- suppressWarnings(suppressMessages(VGAM::vglm(y ~ x1 + x2, family = VGAM::acat(parallel = TRUE, reverse = FALSE),
		weights = w, data = dat, control = VGAM::vglm.control(epsilon = 1e-12, maxit = 100))))
	cv <- unname(VGAM::coef(v))
	# Both solvers run to a tight tolerance: at the kernel's default tol the L-BFGS stop is ~1e-4 short.
	r <- f(X, y, weights = w_cont, tol = 1e-12, maxit = 1000L)
	expect_true(r$converged)
	# vglm's intercepts are -alpha (see test-adjacent-category-logit-kernel-vglm-acat-reference-...R).
	expect_equal(r$alpha, -cv[1:(Kc - 1)], tolerance = 1e-6)
	expect_equal(r$b, cv[-(1:(Kc - 1))], tolerance = 1e-6)
	expect_equal(r$neg_loglik, -as.numeric(VGAM::logLik(v)), tolerance = 1e-8)
})

# Weighted stereotype log-likelihood: logit_1 = 0, logit_k = alpha_{k-1} + phi_k x'b (k >= 2), phi_1 = 0, phi_K = 1,
# interior phi_k = sum_{r <= k-2} exp(gamma_r) / (1 + sum_r exp(gamma_r)).
stereo_ll <- function(p, X, y, w) {
	Kc <- max(y); na <- Kc - 1L; pc <- ncol(X); g <- if (Kc > 2L) p[na + pc + seq_len(Kc - 2L)] else numeric()
	eg <- exp(g); phi <- c(0, if (Kc > 2L) cumsum(eg) / (1 + sum(eg)), 1)
	eta <- as.numeric(X %*% p[na + seq_len(pc)])
	L <- cbind(0, sweep(outer(eta, phi[-1]), 2, p[seq_len(na)], "+"))
	m <- apply(L, 1, max)
	sum(w * (L[cbind(seq_along(y), y)] - m - log(rowSums(exp(L - m)))))
}

test_that("stereotype kernel: integer weights equal row replication, zero weights equal dropping rows", {
	f <- K("fast_stereotype_logit_cpp")
	skip_unless_weights_compiled("fast_stereotype_logit_cpp", function() f(X, y, weights = rep(1, n)))
	fw <- f(X, y, weights = as.numeric(w_int), estimate_only = FALSE)
	fr <- f(X[rep_idx, , drop = FALSE], y[rep_idx], estimate_only = FALSE)
	expect_equal(fw$params, fr$params, tolerance = 1e-8)
	expect_equal(fw$neg_loglik, fr$neg_loglik, tolerance = 1e-8)
	expect_equal(unname(fw$fisher_information), unname(fr$fisher_information), tolerance = 1e-7)

	w01 <- as.numeric(w_int > 0)
	fz <- f(X, y, weights = w01)
	fd <- f(X[w01 > 0, , drop = FALSE], y[w01 > 0])
	expect_equal(fz$params, fd$params, tolerance = 1e-8)

	fv <- K("fast_stereotype_logit_with_var_cpp")(X, y, weights = as.numeric(w_int))
	fvr <- K("fast_stereotype_logit_with_var_cpp")(X[rep_idx, , drop = FALSE], y[rep_idx])
	expect_equal(fv$ssq_b_j, fvr$ssq_b_j, tolerance = 1e-7)
})

test_that("stereotype kernel: weights = NULL and all-one weights give the same fit", {
	f <- K("fast_stereotype_logit_cpp")
	skip_unless_weights_compiled("fast_stereotype_logit_cpp", function() f(X, y, weights = rep(1, n)))
	expect_identical(f(X, y)$params, f(X, y, weights = rep(1, n))$params)
	expect_identical(f(X, y, estimate_only = FALSE)$fisher_information,
		f(X, y, estimate_only = FALSE, weights = rep(1, n))$fisher_information)
})

test_that("stereotype kernel: weighted score and Hessian equal numDeriv derivatives of the weighted log-likelihood", {
	skip_if_not_installed("numDeriv")
	f <- K("fast_stereotype_logit_cpp")
	skip_unless_weights_compiled("fast_stereotype_logit_cpp", function() f(X, y, weights = rep(1, n)))
	r <- f(X, y, weights = w_cont, tol = 1e-12, maxit = 500L)
	expect_true(r$converged)
	expect_equal(-r$neg_loglik, stereo_ll(r$params, X, y, w_cont), tolerance = 1e-8)
	pp <- r$params + c(0.05, -0.04, 0.03, 0.02, -0.03, 0.04, -0.02)[seq_along(r$params)]
	sc <- as.numeric(K("get_stereotype_logit_score_cpp")(X, as.numeric(y), pp, weights = w_cont))
	expect_equal(sc, numDeriv::grad(function(p) stereo_ll(p, X, y, w_cont), pp), tolerance = 1e-6)
	H <- K("get_stereotype_logit_hessian_cpp")(X, as.numeric(y), pp, weights = w_cont)
	expect_equal(unname(H), unname(numDeriv::hessian(function(p) stereo_ll(p, X, y, w_cont), pp)), tolerance = 1e-5)
	# at the weighted fit the weighted score is ~0
	expect_lt(max(abs(K("get_stereotype_logit_score_cpp")(X, as.numeric(y), r$params, weights = w_cont))), 1e-4)
})
