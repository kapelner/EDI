# v1.1.0-TODO-294 TODO-24
# (plan new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md;
# DECISION-v1.1.0-TODO-294y, owner 2026-12-16: replace multgee with an EDI C++
# ordinal GEE). ordinal_lor_gee_cpp() (src/fast_ordinal_lor_gee.cpp) is the
# proportional-odds local-odds-ratio GEE behind InferenceOrdinalKKGEE, the
# model of multgee::ordLORgee(LORstr = "uniform", link = "logit") for clusters
# of one or two subjects. Checked here:
#   * parity with multgee::ordLORgee (coefficients, robust and naive covariance)
#     on several data sets / seeds, with covariates and treatment only;
#   * exact reproduction of multgee's iterations when given multgee's start,
#     tolerances and local odds ratio;
#   * the local odds ratio = the linear-by-linear Poisson log-linear MLE;
#   * the per-subject and per-pair scores against a coded R reference, their
#     sums ~ 0 at the solution, and the CR0 sandwich from the returned pieces =
#     the robust covariance;
#   * InferenceOrdinalKKGEE's estimate and SE against multgee on KK designs.

lor_gee_fixture = function(seed, n = 90L, K = 4L, q = 2L, n_pairs = 35L, rho = 1) {
	set.seed(seed)
	X = matrix(rnorm(n * q), n, q)
	if (q > 0L) colnames(X) = paste0("x", seq_len(q))
	w = rbinom(n, 1, 0.5)
	gid = c(rep(seq_len(n_pairs), each = 2L), n_pairs + seq_len(n - 2L * n_pairs))
	b = rnorm(max(gid)) * rho
	lat = 0.8 * w + drop(X %*% seq(0.6, -0.4, length.out = q)) + b[gid] + rlogis(n)
	y = as.integer(cut(lat, stats::quantile(lat, seq(0, 1, length.out = K + 1L)), include.lowest = TRUE))
	P = cbind(w = w, X)
	# shuffle rows so pairs are not adjacent (the fit must not rely on order)
	o = sample.int(n)
	list(P = P[o, , drop = FALSE], y = y[o], gid = gid[o])
}

lor_gee_fixtures = function() {
	list(
		lor_gee_fixture(1L, K = 4L, q = 2L),
		lor_gee_fixture(2L, K = 5L, q = 2L, n = 120L, n_pairs = 50L),
		lor_gee_fixture(3L, K = 3L, q = 1L, n = 70L, n_pairs = 30L),
		lor_gee_fixture(4L, K = 4L, q = 0L, n = 80L, n_pairs = 32L),
		lor_gee_fixture(5L, K = 6L, q = 3L, n = 150L, n_pairs = 70L, rho = 2)
	)
}

fit_multgee_ordlorgee = function(fx, ...) {
	dat = data.frame(y = factor(fx$y, ordered = TRUE), fx$P, group_id = fx$gid)
	dat = dat[order(dat$group_id), ]
	f = stats::as.formula(paste("y ~", paste(colnames(fx$P), collapse = " + ")))
	old = options("contrasts")
	on.exit(options(old), add = TRUE)
	m = NULL
	utils::capture.output(m <- suppressWarnings(multgee::ordLORgee(f, data = dat, id = dat$group_id,
		LORstr = "uniform", link = "logit", ...)))
	m
}

multgee_phi = function(m) {
	th = m$local.odds.ratios$theta
	log(th[1L, ncol(th)])
}

# Coded R reference of the GEE pieces at coefficients b with log local odds ratio phi.
lor_gee_reference = function(P, y, gid, b, phi) {
	lev = sort(unique(y))
	K = length(lev)
	yc = match(y, lev)
	q = ncol(P)
	p = K - 1L + q
	xb = if (q > 0L) drop(P %*% b[K - 1L + seq_len(q)]) else rep(0, length(y))
	eta = outer(xb, b[seq_len(K - 1L)], "+")
	Fm = stats::plogis(eta)
	prob = cbind(Fm, 1) - cbind(0, Fm)
	dens = stats::dlogis(eta)
	seed = exp(phi * outer(seq_len(K), seq_len(K)))
	ipf = function(tab, r, cc) {
		for (it in 1:100000) {
			tab = tab * (r / rowSums(tab))
			tab = t(t(tab) * (cc / colSums(tab)))
			if (max(abs(rowSums(tab) - r)) < 1e-15) break
		}
		tab
	}
	Dunit = function(i) {
		D = matrix(0, K - 1L, p)
		for (r in seq_len(K - 1L)) {
			D[r, r] = dens[i, r]
			if (r > 1L) D[r, r - 1L] = -dens[i, r - 1L]
			if (q > 0L) D[r, K - 1L + seq_len(q)] = (dens[i, r] - if (r > 1L) dens[i, r - 1L] else 0) * P[i, ]
		}
		D
	}
	groups = sort(unique(gid))
	scores = matrix(0, length(y), p)
	score_g = matrix(0, length(groups), p)
	I0 = matrix(0, p, p)
	for (g in seq_along(groups)) {
		idx = which(gid == groups[g])
		pr = unlist(lapply(idx, function(i) prob[i, seq_len(K - 1L)]))
		res = unlist(lapply(idx, function(i) as.numeric(yc[i] == seq_len(K - 1L)) - prob[i, seq_len(K - 1L)]))
		D = do.call(rbind, lapply(idx, Dunit))
		V = diag(pr, length(pr)) - tcrossprod(pr)
		if (length(idx) == 2L) {
			joint = ipf(seed, prob[idx[1L], ], prob[idx[2L], ])[seq_len(K - 1L), seq_len(K - 1L)]
			blk = joint - tcrossprod(prob[idx[1L], seq_len(K - 1L)], prob[idx[2L], seq_len(K - 1L)])
			V[seq_len(K - 1L), K - 1L + seq_len(K - 1L)] = blk
			V[K - 1L + seq_len(K - 1L), seq_len(K - 1L)] = t(blk)
		}
		Vr = solve(V, res)
		I0 = I0 + crossprod(D, solve(V, D))
		score_g[g, ] = drop(crossprod(D, Vr))
		for (t in seq_along(idx)) {
			rows = (t - 1L) * (K - 1L) + seq_len(K - 1L)
			scores[idx[t], ] = drop(crossprod(D[rows, , drop = FALSE], Vr[rows]))
		}
	}
	list(scores = scores, score_g = score_g, I0 = I0)
}

test_that("the native ordinal GEE reproduces multgee::ordLORgee (uniform local odds ratios)", {
	skip_if_not_installed("multgee")
	for (fx in lor_gee_fixtures()) {
		fit = EDI:::ordinal_lor_gee_cpp(fx$P, fx$y, fx$gid)
		expect_true(fit$converged)
		# multgee run to convergence: same root
		m_tight = fit_multgee_ordlorgee(fx, control = multgee::LORgee_control(tolerance = 1e-12, maxiter = 200),
			ipfp.ctrl = multgee::ipfp.control(tol = 1e-14, maxit = 100000))
		expect_equal(fit$phi, multgee_phi(m_tight), tolerance = 1e-6)
		expect_equal(unname(fit$coefficients), unname(stats::coef(m_tight)), tolerance = 1e-6)
		expect_equal(unname(fit$robust_vcov), unname(m_tight$robust.variance), tolerance = 1e-6)
		expect_equal(unname(fit$naive_vcov), unname(m_tight$naive.variance), tolerance = 1e-6)
		# multgee at its defaults (what InferenceOrdinalKKGEE reported before): its tolerances
		# (1e-3 relative step, IPF 1e-6) bound the agreement
		m_def = fit_multgee_ordlorgee(fx)
		expect_equal(unname(fit$coefficients), unname(stats::coef(m_def)), tolerance = 1e-4)
		expect_equal(sqrt(diag(fit$robust_vcov)), unname(sqrt(diag(m_def$robust.variance))), tolerance = 1e-4)
	}
})

test_that("given multgee's start, tolerances and local odds ratio, the iterations are multgee's", {
	skip_if_not_installed("multgee")
	for (fx in lor_gee_fixtures()) {
		K = length(unique(fx$y))
		bst = c(stats::qlogis(cumsum(table(fx$y))[-K] / length(fx$y)), rep(0, ncol(fx$P)))
		m = fit_multgee_ordlorgee(fx, bstart = bst)
		fit = EDI:::ordinal_lor_gee_cpp(fx$P, fx$y, fx$gid, start = bst, tol = 1e-3, maxit = 15L,
			ipfp_tol = 1e-6, ipfp_maxit = 200L, phi = multgee_phi(m))
		expect_identical(fit$iterations, as.integer(m$convergence$niter))
		expect_equal(unname(fit$coefficients), unname(stats::coef(m)), tolerance = 1e-10)
		expect_equal(unname(fit$robust_vcov), unname(m$robust.variance), tolerance = 1e-9)
		expect_equal(unname(fit$naive_vcov), unname(m$naive.variance), tolerance = 1e-9)
		expect_equal(unname(fit$linear_predictors), unname(m$linear.predictors[order(order(fx$gid)), , drop = FALSE]),
			tolerance = 1e-10)
	}
})

test_that("the local odds ratio is the linear-by-linear Poisson log-linear MLE of the pair table", {
	for (fx in lor_gee_fixtures()) {
		fit = EDI:::ordinal_lor_gee_cpp(fx$P, fx$y, fx$gid)
		K = length(fit$levels)
		tab = data.frame(counts = as.vector(fit$pair_table), x = rep(seq_len(K), K), y = rep(seq_len(K), each = K))
		keep = tab$x %in% which(rowSums(fit$pair_table) > 0) & tab$y %in% which(colSums(fit$pair_table) > 0)
		ref = stats::glm(counts ~ factor(x) + factor(y) + x:y, family = stats::poisson(), data = tab[keep, ],
			control = stats::glm.control(epsilon = 1e-14, maxit = 200))
		expect_equal(fit$phi, unname(stats::coef(ref)[["x:y"]]), tolerance = 1e-8)
		# the pair table counts each pair once
		expect_equal(sum(fit$pair_table), sum(table(fx$gid) == 2L))
	}
	# an empty category in one position (a zero margin of the pair table): the
	# category-1 responses of second members moved to first members
	fx = lor_gee_fixture(1L, K = 4L, q = 2L)
	pairs = split(seq_along(fx$gid), fx$gid)
	for (pr in pairs[lengths(pairs) == 2L]) {
		yy = fx$y[pr]
		if (yy[2L] == 1L) fx$y[pr] = if (yy[1L] == 1L) c(1L, 2L) else rev(yy)
	}
	fit = EDI:::ordinal_lor_gee_cpp(fx$P, fx$y, fx$gid)
	expect_identical(sum(fit$pair_table[, 1L]), 0)
	K = length(fit$levels)
	tab = data.frame(counts = as.vector(fit$pair_table), x = rep(seq_len(K), K), y = rep(seq_len(K), each = K))
	ref = stats::glm(counts ~ factor(x) + factor(y) + x:y, family = stats::poisson(), data = tab[tab$y != 1L, ],
		control = stats::glm.control(epsilon = 1e-14, maxit = 200))
	expect_equal(fit$phi, unname(stats::coef(ref)[["x:y"]]), tolerance = 1e-8)
	expect_true(fit$converged)
	if (requireNamespace("multgee", quietly = TRUE)) {
		m = fit_multgee_ordlorgee(fx, control = multgee::LORgee_control(tolerance = 1e-12, maxiter = 200),
			ipfp.ctrl = multgee::ipfp.control(tol = 1e-14, maxit = 100000))
		expect_equal(unname(fit$coefficients), unname(stats::coef(m)), tolerance = 1e-6)
	}
})

test_that("per-subject and per-pair scores match a coded R reference, sum to zero at the solution, and give the robust covariance", {
	for (fx in lor_gee_fixtures()) {
		fit = EDI:::ordinal_lor_gee_cpp(fx$P, fx$y, fx$gid)
		sp = fit$sandwich_parts
		p = length(fit$coefficients)
		expect_identical(dim(sp$scores), c(length(fx$y), p))
		expect_identical(dim(sp$score_g), c(length(unique(fx$gid)), p))
		expect_identical(sp$cluster_values[sp$cluster_ids], as.numeric(fx$gid))
		# at the solution
		ref = lor_gee_reference(fx$P, fx$y, fx$gid, fit$coefficients, fit$phi)
		expect_equal(sp$scores, ref$scores, tolerance = 1e-8)
		expect_equal(sp$score_g, ref$score_g, tolerance = 1e-8)
		expect_equal(sp$information, ref$I0, tolerance = 1e-8)
		expect_equal(sp$bread, solve(ref$I0), tolerance = 1e-8)
		# within-pair parts add up to the pair score
		expect_equal(unname(rowsum(sp$scores, sp$cluster_ids)), sp$score_g, tolerance = 1e-12)
		# estimating equations solved
		scale = sqrt(colSums(sp$score_g^2))
		expect_lt(max(abs(colSums(sp$score_g)) / scale), 1e-8)
		expect_equal(colSums(sp$score_g), fit$estimating_equation, tolerance = 1e-12)
		# CR0 sandwich from the pieces = the reported robust covariance
		cr0 = sp$bread %*% crossprod(sp$score_g) %*% sp$bread
		expect_equal(cr0, fit$robust_vcov, tolerance = 1e-10)
		eng = EDI:::hc_meat_cpp(sp$scores, NULL, NULL, sp$bread, "CR0", cluster_ids = sp$cluster_ids)
		expect_equal(eng$vcov, fit$robust_vcov, tolerance = 1e-10)
		# CR1 = CR0 * G / (G - 1) * (n - 1) / (n - p)
		eng1 = EDI:::hc_meat_cpp(sp$scores, NULL, NULL, sp$bread, "CR1", cluster_ids = sp$cluster_ids)
		G = nrow(sp$score_g)
		n = length(fx$y)
		expect_equal(eng1$vcov, fit$robust_vcov * G / (G - 1) * (n - 1) / (n - p), tolerance = 1e-10)
		# away from the solution (maxit = 0 evaluates at the start): scores still match
		b0 = fit$coefficients + seq(-0.1, 0.1, length.out = p)
		fit0 = EDI:::ordinal_lor_gee_cpp(fx$P, fx$y, fx$gid, start = b0, maxit = 0L, phi = fit$phi)
		expect_equal(unname(fit0$coefficients), unname(b0), tolerance = 1e-15)
		ref0 = lor_gee_reference(fx$P, fx$y, fx$gid, b0, fit$phi)
		expect_equal(fit0$sandwich_parts$scores, ref0$scores, tolerance = 1e-8)
		expect_equal(fit0$sandwich_parts$score_g, ref0$score_g, tolerance = 1e-8)
		expect_gt(max(abs(colSums(fit0$sandwich_parts$score_g))), 1e-3)
	}
})

test_that("the native ordinal GEE refuses what multgee refused", {
	fx = lor_gee_fixture(11L)
	# rank-deficient design
	P_dup = cbind(fx$P, dup = fx$P[, "x1"])
	expect_error(EDI:::ordinal_lor_gee_cpp(P_dup, fx$y, fx$gid), "full column rank")
	# two observed categories
	expect_error(EDI:::ordinal_lor_gee_cpp(fx$P, as.numeric(fx$y > 2), fx$gid), "more than two")
	# no pair
	expect_error(EDI:::ordinal_lor_gee_cpp(fx$P, fx$y, seq_along(fx$y)), "no repeated responses")
	# clusters larger than two
	expect_error(EDI:::ordinal_lor_gee_cpp(fx$P, fx$y, rep(1:30, each = 3L)), "one or two members")
	# response codes need not be 1..K: the levels are used in sorted order
	fit = EDI:::ordinal_lor_gee_cpp(fx$P, fx$y, fx$gid)
	fit_codes = EDI:::ordinal_lor_gee_cpp(fx$P, 10 * fx$y + 3, fx$gid)
	expect_equal(fit_codes$coefficients, fit$coefficients, tolerance = 1e-12)
	expect_equal(fit_codes$levels, sort(unique(10 * fx$y + 3)))
	# a perfectly ordered pair table (here an L shape: one member of every pair in the
	# top category, as under separation by treatment) has an infinite MLE of phi: the
	# fit is refused without an error (DECISION-v1.1.0-TODO-294ag)
	gid_l = fx$gid
	y_l = fx$y
	pairs = split(seq_along(gid_l), gid_l)
	pairs = pairs[lengths(pairs) == 2L]
	for (j in seq_along(pairs)) y_l[pairs[[j]][1L + j %% 2L]] = 4L
	fit_l = EDI:::ordinal_lor_gee_cpp(fx$P, y_l, gid_l)
	expect_false(fit_l$available)
	expect_identical(fit_l$unavailable_reason, "association_infinite")
	expect_true(is.na(fit_l$phi))
	expect_null(fit_l$coefficients)
	expect_true(fit$available)
	expect_true(is.na(fit$unavailable_reason))
	# a fixed phi bypasses the estimate, so the same data still fit
	expect_true(EDI:::ordinal_lor_gee_cpp(fx$P, y_l, gid_l, phi = -2)$available)
	# a warm start does not move a converged fit
	fit_ws = EDI:::ordinal_lor_gee_cpp(fx$P, fx$y, fx$gid, start = fit$coefficients + 0.05)
	expect_equal(fit_ws$coefficients, fit$coefficients, tolerance = 1e-9)
})

make_ordinal_kk_design_for_lor_gee = function(seed, n = 80L) {
	set.seed(seed)
	des = DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
	X = des$get_X()
	lat = 0.7 * des$get_w() + 0.8 * X[, "x1"] - 0.5 * X[, "x2"] + rlogis(n)
	des$add_all_subject_responses(as.integer(cut(lat, c(-Inf, -1, 0.3, 1.5, Inf))))
	des
}

test_that("InferenceOrdinalKKGEE's estimate and SE match multgee::ordLORgee on KK designs, with covariates and treatment only", {
	skip_if_not_installed("multgee")
	for (seed in c(21L, 22L, 23L)) {
		des = make_ordinal_kk_design_for_lor_gee(seed)
		for (fml in list(NULL, ~ 1)) {
			inf = if (is.null(fml)) InferenceOrdinalKKGEE$new(des, verbose = FALSE) else
				InferenceOrdinalKKGEE$new(des, model_formula = fml, verbose = FALSE)
			priv = inf$.__enclos_env__$private
			est = inf$compute_estimate()
			priv$shared(estimate_only = FALSE)
			se = priv$cached_values$s_beta_hat_T
			pred_df = priv$gee_predictors_df()
			fx = list(P = as.matrix(pred_df), y = priv$y, gid = EDI:::kk_glmm_group_ids(priv$m, priv$n))
			m_tight = fit_multgee_ordlorgee(fx, control = multgee::LORgee_control(tolerance = 1e-12, maxiter = 200),
				ipfp.ctrl = multgee::ipfp.control(tol = 1e-14, maxit = 100000))
			expect_equal(est, -unname(stats::coef(m_tight)[["w"]]), tolerance = 1e-6)
			expect_equal(se, sqrt(m_tight$robust.variance["w", "w"]), tolerance = 1e-6)
			m_def = fit_multgee_ordlorgee(fx)
			expect_equal(est, -unname(stats::coef(m_def)[["w"]]), tolerance = 1e-4)
			expect_equal(se, sqrt(m_def$robust.variance["w", "w"]), tolerance = 1e-4)
			# the CR0 pieces are cached with the fit and reproduce the SE
			sp = priv$cached_values$ordinal_gee_sandwich_parts
			v = sp$bread %*% crossprod(sp$score_g) %*% sp$bread
			expect_equal(sqrt(v["w", "w"]), se, tolerance = 1e-10)
		}
	}
})
