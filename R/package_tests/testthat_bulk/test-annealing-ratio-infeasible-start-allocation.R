# Numerical-robustness review audit, 2026-12-05: For the "ratio" objective, the move loop treats a
# denominator n_T - w'Pw <= 1e-12 as infeasible. The starting BCRD allocation is never checked the
# same way. When a chain starts at an allocation whose denominator is <= 0, f_cur = (w'Hw + 1)/den is
# negative (or huge). That start becomes the chain best, and no feasible (positive) state can beat
# it. The kernel then returns an infeasible allocation with a negative objective_value. The R-side
# f_exact scores that allocation as Inf, and optimal_solve_auto's `res$objective_value <
# ann$objective_value` comparison prefers the bogus annealing result.
# Where: R/EDI/src/design_optimal_annealing_search.cpp:178 (kind: near_zero_division).
# On commit 50b927ec8608 this test failed with: Expected `den > 0` to be TRUE. Differences: `actual`:
# FALSE `expected`: TRUE
# Remove the skip() once a release TODO covers this finding, and cite that TODO here
# (v<version>-TODO-<n>).

test_that("annealing ratio objective never returns an infeasible start allocation with a negative objective", {
	skip("open a release TODO for this")
		set.seed(11)
		P = diag(c(3, 3, 0, 0))
		H = diag(4)
		# only allocation {3,4} has n_T - w'Pw > 0; its objective is (2 + 1) / 2 = 1.5
		res = EDI:::annealing_solve_A_ratio(P, H, n_T = 2L, n_chains = 8L, max_iter = 200L,
			initial_temp = 1, cooling_rate = 0.95)
		w = as.numeric(res$w)
		den = 2 - drop(t(w) %*% P %*% w)
		expect_true(den > 0)
		expect_true(res$objective_value > 0)
		expect_equal(res$objective_value, 1.5, tolerance = 1e-10)
		expect_equal(w, c(0, 0, 1, 1))
})
