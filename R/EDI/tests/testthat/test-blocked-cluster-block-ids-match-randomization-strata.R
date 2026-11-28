# v1.0.7-TODO-101: DesignFixedBlockedCluster always randomizes within the strata formed
# from strata_cols, so set_m() / add_all_subject_matched_pair_ids() must not record block
# ids that disagree with those strata (block-aware inference reads get_block_ids()).

make_blocked_cluster_design = function(){
	n = 40
	X = data.frame(
		x1 = seq_len(n) / n,
		x2 = factor(rep(1:2, each = 20)),
		cl = factor(rep(1:20, each = 2))
	)
	des = DesignFixedBlockedCluster$new(n = n, response_type = "continuous",
		strata_cols = "x2", cluster_col = "cl", seed = 1)
	des$add_all_subjects_to_experiment(X)
	des
}

test_that("set_m() refuses block ids that disagree with strata_cols", {
	des = make_blocked_cluster_design()
	expect_error(des$set_m(rep(1:4, each = 10)), "disagree with the strata")
	# nothing was stored, so the design still reports the randomization strata
	expect_equal(des$get_block_ids(), rep(1:2, each = 20))
})

test_that("add_all_subject_matched_pair_ids() refuses block ids that disagree with strata_cols", {
	des = make_blocked_cluster_design()
	expect_error(des$add_all_subject_matched_pair_ids(rep(1:4, each = 10)), "disagree with the strata")
})

test_that("set_m() accepts a relabelling of the strata_cols blocks", {
	des = make_blocked_cluster_design()
	des$set_m(rep(c(7L, 3L), each = 20))
	expect_equal(des$get_block_ids(), rep(c(7L, 3L), each = 20))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	# the analysis strata equal the randomization strata: half the clusters treated per block
	expect_equal(as.integer(tapply(w, des$get_block_ids(), sum)), c(10L, 10L))
})

test_that("set_m() before the subjects are added errors on DesignFixedBlockedCluster", {
	des = DesignFixedBlockedCluster$new(n = 40, response_type = "continuous",
		strata_cols = "x2", cluster_col = "cl")
	expect_error(des$set_m(rep(1:2, each = 20)), "needs all subjects added first")
})

test_that("other blocking designs keep accepting set_m() ids", {
	des = DesignFixedBlocking$new(n = 8, response_type = "continuous", strata_cols = "x2")
	des$add_all_subjects_to_experiment(data.frame(x1 = 1:8, x2 = factor(rep(1:2, each = 4))))
	expect_silent(des$set_m(rep(1:4, each = 2)))
	expect_equal(des$get_block_ids(), rep(1:4, each = 2))
})
