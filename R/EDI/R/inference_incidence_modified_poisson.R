#' Modified-Poisson likelihood component source
#'
#' Source list for the \code{IncidenceModifiedPoissonLikelihood} component composed by \code{InferenceIncidModifiedPoisson}.
#'
#' @keywords internal
IncidenceModifiedPoissonLikelihoodSource = list(
	public = list(

			#' @description Initialize inference for the modified Poisson model
			#'   \eqn{\log E[Y_i \mid w_i, x_i] = \beta_0 + \beta_T w_i + x_i^\top
			#'   \gamma}; see
			#'   \code{\link[EDI:InferenceIncidModifiedPoisson]{InferenceIncidModifiedPoisson}}
			#'   for the model form and its robust/sandwich standard error. Does not
			#'   fit the model; the fit is deferred to the first call to
			#'   \code{compute_estimate()} or a method that requires it.
			#' @param des_obj A completed \code{Design} object with an incidence response.
			#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
			#'   the formula from the design object is used and its pre-computed design matrix is
			#'   reused. If a formula is provided, a new design matrix is constructed from the
			#'   design's imputed covariates.
			#' @param verbose  		Whether to print progress messages.
			#' @param harden  		Whether to apply robustness measures.
			#' @param smart_cold_start_default   Whether to use smart cold start values.
			#' @param max_abs_reasonable_coef Cap for reasonable modified-Poisson coefficients.
			#' @param max_abs_reasonable_linear_predictor Cap for reasonable fitted log means.
			#' @template return-new
			initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL, harden = TRUE, max_abs_reasonable_coef = 25, max_abs_reasonable_linear_predictor = 25){
				super$initialize(des_obj, verbose = verbose, harden = harden, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
				private$max_abs_reasonable_coef = max_abs_reasonable_coef
				private$max_abs_reasonable_linear_predictor = max_abs_reasonable_linear_predictor
				if (should_run_asserts()) {
					assertNoCensoring(private$any_censoring)
				}
		},
		#' @description Fits the modified Poisson model by maximizing the Poisson
		#'   working log-likelihood on the binary response and returns the
		#'   log-risk-ratio estimate \eqn{\hat\beta_T}.
		#' @param estimate_only If TRUE, skip standard-error computation and cache
		#'   only the point estimate; used by randomization and bootstrap resampling
		#'   paths.
		#' @return The log risk ratio \eqn{\hat\beta_T} from the modified Poisson fit, a numeric scalar, or \code{NA_real_} when the fit is not estimable.
		#'   The value is cached on the object.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		#' @description Refits the modified Poisson model with subject/block-level
		#'   weights applied to the working log-likelihood (Bayesian-bootstrap or
		#'   nonparametric-bootstrap draw weights) via
		#'   \code{\link{fast_poisson_regression_weighted_cpp}}, and returns the
		#'   reweighted log-risk-ratio estimate \eqn{\hat\beta_T^{(w)}}. Uses the
		#'   same QR column-dropping hardening and fit-reasonableness check as
		#'   \code{compute_estimate()}; a hardened-but-still-unreasonable fit is
		#'   cached as nonestimable and returns \code{NA}.
		#' @param subject_or_block_weights Row weights for the bootstrap sample.
		#' @param estimate_only If TRUE, skip the weighted robust/sandwich
		#'   variance calculation. Otherwise, cache a weighted HC0 standard error
		#'   for studentized Bayesian-bootstrap inference.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
				attempt = private$fit_with_hardened_qr_column_dropping(
					X_full = private$build_design_matrix(),
					required_cols = 2L,
					fit_fun = function(X_fit, keep){
						j_treat = match(2L, keep)
						res = fast_poisson_regression_weighted_cpp(
							X = X_fit,
							y = private$y,
						weights = row_weights,
						warm_start_beta = private$get_fit_warm_start_for_length("beta", ncol(X_fit)),
						smart_cold_start = private$smart_cold_start_default,
						warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X_fit))
					)
					ssq_b_j = NA_real_
					if (!estimate_only && !is.null(res$mu) && !is.null(res$XtWX)) {
						weighted_resid = (as.numeric(private$y) - as.numeric(res$mu)) * sqrt(row_weights)
						ssq_b_j = robust_sandwich_variance_from_xtwx_cpp(
							X = X_fit,
							residuals = weighted_resid,
							XtWX = res$XtWX,
							j = j_treat
						)
					}
					list(b = res$b, ssq_b_j = ssq_b_j, j_treat = j_treat, mod = res, XtWX = res$XtWX)
					},
					fit_ok = function(mod, X_fit, keep){
						private$is_modified_poisson_fit_reasonable(mod, X_fit, match(2L, keep))
					}
				)
				private$cached_mod = attempt$fit$mod %||% attempt$fit
				j_treat = match(2L, attempt$keep)
				if (!isTRUE(private$is_modified_poisson_fit_reasonable(attempt$fit, attempt$X, j_treat))) {
					private$cache_nonestimable_estimate("modified_poisson_weighted_fit_unavailable")
					private$cached_values$beta_hat_T = NA_real_
					private$cached_values$s_beta_hat_T = NA_real_
					return(NA_real_)
				}
			private$cached_values$beta_hat_T = as.numeric(attempt$fit$b[j_treat])
			ssq = attempt$fit$ssq_b_j
			private$cached_values$s_beta_hat_T = if (!is.null(ssq) && is.finite(ssq) && ssq > 0) sqrt(ssq) else NA_real_
				private$set_fit_warm_start(
				as.numeric(attempt$fit$b),
				"beta",
				fisher = attempt$fit$XtWX %||% attempt$fit$fisher_information
			)
			private$cached_values$beta_hat_T
		}
	),
	private = list(
			# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-4): the score randomization hook read by
			# the shared compute_score_rand_pval(). Null fit: the Poisson working model of y on [1 | X] (no treatment
			# column); r_i = y_i - mu_i (C++ incidence_null_unit_scores_cpp()). The robust variance only rescales T.
			rand_score_residuals = function() count_rand_score_cached(private, "incid_modified_poisson", function() incidence_rand_score_glm(private, "poisson")),
			best_X_colnames = NULL,
			cached_mod = NULL,
			max_abs_reasonable_coef = 25,
			max_abs_reasonable_linear_predictor = 25,
			build_design_matrix = function(){
				X_cov = private$get_X()
				if (is.null(X_cov) || ncol(X_cov) == 0) {
				X = cbind(`(Intercept)` = 1, treatment = private$w)
			} else {
				X = cbind(`(Intercept)` = 1, treatment = private$w, X_cov)
			}
			X
		},
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			if (is.null(private$best_X_colnames)){
				private$shared(estimate_only = TRUE)
			}
			if (is.null(private$best_X_colnames)){
				return(self$compute_estimate(estimate_only = estimate_only))
			}
			X_cols = private$best_X_colnames
			X_data = private$get_X()
			if (length(X_cols) == 0L){
				X = cbind(1, private$w)
			} else {
				X_cov = X_data[, intersect(X_cols, colnames(X_data)), drop = FALSE]
				X = cbind(1, treatment = private$w, X_cov)
			}
			fit_observed = function(warm_beta, warm_fisher){
				tryCatch(
					fast_poisson_regression_cpp(
						X = X, y = as.numeric(private$y),
						warm_start_beta = warm_beta,
						smart_cold_start = private$smart_cold_start_default,
						warm_start_fisher_info = warm_fisher,
						estimate_only = TRUE
					),
					error = function(e) {
						if (is_edi_control_condition(e)) stop(e)
						NULL
					}
				)
			}
			fit_usable = function(res){
				!is.null(res) && is.finite(res$b[2]) &&
					isTRUE(private$is_modified_poisson_fit_reasonable(res, X, 2L))
			}
			warm_beta = private$get_fit_warm_start_for_length("beta", ncol(X))
			warm_fisher = private$get_fit_warm_start_fisher(ncol(X))
			res = fit_observed(warm_beta, warm_fisher)
			# v1.0.7-TODO-239: retry without the stored Fisher (the state a fresh
			# object has), then cold; see InferenceIncidLogRegr's identical step.
			if (!fit_usable(res) && !is.null(warm_fisher)) res = fit_observed(warm_beta, NULL)
			if (!fit_usable(res) && !is.null(warm_beta)) res = fit_observed(NULL, NULL)

			if (!fit_usable(res)){
				return(NA_real_)
			}
			# The estimate-only kernel omits XtWX. Keep the Fisher warm start
			# for chained refits, using the same floor and cap as the full fit.
			fisher = NULL
			if (isTRUE(private$fit_warm_start_enabled)) {
				mu = pmax(exp(pmin(as.numeric(X %*% res$b), 700)), 1e-10)
				fisher = crossprod(X, X * mu)
			}
			private$set_fit_warm_start(res$b, "beta", fisher = fisher)
			as.numeric(res$b[2])
		},
		supports_reusable_bootstrap_worker = function(){
			TRUE
		},
		supports_lik_ratio_param_bootstrap = function(){
			FALSE
		},
		supports_likelihood_tests = function(){
			FALSE
		},
			get_supported_testing_types_impl = function(){
				"wald"
			},
			is_modified_poisson_fit_reasonable = function(mod, X_fit = NULL, j_treat = 2L){
				b = edi_reasonable_glm_coefficients(mod, j_treat, private$max_abs_reasonable_coef)
				if (is.null(b)) return(FALSE)
				if (!is.null(X_fit)) {
					eta = tryCatch(as.numeric(as.matrix(X_fit) %*% b), error = function(e) {
						if (is_edi_control_condition(e)) stop(e)
						NA_real_
					})
					if (any(!is.finite(eta))) return(FALSE)
					if (any(abs(eta) > private$max_abs_reasonable_linear_predictor)) return(FALSE)
				}
				TRUE
			},
			# Zou's (2004) robust/sandwich correction for the modified-Poisson
			# working model's standard error, replacing the model-based (naive)
			# Poisson Fisher-information SE that fast_poisson_regression_with_var_cpp
			# returns by default. The naive SE assumes Var(Y_i) = mu_i (the Poisson
			# mean-variance link), but Y_i is actually Bernoulli with Var(Y_i) =
			# p_i(1-p_i) <= mu_i -- a genuine, not merely cosmetic, variance
			# misspecification whose effect on this class's calibration was
			# measured directly (comprehensive_tests.R, 2026-10, incidence/
			# Bernoulli/null): 4 rejections out of 1,560 at a true null, 0.26%
			# against a nominal 5%, median p-value 0.63 instead of 0.5. All inputs
			# are already returned by the existing C++ fit with no kernel changes:
			# `mu` (fitted values, for the raw residual) and `fisher_information`
			# (the unrestricted p x p information matrix X'WX, not yet inverted --
			# this call site never passes fixed_idx/fixed_values, so it always
			# spans every fitted coefficient). bread = (X'WX)^-1 is the naive
			# covariance; meat = X' diag(resid^2) X is the standard HC0 sandwich
			# correction; robust Var(b) = bread %*% meat %*% bread. Falls back to
			# the already-computed naive ssq_b_j/ssq_b_2 (silently, matching this
			# fit's own existing nonestimability contract) if the bread matrix
			# can't be inverted -- this must never be the thing that turns an
			# otherwise-estimable fit into a crash.
			apply_robust_sandwich_variance = function(res, X_fit){
				if (is.null(res) || is.null(res$mu) || is.null(res$fisher_information)) return(res)
				mu = as.numeric(res$mu)
				resid = as.numeric(private$y) - mu
				if (length(resid) != nrow(X_fit) || any(!is.finite(resid))) return(res)
				bread = tryCatch(solve(res$fisher_information), error = function(e) {
					if (is_edi_control_condition(e)) stop(e)
					NULL
				})
				if (is.null(bread)) return(res)
				meat = crossprod(X_fit * resid)
				var_robust = bread %*% meat %*% bread
				j_treat = as.integer(res$j_treat %||% 2L)
				if (j_treat < 1L || j_treat > ncol(var_robust)) return(res)
				robust_ssq = var_robust[j_treat, j_treat]
				if (!is.finite(robust_ssq) || robust_ssq <= 0) return(res)
				res$ssq_b_j = robust_ssq
				res$ssq_b_2 = robust_ssq
				res
			},
			simulate_under_lik_null = function(spec, delta, null_fit){
				b_null     = as.numeric(null_fit$b)
				mu         = pmax(exp(as.numeric(spec$X %*% b_null)), 0)
			y_sim      = as.numeric(rpois(length(mu), mu))
			X_fit      = spec$X
			j          = spec$j
			full_fit_b = tryCatch(
				fast_poisson_regression_cpp(
					X = X_fit, y = y_sim,
					smart_cold_start = private$smart_cold_start_default
				),
				error = function(e) {
					if (is_edi_control_condition(e)) stop(e)
					NULL
				}
			)
			if (is.null(full_fit_b) || length(full_fit_b$b) < j || !is.finite(full_fit_b$b[j])) return(NULL)
			list(
				worker_data = list(y = y_sim),
				full_fit = full_fit_b,
				fit_null = function(d, start = NULL){
					tryCatch(
						fast_poisson_regression_with_var_cpp(
							X = X_fit, y = y_sim, j = j,
							warm_start_beta = start %||% full_fit_b$b,
							fixed_idx = j, fixed_values = d,
							smart_cold_start = TRUE
						),
						error = function(e) {
							if (is_edi_control_condition(e)) stop(e)
							NULL
						}
					)
				},
				neg_loglik = function(fit){
					eta_f = as.numeric(X_fit %*% as.numeric(fit$b))
					-sum(y_sim * eta_f - exp(eta_f) - lgamma(y_sim + 1))
				}
			)
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X_fit = ctx$X
			y = as.numeric(private$y)
			j_treat = as.integer(ctx$j_treat)
			list(
				X = X_fit,
				y = y,
				j = j_treat,
				full_fit = private$cached_mod,
				fit_null = function(delta, start = NULL){
					fast_poisson_regression_with_var_cpp(
						X = X_fit,
						y = y,
						j = j_treat,
						warm_start_beta = start %||% private$get_fit_warm_start_for_length("beta", ncol(X_fit)),
						warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X_fit)),
						fixed_idx = j_treat,
						fixed_values = delta,
						smart_cold_start = private$smart_cold_start_default
					)
				},
				extract_start = function(fit){
					as.numeric(fit$b)
				},
				score = function(fit){
					as.numeric(fit$score %||% get_poisson_regression_score_cpp(X_fit, y, as.numeric(fit$b)))
				},
				observed_information = function(fit){
					-get_poisson_regression_hessian_cpp(X_fit, as.numeric(fit$b))
				},
				fisher_information = function(fit){
					-get_poisson_regression_hessian_cpp(X_fit, as.numeric(fit$b))
				},
				information = function(fit){
					-get_poisson_regression_hessian_cpp(X_fit, as.numeric(fit$b))
				},
				neg_loglik = function(fit){
					eta = as.numeric(X_fit %*% as.numeric(fit$b))
					-sum(y * eta - exp(eta) - lgamma(y + 1))
				}
			)
		},
		# v1.1.0-TODO-294 TODO-4: the fit behind edi_wald(se = <"classical", HC, CR>): its C++ sandwich_parts and the
		# treatment column, for the C++ sandwich engine (edi_unified_wald_glm_sandwich_fit(), helper_robust_sandwich.R).
		# Its class-default SE is Zou's HC0; "classical" is the Poisson model-based SE (the parts' bread).
		wald_glm_parts = function(){
			private$shared(estimate_only = FALSE)
			edi_wald_glm_parts_from_mod(private, private$cached_mod)
		},
		generate_mod = function(estimate_only = FALSE){
				# Use the common GLM fitting pattern
				attempt = private$fit_with_hardened_qr_column_dropping(
					X_full = private$build_design_matrix(),
					required_cols = 2L,
					fit_fun = function(X_fit, keep){
						j_treat = match(2L, keep)
						warm_start_beta = private$get_fit_warm_start_for_length("beta", ncol(X_fit))
						warm_fisher = private$get_fit_warm_start_fisher(ncol(X_fit))
						if (estimate_only) {
						res = fast_poisson_regression_cpp(
							X = X_fit, y = private$y,
							warm_start_beta = warm_start_beta,
							smart_cold_start = private$smart_cold_start_default,
							warm_start_fisher_info = warm_fisher
						)
						list(b = res$b, ssq_b_j = NA_real_, j_treat = j_treat, mod = res, XtWX = res$XtWX)
					} else {
						res = fast_poisson_regression_with_var_cpp(
							X = X_fit, y = private$y, j = j_treat,
							warm_start_beta = warm_start_beta,
							smart_cold_start = private$smart_cold_start_default,
							warm_start_fisher_info = warm_fisher
						)
						res$j_treat = j_treat
						res = private$apply_robust_sandwich_variance(res, X_fit)
						res
					}
					},

					fit_ok = function(mod, X_fit, keep){
						j_treat = match(2L, keep)
						if (!isTRUE(private$is_modified_poisson_fit_reasonable(mod, X_fit, j_treat))) return(FALSE)
						if (estimate_only) return(TRUE)
						is.finite(mod$ssq_b_j) && mod$ssq_b_j > 0
					}
				)
					# Keep a reasonable log-risk-ratio point estimate when only robust variance failed.
					if (!isTRUE(private$is_modified_poisson_fit_reasonable(attempt$fit, attempt$X, match(2L, attempt$keep)))){
						private$cache_nonestimable_estimate("modified_poisson_fit_unavailable")
						private$cached_values$likelihood_test_context = NULL
						return(NULL)
					}
					if (!is.null(attempt$fit)){
						private$best_X_colnames = setdiff(colnames(attempt$X), c("(Intercept)", "treatment"))
						private$cached_mod = attempt$fit$mod %||% attempt$fit
					private$cached_values$likelihood_test_context = list(X = attempt$X, j_treat = which(attempt$keep == 2L))
					if (!is.null(attempt$fit$b)) {
						private$set_fit_warm_start(attempt$fit$b, "beta", fisher = attempt$fit$XtWX %||% attempt$fit$fisher_information)
					}
					if (!estimate_only && edi_poisson_wald_separated(attempt$X, private$y, attempt$fit$b)) {
						attempt$fit$ssq_b_2 = NA_real_
						attempt$fit$ssq_b_j = NA_real_
						attempt$fit$se_na_reason = "modified_poisson_separation"
						edi_warn_modified_poisson_separation_once(self, private)
					}
				}
				attempt$fit
			},
		# @description Wald confidence interval for \eqn{\beta_T} using Zou's
		#   (2004) robust/sandwich standard error; see
		#   \code{\link[EDI:InferenceIncidModifiedPoisson]{InferenceIncidModifiedPoisson}}
		#   and \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared
		#   Wald contract.
		# @param alpha Two-sided miscoverage rate; the returned interval targets
		#   \code{1 - alpha} coverage.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Two-sided Wald test of \eqn{H_0: \beta_T = \code{delta}}
		#   using Zou's (2004) robust/sandwich standard error; see
		#   \code{\link[EDI:InferenceIncidModifiedPoisson]{InferenceIncidModifiedPoisson}}.
		# @param delta Log-risk-ratio value under the null hypothesis.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		}
	)
)

#' Modified Poisson Regression Inference for Incidence Responses
#'
#' Fits Zou's (2004) modified Poisson regression for binary (incidence)
#' responses: \eqn{\log E[Y_i \mid w_i, x_i] = \beta_0 + \beta_T w_i +
#' x_i^\top \gamma}, fit by maximizing the ordinary Poisson log-likelihood
#' treating the binary \eqn{Y_i} as if it were Poisson-distributed (a valid
#' estimating equation for the conditional mean regardless of the true
#' outcome distribution, exactly as
#' \code{\link[EDI:InferencePropFractionalLogit]{InferencePropFractionalLogit}}'s
#' quasi-binomial fit is for fractional responses). \eqn{\hat\beta_T} is a
#' \strong{log risk ratio}: \eqn{\exp(\hat\beta_T)} is the estimated treatment
#' relative risk, the same estimand as
#' \code{\link[EDI:InferenceIncidLogBinomial]{InferenceIncidLogBinomial}}'s
#' log-binomial model, but modified Poisson never produces a fit failure from
#' the \eqn{[0,1]}-probability constraint that a genuine binomial log-link
#' model can hit. The estimate, confidence interval and \code{delta} use the log
#' risk-ratio scale (\code{delta = 0} is no effect). For a standardized risk ratio
#' reported on the ratio scale (\code{delta = 1} is no effect), see
#' \code{\link[EDI:InferenceIncidGCompRiskRatio]{InferenceIncidGCompRiskRatio}}.
#' Standard errors use Zou's (2004) robust/sandwich
#' correction, not the ordinary (model-based) Poisson Fisher information: the
#' misspecified Poisson working model assumes \eqn{\mathrm{Var}(Y_i) = \mu_i},
#' but \eqn{Y_i} is actually Bernoulli with \eqn{\mathrm{Var}(Y_i) = p_i(1 -
#' p_i) \le \mu_i}, so the naive Fisher-information SE materially
#' overstates the true sampling variance. The sandwich correction is computed
#' in R from quantities \code{\link{fast_poisson_regression_with_var_cpp}}
#' already returns (\code{mu} and the unrestricted Fisher information
#' \code{fisher_information}), not a change to the underlying kernel.
#' \strong{Changed 2026-10:} earlier versions of this class used the naive
#' Fisher-information SE directly, which measured at roughly 0.26% empirical
#' Type-I error against a nominal 5% under a true null (incidence response,
#' Bernoulli design, \code{model_formula = ~.}, asymptotic Wald test); every
#' standard error, confidence interval, and p-value this class has ever
#' returned differs from this version's.
#' \code{likelihood_tier = "full"} metadata is set for component-composition
#' purposes, but \code{private$supports_likelihood_tests()} is hard
#' \code{FALSE} — only Wald inference is exposed
#' (\code{get_supported_testing_types_impl()} returns \code{"wald"} only), not
#' likelihood-ratio/score/gradient tests. Fits with implausible coefficients
#' or fitted linear predictors (checked via
#' \code{private$is_modified_poisson_fit_reasonable()}, capped by
#' \code{max_abs_reasonable_coef}/\code{max_abs_reasonable_linear_predictor})
#' are cached as nonestimable rather than returned.
#'
#' @references Zou, G. (2004). "A Modified Poisson Regression Approach to
#'   Prospective Studies with Binary Data." \emph{American Journal of
#'   Epidemiology}, 159(7), 702-706, \doi{10.1093/aje/kwh090}.
#'
#' @seealso \code{\link[EDI:InferenceIncidLogBinomial]{InferenceIncidLogBinomial}}
#'   for the genuine log-binomial alternative with the same log-risk-ratio
#'   estimand. Comparable Python API:
#'   \href{https://www.statsmodels.org/stable/discretemod.html}{statsmodels
#'   discrete models} (\code{Poisson} family on binary data). See also:
#'   \href{https://en.wikipedia.org/wiki/Poisson_regression}{Poisson
#'   regression} (Wikipedia).
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'incidence')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rbinom(10, 1, 0.5))
#' inf = InferenceIncidModifiedPoisson$new(seq_des)
#' inf$compute_estimate()
#' }
#' @inheritSection InferenceContinOLS Blocking designs
#' @section Subsampling and m-out-of-n:
#' At the default size \eqn{b = m = \lfloor n^{0.7} \rfloor} a draw can be
#' \emph{degenerate}: a treatment arm with no events. Its log risk ratio then sits where the fitter stopped (about \eqn{\pm 20}),
#' not in the sampling law the pivot estimates, so the draw is \code{NaN} in
#' the \code{resampled_draws()} of the \code{edi_subsampling()} and
#' \code{edi_bootstrap(m = "auto")} procedures
#' and is not used. If fewer than \code{min_fraction_usable_samples} (default 0.8) of the \code{B} draws are usable (degenerate and failed draws both count against
#' it), the subsampling / m-out-of-n p-value or interval is \code{NA} with reason
#' \code{"subsampling_too_few_usable_draws_fraction"} or \code{"m_out_of_n_too_few_usable_draws_fraction"}
#' and one \code{edi_procedure_na_warning}. The p-value is symmetric: the share of usable pivot draws
#' \eqn{\sqrt{b}(\hat\theta^* - \hat\theta)} (subsampling also divides by \eqn{\sqrt{1 - b/n}}) at
#' least as large in absolute value as \eqn{\sqrt{n}(\hat\theta - \delta)}, floored at \eqn{1/B}, rather
#' than the equal-tailed \eqn{2\min\{\cdot\}}, because at small \eqn{b} the law of a log ratio is skewed
#' toward the observed effect and the equal-tailed rule doubles the heavy tail. The interval is the basic
#' (equal-tailed) one. Null size at \eqn{n = 80} (200 data sets, \code{B = 199}, nominal 0.05, before and
#' after): Wald 0.060; subsampling 0.005 to 0.020, m-out-of-n 0.000 to 0.015; intervals that were \code{NA} (17\% and 37\% of data sets) are now finite. The ordinary bootstrap is the better resampling method for this estimand.
#' @eval rd_small_sample_section("InferenceIncidModifiedPoisson")
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged); p-values at \code{delta = 0} only, so
#' \code{delta != 0} and transformed responses are refused.
#' Here \eqn{r_i = y_i - \hat\mu_i}, the residuals of the Poisson working
#' model fit on the intercept and covariates (the robust variance only rescales
#' \eqn{T}, which leaves the p-value unchanged).
#' @export
InferenceIncidModifiedPoisson = define_incidence_likelihood_class(
	"InferenceIncidModifiedPoisson", "IncidenceModifiedPoissonLikelihood", "apply_robust_sandwich_variance"
)


#' @R6method InferenceIncidModifiedPoisson$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

#' Multi-subject Modified Poisson Inference for Incidence Responses
#'
#' Historical public alias for the modified Poisson implementation.
#'
#' @export
