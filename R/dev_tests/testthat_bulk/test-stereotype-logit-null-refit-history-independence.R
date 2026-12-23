library(testthat)
library(EDI)

# TODO-175 (release_v1_0_5.md, fixed 2026-11-07): InferenceOrdinalStereotypeLogitRegr's score / LR
# p-value at a given delta depended on which deltas had been evaluated before on the same object.
# Each delta-constrained null refit warm-started from the previous one (memoized warm cache), and the
# constrained profile has a branch per sign of beta_T, so the chain could stay on the wrong branch. Since
# the fix fit_null() ignores the carried start and uses deterministic, data-only starts (nudged full fit,
# cold, adjacent-category two-stage start, multistart offsets), so a p-value is a function of
# (data, delta) only.
#
# Data: the calibration fast tier's ordinal null replicate 1 at n = 200 (DesignFixedBernoulli, two
# covariates, cumulative-logit y, no treatment effect), rebuilt inline. Before the fix, on this data,
# the score p at delta = -0.7 / -0.6 after a grid scan was 0.121 / 0.205 vs 0.151 / 0.272 on a fresh
# object (LR 0.064 / 0.108 vs 0.049 / 0.081).

stereotype_null_rep <- function(rep = 1L, n = 200L, model_formula = ~ .) {
	set.seed(1e6 * 5 + 7L * n + rep)
	X <- data.frame(x1 = stats::rnorm(n), x2 = stats::rbinom(n, 1L, 0.5))
	des <- DesignFixedBernoulli$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	lat <- 0.5 * X$x1 + 0.5 * X$x2 + stats::rlogis(n)
	des$add_all_subject_responses(factor(cut(lat, c(-Inf, -1, 0, 1, Inf), labels = FALSE), levels = 1:4, ordered = TRUE))
	inf <- InferenceOrdinalStereotypeLogitRegr$new(des, model_formula = model_formula, verbose = FALSE)
	inf$num_cores <- 1L
	inf
}

test_that("score and LR p-values on one object after a grid scan equal those of a fresh object", {
	skip_on_cran()
	grid <- c(-1.5, -1, -0.8, -0.7, -0.6, -0.4, 0, 0.4, 1)
	probe <- c(-0.7, -0.6)
	for (method in c("compute_score_two_sided_pval", "compute_lik_ratio_two_sided_pval")) {
		chained <- stereotype_null_rep()
		chained$compute_estimate()
		invisible(vapply(grid, function(d) suppressWarnings(edi_test_removed_method(chained, method)(delta = d)), numeric(1)))
		p_chained <- vapply(probe, function(d) suppressWarnings(edi_test_removed_method(chained, method)(delta = d)), numeric(1))
		p_fresh <- vapply(probe, function(d) {
			fresh <- stereotype_null_rep()
			fresh$compute_estimate()
			suppressWarnings(edi_test_removed_method(fresh, method)(delta = d))
		}, numeric(1))
		expect_true(all(is.finite(p_fresh)), info = method)
		expect_identical(p_chained, p_fresh, info = method)
	}
})

test_that("the LR confidence interval is the inversion of the class's own LR test", {
	skip_on_cran()
	inf <- stereotype_null_rep()
	ci <- suppressWarnings(inf$compute_ci(procedure = edi_asymp(test = "lik_ratio")))
	expect_true(all(is.finite(ci)))
	for (end in ci) {
		fresh <- stereotype_null_rep()
		fresh$compute_estimate()
		expect_equal(suppressWarnings(edi_result_strip(fresh$compute_pval(delta = end, procedure = edi_asymp(test = "lik_ratio")))), 0.05, tolerance = 0.005)
	}
})

# docs-claims audit, finding docs-claims-d7b766030: Wald / score / gradient / LR availability,
# the treatment-only non-estimable reason when every covariate is dropped, and the Monte-Carlo
# Bartlett-corrected LR p-value.
stereotype_small_fixture <- function(seed = 1L, n = 120L) {
	set.seed(seed)
	trt <- rep(0:1, n / 2L)
	x1 <- rnorm(n)
	y <- as.integer(cut(qlogis(runif(n)) + 0.8 * trt + 0.5 * x1, c(-Inf, -1, 0, 1, Inf)))
	des <- DesignFixedBernoulli$new(n = n, response_type = "ordinal", verbose = FALSE)
	# xdup is an exact copy of the treatment column, so rank-deficiency dropping removes it.
	des$add_all_subjects_to_experiment(data.frame(x1 = x1, xdup = trt))
	des$overwrite_all_subject_assignments(trt)
	des$add_all_subject_responses(y)
	des
}

test_that("converged stereotype fit advertises wald/score/gradient/lik_ratio and returns valid gradient and Wald p-values", {
	skip_on_cran()
	inf <- InferenceOrdinalStereotypeLogitRegr$new(stereotype_small_fixture(11L), model_formula = ~ x1, verbose = FALSE)
	inf$num_cores <- 1L
	expect_true(is.finite(inf$compute_estimate()))
	expect_true(all(c("wald", "score", "gradient", "lik_ratio") %in% edi_test_removed_method(inf, "get_supported_testing_types")()))
	for (pv in c(inf$compute_pval(delta = 0, procedure = edi_asymp(test = "gradient")), inf$compute_pval(delta = 0, procedure = edi_wald()))) {
		expect_true(is.finite(pv) && pv >= 0 && pv <= 1)
	}
})

test_that("with 3+ categories a fit whose only covariate is dropped (collinear with treatment) is non-estimable as treatment-only", {
	skip_on_cran()
	inf <- InferenceOrdinalStereotypeLogitRegr$new(stereotype_small_fixture(1L), model_formula = ~ xdup, verbose = FALSE)
	expect_warning(est <- inf$compute_estimate(), class = "edi_estimate_unavailable_warning")
	expect_true(is.na(est))
	expect_true(inf$is_nonestimable())
	expect_identical(inf$.__enclos_env__$private$cached_values$nonestimable_reason,
		"stereotype_treatment_only_fit_not_identified")
})

test_that("compute_lik_ratio_bartlett_two_sided_pval() returns a valid p-value on a covariate-adjusted stereotype fit", {
	skip_on_cran()
	inf <- InferenceOrdinalStereotypeLogitRegr$new(stereotype_small_fixture(11L), model_formula = ~ x1, verbose = FALSE)
	inf$num_cores <- 1L
	expect_true(is.finite(inf$compute_estimate()))
	inf$set_seed(5L)
	pv <- inf$compute_pval(delta = 0, procedure = edi_asymp(test = "lik_ratio_bartlett", B = 9))
	expect_true(is.finite(pv) && pv >= 0 && pv <= 1)
})


test_that("a cached treatment-only failure explains every unavailable public result", {
	inf <- InferenceOrdinalStereotypeLogitRegr$new(stereotype_small_fixture(), model_formula = ~1)
	calls <- list(
		inf$compute_estimate,
		edi_test_removed_method(inf, "compute_asymp_two_sided_pval"),
		edi_test_removed_method(inf, "compute_asymp_confidence_interval"),
		# the refit statistic: the score statistic (the default since DECISION-v1.1.0-TODO-300w (c)) needs only the
		# null fit, so it does not hit the treatment-only failure
		function() edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 19, statistic = "estimate"), control = edi_control(show_progress = FALSE)))
	)
	for (call in calls) {
		expect_warning(out <- call(), "stereotype_treatment_only_fit_not_identified",
			class = "edi_estimate_unavailable_warning")
		expect_true(all(is.na(out)))
	}
})
