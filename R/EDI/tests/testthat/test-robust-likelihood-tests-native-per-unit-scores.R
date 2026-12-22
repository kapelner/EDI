# v1.1.0-TODO-25 (hc_sandwich_standard_errors_all_classes.md)
# The robust (sandwich) score and likelihood-ratio tests of beta regression, zero/one-inflated beta, hurdle NegBin
# (count part) and ZINB take their per-unit scores at the null fit from native C++ exports at given parameters
# (get_beta_regression_score_contributions_cpp(), get_zero_one_inflated_beta_score_contributions_cpp(),
# get_hurdle_negbin_count_score_contributions_cpp(), zinb_score_contributions_cpp()):
#   * they equal the per-unit total-score route they replaced (the C++ total score on each unit alone) and sum to
#     the class's own score;
#   * at the MLE they equal the fit's C++ sandwich_parts scores, to 1e-8;
#   * the robust score and LR equal a Boos (1992) / Kent (1982) reference computed here from those scores;
#   * ZINB: robust score / LR run (edi_asymp(variance = "robust")), "auto" stays "model", and a fit on a zero-part
#     separation ridge has no per-unit scores, so the robust p-value falls back to the model-based one with a reason.

native_score_exports_available = function() {
	isTRUE(tryCatch({
		EDI:::get_beta_regression_score_contributions_cpp(matrix(1, 2, 1), c(0.3, 0.6), c(0, 0))
		EDI:::zinb_score_contributions_cpp(matrix(1, 2, 1), matrix(1, 2, 1), c(0, 2), c(0, 0, 0))
		TRUE
	}, error = function(e) FALSE))
}

make_design = function(response_type, n, seed, y_fun) {
	set.seed(seed)
	X = data.frame(x1 = stats::rnorm(n), x2 = stats::rnorm(n), x3 = stats::rbinom(n, 1L, 0.5))
	des = DesignFixedBernoulli$new(n = n, response_type = response_type)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(y_fun(X, des$get_w()))
	des
}
beta_design = function(n = 150, seed = 2) make_design("proportion", n, seed, function(X, w) {
	mu = stats::plogis(0.5 * X$x1)
	pmin(pmax(stats::rbeta(nrow(X), 8 * mu, 8 * (1 - mu)), 1e-4), 1 - 1e-4)
})
zoib_design = function(n = 200, seed = 4) make_design("proportion", n, seed, function(X, w) {
	mu = stats::plogis(0.4 * X$x1)
	y = stats::rbeta(nrow(X), 6 * mu, 6 * (1 - mu))
	u = stats::runif(nrow(X))
	y[u < 0.12] = 0
	y[u > 0.9] = 1
	y
})
count_design = function(n = 200, seed = 7) make_design("count", n, seed, function(X, w) {
	y = stats::rnbinom(nrow(X), size = 2, mu = exp(0.8 + 0.3 * X$x1))
	y[stats::runif(nrow(X)) < 0.25] = 0L
	y
})

# The Boos (1992) / Kent (1982) reference from the spec's pieces at the null fit, on the spec's robust parameter
# block (the hurdle count part) with its meat scale: efficient score U_j - A_jl A_ll^-1 U_l, sandwich variance
# D B D' with D = (1, -A_jl A_ll^-1) and B = scale * S'S; the robust LR is the LR times I_eff / (D B D').
robust_reference = function(inf, delta = 0) {
	priv = inf$.__enclos_env__$private
	spec = priv$get_likelihood_test_spec()
	nf = spec$fit_null(delta)
	S_all = EDI:::edi_spec_score_contributions(spec, nf)
	U_all = as.numeric(spec$score(nf))
	A_all = as.matrix(priv$get_score_test_information_matrix(spec, nf))
	idx = spec$robust_parameter_block %||% seq_along(U_all)
	S = S_all[, idx, drop = FALSE]; U = U_all[idx]; A = A_all[idx, idx, drop = FALSE]
	A = (A + t(A)) / 2
	j = match(spec$j, idx)
	l = setdiff(seq_along(U), j)
	D = numeric(length(U)); D[j] = 1
	if (length(l)) D[l] = -as.numeric(A[j, l, drop = FALSE] %*% solve(A[l, l, drop = FALSE]))
	scale = if (is.function(spec$robust_meat_scale)) spec$robust_meat_scale(nf) else {
		n_eff = sum(rowSums(abs(S)) > 0); n_eff / (n_eff - ncol(S))
	}
	v_rob = as.numeric(t(D) %*% (scale * crossprod(S)) %*% D)
	info_eff = if (length(l)) as.numeric(A[j, j] - A[j, l, drop = FALSE] %*% solve(A[l, l, drop = FALSE], A[l, j, drop = FALSE])) else A[j, j]
	lr = 2 * (spec$neg_loglik(nf) - spec$neg_loglik(spec$full_fit))
	list(spec = spec, null_fit = nf, S = S_all, U = U_all, score = sum(D * U)^2 / v_rob, ratio = info_eff / v_rob, lr = lr)
}

pval_of = function(inf, test, variance) suppressWarnings(as.numeric(inf$compute_pval(procedure = edi_asymp(test = test, variance = variance))))

# The per-unit route the exports replaced: the C++ total score of unit i alone, one unit at a time.
per_unit_total_score = function(n, score_rows) {
	t(vapply(seq_len(n), function(i) as.numeric(score_rows(i)), numeric(length(score_rows(1L)))))
}

cases = list(
	list(cl = "InferencePropBetaRegr", des = beta_design, old = function(spec, nf) {
		params = c(as.numeric(nf[["b"]]), log(as.numeric(nf[["phi"]])))
		per_unit_total_score(length(spec$y), function(i) EDI:::get_beta_regression_score_cpp(spec$X[i, , drop = FALSE], spec$y[i], params))
	}),
	list(cl = "InferencePropZeroOneInflatedBetaRegr", des = zoib_design, old = function(spec, nf) {
		params = as.numeric(nf$params)
		per_unit_total_score(length(spec$y), function(i)
			EDI:::get_zero_one_inflated_beta_score_cpp(spec$X[i, , drop = FALSE], spec$X_zero_one[i, , drop = FALSE], spec$y[i], params))
	}),
	list(cl = "InferenceCountHurdleNegBin", des = count_design, old = function(spec, nf) {
		params = as.numeric(nf$params %||% c(as.numeric(nf$b), log(as.numeric(nf$theta_hat))))
		S = per_unit_total_score(length(spec$y), function(i) EDI:::get_hurdle_negbin_count_score_cpp(spec$X[i, , drop = FALSE], spec$y[i], params))
		if (isTRUE(nf$dispersion_at_poisson_boundary)) S[, ncol(S)] = 0
		S
	}),
	list(cl = "InferenceCountZeroInflatedNegBin", des = count_design, old = function(spec, nf) {
		params = as.numeric(nf$params)
		S = per_unit_total_score(length(spec$y), function(i)
			EDI:::zinb_evaluate_cpp(spec$X[i, , drop = FALSE], spec$Xzi[i, , drop = FALSE], spec$y[i], params)$score)
		# the boundary pins of the spec's information (boundary_information()): zero those score columns too
		if (isTRUE(nf$dispersion_at_poisson_boundary)) S[, ncol(S)] = 0
		if (isTRUE(nf$zero_inflation_at_boundary)) S[, ncol(spec$X) + seq_len(ncol(spec$Xzi))] = 0
		S
	})
)
# the columns a spec's information leaves free at a fit (pinned boundary columns are zero in both S and the old route)
free_columns = function(S) which(colSums(abs(S)) > 0)

test_that("native per-unit scores equal the per-unit total-score route and the class score; robust tests match Boos / Kent", {
	skip_if_not(native_score_exports_available(), "the installed EDI.so predates the per-unit score exports")
	for (cs in cases) for (f in list(~ 1, ~ .)) {
		lbl = paste(cs$cl, deparse(f))
		inf = get(cs$cl)$new(cs$des(), model_formula = f)
		ref = robust_reference(inf)
		expect_false(is.null(ref$S), label = paste(lbl, "has per-unit scores"))
		old = cs$old(ref$spec, ref$null_fit)
		expect_equal(unname(ref$S), unname(old), tolerance = 1e-8, label = paste(lbl, "new vs per-unit total score"))
		fc = free_columns(ref$S)
		expect_lt(max(abs(colSums(ref$S)[fc] - ref$U[fc])), 1e-8 * max(1, abs(ref$U)), label = paste(lbl, "column sums"))
		expect_equal(pval_of(inf, "score", "robust"), stats::pchisq(ref$score, 1, lower.tail = FALSE), tolerance = 1e-8, label = paste(lbl, "robust score"))
		expect_equal(pval_of(inf, "lik_ratio", "robust"), stats::pchisq(ref$lr * ref$ratio, 1, lower.tail = FALSE), tolerance = 1e-8,
			label = paste(lbl, "robust LR"))
	}
})

test_that("native per-unit scores equal the fits' C++ sandwich_parts scores at the MLE", {
	skip_if_not(native_score_exports_available(), "the installed EDI.so predates the per-unit score exports")
	check = function(S, sp, lbl) {
		expect_true(isTRUE(sp$available), label = paste(lbl, "sandwich_parts available"))
		expect_equal(unname(S[, sp$param_idx, drop = FALSE]), unname(sp$scores[, seq_along(sp$param_idx), drop = FALSE]),
			tolerance = 1e-8, label = lbl)
	}
	spec = InferencePropBetaRegr$new(beta_design(), model_formula = ~ .)$.__enclos_env__$private$get_likelihood_test_spec()
	fit = EDI:::fast_beta_regression_with_var_cpp(spec$X, spec$y)
	check(spec$score_contributions(list(b = fit$coefficients, phi = fit$phi)), fit$sandwich_parts, "beta")

	# the class fits ZOIB on standardized columns (its sandwich_parts are in those coordinates), so fit the raw kernel here
	spec = InferencePropZeroOneInflatedBetaRegr$new(zoib_design(), model_formula = ~ .)$.__enclos_env__$private$get_likelihood_test_spec()
	fit = EDI:::fast_zero_one_inflated_beta_cpp(spec$X, spec$X_zero_one, spec$y)
	check(spec$score_contributions(fit), fit$sandwich_parts, "ZOIB")

	inf = InferenceCountHurdleNegBin$new(count_design(), model_formula = ~ .)
	priv = inf$.__enclos_env__$private
	spec = priv$get_likelihood_test_spec()
	ff = spec$full_fit
	sp = priv$cached_mod$mod$sandwich_parts
	expect_true(isTRUE(sp$available))
	S = spec$score_contributions(ff)
	# the count block of the joint (count, hurdle) sandwich: param_idx 1..p+1 (log theta dropped at the boundary)
	count_cols = which(sp$param_idx <= ncol(S))
	expect_equal(unname(S[, sp$param_idx[count_cols], drop = FALSE]), unname(sp$scores[, count_cols, drop = FALSE]), tolerance = 1e-8,
		label = "hurdle NegBin count part")

	# the class's cached fit carries no sandwich_parts; the raw kernel's fit on the spec's data does
	spec = InferenceCountZeroInflatedNegBin$new(count_design(), model_formula = ~ 1)$.__enclos_env__$private$get_likelihood_test_spec()
	fit = EDI:::fast_zinb_cpp(spec$X, spec$Xzi, spec$y)
	expect_false(isTRUE(fit$zero_part_separation_ridge))
	check(spec$score_contributions(fit), fit$sandwich_parts, "ZINB")
})

test_that("ZINB: robust score / LR are offered, \"auto\" stays model-based, the gradient refuses robust", {
	skip_if_not(native_score_exports_available(), "the installed EDI.so predates the per-unit score exports")
	props = EDI:::EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES$InferenceCountZeroInflatedNegBin
	expect_setequal(props$robust_tests, c("score", "lik_ratio"))
	expect_identical(unname(props$likelihood_variance_default), rep("model", 3L))
	expect_true("robust" %in% EDI:::EDI_UNIFIED_CLASS_SUPPORT$InferenceCountZeroInflatedNegBin$likelihood_test_variances)
	inf = InferenceCountZeroInflatedNegBin$new(count_design(), model_formula = ~ 1)
	for (test in c("score", "lik_ratio")) {
		r = inf$compute_pval(procedure = edi_asymp(test = test, variance = "robust"))
		expect_true(is.finite(as.numeric(r)), label = test)
		expect_identical(attr(r, "diagnostics")$variance_used, "robust")
		expect_equal(as.numeric(inf$compute_pval(procedure = edi_asymp(test = test))), pval_of(inf, test, "model"), tolerance = 1e-12)
	}
	expect_error(inf$compute_pval(procedure = edi_asymp(test = "gradient", variance = "robust")), "planned for EDI v1.2.0",
		class = "edi_unsupported_procedure")
})

test_that("ZINB: no per-unit scores on a separation ridge or with non-finite parameters, so robust falls back to model", {
	skip_if_not(native_score_exports_available(), "the installed EDI.so predates the per-unit score exports")
	inf = InferenceCountZeroInflatedNegBin$new(count_design(), model_formula = ~ 1)
	priv = inf$.__enclos_env__$private
	spec = priv$get_likelihood_test_spec()
	nf = spec$fit_null(0)
	expect_null(spec$score_contributions(modifyList(nf, list(zero_part_separation_ridge = TRUE))))
	bad = nf; bad$params[1] = NaN
	expect_null(spec$score_contributions(bad))
	# a spec without per-unit scores at the null fit: the robust p-value is NA, the model-based one is reported
	spec0 = spec
	spec0$score_contributions = function(fit) NULL
	unlockBinding("get_likelihood_test_spec", priv)
	priv$get_likelihood_test_spec = function() spec0
	r = suppressWarnings(inf$compute_pval(procedure = edi_asymp(test = "score", variance = "robust")))
	expect_identical(attr(r, "diagnostics")$variance_used, "model")
	expect_true(nzchar(attr(r, "diagnostics")$variance_fallback_reason))
	expect_equal(as.numeric(r), pval_of(inf, "score", "model"), tolerance = 1e-12)
})
