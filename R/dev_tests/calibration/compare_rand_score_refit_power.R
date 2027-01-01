#!/usr/bin/env Rscript
# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-10): size and power of the score randomization
# statistic (the default since DECISION-v1.1.0-TODO-300w (c)) against the refit statistic it replaced, for every class
# whose edi_randomization(statistic = "auto") resolves to "score". Both tests see the same data and the same
# redraws (one seed), so each replicate is a pair and the comparison is on the discordant pairs (exact McNemar).
# This is the evidence for that decision's revisit rule: a family where the score has less power goes back to the
# refit default.
#
# Data: cal_gen_y() / cal_new_design() of the fast tier; iid classes on DesignFixedBernoulli, pair-only classes on
# DesignFixedBinaryMatch. Effects: 0 (size) and the study's local alternative (--power power50). `--r` redraws: 199 by
# default, enough for a paired comparison at alpha = 0.05 (both tests lose the same little to Monte Carlo noise).
#
# Rounds of --chunk replicates cycle over the cells until every cell has --reps or --secs runs out, so a slow class
# just ends with fewer replicates. A rerun with the same --out resumes. sec_* are CPU seconds (user + system).
#
# Usage: Rscript compare_rand_score_refit_power.R --out DIR [--reps 1000 | 1:50] [--n 50] [--cores 2] [--secs 3600]
#          [--chunk 10] [--r 199] [--power power50] [--only ClassA,ClassB] [--effects null,alt]
#        Rscript compare_rand_score_refit_power.R --out DIR --summarize 1
#          [--summary-md FILE] also writes the per-class table as markdown (CI: $GITHUB_STEP_SUMMARY)
# Uses the INSTALLED EDI. Run it on GitHub: .github/workflows/rand-score-refit-power.yml.
args <- commandArgs(TRUE)
opt <- function(k, d) { i <- match(paste0("--", k), args); if (is.na(i)) d else args[[i + 1L]] }
out <- opt("out", NA); stopifnot(!is.na(out)); dir.create(out, FALSE, TRUE)
here <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])))
# one file per worker chunk, so rows survive an interrupted round and workers never write to one file
read_rows <- function() {
	f <- list.files(out, "^rows_.*\\.csv$", full.names = TRUE, recursive = TRUE)
	if (length(f)) unique(do.call(rbind, lapply(f, utils::read.csv, stringsAsFactors = FALSE))) else NULL
}
CELL <- c("inference_class", "response_type", "design", "formula", "n", "effect")

if (opt("summarize", "0") == "1") {
	d <- read_rows()
	# one row per level of `by`: rejection rates, and the exact McNemar test on the discordant pairs
	compare <- function(by) do.call(rbind, lapply(split(d, d[by], drop = TRUE), function(x) {
		ok <- is.finite(x$p_score) & is.finite(x$p_refit)
		a <- x$p_score[ok] <= 0.05; b <- x$p_refit[ok] <= 0.05
		only_s <- sum(a & !b); only_r <- sum(!a & b); m <- sum(ok); dif <- (only_s - only_r) / m
		data.frame(x[1L, by], pairs = m, na_score = sum(!is.finite(x$p_score)), na_refit = sum(!is.finite(x$p_refit)),
			rej_score = mean(a), rej_refit = mean(b), diff = dif,
			se_diff = sqrt(max(0, (only_s + only_r) / m - dif^2) / m), only_score = only_s, only_refit = only_r,
			mcnemar_p = if (only_s + only_r) stats::binom.test(only_s, only_s + only_r)$p.value else 1,
			sec_score = stats::median(x$sec_score), sec_refit = stats::median(x$sec_refit), row.names = NULL)
	}))
	s <- compare(CELL)

	s <- s[order(s$effect != "null", s$response_type, s$inference_class, s$formula, s$n), ]
	utils::write.csv(s, file.path(out, "summary.csv"), row.names = FALSE)
	# per class: both formulas pooled. Classes of one response type share their simulated data, so rows are not independent
	k <- compare(setdiff(CELL, "formula"))
	k <- k[order(k$effect != "null", k$n, k$mcnemar_p), ]
	utils::write.csv(k, file.path(out, "summary_by_class.csv"), row.names = FALSE)
	md <- opt("summary-md", "")
	if (nzchar(md)) {
		tab <- k[c("inference_class", "response_type", "n", "effect", "pairs", "na_score", "na_refit", "rej_score", "rej_refit", "diff", "only_score", "only_refit", "mcnemar_p")]
		for (v in c("rej_score", "rej_refit", "diff", "mcnemar_p")) tab[[v]] <- formatC(tab[[v]], format = "f", digits = 4)
		cat("### Score vs refit randomization statistic: rejection rates on the same data and redraws\n",
			paste0("| ", paste(names(tab), collapse = " | "), " |"), paste0("|", strrep("---|", ncol(tab))),
			do.call(paste, c(lapply(tab, as.character), sep = " | ")), sep = "\n", file = md, append = TRUE)
	}
	options(width = 220); print(s, row.names = FALSE, digits = 3); quit("no")
}

suppressPackageStartupMessages(library(EDI))
source(file.path(here, "calibration_study_common.R"))
if (!exists("cal_gen_y")) source(file.path(here, "calibration_fast_tier_common.R"))
# --reps N is replicates 1..N; --reps A:B is a range, so CI shards can split them (a replicate's seed is its number)
rep_range <- as.integer(strsplit(opt("reps", "1000"), ":", fixed = TRUE)[[1L]])
first_rep <- if (length(rep_range) == 2L) rep_range[[1L]] else 1L; reps <- rep_range[[length(rep_range)]]
 ns <- as.integer(strsplit(opt("n", "50"), ",")[[1L]])
cores <- as.integer(opt("cores", "2")); secs <- as.numeric(opt("secs", "3600")); chunk <- as.integer(opt("chunk", "10"))
r_draws <- as.integer(opt("r", "199")); power <- opt("power", "power50"); only <- opt("only", "")
effects <- strsplit(opt("effects", "null,alt"), ",")[[1L]]
score_classes <- EDI:::edi_rand_score_statistic_classes()
if (nzchar(only)) score_classes <- intersect(score_classes, strsplit(only, ",")[[1L]])

cells <- do.call(rbind, lapply(CAL_RESPONSE_TYPES, function(rt) do.call(rbind, lapply(ns, function(n) {
	plan <- cal_class_plan(rt, n)
	do.call(rbind, lapply(names(plan), function(des) {
		cl <- intersect(plan[[des]], score_classes)
		if (length(cl)) expand.grid(inference_class = cl, response_type = rt, design = des, formula = c("~1", "~."), n = n,
			effect = effects, stringsAsFactors = FALSE)
	}))
}))))
key <- function(d) do.call(paste, c(unname(as.list(d[CELL])), sep = "|"))

one <- function(cell, rep) {
	dgp <- cal_class_dgp(cell$inference_class)
	eff <- if (cell$effect == "null") 0 else cal_dgp_effect(cal_study_effect(cell$response_type, cell$n, power), dgp, study = TRUE)
	set.seed(1e6 * cal_rt_index(cell$response_type) + 1e4 * (cell$effect != "null") + 7L * cell$n + rep)
	X <- cal_gen_X(cell$n)
	des <- cal_new_design(cell$design, cell$response_type, cell$n, X)
	do.call(des$add_all_subject_responses, cal_gen_y(cell$response_type, X, des$get_w(), eff, dgp = dgp))
	seed <- sample.int(.Machine$integer.max, 1L)
	run <- function(stat) {
		t0 <- sum(proc.time()[1:2]); msg <- ""
		p <- tryCatch(suppressWarnings({
			inf <- get(cell$inference_class, envir = asNamespace("EDI"))$new(des_obj = des, model_formula = stats::as.formula(cell$formula))
			inf$set_seed(seed)
			as.numeric(inf$compute_pval(procedure = edi_randomization(r = r_draws, statistic = stat), control = edi_control(show_progress = FALSE)))
		}), error = function(e) { msg <<- cal_clean_msg(conditionMessage(e)); NA_real_ })
		list(p = if (length(p) == 1L) p else NA_real_, sec = sum(proc.time()[1:2]) - t0, msg = msg)
	}
	s <- run("score"); f <- run("estimate")
	data.frame(cell[CELL], rep = rep, p_score = s$p, p_refit = f$p, sec_score = s$sec, sec_refit = f$sec,
		msg_score = s$msg, msg_refit = f$msg, row.names = NULL)
}

t0 <- proc.time()[["elapsed"]]
left <- function() secs - (proc.time()[["elapsed"]] - t0)
prev <- read_rows()
done <- if (is.null(prev)) integer() else tapply(prev$rep, key(prev), max)
cells$next_rep <- pmax(first_rep, 1L + ifelse(key(cells) %in% names(done), as.integer(done[key(cells)]), 0L))
cat(sprintf("%d cells, %d classes\n", nrow(cells), length(unique(cells$inference_class))))
repeat {
	todo <- which(cells$next_rep <= reps)
	if (!length(todo) || left() <= 0) break
	# the cells furthest behind first, so an interrupted round is made up in the next one
	todo <- todo[order(cells$next_rep[todo])]
	res <- parallel::mclapply(todo, function(i) {
		if (left() <= 0) return(NULL)
		out_i <- list()
		for (rr in seq.int(cells$next_rep[[i]], min(reps, cells$next_rep[[i]] + chunk - 1L))) {
			if (left() <= 0) break
			out_i[[length(out_i) + 1L]] <- one(cells[i, ], rr)
		}
		if (!length(out_i)) return(NULL)
		tab_i <- do.call(rbind, out_i)
		utils::write.csv(tab_i, file.path(out, sprintf("rows_%d_%d_%d.csv", i, tab_i$rep[[1L]], nrow(tab_i))), row.names = FALSE)
		tab_i[c(CELL, "rep")]
	}, mc.cores = cores, mc.preschedule = FALSE)
	ok <- vapply(res, is.data.frame, NA)
	bad <- vapply(res, inherits, NA, "try-error")
	if (any(bad)) message(sum(bad), " cell chunk(s) died: ", paste(unique(vapply(res[bad], function(e) as.character(e)[1L], "")), collapse = "; "))
	if (!any(ok)) break
	tab <- do.call(rbind, res[ok])
	mx <- tapply(tab$rep, key(tab), max)
	hit <- key(cells) %in% names(mx)
	cells$next_rep[hit] <- as.integer(mx[key(cells)[hit]]) + 1L
	cat(sprintf("%.0f s: min %d, median %.0f replicates per cell\n", proc.time()[["elapsed"]] - t0, min(cells$next_rep) - first_rep, stats::median(cells$next_rep) - first_rep))
}
