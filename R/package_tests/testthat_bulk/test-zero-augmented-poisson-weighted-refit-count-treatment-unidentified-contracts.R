# Untested-code audit, 2026-12-16: covers
# R/EDI/R/inference_count_zero_augmented_poisson_abstract.R:111-112
# (compute_estimate_with_bootstrap_weights; region unt-7b3bb09fbd6a).
# Reference: The documented NA return and nonestimable reason
# 'zero_augmented_count_treatment_unidentified'. Non-identification is shown independently with
# plain-R qr() ranks of cbind(1, w, x) on the positive-weight rows with y > 0.
# Verified on commit 32bcaef6b578 under pkgload::load_all(compile = FALSE): passed; executed 2 of 2
# target lines (4.0 s).

library(testthat)
library(EDI)

test_that("zero-inflated Poisson weighted refit is NA with the count-treatment-unidentified reason when weights drop every treated positive count", {
		# v1.0.6-TODO-132 guard in the weighted refit: covers
		# R/EDI/R/inference_count_zero_augmented_poisson_abstract.R:111-112.
		set.seed(23)
		n = 40L
		x = rnorm(n)
		w = rep(0:1, n / 2L)
		y = rpois(n, exp(1 + 0.4 * w + 0.3 * x)) * rbinom(n, 1, 0.7)
		expect_true(any(w == 1 & y > 0))
		expect_true(any(w == 0 & y > 0))

		des = DesignFixediBCRD$new(n = n, response_type = "count", verbose = FALSE)
		des$add_all_subjects_to_experiment(data.frame(x = x))
		des$overwrite_all_subject_assignments(w)
		des$add_all_subject_responses(y)
		inf = InferenceCountZeroInflatedPoisson$new(des, verbose = FALSE)
		priv = inf$.__enclos_env__$private
		priv$current_bayesian_bootstrap_context = list(row_to_unit = seq_len(n), unit_group_id = rep(1L, n), n_units = n)

		# bootstrap weights that remove every treated subject with a positive count
		wts = rep(1, n)
		wts[w == 1 & y > 0] = 0

		# Reference (definition of identification, plain R): the count part is learned from the rows
		# with y > 0 and positive weight; there the treatment column is constant, so it adds no rank
		# beyond the intercept and covariate. With unit weights it does add rank.
		X_ref = cbind(1, w, x)
		keep = y > 0 & wts > 0
		expect_true(all(w[keep] == 0))
		expect_identical(qr(X_ref[keep, , drop = FALSE])$rank, qr(X_ref[keep, -2L, drop = FALSE])$rank)
		keep1 = y > 0
		expect_true(qr(X_ref[keep1, , drop = FALSE])$rank > qr(X_ref[keep1, -2L, drop = FALSE])$rank)

		est = suppressWarnings(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE))
		expect_true(is.na(est))
		reason = if (!is.null(priv$last_weighted_refit)) priv$last_weighted_refit$nonestimable_reason else priv$cached_values$nonestimable_reason
		expect_identical(reason, "zero_augmented_count_treatment_unidentified")
})
