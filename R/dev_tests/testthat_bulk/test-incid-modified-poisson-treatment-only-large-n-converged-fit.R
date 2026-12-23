# edi_wald(se = "class_default") pins the class's own Wald SE here: since hc_sandwich_standard_errors_all_classes.md TODO-10 the default
# edi_wald() is the ruled robust type (HC2 / CR2) on the tier-1 / tier-2 classes (DECISION-v1.1.0-TODO-294).
# v1.0.7-TODO-6: InferenceIncidModifiedPoisson with `~1` returned NA
# (model_fit_unavailable, no warning) at n = 10000 / 20000. The Poisson IRLS
# kernel stops through its step-size rule (|step| < 1e-8) while |score| is still
# about |X'WX step|, which grows with n (~3e-5 here), so the old absolute rule
# converged = (|score| < 1e-8) flagged a correct fit unconverged and
# is_modified_poisson_fit_reasonable() rejected it. The kernel's scale-aware
# Newton-decrement fallback (v1.0.6-TODO-118) now classifies such a fit as
# converged. This pins the class-level behaviour on a data set in that regime.

gen_incid_mp_large_n = function(n, seed) {
	set.seed(seed)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n), x3 = rnorm(n),
		x4 = factor(rbinom(n, 1, 0.5), levels = 0:1), x5 = factor(rbinom(n, 1, 0.5), levels = 0:1))
	des = DesignFixedBernoulli$new(n = n, response_type = "incidence")
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	eta = (X$x1 + X$x2 + X$x3 + (as.integer(X$x4) - 1) + (as.integer(X$x5) - 1)) / sqrt(3.5)
	des$add_all_subject_responses(rbinom(n, 1, plogis(-0.5 + eta + 0.6 * des$get_w())))
	des
}

test_that("modified Poisson ~1 at n = 20000 is estimable and matches glm + HC0 sandwich", {
	des = gen_incid_mp_large_n(20000L, 1L)
	inf = InferenceIncidModifiedPoisson$new(des, model_formula = ~1)
	est = inf$compute_estimate()
	ci = edi_result_strip(inf$compute_ci(alpha = 0.05, procedure = edi_wald(se = "class_default")))
	priv = inf$.__enclos_env__$private

	# The data set sits in the regime the bug hit: the returned fit's score norm
	# is far above the kernel's absolute 1e-8 tolerance, yet the fit is converged.
	mod = priv$cached_mod
	expect_gt(mod$gradient_norm, 1e-8)
	expect_true(isTRUE(mod$converged))

	expect_true(is.finite(est))
	expect_null(priv$cached_values$nonestimable_reason)

	y = as.numeric(des$get_y())
	w = des$get_w()
	g = suppressWarnings(stats::glm(y ~ w, family = stats::poisson()))
	expect_equal(est, unname(stats::coef(g)[2]), tolerance = 1e-6)

	Xg = stats::model.matrix(g)
	bread = solve(crossprod(Xg, Xg * as.numeric(stats::fitted(g))))
	meat = crossprod(Xg * (y - stats::fitted(g)))
	se_ref = sqrt((bread %*% meat %*% bread)[2, 2])
	expect_equal(priv$cached_values$s_beta_hat_T, se_ref, tolerance = 1e-6)
	expect_true(all(is.finite(ci)))
	expect_equal(unname(ci), est + c(-1, 1) * stats::qnorm(0.975) * se_ref, tolerance = 1e-6)
})
