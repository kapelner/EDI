# v1.0.7-TODO-229: KK21 exact-replay draws (condition_on_ws_for_rand_tests = FALSE) at delta = 0 formed
# pairs different from the observed ones in most draws. Cause: each replay redraws the bootstrapped matching
# cutoff (compute_bootstrapped_weighted_sqd_distances_cpp(), num_boot random pairs), not the assignment.
# With that cutoff made deterministic (every pairwise distance, no random numbers) in both the observed trial
# and the replays, every replay reproduces the observed pairing, although its assignments differ. So the pairs
# do not depend on w, and the "exact at no effect" argument for the default paired redraw holds.

kk21_canonical_pairs = function(m) {
	m = as.integer(m)
	m[is.na(m)] = 0L
	out = integer(length(m))
	ids = unique(m[m > 0L])
	for (k in seq_along(ids)) out[m == ids[k]] = k
	out
}

kk21_deterministic_cutoff_distances = function(X, w, t, num_boot) {
	idx = utils::combn(seq_len(t), 2L)
	d = X[idx[1L, ], , drop = FALSE] - X[idx[2L, ], , drop = FALSE]
	as.numeric((d^2) %*% w)
}

kk21_replay_fixture = function(seed, n = 50L) {
	set.seed(seed)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	y = 0.5 * X$x1 + rnorm(n)
	des = DesignSeqOneByOneKK21$new(n = n, response_type = "continuous", verbose = FALSE, seed = seed,
		condition_on_ws_for_rand_tests = FALSE)
	for (t in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
		des$add_one_subject_response(t, y[t])
	}
	des
}

test_that("with a deterministic matching cutoff, every KK21 replay at delta = 0 reproduces the observed pairs", {
	testthat::local_mocked_bindings(
		compute_bootstrapped_weighted_sqd_distances_cpp = kk21_deterministic_cutoff_distances,
		.package = "EDI"
	)
	for (seed in 1:3) {
		des = kk21_replay_fixture(seed)
		priv = des$.__enclos_env__$private
		observed = kk21_canonical_pairs(priv$m)
		expect_gt(max(observed), 5L)
		set.seed(7)
		w_mat = priv$replay_sequential_draws(r = 20L, engine = "r")
		m_mat = attr(w_mat, "m_mat")
		for (j in seq_len(ncol(m_mat))) {
			expect_identical(kk21_canonical_pairs(m_mat[, j]), observed, info = paste("seed", seed, "draw", j))
		}
		# the replays' assignments differ from the observed one, so the pairs did not follow w
		n_done = nrow(w_mat)
		differs = apply(w_mat, 2L, function(w) !identical(as.numeric(w), as.numeric(priv$w[seq_len(n_done)])))
		expect_gt(sum(differs), 15L)
	}
})

test_that("with the random bootstrap cutoff, replays form different pairs (the documented behaviour)", {
	des = kk21_replay_fixture(1)
	priv = des$.__enclos_env__$private
	observed = kk21_canonical_pairs(priv$m)
	set.seed(7)
	m_mat = attr(priv$replay_sequential_draws(r = 20L, engine = "r"), "m_mat")
	same = vapply(seq_len(ncol(m_mat)), function(j) identical(kk21_canonical_pairs(m_mat[, j]), observed), logical(1))
	expect_lt(sum(same), 20L)
})
