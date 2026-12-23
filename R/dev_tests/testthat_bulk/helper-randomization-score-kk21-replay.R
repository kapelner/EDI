# DECISION-v1.0.7-TODO-229 (owner 2026-12-10, amending DECISION-v1.1.0-TODO-300e): on a DesignSeqOneByOneKK21 replay
# design (condition_on_ws_for_rand_tests = FALSE) the score randomization statistic runs at delta = 0 for every class
# that offers it, scoring the observed pairs (the replays' own pairings are ignored): KK21's pairs never depend on the
# assignment, so T(w) = sum w_i r_i is exact there. Its p-value at delta != 0 and its CI refuse with
# rand_score_replay_requires_delta_zero (the replay draws change with the null delta). DesignSeqOneByOneKK21stepwise
# replay still refuses (rand_score_requires_fixed_pairs, or the class's own reason name): its weights regress on w.
# Shared by the test-randomization-score-statistic-*.R files.

score_kk21_replay_verb_pval <- function(inf, r, delta = 0) {
	edi_result_strip(inf$compute_pval(delta = delta, procedure = edi_randomization(r = r, statistic = "score"),
		control = edi_control(show_progress = FALSE)))
}

score_kk21_replay_verb_ci <- function(inf, r) {
	edi_result_strip(inf$compute_ci(procedure = edi_randomization(r = r, statistic = "score"),
		control = edi_control(show_progress = FALSE)))
}

score_kk21_replay_new_inf <- function(cl, des) get(cl)$new(des, verbose = FALSE)

# Runs expr, muffling (and returning) any edi_unsupported_procedure warning.
score_kk21_replay_capture <- function(expr) {
	cnd <- NULL
	value <- withCallingHandlers(expr, edi_unsupported_procedure = function(cond) {
		cnd <<- cond
		invokeRestart("muffleWarning")
	})
	list(value = value, cnd = cnd)
}

# build(ctor) returns a completed design made with that constructor and condition_on_ws_for_rand_tests = FALSE.
# KK21 replay: a finite p-value at delta = 0 with no refusal; for a class whose score tests a shift (its hook takes
# delta) the p-value at delta != 0 refuses with rand_score_replay_requires_delta_zero. KK21stepwise replay: NA with
# the class's requires_fixed_pairs warning.
expect_score_kk21_replay_pval_rules <- function(build, classes, r = 31L, pval = score_kk21_replay_verb_pval,
		new_inf = score_kk21_replay_new_inf, delta = 0.3) {
	des <- build(DesignSeqOneByOneKK21)
	for (cl in classes) {
		inf <- new_inf(cl, des)
		inf$set_seed(1)
		out <- score_kk21_replay_capture(pval(inf, r))
		expect_null(out$cnd, info = paste(cl, "KK21 replay, delta = 0"))
		expect_true(is.finite(out$value) && out$value > 0 && out$value <= 1, info = paste(cl, "KK21 replay, delta = 0"))
		if (EDI:::rand_score_hook_takes_delta(inf$.__enclos_env__$private)) {
			err <- tryCatch(score_kk21_replay_verb_pval(inf, r, delta = delta), error = function(e) e)
			expect_s3_class(err, "edi_unsupported_procedure")
			expect_identical(err$reason, "rand_score_replay_requires_delta_zero", info = paste(cl, "KK21 replay, delta != 0"))
		}
	}
	des <- build(DesignSeqOneByOneKK21stepwise)
	for (cl in classes) {
		inf <- new_inf(cl, des)
		inf$set_seed(1)
		reason <- inf$.__enclos_env__$private$rand_score_reason_names()$requires_fixed_pairs
		out <- score_kk21_replay_capture(pval(inf, r))
		expect_true(is.na(out$value), info = paste(cl, "KK21stepwise replay"))
		expect_identical(out$cnd$reason, reason, info = paste(cl, "KK21stepwise replay"))
	}
}

# The score CI (r >= 40: compute_ci refuses 2 / (r + 1) >= alpha before any draws): KK21 replay refuses with a classed rand_score_replay_requires_delta_zero error; KK21stepwise replay
# gives an NA interval with the requires_fixed_pairs warning.
expect_score_kk21_replay_ci_rules <- function(build, classes, r = 40L, ci = score_kk21_replay_verb_ci,
		new_inf = score_kk21_replay_new_inf) {
	des <- build(DesignSeqOneByOneKK21)
	for (cl in classes) {
		inf <- new_inf(cl, des)
		inf$set_seed(1)
		err <- tryCatch(ci(inf, r), error = function(e) e)
		expect_s3_class(err, "edi_unsupported_procedure")
		expect_identical(err$reason, "rand_score_replay_requires_delta_zero", info = paste(cl, "KK21 replay CI"))
	}
	des <- build(DesignSeqOneByOneKK21stepwise)
	for (cl in classes) {
		inf <- new_inf(cl, des)
		inf$set_seed(1)
		reason <- inf$.__enclos_env__$private$rand_score_reason_names()$requires_fixed_pairs
		out <- score_kk21_replay_capture(ci(inf, r))
		expect_true(all(is.na(out$value)), info = paste(cl, "KK21stepwise replay CI"))
		expect_identical(out$cnd$reason, reason, info = paste(cl, "KK21stepwise replay CI"))
	}
}
