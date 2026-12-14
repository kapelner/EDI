# v1.1.0-TODO-321: fast_hurdle_poisson_glmm_cpp() takes case weights (row_weights) so the KK hurdle-Poisson IVWC
# Bayesian-bootstrap refit of the matched pairs is native (it used to be glmmTMB). Each pair's integrated
# (marginal) log-likelihood is multiplied by the mean weight of its positive-weight rows, so integer pair
# weights must equal replicating whole pairs in the unweighted kernel.

hp_pairs_fixture = function(G = 40L, seed = 11L) {
	set.seed(seed)
	g = rep(seq_len(G), each = 2L)
	n = 2L * G
	w = rep(c(0, 1), G)
	x = stats::rnorm(n)
	b = stats::rnorm(G, 0, 0.5)[g]
	y = stats::rpois(n, exp(0.3 + 0.5 * w + 0.3 * x + b))
	y[stats::rbinom(n, 1, 0.3) == 1] = 0
	list(X = cbind(1, w, x), y = y, g = g, G = G)
}

test_that("unit row weights reproduce the unweighted fit", {
	d = hp_pairs_fixture()
	f0 = fast_hurdle_poisson_glmm_cpp(d$X, d$y, d$g, 1L)
	f1 = fast_hurdle_poisson_glmm_cpp(d$X, d$y, d$g, 1L, row_weights = rep(1, nrow(d$X)))
	expect_true(f0$converged && f1$converged)
	expect_equal(f1$params, f0$params, tolerance = 1e-12)
})

test_that("integer pair weights (with zeros) equal replicating whole pairs", {
	d = hp_pairs_fixture()
	set.seed(3)
	k = sample(0:3, d$G, replace = TRUE)
	fw = fast_hurdle_poisson_glmm_cpp(d$X, d$y, d$g, 1L, row_weights = k[d$g], eps_g = 1e-10, maxit = 1000L)
	idx = unlist(lapply(seq_len(d$G), function(gg) rep(list(which(d$g == gg)), k[gg])), recursive = FALSE)
	Xr = do.call(rbind, lapply(idx, function(i) d$X[i, , drop = FALSE]))
	yr = unlist(lapply(idx, function(i) d$y[i]))
	gr = unlist(lapply(seq_along(idx), function(j) rep(j, length(idx[[j]]))))
	fr = fast_hurdle_poisson_glmm_cpp(Xr, yr, gr, 1L, eps_g = 1e-10, maxit = 1000L)
	expect_true(fw$converged && fr$converged)
	# Same likelihood, optimized from different starts to a 1e-10 gradient tolerance.
	expect_equal(fw$params, fr$params, tolerance = 1e-6)
	expect_equal(fw$ssq_b_T, fr$ssq_b_T, tolerance = 1e-5)
})

test_that("Dirichlet pair weights with zeros: finite fit; zero-weight pairs do not matter", {
	d = hp_pairs_fixture(seed = 12L)
	set.seed(5)
	dw = stats::rexp(d$G)
	dw[c(2L, 9L, 17L)] = 0
	f = fast_hurdle_poisson_glmm_cpp(d$X, d$y, d$g, 1L, row_weights = dw[d$g], eps_g = 1e-10, maxit = 1000L)
	keep = dw[d$g] > 0
	f_drop = fast_hurdle_poisson_glmm_cpp(d$X[keep, ], d$y[keep], d$g[keep], 1L, row_weights = dw[d$g][keep], eps_g = 1e-10, maxit = 1000L)
	expect_true(f$converged)
	expect_equal(f$params, f_drop$params, tolerance = 1e-6)
	expect_error(fast_hurdle_poisson_glmm_cpp(d$X, d$y, d$g, 1L, row_weights = rep(1, 3)), "row_weights")
})
