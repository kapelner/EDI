#' Abstract class for Survival Rank-based Regression (AFT) Compound Inference
#'
#' This class implements a robust compound estimator for KK matching-on-the-fly
#' designs with survival responses using induced-smoothed Gehan rank estimating
#' equations (EDI's native kernel). For matched pairs, it fits a rank-based AFT
#' model with the pairs as clusters. For reservoir subjects, it fits the same
#' model with independent subjects. The two estimates (both log-time ratios) are
#' combined via a variance-weighted linear combination, each weighted by its
#' closed-form sandwich variance.
#'
#' @details
#' Under \code{harden = TRUE},
#' multivariate component fits preserve the treatment column and retry reduced
#' covariate sets after QR-based rank reduction and correlation-based pruning.
#' Extreme finite coefficients / standard errors are rejected and treated as
#' non-estimable.
#'
#' @keywords internal
# Static leaf source (2026-08-18 migration, fix_inference_hierarchy.md "KK And
# IVWC Estimators"): this file previously defined the abstract base
# `InferenceAbstractKKSurvivalRankRegrIVWC` on
# `InferenceKKPassThroughCompoundNoParamBootstrap`, whose ONLY descendant was
# the thin concrete leaf `InferenceSurvivalKKRankRegrIVWC`
# (inference_survival_KK_rank_regr.R: a delegating initialize plus a
# build_design_matrix helper that nothing in this estimator chain ever calls).
# Abstract + leaf are merged into this single static source; the factory call
# lives in the concrete file (which Collates after this one). The abstract's
# `eval(body(InferenceMixinKKPassThrough$public$approximate_bootstrap_
# distribution_beta_hat_T))` override was dropped as a verified no-op: the
# compound ladder's inline public list only defines initialize and
# compute_estimate_with_bootstrap_weights, so the ladder inherited exactly
# that same KKPassThrough body anyway, with or without the override.
SurvivalKKRankRegrIVWCSource = list(
	public = list(
		#' @description Initialize KK survival rank-regression IVWC inference and
		#'   prepare matched/reservoir Gehan-Wilcoxon rank-regression components used
		#'   by \code{\link[EDI:InferenceSurvivalKKRankRegrIVWC]{InferenceSurvivalKKRankRegrIVWC}}.
		#' @param des_obj  	A DesignSeqOneByOne object (must be a KK design).
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose  		Whether to print progress messages.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE){
			# The old abstract's initialize took a smart_cold_start_default
			# parameter, but the concrete leaf's delegating initialize never
			# exposed it, so it was always NULL; the merged signature keeps the
			# leaf's (public API) shape and pins NULL explicitly below.
			smart_cold_start_default = NULL
			super$initialize(des_obj = des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			private$init_kk_passthrough(des_obj)
		},
		#' @description Returns the model-specific log-time-ratio treatment estimate; see
		#'   \code{\link[EDI:Inference]{Inference}}.
		#' @param estimate_only If TRUE, reuse cached component variances when
		#' available; calculate them only when necessary to form an IVWC estimate.
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		is_a_kk_survival_rank_regr_ivwc = function() TRUE,
		# Inherited verbatim from the old concrete leaf (inference_survival_KK_
		# rank_regr.R). Nothing in this estimator chain calls it -- the rank
		# fits build their design matrices via aft_design_candidates() -- but it
		# is preserved for byte-identical surface with the legacy class.
		build_design_matrix = function(){
			X_cov = private$get_X()
			if (is.null(X_cov) || ncol(X_cov) == 0) {
				X = cbind(`(Intercept)` = 1, treatment = private$w)
			} else {
				X = cbind(`(Intercept)` = 1, treatment = private$w, X_cov)
			}
			X
		},
		best_X_colnames_matched = NULL,
		best_X_colnames_reservoir = NULL,
		max_abs_reasonable_coef = 1e4,
		compute_basic_match_data = function() private$compute_basic_kk_match_data_impl(),
		# Ladder of design-matrix candidates for the rank fits: the full hardened-QR
		# matrix first, then versions with increasingly aggressive correlated-column
		# dropping. The Gehan equations have no intercept (it cancels in x_i - x_j), so
		# the QR checks add a constant column (implicit_intercept): a constant covariate
		# would otherwise make the Jacobian singular (v1.2.0-TODO-281).
		aft_design_candidates = function(w, X, cache_key = "default"){
			cache_name = paste0("rank_regr_design_candidates_", cache_key)
			if (!is.null(private$cached_values[[cache_name]])) {
				return(private$cached_values[[cache_name]])
			}
			X_full = cbind(w = w, X)

			# Standard candidate: all covariates
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = 1L,
				implicit_intercept = TRUE,
				fit_fun = function(X_fit) X_fit,
				fit_ok = function(mod, X_fit, keep) TRUE
			)
			candidates = list(attempt$X)
			keys = paste(colnames(candidates[[1L]]), collapse = "|")

			thresholds = c(0.99, 0.95, 0.90, 0.85, 0.80, 0.70, 0.60, 0.50, 0.40, 0.30, 0.20, 0.10)
			X_cov_orig = X_full[, -1, drop = FALSE]
			for (thresh in thresholds){
				X_cov = drop_highly_correlated_cols(X_cov_orig, threshold = thresh)$M
				X_try = cbind(w = w, X_cov)
				attempt_try = private$fit_with_hardened_qr_column_dropping(
					X_full = X_try,
					required_cols = 1L,
					implicit_intercept = TRUE,
					fit_fun = function(X_fit) X_fit,
					fit_ok = function(mod, X_fit, keep) TRUE
				)
				key = paste(colnames(attempt_try$X), collapse = "|")
				if (!(key %in% keys)){
					candidates[[length(candidates) + 1L]] = attempt_try$X
					keys = c(keys, key)
				}
			}
			private$cached_values[[cache_name]] = candidates
			candidates
		},
		# The treatment coefficient / SE of an edi_gehan_aft_fit() result; NA_real_ if absent.
		# (term_name is kept for the call sites; the fit already knows its treatment column.)
		extract_term_estimate = function(mod, term_name = "w"){
			if (is.null(mod) || is.null(mod$beta_T)) return(NA_real_)
			as.numeric(mod$beta_T)
		},
		extract_term_se = function(mod, term_name = "w"){
			if (is.null(mod) || is.null(mod$se_T)) return(NA_real_)
			as.numeric(mod$se_T)
		},
		shared = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			private$clear_nonestimable_state()
			KKstats = private$cached_values$KKstats
			if (is.null(KKstats)) {
				private$compute_basic_match_data()
				KKstats = private$cached_values$KKstats
			}
			m   = KKstats$m
			nRT = KKstats$nRT
			nRC = KKstats$nRC
			# --- Matched pairs: smoothed Gehan fit, pairs as clusters ---
			if (m > 0){
				private$rank_fit_for_matched_pairs(estimate_only = estimate_only)
			}
			beta_m   = private$cached_values$beta_T_matched
			ssq_m    = private$cached_values$ssq_beta_T_matched
			m_ok     = !is.null(beta_m) && is.finite(beta_m) &&
			           !is.null(ssq_m)  && is.finite(ssq_m) && ssq_m > 0
			# --- Reservoir: smoothed Gehan fit (independent subjects) ---
			if (nRT > 0 && nRC > 0){
				private$rank_fit_for_reservoir(estimate_only = estimate_only)
			}
			beta_r   = private$cached_values$beta_T_reservoir
			ssq_r    = private$cached_values$ssq_beta_T_reservoir
			r_ok     = !is.null(beta_r) && is.finite(beta_r) &&
			           !is.null(ssq_r)  && is.finite(ssq_r) && ssq_r > 0
			# --- Variance-weighted combination ---
			if (m_ok && r_ok){
				w_star = ssq_r / (ssq_r + ssq_m)
				private$cached_values$beta_hat_T   = w_star * beta_m + (1 - w_star) * beta_r
			if (estimate_only) return(invisible(NULL))
				private$cached_values$s_beta_hat_T = sqrt(ssq_m * ssq_r / (ssq_m + ssq_r))
			} else if (m_ok){
				private$cached_values$beta_hat_T   = beta_m
				private$cached_values$s_beta_hat_T = sqrt(ssq_m)
			} else if (r_ok){
				private$cached_values$beta_hat_T   = beta_r
				private$cached_values$s_beta_hat_T = sqrt(ssq_r)
			} else {
				private$cache_nonestimable_estimate("kk_rank_regr_ivwc_no_usable_component")
				return(invisible(NULL))
			}
			if (is.finite(private$cached_values$beta_hat_T) &&
			    abs(private$cached_values$beta_hat_T) > private$max_abs_reasonable_coef){
				private$cache_nonestimable_estimate("kk_rank_regr_ivwc_extreme_estimate")
				return(invisible(NULL))
			}
			if (!estimate_only &&
			    (!is.finite(private$cached_values$s_beta_hat_T) || private$cached_values$s_beta_hat_T <= 0 ||
			     private$cached_values$s_beta_hat_T > private$max_abs_reasonable_coef)){
				private$cache_nonestimable_se("kk_rank_regr_ivwc_standard_error_unavailable")
				return(invisible(NULL))
			}
			private$clear_nonestimable_state()
		},
		# v1.0.6-TODO-158: the Bayesian-bootstrap replicate. It used to fall through to
		# the KK compound's generic fallback, a weighted raw mean difference of the
		# survival times (replicates centred near 2.3 for an estimate of 0.94). Now it
		# is the same estimator as shared(): both rank fits rerun with the draw's
		# case weights, each with its own sandwich variance, pooled by inverse variance.
		compute_weighted_estimate_ivwc = function(w_info, estimate_only = FALSE){
			row_weights = kk_ivwc_row_weights(w_info, private$n)
			if (weights_are_effectively_constant(row_weights)) {
				return(as.numeric(self$compute_estimate(estimate_only = TRUE))[1L])
			}
			private$clear_nonestimable_state()
			if (is.null(private$cached_values$KKstats)) private$compute_basic_match_data()
			KKstats = private$cached_values$KKstats
			for (key in c("beta_T_matched", "ssq_beta_T_matched", "beta_T_reservoir", "ssq_beta_T_reservoir")) {
				private$cached_values[[key]] = NULL
			}
			split = split_kk_matched_reservoir_idx(private$m, private$n)
			if (KKstats$m > 0) {
				private$rank_fit_for_matched_pairs(estimate_only = FALSE, weights = row_weights[split$matched_idx])
			}
			if (KKstats$nRT > 0 && KKstats$nRC > 0) {
				private$rank_fit_for_reservoir(estimate_only = FALSE, weights = row_weights[split$reservoir_idx])
			}
			pooled = kk_ivwc_pool_halves(
				private$cached_values$beta_T_matched %||% NA_real_, private$cached_values$ssq_beta_T_matched %||% NA_real_,
				private$cached_values$beta_T_reservoir %||% NA_real_, private$cached_values$ssq_beta_T_reservoir %||% NA_real_
			)
			if (!is.finite(pooled$beta) || abs(pooled$beta) > private$max_abs_reasonable_coef) {
				private$cache_nonestimable_estimate("kk_rank_regr_ivwc_weighted_no_usable_component")
				return(NA_real_)
			}
			private$cached_values$beta_hat_T = pooled$beta
			private$cached_values$s_beta_hat_T = if (estimate_only) NA_real_ else sqrt(pooled$ssq)
			pooled$beta
		},
		# Copied verbatim from InferenceMLEorKMSummaryTable (the old ladder's
		# ancestor). A later full call recomputes after an estimate-only pass
		# that has cached only beta_hat_T, so this accessor can recover its SE.
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			se = private$cached_values$s_beta_hat_T
			if (is.null(se) || length(se) != 1L) NA_real_ else se
		},
		# v1.2.0-TODO-281: the per-part fits run on EDI's native induced-smoothed Gehan kernel
		# (edi_gehan_aft_fit(), the same estimator aftgee::aftsrr() computed) and take its
		# closed-form sandwich variance instead of aftsrr's ISMB multiplier bootstrap, so no
		# random numbers are drawn.
		rank_fit_part = function(y, dead, w, X_part, cluster, weights, estimate_only, cache_suffix, cache_key){
			if (sum(dead[if (is.null(weights)) TRUE else weights > 0]) < 2) return(invisible(NULL))
			beta_key = paste0("beta_T_", cache_suffix)
			ssq_key = paste0("ssq_beta_T_", cache_suffix)
			cached_ssq = private$cached_values[[ssq_key]]
			need_variance = !estimate_only || is.null(cached_ssq) || !is.finite(cached_ssq) || cached_ssq <= 0
			fit_one = function(X_fit){
				edi_gehan_aft_fit(y = y, dead = dead, X = X_fit, j_treat = 1L, weights = weights,
					cluster = cluster, estimate_only = !need_variance,
					max_abs_coef = private$max_abs_reasonable_coef)
			}
			usable = function(fit){
				!is.null(fit) && is.finite(fit$beta_T) &&
					(!need_variance || (is.finite(fit$se_T) && fit$se_T > 0 && fit$se_T <= private$max_abs_reasonable_coef))
			}
			mod = NULL
			if (ncol(as.matrix(private$get_X())) > 0){
				for (X_candidate in private$aft_design_candidates(w, X_part, cache_key = cache_key)){
					X_fit = cbind(w = as.numeric(w), X_candidate[, colnames(X_candidate) != "w", drop = FALSE])
					mod_try = fit_one(X_fit)
					if (usable(mod_try)) { mod = mod_try; break }
				}
			} else {
				mod_try = fit_one(matrix(as.numeric(w), ncol = 1L, dimnames = list(NULL, "w")))
				if (usable(mod_try)) mod = mod_try
			}
			if (is.null(mod)) return(invisible(NULL))
			beta = private$extract_term_estimate(mod, "w")
			private$cached_values[[beta_key]] = if (is.finite(beta) && abs(beta) <= private$max_abs_reasonable_coef) beta else NA_real_
			if (need_variance) {
				se = private$extract_term_se(mod, "w")
				private$cached_values[[ssq_key]] = if (is.finite(se) && se > 0 && se <= private$max_abs_reasonable_coef) se^2 else NA_real_
			}
			invisible(NULL)
		},
		rank_fit_for_matched_pairs = function(estimate_only = FALSE, weights = NULL){
			split = split_kk_matched_reservoir_idx(private$m, private$n)
			i_matched = split$matched_idx
			X_m = if (ncol(as.matrix(private$get_X())) > 0) as.matrix(private$get_X()[i_matched, , drop = FALSE]) else NULL
			private$rank_fit_part(
				y = private$y[i_matched], dead = private$dead[i_matched], w = private$w[i_matched],
				X_part = X_m, cluster = as.integer(split$m_vec[i_matched]),
				weights = if (is.null(weights)) NULL else as.numeric(weights),
				estimate_only = estimate_only, cache_suffix = "matched", cache_key = "matched"
			)
		},
		rank_fit_for_reservoir = function(estimate_only = FALSE, weights = NULL){
			KKstats = private$cached_values$KKstats
			private$rank_fit_part(
				y = KKstats$y_reservoir, dead = private$dead[private$m == 0], w = KKstats$w_reservoir,
				X_part = as.matrix(KKstats$X_reservoir), cluster = NULL,
				weights = if (is.null(weights)) NULL else as.numeric(weights),
				estimate_only = estimate_only, cache_suffix = "reservoir", cache_key = "reservoir"
			)
		},
		# @description Uses the shared asymptotic confidence-interval contract; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param alpha                                   The confidence level in the computed
		#   confidence interval is 1 - \code{alpha}. The default is 0.05.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			edi_asymp_ci_from_shared_s_and_df(private, alpha)
		},
		# @description Compute the survival rank-regression asymptotic p-value for
		#   the treatment effect using the fitted rank-regression estimate and
		#   standard error. See \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param delta                                   The null difference to test against.
		#   Zero (the default) tests for any treatment effect at all; any finite value is tested.
		# @return A numeric scalar two-sided p-value in \eqn{[0, 1]} for the null that the
		#   treatment effect equals \code{delta}, or \code{NA_real_} when it cannot be computed.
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

KKSurvivalRankRegressionSource = list(
	public = list(),
	private = list(
		kk_survival_rank_design_candidates = function(w, X, cache_key = "default") {
			private$aft_design_candidates(w, X, cache_key = cache_key)
		},
		kk_survival_rank_extract_term_estimate = function(mod, term_name = "w") {
			private$extract_term_estimate(mod, term_name = term_name)
		},
		kk_survival_rank_extract_term_se = function(mod, term_name = "w") {
			private$extract_term_se(mod, term_name = term_name)
		},
		kk_survival_rank_shared = function(estimate_only = FALSE) {
			private$shared(estimate_only = estimate_only)
		},
		kk_survival_rank_fit_for_matched_pairs = function(estimate_only = FALSE) {
			private$rank_fit_for_matched_pairs(estimate_only = estimate_only)
		},
		kk_survival_rank_fit_for_reservoir = function(estimate_only = FALSE) {
			private$rank_fit_for_reservoir(estimate_only = estimate_only)
		}
	)
)

# Variance of coefficient `j_treat` of a weighted Gehan fit with the (bootstrap) weights as cluster
# multiplicities (v1.0.7-TODO-184). The kernel's cluster scores s_g contain the weight w_g, so its meat
# sum_g s_g s_g' has w_g^2; a sample holding w_g copies of cluster g, each its own cluster, has
# sum_g s_g s_g' / w_g. The kernel returns the scores in order of the clusters' first rows,
# zero-weight clusters included.
gehan_aft_bootstrap_variance = function(res, weights, cluster, j_treat){
	tryCatch({
		w_g = if (is.null(cluster)) as.numeric(weights) else as.numeric(weights)[!duplicated(cluster)]
		S = as.matrix(res$cluster_scores)
		stopifnot(nrow(S) == length(w_g))
		keep = w_g > 0
		hc_meat_cpp(S[keep, , drop = FALSE] / sqrt(w_g[keep] / mean(w_g)), NULL, NULL, solve(res$information),
			"HC0", warn = FALSE)$vcov[j_treat, j_treat]
	}, error = function(e) NA_real_)
}

# v1.2.0-TODO-281: one induced-smoothed Gehan AFT fit through the native kernel
# fast_gehan_aft_regression_cpp() (src/survival_gehan_aft.h), shared by
# InferenceSurvivalKKRankRegrOneLik (every subject, pairs as clusters) and
# InferenceSurvivalKKRankRegrIVWC (pairs clustered, reservoir independent). It replaced
# aftgee::aftsrr() (same estimator; its ISMB multiplier-bootstrap SE, which drew from R's RNG, is
# replaced by the closed-form sandwich). X has no intercept column; j_treat indexes the treatment
# column. Returns list(beta_T, se_T, b, fit), or NULL when the fit fails, does not converge, has a
# singular Jacobian or an implausible treatment coefficient. Zero times are moved to
# min(smallest positive time / 2, 1e-5), as aftsrr() does.
edi_gehan_aft_fit = function(y, dead, X, j_treat = 1L, weights = NULL, cluster = NULL, estimate_only = FALSE,
		warm_start = NULL, num_threads = 1L, max_abs_coef = 1e4){
	y = as.numeric(y)
	dead = as.numeric(dead)
	X = as.matrix(X)
	storage.mode(X) = "double"
	ok = is.finite(y) & is.finite(dead) & y >= 0 & apply(is.finite(X), 1L, all)
	if (!is.null(weights)) ok = ok & is.finite(weights) & weights >= 0
	if (sum(ok) < 2L) return(NULL)
	if (!all(ok)) {
		y = y[ok]; dead = dead[ok]; X = X[ok, , drop = FALSE]
		if (!is.null(weights)) weights = weights[ok]
		if (!is.null(cluster)) cluster = cluster[ok]
	}
	if (any(y == 0)) {
		pos = y[y > 0]
		if (!length(pos)) return(NULL)
		y[y == 0] = min(min(pos) / 2, 1e-5)
	}
	if (!is.null(warm_start) && (length(warm_start) != ncol(X) || !all(is.finite(warm_start)))) warm_start = NULL
	res = tryCatch(
		fast_gehan_aft_regression_cpp(
			X = X, y = y, dead = dead,
			weights = if (is.null(weights)) NULL else as.numeric(weights),
			cluster = if (is.null(cluster)) NULL else as.integer(cluster),
			warm_start = warm_start,
			estimate_only = isTRUE(estimate_only),
			num_threads = max(1L, as.integer(num_threads))
		),
		error = function(e) {
			if (is_edi_control_condition(e)) stop(e)
			NULL
		}
	)
	if (is.null(res) || !isTRUE(res$converged)) return(NULL)
	b = as.numeric(res$b)
	if (length(b) < j_treat || !all(is.finite(b))) return(NULL)
	if (!is.finite(res$min_eigenvalue_information) || res$min_eigenvalue_information <= 0) return(NULL)
	beta_T = b[j_treat]
	if (abs(beta_T) > max_abs_coef) return(NULL)
	se_T = NA_real_
	if (!isTRUE(estimate_only) && is.matrix(res$vcov)) {
		v = if (is.null(weights)) res$vcov[j_treat, j_treat] else gehan_aft_bootstrap_variance(res, weights, cluster, j_treat)
		if (is.finite(v) && v > 0) se_T = sqrt(v)
	}
	list(beta_T = beta_T, se_T = se_T, b = b, fit = res)
}
