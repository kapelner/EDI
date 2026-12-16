# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) plan TODO-6, test 8's tier-4 GEE / marginal /
# G-computation / conditional / survival rows, "goldens" leg: the cases, their analysis data and the reference code
# of test-robust-se-df-goldens-cluster-tier.R and of its generator
# R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_cluster.R (which stores the references in
# fixtures/robust_se_df_goldens_cluster.R). Shared pieces: helper-robust-se-tier3-4-goldens.R.
#
# Each case is one tier-4 class on the KK21 design of test-robust-se-df-parity-cluster-tier.R (n = 60, seed 1).
# The references use only the case's analysis data (response, treatment, covariates, censoring and the KK pairs,
# reservoir subjects as singletons), never an EDI fit:
#   * KK GEE (incidence / proportion: binomial, count: Poisson; exchangeable working correlation): an R GEE fitted
#     here with the moment estimator of fast_gee.cpp (alpha = sum_pairs r_i r_j / ((#pairs - p) phi), phi = sum r^2 /
#     (n - p), Pearson residuals), then the whitened per-cluster sandwich (CR0a, CR2a, CR2b, CR3) coded in R;
#   * marginal Poisson and logistic G-computation: glm() + sandwich::vcovCL / clubSandwich::vcovCR / coef_test (the
#     risk difference / ratio by the delta method, the ratio on the log scale);
#   * conditional logit (combined) and conditional adjacent-category logit: glm() on difference rows rebuilt here from
#     the pairs (discordant pairs; for the adjacent-category model, pairs one category apart), plus the reservoir
#     logistic rows for the combined conditional logit; each row (pair) a cluster (the adjacent-category fixture has
#     5 such pairs, fewer than clogit_helper()'s p + 5 minimum with the two covariates, so it is treatment-only);
#   * conditional Poisson: the combined binomial-on-pairs / Poisson-on-reservoir likelihood rebuilt and maximized here
#     (Newton), its per-row score sandwich;
#   * KK Weibull marginal, LWA Cox, pair-stratified Cox: survival::survreg(cluster = ) / coxph(cluster = ) /
#     coxph(strata(), cluster = ) (CR0a);
#   * ordinal KK GEE: multgee::ordLORgee(LORstr = "uniform")'s robust covariance (CR0a).
# Not covered here (the live test's reference is EDI's own pieces, no independent reference): the KK hurdle Poisson
# (its GLMM quadrature scores) and the KK robust regression (its own MM scale).

rsg4_design = function(rt, n = 60, seed = 1) {
	set.seed(seed)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des = DesignSeqOneByOneKK21$new(n = n, response_type = rt, verbose = FALSE)
	for (i in seq_len(n)) {
		w = des$add_one_subject_to_experiment_and_assign(X[i, ])
		eta = 0.5 * w + 0.4 * X$x1[i]
		y = switch(rt,
			incidence = rbinom(1, 1, plogis(eta - 0.3)),
			count = rpois(1, exp(eta)),
			proportion = plogis(eta + rnorm(1, 0, 0.5)),
			continuous = eta + stats::rt(1, 3),
			ordinal = sample(1:4, 1, prob = c(1, exp(eta), exp(2 * eta), exp(3 * eta))),
			survival = rexp(1, exp(-eta)))
		if (rt == "survival" && runif(1) < 0.2) des$add_one_subject_response(i, y_L = y, y_R = Inf) else des$add_one_subject_response(i, y)
	}
	des
}

# case -> class and response type
RSG4_CASES = list(
	gee_incidence = c("InferenceIncidKKGEE", "incidence"),
	gee_proportion = c("InferencePropKKGEE", "proportion"),
	gee_count = c("InferenceCountPoissonKKGEE", "count"),
	modified_poisson = c("InferenceIncidKKModifiedPoisson", "incidence"),
	gcomp_rd = c("InferenceIncidKKGCompRiskDiff", "incidence"),
	gcomp_rr = c("InferenceIncidKKGCompRiskRatio", "incidence"),
	cond_logit = c("InferenceIncidKKCondLogitOneLik", "incidence"),
	cond_adj_cat = c("InferenceOrdinalKKCondAdjCatLogitRegr", "ordinal"),
	cond_poisson = c("InferenceCountKKCondPoissonOneLik", "count"),
	weibull_marginal = c("InferenceSurvivalKKWeibullMarginal", "survival"),
	lwa_cox = c("InferenceSurvivalKKLWACoxPHOneLik", "survival"),
	strat_cox = c("InferenceSurvivalKKStratCoxPHOneLik", "survival"),
	ordinal_gee = c("InferenceOrdinalKKGEE", "ordinal")
)

rsg4_build = function(case) {
	k = RSG4_CASES[[case]]
	suppressWarnings(suppressMessages(get(k[1], envir = asNamespace("EDI"))$new(rsg4_design(k[2]), verbose = FALSE)))
}

# The analysis data of a case: y, w, x1, x2 (dead for survival), the KK pair of each subject (reservoir subjects
# as singletons: `id`) and the match index (`m`, 0 = reservoir).
rsg4_frame = function(inf) {
	p = inf$.__enclos_env__$private
	m = as.integer(p$m); m[is.na(m)] = 0L
	id = m; r = which(m == 0L)
	if (length(r)) id[r] = max(c(0L, m)) + seq_along(r)
	X = p$get_X()
	out = data.frame(y = as.numeric(p$y), w = as.numeric(p$w), x1 = as.numeric(X[, 1]), x2 = as.numeric(X[, 2]), id = id, m = m)
	if (!is.null(p$dead)) out$dead = as.numeric(p$dead)
	out
}

rsg4_msq = function(M, pw) {
	ev = eigen((M + t(M)) / 2, symmetric = TRUE)
	ev$vectors %*% diag(ev$values^pw, nrow(M)) %*% t(ev$vectors)
}

# An exchangeable-correlation GEE on pairs and singletons, fitted in R (fast_gee.cpp's alpha moment estimator, the
# same estimating equation), and its whitened cluster pieces.
rsg4_gee_fit = function(X, y, id, family) {
	linv = if (family == "binomial") stats::plogis else exp
	vf = if (family == "binomial") function(mu) pmax(mu * (1 - mu), 1e-10) else function(mu) pmax(mu, 1e-10)
	n = nrow(X); p = ncol(X)
	groups = split(seq_len(n), id)
	pairs = Filter(function(ix) length(ix) == 2L, groups)
	alpha_of = function(mu) {
		r = (y - mu) / sqrt(vf(mu))
		phi = sum(r^2) / (n - p)
		num = sum(vapply(pairs, function(ix) r[ix[1]] * r[ix[2]], 0))
		min(max(num / ((length(pairs) - p) * phi), -0.95), 0.95)
	}
	fam = if (family == "binomial") stats::binomial() else stats::poisson()
	b = stats::coef(suppressWarnings(stats::glm.fit(X, y, family = fam, control = stats::glm.control(epsilon = 1e-14, maxit = 100))))
	pieces = function(b) {
		mu = linv(as.numeric(X %*% b)); v = vf(mu); a = alpha_of(mu)
		info = matrix(0, p, p); sc = numeric(p)
		for (ix in groups) {
			s = sqrt(v[ix]); R = matrix(a, length(ix), length(ix)); diag(R) = 1
			V = diag(s, length(ix)) %*% R %*% diag(s, length(ix))
			D = (mu[ix] * if (family == "binomial") (1 - mu[ix]) else 1) * X[ix, , drop = FALSE]
			Vi = solve(V)
			info = info + t(D) %*% Vi %*% D
			sc = sc + as.numeric(t(D) %*% Vi %*% (y[ix] - mu[ix]))
		}
		list(info = info, score = sc, alpha = a, mu = mu, v = v)
	}
	for (it in 1:200) {
		pc = pieces(b)
		if (sqrt(sum(pc$score^2)) < 1e-12) break
		b = b + as.numeric(solve(pc$info, pc$score))
	}
	pc = pieces(b)
	Xw = matrix(0, n, p); e = numeric(n)
	for (ix in groups) {
		s = sqrt(pc$v[ix]); R = matrix(pc$alpha, length(ix), length(ix)); diag(R) = 1
		V = diag(s, length(ix)) %*% R %*% diag(s, length(ix))
		Vih = rsg4_msq(V, -0.5)
		D = (pc$mu[ix] * if (family == "binomial") (1 - pc$mu[ix]) else 1) * X[ix, , drop = FALSE]
		Xw[ix, ] = Vih %*% D; e[ix] = Vih %*% (y[ix] - pc$mu[ix])
	}
	list(b = b, alpha = pc$alpha, Xw = Xw, e = e, variance = pc$v, id = id, grad_norm = sqrt(sum(pc$score^2)))
}

# The GEE's CR variance matrices (the forms of test-robust-se-df-parity-cluster-tier.R, on the R fit)
rsg4_gee_vcov = function(f, type) {
	B = solve(crossprod(f$Xw)); M = 0
	for (g in unique(f$id)) {
		ix = which(f$id == g); Xg = f$Xw[ix, , drop = FALSE]; I = diag(length(ix)) - Xg %*% B %*% t(Xg)
		A = switch(type, CR0a = diag(length(ix)), CR2a = rsg4_msq(I, -0.5), CR3 = rsg4_msq(I, -1), CR2b = {
			s = sqrt(f$variance[ix]); R = matrix(f$alpha, length(ix), length(ix)); diag(R) = 1
			Tm = diag(s, length(ix)) %*% R %*% diag(s, length(ix)); rsg4_msq(Tm %*% I %*% Tm, -0.5) %*% Tm })
		sv = t(Xg) %*% A %*% f$e[ix]; M = M + sv %*% t(sv)
	}
	B %*% M %*% B
}

rsg4_glm = function(y, X, family) {
	gf = stats::glm.fit(X, y, family = family, control = stats::glm.control(epsilon = 1e-14, maxit = 100))
	suppressWarnings(stats::glm(y ~ X - 1, family = family, start = gf$coefficients, control = stats::glm.control(epsilon = 1e-14, maxit = 100)))
}

# CR0a / CR0b / CR1 / CR2b / CR3 cells of coefficient j (or of the contrast `g` with `scale`) on a glm(); CR2b with
# the Bell-McCaffrey df where `satt` (coefficients only), else df "clusters".
rsg4_glm_cells = function(case, cl, gm, id, j, tol_est, tol_se, est = NULL, g = NULL, scale = 1, satt = TRUE, reference = "") {
	G = length(unique(id)); n = length(id); k = length(stats::coef(gm))
	if (is.null(g)) g = as.numeric(seq_len(k) == j)
	if (is.null(est)) est = unname(stats::coef(gm)[j])
	q = function(V) scale^2 * as.numeric(t(g) %*% V %*% g)
	v0 = q(sandwich::vcovCL(gm, cluster = id, type = "HC0", cadjust = FALSE))
	out = rseg_cr01_cells(case, cl, "kk", est, v0, G, n, k, tol_est, tol_se, reference = paste(reference, "sandwich::vcovCL"))
	v2 = q(as.matrix(clubSandwich::vcovCR(gm, cluster = id, type = "CR2")))
	if (satt) {
		ct = clubSandwich::coef_test(gm, vcov = "CR2", cluster = id, test = "Satterthwaite")
		out = rbind(out, rseg_cell(case, cl, "kk", "CR2b", "bell_mccaffrey", est, sqrt(v2), ct$df_Satt[j], tol_est, tol_se,
			tol_df = 1e-5, reference = paste(reference, "clubSandwich CR2 + coef_test Satterthwaite")))
	} else {
		out = rbind(out, rseg_cell(case, cl, "kk", "CR2b", "clusters", est, sqrt(v2), G - 1, tol_est, tol_se, reference = paste(reference, "clubSandwich CR2")))
	}
	rbind(out, rseg_cell(case, cl, "kk", "CR3", "clusters", est, sqrt(q(as.matrix(clubSandwich::vcovCR(gm, cluster = id, type = "CR3")))), G - 1,
		tol_est, tol_se, reference = paste(reference, "clubSandwich CR3")))
}

# The risk ratio's cells: SE = RR SE(log RR), the Wald statistic, p-value and CI on the log scale (as the class)
rsg4_log_scale = function(cells, rr) {
	for (i in seq_len(nrow(cells))) {
		sl = cells$se[i] / rr
		q = if (is.finite(cells$df[i])) stats::qt(0.975, cells$df[i]) else stats::qnorm(0.975)
		cells$statistic[i] = log(rr) / sl
		cells$pval[i] = if (is.finite(cells$df[i])) 2 * stats::pt(-abs(cells$statistic[i]), cells$df[i]) else 2 * stats::pnorm(-abs(cells$statistic[i]))
		cells$ci_lo[i] = exp(log(rr) - q * sl); cells$ci_hi[i] = exp(log(rr) + q * sl)
	}
	cells
}

rsg4_case_reference = function(case, d) {
	cl = RSG4_CASES[[case]][1]
	X = cbind(1, d$w, d$x1, d$x2); y = d$y; id = d$id
	G = length(unique(id)); n = nrow(d)
	if (startsWith(case, "gee_")) {
		f = rsg4_gee_fit(X, y, id, if (case == "gee_count") "poisson" else "binomial")
		est = f$b[2]
		out = rseg_cr01_cells(case, cl, "kk", est, rsg4_gee_vcov(f, "CR0a")[2, 2], G, n, ncol(X), 1e-6, 1e-6, reference = "R-coded GEE, whitened CR0")
		for (t in c("CR2a", "CR2b", "CR3")) out = rbind(out, rseg_cell(case, cl, "kk", t, "clusters", est, sqrt(rsg4_gee_vcov(f, t)[2, 2]), G - 1,
			1e-6, 1e-6, reference = paste("R-coded GEE, whitened", t)))
		return(out)
	}
	if (case == "modified_poisson") return(rsg4_glm_cells(case, cl, rsg4_glm(y, X, stats::poisson()), id, 2L, 1e-6, 1e-6, reference = "glm(poisson) +"))
	if (case %in% c("gcomp_rd", "gcomp_rr")) {
		gm = rsg4_glm(y, X, stats::binomial()); b = stats::coef(gm)
		X1 = X; X1[, 2] = 1; X0 = X; X0[, 2] = 0
		p1 = stats::plogis(X1 %*% b); p0 = stats::plogis(X0 %*% b)
		g1 = colMeans(X1 * as.numeric(p1 * (1 - p1))); g0 = colMeans(X0 * as.numeric(p0 * (1 - p0)))
		if (case == "gcomp_rd") return(rsg4_glm_cells(case, cl, gm, id, 2L, 1e-6, 1e-6, est = mean(p1) - mean(p0), g = g1 - g0, satt = FALSE,
			reference = "glm(binomial) delta method +"))
		rr = mean(p1) / mean(p0)
		return(rsg4_log_scale(rsg4_glm_cells(case, cl, gm, id, 2L, 1e-6, 1e-6, est = rr, g = g1 / mean(p1) - g0 / mean(p0), scale = rr,
			satt = FALSE, reference = "glm(binomial) delta method (log RR) +"), rr))
	}
	if (case %in% c("cond_logit", "cond_adj_cat")) {
		Z = NULL; yy = NULL
		for (g in unique(d$m[d$m > 0])) {
			ix = which(d$m == g); a = ix[1]; bb = ix[2]
			keep = if (case == "cond_logit") y[a] != y[bb] else abs(y[a] - y[bb]) == 1
			if (!keep) next
			row = c(d$w[a] - d$w[bb], d$x1[a] - d$x1[bb], d$x2[a] - d$x2[bb])
			Z = rbind(Z, if (case == "cond_logit") c(0, row) else row); yy = c(yy, as.numeric(y[a] > y[bb]))
		}
		if (case == "cond_logit") {
			r = which(d$m == 0L)
			Z = rbind(Z, cbind(1, d$w[r], d$x1[r], d$x2[r])); yy = c(yy, y[r])
		}
		j = if (case == "cond_logit") 2L else 1L
		# clogit_helper()'s rule (helper_glm_fit.R): a conditional logit with p covariates needs at least p + 5
		# discordant pairs, so with fewer the adjacent-category fit keeps the treatment column only
		if (case == "cond_adj_cat" && nrow(Z) < 2L + 5L) Z = Z[, 1L, drop = FALSE]
		return(rsg4_glm_cells(case, cl, rsg4_glm(yy, Z, stats::binomial()), seq_len(nrow(Z)), j, 1e-6, 1e-6,
			reference = "glm(binomial) on the rebuilt difference rows +"))
	}
	if (case == "cond_poisson") {
		Z = NULL; yy = NULL; size = NULL
		for (g in unique(d$m[d$m > 0])) {
			ix = which(d$m == g); tt = ix[d$w[ix] == 1]; cc = ix[d$w[ix] == 0]
			nk = y[tt] + y[cc]
			if (nk == 0) next
			Z = rbind(Z, c(0, 1, d$x1[tt] - d$x1[cc], d$x2[tt] - d$x2[cc])); yy = c(yy, y[tt]); size = c(size, nk)
		}
		npair = nrow(Z); r = which(d$m == 0L)
		Z = rbind(Z, cbind(1, d$w[r], d$x1[r], d$x2[r])); yy = c(yy, y[r]); size = c(size, rep(1, length(r)))
		bin = seq_len(nrow(Z)) <= npair
		b = rep(0, ncol(Z))
		pieces = function(b) {
			eta = as.numeric(Z %*% b)
			res = ifelse(bin, yy - size * stats::plogis(eta), yy - exp(eta))
			wgt = ifelse(bin, size * stats::plogis(eta) * (1 - stats::plogis(eta)), exp(eta))
			list(S = Z * res, info = crossprod(Z * sqrt(wgt)))
		}
		for (it in 1:200) {
			pc = pieces(b); sc = colSums(pc$S)
			if (sqrt(sum(sc^2)) < 1e-12) break
			b = b + as.numeric(solve(pc$info, sc))
		}
		pc = pieces(b); B = solve(pc$info)
		return(rseg_cr01_cells(case, cl, "kk", b[2], (B %*% crossprod(pc$S) %*% B)[2, 2], nrow(Z), nrow(Z), ncol(Z), 1e-6, 1e-6,
			reference = "R-coded combined binomial / Poisson likelihood (Newton), per-row score sandwich"))
	}
	if (case %in% c("weibull_marginal", "lwa_cox", "strat_cox")) {
		d$stratum = ifelse(d$m == 0L, max(d$m) + 1L, d$m)
		if (case == "weibull_marginal") {
			f = survival::survreg(survival::Surv(y, dead) ~ w + x1 + x2, data = d, dist = "weibull", cluster = id, robust = TRUE,
				control = survival::survreg.control(rel.tolerance = 1e-12, maxiter = 100))
			v0 = f$var[2L, 2L]; k = 5L; ref = "survival::survreg(cluster = )"
		} else if (case == "lwa_cox") {
			f = survival::coxph(survival::Surv(y, dead) ~ w + x1 + x2, data = d, cluster = id, ties = "breslow",
				control = survival::coxph.control(eps = 1e-9, iter.max = 100))
			v0 = f$var[1, 1]; k = 3L; ref = "survival::coxph(cluster = )"
		} else {
			f = survival::coxph(survival::Surv(y, dead) ~ w + x1 + x2 + survival::strata(stratum), data = d, cluster = id, ties = "breslow",
				control = survival::coxph.control(eps = 1e-9, iter.max = 100))
			v0 = f$var[1, 1]; k = 3L; ref = "survival::coxph(strata(pair), cluster = )"
		}
		return(rseg_cr01_cells(case, cl, "kk", unname(stats::coef(f)["w"]), v0, G, n, k, 1e-6, 1e-5, reference = ref))
	}
	if (case == "ordinal_gee") {
		o = order(id)
		dd = data.frame(y = factor(y, ordered = TRUE), w = d$w, x1 = d$x1, x2 = d$x2, id = id)[o, ]
		f = suppressWarnings(suppressMessages(multgee::ordLORgee(y ~ w + x1 + x2, data = dd, id = id, LORstr = "uniform", link = "logit",
			control = multgee::LORgee_control(verbose = FALSE, tolerance = 1e-10, maxiter = 100))))
		co = stats::coef(f); jw = which(names(co) == "w")
		return(rseg_cr01_cells(case, cl, "kk", unname(co[jw]), f$robust.variance[jw, jw], G, n, length(co), 1e-4, 1e-4, abs_est = TRUE,
			reference = "multgee::ordLORgee(LORstr = \"uniform\") robust variance"))
	}
	stop("unknown case ", case)
}

# list(data = case frames, cells = every case's reference cells)
rsg4_reference_table = function(data = NULL) {
	if (is.null(data)) data = lapply(stats::setNames(names(RSG4_CASES), names(RSG4_CASES)), function(cs) rsg4_frame(rsg4_build(cs)))
	cells = do.call(rbind, lapply(names(data), function(cs) suppressWarnings(rsg4_case_reference(cs, data[[cs]]))))
	rownames(cells) = NULL
	list(data = data, cells = cells)
}
