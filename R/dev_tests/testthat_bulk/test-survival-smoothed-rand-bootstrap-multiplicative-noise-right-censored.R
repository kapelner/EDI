library(testthat)
library(EDI)

# v1.0.7-TODO-48: the smoothed randomization bootstrap added N(0, sd(y)/sqrt(n)) noise to raw
# survival times, so resampled times went negative and InferenceSurvivalWeibullRegr's refits
# failed on most draws (p-value NA, 22 of 31 draws non-finite). Survival noise is now
# multiplicative, y * exp(e) with e ~ N(0, sd(log y)/sqrt(n)), and the C++ kernels receive the
# additive equivalent y0[i_b] * expm1(e), so the fast and R paths agree.

right_censored_design <- function() {
	set.seed(1)
	n <- 40L
	des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	X <- data.frame(x1 = stats::rnorm(n))
	t <- stats::rexp(n)
	dead <- stats::rbinom(n, 1L, 0.7)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	des$add_all_subject_responses(ys = ifelse(dead == 1, t, NA), y_Ls = ifelse(dead == 1, NA, t), y_Rs = ifelse(dead == 1, NA, Inf))
	des
}

test_that("Weibull smoothed BRT p-value is finite on right-censored data (delta 0 and 0.3)", {
	des <- right_censored_design()
	set.seed(9)
	p0 <- InferenceSurvivalWeibullRegr$new(des)$compute_pval(procedure = edi_rand_bootstrap(B = 31, type = "smoothed"))
	expect_true(is.finite(p0))
	set.seed(9)
	p3 <- suppressWarnings(InferenceSurvivalWeibullRegr$new(des)$compute_pval(delta = 0.3, procedure = edi_rand_bootstrap(B = 31, type = "smoothed")))
	expect_true(is.finite(p3))
})

test_that("smoothed survival noise keeps times positive and the fast kernels match the R path", {
	des <- right_censored_design()
	for (cls in c("InferenceSurvivalCoxPHRegr", "InferenceSurvivalRestrictedMeanDiff")) {
		o1 <- get(cls)$new(des)
		p1 <- o1$.__enclos_env__$private
		set.seed(5)
		d <- p1$generate_rand_bootstrap_draws(25, materialize_w = TRUE)
		bw <- p1$rand_bootstrap_smooth_bandwidth()
		expect_equal(bw, stats::sd(log(p1$y[p1$y > 0]), na.rm = TRUE) / sqrt(40), info = cls)
		for (b in seq_along(d)) d[[b]]$smooth_noise <- stats::rnorm(40, 0, bw)
		attr(d, "draws_id") <- "test_smoothed"
		noisy <- p1$add_rand_bootstrap_smooth_noise(p1$y[d[[1]]$i_b], d[[1]]$smooth_noise, "survival")
		expect_true(all(noisy[is.finite(noisy)] > 0), info = cls)
		mats <- p1$rand_bootstrap_draw_matrices(d, y0 = p1$y)
		expect_equal(p1$y[d[[1]]$i_b] + mats$noise_mat[, 1], noisy, tolerance = 1e-12, info = cls)
		expect_null(p1$rand_bootstrap_draw_matrices(d), info = cls)
		fast <- suppressWarnings(edi_test_removed_method(o1, "approximate_rand_bootstrap_distribution_beta_hat_T")(B = 25, delta = 0.3,
			transform_responses = "log", show_progress = FALSE, rand_bootstrap_draws = d))
		o2 <- get(cls)$new(des)
		p2 <- o2$.__enclos_env__$private
		unlockBinding("compute_fast_rand_bootstrap_distr", p2)
		p2$compute_fast_rand_bootstrap_distr <- function(...) NULL
		slow <- suppressWarnings(edi_test_removed_method(o2, "approximate_rand_bootstrap_distribution_beta_hat_T")(B = 25, delta = 0.3,
			transform_responses = "log", show_progress = FALSE, rand_bootstrap_draws = d))
		expect_true(all(is.finite(fast)), info = cls)
		expect_equal(fast, slow, tolerance = 1e-6, info = cls)
	}
})
