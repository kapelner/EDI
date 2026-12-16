.cloglog_full_data_multistart = function(X, y, primary_fit, estimate_only, optimization_alg = NULL){
	params = as.numeric(primary_fit$params)
	levels = sort(unique(as.numeric(y)))
	n_alpha = length(levels) - 1L
	j_treat = n_alpha + 1L
	y_index = match(as.numeric(y), levels)
	fit_nll = function(fit){
		nll = as.numeric(fit[["neg_loglik"]])[1L]
		if (is.finite(nll)) return(nll)
		params = as.numeric(fit[["params"]])
		if (n_alpha < 1L || length(params) != n_alpha + ncol(X) || any(!is.finite(params))) return(Inf)
		alpha = params[seq_len(n_alpha)]
		if (is.unsorted(alpha, strictly = TRUE)) return(Inf)
		eta = drop(X %*% params[-seq_len(n_alpha)])
		bounds = c(-Inf, alpha, Inf)
		# Match the native objective's CDF and category probability floor.
		cloglog_cdf = function(z) {
			prob = 1 - exp(-exp(z))
			prob[which(z < -37)] = 0
			prob[which(z > 5)] = 1
			prob
		}
		upper = cloglog_cdf(bounds[y_index + 1L] + eta)
		lower = cloglog_cdf(bounds[y_index] + eta)
		-sum(log(pmax(upper - lower, 1e-12)))
	}
	primary_nll = fit_nll(primary_fit)
	if (!length(params) || j_treat > length(params) || !is.finite(primary_nll)) return(primary_fit)

	starts = list(
		treatment_zero = replace(params, j_treat, 0),
		treatment_reflected = replace(params, j_treat, -params[j_treat]),
		treatment_minus_one = replace(params, j_treat, params[j_treat] - 1),
		treatment_plus_one = replace(params, j_treat, params[j_treat] + 1)
	)
	best = NULL
	best_nll = primary_nll
	for (start in starts) {
		candidate = tryCatch(
			ordinal_fit_scaled(fast_ordinal_cloglog_regression_cpp, linpred_sign = 1,
				X, y, warm_start_params = start,
				warm_start_fisher_info = NULL,
				smart_cold_start = FALSE, estimate_only = TRUE, optimization_alg = optimization_alg
			),
			error = function(e) NULL
		)
		nll = fit_nll(candidate)
		if (!is.null(candidate) && length(candidate$b) && is.finite(candidate$b[1L]) &&
			is.finite(nll) && nll < best_nll - 1e-6) {
			best = candidate
			best$neg_loglik = nll
			best_nll = nll
		}
	}
	if (is.null(best)) return(primary_fit)

	# The candidate fits stop at the estimate-only kernel's tolerance; the variance refit below
	# polishes the winner further. Run it in both modes so an estimate-only fit (bootstrap and
	# jackknife workers) returns the same beta_T as the full fit on the same data (it differed
	# by about 1e-4 on flat likelihoods). It runs only when a restart beat the primary fit.
	refit = tryCatch(
		ordinal_fit_scaled(fast_ordinal_cloglog_regression_with_var_cpp, linpred_sign = 1,
			X, y, warm_start_params = best$params,
			warm_start_fisher_info = NULL, smart_cold_start = FALSE, optimization_alg = optimization_alg
		),
		error = function(e) NULL
	)
	refit_nll = fit_nll(refit)
	refit_ok = !is.null(refit) && length(refit$b) && is.finite(refit$b[1L]) &&
		is.finite(refit$ssq_b_j) && refit$ssq_b_j > 0 &&
		is.finite(refit_nll) && refit_nll < primary_nll - 1e-6
	if (refit_ok) return(refit)
	if (estimate_only) best else primary_fit
}

# Interim class (documentation demoted to plain comments): only consumed via
# inference_component_source_parts() below; the composed class is documented on the
# final define_inference_class() assignment.
# @inheritSection InferenceContinOLS Blocking designs
InferenceOrdinalCloglogRegr = R6::R6Class("InferenceOrdinalCloglogRegr",
	lock_objects = FALSE,
	inherit = InferenceAsympLikStdModCache,
	public = list(
		# @description Initialize a cumulative cloglog inference object.
		# @param des_obj A completed \code{Design} object with an ordinal response.
		# @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#   the formula from the design object is used and its pre-computed design matrix is
		#   reused. If a formula is provided, a new design matrix is constructed from the
		#   design's imputed covariates.
		# @param verbose Whether to print progress messages.
		# @param smart_cold_start_default Whether to use smart cold start values by default.
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			if (should_run_asserts()) {
				assertFormula(model_formula, null.ok = TRUE)
			}
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		# @description Refits the cloglog cumulative-link model under subject/block
		#   resampling weights via \code{weighted_ordinal_bootstrap_surrogate_fit()}
		#   (a weighted-likelihood surrogate fit, not full IRLS re-optimization from
		#   cold start) and returns the re-estimated treatment coefficient
		#   \eqn{\hat\beta_T} on the cloglog-link scale. Used to build the
		#   nonparametric- and Bayesian-bootstrap distributions of \eqn{\hat\beta_T}.
		#   If the surrogate fit fails or yields a non-finite estimate, the
		#   replicate's estimate, standard error, and degrees of freedom are all set
		#   to \code{NA}.
		# @param subject_or_block_weights Numeric vector of resampling weights, one
		#   per subject or resampling block.
		# @param estimate_only Accepted for interface compatibility; standard errors
		#   are never computed for a single bootstrap replicate regardless of this flag.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			ordinal_surrogate_estimate_with_bootstrap_weights(private, subject_or_block_weights, method = "cloglog")
		}
	),
	private = list(
		best_X_colnames = NULL,
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-6): the score randomization hook read by
		# the shared compute_score_rand_pval(). Null fit: the cumulative-cloglog model on the w-free covariates (the
		# kernel's fit polished in C++); r_i = d log P(Y_i = y_i) / d eta_i in the reported direction
		# (ordinal_null_unit_scores_cpp("cumulative")).
		rand_score_residuals = function() ordinal_rand_score_cached(private, "cumulative|cloglog",
			function() ordinal_rand_score_cumulative(private, "cloglog")),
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
				X = matrix(private$w, ncol = 1L)
				colnames(X) = "treatment"
			} else {
				X_cov = X_data[, intersect(X_cols, colnames(X_data)), drop = FALSE]
				X = cbind(treatment = private$w, X_cov)
			}
			n_params = ncol(X) + length(sort(unique(private$y))) - 1L
			ws_fisher = private$get_fit_warm_start_fisher(n_params)
			res = ordinal_fit_scaled(fast_ordinal_cloglog_regression_cpp, linpred_sign = 1,
				X = X, y = as.numeric(private$y),
				warm_start_params = private$get_fit_warm_start_for_length("params", n_params),
				warm_start_fisher_info = ws_fisher,
				smart_cold_start = private$smart_cold_start_default,
				estimate_only = TRUE
			)
			# treatment is X's first column (cbind(treatment = ..., X_cov)
			# above); res$b[1] is the treatment slope. res$b[length(res$b)]
			# (the last covariate's slope whenever design_formula includes
			# covariates) fed the randomization test a covariate's coefficient
			# instead of treatment's. The sign flip matches generate_mod()'s
			# own `-attempt$fit$b[1]` extraction below (this class's link
			# orientation).
			if (is.null(res) || length(res$b) < 1L || !is.finite(res$b[1])){
				return(NA_real_)
			}
			private$set_fit_warm_start(res$params, "params", fisher = ws_fisher)
			as.numeric(-res$b[1])
		},
		supports_reusable_bootstrap_worker = function(){
			TRUE
		},
		supports_lik_ratio_param_bootstrap = function(){
			TRUE
		},
		# The parametric-bootstrap estimate / CI / p-value read the treatment
		# coefficient straight from the kernel's params, whose slopes have the
		# opposite orientation to compute_estimate() (-b_native). Without this
		# flip compute_param_bootstrap_estimate() and its CI came back negated
		# and compute_param_bootstrap_pval(delta) tested -delta (v1.0.7-TODO-216).
		# Every caller indexes the treatment column, so negating here is enough.
		extract_param_bootstrap_estimate_coef = function(fit, j, field = NULL){
			-edi_extract_param_bootstrap_coef(fit, j, field = field)
		},
		supports_likelihood_tests = function(){
			TRUE
		},
		simulate_under_lik_null = function(spec, delta, null_fit){
			params_null = as.numeric(null_fit$params)
			# The cloglog kernel stores slopes with the opposite orientation from
			# this class's public coefficients: compute_estimate() returns -b_native
			# and constrained fits pin b_native to -delta. The shared ordinal
			# simulator implements F(threshold - X beta), so convert the native
			# slope block to that public/generative orientation before simulating.
			n_alpha = length(sort(unique(as.numeric(spec$y)))) - 1L
			if (n_alpha < 1L || length(params_null) <= n_alpha) return(NULL)
			params_null[(n_alpha + 1L):length(params_null)] =
				-params_null[(n_alpha + 1L):length(params_null)]
			y_sim       = private$simulate_param_boot_ordinal_y(
				spec$X,
				params_null,
				spec$y,
				function(z) 1 - exp(-exp(z))
			)
			if (is.null(y_sim)) return(NULL)
			X_fit    = spec$X
			j        = spec$j
			full_res = tryCatch(
				ordinal_fit_scaled(fast_ordinal_cloglog_regression_cpp, linpred_sign = 1,
					X_fit, y_sim,
					smart_cold_start = private$smart_cold_start_default
				),
				error = function(e) NULL
			)
			if (is.null(full_res) || length(full_res$params) == 0L) return(NULL)
			full_fit_boot = list(params = as.numeric(full_res$params), neg_loglik = as.numeric(full_res$neg_loglik))
			if (!is.finite(full_fit_boot$neg_loglik)) return(NULL)
			list(
				worker_data = list(y = y_sim),
				full_fit = full_fit_boot,
				fit_null = function(d, start = NULL){
					fit_from = function(ws){
						res = tryCatch(
							ordinal_fit_scaled(fast_ordinal_cloglog_regression_cpp, linpred_sign = 1,
								X_fit, y_sim,
								warm_start_params = ws,
								fixed_idx = j, fixed_values = -d,
								smart_cold_start = TRUE
							),
							error = function(e) NULL
						)
						if (is.null(res) || length(res) == 0L) return(NULL)
						list(params = as.numeric(res$params), neg_loglik = as.numeric(res$neg_loglik))
					}
					# Multi-start: a single-start constrained refit here can stall
					# in a bad local optimum relative to the unconstrained
					# full_fit_boot, inflating the parametric-bootstrap LR
					# statistic and producing an anti-conservative p-value at the
					# true null -- same mechanism, same fix, as
					# InferenceOrdinalStereotypeLogitRegr's null-refit (found
					# 2026-09-23; see
					# ordinal_cumulative_link_null_refit_multistart.md).
					# Also start from the unconstrained fit with the treatment
					# coordinate set to -d (nudged +1e-3: the solver reports
					# converged = FALSE when started exactly at an optimum), and
					# keep whichever reaches the lower neg_loglik.
					full_start = as.numeric(full_fit_boot$params) + 1e-3
					full_start[j] = -d
					fits = Filter(Negate(is.null), list(fit_from(start %||% full_fit_boot$params), fit_from(full_start)))
					if (!length(fits)) return(NULL)
					fits[[which.min(vapply(fits, function(f) f$neg_loglik, numeric(1)))]]
				},
				neg_loglik = function(fit) as.numeric(fit$neg_loglik)
			)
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
				full_fit = full_fit,
				fit_null = function(delta, start = NULL){
					n_params = length(ctx$full_params)
					fit_from = function(ws){
						res = tryCatch(
							ordinal_fit_scaled(fast_ordinal_cloglog_regression_cpp, linpred_sign = 1,
								X_fit, y,
								fixed_idx = j_treat, fixed_values = -delta,
								warm_start_params = ws,
								warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
								smart_cold_start = private$smart_cold_start_default
							),
							error = function(e) NULL
						)
						if (is.null(res) || length(res) == 0) return(NULL)
						list(params = as.numeric(res$params), neg_loglik = as.numeric(res$neg_loglik), observed_information = res$observed_information)
					}
					# Multi-start: see simulate_under_lik_null()'s fit_null()
					# above for the mechanism (same stale-local-optimum risk on
					# this real-data null refit).
					full_start = as.numeric(ctx$full_params) + 1e-3
					full_start[j_treat] = -delta
					fits = Filter(Negate(is.null), list(
						fit_from(start %||% private$get_fit_warm_start_for_length("params", n_params)),
						fit_from(full_start)
					))
					if (!length(fits)) return(NULL)
					fits[[which.min(vapply(fits, function(f) f$neg_loglik, numeric(1)))]]
				},
				extract_start = function(fit){
					as.numeric(fit$params)
				},
				score = function(fit){
					-get_ordinal_cloglog_regression_score_cpp(X_fit, y, as.numeric(fit$params))
				},
				observed_information = function(fit){
					-get_ordinal_cloglog_regression_hessian_cpp(X_fit, y, as.numeric(fit$params))
				},
				# Per-unit log-likelihood scores, observed information and bread in the kernel's parameterization (alpha_k + x'beta) at
				# fit$params (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-18).
				sandwich_parts = function(fit){
					get_ordinal_cloglog_regression_sandwich_parts_cpp(X_fit, y, as.numeric(fit$params))
				},
				# v1.1.0-TODO-294 plan TODO-25: per-unit contributions of `score` above for the robust score / LR, which
				# is the negated kernel score, so the sandwich_parts scores negated (their colSums equal score(fit)).
				score_contributions = function(fit){
					-get_ordinal_cloglog_regression_sandwich_parts_cpp(X_fit, y, as.numeric(fit$params))$scores
				},
				# Expected information in the solver's native orientation
				# (eta_sign = +1, as the Hessian above; v1.0.6-TODO-142). The
				# C++ fit returns only the observed information (v1.0.6-TODO-156).
				fisher_information = function(fit){
					ordinal_cumlink_expected_information(X_fit, y, fit$params, "cloglog", eta_sign = 1)
				},
				information = function(fit){
					fit$information %||% fit$observed_information %||% -get_ordinal_cloglog_regression_hessian_cpp(X_fit, y, as.numeric(fit$params))
				},
				neg_loglik = function(fit){ as.numeric(fit$neg_loglik) }
			)
		},
		generate_mod = function(estimate_only = FALSE){
			ordinal_cumlink_generate_mod(self, private, estimate_only, function(X_fit){
				n_params = ncol(X_fit) + length(sort(unique(private$y))) - 1L
				warm_start_params = private$get_fit_warm_start_for_length("params", n_params)
				warm_fisher = private$get_fit_warm_start_fisher(n_params)
				if (estimate_only) {
					res = ordinal_fit_scaled(fast_ordinal_cloglog_regression_cpp, linpred_sign = 1,
						X_fit, private$y,
						warm_start_params = warm_start_params,
						warm_start_fisher_info = warm_fisher,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = TRUE
					)
					if (is.null(res) || length(res) == 0) return(NULL)
					res = .cloglog_full_data_multistart(X_fit, private$y, res, TRUE, optimization_alg = private$optimization_alg)
					list(b = res$b, ssq_b_j = NA_real_, params = res$params, observed_information = warm_fisher)
				} else {
					res = ordinal_fit_scaled(fast_ordinal_cloglog_regression_with_var_cpp, linpred_sign = 1,
						X_fit, private$y,
						warm_start_params = warm_start_params,
						warm_start_fisher_info = warm_fisher,
						smart_cold_start = private$smart_cold_start_default
					)
					if (is.null(res) || length(res$b) == 0 || is.na(res$b[1])) return(NULL)
					res = .cloglog_full_data_multistart(X_fit, private$y, res, FALSE, optimization_alg = private$optimization_alg)
					list(b = res$b, ssq_b_j = res$ssq_b_j, params = res$params, neg_loglik = res$neg_loglik, observed_information = res$observed_information)
				}
			}, negate = TRUE, link = "cloglog")
		},
		build_design_matrix = function(){
			ordinal_cumlink_design_matrix(private)
		}
	)
)

OrdinalCloglogLikelihoodSource = inference_component_source_parts(InferenceOrdinalCloglogRegr)

#' Cumulative Cloglog Inference for Ordinal Responses
#'
#' Complementary log-log cumulative-odds ordinal regression:
#' \eqn{P(Y \le k \mid w, x) = 1 - \exp\{-\exp(\alpha_k - \beta_T w -
#' \beta_X^\top x)\}}, where \eqn{\alpha_k} are category-specific cutpoints and
#' \eqn{\beta_T} is the treatment coefficient on the cloglog scale. Fit by
#' maximum likelihood. The cloglog link is asymmetric (unlike logit/probit) and
#' is the natural ordinal generalization of a proportional-hazards/grouped
#' survival-time model, so it is preferred when the underlying process is
#' plausibly a discretized time-to-event or extreme-value mechanism.
#' \code{likelihood_tier = "full"}: exposes likelihood-ratio, score, gradient,
#' and parametric-likelihood-bootstrap inference in addition to Wald/asymptotic
#' and Bayesian-bootstrap paths.
#'
#' Calibration (EDI 1.0.5 null study, 500 datasets per cell, nominal 5\%): with
#' covariates (\code{~ .}) at small n the likelihood-based tests are
#' anti-conservative (direct likelihood ratio 12.0\%, Bartlett-corrected 10.8\%,
#' likelihood-ratio bootstrap 8.2\%); without covariates (\code{~ 1}) they are
#' calibrated (5.4\%, 5.6\%, 5.2\%).
#' \code{compute_pval(procedure = edi_param_bootstrap(statistic = "estimate"))} is conservative (2.8\% at \code{~ 1},
#' 0.6\% at \code{~ .}), so it controls false positives but loses power.
#'
#' @references Agresti, A. (2010). \emph{Analysis of Ordinal Categorical Data}
#'   (2nd ed.). Wiley. Ch. 3-4 (cumulative link models); McCullagh, P. (1980).
#'   "Regression Models for Ordinal Data." \emph{JRSS-B}, 42(2), 109-127.
#' @seealso \url{https://en.wikipedia.org/wiki/Ordinal_regression}
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'ordinal')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(sample(1:4, 10, replace = TRUE))
#' inf = InferenceOrdinalCloglogRegr$new(seq_des)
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
#' Here the null fit is the cumulative-cloglog model on the covariates (the kernel's fit,
#' polished by Newton steps to a stationary point), and \eqn{r_i = (f(z_{i,y_i-1}) -
#' f(z_{i,y_i})) / \hat P(Y_i = y_i)} with \eqn{z_{ik} = \hat\alpha_k - x_i^\top\hat\gamma}
#' and \eqn{f} the link density (the derivative of unit \eqn{i}'s log-likelihood in
#' its linear predictor).
#' The sign follows the reported coefficient.
#' @eval rd_small_sample_section("InferenceOrdinalCloglogRegr")
#' @export
InferenceOrdinalCloglogRegr = define_inference_class(
	classname = "InferenceOrdinalCloglogRegr",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"OrdinalCloglogLikelihood"
	),
	public = list(
	),
	private = list(
		# v1.1.0-TODO-294 plan TODO-5: edi_wald(se = "HC0" / "HC1" / CR0a / CR0b / CR1): the per-unit scores and inverse
		# observed information of the full fit (get_likelihood_test_spec()$sandwich_parts, plan TODO-18); the cloglog kernel's treatment parameter is minus the reported coefficient.
		wald_likelihood_parts = function() edi_wald_likelihood_parts_from_spec(private, sign = -1),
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
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker",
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
			"supports_lik_ratio_param_bootstrap",
			"simulate_under_lik_null",
			"extract_param_bootstrap_estimate_coef",
			"generate_mod"
		)
	)
)


#' @R6method InferenceOrdinalCloglogRegr$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

#' @R6method InferenceOrdinalCloglogRegr$compute_estimate_with_bootstrap_weights
#' @description Refits the complementary log-log cumulative-link model under subject/block
#'   resampling weights and returns the re-estimated treatment coefficient on the
#'   cloglog-link scale. Used to build the nonparametric- and Bayesian-bootstrap
#'   distributions of the treatment effect. The fit is a weighted-likelihood
#'   surrogate (\code{weighted_ordinal_bootstrap_surrogate_fit()}) on the
#'   design columns kept by the full fit, not a full refit from a cold start.
#'   No standard error is computed (the standard error and degrees of freedom
#'   are always \code{NA}); if the surrogate fit fails or gives a non-finite
#'   estimate the replicate's estimate is \code{NA}.
#' @return The weighted treatment coefficient, or \code{NA_real_} on failure.
#' @param subject_or_block_weights Numeric vector of resampling weights, one per
#'   subject or resampling block (expanded to one weight per row internally).
#' @param estimate_only Accepted for interface compatibility; no standard error is
#'   computed for a bootstrap replicate regardless of this flag.
NULL

# DECISION-v1.1.0-TODO-272h: this class's constructor comes from a component or abstract
# parent documented on another page, so its arguments are documented here too.
#' @R6method InferenceOrdinalCloglogRegr$initialize
#' @description Initialize a cumulative complementary log-log inference object for a completed design
#'   with an ordinal, uncensored response. Does not fit the model; the fit is deferred to
#'   the first call that needs it (for example \code{compute_estimate()}).
#' @param des_obj A completed \code{Design} object with an ordinal, uncensored response.
#' @param model_formula Optional formula for covariate adjustment. If \code{NULL} (default), the formula from
#'   the design object is used and its pre-computed design matrix is reused. If a formula
#'   is provided, a new design matrix is constructed from the design's imputed covariates.
#' @param verbose Whether to print progress messages. Default \code{FALSE}.
#' @param smart_cold_start_default Whether to use smart cold start values by default for the model fit. \code{NULL}
#'   (default) consults the global cold-start dispatch policy.
#' @return A new \code{InferenceOrdinalCloglogRegr} object.
NULL
