# v1.0.6-TODO-15: the Rcpp robust-regression path of the KK robust-regression
# classes must reproduce MASS::rlm for method = "M", across seeds rather than
# on one lucky seed.
#
# Before the fix the C++ kernel fixed the MAD scale at the OLS residuals while
# rlm re-estimates it every IRLS iteration (a different estimator: the gap stayed
# at ~1e-2 even with both paths run to acc = 1e-10), its SE lacked
# summary.rlm's kappa correction (so the IVWC inverse-variance weights differed),
# and the default iteration cap (10-15) was below what rlm needed (up to 26), so
# the rlm path returned NA on some seeds while the C++ path returned a value.
#
# The two paths now run the same algorithm (same OLS start, same per-iteration
# MAD scale, same relative-residual-change stopping rule at the same acc), so
# they stop on the same iteration and differ only by floating-point roundoff in
# the weighted least-squares solve (LDLT vs QR), ~1e-15. Stopping one iteration
# apart would move the estimate by roughly acc = 1e-4 times its scale, so the
# 1e-6 tolerance below catches any algorithmic divergence while leaving many
# orders of magnitude for roundoff.

make_kk_robust_sweep_design <- function(seed, n_pairs = 40L, n_single = 20L) {
	set.seed(seed)
	n <- 2L * n_pairs + n_single
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	for (i in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
	}
	priv <- des$.__enclos_env__$private
	priv$m <- c(rep(seq_len(n_pairs), each = 2L), rep(0L, n_single))
	# a KK match is one treated and one control subject
	priv$w[seq(2L, 2L * n_pairs, 2L)] <- 1 - priv$w[seq(1L, 2L * n_pairs, 2L)]
	w <- priv$w
	X <- as.data.frame(priv$X)
	y <- 0.4 - 0.5 * w + 0.3 * X[[1]] - 0.2 * X[[2]] + rt(n, df = 4) * 0.5
	y[1:3] <- y[1:3] + 15
	des$add_all_subject_responses(y)
	des
}

kk_robust_sweep_seeds <- c(20260729, 1:19)

# DECISION-v1.1.0-TODO-321 removed the classes' own MASS::rlm engine, so the golden reference is
# MASS::rlm called directly with the settings that engine used (Huber psi, OLS start, maxit 100,
# acc 1e-4), on the component designs the classes fit.
ref_rlm_M <- function(X, y, j) {
	start <- as.numeric(stats::coef(stats::lm.fit(x = X, y = y)))
	mod <- MASS::rlm(x = X, y = y, method = "M", psi = MASS::psi.huber, maxit = 100L, acc = 1e-4,
		init = list(coef = start))
	ct <- summary(mod)$coefficients
	c(beta = unname(ct[j, "Value"]), se = unname(ct[j, "Std. Error"]))
}

kk_robust_component_designs <- function(p) {
	p$compute_basic_match_data()
	KK <- p$cached_values$KKstats
	list(
		Xm = cbind(1, as.matrix(KK$X_matched_diffs)), ym = KK$y_matched_diffs,
		Xr = cbind(1, KK$w_reservoir, as.matrix(KK$X_reservoir)), yr = KK$y_reservoir
	)
}

test_that("KK robust IVWC: the native M fit matches MASS::rlm (golden) across seeds", {
	skip_if_not_installed("MASS")
	for (seed in kk_robust_sweep_seeds) {
		des <- make_kk_robust_sweep_design(seed)
		fast <- InferenceContinKKRobustRegrIVWC$new(des, method = "M", verbose = FALSE)
		expect_true(is.finite(fast$compute_estimate()), info = paste("seed", seed))
		p <- fast$.__enclos_env__$private
		d <- kk_robust_component_designs(p)
		fm <- p$fit_rlm_with_treatment(d$Xm, d$ym, 1L)
		fr <- p$fit_rlm_with_treatment(d$Xr, d$yr, 2L)
		rm <- ref_rlm_M(d$Xm, d$ym, 1L)
		rr <- ref_rlm_M(d$Xr, d$yr, 2L)
		expect_equal(fm$beta, rm[["beta"]], tolerance = 1e-6, info = paste("seed", seed))
		expect_equal(fr$beta, rr[["beta"]], tolerance = 1e-6, info = paste("seed", seed))
		expect_equal(fm$ssq, rm[["se"]]^2, tolerance = 1e-6, info = paste("seed", seed))
		expect_equal(fr$ssq, rr[["se"]]^2, tolerance = 1e-6, info = paste("seed", seed))
	}
})

test_that("KK robust OneLik: the native M fit matches MASS::rlm (golden) across seeds", {
	skip_if_not_installed("MASS")
	for (seed in kk_robust_sweep_seeds) {
		des <- make_kk_robust_sweep_design(seed)
		fast <- InferenceContinKKRobustRegrOneLik$new(des, method = "M", verbose = FALSE)
		expect_true(is.finite(fast$compute_estimate()), info = paste("seed", seed))
		p <- fast$.__enclos_env__$private
		d <- kk_robust_component_designs(p)
		fr <- p$fit_rlm(d$Xr, d$yr, 2L)
		rr <- ref_rlm_M(d$Xr, d$yr, 2L)
		expect_equal(fr$beta, rr[["beta"]], tolerance = 1e-6, info = paste("seed", seed))
		expect_equal(fr$se, rr[["se"]], tolerance = 1e-6, info = paste("seed", seed))
	}
})
