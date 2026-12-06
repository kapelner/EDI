library(testthat)
library(EDI)

# Three sibling compute_asymp_two_sided_pval(delta) implementations -- InferenceContinKKOLSIVWC's own
# (inference_continuous_KK_ols_ivwc.R), the ordinal KK CLMM family's shared version (inference_
# ordinal_KK_clmm_abstract.R) and the KK-GEE shared mixin's (inference_mixin_kk_gee_shared.R) -- used to
# stop with a "TO-DO" stub at a nonzero delta. v1.1.0-TODO-291 implemented them: each now returns the
# Wald p-value of (estimate - delta) / se, so a nonzero delta gives a p-value, not an error.

pval_ok <- function(pv) is.numeric(pv) && length(pv) == 1L && (is.na(pv) || (pv >= 0 && pv <= 1))

test_that("InferenceContinKKOLSIVWC returns a Wald p-value at a nonzero delta", {
	set.seed(1L); n <- 20L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	des$add_all_subject_responses(rnorm(n) + 0.5 * w)
	inf <- InferenceContinKKOLSIVWC$new(des, verbose = FALSE)
	expect_true(pval_ok(edi_result_strip(inf$compute_pval(delta = 0.5, procedure = edi_wald()))))
})

test_that("InferenceOrdinalKKCLMM returns a Wald p-value at a nonzero delta", {
	set.seed(2L); n <- 20L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	y <- factor(sample(c("a", "b", "c"), n, replace = TRUE), levels = c("a", "b", "c"), ordered = TRUE)
	des$add_all_subject_responses(y)
	inf <- InferenceOrdinalKKCLMM$new(des, verbose = FALSE)
	expect_true(pval_ok(edi_result_strip(inf$compute_pval(delta = 0.5, procedure = edi_wald()))))
})

test_that("InferenceIncidKKGEE returns a Wald p-value at a nonzero delta on compute_asymp_two_sided_pval()", {
	set.seed(3L); n <- 20L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "incidence", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	des$add_all_subject_responses(rbinom(n, 1, plogis(0.3 * w)))
	inf <- InferenceIncidKKGEE$new(des, verbose = FALSE)
	expect_true(pval_ok(edi_result_strip(inf$compute_pval(delta = 0.5, procedure = edi_wald()))))
})

test_that("delta = 0 (the default) still runs", {
	set.seed(4L); n <- 20L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	des$add_all_subject_responses(rnorm(n) + 0.5 * w)
	inf <- InferenceContinKKOLSIVWC$new(des, verbose = FALSE)
	expect_no_error(inf$compute_pval(delta = 0, procedure = edi_wald()))
})
