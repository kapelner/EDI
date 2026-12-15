library(testthat)
library(EDI)

# v1.0.6-TODO-240: InferenceCountZeroInflatedNegBin with covariates in the zero formula (~.). Here the zeros are
# a linear function of the covariates, so the zero part is separated and the full fit sits on that ridge. The
# test's null refit (beta_T = delta) came from a cold start, because the refit "from the full fit" (v1.0.5-TODO-169)
# ran only when a warm start was given and went through fast_zinb_cpp_guarded(), which drops a warm start on the
# ridge. The cold start stops far below the ridge, so the LR test rejected (p = 0.0056 at delta = 0 on this
# dataset) while the LR interval, whose search stays on the ridge, contained 0 ([-0.135, 0.475]). The test's
# null refit now also starts from the full fit with the raw kernel, and keeps the lower negative log-likelihood.

zinb_sep_design = local({
	cache = NULL
	function() {
		if (!is.null(cache)) return(cache)
		set.seed(1)
		n = 80L
		p = 6L
		X = matrix(rnorm(n * p), n, p)
		colnames(X) = paste0("x", seq_len(p))
		lin = drop(X %*% seq(0.6, 0.1, length.out = p))
		yt = round(lin - min(lin))
		d = DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
		d$add_all_subjects_to_experiment(as.data.frame(X))
		d$assign_w_to_all_subjects()
		d$add_all_subject_responses(rpois(n, pmax(.Machine$double.eps, yt * exp(rnorm(n, 0, 0.1)))))
		cache <<- d
		d
	}
})

zinb_sep_new = function() suppressWarnings(InferenceCountZeroInflatedNegBin$new(zinb_sep_design(), verbose = FALSE))

test_that("the ZINB ~. null refit is no worse than a refit started from the separated full fit", {
	inf = zinb_sep_new()
	priv = inf$.__enclos_env__$private
	spec = suppressWarnings(priv$get_likelihood_test_spec())
	skip_if(is.null(spec))
	expect_identical(priv$cached_values$zero_part_nonestimable_reason, "zero_part_separated")
	for (delta in c(-0.1, 0, 0.2)) {
		start = as.numeric(spec$full_fit$params)
		start[spec$j] = delta
		from_full = fast_zinb_cpp(X = spec$X, y = spec$y, Xzi = spec$Xzi, warm_start_params = start,
			estimate_only = FALSE, optimization_alg = priv$optimization_alg, fixed_idx = spec$j, fixed_values = delta)
		skip_if_not(isTRUE(from_full$converged))
		# the test's own null fit (no warm start given)
		expect_lte(spec$neg_loglik(spec$fit_null(delta)), from_full$neg_loglik + 1e-8)
	}
})

test_that("the ZINB ~. LR and gradient tests at 0 agree with their intervals", {
	# Only agreement at delta = 0 is checked, not p = alpha at the interval's bounds: with a separated zero part
	# the null refits at other deltas can reach other ridge points (on this dataset the refit at delta = 0.375
	# has a lower negative log-likelihood than the full fit), so the profile is not a smooth function of delta
	# (open part of v1.0.6-TODO-240).
	for (tt in c("lik_ratio", "gradient")) {
		inf = zinb_sep_new()
		p0 = suppressWarnings(edi_result_strip(inf$compute_pval(procedure = edi_asymp(test = tt))))
		ci = suppressWarnings(as.numeric(edi_result_strip(inf$compute_ci(procedure = edi_asymp(test = tt)))))
		expect_true(is.finite(p0) && all(is.finite(ci)) && ci[1] < ci[2], info = tt)
		# p(0) < 0.05 exactly when 0 is outside the 95% interval
		expect_identical(p0 < 0.05, ci[1] > 0 || ci[2] < 0, info = tt)
	}
	# the bug: the cold null refit gave LR p = 0.0056 at delta = 0
	p_lr = suppressWarnings(edi_result_strip(zinb_sep_new()$compute_pval(procedure = edi_asymp(test = "lik_ratio"))))
	expect_gt(p_lr, 0.05)
})
