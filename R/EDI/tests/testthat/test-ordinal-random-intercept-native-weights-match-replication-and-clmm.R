# v1.1.0-TODO-321: the native ordinal random-intercept kernels' case weights (fast_ordinal_clmm_cpp and
# fast_ordinal_glmm_cpp, `weights =`), used by the KK CLMM / KK GLMM Bayesian-bootstrap refits.
# (1) Integer weights equal replicating each row within its cluster with the same kernel (~1e-6).
# (2) Unit weights reproduce the unweighted fit exactly.
# (3) Golden: ordinal::clmm(weights = ) on the same data (integer and Dirichlet-type weights with zeros);
#     clmm's own weights equal its row replication, so (1) + (3) pin the weighting to clmm's.
#     The native kernels use a fixed non-adaptive Gauss-Hermite rule and clmm adaptive quadrature, so
#     that comparison carries a quadrature tolerance (stated per check), not solver tolerance.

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

test_that("native weighted CLMM: integer weights equal within-cluster row replication; unit weights equal unweighted", {
	f = ordinal_ri_fixture()
	set.seed(2)
	wt = sample(0:3, f$n, replace = TRUE, prob = c(0.1, 0.4, 0.3, 0.2))
	idx = rep(seq_len(f$n), wt)
	for (lk in clmm_links) {
		fw = EDI:::fast_ordinal_clmm_cpp(f$X, f$y, f$g, f$K, 0L, link = lk, n_gh = 60L, eps_g = 1e-12,
			weights = as.numeric(wt))
		fr = EDI:::fast_ordinal_clmm_cpp(f$X[idx, ], f$y[idx], f$g[idx], f$K, 0L, link = lk, n_gh = 60L, eps_g = 1e-12)
		expect_true(fw$converged && fr$converged, info = lk)
		expect_equal(fw$params, fr$params, tolerance = 1e-6, info = lk)
		expect_equal(fw$neg_loglik, fr$neg_loglik, tolerance = 1e-8, info = lk)
		f1 = EDI:::fast_ordinal_clmm_cpp(f$X, f$y, f$g, f$K, 0L, link = lk, n_gh = 60L, eps_g = 1e-12, weights = rep(1, f$n))
		f0 = EDI:::fast_ordinal_clmm_cpp(f$X, f$y, f$g, f$K, 0L, link = lk, n_gh = 60L, eps_g = 1e-12)
		expect_identical(f1$params, f0$params, info = lk)
	}
})

test_that("native weighted ordinal GLMM: integer weights equal within-cluster row replication; unit weights equal unweighted", {
	f = ordinal_ri_fixture(seed = 3L)
	set.seed(4)
	wt = sample(0:3, f$n, replace = TRUE, prob = c(0.1, 0.4, 0.3, 0.2))
	idx = rep(seq_len(f$n), wt)
	fw = EDI:::fast_ordinal_glmm_cpp(f$X, f$y, f$g, f$K, 0L, weights = as.numeric(wt))
	fr = EDI:::fast_ordinal_glmm_cpp(f$X[idx, ], f$y[idx], f$g[idx], f$K, 0L)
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

test_that("golden: native weighted CLMM / GLMM vs ordinal::clmm(weights =), integer and Dirichlet weights with zeros", {
	skip_if_not_installed("ordinal")
	f = ordinal_ri_fixture(seed = 5L, G = 60L)
	set.seed(6)
	weight_sets = list(
		integer = sample(0:3, f$n, replace = TRUE, prob = c(0.1, 0.4, 0.3, 0.2)),
		dirichlet = { u = stats::rexp(f$n); u[sample.int(f$n, 6L)] = 0; f$n * u / sum(u) }
	)
	for (ws in names(weight_sets)) {
		wt = as.numeric(weight_sets[[ws]])
		keep = wt > 0
		d = data.frame(y = ordered(f$y), w = f$X[, "w"], x = f$X[, "x"], g = factor(f$g), wt = wt)[keep, ]
		for (lk in clmm_links) {
			info = paste(ws, lk)
			nat = EDI:::fast_ordinal_clmm_cpp(f$X[keep, ], f$y[keep], f$g[keep], f$K, 0L, link = lk, n_gh = 60L,
				eps_g = 1e-12, weights = wt[keep])
			ref = tryCatch(suppressWarnings(ordinal::clmm(y ~ w + x + (1 | g), data = d, weights = wt,
				link = edi_test_clmm_link_name(lk), nAGQ = 25L)), error = function(e) NULL)
			if (is.null(ref)) next
			expect_true(nat$converged, info = info)
			# 60-node non-adaptive vs 25-node adaptive quadrature of the same weighted likelihood (observed
			# 2026-12-14: logit/probit within 3.4e-4; cloglog within 1e-2, the same gap clmm and the native
			# kernel show on the row-replicated data, where weights make the clusters heavier and the
			# non-adaptive rule less accurate; cauchit clmm errors on this fixture and is skipped).
			tol = if (lk == "cloglog") 2e-2 else 1e-3
			expect_equal(nat$b[1L], unname(stats::coef(ref)["w"]), tolerance = tol, scale = 1, info = info)
			expect_equal(nat$neg_loglik, -as.numeric(stats::logLik(ref)), tolerance = 5e-2, scale = 1, info = info)
		}
		# The KK GLMM kernel's 20-node rule is far from clmm's adaptive quadrature at this random-effect
		# variance (observed gap 1.7e-2 to 5.4e-2, the unweighted kernel's model difference), so its weighted
		# fit is checked against the same weighted likelihood under the CLMM kernel with the same 20-node
		# rule (observed 1.1e-7).
		nat = EDI:::fast_ordinal_glmm_cpp(f$X[keep, ], f$y[keep], f$g[keep], f$K, 0L, weights = wt[keep])
		same = EDI:::fast_ordinal_clmm_cpp(f$X[keep, ], f$y[keep], f$g[keep], f$K, 0L, link = "logit", n_gh = 20L,
			eps_g = 1e-12, weights = wt[keep])
		expect_true(nat$converged && same$converged, info = ws)
		expect_equal(nat$params, same$params, tolerance = 1e-5, info = paste(ws, "glmm"))
	}
})
