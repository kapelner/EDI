# v1.0.7-TODO-108: a null on the boundary of every interval is inside.
test_that("Newcombe p-values are one at both boundary estimates", {
	n = 20L
	w = rep(c(1, 0), length.out = n)
	for (delta in c(-1, 1)) {
		des = DesignSeqOneByOneBernoulli$new(n = n, response_type = "incidence")
		for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = i / 10))
		des$overwrite_all_subject_assignments(w)
		des$add_all_subject_responses(if (delta == 1) w else 1 - w)
		inf = InferenceIncidNewcombeRiskDiff$new(des)
		expect_equal(inf$compute_estimate(), delta)
		ci = inf$compute_ci(alpha = 0.05, procedure = edi_asymp(test = "native"))
		expect_lte(ci[1L], delta)
		expect_gte(ci[2L], delta)
		expect_equal(edi_result_strip(inf$compute_pval(delta = delta, procedure = edi_asymp(test = "native"))), 1)
	}
})
