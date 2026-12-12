library(testthat)
library(EDI)

# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-1): the score randomization statistic,
# compute_rand_two_sided_pval(type = "score") / edi_randomization(statistic = "score"), is one shared private method
# of the randomization abstract, private$compute_score_rand_pval(). A class supplies only the hook
# private$rand_score_residuals() (its null fit's per-unit scores). Checked here: the KK CLMM classes give the same
# p-value as the pre-v1.1.0-TODO-300 CLMM-only implementation (sum(w * r) against crossprod(w_mat, r), +1 rule) on
# supplied and on seeded draws; a class without the hook refuses with edi_unsupported_procedure, through the old
# method and the verb; any class with the hook gets the replayed-pairing refusal (v1.1.0-TODO-296; KK21stepwise replay and supplied pairings) and
# runs on KK21 replay at delta = 0 with the observed pairs (DECISION-v1.0.7-TODO-229: hand p-value, null size, pairs
# independent of w), the delta / transform
# refusals, the null-fit failure and its own cache key; the sequential-MC early stop (DECISION-v1.1.0-TODO-268 (b))
# engages when enabled at large r and not otherwise; the C++ per-unit scores sum to the kernel's total score.

ordinal_kk14 <- function(seed, n = 70L, effect = 0) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(response_type = "ordinal", n = n, verbose = FALSE)
	X <- data.frame(x = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	eta <- effect * des$get_w() + 0.4 * X$x
	cp <- sapply(c(-1, 0, 1), function(t) plogis(t - eta))
	des$add_all_subject_responses(1L + rowSums(runif(n) > cp))
	des
}

continuous_bernoulli <- function(seed, n = 60L, effect = 0) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(effect * des$get_w() + rnorm(n))
	des
}

continuous_kk21 <- function(seed, condition_on_ws, n = 50L, ctor = DesignSeqOneByOneKK21) {
	set.seed(seed)
	des <- ctor$new(response_type = "continuous", n = n, verbose = FALSE,
		condition_on_ws_for_rand_tests = condition_on_ws)
	X <- data.frame(x = rnorm(n))
	y <- 0.5 * X$x + rnorm(n)
	for (t in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
		EDI:::add_bounded_response_to_design(des, t, list(y = y[t], y_L = NA, y_R = NA))
	}
	des
}

# An inference object given a toy hook (replacing its own, if any): the centred responses (the OLS score for the
# treatment coefficient at the intercept-only null fit, up to sigma^2). Shows the shared method is not CLMM-specific.
with_toy_hook <- function(inf, scores = NULL) {
	priv <- inf$.__enclos_env__$private
	# InferenceContinOLS has its own hook since v1.1.0-TODO-300 TODO-3 (an R6 method: a locked binding).
	if (exists("rand_score_residuals", envir = priv, inherits = FALSE)) unlockBinding("rand_score_residuals", priv)
	priv$rand_score_residuals <- if (is.null(scores)) function() priv$y - mean(priv$y) else scores
	inf
}

hand_pval <- function(t0s, t, alternative = "two.sided") {
	tol <- EDI:::rand_tie_tolerance(t0s, t)
	ge <- sum(t0s >= t - tol); le <- sum(t0s <= t + tol); B <- length(t0s)
	switch(alternative, two.sided = min(1, 2 * (1 + min(ge, le)) / (1 + B)), greater = (1 + ge) / (1 + B), less = (1 + le) / (1 + B))
}

# The randomization null-distribution cache (keyed by cache key; see resampling_draw_contract()).
rand_cache <- function(inf) {
	inf$.__enclos_env__$private$cached_values[[EDI:::resampling_draw_contract("rand")$cache_name]]
}

capture_refusal <- function(expr) {
	w <- NULL
	p <- withCallingHandlers(expr, edi_unsupported_procedure = function(cond) {
		w <<- cond
		invokeRestart("muffleWarning")
	})
	list(p = p, w = w)
}

clmm_classes <- c("InferenceOrdinalKKCLMM", "InferenceOrdinalKKCLMMProbit", "InferenceOrdinalKKCLMMCauchit",
	"InferenceOrdinalKKCLMMCloglog")

test_that("the shared method gives the old KK CLMM p-value on supplied and on seeded draws", {
	for (k in seq_along(clmm_classes)) {
		des <- ordinal_kk14(k, effect = 0.3 * (k - 1))
		inf <- get(clmm_classes[k])$new(des, verbose = FALSE)
		inf$set_seed(k)
		p <- inf$.__enclos_env__$private
		perms <- p$generate_permutations(199L)
		r <- p$clmm_score_residuals()
		# The pre-v1.1.0-TODO-300 computation: one crossprod over all r draws.
		t0s <- as.numeric(crossprod(perms$w_mat, r)); t <- sum(p$w * r)
		for (alt in c("two.sided", "greater", "less")) {
			ref <- hand_pval(t0s, t, alt)
			expect_identical(edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 199L, type = "score", permutations = perms, alternative = alt), ref,
				info = paste(clmm_classes[k], alt))
			expect_identical(edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 199L, type = "score", alternative = alt), ref,
				info = paste(clmm_classes[k], alt, "seeded draws"))
			expect_identical(p$compute_score_rand_pval(r = 199L, permutations = perms, alternative = alt), ref)
		}
		# The calibration harness's capability probe still forwards to the shared method.
		expect_identical(p$compute_clmm_score_rand_pval(r = 199L, delta = 0, transform_responses = "none",
			permutations = perms, args_for_type = NULL, alternative = "two.sided"), hand_pval(t0s, t))
	}
})

test_that("the class list is read from the registry: every KK CLMM link, and only classes with the hook", {
	cls <- EDI:::edi_rand_score_statistic_classes()
	expect_true(all(clmm_classes %in% cls))
	# v1.1.0-TODO-300 TODO-3 gave InferenceContinOLS the hook; a model-free class refuses (DECISION-v1.1.0-TODO-300d).
	expect_false("InferenceAllSimpleAverageDiff" %in% cls)
	expect_false(any(startsWith(cls, "InferenceAbstract")))
	sec <- EDI:::rd_rand_score_statistic_section()
	expect_identical(sec[1L], "@section Score randomization statistic:")
	for (nm in cls) expect_true(grepl(nm, sec[2L], fixed = TRUE))
})

test_that("a class without the hook refuses type = 'score' with edi_unsupported_procedure, old method and verb", {
	inf <- InferenceAllSimpleAverageDiff$new(continuous_bernoulli(1), verbose = FALSE)
	err <- tryCatch(edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 51L, type = "score"), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "rand_score_statistic_not_offered")
	err <- tryCatch(inf$.__enclos_env__$private$compute_score_rand_pval(r = 51L), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_error(inf$compute_pval(procedure = edi_randomization(r = 51L, statistic = "score")), class = "edi_unsupported_procedure")
})

test_that("the verb compute_pval(edi_randomization(statistic = 'score')) runs the shared method on a KK CLMM class", {
	inf <- InferenceOrdinalKKCLMM$new(ordinal_kk14(7), verbose = FALSE)
	inf$set_seed(3)
	pv <- edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 99L, statistic = "score")))
	ref <- InferenceOrdinalKKCLMM$new(ordinal_kk14(7), verbose = FALSE)
	ref$set_seed(3)
	expect_identical(pv, edi_test_removed_method(ref, "compute_rand_two_sided_pval")(r = 99L, type = "score"))
	expect_true(is.finite(pv) && pv > 0 && pv <= 1)
})

test_that("any class with the hook gets the shared refusals: delta, transform, args_for_type", {
	inf <- with_toy_hook(InferenceContinOLS$new(continuous_bernoulli(2), verbose = FALSE))
	expect_error(edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 51L, delta = 0.5, type = "score"), "delta = 0")
	expect_error(edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 51L, type = "score", transform_responses = "log"), "transform_responses")
	expect_error(edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 51L, type = "score", args_for_type = list(a = 1)), "args_for_type")
	clmm <- InferenceOrdinalKKCLMM$new(ordinal_kk14(3), verbose = FALSE)
	expect_error(edi_test_removed_method(clmm, "compute_rand_two_sided_pval")(r = 51L, delta = 0.5, type = "score"), "delta = 0")
	pv <- edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 51L, type = "score")
	expect_true(is.finite(pv) && pv > 0 && pv <= 1)
})

test_that("the replayed-pairing guard (v1.1.0-TODO-296) applies through the shared path, with generic reasons", {
	# KK21stepwise replay forms its own pairs per draw: refused before any draw.
	inf <- with_toy_hook(InferenceContinOLS$new(continuous_kk21(1, condition_on_ws = FALSE,
		ctor = DesignSeqOneByOneKK21stepwise), verbose = FALSE))
	inf$set_seed(2)
	priv <- inf$.__enclos_env__$private
	draws_made <- 0L
	orig <- priv$generate_permutations
	unlockBinding("generate_permutations", priv)
	priv$generate_permutations <- function(r) { draws_made <<- draws_made + 1L; orig(r) }
	out <- capture_refusal(edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 31L, type = "score"))
	expect_true(is.na(out$p))
	expect_identical(out$w$reason, "rand_score_requires_fixed_pairs")
	expect_identical(draws_made, 0L)
	# KK21 replay runs at delta = 0 (DECISION-v1.0.7-TODO-229, amending DECISION-v1.1.0-TODO-300e): its pairs never
	# depend on w, so the observed pairs serve every replay draw.
	inf <- with_toy_hook(InferenceContinOLS$new(continuous_kk21(1, condition_on_ws = FALSE), verbose = FALSE))
	inf$set_seed(2)
	out <- capture_refusal(edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 31L, type = "score"))
	expect_null(out$w)
	expect_true(is.finite(out$p) && out$p > 0 && out$p <= 1)
	# Supplied draws that carry their own pairings.
	inf <- with_toy_hook(InferenceContinOLS$new(continuous_bernoulli(3), verbose = FALSE))
	inf$set_seed(4)
	perms <- inf$.__enclos_env__$private$generate_permutations(31L)
	n <- nrow(perms$w_mat)
	with_m_mat <- list(w_mat = perms$w_mat, m_mat = matrix(rep(seq_len(n / 2), each = 2L), nrow = n, ncol = 31L))
	out <- capture_refusal(edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 31L, type = "score", permutations = with_m_mat))
	expect_true(is.na(out$p))
	expect_identical(out$w$reason, "rand_score_requires_fixed_pairs")
	# The KK CLMM classes keep their own reason name.
	clmm <- InferenceOrdinalKKCLMM$new(ordinal_kk14(4, n = 40L), verbose = FALSE)
	clmm$set_seed(1)
	cperms <- clmm$.__enclos_env__$private$generate_permutations(31L)
	out <- capture_refusal(edi_test_removed_method(clmm, "compute_rand_two_sided_pval")(r = 31L, type = "score",
		permutations = list(w_mat = cperms$w_mat, m_mat = matrix(1L, nrow = 40L, ncol = 31L))))
	expect_identical(out$w$reason, "kk_clmm_score_rand_requires_fixed_pairs")
})

# DECISION-v1.0.7-TODO-229 (owner 2026-12-10): on KK21 replay (condition_on_ws_for_rand_tests = FALSE) the score
# statistic runs at delta = 0 for every class. The scores come from the observed structure (the observed pairs for a
# pair-reading KK class) and the replays' own pairings are ignored; the reference draws are the replays' assignments.
# The argument: KK21's pairs are a function of the responses, the covariates and the matching cutoff's own random
# draws, never of the coin values, so the observed pairs (and the scores) are independent of the realized assignment.

kk21_canonical_pairs_plumbing <- function(m) {
	m <- as.integer(m)
	m[is.na(m)] <- 0L
	out <- integer(length(m))
	ids <- unique(m[m > 0L])
	for (k in seq_along(ids)) out[m == ids[k]] <- k
	out
}

ordinal_kk21 <- function(seed, n = 60L, ctor = DesignSeqOneByOneKK21) {
	set.seed(seed)
	des <- ctor$new(response_type = "ordinal", n = n, verbose = FALSE, condition_on_ws_for_rand_tests = FALSE)
	X <- data.frame(x = rnorm(n))
	eta <- 0.8 * X$x
	cp <- sapply(c(-1, 0, 1), function(t) plogis(t - eta))
	y <- 1L + rowSums(runif(n) > cp)
	for (t in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
		EDI:::add_bounded_response_to_design(des, t, list(y = y[t], y_L = NA, y_R = NA))
	}
	des
}

# A KK21 trial on fixed (X, y) (no treatment effect), with the design's coin replaced by coin(priv) if given.
kk21_trial_with_coin <- function(seed, n = 50L, coin = NULL) {
	set.seed(seed)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	y <- 0.5 * X$x1 + rnorm(n)
	des <- DesignSeqOneByOneKK21$new(n = n, response_type = "continuous", verbose = FALSE,
		condition_on_ws_for_rand_tests = FALSE)
	priv <- des$.__enclos_env__$private
	if (!is.null(coin)) {
		unlockBinding("assign_wt_Bernoulli", priv)
		priv$assign_wt_Bernoulli <- coin(priv)
	}
	set.seed(seed + 1000L)
	for (t in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
		des$add_one_subject_response(t, y[t])
	}
	des
}

test_that("on KK21 replay a pair-reading KK class scores the observed pairs: p-value = hand sum(w* r) over the replays' w_mat", {
	cases <- list(
		list(cl = "InferenceContinKKOLSOneLik", des = continuous_kk21(11, condition_on_ws = FALSE)),
		list(cl = "InferenceOrdinalKKCLMM", des = ordinal_kk21(12)))
	for (cs in cases) {
		inf <- get(cs$cl)$new(cs$des, verbose = FALSE)
		inf$set_seed(5)
		p <- inf$.__enclos_env__$private
		perms <- p$generate_permutations(199L)
		# the draws are replays: they carry their own pairings, and some differ from the observed pairs
		expect_false(is.null(perms$m_mat), info = cs$cl)
		observed <- kk21_canonical_pairs_plumbing(p$des_obj_priv_int$m)
		same <- vapply(seq_len(ncol(perms$m_mat)), function(j)
			identical(kk21_canonical_pairs_plumbing(perms$m_mat[, j]), observed), logical(1L))
		expect_lt(sum(same), ncol(perms$m_mat))
		# r from the observed structure (the class's null fit on the observed pairs)
		r <- as.numeric(p$rand_score_residuals())
		ref <- hand_pval(as.numeric(crossprod(perms$w_mat, r)), sum(p$w * r))
		pv <- edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 199L, statistic = "score"),
			control = edi_control(show_progress = FALSE)))
		expect_identical(pv, ref, info = cs$cl)
		expect_true(is.finite(pv), info = cs$cl)
		# the replays' own pairings are ignored: supplying them, or only their assignments, gives the same p-value
		for (supplied in list(list(w_mat = perms$w_mat, m_mat = perms$m_mat), list(w_mat = perms$w_mat))) {
			fresh <- get(cs$cl)$new(cs$des, verbose = FALSE)
			expect_identical(edi_result_strip(fresh$compute_pval(procedure = edi_randomization(r = 199L, statistic = "score",
				permutations = supplied), control = edi_control(show_progress = FALSE))), ref, info = cs$cl)
		}
	}
	# KK21stepwise replay still refuses, before drawing, with the class's own reason name.
	clmm <- InferenceOrdinalKKCLMM$new(ordinal_kk21(12, ctor = DesignSeqOneByOneKK21stepwise), verbose = FALSE)
	clmm$set_seed(5)
	out <- capture_refusal(edi_test_removed_method(clmm, "compute_rand_two_sided_pval")(r = 31L, type = "score"))
	expect_true(is.na(out$p))
	expect_identical(out$w$reason, "kk_clmm_score_rand_requires_fixed_pairs")
})

test_that("on KK21 replay the score p-value at delta != 0 and the score CI refuse (rand_score_replay_requires_delta_zero)", {
	inf <- InferenceContinKKOLSOneLik$new(continuous_kk21(13, condition_on_ws = FALSE), verbose = FALSE)
	inf$set_seed(1)
	err <- tryCatch(inf$compute_pval(delta = 0.5, procedure = edi_randomization(r = 31L, statistic = "score"),
		control = edi_control(show_progress = FALSE)), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "rand_score_replay_requires_delta_zero")
	err <- tryCatch(inf$compute_ci(procedure = edi_randomization(r = 31L, statistic = "score"),
		control = edi_control(show_progress = FALSE)), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "rand_score_replay_requires_delta_zero")
	# the same object still runs at delta = 0
	expect_true(is.finite(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 31L, statistic = "score"),
		control = edi_control(show_progress = FALSE)))))
})

test_that("KK21 pairs do not depend on the coin values: same cutoff draws, any coins, same pairs (trial and replays)", {
	flip <- function(priv) function() 1 - rbinom(1, 1, priv$prob_T)
	for (seed in 1:3) {
		a <- kk21_trial_with_coin(seed)
		pa <- a$.__enclos_env__$private
		observed <- kk21_canonical_pairs_plumbing(pa$m)
		expect_gt(max(observed), 5L)
		# every coin flipped (each still consumes the one uniform rbinom() draws): the same pairs, the opposite w
		pb <- kk21_trial_with_coin(seed, coin = flip)$.__enclos_env__$private
		expect_identical(kk21_canonical_pairs_plumbing(pb$m), observed, info = paste("seed", seed))
		expect_identical(as.numeric(pb$w), 1 - as.numeric(pa$w), info = paste("seed", seed))
		# arbitrary coin values from another stream (one uniform consumed per coin): the same pairs, another w
		alt <- rbinom(1000L, 1L, 0.5)
		k <- 0L
		arbitrary <- function(priv) function() { stats::runif(1L); k <<- k + 1L; alt[k] }
		pc <- kk21_trial_with_coin(seed, coin = arbitrary)$.__enclos_env__$private
		expect_identical(kk21_canonical_pairs_plumbing(pc$m), observed, info = paste("seed", seed))
		expect_gt(sum(pc$w != pa$w), 0L)
		# replays with the same seeds (so the same cutoff draws): flipping every coin leaves each replay's pairs
		seeds <- 100L + seq_len(20L)
		wa <- pa$replay_sequential_draws(draw_seeds = seeds, engine = "r")
		unlockBinding("assign_wt_Bernoulli", pa)
		pa$assign_wt_Bernoulli <- flip(pa)
		wb <- pa$replay_sequential_draws(draw_seeds = seeds, engine = "r")
		for (j in seq_along(seeds)) {
			expect_identical(kk21_canonical_pairs_plumbing(attr(wb, "m_mat")[, j]),
				kk21_canonical_pairs_plumbing(attr(wa, "m_mat")[, j]), info = paste("seed", seed, "replay", j))
		}
		expect_true(all(wb == 1 - wa))
	}
})

test_that("null size on KK21 replay: the score test at delta = 0 rejects at about 0.05 (exactness check)", {
	skip_on_cran()
	reps <- 300L
	rej <- c(InferenceContinKKOLSOneLik = 0L, InferenceContinOLS = 0L)
	for (i in seq_len(reps)) {
		set.seed(5000L + i); n <- 50L
		des <- DesignSeqOneByOneKK21$new(response_type = "continuous", n = n, verbose = FALSE,
			condition_on_ws_for_rand_tests = FALSE)
		X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
		y <- 0.7 * X$x1 + rnorm(n)
		for (t in seq_len(n)) {
			des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
			EDI:::add_bounded_response_to_design(des, t, list(y = y[t], y_L = NA, y_R = NA))
		}
		for (cl in names(rej)) {
			inf <- get(cl)$new(des, verbose = FALSE)
			inf$set_seed(i)
			pv <- edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 199L, statistic = "score"),
				control = edi_control(show_progress = FALSE)))
			expect_true(is.finite(pv), info = paste(cl, i))
			rej[[cl]] <- rej[[cl]] + as.integer(pv <= 0.05)
		}
	}
	size <- rej / reps
	# 0.05 +/- about 4 Monte Carlo SEs (SE = sqrt(0.05 * 0.95 / 300) = 0.0126)
	for (cl in names(size)) {
		expect_gt(size[[cl]], 0.01)
		expect_lt(size[[cl]], 0.10)
	}
})

test_that("a failed null fit is NA with a warning and the generic reason", {
	inf <- with_toy_hook(InferenceContinOLS$new(continuous_bernoulli(5), verbose = FALSE), scores = function() NULL)
	expect_warning(pv <- edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 31L, type = "score"), "rand_score_null_fit_unavailable")
	expect_true(is.na(pv))
})

test_that("score draws are cached under their own key and never shared with the default statistic", {
	des <- continuous_bernoulli(6, effect = 0.4)
	a <- with_toy_hook(InferenceContinOLS$new(des, verbose = FALSE)); a$set_seed(9)
	p_score <- edi_test_removed_method(a, "compute_rand_two_sided_pval")(r = 61L, type = "score")
	p_default <- edi_test_removed_method(a, "compute_rand_two_sided_pval")(r = 61L, show_progress = FALSE)
	expect_identical(edi_test_removed_method(a, "compute_rand_two_sided_pval")(r = 61L, type = "score"), p_score)
	keys <- names(rand_cache(a))
	expect_true(any(startsWith(keys, "type=score|")))
	expect_true(any(!startsWith(keys, "type=score|")))
	score_t0s <- rand_cache(a)[[keys[startsWith(keys, "type=score|")][1L]]]
	expect_length(score_t0s, 61L)
	fresh <- InferenceContinOLS$new(des, verbose = FALSE); fresh$set_seed(9)
	expect_identical(edi_test_removed_method(fresh, "compute_rand_two_sided_pval")(r = 61L, show_progress = FALSE), p_default)
	# The affine delta-shift cache belongs to the default statistic and is not written by the score.
	b <- with_toy_hook(InferenceContinOLS$new(des, verbose = FALSE)); b$set_seed(9)
	invisible(edi_test_removed_method(b, "compute_rand_two_sided_pval")(r = 61L, type = "score"))
	expect_null(b$.__enclos_env__$private$cached_values$t0s_rand)
})

test_that("the sequential-MC early stop engages at large r when enabled, and not below its batch size", {
	ctrl <- list(mc_enable = TRUE, mc_stop_threshold = 0.05, mc_batch_size = 45L, mc_min_draws = 100L, mc_conf_level = 0.99)
	score_cache <- function(inf) {
		cache <- rand_cache(inf)
		cache[[names(cache)[startsWith(names(cache), "type=score|")][1L]]]
	}
	des <- continuous_bernoulli(8, n = 80L, effect = 1.2)
	inf <- with_toy_hook(InferenceContinOLS$new(des, verbose = FALSE)); inf$set_seed(1)
	priv <- inf$.__enclos_env__$private
	priv$randomization_mc_control <- ctrl
	pv <- edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 2001L, type = "score")
	used <- score_cache(inf)
	expect_lt(length(used), 2001L)
	r_i <- priv$y - mean(priv$y)
	expect_identical(pv, hand_pval(used, sum(priv$w * r_i)))
	# Its draws are the first draws of the full set: the prefix of the no-stop run.
	full <- with_toy_hook(InferenceContinOLS$new(des, verbose = FALSE)); full$set_seed(1)
	p_full <- edi_test_removed_method(full, "compute_rand_two_sided_pval")(r = 2001L, type = "score")
	expect_length(score_cache(full), 2001L)
	expect_identical(score_cache(full)[seq_along(used)], used)
	expect_true(pv < 0.05 && p_full < 0.05)
	# r at or below the batch size: every draw is used, same value as with the stop off.
	small <- with_toy_hook(InferenceContinOLS$new(des, verbose = FALSE)); small$set_seed(1)
	small$.__enclos_env__$private$randomization_mc_control <- ctrl
	off <- with_toy_hook(InferenceContinOLS$new(des, verbose = FALSE)); off$set_seed(1)
	expect_identical(edi_test_removed_method(small, "compute_rand_two_sided_pval")(r = 45L, type = "score"), edi_test_removed_method(off, "compute_rand_two_sided_pval")(r = 45L, type = "score"))
	expect_length(score_cache(small), 45L)
	# One-sided p-values always use all r draws (the stopping band is two-sided).
	one <- with_toy_hook(InferenceContinOLS$new(des, verbose = FALSE)); one$set_seed(1)
	one$.__enclos_env__$private$randomization_mc_control <- ctrl
	invisible(edi_test_removed_method(one, "compute_rand_two_sided_pval")(r = 2001L, type = "score", alternative = "greater"))
	expect_length(score_cache(one), 2001L)
})

# Reference (test-only) R computation of the KK CLMM per-unit scores, to check the C++ core
# fast_ordinal_clmm_unit_scores_cpp(): the posterior mean, over the unit's group random intercept, of
# d log p(y_i | eta_i) / d eta_i at `fit` (treatment column first in X). The package itself has no R
# path (DECISION-v1.1.0-TODO-300b, owner 2026-12-06).
clmm_unit_scores_reference <- function(X_fit, y, gid, K, fit, link) {
	F <- switch(link,
		logit = stats::plogis, probit = stats::pnorm,
		cauchit = function(z) 0.5 + atan(z) / pi,
		cloglog = function(z) ifelse(z > 100, 1, ifelse(z < -700, 0, -expm1(-exp(pmin(z, 700))))))
	f <- switch(link,
		logit = stats::dlogis, probit = stats::dnorm,
		cauchit = function(z) 1 / (pi * (1 + z * z)),
		cloglog = function(z) ifelse(abs(z) > 700, 0, exp(pmin(z, 700) - exp(pmin(z, 700)))))
	alpha <- cumsum(c(fit$alpha[1L], exp(fit$alpha[-1L])))
	eta0 <- drop(X_fit %*% fit$b)
	n_gh <- EDI:::KK_CLMM_N_GH
	J <- matrix(0, n_gh, n_gh)
	for (k in seq_len(n_gh - 1L)) { v <- sqrt(k / 2); J[k, k + 1L] <- v; J[k + 1L, k] <- v }
	es <- eigen(J, symmetric = TRUE)
	log_w <- log(sqrt(pi) * es$vectors[1L, ]^2) - 0.5 * log(pi)
	E <- outer(eta0, sqrt(2) * exp(fit$log_sigma) * es$values, "+")
	a_up <- c(alpha, Inf)[y]; a_lo <- c(-Inf, alpha)[y]
	F_up <- F(a_up - E); F_up[y == K, ] <- 1
	F_lo <- F(a_lo - E); F_lo[y == 1L, ] <- 0
	prob <- pmax(F_up - F_lo, 1e-15)
	g_up <- f(a_up - E); g_up[y == K, ] <- 0
	g_lo <- f(a_lo - E); g_lo[y == 1L, ] <- 0
	d_eta <- -(g_up - g_lo) / prob
	grp <- match(gid, unique(gid))
	lt <- sweep(rowsum(log(prob), grp, reorder = FALSE), 2L, log_w, "+")
	post <- exp(lt - apply(lt, 1L, max))
	post <- post / rowSums(post)
	rowSums(post[grp, , drop = FALSE] * d_eta)
}

test_that("the C++ per-unit KK CLMM scores sum to the kernel's total score and match a reference R computation", {
	for (k in seq_along(clmm_classes)) {
		inf <- get(clmm_classes[k])$new(ordinal_kk14(20 + k), verbose = FALSE)
		p <- inf$.__enclos_env__$private
		X <- p$clmm_X_for_rcpp(); gid <- as.integer(p$clmm_group_id())
		yl <- sort(unique(p$y)); y <- as.integer(match(p$y, yl)); K <- length(yl); na <- K - 1L
		start_nt <- p$clmm_warm_start(X[, -1L, drop = FALSE], y, na)
		args <- list(X = X, y = y, group_id = gid, K = K, j_T = 0L, link = p$clmm_link(), estimate_only = TRUE,
			warm_start_params = c(start_nt[seq_len(na)], 0, start_nt[-seq_len(na)]), eps_g = p$clmm_eps_g,
			n_gh = EDI:::KK_CLMM_N_GH, fixed_idx = as.integer(na + 1L), fixed_values = 0)
		fit <- p$clmm_accept_fit(do.call(EDI:::fast_ordinal_clmm_cpp, args), args)$fit
		cc <- EDI:::fast_ordinal_clmm_unit_scores_cpp(X = X, y = y, group_id = gid, K = K, j_T = 0L, params = fit$params,
			link = p$clmm_link(), n_gh = EDI:::KK_CLMM_N_GH)
		expect_equal(sum(p$w * cc$unit_scores), cc$total_score, tolerance = 1e-10, scale = 1, info = clmm_classes[k])
		expect_equal(cc$unit_scores, unname(clmm_unit_scores_reference(X, y, gid, K, fit, p$clmm_link())), tolerance = 1e-12,
			info = clmm_classes[k])
	}
})
