context("TODO-101: BCa boundary failure keeps its specific reason and warns once")

fx_bca_101 = function(seed){
	set.seed(seed); n = 60
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous")
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(as.numeric(des$get_w()) * 0.5 + X$x1 + rnorm(n))
	inf = InferenceContinOLS$new(des, verbose = FALSE)
	inf$num_cores = 1L
	inf
}
# v1.1.0-TODO-299: a verb result carries the reason in attr(, "diagnostics") (the object's caches are left as they were).
pf_101 = function(x) if (inherits(x, "edi_result")) attr(x, "diagnostics")$procedure_failure_reason$bootstrap else
	x$.__enclos_env__$private$cached_values$procedure_failure_reason$bootstrap

# seed 1 is a BCa boundary failure at B = 101, seed 4 a success (deterministic under set.seed)
test_that("BCa boundary NA keeps bootstrap_bca_adjustment_on_boundary and warns exactly once", {
	inf = fx_bca_101(1)
	n_warn = 0L
	ci = withCallingHandlers(
		inf$compute_ci(procedure = edi_bootstrap(B = 101), control = edi_control(show_progress = FALSE)),
		edi_bootstrap_bca_boundary_warning = function(w) {
			n_warn <<- n_warn + 1L
			expect_equal(w$B, 101)  # v1.1.0-TODO-299: the verb passes B as an integer
			expect_identical(w$type, "bca")
			expect_identical(w$reason, "bootstrap_bca_adjustment_on_boundary")
			expect_match(conditionMessage(w), "BCa adjustment on the boundary at B = 101")
			expect_match(conditionMessage(w), "501 recommended")
			invokeRestart("muffleWarning")
		})
	expect_true(all(is.na(ci)))
	expect_identical(pf_101(ci), "bootstrap_bca_adjustment_on_boundary")
	expect_identical(n_warn, 1L)
	# second call on the same object: same reason, and it warns again (DECISION-v1.0.7-TODO-234 (a): once per call)
	expect_warning(ci2 <- inf$compute_ci(procedure = edi_bootstrap(B = 101), control = edi_control(show_progress = FALSE)),
		class = "edi_bootstrap_bca_boundary_warning")
	expect_true(all(is.na(ci2)))
	expect_identical(pf_101(ci2), "bootstrap_bca_adjustment_on_boundary")
})

test_that("a successful BCa CI is silent and clears a stale reason", {
	inf = fx_bca_101(4)
	inf$.__enclos_env__$private$cached_values$procedure_failure_reason = list(bootstrap = "bootstrap_stale_reason")
	# v1.1.0-TODO-299: the verbs never read the global RNG, so the successful draw is fixed by the spec seed
	# (seed 3 succeeds at B = 101 on this fixture); the stale reason on the object does not reach the result.
	expect_no_warning(ci <- inf$compute_ci(procedure = edi_bootstrap(B = 101, seed = 3L), control = edi_control(show_progress = FALSE)),
		message = "edi_bootstrap_bca_boundary_warning")
	expect_true(all(is.finite(ci)))
	expect_null(pf_101(ci))
})

test_that("an unrelated failure keeps its own reason and does not warn", {
	inf = fx_bca_101(4)
	est = as.numeric(inf$compute_estimate())
	stub = function(...) rep(NA_real_, 101)
	nm = "approximate_bootstrap_distribution_beta_hat_T_private"
	# the resampling methods are private under the unified API
	priv = inf$.__enclos_env__$private
	if (bindingIsLocked(nm, priv)) unlockBinding(nm, priv)
	assign(nm, stub, envir = priv)
	expect_no_warning(ci <- inf$compute_ci(procedure = edi_bootstrap(B = 101, type = "percentile"), control = edi_control(show_progress = FALSE)),
		message = "edi_bootstrap_bca_boundary_warning")
	expect_true(all(is.na(ci)))
	expect_identical(pf_101(ci), "bootstrap_too_few_finite_estimates")
})
