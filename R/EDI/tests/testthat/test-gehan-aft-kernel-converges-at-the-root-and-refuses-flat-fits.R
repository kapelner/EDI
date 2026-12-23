# v1.1.0-TODO-342: when the Gehan rank-regression kernel fast_gehan_aft_regression_cpp()
# (src/survival_gehan_aft.h) reports convergence near and at the minimum.
#
# At the root there is no Newton step to take, and just beside it the decrease a step predicts can be below the
# objective's rounding error, so the line search rejects good steps. Both used to end at the iteration cap as
# "not converged" (NA refit p-values). They are certified from the gradient and the Hessian instead, and only when the
# Hessian determines the minimum: a flat fit has a zero gradient too, and must still be refused.

gehan_root_kernel = function() get0("fast_gehan_aft_regression_cpp", envir = asNamespace("EDI"))

gehan_root_case = function(n, seed, ties){
	set.seed(seed, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
	m = floor(0.35 * n)
	id = c(rep(seq_len(m), each = 2L), m + seq_len(n - 2L * m))
	w = rbinom(n, 1L, 0.5)
	w[2L * seq_len(m)] = 1 - w[2L * seq_len(m) - 1L]
	t = exp(0.5 * w + rnorm(n))
	if (ties) t = ceiling(t * 3) / 3
	cens = runif(n) < 0.3
	list(X = cbind(w = as.numeric(w)), y = ifelse(cens, t * runif(n, 0.2, 1), t), dead = as.numeric(!cens), cluster = id)
}

test_that("a treatment-only fit restarted at its own root converges there", {
	skip_if_no_gehan_aft_kernel()
	k = gehan_root_kernel()
	for (n in c(50L, 200L)) for (seed in seq_len(if (n == 50L) 300L else 100L)) {
		args = gehan_root_case(n, seed, ties = seed %% 2L == 0L)
		cold = do.call(k, args)
		restart = do.call(k, c(args, list(warm_start = cold$b)))
		if (!restart$converged || max(abs(restart$b - cold$b)) > 1e-12 || is.null(restart$vcov))
			fail(sprintf("n = %d seed = %d: converged %s, moved %g", n, seed, restart$converged, max(abs(restart$b - cold$b))))
	}
	succeed()
})

test_that("a start whose gradient is exactly zero is converged when the Hessian determines the minimum", {
	skip_if_no_gehan_aft_kernel()
	# two treated times symmetric around two equal control times: the score at 0 is exactly zero by symmetry
	fit = gehan_root_kernel()(cbind(w = c(0, 1, 1, 0)), exp(c(0, -0.5, 0.5, 0)), rep(1, 4), warm_start = 0)
	expect_identical(fit$score, 0)
	expect_gt(fit$information[1, 1], 0.1)
	expect_true(fit$converged)
	expect_identical(fit$b, 0)
	expect_false(is.null(fit$vcov))
})

test_that("a tied n = 1000 fit whose line search stalled at the rounding level converges", {
	skip_if_no_gehan_aft_kernel()
	args = gehan_root_case(1000L, 1L, ties = TRUE)
	fit = do.call(gehan_root_kernel(), args)
	expect_true(fit$converged)
	expect_lt(fit$num_iter, 20L)
	expect_equal(fit$b, 0.33393021028836, tolerance = 1e-12)
	expect_lt(abs(fit$score), 1e-6)
	# the point the line search used to stall at, 8e-8 away
	near = do.call(gehan_root_kernel(), c(args, list(warm_start = 0.333930131971239)))
	expect_true(near$converged)
	expect_equal(near$b, fit$b, tolerance = 1e-12)
})

test_that("a zero gradient with a flat or singular Hessian is not reported as converged", {
	skip_if_no_gehan_aft_kernel()
	k = gehan_root_kernel()
	# The same symmetric data with a wide gap: the score at 0 is again exactly zero, but
	# every comparison is saturated, so a whole interval of coefficients fits equally well. The information is
	# positive but negligible at a log gap of 6 (3e-31), and exactly zero at a gap of 50.
	for (gap in c(6, 50)) {
		flat = k(cbind(w = c(0, 1, 1, 0)), exp(c(0, -gap, gap, 0)), rep(1, 4), warm_start = 0)
		expect_identical(flat$score, 0)
		expect_false(flat$converged)
		expect_null(flat$vcov)
	}
	# no contrast at all: one arm only
	one_arm = k(cbind(w = rep(1, 10)), exp(seq(-1, 1, length.out = 10)), rep(1, 10))
	expect_false(one_arm$converged)
	# a nonzero gradient without usable curvature
	set.seed(1, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
	saturated = k(cbind(w = rep(c(0, 1), 20L)), exp(1.5 * sample(40L)), rep(1, 40), warm_start = 0)
	expect_false(saturated$converged)
})
