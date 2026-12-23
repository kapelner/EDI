# v1.1.0-TODO-342: the Gehan rank-regression kernel fast_gehan_aft_regression_cpp()
# (src/survival_gehan_aft.h) visits each unordered pair of subjects once, takes saturated normal terms
# (|z| > 8.5) at their limits, and reuses the accepted line-search evaluation. None of that may change a result.
#
# 1. Golden: coefficients, iteration counts and sandwich variances of the previous kernel, which summed over
#    ordered pairs with every term computed (frozen from that kernel, doubles written with 17 digits).
# 2. The objective, score, information and cluster scores at the returned coefficients equal the defining sums
#    over ordered pairs, written out here in R.
# 3. Results are bit-identical at any thread count, influence rows included (a pair adds to both its rows).

pair_pass_kernel = function() get0("fast_gehan_aft_regression_cpp", envir = asNamespace("EDI"))

# Matched pairs (35% of n) plus a reservoir; `kind` picks the data or argument variant.
pair_pass_case = function(n, cov, kind){
	set.seed(20261223, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
	m = floor(0.35 * n)
	id = c(rep(seq_len(m), each = 2L), m + seq_len(n - 2L * m))
	w = rbinom(n, 1L, 0.5)
	w[2L * seq_len(m)] = 1 - w[2L * seq_len(m) - 1L]
	X = cbind(treatment = as.numeric(w))
	if (cov) X = cbind(X, x1 = rnorm(n), x2 = as.numeric(rbinom(n, 1L, 0.4)))
	noise = if (kind == "near_separated") 0.01 else 1
	shift = if (kind == "near_separated") 5 else 0.5
	t = exp(shift * w + (if (cov) 0.4 * X[, 2L] - 0.3 * X[, 3L] else 0) + noise * rnorm(n))
	cens = runif(n) < (if (kind == "heavy_censoring") 0.8 else 0.3)
	t = ifelse(cens, t * runif(n, 0.2, 1), t)
	if (kind == "ties") t = ceiling(t * 3) / 3
	wts = if (kind == "zero_weights") rep(c(0, 1.5, 0.5, 1), length.out = n) else NULL
	args = list(X = X, y = as.numeric(t), dead = as.numeric(!cens), cluster = id, weights = wts)
	if (kind == "fixed") args = c(args, list(fixed_idx = 1L, fixed_values = 0.3))
	args
}

pair_pass_golden = list(
	list(n = 50L, cov = FALSE, kind = "plain", num_iter = 4L,
		b = c(-0.032206764827214324),
		var = c(0.16059860441296525)),
	list(n = 200L, cov = FALSE, kind = "plain", num_iter = 4L,
		b = c(0.56611590429366754),
		var = c(0.021767709245726491)),
	list(n = 50L, cov = TRUE, kind = "plain", num_iter = 4L,
		b = c(0.090605395985658005, 0.32150764249672925, -0.73452658430401208),
		var = c(0.054307126349316434, 0.0030038981595656485, 0.051623915168995033)),
	list(n = 200L, cov = TRUE, kind = "plain", num_iter = 4L,
		b = c(0.50364746166563323, 0.48979664024334485, -0.16107211324189216),
		var = c(0.028982126172118653, 0.0067368764478865275, 0.031949465829174621)),
	list(n = 200L, cov = TRUE, kind = "ties", num_iter = 4L,
		b = c(0.40790865475594767, 0.44075860877427897, -0.13513006448021961),
		var = c(0.020901645934867194, 0.0057290712568489454, 0.022377254864641666)),
	list(n = 200L, cov = TRUE, kind = "heavy_censoring", num_iter = 4L,
		b = c(0.57468649905258018, 0.55435354266264136, 0.31945050876606085),
		var = c(0.057517560738852773, 0.014472402292751405, 0.066308490219474797)),
	list(n = 200L, cov = TRUE, kind = "zero_weights", num_iter = 4L,
		b = c(0.51908945232973247, 0.61166848441232125, -0.14127537015055075),
		var = c(0.050501415691106846, 0.011139613473771726, 0.047094220684141423)),
	list(n = 200L, cov = TRUE, kind = "fixed", num_iter = 4L,
		b = c(0.29999999999999999, 0.49328739904671787, -0.15521549390942274),
		var = NULL),
	list(n = 50L, cov = FALSE, kind = "near_separated", num_iter = 4L,
		b = c(4.9912652195960954),
		var = c(8.8768446237162023e-05)),
	list(n = 200L, cov = TRUE, kind = "near_separated", num_iter = 4L,
		b = c(4.9964732225491195, 0.39895551116611072, -0.29932822548198845),
		var = c(9.9898040513163287e-06, 5.8861405387546739e-06, 1.1487413500711568e-05)),
	list(n = 1000L, cov = TRUE, kind = "plain", num_iter = 3L,
		b = c(0.50812590970284344, 0.39316538845558358, -0.41711156083120593),
		var = c(0.005767054866283621, 0.001415027648763731, 0.0059106691163200841))
)

# Objective, score, information and per-subject influence as sums over ordered pairs (i, j != i).
ordered_pair_sums = function(args, b){
	X = args$X; n = nrow(X); d = args$dead
	W = if (is.null(args$weights)) rep(1, n) else args$weights
	e = log(args$y) - drop(X %*% b)
	sqrt_g = sqrt(length(unique(args$cluster)))
	D = outer(e, e, function(ei, ej) ej - ei)
	XD = lapply(seq_len(ncol(X)), function(k) outer(X[, k], X[, k], "-"))
	R = sqrt(Reduce(`+`, lapply(XD, function(M) M^2))) / sqrt_g
	use = R > 0
	Z = ifelse(use, D / R, 0)
	pair_w = outer(W, W) * use
	event_i = matrix(d, n, n); event_j = t(event_i)
	phi_r = ifelse(use, dnorm(Z) / R, 0)
	h = pair_w * ((event_i + event_j) * pnorm(Z) - event_j)
	list(
		objective = sum(event_i * pair_w * (D * pnorm(Z) + R * dnorm(Z))),
		score = vapply(XD, function(M) sum(event_i * pair_w * pnorm(Z) * M), 0),
		information = matrix(vapply(XD, function(A) vapply(XD, function(B) sum(event_i * pair_w * phi_r * A * B), 0), numeric(length(XD))), length(XD)),
		cluster_scores = unname(rowsum(vapply(XD, function(M) rowSums(h * M), numeric(n)), match(args$cluster, unique(args$cluster))))
	)
}

test_that("coefficients, iterations and variances equal those of the kernel that summed over ordered pairs", {
	skip_if_no_gehan_aft_kernel()
	for (cs in pair_pass_golden) {
		info = sprintf("n=%d cov=%s %s", cs$n, cs$cov, cs$kind)
		fit = do.call(pair_pass_kernel(), pair_pass_case(cs$n, cs$cov, cs$kind))
		expect_true(fit$converged, info = info)
		expect_equal(fit$num_iter, cs$num_iter, info = info)
		expect_equal(fit$b, cs$b, tolerance = 1e-11, info = info)
		if (is.null(cs$var)) expect_null(fit$vcov, info = info)
		else expect_equal(unname(diag(fit$vcov)), cs$var, tolerance = 1e-9, info = info)
	}
})

test_that("objective, score, information and cluster scores equal the ordered-pair sums", {
	skip_if_no_gehan_aft_kernel()
	for (cs in pair_pass_golden) {
		if (cs$n > 200L) next
		args = pair_pass_case(cs$n, cs$cov, cs$kind)
		info = sprintf("n=%d cov=%s %s", cs$n, cs$cov, cs$kind)
		fit = do.call(pair_pass_kernel(), args)
		ref = ordered_pair_sums(args, fit$b)
		expect_equal(fit$objective, ref$objective, tolerance = 1e-11, info = info)
		expect_equal(unname(fit$information), ref$information, tolerance = 1e-10, info = info)
		expect_equal(unname(fit$cluster_scores), ref$cluster_scores, tolerance = 1e-10, info = info)
		# the score is zero up to rounding (except in a fixed coordinate): compare on the scale of its terms
		expect_lt(max(abs(fit$score - ref$score)), 1e-11 * cs$n^2)
	}
})

test_that("the information keeps its far-tail terms when every pair is saturated", {
	skip_if_no_gehan_aft_kernel()
	# log times 1.5 apart at beta = 0: every |z| is above the cutoff, so the skipped terms are all there is
	set.seed(1, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
	n = 40L
	args = list(X = cbind(treatment = as.numeric(sample(rep(0:1, n / 2L)))), y = exp(1.5 * sample(n)), dead = rep(1, n), cluster = seq_len(n))
	fit = do.call(pair_pass_kernel(), c(args, list(warm_start = 0, estimate_only = TRUE)))
	expect_equal(fit$b, 0)
	ref = ordered_pair_sums(args, fit$b)
	expect_gt(ref$information[1, 1], 0)
	expect_lt(ref$information[1, 1], 1e-15)
	expect_lt(abs(fit$information[1, 1] / ref$information[1, 1] - 1), 1e-10)
})

test_that("every result is bit-identical at one, two and four threads", {
	skip_if_no_gehan_aft_kernel()
	# fewer than 64 rows run on one thread, so start above that
	for (kind in c("plain", "zero_weights", "near_separated")) for (n in c(65L, 200L)) {
		args = pair_pass_case(n, TRUE, kind)
		one = do.call(pair_pass_kernel(), c(args, list(num_threads = 1L)))
		for (nt in c(2L, 4L)) expect_identical(do.call(pair_pass_kernel(), c(args, list(num_threads = nt))), one, info = paste(kind, n, nt))
	}
})
