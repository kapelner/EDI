# v1.1.0-TODO-294 TODO-21 (hc_sandwich_standard_errors_all_classes.md): the cluster fits' sandwich pieces.
#   * fast_gee.cpp: gee_pairs_singletons_cpp()$sandwich_parts (per-row scores, the per-cluster score sums `score_g`
#     = the `sir` of the fit's meat, the whitened rows Xw and residuals, V(mu), the working correlation, the bread);
#   * gcomp_speedups.cpp: gcomp_logistic_cluster_post_fit_cpp()$sandwich_parts gains `score_g` and `cluster_ids`
#     (cluster_meat_gcomp()'s cluster scores; cluster_meat_robust() was folded into the engine by plan TODO-13);
#   * kk_cluster_sandwich.cpp: kk_glm_cluster_sandwich_parts_cpp() (the conditional-Poisson combined likelihood's
#     per-unit scores, information and bread) and kk_glmm_cluster_sandwich_parts_cpp() (the KK hurdle class's
#     zero-truncated GLMM + reservoir rows);
#   * robust_sandwich_engine.cpp: hc_meat_cpp(theta_rho = ) for CR2b with a GEE working covariance.
# Each against numDeriv / geepack / clubSandwich / the fit's own totals, to 1e-8 where the reference is exact.
# (The conditional-logit combined fit's per-row scores are the logistic _with_var fitter's sandwich_parts, plan
# TODO-14, tested in test-glm-fitters-sandwich-parts.R.)

gee_test_data = function(seed = 3, G = 20, n_res = 6) {
	set.seed(seed)
	id = c(rep(seq_len(G), each = 2L), G + seq_len(n_res))
	n = length(id)
	x = rnorm(n)
	w = rbinom(n, 1, 0.5)
	b_i = rep(rnorm(G + n_res, 0, 0.7), table(id))
	list(id = id, n = n, x = x, w = w,
		y_bin = rbinom(n, 1, plogis(-0.3 + 0.8 * w + 0.5 * x + b_i)),
		y_pois = rpois(n, exp(0.2 + 0.5 * w + 0.3 * x + 0.5 * b_i)))
}

# R coding of the whitened GEE pieces at given (beta, alpha): V_g = diag(sqrt v) R(alpha) diag(sqrt v),
# Xw_g = V_g^(-1/2) diag(dmu/deta) X_g, e_g = V_g^(-1/2) (y_g - mu_g).
gee_reference_parts = function(X, y, id, beta, alpha, family) {
	eta = as.numeric(X %*% beta)
	mu = if (family == "binomial") plogis(eta) else exp(eta)
	v = if (family == "binomial") mu * (1 - mu) else mu
	d = v
	Xw = matrix(0, nrow(X), ncol(X)); e = numeric(nrow(X))
	for (g in unique(id)) {
		ix = which(id == g)
		s = sqrt(v[ix])
		R = if (length(ix) == 2L) matrix(c(1, alpha, alpha, 1), 2L) else matrix(1)
		V = diag(s, length(ix)) %*% R %*% diag(s, length(ix))
		ev = eigen(V, symmetric = TRUE)
		Vih = ev$vectors %*% diag(1 / sqrt(ev$values), length(ix)) %*% t(ev$vectors)
		Xw[ix, ] = Vih %*% (d[ix] * X[ix, , drop = FALSE])
		e[ix] = Vih %*% (y[ix] - mu[ix])
	}
	list(Xw = Xw, e = e, v = v, mu = mu)
}

test_that("GEE sandwich_parts: per-row scores sum to the fit's score and per cluster to score_g; Xw'Xw is its information; CR0 is its vcov", {
	dd = gee_test_data()
	set.seed(9)
	o = sample(dd$n)  # rows in arbitrary order: the parts come back in input order
	X = cbind(1, dd$w, dd$x)[o, ]
	for (fam in c("binomial", "poisson")) {
		y = if (fam == "binomial") dd$y_bin[o] else dd$y_pois[o]
		fit = EDI:::gee_pairs_singletons_cpp(X, y, as.integer(dd$id[o]), fam)
		sp = fit$sandwich_parts
		skip_if(is.null(sp), "EDI built before plan TODO-21 (gee_pairs_singletons_cpp() has no sandwich_parts)")
		expect_equal(colSums(sp$scores), as.numeric(fit$score), tolerance = 1e-8, info = fam)
		expect_equal(unname(rowsum(sp$scores, sp$cluster_ids)), unname(sp$score_g), tolerance = 1e-12, info = fam)
		expect_identical(as.numeric(sp$cluster_ids), as.numeric(dd$id[o]))
		expect_equal(crossprod(sp$Xw), unname(fit$fisher_information), tolerance = 1e-10, info = fam)
		expect_equal(sp$scores, sp$Xw * sp$resid_whitened, tolerance = 1e-14, info = fam)
		expect_equal(sp$bread, solve(fit$fisher_information), tolerance = 1e-8, info = fam)
		expect_equal(sp$theta_rho, fit$alpha)
		h0 = EDI:::hc_meat_cpp(sp$scores, NULL, NULL, sp$bread, "CR0", cluster_ids = sp$cluster_ids)
		expect_equal(h0$vcov, unname(fit$vcov), tolerance = 1e-10, info = fam)
		# the R coding of the whitened pieces at the fit's (beta, alpha)
		ref = gee_reference_parts(X, y, dd$id[o], as.numeric(fit$beta), fit$alpha, fam)
		expect_equal(sp$Xw, ref$Xw, tolerance = 1e-10, info = fam)
		expect_equal(sp$resid_whitened, ref$e, tolerance = 1e-10, info = fam)
		expect_equal(sp$variance, ref$v, tolerance = 1e-12, info = fam)
		# score_g = D_g' V_g^-1 (y_g - mu_g), the cluster's GEE score (its `sir`)
		g1 = which(dd$id[o] == 1L)
		D = ref$v[g1] * X[g1, , drop = FALSE]
		s = sqrt(ref$v[g1]); V = diag(s) %*% matrix(c(1, fit$alpha, fit$alpha, 1), 2L) %*% diag(s)
		expect_equal(as.numeric(sp$score_g[1L, ]), as.numeric(t(D) %*% solve(V, y[g1] - ref$mu[g1])), tolerance = 1e-10, info = fam)
	}
})

test_that("GEE sandwich_parts match geepack (the fit) and clubSandwich (CR0, CR2 = CR2b with the working covariance, CR3) at the same alpha", {
	skip_if_not_installed("geepack")
	skip_if_not_installed("clubSandwich")
	dd = gee_test_data()
	X = cbind(1, dd$w, dd$x)
	fit = EDI:::gee_pairs_singletons_cpp(X, dd$y_bin, as.integer(dd$id), "binomial")
	sp = fit$sandwich_parts
	skip_if(is.null(sp), "EDI built before plan TODO-21")
	# geepack with the working correlation fixed at EDI's alpha solves the same estimating equation
	d = data.frame(y = dd$y_bin, w = dd$w, x = dd$x, id = dd$id)
	zc = geepack::fixed2Zcor(matrix(c(1, fit$alpha, fit$alpha, 1), 2L), id = d$id, waves = stats::ave(d$id, d$id, FUN = seq_along))
	gf = suppressWarnings(geepack::geeglm(y ~ w + x, id = id, data = d, family = stats::binomial, corstr = "fixed", zcor = zc,
		control = geepack::geese.control(epsilon = 1e-12, maxit = 100)))
	expect_equal(as.numeric(fit$beta), as.numeric(stats::coef(gf)), tolerance = 1e-6)
	expect_equal(unname(EDI:::hc_meat_cpp(sp$scores, NULL, NULL, sp$bread, "CR0", cluster_ids = sp$cluster_ids)$vcov), unname(stats::vcov(gf)), tolerance = 1e-5)
	# clubSandwich's geeglm CR types (exchangeable, at geepack's own beta and alpha) equal the engine on the whitened
	# pieces built at that fit, with theta = V(mu) and theta_rho = alpha for CR2b
	ge = suppressWarnings(geepack::geeglm(y ~ w + x, id = id, data = d, family = stats::binomial, corstr = "exchangeable",
		control = geepack::geese.control(epsilon = 1e-12, maxit = 100)))
	a_ge = as.numeric(ge$geese$alpha)
	ref_sp = gee_reference_parts(X, dd$y_bin, dd$id, as.numeric(stats::coef(ge)), a_ge, "binomial")
	B = solve(crossprod(ref_sp$Xw))
	for (t in c("CR0", "CR2", "CR3")) {
		cs = suppressWarnings(as.matrix(clubSandwich::vcovCR(ge, cluster = d$id, type = t)))
		h = EDI:::hc_meat_cpp(ref_sp$Xw * ref_sp$e, ref_sp$e, ref_sp$Xw, B, t, cluster_ids = dd$id, theta = ref_sp$v, theta_rho = a_ge)
		expect_equal(unname(h$vcov), unname(cs), tolerance = 1e-8, info = t)
	}
	# and the Satterthwaite df of the treatment coefficient (clubSandwich coef_test) for CR2b
	ct = suppressWarnings(clubSandwich::coef_test(ge, vcov = "CR2", cluster = d$id, test = "Satterthwaite"))
	h = EDI:::hc_meat_cpp(ref_sp$Xw * ref_sp$e, ref_sp$e, ref_sp$Xw, B, "CR2b", cluster_ids = dd$id, theta = ref_sp$v,
		theta_rho = a_ge, contrast = c(0, 1, 0))
	expect_equal(h$df_bell_mccaffrey, ct$df_Satt[2L], tolerance = 1e-6)
	# CR2a is the whitened (Kauermann-Carroll) form, a different matrix from clubSandwich's CR2 unless alpha = 0
	h2a = EDI:::hc_meat_cpp(ref_sp$Xw * ref_sp$e, ref_sp$e, ref_sp$Xw, B, "CR2a", cluster_ids = dd$id)
	expect_false(isTRUE(all.equal(h2a$vcov, EDI:::hc_meat_cpp(ref_sp$Xw * ref_sp$e, ref_sp$e, ref_sp$Xw, B, "CR2b", cluster_ids = dd$id,
		theta = ref_sp$v, theta_rho = fit$alpha)$vcov, tolerance = 1e-8)))
})

test_that("hc_meat_cpp(theta_rho = 0) leaves CR2b unchanged and theta_rho outside (-1, 1) is refused", {
	set.seed(5)
	n = 30; X = cbind(1, rnorm(n)); e = rnorm(n); id = rep(1:15, each = 2)
	B = solve(crossprod(X)); th = runif(n, 0.5, 2)
	a = EDI:::hc_meat_cpp(X * e, e, X, B, "CR2b", cluster_ids = id, theta = th)
	b = EDI:::hc_meat_cpp(X * e, e, X, B, "CR2b", cluster_ids = id, theta = th, theta_rho = 0)
	expect_identical(a$vcov, b$vcov)
	expect_error(EDI:::hc_meat_cpp(X * e, e, X, B, "CR2b", cluster_ids = id, theta = th, theta_rho = 1), "theta_rho")
})

test_that("gcomp_logistic_cluster_post_fit_cpp()$sandwich_parts carries score_g and cluster_ids; their meat is the post-fit's", {
	set.seed(11)
	n = 50; id = c(rep(1:20, each = 2), 21:30)
	X = cbind(1, rbinom(n, 1, 0.5), rnorm(n)); y = rbinom(n, 1, plogis(X %*% c(-0.2, 0.7, 0.4)))
	b = as.numeric(stats::coef(stats::glm.fit(X, y, family = stats::binomial())))
	mu = as.numeric(plogis(X %*% b))
	post = EDI:::gcomp_logistic_cluster_post_fit_cpp(X, y, b, mu, as.integer(id), 2L)
	sp = post$sandwich_parts
	skip_if(is.null(sp$score_g), "EDI built before plan TODO-21")
	expect_equal(unname(sp$score_g), unname(rowsum(X * (y - mu), id)), tolerance = 1e-12)
	expect_identical(as.integer(sp$cluster_ids), as.integer(id))
	expect_equal(unname(EDI:::hc_meat_cpp(sp$scores, NULL, NULL, sp$bread, "CR0", cluster_ids = sp$cluster_ids)$vcov),
		unname(post$vcov), tolerance = 1e-10)
	expect_equal(unname(sp$bread %*% crossprod(sp$score_g) %*% sp$bread), unname(post$vcov), tolerance = 1e-10)
})

test_that("kk_glm_cluster_sandwich_parts_cpp(): per-unit scores = numDeriv of the per-unit log-likelihood, totals = the conditional-Poisson combined score, bread = inverse information", {
	skip_if_not_installed("numDeriv")
	skip_if(!exists("kk_glm_cluster_sandwich_parts_cpp", envir = asNamespace("EDI")), "EDI built before plan TODO-21")
	set.seed(21)
	n_p = 25; n_r = 12; p = 2
	X_d = matrix(rnorm(n_p * p), n_p); X_r = matrix(rnorm(n_r * p), n_r)
	n_k = rpois(n_p, 4) + 1; yT = rbinom(n_p, n_k, 0.55)
	w_r = rbinom(n_r, 1, 0.5); y_r = rpois(n_r, 2)
	Z = rbind(cbind(0, 1, X_d), cbind(1, w_r, X_r))
	yy = as.numeric(c(yT, y_r)); size = c(n_k, rep(1, n_r)); binom = c(rep(TRUE, n_p), rep(FALSE, n_r)); unit = c(seq_len(n_p), -seq_len(n_r))
	ll_unit = function(beta) {
		eta = as.numeric(Z %*% beta)
		ifelse(binom, yy * eta - size * log1p(exp(eta)), yy * eta - exp(eta) - lgamma(yy + 1))
	}
	beta = c(0.3, 0.2, -0.1, 0.25)
	sp = EDI:::kk_glm_cluster_sandwich_parts_cpp(Z, yy, size, binom, unit, beta, n_p + n_r)
	expect_true(sp$available)
	expect_equal(unname(sp$scores), unname(numDeriv::jacobian(ll_unit, beta)), tolerance = 1e-8)
	tot = EDI:::get_cpoisson_combined_score_cpp(as.numeric(yT), as.numeric(n_k), X_d, as.numeric(y_r), as.numeric(w_r), X_r, beta)
	expect_equal(colSums(sp$scores), as.numeric(tot), tolerance = 1e-8)
	H = EDI:::get_cpoisson_combined_hessian_cpp(as.numeric(yT), as.numeric(n_k), X_d, as.numeric(y_r), as.numeric(w_r), X_r, beta)
	expect_equal(unname(sp$information), unname(-H), tolerance = 1e-8)
	expect_equal(unname(sp$bread), unname(solve(-H)), tolerance = 1e-8)
	expect_identical(sp$param_idx, seq_along(beta))
})

test_that("kk_glmm_cluster_sandwich_parts_cpp(): scores and information are kk_glmm_cluster_scores_cpp()'s; log sigma is dropped only when the information is not positive definite", {
	skip_if(!exists("kk_glmm_cluster_sandwich_parts_cpp", envir = asNamespace("EDI")), "EDI built before plan TODO-21")
	set.seed(31)
	G = 20; g = rep(seq_len(G), each = 2); n = length(g)
	X = cbind(1, rep(c(1, 0), G), rnorm(n))
	y = as.numeric(rpois(n, exp(0.5 + 0.4 * X[, 2] + 0.2 * X[, 3] + rep(rnorm(G, 0, 0.5), each = 2))) + 1L)
	X_fe = cbind(1, rbinom(8, 1, 0.5), rnorm(8)); y_fe = as.numeric(rpois(8, 2)); u_fe = -seq_len(8)
	par = c(0.4, 0.4, 0.2, log(0.5))
	sc = EDI:::kk_glmm_cluster_scores_cpp(X, y, g, g, par, 40L, 1L, G + 8L, X_fe, y_fe, u_fe)
	sp = EDI:::kk_glmm_cluster_sandwich_parts_cpp(X, y, g, g, par, 40L, 1L, G + 8L, X_fe, y_fe, u_fe)
	q = length(par)
	Hsum = matrix(colSums(sc$H), q, q)
	info = -0.5 * (Hsum + t(Hsum))
	if (isTRUE(sp$sigma_fixed)) {
		expect_identical(sp$param_idx, seq_len(q - 1L))
		expect_equal(unname(sp$information), unname(info[-q, -q]), tolerance = 1e-10)
	} else {
		expect_identical(sp$param_idx, seq_len(q))
		expect_equal(unname(sp$information), unname(info), tolerance = 1e-10)
	}
	expect_equal(unname(sp$scores), unname(sc$S[, sp$param_idx, drop = FALSE]), tolerance = 1e-12)
	expect_equal(unname(sp$bread %*% sp$information), diag(length(sp$param_idx)), tolerance = 1e-8)
	expect_identical(sp$cluster_ids, seq_len(G + 8L))
})
