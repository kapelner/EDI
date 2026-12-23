library(testthat)
library(EDI)

# DECISION-v1.1.0-TODO-325 (owner ruling 2026-12-15): the shared likelihood optimizers stop when the Newton
# decrement lambda = sqrt(g' H^-1 g) (the gradient in standard-error units) is at most convergence_tol (default
# 1e-6), whatever the sample size, the data's scale or the kernel's own `tol`. convergence_tol is settable
# package-wide (set_optimization_dispatch_policy(list(convergence_tol = ...))) and per object (constructor argument /
# set_convergence_tol()), enters the unified result state key and clears cached fits. References: lambda recomputed
# here from each kernel's exported score and observed information.

ns = asNamespace("EDI")
withr::defer(set_optimization_dispatch_policy(reset = TRUE), teardown_env())

lambda_at = function(score, info) {
	info = (info + t(info)) / 2
	if (mean(diag(info)) < 0) info = -info
	sqrt(abs(sum(score * solve(info, score))))
}

big_negbin_data = function(n = 20000L, seed = 1L) {
	set.seed(seed)
	w = rbinom(n, 1, 0.5); x1 = rnorm(n); x2 = rnorm(n)
	X = cbind(1, w, x1, x2)
	list(X = X, y = rnbinom(n, mu = exp(4.5 + 0.3 * w + 0.2 * x1 - 0.1 * x2), size = 50))
}

big_ordinal_data = function(n = 5000L, seed = 2L) {
	set.seed(seed)
	w = rbinom(n, 1, 0.5); x1 = rnorm(n); x2 = rnorm(n)
	eta = 0.5 * w + 0.4 * x1 - 0.2 * x2
	list(X = cbind(w, x1, x2), y = as.integer(cut(eta + rlogis(n), c(-Inf, -1, 0, 1, Inf), labels = FALSE)))
}

big_zip_data = function(n = 20000L, seed = 3L) {
	set.seed(seed)
	w = rbinom(n, 1, 0.5); x1 = rnorm(n); x2 = rnorm(n)
	X = cbind(1, w, x1, x2)
	mu = exp(4 + 0.3 * w + 0.2 * x1); pz = plogis(-0.5 + 0.3 * x2)
	list(X = X, y = ifelse(runif(n) < pz, 0, rpois(n, mu)))
}

test_that("L-BFGS fits at large n and large counts end within convergence_tol of the MLE (negative binomial)", {
	d = big_negbin_data()
	fit = fast_neg_bin_with_var_cpp(d$X, d$y, optimization_alg = "lbfgs")
	expect_true(fit$converged)
	th = c(fit$b, log(fit$theta_hat))
	lam = lambda_at(get_negbin_regression_score_cpp(d$X, d$y, th), get_negbin_regression_hessian_cpp(d$X, d$y, th))
	# Before the ruling the relative rule accepted lambda ~ 3e-2 here (0.027 SE from the MLE).
	expect_lte(lam, 1e-6)
	expect_true(is.finite(fit$newton_decrement))
	expect_lte(fit$newton_decrement, 1e-6)
	expect_false(isTRUE(fit$decrement_plateau))
})

test_that("L-BFGS fits at large n end within convergence_tol of the MLE (proportional odds, ZIP)", {
	d = big_ordinal_data()
	fit = fast_ordinal_regression_with_var_cpp(d$X, d$y, optimization_alg = "lbfgs")
	expect_true(fit$converged)
	lam = lambda_at(get_ordinal_regression_score_cpp(d$X, d$y, fit$params), get_ordinal_regression_hessian_cpp(d$X, d$y, fit$params))
	expect_lte(lam, 1e-6)
	expect_lte(fit$newton_decrement, 1e-6)

	z = big_zip_data()
	zf = fast_zero_augmented_poisson_cpp(z$X, z$y, z$X, FALSE, optimization_alg = "lbfgs")
	expect_true(zf$converged)
	lam = lambda_at(get_zero_augmented_poisson_score_cpp(z$X, z$y, z$X, zf$params, FALSE),
		get_zero_augmented_poisson_hessian_cpp(z$X, z$y, z$X, zf$params, FALSE))
	expect_lte(lam, 1e-6)
	expect_lte(zf$newton_decrement, 1e-6)
})

test_that("the kernels' convergence_tol argument changes where the fit stops", {
	d = big_negbin_data()
	tight = fast_neg_bin_cpp(d$X, d$y, optimization_alg = "lbfgs")
	loose = fast_neg_bin_cpp(d$X, d$y, optimization_alg = "lbfgs", convergence_tol = 1e-2)
	expect_true(tight$converged)
	expect_true(loose$converged)
	expect_lte(tight$newton_decrement, 1e-6)
	expect_lte(loose$newton_decrement, 1e-2)
	expect_gt(loose$newton_decrement, tight$newton_decrement)
	expect_false(identical(tight$b, loose$b))
})

test_that("set_convergence_tol() validates, follows the policy when NULL, and clears cached results", {
	set_optimization_dispatch_policy(reset = TRUE)
	set.seed(5)
	n = 80L
	des = DesignFixedBernoulli$new(response_type = "count", n = n, seed = 1L, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rnbinom(n, mu = exp(0.5 + 0.4 * des$get_w()), size = 2))
	inf = InferenceCountNegBin$new(des, verbose = FALSE)
	p = inf$.__enclos_env__$private
	expect_identical(inf$get_convergence_tol(), 1e-6)

	expect_error(inf$set_convergence_tol(0), "between 1e-12 and 1e-2")
	expect_error(inf$set_convergence_tol(0.5), "between 1e-12 and 1e-2")
	expect_error(inf$set_convergence_tol(c(1e-6, 1e-7)), "between 1e-12 and 1e-2")
	expect_error(inf$set_convergence_tol("1e-6"), "between 1e-12 and 1e-2")
	expect_error(inf$set_convergence_tol(NA_real_), "between 1e-12 and 1e-2")
	expect_warning(inf$set_convergence_tol(1e-3), "above 1e-4")
	expect_identical(inf$get_convergence_tol(), 1e-3)
	inf$set_convergence_tol(NULL)
	expect_identical(inf$get_convergence_tol(), 1e-6)

	key0 = ns$edi_unified_state_key(p)
	est = inf$compute_estimate()
	expect_true(is.finite(est))
	expect_gt(length(p$cached_values), 0L)
	inf$set_convergence_tol(1e-6)  # same effective value: nothing is cleared
	expect_gt(length(p$cached_values), 0L)
	inf$set_convergence_tol(1e-9)
	expect_length(p$cached_values, 0L)
	expect_null(p$cached_mod)
	expect_false(identical(ns$edi_unified_state_key(p), key0))
	expect_true(is.finite(inf$compute_estimate()))

	inf2 = InferenceCountNegBin$new(des, verbose = FALSE, convergence_tol = 1e-8)
	expect_identical(inf2$get_convergence_tol(), 1e-8)
	expect_error(InferenceCountNegBin$new(des, verbose = FALSE, convergence_tol = -1), "between 1e-12 and 1e-2")
})

test_that("the package-wide policy sets convergence_tol for objects without their own and enters the state key", {
	set_optimization_dispatch_policy(reset = TRUE)
	expect_identical(get_optimization_dispatch_policy()$convergence_tol, 1e-6)
	set.seed(6)
	n = 60L
	des = DesignFixedBernoulli$new(response_type = "count", n = n, seed = 1L, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rnbinom(n, mu = exp(0.5 + 0.4 * des$get_w()), size = 2))
	inf = InferenceCountNegBin$new(des, verbose = FALSE)
	own = InferenceCountNegBin$new(des, verbose = FALSE, convergence_tol = 1e-7)
	p = inf$.__enclos_env__$private
	key0 = ns$edi_unified_state_key(p)

	expect_error(set_optimization_dispatch_policy(list(convergence_tol = 1)), "between 1e-12 and 1e-2")
	expect_identical(set_optimization_dispatch_policy()$convergence_tol, 1e-6)
	expect_warning(set_optimization_dispatch_policy(list(convergence_tol = 5e-4)), "above 1e-4")
	set_optimization_dispatch_policy(list(convergence_tol = 1e-8))
	expect_identical(inf$get_convergence_tol(), 1e-8)
	expect_identical(own$get_convergence_tol(), 1e-7)
	expect_false(identical(ns$edi_unified_state_key(p), key0))
	# the other policy entries are untouched
	expect_identical(set_optimization_dispatch_policy()$default_alg, get_optimization_dispatch_policy()$default_alg)
	set_optimization_dispatch_policy(reset = TRUE)
	expect_identical(inf$get_convergence_tol(), 1e-6)
	expect_identical(ns$edi_unified_state_key(p), key0)
})

test_that("fit diagnostics report the Newton decrement the optimizer reached", {
	d = big_ordinal_data(n = 2000L)
	fit = fast_ordinal_regression_with_var_cpp(d$X, d$y, optimization_alg = "lbfgs")
	cls = ns$edi_classify_fit(fit, 4L, ns$edi_fit_usability_policy(information_required = FALSE))
	expect_true("newton_decrement" %in% names(cls$diagnostics))
	expect_lte(cls$diagnostics$newton_decrement, 1e-6)
	expect_false(isTRUE(cls$diagnostics$decrement_plateau))
	# a fit list without the field reports NA
	cls0 = ns$edi_classify_fit(list(b = c(0, 1), converged = TRUE, hit_iteration_cap = FALSE, gradient_norm = 0), 2L,
		ns$edi_fit_usability_policy(information_required = FALSE))
	expect_true(is.na(cls0$diagnostics$newton_decrement))
})
