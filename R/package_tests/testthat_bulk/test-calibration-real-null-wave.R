# v1.1.0-TODO-271: the real-data null wave of the monthly calibration study (R/package_tests/calibration/README_real_null.md).
# Planner: real-data roster rows become effect real_null units at their own n, ranked before every simulated unit, and only
# when the campaign's effects include real_null. Analysis: real-data cells are gated, split off into real_null_summary.csv,
# and their randomization tests get the exactness check (anticonservative fails; conservative passes under the default
# rule). No EDI needed.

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

real_null_cal_dir = function() {
	dir = normalizePath(testthat::test_path(), mustWork = FALSE)
	for (i in 1:8) {
		d = file.path(dir, "R", "package_tests", "calibration")
		if (file.exists(file.path(d, "plan_calibration_study.R"))) return(d)
		dir = dirname(dir)
	}
	NA_character_
}
cal_dir = real_null_cal_dir()
skip_if(is.na(cal_dir), "calibration scripts not found")
rscript = file.path(R.home("bin"), "Rscript")
env = new.env()
sys.source(file.path(cal_dir, "calibration_study_stats.R"), envir = env)
sys.source(file.path(cal_dir, "calibration_study_plan_common.R"), envir = env)

real_lab = "real:toy:DesignFixedBernoulli"
toy_roster = function() data.frame(
	response_type = "continuous", design = c("DesignFixedBernoulli", "DesignFixedBernoulli", real_lab, real_lab),
	design_rank = c(1L, 1L, 0L, 0L), matched = FALSE, inf_class = c("InferenceAllSimpleWilcox", "InferenceContinOLS", "InferenceAllSimpleWilcox", "InferenceContinOLS"),
	n_size = c(4L, 10L, 4L, 10L), n_cov = c(2L, 8L, 2L, 8L), secs_n50 = 1, n_fixed = c(NA, NA, 120L, 120L), stringsAsFactors = FALSE)

test_that("real-data labels parse into their unit id and redraw design; other labels pass through", {
	expect_true(env$cal_real_is_label(real_lab))
	expect_false(env$cal_real_is_label("DesignFixedBernoulli"))
	expect_identical(env$cal_real_id(real_lab), "toy")
	expect_identical(env$cal_real_redraw_design(c(real_lab, "DesignSeqOneByOneKK21")), c("DesignFixedBernoulli", "DesignSeqOneByOneKK21"))
	expect_identical(env$cal_real_label("toy", "DesignFixedBernoulli"), real_lab)
})

test_that("real-data units are planned first, at their own n, with the real-data replicate count", {
	u = env$cal_plan_units(toy_roster(), ns = c(50L, 200L), null_reps = 100L, power_reps = 50L, real_null_reps = 37L)
	expect_identical(u$effect[1:2], c("real_null", "real_null"))
	expect_false(any(u$effect[-(1:2)] == "real_null"))
	expect_identical(u$design[1:2], c(real_lab, real_lab))
	expect_identical(u$n[1:2], c(120L, 120L))
	expect_identical(u$reps[1:2], c(37L, 37L))
	expect_identical(u$n_tests[1:2], c(6L, 18L))   # size + coverage, like the simulated null
	# Simulated rows never get real_null, real-data rows never get the simulated effects or n.
	expect_false(any(u$design[u$effect != "real_null"] == real_lab))
	expect_setequal(unique(u$n[u$effect == "null"]), c(50L, 200L))
	# Without real_null in the effects (a campaign started before the wave), no real-data unit.
	u2 = env$cal_plan_units(toy_roster(), effects = c("null", "power20"), ns = 50L)
	expect_false(any(u2$effect == "real_null") || any(env$cal_real_is_label(u2$design)))
	# A roster written before the wave (no n_fixed column) plans as before.
	r_old = toy_roster()[1:2, setdiff(names(toy_roster()), "n_fixed")]
	expect_identical(unique(env$cal_plan_units(r_old, ns = 50L)$effect), c("null", "power20", "power50", "power80"))
})

test_that("class progress counts the real-data null in the null phase", {
	u = env$cal_plan_units(toy_roster(), ns = 50L, effects = c("real_null", "null"), null_reps = 10L, real_null_reps = 10L)
	u$reps_done = ifelse(u$effect == "real_null", 10, 0)
	u$done = u$reps_done >= u$reps
	cp = env$cal_class_progress(u)
	expect_true(all(cp$null_status == "in progress"))
	expect_true(all(cp$nonnull_status == "none planned"))
})

test_that("the analysis gates real-data cells, splits them off and checks the randomization tests' exactness", {
	td = tempfile("real-null-")
	dir.create(file.path(td, "stats"), recursive = TRUE)
	R = 400L
	mk = function(cls, proc, pval, design = real_lab, n = 120L, effect = "real_null", ci = TRUE) data.frame(
		inf_class = cls, inf_procedure = proc, formula = "~1", beta_T_hat = stats::rnorm(R, 0, 0.1),
		ci_beta_T_a = if (ci) -0.2 else NA_real_, ci_beta_T_b = if (ci) 0.2 else NA_real_, pval = pval, null_value = 0,
		fit_secs = 0.01, status = "ok", message = NA_character_, response_type = "continuous", design = design, prob_T = NA_real_,
		n = n, n_nominal = n, p = 3L, rep = seq_len(R), effect_label = effect, beta_T = 0, stage = "screen", estimand_true = 0,
		stringsAsFactors = FALSE)
	set.seed(1)
	rows = rbind(
		mk("InferenceAllSimpleWilcox", "rand", c(rep(0.01, 60L), rep(0.5, R - 60L))),             # size 0.15: anticonservative
		mk("InferenceContinOLS", "rand", rep(0.5, R)),                                              # size 0: conservative
		mk("InferenceAllSimpleMeanDiffPooledVar", "rand", c(rep(0.01, 20L), rep(0.5, R - 20L))),  # size 0.05: in band
		mk("InferenceContinOLS", "wald", c(rep(0.01, 20L), rep(0.5, R - 20L))),
		mk("InferenceContinOLS", "wald", c(rep(0.01, 20L), rep(0.5, R - 20L)), design = "DesignFixedBernoulli", n = 50L, effect = "null"))
	st = env$cal_stats_from_rows(rows)
	env$cal_stats_write(st$tests, file.path(td, "stats", "tests.csv.gz"))
	env$cal_stats_write(st$est, file.path(td, "stats", "est.csv.gz"))
	out = suppressWarnings(system2(rscript, c(shQuote(file.path(cal_dir, "analyze_calibration_study.R")), "--stats-dir", shQuote(file.path(td, "stats")),
		"--out-dir", shQuote(file.path(td, "summary")), "--accepted", shQuote(file.path(td, "none.csv")), "--final"), stdout = TRUE, stderr = TRUE))
	expect_null(attr(out, "status"), info = paste(utils::tail(out, 20L), collapse = "\n"))
	rn = utils::read.csv(file.path(td, "summary", "real_null_summary.csv"), stringsAsFactors = FALSE)
	cs = utils::read.csv(file.path(td, "summary", "calibration_summary.csv"), stringsAsFactors = FALSE)
	expect_true(all(rn$effect_label == "real_null"))
	expect_true(all(cs$effect_label == "null"))
	v = function(cls, proc) rn[rn$inf_class == cls & rn$inf_procedure == proc, ]
	expect_identical(v("InferenceAllSimpleWilcox", "rand")$exact_check, "anticonservative")
	expect_true(v("InferenceAllSimpleWilcox", "rand")$fail_exact)
	expect_identical(v("InferenceContinOLS", "rand")$exact_check, "conservative")
	expect_false(v("InferenceContinOLS", "rand")$fail_exact)      # DECISION-v1.1.0-TODO-271d default: conservative passes
	expect_identical(v("InferenceAllSimpleMeanDiffPooledVar", "rand")$exact_check, "in band")
	expect_identical(v("InferenceContinOLS", "wald")$exact_check, "")  # not a randomization test
	# The anticonservative randomization cell also fails the ordinary size gate; the gate counts each failing cell once.
	expect_true(v("InferenceAllSimpleWilcox", "rand")$fail_size)
	expect_identical(as.integer(readLines(file.path(td, "summary", "gate_failures.txt"))), 1L)
	md = readLines(file.path(td, "summary", "calibration_summary.md"))
	expect_true(any(md == "### Real-data null (re-randomization)"))
})

test_that("the wave runs the score randomization test in place of the refit one where the class offers it", {
	# Only the wave's task-list helpers, with the study's task builder stubbed (no EDI, no design).
	ex = parse(file.path(cal_dir, "calibration_real_null.R"), keep.source = FALSE)
	want = c("CAL_REAL_NULL_SCORE_HOOKS", "cal_real_has_score_rand", "cal_real_task_list")
	e = new.env()
	for (x in ex) if (is.call(x) && as.character(x[[1]]) %in% c("<-", "=") && as.character(x[[2]]) %in% want) eval(x, e)
	expect_setequal(ls(e), want)
	seen = NULL
	e$cal_class_has_private_method = function(cls, m) cls == "InferenceCountHurdleNegBin" && m == "rand_score_residuals" ||
		cls == "InferenceOrdinalKKCLMM" && m == "compute_clmm_score_rand_pval"
	e$cal_study_task_list = function(des, classes, methods) {
		seen <<- methods
		tk = function(cls, m) list(cls_name = cls, method = m, result_name = sprintf("%s{%s}", cls, m))
		out = list(tk("InferenceCountHurdleNegBin", "wald"), tk("InferenceCountHurdleNegBin", "rand"),
			tk("InferenceOrdinalKKCLMM", "rand"), tk("InferenceAllSimpleWilcox", "rand"))
		attr(out, "unsupported") = data.frame(cls_name = "x")
		out
	}
	out = e$cal_real_task_list(NULL, NULL, c("wald", "rand", "rand_score"))
	expect_false("rand_score" %in% seen)   # the simulated study's extra copies are not added on top
	expect_identical(vapply(out, `[[`, "", "method"), c("wald", "rand_score", "rand_score", "rand"))
	expect_identical(out[[2]]$result_name, "InferenceCountHurdleNegBin{rand_score}")
	expect_identical(attr(out, "unsupported")$cls_name, "x")
	# Without rand_score in the methods the refit test stays everywhere.
	expect_identical(vapply(e$cal_real_task_list(NULL, NULL, c("wald", "rand")), `[[`, "", "method"), c("wald", "rand", "rand", "rand"))
})
