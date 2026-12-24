# v1.0.7-TODO-288: why is the default Wald of the quantile classes so conservative on matched pairs? One replicate gives
# the estimate and a list of standard errors that differ in one ingredient each: the conditional-density estimate in
# the bread (kernel x bandwidth, Hendricks-Koenker difference quotient, a common sparsity, or the true density), the meat (pair-clustered
# or tau (1 - tau) X'X), and the reference distribution. Data are the calibration study's (continuous, p = 5, N(0, 1)
# errors). The effect is a pure shift, so the power row is the same replicate's estimate moved by the effect.
# Building a design is slow, so <designs> covariate sets are matched once by EDI and each is re-randomized (within its
# pairs, and over its unmatched subjects) with new errors <per> times. The fits are the classes' own: rq(y ~ w + X), and for the KK class
# the stacked rq on pair differences and unmatched subjects; `check` compares both classes with them once per design.
# <response> = "proportion" fits qlogis(y) of the study's beta responses (no true density or power there).
# Usage: Rscript probe_quantile_cluster_se_density.R <design class> <n> <designs> <per> <out.csv> [<response>]
suppressMessages(library(EDI))
args = commandArgs(TRUE)
here = dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L]))
source(file.path(here, "calibration_fast_tier_common.R")); source(file.path(here, "calibration_study_common.R"))
design_class = args[1]; n = as.integer(args[2]); n_designs = as.integer(args[3]); per = as.integer(args[4]); out = args[5]
tau = 0.5
response = if (length(args) > 5L) args[6] else "continuous"
prop = identical(response, "proportion")
classes = lapply(paste0(if (prop) "InferenceProp" else "InferenceContin", c("QuantileRegr", "KKQuantileRegrOneLik")), get)
sandwich_ses = function(X, y, j, cl, f_true) {
	N = nrow(X); p = ncol(X)
	fit = function(t) quantreg::rq.fit.br(X, y, tau = t)$coefficients
	b = fit(tau)
	r = drop(y - X %*% b)
	S = rowsum(X * ifelse(r < 0 & abs(r) > sqrt(.Machine$double.eps), tau - 1, tau), cl)
	G = nrow(S)
	meat = G / (G - 1) * (N - 1) / (N - p) * crossprod(S)
	iid = tau * (1 - tau) * crossprod(X)
	se_of = function(f, M) {
		B = tryCatch(solve(crossprod(X, f * X)), error = function(e) NULL)
		if (is.null(B)) NA_real_ else sqrt((B %*% M %*% B)[j, j])
	}
	h_tau = function(hs) quantreg::bandwidth.rq(tau, N, hs = hs)
	spread = min(sd(r), IQR(r) / 1.34)
	bw = function(hs) { h = h_tau(hs); (qnorm(tau + h) - qnorm(tau - h)) * spread }
	gau = function(h) dnorm(r / h) / h
	uni = function(h) (abs(r) <= h) / (2 * h)
	h = h_tau(TRUE)
	f_nid = pmax(0, 2 * h / (drop(X %*% (fit(tau + h) - fit(tau - h))) - .Machine$double.eps^(2 / 3)))
	# one density for every row, 1 / (Koenker-Bassett sparsity), the estimate behind quantreg's se = "iid"
	zero = sum(abs(r) < sqrt(.Machine$double.eps))
	k = seq(zero + 1, max(p + 1, ceiling(N * h_tau(TRUE))) + zero + 1)
	f_kb = rep(1 / quantreg::rq.fit.br(cbind(1, k / (N - p)), sort(r[order(abs(r))][k]), tau = 0.5)$coefficients[2L], N)
	f_true = rep_len(f_true, N)
	c(est = b[[j]], N = N, G = G, p = p, bandwidth = bw(TRUE),
		gauss_hs = se_of(gau(bw(TRUE)), meat), unif_hs = se_of(uni(bw(TRUE)), meat),
		gauss_bof = se_of(gau(bw(FALSE)), meat), unif_bof = se_of(uni(bw(FALSE)), meat),
		gauss_hs_matched = se_of(gau(bw(TRUE) / sqrt(3)), meat), # Gaussian with the uniform kernel's standard deviation
		nid_cr1 = se_of(f_nid, meat), sparsity_cr1 = se_of(f_kb, meat), nid_iid = se_of(f_nid, iid), # nid_iid is quantreg's "nid", the class SE
		true_cr1 = se_of(f_true, meat), gauss_hs_iid = se_of(gau(bw(TRUE)), iid), true_iid = se_of(f_true, iid))
}
kk_stack = function(y, w, m, Z) {
	pairs = split(which(m > 0), m[m > 0]); res = which(m == 0)
	tr = vapply(pairs, function(i) i[w[i] == 1], 1L); co = vapply(pairs, function(i) i[w[i] == 0], 1L)
	both = length(res) > 0 && length(unique(w[res])) == 2L
	if (!both) return(list(X = cbind(1, Z[tr, , drop = FALSE] - Z[co, , drop = FALSE]), y = y[tr] - y[co], j = 1L, f = dnorm(0) / sqrt(2)))
	list(X = rbind(cbind(0, 1, Z[tr, , drop = FALSE] - Z[co, , drop = FALSE]), cbind(1, w[res], Z[res, , drop = FALSE])),
		y = c(y[tr] - y[co], y[res]), j = 2L, f = dnorm(0) / rep(c(sqrt(2), 1), c(length(tr), length(res))))
}
full_rank = function(s) { # pairs matched exactly on a factor leave a zero difference column; the class drops it too
	q = qr(s$X[, order(seq_len(ncol(s$X)) != s$j), drop = FALSE])
	keep = sort(order(seq_len(ncol(s$X)) != s$j)[q$pivot[seq_len(q$rank)]])
	s$X = s$X[, keep, drop = FALSE]; s$j = match(s$j, keep); s
}
rows = list(); worst = 0
for (d in seq_len(n_designs)) {
	set.seed(288000L + d)
	X = cal_study_gen_X(n)
	des = suppressWarnings(suppressMessages(cal_study_run_design(design_class, response, X, cal_study_potential_outcomes(response, X, 0))))
	priv = des$.__enclos_env__$private
	matched = grepl("KK|Match", design_class)
	inf = classes[[1L]]$new(des, model_formula = ~., verbose = FALSE)
	m = if (matched) { v = as.integer(priv$m); stopifnot(length(v) == n); ifelse(is.na(v), 0L, v) } else rep(0L, n)
	Z = model.matrix(~., X)[, -1L, drop = FALSE]
	eta = cal_study_base_eta(X)
	w0 = as.numeric(des$get_w())
	for (b in 0:per) {
		w = if (b == 0L) w0 else ave(w0, m, FUN = function(v) v[sample.int(length(v))])
		y = if (b == 0L) as.numeric(des$get_y()) else as.numeric(cal_gen_y(response, X, w, 0, base_eta = eta)$ys)
		if (prop) y = qlogis(y)
		cl = ifelse(m > 0, m, max(m) + seq_len(n))
		plain = sandwich_ses(cbind(1, w, Z), y, 2L, cl, dnorm(0))
		kk = if (matched) { s = full_rank(kk_stack(y, w, m, Z)); sandwich_ses(s$X, s$y, s$j, seq_along(s$y), s$f) }
		if (b == 0L) { # the classes themselves
			chk = function(i, v) max(abs(c(as.numeric(i$compute_estimate()) - v[["est"]],
				if (matched) as.numeric(i$compute_se(procedure = edi_wald(se = "CR1"))) - v[["gauss_hs"]])))
			worst = max(worst, chk(inf, plain), if (matched) chk(classes[[2L]]$new(des, model_formula = ~., verbose = FALSE), kk))
			next
		}
		rows[[length(rows) + 1L]] = data.frame(design = design_class, n = n, class = "plain", d = d, pairs = max(m), t(plain))
		if (matched) rows[[length(rows) + 1L]] = data.frame(design = design_class, n = n, class = "KK", d = d, pairs = max(m), t(kk))
	}
	if (d %% 5L == 0L || d == n_designs) { utils::write.csv(do.call(rbind, rows), out, row.names = FALSE); cat("design", d, "largest difference from the classes", worst, "\n") }
}
