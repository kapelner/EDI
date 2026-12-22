# v1.1.0-TODO-25 (hc_sandwich_standard_errors_all_classes.md)
# Robust (sandwich) score and likelihood-ratio tests on the random-effects classes (edi_asymp(variance = "robust")),
# built from per-cluster scores: the class's Wald cluster-sandwich parts (wald_cluster_parts(), the v1.1.0-TODO-22
# exports) evaluated at the null-restricted fit, so the robust tests and the Wald CR types keep the same parameters
# (the variance-component row the exports drop, DECISION-v1.1.0-TODO-294am pending) and the same CR1 factor
# G / (G - 1) (n - 1) / (n - k) with n the fitted rows (DECISION-v1.1.0-TODO-294aq pending).
#   * the per-cluster scores sum to the class's own score on the kept parameters;
#   * the robust score and LR equal a Boos (1992) / Kent (1982) reference computed here from those cluster sums with
#     the CR1 factor written out;
#   * "auto" stays model-based, the gradient refuses robust, and unavailable cluster parts fall back to the
#     model-based p-value with the reason recorded.

re_tier_design = function(rt, n = 80, seed = 3, sd_pair = 0.8) {
	set.seed(seed)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des = DesignSeqOneByOneKK21$new(n = n, response_type = rt, verbose = FALSE)
	for (i in seq_len(n)) {
		w = des$add_one_subject_to_experiment_and_assign(X[i, ])
		eta = 0.5 * w + 0.4 * X$x1[i] + rnorm(1, 0, sd_pair)
		y = switch(rt,
			count = rpois(1, exp(eta)),
			proportion = if (runif(1) < 0.5) rbinom(1, 1, plogis(eta)) else plogis(eta + rnorm(1, 0, 0.5)),
			continuous = eta + stats::rt(1, 3),
			ordinal = sample(1:4, 1, prob = c(1, exp(eta), exp(2 * eta), exp(3 * eta))),
			survival = rexp(1, exp(-eta)))
		if (rt == "survival" && runif(1) < 0.2) des$add_one_subject_response(i, y_L = y, y_R = Inf) else des$add_one_subject_response(i, y)
	}
	des
}

re_cases = list(
	c("InferenceCountKKGLMM", "count"),
	c("InferenceOrdinalKKGLMM", "ordinal"),
	c("InferenceContinKKGLMM", "continuous"),
	c("InferencePropKKGLMM", "proportion"),
	c("InferenceSurvivalGLMMWeibullFrailtyNormalOneLik", "survival"),
	c("InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik", "survival")
)

# Boos / Kent reference at the null fit from the cluster parts: U_g = the cluster sums of the parts' score rows, the
# kept parameters `idx`, meat CR1 = G / (G - 1) (n - 1) / (n - k) sum_g U_g U_g', D = (1, -A_jl A_ll^-1) on idx.
re_robust_reference = function(inf, delta = 0) {
	priv = inf$.__enclos_env__$private
	spec = priv$get_likelihood_test_spec()
	nf = spec$fit_null(delta)
	U_all = as.numeric(spec$score(nf))
	A_all = as.matrix(priv$get_score_test_information_matrix(spec, nf))
	parts = spec$robust_cluster_parts(nf)
	sp = parts$sandwich_parts
	idx = as.integer(sp$param_idx)
	Sg = rowsum(as.matrix(sp$scores), parts$cluster_ids)
	n = nrow(as.matrix(sp$scores)); G = nrow(Sg); k = length(idx)
	meat = G / (G - 1) * (n - 1) / (n - k) * crossprod(Sg)
	U = U_all[idx]; A = A_all[idx, idx, drop = FALSE]; A = (A + t(A)) / 2
	j = match(spec$j, idx)
	l = setdiff(seq_along(idx), j)
	D = numeric(k); D[j] = 1
	if (length(l)) D[l] = -as.numeric(A[j, l, drop = FALSE] %*% solve(A[l, l, drop = FALSE]))
	v_rob = as.numeric(t(D) %*% meat %*% D)
	info_eff = if (length(l)) as.numeric(A[j, j] - A[j, l, drop = FALSE] %*% solve(A[l, l, drop = FALSE], A[l, j, drop = FALSE])) else A[j, j]
	lr = 2 * (spec$neg_loglik(nf) - spec$neg_loglik(spec$full_fit))
	list(Sg = Sg, U = U, idx = idx, score = sum(D * U)^2 / v_rob, ratio = info_eff / v_rob, lr = lr)
}

re_pval = function(inf, test, variance) suppressWarnings(inf$compute_pval(procedure = edi_asymp(test = test, variance = variance)))

test_that("random-effects robust score and LR equal the Boos / Kent reference from the per-cluster scores", {
	for (cs in re_cases) {
		inf = get(cs[1])$new(re_tier_design(cs[2]))
		ref = re_robust_reference(inf)
		lbl = cs[1]
		expect_lt(max(abs(colSums(ref$Sg) - ref$U)), 1e-8 * max(1, abs(ref$U)), label = paste(lbl, "cluster sums vs score"))
		for (test in c("score", "lik_ratio")) {
			r = re_pval(inf, test, "robust")
			want = if (test == "score") ref$score else ref$lr * ref$ratio
			expect_equal(as.numeric(r), stats::pchisq(want, 1, lower.tail = FALSE), tolerance = 1e-8, label = paste(lbl, test))
			expect_identical(attr(r, "diagnostics")$variance_used, "robust", label = paste(lbl, test))
		}
	}
})

test_that("random-effects classes: \"auto\" stays model-based, the gradient refuses robust", {
	props = EDI:::EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES
	for (cs in re_cases) {
		e = props[[cs[1]]]
		expect_setequal(e$robust_tests, c("score", "lik_ratio"))
		expect_identical(unname(e$likelihood_variance_default), rep("model", 3L), label = cs[1])
		expect_true("robust" %in% EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cs[1]]]$likelihood_test_variances, label = cs[1])
	}
	inf = InferenceCountKKGLMM$new(re_tier_design("count"))
	expect_equal(as.numeric(re_pval(inf, "score", "auto")), as.numeric(re_pval(inf, "score", "model")), tolerance = 1e-12)
	expect_error(inf$compute_pval(procedure = edi_asymp(test = "gradient", variance = "robust")), "planned for EDI v1.2.0",
		class = "edi_unsupported_procedure")
})

test_that("random-effects classes: unavailable cluster parts fall back to the model-based p-value with the reason", {
	inf = InferenceCountKKGLMM$new(re_tier_design("count"))
	priv = inf$.__enclos_env__$private
	spec0 = priv$get_likelihood_test_spec()
	spec0$robust_cluster_parts = function(fit) list(na_reason = "sandwich_parts_unavailable")
	unlockBinding("get_likelihood_test_spec", priv)
	priv$get_likelihood_test_spec = function() spec0
	r = re_pval(inf, "lik_ratio", "robust")
	expect_identical(attr(r, "diagnostics")$variance_used, "model")
	expect_true(nzchar(attr(r, "diagnostics")$variance_fallback_reason))
	expect_equal(as.numeric(r), as.numeric(re_pval(inf, "lik_ratio", "model")), tolerance = 1e-12)
})
