# Untested-code audit, 2026-12-16: covers R/EDI/R/inference_validity_lookup.R:361-361
# (get_inference_procedure_validity; region unt-858f882c2c1b).
# Reference: The documented argument contract and error message of
# get_inference_procedure_validity(): "`inference_class` must be a single inference class name."
# Verified on commit 32bcaef6b578 under pkgload::load_all(compile = FALSE): passed; executed 1 of 1
# target lines (4.2 s).

library(testthat)
library(EDI)

test_that("get_inference_procedure_validity() rejects an inference_class that is not a single class name", {
	validity_fn <- get("get_inference_procedure_validity", envir = asNamespace("EDI"))
	msg <- "`inference_class` must be a single inference class name."
	# Not a character string.
	expect_error(validity_fn("DesignFixedBernoulli", 1L), msg, fixed = TRUE)
	# Two names instead of one.
	expect_error(validity_fn("DesignFixedBernoulli", c("InferenceContinLin", "InferenceContinLin")), msg, fixed = TRUE)
	# A missing name.
	expect_error(validity_fn("DesignFixedBernoulli", NA_character_), msg, fixed = TRUE)
	# The check runs before the design is looked at, so a bad design does not hide it.
	expect_error(validity_fn("DesignNotADesign", 2), msg, fixed = TRUE)
	# Control: a valid single name passes the check and returns the documented shape.
	v <- validity_fn("DesignFixedBernoulli", "InferenceContinLin", "wald")
	expect_named(v, c("expectation", "measured", "measured_note"))
	expect_identical(v$expectation$procedure, "wald")
})
