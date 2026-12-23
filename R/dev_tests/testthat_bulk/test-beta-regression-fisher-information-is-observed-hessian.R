library(testthat)
library(EDI)

# v1.0.7-TODO-59: fast_beta_regression's `fisher_information` is the observed information (the exact
# Hessian of the negative log-likelihood in (beta, log phi)), as its documentation says, and `vcov`
# inverts it. BetaRegression::expected_hessian() is not dead code: the shared convergence rule uses
# it for the Newton-decrement check when the observed Hessian is not positive definite. This test
# pins the label: the returned matrix matches a numerical Hessian of the beta log-likelihood, and
# differs from the expected (Fisher) information.

beta_fixture <- function(n = 120L, seed = 59L) {
	set.seed(seed)
	X <- cbind(1, stats::rnorm(n), stats::rbinom(n, 1, 0.5))
	mu <- stats::plogis(drop(X %*% c(-0.3, 0.6, 0.4)))
	phi <- 8
	list(X = X, y = stats::rbeta(n, mu * phi, (1 - mu) * phi))
}

beta_nll <- function(par, X, y) {
	p <- ncol(X)
	mu <- stats::plogis(drop(X %*% par[1:p]))
	phi <- exp(par[p + 1])
	-sum(stats::dbeta(y, mu * phi, (1 - mu) * phi, log = TRUE))
}

num_hessian <- function(f, x, h = 1e-4) {
	k <- length(x)
	H <- matrix(0, k, k)
	for (i in seq_len(k)) for (j in seq_len(k)) {
		ei <- replace(numeric(k), i, h)
		ej <- replace(numeric(k), j, h)
		H[i, j] <- (f(x + ei + ej) - f(x + ei - ej) - f(x - ei + ej) + f(x - ei - ej)) / (4 * h * h)
	}
	H
}

expected_information <- function(par, X) {
	p <- ncol(X)
	mu <- stats::plogis(drop(X %*% par[1:p]))
	phi <- exp(par[p + 1])
	a <- mu * phi
	b <- (1 - mu) * phi
	dmu <- mu * (1 - mu)
	w <- phi^2 * (trigamma(a) + trigamma(b)) * dmu^2
	crossprod(X, X * w)
}

test_that("fisher_information is the observed Hessian of the beta negative log-likelihood", {
	f <- beta_fixture()
	fit <- EDI:::fast_beta_regression_with_var_cpp(f$X, f$y)
	expect_true(fit$converged)
	par <- c(fit$coefficients, log(fit$phi))
	H_num <- num_hessian(function(x) beta_nll(x, f$X, f$y), par)
	expect_equal(unname(fit$fisher_information), H_num, tolerance = 1e-4)
	expect_equal(unname(fit$vcov), unname(solve(fit$fisher_information)), tolerance = 1e-8)
	# and it is not the expected information in the beta block (the two differ off the optimum of the data's noise)
	expect_false(isTRUE(all.equal(unname(fit$fisher_information[1:3, 1:3]), unname(expected_information(par, f$X)), tolerance = 1e-3)))
})
