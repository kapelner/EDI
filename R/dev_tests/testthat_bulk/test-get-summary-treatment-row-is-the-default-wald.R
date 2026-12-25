library(testthat)
library(EDI)

# v1.0.7-TODO-296: the treatment row of the no-argument get_summary() table must show compute_estimate(), and the SE and
# p-value of the default Wald. test-count-get-summary-treatment-se-matches-wald.R covers the two-part count classes, whose
# row is called "conditional:w"; here the classes whose table showed another SE or the opposite sign.

make_design = function(response_type, kk = FALSE, n = 100L) {
	set.seed(5)
	des = (if (kk) DesignSeqOneByOneKK14 else DesignSeqOneByOneBernoulli)$new(n = n, response_type = response_type, verbose = FALSE)
	X = data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	eta = 0.4 * des$get_w() + 0.8 * X$x1
	des$add_all_subject_responses(switch(response_type, continuous = eta + rnorm(n), incidence = rbinom(n, 1, plogis(eta)),
		count = rpois(n, exp(eta)), ordinal = as.integer(cut(eta + rlogis(n), c(-Inf, -0.5, 0.8, Inf)))))
	des
}
summary_table = function(inf) {
	capture.output(tab <- inf$get_summary())
	tab
}

test_that("the treatment row agrees with compute_estimate(), compute_se(), compute_pval() and compute_ci()", {
	cases = list(InferenceAllSimpleMeanDiffPooledVar = "continuous", InferenceContinOLS = "continuous", InferenceIncidWald = "incidence",
		InferenceIncidLogRegr = "incidence", InferenceCountPoisson = "count", InferenceOrdinalPropOddsRegr = "ordinal")
	for (cls in names(cases)) {
		inf = get(cls)$new(make_design(cases[[cls]]), verbose = FALSE)
		tab = summary_table(inf)
		row = tab[grep("^(w|treatment)$", rownames(tab)), ]
		expect_equal(unname(row[1L]), as.numeric(inf$compute_estimate()), tolerance = 1e-8, info = cls)
		expect_equal(unname(row[2L]), as.numeric(inf$compute_se()), tolerance = 1e-8, info = cls)
		expect_equal(unname(row[4L]), as.numeric(inf$compute_pval()), tolerance = 1e-8, info = cls)
		expect_equal(unname(row[5:6]), as.numeric(inf$compute_ci()), tolerance = 1e-8, info = cls)
	}
})

test_that("the ordinal KK GEE table has the estimate's sign, for the covariates too", {
	inf = InferenceOrdinalKKGEE$new(make_design("ordinal", kk = TRUE), verbose = FALSE)
	tab = summary_table(inf)
	expect_equal(unname(tab["w", 1L]), as.numeric(inf$compute_estimate()), tolerance = 1e-8)
	expect_equal(unname(tab["w", 2L]), as.numeric(inf$compute_se()), tolerance = 1e-8)
	expect_equal(unname(tab["w", 4L]), as.numeric(inf$compute_pval()), tolerance = 1e-8)
	# the data have a slope of +0.8 toward higher categories
	expect_gt(tab["x1", 1L], 0.3)
	expect_gt(tab["x1", 3L], 0)
	expect_lt(tab["beta10", 1L], tab["beta20", 1L])
})
