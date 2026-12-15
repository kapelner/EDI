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

# v1.1.0-TODO-323: a follow-up of a completed calibration campaign re-runs only its `slower` convergence cells
# (null effect) at more sample sizes with more replicates (plan_calibration_followup.R select), on the same planner and
# shard machinery (plan_calibration_study.R --units --no-confirm), and refits the verdicts on the parent's points plus
# the new ones (plan_calibration_followup.R combine, then convergence_calibration_study.R). Synthetic parent campaign;
# every script runs as the workflow runs it (Rscript, no EDI).

fu_cal_dir = local({
	dir = normalizePath(testthat::test_path(), mustWork = FALSE)
	out = NA_character_
	for (i in 1:8) {
		d = file.path(dir, "R", "package_tests", "calibration")
		if (file.exists(file.path(d, "plan_calibration_followup.R"))) { out = d; break }
		dir = dirname(dir)
	}
	out
})
skip_if(is.na(fu_cal_dir), "calibration scripts not found")
fu_env = new.env(parent = globalenv())
sys.source(file.path(fu_cal_dir, "calibration_study_stats.R"), envir = fu_env)

fu_run = function(script, args) {
	res = suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c(shQuote(file.path(fu_cal_dir, script)), args), stdout = TRUE, stderr = TRUE))
	list(res = res, status = attr(res, "status"))
}

# Tests rows of one class x procedure at sizes ns: size 0.05 + err(n) on n_p replicates, coverage 0.95, fit_secs secs per rep.
fu_tests = function(cls, proc, ns, err, n_p = 1e5, effect = "null", secs = 0.02, stage = "screen") {
	u = fu_env$cal_stats_u_cols()
	d = data.frame(response_type = "continuous", design = "DesignFixedBernoulli", prob_T = 0.5, inf_class = cls, formula = "~.",
		n = ns, n_nominal = ns, effect_label = effect, stage = stage, inf_procedure = proc, reps = n_p, n_p = n_p,
		rej = round(n_p * (0.05 + err)), rej10 = 0, n_ci = n_p, cov = round(n_p * 0.95), fit_secs = secs * n_p * ns / 50,
		stringsAsFactors = FALSE)
	d[u] = lapply(seq_along(u), function(j) 0L)
	d
}
fu_est = function(cls, ns, n_est = 1e5, effect = "null") {
	data.frame(response_type = "continuous", design = "DesignFixedBernoulli", prob_T = 0.5, inf_class = cls, formula = "~.", n = ns,
		n_nominal = ns, effect_label = effect, stage = "screen", null_value = 0, estimand_true = 0, reps = n_est, n_est = n_est,
		n_below = n_est / 2, n_above = n_est / 2, sum_d = 0, sum_d2 = n_est * 50 / ns, stringsAsFactors = FALSE)
}

# A completed parent: InferenceContinLin's wald size converges at n^-1/2 (slower than the registry's 1), InferenceContinOLS's
# at n^-1 (consistent), and Lin's coverage at a power effect is also slower (a power cell: no truth at new sizes).
fu_parent = function() {
	p = tempfile("fuparent")
	dir.create(file.path(p, "stats"), recursive = TRUE)
	ns = c(50L, 200L, 1000L)
	tests = rbind(fu_tests("InferenceContinLin", "wald", ns, 0.3 / sqrt(ns)), fu_tests("InferenceContinOLS", "wald", ns, 2.5 / ns))
	pw = fu_tests("InferenceContinLin", "wald", c(50L, 200L), 0, effect = "power20")
	pw$cov = round(pw$n_ci * (0.95 - 0.3 / sqrt(pw$n)))
	fu_env$cal_stats_write(rbind(tests, pw), file.path(p, "stats", "tests.csv.gz"))
	fu_env$cal_stats_write(rbind(fu_est("InferenceContinLin", ns), fu_est("InferenceContinOLS", ns)), file.path(p, "stats", "est.csv.gz"))
	utils::write.csv(data.frame(response_type = "continuous", design = "DesignFixedBernoulli", matched = FALSE,
		inf_class = c("InferenceContinLin", "InferenceContinOLS"), n_size = 1L, n_cov = 1L, secs_n50 = 0.02, design_rank = 1L),
		file.path(p, "roster.csv"), row.names = FALSE)
	pl = expand.grid(n = ns, inf_class = c("InferenceContinLin", "InferenceContinOLS"), stringsAsFactors = FALSE)
	utils::write.csv(data.frame(rank = seq_len(nrow(pl)), response_type = "continuous", design = "DesignFixedBernoulli", family = "iid",
		n = pl$n, effect = "null", inf_class = pl$inf_class, reps = 1000L, n_tests = 2L), file.path(p, "plan.csv"), row.names = FALSE)
	r = fu_run("convergence_calibration_study.R", c("--stats-dir", shQuote(file.path(p, "stats")), "--out-dir", shQuote(file.path(p, "summary")), "--final"))
	stopifnot(is.null(r$status))
	writeLines("complete", file.path(p, "status.txt"))
	p
}

test_that("select re-runs only the null slower cells, at the new sizes, with a justified replicate count", {
	p = fu_parent()
	conv = read_csv_fast(file.path(p, "summary", "convergence_summary.csv"), stringsAsFactors = FALSE)
	expect_identical(conv$verdict[conv$metric == "size" & conv$inf_class == "InferenceContinLin"], "slower")
	expect_identical(conv$verdict[conv$metric == "size" & conv$inf_class == "InferenceContinOLS"], "consistent")
	f = tempfile("fudir")
	r = fu_run("plan_calibration_followup.R", c("select", "--parent-dir", shQuote(p), "--followup-dir", shQuote(f), "--budget-core-hours", "0",
		"--meta-out", shQuote(file.path(f, "meta.txt"))))
	expect_null(r$status, info = paste(r$res, collapse = "\n"))
	u = read_csv_fast(file.path(f, "units.csv"), stringsAsFactors = FALSE)
	expect_identical(unique(u$inf_class), "InferenceContinLin")
	expect_identical(u$n, c(100L, 400L, 2000L, 5000L))
	expect_true(all(u$effect == "null"))
	expect_true(all(u$rep_from == 1L))
	expect_true(all(u$reps >= 1000L & u$reps <= 5000L))
	expect_true(all(u$cost_est > 0))
	# The replicate count resolves the gap between the slower fit (order 1/2) and the registry's order (1) at each size.
	cell = conv[conv$metric == "size" & conv$inf_class == "InferenceContinLin", ]
	gap = function(n) abs(cell$err_at_n_ref) * abs((n / cell$n_ref)^(-cell$a_hat) - (n / cell$n_ref)^(-1))
	want = pmin(5000, pmax(1000, ceiling((stats::qnorm(0.975) + stats::qnorm(0.8))^2 * 0.05 * 0.95 / gap(u$n)^2)))
	expect_equal(u$reps, as.integer(want))
	cells = read_csv_fast(file.path(f, "followup_cells.csv"), stringsAsFactors = FALSE)
	expect_true(all(cells$selected[cells$effect_label == "null" & cells$metric == "size"]))
	expect_match(cells$reason[cells$effect_label == "power20"], "power effect")
	meta = readLines(file.path(f, "meta.txt"))
	expect_true(any(grepl("^units=1$", meta)))
	expect_true(any(grepl("^unit_ns=4$", meta)))
	# Frozen: a second select keeps units.csv even with other options.
	r2 = fu_run("plan_calibration_followup.R", c("select", "--parent-dir", shQuote(p), "--followup-dir", shQuote(f), "--ns", "300"))
	expect_true(any(grepl("frozen", r2$res)))
	expect_identical(read_csv_fast(file.path(f, "units.csv"), stringsAsFactors = FALSE)$n, c(100L, 400L, 2000L, 5000L))
	# A per-replicate cost cap drops the sizes above it; a size the parent ran gets replicates above the parent's.
	f3 = tempfile("fudir")
	fu_run("plan_calibration_followup.R", c("select", "--parent-dir", shQuote(p), "--followup-dir", shQuote(f3), "--ns", "1000,5000",
		"--max-secs-per-rep", "1", "--budget-core-hours", "0"))
	u3 = read_csv_fast(file.path(f3, "units.csv"), stringsAsFactors = FALSE)
	expect_identical(u3$n, 1000L)
	expect_identical(u3$rep_from, 1001L)
})

test_that("the planner plans the follow-up's units only, without confirmation; combine refits on all the points", {
	p = fu_parent()
	f = tempfile("fudir")
	fu_run("plan_calibration_followup.R", c("select", "--parent-dir", shQuote(p), "--followup-dir", shQuote(f), "--budget-core-hours", "0"))
	u = read_csv_fast(file.path(f, "units.csv"), stringsAsFactors = FALSE)
	# A confirm_cells.csv in the follow-up's summary is ignored with --no-confirm.
	dir.create(file.path(f, "summary"))
	utils::write.csv(data.frame(response_type = "continuous", design = "DesignFixedBernoulli", prob_T = 0.5, inf_class = "InferenceContinLin",
		formula = "~.", n = 100, n_nominal = 100, inf_procedure = "wald", effect_label = "null", metric = "size", level = 0.05, rule = "rate",
		p = 0, q = 0), file.path(f, "summary", "confirm_cells.csv"), row.names = FALSE)
	r = fu_run("plan_calibration_study.R", c("--campaign-dir", shQuote(f), "--roster", shQuote(file.path(p, "roster.csv")), "--units",
		shQuote(file.path(f, "units.csv")), "--no-confirm", "--slow-unit-cap-secs", "0", "--wave-size", "256", "--meta-out", shQuote(file.path(f, "meta.txt")),
		"--plan-out", shQuote(file.path(f, "plan.csv"))))
	expect_null(r$status, info = paste(r$res, collapse = "\n"))
	json = grep("^\\{\"include\"", r$res, value = TRUE)
	expect_length(json, 1L)
	ids = regmatches(json, gregexpr("\"id\":\"[^\"]+\"", json))[[1L]]
	expect_true(all(grepl("-null-ContinLin-r", ids)))
	expect_false(any(grepl("confirm", ids)))
	ns_planned = as.integer(sub("^.*-n([0-9]+)-.*$", "\\1", ids))
	expect_setequal(unique(ns_planned), c(100L, 400L, 2000L, 5000L))
	meta = readLines(file.path(f, "meta.txt"))
	expect_true(any(meta == "units=4"))
	expect_true(any(meta == sprintf("reps_total=%d", sum(u$reps))))
	plan = read_csv_fast(file.path(f, "plan.csv"), stringsAsFactors = FALSE)
	expect_identical(plan$n, c(100L, 400L, 2000L, 5000L))
	expect_true("rep_from" %in% names(plan))
	# The follow-up's shards' statistics (the order-1/2 excess continues), combined with the parent's, refit on 7 sizes.
	dir.create(file.path(f, "stats"))
	fns = c(100L, 400L, 2000L, 5000L)
	fu_env$cal_stats_write(fu_tests("InferenceContinLin", "wald", fns, 0.3 / sqrt(fns), n_p = 1e5), file.path(f, "stats", "tests.csv.gz"))
	fu_env$cal_stats_write(fu_est("InferenceContinLin", fns), file.path(f, "stats", "est.csv.gz"))
	w = tempfile("fucomb")
	r = fu_run("plan_calibration_followup.R", c("combine", "--parent-dir", shQuote(p), "--followup-dir", shQuote(f), "--out-dir", shQuote(w)))
	expect_null(r$status, info = paste(r$res, collapse = "\n"))
	cp = read_csv_fast(file.path(w, "plan.csv"), stringsAsFactors = FALSE)
	expect_equal(nrow(cp), 6L + 4L)
	ct = fu_env$cal_stats_read(file.path(w, "stats", "tests.csv.gz"))
	expect_equal(nrow(ct), nrow(fu_env$cal_stats_read(file.path(p, "stats", "tests.csv.gz"))) + 4L)
	r = fu_run("convergence_calibration_study.R", c("--stats-dir", shQuote(file.path(w, "stats")), "--out-dir", shQuote(file.path(w, "summary")),
		"--plan", shQuote(file.path(w, "plan.csv")), "--final"))
	expect_null(r$status, info = paste(r$res, collapse = "\n"))
	s = read_csv_fast(file.path(w, "summary", "convergence_summary.csv"), stringsAsFactors = FALSE)
	lin = s[s$metric == "size" & s$inf_class == "InferenceContinLin" & s$effect_label == "null", ]
	expect_identical(lin$n_values, "50;100;200;400;1000;2000;5000")
	expect_identical(lin$verdict, "slower")
	expect_equal(lin$a_hat, 0.5, tolerance = 0.05)
})
