library(testthat)
library(EDI)

# Since 2026-10-20 compute_rand_two_sided_pval() always draws w vectors from the design (user decision):
# the Zhang exact-combined-test dispatch it used to take for Zhang-eligible incidence designs ignored the
# draws and was far more conservative (200 KK21stepwise nulls: reject@0.05 1% vs 3%, median p 0.82 vs 0.58).
# This file pins that InferenceIncidKKGCompRiskDiff/RiskRatio uses the draw-based path on a Zhang-eligible design: the p-value is finite, in (0, 1],
# reproducible under a fixed seed, a nonzero delta is refused for incidence (additive shifts are not defined
# for 0/1 outcomes), and the Zhang test is still reachable explicitly via type = "Zhang".

fx <- function(seed = 1L, n = 20L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "incidence", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	des$add_all_subject_responses(rbinom(n, 1, 0.5))
	des
}

check_draw_based_pval <- function(inf, info) {
	expect_true(inf$.__enclos_env__$private$should_use_zhang_incidence_randomization(), info = info)
	set.seed(11L); pv1 <- edi_result_strip(inf$compute_pval(delta = 0, procedure = edi_randomization(), control = edi_control(show_progress = FALSE)))
	set.seed(11L); pv2 <- edi_result_strip(inf$compute_pval(delta = 0, procedure = edi_randomization(), control = edi_control(show_progress = FALSE)))
	expect_true(is.finite(pv1) && pv1 > 0 && pv1 <= 1, info = info)
	expect_identical(pv1, pv2, info = info)
	expect_error(inf$compute_pval(delta = 0.3, procedure = edi_randomization(), control = edi_control(show_progress = FALSE)), class = "edi_unsupported_procedure_error", info = info)
	pz <- inf$compute_pval(delta = 0, procedure = edi_randomization(type = "Zhang"))
	expect_true(is.finite(pz) && pz > 0 && pz <= 1, info = info)
}

test_that("InferenceIncidKKGCompRiskDiff on a Zhang-eligible design: compute_rand_two_sided_pval() uses the randomization draws, is reproducible, refuses nonzero delta, and type = 'Zhang' still works", {
	inf <- InferenceIncidKKGCompRiskDiff$new(fx(1L), verbose = FALSE)
	check_draw_based_pval(inf, "InferenceIncidKKGCompRiskDiff")
})

test_that("InferenceIncidKKGCompRiskRatio on a Zhang-eligible design: compute_rand_two_sided_pval() uses the randomization draws, is reproducible, refuses nonzero delta, and type = 'Zhang' still works", {
	inf <- InferenceIncidKKGCompRiskRatio$new(fx(2L), verbose = FALSE)
	check_draw_based_pval(inf, "InferenceIncidKKGCompRiskRatio")
})
