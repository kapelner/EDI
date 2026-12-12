# v1.0.7-TODO-26 (cross_platform_reproducibility.md TODO-6, required test): a constructed fixture with exactly tied
# swaps (every covariate row appears twice, so swapping either copy gives the same objective) where perturbing one
# covariate by one ulp leaves the seed-pinned allocations unchanged. The swap search treats candidates within
# sqrt(.Machine$double.eps) * max(1, |best|) of the best as tied and takes the lowest (treated, control) subject
# index (greedy_pairwise_swap_engine.h); before that rule a last-bit change could pick the other copy. The native
# suite checks the same rule on the engine directly (cpp_tests/optimizer, "A one-ulp tie in a swap round ...").

tie_fixture_X = local({
	set.seed(4242L)
	half = data.frame(a = sample(c(-1, 1, 2), 12L, TRUE), b = sample(c(-2, 1, 3), 12L, TRUE))
	half[rep(seq_len(nrow(half)), each = 2L), , drop = FALSE]
})

tie_fixture_draws = function(class_name, X, r = 16L) {
	des = get(class_name)$new(n = nrow(X), response_type = "continuous")
	des$add_all_subjects_to_experiment(X)
	set.seed(20261207L)
	suppressMessages(des$draw_ws_according_to_design(r))
}

test_that("a one-ulp covariate perturbation leaves exactly tied optimizer draws unchanged", {
	X_ulp = tie_fixture_X
	i = which(X_ulp$a == 1)[1L]
	X_ulp$a[i] = 1 + .Machine$double.eps      # the next double above 1
	expect_false(identical(X_ulp, tie_fixture_X))
	expect_equal(X_ulp$a[i] - 1, .Machine$double.eps)
	for (class_name in c("DesignFixedGreedy", "DesignFixedGreedyDOptimal", "DesignFixedMatchingGreedyPairSwitching")) {
		expect_identical(tie_fixture_draws(class_name, X_ulp), tie_fixture_draws(class_name, tie_fixture_X), info = class_name)
	}
})

test_that("the fixture is sensitive: a large change to the same covariate moves the draws", {
	X_big = tie_fixture_X
	X_big$a[which(X_big$a == 1)[1L]] = 5
	moved = vapply(c("DesignFixedGreedy", "DesignFixedGreedyDOptimal", "DesignFixedMatchingGreedyPairSwitching"),
		function(cl) !identical(tie_fixture_draws(cl, X_big), tie_fixture_draws(cl, tie_fixture_X)), logical(1))
	expect_true(any(moved))
})
