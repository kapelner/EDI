# v1.0.7-TODO-55: every betareg::betareg() call in EDI passed
# betareg.control(start = list(phi = ...)). betareg >= 3.2-6 needs the full
# parameter vector in `start`, so optim() stopped with "initial value in 'vmmin'
# is not finite" on any data. The errors were caught, so the ZOIB
# Bayesian-bootstrap replicates silently used OLS on logit(y), and the two
# helper_glm_fit.R fallbacks always fell through to OLS. These tests check each
# call site against a direct betareg fit.

make_zoib_betareg_fixture = function(seed = 1L, n = 120L){
	set.seed(seed)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	ds = DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
	ds$add_all_subjects_to_experiment(X)
	ds$assign_w_to_all_subjects()
	w = ds$get_w()
	y = plogis(-0.2 + 0.5 * X$x1 + 0.6 * w + rnorm(n, 0, 0.6))
	u = runif(n)
	y[u < 0.1] = 0
	y[u > 0.9] = 1
	ds$add_all_subject_responses(y)
	inf = InferencePropZeroOneInflatedBetaRegr$new(ds, verbose = FALSE)
	inf$num_cores = 1L
	inf
}

test_that("ZOIB bootstrap-weighted estimate is the weighted betareg fit on the interior rows", {
	skip_if_not_installed("betareg")
	inf = make_zoib_betareg_fixture()
	inf$compute_estimate()
	priv = inf$.__enclos_env__$private
	n = length(priv$y)
	priv$current_bayesian_bootstrap_context = list(row_to_unit = seq_len(n), unit_group_id = rep(1L, n), n_units = n)
	set.seed(7)
	wts = rexp(n)
	est = inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE)

	X = priv$build_component_matrix(priv$model_formula, priv$best_X_colnames)
	y = as.numeric(priv$y)
	is_mid = y > 0 & y < 1
	df_mid = as.data.frame(X[is_mid, -1, drop = FALSE])
	df_mid$y = y[is_mid]
	ref = suppressWarnings(betareg::betareg(y ~ ., data = df_mid, weights = wts[is_mid]))
	expect_equal(unname(est), unname(stats::coef(ref)[colnames(X)[2L]]), tolerance = 1e-6)

	# ... and not the logit-OLS fallback every replicate used before the fix.
	ols = stats::lm.wfit(x = X[is_mid, , drop = FALSE], y = qlogis(y[is_mid]), w = wts[is_mid])$coefficients[2L]
	expect_gt(abs(unname(est) - unname(ols)), 1e-4)
})

beta_fallback_fixture = function(seed = 3L, n = 200L){
	set.seed(seed)
	X = cbind(1, x1 = rnorm(n), x2 = rnorm(n))
	y = plogis(0.3 + 0.5 * X[, 2] - 0.2 * X[, 3] + rnorm(n, 0, 0.5))
	list(X = X, y = y)
}

test_that("fast_beta_regression()'s betareg fallback fits (no warning that it failed) and returns mean coefficients only", {
	skip_if_not_installed("betareg")
	f = beta_fallback_fixture()
	ref = betareg::betareg(y ~ x1 + x2, data = data.frame(y = f$y, x1 = f$X[, 2], x2 = f$X[, 3]))
	warns = character(0)
	testthat::with_mocked_bindings(
		fast_beta_regression_cpp = function(...) stop("forced cpp failure"),
		.package = "EDI",
		code = {
			res = withCallingHandlers(fast_beta_regression(f$X, f$y),
				warning = function(w) { warns <<- c(warns, conditionMessage(w)); invokeRestart("muffleWarning") })
		}
	)
	expect_false(any(grepl("betareg fallback failed", warns, fixed = TRUE)))
	expect_length(res$b, ncol(f$X))
	expect_equal(res$b, unname(stats::coef(ref, model = "mean")), tolerance = 1e-6)
	expect_equal(res$phi, unname(stats::coef(ref)["(phi)"]), tolerance = 1e-6)
})

test_that("fast_beta_regression_with_var()'s betareg fallback fits and reports betareg's variance", {
	skip_if_not_installed("betareg")
	f = beta_fallback_fixture()
	ref = betareg::betareg(y ~ x1 + x2, data = data.frame(y = f$y, x1 = f$X[, 2], x2 = f$X[, 3]))
	warns = character(0)
	testthat::with_mocked_bindings(
		fast_beta_regression_with_var_cpp = function(...) stop("forced cpp failure"),
		.package = "EDI",
		code = {
			res = withCallingHandlers(fast_beta_regression_with_var(f$X, f$y, j = 2),
				warning = function(w) { warns <<- c(warns, conditionMessage(w)); invokeRestart("muffleWarning") })
		}
	)
	expect_false(any(grepl("betareg fallback failed", warns, fixed = TRUE)))
	expect_length(res$b, ncol(f$X))
	expect_equal(res$b, unname(stats::coef(ref, model = "mean")), tolerance = 1e-6)
	expect_equal(res$ssq_b_j, unname(stats::vcov(ref)[2, 2]), tolerance = 1e-6)
})
