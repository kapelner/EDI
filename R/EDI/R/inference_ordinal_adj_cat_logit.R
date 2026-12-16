# Interim class (documentation demoted to plain comments): only consumed via
# inference_component_source_parts() below; the composed class is documented on the
# final define_inference_class() assignment.
# @inheritSection InferenceContinOLS Blocking designs
InferenceOrdinalAdjCatLogitRegr = R6::R6Class("InferenceOrdinalAdjCatLogitRegr",
	lock_objects = FALSE,
	inherit = InferenceAsympLikStdModCache,
	public = list(
		# @description Initialize an adjacent-category-logit inference object for a
		#   completed design with an ordinal, uncensored response.
		# @param des_obj A completed \code{Design} object with an ordinal response.
		# @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#   the formula from the design object is used and its pre-computed design matrix is
		#   reused. If a formula is provided, a new design matrix is constructed from the
		#   design's imputed covariates.
		# @param verbose Whether to print progress messages.
		# @param harden Whether to apply robustness measures.
		# @param smart_cold_start_default Whether to use smart cold starts.
		initialize = function(des_obj, verbose = FALSE, harden = TRUE, model_formula = NULL, smart_cold_start_default = NULL){
			if (should_run_asserts()) {
				assertFormula(model_formula, null.ok = TRUE)
			}
			super$initialize(des_obj, verbose = verbose, harden = harden, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		# @description Recomputes the adjacent-category logit treatment estimate
		#   under subject/block bootstrap weights, used by the Bayesian bootstrap
		#   and related weighted-resampling machinery; see
		#   \code{\link[EDI:InferenceBayesianBootstrap]{InferenceBayesianBootstrap}}.
		#   Refits this class's own adjacent-category logit model by weighted
		#   maximum likelihood (\code{fast_adjacent_category_logit_cpp(weights = )})
		#   on the design columns the full fit kept, started from the full fit's
		#   parameters. A failed or unconverged weighted fit is non-estimable
		#   (\code{NA}); no other model is substituted. Always leaves the standard
		#   error and degrees of freedom unavailable (\code{NA}).
		# @param subject_or_block_weights Numeric vector. Row weights for bootstrap.
		# @param estimate_only Present for interface parity; this method never
		#   computes variance components regardless of its value.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			adj_cat_weighted_bootstrap_estimate(self, private, subject_or_block_weights)
		}
	),
	private = list(
		supports_likelihood_tests = function(){ TRUE },
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-6): the score randomization hook read by
		# the shared compute_score_rand_pval(). Null fit: the adjacent-category logit on the w-free covariates (the
		# kernel's fit polished in C++); r_i = y_i - E[Y_i] on the category codes
		# (ordinal_null_unit_scores_cpp("adjacent_category")).
		rand_score_residuals = function() ordinal_rand_score_cached(private, "adjacent_category",
			function() ordinal_rand_score_adjcat_contratio(private, "adjacent_category")),
		# v1.1.0-TODO-320 (DECISION-v1.1.0-TODO-320 (a)): the weighted hook refits this
		# class's own adjacent-category model with the native weighted kernel, so the
		# Bayesian bootstrap is offered again (it was disabled while the hook fitted a
		# cumulative-logit surrogate; confirmation pending, DECISION-v1.1.0-TODO-320c).
		supports_bayesian_bootstrap = function() TRUE,
		best_Xmm_colnames = NULL,
		# The full fit's parameters and kept design columns, for the weighted
		# (bootstrap) refit's start and design. Not in cached_values: the weighted-refit
		# isolation wrapper rolls cached_values back after each draw.
		weighted_refit_anchor = NULL,
		# Declared explicitly (2026-08-21 fix) so the harvested
		# OrdinalAdjacentCategoryLikelihood component's owns_state can
		# re-declare it too, surviving the eager-component NULL-dropping bug
		# (Wald's own `cached_mod = NULL` never survives composition; see the
		# component spec's comment in contracts_mixins.R). Previously created
		# dynamically on first assignment in generate_mod() -- harmless for
		# unlocked package instances but breaks any locked test/user subclass.
		cached_mod = NULL,
		# 2026-08-27 fix: neither generate_mod()'s fit_ok() nor
		# compute_treatment_estimate_during_randomization_inference() checked
		# anything beyond finiteness on a fitted coefficient -- a
		# quasi-separated fit (the MLE genuinely diverging, not a numerical
		# bug) returns a finite but nonsensical coefficient (e.g. ~2925 on the
		# logit scale) that both then accepted as a valid "ok" estimate.
		# Confirmed reachable via tune_EDI_for_this_machine()'s synthetic
		# n = 1000 ordinal benchmark data; only jackknife's own separate
		# extreme-summary heuristic caught it downstream, not the estimate
		# itself. Same pattern (threshold value varies by class) as every other class's
		# max_abs_reasonable_coef-gated extreme-coefficient check (see e.g.
		# InferenceIncidKKCondLogitOneLik's assess_combined_fit()).
		max_abs_reasonable_coef = 1e4,
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			if (is.null(private$best_Xmm_colnames)){
				private$shared(estimate_only = TRUE)
			}
			if (is.null(private$best_Xmm_colnames)){
				return(self$compute_estimate(estimate_only = estimate_only))
			}
			X_cols = private$best_Xmm_colnames
			X_data = private$get_X()
			if (length(X_cols) == 0L){
				X = as.matrix(private$w)
				colnames(X) = "treatment"
			} else {
				X_cov = X_data[, intersect(X_cols, colnames(X_data)), drop = FALSE]
				X = cbind(treatment = private$w, X_cov)
			}

			n_params = ncol(X) + length(sort(unique(private$y))) - 1L
			res = ordinal_fit_scaled(fast_adjacent_category_logit_cpp, linpred_sign = -1, X = X, y = as.numeric(private$y),
				warm_start_params = private$get_fit_warm_start_for_length("params", n_params),
				warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params)
			)
			# treatment is X's first column (cbind(treatment = ..., X_cov)
			# above); res$b[1] is the treatment slope, matching generate_mod()'s
			# own extraction. res$b[length(res$b)] (the last covariate's slope
			# whenever design_formula includes covariates) fed the
			# randomization test a covariate's coefficient instead of
			# treatment's -- confirmed via near-total null rejection on
			# design_formula=~. paths.
			if (is.null(res) || length(res$b) < 1L || !is.finite(res$b[1]) ||
					abs(res$b[1]) > private$max_abs_reasonable_coef){
				return(NA_real_)
			}
			private$set_fit_warm_start(res$params, "params")
			as.numeric(res$b[1])
		},
		supports_reusable_bootstrap_worker = function(){
			TRUE
		},
		get_bootstrap_worker_spec = function(){
			private$shared(estimate_only = FALSE)
			list(
				X_full = private$build_design_matrix(),
				best_X_cols = private$best_Xmm_colnames,
				fit_fun = function(X_fit, keep){
					n_params = ncol(X_fit) + length(sort(unique(private$y))) - 1L
					res = ordinal_fit_scaled(fast_adjacent_category_logit_cpp, linpred_sign = -1, X_fit, private$y,
						warm_start_params = private$get_fit_warm_start_for_length("params", n_params),
						warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params)
					)
					list(b = res$b, ssq_b_j = NA_real_, params = res$params)
				}
			)
		},
		generate_mod = function(estimate_only = FALSE){
			X_full = private$build_design_matrix()
			attempt = private$fit_with_hardened_qr_column_dropping(implicit_intercept = TRUE, 
				X_full = X_full,
				required_cols = 1L,
				fit_fun = function(X_fit){
					n_params = ncol(X_fit) + length(sort(unique(private$y))) - 1L
					warm_start_params = private$get_fit_warm_start_for_length("params", n_params)
					warm_fisher = private$get_fit_warm_start_fisher(n_params)
					if (estimate_only) {
						res = ordinal_fit_scaled(fast_adjacent_category_logit_cpp, linpred_sign = -1, X_fit, private$y,
							warm_start_params = warm_start_params,
							warm_start_fisher_info = warm_fisher
						)
						list(b = res$b, ssq_b_j = NA_real_, params = res$params)
					} else {
						res = ordinal_fit_scaled(fast_adjacent_category_logit_with_var_cpp, linpred_sign = -1, X_fit, private$y,
							warm_start_params = warm_start_params,
							warm_start_fisher_info = warm_fisher
						)
						list(b = res$b, ssq_b_j = res$ssq_b_1, params = res$params, neg_loglik = res$neg_loglik, fisher_information = res$fisher_information)
					}
				},
				fit_ok = function(mod, X_fit, keep){
					if (is.null(mod) || length(mod$b) < 1L || !is.finite(mod$b[1]) ||
							abs(mod$b[1]) > private$max_abs_reasonable_coef) return(FALSE)
					if (estimate_only) return(TRUE)
					is.finite(mod$ssq_b_j) && mod$ssq_b_j > 0
				}
			)
			# A rejected variance can leave a usable point estimate. A rejected
			# treatment coefficient cannot seed the model or its likelihood tests.
			if (isFALSE(attempt$fit_accepted) && !is.null(attempt$fit)) {
				beta = as.numeric(attempt$fit$b)[1L]
				if (!is.finite(beta) || abs(beta) > private$max_abs_reasonable_coef) {
					private$cached_values$generate_mod_nonestimable_reason = "ordinal_adj_cat_logit_coefficient_unusable"
					attempt["fit"] = list(NULL)
				}
			}
			if (!is.null(attempt$fit)){
				private$set_fit_warm_start(attempt$fit$params, "params", fisher = attempt$fit$fisher_information)
				private$best_Xmm_colnames = setdiff(colnames(attempt$X), "treatment")
				private$weighted_refit_anchor = list(params = as.numeric(attempt$fit$params), X_colnames = colnames(attempt$X))
				if (!estimate_only) {
					n_alpha = length(attempt$fit$params) - ncol(attempt$X)
					private$cached_values$likelihood_test_context = list(
						X = attempt$X,
						j_treat = as.integer(n_alpha + 1L),
						full_params = attempt$fit$params,
						full_neg_loglik = attempt$fit$neg_loglik
					)
				} else {
					private$cached_values$likelihood_test_context = NULL
				}
				list(b = c(0, attempt$fit$b[1]), ssq_b_2 = attempt$fit$ssq_b_j)
			} else {
				private$weighted_refit_anchor = NULL
				private$cached_values$likelihood_test_context = NULL
				NULL
			}
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx)) return(NULL)
			X_fit = ctx$X
			y = as.numeric(private$y)
			j_treat = as.integer(ctx$j_treat)
			full_fit = list(params = ctx$full_params, neg_loglik = ctx$full_neg_loglik)
			list(
				X = X_fit, y = y, j = j_treat,
				K = length(sort(unique(y))),
				full_fit = full_fit,
				fit_null = function(delta, start = NULL){
					n_params = length(ctx$full_params)
					res = tryCatch(
						ordinal_fit_scaled(fast_adjacent_category_logit_cpp, linpred_sign = -1, X_fit, y,
							fixed_idx = j_treat, fixed_values = delta,
							warm_start_params = start %||% private$get_fit_warm_start_for_length("params", n_params),
							warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
							smart_cold_start = private$smart_cold_start_default
						),
						error = function(e) NULL
					)
					if (is.null(res) || length(res) == 0L) return(NULL)
					list(params = as.numeric(res$params), neg_loglik = as.numeric(res$neg_loglik))
				},
				extract_start = function(fit){ as.numeric(fit$params) },
				score = function(fit){
					get_adjacent_category_logit_score_cpp(X_fit, y, as.numeric(fit$params))
				},
				observed_information = function(fit){
					-get_adjacent_category_logit_hessian_cpp(X_fit, y, as.numeric(fit$params))
				},
				# Per-unit log-likelihood scores, observed information and bread in the kernel's parameterization at
				# fit$params (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-18).
				sandwich_parts = function(fit){
					get_adjacent_category_logit_sandwich_parts_cpp(X_fit, y, as.numeric(fit$params))
				},
				fisher_information = function(fit){
					fit$fisher_information %||% (-get_adjacent_category_logit_hessian_cpp(X_fit, y, as.numeric(fit$params)))
				},
				information = function(fit){
					fit$information %||% fit$fisher_information %||% (-get_adjacent_category_logit_hessian_cpp(X_fit, y, as.numeric(fit$params)))
				},
				neg_loglik = function(fit){ as.numeric(fit$neg_loglik) }
			)
		},
		supports_lik_ratio_param_bootstrap = function() TRUE,
		simulate_under_lik_null = function(spec, delta, null_fit){
			params_null = as.numeric(null_fit$params)
			n_params    = length(params_null)
			K           = as.integer(spec$K)
			n_alpha     = K - 1L
			X_fit       = spec$X
			j           = spec$j
			n           = nrow(X_fit)

			alphas = params_null[seq_len(n_alpha)]
			betas  = params_null[(n_alpha + 1L):n_params]
			cum_alpha_right = rev(cumsum(rev(alphas)))

			eta = as.numeric(X_fit %*% betas)
			y_sim = integer(n)
			for (i in seq_len(n)){
				e     = eta[i]
				log_u = c(cum_alpha_right - (K - seq_len(n_alpha)) * e, 0)
				log_u = log_u - max(log_u)
				p     = exp(log_u)
				p     = pmax(p, 0)
				s     = sum(p)
				y_sim[i] = if (is.finite(s) && s > 0) sample.int(K, 1L, prob = p / s) else 1L
			}
			if (length(unique(y_sim)) < K) return(NULL)

			ws   = private$get_fit_warm_start_for_length("params", n_params) %||% params_null
			full = tryCatch(
				ordinal_fit_scaled(fast_adjacent_category_logit_cpp, linpred_sign = -1, X = X_fit, y = y_sim,
					warm_start_params = ws,
					warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params)
				),
				error = function(e) NULL
			)
			if (is.null(full) || !isTRUE(full$converged)) return(NULL)
			list(
				full_fit = full,
				fit_null = function(d, start = NULL){
					ws2 = start %||% private$get_fit_warm_start_for_length("params", n_params) %||% params_null
					f2  = tryCatch(
						ordinal_fit_scaled(fast_adjacent_category_logit_cpp, linpred_sign = -1, X = X_fit, y = y_sim,
							warm_start_params = ws2,
							warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
							fixed_idx = j, fixed_values = d
						),
						error = function(e) NULL
					)
					if (is.null(f2) || !isTRUE(f2$converged)) return(NULL)
					f2
				},
				neg_loglik = function(fit) as.numeric(fit$neg_loglik %||% fit$neg_ll)
			)
		},
				build_design_matrix = function(){
			X_cov = private$get_X()
			if (is.null(X_cov) || ncol(X_cov) == 0) {
				X = matrix(private$w, ncol = 1L)
				colnames(X) = "treatment"
			} else {
				X = cbind(treatment = private$w, X_cov)
			}
			X
		}
	)
	)

	OrdinalAdjacentCategoryLikelihoodSource = inference_component_source_parts(InferenceOrdinalAdjCatLogitRegr)

# v1.1.0-TODO-320 (DECISION-v1.1.0-TODO-320 (a)): the weighted (Bayesian- / nonparametric-bootstrap)
# replicate refits the class's own adjacent-category logit model by weighted maximum likelihood with the
# native kernel (fast_adjacent_category_logit_cpp(weights = )), on the design columns the full fit kept,
# started from the full fit's parameters (a cold start when a category has no positive-weight row, since
# the parameter count then changes). The estimand is the full fit's: the treatment coefficient, column 1.
# Before, this hook fitted a proportional-odds MASS::polr surrogate (weighted_ordinal_bootstrap_surrogate_fit()),
# a different model. No fallback (DECISION-v1.1.0-TODO-321): a failed or unconverged weighted fit is
# non-estimable, reason "adj_cat_weighted_fit_failed".
#' @keywords internal
#' @noRd
adj_cat_weighted_bootstrap_estimate = function(self, private, subject_or_block_weights){
	row_weights = as.numeric(private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights))
	fail = function(){
		private$cache_nonestimable_estimate("adj_cat_weighted_fit_failed")
		private$cached_values$df = NA_real_
		NA_real_
	}
	if (is.null(private$weighted_refit_anchor)) self$compute_estimate(estimate_only = TRUE)
	anchor = private$weighted_refit_anchor
	if (is.null(anchor)) return(fail())
	X_full = private$build_design_matrix()
	if (!all(anchor$X_colnames %in% colnames(X_full))) return(fail())
	X_fit = X_full[, anchor$X_colnames, drop = FALSE]
	y = as.numeric(private$y)
	positive = is.finite(row_weights) & row_weights > 0
	if (!any(positive) || length(unique(y[positive])) < 2L) return(fail())
	same_levels = length(unique(y[positive])) == length(unique(y))
	res = tryCatch(
		ordinal_fit_scaled(fast_adjacent_category_logit_cpp, linpred_sign = -1, X_fit, y,
			warm_start_params = if (same_levels) anchor$params else NULL,
			weights = row_weights
		),
		error = function(e) NULL
	)
	classification = edi_classify_fit(res, j_treat = 1L,
		policy = edi_fit_usability_policy(
			max_abs_treatment_coef = private$max_abs_reasonable_coef,
			information_required = FALSE,
			check_information_dimension = FALSE
		),
		require_variance = FALSE, require_information_pd = FALSE,
		optimizer = "adjacent_category_logit_weighted")
	if (!isTRUE(classification$usable)) return(fail())
	private$cached_values$beta_hat_T = as.numeric(res$b[1L])
	private$cached_values$s_beta_hat_T = NA_real_
	private$cached_values$df = NA_real_
	private$cached_values$summary_table = NULL
	private$clear_nonestimable_state()
	private$cached_values$beta_hat_T
}

#' Adjacent Category Logit Regression Inference for Ordinal Responses
#'
#' Fits an adjacent-category logit regression for ordinal responses (via
#' \code{\link{fast_adjacent_category_logit_cpp}} — see that page for the full
#' model, an alternative ordinal parameterization to the cumulative-logit
#' proportional-odds model) using the treatment indicator and, optionally, all
#' recorded covariates as predictors. This is a full-likelihood class
#' (\code{likelihood_tier = "full"}) supporting score, gradient, and
#' likelihood-ratio tests, plus parametric likelihood-ratio bootstrap
#' calibration, in addition to Wald and resampling-based inference.
#' Bayesian-bootstrap draws refit this adjacent-category logit model by weighted
#' maximum likelihood (see \code{compute_estimate_with_bootstrap_weights()}).
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'ordinal')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(sample(1:4, 10, replace = TRUE))
#' inf = InferenceOrdinalAdjCatLogitRegr$new(seq_des)
#' inf$compute_estimate()
#' }
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged); p-values at \code{delta = 0} only, so
#' \code{delta != 0} and transformed responses are refused.
#' Here the null fit is the adjacent-category logit model on the covariates
#' (polished to a stationary point), and \eqn{r_i = y_i - \hat E[Y_i]} on the
#' category codes.
#' @eval rd_small_sample_section("InferenceOrdinalAdjCatLogitRegr")
#' @export
	InferenceOrdinalAdjCatLogitRegr = define_inference_class(
		classname = "InferenceOrdinalAdjCatLogitRegr",
		inherit = Inference,
		components = c(
			"RandomizationCI",
			"RandomizationBootstrapCI",
			"BayesianBootstrap",
			"Jackknife",
			"ParametricLikelihoodBootstrap",
			"OrdinalAdjacentCategoryLikelihood"
		),
		public = list(
		),
		private = list(
			# v1.1.0-TODO-294 plan TODO-5: edi_wald(se = "HC0" / "HC1" / CR0a / CR0b / CR1): the per-unit scores and inverse
			# observed information of the full fit (get_likelihood_test_spec()$sandwich_parts, plan TODO-18).
			wald_likelihood_parts = function() edi_wald_likelihood_parts_from_spec(private),
			compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private
		),
		metadata = list(
			response_types = "ordinal",
			likelihood_tier = "full"
		),
		overrides = list(
			public = c(
				"compute_estimate",
				"compute_estimate_with_bootstrap_weights"
			),
			private = c(
				"compute_rand_two_sided_pval_private",
				"compute_asymp_confidence_interval_private",
				"compute_asymp_two_sided_pval_private",
				"get_supported_testing_types_private",
				"check_testing_type_private",
				"supports_bayesian_bootstrap",
				"resolve_jackknife_unit",
				"jackknife_block_size_gt_one_unsupported",
				"mark_jackknife_nonestimable_if_block_unsupported",
				"supports_reusable_bootstrap_worker",
				"get_bootstrap_worker_spec",
				"create_bootstrap_worker_state",
				"load_bootstrap_sample_into_worker",
				"compute_bootstrap_worker_estimate",
				"get_supported_testing_types_impl",
				"supports_bartlett_likelihood_ratio_approx",
				"get_bartlett_factor_approx",
				"compute_treatment_estimate_during_randomization_inference",
				"get_standard_error",
				"get_degrees_of_freedom",
				"make_warm_fit_null_wrapper",
				"compute_likelihood_test_two_sided_pval",
				"compute_score_two_sided_pval_impl",
				"compute_gradient_two_sided_pval_impl",
				"compute_lik_ratio_two_sided_pval_impl",
				"get_likelihood_test_spec",
				"supports_likelihood_tests",
				"get_complexity_tier",
				"supports_lik_ratio_param_bootstrap",
				"simulate_under_lik_null",
				"generate_mod"
			)
		)
	)


#' @R6method InferenceOrdinalAdjCatLogitRegr$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

#' @R6method InferenceOrdinalAdjCatLogitRegr$compute_estimate_with_bootstrap_weights
#' @description Recomputes the adjacent-category-logit treatment estimate under
#'   subject/block resampling weights, used by the nonparametric- and
#'   Bayesian-bootstrap machinery; see
#'   \code{\link[EDI:InferenceBayesianBootstrap]{InferenceBayesianBootstrap}}.
#'   Refits this class's own adjacent-category logit model by weighted maximum
#'   likelihood (\code{\link{fast_adjacent_category_logit_cpp}} with
#'   \code{weights}: each row's log-likelihood, score and information multiplied
#'   by its weight; rows with weight zero drop out) on the design columns the full
#'   fit kept, started from the full fit's parameters. The estimate is the same
#'   treatment coefficient as \code{compute_estimate()}. No standard error is
#'   computed (the standard error and degrees of freedom are always \code{NA}). A
#'   weighted fit that fails or does not converge gives \code{NA}, recorded as
#'   non-estimable; no other model is substituted.
#' @param subject_or_block_weights Numeric vector of resampling weights, one per
#'   subject or resampling block.
#' @param estimate_only Accepted for interface compatibility; no standard error is
#'   computed.
#' @return The weighted treatment coefficient, or \code{NA_real_} when the weighted
#'   fit fails or does not converge.
NULL

# DECISION-v1.1.0-TODO-272h: this class's constructor comes from a component or abstract
# parent documented on another page, so its arguments are documented here too.
#' @R6method InferenceOrdinalAdjCatLogitRegr$initialize
#' @description Initialize an adjacent-category-logit inference object for a completed design with an
#'   ordinal, uncensored response. Does not fit the model; the fit is deferred to the first
#'   call that needs it (for example \code{compute_estimate()}).
#' @param des_obj A completed \code{Design} object with an ordinal, uncensored response.
#' @param verbose Whether to print progress messages. Default \code{FALSE}.
#' @param harden Whether to apply robustness measures (default \code{TRUE}): QR-based rank reduction of
#'   the design matrix, correlation-threshold column dropping and fallback fits; see
#'   \code{\link[EDI:Inference]{Inference}}.
#' @param model_formula Optional formula for covariate adjustment. If \code{NULL} (default), the formula from
#'   the design object is used and its pre-computed design matrix is reused. If a formula
#'   is provided, a new design matrix is constructed from the design's imputed covariates.
#' @param smart_cold_start_default Whether to use smart cold start values by default for the model fit. \code{NULL}
#'   (default) consults the global cold-start dispatch policy.
#' @return A new \code{InferenceOrdinalAdjCatLogitRegr} object.
NULL
