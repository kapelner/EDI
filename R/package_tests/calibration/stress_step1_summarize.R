#!/usr/bin/env Rscript
# Calibration stress study, Step 1 summary (v1.1.0-TODO-288). Reads <out-dir>/rows/*.csv.gz from
# stress_step1_measure.R and writes to <out-dir>/summary/:
#   cost.csv       seconds per replicate per unit (all classes) and per (unit, class)
#   yield.csv      per (unit, class, formula, procedure): replicates, share with a finite p-value, share errored / refused
#   size.csv       per (unit, class, formula, procedure): rejections at 0.05 among finite p-values, Clopper-Pearson 95%
#                  interval, regime (EDI_INFERENCE_PROCEDURE_REGIME), and `flag` = TRUE when a finite-sample procedure's
#                  interval lies wholly above 0.05 (an early sign of a bug: rand on any design, exact on its own design)
#   timeouts.csv   fits the runner killed at --fit-timeout, per (unit, class)
#   projection.csv rough campaign cost at --target-reps per cell, scaled from the measured units
#   README.md      the headline numbers
# No EDI needed. Usage: Rscript stress_step1_summarize.R --out-dir DIR [--target-reps 10000] [--full-designs 31]

script_dir <- dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])))
args <- commandArgs(TRUE)
arg_value <- function(flag, default = NULL) { i <- match(flag, args); if (is.na(i) || i == length(args)) default else args[[i + 1L]] }
out_dir <- arg_value("--out-dir"); if (is.null(out_dir)) stop("--out-dir is required")
target_reps <- as.numeric(arg_value("--target-reps", "10000"))
full_designs <- as.numeric(arg_value("--full-designs", "31"))
source(file.path(script_dir, "..", "..", "EDI", "R", "inference_procedure_regime.R"))
source(file.path(script_dir, "calibration_common.R"))

files <- list.files(file.path(out_dir, "rows"), pattern = "\\.csv\\.gz$", full.names = TRUE)
if (!length(files)) stop("no unit files under ", file.path(out_dir, "rows"))
d <- lapply(files, function(f) { x <- utils::read.csv(f, stringsAsFactors = FALSE); x$unit <- sub("\\.csv\\.gz$", "", basename(f)); x })
all_cols <- unique(unlist(lapply(d, names)))  # units saved before a column existed (e.g. cpu_secs) get it as NA
d <- do.call(rbind, lapply(d, function(x) { for (k in setdiff(all_cols, names(x))) x[[k]] <- NA; x[all_cols] }))
d$formula[is.na(d$formula)] <- ""
sdir <- file.path(out_dir, "summary"); dir.create(sdir, showWarnings = FALSE, recursive = TRUE)
ukey <- c("unit", "scenario", "response_type", "design", "prob_T", "n")

# Cost: wall seconds per replicate (sum of task fit_secs; the design build is not timed per task and is small).
reps_per_unit <- aggregate(rep ~ unit, d, function(r) length(unique(r)))
names(reps_per_unit)[2] <- "reps"
cost <- aggregate(fit_secs ~ unit + scenario + response_type + design + prob_T + n, d, sum, na.action = na.pass)
cost <- merge(cost, reps_per_unit)
cost$secs_per_rep <- round(cost$fit_secs / cost$reps, 2)
cost_cls <- aggregate(fit_secs ~ unit + response_type + n + inference_class, d[!is.na(d$inference_class), ], sum)
cost_cls <- merge(cost_cls, reps_per_unit)
cost_cls$secs_per_rep <- round(cost_cls$fit_secs / cost_cls$reps, 3)
utils::write.csv(cost[order(-cost$secs_per_rep), ], file.path(sdir, "cost.csv"), row.names = FALSE)
utils::write.csv(cost_cls[order(-cost_cls$secs_per_rep), ], file.path(sdir, "cost_by_class.csv"), row.names = FALSE)

# Design-level failures (the design could not be built or assigned on that replicate's data).
de <- d[d$status %in% c("design_error", "harness_error"), ]
de_tab <- if (nrow(de)) aggregate(rep ~ unit + status + message, de, length) else data.frame()
utils::write.csv(de_tab, file.path(sdir, "design_errors.csv"), row.names = FALSE)

# Fits killed by the runner's --fit-timeout (a hang or a pathologically slow fit), per (unit, class).
to <- d[d$status %in% "timeout", ]
to_tab <- if (nrow(to)) aggregate(rep ~ unit + scenario + response_type + design + prob_T + n + inference_class, to, length) else data.frame()
if (nrow(to_tab)) names(to_tab)[names(to_tab) == "rep"] <- "timeouts"
utils::write.csv(to_tab, file.path(sdir, "timeouts.csv"), row.names = FALSE)

# Yield and size per task.
t <- d[!is.na(d$inference_class) & !d$status %in% "timeout", ]
t$finite <- is.finite(t$pval)
t$rej <- t$finite & t$pval < 0.05
key <- c(ukey, "inference_class", "formula", "method")
g <- split(t, interaction(t[key], drop = TRUE, lex.order = TRUE))
s <- do.call(rbind, lapply(g, function(x) {
	k <- sum(x$rej); m <- sum(x$finite)
	ci <- if (m > 0) calib_cp_interval(k, m) else c(NA_real_, NA_real_)
	data.frame(x[1, key], reps = nrow(x), n_finite = m, yield = round(m / nrow(x), 3),
		share_error = round(mean(x$status == "error"), 3), share_unsupported = round(mean(x$status == "unsupported"), 3),
		rej = k, size = if (m > 0) round(k / m, 4) else NA_real_, size_lo = round(ci[1], 4), size_hi = round(ci[2], 4),
		top_message = { msg <- x$message[x$status %in% c("error", "nonestimable") & !is.na(x$message)]
			if (length(msg)) names(sort(table(msg), decreasing = TRUE))[1] else NA_character_ },
		stringsAsFactors = FALSE)
}))
base_label <- if (exists("inference_procedure_base_label", mode = "function")) inference_procedure_base_label(s$method) else s$method
s$regime <- unname(EDI_INFERENCE_PROCEDURE_REGIME[base_label])
s$weak_null <- s$scenario == "hetero_arm"
s$flag <- s$regime %in% "finite_sample" & !s$weak_null & is.finite(s$size_lo) & s$size_lo > 0.05
utils::write.csv(s[order(!s$flag, -s$size), ], file.path(sdir, "size.csv"), row.names = FALSE)
utils::write.csv(s[order(s$yield), c(key, "reps", "yield", "share_error", "share_unsupported", "top_message")],
	file.path(sdir, "yield.csv"), row.names = FALSE)

# Projection: measured units cover 6 of the study's designs and n = 10 / 30; the campaign runs every design (scaled by
# full_designs / measured designs per scenario) at n = 10, 15, 20, 30 (scaled by 4 / 2, using the mean of the two n).
meas_designs <- length(unique(paste(cost$design, cost$prob_T)))
per_rep_total <- sum(cost$secs_per_rep)
n_factor <- 4 / length(unique(cost$n))
core_h <- per_rep_total * target_reps * n_factor * (full_designs / meas_designs) / 3600
proj <- data.frame(measured_units = nrow(cost), measured_designs = meas_designs, secs_per_rep_all_units = round(per_rep_total, 1),
	target_reps = target_reps, n_factor = n_factor, design_factor = round(full_designs / meas_designs, 2),
	core_hours = round(core_h), runner_hours_at_16_jobs_2_cores = round(core_h / 32))
utils::write.csv(proj, file.path(sdir, "projection.csv"), row.names = FALSE)

fl <- s[s$flag, ]
writeLines(c(
	"# Calibration stress study: Step 1 summary", "",
	sprintf("Units: %d; replicates per unit: %s; task rows: %d.", nrow(cost), paste(sort(unique(reps_per_unit$reps)), collapse = "/"), nrow(t)), "",
	sprintf("Projected campaign cost at %d reps/cell: ~%s core-hours (~%s h on 16 two-core runners). Rough: scaled from %d measured designs.",
		target_reps, format(round(core_h), big.mark = ","), format(round(core_h / 32), big.mark = ","), meas_designs), "",
	sprintf("Finite-sample cells whose 95%% interval lies above 0.05 (sharp-null scenarios): %d.", nrow(fl)),
	sprintf("Tasks with yield < 50%%: %d of %d.", sum(s$yield < 0.5), nrow(s)),
	sprintf("Design build/assign failures: %d replicates.", if (nrow(de)) sum(de_tab$rep) else 0L),
	sprintf("Fits killed by the per-fit timeout: %d (classes: %s).", nrow(to),
		if (nrow(to)) paste(sort(unique(to$inference_class)), collapse = ", ") else "none")
), file.path(sdir, "README.md"))
cat(readLines(file.path(sdir, "README.md")), sep = "\n")
