# Refs: DECISION-v1.1.0-TODO-300f
#' Negative Binomial Regression Inference for Count Responses
#'
#' Fits a negative binomial regression for count responses:
#' \eqn{Y_i \mid w_i, x_i \sim \mathrm{NegBin}(\mu_i, \theta)}, \eqn{\log
#' \mu_i = \beta_0 + \beta_T w_i + x_i^\top \gamma}, \eqn{\mathrm{Var}(Y_i) =
#' \mu_i + \mu_i^2 / \theta}, jointly maximizing over the regression
#' coefficients and the dispersion parameter \eqn{\theta}
#' (\code{\link{fast_neg_bin_cpp}}/\code{\link{fast_neg_bin_with_var_cpp}}).
#' \eqn{\hat\beta_T} is a log-rate-ratio: \eqn{\exp(\hat\beta_T)} is the
#' estimated rate ratio. Unlike \code{\link[EDI:InferenceCountPoisson]{InferenceCountPoisson}},
#' the negative-binomial model allows overdispersion (\eqn{\mathrm{Var}(Y_i) >
#' E[Y_i]}) via \eqn{\theta}; smaller \eqn{\theta} indicates more
#' overdispersion, and the model converges to Poisson as \eqn{\theta \to
#' \infty}. \code{likelihood_tier = "full"}: Wald, score, gradient, and
#' likelihood-ratio tests are all available, plus parametric-likelihood
#' bootstrap calibration of the likelihood-ratio test (simulating new
#' responses from \eqn{\mathrm{NegBin}(\hat\mu_i, \hat\theta)} under the null).
#' \strong{Jackknife inference is not supported}: delete-one refits of a
#' jointly-estimated dispersion parameter are numerically unstable, so
#' \code{edi_jackknife()} procedures and the \code{"jackknife_bc"} estimate report explicit
#' non-estimability rather than attempting delete-one refits. Validity
#' requires the negative-binomial mean-variance relationship to hold and the
#' usual correctly-specified-linear-predictor-on-the-log-scale assumption.
#'
#' @references Cameron, A. C., and Trivedi, P. K. (2013). \emph{Regression
#'   Analysis of Count Data} (2nd ed.). Cambridge University Press, for the
#'   negative binomial regression model and its maximum-likelihood theory.
#'
#' @seealso Comparable Python API:
#'   \href{https://www.statsmodels.org/stable/discretemod.html}{statsmodels
#'   discrete models} (\code{NegativeBinomial}). See also:
#'   \href{https://en.wikipedia.org/wiki/Negative_binomial_distribution}{Negative
#'   binomial distribution} (Wikipedia).
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'count')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rpois(10, 2))
#' inf = InferenceCountNegBin$new(seq_des)
#' inf$compute_estimate()
#' }
#' @inheritSection InferenceContinOLS Blocking designs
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
#' Here the null fit is the NB2 model on the intercept and covariates with
#' \eqn{\theta} estimated in it, and \eqn{r_i = (y_i - \hat\mu_i)\hat\theta /
#' (\hat\theta + \hat\mu_i)} (the Poisson residuals when the fit is at the
#' Poisson boundary).
#'
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))} inverts this test on
#' one set of \code{r} reference allocations shared by every \eqn{\delta} (all \code{r} draws at every
#' \eqn{\delta}; a \eqn{\delta} costs one null fit and a dot product per draw). The scores are not linear in
#' \eqn{\delta}, so each bound is searched: outward from the estimate by doubling steps, then bisection to
#' \code{pval_epsilon} times a standard-error guess, reporting the rejected end of the final bracket. The
#' interval is for the log rate ratio \eqn{\delta} and is approximate, as the null is (through the rounding the
#' p-value is a step function of \eqn{\delta}).
#' @eval rd_small_sample_section("InferenceCountNegBin")
#' @export
InferenceCountNegBin = define_inference_class(
	classname = "InferenceCountNegBin",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"CountLikelihoodPlumbing"
	),
	metadata = list(likelihood_tier = "full", response_types = "count"),
	overrides = list(
		public = c(
			"compute_estimate", "compute_estimate_with_bootstrap_weights" 
		),
		private = c(
			"check_testing_type_private",
			"compute_asymp_two_sided_pval_private",
			"compute_wald_confidence_interval_private",
			"compute_score_confidence_interval_private",
			"compute_lik_ratio_confidence_interval_private",
			"compute_gradient_confidence_interval_private",
			"compute_lik_ratio_bootstrap_confidence_interval_private",
			"estimate_type_jackknife_bias",
			"compute_jackknife_wald_two_sided_pval_private",
			"compute_rand_two_sided_pval_private",
			"get_supported_testing_types_private",
			"compute_asymp_confidence_interval_private",
			"compute_wald_two_sided_pval_private",
			"compute_score_two_sided_pval_private",
			"compute_lik_ratio_two_sided_pval_private",
			"compute_gradient_two_sided_pval_private",
			"compute_lik_ratio_bootstrap_two_sided_pval_private",
			"estimate_type_jackknife_bc",
			"compute_jackknife_std_error_private",
			"compute_jackknife_wald_confidence_interval_private",
			"cached_mod", "cached_vc_params", "supports_lik_ratio_param_bootstrap", "supports_likelihood_tests",
			"simulate_under_lik_null", "get_likelihood_test_spec",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"jackknife_always_nonestimable",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate",
			"get_supported_testing_types_impl",
			"supports_bartlett_likelihood_ratio_approx", "get_bartlett_factor_approx",
			"get_standard_error", "get_degrees_of_freedom",
			"compute_score_two_sided_pval_impl", "compute_score_confidence_interval_impl",
			"compute_gradient_two_sided_pval_impl", "compute_gradient_confidence_interval_impl",
			"compute_lik_ratio_two_sided_pval_impl", "compute_lik_ratio_confidence_interval_impl",
			"compute_treatment_estimate_during_randomization_inference", "get_complexity_tier"
		)
	),
	public = list(

		#' @description Initialize inference for the negative binomial regression
		#'   model \eqn{Y_i \mid w_i, x_i \sim \mathrm{NegBin}(\mu_i, \theta)},
		#'   \eqn{\log \mu_i = \beta_0 + \beta_T w_i + x_i^\top \gamma}; see
		#'   \code{\link[EDI:InferenceCountNegBin]{InferenceCountNegBin}} for the
		#'   model form. Does not fit the model; the fit is deferred to the first
		#'   call to \code{compute_estimate()} or a method that requires it.
		#' @param des_obj A completed \code{Design} object with a count response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose               Whether to print progress messages.
		#' @param smart_cold_start_default Whether to use smart optimizer start values by default.
		#' @param optimization_alg  Optimization algorithm to use. Default is dispatched via policy.
		#' @param convergence_tol   Stopping tolerance of the likelihood optimizer, in standard-error units (see
		#'   \code{set_convergence_tol()}); \code{NULL} (default) follows the package-wide value (\code{1e-6}).
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL, optimization_alg = NULL, convergence_tol = NULL){
			self$set_optimization_alg(optimization_alg, allow_irls = FALSE)
			self$set_convergence_tol(convergence_tol)
			super$initialize(des_obj, model_formula = model_formula, verbose = verbose, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		#' @description Refits the negative binomial model with subject/block-level
		#'   weights applied to the fitting log-likelihood (Bayesian-bootstrap or
		#'   nonparametric-bootstrap draw weights, expanded to row level via
		#'   \code{private$expand_subject_or_block_weights_to_row_weights()}) via
		#'   \code{\link{fast_neg_bin_weighted_cpp}}, and returns the reweighted
		#'   log-rate-ratio estimate \eqn{\hat\beta_T^{(w)}}. If the weighted
		#'   negative-binomial fit fails to converge (also after dropping
		#'   covariates), the draw's estimate is \code{NA}: there is
		#'   no fallback to another model. No standard error is computed
		#'   (\code{s_beta_hat_T} is always \code{NA}).
		#' @param subject_or_block_weights Bootstrap weights at the subject or block level.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = as.numeric(private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights))
			X_data = private$get_X()
			X_full = if (is.null(X_data) || ncol(X_data) == 0) {
				cbind(`(Intercept)` = 1, treatment = private$w)
			} else {
				cbind(`(Intercept)` = 1, treatment = private$w, X_data)
			}
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				# v1.0.7-TODO-134: never drop the intercept: without it the "treatment" coefficient is the treated
				# arm's log mean, and a zero-event control arm got a Wald / score / LR p-value for that.
				required_cols = c(1L, 2L),
				fit_fun = function(X_fit, keep){
					ws_args = private$get_backend_warm_start_args(ncol(X_fit) + 1L)
					fit = tryCatch(
						edi_call_kernel_ct(fast_neg_bin_weighted_cpp,
							X = X_fit,
							y = as.integer(private$y),
							weights = row_weights,
							warm_start_params = ws_args$start_params,
							warm_start_fisher_info = ws_args$warm_start_fisher_info,
							smart_cold_start = private$smart_cold_start_default,
							convergence_tol = self$get_convergence_tol()
						),
						error = function(e) NULL
					)
					if (is.null(fit) || !isTRUE(fit$converged)) return(NULL)
					coef_vec = as.numeric(fit$b)
					if (length(coef_vec) != ncol(X_fit) || any(!is.finite(coef_vec))) return(NULL)
					list(
						b = coef_vec,
						theta_hat = fit$theta_hat,
						fisher_information = fit$fisher_information,
						ssq_b_j = NA_real_
					)
				},
				fit_ok = function(mod, X_fit, keep){
					!is.null(mod) && length(mod$b) >= 2L && is.finite(mod$b[2L])
				}
			)
			private$cached_mod = attempt$fit
			# v1.1.0-TODO-321: no weighted stats::glm(family = poisson()) fallback (a different model, with no
			# dispersion) when the weighted negative-binomial fit fails; the draw's estimate is NA.
			if (is.null(attempt$fit) || is.null(attempt$fit$b) || length(attempt$fit$b) < 2L || !is.finite(attempt$fit$b[2L])) {
				private$cached_values$beta_hat_T = NA_real_
				private$cached_values$s_beta_hat_T = NA_real_
				private$cached_values$df = NA_real_
				return(NA_real_)
			}
			private$clear_nonestimable_state()
			private$cached_values$beta_hat_T = as.numeric(attempt$fit$b[2L])
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$df = NA_real_
			private$set_fit_warm_start(
				c(as.numeric(attempt$fit$b), log(as.numeric(attempt$fit$theta_hat))),
				"params",
				fisher = attempt$fit$fisher_information,
				force_pd = TRUE
			)
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-5): the score randomization hook read by
		# the shared compute_score_rand_pval(). Null fit: NB2 of y on [1 | X] with theta estimated (no treatment
		# column); r_i = (y_i - mu_i) theta / (theta + mu_i) (C++ count_null_unit_scores_cpp()).
		rand_score_residuals = function(delta = 0) rand_score_at_delta(self, private, "negbin", function() count_rand_score_negbin(private), delta),
		# Delete-1 refits are unstable for this model, so every jackknife method
		# above reports unsupported for every dataset: a per-class constant (see
		# InferenceJackknife). Read by run_all_inference() (no doomed "jackknife"
		# task) and by get_supported_estimate_types() (no "jackknife_bc").
		# v1.1.0-TODO-5, 2026-12-02.
		jackknife_always_nonestimable = function() TRUE,
		cached_mod = NULL,
		cached_vc_params = NULL,
		best_X_colnames = NULL,
		negbin_X_full_cache = NULL,
		negbin_w_cache = NULL,
		negbin_X_cov_cache = NULL,
		get_complexity_tier = function() "heavy",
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
			ws_args = private$get_backend_warm_start_args(ncol(X) + 1L)
			has_vc = isTRUE(is.finite(private$cached_vc_params))
			res = tryCatch(
				negbin_fit_cpp(
					X = X, y = as.integer(private$y),
					warm_start_params = ws_args$start_params,
					warm_start_fisher_info = ws_args$warm_start_fisher_info,
					smart_cold_start = private$smart_cold_start_default,
					optimization_alg = private$optimization_alg, eps_g = NEGBIN_FIT_EPS_G, convergence_tol = self$get_convergence_tol(),
					fixed_idx    = if (has_vc) as.integer(ncol(X) + 1L) else NULL,
					fixed_values = if (has_vc) as.numeric(private$cached_vc_params) else NULL
				),
				error = function(e) NULL
			)
			if (is.null(res) || !is.finite(res$b[2])){
				return(NA_real_)
			}
			private$set_fit_warm_start(c(as.numeric(res$b), log(as.numeric(res$theta_hat))), "params", fisher = res$fisher_information, force_pd = TRUE)
			as.numeric(res$b[2])
		},
		supports_reusable_bootstrap_worker = function(){
			TRUE
		},
		supports_lik_ratio_param_bootstrap = function(){
			TRUE
		},
		supports_likelihood_tests = function(){
			TRUE
		},
		get_supported_testing_types_impl = function(){
			c("wald", "score", "lik_ratio", "gradient")
		},
		simulate_under_lik_null = function(spec, delta, null_fit){
			b_null   = as.numeric(null_fit$b)
			theta    = as.numeric(null_fit$theta_hat)
			if (!is.finite(theta) || theta <= 0) return(NULL)
			mu       = pmax(exp(as.numeric(spec$X %*% b_null)), 0)
			y_sim    = as.integer(rnbinom(length(mu), size = theta, mu = mu))
			X_fit    = spec$X
			j        = spec$j
			full_res = tryCatch(
				negbin_fit_cpp(
					X = X_fit, y = y_sim,
					smart_cold_start = private$smart_cold_start_default,
					optimization_alg = private$optimization_alg, eps_g = NEGBIN_FIT_EPS_G, convergence_tol = self$get_convergence_tol()
				),
				error = function(e) NULL
			)
			if (is.null(full_res) || !isTRUE(full_res$converged) || length(full_res$b) < j || !is.finite(full_res$b[j])) return(NULL)
			full_fit_boot = list(
				b          = as.numeric(full_res$b),
				theta_hat  = full_res$theta_hat,
				neg_loglik = negbin_fit_neg_loglik(X_fit, y_sim, full_res, private$optimization_alg, self$get_convergence_tol())
			)
			list(
				full_fit = full_fit_boot,
				fit_null = function(d, start = NULL){
					res = tryCatch(
						negbin_null_fit(
							X = X_fit, y = y_sim, j = j, delta = d,
							start = start %||% c(as.numeric(full_res$b), log(as.numeric(full_res$theta_hat))),
							smart_cold_start = TRUE,
							optimization_alg = private$optimization_alg, convergence_tol = self$get_convergence_tol()
						),
						error = function(e) NULL
					)
					if (is.null(res) || !isTRUE(res$converged)) return(NULL)
					res
				},
				neg_loglik = function(fit){
					val = fit$neg_loglik %||% fit$neg_log_lik %||% fit$neg_ll
					if (!is.null(val)) return(as.numeric(val)[1L])
					loglik = fit$logLik %||% fit$log_lik
					if (!is.null(loglik)) return(-as.numeric(loglik)[1L])
					NA_real_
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
			full_fit = private$cached_mod
			# v1.1.0-TODO-343: null fits past NEGBIN_POISSON_LIMIT_LOG_THETA are evaluated at the Poisson limit, so the
			# full fit's log-likelihood must be too (`params` stays the full fit's own).
			if (isTRUE(full_fit$dispersion_at_poisson_boundary))
				full_fit$neg_loglik = negbin_fit_neg_loglik(X_fit, y, full_fit, private$optimization_alg, self$get_convergence_tol())
			boundary_information = function(fit, information){
				information = as.matrix(information)
				if (isTRUE(fit$dispersion_at_poisson_boundary)) {
					# Keep the generic score-test dimension contract while making
					# the last (dispersion) coordinate algebraically independent,
					# which is equivalent to conditioning on the Poisson boundary.
					k = nrow(information)
					information[k, ] = 0
					information[, k] = 0
					information[k, k] = 1
				}
				information
			}
			list(
				X = X_fit,
				y = y,
				j = j_treat,
				full_fit = full_fit,
				# v1.0.6-TODO-216: every null fit starts from the same fixed point, the
				# full-data MLE, never from the mutable backend warm start or a start
				# chained from another delta (no `start` formal, so the memoized
				# wrapper does not chain). The score-CI search moved that warm start,
				# so the score p-value changed after a CI (0.8837140 fresh vs 0.8837136).
				# v1.1.0-TODO-343: a full fit at the Poisson limit gives a capped start; see
				# negbin_null_fit().
				fit_null = function(delta){
					full_fit = private$cached_mod
					full_start = c(as.numeric(full_fit$b), log(as.numeric(full_fit$theta_hat)))
					full_fisher = full_fit$fisher_information
					if (!edi_warm_start_usable(full_start) || length(full_start) != ncol(X_fit) + 1L) full_start = NULL
					if (is.null(full_start) || !is.matrix(full_fisher) || nrow(full_fisher) != ncol(X_fit) + 1L || !all(is.finite(full_fisher))) full_fisher = NULL
					negbin_null_fit(
						X = X_fit,
						y = as.integer(y),
						j = j_treat,
						delta = delta,
						start = full_start,
						fisher = full_fisher,
						smart_cold_start = private$smart_cold_start_default,
						optimization_alg = private$optimization_alg, convergence_tol = self$get_convergence_tol()
					)
				},
				extract_start = function(fit){
					c(as.numeric(fit$b), log(as.numeric(fit$theta_hat)))
				},
				score = function(fit){
					get_negbin_regression_score_cpp(X_fit, y, c(as.numeric(fit$b), log(as.numeric(fit$theta_hat))))
				},
				observed_information = function(fit){
					boundary_information(fit, -get_negbin_regression_hessian_cpp(X_fit, y, c(as.numeric(fit$b), log(as.numeric(fit$theta_hat)))))
				},
				fisher_information = function(fit){
					boundary_information(fit, -get_negbin_regression_hessian_cpp(X_fit, y, c(as.numeric(fit$b), log(as.numeric(fit$theta_hat)))))
				},
				information = function(fit){
					boundary_information(fit, -get_negbin_regression_hessian_cpp(X_fit, y, c(as.numeric(fit$b), log(as.numeric(fit$theta_hat)))))
				},
				neg_loglik = function(fit){
					val = fit$neg_loglik %||% fit$neg_log_lik %||% fit$neg_ll
					if (!is.null(val)) return(as.numeric(val)[1L])
					loglik = fit$logLik %||% fit$log_lik
					if (!is.null(loglik)) return(-as.numeric(loglik)[1L])
					NA_real_
				}
			)
		},
		# v1.1.0-TODO-294 TODO-4 / DECISION-v1.1.0-TODO-294f: the fit behind edi_wald(se = <"classical", HC, CR>), for the
		# C++ sandwich engine (edi_unified_wald_glm_sandwich_fit(), helper_robust_sandwich.R). With nuisance = "held_fixed"
		# (the default) theta is held at its estimate: the beta-block parts with W = mu / (1 + mu / theta), as
		# sandwich::vcovHC(MASS::glm.nb). With nuisance = "estimated" (HC0 / HC1 only) the full M-estimator in
		# (beta, log theta): the per-unit scores and the inverse observed information over both. "classical" is the
		# class's own model-based SE.
		wald_glm_parts = function(nuisance = "held_fixed"){
			private$shared(estimate_only = FALSE)
			mod = private$cached_mod
			# v1.0.7-TODO-290: as the Poisson classes (v1.0.7-TODO-186): no Wald result at a boundary estimate.
			na_reason = if (is.null(mod$b)) NULL else edi_poisson_treatment_na_reason(
				mod$X %||% private$cached_values$likelihood_test_context$X, private$y, private$w, as.numeric(mod$b), mod$j_treat %||% 2L)
			if (!is.null(na_reason)) return(list(na_reason = na_reason))
			edi_wald_negbin_parts(private, mod, nuisance, classical_variance = edi_wald_glm_class_variance(private))
		},
		generate_mod = function(estimate_only = FALSE){
			X_data = private$get_X()
			if (is.null(private$negbin_X_full_cache) ||
					!identical(private$w, private$negbin_w_cache) ||
					!identical(X_data, private$negbin_X_cov_cache)) {
				private$negbin_X_full_cache = if (is.null(X_data) || ncol(X_data) == 0) {
					cbind(`(Intercept)` = 1, treatment = private$w)
				} else {
					cbind(`(Intercept)` = 1, treatment = private$w, X_data)
				}
				private$negbin_w_cache = private$w
				private$negbin_X_cov_cache = X_data
			}
			X_full = private$negbin_X_full_cache

			if (!private$harden) {
				ws_args = private$get_backend_warm_start_args(ncol(X_full) + 1L)
				if (estimate_only) {
					res = tryCatch(
						negbin_fit_cpp(
							X = X_full, y = as.integer(private$y),
							warm_start_params = ws_args$start_params,
							warm_start_fisher_info = ws_args$warm_start_fisher_info,
							smart_cold_start = private$smart_cold_start_default,
							optimization_alg = private$optimization_alg, eps_g = NEGBIN_FIT_EPS_G, convergence_tol = self$get_convergence_tol()
						),
						error = function(e) NULL
					)
					if (is.null(res) || !isTRUE(res$converged)) return(NULL)
					res$beta_hat_T = as.numeric(res$b[2L])
					res$ssq_b_2 = NA_real_
					res$params = c(as.numeric(res$b), log(as.numeric(res$theta_hat)))
					res$neg_log_lik = -as.numeric(res$logLik)
					res$fisher_information = res$fisher_information
					res$j_treat = 2L
				} else {
					res = tryCatch(
						negbin_fit_with_var_cpp(
							X = X_full, y = as.integer(private$y),
							warm_start_params = ws_args$start_params,
							warm_start_fisher_info = ws_args$warm_start_fisher_info,
							smart_cold_start = private$smart_cold_start_default,
							optimization_alg = private$optimization_alg, eps_g = NEGBIN_FIT_EPS_G, convergence_tol = self$get_convergence_tol()
						),
						error = function(e) NULL
					)
					if (is.null(res) || !isTRUE(res$converged)) return(NULL)
					res$j_treat = 2L
					res$beta_hat_T = as.numeric(res$b[2L])
					hess = res$hess_fisher_info_matrix
					vcov = res$vcov %||% tryCatch(solve(hess), error = function(e) matrix(NA_real_, nrow(hess), ncol(hess)))
					res$ssq_b_2 = if (res$j_treat <= ncol(X_full)) as.numeric(vcov[res$j_treat, res$j_treat]) else NA_real_
					res$params = c(as.numeric(res$b), log(as.numeric(res$theta_hat)))
					res$neg_log_lik = -as.numeric(res$logLik)
					res$fisher_information = res$hess_fisher_info_matrix
				}
				private$best_X_colnames = setdiff(colnames(X_full), c("(Intercept)", "treatment"))
				log_th = log(as.numeric(res$theta_hat))
				if (isTRUE(is.finite(log_th))) private$cached_vc_params = log_th
				private$clear_nonestimable_state()
				if (!estimate_only && identical(res$information_invertible, FALSE)) {
					private$cache_nonestimable_se("model_standard_error_unavailable")
				}
				private$cached_values$likelihood_test_context = list(X = X_full, j_treat = 2L)
				return(res)
			}

			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = c(1L, 2L), # v1.0.7-TODO-134: as in the weighted refit, keep the intercept
				fit_fun = function(X_fit, keep){
					j_treat = which(keep == 2L)
					ws_args = private$get_backend_warm_start_args(ncol(X_fit) + 1L)
					if (estimate_only) {
						res = tryCatch(
							negbin_fit_cpp(
								X = X_fit, y = as.integer(private$y),
								warm_start_params = ws_args$start_params,
								warm_start_fisher_info = ws_args$warm_start_fisher_info,
								smart_cold_start = private$smart_cold_start_default,
								optimization_alg = private$optimization_alg, eps_g = NEGBIN_FIT_EPS_G, convergence_tol = self$get_convergence_tol()
							),
							error = function(e) NULL
						)
						if (is.null(res) || !isTRUE(res$converged)) return(NULL)
						list(b = as.numeric(res$b), ssq_b_2 = NA_real_, j_treat = j_treat,
						     theta_hat = res$theta_hat, neg_loglik = -as.numeric(res$logLik),
						     fisher_information = res$fisher_information,
						     dispersion_at_poisson_boundary = res$dispersion_at_poisson_boundary)
					} else {
						res = tryCatch(
							negbin_fit_with_var_cpp(
								X = X_fit, y = as.integer(private$y),
								warm_start_params = ws_args$start_params,
								warm_start_fisher_info = ws_args$warm_start_fisher_info,
								smart_cold_start = private$smart_cold_start_default,
								optimization_alg = private$optimization_alg, eps_g = NEGBIN_FIT_EPS_G, convergence_tol = self$get_convergence_tol()
							),
							error = function(e) NULL
						)
						if (is.null(res) || !isTRUE(res$converged)) return(NULL)
						hess = res$hess_fisher_info_matrix
						vcov = res$vcov %||% tryCatch(solve(hess), error = function(e) matrix(NA_real_, nrow(hess), ncol(hess)))
						ssq_b_j = if (j_treat <= ncol(X_fit)) as.numeric(vcov[j_treat, j_treat]) else NA_real_
						list(b = as.numeric(res$b), ssq_b_j = ssq_b_j, j_treat = j_treat,
						     theta_hat = res$theta_hat, neg_loglik = -as.numeric(res$logLik),
						     fisher_information = res$hess_fisher_info_matrix,
						     information_invertible = res$information_invertible %||% NA,
						     dispersion_at_poisson_boundary = res$dispersion_at_poisson_boundary,
						     # v1.1.0-TODO-294 TODO-4: the fit's C++ sandwich_parts, for edi_wald(se = <HC, CR>)
						     sandwich_parts = res$sandwich_parts)
					}
				},
				fit_ok = function(mod, X_fit, keep){
					j_treat = mod$j_treat
					if (is.null(mod) || length(mod$b) < j_treat || !is.finite(mod$b[j_treat])) return(FALSE)
					if (estimate_only) return(TRUE)
					is.finite(mod$ssq_b_j %||% mod$ssq_b_2) && (mod$ssq_b_j %||% mod$ssq_b_2) > 0
				}
			)
			if (!is.null(attempt$fit)){
				private$best_X_colnames = setdiff(colnames(attempt$X), c("(Intercept)", "treatment"))
				log_th = log(as.numeric(attempt$fit$theta_hat))
				if (isTRUE(is.finite(log_th))) private$cached_vc_params = log_th
				private$clear_nonestimable_state()
				private$cached_values$likelihood_test_context = list(
					X = attempt$X,
					j_treat = attempt$fit$j_treat
				)
				# Important: pack parameters for the base class shared logic
				attempt$fit$params = c(as.numeric(attempt$fit$b), log(as.numeric(attempt$fit$theta_hat)))
				attempt$fit$ssq_b_2 = attempt$fit$ssq_b_2 %||% attempt$fit$ssq_b_j
			} else {
				private$cached_values$likelihood_test_context = NULL
			}
			attempt$fit
		},
		# @description Negative-binomial delete-one refits are unstable for
		#   jackknife inference, so this class does not support it.
		# @param unit Deletion unit. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		estimate_type_jackknife_bc = function(unit = "auto"){
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Report that the jackknife bias estimate is unavailable for
		#   negative-binomial fits when delete-one refits are not stable; see
		#   \code{\link[EDI:InferenceJackknife]{InferenceJackknife}} for the shared
		#   jackknife contract.
		# @param unit Deletion unit. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		estimate_type_jackknife_bias = function(unit = "auto"){
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Report that the jackknife standard error is unavailable for
		#   negative-binomial fits when delete-one refits are not stable; see
		#   \code{\link[EDI:InferenceJackknife]{InferenceJackknife}} for the shared
		#   jackknife contract.
		# @param unit Deletion unit. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		compute_jackknife_std_error_private = function(unit = "auto"){
			edi_estimate_type_gate(self, private, "other", "compute_jackknife_std_error")
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Reports that jackknife-Wald p-values are unavailable here; see
		#   \code{\link[EDI:InferenceJackknife]{InferenceJackknife}}.
		# @param delta Null treatment-effect value. Default 0.
		# @param unit Deletion unit. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		compute_jackknife_wald_two_sided_pval_private = function(delta = 0, unit = "auto"){
			edi_estimate_type_gate(self, private, "other", "compute_jackknife_wald_two_sided_pval")
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Reports that jackknife-Wald intervals are unavailable here; see
		#   \code{\link[EDI:InferenceJackknife]{InferenceJackknife}}.
		# @param alpha Significance level. Default 0.05.
		# @param unit Deletion unit. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		compute_jackknife_wald_confidence_interval_private = function(alpha = 0.05, unit = "auto"){
			edi_estimate_type_gate(self, private, "other", "compute_jackknife_wald_confidence_interval")
			edi_stop_unsupported_procedure(self, "jackknife")
		}
	)
)

# Gradient-norm tolerance for the unweighted negative-binomial fits. The C++
# default (1e-6) stops ~1e-3 short of the MLE on the treatment coefficient
# (TODO-116); 1e-10 matches MASS::glm.nb to ~1e-6 when the optimizer can get
# there. Often it cannot: it then runs to the 1000-iteration cap and ends with
# a NaN gradient, reporting the fit unconverged. Measured over 40 seeded
# Poisson-like datasets per size, 1e-10 converged 7/40 (n = 20), 14/40
# (n = 50), 15/40 (n = 100) and 22/40 (n = 300), where 1e-6 converged 40/40 at
# every size. So the tight tolerance is a target, not a requirement: the fits
# below go through negbin_fit_cpp()/negbin_fit_with_var_cpp(), which refit at
# the fallback rather than hand back an unconverged fit (which generate_mod()
# turns into a NULL model and hence an NA estimate). Drop the fallback only
# once the kernel can reach 1e-10 reliably, and re-measure those rates.
NEGBIN_FIT_EPS_G = 1e-10
NEGBIN_FIT_EPS_G_FALLBACK = 1e-6

# log(theta) from which a negative-binomial fit counts as being at the Poisson
# limit: kNegBinPoissonBoundaryLogTheta in src/_negbin_boundary_convergence.h.
NEGBIN_POISSON_BOUNDARY_LOG_THETA = log(1e4)
# log(theta) at which the Poisson limit itself is fitted and evaluated (v1.1.0-TODO-343).
# The kernel's log-likelihood subtracts terms of order theta * log(theta), so its rounding
# error grows with theta: negligible here (theta ~ 9e6), whole units by theta ~ 1e13. The
# log-likelihood differs from the Poisson one by terms of order n / theta.
NEGBIN_POISSON_LIMIT_LOG_THETA = 16

# v1.1.0-TODO-343: the start of a null-restricted refit, from the full fit's
# parameters c(beta, log(theta)). Data with little overdispersion have their full
# fit at the Poisson limit (theta ~ 1e7), where the likelihood is flat in
# log(theta): an optimizer started there could run to NaN, which made the
# likelihood-ratio p-value NA. Such a start moves back to the boundary; from there
# the refit is free to go on to the Poisson limit. The warm information matrix
# belongs to the uncapped point, so it is dropped with it. The result depends only
# on its arguments.
negbin_null_fit_start = function(params, fisher = NULL){
	k = length(params)
	if (k == 0L || !is.finite(params[k]) || params[k] <= NEGBIN_POISSON_BOUNDARY_LOG_THETA) return(list(params = params, fisher = fisher))
	params[k] = NEGBIN_POISSON_BOUNDARY_LOG_THETA
	list(params = params, fisher = NULL)
}

# The fit at the Poisson limit: beta (with beta_j = delta when `j` is given)
# maximized with log(theta) held at NEGBIN_POISSON_LIMIT_LOG_THETA. NULL when it does
# not converge, or when the likelihood does not rise toward the limit at the
# boundary, i.e. the limit is not where this likelihood has its maximum.
negbin_poisson_limit_fit = function(X, y, start, j = NULL, delta = NULL, optimization_alg = "lbfgs", convergence_tol = NULL){
	k = ncol(X) + 1L
	if (length(start) != k || !all(is.finite(start))) return(NULL)
	start[k] = NEGBIN_POISSON_LIMIT_LOG_THETA
	fit = tryCatch(
		negbin_fit_cpp(
			X = X, y = as.integer(y), warm_start_params = start,
			fixed_idx = as.integer(c(j, k)), fixed_values = as.numeric(c(delta, NEGBIN_POISSON_LIMIT_LOG_THETA)),
			optimization_alg = optimization_alg, convergence_tol = convergence_tol
		),
		error = function(e) NULL
	)
	if (is.null(fit) || !isTRUE(fit$converged) || !is.finite(fit$logLik)) return(NULL)
	score = get_negbin_regression_score_cpp(X, as.numeric(y), c(as.numeric(fit$b), NEGBIN_POISSON_BOUNDARY_LOG_THETA))
	if (!isTRUE(score[k] > 0)) return(NULL)
	fit$dispersion_at_poisson_boundary = TRUE
	fit
}

# The null-restricted fit (beta_j = delta) for the likelihood tests, from the start
# `start` = c(beta, log(theta)) of the full fit. A refit that fails, or that ends so
# far out in theta that its log-likelihood is inaccurate, is replaced by the fit at
# the Poisson limit when that is where the maximum is; any other result is returned
# as it is. See the two functions above.
negbin_null_fit = function(X, y, j, delta, start, fisher = NULL, smart_cold_start = FALSE, optimization_alg = "lbfgs", convergence_tol = NULL){
	null_start = negbin_null_fit_start(start, fisher)
	fit = negbin_fit_cpp(
		X = X, y = as.integer(y),
		warm_start_params = null_start$params, warm_start_fisher_info = null_start$fisher,
		fixed_idx = j, fixed_values = delta,
		smart_cold_start = smart_cold_start,
		optimization_alg = optimization_alg, eps_g = NEGBIN_FIT_EPS_G, convergence_tol = convergence_tol
	)
	if (isTRUE(fit$converged) && isTRUE(log(as.numeric(fit$theta_hat)) <= NEGBIN_POISSON_LIMIT_LOG_THETA)) return(fit)
	if (is.null(null_start$params)) return(fit)
	negbin_poisson_limit_fit(X, y, null_start$params, j, delta, optimization_alg, convergence_tol) %||% fit
}

# Negative log-likelihood of a fit of (X, y): the fit's own value, except past
# NEGBIN_POISSON_LIMIT_LOG_THETA, where that value is inaccurate and the one at the
# Poisson limit is used.
negbin_fit_neg_loglik = function(X, y, fit, optimization_alg = "lbfgs", convergence_tol = NULL){
	value = as.numeric(fit$neg_loglik %||% fit$neg_log_lik %||% fit$neg_ll %||% -as.numeric(fit$logLik %||% fit$log_lik %||% NA_real_))[1L]
	log_theta = log(as.numeric(fit$theta_hat %||% NA_real_))[1L]
	if (!isTRUE(log_theta > NEGBIN_POISSON_LIMIT_LOG_THETA)) return(value)
	limit = negbin_poisson_limit_fit(X, y, c(as.numeric(fit$b), log_theta), optimization_alg = optimization_alg, convergence_tol = convergence_tol)
	if (is.null(limit)) value else -as.numeric(limit$logLik)
}

# A failed tight fit costs ~0.3 ms, against ~0.1 ms for a fallback fit, so the
# second attempt is not worth caching per object.
# DECISION-v1.1.0-TODO-325: `convergence_tol` (the object's get_convergence_tol()) is the optimizer's scale-free
# stopping rule; eps_g only steers L-BFGS's own stops.
negbin_fit_with_eps_fallback = function(fit_fun, ..., eps_g = NEGBIN_FIT_EPS_G, convergence_tol = NULL){
	res = edi_call_kernel_ct(fit_fun, ..., eps_g = eps_g, convergence_tol = convergence_tol)
	if (isTRUE(res$converged) || eps_g >= NEGBIN_FIT_EPS_G_FALLBACK) return(res)
	fallback = edi_call_kernel_ct(fit_fun, ..., eps_g = NEGBIN_FIT_EPS_G_FALLBACK, convergence_tol = convergence_tol)
	# Still unconverged: hand back the tight fit so callers see the original failure.
	if (isTRUE(fallback$converged)) fallback else res
}
negbin_fit_cpp = function(...) negbin_fit_with_eps_fallback(fast_neg_bin_cpp, ...)
negbin_fit_with_var_cpp = function(...) negbin_fit_with_eps_fallback(fast_neg_bin_with_var_cpp, ...)
