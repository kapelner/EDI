# Untested-code audit, 2026-12-16: covers
# R/EDI/R/inference_ordinal_partial_proportional_odds.R:126-126 (initialize; region unt-cf267d383895).
# Reference: The documented error contract for unknown `nonparallel` names (roxygen @param
# nonparallel): the message lists exactly the plain-R setdiff(requested, covariate names), joined by
# ", ".
# Verified on commit 32bcaef6b578 under pkgload::load_all(compile = FALSE): passed; executed 1 of 1
# target lines (4.1 s).

library(testthat)
library(EDI)

test_that("partial proportional-odds constructor rejects unknown nonparallel covariates and lists each one", {
		# v1.0.7: covers R/EDI/R/inference_ordinal_partial_proportional_odds.R:126 (initialize guard).
		set.seed(101)
		n = 40L
		x1 = rnorm(n)
		x2 = rnorm(n)
		w = rep(0:1, n / 2L)
		y = sample(1:4, n, replace = TRUE)
		des = DesignFixediBCRD$new(n = n, response_type = "ordinal", verbose = FALSE)
		des$add_all_subjects_to_experiment(data.frame(x1 = x1, x2 = x2))
		des$overwrite_all_subject_assignments(w)
		des$add_all_subject_responses(y)

		# Reference: the documented contract ("Unknown covariate names raise an error") and a plain-R
		# setdiff of the requested names against the design's covariate names, in request order.
		covariate_names = c("x1", "x2")
		requested = c("x1", "zz", "yy")
		unknown = setdiff(requested, covariate_names)
		expect_identical(unknown, c("zz", "yy"))

		expect_error(
			InferenceOrdinalPartialProportionalOddsRegr$new(des, nonparallel = "x1_typo", verbose = FALSE),
			"Unknown covariates in `nonparallel`: x1_typo", fixed = TRUE
		)
		expect_error(
			InferenceOrdinalPartialProportionalOddsRegr$new(des, nonparallel = requested, verbose = FALSE),
			paste0("Unknown covariates in `nonparallel`: ", paste(unknown, collapse = ", ")), fixed = TRUE
		)
		# a known covariate name passes the guard
		inf = InferenceOrdinalPartialProportionalOddsRegr$new(des, nonparallel = "x2", verbose = FALSE)
		expect_true(inherits(inf, "InferenceOrdinalPartialProportionalOddsRegr"))
})
