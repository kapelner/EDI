library(testthat)
library(EDI)

# v1.0.7-TODO-184: the standard error of a bootstrap-weighted Gehan fit describes the reweighted sample:
# integer cluster weights must give the fit of the sample with every drawn copy its own cluster. The kernel's
# own vcov squares the weights, which made the replicate standard errors about 1.4 times too large.

test_that("integer cluster weights equal replicated clusters, estimate and standard error", {
	for (seed in 1:4) {
		set.seed(seed)
		G = 40L
		cl = sample(1000L, G)[rep(seq_len(G), each = 2L)] # ids in no order
		X = cbind(treatment = rep(0:1, G), x = rnorm(2L * G))
		t0 = exp(0.4 * X[, "x"] + rep(rnorm(G, 0, 0.3), each = 2L) + 0.5 * log(rexp(2L * G)))
		cens = runif(2L * G, 0.5, 5)
		y = pmin(t0, cens)
		dead = as.numeric(t0 <= cens)
		w = rep(as.numeric(rmultinom(1L, G, rep(1, G))), each = 2L)
		i = rep(seq_along(cl), w)
		copy = as.integer(factor(paste(cl[i], sequence(w[w > 0]))))
		a = EDI:::edi_gehan_aft_fit(y, dead, X, weights = w, cluster = cl)
		b = EDI:::edi_gehan_aft_fit(y[i], dead[i], X[i, ], cluster = copy)
		expect_equal(a$beta_T, b$beta_T, tolerance = 1e-8)
		expect_equal(a$se_T, b$se_T, tolerance = 1e-8)
		expect_equal(EDI:::edi_gehan_aft_fit(y, dead, X, weights = 3 * w, cluster = cl)$se_T, a$se_T, tolerance = 1e-7)
		u = EDI:::edi_gehan_aft_fit(y, dead, X, cluster = cl)
		expect_equal(EDI:::edi_gehan_aft_fit(y, dead, X, weights = rep(1, 2L * G), cluster = cl)$se_T, u$se_T, tolerance = 1e-10)
	}
})
