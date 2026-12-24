# Refs: DECISION-v1.1.0-TODO-300f
#' GLMM Inference for KK Designs with Count Response
#'
#' Fits a Poisson GLMM for count responses under a KK matching-on-the-fly design.
#' The random intercept per matched pair is integrated out via Gauss-Hermite quadrature.
#'
#' The likelihood is maximised by an internal Rcpp routine.
#'
#' @details
#' \strong{Model.} \eqn{Y_{ij} \mid b_i \sim \mathrm{Poisson}(\mu_{ij})} with
#' \eqn{\log \mu_{ij} = X_{ij}'\beta + \beta_T \cdot W_{ij} + b_i}, where
#' \eqn{i} indexes matched pairs, \eqn{j \in \{1, 2\}} the two subjects within
#' a pair, \eqn{W_{ij}} is the treatment indicator, and \eqn{b_i \sim
#' \mathcal{N}(0, \sigma_b^2)} is a pair-level random intercept absorbing
#' within-pair correlation induced by matching. \eqn{\beta_T} is a log-rate
#' (log relative risk) treatment effect: \eqn{\exp(\hat\beta_T)} is the
#' estimated rate ratio. The random effect is integrated out of the marginal
#' likelihood by (non-adaptive) Gauss-Hermite quadrature with 60 fixed nodes
#' rather than a Laplace approximation.
#'
#' \strong{Likelihood tier.} \code{likelihood_tier = "full"}: both Wald
#' (see \strong{Wald standard error} below) and likelihood-ratio testing types are
#' available. The likelihood-ratio, score and gradient CIs/p-values are the
#' GLMM's own model-based tests, as in the other KK GLMM classes; they are not
#' widened against the Wald result (before 1.0.5 each reported the larger
#' p-value / wider interval of the model test and the Wald test).
#'
#' \strong{Wald standard error.} The model standard error is from the inverse
#' of the observed information (the negative Hessian of the quadrature
#' marginal log-likelihood in \eqn{(\beta, \log\sigma_b)} at the MLE). The default
#' \code{edi_wald()} uses the class's own standard error (also \code{edi_wald(se = "class_default")}),
#' with a normal reference: the larger usable one of the model and CR3-type standard errors. The
#' CR3-type estimate approximates deleting one matched pair or reservoir subject at a time.
#' Where that calculation is inapplicable, the refitted jackknife takes its place in
#' the comparison. The pair-clustered types \code{"CR0"} and \code{"CR1"} are available per
#' call (\code{edi_wald(se = "CR1")}, t reference). They are not the default here, unlike in the other KK
#' count likelihood classes, because CR1 intervals were too short when the pairs differ strongly (13.8\% of
#' nominal 95\% intervals missed the true effect at a random-intercept standard deviation of 2 and
#' 100 subjects, against 4.1\% with this rule).
#'
#' \strong{Assumptions.} Count response modeled as conditionally Poisson given
#' the random intercept (equidispersion conditional on \eqn{b_i}); pair-level
#' random effects independent across pairs; a KK matching-on-the-fly design.
#'
#' @references
#' Kapelner, A. and Krieger, A. M. (2014). Matching on-the-fly: Sequential
#' allocation with higher power and efficiency. \emph{Biometrics}, 70(2),
#' 378-388. \doi{10.1111/biom.12148}. (KK14 in \code{REFERENCES.md}.)
#'
#' @seealso Analogous Python API for Poisson/count GLMs:
#'   \href{https://www.statsmodels.org/stable/discretemod.html}{statsmodels discrete models}.
#'   \href{https://en.wikipedia.org/wiki/Generalized_linear_model}{Generalized linear model} and
#'   \href{https://en.wikipedia.org/wiki/Gauss–Hermite_quadrature}{Gauss-Hermite quadrature} (orientation).
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 10, response_type = 'count')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rpois(10, 2))
#' inf = InferenceCountKKGLMM$new(seq_des)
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
#' Here \eqn{r_i} is the posterior mean, over unit \eqn{i}'s pair random
#' intercept, of \eqn{y_i - \exp(\eta_i + b)} at the null Poisson GLMM fit
#' (60-node Gauss-Hermite rule, as the class's kernel).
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
#' interval is for the log rate ratio \eqn{\delta} and is approximate, as the null is (through the rounding the
#' p-value is a step function of \eqn{\delta}).
#' @eval rd_small_sample_section("InferenceCountKKGLMM")
#' @export
InferenceCountKKGLMM = define_inference_class("InferenceCountKKGLMM",
	inherit = Inference,
	# 2026-08-19 (fix_inference_hierarchy.md "KK And IVWC Estimators", "Migrate
	# KK GEE and GLMM classes"): flipped from the hybrid `inherit =
	# InferenceParamBootstrap` state, same fix as InferenceContinKKGLMM above.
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
		#' @description Initialize a KK Poisson-GLMM inference object for a matched-pair KK
		#'   design with a count response and prepare the matched-pair random-intercept
		#'   likelihood machinery; see the class topic for the model.
		#' @param des_obj A completed KK matching-on-the-fly \code{Design} object
		#'   (\code{\link[EDI:DesignSeqOneByOneKK14]{DesignSeqOneByOneKK14}} or subclass) with a
		#'   count response.
		#' @param model_formula Optional formula for covariate adjustment. If \code{NULL}
		#'   (default), the formula from the design object is used.
		#' @param optimization_alg Optimization algorithm passed to the likelihood maximizer:
		#'   \code{"newton_raphson"} or \code{"lbfgs"} (\code{"irls"} is not available for this
		#'   model). If \code{NULL} (default), an algorithm is dispatched via the package's
		#'   optimizer policy (Newton-Raphson for this class).
		#' @param verbose Whether to print progress messages.
		#' @param smart_cold_start_default Whether to use smart starting values for the optimizer.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, optimization_alg = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			if (should_run_asserts()) {
				assertFormula(model_formula, null.ok = TRUE)
			}
			# allow_irls = FALSE: the native Poisson-GLMM kernel optimizes the quadrature
			# marginal likelihood with Newton-Raphson or L-BFGS only and rejects "irls"
			# (every fit would come back unconverged), so refuse it here at construction.
			self$set_optimization_alg(optimization_alg, allow_irls = FALSE)
			super$initialize(des_obj, model_formula = model_formula, verbose = verbose, smart_cold_start_default = smart_cold_start_default)
			private$init_kk_glmm_shared(des_obj)
		},
		#' @description Point estimate of the treatment log-rate coefficient \eqn{\beta_T} from a
		#'   Poisson GLMM with a matched-pair random intercept, fit by maximizing the
		#'   Gauss-Hermite-quadrature-integrated marginal likelihood (internal Rcpp routine). See the class topic for the model form.
		#' @param estimate_only If \code{TRUE}, skip variance-component calculations.
		#' @return Numeric scalar: the treatment coefficient on the log-rate (link) scale, i.e.
		#'   \eqn{\exp(\hat\beta_T)} is a rate ratio.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		#' @description Recomputes the KK Poisson-GLMM treatment estimate under nonparametric/
		#'   Bayesian-bootstrap subject-or-block weights, refitting the weighted GLMM
		#'   (\code{compute_weighted_glmm_bootstrap_estimate()}), in which each matched pair's
		#'   (and each reservoir subject's) integrated log-likelihood is multiplied by its
		#'   weight, so an integer weight equals replicating the pair. Standard error, degrees of
		#'   freedom, and the cached summary table are cleared/set to \code{NA}/\code{Inf}/
		#'   \code{NULL} since only the point estimate is meaningful under resampling weights.
		#'   Falls back to the unweighted point estimate when the weights are effectively
		#'   constant.
		#' @param subject_or_block_weights Numeric vector of nonnegative bootstrap replicate
		#'   weights, one per subject or per matched block (KK match structure).
		#' @param estimate_only If \code{TRUE}, compute only the weighted point estimate (this
		#'   method never computes a weighted standard error regardless of this argument).
		#' @return Numeric scalar treatment-effect estimate (log-rate scale) under the given
		#'   weights.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			if (weights_are_effectively_constant(row_weights)) {
				beta_hat_T = as.numeric(self$compute_estimate(estimate_only = TRUE))[1L]
				if (is.finite(beta_hat_T)) {
					private$cached_values$beta_hat_T = beta_hat_T
					private$cached_values$s_beta_hat_T = NA_real_
					private$cached_values$df = Inf
					private$cached_values$summary_table = NULL
					return(private$cached_values$beta_hat_T)
				}
			}
			beta_hat_T = private$compute_weighted_glmm_bootstrap_estimate(row_weights)
			private$cached_values$beta_hat_T = as.numeric(beta_hat_T)[1L]
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$df = Inf
			private$cached_values$summary_table = NULL
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-9): the score randomization statistic's null
		# scores, the Poisson random-intercept GLMM on the null design (kk_poisson_glmm_rand_score_residuals()).
		rand_score_residuals = function(delta = 0) rand_score_at_delta(self, private, "kk_poisson_glmm", function() kk_poisson_glmm_rand_score_residuals(private), delta),
		# Generic-`self$`-aliased overrides for the two compute_lik_ratio_*
		# methods below, whose bodies call `super$...()` under the old R6
		# ladder (reaching InferenceAsympLik's generic dispatch, now the
		# LikelihoodTests component) -- same pattern as
		# CountKKHurdlePoissonOneLikLikelihoodSource/
		# CountKKCondPoissonOneLikLikelihoodSource earlier this stretch.
		compute_lik_ratio_confidence_interval_generic = InferenceAsympLik$private_methods$compute_lik_ratio_confidence_interval_private,
		compute_lik_ratio_two_sided_pval_generic = InferenceAsympLik$private_methods$compute_lik_ratio_two_sided_pval_private,
		cached_vc_params = NULL,
		glmm_response_type = function() "count",
		# v1.1.0-TODO-294 plan TODO-11: edi_wald(se = "CR0" / "CR0b" / "CR1") on KK designs, the cluster sandwich of the
		# Poisson GLMM's marginal likelihood (poisson_glmm_cluster_sandwich_parts_cpp(), plan TODO-22, the class kernel's
		# adaptive rule); log sigma held at its estimate at its boundary (DECISION-v1.1.0-TODO-294am pending).
		# v1.1.0-TODO-25: `params` (default the class fit's) evaluates the parts at another fit, a null fit of the robust
		# score / LR (the spec's robust_cluster_parts()), so those tests and the Wald CR types share one layout.
		wald_cluster_parts = function(params = NULL){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			fit = private$cached_mod
			if (is.null(ctx) || is.null(fit)) return(edi_wald_cluster_parts(private, NULL))
			params = as.numeric(params %||% c(fit$b, fit$log_sigma))
			j = as.integer(ctx$j_treat)
			sp = tryCatch(poisson_glmm_cluster_sandwich_parts_cpp(as.matrix(ctx$X), as.numeric(ctx$y), as.integer(ctx$group_id), params,
				KK_POISSON_GLMM_N_GH), error = function(e) NULL)
			edi_wald_random_effect_parts(private, sp, n_rows = length(ctx$y), j = j, estimate = params[j])
		},
		compute_weighted_glmm_bootstrap_estimate = function(row_weights){
			group_id = kk_glmm_group_ids(private$m, private$n)
			# drop rows with zero or non-finite weight
			ok = is.finite(row_weights) & row_weights > 0 & is.finite(as.numeric(private$y))
			if (!any(ok)) {
				private$cache_nonestimable_estimate("kk_poisson_glmm_weighted_no_rows")
				return(NA_real_)
			}
			if (ncol(as.matrix(private$get_X())) > 0) {
				X_fit = private$create_design_matrix()
			} else {
				X_fit = cbind(`(Intercept)` = 1, w = private$w)
			}
			X_fit = as.matrix(X_fit)[ok, , drop = FALSE]
			y_ok = as.numeric(private$y)[ok]
			gid_ok = as.integer(group_id)[ok]
			rw_ok = as.numeric(row_weights)[ok]
			j_T = 1L
			n_params = ncol(X_fit) + 1L
			if (isTRUE(edi_treatment_separated(X_fit, y_ok, j_T + 1L, "poisson"))) {
				private$cache_nonestimable_estimate("kk_glmm_extreme_treatment_coefficient")
				return(NA_real_)
			}
			fit = tryCatch(
				fast_poisson_glmm_cpp(
					X        = X_fit,
					y        = y_ok,
					group_id = gid_ok,
					j_T      = j_T,
					row_weights = rw_ok,
					warm_start_params = private$get_fit_warm_start_for_length("params", n_params),
					smart_cold_start  = private$smart_cold_start_default,
					estimate_only     = TRUE,
					optimization_alg  = private$optimization_alg
				),
				error = function(e) NULL
			)
			if (!is.null(fit) && isTRUE(fit$converged)) {
				beta_hat_T = as.numeric(fit$b[j_T + 1L])
				if (is.finite(beta_hat_T) && abs(beta_hat_T) <= private$max_abs_reasonable_coef) {
					private$clear_nonestimable_state()
					return(beta_hat_T)
				}
			}
			# v1.1.0-TODO-321: a failed native weighted fit is nonestimable; glmmTMB is never run in its place.
			private$cache_nonestimable_estimate("kk_poisson_glmm_weighted_fit_failed")
			NA_real_
		},
		supports_likelihood_tests = function() TRUE,
		get_supported_testing_types_impl = function(){
			c("wald", "score", "lik_ratio", "gradient")
		},
		shared = function(estimate_only = FALSE){
			fit_kk_glmm(private, estimate_only)
			if (!estimate_only) {
				.inflate_kk_onelik_standard_error_with_jackknife(private, self)
				# v1.0.7-TODO-137: a cached summary table carries the model SE; show the
				# Wald SE (the larger of model and jackknife) in its treatment row so
				# get_summary() matches the Wald CI.
				kk_glmm_sync_summary_treatment_se(private)
			}
		},
		# DECISION-v1.1.0-TODO-294ak: edi_bootstrap(type = "studentized", se = "auto") divides by the class's own SE. The
		# replicate fits cache the model SE only, so the larger-of-two rule is applied here, as on the observed fit.
		studentized_replicate_own_se = function(){
			.inflate_kk_onelik_standard_error_with_jackknife(private, self, in_resampling = TRUE)
			as.numeric(private$cached_values$s_beta_hat_T %||% NA_real_)[1L]
		},
		shared_rcpp = function(estimate_only = FALSE){
			if (!prepare_kk_glmm_fit(private, estimate_only)) return(invisible(NULL))
			group_id = kk_glmm_group_ids(private$m, private$n)
			if (ncol(as.matrix(private$get_X())) > 0){
				X_fit = private$create_design_matrix()
			} else {
				X_fit = cbind(`(Intercept)` = 1, w = private$w)
			}
			if ("treatment" %in% colnames(X_fit))
				colnames(X_fit)[colnames(X_fit) == "treatment"] = "w"
			X_fit = as.matrix(X_fit)
			j_T_r = which(colnames(X_fit) == "w")
			if (length(j_T_r) == 0L) j_T_r = 2L
			j_T = as.integer(j_T_r - 1L)
			if (isTRUE(edi_treatment_separated(X_fit, private$y, j_T_r, "poisson"))) { # v1.0.7-TODO-287
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_glmm_extreme_treatment_coefficient")
				return(invisible(NULL))
			}

			n_params = ncol(X_fit) + 1L
			fit = tryCatch(
				fast_poisson_glmm_cpp(
					X        = X_fit,
					y        = as.numeric(private$y),
					group_id = as.integer(group_id),
					j_T      = j_T,
					warm_start_params = private$get_fit_warm_start_for_length("params", n_params),
					warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
					smart_cold_start = private$smart_cold_start_default,
					estimate_only    = estimate_only,
					optimization_alg = private$optimization_alg
				),
				error = function(e) NULL
			)

			# v1.1.0-TODO-304 (owner ruling 2026-12-06, DECISION-v1.1.0-TODO-304): no glmmTMB fallback when the C++ fit
			# fails; glmmTMB is not stable enough to rescue it (slow, often unconverged, ~1 s per randomization draw).
			if (is.null(fit) || !isTRUE(fit$converged)) {
				private$cache_nonestimable_estimate("kk_glmm_fit_failed")
				return(invisible(NULL))
			}
			beta_hat_T = as.numeric(fit$b[j_T_r])
			if (!is.finite(beta_hat_T) || abs(beta_hat_T) > private$max_abs_reasonable_coef) {
				private$cache_nonestimable_estimate("kk_glmm_fit_failed")
				return(invisible(NULL))
			}
			private$cached_mod = fit
			private$cached_vc_params = as.numeric(fit$log_sigma)
			private$set_fit_warm_start(as.numeric(c(fit$b, fit$log_sigma)), "params", fisher = fit$fisher_information)
			private$cached_values$likelihood_test_context = list(
				X = X_fit,
				y = as.numeric(private$y),
				group_id = as.integer(group_id),
				j_treat = as.integer(j_T_r),
				start = as.numeric(c(fit$b, fit$log_sigma))
			)
			private$cached_values$beta_hat_T = beta_hat_T
			private$cached_values$df   = Inf
			if (estimate_only) return(invisible(NULL))
			ssq = fit$ssq_b_T
			private$cached_values$s_beta_hat_T = if (!is.null(ssq) && is.finite(ssq) && ssq > 0) sqrt(ssq) else NA_real_
		},
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			if (is.null(private$cached_vc_params)) {
				return(self$compute_estimate(estimate_only = estimate_only))
			}
			group_id = kk_glmm_group_ids(private$m, private$n)
			if (ncol(as.matrix(private$get_X())) > 0) {
				X_fit = private$create_design_matrix()
			} else {
				X_fit = cbind(`(Intercept)` = 1, w = private$w)
			}
			if ("treatment" %in% colnames(X_fit))
				colnames(X_fit)[colnames(X_fit) == "treatment"] = "w"
			X_fit = as.matrix(X_fit)
			j_T_r = which(colnames(X_fit) == "w")
			if (length(j_T_r) == 0L) j_T_r = 2L
			j_T = as.integer(j_T_r - 1L)
			p_ncol = ncol(X_fit)
			fit = tryCatch(
				fast_poisson_glmm_cpp(
					X        = X_fit,
					y        = as.numeric(private$y),
					group_id = as.integer(group_id),
					j_T      = j_T,
					warm_start_params = private$get_fit_warm_start_for_length("params", p_ncol + 1L),
					smart_cold_start  = private$smart_cold_start_default,
					estimate_only     = TRUE,
					optimization_alg  = private$optimization_alg,
					fixed_idx         = as.integer(p_ncol + 1L),
					fixed_values      = private$cached_vc_params[1L]
				),
				error = function(e) NULL
			)
			if (!is.null(fit) && isTRUE(fit$converged)) {
				beta_hat_T = as.numeric(fit$b[j_T_r])
				if (is.finite(beta_hat_T) && abs(beta_hat_T) <= private$max_abs_reasonable_coef)
					return(beta_hat_T)
			}
			self$compute_estimate(estimate_only = estimate_only)
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X_fit = ctx$X
			y = as.numeric(ctx$y)
			group_id = as.integer(ctx$group_id)
			j_treat = as.integer(ctx$j_treat)
			list(
				X = X_fit,
				y = y,
				group_id = group_id,
				j = j_treat,
				full_fit = private$cached_mod,
				fit_null = function(delta, start = NULL){
					fast_poisson_glmm_cpp(
						X = X_fit,
						y = y,
						group_id = group_id,
						warm_start_params = start %||% private$get_fit_warm_start_for_length("params", length(ctx$start)) %||% ctx$start,
						warm_start_fisher_info = private$get_fit_warm_start_fisher(length(ctx$start)),
						smart_cold_start = private$smart_cold_start_default,
						j_T = j_treat - 1L,
						estimate_only = FALSE,
						n_gh = 40L,  # the kernel's default: adaptive Gauss-Hermite (DECISION-v1.1.0-TODO-324a)
						maxit = 300L,
						eps_g = 1e-6,
						fixed_idx = j_treat,
						fixed_values = delta,
						optimization_alg = private$optimization_alg
					)
				},
				extract_start = function(fit){
					as.numeric(c(fit$b, fit$log_sigma))
				},
				score = function(fit){
					params = as.numeric(c(fit$b, fit$log_sigma))
					as.numeric(get_poisson_glmm_score_cpp(X_fit, y, group_id, params))
				},
				# v1.1.0-TODO-25: per-cluster scores for the robust score / LR (edi_robust_cluster_pieces())
				robust_cluster_parts = function(fit) private$wald_cluster_parts(params = as.numeric(c(fit$b, fit$log_sigma))),
				observed_information = function(fit){
					# TODO-121: get_poisson_glmm_hessian_cpp() returns the Hessian of the
					# LOG-likelihood (negative definite); information is its negation. The
					# un-negated matrix made the score test garbage (p .246 vs LR .028).
					params = as.numeric(c(fit$b, fit$log_sigma))
					-as.matrix(get_poisson_glmm_hessian_cpp(X_fit, y, group_id, params))
				},
				fisher_information = function(fit){
					params = as.numeric(c(fit$b, fit$log_sigma))
					-as.matrix(get_poisson_glmm_hessian_cpp(X_fit, y, group_id, params))
				},
				information = function(fit){
					params = as.numeric(c(fit$b, fit$log_sigma))
					-as.matrix(get_poisson_glmm_hessian_cpp(X_fit, y, group_id, params))
				},
				neg_loglik = function(fit){
					as.numeric(fit$neg_loglik %||% fit$neg_ll)
				}
			)
		},
		supports_lik_ratio_param_bootstrap = function() TRUE,
		simulate_under_lik_null = function(spec, delta, null_fit){
			b_null = as.numeric(null_fit$b)
			sigma_u = exp(as.numeric(null_fit$log_sigma))
			X = spec$X
			group_id = spec$group_id
			n = nrow(X)
			K = max(group_id)
			u = rnorm(K, 0, sigma_u)
			eta = as.numeric(X %*% b_null) + u[group_id]
			y_sim = as.integer(rpois(n, exp(pmin(eta, 20))))
			j = spec$j
			full_res = tryCatch(
				fast_poisson_glmm_cpp(
					X = X, y = as.numeric(y_sim), group_id = group_id,
					j_T = j - 1L,
					smart_cold_start = private$smart_cold_start_default,
					optimization_alg = private$optimization_alg
				),
				error = function(e) NULL
			)
			if (is.null(full_res) || !isTRUE(full_res$converged) || !is.finite(full_res$b[j])) return(NULL)
			list(
				full_fit = full_res,
				fit_null = function(d, start = NULL){
					tryCatch(
						fast_poisson_glmm_cpp(
							X = X, y = as.numeric(y_sim), group_id = group_id,
							j_T = j - 1L,
							warm_start_params = start %||% as.numeric(c(full_res$b, full_res$log_sigma)),
							estimate_only = FALSE,
							fixed_idx = j, fixed_values = d,
							smart_cold_start = private$smart_cold_start_default,
							optimization_alg = private$optimization_alg
						),
						error = function(e) NULL
					)
				},
				neg_loglik = function(fit){ as.numeric(fit$neg_loglik %||% fit$neg_ll) }
			)
		},
		# Pinned from InferenceRand -- same flattened-super$ rationale as
		# every other count KK migration this stretch.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# @description Wald confidence interval for the treatment log-rate coefficient:
		#   \eqn{\hat\beta_T \pm t_{1-\alpha/2,\,df}\cdot \hat{se}(\hat\beta_T)}, using the
		#   Wald standard error described in the class details (the larger of the
		#   model-based and delete-one jackknife standard errors). See
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared contract.
		# @param alpha The confidence level in the computed confidence interval is 1 -
		#   \code{alpha}. The default is 0.05.
		# @return A length-2 numeric vector \code{c(lower, upper)} on the log-rate scale.
		compute_wald_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_confidence_interval")
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Two-sided Wald p-value for \eqn{H_0: \beta_T = \code{delta}} vs.
		#   \eqn{H_1: \beta_T \neq \code{delta}}, using the Wald standard error described in
		#   the class details (the larger of the model-based and delete-one jackknife
		#   standard errors).
		# @param delta The null value of \eqn{\beta_T} to test against; 0 (the default) tests for
		#   any treatment effect at all.
		# @return Numeric scalar p-value in \eqn{[0, 1]}.
		compute_wald_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_two_sided_pval")
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		},
		# @description Likelihood-ratio confidence interval for the treatment log-rate
		#   coefficient, inverting the GLMM's profile likelihood-ratio test against
		#   \eqn{\chi^2_1}.
		# @param alpha The confidence level in the computed confidence interval is 1 -
		#   \code{alpha}. The default is 0.05.
		# @return A length-2 numeric vector \code{c(lower, upper)} on the log-rate scale.
		compute_lik_ratio_confidence_interval_private = function(alpha = 0.05){
			private$compute_lik_ratio_confidence_interval_generic(alpha = alpha)
		},
		# @description Two-sided likelihood-ratio p-value for \eqn{H_0: \beta_T = \code{delta}},
		#   from the GLMM's profile likelihood-ratio test referred to \eqn{\chi^2_1}.
		# @param delta The null value of \eqn{\beta_T} to test against; 0 (the default) tests for
		#   any treatment effect at all.
		# @return Numeric scalar p-value in \eqn{[0, 1]}.
		compute_lik_ratio_two_sided_pval_private = function(delta = 0){
			private$compute_lik_ratio_two_sided_pval_generic(delta = delta)
		},
		# @description Asymptotic confidence interval, dispatching on
		#   \code{edi_call_testing_type(private)} to \code{compute_wald_confidence_interval()},
		#   \code{compute_lik_ratio_confidence_interval()}, the score or gradient test
		#   inversion, or the approximate (Monte-Carlo) Bartlett-corrected likelihood-ratio
		#   interval (\code{"lik_ratio_bartlett_approx"}); any other testing type is an error. See \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared
		#   testing-type dispatch contract.
		# @param alpha The confidence level in the computed confidence interval is 1 -
		#   \code{alpha}. The default is 0.05.
		# @return A length-2 numeric vector \code{c(lower, upper)} on the log-rate scale.
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			# TODO-121 / TODO-171: score, gradient and lik_ratio are the model's own
			# tests, as in the sibling KK GLMM classes (no max with the Wald result).
			switch(
				edi_call_testing_type(private),
				wald = private$compute_wald_confidence_interval_private(alpha = alpha),
				lik_ratio = private$compute_lik_ratio_confidence_interval_private(alpha = alpha),
				score = private$compute_score_confidence_interval_impl(alpha),
				gradient = private$compute_gradient_confidence_interval_impl(alpha),
				# v1.0.6-TODO-208: listed by get_supported_testing_types() but used to
				# fall through to the stop() below.
				lik_ratio_bartlett_approx = private$compute_lik_ratio_bartlett_approx_confidence_interval_impl(alpha),
				stop("Unsupported testing_type for ", class(self)[1L], ": ", edi_call_testing_type(private))
			)
		},
		# @description Asymptotic two-sided p-value, dispatching on
		#   \code{edi_call_testing_type(private)} to \code{compute_wald_two_sided_pval()},
		#   \code{compute_lik_ratio_two_sided_pval()}, the score or gradient test, or the
		#   approximate (Monte-Carlo) Bartlett-corrected likelihood-ratio test
		#   (\code{"lik_ratio_bartlett_approx"}); any other testing type is an error. See \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared
		#   testing-type dispatch contract.
		# @param delta The null value of \eqn{\beta_T} to test against; 0 (the default) tests for
		#   any treatment effect at all.
		# @return Numeric scalar p-value in \eqn{[0, 1]}.
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			switch(
				edi_call_testing_type(private),
				wald = private$compute_wald_two_sided_pval_private(delta = delta),
				lik_ratio = private$compute_lik_ratio_two_sided_pval_private(delta = delta),
				score = private$compute_score_two_sided_pval_impl(delta),
				gradient = private$compute_gradient_two_sided_pval_impl(delta),
				lik_ratio_bartlett_approx = private$compute_lik_ratio_bartlett_approx_two_sided_pval_impl(delta),
				stop("Unsupported testing_type for ", class(self)[1L], ": ", edi_call_testing_type(private))
			)
		}
	),
	overrides = list(
		public = c(
			"compute_estimate",
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"check_testing_type_private",
			"compute_asymp_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
			"compute_rand_two_sided_pval_private",
			"get_supported_testing_types_private",
			"compute_wald_two_sided_pval_private",
			"compute_wald_confidence_interval_private",
			"compute_lik_ratio_two_sided_pval_private",
			"compute_lik_ratio_confidence_interval_private",
			"compute_weighted_glmm_bootstrap_estimate",
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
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

# v1.0.7-TODO-137: write the Wald treatment SE (private$cached_values$s_beta_hat_T, after
# the jackknife inflation) into the cached summary table's "w" row, recomputing its z
# value and p-value, so get_summary() shows the SE the Wald CI and p-value use.
kk_glmm_sync_summary_treatment_se = function(private) {
	st = private$cached_values$summary_table
	if (!is.matrix(st) || !("w" %in% rownames(st)) || ncol(st) < 4L) return(invisible(NULL))
	se = suppressWarnings(as.numeric(private$cached_values$s_beta_hat_T %||% NA_real_)[1L])
	if (!is.finite(se) || se <= 0) return(invisible(NULL))
	est = st["w", 1L]
	st["w", 2L] = se
	st["w", 3L] = est / se
	st["w", 4L] = 2 * stats::pnorm(-abs(est / se))
	private$cached_values$summary_table = st
	invisible(NULL)
}
