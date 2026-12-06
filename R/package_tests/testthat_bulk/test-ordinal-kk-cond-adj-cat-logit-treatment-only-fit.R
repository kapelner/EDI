library(testthat)
library(EDI)

# v1.0.7-TODO-220: clogit_helper() built its no-covariate matrix as a logical zero-column
# matrix, which collect_discordant_pairs_cpp() (an Eigen::MatrixXd map) rejects with "Wrong R
# type for mapped matrix". The column-dropping wrapper swallowed the error, so every
# treatment-only (~1) InferenceOrdinalKKCondAdjCatLogitRegr fit was NA, and ~. fits were NA
# whenever the retries dropped to the treatment column alone.

kk_ordinal_design <- function(design_class, n = 60L, seed = 1L) {
	set.seed(seed)
	des <- design_class$new(n = n, response_type = "ordinal", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
	w <- des$get_w()
	des$add_all_subject_responses(as.integer(cut(0.5 * w + rlogis(n), c(-Inf, -0.6, 0.6, Inf))))
	des
}

test_that("clogit_helper() accepts a covariate-free fit", {
	fit <- EDI:::clogit_helper(
		y_m = c(1, 0, 1, 0, 0, 1, 1, 0, 1, 0, 0, 1, 1, 0),
		X_m = data.frame(),
		w_m = c(1, 0, 0, 1, 1, 0, 1, 0, 0, 1, 1, 0, 1, 0),
		strata_m = rep(1:7, each = 2L)
	)
	expect_false(is.null(fit))
	expect_true(is.finite(fit$b[1]))
	expect_true(is.finite(fit$ssq_b_j) && fit$ssq_b_j > 0)
	# A zero-column logical matrix is exactly what used to reach C++; it must still be rejected
	# there, so the R side has to keep handing over a double matrix.
	expect_error(EDI:::collect_discordant_pairs_cpp(c(1, 0, 1, 0), c(1, 0, 0, 1), matrix(nrow = 4, ncol = 0), c(1L, 1L, 2L, 2L)))
	expect_identical(EDI:::collect_discordant_pairs_cpp(c(1, 0, 1, 0), c(1, 0, 0, 1),
		matrix(numeric(0), nrow = 4, ncol = 0), c(1L, 1L, 2L, 2L))$nd, 2L)
})

test_that("a treatment-only (~1) fit gives a finite estimate, SE, p-value and CI on KK designs", {
	for (design_class in list(DesignSeqOneByOneKK14, DesignSeqOneByOneKK21)) {
		des <- kk_ordinal_design(design_class)
		inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(des, verbose = FALSE, model_formula = ~1)
		est <- inf$compute_estimate()
		expect_true(is.finite(est))
		expect_true(is.finite(inf$.__enclos_env__$private$cached_values$s_beta_hat_T))
		p <- inf$compute_pval(procedure = edi_wald())
		expect_true(is.finite(p) && p > 0 && p <= 1)
		ci <- inf$compute_ci(procedure = edi_wald())
		expect_true(all(is.finite(ci)) && ci[1] < est && est < ci[2])
	}
})

test_that("a ~. fit whose covariates are dropped falls back to the treatment-only fit", {
	# seed 4: both covariates are dropped by the column-dropping retries.
	des <- kk_ordinal_design(DesignSeqOneByOneKK14, seed = 4L)
	inf_all <- InferenceOrdinalKKCondAdjCatLogitRegr$new(des, verbose = FALSE)
	est_all <- suppressWarnings(inf_all$compute_estimate())
	est_1 <- InferenceOrdinalKKCondAdjCatLogitRegr$new(des, verbose = FALSE, model_formula = ~1)$compute_estimate()
	expect_true(is.finite(est_all))
	expect_equal(est_all, est_1)
})
