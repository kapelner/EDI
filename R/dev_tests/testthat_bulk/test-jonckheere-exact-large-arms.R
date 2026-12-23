library(testthat)
library(EDI)

# v1.0.7-TODO-282: exact_jonckheere_terpstra_pval_cpp() computed 2 * n_treat * n_control in an int, which
# overflows from 32,768 subjects per arm; 33,000 per arm stopped with "vector::_M_fill_append". The asymptotic
# components in R had the same problem with n_treat * n_control from 46,341 per arm (NA with a warning).

jt_exact <- function(y, w) EDI:::exact_jonckheere_terpstra_pval_cpp(y, w)

test_that("fully tied responses have exact p-value 1 at any arm size", {
	for (n_arm in c(1L, 2L, 7L, 100L, 33000L)) {
		got <- jt_exact(rep(4L, 2L * n_arm), rep(0:1, n_arm))
		expect_identical(got$stat2, n_arm * n_arm, info = paste("n_arm", n_arm))
		expect_identical(got[c("superiority", "p_lower", "p_upper", "p_exact")],
			list(superiority = 0.5, p_lower = 1, p_upper = 1, p_exact = 1), info = paste("n_arm", n_arm))
	}
	# n_treat * n_control no longer fits in an integer.
	got <- jt_exact(rep(4L, 100000L), rep(0:1, 50000L))
	expect_identical(got$stat2, 50000 * 50000)
	expect_identical(got$p_exact, 1)
})

test_that("arms too large for the exact table are refused with an error that names asymptotic inference", {
	# One untied subject: only two count vectors, so the 1,000,000-allocation limit does not apply.
	y <- c(rep(1L, 65999L), 2L)
	expect_error(jt_exact(y, rep(0:1, 33000L)), "exact enumeration exceeds the memory limit.*use asymptotic inference")
})

test_that("the exact p-value with one untied subject is unchanged below the limit", {
	n_arm <- 2000L
	got <- jt_exact(c(rep(1L, 2L * n_arm - 1L), 2L), rep(0:1, n_arm))
	# The untied subject is treated with probability 1/2: U exceeds n_arm^2 / 2 by n_arm / 2, or falls short by it.
	expect_identical(got$stat2, n_arm * n_arm + n_arm)
	expect_equal(got$p_upper, 0.5, tolerance = 1e-9)
	expect_equal(got$p_lower, 1, tolerance = 1e-9)
})

jt_object_with_arms <- function(y, w) {
	des <- DesignFixedBernoulli$new(n = 10L, response_type = "ordinal", seed = 1L, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = 1:10))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rep(1:2, 5L))
	inf <- InferenceOrdinalJonckheereTerpstraTest$new(des, verbose = FALSE)
	p <- inf$.__enclos_env__$private
	p$y <- y
	p$w <- w
	p
}

test_that("the class warns and returns the asymptotic p-value when the exact table would be too large", {
	p <- jt_object_with_arms(c(rep(1L, 65999L), 2L), rep(0:1, 33000L))
	expect_warning(p$compute_exact_jt_components(), "using the asymptotic normal p-value")
	z <- p$cached_values$beta_hat_T / p$cached_values$s_beta_hat_T
	expect_true(is.finite(z))
	expect_equal(p$cached_values$p_exact, 2 * stats::pnorm(-abs(z)))
})

test_that("the asymptotic components do not overflow with 50,000 subjects per arm", {
	n_arm <- 50000L
	p <- jt_object_with_arms(rep(1:2, each = n_arm), rep(0:1, n_arm))
	expect_no_warning(p$compute_asymptotic_jt_components())
	expect_equal(p$cached_values$beta_hat_T, 0)
	expect_equal(p$cached_values$s_beta_hat_T, sqrt((2 * n_arm + 1) / 12) / n_arm)
})
