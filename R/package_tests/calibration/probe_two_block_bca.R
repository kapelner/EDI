#!/usr/bin/env Rscript
# TODO-77. Exercise the BCa cores directly while the production two-block gate
# remains active. Run from the repository root with an existing native build.
if (!"package:EDI" %in% search()) library(EDI)
set_num_cores(1L)
B <- 999L
reps <- 2000L

# Frisch-Waugh-Lovell for y ~ treatment + block + age with frequency weights.
# Each column of weights is one sample. Residualize within each block first.
risk_diff <- function(weights, treatment, block, age, y) {
    sufficient <- cbind(treatment, age, y, treatment * age, treatment * y, age^2, age * y)
    cross_products <- matrix(0, 5L, ncol(weights))
    for (h in unique(block)) {
        ix <- block == h
        weights_h <- weights[ix, , drop = FALSE]
        sums <- crossprod(sufficient[ix, , drop = FALSE], weights_h)
        size <- colSums(weights_h)
        a <- sums[1L, ]
        x <- sums[2L, ]
        outcome <- sums[3L, ]
        cross_products <- cross_products + rbind(a - a^2 / size, sums[4L, ] - a * x / size,
            sums[5L, ] - a * outcome / size, sums[6L, ] - x^2 / size,
            sums[7L, ] - x * outcome / size)
    }
    ax <- cross_products[2L, ]
    xx <- cross_products[4L, ]
    denominator <- cross_products[1L, ] - ax^2 / xx
    estimate <- (cross_products[3L, ] - ax * cross_products[5L, ] / xx) / denominator
    estimate[!is.finite(denominator) | denominator < 1e-10] <- NA_real_
    estimate
}

layout <- function(n) {
    block <- rep(1:2, each = n / 2L)
    treatment <- rep(rep(0:1, each = n / 4L), 2L)
    list(block = block, treatment = treatment)
}

# Verify the independent sufficient statistics and acceleration on F3.
set.seed(2)
n <- 80L
A <- sample(rep(0:1, 40))
block <- integer(n)
for (a in 0:1) block[A == a] <- sample(rep(0:1, 20))
y <- rbinom(n, 1, 0.1 + 0.2 * A)
age <- rnorm(n)
des <- DesignFixedBlocking$new(n = n, response_type = "incidence", strata_cols = "block")
des$add_all_subjects_to_experiment(data.frame(age, block = factor(block)))
des$assign_w_to_all_subjects(w_precomputed = A)
des$add_all_subject_responses(y)
inf <- InferenceIncidRiskDiff$new(des)
inf$num_cores <- 1L
private <- inf$.__enclos_env__$private
fixture <- data.frame(y, A, block = factor(block), age)
lay <- private$jackknife_stratified_layout("observation_within_block")
deleted <- unlist(lay$delete)
leave <- 1 - diag(n)
candidate <- risk_diff(leave[, deleted], A, block, age, y)
direct <- vapply(deleted, function(i) unname(coef(lm(y ~ A + block + age, data = fixture[-i, ]))["A"]), numeric(1L))
package <- private$approximate_jackknife_distribution_beta_hat_T_private(unit = "observation_within_block")
centered <- ave(direct, lay$strata) - direct
acceleration <- sum(centered^3) / (6 * sum(centered^2)^1.5)
stopifnot(max(abs(candidate - direct), abs(package - direct)) < 1e-12,
    abs(acceleration - EDI:::edi_jackknife_acceleration(candidate, lay$strata)) < 1e-12)
# A private draw from the normal entry point also verifies weighted refits.
for (iteration in 1:10) {
    indices <- des$.__enclos_env__$private$draw_bootstrap_indices()$i_b
    stopifnot(identical(as.integer(table(block[indices])), c(40L, 40L)))
    reference <- coef(lm(y ~ A + block + age, data = fixture[indices, ]))["A"]
    weights <- matrix(tabulate(indices, nbins = n), ncol = 1L)
    stopifnot(abs(risk_diff(weights, A, block, age, y) - reference) < 1e-12)
}
cat("F3 acceleration", format(acceleration, digits = 10), "\n")

simulate <- function(n, baseline, effect, seed) {
    set.seed(seed)
    design <- layout(n)
    block <- design$block
    treatment <- design$treatment
    leave <- 1 - diag(n)
    whole <- cbind(rep(1, n), leave)
    calculate <- function() {
        age <- rnorm(n)
        risk <- baseline[block] + effect * treatment
        y <- rbinom(n, 1L, risk)
        fit <- risk_diff(whole, treatment, block, age, y)
        weights <- rbind(rmultinom(B, n / 2L, rep(1, n / 2L)), rmultinom(B, n / 2L, rep(1, n / 2L)))
        draws <- risk_diff(weights, treatment, block, age, y)
        draws <- draws[is.finite(draws)]
        est <- fit[1L]
        # Nearly constant OLS results are set to zero at a tolerance below
        # floating-point noise for this experiment, for consistent midranks.
        draws <- round(draws, 13L)
        est <- round(est, 13L)
        ci <- private$bca_ci_core(draws, 0.05, est, fit[-1L], "",
            function(reason) c(NA_real_, NA_real_), strata = block)
        pv <- private$bca_pval_core(draws, est, effect, fit[-1L], "", function(reason) NA_real_, strata = block)
        pct <- quantile(draws, c(0.025, 0.975), names = FALSE, type = 8)
        c(bca_ci = all(is.finite(ci)), bca_p = is.finite(pv), rejected = isTRUE(pv < 0.05),
            bca_covered = isTRUE(ci[1L] <= effect && ci[2L] >= effect),
            pct_covered = pct[1L] <= effect && pct[2L] >= effect, finite_draws = length(draws),
            zero_events = sum(y) == 0L)
    }
    totals <- rowSums(replicate(reps, calculate()))
    cat(sprintf("n=%d, baseline=%s, effect=%.2f, reps=%d: %s\n", n, paste(baseline, collapse = "/"),
        effect, reps, paste(names(totals), totals, sep = "=", collapse = " ")))
}

sample_sizes <- c(24L, 80L, 200L)
for (i in seq_along(sample_sizes)) {
    n_sim <- sample_sizes[i]
    simulate(n_sim, c(0.15, 0.35), 0, 77000L + i)
    simulate(n_sim, c(0.02, 0.05), 0.05, 77100L + i)
}
