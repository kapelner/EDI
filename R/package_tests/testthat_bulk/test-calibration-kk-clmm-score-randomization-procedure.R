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

# v1.1.0-TODO-269: the published calibration study runs the KK CLMM classes' opt-in score-statistic randomization
# test, compute_rand_two_sided_pval(type = "score") (DECISION-v1.1.0-TODO-267 (a)), as an extra tier-1 p-value-only
# procedure `rand_score` (CAL_EXTRA_PVAL_PROCEDURES, calibration_fast_tier_common.R): only for the four KK CLMM
# classes, riding on their `rand` task (same formula, same r), skipped on an EDI without the statistic, and gated
# through the registry as a variant of `rand` (EDI_INFERENCE_PROCEDURE_VARIANTS). DECISION-v1.1.0-TODO-299ao (a),
# owner 2026-12-12: the replicate test checks each procedure on its own. (Its premise, that each task's Inference
# object drew its own seed under seed = "auto", changed with DECISION-v1.1.0-TODO-328: unseeded objects on one
# design now share its session seed; the campaign runner seeds the extra procedure separately.)

rs_cal_dir = function() {
	dir = normalizePath(testthat::test_path(), mustWork = FALSE)
	for (i in 1:8) {
		d = file.path(dir, "R", "package_tests", "calibration")
		if (file.exists(file.path(d, "calibration_study_common.R"))) return(d)
		dir = dirname(dir)
	}
	NA_character_
}
cal_dir = rs_cal_dir()
skip_if(is.na(cal_dir), "calibration scripts not found")
CLMM_CLASSES = c("InferenceOrdinalKKCLMM", "InferenceOrdinalKKCLMMProbit", "InferenceOrdinalKKCLMMCauchit", "InferenceOrdinalKKCLMMCloglog")

# The fast-tier core alone defines the extra-procedure machinery; it needs no EDI to be sourced.
ft = new.env(parent = globalenv())
sys.source(file.path(cal_dir, "calibration_fast_tier_common.R"), envir = ft)
reg = new.env(parent = globalenv())
sys.source(file.path(cal_dir, "..", "..", "EDI", "R", "inference_procedure_regime.R"), envir = reg)

task = function(cls, method, formula = ~ 1) {
	tag = deparse1(formula)
	list(cls_name = cls, model_formula = formula, method = method, type = NA_character_, result_name = sprintf("%s[%s]{%s}", cls, tag, method))
}

test_that("rand_score is declared for exactly the four KK CLMM classes, on rand, with type = \"score\"", {
	e = ft$CAL_EXTRA_PVAL_PROCEDURES$rand_score
	expect_identical(e$base, "rand")
	# v1.1.0-TODO-299: the removed compute_rand_two_sided_pval(type = "score") is the procedure
	# edi_randomization(statistic = "score") passed to compute_pval()
	spec = e$procedure()
	expect_s3_class(spec, "edi_spec_randomization")
	expect_identical(spec$family, "randomization")
	expect_identical(spec$args$statistic, "score")
	expect_setequal(e$classes, CLMM_CLASSES)
	# r is the harness's CAL_RAND_R (501, the same as `rand`'s; owner 2026-12-15), no permutations: the draws are the object's own.
	expect_identical(spec$args$r, ft$CAL_RAND_R)
	expect_null(spec$args$permutations)
})

test_that("an extra task is added right after its base task, only for its classes, only when requested and supported", {
	tasks = list(task("InferenceOrdinalKKCLMM", "wald"), task("InferenceOrdinalKKCLMM", "rand"),
		task("InferenceOrdinalPropOddsRegr", "rand"), task("InferenceOrdinalKKCLMM", "rand", ~ .))
	yes = function(label, cls, extras) cls %in% extras[[label]]$classes
	out = ft$cal_add_extra_tasks(tasks, c("wald", "rand", "rand_score"), applies = yes)
	m = vapply(out, `[[`, "", "method")
	cl = vapply(out, `[[`, "", "cls_name")
	expect_identical(m, c("wald", "rand", "rand_score", "rand", "rand", "rand_score"))
	expect_identical(cl, c(rep("InferenceOrdinalKKCLMM", 3L), "InferenceOrdinalPropOddsRegr", rep("InferenceOrdinalKKCLMM", 2L)))
	expect_identical(out[[3L]]$result_name, "InferenceOrdinalKKCLMM[~1]{rand_score}")
	expect_identical(deparse1(out[[6L]]$model_formula), "~.")
	# Not requested (the fast tier's methods, or an older tier-1 list): unchanged.
	expect_identical(ft$cal_add_extra_tasks(tasks, c("wald", "rand"), applies = yes), tasks)
	# The installed EDI lacks the statistic: skipped cleanly, nothing added.
	expect_identical(ft$cal_add_extra_tasks(tasks, c("rand", "rand_score"), applies = function(...) FALSE), tasks)
	# No base task (a design without randomization draws has no `rand` task): nothing added.
	no_rand = tasks[1L]
	expect_identical(ft$cal_add_extra_tasks(no_rand, c("wald", "rand_score"), applies = yes), no_rand)
})

test_that("the capability check walks the class's R6 ancestry for the private method", {
	skip_if_not_installed("R6")
	ns = new.env()
	ns$Base = R6::R6Class("Base", private = list(compute_clmm_score_rand_pval = function() 1))
	ns$Child = R6::R6Class("Child", inherit = Base, parent_env = ns)
	ns$Old = R6::R6Class("Old", private = list(other = function() 1))
	ns$NotAClass = function() 1
	expect_true(ft$cal_class_has_private_method("Base", "compute_clmm_score_rand_pval", ns = ns))
	expect_true(ft$cal_class_has_private_method("Child", "compute_clmm_score_rand_pval", ns = ns))
	expect_false(ft$cal_class_has_private_method("Old", "compute_clmm_score_rand_pval", ns = ns))
	expect_false(ft$cal_class_has_private_method("NotAClass", "compute_clmm_score_rand_pval", ns = ns))
	expect_false(ft$cal_class_has_private_method("Missing", "compute_clmm_score_rand_pval", ns = ns))
	expect_false(ft$cal_extra_procedure_applies("rand_score", "InferenceOrdinalPropOddsRegr", has_method = function(...) TRUE))
	expect_true(ft$cal_extra_procedure_applies("rand_score", "InferenceOrdinalKKCLMMCauchit", has_method = function(...) TRUE))
	expect_false(ft$cal_extra_procedure_applies("rand_score", "InferenceOrdinalKKCLMMCauchit", has_method = function(...) FALSE))
	expect_false(ft$cal_extra_procedure_applies("no_such", "InferenceOrdinalKKCLMM", has_method = function(...) TRUE))
})

test_that("cal_extra_pval() calls the method with type = \"score\" and no progress bar, and reports errors like the suite", {
	# v1.1.0-TODO-299: cal_extra_pval() calls the verb compute_pval(procedure = edi_randomization(statistic = "score"),
	# control = edi_control(show_progress = FALSE)) where it called compute_rand_two_sided_pval(type = "score").
	seen = NULL
	ok = list(compute_pval = function(procedure, control) { seen <<- list(statistic = procedure$args$statistic, r = procedure$args$r, sp = control$show_progress); 0.25 })
	expect_identical(ft$cal_extra_pval(ok, "rand_score"), list(pval = 0.25, method = "rand_score"))
	expect_identical(seen, list(statistic = "score", r = ft$CAL_RAND_R, sp = FALSE))
	bad = list(compute_pval = function(procedure, control) stop("no null fit"))
	expect_identical(ft$cal_extra_pval(bad, "rand_score"), list(pval = NA_real_, method = "rand_score", error = "no null fit"))
	na = list(compute_pval = function(procedure, control) NA_real_)
	expect_identical(ft$cal_extra_pval(na, "rand_score")$error, "returned a non-finite p-value")
	# an object without the verb: no p-value, the error recorded
	none = ft$cal_extra_pval(list(), "rand_score")
	expect_identical(none[c("pval", "method")], list(pval = NA_real_, method = "rand_score"))
	expect_true(nzchar(none$error))
})

test_that("the registry resolves rand_score as a variant of rand in regime and convergence expectation", {
	expect_identical(reg$EDI_INFERENCE_PROCEDURE_VARIANTS, c(rand_score = "rand"))
	# Every variant points at a sentinel and is not one itself (the regime table must stay the sentinel list).
	expect_true(all(reg$EDI_INFERENCE_PROCEDURE_VARIANTS %in% names(reg$EDI_INFERENCE_PROCEDURE_REGIME)))
	expect_false(any(names(reg$EDI_INFERENCE_PROCEDURE_VARIANTS) %in% names(reg$EDI_INFERENCE_PROCEDURE_REGIME)))
	expect_identical(reg$inference_procedure_base_label(c("rand_score", "wald", "mystery")), c("rand", "wald", "mystery"))
	expect_identical(reg$inference_procedure_regime(c("rand_score", "rand", "wald", "mystery")), c("finite_sample", "finite_sample", "asymptotic", NA))
	for (d in c("DesignSeqOneByOneKK14", "DesignFixedBinaryMatch")) for (cl in CLMM_CLASSES) {
		a = reg$inference_convergence_expectation(d, cl, "rand_score")
		b = reg$inference_convergence_expectation(d, cl, "rand")
		expect_identical(a$procedure, "rand_score")
		expect_identical(a[setdiff(names(a), "procedure")], b[setdiff(names(b), "procedure")], info = paste(d, cl))
	}
	expect_error(reg$inference_convergence_expectation("DesignFixedBernoulli", "InferenceContinLin", "mystery"), "mystery")
})

test_that("tier 1 lists rand_score as a p-value-only procedure next to rand", {
	src = readLines(file.path(cal_dir, "calibration_study_common.R"))
	e = new.env()
	eval(parse(text = grep("^CAL_STUDY_TIER1_(METHODS|PVAL_ONLY) <-", src, value = TRUE)), envir = e)
	expect_true(all(c("rand", "rand_score") %in% e$CAL_STUDY_TIER1_METHODS))
	expect_setequal(e$CAL_STUDY_TIER1_PVAL_ONLY, c("rand", "rand_score"))
})

# With the installed EDI: the roster counts rand_score as a size test only, and a real replicate runs it on its own draws.
edi_ok = requireNamespace("EDI", quietly = TRUE)
score_ok = edi_ok && ft$cal_class_has_private_method("InferenceOrdinalKKCLMM", "compute_clmm_score_rand_pval")

test_that("roster and runner: rand_score is a size test without a CI, for the KK CLMM classes only (installed EDI)", {
	skip_if_not(edi_ok, "EDI not installed")
	st = new.env(parent = globalenv())
	st$script_dir = cal_dir
	suppressPackageStartupMessages(library(EDI))
	sys.source(file.path(cal_dir, "calibration_study_stats.R"), envir = st)
	sys.source(file.path(cal_dir, "calibration_study_common.R"), envir = st)
	sys.source(file.path(cal_dir, "build_calibration_study_roster.R"), envir = st)
	r = st$cal_roster_enumerate("ordinal", "DesignSeqOneByOneKK14", 50L)
	des = st$cal_study_throwaway_design("ordinal", "DesignSeqOneByOneKK14", 50L)
	for (k in seq_len(nrow(r))) {
		tk = st$cal_study_task_list(des, r$inf_class[[k]], st$CAL_STUDY_TIER1_METHODS)   # the runner's (v1.0.7-TODO-219)
		m = vapply(tk, `[[`, "", "method")
		n_rs = sum(m == "rand_score")
		if (r$inf_class[[k]] %in% CLMM_CLASSES && score_ok) expect_identical(n_rs, sum(m == "rand"), info = r$inf_class[[k]])
		else expect_identical(n_rs, 0L, info = r$inf_class[[k]])
		expect_identical(r$n_size[[k]], length(tk))
		expect_identical(r$n_cov[[k]], sum(!(m %in% c("rand", "rand_score"))))
	}
	# An EDI without the statistic (the campaign 2026-11-15-e36c7710 commit): no rand_score task, and nothing errors.
	if (!score_ok) expect_false(any(vapply(get("cal_task_list", envir = globalenv())(des, "InferenceOrdinalKKCLMM", st$CAL_STUDY_TIER1_METHODS),
		`[[`, "", "method") == "rand_score"))
})

test_that("a real replicate runs rand and rand_score, each on its own draws, and writes p-values without a CI (installed EDI with the statistic)", {
	# DECISION-v1.1.0-TODO-299ao (a): the two randomization tasks of a replicate use independent draws; each row is
	# checked on its own (valid, reproducible, unaffected by the other task) instead of for identical draws.
	skip_if_not(score_ok, "installed EDI has no compute_rand_two_sided_pval(type = \"score\") for the KK CLMM classes")
	st = new.env(parent = globalenv())
	st$script_dir = cal_dir
	suppressPackageStartupMessages(library(EDI))
	sys.source(file.path(cal_dir, "calibration_study_common.R"), envir = st)
	# calibration_study_common.R source()s the fast-tier core into the global environment, as the runner does.
	g = globalenv()
	old_formulas = g$CAL_FORMULAS
	g$CAL_FORMULAS = list(~ 1)   # one formula keeps the default randomization p-value to one refit pass
	on.exit(g$CAL_FORMULAS <- old_formulas, add = TRUE)
	# cal_study_throwaway_design() calls set.seed(1), so each call below starts the same replicate from the same RNG state.
	run = function(methods) {
		des = st$cal_study_throwaway_design("ordinal", "DesignSeqOneByOneKK14", 50L)
		list(des = des, tab = g$cal_run_tasks(des, "InferenceOrdinalKKCLMM", methods = methods, pval_only = c("rand", "rand_score")))
	}
	both = run(c("rand", "rand_score"))
	tab = both$tab
	expect_identical(tab$method, c("rand", "rand_score"))
	for (m in c("rand", "rand_score")) {
		r = tab[tab$method == m, ]
		expect_identical(r$status, "ok", info = m)
		expect_true(is.finite(r$pval) && r$pval > 0 && r$pval <= 1, info = m)
		expect_true(is.na(r$ci_a) && is.na(r$ci_b), info = m)
	}
	expect_identical(tab$estimate[tab$method == "rand_score"], tab$estimate[tab$method == "rand"])
	# With no seed passed to cal_run_tasks(), both tasks' objects resolve seed = "auto" to the design's one session
	# seed (DECISION-v1.1.0-TODO-328), so they share one cached draw set; the campaign runner keeps them independent
	# by giving the extra procedure its own seed (cal_task_seed()).
	expect_identical(length(both$des$.__enclos_env__$private$permutations_cache), 1L)
	# Each row is reproducible: the same replicate run again gives the same p-values.
	expect_identical(run(c("rand", "rand_score"))$tab$pval, tab$pval)
	# rand on its own gives its row's p-value: running rand_score next to it does not change rand's draws.
	alone = run("rand")$tab
	expect_identical(alone$method, "rand")
	expect_identical(alone$pval, tab$pval[tab$method == "rand"])
})
