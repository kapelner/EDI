# v1.1.0-TODO-294 TODO-18 (hc_sandwich_standard_errors_all_classes.md): per-unit scores and bread of the eight
# ordinal models (proportional odds, partial proportional odds, adjacent category, continuation ratio, cloglog,
# cauchit, ordered probit, stereotype) from the get_*_sandwich_parts_cpp() exports, and the analytic G-computation
# delta gradient (gcomp_ordinal_proportional_odds_post_fit_cpp()$grad_md).
#
# Golden checks, each at a parameter value away from the MLE (so the total score is not ~0):
#   * every per-unit `scores` row equals numDeriv::jacobian() of that unit's log-likelihood, coded here in R;
#   * colSums(scores) equals the kernel's existing total score export (get_*_score_cpp());
#   * `information` equals minus the kernel's Hessian export (or, where none exists, minus numDeriv::hessian()),
#     and `bread` is its inverse;
#   * where a reference fit exists, scores equal sandwich::estfun() on MASS::polr (logit, probit, cauchit, cloglog)
#     and ordinal::clm (nominal effects), with the parameterization mapped (polr: coefficients before thresholds;
#     EDI's cloglog kernel writes alpha_k + x'beta, so its beta is minus polr's).

# Under load_all(compile = FALSE) before the owner's rebuild, the R wrappers exist but the loaded EDI.so lacks
# the new symbols; skip then (a function swapped in by sourceCpp does not call an `_EDI_` symbol and runs).
ordinal_sandwich_native_ready = function(name) {
	ns = asNamespace("EDI")
	if (!exists(name, envir = ns, inherits = FALSE)) return(FALSE)
	f = get(name, envir = ns, inherits = FALSE)
	calls_edi_symbol = any(grepl(paste0("_EDI_", name), deparse(body(f)), fixed = TRUE))
	!calls_edi_symbol || exists(paste0("_EDI_", name), envir = ns, inherits = FALSE)
}
skip_unless_sandwich_parts = function(name) {
	skip_if_not(ordinal_sandwich_native_ready(name), paste(name, "is not in the loaded EDI build yet"))
}

edi_fn = function(name) get(name, envir = asNamespace("EDI"))

set.seed(20261216)
n_sp = 120L
w_sp = rbinom(n_sp, 1, 0.5)
x1_sp = rnorm(n_sp)
x2_sp = rnorm(n_sp)
X_sp = cbind(treatment = w_sp, x1 = x1_sp, x2 = x2_sp)
lat_sp = 0.8 * w_sp + 0.5 * x1_sp - 0.3 * x2_sp + rlogis(n_sp)
y_sp = as.numeric(cut(lat_sp, c(-Inf, -0.7, 0.4, 1.5, Inf), labels = FALSE))   # 4 categories, coded 1..4
K_sp = 4L

ordinal_sandwich_design = function() {
	d = DesignFixediBCRD$new(n = n_sp, response_type = "ordinal")
	d$add_all_subjects_to_experiment(data.frame(x1 = x1_sp, x2 = x2_sp))
	d$overwrite_all_subject_assignments(w_sp)
	d$add_all_subject_responses(factor(y_sp, levels = 1:4, ordered = TRUE))
	d
}

cdf_of = function(link) switch(link, logit = plogis, probit = pnorm, cauchit = pcauchy,
	cloglog = function(z) 1 - exp(-exp(z)))

# Unit log-likelihoods of the cumulative-link kernels: P(Y <= k) = F(alpha_k + s x'beta), s = -1 (logit, probit,
# cauchit) or +1 (cloglog).
cumlink_unit_ll = function(theta, X, y, link, s) {
	Fz = cdf_of(link)
	a = c(-Inf, theta[1:(K_sp - 1L)], Inf)
	eta = as.numeric(X %*% theta[-(1:(K_sp - 1L))])
	log(Fz(a[y + 1L] + s * eta) - Fz(a[y] + s * eta))
}

check_scores_against_numderiv = function(parts, unit_ll, theta, tol = 1e-8) {
	J = numDeriv::jacobian(unit_ll, theta, method.args = list(eps = 1e-4, d = 1e-4, r = 6))
	expect_equal(dim(parts$scores), c(n_sp, length(theta)))
	expect_equal(parts$scores, J, tolerance = tol)
}

check_bread = function(parts, tol = 1e-10) {
	expect_equal(parts$bread %*% parts$information, diag(nrow(parts$information)), tolerance = tol)
	expect_equal(parts$bread, t(parts$bread), tolerance = 1e-12)
}

cumlink_cases = list(
	list(link = "logit", s = -1, parts = "get_ordinal_regression_sandwich_parts_cpp",
		fit = "fast_ordinal_regression_with_var_cpp", score = "get_ordinal_regression_score_cpp",
		hess = "get_ordinal_regression_hessian_cpp", polr = "logistic"),
	list(link = "probit", s = -1, parts = "get_ordinal_probit_regression_sandwich_parts_cpp",
		fit = "fast_ordinal_probit_regression_with_var_cpp", score = "get_ordinal_probit_regression_score_cpp",
		hess = "get_ordinal_probit_regression_hessian_cpp", polr = "probit"),
	list(link = "cauchit", s = -1, parts = "get_ordinal_cauchit_regression_sandwich_parts_cpp",
		fit = "fast_ordinal_cauchit_regression_with_var_cpp", score = "get_ordinal_cauchit_regression_score_cpp",
		hess = "get_ordinal_cauchit_regression_hessian_cpp", polr = "cauchit"),
	list(link = "cloglog", s = 1, parts = "get_ordinal_cloglog_regression_sandwich_parts_cpp",
		fit = "fast_ordinal_cloglog_regression_with_var_cpp", score = "get_ordinal_cloglog_regression_score_cpp",
		hess = "get_ordinal_cloglog_regression_hessian_cpp", polr = "cloglog")
)

for (cc in cumlink_cases) {
	test_that(paste0("cumulative ", cc$link, ": per-unit scores match numDeriv, sum to the total score, bread inverts the information"), {
		skip_if_not_installed("numDeriv")
		skip_unless_sandwich_parts(cc$parts)
		fit = edi_fn(cc$fit)(X_sp, y_sp)
		theta = as.numeric(fit$params) + c(0.05, 0.1, 0.15, -0.1, 0.2, 0.05)   # thresholds stay increasing
		parts = edi_fn(cc$parts)(X_sp, y_sp, theta)
		check_scores_against_numderiv(parts, function(th) cumlink_unit_ll(th, X_sp, y_sp, cc$link, cc$s), theta)
		expect_equal(colSums(parts$scores), as.numeric(edi_fn(cc$score)(X_sp, y_sp, theta)), tolerance = 1e-10)
		expect_gt(max(abs(colSums(parts$scores))), 1)   # away from the MLE, so the sum check has teeth
		expect_equal(parts$information, -edi_fn(cc$hess)(X_sp, y_sp, theta), tolerance = 1e-12)
		check_bread(parts)
		expect_identical(c(parts$n_alpha, parts$n_beta, parts$n_gamma), c(3L, 3L, 0L))
		expect_equal(parts$params, theta)
		# At the fit, the bread is the fit's model-based vcov.
		parts_hat = edi_fn(cc$parts)(X_sp, y_sp, as.numeric(fit$params))
		expect_equal(parts_hat$bread, unname(as.matrix(fit$vcov)), tolerance = 1e-8)
		# Weights multiply each unit's row.
		wts = runif(n_sp, 0.2, 2)
		parts_w = edi_fn(cc$parts)(X_sp, y_sp, theta, weights = wts)
		expect_equal(parts_w$scores, parts$scores * wts, tolerance = 1e-12)
	})

	test_that(paste0("cumulative ", cc$link, ": scores equal sandwich::estfun() on MASS::polr at polr's estimate"), {
		skip_if_not_installed("MASS")
		skip_if_not_installed("sandwich")
		skip_unless_sandwich_parts(cc$parts)
		dat = data.frame(y = factor(y_sp, ordered = TRUE), X_sp)
		pf = suppressWarnings(MASS::polr(y ~ treatment + x1 + x2, data = dat, method = cc$polr, Hess = TRUE))
		beta_polr = coef(pf)
		# polr: F(zeta_k - x'beta). EDI: F(alpha_k - x'beta), except cloglog F(alpha_k + x'beta).
		theta = c(unname(pf$zeta), if (cc$s < 0) unname(beta_polr) else -unname(beta_polr))
		parts = edi_fn(cc$parts)(X_sp, y_sp, theta)
		ef = sandwich::estfun(pf)   # columns: beta, then zeta
		ef_edi = cbind(ef[, 4:6], ef[, 1:3] * (if (cc$s < 0) 1 else -1))
		expect_equal(parts$scores, unname(ef_edi), tolerance = 1e-8)
		# HC0 sandwich: polr's vcov comes from optim's finite-difference Hessian, so agreement is only to that
		# Hessian's accuracy (1e-3 relative on one cauchit entry); the exact checks are the scores above and the
		# bread against the kernel's analytic Hessian.
		V_edi = parts$bread %*% crossprod(parts$scores) %*% parts$bread
		V_ref = sandwich::sandwich(pf)
		perm = c(4:6, 1:3)
		sgn = c(1, 1, 1, rep(if (cc$s < 0) 1 else -1, 3))
		expect_equal(V_edi, unname(V_ref[perm, perm]) * outer(sgn, sgn), tolerance = 1e-2)
	})
}

test_that("adjacent-category logit: per-unit scores match numDeriv, sum to the total score, bread inverts the information", {
	skip_if_not_installed("numDeriv")
	skip_unless_sandwich_parts("get_adjacent_category_logit_sandwich_parts_cpp")
	fit = fast_adjacent_category_logit_with_var_cpp(X_sp, y_sp)
	theta = as.numeric(fit$params) + c(0.1, -0.1, 0.2, 0.1, -0.15, 0.05)
	unit_ll = function(th) {
		a = th[1:3]; eta = as.numeric(X_sp %*% th[4:6])
		# log p_k = sum_{j = k}^{3} (alpha_j - eta) - normalizer, k = 1..4 (empty sum for k = 4)
		lu = sapply(1:4, function(k) if (k == 4) 0 * eta else sum(a[k:3]) - (4 - k) * eta)
		lu[cbind(seq_len(n_sp), y_sp)] - log(rowSums(exp(lu)))
	}
	parts = get_adjacent_category_logit_sandwich_parts_cpp(X_sp, y_sp, theta)
	check_scores_against_numderiv(parts, unit_ll, theta)
	expect_equal(colSums(parts$scores), as.numeric(get_adjacent_category_logit_score_cpp(X_sp, y_sp, theta)), tolerance = 1e-10)
	expect_gt(max(abs(colSums(parts$scores))), 1)
	expect_equal(parts$information, -get_adjacent_category_logit_hessian_cpp(X_sp, y_sp, theta), tolerance = 1e-12)
	check_bread(parts)
	wts = runif(n_sp, 0.2, 2)
	parts_w = get_adjacent_category_logit_sandwich_parts_cpp(X_sp, y_sp, theta, weights = wts)
	expect_equal(parts_w$scores, parts$scores * wts, tolerance = 1e-12)
	expect_equal(colSums(parts_w$scores), as.numeric(get_adjacent_category_logit_score_cpp(X_sp, y_sp, theta, weights = wts)), tolerance = 1e-10)
	expect_equal(parts_w$information, -get_adjacent_category_logit_hessian_cpp(X_sp, y_sp, theta, weights = wts), tolerance = 1e-12)
})

test_that("continuation-ratio logit: per-subject scores match numDeriv, sum to the total score, bread inverts the information", {
	skip_if_not_installed("numDeriv")
	skip_unless_sandwich_parts("get_continuation_ratio_regression_sandwich_parts_cpp")
	fit = fast_continuation_ratio_regression_with_var_cpp(X_sp, y_sp)
	theta = as.numeric(fit$params) + c(0.1, -0.1, 0.2, 0.1, -0.15, 0.05)
	unit_ll = function(th) {
		eta = as.numeric(X_sp %*% th[4:6])
		vapply(seq_len(n_sp), function(i) {
			rows = seq_len(min(y_sp[i], K_sp - 1L))   # thresholds the subject reaches
			z = as.numeric(y_sp[i] > rows)            # continued past threshold j
			sum(dbinom(z, 1, plogis(th[rows] + eta[i]), log = TRUE))
		}, numeric(1))
	}
	parts = get_continuation_ratio_regression_sandwich_parts_cpp(X_sp, y_sp, theta)
	check_scores_against_numderiv(parts, unit_ll, theta)
	expect_equal(colSums(parts$scores), as.numeric(get_continuation_ratio_regression_score_cpp(X_sp, y_sp, theta)), tolerance = 1e-10)
	expect_gt(max(abs(colSums(parts$scores))), 1)
	expect_equal(parts$information, -get_continuation_ratio_regression_hessian_cpp(X_sp, y_sp, theta), tolerance = 1e-12)
	check_bread(parts)
	wts = runif(n_sp, 0.2, 2)
	parts_w = get_continuation_ratio_regression_sandwich_parts_cpp(X_sp, y_sp, theta, weights = wts)
	expect_equal(parts_w$scores, parts$scores * wts, tolerance = 1e-12)
})

test_that("stereotype logit: per-unit scores in (alpha, beta, gamma) match numDeriv, sum to the total score, bread inverts the information", {
	skip_if_not_installed("numDeriv")
	skip_unless_sandwich_parts("get_stereotype_logit_sandwich_parts_cpp")
	fit = fast_stereotype_logit_cpp(X_sp, y_sp)
	theta = as.numeric(fit$params) + c(0.1, -0.1, 0.2, 0.1, -0.15, 0.05, 0.2, -0.3)
	expect_length(theta, 3L + 3L + 2L)
	unit_ll = function(th) {
		a = c(0, th[1:3]); g = th[7:8]; v = exp(g)
		phi = c(0, cumsum(v) / (1 + sum(v)), 1)   # phi_1 = 0, interior from gamma, phi_K = 1
		eta = as.numeric(X_sp %*% th[4:6])
		lg = outer(eta, phi) + matrix(a, n_sp, 4L, byrow = TRUE)
		lg[cbind(seq_len(n_sp), y_sp)] - log(rowSums(exp(lg)))
	}
	parts = get_stereotype_logit_sandwich_parts_cpp(X_sp, y_sp, theta)
	check_scores_against_numderiv(parts, unit_ll, theta)
	expect_equal(colSums(parts$scores), as.numeric(get_stereotype_logit_score_cpp(X_sp, y_sp, theta)), tolerance = 1e-10)
	expect_gt(max(abs(colSums(parts$scores))), 1)
	expect_equal(parts$information, -get_stereotype_logit_hessian_cpp(X_sp, y_sp, theta), tolerance = 1e-12)
	check_bread(parts)
	expect_identical(c(parts$n_alpha, parts$n_beta, parts$n_gamma), c(3L, 3L, 2L))
	wts = runif(n_sp, 0.2, 2)
	parts_w = get_stereotype_logit_sandwich_parts_cpp(X_sp, y_sp, theta, weights = wts)
	expect_equal(parts_w$scores, parts$scores * wts, tolerance = 1e-12)
	expect_equal(colSums(parts_w$scores), as.numeric(get_stereotype_logit_score_cpp(X_sp, y_sp, theta, weights = wts)), tolerance = 1e-10)
})

test_that("partial proportional odds: per-unit scores match numDeriv, information matches the R observed information, bread inverts it", {
	skip_if_not_installed("numDeriv")
	skip_unless_sandwich_parts("get_partial_proportional_odds_sandwich_parts_cpp")
	Xp = X_sp[, c("treatment", "x1"), drop = FALSE]
	Xn = X_sp[, "x2", drop = FALSE]
	theta = c(-0.6, 0.5, 1.6, 0.7, 0.4, -0.3, -0.2, -0.35)   # alpha (3), beta (2), gamma_1..gamma_3 (1 each); no crossing
	unit_ll = function(th) {
		eta = as.numeric(Xp %*% th[4:5])
		Z = matrix(th[1:3], n_sp, 3L, byrow = TRUE) - eta + Xn %*% matrix(th[6:8], 1L, 3L)
		Fx = cbind(0, plogis(Z), 1)
		log(Fx[cbind(seq_len(n_sp), y_sp + 1L)] - Fx[cbind(seq_len(n_sp), y_sp)])
	}
	parts = get_partial_proportional_odds_sandwich_parts_cpp(Xp, Xn, y_sp, theta)
	check_scores_against_numderiv(parts, unit_ll, theta)
	expect_equal(parts$neg_loglik, -sum(unit_ll(theta)), tolerance = 1e-12)
	expect_equal(parts$information, -numDeriv::hessian(function(th) sum(unit_ll(th)), theta), tolerance = 1e-6)
	expect_equal(parts$information,
		unname(EDI:::ordinal_partial_po_information(Xp, Xn, y_sp, theta, "observed")), tolerance = 1e-10)
	check_bread(parts)
	expect_identical(c(parts$n_alpha, parts$n_beta, parts$n_gamma), c(3L, 2L, 3L))
	# No nonparallel columns: the proportional-odds model.
	parts_po = get_partial_proportional_odds_sandwich_parts_cpp(X_sp, X_sp[, 0, drop = FALSE], y_sp, theta[1:6])
	skip_unless_sandwich_parts("get_ordinal_regression_sandwich_parts_cpp")
	parts_ref = get_ordinal_regression_sandwich_parts_cpp(X_sp, y_sp, theta[1:6])
	expect_equal(parts_po$scores, parts_ref$scores, tolerance = 1e-12)
	expect_equal(parts_po$information, parts_ref$information, tolerance = 1e-12)
	# Other links follow F; probit against numDeriv.
	unit_ll_probit = function(th) {
		eta = as.numeric(Xp %*% th[4:5])
		Z = matrix(th[1:3], n_sp, 3L, byrow = TRUE) - eta + Xn %*% matrix(th[6:8], 1L, 3L)
		Fx = cbind(0, pnorm(Z), 1)
		log(Fx[cbind(seq_len(n_sp), y_sp + 1L)] - Fx[cbind(seq_len(n_sp), y_sp)])
	}
	parts_pr = get_partial_proportional_odds_sandwich_parts_cpp(Xp, Xn, y_sp, theta, link = "probit")
	check_scores_against_numderiv(parts_pr, unit_ll_probit, theta)
	expect_equal(parts_pr$information, -numDeriv::hessian(function(th) sum(unit_ll_probit(th)), theta), tolerance = 1e-6)
})

test_that("partial proportional odds: at the ordinal::clm nominal-effects fit, the log-likelihood matches, the scores sum to 0 and the bread equals vcov()", {
	skip_if_not_installed("ordinal")
	skip_unless_sandwich_parts("get_partial_proportional_odds_sandwich_parts_cpp")
	dat = data.frame(y = factor(y_sp, ordered = TRUE), X_sp)
	cf = ordinal::clm(y ~ treatment + x1, nominal = ~ x2, data = dat)
	co = coef(cf)
	# clm: logit P(Y <= k) = theta_k(x2) - x'beta with theta_k(x2) = alpha_k + x2 * gamma_k... in clm's sign; map by name.
	alpha = unname(co[c("1|2.(Intercept)", "2|3.(Intercept)", "3|4.(Intercept)")])
	gam = unname(co[c("1|2.x2", "2|3.x2", "3|4.x2")])
	beta = unname(co[c("treatment", "x1")])
	theta = c(alpha, beta, gam)
	Xp = X_sp[, c("treatment", "x1"), drop = FALSE]
	Xn = X_sp[, "x2", drop = FALSE]
	parts = get_partial_proportional_odds_sandwich_parts_cpp(Xp, Xn, y_sp, theta)
	expect_equal(-parts$neg_loglik, as.numeric(logLik(cf)), tolerance = 1e-10)   # parameter mapping is right
	ord = c("1|2.(Intercept)", "2|3.(Intercept)", "3|4.(Intercept)", "treatment", "x1", "1|2.x2", "2|3.x2", "3|4.x2")
	expect_equal(parts$bread, unname(vcov(cf)[ord, ord]), tolerance = 1e-6)
	# sandwich::estfun() has no clm method for nominal effects ("scale regression not implemented"); at clm's MLE
	# the per-unit scores sum to ~0 (clm converges to a gradient of ~1e-8 or below).
	expect_lt(max(abs(colSums(parts$scores))), 1e-5)
})

test_that("ordinal G-computation: the C++ delta gradient matches numDeriv of md and the old central difference", {
	skip_if_not_installed("numDeriv")
	fit = fast_ordinal_regression_with_var_cpp(X_sp, y_sp)
	theta = as.numeric(fit$params)
	res = gcomp_ordinal_proportional_odds_post_fit_cpp(X_sp, theta[4:6], theta[1:3], 1L)
	skip_if(is.null(res$grad_md), "grad_md is not in the loaded EDI build yet")
	md_of = function(th) gcomp_ordinal_proportional_odds_post_fit_cpp(X_sp, th[4:6], th[1:3], 1L)$md
	expect_equal(as.numeric(res$grad_md), numDeriv::grad(md_of, theta), tolerance = 1e-8)
	# The finite difference the class used before (step 1e-6 (1 + |theta_j|)).
	fd = vapply(seq_along(theta), function(j) {
		h = max(1e-6, 1e-6 * (1 + abs(theta[j])))
		(md_of(replace(theta, j, theta[j] + h)) - md_of(replace(theta, j, theta[j] - h))) / (2 * h)
	}, numeric(1))
	expect_equal(as.numeric(res$grad_md), fd, tolerance = 1e-7)
	# A treatment column away from the first position.
	res3 = gcomp_ordinal_proportional_odds_post_fit_cpp(X_sp[, c(2, 3, 1)], theta[c(5, 6, 4)], theta[1:3], 3L)
	md3 = function(th) gcomp_ordinal_proportional_odds_post_fit_cpp(X_sp[, c(2, 3, 1)], th[4:6], th[1:3], 3L)$md
	expect_equal(as.numeric(res3$grad_md), numDeriv::grad(md3, theta[c(1:3, 5, 6, 4)]), tolerance = 1e-8)
})

test_that("ordinal G-computation class: the delta-method SE from the C++ gradient equals the old finite-difference SE", {
	skip_if_not_installed("numDeriv")
	res0 = gcomp_ordinal_proportional_odds_post_fit_cpp(X_sp, c(0.1, 0.2, 0.3), c(-1, 0, 1), 1L)
	skip_if(is.null(res0$grad_md), "grad_md is not in the loaded EDI build yet")
	d = ordinal_sandwich_design()
	inf = InferenceOrdinalGCompMeanDiff$new(d, verbose = FALSE)
	se_new = inf$.__enclos_env__$private$get_standard_error()
	p = inf$.__enclos_env__$private
	Xf = p$build_design_matrix()
	X_fit = p$reduce_design_matrix_preserving_treatment(Xf)$X[, -1, drop = FALSE]
	fit = EDI:::ordinal_fit_scaled(fast_ordinal_regression_with_var_cpp, X = X_fit, y = y_sp)
	theta = c(as.numeric(fit$alpha), as.numeric(fit$b))
	md_of = function(th) gcomp_ordinal_proportional_odds_post_fit_cpp(X_fit, th[-(1:3)], th[1:3], 1L)$md
	fd = vapply(seq_along(theta), function(j) {
		h = max(1e-6, 1e-6 * (1 + abs(theta[j])))
		(md_of(replace(theta, j, theta[j] + h)) - md_of(replace(theta, j, theta[j] - h))) / (2 * h)
	}, numeric(1))
	se_fd = sqrt(as.numeric(crossprod(fd, as.matrix(fit$vcov) %*% fd)))
	expect_true(is.finite(se_new) && se_new > 0)
	expect_equal(se_new, se_fd, tolerance = 1e-7)
})

test_that("the ordinal classes' likelihood specs expose sandwich_parts at the full fit", {
	skip_unless_sandwich_parts("get_ordinal_regression_sandwich_parts_cpp")
	skip_unless_sandwich_parts("get_stereotype_logit_sandwich_parts_cpp")
	d = ordinal_sandwich_design()
	classes = list(
		InferenceOrdinalPropOddsRegr = "get_ordinal_regression_score_cpp",
		InferenceOrdinalOrderedProbitRegr = "get_ordinal_probit_regression_score_cpp",
		InferenceOrdinalCauchitRegr = "get_ordinal_cauchit_regression_score_cpp",
		InferenceOrdinalCloglogRegr = "get_ordinal_cloglog_regression_score_cpp",
		InferenceOrdinalAdjCatLogitRegr = "get_adjacent_category_logit_score_cpp",
		InferenceOrdinalContRatioRegr = "get_continuation_ratio_regression_score_cpp",
		InferenceOrdinalStereotypeLogitRegr = "get_stereotype_logit_score_cpp"
	)
	for (cl in names(classes)) {
		gen = get0(cl, envir = asNamespace("EDI"))
		if (is.null(gen)) next
		inf = gen$new(d, verbose = FALSE)
		spec = inf$.__enclos_env__$private$get_likelihood_test_spec()
		expect_false(is.null(spec), info = cl)
		expect_true(is.function(spec$sandwich_parts), info = cl)
		parts = spec$sandwich_parts(spec$full_fit)
		k = length(spec$full_fit$params)
		expect_equal(dim(parts$scores), c(n_sp, k), info = cl)
		expect_equal(colSums(parts$scores), as.numeric(edi_fn(classes[[cl]])(spec$X, spec$y, as.numeric(spec$full_fit$params))),
			tolerance = 1e-10, info = cl)
		expect_equal(parts$bread %*% parts$information, diag(k), tolerance = 1e-8, info = cl)
	}
})
