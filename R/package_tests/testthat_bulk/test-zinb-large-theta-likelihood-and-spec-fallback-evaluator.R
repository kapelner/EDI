library(testthat)
library(EDI)

# v1.0.6-TODO-240, DECISION-v1.0.6-TODO-240c (b): past theta = 1e4 the ZINB objective in fast_zinb.cpp formed
# lgamma(y + theta) - lgamma(theta) and theta * (log theta - log(theta + mu)) directly; by log(theta) ~ 25 that was
# noise and by 35 wildly wrong (a fit reported nll -8664.5 where the true value was 215.85), and L-BFGS followed the
# noise. The large-theta terms are now rearranged (sum_j log1p(j / theta), -(theta + y) log1p(mu / theta), ...), so
# the objective tends smoothly to the exact zero-inflated Poisson limit.
# Also (owner request 2026-12-17): the ZINB likelihood specs' fallbacks called get_zinb_score_cpp(),
# get_zinb_hessian_cpp() and get_zinb_neg_loglik_cpp(), which no longer exist; they now use zinb_evaluate_cpp().

zinb_large_theta_data = function() {
	set.seed(1)
	n = 120
	X = cbind(1, rnorm(n), rbinom(n, 1, 0.5))
	Xz = cbind(1, rnorm(n))
	y = as.numeric(rpois(n, exp(0.5 + 0.3 * X[, 2])) * rbinom(n, 1, 0.8))
	list(X = X, Xz = Xz, y = y)
}

# Exact theta -> infinity limit: zero-inflated Poisson negative log-likelihood, in R.
zip_limit_nll = function(par_cz, X, Xz, y) {
	p = ncol(X)
	mu = exp(drop(X %*% par_cz[seq_len(p)]))
	eta_z = drop(Xz %*% par_cz[p + seq_len(ncol(Xz))])
	log_pi = plogis(eta_z, log.p = TRUE)
	log_q = plogis(eta_z, lower.tail = FALSE, log.p = TRUE)
	ll_pois = dpois(y, mu, log = TRUE)
	ll = ifelse(y == 0, pmax(log_pi, log_q + ll_pois) + log1p(exp(-abs(log_pi - (log_q + ll_pois)))), log_q + ll_pois)
	-sum(ll)
}

test_that("the ZINB objective is accurate and tends to the ZIP limit as log(theta) grows", {
	dd = zinb_large_theta_data()
	par_cz = c(0.5, 0.3, 0.1, 1.2, -0.4)
	nll_limit = zip_limit_nll(par_cz, dd$X, dd$Xz, dd$y)
	lts = c(12, 16, 20, 25, 30, 38, 60, 200)
	nll = vapply(lts, function(lt) EDI:::zinb_evaluate_cpp(dd$X, dd$Xz, dd$y, c(par_cz, lt))$neg_loglik, numeric(1))
	expect_true(all(is.finite(nll)))
	# The NB likelihood approaches the Poisson one from above, at rate O(1 / theta), monotonically.
	expect_true(all(diff(nll) <= 1e-10))
	expect_true(all(nll - nll_limit >= -1e-9))
	expect_lt(abs(nll[lts == 30] - nll_limit), 1e-8)
	expect_lt(abs(nll[lts == 200] - nll_limit), 1e-9)
	# Before the fix the value at log(theta) = 38 was off by orders of magnitude.
	expect_lt(abs(nll[lts == 38] - nll_limit), 1e-9)
})

test_that("below theta = 1e4 the objective matches dnbinom, and the score matches a numerical gradient", {
	dd = zinb_large_theta_data()
	for (lt in c(0.5, 2, 9)) {
		par = c(0.5, 0.3, 0.1, 1.2, -0.4, lt)
		ev = EDI:::zinb_evaluate_cpp(dd$X, dd$Xz, dd$y, par)
		expect_equal(ev$neg_loglik, EDI:::zinb_neg_loglik_r(par, dd$X, dd$Xz, dd$y), tolerance = 1e-10)
	}
	# Score (minus the gradient of the negative log-likelihood) against central differences of the C++ objective,
	# on both sides of the threshold.
	for (lt in c(2, 12, 30)) {
		par = c(0.5, 0.3, 0.1, 1.2, -0.4, lt)
		ev = EDI:::zinb_evaluate_cpp(dd$X, dd$Xz, dd$y, par)
		f = function(p) EDI:::zinb_evaluate_cpp(dd$X, dd$Xz, dd$y, p)$neg_loglik
		g_num = vapply(seq_along(par), function(k) {
			h = 1e-5 * max(1, abs(par[k]))
			pp = par; pm = par; pp[k] = par[k] + h; pm[k] = par[k] - h
			(f(pp) - f(pm)) / (2 * h)
		}, numeric(1))
		expect_equal(-as.numeric(ev$score), g_num, tolerance = 1e-5)
		expect_equal(dim(ev$observed_information), c(length(par), length(par)))
		expect_equal(ev$hessian, -ev$observed_information)
	}
})

test_that("zinb_evaluate_cpp refuses inputs of the wrong size", {
	dd = zinb_large_theta_data()
	expect_error(EDI:::zinb_evaluate_cpp(dd$X, dd$Xz, dd$y, c(0, 0, 0)), "params must have")
	expect_error(EDI:::zinb_evaluate_cpp(dd$X, dd$Xz, dd$y[-1], rep(0, 6)), "same number of rows")
})

test_that("the ZINB likelihood spec's fallbacks evaluate a fit that lacks its own score, information and likelihood", {
	set.seed(3)
	n = 150
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	d = DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	d$add_all_subjects_to_experiment(X)
	d$assign_w_to_all_subjects()
	w = d$get_w()
	y = rnbinom(n, size = 2, mu = exp(0.7 + 0.3 * w + 0.2 * X$x1)) * rbinom(n, 1, 0.75)
	d$add_all_subject_responses(y)
	inf = suppressWarnings(InferenceCountZeroInflatedNegBin$new(d, verbose = FALSE))
	spec = suppressWarnings(inf$.__enclos_env__$private$get_likelihood_test_spec())
	skip_if(is.null(spec))
	fit = spec$full_fit
	skip_if(is.null(fit$params) || is.null(fit$neg_loglik))
	bare = list(params = fit$params)
	expect_equal(spec$neg_loglik(bare), spec$neg_loglik(fit), tolerance = 1e-10)
	expect_equal(spec$score(bare), as.numeric(EDI:::zinb_evaluate_cpp(spec$X, spec$Xzi, as.numeric(spec$y), fit$params)$score))
	expect_lt(max(abs(spec$score(bare))), 1e-3)
	info_bare = spec$observed_information(bare)
	expect_true(is.matrix(info_bare))
	expect_true(all(is.finite(info_bare)))
	expect_equal(dim(info_bare), rep(length(fit$params), 2))
})
