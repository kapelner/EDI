#!/usr/bin/env Rscript
# Targeted follow-up of a completed calibration campaign (v1.1.0-TODO-323, owner request 2026-12-15): re-run only the cells
# whose convergence verdict is `slower` at more sample sizes and with more replicates, then refit their verdicts on the
# campaign's points plus the new ones. No EDI needed. Two subcommands, both run by .github/workflows/calibration-study.yml
# when it is dispatched with `followup_of: <campaign>` (a follow-up is a campaign directory of its own, id
# <date>-fu-<parent sha8>, simulated at the PARENT's pinned commit so its points are comparable with the parent's):
#
#   select   reads the parent's summary/convergence_summary.csv and stats, picks the units to re-run and writes
#            <followup-dir>/units.csv (the planner's --units file) and <followup-dir>/followup_cells.csv (every slower cell
#            and whether it was selected, and why not). Frozen once written: a later wave reuses units.csv (--refresh
#            recomputes it). Prints a summary and, with --meta-out, key=value lines (units, unit_ns, reps, core_hours,
#            shard_hours, ...).
#   combine  merges the parent's and the follow-up's statistics (cal_stats_merge) into <out-dir>/stats/ and writes
#            <out-dir>/plan.csv (the parent's plan plus the follow-up's units), so convergence_calibration_study.R refits
#            every verdict on all the points and analyze_calibration_study.R re-runs the gate on them.
#
# Selection (select):
#   * cells: verdict `slower`, metric in --metrics (default size, coverage, bias: the metrics the gate's rate check reads),
#     effect `null` only. Power-effect cells are left out: their coverage and bias are measured against a true estimand
#     value that calibrate_study_truths.R computes per n, and there is none at the new n (calibration_study_truths.csv
#     has n = 50 and 200 only), so a power cell would have no coverage or bias at the follow-up's sizes.
#   * units: a cell's class runs all its procedures and formulas in one fit, so the unit is (response type, design label,
#     class) x each n of --ns (default 100, 400, 2000, 5000; a size the parent already ran gets fresh replicates above the
#     parent's, never the same seeds). Priority (--priority): "significance" (default) = the smallest likelihood-ratio
#     p-value among the unit's slower cells first (the strongest evidence of a slower rate), "borderline" = the largest
#     (the verdicts closest to the 0.05 line, the ones more points are most likely to change); then more slower cells,
#     then cheaper. On campaign 2026-11-15-e36c7710 significance-first picks mostly cells whose error does not shrink at
#     all (a_hat near 0), which need only the minimum replicates; borderline-first spends the budget on fewer, closer calls.
#   * replicates per (unit, n), from the unit's highest-priority cell: enough to tell its fitted slower curve from the
#     registry's order at that n. Both curves are anchored at the cell's fitted error at its smallest n_eff (err_at_n_ref,
#     n_ref); at n they predict e_slow = err_ref (n_eff / n_ref)^-a_hat and e_exp = err_ref (n_eff / n_ref)^-a0, and
#     R = (z_0.975 + z_power)^2 var1 / (e_slow - e_exp)^2, with var1 = p0 (1 - p0) for size (p0 0.05) and coverage
#     (0.95) and, for bias, the parent's per-replicate variance at its largest n scaled by n_eff_largest / n_eff. Clamped to
#     [--min-reps, --max-reps] (defaults 1,000 and 5,000; 5,000 is the confirmation stage's count, size MC SE 0.0031).
#     Why not one fixed count: the excess an O(n^-1) cell still has at n = 2000 is about 0.001 (2.5 / n), below what any
#     feasible replicate count resolves (R ~ 360,000 for 2.8 MC SE); what the follow-up CAN resolve is the gap between the
#     slower fit and the expected order, which is usually 0.005-0.01 at n = 2000-5000, i.e. a few thousand replicates.
#   * cost: the parent's measured single-core seconds per replicate of the class on that design (tests.csv.gz fit_secs /
#     reps over its formulas and procedures), interpolated in log n between the parent's sizes and extrapolated above its
#     largest n with the measured slope between its two largest sizes (at least 1, at most 3). A (unit, n) above
#     --max-secs-per-rep (default 300) is dropped; units are then taken in priority order while their total fits
#     --budget-core-hours (default 2,000; 0 = no budget), at most --max-units (0 = no cap). Shard-hours = core-hours / 4
#     cores per shard, times 1.2 for job setup (about 5 minutes per 25-minute shard).
#
# Usage:
#   Rscript R/package_tests/calibration/plan_calibration_followup.R select --parent-dir DIR --followup-dir DIR \
#     [--ns 100,400,2000,5000] [--metrics size,coverage,bias] [--min-reps 1000] [--max-reps 5000] [--power 0.8] \
#     [--max-secs-per-rep 300] [--budget-core-hours 2000] [--max-units 0] [--priority significance|borderline] [--refresh] \
#     [--meta-out FILE]
#   Rscript R/package_tests/calibration/plan_calibration_followup.R combine --parent-dir DIR --followup-dir DIR --out-dir DIR

if (!exists("read_csv_fast", mode = "function")) local({
	script = sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
	for (d in c(getwd(), if (!is.na(script)) dirname(script))) {
		top = tryCatch(suppressWarnings(system2("git", c("-C", shQuote(d), "rev-parse", "--show-toplevel"), stdout = TRUE, stderr = FALSE)), error = function(e) character())
		helper = if (length(top)) file.path(top[1], "R", "package_tests", "read_csv_fast.R") else ""
		if (nzchar(helper) && file.exists(helper)) { sys.source(helper, envir = parent.env(environment())); break }
	}
	if (!exists("read_csv_fast", mode = "function")) stop("read_csv_fast.R not found: run from inside the EDI git checkout.", call. = FALSE)
})

FU_SHARD_CORES <- 4
FU_SETUP_FACTOR <- 1.2
FU_MAX_REP_ID <- 9999L   # screening replicate ids end below CAL_PLAN_CONFIRM_REP0 + 1

fu_split <- function(x) trimws(strsplit(x, ",", fixed = TRUE)[[1L]])

# Single-core seconds per replicate of each (response type, design label, n, class) in a stats tests table.
fu_unit_costs <- function(tests) {
	t <- tests[tests$stage == "screen" & tests$reps > 0, , drop = FALSE]
	t$design_label <- cal_plan_design_label(t$design, t$prob_T)
	rk <- paste(t$response_type, t$design_label, t$n_nominal, t$inf_class, t$formula, t$inf_procedure, sep = "\r")
	spr <- tapply(t$fit_secs, rk, sum) / tapply(t$reps, rk, sum)
	first <- t[!duplicated(rk), c("response_type", "design_label", "n_nominal", "inf_class")]
	first$spr <- as.numeric(spr[rk[!duplicated(rk)]])
	uk <- paste(first$response_type, first$design_label, first$n_nominal, first$inf_class, sep = "\r")
	out <- first[!duplicated(uk), c("response_type", "design_label", "n_nominal", "inf_class")]
	out$spr <- as.numeric(tapply(first$spr, uk, sum, na.rm = TRUE)[uk[!duplicated(uk)]])
	out
}

# Cost at each n for one unit, from its measured (n, spr) points (see the header).
fu_cost_at <- function(n_meas, spr_meas, n) {
	ok <- is.finite(spr_meas) & spr_meas > 0
	n_meas <- n_meas[ok]; spr_meas <- spr_meas[ok]
	if (!length(n_meas)) return(rep(NA_real_, length(n)))
	o <- order(n_meas); n_meas <- n_meas[o]; spr_meas <- spr_meas[o]
	if (length(n_meas) == 1L) return(spr_meas * n / n_meas)
	k <- length(n_meas)
	slope <- min(3, max(1, log(spr_meas[k] / spr_meas[k - 1L]) / log(n_meas[k] / n_meas[k - 1L])))
	vapply(n, function(x) {
		if (x >= n_meas[k]) return(spr_meas[k] * (x / n_meas[k])^slope)
		if (x <= n_meas[1L]) return(spr_meas[1L] * x / n_meas[1L])
		exp(stats::approx(log(n_meas), log(spr_meas), log(x))$y)
	}, numeric(1L))
}

fu_select <- function(parent_dir, followup_dir, ns, metrics, min_reps, max_reps, power, max_spr, budget_core_h, max_units,
		priority = "significance") {
	stopifnot(priority %in% c("significance", "borderline"))
	sgn <- if (priority == "significance") 1 else -1
	conv_path <- file.path(parent_dir, "summary", "convergence_summary.csv")
	if (!file.exists(conv_path)) stop("no convergence_summary.csv in ", parent_dir, "/summary: run convergence_calibration_study.R on the parent first")
	conv <- read_csv_fast(conv_path, stringsAsFactors = FALSE, colClasses = c(formula = "character"))
	conv$formula[is.na(conv$formula)] <- ""
	roster <- cal_plan_read_roster(file.path(parent_dir, "roster.csv"))
	tests <- cal_stats_prepare(cal_stats_read(file.path(parent_dir, "stats", "tests.csv.gz")))
	est <- cal_stats_prepare(cal_stats_read(file.path(parent_dir, "stats", "est.csv.gz")))
	plan <- if (file.exists(file.path(parent_dir, "plan.csv"))) read_csv_fast(file.path(parent_dir, "plan.csv"), stringsAsFactors = FALSE) else NULL
	slow <- conv[conv$verdict %in% "slower", , drop = FALSE]
	slow$design_label <- cal_plan_design_label(slow$design, slow$prob_T)
	slow$selected <- FALSE
	slow$reason <- ""
	slow$reason[!(slow$metric %in% metrics)] <- "metric not followed up"
	slow$reason[slow$reason == "" & slow$effect_label != "null"] <- "power effect: no true estimand at the follow-up's sizes"
	in_roster <- paste(slow$response_type, slow$design_label, slow$inf_class) %in% paste(roster$response_type, roster$design, roster$inf_class)
	slow$reason[slow$reason == "" & !in_roster] <- "class not in the parent's roster"
	cand <- slow[slow$reason == "", , drop = FALSE]
	z <- stats::qnorm(0.975) + stats::qnorm(power)
	# Per-replicate variance of the bias at the cell's largest n (est: SD of the estimate), for the bias cells' replicate count.
	ekey <- function(d) paste(d$response_type, d$design, d$prob_T, d$inf_class, d$formula, d$n_nominal, sep = "\r")
	e_null <- est[est$stage == "screen" & est$effect_label == "null" & est$n_est > 1, , drop = FALSE]
	e_var <- stats::setNames(pmax(e_null$sum_d2 - e_null$sum_d^2 / e_null$n_est, 0) / (e_null$n_est - 1), ekey(e_null))
	n_last <- function(x) as.numeric(sub("^.*;", "", x))
	cand$n_largest <- n_last(cand$n_values)
	cand$n_eff_largest <- n_last(cand$n_eff_values)
	cand$var_bias_largest <- unname(e_var[ekey(data.frame(response_type = cand$response_type, design = cand$design, prob_T = cand$prob_T,
		inf_class = cand$inf_class, formula = cand$formula, n_nominal = cand$n_largest))])
	reps_for <- function(cell, n) {
		ne <- n * cell$n_eff_largest / cell$n_largest
		a0 <- cell$expected_order; ah <- cell$a_hat; e0 <- abs(cell$err_at_n_ref); nr <- cell$n_ref
		if (!is.finite(a0) || !is.finite(ah) || !is.finite(e0) || !is.finite(nr) || nr <= 0) return(max_reps)
		delta <- abs(e0 * (ne / nr)^(-ah) - e0 * (ne / nr)^(-a0))
		var1 <- switch(cell$metric, size = 0.05 * 0.95, coverage = 0.95 * 0.05,
			bias = cell$var_bias_largest * cell$n_eff_largest / ne, NA_real_)
		if (!is.finite(var1) || !is.finite(delta) || delta <= 0) return(max_reps)
		as.integer(min(max_reps, max(min_reps, ceiling(z^2 * var1 / delta^2))))
	}
	# Units and their priority.
	cand$ukey <- paste(cand$response_type, cand$design_label, cand$inf_class, sep = "|")
	cand <- cand[order(sgn * cand$lr_p, -abs(cand$err_largest_n)), , drop = FALSE]
	ukeys <- unique(cand$ukey)
	costs <- fu_unit_costs(tests)
	ck <- paste(costs$response_type, costs$design_label, costs$inf_class, sep = "|")
	rows <- list(); info <- list()
	for (uk in ukeys) {
		cc <- cand[cand$ukey == uk, , drop = FALSE]
		top <- cc[1L, ]
		cm <- costs[ck == uk, , drop = FALSE]
		cost <- fu_cost_at(cm$n_nominal, cm$spr, ns)
		reps <- vapply(ns, function(n) reps_for(top, n), integer(1L))
		# A size the parent already ran: fresh replicates above the parent's.
		rep_from <- rep(1L, length(ns))
		if (!is.null(plan)) {
			pk <- cal_plan_key(plan$response_type, plan$design, plan$n, plan$effect, plan$inf_class)
			pr <- plan$reps[match(cal_plan_key(top$response_type, top$design_label, ns, "null", top$inf_class), pk)]
			rep_from <- ifelse(is.na(pr), 1L, as.integer(pr) + 1L)
		}
		reps <- pmin(reps, FU_MAX_REP_ID - rep_from + 1L)
		info[[uk]] <- list(lr_p = top$lr_p, n_cells = nrow(cc), top = sprintf("%s %s %s a_hat %.2f vs %s", top$inf_procedure, top$formula, top$metric,
			top$a_hat, format(top$expected_order)), metrics = paste(sort(unique(cc$metric)), collapse = ";"))
		rows[[uk]] <- data.frame(response_type = top$response_type, design = top$design_label, n = as.integer(ns), effect = "null",
			inf_class = top$inf_class, reps = reps, rep_from = rep_from, cost_est = round(cost, 4),
			core_hours = cost * reps / 3600, ukey = uk, stringsAsFactors = FALSE)
	}
	all_units <- if (length(rows)) do.call(rbind, rows) else NULL
	sel <- NULL
	n_dropped_cost <- 0L; n_dropped_budget <- 0L
	if (!is.null(all_units)) {
		pri <- data.frame(ukey = ukeys, lr_p = vapply(info, `[[`, numeric(1L), "lr_p"), n_cells = vapply(info, `[[`, integer(1L), "n_cells"),
			stringsAsFactors = FALSE)
		# A size whose fresh replicate ids would run past the screening range (a parent that already ran ~9,999) is dropped too.
		u_ok <- all_units[is.finite(all_units$cost_est) & all_units$cost_est <= max_spr & all_units$reps >= 1L, , drop = FALSE]
		n_dropped_cost <- nrow(all_units) - nrow(u_ok)
		pri$core_h <- vapply(pri$ukey, function(k) sum(u_ok$core_hours[u_ok$ukey == k]), numeric(1L))
		pri <- pri[pri$core_h > 0, , drop = FALSE]
		pri <- pri[order(sgn * pri$lr_p, -pri$n_cells, pri$core_h), , drop = FALSE]
		used <- 0; take <- character()
		for (i in seq_len(nrow(pri))) {
			if (max_units > 0 && length(take) >= max_units) break
			if (budget_core_h > 0 && used + pri$core_h[i] > budget_core_h) { n_dropped_budget <- n_dropped_budget + 1L; next }
			take <- c(take, pri$ukey[i]); used <- used + pri$core_h[i]
		}
		sel <- u_ok[u_ok$ukey %in% take, , drop = FALSE]
		sel <- sel[order(match(sel$ukey, take), sel$n), , drop = FALSE]
		sel$priority <- match(sel$ukey, take)
		sel$top_cell <- vapply(sel$ukey, function(k) info[[k]]$top, character(1L))
		sel$metrics <- vapply(sel$ukey, function(k) info[[k]]$metrics, character(1L))
		sel$lr_p <- vapply(sel$ukey, function(k) info[[k]]$lr_p, numeric(1L))
		not_taken <- setdiff(unique(cand$ukey), take)
		why <- ifelse(not_taken %in% pri$ukey, if (max_units > 0) "budget or unit cap" else "budget",
			"every size above --max-secs-per-rep")
		nk <- paste(slow$response_type, slow$design_label, slow$inf_class, sep = "|")
		idx <- slow$reason == "" & nk %in% not_taken
		slow$reason[idx] <- why[match(nk[idx], not_taken)]
		slow$selected <- slow$reason == ""
	}
	list(slow = slow, units = sel, all_units = all_units, n_dropped_cost = n_dropped_cost, n_dropped_budget = n_dropped_budget)
}

fu_summary <- function(r, ns) {
	s <- r$slow; u <- r$units; a <- r$all_units
	ch <- if (is.null(u) || !nrow(u)) 0 else sum(u$core_hours)
	ch_all <- if (is.null(a) || !nrow(a)) 0 else sum(a$core_hours[is.finite(a$core_hours)])
	list(slower_cells = nrow(s), slower_null_followed = sum(s$effect_label == "null" & s$reason != "metric not followed up"),
		selected_cells = sum(s$selected), units = if (is.null(u)) 0L else length(unique(u$ukey)), unit_ns = if (is.null(u)) 0L else nrow(u),
		reps = if (is.null(u)) 0 else sum(u$reps), core_hours = ch, shard_hours = ch / FU_SHARD_CORES * FU_SETUP_FACTOR,
		uncapped_units = if (is.null(a)) 0L else length(unique(a$ukey)), uncapped_core_hours = ch_all,
		uncapped_shard_hours = ch_all / FU_SHARD_CORES * FU_SETUP_FACTOR, dropped_unit_ns_over_cost = r$n_dropped_cost,
		dropped_units_budget = r$n_dropped_budget)
}

fu_combine <- function(parent_dir, followup_dir, out_dir) {
	dir.create(file.path(out_dir, "stats"), recursive = TRUE, showWarnings = FALSE)
	for (kind in c("tests", "est")) {
		m <- cal_stats_merge(list(cal_stats_read(file.path(parent_dir, "stats", paste0(kind, ".csv.gz"))),
			cal_stats_read(file.path(followup_dir, "stats", paste0(kind, ".csv.gz")))), kind)
		if (!is.null(m)) cal_stats_write(m, file.path(out_dir, "stats", paste0(kind, ".csv.gz")))
	}
	pp <- file.path(parent_dir, "plan.csv"); fp <- file.path(followup_dir, "plan.csv")
	plan <- if (file.exists(pp)) read_csv_fast(pp, stringsAsFactors = FALSE) else NULL
	fplan <- if (file.exists(fp)) read_csv_fast(fp, stringsAsFactors = FALSE) else NULL
	if (!is.null(fplan) && nrow(fplan)) {
		if (!is.null(plan)) {
			pk <- cal_plan_key(plan$response_type, plan$design, plan$n, plan$effect, plan$inf_class)
			fk <- cal_plan_key(fplan$response_type, fplan$design, fplan$n, fplan$effect, fplan$inf_class)
			hit <- match(fk, pk)
			# A size the parent ran: one unit with the parent's and the follow-up's replicates (cal_unit_progress counts the most
			# replicates any row of the unit has, across both).
			fplan$reps[!is.na(hit)] <- fplan$reps[!is.na(hit)] + plan$reps[hit[!is.na(hit)]]
			plan <- plan[!(seq_len(nrow(plan)) %in% hit), , drop = FALSE]   # not plan[-hit, ]: an empty hit would drop every row
			fplan$rank <- max(c(0, plan$rank)) + seq_len(nrow(fplan))
		}
		cols <- union(names(plan), names(fplan))
		fill <- function(d) { for (c in setdiff(cols, names(d))) d[[c]] <- rep(NA, nrow(d)); d[cols] }
		plan <- if (is.null(plan)) fplan else rbind(fill(plan), fill(fplan))
	}
	if (!is.null(plan)) utils::write.csv(plan, file.path(out_dir, "plan.csv"), row.names = FALSE)
	invisible(plan)
}

fu_main <- function(args) {
	arg_value <- function(flag, default = NULL) {
		i <- match(flag, args)
		if (is.na(i) || i == length(args)) default else args[[i + 1L]]
	}
	script_dir <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])))
	source(file.path(script_dir, "calibration_study_stats.R"))
	source(file.path(script_dir, "calibration_study_plan_common.R"))
	cmd <- args[[1L]]
	parent_dir <- arg_value("--parent-dir")
	followup_dir <- arg_value("--followup-dir")
	if (is.null(parent_dir) || is.null(followup_dir)) stop("--parent-dir and --followup-dir are required")
	if (identical(cmd, "combine")) {
		out_dir <- arg_value("--out-dir")
		if (is.null(out_dir)) stop("combine needs --out-dir")
		p <- fu_combine(parent_dir, followup_dir, out_dir)
		cat(sprintf("combined %s + %s into %s (%d plan rows)\n", basename(parent_dir), basename(followup_dir), out_dir, if (is.null(p)) 0L else nrow(p)))
		return(invisible(NULL))
	}
	if (!identical(cmd, "select")) stop("first argument must be select or combine")
	ns <- as.integer(fu_split(arg_value("--ns", "100,400,2000,5000")))
	metrics <- fu_split(arg_value("--metrics", "size,coverage,bias"))
	min_reps <- as.integer(arg_value("--min-reps", "1000"))
	max_reps <- as.integer(arg_value("--max-reps", "5000"))
	power <- as.numeric(arg_value("--power", "0.8"))
	max_spr <- as.numeric(arg_value("--max-secs-per-rep", "300"))
	budget <- as.numeric(arg_value("--budget-core-hours", "2000"))
	max_units <- as.integer(arg_value("--max-units", "0"))
	priority <- arg_value("--priority", "significance")
	meta_out <- arg_value("--meta-out", "")
	stopifnot(length(ns) > 0L, all(ns > 0L), min_reps >= 1L, max_reps >= min_reps, max_reps <= FU_MAX_REP_ID, power > 0, power < 1)
	dir.create(followup_dir, recursive = TRUE, showWarnings = FALSE)
	units_path <- file.path(followup_dir, "units.csv")
	r <- fu_select(parent_dir, followup_dir, ns, metrics, min_reps, max_reps, power, max_spr, budget, max_units, priority)
	sm <- fu_summary(r, ns)
	if (file.exists(units_path) && !("--refresh" %in% args)) {
		cat(sprintf("follow-up units frozen in %s (written by the first wave); not rewritten (--refresh to recompute)\n", units_path))
		u <- read_csv_fast(units_path, stringsAsFactors = FALSE)
		sm$units <- length(unique(paste(u$response_type, u$design, u$inf_class))); sm$unit_ns <- nrow(u); sm$reps <- sum(u$reps)
		sm$core_hours <- sum(u$cost_est * u$reps, na.rm = TRUE) / 3600; sm$shard_hours <- sm$core_hours / FU_SHARD_CORES * FU_SETUP_FACTOR
	} else {
		u <- if (is.null(r$units)) data.frame(response_type = character(), design = character(), n = integer(), effect = character(),
			inf_class = character(), reps = integer(), rep_from = integer(), cost_est = numeric()) else
			r$units[c("response_type", "design", "n", "effect", "inf_class", "reps", "rep_from", "cost_est", "priority", "lr_p", "metrics", "top_cell")]
		utils::write.csv(u, units_path, row.names = FALSE)
		cells <- r$slow[c("response_type", "design", "prob_T", "inf_class", "formula", "inf_procedure", "effect_label", "metric",
			"expected_order", "basis", "a_hat", "a_ci_lo", "a_ci_hi", "lr_p", "n_values", "err_largest_n", "selected", "reason")]
		utils::write.csv(cells, file.path(followup_dir, "followup_cells.csv"), row.names = FALSE)
	}
	txt <- c(sprintf("follow-up of %s at n = %s", basename(normalizePath(parent_dir, mustWork = FALSE)), paste(ns, collapse = ", ")),
		sprintf("slower cell-metrics in the parent: %d (null cells of the followed metrics: %d); selected: %d", sm$slower_cells,
			sm$slower_null_followed, sm$selected_cells),
		sprintf("units (class x design): %d, unit-sizes: %d, replicates: %d", sm$units, sm$unit_ns, as.integer(sm$reps)),
		sprintf("estimated cost: %.0f single-core hours = %.0f shard-hours (4 cores, +20%% setup)", sm$core_hours, sm$shard_hours),
		sprintf("without the per-replicate cap and budget: %d units, %.0f core-hours = %.0f shard-hours; dropped: %d unit-sizes over --max-secs-per-rep, %d units over the budget",
			sm$uncapped_units, sm$uncapped_core_hours, sm$uncapped_shard_hours, sm$dropped_unit_ns_over_cost, sm$dropped_units_budget))
	cat(txt, sep = "\n")
	if (nzchar(meta_out)) cat(sprintf("%s=%s\n", names(sm), vapply(sm, function(x) format(round(as.numeric(x), 1), scientific = FALSE), "")),
		sep = "", file = meta_out, append = TRUE)
	invisible(list(summary = sm, result = r))
}

if (sys.nframe() == 0L) {
	fu_main(commandArgs(TRUE))
	quit(save = "no", status = 0L)
}
