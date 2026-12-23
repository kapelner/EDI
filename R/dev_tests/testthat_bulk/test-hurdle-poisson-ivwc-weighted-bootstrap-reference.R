library(testthat)
library(EDI)

# InferenceCountKKHurdlePoissonIVWC$compute_estimate_with_bootstrap_weights()
# combines a weighted matched-pair hurdle-Poisson glmmTMB fit with a weighted
# reservoir Poisson fit via inverse-variance weighting. Grepped testthat/
# testthat_bulk/R/EDI/tests/testthat for this class: only ever
# name-existence-checked or smoke-instantiated (test-count-kk-hurdle-ivwc-migration-golden.R,
# test-proportion-count-family-contracts.R), never called with real varying
# weights against an independent reference.

hurdle_ivwc_fixture <- function() {
	withr::local_seed(20260919L)
	n <- 40L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "count", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x = sin(i)))
	w <- des$get_w()
	mu <- exp(0.3 + 0.4 * w)
	y <- ifelse(rbinom(n, 1, plogis(0.2 + 0.3 * w)) == 1, pmax(1L, rpois(n, mu)), 0L)
	des$add_all_subject_responses(y)
	inf <- InferenceCountKKHurdlePoissonIVWC$new(des, model_formula = ~ 1, verbose = FALSE)
	private <- inf$.__enclos_env__$private
	context <- private$build_bayesian_bootstrap_context()
	private$current_bayesian_bootstrap_context <- context
	list(inf = inf, context = context, w = w, y = y)
}

hurdle_ivwc_reference_estimate_only <- function(fixture, weights) {
	# Combine the two independent component fits the same way the class
	# itself does (inference_count_KK_cond_poisson.R's
	# compute_estimate_with_bootstrap_weights(): `w_star = ssq_r / (ssq_r +
	# ssq_m); w_star * beta_m + (1 - w_star) * beta_r`), an inverse-variance
	# weighted combination, not a naive 50/50 average -- this reference
	# helper previously hardcoded `0.5 * beta_m + 0.5 * beta_r`, which is
	# only correct when the two component variances happen to be equal.
	skip_if_not(requireNamespace("glmmTMB", quietly = TRUE))
	units <- split(seq_along(fixture$y), fixture$context$row_to_unit)
	pairs <- units[lengths(units) == 2L]
	reservoir <- unlist(units[lengths(units) == 1L], use.names = FALSE)
	row_weight <- weights[fixture$context$row_to_unit]

	beta_m <- NA_real_; ssq_m <- NA_real_
	if (length(pairs) > 0L) {
		matched_idx <- unlist(pairs, use.names = FALSE)
		dat_m <- data.frame(
			y = fixture$y[matched_idx],
			w = fixture$w[matched_idx],
			pair_group = factor(rep(seq_along(pairs), each = 2L))
		)
		mod_m <- suppressWarnings(suppressMessages(glmmTMB::glmmTMB(
			y ~ w + (1 | pair_group), ziformula = ~ w + (1 | pair_group),
			family = glmmTMB::truncated_poisson(link = "log"),
			data = dat_m, weights = row_weight[matched_idx], se = TRUE
		)))
		coef_table <- tryCatch(summary(mod_m)$coefficients$cond, error = function(e) NULL)
		if (!is.null(coef_table) && "w" %in% rownames(coef_table)) {
			beta_m <- as.numeric(coef_table["w", "Estimate"])
			ssq_m <- as.numeric(coef_table["w", "Std. Error"])^2
		}
	}

	beta_r <- NA_real_; ssq_r <- NA_real_
	if (length(reservoir) > 1L) {
		mod_r <- glm(
			y ~ w, data = data.frame(y = fixture$y[reservoir], w = fixture$w[reservoir]),
			weights = row_weight[reservoir], family = poisson(link = "log")
		)
		beta_r <- unname(coef(mod_r)["w"])
		ssq_r <- unname(vcov(mod_r)["w", "w"])
	}

	m_ok <- is.finite(beta_m) && is.finite(ssq_m) && ssq_m > 0
	r_ok <- is.finite(beta_r) && is.finite(ssq_r) && ssq_r > 0
	combined <- if (m_ok && r_ok) {
		w_star <- ssq_r / (ssq_r + ssq_m)
		w_star * beta_m + (1 - w_star) * beta_r
	} else if (m_ok) beta_m else if (r_ok) beta_r else NA_real_
	list(beta_m = beta_m, beta_r = beta_r, combined = combined)
}

# DECISION-v1.1.0-TODO-321c / -321h (owner, 2026-12-15): the matched-pair refit is the native hurdle-Poisson GLMM,
# whose case weights multiply each pair's integrated log-likelihood (outside the integral); glmmTMB(weights = )
# weights each row inside it. So the weighted estimate is pinned to the native value (2026-12-15); the old pin was
# the glmmTMB row-weighted combination, -1.00655244488 (tolerance 1e-3; the native value is -0.294687955526).
# The package golden is at the kernel level: integer pair weights vs glmmTMB on the pair-replicated positive
# counts (the same likelihood).
# v1.1.0-TODO-324 (2026-12-15): the kernel's default rule moved from 7 plain to 40 adaptive Gauss-Hermite nodes. The
# 7-node rule was not converged here (-0.294687955526 against -0.1574 for glmmTMB; 30 plain nodes gave -0.1554), so
# the pin moved -0.294687955526 -> -0.15541208337, the 100-node adaptive value to 1e-10; the golden now runs at the
# default instead of an explicit 30 nodes.
test_that("KK hurdle-Poisson IVWC weighted estimate-only: native pin and a pair-replication glmmTMB golden", {
	fixture <- hurdle_ivwc_fixture()
	weights <- rep(c(1, 2, 3, 4), length.out = fixture$context$n_units)
	actual <- fixture$inf$compute_estimate_with_bootstrap_weights(weights, estimate_only = TRUE)
	expect_equal(actual, -0.15541208337, tolerance = 1e-6)

	skip_if_not(requireNamespace("glmmTMB", quietly = TRUE))
	units <- split(seq_along(fixture$y), fixture$context$row_to_unit)
	pair_ids <- which(lengths(units) == 2L)
	rows <- unlist(units[pair_ids], use.names = FALSE)
	g <- rep(seq_along(pair_ids), each = 2L)
	X <- cbind(1, w = fixture$w[rows])
	y <- fixture$y[rows]
	k <- weights[pair_ids]
	nat <- fast_hurdle_poisson_glmm_cpp(X, y, g, 1L, row_weights = k[g])
	copies <- rep(seq_along(pair_ids), k)
	rr <- unlist(lapply(copies, function(c) which(g == c)))
	dr <- data.frame(y = y[rr], w = X[rr, 2L], grp = factor(rep(seq_along(copies), each = 2L)))
	ref <- suppressWarnings(suppressMessages(glmmTMB::glmmTMB(y ~ w + (1 | grp),
		family = glmmTMB::truncated_poisson(link = "log"), data = dr[dr$y > 0, ])))
	expect_true(nat$converged)
	# Observed gap 2.0e-3 (converged quadrature vs glmmTMB's Laplace approximation).
	expect_equal(nat$b[2L], unname(glmmTMB::fixef(ref)$cond["w"]), tolerance = 5e-3, scale = 1)
})

test_that("KK hurdle-Poisson IVWC weighted estimate diverges from the unweighted estimate under real weights", {
	fixture <- hurdle_ivwc_fixture()
	unweighted <- fixture$inf$compute_estimate(estimate_only = TRUE)
	weights <- rep(c(1, 5, 1, 5), length.out = fixture$context$n_units)
	weighted <- fixture$inf$compute_estimate_with_bootstrap_weights(weights, estimate_only = TRUE)
	expect_true(is.finite(weighted))
	expect_true(abs(weighted - unweighted) > 1e-8)
})

# Unlike the Rcpp-vs-glmmTMB-fallback path used by compute_estimate() with
# weights = NULL, compute_estimate_with_bootstrap_weights() has no
# constant-weight shortcut and always routes the matched-pair component
# through glmmTMB (per this class's own comment: "a caller-supplied weights
# vector always routes through glmmTMB ... skipping the unweighted
# Rcpp-then-glmmTMB-fallback path entirely"). So unit weights here are NOT
# expected to numerically reproduce compute_estimate()'s Rcpp-optimizer
# result -- verified instead against a fresh, independent unit-weighted
# glmmTMB+glm.fit combination using the same reference helper as above.
test_that("KK hurdle-Poisson IVWC unit weights match an independent unweighted glmmTMB+glm combination", {
	skip_if_not(requireNamespace("glmmTMB", quietly = TRUE))
	fixture <- hurdle_ivwc_fixture()
	weights <- rep(1, fixture$context$n_units)
	ref <- hurdle_ivwc_reference_estimate_only(fixture, weights)
	skip_if(!is.finite(ref$beta_m) || !is.finite(ref$beta_r), "reference fit did not converge on this fixture")

	actual <- fixture$inf$compute_estimate_with_bootstrap_weights(weights, estimate_only = TRUE)
	# DECISION-v1.1.0-TODO-321h: native value pinned (2026-12-15); the old 1e-3 tolerance against the glmmTMB golden
	# (Laplace, 0.0224053871501) became 1e-2 (absolute). v1.1.0-TODO-324: with the converged 40-node adaptive rule the
	# pin moved 0.0264927886559 -> 0.0253934603268 (7 plain nodes before); the golden gap is now 3.0e-3.
	expect_equal(actual, 0.0253934603268, tolerance = 1e-6)
	expect_equal(actual, ref$combined, tolerance = 1e-2, scale = 1)
})

# Not asserting exact weight-scale invariance here: the matched-pair
# component is a glmmTMB random-effects (Laplace-approximation) fit, whose
# optimizer path -- and hence converged point estimate -- is not exactly
# invariant to an overall weight-scale change in practice (confirmed
# empirically: a 7x scale shift moves the combined estimate by a
# non-negligible amount on this fixture, unlike the fixed-effects-only
# weighted fits elsewhere in this suite). Both scales are checked to still
# produce a finite, real combined estimate instead.
test_that("KK hurdle-Poisson IVWC weighted estimate stays finite across a weight-scale change", {
	fixture <- hurdle_ivwc_fixture()
	weights <- rep(c(1, 2, 3, 4), length.out = fixture$context$n_units)
	base <- fixture$inf$compute_estimate_with_bootstrap_weights(weights, estimate_only = TRUE)

	fixture2 <- hurdle_ivwc_fixture()
	scaled <- fixture2$inf$compute_estimate_with_bootstrap_weights(7 * weights, estimate_only = TRUE)
	expect_true(is.finite(base))
	expect_true(is.finite(scaled))
})
