# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) plan TODO-12, test 8's tier-4 quantile row, goldens leg:
# the designs, analysis data and references of test-robust-se-df-goldens-quantile.R and of its generator
# R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_quantile.R (fixture
# fixtures/robust_se_df_goldens_quantile.R). The designs are those of the live test
# test-quantile-regr-cluster-robust-se-parente-santos-silva.R (same seeds).
#
# Reference, independent of EDI's numbers: the design matrix is rebuilt in R from the analysis data (non-KK classes:
# [1, w, covariates] on the design's subjects; KK OneLik classes: one row [0, 1, x_T - x_C] per KK pair with the
# response difference, one row [1, w, x] per reservoir subject), the coefficients are quantreg::rq() on those rows
# (the class's solver: "br" for the continuous, "fn" for the proportion non-KK class; "br" for both KK classes), the
# proportion responses on the logit scale, and the SE is Parente & Santos Silva's (2016) cluster sandwich coded in R
# at quantreg's coefficients (Gaussian or uniform kernel, Hall-Sheather or Bofinger bandwidth); clusters = the
# design's clusters, the KK pairs (reservoir subjects as singletons) or, for the stacked rows, each row.

rsgq_cluster_design = function(rt = "continuous", G = 24L, seed = 2941201L) {
	set.seed(seed)
	sizes = rep(c(2L, 3L, 4L, 5L), length.out = G)
	cl = rep(seq_len(G), sizes)
	n = length(cl)
	wc = rep(c(1, 0), length.out = G)
	w = wc[cl]
	x = stats::rnorm(n)
	u = rep(stats::rnorm(G, sd = 0.7), sizes)
	eta = 0.5 * w + 0.4 * x + u + stats::rt(n, 4) * (1 + 0.3 * abs(x))
	y = if (identical(rt, "proportion")) stats::plogis(0.6 * eta) else eta
	des = DesignFixedCluster$new(n = n, response_type = rt, cluster_col = "cl", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x, cl = factor(cl)))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	list(des = des, cl = cl)
}

rsgq_kk_design = function(rt = "continuous", n = 70L, seed = 2941202L) {
	set.seed(seed)
	X = data.frame(x1 = stats::rnorm(n), x2 = stats::rnorm(n))
	des = DesignSeqOneByOneKK21$new(n = n, response_type = rt, verbose = FALSE)
	for (i in seq_len(n)) {
		w = des$add_one_subject_to_experiment_and_assign(X[i, ])
		eta = 0.5 * w + 0.4 * X$x1[i] + stats::rt(1, 4)
		des$add_one_subject_response(i, if (identical(rt, "proportion")) stats::plogis(0.6 * eta) else eta)
	}
	des
}

# the design's KK match vector (0 = reservoir)
rsgq_match = function(des) { m = as.integer(des$.__enclos_env__$private$m); m[is.na(m)] = 0L; m }

# KK pairs with reservoir subjects as singletons
rsgq_kk_pair_ids = function(des) {
	m = rsgq_match(des)
	r = which(m == 0L)
	if (length(r)) m[r] = max(c(0L, m)) + seq_along(r)
	m
}

# The cases: class x design.
RSGQ_CASES = list(
	ContinQR__cluster = list(class = "InferenceContinQuantileRegr", rt = "continuous", design = "cluster", method = "br"),
	PropQR__cluster = list(class = "InferencePropQuantileRegr", rt = "proportion", design = "cluster", method = "fn"),
	ContinQR__kk = list(class = "InferenceContinQuantileRegr", rt = "continuous", design = "kk", method = "br"),
	PropQR__kk = list(class = "InferencePropQuantileRegr", rt = "proportion", design = "kk", method = "fn"),
	ContinKKQR__kk = list(class = "InferenceContinKKQuantileRegrOneLik", rt = "continuous", design = "kk_stacked", method = "br"),
	PropKKQR__kk = list(class = "InferencePropKKQuantileRegrOneLik", rt = "proportion", design = "kk_stacked", method = "br")
)

rsgq_design = function(case) {
	k = RSGQ_CASES[[case]]
	if (identical(k$design, "cluster")) rsgq_cluster_design(k$rt)$des else rsgq_kk_design(k$rt)
}

rsgq_build = function(case) {
	suppressWarnings(suppressMessages(get(RSGQ_CASES[[case]]$class, envir = asNamespace("EDI"))$new(rsgq_design(case), verbose = FALSE)))
}

# The analysis data of a case, read from the design (no fit): response, treatment, covariates, cluster id (the design's
# clusters) or KK match id (0 = reservoir).
rsgq_frame = function(case) {
	k = RSGQ_CASES[[case]]
	if (identical(k$design, "cluster")) {
		d = rsgq_cluster_design(k$rt)
		p = d$des$.__enclos_env__$private
		data.frame(y = as.numeric(p$y), w = as.numeric(p$w), x = as.numeric(p$Xraw$x), cl = d$cl)
	} else {
		des = rsgq_kk_design(k$rt)
		p = des$.__enclos_env__$private
		data.frame(y = as.numeric(p$y), w = as.numeric(p$w), x1 = as.numeric(p$Xraw$x1), x2 = as.numeric(p$Xraw$x2), m = rsgq_match(des))
	}
}

rsgq_logit = function(p) { p = pmax(.Machine$double.eps, pmin(1 - .Machine$double.eps, p)); log(p / (1 - p)) }

# The rows the class's quantile fit runs on, rebuilt in R: X, y, the cluster id of each row and the treatment column.
rsgq_rows = function(case, d) {
	k = RSGQ_CASES[[case]]
	y = if (identical(k$rt, "proportion")) rsgq_logit(d$y) else d$y
	if (identical(k$design, "cluster")) return(list(X = cbind(1, d$w, d$x), y = y, cl = d$cl, j = 2L))
	Xc = cbind(d$x1, d$x2)
	if (identical(k$design, "kk")) {
		m = d$m; r = which(m == 0L)
		if (length(r)) m[r] = max(c(0L, m)) + seq_along(r)
		return(list(X = cbind(1, d$w, Xc), y = y, cl = m, j = 2L))
	}
	# stacked: one difference row per KK pair (treated minus control, pairs in match-id order), then the reservoir
	ids = sort(unique(d$m[d$m > 0L]))
	iT = vapply(ids, function(g) which(d$m == g & d$w == 1), 1L)
	iC = vapply(ids, function(g) which(d$m == g & d$w == 0), 1L)
	res = which(d$m == 0L)
	X = rbind(cbind(0, 1, Xc[iT, , drop = FALSE] - Xc[iC, , drop = FALSE]), cbind(1, d$w[res], Xc[res, , drop = FALSE]))
	list(X = unname(X), y = c(y[iT] - y[iC], y[res]), cl = seq_len(nrow(X)), j = 2L)
}

# Parente & Santos Silva (2016), coded from the paper and quantreg::summary.rq / bandwidth.rq: residuals u at beta;
# bandwidth h = bandwidth.rq(tau, n, hs), halved until (tau - h, tau + h) is in (0, 1); scale c = (qnorm(tau + h) -
# qnorm(tau - h)) min(sd(u), IQR(u) / 1.34); f_i = dnorm(u_i / c) / c (Gaussian) or 1{|u_i| <= c} / (2c) (uniform);
# A = sum f_i x_i x_i' / n; S_g = sum_{i in g} x_i (tau - 1{u_i < 0}) (|u_i| <= sqrt(eps) counts as not negative);
# B = sum_g S_g S_g' / n; V = A^-1 B A^-1 / n (CR0a).
rsgq_ref_cr0 = function(X, y, beta, tau, cl, kernel, bandwidth) {
	n = nrow(X)
	u = c(y - X %*% beta)
	h = quantreg::bandwidth.rq(tau, n, hs = identical(bandwidth, "hall_sheather"))
	while ((tau - h < 0) || (tau + h > 1)) h = h / 2
	cc = (stats::qnorm(tau + h) - stats::qnorm(tau - h)) * min(stats::sd(u), (stats::quantile(u, 0.75) - stats::quantile(u, 0.25)) / 1.34)
	f = if (identical(kernel, "gaussian")) stats::dnorm(u / cc) / cc else (abs(u) <= cc) / (2 * cc)
	A = crossprod(X, f * X) / n
	psi = tau - as.numeric(u < 0 & abs(u) > sqrt(.Machine$double.eps))
	S = rowsum(X * psi, cl)
	Ai = solve(A)
	unname(Ai %*% (crossprod(S) / n) %*% Ai / n)
}

rsgq_reference_table = function() {
	tau = 0.5
	data = list(); cells = list()
	for (case in names(RSGQ_CASES)) {
		k = RSGQ_CASES[[case]]
		d = rsgq_frame(case)
		data[[case]] = d
		r = rsgq_rows(case, d)
		beta = as.numeric(stats::coef(suppressWarnings(quantreg::rq.fit(r$X, r$y, tau = tau, method = k$method))))
		G = length(unique(r$cl)); n = nrow(r$X); kp = ncol(r$X)
		for (kern in c("gaussian", "uniform")) for (bw in c("hall_sheather", "bofinger")) {
			v0 = rsgq_ref_cr0(r$X, r$y, beta, tau, r$cl, kern, bw)[r$j, r$j]
			fac = c(CR0a = 1, CR0b = G / (G - 1), CR1 = G / (G - 1) * (n - 1) / (n - kp))
			for (t in names(fac)) cells[[length(cells) + 1L]] = rseg_cell(case, k$class, k$design, t, "clusters", beta[r$j],
				sqrt(v0 * fac[[t]]), G - 1, tol_est = 1e-8, tol_se = 1e-8,
				reference = paste0("quantreg::rq(method = \"", k$method, "\") + Parente & Santos Silva coded in R"),
				quantile_kernel = kern, quantile_bandwidth = bw)
		}
	}
	cells = do.call(rbind, cells)
	rownames(cells) = NULL
	list(data = data, cells = cells)
}
