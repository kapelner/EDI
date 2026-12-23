# Numerical-robustness review audit, 2026-11-17: For the A-optimal "ratio" objective, the annealing
# kernel scores each chain's random starting allocation as (w'Hw+1)/(n_T-w'Pw) without checking that
# the denominator is positive. A start with n_T-w'Pw <= 0 (or a denominator that is ~0 but slightly
# negative from rounding, as when w lies in the column span of the design so w'Pw = n_T) gets a
# negative or -huge objective. That value becomes the chain's best and beats every feasible
# allocation. annealing_solve_A_ratio then returns an infeasible allocation with a negative
# objective_value, even though its own f_exact (helper_optimal_annealing.R:88) scores that allocation
# as Inf.
# Where: R/EDI/src/design_optimal_annealing_search.cpp:77 (kind: near_zero_division).
# On commit 4fc58cd063bc this test failed with: Expected `den` > 0. Actual comparison: -0.50 <= 0.00
# Difference: -0.50 <= 0

library(testthat)
library(EDI)

test_that("ratio annealing returns only feasible allocations, including with a short search", {
	set.seed(1)
	n = 10L
	n_T = 5L
	# w'Pw = 2.5 + k, where k is the number treated among units 1 to 5.
	P = diag(c(rep(1.5, 5), rep(0.5, 5)))
	H = matrix(0, n, n)
	for (iterations in c(1L, 500L)) {
		res = EDI:::annealing_solve_A_ratio(P, H, n_T, n_chains = 8L, max_iter = iterations)
		w = as.numeric(res$w)
		expect_equal(sum(w), n_T)
		den = n_T - drop(t(w) %*% P %*% w)
		expect_gt(den, 0)
		expect_equal(res$objective_value, 1 / den)
	}
})

test_that("ratio annealing reports failure when every allocation is infeasible", {
	set.seed(1)
	expect_error(
		EDI:::annealing_solve_A_ratio(diag(2, 10), matrix(0, 10, 10), 5L, max_iter = 5L),
		"Ratio annealing found no feasible allocation",
		fixed = TRUE
	)
})
