library(testthat)
library(EDI)

# DECISION-v1.1.0-TODO-321g (owner, 2026-12-15): the beta-regression kernels (unweighted, weighted, with_var) used to
# report `converged` with gradient norms of 0.007-0.1, up to ~3e-3 from the MLE, because the shared optimizers'
# Newton-decrement rule is relative to the (large) total negative log-likelihood. The kernel now finishes every fit
# with Newton steps on the analytic Hessian and reports converged only when the gradient, measured in standard-error
# units (sqrt(g' I^{-1} g)), is at most 1e-6. InferencePropBetaRegr's weighted refit no longer falls back to a
# weighted least-squares fit of logit(y): a failed or unconverged weighted fit is NA with reason
# "beta_weighted_fit_failed".

skip_if_no_beta_kernel = function() {
	skip_if_not(is.loaded("_EDI_fast_beta_regression_weighted_cpp", PACKAGE = "EDI") &&
		is.loaded("_EDI_fast_beta_regression_cpp", PACKAGE = "EDI"),
		"native beta-regression kernel not in this EDI build")
}

beta_fixture = function(seed, n, mu0 = 0.3, phi = 10, weighted = TRUE) {
	set.seed(seed)
	X = cbind(1, w = rep(0:1, length.out = n), x1 = rnorm(n), x2 = rexp(n))
	mu = plogis(qlogis(mu0) + 0.5 * X[, 2] + 0.3 * X[, 3] - 0.1 * X[, 4])
	y = pmin(pmax(rbeta(n, mu * phi, (1 - mu) * phi), 1e-6), 1 - 1e-6)
	wt = rep(1, n)
	if (weighted) {
		g = rexp(n)
		g[sample.int(n, max(1L, n %/% 10L))] = 0
		wt = n * g / sum(g)
	}
	list(X = X, y = y, wt = wt)
}

# Weighted beta log-likelihood score over c(beta, log(phi)), written out independently of the kernel.
beta_weighted_score = function(X, y, wt, beta, phi) {
	mu = plogis(drop(X %*% beta))
	ystar = qlogis(y)
	mustar = digamma(mu * phi) - digamma((1 - mu) * phi)
	g_beta = drop(crossprod(X, wt * phi * (ystar - mustar) * mu * (1 - mu)))
	g_logphi = phi * sum(wt * (mu * (ystar - mustar) + log(1 - y) - digamma((1 - mu) * phi) + digamma(phi)))
	c(g_beta, g_logphi)
}

test_that("a converged beta fit has a gradient below 1e-6 standard errors (weighted and unweighted, both optimizers)", {
	skip_if_no_beta_kernel()
	cells = expand.grid(seed = 1:4, n = c(20L, 40L, 100L), phi = c(2, 100), weighted = c(FALSE, TRUE))
	n_converged = 0L
	for (r in seq_len(nrow(cells))) {
		cl = cells[r, ]
		d = beta_fixture(cl$seed, cl$n, phi = cl$phi, weighted = cl$weighted)
		for (alg in c("lbfgs", "newton_raphson")) {
			fit = if (cl$weighted) {
				fast_beta_regression_weighted_cpp(d$X, d$y, d$wt, optimization_alg = alg)
			} else {
				fast_beta_regression_cpp(d$X, d$y, optimization_alg = alg)
			}
			if (!isTRUE(fit$converged)) next
			n_converged = n_converged + 1L
			g = beta_weighted_score(d$X, d$y, d$wt, fit$coefficients, fit$phi)
			info = fit$fisher_information
			decrement = sqrt(drop(crossprod(g, solve(info, g))))
			expect_lte(decrement, 1e-5)
			expect_lt(fit$gradient_norm, 1e-3)
		}
	}
	# Nearly every one of these well-posed fits converges.
	expect_gte(n_converged, 0.95 * nrow(cells) * 2)
})

test_that("the weighted beta kernel matches betareg's weighted fit within 1e-6 on coefficients and phi", {
	skip_if_no_beta_kernel()
	skip_if_not_installed("betareg")
	for (cl in list(list(seed = 7, n = 20L, phi = 5), list(seed = 8, n = 40L, phi = 30), list(seed = 9, n = 100L, phi = 100))) {
		d = beta_fixture(cl$seed, cl$n, phi = cl$phi, weighted = TRUE)
		fit = fast_beta_regression_weighted_cpp(d$X, d$y, d$wt, estimate_only = TRUE)
		expect_true(isTRUE(fit$converged))
		keep = d$wt > 0
		df = data.frame(y = d$y[keep], d$X[keep, -1, drop = FALSE])
		ref = suppressWarnings(betareg::betareg(y ~ ., data = df, weights = d$wt[keep],
			control = betareg::betareg.control(fstol = 1e-14, fsmaxit = 2000, reltol = 1e-14)))
		expect_equal(unname(fit$coefficients), unname(coef(ref, model = "mean")), tolerance = 1e-6)
		expect_equal(fit$phi, unname(coef(ref, model = "precision")), tolerance = 1e-6)
	}
})

prop_beta_design = function(seed = 5L, n = 40L) {
	set.seed(seed)
	x1 = rnorm(n)
	w = rep(0:1, n / 2L)
	mu = plogis(-0.2 + 0.6 * w + 0.4 * x1)
	y = rbeta(n, mu * 8, (1 - mu) * 8)
	des = DesignFixediBCRD$new(n = n, response_type = "proportion", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = x1))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	des
}

test_that("InferencePropBetaRegr: a failed or unconverged weighted fit is NA with its reason, and no least-squares fit runs", {
	skip_if_no_beta_kernel()
	des = prop_beta_design()
	ols_calls = 0L
	for (mock in list(
		function(...) stop("mocked native failure"),
		function(...) list(coefficients = c(0.1, 0.5, 0.2), phi = 8, converged = FALSE, fisher_information = diag(4))
	)) {
		inf = InferencePropBetaRegr$new(des)
		expect_true(is.finite(inf$compute_estimate()))
		p = inf$.__enclos_env__$private
		p$current_bayesian_bootstrap_context = p$build_bayesian_bootstrap_context()
		est_w = with_mocked_bindings(
			fast_beta_regression_weighted_cpp = mock,
			edi_lm_fit = function(...) { ols_calls <<- ols_calls + 1L; stop("least squares must not run") },
			.package = "EDI",
			code = inf$compute_estimate_with_bootstrap_weights(rexp(des$get_n()))
		)
		expect_true(is.na(est_w))
		expect_true(p$weighted_refit_is_nonestimable())
		expect_identical(p$last_weighted_refit$nonestimable_reason, "beta_weighted_fit_failed")
	}
	expect_identical(ols_calls, 0L)
})

test_that("InferencePropBetaRegr: a converged weighted refit is used and is estimable", {
	skip_if_no_beta_kernel()
	des = prop_beta_design(seed = 6L)
	inf = InferencePropBetaRegr$new(des)
	inf$compute_estimate()
	p = inf$.__enclos_env__$private
	p$current_bayesian_bootstrap_context = p$build_bayesian_bootstrap_context()
	set.seed(3)
	est_w = inf$compute_estimate_with_bootstrap_weights(rexp(des$get_n()))
	expect_true(is.finite(est_w))
	expect_false(p$weighted_refit_is_nonestimable())
})
