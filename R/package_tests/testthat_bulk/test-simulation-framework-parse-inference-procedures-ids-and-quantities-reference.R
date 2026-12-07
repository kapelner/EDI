library(testthat)
library(EDI)

# v1.1.0-TODO-299 / DECISION-v1.1.0-TODO-299y / -299aa (b): sim_parse_inference_procedures()
# (simulations_framework.R) turns SimulationFramework$new(inference_procedures = , quantities = ) into the call
# requests keyed "estimate" and "<request>_<quantity>" (the internal result keys; rows carry request / quantity):
#   1. NULL: the estimate, then the four default requests wald / exact / bootstrap / rand (built per
#      object from the suite kinds), CI before p-value per request (the 1.0.x type order).
#   2. Specs: request names from the list names, else the spec's suite kind label (with its type).
#   3. Duplicate ids, "auto", a non-spec or a bad quantity are refused with edi_invalid_argument.

test_that("a NULL procedure list gives the estimate and the four default requests in the 1.0.x order", {
	out <- EDI:::sim_parse_inference_procedures(NULL)
	expect_identical(names(out), c("estimate", "wald_ci", "wald_pval", "exact_ci", "exact_pval", "bootstrap_ci", "bootstrap_pval", "rand_ci", "rand_pval"))
	expect_null(out$wald_pval$spec)
	expect_identical(out$rand_ci$quantity, "ci")
	expect_identical(out$estimate$quantity, "estimate")
	expect_identical(names(EDI:::sim_parse_inference_procedures(NULL, "pval")), c("estimate", "wald_pval", "exact_pval", "bootstrap_pval", "rand_pval"))
})

test_that("quantities can be set per request; the SE quantity is the Wald SE", {
	out <- EDI:::sim_parse_inference_procedures(list(wald = edi_wald(), rand = edi_randomization()), list(rand = "pval", wald = c("se", "ci")))
	expect_identical(names(out), c("estimate", "wald_se", "wald_ci", "rand_pval"))
	expect_s3_class(EDI:::sim_request_spec(out$wald_se, NULL, 9L, 9L, NULL), "edi_spec")
	expect_error(EDI:::sim_parse_inference_procedures(list(wald = edi_wald()), list(nope = "pval")), class = "edi_invalid_argument")
})

test_that("ids come from the list names, else from the spec's kind label and type", {
	out <- EDI:::sim_parse_inference_procedures(list(edi_wald(), edi_bootstrap(type = "bca"), my_rand = edi_randomization(r = 99L), "score"), "pval")
	expect_identical(names(out), c("estimate", "wald_pval", "bootstrap_bca_pval", "my_rand_pval", "score_pval"))
	expect_identical(out$my_rand_pval$spec$args$r, 99L)
	expect_null(out$score_pval$spec)  # a bare kind is that kind's per-class default, built per object
})

test_that("duplicate ids, \"auto\", non-specs and unknown quantities are refused", {
	expect_error(EDI:::sim_parse_inference_procedures(list(edi_wald(), edi_wald(df = 10))), class = "edi_invalid_argument")
	expect_error(EDI:::sim_parse_inference_procedures(list("auto")), class = "edi_invalid_argument")
	expect_error(EDI:::sim_parse_inference_procedures(list(42)), class = "edi_invalid_argument")
	expect_error(EDI:::sim_parse_inference_procedures(NULL, "power"), class = "edi_invalid_argument")
})
