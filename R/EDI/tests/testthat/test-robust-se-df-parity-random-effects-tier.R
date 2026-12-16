# v1.1.0-TODO-294 TODO-11 (hc_sandwich_standard_errors_all_classes.md): edi_wald(se = <CR type>, df = ) on the tier-4
# random-effects classes (registry sandwich_fit "cluster", private$wald_cluster_parts() on the plan TODO-22
# *_cluster_sandwich_parts_cpp() exports), test 8's tier-4 LMM and GLMM / CLMM / frailty rows. Every accepted CR type's
# SE and df against an independent reference on the same data:
#   * the Gaussian LMM: clubSandwich::vcovCR() / coef_test() on lme4::lmer(REML = FALSE) (CR0, CR1S, CR2, CR3 and the
#     Satterthwaite df), to the agreement of the two optimizers;
#   * the reservoir-logit fit (no random effect): sandwich::vcovCL() / clubSandwich::vcovCR() on glm() of its rows;
#   * the Poisson GLMM: merDeriv's cluster scores and full observed information on lme4::glmer(nAGQ = 25) + the
#     sandwich B (sum_g U_g U_g') B (Wang & Merkle 2018), to the agreement of the quadratures (EDI 40 adaptive nodes) and
#     of lme4's finite-difference Hessian;
#   * the ordinal GLMM, the CLMM, the clogit + GLMM, the log-normal and log-gamma (Clayton) frailty fits: numDeriv
#     jacobian (cluster scores) and hessian (bread) of each cluster's marginal log-likelihood coded in R (or, for the
#     ordinal GLMM and the log-normal frailty, the kernel's own per-cluster negative log-likelihood) at the class's fit.
# CR0 = CR0a; CR0b = CR0a G/(G - 1); CR1 = CR0a G/(G - 1) (n - 1)/(n - k), n the rows the likelihood is fitted on, k
# the parameters in the sandwich; df "clusters" = G - 1. Also: refusals and the no-argument default per the registry.

re_tier_design = function(rt, n = 60, seed = 1, sd_pair = 0.8) {
	set.seed(seed)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des = DesignSeqOneByOneKK21$new(n = n, response_type = rt, verbose = FALSE)
	for (i in seq_len(n)) {
		w = des$add_one_subject_to_experiment_and_assign(X[i, ])
		eta = 0.5 * w + 0.4 * X$x1[i] + rnorm(1, 0, sd_pair)
		y = switch(rt,
			incidence = rbinom(1, 1, plogis(eta - 0.3)),
			count = rpois(1, exp(eta)),
			# some exact 0 / 1 values, so that discordant pairs (conditional-logit rows) occur
			proportion = if (runif(1) < 0.5) rbinom(1, 1, plogis(eta)) else plogis(eta + rnorm(1, 0, 0.5)),
			continuous = eta + stats::rt(1, 3),
			ordinal = sample(1:4, 1, prob = c(1, exp(eta), exp(2 * eta), exp(3 * eta))),
			survival = rexp(1, exp(-eta)))
		if (rt == "survival" && runif(1) < 0.2) des$add_one_subject_response(i, y_L = y, y_R = Inf) else des$add_one_subject_response(i, y)
	}
	des
}

priv_of = function(inf) inf$.__enclos_env__$private
re_cr_values = function(inf, types) {
	lapply(stats::setNames(types, types), function(t) {
		se = suppressWarnings(as.numeric(inf$compute_se(procedure = edi_wald(se = t))))
		ci = suppressWarnings(inf$compute_ci(procedure = edi_wald(se = t)))
		list(se = se, df = attr(ci, "diagnostics")$df %||% NA_real_)
	})
}
expect_re_cr01 = function(vals, v0, G, n, k, tol, info) {
	ref = list(CR0a = sqrt(v0), CR0b = sqrt(v0 * G / (G - 1)), CR1 = sqrt(v0 * G / (G - 1) * (n - 1) / (n - k)))
	for (t in names(ref)) {
		expect_equal(vals[[t]]$se, ref[[t]], tolerance = tol, info = paste(info, t))
		expect_equal(vals[[t]]$df, G - 1, tolerance = 1e-12, info = paste(info, t, "df"))
	}
}

# numDeriv cluster sandwich at `par` over the free parameters: rows of ll_vec(th) are the clusters' log-likelihoods
re_numderiv_cr0 = function(ll_vec, par, free, j) {
	full = function(tf) { th = par; th[free] = tf; th }
	U = numDeriv::jacobian(function(tf) ll_vec(full(tf)), par[free])
	H = numDeriv::hessian(function(tf) sum(ll_vec(full(tf))), par[free])
	B = solve(-H)
	V = B %*% crossprod(U) %*% B
	jj = which(free == j)
	list(v0 = V[jj, jj], k = length(free))
}
# the variance component (last parameter) is held at its estimate at |log sigma| >= 5 (DECISION-v1.1.0-TODO-294am)
re_free = function(par, last_is_vc = TRUE) {
	P = length(par)
	if (last_is_vc && abs(par[P]) >= 5) seq_len(P - 1L) else seq_len(P)
}

lse = function(v) { m = max(v); m + log(sum(exp(v - m))) }
gh_rule = function(n) {
	J = matrix(0, n, n)
	for (i in seq_len(n - 1)) J[i, i + 1] = J[i + 1, i] = sqrt(i / 2)
	es = eigen(J, symmetric = TRUE)
	o = order(es$values)
	list(nodes = es$values[o], lw = log(sqrt(pi) * es$vectors[1, o]^2) - 0.5 * log(pi))
}

test_that("random-effects registry: sandwich_fit \"cluster\", CR0-CR3 only for the LMM and the reservoir logit", {
	props = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES
	all_cr = c("InferenceContinKKGLMM", "InferenceIncidKKCondLogitGLMMOneLik")
	cr01 = setdiff(EDI:::EDI_ROBUST_SE_RANDOM_EFFECT_CLASSES, all_cr)
	expect_length(EDI:::EDI_ROBUST_SE_RANDOM_EFFECT_CLASSES, 11L)
	for (cl in EDI:::EDI_ROBUST_SE_RANDOM_EFFECT_CLASSES) {
		e = props[[cl]]
		expect_identical(e$sandwich_fit, "cluster", info = cl)
		expect_length(e$hc_types_supported, 0L)
		sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]$wald_se_types
		expect_false("classical" %in% sup, info = cl)
		expect_true(all(c("CR0a", "CR0b", "CR1") %in% sup), info = cl)
		expect_identical(all(c("CR2a", "CR2b", "CR3") %in% sup), cl %in% all_cr, info = cl)
	}
	expect_setequal(props$InferenceContinKKGLMM$cr_types_supported, EDI:::EDI_CR_SE_TYPES)
	for (cl in cr01) expect_setequal(props[[cl]]$cr_types_supported, c("CR0", "CR0a", "CR0b", "CR1"))
})

test_that("Gaussian LMM: every CR type and the Bell-McCaffrey df equal clubSandwich on lme4::lmer(REML = FALSE)", {
	skip_if_not_installed("lme4"); skip_if_not_installed("clubSandwich")
	inf = InferenceContinKKGLMM$new(re_tier_design("continuous", seed = 3))
	inf$compute_estimate()
	ctx = priv_of(inf)$cached_values$likelihood_test_context
	X = as.matrix(ctx$X); y = ctx$y; g = factor(ctx$group_id); j = ctx$j_treat
	fit = lme4::lmer(y ~ X - 1 + (1 | g), REML = FALSE, control = lme4::lmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 1e5)))
	expect_equal(unname(lme4::fixef(fit)[j]), as.numeric(inf$compute_estimate()), tolerance = 1e-4)
	vals = re_cr_values(inf, c("CR0a", "CR0b", "CR1", "CR2a", "CR2b", "CR3"))
	G = nlevels(g); n = length(y); k = ncol(X)
	ref = function(type) sqrt(as.matrix(clubSandwich::vcovCR(fit, cluster = g, type = type))[j, j])
	tol = 2e-4  # the two ML optimizers' agreement on (beta, sigma_e, sigma_b)
	expect_equal(vals$CR0a$se, ref("CR0"), tolerance = tol)
	expect_equal(vals$CR0b$se, ref("CR0") * sqrt(G / (G - 1)), tolerance = tol)
	expect_equal(vals$CR1$se, ref("CR1S"), tolerance = tol)
	expect_equal(vals$CR2b$se, ref("CR2"), tolerance = tol)
	expect_equal(vals$CR3$se, ref("CR3"), tolerance = tol)
	for (t in c("CR0a", "CR0b", "CR1", "CR3")) expect_equal(vals[[t]]$df, G - 1, info = t)
	ct = clubSandwich::coef_test(fit, vcov = "CR2", cluster = g, test = "Satterthwaite")
	expect_equal(vals$CR2b$df, ct$df_Satt[j], tolerance = 1e-3)
	# CR2a (the symmetric-whitening form) is a different estimator from clubSandwich's when V_g is not proportional to I
	expect_true(is.finite(vals$CR2a$se) && vals$CR2a$se > 0)
	expect_gt(abs(vals$CR2a$se - vals$CR2b$se), 0)
})

test_that("reservoir-logit fit (no random effect): CR0-CR3 equal sandwich / clubSandwich on glm() of its rows", {
	skip_if_not_installed("sandwich"); skip_if_not_installed("clubSandwich")
	inf = InferenceIncidKKCondLogitGLMMOneLik$new(re_tier_design("incidence", seed = 4))
	inf$compute_estimate()
	a = priv_of(inf)$cached_values$likelihood_test_context$a
	Z = as.matrix(a$Z); y = a$y; j = a$j; n = nrow(Z); cl = seq_len(n)
	gf = suppressWarnings(stats::glm(y ~ Z - 1, family = stats::binomial()))
	expect_equal(unname(stats::coef(gf)[j]), as.numeric(inf$compute_estimate()), tolerance = 1e-6)
	vals = re_cr_values(inf, c("CR0a", "CR0b", "CR1", "CR2b", "CR3"))
	expect_equal(vals$CR0a$se, sqrt(sandwich::vcovCL(gf, cluster = cl, type = "HC0", cadjust = FALSE)[j, j]), tolerance = 1e-6)
	expect_equal(vals$CR0b$se, sqrt(sandwich::vcovCL(gf, cluster = cl, type = "HC0")[j, j]), tolerance = 1e-6)
	expect_equal(vals$CR1$se, sqrt(sandwich::vcovCL(gf, cluster = cl, type = "HC1")[j, j]), tolerance = 1e-6)
	expect_equal(vals$CR2b$se, sqrt(as.matrix(clubSandwich::vcovCR(gf, cluster = cl, type = "CR2"))[j, j]), tolerance = 1e-6)
	expect_equal(vals$CR3$se, sqrt(as.matrix(clubSandwich::vcovCR(gf, cluster = cl, type = "CR3"))[j, j]), tolerance = 1e-6)
	ct = clubSandwich::coef_test(gf, vcov = "CR2", cluster = cl, test = "Satterthwaite")
	expect_equal(vals$CR2b$df, ct$df_Satt[j], tolerance = 1e-4)
})

test_that("Poisson GLMM: CR0 / CR0b / CR1 equal the merDeriv + sandwich cluster sandwich on lme4::glmer", {
	skip_if_not_installed("lme4"); skip_if_not_installed("merDeriv")
	inf = InferenceCountKKGLMM$new(re_tier_design("count", seed = 5))
	inf$compute_estimate()
	ctx = priv_of(inf)$cached_values$likelihood_test_context
	X = as.matrix(ctx$X); y = ctx$y; g = factor(ctx$group_id); j = ctx$j_treat
	gm = lme4::glmer(y ~ X - 1 + (1 | g), family = stats::poisson(), nAGQ = 25,
		control = lme4::glmerControl(optimizer = "bobyqa", optCtrl = list(maxfun = 1e5)))
	sig = as.numeric(attr(lme4::VarCorr(gm)$g, "stddev"))
	skip_if(log(sig) <= -5, "sigma_b at its boundary in the reference fit")
	U = as.matrix(merDeriv::estfun.glmerMod(gm, ranpar = "sd"))
	B = as.matrix(merDeriv::vcov.glmerMod(gm, full = TRUE, ranpar = "sd", information = "observed"))
	v0 = unname((B %*% crossprod(U) %*% B)[j, j])
	vals = re_cr_values(inf, c("CR0a", "CR0b", "CR1"))
	# 40 adaptive nodes (EDI) vs 25 (lme4) and lme4's finite-difference Hessian behind merDeriv's information
	expect_re_cr01(vals, v0, G = nlevels(g), n = length(y), k = ncol(X) + 1L, tol = 5e-3, info = "poisson glmm")
})

test_that("ordinal GLMM: CR0 / CR0b / CR1 equal the numDeriv cluster sandwich of the kernel's per-cluster likelihood", {
	skip_if_not_installed("numDeriv")
	inf = InferenceOrdinalKKGLMM$new(re_tier_design("ordinal", seed = 6))
	inf$compute_estimate()
	pr = priv_of(inf); ctx = pr$cached_values$likelihood_test_context
	par = as.numeric(pr$cached_mod$params); X = as.matrix(ctx$X); grp = ctx$group_id; ids = sort(unique(grp))
	nll = get("get_ordinal_glmm_neg_loglik_cpp", envir = asNamespace("EDI"))
	ll_vec = function(th) vapply(ids, function(gg) { r = grp == gg
		-nll(X[r, , drop = FALSE], ctx$y[r], grp[r], th, ctx$K, ctx$n_gh, 8) }, 0)
	ref = re_numderiv_cr0(ll_vec, par, re_free(par), ctx$j_treat)
	vals = re_cr_values(inf, c("CR0a", "CR0b", "CR1"))
	expect_re_cr01(vals, ref$v0, G = length(ids), n = length(ctx$y), k = ref$k, tol = 1e-4, info = "ordinal glmm")
})

test_that("CLMM (logit): CR0 / CR0b / CR1 equal the numDeriv sandwich of an R-coded Gauss-Hermite likelihood; every link runs", {
	skip_if_not_installed("numDeriv")
	des = re_tier_design("ordinal", seed = 7)
	inf = InferenceOrdinalKKCLMM$new(des)
	inf$compute_estimate()
	pr = priv_of(inf)
	par = as.numeric(pr$cached_mod$params)
	X = pr$clmm_X_for_rcpp(); yl = sort(unique(pr$y)); y = match(pr$y, yl); K = length(yl); grp = pr$clmm_group_id()
	ids = sort(unique(grp)); P = length(par); rule = gh_rule(EDI:::KK_CLMM_N_GH)
	ll_vec = function(th) vapply(ids, function(gg) {
		r = grp == gg; yg = y[r]; eta0 = drop(X[r, , drop = FALSE] %*% th[K:(P - 1L)])
		alpha = cumsum(c(th[1], exp(th[seq_len(K - 2L) + 1L])))
		lo = c(-Inf, alpha); up = c(alpha, Inf)
		b = sqrt(2) * exp(th[P]) * rule$nodes
		lse(rule$lw + vapply(b, function(bb) sum(log(pmax(1e-300, plogis(up[yg] - eta0 - bb) - plogis(lo[yg] - eta0 - bb)))), 0))
	}, 0)
	ref = re_numderiv_cr0(ll_vec, par, re_free(par), K)
	vals = re_cr_values(inf, c("CR0a", "CR0b", "CR1"))
	expect_re_cr01(vals, ref$v0, G = length(ids), n = length(y), k = ref$k, tol = 1e-4, info = "clmm logit")
	for (cls in list(InferenceOrdinalKKCLMMProbit, InferenceOrdinalKKCLMMCauchit, InferenceOrdinalKKCLMMCloglog)) {
		v = re_cr_values(cls$new(des), c("CR0a", "CR1"))
		expect_true(is.finite(v$CR0a$se) && v$CR0a$se > 0 && v$CR1$se > v$CR0a$se, info = cls$classname)
	}
})

test_that("clogit + GLMM (proportion): CR0 / CR0b / CR1 equal the numDeriv sandwich of the R-coded joint likelihood", {
	skip_if_not_installed("numDeriv")
	inf = InferencePropKKGLMM$new(re_tier_design("proportion", seed = 8, sd_pair = 1.5))
	inf$compute_estimate()
	pr = priv_of(inf); ctx = pr$cached_values$likelihood_test_context; d = ctx$d
	par = as.numeric(pr$cached_mod$params); j = ctx$j_T
	skip_if_not(isTRUE(d$has_discordant) && isTRUE(d$has_concordant))
	rule = gh_rule(20); nd = length(d$y_disc); gc = d$group_conc; gids = sort(unique(gc)); P = length(par)
	ll_vec = function(th) c(
		vapply(seq_len(nd), function(i) { eta = sum(d$X_disc[i, ] * th[2:(P - 1L)]); d$y_disc[i] * eta - log1p(exp(eta)) }, 0),
		vapply(gids, function(gg) { r = gc == gg; eta0 = drop(d$X_conc[r, , drop = FALSE] %*% th[1:(P - 1L)]); yg = d$y_conc[r]
			b = sqrt(2) * exp(th[P]) * rule$nodes
			lse(rule$lw + vapply(b, function(bb) sum(yg * (eta0 + bb) - log1p(exp(eta0 + bb))), 0)) }, 0))
	ref = re_numderiv_cr0(ll_vec, par, re_free(par), j)
	vals = re_cr_values(inf, c("CR0a", "CR0b", "CR1"))
	expect_re_cr01(vals, ref$v0, G = nd + length(gids), n = nd + length(d$y_conc), k = ref$k, tol = 1e-4, info = "clogit + glmm")
})

test_that("Weibull frailty (log-normal and Clayton log-gamma): CR0 / CR0b / CR1 equal numDeriv cluster sandwiches", {
	skip_if_not_installed("numDeriv")
	des = re_tier_design("survival", seed = 9)
	inf = InferenceSurvivalGLMMWeibullFrailtyNormalOneLik$new(des)
	inf$compute_estimate()
	pr = priv_of(inf); ctx = pr$cached_values$likelihood_test_context
	par = as.numeric(pr$cached_mod$params); X = as.matrix(ctx$X); grp = as.integer(ctx$group_id); ids = sort(unique(grp))
	nll = get("get_weibull_frailty_neg_loglik_cpp", envir = asNamespace("EDI"))
	ll_vec = function(th) vapply(ids, function(gg) { r = grp == gg
		-nll(X[r, , drop = FALSE], ctx$y[r], ctx$dead[r], grp[r], th, EDI:::KK_WEIBULL_FRAILTY_N_GH, 8) }, 0)
	ref = re_numderiv_cr0(ll_vec, par, re_free(par), ctx$j_treat)
	vals = re_cr_values(inf, c("CR0a", "CR0b", "CR1"))
	expect_re_cr01(vals, ref$v0, G = length(ids), n = length(ctx$y), k = ref$k, tol = 1e-4, info = "normal frailty")

	inf2 = InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik$new(des)
	inf2$compute_estimate()
	c2 = priv_of(inf2)$cached_values$likelihood_test_context
	par = as.numeric(c2$start); X = as.matrix(c2$X); y = c2$y; dead = c2$dead
	PI = matrix(as.integer(c2$pair_idx), ncol = 2L); S = as.integer(c2$singleton_rows); np = nrow(PI); P = length(par); p = ncol(X)
	ll_vec = function(th) {
		b = th[1:p]; ls = th[p + 1L]; sg = exp(ls); tht = exp(min(th[P], 6))
		lH = (log(y) - drop(X %*% b)) / sg; H = exp(lH); lf = lH - ls - log(y) - H
		c(vapply(seq_len(np), function(k) {
			i1 = PI[k, 1] + 1; i2 = PI[k, 2] + 1
			logA = log(expm1(tht * H[i1]) + expm1(tht * H[i2]) + 1)
			d1 = dead[i1] > 0.5; d2 = dead[i2] > 0.5
			if (!d1 && !d2) return(-logA / tht)
			if (d1 && !d2) return(lf[i1] + (-1 / tht - 1) * logA + (tht + 1) * H[i1])
			if (!d1 && d2) return(lf[i2] + (-1 / tht - 1) * logA + (tht + 1) * H[i2])
			log(tht + 1) + lf[i1] + lf[i2] + (-1 / tht - 2) * logA + (tht + 1) * (H[i1] + H[i2])
		}, 0), vapply(S + 1L, function(i) if (dead[i] > 0.5) lf[i] else -H[i], 0))
	}
	free = if (par[P] <= -5 || par[P] >= 6) seq_len(P - 1L) else seq_len(P)
	ref = re_numderiv_cr0(ll_vec, par, free, c2$j_treat)
	vals = re_cr_values(inf2, c("CR0a", "CR0b", "CR1"))
	expect_re_cr01(vals, ref$v0, G = np + length(S), n = length(y), k = ref$k, tol = 1e-4, info = "clayton")
})

test_that("random-effects classes refuse HC types, \"classical\" and (without a hat matrix) CR2 / CR3", {
	inf = InferenceCountKKGLMM$new(re_tier_design("count", seed = 10))
	for (se in c("HC1", "classical", "CR2b", "CR3"))
		expect_error(inf$compute_se(procedure = edi_wald(se = se)), class = "edi_unsupported_procedure", info = se)
	inf_l = InferenceContinKKGLMM$new(re_tier_design("continuous", seed = 10))
	for (se in c("HC2", "classical"))
		expect_error(inf_l$compute_se(procedure = edi_wald(se = se)), class = "edi_unsupported_procedure", info = se)
})

test_that("the no-argument edi_wald() follows the registry default on the random-effects classes", {
	for (cls in list(InferenceContinKKGLMM, InferenceCountKKGLMM)) {
		rt = if (identical(cls$classname, "InferenceContinKKGLMM")) "continuous" else "count"
		inf = cls$new(re_tier_design(rt, seed = 11))
		e = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES[[cls$classname]]
		named = if (is.na(e$cr_type_default)) "class_default" else e$cr_type_default
		expect_equal(suppressWarnings(as.numeric(inf$compute_se())),
			suppressWarnings(as.numeric(inf$compute_se(procedure = edi_wald(se = named)))), tolerance = 1e-12, info = cls$classname)
	}
})
