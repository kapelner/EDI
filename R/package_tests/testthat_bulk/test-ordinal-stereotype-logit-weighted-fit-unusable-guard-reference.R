library(testthat)
library(EDI)

# InferenceOrdinalStereotypeLogitRegr$compute_estimate_with_bootstrap_weights()
# (inference_ordinal_stereotype_logit.R) caches "stereotype_logit_weighted_fit_failed" when the weighted
# stereotype refit fails or is unusable (v1.1.0-TODO-320: the refit is the class's own model,
# fast_stereotype_logit_cpp(weights = ); before, the surrogate's failure was cached as
# "stereotype_logit_weighted_fit_unusable"). The public method runs isolated (the isolation-wrapper mechanism
# documented in inference_all_abstract.R), so private$weighted_refit_impl() is called directly, and the
# stereotype kernel is mocked to fail (local_mocked_bindings(..., .package = "EDI")) after the full fit.

test_that("weighted refit caches 'stereotype_logit_weighted_fit_failed' when the weighted fit fails", {
	set.seed(1); n <- 30L
	des <- DesignFixedBernoulli$new(response_type = "ordinal", n = n, seed = 1L, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(sample(1:4, n, replace = TRUE))

	inf <- InferenceOrdinalStereotypeLogitRegr$new(des, verbose = FALSE)
	p <- inf$.__enclos_env__$private
	p$current_bayesian_bootstrap_context <- p$build_bayesian_bootstrap_context()
	inf$compute_estimate()
	local_mocked_bindings(fast_stereotype_logit_cpp = function(...) stop("mocked kernel failure"), .package = "EDI")

	res <- p$weighted_refit_impl(rep(1, n))
	expect_true(is.na(res))
	expect_identical(p$cached_values$nonestimable_reason, "stereotype_logit_weighted_fit_failed")
	expect_true(is.na(p$cached_values$df))
})
