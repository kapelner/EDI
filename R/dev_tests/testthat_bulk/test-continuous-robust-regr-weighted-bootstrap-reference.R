library(testthat)
library(EDI)

# InferenceContinRobustRegr (native C++ backend; its MASS::rlm engine was removed by
# DECISION-v1.1.0-TODO-321): point estimates against MASS::rlm called directly (golden), and the
# weighted-bootstrap refit, whose weights are row multiplicities (rlm's wt.method = "case").

make_robust_regr_fixture <- function(seed = 42, n = 80L) {
	set.seed(seed)
	des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "continuous")
	x1 <- rnorm(n)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = x1[i]))
	w <- des$get_w()
	y <- 2 + 1.5 * w + 0.7 * x1 + rnorm(n, sd = 1)
	y[1:3] <- y[1:3] + 20  # heavy-tailed outliers motivate the robust fit
	des$add_all_subject_responses(y)
	list(des = des, w = w, x1 = x1, y = y, X = cbind(1, treatment = w, x1 = x1))
}

install_bayesian_bootstrap_context <- function(inf) {
	priv <- inf$.__enclos_env__$private
	priv$current_bayesian_bootstrap_context <- priv$build_bayesian_bootstrap_context()
	invisible(inf)
}

test_that("native point estimate agrees with MASS::rlm (golden) for MM and M", {
	f <- make_robust_regr_fixture()
	est_mm <- InferenceContinRobustRegr$new(f$des, method = "MM")$compute_estimate()
	ref_mm <- suppressWarnings(MASS::rlm(x = f$X, y = f$y, method = "MM"))
	# Two MM implementations with different S-estimator searches: agree to the search, not to rounding.
	expect_equal(est_mm, unname(coef(ref_mm)[2]), tolerance = 1e-2)
	est_m <- InferenceContinRobustRegr$new(f$des, method = "M")$compute_estimate()
	expect_true(is.finite(est_m))
	ref_m <- suppressWarnings(MASS::rlm(x = f$X, y = f$y, method = "M", init = "ls"))
	expect_equal(est_m, unname(coef(ref_m)[2]), tolerance = 1e-3)
})

test_that("weighted-bootstrap refit matches rlm's case-weight fit", {
	f <- make_robust_regr_fixture()
	inf <- InferenceContinRobustRegr$new(f$des, method = "M")
	install_bayesian_bootstrap_context(inf)

	set.seed(7)
	wts <- runif(length(f$w), 0.5, 1.5)
	est_w <- inf$compute_estimate_with_bootstrap_weights(wts)

	# v1.0.7-TODO-184: bootstrap weights say how often a row counts, so the reference is rlm's wt.method =
	# "case" ("M"; for "MM" rlm leaves its S step unweighted, so that case is checked by row replication).
	ref <- suppressWarnings(MASS::rlm(x = f$X, y = f$y, weights = wts / mean(wts), wt.method = "case",
		method = "M", maxit = 200, acc = 1e-10))
	expect_equal(est_w, unname(coef(ref)[2]), tolerance = 1e-5)

	inf_mm <- InferenceContinRobustRegr$new(f$des, method = "MM")
	install_bayesian_bootstrap_context(inf_mm)
	k <- sample(rep_len(c(0, 2, 1, 1), length(f$w))) # mean one when 4 divides n
	stopifnot(mean(k) == 1)
	idx <- rep(seq_along(k), k)
	rep_fit <- fast_robust_regression_cpp(f$X[idx, ], f$y[idx], method = "MM", estimate_only = TRUE)
	est_k <- inf_mm$compute_estimate_with_bootstrap_weights(k)
	expect_equal(est_k, as.numeric(rep_fit$coefficients)[2], tolerance = 1e-5)

	# This variant is documented as estimate-only by construction: SE/df stay NA.
	priv <- inf$.__enclos_env__$private
	expect_true(is.na(priv$weighted_refit_se()))
	expect_true(is.na(priv$last_weighted_refit$df))
})

test_that("unit bootstrap weights reproduce the unweighted estimate", {
	f <- make_robust_regr_fixture()
	inf <- InferenceContinRobustRegr$new(f$des, method = "MM")
	unweighted_est <- inf$compute_estimate()
	install_bayesian_bootstrap_context(inf)
	unit_est <- inf$compute_estimate_with_bootstrap_weights(rep(1, length(f$w)))
	expect_equal(unit_est, unweighted_est, tolerance = 1e-6)
})

test_that("the default Wald CI and p-value are the HC1 M-estimator sandwich with the normal reference", {
	f <- make_robust_regr_fixture()
	inf <- InferenceContinRobustRegr$new(f$des, method = "MM")
	ci <- as.numeric(inf$compute_ci(alpha = 0.05, procedure = edi_wald()))
	pval <- as.numeric(inf$compute_pval(delta = 0, procedure = edi_wald()))

	# DECISION-v1.1.0-TODO-294 (b) made a robust SE the Wald default (it was the class's own SE with t(n - p)); the bread
	# has the signed psi' (DECISION-v1.1.0-TODO-294aa). Reference: that sandwich built by hand on a MASS::rlm fit.
	n <- nrow(f$X)
	fit <- MASS::rlm(f$X, f$y, method = "MM", maxit = 200, acc = 1e-10)
	u <- as.numeric(f$y - f$X %*% coef(fit)) / fit$s
	psi <- u * MASS::psi.bisquare(u, c = 4.685)
	bread <- solve(crossprod(f$X, MASS::psi.bisquare(u, c = 4.685, deriv = 1) * f$X))
	se <- fit$s * sqrt((bread %*% crossprod(f$X, psi^2 * f$X) %*% bread)[2, 2] * n / (n - ncol(f$X)))
	est <- unname(coef(fit)[2])
	expect_equal(ci, est + c(-1, 1) * qnorm(0.975) * se, tolerance = 1e-4)
	expect_equal(log(pval), log(2) + pnorm(-abs(est / se), log.p = TRUE), tolerance = 1e-4)
})
