library(testthat)
library(EDI)

# The generic companion covers continuous and incidence weighting. The
# dispatcher companion covers count, including both speed settings.
# The private compute_weights_KK21stepwise_ordinal (a dead MASS::polr fallback,
# unreachable from compute_weights()) was deleted with its tests; ordinal
# stepwise weights go through the native kernels in compute_weights().

test_that("compute_weights_KK21stepwise_proportion no longer crashes with more than one covariate (bug fixed)", {
	set.seed(15)
	n <- 60L
	X <- cbind(x1 = rnorm(n), x2 = rnorm(n))
	w <- rep(0:1, n / 2L)

	y_prop <- pmin(pmax(plogis(0.4 * X[, 1] - 0.3 * X[, 2]) + rnorm(n, sd = 0.02), 0.01), 0.99)
	des_prop <- EDI:::DesignSeqOneByOneKK21stepwise$new(n = 6L, response_type = "proportion", proportion_use_speedup = FALSE)
	priv_prop <- des_prop$.__enclos_env__$private
	weights_prop <- priv_prop$compute_weights_KK21stepwise_proportion(X, y_prop, w)
	expect_length(as.numeric(weights_prop), ncol(X))
	expect_true(all(is.finite(weights_prop)))
})
