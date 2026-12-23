# v1.1.0-TODO-294 TODO-25
# Robust (sandwich) score and likelihood-ratio tests on the tier-3 likelihood classes, through
# edi_asymp(variance = "robust") (hc_sandwich_standard_errors_all_classes.md plan TODO-25; the v1.1.0-TODO-174
# machinery fed by the per-unit scores of plan TODO-17 / 18 / 20):
#   * the robust score statistic equals an independent R reference in the Boos (1992) partialled form, and the robust
#     LR equals the LR times V_model / V_robust (Kent 1982), both from the per-unit scores at the null fit, to 1e-8;
#   * the per-unit scores the robust tests use sum to the class's own score and, for the per-unit-by-row scores of
#     beta regression, equal the fit's C++ sandwich_parts scores;
#   * under a correctly specified model the robust and model-based statistics agree (loosely) at large n;
#   * refusals: the robust gradient (planned for v1.2.0) on the new classes, the Bartlett LR, a class without a robust
#     form; an NA robust p-value falls back to the model-based one with the reason in the result's diagnostics;
#   * variance = "auto" resolves per class and test from EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES.

make_design = function(response_type, n, seed, y_fun) {
	set.seed(seed)
	X = data.frame(x1 = stats::rnorm(n), x2 = stats::rnorm(n), x3 = stats::rbinom(n, 1L, 0.5))
	des = DesignFixedBernoulli$new(n = n, response_type = response_type)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	y = y_fun(X, des$get_w())
	if (is.list(y)) do.call(des$add_all_subject_responses, y) else des$add_all_subject_responses(y)
	des
}
ordinal_design = function(n = 150, seed = 1) make_design("ordinal", n, seed, function(X, w) {
	lat = 0.6 * X$x1 - 0.4 * X$x3 + stats::rlogis(nrow(X))
	factor(cut(lat, c(-Inf, -1, 0, 1, Inf), labels = FALSE), levels = 1:4, ordered = TRUE)
})
proportion_design = function(n = 150, seed = 2) make_design("proportion", n, seed, function(X, w) {
	mu = stats::plogis(0.5 * X$x1)
	pmin(pmax(stats::rbeta(nrow(X), 8 * mu, 8 * (1 - mu)), 1e-4), 1 - 1e-4)
})
survival_design = function(n = 150, seed = 3) make_design("survival", n, seed, function(X, w) {
	t = stats::rweibull(nrow(X), shape = 1.5, scale = exp(0.5 * X$x1))
	cens = stats::rexp(nrow(X), 0.3)
	ev = t <= cens
	obs = pmin(t, cens)
	list(ys = ifelse(ev, obs, NA), y_Ls = ifelse(ev, NA, obs), y_Rs = ifelse(ev, NA, Inf))
})

# The Boos (1992) / Kent (1982) reference from the spec's pieces at the null fit: efficient score
# U_j - A_jl A_ll^-1 U_l, its sandwich variance D B D' with D = (1, -A_jl A_ll^-1) and B = n / (n - k) S'S.
robust_reference = function(inf, delta = 0) {
	priv = inf$.__enclos_env__$private
	spec = priv$get_likelihood_test_spec()
	nf = spec$fit_null(delta)
	S = EDI:::edi_spec_score_contributions(spec, nf)
	U = as.numeric(spec$score(nf))
	A = as.matrix(priv$get_score_test_information_matrix(spec, nf))
	A = (A + t(A)) / 2
	j = spec$j
	l = setdiff(seq_along(U), j)
	D = numeric(length(U)); D[j] = 1
	if (length(l)) D[l] = -as.numeric(A[j, l, drop = FALSE] %*% solve(A[l, l, drop = FALSE]))
	n_eff = sum(rowSums(abs(S)) > 0); k = ncol(S)
	B = n_eff / (n_eff - k) * crossprod(S)
	u_eff = sum(D * U)
	v_rob_eff = as.numeric(t(D) %*% B %*% D)
	info_eff = if (length(l)) as.numeric(A[j, j] - A[j, l, drop = FALSE] %*% solve(A[l, l, drop = FALSE], A[l, j, drop = FALSE])) else A[j, j]
	lr = 2 * (spec$neg_loglik(nf) - spec$neg_loglik(spec$full_fit))
	list(S = S, U = U, score = u_eff^2 / v_rob_eff, ratio = info_eff / v_rob_eff, lr = lr)
}

pval_of = function(inf, test, variance) suppressWarnings(as.numeric(inf$compute_pval(procedure = edi_asymp(test = test, variance = variance))))

reference_cases = list(
	list(cl = "InferenceOrdinalPropOddsRegr", des = ordinal_design),
	list(cl = "InferenceOrdinalCloglogRegr", des = ordinal_design),
	list(cl = "InferencePropBetaRegr", des = proportion_design),
	list(cl = "InferenceSurvivalWeibullRegr", des = survival_design),
	list(cl = "InferenceSurvivalCoxPHRegr", des = survival_design)
)

test_that("robust score and LR equal the Boos / Kent reference from the per-unit scores", {
	for (cs in reference_cases) for (f in list(~ 1, ~ .)) {
		inf = get(cs$cl)$new(cs$des(), model_formula = f)
		ref = robust_reference(inf)
		lbl = paste(cs$cl, deparse(f))
		expect_lt(max(abs(colSums(ref$S) - ref$U)), 1e-8 * max(1, abs(ref$U)))
		expect_equal(pval_of(inf, "score", "robust"), stats::pchisq(ref$score, 1, lower.tail = FALSE), tolerance = 1e-8, label = paste(lbl, "score"))
		expect_equal(pval_of(inf, "lik_ratio", "robust"), stats::pchisq(ref$lr * ref$ratio, 1, lower.tail = FALSE), tolerance = 1e-8,
			label = paste(lbl, "LR"))
	}
})

test_that("beta regression's per-unit scores equal the fit's C++ sandwich_parts scores", {
	des = proportion_design()
	inf = InferencePropBetaRegr$new(des, model_formula = ~ .)
	spec = inf$.__enclos_env__$private$get_likelihood_test_spec()
	fit = EDI:::fast_beta_regression_with_var_cpp(spec$X, spec$y)
	sp = fit$sandwich_parts
	expect_true(isTRUE(sp$available))
	S = spec$score_contributions(list(b = fit$coefficients, phi = fit$phi))
	expect_equal(unname(S[, sp$param_idx, drop = FALSE]), unname(sp$scores), tolerance = 1e-8)
})

test_that("under a correctly specified model the robust and model-based statistics agree at large n", {
	inf = InferenceOrdinalPropOddsRegr$new(ordinal_design(n = 2000, seed = 11), model_formula = ~ .)
	ref = robust_reference(inf)
	expect_gt(ref$ratio, 0.85)
	expect_lt(ref$ratio, 1.15)
	pm = pval_of(inf, "score", "model"); pr = pval_of(inf, "score", "robust")
	expect_lt(abs(stats::qchisq(pm, 1, lower.tail = FALSE) - stats::qchisq(pr, 1, lower.tail = FALSE)),
		0.2 * max(1, stats::qchisq(pm, 1, lower.tail = FALSE)))
})

test_that("robust variance is refused for the gradient on the new classes, the Bartlett LR, and classes without it", {
	inf = InferenceOrdinalPropOddsRegr$new(ordinal_design())
	expect_error(inf$compute_pval(procedure = edi_asymp(test = "gradient", variance = "robust")), "planned for EDI v1.2.0",
		class = "edi_unsupported_procedure")
	expect_error(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett_approx", variance = "robust")),
		class = "edi_unsupported_procedure")
	des = make_design("incidence", 120, 5, function(X, w) stats::rbinom(nrow(X), 1L, stats::plogis(0.5 * X$x1)))
	expect_error(InferenceIncidLogRegr$new(des)$compute_pval(procedure = edi_asymp(test = "score", variance = "robust")),
		class = "edi_unsupported_procedure")
	# the 1.0.x robust gradient of hurdle Poisson / ZIP stays available
	dc = make_design("count", 150, 6, function(X, w) stats::rpois(nrow(X), exp(0.3 + 0.4 * X$x1)))
	expect_true(is.finite(pval_of(InferenceCountHurdlePoisson$new(dc), "gradient", "robust")))
})

test_that("variance = \"auto\" resolves per class and test from the registry", {
	resolved = function(inf, test) {
		r = inf$compute_pval(procedure = edi_asymp(test = test))
		priv = inf$.__enclos_env__$private
		v = EDI:::edi_unified_lik_variance_default(inf, EDI:::edi_unified_class_support(inf), test)
		list(value = as.numeric(r), variance = v)
	}
	props = EDI:::EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES
	inf = InferenceOrdinalPropOddsRegr$new(ordinal_design())
	for (test in c("score", "lik_ratio", "gradient")) {
		want = unname(props$InferenceOrdinalPropOddsRegr$likelihood_variance_default[test])
		r = resolved(inf, test)
		expect_identical(r$variance, want)
		expect_equal(r$value, pval_of(inf, test, want), tolerance = 1e-12)
	}
	# every registered default is one the class can run, and robust only on its robust tests
	for (cl in names(props)) {
		d = props[[cl]]$likelihood_variance_default
		expect_true(all(names(d)[d == "robust"] %in% props[[cl]]$robust_tests), label = cl)
		expect_true("robust" %in% EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]$likelihood_test_variances, label = cl)
	}
	expect_identical(props$InferenceCountHurdlePoisson$likelihood_variance_default[["gradient"]], "robust")
})

# v1.1.0-TODO-337: ZIP's gradient test was the one likelihood test of the class still model-based by default, and it
# rejected 85% of true nulls on overdispersed real counts.
test_that("the zero-inflated Poisson gradient test and interval are robust by default", {
	dc = make_design("count", 200, 7, function(X, w) {
		stats::rbinom(nrow(X), 1L, 0.8) * stats::rnbinom(nrow(X), size = 1, mu = exp(1 + 0.4 * X$x1))
	})
	inf = InferenceCountZeroInflatedPoisson$new(dc, model_formula = ~ 1)
	p_auto = as.numeric(inf$compute_pval(procedure = edi_asymp(test = "gradient")))
	p_robust = pval_of(inf, "gradient", "robust")
	p_model = pval_of(inf, "gradient", "model")
	expect_equal(p_auto, p_robust, tolerance = 1e-12)
	# overdispersed counts: the model-based test understates the variance
	expect_gt(p_robust, p_model)
	ci = function(v) as.numeric(inf$compute_ci(procedure = edi_asymp(test = "gradient", variance = v)))
	expect_equal(ci("auto"), ci("robust"), tolerance = 1e-8)
	expect_gt(diff(ci("robust")), diff(ci("model")))
})

test_that("an NA robust p-value falls back to the model-based one with the reason recorded", {
	inf = InferenceOrdinalPropOddsRegr$new(ordinal_design())
	priv = inf$.__enclos_env__$private
	# a spec whose per-unit scores are nil: the sandwich variance is 0, so the robust statistic is NA
	spec0 = priv$get_likelihood_test_spec()
	spec0$score_contributions = function(fit) matrix(0, length(spec0$y), length(spec0$score(fit)))
	unlockBinding("get_likelihood_test_spec", priv)
	priv$get_likelihood_test_spec = function() spec0
	r = suppressWarnings(inf$compute_pval(procedure = edi_asymp(test = "score", variance = "robust")))
	d = attr(r, "diagnostics")
	expect_identical(d$variance_used, "model")
	expect_match(d$variance_fallback_reason, "model-based p-value is reported")
	expect_equal(as.numeric(r), pval_of(inf, "score", "model"), tolerance = 1e-12)
	# the robust LR falls back the same way; an available robust p-value reports variance_used = "robust"
	rl = suppressWarnings(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio", variance = "robust")))
	expect_identical(attr(rl, "diagnostics")$variance_used, "model")
	inf2 = InferenceOrdinalPropOddsRegr$new(ordinal_design())
	expect_identical(attr(inf2$compute_pval(procedure = edi_asymp(test = "score", variance = "robust")), "diagnostics")$variance_used, "robust")
	expect_null(attr(inf2$compute_pval(procedure = edi_asymp(test = "score", variance = "model")), "diagnostics")$variance_used)
})
