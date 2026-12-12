# v1.1.0-TODO-302: geepack::geeglm (1.3.13) can loop forever inside its compiled solver (no `maxit` bounds it).
# The calibration stress study hung for hours on an incidence outcome with no events (KK14, n = 30): the C++ GEE
# fit fails to converge, as it should, and the geepack fallback never returned. On a response with one value
# there is nothing to fit, so the fallback is skipped and the estimate is NA. geeglm is replaced by a stub that
# fails the test if called, so a regression fails fast instead of hanging the suite.

library(testthat)
library(EDI)

kk_gee_constant_response_design = function(response_type, y_value, n = 20L) {
	set.seed(302L)
	des = DesignSeqOneByOneKK14$new(n = n, response_type = response_type, verbose = FALSE)
	for (i in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
	}
	des$add_all_subject_responses(rep(y_value, n))
	des
}

test_that("KK GEE skips the geepack fallback when the response has a single value", {
	skip_if_not_installed("geepack")
	# Counted, not just failed: fit_gee_on_data() turns a geeglm error into NULL, so a stub that only errors
	# would pass even without the guard.
	geeglm_calls = 0L
	local_mocked_bindings(
		geeglm = function(...) {
			geeglm_calls <<- geeglm_calls + 1L
			stop("geepack::geeglm must not be called on a constant response")
		},
		.package = "geepack"
	)
	# Incidence with no events / all events: the C++ fit fails, so the estimate is NA without geepack.
	for (y in c(0, 1)) {
		inf = InferenceIncidKKGEE$new(kk_gee_constant_response_design("incidence", y), verbose = FALSE)
		expect_true(is.na(suppressWarnings(inf$compute_estimate())), info = sprintf("incidence, y = %g", y))
	}
	# All-zero counts: whatever the C++ fit returns (today it converges to a treatment coefficient of ~0, a
	# separate question noted in v1.1.0-TODO-302), geepack must not be reached.
	inf = InferenceCountPoissonKKGEE$new(kk_gee_constant_response_design("count", 0), verbose = FALSE)
	invisible(suppressWarnings(inf$compute_estimate()))
	expect_identical(geeglm_calls, 0L)
})

test_that("the constant-response check ignores non-finite values and accepts any variation", {
	des = kk_gee_constant_response_design("count", 0)
	priv = InferenceCountPoissonKKGEE$new(des, verbose = FALSE)$.__enclos_env__$private
	expect_true(priv$gee_response_is_constant(c(0, 0, 0)))
	expect_true(priv$gee_response_is_constant(c(1, NA, 1, NaN)))
	expect_true(priv$gee_response_is_constant(numeric(0)))
	expect_false(priv$gee_response_is_constant(c(0, 0, 1)))
})
