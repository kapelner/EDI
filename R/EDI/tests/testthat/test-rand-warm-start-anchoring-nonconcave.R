# Randomization replicates chain warm starts (each permutation's fit starts from
# the previous one's) only for classes whose registry `likelihood_concave` is
# TRUE. A nonconcave likelihood restarts every permutation from the full-data
# MLE, so its randomization distribution cannot depend on permutation order. With
# chaining, zero-inflated Poisson replicates drifted into another optimum and
# moved by up to 0.44 when the same permutations were run in reverse.

rand_anchor_zip_design = function(seed = 3L, n = 80L) {
	set.seed(seed)
	x1 = rnorm(n); x2 = rnorm(n); w = rep(c(1, 0), length.out = n)
	y = ifelse(rbinom(n, 1L, plogis(-0.8 + 0.3 * w - 0.3 * x1)) == 1L, 0L,
		rpois(n, exp(0.3 + 0.2 * w + 0.2 * x1 - 0.1 * x2)))
	des = DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = x1, x2 = x2))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	des
}

test_that("chaining is gated on the registry's likelihood_concave", {
	des = rand_anchor_zip_design()
	zip = InferenceCountZeroInflatedPoisson$new(des, model_formula = ~ x1 + x2, verbose = FALSE)
	hurdle = InferenceCountHurdlePoisson$new(des, model_formula = ~ x1 + x2, verbose = FALSE)
	expect_true(zip$.__enclos_env__$private$rand_likelihood_is_nonconcave())
	expect_false(hurdle$.__enclos_env__$private$rand_likelihood_is_nonconcave())
})

test_that("nonconcave randomization distribution does not depend on permutation order", {
	skip_on_cran()
	des = rand_anchor_zip_design()
	inf = InferenceCountZeroInflatedPoisson$new(des, model_formula = ~ x1 + x2, verbose = FALSE)
	inf$num_cores = 1L
	inf$set_seed(11L)
	inf$compute_estimate()
	pv = inf$.__enclos_env__$private
	r = 30L
	perms = pv$generate_permutations(r)
	perms_rev = perms
	perms_rev$w_mat = perms$w_mat[, r:1L, drop = FALSE]
	if (!is.null(perms$m_mat)) perms_rev$m_mat = perms$m_mat[, r:1L, drop = FALSE]
	fwd = resampled_draws(inf$compute_pval(procedure = edi_randomization(r = r, permutations = perms, statistic = "estimate"), control = edi_control(show_progress = FALSE)))
	bwd = resampled_draws(inf$compute_pval(procedure = edi_randomization(r = r, permutations = perms_rev, statistic = "estimate"), control = edi_control(show_progress = FALSE)))
	expect_identical(fwd, rev(bwd))
})

test_that("matched conditional-logit randomization draws refit the current assignment", {
	set.seed(314)
	n = 150L
	x = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des = DesignFixedBinaryMatch$new(n = n, response_type = "incidence", seed = 13L)
	des$add_all_subjects_to_experiment(x)
	des$assign_w_to_all_subjects()
	w = des$get_w()
	des$add_all_subject_responses(rbinom(n, 1, plogis(-0.5 + 0.6 * w + x$x1 - x$x2)))

	inf = InferenceIncidKKCondLogitGLMMOneLik$new(des)
	inf$num_cores = 1L
	inf$set_seed(44L)
	observed = inf$compute_estimate()
	r = 24L
	perms = inf$.__enclos_env__$private$generate_permutations(r)
	perms$w_mat[, 1L] = w
	perms$w_mat[, 2L] = 1L - w
	draws = resampled_draws(inf$compute_pval(procedure = edi_randomization(r = r, permutations = perms, statistic = "estimate"), control = edi_control(show_progress = FALSE)))

	fresh = vapply(seq_len(r), function(i) {
		d = des$duplicate()
		d$overwrite_all_subject_assignments(perms$w_mat[, i])
		if (!is.null(perms$m_mat)) d$.__enclos_env__$private$m = perms$m_mat[, i]
		InferenceIncidKKCondLogitGLMMOneLik$new(d)$compute_estimate(estimate_only = TRUE)
	}, numeric(1))
	expect_true(all(is.finite(draws)))
	expect_equal(draws[1:2], c(observed, -observed), tolerance = 1e-7)
	expect_equal(draws, fresh, tolerance = 1e-7)
})
