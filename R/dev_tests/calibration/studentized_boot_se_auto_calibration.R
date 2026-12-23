#!/usr/bin/env Rscript
# DECISION-v1.1.0-TODO-294ar (b): the bootstrap-t fast-tier cell (`boot_t`, calibration_fast_tier_common.R) with
# EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD off (se = "auto" is the class's own SE) and on (edi_wald()'s default
# robust SE), on the same null data and the same bootstrap seed, so the two settings are compared pairwise. Single process; run disjoint --reps ranges in parallel and summarize them together.
# Usage: Rscript studentized_boot_se_auto_calibration.R --out DIR --reps 1:200 [--ns 50,200] [--secs 3600]
#        Rscript studentized_boot_se_auto_calibration.R --out DIR --summarize 1
args <- commandArgs(TRUE)
opt <- function(k, d) { i <- match(paste0("--", k), args); if (is.na(i)) d else args[[i + 1L]] }
out <- opt("out", NA); stopifnot(!is.na(out)); dir.create(out, FALSE, TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])))
if (opt("summarize", "0") == "1") {
	d <- do.call(rbind, lapply(list.files(out, "^rows_.*\\.csv$", full.names = TRUE), utils::read.csv, stringsAsFactors = FALSE))
	d <- d[d$method == "boot_t", ]
	k <- c("inference_class", "design", "prob_T", "n")
	res <- do.call(rbind, lapply(split(d, d[k], drop = TRUE), function(x) {
		one <- function(sw) { y <- x[x$auto_robust == sw, ]; p <- y$pval[is.finite(y$pval)]; f <- is.finite(y$ci_a) & is.finite(y$ci_b)
			list(rej = sum(p < 0.05), n = length(p), cov = mean((y$ci_a <= y$null_value & y$null_value <= y$ci_b)[f]), len = stats::median((y$ci_b - y$ci_a)[f])) }
		a <- one(FALSE); b <- one(TRUE)
		w <- merge(x[!x$auto_robust, c("rep", "pval")], x[x$auto_robust, c("rep", "pval")], by = "rep")
		data.frame(x[1L, k], reps = nrow(w), size_off = a$rej / a$n, size_on = b$rej / b$n, n_off = a$n, n_on = b$n,
			mc_se_on = sqrt(b$rej / b$n * (1 - b$rej / b$n) / b$n), cov_off = a$cov, cov_on = b$cov, len_ratio = b$len / a$len,
			only_off = sum(w$pval.x < 0.05 & w$pval.y >= 0.05, na.rm = TRUE), only_on = sum(w$pval.x >= 0.05 & w$pval.y < 0.05, na.rm = TRUE),
			# the fast tier's test (exact one-sided binomial against 0.05), unadjusted
			p_on = stats::pbinom(b$rej - 1L, b$n, 0.05, lower.tail = FALSE))
	}))
	utils::write.csv(res, file.path(out, "summary.csv"), row.names = FALSE); print(res, row.names = FALSE, digits = 3); quit("no")
}
suppressMessages(library(EDI))	# the installed build: byte-compiled, several times faster here than load_all()
source(file.path(here, "calibration_fast_tier_common.R"))
ns_edi <- asNamespace("EDI"); SW <- "EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD"
unlockBinding(SW, ns_edi)
set_switch <- function(on) assign(SW, on, envir = ns_edi)
# The four calls of one data set (p-value and interval, switch off and on) draw the same resamples from the same seed,
# and a resample's refit does not depend on `se`. `memo` keeps each resample's fitted object so it is refitted once;
# the SE of each type, the pivots, the p-value and the interval all still come from the public verbs.
# --memo 0 turns it off; --check 1 stops if the two disagree.
share_refits <- function(inf, memo) {
	priv <- inf$.__enclos_env__$private
	# the method is a lazy stub until its first call (an empty draw returns NULL): load it, then wrap the real one
	priv$bootstrap_subset_inference(list(i_b = integer(0)))
	orig <- priv$bootstrap_subset_inference
	unlockBinding("bootstrap_subset_inference", priv)
	priv$bootstrap_subset_inference <- function(boot_draw, smooth = FALSE) {
		key <- rlang::hash(list(boot_draw, smooth))
		if (is.null(memo[[key]])) memo[[key]] <- orig(boot_draw, smooth = smooth)
		memo[[key]]
	}
	inf
}
run_cell <- function(cl, rt, design, n, rep, use_memo) {
	# cal_run_rep()'s data and seeds
	set.seed(1e6 * cal_rt_index(rt) + 7L * n + rep)
	X <- cal_gen_X(n)
	des <- cal_new_design(design, rt, n, X)
	do.call(des$add_all_subject_responses, cal_gen_y(rt, X, des$get_w(), 0, dgp = cal_class_dgp(cl)))
	seed <- cal_task_seed(sample.int(.Machine$integer.max, 1L), "boot_t")
	memo <- new.env()
	do.call(rbind, lapply(c(FALSE, TRUE), function(sw) {
		set_switch(sw); t0 <- proc.time()[["elapsed"]]
		inf <- get(cl, envir = ns_edi)$new(des_obj = des, model_formula = ~ .)
		inf$set_seed(seed)
		est <- suppressWarnings(as.numeric(inf$compute_estimate())[1L])
		if (use_memo) share_refits(inf, memo)
		ci <- suppressWarnings(cal_extra_ci(inf, "boot_t", CAL_ALPHA)); pv <- suppressWarnings(cal_extra_pval(inf, "boot_t"))
		data.frame(inference_class = cl, method = "boot_t", formula = "~.", estimate = est, ci_a = ci$lower, ci_b = ci$upper, pval = pv$pval,
			null_value = cal_null_value(inf), fit_secs = round(proc.time()[["elapsed"]] - t0, 2),
			message = cal_clean_msg(if (is.null(ci$error)) pv$error else ci$error), response_type = rt, design = design, prob_T = 0.5, n = n, rep = rep, auto_robust = sw)
	}))
}
rr <- as.integer(strsplit(opt("reps", "1:10"), ":")[[1L]]); NS <- as.integer(strsplit(opt("ns", "50,200"), ",")[[1L]])
secs <- as.numeric(opt("secs", "3600")); f <- file.path(out, sprintf("rows_%d_%d.csv", rr[1L], rr[2L])); t0 <- proc.time()[["elapsed"]]
use_memo <- opt("memo", "1") == "1"; check <- opt("check", "0") == "1"
cls <- CAL_EXTRA_PVAL_PROCEDURES$boot_t$classes
cells <- data.frame(cl = cls, rt = c("continuous", "incidence", "proportion", "incidence"),
	design = c(rep("DesignFixedBernoulli", 3L), "DesignFixedBinaryMatch"))
for (rep in rr[1L]:rr[2L]) {
	# n = 50 is where the SE choice matters: the larger sizes run on every second replicate
	for (n in NS[NS == min(NS) | rep %% 2L == 0L]) for (k in seq_len(nrow(cells))) {
		x <- run_cell(cells$cl[k], cells$rt[k], cells$design[k], n, rep, use_memo)
		if (check) {
			y <- run_cell(cells$cl[k], cells$rt[k], cells$design[k], n, rep, FALSE); v <- c("estimate", "ci_a", "ci_b", "pval")
			cat(cells$cl[k], n, "secs", sum(x$fit_secs), "vs", sum(y$fit_secs), "max diff", max(abs(as.matrix(x[v]) - as.matrix(y[v]))), "\n")
			stopifnot(isTRUE(all.equal(x[v], y[v], tolerance = 1e-8)))
		}
		utils::write.table(x, f, sep = ",", row.names = FALSE, append = file.exists(f), col.names = !file.exists(f))
	}
	if (proc.time()[["elapsed"]] - t0 > secs) { cat("time box reached at rep", rep, "\n"); break }
}
