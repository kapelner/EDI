library(testthat)
library(EDI)

# v1.1.0-TODO-300, DECISION-v1.1.0-TODO-300w (c): edi_randomization(statistic = "auto") resolves to the score
# statistic wherever that verb's score path runs for the call, and to the class's refit statistic ("estimate" /
# "class_statistic") everywhere else (edi_unified_score_statistic_by_default()). Checked here: auto is "score" for a
# continuous class (p-value and CI) and a count class (p-value, CI, delta != 0); the fallbacks give the refit
# statistic (hurdle CI, Cox at delta != 0, KK21 replay at delta != 0, stereotype one-sided, type = "Zhang" on an
# incidence class, a class with no score hook); the resolved statistic is in the result's procedure; and repeated calls
# on one object at delta = 0, delta != 0, delta = 0 each resolve on their own delta (the validation cache key).

default_stat_r <- 49L
default_stat_n <- 40L

default_stat_design <- function(response_type, gen_y, seed = 1L, n = default_stat_n) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = response_type, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n), x2 = rnorm(n)))
	des$assign_w_to_all_subjects()
	gen_y(des, des$get_w())
	des
}

default_stat_continuous <- function(seed = 1L) default_stat_design("continuous",
	function(des, w) des$add_all_subject_responses(0.5 * w + rnorm(length(w))), seed)
default_stat_count <- function(seed = 2L) default_stat_design("count",
	function(des, w) des$add_all_subject_responses(rpois(length(w), exp(0.6 + 0.3 * w))), seed)
default_stat_incidence <- function(seed = 3L) default_stat_design("incidence",
	function(des, w) des$add_all_subject_responses(rbinom(length(w), 1, plogis(-0.2 + 0.8 * w))), seed)
default_stat_ordinal <- function(seed = 4L) default_stat_design("ordinal",
	function(des, w) des$add_all_subject_responses(sample(1:4, length(w), replace = TRUE)), seed)
default_stat_survival <- function(seed = 5L) default_stat_design("survival", function(des, w) {
	t <- stats::rexp(length(w), 1 / (1 + 0.5 * w))
	cz <- stats::rexp(length(w), 0.3)
	y <- pmin(t, cz); d <- t <= cz
	des$add_all_subject_responses(ys = ifelse(d, y, NA_real_), y_Ls = ifelse(d, NA_real_, y), y_Rs = ifelse(d, NA_real_, Inf))
}, seed)

default_stat_kk21_replay <- function(seed = 6L, n = default_stat_n) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK21$new(response_type = "continuous", n = n, verbose = FALSE,
		condition_on_ws_for_rand_tests = FALSE)
	X <- data.frame(x = rnorm(n))
	y <- 0.5 * X$x + rnorm(n)
	for (t in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
		EDI:::add_bounded_response_to_design(des, t, list(y = y[t], y_L = NA, y_R = NA))
	}
	des
}

quiet <- edi_control(show_progress = FALSE)

# The statistic the call resolved (and ran) with, read from the result's procedure.
resolved_statistic <- function(res) procedure_used(res)$args$statistic

auto_pval <- function(inf, delta = 0, ...) {
	inf$compute_pval(delta = delta, procedure = edi_randomization(r = default_stat_r, seed = 1L), control = quiet, ...)
}
auto_ci <- function(inf) {
	inf$compute_ci(procedure = edi_randomization(r = default_stat_r, seed = 1L), control = quiet)
}

refit_statistic <- function(inf) EDI:::edi_unified_randomization_statistic(inf)

test_that("statistic = \"auto\" resolves to the score statistic for a continuous class's p-value and CI", {
	skip_on_cran()
	inf <- InferenceContinOLS$new(default_stat_continuous(), verbose = FALSE)
	p <- auto_pval(inf)
	expect_identical(resolved_statistic(p), "score")
	expect_true(is.finite(as.numeric(p)) && as.numeric(p) > 0 && as.numeric(p) <= 1)
	# the default is the score p-value itself, not just its label
	p_score <- inf$compute_pval(procedure = edi_randomization(r = default_stat_r, seed = 1L, statistic = "score"), control = quiet)
	expect_equal(as.numeric(p), as.numeric(p_score))
	ci <- auto_ci(inf)
	expect_identical(resolved_statistic(ci), "score")
	expect_true(all(is.finite(as.numeric(ci))) && as.numeric(ci)[1] < as.numeric(ci)[2])
})

test_that("statistic = \"auto\" resolves to the score statistic for a count class's p-value, CI and delta != 0", {
	skip_on_cran()
	inf <- InferenceCountPoisson$new(default_stat_count(), verbose = FALSE)
	p <- auto_pval(inf)
	expect_identical(resolved_statistic(p), "score")
	expect_true(is.finite(as.numeric(p)))
	p_shift <- auto_pval(inf, delta = 0.2)
	expect_identical(resolved_statistic(p_shift), "score")
	expect_true(is.finite(as.numeric(p_shift)))
	ci <- auto_ci(inf)
	expect_identical(resolved_statistic(ci), "score")
	expect_true(all(is.finite(as.numeric(ci))))
})

test_that("the hurdle class gets the score p-value and the refit CI (DECISION-v1.1.0-TODO-300v)", {
	skip_on_cran()
	des <- default_stat_count()
	inf <- InferenceCountHurdlePoisson$new(des, verbose = FALSE)
	expect_identical(resolved_statistic(auto_pval(inf)), "score")
	ci <- auto_ci(inf)
	expect_identical(resolved_statistic(ci), "estimate")
	expect_true(all(is.finite(as.numeric(ci))))
})

test_that("Cox at delta != 0 falls back to the refit statistic (its score hook does not take delta)", {
	skip_on_cran()
	inf <- InferenceSurvivalCoxPHRegr$new(default_stat_survival(), verbose = FALSE)
	skip_if(EDI:::rand_score_hook_takes_delta(inf$.__enclos_env__$private), "the Cox score hook now takes delta")
	expect_identical(resolved_statistic(auto_pval(inf)), "score")
	expect_identical(resolved_statistic(auto_pval(inf, delta = 0.3)), refit_statistic(inf))
})

test_that("KK21 replay falls back to the refit statistic at delta != 0 and scores at delta = 0", {
	skip_on_cran()
	inf <- InferenceContinKKOLSOneLik$new(default_stat_kk21_replay(), verbose = FALSE)
	expect_identical(resolved_statistic(auto_pval(inf)), "score")
	expect_identical(resolved_statistic(auto_pval(inf, delta = 0.3)), refit_statistic(inf))
})

test_that("the stereotype class's one-sided p-value falls back to the refit statistic", {
	skip_on_cran()
	inf <- InferenceOrdinalStereotypeLogitRegr$new(default_stat_ordinal(), verbose = FALSE)
	expect_identical(resolved_statistic(auto_pval(inf)), "score")
	p <- auto_pval(inf, alternative = "greater")
	expect_identical(resolved_statistic(p), refit_statistic(inf))
})

test_that("type = \"Zhang\" on an incidence class keeps the refit statistic", {
	skip_on_cran()
	inf <- InferenceIncidLogRegr$new(default_stat_incidence(), verbose = FALSE)
	expect_identical(resolved_statistic(auto_pval(inf)), "score")
	p <- inf$compute_pval(procedure = edi_randomization(type = "Zhang"), control = quiet)
	expect_identical(resolved_statistic(p), refit_statistic(inf))
})

test_that("a class with no score hook keeps the refit statistic", {
	skip_on_cran()
	inf <- InferenceAllSimpleMeanDiffPooledVar$new(default_stat_continuous(), verbose = FALSE)
	expect_false(is.function(inf$.__enclos_env__$private$rand_score_residuals))
	expect_identical(resolved_statistic(auto_pval(inf)), refit_statistic(inf))
	expect_identical(resolved_statistic(auto_ci(inf)), refit_statistic(inf))
})

test_that("repeated calls at delta = 0, delta != 0, delta = 0 on one object each resolve on their own delta", {
	skip_on_cran()
	inf <- InferenceContinKKOLSOneLik$new(default_stat_kk21_replay(), verbose = FALSE)
	p0 <- auto_pval(inf)
	p1 <- auto_pval(inf, delta = 0.3)
	p2 <- auto_pval(inf)
	expect_identical(resolved_statistic(p0), "score")
	expect_identical(resolved_statistic(p1), refit_statistic(inf))
	expect_identical(resolved_statistic(p2), "score")
	expect_equal(as.numeric(p2), as.numeric(p0))
})

test_that("supplied draws: a plain assignment matrix scores, draws carrying their own pairings fall back", {
	skip_on_cran()
	des <- default_stat_continuous()
	inf <- InferenceContinOLS$new(des, verbose = FALSE)
	set.seed(7)
	w_mat <- replicate(default_stat_r, sample(des$get_w()))
	# the auto rule once indexed a matrix by name here (subscript out of bounds)
	p <- inf$compute_pval(procedure = edi_randomization(r = default_stat_r, permutations = w_mat), control = quiet)
	expect_identical(resolved_statistic(p), "score")
	expect_true(is.finite(as.numeric(p)))
	paired <- list(w_mat = w_mat, m_mat = matrix(rep(seq_len(default_stat_n / 2), each = 2L), default_stat_n, default_stat_r))
	expect_identical(EDI:::edi_validate_call("pval", inf, list(procedure = edi_randomization(r = default_stat_r,
		permutations = paired)))$spec$args$statistic, refit_statistic(inf))
})

test_that("score hooks that refuse the data fall back: Cox with interval censoring, KK quantile pairs at tau != 0.5", {
	skip_on_cran()
	set.seed(2)
	n <- 20L
	des <- DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_one_subject_response(1L, y_L = 1, y_R = 2)
	for (i in 2:n) des$add_one_subject_response(i, y = i + 0.5)
	cox <- InferenceSurvivalCoxPHRegr$new(des, verbose = FALSE)
	p <- auto_pval(cox)
	expect_identical(resolved_statistic(p), refit_statistic(cox))
	expect_true(is.finite(as.numeric(p)))

	set.seed(8)
	kk_design <- function(lambda = NULL) {
		kk <- DesignSeqOneByOneKK14$new(response_type = "continuous", n = default_stat_n, lambda = lambda, verbose = FALSE)
		X <- data.frame(x = rnorm(default_stat_n))
		for (i in seq_len(default_stat_n)) kk$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		kk$add_all_subject_responses(0.5 * X$x + rnorm(default_stat_n))
		kk
	}
	kk <- kk_design()
	# v1.0.7-TODO-286: tau != 0.5 needs a design without matched pairs (a tiny lambda forms none)
	reservoir_only <- kk_design(lambda = 1e-6)
	expect_false(any(reservoir_only$.__enclos_env__$private$m > 0, na.rm = TRUE))
	q25 <- InferenceContinKKQuantileRegrOneLik$new(reservoir_only, tau = 0.25, verbose = FALSE)
	expect_identical(resolved_statistic(auto_pval(q25)), refit_statistic(q25))
	q50 <- InferenceContinKKQuantileRegrOneLik$new(kk, tau = 0.5, verbose = FALSE)
	expect_identical(resolved_statistic(auto_pval(q50)), "score")
})
