# Untested-code audit, 2026-12-22: covers
# R/EDI/R/inference_incidence_KK_cond_logit_glmm_abstract.R:219-219 (get_standard_error; region
# unt-80823bfbf023).
# Reference: stats::glm(binomial) without an intercept on the discordant-pair rows gives the SE of
# the conditional-logit treatment coefficient. For the guard, the documented NA_real_ return when no
# SE is cached.
# Verified on commit 95196c7b25d0 under pkgload::load_all(compile = FALSE): passed; executed 1 of 1
# target lines (5.9 s).

library(testthat)
library(EDI)

test_that("KK cond-logit get_standard_error matches the glm SE on discordant pairs and returns NA when no SE is cached", {
	set.seed(4021L)
	n <- 120L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "incidence", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	des$add_all_subject_responses(rbinom(n, 1L, plogis(-0.2 + 0.6 * w + 0.5 * X$x1)))
	inf <- InferenceIncidKKCondLogitGLMMIVWC$new(des, verbose = FALSE)
	priv <- inf$.__enclos_env__$private

	# Ordinary path: the IVWC likelihood is conditional logit on the discordant pairs, i.e. a
	# no-intercept logistic regression of 'treated member is the success' on (1, x_T - x_C).
	se <- priv$get_standard_error()
	expect_true(is.finite(se) && se > 0)
	d <- priv$prepare_clogit_reservoir_logit_data()
	Z <- as.matrix(d$X_disc)
	ref_fit <- suppressWarnings(stats::glm(d$y_disc ~ 0 + Z, family = stats::binomial()))
	ref_se <- unname(stats::coef(summary(ref_fit))[1L, 2L])
	# glm's IRLS and EDI's native solver both converge far below 1e-6 on this smooth fit.
	expect_equal(se, ref_se, tolerance = 1e-5)

	# Guard: shared() leaves no SE behind -> NA_real_, not NULL / numeric(0).
	unlockBinding("shared", priv)
	priv$shared <- function(estimate_only = FALSE) invisible(NULL)
	priv$cached_values$s_beta_hat_T <- NULL
	expect_identical(priv$get_standard_error(), NA_real_)
	priv$cached_values$s_beta_hat_T <- numeric(0)
	expect_identical(priv$get_standard_error(), NA_real_)
})
