#!/usr/bin/env Rscript
# TODO-122. Run from the repository root with an existing EDI install.
# Pass "confirm" to repeat the n = 200 and 320 unequal-allocation cells on fresh seeds.
library(EDI)
script_dir <- "R/package_tests/calibration"
source(file.path(script_dir, "calibration_study_common.R"))
set_num_cores(1L)
confirm <- identical(commandArgs(trailingOnly = TRUE), "confirm")
grid <- if (confirm) data.frame(n = c(200L, 320L), prob_T = 0.2) else
    expand.grid(n = c(100L, 160L, 200L, 240L, 320L), prob_T = c(0.2, 0.5))
reps <- if (confirm) 2000L else 300L
rep_offset <- if (confirm) 11000L else 8000L
threshold <- EDI:::EDI_JACKKNIFE_MIN_PERMUTED_BLOCKS_PER_STRATUM
stopifnot(threshold == 5L)

# Independently permute each stratum's fixed-composition blocks, truncating its
# last block to the number of remaining arrivals. This samples the SPBR law.
draw_spbr <- function(stratum, block_size, allocation) {
    w <- integer(length(stratum))
    block <- rep(c(1L, 0L), c(round(block_size * allocation), round(block_size * (1 - allocation))))
    for (ix in split(seq_along(stratum), stratum)) {
        draws <- replicate(ceiling(length(ix) / block_size), sample(block))
        w[ix] <- as.vector(draws)[seq_along(ix)]
    }
    w
}

permuted_units <- function(stratum, block_size) {
    blocks <- lapply(split(seq_along(stratum), stratum), function(ix) {
        ids <- (seq_along(ix) - 1L) %/% block_size + 1L
        if (max(ids) > 1L && length(ix) %% block_size != 0L) ids[ids == max(ids)] <- max(ids) - 1L
        unname(split(ix, ids))
    })
    list(delete = do.call(c, blocks), strata = rep(seq_along(blocks), lengths(blocks)))
}

# Exact unadjusted Poisson leave-out coefficients are log ratios of arm means.
jackknife_p <- function(y, w, layout) {
    counts <- cbind(w * y, (1 - w) * y, w, 1 - w)
    theta <- function(totals) log(totals[1L] / totals[3L]) - log(totals[2L] / totals[4L])
    totals <- colSums(counts)
    full <- theta(totals)
    leave <- vapply(layout$delete, function(ix) theta(totals - colSums(counts[ix, , drop = FALSE])), numeric(1L))
    effective <- EDI:::edi_jackknife_effective_units(length(leave), layout$strata)
    if (effective < EDI:::EDI_JACKKNIFE_MIN_DELETION_UNITS || !is.finite(full) ||
        any(!is.finite(leave))) return(NA_real_)
    moments <- EDI:::edi_jackknife_bias_variance(leave, full, layout$strata)
    estimate <- full - moments$bias
    se <- sqrt(moments$variance)
    if (!is.finite(se) || se <= 0 || abs(moments$bias) > 2 * se) return(NA_real_)
    2 * pt(-abs(estimate / se), df = effective - 1L)
}

for (i in seq_len(nrow(grid))) {
    n <- grid$n[i]
    allocation <- grid$prob_T[i]
    label <- paste0("DesignSeqOneByOneSPBR@prob_T=", allocation)
    block_size <- cal_study_design_extras("DesignSeqOneByOneSPBR", allocation, n)$block_size
    if (is.null(block_size)) block_size <- eval(formals(DesignSeqOneByOneSPBR$public_methods$initialize)$block_size)
    methods <- c("auto", "permuted_block", "observation_within_block")
    ps <- matrix(NA_real_, reps, length(methods))
    auto_block <- logical(reps)
    for (j in seq_len(reps)) {
        set.seed(cal_study_seed("count", n, rep_offset + j))
        x <- cal_study_gen_X(n)
        po <- cal_study_potential_outcomes("count", x, 0)
        stratum <- as.integer(interaction(x$x4, x$x5, drop = TRUE))
        block_units <- permuted_units(stratum, block_size)
        subject_units <- list(delete = as.list(seq_len(n)), strata = stratum)
        auto_block[j] <- min(tabulate(block_units$strata)) >= threshold
        # On two actual EDI assignments per cell, check all three p-values
        # through the public API before using the independent SPBR draws.
        verify <- !confirm && j <= 2L
        w <- if (verify) {
            des <- cal_study_run_design(label, "count", x, po)
            des$get_w()
        } else {
            draw_spbr(stratum, block_size, allocation)
        }
        ps[j, 2L] <- jackknife_p(po$y0$ys, w, block_units)
        ps[j, 3L] <- jackknife_p(po$y0$ys, w, subject_units)
        ps[j, 1L] <- ps[j, if (auto_block[j]) 2L else 3L]
        if (verify) {
            inf <- InferenceCountPoisson$new(des, model_formula = ~1)
            inf$num_cores <- 1L
            reference <- vapply(methods, function(unit) as.numeric(suppressWarnings(
                inf$compute_pval(procedure = edi_wald(se = edi_jackknife(unit = unit))))), numeric(1L))
            agreement <- all.equal(ps[j, ], unname(reference), tolerance = 1e-6)
            if (!isTRUE(agreement)) {
                stop(sprintf("n=%d, allocation=%.1f, replicate=%d: %s", n, allocation, j, agreement))
            }
        }
    }
    for (k in seq_along(methods)) {
        finite <- sum(is.finite(ps[, k]))
        rejected <- sum(ps[, k] < 0.05, na.rm = TRUE)
        ci <- binom.test(rejected, finite)$conf.int
        cat(sprintf("%3d %.1f %-24s %3d/%3d %.3f [%.3f, %.3f] auto-block %d\n",
            n, allocation, methods[k], rejected, finite, rejected / finite, ci[1], ci[2], sum(auto_block)))
    }
}
