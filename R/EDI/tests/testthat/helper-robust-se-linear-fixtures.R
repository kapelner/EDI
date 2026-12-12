# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) TODO-2 / TODO-3: fixture designs for
# the tier-1 (linear-model) edi_wald(se = , df = ) tests and the golden generator
# R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_linear.R, which sources this file.
# Every design is rebuilt deterministically from a fixed seed, so the stored goldens and the live
# reference fits see the same data.
#
#   rse_lin_unit_data():    n = 40, p = 3 (intercept, w, x), heteroskedastic y, one high-leverage x
#                           (HC4 / HC4m / HC5 differ from HC3); also a binary response for the LPM.
#   rse_lin_cluster_data(): G = 8 clusters of unequal sizes (2..8), cluster-level treatment, a unit-level
#                           x and a cluster-level z (the singular I - H_gg case needs a cluster dummy;
#                           a pair-level covariate keeps I - H_gg regular, plan "Cluster designs").
#   rse_lin_pair_data():    16 pairs (KK-style clusters of 2) with a pair-level covariate.

rse_lin_unit_data = function() {
	set.seed(294002L)
	n = 40L
	x = round(stats::rnorm(n), 6)
	x[7L] = 6.5
	w = rep(c(1, 0, 0, 1, 0), length.out = n)
	y = round(1 + 0.6 * w + 0.5 * x + stats::rnorm(n, sd = ifelse(w == 1, 2.2, 0.7) * (1 + 0.3 * abs(x))), 6)
	yb = as.integer(stats::runif(n) < stats::plogis(-0.3 + 0.8 * w + 0.4 * x))
	data.frame(y = y, yb = yb, w = w, x = x)
}

rse_lin_cluster_data = function() {
	set.seed(294003L)
	sizes = c(2L, 3L, 4L, 5L, 6L, 7L, 8L, 5L)
	G = length(sizes)
	cl = rep(seq_len(G), sizes)
	n = length(cl)
	w = rep(c(1, 0, 1, 0, 0, 1, 0, 0), sizes)
	z = round(rep(stats::rnorm(G), sizes), 6)
	x = round(stats::rnorm(n), 6)
	u = rep(stats::rnorm(G, sd = 0.8), sizes)
	y = round(1 + 0.5 * w + 0.4 * x + 0.3 * z + u + stats::rnorm(n, sd = 0.6 + 0.6 * w), 6)
	yb = as.integer(stats::runif(n) < stats::plogis(-0.2 + 0.7 * w + 0.5 * x + 0.5 * u))
	data.frame(y = y, yb = yb, w = w, x = x, z = z, cl = cl)
}

rse_lin_pair_data = function() {
	set.seed(294004L)
	G = 16L
	cl = rep(seq_len(G), each = 2L)
	w = rep(c(1, 0), times = G)
	zp = round(rep(stats::rnorm(G), each = 2L), 6)
	u = rep(stats::rnorm(G, sd = 0.7), each = 2L)
	y = round(0.8 + 0.5 * w + 0.6 * zp + u + stats::rnorm(2L * G, sd = 0.5 + 0.5 * w), 6)
	data.frame(y = y, w = w, zp = zp, cl = cl)
}

# A unit-level design on rse_lin_unit_data() (covariate x), response "y" or "yb".
rse_lin_unit_design = function(response = c("continuous", "incidence")) {
	response = match.arg(response)
	d = rse_lin_unit_data()
	des = DesignFixedTestFixture$new(n = nrow(d), response_type = response, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = d$x))
	des$overwrite_all_subject_assignments(d$w)
	des$add_all_subject_responses(if (identical(response, "continuous")) d$y else d$yb)
	des
}

# A cluster-randomized design on rse_lin_cluster_data() (covariates x, z; cluster column cl).
rse_lin_cluster_design = function(response = c("continuous", "incidence")) {
	response = match.arg(response)
	d = rse_lin_cluster_data()
	des = DesignFixedCluster$new(n = nrow(d), response_type = response, cluster_col = "cl", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = d$x, z = d$z, cl = factor(d$cl)))
	des$overwrite_all_subject_assignments(d$w)
	des$add_all_subject_responses(if (identical(response, "continuous")) d$y else d$yb)
	des
}

# A pair-clustered design on rse_lin_pair_data() (covariate zp, constant within each pair).
rse_lin_pair_design = function() {
	d = rse_lin_pair_data()
	des = DesignFixedCluster$new(n = nrow(d), response_type = "continuous", cluster_col = "cl", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(zp = d$zp, cl = factor(d$cl)))
	des$overwrite_all_subject_assignments(d$w)
	des$add_all_subject_responses(d$y)
	des
}

# The tier-1 classes and the response each runs on.
RSE_LIN_CLASSES = c(InferenceContinOLS = "continuous", InferenceContinLin = "continuous",
	InferenceIncidRiskDiff = "incidence", InferenceAllSimpleAverageDiff = "continuous",
	InferenceAllSimpleMeanDiffPooledVar = "continuous")

rse_lin_new = function(class_name, des) {
	suppressWarnings(suppressMessages(get(class_name, envir = asNamespace("EDI"))$new(des, verbose = FALSE)))
}

# A pair design whose model carries the pair dummies (covariate pf = factor(pair)): every block I - H_gg is
# singular, so CR2 / CR3 use the Moore-Penrose inverse (square) root (plan "Cluster designs").
rse_lin_pair_fe_design = function() {
	d = rse_lin_pair_data()
	des = DesignFixedCluster$new(n = nrow(d), response_type = "continuous", cluster_col = "cl", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(pf = factor(d$cl), cl = factor(d$cl)))
	des$overwrite_all_subject_assignments(d$w)
	des$add_all_subject_responses(d$y)
	des
}

# ---- test 8 references (tier 1) -------------------------------------------------------------------------
# The equivalent lm() of each (class, design) and the reference value of every (se, df) cell, from
# summary(lm()), sandwich::vcovHC / vcovCL, clubSandwich::vcovCR / coef_test and dfadjust::dfadjustSE
# (plan test 8 table, tier-1 rows). CR3 on the pair-dummy design is the hand-coded pseudo-inverse form
# (clubSandwich's CR3 calls solve() and errors on a singular block).

rse_lin_cases = function() {
	unit = rse_lin_unit_data(); clus = rse_lin_cluster_data(); pair = rse_lin_pair_data()
	ctr = function(v) v - mean(v)
	list(
		OLS_unit = list(class = "InferenceContinOLS", design = "unit", data = unit, formula = y ~ w + x),
		Lin_unit = list(class = "InferenceContinLin", design = "unit", data = transform(unit, xc = ctr(x)), formula = y ~ w + xc + w:xc),
		RiskDiff_unit = list(class = "InferenceIncidRiskDiff", design = "unit", data = unit, formula = yb ~ w + x),
		AverageDiff_unit = list(class = "InferenceAllSimpleAverageDiff", design = "unit", data = unit, formula = y ~ w),
		PooledVar_unit = list(class = "InferenceAllSimpleMeanDiffPooledVar", design = "unit", data = unit, formula = y ~ w),
		OLS_cluster = list(class = "InferenceContinOLS", design = "cluster", data = clus, formula = y ~ w + x + z),
		Lin_cluster = list(class = "InferenceContinLin", design = "cluster", data = transform(clus, xc = ctr(x), zc = ctr(z)),
			formula = y ~ w + xc + zc + w:xc + w:zc),
		RiskDiff_cluster = list(class = "InferenceIncidRiskDiff", design = "cluster", data = clus, formula = yb ~ w + x + z),
		AverageDiff_cluster = list(class = "InferenceAllSimpleAverageDiff", design = "cluster", data = clus, formula = y ~ w),
		PooledVar_cluster = list(class = "InferenceAllSimpleMeanDiffPooledVar", design = "cluster", data = clus, formula = y ~ w),
		OLS_pair = list(class = "InferenceContinOLS", design = "pair", data = pair, formula = y ~ w + zp),
		Lin_pair = list(class = "InferenceContinLin", design = "pair", data = transform(pair, zpc = ctr(zp)), formula = y ~ w + zpc + w:zpc),
		AverageDiff_pair = list(class = "InferenceAllSimpleAverageDiff", design = "pair", data = pair, formula = y ~ w),
		OLS_pairfe = list(class = "InferenceContinOLS", design = "pairfe", data = pair, formula = y ~ w + factor(cl))
	)
}

rse_lin_design_for = function(case) {
	rt = RSE_LIN_CLASSES[[case$class]]
	switch(case$design, unit = rse_lin_unit_design(rt), cluster = rse_lin_cluster_design(rt),
		pair = rse_lin_pair_design(), pairfe = rse_lin_pair_fe_design())
}

# The (se, df) cells of a design: unit designs get every HC type, cluster designs HC0-HC3 and every CR type.
rse_lin_cells = function(design) {
	cells = list(c("classical", "residual"))
	hc = if (identical(design, "unit")) c("HC0", "HC1", "HC2", "HC3", "HC4", "HC4m", "HC5") else c("HC0", "HC1", "HC2", "HC3")
	for (t in hc) cells = c(cells, list(c(t, "residual"), c(t, "normal")))
	cells = c(cells, list(c("HC2", "bell_mccaffrey"), c("HC2", "imbens_kolesar")))
	if (!identical(design, "unit")) {
		for (t in c("CR0a", "CR0b", "CR1", "CR3")) cells = c(cells, list(c(t, "clusters")))
		for (t in c("CR2a", "CR2b")) cells = c(cells, list(c(t, "bell_mccaffrey"), c(t, "imbens_kolesar"), c(t, "clusters")))
	}
	if (identical(design, "pairfe")) cells = Filter(function(x) x[1L] %in% c("classical", "CR0a", "CR0b", "CR1", "CR2a", "CR2b", "CR3"), cells)
	do.call(rbind, lapply(cells, function(x) data.frame(se = x[1L], df = x[2L], stringsAsFactors = FALSE)))
}

# CR3 with the Moore-Penrose inverse of each I - H_gg (eigenvalues <= 1e-10 * max(1, max) dropped).
rse_lin_cr3_pinv = function(m, cl) {
	X = stats::model.matrix(m); X = X[, !is.na(stats::coef(m)), drop = FALSE]
	e = stats::residuals(m); B = solve(crossprod(X))
	meat = matrix(0, ncol(X), ncol(X))
	for (g in unique(cl)) {
		i = which(cl == g)
		M = diag(length(i)) - X[i, , drop = FALSE] %*% B %*% t(X[i, , drop = FALSE])
		ev = eigen((M + t(M)) / 2, symmetric = TRUE)
		keep = ev$values > 1e-10 * max(1, max(ev$values))
		A = ev$vectors[, keep, drop = FALSE] %*% diag(1 / ev$values[keep], sum(keep)) %*% t(ev$vectors[, keep, drop = FALSE])
		u = t(X[i, , drop = FALSE]) %*% (A %*% e[i])
		meat = meat + u %*% t(u)
	}
	V = B %*% meat %*% B
	dimnames(V) = list(colnames(X), colnames(X))
	V
}

# The reference SE and df of one cell on the lm `m` (cluster ids `cl`, NULL on unit designs).
rse_lin_reference_se_df = function(m, cl, se, df) {
	n = stats::nobs(m); p = sum(!is.na(stats::coef(m))); G = if (is.null(cl)) NA else length(unique(cl))
	V = switch(se,
		classical = stats::vcov(m),
		HC0 = , HC1 = , HC2 = , HC3 = , HC4 = , HC4m = , HC5 = sandwich::vcovHC(m, type = se),
		CR0a = sandwich::vcovCL(m, cluster = cl, type = "HC0", cadjust = FALSE),
		CR0b = sandwich::vcovCL(m, cluster = cl, type = "HC0"),
		CR1 = sandwich::vcovCL(m, cluster = cl, type = "HC1"),
		CR2a = , CR2b = as.matrix(clubSandwich::vcovCR(m, cluster = cl, type = "CR2")),
		CR3 = tryCatch(as.matrix(clubSandwich::vcovCR(m, cluster = cl, type = "CR3")), error = function(e) rse_lin_cr3_pinv(m, cl)))
	# an HC type treats each unit as its own cluster (dfadjust without clustervar)
	cl_dfadj = if (is.null(cl) || !startsWith(se, "CR")) NULL else factor(cl)
	j = match("w", names(stats::coef(m))[!is.na(stats::coef(m))])
	ell = as.numeric(seq_len(p) == j)
	dfv = switch(df,
		residual = n - p, normal = Inf, clusters = G - 1,
		bell_mccaffrey = if (identical(se, "HC2")) {
			dfadjust::dfadjustSE(m, IK = FALSE, ell = ell)$coefficients[1L, "df"]
		} else {
			clubSandwich::coef_test(m, vcov = "CR2", cluster = cl, test = "Satterthwaite")$df_Satt[j]
		},
		imbens_kolesar = dfadjust::dfadjustSE(m, clustervar = cl_dfadj, IK = TRUE, ell = ell)$coefficients[1L, "df"])
	list(se = sqrt(V["w", "w"]), df = as.numeric(dfv), estimate = unname(stats::coef(m)[["w"]]))
}

# Every reference cell as a data frame: case, class, design, se, df rule, and the reference estimate, SE,
# df, t / z statistic, two-sided p-value and 95% CI.
rse_lin_reference_table = function() {
	rows = list()
	for (nm in names(rse_lin_cases())) {
		cs = rse_lin_cases()[[nm]]
		m = stats::lm(cs$formula, data = cs$data)
		cl = if (identical(cs$design, "unit")) NULL else cs$data$cl
		cells = rse_lin_cells(cs$design)
		for (i in seq_len(nrow(cells))) {
			r = rse_lin_reference_se_df(m, cl, cells$se[i], cells$df[i])
			tstat = r$estimate / r$se
			q = if (is.finite(r$df)) stats::qt(0.975, r$df) else stats::qnorm(0.975)
			p = if (is.finite(r$df)) 2 * stats::pt(-abs(tstat), r$df) else 2 * stats::pnorm(-abs(tstat))
			rows[[length(rows) + 1L]] = data.frame(case = nm, class = cs$class, design = cs$design, se_type = cells$se[i],
				df_type = cells$df[i], estimate = r$estimate, se = r$se, df = r$df, statistic = tstat, pval = p,
				ci_lo = r$estimate - q * r$se, ci_hi = r$estimate + q * r$se, stringsAsFactors = FALSE)
		}
	}
	do.call(rbind, rows)
}
