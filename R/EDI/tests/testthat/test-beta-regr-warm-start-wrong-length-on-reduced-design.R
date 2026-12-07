# v1.1.0-TODO-272 (class-architecture audit): InferencePropBetaRegr turned the warm-start
# lookup into a mean-coefficient start at five sites, but only generate_mod() and
# compute_estimate_with_bootstrap_weights() rejected a start whose length is not ncol(X_fit)
# (the 2026-11-18 fix). The lookup is keyed on ncol(X_fit) + 1, so when the fitted design
# has one column fewer than the fit that wrote the cache, it returns that fit's coefficient
# vector (one too long). The kernel then stops with "warm_start_beta must have length ...".
#
# This happens for real in the bootstrap randomization test: a bootstrap draw that omits
# both carriers of a rare binary covariate makes it constant. The subset object refits
# without it (QR drop), but under "rand_bootstrap" the parent's 4-coefficient cache is never
# overwritten, so the randomization refit, the likelihood-test null fit and the parametric
# null simulation were handed a 4-long start for a 3-column design. The BRT replicate
# swallowed the error as NA, silently dropping that draw from the null distribution.

rare_covariate_beta_fixture = function(n = 60L){
	set.seed(1)
	X = data.frame(x = rnorm(n), r = c(1, 1, rep(0, n - 2L)))
	des = DesignFixediBCRD$new(n = n, response_type = "proportion", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(stats::plogis(rnorm(n) + des$get_w()))
	inf = InferencePropBetaRegr$new(des, verbose = FALSE)
	inf$num_cores = 1L
	inf
}

# A bootstrap draw without rows 1 and 2, so r is constant on it.
draw_without_rare_carriers = function(p, n = 60L){
	set.seed(3)
	for (k in 1:500) {
		d = p$bootstrap_sample_indices(n)
		if (!any(d$i_b %in% c(1L, 2L))) return(d)
	}
	NULL
}

# The subset object exactly as run_rand_bootstrap_iteration() builds it, with the
# parent's cache in place and warm-start writes blocked by the active operation.
reduced_subset_under_rand_bootstrap = function(){
	inf = rare_covariate_beta_fixture()
	p = inf$.__enclos_env__$private
	expect_true(is.finite(inf$compute_estimate()))
	expect_length(p$fit_warm_start, 4L)
	draw = draw_without_rare_carriers(p)
	expect_false(is.null(draw))
	p$active_resampling_operation = "rand_bootstrap"
	sub_inf = suppressWarnings(p$bootstrap_subset_inference(list(i_b = draw$i_b, m_vec_b = draw$m_vec_b), smooth = FALSE))
	sp = sub_inf$.__enclos_env__$private
	suppressWarnings(sp$shared(estimate_only = FALSE))
	expect_identical(sp$best_X_colnames, "x")
	# The parent's 4-coefficient cache survives: the lookup for the 3-column design returns it.
	expect_length(sp$get_backend_warm_start_args(4L)$start_beta, 4L)
	X3 = cbind(1, treatment = sp$w, x = sp$get_X()[, "x"])
	y = sanitize_beta_response(as.numeric(sp$y))
	list(sub_inf = sub_inf, sp = sp, X3 = X3, y = y)
}

test_that("the randomization refit on a QR-reduced subset ignores a start sized for the larger design", {
	s = reduced_subset_under_rand_bootstrap()
	est = s$sp$compute_treatment_estimate_during_randomization_inference(estimate_only = TRUE)
	cold = fast_beta_regression_cpp(s$X3, s$y,
		fixed_idx = 4L, fixed_values = as.numeric(s$sp$cached_vc_params),
		compute_std_errs = FALSE, optimization_alg = s$sp$optimization_alg)
	expect_true(is.finite(est))
	expect_equal(est, as.numeric(cold$coefficients[2L]), tolerance = 1e-6)
})

test_that("the likelihood-test null fit on a QR-reduced subset ignores a start sized for the larger design", {
	s = reduced_subset_under_rand_bootstrap()
	spec = s$sp$get_likelihood_test_spec()
	expect_identical(ncol(spec$X), 3L)
	null_fit = spec$fit_null(0)
	cold = fast_beta_regression_cpp(s$X3, s$y, fixed_idx = spec$j, fixed_values = 0,
		optimization_alg = s$sp$optimization_alg)
	expect_false(is.null(null_fit))
	expect_equal(null_fit$neg_loglik, cold$neg_loglik, tolerance = 1e-6)
})

test_that("the parametric null simulation on a QR-reduced subset ignores a start sized for the larger design", {
	s = reduced_subset_under_rand_bootstrap()
	spec = s$sp$get_likelihood_test_spec()
	null_fit = spec$fit_null(0)
	expect_false(is.null(null_fit))
	set.seed(5)
	sim = s$sp$simulate_under_lik_null(spec, 0, null_fit)
	expect_false(is.null(sim))
	expect_true(is.finite(sim$full_fit$neg_loglik))
})

# debug = TRUE runs every draw through run_rand_bootstrap_iteration() (the per-draw subset
# path, also taken whenever worker reuse is off); before the fix 11 of these 100 draws were NA
# (each one a draw that omits both carriers of r). The fitted parent supplies the cache.
test_that("bootstrap randomization null draws that drop the rare covariate are finite, not NA", {
	inf = rare_covariate_beta_fixture()
	expect_true(is.finite(inf$compute_estimate()))
	set.seed(2)
	dbg = suppressWarnings(edi_test_removed_method(inf, "approximate_rand_bootstrap_distribution_beta_hat_T")(B = 100, debug = TRUE, show_progress = FALSE))
	expect_length(dbg$values, 100L)
	expect_identical(sum(!is.finite(dbg$values)), 0L)
})
