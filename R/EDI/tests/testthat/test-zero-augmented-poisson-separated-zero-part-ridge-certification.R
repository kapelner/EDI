# DECISION-v1.1.0-TODO-325e (owner, 2026-12-16): the ZIP / hurdle-Poisson kernel
# (fast_zero_augmented_poisson_cpp) completes a fit whose zero part is separated in the
# ridge limit (the separated zero probabilities held at 0 / 1, the count part and the
# identified zero-part directions refitted and certified by the scale-free stopping rule),
# so the treatment estimate is reported instead of NA. Zero-part standard errors are NA
# and the count block comes from the limit model (DECISION-v1.1.0-TODO-326b: no
# pseudo-inverse). A fit with an interior optimum is not touched.

library(testthat)

# Treated arm without zeros, few control zeros: every fitted zero probability is driven to
# 0, so the ridge limit is the plain Poisson regression. L-BFGS stops on the ridge with a
# singular information (not converged under the scale-free rule) before the limit fit.
zr_no_inflation_data = function() {
	set.seed(12)
	n = 30
	w = rep(0:1, n / 2)
	x1 = round(rnorm(n), 1)
	y = rpois(n, exp(0.7 + 0.3 * w + 0.2 * x1))
	y[w == 0 & runif(n) < 0.3] = 0L
	y[w == 1 & y == 0] = 1L
	list(X = cbind(1, w, x1), y = y, w = w, x1 = x1)
}

test_that("a separated zero part is certified in the ridge limit: the estimate is the limit model's, zero-part SEs are NA", {
	d = zr_no_inflation_data()
	fit = fast_zero_augmented_poisson_cpp(d$X, d$y, d$X, is_hurdle = FALSE, optimization_alg = "lbfgs")
	expect_true(fit$converged)
	expect_true(isTRUE(fit$zero_part_ridge_certified))
	expect_true(isTRUE(fit$zero_part_separation_ridge))
	expect_lte(fit$newton_decrement, 1e-6)
	expect_identical(fit$covariance_type, "count_block_zero_part_separated")
	# every subject is driven to zero probability 0: the limit is the Poisson regression
	expect_identical(fit$n_no_inflation, length(d$y))
	expect_identical(fit$n_structural_zero, 0L)
	expect_true(all(drop(d$X %*% fit$params[4:6]) <= -30 + 1e-8))
	g = glm(d$y ~ d$w + d$x1, family = poisson)
	expect_equal(unname(fit$params[1:3]), unname(coef(g)), tolerance = 1e-7)
	expect_equal(unname(sqrt(diag(fit$vcov))[1:3]), unname(sqrt(diag(vcov(g)))), tolerance = 1e-5)
	expect_equal(fit$neg_ll, -sum(dpois(d$y, fitted(g), log = TRUE)) - sum(lgamma(d$y + 1)), tolerance = 1e-8)
	# zero-part standard errors are NA (no pseudo-inverse), and so is the sandwich
	expect_true(all(is.nan(diag(fit$vcov)[4:6])))
	expect_false(isTRUE(fit$sandwich_parts$available))
	# Newton-Raphson reaches the same limit point by the ordinary rule
	nr = fast_zero_augmented_poisson_cpp(d$X, d$y, d$X, is_hurdle = FALSE, optimization_alg = "newton_raphson")
	expect_true(nr$converged)
	expect_equal(unname(fit$params[1:3]), unname(nr$params[1:3]), tolerance = 1e-6)
	# the estimate-only path certifies the same fit
	eo = fast_zero_augmented_poisson_cpp(d$X, d$y, d$X, is_hurdle = FALSE, optimization_alg = "lbfgs", estimate_only = TRUE)
	expect_true(eo$converged)
	expect_true(isTRUE(eo$zero_part_ridge_certified))
	expect_equal(eo$params, fit$params, tolerance = 1e-12)
})

test_that("a completely separated hurdle part is certified; the count part is the zero-truncated Poisson MLE", {
	set.seed(4)
	n = 40
	w = rep(0:1, n / 2)
	x1 = round(rnorm(n), 2)
	y = rpois(n, exp(0.9 + 0.3 * w))
	y[y == 0] = 1L
	y[(x1 < -0.6 & w == 0) | (x1 < -1.2)] = 0L
	X = cbind(1, w, x1)
	fit = fast_zero_augmented_poisson_cpp(X, y, X, is_hurdle = TRUE, optimization_alg = "lbfgs")
	expect_true(fit$converged)
	expect_true(isTRUE(fit$zero_part_ridge_certified))
	expect_identical(fit$n_structural_zero, sum(y == 0))
	expect_identical(fit$n_no_inflation, sum(y > 0))
	# the hurdle likelihood factorizes: its count part is the zero-truncated Poisson fit of the positives
	pos = y > 0
	ztp = function(beta) {
		eta = drop(X[pos, ] %*% beta)
		lam = exp(eta)
		-sum(y[pos] * eta - lam - log1p(-exp(-lam)))
	}
	ref = optim(c(0.5, 0, 0), ztp, method = "BFGS", control = list(reltol = 1e-14, maxit = 1000))
	expect_equal(unname(fit$params[1:3]), ref$par, tolerance = 1e-5)
	expect_true(all(is.finite(diag(fit$vcov)[1:3])) && all(diag(fit$vcov)[1:3] > 0))
	expect_true(all(is.nan(diag(fit$vcov)[4:6])))
})

test_that("a fit with an interior optimum is not touched", {
	set.seed(5)
	n = 300
	w = rep(0:1, n / 2)
	x1 = rnorm(n)
	y = rpois(n, exp(0.8 + 0.3 * w + 0.2 * x1))
	y[runif(n) < plogis(-0.8 + 0.5 * w)] = 0L
	X = cbind(1, w, x1)
	Xzi = cbind(1, w)
	for (h in c(FALSE, TRUE)) {
		fit = fast_zero_augmented_poisson_cpp(X, y, Xzi, is_hurdle = h)
		label = if (h) "hurdle" else "ZIP"
		expect_true(fit$converged, label = label)
		expect_false(isTRUE(fit$zero_part_ridge_certified), label = label)
		expect_null(fit$covariance_type, label = label)
		expect_true(all(abs(drop(Xzi %*% fit$params[4:5])) < 10), label = label)
		expect_true(all(is.finite(fit$vcov)), label = label)
		expect_true(isTRUE(fit$sandwich_parts$available), label = label)
		expect_lte(fit$newton_decrement, 1e-6)
		eo = fast_zero_augmented_poisson_cpp(X, y, Xzi, is_hurdle = h, estimate_only = TRUE)
		expect_false(isTRUE(eo$zero_part_ridge_certified), label = label)
		expect_equal(eo$params, fit$params, tolerance = 1e-12, label = label)
	}
})

test_that("the blocking-design ZIP fit with structural zeros is certified and its treatment estimate reported", {
	gen = get("InferenceCountZeroInflatedPoisson", asNamespace("EDI"))
	inf = suppressWarnings(suppressMessages(gen$new(unified_api_fixture_design("count", "blocking"))))
	inf$num_cores = 1L
	# the treated arm has no zeros: the zero part is separated and the class warns once
	expect_warning(est <- inf$compute_estimate(), class = "edi_zero_part_separation_warning")
	# the kernel before the scale-free stopping rule stopped on the ridge at 0.2422789
	expect_equal(as.numeric(est)[1L], 0.2422818, tolerance = 1e-6)
	fit = inf$.__enclos_env__$private$cached_mod$mod
	expect_true(fit$converged)
	expect_true(isTRUE(fit$zero_part_ridge_certified))
	expect_identical(fit$covariance_type, "count_block_zero_part_separated")
	expect_true(fit$n_structural_zero >= 1L && fit$n_no_inflation >= 1L)
	# the count-part treatment standard error is finite, the zero-part rows of the summary NA
	se = as.numeric(inf$.__enclos_env__$private$cached_values$s_beta_hat_T)
	expect_true(is.finite(se) && se > 0)
	st = inf$.__enclos_env__$private$cached_values$summary_table
	expect_true(all(is.na(st[startsWith(rownames(st), "zero:"), ])))
	# the null fit (count treatment coefficient fixed) is certified on the same kind of ridge
	X = fit$X_fit
	Xzi = fit$Xzi_fit
	null_fit = fast_zero_augmented_poisson_cpp(X, as.numeric(inf$.__enclos_env__$private$y), Xzi, is_hurdle = FALSE,
		optimization_alg = "newton_raphson", fixed_idx = 2L, fixed_values = 0)
	expect_true(null_fit$converged)
	expect_identical(null_fit$params[2], 0)
	expect_lt(fit$neg_ll, null_fit$neg_ll)
})
