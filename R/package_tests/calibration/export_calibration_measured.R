#!/usr/bin/env Rscript
# v1.0.7-TODO-16: export the measured size / coverage / bias of one calibration campaign as the compact
# table the package ships (plan new_feature_plans/v1_0_5/inference_validity_user_visibility.md, section 3).
#
# Usage:
#   Rscript export_calibration_measured.R --campaign-dir <dir> [--out <csv>] [--allow-incomplete]
#
# <dir> is one campaign folder of the calibration-results branch (README.md, campaign.env, status.txt,
# stats/tests.csv.gz, stats/est.csv.gz), e.g. a `git worktree`-free extraction:
#   mkdir -p $TMPDIR/c && for f in campaign.env status.txt stats/tests.csv.gz stats/est.csv.gz; do
#     mkdir -p "$TMPDIR/c/$(dirname $f)"; git show origin/calibration-results:campaigns/<id>/$f > "$TMPDIR/c/$f"; done
#
# The default --out is R/EDI/inst/extdata/calibration_measured.csv.xz (xz -9e: about 36% smaller than gzip, which
# matters because the source tarball is near CRAN's 5 MB limit; v1.0.7-TODO-164). The script refuses a campaign whose
# status.txt is not "complete" unless --allow-incomplete is given (for dry runs; never ship that output).
#
# One row per (response type, design label, class, procedure, formula, n, effect); by default only the
# null effect (--effects null,power50 etc. adds others, for coverage of the true estimand). The stage is
# the confirmation stage when the cell has one (fresh replicates, so not biased by the screen's
# selection), else the screen. The table stores counts, not rates, so it stays small: size = rej / reps
# (finite p-values, alpha 0.05), coverage = cov / reps_ci; a reader computes Clopper-Pearson intervals.
# Bias and SD of the estimate (d = estimate - true estimand; class-level, shared by the class's
# procedures) are rounded to 4 significant digits. The campaign id, EDI commit and status go to a
# sidecar `<out>.dcf`, not to every row. Output is gzip-compressed when --out ends in .gz.

suppressPackageStartupMessages(library(data.table))
`%||%` <- function(a, b) if (is.null(a) || !length(a)) b else a

args <- commandArgs(trailingOnly = TRUE)
arg_value <- function(flag, default = NULL) {
	i <- match(flag, args)
	if (is.na(i)) return(default)
	if (i == length(args)) stop(flag, " needs a value", call. = FALSE)
	args[[i + 1L]]
}
campaign_dir <- arg_value("--campaign-dir")
if (is.null(campaign_dir)) stop("--campaign-dir is required", call. = FALSE)
script_dir <- local({
	f <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
	if (length(f)) dirname(normalizePath(f[[1L]])) else getwd()
})
out <- arg_value("--out", file.path(script_dir, "..", "..", "EDI", "inst", "extdata", "calibration_measured.csv.xz"))
effects <- strsplit(arg_value("--effects", "null"), ",", fixed = TRUE)[[1L]]
allow_incomplete <- "--allow-incomplete" %in% args

read_env <- function(path) {
	if (!file.exists(path)) stop("missing ", path, call. = FALSE)
	l <- grep("=", readLines(path, warn = FALSE), value = TRUE, fixed = TRUE)
	stats::setNames(sub("^[^=]*=", "", l), sub("=.*$", "", l))
}
env <- read_env(file.path(campaign_dir, "campaign.env"))
status <- trimws(readLines(file.path(campaign_dir, "status.txt"), warn = FALSE)[1L])
if (!identical(status, "complete") && !allow_incomplete) {
	stop("campaign status is '", status, "', not 'complete'; pass --allow-incomplete for a dry run", call. = FALSE)
}
campaign_id <- basename(normalizePath(campaign_dir))
sha <- unname(env[["SHA"]])

tests <- fread(file.path(campaign_dir, "stats", "tests.csv.gz"))
est <- fread(file.path(campaign_dir, "stats", "est.csv.gz"))

cell_key <- c("response_type", "design", "prob_T", "inf_class", "formula", "n_nominal", "effect_label")
# Prefer the confirmation stage per cell and procedure (fresh replicates), else the screen.
pick_stage <- function(x, by) {
	x[, has_confirm := any(stage == "confirm"), by = by]
	x <- x[stage == "confirm" | !has_confirm]
	x[, has_confirm := NULL]
	x
}
tests <- pick_stage(tests, c(cell_key, "inf_procedure"))
est <- pick_stage(est, cell_key)

tests <- tests[effect_label %in% effects]
est <- est[effect_label %in% effects]
t <- tests[, .(response_type, design, prob_T, inf_class, procedure = inf_procedure, formula, n = n_nominal,
	effect = effect_label, stage, reps = n_p, rej = fifelse(effect_label == "null", rej, NA_integer_), reps_ci = n_ci, cov)]
e <- est[, .(response_type, design, prob_T, inf_class, formula, n = n_nominal, effect = effect_label,
	n_est, bias = fifelse(n_est > 0, sum_d / n_est, NA_real_),
	sd = fifelse(n_est > 1, sqrt(pmax(0, (sum_d2 - sum_d^2 / n_est) / (n_est - 1))), NA_real_))]
res <- merge(t, e, by = c("response_type", "design", "prob_T", "inf_class", "formula", "n", "effect"), all.x = TRUE)
res[, design := fifelse(is.na(prob_T) | prob_T == 0.5, design, sprintf("%s@prob_T=%s", design, format(prob_T)))]
res[, prob_T := NULL]
setnames(res, "inf_class", "class")
cols <- c("response_type", "design", "class", "procedure", "formula", "n", "effect", "stage", "reps", "rej", "reps_ci", "cov",
	"n_est", "bias", "sd")
res <- res[, ..cols]
setorderv(res, c("response_type", "design", "class", "procedure", "formula", "n", "effect"))
res[, `:=`(bias = signif(bias, 4L), sd = signif(sd, 4L))]
dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
if (grepl("\\.xz$", out)) {
	tmp <- tempfile(fileext = ".csv")
	fwrite(res, tmp)
	con <- xzfile(out, "wb", compression = -9L)
	writeBin(readBin(tmp, "raw", file.size(tmp)), con)
	close(con)
	unlink(tmp)
} else fwrite(res, out)
meta <- data.frame(campaign = campaign_id, edi_commit = sha, status = status, started = unname(env[["STARTED"]]),
	analysis_commit = unname(env[["ANALYSIS_SHA"]] %||% NA_character_), effects = paste(effects, collapse = ","),
	exported = format(Sys.time(), "%Y-%m-%dT%H:%MZ", tz = "UTC"))
write.dcf(meta, paste0(sub("\\.(gz|xz)$", "", out), ".dcf"))
cat(sprintf("export_calibration_measured: %d rows from campaign %s (status %s, EDI %s) -> %s (%.1f MB)\n",
	nrow(res), campaign_id, status, substr(sha, 1L, 8L), out, file.size(out) / 2^20))
