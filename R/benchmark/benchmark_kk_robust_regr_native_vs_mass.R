# Benchmark for KK robust-regression classes: EDI's native fit (fast_robust_regression_cpp) against
# MASS::rlm called directly on the same matched-pair-difference and reservoir component designs.
# (The classes' own MASS::rlm engine was removed by DECISION-v1.1.0-TODO-321; the comparison now
# calls MASS directly instead of going through EDI.)
library(EDI)

make_kk_robust_design <- function(n_pairs, n_single, seed = 20260729) {
	set.seed(seed)
	n <- 2L * n_pairs + n_single
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	for (i in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
	}
	des$.__enclos_env__$private$m <- c(rep(seq_len(n_pairs), each = 2L), rep(0L, n_single))
	priv <- des$.__enclos_env__$private
	eta <- 0.4 - 0.5 * priv$w + 0.3 * priv$X[, 1] - 0.2 * priv$X[, 2]
	des$add_all_subject_responses(eta + rt(n, df = 4) * 0.5)
	des
}

bench_one <- function(n_pairs, n_single, reps = 10L, class_name = "InferenceContinKKRobustRegrOneLik") {
	des <- make_kk_robust_design(n_pairs, n_single)
	p <- get(class_name)$new(des, method = "M", verbose = FALSE)$.__enclos_env__$private
	p$compute_basic_match_data()
	KK <- p$cached_values$KKstats
	Xm <- cbind(1, as.matrix(KK$X_matched_diffs)); ym <- KK$y_matched_diffs
	Xr <- cbind(1, KK$w_reservoir, as.matrix(KK$X_reservoir)); yr <- KK$y_reservoir
	t_mass <- system.time(for (i in seq_len(reps)) {
		MASS::rlm(x = Xm, y = ym, method = "M", psi = MASS::psi.huber, maxit = 100L, acc = 1e-4)
		MASS::rlm(x = Xr, y = yr, method = "M", psi = MASS::psi.huber, maxit = 100L, acc = 1e-4)
	})[["elapsed"]]
	t_cpp <- system.time(for (i in seq_len(reps)) {
		inf <- get(class_name)$new(des, method = "M", verbose = FALSE)
		inf$compute_estimate()
	})[["elapsed"]]
	data.frame(class = class_name, n = 2L * n_pairs + n_single, reps = reps,
		mass_rlm_sec = t_mass, fast_robust_regression_cpp_sec = t_cpp, speedup = t_mass / t_cpp)
}

results <- do.call(rbind, c(
	lapply(list(c(10L, 5L), c(40L, 20L), c(200L, 100L)), function(ns) bench_one(ns[1], ns[2], class_name = "InferenceContinKKRobustRegrOneLik")),
	lapply(list(c(10L, 5L), c(40L, 20L), c(200L, 100L)), function(ns) bench_one(ns[1], ns[2], class_name = "InferenceContinKKRobustRegrIVWC"))
))
print(results, row.names = FALSE)
