# v1.1.0-TODO-321: the ZOIB Bayesian-bootstrap refit's interior beta part is EDI's native weighted beta
# regression (fast_beta_regression_weighted_cpp), which replaced the weighted betareg::betareg() call.
# Golden checks: integer weights equal row replication of the unweighted native fit, and the weighted
# fit (integer and Dirichlet weights with zeros) equals betareg with the same weights. Newton-Raphson, as the
# class uses: the default L-BFGS can stop about 2e-4 short of the MLE while reporting convergence.

zoib_beta_fixture = function(seed, n = 80L) {
	set.seed(seed)
	X = cbind(1, w = stats::rbinom(n, 1, 0.5), x1 = stats::rnorm(n))
	y = stats::rbeta(n, stats::plogis(drop(X %*% c(0.2, 0.4, 0.5))) * 8, (1 - stats::plogis(drop(X %*% c(0.2, 0.4, 0.5)))) * 8)
	list(X = X, y = y)
}

test_that("native weighted beta regression with integer weights equals row replication (1e-6)", {
	d = zoib_beta_fixture(1)
	wt = stats::rpois(nrow(d$X), 1.5)
	wt[1:3] = 0L
	fw = fast_beta_regression_weighted_cpp(d$X, d$y, weights = as.numeric(wt), optimization_alg = "newton_raphson")
	idx = rep(seq_len(nrow(d$X)), wt)
	fr = fast_beta_regression_cpp(d$X[idx, , drop = FALSE], d$y[idx], optimization_alg = "newton_raphson")
	expect_true(isTRUE(fw$converged))
	expect_equal(as.numeric(fw$coefficients), as.numeric(fr$coefficients), tolerance = 1e-6)
	expect_equal(fw$phi, fr$phi, tolerance = 1e-6)
})

test_that("native weighted beta regression equals betareg with the same weights (integer and Dirichlet, 1e-5)", {
	skip_if_not_installed("betareg")
	for (seed in 2:4) {
		d = zoib_beta_fixture(seed)
		n = nrow(d$X)
		for (wt in list(as.numeric(stats::rpois(n, 1.5)), { g = stats::rexp(n); g[sample.int(n, 5)] = 0; n * g / sum(g) })) {
			fw = fast_beta_regression_weighted_cpp(d$X, d$y, weights = wt, optimization_alg = "newton_raphson")
			df = data.frame(y = d$y, w = d$X[, 2], x1 = d$X[, 3])
			ref = suppressWarnings(betareg::betareg(y ~ w + x1, data = df, weights = wt))
			cf = stats::coef(ref)
			expect_equal(as.numeric(fw$coefficients), unname(cf[1:3]), tolerance = 1e-5, info = paste("seed", seed))
			expect_equal(fw$phi, unname(cf["(phi)"]), tolerance = 1e-4, info = paste("seed", seed))
		}
	}
})
