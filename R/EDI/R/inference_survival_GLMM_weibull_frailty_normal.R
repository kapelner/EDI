#' Abstract class for Weibull Frailty / Standard Weibull Compound Inference
#'
#' This class implements a compound estimator for KK matching-on-the-fly designs with
#' survival responses using a Weibull AFT GLMM for matched pairs.
#' The matched-pair component uses a shared log-normal random intercept per pair,
#' fitted by the package's native Rcpp likelihood optimizer. The reservoir component uses standard Weibull AFT regression.
#' The two treatment-effect estimates are combined by inverse-variance weighting.
#'
#' @details
#' This compound estimator accounts for the dependence within matched pairs by
#' modeling it as a shared frailty.
#'
#' \strong{Frailty distribution.} The matched-pair likelihood is an AFT
#' (accelerated failure time) parameterization, \code{log(T) = X beta + u +
#' sigma_eps * epsilon}, where \code{epsilon} is standard extreme-value (giving
#' Weibull margins) and the pair-shared random intercept \code{u} is Gaussian,
#' \code{u ~ N(0, sigma_u^2)}. On the natural time scale this is a multiplicative
#' \strong{log-normal} frailty, \code{exp(u)}. A Gaussian random effect has no
#' closed-form marginal likelihood under a Weibull baseline, so the pair
#' likelihood is evaluated by Gauss-Hermite quadrature (\code{fast_weibull_frailty_cpp})
#' rather than in closed form.
#'
#' This is a different (and equally standard) frailty assumption from the classic
#' \strong{gamma}-frailty Weibull model (Clayton 1978; Vaupel, Manton & Stallard
#' 1979; Hougaard 2000), which multiplies the hazard (not the AFT error) by a
#' shared \code{Gamma(1/theta, 1/theta)} term and has a closed-form marginal
#' survival function via the frailty's Laplace transform. That model is implemented
#' in this package as the \strong{Clayton copula} of
#' \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC]{InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC}} /
#' \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik]{InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik}}
#' (the Clayton copula with Weibull margins is exactly the closed-form bivariate
#' survival function obtained by integrating a shared gamma frailty out of two
#' conditionally-independent Weibull hazards). Prefer this log-normal-frailty class
#' for a Gaussian-random-intercept / GLMM-style dependence structure; prefer the
#' Clayton-copula class for the classic gamma-frailty / proportional-hazards
#' dependence structure.
#'
#' \strong{Univariate} (\code{ncol(as.matrix(private$X)) == 0}): uses the native
#' Rcpp Weibull frailty likelihood with \code{formula = survival::Surv(y, dead) ~ w}
#' and a pair-level random intercept.
#'
#' \strong{Multivariate} (\code{ncol(as.matrix(private$X)) > 0}): fits the same
#' native Rcpp likelihood with covariate adjustment, dropping rank-deficient
#' columns when needed.
#'
#' @seealso \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC]{InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC}}
#'   for the corresponding gamma-frailty (Clayton copula) IVWC estimator.
#' @keywords internal
# Static leaf source (2026-08-18 migration, fix_inference_hierarchy.md "KK And
# IVWC Estimators", same reshaping as SurvivalGLMMWeibullFrailtyLoggammaIVWC): this block
# previously defined the abstract base `InferenceAbstractGLMMWeibullFrailtyNormalIVWC`
# on `InferenceKKPassThroughCompoundNoParamBootstrap` (self-harvested into the
# registered component via inference_component_source_parts()), whose only
# descendant was the thin `InferenceSurvivalGLMMWeibullFrailtyNormalIVWC` leaf (an
# optimization_alg setter + delegation, self-harvested as the separate
# now-deleted ...IVWCLeaf component). Abstract + leaf are merged into this
# static source; the leaf's factory call sits where the concrete R6 class used
# to be, further down this file. The abstract's `eval(body(...))` bootstrap
# override and its pure-passthrough public `duplicate` were both dropped
# (same verified-no-op/passthrough argument as the Clayton IVWC migration).
SurvivalGLMMWeibullFrailtyNormalIVWCSource = list(
	public = list(
		#' @description Initialize KK Weibull-frailty IVWC survival inference and
		#'   prepare matched/reservoir parametric survival components used by
		#'   \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyNormalIVWC]{InferenceSurvivalGLMMWeibullFrailtyNormalIVWC}}.
		#' @param des_obj  	A DesignSeqOneByOne object (must be a KK design).
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose  		Whether to print progress messages.
		#' @param optimization_alg Optimization algorithm to use.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, optimization_alg = NULL){
			# The concrete leaf's optimization_alg setter, then the old
			# abstract's body. The abstract's smart_cold_start_default parameter
			# was never exposed by the leaf's delegating initialize, so it is
			# pinned NULL below (the merged signature keeps the leaf's public
			# API shape).
			self$set_optimization_alg(optimization_alg)
			super$initialize(des_obj = des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = NULL)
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
	),
	private = list(
		is_a_kk_weibull_frailty_ivwc = function() TRUE,
		# Copied verbatim from InferenceMLEorKMSummaryTable (the old ladder's
		# ancestor) -- Lesson 5 (see SurvivalKKRankRegrIVWCSource): the Wald
		# component's own get_standard_error() fallback stop()s when the SE is
		# missing (shared() below has an extra early-return on cached
		# beta_hat_T and NA-out failure paths), whereas the old ladder's
		# version (this one) calls shared() and then degrades to NA_real_.
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			se = private$cached_values$s_beta_hat_T
			if (is.null(se) || length(se) != 1L) NA_real_ else se
		},
		best_par = NULL,
		best_X_colnames = NULL,
		cached_mod = NULL,
		best_X_colnames_matched = NULL,
		best_X_colnames_reservoir = NULL,
		max_abs_reasonable_coef = 1e4,
		compute_basic_match_data = function() private$compute_basic_kk_match_data_impl(),
		# Always FALSE: the IVWC class never offered the likelihood-ratio parametric bootstrap.
		supports_lik_ratio_param_bootstrap = function() FALSE,
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			# Use private fields (survive duplicate()) instead of cached_values
			if (is.null(private$best_X_colnames_matched) && is.null(private$best_X_colnames_reservoir)){
				private$shared()
			}
			if (is.null(private$best_X_colnames_matched) && is.null(private$best_X_colnames_reservoir)){
				return(self$compute_estimate(estimate_only = estimate_only))
			}
			if (is.null(private$cached_values$KKstats)){
				private$compute_basic_match_data()
			}
			KKstats = private$cached_values$KKstats
			if (is.null(KKstats)) return(NA_real_)
			m = KKstats$m
			nRT = KKstats$nRT
			nRC = KKstats$nRC
			X_data = private$get_X()
			split = split_kk_matched_reservoir_idx(private$m, private$n)
			m_vec = split$m_vec
			# Matched pairs component
			beta_m = NA_real_
			ssq_m = NA_real_
			if (m > 0 && !is.null(private$best_X_colnames_matched)){
				i_matched = split$matched_idx
				X_cov = X_data[i_matched, intersect(private$best_X_colnames_matched, colnames(X_data)), drop = FALSE]
				X_m = .weibull_frailty_design_matrix(private$w[i_matched], X_cov)
				# Fixed-VC fast path
				if (!is.null(private$cached_vc_params_matched) && all(is.finite(private$cached_vc_params_matched))) {
					p_m = ncol(X_m)
					group_m = m_vec[i_matched]
					fit_fast_m = tryCatch(
						fast_weibull_frailty_cpp(
							X = as.matrix(X_m),
							y = private$y[i_matched], dead = private$dead[i_matched],
							group_id = as.integer(group_m),
							estimate_only = FALSE,
							optimization_alg = private$optimization_alg,
							fixed_idx    = as.integer(c(p_m + 1L, p_m + 2L)),
							fixed_values = as.numeric(private$cached_vc_params_matched)
						),
						error = function(e) NULL
					)
					if (!is.null(fit_fast_m) && isTRUE(fit_fast_m$converged) && length(fit_fast_m$b) >= 1L && is.finite(fit_fast_m$b[1L])) {
						beta_m = as.numeric(fit_fast_m$b[1L])
						ssq_m = tryCatch(as.numeric(fit_fast_m$vcov[1L, 1L]), error = function(e) NA_real_)
					}
				}
				if (!is.finite(beta_m)) {
					fit_m = .fit_weibull_frailty(
						y = private$y[i_matched],
						dead = private$dead[i_matched],
						X = X_m,
						pair_id = m_vec[i_matched],
						estimate_only = FALSE,
						optimization_alg = private$optimization_alg
					)
					if (!is.null(fit_m) && is.finite(fit_m$beta)){
						beta_m = fit_m$beta
						if (!is.null(fit_m$ssq) && is.finite(fit_m$ssq) && fit_m$ssq > 0)
							ssq_m = fit_m$ssq
					}
				}
			}
			# Reservoir component
			beta_r = NA_real_
			ssq_r = NA_real_
			if (nRT > 0 && nRC > 0 && !is.null(private$best_X_colnames_reservoir)){
				i_reservoir = split$reservoir_idx
				X_cov_r = X_data[i_reservoir, intersect(private$best_X_colnames_reservoir, colnames(X_data)), drop = FALSE]
				X_r = cbind(w = private$w[i_reservoir], X_cov_r)
				# Fixed-VC fast path (Weibull regression, X must include intercept)
				if (!is.null(private$cached_vc_params_reservoir) && is.finite(private$cached_vc_params_reservoir[1L])) {
					X_r_int = cbind("(Intercept)" = 1, as.matrix(X_r))
					p_r = ncol(X_r_int)
					# The parameter vector is (coefficients, log sigma), one-based, so log
					# sigma is p_r + 1. It used to be p_r, which pinned the last coefficient
					# (the treatment coefficient when there are no covariates) to the value
					# of log sigma (v1.0.6-TODO-158).
					fit_fast_r = tryCatch(
						fast_weibull_regression_cpp(
							y = private$y[i_reservoir], dead = private$dead[i_reservoir],
							X    = X_r_int,
							estimate_only = FALSE,
							fixed_idx    = as.integer(p_r + 1L),
							fixed_values = as.numeric(private$cached_vc_params_reservoir[1L])
						),
						error = function(e) NULL
					)
					coef_fast_r = if (is.null(fit_fast_r)) NULL else (fit_fast_r$b %||% fit_fast_r$params)
					if (!is.null(fit_fast_r) && isTRUE(fit_fast_r$converged) && length(coef_fast_r) >= 2L && is.finite(coef_fast_r[2L])) {
						beta_r = as.numeric(coef_fast_r[2L])
						ssq_r = tryCatch(as.numeric(fit_fast_r$vcov[2L, 2L]), error = function(e) NA_real_)
					}
				}
				if (!is.finite(beta_r)) {
					fit_r = .fit_standard_weibull_aft_from_matrix(
						y = private$y[i_reservoir],
						dead = private$dead[i_reservoir],
						X = X_r,
						estimate_only = FALSE,
						jitter_seed = private$effective_draw_seed()
					)
					if (!is.null(fit_r) && is.finite(fit_r$beta)){
						beta_r = fit_r$beta
						if (!is.null(fit_r$ssq) && is.finite(fit_r$ssq) && fit_r$ssq > 0)
							ssq_r = fit_r$ssq
					}
				}
			}
			# Pooling (v1.0.6-TODO-158): the inverse-variance weights come from this
			# draw's own fits, as in shared() (v1.0.6-TODO-86 rule), and a half
			# without a usable variance is dropped, as shared() drops it. The
			# statistic used to pool with the observed data's variances read from
			# cached_values, or 50/50 when that cache was empty (a duplicate or a
			# reused worker after its per-draw cache reset), so the observed
			# statistic and the permuted ones were different functions of the data.
			kk_ivwc_pool_halves(beta_m, ssq_m, beta_r, ssq_r)$beta
		},
		cached_vc_params_matched = NULL,
		cached_vc_params_reservoir = NULL,
		frailty_for_matched_pairs = function(estimate_only = FALSE){
			split = split_kk_matched_reservoir_idx(private$m, private$n)
			m_vec = split$m_vec
			i_matched = split$matched_idx
			if (length(i_matched) == 0L) return(invisible(NULL))
			# [w, (Intercept), covariates...]; both leading columns are pinned so
			# the hardened QR column-dropping can only remove covariates.
			X_full = .weibull_frailty_design_matrix(
				private$w[i_matched],
				if (ncol(as.matrix(private$get_X())) == 0L) NULL else private$get_X()[i_matched, , drop = FALSE]
			)
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = c(1L, 2L),
				fit_fun = function(X_fit, keep){
					res = .fit_weibull_frailty(
						y = private$y[i_matched],
						dead = private$dead[i_matched],
						X = X_fit,
						pair_id = m_vec[i_matched],
						estimate_only = estimate_only,
						optimization_alg = private$optimization_alg
					)
					res
				},
				fit_ok = function(mod, X_fit, keep){
					if (is.null(mod) || !is.finite(mod$beta)) return(FALSE)
					if (estimate_only) return(TRUE)
					is.finite(mod$ssq) && mod$ssq > 0
				}
			)

			if (!is.null(attempt$fit)){
				private$cached_values$beta_T_matched = attempt$fit$beta
				private$cached_values$ssq_beta_T_matched = attempt$fit$ssq
				best_cols = setdiff(colnames(attempt$X), c("w", "(Intercept)"))
				private$cached_values$best_X_colnames_matched = best_cols
				private$best_X_colnames_matched = best_cols
				if (!is.null(attempt$fit$log_sigma_eps) && !is.null(attempt$fit$log_sigma_u))
					private$cached_vc_params_matched = as.numeric(c(attempt$fit$log_sigma_eps, attempt$fit$log_sigma_u))
			}
		},
		weibull_for_reservoir = function(estimate_only = FALSE){
			split = split_kk_matched_reservoir_idx(private$m, private$n)
			i_reservoir = split$reservoir_idx
			if (length(i_reservoir) == 0L) return(invisible(NULL))
			X_full = if (ncol(as.matrix(private$get_X())) == 0L){
				matrix(private$w[i_reservoir], ncol = 1L, dimnames = list(NULL, "w"))
			} else {
				cbind(w = private$w[i_reservoir], private$get_X()[i_reservoir, , drop = FALSE])
			}
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				fit_fun = function(X_fit, keep){
					res = .fit_standard_weibull_aft_from_matrix(
						y = private$y[i_reservoir],
						dead = private$dead[i_reservoir],
						X = X_fit,
						estimate_only = estimate_only,
						jitter_seed = private$effective_draw_seed()
					)
					res
				},
				fit_ok = function(mod, X_fit, keep){
					if (is.null(mod) || !is.finite(mod$beta)) return(FALSE)
					if (estimate_only) return(TRUE)
					is.finite(mod$ssq) && mod$ssq > 0
				}
			)

			if (!is.null(attempt$fit)){
				private$cached_values$beta_T_reservoir = attempt$fit$beta
				private$cached_values$ssq_beta_T_reservoir = attempt$fit$ssq
				best_cols_r = setdiff(colnames(attempt$X), "w")
				private$cached_values$best_X_colnames_reservoir = best_cols_r
				private$best_X_colnames_reservoir = best_cols_r
				X_r_int = cbind("(Intercept)" = 1, as.matrix(attempt$X))
				res_log_s = tryCatch(
					fast_weibull_regression_cpp(
						y = private$y[i_reservoir], dead = private$dead[i_reservoir],
						X    = X_r_int,
						estimate_only = TRUE
					),
					error = function(e) NULL
				)
				if (!is.null(res_log_s) && isTRUE(res_log_s$converged))
					private$cached_vc_params_reservoir = as.numeric(res_log_s$log_sigma)
			}
		},
		shared = function(estimate_only = FALSE){
			if (kk_ivwc_cache_is_current(private, estimate_only, full_fit_cached = TRUE)) return(invisible(NULL))
			KKstats = kk_ivwc_match_stats(private)
			if (is.null(KKstats)) return(invisible(NULL))
			fit_and_pool_kk_ivwc_halves(private, KKstats,
				private$frailty_for_matched_pairs(estimate_only = FALSE),
				private$weibull_for_reservoir(estimate_only = FALSE),
				cache_se = TRUE)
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
		# @description Compute the Weibull-frailty asymptotic p-value for the
		#   treatment effect using the fitted parametric survival likelihood. See
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param delta                                   The null difference to test against. Default is 0.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			edi_asymp_pval_from_shared_s_and_df(private, delta)
		}
	)
)

#' Abstract class for Weibull Frailty Combined-Likelihood Inference
#'
#' One-likelihood (combined matched-pair + reservoir) analog of
#' \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyNormalIVWC]{InferenceSurvivalGLMMWeibullFrailtyNormalIVWC}}:
#' same Weibull-AFT-with-log-normal-random-intercept (Gaussian, Gauss-Hermite
#' quadrature) frailty assumption for matched pairs, but the matched-pair and
#' reservoir contributions are fit as a single combined likelihood rather than
#' combined by inverse-variance weighting. See
#' \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyNormalIVWC]{InferenceSurvivalGLMMWeibullFrailtyNormalIVWC}}
#' for the frailty-distribution details and its contrast with the gamma-frailty
#' Clayton copula model implemented by
#' \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik]{InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik}}.
#'
#' @seealso \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik]{InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik}}
#'   for the corresponding gamma-frailty (Clayton copula) combined-likelihood estimator.
#' @keywords internal
# Leaf-only component source (2026-08-23, fix_inference_hierarchy.md "Static
# Cleanup" / "Ban raw component splicing"). Until 2026-08-23 this abstract
# was an internal `...LegacyRaw` R6 generator built by a raw
# `modifyList(InferenceMixinKKPassThrough$public/private, list(...))` splice
# and self-harvested via `inference_component_source_parts()`, so the
# registered `SurvivalGLMMWeibullFrailtyNormalOneLik` component carried the whole
# flattened KK pass-through surface (and redeclared root-owned state). It is
# now the same plain public/private list every other OneLik component uses;
# KK pass-through behavior arrives through `dependencies = "KKPassThrough"`,
# and the historical `optimization_alg = "lbfgs"` default is established by
# `init_kk_passthrough()` through the root setter (the concrete leaf's own
# `initialize` still calls `set_optimization_alg()` first, as before). The
# two `super$compute_asymp_confidence_interval_private`/`super$compute_asymp_two_
# sided_pval` fallback calls (reaching InferenceAsympLik's generic switch
# dispatch) remain rewritten to `self$..._generic()` aliases -- see
# InferenceIncidKKCondLogitOneLik's Source header comment for that rationale.
# The migration golden test rebuilds the legacy generators from these
# sources plus the mixin, exactly as the hurdle/cond-logit OneLik goldens do.
SurvivalGLMMWeibullFrailtyNormalOneLikSource = list(
	public = list(
		#' @description Initialize KK Weibull-frailty one-likelihood survival
		#'   inference and prepare the combined parametric survival likelihood used by
		#'   \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyNormalOneLik]{InferenceSurvivalGLMMWeibullFrailtyNormalOneLik}}.
		#' @param des_obj A completed KK survival design object.
		#' @param model_formula Optional formula for covariate adjustment.
		#' @param verbose Whether to print progress messages.
		#' @param optimization_alg Optimization algorithm to use.
		#' @param smart_cold_start_default Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, optimization_alg = NULL, smart_cold_start_default = NULL){
			self$set_optimization_alg(optimization_alg, allow_irls = FALSE)
			super$initialize(des_obj = des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			private$init_kk_passthrough(des_obj)
		},
		#' @description Returns the model-specific combined-likelihood treatment estimate; see
		#'   \code{\link[EDI:InferenceAsympLik]{InferenceAsympLik}}.
		#' @param estimate_only If \code{TRUE}, skip variance component calculations.
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared_combined_likelihood(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		#' @description Recomputes the one-likelihood Weibull-frailty treatment
		#'   estimate under Bayesian-bootstrap weights.
		#' @param subject_or_block_weights Subject-, block-, cluster-, or matched-set
		#'   bootstrap weights.
		#' @param estimate_only If \code{TRUE}, cache only the weighted point
		#'   estimate. Otherwise, also cache the cluster-robust surrogate-fit
		#'   standard error for studentized Bayesian-bootstrap inference.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			if (weights_are_effectively_constant(row_weights)) {
				beta_hat_T = as.numeric(self$compute_estimate(estimate_only = estimate_only))[1L]
				if (is.finite(beta_hat_T)) {
					private$cached_values$beta_hat_T = beta_hat_T
					return(private$cached_values$beta_hat_T)
				}
			}
			X_cov = private$get_X()
			# v1.0.7-TODO-187: the columns the full fit kept; a weighted fit on collinear covariates is singular.
			kept_cols = private$best_X_colnames
			if (!is.null(kept_cols)) X_cov = as.matrix(X_cov)[, intersect(kept_cols, colnames(X_cov)), drop = FALSE]
			X_fit = if (ncol(as.matrix(X_cov)) > 0) cbind(treatment = private$w, X_cov) else matrix(private$w, ncol = 1, dimnames = list(NULL, "treatment"))
			m_vec = private$m
			if (is.null(m_vec)) m_vec = rep(NA_integer_, private$n)
			m_vec[is.na(m_vec)] = 0L
			cluster_ids = m_vec
			res_idx = which(cluster_ids == 0L)
			if (length(res_idx) > 0L) {
				max_m = max(cluster_ids)
				cluster_ids[res_idx] = max_m + seq_along(res_idx)
			}
			fit = weighted_weibull_bootstrap_surrogate_fit(private$y, private$dead, X_fit, row_weights, cluster = cluster_ids)
			private$cached_values$beta_hat_T = if (is.null(fit)) NA_real_ else as.numeric(fit$beta_hat)
			private$cached_values$s_beta_hat_T = if (!estimate_only && !is.null(fit)) as.numeric(fit$se_bootstrap) else NA_real_
			private$cached_values$beta_hat_T
		}
		# 2026-08-19 (fix_inference_hierarchy.md "Static Cleanup", "Ban
		# eval(body(Inference...))"): removed the redundant
		# `approximate_bootstrap_distribution_beta_hat_T = function(...) {
		# eval(body(InferenceMixinKKPassThrough$public$approximate_bootstrap_
		# distribution_beta_hat_T)) }` restatement -- verified no-op, same as
		# every other KK leaf this stretch and the identical fix in
		# inference_survival_GLMM_weibull_frailty_loggamma.R: the KK
		# pass-through `approximate_bootstrap_distribution_beta_hat_T` now
		# arrives through the component's `dependencies = "KKPassThrough"` (the
		# raw `modifyList` splice was removed; see the header above), so no
		# explicit re-evaluated copy is needed here.
	),
	private = list(
		# Generic-`self$`-aliased overrides -- see this file's header comment.
		compute_asymp_confidence_interval_generic = InferenceAsympLik$private_methods$compute_asymp_confidence_interval_private,
		compute_asymp_two_sided_pval_generic = InferenceAsympLik$private_methods$compute_asymp_two_sided_pval_private,
		is_a_kk_weibull_frailty_one_lik = function() TRUE,
		max_abs_reasonable_coef = 1e4,
		shared_combined_likelihood = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			private$clear_nonestimable_state()
			if (is.null(private$cached_values$KKstats)){
				private$compute_basic_match_data()
			}
			if (sum(private$dead) == 0L){
				private$cache_nonestimable_estimate("kk_weibull_frailty_no_events")
				return(invisible(NULL))
			}
			m_vec = private$m
			if (is.null(m_vec)) m_vec = rep(NA_integer_, private$n)
			m_vec[is.na(m_vec)] = 0L
			group_id = m_vec
			res_idx = which(group_id == 0L)
			if (length(res_idx) > 0L){
				max_m = if (any(group_id > 0L)) max(group_id) else 0L
				group_id[res_idx] = max_m + seq_along(res_idx)
			}
			# [w, (Intercept), covariates...] -- see .weibull_frailty_design_matrix
			# for why the intercept is mandatory. `w` stays column 1 so the
			# b[1L] / j_treat = 1L reads below are unchanged; the intercept is a
			# required column so the hardened QR column-dropping can't remove it.
			X_full = .weibull_frailty_design_matrix(
				private$w,
				if (ncol(as.matrix(private$get_X())) == 0L) NULL else private$get_X()
			)
			if (!isTRUE(private$has_general_censoring) && isTRUE(edi_treatment_separated(X_full, private$dead, 1L, "survival"))) { # v1.0.7-TODO-287
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_weibull_frailty_extreme_treatment_coefficient")
				return(invisible(NULL))
			}
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = c(1L, 2L),
				fit_fun = function(X_fit){
					fast_weibull_frailty_cpp(
						X = as.matrix(X_fit),
						y = private$y,
						dead = private$dead,
						group_id = as.integer(group_id),
						estimate_only = estimate_only,
						optimization_alg = private$optimization_alg
					)
				},
				fit_ok = function(res, X_fit, keep){
					if (is.null(res) || !isTRUE(res$converged)) return(FALSE)
					beta = as.numeric(res$b[1L])
					if (!is.finite(beta) || abs(beta) > private$max_abs_reasonable_coef) return(FALSE)
					if (estimate_only) return(TRUE)
					se = tryCatch(sqrt(as.numeric(res$ssq_b_T)), error = function(e) NA_real_)
					is.finite(se) && se > 0 && se <= private$max_abs_reasonable_coef
				}
			)
			res = attempt$fit
			# Keep a converged, bounded estimate when only variance failed.
			beta = as.numeric(res$b)[1L]
			if (!is.null(res) && (!isFALSE(attempt$fit_accepted) ||
					(isTRUE(res$converged) && is.finite(beta) && abs(beta) <= private$max_abs_reasonable_coef))){
				private$cached_values$best_X_colnames = setdiff(colnames(attempt$X), c("w", "(Intercept)"))
				private$best_X_colnames = private$cached_values$best_X_colnames # the bootstrap refits run with their own cached_values
				private$cached_mod = res
				if (!is.null(res$log_sigma_eps) && !is.null(res$log_sigma_u))
					private$cached_vc_params = as.numeric(c(res$log_sigma_eps, res$log_sigma_u))
				private$cached_values$likelihood_test_context = list(
					X = attempt$X,
					y = private$y,
					dead = private$dead,
					group_id = group_id,
					j_treat = 1L
				)
				private$cached_values$beta_hat_T = as.numeric(res$b[1L])
				if (!estimate_only){
					if (isFALSE(attempt$fit_accepted)) {
						private$cache_nonestimable_se("kk_weibull_frailty_combined_variance_unusable")
					} else {
						private$cached_values$s_beta_hat_T = sqrt(as.numeric(res$ssq_b_T))
					}
				}
				return(invisible(NULL))
			}
			private$cache_nonestimable_estimate("kk_weibull_frailty_combined_fit_failed")
			invisible(NULL)
		},
		supports_likelihood_tests = function() TRUE,
		get_likelihood_test_spec = function(){
			private$shared_combined_likelihood(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			if (!is.finite(as.numeric(private$cached_mod$neg_loglik %||% NA_real_))) return(NULL)
			X_fit = ctx$X
			y = as.numeric(ctx$y)
			dead = as.numeric(ctx$dead)
			group_id = as.integer(ctx$group_id)
			j_treat = as.integer(ctx$j_treat %||% 1L)
			p = ncol(X_fit)
			list(
				X = X_fit, y = y, dead = dead, j = j_treat,
				group_id = group_id,
				full_fit = private$cached_mod,
				fit_null = function(delta, start = NULL){
					warm = start %||% private$get_fit_warm_start_for_length("params", p + 2L)
					fast_weibull_frailty_cpp(
						X = X_fit, y = y, dead = dead,
						group_id = group_id,
						warm_start_params = warm,
						estimate_only = FALSE,
						optimization_alg = private$optimization_alg,
						fixed_idx = j_treat, fixed_values = delta
					)
				},
				extract_start = function(fit){
					c(as.numeric(fit$b), as.numeric(fit$log_sigma_eps), as.numeric(fit$log_sigma_u))
				},
				score = function(fit) as.numeric(fit$score %||% rep(NA_real_, p + 2L)),
				# v1.1.0-TODO-25: per-cluster scores for the robust score / LR (edi_robust_cluster_pieces())
				robust_cluster_parts = function(fit) private$wald_cluster_parts(params = c(as.numeric(fit$b), as.numeric(fit$log_sigma_eps), as.numeric(fit$log_sigma_u))),
				observed_information = function(fit){
					m = fit$observed_information
					if (!is.null(m) && is.matrix(m)) as.matrix(m) else matrix(NA_real_, p + 2L, p + 2L)
				},
				neg_loglik = function(fit) as.numeric(fit$neg_loglik %||% fit$neg_ll)
			)
		},
		get_standard_error = function(){
			private$shared_combined_likelihood()
			as.numeric(private$cached_values$s_beta_hat_T)
		},
		get_degrees_of_freedom = function() Inf,
		supports_lik_ratio_param_bootstrap = function() TRUE,
		simulate_under_lik_null = function(spec, delta, null_fit){
			p = ncol(spec$X)
			b_null = as.numeric(null_fit$b)
			if (length(b_null) < p || !all(is.finite(b_null))) return(NULL)
			log_sigma_eps = as.numeric(null_fit$log_sigma_eps)
			log_sigma_u = as.numeric(null_fit$log_sigma_u)
			if (!is.finite(log_sigma_eps) || !is.finite(log_sigma_u)) return(NULL)
			sigma_eps = exp(log_sigma_eps)
			sigma_u = exp(log_sigma_u)
			X = spec$X
			group_id = spec$group_id
			n = nrow(X)
			K = max(group_id)
			u_g = rnorm(K, 0, sigma_u)
			mu = as.numeric(X %*% b_null) + u_g[group_id]
			T_sim = rweibull(n, shape = 1 / sigma_eps, scale = exp(mu))
			if (!all(is.finite(T_sim)) || any(T_sim <= 0)) return(NULL)
			y_obs = as.numeric(spec$y)
			dead_obs = as.numeric(spec$dead)
			C_i = ifelse(dead_obs == 0, y_obs, Inf)
			y_sim = pmin(T_sim, C_i)
			dead_sim = as.numeric(T_sim <= C_i)
			if (!all(is.finite(y_sim)) || any(y_sim <= 0)) return(NULL)
			j = spec$j
			full_res = tryCatch(
				fast_weibull_frailty_cpp(
					X = X, y = y_sim, dead = dead_sim,
					group_id = group_id,
					estimate_only = FALSE,
					optimization_alg = private$optimization_alg
				),
				error = function(e) NULL
			)
			if (is.null(full_res) || length(full_res$b) < j || !is.finite(full_res$b[j]) || !is.finite(as.numeric(full_res$neg_loglik %||% NA_real_))) return(NULL)
			list(
				full_fit = full_res,
				fit_null = function(d, start = NULL){
					warm = start %||% c(as.numeric(full_res$b), as.numeric(full_res$log_sigma_eps), as.numeric(full_res$log_sigma_u))
					tryCatch(
						fast_weibull_frailty_cpp(
							X = X, y = y_sim, dead = dead_sim,
							group_id = group_id,
							warm_start_params = warm,
							estimate_only = FALSE,
							optimization_alg = private$optimization_alg,
							fixed_idx = j, fixed_values = d
						),
						error = function(e) NULL
					)
				},
				neg_loglik = function(fit) as.numeric(fit$neg_loglik %||% fit$neg_ll)
			)
		},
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
			if (is.null(private$cached_values$best_X_colnames)){
				private$shared_combined_likelihood(estimate_only = TRUE)
			}
			if (is.null(private$cached_values$best_X_colnames)) return(NA_real_)
			m_vec = private$m
			if (is.null(m_vec)) m_vec = rep(NA_integer_, private$n)
			m_vec[is.na(m_vec)] = 0L
			group_id = m_vec
			res_idx = which(group_id == 0L)
			if (length(res_idx) > 0L){
				max_m = if (any(group_id > 0L)) max(group_id) else 0L
				group_id[res_idx] = max_m + seq_along(res_idx)
			}
			X_data = private$get_X()
			X_covs = X_data[, intersect(private$cached_values$best_X_colnames, colnames(X_data)), drop = FALSE]
			X_full = .weibull_frailty_design_matrix(private$w, X_covs)
			p_ncol = ncol(X_full)
			if (!is.null(private$cached_vc_params) && all(is.finite(private$cached_vc_params))) {
				fit_fast = tryCatch(
					fast_weibull_frailty_cpp(
						X = as.matrix(X_full),
						y = private$y, dead = private$dead,
						group_id = as.integer(group_id),
						estimate_only = TRUE,
						optimization_alg = private$optimization_alg,
						fixed_idx    = as.integer(c(p_ncol + 1L, p_ncol + 2L)),
						fixed_values = as.numeric(private$cached_vc_params)
					),
					error = function(e) NULL
				)
				if (!is.null(fit_fast) && isTRUE(fit_fast$converged) && length(fit_fast$b) >= 1L && is.finite(fit_fast$b[1L]))
					return(as.numeric(fit_fast$b[1L]))
			}
			fit = tryCatch(
				fast_weibull_frailty_cpp(
					X = as.matrix(X_full),
					y = private$y, dead = private$dead,
					group_id = as.integer(group_id),
					estimate_only = estimate_only,
					optimization_alg = private$optimization_alg
				),
				error = function(e) NULL
			)
			if (is.null(fit) || !isTRUE(fit$converged) || length(fit$b) < 1L || !is.finite(fit$b[1L])) return(NA_real_)
			as.numeric(fit$b[1L])
		},
		# @description Computes an asymptotic confidence interval for the treatment effect.
		# @param alpha Significance level; the interval has confidence level 1 - \code{alpha}. Default 0.05.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (!identical(edi_call_testing_type(private), "wald")) {
				return(private$compute_asymp_confidence_interval_generic(alpha = alpha))
			}
			private$shared_combined_likelihood(estimate_only = FALSE)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Returns a 2-sided p-value for H0: beta_T = delta.
		# @param delta Null treatment effect value.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (!identical(edi_call_testing_type(private), "wald")) {
				return(private$compute_asymp_two_sided_pval_generic(delta = delta))
			}
			private$shared_combined_likelihood(estimate_only = FALSE)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		}
	)
)

#' Weibull Frailty IVWC Inference for KK Designs
#'
#' Log-normal (Gaussian random-intercept) frailty Weibull AFT estimator. The
#' matched pairs are fit by the AFT model \code{log(T) = X beta + u +
#' sigma_eps * epsilon}, with \code{epsilon} standard extreme-value (Weibull
#' margins) and a pair-shared Gaussian random intercept \code{u ~ N(0,
#' sigma_u^2)}, i.e. a multiplicative log-normal frailty \code{exp(u)} on the
#' time scale; the pair likelihood has no closed form and is evaluated by
#' Gauss-Hermite quadrature. The reservoir is fit by a plain Weibull AFT
#' regression, and the two treatment estimates are combined by inverse-variance
#' weighting. For the classic gamma-frailty alternative (closed-form, the
#' Clayton copula with Weibull margins) see
#' \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC]{InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC}}.
#'
#' \strong{Legacy class.} Not fully tested in \code{comprehensive_tests.R}.
#' \strong{No Bayesian bootstrap.} The Weibull frailty fitter takes no case weights, so this class does not
#' offer the Bayesian bootstrap (\code{supports_bayesian_bootstrap()} is \code{FALSE}).
#' Its other resampling methods are unaffected.
#'
#' @export
# Migrated 2026-08-18 (fix_inference_hierarchy.md "KK And IVWC Estimators"):
# formerly a thin R6 leaf on the abstract base
# `InferenceAbstractGLMMWeibullFrailtyNormalIVWC`; abstract + leaf were merged into
# the static `SurvivalGLMMWeibullFrailtyNormalIVWCSource` earlier in this file and
# the separate self-harvested ...IVWCLeaf component was deleted (same
# reshaping as the Clayton copula IVWC migration).
InferenceSurvivalGLMMWeibullFrailtyNormalIVWC = define_inference_class(
	classname = "InferenceSurvivalGLMMWeibullFrailtyNormalIVWC",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald",
		"SurvivalGLMMWeibullFrailtyNormalIVWC"
	),
	public = list(
	),
	private = list(
		# v1.0.6-TODO-158: no Bayesian bootstrap. Without a weighted refit of this
		# estimator the replicate fell through to the KK compound's generic
		# mean-difference fallback, a different estimator from compute_estimate();
		# the Weibull frailty fitter takes no case weights.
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
			# KKCompound chain vs bootstrap/Wald chain: the KK-aware versions win
			# via component order, matching the old ladder's inherited behavior
			# -- the source dropped the abstract's no-op eval(body(...))
			# restatement of approximate_bootstrap_distribution_beta_hat_T and
			# its pure-passthrough duplicate.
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
			"supports_lik_ratio_param_bootstrap",
			# MLEorKM's graceful-NA version wins over the Wald component's
			# stop()-on-missing-SE fallback (Lesson 5, see the Source comment).
			"get_standard_error",
			"max_abs_reasonable_coef",
			"optimization_alg",
			"best_par",
			"best_X_colnames",
			"any_censoring",
			"m",
			"cached_mod"
		)
	)
)

#' @R6method InferenceSurvivalGLMMWeibullFrailtyNormalIVWC$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

#' Weibull Frailty Combined-Likelihood Inference for KK Designs
#'
#' Log-normal (Gaussian random-intercept) frailty Weibull AFT estimator; see
#' \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyNormalOneLik]{InferenceSurvivalGLMMWeibullFrailtyNormalOneLik}}
#' for the frailty-distribution details and contrast with the gamma-frailty
#' \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik]{InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik}}
#' (Clayton copula) alternative.
#' @keywords internal
# Leaf-only component source for the concrete class's own `initialize`
# (2026-08-23; until then an internal `...LegacyRaw` R6 generator inheriting
# the abstract `...LegacyRaw` above and self-harvested -- see the
# SurvivalGLMMWeibullFrailtyNormalOneLikSource header comment for the rationale).
SurvivalGLMMWeibullFrailtyNormalOneLikLeafSource = list(
	public = list(
		#' @description Initialize the one-likelihood Weibull-frailty inference object.
		#' @param des_obj A completed KK survival design object.
		#' @param model_formula Optional formula for covariate adjustment.
		#' @param verbose Whether to print progress messages.
		#' @param optimization_alg Optimization algorithm to use.
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, optimization_alg = NULL){
			self$set_optimization_alg(optimization_alg)
			super$initialize(des_obj = des_obj, model_formula = model_formula, verbose = verbose)
		}
	),
	private = list()
)

# Refs: v1.4.0-TODO-23; DECISION-v1.1.0-TODO-311c; DECISION-v1.1.0-TODO-300f
#' Weibull Frailty Combined-Likelihood Inference for KK Designs
#'
#' Log-normal (Gaussian random-intercept) frailty Weibull AFT estimator. Matched
#' pairs follow the AFT model \code{log(T) = X beta + u + sigma_eps * epsilon},
#' with \code{epsilon} standard extreme-value (Weibull margins) and a
#' pair-shared Gaussian random intercept \code{u ~ N(0, sigma_u^2)}, i.e. a
#' multiplicative log-normal frailty \code{exp(u)} on the time scale; the pair
#' likelihood has no closed form and is evaluated by Gauss-Hermite quadrature.
#' The matched-pair and reservoir contributions are fit as one combined
#' likelihood, not combined by inverse-variance weighting (that variant is
#' \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyNormalIVWC]{InferenceSurvivalGLMMWeibullFrailtyNormalIVWC}}).
#' For the classic gamma-frailty alternative (closed-form, the Clayton copula
#' with Weibull margins) see
#' \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik]{InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik}}.
#'
#' \strong{Small samples.} At n = 50, the score test (with or without
#' covariates) can reject a true null up to about 9\% of the time at a nominal
#' 5\% level, since its chi-squared reference is only an asymptotic
#' approximation. The excess shrinks as n grows and is close to nominal by n =
#' 200. With samples this small, use a larger sample or a randomization or
#' bootstrap test.
#'
#' \strong{Score test on the observed information.} The score test uses the
#' observed information, and in small samples it rejects a true null more often
#' than the likelihood-ratio test: in a null study at n = 50 with about 20\%
#' censoring (300 draws), 8.3\% against 5.3\% at a nominal 5\% level. Prefer the
#' likelihood-ratio test (\code{edi_asymp(test = "lik_ratio")}) or its
#' approximate Bartlett correction
#' (\code{edi_asymp(test = "lik_ratio_bartlett_approx")}). A score test on the
#' expected information is planned for EDI v1.4.0 (see the EDI roadmap on GitHub).
#' @examples
#' \donttest{
#' des = DesignSeqOneByOneKK14$new(n = 20, response_type = 'survival')
#' for (i in 1:20) {
#'   des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' des$add_all_subject_responses(rexp(20))
#' inf = InferenceSurvivalGLMMWeibullFrailtyNormalOneLik$new(des)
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
#' Here \eqn{r_i} is the posterior mean, over the pair's normal frailty, of the
#' Weibull AFT log-likelihood derivative in \eqn{\eta_i} at the null fit
#' (right-censored data only; general censoring refuses with reason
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
#' @eval rd_small_sample_section("InferenceSurvivalGLMMWeibullFrailtyNormalOneLik")
#' @export
# Migrated 2026-08-19 (fix_inference_hierarchy.md "Full-Likelihood
# Estimators" / "KK And IVWC Estimators"): see
# InferenceAbstractGLMMWeibullFrailtyNormalOneLikLegacyRaw's header comment above.
InferenceSurvivalGLMMWeibullFrailtyNormalOneLik = define_inference_class(
	classname = "InferenceSurvivalGLMMWeibullFrailtyNormalOneLik",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"SurvivalGLMMWeibullFrailtyNormalOneLikLeaf",
		"SurvivalGLMMWeibullFrailtyNormalOneLik"
	),
	public = list(
	),
	private = list(
		# Pinned from InferenceRand -- same flattened-super$ rationale as every
		# other survival KK migration this stretch.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# v1.1.0-TODO-294 plan TODO-11: edi_wald(se = "CR0" / "CR0b" / "CR1") on KK designs, the cluster sandwich of the
		# log-normal frailty Weibull's marginal likelihood (weibull_frailty_cluster_sandwich_parts_cpp(), plan TODO-22, the
		# kernel's 30-node adaptive rule); params [beta (treatment first), log sigma, log sigma_u], log sigma_u held at its estimate at its
		# boundary (DECISION-v1.1.0-TODO-294am pending).
		# v1.1.0-TODO-25: `params` (default the class fit's) evaluates the parts at another fit, a null fit of the robust
		# score / LR (the spec's robust_cluster_parts()), so those tests and the Wald CR types share one layout.
		wald_cluster_parts = function(params = NULL){
			private$shared_combined_likelihood(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			fit = private$cached_mod
			if (is.null(ctx) || is.null(fit) || (is.null(fit$params) && is.null(params))) return(edi_wald_cluster_parts(private, NULL))
			params = as.numeric(params %||% fit$params)
			X = as.matrix(ctx$X)
			if (length(params) != ncol(X) + 2L) return(edi_wald_cluster_parts(private, NULL))
			j = as.integer(ctx$j_treat %||% 1L)
			sp = tryCatch(weibull_frailty_cluster_sandwich_parts_cpp(X, as.numeric(ctx$y), as.numeric(ctx$dead), as.integer(ctx$group_id),
				params, KK_WEIBULL_FRAILTY_N_GH), error = function(e) NULL)
			edi_wald_random_effect_parts(private, sp, n_rows = length(ctx$y), j = j, estimate = params[j])
		},
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-9): the score randomization statistic's null
		# scores, the Weibull AFT with a normal frailty per pair on the null design (kk_weibull_frailty_rand_score_residuals());
		# right-censored data only.
		rand_score_residuals = function(delta = 0) {
			kk_frailty_rand_score_refuse_general_censoring(self, private)
			rand_score_at_delta(self, private, "kk_weibull_frailty", function() kk_weibull_frailty_rand_score_residuals(private), delta)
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
			"compute_asymp_two_sided_pval_private",
			"get_supported_testing_types_private",
			"approximate_bootstrap_distribution_beta_hat_T_private",
			"compute_asymp_two_sided_pval_generic",
			"compute_asymp_confidence_interval_generic",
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

#' @R6method InferenceSurvivalGLMMWeibullFrailtyNormalOneLik$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL
