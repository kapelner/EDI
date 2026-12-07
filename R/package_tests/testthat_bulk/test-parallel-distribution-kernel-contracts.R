library(testthat)
library(EDI)

wilcox_hl_stat <- function(y, w, delta = 0) {
	median(outer(y[w == 1L] + delta, y[w == 0L], "-"))
}

test_that("parallel OLS distribution agrees with separate lm fits", {
	y <- c(1, 4, 2, 7, 5, 9)
	X <- cbind(x = c(-2, -1, 0, 1, 2, 3))
	w_mat <- cbind(
		c(0L, 1L, 0L, 1L, 0L, 1L),
		c(1L, 0L, 0L, 1L, 1L, 0L),
		c(0L, 0L, 1L, 1L, 0L, 1L)
	)
	delta <- 0.35
	observed <- EDI:::compute_ols_distr_parallel_cpp(X, y, w_mat, delta, 2L)
	expected <- vapply(seq_len(ncol(w_mat)), function(j) {
		w <- w_mat[, j]
		unname(coef(lm((y + delta * w) ~ w + X[, 1]))[[2]])
	}, numeric(1))
	expect_equal(observed, expected, tolerance = 1e-10)
	expect_length(EDI:::compute_ols_distr_parallel_cpp(X, y, w_mat[, FALSE], 0, 1L), 0L)
	expect_error(EDI:::compute_ols_distr_parallel_cpp(X[-1, , drop = FALSE], y, w_mat, 0, 1L), "X rows")
	expect_error(EDI:::compute_ols_distr_parallel_cpp(X, y, w_mat[-1, ], 0, 1L), "w_mat rows")
	degenerate <- cbind(rep(0L, length(y)), rep(1L, length(y)))
	expect_true(all(is.na(EDI:::compute_ols_distr_parallel_cpp(X, y, degenerate, 0, 1L))))
	expect_true(all(is.na(EDI:::compute_ols_distr_parallel_cpp(cbind(X, duplicate = X[, 1]), y, w_mat, 0, 1L))))
})

test_that("OLS class fast randomization path agrees with the reused-worker reference", {
	set.seed(391L)
	n <- 24L
	des <- DesignFixediBCRD$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n), x2 = runif(n)))
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	des$add_all_subject_responses(0.7 * w + rnorm(n))
	inf <- InferenceContinOLS$new(des, verbose = FALSE)
	inf$num_cores <- 1L
	p <- inf$.__enclos_env__$private
	W <- cbind(w, sample(w), sample(w), sample(w)) # dispatcher storage is double
	fast <- p$compute_fast_randomization_distr(p$y, list(w_mat = W), 0.35, "none")
	slow <- p$compute_fast_randomization_distr_via_reused_worker(p$y, list(w_mat = W), 0.35, "none")
	expect_equal(fast, slow, tolerance = 1e-10)
	expect_null(p$compute_fast_randomization_distr(p$y, list(w_mat = W), 0.35, "log"))
	# The batch OLS kernel has no matching structure; decline to the generic
	# reused-worker path whenever the permutation payload includes m_mat.
	expect_null(p$compute_fast_randomization_distr(
		p$y, list(w_mat = W, m_mat = matrix(1L, nrow = n, ncol = ncol(W))), 0.35, "none"
	))
	# This R-layer kernel declines malformed/inapplicable matrix payloads before
	# entering the native implementation: no w_mat, the wrong subject count, or
	# an empty permutation batch each selects the generic fallback.
	expect_null(p$compute_fast_randomization_distr(p$y, list(), 0.35, "none"))
	expect_null(p$compute_fast_randomization_distr(
		p$y, list(w_mat = matrix(0L, nrow = n - 1L, ncol = 2L)), 0.35, "none"
	))
	expect_null(p$compute_fast_randomization_distr(
		p$y, list(w_mat = matrix(integer(0), nrow = n, ncol = 0L)), 0.35, "none"
	))
})

test_that("OLS batch kernel matches reused workers across the release parameter matrix", {
	set.seed(390L)
	n <- 48L
	W <- replicate(8L, sample(rep(0:1, each = n / 2L)))
	W <- matrix(as.integer(W), nrow = n)

	for (p_covars in c(0L, 1L, 5L)) {
		X <- if (p_covars == 0L) {
			data.frame(row.names = seq_len(n))
		} else {
			as.data.frame(matrix(rnorm(n * p_covars), nrow = n,
				dimnames = list(NULL, paste0("x", seq_len(p_covars)))))
		}
		des <- DesignFixediBCRD$new(n = n, response_type = "continuous", verbose = FALSE)
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
		w <- des$get_w()
		des$add_all_subject_responses(0.7 * w + rnorm(n))

		for (harden in c(TRUE, FALSE)) {
			inf <- InferenceContinOLS$new(des, verbose = FALSE, harden = harden)
			inf$num_cores <- 1L
			priv <- inf$.__enclos_env__$private
			for (delta in c(0, 0.5)) {
				fast <- priv$compute_fast_randomization_distr(
					priv$y, list(w_mat = W), delta, "none"
				)
				slow <- priv$compute_fast_randomization_distr_via_reused_worker(
					priv$y, list(w_mat = W), delta, "none"
				)
				expect_equal(fast, slow, tolerance = 1e-10,
					info = paste("p_covars =", p_covars, "harden =", harden, "delta =", delta))
			}
		}
	}
})

test_that("OLS hardening keeps kernel and worker parity with duplicated covariates", {
	set.seed(393L)
	n <- 36L
	x <- rnorm(n)
	des <- DesignFixediBCRD$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x, x_duplicate = x))
	des$overwrite_all_subject_assignments(rep(c(0L, 1L), each = n / 2L))
	w <- des$get_w()
	y <- 0.6 * w + 0.4 * x + rnorm(n, sd = 0.5)
	des$add_all_subject_responses(y)

	inf <- InferenceContinOLS$new(des, verbose = FALSE, harden = TRUE)
	inf$num_cores <- 1L
	p <- inf$.__enclos_env__$private
	X_hardened <- p$create_design_matrix()
	# Hardening should retain one of the exact-duplicate covariates, plus the
	# intercept and treatment columns.
	expect_equal(ncol(X_hardened), 3L)

	W <- replicate(12L, sample(rep(0:1, each = n / 2L)))
	for (delta in c(0, 0.5)) {
		fast <- p$compute_fast_randomization_distr(p$y, list(w_mat = W), delta, "none")
		worker <- p$compute_fast_randomization_distr_via_reused_worker(
			p$y, list(w_mat = W), delta, "none"
		)
		expect_identical(is.na(fast), is.na(worker))
		expect_equal(fast, worker, tolerance = 1e-10)
		reference <- vapply(seq_len(ncol(W)), function(j) {
			unname(coef(lm((y + delta * W[, j]) ~ W[, j] + x))[2L])
		}, numeric(1L))
		expect_equal(fast, reference, tolerance = 1e-10)
	}
})

test_that("OLS randomization p-values and CIs agree with the reused-worker fallback", {
	set.seed(392L)
	n <- 24L
	des <- DesignFixediBCRD$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n), x2 = runif(n)))
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	des$add_all_subject_responses(0.7 * w + rnorm(n))
	SlowOLS <- R6::R6Class(
		"SlowOLSRandomizationReference",
		inherit = InferenceContinOLS,
		lock_objects = FALSE,
		private = list(
			compute_fast_randomization_distr = function(...) NULL,
			supports_additive_delta_shift = function(...) FALSE
		)
	)
	make_pair <- function(r) {
		fast <- InferenceContinOLS$new(des, verbose = FALSE)
		slow <- SlowOLS$new(des, verbose = FALSE)
		for (inf in list(fast, slow)) inf$num_cores <- 1L
		perms <- fast$.__enclos_env__$private$generate_permutations(r)
		for (inf in list(fast, slow)) {
			p <- inf$.__enclos_env__$private
			unlockBinding("generate_permutations", p)
			p$generate_permutations <- function(r) perms
		}
		list(fast = fast, slow = slow)
	}

	pair <- make_pair(71L)
	p_fast <- edi_result_strip(pair$fast$compute_pval(delta = 0.15, procedure = edi_randomization(r = 71L), control = edi_control(show_progress = FALSE)))
	p_slow <- edi_result_strip(pair$slow$compute_pval(delta = 0.15, procedure = edi_randomization(r = 71L), control = edi_control(show_progress = FALSE)))
	expect_equal(p_fast, p_slow, tolerance = 1e-10)

	pair <- make_pair(99L)
	control <- list(mc_enable = FALSE, high_precision_confirm = FALSE, seed = "none")
	ci_fast <- edi_test_removed_method(pair$fast, "compute_rand_confidence_interval")(
		alpha = 0.2, r = 99L, pval_epsilon = 0.02, show_progress = FALSE,
		ci_search_control = control
	)
	ci_slow <- edi_test_removed_method(pair$slow, "compute_rand_confidence_interval")(
		alpha = 0.2, r = 99L, pval_epsilon = 0.02, show_progress = FALSE,
		ci_search_control = control
	)
	expect_equal(as.numeric(ci_fast), as.numeric(ci_slow), tolerance = 0.02)
})

# Migrated 2026-10-22 (TODO-3): the rank-mean Wilcoxon kernels
# compute_wilcox_distr_parallel_cpp / _from_list_ were deleted as unused; their
# tied-response, delta-shift and one-arm edge cases now run against the live
# Hodges-Lehmann kernel that InferenceAllSimpleWilcox dispatches to.
test_that("parallel Wilcoxon HL kernel agrees with its definition on tied responses", {
	y <- c(1, 2, 2, 5, 8, 13)
	w_mat <- cbind(
		c(0L, 1L, 0L, 1L, 0L, 1L),
		c(1L, 1L, 0L, 0L, 1L, 0L),
		c(0L, 0L, 1L, 1L, 1L, 0L)
	)
	for (delta in c(0, 0.4)) {
		expected <- vapply(seq_len(ncol(w_mat)), function(j) wilcox_hl_stat(y, w_mat[, j], delta), numeric(1))
		for (cores in c(1L, 2L)) {
			expect_equal(EDI:::compute_wilcox_hl_distr_parallel_cpp(w_mat, y, delta, 0L, 1e-8, cores), expected,
				info = paste("delta =", delta, "cores =", cores))
		}
	}
	degenerate <- cbind(rep(0L, length(y)), rep(1L, length(y)))
	expect_true(all(is.na(EDI:::compute_wilcox_hl_distr_parallel_cpp(degenerate, y, 0, 0L, 1e-8, 1L))))
	expect_true(all(is.na(EDI:::compute_wilcox_hl_distr_parallel_cpp(degenerate, y, 0.4, 0L, 1e-8, 2L))))
})

test_that("parallel ridit kernel is stable across core counts and reference modes", {
	y <- c(1L, 2L, 2L, 3L, 1L, 4L, 3L, 4L)
	w_mat <- cbind(
		c(0L, 1L, 0L, 1L, 0L, 1L, 0L, 1L),
		c(1L, 1L, 0L, 0L, 1L, 0L, 0L, 1L),
		c(0L, 0L, 1L, 1L, 0L, 0L, 1L, 1L)
	)
	for (reference in c("pooled", "control")) {
		one <- EDI:::compute_ridit_distr_parallel_cpp(y, w_mat, reference, 1L)
		two <- EDI:::compute_ridit_distr_parallel_cpp(y, w_mat, reference, 2L)
		expect_equal(two, one)
		expect_length(one, ncol(w_mat))
		expect_true(all(is.finite(one)))
	}
	all_control <- matrix(0L, nrow = length(y), ncol = 1L)
	expect_true(is.na(EDI:::compute_ridit_distr_parallel_cpp(y, all_control, "pooled", 1L)))
})

test_that("KK Wilcoxon kernel covers fixed and varying matching paths", {
	y <- c(1, 4, 2, 8, 3, 7, 5, 6)
	w_mat <- cbind(
		c(1L, 0L, 0L, 1L, 1L, 0L, 0L, 1L),
		c(0L, 1L, 1L, 0L, 0L, 1L, 1L, 0L)
	)
	m_fixed <- matrix(rep(c(1L, 1L, 2L, 2L, 0L, 0L, 0L, 0L), 2L), nrow = 8L)
	fixed <- EDI:::compute_matching_wilcox_distr_parallel_cpp(w_mat, m_fixed, y, 0, 0L, 1e-8, TRUE, 2L)
	varying <- EDI:::compute_matching_wilcox_distr_parallel_cpp(w_mat, m_fixed, y, 0, 0L, 1e-8, FALSE, 2L)
	expect_length(fixed, 2L)
	expect_true(all(is.finite(fixed)))
	expect_equal(varying, fixed)

	for (code in 0:4) {
		shifted <- EDI:::compute_matching_wilcox_distr_parallel_cpp(w_mat, m_fixed, y, 0.1, code, 1e-8, TRUE, 1L)
		expect_length(shifted, 2L)
		expect_true(all(is.finite(shifted)))
	}
})

test_that("random-block redraw balances each completed fixed-size block", {
	set.seed(20260915)
	keys <- rep(c("a", "b"), each = 8L)
	w <- EDI:::random_block_size_redraw_w_cpp(keys, 4L, 0.5)
	expect_length(w, length(keys))
	expect_true(all(w %in% 0:1))
	for (idx in split(seq_along(keys), keys)) {
		expect_equal(sum(w[idx[1:4]]), 2)
		expect_equal(sum(w[idx[5:8]]), 2)
	}

	set.seed(9)
	all_treated <- EDI:::random_block_size_redraw_w_cpp(rep("one", 5L), c(2L, 4L), 1)
	expect_equal(all_treated, rep(1, 5L))
})
