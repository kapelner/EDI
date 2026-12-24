# Static leaf source (2026-08-17 migration, same shape as
# SurvivalKKWeibullMarginalSource / CountKKHurdlePoissonIVWCSource): the KK
# compound layer arrives through the registered KKCompound component (this
# component's declared dependency); this source holds only the class's own
# estimator overrides.
# Lower bound on the Clayton dependence log(theta) for NULL refits (TODO-121 third batch).
# As theta -> 0 the Clayton/loggamma-frailty likelihood degenerates to the independent
# (no-frailty) Weibull likelihood, so a constrained null fit whose frailty variance is
# really zero has its optimum AT that boundary (log-theta drifts to -16 and beyond).
# The native kernel evaluates logA = log(exp(theta*h1) + exp(theta*h2) - 1) directly,
# which cancels catastrophically for theta << 1e-4 (inner -> 0, loglik NaN), and its
# lower tail is deliberately unbounded.  Below this floor the likelihood is within
# ~1e-5 of its theta -> 0 limit but still numerically exact. (The R optim fallback in
# .fit_clayton_weibull_aft that used the same -12 bound was removed in v1.1.0-TODO-321.)
.CLAYTON_LOG_THETA_NULL_FLOOR = -12

# Robust null refit for the Clayton-copula Weibull AFT kernel.  Tries the caller's warm
# start first (so well-behaved fits are bit-identical to the plain kernel call); if that
# errors, does not converge, has a non-finite objective, or ran past the log-theta floor
# it falls back to multi-start: (a) log-theta FIXED at the floor (the no-frailty limit)
# from the warm start and from the cold no-frailty Weibull start, (b) a free cold start.
# The best finite objective among valid candidates (log-theta >= floor) is kept.
.clayton_weibull_null_fit_robust = function(X, y, dead, pair_idx, singleton_rows, j, delta,
		warm_start_params, warm_start_fisher_info = NULL, optimization_alg = "lbfgs", jitter_seed = NULL){
	n_par = ncol(X) + 2L
	lt_idx = n_par
	floor_lt = .CLAYTON_LOG_THETA_NULL_FLOOR
	run = function(start, fixed_idx, fixed_values, fisher = NULL){
		tryCatch(
			fast_clayton_weibull_aft_optim_cpp(
				X = X, y = y, dead = dead,
				pair_idx = pair_idx, singleton_rows = singleton_rows,
				warm_start_params = start,
				warm_start_fisher_info = fisher,
				estimate_only = FALSE,
				optimization_alg = optimization_alg,
				fixed_idx = fixed_idx, fixed_values = fixed_values
			),
			error = function(e) NULL
		)
	}
	is_valid = function(f){
		if (is.null(f) || !isTRUE(f$converged)) return(FALSE)
		nll = as.numeric(f$neg_loglik %||% f$value)
		par = as.numeric(f$params %||% f$par)
		length(nll) == 1L && is.finite(nll) && length(par) == n_par && all(is.finite(par)) &&
			par[lt_idx] >= floor_lt - 1e-8
	}
	primary = run(warm_start_params, j, delta, warm_start_fisher_info)
	if (is_valid(primary)) return(primary)

	warm = as.numeric(warm_start_params)
	if (length(warm) != n_par || !all(is.finite(warm))) warm = NULL
	cold = tryCatch({
		st = .weibull_aft_native_start(y, dead, X[, -1L, drop = FALSE])
		c(unname(st$beta), st$log_sigma, log(0.5))
	}, error = function(e) NULL)
	if (!is.null(cold) && (length(cold) != n_par || !all(is.finite(cold)))) cold = NULL
	cands = list()
	clamp_start = function(s){ s[j] = delta; s[lt_idx] = floor_lt; s }
	if (!is.null(warm)) cands[[length(cands) + 1L]] = run(clamp_start(warm), c(j, lt_idx), c(delta, floor_lt))
	if (!is.null(cold)) {
		cands[[length(cands) + 1L]] = run(clamp_start(cold), c(j, lt_idx), c(delta, floor_lt))
		cs = cold; cs[j] = delta
		cands[[length(cands) + 1L]] = run(cs, j, delta)
	}
	ok = Filter(is_valid, cands)
	if (length(ok) == 0L) return(primary)  # nothing valid: hand back the original (caller handles NA)
	nll = vapply(ok, function(f) as.numeric(f$neg_loglik %||% f$value), numeric(1))
	best = ok[[which.min(nll)]]
	best$log_theta_null_floor_fallback = TRUE
	best
}

#' GLMM Weibull log-gamma-frailty IVWC component source
#'
#' Source list for the KK inverse-variance-weighted-combination (IVWC) Weibull log-gamma-frailty survival component.
#'
#' @keywords internal
SurvivalGLMMWeibullFrailtyLoggammaIVWCSource = list(
	public = list(
		#' @description Initialize KK Clayton-copula survival inference and prepare
		#'   the matched/reservoir likelihood components used by
		#'   \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC]{InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC}}.
		#' @param des_obj  	A DesignSeqOneByOne object (must be a KK design).
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose  		Whether to print progress messages.
		#' @param smart_cold_start_default   Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			private$init_kk_passthrough(des_obj)
		},
		#' @description Returns the model-specific log-time-ratio treatment estimate; see
		#'   \code{\link[EDI:Inference]{Inference}}.
		#' @param estimate_only If TRUE, skip variance component calculations.
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		}
		# The old evaluated-body override of the mixin's
		# approximate_bootstrap_distribution_beta_hat_T and the pure-passthrough
		# duplicate() override are deliberately GONE -- the KK component chain
		# supplies the real functions directly (Static Cleanup).
	),
	private = list(
		best_par = NULL,
		best_X_colnames = NULL,
		cached_mod = NULL,
		best_X_colnames_matched = NULL,
		best_X_colnames_reservoir = NULL,
		cached_vc_params_matched = NULL,
		cached_vc_params_reservoir = NULL,
		compute_basic_match_data = function() private$compute_basic_kk_match_data_impl(),
		max_abs_reasonable_coef = 1e4,
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			# Re-read w, y, dead because they might have been transformed for randomization.
			# `y`/`dead` are NOT read from `private$des_obj_priv_int$y`/`$dead` directly: post
			# y/y_L/y_R migration, the Design's own `y` field uses NA to encode a censored
			# observation (the true time lives in y_L/y_R instead), whereas `private$y` on this
			# class -- like every other inference class, see InferenceAll's initialize() -- holds
			# the fully-observed time (event or censoring time, never NA) with `dead` as a separate
			# 0/1 indicator. Re-reading `des_obj_priv_int$y` directly (as a previous version of this
			# method did, then deriving `dead = as.numeric(!is.na(y))`) silently fed real NAs into
			# the fitter for every censored subject on every call -- found 2026-09-23 on the sibling
			# InferenceSurvivalKKLWACoxPHOneLik via a before/after randomization-pval contrast on
			# simulated data with a strong known effect (0.02, correct, with no censoring vs. 0.97,
			# silently wrong, with ~20% censoring on otherwise identical data); this class shares the
			# identical buggy snippet. Re-derive `y`/`dead` the same way Design$get_effective_time()/
			# $get_effective_dead() do instead (matching InferenceAll's own initialize() exactly).
			private$w = private$des_obj_priv_int$w
			private$y = if (private$has_general_censoring) private$des_obj$get_y() else private$des_obj$get_effective_time()
			private$dead = private$des_obj$get_effective_dead()
			private$compute_basic_match_data()
			if (is.null(private$best_X_colnames_matched) && is.null(private$best_X_colnames_reservoir)){
				private$shared()
			}
			if (is.null(private$best_X_colnames_matched) && is.null(private$best_X_colnames_reservoir)){
				return(NA_real_)
			}
			KKstats = private$cached_values$KKstats
			if (is.null(KKstats)) return(NA_real_)
			m = KKstats$m
			nRT = KKstats$nRT
			nRC = KKstats$nRC
			X_data = private$get_X()
			split = split_kk_matched_reservoir_idx(private$m, private$n)
			m_vec = split$m_vec
			# Matched component
			beta_m = NA_real_
			ssq_m = NA_real_
			if (m > 0 && !is.null(private$best_X_colnames_matched)) {
				i_matched = split$matched_idx
				cov_cols_m = setdiff(private$best_X_colnames_matched, "w")
				X_cand_m = cbind(w = private$w[i_matched], X_data[i_matched, intersect(cov_cols_m, colnames(X_data)), drop = FALSE])
				if (!is.null(private$cached_vc_params_matched) && all(is.finite(private$cached_vc_params_matched))) {
					X_m_int = cbind("(Intercept)" = 1, X_cand_m)
					p_m = ncol(X_m_int)
					pair_idx_m_r = .complete_pair_index_matrix(m_vec[i_matched])
					pair_idx_m_0 = if (nrow(pair_idx_m_r) > 0L) pair_idx_m_r - 1L else matrix(0L, 0L, 2L)
					warm_m = private$get_fit_warm_start_for_length("params", p_m + 2L)
					if (is.null(warm_m) || length(warm_m) != p_m + 2L)
						warm_m = c(rep(0, p_m), private$cached_vc_params_matched)
					fit_fast_m = tryCatch(
						fast_clayton_weibull_aft_optim_cpp(
							X = as.matrix(X_m_int),
							y = as.numeric(private$y[i_matched]),
							dead = as.numeric(private$dead[i_matched]),
							pair_idx = pair_idx_m_0,
							singleton_rows = integer(0),
							warm_start_params = warm_m,
							estimate_only = FALSE,
							optimization_alg = private$optimization_alg,
							fixed_idx = as.integer(c(p_m + 1L, p_m + 2L)),
							fixed_values = as.numeric(private$cached_vc_params_matched)
						), error = function(e) NULL
					)
					if (!is.null(fit_fast_m) && isTRUE(fit_fast_m$converged) && length(fit_fast_m$params) >= 2L) {
						beta_m = as.numeric(fit_fast_m$params[2L])
						ssq_m = tryCatch(as.numeric(fit_fast_m$vcov[2L, 2L]), error = function(e) NA_real_)
					}
				}
				if (!is.finite(beta_m)) {
					fit_m = .fit_clayton_weibull_aft(
						y = private$y[i_matched], dead = private$dead[i_matched],
						X = X_cand_m, pair_id = m_vec[i_matched], estimate_only = FALSE,
						optimization_alg = private$optimization_alg,
						jitter_seed = private$effective_draw_seed()
					)
					if (!is.null(fit_m) && is.finite(fit_m$beta)) { beta_m = fit_m$beta; ssq_m = fit_m$ssq %||% NA_real_ }
				}
			}
			# Reservoir component
			beta_r = NA_real_
			ssq_r = NA_real_
			if (nRT > 0 && nRC > 0 && !is.null(private$best_X_colnames_reservoir)) {
				i_reservoir = split$reservoir_idx
				y_r = private$y[i_reservoir]
				w_r = private$w[i_reservoir]
				dead_r = private$dead[i_reservoir]
				cov_cols_r = setdiff(private$best_X_colnames_reservoir, "w")
				X_cov_r = X_data[i_reservoir, intersect(cov_cols_r, colnames(X_data)), drop = FALSE]
				X_r = cbind(w = w_r, X_cov_r)
				if (!is.null(private$cached_vc_params_reservoir) && is.finite(private$cached_vc_params_reservoir[1L])) {
					X_r_int = cbind("(Intercept)" = 1, as.matrix(X_r))
					p_r = ncol(X_r_int)
					# log sigma is parameter p_r + 1 (one-based); p_r pinned the last
					# coefficient instead (v1.0.6-TODO-158).
					fit_fast_r = tryCatch(
						fast_weibull_regression_cpp(
							y = y_r, dead = dead_r, X = X_r_int,
							estimate_only = FALSE,
							fixed_idx = as.integer(p_r + 1L),
							fixed_values = as.numeric(private$cached_vc_params_reservoir[1L])
						), error = function(e) NULL
					)
					coef_fast_r = if (is.null(fit_fast_r)) NULL else (fit_fast_r$b %||% fit_fast_r$params)
					if (!is.null(fit_fast_r) && isTRUE(fit_fast_r$converged) && length(coef_fast_r) >= 2L && is.finite(coef_fast_r[2L])) {
						beta_r = as.numeric(coef_fast_r[2L])
						ssq_r = tryCatch(as.numeric(fit_fast_r$vcov[2L, 2L]), error = function(e) NA_real_)
					}
				}
				if (!is.finite(beta_r)) {
					fit_r = .fit_standard_weibull_aft_from_matrix(
						y = y_r, dead = dead_r, X = X_r, estimate_only = FALSE,
						jitter_seed = private$effective_draw_seed()
					)
					if (!is.null(fit_r) && is.finite(fit_r$beta)) { beta_r = fit_r$beta; ssq_r = fit_r$ssq %||% NA_real_ }
				}
			}
			# Pooling (v1.0.6-TODO-158): weights from this draw's own variances, as in
			# shared() (v1.0.6-TODO-86 rule); a half without a usable variance is
			# dropped. It used to pool with the observed data's cached variances, or
			# 50/50 when that cache was empty (a duplicate or a reused worker after
			# its per-draw reset), so observed and permuted statistics differed.
			kk_ivwc_pool_halves(beta_m, ssq_m, beta_r, ssq_r)$beta
		},
		filtered_covariate_candidates = function(X = as.matrix(private$get_X())){
			if (ncol(X) == 0L) return(list(matrix(nrow = nrow(X), ncol = 0L)))

			# Ensure no linearly dependent columns first
			res = drop_linearly_dependent_cols(X)
			X_reduced = res$M
			if (ncol(X_reduced) == 0L) return(list(matrix(nrow = nrow(X), ncol = 0L)))

			# Generate candidates by dropping highly correlated columns at various thresholds
			thresholds = c(0.99, 0.9, 0.7)
			candidates = list(X_reduced)
			for (thresh in thresholds) {
				X_try = drop_highly_correlated_cols(X_reduced, threshold = thresh)$M
				# Simple way to avoid duplicates in the list
				is_new = TRUE
				for (c in candidates) {
					if (ncol(c) == ncol(X_try) && all(colnames(c) == colnames(X_try))) {
						is_new = FALSE
						break
					}
				}
				if (is_new) candidates[[length(candidates) + 1L]] = X_try
			}
			candidates
		},
		design_matrix_candidates = function(){
			if (!is.null(private$cached_values$clayton_design_candidates)){
				return(private$cached_values$clayton_design_candidates)
			}
			candidates = list()
			# Case 1: no covariates
			if (ncol(as.matrix(private$get_X())) == 0L){
				Xcand = matrix(private$w, ncol = 1)
				colnames(Xcand) = "w"
				candidates = list(Xcand)
			} else {
				cov_candidates = private$filtered_covariate_candidates()
				for (X in cov_candidates){
					M = matrix(private$w, ncol = 1)
					colnames(M) = "w"
					if (ncol(X) > 0){
						M = cbind(M, X)
					}
					# v1.0.7-TODO-251: shared kernel, treatment required; the AFT intercept is
					# implicit, so a covariate set aliased with it is dropped too.
					reduced = edi_reduce_preserve_cols(M, 1L, implicit_intercept = TRUE, treatment_col = 1L, self = self, private = private)
					if (isTRUE(reduced$rank_deficient)) M = M[, sort(unique(c(1L, reduced$keep))), drop = FALSE]
					candidates[[length(candidates) + 1L]] = M
				}
			}
			private$cached_values$clayton_design_candidates = candidates
			candidates
		},
		shared = function(estimate_only = FALSE){
			if (kk_ivwc_cache_is_current(private, estimate_only, full_fit_cached = TRUE)) return(invisible(NULL))
			KKstats = kk_ivwc_match_stats(private)
			fit_and_pool_kk_ivwc_halves(private, KKstats,
				private$clayton_copula_for_matched_pairs(estimate_only = FALSE),
				private$weibull_for_reservoir(estimate_only = FALSE),
				cache_se = TRUE)
		},
		clayton_copula_for_matched_pairs = function(estimate_only = FALSE){
			split = split_kk_matched_reservoir_idx(private$m, private$n)
			m_vec = split$m_vec
			i_matched = split$matched_idx
			if (length(i_matched) == 0L) return(invisible(NULL))
			X_data = private$get_X()
			X_matched = X_data[i_matched, , drop = FALSE]
			X_fit = cbind(w = private$w[i_matched], X_matched)
			n_params = ncol(X_fit) + 2L
			# Fit using optimized helper
			fit = .fit_clayton_weibull_aft(
				y = private$y[i_matched],
				dead = private$dead[i_matched],
				X = X_fit,
				pair_id = m_vec[i_matched],
				estimate_only = estimate_only,
				optimization_alg = private$optimization_alg,
				starts = if (!is.null(private$get_fit_warm_start_for_length("params", n_params))) 
				             list(private$get_fit_warm_start_for_length("params", n_params)) else NULL,
				warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
				jitter_seed = private$effective_draw_seed()
			)

			if (!is.null(fit) && is.finite(fit$beta)){
				private$cached_values$beta_T_matched = fit$beta
				private$cached_values$ssq_beta_T_matched = if (estimate_only) NA_real_ else fit$ssq
				private$best_X_colnames_matched = colnames(X_fit)
				if (!is.null(fit$best_par) && length(fit$best_par) >= 3L)
					private$cached_vc_params_matched = as.numeric(tail(fit$best_par, 2L))
			}
		},
		weibull_for_reservoir = function(estimate_only = FALSE){
			KKstats = private$cached_values$KKstats
			y_r    = KKstats$y_reservoir
			w_r    = KKstats$w_reservoir
			m_vec_safe = private$m
			if (is.null(m_vec_safe)) m_vec_safe = rep(0L, private$n)
			m_vec_safe[is.na(m_vec_safe)] = 0L
			dead_r = private$dead[m_vec_safe == 0]
			X_r    = as.matrix(KKstats$X_reservoir)
			# KKstats$X_reservoir carries no column names, so best_X_colnames_reservoir
			# used to be c("w", "", ...) and the randomization statistic's
			# fixed-sigma reservoir refit, which selects covariates by name, silently
			# dropped every covariate (v1.0.6-TODO-158). Name them after get_X().
			X_names = colnames(private$get_X())
			if (is.null(colnames(X_r)) && length(X_names) == ncol(X_r)) colnames(X_r) = X_names
			# Candidate reduced design matrices for the reservoir
			candidates = list()
			if (ncol(X_r) == 0L){
				Xcand = matrix(w_r, ncol = 1)
				colnames(Xcand) = "w"
				candidates = list(Xcand)
			} else {
				cov_candidates = private$filtered_covariate_candidates(X_r)
				for (X in cov_candidates){
					M = matrix(w_r, ncol = 1)
					colnames(M) = "w"
					if (ncol(X) > 0){
						M = cbind(M, X)
					}
					# v1.0.7-TODO-251: shared kernel, treatment required; the AFT intercept is
					# implicit, so a covariate set aliased with it is dropped too.
					reduced = edi_reduce_preserve_cols(M, 1L, implicit_intercept = TRUE, treatment_col = 1L, self = self, private = private)
					if (isTRUE(reduced$rank_deficient)) M = M[, sort(unique(c(1L, reduced$keep))), drop = FALSE]
					candidates[[length(candidates) + 1L]] = M
				}
			}
			for (Xcand in candidates){
				n_params = ncol(Xcand) + 1L
				fit = .fit_standard_weibull_aft_from_matrix(
					y = y_r,
					dead = dead_r,
					X = Xcand,
					estimate_only = estimate_only,
					starts = if (!is.null(private$get_fit_warm_start_for_length("params", n_params)))
					             list(private$get_fit_warm_start_for_length("params", n_params)) else NULL,
					warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
					jitter_seed = private$effective_draw_seed()
				)
				if (!is.null(fit) && is.finite(fit$beta) && (estimate_only || (is.finite(fit$ssq) && fit$ssq > 0))){
					private$cached_values$beta_T_reservoir = fit$beta
					private$cached_values$ssq_beta_T_reservoir = fit$ssq
					private$best_X_colnames_reservoir = colnames(Xcand)
					X_r_int = cbind("(Intercept)" = 1, as.matrix(Xcand))
					res_log_s = tryCatch(
							fast_weibull_regression_cpp(
								y = y_r, dead = dead_r,
							X    = X_r_int,
							estimate_only = TRUE
						),
						error = function(e) NULL
					)
					if (!is.null(res_log_s) && isTRUE(res_log_s$converged))
						private$cached_vc_params_reservoir = as.numeric(res_log_s$log_sigma)
					return(invisible(NULL))
				}
			}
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
		# @description Compute the Clayton-copula survival asymptotic p-value for
		#   the treatment effect using the fitted frailty/dependence model. See
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for shared p-value
		#   semantics.
		# @param delta                                   The null difference to test against. Default is 0.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			edi_asymp_pval_from_shared_s_and_df(private, delta)
		}
		)
	)

#' Clayton Copula / Standard Weibull Compound Inference for KK Designs
#'
#' This class implements a compound estimator for KK matching-on-the-fly designs with
#' survival responses using a Clayton copula with Weibull AFT margins for matched
#' pairs and a standard Weibull AFT model for the reservoir. The two treatment-effect
#' estimates (on the log-time ratio scale) are combined by inverse-variance weighting.
#'
#' @details
#' \strong{Frailty distribution.} The Clayton copula for a matched pair,
#' \code{S(t1,t2) = (S1(t1)^-theta + S2(t2)^-theta - 1)^(-1/theta)} with Weibull
#' margins \code{S_i}, is exactly the closed-form bivariate survival function
#' obtained by multiplying two conditionally-independent Weibull hazards by a
#' shared \strong{gamma} frailty term \code{Z ~ Gamma(1/theta, 1/theta)} and
#' integrating \code{Z} out analytically (Clayton 1978; Oakes 1989); \code{theta}
#' is the frailty variance / dependence parameter (see \code{ClaytonWeibullLikelihood}
#' in \code{fast_survival_models_optim.cpp}, which builds the likelihood from the
#' per-subject Weibull cumulative hazards \code{H1, H2}). This is the classic
#' textbook Weibull-gamma shared-frailty model, fit here in its closed form (no
#' numerical integration required) rather than as an AFT Gaussian-random-intercept
#' model.
#'
#' This is a different (and equally standard) frailty assumption from the
#' \strong{log-normal}-frailty Weibull AFT GLMM implemented by
#' \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyNormalIVWC]{InferenceSurvivalGLMMWeibullFrailtyNormalIVWC}} /
#' \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyNormalOneLik]{InferenceSurvivalGLMMWeibullFrailtyNormalOneLik}},
#' which instead places a Gaussian random intercept on the log-time (AFT) scale and
#' integrates it out by Gauss-Hermite quadrature. Prefer this Clayton-copula class
#' for the classic gamma-frailty / proportional-hazards dependence structure;
#' prefer the Weibull-frailty class for a Gaussian-random-intercept / GLMM-style
#' dependence structure.
#'
#' \strong{Legacy class.} Not fully tested in \code{comprehensive_tests.R}.
#'
#' \strong{No Bayesian bootstrap.} The Clayton/Weibull fitter takes no case weights, so this class does not
#' offer the Bayesian bootstrap (\code{supports_bayesian_bootstrap()} is \code{FALSE}).
#' Its other resampling methods are unaffected.
#'
#' @references
#' Clayton DG (1978). "A Model for Association in Bivariate Life Tables and
#' Its Application in Epidemiological Studies of Familial Tendency in Chronic
#' Disease Incidence." Biometrika, 65(1), 141-151. \doi{10.2307/2335289}
#'
#' Oakes D (1989). "Bivariate Survival Models Induced by Frailties." Journal
#' of the American Statistical Association, 84(406), 487-493.
#' \doi{10.2307/2289934}
#' @seealso \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyNormalIVWC]{InferenceSurvivalGLMMWeibullFrailtyNormalIVWC}}
#'   for the corresponding log-normal-frailty IVWC estimator.
#' @export
InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC = define_inference_class(
	classname = "InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald",
		"SurvivalGLMMWeibullFrailtyLoggammaIVWC"
	),
	public = list(
	),
	private = list(
		# v1.0.6-TODO-169 (1): no Bayesian bootstrap. The class's own weighted hook
		# refit a marginal Weibull AFT surrogate (no copula, no IVW pooling), a
		# different estimator from compute_estimate() (bootstrap mean 0.55 vs
		# estimate 0.63); the Clayton/Weibull fitter takes no case weights. The
		# hook is gone, so a direct call reaches the KK compound's refusal.
		supports_bayesian_bootstrap = function() FALSE,
		# Pinned from InferenceRand -- same flattened-super$ rationale as the
		# other survival KK migrations (RandCI's Zhang dispatch never applies).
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
			"supports_bayesian_bootstrap",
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
			"shared",
			"supports_likelihood_tests",
			"max_abs_reasonable_coef",
			"optimization_alg",
			"best_par",
			"best_X_colnames",
			"cached_mod"
		)
	)
)

#' @R6method InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

#' Clayton Copula Combined-Likelihood Inference for KK Designs
#'
#' Gamma-frailty (Clayton copula) Weibull estimator; see
#' \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC]{InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC}}
#' for the frailty-distribution details and contrast with the log-normal-frailty
#' \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyNormalOneLik]{InferenceSurvivalGLMMWeibullFrailtyNormalOneLik}}
#' alternative.
#'
#' @keywords internal
# Leaf-only component source (2026-08-23, fix_inference_hierarchy.md "Static
# Cleanup" / "Ban raw component splicing"). Until 2026-08-23 this was an
# internal `...LegacyRaw` R6 generator built by a raw
# `modifyList(InferenceMixinKKPassThrough$public/private, list(...))` splice
# and self-harvested via `inference_component_source_parts()`, which forced
# the registered `SurvivalGLMMWeibullFrailtyLoggammaOneLik` component to carry the whole
# flattened KK pass-through surface (and to redeclare root-owned state). It
# is now the same plain public/private list every other OneLik component
# uses; the KK pass-through behavior arrives through the component's
# `dependencies = "KKPassThrough"`, and the historical `optimization_alg =
# "lbfgs"` default is established by `init_kk_passthrough()` through the
# root setter. The migration golden test rebuilds the legacy generator from
# this source plus the mixin, exactly as the hurdle/cond-logit OneLik goldens
# do.
SurvivalGLMMWeibullFrailtyLoggammaOneLikSource = list(
	public = list(
		#' @description Initialize KK Clayton-copula one-likelihood survival
		#'   inference and prepare the combined likelihood used by
		#'   \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik]{InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik}}.
		#' @param des_obj  	A DesignSeqOneByOne object (must be a KK design).
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose  		Whether to print progress messages.
		#' @param smart_cold_start_default   Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			private$init_kk_passthrough(des_obj)
		},
		#' @description Returns the model-specific log-time-ratio treatment estimate; see
		#'   \code{\link[EDI:Inference]{Inference}}.
		#' @param estimate_only If TRUE, skip variance component calculations.
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		# 2026-08-19 (fix_inference_hierarchy.md "Static Cleanup", "Ban
		# eval(body(Inference...))"): removed the redundant
		# `approximate_bootstrap_distribution_beta_hat_T = function(...) {
		# eval(body(InferenceMixinKKPassThrough$public$approximate_bootstrap_
		# distribution_beta_hat_T)) }` restatement -- verified no-op, same as
		# every other KK leaf this stretch: the KK pass-through
		# `approximate_bootstrap_distribution_beta_hat_T` now arrives through
		# the component's `dependencies = "KKPassThrough"` (the raw
		# `modifyList` splice was removed 2026-08-23; see the header above),
		# so no explicit re-evaluated copy is needed here.
		#' @description Duplicates this subclass while preserving fit caches; see
		#'   \code{\link[EDI:Inference]{Inference}}.
		#' @param verbose Whether the duplicate should be verbose.
		#' @param make_fork_cluster Whether the duplicate should be allowed to create a fork cluster.
		#' @return A new object of the same class with the same data; the fit caches are
		#'   reset, as in \code{\link[EDI:Inference]{Inference}}'s \code{duplicate()}.
		duplicate = function(verbose = FALSE, make_fork_cluster = FALSE){
			inf_obj = super$duplicate(verbose = verbose, make_fork_cluster = make_fork_cluster)
			inf_obj
		}
	),
	private = list(
		max_abs_reasonable_coef = 1e4,
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			# Re-read w, y, dead because they might have been transformed for randomization.
			# `y`/`dead` are NOT read from `private$des_obj_priv_int$y`/`$dead` directly: post
			# y/y_L/y_R migration, the Design's own `y` field uses NA to encode a censored
			# observation (the true time lives in y_L/y_R instead), whereas `private$y` on this
			# class -- like every other inference class, see InferenceAll's initialize() -- holds
			# the fully-observed time (event or censoring time, never NA) with `dead` as a separate
			# 0/1 indicator. Re-reading `des_obj_priv_int$y` directly (as a previous version of this
			# method did, then deriving `dead = as.numeric(!is.na(y))`) silently fed real NAs into
			# the fitter for every censored subject on every call -- found 2026-09-23 on the sibling
			# InferenceSurvivalKKLWACoxPHOneLik via a before/after randomization-pval contrast on
			# simulated data with a strong known effect (0.02, correct, with no censoring vs. 0.97,
			# silently wrong, with ~20% censoring on otherwise identical data); this class shares the
			# identical buggy snippet. Re-derive `y`/`dead` the same way Design$get_effective_time()/
			# $get_effective_dead() do instead (matching InferenceAll's own initialize() exactly).
			private$w = private$des_obj_priv_int$w
			private$y = if (private$has_general_censoring) private$des_obj$get_y() else private$des_obj$get_effective_time()
			private$dead = private$des_obj$get_effective_dead()
			private$compute_basic_match_data()
			# Fixed-VC fast path: private$best_par and private$best_X_colnames survive duplicate()
			if (!is.null(private$best_par) && length(private$best_par) >= 3L &&
			    !is.null(private$best_X_colnames) && all(is.finite(tail(private$best_par, 2L)))) {
				m_vec = private$m
				if (is.null(m_vec)) m_vec = rep(NA_integer_, private$n)
				m_vec[is.na(m_vec)] = 0L
				X_data = private$get_X()
				cov_cols = setdiff(private$best_X_colnames, "w")
				X_cand = matrix(private$w, ncol = 1L, dimnames = list(NULL, "w"))
				if (length(cov_cols) > 0L)
					X_cand = cbind(X_cand, X_data[, intersect(cov_cols, colnames(X_data)), drop = FALSE])
				X_full = cbind("(Intercept)" = 1, X_cand)
				p_full = ncol(X_full)
				vc_vals = as.numeric(tail(private$best_par, 2L))
				pair_idx_r = .complete_pair_index_matrix(m_vec)
				singleton_rows_r = setdiff(seq_len(private$n), sort(unique(as.vector(pair_idx_r)))) - 1L
				pair_idx_0 = if (nrow(pair_idx_r) > 0L) pair_idx_r - 1L else matrix(0L, 0L, 2L)
				warm = private$get_fit_warm_start_for_length("params", p_full + 2L)
				if (is.null(warm) || length(warm) != p_full + 2L)
					warm = c(rep(0, p_full), vc_vals)
				fit_fast = tryCatch(
					fast_clayton_weibull_aft_optim_cpp(
						X               = as.matrix(X_full),
						y               = as.numeric(private$y),
						dead            = as.numeric(private$dead),
						pair_idx        = pair_idx_0,
						singleton_rows  = as.integer(singleton_rows_r),
						warm_start_params = warm,
						estimate_only   = TRUE,
						optimization_alg = private$optimization_alg,
						fixed_idx       = as.integer(c(p_full + 1L, p_full + 2L)),
						fixed_values    = vc_vals
					),
					error = function(e) NULL
				)
				if (!is.null(fit_fast) && isTRUE(fit_fast$converged)) {
					b_w = as.numeric(fit_fast$params[2L])
					if (is.finite(b_w) && abs(b_w) <= private$max_abs_reasonable_coef)
						return(b_w)
				}
			}
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		get_standard_error = function(){
			private$shared()
			as.numeric(private$cached_values$s_beta_hat_T)
		},
		get_degrees_of_freedom = function() Inf,
		supports_likelihood_tests = function(){
			TRUE
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X = ctx$X
			y = as.numeric(ctx$y)
			dead = as.numeric(ctx$dead)
			pair_idx = ctx$pair_idx
			singleton_rows = ctx$singleton_rows
			j_treat = as.integer(ctx$j_treat %||% 1L)
			start_len = length(ctx$start %||% numeric(0))
			list(
				X = X,
				y = y,
				dead = dead,
				pair_idx = pair_idx,
				singleton_rows = singleton_rows,
				j = j_treat,
				full_fit = private$cached_mod$best_fit %||% private$cached_mod,
				fit_null = function(delta, start = NULL){
					warm_start_params = start %||% private$get_fit_warm_start_for_length("params", start_len)
					if (length(warm_start_params) == 0L) warm_start_params = ctx$start
					warm_fisher = private$get_fit_warm_start_fisher(start_len)
					# TODO-121 third batch: robust to the log-theta -> -Inf (no-frailty)
					# boundary, where the native kernel's likelihood is NaN.
					.clayton_weibull_null_fit_robust(
						X = X, y = y, dead = dead,
						pair_idx = pair_idx, singleton_rows = singleton_rows,
						j = j_treat, delta = delta,
						warm_start_params = warm_start_params,
						warm_start_fisher_info = warm_fisher,
						optimization_alg = private$optimization_alg,
						jitter_seed = private$effective_draw_seed()
					)
				},
				extract_start = function(fit){
					as.numeric(fit$params %||% fit$par %||% fit$best_par)
				},
				score = function(fit){
					params = as.numeric(fit$params %||% fit$par %||% fit$best_par)
					as.numeric(fit$score %||% get_clayton_weibull_aft_score_cpp(X, y, dead, pair_idx, singleton_rows, params))
				},
				# v1.1.0-TODO-25: per-cluster (pair / singleton) scores for the robust score / LR (edi_robust_cluster_pieces())
				robust_cluster_parts = function(fit) private$wald_cluster_parts(params = as.numeric(fit$params %||% fit$par %||% fit$best_par)),
				observed_information = function(fit){
					params = as.numeric(fit$params %||% fit$par %||% fit$best_par)
					as.matrix(fit$observed_information %||% fit$information %||% -get_clayton_weibull_aft_hessian_cpp(X, y, dead, pair_idx, singleton_rows, params))
				},
				fisher_information = function(fit){
					params = as.numeric(fit$params %||% fit$par %||% fit$best_par)
					as.matrix(fit$information %||% fit$observed_information %||% -get_clayton_weibull_aft_hessian_cpp(X, y, dead, pair_idx, singleton_rows, params))
				},
				information = function(fit){
					params = as.numeric(fit$params %||% fit$par %||% fit$best_par)
					as.matrix(fit$information %||% fit$observed_information %||% -get_clayton_weibull_aft_hessian_cpp(X, y, dead, pair_idx, singleton_rows, params))
				},
				neg_loglik = function(fit){
					as.numeric(fit$neg_loglik %||% fit$neg_ll %||% fit$value)
				}
			)
		},
		filtered_covariate_candidates = function(){
			X = as.matrix(private$get_X())
			if (ncol(X) == 0L) return(list(matrix(nrow = private$n, ncol = 0L)))

			# Ensure no linearly dependent columns first
			res = drop_linearly_dependent_cols(X)
			X_reduced = res$M
			if (ncol(X_reduced) == 0L) return(list(matrix(nrow = private$n, ncol = 0L)))

			# Generate candidates by dropping highly correlated columns at various thresholds
			thresholds = c(0.99, 0.9, 0.7)
			candidates = list(X_reduced)
			for (thresh in thresholds) {
				X_try = drop_highly_correlated_cols(X_reduced, threshold = thresh)$M
				# Simple way to avoid duplicates in the list
				is_new = TRUE
				for (c in candidates) {
					if (ncol(c) == ncol(X_try) && all(colnames(c) == colnames(X_try))) {
						is_new = FALSE
						break
					}
				}
				if (is_new) candidates[[length(candidates) + 1L]] = X_try
			}
			candidates
		},
		shared = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			if (!is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (is.null(private$cached_values$KKstats)){
				private$compute_basic_match_data()
			}
			KKstats = private$cached_values$KKstats
			m   = KKstats$m
			nRT = KKstats$nRT
			nRC = KKstats$nRC
			m_vec = private$m
			if (is.null(m_vec)) m_vec = rep(NA_integer_, private$n)
			m_vec[is.na(m_vec)] = 0L
			# Optimization candidates
			w_only = matrix(private$w, ncol = 1); colnames(w_only) = "w"
			if (ncol(as.matrix(private$get_X())) == 0L){
				candidates = list(w_only)
			} else {
				cov_candidates = private$filtered_covariate_candidates()
				candidates = list()
				for (X_cov in cov_candidates){
					if (ncol(X_cov) == 0L){
						M = w_only
					} else {
						M = matrix(private$w, ncol = 1)
						colnames(M) = "w"
						M = cbind(M, X_cov)
						# v1.0.7-TODO-251: shared kernel, treatment required; the AFT intercept is
						# implicit, so a covariate set aliased with it is dropped too.
						reduced = edi_reduce_preserve_cols(M, 1L, implicit_intercept = TRUE, treatment_col = 1L, self = self, private = private)
						if (isTRUE(reduced$rank_deficient)) M = M[, sort(unique(c(1L, reduced$keep))), drop = FALSE]
						colnames(M)[1] = "w"
					}
					candidates[[length(candidates) + 1L]] = M
				}
				candidates[[length(candidates) + 1L]] = w_only
			}
			# v1.0.7-TODO-287: a separated treatment has no estimate, with the covariates or in the smaller fits below.
			if (!isTRUE(private$has_general_censoring) &&
					isTRUE(edi_treatment_separated(cbind(1, candidates[[1L]]), private$dead, 2L, "survival"))) {
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_weibull_frailty_extreme_treatment_coefficient")
				return(invisible(NULL))
			}
			for (X in candidates){
				n_params = ncol(X) + 2L
				fit = .fit_clayton_weibull_aft(
					y = private$y,
					dead = private$dead,
					X = X,
					pair_id = m_vec,
					include_singletons = TRUE,
					estimate_only = estimate_only,
					starts = if (!is.null(private$get_fit_warm_start_for_length("params", n_params))) 
					             list(private$get_fit_warm_start_for_length("params", n_params)) else NULL,
					warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
					jitter_seed = private$effective_draw_seed()
				)
				if (!is.null(fit) && is.finite(fit$beta) && (isTRUE(estimate_only) || (is.finite(fit$ssq) && fit$ssq > 0))){
					private$cached_values$beta_hat_T = fit$beta
					private$cached_values$s_beta_hat_T = if (is.finite(fit$ssq) && fit$ssq > 0) sqrt(fit$ssq) else NA_real_
					private$cached_values$theta = fit$theta
					private$best_par = fit$best_par
					private$best_X_colnames = colnames(X)
					private$cached_mod = fit
					private$set_fit_warm_start(fit$best_par, "params", fisher = fit$fisher_information)
					pair_idx = .complete_pair_index_matrix(m_vec) - 1L
					singleton_rows = if (length(pair_idx) > 0L) setdiff(seq_len(length(private$y)), sort(unique(as.vector(pair_idx + 1L)))) - 1L else seq_len(length(private$y)) - 1L
					# .fit_clayton_weibull_aft() prepends "(Intercept)" to X before
					# fitting (helper_survival_fits.R), so fit$best_par is parameterized
					# on the intercept-augmented matrix. The likelihood-test context must
					# store that same matrix (and point j_treat at "w"'s column within it,
					# now 2 instead of 1) or fit_null()'s refits run on a different,
					# non-nested model than the full fit -- see inference_continuous_ols.R
					# for the same X_full/j_treat=2L pattern used elsewhere.
					X_ctx = cbind("(Intercept)" = 1, X)
					private$cached_values$likelihood_test_context = list(
						X = X_ctx,
						y = as.numeric(private$y),
						dead = as.numeric(private$dead),
						pair_idx = pair_idx,
						singleton_rows = singleton_rows,
						start = fit$best_par,
						j_treat = 2L
					)
					return(invisible(NULL))
				}
			}
			# v1.1.0-TODO-321: every candidate design failed in the C++ multistart (no R optim fallback any more).
			edi_cache_nonestimable_estimate_and_warn(self, private, "kk_weibull_frailty_loggamma_fit_failed")
		},
		supports_lik_ratio_param_bootstrap = function() TRUE,
		simulate_under_lik_null = function(spec, delta, null_fit){
			par = as.numeric(null_fit$par %||% null_fit$params %||% null_fit$b)
			if (!all(is.finite(par))) return(NULL)
			p = ncol(spec$X)
			if (length(par) < p + 2L) return(NULL)
			b_null = par[seq_len(p)]
			log_sigma = par[p + 1L]
			log_theta = par[p + 2L]
			sigma = exp(log_sigma)
			theta = exp(log_theta)
			if (!is.finite(sigma) || sigma <= 0 || !is.finite(theta) || theta <= 0) return(NULL)
			X = spec$X
			y_obs = as.numeric(spec$y)
			dead_obs = as.numeric(spec$dead)
			pair_idx = spec$pair_idx      # 0-indexed pairs matrix (n_pairs x 2)
			singleton_rows = spec$singleton_rows  # 0-indexed singleton row indices
			n = nrow(X)
			mu = as.numeric(X %*% b_null)
			T_sim = rep(NA_real_, n)
			# Simulate paired subjects via Clayton survival copula
			if (length(pair_idx) > 0L){
				pair_mat = as.matrix(pair_idx) + 1L  # convert to 1-indexed
				for (k in seq_len(nrow(pair_mat))){
					i1 = pair_mat[k, 1L]; i2 = pair_mat[k, 2L]
					U1 = runif(1L)
					W  = runif(1L)
					inner = (W * U1^(theta + 1L))^(-theta / (theta + 1L)) - U1^(-theta) + 1
					inner = max(inner, .Machine$double.xmin)
					U2 = inner^(-1 / theta)
					U2 = min(max(U2, .Machine$double.xmin), 1 - .Machine$double.xmin)
					T_sim[i1] = exp(mu[i1]) * (-log(max(U1, .Machine$double.xmin)))^sigma
					T_sim[i2] = exp(mu[i2]) * (-log(max(U2, .Machine$double.xmin)))^sigma
				}
			}
			# Simulate singleton subjects via marginal Weibull
			if (length(singleton_rows) > 0L){
				sg_idx = singleton_rows + 1L  # convert to 1-indexed
				for (i in sg_idx){
					U = runif(1L)
					T_sim[i] = exp(mu[i]) * (-log(max(U, .Machine$double.xmin)))^sigma
				}
			}
			if (!all(is.finite(T_sim)) || any(T_sim <= 0)) return(NULL)
			C_i = ifelse(dead_obs == 0, y_obs, Inf)
			y_sim = pmin(T_sim, C_i)
			dead_sim = as.numeric(T_sim <= C_i)
			if (!all(is.finite(y_sim)) || any(y_sim <= 0)) return(NULL)
			j = spec$j
			warm_full = c(as.numeric(par))
			full_res = tryCatch(
				fast_clayton_weibull_aft_optim_cpp(
					X = X, y = y_sim, dead = dead_sim,
					pair_idx = pair_idx, singleton_rows = singleton_rows,
					warm_start_params = warm_full,
					estimate_only = FALSE,
					optimization_alg = private$optimization_alg
				),
				error = function(e) NULL
			)
			if (is.null(full_res) || !isTRUE(full_res$converged)) return(NULL)
			full_par = as.numeric(full_res$par %||% full_res$params %||% full_res$b)
			if (length(full_par) < j || !is.finite(full_par[j])) return(NULL)
			list(
				full_fit = full_res,
				fit_null = function(d, start = NULL){
					warm = start %||% full_par
					tryCatch(
						.clayton_weibull_null_fit_robust(
							X = X, y = y_sim, dead = dead_sim,
							pair_idx = pair_idx, singleton_rows = singleton_rows,
							j = j, delta = d,
							warm_start_params = warm,
							optimization_alg = private$optimization_alg,
							jitter_seed = private$effective_draw_seed()
						),
						error = function(e) NULL
					)
				},
				neg_loglik = function(fit) as.numeric(fit$neg_loglik %||% fit$neg_ll %||% fit$value)
			)
		},
		# @description Uses the shared asymptotic confidence-interval contract; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param alpha                                   The confidence level in the computed
		#   confidence interval is 1 - \code{alpha}. The default is 0.05.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			# TODO-121: dispatch on the testing type (was: always Wald).
			edi_likelihood_asymp_ci(private, alpha, {
				private$shared()
				private$compute_z_or_t_ci_from_s_and_df(alpha)
			})
		},
		# @description Compute the one-likelihood Clayton-copula survival
		#   asymptotic p-value for the treatment effect using the fitted dependence
		#   model. See \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param delta                                   The null difference to test against. Default is 0.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			# TODO-121: dispatch on the testing type (was: always Wald).
			edi_likelihood_asymp_pval(private, delta, {
				private$shared()
				private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
			})
		}
	)
)

# Refs: v1.4.0-TODO-23; DECISION-v1.1.0-TODO-311c; DECISION-v1.1.0-TODO-300f
#' One-Likelihood Clayton-Copula Weibull AFT Inference for KK Survival Designs
#'
#' Estimates a treatment log-time-ratio \eqn{\beta_T} for right-censored
#' survival outcomes collected under a KK matching-on-the-fly design
#' (\code{\link[EDI:DesignSeqOneByOneKK14]{DesignSeqOneByOneKK14}} or
#' subclass) by maximizing a single combined likelihood: matched-pair
#' survival times are modeled with a Weibull accelerated-failure-time (AFT)
#' margin joined by a Clayton copula (dependence parameter \eqn{\theta})
#' to account for within-pair correlation induced by shared matching
#' covariates, while unmatched reservoir subjects are modeled by the same
#' Weibull AFT margin marginally (no dependence term). All subjects share
#' one treatment coefficient, estimated jointly.
#'
#' \strong{Estimand.} \eqn{\beta_T}, the treatment coefficient of a Weibull
#' AFT model \eqn{\log T = \beta_0 + \beta_T W + X\beta + \sigma\epsilon}
#' with \eqn{\epsilon} extreme-value-distributed; \eqn{\exp(\hat\beta_T)}
#' is the treatment-vs-control survival-time ratio (an acceleration
#' factor). This is a distinct scale from the log hazard ratio reported by
#' Cox-based KK survival classes.
#'
#' \strong{Model.} \code{.fit_clayton_weibull_aft()} jointly optimizes the
#' AFT regression coefficients, the Weibull shape (\eqn{\log\sigma}), and
#' the Clayton copula dependence parameter (\eqn{\log\theta}) by direct
#' maximum likelihood over the combined matched-pair-copula /
#' reservoir-marginal log-likelihood; right-censoring enters as the usual
#' survival contribution (density for observed failures, survival function
#' for censored times). \code{likelihood_tier = "full"}, so a parametric
#' likelihood bootstrap (\code{simulate_under_lik_null}, which draws new
#' pair times from the fitted Clayton copula and new singleton times from
#' the marginal Weibull) is available alongside Wald inference. The fit is a
#' C++ multistart over the dependence parameter, with no fallback to another
#' optimizer: covariate sets are tried from the full one down to treatment only,
#' and if no start converges for any of them the estimate is reported as not
#' estimable (\code{NA}, reason \code{kk_weibull_frailty_loggamma_fit_failed})
#' with a warning.
#'
#' \strong{Small samples.} The score test rejects somewhat too often
#' in moderate samples, even when the model is correct (about 6.3\% at a
#' nominal 5\% with n = 200 on matched pairs, against about 5\% for Wald and
#' likelihood-ratio). Forcing \eqn{\beta_T = \delta} lowers the fitted
#' within-pair dependence, and with it the information used to scale the
#' score, exactly when the data show an effect. The excess shrinks as n
#' grows. From about n = 200, prefer the Wald (default) or likelihood-ratio
#' test and intervals. At n = 50 the Wald test also rejects too often, with or
#' without covariates: up to about 9\% at a nominal 5\% level, with intervals
#' covering as little as about 91\%; it is close to nominal by n = 200. With
#' samples this small, use a larger sample or a randomization or bootstrap
#' test.
#'
#' \strong{Score test on the observed information.} The score test uses the
#' observed information, and in small samples it rejects a true null more often
#' than the likelihood-ratio test: in a null study at n = 50 with about 20\%
#' censoring (300 draws), 8.7\% against 7.3\% at a nominal 5\% level. Prefer the
#' likelihood-ratio test (\code{edi_asymp(test = "lik_ratio")}) or its
#' approximate Bartlett correction
#' (\code{edi_asymp(test = "lik_ratio_bartlett_approx")}). A score test on the
#' expected information is planned for EDI v1.4.0 (see the EDI roadmap on GitHub).
#'
#' \strong{Treatment-only fits on matched designs.} Omitting prognostic
#' covariates that the design balances can leave residual heterogeneity in
#' the Weibull margins. The model-based tests can then reject too often,
#' including in large samples. This was observed in treatment-only
#' calibration cells for KK14 and KK21.
#'
#' \strong{Assumptions.} Weibull AFT margin correctly specified; Clayton
#' copula correctly captures within-pair dependence (a positive-dependence,
#' single-parameter Archimedean copula); independent censoring given
#' covariates; a KK matching-on-the-fly design supplying the matched/
#' reservoir partition.
#'
#' \strong{No Bayesian bootstrap.} The Clayton/Weibull fitter takes no case weights, so this class does not
#' offer the Bayesian bootstrap (\code{supports_bayesian_bootstrap()} is \code{FALSE}).
#' Its other resampling methods are unaffected.
#'
#' @references
#' Clayton, D. G. (1978). "A model for association in bivariate life tables
#' and its application in epidemiological studies of familial tendency in
#' chronic disease incidence." \emph{Biometrika}, 65(1), 141-151.
#' \doi{10.1093/biomet/65.1.141}. (Clayton1978 in \code{REFERENCES.md}.)
#'
#' Oakes, D. (1989). "Bivariate survival models induced by frailties."
#' \emph{Journal of the American Statistical Association}, 84(406),
#' 487-493. \doi{10.1080/01621459.1989.10478795}. (Oakes1989 in
#' \code{REFERENCES.md}.)
#'
#' @seealso Analogous Python API for AFT/copula survival models:
#'   \href{https://lifelines.readthedocs.io/en/latest/fitters/regression/WeibullAFTFitter.html}{lifelines
#'   WeibullAFTFitter}, \href{https://sdv.dev/Copulas/}{copulas}.
#'   \href{https://en.wikipedia.org/wiki/Copula_(probability_theory)}{Copula
#'   (probability theory)} (orientation).
#' @examples
#' \donttest{
#' des = DesignSeqOneByOneKK14$new(n = 20, response_type = 'survival')
#' for (i in 1:20) {
#'   des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' des$add_all_subject_responses(rexp(20))
#' inf = InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik$new(des)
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
#' At \code{delta != 0} it tests the log-time sharp null \eqn{Y_i(1) = Y_i(0) e^{\delta}}
#', the one the default randomization CI inverts: event and censoring times are
#' shifted alike (the censoring indicators unchanged); right-censored data only, and the null fit is refit on the
#' imputed control times \eqn{Y_i e^{-\delta W_i}}, which do not depend on the assignment either. Transformed
#' responses are refused.
#' Here \eqn{r_i = \partial \log L / \partial \eta_i} of the Clayton-copula
#' Weibull AFT likelihood at the null fit; a dependence parameter at the
#' independence boundary is fitted as its limit (the Weibull AFT). Right-censored
#' data only (general censoring refuses with reason
#' \code{rand_score_frailty_requires_right_censoring}).
#' The null fit is computed in C++ (the package's own kernels, never
#' glmmTMB / geepack) and polished to a stationary point; when it is not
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
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))} inverts this test on
#' one set of \code{r} reference allocations shared by every \eqn{\delta} (all \code{r} draws at every
#' \eqn{\delta}; a \eqn{\delta} costs one null fit and a dot product per draw). The scores are not linear in
#' \eqn{\delta}, so each bound is searched: outward from the estimate by doubling steps, then bisection to
#' \code{pval_epsilon} times a standard-error guess, reporting the rejected end of the final bracket. The
#' interval is for the log time ratio \eqn{\delta}.
#' @eval rd_small_sample_section("InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik")
#' @export
# Migrated 2026-08-19 (fix_inference_hierarchy.md "Full-Likelihood
# Estimators" / "KK And IVWC Estimators"): see
# InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLikLegacyRaw's comment above.
InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik = define_inference_class(
	classname = "InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"SurvivalGLMMWeibullFrailtyLoggammaOneLik"
	),
	public = list(
	),
	private = list(
		# v1.0.6-TODO-158: no Bayesian bootstrap. Without a weighted refit of this
		# estimator the replicate fell through to the KK compound's generic
		# mean-difference fallback, a different estimator from compute_estimate();
		# the Clayton/Weibull fitter takes no case weights.
		supports_bayesian_bootstrap = function() FALSE,
		# Pinned from InferenceRand -- same flattened-super$ rationale as every
		# other survival KK migration this stretch.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-9): the score randomization statistic's null
		# scores, the Clayton-copula Weibull AFT on the design's pairs on the null design (kk_clayton_rand_score_residuals());
		# right-censored data only.
		rand_score_residuals = function(delta = 0) {
			kk_frailty_rand_score_refuse_general_censoring(self, private)
			rand_score_at_delta(self, private, "kk_clayton", function() kk_clayton_rand_score_residuals(private), delta)
		}
		,
		# v1.1.0-TODO-294 plan TODO-11: edi_wald(se = "CR0" / "CR0b" / "CR1") on KK designs, the cluster sandwich of the
		# Clayton-copula Weibull AFT likelihood (the log-gamma frailty; clayton_weibull_aft_cluster_sandwich_parts_cpp(),
		# plan TODO-22; clusters = the pairs and the reservoir subjects); params [beta incl. intercept, log sigma, log theta],
		# log theta held at its estimate at log theta <= -5 or at its clamp 6 (DECISION-v1.1.0-TODO-294am pending).
		# v1.1.0-TODO-25: `params` (default the class fit's) evaluates the parts at another fit, a null fit of the robust
		# score / LR (the spec's robust_cluster_parts()), so those tests and the Wald CR types share one layout.
		wald_cluster_parts = function(params = NULL){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(ctx$start)) return(edi_wald_cluster_parts(private, NULL))
			params = as.numeric(params %||% ctx$start)
			X = as.matrix(ctx$X)
			if (length(params) != ncol(X) + 2L) return(edi_wald_cluster_parts(private, NULL))
			j = as.integer(ctx$j_treat %||% 2L)
			P = ctx$pair_idx
			P = if (length(P)) matrix(as.integer(P), ncol = 2L) else matrix(0L, 0L, 2L)
			sp = tryCatch(clayton_weibull_aft_cluster_sandwich_parts_cpp(X, as.numeric(ctx$y), as.numeric(ctx$dead), P,
				as.integer(ctx$singleton_rows), params), error = function(e) NULL)
			edi_wald_random_effect_parts(private, sp, n_rows = length(ctx$y), j = j, estimate = params[j])
		}
	),
	metadata = list(likelihood_tier = "full"),
	overrides = list(
		public = c(
			"initialize",
			"compute_estimate",
			"compute_estimate_with_bootstrap_weights",
			"duplicate"
		),
		private = c(
			"check_testing_type_private",
			"compute_rand_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
			"get_supported_testing_types_private",
			"approximate_bootstrap_distribution_beta_hat_T_private",
			"supports_bayesian_bootstrap",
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
			"get_degrees_of_freedom",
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

#' @R6method InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL
