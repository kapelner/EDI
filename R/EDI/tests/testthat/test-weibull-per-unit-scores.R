# v1.1.0-TODO-294 plan TODO-20 (hc_sandwich_standard_errors_all_classes.md): the Weibull AFT per-unit scores in C++,
# get_weibull_regression_score_contributions_cpp() (exact / right-censored) and
# get_weibull_regression_general_score_contributions_cpp() (exact, right-, left- and interval-censored), shared by
# SurvivalWeibullRegr and SurvivalKKWeibullMarginal (which used to build them in R).
#
# Checked against: numDeriv::jacobian of the per-unit log-likelihood (parameters [beta, log sigma], survreg's
# log-scale parameterization); colSums against the existing total score functions; sandwich::estfun() and
# sandwich::sandwich() on the matching survival::survreg(dist = "weibull") fit; and the KK marginal class's
# cluster-robust SE against the R score formula it used before the move (unchanged to 1e-10).

edi_ns = asNamespace("EDI")
K = function(name) get(name, envir = edi_ns, inherits = FALSE)

# Per-unit Weibull AFT log-likelihood. Exact: log f(y) = w - log sigma - log y - e^w; right-censored: -e^w;
# censored on [y_L, y_R]: log(S(y_L) - S(y_R)), S(t) = exp(-exp((log t - eta) / sigma)), S(0) = 1, S(Inf) = 0.
weibull_unit_ll_general = function(params, x, y, y_L, y_R) {
	p = length(x)
	eta = sum(x * params[seq_len(p)])
	sigma = exp(params[p + 1L])
	if (is.finite(y)) {
		w = (log(y) - eta) / sigma
		return(w - log(sigma) - log(y) - exp(w))
	}
	S = function(t) if (t <= 0) 1 else if (!is.finite(t)) 0 else exp(-exp((log(t) - eta) / sigma))
	log(S(y_L) - S(y_R))
}

make_weibull_data = function(n, seed) {
	set.seed(seed)
	X = cbind(`(Intercept)` = 1, treatment = rep(0:1, length.out = n), x1 = rnorm(n), x2 = runif(n, -1, 1))
	t_lat = exp(drop(X %*% c(0.4, 0.6, -0.3, 0.2)) + 0.7 * log(rexp(n)))
	cens = rexp(n, 0.25)
	list(X = X, y = pmin(t_lat, cens), dead = as.numeric(t_lat <= cens))
}

test_that("exact / right-censored Weibull per-unit scores equal the numDeriv jacobian and sum to the total score", {
	skip_if_not_installed("numDeriv")
	d = make_weibull_data(70L, 2026)
	fit = K("fast_weibull_regression_cpp")(d$X, d$y, d$dead)
	expect_true(isTRUE(fit$converged))
	at_mle = as.numeric(fit$params)
	off_mle = at_mle + c(0.1, -0.2, 0.05, 0.15, -0.1)
	for (params in list(at_mle, off_mle)) {
		U = K("get_weibull_regression_score_contributions_cpp")(d$X, d$y, d$dead, params)
		expect_equal(dim(U), c(nrow(d$X), ncol(d$X) + 1L))
		J = t(vapply(seq_len(nrow(d$X)), function(i) {
			yi = if (d$dead[i] == 1) d$y[i] else NA_real_
			numDeriv::jacobian(function(th) weibull_unit_ll_general(th, d$X[i, ], yi, d$y[i], Inf), params)[1, ]
		}, numeric(length(params))))
		expect_equal(unname(U), unname(J), tolerance = 1e-8)
		expect_equal(colSums(U), as.numeric(K("get_weibull_regression_score_cpp")(d$X, d$y, d$dead, params)), tolerance = 1e-8)
	}
	# At the MLE the scores sum to (numerically) zero.
	U = K("get_weibull_regression_score_contributions_cpp")(d$X, d$y, d$dead, at_mle)
	expect_lt(max(abs(colSums(U))), 1e-5)
})

test_that("Weibull per-unit scores equal sandwich::estfun on survreg and give survreg's sandwich", {
	skip_if_not_installed("survival")
	skip_if_not_installed("sandwich")
	d = make_weibull_data(80L, 77)
	dat = data.frame(y = d$y, dead = d$dead, treatment = d$X[, "treatment"], x1 = d$X[, "x1"], x2 = d$X[, "x2"])
	fit_r = survival::survreg(survival::Surv(y, dead) ~ treatment + x1 + x2, data = dat, dist = "weibull")
	params_r = c(stats::coef(fit_r), log(fit_r$scale))
	U = K("get_weibull_regression_score_contributions_cpp")(d$X, d$y, d$dead, as.numeric(params_r))
	expect_equal(unname(U), unname(sandwich::estfun(fit_r)), tolerance = 1e-8)
	# HC0 through the sandwich engine (bread = inverse observed information at survreg's fit) = sandwich::sandwich().
	bread = solve(-K("get_weibull_regression_hessian_cpp")(d$X, d$y, d$dead, as.numeric(params_r)))
	V = K("hc_meat_cpp")(U, NULL, NULL, bread, "HC0")$vcov
	expect_equal(unname(V), unname(sandwich::sandwich(fit_r)), tolerance = 1e-7)
	# Cluster sandwich (CR0a) = survreg(cluster =, robust = TRUE).
	cl = rep(seq_len(40L), each = 2L)
	fit_cl = survival::survreg(survival::Surv(y, dead) ~ treatment + x1 + x2, data = cbind(dat, cl = cl),
		dist = "weibull", cluster = cl, robust = TRUE)
	V_cl = K("hc_meat_cpp")(U, NULL, NULL, bread, "CR0a", cluster_ids = cl)$vcov
	expect_equal(unname(V_cl), unname(stats::vcov(fit_cl)), tolerance = 1e-7)
})

test_that("general-censoring Weibull per-unit scores (left, right, interval, exact) match numDeriv, totals and estfun", {
	skip_if_not_installed("numDeriv")
	d = make_weibull_data(90L, 31)
	n = nrow(d$X)
	kind = rep(c("exact", "right", "left", "interval"), length.out = n)
	y = ifelse(kind == "exact", d$y, NA_real_)
	y_L = ifelse(kind == "exact", NA_real_, ifelse(kind == "left", 0, d$y * 0.7))
	y_R = ifelse(kind == "exact", NA_real_, ifelse(kind == "right", Inf, d$y * 1.6))
	fit = K("fast_weibull_regression_general_cpp")(d$X, y, y_L, y_R)
	expect_true(isTRUE(fit$converged))
	at_mle = as.numeric(fit$params)
	for (params in list(at_mle, at_mle + c(-0.1, 0.1, 0.2, -0.05, 0.1))) {
		U = K("get_weibull_regression_general_score_contributions_cpp")(d$X, y, y_L, y_R, params)
		J = t(vapply(seq_len(n), function(i) {
			numDeriv::jacobian(function(th) weibull_unit_ll_general(th, d$X[i, ], y[i], y_L[i], y_R[i]), params)[1, ]
		}, numeric(length(params))))
		expect_equal(unname(U), unname(J), tolerance = 1e-8)
		expect_equal(colSums(U), as.numeric(K("get_weibull_regression_general_score_cpp")(d$X, y, y_L, y_R, params)),
			tolerance = 1e-8)
	}
	if (requireNamespace("survival", quietly = TRUE) && requireNamespace("sandwich", quietly = TRUE)) {
		t1 = ifelse(kind == "exact", y, ifelse(kind == "left", NA_real_, y_L))
		t2 = ifelse(kind == "exact", y, ifelse(kind == "right", NA_real_, y_R))
		dat = data.frame(t1 = t1, t2 = t2, treatment = d$X[, "treatment"], x1 = d$X[, "x1"], x2 = d$X[, "x2"])
		fit_r = survival::survreg(survival::Surv(t1, t2, type = "interval2") ~ treatment + x1 + x2, data = dat,
			dist = "weibull")
		params_r = as.numeric(c(stats::coef(fit_r), log(fit_r$scale)))
		U = K("get_weibull_regression_general_score_contributions_cpp")(d$X, y, y_L, y_R, params_r)
		ef = unname(sandwich::estfun(fit_r))
		# sandwich::estfun() on an interval2 survreg (sandwich 3.1.1, survival 3.8) has the wrong sign in the
		# log(scale) column on the interval-censored rows (both bounds finite): that column does not sum to zero at
		# survreg's own MLE, while EDI's does and matches numDeriv above. Everything else agrees.
		interval_rows = kind == "interval"
		expect_equal(U[, -ncol(U)], ef[, -ncol(ef)], tolerance = 1e-7)
		expect_equal(U[!interval_rows, ncol(U)], ef[!interval_rows, ncol(ef)], tolerance = 1e-7)
		expect_equal(U[interval_rows, ncol(U)], -ef[interval_rows, ncol(ef)], tolerance = 1e-7)
		expect_lt(max(abs(colSums(U))), 1e-4)
		expect_gt(abs(sum(ef[, ncol(ef)])), 0.1)
	}
	# On exact / right-censored data the general scores equal the fast-path scores.
	y2 = ifelse(d$dead == 1, d$y, NA_real_)
	yL2 = ifelse(d$dead == 1, NA_real_, d$y)
	yR2 = ifelse(d$dead == 1, NA_real_, Inf)
	expect_equal(
		K("get_weibull_regression_general_score_contributions_cpp")(d$X, y2, yL2, yR2, at_mle),
		K("get_weibull_regression_score_contributions_cpp")(d$X, d$y, d$dead, at_mle),
		tolerance = 1e-12
	)
})

test_that("Weibull per-unit score exports reject mismatched inputs", {
	d = make_weibull_data(20L, 1)
	expect_error(K("get_weibull_regression_score_contributions_cpp")(d$X, d$y[-1], d$dead, rep(0, 5)), "one entry per row")
	expect_error(K("get_weibull_regression_score_contributions_cpp")(d$X, d$y, d$dead, rep(0, 4)), "length ncol")
	expect_error(K("get_weibull_regression_general_score_contributions_cpp")(d$X, d$y, d$y[-1], d$y, rep(0, 5)),
		"one entry per row")
})

test_that("KK marginal Weibull cluster-robust SE is unchanged by the move of its scores to C++", {
	skip_if_not_installed("survival")
	n = 60
	des = DesignSeqOneByOneKK14$new(n = n, response_type = "survival", verbose = FALSE)
	set.seed(5)
	for (i in 1:n) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
	w01 = as.numeric(des$get_w() == 1)
	y_lat = rexp(n) * exp(0.7 * w01 + rnorm(n, sd = 0.3))
	cens = as.numeric(stats::quantile(y_lat, 0.85))
	add_all_subject_responses_seq(des, pmin(y_lat, cens), deads = as.numeric(y_lat <= cens))
	inf = InferenceSurvivalKKWeibullMarginal$new(des, verbose = FALSE)
	ipriv = inf$.__enclos_env__$private
	X_full = cbind(`(Intercept)` = 1, treatment = ipriv$w, as.matrix(ipriv$get_X()))
	cl = ipriv$get_cluster_ids()
	mod = ipriv$fit_weibull_marginal_cpp(X_full, robust = TRUE, cluster_ids = cl)
	expect_true(is.finite(mod$se_T))
	# The R formula the class used before (exact / right-censored scores, rowsum of U %*% vcov, crossprod).
	params = as.numeric(mod$fit_obj$params)
	vc = mod$fit_obj$vcov
	p = ncol(X_full)
	sigma = exp(params[p + 1L])
	w_vec = (log(ipriv$y) - drop(X_full %*% params[seq_len(p)])) / sigma
	resid_vec = exp(w_vec) - ipriv$dead
	U_old = cbind(X_full * (resid_vec / sigma), w_vec * resid_vec - ipriv$dead)
	D_c = rowsum(U_old %*% vc, group = as.integer(cl))
	se_old = sqrt(crossprod(D_c)[2L, 2L])
	expect_equal(mod$se_T, se_old, tolerance = 1e-10)
	# And the C++ scores themselves equal the old R ones.
	expect_equal(unname(K("get_weibull_regression_score_contributions_cpp")(X_full, as.numeric(ipriv$y), as.numeric(ipriv$dead), params)),
		unname(U_old), tolerance = 1e-12)
	# The public CI under the class's own SE uses that SE (the default edi_wald() is CR1 with t(G - 1)).
	est = inf$compute_estimate()
	ci = inf$compute_ci(procedure = edi_wald(se = "class_default"))
	expect_equal(as.numeric(ci[2] - est) / stats::qnorm(0.975), se_old, tolerance = 1e-8)
})
