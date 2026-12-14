library(testthat)
library(EDI)

# InferenceSurvivalKMDiff under left-/interval-censored data (has_general_censoring = TRUE): two convenience
# methods explicitly refuse to run rather than silently misusing right-censoring-only machinery --
# compute_estimate_with_bootstrap_weights() (enabled since DECISION-v1.2.0-TODO-282d, see below) and
# compute_asymp_log_rank_two_sided_pval_for_treatment_effect() (survival::survdiff() assumes ordinary
# right-censoring; interval-censored log-rank inference should go through InferenceSurvivalLogRank instead,
# which dispatches through interval::ictest()). Existing general-censoring coverage for this class
# (test-km-rmst-general-censoring.R) only exercises compute_estimate()/compute_asymp_two_sided_pval() under
# general censoring -- neither rejection guard had a test calling it.

ic_fx <- function(seed = 3006L, n = 60L) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	yL <- runif(n, 0, 3); yR <- yL + runif(n, 0.5, 3)
	des$add_all_subject_responses(ys = rep(NA_real_, n), y_Ls = yL, y_Rs = yR)
	des
}

# DECISION-v1.2.0-TODO-282d: compute_estimate_with_bootstrap_weights() is no longer rejected under
# general censoring; it refits the weighted Turnbull NPMLE, so unit weights give compute_estimate().
test_that("under general censoring, compute_estimate_with_bootstrap_weights() with unit weights equals compute_estimate()", {
	skip_if_no_turnbull_native()
	des <- ic_fx()
	inf <- InferenceSurvivalKMDiff$new(des, verbose = FALSE)
	expect_true(inf$.__enclos_env__$private$has_general_censoring)
	est <- InferenceSurvivalKMDiff$new(des, verbose = FALSE)$compute_estimate()
	p <- inf$.__enclos_env__$private
	p$current_bayesian_bootstrap_context <- p$build_bayesian_bootstrap_context()
	expect_identical(inf$compute_estimate_with_bootstrap_weights(rep(1, des$get_n())), est)
	set.seed(1)
	wb <- inf$compute_estimate_with_bootstrap_weights(rexp(des$get_n()))
	expect_true(is.numeric(wb) && length(wb) == 1L)
})

test_that("under general censoring, compute_asymp_log_rank_two_sided_pval_for_treatment_effect() is rejected, naming InferenceSurvivalLogRank as the alternative", {
	des <- ic_fx()
	inf <- InferenceSurvivalKMDiff$new(des, verbose = FALSE)
	expect_error(
		inf$compute_pval(delta = 0, procedure = edi_asymp(test = "log_rank")),
		"InferenceSurvivalLogRank"
	)
	expect_error(
		inf$compute_pval(delta = 0, procedure = edi_asymp(test = "log_rank")),
		"The log-rank p-value convenience method is not supported for left-/interval-censored"
	)
})

test_that("the nonzero-delta guard is checked before the general-censoring guard: a nonzero delta gives the delta message even under general censoring", {
	des <- ic_fx()
	inf <- InferenceSurvivalKMDiff$new(des, verbose = FALSE)
	expect_error(
		inf$compute_pval(delta = 0.5, procedure = edi_asymp(test = "log_rank")),
		# v1.1.0-TODO-299: the verb refuses a nonzero delta through the registry (EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED)
		"does not support the log-rank test at a nonzero delta", fixed = TRUE
	)
})

test_that("on an ordinary right-censored design, neither guard fires: compute_asymp_log_rank_two_sided_pval_for_treatment_effect matches an independent survival::survdiff() reference", {
	set.seed(1); n <- 40L
	des <- DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	des$add_all_subject_responses(rexp(n, exp(0.3 * w)))
	inf <- InferenceSurvivalKMDiff$new(des, verbose = FALSE)
	expect_false(inf$.__enclos_env__$private$has_general_censoring)
	pv <- edi_result_strip(inf$compute_pval(delta = 0, procedure = edi_asymp(test = "log_rank")))
	ref <- survival::survdiff(survival::Surv(des$get_y(), des$get_effective_dead()) ~ w)
	ref_pv <- 1 - pchisq(ref$chisq, 1)
	expect_equal(pv, ref_pv, tolerance = 1e-8)
	expect_error(inf$compute_pval(delta = 0.3, procedure = edi_asymp(test = "log_rank")), "does not support the log-rank test at a nonzero delta", fixed = TRUE)

	p <- inf$.__enclos_env__$private
	p$current_bayesian_bootstrap_context <- p$build_bayesian_bootstrap_context()
	wt <- rep(1, n)
	expect_true(is.finite(inf$compute_estimate_with_bootstrap_weights(wt)))                  # not rejected here
})
