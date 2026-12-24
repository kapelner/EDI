library(testthat)
library(EDI)

# v1.0.7-TODO-184: a studentized Bayesian-bootstrap replicate's standard error must describe the
# reweighted sample (a unit with weight w counts w times), as the replicate's estimate does. The
# robust standard errors of the classes below were computed with squared weights (sampling weights);
# with Dirichlet weights that inflates their variance by about 2, shrinks the pivots by sqrt(2) and
# made the test reject about 16% of true nulls at 0.05.

bb_mult_design = function(response_type, design, n = 120L, seed = 1L) {
	set.seed(seed)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	eta = 0.4 * X$x1 - 0.3 * X$x2
	y = switch(response_type,
		continuous = eta + rnorm(n),
		proportion = plogis(eta + rnorm(n)),
		survival = exp(1 + eta + 0.6 * log(rexp(n)))
	)
	cens = runif(n, 1, 12)
	des = get(design)$new(response_type = response_type, n = n, verbose = FALSE)
	add = function(i) {
		if (response_type == "survival" && y[i] > cens[i]) {
			des$add_one_subject_response(i, y_L = cens[i], y_R = Inf)
		} else {
			des$add_one_subject_response(i, y = y[i])
		}
	}
	if (inherits(des, "DesignSeqOneByOne")) {
		for (i in seq_len(n)) {
			des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
			add(i)
		}
	} else {
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
		for (i in seq_len(n)) add(i)
	}
	des
}

bb_mult_cases = list(
	c("InferenceContinKKOLSOneLik", "continuous"),
	c("InferenceContinKKQuantileRegrOneLik", "continuous"),
	c("InferenceContinQuantileRegr", "continuous"),
	c("InferenceContinKKRobustRegrOneLik", "continuous"),
	c("InferenceSurvivalKKRankRegrOneLik", "survival"),
	c("InferencePropKKQuantileRegrOneLik", "proportion"),
	c("InferencePropQuantileRegr", "proportion"),
	c("InferenceSurvivalKKWeibullMarginal", "survival"),
	c("InferenceSurvivalGLMMWeibullFrailtyNormalOneLik", "survival")
)

test_that("replicate SEs of the studentized Bayesian bootstrap average to the observed SE", {
	skip_if_not_installed("quantreg")
	for (cs in bb_mult_cases) for (design in c("DesignFixedBinaryMatch", "DesignSeqOneByOneKK14")) {
		inf = get(cs[1])$new(bb_mult_design(cs[2], design, n = 300L, seed = 77L), verbose = FALSE)
		priv = inf$.__enclos_env__$private
		inf$compute_estimate()
		se = priv$infer_original_se()
		set.seed(5)
		b = priv$approximate_bayesian_bootstrap_statistics_beta_hat_T(B = 61, show_progress = FALSE, require_se = TRUE)
		expect_gt(length(b$se), 55)
		ratio = sqrt(mean(b$se^2)) / se
		# about 1.4 with squared weights
		expect_gt(ratio, 0.8)
		expect_lt(ratio, 1.2)
	}
})

test_that("the weighted Weibull bootstrap SE is survreg's cluster-robust SE with every drawn copy its own cluster", {
	skip_if_not_installed("survival")
	set.seed(3)
	G = 60L
	pair = rep(seq_len(G), each = 2L)
	X = cbind(treatment = rep(0:1, G), x = rnorm(2L * G))
	t0 = exp(1 + 0.3 * X[, "x"] + 0.5 * log(rexp(2L * G)) + rep(rnorm(G, 0, 0.3), each = 2L))
	cens = runif(2L * G, 1, 12)
	y = pmin(t0, cens)
	dead = as.numeric(t0 <= cens)
	mult = as.numeric(rmultinom(1L, G, rep(1, G)))
	expect_true(any(mult == 0) && any(mult > 1))
	w = mult[pair]
	got = EDI:::weighted_weibull_bootstrap_surrogate_fit(y, dead, X, w, cluster = pair)
	idx = rep(seq_along(y), w)
	copy = paste(pair[idx], sequence(w[w > 0]))
	dat = data.frame(y = y[idx], dead = dead[idx], tr = X[idx, 1L], x = X[idx, 2L], copy = copy)
	ref = survival::survreg(survival::Surv(y, dead) ~ tr + x, data = dat, dist = "weibull", cluster = copy, robust = TRUE,
		control = survival::survreg.control(rel.tolerance = 1e-12, maxiter = 100))
	expect_equal(length(unique(copy)), G)
	expect_equal(got$beta_hat, unname(coef(ref)["tr"]), tolerance = 1e-7)
	expect_equal(got$se_bootstrap, sqrt(vcov(ref)["tr", "tr"]), tolerance = 1e-6)
	# the overall scale of the weights does not matter
	expect_equal(EDI:::weighted_weibull_bootstrap_surrogate_fit(y, dead, X, 7 * w, cluster = pair)$se_bootstrap,
		got$se_bootstrap, tolerance = 1e-6)
	# equal weights: the ordinary cluster-robust SE
	unit = EDI:::weighted_weibull_bootstrap_surrogate_fit(y, dead, X, rep(1, length(y)), cluster = pair)
	expect_equal(unit$se_bootstrap, unit$se, tolerance = 1e-10)
})

test_that("the KK least-squares bootstrap SE is the HC2 formula with weights as multiplicities", {
	set.seed(4)
	X = cbind(1, rnorm(40), rbinom(40, 1, 0.5))
	y = X[, 2] + rnorm(40)
	w = rexp(40)
	w = w / mean(w)
	b = unname(coef(lm(y ~ X - 1, weights = w)))
	B = solve(t(X) %*% (w * X))
	e = as.numeric(y - X %*% b)
	h = w * rowSums((X %*% B) * X)
	V = B %*% (t(X) %*% (w * e^2 / (1 - h) * X)) %*% B
	expect_equal(EDI:::kk_stacked_bootstrap_hc2_se(X, y, b, w, 3L), sqrt(V[3L, 3L]), tolerance = 1e-10)
})

test_that("the quantile bootstrap SE uses the weights once, and equals the class SE at equal weights", {
	skip_if_not_installed("quantreg")
	set.seed(6)
	dat = data.frame(a = 1, trt = rbinom(90, 1, 0.5), x = rnorm(90))
	X = as.matrix(dat)
	dat$y = dat$x + rnorm(90)
	w = rexp(90)
	w = w / mean(w)
	fit = quantreg::rq(y ~ . - 1, tau = 0.4, data = dat, weights = w)
	s = suppressWarnings(summary(fit, se = "nid", covariance = TRUE))
	V = 0.4 * 0.6 * s$Hinv %*% (t(X) %*% (w * X)) %*% s$Hinv
	got = EDI:::.extract_se_from_rq_fit(fit, "trt", X = X, row_weights = w)
	expect_equal(got, sqrt(V[2L, 2L]), tolerance = 1e-10)
	fit7 = quantreg::rq(y ~ . - 1, tau = 0.4, data = dat, weights = 7 * w)
	expect_equal(EDI:::.extract_se_from_rq_fit(fit7, "trt", X = X, row_weights = 7 * w), got, tolerance = 1e-6)
	fit1 = quantreg::rq(y ~ . - 1, tau = 0.4, data = dat)
	expect_equal(EDI:::.extract_se_from_rq_fit(fit1, "trt", X = X, row_weights = rep(1, 90)),
		EDI:::.extract_se_from_rq_fit(fit1, "trt"), tolerance = 1e-10)
})
