library(testthat)
library(EDI)

# InferenceSurvivalKKRankRegrIVWC's compute_estimate_with_bootstrap_weights()
# was previously only ever referenced by name (method-name-inventory checks in
# test-mixin-contracts.R and the migration-golden's legacy/migrated output
# comparison, which does not exercise this specific method) -- never actually
# invoked with genuinely varying weights. This class defines no specialized
# compute_weighted_estimate_ivwc, so it falls through to the shared
# InferenceMixinKKPassThrough generic: a weighted combination of the matched-
# pair diff mean and the reservoir treatment/control mean-diff (globals.R's
# kk_pair_and_reservoir_bootstrap_weights() plus the inline combination logic
# in inference_mixin_kk_passthrough.R). This tests that generic fallback
# formula directly, reading the class's own cached KKstats as the ground truth
# for the match/reservoir partition (not re-deriving the C++ matching
# internals) and independently recomputing the weighted-combination formula
# from scratch.

# v1.0.6-TODO-158 (2026-11-19): that fallback averaged raw survival times
# (replicates near 2.3 for an estimate of 0.94 on one fixture), not this
# log-time-ratio estimator, and is gone. The class reruns both rank fits with
# the draw's case weights and pools them by inverse variance.
# v1.2.0-TODO-281: the fits run on EDI's native Gehan kernel. The halves' point
# estimates are checked against aftgee::aftsrr(weights = , control = list(tol = 1e-12))
# values frozen below (aftgee 1.2.1, 2026-12-14; aftsrr's default tolerance 1e-3
# stops about 5e-6 away), and the pooling against the halves' recorded variances.

# v1.0.6-TODO-10 (2026-11-17): KK14's match test now uses the published
# T^2 = 1/2 d'S^-1 d (it was twice as strict), so at the default lambda = 0.1
# this seed formed 8 pairs, not the 4 pairs + 16 reservoir subjects (20 blocks)
# the tests below are written for. With two covariates the F(2, .) cutoff near
# 0 scales like lambda, so lambda = 0.05 reproduces the old allocation exactly.
survival_kk_rank_regr_ivwc_fixture <- function(n = 24L, seed = 20260817L, lambda = 0.05) {
	set.seed(seed)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "survival", verbose = FALSE, lambda = lambda)
	for (i in seq_len(n)) {
		w_i <- des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		y_lat <- exp(0.8 - 0.3 * ((w_i + 1) / 2) + 0.15 * X$x1[i]) * stats::rexp(1L)
		cens <- stats::rexp(1L, rate = 0.15)
		if (y_lat <= cens) {
			des$add_one_subject_response(i, y = max(y_lat, 0.05))
		} else {
			des$add_one_subject_response(i, y_L = max(cens, 0.05), y_R = Inf)
		}
	}
	des
}

# aftgee::aftsrr(survival::Surv(y, dead) ~ w, [id = pair,] data, se = "NULL", weights = row weights,
# control = list(tol = 1e-12)) on the matched pairs / the reservoir of the draw below.
aftsrr_weighted_matched_golden <- -0.429435325440885
aftsrr_weighted_reservoir_golden <- -1.003537180613853

test_that("a weighted replicate reruns both rank fits with case weights and pools them by inverse variance", {
	skip_if_no_gehan_aft_kernel()
	des <- survival_kk_rank_regr_ivwc_fixture()
	# Treatment only, so each half is a single rank fit with no covariate ladder.
	inf <- InferenceSurvivalKKRankRegrIVWC$new(des, model_formula = ~ 1)
	priv <- inf$.__enclos_env__$private
	ctx <- priv$build_bayesian_bootstrap_context()
	priv$current_bayesian_bootstrap_context <- ctx
	expect_identical(ncol(as.matrix(priv$get_X())), 0L)
	set.seed(1)
	wts <- runif(ctx$n_units, 0.5, 2)
	row_weights <- wts[ctx$row_to_unit]

	res <- suppressWarnings(inf$compute_estimate_with_bootstrap_weights(wts, estimate_only = TRUE))
	expect_true(is.finite(res))
	refit <- priv$last_weighted_refit$cached_values
	m <- priv$m
	i_m <- which(m > 0L)
	i_r <- which(m == 0L)
	expect_equal(refit$beta_T_matched, aftsrr_weighted_matched_golden, tolerance = 1e-9)
	expect_equal(refit$beta_T_reservoir, aftsrr_weighted_reservoir_golden, tolerance = 1e-9)
	# The same halves straight from the kernel, the pairs as clusters.
	direct_m <- get0("fast_gehan_aft_regression_cpp", envir = asNamespace("EDI"))(matrix(priv$w[i_m]), priv$y[i_m], priv$dead[i_m],
		weights = row_weights[i_m], cluster = as.integer(m[i_m]), estimate_only = TRUE)
	expect_equal(refit$beta_T_matched, direct_m$b[1], tolerance = 1e-12)
	ssq_m <- refit$ssq_beta_T_matched
	ssq_r <- refit$ssq_beta_T_reservoir
	expect_true(is.finite(ssq_m) && ssq_m > 0 && is.finite(ssq_r) && ssq_r > 0)
	w_star <- ssq_r / (ssq_r + ssq_m)
	expect_equal(res, w_star * refit$beta_T_matched + (1 - w_star) * refit$beta_T_reservoir, tolerance = 1e-10)
})

test_that("constant weights give the point estimate", {
	skip_if_no_gehan_aft_kernel()
	des <- survival_kk_rank_regr_ivwc_fixture()
	inf <- InferenceSurvivalKKRankRegrIVWC$new(des)
	priv <- inf$.__enclos_env__$private
	ctx <- priv$build_bayesian_bootstrap_context()
	priv$current_bayesian_bootstrap_context <- ctx
	est <- suppressWarnings(inf$compute_estimate())
	expect_equal(suppressWarnings(inf$compute_estimate_with_bootstrap_weights(rep(1, ctx$n_units), estimate_only = TRUE)), est, tolerance = 1e-12)
	expect_equal(suppressWarnings(inf$compute_estimate_with_bootstrap_weights(rep(5, ctx$n_units), estimate_only = FALSE)), est, tolerance = 1e-12)
})
