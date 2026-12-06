library(testthat)
library(EDI)

# v1.0.7-TODO-137: get_summary()'s treatment SE must be the SE the Wald CI uses.
# ZIP / HurdlePoisson used to print the model-based fit$vcov SE while the Wald path
# uses a sandwich; InferenceCountHurdleNegBin cached no table, so every SE was NA,
# the hurdle part was missing and the labels differed from HurdlePoisson's; KK
# GLMM (use_rcpp = FALSE) printed glmmTMB's model SE while its Wald SE is the larger
# of the model and jackknife SEs.

sse_wald_se = function(inf, alpha = 0.05) {
	ci = inf$compute_ci(alpha = alpha, procedure = edi_wald())
	unname((ci[2L] - ci[1L]) / (2 * stats::qnorm(1 - alpha / 2)))
}

sse_treatment_se = function(tab) {
	row = grep("(^|:)(w|treatment)$", rownames(tab))[1L]
	unname(tab[row, 2L])
}

sse_zero_augmented_design = function(seed = 137L, n = 120L) {
	set.seed(seed)
	des = DesignSeqOneByOneBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
	y = ifelse(rbinom(n, 1, 0.35) == 1, 0L, 1L + rnbinom(n, mu = 4, size = 2))
	des$add_all_subject_responses(y)
	des
}

test_that("zero-augmented count classes: get_summary treatment SE equals the Wald SE, in any call order", {
	skip_on_cran()
	des = sse_zero_augmented_design()
	classes = c("InferenceCountZeroInflatedPoisson", "InferenceCountHurdlePoisson",
		"InferenceCountZeroInflatedNegBin", "InferenceCountHurdleNegBin")
	for (cl in classes) {
		for (order in c("estimate_only_first", "estimate_first", "ci_first")) {
			inf = get(cl)$new(des, model_formula = ~ x1 + x2)
			if (order == "estimate_only_first") inf$compute_estimate(estimate_only = TRUE)
			if (order == "estimate_first") inf$compute_estimate()
			if (order == "ci_first") inf$compute_ci(procedure = edi_wald())
			capture.output(tab <- inf$get_summary())
			se_summary = sse_treatment_se(tab)
			se_wald = sse_wald_se(inf)
			label = paste(cl, order)
			expect_true(is.finite(se_summary) && se_summary > 0, info = label)
			expect_equal(se_summary, se_wald, tolerance = 1e-6, info = label)
			# The summary's z statistic is the Wald one.
			row = grep(":w$", rownames(tab))[1L]
			expect_equal(unname(tab[row, 3L]), unname(tab[row, 1L]) / se_wald, tolerance = 1e-6, info = label)
		}
	}
})

test_that("InferenceCountHurdleNegBin's summary has HurdlePoisson's row labels and finite SEs", {
	skip_on_cran()
	des = sse_zero_augmented_design()
	capture.output(tab_nb <- InferenceCountHurdleNegBin$new(des, model_formula = ~ x1 + x2)$get_summary())
	capture.output(tab_p <- InferenceCountHurdlePoisson$new(des, model_formula = ~ x1 + x2)$get_summary())
	expect_identical(rownames(tab_nb), rownames(tab_p))
	expect_identical(colnames(tab_nb), colnames(tab_p))
	expect_true(all(is.finite(tab_nb[, 2L]) & tab_nb[, 2L] > 0))
	expect_true(any(startsWith(rownames(tab_nb), "hurdle:")))
	# DECISION-v1.0.7-TODO-137: both print the hurdle part as P(Y > 0), so the
	# hurdle: rows agree in sign (and, on this data, closely in value).
	h = startsWith(rownames(tab_p), "hurdle:")
	expect_equal(sign(unname(tab_nb[h, 1L])), sign(unname(tab_p[h, 1L])))
	expect_equal(unname(tab_nb[h, 1L]), unname(tab_p[h, 1L]), tolerance = 0.05)
})

test_that("InferenceCountKKGLMM: get_summary treatment SE equals the Wald SE for both backends", {
	skip_on_cran()
	skip_if_not_installed("glmmTMB")
	set.seed(2L)
	n = 120L
	des = DesignSeqOneByOneKK14$new(n = n, response_type = "count", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
	des$add_all_subject_responses(rpois(n, 3))
	for (use_rcpp in c(TRUE, FALSE)) {
		inf = InferenceCountKKGLMM$new(des, use_rcpp = use_rcpp)
		capture.output(tab <- inf$get_summary())
		se_summary = sse_treatment_se(tab)
		label = paste("use_rcpp =", use_rcpp)
		expect_true(is.finite(se_summary) && se_summary > 0, info = label)
		expect_equal(se_summary, sse_wald_se(inf), tolerance = 1e-6, info = label)
	}
})
