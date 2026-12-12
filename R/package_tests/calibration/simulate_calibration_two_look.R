#!/usr/bin/env Rscript
# Synthetic qualification only. Run from the repository root, passing an output directory.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L) stop("Supply an output directory.")
out_dir <- args[[1L]]
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
source("R/package_tests/calibration/calibration_study_plan_common.R")

set.seed(20261211)
m_total <- 129978L
n_first <- 500L
n_full <- 1000L
n_confirm <- 5000L
screen_q <- 0.05
confirm_alpha <- 0.01 / m_total
min_retention <- 0.99
margins <- c(0, 0.005, 0.01, 0.015, 0.02, 0.025, 0.03)
campaigns <- 120L

# Stress single marginal failures within otherwise well behaved units. The
# adverse event is rejection for size, or a miss for coverage. Tests within a
# unit are synthetic binomial draws, so these are qualification scenarios, not
# workload forecasts or a model of size/coverage dependence.
tests_per_unit <- 6L
n_units <- 13000L
n_null <- tests_per_unit * n_units
unit <- rep(seq_len(n_units), each = tests_per_unit)
bounds <- c(0.05, 0.075, 0.10)
bound <- rep(rep(bounds, length.out = n_units), each = tests_per_unit)
delta <- rep(c(0.01, 0.02, 0.03, 0.05, 0, 0), each = 500L)
tagged <- seq.int(1L, by = tests_per_unit, length.out = length(delta))
true_rate <- pmax(0.005, bound - 0.025)
true_rate[tagged] <- bound[tagged] + delta
tagged_bad <- tagged[delta > 0]
group <- interaction(bound[tagged_bad], delta[delta > 0], drop = TRUE)
group_id <- as.integer(group)
group_meta <- unique(data.frame(id = group_id, bound = bound[tagged_bad], excess = delta[delta > 0]))
group_meta <- group_meta[order(group_meta$id), ]
group_counts <- function(hit) tabulate(group_id[hit[tagged_bad]], nrow(group_meta))
baseline <- matrix(0L, nrow(group_meta), 2L)
losses <- array(0L, c(nrow(group_meta), length(margins), 2L))
saved <- false_screen <- false_confirm <- numeric(length(margins))
fixed_false_screen <- fixed_false_confirm <- 0
all_null_flags <- integer(length(margins) + 1L)

p_upper <- function(k, n, rate) stats::pbinom(k - 1L, n, rate, lower.tail = FALSE)
screen <- function(p) cal_bh_q(p, m_total) < screen_q

for (campaign in seq_len(campaigns)) {
    first <- rbinom(n_null, n_first, true_rate)
    late <- rbinom(n_null, n_full - n_first, true_rate)
    p <- c(p_upper(first + late, n_full, bound), rep(1, m_total - n_null))
    fixed <- screen(p)
    confirmation <- p_upper(rbinom(n_null, n_confirm, true_rate), n_confirm, bound) < confirm_alpha
    fixed_confirmed <- fixed[seq_len(n_null)] & confirmation
    null_tests <- true_rate <= bound
    fixed_false_screen <- fixed_false_screen + sum(fixed[seq_len(n_null)] & null_tests)
    fixed_false_confirm <- fixed_false_confirm + sum(fixed_confirmed & null_tests)
    baseline[, 1L] <- baseline[, 1L] + group_counts(fixed)
    baseline[, 2L] <- baseline[, 2L] + group_counts(fixed_confirmed)
    worst_margin <- apply(matrix(bound - first / n_first, nrow = tests_per_unit), 2L, min)

    # Separate all-null check at the gate bounds. Pair the fixed and two-look
    # draws so the subset check detects changes in multiplicity handling.
    null_first <- rbinom(n_null, n_first, bound)
    null_late <- rbinom(n_null, n_full - n_first, bound)
    null_p <- c(p_upper(null_first + null_late, n_full, bound), rep(1, m_total - n_null))
    null_fixed <- screen(null_p)
    all_null_flags[1L] <- all_null_flags[1L] + any(null_fixed)
    null_margin <- apply(matrix(bound - null_first / n_first, nrow = tests_per_unit), 2L, min)
    for (i in seq_along(margins)) {
        stopped <- worst_margin >= margins[i]
        stopped_tests <- which(stopped[unit])
        two_p <- p
        two_p[stopped_tests] <- 1
        two <- screen(two_p)
        stopifnot(length(two_p) == m_total, all(!two | fixed))
        two_confirmed <- two[seq_len(n_null)] & confirmation
        losses[, i, 1L] <- losses[, i, 1L] + group_counts(fixed & !two)
        losses[, i, 2L] <- losses[, i, 2L] + group_counts(fixed_confirmed & !two_confirmed)
        saved[i] <- saved[i] + sum(stopped) * (n_full - n_first)
        false_screen[i] <- false_screen[i] + sum(two[seq_len(n_null)] & null_tests)
        false_confirm[i] <- false_confirm[i] + sum(two_confirmed & null_tests)
        two_null_p <- null_p
        two_null_p[which(null_margin[unit] >= margins[i])] <- 1
        two_null <- screen(two_null_p)
        stopifnot(all(!two_null | null_fixed))
        all_null_flags[i + 1L] <- all_null_flags[i + 1L] + any(two_null)
    }
}
power <- do.call(rbind, lapply(seq_along(margins), function(i) {
    data.frame(group_meta, margin = margins[i], trials = tabulate(group_id, nrow(group_meta)) * campaigns,
        fixed_screen = baseline[, 1L], lost_screen = losses[, i, 1L],
        fixed_confirm = baseline[, 2L], lost_confirm = losses[, i, 2L])
}))
# The target is retention of at least 99% of fixed-design detection, evaluated on
# scenarios in which the fixed design has >= 80% power for that stage.
power$screen_target <- power$fixed_screen / power$trials >= 0.80
power$confirm_target <- power$fixed_confirm / power$trials >= 0.80
power$screen_retention <- 1 - power$lost_screen / power$fixed_screen
power$confirm_retention <- 1 - power$lost_confirm / power$fixed_confirm
summary <- do.call(rbind, lapply(seq_along(margins), function(i) {
    p <- power[power$margin == margins[i], ]
    data.frame(margin = margins[i], null_work_saved = saved[i] / (campaigns * n_units * n_full),
        min_screen_retention = min(p$screen_retention[p$screen_target]),
        min_confirm_retention = min(p$confirm_retention[p$confirm_target]),
        false_screen = false_screen[i], false_confirm = false_confirm[i],
        all_null_campaigns_flagged = all_null_flags[i + 1L])
}))
# A zero margin is a diagnostic comparator. Stopping requires an observed
# rate strictly inside every cell's bound.
summary$qualifies <- summary$margin > 0 & summary$min_screen_retention >= min_retention &
    summary$min_confirm_retention >= min_retention
write.csv(summary, file.path(out_dir, "summary.csv"), row.names = FALSE)
write.csv(power, file.path(out_dir, "power.csv"), row.names = FALSE)
print(summary, row.names = FALSE)
cat("Fixed design false screens:", fixed_false_screen, "; false confirmations:", fixed_false_confirm,
    "; all-null campaigns flagged:", all_null_flags[1L], "of", campaigns, "\n")
if (any(summary$qualifies)) {
    selected <- summary$margin[which(summary$qualifies)[1L]]
    stopped <- worst_margin >= selected
    estimates <- data.frame(unit, bound, true_rate, stopped = stopped[unit],
        replicates_run = ifelse(stopped[unit], n_first, n_full),
        adverse_events = ifelse(stopped[unit], first, first + late))
    estimates$rate <- estimates$adverse_events / estimates$replicates_run
    estimates$screen_p <- ifelse(estimates$stopped, 1,
        p_upper(estimates$adverse_events, estimates$replicates_run, bound))
    write.csv(estimates, file.path(out_dir, "example-screening-estimates.csv"), row.names = FALSE)
    cat("Selected first-look margin:", selected, "\n")
}
