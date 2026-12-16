# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) plan TODO-11, test 8's tier-4 LMM and GLMM / CLMM /
# frailty rows, the "goldens" leg: the designs of test-robust-se-df-parity-random-effects-tier.R (same seeds) and the
# reference values of every random-effects class x CR type cell that test checks, for
# test-robust-se-df-goldens-random-effects-tier.R and its generator
# R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_random_effects.R.
#
# Every reference is computed from the data (response, treatment, covariates, censoring) and the design's KK pairs
# (reservoir subjects as singleton clusters) alone, never from an EDI fit, kernel or constructed rows:
#   * Gaussian LMM: lme4::lmer(REML = FALSE) + clubSandwich::vcovCR / coef_test (CR0, CR1S, CR2, CR3, Satterthwaite);
#   * reservoir logit (InferenceIncidKKCondLogitGLMMOneLik, no random effect): its rows rebuilt in R (one difference row
#     x_T - x_C per discordant pair, one row per reservoir subject), glm() + sandwich::vcovCL / clubSandwich, each row
#     its own cluster;
#   * Poisson GLMM: lme4::glmer(nAGQ = 25) + merDeriv::estfun / vcov(full, observed) (Wang & Merkle 2018);
#   * ordinal GLMM, CLMM (logit), clogit + GLMM (proportion), log-normal and Clayton log-gamma Weibull frailty: each
#     cluster's marginal log-likelihood coded in R from the model the C++ fits (cutpoints alpha_1 + cumulative
#     exp(log-differences), logit P(Y <= k | u) = alpha_k - x'beta - u; plain Gauss-Hermite with the class's node count
#     (ordinal GLMM 20, CLMM 60, clogit + GLMM 20); adaptive Gauss-Hermite centred at each cluster's mode for the
#     log-normal frailty (40 nodes vs the class's 30); the Clayton pair likelihood in closed form), MAXIMIZED here
#     (optim, then Newton steps on numDeriv derivatives), with the cluster sandwich B (sum_g U_g U_g') B from numDeriv
#     jacobian (U) and hessian (B = -H^-1). The variance component sits at EDI's clamp |log sigma| <= 8 (Clayton log theta
#     <= 6); when the reference's own optimum reaches |log sigma| >= 5 (Clayton: log theta <= -5 or >= 6) it is held at
#     that value and left out of the sandwich (DECISION-v1.1.0-TODO-294am, pending).
# CR0b = CR0a G / (G - 1), CR1 = CR0a G / (G - 1) (n - 1) / (n - k): n the rows the likelihood is fitted on, k the
# parameters in the sandwich (DECISION-v1.1.0-TODO-294aq, pending). Tolerances are the live test's.
# Not stored: the CLMM probit / cauchit / cloglog links (smoke-checked only by the live test).

rsgre_design = function(rt, n = 60, seed = 1, sd_pair = 0.8) {
	set.seed(seed)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des = DesignSeqOneByOneKK21$new(n = n, response_type = rt, verbose = FALSE)
	for (i in seq_len(n)) {
		w = des$add_one_subject_to_experiment_and_assign(X[i, ])
		eta = 0.5 * w + 0.4 * X$x1[i] + rnorm(1, 0, sd_pair)
		y = switch(rt,
			incidence = rbinom(1, 1, plogis(eta - 0.3)),
			count = rpois(1, exp(eta)),
			proportion = if (runif(1) < 0.5) rbinom(1, 1, plogis(eta)) else plogis(eta + rnorm(1, 0, 0.5)),
			continuous = eta + stats::rt(1, 3),
			ordinal = sample(1:4, 1, prob = c(1, exp(eta), exp(2 * eta), exp(3 * eta))),
			survival = rexp(1, exp(-eta)))
		if (rt == "survival" && runif(1) < 0.2) des$add_one_subject_response(i, y_L = y, y_R = Inf) else des$add_one_subject_response(i, y)
	}
	des
}

# case -> class, response type, seed, sd_pair (the live test's)
RSGRE_CASES = list(
	lmm = list(class = "InferenceContinKKGLMM", rt = "continuous", seed = 3, sd_pair = 0.8),
	reservoir_logit = list(class = "InferenceIncidKKCondLogitGLMMOneLik", rt = "incidence", seed = 4, sd_pair = 0.8),
	poisson_glmm = list(class = "InferenceCountKKGLMM", rt = "count", seed = 5, sd_pair = 0.8),
	ordinal_glmm = list(class = "InferenceOrdinalKKGLMM", rt = "ordinal", seed = 6, sd_pair = 0.8),
	clmm_logit = list(class = "InferenceOrdinalKKCLMM", rt = "ordinal", seed = 7, sd_pair = 0.8),
	clogit_glmm = list(class = "InferencePropKKGLMM", rt = "proportion", seed = 8, sd_pair = 1.5),
	frailty_normal = list(class = "InferenceSurvivalGLMMWeibullFrailtyNormalOneLik", rt = "survival", seed = 9, sd_pair = 0.8),
	frailty_clayton = list(class = "InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik", rt = "survival", seed = 9, sd_pair = 0.8)
)

rsgre_build = function(case) {
	k = RSGRE_CASES[[case]]
	inf = suppressWarnings(suppressMessages(get(k$class, envir = asNamespace("EDI"))$new(rsgre_design(k$rt, seed = k$seed, sd_pair = k$sd_pair), verbose = FALSE)))
	invisible(suppressWarnings(inf$compute_estimate()))
	inf
}

# The analysis data of a case: response, treatment, covariates, censoring and the design's KK pair index m (0 for
# reservoir subjects).
rsgre_frame = function(inf) {
	p = inf$.__enclos_env__$private
	X = as.data.frame(p$get_X())
	m = as.integer(p$m); m[is.na(m)] = 0L
	out = data.frame(y = as.numeric(p$y), w = as.numeric(p$w), x1 = X$x1, x2 = X$x2, m = m)
	if (!is.null(p$dead)) out$dead = as.numeric(p$dead)
	out
}

# clusters: KK pairs, reservoir subjects as singletons
rsgre_groups = function(m) { g = m; r = which(g == 0L); if (length(r)) g[r] = max(c(0L, m)) + seq_along(r); g }

# per pair (in pair order): treated row, control row
rsgre_pairs = function(d) {
	ks = sort(unique(d$m[d$m > 0L]))
	cbind(t = vapply(ks, function(k) which(d$m == k & d$w == 1), 1L), c = vapply(ks, function(k) which(d$m == k & d$w == 0), 1L))
}

rsgre_lse = function(v) { m = max(v); m + log(sum(exp(v - m))) }
rsgre_gh = function(n) {
	J = matrix(0, n, n)
	for (i in seq_len(n - 1)) J[i, i + 1] = J[i + 1, i] = sqrt(i / 2)
	es = eigen(J, symmetric = TRUE)
	o = order(es$values)
	list(nodes = es$values[o], w = sqrt(pi) * es$vectors[1, o]^2, lw = log(sqrt(pi) * es$vectors[1, o]^2) - 0.5 * log(pi))
}

# Maximizes sum(ll_vec(th)): optim BFGS from `start` (the last parameter boxed to [lo, hi] by L-BFGS-B), then holds the
# last parameter where `hold(th_last)` is TRUE, then Newton steps on numDeriv gradient / Hessian over the free set.
rsgre_maximize = function(ll_vec, start, lo = -8, hi = 8, hold = function(v) abs(v) >= 5) {
	P = length(start)
	f = function(t) { v = -sum(ll_vec(t)); if (is.finite(v)) v else 1e100 }
	o = stats::optim(start, f, method = "L-BFGS-B", lower = c(rep(-Inf, P - 1L), lo), upper = c(rep(Inf, P - 1L), hi),
		control = list(factr = 1, pgtol = 0, maxit = 5000))
	th = o$par
	o = stats::optim(th, function(t) f(c(t[-P], min(hi, max(lo, t[P])))), method = "BFGS", control = list(reltol = 1e-15, maxit = 5000))
	th = o$par; th[P] = min(hi, max(lo, th[P]))
	free = if (hold(th[P])) seq_len(P - 1L) else seq_len(P)
	full = function(tf) { t = th; t[free] = tf; t }
	for (it in 1:30) {
		g = numDeriv::grad(function(tf) sum(ll_vec(full(tf))), th[free])
		if (max(abs(g)) < 1e-9) break
		H = numDeriv::hessian(function(tf) sum(ll_vec(full(tf))), th[free])
		th[free] = th[free] - solve(H, g)
	}
	list(par = th, free = free, grad = max(abs(g)))
}

# numDeriv cluster sandwich at `par` over `free`: treatment-row CR0a variance and k
rsgre_cr0 = function(ll_vec, par, free, j) {
	full = function(tf) { th = par; th[free] = tf; th }
	U = numDeriv::jacobian(function(tf) ll_vec(full(tf)), par[free])
	H = numDeriv::hessian(function(tf) sum(ll_vec(full(tf))), par[free])
	B = solve(-H); B = (B + t(B)) / 2
	V = B %*% crossprod(U) %*% B
	jj = which(free == j)
	list(v0 = V[jj, jj], k = length(free), G = nrow(U))
}

# log sum_q exp(L[g, q] + lw[q]) per row g of L
rsgre_rowlse = function(L, lw) { L = sweep(L, 2L, lw, `+`); m = apply(L, 1L, max); m + log(rowSums(exp(L - m))) }

# cumulative-logit cluster log-likelihoods, plain Gauss-Hermite with `n_gh` nodes; th = (alpha_1, log diffs, beta, log sigma)
rsgre_cumlogit_ll = function(X, y, grp, K, n_gh) {
	rule = rsgre_gh(n_gh); P = (K - 1L) + ncol(X) + 1L; gi = match(grp, sort(unique(grp)))
	function(th) {
		alpha = cumsum(c(th[1], exp(th[seq_len(K - 2L) + 1L])))
		lo = c(-Inf, alpha)[y]; up = c(alpha, Inf)[y]
		E = drop(X %*% th[K:(P - 1L)]) + outer(rep(1, length(y)), sqrt(2) * exp(th[P]) * rule$nodes)
		rsgre_rowlse(rowsum(log(pmax(plogis(up - E) - plogis(lo - E), 1e-300)), gi, reorder = TRUE), rule$lw)
	}
}

rsgre_cumlogit_start = function(X, y, K) {
	f = suppressWarnings(MASS::polr(factor(y, ordered = TRUE) ~ X, method = "logistic"))
	z = unname(f$zeta)
	c(z[1], log(diff(z)), unname(stats::coef(f)), log(0.5))
}

rsgre_reference_case = function(case) {
	k = RSGRE_CASES[[case]]; cl = k$class
	inf = rsgre_build(case)
	d = rsgre_frame(inf)
	grp = rsgre_groups(d$m); G = length(unique(grp)); n = nrow(d)
	X4 = cbind(1, d$w, d$x1, d$x2)
	cells = switch(case,
	lmm = {
		g = factor(grp); y = d$y
		fit = lme4::lmer(y ~ X4 - 1 + (1 | g), REML = FALSE, control = lme4::lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 1e5)))
		est = unname(lme4::fixef(fit)[2])
		ref = function(type) sqrt(as.matrix(clubSandwich::vcovCR(fit, cluster = g, type = type))[2, 2])
		ct = clubSandwich::coef_test(fit, vcov = "CR2", cluster = g, test = "Satterthwaite")
		r = "lme4::lmer(REML = FALSE) + clubSandwich::vcovCR / coef_test"
		rbind(rseg_cell(case, cl, "kk", "CR0a", "clusters", est, ref("CR0"), G - 1, 1e-4, 2e-4, reference = r),
			rseg_cell(case, cl, "kk", "CR0b", "clusters", est, ref("CR0") * sqrt(G / (G - 1)), G - 1, 1e-4, 2e-4, reference = r),
			rseg_cell(case, cl, "kk", "CR1", "clusters", est, ref("CR1S"), G - 1, 1e-4, 2e-4, reference = r),
			rseg_cell(case, cl, "kk", "CR2b", "bell_mccaffrey", est, ref("CR2"), ct$df_Satt[2], 1e-4, 2e-4, tol_df = 1e-3, reference = r),
			rseg_cell(case, cl, "kk", "CR3", "clusters", est, ref("CR3"), G - 1, 1e-4, 2e-4, reference = r))
	},
	reservoir_logit = {
		pr = rsgre_pairs(d)
		dy = d$y[pr[, "t"]] - d$y[pr[, "c"]]; disc = which(abs(dy) == 1)
		Xd = cbind(0, 1, d$x1[pr[disc, "t"]] - d$x1[pr[disc, "c"]], d$x2[pr[disc, "t"]] - d$x2[pr[disc, "c"]])
		res = which(d$m == 0L)
		Z = rbind(Xd, X4[res, , drop = FALSE]); y = c((dy[disc] + 1) / 2, d$y[res]); id = seq_len(nrow(Z))
		gf = suppressWarnings(stats::glm(y ~ Z - 1, family = stats::binomial(), control = stats::glm.control(epsilon = 1e-14, maxit = 100)))
		est = unname(stats::coef(gf)[2]); N = nrow(Z)
		v = function(type, ...) sandwich::vcovCL(gf, cluster = id, type = type, ...)[2, 2]
		cr = function(type) as.matrix(clubSandwich::vcovCR(gf, cluster = id, type = type))[2, 2]
		ct = clubSandwich::coef_test(gf, vcov = "CR2", cluster = id, test = "Satterthwaite")
		r = "rows rebuilt in R; glm() + sandwich::vcovCL / clubSandwich::vcovCR / coef_test"
		rbind(rseg_cell(case, cl, "kk", "CR0a", "clusters", est, sqrt(v("HC0", cadjust = FALSE)), N - 1, 1e-6, 1e-6, reference = r),
			rseg_cell(case, cl, "kk", "CR0b", "clusters", est, sqrt(v("HC0")), N - 1, 1e-6, 1e-6, reference = r),
			rseg_cell(case, cl, "kk", "CR1", "clusters", est, sqrt(v("HC1")), N - 1, 1e-6, 1e-6, reference = r),
			rseg_cell(case, cl, "kk", "CR2b", "bell_mccaffrey", est, sqrt(cr("CR2")), ct$df_Satt[2], 1e-6, 1e-6, tol_df = 1e-4, reference = r),
			rseg_cell(case, cl, "kk", "CR3", "clusters", est, sqrt(cr("CR3")), N - 1, 1e-6, 1e-6, reference = r))
	},
	poisson_glmm = {
		g = factor(grp); y = d$y
		gm = lme4::glmer(y ~ X4 - 1 + (1 | g), family = stats::poisson(), nAGQ = 25,
			control = lme4::glmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 1e5)))
		sig = as.numeric(attr(lme4::VarCorr(gm)$g, "stddev"))
		if (log(sig) <= -5) stop("poisson_glmm: sigma_b at its boundary in the reference fit")
		U = as.matrix(merDeriv::estfun.glmerMod(gm, ranpar = "sd"))
		B = as.matrix(merDeriv::vcov.glmerMod(gm, full = TRUE, ranpar = "sd", information = "observed"))
		v0 = unname((B %*% crossprod(U) %*% B)[2, 2])
		rseg_cr01_cells(case, cl, "kk", unname(lme4::fixef(gm)[2]), v0, G, n, ncol(X4) + 1L, 5e-3, 5e-3,
			reference = "lme4::glmer(nAGQ = 25) + merDeriv estfun / vcov(full, observed)")
	},
	ordinal_glmm = , clmm_logit = {
		n_gh = if (identical(case, "ordinal_glmm")) 20L else 60L
		X = cbind(d$w, d$x1, d$x2); yl = sort(unique(d$y)); y = match(d$y, yl); K = length(yl)
		ll = rsgre_cumlogit_ll(X, y, grp, K, n_gh)
		fit = rsgre_maximize(ll, rsgre_cumlogit_start(X, y, K))
		ref = rsgre_cr0(ll, fit$par, fit$free, K)
		rseg_cr01_cells(case, cl, "kk", fit$par[K], ref$v0, ref$G, n, ref$k, 1e-4, 1e-4,
			reference = sprintf("R-coded cumulative-logit GLMM (plain GH, %d nodes) maximized here + numDeriv cluster sandwich", n_gh))
	},
	clogit_glmm = {
		pr = rsgre_pairs(d)
		dy = d$y[pr[, "t"]] - d$y[pr[, "c"]]; disc = which(abs(dy) == 1)
		Xd = cbind(1, d$x1[pr[disc, "t"]] - d$x1[pr[disc, "c"]], d$x2[pr[disc, "t"]] - d$x2[pr[disc, "c"]]); yd = (dy[disc] + 1) / 2
		conc_rows = c(as.integer(pr[-disc, ]), which(d$m == 0L))
		Xc = X4[conc_rows, , drop = FALSE]; yc = d$y[conc_rows]; gc = grp[conc_rows]
		gids = sort(unique(gc)); gi = match(gc, gids)
		rule = rsgre_gh(20); nd = length(yd); P = 5L
		ll = function(th) {
			ed = drop(Xd %*% th[2:4]); E = drop(Xc %*% th[1:4]) + outer(rep(1, length(yc)), sqrt(2) * exp(th[P]) * rule$nodes)
			c(yd * ed - log1p(exp(ed)), rsgre_rowlse(rowsum(yc * E - log1p(exp(E)), gi, reorder = TRUE), rule$lw))
		}
		st = c(unname(stats::coef(suppressWarnings(stats::glm(yc ~ Xc - 1, family = stats::quasibinomial())))), 0)
		fit = rsgre_maximize(ll, st)
		ref = rsgre_cr0(ll, fit$par, fit$free, 2L)
		rseg_cr01_cells(case, cl, "kk", fit$par[2], ref$v0, nd + length(gids), nd + length(yc), ref$k, 1e-4, 1e-4,
			reference = "R-coded conditional logit (discordant pairs) + logistic GLMM (plain GH, 20 nodes) maximized here + numDeriv cluster sandwich")
	},
	frailty_normal = {
		ly = log(d$y); dead = as.numeric(d$dead > 0.5); gi = match(grp, sort(unique(grp))); Gn = max(gi)
		rule = rsgre_gh(40); P = 6L
		# cluster g: log int prod_i f(t_i | u) phi(u; 0, sigma_u^2) du, Weibull AFT log t = x'beta + u + sigma_eps W (W
		# extreme value); adaptive GH centred at the mode of the integrand (Newton, analytic derivatives)
		ll = function(th) {
			eta = drop(X4 %*% th[1:4]); se = exp(th[5]); su = exp(th[6])
			mu = rep(0, Gn)
			for (it in 1:200) {
				ez = exp((ly - eta - mu[gi]) / se)
				d1 = drop(rowsum((ez - dead) / se, gi, reorder = TRUE)) - mu / su^2
				d2 = -drop(rowsum(ez, gi, reorder = TRUE)) / se^2 - 1 / su^2
				step = d1 / d2; mu = mu - step
				if (max(abs(step)) < 1e-13) break
			}
			s = 1 / sqrt(-d2)
			U = mu + outer(sqrt(2) * s, rule$nodes)               # G x Q
			Z = (ly - eta - U[gi, , drop = FALSE]) / se             # n x Q
			h = rowsum(dead * (Z - log(se) - ly) - exp(Z), gi, reorder = TRUE) + stats::dnorm(U, 0, su, log = TRUE)
			rsgre_rowlse(h + log(sqrt(2) * s), log(rule$w) + rule$nodes^2)
		}
		sv = survival::survreg(survival::Surv(d$y, d$dead) ~ X4 - 1, dist = "weibull")
		fit = rsgre_maximize(ll, c(unname(stats::coef(sv)), log(sv$scale), log(0.5)))
		ref = rsgre_cr0(ll, fit$par, fit$free, 2L)
		rseg_cr01_cells(case, cl, "kk", fit$par[2], ref$v0, ref$G, n, ref$k, 1e-4, 1e-4,
			reference = "R-coded log-normal Weibull frailty (adaptive GH, 40 nodes) maximized here + numDeriv cluster sandwich")
	},
	frailty_clayton = {
		pr = rsgre_pairs(d); S = which(d$m == 0L); y = d$y; dead = d$dead; np = nrow(pr); P = 6L
		ll = function(th) {
			b = th[1:4]; ls = th[5]; sg = exp(ls); tht = exp(min(th[P], 6))
			lH = (log(y) - drop(X4 %*% b)) / sg; H = exp(lH); lf = lH - ls - log(y) - H
			c(vapply(seq_len(np), function(kk) {
				i1 = pr[kk, 1]; i2 = pr[kk, 2]
				logA = log(expm1(tht * H[i1]) + expm1(tht * H[i2]) + 1)
				d1 = dead[i1] > 0.5; d2 = dead[i2] > 0.5
				if (!d1 && !d2) return(-logA / tht)
				if (d1 && !d2) return(lf[i1] + (-1 / tht - 1) * logA + (tht + 1) * H[i1])
				if (!d1 && d2) return(lf[i2] + (-1 / tht - 1) * logA + (tht + 1) * H[i2])
				log(tht + 1) + lf[i1] + lf[i2] + (-1 / tht - 2) * logA + (tht + 1) * (H[i1] + H[i2])
			}, 0), vapply(S, function(i) if (dead[i] > 0.5) lf[i] else -H[i], 0))
		}
		sv = survival::survreg(survival::Surv(d$y, d$dead) ~ X4 - 1, dist = "weibull")
		fit = rsgre_maximize(ll, c(unname(stats::coef(sv)), log(sv$scale), 0), lo = -8, hi = 6, hold = function(v) v <= -5 || v >= 6)
		ref = rsgre_cr0(ll, fit$par, fit$free, 2L)
		rseg_cr01_cells(case, cl, "kk", fit$par[2], ref$v0, np + length(S), n, ref$k, 1e-4, 1e-4,
			reference = "R-coded Clayton (log-gamma frailty) Weibull pair likelihood maximized here + numDeriv cluster sandwich")
	})
	list(data = d, cells = cells)
}

rsgre_reference_table = function(cases = names(RSGRE_CASES)) {
	out = lapply(stats::setNames(cases, cases), rsgre_reference_case)
	cells = do.call(rbind, lapply(out, `[[`, "cells")); rownames(cells) = NULL
	list(data = lapply(out, `[[`, "data"), cells = cells)
}
