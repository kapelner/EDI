# v1.0.6-TODO-236 and v1.0.7-TODO-226: randomization draws of KK21 / KK21stepwise with
# condition_on_ws_for_rand_tests = FALSE replay the whole sequential design.
# - Each draw forms its own pairs; the draws used to return only w and the statistic
#   used the observed pairs, so nearly every draw left some observed pair in one arm
#   and its statistic was NA. Each draw now carries its pairs (permutations$m_mat).
# - Testing H0: tau = delta != 0, each draw is replayed (same seed) on the responses
#   the design would have seen under H0, y_delta + delta * w, so the test, and the
#   randomization CI built from it, is exact.
# - The replay runs in C++ (kk21_replay_draws_cpp); replay_sequential_draws_r() is the R
#   reference, and the two give identical draws.

make_kk21_replay_design = function(gen = DesignSeqOneByOneKK21stepwise, n = 50L, seed = 11L, cond = FALSE,
		discrete = FALSE) {
	set.seed(seed)
	X = if (discrete) {
		data.frame(x1 = sample(0:2, n, TRUE), x2 = sample(0:1, n, TRUE), x3 = sample(1:4, n, TRUE))
	} else {
		data.frame(x1 = rnorm(n), x2 = rnorm(n), x3 = rnorm(n))
	}
	d = gen$new(n = n, response_type = "continuous", verbose = FALSE, condition_on_ws_for_rand_tests = cond)
	for (i in seq_len(n)) {
		d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		d$add_one_subject_response(i, 2 * X$x1[i] + X$x2[i] + d$get_w()[i] + rnorm(1))
	}
	d
}

expect_well_formed_pairs = function(perms) {
	for (j in seq_len(ncol(perms$w_mat))) {
		m = perms$m_mat[, j]; w = perms$w_mat[, j]
		for (k in unique(m[m > 0L])) {
			expect_equal(sum(m == k), 2L)
			expect_equal(sum(w[m == k]), 1)
		}
	}
}

test_that("each replay draw carries its own well-formed pairs and a seed", {
	for (gen in list(DesignSeqOneByOneKK21, DesignSeqOneByOneKK21stepwise)) {
		d = make_kk21_replay_design(gen)
		inf = InferenceContinKKOLSOneLik$new(d, verbose = FALSE)
		inf$num_cores = 1L
		perms = inf$.__enclos_env__$private$generate_permutations(20L)
		expect_false(is.null(perms$m_mat))
		expect_identical(dim(perms$m_mat), dim(perms$w_mat))
		expect_length(perms$draw_seeds, 20L)
		expect_null(attr(perms$w_mat, "m_mat"))
		expect_well_formed_pairs(perms)
		t0 = resampled_draws(inf$compute_pval(delta = 0, procedure = edi_randomization(r = 20L, permutations = perms), control = edi_control(show_progress = FALSE)))
		expect_true(all(is.finite(t0)))
	}
})

test_that("the default (conditioning) draws carry no pairs or seeds and keep the affine shortcut", {
	d = make_kk21_replay_design(DesignSeqOneByOneKK21, cond = TRUE)
	inf = InferenceContinKKOLSOneLik$new(d, verbose = FALSE)
	priv = inf$.__enclos_env__$private
	perms = priv$generate_permutations(20L)
	expect_null(perms$m_mat)
	expect_null(perms$draw_seeds)
	expect_false(priv$rand_draws_depend_on_delta())
	expect_true(priv$supports_additive_delta_shift("none"))
})

test_that("a replay is reproducible from its seeds and leaves the caller's RNG stream alone", {
	d = make_kk21_replay_design(DesignSeqOneByOneKK21)
	dp = d$duplicate()$.__enclos_env__$private
	seeds = c(5L, 77L, 901L)
	set.seed(42); before = .Random.seed
	a = dp$replay_sequential_draws(draw_seeds = seeds)
	expect_identical(.Random.seed, before)
	b = dp$replay_sequential_draws(draw_seeds = seeds)
	expect_identical(a, b)
	expect_identical(attr(a, "draw_seeds"), seeds)
	# The design itself is restored after the replays.
	expect_identical(dp$w, d$.__enclos_env__$private$w)
	expect_identical(dp$m, d$.__enclos_env__$private$m)
})

test_that("at a nonzero delta the replay draws are regenerated under the null responses", {
	d = make_kk21_replay_design(DesignSeqOneByOneKK21)
	inf = InferenceContinKKOLSOneLik$new(d, verbose = FALSE)
	inf$num_cores = 1L
	priv = inf$.__enclos_env__$private
	expect_true(priv$rand_draws_depend_on_delta())
	expect_false(priv$supports_additive_delta_shift("none"))
	perms = priv$generate_permutations(20L)
	y_delta = priv$setup_randomization_template_and_shifts(1, "none")$y_delta
	p1 = priv$permutations_for_delta(perms, 1, "none", y_delta)
	expect_identical(p1$draw_seeds, perms$draw_seeds)
	expect_well_formed_pairs(p1)
	# Draw j at delta = 1 is exactly the replay with seed j on the null responses.
	dp = d$duplicate()$.__enclos_env__$private
	direct = dp$replay_sequential_draws(draw_seeds = perms$draw_seeds[1:3],
		null_responses = list(control = y_delta, treated = y_delta + 1))
	expect_equal(p1$w_mat[, 1:3], unname(matrix(as.numeric(direct), nrow(direct))))
	expect_equal(p1$m_mat[, 1:3], unname(attr(direct, "m_mat")))
	# delta = 0 passes the draws through unchanged.
	expect_identical(priv$permutations_for_delta(perms, 0, "none", NULL), perms)
	# The distribution at delta uses the regenerated draws.
	t1 = resampled_draws(inf$compute_pval(delta = 1, procedure = edi_randomization(r = 20L, permutations = perms), control = edi_control(show_progress = FALSE)))
	expect_true(all(is.finite(t1)))
})

test_that("the state-based worker path uses each replay draw's pairs", {
	d = make_kk21_replay_design()
	inf = InferenceAllKKMeanDiffIVWC$new(d, verbose = FALSE)
	inf$num_cores = 1L
	perms = inf$.__enclos_env__$private$generate_permutations(20L)
	# Without seeds the draws are not regenerated, so the delta = 0 C++ kernel (reads
	# permutations$m_mat) and the reusable worker states at a tiny delta see the same
	# draws and must agree up to the tiny shift.
	perms$draw_seeds = NULL
	t_fast = resampled_draws(inf$compute_pval(delta = 0, procedure = edi_randomization(r = 20L, permutations = perms), control = edi_control(show_progress = FALSE)))
	t_worker = resampled_draws(inf$compute_pval(delta = 1e-9, procedure = edi_randomization(r = 20L, permutations = perms), control = edi_control(show_progress = FALSE)))
	expect_true(all(is.finite(t_fast)))
	expect_equal(t_worker, t_fast, tolerance = 1e-6)
})

test_that("the C++ replay gives exactly the R reference replay's draws", {
	for (gen in list(DesignSeqOneByOneKK21, DesignSeqOneByOneKK21stepwise)) {
		for (discrete in c(FALSE, TRUE)) {
			d = make_kk21_replay_design(gen, n = 60L, discrete = discrete)
			dp = d$duplicate()$.__enclos_env__$private
			y = dp$y; w = dp$w
			null_responses = list(control = y - 0.8 * w, treated = y - 0.8 * w + 0.8)
			for (nr in list(NULL, null_responses)) {
				a = dp$replay_sequential_draws(draw_seeds = 1:8, null_responses = nr, engine = "r")
				b = dp$replay_sequential_draws(draw_seeds = 1:8, null_responses = nr, engine = "cpp")
				expect_identical(unname(b[, ]), unname(a[, ]))
				expect_identical(attr(b, "m_mat"), attr(a, "m_mat"))
			}
		}
	}
})

test_that("the C++ replay matches the R reference on the KK14 burn-in branch and other responses", {
	# p = 10 covariates: matching starts (t > 0.35 n) before 2 (p + 2) responses exist, so
	# early positions use KK14's matching rule inside the replay.
	set.seed(3)
	n = 50L; p = 10L
	X = as.data.frame(matrix(rnorm(n * p), n, p))
	d = DesignSeqOneByOneKK21$new(n = n, response_type = "continuous", condition_on_ws_for_rand_tests = FALSE)
	for (i in seq_len(n)) {
		d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		d$add_one_subject_response(i, X[i, 1] + rnorm(1))
	}
	dp = d$duplicate()$.__enclos_env__$private
	a = dp$replay_sequential_draws(draw_seeds = 1:6, engine = "r")
	b = dp$replay_sequential_draws(draw_seeds = 1:6, engine = "cpp")
	expect_identical(unname(b[, ]), unname(a[, ]))
	expect_identical(attr(b, "m_mat"), attr(a, "m_mat"))
	expect_true(all(attr(b, "m_mat") >= 0L))
	for (rt in c("incidence", "count", "survival")) {
		set.seed(4)
		n = 50L
		X = as.data.frame(matrix(rnorm(n * 3), n, 3))
		lp = 1.2 * X[[1]]
		y = switch(rt, incidence = rbinom(n, 1, plogis(lp)), count = rpois(n, exp(0.4 * lp)), survival = rexp(n, exp(-0.3 * lp)))
		d = DesignSeqOneByOneKK21stepwise$new(n = n, response_type = rt, condition_on_ws_for_rand_tests = FALSE)
		for (i in seq_len(n)) {
			d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
			d$add_one_subject_response(i, y[i])
		}
		dp = d$duplicate()$.__enclos_env__$private
		a = dp$replay_sequential_draws(draw_seeds = 1:4, engine = "r")
		b = dp$replay_sequential_draws(draw_seeds = 1:4, engine = "cpp")
		expect_identical(unname(b[, ]), unname(a[, ]), info = rt)
		expect_identical(attr(b, "m_mat"), attr(a, "m_mat"), info = rt)
	}
})

test_that("the C++ replay matches the R reference on KK14-rule near-ties from a 0.1 covariate grid", {
	# v1.0.7-TODO-28: with 10 covariates the KK14 rule is used until 24 responses are in. Two
	# covariates sit on a 0.1 grid, where the rule's distances have ties that rounding splits by
	# an ulp; the other eight each single out one early subject, so they add no ties of their own.
	# lambda = 1 makes the KK14 cutoff infinite, so every KK14-rule subject must match.
	n = 50L; p = 10L
	for (gen in list(DesignSeqOneByOneKK21, DesignSeqOneByOneKK21stepwise)) for (seed in 1:2) for (lambda in c(0.5, 1)) {
		set.seed(seed)
		X = as.data.frame(matrix(sample(0:4, n * 2L, TRUE), n, 2L)) / 10
		for (j in seq_len(p - 2L)) X[[paste0("z", j)]] = as.numeric(seq_len(n) == j)
		y = 10 * X[[1]] + rnorm(n)
		d = gen$new(n = n, response_type = "continuous", condition_on_ws_for_rand_tests = FALSE,
			lambda = lambda, t_0_pct = 0.1)
		for (i in seq_len(n)) {
			d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
			d$add_one_subject_response(i, y[i])
		}
		dp = d$duplicate()$.__enclos_env__$private
		a = dp$replay_sequential_draws(draw_seeds = 1:20, engine = "r")
		b = dp$replay_sequential_draws(draw_seeds = 1:20, engine = "cpp")
		expect_identical(unname(b[, ]), unname(a[, ]))
		expect_identical(attr(b, "m_mat"), attr(a, "m_mat"))
	}
})
