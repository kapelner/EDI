# Wald SE floor of InferenceCountKKGLMM, InferenceCountKKHurdlePoissonOneLik and
# InferenceCountKKCondPoissonOneLik: Wald SE = max(model SE, pair-clustered robust SE).
# v1.2.0-TODO-269 step 1a (DECISION-v1.2.0-TODO-269a / -269b, owner 2026-12-02 / 2026-12-03):
# the robust SE is the CR3-type one-step delete-one-unit jackknife computed in C++ from
# per-unit scores and Hessian blocks at the MLE (kk_cluster_sandwich.cpp), with no refits.
# It replaces the refitted delete-one-unit jackknife (compute_jackknife_summary(unit = "auto"),
# one multistart refit per KK pair and reservoir subject), which it matches to a median ratio
# of 0.996 on calibration data. The jackknife is still used where the CR3 kernel does not
# apply (.kk_count_cluster_cr3_standard_error() returns NULL): callers without a class object
# or without a native likelihood context. The function keeps its old name.
# in_resampling = TRUE applies the rule to a resampling replicate's fit (a studentized replicate's SE): CR3 only, no refits.
.inflate_kk_onelik_standard_error_with_jackknife = function(private_env, self_obj, in_resampling = FALSE){
	if (!is.null(private_env$active_resampling_operation) && !in_resampling) return(invisible(NULL))
	theta_hat = as.numeric(private_env$cached_values$beta_hat_T %||% NA_real_)[1L]
	if (!is.finite(theta_hat)) return(invisible(NULL))
	se_model = as.numeric(private_env$cached_values$s_beta_hat_T %||% NA_real_)[1L]
	cr3 = tryCatch(.kk_count_cluster_cr3_standard_error(private_env, self_obj), error = function(e) {
		if (is_edi_control_condition(e)) stop(e)
		list(se = NA_real_)
	})
	if (!is.null(cr3)) {
		private_env$cached_values$cluster_cr3 = cr3
		se_robust = as.numeric(cr3$se %||% NA_real_)[1L]
		source = "cluster_cr3"
	} else if (in_resampling) {
		return(invisible(NULL))
	} else {
		jack_summary = tryCatch(private_env$compute_jackknife_summary(unit = "auto"), error = function(e) NULL)
		se_robust = as.numeric(jack_summary$std_error %||% NA_real_)[1L]
		source = "jackknife"
	}
	if (!is.finite(se_robust) || se_robust <= 0) return(invisible(NULL))
	if (!is.finite(se_model) || se_robust > se_model * (1 + sqrt(.Machine$double.eps))) {
		private_env$cached_values$s_beta_hat_T_model = se_model
		private_env$cached_values$s_beta_hat_T = se_robust
		private_env$cached_values$s_beta_hat_T_source = source
	}
	invisible(NULL)
}

# v1.2.0-TODO-269 step 1a: the CR3 pair-clustered SE of the treatment coefficient for the three
# KK count classes, from the fit's likelihood context (C++: kk_glmm_cluster_cr3_se_cpp() /
# kk_glm_cluster_cr3_se_cpp()). Units are the jackknife's "matched_set" units: one per KK pair
# (including pairs that add nothing to the likelihood) and one per reservoir subject. Returns
# NULL when the kernel does not apply (no class object, no native likelihood context), else the kernel's list (se NA when unavailable:
# fewer than EDI_JACKKNIFE_MIN_DELETION_UNITS units or a non-positive-definite information
# even with log_sigma held fixed).
.kk_count_cluster_cr3_standard_error = function(private_env, self_obj){
	if (is.null(self_obj)) return(NULL)
	ctx = private_env$cached_values$likelihood_test_context
	fit = private_env$cached_mod
	if (is.null(ctx) || is.null(fit)) return(NULL)
	min_units = EDI_JACKKNIFE_MIN_DELETION_UNITS
	no_rows = function(p) matrix(0, nrow = 0L, ncol = p)
	if (inherits(self_obj, "InferenceCountKKGLMM")) {
		# Native random-intercept GLMM (adaptive Gauss-Hermite with 40 nodes, the default of fast_poisson_glmm_cpp();
		# DECISION-v1.1.0-TODO-324a):
		# its random-intercept groups (kk_glmm_group_ids()) are exactly the deletion units.
		if (!is.list(fit) || is.null(fit$log_sigma) || is.null(ctx$X)) return(NULL)
		gid = as.integer(ctx$group_id)
		X = as.matrix(ctx$X)
		return(kk_glmm_cluster_cr3_se_cpp(X, as.numeric(ctx$y), gid, gid, as.numeric(c(fit$b, fit$log_sigma)),
			as.integer(ctx$j_treat), 40L, 0L, length(unique(gid)), no_rows(ncol(X)), numeric(0), integer(0), min_units))
	}
	if (inherits(self_obj, "InferenceCountKKHurdlePoissonOneLik")) {
		# Zero-truncated Poisson GLMM on the matched positive counts (adaptive Gauss-Hermite with 40 nodes,
		# the default of the get_hurdle_poisson_glmm_*_cpp() calls in combined_hurdle_*(); v1.1.0-TODO-324)
		# plus Poisson reservoir rows; the matched part is dropped when it has no more positive rows than
		# coefficients, as in kk_hurdle_matched_contribution().
		if (is.null(ctx$X_fit) || is.null(fit$params)) return(NULL)
		p = ncol(ctx$X_fit)
		pos = as.numeric(ctx$y_matched) > 0
		use_matched = length(ctx$matched_idx) > 0L && sum(pos) > p
		n_res = length(ctx$reservoir_idx)
		n_units = length(unique(as.integer(ctx$group_id))) + n_res
		X_m = if (use_matched) as.matrix(ctx$X_matched)[pos, , drop = FALSE] else no_rows(p)
		y_m = if (use_matched) as.numeric(ctx$y_matched)[pos] else numeric(0)
		g_m = if (use_matched) as.integer(ctx$group_id)[pos] else integer(0)
		return(kk_glmm_cluster_cr3_se_cpp(X_m, y_m, g_m, g_m, as.numeric(fit$params), as.integer(ctx$j_treat), 40L, 1L,
			n_units, as.matrix(ctx$X_reservoir), as.numeric(ctx$y_reservoir), -seq_len(n_res), min_units))
	}
	if (inherits(self_obj, "InferenceCountKKCondPoissonOneLik")) {
		# Conditional-Poisson pairs (binomial logit in yT | n_k; pairs with n_k = 0 are not in the
		# context but are still units) plus Poisson reservoir rows, or one of the pairs-only /
		# reservoir-only fallback fits.
		KKstats = private_env$cached_values$KKstats
		n_units = as.integer(KKstats$m %||% 0L) + as.integer(KKstats$nRT %||% 0L) + as.integer(KKstats$nRC %||% 0L)
		fallback = ctx$fallback %||% "combined"
		if (identical(fallback, "pairs_only") || identical(fallback, "reservoir_only")) {
			if (is.null(ctx$beta)) return(NULL)
			nr = length(ctx$y)
			binom = identical(fallback, "pairs_only")
			return(kk_glm_cluster_cr3_se_cpp(as.matrix(ctx$Z), as.numeric(ctx$y), as.numeric(ctx$size %||% rep(1, nr)),
				rep(binom, nr), if (binom) seq_len(nr) else -seq_len(nr), as.numeric(ctx$beta), as.integer(ctx$j_treat),
				n_units, min_units))
		}
		params = as.numeric(fit$params %||% fit$b)
		X_d = as.matrix(ctx$X_diff_v)
		X_r = as.matrix(ctx$X_r)
		n_p = length(ctx$yT_v)
		n_r = length(ctx$y_r)
		Z = rbind(cbind(rep(0, n_p), rep(1, n_p), X_d), cbind(rep(1, n_r), as.numeric(ctx$w_r), X_r))
		return(kk_glm_cluster_cr3_se_cpp(Z, c(as.numeric(ctx$yT_v), as.numeric(ctx$y_r)), c(as.numeric(ctx$n_k_v), rep(1, n_r)),
			c(rep(TRUE, n_p), rep(FALSE, n_r)), c(seq_len(n_p), -seq_len(n_r)), params, as.integer(ctx$j_treat %||% 2L),
			n_units, min_units))
	}
	NULL
}

# v1.1.0-TODO-294 plan TODO-6: the CR0 / CR1 sandwich parts of InferenceCountKKCondPoissonOneLik and
# InferenceCountKKHurdlePoissonOneLik, from the same likelihood context as .kk_count_cluster_cr3_standard_error()
# (C++: kk_glm_cluster_sandwich_parts_cpp() / kk_glmm_cluster_sandwich_parts_cpp(), kk_cluster_sandwich.cpp): one
# score row per unit that enters the likelihood (a KK pair or a reservoir subject; units with no rows, e.g. a
# conditional-Poisson pair with n_k = 0, are not clusters), the observed information and its inverse (for the
# hurdle's zero-truncated GLMM part with log_sigma held at its estimate when the full information is not positive
# definite). Each score row is its own cluster (n in CR1's (n - 1) / (n - k) is then the number of units).
# Returns edi_wald_cluster_parts()'s list.
.kk_count_cluster_sandwich_parts = function(private_env, self_obj){
	ctx = private_env$cached_values$likelihood_test_context
	fit = private_env$cached_mod
	if (is.null(ctx)) return(edi_wald_cluster_parts(private_env, NULL))
	# The pairs-only and reservoir-only fits store no combined model: their parts come from `ctx` alone.
	single_component = inherits(self_obj, "InferenceCountKKCondPoissonOneLik") &&
		(ctx$fallback %||% "combined") %in% c("pairs_only", "reservoir_only")
	if (is.null(fit) && !single_component) return(edi_wald_cluster_parts(private_env, NULL))
	no_rows = function(p) matrix(0, nrow = 0L, ncol = p)
	n_distinct = function(...) length(unique(c(...)))
	sp = NULL
	j = NA_integer_
	if (inherits(self_obj, "InferenceCountKKHurdlePoissonOneLik")) {
		if (is.null(ctx$X_fit) || is.null(fit$params)) return(edi_wald_cluster_parts(private_env, NULL))
		p = ncol(ctx$X_fit)
		pos = as.numeric(ctx$y_matched) > 0
		use_matched = length(ctx$matched_idx) > 0L && sum(pos) > p
		n_res = length(ctx$reservoir_idx)
		X_m = if (use_matched) as.matrix(ctx$X_matched)[pos, , drop = FALSE] else no_rows(p)
		y_m = if (use_matched) as.numeric(ctx$y_matched)[pos] else numeric(0)
		g_m = if (use_matched) as.integer(ctx$group_id)[pos] else integer(0)
		u_r = -seq_len(n_res)
		sp = tryCatch(kk_glmm_cluster_sandwich_parts_cpp(X_m, y_m, g_m, g_m, as.numeric(fit$params), 40L, 1L,
			n_distinct(g_m, u_r), as.matrix(ctx$X_reservoir), as.numeric(ctx$y_reservoir), u_r), error = function(e) NULL)
		j = as.integer(ctx$j_treat)
		theta = as.numeric(fit$params)
	} else {
		fallback = ctx$fallback %||% "combined"
		if (identical(fallback, "pairs_only") || identical(fallback, "reservoir_only")) {
			if (is.null(ctx$beta)) return(edi_wald_cluster_parts(private_env, NULL))
			nr = length(ctx$y)
			binom = identical(fallback, "pairs_only")
			unit = if (binom) seq_len(nr) else -seq_len(nr)
			sp = tryCatch(kk_glm_cluster_sandwich_parts_cpp(as.matrix(ctx$Z), as.numeric(ctx$y), as.numeric(ctx$size %||% rep(1, nr)),
				rep(binom, nr), unit, as.numeric(ctx$beta), n_distinct(unit)), error = function(e) NULL)
			theta = as.numeric(ctx$beta)
		} else {
			params = as.numeric(fit$params %||% fit$b)
			X_d = as.matrix(ctx$X_diff_v)
			X_r = as.matrix(ctx$X_r)
			n_p = length(ctx$yT_v)
			n_r = length(ctx$y_r)
			Z = rbind(cbind(rep(0, n_p), rep(1, n_p), X_d), cbind(rep(1, n_r), as.numeric(ctx$w_r), X_r))
			unit = c(seq_len(n_p), -seq_len(n_r))
			sp = tryCatch(kk_glm_cluster_sandwich_parts_cpp(Z, c(as.numeric(ctx$yT_v), as.numeric(ctx$y_r)), c(as.numeric(ctx$n_k_v), rep(1, n_r)),
				c(rep(TRUE, n_p), rep(FALSE, n_r)), unit, params, n_distinct(unit)), error = function(e) NULL)
			theta = params
		}
		j = as.integer(ctx$j_treat %||% 2L)
	}
	if (is.null(sp)) return(edi_wald_cluster_parts(private_env, NULL))
	# the treatment entry of the parameters the scores are evaluated at must be the class's estimate
	est = if (is.finite(j) && j >= 1L && j <= length(theta)) theta[j] else NA_real_
	edi_wald_cluster_parts(private_env, sp, cluster_ids = sp$cluster_ids, j = j, estimate = est)
}

# TODO-121: the conservative rule returns max(model, design). When the model
# (score / LR / gradient) quantity is unavailable the design-based Wald value
# used to be returned silently under the score / LR label. Warn (classed,
# once per object and testing type) so the substitution is never silent.
.warn_kk_onelik_model_test_unavailable = function(owner, label){
	if (is.null(owner) || is.null(label)) return(invisible(FALSE))
	priv = owner$private
	if (!is.null(priv$active_resampling_operation)) return(invisible(FALSE))
	warned = priv$cached_values$lik_test_wald_fallback_warned %||% character()
	if (label %in% warned) return(invisible(FALSE))
	priv$cached_values$lik_test_wald_fallback_warned = c(warned, label)
	warning(structure(
		class = c("edi_lik_test_wald_fallback", "warning", "condition"),
		list(
			message = paste0(
				class(owner$self)[1L], ": the ", label, " test could not be computed from the model ",
				"likelihood, so the returned value is the design-based Wald value, NOT a ",
				label, " test. Use testing_type = \"wald\" explicitly if that is what you want. ",
				"Suppress with suppressWarnings(expr, classes = \"edi_lik_test_wald_fallback\")."
			),
			call = NULL
		)
	))
	invisible(TRUE)
}

# Likelihood-test spec for the pairs-only / reservoir-only fallback fits of
# InferenceCountKKCondPoissonOneLik (TODO-121): those fits set no combined
# likelihood context, so get_likelihood_test_spec() returned NULL and score / LR
# were silently served by the Wald path. Pairs-only is the conditional
# (binomial-logit) likelihood with beta_T as the intercept; reservoir-only is an
# ordinary Poisson-log likelihood. Both are fit / refit-under-null on the C++ kernels (v1.1.0-TODO-321).
# Since v1.1.0-TODO-321 these fits are used only when the other half is absent (no pairs with events, or
# no two-arm reservoir); a failed combined fit is nonestimable instead.
kk_cpoisson_glm_fallback_spec = function(ctx){
	Z = as.matrix(ctx$Z)
	y = as.numeric(ctx$y)
	size = ctx$size
	j = as.integer(ctx$j_treat)
	binom = identical(ctx$fallback, "pairs_only")
	nll = function(b){
		eta = as.numeric(Z %*% b)
		if (binom) {
			-sum(y * eta - size * (pmax(eta, 0) + log1p(exp(-abs(eta)))))
		} else {
			-sum(y * eta - exp(eta) - lgamma(y + 1))
		}
	}
	weights_at = function(b){
		eta = as.numeric(Z %*% b)
		if (binom) { pr = stats::plogis(eta); list(res = y - size * pr, w = size * pr * (1 - pr)) }
		else { mu = exp(eta); list(res = y - mu, w = mu) }
	}
	make_fit = function(b) list(b = b, params = b, converged = TRUE, neg_loglik = nll(b))
	# v1.1.0-TODO-321: full and null fits on the C++ kernels (weighted logistic for the pairs' conditional
	# binomial likelihood, Poisson for the reservoir), the null with fixed_idx / fixed_values; they were
	# stats::glm.fit() (the null with an offset).
	fit_kernel = function(fixed = NULL) {
		args = list(X = Z, fixed_idx = if (is.null(fixed)) NULL else j, fixed_values = fixed)
		g = tryCatch(suppressWarnings(if (binom) {
			do.call(fast_logistic_regression_weighted_cpp, c(args, list(y = y / size, weights = size)))
		} else {
			do.call(fast_poisson_regression_cpp, c(args, list(y = y)))
		}), error = function(e) NULL)
		b = as.numeric(g$b)
		if (is.null(g) || identical(g$converged, FALSE) || length(b) != ncol(Z) || !all(is.finite(b))) return(NULL)
		b
	}
	fit_with_fixed = function(delta){
		delta = as.numeric(delta)[1L]
		if (!is.finite(delta)) return(NULL)
		if (ncol(Z) == 1L) return(make_fit(delta))
		b = fit_kernel(delta)
		if (is.null(b)) return(NULL)
		b[j] = delta
		make_fit(b)
	}
	full_b = fit_kernel()
	if (is.null(full_b)) return(NULL)
	info = function(fit) crossprod(Z, Z * weights_at(as.numeric(fit$b))$w)
	list(
		dat = NULL, fallback = ctx$fallback, X = Z, y = y, j = j,
		full_fit = make_fit(full_b),
		fit_null = function(delta, start = NULL) fit_with_fixed(delta),
		extract_start = function(fit) as.numeric(fit$params %||% fit$b),
		score = function(fit) as.numeric(crossprod(Z, weights_at(as.numeric(fit$b))$res)),
		observed_information = info, fisher_information = info, information = info,
		neg_loglik = function(fit) nll(as.numeric(fit$b))
	)
}

.conservative_kk_onelik_pval = function(model_p, design_p, owner = NULL, label = NULL){
	if (length(model_p) != 1L || !is.finite(model_p)) {
		if (length(design_p) == 1L && is.finite(design_p)) .warn_kk_onelik_model_test_unavailable(owner, label)
	}
	vals = as.numeric(c(model_p, design_p))
	vals = vals[is.finite(vals)]
	if (!length(vals)) return(NA_real_)
	min(1, max(0, max(vals)))
}

.conservative_kk_onelik_ci = function(model_ci, design_ci, alpha = 0.05, owner = NULL, label = NULL){
	model_ci = as.numeric(model_ci)
	design_ci = as.numeric(design_ci)
	ok_model = length(model_ci) >= 2L && all(is.finite(model_ci[1:2]))
	ok_design = length(design_ci) >= 2L && all(is.finite(design_ci[1:2]))
	if (!ok_model && ok_design) .warn_kk_onelik_model_test_unavailable(owner, label)
	ci = edi_na_ci(alpha)
	names(ci) = edi_ci_names(alpha)
	if (!ok_model && !ok_design) return(ci)
	if (!ok_model) {
		ci[] = design_ci[1:2]
		return(ci)
	}
	if (!ok_design) {
		ci[] = model_ci[1:2]
		return(ci)
	}
	ci[] = c(min(model_ci[1L], design_ci[1L]), max(model_ci[2L], design_ci[2L]))
	ci
}

# Save the design estimate before evaluating the model p-value, which can refit.
.kk_count_conservative_pval = function(self, private, delta, model_pval, label) {
	beta_design = private$cached_values$beta_hat_T
	se_design = private$cached_values$s_beta_hat_T
	df_design = private$cached_values$df
	p_design = private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
	p_model = tryCatch(model_pval, error = function(e) NA_real_)
	private$cached_values$beta_hat_T = beta_design
	private$cached_values$s_beta_hat_T = se_design
	private$cached_values$df = df_design
	if (is.finite(p_design)) private$clear_nonestimable_state()
	.conservative_kk_onelik_pval(p_model, p_design, owner = list(self = self, private = private), label = label)
}

.kk_count_conservative_ci = function(self, private, alpha, model_ci, label) {
	beta_design = private$cached_values$beta_hat_T
	se_design = private$cached_values$s_beta_hat_T
	df_design = private$cached_values$df
	ci_design = private$compute_z_or_t_ci_from_s_and_df(alpha)
	ci_model = tryCatch(model_ci, error = function(e) c(NA_real_, NA_real_))
	private$cached_values$beta_hat_T = beta_design
	private$cached_values$s_beta_hat_T = se_design
	private$cached_values$df = df_design
	if (all(is.finite(ci_design[1:2]))) private$clear_nonestimable_state()
	.conservative_kk_onelik_ci(ci_model, ci_design, alpha, owner = list(self = self, private = private), label = label)
}

# v1.0.6-TODO-225 (owner, 2026-11-21): testing_type
# "lik_ratio_bartlett_approx_design_conservative" on the KK count OneLik classes.
# "lik_ratio_bartlett_approx" stays the model-only Bartlett-corrected LR test;
# this type combines it with the design-based Wald test by the rule the
# lik_ratio / score / gradient types use: the larger p-value and the union of
# the intervals. The design Wald quantities are read (and restored) around the
# model call, as in those types, because the generic likelihood path refits.
.kk_onelik_bartlett_design_conservative_ci = function(self, private, alpha = 0.05, B = 99){
	private$shared(estimate_only = FALSE)
	beta_design = private$cached_values$beta_hat_T
	se_design = private$cached_values$s_beta_hat_T
	df_design = private$cached_values$df
	ci_design = private$compute_z_or_t_ci_from_s_and_df(alpha)
	ci_model = tryCatch(private$compute_lik_ratio_bartlett_approx_confidence_interval_private(alpha = alpha, B = B), error = function(e) c(NA_real_, NA_real_))
	private$cached_values$beta_hat_T = beta_design
	private$cached_values$s_beta_hat_T = se_design
	private$cached_values$df = df_design
	if (all(is.finite(ci_design[1:2]))) private$clear_nonestimable_state()
	.conservative_kk_onelik_ci(ci_model, ci_design, alpha, owner = list(self = self, private = private), label = "lik_ratio_bartlett_approx")
}

.kk_onelik_bartlett_design_conservative_pval = function(self, private, delta = 0, B = 99){
	private$shared(estimate_only = FALSE)
	beta_design = private$cached_values$beta_hat_T
	se_design = private$cached_values$s_beta_hat_T
	df_design = private$cached_values$df
	p_design = private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
	p_model = tryCatch(private$compute_lik_ratio_bartlett_approx_two_sided_pval_private(delta = delta, B = B), error = function(e) NA_real_)
	private$cached_values$beta_hat_T = beta_design
	private$cached_values$s_beta_hat_T = se_design
	private$cached_values$df = df_design
	if (is.finite(p_design)) private$clear_nonestimable_state()
	.conservative_kk_onelik_pval(p_model, p_design, owner = list(self = self, private = private), label = "lik_ratio_bartlett_approx")
}

# The supported testing types of the KK count OneLik classes: the design-conservative
# Bartlett option is offered wherever the approximate Bartlett factor is.
.kk_onelik_supported_testing_types = function(private){
	c("wald", "score", "gradient", "lik_ratio",
		if (isTRUE(private$supports_bartlett_likelihood_ratio_approx())) "lik_ratio_bartlett_approx_design_conservative")
}

# v1.0.6-TODO-140 (1), 2026-11-19: the KK hurdle-Poisson classes fit the count
# part of a hurdle model, a zero-truncated Poisson GLMM on the matched rows with a
# positive count (fast_hurdle_poisson_glmm_cpp()); the hurdle (zero vs. positive)
# part never enters. The OneLik class adds a plain Poisson likelihood on the
# reservoir rows with the same coefficients. So the guards the other
# zero-augmented classes apply to their positive rows apply here, to the rows
# that actually enter the count likelihood ("count rows"):
#   * aliased count covariates on those rows are dropped, as glm does
#     (v1.0.6-TODO-140 (2), zero_augmented_drop_aliased_count_cols());
#   * a treatment coefficient those rows do not identify is not estimable
#     (v1.0.6-TODO-132, zero_augmented_count_treatment_identified());
#   * an arm whose truncated rows all have y = 1 and whose Poisson (reservoir)
#     rows all have y = 0 (and that has at least one count row) sends the
#     treatment coefficient to infinity: lowering that arm's rate alone raises
#     every one of its terms (v1.0.6-TODO-140 (3),
#     zero_augmented_count_mle_infinite_arms() for the truncated-only case).
# Before this, such data gave arbitrary estimates (e.g. -0.43 with SE 0.31 when
# every positive matched row was treated, -14 with SE 335 when every treated
# positive count was 1) and randomization replicates stuck at the warm start.
# The matched rows with a positive count enter the OneLik likelihood only when
# there are more of them than coefficients (combined_hurdle_neg_loglik()); the
# guard uses the same rule. Returns list(X, keep, dropped, reason, arms); reason
# is NULL when the fit can go ahead, else "kk_hurdle_count_treatment_unidentified"
# or "kk_hurdle_count_mle_not_finite".
kk_hurdle_count_guard = function(X_fit, y, j_treat, matched_idx, reservoir_idx = integer(), weights = NULL,
		harden = TRUE, matched_needs_more_rows_than_coefs = FALSE) {
	X_fit = as.matrix(X_fit)
	y = as.numeric(y)
	n = nrow(X_fit)
	out = list(X = X_fit, keep = seq_len(ncol(X_fit)), dropped = character(), reason = NULL, arms = numeric())
	if (length(y) != n || !is.finite(j_treat) || j_treat < 1L || j_treat > ncol(X_fit)) return(out)
	wts = if (is.null(weights)) rep(1, n) else as.numeric(weights)
	if (length(wts) != n) return(out)
	ok = is.finite(y) & is.finite(wts) & wts > 0
	in_matched = seq_len(n) %in% matched_idx
	trunc_cand = in_matched & ok & y > 0
	pois = (seq_len(n) %in% reservoir_idx) & ok
	count_rows = function(p) pois | (trunc_cand & (!matched_needs_more_rows_than_coefs || sum(trunc_cand) > p))
	if (isTRUE(harden) && identical(as.integer(j_treat), 2L)) {
		rows = count_rows(ncol(X_fit))
		if (any(rows)) {
			res = zero_augmented_drop_aliased_count_cols(X_fit[rows, , drop = FALSE], rep(1, sum(rows)), j_treat = 2L)
			if (length(res$dropped)) {
				out$X = X_fit[, res$keep, drop = FALSE]
				out$keep = res$keep
				out$dropped = res$dropped
			}
		}
	}
	rows = count_rows(ncol(out$X))
	if (!any(rows) || !zero_augmented_count_treatment_identified(out$X[rows, , drop = FALSE], rep(1, sum(rows)), j_treat = j_treat)) {
		out$reason = "kk_hurdle_count_treatment_unidentified"
		return(out)
	}
	trunc = trunc_cand & rows
	arm = as.numeric(out$X[, j_treat])
	arms = sort(unique(arm[rows]))
	if (length(arms) == 2L) {
		at_infinity = vapply(arms, function(a) {
			sel = arm == a
			all(y[sel & trunc] == 1) && all(y[sel & pois] == 0)
		}, logical(1))
		if (any(at_infinity)) {
			out$reason = "kk_hurdle_count_mle_not_finite"
			out$arms = arms[at_infinity]
		}
	}
	out
}

# Static leaf source (2026-08-17 migration, same shape as
# SurvivalKKWeibullMarginalSource): mixin content arrives through the
# registered KKPassThrough component (this component's declared dependency);
# this source holds only the class's own estimator overrides.
#' KK inverse-variance-weighted-combined hurdle-Poisson inference component source.
#'
#' @noRd
CountKKHurdlePoissonIVWCSource = list(
	public = list(
		#' @description Initialize KK hurdle-Poisson IVWC inference for count
		#'   responses, validate the matched/reservoir structure, and prepare the
		#'   component likelihood fits. See
		#'   \code{\link[EDI:InferenceCountLikelihood]{InferenceCountLikelihood}}
		#'   for shared count-likelihood inference methods.
		#' @param des_obj A completed \code{Design} object with count responses.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param optimization_alg Optimization algorithm. Default is dispatched via policy.
		#' @param verbose A flag indicating whether messages should be displayed.
		#' @param smart_cold_start_default   Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, optimization_alg = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			self$set_optimization_alg(optimization_alg, allow_irls = FALSE)
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			# Unconditional: ensure_matching_structure_computed() is a no-op by default
			# (DesignMatching's base implementation) and only DesignFixedBinaryMatch
			# overrides it with real (lazy) work, so calling it here for every
			# kk-matching-capable design (already asserted above) is behavior-preserving
			# and avoids a DesignFixedBinaryMatch class-identity check
			# (fix_design_hierarchy.md, "Class-Identity Dispatch Replacement").
			des_obj$.__enclos_env__$private$ensure_matching_structure_computed()
			private$m = des_obj$.__enclos_env__$private$m
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		#' @description Compute the IVWC hurdle-Poisson treatment-effect estimate by
		#'   fitting matched-pair and reservoir count models and combining their
		#'   log-rate treatment coefficients.
		#' @param estimate_only If \code{TRUE}, return only the combined estimate.
		#'   Component variances are still fitted because they define the IVWC
		#'   weights; replacing them with placeholders would change the estimate.
		#' @return The inverse-variance-weighted combined treatment log-rate coefficient \eqn{\hat\beta_T} from the matched-pair and reservoir hurdle-Poisson fits,
		#'   a numeric scalar, or \code{NA_real_} when neither component can be estimated. The value is cached on the object.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		#' @description Recomputes the class-specific treatment estimate for a bootstrap sample; see
		#'   \code{\link[EDI:InferenceNonParamBootstrap]{InferenceNonParamBootstrap}}.
		#'   Combines a weighted matched-pair hurdle-Poisson GLMM fit (EDI's native
		#'   kernel \code{fast_hurdle_poisson_glmm_cpp()} with case weights: each
		#'   pair's integrated log-likelihood is multiplied by its weight) and a
		#'   weighted reservoir fit (\code{fast_poisson_regression_weighted_cpp()})
		#'   the same inverse-variance way as \code{$compute_estimate()}. When
		#'   neither component can be fit the draw is nonestimable (\code{NA}, with
		#'   a recorded reason); no other fitter is substituted.
		#' @param subject_or_block_weights Row weights for the bootstrap sample.
		#' @param estimate_only If TRUE, return only the combined estimate. Component
		#'   variances are nevertheless computed to retain IVWC weighting.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = as.numeric(private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights))
			X = private$build_model_matrix()
			split = split_kk_matched_reservoir_idx(private$m, nrow(X))
			m_vec = split$m_vec
			matched_idx = split$matched_idx
			reservoir_idx = split$reservoir_idx

			beta_m = NA_real_
			ssq_m = NA_real_
			if (length(matched_idx) > 0L){
				res_m = private$fit_hurdle_for_matched_pairs(
					X, matched_idx, m_vec, weights = row_weights[matched_idx]
				)
				beta_m = res_m$beta_hat
				ssq_m = res_m$se^2
			}
			m_ok = is.finite(beta_m) && is.finite(ssq_m) && ssq_m > 0

			beta_r = NA_real_
			ssq_r = NA_real_
			if (length(reservoir_idx) > 1L && length(unique(private$w[reservoir_idx])) > 1L){
				res_r = private$fit_poisson_for_reservoir(
					X, reservoir_idx, weights = row_weights[reservoir_idx]
				)
				beta_r = res_r$beta_hat
				ssq_r = res_r$ssq_hat
			}
			r_ok = is.finite(beta_r) && is.finite(ssq_r) && ssq_r > 0

			beta_hat_T = if (m_ok && r_ok) {
				w_star = ssq_r / (ssq_r + ssq_m)
				w_star * beta_m + (1 - w_star) * beta_r
			} else if (m_ok) {
				beta_m
			} else if (r_ok) {
				beta_r
			} else {
				NA_real_
			}
			if (is.finite(beta_hat_T)) {
				private$clear_nonestimable_state()
			} else {
				# v1.1.0-TODO-321: nonestimable with a reason (no glmmTMB refit of the matched pairs).
				reason = if (length(matched_idx) > 0L && !is.null(res_m$reason)) res_m$reason else "kk_hurdle_poisson_ivwc_no_usable_component"
				private$cache_nonestimable_estimate(reason)
			}
			private$cached_values$beta_hat_T = beta_hat_T
			beta_hat_T
		}
		# The old evaluated-body override of the mixin's
		# approximate_bootstrap_distribution_beta_hat_T is deliberately GONE --
		# the KKPassThrough component supplies the real function directly.
	),
	private = list(
		max_abs_reasonable_coef = 1e4,
		# Wald-only IVWC combination; the KKPassThrough contract requires the
		# host to declare this (the old ladder inherited it from InferenceAsymp).
		supports_likelihood_tests = function() FALSE,
		# The randomization statistic must retain the observed IVWC estimand, so
		# component variances are required even though only the point estimate returns.
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			X = private$build_model_matrix()
			split = split_kk_matched_reservoir_idx(private$m, nrow(X))
			m_vec = split$m_vec
			matched_idx = split$matched_idx
			reservoir_idx = split$reservoir_idx
			beta_m = NA_real_
			ssq_m = NA_real_
			if (length(matched_idx) > 0L){
				res_m = private$fit_hurdle_for_matched_pairs(X, matched_idx, m_vec)
				beta_m = res_m$beta_hat
				ssq_m = res_m$se^2
			}
			m_ok = !is.na(beta_m) && is.finite(beta_m) && !is.na(ssq_m) && is.finite(ssq_m) && ssq_m > 0
			beta_r = NA_real_
			ssq_r = NA_real_
			if (length(reservoir_idx) > 1L && length(unique(private$w[reservoir_idx])) > 1L){
				res_r = private$fit_poisson_for_reservoir(X, reservoir_idx)
				beta_r = res_r$beta_hat
				ssq_r = res_r$ssq_hat
			}
			r_ok = !is.na(beta_r) && is.finite(beta_r) && !is.na(ssq_r) && is.finite(ssq_r) && ssq_r > 0
			if (m_ok && r_ok){
				w_star = ssq_r / (ssq_r + ssq_m)
				return(w_star * beta_m + (1 - w_star) * beta_r)
			} else if (m_ok){
				return(beta_m)
			} else if (r_ok){
				return(beta_r)
			}
			NA_real_
		},
		compute_basic_match_data = function(){
			private$cached_values$KKstats = .compute_kk_basic_match_data_cached(
				private_env = private,
				des_priv     = private$des_obj_priv_int,
				X = private$get_X(),
				n = private$n,
				y = private$y,
				w = private$w,
				m_vec = private$m
			)
		},
		compute_fast_randomization_distr = function(y, permutations, delta, transform_responses, zero_one_logit_clamp = .Machine$double.eps){
			private$compute_fast_randomization_distr_via_reused_worker(y, permutations, delta, transform_responses, zero_one_logit_clamp = zero_one_logit_clamp)
		},
		build_model_matrix = function(){
			if (ncol(as.matrix(private$get_X())) > 0){
				X = private$create_design_matrix()
				full_names = c("(Intercept)", "w", if (ncol(X) > 2L) paste0("x", seq_len(ncol(X) - 2L)) else NULL)
				colnames(X) = full_names[seq_len(ncol(X))]
			} else {
				X = cbind(1, private$w)
				colnames(X) = c("(Intercept)", "w")
			}
			X
		},
		shared = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			X = private$build_model_matrix()
			split = split_kk_matched_reservoir_idx(private$m, nrow(X))
			m_vec = split$m_vec
			matched_idx = split$matched_idx
			reservoir_idx = split$reservoir_idx
			private$cached_values$matched_component_nonestimable_reason = NULL
			res_m = NULL
			if (length(matched_idx) > 0L){
				res_m = private$fit_hurdle_for_matched_pairs(X, matched_idx, m_vec)
				private$cached_values$beta_T_matched = res_m$beta_hat
				private$cached_values$ssq_beta_T_matched = res_m$se^2
				private$cached_values$matched_component_nonestimable_reason = res_m$reason
			}
			beta_m = private$cached_values$beta_T_matched
			ssq_m = private$cached_values$ssq_beta_T_matched
			m_ok = !is.null(beta_m) && is.finite(beta_m) &&
				!is.null(ssq_m) && is.finite(ssq_m) && ssq_m > 0
			if (length(reservoir_idx) > 1L &&
				length(unique(private$w[reservoir_idx])) > 1L){
				res_r = private$fit_poisson_for_reservoir(X, reservoir_idx)
				private$cached_values$beta_T_reservoir = res_r$beta_hat
				private$cached_values$ssq_beta_T_reservoir = res_r$ssq_hat
			}
			beta_r = private$cached_values$beta_T_reservoir
			ssq_r = private$cached_values$ssq_beta_T_reservoir
			r_ok = !is.null(beta_r) && is.finite(beta_r) &&
				!is.null(ssq_r) && is.finite(ssq_r) && ssq_r > 0
			if (m_ok && r_ok){
				w_star = ssq_r / (ssq_r + ssq_m)
				private$cached_values$beta_hat_T = w_star * beta_m + (1 - w_star) * beta_r
			if (estimate_only) return(invisible(NULL))
				private$cached_values$s_beta_hat_T = sqrt(ssq_m * ssq_r / (ssq_m + ssq_r))
			} else if (m_ok){
				private$cached_values$beta_hat_T = beta_m
			if (estimate_only) return(invisible(NULL))
				private$cached_values$s_beta_hat_T = sqrt(ssq_m)
			} else if (r_ok){
				private$cached_values$beta_hat_T = beta_r
			if (estimate_only) return(invisible(NULL))
				private$cached_values$s_beta_hat_T = sqrt(ssq_r)
			} else if (!is.null(res_m$reason)) {
				# v1.0.6-TODO-140 (1) / (3): no reservoir to fall back on, so the
				# matched component's guard decides the estimate.
				private$cache_nonestimable_estimate(res_m$reason)
				if (identical(res_m$reason, "kk_hurdle_count_mle_not_finite")) {
					edi_warn_hurdle_count_mle_not_finite(self, private, res_m$arms, reason = res_m$reason)
				}
			} else {
				private$cache_nonestimable_estimate("kk_hurdle_poisson_ivwc_no_usable_component")
			}
			invisible(NULL)
		},
		fit_hurdle_for_matched_pairs = function(X, matched_idx, m_vec, weights = NULL){
			X_matched = X[matched_idx, , drop = FALSE]
			if (is.null(dim(X_matched)) || ncol(X_matched) < 2L) {
				return(list(beta_hat = NA_real_, se = NA_real_))
			}
			reduced = private$reduce_design_matrix_preserving_treatment(X_matched)
			X_fit = reduced$X
			if (is.null(X_fit) || !is.finite(reduced$j_treat) || nrow(X_fit) <= ncol(X_fit)){
				return(list(beta_hat = NA_real_, se = NA_real_))
			}
			# v1.0.6-TODO-140 (1): the matched component is the count part of a
			# hurdle model, learned from the positive matched rows only; apply the
			# zero-augmented guards there (see kk_hurdle_count_guard()). A failed
			# guard makes this component unusable, so the IVWC estimate is the
			# reservoir's alone, as for any failed component.
			guard = kk_hurdle_count_guard(X_fit, private$y[matched_idx], reduced$j_treat,
				matched_idx = seq_len(nrow(X_fit)), weights = weights, harden = private$harden)
			if (length(guard$dropped)) {
				edi_warn_covariate_dropped_once(self, private, guard$dropped, "aliased_on_positive_rows")
				X_fit = guard$X
			}
			if (!is.null(guard$reason)) {
				return(list(beta_hat = NA_real_, se = NA_real_, reason = guard$reason, arms = guard$arms))
			}
			# v1.1.0-TODO-321: weighted (bootstrap) and unweighted fits both use the C++ hurdle-GLMM kernel
			# (case weights multiply each pair's integrated log-likelihood); a failed fit makes the matched
			# component unusable, never refit by glmmTMB (DECISION-v1.1.0-TODO-304 for the unweighted fit).
			res = private$fit_hurdle_for_matched_pairs_rcpp(
				X_fit = X_fit,
				y_fit = private$y[matched_idx],
				group_id = m_vec[matched_idx],
				j_treat = reduced$j_treat,
				weights = weights
			)
			if (is.finite(res$beta_hat) && is.finite(res$se) && res$se > 0) {
				return(res)
			}
			list(beta_hat = NA_real_, se = NA_real_, reason = "kk_glmm_fit_failed")
		},
		fit_hurdle_for_matched_pairs_rcpp = function(X_fit, y_fit, group_id, j_treat, weights = NULL){
			fit = tryCatch({
				# v1.0.6-TODO-140 (4): see edi_check_count_kernel_inputs().
				edi_check_count_kernel_inputs("fast_hurdle_poisson_glmm_cpp", X_fit, y_fit, group_id = group_id)
				args = list(
					X = as.matrix(X_fit),
					y = as.numeric(y_fit),
					group_id = as.integer(group_id),
					j_T = as.integer(j_treat - 1L),
					estimate_only = FALSE,
					optimization_alg = private$optimization_alg
				)
				# Only pass row_weights when weighted, so the unweighted call is unchanged.
				if (!is.null(weights)) args$row_weights = as.numeric(weights)
				do.call(fast_hurdle_poisson_glmm_cpp, args)},
				error = function(e) NULL
			)
			# v1.1.0-TODO-321: when the pair variance runs into its lower boundary (log sigma at the soft barrier,
			# i.e. the variance MLE is 0), the L-BFGS fit stalls just above the gradient tolerance (|grad| ~1e-5..1e-3)
			# although the coefficients have settled (they agree with glmmTMB's sigma ~ 0 fit to ~1e-3). Refit once
			# with log sigma held at that boundary value: the fixed-variance fit converges and gives the
			# coefficient SE at the boundary. A fit that did converge is never refit.
			if (!is.null(fit) && !isTRUE(fit$converged) && isTRUE(fit$variance_boundary_hit) &&
					isTRUE(fit$log_sigma < 0) && length(fit$params) == ncol(as.matrix(X_fit)) + 1L && all(is.finite(fit$params))) {
				args$warm_start_params = as.numeric(fit$params)
				args$fixed_idx = length(fit$params)
				args$fixed_values = as.numeric(fit$params)[length(fit$params)]
				fit_boundary = tryCatch(do.call(fast_hurdle_poisson_glmm_cpp, args), error = function(e) NULL)
				if (!is.null(fit_boundary) && isTRUE(fit_boundary$converged)) fit = fit_boundary
			}
			if (is.null(fit) || !isTRUE(fit$converged)) return(list(beta_hat = NA_real_, se = NA_real_))
			beta_hat = as.numeric(fit$b[j_treat])
			if (!is.finite(beta_hat) || abs(beta_hat) > private$max_abs_reasonable_coef) {
				return(list(beta_hat = NA_real_, se = NA_real_))
			}
			ssq = as.numeric(fit$ssq_b_T)
			if (!is.finite(ssq) || ssq <= 0) return(list(beta_hat = NA_real_, se = NA_real_))
			se_val = sqrt(ssq)
			if (!is.finite(se_val) || se_val <= 0 || se_val > private$max_abs_reasonable_coef) {
				return(list(beta_hat = NA_real_, se = NA_real_))
			}
			list(beta_hat = beta_hat, se = se_val)
		},
		fit_poisson_for_reservoir = function(X, reservoir_idx, weights = NULL){
			X_res = X[reservoir_idx, , drop = FALSE]
			if (is.null(dim(X_res)) || ncol(X_res) < 2L) {
				return(list(beta_hat = NA_real_, ssq_hat = NA_real_))
			}
			reduced = private$reduce_design_matrix_preserving_treatment(X_res)
			X_fit = reduced$X
			if (is.null(X_fit) || !is.finite(reduced$j_treat) || nrow(X_fit) <= ncol(X_fit)){
				return(list(beta_hat = NA_real_, ssq_hat = NA_real_))
			}
			if (!is.null(weights)) {
				mod = tryCatch(
					fast_poisson_regression_weighted_cpp(X_fit, private$y[reservoir_idx], weights = weights),
					error = function(e) NULL
				)
				if (is.null(mod) || !isTRUE(mod$converged)) return(list(beta_hat = NA_real_, ssq_hat = NA_real_))
				beta_hat = as.numeric(mod$b[reduced$j_treat])
				XtWX = mod$XtWX
				ssq_hat = tryCatch({
					inv_XtWX = solve(XtWX)
					as.numeric(inv_XtWX[reduced$j_treat, reduced$j_treat])
				}, error = function(e) NA_real_)
				if (!is.finite(beta_hat) || !is.finite(ssq_hat) || ssq_hat <= 0) return(list(beta_hat = NA_real_, ssq_hat = NA_real_))
				return(list(beta_hat = beta_hat, ssq_hat = ssq_hat))
			}
			mod = tryCatch(
				fast_poisson_regression_with_var_cpp(X_fit, private$y[reservoir_idx], j = reduced$j_treat),
				error = function(e) NULL
			)
			if (is.null(mod) || !isTRUE(mod$converged)) return(list(beta_hat = NA_real_, ssq_hat = NA_real_))
			beta_hat = as.numeric(mod$b[reduced$j_treat])
			ssq_hat = as.numeric(mod$ssq_b_j)
			if (!is.finite(beta_hat) || !is.finite(ssq_hat) || ssq_hat <= 0) return(list(beta_hat = NA_real_, ssq_hat = NA_real_))
			list(beta_hat = beta_hat, ssq_hat = ssq_hat)
		},
		# @description Compute the IVWC hurdle-Poisson asymptotic confidence interval
		#   from the combined treatment estimate and standard error; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared Wald
		#   interval semantics.
		# @param alpha The significance level (default 0.05); the interval has level 1 - alpha.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			edi_asymp_ci_from_shared_s_and_df(private, alpha)
		},
		# @description Compute the IVWC hurdle-Poisson asymptotic two-sided p-value
		#   from the combined treatment estimate and standard error; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared Wald
		#   p-value semantics.
		# @param delta The null treatment effect (default 0).
		# @return A numeric scalar two-sided p-value in \eqn{[0, 1]} for the null that the treatment effect equals \code{delta}, or \code{NA_real_} when it cannot be computed.
		#   Any finite \code{delta} is tested on the log-rate-ratio scale.
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			private$shared()
			# v1.1.0-TODO-291: the Wald statistic is (beta_hat_T - delta) / s_beta_hat_T for any delta; this used to
			# refuse a nonzero delta (an error with assertions on, a bare NA with them off).
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		}
	)
)

#' KK Hurdle Poisson IVWC Inference for Count Responses
#'
#' Inverse-variance weighted combined inference for count responses under a
#' KK matching-on-the-fly design. The matched-pair component is fit with a
#' hurdle-Poisson mixed model using pair random intercepts, and the reservoir
#' component is fit with an ordinary Poisson log-link regression. The reported
#' treatment effect is on the log-rate scale.
#'
#' \strong{Count-row guards.} The count part is learned from the rows that
#' enter its likelihood: the matched rows with a positive count. As in
#' \code{\link[EDI:InferenceCountHurdlePoisson]{InferenceCountHurdlePoisson}}, a
#' covariate aliased on those rows is dropped (the same as what
#' \code{\link[stats]{glm}} does, with one \code{edi_covariate_dropped_warning});
#' a treatment coefficient those rows do not identify gives \code{NA} (reason
#' \code{"kk_hurdle_count_treatment_unidentified"}); and when in one arm every
#' positive matched count equals 1, the treatment coefficient has no finite
#' maximum likelihood estimate, giving \code{NA} (reason
#' \code{"kk_hurdle_count_mle_not_finite"}) with one warning of class
#' \code{edi_hurdle_count_mle_not_finite_warning}. Randomization and bootstrap
#' refits apply the same rules to their own data. For this class the guards apply to the matched-pair component: when it fails
#' them the estimate is the reservoir component's alone, as for any failed
#' component, and \code{NA} only when there is no usable reservoir.
#'
#' @export
InferenceCountKKHurdlePoissonIVWC = define_inference_class(
	classname = "InferenceCountKKHurdlePoissonIVWC",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald",
		"CountKKHurdlePoissonIVWC"
	),
	public = list(
	),
	private = list(
		# Pinned from InferenceRand for the same flattened-super$ reason as
		# InferenceSurvivalKKWeibullMarginal/InferenceSurvivalCoxPHRegr; RandCI's
		# incidence-only Zhang dispatch never applies to count data.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private
	),
	metadata = list(likelihood_tier = "full"),
	overrides = list(
		public = c(
			"initialize",
			"compute_estimate",
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_rand_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
			"approximate_bootstrap_distribution_beta_hat_T_private",
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
			"get_supported_testing_types_impl",
			"compute_treatment_estimate_during_randomization_inference",
			"compute_basic_match_data",
			"compute_fast_randomization_distr",
			"shared",
			"max_abs_reasonable_coef"
		)
	)
)

#' @R6method InferenceCountKKHurdlePoissonIVWC$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

#' KK Hurdle Poisson Combined-Likelihood Inference for Count Responses
#'
#' @keywords internal
# Static leaf source (2026-08-19 migration, fix_inference_hierarchy.md
# "Full-Likelihood Estimators" / "KK And IVWC Estimators"): formerly a
# single-layer R6 leaf inheriting `InferenceParamBootstrap` and raw-splicing
# `InferenceMixinKKPassThrough$public/private`. This class's own
# `compute_score_confidence_interval`/`compute_lik_ratio_confidence_interval`/
# `compute_gradient_confidence_interval`/`compute_score_two_sided_pval`/
# `compute_lik_ratio_two_sided_pval`/`compute_gradient_two_sided_pval` are
# NOT pure delegating passthroughs (unlike the quantile-regr OneLik pair's
# `compute_estimate`) -- each computes a "design-conservative" combination of
# a design-based CI/p-value (from `shared_combined_hurdle`) and a
# "model"-based CI/p-value obtained via `super$...()` under the old R6
# ladder (reaching `InferenceAsympLik`'s generic likelihood-test dispatch,
# itself now harvested verbatim as the `LikelihoodTests` component). Since a
# flat composition has no `super$` path into a component's own method once
# the host wins that name collision (Lesson 1), the six `super$...()` calls
# are replaced with `self$..._generic()` calls against six new aliases bound
# directly from `InferenceAsympLik$public_methods$...` -- the same
# generic-`self$`-aliased-override pattern `incidence_gcomp_generic_alias_
# overrides` (inference_incidence_gcomp.R) already uses for exactly this
# problem. This class never defined `get_standard_error`/
# `get_degrees_of_freedom` itself -- inherited via the old ladder from
# `InferenceMLEorKMSummaryTable` (graceful NA-on-missing-SE degradation);
# Lesson 5 applies, so `get_standard_error` is copied in verbatim (the Wald
# component's own fallback `stop()`s on a missing SE instead).
# `approximate_bootstrap_distribution_beta_hat_T`'s
# `eval(body(InferenceMixinKKPassThrough$public$...))` restatement was
# dropped as a verified no-op (same argument as every other KK leaf this
# stretch). Registered as the `CountKKHurdlePoissonOneLikLikelihood`
# component with `dependencies = c("KKPassThrough",
# "ParametricLikelihoodBootstrap")` -- this class never composed `KKCompound`
# even pre-migration (its own `compute_basic_match_data` uses the
# `.compute_kk_basic_match_data_cached()` helper directly, and its
# `initialize` performs its own manual `has_match_structure`/`m` setup
# rather than calling `init_kk_passthrough()`, so no Lesson-1 fix is needed
# in `initialize` here -- preserved verbatim).
CountKKHurdlePoissonOneLikLikelihoodSource = list(
	public = list(
		#' @description Initialize KK hurdle-Poisson one-likelihood inference for
		#'   count responses and prepare the combined matched/reservoir likelihood.
		#'   See \code{\link[EDI:InferenceCountKKHurdlePoissonOneLik]{InferenceCountKKHurdlePoissonOneLik}}
		#'   and \code{\link[EDI:InferenceParamBootstrap]{InferenceParamBootstrap}}
		#'   for related likelihood and bootstrap methods.
		#' @param des_obj A completed \code{Design} object with count responses.
		#' @param model_formula   Optional formula for covariate adjustment.
		#' @param optimization_alg Optimizer for the native combined-likelihood fit:
		#'   \code{"lbfgs"} (L-BFGS with a strong-Wolfe line search; the default via
		#'   policy) or \code{"newton_raphson"} (damped Newton on the analytic Hessian,
		#'   finishing with L-BFGS when Newton stalls). Both end with Newton polishing
		#'   steps, so they reach the same optimum.
		#' @param verbose A flag indicating whether messages should be displayed.
		#' @param smart_cold_start_default   Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, optimization_alg = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			if (should_run_asserts()) {
				# Same KK-design guard as InferenceCountKKCondPoisson /
				# init_kk_passthrough(): this class was registry-marked inapplicable
				# to non-KK designs yet constructed fine on them (surfaced by
				# test-design-inference-introspection-audit.R, 2026-08-21), so
				# discovery and construction disagreed.
			}
			self$set_optimization_alg(optimization_alg, allow_irls = FALSE)
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
			if (private$has_match_structure) {
				# Unconditional: ensure_matching_structure_computed() is a no-op by
				# default (DesignMatching's base implementation) and only
				# DesignFixedBinaryMatch overrides it with real (lazy) work, so calling
				# it here is behavior-preserving and avoids a DesignFixedBinaryMatch
				# class-identity check (fix_design_hierarchy.md, "Class-Identity
				# Dispatch Replacement").
				des_obj$.__enclos_env__$private$ensure_matching_structure_computed()
				private$m = des_obj$.__enclos_env__$private$m
				private$compute_basic_match_data()
			}
		},
		#' @description Compute the one-likelihood hurdle-Poisson treatment-effect
		#'   estimate by fitting the combined count likelihood and caching the
		#'   treatment log-rate coefficient for related p-value and interval methods.
		#' @param estimate_only If \code{TRUE}, skip standard-error calculations.
		#' @return The treatment log-rate coefficient \eqn{\hat\beta_T} from the combined hurdle-Poisson likelihood, a numeric scalar, or \code{NA_real_} when the fit fails;
		#'   cached on the object for the other inference methods.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared_combined_hurdle(estimate_only = estimate_only)
			edi_estimate_na_explained(self, private, private$cached_values$beta_hat_T)
		},
		#' @description Recomputes the combined hurdle-Poisson estimate under
		#'   Bayesian-bootstrap weights.
		#' @param subject_or_block_weights Subject-, block-, cluster-, or matched-set
		#'   bootstrap weights.
		#' @param estimate_only If \code{TRUE}, compute only the weighted point
		#'   estimate.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = as.numeric(private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights))
			private$compute_weighted_combined_hurdle_estimate(row_weights, estimate_only = estimate_only)
		}
		# approximate_bootstrap_distribution_beta_hat_T's old eval(body(
		# InferenceMixinKKPassThrough$public$approximate_bootstrap_distribution_
		# beta_hat_T)) restatement dropped as a verified no-op (same argument
		# as every other KK leaf this stretch): the old ladder's raw-spliced
		# public list only overrode initialize/compute_estimate/compute_
		# estimate_with_bootstrap_weights/compute_asymp_*/compute_wald_*, so it
		# inherited exactly that KKPassThrough body anyway; the factory
		# declares the collision so the KKPassThrough-supplied version wins.
	),
	private = list(
		# Generic-`self$`-aliased overrides for InferenceAsympLik's (harvested
		# as the LikelihoodTests component) generic likelihood-test dispatch --
		# see this Source's header comment. Called by this class's own
		# "design-conservative" compute_score/lik_ratio/gradient_* overrides
		# below in place of the `super$...()` calls the old R6 ladder used.
		compute_score_confidence_interval_generic = InferenceAsympLik$private_methods$compute_score_confidence_interval_private,
		compute_lik_ratio_confidence_interval_generic = InferenceAsympLik$private_methods$compute_lik_ratio_confidence_interval_private,
		compute_gradient_confidence_interval_generic = InferenceAsympLik$private_methods$compute_gradient_confidence_interval_private,
		compute_score_two_sided_pval_generic = InferenceAsympLik$private_methods$compute_score_two_sided_pval_private,
		compute_lik_ratio_two_sided_pval_generic = InferenceAsympLik$private_methods$compute_lik_ratio_two_sided_pval_private,
		compute_gradient_two_sided_pval_generic = InferenceAsympLik$private_methods$compute_gradient_two_sided_pval_private,
		cached_mod = NULL,
		max_abs_reasonable_coef = 1e4,
		# Lesson 5 (see SurvivalKKRankRegrIVWCSource): this class never
		# defined get_standard_error itself -- the old ladder's
		# InferenceMLEorKMSummaryTable ancestor supplied a graceful
		# NA-on-missing-SE version (calls private$shared(), which this
		# class's own private$shared = function(...) private$shared_
		# combined_hurdle(...) alias resolves correctly), copied in verbatim
		# since the Wald component's own fallback stop()s instead.
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			se = private$cached_values$s_beta_hat_T
			if (is.null(se) || length(se) != 1L) NA_real_ else se
		},
		supports_likelihood_tests = function(){
			TRUE
		},
		supports_lik_ratio_param_bootstrap = function(){
			TRUE
		},
		# v1.0.6-TODO-225: plus "lik_ratio_bartlett_approx_design_conservative".
		get_supported_testing_types_impl = function(){
			.kk_onelik_supported_testing_types(private)
		},
		compute_basic_match_data = function(){
			private$cached_values$KKstats = .compute_kk_basic_match_data_cached(
				private_env = private,
				des_priv = private$des_obj_priv_int,
				X = private$get_X(),
				n = private$n,
				y = private$y,
				w = private$w,
				m_vec = private$m
			)
		},
		build_model_matrix = function(){
			if (ncol(as.matrix(private$get_X())) > 0){
				X = private$create_design_matrix()
				full_names = c("(Intercept)", "w", if (ncol(X) > 2L) paste0("x", seq_len(ncol(X) - 2L)) else NULL)
				colnames(X) = full_names[seq_len(ncol(X))]
			} else {
				X = cbind(1, private$w)
				colnames(X) = c("(Intercept)", "w")
			}
			as.matrix(X)
		},
		build_combined_hurdle_data = function(X_fit, j_treat){
			split = split_kk_matched_reservoir_idx(private$m, nrow(X_fit))
			m_vec = split$m_vec
			matched_idx = split$matched_idx
			reservoir_idx = split$reservoir_idx
			list(
				X_fit = X_fit,
				matched_idx = matched_idx,
				reservoir_idx = reservoir_idx,
				X_matched = X_fit[matched_idx, , drop = FALSE],
				y_matched = as.numeric(private$y[matched_idx]),
				group_id = as.integer(m_vec[matched_idx]),
				X_reservoir = X_fit[reservoir_idx, , drop = FALSE],
				y_reservoir = as.numeric(private$y[reservoir_idx]),
				j_treat = as.integer(j_treat)
			)
		},
		build_weighted_combined_hurdle_data = function(X_fit, j_treat, row_weights = NULL){
			dat = private$build_combined_hurdle_data(X_fit, j_treat)
			if (is.null(row_weights)) row_weights = rep(1, nrow(X_fit))
			row_weights = as.numeric(row_weights)
			row_weights[!is.finite(row_weights) | row_weights < 0] = 0
			dat$weights_matched = row_weights[dat$matched_idx]
			dat$weights_reservoir = row_weights[dat$reservoir_idx]
			dat
		},
		combined_hurdle_neg_loglik = function(params, dat){
			p = ncol(dat$X_fit)
			beta = as.numeric(params[seq_len(p)])
			total = 0
			total = kk_hurdle_matched_contribution(
				total, params, dat, p, get_hurdle_poisson_glmm_neg_loglik_cpp,
				get_hurdle_poisson_glmm_weighted_neg_loglik_cpp, as.numeric
			)
			if (length(dat$reservoir_idx) > 0L) {
				w_r = dat$weights_reservoir %||% rep(1, length(dat$y_reservoir))
				eta_r = as.numeric(dat$X_reservoir %*% beta)
				total = total - sum(w_r * (dat$y_reservoir * eta_r - exp(pmin(eta_r, 20)) - lgamma(dat$y_reservoir + 1)))
			}
			as.numeric(total)
		},
		combined_hurdle_score = function(params, dat){
			p = ncol(dat$X_fit)
			score = numeric(p + 1L)
			score = kk_hurdle_matched_contribution(
				score, params, dat, p, get_hurdle_poisson_glmm_score_cpp,
				get_hurdle_poisson_glmm_weighted_score_cpp, as.numeric
			)
			if (length(dat$reservoir_idx) > 0L) {
				w_r = dat$weights_reservoir %||% rep(1, length(dat$y_reservoir))
				score[seq_len(p)] = score[seq_len(p)] + as.numeric(get_poisson_regression_weighted_score_cpp(
					X = dat$X_reservoir,
					y = dat$y_reservoir,
					weights = w_r,
					beta = as.numeric(params[seq_len(p)])
				))
			}
			score
		},
		combined_hurdle_hessian = function(params, dat){
			p = ncol(dat$X_fit)
			H = matrix(0, nrow = p + 1L, ncol = p + 1L)
			H = kk_hurdle_matched_contribution(
				H, params, dat, p, get_hurdle_poisson_glmm_hessian_cpp,
				get_hurdle_poisson_glmm_weighted_hessian_cpp, as.matrix
			)
			if (length(dat$reservoir_idx) > 0L) {
				w_r = dat$weights_reservoir %||% rep(1, length(dat$y_reservoir))
				H[seq_len(p), seq_len(p)] = H[seq_len(p), seq_len(p), drop = FALSE] + as.matrix(get_poisson_regression_weighted_hessian_cpp(
					X = dat$X_reservoir,
					weights = w_r,
					beta = as.numeric(params[seq_len(p)])
				))
			}
			H
		},
		information_inverse_diagonal_entry = function(information, j){
			info = as.matrix(information)
			if (!is.matrix(info) || nrow(info) != ncol(info) || any(!is.finite(info))) return(NA_real_)
			j = as.integer(j)
			if (length(j) != 1L || !is.finite(j) || j < 1L || j > nrow(info)) return(NA_real_)
			info = (info + t(info)) / 2
			vcov = tryCatch(solve(info), error = function(e) NULL)
			if (!is.null(vcov) && all(is.finite(vcov))) {
				vcov = (vcov + t(vcov)) / 2
				val = as.numeric(vcov[j, j])
				if (is.finite(val) && val >= 0) return(val)
			}

			eig = tryCatch(eigen(info, symmetric = TRUE), error = function(e) NULL)
			if (is.null(eig) || any(!is.finite(eig$values)) || any(!is.finite(eig$vectors))) return(NA_real_)
			scale = max(abs(eig$values), 1)
			tol = scale * sqrt(.Machine$double.eps)
			if (any(eig$values < -tol)) return(NA_real_)
			pos = eig$values > tol
			if (!any(pos)) return(NA_real_)

			e_j = numeric(nrow(info))
			e_j[j] = 1
			V_pos = eig$vectors[, pos, drop = FALSE]
			resid = e_j - as.numeric(V_pos %*% crossprod(V_pos, e_j))
			if (sqrt(sum(resid^2)) > 100 * sqrt(.Machine$double.eps)) return(NA_real_)

			val = sum((eig$vectors[j, pos]^2) / eig$values[pos])
			if (is.finite(val) && val >= 0) val else NA_real_
		},
		record_combined_hurdle_fit_summary = function(fit, X_model, X_fit, fallback_used = FALSE, fallback_reason = NULL){
			model_names = colnames(X_model)
			fit_names = colnames(X_fit)
			if (is.null(model_names)) model_names = paste0("V", seq_len(ncol(X_model)))
			if (is.null(fit_names)) fit_names = paste0("V", seq_len(ncol(X_fit)))
			beta_fit = as.numeric(fit$b %||% fit$params[seq_along(fit_names)])
			if (length(beta_fit) < length(fit_names)) return(invisible(NULL))
			beta_full = rep(NA_real_, length(model_names))
			names(beta_full) = model_names
			beta_full[match(fit_names, model_names)] = beta_fit[seq_along(fit_names)]

			se_full = rep(NA_real_, length(model_names))
			names(se_full) = model_names
			vcov_fit = tryCatch({
				info = as.matrix(fit$fisher_information %||% fit$information %||% fit$observed_information)
				solve(info)
			}, error = function(e) NULL)
			se_log_sigma = NA_real_
			if (!is.null(vcov_fit) && all(is.finite(vcov_fit))) {
				diag_v = diag(vcov_fit)
				if (length(diag_v) >= length(fit_names)) {
					se_fit = sqrt(pmax(0, diag_v[seq_along(fit_names)]))
					se_full[match(fit_names, model_names)] = se_fit
				}
				if (length(diag_v) >= length(fit_names) + 1L) {
					se_log_sigma = sqrt(max(0, as.numeric(diag_v[length(fit_names) + 1L])))
				}
			}

			log_sigma = as.numeric(fit$log_sigma %||% fit$params[length(fit$params)] %||% NA_real_)[1L]
			coef_all = c(beta_full, log_sigma = log_sigma)
			se_all = c(se_full, log_sigma = se_log_sigma)
			summary_table = matrix(NA_real_, nrow = length(coef_all), ncol = 4L)
			rownames(summary_table) = names(coef_all)
			colnames(summary_table) = c("Value", "Std. Error", "z value", "Pr(>|z|)")
			summary_table[, 1L] = coef_all
			summary_table[, 2L] = se_all
			ok = is.finite(coef_all) & is.finite(se_all) & se_all > 0
			summary_table[ok, 3L] = coef_all[ok] / se_all[ok]
			summary_table[ok, 4L] = 2 * stats::pnorm(-abs(summary_table[ok, 3L]))
			private$cached_values$full_coefficients = beta_full
			private$cached_values$summary_table = summary_table
			private$cached_values$model_fit_fallback = NULL
			if (isTRUE(fallback_used)) {
				private$cached_values$model_fit_fallback = list(
					used = TRUE,
					reason = fallback_reason %||% "full_kk_hurdle_poisson_onelik_fit_failed_to_converge",
					requested_model = "full covariate-adjusted KK combined hurdle-Poisson likelihood",
					fitted_model = "treatment-only KK combined hurdle-Poisson likelihood",
					omitted_conditional = setdiff(model_names, fit_names),
					family = "KK combined hurdle-Poisson"
				)
			}
			invisible(NULL)
		},
		fit_combined_hurdle = function(dat, estimate_only = FALSE, fixed_idx = NULL, fixed_values = NULL, warm_start_params = NULL){
			p = ncol(dat$X_fit)
			n_params = p + 1L
			start = as.numeric(warm_start_params %||% private$get_fit_warm_start_for_length("params", n_params))
			if (length(start) != n_params) {
				start = rep(0, n_params)
				start[n_params] = -3
				if (length(dat$reservoir_idx) > 0L) {
					w_r_start = dat$weights_reservoir %||% rep(1, length(dat$y_reservoir))
					pois_fit = tryCatch(
						fast_poisson_regression_weighted_cpp(
							X = dat$X_reservoir,
							y = dat$y_reservoir,
							weights = w_r_start,
							optimization_alg = private$optimization_alg
						),
						error = function(e) NULL
					)
					if (!is.null(pois_fit) && length(pois_fit$b) == p && all(is.finite(pois_fit$b))) {
						start[seq_len(p)] = as.numeric(pois_fit$b)
					}
				}
				if (length(dat$matched_idx) > 0L && sum(dat$y_matched > 0, na.rm = TRUE) > p) {
					match_fit = tryCatch(
						fast_hurdle_poisson_glmm_cpp(
							X = dat$X_matched,
							y = dat$y_matched,
							group_id = dat$group_id,
							j_T = as.integer(dat$j_treat - 1L),
							estimate_only = TRUE,
							optimization_alg = private$optimization_alg
						),
						error = function(e) NULL
					)
					if (!is.null(match_fit) && isTRUE(match_fit$converged) &&
					    length(match_fit$params) == n_params && all(is.finite(match_fit$params))) {
						start = as.numeric(match_fit$params)
					}
				}
			}
			if (is.null(fixed_idx)) fixed_idx = integer(0)
			if (is.null(fixed_values)) fixed_values = numeric(0)
			free_idx = setdiff(seq_len(n_params), fixed_idx)
			# Native fit (2026-12-14): the combined matched + reservoir likelihood is
			# minimised natively (fast_kk_combined_hurdle_poisson_cpp(): the shared
			# optimizer with the class's optimization_alg, analytic gradient and
			# Hessian) instead of stats::optim(BFGS) over the R-level sum. The
			# kernel returns the neg_loglik, score and observed information
			# (Hessian of the negative log-likelihood, without the soft log_sigma
			# barrier it optimizes with) plus converged / num_iter /
			# hit_iteration_cap / gradient_norm / min_eigenvalue_information /
			# variance_boundary_hit for the solver diagnostics.
			fit = tryCatch(
				fast_kk_combined_hurdle_poisson_cpp(
					X_matched = dat$X_matched,
					y_matched = dat$y_matched,
					group_id = as.integer(dat$group_id),
					X_reservoir = dat$X_reservoir,
					y_reservoir = dat$y_reservoir,
					j_T = as.integer(dat$j_treat - 1L),
					weights_matched = dat$weights_matched,
					weights_reservoir = dat$weights_reservoir,
					start = start,
					estimate_only = estimate_only,
					optimization_alg = private$optimization_alg %||% "lbfgs",
					fixed_idx = if (length(fixed_idx) > 0L) as.integer(fixed_idx) else NULL,
					fixed_values = if (length(fixed_idx) > 0L) as.numeric(fixed_values) else NULL
				),
				error = function(e) NULL
			)
			if (is.null(fit) || length(fit$params) != n_params) return(NULL)
			fit$converged = isTRUE(fit$converged) && is.finite(fit$neg_loglik %||% NA_real_)
			# The treatment variance keeps the R-side pseudo-inverse rule (NA when the
			# treatment direction is not identified), over the caller's free set.
			fit$ssq_b_T = NA_real_
			if (!estimate_only && !is.null(fit$fisher_information)) {
				info_free = as.matrix(fit$fisher_information)[free_idx, free_idx, drop = FALSE]
				j_free = match(dat$j_treat, free_idx)
				fit$ssq_b_T = private$information_inverse_diagonal_entry(info_free, j_free)
			}
			fit
		},
		shared_combined_hurdle = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			private$cached_values$likelihood_test_context = NULL
			private$cached_values$model_fit_fallback = NULL
			private$cached_mod = NULL
			X_full = private$build_model_matrix()
			reduced = private$reduce_design_matrix_preserving_treatment(X_full)
			X_fit = reduced$X
			if (!is.null(X_fit)) colnames(X_fit) = colnames(X_full)[reduced$keep]
			if (is.null(X_fit) || !is.finite(reduced$j_treat)) {
				private$cache_nonestimable_estimate("kk_hurdle_poisson_onelik_design_unusable")
				return(invisible(NULL))
			}
			X_model = X_fit
			# v1.0.6-TODO-140 (1) / (3): the count-row guards of the other
			# zero-augmented classes, on the rows that enter the combined likelihood
			# (see kk_hurdle_count_guard()).
			split = split_kk_matched_reservoir_idx(private$m, nrow(X_fit))
			guard = kk_hurdle_count_guard(X_fit, private$y, reduced$j_treat, split$matched_idx, split$reservoir_idx,
				harden = private$harden, matched_needs_more_rows_than_coefs = TRUE)
			if (length(guard$dropped)) X_fit = guard$X
			if (!is.null(guard$reason)) {
				edi_warn_covariate_dropped_once(self, private, guard$dropped, "aliased_on_positive_rows")
				private$cache_nonestimable_estimate(guard$reason)
				if (identical(guard$reason, "kk_hurdle_count_mle_not_finite")) {
					edi_warn_hurdle_count_mle_not_finite(self, private, guard$arms, reason = guard$reason,
						kk_reservoir = length(split$reservoir_idx) > 0L)
				}
				return(invisible(NULL))
			}
			dat = private$build_combined_hurdle_data(X_fit, reduced$j_treat)
			fit = private$fit_combined_hurdle(dat, estimate_only = estimate_only)
			fallback_used = FALSE
			fallback_reason = NULL
			if ((is.null(fit) || !isTRUE(fit$converged) || length(fit$b) < dat$j_treat || !is.finite(fit$b[dat$j_treat])) &&
			    ncol(X_fit) > 2L) {
				keep = sort(unique(c(1L, reduced$j_treat)))
				if (length(keep) == 2L) {
					X_fit_fallback = X_fit[, keep, drop = FALSE]
					j_treat_fallback = match(colnames(X_fit)[reduced$j_treat], colnames(X_fit_fallback))
					if (length(j_treat_fallback) == 1L && is.finite(j_treat_fallback)) {
						dat_fallback = private$build_combined_hurdle_data(X_fit_fallback, j_treat_fallback)
						fit_fallback = private$fit_combined_hurdle(dat_fallback, estimate_only = estimate_only)
						if (!is.null(fit_fallback) && isTRUE(fit_fallback$converged) &&
						    length(fit_fallback$b) >= dat_fallback$j_treat &&
						    is.finite(fit_fallback$b[dat_fallback$j_treat])) {
							X_fit = X_fit_fallback
							dat = dat_fallback
							fit = fit_fallback
							fallback_used = TRUE
							fallback_reason = "full_kk_hurdle_poisson_onelik_fit_failed_to_converge"
						}
					}
				}
			}
			# One warning per object, so it waits until the final model is known: the treatment-only refit
			# leaves out every covariate, not just the aliased ones (v1.0.7-TODO-185: it was silent).
			if (fallback_used) {
				edi_warn_covariate_dropped_once(self, private, setdiff(colnames(X_model), colnames(X_fit)), "treatment_only_fallback")
			} else {
				edi_warn_covariate_dropped_once(self, private, guard$dropped, "aliased_on_positive_rows")
			}
			if (is.null(fit) || !isTRUE(fit$converged) || length(fit$b) < dat$j_treat || !is.finite(fit$b[dat$j_treat])) {
				private$cache_nonestimable_estimate("kk_hurdle_poisson_onelik_fit_failed")
				return(invisible(NULL))
			}
			private$cached_mod = fit
			private$cached_values$beta_hat_T = as.numeric(fit$b[dat$j_treat])
			private$cached_values$df = Inf
			private$set_fit_warm_start(as.numeric(fit$params), "params", fisher = fit$fisher_information)
			private$cached_values$likelihood_test_context = dat
			private$record_combined_hurdle_fit_summary(
				fit = fit,
				X_model = X_model,
				X_fit = X_fit,
				fallback_used = fallback_used,
				fallback_reason = fallback_reason
			)
			if (!estimate_only) {
				se = sqrt(as.numeric(fit$ssq_b_T))
				private$cached_values$s_beta_hat_T = if (is.finite(se) && se > 0 && se <= private$max_abs_reasonable_coef) se else NA_real_
				.inflate_kk_onelik_standard_error_with_jackknife(private, self)
			}
			private$clear_nonestimable_state()
			invisible(NULL)
		},
		compute_weighted_combined_hurdle_estimate = function(row_weights, estimate_only = FALSE){
			X_full = private$build_model_matrix()
			reduced = private$reduce_design_matrix_preserving_treatment(X_full)
			X_fit = reduced$X
			if (!is.null(X_fit)) colnames(X_fit) = colnames(X_full)[reduced$keep]
			if (is.null(X_fit) || !is.finite(reduced$j_treat)) {
				private$cache_nonestimable_estimate("kk_hurdle_poisson_onelik_weighted_design_unusable")
				return(NA_real_)
			}
			row_weights = as.numeric(row_weights)
			if (length(row_weights) != nrow(X_fit)) {
				private$cache_nonestimable_estimate("kk_hurdle_poisson_onelik_weighted_length_mismatch")
				return(NA_real_)
			}
			if (weights_are_effectively_constant(row_weights)) {
				return(as.numeric(self$compute_estimate(estimate_only = estimate_only))[1L])
			}
			# v1.0.6-TODO-140 (1) / (3): same guards as the full fit, on the rows with
			# positive weight.
			split = split_kk_matched_reservoir_idx(private$m, nrow(X_fit))
			guard = kk_hurdle_count_guard(X_fit, private$y, reduced$j_treat, split$matched_idx, split$reservoir_idx,
				weights = row_weights, harden = private$harden, matched_needs_more_rows_than_coefs = TRUE)
			X_fit = guard$X
			if (!is.null(guard$reason)) {
				private$cache_nonestimable_estimate(guard$reason)
				return(NA_real_)
			}
			dat = private$build_weighted_combined_hurdle_data(X_fit, reduced$j_treat, row_weights = row_weights)
			fit = private$fit_combined_hurdle(dat, estimate_only = estimate_only)
			if ((is.null(fit) || !isTRUE(fit$converged) || length(fit$b) < dat$j_treat || !is.finite(fit$b[dat$j_treat])) &&
			    ncol(X_fit) > 2L) {
				keep = sort(unique(c(1L, reduced$j_treat)))
				if (length(keep) == 2L) {
					X_fit_fallback = X_fit[, keep, drop = FALSE]
					j_treat_fallback = match(colnames(X_fit)[reduced$j_treat], colnames(X_fit_fallback))
					if (length(j_treat_fallback) == 1L && is.finite(j_treat_fallback)) {
						dat_fallback = private$build_weighted_combined_hurdle_data(X_fit_fallback, j_treat_fallback, row_weights = row_weights)
						fit_fallback = private$fit_combined_hurdle(dat_fallback, estimate_only = estimate_only)
						if (!is.null(fit_fallback) && isTRUE(fit_fallback$converged) &&
						    length(fit_fallback$b) >= dat_fallback$j_treat &&
						    is.finite(fit_fallback$b[dat_fallback$j_treat])) {
							dat = dat_fallback
							fit = fit_fallback
						}
					}
				}
			}
			if (is.null(fit) || !isTRUE(fit$converged) || length(fit$b) < dat$j_treat || !is.finite(fit$b[dat$j_treat])) {
				private$cache_nonestimable_estimate("kk_hurdle_poisson_onelik_weighted_fit_failed")
				return(NA_real_)
			}
			private$cached_mod = fit
			private$cached_values$beta_hat_T = as.numeric(fit$b[dat$j_treat])
			private$cached_values$df = Inf
			if (!estimate_only) {
				se = sqrt(as.numeric(fit$ssq_b_T))
				private$cached_values$s_beta_hat_T = if (is.finite(se) && se > 0 && se <= private$max_abs_reasonable_coef) se else NA_real_
			}
			private$clear_nonestimable_state()
			private$cached_values$beta_hat_T
		},
		shared = function(estimate_only = FALSE){
			private$shared_combined_hurdle(estimate_only = estimate_only)
		},
		simulate_under_lik_null = function(spec, delta, null_fit){
			dat        = spec$dat
			params_null = as.numeric(null_fit$params)
			p          = ncol(dat$X_fit)
			beta       = params_null[seq_len(p)]
			log_sigma  = params_null[p + 1L]
			sigma      = exp(min(log_sigma, 8))
			if (!is.finite(sigma) || sigma < 0) return(NULL)

			y_matched_sim = dat$y_matched
			if (length(dat$matched_idx) > 0L) {
				G      = max(as.integer(dat$group_id))
				u_g    = rnorm(G, 0, sigma)
				eta_m  = as.numeric(dat$X_matched %*% beta) + u_g[as.integer(dat$group_id)]
				lam_m  = exp(pmin(eta_m, 20))
				pi_pos = plogis(eta_m)
				is_pos = as.logical(rbinom(length(eta_m), 1L, pi_pos))
				y_matched_sim = integer(length(eta_m))
				for (i in which(is_pos)){
					u = runif(1, exp(-lam_m[i]), 1)
					y_matched_sim[i] = max(qpois(u, lam_m[i]), 1L)
				}
			}

			y_reservoir_sim = dat$y_reservoir
			if (length(dat$reservoir_idx) > 0L) {
				lam_r           = exp(pmin(as.numeric(dat$X_reservoir %*% beta), 20))
				y_reservoir_sim = rpois(length(lam_r), lam_r)
			}

			dat_sim             = dat
			dat_sim$y_matched   = as.numeric(y_matched_sim)
			dat_sim$y_reservoir = as.numeric(y_reservoir_sim)

			j        = spec$j
			full_res = tryCatch(
				private$fit_combined_hurdle(dat_sim, estimate_only = FALSE),
				error = function(e) NULL
			)
			if (is.null(full_res) || !isTRUE(full_res$converged)) return(NULL)
			if (length(full_res$b) < j || !is.finite(full_res$b[j])) return(NULL)
			# v1.0.6-TODO-140 (1) / (3): a simulated response whose count rows do not
			# identify the treatment coefficient, or put it at infinity, has no usable
			# estimate: the parametric-bootstrap estimate replicate reads b[j] and
			# counts NA as a failed refit; the LR replicate uses only the two nlls and
			# the null refit starts from params, so it is unchanged.
			y_sim_all = numeric(nrow(dat$X_fit))
			y_sim_all[dat$matched_idx] = dat_sim$y_matched
			y_sim_all[dat$reservoir_idx] = dat_sim$y_reservoir
			w_sim_all = NULL
			if (!is.null(dat$weights_matched) || !is.null(dat$weights_reservoir)) {
				w_sim_all = rep(1, nrow(dat$X_fit))
				if (!is.null(dat$weights_matched)) w_sim_all[dat$matched_idx] = dat$weights_matched
				if (!is.null(dat$weights_reservoir)) w_sim_all[dat$reservoir_idx] = dat$weights_reservoir
			}
			sim_guard = kk_hurdle_count_guard(dat$X_fit, y_sim_all, j, dat$matched_idx, dat$reservoir_idx,
				weights = w_sim_all, harden = FALSE, matched_needs_more_rows_than_coefs = TRUE)
			if (!is.null(sim_guard$reason)) full_res$b[j] = NA_real_
			list(
				full_fit = full_res,
				fit_null = function(d, start = NULL){
					private$fit_combined_hurdle(
						dat             = dat_sim,
						estimate_only   = FALSE,
						fixed_idx       = j,
						fixed_values    = d,
						warm_start_params = start %||% as.numeric(full_res$params)
					)
				},
				neg_loglik = function(fit){
					as.numeric(fit$neg_loglik %||% private$combined_hurdle_neg_loglik(as.numeric(fit$params), dat_sim))
				}
			)
		},
		get_likelihood_test_spec = function(){
			private$shared_combined_hurdle(estimate_only = FALSE)
			dat = private$cached_values$likelihood_test_context
			if (is.null(dat) || is.null(private$cached_mod)) return(NULL)
			j_treat = as.integer(dat$j_treat)
			list(
				dat = dat,
				j = j_treat,
				full_fit = private$cached_mod,
				fit_null = function(delta, start = NULL){
					private$fit_combined_hurdle(
						dat = dat,
						estimate_only = FALSE,
						fixed_idx = j_treat,
						fixed_values = delta,
						warm_start_params = start %||% as.numeric(private$cached_mod$params)
					)
				},
				extract_start = function(fit){
					as.numeric(fit$params)
				},
				score = function(fit){
					as.numeric(fit$score %||% private$combined_hurdle_score(as.numeric(fit$params), dat))
				},
				observed_information = function(fit){
					as.matrix(fit$observed_information %||% -private$combined_hurdle_hessian(as.numeric(fit$params), dat))
				},
				fisher_information = function(fit){
					as.matrix(fit$fisher_information %||% fit$observed_information %||% -private$combined_hurdle_hessian(as.numeric(fit$params), dat))
				},
				information = function(fit){
					as.matrix(fit$information %||% fit$fisher_information %||% fit$observed_information %||% -private$combined_hurdle_hessian(as.numeric(fit$params), dat))
				},
				neg_loglik = function(fit){
					as.numeric(fit$neg_loglik %||% private$combined_hurdle_neg_loglik(as.numeric(fit$params), dat))
				}
			)
		},
		# @description Compute the configured asymptotic confidence interval for the
		#   one-likelihood hurdle-Poisson treatment coefficient, delegating to Wald,
		#   score, likelihood-ratio, gradient, model-only Bartlett-corrected
		#   likelihood-ratio (\code{"lik_ratio_bartlett_approx"}) or
		#   design-conservative Bartlett
		#   (\code{"lik_ratio_bartlett_approx_design_conservative"}) paths; see
		#   \code{\link[EDI:InferenceCountKKHurdlePoissonOneLik]{InferenceCountKKHurdlePoissonOneLik}}.
		# @param alpha Significance level; the interval has confidence level 1 - alpha.
		# @return A named numeric vector of length 2 (the percentiles \code{alpha/2} and \code{1 - alpha/2}, in percent, as names), the interval from the procedure chosen with the call's test (\code{edi_asymp(test = )}) (Wald, score, likelihood-ratio,
		#   gradient, Bartlett-corrected likelihood-ratio, or its design-conservative variant). Both bounds are \code{NA} when that procedure's interval is unavailable.
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			kk_count_onelik_asymptotic(self, private, alpha, interval = TRUE)
		},
		# @description Computes a design-conservative score confidence interval.
		# @param alpha Significance level.
		# @return A named numeric vector of length 2 (the percentiles \code{alpha/2} and \code{1 - alpha/2}, in percent, as names): the union of the model-based score interval and the design-based Wald interval (the smaller lower bound and the larger upper bound).
		#   If only one of the two is available that one is returned; both bounds are \code{NA} when neither is.
		compute_score_confidence_interval_private = function(alpha = 0.05){
			private$shared_combined_hurdle()
			.kk_count_conservative_ci(self, private, alpha,
				private$compute_score_confidence_interval_generic(alpha = alpha), "score")
		},
		# @description Computes a design-conservative likelihood-ratio confidence interval.
		# @param alpha Significance level.
		# @return A named numeric vector of length 2 (the percentiles \code{alpha/2} and \code{1 - alpha/2}, in percent, as names): the union of the model-based likelihood-ratio interval and the design-based Wald interval (the smaller lower bound and the larger upper bound).
		#   If only one of the two is available that one is returned; both bounds are \code{NA} when neither is.
		compute_lik_ratio_confidence_interval_private = function(alpha = 0.05){
			private$shared_combined_hurdle()
			.kk_count_conservative_ci(self, private, alpha,
				private$compute_lik_ratio_confidence_interval_generic(alpha = alpha), "lik_ratio")
		},
		# @description Computes a design-conservative gradient confidence interval.
		# @param alpha Significance level.
		# @return A named numeric vector of length 2 (the percentiles \code{alpha/2} and \code{1 - alpha/2}, in percent, as names): the union of the model-based gradient interval and the design-based Wald interval (the smaller lower bound and the larger upper bound).
		#   If only one of the two is available that one is returned; both bounds are \code{NA} when neither is.
		compute_gradient_confidence_interval_private = function(alpha = 0.05){
			private$shared_combined_hurdle()
			.kk_count_conservative_ci(self, private, alpha,
				private$compute_gradient_confidence_interval_generic(alpha = alpha), "gradient")
		},
		# @description Compute the configured asymptotic two-sided p-value for the
		#   one-likelihood hurdle-Poisson treatment coefficient, delegating to the
		#   same paths as \code{compute_asymp_confidence_interval()}; see
		#   \code{\link[EDI:InferenceCountKKHurdlePoissonOneLik]{InferenceCountKKHurdlePoissonOneLik}}.
		# @param delta Null treatment effect value.
		# @return A numeric scalar two-sided p-value in \eqn{[0, 1]} from the procedure chosen with the call's test (\code{edi_asymp(test = )}),
		#   or \code{NA_real_} when that procedure's p-value is unavailable.
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			kk_count_onelik_asymptotic(self, private, delta, interval = FALSE)
		},
		# @description Computes a design-conservative score p-value.
		# @param delta Null treatment effect value.
		# @return A numeric scalar p-value in \eqn{[0, 1]}: the larger of the model-based score p-value and the design-based Wald p-value.
		#   If only one of the two is available that one is returned; \code{NA_real_} when neither is.
		compute_score_two_sided_pval_private = function(delta = 0){
			private$shared_combined_hurdle()
			.kk_count_conservative_pval(self, private, delta,
				private$compute_score_two_sided_pval_generic(delta = delta), "score")
		},
		# @description Computes a design-conservative likelihood-ratio p-value.
		# @param delta Null treatment effect value.
		# @return A numeric scalar p-value in \eqn{[0, 1]}: the larger of the model-based likelihood-ratio p-value and the design-based Wald p-value.
		#   If only one of the two is available that one is returned; \code{NA_real_} when neither is.
		compute_lik_ratio_two_sided_pval_private = function(delta = 0){
			private$shared_combined_hurdle()
			.kk_count_conservative_pval(self, private, delta,
				private$compute_lik_ratio_two_sided_pval_generic(delta = delta), "lik_ratio")
		},
		# @description Computes a design-conservative gradient p-value.
		# @param delta Null treatment effect value.
		# @return A numeric scalar p-value in \eqn{[0, 1]}: the larger of the model-based gradient p-value and the design-based Wald p-value.
		#   If only one of the two is available that one is returned; \code{NA_real_} when neither is.
		compute_gradient_two_sided_pval_private = function(delta = 0){
			private$shared_combined_hurdle()
			.kk_count_conservative_pval(self, private, delta,
				private$compute_gradient_two_sided_pval_generic(delta = delta), "gradient")
		},
		# @description Compute the Wald confidence interval for the one-likelihood
		#   hurdle-Poisson treatment coefficient. When the model standard error is
		#   unavailable the interval is \code{NA}, with the reason recorded and an
		#   \code{edi_wald_unavailable_warning}; no other procedure is substituted
		#   (call \code{compute_bootstrap_confidence_interval()} for a bootstrap
		#   interval). See \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param alpha Significance level; the interval has confidence level 1 - alpha.
		# @return A named numeric vector of length 2 (the percentiles \code{alpha/2} and \code{1 - alpha/2}, in percent, as names), the Wald interval. Both bounds are \code{NA} (reason recorded, with an \code{edi_wald_unavailable_warning}) when the model standard error is unavailable.
		compute_wald_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_confidence_interval")
			private$shared_combined_hurdle()
			if (!is.finite(private$cached_values$s_beta_hat_T) || private$cached_values$s_beta_hat_T <= 0){
				# v1.0.6-TODO-225: was a bootstrap fallback; a Wald request gets Wald or NA.
				return(edi_wald_unavailable_na(self, private, alpha = alpha))
			}
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Compute the Wald two-sided p-value for the one-likelihood
		#   hurdle-Poisson treatment coefficient: \code{NA} (reason recorded, with an
		#   \code{edi_wald_unavailable_warning}) when the model standard error is
		#   unavailable, never a bootstrap p-value. See
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param delta Null treatment effect value.
		# @return A numeric scalar Wald two-sided p-value in \eqn{[0, 1]}, or \code{NA_real_} (reason recorded, with an \code{edi_wald_unavailable_warning}) when the model standard error is unavailable.
		compute_wald_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_two_sided_pval")
			private$shared_combined_hurdle()
			if (!is.finite(private$cached_values$s_beta_hat_T) || private$cached_values$s_beta_hat_T <= 0){
				# v1.0.6-TODO-225: see compute_wald_confidence_interval().
				return(edi_wald_unavailable_na(self, private))
			}
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		}
	)
)

# Refs: DECISION-v1.1.0-TODO-300f; DECISION-v1.1.0-TODO-300v
#' KK Hurdle-Poisson Combined-Likelihood Inference for Count Responses
#'
#' Fits a two-part hurdle-Poisson model to a KK matching-on-the-fly count
#' design by maximizing a single combined likelihood over the matched pairs
#' and reservoir subjects jointly, rather than fitting matched and reservoir
#' submodels separately and combining them afterward (contrast with the
#' inverse-variance-weighted-combination sibling,
#' \code{\link[EDI:InferenceCountKKHurdlePoissonIVWC]{InferenceCountKKHurdlePoissonIVWC}}).
#'
#' @details
#' \strong{Model.} For subject \eqn{i} with count response \eqn{Y_i \ge 0}, a
#' hurdle model factors the likelihood into (1) a binary zero-vs-positive part
#' \eqn{P(Y_i = 0) = 1 - \pi_i}, \eqn{\mathrm{logit}(\pi_i) = X_i'\gamma}, and
#' (2) a zero-truncated Poisson part for the positive counts,
#' \eqn{Y_i \mid Y_i > 0 \sim \text{Poisson}_{+}(\lambda_i)},
#' \eqn{\log \lambda_i = X_i'\beta + \beta_T W_i}, where \eqn{W_i} is the
#' treatment indicator and \eqn{\beta_T} is the treatment log-rate coefficient
#' for the positive-count submodel (the estimand returned by
#' \code{compute_estimate()}). Unlike a standard hurdle model fit by maximum
#' likelihood on i.i.d. rows, this class's negative log-likelihood combines
#' the matched-pair rows and reservoir rows of a KK design into one objective
#' (see \code{private$fit_combined_hurdle()}), so the fitted \eqn{\beta_T}
#' and its curvature already reflect the design's matched/reservoir
#' structure rather than treating all subjects as exchangeable.
#'
#' \strong{Likelihood tier.} \code{likelihood_tier = "full"}: Wald, score,
#' likelihood-ratio, and gradient testing types are all available (see
#' \code{get_supported_values("asymp", "test")}). Because a hurdle-Poisson combined likelihood
#' does not by itself encode the KK design's finite-sample matched-pair
#' randomization distribution, the score/likelihood-ratio/gradient
#' confidence intervals and p-values are computed twice — once from this
#' class's design-aware asymptotic variance (the same Wald-type calculation
#' used by \code{compute_ci(procedure = edi_wald())}) and once from the
#' generic likelihood-based calculation inherited from
#' \code{\link[EDI:InferenceAsympLik]{InferenceAsympLik}} — and the wider
#' interval / larger p-value of the two is returned (see
#' \code{.conservative_kk_onelik_ci()}/\code{.conservative_kk_onelik_pval()}),
#' so the model-based test is never anti-conservative relative to the design.
#' The Bartlett-corrected likelihood-ratio test
#' (\code{edi_asymp(test = "lik_ratio_bartlett_approx")}) is not combined this
#' way: it is the model-only Bartlett-corrected test, so its interval can be
#' narrower than the design-conservative \code{"lik_ratio"} one. Its
#' design-conservative version is a separate testing type,
#' \code{edi_asymp(test = "lik_ratio_bartlett_approx_design_conservative")}: the
#' larger of the model-only Bartlett p-value and the design Wald p-value, and the
#' union of the two intervals.
#' When the model-based standard error is unavailable or non-finite (e.g. a
#' boundary/separation fit) the Wald confidence interval and p-value are
#' \code{NA}, with the reason recorded and an \code{edi_wald_unavailable_warning};
#' no other procedure is substituted. Call
#' \code{compute_ci(procedure = edi_bootstrap())} for a bootstrap interval.
#'
#' \strong{Assumptions.} Independence across matched pairs and reservoir
#' subjects conditional on covariates; correct specification of the
#' logistic hurdle and log-linear positive-count submodels; a KK
#' matching-on-the-fly design (\code{\link[EDI:DesignSeqOneByOneKK14]{DesignSeqOneByOneKK14}}
#' or subclass) supplying the matched/reservoir partition. No response
#' censoring is supported (checked at construction via
#' \code{assertNoCensoring()}).
#'
#' \strong{Count-row guards.} The count part is learned from the rows that
#' enter its likelihood: the matched rows with a positive count (when there are more of them than coefficients) and all reservoir rows. As in
#' \code{\link[EDI:InferenceCountHurdlePoisson]{InferenceCountHurdlePoisson}}, a
#' covariate aliased on those rows is dropped (the same as what
#' \code{\link[stats]{glm}} does, with one \code{edi_covariate_dropped_warning});
#' a treatment coefficient those rows do not identify gives \code{NA} (reason
#' \code{"kk_hurdle_count_treatment_unidentified"}); and when in one arm every
#' positive matched count equals 1 and every reservoir count there is 0, the treatment coefficient has no finite
#' maximum likelihood estimate, giving \code{NA} (reason
#' \code{"kk_hurdle_count_mle_not_finite"}) with one warning of class
#' \code{edi_hurdle_count_mle_not_finite_warning}. Randomization and bootstrap
#' refits apply the same rules to their own data.
#'
#' @references
#' Mullahy, J. (1986). "Specification and Testing of Some Modified Count
#' Data Models." \emph{Journal of Econometrics}, 33(3), 341-365.
#' \doi{10.1016/0304-4076(86)90002-3}. (Mullahy1986 in \code{REFERENCES.md}.)
#'
#' @seealso Analogous Python API for hurdle/zero-truncated count models:
#'   \href{https://www.statsmodels.org/stable/discretemod.html}{statsmodels
#'   discrete models} (\code{HurdleCountModel}).
#'   \href{https://en.wikipedia.org/wiki/Poisson_regression}{Poisson
#'   regression} (orientation).
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 20, response_type = 'count')
#' for (i in 1:20) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rpois(20, 2))
#' inf = InferenceCountKKHurdlePoissonOneLik$new(seq_des)
#' inf$compute_estimate()
#' }
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed, on the design's pairs, each reservoir
#' unit its own group). The null fit does not depend on the assignment, so it
#' serves every redraw and each redraw is a dot product; the test is exact under
#' the sharp null of no effect. Opt-in (the default statistic is unchanged).
#' At \code{delta != 0} it tests the rounded log shift \eqn{Y_i(1) = \mathrm{round}(Y_i(0) e^{\delta})}
#', the one the default randomization CI inverts: the null fit is refit on the
#' imputed control counts (\eqn{\mathrm{round}(Y_i e^{-\delta})} for treated units). This null is
#' \strong{approximate}: rounding is not invertible and zero counts never move under a multiplicative shift, so
#' with many zeros it is a poor model of a rate change. Transformed responses are refused.
#' Here the null fit is the class's count likelihood with \eqn{\beta_T = 0}
#' (the zero-truncated Poisson GLMM on the positive matched counts plus Poisson
#' reservoir rows; the hurdle part does not enter the reported estimand):
#' \eqn{r_i} is a positive matched count's posterior-mean truncated-Poisson
#' score, a reservoir unit's Poisson residual, and 0 for a matched zero.
#' The null fit is computed in C++ (the package's own kernels) and polished to a stationary point; when it is not
#' available the p-value is \code{NA} (reason \code{rand_score_null_fit_unavailable}).
#' Exact on designs whose redraws keep the observed pairs (KK14, and KK21 /
#' KK21stepwise with \code{condition_on_ws_for_rand_tests = TRUE}, which is
#' approximate for KK21stepwise exactly as the default statistic is). On a KK21
#' replay design (\code{condition_on_ws_for_rand_tests = FALSE}) it is exact at
#' \code{delta = 0}: KK21's pairs depend on the responses, the covariates and the
#' matching cutoff's own random draws, never on the assignment, so scores built on
#' the observed pairs serve every replayed assignment (the replays' own pairings are
#' ignored); there \code{delta != 0} and the score CI are refused. KK21stepwise
#' replay designs are refused (their weights regress on \code{w}, so their pairs
#' depend on the assignment).
#'
#' \strong{Score CI: refused.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))} raises
#' \code{edi_unsupported_procedure_error} (reason \code{rand_score_ci_hurdle_not_supported}): under the rounded log
#' shift the count-part score interval undercovered (0.917 at moderate means) and often ran to the search radius on
#' zero-heavy data. The score p-value is still offered; for an interval use the default
#' randomization statistic or another procedure.
#' @eval rd_small_sample_section("InferenceCountKKHurdlePoissonOneLik")
#' @export
# Migrated 2026-08-19 (fix_inference_hierarchy.md "Full-Likelihood
# Estimators" / "KK And IVWC Estimators"): see
# CountKKHurdlePoissonOneLikLikelihoodSource above.
InferenceCountKKHurdlePoissonOneLik = define_inference_class(
	classname = "InferenceCountKKHurdlePoissonOneLik",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"CountKKHurdlePoissonOneLikLikelihood"
	),
	public = list(
	),
	private = list(
		# Pinned from InferenceRand -- same flattened-super$ rationale as every
		# other survival/count/continuous KK migration this stretch.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-9): the score randomization statistic's null
		# scores, the class's count likelihood (zero-truncated Poisson GLMM on the positive matched counts plus Poisson
		# reservoir rows) with beta_T = 0 (kk_hurdle_onelik_rand_score_residuals()).
		rand_score_residuals = function(delta = 0) rand_score_at_delta(self, private, "kk_hurdle_onelik", function() kk_hurdle_onelik_rand_score_residuals(private), delta),
		# v1.1.0-TODO-294 plan TODO-6: edi_wald(se = "CR0" / "CR1"): the pair-clustered score sandwich of the class's
		# likelihood (.kk_count_cluster_sandwich_parts()); no hat matrix, so CR0 / CR1 only.
		wald_cluster_parts = function(){
			private$shared(estimate_only = FALSE)
			.kk_count_cluster_sandwich_parts(private, self)
		}
	),
	metadata = list(likelihood_tier = "full"),
	overrides = list(
		public = c(
			"initialize",
			"compute_estimate",
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"check_testing_type_private",
			"compute_rand_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"compute_score_confidence_interval_private",
			"compute_lik_ratio_confidence_interval_private",
			"compute_gradient_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
			"compute_score_two_sided_pval_private",
			"compute_lik_ratio_two_sided_pval_private",
			"compute_gradient_two_sided_pval_private",
			"compute_wald_confidence_interval_private",
			"compute_wald_two_sided_pval_private",
			"get_supported_testing_types_private",
			"approximate_bootstrap_distribution_beta_hat_T_private",
			"compute_gradient_two_sided_pval_generic",
			"compute_lik_ratio_two_sided_pval_generic",
			"compute_score_two_sided_pval_generic",
			"compute_gradient_confidence_interval_generic",
			"compute_lik_ratio_confidence_interval_generic",
			"compute_score_confidence_interval_generic",
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
			"get_supported_testing_types_impl",
			"compute_treatment_estimate_during_randomization_inference",
			"compute_basic_match_data",
			"get_standard_error",
			"supports_likelihood_tests",
			"supports_lik_ratio_param_bootstrap",
			"supports_information_preference",
			"supports_observed_information",
			"get_supported_information_preferences_impl",
			"supports_bartlett_likelihood_ratio_approx",
			"get_bartlett_factor_approx",
			"get_likelihood_test_spec",
			"simulate_under_lik_null"
		)
	)
)

#' @R6method InferenceCountKKHurdlePoissonOneLik$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

#' Conditional-Poisson Inference for KK Designs with Combined Likelihood
#' @keywords internal
# Static leaf source (2026-08-19 migration, fix_inference_hierarchy.md
# "Full-Likelihood Estimators" / "KK And IVWC Estimators"): same shape and
# same generic-`self$`-aliased-override fix as
# `CountKKHurdlePoissonOneLikLikelihoodSource` above (see that Source's
# header comment for the full rationale) -- formerly a single-layer R6 leaf
# raw-splicing `InferenceMixinKKPassThrough$public/private` onto
# `InferenceParamBootstrap`, with six `compute_score/lik_ratio/gradient_*`
# overrides computing a "design-adjusted" combination via `super$...()` into
# the generic likelihood-test dispatch. Unlike HurdlePoisson OneLik, this
# class's `initialize` DID already call `private$init_kk_passthrough(des_obj)`
# explicitly (preserved verbatim -- no Lesson-1 fix needed since it was
# already correct). Lesson 5 applies (`get_standard_error` copied in
# verbatim: never defined itself, relying on
# `InferenceMLEorKMSummaryTable`'s graceful version via the old ladder).
# `approximate_bootstrap_distribution_beta_hat_T`'s `eval(body(...))`
# restatement dropped as a verified no-op. Registered as
# `CountKKCondPoissonOneLikLikelihood` (`dependencies = c("KKPassThrough",
# "ParametricLikelihoodBootstrap")` -- no `KKCompound`, same reasoning as
# HurdlePoisson OneLik).
CountKKCondPoissonOneLikLikelihoodSource = list(
	public = list(
		#' @description Initialize conditional-Poisson one-likelihood inference for
		#'   KK count designs and prepare the combined likelihood used by
		#'   \code{\link[EDI:InferenceCountKKCondPoissonOneLik]{InferenceCountKKCondPoissonOneLik}}.
		#' @param des_obj A completed \code{Design} object with count responses.
		#' @param model_formula Optional formula for covariate adjustment.
		#' @param verbose A flag indicating whether messages should be displayed.
		#' @param smart_cold_start_default Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
			private$init_kk_passthrough(des_obj)
		},
		#' @description Compute the conditional-Poisson one-likelihood treatment
		#'   estimate by fitting the combined matched/reservoir likelihood and caching
		#'   the treatment log-rate coefficient for related likelihood-test methods.
		#' @param estimate_only Whether to skip standard-error calculations.
		#' @return The treatment log-rate coefficient \eqn{\hat\beta_T} from the combined conditional-Poisson likelihood, a numeric scalar, or \code{NA_real_} when the fit fails;
		#'   cached on the object for the other inference methods.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared_combined_cpoisson(estimate_only = estimate_only)
			edi_estimate_na_explained(self, private, private$cached_values$beta_hat_T)
		},
		#' @description Recomputes the combined conditional-Poisson estimate under
		#'   Bayesian-bootstrap weights.
		#' @param subject_or_block_weights Subject-, block-, cluster-, or matched-set
		#'   bootstrap weights.
		#' @param estimate_only If \code{TRUE}, compute only the weighted point
		#'   estimate.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = as.numeric(private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights))
			if (weights_are_effectively_constant(row_weights)) {
				beta_hat_T = as.numeric(self$compute_estimate(estimate_only = TRUE))[1L]
				if (is.finite(beta_hat_T)) {
					private$cached_values$beta_hat_T = beta_hat_T
					private$cached_values$s_beta_hat_T = NA_real_
					return(private$cached_values$beta_hat_T)
				}
			}
			private$cached_values$beta_hat_T = private$compute_weighted_combined_estimate(row_weights)
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$beta_hat_T
		}
		# approximate_bootstrap_distribution_beta_hat_T's old eval(body(...))
		# restatement dropped as a verified no-op (same argument as
		# CountKKHurdlePoissonOneLikLikelihoodSource above).
	),
	private = list(
		# Generic-`self$`-aliased overrides -- see this Source's header
		# comment (same pattern as CountKKHurdlePoissonOneLikLikelihoodSource).
		compute_score_confidence_interval_generic = InferenceAsympLik$private_methods$compute_score_confidence_interval_private,
		compute_lik_ratio_confidence_interval_generic = InferenceAsympLik$private_methods$compute_lik_ratio_confidence_interval_private,
		compute_gradient_confidence_interval_generic = InferenceAsympLik$private_methods$compute_gradient_confidence_interval_private,
		compute_score_two_sided_pval_generic = InferenceAsympLik$private_methods$compute_score_two_sided_pval_private,
		compute_lik_ratio_two_sided_pval_generic = InferenceAsympLik$private_methods$compute_lik_ratio_two_sided_pval_private,
		compute_gradient_two_sided_pval_generic = InferenceAsympLik$private_methods$compute_gradient_two_sided_pval_private,
		cached_mod = NULL,
		max_abs_reasonable_coef = 1e4,
		# Lesson 5 (see CountKKHurdlePoissonOneLikLikelihoodSource): this
		# class never defined get_standard_error itself.
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			se = private$cached_values$s_beta_hat_T
			if (is.null(se) || length(se) != 1L) NA_real_ else se
		},
		supports_lik_ratio_param_bootstrap = function(){
			TRUE
		},
		# v1.0.6-TODO-225: plus "lik_ratio_bartlett_approx_design_conservative".
		get_supported_testing_types_impl = function(){
			.kk_onelik_supported_testing_types(private)
		},
		compute_basic_match_data = function(){
			# The conditional likelihood uses treated-minus-control covariates.
			# A draw can reverse that orientation even when it preserves pair IDs.
			private$cached_values$KKstats = .compute_kk_basic_match_data(
				as.matrix(private$get_X()), private$n, private$y, private$w, private$m
			)
		},
		build_model_matrix = function(){
			if (ncol(as.matrix(private$get_X())) > 0){
				X = private$create_design_matrix()
				full_names = c("(Intercept)", "w", if (ncol(X) > 2L) paste0("x", seq_len(ncol(X) - 2L)) else NULL)
				colnames(X) = full_names[seq_len(ncol(X))]
			} else {
				X = cbind(1, private$w)
				colnames(X) = c("(Intercept)", "w")
			}
			as.matrix(X)
		},
		build_combined_cpoisson_data = function(X_fit, j_treat){
			m_vec = private$m
			if (is.null(m_vec)) m_vec = rep(NA_integer_, nrow(X_fit))
			m_vec = as.integer(m_vec)
			m_vec[is.na(m_vec)] = 0L
			j_treat = as.integer(j_treat)
			cov_cols = setdiff(seq_len(ncol(X_fit)), c(1L, j_treat))
			pair_ids = sort(unique(m_vec[m_vec > 0L]))
			n_max = length(pair_ids)
			yT = numeric(n_max)
			nk = numeric(n_max)
			Xdiff_rows = if (length(cov_cols) > 0L) vector("list", n_max) else NULL
			pair_rows = vector("list", n_max)
			keep_pair = 0L
			for (pid in pair_ids){
				rows = which(m_vec == pid)
				if (length(rows) != 2L) next
				t_row = rows[private$w[rows] == 1]
				c_row = rows[private$w[rows] == 0]
				if (length(t_row) != 1L || length(c_row) != 1L) next
				keep_pair = keep_pair + 1L
				pair_rows[[keep_pair]] = c(t_row, c_row)
				yT[keep_pair] = as.numeric(private$y[t_row])
				nk[keep_pair] = as.numeric(private$y[t_row] + private$y[c_row])
				if (length(cov_cols) > 0L) {
					Xdiff_rows[[keep_pair]] = as.numeric(X_fit[t_row, cov_cols] - X_fit[c_row, cov_cols])
				}
			}
			if (keep_pair < n_max) {
				yT = yT[seq_len(keep_pair)]
				nk = nk[seq_len(keep_pair)]
				pair_rows = pair_rows[seq_len(keep_pair)]
				if (!is.null(Xdiff_rows)) Xdiff_rows = Xdiff_rows[seq_len(keep_pair)]
			}
			Xdiff = if (length(cov_cols) > 0L && keep_pair > 0L) {
				matrix(unlist(Xdiff_rows), nrow = keep_pair, ncol = length(cov_cols), byrow = TRUE)
			} else {
				matrix(numeric(0), nrow = 0L, ncol = length(cov_cols))
			}
			reservoir_idx = which(m_vec <= 0L)
			X_res = if (length(cov_cols) > 0L) X_fit[reservoir_idx, cov_cols, drop = FALSE] else matrix(nrow = length(reservoir_idx), ncol = 0L)
			list(
				yT_v = as.numeric(yT),
				n_k_v = as.numeric(nk),
				X_diff_v = as.matrix(Xdiff),
				y_r = as.numeric(private$y[reservoir_idx]),
				w_r = as.numeric(private$w[reservoir_idx]),
				X_r = as.matrix(X_res),
				j_treat = 2L,
				pair_rows = pair_rows,
				reservoir_idx = reservoir_idx
			)
		},
		set_failed_combined_cache = function(){
			private$cached_values$beta_hat_T = NA_real_
			private$cached_values$s_beta_hat_T = NA_real_
			private$cache_nonestimable_estimate("kk_cpoisson_onelik_fit_failed")
		},
		reduce_combined_covariates = function(X_diff, X_r, w_r){
			n_p = nrow(as.matrix(X_diff))
			n_r = length(w_r)
			p = ncol(as.matrix(X_diff))
			pairs_part = if (n_p > 0L) {
				cbind(Intercept = rep(0, n_p), treatment = rep(1, n_p), as.matrix(X_diff))
			} else {
				matrix(0, nrow = 0, ncol = p + 2L)
			}
			reservoir_part = if (n_r > 0L) {
				cbind(Intercept = rep(1, n_r), treatment = w_r, as.matrix(X_r))
			} else {
				matrix(0, nrow = 0, ncol = p + 2L)
			}
			X_stack = rbind(pairs_part, reservoir_part)
			if (nrow(X_stack) == 0L) return(integer(0))
			# v1.0.7-TODO-251: shared kernel, intercept and treatment required.
			reduced = edi_reduce_preserve_cols(X_stack, c(1L, 2L), treatment_col = 2L, self = self, private = private)
			if (isTRUE(reduced$rank_deficient)){
				keep = sort(unique(c(1L, 2L, reduced$keep)))
				return(keep[keep > 2L] - 2L)
			}
			seq_len(p)
		},
		fit_combined_cpoisson = function(dat, estimate_only = FALSE, fixed_idx = NULL, fixed_values = NULL, warm_start_params = NULL){
			n_params = ncol(dat$X_diff_v) + 2L
			warm_fisher = private$get_fit_warm_start_fisher(n_params)
			tryCatch(
				fast_cpoisson_combined_with_var_cpp(
					yT_v = dat$yT_v,
					n_k_v = dat$n_k_v,
					X_diff_v = dat$X_diff_v,
					y_r = dat$y_r,
					w_r = dat$w_r,
					X_r = dat$X_r,
					fixed_idx = fixed_idx,
					fixed_values = fixed_values,
					warm_start_params = warm_start_params %||% private$get_fit_warm_start_for_length("params", n_params),
					warm_start_fisher_info = warm_fisher
				),
				error = function(e) NULL
			)
		},
		try_combined_fit = function(estimate_only, yT_v, n_k_v, X_diff_v, y_r_v, w_r_v, X_r_v){
			n_params = ncol(X_diff_v) + 2L
			warm_params = private$get_fit_warm_start_for_length("params", n_params)
			warm_fisher = private$get_fit_warm_start_fisher(n_params)
			fit = function(params, fisher) tryCatch(
				fast_cpoisson_combined_with_var_cpp(
					yT_v = as.numeric(yT_v),
					n_k_v = as.numeric(n_k_v),
					X_diff_v = as.matrix(X_diff_v),
					y_r = as.numeric(y_r_v),
					w_r = as.numeric(w_r_v),
					X_r = as.matrix(X_r_v),
					warm_start_params = params,
					warm_start_fisher_info = fisher
				),
				error = function(e) {
					if (is_edi_control_condition(e)) stop(e)
					NULL
				}
			)
			usable = function(mod) {
				isTRUE(mod$converged) && length(mod$b) == n_params && all(is.finite(mod$b)) &&
					isTRUE(is.finite(mod$neg_loglik)) &&
					(estimate_only || isTRUE(is.finite(mod$ssq_b_j) && mod$ssq_b_j > 0))
			}
			mod = fit(warm_params, warm_fisher)
			# A Newton step from the observed fit can diverge under a new assignment.
			# Retry the same joint likelihood before considering the existing fallbacks.
			if (!usable(mod) && (!is.null(warm_params) || !is.null(warm_fisher))) {
				mod = fit(NULL, NULL)
			}
			if (!usable(mod)) return(FALSE)
			private$cached_mod = mod
			private$set_fit_warm_start(as.numeric(mod$params), "params", fisher = mod$fisher_information)
			private$cached_values$likelihood_test_context = list(
				yT_v = as.numeric(yT_v),
				n_k_v = as.numeric(n_k_v),
				X_diff_v = as.matrix(X_diff_v),
				y_r = as.numeric(y_r_v),
				w_r = as.numeric(w_r_v),
				X_r = as.matrix(X_r_v),
				j_treat = 2L
			)
			private$cached_values$beta_hat_T = as.numeric(mod$b[2L])
			if (!estimate_only) private$cached_values$s_beta_hat_T = sqrt(as.numeric(mod$ssq_b_j))
			private$cached_values$df = NA_real_
			TRUE
		},
		try_pairs_only = function(estimate_only, yT_v, n_k_v, X_diff_v){
			if (length(yT_v) == 0L) return(FALSE)
			if (all(yT_v == 0) || all(yT_v == n_k_v)) {
				private$cache_nonestimable_estimate("kk_cpoisson_onelik_pairs_one_arm_has_no_counts")
				return(FALSE)
			}
			y_prop = yT_v / n_k_v
			X = if (ncol(X_diff_v) > 0L) cbind(1, X_diff_v) else matrix(1, nrow = length(yT_v), ncol = 1L)
			mod = tryCatch(
				fast_logistic_regression_weighted_cpp(X = X, y = y_prop, weights = n_k_v),
				error = function(e) {
					if (is_edi_control_condition(e)) stop(e)
					NULL
				}
			)
			# Near separation can leave finite coefficients and a small gradient while the
			# pair likelihood supplies almost no information in a treatment direction.
			classification = edi_classify_fit(mod, j_treat = 1L,
				policy = edi_fit_usability_policy(conditioning = "correlation"), optimizer = "irls")
			if (!classification$usable) {
				private$cache_nonestimable_estimate(paste0("kk_cpoisson_onelik_pairs_", classification$reason))
				return(FALSE)
			}
			se = NA_real_
			if (!estimate_only && all(is.finite(mod$b))) {
				prob = plogis(drop(X %*% mod$b))
				information = crossprod(X, X * (n_k_v * prob * (1 - prob)))
				var_treat = tryCatch(chol2inv(chol(information))[1L, 1L], error = function(e) {
					if (is_edi_control_condition(e)) stop(e)
					NA_real_
				})
				if (is.finite(var_treat) && var_treat > 0) se = sqrt(var_treat)
			}
			private$cached_values$beta_hat_T = as.numeric(mod$b[1L])
			private$cached_values$s_beta_hat_T = se
			private$cached_values$df = NA_real_
			private$cached_values$likelihood_test_context = list(
				fallback = "pairs_only", Z = X, y = as.numeric(yT_v), size = as.numeric(n_k_v), j_treat = 1L,
				beta = as.numeric(mod$b)  # v1.2.0-TODO-269: for the CR3 SE floor
			)
			TRUE
		},
		try_reservoir_only = function(estimate_only, y_r_v, w_r_v, X_r_v){
			if (length(y_r_v) == 0L) return(FALSE)
			X_full = if (ncol(X_r_v) > 0L) cbind(1, w_r_v, X_r_v) else cbind(1, w_r_v)
			X_fit = X_full
			j_treat = 2L
			if (ncol(X_full) > 2L){
				# v1.0.7-TODO-251: shared kernel, intercept and treatment required.
				reduced = edi_reduce_preserve_cols(X_full, c(1L, 2L), treatment_col = 2L, self = self, private = private)
				if (isTRUE(reduced$rank_deficient)){
					keep = sort(unique(c(2L, reduced$keep)))
					X_fit = X_full[, keep, drop = FALSE]
					j_match = which(colnames(X_fit) == "w_r_v")
					if (length(j_match) > 0L) j_treat = j_match[1L]
				}
			}
			mod = tryCatch(
				fast_poisson_regression_with_var_cpp(X = X_fit, y = as.numeric(y_r_v), j = as.integer(j_treat)),
				error = function(e) NULL
			)
			if (is.null(mod) || length(mod$b) < j_treat || !is.finite(mod$b[j_treat])) return(FALSE)
			if (!estimate_only) {
				ssq = mod$ssq_b_j
				if (is.null(ssq) || !is.finite(ssq) || ssq < 0) return(FALSE)
			}
			private$cached_values$beta_hat_T = as.numeric(mod$b[j_treat])
			if (!estimate_only) private$cached_values$s_beta_hat_T = sqrt(as.numeric(mod$ssq_b_j))
			private$cached_values$df = NA_real_
			private$cached_values$likelihood_test_context = list(
				fallback = "reservoir_only", Z = as.matrix(X_fit), y = as.numeric(y_r_v), size = NULL, j_treat = as.integer(j_treat),
				beta = as.numeric(mod$b)  # v1.2.0-TODO-269: for the CR3 SE floor
			)
			TRUE
		},
		# Bayesian-bootstrap refit of the combined likelihood. Each pair record is weighted by the mean of
		# its two rows' weights and each reservoir row by its own weight; the weighted objective is minimised
		# natively (fast_cpoisson_combined_with_var_cpp(weights = ...): EDI's shared optimizer, damped Newton
		# on the weighted Fisher information then L-BFGS) instead of stats::optim(BFGS) over R-level
		# likelihood and score closures. A failed or non-converged native fit is nonestimable; no other
		# engine is tried.
		compute_weighted_combined_estimate = function(row_weights){
			row_weights = as.numeric(row_weights)
			row_weights[!is.finite(row_weights) | row_weights < 0] = 0
			if (!any(row_weights > 0)) {
				private$cache_nonestimable_estimate("kk_cpoisson_weighted_no_positive_weights")
				return(NA_real_)
			}
			# The estimate depends only on relative weights; normalising keeps the
			# absolute gradient tolerance on the same scale for every draw.
			row_weights = row_weights / max(row_weights)
			X_full = private$build_model_matrix()
			reduced = private$reduce_design_matrix_preserving_treatment(X_full)
			X_fit = reduced$X
			if (!is.null(X_fit)) colnames(X_fit) = colnames(X_full)[reduced$keep]
			if (is.null(X_fit) || !is.finite(reduced$j_treat)) {
				private$cache_nonestimable_estimate("kk_cpoisson_weighted_design_unusable")
				return(NA_real_)
			}
			dat = private$build_combined_cpoisson_data(X_fit, reduced$j_treat)
			pair_weights = if (length(dat$pair_rows) > 0L) vapply(dat$pair_rows, function(rows) mean(row_weights[rows]), numeric(1)) else numeric(0)
			reservoir_weights = as.numeric(row_weights[dat$reservoir_idx])
			n_params = ncol(dat$X_diff_v) + 2L
			start = private$get_fit_warm_start_for_length("params", n_params)
			if (length(start) != n_params) {
				full_fit = private$fit_combined_cpoisson(dat, estimate_only = TRUE)
				start = if (!is.null(full_fit) && length(full_fit$params) == n_params && all(is.finite(full_fit$params))) as.numeric(full_fit$params) else NULL
			}
			fit = tryCatch(
				fast_cpoisson_combined_with_var_cpp(
					yT_v_r = as.numeric(dat$yT_v),
					n_k_v_r = as.numeric(dat$n_k_v),
					X_diff_v_r = as.matrix(dat$X_diff_v),
					y_r_r = as.numeric(dat$y_r),
					w_r_r = as.numeric(dat$w_r),
					X_r_r = as.matrix(dat$X_r),
					maxit = 300L,
					warm_start_params = start,
					estimate_only = TRUE,
					weights = c(pair_weights, reservoir_weights)
				),
				error = function(e) {
					if (is_edi_control_condition(e)) stop(e)
					NULL
				}
			)
			if (is.null(fit) || !isTRUE(fit$converged) || length(fit$params) != n_params || !is.finite(fit$params[2L])) {
				private$cache_nonestimable_estimate("kk_cpoisson_weighted_fit_failed")
				return(NA_real_)
			}
			private$set_fit_warm_start(as.numeric(fit$params), "params")
			private$clear_nonestimable_state()
			as.numeric(fit$params[2L])
		},
		supports_likelihood_tests = function(){
			TRUE
		},
		shared_combined_cpoisson = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			private$cached_values$likelihood_test_context = NULL
			private$cached_mod = NULL
			if (is.null(private$cached_values$KKstats)){
				private$compute_basic_match_data()
				private$cached_values$combined_cov_keep = NULL
			}
			KKstats = private$cached_values$KKstats
			m = KKstats$m
			nRT = KKstats$nRT
			nRC = KKstats$nRC
			p = if (is.null(private$get_X())) 0L else ncol(as.matrix(private$get_X()))
			has_reservoir = nRT > 0 && nRC > 0
			yT_v = numeric(0)
			n_k_v = numeric(0)
			X_diff_v = matrix(nrow = 0L, ncol = p)
			if (m > 0){
				yT = KKstats$yTs_matched
				yC = KKstats$yCs_matched
				n_k = yT + yC
				valid = which(n_k > 0)
				if (length(valid) > 0L){
					yT_v = yT[valid]
					n_k_v = n_k[valid]
					X_diff_v = if (p > 0L) as.matrix(KKstats$X_matched_diffs_full[valid, , drop = FALSE]) else
						matrix(nrow = length(valid), ncol = 0L)
				}
			}
			has_pairs = length(yT_v) > 0L
			y_r_v = numeric(0)
			w_r_v = numeric(0)
			X_r_v = matrix(nrow = 0L, ncol = p)
			if (has_reservoir){
				y_r_v = KKstats$y_reservoir
				w_r_v = KKstats$w_reservoir
				X_r_v = if (p > 0L) as.matrix(KKstats$X_reservoir) else matrix(nrow = length(w_r_v), ncol = 0L)
			}
			if (!has_pairs && !has_reservoir){
				private$set_failed_combined_cache()
				return(invisible(NULL))
			}
			if (p > 0L && is.null(private$cached_values$combined_cov_keep)){
				private$cached_values$combined_cov_keep = private$reduce_combined_covariates(X_diff_v, X_r_v, w_r_v)
			}
			if (p > 0L){
				keep = private$cached_values$combined_cov_keep
				if (length(keep) > 0L){
					X_diff_v = X_diff_v[, keep, drop = FALSE]
					X_r_v = X_r_v[, keep, drop = FALSE]
				} else {
					X_diff_v = matrix(nrow = nrow(X_diff_v), ncol = 0L)
					X_r_v = matrix(nrow = nrow(X_r_v), ncol = 0L)
				}
			}
			# v1.1.0-TODO-321: with both pairs and reservoir the model is the combined likelihood. When that fit
			# fails the estimate is nonestimable; it is no longer refit on only the pairs or only the reservoir
			# (a smaller model that silently dropped data). The pairs-only and reservoir-only fits remain the
			# model itself when the other half is absent.
			success = if (has_pairs && has_reservoir) {
				private$try_combined_fit(estimate_only, yT_v, n_k_v, X_diff_v, y_r_v, w_r_v, X_r_v)
			} else if (has_pairs) {
				private$try_pairs_only(estimate_only, yT_v, n_k_v, X_diff_v)
			} else {
				private$try_reservoir_only(estimate_only, y_r_v, w_r_v, X_r_v)
			}
			if (success) {
				private$clear_nonestimable_state()
			} else if (has_pairs && has_reservoir) {
				private$cached_values$beta_hat_T = NA_real_
				private$cached_values$s_beta_hat_T = NA_real_
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_cpoisson_onelik_combined_fit_failed")
			} else if (!has_pairs) {
				private$set_failed_combined_cache()
			}
			if (!estimate_only) {
				.inflate_kk_onelik_standard_error_with_jackknife(private, self)
			}
			invisible(NULL)
		},
		shared = function(estimate_only = FALSE){
			private$shared_combined_cpoisson(estimate_only = estimate_only)
		},
		simulate_under_lik_null = function(spec, delta, null_fit){
			dat         = spec$dat
			if (is.null(dat)) return(NULL)  # pairs-only / reservoir-only fallback spec: no combined simulator
			params_null = as.numeric(null_fit$params %||% null_fit$b)
			p           = ncol(dat$X_diff_v)
			beta_0      = params_null[1L]
			beta_T      = params_null[2L]
			beta_x      = if (p > 0L) params_null[seq.int(3L, p + 2L)] else numeric(0)
			j           = spec$j

			yT_sim = dat$yT_v
			if (length(dat$yT_v) > 0L) {
				eta_pair = beta_T + if (p > 0L) as.numeric(dat$X_diff_v %*% beta_x) else 0
				prob     = plogis(eta_pair)
				yT_sim   = as.numeric(rbinom(length(dat$n_k_v), as.integer(dat$n_k_v), prob))
			}

			y_r_sim = dat$y_r
			if (length(dat$y_r) > 0L) {
				eta_r   = beta_0 + beta_T * dat$w_r + if (p > 0L) as.numeric(dat$X_r %*% beta_x) else 0
				y_r_sim = as.numeric(rpois(length(dat$y_r), exp(pmin(eta_r, 20))))
			}

			dat_sim       = dat
			dat_sim$yT_v  = yT_sim
			dat_sim$y_r   = y_r_sim

			full_res = tryCatch(
				private$fit_combined_cpoisson(dat_sim, estimate_only = FALSE),
				error = function(e) NULL
			)
			if (is.null(full_res) || length(full_res$b) < 2L || !is.finite(full_res$b[2L])) return(NULL)
			list(
				full_fit = full_res,
				fit_null = function(d, start = NULL){
					private$fit_combined_cpoisson(
						dat           = dat_sim,
						estimate_only = FALSE,
						fixed_idx     = j,
						fixed_values  = d,
						warm_start_params = start %||% as.numeric(full_res$params)
					)
				},
				neg_loglik = function(fit){
					as.numeric(fit$neg_loglik)
				}
			)
		},
		get_likelihood_test_spec = function(){
			private$shared_combined_cpoisson(estimate_only = FALSE)
			dat = private$cached_values$likelihood_test_context
			if (!is.null(dat) && !is.null(dat$fallback)) return(kk_cpoisson_glm_fallback_spec(dat))
			if (is.null(dat) || is.null(private$cached_mod)) return(NULL)
			list(
				dat = dat,
				j = as.integer(dat$j_treat),
				full_fit = private$cached_mod,
				fit_null = function(delta, start = NULL){
					private$fit_combined_cpoisson(
						dat = dat,
						estimate_only = FALSE,
						fixed_idx = dat$j_treat,
						fixed_values = delta,
						warm_start_params = start
					)
				},
				extract_start = function(fit){
					as.numeric(fit$params %||% fit$b)
				},
				score = function(fit){
					params = as.numeric(fit$params %||% fit$b)
					as.numeric(fit$score %||% get_cpoisson_combined_score_cpp(dat$yT_v, dat$n_k_v, dat$X_diff_v, dat$y_r, dat$w_r, dat$X_r, params))
				},
				observed_information = function(fit){
					params = as.numeric(fit$params %||% fit$b)
					as.matrix(fit$observed_information %||% -get_cpoisson_combined_hessian_cpp(dat$yT_v, dat$n_k_v, dat$X_diff_v, dat$y_r, dat$w_r, dat$X_r, params))
				},
				fisher_information = function(fit){
					params = as.numeric(fit$params %||% fit$b)
					as.matrix(fit$fisher_information %||% fit$observed_information %||% -get_cpoisson_combined_hessian_cpp(dat$yT_v, dat$n_k_v, dat$X_diff_v, dat$y_r, dat$w_r, dat$X_r, params))
				},
				information = function(fit){
					params = as.numeric(fit$params %||% fit$b)
					as.matrix(fit$information %||% fit$fisher_information %||% fit$observed_information %||% -get_cpoisson_combined_hessian_cpp(dat$yT_v, dat$n_k_v, dat$X_diff_v, dat$y_r, dat$w_r, dat$X_r, params))
				},
				neg_loglik = function(fit){
					as.numeric(fit$neg_loglik)
				}
			)
		},
		# @description Uses the shared asymptotic confidence-interval contract; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param alpha Numeric. Significance level (default 0.05).
		# @return A named numeric vector of length 2 (the percentiles \code{alpha/2} and \code{1 - alpha/2}, in percent, as names), the interval from the procedure chosen with the call's test (\code{edi_asymp(test = )}) (Wald, score, likelihood-ratio,
		#   gradient, Bartlett-corrected likelihood-ratio, or its design-conservative variant). Both bounds are \code{NA} when that procedure's interval is unavailable.
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			kk_count_onelik_asymptotic(self, private, alpha, interval = TRUE)
		},
		# @description Uses the shared asymptotic two-sided p-value contract; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param delta Numeric. Null treatment effect value (default 0).
		# @return A numeric scalar two-sided p-value in \eqn{[0, 1]} from the procedure chosen with the call's test (\code{edi_asymp(test = )}),
		#   or \code{NA_real_} when that procedure's p-value is unavailable.
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			kk_count_onelik_asymptotic(self, private, delta, interval = FALSE)
		},
		# @description Uses the shared Wald confidence-interval contract; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param alpha Numeric. Significance level (default 0.05).
		# @template return-asymp-confidence-interval
		compute_wald_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_confidence_interval")
			private$shared_combined_cpoisson(estimate_only = FALSE)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Computes a Wald two-sided p-value.
		# @param delta Numeric. Null treatment effect value (default 0).
		# @template return-asymp-two-sided-pval
		compute_wald_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_two_sided_pval")
			private$shared_combined_cpoisson(estimate_only = FALSE)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		},
		# @description Computes a design-adjusted score confidence interval.
		# @param alpha Numeric. Significance level (default 0.05).
		# @return A named numeric vector of length 2 (the percentiles \code{alpha/2} and \code{1 - alpha/2}, in percent, as names): the union of the model-based score interval and the design-based Wald interval (the smaller lower bound and the larger upper bound).
		#   If only one of the two is available that one is returned; both bounds are \code{NA} when neither is.
		compute_score_confidence_interval_private = function(alpha = 0.05){
			private$shared_combined_cpoisson(estimate_only = FALSE)
			.kk_count_conservative_ci(self, private, alpha,
				private$compute_score_confidence_interval_generic(alpha = alpha), "score")
		},
		# @description Computes a design-adjusted likelihood-ratio confidence interval.
		# @param alpha Numeric. Significance level (default 0.05).
		# @return A named numeric vector of length 2 (the percentiles \code{alpha/2} and \code{1 - alpha/2}, in percent, as names): the union of the model-based likelihood-ratio interval and the design-based Wald interval (the smaller lower bound and the larger upper bound).
		#   If only one of the two is available that one is returned; both bounds are \code{NA} when neither is.
		compute_lik_ratio_confidence_interval_private = function(alpha = 0.05){
			private$shared_combined_cpoisson(estimate_only = FALSE)
			.kk_count_conservative_ci(self, private, alpha,
				private$compute_lik_ratio_confidence_interval_generic(alpha = alpha), "lik_ratio")
		},
		# @description Computes a design-adjusted gradient confidence interval.
		# @param alpha Numeric. Significance level (default 0.05).
		# @return A named numeric vector of length 2 (the percentiles \code{alpha/2} and \code{1 - alpha/2}, in percent, as names): the union of the model-based gradient interval and the design-based Wald interval (the smaller lower bound and the larger upper bound).
		#   If only one of the two is available that one is returned; both bounds are \code{NA} when neither is.
		compute_gradient_confidence_interval_private = function(alpha = 0.05){
			private$shared_combined_cpoisson(estimate_only = FALSE)
			.kk_count_conservative_ci(self, private, alpha,
				private$compute_gradient_confidence_interval_generic(alpha = alpha), "gradient")
		},
		# @description Computes a design-adjusted score p-value.
		# @param delta Numeric. Null treatment effect value (default 0).
		# @return A numeric scalar p-value in \eqn{[0, 1]}: the larger of the model-based score p-value and the design-based Wald p-value.
		#   If only one of the two is available that one is returned; \code{NA_real_} when neither is.
		compute_score_two_sided_pval_private = function(delta = 0){
			private$shared_combined_cpoisson(estimate_only = FALSE)
			.kk_count_conservative_pval(self, private, delta,
				private$compute_score_two_sided_pval_generic(delta = delta), "score")
		},
		# @description Computes a design-adjusted likelihood-ratio p-value.
		# @param delta Numeric. Null treatment effect value (default 0).
		# @return A numeric scalar p-value in \eqn{[0, 1]}: the larger of the model-based likelihood-ratio p-value and the design-based Wald p-value.
		#   If only one of the two is available that one is returned; \code{NA_real_} when neither is.
		compute_lik_ratio_two_sided_pval_private = function(delta = 0){
			private$shared_combined_cpoisson(estimate_only = FALSE)
			.kk_count_conservative_pval(self, private, delta,
				private$compute_lik_ratio_two_sided_pval_generic(delta = delta), "lik_ratio")
		},
		# @description Computes a design-adjusted gradient p-value.
		# @param delta Numeric. Null treatment effect value (default 0).
		# @return A numeric scalar p-value in \eqn{[0, 1]}: the larger of the model-based gradient p-value and the design-based Wald p-value.
		#   If only one of the two is available that one is returned; \code{NA_real_} when neither is.
		compute_gradient_two_sided_pval_private = function(delta = 0){
			private$shared_combined_cpoisson(estimate_only = FALSE)
			.kk_count_conservative_pval(self, private, delta,
				private$compute_gradient_two_sided_pval_generic(delta = delta), "gradient")
		}
	)
)

# Refs: DECISION-v1.1.0-TODO-300f
#' One-Likelihood Conditional-Poisson Inference for KK Count Designs
#'
#' Estimates a treatment log-rate-ratio \eqn{\beta_T} for count outcomes
#' collected under a KK matching-on-the-fly design
#' (\code{\link[EDI:DesignSeqOneByOneKK14]{DesignSeqOneByOneKK14}} or
#' subclass) by maximizing a single combined likelihood that couples a
#' conditional (within-matched-pair, intercept-free) Poisson likelihood for
#' matched subjects with an ordinary Poisson likelihood for reservoir
#' subjects, sharing one treatment coefficient across both pieces. This is
#' the "one-likelihood" alternative to the inverse-variance-weighted
#' combination
#' (\code{\link[EDI:InferenceContinKKOLSIVWC]{...IVWC}} pattern used
#' elsewhere in the KK family): rather than fitting matched and reservoir
#' models separately and pooling by inverse-variance weights, the treatment
#' coefficient here is estimated jointly from the full combined
#' log-likelihood, and its standard error, score, likelihood-ratio, and
#' gradient statistics are all "design-conservative" -- each is the
#' pointwise-wider of the model-based asymptotic quantity and a
#' design-based quantity computed by treating the estimate as a plug-in
#' statistic under \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}'s
#' \eqn{z}/\eqn{t} machinery, so inference never overstates precision
#' relative to the design alone. The exception is the Bartlett-corrected
#' likelihood-ratio test (\code{"lik_ratio_bartlett_approx"}), which is the
#' model-only test and can be narrower than \code{"lik_ratio"}. Its
#' design-conservative version is the separate testing type
#' \code{"lik_ratio_bartlett_approx_design_conservative"}: the larger of the
#' model-only Bartlett p-value and the design Wald p-value, and the union of
#' the two intervals.
#'
#' \strong{Estimand.} \eqn{\beta_T}, the treatment coefficient in a
#' log-linear (Poisson) mean model \eqn{E[Y \mid w, x] = \exp(\beta_0 +
#' \beta_T w + x\beta)}, interpreted as a log rate ratio (equivalently,
#' \eqn{\exp(\hat\beta_T)} is the treatment-vs-control incidence rate
#' ratio).
#'
#' \strong{Model.} Matched subjects contribute a conditional-Poisson term
#' that eliminates the pair-specific nuisance intercept by conditioning on
#' the pair total count (removing the need to estimate one intercept per
#' pair); reservoir subjects contribute an ordinary Poisson log-likelihood
#' with a single shared intercept. Both pieces are summed into one
#' combined negative log-likelihood and maximized jointly in
#' \eqn{(\beta_0, \beta_T, \beta)} (see \code{get_cpoisson_combined_hessian_cpp}
#' and \code{fast_cpoisson_combined_with_var_cpp} for the backend fitting
#' contract). \code{likelihood_tier = "full"}, so likelihood-ratio, score,
#' and gradient tests and a parametric likelihood bootstrap are all
#' available in addition to the design-conservative Wald path.
#'
#' \strong{Assumptions.} Independence of counts across matched pairs and
#' reservoir subjects given covariates; correct log-linear mean
#' specification; a KK matching-on-the-fly design supplying the
#' matched/reservoir partition. No response censoring is supported (checked
#' at construction via \code{assertNoCensoring()}).
#'
#' @references
#' Kapelner, A. and Krieger, A. M. (2014). Matching on-the-fly: Sequential
#' allocation with higher power and efficiency. \emph{Biometrics}, 70(2),
#' 378-388. \doi{10.1111/biom.12148}. (KK14 in \code{REFERENCES.md}.)
#'
#' @seealso Analogous Python API for count models:
#'   \href{https://www.statsmodels.org/stable/discretemod.html}{statsmodels
#'   discrete models} (\code{ConditionalPoisson}, \code{Poisson}).
#'   \href{https://en.wikipedia.org/wiki/Poisson_regression}{Poisson
#'   regression} (orientation).
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 20, response_type = 'count')
#' for (i in 1:20) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rpois(20, 2))
#' inf = InferenceCountKKCondPoissonOneLik$new(seq_des)
#' inf$compute_estimate()
#' }
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged). At \code{delta != 0} it tests the rounded log shift \eqn{Y_i(1) =
#' \mathrm{round}(Y_i(0) e^{\delta})}, the one the default randomization CI inverts:
#' the null fit is refit on the imputed control counts (\eqn{\mathrm{round}(Y_i e^{-\delta})} for treated units).
#' This null is \strong{approximate}: rounding is not invertible and zero counts never move under a
#' multiplicative shift, so with many zeros it is a poor model of a rate change. Transformed responses are
#' refused.
#' Here the null fit is the class's combined model (conditional Poisson within
#' pairs plus Poisson for the reservoir) with \eqn{\beta_T = 0} on the observed
#' pairs: a pair's two units get \eqn{\pm(y_a - n_k \hat p_a)} (\eqn{n_k} the pair
#' total, \eqn{\hat p_a} unit \eqn{a}'s fitted share) and a reservoir unit its
#' Poisson residual. Exact on designs whose redraws keep the observed pairs
#' (KK14, and KK21 / KK21stepwise with \code{condition_on_ws_for_rand_tests =
#' TRUE}, which is approximate for KK21stepwise exactly as the default statistic
#' is). On a KK21
#' replay design (\code{condition_on_ws_for_rand_tests = FALSE}) it is exact at
#' \code{delta = 0}: KK21's pairs depend on the responses, the covariates and the
#' matching cutoff's own random draws, never on the assignment, so scores built on
#' the observed pairs serve every replayed assignment (the replays' own pairings are
#' ignored); there \code{delta != 0} and the score CI are refused. KK21stepwise
#' replay designs are refused (their weights regress on \code{w}, so their pairs
#' depend on the assignment).
#'
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))} inverts this test on
#' one set of \code{r} reference allocations shared by every \eqn{\delta} (all \code{r} draws at every
#' \eqn{\delta}; a \eqn{\delta} costs one null fit and a dot product per draw). The scores are not linear in
#' \eqn{\delta}, so each bound is searched: outward from the estimate by doubling steps, then bisection to
#' \code{pval_epsilon} times a standard-error guess, reporting the rejected end of the final bracket. The
#' interval is for the log rate ratio \eqn{\delta} and is approximate, as the null is (through the rounding the
#' p-value is a step function of \eqn{\delta}).
#' @eval rd_small_sample_section("InferenceCountKKCondPoissonOneLik")
#' @export
# Migrated 2026-08-19 (fix_inference_hierarchy.md "Full-Likelihood
# Estimators" / "KK And IVWC Estimators"): see
# CountKKCondPoissonOneLikLikelihoodSource above.
InferenceCountKKCondPoissonOneLik = define_inference_class(
	classname = "InferenceCountKKCondPoissonOneLik",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"CountKKCondPoissonOneLikLikelihood"
	),
	public = list(
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-5): the score randomization hook read by
		# the shared compute_score_rand_pval(): the combined conditional-Poisson + reservoir-Poisson model with
		# beta_T = 0 on the observed pairs in a fixed orientation (kk_cpoisson_rand_score_residuals()).
		rand_score_residuals = function(delta = 0) rand_score_at_delta(self, private, "kk_cpoisson", function() kk_cpoisson_rand_score_residuals(private), delta),
		# v1.1.0-TODO-294 plan TODO-6: edi_wald(se = "CR0" / "CR1"): the pair-clustered score sandwich of the class's
		# conditional-Poisson + reservoir-Poisson likelihood (.kk_count_cluster_sandwich_parts()); CR0 / CR1 only.
		wald_cluster_parts = function(){
			private$shared(estimate_only = FALSE)
			.kk_count_cluster_sandwich_parts(private, self)
		},
		# Pinned from InferenceRand -- same flattened-super$ rationale as every
		# other survival/count/continuous KK migration this stretch.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private
	),
	metadata = list(likelihood_tier = "full"),
	overrides = list(
		public = c(
			"initialize",
			"compute_estimate",
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"check_testing_type_private",
			"compute_rand_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"compute_score_confidence_interval_private",
			"compute_lik_ratio_confidence_interval_private",
			"compute_gradient_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
			"compute_score_two_sided_pval_private",
			"compute_lik_ratio_two_sided_pval_private",
			"compute_gradient_two_sided_pval_private",
			"compute_wald_confidence_interval_private",
			"compute_wald_two_sided_pval_private",
			"get_supported_testing_types_private",
			"approximate_bootstrap_distribution_beta_hat_T_private",
			"compute_gradient_two_sided_pval_generic",
			"compute_lik_ratio_two_sided_pval_generic",
			"compute_score_two_sided_pval_generic",
			"compute_gradient_confidence_interval_generic",
			"compute_lik_ratio_confidence_interval_generic",
			"compute_score_confidence_interval_generic",
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
			"get_supported_testing_types_impl",
			"compute_treatment_estimate_during_randomization_inference",
			"compute_basic_match_data",
			"get_standard_error",
			"supports_likelihood_tests",
			"supports_lik_ratio_param_bootstrap",
			"supports_information_preference",
			"supports_observed_information",
			"get_supported_information_preferences_impl",
			"supports_bartlett_likelihood_ratio_approx",
			"get_bartlett_factor_approx",
			"get_likelihood_test_spec",
			"simulate_under_lik_null"
		)
	)
)

#' @R6method InferenceCountKKCondPoissonOneLik$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

# Evaluate only the fitted matched contribution. The reservoir formulas differ by statistic.
kk_hurdle_matched_contribution = function(accumulator, params, dat, p, unweighted, weighted, convert) {
	w_m = dat$weights_matched %||% rep(1, length(dat$y_matched))
	if (length(dat$matched_idx) == 0L || sum(dat$y_matched > 0 & w_m > 0, na.rm = TRUE) <= p) {
		return(accumulator)
	}
	accumulator + if (is.null(dat$weights_matched)) {
		convert(unweighted(X = dat$X_matched, y = dat$y_matched, group_id = dat$group_id,
						   params = as.numeric(params)))
	} else {
		convert(weighted(X = dat$X_matched, y = dat$y_matched, group_id = dat$group_id,
						 weights = w_m, params = as.numeric(params)))
	}
}

kk_count_onelik_asymptotic = function(self, private, value, interval) {
	testing_type = edi_call_testing_type(private)
	if (identical(testing_type, "lik_ratio_bartlett_approx_design_conservative")) {
		if (interval) return(.kk_onelik_bartlett_design_conservative_ci(self, private, alpha = value))
		return(.kk_onelik_bartlett_design_conservative_pval(self, private, delta = value))
	}
	procedure = switch(testing_type, wald = "wald", score = "score", lik_ratio = "lik_ratio",
		gradient = "gradient", lik_ratio_bartlett_approx = "lik_ratio_bartlett_approx",
		stop("Unsupported testing_type: ", edi_call_testing_type(private)))
	if (is.null(procedure)) return(NULL)
	if (interval) {
		private[[paste0("compute_", procedure, "_confidence_interval_private")]](alpha = value)
	} else {
		private[[paste0("compute_", procedure, "_two_sided_pval_private")]](delta = value)
	}
}
