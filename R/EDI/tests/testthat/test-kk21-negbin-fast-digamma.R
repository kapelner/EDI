library(testthat)
library(EDI)

kk21_negbin_weight_reference <- function(predictors, y) {
	dat <- data.frame(y = y, predictors)
	fit <- MASS::glm.nb(y ~ ., data = dat, control = glm.control(maxit = 100))
	theta <- MASS::theta.ml(y, fitted(fit), limit = 100)
	expect_true(theta > 0.01 && theta < 1000)
	expect_equal(fit$theta, as.numeric(theta), tolerance = 1e-5)
	unname(abs(coef(summary(fit))[2L, "z value"]))
}

test_that("KK21 count weights use the interior negative-binomial dispersion optimum", {
	set.seed(78)
	n <- 240L
	X <- cbind(x1 = rnorm(n), x2 = runif(n, -1, 1))
	w <- rep(0:1, n / 2L)
	mu <- exp(0.4 + 0.5 * X[, 1L] - 0.25 * X[, 2L] + 0.15 * w)
	y <- as.numeric(rnbinom(n, size = 0.8, mu = mu))

	one <- vapply(seq_len(ncol(X)), function(j)
		kk21_negbin_weight_reference(X[, j, drop = FALSE], y), numeric(1))
	expect_equal(as.numeric(EDI:::kk21_negbin_weights_cpp(X, y)), one, tolerance = 1e-5)

	first_step <- vapply(seq_len(ncol(X)), function(j)
		kk21_negbin_weight_reference(cbind(X[, j, drop = FALSE], w = w), y), numeric(1))
	first <- which.max(first_step)
	second <- setdiff(seq_len(ncol(X)), first)
	stepwise <- first_step
	stepwise[second] <- kk21_negbin_weight_reference(cbind(X[, c(second, first)], w = w), y)
	expect_equal(as.numeric(EDI:::kk21_stepwise_negbin_weights_cpp(X, y, w)), stepwise, tolerance = 1e-5)
})

test_that("KK21 negative-binomial weights preserve edge and stepwise invariants", {
	expect_identical(
		as.numeric(EDI:::kk21_negbin_weights_cpp(matrix(1:4, 2L), c(0, 1))),
		rep(.Machine$double.eps, 2L)
	)

	set.seed(781)
	X <- matrix(rnorm(120L), 40L, 3L)
	y <- as.numeric(rnbinom(40L, size = 2, mu = exp(0.2 + 0.3 * X[, 1L])))
	weights <- EDI:::kk21_stepwise_negbin_weights_cpp(X, y, rep(1, 40L))
	expect_length(weights, ncol(X))
	expect_true(all(is.finite(weights)))
	expect_true(all(weights >= 0))
})
