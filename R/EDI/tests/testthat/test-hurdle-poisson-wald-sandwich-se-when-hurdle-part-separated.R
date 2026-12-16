library(testthat)
# v1.1.0-TODO-294 TODO-5: the default edi_wald() of this class is HC1 since tier 3 shipped; this file pins the class's own
# sandwich SE, so it names se = "class_default".
library(EDI)

# InferenceCountHurdlePoisson's Wald SE is a sandwich SE. When the hurdle (zero vs.
# positive) part is separated -- here the data have no zeros, so P(Y = 0) runs to 0 --
# its ~1e9 variance made the full sandwich matrix fail the degeneracy test (and with
# covariates the kernel vcov is NaN), and the Wald SE silently fell back to the
# model-based Poisson information SE. On the overdispersed polyps trial (n = 22) that
# SE was 0.08-0.10 against a re-randomization sd of 0.90, so a true-null Wald test
# rejected 94% of the time (found by v1.1.0-TODO-271 step 1). The hurdle likelihood
# factorizes, so the count block of the sandwich needs only the count block; it is
# checked here against an independent base-R zero-truncated Poisson sandwich.

hws_data = function() {
	set.seed(20261201)
	n = 30L
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	# Overdispersed, strictly positive counts: no zeros, so the hurdle part is separated.
	y = 1L + rnbinom(n, mu = exp(1.5 + 0.6 * X$x1), size = 0.8)
	d = DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	d$add_all_subjects_to_experiment(X)
	d$assign_w_to_all_subjects()
	d$add_all_subject_responses(y)
	list(d = d, X = X, y = y, w = d$get_w())
}

hws_base_r_sandwich = function(Xmat, y) {
	nll = function(b) { eta = drop(Xmat %*% b); l = exp(eta); -sum(y * eta - l - log1p(-exp(-l))) }
	gr = function(b) { l = exp(drop(Xmat %*% b)); -colSums((y - l / (1 - exp(-l))) * Xmat) }
	o = stats::optim(c(log(mean(y)), rep(0, ncol(Xmat) - 1L)), nll, gr, method = "BFGS",
		hessian = TRUE, control = list(reltol = 1e-14, maxit = 1000))
	l = exp(drop(Xmat %*% o$par))
	U = (y - l / (1 - exp(-l))) * Xmat
	bread = solve(o$hessian)
	list(beta_T = o$par[2], model_se = sqrt(bread[2, 2]), sandwich_se = sqrt((bread %*% crossprod(U) %*% bread)[2, 2]))
}

test_that("hurdle Poisson Wald SE is the count-part sandwich when the hurdle part is separated", {
	dat = hws_data()
	expect_true(all(dat$y > 0))
	cases = list(
		list(formula = ~ 1, Xmat = cbind(1, dat$w)),
		list(formula = ~ ., Xmat = cbind(1, dat$w, dat$X$x1, dat$X$x2))
	)
	for (cs in cases) {
		label = deparse(cs$formula)
		inf = InferenceCountHurdlePoisson$new(dat$d, model_formula = cs$formula, verbose = FALSE)
		est = suppressWarnings(inf$compute_estimate())
		ci = suppressWarnings(inf$compute_ci(alpha = 0.05, procedure = edi_wald(se = "class_default")))
		ref = hws_base_r_sandwich(cs$Xmat, dat$y)
		expect_equal(est, ref$beta_T, tolerance = 1e-4, info = label)
		se_ci = unname(ci[2] - ci[1]) / (2 * stats::qnorm(0.975))
		expect_equal(se_ci, ref$sandwich_se, tolerance = 1e-3, info = label)
		# The overdispersion makes the sandwich far larger than the model SE the
		# Wald path used to fall back to.
		expect_gt(se_ci, 2 * ref$model_se)
		pv = suppressWarnings(edi_result_strip(inf$compute_pval(delta = 0, procedure = edi_wald(se = "class_default"))))
		expect_equal(pv, 2 * stats::pnorm(-abs(est) / ref$sandwich_se), tolerance = 1e-3, info = label)
	}
})

test_that("hurdle Poisson Wald SE is unchanged when the hurdle part is estimable", {
	set.seed(20261202)
	n = 120L
	X = data.frame(x1 = rnorm(n))
	y = rpois(n, exp(0.3 + 0.6 * X$x1))
	d = DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	d$add_all_subjects_to_experiment(X)
	d$assign_w_to_all_subjects()
	d$add_all_subject_responses(y)
	expect_true(any(y == 0))
	inf = InferenceCountHurdlePoisson$new(d, model_formula = ~ 1, verbose = FALSE)
	ci = suppressWarnings(inf$compute_ci(alpha = 0.05, procedure = edi_wald(se = "class_default")))
	# Count block of the full sandwich, computed the pre-fix way.
	priv = inf$.__enclos_env__$private
	fit = if (!is.null(priv$cached_mod$mod)) priv$cached_mod$mod else priv$cached_mod
	full = priv$zero_augmented_poisson_sandwich_vcov_full(fit, fit$X_fit, fit$Xzi_fit, is_hurdle = TRUE)
	expect_false(is.null(full))
	se_ci = unname(ci[2] - ci[1]) / (2 * stats::qnorm(0.975))
	expect_equal(se_ci, sqrt(full[2, 2]), tolerance = 1e-8)
})
