#!/usr/bin/env Rscript
# Calibration stress study, Step 1 (v1.1.0-TODO-288; plan
# R/package_metadata/new_feature_plans/v1_1_0/calibration_stress_study.md): measure cost per replicate, yield, and
# early size of the finite-sample procedures on a representative design subset, before the campaign is built.
#
# One unit = (scenario, response type, design label, n). Units run in parallel (--cores, mclapply), replicates within a
# unit run serially. Each finished unit writes <out-dir>/rows/<unit>.csv.gz; a rerun skips finished units, so the run
# can be stopped and resumed, or extended with more --reps (a unit is redone only if it has fewer reps than asked).
#
# Usage: Rscript R/package_tests/calibration/stress_step1_measure.R --out-dir DIR [--reps 5] [--cores 3]
#          [--ns 10,30] [--scenarios all|a,b] [--response-types all|a,b] [--designs default|a,b] [--max-units 0]
#          [--exclude-classes A,B] [--only-classes A,B] [--fit-timeout 300] [--edi-source R/EDI]
# Uses the INSTALLED EDI unless --edi-source is given. Summarize with stress_step1_summarize.R.

# --edi-source DIR: load EDI from source with pkgload::load_all(DIR, compile = FALSE) (reuses the existing EDI.so,
# compiles nothing) instead of the installed package, to measure uncommitted R-level changes.
edi_source <- { a <- commandArgs(TRUE); i <- match("--edi-source", a); if (is.na(i) || i == length(a)) NULL else a[[i + 1L]] }
if (is.null(edi_source)) {
	suppressPackageStartupMessages({ library(EDI); library(parallel) })
} else {
	suppressPackageStartupMessages({ pkgload::load_all(edi_source, compile = FALSE, quiet = TRUE, export_all = FALSE); library(parallel) })
}
script_dir <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])))
source(file.path(script_dir, "calibration_stress_common.R"))

args <- commandArgs(TRUE)
arg_value <- function(flag, default = NULL) { i <- match(flag, args); if (is.na(i) || i == length(args)) default else args[[i + 1L]] }
`%||%` <- function(a, b) if (is.null(a)) b else a
split_csv <- function(x) trimws(strsplit(x, ",", fixed = TRUE)[[1L]])
out_dir <- arg_value("--out-dir"); if (is.null(out_dir)) stop("--out-dir is required")
reps <- as.integer(arg_value("--reps", "5"))
cores <- as.integer(arg_value("--cores", "3"))
ns <- as.integer(split_csv(arg_value("--ns", "10,30")))
scen_arg <- arg_value("--scenarios", "all")
rt_arg <- arg_value("--response-types", "all")
max_units <- as.integer(arg_value("--max-units", "0"))
# --exclude-classes A,B: drop these inference classes from every unit (e.g. a class too slow for the pilot budget).
# --fit-timeout SECS (default 300): each class fit on one replicate runs in a forked child, killed past this limit and
# recorded as status "timeout" (works for hangs inside compiled code, which setTimeLimit cannot interrupt).
fit_timeout <- as.numeric(arg_value("--fit-timeout", "300"))
exclude_classes <- { x <- arg_value("--exclude-classes", ""); if (nzchar(x)) split_csv(x) else character(0) }
# --only-classes A,B: keep only these inference classes (units with none of them are skipped).
only_classes <- { x <- arg_value("--only-classes", ""); if (nzchar(x)) split_csv(x) else character(0) }

# Representative designs: iid (Bernoulli, iBCRD), strata of 1-5 subjects at n 10-30 (Blocking on x4 x x5), matched
# pairs (BinaryMatch: 5 / 15 pairs), sequential biased coin (Efron), sequential matching (KK14). prob_T = 0.1 on the two
# iid designs, `base` scenario only (plan: not on the covariate rows).
STEP1_DESIGNS <- c("DesignFixedBernoulli", "DesignFixediBCRD", "DesignFixedBlocking", "DesignFixedBinaryMatch",
	"DesignSeqOneByOneEfron", "DesignSeqOneByOneKK14")
STEP1_LOW_P <- c("DesignFixedBernoulli@prob_T=0.1", "DesignFixediBCRD@prob_T=0.1")
# hetero_arm (weak null): unequal arms on the iid designs, at the stress n and at n = 100 (n_T = 20 / n_C = 80).
STEP1_HETERO <- c("DesignFixedBernoulli@prob_T=0.2", "DesignFixediBCRD@prob_T=0.2")
designs <- { d <- arg_value("--designs", "default"); if (identical(d, "default")) STEP1_DESIGNS else split_csv(d) }

scenarios <- if (identical(scen_arg, "all")) names(CAL_STRESS_SCENARIOS) else split_csv(scen_arg)
units <- list()
for (sc in scenarios) for (rt in CAL_STRESS_SCENARIOS[[sc]]$rts) {
	if (!identical(rt_arg, "all") && !rt %in% split_csv(rt_arg)) next
	labs <- designs
	if (identical(sc, "base")) labs <- c(labs, STEP1_LOW_P)
	if (identical(sc, CAL_STRESS_WEAK_NULL)) labs <- c(labs, STEP1_HETERO)
	for (lab in labs) {
		unit_ns <- ns
		if (identical(sc, CAL_STRESS_WEAK_NULL) && lab %in% STEP1_HETERO) unit_ns <- c(ns, 100L)
		for (n in unit_ns) units[[length(units) + 1L]] <- list(scenario = sc, response_type = rt, design = lab, n = as.integer(n))
	}
}
if (max_units > 0L) units <- head(units, max_units)
unit_id <- function(u) gsub("[^A-Za-z0-9_.=-]", "_", sprintf("%s__%s__%s__n%d", u$scenario, u$response_type, u$design, u$n))
dir.create(file.path(out_dir, "rows"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(out_dir, "status"), recursive = TRUE, showWarnings = FALSE)
stop_file <- file.path(out_dir, "STOP_edi_install_changed")
if (file.exists(stop_file)) file.remove(stop_file)
cat(sprintf("[stress step1] %d units, %d reps each, %d cores, out %s%s\n", length(units), reps, cores, out_dir,
	if (length(exclude_classes)) paste0(", excluding ", paste(exclude_classes, collapse = "/")) else ""))

done_reps <- function(path) {
	if (!file.exists(path)) return(0L)
	d <- tryCatch(utils::read.csv(path, stringsAsFactors = FALSE), error = function(e) NULL)
	if (is.null(d) || !nrow(d)) 0L else length(unique(d$rep))
}

run_unit <- function(u) {
	path <- file.path(out_dir, "rows", paste0(unit_id(u), ".csv.gz"))
	if (done_reps(path) >= reps) return(list(id = unit_id(u), status = "skipped"))
	# A reinstall of EDI under the run corrupts the lazy-load database for every later unit: the first unit that sees it
	# drops a sentinel and the rest skip at once, so the run stops instead of failing through the queue.
	if (file.exists(stop_file)) return(list(id = unit_id(u), status = "skipped: EDI install changed"))
	t0 <- proc.time()[["elapsed"]]
	res <- tryCatch({
		classes <- setdiff(suppressWarnings(suppressMessages(cal_study_classes(u$response_type, u$design, u$n))), exclude_classes)
		if (length(only_classes)) classes <- intersect(classes, only_classes)
		# One class at a time (same seed, so the same data and assignment for every class), with a heartbeat line in
		# <out-dir>/status/<unit>.txt naming the class now fitting: a stalled worker then names its class.
		hb <- file.path(out_dir, "status", paste0(unit_id(u), ".txt"))
		grid <- expand.grid(cls = classes, r = seq_len(reps), stringsAsFactors = FALSE)
		rows <- lapply(seq_len(nrow(grid)), function(i) { r <- grid$r[i]; cls <- grid$cls[i]
			cat(sprintf("%s rep %d %s\n", format(Sys.time(), "%H:%M:%S"), r, cls), file = hb, append = TRUE)
			tryCatch({
				# cpu_secs: the child's own CPU time (user + system) for the whole class on this replicate. Unlike the
				# per-task wall-clock fit_secs, it does not count time the machine spent suspended or on other jobs.
				job <- parallel::mcparallel({
					c0 <- proc.time()
					out <- suppressWarnings(suppressMessages(
						cal_stress_run_rep(u$scenario, u$response_type, u$design, u$n, r, cls)))
					c1 <- proc.time() - c0
					if (!is.null(out)) out$cpu_secs <- round(sum(c1[c("user.self", "sys.self")], na.rm = TRUE), 3)
					out
				}, silent = TRUE)
				got <- parallel::mccollect(job, wait = FALSE, timeout = fit_timeout)
				if (is.null(got)) {
					tools::pskill(job$pid, tools::SIGKILL); invisible(parallel::mccollect(job, wait = TRUE, timeout = 5))
					cat(sprintf("%s rep %d %s TIMEOUT\n", format(Sys.time(), "%H:%M:%S"), r, cls), file = hb, append = TRUE)
					entry <- cal_plan_entry(u$design)
					data.frame(inference_class = cls, method = NA_character_, formula = NA_character_, estimate = NA_real_,
						ci_a = NA_real_, ci_b = NA_real_, pval = NA_real_, null_value = NA_real_, p_at_ci_a = NA_real_,
						p_at_ci_b = NA_real_, fit_secs = fit_timeout, cpu_secs = NA_real_, status = "timeout",
						message = sprintf("fit exceeded %g s and was killed", fit_timeout), scenario = u$scenario,
						response_type = u$response_type, design = entry$design, prob_T = entry$prob_T,
						n = cal_study_effective_n(u$design, u$n), rep = r, stringsAsFactors = FALSE)
				} else {
					val <- got[[1L]]
					if (inherits(val, "try-error")) stop(attr(val, "condition") %||% simpleError(as.character(val)))
					val
				}
			},
			error = function(e) data.frame(inference_class = cls, method = NA_character_, formula = NA_character_,
				estimate = NA_real_, ci_a = NA_real_, ci_b = NA_real_, pval = NA_real_, null_value = NA_real_, p_at_ci_a = NA_real_,
				p_at_ci_b = NA_real_, fit_secs = NA_real_, cpu_secs = NA_real_, status = "harness_error", message = cal_clean_msg(conditionMessage(e)),
				scenario = u$scenario, response_type = u$response_type, design = cal_plan_entry(u$design)$design,
				prob_T = cal_plan_entry(u$design)$prob_T, n = u$n, rep = r, stringsAsFactors = FALSE)) })
		tab <- do.call(rbind, Filter(Negate(is.null), rows))
		if (is.null(tab)) stop("no rows (no applicable class)")
		bad <- grep("lazy-load database|EDI\\.rdb|EDI\\.rdx", tab$message, value = TRUE)
		if (length(bad)) stop(bad[[1L]])  # not saved: the unit reruns once EDI loads again
		tmp <- paste0(path, ".tmp")
		con <- gzfile(tmp, "w"); utils::write.csv(tab, con, row.names = FALSE); close(con)
		file.rename(tmp, path)
		"ok"
	}, error = function(e) {
		if (grepl("lazy-load database|EDI\\.rdb|EDI\\.rdx", conditionMessage(e))) writeLines(conditionMessage(e), stop_file)
		paste("unit error:", conditionMessage(e))
	})
	secs <- round(proc.time()[["elapsed"]] - t0, 1)
	cat(sprintf("[stress step1] %s: %s (%.1f s)\n", unit_id(u), res, secs))
	list(id = unit_id(u), status = res, secs = secs)
}

log <- mclapply(units, run_unit, mc.cores = cores, mc.preschedule = FALSE)
st <- vapply(log, function(x) if (is.list(x)) x$status else "worker died", character(1L))
cat(sprintf("[stress step1] finished: %s\n", paste(names(table(st)), table(st), sep = "=", collapse = ", ")))
