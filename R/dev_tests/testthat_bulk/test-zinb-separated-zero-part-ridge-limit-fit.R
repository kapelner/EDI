library(testthat)
library(EDI)

# v1.0.6-TODO-240, DECISION-v1.0.6-TODO-240 (b): on a separated ZINB zero part the score, likelihood-ratio and
# gradient tests use the ridge-limit fit (fast_zinb_ridge_limit_cpp()): the subjects the ridge drives to a zero
# probability of 1 (structural zeros) or 0 are held there, and the count part, theta and the zero-part directions
# the other subjects still identify are fitted to the reduced likelihood. The full fit and every null fit
# (treatment effect fixed at delta) maximize the same reduced likelihood on the same face, so the profile in delta is
# smooth: no null fit beats the full fit, and the intervals are the inversion of their tests (the p-value at each bound is alpha). Before, the
# null refits stopped at arbitrary points on the ridge (LR p = 1 at delta = 0 with 0 outside the interval).

zinb_ridge_design = local({
	cache = NULL
	function() {
		if (!is.null(cache)) return(cache)
		set.seed(1)
		n = 80L
		p = 6L
		X = matrix(rnorm(n * p), n, p)
		colnames(X) = paste0("x", seq_len(p))
		lin = drop(X %*% seq(0.6, 0.1, length.out = p))
		yt = round(lin - min(lin))
		d = DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
		d$add_all_subjects_to_experiment(as.data.frame(X))
		d$assign_w_to_all_subjects()
		d$add_all_subject_responses(rpois(n, pmax(.Machine$double.eps, yt * exp(rnorm(n, 0, 0.1)))))
		cache <<- d
		d
	}
})

zinb_ridge_new = function(design = zinb_ridge_design()) {
	suppressWarnings(InferenceCountZeroInflatedNegBin$new(design, verbose = FALSE))
}

test_that("the ridge-limit full fit is certified, converged and at least as good as the ridge fit", {
	inf = zinb_ridge_new()
	priv = inf$.__enclos_env__$private
	spec = suppressWarnings(priv$get_likelihood_test_spec())
	skip_if(is.null(spec))
	skip_if_not(isTRUE((priv$cached_mod$mod %||% priv$cached_mod)$zero_part_separation_ridge))
	rl = spec$full_fit
	expect_true(isTRUE(rl$ridge_limit))
	expect_true(isTRUE(rl$converged))
	expect_true(isTRUE(rl$face_certified))
	expect_gt(rl$n_structural_zero + rl$n_no_inflation, 0L)
	# structural zeros are zeros
	expect_true(all(spec$y[rl$ridge_face == 1L] == 0))
	expect_lte(rl$neg_loglik, priv$cached_mod$neg_loglik + 1e-8)
	# the limit is a stationary point of the reduced likelihood
	expect_lt(max(abs(rl$score)), 1e-4)
	# zero-part covariance stays NA (DECISION-v1.1.0-TODO-326b); the count block is finite
	k = length(rl$params)
	zi = ncol(spec$X) + seq_len(ncol(spec$Xzi))
	expect_true(all(is.na(rl$vcov[zi, zi])))
	expect_true(is.finite(rl$vcov[spec$j, spec$j]) && rl$vcov[spec$j, spec$j] > 0)
	expect_equal(dim(rl$information), c(k, k))
})

test_that("the ridge-limit profile is smooth: no null fit beats the full fit and delta = estimate gives the full fit", {
	inf = zinb_ridge_new()
	priv = inf$.__enclos_env__$private
	spec = suppressWarnings(priv$get_likelihood_test_spec())
	skip_if(is.null(spec) || !isTRUE(spec$full_fit$ridge_limit))
	full_nll = spec$neg_loglik(spec$full_fit)
	est = spec$full_fit$params[spec$j]
	deltas = est + seq(-1, 1, by = 0.125)
	prof = vapply(deltas, function(d) {
		f = spec$fit_null(d)
		if (is.null(f)) NA_real_ else spec$neg_loglik(f)
	}, numeric(1))
	expect_true(all(is.finite(prof)))
	expect_true(all(prof >= full_nll - 1e-8))
	expect_equal(spec$neg_loglik(spec$fit_null(est)), full_nll, tolerance = 1e-7)
	# smooth: the profile rises monotonically away from the estimate (the old ridge points jumped up and down)
	up = deltas >= est
	expect_true(all(diff(prof[up]) > -1e-8))
	expect_true(all(diff(prof[!up]) < 1e-8))
	# every null fit is the exact limit on the full fit's face
	f0 = spec$fit_null(0)
	expect_true(isTRUE(f0$ridge_limit))
	expect_identical(f0$ridge_face, spec$full_fit$ridge_face)
})

test_that("the ZINB ridge-limit LR, score and gradient intervals are the inversion of their tests", {
	for (tt in c("lik_ratio", "score", "gradient")) {
		inf = zinb_ridge_new()
		ci = suppressWarnings(as.numeric(edi_result_strip(inf$compute_ci(procedure = edi_asymp(test = tt)))))
		expect_true(all(is.finite(ci)) && ci[1] < ci[2], info = tt)
		for (b in ci) {
			p_b = suppressWarnings(edi_result_strip(zinb_ridge_new()$compute_pval(delta = b, procedure = edi_asymp(test = tt))))
			expect_equal(as.numeric(p_b), 0.05, tolerance = 2e-3, info = paste(tt, b))
		}
		p0 = suppressWarnings(edi_result_strip(zinb_ridge_new()$compute_pval(procedure = edi_asymp(test = tt))))
		expect_identical(p0 < 0.05, ci[1] > 0 || ci[2] < 0, info = tt)
	}
})

test_that("a ZINB fit off the separation ridge keeps the ordinary likelihood tests", {
	set.seed(3)
	n = 120L
	X = matrix(rnorm(n * 2), n, 2)
	colnames(X) = c("x1", "x2")
	d = DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	d$add_all_subjects_to_experiment(as.data.frame(X))
	d$assign_w_to_all_subjects()
	mu = exp(0.8 + 0.3 * X[, 1])
	d$add_all_subject_responses(ifelse(runif(n) < plogis(-1 + 0.4 * X[, 2]), 0, rnbinom(n, size = 2, mu = mu)))
	inf = zinb_ridge_new(d)
	priv = inf$.__enclos_env__$private
	spec = suppressWarnings(priv$get_likelihood_test_spec())
	skip_if(is.null(spec))
	skip_if(isTRUE((priv$cached_mod$mod %||% priv$cached_mod)$zero_part_separation_ridge))
	expect_false(isTRUE(spec$full_fit$ridge_limit))
	expect_identical(priv$cached_values$zinb_ridge_limit_status, "not_on_ridge")
})

test_that("fast_zinb_ridge_limit_cpp validates its face", {
	X = cbind(1, c(0, 1, 0, 1))
	Xzi = cbind(1, c(1, 1, 0, 0))
	expect_error(fast_zinb_ridge_limit_cpp(X = X, Xzi = Xzi, y = c(1, 0, 2, 3), face_params = c(0, 0, 0, 0, 0),
		face = c(1L, 0L, 0L, 0L)), "positive count")
	expect_error(fast_zinb_ridge_limit_cpp(X = X, Xzi = Xzi, y = c(0, 0, 2, 3), face_params = c(0, 0, 0, 0, 0),
		fixed_idx = 3L, fixed_values = 0), "zero-part")
})
