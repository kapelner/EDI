library(testthat)
library(EDI)

# v1.1.0 (DECISION-v1.1.0-TODO-321): the KK CLMM classes fit natively; their ordinal::clmm engine
# (use_rcpp = FALSE) and its 'ordinal' constructor guard were removed. Every leaf constructs and fits with
# 'ordinal' (mocked as) unavailable, and passing use_rcpp is an unused-argument error.

test_that("the KK CLMM leaves construct and fit without 'ordinal' and refuse use_rcpp", {
	set.seed(1L)
	n <- 30L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	des$add_all_subject_responses(sample(1:4, n, replace = TRUE))
	for (cls in list(InferenceOrdinalKKCLMM, InferenceOrdinalKKCLMMProbit, InferenceOrdinalKKCLMMCauchit, InferenceOrdinalKKCLMMCloglog)) {
		with_mocked_bindings(
			check_package_installed = function(pkg, ...) !identical(pkg, "ordinal"),
			.package = "EDI",
			code = {
				inf <- cls$new(des, verbose = FALSE)
				expect_true(is.numeric(suppressWarnings(inf$compute_estimate(estimate_only = TRUE))))
			}
		)
		expect_false("use_rcpp" %in% names(formals(cls$public_methods$initialize)))
		expect_error(cls$new(des, use_rcpp = FALSE, verbose = FALSE), "unused argument")
	}
})
