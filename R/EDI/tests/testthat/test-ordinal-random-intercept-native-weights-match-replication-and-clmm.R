# v1.1.0-TODO-321: the native ordinal random-intercept kernels' case weights (fast_ordinal_clmm_cpp and
# fast_ordinal_glmm_cpp, `weights =`), used by the KK CLMM / KK GLMM Bayesian-bootstrap refits.
# DECISION-v1.1.0-TODO-321c (owner, 2026-12-15): a weight multiplies its cluster's integrated
# log-likelihood (outside the random-effect integral; zero-weight rows dropped, cluster weight = mean of
# its rows' weights). ordinal::clmm(weights = ) instead weights each row inside the integral, so the
# two differ under non-uniform weights.
# (1) Integer cluster weights equal replicating whole clusters with the same kernel (~1e-6).
# (2) Unit weights reproduce the unweighted fit exactly.
# (3) Golden (DECISION-v1.1.0-TODO-321h): integer cluster weights vs ordinal::clmm fitted to the
#     cluster-replicated data, where both conventions describe the same likelihood. The native kernels use
#     a fixed non-adaptive Gauss-Hermite rule and clmm adaptive quadrature, so that comparison carries a
#     quadrature tolerance (stated per check), not solver tolerance.

ordinal_ri_fixture = function(seed = 1L, G = 40L) {
	set.seed(seed)
	g = rep(seq_len(G), each = 2L)
	n = length(g)
	w = rep(c(0, 1), G)
	x = stats::rnorm(n)
	eta = 0.7 * w + 0.4 * x + stats::rnorm(G, 0, 0.9)[g]
	y = as.integer(cut(eta + stats::rlogis(n), c(-Inf, -0.5, 0.8, Inf)))
	list(X = cbind(w = w, x = x), y = y, g = as.integer(g), n = n, K = 3L)
}

clmm_links = c("logit", "probit", "cauchit", "cloglog")

# Rows and new cluster ids of the data with cluster c replicated k[c] times.
ordinal_ri_replicate = function(g, k) {
	members = lapply(seq_along(k), function(c) which(g == c))
	copies = rep(seq_along(k), k)
	list(rows = unlist(members[copies]), g = as.integer(rep(seq_along(copies), lengths(members[copies]))))
}

test_that("native weighted CLMM: integer cluster weights equal cluster replication; unit weights equal unweighted", {
	f = ordinal_ri_fixture()
	set.seed(2)
	k = sample(0:3, max(f$g), replace = TRUE, prob = c(0.1, 0.4, 0.3, 0.2))
	wt = k[f$g]
	r = ordinal_ri_replicate(f$g, k)
	for (lk in clmm_links) {
		fw = EDI:::fast_ordinal_clmm_cpp(f$X, f$y, f$g, f$K, 0L, link = lk, n_gh = 60L, eps_g = 1e-12,
			weights = as.numeric(wt))
		fr = EDI:::fast_ordinal_clmm_cpp(f$X[r$rows, ], f$y[r$rows], r$g, f$K, 0L, link = lk, n_gh = 60L, eps_g = 1e-12)
		expect_true(fw$converged && fr$converged, info = lk)
		expect_equal(fw$params, fr$params, tolerance = 1e-6, info = lk)
		expect_equal(fw$neg_loglik, fr$neg_loglik, tolerance = 1e-8, info = lk)
		f1 = EDI:::fast_ordinal_clmm_cpp(f$X, f$y, f$g, f$K, 0L, link = lk, n_gh = 60L, eps_g = 1e-12, weights = rep(1, f$n))
		f0 = EDI:::fast_ordinal_clmm_cpp(f$X, f$y, f$g, f$K, 0L, link = lk, n_gh = 60L, eps_g = 1e-12)
		expect_identical(f1$params, f0$params, info = lk)
	}
})

test_that("native weighted ordinal GLMM: integer cluster weights equal cluster replication; unit weights equal unweighted", {
	f = ordinal_ri_fixture(seed = 3L)
	set.seed(4)
	k = sample(0:3, max(f$g), replace = TRUE, prob = c(0.1, 0.4, 0.3, 0.2))
	wt = k[f$g]
	r = ordinal_ri_replicate(f$g, k)
	fw = EDI:::fast_ordinal_glmm_cpp(f$X, f$y, f$g, f$K, 0L, weights = as.numeric(wt))
	fr = EDI:::fast_ordinal_glmm_cpp(f$X[r$rows, ], f$y[r$rows], r$g, f$K, 0L)
	expect_true(fw$converged && fr$converged)
	expect_equal(fw$params, fr$params, tolerance = 1e-6)
	expect_equal(fw$neg_loglik, fr$neg_loglik, tolerance = 1e-8)
	f1 = EDI:::fast_ordinal_glmm_cpp(f$X, f$y, f$g, f$K, 0L, weights = rep(1, f$n))
	f0 = EDI:::fast_ordinal_glmm_cpp(f$X, f$y, f$g, f$K, 0L)
	expect_identical(f1$params, f0$params)
})

test_that("native weighted kernels reject malformed weights", {
	f = ordinal_ri_fixture()
	expect_error(EDI:::fast_ordinal_clmm_cpp(f$X, f$y, f$g, f$K, 0L, weights = rep(1, f$n - 1L)), "weights")
	expect_error(EDI:::fast_ordinal_clmm_cpp(f$X, f$y, f$g, f$K, 0L, weights = c(-1, rep(1, f$n - 1L))), "weights")
	expect_error(EDI:::fast_ordinal_glmm_cpp(f$X, f$y, f$g, f$K, 0L, weights = rep(NA_real_, f$n)), "weights")
})

test_that("golden: integer cluster weights vs ordinal::clmm on the cluster-replicated data; GLMM vs CLMM kernel", {
	skip_if_not_installed("ordinal")
	f = ordinal_ri_fixture(seed = 5L, G = 60L)
	set.seed(6)
	k = sample(0:3, max(f$g), replace = TRUE, prob = c(0.1, 0.4, 0.3, 0.2))
	wt = as.numeric(k[f$g])
	keep = wt > 0
	r = ordinal_ri_replicate(f$g, k)
	d = data.frame(y = ordered(f$y), w = f$X[, "w"], x = f$X[, "x"])[r$rows, ]
	d$g = factor(r$g)
	for (lk in clmm_links) {
		nat = EDI:::fast_ordinal_clmm_cpp(f$X[keep, ], f$y[keep], f$g[keep], f$K, 0L, link = lk, n_gh = 60L,
			eps_g = 1e-12, weights = wt[keep])
		ref = tryCatch(suppressWarnings(ordinal::clmm(y ~ w + x + (1 | g), data = d,
			link = edi_test_clmm_link_name(lk), nAGQ = 25L)), error = function(e) NULL)
		if (is.null(ref)) next
		expect_true(nat$converged, info = lk)
		# 60-node non-adaptive vs 25-node adaptive quadrature of the same likelihood (the replicated data's
		# heavier clusters make the non-adaptive rule less accurate; tolerances as for the unweighted goldens:
		# logit / probit 1e-3, cloglog 2e-2).
		tol = if (lk == "cloglog") 2e-2 else 1e-3
		expect_equal(nat$b[1L], unname(stats::coef(ref)["w"]), tolerance = tol, scale = 1, info = lk)
		expect_equal(nat$neg_loglik, -as.numeric(stats::logLik(ref)), tolerance = 5e-2, scale = 1, info = lk)
	}
	# The KK GLMM kernel's weighted fit equals the same weighted likelihood under the CLMM kernel with the
	# same 20-node rule (integer and Dirichlet-type cluster weights).
	dir = { u = stats::rexp(max(f$g)); u[sample.int(max(f$g), 4L)] = 0; max(f$g) * u / sum(u) }
	for (ws in list(integer = wt, dirichlet = dir[f$g])) {
		kp = ws > 0
		nat = EDI:::fast_ordinal_glmm_cpp(f$X[kp, ], f$y[kp], f$g[kp], f$K, 0L, weights = ws[kp])
		same = EDI:::fast_ordinal_clmm_cpp(f$X[kp, ], f$y[kp], f$g[kp], f$K, 0L, link = "logit", n_gh = 20L,
			eps_g = 1e-12, weights = ws[kp])
		expect_true(nat$converged && same$converged)
		expect_equal(nat$params, same$params, tolerance = 1e-5)
	}
})
