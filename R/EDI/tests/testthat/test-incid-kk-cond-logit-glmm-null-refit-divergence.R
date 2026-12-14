# v1.0.7-TODO-21: InferenceIncidKKCondLogitGLMMOneLik's stacked logistic null refit
# (glm.fit) could jump to |coef| ~ 1e15 when warm-started near a quasi-separated
# profile during LR / score CI inversion. glm.fit still reported converged = TRUE
# (binomial()'s clamped mu makes its deviance stationary), so the degenerate fit
# seeded every later refit and was memoized at delta = 0: the LR / score p-value
# computed after the CI was exactly 0 (calibration campaign 2026-11-15-e36c7710,
# LR size 0.18-0.20 and score size 0.29 at n = 50 on matched designs).
# v1.1.0-TODO-200: the class now fits with the native logistic kernel (L-BFGS by default) instead of
# glm.fit; the same stationarity check guards its warm-started refits, so these tests still apply.
library(testthat)
library(EDI)

# The 12 discordant pairs of calibration replicate 1 (incidence, DesignFixedBinaryMatch,
# n = 50, null): treated x minus control x, and whether the treated member is the success.
make_cond_logit_divergence_design = function() {
	d = matrix(c(
		 0.94788167, -0.47102956, -0.74316471,
		-0.25838837, -0.11918301, -0.38207338,
		-0.16703147, -0.08094173,  0.43804187,
		-0.51295613, -1.10137883,  1.35426298,
		 0.18495075, -1.01610425, -0.72213729,
		 0.09907769,  0.08090517,  1.31198591,
		 0.02368602, -0.06598189,  0.78233877,
		-0.77665230,  0.65516883,  1.01854686,
		-0.64851079,  0.26809779,  0.64714568,
		 0.64631202,  0.50131322, -0.56637180,
		-0.01497334,  0.02385369,  0.03525191,
		 0.55627676,  1.41642416,  0.78454279), ncol = 3, byrow = TRUE)
	y_t = c(1, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 1)
	k = nrow(d)
	X = data.frame(x1 = numeric(2 * k), x2 = numeric(2 * k), x3 = numeric(2 * k))
	X[seq(1, 2 * k, by = 2), ] = d
	des = DesignFixedBinaryMatch$new(response_type = "incidence", n = 2 * k,
		m = rep(seq_len(k), each = 2L), design_formula = ~ ., verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects(rep(c(1, 0), k))
	des$add_all_subject_responses(as.vector(rbind(y_t, 1 - y_t)))
	des
}

test_that("a warm start near separation does not yield a degenerate 'converged' null refit", {
	des = make_cond_logit_divergence_design()
	inf = InferenceIncidKKCondLogitGLMMOneLik$new(des, verbose = FALSE)
	expect_equal(as.numeric(inf$compute_estimate()), -1.315107, tolerance = 1e-5)
	pr = inf$.__enclos_env__$private
	a = pr$cached_values$likelihood_test_context$a
	skip_if(is.null(a) || ncol(a$Z) != 4L)
	# This start (the CI search's previous null refit) sent glm.fit to |coef| ~ 1e15.
	fit = pr$fit_clogit_reservoir_logit(a, delta = -6.575533, start = c(-3.95, 15.46, 4.96, 12.76))
	expect_true(isTRUE(fit$converged))
	expect_lt(max(abs(fit$params)), 1e3)
	expect_lt(fit$neg_loglik, 10)
})

test_that("LR and score p-values are the same whether or not their CI was computed first", {
	des = make_cond_logit_divergence_design()
	for (tt in c("lik_ratio", "score")) {
		fresh = InferenceIncidKKCondLogitGLMMOneLik$new(des, verbose = FALSE)
		p_fresh = suppressWarnings(edi_result_strip(fresh$compute_pval(procedure = tt)))
		after = InferenceIncidKKCondLogitGLMMOneLik$new(des, verbose = FALSE)
		ci = suppressWarnings(after$compute_ci(alpha = 0.05, procedure = tt))
		p_after = suppressWarnings(edi_result_strip(after$compute_pval(procedure = tt)))
		expect_true(is.finite(p_fresh), info = tt)
		expect_gt(p_after, 0.05)
		expect_equal(p_after, p_fresh, tolerance = 1e-6, info = tt)
		if (identical(tt, "lik_ratio")) {
			expect_true(all(is.finite(ci)))
			expect_true(ci[[1L]] < 0 && ci[[2L]] > 0)
		}
	}
})
