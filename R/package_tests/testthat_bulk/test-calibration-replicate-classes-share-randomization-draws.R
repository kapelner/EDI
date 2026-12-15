# Calibration harness (owner, 2026-12-15): every class of one replicate gets the same resampling seed, so the
# classes share the design's cached randomization redraws instead of each regenerating r of them under
# seed = "auto". Extra procedures (rand_score) get seed + 1 and keep independent draws
# (DECISION-v1.1.0-TODO-299ao (a)).
find_cal_dir = function() {
	dir = normalizePath(testthat::test_path(), mustWork = FALSE)
	for (i in 1:8) {
		d = file.path(dir, "R", "package_tests", "calibration")
		if (file.exists(file.path(d, "calibration_fast_tier_common.R"))) return(d)
		dir = dirname(dir)
	}
	NA_character_
}
cal_dir = find_cal_dir()
skip_if(is.na(cal_dir), "calibration scripts not found")
skip_if_not_installed("EDI")
suppressPackageStartupMessages(library(EDI))
ft = new.env(parent = globalenv())
sys.source(file.path(cal_dir, "calibration_fast_tier_common.R"), envir = ft)

test_that("cal_task_seed shares the seed and offsets extra procedures", {
	expect_null(ft$cal_task_seed(NULL, "rand"))
	expect_identical(ft$cal_task_seed(7L, "rand"), 7L)
	expect_identical(ft$cal_task_seed(7L, "wald"), 7L)
	expect_identical(ft$cal_task_seed(7L, "rand_score"), 8L)
	top = .Machine$integer.max - 1L
	expect_true(is.finite(ft$cal_task_seed(top, "rand_score")))
})

test_that("classes of one replicate draw one shared set of randomization redraws", {
	skip_on_cran()
	set.seed(11)
	n = 40
	X = ft$cal_gen_X(n)
	des = ft$cal_new_design("DesignFixedBernoulli", "continuous", n, X, prob_T = 0.5)
	do.call(des$add_all_subject_responses, ft$cal_gen_y("continuous", X, des$get_w(), 0))
	cls = c("InferenceAllSimpleAverageDiff", "InferenceContinOLS")
	cache_keys = function() names(des$.__enclos_env__$private$permutations_cache)

	tab = ft$cal_run_tasks(des, cls, methods = "rand", pval_only = "rand", seed = 123L)
	expect_true(all(is.finite(tab$pval)))
	expect_length(cache_keys(), 1L)
	# The harness asks for CAL_RAND_R (501) draws, not EDI's default 999 (owner, 2026-12-15).
	expect_true(startsWith(cache_keys(), paste0(ft$CAL_RAND_R, "|")))
	expect_identical(ft$CAL_RAND_R, 501L)

	des$.__enclos_env__$private$permutations_cache = list()
	ft$cal_run_tasks(des, cls, methods = "rand", pval_only = "rand", seed = NULL)
	# With no harness seed the objects resolve seed = "auto" to the design's one session seed
	# (DECISION-v1.1.0-TODO-328), so they share one draw set too (before it, one per class).
	expect_length(cache_keys(), 1L)
})
