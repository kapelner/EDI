# DECISION-v1.1.0-TODO-321c (owner, 2026-12-15): in every native random-effect kernel that takes case
# weights, the weight multiplies each cluster's integrated log-likelihood,
#   w_g * log int prod_i f(y_gi | u) phi(u) du        (outside the integral),
# so an integer cluster weight equals replicating the whole cluster and a zero weight equals dropping
# it. Row-level weight vectors map to cluster weights by one shared rule (glmm::cluster_case_weights()
# in src/_glmm_engine.h): rows of weight 0 are removed, and a cluster's weight is the mean of its
# remaining rows' weights. Kernels covered: fast_poisson_glmm_cpp (row_weights), fast_ordinal_clmm_cpp
# and fast_ordinal_glmm_cpp (weights), fast_gaussian_lmm_cpp / fast_gaussian_lmm_gls_cpp (weights),
# fast_clogit_plus_glmm_cpp (weights_conc on the GLMM part) and fast_hurdle_poisson_glmm_cpp
# (row_weights, already outside before the ruling).
# Each kernel: (1) integer cluster weights == replicating clusters (estimates and the fitted information,
# so the score and information are weighted the same way); (2) a zero-weight cluster == dropping it;
# (3) unit weights == no weights; (4) weights varying within a cluster == every row carrying its
# cluster's mean weight (the documented rule).

# KK-like layout: G matched pairs plus R reservoir singletons, each its own cluster.
re_weights_layout = function(G, R) {
	g = c(rep(seq_len(G), each = 2L), G + seq_len(R))
	w = c(rep(c(0, 1), G), rep(c(0, 1), length.out = R))
	list(g = as.integer(g), w = w, n = length(g), n_clusters = G + R)
}

# Rows and new (contiguous) cluster ids of the data with cluster c replicated k[c] times.
re_weights_replicate = function(g, k) {
	members = lapply(seq_along(k), function(c) which(g == c))
	copies = rep(seq_along(k), k)
	rows = unlist(members[copies])
	list(rows = rows, g = as.integer(rep(seq_along(copies), lengths(members[copies]))))
}

re_weights_draw = function(n_clusters, seed) {
	set.seed(seed)
	k = sample(0:3, n_clusters, replace = TRUE, prob = c(0.15, 0.35, 0.3, 0.2))
	k[1L] = 0L  # at least one dropped cluster
	k
}

# Row weights that vary within each pair but average to the cluster weight cw.
re_weights_within_varying = function(g, cw) {
	rw = cw[g]
	for (c in unique(g)) {
		ii = which(g == c)
		if (length(ii) == 2L && cw[c] > 0) rw[ii] = cw[c] * c(0.6, 1.4)
	}
	rw
}

test_that("Poisson GLMM: cluster weights multiply the integrated log-likelihood", {
	L = re_weights_layout(G = 30L, R = 10L)
	set.seed(31)
	x = stats::rnorm(L$n)
	b = stats::rnorm(L$n_clusters, 0, 0.6)[L$g]
	y = stats::rpois(L$n, exp(0.4 + 0.5 * L$w + 0.3 * x + b))
	X = cbind(1, w = L$w, x = x)
	k = re_weights_draw(L$n_clusters, 32L)
	r = re_weights_replicate(L$g, k)
	fit = function(...) EDI:::fast_poisson_glmm_cpp(..., j_T = 1L, eps_g = 1e-10, maxit = 1000L)
	fw = fit(X, y, L$g, row_weights = k[L$g])
	fr = fit(X[r$rows, ], y[r$rows], r$g)
	expect_true(fw$converged && fr$converged)
	expect_equal(fw$b, fr$b, tolerance = 1e-7)
	expect_equal(fw$log_sigma, fr$log_sigma, tolerance = 1e-6)
	expect_equal(fw$neg_loglik, fr$neg_loglik, tolerance = 1e-9)
	expect_equal(fw$fisher_information, fr$fisher_information, tolerance = 1e-6)
	expect_equal(fw$ssq_b_T, fr$ssq_b_T, tolerance = 1e-6)
	# Zero-weight clusters == dropping them.
	keep = k[L$g] > 0
	fd = fit(X[keep, ], y[keep], L$g[keep], row_weights = k[L$g][keep])
	expect_equal(fw$b, fd$b, tolerance = 1e-8)
	# Unit weights == unweighted; within-cluster variation == the cluster mean.
	f0 = fit(X, y, L$g)
	f1 = fit(X, y, L$g, row_weights = rep(1, L$n))
	expect_identical(f1$b, f0$b)
	expect_identical(f1$neg_loglik, f0$neg_loglik)
	fv = fit(X, y, L$g, row_weights = re_weights_within_varying(L$g, k))
	expect_equal(fv$b, fw$b, tolerance = 1e-7)
	expect_error(fit(X, y, L$g, row_weights = c(-1, rep(1, L$n - 1L))), "row_weights")
})

test_that("ordinal CLMM (all links) and ordinal GLMM: cluster weights multiply the integrated log-likelihood", {
	L = re_weights_layout(G = 40L, R = 8L)
	set.seed(41)
	x = stats::rnorm(L$n)
	eta = 0.7 * L$w + 0.4 * x + stats::rnorm(L$n_clusters, 0, 0.9)[L$g]
	y = as.integer(cut(eta + stats::rlogis(L$n), c(-Inf, -0.5, 0.8, Inf)))
	X = cbind(w = L$w, x = x)
	k = re_weights_draw(L$n_clusters, 42L)
	r = re_weights_replicate(L$g, k)
	keep = k[L$g] > 0
	for (lk in c("logit", "probit", "cauchit", "cloglog")) {
		fit = function(...) EDI:::fast_ordinal_clmm_cpp(..., K = 3L, j_T = 0L, link = lk, n_gh = 30L, eps_g = 1e-10)
		fw = fit(X, y, L$g, weights = as.numeric(k[L$g]))
		fr = fit(X[r$rows, ], y[r$rows], r$g)
		expect_true(fw$converged && fr$converged, info = lk)
		expect_equal(fw$params, fr$params, tolerance = 1e-6, info = lk)
		expect_equal(fw$neg_loglik, fr$neg_loglik, tolerance = 1e-9, info = lk)
		fd = fit(X[keep, ], y[keep], L$g[keep], weights = as.numeric(k[L$g][keep]))
		expect_equal(fw$params, fd$params, tolerance = 1e-7, info = lk)
		fv = fit(X, y, L$g, weights = re_weights_within_varying(L$g, k))
		expect_equal(fv$params, fw$params, tolerance = 1e-7, info = lk)
		f0 = fit(X, y, L$g)
		f1 = fit(X, y, L$g, weights = rep(1, L$n))
		expect_identical(f1$params, f0$params, info = lk)
	}
	fit = function(...) EDI:::fast_ordinal_glmm_cpp(..., K = 3L, j_T = 0L, eps_g = 1e-10)
	fw = fit(X, y, L$g, weights = as.numeric(k[L$g]))
	fr = fit(X[r$rows, ], y[r$rows], r$g)
	expect_true(fw$converged && fr$converged)
	expect_equal(fw$params, fr$params, tolerance = 1e-6)
	expect_equal(fw$neg_loglik, fr$neg_loglik, tolerance = 1e-9)
	fd = fit(X[keep, ], y[keep], L$g[keep], weights = as.numeric(k[L$g][keep]))
	expect_equal(fw$params, fd$params, tolerance = 1e-6)
	fv = fit(X, y, L$g, weights = re_weights_within_varying(L$g, k))
	expect_equal(fv$params, fw$params, tolerance = 1e-6)
	f0 = fit(X, y, L$g)
	f1 = fit(X, y, L$g, weights = rep(1, L$n))
	expect_identical(f1$params, f0$params)
	expect_error(fit(X, y, L$g, weights = rep(NA_real_, L$n)), "weights")
})

test_that("Gaussian LMM (fit and GLS): cluster weights multiply the marginal Gaussian log-density", {
	L = re_weights_layout(G = 30L, R = 12L)
	set.seed(51)
	x = stats::rnorm(L$n)
	y = 0.5 * L$w + x + stats::rnorm(L$n_clusters, 0, 0.8)[L$g] + stats::rnorm(L$n)
	X = cbind(1, w = L$w, x = x)
	k = re_weights_draw(L$n_clusters, 52L)
	r = re_weights_replicate(L$g, k)
	fit = function(...) EDI:::fast_gaussian_lmm_cpp(..., eps_g = 1e-10, maxit = 1000L)
	fw = fit(X, y, L$g, weights = as.numeric(k[L$g]))
	fr = fit(X[r$rows, ], y[r$rows], r$g)
	expect_true(fw$converged && fr$converged)
	# Same likelihood from different starts; the L-BFGS stopping rule leaves ~3e-7 (observed 2026-12-15).
	expect_equal(fw$b, fr$b, tolerance = 1e-6)
	expect_equal(fw$neg_loglik, fr$neg_loglik, tolerance = 1e-9)
	expect_equal(fw$ssq_b_T, fr$ssq_b_T, tolerance = 1e-5)
	keep = k[L$g] > 0
	fd = fit(X[keep, ], y[keep], L$g[keep], weights = as.numeric(k[L$g][keep]))
	expect_equal(fw$b, fd$b, tolerance = 1e-8)
	fv = fit(X, y, L$g, weights = re_weights_within_varying(L$g, k))
	expect_equal(fv$b, fw$b, tolerance = 1e-8)
	f0 = fit(X, y, L$g)
	f1 = fit(X, y, L$g, weights = rep(1, L$n))
	expect_identical(f1$b, f0$b)
	expect_identical(f1$neg_loglik, f0$neg_loglik)
	gls = function(...) as.numeric(EDI:::fast_gaussian_lmm_gls_cpp(..., log_sigma_e = 0.1, log_sigma_b = -0.3))
	expect_equal(gls(X, y, L$g, weights = as.numeric(k[L$g])), gls(X[r$rows, ], y[r$rows], r$g), tolerance = 1e-10)
	expect_equal(gls(X, y, L$g, weights = re_weights_within_varying(L$g, k)), gls(X, y, L$g, weights = as.numeric(k[L$g])),
		tolerance = 1e-10)
})

test_that("conditional logit + GLMM: concordant-cluster weights multiply the GLMM part's integrated log-likelihood", {
	set.seed(61)
	G_conc = 30L
	R = 10L
	g_conc = c(rep(seq_len(G_conc), each = 2L), G_conc + seq_len(R))
	n_conc = length(g_conc)
	w_conc = c(rep(c(0, 1), G_conc), rep(c(0, 1), length.out = R))
	x_conc = stats::rnorm(n_conc)
	u = stats::rnorm(G_conc + R, 0, 0.8)[g_conc]
	y_conc = stats::rbinom(n_conc, 1, stats::plogis(-0.2 + 0.6 * w_conc + 0.4 * x_conc + u))
	X_conc = cbind(1, w = w_conc, x = x_conc)
	n_disc = 25L
	X_disc = cbind(w = 1, x = stats::rnorm(n_disc))
	y_disc = stats::rbinom(n_disc, 1, stats::plogis(0.6 + 0.4 * X_disc[, "x"]))
	k = re_weights_draw(G_conc + R, 62L)
	k[k == 0L] = 1L  # the kernel requires positive weights (callers drop zero-weight rows first)
	kd = sample(1:3, n_disc, replace = TRUE)
	r = re_weights_replicate(g_conc, k)
	rd = rep(seq_len(n_disc), kd)
	fit = function(Xd, yd, Xc, yc, gc, ...) EDI:::fast_clogit_plus_glmm_cpp(Xd, yd, Xc, yc, as.integer(gc), TRUE, TRUE,
		eps_g = 1e-10, maxit = 1000L, ...)
	fw = fit(X_disc, y_disc, X_conc, y_conc, g_conc, weights_disc = as.numeric(kd), weights_conc = as.numeric(k[g_conc]))
	fr = fit(X_disc[rd, , drop = FALSE], y_disc[rd], X_conc[r$rows, ], y_conc[r$rows], r$g)
	expect_true(isTRUE(fw$converged) && isTRUE(fr$converged))
	expect_equal(fw$b, fr$b, tolerance = 1e-6)
	expect_equal(fw$neg_loglik, fr$neg_loglik, tolerance = 1e-9)
	expect_equal(fw$fisher_information, fr$fisher_information, tolerance = 1e-5)
	fv = fit(X_disc, y_disc, X_conc, y_conc, g_conc, weights_disc = as.numeric(kd),
		weights_conc = re_weights_within_varying(g_conc, k))
	expect_equal(fv$b, fw$b, tolerance = 1e-7)
	f0 = fit(X_disc, y_disc, X_conc, y_conc, g_conc)
	f1 = fit(X_disc, y_disc, X_conc, y_conc, g_conc, weights_disc = rep(1, n_disc), weights_conc = rep(1, n_conc))
	expect_identical(f1$b, f0$b)
})

test_that("hurdle-Poisson GLMM (the reference kernel) follows the same within-cluster rule", {
	L = re_weights_layout(G = 40L, R = 0L)
	set.seed(71)
	x = stats::rnorm(L$n)
	y = stats::rpois(L$n, exp(0.3 + 0.5 * L$w + 0.3 * x + stats::rnorm(L$n_clusters, 0, 0.5)[L$g]))
	y[stats::rbinom(L$n, 1, 0.3) == 1] = 0
	X = cbind(1, w = L$w, x = x)
	k = re_weights_draw(L$n_clusters, 72L)
	fit = function(...) EDI:::fast_hurdle_poisson_glmm_cpp(..., j_T = 1L, eps_g = 1e-10, maxit = 1000L)
	fw = fit(X, y, L$g, row_weights = as.numeric(k[L$g]))
	# The rule is applied to the positive-count rows (the truncated component's rows), so the
	# within-pair variation is only placed on pairs whose two counts are both positive.
	both_positive = vapply(seq_len(L$n_clusters), function(c) all(y[L$g == c] > 0), logical(1))
	rw_pos_only = re_weights_within_varying(L$g, k)
	single = !both_positive[L$g]
	rw_pos_only[single] = k[L$g][single]
	fv = fit(X, y, L$g, row_weights = rw_pos_only)
	expect_true(fw$converged && fv$converged)
	expect_equal(fv$params, fw$params, tolerance = 1e-7)
})
