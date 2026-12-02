#!/usr/bin/env Rscript
# Writes calibration_study_truths.csv for the published calibration study
# (release_v1_2_0.md TODO-36): the true value of every class's own estimand at
# each power effect, so coverage and bias can be checked away from the null.
#
# Under the null every class's estimand is its null value, so no truth is needed;
# at beta_T != 0 each class estimates something different (a marginal log odds
# ratio under `~1` is not the conditional beta_T; a mean difference on counts is
# not a log rate ratio). The truth is the class's own estimate on --k large
# samples (--n-big subjects each) from the study's data generator at that effect,
# on DesignFixedBernoulli at the cell's allocation: the probability limit
# ("least false" value) of its estimator, the same idea as comprehensive_tests.R's
# get_coverage_truth() MC specs. The median of the --k fits is kept, with their
# SD, so a degenerate fit (the 2026-09-22 QuantileRegr case there) cannot set it.
#
# Keyed by (response type, n_nominal, effect_label, prob_T, inf_class, formula):
# the effect is a local alternative, so it differs by n; prob_T matters because a
# misspecified estimand (e.g. a `~1` Cox hazard ratio) depends on the allocation.
# The same truth serves every design at that prob_T: under each design the
# assignment becomes independent of X with P(T) = prob_T as n grows, so the
# estimator's limit is the same. Classes that apply only to matched designs (the
# KK classes) are not here: their estimand depends on the pairing, which has no
# large-sample limit independent of n, so their non-null cells report "no truth".
#
# Usage: Rscript R/package_tests/calibration/calibrate_study_truths.R [--n-big 20000] [--k 8]
#          [--cores 10] [--power-ns 50,200] [--response-types all] [--out FILE]
#          [--only Class1,Class2]
# --only recomputes just those classes' rows and merges them into --out (the
# existing file's other rows are kept): the truth seeds do not depend on the
# class, so the rows equal what a full run would write. Use it when one class's
# data-generating process changes (CAL_DGP_BY_CLASS).
# Horizon-dependent classes (CAL_STUDY_HORIZON_CLASSES, v1.0.7-TODO-215: the RMST
# difference at its default horizon) also get their n-big estimate with the horizon
# fixed at each point of CAL_STUDY_HORIZON_GRID, written to --horizon-out
# (calibration_study_horizon_truths.csv); the shards look up each replicate's truth
# there at that replicate's own horizon. Grid points above the n-big sample's
# horizon are NA (the class refuses a tau beyond the smaller arm's maximum).
# Uses the INSTALLED EDI. Re-run (and commit the CSV) whenever
# calibration_study_effects.csv, a response model, the covariates or an
# estimator's definition changes.

suppressPackageStartupMessages(library(EDI))
script_dir <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])))
source(file.path(script_dir, "calibration_study_common.R"))
args <- commandArgs(TRUE)
arg_value <- function(flag, default) {
	i <- match(flag, args)
	if (is.na(i) || i == length(args)) default else args[[i + 1L]]
}
split_csv <- function(x) trimws(strsplit(x, ",", fixed = TRUE)[[1L]])
n_big <- as.integer(arg_value("--n-big", "20000"))
k <- as.integer(arg_value("--k", "8"))
cores <- as.integer(arg_value("--cores", "4"))
power_ns <- as.integer(split_csv(arg_value("--power-ns", "50,200")))
rts <- arg_value("--response-types", "all")
rts <- if (identical(rts, "all")) CAL_RESPONSE_TYPES else split_csv(rts)
out_path <- arg_value("--out", file.path(script_dir, "calibration_study_truths.csv"))
horizon_out_path <- arg_value("--horizon-out", file.path(script_dir, "calibration_study_horizon_truths.csv"))
only <- arg_value("--only", "")
only <- if (nzchar(only)) split_csv(only) else character()
effects <- cal_study_effects_table()
power_labels <- setdiff(names(CAL_STUDY_EFFECT_NCP), "null")
allocations <- c("DesignFixedBernoulli" = 0.5, "DesignFixedBernoulli@prob_T=0.2" = 0.2)

# (class, formula) pairs that tier 1 runs on the Bernoulli design, per response type.
pairs_for <- function(rt) {
	classes <- cal_study_classes(rt, "DesignFixedBernoulli", 200L, restrict = FALSE) # keep design-restricted classes: they still need a truth
	set.seed(1L)
	X <- cal_study_gen_X(200L)
	des <- cal_study_run_design("DesignFixedBernoulli", rt, X, cal_study_potential_outcomes(rt, X, 0))
	tasks <- EDI:::run_all_inference_build_tasks(classes, CAL_FORMULAS, setdiff(CAL_STUDY_TIER1_METHODS, names(CAL_EXTRA_PVAL_PROCEDURES)), des_obj = des)
	tasks <- Filter(function(t) !is.na(t$method), tasks)
	p <- unique(data.frame(inf_class = vapply(tasks, `[[`, "", "cls_name"),
		formula = vapply(tasks, function(t) if (is.null(t$model_formula)) "" else deparse1(t$model_formula), ""),
		stringsAsFactors = FALSE))
	if (length(only)) p <- p[p$inf_class %in% only, , drop = FALSE]
	p$dgp <- cal_class_dgp(p$inf_class)
	p
}

# Seeds apart from the study's (cal_study_seed() < 1.3e9).
truth_seed <- function(rt, n_nominal, effect_label, prob_T, kk) {
	as.integer(1.4e9 + cal_study_rt_index(rt) * 1e8 + n_nominal * 1e5 +
		match(effect_label, power_labels) * 1e4 + (prob_T == 0.2) * 1e3 + kk)
}

jobs <- do.call(rbind, lapply(rts, function(rt) expand.grid(response_type = rt, n_nominal = power_ns,
	effect_label = power_labels, design = names(allocations), kk = seq_len(k), stringsAsFactors = FALSE)))
pairs <- setNames(lapply(rts, pairs_for), rts)
# With --only, response types none of the named classes belong to have no
# pairs; their jobs would fail in fit_job() and the error objects mclapply
# returns would corrupt the rbind of the real rows (2026-11-29: every
# InferenceIncidModifiedPoisson truth came back NA). Drop those jobs.
jobs <- jobs[vapply(pairs, nrow, 1L)[jobs$response_type] > 0L, , drop = FALSE]
if (length(only) && !sum(vapply(pairs, nrow, 1L))) {
	# Matched-only classes (KK) never run on DesignFixedBernoulli, so they have no truths (see above).
	cat(sprintf("no (class, formula) pairs for %s on DesignFixedBernoulli: nothing to recompute, %s unchanged\n",
		paste(only, collapse = ", "), out_path))
	quit(save = "no", status = 0L)
}
cat(sprintf("%d fit jobs (n_big = %d), %d (class, formula) pairs\n", nrow(jobs), n_big, sum(vapply(pairs, nrow, 1L))))

fit_job <- function(j) {
	job <- jobs[j, ]
	rt <- job$response_type
	effect <- cal_study_effect(rt, job$n_nominal, job$effect_label, effects)
	prob_T <- allocations[[job$design]]
	p <- pairs[[rt]]
	p$estimate <- NA_real_
	p$fit_secs <- NA_real_
	grid_rows <- list()
	for (dgp in unique(p$dgp)) {
		set.seed(truth_seed(rt, job$n_nominal, job$effect_label, prob_T, job$kk))
		X <- cal_study_gen_X(n_big)
		po <- cal_study_potential_outcomes(rt, X, cal_dgp_effect(effect, dgp, study = TRUE), dgp = dgp)
		des <- cal_study_run_design(job$design, rt, X, po)
		for (i in which(p$dgp == dgp)) {
			t0 <- proc.time()[["elapsed"]]
			params <- if (nzchar(p$formula[[i]])) list(model_formula = stats::as.formula(p$formula[[i]])) else list()
			p$estimate[[i]] <- tryCatch(suppressWarnings(as.numeric(do.call(
				get(p$inf_class[[i]], envir = asNamespace("EDI"))$new, c(list(des_obj = des), params))$compute_estimate())[1L]),
				error = function(e) NA_real_)
			p$fit_secs[[i]] <- proc.time()[["elapsed"]] - t0
			hspec <- CAL_STUDY_HORIZON_CLASSES[[p$inf_class[[i]]]]
			if (!is.null(hspec)) {
				gen <- get(p$inf_class[[i]], envir = asNamespace("EDI"))
				est_tau <- vapply(CAL_STUDY_HORIZON_GRID, function(tau) tryCatch(suppressWarnings(as.numeric(do.call(
					gen$new, c(list(des_obj = des), params, hspec$fixed_args(tau)))$compute_estimate())[1L]),
					error = function(e) NA_real_), numeric(1L))
				grid_rows[[length(grid_rows) + 1L]] <- data.frame(job[c("response_type", "n_nominal", "effect_label")],
					prob_T = prob_T, beta_T = effect, kk = job$kk, inf_class = p$inf_class[[i]], formula = p$formula[[i]],
					tau = CAL_STUDY_HORIZON_GRID, estimate = est_tau, stringsAsFactors = FALSE, row.names = NULL)
			}
		}
	}
	main <- cbind(job[c("response_type", "n_nominal", "effect_label")], prob_T = prob_T, beta_T = effect, kk = job$kk,
		p[c("inf_class", "formula", "estimate", "fit_secs")])
	list(main = main, grid = if (length(grid_rows)) do.call(rbind, grid_rows) else NULL)
}
t0 <- proc.time()[["elapsed"]]
res_all <- parallel::mclapply(seq_len(nrow(jobs)), fit_job, mc.cores = cores, mc.preschedule = FALSE)
bad <- vapply(res_all, function(x) inherits(x, "try-error") || !is.list(x) || is.null(x$main), logical(1L))
if (any(bad)) stop(sum(bad), " fit job(s) failed, e.g.: ", as.character(res_all[[which(bad)[1L]]])[1L], call. = FALSE)
res <- do.call(rbind, lapply(res_all, `[[`, "main"))
grid_res <- do.call(rbind, lapply(res_all, `[[`, "grid"))
cat(sprintf("fits done in %.0f s\n", proc.time()[["elapsed"]] - t0))

key <- c("response_type", "n_nominal", "effect_label", "prob_T", "inf_class", "formula")
g <- do.call(paste, c(res[key], sep = "\r"))
truths <- do.call(rbind, lapply(split(seq_len(nrow(res)), g), function(idx) {
	x <- res[idx, ]
	e <- x$estimate[is.finite(x$estimate)]
	data.frame(x[1L, c(key, "beta_T")], estimand_true = if (length(e)) signif(stats::median(e), 7L) else NA_real_,
		mc_sd = if (length(e) > 1L) signif(stats::sd(e), 4L) else NA_real_, k_ok = length(e), k = nrow(x),
		n_big = n_big, mean_fit_secs = round(mean(x$fit_secs), 2L), stringsAsFactors = FALSE)
}))
truths$calibrated <- format(Sys.Date())
if (length(only) && file.exists(out_path)) {
	old <- read_csv_fast(out_path, stringsAsFactors = FALSE, colClasses = c(formula = "character"))
	old <- old[!(old$inf_class %in% only & old$response_type %in% rts), , drop = FALSE]
	truths <- rbind(old[names(truths)], truths)
}
truths <- truths[do.call(order, truths[key]), ]
utils::write.csv(truths, out_path, row.names = FALSE)
cat(sprintf("wrote %d truths (%d with no finite fit) to %s\n", nrow(truths), sum(!is.finite(truths$estimand_true)), out_path))

# Horizon grid: the same median-of-k rule per grid point.
if (!is.null(grid_res) && nrow(grid_res)) {
	gkey <- c(key, "tau")
	gg <- do.call(paste, c(grid_res[gkey], sep = "\r"))
	htruths <- do.call(rbind, lapply(split(seq_len(nrow(grid_res)), gg), function(idx) {
		x <- grid_res[idx, ]
		e <- x$estimate[is.finite(x$estimate)]
		data.frame(x[1L, c(key, "tau", "beta_T")], estimand_true = if (length(e)) signif(stats::median(e), 7L) else NA_real_,
			mc_sd = if (length(e) > 1L) signif(stats::sd(e), 4L) else NA_real_, k_ok = length(e), k = nrow(x),
			n_big = n_big, stringsAsFactors = FALSE)
	}))
	htruths$calibrated <- format(Sys.Date())
	hclasses <- unique(htruths$inf_class)
	if (file.exists(horizon_out_path)) {
		old <- read_csv_fast(horizon_out_path, stringsAsFactors = FALSE, colClasses = c(formula = "character"))
		old <- old[!(old$inf_class %in% hclasses & old$response_type %in% rts), , drop = FALSE]
		htruths <- rbind(old[names(htruths)], htruths)
	}
	htruths <- htruths[do.call(order, htruths[gkey]), ]
	utils::write.csv(htruths, horizon_out_path, row.names = FALSE)
	cat(sprintf("wrote %d horizon-grid truths (%d NA) to %s\n", nrow(htruths), sum(!is.finite(htruths$estimand_true)), horizon_out_path))
}
