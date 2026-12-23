library(testthat)
library(EDI)

# InferenceSurvivalWeibullRegr under left-/interval-censored data (has_general_censoring = TRUE): four operations
# that assume ordinary right-censoring internals explicitly refuse to run rather than silently misbehaving --
# compute_estimate_with_bootstrap_weights() (weighted_weibull_bootstrap_surrogate_fit() assumes right-censoring),
# compute_bayesian_bootstrap_two_sided_pval() (same reason), compute_lik_ratio_bartlett_approx_two_sided_pval()
# (its parametric-bootstrap null simulator only knows how to re-censor against a single right-censoring
# threshold), and (until the v1.0.6-TODO-95 follow-up lifted it) compute_rand_two_sided_pval() with a nonzero
# null shift, which now runs and shifts y_L / y_R with y. None of these four guards -- all reached only past a constant-weights
# short-circuit or other setup -- had a test calling them; existing general-censoring coverage for this class
# only exercises the ordinary estimate/asymp CI dispatch.

ic_fx <- function(seed = 3L, n = 60L) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	yL <- runif(n, 0, 3); yR <- yL + runif(n, 0.5, 3)
	des$add_all_subject_responses(ys = rep(NA_real_, n), y_Ls = yL, y_Rs = yR)
	des
}

rc_fx <- function(seed = 1L, n = 40L) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	w <- des$get_w(); des$add_all_subject_responses(rexp(n, exp(0.3 * w)))
	des
}

mixed_general_censoring_fx <- function(seed = 11L, n = 60L) {
	stopifnot(n %% 4L == 0L)
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	time <- rexp(n, rate = exp(0.3 * w))
	type <- rep(c("exact", "right", "left", "interval"), length.out = n)
	ys <- rep(NA_real_, n)
	y_Ls <- rep(NA_real_, n)
	y_Rs <- rep(NA_real_, n)
	ys[type == "exact"] <- time[type == "exact"]
	y_Ls[type == "right"] <- time[type == "right"]
	y_Rs[type == "right"] <- Inf
	y_Ls[type == "left"] <- 0
	y_Rs[type == "left"] <- time[type == "left"]
	y_Ls[type == "interval"] <- time[type == "interval"]
	y_Rs[type == "interval"] <- time[type == "interval"] + rexp(sum(type == "interval"))
	des$add_all_subject_responses(ys = ys, y_Ls = y_Ls, y_Rs = y_Rs)
	des
}

test_that("general censoring rejects compute_estimate_with_bootstrap_weights() for genuinely non-constant weights (a constant-weights call short-circuits to the ordinary estimate first)", {
	des <- ic_fx()
	inf <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	p <- inf$.__enclos_env__$private
	expect_true(p$has_general_censoring)
	p$current_bayesian_bootstrap_context <- p$build_bayesian_bootstrap_context()
	set.seed(9); wt <- runif(des$get_n(), 0.5, 2)
	expect_error(
		inf$compute_estimate_with_bootstrap_weights(wt),
		"Bayesian-bootstrap weighted re-estimation is not yet supported for left-/interval-censored"
	)
	inf2 <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	p2 <- inf2$.__enclos_env__$private
	p2$current_bayesian_bootstrap_context <- p2$build_bayesian_bootstrap_context()
	est <- inf2$compute_estimate_with_bootstrap_weights(rep(1, des$get_n()))              # constant: no error
	expect_true(is.finite(est))
})

test_that("general censoring rejects compute_bayesian_bootstrap_two_sided_pval()", {
	des <- ic_fx()
	inf <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	expect_error(
		inf$compute_pval(delta = 0, procedure = edi_bootstrap(weights = "bayesian", B = 10), control = edi_control(show_progress = FALSE)),
		"Bayesian bootstrap is not yet supported for left-/interval-censored survival data"
	)
})

test_that("general censoring rejects compute_lik_ratio_bartlett_approx_two_sided_pval()", {
	des <- ic_fx()
	inf <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	expect_error(
		inf$compute_pval(delta = 0, procedure = edi_asymp(test = "lik_ratio_bartlett_approx", B = 10)),
		"Parametric-bootstrap likelihood-ratio calibration \\(Bartlett correction\\) is not yet supported for left-/interval-censored"
	)
})

test_that("general censoring rejects parametric-bootstrap LR p-values and confidence intervals", {
	des <- ic_fx(seed = 5L, n = 18L)
	inf <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	expect_error(
		inf$compute_pval(procedure = edi_param_bootstrap(B = 1L), control = edi_control(min_number_usable_samples = 1L)),
		"Parametric-bootstrap LR calibration is not yet supported for left-/interval-censored survival data"
	)
	expect_error(
		# B = 39: v1.1.0-TODO-299 Phase 4 review fix (6) refuses an LR param-bootstrap CI with B < 2 / alpha - 1 before
		# the general-censoring guard is reached.
		inf$compute_ci(procedure = edi_param_bootstrap(B = 39L), control = edi_control(min_number_usable_samples = 1L, numerics = edi_numerics(max_root_iterations = 0L))),
		"Parametric-bootstrap LR calibration is not yet supported for left-/interval-censored survival data"
	)
})

# v1.0.6-TODO-95 follow-up (owner decision 2026-11-18): the nonzero-delta refusal was lifted; the
# null shift now moves y_L / y_R with y (test-rand-test-and-ci-shift-censoring-bounds-under-null.R).
test_that("general censoring runs compute_rand_two_sided_pval() at a nonzero delta as well as at delta = 0", {
	des <- ic_fx()
	inf <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	expect_true(is.finite(inf$compute_pval(delta = 0.3, procedure = edi_randomization(r = 15), control = edi_control(show_progress = FALSE))))
	inf2 <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	pv0 <- inf2$compute_pval(delta = 0, procedure = edi_randomization(r = 15), control = edi_control(show_progress = FALSE))
	expect_true(is.finite(pv0))
})

test_that("left/interval-censoring randomization at a nonzero delta runs with assertions disabled", {
	asserts_on_entry <- EDI:::should_run_asserts()
	on.exit(EDI::toggle_asserts(asserts_on_entry), add = TRUE)
	EDI::toggle_asserts(FALSE)

	des <- mixed_general_censoring_fx()
	expect_true(des$has_general_censoring())
	generators <- list(
		Cox = InferenceSurvivalCoxPHRegr,
		Gehan = InferenceSurvivalGehanWilcox,
		KMDiff = InferenceSurvivalKMDiff,
		LogRank = InferenceSurvivalLogRank,
		RMST = InferenceSurvivalRestrictedMeanDiff,
		Weibull = InferenceSurvivalWeibullRegr
	)
	for (method_name in names(generators)) {
		generator <- generators[[method_name]]
		inf <- generator$new(des, verbose = FALSE)
		inf$num_cores <- 1L
		inf$set_seed(1L)
		pv <- inf$compute_pval(delta = 0.3, procedure = edi_randomization(r = 15L), control = edi_control(show_progress = FALSE))
		expect_true(is.finite(pv) && pv >= 0 && pv <= 1, info = method_name)
	}
	weibull <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	weibull$num_cores <- 1L
	weibull$set_seed(1L)
	ci <- suppressMessages(weibull$compute_ci(procedure = edi_randomization(r = 40L), control = edi_control(show_progress = FALSE)))
	expect_length(ci, 2L)
	expect_true(all(is.finite(ci)) && ci[1L] < ci[2L])
	right_censored <- InferenceSurvivalLogRank$new(rc_fx(seed = 12L, n = 18L), verbose = FALSE)
	expect_true(is.finite(right_censored$compute_pval(delta = 0.3, procedure = edi_randomization(r = 15L), control = edi_control(show_progress = FALSE))))
})

test_that("none of the four guards fire on an ordinary right-censored design", {
	des <- rc_fx()
	inf1 <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	expect_false(inf1$.__enclos_env__$private$has_general_censoring)

	p1 <- inf1$.__enclos_env__$private
	p1$current_bayesian_bootstrap_context <- p1$build_bayesian_bootstrap_context()
	set.seed(2); wt <- runif(des$get_n(), 0.5, 2)
	expect_true(is.finite(inf1$compute_estimate_with_bootstrap_weights(wt)))

	inf2 <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	expect_true(is.finite(inf2$compute_pval(delta = 0, procedure = edi_bootstrap(weights = "bayesian", B = 15), control = edi_control(show_progress = FALSE))))

	inf3 <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	expect_true(is.finite(inf3$compute_pval(delta = 0, procedure = edi_asymp(test = "lik_ratio_bartlett_approx", B = 15))))

	inf4 <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	expect_true(is.finite(inf4$compute_pval(delta = 0.3, procedure = edi_randomization(r = 15), control = edi_control(show_progress = FALSE))))
	inf5 <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	expect_true(is.finite(inf5$compute_pval(procedure = edi_param_bootstrap(B = 5L), control = edi_control(show_progress = FALSE))))
})
