# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) plan TODO-5, test 8's tier-3 rows, "goldens" leg: the
# designs of test-robust-se-df-goldens-likelihood-tier.R and the reference code of its generator
# (R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_likelihood.R). The designs are those of the live
# test test-robust-se-df-parity-likelihood-tier.R (same seeds, same DGP); the references are computed from each case's
# analysis data alone (the KK pairs come from the design's match vector):
#   * package fits: betareg (start of the beta fit), pscl::hurdle / zeroinfl (start and check of the count fits),
#     MASS::polr + sandwich::estfun / vcov (logit, probit, cloglog, PPO without nonparallel terms, the ordinal
#     G-computation with a numDeriv delta gradient of the R-coded mean difference), ordinal::clm(nominal = ) (PPO with
#     a nonparallel term), MASS::rlm(method = "M", Huber) + sandwich, survival::survreg + sandwich (right-censored
#     Weibull), survival::coxph(robust = TRUE) / coxph(cluster = ) (Cox, Lin-Wei);
#   * R-coded log-likelihoods maximized here (optim, then Newton steps on the numDeriv gradient / Hessian) with
#     numDeriv scores and observed information: beta, the hurdle / zero-inflated Poisson and negative binomial (full
#     (beta, log theta, gamma) sandwich), cumulative cauchit, adjacent-category and continuation-ratio logits, ZOIB (its
#     treatment row only involves the interior beta part: the bread is block diagonal), the interval-censored Weibull,
#     the dependent-censoring bivariate-normal transform model.
# Left out (no EDI-independent reference on these data): the stereotype logit (its scores phi sit at their [0, 1]
# boundary, singular information), the bisquare MM robust regression (its S-estimate scale is EDI's own algorithm;
# MASS::rlm / robustbase::lmrob land 2e-5 / 2e-4 away), the ZINB (its zero part is on a separation ridge on both
# designs: every sandwich type is NA), the dependent-censoring model on the KK design (atanh rho at its clamp: NA).

rsg3_n = 80L

rsg3_data = function(seed = 294005L, n = rsg3_n) {
	set.seed(seed)
	x1 = round(stats::rnorm(n), 6); x2 = round(stats::rnorm(n), 6)
	w = rep(c(1, 0), length.out = n)
	eta = 0.5 * w + 0.4 * x1 - 0.3 * x2
	z = stats::runif(n) < 0.3
	p01 = round(stats::plogis(eta + stats::rnorm(n, 0, 0.8)), 6)
	p01[1:6] = 0; p01[7:12] = 1
	ys = stats::rexp(n, exp(-eta)) + 1e-3
	cens = stats::runif(n) < 0.25
	list(X = data.frame(x1 = x1, x2 = x2), w = w,
		proportion = round(stats::plogis(eta + stats::rnorm(n, 0, 0.7)), 6),
		proportion01 = p01,
		count = ifelse(z, 0L, stats::rnbinom(n, mu = exp(1.2 + eta), size = 1.5)),
		ordinal = as.integer(cut(eta + stats::rlogis(n), c(-Inf, -0.5, 0.3, 1, Inf))),
		continuous = eta + stats::rt(n, 3) + c(rep(0, n - 4L), 8, -7, 9, -6),
		survival = ys, cens = cens)
}

rsg3_unit_design = function(rt, seed = 294005L) {
	d = rsg3_data(seed)
	des = DesignFixedTestFixture$new(n = rsg3_n, response_type = sub("01$", "", rt), verbose = FALSE)
	des$add_all_subjects_to_experiment(d$X)
	des$overwrite_all_subject_assignments(d$w)
	y = d[[rt]]
	if (identical(rt, "survival")) {
		des$add_all_subject_responses(ys = ifelse(d$cens, NA, y), y_Ls = ifelse(d$cens, y, NA), y_Rs = ifelse(d$cens, Inf, NA))
	} else des$add_all_subject_responses(y)
	des
}

rsg3_pair_design = function(rt, seed = 294006L, n = 60L) {
	d = rsg3_data(seed, n)
	key = sub("01$", "", rt)
	des = DesignSeqOneByOneKK21$new(n = n, response_type = key, verbose = FALSE)
	for (i in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(d$X[i, ])
		y = d[[rt]][i]
		if (identical(key, "survival") && d$cens[i]) des$add_one_subject_response(i, y_L = y, y_R = Inf) else des$add_one_subject_response(i, y)
	}
	des
}

# interval-censored survival: censored units observed in (L, 1.6 L)
rsg3_interval_design = function() {
	d0 = rsg3_data(294007L)
	L = d0$survival; R = ifelse(d0$cens, L * 1.6, NA)
	des = DesignFixedTestFixture$new(n = rsg3_n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(d0$X); des$overwrite_all_subject_assignments(d0$w)
	des$add_all_subject_responses(ys = ifelse(d0$cens, NA, L), y_Ls = ifelse(d0$cens, L, NA), y_Rs = R)
	des
}

# KK pairs from the design's match vector, reservoir subjects as singletons
rsg3_pair_ids = function(des) {
	m = as.integer(des$.__enclos_env__$private$m); m[is.na(m)] = 0L
	r = which(m == 0L)
	if (length(r)) m[r] = max(c(0L, m)) + seq_along(r)
	m
}

# The cases: class, design, response type, constructor arguments.
RSG3_CASES = local({
	cs = list()
	add = function(cl, rt, designs = c("unit", "pair"), variant = "", args = list()) {
		for (dk in designs) cs[[paste0(cl, "__", dk, if (nzchar(variant)) paste0("_", variant))]] <<- list(class = cl, rt = rt, design = dk, variant = variant, args = args)
	}
	add("InferencePropBetaRegr", "proportion")
	add("InferencePropZeroOneInflatedBetaRegr", "proportion01")
	for (cl in c("InferenceCountHurdlePoisson", "InferenceCountHurdleNegBin", "InferenceCountZeroInflatedPoisson")) add(cl, "count")
	for (cl in c("InferenceOrdinalPropOddsRegr", "InferenceOrdinalOrderedProbitRegr", "InferenceOrdinalCloglogRegr",
		"InferenceOrdinalPartialProportionalOddsRegr", "InferenceOrdinalCauchitRegr", "InferenceOrdinalAdjCatLogitRegr",
		"InferenceOrdinalContRatioRegr", "InferenceOrdinalGCompMeanDiff")) add(cl, "ordinal")
	add("InferenceOrdinalPartialProportionalOddsRegr", "ordinal", "unit", "nonparallel", list(nonparallel = "x2"))
	add("InferenceContinRobustRegr", "continuous", variant = "huber", args = list(method = "M"))
	add("InferenceSurvivalWeibullRegr", "survival")
	add("InferenceSurvivalWeibullRegr", "survival", "unit", "interval")
	add("InferenceSurvivalCoxPHRegr", "survival")
	add("InferenceSurvivalStratCoxPHRegr", "survival")
	add("InferenceSurvivalDepCensTransformRegr", "survival", "unit")
	cs
})

rsg3_design_of = function(cs) {
	if (identical(cs$variant, "interval")) return(rsg3_interval_design())
	if (identical(cs$design, "pair")) rsg3_pair_design(cs$rt) else rsg3_unit_design(cs$rt)
}

rsg3_new = function(cs, des) {
	suppressWarnings(suppressMessages(do.call(get(cs$class, envir = asNamespace("EDI"))$new, c(list(des, verbose = FALSE), cs$args))))
}

rsg3_build = function(case) {
	cs = RSG3_CASES[[case]]
	rsg3_new(cs, rsg3_design_of(cs))
}

# The analysis data of a case: response (and censoring indicator / right endpoint), treatment, covariates, pair id.
rsg3_frame = function(case) {
	cs = RSG3_CASES[[case]]
	des = rsg3_design_of(cs)
	inf = rsg3_new(cs, des)
	p = inf$.__enclos_env__$private
	X = as.data.frame(p$get_X())
	out = data.frame(y = as.numeric(p$y), w = as.numeric(p$w), x1 = X$x1, x2 = X$x2)
	if (identical(cs$rt, "survival")) {
		out$dead = as.numeric(p$dead)
		if (identical(cs$variant, "interval")) {
			d0 = rsg3_data(294007L)
			out$L = d0$survival; out$R = ifelse(d0$cens, d0$survival * 1.6, NA); out$cens = as.numeric(d0$cens)
		}
	}
	if (identical(cs$design, "pair")) out$id = rsg3_pair_ids(des)
	out
}

# ---- reference code (generator and the live block of the golden test; needs the reference packages) ----

# Newton steps on an R-coded total log-likelihood from `th` (numDeriv gradient and Hessian).
rsg3_polish = function(ll_tot, th, iters = 20L, tol = 1e-9) {
	for (it in seq_len(iters)) {
		g = numDeriv::grad(ll_tot, th)
		if (max(abs(g)) < tol) break
		H = numDeriv::hessian(ll_tot, th)
		step = solve(-H, g)
		a = 1
		while (a > 1e-4 && !(is.finite(ll_tot(th + a * step)) && ll_tot(th + a * step) >= ll_tot(th) - 1e-12)) a = a / 2
		th = th + a * step
	}
	th
}

# Maximizes sum(ll_i(th)) from `start` (BFGS, then Newton), returns the MLE, the scores S (n x k) and the bread
# B = (-H)^-1 (symmetrized).
rsg3_mle = function(ll_i, start) {
	ll_tot = function(t) sum(ll_i(t))
	th = stats::optim(start, function(t) { v = -ll_tot(t); if (is.finite(v)) v else 1e100 }, method = "BFGS",
		control = list(reltol = 1e-15, maxit = 5000))$par
	th = rsg3_polish(ll_tot, th)
	S = numDeriv::jacobian(ll_i, th)
	B = solve(-numDeriv::hessian(ll_tot, th))
	list(th = th, S = S, B = (B + t(B)) / 2)
}

# v = g' B (S'S) B g, S summed within clusters when ids are given
rsg3_var = function(S, B, g, ids = NULL) {
	S = as.matrix(S)
	if (!is.null(ids)) S = rowsum(S, ids, reorder = FALSE)
	as.numeric(crossprod(g, B %*% crossprod(S) %*% B %*% g))
}

rsg3_e = function(k, j) as.numeric(seq_len(k) == j)

# HC0 / HC1 cells on a unit design, CR0a / CR0b / CR1 on a pair design, from scores, bread and the contrast g
rsg3_sandwich_cells = function(case, d, S, B, g, est, k, tol_est, tol_se, reference, abs_est = FALSE, cr_types = c("CR0a", "CR0b", "CR1")) {
	cs = RSG3_CASES[[case]]
	n = nrow(d)
	if (identical(cs$design, "pair")) {
		rseg_cr01_cells(case, cs$class, cs$design, est, rsg3_var(S, B, g, d$id), length(unique(d$id)), n, k, tol_est, tol_se,
			abs_est = abs_est, reference = reference, types = cr_types)
	} else rseg_hc01_cells(case, cs$class, cs$design, est, rsg3_var(S, B, g), n, k, tol_est, tol_se, abs_est = abs_est, reference = reference)
}

rsg3_ref_beta = function(case, d) {
	f = betareg::betareg(y ~ w + x1 + x2 | 1, data = d, link.phi = "log")
	X = cbind(1, d$w, d$x1, d$x2)
	ll_i = function(t) { mu = stats::plogis(as.numeric(X %*% t[1:4])); ph = exp(t[5]); stats::dbeta(d$y, mu * ph, (1 - mu) * ph, log = TRUE) }
	m = rsg3_mle(ll_i, unname(stats::coef(f)))
	rsg3_sandwich_cells(case, d, m$S, m$B, rsg3_e(5L, 2L), m$th[2], 5L, 1e-5, 1e-4, "numDeriv sandwich of the beta log-likelihood (betareg start)")
}

# ZOIB: the interior part is a beta regression on 0 < y < 1; the bread is block diagonal across the beta and the
# zero / one parts, so the treatment row of the sandwich is the interior beta fit's; k counts all 13 parameters.
rsg3_ref_zoib = function(case, d) {
	X = cbind(1, d$w, d$x1, d$x2)
	int = d$y > 0 & d$y < 1
	ll_i = function(t) {
		out = numeric(nrow(d))
		mu = stats::plogis(as.numeric(X[int, ] %*% t[1:4])); ph = exp(t[5])
		out[int] = stats::dbeta(d$y[int], mu * ph, (1 - mu) * ph, log = TRUE)
		out
	}
	f = betareg::betareg(y ~ w + x1 + x2 | 1, data = d[int, ], link.phi = "log")
	m = rsg3_mle(ll_i, unname(stats::coef(f)))
	rsg3_sandwich_cells(case, d, m$S, m$B, rsg3_e(5L, 2L), m$th[2], 13L, 1e-5, 1e-4,
		"numDeriv sandwich of the interior beta part (block-diagonal bread), k = 13")
}

# hurdle / zero-inflated Poisson and negative binomial: the full sandwich over (beta, [log theta], gamma)
rsg3_ref_count = function(case, d) {
	cl = RSG3_CASES[[case]]$class
	type = if (grepl("Hurdle", cl)) "hurdle" else "zeroinfl"
	nb = grepl("NegBin", cl)
	fun = getExportedValue("pscl", type)
	ctrl = if (identical(type, "hurdle")) pscl::hurdle.control(reltol = 1e-12, maxit = 5000) else pscl::zeroinfl.control(reltol = 1e-12, maxit = 5000)
	f = suppressWarnings(fun(y ~ w + x1 + x2 | w + x1 + x2, data = d, dist = if (nb) "negbin" else "poisson", control = ctrl))
	X = cbind(1, d$w, d$x1, d$x2); y = d$y; z0 = y == 0
	start = c(unname(f$coefficients$count), if (nb) log(f$theta), unname(f$coefficients$zero))
	ll_i = function(t) {
		mu = exp(as.numeric(X %*% t[1:4]))
		th = if (nb) exp(t[5]) else NA
		g = t[(if (nb) 5L else 4L) + 1:4]
		lf = function(v) if (nb) stats::dnbinom(v, size = th, mu = mu, log = TRUE) else stats::dpois(v, mu, log = TRUE)
		pz = stats::plogis(as.numeric(X %*% g))
		if (identical(type, "hurdle")) {
			# zero part: P(y > 0) = plogis(Z gamma); positive part truncated at zero
			l0 = lf(0)
			ifelse(z0, log1p(-pz), log(pz) + lf(y) - log1p(-exp(l0)))
		} else {
			# P(structural zero) = plogis(Z gamma)
			ifelse(z0, log(pz + (1 - pz) * exp(lf(0))), log1p(-pz) + lf(y))
		}
	}
	m = rsg3_mle(ll_i, start)
	rsg3_sandwich_cells(case, d, m$S, m$B, rsg3_e(length(start), 2L), m$th[2], length(start), 1e-4, 2e-3,
		sprintf("numDeriv sandwich of the %s %s log-likelihood (pscl start), k = %d", type, if (nb) "negbin" else "poisson", length(start)))
}

rsg3_polr = function(d, method) {
	d$y = factor(d$y, ordered = TRUE)
	suppressWarnings(MASS::polr(y ~ w + x1 + x2, data = d, method = method, Hess = TRUE, control = list(reltol = 1e-14, maxit = 1000)))
}

rsg3_ref_polr = function(case, d) {
	method = switch(RSG3_CASES[[case]]$class, InferenceOrdinalOrderedProbitRegr = "probit", InferenceOrdinalCloglogRegr = "cloglog", "logistic")
	f = rsg3_polr(d, method)
	S = sandwich::estfun(f); B = stats::vcov(f)
	rsg3_sandwich_cells(case, d, S, B, rsg3_e(ncol(B), 1L), unname(stats::coef(f)["w"]), ncol(B), 1e-4, 2e-3,
		sprintf("sandwich::estfun + vcov on MASS::polr(method = \"%s\")", method), abs_est = TRUE)
}

# cumulative-link likelihoods coded in R in the class's parameterization [alpha (K - 1), beta (w, x1, x2)]
rsg3_ordinal_ll = function(d, type) {
	X = cbind(d$w, d$x1, d$x2); y = match(d$y, sort(unique(d$y))); K = max(y); n = length(y); M = K - 1L
	function(t) {
		a = t[1:M]; eta = as.numeric(X %*% t[M + 1:3])
		switch(type,
			cauchit = {
				cp = cbind(0, stats::pcauchy(outer(rep(1, n), a) - eta), 1)
				log(cp[cbind(seq_len(n), y + 1L)] - cp[cbind(seq_len(n), y)])
			},
			# log P(Y = k) / P(Y = k + 1) = alpha_k - eta
			adjcat = {
				lp = cbind(t(apply(outer(rep(1, n), a) - eta, 1, function(r) rev(cumsum(rev(r))))), 0)
				lp[cbind(seq_len(n), y)] - apply(lp, 1, function(r) { m = max(r); m + log(sum(exp(r - m))) })
			},
			# logit P(Y > k | Y >= k) = alpha_k + eta
			contratio = {
				out = numeric(n)
				for (k in seq_len(M)) {
					at = y >= k
					out[at] = out[at] + ifelse(y[at] > k, stats::plogis(a[k] + eta[at], log.p = TRUE), stats::plogis(-(a[k] + eta[at]), log.p = TRUE))
				}
				out
			})
	}
}

rsg3_ref_ordinal_coded = function(case, d) {
	cl = RSG3_CASES[[case]]$class
	type = switch(cl, InferenceOrdinalCauchitRegr = "cauchit", InferenceOrdinalAdjCatLogitRegr = "adjcat", InferenceOrdinalContRatioRegr = "contratio")
	M = length(unique(d$y)) - 1L
	start = if (identical(type, "cauchit")) { f = rsg3_polr(d, "cauchit"); unname(c(f$zeta, stats::coef(f))) } else c(seq(-1, 1, length.out = M), 0, 0, 0)
	m = rsg3_mle(rsg3_ordinal_ll(d, type), start)
	rsg3_sandwich_cells(case, d, m$S, m$B, rsg3_e(length(start), M + 1L), m$th[M + 1L], length(start), 1e-5, 1e-5,
		sprintf("numDeriv sandwich of the R-coded %s log-likelihood, maximized here", type))
}

rsg3_ref_ppo_nonparallel = function(case, d) {
	d$y = factor(d$y, ordered = TRUE); d$treatment = d$w
	f = ordinal::clm(y ~ treatment + x1, nominal = ~ x2, data = d, link = "logit", control = ordinal::clm.control(gradTol = 1e-10))
	co = stats::coef(f); M = nlevels(d$y) - 1L; yi = as.integer(d$y)
	ll_i = function(th) {
		a = th[1:M]; b = th[M + 1:2]; g = th[M + 2 + 1:M]
		eta = outer(rep(1, nrow(d)), a) + outer(d$x2, g) - as.numeric(cbind(d$treatment, d$x1) %*% b)
		cp = cbind(0, stats::plogis(eta), 1)
		log(cp[cbind(seq_len(nrow(d)), yi + 1L)] - cp[cbind(seq_len(nrow(d)), yi)])
	}
	ord = c(paste0(1:M, "|", 2:(M + 1), ".(Intercept)"), "treatment", "x1", paste0(1:M, "|", 2:(M + 1), ".x2"))
	th = unname(co[ord])
	S = numDeriv::jacobian(ll_i, th)
	B = unname(stats::vcov(f)[ord, ord])
	rsg3_sandwich_cells(case, d, S, B, rsg3_e(length(th), M + 1L), th[M + 1L], length(th), 1e-4, 1e-3,
		"ordinal::clm(nominal = ~ x2) vcov with numDeriv scores of the coded nominal-effects log-likelihood")
}

# ordinal G-computation: md = mean_i [E(Y | w = 1, x_i) - E(Y | w = 0, x_i)] on the polr fit, E(Y) = 1 + sum_k
# P(Y > k); the delta gradient by numDeriv over [zeta, beta]
rsg3_ref_ordinal_gcomp = function(case, d) {
	f = rsg3_polr(d, "logistic")
	p = 3L; K1 = length(f$zeta)
	ord = c(p + seq_len(K1), seq_len(p))   # polr: (beta, zeta) -> (alpha, beta)
	S = sandwich::estfun(f)[, ord]; B = stats::vcov(f)[ord, ord]
	Xb = cbind(d$x1, d$x2)
	md = function(t) {
		a = t[1:K1]; b = t[K1 + 1:3]
		e0 = as.numeric(Xb %*% b[2:3]); e1 = e0 + b[1]
		mean(rowSums(1 - stats::plogis(outer(rep(1, nrow(d)), a) - e1))) - mean(rowSums(1 - stats::plogis(outer(rep(1, nrow(d)), a) - e0)))
	}
	th = unname(c(f$zeta, stats::coef(f)))
	g = numDeriv::grad(md, th)
	rsg3_sandwich_cells(case, d, S, B, g, md(th), ncol(B), 1e-4, 2e-3,
		"polr sandwich (estfun + vcov) with the numDeriv delta gradient of the R-coded mean difference")
}

rsg3_ref_huber = function(case, d) {
	f = MASS::rlm(y ~ w + x1 + x2, data = d, method = "M", psi = MASS::psi.huber, acc = 1e-13, maxit = 500)
	S = sandwich::estfun(f); B = sandwich::bread(f) / nrow(d)
	rsg3_sandwich_cells(case, d, S, B, rsg3_e(4L, 2L), unname(stats::coef(f)["w"]), 4L, 1e-6, 1e-6,
		"sandwich::estfun + bread on MASS::rlm(method = \"M\", psi.huber)")
}

rsg3_ref_weibull = function(case, d) {
	f = survival::survreg(survival::Surv(y, dead) ~ w + x1 + x2, data = d, dist = "weibull", control = survival::survreg.control(rel.tolerance = 1e-12, maxiter = 200))
	S = sandwich::estfun(f); B = stats::vcov(f); est = unname(stats::coef(f)["w"])
	out = rsg3_sandwich_cells(case, d, S, B, rsg3_e(ncol(B), 2L), est, ncol(B), 1e-5, 1e-5, "sandwich::estfun + vcov on survival::survreg(dist = \"weibull\")")
	if (identical(RSG3_CASES[[case]]$design, "unit"))
		out = rbind(rseg_cell(case, RSG3_CASES[[case]]$class, "unit", "classical", "normal", est, sqrt(B["w", "w"]), Inf, 1e-5, 1e-5,
			reference = "survreg vcov"), out)
	out
}

# interval-censored Weibull AFT in [beta, log sigma]: unit i's log(S(L) - S(R)) (exact: the density)
rsg3_ref_weibull_interval = function(case, d) {
	X = cbind(1, d$w, d$x1, d$x2); L = d$L; R = d$R; cens = d$cens > 0.5
	ll_i = function(t) {
		mu = as.numeric(X %*% t[1:4]); sg = exp(t[5])
		Sv = function(v) exp(-exp((log(v) - mu) / sg))
		z = (log(L) - mu) / sg
		ifelse(cens, log(Sv(L) - Sv(R)), z - exp(z) - log(sg) - log(L))
	}
	f = survival::survreg(survival::Surv(L, ifelse(cens, R, L), type = "interval2") ~ w + x1 + x2, data = d, dist = "weibull")
	m = rsg3_mle(ll_i, c(unname(stats::coef(f)), log(f$scale)))
	rsg3_sandwich_cells(case, d, m$S, m$B, rsg3_e(5L, 2L), m$th[2], 5L, 1e-5, 1e-4,
		"numDeriv sandwich of the interval-censored Weibull log-likelihood, maximized here (survreg start)")
}

rsg3_ref_cox = function(case, d) {
	cs = RSG3_CASES[[case]]
	n = nrow(d); p = 3L
	ctrl = survival::coxph.control(eps = 1e-12, iter.max = 100)
	if (identical(cs$design, "pair")) {
		f = survival::coxph(survival::Surv(y, dead) ~ w + x1 + x2, data = d, ties = "breslow", cluster = id, control = ctrl)
		G = length(unique(d$id))
		rseg_cr01_cells(case, cs$class, cs$design, unname(stats::coef(f)["w"]), f$var[1, 1], G, n, p, 1e-6, 1e-6,
			reference = "survival::coxph(cluster = ) (CR0a)", types = c("CR0a", "CR1"))
	} else {
		f = survival::coxph(survival::Surv(y, dead) ~ w + x1 + x2, data = d, ties = "breslow", robust = TRUE, control = ctrl)
		est = unname(stats::coef(f)["w"])
		rbind(rseg_cell(case, cs$class, "unit", "classical", "normal", est, sqrt(f$naive.var[1, 1]), Inf, 1e-6, 1e-6, reference = "coxph naive.var"),
			rseg_hc01_cells(case, cs$class, "unit", est, f$var[1, 1], n, p, 1e-6, 1e-6, reference = "survival::coxph(robust = TRUE) (Lin-Wei)"))
	}
}

# dependent-censoring transform model: log T and log C bivariate normal, [beta_e, beta_c, log sigma_e, log sigma_c,
# atanh rho]; start from two lognormal survreg fits and rho = 0
rsg3_ref_depcens = function(case, d) {
	X = cbind(1, d$w, d$x1, d$x2); y = d$y; dd = d$dead; p = 4L
	ll_i = function(t) {
		me = as.numeric(X %*% t[1:p]); mc = as.numeric(X %*% t[p + 1:p])
		se = exp(t[2 * p + 1]); sc = exp(t[2 * p + 2]); rho = tanh(t[2 * p + 3]); sdc = sqrt(1 - rho^2)
		ze = (log(y) - me) / se; zc = (log(y) - mc) / sc
		lfe = stats::dnorm(ze, log = TRUE) - log(se) - log(y); lfc = stats::dnorm(zc, log = TRUE) - log(sc) - log(y)
		dd * (lfe + stats::pnorm((rho * ze - zc) / sdc, log.p = TRUE)) + (1 - dd) * (lfc + stats::pnorm((rho * zc - ze) / sdc, log.p = TRUE))
	}
	fe = survival::survreg(survival::Surv(y, dd) ~ w + x1 + x2, data = d, dist = "lognormal")
	fc = survival::survreg(survival::Surv(y, 1 - dd) ~ w + x1 + x2, data = d, dist = "lognormal")
	m = rsg3_mle(ll_i, c(unname(stats::coef(fe)), unname(stats::coef(fc)), log(fe$scale), log(fc$scale), 0))
	stopifnot(abs(m$th[2 * p + 3]) < 3)
	rsg3_sandwich_cells(case, d, m$S, m$B, rsg3_e(length(m$th), 2L), m$th[2], length(m$th), 1e-4, 1e-4,
		"numDeriv sandwich of the bivariate-normal dependent-censoring log-likelihood, maximized here (lognormal survreg start)")
}

rsg3_reference_case = function(case, d) {
	cs = RSG3_CASES[[case]]
	switch(cs$class,
		InferencePropBetaRegr = rsg3_ref_beta(case, d),
		InferencePropZeroOneInflatedBetaRegr = rsg3_ref_zoib(case, d),
		InferenceCountHurdlePoisson = , InferenceCountHurdleNegBin = , InferenceCountZeroInflatedPoisson = rsg3_ref_count(case, d),
		InferenceOrdinalPropOddsRegr = , InferenceOrdinalOrderedProbitRegr = , InferenceOrdinalCloglogRegr = rsg3_ref_polr(case, d),
		InferenceOrdinalPartialProportionalOddsRegr = if (identical(cs$variant, "nonparallel")) rsg3_ref_ppo_nonparallel(case, d) else rsg3_ref_polr(case, d),
		InferenceOrdinalCauchitRegr = , InferenceOrdinalAdjCatLogitRegr = , InferenceOrdinalContRatioRegr = rsg3_ref_ordinal_coded(case, d),
		InferenceOrdinalGCompMeanDiff = rsg3_ref_ordinal_gcomp(case, d),
		InferenceContinRobustRegr = rsg3_ref_huber(case, d),
		InferenceSurvivalWeibullRegr = if (identical(cs$variant, "interval")) rsg3_ref_weibull_interval(case, d) else rsg3_ref_weibull(case, d),
		InferenceSurvivalCoxPHRegr = , InferenceSurvivalStratCoxPHRegr = rsg3_ref_cox(case, d),
		InferenceSurvivalDepCensTransformRegr = rsg3_ref_depcens(case, d))
}

# list(data = the case frames, cells = the reference cells); `frames` = stored frames to recompute from (live block)
rsg3_reference_table = function(frames = NULL) {
	if (is.null(frames)) frames = lapply(stats::setNames(names(RSG3_CASES), names(RSG3_CASES)), rsg3_frame)
	cells = do.call(rbind, lapply(names(RSG3_CASES), function(case) rsg3_reference_case(case, frames[[case]])))
	rownames(cells) = NULL
	list(data = frames, cells = cells)
}
