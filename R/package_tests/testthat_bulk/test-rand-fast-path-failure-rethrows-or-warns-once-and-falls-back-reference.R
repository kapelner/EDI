# Untested-code audit, 2026-12-02: covers R/EDI/R/inference_all_abstract_rand.R:249-256
# (approximate_randomization_distribution_beta_hat_T; region unt-9c058494cc6e).
# Reference: Plain-R difference in means, mean(y[W[,b]==1]) - mean(y[W[,b]==0]), for each supplied
# reference allocation at delta = 0. The documented rethrow and warning messages for the guard branch.
# Verified on commit 5cf7c37ab791 under pkgload::load_all(compile = FALSE): passed; executed 7 of 7
# target lines (6.0 s).

library(testthat)
library(EDI)

test_that("approximate_randomization_distribution_beta_hat_T(): a failing fast kernel rethrows under asserts, otherwise warns once and falls back to the correct ", {
		# The fast randomization kernel (compute_fast_randomization_distr) is wrapped in a
		# tryCatch: with asserts on, its error is rethrown; with asserts off, it warns once per
		# instance, records the message in cached_values and falls back to the worker path.
		set.seed(20261202L)
		n <- 30L
		r <- 15L
		des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
		for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.table::data.table(x1 = rnorm(1)))
		w_obs <- as.numeric(des$.__enclos_env__$private$w)
		y <- rnorm(n) + 0.5 * w_obs
		EDI:::add_all_subject_responses_seq(des, y)
		W <- matrix(as.numeric(runif(n * r) < 0.5), nrow = n, ncol = r)
		W[1, ] <- 1; W[2, ] <- 0  # every reference allocation has both arms

		inf <- InferenceAllSimpleAverageDiff$new(des, verbose = FALSE)
		if ("num_cores" %in% names(inf)) try(inf$num_cores <- 1L, silent = TRUE)
		priv <- inf$.__enclos_env__$private
		unlockBinding("compute_fast_randomization_distr", priv)
		priv$compute_fast_randomization_distr <- function(...) stop("sentinel fast kernel failure", call. = FALSE)

		old_opt <- options(edi.run_asserts = TRUE)
		on.exit(options(old_opt), add = TRUE)
		# Asserts on: the error is rethrown unchanged.
		expect_error(
			resampled_draws(inf$compute_pval(delta = 0, procedure = edi_randomization(r = r, permutations = list(w_mat = W)), control = edi_control(show_progress = FALSE))),
			"sentinel fast kernel failure"
		)

		# Asserts off: documented warning, recorded message, worker fallback.
		options(edi.run_asserts = FALSE)
		expect_warning(
			got <- resampled_draws(inf$compute_pval(delta = 0, procedure = edi_randomization(r = r, permutations = list(w_mat = W)), control = edi_control(show_progress = FALSE))),
			"InferenceAllSimpleAverageDiff fast randomization path failed; using the worker fallback: sentinel fast kernel failure"
		)
		expect_identical(priv$cached_values$fast_randomization_path_error, "sentinel fast kernel failure")
		expect_true(isTRUE(priv$cached_values$fast_randomization_path_warning_emitted))

		# Reference: at delta = 0 each draw is the plain difference in means of the observed y
		# under the reference allocation W[, b]. Tolerance 1e-8 allows only floating-point summation-order error.
		ref <- vapply(seq_len(r), function(b) mean(y[W[, b] == 1]) - mean(y[W[, b] == 0]), numeric(1))
		expect_equal(as.numeric(unlist(got)), ref, tolerance = 1e-8)

		# The warning is emitted only once per instance.
		expect_no_warning(
			got2 <- resampled_draws(inf$compute_pval(delta = 0, procedure = edi_randomization(r = r, permutations = list(w_mat = W)), control = edi_control(show_progress = FALSE)))
		)
		expect_equal(as.numeric(unlist(got2)), ref, tolerance = 1e-8)
})
