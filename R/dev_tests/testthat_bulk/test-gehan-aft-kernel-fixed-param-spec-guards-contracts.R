# Untested-code audit, 2026-12-29: covers R/EDI/src/fast_gehan_wilcox.cpp:149-150
# (fast_gehan_aft_regression_cpp; region unt-11f26aa6447d).
# Reference: The documented error contract of make_fixed_param_spec
# (R/EDI/src/_helper_functions_core.h:567-587): one-based in-range indices, no duplicates, equal
# lengths, values supplied and finite. A fixed coefficient equals its supplied value exactly.
# Verified on commit 7a9736e7064e under pkgload::load_all(compile = FALSE): passed; executed 2 of 2
# target lines (5.0 s).

library(testthat)
library(EDI)

test_that("Gehan AFT kernel rejects malformed fixed-parameter specs with the documented messages", {
		f = EDI:::fast_gehan_aft_regression_cpp
		set.seed(17L)
		n = 30L
		w = rep(c(0, 1), length.out = n)
		x = rnorm(n)
		X = cbind(w = w, x = x)
		y = exp(0.5 * w + 0.3 * x + rnorm(n, sd = 0.5))
		dead = as.numeric(runif(n) < 0.8)

		expect_error(f(X, y, dead, fixed_idx = 3L, fixed_values = 0),
			"fixed_idx entries must be one-based indices within the parameter vector", fixed = TRUE)
		expect_error(f(X, y, dead, fixed_idx = 0L, fixed_values = 0),
			"fixed_idx entries must be one-based indices within the parameter vector", fixed = TRUE)
		expect_error(f(X, y, dead, fixed_idx = c(1L, 1L), fixed_values = c(0, 0)),
			"fixed_idx cannot contain duplicate entries", fixed = TRUE)
		expect_error(f(X, y, dead, fixed_idx = 1L, fixed_values = c(0, 1)),
			"fixed_idx and fixed_values must have the same length", fixed = TRUE)
		expect_error(f(X, y, dead, fixed_idx = 1L),
			"fixed_values must be supplied when fixed_idx is non-empty", fixed = TRUE)
		expect_error(f(X, y, dead, fixed_idx = 1L, fixed_values = NA_real_),
			"fixed_values must be finite", fixed = TRUE)

		# A well-formed spec holds the coefficient at exactly the supplied value.
		fit = f(X, y, dead, fixed_idx = 1L, fixed_values = 0.5, estimate_only = TRUE)
		expect_length(fit$b, 2L)
		expect_identical(fit$b[[1L]], 0.5)
})
