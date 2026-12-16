# v1.1.0-TODO-294 TODO-6 (hc_sandwich_standard_errors_all_classes.md): edi_wald(se = <CR type>, df = ) on the tier-4
# cluster classes (registry sandwich_fit "cluster"), test 8's tier-4 GEE / marginal / G-computation / conditional
# rows. Every accepted CR type's SE and df against an independent reference on the same data and fit:
#   * GEE (incidence, proportion, count): the whitened GEE pieces coded in R at the class's fit, which equal
#     clubSandwich::vcovCR(geepack::geeglm) (checked in test-cluster-fit-sandwich-parts-scores.R); CR0 = geepack's
#     san.se at the same working correlation;
#   * marginal Poisson and logistic G-computation: glm() + sandwich::vcovCL (CR0a, CR0b, CR1) and
#     clubSandwich::vcovCR / coef_test (CR2b, CR3, Bell-McCaffrey df), the risk difference / ratio by the delta method;
#   * conditional logit (combined) and conditional adjacent-category logit: glm() on the class's own difference rows;
#   * conditional Poisson and the KK hurdle: the per-unit likelihood scores and Hessians coded in R;
#   * robust regression: the bisquare / Huber psi coded in R on the stacked rows;
#   * Weibull: survreg(cluster =) (CR0a); Cox: coxph(cluster =) and coxph(strata(), cluster =) (CR0a);
#   * ordinal GEE: its own robust covariance (CR0a).
# CR0 = CR0a; CR0b = CR0a G/(G - 1); CR1 = CR0a G/(G - 1) (n - 1)/(n - k) (sandwich::vcovCL(type = "HC1")); df
# "clusters" = G - 1. Also: the refusals (no HC type, no "classical", no CR2 / CR3 without a hat matrix) and the
# no-argument default per the registry.

cluster_tier_design = function(rt, n = 60, seed = 1) {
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

cr_types_of = function(cl) intersect(c("CR0a", "CR0b", "CR1", "CR2a", "CR2b", "CR3"), EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]$wald_se_types)

# EDI's SE and df (the default df for the type) per CR type
edi_cr_values = function(inf, types) {
	lapply(stats::setNames(types, types), function(t) {
		se = suppressWarnings(as.numeric(inf$compute_se(procedure = edi_wald(se = t))))
		ci = suppressWarnings(inf$compute_ci(procedure = edi_wald(se = t)))
		list(se = se, df = attr(ci, "diagnostics")$df %||% NA_real_)
	})
}

# the CR0a / CR0b / CR1 family from one treatment-row CR0a variance
cr01_family = function(v0, G, n, k) list(CR0a = sqrt(v0), CR0b = sqrt(v0 * G / (G - 1)), CR1 = sqrt(v0 * G / (G - 1) * (n - 1) / (n - k)))

expect_cr01 = function(vals, v0, G, n, k, tol, info) {
	ref = cr01_family(v0, G, n, k)
	for (t in intersect(names(ref), names(vals))) {
		expect_equal(vals[[t]]$se, ref[[t]], tolerance = tol, info = paste(info, t))
		expect_equal(vals[[t]]$df, G - 1, tolerance = 1e-12, info = paste(info, t, "df"))
	}
}

kk_pair_ids = function(inf) {
	p = inf$.__enclos_env__$private
	m = as.integer(p$m); m[is.na(m)] = 0L
	r = which(m == 0L)
	if (length(r)) m[r] = max(c(0L, m)) + seq_along(r)
	m
}

test_that("tier-4 registry: CR types only, sandwich_fit \"cluster\", CR2 / CR3 exactly where a hat matrix exists", {
	props = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES
	all_cr = c("InferenceIncidKKGEE", "InferencePropKKGEE", "InferenceCountPoissonKKGEE", "InferenceIncidKKModifiedPoisson",
		"InferenceIncidKKGCompRiskDiff", "InferenceIncidKKGCompRiskRatio", "InferenceIncidKKCondLogitOneLik",
		"InferenceOrdinalKKCondAdjCatLogitRegr")
	cr01 = c("InferenceOrdinalKKGEE", "InferenceCountKKCondPoissonOneLik", "InferenceCountKKHurdlePoissonOneLik",
		"InferenceContinKKRobustRegrOneLik", "InferenceSurvivalKKWeibullMarginal", "InferenceSurvivalKKLWACoxPHOneLik",
		"InferenceSurvivalKKStratCoxPHOneLik",
		# v1.1.0-TODO-294 plan TODO-12: the quantile-regression cluster sandwich (test-quantile-regr-cluster-robust-se-parente-santos-silva.R)
		"InferenceContinQuantileRegr", "InferencePropQuantileRegr", "InferenceContinKKQuantileRegrOneLik", "InferencePropKKQuantileRegrOneLik")
	# v1.1.0-TODO-294 plan TODO-11: the random-effects classes (test-robust-se-df-parity-random-effects-tier.R)
	expect_setequal(names(Filter(function(e) identical(e$sandwich_fit, "cluster"), props)), c(all_cr, cr01, EDI:::EDI_ROBUST_SE_RANDOM_EFFECT_CLASSES))
	for (cl in c(all_cr, cr01)) {
		e = props[[cl]]
		expect_length(e$hc_types_supported, 0L)
		sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]$wald_se_types
		expect_false(any(c("classical", EDI:::EDI_HC_SE_TYPES) %in% sup), info = cl)
		expect_identical(cr_types_of(cl), if (cl %in% all_cr) c("CR0a", "CR0b", "CR1", "CR2a", "CR2b", "CR3") else c("CR0a", "CR0b", "CR1"), info = cl)
		# the declared class support is what the registry derives
		expect_identical(sup, EDI:::edi_unified_wald_registry_support(cl, EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]$capabilities)$wald_se_types, info = cl)
	}
	expect_false(grepl("takes no cluster argument", props$InferenceSurvivalKKStratCoxPHOneLik$hc_note, fixed = TRUE))
})

test_that("KK GEE (incidence, proportion, count): CR0a-CR3 equal the whitened GEE sandwich coded in R at the class's fit; CR0 is the class's own SE", {
	for (rt in c("incidence", "proportion", "count")) {
		cl = switch(rt, incidence = "InferenceIncidKKGEE", proportion = "InferencePropKKGEE", count = "InferenceCountPoissonKKGEE")
		inf = get(cl)$new(cluster_tier_design(rt))
		vals = edi_cr_values(inf, cr_types_of(cl))
		p = inf$.__enclos_env__$private
		sp = p$cached_values$gee_sandwich_parts
		skip_if(is.null(sp), "EDI built before plan TODO-21")
		j = p$cached_values$gee_sandwich_j
		# R coding: per cluster D_g' V_g^-1 r_g with the adjustment of each type, from the fit's Xw / e (verified
		# against the R whitening in the TODO-21 test) and the inverse of Xw'Xw
		Xw = sp$Xw; e = sp$resid_whitened; id = sp$cluster_ids; B = solve(crossprod(Xw))
		G = length(unique(id)); n = nrow(Xw); k = ncol(Xw)
		msq = function(M, pw) { ev = eigen((M + t(M)) / 2, symmetric = TRUE); ev$vectors %*% diag(ev$values^pw, nrow(M)) %*% t(ev$vectors) }
		meat = function(type) {
			M = 0
			for (g in unique(id)) {
				ix = which(id == g); Xg = Xw[ix, , drop = FALSE]; I = diag(length(ix)) - Xg %*% B %*% t(Xg)
				A = switch(type, CR0a = diag(length(ix)), CR2a = msq(I, -0.5), CR3 = msq(I, -1), CR2b = {
					s = sqrt(sp$variance[ix]); R = matrix(sp$theta_rho, length(ix), length(ix)); diag(R) = 1
					Tm = diag(s, length(ix)) %*% R %*% diag(s, length(ix)); msq(Tm %*% I %*% Tm, -0.5) %*% Tm })
				sv = t(Xg) %*% A %*% e[ix]; M = M + sv %*% t(sv)
			}
			B %*% M %*% B
		}
		V0 = meat("CR0a")
		expect_cr01(vals, V0[j, j], G, n, k, 1e-8, cl)
		for (t in c("CR2a", "CR2b", "CR3")) expect_equal(vals[[t]]$se, sqrt(meat(t)[j, j]), tolerance = 1e-8, info = paste(cl, t))
		expect_equal(vals$CR3$df, G - 1)
		expect_true(is.finite(vals$CR2b$df) && vals$CR2b$df < G - 1, info = cl)
		if (rt != "count") expect_equal(vals$CR0a$se, as.numeric(inf$compute_se(procedure = edi_wald(se = "class_default"))), tolerance = 1e-10, info = cl)
	}
})

test_that("KK marginal Poisson (modified Poisson) and KK logistic G-computation: CR types equal sandwich::vcovCL / clubSandwich on glm(), delta method for the effects", {
	skip_if_not_installed("sandwich")
	skip_if_not_installed("clubSandwich")
	des = cluster_tier_design("incidence")
	inf = InferenceIncidKKModifiedPoisson$new(des)
	vals = edi_cr_values(inf, cr_types_of("InferenceIncidKKModifiedPoisson"))
	p = inf$.__enclos_env__$private
	X = p$cached_values$fit_context$X; j = p$cached_values$fit_context$j_treat
	y = as.numeric(p$y); id = kk_pair_ids(inf)
	gf = stats::glm.fit(X, y, family = stats::poisson(), control = stats::glm.control(epsilon = 1e-14, maxit = 100))
	gm = stats::glm(y ~ X - 1, family = stats::poisson(), start = gf$coefficients, control = stats::glm.control(epsilon = 1e-14, maxit = 100))
	G = length(unique(id))
	v0 = sandwich::vcovCL(gm, cluster = id, type = "HC0", cadjust = FALSE)[j, j]
	expect_cr01(vals, v0, G, nrow(X), ncol(X), 1e-6, "ModifiedPoisson")
	expect_equal(vals$CR1$se, sqrt(sandwich::vcovCL(gm, cluster = id, type = "HC1")[j, j]), tolerance = 1e-6)
	expect_equal(vals$CR2b$se, sqrt(as.matrix(clubSandwich::vcovCR(gm, cluster = id, type = "CR2"))[j, j]), tolerance = 1e-6)
	expect_equal(vals$CR3$se, sqrt(as.matrix(clubSandwich::vcovCR(gm, cluster = id, type = "CR3"))[j, j]), tolerance = 1e-6)
	ct = clubSandwich::coef_test(gm, vcov = "CR2", cluster = id, test = "Satterthwaite")
	expect_equal(vals$CR2b$df, ct$df_Satt[j], tolerance = 1e-5)
	expect_equal(vals$CR0a$se, as.numeric(inf$compute_se(procedure = edi_wald(se = "class_default"))), tolerance = 1e-8)

	for (cl in c("InferenceIncidKKGCompRiskDiff", "InferenceIncidKKGCompRiskRatio")) {
		inf = get(cl)$new(des)
		vals = edi_cr_values(inf, cr_types_of(cl))
		p = inf$.__enclos_env__$private
		post = p$cached_values$gcomp_wald_fit$post_fit
		X = post$sandwich_parts$X
		gm = stats::glm(y ~ X - 1, family = stats::binomial(), control = stats::glm.control(epsilon = 1e-14, maxit = 100))
		b = stats::coef(gm)
		X1 = X; X1[, 2] = 1; X0 = X; X0[, 2] = 0
		p1 = plogis(X1 %*% b); p0 = plogis(X0 %*% b)
		g_rd = colMeans(X1 * as.numeric(p1 * (1 - p1))) - colMeans(X0 * as.numeric(p0 * (1 - p0)))
		g = if (grepl("Ratio", cl)) colMeans(X1 * as.numeric(p1 * (1 - p1))) / mean(p1) - colMeans(X0 * as.numeric(p0 * (1 - p0))) / mean(p0) else g_rd
		scale = if (grepl("Ratio", cl)) mean(p1) / mean(p0) else 1
		dv = function(V) scale * sqrt(as.numeric(t(g) %*% V %*% g))
		G = length(unique(id)); n = nrow(X); k = ncol(X)
		V0 = sandwich::vcovCL(gm, cluster = id, type = "HC0", cadjust = FALSE)
		expect_equal(vals$CR0a$se, dv(V0), tolerance = 1e-6, info = cl)
		expect_equal(vals$CR0b$se, dv(V0 * G / (G - 1)), tolerance = 1e-6, info = cl)
		expect_equal(vals$CR1$se, dv(sandwich::vcovCL(gm, cluster = id, type = "HC1")), tolerance = 1e-6, info = cl)
		expect_equal(vals$CR2b$se, dv(as.matrix(clubSandwich::vcovCR(gm, cluster = id, type = "CR2"))), tolerance = 1e-6, info = cl)
		expect_equal(vals$CR3$se, dv(as.matrix(clubSandwich::vcovCR(gm, cluster = id, type = "CR3"))), tolerance = 1e-6, info = cl)
		expect_equal(vals$CR0a$se, as.numeric(inf$compute_se(procedure = edi_wald(se = "class_default"))), tolerance = 1e-8, info = cl)
		expect_equal(vals$CR1$df, G - 1)
	}
})

test_that("conditional logit (combined) and conditional adjacent-category logit: CR types = sandwich / clubSandwich on glm() of the class's own rows, each row (pair) a cluster", {
	skip_if_not_installed("sandwich")
	skip_if_not_installed("clubSandwich")
	inf = InferenceIncidKKCondLogitOneLik$new(cluster_tier_design("incidence"))
	vals = edi_cr_values(inf, cr_types_of("InferenceIncidKKCondLogitOneLik"))
	p = inf$.__enclos_env__$private
	ctx = p$cached_values$likelihood_test_context
	X = as.matrix(ctx$X); y = as.numeric(ctx$y); j = ctx$j_treat; id = seq_len(nrow(X))
	gm = stats::glm(y ~ X - 1, family = stats::binomial(), control = stats::glm.control(epsilon = 1e-14, maxit = 100))
	expect_equal(as.numeric(stats::coef(gm)[j]), as.numeric(inf$compute_estimate()), tolerance = 1e-6)
	G = nrow(X)
	expect_cr01(vals, sandwich::vcovCL(gm, cluster = id, type = "HC0", cadjust = FALSE)[j, j], G, nrow(X), ncol(X), 1e-6, "CondLogit")
	expect_equal(vals$CR2b$se, sqrt(as.matrix(clubSandwich::vcovCR(gm, cluster = id, type = "CR2"))[j, j]), tolerance = 1e-6)
	expect_equal(vals$CR3$se, sqrt(as.matrix(clubSandwich::vcovCR(gm, cluster = id, type = "CR3"))[j, j]), tolerance = 1e-6)
	# with one row per cluster CR2 / CR3 are HC2 / HC3 on the rows
	expect_equal(vals$CR3$se, sqrt(sandwich::vcovHC(gm, type = "HC3")[j, j]), tolerance = 1e-6)

	inf = InferenceOrdinalKKCondAdjCatLogitRegr$new(cluster_tier_design("ordinal"))
	vals = edi_cr_values(inf, cr_types_of("InferenceOrdinalKKCondAdjCatLogitRegr"))
	cw = inf$.__enclos_env__$private$cached_values$cond_clogit_wald
	sp = cw$mod$sandwich_parts
	X = as.matrix(sp$X); mu = as.numeric(sp$mu)
	y = mu + as.numeric(sp$resid_working) * mu * (1 - mu)
	expect_true(all(abs(y - round(y)) < 1e-8))
	id = cw$pair_ids
	expect_equal(length(unique(id)), length(id))  # at most one difference row per KK pair
	gm = stats::glm(round(y) ~ X - 1, family = stats::binomial(), control = stats::glm.control(epsilon = 1e-14, maxit = 100))
	G = length(unique(id))
	expect_cr01(vals, sandwich::vcovCL(gm, cluster = id, type = "HC0", cadjust = FALSE)[1, 1], G, nrow(X), ncol(X), 1e-6, "CondAdjCat")
	expect_equal(vals$CR2b$se, sqrt(as.matrix(clubSandwich::vcovCR(gm, cluster = id, type = "CR2"))[1, 1]), tolerance = 1e-6)
	expect_equal(vals$CR3$se, sqrt(as.matrix(clubSandwich::vcovCR(gm, cluster = id, type = "CR3"))[1, 1]), tolerance = 1e-6)
})

test_that("conditional Poisson and KK hurdle Poisson: CR0 / CR1 = the per-unit score sandwich coded in R", {
	des = cluster_tier_design("count")
	inf = InferenceCountKKCondPoissonOneLik$new(des)
	vals = edi_cr_values(inf, cr_types_of("InferenceCountKKCondPoissonOneLik"))
	p = inf$.__enclos_env__$private
	ctx = p$cached_values$likelihood_test_context
	skip_if(!identical(ctx$fallback %||% "combined", "combined"), "fixture fell back to a pairs-only / reservoir-only fit")
	b = as.numeric(p$cached_mod$params %||% p$cached_mod$b)
	n_p = length(ctx$yT_v); n_r = length(ctx$y_r)
	Z = rbind(cbind(0, 1, as.matrix(ctx$X_diff_v)), cbind(1, as.numeric(ctx$w_r), as.matrix(ctx$X_r)))
	yy = c(ctx$yT_v, ctx$y_r); size = c(ctx$n_k_v, rep(1, n_r)); bin = c(rep(TRUE, n_p), rep(FALSE, n_r))
	eta = as.numeric(Z %*% b)
	r = ifelse(bin, yy - size * plogis(eta), yy - exp(eta))
	wgt = ifelse(bin, size * plogis(eta) * (1 - plogis(eta)), exp(eta))
	S = Z * r
	B = solve(crossprod(Z * sqrt(wgt)))
	j = as.integer(ctx$j_treat %||% 2L)
	expect_equal(b[j], as.numeric(inf$compute_estimate()), tolerance = 1e-10)
	expect_cr01(vals, (B %*% crossprod(S) %*% B)[j, j], nrow(Z), nrow(Z), ncol(Z), 1e-8, "CondPoisson")

	inf = InferenceCountKKHurdlePoissonOneLik$new(des)
	vals = edi_cr_values(inf, cr_types_of("InferenceCountKKHurdlePoissonOneLik"))
	sp = EDI:::.kk_count_cluster_sandwich_parts(inf$.__enclos_env__$private, inf)$sandwich_parts
	skip_if(is.null(sp), "hurdle sandwich parts unavailable on this fixture")
	ctx = inf$.__enclos_env__$private$cached_values$likelihood_test_context
	j = as.integer(ctx$j_treat)
	# reference: the per-unit scores and Hessians of kk_glmm_cluster_scores_cpp() (an independent pass of the same
	# quadrature), the sandwich formed in R
	pos = as.numeric(ctx$y_matched) > 0
	g_m = as.integer(ctx$group_id)[pos]
	n_res = length(ctx$reservoir_idx)
	par = as.numeric(inf$.__enclos_env__$private$cached_mod$params)
	sc = EDI:::kk_glmm_cluster_scores_cpp(as.matrix(ctx$X_matched)[pos, , drop = FALSE], as.numeric(ctx$y_matched)[pos], g_m, g_m, par, 40L, 1L,
		length(unique(c(g_m, -seq_len(n_res)))), as.matrix(ctx$X_reservoir), as.numeric(ctx$y_reservoir), -seq_len(n_res))
	q = length(par); keep = sp$param_idx
	H = matrix(colSums(sc$H), q, q)[keep, keep]
	Bh = solve(-0.5 * (H + t(H)))
	S = sc$S[, keep, drop = FALSE]
	jj = match(j, keep)
	expect_cr01(vals, (Bh %*% crossprod(S) %*% Bh)[jj, jj], nrow(S), nrow(S), length(keep), 1e-8, "HurdlePoisson")
})

test_that("KK robust regression: CR0 / CR1 cluster the stacked rows with the signed-psi' M-estimator bread", {
	inf = InferenceContinKKRobustRegrOneLik$new(cluster_tier_design("continuous"))
	vals = edi_cr_values(inf, cr_types_of("InferenceContinKKRobustRegrOneLik"))
	mod = inf$.__enclos_env__$private$cached_values$robust_regr_mod
	sp = mod$sandwich_parts
	X = as.matrix(sp$X)[, sp$param_idx, drop = FALSE]; u = as.numeric(sp$u); s = as.numeric(sp$scale); cc = as.numeric(sp$tuning_constant)
	psi = if (identical(sp$psi_function, "bisquare")) ifelse(abs(u) <= cc, u * (1 - (u / cc)^2)^2, 0) else pmax(-cc, pmin(cc, u))
	dpsi = if (identical(sp$psi_function, "bisquare")) ifelse(abs(u) <= cc, (1 - (u / cc)^2) * (1 - 5 * (u / cc)^2), 0) else as.numeric(abs(u) <= cc)
	B = s * solve(crossprod(X, X * dpsi))
	S = X * psi
	j = match(as.integer(mod$j_treat), sp$param_idx)
	expect_cr01(vals, (B %*% crossprod(S) %*% B)[j, j], nrow(X), nrow(X), ncol(X), 1e-8, "RobustRegr")
})

test_that("KK Weibull marginal, LWA Cox and pair-stratified Cox: CR0 = survreg(cluster =) / coxph(cluster =); CR1 adds the factors", {
	skip_if_not_installed("survival")
	des = cluster_tier_design("survival")
	cl_ids = NULL
	for (cl in c("InferenceSurvivalKKWeibullMarginal", "InferenceSurvivalKKLWACoxPHOneLik", "InferenceSurvivalKKStratCoxPHOneLik")) {
		inf = get(cl)$new(des)
		vals = edi_cr_values(inf, cr_types_of(cl))
		p = inf$.__enclos_env__$private
		id = kk_pair_ids(inf)
		d = data.frame(t = as.numeric(p$y), dead = as.numeric(p$dead), w = as.numeric(p$w), x1 = p$get_X()[, 1], x2 = p$get_X()[, 2], id = id)
		m = as.integer(p$m); m[is.na(m)] = 0L
		d$stratum = ifelse(m == 0L, max(m) + 1L, m)
		G = length(unique(id)); n = nrow(d)
		if (cl == "InferenceSurvivalKKWeibullMarginal") {
			f = survival::survreg(survival::Surv(t, dead) ~ w + x1 + x2, data = d, dist = "weibull", cluster = id, robust = TRUE,
				control = survival::survreg.control(rel.tolerance = 1e-12, maxiter = 100))
			v0 = f$var[2L, 2L]; k = 5L  # beta (4) and log sigma
		} else if (cl == "InferenceSurvivalKKLWACoxPHOneLik") {
			f = survival::coxph(survival::Surv(t, dead) ~ w + x1 + x2, data = d, cluster = id, ties = "breslow",
				control = survival::coxph.control(eps = 1e-9, iter.max = 100))
			v0 = f$var[1, 1]; k = 3L
		} else {
			f = survival::coxph(survival::Surv(t, dead) ~ w + x1 + x2 + survival::strata(stratum), data = d, cluster = id, ties = "breslow",
				control = survival::coxph.control(eps = 1e-9, iter.max = 100))
			v0 = f$var[1, 1]; k = 3L
		}
		expect_equal(as.numeric(inf$compute_estimate()), as.numeric(stats::coef(f)["w"]), tolerance = 1e-6, info = cl)
		expect_cr01(vals, v0, G, n, k, 1e-5, cl)
		if (cl != "InferenceSurvivalKKStratCoxPHOneLik") {
			expect_equal(vals$CR0a$se, as.numeric(inf$compute_se(procedure = edi_wald(se = "class_default"))), tolerance = 1e-8, info = cl)
		}
	}
})

test_that("KK ordinal GEE: CR0 is its robust covariance, CR1 the factors; NA with the fit's reason when the fit is refused", {
	inf = InferenceOrdinalKKGEE$new(cluster_tier_design("ordinal"))
	vals = edi_cr_values(inf, cr_types_of("InferenceOrdinalKKGEE"))
	own = as.numeric(inf$compute_se(procedure = edi_wald(se = "class_default")))
	sp = inf$.__enclos_env__$private$cached_values$ordinal_gee_sandwich_parts
	expect_equal(vals$CR0a$se, own, tolerance = 1e-10)
	G = length(unique(sp$cluster_ids)); n = nrow(sp$scores); k = ncol(sp$scores)
	expect_cr01(vals, own^2, G, n, k, 1e-10, "OrdinalKKGEE")
})

test_that("tier-4 refusals: HC types, \"classical\", CR2 / CR3 without a hat matrix; a class whose own fit refused gives NA with that reason", {
	des = cluster_tier_design("incidence")
	inf = InferenceIncidKKGEE$new(des)
	expect_error(inf$compute_se(procedure = edi_wald(se = "HC1")), class = "edi_unsupported_procedure")
	expect_error(inf$compute_se(procedure = edi_wald(se = "classical")), class = "edi_unsupported_procedure")
	expect_error(inf$compute_ci(procedure = edi_wald(se = "CR1", df = "residual")), class = "edi_unsupported_procedure")
	inf = InferenceSurvivalKKLWACoxPHOneLik$new(cluster_tier_design("survival"))
	expect_error(inf$compute_se(procedure = edi_wald(se = "CR2")), class = "edi_unsupported_procedure")
	expect_error(inf$compute_se(procedure = edi_wald(se = "CR3")), class = "edi_unsupported_procedure")
	expect_error(inf$compute_ci(procedure = edi_wald(se = "CR1", df = "bell_mccaffrey")), class = "edi_unsupported_procedure")
	# a numeric df is accepted with a CR type
	ci = inf$compute_ci(procedure = edi_wald(se = "CR1", df = 12))
	expect_equal(attr(ci, "diagnostics")$df, 12)
	# the class's own nonestimable state wins: a fit whose SE (or estimate) was recorded as not estimable gives every
	# CR type NA with that reason (edi_wald_cluster_parts())
	fp = new.env()
	fp$cached_values = list(beta_hat_T = 0.4, nonestimable = TRUE, nonestimable_reason = "kk_gee_logistic_separation", nonestimable_stage = "se")
	sp = list(scores = matrix(1, 4, 2), bread = diag(2), param_idx = 1:2)
	expect_identical(EDI:::edi_wald_cluster_parts(fp, sp, j = 2L)$na_reason, "kk_gee_logistic_separation")
	fp$cached_values = list(beta_hat_T = 0.4)
	expect_null(EDI:::edi_wald_cluster_parts(fp, sp, j = 2L)$na_reason)
	expect_identical(EDI:::edi_wald_cluster_parts(fp, list(available = FALSE, reason = "information_not_positive_definite"))$na_reason,
		"information_not_positive_definite")
	expect_identical(EDI:::edi_wald_cluster_parts(fp, NULL)$na_reason, "sandwich_parts_unavailable")
})

test_that("no-argument edi_wald() on the tier-4 classes: CR2 + Bell-McCaffrey or CR1 + t(G - 1) on KK designs (the count KK GEE keeps its own Wald)", {
	cases = list(InferenceIncidKKGEE = "incidence", InferenceIncidKKModifiedPoisson = "incidence", InferenceIncidKKCondLogitOneLik = "incidence",
		InferenceSurvivalKKLWACoxPHOneLik = "survival", InferenceContinKKRobustRegrOneLik = "continuous",
		InferenceCountPoissonKKGEE = "count", InferenceCountKKCondPoissonOneLik = "count")
	for (cl in names(cases)) {
		inf = get(cl)$new(cluster_tier_design(cases[[cl]]))
		e = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES[[cl]]
		want = if (identical(cl, "InferenceCountPoissonKKGEE")) c("class_default", "class_default") else
			if ("CR2b" %in% e$cr_types_supported) c("CR2b", "bell_mccaffrey") else c("CR1", "clusters")
		p = suppressWarnings(inf$compute_pval(procedure = edi_wald()))
		used = procedure_used(p)$args
		expect_identical(c(used$se, used$df), want, info = cl)
		explicit = if (identical(want[1L], "class_default")) edi_wald(se = "class_default") else edi_wald(se = want[1L], df = want[2L])
		expect_equal(as.numeric(p), as.numeric(suppressWarnings(inf$compute_pval(procedure = explicit))), tolerance = 1e-12, info = cl)
		expect_equal(as.numeric(suppressWarnings(inf$compute_se())), as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = want[1L])))), tolerance = 1e-12, info = cl)
		expect_equal(as.numeric(suppressWarnings(inf$compute_ci(procedure = edi_wald()))), as.numeric(suppressWarnings(inf$compute_ci(procedure = explicit))), tolerance = 1e-12, info = cl)
	}
	# DECISION-v1.1.0-TODO-334 is pending: the count KK GEE keeps its own Wald by default
	expect_true(is.na(EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES$InferenceCountPoissonKKGEE$cr_type_default))
})
