library(testthat)
library(EDI)

# v1.0.7-TODO-272: calibration campaign 2026-12-14-b0c41456 flagged the covariate-adjusted (`~ .`) score, likelihood-
# ratio and gradient tests of InferenceIncidBinomialIdentityRiskDiff at n = 1000 (null size 0.09-0.16, up from about
# 0.05 in campaign 2026-11-15-e36c7710). The study draws incidence from a logistic model, so the identity-link `~ .`
# model is misspecified and its constrained MLE sits on the 0 <= X b <= 1 boundary in about 98% of n = 1000 fits. The
# fits are correct: the full and null-restricted MLEs match an independent constrained optimizer, and on identity-link
# data the same cells are nominal. The old campaign's nominal sizes came from fits that stopped short of that boundary
# (or dropped covariates) before the v1.0.6 kernel fixes. This test pins the property the triage rests on: on
# logistic data with covariates the class keeps every covariate, reaches the constrained boundary MLE (full and null),
# and its likelihood-ratio p-value is the chi-square tail of twice the log-likelihood gap between those two fits.

identity_boundary_fixture <- function() {
	set.seed(4L)
	n <- 300L
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n), x3 = rnorm(n))
	y <- rbinom(n, 1L, plogis(-0.5 + 0.6 * (X$x1 + X$x2 + X$x3)))
	des <- DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(y)
	des
}

identity_neg_loglik <- function(X, y, b) {
	mu <- as.numeric(X %*% b)
	-sum(y * log(pmax(mu, 1e-15)) + (1 - y) * log(pmax(1 - mu, 1e-15)))
}

# Independent reference: log-barrier constrained optimizer on eps <= X b <= 1 - eps.
identity_constr_optim <- function(X, y) {
	n <- nrow(X)
	eps <- 1e-9
	f <- function(b) identity_neg_loglik(X, y, b)
	g <- function(b) {
		mu <- as.numeric(X %*% b)
		-as.numeric(crossprod(X, y / pmax(mu, 1e-15) - (1 - y) / pmax(1 - mu, 1e-15)))
	}
	stats::constrOptim(c(mean(y), rep(0, ncol(X) - 1L)), f, g, ui = rbind(X, -X), ci = c(rep(eps, n), rep(-1 + eps, n)),
		control = list(maxit = 5000L, reltol = 1e-14), outer.iterations = 400L, outer.eps = 1e-12)$value
}

test_that("covariate-adjusted identity-binomial fit on logistic data reaches the constrained boundary MLE", {
	inf <- InferenceIncidBinomialIdentityRiskDiff$new(identity_boundary_fixture(), verbose = FALSE)
	suppressWarnings(inf$compute_estimate())
	spec <- inf$.__enclos_env__$private$get_likelihood_test_spec()
	expect_false(is.null(spec))
	# every covariate is kept (intercept, treatment, x1..x3)
	expect_identical(ncol(spec$X), 5L)
	# the full MLE is on the boundary: some fitted probability within 1e-6 of 0 or 1
	expect_gt(EDI:::edi_binomial_mle_n_on_boundary(spec$X, spec$full_fit$b, "identity"), 0L)
	null_fit <- spec$fit_null(0)
	expect_false(is.null(null_fit))
	nll_full <- identity_neg_loglik(spec$X, spec$y, spec$full_fit$b)
	nll_null <- identity_neg_loglik(spec$X, spec$y, null_fit$b)
	ref_full <- identity_constr_optim(spec$X, spec$y)
	ref_null <- identity_constr_optim(spec$X[, -spec$j, drop = FALSE], spec$y)
	# within the kernel tolerance of the barrier optimizer, and not far below it
	expect_lte(nll_full, ref_full + 1e-4)
	expect_lte(nll_null, ref_null + 1e-4)
	expect_gt(nll_full, ref_full - 1e-3)
	expect_gt(nll_null, ref_null - 1e-3)
	p_lr <- suppressWarnings(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio")))
	expect_equal(as.numeric(p_lr), stats::pchisq(2 * (nll_null - nll_full), df = 1, lower.tail = FALSE), tolerance = 1e-6)
})
