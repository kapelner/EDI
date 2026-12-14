library(testthat)
library(EDI)

# Two final entries in this stretch's "optional package required" guard sweep:
#   1. InferenceSurvivalKKRankRegrIVWC's own initialize() (inference_survival_KK_rank_regr_ivwc_
#      abstract.R) guards on check_package_installed("aftgee") -- "Package 'aftgee' is required for
#      InferenceSurvivalKKRankRegrIVWC. Please install it." The class's 4 existing references
#      (test-kk-rank-regr-ivwc-weighted-passthrough-reference.R, migration-golden, etc.) all run with
#      the real aftgee package installed, so this branch was never exercised.
#   (A second test covered fast_coxph_regression()'s glmnet engine guard; that engine was removed by
#   DECISION-v1.1.0-TODO-321.)
# A codebase-wide grep confirmed neither exact message had any test reference anywhere. Both reached
# via with_mocked_bindings(check_package_installed = function(...) FALSE, .package = "EDI"), the same
# established pattern used for the nbpMatching/quantreg/geepack/icenReg/blockTools/anticlust "package
# unavailable" guards closed earlier in this stretch.

test_that("InferenceSurvivalKKRankRegrIVWC errors with the documented message when aftgee is (mocked as) unavailable", {
	set.seed(1L)
	n <- 20L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "survival", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	des$add_all_subject_responses(rexp(n, exp(0.3 * w)))

	with_mocked_bindings(
		check_package_installed = function(...) FALSE,
		.package = "EDI",
		code = {
			expect_error(
				InferenceSurvivalKKRankRegrIVWC$new(des, verbose = FALSE),
				"Package 'aftgee' is required for InferenceSurvivalKKRankRegrIVWC. Please install it.",
				fixed = TRUE
			)
		}
	)
})
