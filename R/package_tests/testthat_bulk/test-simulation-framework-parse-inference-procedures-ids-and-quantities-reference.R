library(testthat)
library(EDI)

# v1.1.0-TODO-299: sim_parse_inference_procedures() (simulations_framework.R) turns
# SimulationFramework$new(inference_procedures = , inference_quantities = ) into the procedure
# requests keyed "<id>_<quantity>" (the results' inference_type values):
#   1. NULL: the four default ids wald / exact / bootstrap / rand (built per object from the suite
#      sentinels), CI before p-value per id (the 1.0.x type order).
#   2. Specs: ids from the list names, else the spec's suite sentinel label (with its type).
#   3. Duplicate ids, "auto" or a non-spec are refused with edi_invalid_argument.

test_that("a NULL procedure list gives the four default ids in the 1.0.x order", {
	out <- EDI:::sim_parse_inference_procedures(NULL)
	expect_identical(names(out), c("wald_ci", "wald_pval", "exact_ci", "exact_pval", "bootstrap_ci", "bootstrap_pval", "rand_ci", "rand_pval"))
	expect_null(out$wald_pval$spec)
	expect_identical(out$rand_ci$quantity, "ci")
	expect_identical(names(EDI:::sim_parse_inference_procedures(NULL, "pval")), c("wald_pval", "exact_pval", "bootstrap_pval", "rand_pval"))
})

test_that("ids come from the list names, else from the spec's sentinel label and type", {
	out <- EDI:::sim_parse_inference_procedures(list(edi_wald(), edi_bootstrap(type = "bca"), my_rand = edi_randomization(r = 99L), "score"), "pval")
	expect_identical(names(out), c("wald_pval", "bootstrap_bca_pval", "my_rand_pval", "score_pval"))
	expect_identical(out$my_rand_pval$spec$args$r, 99L)
	expect_identical(out$score_pval$spec$args$test, "score")
})

test_that("duplicate ids, \"auto\" and non-specs are refused", {
	expect_error(EDI:::sim_parse_inference_procedures(list(edi_wald(), edi_wald(df = 10))), class = "edi_invalid_argument")
	expect_error(EDI:::sim_parse_inference_procedures(list("auto")), class = "edi_invalid_argument")
	expect_error(EDI:::sim_parse_inference_procedures(list(42)), class = "edi_invalid_argument")
	expect_error(EDI:::sim_parse_inference_procedures(NULL, "power"), class = "edi_invalid_argument")
})
