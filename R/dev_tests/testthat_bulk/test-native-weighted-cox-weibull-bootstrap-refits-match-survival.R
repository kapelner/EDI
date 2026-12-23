# v1.1.0-TODO-320: the Bayesian-bootstrap weighted refits of the Cox and Weibull classes
# (weighted_cox_bootstrap_surrogate_fit() / weighted_weibull_bootstrap_surrogate_fit()) run on
# EDI's native kernels with case weights. Golden check against survival::coxph(weights =,
# ties = "breslow", strata(), cluster()) and survival::survreg(dist = "weibull", weights =,
# cluster =, robust = TRUE) on seeded fixtures: integer and non-integer (Dirichlet) bootstrap
# weights including zeros, tied times, strata, clusters, censoring 0-80%, n = 50 / 200 / 1000.
#
# Solver tolerances. Native Cox: Newton-Raphson, stop when the partial log-likelihood changes by
# < 1e-10. Native Weibull: L-BFGS then full Newton steps to a score norm < 1e-9. The references
# are run tighter than their defaults (coxph.control(eps = 1e-11), survreg.control(rel.tolerance =
# 1e-12)) so both sides sit at the same optimum to well below the tolerances checked here:
# coefficients and log-likelihood 1e-8 relative, model-based and robust vcov 1e-6 relative.

library(testthat)
library(EDI)

cox_surrogate = get("weighted_cox_bootstrap_surrogate_fit", envir = asNamespace("EDI"))
weibull_surrogate = get("weighted_weibull_bootstrap_surrogate_fit", envir = asNamespace("EDI"))

native_refit_fixture = function(n, cens, weight_type, seed) {
	set.seed(seed)
	w = rep(0:1, length.out = n)
	x1 = rnorm(n)
	x2 = rbinom(n, 1, 0.4)
	t_event = rweibull(n, shape = 1.3, scale = exp(0.5 + 0.4 * w + 0.3 * x1 - 0.2 * x2))
	# Rounding makes ties.
	t_event = round(t_event, 1) + 0.1
	dead = if (cens == 0) rep(1, n) else as.numeric(runif(n) > cens)
	if (sum(dead) < 4) dead[seq_len(4)] = 1
	row_weights = switch(weight_type,
		integer = as.numeric(stats::rmultinom(1L, n, rep(1, n))),
		dirichlet = {
			g = stats::rexp(n)
			g[sample.int(n, max(1L, n %/% 10L))] = 0
			n * g / sum(g)
		}
	)
	list(
		time = t_event, dead = dead, w = row_weights,
		X = cbind(treatment = w, x1 = x1, x2 = x2),
		strata = rep(rep(seq_len(4L), each = 2L), length.out = n),
		cluster = rep(seq_len(ceiling(n / 2)), each = 2L)[seq_len(n)]
	)
}

rel_err = function(a, b) max(abs(as.numeric(a) - as.numeric(b)) / pmax(1, abs(as.numeric(b))))
# A monotone partial likelihood (few events, a covariate separating them) sends that coefficient
# to infinity; survival::coxph() stops it near -24 with a warning and the native fit a little
# further on, so such coefficients (and their vcov rows) are left out of the comparison. Both
# fits agree on the remaining ones.
cox_finite = function(ref) abs(coef(ref)) < 15

cox_control = survival::coxph.control(eps = 1e-11, iter.max = 100)
weibull_control = survival::survreg.control(rel.tolerance = 1e-12, maxiter = 100)

grid = expand.grid(n = c(50L, 200L, 1000L), cens = c(0, 0.4, 0.8), weight_type = c("integer", "dirichlet"),
	stringsAsFactors = FALSE)

test_that("native weighted Cox refits match survival::coxph(weights =, ties = 'breslow')", {
	for (g in seq_len(nrow(grid))) {
		f = native_refit_fixture(grid$n[g], grid$cens[g], grid$weight_type[g], seed = 3200L + g)
		# survival::coxph() refuses zero weights; the surrogate drops those rows, so the reference
		# is fitted on the positive-weight rows.
		dat = data.frame(f$X, time = f$time, dead = f$dead, wt = f$w, st = f$strata, cl = f$cluster)[f$w > 0, ]
		label = paste(grid[g, ], collapse = "/")

		# Unstratified, model-based vcov.
		ref = suppressWarnings(survival::coxph(survival::Surv(time, dead) ~ treatment + x1 + x2, data = dat,
			weights = wt, ties = "breslow", control = cox_control))
		got = cox_surrogate(f$time, f$dead, f$X, f$w)
		k = cox_finite(ref)
		expect_lt(rel_err(got$coefficients[k], coef(ref)[k]), 1e-8, label = paste("cox coef", label))
		expect_lt(rel_err(got$fit$loglik, ref$loglik[2]), 1e-8, label = paste("cox loglik", label))
		ref_naive = if (is.null(ref$naive.var)) ref$var else ref$naive.var
		expect_lt(rel_err(got$fit$naive.var[k, k], ref_naive[k, k]), 1e-6, label = paste("cox naive vcov", label))

		# Stratified.
		ref_s = suppressWarnings(survival::coxph(survival::Surv(time, dead) ~ treatment + x1 + x2 + strata(st),
			data = dat, weights = wt, ties = "breslow", control = cox_control))
		got_s = cox_surrogate(f$time, f$dead, f$X, f$w, strata = f$strata)
		k = cox_finite(ref_s)
		expect_lt(rel_err(got_s$coefficients[k], coef(ref_s)[k]), 1e-8, label = paste("strat cox coef", label))
		expect_lt(rel_err(got_s$fit$loglik, ref_s$loglik[2]), 1e-8, label = paste("strat cox loglik", label))
		ref_s_naive = if (is.null(ref_s$naive.var)) ref_s$var else ref_s$naive.var
		expect_lt(rel_err(got_s$fit$naive.var[k, k], ref_s_naive[k, k]), 1e-6, label = paste("strat cox naive vcov", label))

		# Clustered: robust (Lin-Wei) vcov.
		ref_c = suppressWarnings(survival::coxph(survival::Surv(time, dead) ~ treatment + x1 + x2 + cluster(cl),
			data = dat, weights = wt, ties = "breslow", control = cox_control))
		got_c = cox_surrogate(f$time, f$dead, f$X, f$w, cluster = f$cluster)
		k = cox_finite(ref_c)
		expect_lt(rel_err(got_c$coefficients[k], coef(ref_c)[k]), 1e-8, label = paste("cluster cox coef", label))
		expect_lt(rel_err(got_c$fit$var[k, k], ref_c$var[k, k]), 1e-6, label = paste("cluster cox robust vcov", label))

		# A warm start reaches the same optimum.
		got_ws = cox_surrogate(f$time, f$dead, f$X, f$w, warm_start_beta = pmax(pmin(coef(ref), 5), -5) + 0.3)
		k = cox_finite(ref)
		expect_lt(rel_err(got_ws$coefficients[k], coef(ref)[k]), 1e-8, label = paste("cox warm start", label))
	}
})

test_that("native weighted Weibull refits match survival::survreg(dist = 'weibull', weights =)", {
	for (g in seq_len(nrow(grid))) {
		f = native_refit_fixture(grid$n[g], grid$cens[g], grid$weight_type[g], seed = 3300L + g)
		keep = f$w > 0
		dat = data.frame(f$X, time = f$time, dead = f$dead, wt = f$w, cl = f$cluster)[keep, ]
		label = paste(grid[g, ], collapse = "/")

		ref = suppressWarnings(survival::survreg(survival::Surv(time, dead) ~ treatment + x1 + x2, data = dat,
			weights = wt, dist = "weibull", control = weibull_control))
		got = weibull_surrogate(f$time, f$dead, f$X, f$w)
		expect_lt(rel_err(got$coefficients, coef(ref)), 1e-8, label = paste("weibull coef", label))
		expect_lt(rel_err(got$fit$scale, ref$scale), 1e-8, label = paste("weibull scale", label))
		expect_lt(rel_err(got$fit$loglik, ref$loglik[2]), 1e-8, label = paste("weibull loglik", label))
		expect_lt(rel_err(got$fit$var, vcov(ref)), 1e-6, label = paste("weibull vcov", label))
		expect_equal(got$se, sqrt(vcov(ref)["treatment", "treatment"]), tolerance = 1e-6)

		ref_c = suppressWarnings(survival::survreg(survival::Surv(time, dead) ~ treatment + x1 + x2, data = dat,
			weights = wt, dist = "weibull", robust = TRUE, cluster = cl, control = weibull_control))
		got_c = weibull_surrogate(f$time, f$dead, f$X, f$w, cluster = f$cluster)
		expect_lt(rel_err(got_c$coefficients, coef(ref_c)), 1e-8, label = paste("cluster weibull coef", label))
		expect_lt(rel_err(got_c$fit$var, vcov(ref_c)), 1e-6, label = paste("cluster weibull robust vcov", label))
		expect_lt(rel_err(got_c$fit$naive.var, ref_c$naive.var), 1e-6, label = paste("cluster weibull naive vcov", label))
		expect_equal(got_c$se, sqrt(vcov(ref_c)["treatment", "treatment"]), tolerance = 1e-6)

		got_ws = weibull_surrogate(f$time, f$dead, f$X, f$w, warm_start_params = c(coef(ref) + 0.2, log(ref$scale)))
		expect_lt(rel_err(got_ws$coefficients, coef(ref)), 1e-8, label = paste("weibull warm start", label))
	}
})

test_that("a native weighted refit that cannot be fitted returns NULL (no survival:: fallback)", {
	# No events: the partial likelihood and the Weibull likelihood have no maximizer.
	X = cbind(treatment = rep(0:1, 10), x1 = rnorm(20))
	expect_null(cox_surrogate(rexp(20), rep(0, 20), X, rep(1.5, 20)))
	expect_null(cox_surrogate(rexp(20), rep(1, 20), X, rep(0, 20)))
	expect_null(weibull_surrogate(rexp(20), rep(1, 20), X, rep(0, 20)))
	expect_error(cox_surrogate(rexp(20), rep(1, 20), X, rep(1, 20), ties = "efron"), "Breslow")
})
