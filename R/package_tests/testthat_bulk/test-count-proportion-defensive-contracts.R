library(testthat)
library(EDI)

make_contract_design <- function(response_type, y, seed = 20260915L) {
  set.seed(seed)
  n <- length(y)
  x <- rnorm(n)
  des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = response_type,
                                        design_formula = ~ ., seed = seed)
  for (i in seq_len(n)) {
    des$add_one_subject_to_experiment_and_assign(
      data.frame(x = x[i], duplicate = x[i], constant = 1)
    )
  }
  des$add_all_subject_responses(y)
  des
}

test_that("count and proportion regression constructors reject the wrong response family", {
  count_des <- make_contract_design("count", rep(c(0L, 1L, 2L, 4L), 8))
  prop_des <- make_contract_design("proportion", rep(c(0, 0.2, 0.7, 1), 8))

  expect_error(InferenceCountQuasiPoisson$new(prop_des), "count")
  expect_error(InferenceCountRobustPoisson$new(prop_des), "count")
  expect_error(InferencePropFractionalLogit$new(count_des), "proportion")
  expect_error(InferencePropBetaRegr$new(count_des), "proportion")
})

test_that("proportion model formula validation rejects non-formulas", {
  des <- make_contract_design("proportion", rep(c(0.1, 0.3, 0.6, 0.9), 8))
  expect_error(InferencePropFractionalLogit$new(des, model_formula = "x"), "formula")
  expect_error(InferencePropBetaRegr$new(des, model_formula = 42), "formula")
})
