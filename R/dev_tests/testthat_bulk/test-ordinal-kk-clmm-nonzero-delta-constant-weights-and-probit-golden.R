library(testthat)
library(EDI)

# InferenceOrdinalKKCLMM (native fit; its ordinal::clmm engine was removed by
# DECISION-v1.1.0-TODO-321). compute_asymp_two_sided_pval()'s
# nonzero-delta branch (the "TO-DO" stop()) and the constant-weight fast path
# in compute_estimate_with_bootstrap_weights() are also untested.

kk_clmm_rcpp_false_fixture <- function() {
	withr::local_seed(715, .local_envir = parent.frame())
	y <- rep(1:3, length.out = 37L)
	des <- DesignSeqOneByOneKK14$new(n = length(y), response_type = "ordinal", verbose = FALSE)
	for (i in seq_along(y)) {
		des$add_one_subject_to_experiment_and_assign(data.frame(x = sin(i)))
		des$add_one_subject_response(i, y[i])
	}
	list(des = des, y = y)
}

test_that("the Wald p-value at a nonzero delta is the shifted-null Wald test", {
	# v1.1.0-TODO-299: compute_pval(procedure = edi_wald()) is the 1.0.x Wald test (compute_wald_two_sided_pval()),
	# which takes a shifted null; the 1.0.x compute_asymp_two_sided_pval() "TO-DO" refusal of a nonzero delta has no
	# verb. A nonzero delta now gives the Wald p-value at that null.
	f <- kk_clmm_rcpp_false_fixture()
	inf <- InferenceOrdinalKKCLMM$new(f$des, model_formula = ~ 1, verbose = FALSE)
	est <- inf$compute_estimate()
	se <- edi_result_strip(inf$compute_se(procedure = edi_wald()))
	expect_equal(edi_result_strip(inf$compute_pval(delta = 0.5, procedure = edi_wald())), 2 * stats::pnorm(-abs((est - 0.5) / se)),
		tolerance = 1e-9)
})

test_that("effectively-constant nonzero bootstrap weights take the fast identical-to-direct-estimate path", {
	f <- kk_clmm_rcpp_false_fixture()
	inf <- InferenceOrdinalKKCLMM$new(f$des, model_formula = ~ 1, verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	context <- priv$build_bayesian_bootstrap_context()
	priv$current_bayesian_bootstrap_context <- context
	direct_est <- inf$compute_estimate(estimate_only = TRUE)

	constant_weights <- rep(5, context$n_units)
	fast_est <- inf$compute_estimate_with_bootstrap_weights(constant_weights, estimate_only = TRUE)
	expect_equal(fast_est, direct_est)
	# The fast path explicitly skips variance-component work.
	expect_true(is.na(inf$.__enclos_env__$private$last_weighted_refit$s_beta_hat_T))
})

# docs-claims audit, finding docs-claims-db50271f2, rewritten for DECISION-v1.1.0-TODO-321 (the
# ordinal::clmm engine was removed): the native probit leaf matches ordinal::clmm(link = 'probit')
# called directly (golden).
test_that("InferenceOrdinalKKCLMMProbit's native estimate matches ordinal::clmm(link = 'probit') (golden)", {
	skip_if_not_installed("ordinal")
	f <- kk_clmm_rcpp_false_fixture()
	est <- InferenceOrdinalKKCLMMProbit$new(f$des, model_formula = ~ 1, verbose = FALSE)$compute_estimate(estimate_only = TRUE)
	m <- f$des$.__enclos_env__$private$m
	g <- m; g[is.na(g)] <- 0L; r <- which(g == 0L); g[r] <- max(g) + seq_along(r)
	dat <- data.frame(y = ordered(f$y), w = f$des$get_w(), grp = factor(g))
	ref <- suppressWarnings(ordinal::clmm(y ~ w + (1 | grp), data = dat, link = "probit"))
	expect_equal(unname(est), unname(coef(ref)["w"]), tolerance = 1e-3)
})
