library(testthat)
library(EDI)

# InferencePropQuantileRegr (inference_proportion_quantile_regr.R) was previously only
# smoke-tested for randomization-CI finiteness (test-ci-rand.R): no assertion ever checked
# the point estimate, SE, asymptotic CI or p-value against an independent quantreg reference
# on the logit-transformed scale, and compute_estimate_with_bootstrap_weights() was never
# called at all (grepped testthat/testthat_bulk for InferencePropQuantileRegr; only the rand-CI
# smoke test and a constructor-validation test found).

make_prop_quantile_design <- function(y, x1, w) {
	n <- length(y)
	des <- DesignFixediBCRD$new(n = n, response_type = "proportion", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = x1))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	des
}

prop_quantile_fixture <- function(seed = 20260918L, n = 40L) {
	set.seed(seed)
	x1 <- rnorm(n)
	w <- rep(0:1, n / 2L)
	mu <- plogis(-0.3 + 0.9 * w + 0.4 * x1)
	y <- rbeta(n, shape1 = mu * 8, shape2 = (1 - mu) * 8)
	list(des = make_prop_quantile_design(y, x1, w), y = y, x1 = x1, w = w)
}

test_that("compute_estimate/SE/CI/p-value match an independent quantreg::rq fit on logit(y) exactly", {
	skip_if_not_installed("quantreg")
	f <- prop_quantile_fixture()
	inf <- InferencePropQuantileRegr$new(f$des, model_formula = ~x1, tau = 0.5, verbose = FALSE)

	est <- inf$compute_estimate()
	ci <- inf$compute_ci(alpha = 0.1, procedure = edi_wald())
	pval <- edi_result_strip(inf$compute_pval(procedure = edi_wald()))

	y <- f$y; w <- f$w; x1 <- f$x1
	y_logit <- log(y / (1 - y))
	ref <- suppressWarnings(quantreg::rq(y_logit ~ w + x1, tau = 0.5, method = "fn"))
	ref_summ <- suppressWarnings(summary(ref, se = "nid"))
	ref_row <- ref_summ$coefficients["w", ]

	expect_equal(est, unname(coef(ref)["w"]), tolerance = 1e-8)
	expect_equal(unname(pval), unname(ref_row["Pr(>|t|)"]), tolerance = 1e-8)

	df <- length(f$y) - 3L
	crit <- qt(1 - 0.1 / 2, df)
	se <- unname(ref_row["Std. Error"])
	expect_equal(as.numeric(ci), c(est - crit * se, est + crit * se), tolerance = 1e-8)

	# estimate_only=TRUE skips SE/CI machinery but returns the identical point estimate
	inf2 <- InferencePropQuantileRegr$new(f$des, model_formula = ~x1, tau = 0.5, verbose = FALSE)
	expect_equal(inf2$compute_estimate(estimate_only = TRUE), est, tolerance = 1e-8)
})

test_that("compute_estimate_with_bootstrap_weights matches an independent weighted quantreg::rq fit on logit(y)", {
	skip_if_not_installed("quantreg")
	f <- prop_quantile_fixture()
	inf <- InferencePropQuantileRegr$new(f$des, model_formula = ~x1, tau = 0.5, verbose = FALSE)
	private <- inf$.__enclos_env__$private
	private$current_bayesian_bootstrap_context <- private$build_bayesian_bootstrap_context()

	set.seed(20260918L + 1L)
	y <- f$y; w <- f$w; x1 <- f$x1
	y_logit <- log(y / (1 - y))
	wts <- sample(c(0.5, 1, 1.5), length(y), replace = TRUE)

	actual_est <- inf$compute_estimate_with_bootstrap_weights(wts)
	ref_w <- suppressWarnings(quantreg::rq(y_logit ~ w + x1, tau = 0.5, weights = wts, method = "fn"))
	expect_equal(actual_est, unname(coef(ref_w)["w"]), tolerance = 1e-6)

	# estimate_only=FALSE additionally populates a weighted-fit SE matching the independent reference
	actual_est_full <- inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = FALSE)
	se_actual <- private$last_weighted_refit$s_beta_hat_T
	# v1.0.7-TODO-184: a bootstrap draw's weights are multiplicities, so the meat is tau (1 - tau) sum_i w_i x_i x_i'
	# (summary.rq() squares them, as sampling weights); the density bread is summary.rq()'s own.
	ref_w_summ <- suppressWarnings(summary(ref_w, se = "nid", covariance = TRUE))
	X_ref <- cbind(1, w, x1)
	ref_cov <- 0.25 * mean(wts) * ref_w_summ$Hinv %*% crossprod(X_ref * sqrt(wts)) %*% ref_w_summ$Hinv
	expect_equal(actual_est_full, actual_est, tolerance = 1e-6)
	expect_equal(se_actual, sqrt(ref_cov[2L, 2L]), tolerance = 1e-6)

	# Unit weights reproduce the ordinary estimate with the same solver.
	ref_fn <- suppressWarnings(quantreg::rq(y_logit ~ w + x1, tau = 0.5, method = "fn"))
	est_unit <- inf$compute_estimate_with_bootstrap_weights(rep(1, length(y)))
	expect_equal(est_unit, inf$compute_estimate(), tolerance = 1e-8)
	expect_equal(inf$compute_estimate(estimate_only = TRUE), unname(coef(ref_fn)["w"]), tolerance = 1e-8)
})

test_that("rank-deficient covariates are dropped before fitting, matching a manually-reduced quantreg fit", {
	skip_if_not_installed("quantreg")
	set.seed(20260918L + 2L)
	n <- 20L
	x1 <- rnorm(n)
	x2 <- 2 * x1 # exactly collinear with x1
	w <- rep(0:1, n / 2L)
	mu <- plogis(-0.2 + 0.8 * w + 0.3 * x1)
	y <- rbeta(n, shape1 = mu * 8, shape2 = (1 - mu) * 8)
	des <- DesignFixediBCRD$new(n = n, response_type = "proportion", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = x1, x2 = x2))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)

	inf <- InferencePropQuantileRegr$new(des, model_formula = ~ x1 + x2, tau = 0.5, verbose = FALSE)
	est <- inf$compute_estimate()

	y_logit <- log(y / (1 - y))
	ref <- suppressWarnings(quantreg::rq(y_logit ~ w + x1, tau = 0.5, method = "fn")) # x2 manually dropped
	expect_equal(est, unname(coef(ref)["w"]), tolerance = 1e-6)
})

test_that("too few residual degrees of freedom is reported as a clean NA, not an error", {
	skip_if_not_installed("quantreg")
	des <- DesignFixediBCRD$new(n = 3L, response_type = "proportion", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = c(0.1, 0.2, 0.3)))
	des$overwrite_all_subject_assignments(c(0, 1, 0))
	des$add_all_subject_responses(c(0.2, 0.5, 0.8))
	inf <- InferencePropQuantileRegr$new(des, model_formula = ~x1, tau = 0.5, verbose = FALSE)
	expect_true(is.na(inf$compute_estimate()))
	expect_true(all(is.na(inf$compute_ci(procedure = edi_wald()))))
	expect_true(is.na(inf$compute_pval(procedure = edi_wald())))
})

test_that("tau must lie strictly inside (0, 1)", {
	skip_if_not_installed("quantreg")
	f <- prop_quantile_fixture()
	expect_error(InferencePropQuantileRegr$new(f$des, tau = 0, verbose = FALSE), "tau")
	expect_error(InferencePropQuantileRegr$new(f$des, tau = 1, verbose = FALSE), "tau")
})

# docs-claims audit, finding docs-claims-d0ce3c5ff (inference_proportion_quantile_regr.R:101): the
# quantreg fit-failure branch of compute_estimate() (fit_quantile_model() returning NULL) gives NA_real_,
# for both the estimate-only rq.fit() call and the full rq() call, and the asymptotic CI/p-value are NA.
test_that("a failing quantreg fit gives NA_real_ estimate, NA asymptotic CI and NA p-value", {
	skip_if_not_installed("quantreg")
	f <- prop_quantile_fixture()
	ok <- InferencePropQuantileRegr$new(f$des, tau = 0.5, verbose = FALSE)$compute_estimate()
	expect_true(is.finite(ok))
	with_mocked_bindings(
		rq = function(...) stop("mocked rq failure"),
		rq.fit = function(...) stop("mocked rq.fit failure"),
		.package = "quantreg",
		code = {
			inf <- InferencePropQuantileRegr$new(f$des, tau = 0.5, verbose = FALSE)
			est <- inf$compute_estimate()
			ci <- inf$compute_ci(procedure = edi_wald())
			pval <- inf$compute_pval(procedure = edi_wald())
			inf_eo <- InferencePropQuantileRegr$new(f$des, tau = 0.5, verbose = FALSE)
			est_eo <- inf_eo$compute_estimate(estimate_only = TRUE)
		}
	)
	expect_identical(est, NA_real_)
	expect_identical(est_eo, NA_real_)
	expect_length(ci, 2L)
	expect_true(all(is.na(ci)))
	expect_true(is.na(pval))
})

# docs-claims audit, finding docs-claims-d0ce3c5ff (inference_proportion_quantile_regr.R:27): only
# uncensored responses are supported, checked by assertNoCensoring() at construction. A proportion
# design cannot record a censored response at all, so the constructor check is reached by making the
# design report censoring.
test_that("censored responses are rejected: by the proportion design API and by the constructor check", {
	skip_if_not_installed("quantreg")
	d <- DesignFixediBCRD$new(n = 4L, response_type = "proportion", verbose = FALSE)
	d$add_all_subjects_to_experiment(data.frame(x1 = 1:4))
	d$overwrite_all_subject_assignments(c(0, 1, 0, 1))
	expect_error(
		d$add_all_subject_responses(ys = c(NA, 0.2, 0.3, 0.4), y_Ls = c(0.1, NA, NA, NA), y_Rs = c(0.5, NA, NA, NA)),
		"censored observations are only available for survival"
	)

	f <- prop_quantile_fixture()
	unlockBinding("any_censoring", f$des)
	f$des$any_censoring <- function() TRUE
	expect_error(InferencePropQuantileRegr$new(f$des, verbose = FALSE), "only available for uncensored responses")
})


test_that("weighted refits use each quantile class's configured solver", {
	skip_if_not_installed("quantreg")
	f <- prop_quantile_fixture()
	cont_des <- DesignFixediBCRD$new(n = length(f$y), response_type = "continuous")
	cont_des$add_all_subjects_to_experiment(data.frame(x1 = f$x1))
	cont_des$overwrite_all_subject_assignments(f$w)
	cont_des$add_all_subject_responses(qlogis(f$y))
	wfit <- quantreg::rq.wfit
	methods_used <- character()
	local_mocked_bindings(rq.wfit = function(x, y, tau, weights, method, ...) {
		methods_used <<- c(methods_used, method)
		wfit(x, y, tau, weights, method, ...)
	}, .package = "quantreg")
	wts <- rep(1, length(f$y))
	prop <- InferencePropQuantileRegr$new(f$des, model_formula = ~x1)
	cont <- InferenceContinQuantileRegr$new(cont_des, model_formula = ~x1)
	for (inf in list(prop, cont)) {
		p <- inf$.__enclos_env__$private
		p$current_bayesian_bootstrap_context <- p$build_bayesian_bootstrap_context()
	}
	expect_true(is.finite(prop$compute_estimate_with_bootstrap_weights(wts)))
	expect_true(is.finite(cont$compute_estimate_with_bootstrap_weights(wts)))
	expect_identical(methods_used, c("fn", "br"))
})
