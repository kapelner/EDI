# DECISION-v1.1.0-TODO-299g and DECISION-v1.1.0-TODO-299aq (unified_procedure_api.md §5 and R6; v1.1.0-TODO-299
# Phase 5, first default flip): "auto" draws are 999 for p-values, 501 for SEs and sized for 25 (50 for BCa /
# studentized types) draws per interval tail for the bootstrap families; 999 / 1999 for randomization p-values /
# intervals; and the randomization test enumerates every assignment of the design when its law is uniform and
# listable and N_W (the number of assignments) is at most max_N_W_exact_enumeration (default 10,000) for a cheap
# statistic, or at most the smaller of that and the Monte Carlo r otherwise.

edi_299g_design = function(kind, n, response_type = "continuous", seed = 11L) {
	set.seed(seed)
	X = data.frame(x1 = round(stats::rnorm(n), 6), stratum = factor(rep(c("a", "b"), length.out = n)),
		cl = factor(rep(seq_len(ceiling(n / 2)), each = 2L)[seq_len(n)]))
	des = switch(kind,
		ibcrd = DesignFixediBCRD$new(response_type = response_type, n = n, seed = seed, design_formula = ~ x1),
		bernoulli = DesignFixedBernoulli$new(response_type = response_type, n = n, seed = seed, design_formula = ~ x1),
		bernoulli_unfair = DesignFixedBernoulli$new(response_type = response_type, prob_T = 0.3, n = n, seed = seed, design_formula = ~ x1),
		blocking = DesignFixedBlocking$new(strata_cols = "stratum", response_type = response_type, n = n, seed = seed),
		cluster = DesignFixedCluster$new(cluster_col = "cl", response_type = response_type, n = n, seed = seed),
		match = DesignFixedBinaryMatch$new(response_type = response_type, n = n, seed = seed, design_formula = ~ x1),
		kk14 = DesignSeqOneByOneKK14$new(response_type = response_type, n = n, seed = seed, design_formula = ~ x1))
	if (identical(kind, "kk14")) {
		for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	} else {
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
	}
	w = as.integer(des$get_w() == 1)
	set.seed(seed + 1L)
	y = switch(response_type,
		continuous = round(1 + 0.4 * w + 0.5 * X$x1 + stats::rnorm(n), 6),
		incidence = stats::rbinom(n, 1, stats::plogis(0.6 * w + 0.4 * X$x1)))
	if (identical(kind, "kk14")) for (i in seq_len(n)) des$add_one_subject_response(i, y = y[i]) else des$add_all_subject_responses(y)
	des
}

edi_299g_args = function(res) procedure_used(res)$args

test_that("bootstrap B: 999 for p-values, 501 for SEs, 25 / 50 draws per interval tail (DECISION-v1.1.0-TODO-299g / 299aq)", {
	expect_identical(EDI:::edi_default_bootstrap_B("pval"), 999L)
	expect_identical(EDI:::edi_default_bootstrap_B("se"), 501L)
	expect_identical(EDI:::edi_default_bootstrap_B("ci", "percentile", 0.05), 999L)
	expect_identical(EDI:::edi_default_bootstrap_B("ci", "basic", 0.05), 999L)
	expect_identical(EDI:::edi_default_bootstrap_B("ci", "bca", 0.05), 1999L)
	expect_identical(EDI:::edi_default_bootstrap_B("ci", "studentized", 0.05), 1999L)
	expect_identical(EDI:::edi_default_bootstrap_B("ci", "bootstrap-t", 0.05), 1999L)
	expect_identical(EDI:::edi_default_bootstrap_B("ci", "percentile", 0.10), 499L)
	expect_identical(EDI:::edi_default_bootstrap_B("ci", "percentile", 0.01), 4999L)
	expect_identical(EDI:::edi_default_bootstrap_B("ci", "bca", 0.10), 999L)
	expect_identical(EDI:::edi_default_randomization_draws("pval"), 999L)
	expect_identical(EDI:::edi_default_randomization_draws("ci"), 1999L)
})

test_that("the verbs record the new B for each bootstrap family and the CI's alpha (DECISION-v1.1.0-TODO-299g)", {
	inf = InferenceContinOLS$new(edi_299g_design("ibcrd", 40L))
	inf$num_cores = 1L
	expect_identical(edi_299g_args(inf$compute_se(procedure = edi_bootstrap()))$B, 501L)
	expect_identical(edi_299g_args(inf$compute_pval(procedure = edi_bootstrap(type = "percentile")))$B, 999L)
	expect_identical(edi_299g_args(inf$compute_ci(procedure = edi_bootstrap(type = "percentile")))$B, 999L)
	expect_identical(edi_299g_args(inf$compute_ci(procedure = edi_bootstrap(type = "percentile"), alpha = 0.1))$B, 499L)
	# the resolution cache keys an interval on alpha: back at 0.05 the B is 999 again
	expect_identical(edi_299g_args(inf$compute_ci(procedure = edi_bootstrap(type = "percentile"), alpha = 0.05))$B, 999L)
	expect_identical(edi_299g_args(inf$compute_ci(procedure = edi_bootstrap(type = "bca")))$B, 1999L)
	expect_identical(edi_299g_args(inf$compute_ci(procedure = edi_bootstrap(weights = "bayesian")))$B, 999L)
	expect_identical(edi_299g_args(inf$compute_pval(procedure = edi_rand_bootstrap()))$B, 999L)
	# an explicit B is kept
	expect_identical(edi_299g_args(inf$compute_ci(procedure = edi_bootstrap(type = "percentile", B = 101)))$B, 101L)
})

test_that("the resolved B reaches the computation: the draws number B", {
	inf = InferenceContinOLS$new(edi_299g_design("ibcrd", 40L))
	inf$num_cores = 1L
	d = resampled_draws(inf$compute_se(procedure = edi_bootstrap()))
	expect_length(d, 501L)
})

test_that("the design assignment counts are the size of each uniform law, else NULL", {
	expect_equal(EDI:::edi_design_assignment_count(edi_299g_design("ibcrd", 10L)), choose(10, 5))
	expect_equal(EDI:::edi_design_assignment_count(edi_299g_design("bernoulli", 9L)), 2^9)
	expect_null(EDI:::edi_design_assignment_count(edi_299g_design("bernoulli_unfair", 9L)))
	expect_equal(EDI:::edi_design_assignment_count(edi_299g_design("blocking", 12L)), choose(6, 3)^2)
	expect_equal(EDI:::edi_design_assignment_count(edi_299g_design("cluster", 16L)), choose(8, 4))
	expect_equal(EDI:::edi_design_assignment_count(edi_299g_design("match", 14L)), 2^7)
	expect_null(EDI:::edi_design_assignment_count(edi_299g_design("kk14", 12L)))
})

test_that("each enumeration lists distinct assignments of the design, the realized one among them", {
	for (kind in c("ibcrd", "bernoulli", "blocking", "cluster", "match")) {
		n = switch(kind, ibcrd = 10L, bernoulli = 8L, blocking = 12L, cluster = 12L, match = 12L)
		des = edi_299g_design(kind, n)
		W = EDI:::edi_design_enumerate_assignments(des)
		expect_equal(ncol(W), EDI:::edi_design_assignment_count(des), info = kind)
		expect_identical(anyDuplicated(t(W)), 0L, info = kind)
		expect_true(any(colSums(abs(W - des$get_w())) == 0), info = kind)
		# every listed assignment is one the design's own draws can make
		draws = des$draw_ws_according_to_design(200L)
		keyW = apply(W, 2L, paste, collapse = "")
		expect_true(all(apply(draws, 2L, paste, collapse = "") %in% keyW), info = kind)
	}
})

test_that("auto enumerates on a small design and gives the exact p-value b / N (score and refit statistics)", {
	des = edi_299g_design("ibcrd", 12L)
	inf = InferenceContinOLS$new(des)
	inf$num_cores = 1L
	W = EDI:::edi_design_enumerate_assignments(des)
	w = des$get_w(); y = des$get_y(); x1 = des$get_X_raw()$x1
	tol = 1e-10
	# score statistic (the default here, DECISION-v1.1.0-TODO-300w): sum w_i r_i with r the null-fit residuals
	p = inf$compute_pval(procedure = edi_randomization())
	a = edi_299g_args(p)
	expect_identical(a$enumeration, "exact")
	expect_identical(a$statistic, "score")
	expect_identical(a$r, as.integer(choose(12, 6) - 1))
	res = stats::resid(stats::lm(y ~ x1))
	ts = colSums(W * res); t0 = sum(w * res)
	expect_equal(as.numeric(p), mean(abs(ts) >= abs(t0) - tol), tolerance = 1e-12)
	# the refit statistic: the OLS treatment coefficient
	pr = inf$compute_pval(procedure = edi_randomization(statistic = "estimate"))
	expect_identical(edi_299g_args(pr)$enumeration, "exact")
	b_of = function(ww) stats::coef(stats::lm(y ~ ww + x1))[[2L]]
	ts = apply(W, 2L, b_of); t0 = b_of(w)
	expect_equal(as.numeric(pr), mean(abs(ts) >= abs(t0) - tol), tolerance = 1e-12)
	# the exact test needs no seed: another seed gives the same p-value
	expect_equal(as.numeric(inf$compute_pval(procedure = edi_randomization(seed = 99))), as.numeric(p))
})

test_that("an explicit r, explicit permutations or enumeration = 'monte_carlo' keep Monte Carlo draws", {
	inf = InferenceContinOLS$new(edi_299g_design("ibcrd", 12L))
	inf$num_cores = 1L
	a = edi_299g_args(inf$compute_pval(procedure = edi_randomization(r = 199)))
	expect_identical(a$enumeration, "monte_carlo"); expect_identical(a$r, 199L)
	a = edi_299g_args(inf$compute_pval(procedure = edi_randomization(enumeration = "monte_carlo")))
	expect_identical(a$enumeration, "monte_carlo"); expect_identical(a$r, 999L)
	W = inf$.__enclos_env__$private$des_obj$draw_ws_according_to_design(300L)
	a = edi_299g_args(inf$compute_pval(procedure = edi_randomization(permutations = W)))
	expect_identical(a$enumeration, "monte_carlo"); expect_identical(a$r, 300L)
	# an exact result is not served for a Monte Carlo call with the same r (the memo keys on enumeration)
	pe = inf$compute_pval(procedure = edi_randomization())
	pm = inf$compute_pval(procedure = edi_randomization(r = edi_299g_args(pe)$r, enumeration = "monte_carlo"))
	expect_identical(edi_299g_args(pm)$enumeration, "monte_carlo")
})

test_that("the cost guard: a costly refit statistic enumerates only up to the Monte Carlo r, a cheap one up to 10,000", {
	des = edi_299g_design("ibcrd", 14L, "incidence")  # choose(14, 7) = 3432 assignments
	logit = InferenceIncidLogRegr$new(des)
	logit$num_cores = 1L
	a = edi_299g_args(logit$compute_pval(procedure = edi_randomization(statistic = "estimate")))
	expect_identical(a$enumeration, "monte_carlo"); expect_identical(a$r, 999L)
	if ("score" %in% logit$get_supported_values("randomization", "statistic", "pval")) {
		a = edi_299g_args(logit$compute_pval(procedure = edi_randomization(statistic = "score")))
		expect_identical(a$enumeration, "exact"); expect_identical(a$r, 3431L)
	}
	# a closed-form refit statistic is cheap
	ols = InferenceContinOLS$new(edi_299g_design("ibcrd", 14L))
	ols$num_cores = 1L
	a = edi_299g_args(ols$compute_pval(procedure = edi_randomization(statistic = "estimate")))
	expect_identical(a$enumeration, "exact"); expect_identical(a$r, 3431L)
	# past 10,000 (choose(16, 8) = 12870) every statistic is Monte Carlo
	ols16 = InferenceContinOLS$new(edi_299g_design("ibcrd", 16L))
	ols16$num_cores = 1L
	a = edi_299g_args(ols16$compute_pval(procedure = edi_randomization()))
	expect_identical(a$enumeration, "monte_carlo"); expect_identical(a$r, 999L)
})

test_that("max_N_W_exact_enumeration caps auto enumeration; the cost guard still holds for a costly statistic (DECISION-v1.1.0-TODO-299aq)", {
	is_auto = function(x) identical(x, "auto")
	args = function(...) utils::modifyList(list(r = "auto", enumeration = "auto", permutations = NULL), list(...))
	expect_identical(formals(edi_randomization)$max_N_W_exact_enumeration, 10000L)
	# a raised cap enumerates choose(16, 8) = 12870 under "auto" for a cheap statistic
	ols16 = InferenceContinOLS$new(edi_299g_design("ibcrd", 16L))
	ols16$num_cores = 1L
	a = edi_299g_args(ols16$compute_pval(procedure = edi_randomization(max_N_W_exact_enumeration = 20000)))
	expect_identical(a$enumeration, "exact"); expect_identical(a$r, 12869L)
	# a lowered cap keeps Monte Carlo where the default would enumerate (choose(12, 6) = 924)
	ols12 = InferenceContinOLS$new(edi_299g_design("ibcrd", 12L))
	en = EDI:::edi_resolve_rand_enumeration(ols12, "pval", args(max_N_W_exact_enumeration = 500L), is_auto, "estimate")
	expect_identical(en$enumeration, "monte_carlo"); expect_identical(en$r, 999L)
	en = EDI:::edi_resolve_rand_enumeration(ols12, "pval", args(), is_auto, "estimate")
	expect_identical(en$enumeration, "exact"); expect_identical(en$N_W, choose(12, 6))
	# a costly statistic stays at most at the Monte Carlo r whatever the cap (choose(14, 7) = 3432 > 999)
	logit = InferenceIncidLogRegr$new(edi_299g_design("ibcrd", 14L, "incidence"))
	en = EDI:::edi_resolve_rand_enumeration(logit, "pval", args(max_N_W_exact_enumeration = 50000L), is_auto, "estimate")
	expect_identical(en$enumeration, "monte_carlo")
	# explicit "exact" lists past 100,000 only when the cap allows it (choose(20, 10) = 184756)
	ols20 = InferenceContinOLS$new(edi_299g_design("ibcrd", 20L))
	en = EDI:::edi_resolve_rand_enumeration(ols20, "pval", args(enumeration = "exact"), is_auto, "estimate")
	expect_true(is.na(en$r))
	en = EDI:::edi_resolve_rand_enumeration(ols20, "pval", args(enumeration = "exact", max_N_W_exact_enumeration = 200000L), is_auto, "estimate")
	expect_identical(en$r, 184755L)
	# the cap is a count of at least 2
	expect_error(ols12$compute_pval(procedure = edi_randomization(max_N_W_exact_enumeration = 1)))
	expect_error(ols12$compute_pval(procedure = edi_randomization(max_N_W_exact_enumeration = "lots")))
})

test_that("intervals: 1999 Monte Carlo draws, or exact when the enumeration can reject at alpha", {
	ols = InferenceContinOLS$new(edi_299g_design("ibcrd", 12L))
	ols$num_cores = 1L
	a = edi_299g_args(ols$compute_ci(procedure = edi_randomization()))
	expect_identical(a$enumeration, "exact"); expect_identical(a$r, 923L)
	big = InferenceContinOLS$new(edi_299g_design("ibcrd", 40L))
	big$num_cores = 1L
	a = edi_299g_args(big$compute_ci(procedure = edi_randomization()))
	expect_identical(a$enumeration, "monte_carlo"); expect_identical(a$r, 1999L)
	# 2^4 = 16 assignments cannot reject at alpha = 0.05 (2 / 16 > alpha): auto falls back to Monte Carlo
	tiny = EDI:::edi_resolve_rand_enumeration(InferenceContinOLS$new(edi_299g_design("match", 8L)), "ci",
		list(r = "auto", enumeration = "auto", permutations = NULL), function(x) identical(x, "auto"), "score", alpha = 0.05)
	expect_identical(tiny$enumeration, "monte_carlo")
})

test_that("enumeration = 'exact' is refused on a design that cannot be listed, and offered only where it can", {
	inf = InferenceContinOLS$new(edi_299g_design("kk14", 12L))
	inf$num_cores = 1L
	expect_false("exact" %in% inf$get_supported_values("randomization", "enumeration", "pval"))
	expect_error(inf$compute_pval(procedure = edi_randomization(enumeration = "exact")), class = "edi_unsupported_procedure")
	small = InferenceContinOLS$new(edi_299g_design("ibcrd", 12L))
	expect_true("exact" %in% small$get_supported_values("randomization", "enumeration", "pval"))
	# explicit exact works past the auto limit (choose(16, 8) = 12870 <= 100,000)
	ols16 = InferenceContinOLS$new(edi_299g_design("ibcrd", 16L))
	ols16$num_cores = 1L
	a = edi_299g_args(ols16$compute_pval(procedure = edi_randomization(enumeration = "exact")))
	expect_identical(a$enumeration, "exact"); expect_identical(a$r, 12869L)
})
