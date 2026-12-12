# read.csv() calls in this file go through read_csv_fast(): fread-backed, same
# result as read.csv (R/package_tests/read_csv_fast.R), loaded from the checkout.
if (!exists("read_csv_fast", mode = "function")) local({
	script = sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
	for (d in c(getwd(), if (!is.na(script)) dirname(script))) {
		top = tryCatch(suppressWarnings(system2("git", c("-C", shQuote(d), "rev-parse", "--show-toplevel"), stdout = TRUE, stderr = FALSE)), error = function(e) character())
		helper = if (length(top)) file.path(top[1], "R", "package_tests", "read_csv_fast.R") else ""
		if (nzchar(helper) && file.exists(helper)) { sys.source(helper, envir = parent.env(environment())); break }
	}
	if (!exists("read_csv_fast", mode = "function")) stop("read_csv_fast.R not found: run from inside the EDI git checkout.", call. = FALSE)
})

library(testthat)

# v1.0.7-TODO-215: the calibration study's truth for a class whose estimand depends on a data-driven horizon
# (InferenceSurvivalRestrictedMeanDiff: default tau = the smaller arm's largest observed time) is looked up per
# replicate, at that replicate's own horizon, in calibration_study_horizon_truths.csv, instead of the n-big
# estimate (whose horizon is far larger than an n = 50 sample's). Without the horizon table the plain truth is kept.

hz_cal_dir = function() {
	dir = normalizePath(testthat::test_path(), mustWork = FALSE)
	for (i in 1:8) {
		d = file.path(dir, "R", "package_tests", "calibration")
		if (file.exists(file.path(d, "calibration_study_common.R"))) return(d)
		dir = dirname(dir)
	}
	NA_character_
}
cal_dir = hz_cal_dir()
skip_if(is.na(cal_dir), "calibration scripts not found")
skip_if_not_installed("EDI")
suppressPackageStartupMessages(library(EDI))
st = new.env(parent = globalenv())
assign("script_dir", cal_dir, envir = st)
sys.source(file.path(cal_dir, "calibration_study_common.R"), envir = st)

RMST = "InferenceSurvivalRestrictedMeanDiff"
truths = data.frame(response_type = "survival", n_nominal = 50L, effect_label = "power50", prob_T = 0.5,
	inf_class = c(RMST, "InferenceSurvivalCoxPHRegr"), formula = "~.", estimand_true = c(0.93, -0.40), k_ok = 8L, k = 8L,
	stringsAsFactors = FALSE)
grid = data.frame(response_type = "survival", n_nominal = 50L, effect_label = "power50", prob_T = 0.5, inf_class = RMST,
	formula = "~.", tau = c(3, 4, 5), estimand_true = c(0.44, 0.58, 0.68), k_ok = 8L, k = c(8L, 8L, 8L), stringsAsFactors = FALSE)
tab = data.frame(inference_class = c(RMST, "InferenceSurvivalCoxPHRegr"), formula = "~.", null_value = 0, stringsAsFactors = FALSE)

test_that("a horizon-dependent class gets the grid truth interpolated at the replicate's horizon", {
	out = st$cal_study_estimand_true(tab, "survival", 50L, "power50", 0.5, truths,
		horizons = setNames(3.5, RMST), horizon_truths = grid)
	expect_equal(out[[1L]], 0.51)
	expect_equal(out[[2L]], -0.40)
})

test_that("outside the grid or without a horizon the truth is NA, and without a grid table the plain truth stays", {
	expect_true(is.na(st$cal_study_estimand_true(tab, "survival", 50L, "power50", 0.5, truths,
		horizons = setNames(6, RMST), horizon_truths = grid)[[1L]]))
	expect_true(is.na(st$cal_study_estimand_true(tab, "survival", 50L, "power50", 0.5, truths,
		horizons = setNames(NA_real_, RMST), horizon_truths = grid)[[1L]]))
	expect_equal(st$cal_study_estimand_true(tab, "survival", 50L, "power50", 0.5, truths)[[1L]], 0.93)
	expect_equal(st$cal_study_estimand_true(tab, "survival", 50L, "null", 0.5, truths,
		horizons = setNames(3.5, RMST), horizon_truths = grid), c(0, 0))
})

test_that("a grid point whose large-sample fits mostly failed is not used", {
	g = grid
	g$k_ok[g$tau == 4] = 2L
	expect_equal(st$cal_study_estimand_true(tab, "survival", 50L, "power50", 0.5, truths,
		horizons = setNames(3.5, RMST), horizon_truths = g)[[1L]], 0.44 + 0.25 * (0.68 - 0.44))
})

test_that("the replicate horizon is the class's own default horizon", {
	set.seed(3)
	X = st$cal_study_gen_X(60L)
	des = st$cal_study_run_design("DesignFixedBernoulli", "survival", X, st$cal_study_potential_outcomes("survival", X, 0.4))
	h = st$cal_study_replicate_horizon(des, RMST)
	inst = suppressWarnings(InferenceSurvivalRestrictedMeanDiff$new(des_obj = des))
	expect_equal(h, inst$.__enclos_env__$private$rmst_horizon())
	expect_true(is.na(st$cal_study_replicate_horizon(des, "InferenceSurvivalCoxPHRegr")))
})

test_that("the committed horizon table covers every RMST power cell and grows with tau at a positive effect", {
	ht = st$cal_study_horizon_truths_table()
	skip_if(is.null(ht), "calibration_study_horizon_truths.csv not present")
	r = ht[ht$inf_class == RMST, ]
	cells = unique(r[c("n_nominal", "effect_label", "prob_T", "formula")])
	expect_equal(nrow(cells), 2L * 3L * 2L * 2L)
	for (i in seq_len(nrow(cells))) {
		x = merge(r, cells[i, ])
		x = x[order(x$tau) & is.finite(x$estimand_true) & x$k_ok >= 0.75 * x$k, ]
		x = x[order(x$tau), ]
		expect_gt(nrow(x), 20L)
		expect_true(all(diff(x$estimand_true) > -0.01))
	}
})
