library(testthat)
library(EDI)

# InferenceCountNegBin$compute_estimate_with_bootstrap_weights() (inference_count_negbin.R): when
# fast_neg_bin_weighted_cpp() fails to produce a usable fit -- errors, doesn't converge, or gives a
# non-finite/missing treatment coefficient after hardened QR column-dropping is exhausted -- the draw's
# estimate, SE and df are NA. v1.1.0-TODO-321 removed the weighted stats::glm(poisson) fallback that used
# to supply an estimate of a different model there; these tests pin that it is never called.

nb_weighted_fixture <- function(seed = 4L, n = 40L) {
	set.seed(seed)
	des <- DesignFixediBCRD$new(n = n, response_type = "count", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	y <- rnbinom(n, size = 3, mu = exp(0.5 + 0.4 * w + 0.3 * X$x1))
	des$add_all_subject_responses(y)
	inf <- InferenceCountNegBin$new(des, verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	priv$current_bayesian_bootstrap_context <- priv$build_bayesian_bootstrap_context()
	list(priv = priv, X = X, y = y, w = w, n = n)
}

glm_calls <- function() {
	env <- new.env(); env$n <- 0L
	suppressMessages(trace("glm", where = asNamespace("stats"), tracer = bquote(assign("n", get("n", envir = .(env)) + 1L, envir = .(env))), print = FALSE))
	withr::defer(suppressMessages(untrace("glm", where = asNamespace("stats"))), envir = parent.frame())
	env
}

test_that("a fast_neg_bin_weighted_cpp failure gives NA (estimate, SE, df) and no Poisson glm() fallback", {
	f <- nb_weighted_fixture()
	set.seed(5); wt <- rexp(f$n)
	calls <- glm_calls()
	local_mocked_bindings(fast_neg_bin_weighted_cpp = function(...) stop("backend failure"), .package = "EDI")
	est <- f$priv$weighted_refit_impl(wt)
	expect_true(is.na(est))
	expect_true(is.na(f$priv$cached_values$beta_hat_T))
	expect_true(is.na(f$priv$cached_values$s_beta_hat_T))
	expect_true(is.na(f$priv$cached_values$df))
	expect_identical(calls$n, 0L)
})

test_that("a fast_neg_bin_weighted_cpp fit with a non-finite treatment coefficient also gives NA, with no glm() call", {
	f <- nb_weighted_fixture(seed = 6L)
	set.seed(7); wt <- rexp(f$n)
	calls <- glm_calls()
	local_mocked_bindings(
		fast_neg_bin_weighted_cpp = function(X, ...) list(b = c(0, NA_real_, rep(0, ncol(X) - 2L)), theta_hat = 1, fisher_information = NULL, converged = TRUE),
		.package = "EDI"
	)
	expect_true(is.na(f$priv$weighted_refit_impl(wt)))
	expect_identical(calls$n, 0L)
})
