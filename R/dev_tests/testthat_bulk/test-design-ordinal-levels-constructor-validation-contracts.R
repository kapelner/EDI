# Untested-code audit, 2026-12-02: covers R/EDI/R/design_abstract.R:257-257 (initialize; region
# unt-5fbb4e08e81c).
# Reference: The documented checkmate::assertCharacter(min.len = 2, any.missing = FALSE) contract on
# ordinal_levels (its error messages), and the stored labels read back unchanged.
# Verified on commit 5cf7c37ab791 under pkgload::load_all(compile = FALSE): passed; executed 1 of 1
# target lines (4.9 s).

library(testthat)
library(EDI)

test_that("Design constructor validates ordinal_levels and stores valid labels", {
	EDI::toggle_asserts(TRUE)
	AuditOrdinalLevelsFixed <- R6::R6Class("AuditOrdinalLevelsFixed", inherit = EDI:::DesignFixed, lock_objects = FALSE)
	levs <- c("low", "mid", "high")
	des <- AuditOrdinalLevelsFixed$new(response_type = "ordinal", n = 6L, ordinal_levels = levs, verbose = FALSE)
	expect_identical(des$get_ordinal_levels(), levs)
	expect_identical(des$get_original_ordinal_levels(), levs)
	expect_error(
		AuditOrdinalLevelsFixed$new(response_type = "ordinal", n = 6L, ordinal_levels = "only", verbose = FALSE),
		"ordinal_levels.*Must have length >= 2"
	)
	expect_error(
		AuditOrdinalLevelsFixed$new(response_type = "ordinal", n = 6L, ordinal_levels = c("a", NA), verbose = FALSE),
		"ordinal_levels.*missing values"
	)
	expect_error(
		AuditOrdinalLevelsFixed$new(response_type = "ordinal", n = 6L, ordinal_levels = 1:3, verbose = FALSE),
		"ordinal_levels.*character"
	)
})
