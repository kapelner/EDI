# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) TODO-4: fixture designs for the tier-2
# (GLM) edi_wald(se = , df = ) tests and the golden generators in R/package_tests/robust_se_df_goldens/
# (generate_robust_se_df_goldens_glm.R, capture_tier2_class_default_golden.R), which source this file.
# Every design is rebuilt deterministically from a fixed seed, so the stored goldens and the live
# reference fits see the same data.
#
#   rse_glm_unit_data():    n = 60, covariate x with one high-leverage unit (HC4 / HC4m / HC5 differ from
#                           HC3); a binary (yb), an overdispersed count (yc) and a fractional (yp) response.
#   rse_glm_cluster_data(): G = 8 clusters of unequal sizes (3..10), cluster-level treatment, a unit-level x
#                           and a cluster-level z, with a cluster random effect in every response.
#   rse_glm_pair_data():    20 pairs (KK-style clusters of 2) with a pair-level covariate zp.

rse_glm_unit_data = function() {
	set.seed(294041L)
	n = 60L
	x = round(stats::rnorm(n), 6)
	x[7L] = -4.2
	w = rep(c(1, 0, 0, 1, 0, 1), length.out = n)
	pb = pmin(pmax(0.32 + 0.18 * w + 0.045 * x, 0.03), 0.97)
	yb = as.integer(stats::runif(n) < pb)
	yc = stats::rnbinom(n, mu = exp(0.5 + 0.4 * w + 0.3 * x), size = 1.8)
	yp = round(stats::plogis(-0.2 + 0.5 * w + 0.4 * x + stats::rnorm(n, sd = 0.7 + 0.4 * w)), 6)
	data.frame(yb = yb, yc = yc, yp = yp, w = w, x = x)
}

rse_glm_cluster_data = function() {
	set.seed(294042L)
	sizes = c(3L, 4L, 5L, 6L, 7L, 8L, 9L, 10L)
	G = length(sizes)
	cl = rep(seq_len(G), sizes)
	n = length(cl)
	w = rep(c(1, 0, 1, 0, 0, 1, 1, 0), sizes)
	z = round(rep(stats::rnorm(G), sizes), 6)
	x = round(stats::rnorm(n), 6)
	u = rep(stats::rnorm(G, sd = 0.5), sizes)
	pb = pmin(pmax(0.35 + 0.15 * w + 0.04 * x + 0.04 * z + 0.08 * u, 0.03), 0.97)
	yb = as.integer(stats::runif(n) < pb)
	yc = stats::rpois(n, exp(0.6 + 0.3 * w + 0.25 * x + 0.2 * z + u))
	yp = round(stats::plogis(-0.1 + 0.4 * w + 0.3 * x + 0.2 * z + u + stats::rnorm(n, sd = 0.6)), 6)
	data.frame(yb = yb, yc = yc, yp = yp, w = w, x = x, z = z, cl = cl)
}

rse_glm_pair_data = function() {
	set.seed(294043L)
	G = 20L
	cl = rep(seq_len(G), each = 2L)
	w = rep(c(1, 0), times = G)
	zp = round(rep(stats::rnorm(G), each = 2L), 6)
	u = rep(stats::rnorm(G, sd = 0.5), each = 2L)
	pb = pmin(pmax(0.38 + 0.18 * w + 0.05 * zp + 0.08 * u, 0.03), 0.97)
	yb = as.integer(stats::runif(2L * G) < pb)
	yc = stats::rpois(2L * G, exp(0.7 + 0.3 * w + 0.3 * zp + u))
	yp = round(stats::plogis(0.1 + 0.4 * w + 0.3 * zp + u + stats::rnorm(2L * G, sd = 0.6)), 6)
	data.frame(yb = yb, yc = yc, yp = yp, w = w, zp = zp, cl = cl)
}

# The tier-2 classes: the response type each runs on, the column of the data it reads, the glm() family of
# its working fit, and the effect it reports ("coef" = the treatment coefficient; "rd" / "rr" / "md" = the
# G-computation risk difference / risk ratio / mean difference, by the delta method on the working fit).
RSE_GLM_CLASSES = list(
	InferenceIncidLogRegr = list(response = "incidence", y = "yb", family = "binomial", effect = "coef"),
	InferenceIncidProbitRegr = list(response = "incidence", y = "yb", family = "binomial_probit", effect = "coef"),
	InferenceIncidLogBinomial = list(response = "incidence", y = "yb", family = "binomial_log", effect = "coef"),
	InferenceIncidModifiedPoisson = list(response = "incidence", y = "yb", family = "poisson", effect = "coef"),
	InferenceIncidBinomialIdentityRiskDiff = list(response = "incidence", y = "yb", family = "binomial_identity", effect = "coef"),
	InferenceCountPoisson = list(response = "count", y = "yc", family = "poisson", effect = "coef"),
	InferenceCountQuasiPoisson = list(response = "count", y = "yc", family = "quasipoisson", effect = "coef"),
	InferenceCountRobustPoisson = list(response = "count", y = "yc", family = "poisson", effect = "coef"),
	InferencePropFractionalLogit = list(response = "proportion", y = "yp", family = "quasibinomial", effect = "coef"),
	InferenceIncidGCompRiskDiff = list(response = "incidence", y = "yb", family = "binomial", effect = "rd"),
	InferenceIncidGCompRiskRatio = list(response = "incidence", y = "yb", family = "binomial", effect = "rr"),
	InferencePropGCompMeanDiff = list(response = "proportion", y = "yp", family = "quasibinomial", effect = "md")
)

rse_glm_new = function(class_name, des) {
	suppressWarnings(suppressMessages(get(class_name, envir = asNamespace("EDI"))$new(des, verbose = FALSE)))
}

rse_glm_fill = function(des, covariates, w, y) {
	des$add_all_subjects_to_experiment(covariates)
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	des
}

# A unit-level design (covariate x) for a class.
rse_glm_unit_design = function(class_name) {
	k = RSE_GLM_CLASSES[[class_name]]; d = rse_glm_unit_data()
	rse_glm_fill(DesignFixedTestFixture$new(n = nrow(d), response_type = k$response, verbose = FALSE),
		data.frame(x = d$x), d$w, d[[k$y]])
}

# A cluster-randomized design (covariates x, z; cluster column cl).
rse_glm_cluster_design = function(class_name) {
	k = RSE_GLM_CLASSES[[class_name]]; d = rse_glm_cluster_data()
	rse_glm_fill(DesignFixedCluster$new(n = nrow(d), response_type = k$response, cluster_col = "cl", verbose = FALSE),
		data.frame(x = d$x, z = d$z, cl = factor(d$cl)), d$w, d[[k$y]])
}

# A pair-clustered design (covariate zp, constant within each pair).
rse_glm_pair_design = function(class_name) {
	k = RSE_GLM_CLASSES[[class_name]]; d = rse_glm_pair_data()
	rse_glm_fill(DesignFixedCluster$new(n = nrow(d), response_type = k$response, cluster_col = "cl", verbose = FALSE),
		data.frame(zp = d$zp, cl = factor(d$cl)), d$w, d[[k$y]])
}

rse_glm_design = function(class_name, design) {
	switch(design, unit = rse_glm_unit_design(class_name), cluster = rse_glm_cluster_design(class_name),
		pair = rse_glm_pair_design(class_name))
}

rse_glm_data = function(design) {
	switch(design, unit = rse_glm_unit_data(), cluster = rse_glm_cluster_data(), pair = rse_glm_pair_data())
}

rse_glm_formula = function(class_name, design) {
	y = RSE_GLM_CLASSES[[class_name]]$y
	stats::as.formula(paste(y, "~", switch(design, unit = "w + x", cluster = "w + x + z", pair = "w + zp")))
}

# True when the installed EDI's GLM fitters return sandwich_parts (v1.1.0-TODO-294 plan TODO-14 to TODO-16): the
# tier-2 sandwich SE types read them, so the tests that need them skip on a build without them.
rse_glm_parts_available = function() {
	f = get("fast_logistic_regression_with_var_cpp", envir = asNamespace("EDI"))
	g = get("gcomp_logistic_post_fit_cpp", envir = asNamespace("EDI"))
	X = cbind(1, rep(0:1, 10), seq(-1, 1, length.out = 20))
	y = rep(c(0, 1, 1, 0, 1), 4)
	r = tryCatch(f(X = X, y = y), error = function(e) NULL)
	b = as.numeric(r$b)
	mu = as.numeric(stats::plogis(X %*% b))
	p = tryCatch(g(X_fit = X, y = y, coef_hat = b, mu_hat = mu, j_treat = 2L), error = function(e) NULL)
	!is.null(r$sandwich_parts) && !is.null(p$sandwich_parts) && !is.null(p$grad_rd)
}

# DECISION-v1.1.0-TODO-294k: TRUE when the installed EDI's fractional-logit G-computation post-fit returns the
# working fit's Pearson dispersion in its sandwich_parts (needed by InferencePropGCompMeanDiff's
# edi_wald(se = "classical"); an older build gives that cell NA with reason "gcomp_dispersion_unavailable").
rse_gcomp_dispersion_available = function() {
	g = get("gcomp_fractional_logit_post_fit_cpp", envir = asNamespace("EDI"))
	X = cbind(1, rep(0:1, 10), seq(-1, 1, length.out = 20))
	y = rep(c(0.2, 0.7, 0.5, 0.4, 0.9), 4)
	b = c(0, 0.3, 0.2)
	p = tryCatch(g(X_fit = X, y = y, coef_hat = b, mu_hat = as.numeric(stats::plogis(X %*% b)), j_treat = 2L), error = function(e) NULL)
	!is.null(p$sandwich_parts$dispersion)
}

skip_without_gcomp_dispersion = function() {
	if (!rse_gcomp_dispersion_available()) {
		testthat::skip("the installed EDI's fractional-logit G-computation post-fit does not return its dispersion yet (needs the rebuild with DECISION-v1.1.0-TODO-294k)")
	}
}

skip_without_glm_sandwich_parts = function() {
	if (!rse_glm_parts_available()) {
		testthat::skip("the installed EDI's GLM fitters do not return sandwich_parts yet (needs the rebuild with v1.1.0-TODO-294 plan TODO-14 to TODO-16)")
	}
}

# ---- test 8 references (tier 2) -------------------------------------------------------------------------
# The equivalent glm() of each (class, design) and the reference value of every (se, df) cell (plan test 8
# table, tier-2 rows): summary(glm()) for "classical"; sandwich::vcovHC(glm, type) for the HC types (weighted hat
# matrix); sandwich::vcovCL for CR0a (cadjust = FALSE), CR0b and CR1 (type = "HC1"); clubSandwich::vcovCR for CR2b
# and CR3, with coef_test / linear_contrast(test = "Satterthwaite") for the CR2b Bell-McCaffrey df; CR2a is the
# hand-coded whitened form and its working-independence df (no package implements it). The G-computation classes
# propagate each coefficient covariance V by the delta method, se^2 = g' V g with g the gradient of the standardized
# effect (the risk ratio on the log scale). "classical" there is the working fit's model-based covariance:
# dispersion 1 (summary(glm)$cov.unscaled) for the two logistic classes, and vcov() of the quasi-binomial working fit
# (Pearson dispersion x cov.unscaled) for InferencePropGCompMeanDiff (DECISION-v1.1.0-TODO-294k). The glm() fits are
# converged tightly (epsilon 1e-14), so the IRLS weights sandwich stores match the final coefficients.

rse_glm_family = function(name) {
	switch(name, binomial = stats::binomial(), binomial_probit = stats::binomial(link = "probit"),
		binomial_log = stats::binomial(link = "log"), binomial_identity = stats::binomial(link = "identity"),
		poisson = stats::poisson(), quasipoisson = stats::quasipoisson(), quasibinomial = stats::quasibinomial())
}

rse_glm_reference_fit = function(class_name, design) {
	k = RSE_GLM_CLASSES[[class_name]]; d = rse_glm_data(design); f = rse_glm_formula(class_name, design)
	fam = rse_glm_family(k$family)
	p = ncol(stats::model.matrix(f, d))
	start = switch(k$family, binomial_log = c(log(mean(d[[k$y]])) - 0.05, rep(0, p - 1L)),
		binomial_identity = c(mean(d[[k$y]]), rep(0, p - 1L)), NULL)
	suppressWarnings(stats::glm(f, data = d, family = fam, start = start, control = stats::glm.control(epsilon = 1e-14, maxit = 500)))
}

# Hand-coded whitened CR2 (CR2a) for a contrast c and its working-independence Satterthwaite df, dense.
rse_glm_cr2a = function(Xw, r, B, cl, cvec) {
	psqrt_inv = function(M) {
		M = (M + t(M)) / 2
		E = eigen(M, symmetric = TRUE)
		keep = E$values > 1e-10 * max(1, max(E$values))
		E$vectors[, keep, drop = FALSE] %*% (t(E$vectors[, keep, drop = FALSE]) / sqrt(E$values[keep]))
	}
	n = nrow(Xw)
	meat = matrix(0, ncol(Xw), ncol(Xw))
	Bc = as.numeric(B %*% cvec)
	H = Xw %*% B %*% t(Xw)
	U = NULL
	for (g in unique(cl)) {
		i = which(cl == g)
		A = psqrt_inv(diag(length(i)) - H[i, i, drop = FALSE])
		s = t(Xw[i, , drop = FALSE]) %*% A %*% r[i]
		meat = meat + s %*% t(s)
		ug = numeric(n)
		ug[i] = A %*% (Xw[i, , drop = FALSE] %*% Bc)
		U = cbind(U, ug - as.numeric(H %*% ug))
	}
	K = crossprod(U)
	list(vcov = B %*% meat %*% B, df = sum(diag(K))^2 / sum(K^2))
}

# The (se, df) cells of a design: unit designs every HC type with the normal and HC2 with Bell-McCaffrey; cluster
# designs HC0-HC3 and every CR type.
rse_glm_cells = function(design) {
	cells = list(c("classical", "normal"))
	hc = if (identical(design, "unit")) c("HC0", "HC1", "HC2", "HC3", "HC4", "HC4m", "HC5") else c("HC0", "HC1", "HC2", "HC3")
	for (t in hc) cells = c(cells, list(c(t, "normal")))
	cells = c(cells, list(c("HC2", "bell_mccaffrey")))
	if (!identical(design, "unit")) {
		for (t in c("CR0a", "CR0b", "CR1", "CR3")) cells = c(cells, list(c(t, "clusters")))
		for (t in c("CR2a", "CR2b")) cells = c(cells, list(c(t, "bell_mccaffrey"), c(t, "clusters")))
	}
	do.call(rbind, lapply(cells, function(x) data.frame(se = x[1L], df = x[2L], stringsAsFactors = FALSE)))
}

# Cases: every class on every design, except the two constrained-binomial fits whose MLE is on the boundary of the
# parameter space on the pair design (some fitted p within 1e-6 of 0 or 1): the log-binomial class gives NA there by
# rule (TODO-179, checked separately), and the identity-binomial fit sits 1e-8 inside the bound where glm() does
# not, so the leverages near 1 are not comparable.
RSE_GLM_BOUNDARY_CASES = c("InferenceIncidLogBinomial__pair", "InferenceIncidBinomialIdentityRiskDiff__pair")
rse_glm_cases = function() {
	out = list()
	for (cl in names(RSE_GLM_CLASSES)) for (dk in c("unit", "cluster", "pair")) {
		if (paste(cl, dk, sep = "__") %in% RSE_GLM_BOUNDARY_CASES) next
		out[[paste(cl, dk, sep = "__")]] = list(class = cl, design = dk)
	}
	out
}

# One case's reference table: every cell's estimate, SE, df, statistic, two-sided p and 95% CI.
# `effect` overrides the class's reported effect: "md_log" is the g-computation mean difference of a log-link count fit
# (InferenceCountPoisson / InferenceCountQuasiPoisson under estimand = "marginal_mean_diff", v1.1.0-TODO-314).
rse_glm_reference_case = function(class_name, design, effect = NULL) {
	k = RSE_GLM_CLASSES[[class_name]]
	if (!is.null(effect)) k$effect = effect
	fit = rse_glm_reference_fit(class_name, design)
	d = rse_glm_data(design)
	cl = if (identical(design, "unit")) NULL else d$cl
	X = stats::model.matrix(fit)
	b = stats::coef(fit)
	n = nrow(X)
	mu = stats::fitted(fit)
	theta = fit$family$variance(mu)
	w = stats::weights(fit, "working")
	Xw = sqrt(w) * X
	r = sqrt(w) * stats::residuals(fit, "working")
	B = summary(fit)$cov.unscaled
	# the contrast: the treatment coefficient, or the G-computation gradient
	if (identical(k$effect, "coef")) {
		cvec = as.numeric(colnames(X) == "w")
		est = b[["w"]]
	} else if (identical(k$effect, "md_log")) {
		X1 = X; X1[, "w"] = 1; X0 = X; X0[, "w"] = 0
		m1 = exp(as.numeric(X1 %*% b)); m0 = exp(as.numeric(X0 %*% b))
		cvec = colMeans(X1 * m1) - colMeans(X0 * m0)
		est = mean(m1) - mean(m0)
	} else {
		X1 = X; X1[, "w"] = 1; X0 = X; X0[, "w"] = 0
		p1 = stats::plogis(as.numeric(X1 %*% b)); p0 = stats::plogis(as.numeric(X0 %*% b))
		g1 = colMeans(X1 * (p1 * (1 - p1))); g0 = colMeans(X0 * (p0 * (1 - p0)))
		r1 = mean(p1); r0 = mean(p0)
		cvec = if (identical(k$effect, "rr")) g1 / r1 - g0 / r0 else g1 - g0
		est = if (identical(k$effect, "rr")) r1 / r0 else r1 - r0
	}
	logscale = identical(k$effect, "rr")
	cells = rse_glm_cells(design)
	rows = list()
	for (i in seq_len(nrow(cells))) {
		se_t = cells$se[i]; df_t = cells$df[i]
		V = switch(se_t,
			# DECISION-v1.1.0-TODO-294k: the fractional-logit working fit's classical covariance carries its dispersion
			classical = if (k$effect %in% c("coef", "md", "md_log")) stats::vcov(fit) else B,
			CR0a = sandwich::vcovCL(fit, cluster = cl, type = "HC0", cadjust = FALSE),
			CR0b = sandwich::vcovCL(fit, cluster = cl, type = "HC0"),
			CR1 = sandwich::vcovCL(fit, cluster = cl, type = "HC1"),
			CR2b = as.matrix(clubSandwich::vcovCR(fit, cluster = cl, type = "CR2")),
			CR3 = as.matrix(clubSandwich::vcovCR(fit, cluster = cl, type = "CR3")),
			CR2a = rse_glm_cr2a(Xw, r, B, cl, cvec)$vcov,
			sandwich::vcovHC(fit, type = se_t))
		v = as.numeric(crossprod(cvec, V %*% cvec))
		dfv = switch(df_t, normal = Inf, clusters = length(unique(cl)) - 1,
			bell_mccaffrey = if (identical(se_t, "CR2a")) rse_glm_cr2a(Xw, r, B, cl, cvec)$df else if (identical(se_t, "CR2b")) {
				ct = clubSandwich::linear_contrast(fit, vcov = "CR2", cluster = cl, contrasts = matrix(cvec, nrow = 1L), test = "Satterthwaite")
				as.numeric(ct$df)
			} else {
				# HC2: the CR2 Bell-McCaffrey df with every unit its own cluster (CR2 = HC2 there)
				rse_glm_cr2a(Xw, r, B, seq_len(n), cvec)$df
			})
		q = if (is.finite(dfv)) stats::qt(0.975, dfv) else stats::qnorm(0.975)
		s = sqrt(v)
		if (logscale) {
			stat = log(est) / s
			ci = exp(log(est) + c(-1, 1) * q * s)
			se_out = est * s
		} else {
			stat = est / s
			ci = est + c(-1, 1) * q * s
			se_out = s
		}
		pval = if (is.finite(dfv)) 2 * stats::pt(-abs(stat), dfv) else 2 * stats::pnorm(-abs(stat))
		rows[[i]] = data.frame(class = class_name, design = design, case = paste(class_name, design, sep = "__"), se_type = se_t, df_type = df_t,
			estimate = est, se = se_out, df = dfv, statistic = stat, pval = pval, ci_lo = ci[1L], ci_hi = ci[2L], stringsAsFactors = FALSE)
	}
	do.call(rbind, rows)
}

rse_glm_reference_table = function() {
	cases = rse_glm_cases()
	out = do.call(rbind, lapply(cases, function(cs) rse_glm_reference_case(cs$class, cs$design)))
	rownames(out) = NULL
	out
}
