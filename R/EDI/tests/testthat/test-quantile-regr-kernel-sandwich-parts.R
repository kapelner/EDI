# v1.1.0-TODO-294 TODO-23 (plan new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md):
# quantile regression's sandwich pieces in C++. quantile_regr_sandwich_parts_cpp() returns, at given
# coefficients, the Powell kernel-density bread (Gaussian kernel = quantreg's se = "ker", or the
# uniform kernel), the Hall-Sheather / Bofinger bandwidth and the subgradient scores
# x_i (tau - 1{r_i < 0}). Checked here: the unit-level sandwich equals
# quantreg::summary.rq(se = "ker") for both bandwidths (unweighted and weighted); the scores equal
# the subgradient formula; the shared engine's CR0 on the pieces equals an R reference coded from
# Parente & Santos Silva (2016); and the quantile classes reach the pieces from their own fits.

qs_data = function(n = 80L, seed = 11L) {
	set.seed(seed)
	x1 = rnorm(n)
	x2 = runif(n)
	w = rbinom(n, 1, 0.5)
	y = 1 + 0.5 * w + 0.8 * x1 - 0.4 * x2 + (1 + 0.6 * abs(x1)) * rnorm(n)
	X = cbind("(Intercept)" = 1, treatment = w, x1 = x1, x2 = x2)
	list(X = X, y = y, n = n)
}

# R references, coded from quantreg::summary.rq / bandwidth.rq and from Parente & Santos Silva
# (2016): A = sum_i f_i x_i x_i' with f_i = K(u_i / c) / c, c = (qnorm(tau + h) - qnorm(tau - h)) *
# min(sd(u), IQR(u) / 1.34); cluster meat sum_g S_g S_g', S_g = sum_{i in g} x_i psi_tau(u_i).
qs_ref_bandwidth = function(u, tau, hs) {
	h = quantreg::bandwidth.rq(tau, length(u), hs = hs)
	while ((tau - h < 0) || (tau + h > 1)) h = h / 2
	list(h_tau = h, c = (qnorm(tau + h) - qnorm(tau - h)) * min(sqrt(var(u)), (quantile(u, 0.75) - quantile(u, 0.25)) / 1.34))
}
qs_ref_scores = function(X, r, tau, w = rep(1, length(r))) {
	neg = (r < 0) & (abs(w * r) > sqrt(.Machine$double.eps))
	(w * X) * (tau - as.numeric(neg))
}
qs_ref_bread = function(X, u, c, kernel) {
	f = if (kernel == "gaussian") dnorm(u / c) / c else (abs(u / c) <= 1) / (2 * c)
	unname(solve(crossprod(X, f * X)))
}
qs_ref_pss_cluster_vcov = function(X, y, beta, tau, cl, hs, kernel) {
	n = nrow(X)
	u = c(y - X %*% beta)
	bw = qs_ref_bandwidth(u, tau, hs)
	f = if (kernel == "gaussian") dnorm(u / bw$c) / bw$c else (abs(u) <= bw$c) / (2 * bw$c)
	A_hat = crossprod(X, f * X) / n                      # P&SS (2016) A_hat
	psi = tau - as.numeric(u < 0 & abs(u) > sqrt(.Machine$double.eps))
	S = rowsum(X * psi, cl)                              # cluster score sums
	B_hat = crossprod(S) / n                             # P&SS (2016) B_hat
	solve(A_hat) %*% B_hat %*% solve(A_hat) / n
}

test_that("the Gaussian-kernel sandwich equals summary.rq(se = 'ker') for both bandwidths and several tau", {
	skip_if_not_installed("quantreg")
	d = qs_data()
	for (tau in c(0.25, 0.5, 0.7)) {
		fit = quantreg::rq(d$y ~ d$X - 1, tau = tau)
		b = as.numeric(coef(fit))
		for (hs in c(TRUE, FALSE)) {
			ref = summary(fit, se = "ker", hs = hs, covariance = TRUE)$cov
			parts = quantile_regr_sandwich_parts_cpp(d$X, d$y, b, tau, hs = hs)
			info = sprintf("tau = %s, hs = %s", tau, hs)
			expect_true(parts$available, info = info)
			expect_equal(parts$vcov_ker, unname(ref), tolerance = 1e-8, info = info)
			# The same matrix from the returned pieces: bread * tau(1 - tau) X'X * bread.
			expect_equal(parts$bread %*% (tau * (1 - tau) * crossprod(d$X)) %*% parts$bread, unname(ref),
				tolerance = 1e-8, info = info)
			bw = qs_ref_bandwidth(c(d$y - d$X %*% b), tau, hs)
			expect_equal(parts$bandwidth_tau, bw$h_tau, tolerance = 1e-12, info = info)
			expect_equal(parts$bandwidth, unname(bw$c), tolerance = 1e-12, info = info)
			expect_equal(parts$bread, qs_ref_bread(d$X, c(d$y - d$X %*% b), bw$c, "gaussian"), tolerance = 1e-8, info = info)
		}
	}
})

test_that("Hall-Sheather and Bofinger bandwidths differ and match quantreg::bandwidth.rq", {
	skip_if_not_installed("quantreg")
	d = qs_data(n = 200L, seed = 3L)
	fit = suppressWarnings(quantreg::rq(d$y ~ d$X - 1, tau = 0.5))  # "Solution may be nonunique"
	p_hs = quantile_regr_sandwich_parts_cpp(d$X, d$y, as.numeric(coef(fit)), 0.5, hs = TRUE)
	p_bo = quantile_regr_sandwich_parts_cpp(d$X, d$y, as.numeric(coef(fit)), 0.5, hs = FALSE)
	expect_equal(p_hs$bandwidth_tau, quantreg::bandwidth.rq(0.5, 200, hs = TRUE), tolerance = 1e-12)
	expect_equal(p_bo$bandwidth_tau, quantreg::bandwidth.rq(0.5, 200, hs = FALSE), tolerance = 1e-12)
	expect_gt(abs(p_hs$bandwidth - p_bo$bandwidth), 1e-3)
	# An extreme tau with a small n halves the bandwidth until (tau - h, tau + h) is inside (0, 1).
	d2 = qs_data(n = 30L, seed = 5L)
	fit2 = suppressWarnings(quantreg::rq(d2$y ~ d2$X - 1, tau = 0.05))  # "Solution may be nonunique"
	p2 = quantile_regr_sandwich_parts_cpp(d2$X, d2$y, as.numeric(coef(fit2)), 0.05, hs = TRUE)
	expect_equal(p2$vcov_ker, unname(summary(fit2, se = "ker", hs = TRUE, covariance = TRUE)$cov), tolerance = 1e-8)
	expect_lt(p2$bandwidth_tau, quantreg::bandwidth.rq(0.05, 30, hs = TRUE))
})

test_that("the weighted fit's sandwich equals summary.rq(se = 'ker') on rq(weights = )", {
	skip_if_not_installed("quantreg")
	d = qs_data(n = 70L, seed = 21L)
	set.seed(9)
	wt = rexp(d$n)
	for (hs in c(TRUE, FALSE)) {
		fit = quantreg::rq(d$y ~ d$X - 1, tau = 0.4, weights = wt)
		ref = summary(fit, se = "ker", hs = hs, covariance = TRUE)$cov
		parts = quantile_regr_sandwich_parts_cpp(d$X, d$y, as.numeric(coef(fit)), 0.4, hs = hs, weights = wt)
		expect_equal(parts$vcov_ker, unname(ref), tolerance = 1e-8, info = paste("hs =", hs))
		r = c(d$y - d$X %*% coef(fit))
		expect_equal(parts$scores, unname(qs_ref_scores(d$X, r, 0.4, wt)), tolerance = 1e-14)
	}
})

test_that("the scores are x_i (tau - 1{r_i < 0}) at EDI's coefficients, interpolated points scored tau", {
	skip_if_not_installed("quantreg")
	d = qs_data()
	tau = 0.3
	fit = quantreg::rq(d$y ~ d$X - 1, tau = tau)
	b = as.numeric(coef(fit))
	parts = quantile_regr_sandwich_parts_cpp(d$X, d$y, b, tau)
	r = c(d$y - d$X %*% b)
	expect_equal(parts$residuals, r, tolerance = 1e-14)
	expect_equal(parts$scores, unname(qs_ref_scores(d$X, r, tau)), tolerance = 1e-14)
	# The simplex fit interpolates p observations; their nominally-zero residuals count as not negative.
	expect_equal(parts$n_zero_resid, ncol(d$X))
	zero = abs(r) <= sqrt(.Machine$double.eps)
	expect_equal(parts$scores[zero, , drop = FALSE], tau * unname(d$X[zero, , drop = FALSE]), tolerance = 1e-14)
	# Away from a solution every unit has a strictly signed residual: plain formula.
	b2 = b + c(0.01, -0.02, 0.015, 0.005)
	r2 = c(d$y - d$X %*% b2)
	p2 = quantile_regr_sandwich_parts_cpp(d$X, d$y, b2, tau)
	expect_equal(p2$n_zero_resid, 0L)
	expect_equal(p2$scores, unname(d$X * (tau - (r2 < 0))), tolerance = 1e-14)
	# Unit-level score sandwich: the engine's HC0 on the pieces is bread (S'S) bread.
	hc0 = hc_meat_cpp(scores = parts$scores, resid = NULL, Xw = NULL, bread = parts$bread, type = "HC0")
	expect_equal(hc0$vcov, parts$bread %*% crossprod(parts$scores) %*% parts$bread, tolerance = 1e-12)
})

test_that("the engine's CR0 on the pieces equals the Parente-Santos Silva (2016) cluster sandwich", {
	skip_if_not_installed("quantreg")
	d = qs_data(n = 90L, seed = 17L)
	set.seed(4)
	sizes = c(3, 5, 7, 9, 11, 13, 15, 27)                 # G = 8, unequal
	cl = sample(rep(seq_along(sizes), sizes))
	for (tau in c(0.25, 0.5)) for (hs in c(TRUE, FALSE)) for (kernel in c("gaussian", "uniform")) {
		fit = quantreg::rq(d$y ~ d$X - 1, tau = tau)
		b = as.numeric(coef(fit))
		parts = quantile_regr_sandwich_parts_cpp(d$X, d$y, b, tau, hs = hs, kernel = kernel)
		info = sprintf("tau = %s, hs = %s, kernel = %s", tau, hs, kernel)
		expect_true(parts$available, info = info)
		ref = qs_ref_pss_cluster_vcov(d$X, d$y, b, tau, cl, hs, kernel)
		cr0 = hc_meat_cpp(scores = parts$scores, resid = NULL, Xw = NULL, bread = parts$bread,
			type = "CR0", cluster_ids = cl)
		expect_equal(cr0$n_clusters, length(sizes), info = info)
		expect_equal(cr0$vcov, unname(ref), tolerance = 1e-8, info = info)
		# Summing the scores by cluster by hand gives the same matrix.
		S = rowsum(parts$scores, cl)
		expect_equal(parts$bread %*% crossprod(S) %*% parts$bread, unname(ref), tolerance = 1e-8, info = info)
	}
})

test_that("unusable inputs come back unavailable with a reason, never an error", {
	d = qs_data(n = 20L)
	expect_identical(quantile_regr_sandwich_parts_cpp(d$X[1:4, ], d$y[1:4], rep(0, 4), 0.5)$reason,
		"no_residual_degrees_of_freedom")
	expect_identical(quantile_regr_sandwich_parts_cpp(d$X, rep(1, 20), c(1, 0, 0, 0), 0.5)$reason,
		"zero_residual_spread")
	expect_identical(quantile_regr_sandwich_parts_cpp(d$X, d$y, rep(0, 4), 0.5, weights = -rep(1, 20))$reason,
		"invalid_weights")
	expect_error(quantile_regr_sandwich_parts_cpp(d$X, d$y, rep(0, 4), 0.5, kernel = "epanechnikov"), "kernel")
})

# lambda = 1e-6: a KK design that forms no pairs (NULL: the default rule, which does).
qs_design = function(response_type, kk = FALSE, n = 60L, seed = 2L, lambda = NULL) {
	set.seed(seed)
	des = if (kk) DesignSeqOneByOneKK14$new(n = n, response_type = response_type, lambda = lambda, verbose = FALSE)
		else DesignSeqOneByOneBernoulli$new(n = n, response_type = response_type)
	for (i in seq_len(n)) {
		w = des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
		eta = 0.3 * w + rnorm(1)
		des$add_one_subject_response(i, if (response_type == "continuous") eta else plogis(eta))
	}
	des
}

test_that("the quantile classes reach the pieces from their own fit, matching summary.rq(se = 'ker')", {
	skip_if_not_installed("quantreg")
	# The KK classes run at tau = 0.5 with matched pairs and at tau = 0.4 without (v1.0.7-TODO-286: tau != 0.5 is refused
	# with pairs).
	cases = list(
		list(nm = "InferenceContinQuantileRegr", tau = 0.4), list(nm = "InferencePropQuantileRegr", tau = 0.4),
		list(nm = "InferenceContinKKQuantileRegrOneLik", tau = 0.5), list(nm = "InferencePropKKQuantileRegrOneLik", tau = 0.5),
		list(nm = "InferenceContinKKQuantileRegrOneLik", tau = 0.4, lambda = 1e-6),
		list(nm = "InferencePropKKQuantileRegrOneLik", tau = 0.4, lambda = 1e-6))
	for (case in cases) {
		nm = case$nm
		tau = case$tau
		rt = if (grepl("^InferenceProp", nm)) "proportion" else "continuous"
		inf = get(nm)$new(qs_design(rt, kk = grepl("KK", nm), lambda = case$lambda), tau = tau, verbose = FALSE)
		priv = inf$.__enclos_env__$private
		se_before = priv$get_standard_error()   # fits; the class's own SE path is untouched
		expect_true(is.finite(se_before), info = nm)
		beta_hat = inf$compute_estimate()
		for (hs in c(TRUE, FALSE)) {
			parts = edi_quantile_regr_sandwich_parts(priv, hs = hs)
			info = sprintf("%s, tau = %s, hs = %s", nm, tau, hs)
			expect_true(isTRUE(parts$available), info = info)
			expect_equal(unname(parts$coefficients[parts$j_treat]), beta_hat, tolerance = 1e-12, info = info)
			# quantreg's kernel covariance on the same rows, evaluated at EDI's coefficients (summary.rq(se =
			# "ker") recomputes the residuals from coef(object), so a nonunique simplex solution cannot differ).
			X = parts$X
			y = parts$residuals + c(X %*% parts$coefficients)
			fit = suppressWarnings(quantreg::rq(y ~ X - 1, tau = tau))
			fit$coefficients[] = unname(parts$coefficients)
			ref = summary(fit, se = "ker", hs = hs, covariance = TRUE)$cov
			expect_equal(unname(parts$vcov_ker), unname(ref), tolerance = 1e-8, info = info)
			expect_equal(unname(parts$scores), unname(qs_ref_scores(X, parts$residuals, tau)), tolerance = 1e-14, info = info)
			expect_identical(colnames(parts$bread), colnames(X), info = info)
		}
		# The class's reported SE and CI are unchanged by recording the fit.
		expect_identical(priv$get_standard_error(), se_before, info = nm)
	}
})

test_that("no cached fit gives NULL", {
	priv = new.env()
	priv$cached_values = list()
	priv$tau = 0.5
	expect_null(edi_quantile_regr_sandwich_parts(priv))
})
