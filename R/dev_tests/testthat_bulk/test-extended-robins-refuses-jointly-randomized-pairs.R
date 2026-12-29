library(testthat)
library(EDI)

# InferenceIncidExtendedRobins needs blocks randomized independently of each other. DesignFixedMatchingGreedyPairSwitching
# has blocks (its pairs) but assigns all of them jointly, so the class refuses it; ordinary matched pairs stay available.

robins_pairs_design = function(generator) {
	set.seed(1)
	des = generator$new(n = 16L, response_type = "incidence")
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(16), x2 = rnorm(16)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(16, 1, 0.5))
	des
}

test_that("Extended Robins refuses the greedy pair-switching design and says what to use", {
	des = robins_pairs_design(DesignFixedMatchingGreedyPairSwitching)
	expect_error(InferenceIncidExtendedRobins$new(des), "randomized independently.*InferenceIncidCMH")
	expect_true(is.finite(InferenceIncidCMH$new(des)$compute_se()))
})

test_that("Extended Robins still accepts matched pairs and blocks that are randomized independently", {
	expect_no_error(InferenceIncidExtendedRobins$new(robins_pairs_design(DesignFixedBinaryMatch)))
	expect_no_error(InferenceIncidExtendedRobins$new(robins_pairs_design(DesignFixediBCRD)))
})
