library(testthat)
library(EDI)

# fast_beta_regression() (helper_glm_fit.R) used to fall back to betareg::betareg() and then to OLS on logit(y) when
# the native fit failed. v1.1.0-TODO-321 removed both fallbacks (DECISION-v1.1.0-TODO-321; the beta paths were
# rechecked under DECISION-v1.1.0-TODO-321g): a native failure now gives one warning and all-NA coefficients, and
# neither betareg nor a least-squares fit runs. The file name is kept from the old fallback-chain tests.

fx <- function(seed = 1L, n = 60L) {
	set.seed(seed)
	X <- cbind(1, x1 = rnorm(n))
	y <- pmin(pmax(plogis(0.3 * X[, 2]) + rnorm(n, sd = 0.02), 0.001), 0.999)
	list(X = X, y = y)
}

test_that("a native-fit failure gives NA coefficients and one warning; betareg and least squares never run", {
	f <- fx(1L)
	calls <- 0L
	with_mocked_bindings(
		fast_beta_regression_cpp = function(...) stop("forced cpp failure"),
		fast_ols_cpp = function(...) { calls <<- calls + 1L; stop("least squares must not run") },
		.package = "EDI",
		code = {
			expect_warning(
				res <- fast_beta_regression(f$X, f$y),
				"fast_beta_regression_cpp failed; the beta regression is not estimable (coefficients are NA). Error: forced cpp failure",
				fixed = TRUE
			)
			expect_identical(length(res$b), ncol(f$X))
			expect_true(all(is.na(res$b)))
			expect_true(is.na(res$phi))
		}
	)
	expect_identical(calls, 0L)
})

test_that("fast_beta_regression_with_var(): a native-fit failure gives NA coefficients and variances", {
	f <- fx(2L)
	with_mocked_bindings(
		fast_beta_regression_with_var_cpp = function(...) stop("forced cpp failure"),
		.package = "EDI",
		code = {
			expect_warning(
				res <- fast_beta_regression_with_var(f$X, f$y),
				"fast_beta_regression_with_var_cpp failed; the beta regression is not estimable (coefficients are NA).",
				fixed = TRUE
			)
			expect_true(all(is.na(res$b)))
			expect_true(is.na(res$phi) && is.na(res$ssq_b_j) && is.na(res$ssq_b_2))
		}
	)
})

test_that("a well-behaved primary fit gives no warning and finite coefficients", {
	f <- fx(4L)
	expect_no_warning(res <- fast_beta_regression(f$X, f$y))
	expect_true(all(is.finite(res$b)) && is.finite(res$phi))
})
