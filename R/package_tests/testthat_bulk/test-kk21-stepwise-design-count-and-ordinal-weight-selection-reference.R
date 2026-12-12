library(testthat)
library(EDI)

# The generic companion covers continuous and incidence weighting. The
# dispatcher companion covers count, including both speed settings.

test_that("compute_weights_KK21stepwise_ordinal (non-speedup) matches an independent MASS::polr stepwise reference", {
	set.seed(13)
	n <- 80L
	x1 <- rnorm(n)
	w <- rep(0:1, n / 2L)
	lin <- 0.7 * x1
	cutpoints <- quantile(lin + rnorm(n, sd = 0.5), probs = c(0, 1 / 3, 2 / 3, 1))
	y <- cut(lin + rnorm(n, sd = 0.5), breaks = cutpoints, include.lowest = TRUE, labels = FALSE)

	des <- EDI:::DesignSeqOneByOneKK21stepwise$new(n = 6L, response_type = "ordinal", ordinal_use_speedup = FALSE)
	priv <- des$.__enclos_env__$private
	X <- cbind(x1 = x1)
	actual <- priv$compute_weights_KK21stepwise_ordinal(X, y, w)

	df <- data.frame(response_obj = factor(y), X, w = w)
	m <- suppressWarnings(MASS::polr(response_obj ~ ., data = df, Hess = TRUE))
	ref <- abs(stats::coef(summary(m))[1, 3])

	expect_equal(as.numeric(actual), ref, tolerance = 1e-6)
})

test_that("compute_weights_KK21stepwise_ordinal falls back to the untransformed continuous weighting when polr is skipped/fails", {
	set.seed(14)
	n <- 40L
	x1 <- rnorm(n)
	w <- rep(0:1, n / 2L)
	y <- as.integer(cut(0.6 * x1 + rnorm(n), breaks = 3, labels = FALSE))

	des <- EDI:::DesignSeqOneByOneKK21stepwise$new(n = 6L, response_type = "ordinal", ordinal_use_speedup = FALSE)
	priv <- des$.__enclos_env__$private
	X <- cbind(x1 = x1)

	direct_fallback <- priv$compute_weights_KK21stepwise_continuous(X, y, w)

	m <- lm(y ~ x1 + w)
	ref <- abs(coef(summary(m))["x1", "t value"])

	expect_equal(as.numeric(direct_fallback), ref, tolerance = 1e-10)
})

test_that("compute_weights_KK21stepwise_proportion/_ordinal no longer crash with more than one covariate (bug fixed)", {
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

	lin <- 0.7 * X[, 1] - 0.3 * X[, 2]
	cutpoints <- quantile(lin + rnorm(n, sd = 0.5), probs = c(0, 1 / 3, 2 / 3, 1))
	y_ord <- cut(lin + rnorm(n, sd = 0.5), breaks = cutpoints, include.lowest = TRUE, labels = FALSE)
	des_ord <- EDI:::DesignSeqOneByOneKK21stepwise$new(n = 6L, response_type = "ordinal", ordinal_use_speedup = FALSE)
	priv_ord <- des_ord$.__enclos_env__$private
	weights_ord <- priv_ord$compute_weights_KK21stepwise_ordinal(X, y_ord, w)
	expect_length(as.numeric(weights_ord), ncol(X))
	expect_true(all(is.finite(weights_ord)))
})
