library(testthat)
library(EDI)

# fast_robust_regression_cpp(method = "MM") is the MM-estimator MASS::rlm(method = "MM") computes: a fast-S
# S-estimate (bisquare rho, k0 = 1.548, breakdown 0.5) supplies the start and the scale, held fixed in the
# bisquare IRLS at c = 4.685. It used to start bisquare IRLS from least squares with the scale fixed at the
# OLS residuals' MAD, which is not high-breakdown: bad leverage points broke it. Checked here: agreement
# with rlm MM (up to the randomness of lqs's elemental search), high breakdown under leverage contamination,
# reproducibility (no use of R's RNG, no thread-count dependence), the same SE formula as summary.rlm at
# the S scale, warm starts not changing the estimate, and "M" (Huber, MAD re-estimated) unchanged.

skip_if_not_installed("MASS")
fast1 <- get("fast_robust_regression_cpp", envir = asNamespace("EDI"))
K <- get("compute_robust_rand_bootstrap_parallel_cpp", envir = asNamespace("EDI"))

make_fixture <- function(kind, n = 200L, frac = 0.25, seed = 11L) {
	set.seed(seed)
	X <- cbind(1, rnorm(n), rnorm(n)); beta <- c(1, 2, -1)
	y <- drop(X %*% beta + rnorm(n))
	idx <- seq_len(floor(frac * n))
	if (kind == "vertical") y[idx] <- y[idx] + 20
	if (kind == "leverage") { X[idx, 2] <- rnorm(length(idx), 8, 0.5); y[idx] <- rnorm(length(idx), -15, 0.5) }
	list(X = X, y = y, beta = beta)
}

# The former estimator: bisquare IRLS from least squares, scale fixed at the OLS residuals' MAD.
old_fixed_mad_mm <- function(X, y, it = 500L) {
	b <- qr.solve(X, y); s0 <- median(abs(y - X %*% b)) / 0.6745
	for (k in seq_len(it)) {
		u <- abs(as.numeric(y - X %*% b)) / s0; wt <- ifelse(u <= 4.685, (1 - (u / 4.685)^2)^2, 0)
		b <- solve(crossprod(X, X * wt), crossprod(X, y * wt))
	}
	as.numeric(b)
}

test_that("MM agrees with MASS::rlm(method = 'MM') on clean, vertical-outlier and leverage fixtures", {
	for (kind in c("clean", "vertical", "leverage")) {
		d <- make_fixture(kind)
		k <- fast1(d$X, d$y, method = "MM", tol = 1e-10, maxit = 200L)
		ref <- MASS::rlm(d$X, d$y, method = "MM", maxit = 200, acc = 1e-10)
		expect_true(isTRUE(k$converged), info = kind)
		expect_equal(as.numeric(k$coefficients), unname(coef(ref)), tolerance = 1e-4, info = kind)
		# The returned scale is the S scale (rlm's $s), not a MAD.
		expect_equal(k$scale, ref$s, tolerance = 1e-4, info = kind)
	}
})

test_that("MM keeps its breakdown point under 30% bad leverage points; the old fixed-MAD path and M break", {
	d <- make_fixture("leverage", frac = 0.30, seed = 7L)
	k <- as.numeric(fast1(d$X, d$y, method = "MM")$coefficients)
	expect_lt(max(abs(k - d$beta)), 0.3)
	expect_equal(k, unname(coef(MASS::rlm(d$X, d$y, method = "MM", maxit = 100))), tolerance = 1e-4)
	old <- old_fixed_mad_mm(d$X, d$y)
	expect_gt(abs(old[2] - d$beta[2]), 3)            # slope pulled from 2 to about -2
	expect_gt(abs(k[2] - old[2]), 3)
	m <- as.numeric(fast1(d$X, d$y, method = "M")$coefficients)
	expect_gt(abs(m[2] - d$beta[2]), 3)              # Huber M has no protection against leverage
})

test_that("MM is reproducible: repeated calls identical, R's RNG neither used nor changed", {
	set.seed(3)
	X <- cbind(1, rbinom(150, 1, 0.5), matrix(rnorm(600), 150)); y <- drop(X %*% rnorm(6) + rt(150, 2))
	seed_before <- .Random.seed
	a <- fast1(X, y, method = "MM")
	expect_identical(.Random.seed, seed_before)
	set.seed(999)
	expect_identical(fast1(X, y, method = "MM"), a)
	# A warm start is one more candidate in the same full S search, so it does not change the estimate.
	expect_equal(as.numeric(fast1(X, y, method = "MM", warm_start_beta = a$coefficients)$coefficients),
		as.numeric(a$coefficients), tolerance = 1e-8)
	expect_equal(as.numeric(fast1(X, y, method = "MM", warm_start_beta = qr.solve(X, y))$coefficients),
		as.numeric(a$coefficients), tolerance = 1e-8)
})

test_that("the rand-bootstrap kernel's MM draws are per-draw MM fits and do not depend on thread count", {
	set.seed(1); n <- 80L; B <- 12L
	y0 <- rnorm(n, sd = 2); Xc <- cbind(a = rnorm(n), b = rnorm(n)); Xc[1:16, 1] <- 6; y0[1:16] <- -15
	i_mat <- replicate(B, sample.int(n, n, TRUE)); storage.mode(i_mat) <- "integer"
	w_mat <- replicate(B, sample(rep(0:1, length.out = n))); storage.mode(w_mat) <- "integer"
	k1 <- K(y0, Xc, i_mat, w_mat, 0.5, "MM", NULL, 1L)
	expect_identical(K(y0, Xc, i_mat, w_mat, 0.5, "MM", NULL, 2L), k1)
	per_draw <- vapply(seq_len(B), function(b) {
		i <- i_mat[, b]; w <- w_mat[, b]
		unname(fast1(cbind(1, w, Xc[i, ]), y0[i] + 0.5 * w, method = "MM", estimate_only = TRUE)$coefficients[2])
	}, numeric(1))
	expect_equal(k1, per_draw, tolerance = 1e-12)
})

test_that("MM standard error is summary.rlm's formula at the S scale", {
	for (s in 1:3) {
		set.seed(s); n <- 120L
		X <- cbind(1, rnorm(n), rnorm(n)); y <- drop(X %*% c(1, 2, 3) + rt(n, 3)); y[1:15] <- y[1:15] + 25
		ref <- MASS::rlm(X, y, method = "MM", maxit = 200, acc = 1e-12)
		k <- fast1(X, y, method = "MM", j = 2L, tol = 1e-12, maxit = 200L)
		expect_equal(sqrt(k$ssq_b_j), summary(ref)$coefficients[2, "Std. Error"], tolerance = 1e-4, info = s)
	}
})

test_that("M is unchanged: Huber IRLS with the MAD re-estimated every iteration", {
	d <- make_fixture("vertical", n = 100L, seed = 5L)
	b <- qr.solve(d$X, d$y)
	for (k in 1:1000) {
		r <- as.numeric(d$y - d$X %*% b); sc <- median(abs(r)) / 0.6745; u <- abs(r) / sc
		wt <- ifelse(u <= 1.345, 1, 1.345 / u); b <- solve(crossprod(d$X, d$X * wt), crossprod(d$X, d$y * wt))
	}
	kM <- fast1(d$X, d$y, method = "M", tol = 1e-12, maxit = 1000L)
	expect_equal(as.numeric(kM$coefficients), as.numeric(b), tolerance = 1e-7)
	expect_equal(kM$scale, median(abs(as.numeric(d$y - d$X %*% b))) / 0.6745, tolerance = 1e-7)
})
