library(testthat)
library(EDI)

test_that("run_all_inference: the removed methods argument errors naming the procedures replacement; bad procedures are refused", {
	# v1.1.0-TODO-299 (DECISION-v1.1.0-TODO-299b: no deprecation period).
	set.seed(20260819)
	n = 20L
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	des$add_all_subject_responses(1 + 0.5 * w + rnorm(n))
	suite = InferenceSuite$new(des)

	err = expect_error(
		suite$run_all_inference(screen = TRUE, plots = FALSE, classes = "InferenceAllSimpleAverageDiff",
			methods = list(wald = NULL, bootstrap = c("percentile", "bca"))),
		class = "edi_defunct_argument"
	)
	expect_match(conditionMessage(err), "procedures = list(edi_wald(), edi_bootstrap(type = \"percentile\"), edi_bootstrap(type = \"bca\"))", fixed = TRUE)
	expect_error(suite$run_all_inference(screen = TRUE, plots = FALSE, methods = "wald"), class = "edi_defunct_argument")
	# Not a spec, "auto", a non-suite procedure, and duplicates.
	expect_error(suite$run_all_inference(screen = TRUE, plots = FALSE, procedures = list(42)), class = "edi_invalid_argument")
	expect_error(suite$run_all_inference(screen = TRUE, plots = FALSE, procedures = list("auto")), class = "edi_invalid_argument")
	expect_error(suite$run_all_inference(screen = TRUE, plots = FALSE, procedures = list(edi_subsampling())), class = "edi_invalid_argument")
	expect_error(suite$run_all_inference(screen = TRUE, plots = FALSE, procedures = list(edi_wald(), edi_wald())), class = "edi_invalid_argument")
	# An inference_params estimate_type is the per-call estimate_type now.
	expect_error(InferenceSuite$new(des, inference_params = list(InferenceAllSimpleAverageDiff = list(estimate_type = "jackknife_bc"))),
		class = "edi_defunct_argument")
	# estimate_type / estimand: values each run for every class (DECISION-v1.1.0-TODO-299aa (a)); a vector named by class errors.
	expect_error(suite$run_all_inference(screen = TRUE, plots = FALSE, classes = "InferenceAllSimpleAverageDiff",
		procedures = list(edi_wald()), estimate_type = c(NotAClass = "raw")), class = "edi_invalid_argument")
})
