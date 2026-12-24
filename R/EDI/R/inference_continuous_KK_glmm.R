#' Linear Mixed Model Inference for KK Designs with Continuous Response
#'
#' Fits a linear mixed model for continuous responses under a KK
#' matching-on-the-fly design. The matched-pair strata enter as a subject-level
#' random intercept \code{(1 | group_id)}, accounting for within-pair correlation.
#'
#' The likelihood is maximised by an internal Rcpp/L-BFGS routine that
#' requires no external packages.
#'
#' The treatment coefficient \eqn{\beta_T} is on the response's natural
#' (untransformed) scale — a mean difference, not a ratio or log-scale
#' effect. \code{likelihood_tier = "full"}:
#' likelihood-ratio, score, and Wald tests are all available when the model
#' converges (this class overrides \code{$get_likelihood_test_spec()} to
#' supply the Rcpp likelihood). When the Rcpp
#' fit does not converge the estimate is \code{NA} (reason
#' \code{"kk_glmm_fit_failed"}). Validity requires the random-intercept-per-pair
#' structure to correctly capture the design's matching dependence and the
#' usual linear mixed model assumptions (conditional normality of responses
#' and pair effects, correctly specified fixed-effects formula).
#'
#' \strong{Wald standard error.} The model standard
#' error (\code{edi_wald(se = "class_default")}) is from the inverse of the full observed information (the analytic
#' negative Hessian of the marginal log-likelihood in \eqn{(\beta, \log\sigma_e,
#' \log\sigma_b)} at the MLE), including the \eqn{\beta}-by-variance-parameter
#' terms. It can be larger than the \code{lme4::lmer(REML = FALSE)} value, which
#' conditions on the variance parameters (\eqn{(X^\top V^{-1} X)^{-1}}); the two
#' agree when \eqn{\hat\sigma_b} is away from 0 and differed by about 5\% in a
#' fit with \eqn{\hat\sigma_b} near 0. The score test uses the
#' block-diagonal (expected) information instead. The default \code{edi_wald()}
#' on a KK design uses the pair-clustered CR2 standard error with the
#' Bell-McCaffrey df instead (see the Wald standard errors section).
#'
#' \strong{Small samples.} With covariate adjustment at n = 50, the Wald test
#' can reject a true null up to about 8.5\% of the time at a nominal 5\% level
#' (intervals can cover as little as about 91.5\%), since its normal reference
#' is only an asymptotic approximation. The excess shrinks as n grows and is
#' close to nominal by n = 200. With samples this small, use a larger sample
#' or a randomization or bootstrap test.
#'
#' @seealso Comparable Python API: \href{https://www.statsmodels.org/stable/mixed_linear.html}{statsmodels MixedLM}.
#'   See also: \href{https://en.wikipedia.org/wiki/Mixed_model}{Mixed model} (Wikipedia).
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 10, response_type = 'continuous')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rnorm(10))
#' inf = InferenceContinKKGLMM$new(seq_des)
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
#' Here \eqn{r_i = [V_g^{-1}(y_g - X_g\hat\beta)]_i} at the maximum-likelihood
#' null fit of the linear mixed model. The model is additive, so
#' \code{delta != 0} is tested on the imputed control outcomes
#' \eqn{y - \delta w} (one null fit per \code{delta}), which also gives a score
#' randomization confidence interval; transformed responses are refused.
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
#' @eval rd_small_sample_section("InferenceContinKKGLMM")
#' @export
InferenceContinKKGLMM = define_inference_class("InferenceContinKKGLMM",
	inherit = Inference,
	# 2026-08-19 (fix_inference_hierarchy.md "KK And IVWC Estimators", "Migrate
	# KK GEE and GLMM classes"): flipped from the hybrid `inherit =
	# InferenceParamBootstrap` (already define_inference_class(), but still
	# R6-inheriting BayesianBootstrap/ParametricLikelihoodBootstrap instead of
	# composing them) -- same hybrid-state fix as InferenceOrdinalPropOddsRegr/
	# InferenceOrdinalAdjCatLogitRegr earlier this stretch.
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"KKGLMM"
	),
	metadata = list(likelihood_tier = "full"),
	public = list(
		#' @description Initialize inference for the linear mixed model
		#'   \eqn{Y_i = \beta_0 + \beta_T W_i + X_i^\top \gamma + b_{g(i)} +
		#'   \epsilon_i}, \eqn{b_g \sim N(0, \sigma_b^2)}, \eqn{\epsilon_i \sim
		#'   N(0, \sigma_e^2)}, where \eqn{g(i)} is subject \eqn{i}'s matched-pair
		#'   group id, \eqn{W_i} is the treatment indicator, \eqn{X_i} are
		#'   covariates, and \eqn{\beta_T} is the treatment effect (mean
		#'   difference on the response's natural scale). The random intercept
		#'   \eqn{b_g} absorbs the within-pair correlation induced by matching, so
		#'   \eqn{\beta_T}'s standard error correctly reflects the design.
		#' @param des_obj A completed \code{Design} object with a continuous response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param use_gls_fast_path Logical. If \code{TRUE} (default), use a fast GLS
		#'   estimator for randomization inference. Variance components are fitted
		#'   without treatment and reused when outcomes, nuisance covariates and
		#'   pair memberships are identical. The observed statistic and redraws use
		#'   the same rule. Set \code{FALSE} to run the full mixed-model fit instead.
		#' @param use_gls_fast_path_bootstrap Logical. If \code{TRUE}, also use the
		#'   fast GLS estimator for non-studentized bootstrap draws
		#'   (\code{estimate_only = TRUE} weighted calls).  Asymptotically valid by
		#'   the plug-in principle (VC orthogonal to beta_T in the Fisher information),
		#'   but not exact in finite samples.  Default \code{FALSE}.
		#' @param verbose Whether to print progress messages.
		#' @param smart_cold_start_default Whether to use smart cold start values.
		#' @param optimization_alg The optimization algorithm to use. Default is dispatched via policy.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, use_gls_fast_path = TRUE, use_gls_fast_path_bootstrap = FALSE, verbose = FALSE, smart_cold_start_default = NULL, optimization_alg = NULL){
			if (should_run_asserts()) {
				assertFormula(model_formula, null.ok = TRUE)
				assertFlag(use_gls_fast_path)
				assertFlag(use_gls_fast_path_bootstrap)
			}
			self$set_optimization_alg(optimization_alg, allow_irls = FALSE)
			super$initialize(des_obj, model_formula = model_formula, verbose = verbose, smart_cold_start_default = smart_cold_start_default)
			private$init_kk_glmm_shared(des_obj)
			private$use_gls_fast_path = use_gls_fast_path
			private$use_gls_fast_path_bootstrap = use_gls_fast_path_bootstrap
		},
		#' @description Fits the linear mixed model by maximum likelihood and
		#'   returns \eqn{\hat\beta_T}. The log-likelihood
		#'   \eqn{\ell(\beta, \sigma_b^2, \sigma_e^2)} is maximized directly by an
		#'   internal Rcpp/L-BFGS routine over \eqn{\beta} and the log-variance
		#'   components. If
		#'   \code{use_gls_fast_path = TRUE} and variance components are already
		#'   cached from a prior full fit, \code{estimate_only = TRUE} can solve
		#'   the generalized least-squares problem at those components. The
		#'   randomization statistic uses a separate treatment-free variance fit.
		#' @param estimate_only If TRUE, skip variance component calculations
		#'   (standard error, degrees of freedom) needed for confidence
		#'   intervals or p-values; only \eqn{\hat\beta_T} is returned.
		#' @return The treatment-effect estimate \eqn{\hat\beta_T} (the conditional mean difference from the linear mixed model), a numeric scalar,
		#'   or \code{NA_real_} when it cannot be estimated. The value is cached on the object.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			# DECISION-v1.0.7-TODO-234 (a): re-warn when handing back a cached non-estimable NA (v1.0.7-TODO-230).
			edi_warn_cached_nonestimable_estimate(self, private)
			private$cached_values$beta_hat_T
		},
		#' @description Refits the linear mixed model with subject/block-level
		#'   weights, each multiplying its matched pair's (or reservoir subject's)
		#'   marginal log-likelihood, so an integer weight equals replicating the pair
		#'   (Bayesian-bootstrap or nonparametric-bootstrap draw weights,
		#'   expanded from subject/block level to individual rows via
		#'   \code{private$expand_subject_or_block_weights_to_row_weights()}),
		#'   and returns the reweighted estimate \eqn{\hat\beta_T^{(w)}}. When
		#'   weights are effectively constant, this collapses to the unweighted
		#'   \code{compute_estimate()} call and returns the unweighted estimate
		#'   without refitting (the cached \code{df} is set to \code{Inf} and the
		#'   cached summary table is cleared). The weighted fit is
		#'   \code{private$weighted_rcpp_estimate()} (EDI's native weighted
		#'   linear mixed model). If that fit fails, the draw is nonestimable
		#'   (\code{NA}, reason \code{"kk_lmm_weighted_fit_failed"}); no other
		#'   fitter is substituted.
		#' @param subject_or_block_weights Numeric vector of nonnegative weights,
		#'   one per matched-pair group or reservoir subject (bootstrap draw
		#'   weights), expanded to per-row weights before fitting.
		#' @param estimate_only Logical. If TRUE, skip standard-error computation.
		#' @return The reweighted treatment estimate \eqn{\hat\beta_T^{(w)}}.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			if (weights_are_effectively_constant(row_weights)) {
				self$compute_estimate(estimate_only = estimate_only)
				beta_hat_T = as.numeric(private$cached_values$beta_hat_T)[1L]
				if (is.finite(beta_hat_T)) {
					private$cached_values$df = Inf
					private$cached_values$summary_table = NULL
					return(private$cached_values$beta_hat_T)
				}
			}
			rcpp_result = private$weighted_rcpp_estimate(row_weights, estimate_only = estimate_only)
			if (!is.null(rcpp_result)) {
				private$clear_nonestimable_state()
				if (is.list(rcpp_result)) {
					private$cached_values$beta_hat_T = rcpp_result$beta
					private$cached_values$s_beta_hat_T = rcpp_result$se
				} else {
					private$cached_values$beta_hat_T = as.numeric(rcpp_result)[1L]
					private$cached_values$s_beta_hat_T = NA_real_
				}
				private$cached_values$df = Inf
				private$cached_values$summary_table = NULL
				return(private$cached_values$beta_hat_T)
			}
			# v1.1.0-TODO-321: a failed native weighted fit is nonestimable; glmmTMB is never run in its place.
			private$cache_nonestimable_estimate("kk_lmm_weighted_fit_failed")
			private$cached_values$df = Inf
			private$cached_values$summary_table = NULL
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-9): the score randomization statistic's null
		# scores, the Gaussian LMM on the null design (kk_lmm_rand_score_residuals()). Additive family: under H_delta the
		# null fit runs on the imputed control outcomes y - delta w (plan TODO-13; only delta = 0 is cached).
		rand_score_residuals = function(delta = 0) continuous_rand_score_cached(private, function(y)
			kk_lmm_rand_score_residuals(private, y = y), delta),
		use_gls_fast_path = TRUE,
		use_gls_fast_path_bootstrap = FALSE,
		cached_vc_params = NULL,   # c(log_sigma_e, log_sigma_b) from last full Rcpp fit
		rand_gls_null_fit = NULL,
		# v1.1.0-TODO-294 plan TODO-11: edi_wald(se = <CR type>) on KK designs. The GLS cluster sandwich of the fixed
		# effects at the fit's variance components (gaussian_lmm_cluster_sandwich_parts_cpp(), plan TODO-22), which is
		# clubSandwich::vcovCR() on lme4::lmer(REML = FALSE): CR0a-CR3, CR2b with the fitted exchangeable covariance.
		# v1.1.0-TODO-25: `params` (default the class fit's) evaluates the parts at another fit, a null fit of the robust
		# score / LR (the spec's robust_cluster_parts()), so those tests and the Wald CR types share one layout.
		wald_cluster_parts = function(params = NULL){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			fit = private$cached_mod
			if (is.null(ctx) || is.null(fit)) return(edi_wald_cluster_parts(private, NULL))
			params = as.numeric(params %||% fit$params %||% fit$b)
			j = as.integer(ctx$j_treat)
			if (length(params) != ncol(ctx$X) + 2L) return(edi_wald_cluster_parts(private, NULL))
			sp = tryCatch(gaussian_lmm_cluster_sandwich_parts_cpp(as.matrix(ctx$X), as.numeric(ctx$y), as.integer(ctx$group_id), params),
				error = function(e) NULL)
			edi_wald_lmm_gls_parts(private, sp, j = j, estimate = params[j])
		},
		compute_randomization_worker_estimate = function(worker_state){
			theta = edi_randomization_statistic(worker_state$worker_priv, estimate_only = TRUE)
			if (isTRUE(worker_state$worker$is_nonestimable("estimate"))) return(NA_real_)
			as.numeric(theta)[1L]
		},
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			if (estimate_only && private$use_gls_fast_path && !edi_estimate_type_is_active(private)) {
				X = private$create_design_matrix()
				j = match("treatment", colnames(X))
				if (!is.na(j) && ncol(X) > 1L) {
					y = as.numeric(private$y)
					groups = as.integer(kk_glmm_group_ids(private$m, private$n))
					X_null = X[, -j, drop = FALSE]
					key = list(X = X_null, y = y, groups = groups, algorithm = private$optimization_alg)
					cached = private$rand_gls_null_fit
					if (!identical(cached$key, key)) {
						fit = tryCatch(fast_gaussian_lmm_cpp(X_null, y, groups,
							estimate_only = TRUE, optimization_alg = private$optimization_alg),
							error = function(e) { if (is_edi_control_condition(e)) stop(e); NULL })
						vc = if (isTRUE(fit$converged)) tail(fit$b, 2L) else NULL
						cached = list(key = key, vc = vc)
						private$rand_gls_null_fit = cached
					}
					if (length(cached$vc) == 2L && all(is.finite(cached$vc))) {
						beta = tryCatch(fast_gaussian_lmm_gls_cpp(X, y, groups,
							log_sigma_e = cached$vc[1L], log_sigma_b = cached$vc[2L]),
							error = function(e) { if (is_edi_control_condition(e)) stop(e); NULL })
						if (length(beta) >= j && is.finite(beta[j]) && abs(beta[j]) <= private$max_abs_reasonable_coef)
							return(as.numeric(beta[j]))
					}
				}
			}
			# A failed null fit uses the same full-fit statistic on the observed
			# assignment and redraws. Never reuse variance from a different assignment.
			gls_was_enabled = private$use_gls_fast_path
			private$use_gls_fast_path = FALSE
			on.exit(private$use_gls_fast_path <- gls_was_enabled, add = TRUE)
			self$compute_estimate(estimate_only = estimate_only)
		},
		glmm_response_type = function() "continuous",
		get_complexity_tier = function() "heavy",
		supports_likelihood_tests = function() TRUE,
		# ── Dispatch ─────────────────────────────────────────────────────────
		shared = function(estimate_only = FALSE){
			private$shared_rcpp(estimate_only)
		},
		# ── Rcpp Gaussian LMM path ────────────────────────────────────────────
		shared_rcpp = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && isTRUE(private$cached_values$s_beta_hat_T > 0)) return(invisible(NULL))
			private$clear_nonestimable_state()
			private$cached_mod = NULL
			private$cached_values$likelihood_test_context = NULL
			# ── Group IDs (same logic as fit_glmm_on_data) ───────────────────
			m_vec = private$m
			if (is.null(m_vec)) m_vec = rep(NA_integer_, private$n)
			m_vec[is.na(m_vec)] = 0L
			group_id = m_vec
			reservoir_idx = which(group_id == 0L)
			if (length(reservoir_idx) > 0L)
				group_id[reservoir_idx] = max(group_id) + seq_along(reservoir_idx)
			# ── Design matrix: (intercept, w, covariates) ────────────────────
			X_fit = private$create_design_matrix()
			# create_design_matrix uses "treatment"; Rcpp path expects "w" in the search for j_T_r
			if ("treatment" %in% colnames(X_fit))
				colnames(X_fit)[colnames(X_fit) == "treatment"] = "w"
			X_fit = as.matrix(X_fit)
			# Treatment column index (1-based in R, 0-based in C++ is handled via ssq_b_T)
			j_T_r = which(colnames(X_fit) == "w")
			if (length(j_T_r) == 0L) j_T_r = 2L   # fallback: second column
			
			start_len = ncol(X_fit) + 2L # beta + log_sigma + log_tau

			# Estimate-only calls can reuse variance components from a full fit.
			# The randomization statistic uses its own treatment-free cache above.
			if (estimate_only && isTRUE(private$use_gls_fast_path) && !is.null(private$cached_vc_params) &&
					private$cached_vc_params[2L] > -8) {
				gls_b = tryCatch(
					EDI:::fast_gaussian_lmm_gls_cpp(
						X            = X_fit,
						y            = as.numeric(private$y),
						group_id     = as.integer(group_id),
						log_sigma_e  = private$cached_vc_params[1L],
						log_sigma_b  = private$cached_vc_params[2L]
					),
					error = function(e) NULL
				)
				if (!is.null(gls_b) && all(is.finite(gls_b))) {
					beta_hat_T_gls = as.numeric(gls_b[j_T_r])
					if (is.finite(beta_hat_T_gls) && abs(beta_hat_T_gls) <= private$max_abs_reasonable_coef) {
						private$cached_values$beta_hat_T = beta_hat_T_gls
						private$cached_values$df = Inf
						return(invisible(NULL))
					}
				}
			}

			ws_args = private$get_optimal_warm_start_config(start_len)

			fit = tryCatch(
				fast_gaussian_lmm_cpp(
					X             = X_fit,
					y             = as.numeric(private$y),
					group_id      = as.integer(group_id),
					warm_start_params = ws_args$start_params,
					estimate_only = estimate_only,
					maxit         = 300L,
					eps_g         = 1e-6,
					optimization_alg = private$optimization_alg,
					warm_start_fisher_info = ws_args$warm_start_fisher_info
				),
				error = function(e) NULL
			)
			# v1.1.0-TODO-304 (owner ruling 2026-12-06, DECISION-v1.1.0-TODO-304): no glmmTMB fallback when the C++ fit
			# fails; glmmTMB is not stable enough to rescue it (slow, often unconverged, ~1 s per randomization draw).
			if (is.null(fit) || !isTRUE(fit$converged)) {
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_glmm_fit_failed")
				return(invisible(NULL))
			}
			beta_hat_T = as.numeric(fit$b[j_T_r])
			if (!is.finite(beta_hat_T) || abs(beta_hat_T) > private$max_abs_reasonable_coef) {
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_glmm_fit_failed")
				return(invisible(NULL))
			}
			private$cached_mod = fit
			p_ncol = ncol(X_fit)
			private$cached_vc_params = as.numeric(fit$b[c(p_ncol + 1L, p_ncol + 2L)])
			full_params = as.numeric(c(fit$b, fit$log_sigma, fit$log_tau))
			private$set_fit_warm_start(full_params, "params", fisher = fit$fisher_information)
			private$cached_values$likelihood_test_context = list(
				X = X_fit,
				y = as.numeric(private$y),
				group_id = as.integer(group_id),
				j_treat = j_T_r,
				start = as.numeric(fit$b)
			)
			private$cached_values$beta_hat_T = beta_hat_T
			private$cached_values$df   = Inf
			if (estimate_only) return(invisible(NULL))
			ssq = fit$ssq_b_T
			private$cached_values$s_beta_hat_T = if (!is.null(ssq) && is.finite(ssq) && ssq > 0) sqrt(ssq) else NA_real_
		}
		,
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X_fit = ctx$X
			y = as.numeric(ctx$y)
			group_id = as.integer(ctx$group_id)
			j_treat = as.integer(ctx$j_treat)
			# TODO-167: the observed Hessian at a null-restricted fit has non-zero
			# beta x variance-parameter cross terms (residuals correlate with w),
			# which made it indefinite and sent ~68% of score tests to the ridge
			# fallback with a too-small effective information (score size 0.19).
			# The Gaussian LMM's expected information is exactly block-diagonal
			# between beta and (log_sigma_e, log_sigma_b), so zero those blocks.
			block_diag_information = function(fit){
				info = as.matrix(get_gaussian_lmm_fisher_cpp(X_fit, y, group_id, as.numeric(fit$b)))
				k = ncol(X_fit)
				if (nrow(info) > k) {
					vc_idx = (k + 1L):nrow(info)
					info[seq_len(k), vc_idx] = 0
					info[vc_idx, seq_len(k)] = 0
				}
				info
			}
			list(
				X = X_fit,
				y = y,
				group_id = group_id,
				j = j_treat,
				full_fit = private$cached_mod,
				fit_null = function(delta, start = NULL){
					run_fit = function(warm_start_params){
						fast_gaussian_lmm_cpp(
							X = X_fit,
							y = y,
							group_id = group_id,
							warm_start_params = warm_start_params,
							estimate_only = FALSE,
							maxit = 300L,
							eps_g = 1e-6,
							fixed_idx = j_treat,
							fixed_values = delta,
							optimization_alg = private$optimization_alg
						)
					}
					fit = run_fit(start %||% private$get_fit_warm_start_for_length("params", length(ctx$start)) %||% ctx$start)
					if (is.null(start)) return(fit)
					# TODO-167: a warm start from another null fit can sit at
					# log_sigma_b near the sigma_b = 0 boundary, where the log-scale
					# gradient vanishes and L-BFGS reports convergence at a
					# non-optimum (LR p 0.018 at a CI endpoint). Also fit from the
					# full-fit params with beta_T = delta and keep the lower nll. Switch
					# only on a real improvement (> 1e-4): the two starts otherwise
					# differ by optimizer noise (~1e-5), which makes p(delta) jitter
					# and stalls lrt_ci_nr_cpp's Newton steps (tol_p = 1e-7).
					full_start = as.numeric(ctx$start)
					full_start[j_treat] = delta
					fit2 = tryCatch(run_fit(full_start), error = function(e) NULL)
					nll = function(f) if (is.null(f)) Inf else as.numeric(f$neg_loglik %||% f$neg_ll %||% Inf)[1L]
					if (isTRUE(nll(fit2) < nll(fit) - 1e-4)) fit2 else fit
				},
				extract_start = function(fit){
					as.numeric(fit$b)
				},
				score = function(fit){
					as.numeric(get_gaussian_lmm_score_cpp(X_fit, y, group_id, as.numeric(fit$b)))
				},
				# v1.1.0-TODO-25: per-cluster GLS scores of the fixed effects (both variance components held at the fit's,
				# as the Wald CR types) for the robust score / LR (edi_robust_cluster_pieces())
				robust_cluster_parts = function(fit) private$wald_cluster_parts(params = as.numeric(fit$b)),
				observed_information = function(fit){
					block_diag_information(fit)
				},
				fisher_information = function(fit){
					block_diag_information(fit)
				},
				information = function(fit){
					block_diag_information(fit)
				},
				neg_loglik = function(fit){
					as.numeric(fit$neg_loglik %||% fit$neg_ll)
				}
			)
		},
		# Weighted LMM fit for bootstrap iterations (native only; v1.1.0-TODO-321). NULL when it fails.
		weighted_rcpp_estimate = function(row_weights, estimate_only = TRUE){
			m_vec = private$m
			if (is.null(m_vec)) m_vec = rep(NA_integer_, private$n)
			m_vec[is.na(m_vec)] = 0L
			group_id = m_vec
			reservoir_idx = which(group_id == 0L)
			if (length(reservoir_idx) > 0L)
				group_id[reservoir_idx] = max(group_id) + seq_along(reservoir_idx)
			X_fit = private$create_design_matrix()
			if ("treatment" %in% colnames(X_fit))
				colnames(X_fit)[colnames(X_fit) == "treatment"] = "w"
			X_fit = as.matrix(X_fit)
			j_T_r = which(colnames(X_fit) == "w")
			if (length(j_T_r) == 0L) j_T_r = 2L

			# GLS fast path for non-studentized bootstrap (opt-in, default FALSE).
			# Asymptotically valid via plug-in principle; not exact in finite samples.
			if (estimate_only && isTRUE(private$use_gls_fast_path_bootstrap) && !is.null(private$cached_vc_params)) {
				gls_b = tryCatch(
					EDI:::fast_gaussian_lmm_gls_cpp(
						X            = X_fit,
						y            = as.numeric(private$y),
						group_id     = as.integer(group_id),
						log_sigma_e  = private$cached_vc_params[1L],
						log_sigma_b  = private$cached_vc_params[2L],
						weights      = as.numeric(row_weights)
					),
					error = function(e) NULL
				)
				if (!is.null(gls_b) && all(is.finite(gls_b))) {
					beta_hat_T_gls = as.numeric(gls_b[j_T_r])
					if (is.finite(beta_hat_T_gls) && abs(beta_hat_T_gls) <= private$max_abs_reasonable_coef) {
						return(beta_hat_T_gls)
					}
				}
			}

			start_len = ncol(X_fit) + 2L
			ws_args = private$get_optimal_warm_start_config(start_len)
			fit = tryCatch(
				EDI:::fast_gaussian_lmm_cpp(
					X             = X_fit,
					y             = as.numeric(private$y),
					group_id      = as.integer(group_id),
					warm_start_params = ws_args$start_params,
					estimate_only = estimate_only,
					maxit         = 300L,
					eps_g         = 1e-6,
					optimization_alg = private$optimization_alg,
					warm_start_fisher_info = ws_args$warm_start_fisher_info,
					weights       = as.numeric(row_weights)
				),
				error = function(e) NULL
			)
			if (is.null(fit) || !isTRUE(fit$converged)) return(NULL)
			beta_hat_T = as.numeric(fit$b[j_T_r])
			if (!is.finite(beta_hat_T) || abs(beta_hat_T) > private$max_abs_reasonable_coef) return(NULL)
			if (estimate_only) return(beta_hat_T)
			vcov = fit$vcov
			se = if (!is.null(vcov) && is.finite(vcov[j_T_r, j_T_r]) && vcov[j_T_r, j_T_r] > 0)
				sqrt(vcov[j_T_r, j_T_r]) else NA_real_
			list(beta = beta_hat_T, se = se)
		},
		supports_lik_ratio_param_bootstrap = function() TRUE,
		simulate_under_lik_null = function(spec, delta, null_fit){
			# fast_gaussian_lmm_cpp bundles all params in $b: c(betas, log_sigma_e, log_sigma_b)
			# (residual SD first, then pair SD; v1.0.6-TODO-178 fixed a swap here)
			p      = ncol(spec$X)
			b_all  = as.numeric(null_fit$b)
			if (length(b_all) < p + 2L) return(NULL)
			b_null    = b_all[seq_len(p)]
			sigma_e   = exp(b_all[p + 1L])
			sigma_u   = exp(b_all[p + 2L])
			X = spec$X
			group_id = spec$group_id
			n = nrow(X)
			K = max(group_id)
			u_g = rnorm(K, 0, sigma_u)
			mu = as.numeric(X %*% b_null) + u_g[group_id]
			y_sim = rnorm(n, mu, sigma_e)
			j = spec$j
			full_res = tryCatch(
				fast_gaussian_lmm_cpp(
					X = X, y = y_sim, group_id = group_id,
					estimate_only = FALSE, maxit = 300L, eps_g = 1e-6,
					optimization_alg = private$optimization_alg
				),
				error = function(e) NULL
			)
			if (is.null(full_res) || !isTRUE(full_res$converged) || !is.finite(full_res$b[j])) return(NULL)
			list(
				full_fit = full_res,
				fit_null = function(d, start = NULL){
					tryCatch(
						fast_gaussian_lmm_cpp(
							X = X, y = y_sim, group_id = group_id,
							warm_start_params = start %||% as.numeric(full_res$b),
							estimate_only = FALSE, maxit = 300L, eps_g = 1e-6,
							fixed_idx = j, fixed_values = d,
							optimization_alg = private$optimization_alg
						),
						error = function(e) NULL
					)
				},
				neg_loglik = function(fit){ as.numeric(fit$neg_loglik %||% fit$neg_ll) }
			)
		},
		# Pinned from InferenceRand -- same flattened-super$ rationale as
		# every other continuous KK migration this stretch.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# @description Computes a \eqn{1-\alpha} confidence interval for
		#   \eqn{\beta_T} using the active testing type (see
		#   the call's test (\code{edi_asymp(test = )})). Under the default Wald type it uses the
		#   fitted-model standard error with a normal or \eqn{t} critical value
		#   depending on the resolved degrees of freedom; the score, gradient,
		#   likelihood-ratio and Bartlett-corrected types invert the matching test.
		# @param alpha The confidence level of the interval is \eqn{1 -
		#   \code{alpha}}. Default \code{0.05}.
		# @return A named numeric vector of length 2 (the percentiles \code{alpha/2} and \code{1 - alpha/2}, in percent, as names), from the procedure chosen with the call's test (\code{edi_asymp(test = )}) (Wald by default). Both bounds are \code{NA} when that procedure's interval is unavailable.
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			# TODO-121: dispatch on the testing type (was: always Wald).
			switch(
				edi_call_testing_type(private),
				wald = {
					private$shared(estimate_only = FALSE)
					private$compute_z_or_t_ci_from_s_and_df(alpha)
				},
				score = private$compute_score_confidence_interval_impl(alpha),
				gradient = private$compute_gradient_confidence_interval_impl(alpha),
				lik_ratio = private$compute_lik_ratio_confidence_interval_impl(alpha),
				lik_ratio_bartlett_approx = private$compute_lik_ratio_bartlett_approx_confidence_interval_impl(alpha),
				lik_ratio_bartlett_exact = private$compute_lik_ratio_bartlett_exact_confidence_interval_impl(alpha),
				stop("Unsupported testing_type: ", edi_call_testing_type(private))
			)
		},
		# @description Computes a two-sided p-value for
		#   \eqn{H_0: \beta_T = \code{delta}} using the active testing type (Wald
		#   by default; score, gradient, likelihood-ratio and Bartlett-corrected
		#   types are also supported), the same test that
		#   \code{$compute_ci()} inverts.
		# @param delta The null treatment-effect value. Default \code{0}.
		# @return A numeric scalar two-sided p-value in \eqn{[0, 1]} from the procedure chosen with the call's test (\code{edi_asymp(test = )}) (Wald by default),
		#   or \code{NA_real_} when it is unavailable.
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			# TODO-121: dispatch on the testing type (was: always Wald).
			switch(
				edi_call_testing_type(private),
				wald = {
					private$shared(estimate_only = FALSE)
					private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
				},
				score = private$compute_score_two_sided_pval_impl(delta),
				gradient = private$compute_gradient_two_sided_pval_impl(delta),
				lik_ratio = private$compute_lik_ratio_two_sided_pval_impl(delta),
				lik_ratio_bartlett_approx = private$compute_lik_ratio_bartlett_approx_two_sided_pval_impl(delta),
				lik_ratio_bartlett_exact = private$compute_lik_ratio_bartlett_exact_two_sided_pval_impl(delta),
				stop("Unsupported testing_type: ", edi_call_testing_type(private))
			)
		}
	),
	overrides = list(
		public = c(
			"compute_estimate",
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
			"compute_rand_two_sided_pval_private",
			"get_supported_testing_types_private",
			"check_testing_type_private",
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
			"compute_randomization_worker_estimate",
			"get_supported_testing_types_impl",
			"compute_treatment_estimate_during_randomization_inference",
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
			"simulate_under_lik_null",
			"shared",
			"get_complexity_tier"
		)
	)
)
