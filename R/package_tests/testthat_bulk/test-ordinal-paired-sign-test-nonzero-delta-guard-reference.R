library(testthat)
library(EDI)

# edi_test_removed_method(InferenceOrdinalPairedSignTest, "compute_asymp_two_sided_pval")(): the sign test's null is fixed at "no directional
# preference" (theta = 0.5); a non-zero delta is documented as unsupported and rejected with an explicit error
# before any computation, only reached when should_run_asserts() is TRUE (the default). Had no test calling this
# method with a nonzero delta; existing coverage of this class only exercises delta = 0 (the default) and the
# NA-pair-differences regression.

fx <- function(seed = 11L, n = 20L) {
	set.seed(seed)
	x_dat <- data.frame(x = rnorm(n))
	des <- DesignFixedBinaryMatch$new(n = nrow(x_dat), response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(x_dat)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(sample(1:4, n, replace = TRUE))
	InferenceOrdinalPairedSignTest$new(des, verbose = FALSE)
}

test_that("a nonzero delta errors with the exact documented message", {
	# v1.1.0-TODO-299: the verb refuses it at validation (registry EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED), for
	# the default procedure and an explicit edi_wald() alike.
	for (d in c(0.3, -1)) for (proc in list("auto", edi_wald())) {
		err <- expect_error(fx()$compute_pval(delta = d, procedure = proc), class = "edi_unsupported_procedure_error")
		expect_identical(err$reason, "wald_nonzero_delta_not_supported")
	}
})

test_that("delta = 0 (the default) runs normally and returns a finite p-value in [0, 1]", {
	inf <- fx()
	pv <- edi_result_strip(inf$compute_pval(procedure = edi_wald()))
	expect_true(is.finite(pv) && pv >= 0 && pv <= 1)
	inf2 <- fx()
	pv2 <- edi_result_strip(inf2$compute_pval(delta = 0, procedure = edi_wald()))
	expect_equal(pv2, pv, tolerance = 1e-12)
})

test_that("with assertions disabled, a nonzero delta is still refused (owner ruling 2026-12-03)", {
	inf <- fx()
	old <- getOption("edi.run_asserts")
	on.exit(options(edi.run_asserts = old), add = TRUE)
	options(edi.run_asserts = FALSE)
	err <- expect_error(inf$compute_pval(delta = 0.3, procedure = edi_wald()), class = "edi_unsupported_procedure_error")
	expect_identical(err$reason, "wald_nonzero_delta_not_supported")
})
