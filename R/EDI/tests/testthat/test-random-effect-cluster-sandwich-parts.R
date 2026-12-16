# v1.1.0-TODO-294 TODO-22
# (plan new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md): per-cluster scores of the
# random-effect marginal likelihoods (GH GLMMs, CLMM, Weibull frailty, Clayton / log-gamma frailty,
# Gaussian LMM), returned by the *_cluster_sandwich_parts_cpp() exports from the kernels' own gradient
# loops. Checked against numDeriv::jacobian of each cluster's marginal log-likelihood (same quadrature),
# colSums against the kernels' total score, the bread against the fit's information, the boundary drop of
# the variance-component row, merDeriv scores on an lme4 Poisson GLMM and LMM, and clubSandwich CR2 on the
# LMM's GLS pieces.

skip_if_not_installed("numDeriv")

ns = asNamespace("EDI")
fn = function(name) get(name, envir = ns)

# KK-like layout: n_pairs pairs and n_single reservoir singletons, rows shuffled so the kernels' sort by
# group id is exercised.
re_layout = function(n_pairs, n_single, seed) {
	set.seed(seed)
	group = c(rep(seq_len(n_pairs), each = 2), n_pairs + seq_len(n_single))
	w = c(rep(c(1, 0), n_pairs), rbinom(n_single, 1, 0.5))
	x = rnorm(length(group))
	ord = sample.int(length(group))
	list(group = as.integer(group[ord]), w = w[ord], x = x[ord], n = length(group))
}

rel_max = function(a, b) max(abs(a - b)) / max(1, max(abs(b)))

lse = function(v) { m = max(v); m + log(sum(exp(v - m))) }

# glmm::gauss_hermite_rule (Golub-Welsch) and glmm::gauss_hermite_rule_accurate, in R.
gh_rule = function(n) {
	J = matrix(0, n, n)
	for (i in seq_len(n - 1)) J[i, i + 1] = J[i + 1, i] = sqrt(i / 2)
	es = eigen(J, symmetric = TRUE)
	o = order(es$values)
	list(nodes = es$values[o], lw = log(sqrt(pi) * es$vectors[1, o]^2) - 0.5 * log(pi))
}
gh_rule_accurate = function(n) {
	r = gh_rule(n)
	ev = function(x) {
		pm1 = 0; p = pi^-0.25
		for (j in 0:(n - 1)) { nx = x * sqrt(2 / (j + 1)) * p - sqrt(j / (j + 1)) * pm1; pm1 = p; p = nx }
		c(p, pm1)
	}
	for (k in seq_len(n)) {
		x = r$nodes[k]
		for (it in 1:2) { v = ev(x); x = x - v[1] / (sqrt(2 * n) * v[2]) }
		v = ev(x)
		r$nodes[k] = x
		r$lw[k] = -log(n) - 2 * log(abs(v[2])) - 0.5 * log(pi)
	}
	r
}

# Adaptive GH log integral of one cluster, as the kernels compute it: h(u) = log integrand without the
# prior's normalizing constant; mode by Newton from 0; scale (-h'')^(-1/2).
adaptive_cluster_ll = function(h, log_data, sigma, rule) {
	u = 0
	for (it in 1:200) {
		d = h(u)
		if (abs(d[2]) <= 1e-13 * max(1, abs(d[3]))) break
		step = -d[2] / d[3]; t = 1
		repeat { un = u + t * step; if (h(un)[1] >= d[1] - 1e-13 * max(1, abs(d[1])) || t < 1e-12) break; t = t / 2 }
		if (un == u) break
		u = un
	}
	s = 1 / sqrt(-h(u)[3])
	b = u + sqrt(2) * s * rule$nodes
	terms = rule$lw + 0.5 * log(pi) + rule$nodes^2 + log(sqrt(2) * s) - 0.5 * log(2 * pi) - log(sigma) -
		0.5 * b^2 / sigma^2 + vapply(b, log_data, 0)
	lse(terms)
}

# Jacobian reference: rows = clusters (in `ids` order), from a per-cluster log-likelihood ll_g(par, id).
cluster_jacobian = function(ll_g, par, ids) {
	numDeriv::jacobian(function(th) vapply(ids, function(g) ll_g(th, g), 0), par,
		method.args = list(eps = 1e-5, d = 1e-4, r = 6))
}

check_parts_shape = function(sp, G, P) {
	expect_true(isTRUE(sp$available))
	expect_equal(dim(sp$score_g_full), c(G, P))
	expect_equal(length(sp$cluster_ids), G)
	expect_equal(ncol(sp$score_g), length(sp$param_idx))
	expect_equal(dim(sp$bread), rep(length(sp$param_idx), 2))
	expect_lt(max(abs(sp$bread %*% sp$information - diag(length(sp$param_idx)))), 1e-8)
	expect_equal(as.numeric(sp$total_score), as.numeric(colSums(sp$score_g_full)), tolerance = 1e-12)
}

# ---------------------------------------------------------------------------------------------------
test_that("Poisson GLMM cluster scores match numDeriv, colSums the kernel score, bread the fit", {
	L = re_layout(30, 10, 1)
	set.seed(11)
	u = rnorm(max(L$group), 0, 0.7)
	X = cbind(1, L$w, L$x)
	y = rpois(L$n, exp(0.3 + 0.4 * L$w + 0.2 * L$x + u[L$group]))
	fit = fn("fast_poisson_glmm_cpp")(X, y, L$group, j_T = 1L)
	par = c(as.numeric(fit$b), fit$log_sigma)
	sp = fn("poisson_glmm_cluster_sandwich_parts_cpp")(X, y, L$group, par, 40L)
	ids = sort(unique(L$group))
	check_parts_shape(sp, length(ids), 4)
	expect_equal(as.numeric(sp$cluster_ids), ids)
	rule = gh_rule_accurate(40)
	ll_g = function(th, g) {
		r = L$group == g; Xg = X[r, , drop = FALSE]; yg = y[r]
		sg = exp(th[4]); eta0 = drop(Xg %*% th[1:3])
		h = function(u) c(-0.5 * u^2 / sg^2 + sum(yg * (eta0 + u) - exp(eta0 + u)),
			-u / sg^2 + sum(yg - exp(eta0 + u)), -1 / sg^2 - sum(exp(eta0 + u)))
		adaptive_cluster_ll(h, function(b) sum(yg * (eta0 + b) - exp(eta0 + b) - lgamma(yg + 1)), sg, rule)
	}
	par_off = par + c(0.05, -0.04, 0.03, 0.1)
	sp_off = fn("poisson_glmm_cluster_sandwich_parts_cpp")(X, y, L$group, par_off, 40L)
	expect_lt(rel_max(sp_off$score_g_full, cluster_jacobian(ll_g, par_off, ids)), 1e-6)
	expect_lt(rel_max(sp$score_g_full, cluster_jacobian(ll_g, par, ids)), 1e-6)
	expect_lt(rel_max(sp_off$total_score, fn("get_poisson_glmm_score_cpp")(X, y, L$group, par_off, 40L)), 1e-8)
	expect_lt(max(abs(sp$total_score)), 1e-3)
	expect_lt(rel_max(sp$information, -fn("get_poisson_glmm_hessian_cpp")(X, y, L$group, par, 40L)), 1e-10)
	expect_equal(sp$bread[2, 2], fit$ssq_b_T, tolerance = 1e-4)
	expect_lt(rel_max(sp$bread, fit$vcov), 1e-4)
})

test_that("Poisson GLMM cluster scores match merDeriv on the lme4 fit (same adaptive rule)", {
	skip_if_not_installed("lme4")
	skip_if_not_installed("merDeriv")
	L = re_layout(25, 6, 2)
	set.seed(12)
	u = rnorm(max(L$group), 0, 0.8)
	y = rpois(L$n, exp(0.5 + 0.3 * L$w + 0.2 * L$x + u[L$group]))
	d = data.frame(y = y, w = L$w, x = L$x, g = factor(L$group))
	gm = lme4::glmer(y ~ w + x + (1 | g), family = poisson, data = d, nAGQ = 25,
		control = lme4::glmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 1e5)))
	sig = as.numeric(attr(lme4::VarCorr(gm)$g, "stddev"))
	par = c(lme4::fixef(gm), log(sig))
	X = cbind(1, L$w, L$x)
	sp = fn("poisson_glmm_cluster_sandwich_parts_cpp")(X, y, L$group, as.numeric(par), 25L)
	ref = merDeriv::estfun.glmerMod(gm, ranpar = "sd")
	ref = as.matrix(ref)
	ord = match(as.character(sp$cluster_ids), levels(d$g))
	ref = ref[ord, , drop = FALSE]
	ref[, 4] = ref[, 4] * sig  # d/d sigma -> d/d log sigma
	expect_lt(rel_max(sp$score_g_full, ref), 1e-4)
})

# ---------------------------------------------------------------------------------------------------
test_that("logistic GLMM cluster scores match numDeriv of the per-cluster kernel log-likelihood", {
	L = re_layout(30, 10, 3)
	set.seed(13)
	u = rnorm(max(L$group), 0, 1.5)
	X = cbind(1, L$w, L$x)
	y = rbinom(L$n, 1, plogis(-0.2 + 0.6 * L$w + 0.4 * L$x + u[L$group]))
	fit = fn("fast_logistic_glmm_cpp")(X, y, L$group, j_T = 1L)
	par = as.numeric(fit$params)
	ids = sort(unique(L$group))
	ll_g = function(th, g) { r = L$group == g
		-fn("get_logistic_glmm_neg_loglik_cpp")(X[r, , drop = FALSE], y[r], L$group[r], th, 20L) }
	for (pp in list(par, par + c(0.05, -0.05, 0.02, 0.1))) {
		sp = fn("logistic_glmm_cluster_sandwich_parts_cpp")(X, y, L$group, pp, 20L)
		check_parts_shape(sp, length(ids), 4)
		expect_lt(rel_max(sp$score_g_full, cluster_jacobian(ll_g, pp, ids)), 1e-6)
		expect_lt(rel_max(sp$total_score, fn("get_logistic_glmm_score_cpp")(X, y, L$group, pp, 20L)), 1e-8)
	}
	sp = fn("logistic_glmm_cluster_sandwich_parts_cpp")(X, y, L$group, par, 20L)
	expect_false(sp$sigma_fixed)
	expect_lt(max(abs(sp$total_score)), 1e-3)
	k = sp$param_idx
	expect_lt(rel_max(sp$information, -fn("get_logistic_glmm_hessian_cpp")(X, y, L$group, par, 20L)[k, k]), 1e-10)
	expect_equal(sp$bread[2, 2], fit$ssq_b_T, tolerance = 1e-4)
})

# ---------------------------------------------------------------------------------------------------
test_that("ordinal GLMM cluster scores match numDeriv of the per-cluster kernel log-likelihood", {
	L = re_layout(30, 10, 4)
	set.seed(14)
	u = rnorm(max(L$group), 0, 0.8)
	lat = 0.7 * L$w + 0.3 * L$x + u[L$group] + rlogis(L$n)
	y = as.integer(cut(lat, c(-Inf, -0.5, 0.5, 1.5, Inf)))
	X = cbind(L$w, L$x)
	K = 4L
	fit = fn("fast_ordinal_glmm_cpp")(X, y, L$group, K, 0L)
	par = as.numeric(fit$params)
	P = length(par)
	ids = sort(unique(L$group))
	ll_g = function(th, g) { r = L$group == g
		-fn("get_ordinal_glmm_neg_loglik_cpp")(X[r, , drop = FALSE], y[r], L$group[r], th, K, 20L, 8) }
	for (pp in list(par, par + seq(-0.05, 0.05, length.out = P))) {
		sp = fn("ordinal_glmm_cluster_sandwich_parts_cpp")(X, y, L$group, pp, K, 20L, 8)
		check_parts_shape(sp, length(ids), P)
		expect_lt(rel_max(sp$score_g_full, cluster_jacobian(ll_g, pp, ids)), 1e-6)
		expect_lt(rel_max(sp$total_score, fn("get_ordinal_glmm_score_cpp")(X, y, L$group, pp, K, 20L, 8)), 1e-8)
	}
	sp = fn("ordinal_glmm_cluster_sandwich_parts_cpp")(X, y, L$group, par, K, 20L, 8)
	expect_lt(max(abs(sp$total_score)), 1e-3)
	expect_lt(rel_max(sp$information, fn("get_ordinal_glmm_hessian_cpp")(X, y, L$group, par, K, 20L, 8)), 1e-10)
	expect_equal(sp$bread[K, K], fit$ssq_b_T, tolerance = 1e-3)
})

# ---------------------------------------------------------------------------------------------------
test_that("clogit + GLMM cluster scores match numDeriv of each discordant pair and concordant group", {
	set.seed(15)
	n_disc = 18; n_conc_pairs = 14; n_single = 8
	X_disc = cbind(w = rep(1, n_disc), x = rnorm(n_disc))  # treated-minus-control differences
	y_disc = rbinom(n_disc, 1, plogis(0.6 + 0.3 * X_disc[, 2]))
	gc = c(rep(seq_len(n_conc_pairs), each = 2), n_conc_pairs + seq_len(n_single))
	wc = c(rep(c(1, 0), n_conc_pairs), rbinom(n_single, 1, 0.5))
	xc = rnorm(length(gc))
	uc = rnorm(max(gc), 0, 1)
	y_conc = rbinom(length(gc), 1, plogis(-0.3 + 0.6 * wc + 0.3 * xc + uc[gc]))
	X_conc = cbind(1, wc, xc)
	fit = fn("fast_clogit_plus_glmm_cpp")(X_disc_r = X_disc, y_disc_r = y_disc, X_conc_r = X_conc,
		y_conc_r = y_conc, group_conc_r = gc, has_discordant = TRUE, has_concordant = TRUE)
	par = as.numeric(fit$params)
	rule = gh_rule(20)
	ll_unit = function(th, k) {
		if (k <= n_disc) {
			eta = sum(X_disc[k, ] * th[2:3])
			return(y_disc[k] * eta - log1p(exp(eta)))
		}
		g = k - n_disc
		r = gc == g; eta0 = drop(X_conc[r, , drop = FALSE] %*% th[1:3]); yg = y_conc[r]
		b = sqrt(2) * exp(th[4]) * rule$nodes
		lse(rule$lw + vapply(b, function(bb) sum(yg * (eta0 + bb) - log1p(exp(eta0 + bb))), 0))
	}
	G = n_disc + max(gc)
	for (pp in list(par, par + c(0.04, -0.03, 0.05, 0.1))) {
		sp = fn("clogit_plus_glmm_cluster_sandwich_parts_cpp")(X_disc, y_disc, X_conc, y_conc, gc, pp, TRUE, TRUE)
		check_parts_shape(sp, G, 4)
		expect_equal(as.numeric(sp$cluster_source), c(rep(1, n_disc), rep(2, max(gc))))
		expect_equal(as.numeric(sp$cluster_ids), c(seq_len(n_disc), seq_len(max(gc))))
		expect_lt(rel_max(sp$score_g_full, cluster_jacobian(ll_unit, pp, seq_len(G))), 1e-6)
		expect_lt(rel_max(sp$total_score,
			fn("get_clogit_plus_glmm_score_cpp")(X_disc, y_disc, X_conc, y_conc, gc, pp, TRUE, TRUE)), 1e-8)
	}
	sp = fn("clogit_plus_glmm_cluster_sandwich_parts_cpp")(X_disc, y_disc, X_conc, y_conc, gc, par, TRUE, TRUE)
	expect_lt(max(abs(sp$total_score)), 1e-3)
	expect_lt(rel_max(sp$information,
		fn("get_clogit_plus_glmm_hessian_cpp")(X_disc, y_disc, X_conc, y_conc, gc, par, TRUE, TRUE)), 1e-10)
	# discordant-only: no variance component, so nothing is ever dropped
	sp_d = fn("clogit_plus_glmm_cluster_sandwich_parts_cpp")(X_disc, y_disc, X_conc, y_conc, gc,
		par[2:3], TRUE, FALSE)
	expect_true(sp_d$available)
	expect_false(sp_d$sigma_fixed)
	expect_equal(as.numeric(sp_d$param_idx), 1:2)
})

# ---------------------------------------------------------------------------------------------------
test_that("hurdle-Poisson GLMM cluster scores match numDeriv and the KK hurdle unit scores", {
	L = re_layout(30, 10, 5)
	set.seed(16)
	u = rnorm(max(L$group), 0, 0.6)
	X = cbind(1, L$w, L$x)
	y = rpois(L$n, exp(0.8 + 0.3 * L$w + 0.2 * L$x + u[L$group]))
	fit = fn("fast_hurdle_poisson_glmm_cpp")(X, y, L$group, j_T = 1L)
	par = as.numeric(fit$params)
	pos = y > 0
	ids = sort(unique(L$group[pos]))
	ll_g = function(th, g) { r = L$group == g & pos
		-fn("get_hurdle_poisson_glmm_neg_loglik_cpp")(X[r, , drop = FALSE], y[r], L$group[r], th, 40L) }
	for (pp in list(par, par + c(0.04, -0.03, 0.02, 0.1))) {
		sp = fn("hurdle_poisson_glmm_cluster_sandwich_parts_cpp")(X, y, L$group, pp, 40L)
		check_parts_shape(sp, length(ids), 4)
		expect_equal(as.numeric(sp$cluster_ids), ids)
		expect_lt(rel_max(sp$score_g_full, cluster_jacobian(ll_g, pp, ids)), 1e-6)
		expect_lt(rel_max(sp$total_score, fn("get_hurdle_poisson_glmm_score_cpp")(X, y, L$group, pp, 40L)), 1e-8)
		# the KK hurdle class's per-unit scores (kk_cluster_sandwich.cpp, family 1) are the same likelihood
		ref = fn("kk_glmm_cluster_scores_cpp")(X[pos, , drop = FALSE], as.numeric(y[pos]), L$group[pos],
			L$group[pos], pp, 40L, 1L, length(ids), matrix(0, 0, 3), numeric(0), integer(0))
		first_seen = unique(L$group[pos])
		expect_lt(rel_max(sp$score_g_full, ref$S[match(ids, first_seen), , drop = FALSE]), 1e-8)
	}
	sp = fn("hurdle_poisson_glmm_cluster_sandwich_parts_cpp")(X, y, L$group, par, 40L)
	expect_lt(max(abs(sp$total_score)), 1e-2)
	expect_lt(rel_max(sp$information, -fn("get_hurdle_poisson_glmm_hessian_cpp")(X, y, L$group, par, 40L)), 1e-10)
})

# ---------------------------------------------------------------------------------------------------
test_that("CLMM cluster scores match numDeriv; the fit's information is the bread", {
	L = re_layout(30, 10, 6)
	set.seed(17)
	u = rnorm(max(L$group), 0, 0.9)
	lat = 0.6 * L$w + 0.3 * L$x + u[L$group] + rlogis(L$n)
	y = as.integer(cut(lat, c(-Inf, -0.7, 0.4, 1.3, Inf)))
	X = cbind(L$w, L$x)
	K = 4L
	ids = sort(unique(L$group))
	for (link in c("logit", "cauchit")) {
		cdf = switch(link, logit = plogis, cauchit = function(z) 0.5 + atan(z) / pi)
		fit = fn("fast_ordinal_clmm_cpp")(X, y, L$group, K, 0L, link = link, n_gh = 20L)
		par = as.numeric(fit$params)
		P = length(par)
		rule = gh_rule(20)
		ll_g = function(th, g) {
			r = L$group == g; yg = y[r]; eta0 = drop(X[r, , drop = FALSE] %*% th[K:(K + 1)])
			alpha = cumsum(c(th[1], exp(th[2:(K - 1)])))
			lo = c(-Inf, alpha); up = c(alpha, Inf)
			b = sqrt(2) * exp(th[P]) * rule$nodes
			lse(rule$lw + vapply(b, function(bb)
				sum(log(pmax(1e-15, cdf(up[yg] - eta0 - bb) - cdf(lo[yg] - eta0 - bb)))), 0))
		}
		for (pp in list(par, par + seq(-0.04, 0.04, length.out = P))) {
			sp = fn("fast_ordinal_clmm_sandwich_parts_cpp")(X, y, L$group, K, pp, link, 20L)
			check_parts_shape(sp, length(ids), P)
			jac = cluster_jacobian(ll_g, pp, ids)
			expect_lt(rel_max(sp$score_g_full, jac), 1e-6)
			expect_lt(rel_max(sp$total_score, colSums(jac)), 1e-6)
		}
		sp = fn("fast_ordinal_clmm_sandwich_parts_cpp")(X, y, L$group, K, par, link, 20L)
		expect_lt(max(abs(sp$total_score)), 1e-3)
		# The fit's own Hessian, returned as `information`, gives the same bread as the recomputed one,
		# and its inverse is the fit's treatment variance.
		expect_equal(as.numeric(fit$information_param_idx), seq_len(P))
		sp_fit = fn("fast_ordinal_clmm_sandwich_parts_cpp")(X, y, L$group, K, par, link, 20L,
			information = fit$information)
		expect_lt(rel_max(sp_fit$information, sp$information), 1e-12)
		expect_equal(sp_fit$bread[K, K], fit$ssq_b_T, tolerance = 1e-12)
		# treatment-score check against the existing unit-score export
		us = fn("fast_ordinal_clmm_unit_scores_cpp")(X, y, L$group, K, 0L, par, link, 20L)
		expect_equal(sp$total_score[K], us$total_score, tolerance = 1e-10)
	}
})

# ---------------------------------------------------------------------------------------------------
test_that("log-normal Weibull frailty cluster scores match numDeriv of the per-cluster kernel log-likelihood", {
	L = re_layout(30, 10, 7)
	set.seed(18)
	u = rnorm(max(L$group), 0, 0.5)
	X = cbind(1, L$w, L$x)
	t_ev = exp(1 + 0.4 * L$w + 0.2 * L$x + u[L$group] + 0.6 * log(rexp(L$n)))
	cens = rexp(L$n, 0.08)
	y = pmin(t_ev, cens); dead = as.numeric(t_ev <= cens)
	fit = fn("fast_weibull_frailty_cpp")(X, y, dead, L$group)
	par = as.numeric(fit$params)
	if (length(par) != 5) par = as.numeric(fit$b)
	ids = sort(unique(L$group))
	ll_g = function(th, g) { r = L$group == g
		-fn("get_weibull_frailty_neg_loglik_cpp")(X[r, , drop = FALSE], y[r], dead[r], L$group[r], th, 30L, 8) }
	for (pp in list(par, par + c(0.04, -0.03, 0.02, 0.05, 0.1))) {
		sp = fn("weibull_frailty_cluster_sandwich_parts_cpp")(X, y, dead, L$group, pp, 30L, 8)
		check_parts_shape(sp, length(ids), 5)
		expect_lt(rel_max(sp$score_g_full, cluster_jacobian(ll_g, pp, ids)), 1e-6)
		expect_lt(rel_max(sp$total_score, fn("get_weibull_frailty_score_cpp")(X, y, dead, L$group, pp, 30L, 8)), 1e-8)
	}
	sp = fn("weibull_frailty_cluster_sandwich_parts_cpp")(X, y, dead, L$group, par, 30L, 8)
	if (!isTRUE(sp$sigma_fixed)) expect_lt(max(abs(sp$total_score)), 1e-3)
	expect_lt(rel_max(sp$information, -fn("get_weibull_frailty_hessian_cpp")(X, y, dead, L$group, par, 30L, 8)), 1e-10)
})

# ---------------------------------------------------------------------------------------------------
test_that("Clayton (log-gamma frailty) Weibull AFT per-pair scores match numDeriv; information is the fit's", {
	set.seed(19)
	n_pairs = 30; n_single = 10
	n = 2 * n_pairs + n_single
	w = c(rep(c(1, 0), n_pairs), rbinom(n_single, 1, 0.5)); x = rnorm(n)
	fr = c(rep(rgamma(n_pairs, 2, 2), each = 2), rgamma(n_single, 2, 2))
	t_ev = exp(1 + 0.4 * w + 0.2 * x) * (rexp(n) / fr)^0.7
	cens = rexp(n, 0.05)
	y = pmin(t_ev, cens); dead = as.numeric(t_ev <= cens)
	X = cbind(1, w, x)
	pair_idx = matrix(as.integer(seq_len(2 * n_pairs) - 1L), ncol = 2, byrow = TRUE)
	singles = as.integer(2 * n_pairs + seq_len(n_single) - 1L)
	fit = fn("fast_clayton_weibull_aft_optim_cpp")(X, y, dead, pair_idx, singles, c(1, 0, 0, log(0.7), 0))
	par = as.numeric(fit$params)
	ll_unit = function(th, k) {
		b = th[1:3]; ls = th[4]; sg = exp(ls); tht = exp(min(th[5], 6))
		lH = (log(y) - drop(X %*% b)) / sg; H = exp(lH); lf = lH - ls - log(y) - H
		if (k > n_pairs) { i = singles[k - n_pairs] + 1; return(if (dead[i] > 0.5) lf[i] else -H[i]) }
		i1 = pair_idx[k, 1] + 1; i2 = pair_idx[k, 2] + 1
		logA = log(expm1(tht * H[i1]) + expm1(tht * H[i2]) + 1)
		d1 = dead[i1] > 0.5; d2 = dead[i2] > 0.5
		if (!d1 && !d2) return(-logA / tht)
		if (d1 && !d2) return(lf[i1] + (-1 / tht - 1) * logA + (tht + 1) * H[i1])
		if (!d1 && d2) return(lf[i2] + (-1 / tht - 1) * logA + (tht + 1) * H[i2])
		log(tht + 1) + lf[i1] + lf[i2] + (-1 / tht - 2) * logA + (tht + 1) * (H[i1] + H[i2])
	}
	G = n_pairs + n_single
	for (pp in list(par, par + c(0.03, -0.02, 0.02, 0.03, 0.1))) {
		sp = fn("clayton_weibull_aft_cluster_sandwich_parts_cpp")(X, y, dead, pair_idx, singles, pp)
		check_parts_shape(sp, G, 5)
		expect_equal(as.numeric(sp$cluster_source), c(rep(1, n_pairs), rep(2, n_single)))
		expect_lt(rel_max(sp$score_g_full, cluster_jacobian(ll_unit, pp, seq_len(G))), 1e-6)
		expect_lt(rel_max(sp$total_score,
			fn("get_clayton_weibull_aft_score_cpp")(X, y, dead, pair_idx, singles, pp)), 1e-8)
	}
	sp = fn("clayton_weibull_aft_cluster_sandwich_parts_cpp")(X, y, dead, pair_idx, singles, par)
	expect_lt(max(abs(sp$total_score)), 1e-3)
	expect_lt(rel_max(sp$information, fit$information), 1e-12)
	expect_lt(rel_max(sp$bread, fit$vcov), 1e-8)
})

# ---------------------------------------------------------------------------------------------------
lmm_data = function(seed, sigma_b = 0.8) {
	L = re_layout(30, 10, seed)
	set.seed(seed + 100)
	u = rnorm(max(L$group), 0, sigma_b)
	X = cbind(1, L$w, L$x)
	y = 1 + 0.5 * L$w + 0.3 * L$x + u[L$group] + rnorm(L$n, 0, 1 + 0.5 * abs(L$x))
	list(L = L, X = X, y = y)
}

test_that("Gaussian LMM cluster scores match numDeriv; information is the fit's fisher_information", {
	D = lmm_data(8); L = D$L; X = D$X; y = D$y
	fit = fn("fast_gaussian_lmm_cpp")(X, y, L$group)
	par = as.numeric(fit$params)
	ids = sort(unique(L$group))
	ll_g = function(th, g) {
		r = L$group == g; m = sum(r); res = y[r] - drop(X[r, , drop = FALSE] %*% th[1:3])
		V = diag(exp(2 * th[4]), m) + matrix(exp(2 * th[5]), m, m)
		-0.5 * (m * log(2 * pi) + as.numeric(determinant(V)$modulus) + sum(res * solve(V, res)))
	}
	for (pp in list(par, par + c(0.05, -0.04, 0.03, 0.05, 0.1))) {
		sp = fn("gaussian_lmm_cluster_sandwich_parts_cpp")(X, y, L$group, pp)
		check_parts_shape(sp, length(ids), 5)
		expect_lt(rel_max(sp$score_g_full, cluster_jacobian(ll_g, pp, ids)), 1e-6)
		expect_lt(rel_max(sp$total_score, fn("get_gaussian_lmm_score_cpp")(X, y, L$group, pp)), 1e-8)
		# GLS pieces: Xw'Xw = X'V^-1 X, Xw * resid summed in a cluster = its beta score
		Vinv = matrix(0, L$n, L$n)
		for (g in ids) { r = which(L$group == g); m = length(r)
			Vinv[r, r] = solve(diag(exp(2 * pp[4]), m) + matrix(exp(2 * pp[5]), m, m)) }
		expect_lt(rel_max(crossprod(sp$Xw), t(X) %*% Vinv %*% X), 1e-10)
		expect_lt(rel_max(rowsum(sp$Xw * sp$resid_working, sp$row_cluster_ids), sp$score_g_full[, 1:3]), 1e-10)
		expect_equal(L$group[sp$row_order], as.numeric(sp$row_cluster_ids))
		expect_lt(rel_max(sp$bread_gls, solve(t(X) %*% Vinv %*% X)), 1e-10)
	}
	sp = fn("gaussian_lmm_cluster_sandwich_parts_cpp")(X, y, L$group, par)
	expect_lt(max(abs(sp$total_score)), 1e-3)
	expect_lt(rel_max(sp$information, fit$fisher_information), 1e-12)
	expect_lt(rel_max(sp$bread, fit$vcov), 1e-8)
})

test_that("Gaussian LMM scores match merDeriv and the GLS CR2 matches clubSandwich on lme4::lmer", {
	skip_if_not_installed("lme4")
	D = lmm_data(9); L = D$L; X = D$X; y = D$y
	d = data.frame(y = y, w = L$w, x = L$x, g = L$group)
	lm_fit = lme4::lmer(y ~ w + x + (1 | g), data = d, REML = FALSE)
	vc = as.data.frame(lme4::VarCorr(lm_fit))
	s_b = vc$sdcor[vc$grp == "g"]; s_e = vc$sdcor[vc$grp == "Residual"]
	par = c(lme4::fixef(lm_fit), log(s_e), log(s_b))
	sp = fn("gaussian_lmm_cluster_sandwich_parts_cpp")(X, y, L$group, as.numeric(par))
	if (requireNamespace("merDeriv", quietly = TRUE)) {
		ref = as.matrix(merDeriv::estfun.lmerMod(lm_fit, ranpar = "sd"))
		# one row per cluster, named by the grouping factor's levels
		ref = ref[match(sp$cluster_ids, as.numeric(rownames(ref))), , drop = FALSE]
		# merDeriv orders (beta, sd_g, sd_resid); EDI (beta, log sd_e, log sd_b)
		ours = cbind(sp$score_g_full[, 1:3], sp$score_g_full[, 5] / s_b, sp$score_g_full[, 4] / s_e)
		expect_lt(rel_max(ours, ref), 1e-5)
	}
	skip_if_not_installed("clubSandwich")
	# clubSandwich's CR2 on lmer is the engine's CR2b with the LMM's exchangeable marginal covariance as
	# Theta_g; the symmetric-whitening CR2a is a different (also valid) estimator when V_g is not
	# proportional to I.
	ref_cr2 = as.matrix(clubSandwich::vcovCR(lm_fit, cluster = d$g, type = "CR2"))
	eng = fn("hc_meat_cpp")(NULL, sp$resid_working, sp$Xw, sp$bread_gls, "CR2b",
		cluster_ids = sp$row_cluster_ids, theta = sp$theta, theta_rho = sp$theta_rho)
	expect_lt(rel_max(eng$vcov, unname(ref_cr2)), 1e-8)
	expect_equal(sp$theta_rho, s_b^2 / (s_b^2 + s_e^2), tolerance = 1e-12)
	ref_cr3 = as.matrix(clubSandwich::vcovCR(lm_fit, cluster = d$g, type = "CR3"))
	eng3 = fn("hc_meat_cpp")(NULL, sp$resid_working, sp$Xw, sp$bread_gls, "CR3", cluster_ids = sp$row_cluster_ids)
	expect_lt(rel_max(eng3$vcov, unname(ref_cr3)), 1e-8)
	ref_cr0 = as.matrix(clubSandwich::vcovCR(lm_fit, cluster = d$g, type = "CR0"))
	eng0 = fn("hc_meat_cpp")(NULL, sp$resid_working, sp$Xw, sp$bread_gls, "CR0a",
		cluster_ids = sp$row_cluster_ids)
	expect_lt(rel_max(eng0$vcov, unname(ref_cr0)), 1e-6)
})

# ---------------------------------------------------------------------------------------------------
test_that("a variance component at its boundary drops its row and column", {
	L = re_layout(20, 6, 10)
	set.seed(20)
	X = cbind(1, L$w, L$x)
	y = rpois(L$n, exp(0.4 + 0.3 * L$w))
	sp = fn("poisson_glmm_cluster_sandwich_parts_cpp")(X, y, L$group, c(0.4, 0.3, 0, -6), 40L)
	expect_true(sp$available)
	expect_true(sp$sigma_fixed)
	expect_identical(sp$sigma_fixed_reason, "boundary")
	expect_equal(as.numeric(sp$param_idx), 1:3)
	expect_equal(ncol(sp$score_g), 3L)
	expect_equal(sp$score_g, sp$score_g_full[, 1:3])
	expect_lt(max(abs(sp$bread - solve(sp$information))), 1e-10)
	yb = rbinom(L$n, 1, 0.4)
	spl = fn("logistic_glmm_cluster_sandwich_parts_cpp")(X, yb, L$group, c(0, 0, 0, -5.5), 20L)
	expect_true(spl$sigma_fixed); expect_equal(as.numeric(spl$param_idx), 1:3)
	# interior sigma keeps every parameter
	spi = fn("poisson_glmm_cluster_sandwich_parts_cpp")(X, y, L$group, c(0.4, 0.3, 0, log(0.5)), 40L)
	expect_false(spi$sigma_fixed); expect_equal(as.numeric(spi$param_idx), 1:4)
	# LMM fitted on data with no cluster effect: sigma_b goes to the boundary and its row is dropped
	D = lmm_data(11, sigma_b = 0)
	fit = fn("fast_gaussian_lmm_cpp")(D$X, D$y, D$L$group)
	sp_lmm = fn("gaussian_lmm_cluster_sandwich_parts_cpp")(D$X, D$y, D$L$group, as.numeric(fit$params))
	if (as.numeric(fit$params)[5] <= -5) {
		expect_true(sp_lmm$sigma_fixed); expect_equal(as.numeric(sp_lmm$param_idx), 1:4)
	} else {
		expect_true(sp_lmm$available)
	}
	# Clayton log theta at its upper clamp: flat objective, row dropped
	set.seed(21)
	n = 20; Xc = cbind(1, rbinom(n, 1, 0.5)); yc = rexp(n) + 0.1; dc = rep(1, n)
	pi_c = matrix(0:(n - 1), ncol = 2, byrow = TRUE)
	spc = fn("clayton_weibull_aft_cluster_sandwich_parts_cpp")(Xc, yc, dc, pi_c, integer(0), c(0, 0, 0, 6))
	expect_true(spc$sigma_fixed); expect_identical(spc$sigma_fixed_reason, "boundary")
})
