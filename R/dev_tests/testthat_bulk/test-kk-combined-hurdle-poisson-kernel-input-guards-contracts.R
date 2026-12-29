# Untested-code audit, 2026-12-29: covers R/EDI/src/fast_hurdle_poisson_glmm.cpp:1261-1262
# (fast_kk_combined_hurdle_poisson_cpp; region unt-14fcc6af1a11).
# Reference: The documented input contract of fast_kk_combined_hurdle_poisson_internal
# (R/EDI/src/fast_hurdle_poisson_glmm.cpp:773-789): the error messages for each violated check, with
# the 'fast_kk_combined_hurdle_poisson_cpp: ' prefix added at line 1262.
# Verified on commit 7a9736e7064e under pkgload::load_all(compile = FALSE): passed; executed 2 of 2
# target lines (4.7 s).

library(testthat)
library(EDI)

test_that("combined KK hurdle-Poisson kernel reports invalid inputs with its name and the documented reason", {
		f = EDI:::fast_kk_combined_hurdle_poisson_cpp
		set.seed(5L)
		n_m = 10L
		n_r = 6L
		X_m = cbind(1, rep(c(0, 1), length.out = n_m))
		X_r = cbind(1, rep(c(0, 1), length.out = n_r))
		storage.mode(X_m) = "double"
		storage.mode(X_r) = "double"
		y_m = as.numeric(rpois(n_m, 2))
		y_r = as.numeric(rpois(n_r, 2))
		g = as.integer(rep(seq_len(n_m / 2L), each = 2L))
		prefix = "fast_kk_combined_hurdle_poisson_cpp: "

		# j_T is 0-based: with 2 columns only 0 and 1 are valid.
		expect_error(f(X_m, y_m, g, X_r, y_r, j_T = 2L),
			paste0(prefix, "j_T is a 0-based column index and must be in [0, ncol(X) - 1]"), fixed = TRUE)
		expect_error(f(X_m, y_m, g, X_r, y_r, j_T = -1L),
			paste0(prefix, "j_T is a 0-based column index and must be in [0, ncol(X) - 1]"), fixed = TRUE)
		expect_error(f(X_m, y_m, g, X_r, y_r[-1L], j_T = 1L),
			paste0(prefix, "y_reservoir must have one entry per reservoir row"), fixed = TRUE)
		# start is c(beta, log_sigma): length ncol(X) + 1 = 3.
		expect_error(f(X_m, y_m, g, X_r, y_r, j_T = 1L, start = c(0, 0)),
			paste0(prefix, "start must have length ncol(X) + 1"), fixed = TRUE)
})
