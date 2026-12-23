library(testthat)
library(EDI)

# InferenceAllKKMeanDiffIVWC's own private compute_fast_randomization_distr(y, permutations, delta,
# transform_responses, ...) override (inference_all_KK_mean_diff_IVWC.R) had no direct test reference
# anywhere: the 4 existing references to the class (test-continuous-estimator-contracts.R,
# test-simple-mean-difference-migration-golden.R, etc.) are golden/migration/contract tests that never
# call this method directly, and the class's public entry point
# (approximate_randomization_distribution_beta_hat_T()) dispatches to it internally but only ever with
# the design's own generated permutations, never isolating this method's specific documented branches:
#   1. delta != 0: returns NULL immediately (a Wald-only class -- no shift-invariant fast path).
#   2. m_mat == NULL (the matching generator deliberately omits fixed pairing
#      ids): restores the design's matched-set structure for every draw.
#   3. Real (nontrivial) pairing info reproduces compute_estimate()'s own point estimate exactly when
#      the permutation column IS the subject's actual observed assignment/pairing (an independent
#      cross-check against the class's own compute_estimate(), analogous to the established pattern in
#      test-simple-wilcox-hl-point-estimate-weighted-branch-and-fast-randomization-distribution-
#      reference.R).
#   4. NA entries in m_mat are zeroed (treated as unpaired) rather than propagating NA.
#
fx <- function(seed, n = 40L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	y <- rnorm(n) + 0.8 * w
	des$add_all_subject_responses(y)
	inf <- InferenceAllKKMeanDiffIVWC$new(des, verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	priv$compute_basic_match_data()
	list(inf = inf, priv = priv, n = n)
}

test_that("a nonzero delta returns NULL immediately, regardless of permutations", {
	f <- fx(1L)
	w_int <- as.integer(f$priv$w)
	m_vec <- as.integer(f$priv$m); m_vec[is.na(m_vec)] <- 0L
	perms <- list(w_mat = cbind(w_int), m_mat = cbind(m_vec))
	out <- f$priv$compute_fast_randomization_distr(f$priv$y, perms, delta = 0.3, transform_responses = "none")
	expect_null(out)
})

test_that("passing the subject's real assignment and real pairing as the sole permutation column reproduces compute_estimate() exactly", {
	f <- fx(2L)
	w_int <- as.integer(f$priv$w)
	m_vec <- as.integer(f$priv$m); m_vec[is.na(m_vec)] <- 0L
	perms <- list(w_mat = cbind(w_int), m_mat = cbind(m_vec))
	out <- f$priv$compute_fast_randomization_distr(f$priv$y, perms, delta = 0, transform_responses = "none")
	expect_equal(as.numeric(out), f$inf$compute_estimate(estimate_only = TRUE), tolerance = 1e-10)
})

test_that("a NULL m_mat restores the design's fixed matching structure", {
	f <- fx(3L)
	w_int <- as.integer(f$priv$w)
	out <- f$priv$compute_fast_randomization_distr(f$priv$y, list(w_mat = cbind(w_int)), delta = 0, transform_responses = "none")
	expect_equal(as.numeric(out), f$inf$compute_estimate(estimate_only = TRUE), tolerance = 1e-10)
})

test_that("NA entries in m_mat are zeroed (unpaired) rather than propagating NA, and multi-column permutation matrices work", {
	f <- fx(4L)
	w_int <- as.integer(f$priv$w)
	m_vec <- as.integer(f$priv$m); m_vec[is.na(m_vec)] <- 0L
	w2 <- w_int; w2[1] <- 1L - w2[1]
	perms <- list(w_mat = cbind(w_int, w2), m_mat = cbind(m_vec, NA_integer_))
	out <- f$priv$compute_fast_randomization_distr(f$priv$y, perms, delta = 0, transform_responses = "none")
	expect_length(out, 2L)
	expect_true(all(is.finite(out)))
	# second column has an all-NA (-> all-zero) m_mat column, so it must match the unpaired formula
	expect_equal(out[2], mean(f$priv$y[w2 == 1L]) - mean(f$priv$y[w2 == 0L]), tolerance = 1e-10)
})

constant_effect_fixed_match_fixture <- function() {
	set.seed(20261016L)
	n <- 24L
	X <- data.frame(x1 = rnorm(n))
	des <- DesignFixedBinaryMatch$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	des$add_all_subject_responses(2 * w)
	inf <- InferenceAllKKMeanDiffIVWC$new(des, verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	priv$compute_basic_match_data()
	list(inf = inf, priv = priv)
}

test_that("KKPassThrough's generic debug bootstrap preserves a constant treatment effect", {
	f <- constant_effect_fixed_match_fixture()
	set.seed(20261017L)
	out <- edi_test_removed_method(f$inf, "approximate_bootstrap_distribution_beta_hat_T")(B = 8L, show_progress = FALSE, debug = TRUE)
	expect_length(out, 8L)
	expect_true(all(vapply(out, function(x) is.null(x$error), logical(1))))
	# Every matched difference is exactly 2, so the independent bootstrap reference is 2
	# for every resampled pair set, regardless of the pair multiplicities.
	expect_equal(vapply(out, `[[`, numeric(1), "val"), rep(2, 8L), tolerance = 1e-10)
})
