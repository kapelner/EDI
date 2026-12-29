# Untested-code audit, 2026-12-29: covers R/EDI/R/inference_all_abstract.R:388-397 (get_summary;
# region unt-216f65cb03dd).
# Reference: The documented fallback record set by record_combined_hurdle_fit_summary(fallback_used =
# TRUE) (fitted/requested model strings, the reason, omitted covariates x1 and x2) and the fixed note
# text in get_summary(); this is a diagnostic print (contract section 1, diagnostic_smoke).
# Verified on commit 7a9736e7064e under pkgload::load_all(compile = FALSE): passed; executed 8 of 8
# target lines (6.0 s).

library(testthat)
library(EDI)

test_that("get_summary prints the model-fit fallback header recorded by a forced KK hurdle-Poisson fallback", {
	set.seed(3L)
	n <- 60L
	x_df <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "count", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(x_df[i, , drop = FALSE])
	des$add_all_subject_responses(rpois(n, 2))
	inf <- InferenceCountKKHurdlePoissonOneLik$new(des, verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	local_mocked_bindings(.inflate_kk_onelik_standard_error_with_jackknife = function(...) invisible(NULL), .package = "EDI")
	orig_fit <- priv$fit_combined_hurdle
	unlockBinding("fit_combined_hurdle", priv)
	priv$fit_combined_hurdle <- function(dat, ...) {
		if (ncol(dat$X_fit) > 2L) return(NULL)  # force the full-covariate attempt to fail
		orig_fit(dat, ...)
	}
	priv$shared_combined_hurdle(estimate_only = TRUE)
	fb <- priv$cached_values$model_fit_fallback
	expect_true(isTRUE(fb$used))

	out <- capture.output(tab <- suppressWarnings(inf$get_summary()))
	# Documented fallback record (record_combined_hurdle_fit_summary): fitted model, requested
	# model, reason and omitted conditional covariates, each printed on its own line.
	expect_true("Model fit fallback: treatment-only KK combined hurdle-Poisson likelihood" %in% out)
	expect_true("Requested model: full covariate-adjusted KK combined hurdle-Poisson likelihood" %in% out)
	expect_true("Fallback reason: full_kk_hurdle_poisson_onelik_fit_failed_to_converge" %in% out)
	expect_true(any(grepl("^Omitted conditional covariates: (x1, x2|x2, x1)$", out)))
	expect_false(any(grepl("^Omitted auxiliary covariates:", out)))
	expect_true("Omitted coefficient rows are shown as NA because those terms were not included in the fallback fit." %in% out)
	# The header comes before the coefficient table.
	expect_identical(which(grepl("^Model fit fallback:", out))[1L], 1L)
	expect_false(is.null(tab))
})
