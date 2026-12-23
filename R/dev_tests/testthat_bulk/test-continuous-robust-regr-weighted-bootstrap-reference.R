library(testthat)
library(EDI)

# InferenceContinRobustRegr (native C++ backend; its MASS::rlm engine was removed by
# DECISION-v1.1.0-TODO-321): point estimates against MASS::rlm called directly (golden), and the
# documented weighted-bootstrap reproduction of rlm's wt.method = "inv.var" scheme.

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

test_that("weighted-bootstrap refit reproduces rlm's sqrt(weight)-transform scheme", {
	f <- make_robust_regr_fixture()
	inf <- InferenceContinRobustRegr$new(f$des, method = "MM")
	install_bayesian_bootstrap_context(inf)

	set.seed(7)
	wts <- runif(length(f$w), 0.5, 1.5)
	est_w <- inf$compute_estimate_with_bootstrap_weights(wts)

	# Independent reference: the documented behaviour is "pre-multiply X and y
	# by sqrt(weight) and run unweighted M-estimation" -- reproduce that with
	# MASS::rlm (a different M-estimator implementation) on the transformed data.
	sw <- sqrt(wts)
	ref <- suppressWarnings(MASS::rlm(x = f$X * sw, y = f$y * sw, method = "MM"))
	# Two independent MM-estimator implementations (this package's C++ IRLS vs
	# MASS::rlm) on the same transformed data: genuinely different optimizers.
	expect_equal(est_w, unname(coef(ref)[2]), tolerance = 0.05)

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

test_that("asymptotic CI/p-value use the documented Wald normal-theory contract with n-p df", {
	f <- make_robust_regr_fixture()
	inf <- InferenceContinRobustRegr$new(f$des, method = "MM")
	ci <- edi_result_strip(inf$compute_ci(alpha = 0.05, procedure = edi_wald()))
	est <- inf$compute_estimate()
	se <- inf$.__enclos_env__$private$cached_values$s_beta_hat_T
	expect_true(is.finite(se) && se > 0)
	df <- nrow(f$X) - ncol(f$X)
	tcrit <- qt(0.975, df)
	expect_equal(unname(ci), c(est - tcrit * se, est + tcrit * se), tolerance = 1e-6)

	pval <- edi_result_strip(inf$compute_pval(delta = 0, procedure = edi_wald()))
	expect_equal(pval, 2 * pt(-abs(est / se), df), tolerance = 1e-6)
})
