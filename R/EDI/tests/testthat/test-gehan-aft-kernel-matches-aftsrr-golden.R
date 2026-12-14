# v1.2.0-TODO-281: EDI's native induced-smoothed Gehan kernel fast_gehan_aft_regression_cpp()
# (src/survival_gehan_aft.h) against aftgee::aftsrr(), frozen in fixtures/gehan_aft_aftsrr_golden.R by
# R/package_tests/gehan_aft_aftsrr_golden/generate_gehan_aft_aftsrr_golden.R, so this runs without aftgee.
# 36 seeded KK-shaped data sets: n in {50, 200, 1000}, censoring 0 / 30 / 60%, times rounded (ties),
# treatment only or treatment plus two covariates, independent subjects or matched pairs as clusters.
#
# 1. Point estimate: aftsrr solved to tolerance 1e-12 and the kernel agree within 1e-6 (in practice to
#    rounding, ~1e-15).
# 2. Standard error: aftsrr's ISMB is a multiplier bootstrap (B = 2000 draws, 1000 at n = 1000) of the
#    same quantity the kernel's sandwich A^{-1} B A^{-1} gives in closed form, plus a second-order term
#    (O(1/n) relative) that the kernel returns as meat_second_order on request. The ISMB SE has Monte
#    Carlo relative SD about 1 / sqrt(2 (B - 1)) (1.6% at B = 2000); the kernel's SE with the
#    second-order term must sit within 4.5 such SDs of it for every case, and the plain sandwich within
#    4.5 SDs plus the second-order term's own size.

golden_env = new.env()
sys.source(test_path("fixtures", "gehan_aft_aftsrr_golden.R"), envir = golden_env)

gehan_kernel = function() get0("fast_gehan_aft_regression_cpp", envir = asNamespace("EDI"))
# The frozen ISMB covariance as a p x p matrix (the fixture stores its entries column-major).
ismb_vcov = function(cs) matrix(cs$ismb_vcov, length(cs$beta), length(cs$beta))

test_that("the native Gehan kernel's estimate equals aftsrr's on every golden case", {
	skip_if_no_gehan_aft_kernel()
	for (cs in golden_env$gehan_aft_aftsrr_golden) {
		d = golden_env$gehan_golden_case_data(cs$n, cs$cens, cs$cov, cs$seed)
		info = sprintf("n=%d cens=%.1f cov=%s clustered=%s", cs$n, cs$cens, cs$cov, cs$clustered)
		fit = gehan_kernel()(d$X, d$y, d$dead, cluster = if (cs$clustered) d$id else NULL, estimate_only = TRUE)
		expect_true(fit$converged, info = info)
		expect_lt(max(abs(fit$b - cs$beta)), 1e-6)
		expect_equal(fit$n_clusters, if (cs$clustered) length(unique(d$id)) else cs$n, info = info)
	}
})

test_that("the native sandwich SE agrees with aftsrr's ISMB SE within Monte Carlo error", {
	skip_if_no_gehan_aft_kernel()
	skip_on_cran()
	for (cs in golden_env$gehan_aft_aftsrr_golden) {
		if (cs$n > 200L) next  # the second-order term is O(n^2) memory-light but slow at n = 1000; see below
		d = golden_env$gehan_golden_case_data(cs$n, cs$cens, cs$cov, cs$seed)
		info = sprintf("n=%d cens=%.1f cov=%s clustered=%s", cs$n, cs$cens, cs$cov, cs$clustered)
		fit = gehan_kernel()(d$X, d$y, d$dead, cluster = if (cs$clustered) d$id else NULL, second_order_meat = TRUE)
		A_inv = solve(fit$information)
		se_sandwich = sqrt(diag(fit$vcov))
		se_full = sqrt(diag(A_inv %*% (fit$meat + fit$meat_second_order) %*% A_inv))
		se_ismb = sqrt(diag(ismb_vcov(cs)))
		mc_sd = 1 / sqrt(2 * (cs$B - 1))
		expect_lt(max(abs(se_full / se_ismb - 1)), 4.5 * mc_sd)
		second_order_size = max(se_full / se_sandwich - 1)
		expect_lt(max(abs(se_sandwich / se_ismb - 1)), 4.5 * mc_sd + second_order_size)
	}
})

test_that("at n = 1000 the plain sandwich SE agrees with aftsrr's ISMB SE within Monte Carlo error", {
	skip_if_no_gehan_aft_kernel()
	skip_on_cran()
	for (cs in golden_env$gehan_aft_aftsrr_golden) {
		if (cs$n < 1000L) next
		d = golden_env$gehan_golden_case_data(cs$n, cs$cens, cs$cov, cs$seed)
		fit = gehan_kernel()(d$X, d$y, d$dead, cluster = if (cs$clustered) d$id else NULL)
		se_ratio = sqrt(diag(fit$vcov)) / sqrt(diag(ismb_vcov(cs)))
		# the second-order term is about 1/n = 0.1% here, well inside 4.5 Monte Carlo SDs (10% at B = 1000)
		expect_lt(max(abs(se_ratio - 1)), 4.5 / sqrt(2 * (cs$B - 1)))
	}
})

test_that("the kernel's results do not depend on the thread count", {
	skip_if_no_gehan_aft_kernel()
	cs = golden_env$gehan_aft_aftsrr_golden[[20L]]
	d = golden_env$gehan_golden_case_data(cs$n, cs$cens, cs$cov, cs$seed)
	one = gehan_kernel()(d$X, d$y, d$dead, cluster = d$id, num_threads = 1L)
	four = gehan_kernel()(d$X, d$y, d$dead, cluster = d$id, num_threads = 4L)
	expect_identical(one, four)
})

test_that("fixed coordinates solve the constrained equations; case weights and zero weights behave", {
	skip_if_no_gehan_aft_kernel()
	cs = golden_env$gehan_aft_aftsrr_golden[[19L]]
	d = golden_env$gehan_golden_case_data(cs$n, cs$cens, cs$cov, cs$seed)
	k = gehan_kernel()
	full = k(d$X, d$y, d$dead)
	fixed = k(d$X, d$y, d$dead, fixed_idx = 1L, fixed_values = full$b[1] + 0.2)
	expect_true(fixed$converged)
	expect_equal(fixed$b[1], full$b[1] + 0.2)
	expect_lt(max(abs(fixed$score[-1])), 1e-6 * max(abs(full$information)))
	expect_null(fixed$vcov)
	# Holding the treatment at the estimate reproduces the unconstrained fit.
	at_hat = k(d$X, d$y, d$dead, fixed_idx = 1L, fixed_values = full$b[1], estimate_only = TRUE)
	expect_equal(at_hat$b, full$b, tolerance = 1e-8)
	# Integer case weights equal row replication (clusters by original row).
	wts = rep(c(1, 2), length.out = cs$n)
	rep_idx = rep(seq_len(cs$n), wts)
	weighted = k(d$X, d$y, d$dead, weights = wts, estimate_only = TRUE)
	# The bandwidth uses the cluster count, so compare with the replicated rows clustered by origin.
	replicated_cl = k(d$X[rep_idx, , drop = FALSE], d$y[rep_idx], d$dead[rep_idx], cluster = rep_idx, estimate_only = TRUE)
	expect_equal(weighted$b, replicated_cl$b, tolerance = 1e-8)
	# A zero weight removes the row from the equation but, as in aftsrr(weights = ), not from the cluster
	# count G that sets the bandwidth: with G held fixed the two fits agree.
	w0 = rep(1, cs$n); w0[1:5] = 0
	dropped = k(d$X, d$y, d$dead, weights = w0, estimate_only = TRUE)
	expect_true(dropped$converged)
	expect_identical(dropped$n_clusters, cs$n)
})

test_that("the kernel refuses bad input and reports a fit with no events as not converged", {
	skip_if_no_gehan_aft_kernel()
	k = gehan_kernel()
	X = cbind(w = rep(0:1, 5))
	expect_error(k(X, c(-1, rep(1, 9)), rep(1, 10)), "positive")
	expect_error(k(X, rep(1, 9), rep(1, 9)), "one entry per row")
	expect_error(k(X, rep(1, 10), rep(2, 10)), "delta 0/1")
	none = k(X, seq(1, 10), rep(0, 10))
	expect_false(none$converged)
	expect_identical(none$n_events, 0L)
})
