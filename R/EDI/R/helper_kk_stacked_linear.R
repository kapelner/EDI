# HC2 standard error of coefficient `j_treat` of a weighted least-squares refit of one
# bootstrap draw, with the weights as row multiplicities (v1.0.7-TODO-184): meat
# sum_i w_i x_i x_i' e_i^2 / (1 - h_i), h_i = w_i x_i' (X'WX)^-1 x_i the weighted leverage.
# The HC2 sandwich of the sqrt(w)-scaled rows has w_i^2 instead; E[w_i^2] = 2 for Dirichlet
# weights, so its variance is about twice the observed fit's. `row_weights` has mean one
# over all rows of the draw.
kk_stacked_bootstrap_hc2_se = function(X, y, coefficients, row_weights, j_treat) {
	Xw = X * sqrt(row_weights)
	v = tryCatch(
		hc_meat_cpp(NULL, as.numeric(y - X %*% coefficients), Xw, solve(crossprod(Xw)), "HC2", warn = FALSE)$vcov[j_treat, j_treat],
		error = function(e) NA_real_
	)
	if (is.finite(v) && v > 0) sqrt(v) else NA_real_
}

kk_stacked_weighted_estimate = function(self, private, subject_or_block_weights, estimate_only, fit_weighted) {
	row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
	if (weights_are_effectively_constant(row_weights)) {
		self$compute_estimate(estimate_only = estimate_only)
		beta_hat_T = as.numeric(private$cached_values$beta_hat_T)[1L]
		if (is.finite(beta_hat_T)) {
			return(private$cached_values$beta_hat_T)
		}
	}
	result = fit_weighted(row_weights, estimate_only = estimate_only)
	if (is.list(result)) {
		private$cached_values$beta_hat_T = result$beta
		private$cached_values$s_beta_hat_T = result$se
	} else {
		private$cached_values$beta_hat_T = result
		private$cached_values$s_beta_hat_T = NA_real_
	}
	private$cached_values$beta_hat_T
}

kk_stacked_linear_estimate = function(private, estimate_only) {
	private$fit_combined(estimate_only = estimate_only)
	private$cached_values$beta_hat_T
}

kk_stacked_linear_model_data = function(private, cache_key) {
	KKstats = private$cached_values$KKstats
	if (is.null(KKstats)){
		private$compute_basic_match_data()
		KKstats = private$cached_values$KKstats
	}
	m   = KKstats$m
	nRT = KKstats$nRT
	nRC = KKstats$nRC
	nR  = nRT + nRC
	if (m > 0 && nRT > 0 && nRC > 0){
		if (ncol(as.matrix(private$get_X())) > 0){
			Xd_full = as.matrix(KKstats$X_matched_diffs_full)
			p = ncol(Xd_full)
		} else {
			Xd_full = matrix(nrow = m, ncol = 0L)
			p = 0L
		}
		X_comb = rbind(
			if (p > 0L) cbind(0, 1, Xd_full) else cbind(numeric(m), rep(1.0, m)),
			if (p > 0L) cbind(rep(1, nR), KKstats$w_reservoir, as.matrix(KKstats$X_reservoir)) else cbind(rep(1, nR), KKstats$w_reservoir)
		)
		y_comb = c(KKstats$y_matched_diffs, KKstats$y_reservoir)
		j_treat = 2L
	} else if (m > 0){
		Xd = if (ncol(as.matrix(private$get_X())) > 0) as.matrix(KKstats$X_matched_diffs) else matrix(nrow = m, ncol = 0L)
		X_comb = if (ncol(Xd) > 0L) cbind(1, Xd) else matrix(1, nrow = m, ncol = 1L)
		y_comb = KKstats$y_matched_diffs
		j_treat = 1L
	} else if (nRT > 0 && nRC > 0){
		X_r = if (ncol(as.matrix(private$get_X())) > 0) as.matrix(KKstats$X_reservoir) else matrix(nrow = nR, ncol = 0L)
		X_comb = if (ncol(X_r) > 0L) cbind(rep(1, nR), KKstats$w_reservoir, X_r) else cbind(rep(1, nR), KKstats$w_reservoir)
		y_comb = KKstats$y_reservoir
		j_treat = 2L
	} else {
		private$cache_nonestimable_estimate("no_usable_matched_or_reservoir_data")
		return(NULL)
	}
	reduced = private$reduce_design_matrix_once(
		X_comb,
		j_treat,
		cache_key = cache_key
	)
	list(X = reduced$X, y = y_comb, j_treat = reduced$j_treat)
}

# ---- v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-3): the continuous classes' score ----
# randomization statistic. Each class's private rand_score_residuals() hook (read by the shared
# InferenceRand$compute_score_rand_pval()) returns the per-unit scores r_i of its treatment coefficient at the null fit,
# so T(w) = sum_i w_i r_i. The numerics are C++ (ols_null_unit_scores_cpp(), robust_null_unit_scores_cpp(),
# quantile_null_rank_scores_cpp(), kk_stacked_null_design_cpp(), kk_stacked_row_scores_to_units_cpp()); these helpers
# only pick the null design, call the cores and cache. Any failure, including an export the loaded EDI.so does not
# have yet, returns NULL, which the shared method reports as the null fit unavailable (NA with a warning); there is no
# R fallback (DECISION-v1.1.0-TODO-300b). The quantile classes' null fit is quantreg's (as their own fit).

# The scores, cached on the object (they depend on y, X and the design structure only, never on w).
# v1.1.0-TODO-300 (plan TODO-13): at delta != 0 the scores are those of the null fit on the imputed control outcomes
# y - delta w (the sharp null y(1) = y(0) + delta), which are w-free, so the one null fit serves every redraw at that
# delta; compute(y0) gets that response. Only delta = 0 is cached (a CI search visits many deltas once each).
continuous_rand_score_cached = function(private, compute, delta = 0, response = private$y) {
	delta = as.numeric(delta)
	at_zero = identical(delta, 0)
	if (at_zero) {
		cached = private$cached_values$rand_score_null_scores
		if (!is.null(cached)) return(cached)
	}
	res = tryCatch(compute(continuous_rand_score_shifted_response(response, private$w, delta)), error = function(e) {
		if (inherits(e, "edi_unsupported_procedure")) stop(e)
		NULL
	})
	if (is.null(res) || length(res) != private$n || !all(is.finite(as.numeric(res)))) return(NULL)
	res = as.numeric(res)
	if (at_zero) private$cached_values$rand_score_null_scores = res
	res
}

# The imputed control outcomes under H_delta: y - delta w (y itself at delta = 0).
continuous_rand_score_shifted_response = function(y, w, delta) {
	y = as.numeric(y)
	if (identical(as.numeric(delta), 0)) y else y - as.numeric(delta) * as.numeric(w)
}

# The least-squares classes' slope m = M w of r(delta) = r0 - delta m (plan TODO-13): the null-fit scores of the
# response w through the same map (null design, projection, unit map) the class's hook applies to y, so the closed-form
# score CI (rand_score_linear_ci_cpp()) needs no fit per delta. NULL when the projection fails.
continuous_rand_score_slope = function(private, compute) {
	res = tryCatch(compute(as.numeric(private$w)), error = function(e) NULL)
	if (is.null(res) || length(res) != private$n || !all(is.finite(as.numeric(res)))) return(NULL)
	as.numeric(res)
}

# The design without every column that contains w (rule-3 corollary): the treatment column and any "treatment:<x>"
# interaction (InferenceContinLin). Falls back to dropping column 2 (the treatment column of every continuous design
# matrix) when the columns are unnamed.
continuous_rand_score_null_design = function(X_full) {
	X_full = as.matrix(X_full)
	nms = colnames(X_full)
	drop = if (is.null(nms)) integer(0) else which(nms == "treatment" | startsWith(nms, "treatment:"))
	if (!length(drop)) drop = 2L
	X_full[, -drop, drop = FALSE]
}

# OLS: r_i = the least-squares residuals of y on the null design (the score is sum_i w_i e_i / sigma^2; sigma^2 is
# the same for every redraw).
continuous_rand_score_ols = function(X_null, y) {
	as.numeric(ols_null_unit_scores_cpp(as.matrix(X_null), as.numeric(y))$unit_scores)
}

# M / "MM" regression: r_i = psi(e_i / s) at the null fit, s its scale (MAD for "M", S scale for "MM"); NULL unless the null IRLS converged.
continuous_rand_score_robust = function(X_null, y, method, maxit = 50L, tol = 1e-7) {
	fit = robust_null_unit_scores_cpp(as.matrix(X_null), as.numeric(y), method = method, maxit = as.integer(maxit), tol = as.numeric(tol))
	if (!isTRUE(fit$converged)) return(NULL)
	as.numeric(fit$unit_scores)
}

# Quantile regression at tau: the null fit is quantreg::rq.fit(method = "br") on the (column-reduced) null design;
# r_i are its regression rank scores b_i = a_i - (1 - tau) (Koenker's rank-score test), tau - 1{e_i < 0} off the fit
# and, for the units the fit interpolates, the values that make X_null' b = 0 (minimum-norm when ties leave them
# undetermined; see quantile_null_rank_scores_internal()).
continuous_rand_score_quantile = function(X_null, y, tau) {
	y = as.numeric(y)
	X_null = as.matrix(X_null)
	if (ncol(X_null) == 0L) {
		e = y
	} else {
		X_null = edi_reduce_preserve_cols(X_null)$X
		if (nrow(X_null) <= ncol(X_null)) return(NULL)
		fit = suppressWarnings(getFromNamespace("rq.fit", "quantreg")(x = X_null, y = y, tau = tau, method = "br"))
		e = as.numeric(fit$residuals)
	}
	as.numeric(quantile_null_rank_scores_cpp(X_null, e, tau)$unit_scores)
}

# The design's pair ids (1..m for matched units, 0 for the reservoir), from the observed matching structure, which
# every randomization redraw on a fixed-pair design keeps. On KK21 replay the observed pairs serve every replayed
# assignment (they never depend on w, DECISION-v1.0.7-TODO-229); KK21stepwise replay is refused before any draw.
kk_rand_score_pair_ids = function(private) {
	n = private$n
	m = private$m
	if (is.null(m) || length(m) != n) return(integer(n))
	m = suppressWarnings(as.integer(m))
	m[is.na(m)] = 0L
	m
}

# The KK one-likelihood classes: the stacked model (pair-difference rows + reservoir rows) with the treatment column
# removed, built in C++ in a fixed (w-free) pair orientation; row_scores_fn(X, y, design) gives the stacked rows'
# scores psi(e), mapped back to units (pair rows: + to the pair's lower-indexed unit, - to the other). y: the unit
# responses to stack (the imputed y - delta w under H_delta, plan TODO-13; w itself for the least-squares slope).
kk_continuous_rand_score_residuals = function(private, row_scores_fn, y = private$y) {
	y = as.numeric(y)
	n = length(y)
	X = private$get_X()
	X = if (is.null(X) || length(X) == 0L) matrix(numeric(0), nrow = n, ncol = 0L) else as.matrix(X)
	storage.mode(X) = "double"
	if (nrow(X) != n) return(NULL)
	d = kk_stacked_null_design_cpp(y, X, kk_rand_score_pair_ids(private))
	rs = row_scores_fn(d$X, d$y, d)
	if (is.null(rs) || length(rs) != length(d$y)) return(NULL)
	as.numeric(kk_stacked_row_scores_to_units_cpp(as.numeric(rs), d$unit_a, d$unit_b, n))
}
