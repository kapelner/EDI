library(testthat)
library(EDI)

# v1.0.7-TODO-224: fit_with_hardened_qr_column_dropping() returns list(fit, X, keep, fit_accepted)
# (v1.0.7-TODO-222). A caller that rejected the fit with `attempt$fit = NULL` deleted the element,
# and every later `attempt$fit` partial-matched the logical `fit_accepted`: is.null() was FALSE and
# `attempt$fit$params` / `$b` errored with "$ operator is invalid for atomic vectors" instead of
# returning NA. Both callers now write `attempt["fit"] = list(NULL)` and read `attempt[["fit"]]`.

hardened_rejection_design = function(response_type, y_fun) {
	n = 12L
	X = data.frame(x1 = c(-1.2, 0.3, 0.8, -0.5, 1.1, -0.9, 0.2, 1.6, -1.4, 0.6, -0.1, 0.9))
	w = rep(c(0, 1), length.out = n)
	des = DesignFixedBernoulli$new(n = n, response_type = response_type, verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects(w_precomputed = w)
	des$add_all_subject_responses(ys = y_fun(w))
	des
}

test_that("the list idiom keeps a NULL element instead of partial-matching a longer field", {
	attempt = list(fit = list(b = 1), X = matrix(1), keep = 1L, fit_accepted = TRUE)
	deleted = attempt
	deleted$fit = NULL
	expect_identical(deleted$fit, TRUE)  # the hazard: partial match on fit_accepted
	attempt["fit"] = list(NULL)
	expect_true("fit" %in% names(attempt))
	expect_null(attempt[["fit"]])
})

test_that("InferenceOrdinalStereotypeLogitRegr returns NA, not an error, when it rejects the hardened fit", {
	# separated ordinal outcome (y = w + 1): every candidate fit is unusable
	inf = InferenceOrdinalStereotypeLogitRegr$new(hardened_rejection_design("ordinal", function(w) w + 1L), verbose = FALSE)
	est = suppressWarnings(inf$compute_estimate())
	expect_true(is.na(est))
	expect_true(is.character(inf$.__enclos_env__$private$cached_values$nonestimable_reason))
})

test_that("InferenceIncidBinomialIdentityRiskDiff returns NA, not an error, when it rejects the hardened fit", {
	set.seed(3)
	inf = InferenceIncidBinomialIdentityRiskDiff$new(
		hardened_rejection_design("incidence", function(w) rbinom(length(w), 1, 0.3 + 0.3 * w)), verbose = FALSE)
	# force the reject branch: no fit is reasonable
	priv = inf$.__enclos_env__$private
	unlockBinding("is_identity_binomial_fit_reasonable", priv)
	priv$is_identity_binomial_fit_reasonable = function(...) FALSE
	est = expect_no_error(suppressWarnings(inf$compute_estimate()))
	expect_true(is.na(est))
})

test_that("an unusable treatment-only fit cannot seed the model cache", {
	cases = list(
		list(InferenceOrdinalAdjCatLogitRegr, "ordinal", function(w) rep(1:3, 4), list(b = 1e6)),
		list(InferenceOrdinalOrderedProbitRegr, "ordinal", function(w) rep(1:3, 4), list(b = .5, converged = FALSE)),
		list(InferencePropBetaRegr, "proportion", function(w) seq(.1, .9, length.out = length(w)), list(b = c(0, 101))),
		list(InferencePropFractionalLogit, "proportion", function(w) seq(.1, .9, length.out = length(w)), list(b = c(0, 101))),
		list(InferenceCountPoisson, "count", function(w) seq_along(w), list(b = c(0, .5), j_treat = 2L, converged = FALSE)),
		list(InferenceCountQuasiPoisson, "count", function(w) seq_along(w), list(b = c(0, .5), j_treat = 2L, converged = FALSE)),
		list(InferenceSurvivalDepCensTransformRegr, "survival", function(w) seq_along(w), list(b = c(0, 1e6)))
	)
	for (case in cases) {
		inf = case[[1L]]$new(hardened_rejection_design(case[[2L]], case[[3L]]), model_formula = ~1)
		priv = inf$.__enclos_env__$private
		bad_fit = case[[4L]]
		unlockBinding("fit_with_hardened_qr_column_dropping", priv)
		priv$fit_with_hardened_qr_column_dropping = function(X_full, ...) {
			list(fit = bad_fit, X = X_full, keep = seq_len(ncol(X_full)), fit_accepted = FALSE)
		}
		expect_true(is.na(suppressWarnings(inf$compute_estimate())), info = case[[1L]]$classname)
		expect_true(inf$is_nonestimable("estimate"), info = case[[1L]]$classname)
	}
})

test_that("KK survival models refuse rejected coefficients and retain estimates with unusable variance", {
	n = 16L
	des = DesignFixedBinaryMatch$new(n = n, response_type = "survival", seed = 12L)
	des$add_all_subjects_to_experiment(data.frame(x = seq_len(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(seq_len(n))
	for (gen in list(InferenceSurvivalKKStratCoxPHOneLik, InferenceSurvivalKKLWACoxPHOneLik,
			InferenceSurvivalGLMMWeibullFrailtyNormalOneLik)) {
		for (beta in c(.5, 1e6)) {
			inf = gen$new(des, model_formula = ~1)
			priv = inf$.__enclos_env__$private
			unlockBinding("fit_with_hardened_qr_column_dropping", priv)
			priv$fit_with_hardened_qr_column_dropping = function(X_full, ...) {
				fit = list(b = beta, coefficients = beta, converged = TRUE, vcov = matrix(1e12), ssq_b_T = 1e12)
				list(fit = fit, X = X_full, keep = seq_len(ncol(X_full)), fit_accepted = FALSE)
			}
			priv$shared_combined_likelihood()
			expect_identical(as.numeric(priv$cached_values$beta_hat_T), if (beta == .5) .5 else NA_real_,
				info = gen$classname)
			expect_true(is.na(priv$cached_values$s_beta_hat_T), info = gen$classname)
		}
	}
})
