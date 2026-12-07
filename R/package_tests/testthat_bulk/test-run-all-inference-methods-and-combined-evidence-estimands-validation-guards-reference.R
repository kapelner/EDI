library(testthat)
library(EDI)

# InferenceSuite$run_all_inference()'s argument guards that fire before any model fitting
# (rewritten for v1.1.0-TODO-299 / DECISION-v1.1.0-TODO-299y / -299aa):
#
# 1. The 1.0.x `methods` argument is defunct in every shape (edi_defunct_argument naming the
#    `procedures = list(...)` replacement); so is `compute_conf_intervals` (replaced by `quantities`).
# 2. A bare string in `procedures` must name a procedure kind; repeated request names error.
# 3. `quantities` values must be quantities; a `quantities` list must name requests of the run.
# 4. A `combined_evidence_estimands` value not among the declared estimands of the classes being fit
#    errors "unknown `combined_evidence_estimands` value(s)".

fx <- function(seed = 1L, n = 10L) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rnorm(n))
	InferenceSuite$new(des)
}

test_that("run_all_inference(): methods (any shape) and compute_conf_intervals are defunct", {
	suite <- fx(seed = 1L)
	for (m in list(list(), list(wald = "percentile"), c("not_a_real_sentinel"), "wald")) {
		expect_error(suite$run_all_inference(methods = m), class = "edi_defunct_argument")
	}
	err <- expect_error(suite$run_all_inference(compute_conf_intervals = FALSE), class = "edi_defunct_argument")
	expect_match(conditionMessage(err), "quantities = c(\"estimate\", \"se\", \"pval\")", fixed = TRUE)
	expect_error(suite$run_all_inference(compute_conf_intervals = TRUE), class = "edi_defunct_argument")
})

test_that("run_all_inference(): a bare string must name a procedure kind; request names must be distinct", {
	suite <- fx(seed = 3L)
	expect_error(suite$run_all_inference(procedures = c("not_a_real_sentinel")), class = "edi_invalid_argument")
	expect_error(suite$run_all_inference(procedures = list(a = edi_wald(), a = edi_exact())), class = "edi_invalid_argument")
	expect_error(suite$run_all_inference(procedures = list(edi_wald(), wald = "wald")), class = "edi_invalid_argument")
})

test_that("run_all_inference(): quantities must be quantities, and a quantities list must name requests of the run", {
	suite <- fx(seed = 2L)
	expect_error(suite$run_all_inference(procedures = list(wald = edi_wald()), quantities = "pvalue"), class = "edi_invalid_argument")
	expect_error(suite$run_all_inference(procedures = list(wald = edi_wald()), quantities = list("pval")), class = "edi_invalid_argument")
	expect_error(suite$run_all_inference(classes = "InferenceAllSimpleAverageDiff", procedures = list(wald = edi_wald()),
		quantities = list(rand = "pval")), class = "edi_invalid_argument")
	expect_error(suite$run_all_inference(procedures = list(wald = edi_wald()), quantities = list(wald = character())), class = "edi_invalid_argument")
})

test_that("run_all_inference(): an undeclared combined_evidence_estimands value errors with the documented message", {
	suite <- fx(seed = 4L)
	expect_error(
		suite$run_all_inference(combined_evidence_estimands = "not_a_real_estimand_xyz"),
		"unknown `combined_evidence_estimands` value\\(s\\): not_a_real_estimand_xyz"
	)
})
