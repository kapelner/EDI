library(testthat)
library(EDI)

# v1.2.0-TODO-281: the KK rank-regression classes run on EDI's native Gehan kernel; aftgee is no longer
# needed (it was a Suggests package whose absence made InferenceSurvivalKKRankRegrIVWC stop in its
# constructor). With every Suggests package mocked as unavailable both classes construct and fit, and
# the registry lists no required package for them.

test_that("the KK rank-regression classes construct and fit with every Suggests package (mocked as) unavailable", {
	skip_if_no_gehan_aft_kernel()
	set.seed(1L)
	n <- 40L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "survival", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	des$add_all_subject_responses(rexp(n, exp(-0.3 * w)))
	with_mocked_bindings(
		check_package_installed = function(...) FALSE,
		.package = "EDI",
		code = {
			for (cls in c("InferenceSurvivalKKRankRegrIVWC", "InferenceSurvivalKKRankRegrOneLik")) {
				inf <- get(cls)$new(des, verbose = FALSE)
				expect_true(is.finite(suppressWarnings(inf$compute_estimate())), info = cls)
			}
		}
	)
	for (cls in c("InferenceSurvivalKKRankRegrIVWC", "InferenceSurvivalKKRankRegrOneLik")) {
		expect_length(EDI:::missing_required_packages_for_inference_class(cls), 0L)
		expect_null(EDI:::EDI_INFERENCE_REQUIRED_PACKAGES[[cls]])
	}
})
