#' Log-binomial likelihood component source
#'
#' Source list for the \code{IncidenceLogBinomialLikelihood} component composed by \code{InferenceIncidLogBinomial}.
#'
#' @keywords internal
IncidenceLogBinomialLikelihoodSource = list(
	public = list(

		#' @description Initialize inference for the log-link binomial risk-ratio
		#'   model \eqn{\log P(Y_i = 1) = \beta_0 + \beta_T W_i + X_i^\top \gamma};
		#'   see \code{\link[EDI:InferenceIncidLogBinomial]{InferenceIncidLogBinomial}}
		#'   for the model form. Does not fit the model; the fit is deferred to the
		#'   first call to \code{compute_estimate()} or a method that requires it.
		#' @param des_obj A completed \code{Design} object with an incidence response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose               Whether to print progress messages.
		#' @param smart_cold_start_default   Whether to use smart cold start values.
		#' @param harden                Whether to apply robustness measures.
		#' @param max_abs_reasonable_coef Cap for reasonable log-binomial coefficients.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL, harden = TRUE, max_abs_reasonable_coef = 25){
			super$initialize(des_obj, model_formula = model_formula, verbose = verbose, harden = harden, smart_cold_start_default = smart_cold_start_default)
			private$max_abs_reasonable_coef = max_abs_reasonable_coef
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		#' @description Refits the log-binomial model with subject/block-level weights
		#'   applied to the fitting log-likelihood (Bayesian-bootstrap or
		#'   nonparametric-bootstrap draw weights, expanded to row level via
		#'   \code{private$expand_subject_or_block_weights_to_row_weights()}) via
		#'   \code{\link{fast_log_binomial_regression_weighted_cpp}}, and returns the
		#'   reweighted log-risk-ratio estimate \eqn{\hat\beta_T^{(w)}}. Uses the same
		#'   QR column-dropping hardening and fit-reasonableness check as
		#'   \code{compute_estimate()}; a hardened-but-still-unreasonable fit is
		#'   cached as nonestimable and returns \code{NA}.
		#' @param subject_or_block_weights Bootstrap weights at the subject or block level.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			X_full = private$build_design_matrix()
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = 2L,
				fit_fun = function(X_fit, keep){
					j_treat = match(2L, keep)
					ws_args = private$logbin_feasible_warm_start_args(X_fit, list(
						warm_start_beta = private$get_fit_warm_start_for_length("beta", ncol(X_fit)),
						warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X_fit))
					))
					res = tryCatch(
						fast_log_binomial_regression_weighted_cpp(
							X = X_fit,
							y = as.numeric(private$y),
							weights = as.numeric(row_weights),
							warm_start_beta = ws_args$warm_start_beta,
							warm_start_fisher_info = ws_args$warm_start_fisher_info,
							smart_cold_start = private$smart_cold_start_default
						),
						error = function(e) NULL
					)
					if (is.null(res)) return(NULL)
					res$j_treat = j_treat
					ssq_b_j = NA_real_
					if (!estimate_only && !is.null(res$fisher_information) &&
					    is.matrix(res$fisher_information) && nrow(res$fisher_information) >= j_treat) {
						inv_fi = tryCatch(solve(res$fisher_information), error = function(e) NULL)
						if (!is.null(inv_fi) && is.finite(inv_fi[j_treat, j_treat]) && inv_fi[j_treat, j_treat] > 0) {
							ssq_b_j = inv_fi[j_treat, j_treat]
						}
					}
					res$ssq_b_j = ssq_b_j
					res$ssq_b_2 = ssq_b_j
					res
				},
				fit_ok = function(mod, X_fit, keep){
					j_treat = match(2L, keep)
					if (!isTRUE(private$is_log_binomial_fit_reasonable(mod, X_fit, j_treat, check_probability_boundary = FALSE))) return(FALSE)
					TRUE
				}
			)
			private$cached_mod = attempt$fit
			j_treat = match(2L, attempt$keep)
			if (!isTRUE(private$is_log_binomial_fit_reasonable(attempt$fit, attempt$X, j_treat, check_probability_boundary = FALSE))){
				private$cache_nonestimable_estimate("log_binomial_weighted_fit_unavailable")
				private$cached_values$beta_hat_T = NA_real_
				private$cached_values$s_beta_hat_T = NA_real_
				private$cached_values$df = NA_real_
				return(NA_real_)
			}
			private$set_fit_warm_start(attempt$fit$b, "beta", fisher = attempt$fit$fisher_information, force_pd = TRUE)
			private$cached_values$beta_hat_T = as.numeric(attempt$fit$b[j_treat])
			ssq = attempt$fit$ssq_b_j %||% attempt$fit$ssq_b_2
			private$cached_values$s_beta_hat_T = if (!is.null(ssq) && is.finite(ssq) && ssq > 0) sqrt(ssq) else NA_real_
			private$cached_values$df = NA_real_
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-4): the score randomization hook read by
		# the shared compute_score_rand_pval(). Null fit: the constrained log-binomial regression of y on [1 | X] (no
		# treatment column, the class's kernel); r_i = (y_i - mu_i) / (1 - mu_i) (C++ incidence_null_unit_scores_cpp()). A
		# unit whose null mean sits on the bound mu = 1 (necessarily y = 1) scores 1, the one-sided derivative.
		rand_score_residuals = function() count_rand_score_cached(private, "incid_log_binomial", function() incidence_rand_score_glm(private, "log")),
		# 2026-08-20 (fix_inference_hierarchy.md "Base Deletion" / per-class
		# migration ladders): see inference_incid_log_regr_private's cached_mod
		# entry (inference_incidence_logit.R) for the full explanation.
		cached_mod = NULL,
		best_X_colnames = NULL,
		logbin_X_full_cache = NULL,
		logbin_w_cache = NULL,
		logbin_X_cov_cache = NULL,
		max_abs_reasonable_coef = 25,
		is_log_binomial_fit_reasonable = function(mod, X_fit = NULL, j_treat = 2L, check_probability_boundary = TRUE){
			b = edi_reasonable_glm_coefficients(mod, j_treat, private$max_abs_reasonable_coef)
			if (is.null(b)) return(FALSE)
			# check_probability_boundary = FALSE: skip the fitted-probability-
			# exceeds-1 boundary check. Used only for the Dirichlet-weighted
			# Bayesian-bootstrap refit (compute_estimate_with_bootstrap_
			# weights() above), never for the primary fit. Under Dirichlet
			# reweighting, replicates that push a high-p0 subject's fitted
			# probability over 1 are disproportionately the EXTREME TAIL of
			# the resampling distribution -- exactly the replicates needed to
			# represent true sampling variability. Discarding them (as this
			# function used to do unconditionally) shrinks the empirical
			# bootstrap spread, producing simultaneously too-narrow CIs and
			# too-small p-values (found 2026-09-06: Bayesian-bootstrap size
			# 25-36% vs. nominal 5%, coverage 56-70% vs. nominal 95%, while
			# the ordinary nonparametric bootstrap for the same class stayed
			# near nominal). The coefficient estimate itself from a boundary-
			# hitting weighted fit is still a valid (if large) draw from the
			# resampling distribution of beta_hat_T; only fitted probabilities
			# derived from it are out of range, not the coefficient.
			if (isTRUE(check_probability_boundary)) {
				if (!is.null(X_fit)) {
					eta = tryCatch(as.numeric(as.matrix(X_fit) %*% b), error = function(e) NA_real_)
					if (any(!is.finite(eta))) return(FALSE)
					if (any(eta > 1e-6)) return(FALSE)
				} else if (!is.null(mod$mu_hat)) {
					mu = as.numeric(mod$mu_hat)
					if (any(!is.finite(mu)) || any(mu < -1e-10) || any(mu > 1 + 1e-10)) return(FALSE)
				}
			}
			TRUE
		},
		# v1.0.6-TODO-161 (2): the SE of the Wald CI / p-value of compute_asymp_*()
		# (one source of truth). DECISION-v1.1.0-TODO-311g: the inverse observed information at an interior MLE
		# (edi_binomial_class_se_observed(), set in generate_mod(); it was the IRLS expected information). The inherited
		# StandardModelCache method returned the observed information of the
		# likelihood-test spec instead (1% to 11% apart), so compute_wald_*(),
		# the Wald fallback, CI-inversion seeds and InferenceSuite's se column
		# disagreed with the default Wald interval.
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			private$cached_values$s_beta_hat_T
		},
		get_complexity_tier = function() "heavy",
		# TODO-128 (2026-10-22): jackknife and nonparametric-bootstrap workers
		# warm-start from the full-data fit (cached_mod), not from whatever
		# fit_warm_start the object holds when the worker is built. The Fisher-
		# scoring fit stops at a relative step of 1e-6 and converges only
		# linearly, so leave-one-out refits from different starts disagree by
		# ~1e-7 per fold, which the jackknife amplifies (n - 1)-fold. A
		# randomization call refits the observed statistic on this object and
		# overwrites fit_warm_start (compute_treatment_estimate_during_
		# randomization_inference() below), which made a later jackknife differ
		# by ~1e-11 from a fresh one (since v1.0.6-TODO-150 that method returns
		# compute_estimate() and no longer refits). In a fresh call cached_mod is exactly what
		# shared() stored as fit_warm_start, so fresh results are unchanged.
		# Workers whose dispatch policy is cold ignore the base warm start.
		create_bootstrap_worker_state = function(){
			worker_state = private$create_design_backed_bootstrap_worker_state()
			op = private$active_resampling_operation
			full_fit = private$cached_mod
			if ((identical(op, "jackknife") || identical(op, "non_param_boot")) &&
			    !is.null(full_fit) && length(full_fit$b) && all(is.finite(full_fit$b))) {
				worker_state$base_fit_warm_start = as.numeric(full_fit$b)
				worker_state$base_fit_warm_start_type = "beta"
				worker_state$base_fit_warm_start_fisher = full_fit$fisher_information %||% full_fit$XtWX
			}
			worker_state
		},
		# TODO-128 (2026-10-22): drop a warm start that sits on (or beyond) the
		# exp(X b) < 1 boundary of the problem being fit. The C++ Fisher-scoring
		# loop has no active-set step: from such a start the Newton step leaves
		# the feasible region, step halving shrinks it to almost nothing, and the
		# tiny accepted step passes the relative-change test, so the fit reports
		# converged = TRUE at its starting point. When the full-data fit has a
		# subject on the boundary, every warm-started leave-one-out, bootstrap
		# or Dirichlet-weighted refit therefore returned the full-data estimate
		# unchanged (jackknife SE ~9x too small, a third of Bayesian-bootstrap
		# draws exactly at beta_hat_T). An interior start is passed through
		# untouched, so fits that never reach the boundary are bit-identical.
		logbin_feasible_warm_start_args = function(X_fit, ws_args, boundary_eta = -1e-6){
			start = ws_args$warm_start_beta
			if (is.null(start) || is.null(X_fit) || length(start) != ncol(X_fit)) return(ws_args)
			eta_max = suppressWarnings(max(as.numeric(as.matrix(X_fit) %*% as.numeric(start))))
			if (is.finite(eta_max) && eta_max <= boundary_eta) return(ws_args)
			ws_args$warm_start_beta = NULL
			ws_args$warm_start_fisher_info = NULL
			ws_args
		},
		# v1.0.6-TODO-150: the randomization statistic is the cached point estimate,
		# the same quantity the reusable worker computes per draw
		# (compute_bootstrap_worker_estimate -> compute_estimate), as v1.0.6-TODO-146
		# did for InferenceIncidBinomialIdentityRiskDiff. This used to refit on every
		# call from the warm start the previous call left behind (and overwrote that
		# warm start), so the observed statistic could drift between calls and the
		# slow and reusable-worker paths used different fits.
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			self$compute_estimate(estimate_only = estimate_only)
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
		compute_gradient_confidence_interval_impl = function(alpha){
			# TODO-190 (v1.0.5): hold the inner "gradient test unavailable (NA is
			# returned)" warning until we know whether an interval is substituted;
			# if one is, that warning would be wrong and the substitution warning
			# below (which carries the same reason) replaces it.
			held = list()
			ci = withCallingHandlers(
				private$invert_gradient_ci_bisection(alpha),
				edi_lik_test_unavailable_warning = function(w){
					held[[length(held) + 1L]] <<- w
					invokeRestart("muffleWarning")
				}
			)
			release_held = function() for (w in held) warning(w)
			if (length(ci) >= 2L && all(is.finite(ci[1:2]))) { release_held(); return(ci) }

			# Log-binomial fixed-effect profiles can be infeasible on one side of
			# the treatment coefficient, and the score at a boundary null fit can be
			# undefined (edi_log_binomial_kkt_terms()). A jump from above to below
			# alpha also fails inversion if the endpoint misses the deterministic
			# crossing tolerance (v1.0.7-TODO-7). Use the finite
			# likelihood-ratio profile interval rather than returning an NA gradient
			# CI -- visibly (TODO-190): classed warning + recorded reason.
			ci_fallback = tryCatch(private$invert_lik_ratio_ci_newton(alpha), error = function(e) c(NA_real_, NA_real_))
			if (length(ci_fallback) >= 2L && all(is.finite(ci_fallback[1:2]))) {
				names(ci_fallback) = edi_ci_names(alpha)
				edi_warn_log_binomial_gradient_ci_lik_ratio_substitution_once(self, private)
				return(ci_fallback)
			}
			release_held()
			ci
		},
		simulate_under_lik_null = function(spec, delta, null_fit){
			b_null     = as.numeric(null_fit$b)
			mu         = pmin(pmax(exp(as.numeric(spec$X %*% b_null)), 0), 1)
			y_sim      = as.numeric(rbinom(length(mu), 1L, mu))
			X_fit      = spec$X
			j          = spec$j

			# Parametric bootstrap: use observed fit as anchor
			ws_args = private$get_backend_warm_start_args(ncol(X_fit))
			full_fit_b = tryCatch(
				fast_log_binomial_regression_cpp(
					X = X_fit, y = y_sim,
					warm_start_beta = ws_args$warm_start_beta,
					warm_start_fisher_info = ws_args$warm_start_fisher_info,
					smart_cold_start = private$smart_cold_start_default
				),
				error = function(e) NULL
			)
			if (!isTRUE(private$is_log_binomial_fit_reasonable(full_fit_b, X_fit, j))) return(NULL)
			list(
				full_fit = full_fit_b,
				fit_null = function(d, start = NULL){
					ws_args_null = private$get_backend_warm_start_args(ncol(X_fit))
					res = tryCatch(
						fast_log_binomial_regression_cpp(
							X = X_fit, y = y_sim,
							warm_start_beta = start %||% full_fit_b$b,
							warm_start_fisher_info = ws_args_null$warm_start_fisher_info,
							fixed_idx = j, fixed_values = d,
							smart_cold_start = TRUE
						),
						error = function(e) NULL
					)
					res = private$continue_capped_log_binomial_fit(res, X_fit, y_sim, j, d)
					if (!isTRUE(private$is_log_binomial_fit_reasonable(res, X_fit, j))) return(NULL)
					res
				},
				neg_loglik = function(fit){
					eta_f  = as.numeric(X_fit %*% as.numeric(fit$b))
					mu_fit = exp(eta_f)
					-sum(y_sim * log(pmax(mu_fit, 1e-15)) + (1 - y_sim) * log(pmax(1 - mu_fit, 1e-15)))
				}
			)
		},
		# v1.0.7-TODO-271: a null (fixed-coefficient) fit whose optimum puts rows on exp(X b) = 1 can
		# approach that face slowly and stop at the kernel's iteration cap (100) just short of the
		# optimum, reported unconverged, so the score, LR and gradient p-values were all NA (14 of 400
		# calibration replicates at n = 50, `~.`). Continue such a fit from where it stopped with a
		# larger budget: all 14 then converge (3 to 388 more iterations) to within 4.3e-6 of a
		# BOBYQA polish in negative log-likelihood. Fits that converge or fail otherwise are returned
		# unchanged, so every result that was finite before is identical.
		continue_capped_log_binomial_fit = function(res, X_fit, y, fixed_idx, fixed_values){
			if (is.null(res) || isTRUE(res$converged) || !isTRUE(res$hit_iteration_cap)) return(res)
			b = as.numeric(res$b)
			if (length(b) != ncol(X_fit) || !all(is.finite(b))) return(res)
			more = tryCatch(
				fast_log_binomial_regression_cpp(X_fit, y, maxit = 1000L, warm_start_beta = b,
					fixed_idx = fixed_idx, fixed_values = fixed_values, smart_cold_start = private$smart_cold_start_default),
				error = function(e) NULL
			)
			if (is.null(more) || !isTRUE(more$converged)) res else more
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X_fit = ctx$X
			y = as.numeric(private$y)
			j_treat = as.integer(ctx$j_treat)
			list(
				X = X_fit, y = y, j = j_treat,
				full_fit = private$cached_mod,
				fit_null = function(delta, start = NULL){
					# TODO-177 (2026-11-07): a start of the wrong length is dropped.
					if (!is.null(start) && (length(start) != ncol(X_fit) || !all(is.finite(start)))) start = NULL
					try_fit = function(beta0, fisher0) {
						res = tryCatch(
							fast_log_binomial_regression_cpp(
								X_fit, y,
								warm_start_beta = beta0,
								warm_start_fisher_info = fisher0,
								fixed_idx = j_treat, fixed_values = delta,
								smart_cold_start = private$smart_cold_start_default
							),
							error = function(e) NULL
						)
						res = private$continue_capped_log_binomial_fit(res, X_fit, y, j_treat, delta)
						if (!isTRUE(private$is_log_binomial_fit_reasonable(res, X_fit, j_treat))) NULL else res
					}
					# The original call first: identical result whenever it succeeds.
					ws_args = private$get_backend_warm_start_args(ncol(X_fit))
					res = try_fit(start %||% ws_args$warm_start_beta, ws_args$warm_start_fisher_info)
					if (!is.null(res)) {
						# TODO-181 LogBinomial leftover: where the set of rows at
						# exp(X b) = 1 changes with delta, a warm-started fit can stop
						# with a row held at the bound that the optimum frees (KKT
						# multiplier < 0; one calibration replicate: 1.6e-4 above the
						# constrained minimum). Such a fit is refitted from a cold
						# start and the lower negative log-likelihood is kept.
						kkt = edi_log_binomial_kkt_terms(X_fit, y, as.numeric(res$b), j_treat)
						if (isTRUE(kkt$not_kkt)) {
							cold = try_fit(NULL, NULL)
							if (!is.null(cold) &&
							    edi_log_binomial_neg_loglik(X_fit, y, cold$b) < edi_log_binomial_neg_loglik(X_fit, y, res$b)) res = cold
						}
						return(res)
					}
					# TODO-177: retry from the full fit with beta_T = delta and no
					# warm Fisher (a stale one can stall iteration 0), then cold.
					b_full = as.numeric(private$cached_mod$b)
					if (length(b_full) == ncol(X_fit) && all(is.finite(b_full))) {
						b_full[j_treat] = delta
						res = try_fit(b_full, NULL)
						if (!is.null(res)) return(res)
					}
					res = try_fit(NULL, NULL)
					if (!is.null(res)) return(res)
					# TODO-179 (2026-11-09): when the full-data MLE is on the
					# exp(X b) <= 1 boundary, every start above can be infeasible at a
					# delta beyond the estimate (the kernel's cold start and the full
					# fit with beta_T = delta both put treated rows at eta > 0, and the
					# kernel stops there unconverged), so the LR interval fell back to
					# the Wald interval. Last resort: the full fit with beta_T = delta
					# and the intercept lowered until every eta <= -0.05 (strictly
					# feasible). Only reached when every earlier start failed.
					j_int = match("(Intercept)", colnames(X_fit))
					if (!is.na(j_int) && j_int != j_treat && length(b_full) == ncol(X_fit) && all(is.finite(b_full))) {
						eta_max = max(as.numeric(X_fit %*% b_full))
						if (is.finite(eta_max)) {
							b_full[j_int] = b_full[j_int] - max(0, eta_max + 0.05)
							res = try_fit(b_full, NULL)
						}
					}
					res
				},
				extract_start = function(fit){
					as.numeric(fit$b)
				},
				# TODO-181 LogBinomial leftover: at a null fit on (or within the
				# finite-difference stencil's reach of) the exp(X b) <= 1 boundary,
				# the score and information come from edi_log_binomial_kkt_terms();
				# every other fit keeps the finite-difference values unchanged.
				score = function(fit){
					edi_log_binomial_lik_test_score(X_fit, y, as.numeric(fit$b), j_treat, private)
				},
				observed_information = function(fit){
					edi_log_binomial_lik_test_information(X_fit, y, as.numeric(fit$b), j_treat)
				},
				# DECISION-v1.1.0-TODO-311b: the expected (Fisher) information X'WX, W = mu / (1 - mu),
				# on an interior null fit; the Kuhn-Tucker information at a boundary fit (as for the
				# observed information). The score test and score CI use it by default ("auto" ->
				# "fisher", supports_fisher_information()); Wald SEs are unchanged.
				fisher_information = function(fit){
					edi_log_binomial_lik_test_fisher_information(X_fit, y, as.numeric(fit$b), j_treat)
				},
				information = function(fit){
					edi_log_binomial_lik_test_information(X_fit, y, as.numeric(fit$b), j_treat)
				},
				neg_loglik = function(fit){
					eta = as.numeric(X_fit %*% as.numeric(fit$b))
					mu = exp(eta)
					-sum(y * log(pmax(mu, 1e-15)) + (1 - y) * log(pmax(1 - mu, 1e-15)))
				}
			)
		},
		# v1.1.0-TODO-294 TODO-4: the fit behind edi_wald(se = <"classical", HC, CR>): its C++ sandwich_parts and the
		# treatment column, for the C++ sandwich engine (edi_unified_wald_glm_sandwich_fit(), helper_robust_sandwich.R).
		# DECISION-v1.1.0-TODO-311f (a): "classical" is summary(glm())'s inverse expected information (the fit's
		# dispersion-1 bread X'WX), not the class SE (the observed information since DECISION-v1.1.0-TODO-311g).
		# At a boundary MLE every type is NA, as the class's own Wald
		# (edi_log_binomial_wald_unavailable_at_boundary(), TODO-179).
		wald_glm_parts = function(){
			private$shared(estimate_only = FALSE)
			n_on = private$cached_values$logbin_mle_n_on_boundary
			if (length(n_on) == 1L && !is.na(n_on) && n_on > 0L) return(list(na_reason = "wald_mle_on_parameter_space_boundary"))
			edi_wald_glm_parts_from_mod(private, private$cached_mod)
		},
		generate_mod = function(estimate_only = FALSE){
			# v1.0.7-TODO-145: an arm with no events has an infinite log-risk-ratio
			# MLE (the fit already failed there); name that reason, which the shared
			# model cache records and warns about once.
			y_obs = private$y; w_obs = private$w
			if (any(w_obs == 1) && any(w_obs == 0) &&
					(!any(y_obs[w_obs == 1] == 1, na.rm = TRUE) || !any(y_obs[w_obs == 0] == 1, na.rm = TRUE))) {
				private$cached_values$generate_mod_nonestimable_reason = "log_binomial_arm_without_events"
				private$cached_values$likelihood_test_context = NULL
				private$cached_values$logbin_mle_n_on_boundary = NULL
				return(NULL)
			}
			X_data = private$get_X()
			if (is.null(private$logbin_X_full_cache) ||
					!identical(private$w, private$logbin_w_cache) ||
					!identical(X_data, private$logbin_X_cov_cache)) {
				private$logbin_X_full_cache = if (is.null(X_data) || ncol(X_data) == 0) {
					cbind(`(Intercept)` = 1, treatment = private$w)
				} else {
					cbind(`(Intercept)` = 1, treatment = private$w, X_data)
				}
				private$logbin_w_cache = private$w
				private$logbin_X_cov_cache = X_data
			}
			X_full = private$logbin_X_full_cache

			if (!private$harden) {
				ws_args = private$logbin_feasible_warm_start_args(X_full, private$get_backend_warm_start_args(ncol(X_full)))
				if (estimate_only) {
					res = tryCatch(
						fast_log_binomial_regression_cpp(
							X_full, private$y,
							warm_start_beta = ws_args$warm_start_beta,
							warm_start_fisher_info = ws_args$warm_start_fisher_info,
							smart_cold_start = private$smart_cold_start_default,
							estimate_only = TRUE
						),
						error = function(e) NULL
					)
					if (is.null(res)) return(NULL)
					res$beta_hat_T = as.numeric(res$b[2L])
					res$ssq_b_j = NA_real_
					res$ssq_b_2 = NA_real_
				} else {
					res = tryCatch(
						fast_log_binomial_regression_with_var_cpp(
							X_full, private$y, j = 2L,
							warm_start_beta = ws_args$warm_start_beta,
							warm_start_fisher_info = ws_args$warm_start_fisher_info,
							smart_cold_start = private$smart_cold_start_default
						),
						error = function(e) NULL
					)
					if (is.null(res)) return(NULL)
					res$j_treat = 2L
					res$beta_hat_T = as.numeric(res$b[2L])
					res$ssq_b_2 = res$ssq_b_j
				}
				if (!isTRUE(private$is_log_binomial_fit_reasonable(res, X_full, 2L))) {
					private$cache_nonestimable_estimate("log_binomial_fit_unavailable")
					private$cached_values$likelihood_test_context = NULL
					private$cached_values$logbin_mle_n_on_boundary = NULL
					return(NULL)
				}
				private$best_X_colnames = setdiff(colnames(X_full), c("(Intercept)", "treatment"))
				private$cached_values$likelihood_test_context = list(
					X = X_full,
					j_treat = 2L,
					full_neg_loglik = res$neg_ll
				)
				# TODO-179: the Wald p-value / CI read this (NA at a boundary MLE)
				private$cached_values$logbin_mle_n_on_boundary = edi_binomial_mle_n_on_boundary(X_full, res$b, "log")
				edi_warn_binomial_mle_boundary_once(self, private, X_full, res$b, "log") # TODO-128: warning only, no numeric change
				if (!estimate_only) res = edi_binomial_class_se_observed(res, X_full, private$y, 2L, "log") # DECISION-v1.1.0-TODO-311g
				return(res)
			}

			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = 2L, # intercept and treatment
				fit_fun = function(X_fit, keep){
					j_treat = which(keep == 2L)
					ws_args = private$logbin_feasible_warm_start_args(X_fit, private$get_backend_warm_start_args(ncol(X_fit)))
					if (estimate_only) {
						res = tryCatch(
							fast_log_binomial_regression_cpp(
								X = X_fit, y = private$y,
								warm_start_beta = ws_args$warm_start_beta,
								warm_start_fisher_info = ws_args$warm_start_fisher_info,
								smart_cold_start = private$smart_cold_start_default
							),
							error = function(e) NULL
						)
						if (is.null(res)) return(NULL)
						list(b = res$b, beta_hat_T = as.numeric(res$b[j_treat]), ssq_b_j = NA_real_, j_treat = j_treat, fisher_information = res$fisher_information, neg_ll = res$neg_ll, converged = res$converged, mu_hat = res$mu_hat)
					} else {
						res = tryCatch(
							fast_log_binomial_regression_with_var_cpp(
								X = X_fit, y = private$y, j = j_treat,
								warm_start_beta = ws_args$warm_start_beta,
								warm_start_fisher_info = ws_args$warm_start_fisher_info,
								smart_cold_start = private$smart_cold_start_default
							),
							error = function(e) NULL
						)
						if (is.null(res)) return(NULL)
						res$j_treat = j_treat
						res$beta_hat_T = as.numeric(res$b[j_treat])
						res$ssq_b_2 = res$ssq_b_j
						res
					}
				},

				fit_ok = function(mod, X_fit, keep){
					j_treat = mod$j_treat
					if (!isTRUE(private$is_log_binomial_fit_reasonable(mod, X_fit, j_treat))) return(FALSE)
					if (estimate_only) return(TRUE)
					is.finite(mod$ssq_b_j %||% mod$ssq_b_2)
				}
			)
			# Keep a reasonable boundary point estimate even if variance is unavailable.
			if (!isTRUE(private$is_log_binomial_fit_reasonable(attempt$fit, attempt$X, attempt$fit$j_treat %||% match(2L, attempt$keep)))) {
				private$cache_nonestimable_estimate("log_binomial_fit_unavailable")
				private$cached_values$likelihood_test_context = NULL
				private$cached_values$logbin_mle_n_on_boundary = NULL
				return(NULL)
			}
			if (!is.null(attempt$fit)){
				private$best_X_colnames = setdiff(colnames(attempt$X), c("(Intercept)", "treatment"))
				private$cached_values$likelihood_test_context = list(
					X = attempt$X,
					j_treat = attempt$fit$j_treat,
					full_neg_loglik = attempt$fit$neg_ll
				)
				# TODO-179: the Wald p-value / CI read this (NA at a boundary MLE)
				private$cached_values$logbin_mle_n_on_boundary = edi_binomial_mle_n_on_boundary(attempt$X, attempt$fit$b, "log")
				edi_warn_binomial_mle_boundary_once(self, private, attempt$X, attempt$fit$b, "log") # TODO-128: warning only, no numeric change
				# DECISION-v1.1.0-TODO-311g: the class SE from the observed information at an interior MLE
				if (!estimate_only) attempt$fit = edi_binomial_class_se_observed(attempt$fit, attempt$X, private$y, attempt$fit$j_treat, "log")
			} else {
				private$cached_values$likelihood_test_context = NULL
				private$cached_values$logbin_mle_n_on_boundary = NULL
			}
			attempt$fit
		},
		build_design_matrix = function(){
			X_data = private$get_X()
			if (is.null(X_data) || ncol(X_data) == 0) {
				cbind(`(Intercept)` = 1, treatment = private$w)
			} else {
				cbind(`(Intercept)` = 1, treatment = private$w, X_data)
			}
		},
		# @description Asymptotic confidence interval for \eqn{\beta_T} under the
		#   current testing type. For \code{testing_type = "wald"} this is the Wald
		#   interval, EXCEPT when the full-data MLE is on the boundary of the
		#   parameter space (some fitted probability \eqn{\exp(X\hat\beta) = 1}):
		#   the inverse Fisher information is then too small and the interval too
		#   narrow, so \code{NA} bounds are returned with a classed warning
		#   \code{edi_wald_mle_boundary_unavailable} pointing to the
		#   likelihood-ratio interval. Other testing types are
		#   unchanged.
		# @param alpha Two-sided miscoverage rate; the returned interval targets
		#   \code{1 - alpha} coverage.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (edi_call_testing_type(private) == "wald") {
				if (edi_log_binomial_wald_unavailable_at_boundary(self, private)) return(edi_log_binomial_na_ci(alpha))
				private$shared(estimate_only = FALSE)
				if (is.finite(private$cached_values$s_beta_hat_T %||% NA_real_)) {
					return(private$compute_z_or_t_ci_from_s_and_df(alpha))
				}
			}
			# Same dispatch as StandardModelCache's compute_asymp_confidence_interval().
			edi_likelihood_asymp_ci(private, alpha, private$compute_wald_confidence_interval_impl(alpha), unsupported = NULL)
		},
		# @description Asymptotic two-sided p-value for \eqn{H_0: \beta_T =
		#   \delta} under the current testing type. For \code{testing_type =
		#   "wald"} this is \code{NA} (with the
		#   \code{edi_wald_mle_boundary_unavailable} warning) when the full-data MLE
		#   is on the \eqn{\exp(X\beta) \le 1} boundary; see
		#   \code{compute_asymp_confidence_interval()}.
		# @param delta Null value of \eqn{\beta_T} (log risk ratio). Default 0.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (edi_call_testing_type(private) == "wald") {
				if (edi_log_binomial_wald_unavailable_at_boundary(self, private)) return(NA_real_)
				private$shared(estimate_only = FALSE)
				if (is.finite(private$cached_values$s_beta_hat_T %||% NA_real_)) {
					return(private$compute_z_or_t_two_sided_pval_from_s_and_df(delta))
				}
			}
			edi_likelihood_asymp_pval(private, delta, private$compute_wald_two_sided_pval_impl(delta), unsupported = NULL)
		},
		# @description Wald confidence interval for \eqn{\beta_T}; \code{NA}
		#   bounds (with the \code{edi_wald_mle_boundary_unavailable} warning)
		#   when the full-data MLE is on the \eqn{\exp(X\beta) \le 1} boundary.
		#   Use \code{compute_lik_ratio_confidence_interval()} there.
		# @param alpha Two-sided miscoverage rate; the returned interval targets
		#   \code{1 - alpha} coverage.
		# @template return-asymp-confidence-interval
		compute_wald_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_confidence_interval")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			if (edi_log_binomial_wald_unavailable_at_boundary(self, private)) return(edi_log_binomial_na_ci(alpha))
			private$compute_wald_confidence_interval_impl(alpha)
		},
		# @description Wald two-sided p-value for \eqn{H_0: \beta_T = \delta};
		#   \code{NA} (with the \code{edi_wald_mle_boundary_unavailable} warning)
		#   when the full-data MLE is on the \eqn{\exp(X\beta) \le 1} boundary.
		# @param delta Null value of \eqn{\beta_T} (log risk ratio). Default 0.
		# @template return-asymp-two-sided-pval
		compute_wald_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_two_sided_pval")
			if (edi_log_binomial_wald_unavailable_at_boundary(self, private)) return(NA_real_)
			private$compute_wald_two_sided_pval_impl(delta)
		},
		# @description Score confidence interval for \eqn{\beta_T} by test inversion
		#   of the score test (find the set of \code{delta} not rejected at level
		#   \code{alpha}); see \code{\link[EDI:InferenceAsympLik]{InferenceAsympLik}}
		#   for the shared inversion contract. If the underlying root-finding
		#   fails or degenerates, returns \code{NA} bounds and records a score
		#   procedure failure; the Wald estimate, standard error and
		#   \code{is_nonestimable()} are kept (unless the Wald fit itself is
		#   unusable).
		# @param alpha Two-sided miscoverage rate; the returned interval targets
		#   \code{1 - alpha} coverage.
		# @return A numeric vector of length 2, the lower and upper bounds of the score-test
		#   \eqn{1 - \alpha} confidence interval for the log risk ratio. When the interval cannot be
		#   computed both bounds are \code{NA_real_}, still named by percentile (\code{"2.5\%"} and \code{"97.5\%"} at \code{alpha = 0.05}), and the failure is recorded.
		compute_score_confidence_interval_private = function(alpha = 0.05){
			# 2026-08-20 (fix_inference_hierarchy.md "Base Deletion" / per-class
			# migration ladders): was `super$compute_score_confidence_interval_private(...)`,
			# relying on classic R6 inheritance reaching InferenceAsympLik's real
			# implementation. Composed classes have no such `super$` chain --
			# calling the same private impl InferenceAsympLik's own public method
			# delegates to directly (see that file's compute_score_confidence_
			# interval) is the behavior-preserving replacement; same fix shape as
			# the identical StandardModelCacheSource super$ breakage documented in
			# inference_all_abstract_asymp_lik_std_mod_cache.R.
			ci = tryCatch(
				private$compute_score_confidence_interval_impl(alpha),
				error = function(e){
					msg = if (length(e$message) == 0L) "" else e$message
					if (grepl("'names' attribute", msg, fixed = TRUE) ||
					    grepl("must be the same length as the vector", msg, fixed = TRUE)) {
						edi_record_procedure_failure(self, private, "score_confidence_interval_unavailable", stage = "se") # TODO-116 (2026-10-22)
						return(edi_na_ci(alpha))
					}
					stop(e)
				}
			)
			if (length(ci) < 2L || !all(is.finite(ci[1:2]))) {
				edi_record_procedure_failure(self, private, "score_confidence_interval_unavailable", stage = "se") # TODO-116 (2026-10-22)
				return(edi_na_ci(alpha))
			}
			ci
		},
		# @description Gradient confidence interval for \eqn{\beta_T} by test
		#   inversion of the gradient test; see
		#   \code{\link[EDI:InferenceAsympLik]{InferenceAsympLik}} for the shared
		#   inversion contract. If gradient inversion gives no usable interval
		#   (e.g. the gradient test is undefined at a null fit on the
		#   \eqn{\exp(X\beta) \le 1} boundary), the likelihood-ratio interval is
		#   returned instead, with a warning of class
		#   \code{edi_lik_ci_lik_ratio_fallback}. If that also fails or
		#   degenerates, returns \code{NA} bounds and records a gradient procedure
		#   failure; the Wald estimate, standard error and \code{is_nonestimable()}
		#   are kept (unless the Wald fit itself is unusable).
		# @param alpha Two-sided miscoverage rate; the returned interval targets
		#   \code{1 - alpha} coverage.
		# @return A numeric vector of length 2, the lower and upper bounds of the gradient-test
		#   \eqn{1 - \alpha} confidence interval for the log risk ratio. When the interval cannot be
		#   computed both bounds are \code{NA_real_}, still named by percentile (\code{"2.5\%"} and \code{"97.5\%"} at \code{alpha = 0.05}), and the failure is recorded.
		compute_gradient_confidence_interval_private = function(alpha = 0.05){
			# See compute_score_confidence_interval()'s comment above -- same
			# super$ fix, same reason.
			ci = tryCatch(
				private$compute_gradient_confidence_interval_impl(alpha),
				error = function(e){
					msg = if (length(e$message) == 0L) "" else e$message
					if (grepl("'names' attribute", msg, fixed = TRUE) ||
					    grepl("must be the same length as the vector", msg, fixed = TRUE)) {
						edi_record_procedure_failure(self, private, "gradient_confidence_interval_unavailable", stage = "se") # TODO-116 (2026-10-22)
						return(edi_na_ci(alpha))
					}
					stop(e)
				}
			)
			if (length(ci) < 2L || !all(is.finite(ci[1:2]))) {
				edi_record_procedure_failure(self, private, "gradient_confidence_interval_unavailable", stage = "se") # TODO-116 (2026-10-22)
				return(edi_na_ci(alpha))
			}
			ci
		}
	)
)

#' Log-Binomial Regression Inference for Incidence Responses
#'
#' Fits a binomial regression with the \strong{log} link for binary
#' (incidence) responses: \eqn{\log P(Y_i = 1) = \beta_0 + \beta_T W_i +
#' X_i^\top \gamma}, where \eqn{W_i} is the treatment indicator and \eqn{X_i}
#' are optional recorded covariates, by maximum likelihood
#' (\code{\link{fast_log_binomial_regression_cpp}}/
#' \code{\link{fast_log_binomial_regression_weighted_cpp}}). \eqn{\hat\beta_T}
#' is a \strong{log risk ratio}: \eqn{\exp(\hat\beta_T)} is the estimated
#' treatment risk ratio (relative risk) directly, unlike the log-odds-ratio
#' from \code{\link[EDI:InferenceIncidLogRegr]{InferenceIncidLogRegr}}'s logit
#' link. \code{likelihood_tier = "full"}: Wald, score, gradient, and
#' likelihood-ratio tests are all available when the model converges, plus
#' parametric-likelihood-bootstrap calibration of the likelihood-ratio test.
#' The estimate, confidence interval and \code{delta} use the log risk-ratio
#' scale (\code{delta = 0} is no effect). For a standardized risk ratio reported
#' on the ratio scale (\code{delta = 1} is no effect), see
#' \code{\link[EDI:InferenceIncidGCompRiskRatio]{InferenceIncidGCompRiskRatio}}.
#' Because the log link does not constrain fitted probabilities to
#' \eqn{[0,1]} (only to \eqn{[0,\infty)}), fits are hardened by QR
#' column-dropping and a coefficient-magnitude cap
#' (\code{max_abs_reasonable_coef}) and rejected as nonestimable when the fit
#' is implausible — the same practical limitation as the identity-link
#' sibling \code{\link[EDI:InferenceIncidBinomialIdentityRiskDiff]{
#' InferenceIncidBinomialIdentityRiskDiff}}, here applying to the upper rather
#' than both tails of the probability scale. When the full-data MLE is on
#' that boundary (some fitted probability equal to 1), the object warns once
#' (\code{edi_binomial_mle_boundary_warning}) that score standard errors and
#' intervals may be unreliable. Validity requires the multiplicative
#' log-linear risk model to be correctly specified over the covariate range
#' observed.
#'
#' \strong{Wald standard error.} The Wald standard error is the inverse of the
#' observed information at the maximum-likelihood estimate (the negative
#' Hessian of the log-likelihood), as for the package's other likelihood
#' classes; \code{edi_wald(information = "fisher")} gives the expected (Fisher)
#' information \eqn{X^\top W X},
#' \eqn{W = \mathrm{diag}\{\hat\mu_i / (1 - \hat\mu_i)\}}, which
#' \code{glm()} reports. That standard error is what
#' \code{edi_wald(se = "class_default")} uses, and an explicit
#' \code{information} selects its information matrix. By default
#' (\code{edi_wald()}, \code{se = "auto"}) the Wald p-value and interval
#' use a robust sandwich standard error instead: \code{"HC2"} with the normal
#' reference, or \code{"CR2b"} with the Bell-McCaffrey t reference on
#' cluster-randomized and matched-pair designs (see \code{\link{edi_wald}()}).
#' The \code{se} column of \code{InferenceSuite} is the standard error of the
#' requested procedure.
#'
#' \strong{Wald at a boundary MLE.} When the full-data MLE has a subject at
#' fitted probability \eqn{\exp(X\hat\beta) = 1} (a linear predictor within
#' \eqn{10^{-6}} of 0), the Wald p-value and Wald confidence interval
#' (\code{compute_pval()} /
#' \code{compute_ci()} with \code{procedure = edi_wald()})
#' are \code{NA}. There the weight of
#' the boundary subject is unbounded and the inverse Fisher information treats
#' that direction as known, so the Wald standard error is too small (null
#' simulations with five covariates: Wald size about 0.17 in boundary fits and
#' 0.05 in interior ones; \code{glm(family = binomial(link = "log"))} behaves
#' the same). Every call that returns that NA warns once (\code{edi_wald_mle_boundary_unavailable},
#' fields \code{testing_type}, \code{substitute = "lik_ratio"}, \code{reason},
#' \code{n_on_boundary}) and points to the likelihood-ratio test and interval
#' (\code{procedure = edi_asymp(test = "lik_ratio")}). The estimate, its standard error and
#' \code{is_nonestimable()} are unchanged, and the reason is recorded under
#' \code{"wald"} in the object's procedure-failure reasons. Boundary MLEs are
#' common with several covariates at small n (most \code{~ .} fits with five
#' covariates at n = 50). With \code{~ 1} the only boundary MLE is an arm in
#' which every subject has the event, which is already non-estimable.
#' The likelihood intervals' root search (score, gradient, likelihood-ratio
#' and Bartlett-corrected likelihood-ratio) starts from the Wald bounds; if it
#' fails at a boundary MLE, the interval is \code{NA} (reason
#' \code{"<test>_ci_inversion_failed_at_boundary_mle"}, e.g.
#' \code{"lik_ratio_ci_inversion_failed_at_boundary_mle"}, recorded under the
#' test's name) with a warning of class
#' \code{edi_lik_ci_wald_fallback_withheld} pointing to the parametric-bootstrap
#' interval (\code{compute_ci(procedure = edi_param_bootstrap())}), not the Wald
#' interval it falls back to on an interior fit. In a null study that fallback
#' was returned in 64 of 321 boundary fits at n = 50.
#'
#' \strong{Small samples.} With unequal allocation (\code{prob_T = 0.2}, about
#' 10 treated subjects at n = 50) and covariate adjustment, the score test
#' rejected a true null 14\% of the time at a nominal 5\% level (intervals
#' covered 87.7\%), the Wald test 7.5\%, and the likelihood-ratio and gradient
#' tests 5.8\% and 5.5\%; treatment-only, every test was at or below 6.8\%. The
#' excess is expected to shrink as n grows. With so few subjects in one arm, use
#' a larger or more balanced sample, or a randomization test. Source: the first
#' calibration campaign (2026-11-09-8c32d060; provisional, 1000 screening
#' replicates per cell, Monte Carlo standard error about 0.007; measured at n =
#' 50 only), \url{https://github.com/kapelner/EDI/tree/calibration-results}.
#'
#' \strong{Dropped covariates.} When the fit with all covariates fails or does not
#' pass the fit checks and the hardened refit drops covariates to get a usable
#' fit, the class raises one warning of class
#' \code{edi_covariate_dropped_warning} per object (silent inside resampling)
#' naming the dropped columns and the reason; the reported results are for the
#' reduced model. Columns dropped only for linear dependence are not warned
#' about.
#'
#' @references McCullagh, P., and Nelder, J. A. (1989). \emph{Generalized
#'   Linear Models} (2nd ed.). Chapman and Hall/CRC, for the binomial GLM
#'   family and log-link relative-risk parameterization.
#'
#' @seealso \code{\link[EDI:InferenceIncidLogRegr]{InferenceIncidLogRegr}}
#'   (logit link, log-odds-ratio estimand),
#'   \code{\link[EDI:InferenceIncidBinomialIdentityRiskDiff]{
#'   InferenceIncidBinomialIdentityRiskDiff}} (identity link, risk-difference
#'   estimand) for alternative link/estimand choices on the same response
#'   type. Comparable Python API:
#'   \href{https://www.statsmodels.org/stable/glm.html}{statsmodels GLM}
#'   (\code{family=Binomial(link=log())}). See also:
#'   \href{https://en.wikipedia.org/wiki/Generalized_linear_model}{Generalized
#'   linear model} (Wikipedia).
#'
#' @examples
#' \donttest{
#' # a low event rate and n = 100 keep the log-binomial fit off the
#' # exp(Xb) = 1 boundary
#' set.seed(1)
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 100, response_type = 'incidence')
#' for (i in 1:100) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rbinom(100, 1, 0.2))
#' inf = InferenceIncidLogBinomial$new(seq_des)
#' inf$compute_estimate()
#' }
#' @inheritSection InferenceContinOLS Blocking designs
#' @section Subsampling and m-out-of-n:
#' At the default size \eqn{b = m = \lfloor n^{0.7} \rfloor} a draw can be
#' \emph{degenerate}: a treatment arm with no events (such fits already fail and return \code{NA}). Its log risk ratio then sits where the fitter stopped (about \eqn{\pm 20}),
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
#' after): Wald 0.043; subsampling 0.025 to 0.020, m-out-of-n 0.015 to 0.020. The ordinary bootstrap is the better resampling method for this estimand.
#' @eval rd_small_sample_section("InferenceIncidLogBinomial")
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged); p-values at \code{delta = 0} only, so
#' \code{delta != 0} and transformed responses are refused.
#' Here \eqn{r_i = (y_i - \hat\mu_i) / (1 - \hat\mu_i)} at the constrained
#' log-binomial fit of \eqn{Y} on the intercept and covariates (the class's
#' kernel). A null fit on the boundary \eqn{\hat\mu_i = 1} (only for
#' \eqn{y_i = 1}) gives that unit the one-sided derivative 1; the test stays
#' exact. If the constrained null fit fails the p-value is \code{NA} with a
#' warning.
#' Under separation (the treatment's maximum-likelihood estimate does not
#' exist) the null fit still exists, so this p-value stays finite where the
#' refit statistic is \code{NA}. Units the null fit separates (fitted mean
#' numerically equal to \eqn{y}) score 0; if every unit is separated the
#' p-value is 1.
#' @export
InferenceIncidLogBinomial = define_inference_class(
	classname = "InferenceIncidLogBinomial",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"IncidenceLogBinomialLikelihood"
	),
	metadata = list(likelihood_tier = "full"),
	overrides = list(
		public = c(
			"compute_estimate", 
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_two_sided_pval_private",
			"check_testing_type_private",
			"compute_gradient_confidence_interval_private",
			"compute_rand_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"get_supported_testing_types_private",
			"compute_score_confidence_interval_private",
			"compute_wald_confidence_interval_private",
			"compute_wald_two_sided_pval_private",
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
			"get_complexity_tier", "compute_gradient_confidence_interval_impl"
		)
	),
	public = list(
	),
	private = list(
		# DECISION-v1.1.0-TODO-311b: the score test's "auto" information is the expected (Fisher)
		# information (get_likelihood_test_spec()$fisher_information); Wald SEs are unchanged. Offered
		# through the registry's provenance (v1.1.0-TODO-313), not a supports_fisher_information() override.
		# DECISION-v1.0.7-TODO-7a (b) (v1.0.7-TODO-7 part (b); hc_sandwich_standard_errors_all_classes.md TODO-26): read by
		# finalize_inverted_ci() (inference_ext_ci_inversion.R) when a likelihood interval's root search fails. The LR
		# search keeps its Wald seeds, but at a boundary MLE (cached_values$logbin_mle_n_on_boundary, the
		# edi_binomial_mle_n_on_boundary() rule of the Wald NA and DECISION-v1.1.0-TODO-294l) the LR interval is NA
		# instead of the warned Wald fallback: reason "<test>_ci_inversion_failed_at_boundary_mle" in
		# procedure_failure_reason[["<test>"]] and a warning pointing to the parametric-bootstrap LR. Since
		# DECISION-v1.1.0-TODO-294s this covers every inverted likelihood interval (score, gradient, LR, Bartlett LR).
		# Interior fits keep the fallback.
		inverted_ci_wald_fallback_withheld = function(testing_type, bad_reason){
			edi_log_binomial_lr_ci_wald_fallback_withheld(self, private, testing_type, bad_reason)
		},
		compute_rand_two_sided_pval_private = InferenceRandCI$private_methods$compute_rand_two_sided_pval_private
	)
)


#' @R6method InferenceIncidLogBinomial$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL


# TODO-181 LogBinomial leftover (v1.0.5): score and information for the score /
# gradient tests at a null-restricted fit on the exp(X b) <= 1 boundary.
#
# Only y = 1 rows can sit at mu = 1 (a y = 0 row there has log-likelihood
# -Inf). Their contribution y * eta is linear, so the analytic score
# X'(y - (1 - y) mu / (1 - mu)) and observed information
# X' diag((1 - y) mu / (1 - mu)^2) X are finite; the finite-difference ones
# (h = 1e-6 / 1e-4) step past the kernel's -1e-8 barrier for any row with
# eta >= -1e-4 and return -Inf / NaN.
#
# At a boundary point the nuisance score is not zero: it is the Kuhn-Tucker
# multiplier, s_n = X_{A,n}' lambda, lambda >= 0, over the binding rows A.
# lambda is fitted by nonnegative least squares over the rows within 1e-4 of
# the bound; rows with lambda > 0 are A. With A empty the point is interior
# and the analytic values are used as they are. Otherwise the score is the
# Lagrangian score g = s - X_A' lambda (nuisance part 0; tested part = the
# derivative of the profile log-likelihood, by the envelope theorem), and the
# information carries the face-restricted efficient information
# f = 1 / (c' (B' I B)^{-1} c) (B a basis of {d : X_A d = 0}, c = B' e_j) in
# the tested position with no cross terms. The generic
# score_j^2 / (I_jj - I_jn I_nn^{-1} I_nj) is then the Rao score test of the
# model with the binding constraints held as equalities, which equals the
# profile score test l_p'(delta)^2 / (-l_p''(delta)) (the interior statistic's
# continuous extension), and the gradient statistic g_j (beta_hat_j - delta)
# equals g' (beta_hat - beta_tilde). Returns NULL for a fit with no row within
# 1e-4 of the bound: the caller keeps the finite-difference values.
edi_log_binomial_kkt_terms = function(X, y, b, j){
	eta = as.numeric(X %*% b)
	if (any(!is.finite(eta))) return(NULL)
	C = which(eta >= -1e-4)
	if (!length(C)) return(NULL)
	undefined = function(why) list(reason = paste0(
		"the null-restricted MLE is on the boundary of the parameter space (fitted probability exp(X b) = 1) and ",
		why, "; the score and gradient tests are not computed there (the likelihood-ratio test is)"))
	eta0 = pmin(eta, 0)
	mu = exp(eta0)
	one_minus = -expm1(eta0)
	y0 = y < 0.5
	if (any(y0 & one_minus <= 0)) return(undefined("a subject with y = 0 is on it (log-likelihood -Inf)"))
	s = as.numeric(crossprod(X, ifelse(y0, -mu / one_minus, 1)))
	I = unname(crossprod(X, X * ifelse(y0, mu / one_minus^2, 0)))
	# constraint eta_i <= 0: outward normal +x_i
	edi_binomial_bound_kkt_core(X, b, j, s, I, C, rep(1, length(C)), undefined)
}

# Lawson-Hanson nonnegative least squares: argmin_{x >= 0} |M x - target|
# (v1.0.7-TODO-4; same algorithm as edi_binary_data_separated()). Returns NULL
# when the inputs are not finite.
edi_nnls_lawson_hanson = function(M, target, tol = 1e-10){
	M = as.matrix(M)
	if (any(!is.finite(M)) || any(!is.finite(target))) return(NULL)
	m = ncol(M)
	x = numeric(m)
	if (!m) return(x)
	scale_tol = tol * max(1, sqrt(sum(target^2))) * max(1, sqrt(max(colSums(M^2))))
	maxit = 3L * (m + nrow(M)) + 30L
	passive = logical(m)
	grad = drop(crossprod(M, target))
	it = 0L
	while (any(!passive & grad > scale_tol) && it < maxit) {
		it = it + 1L
		passive[which.max(ifelse(passive, -Inf, grad))] = TRUE
		repeat {
			it = it + 1L
			z = numeric(m)
			cf = edi_lm_fit(M[, passive, drop = FALSE], target)$coefficients
			cf[is.na(cf)] = 0
			z[passive] = cf
			if (all(z[passive] > 0) || it >= maxit) break
			q = passive & z <= 0
			alpha = min(x[q] / (x[q] - z[q]))
			x = x + alpha * (z - x)
			passive = passive & x > 1e-15
			x[!passive] = 0
			if (!any(passive)) break
		}
		x = pmax(z, 0)
		grad = drop(crossprod(M, target - M %*% x))
	}
	x
}

# Native replacement for MASS::Null(M) (v1.2.0 work): an orthonormal basis, n x (n - rank), of the orthogonal
# complement of the column space of the n x p matrix M, from R's dqrdc2 QR (tol 1e-7) as MASS::Null computes it.
# Rank-0 M gives the n x n identity (MASS::Null returns only ncol(M) of its columns). Non-finite M is an error.
# Internal; the numerics are in edi_null_space_cpp() (src/fast_ols.cpp).
edi_null_space = function(M){
	if (!is.matrix(M)) M = as.matrix(M)
	if (!is.numeric(M)) stop("edi_null_space: M must be a numeric matrix")
	storage.mode(M) = "double"
	edi_null_space_cpp(M)
}

# Shared by InferenceIncidLogBinomial and InferenceIncidBinomialIdentityRiskDiff
# (TODO-181 leftover, v1.0.5). Given the analytic score s and information I at
# b, the candidate rows C near a bound and the sign of each row's outward
# constraint normal (g_i(b) = sgn_i x_i' b - const <= 0), returns the
# Lagrangian score and face-restricted information described above, the
# plain analytic s / I when no candidate row binds, or list(reason = ...)
# (with not_kkt = TRUE when b is not a Kuhn-Tucker point).
edi_binomial_bound_kkt_core = function(X, b, j, s, I, C, sgn, undefined){
	nj = setdiff(seq_along(b), j)
	S = X[C, , drop = FALSE] * sgn
	# nonnegative least squares s_n ~ S_{C,n}' lambda over the candidate rows.
	# v1.0.7-TODO-4: Lawson-Hanson replaces a loop that solved for every kept
	# row at once and dropped the negative ones. At a degenerate vertex the
	# candidate rows are linearly dependent (calibration rep 30 @ prob_T 0.2,
	# n = 50, `~.`: four treated x2 = 1, y = 1 rows on the bound, rank 2), the
	# multipliers are not unique and that loop either failed (qr.solve) or
	# dropped the rows the certificate needs. Any nonnegative lambda is a valid
	# certificate; the binding face Null(S_A) is spanned the same way.
	lambda_all = edi_nnls_lawson_hanson(t(S[, nj, drop = FALSE]), s[nj])
	if (is.null(lambda_all)) return(undefined("its Kuhn-Tucker multipliers are not identified"))
	tol = 1e-8 * max(1, abs(s))
	keep = which(lambda_all > tol)
	lambda = lambda_all[keep]
	A = if (length(lambda)) keep else integer(0)
	if (!length(A)) return(list(score = s, info = I, boundary = FALSE))
	SA = S[A, , drop = FALSE]
	resid = s[nj] - as.numeric(crossprod(SA[, nj, drop = FALSE], lambda))
	if (sqrt(sum(resid^2)) > 1e-3 * (1 + sqrt(sum(s[nj]^2)))) return(c(undefined("it is not a Kuhn-Tucker point"), list(not_kkt = TRUE)))
	g = s - as.numeric(crossprod(SA, lambda))
	g[nj] = 0
	# Orthonormal basis of the binding face Null(S_A) (complement of the column space of t(SA)); native port of
	# MASS::Null in src/fast_ols.cpp (v1.2.0 work: no MASS::Null in package code). Only the subspace matters here:
	# f = 1 / (cc' (B' I B)^{-1} cc) with cc = B[j, ] is unchanged by B -> B R for any invertible R. The native
	# basis nonetheless reproduces MASS::Null's columns (same dqrdc2 QR), so results are unchanged to rounding.
	B = tryCatch(edi_null_space(t(SA)), error = function(e) NULL)
	if (is.null(B) || !ncol(B)) return(undefined("the binding constraints fix every coefficient"))
	cc = B[j, ]
	v = tryCatch(solve(crossprod(B, I %*% B), cc), error = function(e) NULL)
	f = if (is.null(v)) NA_real_ else 1 / sum(cc * v)
	if (!is.finite(f) || f <= 0) return(undefined("the information on the binding face is singular"))
	J = I
	J[j, ] = 0
	J[, j] = 0
	J[j, j] = f
	list(score = g, info = J, boundary = TRUE, n_binding = length(A))
}

# TODO-190 (v1.0.5): InferenceIncidLogBinomial's gradient CI returns the
# likelihood-ratio interval when gradient inversion yields no usable interval
# (in calibration: n = 50 `~.` fits whose MLE has a y = 1 row at exp(X b) = 1,
# where the gradient test at delta = estimate is undefined). Records the reason
# in cached_values$ci_fallback_reason["gradient"] (first reason wins, as for the
# Wald fallback) and warns once per object with class
# edi_lik_ci_lik_ratio_fallback (fields testing_type = "gradient", substitute,
# reason); never inside a resampling worker. The interval is not changed.
edi_warn_log_binomial_gradient_ci_lik_ratio_substitution_once = function(self, private){
	cv = private$cached_values
	if (is.null(cv)) return(invisible(FALSE))
	fail = unname((cv$likelihood_test_failure_reason %||% character())["gradient"])
	proc = cv$procedure_failure_reason[["gradient"]] %||% NA_character_
	why = if (length(fail) == 1L && !is.na(fail) && nzchar(fail)) fail else if (!is.na(proc)) proc else "the root search returned no usable bounds"
	lr_wald = unname((cv$ci_fallback_reason %||% character())["lik_ratio"])
	substitute = if (length(lr_wald) == 1L && !is.na(lr_wald)) "wald" else "lik_ratio"
	reason = paste0("gradient test inversion gave no usable interval (", why, "), so the likelihood-ratio interval was returned",
		if (identical(substitute, "wald")) paste0(", which is itself the Wald interval (", lr_wald, ")") else "")
	rec = cv$ci_fallback_reason %||% character()
	if (!("gradient" %in% names(rec))) {
		rec["gradient"] = reason
		private$cached_values$ci_fallback_reason = rec
	}
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	if (isTRUE(cv$lik_ci_lik_ratio_fallback_warned)) return(invisible(FALSE))
	private$cached_values$lik_ci_lik_ratio_fallback_warned = TRUE
	warning(structure(
		class = c("edi_lik_ci_lik_ratio_fallback", "warning", "condition"),
		list(
			message = paste0(
				class(self)[1L], ": the gradient confidence interval could not be obtained by test inversion (", why, "), ",
				"so the returned interval is the ", if (identical(substitute, "wald")) "Wald interval (the likelihood-ratio inversion also fell back)" else "likelihood-ratio interval",
				", NOT a gradient interval. Use compute_ci(procedure = edi_asymp(test = \"lik_ratio\")) explicitly if that is what you want. ",
				"Suppress with suppressWarnings(expr, classes = \"edi_lik_ci_lik_ratio_fallback\")."
			),
			call = NULL,
			testing_type = "gradient",
			substitute = substitute,
			reason = reason
		)
	))
	invisible(TRUE)
}

edi_log_binomial_na_ci = function(alpha) {
	ci = edi_na_ci(alpha)
	names(ci) = edi_ci_names(alpha)
	ci
}

# DECISION-v1.0.7-TODO-7a (b): InferenceIncidLogBinomial's LR interval is NA, not the Wald interval, when its
# root search fails on a boundary-MLE fit (some linear predictor within 1e-8 + 1e-6 of 0: the
# cached_values$logbin_mle_n_on_boundary count behind edi_log_binomial_wald_unavailable_at_boundary()). In the
# null study the Wald fallback was returned in 64/321 boundary fits at n = 50 and 3/270 at n = 200 (v1.0.7-TODO-7
# part (b)). Returns TRUE when the fallback is withheld, after recording procedure_failure_reason[["lik_ratio"]] and
# warning once per call (class edi_lik_ci_wald_fallback_withheld; fields testing_type, substitute =
# "param_bootstrap", reason, n_on_boundary); silent inside a resampling worker.
edi_log_binomial_lr_ci_wald_fallback_withheld = function(self, private, testing_type, bad_reason) {
	# DECISION-v1.1.0-TODO-294s: every inverted likelihood interval (score, gradient, LR, Bartlett LR), not only the LR.
	tt = edi_lik_test_procedure(testing_type)
	if (is.null(tt)) return(FALSE)
	n_on = private$cached_values$logbin_mle_n_on_boundary
	if (is.null(n_on) || length(n_on) != 1L || is.na(n_on) || n_on <= 0L) return(FALSE)
	edi_record_procedure_failure(self, private, paste0(tt, "_ci_inversion_failed_at_boundary_mle"), stage = "se", procedure = tt)
	if (!is.null(private$active_resampling_operation)) return(TRUE)
	if (!edi_na_warning_first_in_call(self, paste0("edi_lik_ci_wald_fallback_withheld|", tt))) return(TRUE)
	label = switch(tt, score = "score", gradient = "gradient", lik_ratio = "likelihood-ratio", "Bartlett-corrected likelihood-ratio")
	reason = paste0("the ", label, " test inversion failed (", bad_reason, ") and the maximum-likelihood estimate is on ",
		"the boundary of the parameter space (", n_on, " subject(s) at fitted probability exp(X b) = 1), where the Wald ",
		"interval it would fall back to is not valid")
	warning(structure(
		class = c("edi_lik_ci_wald_fallback_withheld", "warning", "condition"),
		list(
			message = paste0(
				class(self)[1L], ": the ", label, " confidence interval is NA because ", reason, ". ",
				"Use the parametric-bootstrap likelihood-ratio interval, compute_ci(procedure = edi_param_bootstrap()). ",
				"Suppress with suppressWarnings(expr, classes = \"edi_lik_ci_wald_fallback_withheld\")."
			),
			call = NULL,
			testing_type = tt,
			substitute = "param_bootstrap",
			reason = reason,
			n_on_boundary = as.integer(n_on)
		)
	))
	TRUE
}

# v1.0.5 TODO-179 (owner decision 2026-11-09): InferenceIncidLogBinomial's Wald
# p-value and interval are NA when the full-data MLE is on the exp(X b) <= 1
# boundary (some linear predictor within 1e-8 + 1e-6 of 0, the same criterion
# as edi_warn_binomial_mle_boundary_once()). There the weight mu / (1 - mu) of a
# boundary row is huge and the inverse Fisher information treats that direction
# as known: Wald size was 0.17 in boundary reps vs 0.050 in interior ones
# (1000 null reps, n = 200, `~.`). Returns TRUE when the Wald result must be NA,
# after recording procedure_failure_reason[["wald"]] (the estimate, SE and
# is_nonestimable() are unchanged; score / LR / gradient, the CI-inversion seeds
# and resampling are not affected) and warning on every call, once per call, with class
# edi_wald_mle_boundary_unavailable (fields testing_type = "wald",
# substitute = "lik_ratio", reason, n_on_boundary); never inside a resampling
# worker.
edi_log_binomial_wald_unavailable_at_boundary = function(self, private) {
	private$shared(estimate_only = FALSE)
	cv = private$cached_values
	n_on = cv$logbin_mle_n_on_boundary
	if (is.null(n_on) || length(n_on) != 1L || is.na(n_on) || n_on <= 0L) return(FALSE)
	if (!is.finite(cv$beta_hat_T %||% NA_real_)) return(FALSE)
	reason = paste0("the maximum-likelihood estimate is on the boundary of the parameter space (", n_on,
		" subject(s) at fitted probability exp(X b) = 1), where the Wald standard error is too small; ",
		"use the likelihood-ratio test / interval (testing_type = \"lik_ratio\")")
	private$cache_procedure_failure("wald", "wald_mle_on_parameter_space_boundary")
	private$cached_values$wald_unavailable_reason = reason
	if (!is.null(private$active_resampling_operation)) return(TRUE)
	# DECISION-v1.0.7-TODO-234 (a): every call that returns this NA warns, once per call.
	if (!edi_na_warning_first_in_call(self, "edi_wald_mle_boundary_unavailable")) return(TRUE)
	warning(structure(
		class = c("edi_wald_mle_boundary_unavailable", "warning", "condition"),
		list(
			message = paste0(
				class(self)[1L], ": the Wald p-value and confidence interval are NA because ", reason, ". ",
				"Use compute_ci() / ",
				"compute_pval(procedure = edi_asymp(test = \"lik_ratio\")). ",
				"Suppress with suppressWarnings(expr, classes = \"edi_wald_mle_boundary_unavailable\")."
			),
			call = NULL,
			testing_type = "wald",
			substitute = "lik_ratio",
			reason = reason,
			n_on_boundary = as.integer(n_on)
		)
	))
	TRUE
}

edi_log_binomial_neg_loglik = function(X, y, b){
	eta = as.numeric(X %*% as.numeric(b))
	if (any(!is.finite(eta)) || any(eta > 0)) return(Inf)
	-sum(y * eta + (1 - y) * log1p(-exp(eta)))
}

edi_log_binomial_lik_test_score = function(X, y, b, j, private){
	s = get_log_binomial_regression_score_cpp(X, y, b)
	kkt = edi_log_binomial_kkt_terms(X, y, b, j)
	if (is.null(kkt) || (!isTRUE(kkt$boundary) && is.null(kkt$reason) && all(is.finite(s)))) return(s)
	if (!is.null(kkt$reason)) {
		edi_note_lik_test_failure(private, "score", kkt$reason)
		edi_note_lik_test_failure(private, "gradient", kkt$reason)
		return(rep(NA_real_, length(b)))
	}
	kkt$score
}

# DECISION-v1.1.0-TODO-311g (owner 2026-12-12): the class (Wald) SE of InferenceIncidLogBinomial and
# InferenceIncidBinomialIdentityRiskDiff is the observed information at the MLE, as for every other likelihood
# class (Wald rule of DECISION-v1.0.6-TODO-215a / -313b); it used to be the IRLS fit's expected information
# X'WX. The matrix is the spec's observed information (the C++ Hessian, or the analytic one where the
# finite-difference stencil would cross the bound). At a boundary (Kuhn-Tucker) MLE the fit's own SE is kept, as
# before (the boundary rules decide what the Wald result is there). `fit` gets ssq_b_j / ssq_b_2 (and, for the
# identity link, vcov) from the inverse observed information; it is returned unchanged when the MLE is on the
# boundary or the observed information is not usable. edi_wald(information = "fisher") still gives the expected
# information, through the spec's Fisher hook.
edi_binomial_class_se_observed = function(fit, X, y, j, link) {
	b = as.numeric(fit$b)
	if (is.null(fit) || length(b) != ncol(X) || !all(is.finite(b)) || length(j) != 1L || !is.finite(j)) return(fit)
	is_log = identical(link, "log")
	kkt = if (is_log) edi_log_binomial_kkt_terms(X, y, b, j) else edi_binomial_identity_kkt_terms(X, y, b, j)
	if (!is.null(kkt) && (isTRUE(kkt$boundary) || !is.null(kkt$reason))) return(fit)
	info = tryCatch(if (is_log) edi_log_binomial_lik_test_information(X, y, b, j) else edi_binomial_identity_lik_test_information(X, y, b, j),
		error = function(e) NULL)
	if (is.null(info) || any(!is.finite(info))) return(fit)
	vcov = tryCatch(solve(info), error = function(e) NULL)
	if (is.null(vcov) || any(!is.finite(vcov)) || !(vcov[j, j] > 0)) return(fit)
	vcov = (vcov + t(vcov)) / 2
	fit$ssq_b_j = vcov[j, j]
	fit$ssq_b_2 = vcov[j, j]
	if (!is_log) fit$vcov = vcov
	fit
}

edi_log_binomial_lik_test_information = function(X, y, b, j){
	info = -get_log_binomial_regression_hessian_cpp(X, y, b)
	kkt = edi_log_binomial_kkt_terms(X, y, b, j)
	if (is.null(kkt) || (!isTRUE(kkt$boundary) && is.null(kkt$reason) && all(is.finite(info)))) return(info)
	if (!is.null(kkt$reason)) return(matrix(NA_real_, length(b), length(b)))
	kkt$info
}

# DECISION-v1.1.0-TODO-311b: the score test's expected (Fisher) information. On an interior null
# fit (no binding row at exp(X b) = 1: edi_log_binomial_kkt_terms() NULL or not on the boundary)
# it is the closed form X' diag(mu / (1 - mu)) X from C++; at a boundary (Kuhn-Tucker) fit it is
# the same face-restricted information as the observed one (Claude's default in the ruling, owner
# to override). A non-finite expected matrix (a row at the bound that does not bind) falls back to
# the observed-information rule.
edi_log_binomial_lik_test_fisher_information = function(X, y, b, j){
	kkt = edi_log_binomial_kkt_terms(X, y, b, j)
	if (is.null(kkt) || (!isTRUE(kkt$boundary) && is.null(kkt$reason))) {
		info = get_log_binomial_regression_expected_information_cpp(X, b)
		if (all(is.finite(info))) return(info)
	}
	edi_log_binomial_lik_test_information(X, y, b, j)
}
