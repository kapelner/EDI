library(testthat)
library(EDI)

# DECISION-v1.2.0-TODO-282e: with left-/interval-censored data and n <= 20 the interval-censored score
# test takes its exact permutation path, which reports no statistic; InferenceSurvivalLogRank /
# InferenceSurvivalGehanWilcox compute_estimate() used to error ("missing value where TRUE/FALSE
# needed"). Now: the estimate as usual, an NA standard error (Wald CI NA with the standard warning) and
# the exact permutation p-value.

skip_if_no_turnbull_native()
E = asNamespace("EDI")

small_ic_design = function(n = 16L, seed = 3L) {
	set.seed(seed)
	des = DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	yL = runif(n, 0, 3); yR = yL + runif(n, 0.5, 3)
	des$add_all_subject_responses(ys = rep(NA_real_, n), y_Ls = yL, y_Rs = yR)
	des
}

for (spec in list(list(cls = "InferenceSurvivalLogRank", scores = "logrank1", test = "log_rank"),
		list(cls = "InferenceSurvivalGehanWilcox", scores = "wmw", test = "native"))) {
	test_that(paste(spec$cls, "on n <= 20 interval-censored data: estimate, NA SE, exact p-value"), {
		des = small_ic_design()
		yL = des$get_y_L(); yR = des$get_y_R(); w = des$get_w()
		ref = E$edi_ictest(yL, yR, w, scores = spec$scores)
		expect_identical(ref$algorithm, "exact.network")
		expect_null(ref$statistic)
		inf = get(spec$cls)$new(des, verbose = FALSE)
		est = inf$compute_estimate()
		expect_equal(est, E$ictest_treatment_minus_control_sign(ref) * ref$estimate, tolerance = 1e-12)
		p = EDI:::edi_result_strip(inf$compute_pval(procedure = edi_asymp(test = spec$test)))
		expect_identical(p, ref$p.value)
		ci = suppressWarnings(get(spec$cls)$new(des, verbose = FALSE)$compute_ci(procedure = edi_wald()))
		expect_true(all(is.na(ci)))
		expect_warning(get(spec$cls)$new(des, verbose = FALSE)$compute_ci(procedure = edi_wald()))
	})
}
