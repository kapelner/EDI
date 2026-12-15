#!/usr/bin/env Rscript
# Synthetic qualification only. Run from the repository root, passing an output directory.
args <- commandArgs(trailingOnly = TRUE)
if (!length(args) || length(args) > 2L || (length(args) == 2L && args[[2L]] != "--campaign-like")) {
    stop("Supply an output directory and optionally --campaign-like.")
}
campaign_like <- length(args) == 2L
out_dir <- args[[1L]]
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
source("R/package_tests/calibration/calibration_study_plan_common.R")

set.seed(if (campaign_like) 20261215L else 20261211L)
m_total <- 129978L
n_first <- 500L
n_full <- 1000L
screen_q <- 0.05
confirm_alpha <- 0.01 / m_total
min_retention <- 0.99
margins <- c(0, 0.005, 0.01, 0.015, 0.02, 0.025, 0.03)
campaigns <- 120L

# Stress single marginal failures within otherwise well behaved units. The
# adverse event is rejection for size, or a miss for coverage. In campaign-like
# mode, half the replicates in expectation share an adverse-event uniform among
# tests within each unit. Finite yields vary by unit and by test. This is a
# stress model of dependence rather than an estimate from campaign marginals.
tests_per_unit <- 6L
n_units <- 13000L
n_null <- tests_per_unit * n_units
unit <- rep(seq_len(n_units), each = tests_per_unit)
bounds <- c(0.05, 0.075, 0.10)
bound <- rep(rep(bounds, length.out = n_units), each = tests_per_unit)
delta <- rep(c(0.01, 0.02, 0.03, 0.05, 0, 0), each = 500L)
tagged <- seq.int(1L, by = tests_per_unit, length.out = length(delta))
first_slot <- seq.int(1L, n_null, by = tests_per_unit)
baseline_slot <- first_slot + 1L
true_rate <- pmax(0.005, bound - 0.025)
true_rate[tagged] <- bound[tagged] + delta
tagged_bad <- tagged[delta > 0]
n_confirm <- rep(5000L, n_null)
eligible <- rep(TRUE, n_null)
if (campaign_like) {
    n_confirm <- rep(sample(c(1000L, 5000L), n_units, replace = TRUE), each = tests_per_unit)
    eligible[first_slot[seq(1L, n_units, by = 4L)] + tests_per_unit - 1L] <- FALSE
    unit_yield <- sample(c(1, 0.98, 0.8, 0.45), n_units, replace = TRUE, prob = c(0.85, 0.10, 0.03, 0.02))
    test_yield <- sample(c(1, 0.95, 0.4, 0.04), n_null, replace = TRUE, prob = c(0.975, 0.015, 0.005, 0.005))
}
group_meta <- data.frame(bound = bound[tagged_bad], excess = delta[delta > 0])
if (campaign_like) group_meta$confirm_reps <- n_confirm[tagged_bad]
group <- interaction(group_meta, drop = TRUE)
group_id <- as.integer(group)
group_meta <- unique(data.frame(id = group_id, group_meta))
group_meta <- group_meta[order(group_meta$id), ]
group_counts <- function(hit) tabulate(group_id[hit[tagged_bad]], nrow(group_meta))
baseline <- matrix(0L, nrow(group_meta), 2L)
losses <- array(0L, c(nrow(group_meta), length(margins), 2L))
saved <- false_screen <- false_confirm <- numeric(length(margins))
fixed_false_screen <- fixed_false_confirm <- 0
false_unresolved <- numeric(length(margins))
fixed_false_unresolved <- 0
all_null_flags <- integer(length(margins) + 1L)

p_upper <- function(k, n, rate) stats::pbinom(k - 1L, n, rate, lower.tail = FALSE)
screen <- function(p) cal_bh_q(p, m_total) < screen_q

draw_look <- function(reps, rate) {
    reps <- rep_len(reps, n_null)
    if (!campaign_like) return(list(events = rbinom(n_null, reps, rate), finite = reps))

    # Common draws use one uniform per replicate. Only the first test can have
    # a higher adverse-event probability, so its events include all shared
    # baseline events plus a binomial draw from the remaining uniforms.
    shared <- rbinom(n_units, reps[first_slot], 0.5)
    shared_finite <- rbinom(n_units, shared, unit_yield)
    separate_finite <- rbinom(n_units, reps[first_slot] - shared, unit_yield)
    baseline_rate <- rate[baseline_slot]
    baseline_events <- rbinom(n_units, shared_finite, baseline_rate)
    shared_events <- rep(baseline_events, each = tests_per_unit)
    shared_events[first_slot] <- baseline_events + rbinom(n_units, shared_finite - baseline_events,
        (rate[first_slot] - baseline_rate) / (1 - baseline_rate))

    # Thin adverse and non-adverse shared outcomes separately so finite bounds
    # apply to each metric without changing its conditional event probability.
    finite_events <- rbinom(n_null, shared_events, test_yield)
    finite_other <- rbinom(n_null, rep(shared_finite, each = tests_per_unit) - shared_events, test_yield)
    separate <- rbinom(n_null, rep(separate_finite, each = tests_per_unit), test_yield)
    list(events = finite_events + rbinom(n_null, separate, rate), finite = finite_events + finite_other + separate)
}

test_p <- function(events, finite) {
    ifelse(eligible & finite >= 30L, p_upper(events, finite, bound), 1)
}

unit_margin <- function(look) {
    # Do not stop if an eligible metric lacks enough results or is low yield
    # at the first look. Unsupported metrics do not enter this decision.
    margin <- ifelse(look$finite >= max(30L, n_first * 0.5), bound - look$events / look$finite, -Inf)
    margin[!eligible] <- Inf
    apply(matrix(margin, nrow = tests_per_unit), 2L, min)
}

for (campaign in seq_len(campaigns)) {
    first <- draw_look(n_first, true_rate)
    late <- draw_look(n_full - n_first, true_rate)
    p <- c(test_p(first$events + late$events, first$finite + late$finite), rep(1, m_total - n_null))
    fixed <- screen(p)
    confirm <- draw_look(n_confirm, true_rate)
    confirmation <- test_p(confirm$events, confirm$finite) < confirm_alpha
    fixed_confirmed <- fixed[seq_len(n_null)] & confirmation
    unresolved <- !confirmation & confirm$finite < 500L
    null_tests <- true_rate <= bound
    fixed_false_screen <- fixed_false_screen + sum(fixed[seq_len(n_null)] & null_tests)
    fixed_false_confirm <- fixed_false_confirm + sum(fixed_confirmed & null_tests)
    fixed_false_unresolved <- fixed_false_unresolved + sum(fixed[seq_len(n_null)] & unresolved & null_tests)
    baseline[, 1L] <- baseline[, 1L] + group_counts(fixed)
    baseline[, 2L] <- baseline[, 2L] + group_counts(fixed_confirmed)
    worst_margin <- unit_margin(first)

    # Separate all-null check at the gate bounds. Pair the fixed and two-look
    # draws so the subset check detects changes in multiplicity handling.
    null_first <- draw_look(n_first, bound)
    null_late <- draw_look(n_full - n_first, bound)
    null_p <- c(test_p(null_first$events + null_late$events, null_first$finite + null_late$finite), rep(1, m_total - n_null))
    null_fixed <- screen(null_p)
    all_null_flags[1L] <- all_null_flags[1L] + any(null_fixed)
    null_margin <- unit_margin(null_first)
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
        false_unresolved[i] <- false_unresolved[i] + sum(two[seq_len(n_null)] & unresolved & null_tests)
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
if (campaign_like) summary$false_screen_unresolved <- false_unresolved
write.csv(summary, file.path(out_dir, "summary.csv"), row.names = FALSE)
write.csv(power, file.path(out_dir, "power.csv"), row.names = FALSE)
print(summary, row.names = FALSE)
cat("Fixed design false screens:", fixed_false_screen, "; false confirmations:", fixed_false_confirm,
    "; all-null campaigns flagged:", all_null_flags[1L], "of", campaigns, "\n")
if (campaign_like) cat("Fixed design false screens unresolved due to fewer than 500 finite results:", fixed_false_unresolved, "\n")
if (any(summary$qualifies)) {
    selected <- summary$margin[which(summary$qualifies)[1L]]
    stopped <- worst_margin >= selected
    estimates <- data.frame(unit, bound, true_rate, stopped = stopped[unit],
        replicates_run = ifelse(stopped[unit], n_first, n_full),
        finite_results = ifelse(stopped[unit], first$finite, first$finite + late$finite),
        adverse_events = ifelse(stopped[unit], first$events, first$events + late$events))
    if (campaign_like) estimates$eligible <- eligible
    estimates$rate <- ifelse(estimates$finite_results > 0, estimates$adverse_events / estimates$finite_results, NA_real_)
    estimates$screen_p <- ifelse(estimates$stopped, 1,
        test_p(estimates$adverse_events, estimates$finite_results))
    write.csv(estimates, file.path(out_dir, "example-screening-estimates.csv"), row.names = FALSE)
    cat("Selected first-look margin:", selected, "\n")
}

if (campaign_like) {
    # The subset argument above assumes identical gate levels on tests that
    # continue. Reproduce the effect of the live rate gate, which can instead
    # change the largest-n level after a smaller-n look stops.
    source("R/package_tests/calibration/calibration_study_stats.R")
    source("R/package_tests/calibration/convergence_calibration_study.R")
    n <- c(50L, 200L, 1000L)
    expected <- 0.5
    levels <- cal_gate_levels(rep("asymptotic", 3L), rep(expected, 3L), rep("registered", 3L), n, n == max(n))$size
    result <- function(events, finite, stopped) {
        err <- events / finite - 0.05
        se <- sqrt(0.05 * 0.95 / finite)
        points <- data.frame(n_nominal = n, n_eff = n, err = err, se0 = se, se = se, y = events, m = finite)
        verdict <- conv_cell_row(points, "size", "binom", 0.05, "asymptotic", expected, "registered")$verdict
        level <- levels
        if (verdict == "slower" && err[3L] > 0) level[3L] <- 0.05
        p <- p_upper(events, finite, level)
        if (stopped) p[1L] <- 1
        data.frame(stopped, n, events, finite, verdict, level, p, q = cal_bh_q(p, m_total))
    }
    fixed <- result(c(160L, 105L, 89L), rep(1000L, 3L), FALSE)
    stopped <- result(c(22L, 105L, 89L), c(500L, 1000L, 1000L), TRUE)
    stopifnot(22 / 500 <= 0.05 - 0.005, fixed$q[3L] >= screen_q, stopped$q[3L] < screen_q)
    write.csv(rbind(fixed, stopped), file.path(out_dir, "rate-gate-counterexample.csv"), row.names = FALSE)
}
