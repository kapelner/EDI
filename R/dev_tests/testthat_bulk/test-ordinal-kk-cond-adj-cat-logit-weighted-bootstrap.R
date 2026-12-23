library(testthat)
library(EDI)

# v1.1.0-TODO-320 (DECISION-v1.1.0-TODO-320 (a)): the wrapper no longer calls the surrogate helper described
# below; it refits the class's own expanded, pair-stratified conditional likelihood under the weights
# (fast_logistic_regression_weighted_cpp() on the discordant pairs' within-pair differences). The tests below
# were updated for that; see also
# test-ordinal-adjcat-stereotype-and-kk-cond-adjcat-weighted-bootstrap-refits-own-model.R.
# InferenceOrdinalKKCondAdjCatLogitRegr$compute_estimate_with_bootstrap_weights()
# has no existing test anywhere in the suite (grep confirms
# test-ordinal-kk-cond-adj-cat-logit-migration-golden.R and siblings only
# exercise compute_estimate()/asymptotic paths, not the weighted-bootstrap
# wrapper). It expands subject-level weights to row weights and delegates to
# the shared weighted_ordinal_bootstrap_surrogate_fit() helper on the raw
# (unexpanded) design matrix -- already independently verified elsewhere
# (test-weighted-ordinal-surrogate-cold-start-reference.R) -- so this file
# checks the wrapper-level plumbing (weight expansion, design-matrix
# selection, cached-value population, short-circuit/degenerate contracts)
# against a direct call to that already-verified shared helper, matching the
# pattern used for the cauchit/cloglog/adjcat and stereotype-logit wrappers.

make_kk_cond_adj_cat_fixture <- function(n_pairs = 25L, n_single = 10L, seed = 20260918) {
	set.seed(seed)
	n <- 2L * n_pairs + n_single
	X <- data.frame(x1 = rnorm(n))
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	des$.__enclos_env__$private$m <- c(rep(seq_len(n_pairs), each = 2L), rep(0L, n_single))

	priv0 <- des$.__enclos_env__$private
	w <- priv0$w
	eta <- 0.4 * w + 0.3 * X$x1
	cut1 <- plogis(-1 - eta); cut2 <- plogis(0.2 - eta); cut3 <- plogis(1.1 - eta)
	u <- runif(n)
	y <- ifelse(u <= cut1, 1L, ifelse(u <= cut2, 2L, ifelse(u <= cut3, 3L, 4L)))
	des$add_all_subject_responses(y)
	list(des = des, y = y)
}

install_bb_context <- function(inf) {
	priv <- inf$.__enclos_env__$private
	ctx <- priv$build_bayesian_bootstrap_context()
	priv$current_bayesian_bootstrap_context <- ctx
	ctx
}

test_that("weighted bootstrap wrapper equals a direct weighted conditional-logit fit on the discordant pairs", {
	fx <- make_kk_cond_adj_cat_fixture()

	inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(fx$des, verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	ctx <- install_bb_context(inf)
	inf$compute_estimate()

	set.seed(1)
	weights <- stats::runif(ctx$n_units, 0.3, 2)
	beta <- inf$compute_estimate_with_bootstrap_weights(weights)

	# Independent recomputation: collect_discordant_pairs_cpp() on the expanded data (as clogit_helper() does),
	# each pair weighted by its unit's weight (both members share it under pair-level weights).
	setup <- EDI:::ordinal_cond_clogit_compute_setup(priv)
	dsg <- EDI:::ordinal_cond_clogit_expanded_design(priv, expand_adjacent_category_data_cpp, EDI:::kk_cond_adj_cat_trials, setup)
	row_w <- weights[ctx$row_to_unit][dsg$row_subject]
	strata <- dsg$expanded$strata
	cc <- collect_discordant_pairs_cpp(as.double(dsg$expanded$y), as.double(dsg$X_full[, 1]),
		dsg$X_full[, -1, drop = FALSE] * 1.0, as.integer(strata))
	pair_w <- vapply(unique(strata[duplicated(strata)]), function(s) {
		r <- which(strata == s)[1:2]
		if (dsg$expanded$y[r[1]] == dsg$expanded$y[r[2]]) NA_real_ else mean(row_w[r])
	}, 0)
	pair_w <- pair_w[!is.na(pair_w)]
	ref <- fast_logistic_regression_weighted_cpp(cbind(cc$t_diffs, cc$X_diffs), cc$y_01, weights = pair_w, optimization_alg = "irls")
	expect_equal(beta, as.numeric(ref$b[1]), tolerance = 1e-6)
	expect_true(is.na(priv$weighted_refit_se()))
})

test_that("effectively-constant weights short-circuit to the unweighted estimate", {
	fx <- make_kk_cond_adj_cat_fixture()

	inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(fx$des, verbose = FALSE)
	ctx <- install_bb_context(inf)

	est_unit <- inf$compute_estimate_with_bootstrap_weights(rep(1, ctx$n_units))
	est_plain <- inf$compute_estimate(estimate_only = TRUE)
	expect_equal(est_unit, as.numeric(est_plain)[1], tolerance = 1e-8)

	est_scaled <- inf$compute_estimate_with_bootstrap_weights(rep(2.5, ctx$n_units))
	expect_equal(est_scaled, as.numeric(est_plain)[1], tolerance = 1e-8)
})

test_that("all-zero weights leave nothing to fit: NA, recorded as non-estimable", {
	# weights_are_effectively_constant() accepts only positive weights, so all-zero weights take the refit path,
	# where no discordant pair carries weight (v1.1.0-TODO-320).
	fx <- make_kk_cond_adj_cat_fixture(n_pairs = 10L, n_single = 4L)

	inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(fx$des, verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	ctx <- install_bb_context(inf)

	est_zero <- inf$compute_estimate_with_bootstrap_weights(rep(0, ctx$n_units))
	expect_true(is.na(est_zero))
	expect_identical(priv$last_weighted_refit$nonestimable_reason, "kk_cond_adj_cat_weighted_fit_failed")
	expect_true(is.na(priv$weighted_refit_se()))
})

test_that("genuinely varying weights diverge from the unweighted estimate", {
	fx <- make_kk_cond_adj_cat_fixture()

	inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(fx$des, verbose = FALSE)
	ctx <- install_bb_context(inf)

	# The unweighted estimate is captured before the weighted call so it can be compared with
	# what compute_estimate() returns afterwards (weighted refits no longer leak into it).
	est_plain <- as.numeric(inf$compute_estimate(estimate_only = TRUE))[1]

	set.seed(2)
	weights <- stats::runif(ctx$n_units, 0.1, 10)
	est_weighted <- inf$compute_estimate_with_bootstrap_weights(weights)

	expect_true(abs(est_weighted - est_plain) > 1e-6)

	# A compute_estimate() call issued after the weighted call still returns the unweighted estimate.
	est_plain_after_weighted_call <- as.numeric(inf$compute_estimate(estimate_only = TRUE))[1]
	expect_equal(est_plain_after_weighted_call, est_plain)
})

test_that("public Bayesian bootstrap is offered now that the weighted refit is the class's own model", {
	fx <- make_kk_cond_adj_cat_fixture()
	inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(fx$des, verbose = FALSE)
	expect_true(inf$.__enclos_env__$private$supports_bayesian_bootstrap())
	expect_true(inf$supports("bayesian_bootstrap")[["bayesian_bootstrap"]])
})

# docs-claims audit, finding docs-claims-d95cc5759 (updated for v1.1.0-TODO-320): a failed weighted fit gives NA.
test_that("a failed weighted fit gives an NA estimate and NA standard error", {
	fx <- make_kk_cond_adj_cat_fixture()
	inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(fx$des, verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	ctx <- install_bb_context(inf)
	local_mocked_bindings(fast_logistic_regression_weighted_cpp = function(...) stop("mocked kernel failure"), .package = "EDI")
	set.seed(1)
	beta <- inf$compute_estimate_with_bootstrap_weights(stats::runif(ctx$n_units, 0.3, 2))
	expect_identical(beta, NA_real_)
	expect_true(is.na(priv$last_weighted_refit$s_beta_hat_T))
})
