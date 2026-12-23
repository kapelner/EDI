#!/usr/bin/env Rscript
# TODO-244. Run with an existing EDI build. Arguments are response type
# ("count" or "ordinal") and optional replicates per cell (default 400).
if (!"package:EDI" %in% search()) library(EDI)
args <- commandArgs(trailingOnly = TRUE)
response <- match.arg(args[1L], c("count", "ordinal"))
reps <- if (length(args) > 1L) as.integer(args[2L]) else 400L
stopifnot(is.finite(reps), reps > 0L)
set_num_cores(1L)
klass <- if (response == "count") InferenceCountKKGLMM else InferenceOrdinalKKGLMM
crit <- qnorm(0.975)

native_deletions <- function(ctx, p) {
    if (is.null(ctx$X) || is.null(ctx$start)) return(NULL)
    fit_delete <- function(unit) {
        keep <- ctx$group_id != unit
        x <- ctx$X[keep, , drop = FALSE]
        y <- ctx$y[keep]
        group <- ctx$group_id[keep]
        fisher <- p$get_fit_warm_start_fisher(length(ctx$start))
        if (response == "count") {
            fit <- EDI:::fast_poisson_glmm_cpp(x, y, group, ctx$j_treat - 1L, estimate_only = TRUE,
                warm_start_params = ctx$start, warm_start_fisher_info = fisher,
                smart_cold_start = p$smart_cold_start_default, optimization_alg = p$optimization_alg)
            beta <- fit$b[ctx$j_treat]
        } else {
            if (length(unique(y)) != ctx$K) return(NA_real_)
            fit <- EDI:::fast_ordinal_glmm_cpp(x, y, group, ctx$K, 0L, estimate_only = TRUE,
                warm_start_params = ctx$start, warm_start_fisher_info = fisher,
                smart_cold_start = p$smart_cold_start_default, optimization_alg = p$optimization_alg)
            if (!isFALSE(fit$hit_iteration_cap) || !is.finite(fit$gradient_norm) ||
                !is.finite(fit$log_sigma) || fit$log_sigma >= 8 - 1e-4) return(NA_real_)
            beta <- fit$b[1L]
        }
        if (!isTRUE(fit$converged) || !is.finite(beta) || abs(beta) > p$max_abs_reasonable_coef) return(NA_real_)
        beta
    }
    vapply(sort(unique(ctx$group_id)), fit_delete, numeric(1L))
}

one_trial <- function(n, design, seed, verify) {
    set.seed(seed)
    # Two prognostic covariates and a Gaussian intercept shared by a matched
    # pair. A reservoir subject gets its own intercept.
    x <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
    if (design == "all_pairs") {
        des <- DesignFixedBinaryMatch$new(n = n, response_type = response, seed = seed, verbose = FALSE)
        des$add_all_subjects_to_experiment(x)
        des$assign_w_to_all_subjects()
    } else {
        des <- DesignSeqOneByOneKK14$new(n = n, response_type = response, seed = seed, verbose = FALSE)
        for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(x[i, , drop = FALSE])
    }
    g <- as.integer(factor(des$get_matching_cluster_ids()))
    eta <- 0.4 * x$x1 - 0.3 * x$x2 + rnorm(max(g), sd = 0.7)[g]
    y <- if (response == "count") {
        rpois(n, exp(0.45 + eta))
    } else {
        as.integer(cut(eta + rlogis(n), c(-Inf, -0.65, 0.70, Inf), labels = FALSE))
    }
    des$add_all_subject_responses(y)
    inf <- klass$new(des, model_formula = ~., verbose = FALSE)
    inf$num_cores <- 1L
    p <- inf$.__enclos_env__$private
    fitted_se <- suppressWarnings(p$get_standard_error())
    cv <- p$cached_values
    estimate <- as.numeric(cv$beta_hat_T)[1L]
    model_se <- if (!is.null(cv$s_beta_hat_T_model)) cv$s_beta_hat_T_model else fitted_se
    cr3_se <- as.numeric(cv$cluster_cr3$se)[1L]

    # Shadow a rule that retains an otherwise finite estimate when only its
    # model variance fails. A fresh estimate-only object avoids the full
    # fit's nonestimability cache when checking this case.
    if (!is.finite(estimate) && identical(cv$nonestimable_reason, "kk_glmm_rcpp_variance_nonestimable")) {
        shadow <- klass$new(des, model_formula = ~., verbose = FALSE)
        shadow$num_cores <- 1L
        p <- shadow$.__enclos_env__$private
        estimate <- as.numeric(suppressWarnings(shadow$compute_estimate(estimate_only = TRUE)))[1L]
    }
    jk <- NULL
    if (is.finite(estimate)) {
        draws <- native_deletions(cv$likelihood_test_context, p)
        if (verify && !is.null(draws)) {
            reference <- suppressWarnings(p$approximate_jackknife_distribution_beta_hat_T_private("matched_set"))
            if (!isTRUE(all.equal(sort(draws), sort(reference), tolerance = 1e-5)) ||
                sum(is.finite(draws)) != sum(is.finite(reference))) {
                stop(sprintf("Native delete-unit parity failed at seed %d", seed))
            }
        }
        if (!is.null(draws)) {
            # Reuse the ordinary jackknife moment and availability checks.
            p$cached_values$jack_distr_cache[[paste0("matched_set::", length(draws))]] <- draws
        }
        jk <- suppressWarnings(p$compute_jackknife_summary(unit = "matched_set"))
    }
    jack_se <- as.numeric(jk$std_error)[1L]
    positive <- function(x) is.finite(x) && x > 0
    larger <- function(a, b) {
        if (!positive(a)) return(b)
        if (!positive(b)) return(a)
        max(a, b)
    }
    current <- c(estimate = estimate, model = model_se, jackknife = jack_se,
        max_model_jackknife = larger(model_se, jack_se), current = fitted_se, cr3 = cr3_se,
        pairs = sum(tabulate(g) == 2L))
    current
}

report <- function(draw, n, design) {
    n_fit <- sum(is.finite(draw[, "estimate"]))
    model <- is.finite(draw[, "model"])
    jackknife <- is.finite(draw[, "jackknife"])
    cat(sprintf("%s n=%d %s (%d trials, mean pairs %.2f) fitted=%d model_missing_jackknife_finite=%d jackknife_missing_model_finite=%d\n",
        response, n, design, nrow(draw), mean(draw[, "pairs"]), n_fit,
        sum(!model & jackknife), sum(model & !jackknife)))
    for (name in c("model", "jackknife", "max_model_jackknife", "current", "cr3")) {
        if (name == "cr3" && response == "ordinal") next
        se <- draw[, name]
        available <- is.finite(se) & se > 0 & is.finite(draw[, "estimate"])
        n_available <- sum(available)
        rejected <- sum(abs(draw[available, "estimate"]) > crit * se[available])
        interval <- if (n_available > 0L) binom.test(rejected, n_available)$conf.int else c(NA, NA)
        cat(sprintf("  %-21s available %d/%d  reject %d/%d (%.4f [%.4f, %.4f])  cover %d/%d  mean SE %.5f\n",
            name, n_available, nrow(draw), rejected, n_available, rejected / n_available,
            interval[1L], interval[2L], n_available - rejected, n_available, mean(se[available])))
    }
    paired <- which(model & jackknife & is.finite(draw[, "estimate"]))
    model_reject <- abs(draw[paired, "estimate"]) > crit * draw[paired, "model"]
    max_reject <- abs(draw[paired, "estimate"]) > crit * draw[paired, "max_model_jackknife"]
    cat(sprintf("  among %d paired SEs: model rejects %d, max rule rejects %d, jackknife larger %d\n",
        length(paired), sum(model_reject), sum(max_reject),
        sum(draw[paired, "jackknife"] > draw[paired, "model"])))
}

grid <- data.frame(n = c(50L, 50L), design = c("all_pairs", "kk14"))
for (i in seq_len(nrow(grid))) {
    results <- t(vapply(seq_len(reps), function(j) {
        trial <- one_trial(grid$n[i], grid$design[i], i * 10000L + 244000L + j, verify = j <= 3L)
        if (j %% 100L == 0L) cat(response, "cell", i, "completed", j, "trials\n")
        trial
    }, numeric(7L)))
    report(results, grid$n[i], grid$design[i])
}
