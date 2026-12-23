library(testthat)
library(EDI)

# v1.2.0-TODO-282: the left-/interval-censored paths of InferenceSurvivalKMDiff,
# InferenceSurvivalRestrictedMeanDiff, InferenceSurvivalLogRank and InferenceSurvivalGehanWilcox
# used to dispatch through the 'interval' package (Suggests, needing Bioconductor's 'Icens') and
# refused with an install message when it was missing. They now run on EDI's native port, so they
# must estimate with every Suggests package reported missing.

skip_if_no_turnbull_native()

ic_fx <- function(seed = 3006L, n = 60L) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	yL <- runif(n, 0, 3); yR <- yL + runif(n, 0.5, 3)
	des$add_all_subject_responses(ys = rep(NA_real_, n), y_Ls = yL, y_Rs = yR)
	des
}

test_that("the four interval-censored survival classes estimate with no Suggests package available", {
	des <- ic_fx()
	for (cls in c("InferenceSurvivalKMDiff", "InferenceSurvivalRestrictedMeanDiff",
			"InferenceSurvivalLogRank", "InferenceSurvivalGehanWilcox")) {
		inf <- get(cls)$new(des, verbose = FALSE)
		expect_true(inf$.__enclos_env__$private$has_general_censoring, info = cls)
		est <- with_mocked_bindings(
			check_package_installed = function(pkg) FALSE,
			.package = "EDI",
			suppressWarnings(inf$compute_estimate())
		)
		expect_true(is.numeric(est) && length(est) == 1L && is.finite(est), info = cls)
	}
})
