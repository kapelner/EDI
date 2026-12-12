# v1.0.7-TODO-217: the Weibull AFT smart cold start (weibull_aft_start() in
# src/_helper_functions_core.h) ran OLS on the event rows only. When a factor level has no
# events and the columns are centered, that level's dummy is constant on the event rows, so it
# is collinear with the intercept up to rounding. The default-threshold pivoted QR missed the
# rank loss and returned coefficients near 1e14. L-BFGS then stopped at once and reported
# convergence at a wrong optimum (on cgd: neg log-lik 491 against survreg's 322; Wald, score
# and LR sizes 0.4-0.9 under the null). The start now requires a full-rank design and is
# never worse than the legacy zero start.

weibull_event_free_level_data = function(seed, n = 120L){
	set.seed(seed)
	g = factor(sample(c("A", "B", "C", "D", "E"), n, TRUE, prob = c(0.3, 0.25, 0.2, 0.15, 0.1)))
	w = rbinom(n, 1, 0.5)
	x = rnorm(n, 70, 12)
	T_true = rweibull(n, 1.5, exp(2 + 0.3 * w + 0.01 * (x - 70)))
	C_true = rexp(n, 1 / 15)
	y = pmin(T_true, C_true)
	dead = as.numeric(T_true <= C_true)
	dead[g %in% c("A", "E")] = 0   # two levels, one of them the reference, with no events
	X = model.matrix(~ w + x + g)
	X[, -1] = scale(X[, -1])       # centered columns, as the class's standardized refits pass
	list(X = X, y = y, dead = dead)
}

test_that("Weibull fit with an event-free factor level matches survreg on centered columns", {
	skip_if_not_installed("survival")
	# Seeds where the old start overflowed (1) or false-converged (3, 6, 8).
	for (seed in c(1L, 3L, 6L, 8L)) {
		d = weibull_event_free_level_data(seed)
		ref = survival::survreg(survival::Surv(d$y, d$dead) ~ d$X - 1, dist = "weibull")
		fit = EDI:::fast_weibull_regression_cpp(d$X, d$y, d$dead)
		expect_true(is.finite(fit$neg_loglik), info = paste("seed", seed))
		expect_equal(fit$neg_loglik, -ref$loglik[2], tolerance = 1e-4, info = paste("seed", seed))
		expect_equal(unname(fit$params[2]), unname(coef(ref)[2]), tolerance = 1e-3, info = paste("seed", seed))
	}
})

test_that("Weibull smart start is never worse than the zero start on an event-free factor level", {
	for (seed in c(1L, 3L, 6L, 8L)) {
		d = weibull_event_free_level_data(seed)
		smart = EDI:::fast_weibull_regression_cpp(d$X, d$y, d$dead, smart_cold_start = TRUE)
		legacy = EDI:::fast_weibull_regression_cpp(d$X, d$y, d$dead, smart_cold_start = FALSE)
		expect_lte(smart$neg_loglik, legacy$neg_loglik + 1e-6, label = paste("smart nll, seed", seed))
	}
})
