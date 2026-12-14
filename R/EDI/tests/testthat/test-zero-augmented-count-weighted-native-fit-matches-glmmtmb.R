# v1.1.0-TODO-321: the zero-augmented count bootstrap refits use EDI's native case-weighted kernels
# (fast_zero_augmented_poisson_cpp / fast_zinb_cpp / fast_hurdle_negbin_cpp with `weights =`), not glmmTMB.
# Golden checks: (1) integer weights equal row replication of the unweighted native fit (the objectives agree
# to ~1e-10; coefficients to the optimizers' stopping tolerance, ~2e-6 ZIP/hurdle, ~2e-5 ZINB); (2) the weighted
# native fit equals glmmTMB's weighted fit (same fixed-effect likelihood) with Dirichlet weights incl. zeros.

za_kernels_take_weights = function() {
	all(vapply(c("fast_zero_augmented_poisson_cpp", "fast_zinb_cpp", "fast_hurdle_negbin_cpp"),
		function(f) "weights" %in% names(formals(get(f, asNamespace("EDI")))), logical(1)))
}

za_fixture = function(seed, n = 150, nb = FALSE) {
	set.seed(seed)
	w = stats::rbinom(n, 1, 0.5)
	x = stats::rnorm(n)
	mu = exp(0.5 + 0.4 * w + 0.3 * x)
	ycount = if (nb) stats::rnbinom(n, size = 1.5, mu = mu) else stats::rpois(n, mu)
	zero = stats::rbinom(n, 1, stats::plogis(-0.7 + 0.5 * w - 0.3 * x))
	y = ifelse(zero == 1, 0, ycount)
	list(X = cbind(1, w, x), y = as.numeric(y), w = w, x = x, n = n)
}

dirichlet_weights_with_zeros = function(n, seed) {
	set.seed(seed)
	g = stats::rexp(n)
	g[sample.int(n, 8)] = 0
	g / sum(g) * n
}

test_that("ZIP / hurdle Poisson / ZINB / hurdle NB: integer weights equal row replication (native)", {
	skip_if_not(za_kernels_take_weights(), "native kernels without `weights` (RcppExports not regenerated yet)")
	d = za_fixture(1)
	iw = rep(c(0, 1, 2, 3), length.out = d$n)
	rep_idx = rep(seq_len(d$n), iw)
	for (hurdle in c(FALSE, TRUE)) {
		fw = EDI:::fast_zero_augmented_poisson_cpp(d$X, d$y, d$X, is_hurdle = hurdle, weights = iw, tol = 1e-12)
		fr = EDI:::fast_zero_augmented_poisson_cpp(d$X[rep_idx, ], d$y[rep_idx], d$X[rep_idx, ], is_hurdle = hurdle, tol = 1e-12)
		expect_true(fw$converged && fr$converged)
		expect_equal(fw$params, fr$params, tolerance = 2e-5, info = paste("hurdle =", hurdle))
		expect_equal(fw$neg_loglik, fr$neg_loglik, tolerance = 1e-8)
		expect_equal(fw$vcov, fr$vcov, tolerance = 1e-5)
	}
	dn = za_fixture(2, nb = TRUE)
	fw = EDI:::fast_zinb_cpp(dn$X, dn$X, dn$y, weights = iw, tol = 1e-10)
	fr = EDI:::fast_zinb_cpp(dn$X[rep_idx, ], dn$X[rep_idx, ], dn$y[rep_idx], tol = 1e-10)
	expect_true(fw$converged && fr$converged)
	expect_equal(fw$params, fr$params, tolerance = 1e-4)
	hw = EDI:::fast_hurdle_negbin_cpp(dn$X, dn$y, dn$X, weights = iw, tol = 1e-10)
	hr = EDI:::fast_hurdle_negbin_cpp(dn$X[rep_idx, ], dn$y[rep_idx], dn$X[rep_idx, ], tol = 1e-10)
	expect_true(hw$converged && hr$converged)
	expect_equal(hw$b, hr$b, tolerance = 2e-5)
	expect_equal(hw$theta_hat, hr$theta_hat, tolerance = 1e-4)
	expect_equal(hw$hurdle_b, hr$hurdle_b, tolerance = 2e-5)
})

test_that("weighted native fits equal glmmTMB's weighted fits (Dirichlet weights with zeros)", {
	skip_if_not(za_kernels_take_weights(), "native kernels without `weights` (RcppExports not regenerated yet)")
	skip_if_not_installed("glmmTMB")
	d = za_fixture(3)
	dn = za_fixture(4, nb = TRUE)
	wt = dirichlet_weights_with_zeros(d$n, 5)
	ctrl = glmmTMB::glmmTMBControl(parallel = 1L)
	tmb = function(dd, family) suppressWarnings(glmmTMB::glmmTMB(y ~ w + x, ziformula = ~ w + x, family = family,
		data = data.frame(y = dd$y, w = dd$w, x = dd$x), weights = wt, control = ctrl))
	cf = function(m) c(glmmTMB::fixef(m)$cond, glmmTMB::fixef(m)$zi)
	# ZIP
	ref = tmb(d, stats::poisson())
	nat = EDI:::fast_zero_augmented_poisson_cpp(d$X, d$y, d$X, is_hurdle = FALSE, weights = wt, tol = 1e-12)
	expect_equal(unname(nat$params), unname(cf(ref)), tolerance = 1e-4)
	# hurdle Poisson (glmmTMB's zi part is Pr(Y = 0), the same as EDI's)
	ref = tmb(d, glmmTMB::truncated_poisson())
	nat = EDI:::fast_zero_augmented_poisson_cpp(d$X, d$y, d$X, is_hurdle = TRUE, weights = wt, tol = 1e-12)
	expect_equal(unname(nat$params), unname(cf(ref)), tolerance = 1e-4)
	# ZINB
	ref = tmb(dn, glmmTMB::nbinom2())
	nat = EDI:::fast_zinb_cpp(dn$X, dn$X, dn$y, weights = wt, tol = 1e-10)
	expect_equal(unname(nat$params[1:6]), unname(cf(ref)), tolerance = 1e-4)
	expect_equal(exp(nat$params[7]), unname(glmmTMB::sigma(ref)), tolerance = 1e-3)
	# hurdle NB (EDI's hurdle part models Pr(Y > 0): the opposite sign of glmmTMB's zi part)
	ref = tmb(dn, glmmTMB::truncated_nbinom2())
	nat = EDI:::fast_hurdle_negbin_cpp(dn$X, dn$y, dn$X, weights = wt, tol = 1e-10)
	expect_equal(unname(nat$b), unname(glmmTMB::fixef(ref)$cond), tolerance = 1e-4)
	expect_equal(unname(-nat$hurdle_b), unname(glmmTMB::fixef(ref)$zi), tolerance = 1e-4)
	expect_equal(nat$theta_hat, unname(glmmTMB::sigma(ref)), tolerance = 1e-3)
})

test_that("unit weights reproduce the unweighted native fit exactly", {
	skip_if_not(za_kernels_take_weights(), "native kernels without `weights` (RcppExports not regenerated yet)")
	d = za_fixture(6)
	f0 = EDI:::fast_zero_augmented_poisson_cpp(d$X, d$y, d$X, is_hurdle = FALSE)
	f1 = EDI:::fast_zero_augmented_poisson_cpp(d$X, d$y, d$X, is_hurdle = FALSE, weights = rep(1, d$n))
	expect_identical(f0$params, f1$params)
	g0 = EDI:::fast_zinb_cpp(d$X, d$X, d$y)
	g1 = EDI:::fast_zinb_cpp(d$X, d$X, d$y, weights = rep(1, d$n))
	expect_identical(g0$params, g1$params)
	h0 = EDI:::fast_hurdle_negbin_cpp(d$X, d$y, d$X)
	h1 = EDI:::fast_hurdle_negbin_cpp(d$X, d$y, d$X, weights = rep(1, d$n))
	expect_identical(h0$b, h1$b)
})
