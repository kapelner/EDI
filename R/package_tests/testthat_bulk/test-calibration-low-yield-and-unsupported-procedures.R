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

# v1.0.7-TODO-219: the calibration study tracks yield. (1) The roster and the runner skip class x procedure x formula
# tasks the class declares never estimable (cal_study_task_list(): a testing type its get_supported_testing_types()
# refuses, or an entry of CAL_STUDY_UNSUPPORTED_TASKS citing the class docs). (2) The harness records a procedure the
# class refuses as status "unsupported" with no p-value or CI, not "ok". (3) The gate reports every cell whose p-values
# or CIs are finite in fewer than half its replicates as a low-yield cell (low_yield_summary.csv, a "Low yield" section,
# the README's low-yield page); --gate-yield also counts them in gate_failures.txt. The gate and README parts need no EDI.

yield_cal_dir = function() {
	dir = normalizePath(testthat::test_path(), mustWork = FALSE)
	for (i in 1:8) {
		d = file.path(dir, "R", "package_tests", "calibration")
		if (file.exists(file.path(d, "analyze_calibration_study.R"))) return(d)
		dir = dirname(dir)
	}
	NA_character_
}
cal_dir = yield_cal_dir()
skip_if(is.na(cal_dir), "calibration scripts not found")
rscript = file.path(R.home("bin"), "Rscript")
run_script = function(script, ...) suppressWarnings(system2(rscript, c(shQuote(file.path(cal_dir, script)), ...), stdout = TRUE, stderr = TRUE))
st = new.env()
sys.source(file.path(cal_dir, "calibration_study_stats.R"), envir = st)

test_that("cal_gate_low_yield() judges p-value yield everywhere and CI yield only where a CI is expected", {
	d = data.frame(inf_procedure = c("wald", "wald", "rand", "score", "wald", "wald"), reps = c(100, 100, 100, 100, 20, 0),
		n_p = c(100, 0, 100, 100, 0, 0), n_ci = c(100, 0, 0, 30, 0, 0))
	y = st$cal_gate_low_yield(d)
	expect_identical(y$low_yield, c(FALSE, TRUE, FALSE, TRUE, FALSE, FALSE))   # 20 replicates: too few to judge
	expect_identical(y$low_yield_side, c("", "p-value and CI", "", "CI", "", ""))
	expect_true(is.na(y$yield_ci[[3L]]))   # rand is p-value only: no CI expected
	expect_equal(y$yield_p[1:4], c(1, 0, 1, 1))
	# Power cells: p-value yield only (a class without a true estimand has no coverage there).
	p = st$cal_gate_low_yield(d, ci_side = FALSE)
	expect_identical(p$low_yield, c(FALSE, TRUE, FALSE, FALSE, FALSE, FALSE))
	expect_true(all(is.na(p$yield_ci)))
	# The floor is a parameter.
	expect_identical(st$cal_gate_low_yield(d[4, ], floor = 0.25)$low_yield, FALSE)
	expect_equal(st$CAL_GATE_MIN_YIELD, 0.5)
	expect_identical(st$CAL_GATE_PVAL_ONLY_PROCEDURES, c("rand", "rand_score"))
})

# A synthetic campaign directory: one healthy null cell, one null cell with zero yield (every p-value and CI NA), a
# p-value-only rand cell (no CI by design, not low yield) and a power cell whose p-values are all NA.
zero_yield_campaign = function() {
	root = tempfile("calyield")
	cdir = file.path(root, "campaigns", "2026-12-02-0000aaaa")
	dir.create(file.path(cdir, "stats"), recursive = TRUE)
	u = st$cal_stats_u_cols()
	tests = data.frame(response_type = "proportion", design = "DesignFixedBernoulli", prob_T = 0.5,
		inf_class = c("InferencePropBetaRegr", "InferencePropFractionalLogit", "InferencePropBetaRegr", "InferencePropFractionalLogit"),
		formula = "~.", n = 200, n_nominal = 200, effect_label = c("null", "null", "null", "power50"), stage = "screen",
		inf_procedure = c("wald", "score", "rand", "wald"), reps = 1000L, n_p = c(1000L, 0L, 1000L, 0L), rej = c(50L, 0L, 50L, 0L),
		rej10 = c(100L, 0L, 100L, 0L), n_ci = c(1000L, 0L, 0L, 0L), cov = c(950L, 0L, 0L, 0L), fit_secs = 1, stringsAsFactors = FALSE)
	tests[u] = lapply(seq_along(u), function(j) 0L)
	est = unique(cbind(tests[c("response_type", "design", "prob_T", "inf_class", "formula", "n", "n_nominal", "effect_label", "stage")],
		null_value = 0, estimand_true = 0, reps = 1000L, n_est = 1000L, n_below = 500L, n_above = 500L, sum_d = 0, sum_d2 = 1000))
	utils::write.csv(tests, gzfile(file.path(cdir, "stats", "tests.csv.gz")), row.names = FALSE)
	utils::write.csv(est, gzfile(file.path(cdir, "stats", "est.csv.gz")), row.names = FALSE)
	acc = file.path(root, "accepted.csv")
	writeLines("response_type,design,prob_T,inf_class,inf_procedure,formula,n,metric,accepted_level,reason", acc)
	writeLines(c("SHA=0123456789abcdef0123456789abcdef01234567", "STARTED=2026-12-02T00:00Z"), file.path(cdir, "campaign.env"))
	writeLines("complete", file.path(cdir, "status.txt"))
	writeLines("12345", file.path(cdir, "runs.txt"))
	writeLines(c("### Null treatment effect (beta_T = 0)", "", "#### Proportion", "", "<picture>p</picture>", ""), file.path(cdir, "figures.md"))
	list(root = root, cdir = cdir, acc = acc, id = "2026-12-02-0000aaaa")
}
analyze = function(cc, ...) {
	out = file.path(cc$cdir, "summary")
	res = run_script("analyze_calibration_study.R", "--stats-dir", shQuote(file.path(cc$cdir, "stats")), "--out-dir", shQuote(out),
		"--accepted", shQuote(cc$acc), "--final", ...)
	expect_null(attr(res, "status"), info = paste(res, collapse = "\n"))
	out
}

test_that("the gate lists a zero-yield cell as low yield, reported but not gated by default", {
	cc = zero_yield_campaign()
	out = analyze(cc)
	ly = read_csv_fast(file.path(out, "low_yield_summary.csv"), stringsAsFactors = FALSE, colClasses = c(formula = "character"))
	expect_setequal(paste(ly$inf_class, ly$inf_procedure, ly$effect_label),
		c("InferencePropFractionalLogit score null", "InferencePropFractionalLogit wald power50"))
	expect_identical(ly$low_yield_side[ly$effect_label == "null"], "p-value and CI")
	expect_identical(ly$low_yield_side[ly$effect_label == "power50"], "p-value")
	s = read_csv_fast(file.path(out, "calibration_summary.csv"), stringsAsFactors = FALSE, colClasses = c(formula = "character"))
	expect_identical(s$low_yield[order(s$inf_procedure)], c(FALSE, TRUE, FALSE))   # rand (no CI by design), score, wald
	expect_true(all(c("yield_p", "yield_ci", "low_yield_side") %in% names(s)))
	pw = read_csv_fast(file.path(out, "power_summary.csv"), stringsAsFactors = FALSE, colClasses = c(formula = "character"))
	expect_true(isTRUE(pw$low_yield))
	md = readLines(file.path(out, "calibration_summary.md"))
	expect_true(any(md == "### Low yield (reported, not gated)"))
	expect_true(any(grepl("Low-yield cells .*\\*\\*2\\*\\* \\(reported, not gated\\)", md)))
	expect_true(any(grepl("^\\| proportion \\| Fixed:Bernoulli \\| PropFractionalLogit \\| score \\| ~\\. \\| 200 \\| null \\| 1000 \\| 0 \\| 0 \\|", md)))
	# The zero-yield cell has no finite result, so the size / coverage tests never saw it: not a gate failure by default.
	expect_identical(readLines(file.path(out, "gate_failures.txt")), "0")
	# The README gets a low-yield page with the table, linked from the master page and the data page.
	res = run_script("render_calibration_study_readme.R", "--results-dir", shQuote(cc$root), "--campaign", cc$id, "--repo", "owner/repo")
	expect_null(attr(res, "status"), info = paste(res, collapse = "\n"))
	pg = readLines(file.path(cc$cdir, "low-yield.md"))
	expect_true(any(grepl("PropFractionalLogit \\| score", pg)))
	expect_true(any(grepl("summary/low_yield_summary.csv", pg, fixed = TRUE)))
	master = readLines(file.path(cc$cdir, "README.md"))
	expect_true(any(grepl("(low-yield.md)", master, fixed = TRUE)))
	expect_true(any(grepl("Low-yield cells", master, fixed = TRUE)))
	expect_true(any(grepl("low_yield_summary.csv", readLines(file.path(cc$cdir, "data.md")), fixed = TRUE)))
})

test_that("--gate-yield counts the low-yield cells as failing cells; --min-yield moves the floor", {
	cc = zero_yield_campaign()
	out = analyze(cc, "--gate-yield")
	expect_identical(readLines(file.path(out, "gate_failures.txt")), "2")
	expect_true(any(readLines(file.path(out, "calibration_summary.md")) == "### Low yield (gated)"))
	out0 = analyze(zero_yield_campaign(), "--min-yield", "0")
	expect_identical(nrow(read_csv_fast(file.path(out0, "low_yield_summary.csv"), stringsAsFactors = FALSE)), 0L)
})

test_that("a refused procedure is status unsupported, never ok (no EDI)", {
	ft = new.env()
	# Only the refusal helper: calibration_fast_tier_common.R itself needs nothing from EDI at source time.
	sys.source(file.path(cal_dir, "calibration_fast_tier_common.R"), envir = ft)
	expect_identical(ft$cal_procedure_refused(NULL, "InferencePropFractionalLogit does not expose a likelihood-test specification."),
		"InferencePropFractionalLogit does not expose a likelihood-test specification.")
	expect_match(ft$cal_procedure_refused("X: this procedure is not supported by X (r); returning NA.", NULL), "not supported")
	expect_true(is.na(ft$cal_procedure_refused(NULL, c(NA, "returned a non-finite interval"))))
	expect_true(is.na(ft$cal_procedure_refused()))
})

edi_ok = requireNamespace("EDI", quietly = TRUE)

test_that("roster and runner skip the tasks a class declares never estimable; a refused task is unsupported (installed EDI)", {
	skip_if_not(edi_ok, "EDI not installed")
	suppressPackageStartupMessages(library(EDI))
	sc = new.env(parent = globalenv())
	sc$script_dir = cal_dir
	sys.source(file.path(cal_dir, "calibration_study_stats.R"), envir = sc)
	sys.source(file.path(cal_dir, "calibration_study_common.R"), envir = sc)
	sys.source(file.path(cal_dir, "build_calibration_study_roster.R"), envir = sc)
	task_names = function(tk) paste(vapply(tk, `[[`, "", "method"), vapply(tk, function(t) deparse1(t$model_formula), ""))
	# (a) A Wald-only class (get_supported_testing_types() = "wald"): its score / lik_ratio / gradient tasks are dropped.
	des = sc$cal_study_throwaway_design("proportion", "DesignFixedBernoulli", 50L)
	inf = InferencePropFractionalLogit$new(des)
	tk = sc$cal_study_task_list(des, "InferencePropFractionalLogit")
	refused = setdiff(sc$CAL_STUDY_TESTING_TYPE_PROCEDURES, edi_test_removed_method(inf, "get_supported_testing_types")())
	expect_false(any(vapply(tk, `[[`, "", "method") %in% refused))
	un = attr(tk, "unsupported")
	expect_true(all(un$method %in% refused))
	expect_true(all(startsWith(un$reason, "testing_type_not_supported")))
	# The roster counts what the runner runs.
	r = sc$cal_roster_enumerate("proportion", "DesignFixedBernoulli", 50L)
	expect_identical(r$n_size[r$inf_class == "InferencePropFractionalLogit"], length(tk))
	# A class that supports the testing types keeps them.
	tk_beta = sc$cal_study_task_list(des, "InferencePropBetaRegr")
	types_beta = edi_test_removed_method(InferencePropBetaRegr$new(des), "get_supported_testing_types")()
	expect_identical(sort(intersect(unique(vapply(tk_beta, `[[`, "", "method")), sc$CAL_STUDY_TESTING_TYPE_PROCEDURES)),
		sort(intersect(c("score", "lik_ratio", "gradient"), types_beta)))
	# (b) The documented refusals: stereotype `~ 1` (every procedure), DepCensTransformRegr `rand`.
	des_o = sc$cal_study_throwaway_design("ordinal", "DesignFixedBernoulli", 50L)
	tk_o = sc$cal_study_task_list(des_o, "InferenceOrdinalStereotypeLogitRegr")
	expect_false(any(grepl(" ~1$", task_names(tk_o))))
	expect_true(any(grepl(" ~\\.$", task_names(tk_o))))
	des_s = sc$cal_study_throwaway_design("survival", "DesignFixedBernoulli", 50L)
	tk_s = sc$cal_study_task_list(des_s, "InferenceSurvivalDepCensTransformRegr")
	expect_false("rand" %in% vapply(tk_s, `[[`, "", "method"))
	expect_true("wald" %in% vapply(tk_s, `[[`, "", "method"))
	# The harness, given the unfiltered tasks (a roster from before the fix), records the refusals as unsupported with no
	# p-value and no CI: the Wald interval FractionalLogit hands back for `score` is not counted as score coverage.
	# Since v1.0.7-TODO-221 EDI's own task builder plans no `score` task for this Wald-only class either, so the
	# unfiltered tasks are written out by hand.
	expect_false("score" %in% vapply(get("cal_task_list", envir = sc)(des, "InferencePropFractionalLogit", c("wald", "score")), `[[`, "", "method"))
	unfiltered = unlist(lapply(list(~ 1, ~ .), function(f) lapply(c("wald", "score"), function(m)
		list(cls_name = "InferencePropFractionalLogit", model_formula = f, method = m, type = NA_character_,
			result_name = paste(m, deparse1(f))))), recursive = FALSE)
	tab = get("cal_run_tasks", envir = sc)(des, "InferencePropFractionalLogit", methods = c("wald", "score"), tasks = unfiltered)
	expect_identical(tab$status[tab$method == "score"], rep("unsupported", 2L))
	expect_true(all(is.na(tab$pval[tab$method == "score"]) & is.na(tab$ci_a[tab$method == "score"]) & is.na(tab$ci_b[tab$method == "score"])))
	expect_identical(tab$status[tab$method == "wald"], rep("ok", 2L))
	# Since the owner ruling of 2026-12-03 the registry declares randomization unsupported for this class, so EDI plans
	# no `rand` task and calling it is an error; given the task by hand, the harness still records it as unsupported.
	expect_null(get("cal_run_tasks", envir = sc)(des_s, "InferenceSurvivalDepCensTransformRegr", methods = "rand", pval_only = "rand"))
	rand_tasks = lapply(list(~ 1, ~ .), function(f) list(cls_name = "InferenceSurvivalDepCensTransformRegr", model_formula = f,
		method = "rand", type = NA_character_, result_name = paste("rand", deparse1(f))))
	tab_s = get("cal_run_tasks", envir = sc)(des_s, "InferenceSurvivalDepCensTransformRegr", methods = "rand", pval_only = "rand",
		tasks = rand_tasks)
	expect_identical(tab_s$status, rep("unsupported", 2L))
	# EDI's suite now skips it up front ("this class does not offer ...") rather than calling the refusing method.
	expect_true(all(grepl("dep_cens_transform_randomization_not_supported|does not offer", tab_s$message)))
})
