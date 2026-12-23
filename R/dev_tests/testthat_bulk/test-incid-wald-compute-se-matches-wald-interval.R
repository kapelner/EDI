library(testthat)
library(EDI)

# v1.1.0-TODO-294 (unified Wald SE): InferenceIncidWald documents the unpooled two-proportion SE
# sqrt(p_T(1-p_T)/n_T + p_C(1-p_C)/n_C), and its Wald interval and p-value use it. compute_se()
# returned instead the Welch SE (sample variances with n - 1) that the shared mean-difference fit
# caches as s_beta_hat_T, so the interval's half-width was not z * compute_se() (1.919 x on the
# unified-API golden fixture; found 2026-12-06). compute_se() must be the SE the interval uses.

make_incid_wald_se_design <- function(n, seed) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	w <- as.integer(des$get_w() == 1)
	des$add_all_subject_responses(rbinom(n, 1, plogis(-0.2 + 0.7 * w)))
	des
}

test_that("InferenceIncidWald compute_se() is the unpooled two-proportion SE its Wald interval and p-value use", {
	for (cfg in list(c(48L, 1L), c(100L, 2L), c(400L, 3L))) {
		des <- make_incid_wald_se_design(cfg[1], cfg[2])
		w <- des$get_w()
		y <- des$get_y()
		p_t <- mean(y[w == 1])
		p_c <- mean(y[w == 0])
		se_ref <- sqrt(p_t * (1 - p_t) / sum(w == 1) + p_c * (1 - p_c) / sum(w == 0))
		est_ref <- p_t - p_c
		info <- paste("n =", cfg[1])

		inf <- InferenceIncidWald$new(des, verbose = FALSE)
		se_auto <- edi_result_strip(inf$compute_se())
		se_wald <- edi_result_strip(inf$compute_se(procedure = edi_wald()))
		ci <- as.numeric(edi_result_strip(inf$compute_ci(procedure = edi_wald())))
		pval <- edi_result_strip(inf$compute_pval(procedure = edi_wald()))

		expect_equal(se_wald, se_ref, tolerance = 1e-12, info = info)
		expect_equal(se_auto, se_ref, tolerance = 1e-12, info = info)
		expect_equal(diff(ci) / 2 / se_wald, qnorm(0.975), tolerance = 1e-10, info = info)
		expect_equal(mean(ci), est_ref, tolerance = 1e-12, info = info)
		expect_equal(pval, 2 * pnorm(-abs(est_ref / se_wald)), tolerance = 1e-10, info = info)
		# the explicit-df path uses compute_se()'s SE too
		ci_df <- as.numeric(edi_result_strip(inf$compute_ci(procedure = edi_wald(df = 30))))
		expect_equal(diff(ci_df) / 2 / se_wald, qt(0.975, 30), tolerance = 1e-10, info = info)
	}
})
