# Untested-code audit, 2026-12-22: covers R/EDI/R/design_blocking_abstract.R:25-25
# (is_complete_blocking_design; region unt-748f608ca7f9).
# Reference: The documented contract of DesignFixedBlocking$is_complete_blocking_design
# (design_blocking_abstract.R:371-380): it returns FALSE rather than an error when the design is not
# a blocking design, and TRUE when every block id is finite and positive. DesignFixediBCRD's
# constructor (design_fixed_ibcrd.R:90-93) sets the one-block ids only when n is given.
# Verified on commit 95196c7b25d0 under pkgload::load_all(compile = FALSE): passed; executed 1 of 1
# target lines (5.5 s).

library(testthat)
library(EDI)

test_that("is_complete_blocking_design is FALSE for an iBCRD built without n and TRUE once n makes it a one-block design", {
	set.seed(7)
	n <- 10L
	X <- data.frame(x1 = rnorm(n))

	# Without n, iBCRD composes BlockingStructure but is not blocking-capable.
	des_free <- DesignFixediBCRD$new(response_type = "continuous")
	des_free$add_all_subjects_to_experiment(X)
	expect_false(des_free$is_blocking_design())
	res_free <- des_free$is_complete_blocking_design()
	expect_identical(res_free, FALSE)
	expect_false("blocking" %in% des_free$capabilities())

	# With n, the constructor records one block (all ids 1): positive and finite, so TRUE.
	des_blk <- DesignFixediBCRD$new(n = n, response_type = "continuous")
	des_blk$add_all_subjects_to_experiment(X)
	expect_true(des_blk$is_blocking_design())
	expect_identical(des_blk$get_block_ids(), rep(1L, n))
	expect_identical(des_blk$is_complete_blocking_design(), TRUE)
})
