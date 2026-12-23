library(testthat)
library(EDI)

# v1.1.0-TODO-294 (unified Wald SE): InferenceIncidCMH and InferenceIncidExtendedRobins compose the
# SimpleMeanDifference fit, which caches the Welch SE as s_beta_hat_T. Their own SE (the CMH / Robins
# block SE) overwrote it only when their Wald CI or p-value ran, so on a fresh object compute_se()
# returned the Welch SE, and the same call after compute_ci() returned the class's SE (found
# 2026-12-06). compute_se() must be the class's own SE whatever ran before it.

make_blocked_incidence_design <- function(n, seed) {
	set.seed(seed)
	X <- data.frame(x1 = rnorm(n), stratum = factor(rep(c("a", "b"), each = n / 2L)))
	des <- DesignFixedBlocking$new(strata_cols = "stratum", response_type = "incidence", n = n, seed = seed, verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- as.integer(des$get_w() == 1)
	des$add_all_subject_responses(rbinom(n, 1, plogis(-0.2 + 0.7 * w + 0.5 * X$x1)))
	des
}

for (cls in c("InferenceIncidCMH", "InferenceIncidExtendedRobins")) {
	test_that(paste(cls, "compute_se() is the SE its Wald interval uses, on a fresh object and after the interval"), {
		gen <- get(cls, envir = asNamespace("EDI"))
		for (cfg in list(c(48L, 1L), c(96L, 2L))) {
			des <- make_blocked_incidence_design(cfg[1], cfg[2])
			info <- paste(cls, "n =", cfg[1])

			fresh <- gen$new(des, verbose = FALSE)
			se_fresh <- edi_result_strip(fresh$compute_se(procedure = edi_wald()))

			inf <- gen$new(des, verbose = FALSE)
			est <- as.numeric(edi_result_strip(inf$compute_estimate()))[1L]
			ci <- as.numeric(edi_result_strip(inf$compute_ci(procedure = edi_wald())))
			pval <- edi_result_strip(inf$compute_pval(procedure = edi_wald()))
			se_after <- edi_result_strip(inf$compute_se(procedure = edi_wald()))

			expect_equal(se_fresh, se_after, tolerance = 1e-12, info = info)
			expect_equal(diff(ci) / 2 / se_fresh, qnorm(0.975), tolerance = 1e-10, info = info)
			expect_equal(mean(ci), est, tolerance = 1e-12, info = info)
			expect_equal(pval, 2 * pnorm(-abs(est / se_fresh)), tolerance = 1e-10, info = info)
		}
	})
}
