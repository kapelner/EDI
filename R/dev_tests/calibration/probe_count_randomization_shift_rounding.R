#!/usr/bin/env Rscript
# v1.0.7-TODO-285: coverage of the count randomization intervals at low means, with the package's rounded sharp-null shift and
# with the same shift left unrounded, on the same data sets and draws. Coverage is the share of data sets whose p-value at
# the true log rate ratio is at least 0.05 (what inverting the test covers); no interval search is run.
# Usage: Rscript probe_count_randomization_shift_rounding.R <score|estimate> <classes,comma-separated> <control means> <effect> \
#          <replicates> <out.csv> [first seed]
# Set EDI_PROBE_LOAD_ALL=<path to R/EDI> to use the checkout's R sources over its existing library (never compiles).

args <- commandArgs(TRUE)
statistic <- args[1L]
classes <- strsplit(args[2L], ",")[[1L]]
means <- as.numeric(strsplit(args[3L], ",")[[1L]])
effect <- as.numeric(args[4L])
reps <- as.integer(args[5L])
out <- args[6L]
seed0 <- if (length(args) >= 7L) as.integer(args[7L]) else 1L
src <- Sys.getenv("EDI_PROBE_LOAD_ALL")
if (nzchar(src)) pkgload::load_all(src, compile = FALSE, quiet = TRUE) else library(EDI)

# The package's shift without as.integer(round()).
unrounded_shift <- function(y, w, delta, transform_responses, response_type, inverse = FALSE, zero_one_logit_clamp = NULL) {
	if (delta != 0) y[w == 1] <- y[w == 1] * exp(if (isTRUE(inverse)) -delta else delta)
	y
}
# The score statistic imputes the control outcomes in its own helper, which rounds too.
ns <- asNamespace("EDI")
rounded_controls <- get("rand_score_imputed_controls", ns)
unrounded_controls <- function(private, delta) {
	out <- list(y = as.numeric(private$y), y_L = NULL, y_R = NULL)
	tr <- which(as.numeric(private$w) == 1)
	out$y[tr] <- out$y[tr] * exp(-as.numeric(delta))
	out
}
set_controls <- function(f) {
	unlockBinding("rand_score_imputed_controls", ns)
	assign("rand_score_imputed_controls", f, ns)
	lockBinding("rand_score_imputed_controls", ns)
}
one <- function(cls, mean0, seed, rounded) {
	set.seed(seed)
	n <- 60L
	des <- DesignFixediBCRD$new(n = n, response_type = "count", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rpois(n, mean0 * exp(effect * des$get_w())))
	inf <- get(cls)$new(des, model_formula = ~ 1, verbose = FALSE)
	inf$num_cores <- 1L
	set_controls(if (rounded) rounded_controls else unrounded_controls)
	if (!rounded) {
		private <- inf$.__enclos_env__$private
		if (bindingIsLocked("shift_randomization_responses", private)) unlockBinding("shift_randomization_responses", private)
		private$shift_randomization_responses <- unrounded_shift
	}
	tryCatch(suppressMessages(suppressWarnings(as.numeric(inf$compute_pval(delta = effect,
		procedure = edi_randomization(r = 199, seed = seed, statistic = statistic))))), error = function(e) NA_real_)
}
for (cls in classes) for (mean0 in means) {
	p <- vapply(seed0 - 1L + seq_len(reps), function(s) c(one(cls, mean0, s, TRUE), one(cls, mean0, s, FALSE)), numeric(2))
	row <- data.frame(statistic, class = cls, control_mean = mean0, effect, reps,
		rounded_finite = sum(is.finite(p[1L, ])), rounded_coverage = mean(p[1L, ] >= 0.05, na.rm = TRUE),
		p_values_that_differ = sum(p[1L, ] != p[2L, ], na.rm = TRUE), unrounded_finite = sum(is.finite(p[2L, ])), unrounded_coverage = mean(p[2L, ] >= 0.05, na.rm = TRUE),
		mc_se = sqrt(0.05 * 0.95 / max(1, sum(is.finite(p[1L, ])))), first_seed = seed0)
	write.table(row, out, sep = ",", row.names = FALSE, col.names = !file.exists(out), append = file.exists(out))
}
