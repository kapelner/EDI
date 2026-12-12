options(warn = -1)

# A full benchmark run takes roughly 90 minutes.  Keep the default exhaustive,
# but permit focused regeneration of the procedure/design tables without paying
# for the unrelated model-fit, Wald, and utility sections.  For example:
#   Rscript benchmark/benchmark_model_fits.R --sections=procedures,designs
# or:
#   Rscript benchmark/benchmark_model_fits.R --sections procedures,designs
# `--shard=k/n` runs only the k-th of n contiguous chunks of the models and wald
# rows (the nightly CI times each of those two sections in two shards):
#   Rscript benchmark/benchmark_model_fits.R --sections=wald --shard=2/2
# `--families=survival,count` runs only those response families' rows of the models
# and wald sections (the nightly CI times each family as its own job):
#   Rscript benchmark/benchmark_model_fits.R --sections=models --families=survival
# `--save-results=FILE` also saves the run's raw rows; `--from-results=F1,F2,...`
# times nothing and builds one report from the rows those runs saved (the
# nightly CI's combined report):
#   Rscript benchmark/benchmark_model_fits.R --sections=wald --shard=1/2 --save-results=wald1.rds
#   Rscript benchmark/benchmark_model_fits.R --from-results=models1.rds,models2.rds,wald1.rds,...
source("benchmark/benchmark_sections.R")
BENCHMARK_FROM_RESULTS = parse_benchmark_from_results()
BENCHMARK_SAVE_RESULTS = parse_benchmark_save_results()
BENCHMARK_MERGED = if (!is.null(BENCHMARK_FROM_RESULTS)) merge_benchmark_results(lapply(BENCHMARK_FROM_RESULTS, readRDS)) else NULL
BENCHMARK_TIMING = is.null(BENCHMARK_MERGED)
BENCHMARK_SECTIONS = if (BENCHMARK_TIMING) parse_benchmark_sections() else BENCHMARK_MERGED$sections
run_benchmark_section = function(section) section %in% BENCHMARK_SECTIONS
BENCHMARK_SHARD = if (BENCHMARK_TIMING) parse_benchmark_shard() else c(k = 1L, n = 1L)
BENCHMARK_FAMILIES = if (BENCHMARK_TIMING) parse_benchmark_families() else BENCHMARK_FAMILY_NAMES

.libPaths(c(file.path(Sys.getenv("HOME"), "R", paste0(R.version$platform, "-library"), paste(R.version$major, sub("\\..*$", "", R.version$minor), sep = ".")), .libPaths()))
compiler::enableJIT(0) # Disable JIT to prevent R6 on-the-fly compilation overhead
suppressPackageStartupMessages(library(microbenchmark))
suppressPackageStartupMessages(library(data.table))
suppressPackageStartupMessages(library(survival))
suppressPackageStartupMessages(library(VGAM))
suppressPackageStartupMessages(library(DescTools))
suppressPackageStartupMessages(library(ordinal))
suppressPackageStartupMessages(library(pscl))
suppressPackageStartupMessages(library(betareg))
suppressPackageStartupMessages(library(quantreg))
suppressPackageStartupMessages(library(sandwich))
suppressPackageStartupMessages(library(clinfun))
library(EDI)

# The Utility / Math Kernel Performance section below benchmarks EDI's
# exported fast_*_vec_cpp wrappers (fast_digamma_vec_cpp, fast_trigamma_vec_cpp,
# fast_lgamma_vec_cpp, fast_lbeta_vec_cpp, fast_dnbinom_mu_vec_cpp,
# fast_qnorm_vec_cpp, fast_log_pnorm_vec_cpp, fast_log_dnorm_vec_cpp) directly
# from the installed package -- no separate compile step needed for those 8.
# Six more fast_* kernels (fast_pchisq_upper, fast_erfc, pnorm_fast,
# dnorm_fast, fast_atan, fast_log1pexp) exist in EDI/src's leaf headers but
# aren't promoted to package exports yet; compile bare-metal wrappers for
# those from benchmark/fast_math_utils_bench.cpp (same sourceCpp convention
# as benchmark/fast_trigamma_speed_compare.cpp) so this table stays an
# exhaustive inventory of every fast_* math kernel in the codebase, not just
# the ones already promoted.
if (BENCHMARK_TIMING && run_benchmark_section("utility")) {
    suppressPackageStartupMessages(library(Rcpp))
    Sys.setenv(PKG_CPPFLAGS = "-w")
    Rcpp::sourceCpp("benchmark/fast_math_utils_bench.cpp", cacheDir = "/tmp/fast_math_utils_bench_cache")
}

set.seed(42)

STYLE_BLOCK = c(
  "<style>",
  "    body, .markdown-body, .container {",
  "        max-width: 1200px !important;",
  "        width: 100% !important;",
  "        margin: 0 auto !important;",
  "    }",
  "</style>"
)

# Global Config
N_GLM = 1000
N_SURV = 500
N_WALD = 200
B_TIME = 30
TARGET_BATCH_MS = 200
MIN_RESOLVED_BATCH_MS = 10
MAX_INNER_REPS = 100000L
FAST_PATH_MICROBENCH_REPS = 5000L
FAST_PATH_THRESHOLD_MS = 0.01

# --- Data Generation Helper ---
generate_benchmark_ordinal_outcomes = function(eta) {
    p_le_1 = plogis(-1 - eta)
    p_le_2 = plogis(1 - eta)
    probs = cbind(p_le_1, p_le_2 - p_le_1, 1 - p_le_2)
    apply(probs, 1, function(p) sample(1:3, 1, prob = p))
}

generate_data = function(n = 200, p = 5, family = "logistic") {
    X = matrix(rnorm(n * p), n, p); X[, 1] = 1 
    beta = rnorm(p) * 0.5
    n_treat = floor(n / 2)
    w = sample(c(rep(1, n_treat), rep(0, n - n_treat)))
    eta = X %*% beta + 0.5 * w
    res = list(X = X, w = w)
    
    if (family %in% c("logistic", "log-binomial", "identity-binomial", "glmm_logistic", "robust", "probit")) {
        prob = if (family == "log-binomial") pmin(0.5, exp(eta - 2)) else plogis(eta)
        res$y = rbinom(n, 1, prob)
    } else if (family %in% c("poisson", "glmm_poisson", "zap", "quasipoisson", "hurdle_poisson_glmm", "modified_poisson")) {
        res$y = rpois(n, exp(eta))
    } else if (family %in% c("negbin", "zinb", "truncated_negbin", "hurdle_negbin")) {
        res$y = rnbinom(n, size = 2, mu = exp(eta))
    } else if (family %in% c("beta", "zoib", "fractional")) {
        mu = plogis(eta); phi = 10; res$y = pmax(pmin(rbeta(n, mu * phi, (1 - mu) * phi), 1 - 1e-6), 1e-6)
    } else if (family %in% c("weibull", "cox", "strat_cox", "dep_cens")) {
        res$y = rexp(n, exp(eta)); res$dead = rbinom(n, 1, 0.8)
    } else if (family %in% c("ordinal", "adj_cat", "continuation", "stereotype", "glmm_ordinal")) {
        res$y = generate_benchmark_ordinal_outcomes(eta)
    } else {
        res$y = as.numeric(eta + rnorm(n, 0, 0.5))
    }
    res
}

make_true_stratified_survival_data = function(d) {
    n = nrow(d$X)
    # Force low-cardinality covariates so the stratified Cox row benchmarks a
    # genuinely stratified fit rather than the unstratified fallback.
    strata_grid = as.matrix(expand.grid(x1 = 0:1, x2 = 0:2))
    idx = sample(rep(seq_len(nrow(strata_grid)), length.out = n))
    d$X[, 2] = strata_grid[idx, 1]
    d$X[, 3] = strata_grid[idx, 2]
    beta_cov = c(0.45, -0.35, 0.20, -0.15)
    eta = 0.5 * d$w + drop(d$X[, 2:5, drop = FALSE] %*% beta_cov)
    d$y = rexp(n, exp(eta))
    d$dead = rbinom(n, 1, 0.8)
    d
}

# --- Data Generators for KK/custom estimators with no canonical R equivalent ---
# These build the exact input shapes the underlying fast_*_cpp kernel expects,
# bypassing generate_data()/the Design object since there is no canonical R
# fit to compare against and thus no need for the standard df/X_can machinery.

generate_kk_incid_combined_data = function(n_disc = 150, n_conc = 150, n_res = 400, p = 4) {
    beta_x = rnorm(p) * 0.3

    # Discordant matched pairs -> conditional-logistic contribution
    X_diff_disc = matrix(rnorm(n_disc * p), n_disc, p)
    eta_disc = 0.2 + X_diff_disc %*% beta_x
    y_disc = rbinom(n_disc, 1, plogis(eta_disc))
    X_disc = cbind(treatment = 1, X_diff_disc)

    # Concordant matched pairs (2 rows/pair, shared group id) -> GLMM contribution
    X_cov_conc = matrix(rnorm(n_conc * p), n_conc, p)
    beta0 = -0.2
    y_conc_pair = rbinom(n_conc, 1, plogis(beta0 + X_cov_conc %*% beta_x))
    X_conc_pairs = rbind(
        cbind(`(Intercept)` = 1, treatment = 1, X_cov_conc),
        cbind(`(Intercept)` = 1, treatment = 0, X_cov_conc)
    )
    y_conc_pairs = c(y_conc_pair, y_conc_pair)
    group_conc_pairs = rep(seq_len(n_conc), 2)

    # Reservoir (unmatched) subjects -> GLMM contribution, singleton groups
    X_cov_res = matrix(rnorm(n_res * p), n_res, p)
    w_res = rbinom(n_res, 1, 0.5)
    y_res = rbinom(n_res, 1, plogis(beta0 + 0.4 * w_res + X_cov_res %*% beta_x))
    X_res = cbind(`(Intercept)` = 1, treatment = w_res, X_cov_res)
    group_res = n_conc + seq_len(n_res)

    list(
        X_disc = as.matrix(X_disc), y_disc = as.numeric(y_disc),
        X_conc = as.matrix(rbind(X_conc_pairs, X_res)),
        y_conc = as.numeric(c(y_conc_pairs, y_res)),
        group_conc = as.integer(c(group_conc_pairs, group_res))
    )
}

generate_kk_count_combined_data = function(n_pairs = 300, n_res = 400, p = 4) {
    beta_x = rnorm(p) * 0.2
    X_diff_v = matrix(rnorm(n_pairs * p), n_pairs, p)
    yC = rpois(n_pairs, exp(0.5 + X_diff_v %*% (beta_x / 2)))
    yT = rpois(n_pairs, exp(0.5 + 0.3 + X_diff_v %*% (beta_x / 2)))
    n_k = yT + yC
    zero_pairs = n_k == 0
    if (any(zero_pairs)) { yT[zero_pairs] = 1L; n_k[zero_pairs] = 1L }

    X_r = matrix(rnorm(n_res * p), n_res, p)
    w_r = rbinom(n_res, 1, 0.5)
    y_r = rpois(n_res, exp(0.5 + 0.3 * w_r + X_r %*% beta_x))

    list(
        yT_v = as.numeric(yT), n_k_v = as.numeric(n_k), X_diff_v = as.matrix(X_diff_v),
        y_r = as.numeric(y_r), w_r = as.numeric(w_r), X_r = as.matrix(X_r)
    )
}

generate_kk_weibull_frailty_data = function(n_pairs = 250, p = 4) {
    beta_x = rnorm(p) * 0.3
    frailty_sd = 0.5
    X_cov = matrix(rnorm(n_pairs * p), n_pairs, p)
    b_pair = rnorm(n_pairs, 0, frailty_sd)
    yC = rweibull(n_pairs, shape = 1.5, scale = exp(b_pair + X_cov %*% beta_x))
    yT = rweibull(n_pairs, shape = 1.5, scale = exp(b_pair + 0.4 + X_cov %*% beta_x))

    # Column order [treatment, (Intercept), covariates] mirrors the R6 class's own
    # .weibull_frailty_design_matrix() convention: fast_weibull_frailty_cpp()'s
    # ssq_b_T is the variance of the FIRST column's coefficient, and the Weibull AFT
    # location needs an explicit intercept. (Before 2026-10-07 the intercept was
    # omitted here, so the row timed an intercept-free model the R6 class never fits.)
    list(
        X = as.matrix(rbind(cbind(treatment = 1, `(Intercept)` = 1, X_cov), cbind(treatment = 0, `(Intercept)` = 1, X_cov))),
        y = as.numeric(c(yT, yC)),
        dead = as.integer(rbinom(2 * n_pairs, 1, 0.85)),
        group_id = as.integer(rep(seq_len(n_pairs), 2))
    )
}

generate_zoib_data = function(n = 1000, p = 4) {
    X_cov = matrix(rnorm(n * p), n, p)
    beta_x = rnorm(p) * 0.3
    w = rbinom(n, 1, 0.5)
    mu = plogis(-0.1 + 0.3 * w + X_cov %*% beta_x)
    phi = 8
    y = rbeta(n, mu * phi, (1 - mu) * phi)
    p0 = plogis(-1.5 + 0.2 * w)
    p1 = plogis(-2 + 0.1 * w)
    u = runif(n)
    y[u < p0] = 0
    y[u >= p0 & u < p0 + p1] = 1

    list(
        X = as.matrix(cbind(`(Intercept)` = 1, treatment = w, X_cov)),
        X_zero_one = as.matrix(cbind(`(Intercept)` = 1, treatment = w)),
        y = as.numeric(y)
    )
}

# --- Data generators for the "(pairs)" KK-GLMM-family rows below ---
# Pure matched-pairs designs (n_pairs pairs, 2 rows/pair, shared group_id) for
# the random-intercept GLMM estimators that have no canonical R equivalent
# either (no R package offers ML, not REML/variational, GLMM fitting with
# adaptive quadrature for these families). Simpler than
# generate_kk_incid_combined_data()/generate_kk_weibull_frailty_data() above
# since there's no discordant/concordant/reservoir split to replicate here --
# just a single matched-pairs random intercept b_pair ~ N(0, sigma_b^2).
generate_kk_gaussian_pairs_data = function(n_pairs = 200, p = 4) {
    beta_x = rnorm(p) * 0.3
    b_pair = rnorm(n_pairs, 0, 0.6)
    X_cov = matrix(rnorm(2 * n_pairs * p), 2 * n_pairs, p)
    w = rep(c(1, 0), n_pairs)
    group_id = rep(seq_len(n_pairs), each = 2)
    eta = 0.3 + 0.5 * w + X_cov %*% beta_x + b_pair[group_id]
    y = as.numeric(eta + rnorm(2 * n_pairs, 0, 0.5))
    list(
        X = as.matrix(cbind(`(Intercept)` = 1, w = w, X_cov)),
        y = y,
        group_id = as.integer(group_id)
    )
}

generate_kk_poisson_pairs_data = function(n_pairs = 200, p = 4) {
    beta_x = rnorm(p) * 0.2
    b_pair = rnorm(n_pairs, 0, 0.4)
    X_cov = matrix(rnorm(2 * n_pairs * p), 2 * n_pairs, p)
    w = rep(c(1, 0), n_pairs)
    group_id = rep(seq_len(n_pairs), each = 2)
    eta = 0.3 + 0.4 * w + X_cov %*% beta_x + b_pair[group_id]
    y = rpois(2 * n_pairs, exp(eta))
    list(
        X = as.matrix(cbind(`(Intercept)` = 1, w = w, X_cov)),
        y = as.numeric(y),
        group_id = as.integer(group_id)
    )
}

generate_kk_hurdle_poisson_pairs_data = function(n_pairs = 200, p = 4) {
    beta_x = rnorm(p) * 0.2
    b_pair = rnorm(n_pairs, 0, 0.4)
    X_cov = matrix(rnorm(2 * n_pairs * p), 2 * n_pairs, p)
    w = rep(c(1, 0), n_pairs)
    group_id = rep(seq_len(n_pairs), each = 2)
    eta = 0.5 + 0.4 * w + X_cov %*% beta_x + b_pair[group_id]
    y = rpois(2 * n_pairs, exp(eta))
    # Force genuine hurdle structure: mix in extra structural zeros on top of
    # the Poisson's own sampling zeros.
    p0 = plogis(-0.5 - 0.3 * w)
    zero_mask = runif(2 * n_pairs) < p0
    y[zero_mask] = 0L
    list(
        X = as.matrix(cbind(`(Intercept)` = 1, w = w, X_cov)),
        y = as.numeric(y),
        group_id = as.integer(group_id)
    )
}

generate_kk_ordinal_pairs_data = function(n_pairs = 200, p = 4) {
    beta_x = rnorm(p) * 0.3
    b_pair = rnorm(n_pairs, 0, 0.5)
    X_cov = matrix(rnorm(2 * n_pairs * p), 2 * n_pairs, p)
    w = rep(c(1, 0), n_pairs)
    group_id = rep(seq_len(n_pairs), each = 2)
    eta = 0.4 * w + X_cov %*% beta_x + b_pair[group_id]
    y = generate_benchmark_ordinal_outcomes(eta)
    # X has NO intercept column; treatment is the first column (fast_ordinal_clmm_cpp/
    # fast_ordinal_glmm_cpp both expect j_T = 0L, matching the KK ordinal R6 classes'
    # own convention -- see inference_ordinal_KK_clmm_abstract.R / inference_ordinal_KK_combined.R).
    list(
        X = as.matrix(cbind(w = w, X_cov)),
        y = as.integer(y),
        group_id = as.integer(group_id),
        K = 3L
    )
}

generate_kk_logistic_pairs_data = function(n_pairs = 200, p = 4) {
    beta_x = rnorm(p) * 0.3
    b_pair = rnorm(n_pairs, 0, 0.6)
    X_cov = matrix(rnorm(2 * n_pairs * p), 2 * n_pairs, p)
    w = rep(c(1, 0), n_pairs)
    group_id = rep(seq_len(n_pairs), each = 2)
    eta = 0.2 + 0.5 * w + X_cov %*% beta_x + b_pair[group_id]
    y = rbinom(2 * n_pairs, 1, plogis(eta))
    list(
        X = as.matrix(cbind(`(Intercept)` = 1, w = w, X_cov)),
        y = as.numeric(y),
        group_id = as.integer(group_id)
    )
}

# Interval-censored Weibull AFT data: every subject is observed only on a quarter-unit
# inspection grid, so the response is the interval (y_L, y_R], with y_R = Inf for
# subjects still event-free at the last inspection (right-censored at y_L). X carries
# the intercept the Weibull AFT location needs -- the same [1, treatment, covariates]
# layout InferenceSurvivalWeibullRegr builds internally.
generate_interval_censored_weibull_data = function(n = 500, p = 4, grid = 0.25, last_inspection = 3) {
    beta_x = rnorm(p) * 0.3
    X_cov = matrix(rnorm(n * p), n, p)
    n_treat = floor(n / 2)
    w = sample(c(rep(1, n_treat), rep(0, n - n_treat)))
    t_true = rweibull(n, shape = 1.5, scale = exp(0.3 + 0.5 * w + X_cov %*% beta_x))
    y_L = floor(t_true / grid) * grid
    y_R = y_L + grid
    right_censored = y_R > last_inspection
    y_R[right_censored] = Inf
    y_L[right_censored] = last_inspection
    list(
        X = as.matrix(cbind(`(Intercept)` = 1, treatment = w, X_cov)),
        y_L = as.numeric(y_L), y_R = as.numeric(y_R),
        w = as.integer(w)
    )
}

# --- Canonical-side environments for the custom-data_fn rows ---
# Each returns the objects a spec's canonical `expr` is evaluated against (a formula-ready
# data frame `df`), built from the SAME simulated dataset the EDI kernel sees. Formula
# interfaces add their own intercept, so the intercept column is dropped; covariates are
# named x1..xp; the matched-pair id is exposed as `g` for the (1 | g) random intercept.
pairs_canonical_env = function(d) {
    # Covariate columns are unnamed in the generators above, so select by a logical mask
    # rather than by name.
    keep = !(colnames(d$X) %in% c("(Intercept)", "w", "treatment"))
    X_cov = d$X[, keep, drop = FALSE]
    colnames(X_cov) = paste0("x", seq_len(ncol(X_cov)))
    w_col = if ("w" %in% colnames(d$X)) d$X[, "w"] else d$X[, "treatment"]
    df = data.frame(y = d$y, w = as.numeric(w_col), g = factor(d$group_id))
    df = cbind(df, X_cov)
    if (!is.null(d$K)) df$y_ord = factor(df$y, levels = seq_len(d$K), ordered = TRUE)
    list(df = df)
}
frailty_canonical_env = function(d) {
    e = pairs_canonical_env(d)
    e$df$time = as.numeric(d$y)
    e$df$status = as.integer(d$dead)
    e$df$g = as.integer(d$group_id)
    e
}
zoib_canonical_env = function(d) {
    X_cov = d$X[, -(1:2), drop = FALSE]
    colnames(X_cov) = paste0("x", seq_len(ncol(X_cov)))
    list(df = cbind(data.frame(y = d$y, treatment = as.numeric(d$X[, "treatment"])), X_cov))
}
interval_censored_canonical_env = function(d) {
    X_cov = d$X[, -(1:2), drop = FALSE]
    colnames(X_cov) = paste0("x", seq_len(ncol(X_cov)))
    # survreg(type = "interval2") codes right-censoring as R = NA; icenReg::ic_par as R = Inf.
    df = data.frame(L = d$y_L, R = d$y_R, R_na = ifelse(is.infinite(d$y_R), NA_real_, d$y_R), treatment = as.numeric(d$w))
    list(df = cbind(df, X_cov))
}

collect_timing_ms = function(expr, times = B_TIME, env = parent.frame(), target_batch_ms = TARGET_BATCH_MS, max_inner_reps = MAX_INNER_REPS, fast_path_microbenchmark_reps = FAST_PATH_MICROBENCH_REPS) {
    gctorture(FALSE)
    gc(verbose = FALSE)
    

    micro_time_ms = function() {
        gctorture(FALSE)
        gc(verbose = FALSE)
        bm_res = tryCatch({
            bench::mark(
                total = {
                    eval(expr, envir = env)
                },
                iterations = fast_path_microbenchmark_reps,
                check = FALSE,
                filter_gc = TRUE,
                memory = FALSE
            )
        }, error = function(e) {
            # Not silent: a missing `bench` package once left fast rows NA on CI with no message.
            cat("  bench::mark Error:", conditionMessage(e), "\n")
            NULL
        })
        if (is.null(bm_res)) {
            return(list(median_ms = NA_real_, samples_ms = numeric(0), method = "bench::mark"))
        }
        t_total = as.numeric(bm_res$time[[1]]) * 1000
        median_total = as.numeric(bm_res$median[1]) * 1000
        
        list(
            median_ms = median_total,
            samples_ms = t_total,
            method = "bench::mark"
        )
    }
    inner_reps = 1L
    batch_ms = 0
    while (inner_reps < max_inner_reps) {
        batch_ms = system.time(for (j in seq_len(inner_reps)) {
            eval(expr, envir = env)
        })[["elapsed"]] * 1000
        if (is.finite(batch_ms) && batch_ms >= min(target_batch_ms, MIN_RESOLVED_BATCH_MS)) break
        inner_reps = min(max_inner_reps, inner_reps * 2L)
    }
    if (!is.finite(batch_ms) || batch_ms < MIN_RESOLVED_BATCH_MS) {
        return(micro_time_ms())
    }
    if (is.finite(batch_ms) && batch_ms > 0) {
        inner_reps = min(max_inner_reps, max(1L, ceiling(inner_reps * target_batch_ms / batch_ms)))
    }
    vals_ms = numeric(times)
    for (i in seq_len(times)) {
        gctorture(FALSE)
        gc(verbose = FALSE)
        t_total = system.time(for (j in seq_len(inner_reps)) {
            eval(expr, envir = env)
        })[["elapsed"]] * 1000
        
        vals_ms[i] = t_total / inner_reps
    }
    vals_ms = vals_ms[is.finite(vals_ms) & vals_ms > 0]
    median_ms = if (length(vals_ms) == 0L) NA_real_ else median(vals_ms)
    if (!is.finite(median_ms) || median_ms < FAST_PATH_THRESHOLD_MS) {
        return(micro_time_ms())
    }
    list(
        median_ms = median_ms,
        samples_ms = vals_ms,
        method = "system.time"
    )
}

# Time an R6 procedure without charging its construction to the procedure
# column.  Each timed call receives a newly constructed object: reusing one
# would turn the second and later calls into cache hits for several resampling
# inference classes.  Construction deliberately happens immediately before
# (and outside) each timed batch, so no public cache-reset API is needed just
# for the benchmark harness.
collect_prepared_timing_ms = function(setup_expr, procedure_expr, times = B_TIME,
                                      env = parent.frame(), target_batch_ms = TARGET_BATCH_MS,
                                      max_inner_reps = MAX_INNER_REPS,
                                      fast_path_microbenchmark_reps = FAST_PATH_MICROBENCH_REPS) {
    setup_one = function() eval(setup_expr, envir = env)
    run_one = function(object) {
        assign("inference", object, envir = env)
        eval(procedure_expr, envir = env)
    }
    prepare = function(n) lapply(seq_len(n), function(i) setup_one())

    gctorture(FALSE)
    gc(verbose = FALSE)
    inner_reps = 1L
    batch_ms = 0
    while (inner_reps < max_inner_reps) {
        objects = prepare(inner_reps)
        batch_ms = system.time(for (object in objects) run_one(object))[["elapsed"]] * 1000
        if (is.finite(batch_ms) && batch_ms >= min(target_batch_ms, MIN_RESOLVED_BATCH_MS)) break
        inner_reps = min(max_inner_reps, inner_reps * 2L)
    }
    if (!is.finite(batch_ms) || batch_ms < MIN_RESOLVED_BATCH_MS) {
        # bench::mark must also receive a fresh object per iteration, otherwise
        # it would time cached R6 results.  Prebuild the objects before calling
        # bench and consume exactly one in each measured iteration.
        prepared = prepare(fast_path_microbenchmark_reps)
        runner = local({
            index = 0L
            function() {
                index <<- index + 1L
                run_one(prepared[[index]])
            }
        })
        bm_res = tryCatch(bench::mark(
            procedure = runner(), iterations = fast_path_microbenchmark_reps,
            check = FALSE, filter_gc = TRUE, memory = FALSE
        ), error = function(e) NULL)
        if (is.null(bm_res)) {
            return(list(median_ms = NA_real_, samples_ms = numeric(0), method = "bench::mark"))
        }
        return(list(
            median_ms = as.numeric(bm_res$median[1]) * 1000,
            samples_ms = as.numeric(bm_res$time[[1]]) * 1000,
            method = "bench::mark"
        ))
    }
    inner_reps = min(max_inner_reps, max(1L, ceiling(inner_reps * target_batch_ms / batch_ms)))
    vals_ms = numeric(times)
    for (i in seq_len(times)) {
        gctorture(FALSE)
        gc(verbose = FALSE)
        objects = prepare(inner_reps)
        vals_ms[i] = system.time(for (object in objects) run_one(object))[["elapsed"]] * 1000 / inner_reps
    }
    vals_ms = vals_ms[is.finite(vals_ms) & vals_ms > 0]
    list(
        median_ms = if (length(vals_ms) == 0L) NA_real_ else median(vals_ms),
        samples_ms = vals_ms,
        method = "system.time"
    )
}

timing_ttest_pval = function(x, y) {
    # as.numeric: bench::mark samples are bench_time objects, and t.test() errors on them
    # (no unary minus), which the tryCatch below turned into an NA p-value for every
    # fast-path row.
    x = as.numeric(x); y = as.numeric(y)
    x = x[is.finite(x)]
    y = y[is.finite(y)]
    if (length(x) < 2L || length(y) < 2L) return(NA_real_)
    tryCatch(stats::t.test(x, y, var.equal = FALSE)$p.value, error = function(e) NA_real_)
}

# Builds a bare-metal timing environment and expression for EDI.
# All design matrices and fixed inputs are prebuilt here (outside the timed region).
# The returned expr calls the public (or internal) C++ function directly.
make_edi_bm = function(cls_name, d) {
    X_cov = d$X[, -1, drop = FALSE]
    colnames(X_cov) = paste0("x", seq_len(ncol(X_cov)))
    # GLM design (intercept + treatment + covariates)
    X_bm  = cbind(`(Intercept)` = 1, treatment = d$w, X_cov)
    # No-intercept design for ordinal and survival models
    X_ord = cbind(treatment = d$w, X_cov)
    y_bm  = as.numeric(d$y)
    w_bm  = as.integer(d$w)
    dead_bm = if (!is.null(d$dead)) as.integer(d$dead) else NULL

    e = new.env(parent = globalenv())
    e$d      = d
    e$X_bm   = X_bm
    e$X_ord  = X_ord
    e$y_bm   = y_bm
    e$w_bm   = w_bm
    e$dead_bm = dead_bm

    expr = switch(cls_name,

        # --- GLM classes (intercept design) ---
        InferenceIncidLogRegr           = ,
        InferencePropFractionalLogit    = quote(fast_logistic_regression_cpp(X_bm, y_bm, estimate_only = TRUE)),

        InferenceContinOLS              = ,
        InferenceIncidRiskDiff          = quote(fast_ols_cpp(X_bm, y_bm)),

        InferenceCountPoisson           = ,
        InferenceCountQuasiPoisson      = ,
        InferenceCountRobustPoisson     = ,
        InferenceIncidModifiedPoisson   = quote(fast_poisson_regression_cpp(X_bm, y_bm, estimate_only = TRUE, optimization_alg = "irls")),

        InferenceCountNegBin            = quote(fast_neg_bin_cpp(X_bm, as.integer(y_bm), estimate_only = TRUE)),
        InferencePropBetaRegr           = quote(fast_beta_regression_cpp(X_bm, y_bm, estimate_only = TRUE)),
        InferenceContinRobustRegr       = quote(fast_robust_regression_cpp(X_bm, y_bm, estimate_only = TRUE)),
        InferenceIncidLogBinomial       = quote(fast_log_binomial_regression_cpp(X_bm, y_bm)),
        InferenceIncidProbitRegr        = quote(fast_probit_regression_cpp(X_bm, y_bm, estimate_only = TRUE)),
        InferenceIncidBinomialIdentityRiskDiff = quote(fast_identity_binomial_regression_cpp(X_bm, y_bm)),

        InferenceCountHurdlePoisson     = quote(fast_zero_augmented_poisson_cpp(X_bm, y_bm, X_bm, is_hurdle = TRUE,  estimate_only = TRUE)),
        InferenceCountZeroInflatedPoisson = quote(fast_zero_augmented_poisson_cpp(X_bm, y_bm, X_bm, is_hurdle = FALSE, estimate_only = TRUE)),
        InferenceCountZeroInflatedNegBin  = quote(fast_zinb_cpp(X_bm, X_bm, y_bm, estimate_only = TRUE)),
        InferenceCountHurdleNegBin      = quote(EDI:::fast_hurdle_negbin_cpp(X_bm, as.integer(y_bm), X_bm, estimate_only = TRUE)),

        InferenceContinQuantileRegr = quote(quantreg::rq.fit(x = X_bm, y = y_bm, method = "br")),

        # --- Ordinal classes (no-intercept design) ---
        InferenceOrdinalPropOddsRegr    = quote(fast_ordinal_regression_cpp(X_ord, y_bm, estimate_only = TRUE)),
        InferenceOrdinalAdjCatLogitRegr = quote(fast_adjacent_category_logit_cpp(X_ord, y_bm)),
        InferenceOrdinalContRatioRegr   = quote(fast_continuation_ratio_regression_cpp(X_ord, y_bm)),
        InferenceOrdinalOrderedProbitRegr = quote(fast_ordinal_probit_regression_cpp(X_ord, y_bm, estimate_only = TRUE)),
        InferenceOrdinalCloglogRegr     = quote(fast_ordinal_cloglog_regression_cpp(X_ord, y_bm, estimate_only = TRUE)),
        InferenceOrdinalCauchitRegr     = quote(fast_ordinal_cauchit_regression_cpp(X_ord, y_bm, estimate_only = TRUE)),

        # --- Survival classes (no-intercept design) ---
        InferenceSurvivalCoxPHRegr = quote(fast_coxph_regression_cpp(X_ord, y_bm, dead_bm, estimate_only = TRUE)),
        InferenceSurvivalStratCoxPHRegr = quote({
            strat_inputs = build_strat_cox_canonical_inputs(d)
            if (!is.null(strat_inputs$strata)) {
                cache = build_stratified_cox_data_cache_cpp(strat_inputs$X, strat_inputs$y, strat_inputs$dead, strat_inputs$strata)
            } else {
                cache = build_cox_data_cache_cpp(strat_inputs$X, strat_inputs$y, strat_inputs$dead)
            }
            fast_coxph_regression_prebuilt_cpp(cache, estimate_only = TRUE)
        }),
        # Weibull AFT needs the intercept column (X_bm, not the Cox-style X_ord): with
        # [1, treatment, covariates] the kernel reproduces survreg()'s coefficients and
        # log-likelihood exactly, which is also the layout the R6 class builds. (Fixed
        # 2026-10-07; the no-intercept version timed a different model.)
        InferenceSurvivalWeibullRegr    = quote(fast_weibull_regression_general_cpp(
            X_bm, ifelse(dead_bm != 0, y_bm, NA_real_),
            ifelse(dead_bm == 0, y_bm, NA_real_), ifelse(dead_bm == 0, Inf, NA_real_),
            estimate_only = TRUE)),
        InferenceSurvivalLogRank        = quote(EDI:::fast_logrank_stats_cpp(w_bm, y_bm, dead_bm)),
        InferenceSurvivalKMDiff         = quote(EDI:::get_survival_stat_diff(y_bm, dead_bm, w_bm, "median")),
        InferenceSurvivalRestrictedMeanDiff = quote(EDI:::get_survival_stat_diff(y_bm, dead_bm, w_bm, "restricted_mean")),

        InferenceAllSimpleWilcox = quote(EDI:::wilcox_hl_point_estimate_cpp(w_bm, y_bm)),

        # Lin regression: pre-build centered interaction design; call lm.fit directly


        # --- GComp classes: fast_logistic_regression_cpp + C++ marginalisation ---
        InferencePropGCompMeanDiff = quote({
            b = fast_logistic_regression_cpp(X_bm, y_bm, estimate_only = TRUE)$b
            EDI:::gcomp_fractional_logit_point_estimate_cpp(X_bm, b, 2L)$md
        }),
        InferenceIncidGCompRiskDiff = quote({
            b = fast_logistic_regression_cpp(X_bm, y_bm, estimate_only = TRUE)$b
            EDI:::gcomp_logistic_point_estimate_cpp(X_bm, b, 2L)$md
        }),
        InferenceIncidGCompRiskRatio = quote({
            b = fast_logistic_regression_cpp(X_bm, y_bm, estimate_only = TRUE)$b
            res = EDI:::gcomp_logistic_point_estimate_cpp(X_bm, b, 2L)
            res$mean1 / res$mean0
        }),
        InferenceOrdinalGCompMeanDiff = quote({
            fit = fast_ordinal_regression_cpp(X_ord, y_bm, estimate_only = TRUE)
            gcomp_ordinal_proportional_odds_post_fit_cpp(
                X_fit     = X_ord,
                coef_hat  = as.numeric(fit$b),
                alpha_hat = as.numeric(fit$alpha),
                j_treat   = 1L
            )$md
        }),

        NULL  # unknown class
    )

    if (is.null(expr)) return(NULL)
    setup = NULL
    if (is.list(expr) && !is.call(expr)) {
        setup = expr$setup
        expr = expr$expr
    }
    list(env = e, expr = expr, setup = setup)
}

# Bare-metal EDI timing setup for estimators that have no canonical R
# equivalent at all (custom KK combined matched+reservoir joint likelihoods,
# Weibull frailty, zero-one-inflated beta). `d` here is produced by one of
# the generate_kk_*/generate_zoib_data() generators above, not generate_data().
make_edi_bm_no_canonical = function(cls_name, d) {
    e = new.env(parent = globalenv())
    for (nm in names(d)) assign(nm, d[[nm]], envir = e)

    expr = switch(cls_name,
        InferenceIncidKKCondLogitGLMMOneLik = quote(EDI:::fast_clogit_plus_glmm_cpp(
            X_disc = X_disc, y_disc = y_disc, X_conc = X_conc, y_conc = y_conc, group_conc = group_conc,
            has_discordant = TRUE, has_concordant = TRUE, estimate_only = TRUE
        )),
        InferenceCountKKCondPoissonOneLik = quote(fast_cpoisson_combined_with_var_cpp(
            yT_v = yT_v, n_k_v = n_k_v, X_diff_v = X_diff_v, y_r = y_r, w_r = w_r, X_r = X_r, estimate_only = TRUE
        )),
        InferenceSurvivalGLMMWeibullFrailtyNormalOneLik = quote(EDI:::fast_weibull_frailty_cpp(
            X = X, y = y, dead = dead, group_id = group_id, estimate_only = TRUE
        )),
        InferencePropZeroOneInflatedBetaRegr = quote(EDI:::fast_zero_one_inflated_beta_cpp(
            X, X_zero_one, y, estimate_only = TRUE
        )),
        "InferenceSurvivalWeibullRegr (interval-censored)" = quote(fast_weibull_regression_general_cpp(
            X, rep(NA_real_, length(y_L)), y_L, y_R, estimate_only = TRUE
        )),
        "fast_logistic_glmm_cpp (pairs, kernel only)" = quote(EDI:::fast_logistic_glmm_cpp(
            X_r = X, y_r = y, group_id_r = group_id, j_T = 1L, estimate_only = TRUE
        )),
        "InferenceContinGLMM (pairs)" = quote(EDI:::fast_gaussian_lmm_cpp(
            X = X, y = y, group_id = group_id, estimate_only = TRUE
        )),
        "InferenceCountGLMM (pairs)" = quote(EDI:::fast_poisson_glmm_cpp(
            X = X, y = y, group_id = group_id, j_T = 1L, estimate_only = TRUE
        )),
        "InferenceCountHurdlePoisson (pairs)" = quote(EDI:::fast_hurdle_poisson_glmm_cpp(
            X = X, y = y, group_id = group_id, j_T = 1L, estimate_only = TRUE
        )),
        "InferenceOrdinalCLMM (pairs)" = quote(EDI:::fast_ordinal_clmm_cpp(
            X = X, y = y, group_id = group_id, K = K, j_T = 0L, estimate_only = TRUE
        )),
        "InferenceOrdinalGLMM (pairs)" = quote(fast_ordinal_glmm_cpp(
            X = X, y = y, group_id = group_id, K = K, j_T = 0L, estimate_only = TRUE
        )),
        NULL
    )
    list(env = e, expr = expr)
}

# Full-inference (point + SE + Wald pval) bare-metal timing setup for the same
# no-canonical-equivalent estimators, mirroring make_edi_wald_bm() below.
make_edi_wald_bm_no_canonical = function(cls_name, d) {
    e = new.env(parent = globalenv())
    for (nm in names(d)) assign(nm, d[[nm]], envir = e)

    expr = switch(cls_name,
        InferenceIncidKKCondLogitGLMMOneLik = quote({
            fit = EDI:::fast_clogit_plus_glmm_cpp(
                X_disc = X_disc, y_disc = y_disc, X_conc = X_conc, y_conc = y_conc, group_conc = group_conc,
                has_discordant = TRUE, has_concordant = TRUE, estimate_only = FALSE
            )
            se = sqrt(fit$ssq_b_j); t_stat = as.numeric(fit$params)[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceCountKKCondPoissonOneLik = quote({
            fit = fast_cpoisson_combined_with_var_cpp(
                yT_v = yT_v, n_k_v = n_k_v, X_diff_v = X_diff_v, y_r = y_r, w_r = w_r, X_r = X_r, estimate_only = FALSE
            )
            se = sqrt(fit$ssq_b_j); t_stat = as.numeric(fit$b)[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceSurvivalGLMMWeibullFrailtyNormalOneLik = quote({
            fit = EDI:::fast_weibull_frailty_cpp(X = X, y = y, dead = dead, group_id = group_id, estimate_only = FALSE)
            se = sqrt(fit$ssq_b_T); t_stat = as.numeric(fit$b)[1] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferencePropZeroOneInflatedBetaRegr = quote({
            fit = EDI:::fast_zero_one_inflated_beta_cpp(X, X_zero_one, y, estimate_only = FALSE)
            se = sqrt(fit$vcov[2, 2]); t_stat = as.numeric(fit$b)[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        "InferenceSurvivalWeibullRegr (interval-censored)" = quote({
            fit = fast_weibull_regression_general_cpp(X, rep(NA_real_, length(y_L)), y_L, y_R, estimate_only = FALSE)
            se = sqrt(fit$vcov[2, 2]); t_stat = as.numeric(fit$params)[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        "fast_logistic_glmm_cpp (pairs, kernel only)" = quote({
            fit = EDI:::fast_logistic_glmm_cpp(X_r = X, y_r = y, group_id_r = group_id, j_T = 1L, estimate_only = FALSE)
            se = sqrt(fit$ssq_b_T); t_stat = as.numeric(fit$b)[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        "InferenceContinGLMM (pairs)" = quote({
            fit = EDI:::fast_gaussian_lmm_cpp(X = X, y = y, group_id = group_id, estimate_only = FALSE)
            se = sqrt(fit$ssq_b_T); t_stat = as.numeric(fit$b)[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        "InferenceCountGLMM (pairs)" = quote({
            fit = EDI:::fast_poisson_glmm_cpp(X = X, y = y, group_id = group_id, j_T = 1L, estimate_only = FALSE)
            se = sqrt(fit$ssq_b_T); t_stat = as.numeric(fit$b)[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        "InferenceCountHurdlePoisson (pairs)" = quote({
            fit = EDI:::fast_hurdle_poisson_glmm_cpp(X = X, y = y, group_id = group_id, j_T = 1L, estimate_only = FALSE)
            se = sqrt(fit$ssq_b_T); t_stat = as.numeric(fit$b)[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        "InferenceOrdinalCLMM (pairs)" = quote({
            fit = EDI:::fast_ordinal_clmm_cpp(X = X, y = y, group_id = group_id, K = K, j_T = 0L, estimate_only = FALSE)
            se = sqrt(fit$ssq_b_T); t_stat = as.numeric(fit$b)[1] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        "InferenceOrdinalGLMM (pairs)" = quote({
            fit = fast_ordinal_glmm_cpp(X = X, y = y, group_id = group_id, K = K, j_T = 0L, estimate_only = FALSE)
            se = sqrt(fit$ssq_b_T); t_stat = as.numeric(fit$b)[1] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        NULL
    )
    list(env = e, expr = expr)
}

build_strat_cox_canonical_inputs = function(d) {
    X_cov = d$X[, -1, drop = FALSE]
    strata_info = EDI:::compute_survival_strata_ids_cpp(as.matrix(X_cov))
    X_linear = matrix(numeric(0), nrow = nrow(X_cov), ncol = 0)
    if (!is.null(X_cov) && ncol(X_cov) > 0) {
        keep_cols = setdiff(seq_len(ncol(X_cov)), as.integer(strata_info$selected_cols))
        if (length(keep_cols) > 0) {
            full_design = cbind(w = d$w, X_cov[, keep_cols, drop = FALSE])
            reduced = EDI:::drop_linearly_dependent_cols(full_design)$M
            if ("w" %in% colnames(reduced)) {
                X_linear = reduced[, colnames(reduced) != "w", drop = FALSE]
            }
        }
    }
    strata_id = as.integer(strata_info$strata_id)
    informative_rows = integer(0)
    for (s in unique(strata_id)) {
        i_s = which(strata_id == s)
        if (length(i_s) < 2L) next
        if (length(unique(d$w[i_s])) < 2L) next
        if (!any(d$dead[i_s] == 1, na.rm = TRUE)) next
        informative_rows = c(informative_rows, i_s)
    }
    informative_rows = sort(unique(informative_rows))
    if (length(informative_rows) >= 4L) {
        x = if (ncol(X_linear) > 0) cbind(w = d$w[informative_rows], X_linear[informative_rows, , drop = FALSE]) else matrix(d$w[informative_rows], ncol = 1L, dimnames = list(NULL, "w"))
        return(list(
            X = as.matrix(x),
            y = as.numeric(d$y[informative_rows]),
            dead = as.numeric(d$dead[informative_rows]),
            strata = as.integer(strata_id[informative_rows])
        ))
    }
    x = if (ncol(X_linear) > 0) cbind(w = d$w, X_linear) else matrix(d$w, ncol = 1L, dimnames = list(NULL, "w"))
    list(
        X = as.matrix(x),
        y = as.numeric(d$y),
        dead = as.numeric(d$dead),
        strata = NULL
    )
}

# --- Mapping Table (Targeted subset requested by user) ---
# library() calls are used to ensure it crashes if pkgs are missing.
bench_specs = list(
    list(cls = "InferenceIncidLogRegr", pkg = "stats", func = "glm.fit", expr = quote(glm.fit(x = X_can, y = df$y, family = binomial()))),
    list(cls = "InferenceContinOLS", pkg = "stats", func = "lm.fit", expr = quote(lm.fit(x = X_can, y = df$y))),
    list(cls = "InferenceCountPoisson", pkg = "stats", func = "glm.fit", expr = quote(glm.fit(x = X_can, y = df$y, family = poisson()))),
    list(cls = "InferenceSurvivalCoxPHRegr", pkg = "survival", func = "coxph.fit(breslow)", expr = quote({
        x_vars = c("treatment", grep("^x", names(df), value=T))
        survival::coxph.fit(x = as.matrix(df[, x_vars, drop=F]), y = survival::Surv(df$y, df$dead), strata=NULL, offset=NULL, init=NULL, control=survival::coxph.control(), weights=NULL, method="breslow", rownames=as.character(1:nrow(df)))
    })),
    list(cls = "InferenceCountNegBin", pkg = "MASS", func = "glm.nb", expr = quote(MASS::glm.nb(y ~ treatment + x1 + x2 + x3 + x4, data = df))),
    list(cls = "InferencePropBetaRegr", pkg = "betareg", func = "betareg.fit", expr = quote(betareg::betareg.fit(x = X_can, y = df$y))),
    list(cls = "InferenceOrdinalPropOddsRegr", pkg = "ordinal", func = "clm", expr = quote(ordinal::clm(factor(y, ordered=T) ~ treatment + x1 + x2 + x3 + x4, data = df))),
    list(cls = "InferenceCountHurdlePoisson", pkg = "pscl", func = "hurdle", expr = quote(pscl::hurdle(y ~ treatment + x1 + x2 + x3 + x4, data = df))),
    list(cls = "InferenceCountZeroInflatedPoisson", pkg = "pscl", func = "zeroinfl", expr = quote(pscl::zeroinfl(y ~ treatment + x1 + x2 + x3 + x4, data = df))),
    list(cls = "InferenceCountZeroInflatedNegBin", pkg = "pscl", func = "zeroinfl(nb)", expr = quote(pscl::zeroinfl(y ~ treatment + x1 + x2 + x3 + x4, data = df, dist="negbin"))),
    list(cls = "InferenceCountHurdleNegBin", pkg = "pscl", func = "hurdle(nb)", expr = quote(pscl::hurdle(y ~ treatment + x1 + x2 + x3 + x4, data = df, dist="negbin"))),
    list(cls = "InferenceCountQuasiPoisson", pkg = "stats", func = "glm.fit(quasi)", expr = quote(glm.fit(x = X_can, y = df$y, family = quasipoisson()))),
    list(cls = "InferenceSurvivalWeibullRegr", pkg = "survival", func = "survreg", expr = quote(survival::survreg(survival::Surv(y, dead) ~ treatment + x1 + x2 + x3 + x4, data = df, dist="weibull"))),
    list(cls = "InferenceContinRobustRegr", pkg = "MASS", func = "rlm(MM)", expr = quote(MASS::rlm(x = X_can, y = df$y, method = "MM"))),
    list(cls = "InferenceContinQuantileRegr", pkg = "quantreg", func = "rq.fit", expr = quote(quantreg::rq.fit(x = X_can, y = df$y))),
    list(cls = "InferencePropFractionalLogit", pkg = "stats", func = "glm.fit(quasi)", expr = quote(glm.fit(x = X_can, y = df$y, family=quasibinomial()))),
    list(cls = "InferenceIncidLogBinomial", pkg = "stats", func = "glm.fit(log)", expr = quote({
        glm.fit(x = X_can, y = df$y, family=binomial(link="log"), start=c(-2, rep(0, ncol(X_can)-1)))
    })),
    list(cls = "InferenceIncidProbitRegr", pkg = "stats", func = "glm.fit(probit)", expr = quote(glm.fit(x = X_can, y = df$y, family=binomial(link="probit")))),
    list(cls = "InferenceIncidBinomialIdentityRiskDiff", pkg = "stats", func = "glm.fit(ident)", expr = quote(glm.fit(x = X_can, y = df$y, family=binomial(link="identity"), start=c(0.5, rep(0, ncol(X_can)-1))))),
    list(cls = "InferenceOrdinalAdjCatLogitRegr", pkg = "VGAM", func = "vglm(acat)", expr = quote(VGAM::vglm(factor(y, ordered=T) ~ treatment + x1 + x2 + x3 + x4, VGAM::acat(), data=df))),
    list(cls = "InferenceOrdinalContRatioRegr", pkg = "VGAM", func = "vglm(cratio)", expr = quote(VGAM::vglm(factor(y, ordered=T) ~ treatment + x1 + x2 + x3 + x4, VGAM::cratio(), data=df))),
    list(cls = "InferenceOrdinalOrderedProbitRegr", pkg = "ordinal", func = "clm(probit)", expr = quote(ordinal::clm(factor(y, ordered=T) ~ treatment + x1 + x2 + x3 + x4, data = df, link = "probit"))),
    list(cls = "InferenceOrdinalCloglogRegr", pkg = "ordinal", func = "clm(cloglog)", expr = quote(ordinal::clm(factor(y, ordered=T) ~ treatment + x1 + x2 + x3 + x4, data = df, link = "cloglog"))),
    list(cls = "InferenceOrdinalCauchitRegr", pkg = "ordinal", func = "clm(cauchit)", expr = quote(ordinal::clm(factor(y, ordered=T) ~ treatment + x1 + x2 + x3 + x4, data = df, link = "cauchit"))),
    list(cls = "InferenceSurvivalLogRank", pkg = "survival", func = "survdiff", expr = quote(survival::survdiff(survival::Surv(y, dead) ~ treatment, data = df))),
    list(cls = "InferenceAllSimpleWilcox", pkg = "stats", func = "HL median pairwise diff", expr = quote({
        y_t = df$y[df$treatment == 1]
        y_c = df$y[df$treatment == 0]
        stats::median(as.numeric(outer(y_t, y_c, "-")))
    }), scale = 0.5),
    list(cls = "InferenceIncidModifiedPoisson", pkg = "stats", func = "glm.fit(modified)", expr = quote(glm.fit(x = X_can, y = df$y, family = poisson()))),
    list(cls = "InferenceSurvivalStratCoxPHRegr", pkg = "survival", func = "coxph.fit(strat)", expr = quote({
        strat_inputs = build_strat_cox_canonical_inputs(d)
        survival::coxph.fit(
            x = strat_inputs$X,
            y = survival::Surv(strat_inputs$y, strat_inputs$dead),
            strata = strat_inputs$strata,
            offset = NULL,
            init = NULL,
            control = survival::coxph.control(),
            weights = NULL,
            method = "breslow",
            rownames = as.character(seq_along(strat_inputs$y))
        )
    })),
    list(cls = "InferenceIncidRiskDiff", pkg = "stats", func = "lm.fit(LPM)", expr = quote({
        fit = lm.fit(x = X_can, y = df$y)
        as.numeric(stats::coef(fit)[2L])
    })),
    list(cls = "InferenceSurvivalKMDiff", pkg = "survival", func = "survfit(median)", expr = quote({
        fit = survival::survfit(survival::Surv(df$y, df$dead) ~ df$treatment)
        q = stats::quantile(fit, 0.5)
        as.numeric(q$quantile[2] - q$quantile[1])
    })),
    list(cls = "InferenceSurvivalRestrictedMeanDiff", pkg = "survival", func = "survfit(rmean)", expr = quote({
        fit = survival::survfit(survival::Surv(df$y, df$dead) ~ df$treatment)
        res = survival:::survmean(fit, rmean="common")
        # The column name can be "*rmean" or just "rmean" depending on survival version
        col_idx = grep("rmean", colnames(res$matrix))
        rmst = res$matrix[, col_idx]
        as.numeric(rmst[2] - rmst[1])
    })),
    list(cls = "InferenceCountRobustPoisson", pkg = "stats", func = "glm.fit", expr = quote(glm.fit(x = X_can, y = df$y, family = poisson())))
)


# Paths with no canonical mapping (None)
no_can_specs = list(
    list(cls = "InferencePropGCompMeanDiff", pkg = "stats", func = "glm.fit(quasi)+gcomp", expr = quote({
        mod = glm.fit(x = X_can, y = df$y, family = quasibinomial())
        X1 = X_can; X0 = X_can
        X1[, "treatment"] = 1
        X0[, "treatment"] = 0
        mean(stats::plogis(drop(X1 %*% mod$coefficients))) - mean(stats::plogis(drop(X0 %*% mod$coefficients)))
    })),
    list(cls = "InferenceIncidGCompRiskRatio", pkg = "stats", func = "glm.fit+gcomp(RR)", expr = quote({
        mod = glm.fit(x = X_can, y = df$y, family = binomial())
        X1 = X_can; X0 = X_can
        X1[, "treatment"] = 1
        X0[, "treatment"] = 0
        risk1 = mean(stats::plogis(drop(X1 %*% mod$coefficients)))
        risk0 = mean(stats::plogis(drop(X0 %*% mod$coefficients)))
        risk1 / risk0
    })),
    list(cls = "InferenceIncidGCompRiskDiff", pkg = "stats", func = "glm.fit+gcomp(RD)", expr = quote({
        mod = glm.fit(x = X_can, y = df$y, family = binomial())
        X1 = X_can; X0 = X_can
        X1[, "treatment"] = 1
        X0[, "treatment"] = 0
        mean(stats::plogis(drop(X1 %*% mod$coefficients))) - mean(stats::plogis(drop(X0 %*% mod$coefficients)))
    })),
    list(cls = "InferenceOrdinalGCompMeanDiff", pkg = "ordinal", func = "clm+gcomp", expr = quote({
        mod = ordinal::clm(factor(y, ordered = TRUE) ~ treatment + x1 + x2 + x3 + x4, data = df)
        df1 = df; df0 = df
        df1$treatment = 1
        df0$treatment = 0
        p1 = predict(mod, newdata = df1, type = "prob")$fit
        p0 = predict(mod, newdata = df0, type = "prob")$fit
        score = seq_len(ncol(p1))
        mean(drop(p1 %*% score)) - mean(drop(p0 %*% score))
    }))
)
bench_specs = c(bench_specs, no_can_specs)

# Additional canonical comparators for standard-generator rows (2026-10-07). Rows may
# share a `cls` with an earlier spec: dedup below is on cls + pkg + func, so the same
# EDI kernel is re-timed against each comparator on the same per-class dataset.
extra_canonical_specs = list(
    list(cls = "InferenceContinRobustRegr", pkg = "robustbase", func = "lmrob.fit(MM)",
         expr = quote(robustbase::lmrob.fit(x = X_can, y = df$y, control = robustbase::lmrob.control())))
)
bench_specs = c(bench_specs, extra_canonical_specs)

# Paths with genuinely no canonical R equivalent, documented in
# package_metadata/python_bindings_package_spec.md as "Baseline Gap"/"no
# canonical analog exists in either language": the KK combined
# (matched-pair + reservoir) joint-likelihood estimators. pkg = "None" tells
# run_one() to skip canonical timing entirely (Canonical_Time_ms/Speedup/
# Timing_Pval stay NA) while still timing the EDI bare-metal kernel via a
# custom data_fn.
no_r_support_specs = list(
    list(cls = "InferenceIncidKKCondLogitGLMMOneLik", pkg = "None", func = "no canonical R implementation",
         data_fn = function() generate_kk_incid_combined_data()),
    list(cls = "InferenceCountKKCondPoissonOneLik", pkg = "None", func = "no canonical R implementation",
         data_fn = function() generate_kk_count_combined_data())
)
bench_specs = c(bench_specs, no_r_support_specs)

# Custom-data_fn paths that DO have canonical comparators (added 2026-10-07; these rows
# were "no canonical R implementation" before): the matched-pair random-intercept GLMM
# family vs lme4 / glmmTMB / ordinal::clmm, Weibull lognormal frailty vs parfm,
# zero-one-inflated beta vs gamlss(BEINF), and interval-censored Weibull AFT vs
# survreg(interval2) / icenReg::ic_par. `can_env_fn(d)` builds the canonical evaluation
# environment (a formula-ready data frame `df`) from the same simulated dataset the EDI
# kernel sees, and `expr` is evaluated inside it.
#   * lme4::glmer(nAGQ = 20) and ordinal::clmm(nAGQ = 20) match EDI's 20-node adaptive
#     Gauss-Hermite marginal likelihood; glmmTMB is Laplace-only; lmer uses ML (REML = FALSE)
#     because EDI's Gaussian LMM is ML.
#   * parfm fits the proportional-hazards parameterization of the same Weibull model with
#     a lognormal frailty; EDI's Normal random intercept on the AFT scale is the same
#     model up to the Weibull AFT <-> PH reparameterization. parfm takes ~25 s per fit at
#     250 pairs, hence b_time_override = 5.
#   * gamlss(BEINF) has the same four-part structure as EDI's zero-one-inflated beta
#     (mu/phi beta component plus logit zero- and one-inflation parts on `treatment`).
#   * zoib (Bayesian, JAGS MCMC) is deliberately NOT timed: an MCMC sampler against an ML
#     fit is not a like-for-like comparison.
custom_data_canonical_specs = list(
    list(cls = "InferenceContinGLMM (pairs)", pkg = "lme4", func = "lmer(ML)",
         data_fn = function() generate_kk_gaussian_pairs_data(), can_env_fn = pairs_canonical_env,
         expr = quote(lme4::lmer(y ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, REML = FALSE))),
    list(cls = "InferenceContinGLMM (pairs)", pkg = "glmmTMB", func = "glmmTMB(gaussian)",
         data_fn = function() generate_kk_gaussian_pairs_data(), can_env_fn = pairs_canonical_env,
         expr = quote(glmmTMB::glmmTMB(y ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df))),
    list(cls = "InferenceCountGLMM (pairs)", pkg = "lme4", func = "glmer(poisson, nAGQ=20)",
         data_fn = function() generate_kk_poisson_pairs_data(), can_env_fn = pairs_canonical_env,
         expr = quote(lme4::glmer(y ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, family = poisson, nAGQ = 20))),
    list(cls = "InferenceCountGLMM (pairs)", pkg = "glmmTMB", func = "glmmTMB(poisson)",
         data_fn = function() generate_kk_poisson_pairs_data(), can_env_fn = pairs_canonical_env,
         expr = quote(glmmTMB::glmmTMB(y ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, family = poisson))),
    list(cls = "InferenceCountHurdlePoisson (pairs)", pkg = "glmmTMB", func = "glmmTMB(truncated_poisson, zi RE)",
         data_fn = function() generate_kk_hurdle_poisson_pairs_data(), can_env_fn = pairs_canonical_env,
         expr = quote(glmmTMB::glmmTMB(y ~ w + x1 + x2 + x3 + x4 + (1 | g), ziformula = ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, family = glmmTMB::truncated_poisson))),
    list(cls = "fast_logistic_glmm_cpp (pairs, kernel only)", pkg = "lme4", func = "glmer(binomial, nAGQ=20)",
         data_fn = function() generate_kk_logistic_pairs_data(), can_env_fn = pairs_canonical_env,
         expr = quote(lme4::glmer(y ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, family = binomial, nAGQ = 20))),
    list(cls = "fast_logistic_glmm_cpp (pairs, kernel only)", pkg = "glmmTMB", func = "glmmTMB(binomial)",
         data_fn = function() generate_kk_logistic_pairs_data(), can_env_fn = pairs_canonical_env,
         expr = quote(glmmTMB::glmmTMB(y ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, family = binomial))),
    list(cls = "InferenceOrdinalCLMM (pairs)", pkg = "ordinal", func = "clmm(nAGQ=20)",
         data_fn = function() generate_kk_ordinal_pairs_data(), can_env_fn = pairs_canonical_env,
         expr = quote(ordinal::clmm(y_ord ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, nAGQ = 20))),
    list(cls = "InferenceOrdinalGLMM (pairs)", pkg = "ordinal", func = "clmm(nAGQ=20)",
         data_fn = function() generate_kk_ordinal_pairs_data(), can_env_fn = pairs_canonical_env,
         expr = quote(ordinal::clmm(y_ord ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, nAGQ = 20))),
    list(cls = "InferenceSurvivalGLMMWeibullFrailtyNormalOneLik", pkg = "parfm", func = "parfm(weibull, lognormal)", b_time_override = 5L,
         data_fn = function() generate_kk_weibull_frailty_data(), can_env_fn = frailty_canonical_env,
         expr = quote(parfm::parfm(Surv(time, status) ~ w + x1 + x2 + x3 + x4, cluster = "g", data = df, dist = "weibull", frailty = "lognormal"))),
    list(cls = "InferencePropZeroOneInflatedBetaRegr", pkg = "gamlss", func = "gamlss(BEINF)",
         data_fn = function() generate_zoib_data(), can_env_fn = zoib_canonical_env,
         expr = quote(gamlss::gamlss(y ~ treatment + x1 + x2 + x3 + x4, nu.formula = ~ treatment, tau.formula = ~ treatment, family = gamlss.dist::BEINF(), data = df, trace = FALSE))),
    list(cls = "InferenceSurvivalWeibullRegr (interval-censored)", pkg = "survival", func = "survreg(interval2)",
         data_fn = function() generate_interval_censored_weibull_data(n = N_SURV), can_env_fn = interval_censored_canonical_env,
         expr = quote(survival::survreg(survival::Surv(L, R_na, type = "interval2") ~ treatment + x1 + x2 + x3 + x4, data = df, dist = "weibull"))),
    list(cls = "InferenceSurvivalWeibullRegr (interval-censored)", pkg = "icenReg", func = "ic_par(aft, weibull)",
         data_fn = function() generate_interval_censored_weibull_data(n = N_SURV), can_env_fn = interval_censored_canonical_env,
         expr = quote(icenReg::ic_par(cbind(L, R) ~ treatment + x1 + x2 + x3 + x4, data = df, model = "aft", dist = "weibull")))
)
bench_specs = c(bench_specs, custom_data_canonical_specs)

# --- Benchmark Runner ---
results = list()

# Per-class deterministic seed: a single global set.seed(42) makes each class's
# dataset depend on how many rows/draws precede it, so adding or reordering
# benchmark rows silently changes every later dataset. ZIP/Hurdle fit time in
# particular swings ~6x with the draw (33-259 LBFGS iterations), which
# previously showed up as phantom regressions between report regenerations.
seed_for_class = function(cls_name) {
    codes = utf8ToInt(cls_name)
    as.integer(sum(codes * seq_along(codes)) %% 2147483647)
}

# Best-effort optimizer iteration count from a fit result (NA when the result
# exposes none). `env` is the bare-metal env whose `res` holds the fit when the
# timed expression only returns a p-value (Wald benchmarks).
extract_iters = function(res, env = NULL) {
    pick = function(x) {
        if (!is.list(x) && !isS4(x)) return(NA_real_)
        for (nm in c("num_iter", "iter", "iterations", "niter", "n_iter", "nit")) {
            v = tryCatch(if (isS4(x)) methods::slot(x, nm) else x[[nm]], error = function(e) NULL)
            if (length(v) >= 1L && is.numeric(v) && is.finite(v[1L])) return(as.numeric(v[1L]))
        }
        cnt = tryCatch(x$optim$counts, error = function(e) NULL)
        if (is.numeric(cnt) && length(cnt) >= 1L) {
            g = if ("gradient" %in% names(cnt)) cnt[["gradient"]] else cnt[[1L]]
            if (is.finite(g)) return(as.numeric(g))
        }
        NA_real_
    }
    out = tryCatch(pick(res), error = function(e) NA_real_)
    if (is.na(out) && !is.null(env) && exists("res", envir = env, inherits = FALSE)) {
        out = tryCatch(pick(get("res", envir = env)), error = function(e) NA_real_)
    }
    out
}
format_iters = function(x) ifelse(is.na(x), "NA", format(round(x), trim = TRUE))

run_one = function(spec) {
    cls_name = spec$cls
    set.seed(seed_for_class(cls_name))
    cat(sprintf("Benchmarking %s...\n", cls_name))

    # The response type also picks the row's --families group (benchmark_sections.R).
    resp_type = benchmark_models_response(cls_name)
    family = BENCHMARK_DATA_FAMILY[[resp_type]]

    if (cls_name == "InferenceIncidLogBinomial") family = "log-binomial"

    scale = if (!is.null(spec$scale)) spec$scale else 1.0
    fast_path_microbenchmark_reps = if (!is.null(spec$fast_path_microbenchmark_reps)) spec$fast_path_microbenchmark_reps else FAST_PATH_MICROBENCH_REPS
    b_time = if (!is.null(spec$b_time_override)) as.integer(spec$b_time_override) else B_TIME
    n = round(N_GLM * scale)
    if (grepl("Survival", cls_name)) n = round(N_SURV * scale)

    # edi_cls: which EDI bare-metal mapping to time (defaults to the row label). custom_data:
    # the row builds its dataset via spec$data_fn (KK/GLMM/frailty/ZOIB/interval-censored
    # shapes) rather than generate_data(). no_r_support: no canonical comparator at all
    # (light-blue row). The two are independent since 2026-10-07: custom-data rows may carry
    # a canonical `expr` evaluated inside the environment spec$can_env_fn(d) builds.
    edi_cls = if (!is.null(spec$edi_cls)) spec$edi_cls else cls_name
    custom_data = !is.null(spec$data_fn)
    no_r_support = is.null(spec$expr) || identical(spec$pkg, "None")
    if (custom_data) {
        d = spec$data_fn()
    } else {
        d = generate_data(n = n, family = family)
        if (identical(cls_name, "InferenceSurvivalStratCoxPHRegr")) {
            d = make_true_stratified_survival_data(d)
        }
    }

    edi_iters = NA_real_; can_iters = NA_real_
    # Timing EDI (bare metal: call exported C++ functions directly with pre-built inputs)
    timing_edi = tryCatch({
        bm = if (custom_data) make_edi_bm_no_canonical(edi_cls, d) else make_edi_bm(edi_cls, d)
        if (is.null(bm) || is.null(bm$expr)) stop("no bare metal mapping for this class")
        edi_val = eval(bm$expr, envir = bm$env)  # validation run
        edi_iters = extract_iters(edi_val, bm$env)
        collect_timing_ms(bm$expr, times = b_time, env = bm$env, fast_path_microbenchmark_reps = fast_path_microbenchmark_reps)
    }, error = function(e) {
        cat("  EDI Error:", e$message, "\n")
        list(median_ms = NA_real_, samples_ms = numeric(0))
    })

    # Timing Canonical (Crashes if pkg missing). Skipped entirely (stays NA)
    # when pkg == "None", i.e. no canonical R equivalent exists.
    timing_can = list(median_ms = NA_real_, samples_ms = numeric(0))
    if (!no_r_support && custom_data) {
        library(spec$pkg, character.only = TRUE)
        e_can = new.env(parent = globalenv())
        can_objs = spec$can_env_fn(d)
        for (nm_can in names(can_objs)) assign(nm_can, can_objs[[nm_can]], envir = e_can)
        can_val = tryCatch(eval(spec$expr, envir = e_can), error = function(e) { cat("  Canonical Error:", e$message, "\n"); NULL })
        can_iters = extract_iters(can_val)
        timing_can = tryCatch(
            collect_timing_ms(spec$expr, times = b_time, env = e_can, fast_path_microbenchmark_reps = fast_path_microbenchmark_reps),
            error = function(e) {
                cat("  Canonical Error:", e$message, "\n")
                list(median_ms = NA_real_, samples_ms = numeric(0))
            }
        )
    } else if (!no_r_support) {
        library(spec$pkg, character.only = TRUE)
        X_cols = d$X[,-1,drop=F]
        colnames(X_cols) = paste0("x", 1:ncol(X_cols))
        df = data.frame(y = d$y, treatment = d$w, g = factor(rep(1:10, length.out = n)), dead = if(exists("dead", d)) d$dead else 1)
        df = cbind(df, X_cols)
        X_can = cbind(`(Intercept)` = 1, treatment = d$w, as.matrix(X_cols))
        if (identical(cls_name, "InferenceSurvivalStratCoxPHRegr")) {
            strat_inputs = build_strat_cox_canonical_inputs(d)
            X_can_strat = strat_inputs$X
            y_can_strat = strat_inputs$y
            dead_can_strat = strat_inputs$dead
            strata_can = strat_inputs$strata
        }

        can_val = tryCatch(eval(spec$expr), error = function(e) NULL)  # validation run (mirrors EDI's pre-timing warm-up call)
        can_iters = extract_iters(can_val)
        timing_can = tryCatch(
            collect_timing_ms(spec$expr, times = b_time, fast_path_microbenchmark_reps = fast_path_microbenchmark_reps),
            error = function(e) {
                cat("  Canonical Error:", e$message, "\n")
                list(median_ms = NA_real_, samples_ms = numeric(0))
            }
        )
    }

    results[[length(results) + 1]] <<- data.table(
        Class = cls_name, Response = resp_type, EDI_Time_ms = timing_edi$median_ms,
        Canonical_Pkg = spec$pkg, Canonical_Func = spec$func, Canonical_Time_ms = timing_can$median_ms,
        Speedup = if (!is.na(timing_can$median_ms) && !is.na(timing_edi$median_ms) && timing_edi$median_ms > 0) timing_can$median_ms / timing_edi$median_ms else NA_real_,
        Timing_Pval = timing_ttest_pval(timing_edi$samples_ms, timing_can$samples_ms),
        No_Canonical = no_r_support,
        EDI_Iterations = edi_iters, Canonical_Iterations = can_iters
    )
}

# ── Shared table-formatting helpers (used by both point-estimate and Wald tables)
format_pval = function(x) {
  ifelse(is.na(x), "NA", vapply(x, function(v) sprintf("%.3g", v), character(1)))
}
format_pval_stars = function(x) {
  ifelse(is.na(x), "",
    ifelse(x < 0.001, "***", ifelse(x < 0.01, "**", ifelse(x < 0.05, "*", ""))))
}
row_bg_color = function(speedup, pval, no_canonical = FALSE) {
  if (isTRUE(no_canonical)) return("#cfe2ff")
  if (!is.finite(speedup) || is.na(pval)) return("#eceff1")
  if (pval < 0.05 && speedup > 1) return("#d9fdd3")
  if (pval < 0.05 && speedup < 1) return("#ffd6d6")
  ""
}
format_ms = function(x) {
  ifelse(is.na(x), "NA",
    ifelse(x < 0.01, format(x, scientific = TRUE, digits = 3, trim = TRUE),
           format(round(x, 2), nsmall = 2, trim = TRUE)))
}

# Run the requested list. Dedup is on cls + canonical pkg + canonical func (not cls
# alone) so one EDI class can be timed against several comparators on the same dataset.
spec_key = function(s) paste(s$cls, s$pkg, s$func, sep = " | ")
unique_specs = bench_specs[!duplicated(vapply(bench_specs, spec_key, character(1)))]

if (run_benchmark_section("models")) {
    if (BENCHMARK_TIMING) {
        for (i in benchmark_row_indices(vapply(unique_specs, `[[`, character(1), "cls"), benchmark_models_response,
                                        BENCHMARK_FAMILIES, BENCHMARK_SHARD)) {
            cat(sprintf("[%d/%d] ", i, length(unique_specs)))
            run_one(unique_specs[[i]])
        }
    } else results = BENCHMARK_MERGED$results
}

# ── Wald / Full-Inference Section ──────────────────────────────────────────────

compute_binary_gcomp_effect = function(beta, X_base, effect = c("RD", "RR")) {
    effect = match.arg(effect)
    X1 = X_base; X0 = X_base
    X1[, "treatment"] = 1; X0[, "treatment"] = 0
    risk1_i = stats::plogis(drop(X1 %*% beta))
    risk0_i = stats::plogis(drop(X0 %*% beta))
    risk1 = mean(risk1_i); risk0 = mean(risk0_i)
    grad1 = drop(crossprod(X1, risk1_i * (1 - risk1_i))) / nrow(X1)
    grad0 = drop(crossprod(X0, risk0_i * (1 - risk0_i))) / nrow(X0)
    if (effect == "RD") {
        list(est = risk1 - risk0, grad = grad1 - grad0)
    } else {
        log_rr = log(risk1) - log(risk0)
        list(est = exp(log_rr), log_est = log_rr, grad = grad1 / risk1 - grad0 / risk0)
    }
}

compute_ordinal_gcomp_md = function(theta, X_base, n_alpha) {
    alpha = theta[seq_len(n_alpha)]; beta = theta[-seq_len(n_alpha)]
    X1 = X_base; X0 = X_base; X1[, "treatment"] = 1; X0[, "treatment"] = 0
    mean_score = function(Xmat) {
        eta = drop(Xmat %*% beta)
        cumprob = vapply(alpha, function(a) stats::plogis(a - eta), numeric(nrow(Xmat)))
        if (is.vector(cumprob)) cumprob = matrix(cumprob, ncol = 1)
        probs = matrix(0, nrow = nrow(Xmat), ncol = n_alpha + 1L)
        probs[, 1L] = cumprob[, 1L]
        if (n_alpha > 1L) for (j in 2:n_alpha) probs[, j] = cumprob[, j] - cumprob[, j - 1L]
        probs[, n_alpha + 1L] = 1 - cumprob[, n_alpha]
        drop(probs %*% seq_len(n_alpha + 1L))
    }
    mean(mean_score(X1)) - mean(mean_score(X0))
}

finite_diff_grad = function(fn, theta, base_step = 1e-6) {
    grad = numeric(length(theta))
    for (j in seq_along(theta)) {
        step = max(base_step, base_step * (1 + abs(theta[j])))
        theta_plus = theta; theta_minus = theta
        theta_plus[j] = theta[j] + step; theta_minus[j] = theta[j] - step
        grad[j] = (fn(theta_plus) - fn(theta_minus)) / (2 * step)
    }
    grad
}

make_edi_wald_bm = function(cls_name, d) {
    X_cov = d$X[, -1, drop = FALSE]; colnames(X_cov) = paste0("x", seq_len(ncol(X_cov)))
    X_bm  = cbind(`(Intercept)` = 1, treatment = d$w, X_cov)
    X_ord = cbind(treatment = d$w, X_cov)
    y_bm  = as.numeric(d$y); w_bm = as.integer(d$w)
    dead_bm = if (!is.null(d$dead)) as.integer(d$dead) else NULL

    e = new.env(parent = globalenv())
    e$d = d; e$X_bm = X_bm; e$X_ord = X_ord
    e$y_bm = y_bm; e$w_bm = w_bm; e$dead_bm = dead_bm

    e$compute_md_gradient = function(X_fit, theta, n_alpha, j_treat, base_step = 1e-6) {
        n_params = length(theta); grad = numeric(n_params)
        for (j in seq_len(n_params)) {
            step = max(base_step, base_step * (1 + abs(theta[j])))
            theta_plus = theta; theta_minus = theta
            theta_plus[j] = theta[j] + step; theta_minus[j] = theta[j] - step
            md_plus  = gcomp_ordinal_proportional_odds_post_fit_cpp(X_fit, theta_plus[(n_alpha+1):n_params],  theta_plus[1:n_alpha],  j_treat)$md
            md_minus = gcomp_ordinal_proportional_odds_post_fit_cpp(X_fit, theta_minus[(n_alpha+1):n_params], theta_minus[1:n_alpha], j_treat)$md
            grad[j] = (md_plus - md_minus) / (2 * step)
        }
        grad
    }

    expr = switch(cls_name,
        InferenceContinOLS = quote({
            res = fast_ols_with_var_cpp(X_bm, y_bm, j = 2L)
            se = sqrt(res$ssq_b_j); t_stat = res$b[2] / se
            2 * stats::pt(-abs(t_stat), df = length(y_bm) - ncol(X_bm))
        }),
        InferenceContinLin = quote({
            Xc = scale(X_bm[, -1, drop = FALSE], scale = FALSE)
            X_lin = cbind(1, w_bm, Xc, Xc * w_bm)
            colnames(X_lin)[1:2] = c("(Intercept)", "treatment")
            res_fit = fast_ols_cpp(X_lin, y_bm)
            post_fit = ols_hc2_post_fit_cpp(X_lin, y_bm, as.numeric(res_fit$b), 2L)
            se = sqrt(post_fit$ssq_hat); t_stat = res_fit$b[2] / se
            2 * stats::pt(-abs(t_stat), df = length(y_bm) - ncol(X_lin))
        }),
        InferenceContinRobustRegr = quote({
            res = fast_robust_regression_cpp(X_bm, y_bm, j = 2L)
            se = sqrt(res$ssq_b_j); t_stat = res$b[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceContinQuantileRegr = quote({
            res = quantreg::rq(y_bm ~ X_bm[, -1])
            summary(res, se = "nid")$coefficients[2, 4]
        }),
        InferenceIncidLogRegr = quote({
            res = fast_logistic_regression_with_var_cpp(X_bm, y_bm, j = 2L)
            se = sqrt(res$ssq_b_j); t_stat = res$b[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceIncidLogBinomial = quote({
            res = fast_log_binomial_regression_with_var_cpp(X_bm, y_bm, j = 2L)
            se = sqrt(res$ssq_b_j); t_stat = res$b[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceIncidProbitRegr = quote({
            res = fast_probit_regression_with_var_cpp(X_bm, y_bm, j = 2L)
            se = sqrt(res$ssq_b_j); t_stat = res$b[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceIncidRiskDiff = quote({
            res = fast_ols_with_var_cpp(X_bm, y_bm, j = 2L)
            se = sqrt(res$ssq_b_j); t_stat = res$b[2] / se
            2 * stats::pt(-abs(t_stat), df = length(y_bm) - ncol(X_bm))
        }),
        InferenceIncidExactFisher = quote({
            tab = table(factor(w_bm, levels = c(1, 0)), factor(y_bm, levels = c(1, 0)))
            stats::fisher.test(tab)$p.value
        }),
        InferenceIncidNewcombeRiskDiff = quote({
            x_t = sum(y_bm[w_bm == 1]); n_t = sum(w_bm == 1)
            x_c = sum(y_bm[w_bm == 0]); n_c = sum(w_bm == 0)
            est = x_t / n_t - x_c / n_c
            p_fn = function(a) { ci = newcombe_independent_ci_cpp(x_t, n_t, x_c, n_c, a); if (0 < est) ci[1] else ci[2] }
            res = tryCatch(stats::uniroot(p_fn, interval = c(1e-10, 1 - 1e-10))$root, error = function(e) NA_real_)
            if (!is.finite(res)) 1.0 else res
        }),
        InferenceIncidMiettinenNurminenRiskDiff = quote({
            x_t = sum(y_bm[w_bm == 1]); n_t = sum(w_bm == 1)
            x_c = sum(y_bm[w_bm == 0]); n_c = sum(w_bm == 0)
            mn_pvalue_cpp(x_t, n_t, x_c, n_c, 0, x_t/n_t, x_c/n_c)
        }),
        InferenceCountPoisson = quote({
            res = fast_poisson_regression_with_var_cpp(X_bm, y_bm, j = 2L)
            se = sqrt(res$ssq_b_j); t_stat = res$b[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceCountQuasiPoisson = quote({
            res = fast_quasipoisson_regression_with_var_cpp(X_bm, y_bm, j = 2L)
            se = sqrt(res$ssq_b_j); t_stat = res$b[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceCountNegBin = quote({
            res = fast_neg_bin_with_var_cpp(X_bm, as.integer(y_bm))
            vcov = solve(res$hess_fisher_info_matrix); se = sqrt(vcov[2, 2])
            t_stat = res$b[2] / se; 2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceCountHurdlePoisson = quote({
            res = fast_zero_augmented_poisson_cpp(X_bm, y_bm, X_bm, is_hurdle = TRUE, estimate_only = FALSE)
            se = sqrt(res$vcov[2, 2]); t_stat = res$coefficients$cond[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceCountZeroInflatedPoisson = quote({
            res = fast_zero_augmented_poisson_cpp(X_bm, y_bm, X_bm, is_hurdle = FALSE, estimate_only = FALSE)
            se = sqrt(res$vcov[2, 2]); t_stat = res$coefficients$cond[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceCountZeroInflatedNegBin = quote({
            res = fast_zinb_cpp(X_bm, X_bm, y_bm, estimate_only = FALSE)
            se = sqrt(res$vcov[2, 2]); t_stat = res$params[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceCountHurdleNegBin = quote({
            res = fast_hurdle_negbin_with_var_cpp(X_bm, as.integer(y_bm), X_bm, j = 2L)
            se = sqrt(res$ssq_b_j); t_stat = res$b[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceCountRobustPoisson = quote({
            res = fast_poisson_regression_cpp(X_bm, y_bm, estimate_only = FALSE)
            bread = solve(res$XtWX); resid = y_bm - as.numeric(res$mu)
            meat = crossprod(X_bm, X_bm * (resid^2))
            se = sqrt((bread %*% meat %*% bread)[2, 2])
            2 * stats::pnorm(-abs(res$b[2] / se))
        }),
        InferencePropBetaRegr = quote({
            res = fast_beta_regression_with_var_cpp(X_bm, y_bm)
            se = sqrt(res$vcov[2, 2]); t_stat = res$coefficients[2] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceOrdinalPropOddsRegr = quote({
            res = fast_ordinal_regression_with_var_cpp(X_ord, y_bm)
            se = sqrt(res$ssq_b_j); t_stat = res$b[1] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceOrdinalAdjCatLogitRegr = quote({
            res = fast_adjacent_category_logit_with_var_cpp(X_ord, y_bm)
            se = sqrt(res$ssq_b_j); t_stat = res$b[1] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceOrdinalContRatioRegr = quote({
            res = fast_continuation_ratio_regression_with_var_cpp(X_ord, y_bm)
            se = sqrt(res$ssq_b_j); t_stat = res$b[1] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceOrdinalOrderedProbitRegr = quote({
            res = fast_ordinal_probit_regression_with_var_cpp(X_ord, y_bm)
            se = sqrt(res$ssq_b_j); t_stat = res$b[1] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceOrdinalCloglogRegr = quote({
            res = fast_ordinal_cloglog_regression_with_var_cpp(X_ord, y_bm)
            se = sqrt(res$ssq_b_j); t_stat = res$b[1] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceOrdinalCauchitRegr = quote({
            res = fast_ordinal_cauchit_regression_with_var_cpp(X_ord, y_bm)
            se = sqrt(res$ssq_b_j); t_stat = res$b[1] / se
            2 * stats::pnorm(-abs(t_stat))
        }),
        InferenceOrdinalRidit = quote({
            res = EDI:::fast_ridit_analysis_cpp(w_bm, as.integer(y_bm), reference = "control")
            2 * stats::pnorm(-abs(res$estimate / res$se))
        }),
        InferenceOrdinalJonckheereTerpstraTest = quote({
            exact_jonckheere_terpstra_pval_cpp(as.integer(y_bm), w_bm)$p_exact
        }),
        InferenceSurvivalCoxPHRegr = quote({
            res = fast_coxph_regression_cpp(X_ord, y_bm, dead_bm, estimate_only = FALSE)
            se = sqrt(res$vcov[1, 1]); 2 * stats::pnorm(-abs(res$coefficients[1] / se))
        }),
        InferenceSurvivalStratCoxPHRegr = quote({
            strat_inputs = build_strat_cox_canonical_inputs(d)
            cache = if (!is.null(strat_inputs$strata))
                build_stratified_cox_data_cache_cpp(strat_inputs$X, strat_inputs$y, strat_inputs$dead, strat_inputs$strata)
            else
                build_cox_data_cache_cpp(strat_inputs$X, strat_inputs$y, strat_inputs$dead)
            res = fast_coxph_regression_prebuilt_cpp(cache, estimate_only = FALSE)
            se = sqrt(res$vcov[1, 1]); 2 * stats::pnorm(-abs(res$coefficients[1] / se))
        }),
        InferenceSurvivalWeibullRegr = quote({
            # X_bm (with intercept): params[2]/vcov[2, 2] is then genuinely the treatment
            # coefficient; with X_ord it was x1's. Fixed 2026-10-07, see make_edi_bm().
            res = fast_weibull_regression_general_cpp(
                X_bm, ifelse(dead_bm != 0, y_bm, NA_real_),
                ifelse(dead_bm == 0, y_bm, NA_real_), ifelse(dead_bm == 0, Inf, NA_real_),
                estimate_only = FALSE
            )
            se = sqrt(res$vcov[2, 2]); 2 * stats::pnorm(-abs(res$params[2] / se))
        }),
        InferenceSurvivalLogRank = quote({
            res = EDI:::fast_logrank_stats_cpp(w_bm, y_bm, as.integer(dead_bm))
            stats::pchisq(res$score ^ 2 / res$var_score, df = 1, lower.tail = FALSE)
        }),
        InferenceSurvivalGehanWilcox = quote({
            res = EDI:::fast_gehan_wilcox_stats_cpp(w_bm, y_bm, as.integer(dead_bm))
            stats::pchisq(res$score ^ 2 / res$var_score, df = 1, lower.tail = FALSE)
        }),
        InferenceSurvivalKMDiff = quote({
            fit = survival::survfit(survival::Surv(y_bm, dead_bm) ~ w_bm, conf.int = 0.95)
            q = stats::quantile(fit, 0.5)
            sn = rownames(q$lower)
            idx_T = grep("1", sn); idx_C = grep("0", sn)
            z = stats::qnorm(0.975)
            se = sqrt(((q$upper[idx_T,1] - q$lower[idx_T,1])/(2*z))^2 + ((q$upper[idx_C,1] - q$lower[idx_C,1])/(2*z))^2)
            2 * stats::pnorm(-abs((q$quantile[idx_T,1] - q$quantile[idx_C,1]) / se))
        }),
        InferenceAllSimpleAverageDiff = quote({
            y_t = y_bm[w_bm == 1]; y_c = y_bm[w_bm == 0]
            n_t = length(y_t); n_c = length(y_c)
            v_t = var(y_t) / n_t; v_c = var(y_c) / n_c
            se = sqrt(v_t + v_c)
            df_w = (v_t + v_c)^2 / (v_t^2 / (n_t - 1) + v_c^2 / (n_c - 1))
            2 * stats::pt(-abs((mean(y_t) - mean(y_c)) / se), df_w)
        }),
        InferenceAllSimpleMeanDiffPooledVar = quote({
            y_t = y_bm[w_bm == 1]; y_c = y_bm[w_bm == 0]
            n_t = length(y_t); n_c = length(y_c); df_res = n_t + n_c - 2L
            s2p = ((n_t-1)*var(y_t) + (n_c-1)*var(y_c)) / df_res
            se = sqrt(s2p * (1/n_t + 1/n_c))
            2 * stats::pt(-abs((mean(y_t) - mean(y_c)) / se), df_res)
        }),
        InferenceAllSimpleWilcox = quote(
            EDI:::wilcox_hl_point_estimate_cpp(w_bm, y_bm)
        ),
        InferencePropGCompMeanDiff = quote({
            fit = fast_logistic_regression_cpp(X_bm, y_bm, estimate_only = TRUE)
            coef_hat = as.numeric(fit$b)
            mu_hat = stats::plogis(as.numeric(X_bm %*% coef_hat))
            res = gcomp_logistic_post_fit_cpp(X_bm, y_bm, coef_hat, mu_hat, 2L)
            2 * stats::pnorm(-abs(res$rd / res$se_rd))
        }),
        InferenceIncidGCompRiskDiff = quote({
            fit = fast_logistic_regression_cpp(X_bm, y_bm, estimate_only = TRUE)
            coef_hat = as.numeric(fit$b)
            mu_hat = stats::plogis(as.numeric(X_bm %*% coef_hat))
            res = gcomp_logistic_post_fit_cpp(X_bm, y_bm, coef_hat, mu_hat, 2L)
            2 * stats::pnorm(-abs(res$rd / res$se_rd))
        }),
        InferenceIncidGCompRiskRatio = quote({
            fit = fast_logistic_regression_cpp(X_bm, y_bm, estimate_only = TRUE)
            coef_hat = as.numeric(fit$b)
            mu_hat = stats::plogis(as.numeric(X_bm %*% coef_hat))
            res = gcomp_logistic_post_fit_cpp(X_bm, y_bm, coef_hat, mu_hat, 2L)
            2 * stats::pnorm(-abs(res$log_rr / res$se_log_rr))
        }),
        InferenceOrdinalGCompMeanDiff = quote({
            fit = fast_ordinal_regression_with_var_cpp(X_ord, y_bm)
            coef_hat = as.numeric(fit$b); alpha_hat = as.numeric(fit$alpha)
            res = gcomp_ordinal_proportional_odds_post_fit_cpp(X_ord, coef_hat, alpha_hat, 1L)
            theta = c(alpha_hat, coef_hat)
            grad = compute_md_gradient(X_ord, theta, length(alpha_hat), 1L)
            se = sqrt(as.numeric(crossprod(grad, as.matrix(fit$vcov) %*% grad)))
            2 * stats::pnorm(-abs(res$md / se))
        }),
        NULL
    )
    if (is.null(expr)) return(NULL)
    list(env = e, expr = expr)
}

# --- Wald Benchmark Specs ---
wald_specs = list(
    list(cls = "InferenceAllSimpleMeanDiffPooledVar", pkg = "stats", func = "t.test(pool)", expr = quote(t.test(df$y[df$treatment==1], df$y[df$treatment==0], var.equal=TRUE)$p.value)),
    list(cls = "InferenceAllSimpleWilcox", pkg = "stats", func = "wilcox.test", expr = quote(wilcox.test(df$y[df$treatment==1], df$y[df$treatment==0])$p.value)),
    list(cls = "InferenceContinLin", pkg = "stats", func = "lm.fit(interact)+Wald", expr = quote({
        X_int = model.matrix(~ treatment * (x1 + x2 + x3 + x4), data = df)
        res = lm.fit(x = X_int, y = df$y); p = ncol(X_int); n = nrow(X_int)
        sig2 = sum(res$residuals^2) / (n - p)
        v = chol2inv(res$qr$qr[1:p, 1:p, drop=FALSE]) * sig2
        2 * pt(-abs(res$coefficients[2] / sqrt(v[2,2])), n - p)
    })),
    list(cls = "InferenceContinOLS", pkg = "stats", func = "lm.fit+Wald", expr = quote({
        res = lm.fit(x = X_can, y = df$y); p = ncol(X_can); n = nrow(X_can)
        sig2 = sum(res$residuals^2) / (n - p)
        v = chol2inv(res$qr$qr[1:p, 1:p, drop=FALSE]) * sig2
        2 * pt(-abs(res$coefficients[2] / sqrt(v[2,2])), n - p)
    })),
    list(cls = "InferenceContinQuantileRegr", pkg = "quantreg", func = "rq+summary", expr = quote({
        res = quantreg::rq(df$y ~ X_can[,-1]); summary(res, se="nid")$coefficients[2, 4]
    })),
    list(cls = "InferenceContinRobustRegr", pkg = "MASS", func = "rlm+summary", expr = quote({
        summary(MASS::rlm(x = X_can, y = df$y))$coefficients[2, 3]
    })),
    list(cls = "InferenceIncidExactFisher", pkg = "stats", func = "fisher.test", expr = quote(fisher.test(table(df$treatment, df$y))$p.value)),
    list(cls = "InferenceIncidGCompRiskDiff", pkg = "stats", func = "glm+gcomp(RD)+Wald", expr = quote({
        mod = glm(y ~ treatment + x1 + x2 + x3 + x4, family=binomial(), data=df)
        eff = compute_binary_gcomp_effect(coef(mod), X_can, "RD")
        se = sqrt(drop(t(eff$grad) %*% vcov(mod) %*% eff$grad))
        2 * pnorm(-abs(eff$est / se))
    })),
    list(cls = "InferenceIncidGCompRiskRatio", pkg = "stats", func = "glm+gcomp(RR)+Wald", expr = quote({
        mod = glm(y ~ treatment + x1 + x2 + x3 + x4, family=binomial(), data=df)
        eff = compute_binary_gcomp_effect(coef(mod), X_can, "RR")
        se = sqrt(drop(t(eff$grad) %*% vcov(mod) %*% eff$grad))
        2 * pnorm(-abs(eff$log_est / se))
    })),
    list(cls = "InferenceIncidLogBinomial", pkg = "stats", func = "glm.fit+Wald(log)", expr = quote({
        res = glm.fit(x=X_can, y=df$y, family=binomial(link="log"), start=c(-2, rep(0, ncol(X_can)-1)))
        p = ncol(X_can); R = res$qr$qr[1:p,1:p,drop=FALSE]; R[lower.tri(R)] = 0
        v = chol2inv(R); 2 * pnorm(-abs(res$coefficients[2] / sqrt(v[2,2])))
    })),
    list(cls = "InferenceIncidLogRegr", pkg = "stats", func = "glm.fit+Wald", expr = quote({
        res = glm.fit(x=X_can, y=df$y, family=binomial())
        p = ncol(X_can); R = res$qr$qr[1:p,1:p,drop=FALSE]; R[lower.tri(R)] = 0
        v = chol2inv(R); 2 * pnorm(-abs(res$coefficients[2] / sqrt(v[2,2])))
    })),
    list(cls = "InferenceIncidMiettinenNurminenRiskDiff", pkg = "DescTools", func = "BinomDiffCI(mn)", expr = quote(
        DescTools::BinomDiffCI(sum(df$y[df$treatment==1]), sum(df$treatment==1), sum(df$y[df$treatment==0]), sum(df$treatment==0), method="mn")
    )),
    list(cls = "InferenceIncidNewcombeRiskDiff", pkg = "DescTools", func = "BinomDiffCI(score)", expr = quote(
        DescTools::BinomDiffCI(sum(df$y[df$treatment==1]), sum(df$treatment==1), sum(df$y[df$treatment==0]), sum(df$treatment==0), method="score")
    )),
    list(cls = "InferenceIncidProbitRegr", pkg = "stats", func = "glm.fit(probit)+Wald", expr = quote({
        res = glm.fit(x=X_can, y=df$y, family=binomial(link="probit"))
        p = ncol(X_can); R = res$qr$qr[1:p,1:p,drop=FALSE]; R[lower.tri(R)] = 0
        v = chol2inv(R); 2 * pnorm(-abs(res$coefficients[2] / sqrt(v[2,2])))
    })),
    list(cls = "InferenceIncidRiskDiff", pkg = "stats", func = "prop.test", expr = quote(prop.test(table(df$treatment, df$y))$p.value)),
    list(cls = "InferenceCountHurdleNegBin", pkg = "pscl", func = "hurdle(nb)+summary", expr = quote(summary(pscl::hurdle(y~treatment+x1+x2+x3+x4, data=df, dist="negbin"))$coefficients$count[2,4])),
    list(cls = "InferenceCountHurdlePoisson", pkg = "pscl", func = "hurdle+summary", expr = quote(summary(pscl::hurdle(y~treatment+x1+x2+x3+x4, data=df))$coefficients$count[2,4])),
    list(cls = "InferenceCountNegBin", pkg = "MASS", func = "glm.nb+summary", expr = quote(summary(MASS::glm.nb(y~treatment+x1+x2+x3+x4, data=df))$coefficients[2,4])),
    list(cls = "InferenceCountPoisson", pkg = "stats", func = "glm.fit+Wald", expr = quote({
        res = glm.fit(x=X_can, y=df$y, family=poisson())
        p = ncol(X_can); R = res$qr$qr[1:p,1:p,drop=FALSE]; R[lower.tri(R)] = 0
        v = chol2inv(R); 2 * pnorm(-abs(res$coefficients[2] / sqrt(v[2,2])))
    })),
    list(cls = "InferenceCountQuasiPoisson", pkg = "stats", func = "glm.fit+Wald(quasi)", expr = quote({
        res = glm.fit(x=X_can, y=df$y, family=quasipoisson())
        p = ncol(X_can); R = res$qr$qr[1:p,1:p,drop=FALSE]; R[lower.tri(R)] = 0
        disp = sum(res$weights * res$residuals^2) / res$df.residual
        v = chol2inv(R) * disp; 2 * pnorm(-abs(res$coefficients[2] / sqrt(v[2,2])))
    })),
    list(cls = "InferenceCountRobustPoisson", pkg = "sandwich", func = "glm+vcovHC", expr = quote({
        mod = glm(y~treatment+x1+x2+x3+x4, family=poisson, data=df)
        v = sandwich::vcovHC(mod, type="HC0")
        2 * pnorm(-abs(coef(mod)[2] / sqrt(v[2,2])))
    })),
    list(cls = "InferenceCountZeroInflatedNegBin", pkg = "pscl", func = "zeroinfl(nb)+summary", expr = quote(summary(pscl::zeroinfl(y~treatment+x1+x2+x3+x4, data=df, dist="negbin"))$coefficients$count[2,4])),
    list(cls = "InferenceCountZeroInflatedPoisson", pkg = "pscl", func = "zeroinfl+summary", expr = quote(summary(pscl::zeroinfl(y~treatment+x1+x2+x3+x4, data=df))$coefficients$count[2,4])),
    list(cls = "InferencePropBetaRegr", pkg = "betareg", func = "betareg+summary", expr = quote(summary(betareg::betareg(y~treatment+x1+x2+x3+x4, data=df))$coefficients$mean[2,4])),
    list(cls = "InferencePropGCompMeanDiff", pkg = "stats", func = "glm(quasi)+gcomp+Wald", expr = quote({
        mod = glm(y~treatment+x1+x2+x3+x4, family=quasibinomial(), data=df)
        eff = compute_binary_gcomp_effect(coef(mod), X_can, "RD")
        se = sqrt(drop(t(eff$grad) %*% vcov(mod) %*% eff$grad))
        2 * pnorm(-abs(eff$est / se))
    })),
    list(cls = "InferenceSurvivalCoxPHRegr", pkg = "survival", func = "coxph.fit(breslow)+Wald", expr = quote({
        x_vars = c("treatment", grep("^x", names(df), value=TRUE))
        res = survival::coxph.fit(x=as.matrix(df[,x_vars,drop=FALSE]), y=survival::Surv(df$y,df$dead), strata=NULL, offset=NULL, init=NULL, control=survival::coxph.control(), weights=NULL, method="breslow", rownames=as.character(seq_len(nrow(df))))
        2 * pnorm(-abs(res$coefficients[1] / sqrt(res$var[1,1])))
    })),
    list(cls = "InferenceSurvivalGehanWilcox", pkg = "survival", func = "survdiff(rho=1)", expr = quote(survival::survdiff(survival::Surv(y,dead)~treatment, data=df, rho=1)$pvalue)),
    list(cls = "InferenceSurvivalKMDiff", pkg = "survival", func = "survfit(median)+CI", expr = quote({
        fit = survival::survfit(survival::Surv(df$y, df$dead) ~ df$treatment, conf.int = 0.95)
        stats::quantile(fit, 0.5)
    })),
    # n_override: at N_WALD=200 the EDI kernel finishes in ~9 microseconds, right at
    # FAST_PATH_THRESHOLD_MS's boundary; replicate samples land on tied/quantized
    # values at that resolution and stats::t.test() errors ("data are essentially
    # constant"), which timing_ttest_pval() silently turns into NA. A larger N pushes
    # the EDI median comfortably above the threshold so a real p-value can be computed.
    list(cls = "InferenceSurvivalLogRank", pkg = "survival", func = "survdiff", n_override = 1600L, expr = quote(survival::survdiff(survival::Surv(y,dead)~treatment, data=df)$pvalue)),
    list(cls = "InferenceSurvivalStratCoxPHRegr", pkg = "survival", func = "coxph.fit(strat)+Wald", expr = quote({
        si = build_strat_cox_canonical_inputs(d)
        res = survival::coxph.fit(x=si$X, y=survival::Surv(si$y,si$dead), strata=si$strata, offset=NULL, init=NULL, control=survival::coxph.control(), weights=NULL, method="breslow", rownames=as.character(seq_along(si$y)))
        2 * pnorm(-abs(res$coefficients[1] / sqrt(res$var[1,1])))
    })),
    list(cls = "InferenceSurvivalWeibullRegr", pkg = "survival", func = "survreg+summary", expr = quote(summary(survival::survreg(survival::Surv(y,dead)~treatment+x1+x2+x3+x4, data=df, dist="weibull"))$table[2,4])),
    list(cls = "InferenceOrdinalAdjCatLogitRegr", pkg = "VGAM", func = "vglm+summary", expr = quote(summary(VGAM::vglm(factor(y,ordered=TRUE)~treatment+x1+x2+x3+x4, VGAM::acat(), data=df))@coef3[1,4])),
    list(cls = "InferenceOrdinalContRatioRegr", pkg = "VGAM", func = "vglm+summary", expr = quote(summary(VGAM::vglm(factor(y,ordered=TRUE)~treatment+x1+x2+x3+x4, VGAM::cratio(), data=df))@coef3[1,4])),
    list(cls = "InferenceOrdinalGCompMeanDiff", pkg = "ordinal", func = "clm+gcomp+Wald", expr = quote({
        mod = ordinal::clm(factor(y,ordered=TRUE)~treatment+x1+x2+x3+x4, data=df)
        theta = coef(mod); n_alpha = length(mod$alpha)
        fn = function(th) compute_ordinal_gcomp_md(th, X_can[,-1,drop=FALSE], n_alpha)
        grad = finite_diff_grad(fn, theta)
        se = sqrt(drop(t(grad) %*% vcov(mod) %*% grad))
        2 * pnorm(-abs(fn(theta) / se))
    })),
    # n_override: see InferenceSurvivalLogRank's comment above. Note the EDI kernel
    # here is an EXACT permutation test whose cost is combinatorial in the number of
    # tied groups (not just N) — at synthetic worst-case (near-uniform, many-category)
    # inputs this blows up past n=1000, but the actual "ordinal" data generator below
    # produces realistically skewed/tied 3-level responses, which keeps this fast even
    # at n=1600 (empirically verified before picking this value).
    list(cls = "InferenceOrdinalJonckheereTerpstraTest", pkg = "clinfun", func = "jonckheere", n_override = 1600L, expr = quote(clinfun::jonckheere.test(df$y, df$treatment)$p.value)),
    list(cls = "InferenceOrdinalPropOddsRegr", pkg = "ordinal", func = "clm+summary", expr = quote(summary(ordinal::clm(factor(y,ordered=TRUE)~treatment+x1+x2+x3+x4, data=df))$coefficients["treatment",4])),
    list(cls = "InferenceOrdinalRidit", pkg = "stats", func = "mean(ridit)", n_override = 1600L, expr = quote({
        y = df$y; tab = table(y); cum = cumsum(tab); prev = c(0, cum[-length(cum)])
        ridit_map = (prev + 0.5*tab) / length(y); r = as.numeric(ridit_map[as.character(y)])
        mean(r[df$treatment==1]) - mean(r[df$treatment==0])
    }))
)

# Same no-canonical-equivalent families as the point-estimate table, but
# sized down to the N_WALD scale for the full-inference (point + SE + pval)
# benchmark below.
no_r_support_wald_specs = list(
    list(cls = "InferenceIncidKKCondLogitGLMMOneLik", pkg = "None", func = "no canonical R implementation",
         data_fn = function() generate_kk_incid_combined_data(n_disc = 30, n_conc = 30, n_res = 80)),
    list(cls = "InferenceCountKKCondPoissonOneLik", pkg = "None", func = "no canonical R implementation",
         data_fn = function() generate_kk_count_combined_data(n_pairs = 60, n_res = 80))
)
wald_specs = c(wald_specs, no_r_support_wald_specs)

# Full-inference comparators for the custom-data_fn rows (same comparators as the
# point-estimate table, each returning the treatment-effect Wald p-value), plus
# estimatr's design-based estimators and robustbase's MM fit on the standard
# generators. (2026-10-07)
glmm_wald_p = function(fit) {
    co = if (inherits(fit, "glmmTMB")) summary(fit)$coefficients$cond else summary(fit)$coefficients
    2 * stats::pnorm(-abs(co["w", 1] / co["w", 2]))
}
custom_data_canonical_wald_specs = list(
    list(cls = "InferenceContinGLMM (pairs)", pkg = "lme4", func = "lmer(ML)+Wald",
         data_fn = function() generate_kk_gaussian_pairs_data(n_pairs = 60), can_env_fn = pairs_canonical_env,
         expr = quote(glmm_wald_p(lme4::lmer(y ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, REML = FALSE)))),
    list(cls = "InferenceContinGLMM (pairs)", pkg = "glmmTMB", func = "glmmTMB(gaussian)+Wald",
         data_fn = function() generate_kk_gaussian_pairs_data(n_pairs = 60), can_env_fn = pairs_canonical_env,
         expr = quote(glmm_wald_p(glmmTMB::glmmTMB(y ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df)))),
    list(cls = "InferenceCountGLMM (pairs)", pkg = "lme4", func = "glmer(poisson, nAGQ=20)+Wald",
         data_fn = function() generate_kk_poisson_pairs_data(n_pairs = 60), can_env_fn = pairs_canonical_env,
         expr = quote(glmm_wald_p(lme4::glmer(y ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, family = poisson, nAGQ = 20)))),
    list(cls = "InferenceCountGLMM (pairs)", pkg = "glmmTMB", func = "glmmTMB(poisson)+Wald",
         data_fn = function() generate_kk_poisson_pairs_data(n_pairs = 60), can_env_fn = pairs_canonical_env,
         expr = quote(glmm_wald_p(glmmTMB::glmmTMB(y ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, family = poisson)))),
    list(cls = "InferenceCountHurdlePoisson (pairs)", pkg = "glmmTMB", func = "glmmTMB(truncated_poisson, zi RE)+Wald",
         data_fn = function() generate_kk_hurdle_poisson_pairs_data(n_pairs = 60), can_env_fn = pairs_canonical_env,
         expr = quote(glmm_wald_p(glmmTMB::glmmTMB(y ~ w + x1 + x2 + x3 + x4 + (1 | g), ziformula = ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, family = glmmTMB::truncated_poisson)))),
    list(cls = "fast_logistic_glmm_cpp (pairs, kernel only)", pkg = "lme4", func = "glmer(binomial, nAGQ=20)+Wald",
         data_fn = function() generate_kk_logistic_pairs_data(n_pairs = 60), can_env_fn = pairs_canonical_env,
         expr = quote(glmm_wald_p(lme4::glmer(y ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, family = binomial, nAGQ = 20)))),
    list(cls = "fast_logistic_glmm_cpp (pairs, kernel only)", pkg = "glmmTMB", func = "glmmTMB(binomial)+Wald",
         data_fn = function() generate_kk_logistic_pairs_data(n_pairs = 60), can_env_fn = pairs_canonical_env,
         expr = quote(glmm_wald_p(glmmTMB::glmmTMB(y ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, family = binomial)))),
    list(cls = "InferenceOrdinalCLMM (pairs)", pkg = "ordinal", func = "clmm(nAGQ=20)+Wald",
         data_fn = function() generate_kk_ordinal_pairs_data(n_pairs = 60), can_env_fn = pairs_canonical_env,
         expr = quote(summary(ordinal::clmm(y_ord ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, nAGQ = 20))$coefficients["w", 4])),
    list(cls = "InferenceOrdinalGLMM (pairs)", pkg = "ordinal", func = "clmm(nAGQ=20)+Wald",
         data_fn = function() generate_kk_ordinal_pairs_data(n_pairs = 60), can_env_fn = pairs_canonical_env,
         expr = quote(summary(ordinal::clmm(y_ord ~ w + x1 + x2 + x3 + x4 + (1 | g), data = df, nAGQ = 20))$coefficients["w", 4])),
    list(cls = "InferenceSurvivalGLMMWeibullFrailtyNormalOneLik", pkg = "parfm", func = "parfm(weibull, lognormal)+Wald", b_time_override = 5L,
         data_fn = function() generate_kk_weibull_frailty_data(n_pairs = 50), can_env_fn = frailty_canonical_env,
         expr = quote({
             fit = parfm::parfm(Surv(time, status) ~ w + x1 + x2 + x3 + x4, cluster = "g", data = df, dist = "weibull", frailty = "lognormal")
             2 * stats::pnorm(-abs(fit["w", "ESTIMATE"] / fit["w", "SE"]))
         })),
    list(cls = "InferencePropZeroOneInflatedBetaRegr", pkg = "gamlss", func = "gamlss(BEINF)+Wald",
         data_fn = function() generate_zoib_data(n = N_WALD), can_env_fn = zoib_canonical_env,
         expr = quote({
             fit = gamlss::gamlss(y ~ treatment + x1 + x2 + x3 + x4, nu.formula = ~ treatment, tau.formula = ~ treatment, family = gamlss.dist::BEINF(), data = df, trace = FALSE)
             # mu-component coefficients lead vcov(); index 2 is `treatment` in the mean model
             2 * stats::pnorm(-abs(coef(fit)[2] / sqrt(vcov(fit)[2, 2])))
         })),
    list(cls = "InferenceSurvivalWeibullRegr (interval-censored)", pkg = "survival", func = "survreg(interval2)+summary",
         data_fn = function() generate_interval_censored_weibull_data(n = N_WALD), can_env_fn = interval_censored_canonical_env,
         expr = quote(summary(survival::survreg(survival::Surv(L, R_na, type = "interval2") ~ treatment + x1 + x2 + x3 + x4, data = df, dist = "weibull"))$table["treatment", 4])),
    list(cls = "InferenceSurvivalWeibullRegr (interval-censored)", pkg = "icenReg", func = "ic_par(aft)+Wald",
         data_fn = function() generate_interval_censored_weibull_data(n = N_WALD), can_env_fn = interval_censored_canonical_env,
         expr = quote({
             fit = icenReg::ic_par(cbind(L, R) ~ treatment + x1 + x2 + x3 + x4, data = df, model = "aft", dist = "weibull")
             2 * stats::pnorm(-abs(coef(fit)[["treatment"]] / sqrt(vcov(fit)["treatment", "treatment"])))
         }))
)
# Design-based (Neyman / HC2) inference: estimatr is the reference implementation for
# difference_in_means and Lin's (2013) covariate-adjusted estimator, so these rows back
# EDI's own InferenceAllSimpleAverageDiff (Welch), InferenceContinOLS (classical OLS SE)
# and InferenceContinLin (HC2 interaction regression) full-inference paths.
estimatr_and_robust_wald_specs = list(
    list(cls = "InferenceAllSimpleAverageDiff", pkg = "estimatr", func = "difference_in_means",
         expr = quote(estimatr::difference_in_means(y ~ treatment, data = df)$p.value)),
    list(cls = "InferenceContinOLS", pkg = "estimatr", func = "lm_robust(classical)",
         expr = quote(estimatr::lm_robust(y ~ treatment + x1 + x2 + x3 + x4, data = df, se_type = "classical")$p.value[["treatment"]])),
    list(cls = "InferenceContinLin", pkg = "estimatr", func = "lm_lin(HC2)",
         expr = quote(estimatr::lm_lin(y ~ treatment, covariates = ~ x1 + x2 + x3 + x4, data = df)$p.value[["treatment"]])),
    list(cls = "InferenceContinRobustRegr", pkg = "robustbase", func = "lmrob+summary",
         expr = quote(summary(robustbase::lmrob(y ~ treatment + x1 + x2 + x3 + x4, data = df))$coefficients["treatment", 4]))
)
wald_specs = c(wald_specs, custom_data_canonical_wald_specs, estimatr_and_robust_wald_specs)

wald_results = list()

run_one_wald = function(spec) {
    cls_name = spec$cls
    set.seed(seed_for_class(cls_name))
    cat(sprintf("Wald [%d/%d] %s...\n", match(cls_name, sapply(wald_unique_specs, `[[`, "cls")), length(wald_unique_specs), cls_name))

    resp_type = benchmark_wald_response(cls_name)
    family = BENCHMARK_DATA_FAMILY[[resp_type]]
    if (cls_name == "InferenceIncidLogBinomial") family = "log-binomial"
    if (cls_name == "InferenceIncidProbitRegr")  family = "probit"
    if (cls_name %in% c("InferenceCountNegBin","InferenceCountZeroInflatedNegBin","InferenceCountHurdleNegBin")) family = "negbin"

    # See run_one() for the edi_cls / custom_data / no_r_support split.
    edi_cls = if (!is.null(spec$edi_cls)) spec$edi_cls else cls_name
    custom_data = !is.null(spec$data_fn)
    no_r_support = is.null(spec$expr) || identical(spec$pkg, "None")
    b_time = if (!is.null(spec$b_time_override)) as.integer(spec$b_time_override) else B_TIME
    n = if (!is.null(spec$n_override)) spec$n_override else N_WALD
    if (custom_data) {
        d = spec$data_fn()
    } else {
        d = generate_data(n = n, family = family)
        if (identical(cls_name, "InferenceSurvivalStratCoxPHRegr")) d = make_true_stratified_survival_data(d)
    }

    edi_iters = NA_real_; can_iters = NA_real_
    timing_edi = tryCatch({
        bm = if (custom_data) make_edi_wald_bm_no_canonical(edi_cls, d) else make_edi_wald_bm(edi_cls, d)
        if (is.null(bm$expr)) stop("no Wald mapping for this class")
        edi_val = eval(bm$expr, envir = bm$env)  # validation
        edi_iters = extract_iters(edi_val, bm$env)
        collect_timing_ms(bm$expr, times = b_time, env = bm$env)
    }, error = function(e) { cat("  EDI Error:", e$message, "\n"); list(median_ms = NA_real_, samples_ms = numeric(0)) })

    timing_can = list(median_ms = NA_real_, samples_ms = numeric(0))
    if (!no_r_support && custom_data) {
        timing_can = tryCatch({
            library(spec$pkg, character.only = TRUE)
            e_can = new.env(parent = globalenv())
            can_objs = spec$can_env_fn(d)
            for (nm_can in names(can_objs)) assign(nm_can, can_objs[[nm_can]], envir = e_can)
            can_val = eval(spec$expr, envir = e_can)  # validation
            can_iters = extract_iters(can_val)
            collect_timing_ms(spec$expr, times = b_time, env = e_can)
        }, error = function(e) { cat("  Canonical Error:", e$message, "\n"); list(median_ms = NA_real_, samples_ms = numeric(0)) })
    } else if (!no_r_support) {
        timing_can = tryCatch({
            library(spec$pkg, character.only = TRUE)
            X_cols = d$X[,-1,drop=FALSE]; colnames(X_cols) = paste0("x", seq_len(ncol(X_cols)))
            df = data.frame(y = d$y, treatment = d$w, dead = if (!is.null(d$dead)) d$dead else 1L)
            df = cbind(df, X_cols)
            X_can = cbind(`(Intercept)` = 1, treatment = d$w, as.matrix(X_cols))
            can_val = eval(spec$expr)  # validation
            can_iters = extract_iters(can_val)
            collect_timing_ms(spec$expr, times = b_time)
        }, error = function(e) { cat("  Canonical Error:", e$message, "\n"); list(median_ms = NA_real_, samples_ms = numeric(0)) })
    }

    wald_results[[length(wald_results) + 1]] <<- data.table(
        Class = cls_name, Response = resp_type,
        EDI_Time_ms = timing_edi$median_ms,
        Canonical_Pkg = spec$pkg, Canonical_Func = spec$func,
        Canonical_Time_ms = timing_can$median_ms,
        Speedup = if (!is.na(timing_can$median_ms) && !is.na(timing_edi$median_ms) && timing_edi$median_ms > 0) timing_can$median_ms / timing_edi$median_ms else NA_real_,
        Timing_Pval = timing_ttest_pval(timing_edi$samples_ms, timing_can$samples_ms),
        No_Canonical = no_r_support,
        EDI_Iterations = edi_iters, Canonical_Iterations = can_iters
    )
}

if (run_benchmark_section("wald")) {
wald_unique_specs = wald_specs[!duplicated(vapply(wald_specs, spec_key, character(1)))]
if (BENCHMARK_TIMING) {
    for (i in benchmark_row_indices(vapply(wald_unique_specs, `[[`, character(1), "cls"), benchmark_wald_response,
                                    BENCHMARK_FAMILIES, BENCHMARK_SHARD)) run_one_wald(wald_unique_specs[[i]])
} else wald_results = BENCHMARK_MERGED$wald_results

# Format Wald table
dt_wald = rbindlist(wald_results)
response_levels = c("all", "continuous", "incidence", "count", "proportion", "survival", "ordinal")
dt_wald[, Response := factor(Response, levels = response_levels)]
setorder(dt_wald, Response, Class)
dt_wald[, Speedup_Num := Speedup]
dt_wald[, Speedup := ifelse(!is.na(Speedup), paste0(round(Speedup, 2), "x"), "NA")]
dt_wald[, EDI_Time_ms := format_ms(EDI_Time_ms)]
dt_wald[, Canonical_Time_ms := format_ms(Canonical_Time_ms)]
dt_wald[, Timing_Row_Color := mapply(row_bg_color, Speedup_Num, Timing_Pval, No_Canonical, USE.NAMES = FALSE)]
dt_wald[, Timing_Pval_Stars := format_pval_stars(Timing_Pval)]
dt_wald[, Timing_Pval := format_pval(Timing_Pval)]
dt_wald[, EDI_Iterations := format_iters(EDI_Iterations)]
dt_wald[, Canonical_Iterations := format_iters(Canonical_Iterations)]
dt_wald[, Response := as.character(Response)]

wald_table_lines = c(
  "<table>",
  "  <thead>",
  "    <tr><th>Class</th><th>Response</th><th>EDI Time (ms)</th><th>Canonical Pkg</th><th>Canonical Func</th><th>Canonical Time (ms)</th><th>Speedup</th><th>Timing Pval</th><th></th><th>EDI Iterations</th><th>Canonical Iterations</th></tr>",
  "  </thead>",
  "  <tbody>"
)
wald_table_rows = mapply(function(cls, resp, edi, pkg, func, can, speed, pval, stars, bg, edi_it, can_it) {
  style = if (nzchar(bg)) paste0(" style=\"background-color: ", bg, ";\"") else ""
  paste0("    <tr", style, "><td>", cls, "</td><td>", resp, "</td><td>", edi, "</td><td>", pkg, "</td><td>", func, "</td><td>", can, "</td><td>", speed, "</td><td>", pval, "</td><td>", stars, "</td><td>", edi_it, "</td><td>", can_it, "</td></tr>")
}, dt_wald$Class, dt_wald$Response, dt_wald$EDI_Time_ms, dt_wald$Canonical_Pkg, dt_wald$Canonical_Func,
dt_wald$Canonical_Time_ms, dt_wald$Speedup, dt_wald$Timing_Pval, dt_wald$Timing_Pval_Stars, dt_wald$Timing_Row_Color, dt_wald$EDI_Iterations, dt_wald$Canonical_Iterations,
SIMPLIFY = TRUE, USE.NAMES = FALSE)
wald_table_lines = c(wald_table_lines, wald_table_rows, "  </tbody>", "</table>")

WALD_HEADER = c(
  "## Wald Test Performance (Full Inference)",
  "",
  "This table compares the performance of **Full Inference** (Model Fit + Standard Error calculation + P-value derivation).",
  "Unlike the point-estimation table above, these results include the computational cost of the variance-covariance matrix (Hessian or Fisher Information) and the Wald test statistic calculation.",
  "All paths (EDI and Canonical) use a reduced sample size ($N=200$) for this full-inference benchmark to ensure iterative stability.",
  "**Stratified Cox Exception**: For `InferenceSurvivalStratCoxPHRegr`, the benchmark injects low-cardinality covariates before outcome generation so the row exercises a genuinely stratified Cox fit rather than the unstratified fallback.",
  "EDI regression models (Logistic, Poisson) are benchmarked using the **IRLS** optimizer for these Wald tests.",
  "**Solver-Only Prebuilds**: Benchmark setup prebuilds exposed observed-data design matrices, reduced design matrices, strata IDs, and other fixed working inputs outside the timed region when the implementation exposes those hooks. The timed region then measures the full-inference kernel on those fixed inputs.",
  "**Limitation**: Some canonical comparators only expose formula-based APIs rather than comparable low-level fit kernels. Those rows remain included, but their canonical timings may still contain formula/model-frame overhead beyond the numerical solver, variance, and p-value work itself.",
  paste0("**Timing Note**: All timings are medians over ", B_TIME, " warmed runs measured with adaptive batched `system.time`; paths below ", FAST_PATH_THRESHOLD_MS, " ms use `microbenchmark(times = ", FAST_PATH_MICROBENCH_REPS, ")` instead."),
  "**Timing P-Value**: `Timing Pval` reports a Welch two-sample t-test comparing the EDI and canonical timing replicate distributions for each row. The unlabeled final column marks thresholds with `***` for p < 0.001, `**` for p < 0.01, and `*` for p < 0.05.",
  "**Row Highlighting**: Light green rows indicate `Speedup > 1` and `Timing Pval < 0.05`; light red rows indicate significant `Speedup < 1`; light grey rows indicate `NA` timing comparisons from a failed fit; light blue rows are estimators with no canonical R implementation at all (only EDI is timed, `Canonical Time`/`Speedup`/`Timing Pval` are `NA` by design).",
  "",
  wald_table_lines
)
} else {
  WALD_HEADER = character(0)
}

# ── Utility / Math Kernel Benchmarks ────────────────────────────────────────
# Benchmarks EDI's internal scalar fast_* math kernels (fast_digamma,
# fast_trigamma, fast_lgamma, ...) used inside the NegBin/Beta/ZINB/Hurdle
# likelihoods and probit cold-start heuristics, against base R's vectorized
# equivalents, via the package's exported fast_*_vec_cpp wrappers
# (EDI/src/fast_math_utils.cpp) -- these consistently beat base R
# (see the table below), so they are exported/documented utilities in their
# own right, not just internal benchmarking scaffolding.
N_UTIL = 5000L

utility_specs = list(
    list(name = "fast_digamma", r_func = "digamma", data_fn = function() list(x = runif(N_UTIL, 0.5, 50)),
         edi_expr = quote(fast_digamma_vec_cpp(x)), r_expr = quote(digamma(x))),
    list(name = "fast_trigamma", r_func = "trigamma", data_fn = function() list(x = runif(N_UTIL, 0.5, 50)),
         edi_expr = quote(fast_trigamma_vec_cpp(x)), r_expr = quote(trigamma(x))),
    list(name = "fast_lgamma", r_func = "lgamma", data_fn = function() list(x = runif(N_UTIL, 0.5, 50)),
         edi_expr = quote(fast_lgamma_vec_cpp(x)), r_expr = quote(lgamma(x))),
    list(name = "fast_lbeta", r_func = "lbeta", data_fn = function() list(a = runif(N_UTIL, 1, 20), b = runif(N_UTIL, 1, 20)),
         edi_expr = quote(fast_lbeta_vec_cpp(a, b)), r_expr = quote(lbeta(a, b))),
    list(name = "fast_qnorm", r_func = "qnorm", data_fn = function() list(p = runif(N_UTIL, 0.001, 0.999)),
         edi_expr = quote(fast_qnorm_vec_cpp(p)), r_expr = quote(stats::qnorm(p))),
    list(name = "fast_log_pnorm", r_func = "pnorm(log.p=TRUE)", data_fn = function() list(x = rnorm(N_UTIL, 0, 3)),
         edi_expr = quote(fast_log_pnorm_vec_cpp(x)), r_expr = quote(stats::pnorm(x, log.p = TRUE))),
    list(name = "fast_log_dnorm", r_func = "dnorm(log=TRUE)", data_fn = function() list(x = rnorm(N_UTIL, 0, 3)),
         edi_expr = quote(fast_log_dnorm_vec_cpp(x)), r_expr = quote(stats::dnorm(x, log = TRUE))),
    list(name = "fast_dnbinom_mu", r_func = "dnbinom(mu=, log=TRUE)", data_fn = function() list(x = rpois(N_UTIL, 5), size = 2, mu = 5, return_log = TRUE),
         edi_expr = quote(fast_dnbinom_mu_vec_cpp(x, size, mu, return_log)), r_expr = quote(stats::dnbinom(x, size = size, mu = mu, log = return_log))),
    list(name = "fast_pchisq_upper", r_func = "pchisq(lower.tail=FALSE)", data_fn = function() list(statistic = runif(N_UTIL, 0, 30), df = sample(1:10, N_UTIL, replace = TRUE)),
         edi_expr = quote(fast_pchisq_upper_vec_cpp(statistic, df)), r_expr = quote(stats::pchisq(statistic, df, lower.tail = FALSE))),
    list(name = "fast_erfc", r_func = "2*pnorm(-x*sqrt(2))", data_fn = function() list(x = rnorm(N_UTIL, 0, 3)),
         edi_expr = quote(fast_erfc_vec_cpp(x)), r_expr = quote(2 * stats::pnorm(-x * sqrt(2)))),
    list(name = "pnorm_fast", r_func = "pnorm", data_fn = function() list(x = rnorm(N_UTIL, 0, 3)),
         edi_expr = quote(pnorm_fast_vec_cpp(x)), r_expr = quote(stats::pnorm(x))),
    list(name = "dnorm_fast", r_func = "dnorm", data_fn = function() list(x = rnorm(N_UTIL, 0, 3)),
         edi_expr = quote(dnorm_fast_vec_cpp(x)), r_expr = quote(stats::dnorm(x))),
    list(name = "fast_atan", r_func = "atan", data_fn = function() list(x = rnorm(N_UTIL, 0, 5)),
         edi_expr = quote(fast_atan_vec_cpp(x)), r_expr = quote(base::atan(x))),
    list(name = "fast_log1pexp", r_func = "log1p(exp(x))", data_fn = function() list(x = rnorm(N_UTIL, 0, 5)),
         edi_expr = quote(fast_log1pexp_vec_cpp(x)), r_expr = quote(log1p(exp(x))))
)

utility_results = list()

run_one_utility = function(spec) {
    cat(sprintf("Utility [%d/%d] %s...\n", match(spec$name, sapply(utility_specs, `[[`, "name")), length(utility_specs), spec$name))

    d = spec$data_fn()
    e = new.env(parent = globalenv())
    for (nm in names(d)) assign(nm, d[[nm]], envir = e)

    timing_edi = tryCatch({
        eval(spec$edi_expr, envir = e)  # validation run
        collect_timing_ms(spec$edi_expr, env = e)
    }, error = function(err) {
        cat("  EDI Error:", err$message, "\n")
        list(median_ms = NA_real_, samples_ms = numeric(0))
    })

    timing_r = tryCatch({
        eval(spec$r_expr, envir = e)  # validation run
        collect_timing_ms(spec$r_expr, env = e)
    }, error = function(err) {
        cat("  R Error:", err$message, "\n")
        list(median_ms = NA_real_, samples_ms = numeric(0))
    })

    utility_results[[length(utility_results) + 1]] <<- data.table(
        Class = spec$name, Response = "utility",
        EDI_Time_ms = timing_edi$median_ms,
        Canonical_Pkg = "base/stats", Canonical_Func = spec$r_func,
        Canonical_Time_ms = timing_r$median_ms,
        Speedup = if (!is.na(timing_r$median_ms) && !is.na(timing_edi$median_ms) && timing_edi$median_ms > 0) timing_r$median_ms / timing_edi$median_ms else NA_real_,
        Timing_Pval = timing_ttest_pval(timing_edi$samples_ms, timing_r$samples_ms),
        No_Canonical = FALSE
    )
}

if (run_benchmark_section("utility")) {
if (BENCHMARK_TIMING) {
    for (i in seq_along(utility_specs)) run_one_utility(utility_specs[[i]])
} else utility_results = BENCHMARK_MERGED$utility_results

dt_util = rbindlist(utility_results)
setorder(dt_util, Class)
dt_util[, Speedup_Num := Speedup]
dt_util[, Speedup := ifelse(!is.na(Speedup), paste0(round(Speedup, 2), "x"), "NA")]
dt_util[, EDI_Time_ms := format_ms(EDI_Time_ms)]
dt_util[, Canonical_Time_ms := format_ms(Canonical_Time_ms)]
dt_util[, Timing_Row_Color := mapply(row_bg_color, Speedup_Num, Timing_Pval, No_Canonical, USE.NAMES = FALSE)]
dt_util[, Timing_Pval_Stars := format_pval_stars(Timing_Pval)]
dt_util[, Timing_Pval := format_pval(Timing_Pval)]

utility_table_lines = c(
  "<table>",
  "  <thead>",
  "    <tr><th>Function</th><th>Response</th><th>EDI Time (ms)</th><th>Canonical Pkg</th><th>Canonical Func</th><th>Canonical Time (ms)</th><th>Speedup</th><th>Timing Pval</th><th></th></tr>",
  "  </thead>",
  "  <tbody>"
)
utility_table_rows = mapply(function(cls, resp, edi, pkg, func, can, speed, pval, stars, bg) {
  style = if (nzchar(bg)) paste0(" style=\"background-color: ", bg, ";\"") else ""
  paste0("    <tr", style, "><td>", cls, "</td><td>", resp, "</td><td>", edi, "</td><td>", pkg, "</td><td>", func, "</td><td>", can, "</td><td>", speed, "</td><td>", pval, "</td><td>", stars, "</td></tr>")
}, dt_util$Class, dt_util$Response, dt_util$EDI_Time_ms, dt_util$Canonical_Pkg, dt_util$Canonical_Func,
dt_util$Canonical_Time_ms, dt_util$Speedup, dt_util$Timing_Pval, dt_util$Timing_Pval_Stars, dt_util$Timing_Row_Color,
SIMPLIFY = TRUE, USE.NAMES = FALSE)
utility_table_lines = c(utility_table_lines, utility_table_rows, "  </tbody>", "</table>")

UTILITY_HEADER = c(
  "## Utility / Math Kernel Performance",
  "",
  "This table is an exhaustive inventory of every fast_* scalar math kernel in EDI/src — used inside the NegBin/Beta/ZINB/Hurdle likelihoods, KK21 negative-binomial fitting, probit cold-start heuristics, ordinal cloglog/cauchit link derivatives, and LRT/score-test p-values — against base R's vectorized equivalents.",
  "Unlike the model-fit tables above, these are not full estimators: each row is a single vectorized special-function evaluation (digamma, trigamma, log-gamma, log-beta, error function, normal CDF/PDF/quantile (both closed-form and log-scale), chi-squared upper-tail p-value, arctangent, softplus, and the mu-parameterized negative-binomial density) over a fixed-length vector, with no design matrix, optimizer, or R6 object involved on either side.",
  paste0("**Vector length**: All rows evaluate the function over a vector of length $N=", N_UTIL, "$; inputs are drawn from a domain realistic for each kernel's actual call sites in EDI (e.g. shape/rate-like values in $(0.5, 50)$ for digamma/trigamma/lgamma, probabilities in $(0, 1)$ for qnorm)."),
  "**Bare Metal EDI Timing**: Eight kernels (digamma, trigamma, lgamma, lbeta, dnbinom_mu, qnorm, log_pnorm, log_dnorm) call the package's own exported `fast_*_vec_cpp` wrapper (`EDI/src/fast_math_utils.cpp`, documented and exported via roxygen/NAMESPACE like any other EDI function) directly from the installed package — no separate compile step. The remaining six (pchisq_upper, erfc, pnorm_fast, dnorm_fast, atan, log1pexp) aren't promoted to package exports yet, so those rows call a thin bare-metal wrapper compiled standalone via `Rcpp::sourceCpp()` against the same `EDI/src` leaf headers (`benchmark/fast_math_utils_bench.cpp`) — same convention as `benchmark/fast_trigamma_speed_compare.cpp`. Either way, the wrapper just loops the internal `fast_*` scalar kernel over the input vector — no R6, no caching, no warm starts.",
  "**Canonical R Timing**: The base R column calls the corresponding vectorized base/stats function directly on the same input vector (e.g. `digamma()`, `lgamma()`, `stats::qnorm()`, `stats::dnbinom(..., mu = , log = TRUE)`).",
  paste0("**Timing Note**: All timings use the same adaptive batched `system.time`/`microbenchmark` harness as the tables above (medians over ", B_TIME, " cold samples; paths below ", FAST_PATH_THRESHOLD_MS, " ms fall back to `microbenchmark(times = ", FAST_PATH_MICROBENCH_REPS, ")`)."),
  "**Timing P-Value**: `Timing Pval` reports a Welch two-sample t-test comparing the EDI and base R timing replicate distributions for each row. The unlabeled final column marks thresholds with `***` for p < 0.001, `**` for p < 0.01, and `*` for p < 0.05.",
  "**Row Highlighting**: Light green rows indicate `Speedup > 1` and `Timing Pval < 0.05`; light red rows indicate significant `Speedup < 1`; light grey rows indicate `NA` timing comparisons from a failed evaluation.",
  "",
  utility_table_lines
)
} else {
  UTILITY_HEADER = character(0)
}

# ── Resampling-Based Inference Procedure Benchmarks ─────────────────────────
# (2026-10-07) End-to-end inference PROCEDURES rather than single model fits:
# randomization-test p-values and randomization CIs (vs ri2 / coin / perm),
# nonparametric bootstrap CIs (vs boot), and exact 2x2 inference (vs
# stats::fisher.test). Two kinds of EDI rows:
#   [R6]     the public user-facing path: InferenceXxx$new(des) + the method call.
#            Total time is reported alongside construction and procedure columns.  The
#            procedure samples receive a freshly constructed object outside their timed
#            batch because EDI caches resampling distributions per object; a repeated
#            call on one object would be a cache hit. The completed Design is built once
#            outside. Canonical rows likewise include their own object/model-frame work.
#   [kernel] the exported C++ kernel called directly on prebuilt matrices, including the
#            permutation / bootstrap-index generation (coin, ri2 and boot draw theirs
#            inside the timed call too). compute_simple_mean_diff_parallel_cpp IS the
#            kernel InferenceAllSimpleAverageDiff's randomization test runs on.
#            `compute_ols_distr_parallel_cpp` is now called by InferenceContinOLS for
#            untransformed, nonmatching randomization draws; `compute_ols_bootstrap_parallel_cpp`
#            remains direct-kernel-only. Kernel rows still time the bare kernel rather
#            than the full R6 procedure, so they are not end-to-end speedup claims.
# All rows are single-threaded on both sides (EDI num_cores = 1).
N_PROC = 1000L
N_PROC_SURV = 500L
R_PERMS = 1000L
B_BOOT = 1000L
B_BOOT_GLM = 500L
B_TIME_PROC = 10L

two_sided_rand_pval = function(t0s, t) {
    t0s = t0s[is.finite(t0s)]
    min(1, max(2 / length(t0s), 2 * min(mean(t0s >= t), mean(t0s <= t))))
}

# Shared fixtures (built once, outside every timed region): a completed design with n
# subjects, p = 4 covariates and a continuous / incidence / survival response, plus the
# plain matrices the kernels and the canonical packages consume.
build_procedure_fixture = function(response_type, design = "ibcrd") {
    n = if (response_type == "survival") N_PROC_SURV else N_PROC
    d = generate_data(n = n, family = switch(response_type, continuous = "continuous", incidence = "logistic", survival = "cox"))
    X_cov = d$X[, -1, drop = FALSE]; colnames(X_cov) = paste0("x", seq_len(ncol(X_cov)))
    des = if (design == "bernoulli") DesignFixedBernoulli$new(n = n, response_type = response_type) else DesignFixediBCRD$new(n = n, response_type = response_type)
    des$add_all_subjects_to_experiment(as.data.frame(X_cov))
    des$assign_w_to_all_subjects(as.numeric(d$w))
    if (response_type == "survival") {
        des$add_all_subject_responses(ifelse(d$dead == 1, d$y, NA_real_), y_Ls = ifelse(d$dead == 0, d$y, NA_real_), y_Rs = ifelse(d$dead == 0, Inf, NA_real_))
    } else {
        des$add_all_subject_responses(as.numeric(d$y))
    }
    e = new.env(parent = globalenv())
    e$des = des
    e$n = n
    e$y = as.numeric(d$y)
    e$w = as.integer(d$w)
    e$dead = if (!is.null(d$dead)) as.integer(d$dead) else NULL
    e$X_cov = as.matrix(X_cov)
    e$X_ord = cbind(treatment = as.numeric(d$w), as.matrix(X_cov))
    e$X_full = cbind(`(Intercept)` = 1, treatment = as.numeric(d$w), as.matrix(X_cov))
    df = data.frame(y = e$y, treatment = e$w, Z = e$w, dead = if (!is.null(e$dead)) e$dead else 1L)
    e$df = cbind(df, X_cov)
    if (response_type == "incidence") {
        e$n11 = sum(e$y[e$w == 1]); e$n10 = sum(e$w == 1) - e$n11
        e$n01 = sum(e$y[e$w == 0]); e$n00 = sum(e$w == 0) - e$n01
        e$tab = matrix(c(e$n11, e$n01, e$n10, e$n00), nrow = 2, dimnames = list(c("treated", "control"), c("case", "noncase")))
    }
    e
}

procedure_specs = list(
    # -- randomization tests: difference in means --
    list(name = sprintf("Randomization test p-value: mean difference (r = %d) [kernel]", R_PERMS), response = "continuous", fixture = "continuous",
         pkg = "coin", func = "oneway_test(approximate)",
         edi_expr = quote({
             w_mat = EDI:::generate_permutations_ibcrd_cpp(n, R_PERMS, 0.5)$w_mat
             two_sided_rand_pval(EDI:::compute_simple_mean_diff_parallel_cpp(y, w_mat, 0, 1L), mean(y[w == 1]) - mean(y[w == 0]))
         }),
         can_expr = quote(coin::pvalue(coin::oneway_test(y ~ factor(treatment), data = df, distribution = coin::approximate(nresample = R_PERMS))))),
    list(name = sprintf("Randomization test p-value: mean difference (r = %d) [kernel]", R_PERMS), response = "continuous", fixture = "continuous",
         pkg = "perm", func = "permTS(exact.mc)",
         edi_expr = quote({
             w_mat = EDI:::generate_permutations_ibcrd_cpp(n, R_PERMS, 0.5)$w_mat
             two_sided_rand_pval(EDI:::compute_simple_mean_diff_parallel_cpp(y, w_mat, 0, 1L), mean(y[w == 1]) - mean(y[w == 0]))
         }),
         can_expr = quote(perm::permTS(df$y[df$treatment == 1], df$y[df$treatment == 0], method = "exact.mc", control = perm::permControl(nmc = R_PERMS))$p.value)),
    list(name = sprintf("Randomization test p-value: mean difference (r = %d) [kernel]", R_PERMS), response = "continuous", fixture = "continuous",
         pkg = "ri2", func = "conduct_ri(sims)",
         edi_expr = quote({
             w_mat = EDI:::generate_permutations_ibcrd_cpp(n, R_PERMS, 0.5)$w_mat
             two_sided_rand_pval(EDI:::compute_simple_mean_diff_parallel_cpp(y, w_mat, 0, 1L), mean(y[w == 1]) - mean(y[w == 0]))
         }),
         can_expr = quote(summary(ri2::conduct_ri(y ~ Z, declaration = randomizr::declare_ra(N = n, m = n %/% 2L), assignment = "Z", data = df, sims = R_PERMS))$two_tailed_p_value)),
    list(name = sprintf("Randomization test p-value: mean difference (r = %d) [R6 InferenceAllSimpleAverageDiff]", R_PERMS), response = "continuous", fixture = "continuous",
         pkg = "coin", func = "oneway_test(approximate)",
         edi_expr = quote({ inf = InferenceAllSimpleAverageDiff$new(des); inf$num_cores = 1L; inf$compute_pval(procedure = edi_randomization(r = R_PERMS), control = edi_control(show_progress = FALSE)) }),
         edi_setup_expr = quote({ inference = InferenceAllSimpleAverageDiff$new(des); inference$num_cores = 1L; inference }),
         edi_procedure_expr = quote(inference$compute_pval(procedure = edi_randomization(r = R_PERMS), control = edi_control(show_progress = FALSE))),
         can_expr = quote(coin::pvalue(coin::oneway_test(y ~ factor(treatment), data = df, distribution = coin::approximate(nresample = R_PERMS))))),
    list(name = sprintf("Randomization test p-value: mean difference (r = %d) [R6 InferenceAllSimpleAverageDiff]", R_PERMS), response = "continuous", fixture = "continuous",
         pkg = "ri2", func = "conduct_ri(sims)",
         edi_expr = quote({ inf = InferenceAllSimpleAverageDiff$new(des); inf$num_cores = 1L; inf$compute_pval(procedure = edi_randomization(r = R_PERMS), control = edi_control(show_progress = FALSE)) }),
         edi_setup_expr = quote({ inference = InferenceAllSimpleAverageDiff$new(des); inference$num_cores = 1L; inference }),
         edi_procedure_expr = quote(inference$compute_pval(procedure = edi_randomization(r = R_PERMS), control = edi_control(show_progress = FALSE))),
         can_expr = quote(summary(ri2::conduct_ri(y ~ Z, declaration = randomizr::declare_ra(N = n, m = n %/% 2L), assignment = "Z", data = df, sims = R_PERMS))$two_tailed_p_value)),
    # -- randomization tests: OLS covariate-adjusted --
    list(name = sprintf("Randomization test p-value: OLS covariate-adjusted (r = %d) [kernel, not wired to an R6 class]", R_PERMS), response = "continuous", fixture = "continuous",
         pkg = "ri2", func = "conduct_ri(y ~ Z + X, sims)",
         edi_expr = quote({
             w_mat = EDI:::generate_permutations_ibcrd_cpp(n, R_PERMS, 0.5)$w_mat
             two_sided_rand_pval(EDI:::compute_ols_distr_parallel_cpp(X_cov, y, w_mat, 0, 1L), fast_ols_cpp(X_full, y)$b[2])
         }),
         can_expr = quote(summary(ri2::conduct_ri(y ~ Z + x1 + x2 + x3 + x4, declaration = randomizr::declare_ra(N = n, m = n %/% 2L), assignment = "Z", data = df, sims = R_PERMS))$two_tailed_p_value)),
    list(name = sprintf("Randomization test p-value: OLS covariate-adjusted (r = %d) [R6 InferenceContinOLS]", R_PERMS), response = "continuous", fixture = "continuous",
         pkg = "ri2", func = "conduct_ri(y ~ Z + X, sims)",
         edi_expr = quote({ inf = InferenceContinOLS$new(des); inf$num_cores = 1L; inf$compute_pval(procedure = edi_randomization(r = R_PERMS), control = edi_control(show_progress = FALSE)) }),
         edi_setup_expr = quote({ inference = InferenceContinOLS$new(des); inference$num_cores = 1L; inference }),
         edi_procedure_expr = quote(inference$compute_pval(procedure = edi_randomization(r = R_PERMS), control = edi_control(show_progress = FALSE))),
         can_expr = quote(summary(ri2::conduct_ri(y ~ Z + x1 + x2 + x3 + x4, declaration = randomizr::declare_ra(N = n, m = n %/% 2L), assignment = "Z", data = df, sims = R_PERMS))$two_tailed_p_value)),
    # -- randomization CIs (test inversion): no canonical R implementation --
    list(name = sprintf("Randomization CI: mean difference (r = %d, test inversion) [R6 InferenceAllSimpleAverageDiff]", R_PERMS), response = "continuous", fixture = "continuous",
         pkg = "None", func = "no canonical R implementation", b_time = 5L,
         edi_expr = quote({ inf = InferenceAllSimpleAverageDiff$new(des); inf$num_cores = 1L; inf$compute_ci(procedure = edi_randomization(r = R_PERMS), control = edi_control(show_progress = FALSE)) }),
         edi_setup_expr = quote({ inference = InferenceAllSimpleAverageDiff$new(des); inference$num_cores = 1L; inference }),
         edi_procedure_expr = quote(inference$compute_ci(procedure = edi_randomization(r = R_PERMS), control = edi_control(show_progress = FALSE))),
         can_expr = NULL),
    list(name = sprintf("Randomization CI: OLS covariate-adjusted (r = %d, test inversion) [R6 InferenceContinOLS]", R_PERMS), response = "continuous", fixture = "continuous",
         pkg = "None", func = "no canonical R implementation", b_time = 5L,
         edi_expr = quote({ inf = InferenceContinOLS$new(des); inf$num_cores = 1L; inf$compute_ci(procedure = edi_randomization(r = R_PERMS), control = edi_control(show_progress = FALSE)) }),
         edi_setup_expr = quote({ inference = InferenceContinOLS$new(des); inference$num_cores = 1L; inference }),
         edi_procedure_expr = quote(inference$compute_ci(procedure = edi_randomization(r = R_PERMS), control = edi_control(show_progress = FALSE))),
         can_expr = NULL),
    # -- nonparametric bootstrap CIs --
    list(name = sprintf("Nonparametric bootstrap CI: OLS (B = %d) [kernel, not wired to an R6 class]", B_BOOT), response = "continuous", fixture = "continuous",
         pkg = "boot", func = "boot(lm.fit)+boot.ci(perc)",
         edi_expr = quote({
             idx0 = t(EDI:::bootstrap_indices_cpp(n, B_BOOT)) - 1L
             storage.mode(idx0) = "integer"
             stats::quantile(EDI:::compute_ols_bootstrap_parallel_cpp(X_cov, y, w, idx0, 1L), c(0.025, 0.975), na.rm = TRUE)
         }),
         can_expr = quote({
             bo = boot::boot(df, function(dd, i) lm.fit(X_full[i, , drop = FALSE], dd$y[i])$coefficients[2], R = B_BOOT)
             boot::boot.ci(bo, type = "perc")$percent[4:5]
         })),
    list(name = sprintf("Nonparametric bootstrap CI: OLS (B = %d) [R6 InferenceContinOLS]", B_BOOT), response = "continuous", fixture = "continuous",
         pkg = "boot", func = "boot(lm.fit)+boot.ci(perc)",
         edi_expr = quote({ inf = InferenceContinOLS$new(des); inf$num_cores = 1L; inf$compute_ci(procedure = edi_bootstrap(B = B_BOOT, type = "percentile"), control = edi_control(show_progress = FALSE)) }),
         edi_setup_expr = quote({ inference = InferenceContinOLS$new(des); inference$num_cores = 1L; inference }),
         edi_procedure_expr = quote(inference$compute_ci(procedure = edi_bootstrap(B = B_BOOT, type = "percentile"), control = edi_control(show_progress = FALSE))),
         can_expr = quote({
             bo = boot::boot(df, function(dd, i) lm.fit(X_full[i, , drop = FALSE], dd$y[i])$coefficients[2], R = B_BOOT)
             boot::boot.ci(bo, type = "perc")$percent[4:5]
         })),
    list(name = sprintf("Nonparametric bootstrap CI: logistic regression (B = %d) [R6 InferenceIncidLogRegr]", B_BOOT_GLM), response = "incidence", fixture = "incidence",
         pkg = "boot", func = "boot(glm.fit)+boot.ci(perc)",
         edi_expr = quote({ inf = InferenceIncidLogRegr$new(des); inf$num_cores = 1L; inf$compute_ci(procedure = edi_bootstrap(B = B_BOOT_GLM, type = "percentile"), control = edi_control(show_progress = FALSE)) }),
         edi_setup_expr = quote({ inference = InferenceIncidLogRegr$new(des); inference$num_cores = 1L; inference }),
         edi_procedure_expr = quote(inference$compute_ci(procedure = edi_bootstrap(B = B_BOOT_GLM, type = "percentile"), control = edi_control(show_progress = FALSE))),
         can_expr = quote({
             bo = boot::boot(df, function(dd, i) glm.fit(X_full[i, , drop = FALSE], dd$y[i], family = binomial())$coefficients[2], R = B_BOOT_GLM)
             boot::boot.ci(bo, type = "perc")$percent[4:5]
         })),
    list(name = sprintf("Nonparametric bootstrap CI: Cox PH (B = %d, n = %d) [R6 InferenceSurvivalCoxPHRegr]", B_BOOT_GLM, N_PROC_SURV), response = "survival", fixture = "survival",
         pkg = "boot", func = "boot(coxph.fit)+boot.ci(perc)",
         edi_expr = quote({ inf = InferenceSurvivalCoxPHRegr$new(des); inf$num_cores = 1L; inf$compute_ci(procedure = edi_bootstrap(B = B_BOOT_GLM, type = "percentile"), control = edi_control(show_progress = FALSE)) }),
         edi_setup_expr = quote({ inference = InferenceSurvivalCoxPHRegr$new(des); inference$num_cores = 1L; inference }),
         edi_procedure_expr = quote(inference$compute_ci(procedure = edi_bootstrap(B = B_BOOT_GLM, type = "percentile"), control = edi_control(show_progress = FALSE))),
         can_expr = quote({
             bo = boot::boot(df, function(dd, i) survival::coxph.fit(x = X_ord[i, , drop = FALSE], y = survival::Surv(dd$y[i], dd$dead[i]), strata = NULL, offset = NULL, init = NULL, control = survival::coxph.control(), weights = NULL, method = "breslow", rownames = as.character(seq_along(i)))$coefficients[1], R = B_BOOT_GLM)
             boot::boot.ci(bo, type = "perc")$percent[4:5]
         })),
    # -- exact 2x2 inference --
    list(name = sprintf("Exact Fisher 2x2 p-value (n = %d) [kernel zhang_exact_fisher_pval_cpp]", N_PROC), response = "incidence", fixture = "incidence",
         pkg = "stats", func = "fisher.test",
         edi_expr = quote(EDI:::zhang_exact_fisher_pval_cpp(n11, n10, n01, n00, 0)),
         can_expr = quote(stats::fisher.test(tab)$p.value)),
    list(name = sprintf("Exact CI for the log odds ratio (n = %d, test inversion) [R6 InferenceIncidExactZhang]", N_PROC), response = "incidence", fixture = "incidence_bernoulli",
         pkg = "stats", func = "fisher.test(conf.int)",
         edi_expr = quote({ inf = InferenceIncidExactZhang$new(des); inf$num_cores = 1L; inf$compute_ci(procedure = edi_exact()) }),
         edi_setup_expr = quote({ inference = InferenceIncidExactZhang$new(des); inference$num_cores = 1L; inference }),
         edi_procedure_expr = quote(inference$compute_ci(procedure = edi_exact())),
         can_expr = quote(log(stats::fisher.test(tab)$conf.int)))
)

# ── Design Generation Benchmarks ────────────────────────────────────────────
# (2026-10-07) Time to produce one complete treatment allocation for n = 1000 subjects,
# including EDI's Design object construction and covariate ingestion (the user-facing
# workflow), against the dedicated randomization packages. Honest-labelling notes:
#   * DesignFixedBlocking derives the strata from the factor covariates itself and then
#     delegates the within-block draw to randomizr::block_ra() when randomizr is
#     installed, so that row measures EDI's strata construction + R6 overhead on top of
#     the canonical draw (randomizr receives the block ids precomputed).
#   * DesignFixedBinaryMatch computes Mahalanobis distances in-house and delegates the
#     optimal nonbipartite matching to nbpMatching::nonbimatch(); the nbpMatching row is
#     the same optimal matcher driven directly (gendistance + distancematrix +
#     nonbimatch + within-pair coin flips), the blockTools row is its greedy
#     (optGreedy) pairing alternative.
#   * DesignSeqOneByOnePocockSimon processes the 1000 arrivals one R6 method call at a
#     time (the sequential-trial use case); carat::PocSimMIN() receives the whole
#     covariate table at once and runs the sequence in C++; Minirand is an R loop.
N_DESIGN = 1000L

build_design_fixture = function() {
    n = N_DESIGN
    e = new.env(parent = globalenv())
    e$n = n
    e$X_fac = data.frame(x1 = factor(sample(1:3, n, replace = TRUE)), x2 = factor(sample(1:2, n, replace = TRUE)))
    e$X_cont = data.frame(x3 = rnorm(n), x4 = rnorm(n), x5 = rnorm(n), x6 = rnorm(n))
    e$X_fac_rows = lapply(seq_len(n), function(i) e$X_fac[i, , drop = FALSE])
    e$block_id = as.integer(interaction(e$X_fac$x1, e$X_fac$x2, drop = TRUE))
    e$cov_codes = cbind(as.integer(e$X_fac$x1), as.integer(e$X_fac$x2))
    e
}

design_specs = list(
    list(name = sprintf("DesignFixediBCRD: complete randomization (n = %d)", N_DESIGN), response = "design", fixture = "design",
         pkg = "randomizr", func = "complete_ra",
         edi_expr = quote({ des_i = DesignFixediBCRD$new(n = n, response_type = "continuous"); des_i$add_all_subjects_to_experiment(X_cont); des_i$assign_w_to_all_subjects(); des_i$get_w() }),
         edi_setup_expr = quote({ inference = DesignFixediBCRD$new(n = n, response_type = "continuous"); inference$add_all_subjects_to_experiment(X_cont); inference }),
         edi_procedure_expr = quote({ inference$assign_w_to_all_subjects(); inference$get_w() }),
         can_expr = quote(randomizr::complete_ra(N = n, m = n %/% 2L))),
    list(name = sprintf("DesignFixedBlocking: strata from 2 factor covariates (6 blocks), n = %d", N_DESIGN), response = "design", fixture = "design",
         pkg = "randomizr", func = "block_ra(blocks precomputed)",
         edi_expr = quote({ des_b = DesignFixedBlocking$new(n = n, response_type = "continuous", strata_cols = c("x1", "x2"), equal_block_sizes = FALSE); des_b$add_all_subjects_to_experiment(X_fac); des_b$assign_w_to_all_subjects(); des_b$get_w() }),
         edi_setup_expr = quote({ inference = DesignFixedBlocking$new(n = n, response_type = "continuous", strata_cols = c("x1", "x2"), equal_block_sizes = FALSE); inference$add_all_subjects_to_experiment(X_fac); inference }),
         edi_procedure_expr = quote({ inference$assign_w_to_all_subjects(); inference$get_w() }),
         can_expr = quote(randomizr::block_ra(blocks = block_id))),
    list(name = sprintf("DesignFixedBinaryMatch: Mahalanobis optimal pairs + within-pair randomization (4 covariates, n = %d)", N_DESIGN), response = "design", fixture = "design",
         pkg = "nbpMatching", func = "gendistance+nonbimatch+coin flips",
         edi_expr = quote({ des_m = DesignFixedBinaryMatch$new(n = n, response_type = "continuous"); des_m$add_all_subjects_to_experiment(X_cont); des_m$assign_w_to_all_subjects(); des_m$get_w() }),
         edi_setup_expr = quote({ inference = DesignFixedBinaryMatch$new(n = n, response_type = "continuous"); inference$add_all_subjects_to_experiment(X_cont); inference }),
         edi_procedure_expr = quote({ inference$assign_w_to_all_subjects(); inference$get_w() }),
         can_expr = quote({
             halves = nbpMatching::nonbimatch(nbpMatching::distancematrix(nbpMatching::gendistance(X_cont)))$halves
             w_m = integer(n); flips = rbinom(nrow(halves), 1, 0.5)
             w_m[halves$Group1.Row] = flips; w_m[halves$Group2.Row] = 1L - flips
             w_m
         })),
    list(name = sprintf("DesignFixedBinaryMatch: Mahalanobis optimal pairs + within-pair randomization (4 covariates, n = %d)", N_DESIGN), response = "design", fixture = "design",
         pkg = "blockTools", func = "block(n.tr=2, optGreedy)+assignment",
         edi_expr = quote({ des_m = DesignFixedBinaryMatch$new(n = n, response_type = "continuous"); des_m$add_all_subjects_to_experiment(X_cont); des_m$assign_w_to_all_subjects(); des_m$get_w() }),
         edi_setup_expr = quote({ inference = DesignFixedBinaryMatch$new(n = n, response_type = "continuous"); inference$add_all_subjects_to_experiment(X_cont); inference }),
         edi_procedure_expr = quote({ inference$assign_w_to_all_subjects(); inference$get_w() }),
         can_expr = quote({
             bt = blockTools::block(cbind(id = seq_len(n), X_cont), n.tr = 2, id.vars = "id", block.vars = names(X_cont))
             blockTools::assignment(bt)
         })),
    list(name = sprintf("DesignSeqOneByOnePocockSimon: %d sequential arrivals, 2 factor covariates, p_best = 0.8", N_DESIGN), response = "design", fixture = "design",
         pkg = "carat", func = "PocSimMIN(p = 0.8)",
         edi_expr = quote({
             des_p = DesignSeqOneByOnePocockSimon$new(n = n, response_type = "continuous", strata_cols = c("x1", "x2"), p_best = 0.8)
             for (i in seq_len(n)) des_p$add_one_subject_to_experiment_and_assign(X_fac_rows[[i]])
             des_p$get_w()
         }),
         edi_setup_expr = quote(DesignSeqOneByOnePocockSimon$new(n = n, response_type = "continuous", strata_cols = c("x1", "x2"), p_best = 0.8)),
         edi_procedure_expr = quote({ for (i in seq_len(n)) inference$add_one_subject_to_experiment_and_assign(X_fac_rows[[i]]); inference$get_w() }),
         can_expr = quote(carat::PocSimMIN(X_fac, p = 0.8)$assignments)),
    list(name = sprintf("DesignSeqOneByOnePocockSimon: %d sequential arrivals, 2 factor covariates, p_best = 0.8", N_DESIGN), response = "design", fixture = "design",
         pkg = "Minirand", func = "Minirand(Range, p = 0.8) loop",
         edi_expr = quote({
             des_p = DesignSeqOneByOnePocockSimon$new(n = n, response_type = "continuous", strata_cols = c("x1", "x2"), p_best = 0.8)
             for (i in seq_len(n)) des_p$add_one_subject_to_experiment_and_assign(X_fac_rows[[i]])
             des_p$get_w()
         }),
         edi_setup_expr = quote(DesignSeqOneByOnePocockSimon$new(n = n, response_type = "continuous", strata_cols = c("x1", "x2"), p_best = 0.8)),
         edi_procedure_expr = quote({ for (i in seq_len(n)) inference$add_one_subject_to_experiment_and_assign(X_fac_rows[[i]]); inference$get_w() }),
         can_expr = quote({
             res = rep(NA_integer_, n); res[1] = sample(0:1, 1)
             for (j in 2:n) res[j] = Minirand::Minirand(covmat = cov_codes, j = j, covwt = c(0.5, 0.5), ratio = c(1, 1), ntrt = 2, trtseq = c(0, 1), method = "Range", result = res, p = 0.8)
             res
         }))
)

# Generic EDI-vs-canonical runner for the procedure and design tables: both expressions
# are evaluated in the shared fixture environment (same data, same n).
run_one_generic = function(spec, e, label, idx, total) {
    set.seed(seed_for_class(paste(spec$name, spec$pkg, spec$func)))
    cat(sprintf("%s [%d/%d] %s  vs  %s::%s...\n", label, idx, total, spec$name, spec$pkg, spec$func))
    b_time = if (!is.null(spec$b_time)) as.integer(spec$b_time) else B_TIME_PROC
    timing_total = tryCatch({
        eval(spec$edi_expr, envir = e)  # validation / warm-up
        collect_timing_ms(spec$edi_expr, times = b_time, env = e)
    }, error = function(err) { cat("  EDI Error:", err$message, "\n"); list(median_ms = NA_real_, samples_ms = numeric(0)) })
    has_separate_setup = !is.null(spec$edi_setup_expr) && !is.null(spec$edi_procedure_expr)
    timing_construction = list(median_ms = NA_real_, samples_ms = numeric(0))
    timing_procedure = timing_total
    if (has_separate_setup) {
        timing_construction = tryCatch({
            eval(spec$edi_setup_expr, envir = e)  # validation / warm-up
            collect_timing_ms(spec$edi_setup_expr, times = b_time, env = e)
        }, error = function(err) { cat("  EDI construction error:", err$message, "\n"); list(median_ms = NA_real_, samples_ms = numeric(0)) })
        timing_procedure = tryCatch({
            assign("inference", eval(spec$edi_setup_expr, envir = e), envir = e)  # fresh validation object
            eval(spec$edi_procedure_expr, envir = e)
            collect_prepared_timing_ms(
                spec$edi_setup_expr, spec$edi_procedure_expr, times = b_time, env = e
            )
        }, error = function(err) { cat("  EDI procedure error:", err$message, "\n"); list(median_ms = NA_real_, samples_ms = numeric(0)) })
    }
    no_can = is.null(spec$can_expr) || identical(spec$pkg, "None")
    timing_can = list(median_ms = NA_real_, samples_ms = numeric(0))
    if (!no_can) {
        timing_can = tryCatch({
            suppressPackageStartupMessages(library(spec$pkg, character.only = TRUE))
            eval(spec$can_expr, envir = e)  # validation / warm-up
            collect_timing_ms(spec$can_expr, times = b_time, env = e)
        }, error = function(err) { cat("  Canonical Error:", err$message, "\n"); list(median_ms = NA_real_, samples_ms = numeric(0)) })
    }
    data.table(
        Class = spec$name, Response = spec$response,
        EDI_Total_ms = timing_total$median_ms,
        EDI_Construction_ms = timing_construction$median_ms,
        EDI_Procedure_ms = timing_procedure$median_ms,
        Canonical_Pkg = spec$pkg, Canonical_Func = spec$func,
        Canonical_Time_ms = timing_can$median_ms,
        Speedup = if (!is.na(timing_can$median_ms) && !is.na(timing_procedure$median_ms) && timing_procedure$median_ms > 0) timing_can$median_ms / timing_procedure$median_ms else NA_real_,
        Timing_Pval = timing_ttest_pval(timing_procedure$samples_ms, timing_can$samples_ms),
        No_Canonical = no_can
    )
}

run_generic_table = function(specs, fixture_builder, label) {
    fixtures = list()
    out = list()
    for (i in seq_along(specs)) {
        spec = specs[[i]]
        fx = spec$fixture
        if (is.null(fixtures[[fx]])) {
            set.seed(seed_for_class(paste(label, fx)))
            fixtures[[fx]] = fixture_builder(fx)
        }
        out[[length(out) + 1L]] = run_one_generic(spec, fixtures[[fx]], label, i, length(specs))
    }
    rbindlist(out)
}

dt_proc = if (!BENCHMARK_TIMING) BENCHMARK_MERGED$dt_proc else if (run_benchmark_section("procedures")) run_generic_table(procedure_specs, function(fx) {
    switch(fx,
        continuous = build_procedure_fixture("continuous"),
        incidence = build_procedure_fixture("incidence"),
        incidence_bernoulli = build_procedure_fixture("incidence", design = "bernoulli"),
        survival = build_procedure_fixture("survival")
    )
}, "Procedure") else NULL
dt_design = if (!BENCHMARK_TIMING) BENCHMARK_MERGED$dt_design else if (run_benchmark_section("designs")) run_generic_table(design_specs, function(fx) build_design_fixture(), "Design") else NULL

# Same shape/colouring as the utility table (no optimizer-iteration columns).
build_generic_table_lines = function(dt_in, first_col_header) {
    dt_x = copy(dt_in)
    dt_x[, Speedup_Num := Speedup]
    # Sub-0.1x ratios (EDI slower by 10x+) keep two significant digits instead of rounding to "0x".
    dt_x[, Speedup := ifelse(!is.na(Speedup), paste0(ifelse(Speedup < 0.1, signif(Speedup, 2), round(Speedup, 2)), "x"), "NA")]
    dt_x[, EDI_Total_ms := format_ms(EDI_Total_ms)]
    dt_x[, EDI_Construction_ms := ifelse(is.na(EDI_Construction_ms), "—", format_ms(EDI_Construction_ms))]
    dt_x[, EDI_Procedure_ms := format_ms(EDI_Procedure_ms)]
    dt_x[, Canonical_Time_ms := format_ms(Canonical_Time_ms)]
    dt_x[, Timing_Row_Color := mapply(row_bg_color, Speedup_Num, Timing_Pval, No_Canonical, USE.NAMES = FALSE)]
    dt_x[, Timing_Pval_Stars := format_pval_stars(Timing_Pval)]
    dt_x[, Timing_Pval := format_pval(Timing_Pval)]
    rows = mapply(function(cls, resp, total, construction, procedure, pkg, func, can, speed, pval, stars, bg) {
        style = if (nzchar(bg)) paste0(" style=\"background-color: ", bg, ";\"") else ""
        paste0("    <tr", style, "><td>", cls, "</td><td>", resp, "</td><td>", total, "</td><td>", construction, "</td><td>", procedure, "</td><td>", pkg, "</td><td>", func, "</td><td>", can, "</td><td>", speed, "</td><td>", pval, "</td><td>", stars, "</td></tr>")
    }, dt_x$Class, dt_x$Response, dt_x$EDI_Total_ms, dt_x$EDI_Construction_ms, dt_x$EDI_Procedure_ms, dt_x$Canonical_Pkg, dt_x$Canonical_Func,
        dt_x$Canonical_Time_ms, dt_x$Speedup, dt_x$Timing_Pval, dt_x$Timing_Pval_Stars, dt_x$Timing_Row_Color,
        SIMPLIFY = TRUE, USE.NAMES = FALSE)
    c(
      "<table>",
      "  <thead>",
      paste0("    <tr><th>", first_col_header, "</th><th>Response</th><th>EDI Total (ms)</th><th>EDI Construction (ms)</th><th>EDI Procedure (ms)</th><th>Canonical Pkg</th><th>Canonical Func</th><th>Canonical Time (ms)</th><th>Speedup</th><th>Timing Pval</th><th></th></tr>"),
      "  </thead>",
      "  <tbody>",
      rows,
      "  </tbody>",
      "</table>"
    )
}

PROCEDURE_HEADER = if (run_benchmark_section("procedures")) c(
  "## Resampling-Based Inference Procedure Performance",
  "",
  "This table times complete inference **procedures** rather than single model fits: randomization-test p-values and randomization confidence intervals, nonparametric bootstrap confidence intervals, and exact 2x2 inference, each against the dedicated R package for that procedure (`ri2`, `coin`, `perm`, `boot`, `stats::fisher.test`).",
  paste0("**Data**: one completed `DesignFixediBCRD` design per response type with $N=", N_PROC, "$ subjects (", N_PROC_SURV, " for the Cox row), a balanced binary treatment and 4 standard-normal covariates, generated by the same `generate_data()` as the model-fit tables; the exact-CI row uses a `DesignFixedBernoulli` design because `InferenceIncidExactZhang` requires Bernoulli or matching designs. All resampling rows use $r=", R_PERMS, "$ randomizations or $B=", B_BOOT, "$ (OLS) / $B=", B_BOOT_GLM, "$ (logistic, Cox) bootstrap draws on both sides."),
  "**`[R6 ...]` rows** report `EDI Total (ms)`, `EDI Construction (ms)`, and `EDI Procedure (ms)`. Total preserves the public path (`InferenceXxx$new(des)` plus `compute_pval(procedure = edi_randomization())`, `compute_ci(procedure = edi_randomization())`, `compute_ci(procedure = edi_bootstrap())`, or `compute_ci(procedure = edi_exact())`); construction is measured separately. For procedure samples, the harness constructs a fresh configured inference object immediately before, but outside, each timed batch. This prevents a repeated call from becoming a cache hit without adding a benchmark-only public cache-reset API. `Speedup` and `Timing Pval` compare the procedure column with the canonical timing. Kernel rows have no R6 construction, so their construction cell is `—` and procedure equals total. The completed Design is built once outside every inference measurement. Canonical rows include their own model-frame/object construction (`conduct_ri()`, `oneway_test()`, `boot()`), so both sides pay comparable setup. Both sides run single-threaded (`num_cores = 1`); EDI's resampling methods can additionally fan out across cores, which is not exercised here.",
  "**`[kernel ...]` rows** call the exported C++ kernel directly on prebuilt matrices, including the permutation / bootstrap-index generation (`coin`, `ri2` and `boot` draw theirs inside the timed call too). `compute_simple_mean_diff_parallel_cpp` *is* the kernel `InferenceAllSimpleAverageDiff`'s randomization test runs on, so its `[kernel]` and `[R6]` rows bracket the R6 overhead. The two OLS kernels (`compute_ols_distr_parallel_cpp`, `compute_ols_bootstrap_parallel_cpp`) are compiled into the package but are **not currently called by any R6 class** (`InferenceContinOLS` resamples through the generic reused-worker path), so those rows show attainable rather than currently delivered speed; they are labelled accordingly.",
  "**Bootstrap CIs** are percentile intervals on both sides (`type = \"percentile\"` in EDI, `boot.ci(type = \"perc\")`). EDI's default `type = \"bca\"` additionally runs a full leave-one-out jackknife for the acceleration constant, which roughly doubles its cost at these sizes and has no `boot` counterpart without a user-supplied jackknife.",
  "**Randomization CIs** (test inversion by bisection over the sharp-null shift) have no canonical R implementation (`ri2`, `coin` and `perm` return p-values only), so those rows are light blue with EDI timed alone.",
  "**Exact 2x2 inference**: EDI implements Fisher's conditional exact test only. `InferenceIncidExactFisher` wraps `stats::fisher.test()` directly (its full-inference row is in the Wald table above); `InferenceIncidExactZhang` evaluates the same conditional p-value through EDI's own C++ kernel `zhang_exact_fisher_pval_cpp` (timed here against `fisher.test()`) and inverts it for its exact confidence interval, which is compared against `fisher.test()`'s conditional-MLE interval. EDI has **no unconditional exact test** (Barnard / Boschloo), so `Exact::exact.test()` is deliberately not timed: a comparison would be between different tests.",
  "**Not timed**: `zoib` (Bayesian zero-one-inflated beta via JAGS MCMC) in the model-fit tables, for the same like-for-like reason.",
  paste0("**Timing Note**: medians over ", B_TIME_PROC, " warmed runs (5 for the two randomization-CI rows) with the same adaptive batched `system.time` harness as the tables above; Welch t-test `Timing Pval` and row colouring as above."),
  "",
  build_generic_table_lines(dt_proc, "Procedure")
) else character(0)

DESIGN_HEADER = if (run_benchmark_section("designs")) c(
  "## Design Generation Performance",
  "",
  paste0("This table times the production of one complete treatment allocation for $N=", N_DESIGN, "$ subjects, from covariate ingestion to the assignment vector, against the dedicated randomization packages (`randomizr`, `nbpMatching`, `blockTools`, `carat`, `Minirand`). `EDI Total (ms)` is the public end-to-end path; `EDI Construction (ms)` is `Design$new()` plus fixed-design covariate ingestion (or only construction for the sequential design); `EDI Procedure (ms)` is assignment, including the 1000 sequential arrivals where applicable. `Speedup` and `Timing Pval` use procedure time. Canonical rows receive their covariate table or block ids prebuilt. Fixtures: two factor covariates (3 and 2 levels, i.e. 6 strata) for the blocking and Pocock-Simon rows, four standard-normal covariates for the matching rows."),
  "**Honest labelling**:",
  "*   `DesignFixedBlocking` derives the strata from the factor covariates itself and then **delegates the within-block draw to `randomizr::block_ra()`** whenever randomizr is installed, so that row measures EDI's strata construction and R6 overhead on top of the canonical draw.",
  "*   `DesignFixedBinaryMatch` computes Mahalanobis distances in-house and **delegates the optimal nonbipartite matching to `nbpMatching::nonbimatch()`**; the nbpMatching row drives the same optimal matcher directly (`gendistance` + `distancematrix` + `nonbimatch` + within-pair coin flips) and the blockTools row is its greedy (`optGreedy`) pairing alternative, so the two rows bracket EDI's overhead and the greedy-vs-optimal cost.",
  "*   `DesignSeqOneByOnePocockSimon` processes the 1000 arrivals one R6 method call at a time, the sequential-trial use case it exists for, while `carat::PocSimMIN()` receives the whole covariate table at once and runs the sequence in C++ and `Minirand` is an R loop. The imbalance criteria differ in detail (EDI's weighted marginal $G_k$ with `p_best = 0.8` vs carat's and Minirand's `Range` method at $p = 0.8$).",
  paste0("**Timing Note**: medians over ", B_TIME_PROC, " warmed runs; Welch t-test `Timing Pval` and row colouring as above."),
  "",
  build_generic_table_lines(dt_design, "Design")
) else character(0)

# ── Finalize
if (run_benchmark_section("models")) {
dt = rbindlist(results)
response_levels = c("all", "continuous", "incidence", "count", "proportion", "survival", "ordinal")
dt[, Response := factor(Response, levels = response_levels)]
setorder(dt, Response, Class)
dt[, Speedup_Num := Speedup]
dt[, Speedup := ifelse(!is.na(Speedup), paste0(round(Speedup, 2), "x"), "NA")]
dt[, EDI_Time_ms := format_ms(EDI_Time_ms)]
dt[, Canonical_Time_ms := format_ms(Canonical_Time_ms)]
dt[, Timing_Row_Color := mapply(row_bg_color, Speedup_Num, Timing_Pval, No_Canonical, USE.NAMES = FALSE)]
dt[, Timing_Pval_Stars := format_pval_stars(Timing_Pval)]
dt[, Timing_Pval := format_pval(Timing_Pval)]
dt[, EDI_Iterations := format_iters(EDI_Iterations)]
dt[, Canonical_Iterations := format_iters(Canonical_Iterations)]
dt[, Response := as.character(Response)]

table_lines = c(
  "<table>",
  "  <thead>",
  "    <tr><th>Class</th><th>Response</th><th>EDI Time (ms)</th><th>Canonical Pkg</th><th>Canonical Func</th><th>Canonical Time (ms)</th><th>Speedup</th><th>Timing Pval</th><th></th><th>EDI Iterations</th><th>Canonical Iterations</th></tr>",
  "  </thead>",
  "  <tbody>"
)
table_rows = mapply(function(cls, resp, edi, pkg, func, can, speed, pval, stars, bg, edi_it, can_it) {
  style = if (nzchar(bg)) paste0(" style=\"background-color: ", bg, ";\"") else ""
  paste0(
    "    <tr", style, "><td>", cls, "</td><td>", resp, "</td><td>", edi, "</td><td>", pkg,
    "</td><td>", func, "</td><td>", can, "</td><td>", speed, "</td><td>", pval, "</td><td>", stars, "</td><td>", edi_it, "</td><td>", can_it, "</td></tr>"
  )
}, dt$Class, dt$Response, dt$EDI_Time_ms, dt$Canonical_Pkg, dt$Canonical_Func,
dt$Canonical_Time_ms, dt$Speedup, dt$Timing_Pval, dt$Timing_Pval_Stars, dt$Timing_Row_Color, dt$EDI_Iterations, dt$Canonical_Iterations,
SIMPLIFY = TRUE, USE.NAMES = FALSE)
table_lines = c(table_lines, table_rows, "  </tbody>", "</table>")
} else {
  table_lines = character(0)
}

cmd_config = function(var) {
  out = tryCatch(
    system2(file.path(R.home("bin"), "R"), c("CMD", "config", var), stdout = TRUE, stderr = TRUE),
    error = function(e) character(0)
  )
  out = out[nzchar(out)]
  if (length(out) == 0L || any(grepl("^ERROR:", out))) "unavailable" else paste(out, collapse = " ")
}

env_flag = function(var, default) {
  val = Sys.getenv(var, unset = NA_character_)
  if (is.na(val) || !nzchar(val)) default else val
}

benchmark_edi_sha256_file = function(path) {
  if (length(path) != 1L || is.na(path) || !file.exists(path) || dir.exists(path)) {
    return("<unavailable>")
  }
  commands = list(
    list(command = Sys.which("sha256sum"), args = character()),
    list(command = Sys.which("shasum"), args = "-a 256"),
    list(command = Sys.which("openssl"), args = c("dgst", "-sha256")),
    list(command = Sys.which("certutil"), args = c("-hashfile", shQuote(path), "SHA256"))
  )
  for (entry in commands) {
    if (!nzchar(entry$command)) next
    args = c(entry$args, if (!identical(entry$command, Sys.which("certutil"))) shQuote(path))
    output = tryCatch(suppressWarnings(system2(entry$command, args, stdout = TRUE, stderr = FALSE)),
                      error = function(e) character())
    status = attr(output, "status")
    if (!length(output) || (!is.null(status) && !identical(as.integer(status), 0L))) next
    hashes = tolower(unlist(regmatches(output, gregexpr("[[:xdigit:]]{64}", output, perl = TRUE)),
                            use.names = FALSE))
    if (length(hashes)) return(hashes[[1L]])
  }
  "<unavailable>"
}

benchmark_edi_r_layer_identity = function(namespace_path = tryCatch(
  getNamespaceInfo(asNamespace("EDI"), "path"), error = function(e) "<unavailable>")) {
  unavailable = list(path = "<unavailable>", file_count = NA_integer_,
                     manifest_sha256 = "<unavailable>")
  if (!is.character(namespace_path) || length(namespace_path) != 1L || is.na(namespace_path) ||
      identical(namespace_path, "<unavailable>") || !dir.exists(namespace_path)) return(unavailable)
  namespace_path = tryCatch(normalizePath(namespace_path, winslash = "/", mustWork = TRUE),
                            error = function(e) NA_character_)
  if (is.na(namespace_path)) return(unavailable)
  r_path = file.path(namespace_path, "R")
  if (!dir.exists(r_path)) return(unavailable)
  r_path = tryCatch(normalizePath(r_path, winslash = "/", mustWork = TRUE),
                    error = function(e) NA_character_)
  if (is.na(r_path)) return(unavailable)
  relative_paths = sort(list.files(r_path, all.files = TRUE, recursive = TRUE,
                                  full.names = FALSE, include.dirs = FALSE))
  if (!length(relative_paths)) return(unavailable)
  full_paths = file.path(r_path, relative_paths)
  info = file.info(full_paths)
  if (anyNA(info$isdir) || any(info$isdir) || any(!file.exists(full_paths))) return(unavailable)
  normalized_paths = tryCatch(normalizePath(full_paths, winslash = "/", mustWork = TRUE),
                              error = function(e) character())
  prefix = paste0(r_path, "/")
  if (length(normalized_paths) != length(full_paths) || any(!startsWith(normalized_paths, prefix))) {
    return(unavailable)
  }
  hashes = vapply(full_paths, benchmark_edi_sha256_file, character(1L), USE.NAMES = FALSE)
  if (any(!grepl("^[[:xdigit:]]{64}$", hashes))) return(unavailable)
  manifest = tempfile("edi-model-fit-r-layer-manifest-")
  on.exit(unlink(manifest), add = TRUE)
  writeLines(paste(relative_paths, tolower(hashes), sep = "\t"), manifest, useBytes = TRUE)
  digest = benchmark_edi_sha256_file(manifest)
  if (!grepl("^[[:xdigit:]]{64}$", digest)) return(unavailable)
  list(path = namespace_path, file_count = length(relative_paths), manifest_sha256 = tolower(digest))
}

benchmark_edi_r_layer_report_lines = function(identity) {
  c(
    paste0("*   **EDI R namespace path:** `", identity$path, "`"),
    paste0("*   **EDI R namespace file count:** `", identity$file_count, "`"),
    paste0("*   **EDI R namespace payload SHA-256:** `", identity$manifest_sha256, "`")
  )
}
benchmark_edi_r_layer = benchmark_edi_r_layer_identity()

compile_context_lines = function() {
  if (exists("edi_build_info_cpp", mode = "function")) {
    info = tryCatch(edi_build_info_cpp(), error = function(e) NULL)
    if (!is.null(info)) {
      so_path = file.path(system.file("libs", package = "EDI"), paste0("EDI", .Platform$dynlib.ext))
      so_info = if (file.exists(so_path)) file.info(so_path) else NULL
      return(c(
        "## Compilation Context",
        "",
        "These rows are read from build metadata compiled into the loaded `EDI` shared object via `edi_build_info_cpp()`.",
        "",
        "**Compilation warning:** EDI model-fit timings are sensitive to the compiler flags used to build the loaded `EDI.so`. If EDI is compiled without the proper optimized flags, or with flags that are known to degrade these kernels such as problematic LTO builds, the benchmark can show substantial performance regressions that reflect the binary build rather than the modeling algorithms.",
        "",
        "**Default install vs. this build:** every standard install of EDI (CRAN, R-universe, or GitHub source) uses the portable build (`EDI_PORTABLE=1`, no `-march=native`/`-mtune=native` or `-O3` override), so results match across platforms. The timings below come from the build listed in this section; when it shows `EDI_PORTABLE=0`, they are from the opt-in tuned build described in the README's \"Tuning Local Builds\" section, and a default install may run slower. When it shows `EDI_PORTABLE=1` but the R `CXX20FLAGS` listed here include `-O3` or `-march=native`, R itself was built with those flags and EDI compiles with them, so these timings can also beat a default install (see the README's \"Tuning Local Builds\" section, which covers rebuilding R).",
        "",
        paste0("*   **EDI shared object:** `", so_path, "`"),
        paste0("*   **EDI shared object mtime:** `", if (!is.null(so_info)) format(so_info$mtime) else "unknown", "`"),
        benchmark_edi_r_layer_report_lines(benchmark_edi_r_layer),
        paste0("*   **Capture method:** `", info$capture_method, "`"),
        paste0("*   **Build timestamp:** `", info$build_timestamp, "`"),
        paste0("*   **Build host:** `", info$build_host, "`"),
        paste0("*   **R version at build:** `", info$r_version, "`"),
        paste0("*   **R `CXX20` at build:** `", info$r_cxx20, "`"),
        paste0("*   **R `CXX20STD` at build:** `", info$r_cxx20std, "`"),
        paste0("*   **R `CXX20FLAGS` at build:** `", info$r_cxx20flags, "`"),
        paste0("*   **R `SHLIB_OPENMP_CXXFLAGS` at build:** `", info$r_shlib_openmp_cxxflags, "`"),
        paste0("*   **Build env at build:** `EDI_PORTABLE=", info$env_edi_portable,
               "`, `EDI_DISABLE_VECTORIZATION=", info$env_edi_disable_vectorization,
               "`, `EDI_NATIVE_SPEED=", info$env_edi_native_speed,
               "`, `EDI_NATIVE_LTO=", info$env_edi_native_lto, "`"),
        paste0("*   **Package `PKG_CPPFLAGS` at build:** `", info$pkg_cppflags, "`"),
        paste0("*   **Package `PKG_CXXFLAGS` at build:** `", info$pkg_cxxflags, "`"),
        paste0("*   **Package `PKG_LIBS` at build:** `", info$pkg_libs, "`"),
        paste0("*   **Compiler reported by binary:** `", info$compiler, "`"),
        paste0("*   **Compiler optimization macro enabled:** `", info$compiler_optimize_macro, "`"),
        paste0("*   **Compiler fast-math macro enabled:** `", info$compiler_fast_math_macro, "`"),
        paste0("*   **Eigen vectorization disabled macro enabled:** `", info$eigen_dont_vectorize_macro, "`"),
        ""
      ))
    }
  }

  edi_portable = env_flag("EDI_PORTABLE", "0")
  edi_disable_vectorization = env_flag("EDI_DISABLE_VECTORIZATION", "0")
  edi_native_speed = env_flag("EDI_NATIVE_SPEED", "1")
  edi_native_lto = env_flag("EDI_NATIVE_LTO", "0")

  pkg_cppflags = "-I../inst/include"
  pkg_cxxflags = "$(SHLIB_OPENMP_CXXFLAGS) -DNDEBUG -DEIGEN_NO_DEBUG -Wno-ignored-attributes"
  pkg_libs = "$(SHLIB_OPENMP_CXXFLAGS) $(LAPACK_LIBS) $(BLAS_LIBS) $(FLIBS) -ltbb12 -fstack-protector"

  if (identical(edi_portable, "0")) {
    pkg_cxxflags = paste(pkg_cxxflags, "-march=native -mtune=native")
  }
  if (identical(edi_disable_vectorization, "1")) {
    pkg_cppflags = paste(pkg_cppflags, "-DEIGEN_DONT_VECTORIZE -DEIGEN_UNALIGNED_VECTORIZE=0")
    pkg_cxxflags = paste(pkg_cxxflags, "-fno-tree-vectorize")
  }
  if (identical(edi_native_speed, "1")) {
    pkg_cxxflags = paste(pkg_cxxflags, "override CXXFLAGS+=-O3")
  }
  if (identical(edi_native_lto, "1")) {
    pkg_cxxflags = paste(pkg_cxxflags, "-flto")
    pkg_libs = paste(pkg_libs, "-flto")
  } else {
    pkg_cxxflags = paste(pkg_cxxflags, "-fno-lto")
  }

  c(
    "## Compilation Context",
    "",
    "The installed EDI package does not expose compiled-in build metadata via `edi_build_info_cpp()`. These rows therefore record only the current toolchain and `EDI/src/Makevars`-derived context visible to the benchmark process; they are not proof of the flags used to build the loaded `EDI.so`.",
    "",
    "**Compilation warning:** EDI model-fit timings are sensitive to the compiler flags used to build the loaded `EDI.so`. If EDI is compiled without the proper optimized flags, or with flags that are known to degrade these kernels such as problematic LTO builds, the benchmark can show substantial performance regressions that reflect the binary build rather than the modeling algorithms.",
    "",
    "**Default install vs. this build:** every standard install of EDI (CRAN, R-universe, or GitHub source) uses the portable build (`EDI_PORTABLE=1`, no `-march=native`/`-mtune=native` or `-O3` override), so results match across platforms. The timings below come from the build listed in this section; when it shows `EDI_PORTABLE=0`, they are from the opt-in tuned build described in the README's \"Tuning Local Builds\" section, and a default install may run slower. When it shows `EDI_PORTABLE=1` but the R `CXX20FLAGS` listed here include `-O3` or `-march=native`, R itself was built with those flags and EDI compiles with them, so these timings can also beat a default install (see the README's \"Tuning Local Builds\" section, which covers rebuilding R).",
    "",
    paste0("*   **EDI library path:** `", system.file(package = "EDI"), "`"),
    benchmark_edi_r_layer_report_lines(benchmark_edi_r_layer),
    paste0("*   **R version:** `", R.version.string, "`"),
    paste0("*   **R `CXX20`:** `", cmd_config("CXX20"), "`"),
    paste0("*   **R `CXX20STD`:** `", cmd_config("CXX20STD"), "`"),
    paste0("*   **R `CXX20FLAGS`:** `", cmd_config("CXX20FLAGS"), "`"),
    paste0("*   **R `SHLIB_OPENMP_CXXFLAGS`:** `", cmd_config("SHLIB_OPENMP_CXXFLAGS"), "`"),
    paste0("*   **Build env:** `EDI_PORTABLE=", edi_portable,
           "`, `EDI_DISABLE_VECTORIZATION=", edi_disable_vectorization,
           "`, `EDI_NATIVE_SPEED=", edi_native_speed,
           "`, `EDI_NATIVE_LTO=", edi_native_lto, "`"),
    paste0("*   **Effective package `PKG_CPPFLAGS`:** `", pkg_cppflags, "`"),
    paste0("*   **Effective package `PKG_CXXFLAGS`:** `", pkg_cxxflags, "`"),
    paste0("*   **Effective package `PKG_LIBS`:** `", pkg_libs, "`"),
    ""
  )
}

# The report's compilation context describes the EDI the rows were timed on: in
# --from-results mode, the newest saved run's (rows carried over from earlier nights
# were timed on that night's build of the same configuration).
benchmark_compile_context = if (BENCHMARK_TIMING) compile_context_lines() else BENCHMARK_MERGED$compile_context

if (BENCHMARK_TIMING && !is.null(BENCHMARK_SAVE_RESULTS)) {
  saveRDS(list(sections = BENCHMARK_SECTIONS, shard = BENCHMARK_SHARD, families = BENCHMARK_FAMILIES,
               commit = benchmark_git_commit(),
               results = results, wald_results = wald_results, utility_results = utility_results,
               dt_proc = dt_proc, dt_design = dt_design,
               compile_context = benchmark_compile_context, generated = Sys.time()),
          BENCHMARK_SAVE_RESULTS)
  cat("Saved this run's benchmark rows to ", BENCHMARK_SAVE_RESULTS, "\n", sep = "")
}

edi_version = as.character(utils::packageVersion("EDI"))

# Which commit and night timed each part of an assembled report. The nightly CI
# retimes a part only when code it depends on changed (or its rows are two weeks
# old), and reuses the part's saved rows otherwise, so the parts can come from
# different commits; this says so at the top of the report.
benchmark_provenance_lines = function(prov, current) {
  short = function(x) ifelse(is.na(x), "unknown", substr(x, 1L, 12L))
  carried = is.na(prov$commit) | is.na(current) | prov$commit != current
  head_line = if (!is.na(current) && !any(carried)) {
    sprintf("_Every part below was timed at commit `%s`._", short(current))
  } else {
    paste0("_**This report combines timings from different runs.** Each part (a section, or one response family ",
           "of the models and Wald sections) is retimed only when code it depends on has changed since it was last ",
           "timed, or when its timings are two weeks old; every other part is carried over unchanged from the run ",
           "that last timed it. ", if (is.na(current)) "" else sprintf("This report was assembled at commit `%s`. ", short(current)),
           "Rows from different parts can differ by runner-to-runner noise as well as by code._")
  }
  # A list, not a table: commonmark here renders no pipe tables, and every <table> gets the row-color legend.
  c(head_line, "",
    sprintf("*   **%s**: %s, timed at commit `%s` (%s)", prov$part, ifelse(carried, "carried over", "retimed in this run"),
            short(prov$commit), ifelse(is.na(prov$timed), "time unknown", prov$timed)),
    "")
}

report = c(
  paste0("# EDI v", edi_version, " Exhaustive C++ Model Fit Benchmarks"),
  "",
  paste0("_Generated: ", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"), "_"),
  "",
  paste0("_Selected sections: ", paste(BENCHMARK_SECTIONS, collapse = ", "), "_"),
  "",
  if (BENCHMARK_SHARD[["n"]] > 1L) c(sprintf("_Shard %d of %d of the %s rows; the other sections run in full._",
                                          BENCHMARK_SHARD[["k"]], BENCHMARK_SHARD[["n"]],
                                          paste(BENCHMARK_SHARDED_SECTIONS, collapse = " and ")), ""),
  if (BENCHMARK_TIMING && !setequal(BENCHMARK_FAMILIES, BENCHMARK_FAMILY_NAMES))
    c(sprintf("_Response families of the %s rows: %s; the other sections run in full._",
              paste(BENCHMARK_FAMILY_SECTIONS, collapse = " and "), paste(BENCHMARK_FAMILIES, collapse = ", ")), ""),
  if (!BENCHMARK_TIMING) benchmark_provenance_lines(BENCHMARK_MERGED$provenance, benchmark_git_commit()),
  "This report compares the performance of EDI's Rcpp-optimized model fitting paths against **low-level** canonical R implementations (e.g., `glm.fit`, `lm.fit`, `coxph.fit`) where possible.",
  "",
  benchmark_compile_context,
  "## Benchmark Dataset Specification",
  "",
  "All benchmarks were performed on a synthetic clinical-trial-scale dataset generated for each response type. The data generation process ensures numerical stability and fair solver comparison by using the following parameters:",
  "",
  "*   **Sample Size ($N$):** 1,000 subjects for most models; 500 subjects for survival models. Exact and trend tests may use smaller scaled samples (N=100-500) as noted in the results.",
  "*   **Predictors ($p$):** 5 total predictors, including a global intercept, a balanced binary treatment assignment from fixed `iBCRD`, and 4 continuous covariates ($X \\sim \\text{Normal}(0, 1)$).",
  "*   **Effect Sizes:** Covariate coefficients are sampled from $\\text{Normal}(0, 0.5)$. The treatment coefficient is set to 0.5 in the linear predictor so the benchmarked treatment effect is meaningfully separated from zero.",
  "*   **EDI Design Template:** EDI benchmark objects are instantiated on a fixed `iBCRD` design.",
  "*   **Response Generation:**",
  "    *   **Continuous:** Linear model with additive $\\text{Normal}(0, 0.5)$ noise.",
  "    *   **Incidence:** Binary outcomes via a Logistic link.",
  "    *   **Count:** Integer outcomes via Poisson or Negative Binomial distributions with an exponential link.",
  "    *   **Proportion:** Continuous outcomes in $(0, 1)$ via a Beta distribution with a logit link.",
  "    *   **Survival:** Exponentially distributed event times with approximately 20% random censoring.",
  "    *   **Ordinal:** 3-level categorical outcomes generated from the same ordinal construction used elsewhere in the benchmark suite.",
  "*   **Stratified Cox Exception:** For `InferenceSurvivalStratCoxPHRegr`, the benchmark injects low-cardinality covariates before outcome generation so the row exercises a genuinely stratified Cox fit rather than the unstratified fallback.",
  "",
  "## Methodology",
  "",
  "*   **Bare Metal EDI Timing:** EDI rows call the exported C++ functions directly (e.g., `fast_logistic_regression_cpp`, `fast_ordinal_regression_cpp`) with all design matrices and fixed inputs pre-built outside the timed region. There is no R6 object instantiation, no cached state management, no warm start storage, and no standard error computation in the timed region — only the raw numerical solver.",
  "*   **Apples-to-Apples Canonical Timing:** Canonical R timings likewise call the lowest-level publicly exposed interfaces (e.g., `glm.fit`, `lm.fit`, `coxph.fit`) with pre-built design matrices. If a canonical package exposes no low-level function, the formula-based API is used instead.",
  "*   **Low-Level Comparison:** Both EDI and canonical timings are measured on pre-built numeric matrices, removing formula parsing, model-frame construction, and R6/S3/S4 dispatch overhead from the timed region wherever the API permits.",
  "*   **Limitation:** Some canonical comparators only expose formula-based APIs. Those rows remain included but their canonical timings carry formula/model-frame overhead not present in the EDI bare-metal timing.",
  paste0("*   **Averaging:** All timings are medians over ", B_TIME, " cold estimate-only timing samples measured with adaptive batched `system.time`; paths below ", FAST_PATH_THRESHOLD_MS, " ms use `microbenchmark(times = ", FAST_PATH_MICROBENCH_REPS, ")` instead."),
  "*   **Timing P-Value:** `Timing Pval` reports a Welch two-sample t-test comparing the EDI and canonical timing replicate distributions for each row. The unlabeled final column marks thresholds with `***` for p < 0.001, `**` for p < 0.01, and `*` for p < 0.05.",
  "*   **Row Highlighting:** Light green rows indicate `Speedup > 1` and `Timing Pval < 0.05`; light red rows indicate significant `Speedup < 1`; light grey rows indicate `NA` timing comparisons from a failed fit; light blue rows are estimators with no canonical R implementation at all (only EDI is timed, `Canonical Time`/`Speedup`/`Timing Pval` are `NA` by design).",
  "*   **Constraints**: Most matched-pair/KK and highly custom paths are excluded as per user request. The exceptions are the custom-data rows below: the two KK combined matched+reservoir joint-likelihood estimators remain light blue (no canonical R implementation at all — see `package_metadata/python_bindings_package_spec.md` for the baseline-gap analysis), while the matched-pair random-intercept GLMM family, Weibull lognormal frailty, zero-one-inflated beta and interval-censored Weibull AFT rows carry real canonical comparators since 2026-10-07 (`lme4`/`glmmTMB`/`ordinal::clmm`, `parfm`, `gamlss(BEINF)`, `survreg(interval2)`/`icenReg::ic_par`). `lme4::glmer(nAGQ = 20)` and `ordinal::clmm(nAGQ = 20)` match EDI's 20-node Gauss-Hermite marginal likelihood; `glmmTMB` is Laplace-only; `lmer` uses ML (`REML = FALSE`) like EDI. `parfm` fits the proportional-hazards parameterization of the same Weibull lognormal-frailty model (equivalent to EDI's AFT-scale Normal random intercept up to reparameterization) and takes ~25 s per fit, so its rows use 5 timing replicates. `zoib` (Bayesian MCMC) is deliberately not timed against EDI's ML fit.",
  "*   **Repeated classes**: a class may appear more than once when it is timed against several comparators (e.g. `InferenceContinRobustRegr` vs `MASS::rlm` and `robustbase::lmrob.fit`; the GLMM rows vs `lme4` and `glmmTMB`); such rows share one dataset and re-time the same EDI kernel.",
  "*   **Weibull design matrix**: the Weibull AFT rows pass `[1, treatment, covariates]` (with intercept) to `fast_weibull_regression_general_cpp`, the layout `InferenceSurvivalWeibullRegr` builds internally, under which the kernel reproduces `survreg()`'s coefficients and log-likelihood exactly. Reports generated before 2026-10-07 omitted the intercept on the EDI side of that row.",
  "",
  if (run_benchmark_section("models")) c("## Results", "", table_lines) else character(0)
)
METHODOLOGY_BLOCK = c(
  "## Garbage Collection and Cache Management",
  "",
  "To ensure that the benchmark results are highly precise, reproducible, and represent the actual computation speed of the numerical solvers, the benchmarking harness uses the following garbage collection and cache management strategies:",
  "",
  "### 1. Garbage Collection (GC) Filtering",
  "Garbage collection cycles run automatically by the R interpreter and can introduce significant, arbitrary pauses that skew timing measurements. To isolate the execution time of the code from R's GC overhead:",
  "* **GC Disabling**: We disable R's memory stress-testing mode using `gctorture(FALSE)` before running timing loops.",
  "* **Proactive Compaction**: In the `system.time()` path, we invoke `gc(verbose = FALSE)` immediately before timing each replicate. This starts the timer on a clean, compacted heap, minimizing the likelihood of triggering an automatic garbage collection cycle mid-replicate.",
  "* **Automatic Filtering**: In the microbenchmarking path, we utilize the `bench::mark()` engine with the `filter_gc = TRUE` parameter, which automatically tracks and discards timing iterations during which a garbage collection event occurred.",
  "",
  "### 2. Cold-Start Guarantee for EDI and Symmetric Warm-Up for Both Sides",
  "Both EDI and canonical timing expressions receive a single **validation/warm-up call** executed once before the calibration loop begins. This puts the machine code and working data into the instruction and data caches in the same warmed state for both sides, so the official timed replicates start on equal footing.",
  "",
  "EDI timings call exported C++ functions directly — no R6 objects are instantiated during benchmarking. As a result, **no R6 result caches exist to manage**. Each call to the C++ solver (e.g. `fast_logistic_regression_cpp`, `fast_ordinal_regression_cpp`) starts from a freshly zero-initialized parameter vector (or a model-specific data-driven initialization when `smart_cold_start = TRUE`). No prior-fit results are carried across timing repetitions, so every replication is a genuine cold start for the numerical optimizer."
)

demote_markdown_headings = function(lines) {
  sub("^(#{2,5})([[:space:]])", "\\1#\\2", lines)
}

python_benchmark_markdown_lines = function(path = c("package_metadata/benchmark_model_fits_python.html",
                                                    "../python/benchmark/benchmark_model_fits_python.html")) {
  # The Python report is generated into python/benchmark/ (one level above
  # R/); a package_metadata copy is optional. Use the first candidate that
  # exists so the markdown's Python section never silently drops out.
  existing = path[file.exists(path)]
  if (length(existing) == 0L) {
    return(c(
      "## Python Benchmarks",
      "",
      paste0("_Python benchmark artifact not found: `", paste(path, collapse = "`, `"), "`._")
    ))
  }
  path = existing[1]

  html = readLines(path, warn = FALSE)
  body_start = grep("<body>", html, fixed = TRUE)
  body_end = grep("</body>", html, fixed = TRUE)
  if (length(body_start) == 0L || length(body_end) == 0L || body_start[1] >= body_end[1]) {
    return(c(
      "## Python Benchmarks",
      "",
      paste0("_Could not parse Python benchmark body from `", path, "`._")
    ))
  }

  body = html[(body_start[1] + 1L):(body_end[1] - 1L)]
  body = body[!grepl("^<nav>", body)]
  body = sub("^<h1>.*</h1>$", "## Python Benchmarks", body)
  body = sub("^<p><em>Generated: ([^<]+)</em></p>$", "_Generated: \\1_", body)
  body = gsub("^<h2([^>]*)>(.*)</h2>$", "### \\2", body)
  body = gsub("<sup>2</sup>", "^2", body, fixed = TRUE)
  c(body, "", paste0("_Source: `", path, "`._"))
}

r_benchmark_lines = c(
  "## R Benchmarks",
  "",
  demote_markdown_headings(c(report[-1], "", WALD_HEADER, "", METHODOLOGY_BLOCK, "", UTILITY_HEADER, "", PROCEDURE_HEADER, "", DESIGN_HEADER))
)

combined_report_lines = c(
  paste0("# EDI v", edi_version, " Exhaustive C++ Model Fit Benchmarks"),
  "",
  "This report is the canonical benchmark artifact for both R and Python bindings. The R section is generated by `benchmark/benchmark_model_fits.R`; the Python section is copied from `python/benchmark/benchmark_model_fits_python.html` so the markdown remains the single source of truth for side-by-side review.",
  "",
  r_benchmark_lines,
  "",
  python_benchmark_markdown_lines(),
  "",
  STYLE_BLOCK
)

writeLines(combined_report_lines, "package_metadata/benchmark_model_fits.md")

# ── HTML export ──────────────────────────────────────────────────────────
# Styled to match python/benchmark/benchmark_model_fits_python.html exactly
# (same CSS, same font stack, same light/dark handling, same nav bar) so the
# two reports read as one consistent family rather than one being a generic
# markdown-preview export and the other a hand-built page. Reuses the exact
# same markdown content already assembled for the .md above (not STYLE_BLOCK,
# which is a markdown-preview-tool width constraint irrelevant to a real
# HTML page) — commonmark passes the report's raw HTML <table> blocks
# through untouched while converting the surrounding markdown (headers,
# bold, lists) to HTML, so this is not a second, independently-maintained
# copy of the report content.
if (requireNamespace("commonmark", quietly = TRUE)) {
  md_body = paste(c(report, "", WALD_HEADER, "", METHODOLOGY_BLOCK, "", UTILITY_HEADER, "", PROCEDURE_HEADER, "", DESIGN_HEADER), collapse = "\n")
  body_html = commonmark::markdown_html(md_body)
  body_html = gsub("<h2>Results</h2>", '<h2 id="results">Results</h2>', body_html, fixed = TRUE)
  body_html = gsub("<h2>Wald Test Performance (Full Inference)</h2>", '<h2 id="wald">Wald Test Performance (Full Inference)</h2>', body_html, fixed = TRUE)
  body_html = gsub("<h2>Utility / Math Kernel Performance</h2>", '<h2 id="utility">Utility / Math Kernel Performance</h2>', body_html, fixed = TRUE)
  body_html = gsub("<h2>Resampling-Based Inference Procedure Performance</h2>", '<h2 id="procedures">Resampling-Based Inference Procedure Performance</h2>', body_html, fixed = TRUE)
  body_html = gsub("<h2>Design Generation Performance</h2>", '<h2 id="designs">Design Generation Performance</h2>', body_html, fixed = TRUE)
  legend_html = paste(
    '<p class="legend">',
    '<span style="background:#d9fdd3"></span>EDI faster, significant &nbsp;',
    '<span style="background:#ffd6d6"></span>EDI slower, significant &nbsp;',
    '<span style="background:#eceff1"></span>NA timing comparison &nbsp;',
    '<span style="background:#cfe2ff"></span>no canonical R implementation',
    "</p>",
    sep = "\n"
  )
  body_html = gsub("<table>", paste0(legend_html, "\n<table>"), body_html, fixed = TRUE)
  # Nav bar goes below the title + generated-timestamp line (matching
  # benchmark_model_fits_python.html's layout exactly), not above it.
  nav_block = paste(
    '<nav><a href="#results">Results</a><a href="#wald">Wald (full inference)</a><a href="#utility">Utility / math kernels</a><a href="#procedures">Inference procedures</a><a href="#designs">Design generation</a></nav>',
    '<p>R analog of <a href="https://kapelner.github.io/EDI/benchmarks/python/">the Python benchmark report</a> (published by the same nightly run) — the first three tables share its table shape and three-color row coding; the inference-procedure and design-generation tables are R-only.</p>',
    sep = "\n"
  )
  body_html = sub("(<h1>[^<]*</h1>\n<p><em>Generated:[^<]*</em></p>\n)", paste0("\\1", nav_block, "\n"), body_html)

  html_doc = c(
    "<!doctype html>",
    '<html><head><meta charset="utf-8">',
    paste0("<title>EDI v", edi_version, " R Baseline Benchmarks</title>"),
    "<style>",
    ":root { color-scheme: light dark; }",
    "body { font-family: -apple-system, Segoe UI, Helvetica, Arial, sans-serif; max-width: 1200px; margin: 2rem auto; padding: 0 1rem; line-height: 1.5; }",
    "@media (prefers-color-scheme: dark) {",
    "  body { background: #0d1117; color: #e6edf3; }",
    "  a { color: #2f81f7; }",
    "  table, th, td { border-color: #30363d !important; }",
    "  code { background: #161b22; }",
    "}",
    "@media (prefers-color-scheme: light) {",
    "  body { background: #ffffff; color: #24292f; }",
    "  code { background: #f6f8fa; }",
    "}",
    "table { border-collapse: collapse; width: 100%; margin: 1rem 0; }",
    "th, td { border: 1px solid #d0d7de; padding: 4px 8px; text-align: left; font-size: 0.9rem; }",
    "th { background: rgba(127,127,127,0.15); }",
    "td:nth-child(8), th:nth-child(8) { white-space: nowrap; }",
    "tr[style] td { color: #111; }",
    "code { padding: 1px 4px; border-radius: 4px; }",
    ".legend span { display: inline-block; width: 1em; height: 1em; margin-right: 0.4em; vertical-align: middle; border: 1px solid #8888; }",
    "nav a { margin-right: 1rem; }",
    "</style>",
    "</head><body>",
    body_html,
    "</body></html>"
  )
  writeLines(html_doc, "package_metadata/benchmark_model_fits_R.html")
} else {
  cat("NOTE: commonmark package not installed; skipped regenerating package_metadata/benchmark_model_fits_R.html (benchmark_model_fits.md was still written normally).\n")
}

cat("Benchmark complete.\n")
