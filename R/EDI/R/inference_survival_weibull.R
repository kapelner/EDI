# TODO-111: a warm start at (or very near) the optimum can make lbfgs return
# converged = FALSE with a NaN gradient norm (seen on covariate-free fits, where
# the observed-w refit starts exactly at the already-optimal point); a cold
# start converges. Retry cold, only when a warm-started fit failed (not
# converged / non-finite coefficients), so fits that already work are
# bit-identical. A plain function (not a private method) so the component's
# private-method contract is unchanged.
weibull_fit_with_cold_retry = function(private, X, y, dead, warm_start_params = NULL, warm_start_fisher_info = NULL,
                                       estimate_only = FALSE, smart_cold_start = TRUE, optimization_alg = "lbfgs") {
	fit = function(ws, wsf) private$weibull_kernel_fit(
		X = X, y = y, dead = dead, warm_start_params = ws, warm_start_fisher_info = wsf,
		estimate_only = estimate_only, smart_cold_start = smart_cold_start, optimization_alg = optimization_alg
	)
	res = fit(warm_start_params, warm_start_fisher_info)
	warm_failed = is.null(res) || !isTRUE(res$converged) || !all(is.finite(if (is.null(res$b)) res$params else res$b))
	if (warm_failed && !is.null(warm_start_params)) res = fit(NULL, NULL)
	if (weibull_fit_failed(res)) {
		res = weibull_fit_standardized_retry(
			fit_X = function(X_try, ws) private$weibull_kernel_fit(
				X = X_try, y = y, dead = dead, warm_start_params = ws, warm_start_fisher_info = NULL,
				estimate_only = estimate_only, smart_cold_start = smart_cold_start, optimization_alg = optimization_alg
			),
			X = X, failed_res = res
		)
	}
	res
}

weibull_fit_failed = function(res) {
	is.null(res) || !isTRUE(res$converged) || !all(is.finite(if (is.null(res$b)) res$params else res$b))
}

# v1.0.6-TODO-110: on unscaled covariates (age in years, node counts, times in
# days) the Weibull likelihood is badly conditioned and lbfgs can stop at its
# iteration cap (maxit = 100) short of the optimum, e.g. on survival::colon,
# where survreg() converges in 5 iterations. The failed full fit then made
# fit_with_hardened_qr_column_dropping() drop real covariates. Only when a fit
# has already failed: refit cold on centered and scaled columns (an affine
# reparametrization, so the optimum is the same model), map the solution back to
# the original columns, and polish there from that warm start so every returned
# field (params, information, vcov) is on the original scale. Columns that are
# constant or held fixed (fixed_idx, 1-based) are left untouched; centering is
# skipped when there is no free intercept column to absorb it. Returns the
# polished fit if it converged, otherwise failed_res unchanged.
weibull_fit_standardized_retry = function(fit_X, X, failed_res, fixed_idx = NULL) {
	p = ncol(X)
	if (is.null(p) || p < 1L || nrow(X) < 2L || !all(is.finite(X))) return(failed_res)
	fixed = if (is.null(fixed_idx)) integer(0) else as.integer(fixed_idx)
	col_sd = apply(X, 2L, edi_sd)
	is_const = !is.finite(col_sd) | col_sd <= 0
	int_j = which(is_const & abs(X[1L, ]) > 0)
	int_j = setdiff(int_j, fixed)
	int_j = if (length(int_j) > 0L) int_j[1L] else NA_integer_
	to_scale = setdiff(which(!is_const), fixed)
	if (length(to_scale) == 0L) return(failed_res)
	ctr = numeric(p)
	scl = rep(1, p)
	if (!is.na(int_j)) ctr[to_scale] = colMeans(X[, to_scale, drop = FALSE])
	scl[to_scale] = col_sd[to_scale]
	X_s = X
	X_s[, to_scale] = sweep(sweep(X[, to_scale, drop = FALSE], 2L, ctr[to_scale], "-"), 2L, scl[to_scale], "/")
	res_s = tryCatch(fit_X(X_s, NULL), error = function(e) NULL)
	if (weibull_fit_failed(res_s)) return(failed_res)
	params_s = as.numeric(if (is.null(res_s$b)) res_s$params else c(res_s$b, res_s$log_sigma))
	b_s = params_s[seq_len(p)]
	b = b_s / scl
	if (!is.na(int_j)) b[int_j] = b_s[int_j] - sum(ctr * b) / X[1L, int_j]
	start = c(b, params_s[p + 1L])
	res = tryCatch(fit_X(X, start), error = function(e) NULL)
	if (weibull_fit_failed(res)) failed_res else res
}

#' Weibull likelihood component source
#'
#' Source list for the \code{SurvivalWeibullLikelihood} component composed by \code{InferenceSurvivalWeibullRegr}.
#'
#' @keywords internal
SurvivalWeibullLikelihoodSource = list(
	public = list(
		#' @description Initialize inference for the Weibull AFT model
		#'   \eqn{\log T_i = \beta_0 + \beta_T W_i + X_i^\top \gamma + \sigma
		#'   \epsilon_i}, \eqn{\epsilon_i \sim} standard extreme-value (so \eqn{T_i}
		#'   is marginally Weibull); see
		#'   \code{\link[EDI:InferenceSurvivalWeibullRegr]{InferenceSurvivalWeibullRegr}}
		#'   for the model form. Does not fit the model; the fit is deferred to the
		#'   first call to \code{compute_estimate()} or a method that requires it.
		#' @param des_obj A completed \code{Design} object with a survival response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose Whether to print progress messages.
		#' @param smart_cold_start_default Whether to use smart optimizer start values by default.
		#' @param optimization_alg Character scalar specifying the optimization algorithm:
		#'   \code{"lbfgs"} or \code{"newton_raphson"} (IRLS is not available for this
		#'   class). \code{NULL} (the default) uses the optimization dispatch policy
		#'   (\code{\link{get_optimization_dispatch_policy}}), which gives \code{"lbfgs"}.
		#'   Can be changed later with \code{$set_optimization_alg()}.
		#' @param convergence_tol Stopping tolerance of the likelihood optimizer, in standard-error units (see
		#'   \code{set_convergence_tol()}); \code{NULL} (default) follows the package-wide value (\code{1e-6}).
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL, optimization_alg = NULL, convergence_tol = NULL){
			if (should_run_asserts()) {
				assertFormula(model_formula, null.ok = TRUE)
			}
			self$set_optimization_alg(optimization_alg, allow_irls = FALSE)
			self$set_convergence_tol(convergence_tol)
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
		},
		#' @description Fits the Weibull AFT model by maximum likelihood and returns
		#'   the log-time-ratio estimate \eqn{\hat\beta_T}. Handles right-, left-,
		#'   and interval-censored observations via their appropriate
		#'   survival/density likelihood contributions.
		#' @param estimate_only If TRUE, skip standard-error computation and cache
		#'   only the point estimate; used by randomization and bootstrap resampling
		#'   paths.
		#' @return The treatment-effect point estimate, a numeric scalar on this class's estimand
		#'   scale (see the class description), or \code{NA_real_} when it cannot be estimated. The value is
		#'   cached on the object for the other inference methods.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		#' @description Recomputes the treatment estimate under subject/block-level
		#'   Bayesian-bootstrap weights via
		#'   \code{weighted_weibull_bootstrap_surrogate_fit()}, a fast weighted
		#'   Weibull surrogate fit, as an approximation to the weighted AFT
		#'   likelihood. \strong{Only supported for ordinary right-censored data}:
		#'   throws an error for left-/interval-censored designs, since the
		#'   surrogate fit assumes ordinary right-censoring semantics.
		#' @param subject_or_block_weights Subject-, block-, cluster-, or matched-set
		#'   bootstrap weights.
		#' @param estimate_only If \code{TRUE}, cache only the weighted point
		#'   estimate. Otherwise, also cache the surrogate fit's treatment-coefficient
		#'   standard error for studentized Bayesian-bootstrap inference.
		#' @return The treatment-effect estimate refit under \code{subject_or_block_weights}, a numeric
		#'   scalar on the log-time-ratio scale (\code{NA_real_} when the weighted surrogate fit
		#'   fails). Raises an error for left- or interval-censored data, where the weighted surrogate
		#'   fit is not supported.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			if (weights_are_effectively_constant(row_weights)) {
				beta_hat_T = as.numeric(self$compute_estimate(estimate_only = estimate_only))[1L]
				if (is.finite(beta_hat_T)) return(beta_hat_T)
			}
			if (isTRUE(private$has_general_censoring)) {
				stop(
					"Bayesian-bootstrap weighted re-estimation is not yet supported for left-/",
					"interval-censored survival data (weighted_weibull_bootstrap_surrogate_fit() ",
					"assumes ordinary right-censoring semantics, which does not apply here)."
				)
			}
			X_fit = private$build_design_matrix()[, -1, drop = FALSE]
			colnames(X_fit)[1L] = "treatment"
			# v1.0.7-TODO-187: refit on the columns the full fit kept, as InferenceOrdinalPropOddsRegr does. With
			# covariates collinear with the intercept, a weighted fit on every column was singular and mostly gave no draw.
			if (!is.null(private$best_X_colnames)) {
				X_fit = X_fit[, c("treatment", intersect(private$best_X_colnames, colnames(X_fit))), drop = FALSE]
			}
			fit = weighted_weibull_bootstrap_surrogate_fit(private$y, private$dead, X_fit, row_weights)
			private$cached_values$beta_hat_T = if (is.null(fit)) NA_real_ else as.numeric(fit$beta_hat)
			private$cached_values$s_beta_hat_T = if (!estimate_only && !is.null(fit)) as.numeric(fit$se) else NA_real_
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		bayesian_boot_compute_bayesian_bootstrap_two_sided_pval = InferenceBayesianBootstrap$private_methods$compute_bayesian_bootstrap_two_sided_pval_private,
		rand_compute_rand_two_sided_pval = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# See inference_incid_log_regr_private's cached_mod entry
		# (inference_incidence_logit.R) for the eager-NULL-dropping
		# explanation.
		cached_mod = NULL,
		best_X_colnames = NULL,
		get_complexity_tier = function() "light",
		# private$y_L/private$y_R are always
		# row-aligned with whatever y/dead this file passes in (no row
		# reordering happens anywhere in this class), so they're safe to
		# reference directly regardless of which local snapshot of y/dead a
		# given call site is using.
		# Dispatches to the fast exact/right-censored-only kernel when possible,
		# the general left-/interval-censoring kernel only when actually needed
		# (TODO-28: the fast kernel is ~3-4x cheaper per call, a real and
		# unavoidable cost of general-censoring support, not worth paying on
		# ordinary right-censored/exact data).
		weibull_kernel_fit = function(X, y, dead, warm_start_params = NULL, warm_start_fisher_info = NULL,
		                               fixed_idx = NULL, fixed_values = NULL, estimate_only = FALSE,
		                               smart_cold_start = TRUE, optimization_alg = "lbfgs") {
			if (isTRUE(private$has_general_censoring)) {
				edi_call_kernel_ct(fast_weibull_regression_general_cpp,
					X = X, y = y, y_L = private$y_L, y_R = private$y_R,
					warm_start_params = warm_start_params, warm_start_fisher_info = warm_start_fisher_info,
					fixed_idx = fixed_idx, fixed_values = fixed_values,
					smart_cold_start = smart_cold_start, estimate_only = estimate_only,
					optimization_alg = optimization_alg, convergence_tol = self$get_convergence_tol()
				)
			} else {
				edi_call_kernel_ct(fast_weibull_regression_cpp,
					X = X, y = y, dead = dead,
					warm_start_params = warm_start_params, warm_start_fisher_info = warm_start_fisher_info,
					fixed_idx = fixed_idx, fixed_values = fixed_values,
					smart_cold_start = smart_cold_start, estimate_only = estimate_only,
					optimization_alg = optimization_alg, convergence_tol = self$get_convergence_tol()
				)
			}
		},
		weibull_kernel_score = function(X, y, dead, params) {
			if (isTRUE(private$has_general_censoring)) {
				get_weibull_regression_general_score_cpp(X, y, private$y_L, private$y_R, params)
			} else {
				get_weibull_regression_score_cpp(X, y, dead, params)
			}
		},
		weibull_kernel_hessian = function(X, y, dead, params) {
			if (isTRUE(private$has_general_censoring)) {
				get_weibull_regression_general_hessian_cpp(X, y, private$y_L, private$y_R, params)
			} else {
				get_weibull_regression_hessian_cpp(X, y, dead, params)
			}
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
				X = cbind(`(Intercept)` = 1, treatment = private$w)
			} else {
				X_cov = X_data[, intersect(X_cols, colnames(X_data)), drop = FALSE]
				X = cbind(`(Intercept)` = 1, treatment = private$w, X_cov)
			}
			n_params = ncol(X) + 1L
			ws_args = private$get_backend_warm_start_args(n_params)

			res = weibull_fit_with_cold_retry(
				private, X = X, y = private$y, dead = private$dead,
				warm_start_params = ws_args$start_params,
				warm_start_fisher_info = ws_args$warm_start_fisher_info,
				smart_cold_start = private$smart_cold_start_default,
				estimate_only = TRUE, optimization_alg = private$optimization_alg
			)
			if (is.null(res) || !isTRUE(res$converged) || !is.finite(res$b[2])){
				return(NA_real_)
			}
			private$set_fit_warm_start(c(as.numeric(res$b), as.numeric(res$log_sigma)), "params", fisher = res$fisher_information)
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
		simulate_under_lik_null = function(spec, delta, null_fit){
			if (isTRUE(private$has_general_censoring)) {
				stop(
					"Parametric-bootstrap likelihood-ratio calibration (Bartlett correction) is not ",
					"yet supported for left-/interval-censored survival data: simulate_param_boot_weibull_observed() ",
					"only knows how to re-censor a simulated exact time against a single right-censoring ",
					"threshold, not against an arbitrary observation window -- extending it is a modeling ",
					"decision (how to re-derive a simulated interval), not a mechanical one."
				)
			}
			b_null    = as.numeric(null_fit$b)
			log_sigma = as.numeric(null_fit$log_sigma)
			X_fit    = spec$X
			j        = spec$j
			sim_data = private$simulate_param_boot_weibull_observed(
				X = X_fit,
				b_null = b_null,
				log_sigma = log_sigma,
				y_obs = private$y,
				dead_obs = private$dead
			)
			if (is.null(sim_data)) return(NULL)
			y_sim = sim_data$y
			dead_sim = sim_data$dead
			# has_general_censoring is FALSE here (guarded above), so route
			# through the fast exact/right-censored-only kernel directly --
			# no y_exact/y_L/y_R conversion needed (TODO-28).
			full_res = tryCatch(
				edi_call_kernel_ct(fast_weibull_regression_cpp,
					y = y_sim, dead = dead_sim, X = X_fit,
					smart_cold_start = private$smart_cold_start_default,
					estimate_only = FALSE, optimization_alg = private$optimization_alg,
					convergence_tol = self$get_convergence_tol()
				),
				error = function(e) NULL
			)
			p_fit = ncol(X_fit)
			if (is.null(full_res) || !isTRUE(full_res$converged) || length(full_res$params) < j || !is.finite(full_res$params[j])) return(NULL)
			full_fit_boot = list(
				b          = as.numeric(full_res$params[seq_len(p_fit)]),
				log_sigma  = as.numeric(full_res$params[p_fit + 1L]),
				neg_loglik = as.numeric(full_res$neg_ll)
			)
			list(
				worker_data = list(y = y_sim, dead = dead_sim),
				full_fit = full_fit_boot,
				fit_null = function(d, start = NULL){
					res = tryCatch(
						edi_call_kernel_ct(fast_weibull_regression_cpp,
							y = y_sim, dead = dead_sim, X = X_fit,
							warm_start_params = start %||% as.numeric(full_res$params),
							fixed_idx = j, fixed_values = d,
							smart_cold_start = TRUE,
							estimate_only = FALSE, optimization_alg = private$optimization_alg,
							convergence_tol = self$get_convergence_tol()
						),
						error = function(e) NULL
					)
					if (is.null(res) || !isTRUE(res$converged)) return(NULL)
					list(b = as.numeric(res$params[seq_len(p_fit)]), log_sigma = as.numeric(res$params[p_fit + 1L]), neg_loglik = as.numeric(res$neg_ll))
				},
				neg_loglik = function(fit) as.numeric(fit$neg_loglik)
			)
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X_fit = ctx$X
			y = as.numeric(private$y)
			dead = as.numeric(private$dead)
			j_treat = as.integer(ctx$j_treat)
			list(
				X = X_fit, y = y, j = j_treat,
				full_fit = private$cached_mod,
				fit_null = function(delta, start = NULL){
					ws_args = private$get_backend_warm_start_args(ncol(X_fit) + 1L)
					res = tryCatch(
						private$weibull_kernel_fit(
							X = X_fit, y = y, dead = dead,
							warm_start_params = start %||% ws_args$start_params,
							warm_start_fisher_info = ws_args$warm_start_fisher_info,
							fixed_idx = j_treat, fixed_values = delta,
							smart_cold_start = private$smart_cold_start_default,
							optimization_alg = private$optimization_alg
						),
						error = function(e) NULL
					)
					if (weibull_fit_failed(res)) {
						res = weibull_fit_standardized_retry(
							fit_X = function(X_try, ws) private$weibull_kernel_fit(
								X = X_try, y = y, dead = dead, warm_start_params = ws,
								fixed_idx = j_treat, fixed_values = delta,
								smart_cold_start = private$smart_cold_start_default,
								optimization_alg = private$optimization_alg
							),
							X = X_fit, failed_res = res, fixed_idx = j_treat
						)
					}
					if (is.null(res) || !isTRUE(res$converged)) return(NULL)
					list(b = as.numeric(res$params[seq_len(ncol(X_fit))]), log_sigma = as.numeric(res$params[ncol(X_fit) + 1L]), neg_loglik = as.numeric(res$neg_ll), fisher_information = res$information)
				},
				extract_start = function(fit){
					c(as.numeric(fit$b), as.numeric(fit$log_sigma))
				},
				score = function(fit){
					params = c(as.numeric(fit$b), as.numeric(fit$log_sigma))
					private$weibull_kernel_score(X_fit, y, dead, params)
				},
				# v1.1.0-TODO-294 plan TODO-25: per-unit scores at `fit` for the robust score / LR (edi_asymp(variance = "robust"))
				score_contributions = function(fit){
					params = c(as.numeric(fit$b), as.numeric(fit$log_sigma))
					if (isTRUE(private$has_general_censoring)) {
						get_weibull_regression_general_score_contributions_cpp(X_fit, y, private$y_L, private$y_R, params)
					} else {
						get_weibull_regression_score_contributions_cpp(X_fit, y, dead, params)
					}
				},
				observed_information = function(fit){
					params = c(as.numeric(fit$b), as.numeric(fit$log_sigma))
					-private$weibull_kernel_hessian(X_fit, y, dead, params)
				},
				fisher_information = function(fit){
					params = c(as.numeric(fit$b), as.numeric(fit$log_sigma))
					-private$weibull_kernel_hessian(X_fit, y, dead, params)
				},
				information = function(fit){
					params = c(as.numeric(fit$b), as.numeric(fit$log_sigma))
					-private$weibull_kernel_hessian(X_fit, y, dead, params)
				},
				neg_loglik = function(fit){ as.numeric(fit$neg_loglik) }
			)
		},
		generate_mod = function(estimate_only = FALSE){
			# v1.0.7-TODO-134: with every time right-censored the likelihood has no maximum (later is always better),
			# and the point where the fitter stopped had a tiny Wald p-value.
			if (!any(private$dead == 1) && (!isTRUE(private$has_general_censoring) || !any(is.finite(private$y_R)))) {
				private$cached_values$likelihood_test_context = NULL
				return(NULL)
			}
			X_full = private$build_design_matrix()
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				# v1.0.7-TODO-134: never drop the intercept: without it the null of the score / LR tests is a log-time
				# mean of 0, not "no treatment effect" (an arm with no events got p = 0.81; a full-model LR gives 1.6e-6).
				required_cols = c(1L, 2L),
				fit_fun = function(X_fit){
					n_params = ncol(X_fit) + 1L
					ws_args = private$get_backend_warm_start_args(n_params)
					res = weibull_fit_with_cold_retry(
						private, X = X_fit, y = private$y, dead = private$dead,
						warm_start_params = ws_args$start_params,
						warm_start_fisher_info = ws_args$warm_start_fisher_info,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = estimate_only, optimization_alg = private$optimization_alg
					)
					if (is.null(res) || !isTRUE(res$converged)) return(NULL)
					p = ncol(X_fit)
					b_vals = as.numeric(if (estimate_only) res$b[seq_len(p)] else res$params[seq_len(p)])
					ls_val = as.numeric(if (estimate_only) res$log_sigma else res$params[p + 1L])
					list(
						b                  = b_vals,
						params             = c(b_vals, ls_val),
						log_sigma          = ls_val,
						fisher_information = if (estimate_only) NULL else res$information,
						# v1.1.0-TODO-294 plan TODO-5: the inverse observed information over [beta, log sigma], the
						# bread of edi_wald()'s sandwich types
						# (not named `vcov`: edi_full_fit_pieces() reads a `vcov` as the coefficients' covariance)
						sandwich_vcov      = if (estimate_only) NULL else res$vcov,
						neg_loglik         = as.numeric(res$neg_ll),
						ssq_b_2            = if (estimate_only || is.null(res$vcov)) NA_real_ else {
							if (nrow(res$vcov) >= 2L) res$vcov[2L, 2L] else NA_real_
						}
					)
				},
				fit_ok = function(mod, X_fit, keep){
					if (is.null(mod) || length(mod$b) < 2L || !is.finite(mod$b[2]) || abs(mod$b[2]) > 5) return(FALSE)
					if (estimate_only) return(TRUE)
					is.finite(mod$ssq_b_2) && mod$ssq_b_2 > 0
				}
			)
			# Every covariate subset failed the fit checks (e.g. an arm with no events, whose coefficient diverges):
			# there is no usable fit, so nothing is reported from the last rejected one.
			if (private$harden && !isTRUE(attempt$fit_accepted)) attempt["fit"] = list(NULL) # keeps the element: `$fit` would partially match `fit_accepted`
			if (!is.null(attempt$fit)){
				private$set_fit_warm_start(attempt$fit$params, "params", fisher = attempt$fit$fisher_information)
				private$best_X_colnames = setdiff(colnames(attempt$X), c("(Intercept)", "treatment"))
				private$cached_values$likelihood_test_context = list(
					X = attempt$X,
					j_treat = which(attempt$keep == 2L)
				)
			} else {
				private$cached_values$likelihood_test_context = NULL
			}
			attempt$fit
		},
		build_design_matrix = function(){
			X_cov = private$get_X()
			if (is.null(X_cov) || ncol(X_cov) == 0) {
				X = cbind(`(Intercept)` = 1, treatment = private$w)
			} else {
				X = cbind(`(Intercept)` = 1, treatment = private$w, X_cov)
			}
			X
		},
		# @description Wald confidence interval for the log-time-ratio \eqn{\beta_T}
		#   using the fitted model's standard error; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared Wald
		#   contract. Fits the model first if not already cached.
		# @param alpha Two-sided miscoverage rate; the returned interval targets
		#   \code{1 - alpha} coverage.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Two-sided Wald test of \eqn{H_0: \beta_T = \code{delta}}
		#   using the fitted model's standard error; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared Wald
		#   contract. Fits the model first if not already cached.
		# @param delta Log-time-ratio value under the null hypothesis.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		},
		# @description Bayesian-bootstrap two-sided p-value; see
		#   \code{\link[EDI:Inference]{Inference}}. Blocked outright (rather than
		#   letting the underlying weighted re-estimate fail once per replicate,
		#   inside a per-iteration \code{tryCatch} that silently converts the
		#   \code{stop()} in \code{compute_estimate_with_bootstrap_weights()} into an
		#   all-\code{NA} bootstrap distribution) under left-/interval-censored data.
		# @param delta Null treatment effect value.
		# @param B Number of Bayesian-bootstrap replicates.
		# @param type Bootstrap p-value type.
		# @param na.rm Whether to remove non-finite bootstrap replicates. Default
		#   \code{FALSE}: any non-finite replicate makes the p-value \code{NA}, with a
		#   once-per-object warning of class \code{edi_bootstrap_nonfinite_na_warning}.
		# @param show_progress Whether to print a progress bar.
		# @param min_number_usable_samples Minimum number of finite replicates required.
		# @param weighting_unit_type Resampling unit type for the bootstrap weights.
		# @param min_fraction_usable_samples Minimum fraction of the \code{B} replicates that must be
		#   finite when \code{na.rm = TRUE}. Default 0.95. See
		#   \code{InferenceBayesianBootstrap$compute_bayesian_bootstrap_two_sided_pval}.
		# @return A numeric scalar Bayesian-bootstrap two-sided p-value, or \code{NA_real_} when too
		#   few bootstrap replicates are finite. Raises an error for left- or interval-censored data.
		compute_bayesian_bootstrap_two_sided_pval_private = function(delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"){
			edi_estimate_type_gate(self, private, "other", "compute_bayesian_bootstrap_two_sided_pval")
			if (isTRUE(private$has_general_censoring)) {
				stop(
					"Bayesian bootstrap is not yet supported for left-/interval-censored survival data ",
					"(weighted_weibull_bootstrap_surrogate_fit() assumes ordinary right-censoring semantics, ",
					"which does not apply here)."
				)
			}
			# 2026-08-20 (fix_inference_hierarchy.md "Base Deletion" / per-class
			# migration ladders): was `super$compute_bayesian_bootstrap_two_sided_
			# pval(...)`. BayesianBootstrap's own version is a full self-contained
			# implementation (not a thin private-impl wrapper), so it's pinned
			# into a private helper below (bayesian_boot_compute_bayesian_
			# bootstrap_two_sided_pval) -- same "pin from named source generator"
			# shape as compute_bootstrap_confidence_interval's fix in
			# inference_survival_dep_cens_transform.R.
			private$bayesian_boot_compute_bayesian_bootstrap_two_sided_pval(
				delta = delta, B = B, type = type, na.rm = na.rm, show_progress = show_progress,
				min_number_usable_samples = min_number_usable_samples, weighting_unit_type = weighting_unit_type,
				min_fraction_usable_samples = min_fraction_usable_samples, alternative = alternative
			)
		},
		# @description Bartlett-corrected likelihood-ratio two-sided p-value; see
		#   \code{\link[EDI:Inference]{Inference}}. Blocked outright under left-/
		#   interval-censored data for the same reason as
		#   \code{compute_bayesian_bootstrap_two_sided_pval()}: the underlying
		#   \code{simulate_under_lik_null()} guard would otherwise only surface as a
		#   silently all-\code{NA} calibration distribution.
		# @param delta Null treatment effect value.
		# @param B Number of parametric-bootstrap replicates used for the correction.
		# @return A numeric scalar two-sided p-value in \eqn{[0, 1]} from the Bartlett-corrected
		#   likelihood-ratio test, or \code{NA_real_} when the test cannot be computed. Raises an
		#   error for left- or interval-censored data.
		compute_lik_ratio_bartlett_approx_two_sided_pval_private = function(delta = 0, B = 99){
			if (isTRUE(private$has_general_censoring)) {
				stop(
					"Parametric-bootstrap likelihood-ratio calibration (Bartlett correction) is not yet ",
					"supported for left-/interval-censored survival data: simulate_param_boot_weibull_observed() ",
					"only knows how to re-censor a simulated exact time against a single right-censoring ",
					"threshold, not against an arbitrary observation window."
				)
			}
			# Same super$ fix as compute_asymp_confidence_interval elsewhere in
			# this effort -- calls the real private impl directly.
			private$compute_lik_ratio_bartlett_approx_two_sided_pval_impl(delta, B = B)
		},
		# @description Randomization-test two-sided p-value; see
		#   \code{\link[EDI:Inference]{Inference}}. Under left-/interval-censored
		#   data a nonzero null shift (\code{delta != 0}) rescales the treated
		#   subjects' censoring bounds \code{y_L} and \code{y_R} by
		#   \eqn{e^{\delta}}{exp(delta)}, as it rescales exact times.
		# @param r Number of randomization replicates.
		# @param delta Null treatment effect shift.
		# @param transform_responses Response transform used for the randomization statistic.
		# @param na.rm Drop non-finite draws. They are always dropped (\code{na.rm = FALSE} does not keep
		#   them); at least \eqn{\max(10, \lfloor r/10 \rfloor)}{max(10, floor(r/10))} finite draws are
		#   required, otherwise \code{NA}. See \code{InferenceRand$compute_pval(procedure = edi_randomization())}.
		# @param show_progress Whether to print a progress bar.
		# @param permutations Optional pre-generated permutation matrix.
		# @param zero_one_logit_clamp Clamp used for logit-transformed responses.
		# @param alternative \code{"two.sided"} (default), \code{"greater"} or \code{"less"};
		#   see \code{InferenceRand$compute_pval(procedure = edi_randomization())}.
		# @template return-rand-two-sided-pval
		compute_rand_two_sided_pval_private = function(r = 501, delta = 0, transform_responses = "none", na.rm = TRUE, show_progress = TRUE, permutations = NULL, zero_one_logit_clamp = .Machine$double.eps, alternative = "two.sided"){
			edi_estimate_type_gate(self, private, "other", "compute_rand_two_sided_pval")
			# Pinned like compute_bayesian_bootstrap_two_sided_pval above --
			# RandomizationTest's compute_rand_two_sided_pval is also a full
			# self-contained implementation. Pinned from plain InferenceRand
			# (not InferenceRandCI): matches the established survival-class
			# precedent (e.g. the plain Cox survival classes), not the
			# incidence-only Zhang-dispatch case.
			private$rand_compute_rand_two_sided_pval(
				r = r, delta = delta, transform_responses = transform_responses, na.rm = na.rm,
				show_progress = show_progress, permutations = permutations, zero_one_logit_clamp = zero_one_logit_clamp,
				alternative = alternative # v1.0.6-TODO-209
			)
		}
	)
)

# Refs: v1.4.0-TODO-23; DECISION-v1.1.0-TODO-311c; DECISION-v1.1.0-TODO-300f
#' Weibull AFT Inference for Survival Responses
#'
#' Fits a Weibull Accelerated Failure Time (AFT) model for survival responses:
#' \eqn{\log T_i = \beta_0 + \beta_T W_i + X_i^\top \gamma + \sigma \epsilon_i},
#' \eqn{\epsilon_i \sim} standard extreme-value (Gumbel-minimum), so that
#' \eqn{T_i} is marginally Weibull-distributed with shape \eqn{1/\sigma} and
#' treatment-dependent scale, by maximum likelihood
#' (\code{\link{fast_weibull_regression_cpp}}). \eqn{\hat\beta_T} is a
#' \strong{log-time-ratio} (log acceleration factor): \eqn{\exp(\hat\beta_T)}
#' is the estimated multiplicative effect of treatment on survival time (an
#' AFT model, not a proportional-hazards model — the Weibull distribution is
#' the one case where AFT and proportional-hazards parameterizations
#' coincide, since \eqn{\exp(-\beta_T/\sigma)} also equals the treatment
#' hazard ratio). \code{likelihood_tier = "full"}: likelihood-ratio, score,
#' gradient, and Wald tests are all available when the model converges, plus
#' parametric-likelihood-bootstrap calibration of the likelihood-ratio test.
#' Right-censored and interval-censored observations enter the likelihood via
#' their appropriate survival/density contributions. Validity requires the
#' Weibull shape assumption for the (log-)survival-time distribution and,
#' when interpreted causally, the usual design-based/model-based assumptions.
#' The Bayesian bootstrap
#' (\code{procedure = edi_bootstrap(weights = "bayesian")} in
#' \code{$compute_ci()}, \code{$compute_pval()} and
#' \code{$compute_se()}) stops
#' with an error on left- or interval-censored data, because its weighted re-fit
#' (\code{weighted_weibull_bootstrap_surrogate_fit()}) assumes right-censoring; use the
#' nonparametric bootstrap there instead. On right-censored data it is
#' unaffected.
#'
#' \strong{Small samples.} The score test can reject a true null too often in
#' small samples: up to about 9.5\% at a nominal 5\% level for a
#' treatment-only fit at n = 50, and, with unequal allocation (\code{prob_T =
#' 0.2}, about 10 treated subjects at n = 50), up to about 9.5\% with
#' covariate adjustment and about 11\% treatment-only. The excess shrinks as n
#' grows and is close to nominal by n = 200. With samples this small, use a
#' larger sample or a randomization or bootstrap test.
#'
#' \strong{Score test on the observed information.} The score test uses the
#' observed information, and in small samples it rejects a true null more often
#' than the likelihood-ratio test: in a null study at n = 50 with about 20\%
#' censoring (300 draws), 12.7\% against 8.0\% at a nominal 5\% level. Prefer the
#' likelihood-ratio test (\code{edi_asymp(test = "lik_ratio")}) or its
#' approximate Bartlett correction
#' (\code{edi_asymp(test = "lik_ratio_bartlett_approx")}). A score test on the
#' expected information is planned for EDI v1.4.0 (see the EDI roadmap on GitHub).
#'
#' \strong{Omitted prognostic covariates.} If survival depends on covariates,
#' a treatment-only Weibull model can describe a mixture of survival
#' distributions with a single shape parameter. Model-based tests may then
#' reject too often and confidence intervals can undercover, even with
#' randomized treatment and a large sample. Adjustment for the relevant
#' covariates addresses the mechanism observed in the calibration study.
#'
#' @references Kalbfleisch, J. D., and Prentice, R. L. (2002). \emph{The
#'   Statistical Analysis of Failure Time Data} (2nd ed.). Wiley, for the
#'   Weibull AFT model and its equivalence to a proportional-hazards model.
#'   For the randomization confidence interval
#'   (\code{compute_ci(procedure = edi_randomization())}), which inverts an AFT sharp
#'   null by rescaling the recorded times of treated units — event and
#'   censoring times alike, censoring indicators unchanged — the residual
#'   construction and its validity under independent censoring are from
#'   Tsiatis, A. A. (1990). Estimating regression parameters using linear rank
#'   tests for censored data. \emph{The Annals of Statistics}, 18(1), 354-372,
#'   \doi{10.1214/aos/1176347504}; Wei, L. J., Ying, Z., and Lin, D. Y. (1990).
#'   Linear regression analysis of censored survival data based on rank tests.
#'   \emph{Biometrika}, 77(4), 845-851, \doi{10.1093/biomet/77.4.845}; and Jin,
#'   Z., Lin, D. Y., Wei, L. J., and Ying, Z. (2003). Rank-based inference for
#'   the accelerated failure time model. \emph{Biometrika}, 90(2), 341-353,
#'   \doi{10.1093/biomet/90.2.341}.
#'
#' @seealso Comparable Python API:
#'   \href{https://lifelines.readthedocs.io/en/latest/fitters/regression/WeibullAFTFitter.html}{lifelines
#'   WeibullAFTFitter}. See also:
#'   \href{https://en.wikipedia.org/wiki/Proportional_hazards_model}{Proportional
#'   hazards model} (Wikipedia, for the AFT/PH equivalence note).
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'survival')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(runif(10))
#' inf = InferenceSurvivalWeibullRegr$new(seq_des)
#' inf$compute_estimate()
#' }
#' \donttest{
#' inf$set_seed(1)
#' inf$compute_pval(delta = 0, procedure = edi_param_bootstrap(B = 9))
#' }
#' @inheritSection InferenceContinOLS Blocking designs
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' the treatment term removed, every unit, censoring indicators as data). The
#' null fit does not depend on the assignment, so it serves every redraw and
#' each redraw is a dot product; the test is exact under the sharp null of no
#' effect. Opt-in (the default statistic is unchanged). At \code{delta != 0} it tests the log-time sharp null
#' \eqn{Y_i(1) = Y_i(0) e^{\delta}}, the one the default randomization CI inverts:
#' event and censoring times are shifted alike (the censoring indicators unchanged); under left or interval
#' censoring the treated units' bounds \code{y_L}, \code{y_R} are rescaled the same way (0 and \code{Inf} stay),
#' and the null fit is refit on the imputed control times \eqn{Y_i e^{-\delta W_i}}, which do not depend on the
#' assignment either. Transformed responses are refused.
#' Here the null fit is the Weibull AFT model on the intercept and covariates
#' and \eqn{r_i = \partial \log L_i / \partial \eta_i}, with
#' \eqn{z_i = (\log y_i - \eta_i)/\sigma}: \eqn{(e^{z_i} - 1)/\sigma} for an
#' event, \eqn{e^{z_i}/\sigma} for a right-censored time, and the
#' corresponding interval form for left- or interval-censored times (a
#' positive \eqn{T} points to longer treated times).
#'
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))} inverts this test on
#' one set of \code{r} reference allocations shared by every \eqn{\delta} (all \code{r} draws at every
#' \eqn{\delta}; a \eqn{\delta} costs one null fit and a dot product per draw). The scores are not linear in
#' \eqn{\delta}, so each bound is searched: outward from the estimate by doubling steps, then bisection to
#' \code{pval_epsilon} times a standard-error guess, reporting the rejected end of the final bracket. The
#' interval is for the log time ratio \eqn{\delta}.
#' @eval rd_small_sample_section("InferenceSurvivalWeibullRegr")
#' @export
InferenceSurvivalWeibullRegr = define_inference_class(
	classname = "InferenceSurvivalWeibullRegr",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"SurvivalWeibullLikelihood"
	),
	public = list(
	),
	metadata = list(likelihood_tier = "full", response_types = "survival"),
	overrides = list(
		public = c(
			"compute_estimate", "compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_two_sided_pval_private",
			"get_supported_testing_types_private",
			"compute_asymp_confidence_interval_private",
			"compute_bayesian_bootstrap_two_sided_pval_private",
			"compute_lik_ratio_bootstrap_two_sided_pval_private",
			"compute_lik_ratio_bootstrap_confidence_interval_private",
			"compute_lik_ratio_bartlett_approx_two_sided_pval_private",
			"compute_rand_two_sided_pval_private",
			"check_testing_type_private",
			"compute_treatment_estimate_during_randomization_inference",
			"supports_likelihood_tests", "supports_reusable_bootstrap_worker",
			"generate_mod", "get_likelihood_test_spec",
			"supports_lik_ratio_param_bootstrap", "simulate_under_lik_null",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"create_bootstrap_worker_state", "load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate", "get_supported_testing_types_impl",
			"get_standard_error", "get_degrees_of_freedom", "make_warm_fit_null_wrapper",
			"compute_likelihood_test_two_sided_pval", "compute_score_two_sided_pval_impl",
			"compute_gradient_two_sided_pval_impl", "compute_lik_ratio_two_sided_pval_impl",
			"supports_bartlett_likelihood_ratio_approx", "get_bartlett_factor_approx",
			"get_complexity_tier"
		)
	),
	private = list(
		# v1.1.0-TODO-294 plan TODO-5: edi_wald(se = "HC0" / "HC1" / CR0a / CR0b / CR1): the per-unit Weibull AFT scores
		# d log L_i / d [beta, log sigma] at the fit (plan TODO-20: get_weibull_regression_general_score_contributions_cpp()
		# with the y_L / y_R bounds under left- / interval-censoring, else get_weibull_regression_score_contributions_cpp())
		# and the fit's inverse observed information.
		wald_likelihood_parts = function(){
			private$shared(estimate_only = FALSE)
			mod = private$cached_mod
			ctx = private$cached_values$likelihood_test_context
			if (!is.list(mod) || is.null(ctx) || is.null(mod$sandwich_vcov) || is.null(mod$params)) return(edi_wald_likelihood_parts(private, NULL))
			X = as.matrix(ctx$X); storage.mode(X) = "double"
			params = as.numeric(mod$params)
			U = tryCatch(if (isTRUE(private$has_general_censoring)) {
				get_weibull_regression_general_score_contributions_cpp(X, as.numeric(private$y), private$y_L, private$y_R, params)
			} else {
				get_weibull_regression_score_contributions_cpp(X, as.numeric(private$y), as.numeric(private$dead), params)
			}, error = function(e) NULL)
			if (is.null(U)) return(edi_wald_likelihood_parts(private, NULL))
			edi_wald_likelihood_parts(private, list(scores = as.matrix(U), bread = as.matrix(mod$sandwich_vcov)),
				j = as.integer(ctx$j_treat %||% 2L)[1L], coef_names = c(colnames(X), ".log_sigma"))
		},
		# 2026-08-20 (fix_inference_hierarchy.md "Base Deletion" / per-class
		# migration ladders): declared at the HOST level (not inside the lazy
		# SurvivalWeibullLikelihood component source) even though it's a
		# trivial, argument-less literal like every other implementation of
		# this method. infer_inference_supports_general_censoring() (used by
		# populate_inference_class_registry()) calls this function directly
		# and unbound (`fn()`, no `self`/`private`), on the documented
		# assumption that every implementation is self/private-free -- true
		# for the literal body itself, but NOT true for how a LAZY
		# component's copy of it actually behaves before first use: a lazy
		# component's `provides_private_methods` entries are template-level
		# STUB functions (installed for real only on first access through a
		# live instance), and the stub's own body references `self`/
		# `private` to perform the install -- calling that stub raw and
		# unbound throws "object 'private' not found". Declaring it directly
		# in the class's own (always-eager) private= here avoids ever
		# stubbing it at all, restoring the "safe to call raw" assumption.
		# This is the first class in this migration effort whose composed
		# component overrides this specific method, so the gap was never
		# exercised until now.
		supports_interval_or_left_censored_data = function() TRUE,
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-8): the score randomization hook read by the
		# shared compute_score_rand_pval(). The Weibull AFT without the treatment column on the w-free null design (every
		# unit); r_i = d log L_i / d eta_i at the null fit, for exact, right-, left- and interval-censored times.
		rand_score_residuals = function(delta = 0) rand_score_at_delta(self, private, "weibull", function() weibull_rand_score_residuals(private), delta),
		stop_weibull_parametric_bootstrap_for_general_censoring = function(){
			if (isTRUE(private$has_general_censoring)) {
				stop(
					"Parametric-bootstrap LR calibration is not yet supported for left-/interval-censored ",
					"survival data: the Weibull null simulator only knows how to re-censor a simulated exact ",
					"time against one right-censoring threshold.",
					call. = FALSE
				)
			}
			invisible(NULL)
		},
		param_boot_compute_lik_ratio_bootstrap_two_sided_pval = InferenceParamBootstrap$private_methods$compute_lik_ratio_bootstrap_two_sided_pval_private,
		param_boot_compute_lik_ratio_bootstrap_confidence_interval = InferenceParamBootstrap$private_methods$compute_lik_ratio_bootstrap_confidence_interval_private,
		compute_lik_ratio_bootstrap_two_sided_pval_private = function(delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L){
			edi_estimate_type_gate(self, private, "likelihood", "compute_lik_ratio_bootstrap_two_sided_pval")
			private$stop_weibull_parametric_bootstrap_for_general_censoring()
			private$param_boot_compute_lik_ratio_bootstrap_two_sided_pval(
				delta = delta, B = B, show_progress = show_progress,
				min_number_usable_samples = min_number_usable_samples,
				max_attempts_per_replicate = max_attempts_per_replicate
			)
		},
		compute_lik_ratio_bootstrap_confidence_interval_private = function(alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L, root_tolerance = NULL, max_root_iterations = 8L){
			edi_estimate_type_gate(self, private, "likelihood", "compute_lik_ratio_bootstrap_confidence_interval")
			private$stop_weibull_parametric_bootstrap_for_general_censoring()
			private$param_boot_compute_lik_ratio_bootstrap_confidence_interval(
				alpha = alpha, B = B, show_progress = show_progress,
				min_number_usable_samples = min_number_usable_samples,
				max_attempts_per_replicate = max_attempts_per_replicate,
				root_tolerance = root_tolerance, max_root_iterations = max_root_iterations
			)
		}
	)
)

#' @R6method InferenceSurvivalWeibullRegr$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-8): the Weibull AFT classes' score statistic
# (InferenceSurvivalWeibullRegr, InferenceSurvivalKKWeibullMarginal; see the survival block at the end of
# inference_survival_coxph.R). Null model: log T = x' beta + sigma eps on the w-free null design [1 | X] (covariates
# centred and scaled), all units; r_i = d log L_i / d eta_i at the null fit: (exp(z) - 1) / sigma for an event,
# exp(z) / sigma for a right-censored time, and the interval form for left- / interval-censored times (general
# censoring, InferenceSurvivalWeibullRegr only). Start: the class's Weibull kernel on the null design; polished by
# weibull_null_unit_scores_cpp().
weibull_rand_score_residuals = function(private, detail = FALSE) {
	X = survival_rand_score_null_X(private, keep_intercept = TRUE)
	general = isTRUE(private$has_general_censoring)
	y = as.numeric(private$y)
	dead = as.numeric(private$dead)
	if (NROW(X) != length(y)) return(NULL)
	fit = tryCatch(suppressWarnings(if (general) {
		edi_call_kernel_ct(fast_weibull_regression_general_cpp, X, y, as.numeric(private$y_L), as.numeric(private$y_R), estimate_only = TRUE,
			convergence_tol = private$convergence_tol %||% edi_convergence_tol_policy())
	} else {
		edi_call_kernel_ct(fast_weibull_regression_cpp, X, y, dead, estimate_only = TRUE,
			convergence_tol = private$convergence_tol %||% edi_convergence_tol_policy())
	}), error = function(e) NULL)
	start = as.numeric(fit$params %||% c(fit$b, fit$log_sigma))
	if (!isTRUE(fit$converged) || length(start) != ncol(X) + 1L || !all(is.finite(start))) start = NULL
	out = if (general) {
		weibull_null_unit_scores_cpp(X, y, y_L = as.numeric(private$y_L), y_R = as.numeric(private$y_R), general = TRUE, start = start)
	} else {
		weibull_null_unit_scores_cpp(X, y, dead = dead, general = FALSE, start = start)
	}
	if (!detail) return(if (isTRUE(out$accepted)) as.numeric(out$unit_scores) else NULL)
	c(out, list(X = X, general = general, start = start))
}
