library(testthat)
library(EDI)

# v1.0.7-TODO-198: fast_probit_regression_cpp(optimization_alg = "lbfgs") gave
# neg_ll = NaN, converged = FALSE and slope 0.91 (glm: 0.676) when misfit
# observations sit in the far tails. The L-BFGS objective now takes the inverse
# Mills ratios (gradient) and the Fisher weight (Hessian) in log space, so they
# stay finite once 1 - Phi underflows. Also the probit extreme-tail test
# requested with v1.0.7-TODO-60.

probit_far_tail_data <- function() {
	x <- seq(-6, 6, length.out = 300)
	set.seed(2)
	y <- as.numeric(x + rnorm(300, sd = 0.4) > 0)
	y[c(5, 296)] <- c(1, 0)  # one misfit deep in each tail
	list(X = cbind(1, x), y = y, x = x)
}

test_that("L-BFGS probit with far-tail misfits matches glm and reports a finite, converged fit", {
	d <- probit_far_tail_data()
	g <- glm(d$y ~ d$x, family = binomial(link = "probit"))
	for (alg in c("lbfgs", "irls")) {
		r <- EDI:::fast_probit_regression_cpp(d$X, d$y, optimization_alg = alg)
		expect_true(is.finite(r$neg_ll), info = alg)
		expect_true(isTRUE(r$converged), info = alg)
		expect_equal(unname(r$b), unname(coef(g)), tolerance = 1e-4, info = alg)
		expect_equal(r$neg_ll, -as.numeric(logLik(g)), tolerance = 1e-6, info = alg)
	}
})

test_that("L-BFGS probit agrees with glm on ordinary data (the log-space change is a no-op there)", {
	set.seed(5); n <- 500
	X <- cbind(1, matrix(rnorm(n * 3), n))
	y <- as.numeric(X %*% c(0.2, 0.5, -0.3, 0.1) + rnorm(n) > 0)
	r <- EDI:::fast_probit_regression_cpp(X, y, optimization_alg = "lbfgs")
	expect_true(isTRUE(r$converged))
	expect_equal(unname(r$b), unname(coef(glm(y ~ X - 1, family = binomial("probit")))), tolerance = 1e-5)
})
