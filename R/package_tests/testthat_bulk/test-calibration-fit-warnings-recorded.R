# v1.1.0-TODO-327: the calibration harness records each fit's warnings instead of discarding them. cal_run_tasks()
# writes the warning keys of each call phase (warn_est, warn_ci, warn_pval); cal_stats_from_rows() counts, per cell, the
# rows with each warning kind (optional columns: stats without them still merge and analyse); analyze_calibration_study.R
# reports them (warnings_summary.csv, a "Fit warnings" section listing the cells with model-changing warnings), the
# README gets a warnings page and class-page tables, and the triage annotates its groups. Report only, no gating.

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

warn_cal_dir = function() {
	dir = normalizePath(testthat::test_path(), mustWork = FALSE)
	for (i in 1:8) {
		d = file.path(dir, "R", "package_tests", "calibration")
		if (file.exists(file.path(d, "analyze_calibration_study.R"))) return(d)
		dir = dirname(dir)
	}
	NA_character_
}
cal_dir = warn_cal_dir()
skip_if(is.na(cal_dir), "calibration scripts not found")
rscript = file.path(R.home("bin"), "Rscript")
run_script = function(script, ...) suppressWarnings(system2(rscript, c(shQuote(file.path(cal_dir, script)), ...), stdout = TRUE, stderr = TRUE))
st = new.env()
sys.source(file.path(cal_dir, "calibration_study_stats.R"), envir = st)
ft = new.env()
sys.source(file.path(cal_dir, "calibration_fast_tier_common.R"), envir = ft)   # needs nothing from EDI at source time

test_that("warning keys: the condition class, or a digit-free message key for an unclassed warning", {
	w = structure(class = c("edi_covariate_dropped_warning", "warning", "condition"), list(message = "x", call = NULL))
	expect_identical(ft$cal_warning_key(w), "edi_covariate_dropped_warning")
	k1 = ft$cal_warning_key(simpleWarning("glm.fit: fitted probabilities numerically 0 or 1 occurred"))
	expect_identical(k1, "simpleWarning:glm.fit_fitted_probabilities_numerically_or_occurred")
	# Numbers that vary by replicate do not split one warning into many keys.
	expect_identical(ft$cal_warning_key(simpleWarning("Loglik converged before variable  3 ; coefficient may be infinite.")),
		ft$cal_warning_key(simpleWarning("Loglik converged before variable  12 ; coefficient may be infinite.")))
	expect_identical(ft$cal_warning_keys_text(c("a", "b", "a")), "a|b")
	expect_identical(ft$cal_warning_keys_text(character()), "")
})

test_that("warning kinds keep refusals apart from fallbacks and name the model-changing ones", {
	k = c("edi_covariate_dropped_warning", "edi_no_covariates_left_warning", "edi_unsupported_procedure",
		"edi_lik_ci_wald_fallback", "edi_binomial_mle_boundary_warning", "edi_logistic_separation_warning",
		"simpleWarning:glm.fit_fitted_probabilities_numerically_or_occurred", "simpleWarning:glm.fit_algorithm_did_not_converge",
		"simpleWarning:loglik_converged_before_variable_coefficient_may_be_infinite", "edi_wald_unavailable_warning",
		"edi_bootstrap_bca_boundary_warning", "simpleWarning:nans_produced")
	expect_identical(st$cal_warning_kind(k), c("covariate_dropped", "covariate_dropped", "refusal", "procedure_fallback", "boundary",
		"boundary", "boundary", "nonconvergence", "boundary", "unavailable", "unavailable", "other"))
	expect_true(all(st$CAL_WARN_MODEL_CHANGING %in% st$CAL_WARN_KINDS))
	expect_false(any(c("refusal", "unavailable", "other") %in% st$CAL_WARN_MODEL_CHANGING))
})

# Study-shaped rows of one cell (two procedures) over `reps` replicates; `drop_reps` are the replicates whose fit dropped
# covariates (estimate phase, every procedure of the replicate); rep 1's score p-value also hit a boundary warning.
warn_rows = function(reps = 1:10, drop_reps = 1:8, with_warn = TRUE) {
	d = expand.grid(rep = reps, inf_procedure = c("score", "lik_ratio"), stringsAsFactors = FALSE)
	d = data.frame(response_type = "incidence", design = "DesignFixedBernoulli", prob_T = 0.5,
		inf_class = "InferenceIncidBinomialIdentityRiskDiff", formula = "~.", n = 1000L, n_nominal = 1000L, effect_label = "null",
		stage = "screen", d, beta_T_hat = 0.01, ci_beta_T_a = -0.05, ci_beta_T_b = 0.07, pval = 0.5, null_value = 0, estimand_true = 0,
		fit_secs = 1, status = "ok", stringsAsFactors = FALSE)
	if (with_warn) {
		d$warn_est = ifelse(d$rep %in% drop_reps, "edi_covariate_dropped_warning", "")
		d$warn_ci = ""
		d$warn_pval = ifelse(d$rep == 1L & d$inf_procedure == "score", "edi_binomial_mle_boundary_warning|edi_unsupported_procedure", "")
	}
	d
}

test_that("cal_stats_from_rows counts rows per warning kind; rows without warning columns give no warning columns", {
	s = st$cal_stats_from_rows(warn_rows())
	sc = s$tests[s$tests$inf_procedure == "score", ]
	expect_identical(as.numeric(sc[, c("warn_any", "warn_covariate_dropped", "warn_boundary", "warn_refusal", "warn_other")]), c(8, 8, 1, 1, 0))
	lr = s$tests[s$tests$inf_procedure == "lik_ratio", ]
	expect_identical(as.numeric(lr[, c("warn_any", "warn_covariate_dropped", "warn_boundary")]), c(8, 8, 0))
	# est: one row per replicate, estimate phase only.
	expect_identical(as.numeric(s$est[, c("reps", "warn_any", "warn_covariate_dropped", "warn_boundary")]), c(10, 8, 8, 0))
	old = st$cal_stats_from_rows(warn_rows(with_warn = FALSE))
	expect_false(any(st$CAL_WARN_STATS_COLS %in% c(names(old$tests), names(old$est))))
	# NA (a CSV round trip of "") is no warning.
	d = warn_rows(); d$warn_ci = NA_character_
	expect_identical(st$cal_stats_from_rows(d)$tests$warn_any, s$tests$warn_any)
})

test_that("merging old stats with new keeps a total NA (not reported), new with new sums", {
	new1 = st$cal_stats_from_rows(warn_rows(1:10))
	new2 = st$cal_stats_from_rows(warn_rows(11:20, drop_reps = 11))
	old = st$cal_stats_from_rows(warn_rows(21:30, with_warn = FALSE))
	m = st$cal_stats_merge(list(new1$tests, new2$tests), "tests")
	expect_identical(m$warn_covariate_dropped[m$inf_procedure == "score"], 9)
	expect_identical(m$reps[m$inf_procedure == "score"], 20)
	mo = st$cal_stats_merge(list(old$tests, new1$tests), "tests")
	expect_true(all(is.na(mo$warn_any)))
	expect_identical(mo$reps[mo$inf_procedure == "score"], 20)
	me = st$cal_stats_merge(list(old$est, new1$est), "est")
	expect_true(all(is.na(me$warn_covariate_dropped)))
	expect_identical(st$cal_warn_flags(mo), c("", ""))   # NA is "not reported", never a flag
	f = st$cal_warn_flags(m)
	expect_identical(f[m$inf_procedure == "score"], "covariate_dropped (9/20)")
	expect_identical(st$cal_warn_flags(m, share = 0.5), c("", ""))
})

# A synthetic campaign from rows: write its stats, analyze, render.
warn_campaign = function(rows) {
	root = tempfile("calwarn")
	id = "2026-12-15-0000bbbb"
	cdir = file.path(root, "campaigns", id)
	dir.create(file.path(cdir, "stats"), recursive = TRUE)
	s = st$cal_stats_from_rows(rows)
	st$cal_stats_write(s$tests, file.path(cdir, "stats", "tests.csv.gz"))
	st$cal_stats_write(s$est, file.path(cdir, "stats", "est.csv.gz"))
	acc = file.path(root, "accepted.csv")
	writeLines("response_type,design,prob_T,inf_class,inf_procedure,formula,n,metric,accepted_level,reason", acc)
	writeLines(c("SHA=0123456789abcdef0123456789abcdef01234567", "STARTED=2026-12-15T00:00Z"), file.path(cdir, "campaign.env"))
	writeLines("complete", file.path(cdir, "status.txt"))
	writeLines("12345", file.path(cdir, "runs.txt"))
	writeLines(c("### Null treatment effect (beta_T = 0)", "", "#### Incidence", "", "<picture>p</picture>", ""), file.path(cdir, "figures.md"))
	list(root = root, cdir = cdir, acc = acc, id = id)
}
analyze = function(cc, ...) {
	out = file.path(cc$cdir, "summary")
	res = run_script("analyze_calibration_study.R", "--stats-dir", shQuote(file.path(cc$cdir, "stats")), "--out-dir", shQuote(out),
		"--accepted", shQuote(cc$acc), "--final", ...)
	expect_null(attr(res, "status"), info = paste(res, collapse = "\n"))
	out
}
long_rows = function(with_warn = TRUE) warn_rows(1:40, drop_reps = 1:30, with_warn = with_warn)

test_that("the summary lists cells with model-changing warnings, reported only; the README and triage carry them", {
	cc = warn_campaign(long_rows())
	out = analyze(cc)
	ws = read_csv_fast(file.path(out, "warnings_summary.csv"), stringsAsFactors = FALSE, colClasses = c(formula = "character"))
	expect_setequal(ws$inf_procedure, c("score", "lik_ratio"))
	expect_identical(ws$warn_flags[ws$inf_procedure == "lik_ratio"], "covariate_dropped (30/40)")
	md = readLines(file.path(out, "calibration_summary.md"))
	expect_true(any(md == "### Fit warnings (reported, not gated)"))
	expect_true(any(grepl("more than 0.05 of the rows: \\*\\*2\\*\\*", md)))
	expect_true(any(grepl("IncidBinomialIdentityRiskDiff \\| lik_ratio \\| ~\\. \\| 1000 \\| null \\| covariate_dropped \\(30/40\\)", md)))
	expect_identical(readLines(file.path(out, "gate_failures.txt")), "0")   # never gated
	# --warn-share moves the flag threshold.
	out2 = analyze(warn_campaign(long_rows()), "--warn-share", "0.9")
	expect_true(any(grepl("more than 0.9 of the rows: \\*\\*0\\*\\*", readLines(file.path(out2, "calibration_summary.md")))))
	res = run_script("render_calibration_study_readme.R", "--results-dir", shQuote(cc$root), "--campaign", cc$id, "--repo", "owner/repo")
	expect_null(attr(res, "status"), info = paste(res, collapse = "\n"))
	pg = readLines(file.path(cc$cdir, "warnings.md"))
	expect_true(any(grepl("covariate_dropped (30/40)", pg, fixed = TRUE)))
	expect_true(any(grepl("(warnings.md)", readLines(file.path(cc$cdir, "README.md")), fixed = TRUE)))
	expect_true(any(grepl("warnings_summary.csv", readLines(file.path(cc$cdir, "data.md")), fixed = TRUE)))
	if (file.exists(file.path(cc$cdir, "class-IncidBinomialIdentityRiskDiff.md")))
		expect_true(any(grepl("Fit warnings: 2 cell", readLines(file.path(cc$cdir, "class-IncidBinomialIdentityRiskDiff.md")), fixed = TRUE)))
	# Triage: a failing group's cells carry their model-changing warnings.
	tr_env = new.env()
	sys.source(file.path(cal_dir, "calibration_study_triage.R"), envir = tr_env)
	expect_identical(tr_env$cal_triage_warning_summary(c("covariate_dropped (30/40)", "", "covariate_dropped (3/40); boundary (5/40)")),
		"covariate_dropped: 2/3 cells; boundary: 1/3 cells")
	expect_identical(tr_env$cal_triage_warning_summary(c("", NA)), "")
	expect_true("warnings" %in% tr_env$CAL_TRIAGE_COLS)
	tr = read_csv_fast(file.path(out, "triage.csv"), stringsAsFactors = FALSE)
	expect_true("warnings" %in% names(tr))
})

test_that("stats without warning columns still analyse and say the warnings were not recorded", {
	cc = warn_campaign(long_rows(with_warn = FALSE))
	out = analyze(cc)
	md = readLines(file.path(out, "calibration_summary.md"))
	expect_true(any(grepl("^Not recorded: these statistics come from shards that predate the warning columns", md)))
	expect_identical(nrow(read_csv_fast(file.path(out, "warnings_summary.csv"), stringsAsFactors = FALSE)), 0L)
	res = run_script("render_calibration_study_readme.R", "--results-dir", shQuote(cc$root), "--campaign", cc$id, "--repo", "owner/repo")
	expect_null(attr(res, "status"), info = paste(res, collapse = "\n"))
	expect_true(file.exists(file.path(cc$cdir, "warnings.md")))
})

edi_ok = requireNamespace("EDI", quietly = TRUE)

test_that("cal_run_tasks records and muffles the warnings of each phase (installed EDI)", {
	skip_if_not(edi_ok, "EDI not installed")
	suppressPackageStartupMessages(library(EDI))
	sc = new.env(parent = globalenv())
	sc$script_dir = cal_dir
	sys.source(file.path(cal_dir, "calibration_study_stats.R"), envir = sc)
	sys.source(file.path(cal_dir, "calibration_study_common.R"), envir = sc)
	# x1 separates y perfectly: the logistic `~ .` fit warns (separation / dropped covariate), `~ 1` does not.
	set.seed(3L)
	n = 60L
	X = data.frame(x1 = stats::rnorm(n), x2 = stats::rbinom(n, 1L, 0.5))
	des = get("cal_new_design", envir = sc)("DesignFixedBernoulli", "incidence", n, X)
	des$add_all_subject_responses(as.integer(X$x1 > 0))
	tab = NULL
	expect_no_warning(tab <- get("cal_run_tasks", envir = sc)(des, "InferenceIncidLogRegr", methods = "wald"))
	expect_true(all(c("warn_est", "warn_ci", "warn_pval") %in% names(tab)))
	expect_true(all(!is.na(tab$warn_est)))
	dot = tab$formula == "~."
	# The fit drops x1 and refits (a warning EDI raises once, in the estimate phase); `~ 1` raises nothing.
	expect_match(tab$warn_est[dot], "edi_covariate_dropped_warning", fixed = TRUE)
	expect_identical(paste0(tab$warn_est[!dot], tab$warn_ci[!dot], tab$warn_pval[!dot]), "")
	s = sc$cal_stats_from_rows(data.frame(response_type = "incidence", design = "DesignFixedBernoulli", prob_T = 0.5,
		inf_class = tab$inference_class, formula = tab$formula, n = n, n_nominal = n, effect_label = "null", stage = "screen",
		inf_procedure = tab$method, rep = 1L, beta_T_hat = tab$estimate, ci_beta_T_a = tab$ci_a, ci_beta_T_b = tab$ci_b,
		pval = tab$pval, null_value = tab$null_value, fit_secs = tab$fit_secs, tab[c("warn_est", "warn_ci", "warn_pval")],
		stringsAsFactors = FALSE))
	expect_identical(s$tests$warn_covariate_dropped[order(s$tests$formula)], c(1, 0))   # "~." sorts before "~1"
})
