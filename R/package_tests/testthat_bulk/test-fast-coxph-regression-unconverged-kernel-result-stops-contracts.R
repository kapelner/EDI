# Untested-code audit, 2026-12-16: covers R/EDI/R/helper_glm_fit.R:1236-1236 (fast_coxph_regression;
# region unt-0b454036d679).
# Reference: The guard's documented error message (helper_glm_fit.R:1236) and the C++ kernel's
# documented unavailable result for no events / non-finite input (fast_coxph_regression.cpp:600-602:
# NaN coefficients, not converged).
# Verified on commit 32bcaef6b578 under pkgload::load_all(compile = FALSE): passed; executed 1 of 1
# target lines (4.1 s).

library(testthat)
library(EDI)

test_that("fast_coxph_regression stops with the non-convergence message when the kernel returns an unconverged fit (no events, non-finite covariate)", {
		K = function(x) get(x, envir = asNamespace("EDI"))
		set.seed(11)
		n = 40L
		X = cbind(a = rnorm(n), b = rbinom(n, 1, 0.5))
		y = rexp(n) + 0.1
		no_events = rep(0, n)
		msg = "^Cox PH regression \\(Rcpp\\) failed to converge\\.$"

		# The kernel's documented contract (v1.0.7-TODO-208): with no events the partial likelihood is
		# flat, so it returns NaN coefficients and converged = FALSE without throwing.
		raw = K("fast_coxph_regression_cpp")(X, y, no_events, estimate_only = TRUE)
		expect_false(isTRUE(raw$converged))
		expect_true(all(is.nan(as.numeric(raw$coefficients))))

		for (alg in c("lbfgs", "newton_raphson")) {
			expect_error(fast_coxph_regression(X, y, no_events, optimization_alg = alg), msg, info = alg)
			expect_error(fast_coxph_regression(X, y, no_events, estimate_only = TRUE, optimization_alg = alg), msg, info = alg)
		}

		# A non-finite covariate takes the same unavailable branch.
		X_na = X
		X_na[3L, "a"] = NA_real_
		dead = rbinom(n, 1, 0.7)
		raw_na = K("fast_coxph_regression_cpp")(X_na, y, dead, estimate_only = TRUE)
		expect_false(isTRUE(raw_na$converged))
		expect_error(fast_coxph_regression(X_na, y, dead), msg)
})
