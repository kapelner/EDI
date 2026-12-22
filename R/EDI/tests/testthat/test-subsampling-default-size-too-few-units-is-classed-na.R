# v1.0.7-TODO-18 (found by the public argument-combination sweep): with the default subsample size on a design
# with too few units, the valid range max(5, p + 2) <= b <= n_units / 2 is empty, and subsampling stopped with
# "b must satisfy 5 <= b <= 4". That is a data-dependent failure, so it is now NA with a classed reason and a
# warning naming a procedure that runs; an explicit out-of-range b is still an argument error.

subsampling_tiny_inference = function(n = 8L) {
	set.seed(1L)
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous")
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rnorm(n))
	InferenceAllSimpleAverageDiff$new(des)
}

test_that("default-size subsampling on too few units is NA with a classed warning, for the p-value and the CI", {
	inf = subsampling_tiny_inference()
	expect_warning(p <- edi_result_strip(inf$compute_pval(procedure = edi_subsampling())), "subsampling_too_few_units",
		class = "edi_procedure_na_warning")
	expect_true(is.na(p))
	expect_warning(ci <- edi_result_strip(inf$compute_ci(procedure = edi_subsampling())), "edi_wald",
		class = "edi_procedure_na_warning")
	expect_true(all(is.na(ci)))
	# The advice runs (the bootstrap would not: with 8 subjects some resamples leave an arm empty).
	expect_true(is.finite(edi_result_strip(inf$compute_pval(procedure = edi_wald()))))
	expect_true(is.finite(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 99L)))))
})

test_that("an explicit out-of-range b is still an argument error", {
	expect_error(subsampling_tiny_inference()$compute_pval(procedure = edi_subsampling(b = 3L)), "b must satisfy")
})

test_that("default-size subsampling still runs when the units allow it", {
	p = suppressWarnings(edi_result_strip(subsampling_tiny_inference(60L)$compute_pval(procedure = edi_subsampling(B = 99L))))
	expect_true(is.finite(p))
})
