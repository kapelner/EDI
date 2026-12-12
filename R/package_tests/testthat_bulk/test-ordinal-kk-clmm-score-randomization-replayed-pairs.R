library(testthat)
library(EDI)

# v1.1.0-TODO-296: the KK CLMM score randomization statistic (compute_rand_two_sided_pval(type = "score")) takes
# its per-unit scores from the observed pairing, so it is exact only while those scores do not depend on the realized
# assignment. It refuses (classed edi_unsupported_procedure warning, NA) on a KK21stepwise replay design
# (condition_on_ws_for_rand_tests = FALSE; its weights regress on w), before drawing, and when supplied permutations
# carry their own pairings (an m_mat, or draws with m_vec) on a design that does not replay. On a KK21 replay design it
# runs at delta = 0 (DECISION-v1.0.7-TODO-229, amending DECISION-v1.1.0-TODO-300e): KK21's pairs never depend on w, so
# it scores the observed pairs against the replays' assignments and ignores the replays' own pairings. KK14 is
# unaffected.

ordinal_y <- function(eta) {
	cp <- sapply(c(-1, 0, 1), function(t) plogis(t - eta))
	1L + rowSums(runif(length(eta)) > cp)
}

kk14_design <- function(seed, n = 60L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(response_type = "ordinal", n = n, verbose = FALSE)
	X <- data.frame(x = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	des$add_all_subject_responses(ordinal_y(0.4 * X$x))
	des
}

kk21_design <- function(seed, condition_on_ws, n = 60L, ctor = DesignSeqOneByOneKK21) {
	set.seed(seed)
	des <- ctor$new(response_type = "ordinal", n = n, verbose = FALSE,
		condition_on_ws_for_rand_tests = condition_on_ws)
	X <- data.frame(x = rnorm(n))
	y <- ordinal_y(0.4 * X$x)
	for (t in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
		EDI:::add_bounded_response_to_design(des, t, list(y = y[t], y_L = NA, y_R = NA))
	}
	des
}

expect_score_refused <- function(expr) {
	w <- NULL
	p <- withCallingHandlers(expr, edi_unsupported_procedure = function(cond) {
		w <<- cond
		invokeRestart("muffleWarning")
	})
	expect_true(is.na(p))
	expect_s3_class(w, "edi_unsupported_procedure")
	expect_identical(w$reason, "kk_clmm_score_rand_requires_fixed_pairs")
}

test_that("a replaying KK21stepwise design refuses the score statistic before drawing", {
	inf <- InferenceOrdinalKKCLMM$new(kk21_design(1, condition_on_ws = FALSE, ctor = DesignSeqOneByOneKK21stepwise), verbose = FALSE)
	inf$set_seed(3)
	priv <- inf$.__enclos_env__$private
	draws_made <- 0L
	orig <- priv$generate_permutations
	unlockBinding("generate_permutations", priv)
	priv$generate_permutations <- function(r) { draws_made <<- draws_made + 1L; orig(r) }
	expect_score_refused(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 51, statistic = "score"), control = edi_control(show_progress = FALSE))))
	expect_identical(draws_made, 0L)
})

test_that("a replaying KK21 design runs the score statistic at delta = 0 on the observed pairs (DECISION-v1.0.7-TODO-229)", {
	des <- kk21_design(1, condition_on_ws = FALSE)
	inf <- InferenceOrdinalKKCLMM$new(des, verbose = FALSE)
	inf$set_seed(3)
	w <- NULL
	p <- withCallingHandlers(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 51, statistic = "score"),
		control = edi_control(show_progress = FALSE))), edi_unsupported_procedure = function(cond) {
			w <<- cond
			invokeRestart("muffleWarning")
		})
	expect_null(w)
	expect_true(is.finite(p) && p > 0 && p <= 1)
	# the replays' own pairings are ignored: the same draws with or without their m_mat give the same p-value
	priv <- inf$.__enclos_env__$private
	perms <- priv$generate_permutations(51L)
	expect_false(is.null(perms$m_mat))
	r <- as.numeric(priv$rand_score_residuals())
	t0s <- as.numeric(crossprod(perms$w_mat, r)); t <- sum(priv$w * r)
	tol <- EDI:::rand_tie_tolerance(t0s, t)
	ref <- min(1, 2 * (1 + min(sum(t0s >= t - tol), sum(t0s <= t + tol))) / (1 + length(t0s)))
	expect_identical(p, ref)
	p_with_pairs <- edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 51, statistic = "score",
		permutations = list(w_mat = perms$w_mat, m_mat = perms$m_mat)), control = edi_control(show_progress = FALSE)))
	expect_identical(p_with_pairs, ref)
	# its score tests only delta = 0 (no shift null), and it offers no score CI: those refusals come first
	expect_error(inf$compute_pval(delta = 0.5, procedure = edi_randomization(r = 51, statistic = "score"),
		control = edi_control(show_progress = FALSE)))
	err <- tryCatch(inf$compute_ci(procedure = edi_randomization(r = 51, statistic = "score"),
		control = edi_control(show_progress = FALSE)), error = function(e) e)
	expect_s3_class(err, "error")
})

test_that("a KK21 design that keeps the observed pairs still runs the score statistic", {
	inf <- InferenceOrdinalKKCLMM$new(kk21_design(1, condition_on_ws = TRUE), verbose = FALSE)
	inf$set_seed(3)
	p <- inf$compute_pval(procedure = edi_randomization(r = 51, statistic = "score"), control = edi_control(show_progress = FALSE))
	expect_true(is.finite(p) && p > 0 && p <= 1)
})

test_that("supplied permutations carrying their own pairings are refused on a design that does not replay", {
	des <- kk14_design(2)
	inf <- InferenceOrdinalKKCLMM$new(des, verbose = FALSE)
	inf$set_seed(4)
	perms <- inf$.__enclos_env__$private$generate_permutations(31L)
	n <- length(des$get_w())
	m_obs <- as.integer(inf$.__enclos_env__$private$m[seq_len(n)])
	m_obs[is.na(m_obs)] <- 0L
	with_m_mat <- list(w_mat = perms$w_mat, m_mat = matrix(m_obs, nrow = n, ncol = ncol(perms$w_mat)))
	expect_score_refused(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 31, statistic = "score", permutations = with_m_mat), control = edi_control(show_progress = FALSE))))
	as_draws <- lapply(seq_len(ncol(perms$w_mat)), function(j) list(w = perms$w_mat[, j], m_vec = m_obs))
	expect_score_refused(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 31, statistic = "score", permutations = as_draws), control = edi_control(show_progress = FALSE))))
})

test_that("KK14 is unaffected: the score statistic runs on drawn and on supplied pair-free permutations", {
	des <- kk14_design(3)
	inf <- InferenceOrdinalKKCLMM$new(des, verbose = FALSE)
	inf$set_seed(6)
	p_drawn <- inf$compute_pval(procedure = edi_randomization(r = 51, statistic = "score"), control = edi_control(show_progress = FALSE))
	expect_true(is.finite(p_drawn) && p_drawn > 0 && p_drawn <= 1)
	perms <- inf$.__enclos_env__$private$generate_permutations(51L)
	p_supplied <- inf$compute_pval(procedure = edi_randomization(r = 51, statistic = "score", permutations = list(w_mat = perms$w_mat)), control = edi_control(show_progress = FALSE))
	expect_true(is.finite(p_supplied))
})
