# v1.1.0-TODO-343: InferenceCountNegBin on counts without overdispersion, where the full fit is at the Poisson limit
# (theta -> infinity). The null refits started there could run to NaN (likelihood-ratio p-value NA), and the
# expected-information series ran every row to its 100,000-term cap.

negbin_no_overdispersion_object <- function(seed, n = 120L) {
	set.seed(seed)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n), x3 = runif(n))
	w <- rep(c(0, 1), length.out = n)
	des <- DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$overwrite_all_subject_assignments(w)
	# Binomial counts: less spread than Poisson, so the dispersion MLE is the Poisson limit
	y <- rbinom(n, 8L, plogis(-0.6 + 0.4 * X$x1 - 0.2 * X$x2 + 0.1 * w))
	des$add_all_subject_responses(y)
	list(inf = InferenceCountNegBin$new(des, model_formula = ~ ., verbose = FALSE), X = cbind(1, w, as.matrix(X)), y = y)
}
negbin_test_procedure <- function(test) edi_asymp(test = test, variance = "model")

test_that("score, likelihood-ratio and gradient tests are finite at the Poisson limit and agree with the Poisson GLM", {
	for (seed in 1:6) {
		d <- negbin_no_overdispersion_object(seed)
		d$inf$compute_estimate()
		spec <- d$inf$.__enclos_env__$private$get_likelihood_test_spec()
		expect_true(isTRUE(spec$full_fit$dispersion_at_poisson_boundary))
		full <- glm(d$y ~ d$X - 1, family = poisson())
		null <- glm(d$y ~ d$X[, -2] - 1, family = poisson())
		p_ref <- pchisq(deviance(null) - deviance(full), df = 1, lower.tail = FALSE)
		p <- vapply(c("score", "lik_ratio", "gradient"), function(test) {
			as.numeric(d$inf$compute_pval(procedure = negbin_test_procedure(test)))
		}, numeric(1))
		expect_true(all(is.finite(p)))
		expect_equal(unname(p[["lik_ratio"]]), p_ref, tolerance = 1e-3)
		for (test in c("score", "lik_ratio", "gradient")) {
			ci <- as.numeric(d$inf$compute_ci(procedure = negbin_test_procedure(test)))
			expect_true(all(is.finite(ci)))
			expect_lt(ci[1L], ci[2L])
		}
	}
})

test_that("null refits at the Poisson limit converge in few iterations to the Poisson maximum", {
	for (seed in 1:6) {
		d <- negbin_no_overdispersion_object(seed)
		d$inf$compute_estimate()
		spec <- d$inf$.__enclos_env__$private$get_likelihood_test_spec()
		for (delta in c(-0.5, -0.1, 0, 0.3)) {
			fit <- spec$fit_null(delta)
			expect_true(isTRUE(fit$converged))
			expect_lt(fit$num_iter, 100)
			if (delta == 0) expect_true(isTRUE(fit$dispersion_at_poisson_boundary))
			ref <- glm(d$y ~ d$X[, -2] - 1 + offset(delta * d$X[, 2]), family = poisson())
			# The Poisson model is the limit of the negative binomial, so the maximum is at least as high. (A null far
			# from the estimate can be overdispersed, with its maximum at a finite theta.)
			expect_lt(spec$neg_loglik(fit), -as.numeric(logLik(ref)) + 1e-3)
			if (isTRUE(fit$dispersion_at_poisson_boundary)) {
				expect_equal(spec$neg_loglik(fit), -as.numeric(logLik(ref)), tolerance = 1e-6)
				expect_equal(as.numeric(fit$b)[-2], unname(coef(ref)), tolerance = 1e-3)
			}
		}
	}
})

test_that("a p-value at the Poisson limit does not depend on a confidence interval computed before it", {
	for (test in c("score", "lik_ratio", "gradient")) {
		procedure <- negbin_test_procedure(test)
		fresh <- negbin_no_overdispersion_object(3)$inf
		p_fresh <- as.numeric(fresh$compute_pval(procedure = procedure))
		used <- negbin_no_overdispersion_object(3)$inf
		ci_used <- as.numeric(used$compute_ci(procedure = procedure))
		expect_identical(as.numeric(used$compute_pval(procedure = procedure)), p_fresh)
		expect_identical(as.numeric(fresh$compute_ci(procedure = procedure)), ci_used)
	}
})

test_that("the null-refit start is capped only past the Poisson boundary, and then drops the warm information", {
	start <- EDI:::negbin_null_fit_start
	fisher <- diag(3)
	inside <- c(0.2, -0.1, log(50))
	expect_identical(start(inside, fisher), list(params = inside, fisher = fisher))
	expect_identical(start(c(0.2, -0.1, log(1e7)), fisher), list(params = c(0.2, -0.1, log(1e4)), fisher = NULL))
	expect_identical(start(NULL, NULL), list(params = NULL, fisher = NULL))
})

test_that("the dispersion entry of the expected information matches a long reference sum, also for heavy tails", {
	reference <- function(mu, theta) {
		y <- 0:ceiling(mu + 60 * sqrt(mu + mu^2 / theta) + 400 * (1 + mu / theta))
		# trigamma(theta) - trigamma(y + theta), summed directly so that nothing cancels at a large theta
		drop_y <- c(0, cumsum(1 / (theta + y[-length(y)])^2))
		theta^2 * sum(dnbinom(y, size = theta, mu = mu) * drop_y) - theta * mu / (theta + mu)
	}
	for (log_theta in c(-3, -1, 0, 2, 4, 6)) for (mu in c(0.01, 0.5, 3, 30)) {
		H <- EDI:::get_negbin_regression_expected_hessian_cpp(matrix(1), 1L, c(log(mu), log_theta))
		expect_equal(H[2, 2], reference(mu, exp(log_theta)), tolerance = 1e-9, scale = 1)
	}
	# At the Poisson limit the entry is zero up to the rounding error of a sum multiplied by theta^2.
	for (log_theta in c(11, 14, 18)) for (mu in c(0.5, 30)) {
		H <- EDI:::get_negbin_regression_expected_hessian_cpp(matrix(1), 1L, c(log(mu), log_theta))
		expect_lt(abs(H[2, 2]), 1e-7 * exp(log_theta))
		expect_equal(H[1, 1], mu * exp(log_theta) / (exp(log_theta) + mu), tolerance = 1e-12)
	}
})

test_that("zero-weight rows do not change a weighted fit at the Poisson limit", {
	d <- negbin_no_overdispersion_object(2)
	junk <- cbind(1, c(0, 1), matrix(3, 2, 3))
	plain <- EDI:::fast_neg_bin_weighted_cpp(d$X, d$y, weights = rep(1, length(d$y)))
	padded <- EDI:::fast_neg_bin_weighted_cpp(rbind(d$X, junk), c(d$y, 40L, 0L), weights = c(rep(1, length(d$y)), 0, 0))
	expect_true(plain$converged)
	expect_true(padded$converged)
	expect_equal(padded$logLik, plain$logLik, tolerance = 1e-7)
	expect_equal(padded$b, plain$b, tolerance = 1e-5)
})
