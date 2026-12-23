library(testthat)
library(EDI)

test_that("continuous OLS weighted refit and SE match lm.wfit reference", {
	set.seed(20261009L)
	n <- 80L
	x1 <- rnorm(n)
	x2 <- 0.7 * x1 + rnorm(n, sd = 0.4)
	w <- rep(c(0, 1), length.out = n)
	y <- 0.4 * w + 0.6 * x1 - 0.3 * x2 + rnorm(n, sd = 0.8)
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = x1, x2 = x2))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	inf <- InferenceContinOLS$new(des, model_formula = ~ ., verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	priv$current_bayesian_bootstrap_context <- priv$build_bayesian_bootstrap_context()
	weights <- rexp(n)
	X <- priv$create_design_matrix()
	# The weighted refit is the native least-squares kernel edi_lm_fit() (which replaced stats::lm.wfit(),
	# owner decision 2026-12-14), given the unscaled design and the row weights.
	native_lm <- get("edi_lm_fit", envir = asNamespace("EDI"))
	native_calls <- 0L
	local_mocked_bindings(edi_lm_fit = function(x, y, w = NULL) {
		native_calls <<- native_calls + 1L
		expect_equal(unname(x), unname(X), tolerance = 0)
		expect_equal(y, as.numeric(des$get_y()), tolerance = 0)
		expect_equal(w, weights, tolerance = 0)
		native_lm(x, y, w)
	}, .package = "EDI")

	got <- inf$compute_estimate_with_bootstrap_weights(weights, estimate_only = FALSE)
	ref <- lm.wfit(X, y, weights)
	df <- n - length(coef(ref))
	ref_se <- sqrt(
		sum(weights * ref$residuals^2) / df *
			solve(crossprod(X * sqrt(weights)))[2L, 2L]
	)

	expect_equal(got, unname(coef(ref)[2L]), tolerance = 1e-10)
	expect_equal(priv$last_weighted_refit$s_beta_hat_T, ref_se, tolerance = 1e-10)
	expect_equal(priv$last_weighted_refit$df, df)
	expect_equal(native_calls, 1L)
})

test_that("rank-deficient weighted OLS keeps lm.wfit's alias behaviour (native kernel, no fast_ols_cpp)", {
	set.seed(20261010L)
	n <- 48L
	x1 <- rnorm(n)
	x2 <- rnorm(n)
	w <- rep(c(0, 1), length.out = n)
	y <- 0.5 * w + 0.7 * x1 + rnorm(n, sd = 0.5)
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = x1, x2 = x2))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	inf <- InferenceContinOLS$new(des, model_formula = ~ ., verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	priv$current_bayesian_bootstrap_context <- priv$build_bayesian_bootstrap_context()
	weights <- c(rep(1, 3L), rep(0, n - 3L))
	X <- priv$create_design_matrix()
	ref <- lm.wfit(X, y, weights)
	fast_ols <- get("fast_ols_cpp", envir = asNamespace("EDI"))
	native_calls <- 0L
	local_mocked_bindings(fast_ols_cpp = function(...) {
		native_calls <<- native_calls + 1L
		fast_ols(...)
	}, .package = "EDI")

	got <- inf$compute_estimate_with_bootstrap_weights(weights, estimate_only = TRUE)

	expect_lt(sum(weights > 0), ncol(X))
	expect_true(is.finite(coef(ref)[2L]))
	expect_equal(got, unname(coef(ref)[2L]), tolerance = 1e-10)
	expect_equal(native_calls, 0L)
})
