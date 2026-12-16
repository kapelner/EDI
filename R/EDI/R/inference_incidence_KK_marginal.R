#' Modified-Poisson Inference for KK Designs with Binary Responses
#'
#' Fits Zou's (2004) modified-Poisson working model for binary incidence
#' outcomes under a KK matching-on-the-fly design: a log-link Poisson model
#' \eqn{\log E[Y_i \mid w_i, x_i] = \beta_0 + \beta_T w_i + x_i^\top \gamma}
#' is fit to the binary (0/1) response by ordinary Poisson maximum likelihood
#' (a working, misspecified likelihood — the true response is Bernoulli, not
#' Poisson), and the coefficient standard errors are corrected by a
#' cluster-robust sandwich covariance rather than the (invalid, for a
#' misspecified likelihood) model-based Poisson information. Matched pairs
#' are treated as clusters (2 members) and reservoir subjects as singleton
#' clusters when computing the sandwich covariance, so the matched-pair
#' correlation induced by the design is accounted for even though the
#' modified-Poisson working model itself does not encode it directly.
#' \eqn{\exp(\hat\beta_T)} is the estimated risk ratio, directly interpretable
#' unlike a logistic regression's odds ratio (which only approximates the
#' risk ratio when the outcome is rare). \code{likelihood_tier = "none"}
#' (the sandwich-corrected inference is not a normalized model likelihood):
#' only Wald inference is exposed. See
#' \code{\link[EDI:InferenceAbstractKKMarginalIncid]{InferenceAbstractKKMarginalIncid}}
#' for the shared marginal-incidence fitting contract.
#'
#' @references Zou, G. (2004). "A Modified Poisson Regression Approach to
#'   Prospective Studies with Binary Data." \emph{American Journal of
#'   Epidemiology}, 159(7), 702-706, \doi{10.1093/aje/kwh090}; Kapelner, A.
#'   and Krieger, A. M. (2014). "Matching on-the-fly: Sequential allocation
#'   with higher power and efficiency." \emph{Biometrics}, 70(2), 378-388,
#'   \doi{10.1111/biom.12148}, for the KK matching-on-the-fly design this
#'   class is built for.
#'
#' @seealso \code{\link[EDI:InferenceIncidModifiedPoisson]{InferenceIncidModifiedPoisson}}
#'   for the non-KK analog.
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 10, response_type = 'incidence')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rbinom(10, 1, 0.5))
#' inf = InferenceIncidKKModifiedPoisson$new(seq_des)
#' inf$compute_estimate()
#' }
#' @eval rd_small_sample_section("InferenceIncidKKModifiedPoisson")
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged); p-values at \code{delta = 0} only, so
#' \code{delta != 0} and transformed responses are refused.
#' Here \eqn{r_i = y_i - \hat\mu_i} from the all-subject Poisson working model
#' fit on the intercept and covariates (the pairs enter only the cluster-robust
#' standard error). On a KK21
#' replay design (\code{condition_on_ws_for_rand_tests = FALSE}) it is exact at
#' \code{delta = 0}: KK21's pairs depend on the responses, the covariates and the
#' matching cutoff's own random draws, never on the assignment, so scores built on
#' the observed pairs serve every replayed assignment (the replays' own pairings are
#' ignored); there \code{delta != 0} and the score CI are refused. KK21stepwise
#' replay designs are refused (their weights regress on \code{w}, so their pairs
#' depend on the assignment).
#' @export
InferenceIncidKKModifiedPoisson = R6::R6Class("InferenceIncidKKModifiedPoisson",
	lock_objects = FALSE,
	inherit = InferenceAbstractKKMarginalIncid,
	public = list(
		# DECISION-v1.1.0-TODO-272h: pass-through so this class's own help page
		# documents the constructor arguments it inherits.
		#' @description Initialize KK modified-Poisson (log-link, robust variance) inference for a completed
		#'   incidence design; validates the binary matched/reservoir design and prepares the
		#'   caches it uses. All arguments are passed to the constructor of
		#'   \code{\link[EDI:InferenceAbstractKKMarginalIncid]{InferenceAbstractKKMarginalIncid}}.
		#' @param des_obj A completed KK \code{Design} object with an incidence response.
		#' @param model_formula Optional formula for covariate adjustment. If \code{NULL} (default), the formula from
		#'   the design object is used and its pre-computed design matrix is reused. If a formula
		#'   is provided, a new design matrix is constructed from the design's imputed covariates.
		#' @param verbose Whether to print progress messages. Default \code{FALSE}.
		#' @param smart_cold_start_default Whether to use smart cold start values by default for the model fit. \code{NULL}
		#'   (default) consults the global cold-start dispatch policy.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, model_formula = model_formula, verbose = verbose, smart_cold_start_default = smart_cold_start_default)
		},
		#' @description Compute the KK marginal incidence treatment-effect estimate
		#'   using the class-specific marginal risk-difference or risk-ratio
		#'   estimator and cache it for related
		#'   \code{\link[EDI:InferenceAbstractKKMarginalIncid]{InferenceAbstractKKMarginalIncid}}
		#'   methods.
		#' @param estimate_only Logical. If TRUE, skip variance component calculations.
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		#' @description Recomputes the KK marginal incidence estimate under
		#'   Bayesian-bootstrap weights.
		#' @param subject_or_block_weights Numeric vector. Subject- or block-level
		#'   bootstrap weights (expanded internally to row weights).
		#' @param estimate_only Logical. If TRUE, skip the weighted cluster-robust
		#'   sandwich variance calculation.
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
			X = private$build_design_matrix()
			if (is.null(X)) return(NA_real_)
			X = as.matrix(X)
			ok = is.finite(row_weights) & row_weights > 0 & is.finite(as.numeric(private$y))
			if (!any(ok)) return(NA_real_)
			X_fit = X[ok, , drop = FALSE]
			y_fit = as.numeric(private$y[ok])
			w_fit = as.numeric(row_weights[ok])
			mod = tryCatch(
				fast_poisson_regression_weighted_cpp(
					X = X_fit,
					y = y_fit,
					weights = w_fit,
					warm_start_beta = private$get_fit_warm_start_for_length("beta", ncol(X_fit)),
					warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X_fit)),
					smart_cold_start = private$smart_cold_start_default,
					optimization_alg = private$optimization_alg %||% "irls"
				),
				error = function(e) NULL
			)
			beta_hat_T = if (is.null(mod) || length(mod$b) < 2L) NA_real_ else as.numeric(mod$b[2L])
			private$cached_values$beta_hat_T = beta_hat_T
			private$cached_values$s_beta_hat_T = NA_real_
			if (!estimate_only && is.finite(beta_hat_T)) {
				coef_hat = as.numeric(mod$b)
				mu_hat = as.numeric(exp(X_fit %*% coef_hat))
				cluster_id = as.integer(private$get_cluster_ids()[ok])
				# Row scaling lets the existing cluster-sandwich kernel use the
				# weighted bread X' diag(w * mu) X and cluster scores scaled by
				# sqrt(w), matching the package's weighted-HC0 convention.
				X_weighted = X_fit * sqrt(w_fit)
				post_fit = tryCatch(
					glm_cluster_sandwich_post_fit_cpp(
						X_fit = X_weighted,
						y = y_fit,
						coef_hat = coef_hat,
						mu_hat = mu_hat,
						working_weights = mu_hat,
						cluster_id = cluster_id,
						j_treat = 2L
					),
					error = function(e) NULL
				)
				if (!is.null(post_fit) && is.finite(post_fit$se) && post_fit$se > 0) {
					private$cached_values$s_beta_hat_T = as.numeric(post_fit$se)
				}
			}
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-4): the score randomization hook read by
		# the shared compute_score_rand_pval(). The all-subject Poisson working model (pairs only enter the cluster-robust
		# SE): null fit of y on [1 | X] (no treatment column), r_i = y_i - mu_i (C++ incidence_null_unit_scores_cpp()).
		rand_score_residuals = function() count_rand_score_cached(private, "incid_modified_poisson", function() incidence_rand_score_glm(private, "poisson")),
		is_a_kk_modified_poisson = function() TRUE,
		# v1.1.0-TODO-294 plan TODO-6: edi_wald(se = <CR type>). The class fits with fast_poisson_regression_cpp(),
		# which returns no sandwich_parts, so the Poisson _with_var fitter is rerun on the same design from the converged
		# coefficients (it stops at once) for them (as InferenceCountRobustPoisson): X as fitted, W^1/2 X, the
		# whitened working residuals, V(mu) and the bread (X'WX)^-1, with the class's own clusters (KK pairs,
		# reservoir subjects as singletons). Its class-default SE is the CR0 of the same fit; every CR type applies.
		wald_cluster_parts = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$fit_context
			mod = private$cached_mod
			if (is.null(ctx) || is.null(mod)) return(edi_wald_cluster_parts(private, NULL))
			X_fit = as.matrix(ctx$X)
			b = as.numeric(mod$b)
			j = as.integer(ctx$j_treat)
			if (length(b) != ncol(X_fit) || !all(is.finite(b))) return(list(na_reason = "sandwich_fit_unavailable"))
			refit = tryCatch(fast_poisson_regression_with_var_cpp(X = X_fit, y = as.numeric(private$y), j = j,
				warm_start_beta = b), error = function(e) NULL)
			if (is.null(refit) || is.null(refit$sandwich_parts)) return(edi_wald_cluster_parts(private, NULL))
			edi_wald_cluster_parts(private, refit$sandwich_parts, cluster_ids = private$get_cluster_ids(), j = j,
				estimate = as.numeric(refit$b)[j], coef_names = colnames(X_fit))
		},
		max_abs_reasonable_coef = 25,
		best_X_colnames = NULL,
		cached_mod = NULL,
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			# Ensure we have the best design from the original data
			if (is.null(private$best_X_colnames)){
				private$shared(estimate_only = TRUE)
			}
			# Fallback if initial fit failed
			if (is.null(private$best_X_colnames)){
				return(self$compute_estimate(estimate_only = estimate_only))
			}
			# Use the same design matrix structure as the original fit
			X_cols = private$best_X_colnames
			X_data = private$get_X()

			if (length(X_cols) == 0L){
				# Univariate case
				X = cbind("(Intercept)" = 1, treatment = private$w)
			} else {
				# Multivariate case
				X_cov = X_data[, intersect(X_cols, colnames(X_data)), drop = FALSE]
				X = cbind("(Intercept)" = 1, treatment = private$w, X_cov)
			}
			fit = tryCatch(private$fit_modified_poisson(X, j_treat = 2L, estimate_only = estimate_only), error = function(e) NULL)
			if (is.null(fit) || !is.finite(fit$beta_hat)){
				return(NA_real_)
			}
			as.numeric(fit$beta_hat)
		},
		build_design_matrix = function(){
			private$create_design_matrix()
		},
		set_failed_fit_cache = function(){
			private$cache_nonestimable_estimate("kk_modified_poisson_fit_unavailable")
			private$cached_values$full_coefficients = NULL
			private$cached_values$full_vcov = NULL
			private$cached_values$summary_table = NULL
		},
		coefficients_are_usable = function(coef_hat){
			length(coef_hat) > 0L &&
				all(is.finite(coef_hat)) &&
				max(abs(coef_hat), na.rm = TRUE) <= private$max_abs_reasonable_coef
		},
		fit_modified_poisson = function(X_fit, j_treat, estimate_only = FALSE){
			mod = tryCatch(
				fast_poisson_regression_cpp(
					X = X_fit, 
					y = as.numeric(private$y),
					warm_start_beta = private$get_fit_warm_start_for_length("beta", ncol(X_fit)),
					warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X_fit))
				),
				error = function(e) NULL
			)
			if (is.null(mod)){
				return(NULL)
			}
			coef_hat = as.numeric(mod$b)
			if (length(coef_hat) != ncol(X_fit) || !private$coefficients_are_usable(coef_hat)){
				return(NULL)
			}
			if (estimate_only){
				return(list(
					beta_hat = coef_hat[j_treat],
					se = NA_real_,
					coefficients = coef_hat,
					vcov = NULL,
					summary_table = NULL,
					mod = mod
				))
			}
			mu_hat = as.numeric(exp(X_fit %*% coef_hat))
			if (length(mu_hat) != nrow(X_fit) || any(!is.finite(mu_hat)) || any(mu_hat <= 0)){
				return(NULL)
			}
			post_fit = tryCatch(
				glm_cluster_sandwich_post_fit_cpp(
					X_fit = X_fit,
					y = as.numeric(private$y),
					coef_hat = coef_hat,
					mu_hat = mu_hat,
					working_weights = mu_hat,
					cluster_id = private$get_cluster_ids(),
					j_treat = j_treat
				),
				error = function(e) NULL
			)
			if (is.null(post_fit)){
				return(NULL)
			}
			coef_names = colnames(X_fit)
			names(coef_hat) = coef_names
			vcov_robust = post_fit$vcov
			colnames(vcov_robust) = rownames(vcov_robust) = coef_names
			std_err = post_fit$std_err
			names(std_err) = coef_names
			z_vals = post_fit$z_vals
			names(z_vals) = coef_names
			list(
				beta_hat = post_fit$beta_hat,
				se = post_fit$se,
				coefficients = coef_hat,
				vcov = vcov_robust,
				mod = mod,
				summary_table = cbind(
					Value = coef_hat,
					`Std. Error` = std_err,
					`z value` = z_vals,
					`Pr(>|z|)` = 2 * stats::pnorm(-abs(z_vals))
				)
			)
		},
		get_standard_error = function(){
			private$shared()
			se = private$cached_values$s_beta_hat_T
			if (is.null(se) || length(se) == 0L) {
				return(NA_real_)
			}
			as.numeric(se)[1L]
		},
		get_degrees_of_freedom = function(){
			private$shared()
			private$cached_values$df %||% Inf
		},
		supports_likelihood_tests = function(){
			FALSE
		},
		supports_lik_ratio_param_bootstrap = function(){
			FALSE
		},
		get_supported_testing_types_impl = function(){
			"wald"
		},
		shared = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (identical(private$cached_values$nonestimable_reason, "modified_poisson_separation")) return(invisible(NULL))
			if (!estimate_only && isTRUE(private$cached_values$s_beta_hat_T > 0)) return(invisible(NULL))
			X_full = private$build_design_matrix()
			if (is.null(dim(X_full))){
				X_full = matrix(X_full, ncol = 2L)
			}
			if (is.null(colnames(X_full))) {
				colnames(X_full) = c("(Intercept)", "treatment", if (ncol(X_full) > 2L) private$get_covariate_names() else NULL)
			}
			reduced = private$reduce_design_matrix_preserving_treatment(X_full)
			X_fit = reduced$X
			j_treat = reduced$j_treat
			if (is.null(X_fit) || !is.finite(j_treat) || nrow(X_fit) <= ncol(X_fit)){
				private$set_failed_fit_cache()
				return(invisible(NULL))
			}
			fit = private$fit_modified_poisson(X_fit, j_treat, estimate_only = estimate_only)
			if (!is.null(fit)) {
				private$best_X_colnames = setdiff(colnames(X_fit), c("(Intercept)", "treatment"))
			}
			if (private$harden && is.null(fit) && ncol(X_full) > 2L){
				reduced = private$reduce_design_matrix_preserving_treatment(X_full[, 1:2, drop = FALSE])
				X_fit = reduced$X
				j_treat = reduced$j_treat
				if (!is.null(X_fit) && is.finite(j_treat) && nrow(X_fit) > ncol(X_fit)){
					fit = private$fit_modified_poisson(X_fit, j_treat, estimate_only = estimate_only)
				}
			}
			if (is.null(fit)){
				private$set_failed_fit_cache()
				return(invisible(NULL))
			}
			private$cached_mod = fit$mod %||% fit
			# Save warm start
			private$set_fit_warm_start(private$cached_mod$b, "beta", fisher = private$cached_mod$fisher_information)

			private$cached_values$fit_context = list(
				X = X_fit,
				j_treat = j_treat
			)
			private$cached_values$beta_hat_T = fit$beta_hat
			if (estimate_only) return(invisible(NULL))
			private$cached_values$s_beta_hat_T = fit$se
			private$cached_values$df = nrow(X_fit) - ncol(X_fit)
			private$cached_values$full_coefficients = fit$coefficients
			private$cached_values$full_vcov = fit$vcov
			private$cached_values$summary_table = fit$summary_table
			if (edi_poisson_wald_separated(X_fit, private$y, private$cached_mod$b)) {
				private$cached_values$full_vcov = NULL
				private$cached_values$summary_table = NULL
				private$cache_nonestimable_se("modified_poisson_separation")
				edi_warn_modified_poisson_separation_once(self, private)
			}
		},
		# @description Compute the KK marginal incidence asymptotic confidence
		#   interval using the cached marginal effect and design-aware standard
		#   error. See \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param alpha Numeric. Significance level (default 0.05).
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Compute the KK marginal incidence asymptotic two-sided
		#   p-value using the cached marginal effect and design-aware standard
		#   error. See \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param delta Numeric. Null value of the log risk ratio (default 0, i.e. risk ratio 1).
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		}
	)
)
#' G-Computation Risk-Difference Inference for KK Designs with Binary Responses
#'
#' Fits an all-subject logistic working model \eqn{\mathrm{logit}\,P(Y=1\mid w,x) =
#' \beta_0 + \beta_T w + \beta_X^\top x} for a KK incidence outcome using treatment
#' \eqn{w} and, optionally, all recorded covariates \eqn{x}, then estimates the
#' marginal (standardized, g-computation) risk difference
#' \eqn{\hat\theta = n^{-1}\sum_i \{\hat p(1, x_i) - \hat p(0, x_i)\}} by averaging
#' the fitted-model predicted risks under all-treated and all-control assignments
#' over the empirical covariate distribution (Robins 1986). Matched pairs are
#' treated as clusters and reservoir subjects are treated as singletons when
#' computing the sandwich covariance of the standardized estimator (the
#' delta-method variance of the empirical mean of the two counterfactual-risk
#' contrasts, not the naive logistic-regression coefficient variance).
#'
#' This estimator has \code{likelihood_tier = "none"}: the fitted logistic model
#' is a working model for standardization only, and reported inference is
#' sandwich/bootstrap-based, not likelihood-based. \code{compute_estimate()} fits
#' the model and returns \eqn{\hat\theta} on the risk-difference (probability)
#' scale; \code{compute_estimate_with_bootstrap_weights()} refits under
#' Bayesian-bootstrap subject weights for \code{compute_ci(procedure = edi_bootstrap(weights = "bayesian"))}.
#' Those weights affect the working-model fit only: the resulting predictions
#' are still averaged equally over the retained empirical covariate rows, so
#' every g-computation implementation in EDI targets the same
#' sample-conditional standardized estimand.
#' Jackknife deletes one cluster (matched pair or singleton reservoir subject) at
#' a time. If the working model fails to converge or the design has no
#' treatment-arm variation, the estimate is marked non-estimable via
#' \code{is_nonestimable()}.
#'
#' \strong{Separation.} When the logistic working model's fitted probabilities
#' are numerically 0 or 1 (the data look (quasi-)completely separated) the
#' working-model MLE does not exist and the fitted risks sit where the fitter
#' stopped. The class then raises one warning of class
#' \code{edi_logistic_separation_warning} per object (silent inside resampling);
#' the returned values are unchanged. A randomization test or an exact incidence
#' method is safer there.
#'
#' @references Robins, J. (1986). A new approach to causal inference in
#'   mortality studies with a sustained exposure period—application to control
#'   of the healthy worker survivor effect. \emph{Mathematical
#'   Modelling}, 7(9-12), 1393-1512. \doi{10.1016/0270-0255(86)90088-6}
#' @seealso \code{\link[EDI:InferenceIncidKKGCompRiskRatio]{InferenceIncidKKGCompRiskRatio}}
#'   for the risk-ratio analog on the same standardization machinery.
#'
#' @examples
#' seq_des = DesignSeqOneByOneKK14$new(n = 30, response_type = 'incidence')
#' \donttest{
#' for (i in 1:30) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rbinom(30, 1, 0.5))
#' inf = InferenceIncidKKGCompRiskDiff$new(seq_des)
#' inf$compute_estimate()
#' }
#' @eval rd_small_sample_section("InferenceIncidKKGCompRiskDiff")
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged); p-values at \code{delta = 0} only, so
#' \code{delta != 0} and transformed responses are refused.
#' Here \eqn{r_i = y_i - \hat p_i} from the all-subject logistic working model
#' fit on the intercept and covariates (the pairs enter only the standard
#' error), the logistic score as for the marginal risk difference of
#' \code{\link[EDI:InferenceIncidGCompRiskDiff]{InferenceIncidGCompRiskDiff}}.
#' Under separation (the treatment's maximum-likelihood estimate does not
#' exist) the null fit still exists, so this p-value stays finite where the
#' refit statistic is \code{NA}. Units the null fit separates (fitted mean
#' numerically equal to \eqn{y}) score 0; if every unit is separated the
#' p-value is 1.
#' On a KK21
#' replay design (\code{condition_on_ws_for_rand_tests = FALSE}) it is exact at
#' \code{delta = 0}: KK21's pairs depend on the responses, the covariates and the
#' matching cutoff's own random draws, never on the assignment, so scores built on
#' the observed pairs serve every replayed assignment (the replays' own pairings are
#' ignored); there \code{delta != 0} and the score CI are refused. KK21stepwise
#' replay designs are refused (their weights regress on \code{w}, so their pairs
#' depend on the assignment).
#' @export
InferenceIncidKKGCompRiskDiff = define_inference_class(
	classname = "InferenceIncidKKGCompRiskDiff",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"IncidenceKKGComputation"
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-4): the score randomization hook read by
		# the shared compute_score_rand_pval(). The all-subject g-computation working model (pairs only enter the SE) is logistic, and at beta_T = 0 the gradient
		# of the marginal risk difference in the coefficients points along beta_T, so the statistic is the logistic score: null fit of
		# y on [1 | X] (no treatment column), r_i = y_i - expit(eta_i) (C++ incidence_null_unit_scores_cpp()).
		rand_score_residuals = function() count_rand_score_cached(private, "incid_logit", function() incidence_rand_score_glm(private, "logit")),
		build_design_matrix = function(){
			private$create_design_matrix()
		},
		get_estimand_type = function() "RD",
		# v1.1.0-TODO-294 plan TODO-6: edi_wald(se = <CR type>): the logistic working fit's post-fit sandwich_parts
		# (C++ gcomp_logistic_cluster_post_fit_cpp(): X as fitted, W^1/2 X, whitened residuals, V(mu), bread; the
		# design's KK pairs with reservoir singletons as clusters) and the delta-method gradient of the effect,
		# as the tier-2 InferenceIncidGCompRiskDiff; every CR type (registry sandwich_fit "cluster").
		wald_cluster_parts = function(){
			private$shared(estimate_only = FALSE)
			p = edi_wald_gcomp_parts(private, "rd")
			if (is.null(p) || !is.null(p$na_reason)) return(p)
			edi_wald_cluster_parts(private, p$sandwich_parts, cluster_ids = p$sandwich_parts$cluster_ids %||% private$get_cluster_ids(),
				gradient = p$gradient, estimate = p$estimate, scale = p$scale)
		}
	),
	overrides = list(
		public = c(
			"initialize",
			"compute_estimate", "get_standard_error", "compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_two_sided_pval_private",
			"compute_wald_confidence_interval_private",
			"compute_rand_two_sided_pval_private",
			"check_testing_type_private",
			"compute_bootstrap_two_sided_pval_private",
			"compute_bayesian_bootstrap_confidence_interval_private",
			"compute_jackknife_wald_confidence_interval_private",
			"compute_subsampling_confidence_interval_private",
			"compute_asymp_confidence_interval_private",
			"compute_wald_two_sided_pval_private",
			"approximate_bootstrap_distribution_beta_hat_T_private",
			"get_supported_testing_types_private",
			"compute_bootstrap_confidence_interval_private",
			"compute_bayesian_bootstrap_two_sided_pval_private",
			"compute_jackknife_wald_two_sided_pval_private",
			"compute_subsampling_two_sided_pval_private",
			"compute_m_out_of_n_bootstrap_two_sided_pval_private",
			"compute_m_out_of_n_bootstrap_confidence_interval_private",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"compute_treatment_estimate_during_randomization_inference",
			"get_supported_testing_types_impl",
			"compute_basic_match_data",
			"build_design_matrix",
			"get_estimand_type",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate",
			"compute_rr_resampling_pivot",
			"compute_rr_subsampling_two_sided_pval", "compute_rr_subsampling_confidence_interval",
			"compute_rr_m_out_of_n_bootstrap_two_sided_pval", "compute_rr_m_out_of_n_bootstrap_confidence_interval"
		)
	),
	metadata = list(likelihood_tier = "none")
)


#' @R6method InferenceIncidKKGCompRiskDiff$get_standard_error
#' @description Standard error of the g-computation effect estimate (see
#'   \code{compute_estimate()}): for the risk difference, the delta-method standard
#'   error of the difference of the standardized all-treated and all-control risks; for the
#'   risk ratio, the delta-method standard error of the ratio (the ratio times the
#'   standard error of its logarithm). It is built from the sandwich covariance of the
#'   logistic working model's coefficients and conditions on the observed covariates used
#'   for standardization. The model is fit on first use and the result cached.
#' @return A single numeric standard error, or \code{NA_real_} if it is unavailable
#'   (for example when the working model could not be fit).
NULL

#' @R6method InferenceIncidKKGCompRiskDiff$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL
#' G-Computation Risk-Ratio Inference for KK Designs with Binary Responses
#'
#' Fits the same all-subject logistic working model as
#' \code{\link[EDI:InferenceIncidKKGCompRiskDiff]{InferenceIncidKKGCompRiskDiff}}
#' for a KK incidence outcome using treatment and, optionally, all recorded
#' covariates, then estimates the marginal (standardized, g-computation) risk
#' ratio \eqn{\hat\theta = \left(n^{-1}\sum_i \hat p(1, X_i)\right) /
#' \left(n^{-1}\sum_i \hat p(0, X_i)\right)} by averaging fitted-model predicted
#' risks under all-treated and all-control assignments over the empirical
#' covariate distribution (Robins 1986). Matched pairs are treated as clusters
#' and reservoir subjects are treated as singletons when computing the sandwich
#' covariance; the delta method is applied on the log-risk-ratio scale to keep
#' the reported ratio and its confidence interval positive, then
#' back-transformed for reporting.
#'
#' This estimator has \code{likelihood_tier = "none"}. If the working model
#' fails to converge, has no treatment-arm variation, or the all-control
#' standardized risk is zero (undefined ratio), the estimate is marked
#' non-estimable via \code{is_nonestimable()}.
#'
#' \strong{Bayesian-bootstrap intervals.} The \code{type = "studentized"}
#' (\code{"bootstrap-t"}) interval of
#' \code{$compute_ci(procedure = edi_bootstrap(weights = "bayesian"))} is studentized on the
#' raw risk-ratio scale and undercovers in small samples: in a simulation with a
#' logistic outcome model, two covariates and a true risk ratio of about 1.4, a nominal
#' 95\% interval covered about 89\% of the time at \eqn{n = 60} and about 93\% at
#' \eqn{n = 200}. Large replicate estimates come with large replicate standard
#' errors, which compresses the upper tail of the pivot, so the interval misses
#' mostly on one side (the true ratio falls below the lower bound). For small
#' samples prefer \code{type = "symmetric-percentile-t"}, a symmetric studentized
#' interval built on the log risk-ratio scale and back-transformed (about 93\% in
#' the same simulation), or the log-scale \code{type = "wald"} or
#' \code{type = "basic"} intervals or \code{type = "percentile"} (about 94\%).
#' \code{"symmetric-percentile-t"} is available only for the risk-ratio classes.
#'
#' \strong{Separation.} When the logistic working model's fitted probabilities
#' are numerically 0 or 1 (the data look (quasi-)completely separated) the
#' working-model MLE does not exist and the fitted risks sit where the fitter
#' stopped. The class then raises one warning of class
#' \code{edi_logistic_separation_warning} per object (silent inside resampling);
#' the returned values are unchanged. A randomization test or an exact incidence
#' method is safer there.
#'
#' \strong{Subsampling and m-out-of-n.} The subsampling and m-out-of-n bootstrap
#' p-values and intervals use the log-scale pivot \eqn{\sqrt{b}(\log\widehat{RR}^* -
#' \log\widehat{RR})}. At the default size \eqn{b = m = \lfloor n^{0.7} \rfloor} (21 at
#' \eqn{n = 80}) a draw has only a few events per arm, so with non-negligible probability
#' it is \emph{degenerate}: (i) an arm of the draw has no events or only events, (ii) the
#' logistic fit reports that it did not converge, or (iii) the fit is (quasi-)separated, i.e.
#' some fitted probability is numerically 0 or 1 (\eqn{|x_i^\top\hat\beta| \ge
#' \mathrm{logit}(1 - 10^{-8})}, the criterion of the separation warning). A degenerate
#' draw's log risk ratio is about \eqn{\pm 20}, where the fitter stopped. Subsampling
#' estimates the sampling law of the estimator at size \eqn{b} and relies on it being close
#' to the law at size \eqn{n} (Politis, Romano and Wolf 1999, Theorem 2.2.1; 2001); at small
#' \eqn{b} that law puts a few percent of its mass on these atoms, which land in the tail the
#' test uses and put a floor of about twice their fraction under the p-value. Kept, they made
#' the tests almost never reject (null size 0.005 for subsampling and 0.000 for m-out-of-n at
#' \eqn{n = 80}, nominal 0.05). Degenerate draws are therefore unusable: the
#' \code{edi_subsampling()} and \code{edi_bootstrap(m = "auto")}
#' replicates (\code{resampled_draws()}) are
#' \code{NaN} for them. If fewer than \code{min_fraction_usable_samples} (default 0.8) of
#' the \code{B} draws are usable (not degenerate and not failed), the p-value or interval is
#' \code{NA}, the reason (\code{"subsampling_too_few_usable_draws_fraction"} or
#' \code{"m_out_of_n_too_few_usable_draws_fraction"}) is recorded and one warning of class
#' \code{edi_procedure_na_warning} is raised (silent inside resampling); otherwise the
#' usable draws are used. In a null simulation at \eqn{n = 80} (200 data sets, event rate
#' about 0.41, \code{B = 199}) dropping the degenerate draws alone gave null sizes of 0.040
#' (subsampling) and 0.030 (m-out-of-n). The default cap is 0.8 rather than the 0.95 of the
#' ordinary bootstrap's \code{na.rm = TRUE} rule because degenerate draws pile up in the data sets
#' where \eqn{\log\widehat{RR}} is extreme, which are the ones a test should reject: in the same
#' simulation a cap of 0.95 returned \code{NA} for 9\% (subsampling) and 29\% (m-out-of-n) of the
#' null data sets, including 7 and 9 of the 11 where the Wald test rejects, and the size among the
#' rest fell to 0.016 and 0.000 (0.90: \code{NA} for 2\% and 5\%, size 0.031 and 0.011); at 0.8
#' no data set was \code{NA} and the sizes stayed 0.040 and 0.030. Set
#' \code{min_fraction_usable_samples} higher to return \code{NA} sooner, or lower (down to 0) to use
#' whatever usable draws there are.
#' \strong{The p-value is symmetric.} With the pivot draws
#' \eqn{T^*_j = \sqrt{b}(\log\widehat{RR}^*_j - \log\widehat{RR})} (\eqn{\sqrt{m}} for m-out-of-n) and
#' \eqn{t = \sqrt{n}(\log\widehat{RR} - \log\delta)}, it is the share of usable draws with
#' \eqn{|T^*_j| \ge |t|} (at least \eqn{1/B}), not the equal-tailed
#' \eqn{2\min\{P(T^* \le t), P(T^* \ge t)\}}. At small \eqn{b} the law of \eqn{\log\widehat{RR}^*} is
#' skewed toward the observed effect: in a data set with an extreme estimate one arm has few events,
#' so the draws have a heavy tail on the side of \eqn{t} and almost none on the other side, and the
#' equal-tailed rule doubles that heavy tail. Null size at \eqn{n = 80} (200 data sets, \code{B = 199},
#' nominal 0.05, Wald 0.055 / 0.050): \code{InferenceIncidGCompRiskRatio} subsampling 0.040 to 0.055 and
#' m-out-of-n 0.030 to 0.035; \code{InferenceIncidKKGCompRiskRatio} 0.015 to 0.045 and 0.010 to 0.015
#' (its m-out-of-n pivot is about 15\% wider than the Wald scale, so it stays conservative). The
#' confidence intervals are unchanged (basic, equal-tailed quantiles of the same pivot), so a
#' p-value and an interval can disagree at the boundary.
#' For the risk ratio the ordinary bootstrap
#' (\code{compute_pval()}/\code{compute_ci()} with \code{procedure = edi_bootstrap()})
#' is the recommended resampling method: the estimator is smooth, the \eqn{n}-out-of-\eqn{n}
#' bootstrap is consistent, and resampling fewer than \eqn{n} units only adds these
#' small-sample failures. Firth-penalized fits inside the draws are planned as an option.
#'
#' @references Robins, J. (1986). A new approach to causal inference in
#'   mortality studies with a sustained exposure period—application to control
#'   of the healthy worker survivor effect. \emph{Mathematical
#'   Modelling}, 7(9-12), 1393-1512. \doi{10.1016/0270-0255(86)90088-6}
#'
#' @examples
#' seq_des = DesignSeqOneByOneKK14$new(n = 60, response_type = 'incidence')
#' \donttest{
#' for (i in 1:60) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rbinom(60, 1, 0.5))
#' inf = InferenceIncidKKGCompRiskRatio$new(seq_des)
#' inf$compute_estimate()
#' }
#' @eval rd_small_sample_section("InferenceIncidKKGCompRiskRatio")
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged); p-values at \code{delta = 0} only, so
#' \code{delta != 0} and transformed responses are refused.
#' Here \eqn{r_i = y_i - \hat p_i} from the all-subject logistic working model
#' fit on the intercept and covariates (the pairs enter only the standard
#' error), the logistic score as for the marginal risk ratio of
#' \code{\link[EDI:InferenceIncidGCompRiskRatio]{InferenceIncidGCompRiskRatio}}.
#' Under separation (the treatment's maximum-likelihood estimate does not
#' exist) the null fit still exists, so this p-value stays finite where the
#' refit statistic is \code{NA}. Units the null fit separates (fitted mean
#' numerically equal to \eqn{y}) score 0; if every unit is separated the
#' p-value is 1.
#' On a KK21
#' replay design (\code{condition_on_ws_for_rand_tests = FALSE}) it is exact at
#' \code{delta = 0}: KK21's pairs depend on the responses, the covariates and the
#' matching cutoff's own random draws, never on the assignment, so scores built on
#' the observed pairs serve every replayed assignment (the replays' own pairings are
#' ignored); there \code{delta != 0} and the score CI are refused. KK21stepwise
#' replay designs are refused (their weights regress on \code{w}, so their pairs
#' depend on the assignment).
#' @export
InferenceIncidKKGCompRiskRatio = define_inference_class(
	classname = "InferenceIncidKKGCompRiskRatio",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"IncidenceKKGComputation"
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-4): the score randomization hook read by
		# the shared compute_score_rand_pval(). The all-subject g-computation working model (pairs only enter the SE) is logistic, and at beta_T = 0 the gradient
		# of the marginal risk ratio in the coefficients points along beta_T, so the statistic is the logistic score: null fit of
		# y on [1 | X] (no treatment column), r_i = y_i - expit(eta_i) (C++ incidence_null_unit_scores_cpp()).
		rand_score_residuals = function() count_rand_score_cached(private, "incid_logit", function() incidence_rand_score_glm(private, "logit")),
		build_design_matrix = function(){
			private$create_design_matrix()
		},
		get_estimand_type = function() "RR",
		# v1.1.0-TODO-294 plan TODO-6: edi_wald(se = <CR type>): the logistic working fit's post-fit sandwich_parts
		# (C++ gcomp_logistic_cluster_post_fit_cpp(): X as fitted, W^1/2 X, whitened residuals, V(mu), bread; the
		# design's KK pairs with reservoir singletons as clusters) and the delta-method gradient of the effect (on the log scale for the ratio),
		# as the tier-2 InferenceIncidGCompRiskRatio; every CR type (registry sandwich_fit "cluster").
		wald_cluster_parts = function(){
			private$shared(estimate_only = FALSE)
			p = edi_wald_gcomp_parts(private, "rr")
			if (is.null(p) || !is.null(p$na_reason)) return(p)
			edi_wald_cluster_parts(private, p$sandwich_parts, cluster_ids = p$sandwich_parts$cluster_ids %||% private$get_cluster_ids(),
				gradient = p$gradient, estimate = p$estimate, scale = p$scale)
		},
		# v1.0.6-TODO-116 (a): adds the log(RR) symmetric studentized interval.
		bayesian_bootstrap_ci_types = gcomp_rr_bayesian_bootstrap_ci_types
	),
	overrides = list(
		public = c(
			"initialize",
			"compute_estimate", "get_standard_error", "compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_two_sided_pval_private",
			"compute_wald_confidence_interval_private",
			"compute_rand_two_sided_pval_private",
			"check_testing_type_private",
			"compute_bootstrap_two_sided_pval_private",
			"compute_bayesian_bootstrap_confidence_interval_private",
			"compute_jackknife_wald_confidence_interval_private",
			"compute_subsampling_confidence_interval_private",
			"compute_asymp_confidence_interval_private",
			"compute_wald_two_sided_pval_private",
			"approximate_bootstrap_distribution_beta_hat_T_private",
			"get_supported_testing_types_private",
			"compute_bootstrap_confidence_interval_private",
			"compute_bayesian_bootstrap_two_sided_pval_private",
			"compute_jackknife_wald_two_sided_pval_private",
			"compute_subsampling_two_sided_pval_private",
			"compute_m_out_of_n_bootstrap_two_sided_pval_private",
			"compute_m_out_of_n_bootstrap_confidence_interval_private",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"compute_treatment_estimate_during_randomization_inference",
			"get_supported_testing_types_impl",
			"compute_basic_match_data",
			"build_design_matrix",
			"get_estimand_type",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate",
			"compute_rr_resampling_pivot",
			"compute_rr_subsampling_two_sided_pval", "compute_rr_subsampling_confidence_interval",
			"compute_rr_m_out_of_n_bootstrap_two_sided_pval", "compute_rr_m_out_of_n_bootstrap_confidence_interval",
			"bayesian_bootstrap_ci_types"
		)
	),
	metadata = list(likelihood_tier = "none")
)


#' @R6method InferenceIncidKKGCompRiskRatio$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

# DECISION-v1.1.0-TODO-272h: this class's constructor comes from a component or abstract
# parent documented on another page, so its arguments are documented here too.
#' @R6method InferenceIncidKKGCompRiskRatio$initialize
#' @description Initialize KK marginal g-computation inference for the risk ratio of a completed
#'   incidence design; prepares the KK match structure used by the cluster-robust sandwich
#'   covariance.
#' @param des_obj A completed KK \code{Design} object with an incidence response.
#' @param model_formula Optional formula for covariate adjustment. If \code{NULL} (default), the formula from
#'   the design object is used and its pre-computed design matrix is reused. If a formula
#'   is provided, a new design matrix is constructed from the design's imputed covariates.
#' @param verbose Whether to print progress messages. Default \code{FALSE}.
#' @param smart_cold_start_default Whether to use smart cold start values by default for the model fit. \code{NULL}
#'   (default) consults the global cold-start dispatch policy.
#' @return A new \code{InferenceIncidKKGCompRiskRatio} object.
NULL
