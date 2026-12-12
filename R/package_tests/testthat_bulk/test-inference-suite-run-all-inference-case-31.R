library(testthat)
library(EDI)

test_that("run_all_inference: every unified procedure family is a sentinel or deliberately left out (TODO-23, v1.1.0-TODO-299)", {
	missing = run_all_inference_check_sentinel_completeness()
	expect_identical(missing, character())
})

