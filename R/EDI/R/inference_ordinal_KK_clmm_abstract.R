# v1.0.6-TODO-13 (owner ruling 2026-11-24, DECISION-v1.0.6-TODO-48): every KK CLMM kernel fit uses a
# 60-node Gauss-Hermite rule (the kernel default is 20), as the Poisson GLMM does since 2026-10-24. At a
# fitted sigma of 2-2.6 the 20-node rule's marginal likelihood is off enough that EDI's maximizer was not
# the MLE (cloglog, n = 60: treatment 0.8146 vs ordinal::clmm's 0.7755); with 60 nodes it lands on clmm's
# optimum (0.7752). The kernel runs its variance multistart on a 20-node rule and refits only the winner
# on these 60 nodes (owner 2026-11-24, v1.1.0-TODO-265 follow-up), so a fit costs 1.1-1.5x the 20-node fit, not 2.3-3x.
KK_CLMM_N_GH = 60L

#' Abstract class for ordinal CLMM-based Inference in KK designs
#'
#' @details
#' The random-intercept standard deviation \eqn{\sigma_b} may be estimated at
#' the lower boundary (\eqn{\sigma_b \to 0}, reported as a log-sigma near
#' \eqn{-5}). That is a legitimate maximum-likelihood estimate when the
#' likelihood decreases as \eqn{\sigma_b^2} leaves 0; the fit then equals the
#' fixed-effects cumulative-link fit.
#'
#' The random intercept is integrated with a 60-node Gauss-Hermite rule. The
#' native fit maximizes the marginal likelihood from several starts (the
#' default start and a few values of \eqn{\log\sigma_b}) on a 20-node rule,
#' which costs a third as much, and then refits only the start that is best
#' under the 60-node rule on that rule, from its estimates; the reported fit is
#' the 60-node optimum. Convergence is judged by the projected gradient: its
#' norm must be at most \eqn{\max(10^{-4}, \epsilon_g)} (\eqn{\epsilon_g} is the
#' kernel tolerance, \code{1e-12} here), where at the lower variance boundary the
#' \eqn{\log\sigma_b} coordinate is left out when the score in
#' \eqn{\sigma_b^2} points outward (a KKT point). A fit that fails that test
#' after L-BFGS is polished (a tight L-BFGS restart, then damped Newton steps on
#' the remaining coordinates, aiming at \eqn{10^{-5}}).
#'
#' A native fit is accepted only if it converged and the gradient norm is at
#' most \eqn{10^{-4}}. Otherwise it is retried once with Newton-Raphson from the
#' returned parameters (from that point only, unless the fit sits at the lower
#' variance boundary with a gradient norm above \eqn{10^{-3}}, where the
#' \eqn{\log\sigma_b} starts are rerun as well); if that also fails the gradient
#' test, the estimate is \code{NA} with nonestimable reason
#' \code{"kk_clmm_rcpp_not_stationary"}. With the default tolerance the retry
#' rarely runs (only when the polish cannot bring the gradient below
#' \eqn{10^{-4}}).
#'
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} is an opt-in
#' randomization statistic for large \eqn{n}. The default statistic refits the
#' CLMM on every redraw (about a second per redraw at \eqn{n = 1000}). The
#' score statistic fits the CLMM once with the treatment coefficient fixed at
#' 0 and takes, for each subject, the posterior mean over its pair's random
#' intercept of \eqn{\partial \log p(y_i \mid \eta_i) / \partial \eta_i}; the
#' statistic is \eqn{T(w) = \sum_i w_i r_i}, the score for the treatment
#' coefficient, so each redraw is one inner product (a p-value with 501 draws
#' takes well under a second at \eqn{n = 1000}). It uses the same draws, tail
#' counting, tie rule and \eqn{(1 + b)/(1 + B)} p-value as the default. Like any
#' randomization test it is exact under the sharp null of no effect, but it is
#' a different statistic, so its p-values and power differ (simulated, KK14,
#' \eqn{n = 50}, a 50\%-power effect: rejection rate 0.43 against 0.37 for the
#' default). It tests only \eqn{\delta = 0}. These classes do not offer a
#' randomization confidence interval. On a KK21
#' replay design (\code{condition_on_ws_for_rand_tests = FALSE}) it is exact at
#' \code{delta = 0}: KK21's pairs depend on the responses, the covariates and the
#' matching cutoff's own random draws, never on the assignment, so scores built on
#' the observed pairs serve every replayed assignment (the replays' own pairings are
#' ignored); there \code{delta != 0} and the score CI are refused. KK21stepwise
#' replay designs are refused (their weights regress on \code{w}, so their pairs
#' depend on the assignment).
#'
#' In Bayesian-bootstrap CLMM refits, the two observations in a matched pair
#' share a draw weight. The weighted refit is EDI's native CLMM kernel with case
#' weights, which multiplies each pair's (and each reservoir subject's) integrated
#' log-likelihood by its weight, so an integer weight equals replicating the whole
#' pair. This differs from \code{ordinal::clmm(weights = )}, which weights each
#' observation's term inside the random-effect integral; the two agree only for
#' constant weights. A weighted refit that fails is nonestimable (\code{NA}); no
#' other fitter is substituted.
#'
#' \strong{No matched pairs.} A KK design can form no matched pair at all: with
#' no covariates (\code{design_formula = ~ 1}) or with covariates under which no
#' subject matched, every subject goes to the reservoir, so every random-intercept
#' group is a single subject. The pair variance \eqn{\sigma_b^2} is then not
#' identified by any within-pair correlation (under the probit link not at all,
#' under the other links only through the shape of the link), and the fit can
#' slide to an arbitrary \eqn{\sigma_b}, which rescales \eqn{\hat\beta_T}. In
#' that case these classes fit \eqn{\sigma_b = 0}: the fixed-effects
#' cumulative-link model with the same link on all subjects (the model of
#' \code{ordinal::clm()}), in every procedure (the estimate, Wald, the
#' randomization tests, the bootstraps and the jackknife). \eqn{\sigma_b} is
#' then not estimated and has no standard error. The estimate is the marginal
#' fixed-effects estimate, with no within-pair correlation used, and equals the
#' one of the corresponding non-KK class (e.g.
#' \code{\link[EDI:InferenceOrdinalPropOddsRegr]{InferenceOrdinalPropOddsRegr}} for
#' the logit link) up to the optimizer tolerance. A warning of class
#' \code{edi_kk_no_matched_pairs_warning} says so, once per object.
#'
#' @keywords internal
InferenceAbstractKKOrdinalCLMM = define_inference_class(
	classname = "InferenceAbstractKKOrdinalCLMM",
	inherit = Inference,
	# 2026-08-19 (fix_inference_hierarchy.md "Partial-Likelihood Estimators",
	# "Migrate KK partial-likelihood classes"): flipped from the hybrid
	# `define_inference_class(inherit = InferenceAsympLik, components =
	# "KKPassThrough")` state to `inherit = Inference` with `Wald` composed
	# explicitly -- same fix, same rationale, as
	# InferenceOrdinalKKCondAdjCatLogitRegr above (this class's
	# `supports_likelihood_tests()` is also hard-`FALSE`, so it never gets
	# ParametricLikelihoodBootstrap's transitive Wald). 4 concrete leaves
	# (InferenceOrdinalKKCLMM, ...Probit, ...Cauchit, ...Cloglog) inherit
	# this abstract base as plain R6::R6Class -- none call `super$...()`
	# anywhere in their own bodies (verified by grep), so migrating this one
	# definition fixes all four at once, same as the KKCondLogitGLMM family.
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald",
		"KKPassThrough"
	),
	public = list(
		#' @description Initialize KK cumulative-link mixed-model inference for
		#'   ordinal responses, validate the matched design, and prepare the ordinal
		#'   likelihood used by \code{\link[EDI:InferenceAbstractKKOrdinalCLMM]{InferenceAbstractKKOrdinalCLMM}}.
		#' @param des_obj A completed \code{Design} object.
		#' @param model_formula   Optional formula for covariate adjustment.
		#' @param verbose A flag indicating whether messages should be displayed.
		#' @param harden Whether to apply robustness measures.
		#' @param smart_cold_start_default   Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, harden = TRUE, smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, harden = harden, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
			private$init_kk_passthrough(des_obj)
			# v1.0.6-TODO-238 (DECISION-v1.0.6-TODO-238 (b)): no matched pair -> every procedure fits sigma_b = 0.
			private$kk_ordinal_no_pairs = kk_ordinal_design_has_no_pairs(private$m, private$n)
		},
		#' @description Compute the ordinal CLMM treatment-effect estimate by fitting
		#'   the cumulative-link mixed model and caching the treatment coefficient for
		#'   related \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} methods.
		#' @param estimate_only Logical. If TRUE, skip variance component calculations.
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			# DECISION-v1.0.7-TODO-234 (a): re-warn when handing back a cached non-estimable NA (v1.0.7-TODO-232).
			edi_warn_cached_nonestimable_estimate(self, private)
			private$cached_values$beta_hat_T
		},
		#' @description Recomputes the KK ordinal CLMM treatment estimate under
		#'   Bayesian-bootstrap weights.
		#' @param subject_or_block_weights Numeric vector. Subject- or block-level
		#'   bootstrap weights (expanded internally to row weights).
		#' @param estimate_only Logical. If TRUE, skip variance component calculations.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			if (all(is.finite(row_weights) & row_weights > 0) &&
					weights_are_effectively_constant(row_weights)) {
				beta_hat_T = as.numeric(self$compute_estimate(estimate_only = TRUE))[1L]
				if (is.finite(beta_hat_T)) {
					private$cached_values$beta_hat_T = beta_hat_T
					private$cached_values$s_beta_hat_T = NA_real_
					return(private$cached_values$beta_hat_T)
				}
			}
			weighted_fit = private$compute_weighted_clmm_estimate(row_weights, estimate_only = estimate_only)
			private$cached_values$beta_hat_T = weighted_fit$beta_hat_T
			ssq = weighted_fit$ssq_b_j
			private$cached_values$s_beta_hat_T = if (!estimate_only && !is.null(ssq) && is.finite(ssq) && ssq > 0) sqrt(ssq) else NA_real_
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		is_a_kk_ordinal_clmm = function() TRUE,
		# v1.1.0-TODO-267: score statistic for beta_T at the null fit. The CLMM is fit once with the
		# treatment coefficient fixed at 0 (fixed_idx); r_i is the posterior mean, over unit i's group
		# random intercept (the kernel's KK_CLMM_N_GH-node Gauss-Hermite rule), of d log p(y_i | eta_i) / d eta_i.
		# The score is T(w) = sum_i w_i r_i: w enters eta only through beta_T, which is 0, so r does not
		# depend on w and each redraw is one inner product. Returns NULL when the null fit fails.
		# v1.1.0-TODO-300: the per-unit scores come from the C++ core fast_ordinal_clmm_unit_scores_cpp()
		# (src/fast_ordinal_clmm.cpp); no R fallback (DECISION-v1.1.0-TODO-300b, owner 2026-12-06).
		clmm_score_residuals = function(){
			if (!is.null(private$cached_values$clmm_score_residuals)) return(private$cached_values$clmm_score_residuals)
			X_fit = private$clmm_X_for_rcpp()
			gid = as.integer(private$clmm_group_id())
			y_levels = sort(unique(private$y))
			K = length(y_levels)
			if (K < 2L || K > 20L) return(NULL)
			y = as.integer(match(private$y, y_levels))
			n_alpha = K - 1L
			start_nt = private$clmm_warm_start(X_fit[, -1L, drop = FALSE], y, n_alpha)
			if (is.null(start_nt)) return(NULL)
			start = c(start_nt[seq_len(n_alpha)], 0, start_nt[-seq_len(n_alpha)])
			call_args = private$clmm_sigma_zero_args(list(X = X_fit, y = y, group_id = gid, K = K, j_T = 0L, link = private$clmm_link(),
				estimate_only = TRUE, warm_start_params = start, eps_g = private$clmm_eps_g, n_gh = KK_CLMM_N_GH,
				fixed_idx = as.integer(n_alpha + 1L), fixed_values = 0))
			fit = tryCatch(do.call(fast_ordinal_clmm_cpp, call_args), error = function(e) NULL)
			fit = private$clmm_accept_fit(fit, call_args)$fit
			if (is.null(fit)) return(NULL)
			params = c(fit$alpha, fit$b, fit$log_sigma)
			res = tryCatch(as.numeric(fast_ordinal_clmm_unit_scores_cpp(X = X_fit, y = y, group_id = gid, K = K, j_T = 0L,
				params = params, link = private$clmm_link(), n_gh = call_args$n_gh)$unit_scores), error = function(e) NULL)
			if (is.null(res) || !all(is.finite(res))) return(NULL)
			private$cached_values$clmm_score_residuals = res
			res
		},
		# v1.1.0-TODO-300: the score randomization hook read by the shared compute_score_rand_pval().
		rand_score_residuals = function() private$clmm_score_residuals(),
		# The reason names the KK CLMM score statistic has used since v1.1.0-TODO-267 / -296 (tests assert them).
		rand_score_reasons = list(
			requires_fixed_pairs = "kk_clmm_score_rand_requires_fixed_pairs",
			null_fit_unavailable = "kk_clmm_score_null_fit_unavailable",
			null_fit_detail = "The CLMM fit with the treatment coefficient fixed at 0 failed or was not stationary."
		),
		# Kept only as the capability probe of the calibration harness (CAL_EXTRA_PVAL_PROCEDURES$rand_score,
		# R/dev_tests/calibration/calibration_fast_tier_common.R); the computation is the shared
		# compute_score_rand_pval(). Plan TODO-10 (v1.1.0-TODO-300) moves the probe to rand_score_residuals.
		compute_clmm_score_rand_pval = function(r, delta, transform_responses, permutations, args_for_type, alternative){
			private$compute_score_rand_pval(r = r, delta = delta, transform_responses = transform_responses,
				permutations = permutations, args_for_type = args_for_type, alternative = alternative)
		},
		compute_basic_match_data = function() private$compute_basic_kk_match_data_impl(),
		supports_likelihood_tests = function() FALSE,
		max_abs_reasonable_coef = 1e4,
		# LBFGS gradient tolerance for fast_ordinal_clmm_cpp (observed fit and randomization refits).
		# 1e-3 reported converged = TRUE with a treatment error vs ordinal::clmm of median 0.05-0.07
		# log-odds (max 0.5); 1e-6 gives ~2e-4 (bug_fix_plans/v1_0_5/optimize_likelihood_newton_false_nonconvergence.md,
		# Survey 2, "CLMM tolerance").  Overridable by subclasses.
		# 2026-10-22 (v1.0.5 TODO-31, G6 #45 (iii)(a); bug_fix_plans/
		# v1_0_5/clmm_sigma_collapse_false_convergence.md TODO-3, E6): 1e-6 -> 1e-12. The kernel's
		# L-BFGS stops on LBFGSpp's relative-f test (delta = eps_g) and reports converged = TRUE
		# through `niter < maxit`, so at 1e-6 every fit stopped with gradient norm median 1e-2
		# and treatment up to 6.4e-3 (median 2e-4) from the stationary point. At 1e-12 the
		# gradient norm is median 7e-6 (max 4.8e-5) and the treatment is within 2.4e-6 of a
		# Newton-polished optimum, at ~3x kernel time.
		clmm_eps_g = 1e-12,
		# Stationarity acceptance (TODO-4): a native fit is used only if its gradient norm is
		# <= this; otherwise one Newton retry, then NA (kk_clmm_rcpp_not_stationary).
		clmm_gradient_accept = 1e-4,
		# v1.1.0-TODO-265: the Newton retry keeps the kernel's variance multistart only for a
		# boundary (log sigma <= -4.5) L-BFGS fit whose gradient norm exceeds this.
		clmm_retry_multistart_gradient = 1e-3,
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			private$compute_ri_estimate_rcpp()
		},
		compute_ri_estimate_rcpp = function(){
			X_fit = private$clmm_X_for_rcpp()
			group_id = private$clmm_group_id()
			y_levels = sort(unique(private$y))
			K = length(y_levels)
			y = as.integer(match(private$y, y_levels))
			call_args = private$clmm_sigma_zero_args(list(
				X          = X_fit,
				y          = y,
				group_id   = as.integer(group_id),
				K          = K,
				j_T        = 0L,
				link       = private$clmm_link(),
				estimate_only = TRUE,
				eps_g      = private$clmm_eps_g,
				n_gh       = KK_CLMM_N_GH
			))
			fit = tryCatch(do.call(fast_ordinal_clmm_cpp, call_args), error = function(e) NULL)
			fit = private$clmm_accept_fit(fit, call_args)$fit
			if (is.null(fit)) return(NA_real_)
			as.numeric(fit$b[1L])
		},
		# v1.0.5 TODO-31 TODO-4 (bug_fix_plans/v1_0_5/clmm_sigma_collapse_false_convergence.md):
		# the kernel's `converged` is LBFGSpp's lenient flag (relative-f stop counts as
		# converged), so accept a native fit only if it is also stationary: converged and
		# gradient_norm <= clmm_gradient_accept. Otherwise retry once with Newton from the
		# returned parameters, keeping the retry only if it does not worsen the objective
		# and passes the same test. A lower-boundary (sigma -> 0) fit passes only when it is
		# a KKT point: the soft variance penalty has a stationary point near log sigma = -5
		# only when the tau-score is positive. Returns list(fit, reason); fit is NULL when
		# rejected, with reason kk_clmm_rcpp_failed (no usable fit) or
		# kk_clmm_rcpp_not_stationary (a converged fit that is not stationary).
		clmm_accept_fit = function(fit, call_args){
			gradient_ok = function(f) !is.null(f) && all(is.finite(c(f$alpha, f$b, f$log_sigma))) &&
				isTRUE(is.finite(f$gradient_norm) && f$gradient_norm <= private$clmm_gradient_accept)
			if (isTRUE(fit$converged) && gradient_ok(fit)) return(list(fit = fit, reason = NULL))
			reason = if (!is.null(fit) && isTRUE(fit$converged)) "kk_clmm_rcpp_not_stationary" else "kk_clmm_rcpp_failed"
			start = if (is.null(fit)) NULL else as.numeric(c(fit$alpha, fit$b, fit$log_sigma))
			if (is.null(start) || !length(start) || !all(is.finite(start))) return(list(fit = NULL, reason = reason))
			retry_args = call_args
			retry_args$warm_start_params = start
			retry_args$warm_start_fisher_info = NULL
			retry_args$optimization_alg = "newton_raphson"
			# v1.1.0-TODO-265 (owner 2026-11-23, DECISION-v1.1.0-TODO-265 (b)): polish from the
			# L-BFGS point only. The kernel's four extra log-sigma starts, rerun with Newton, were
			# ~95% of the retry (6-9 s of a 7-10 s redraw at n = 1000) and never changed its
			# result, except when the L-BFGS winner sits at the sigma -> 0 boundary far from
			# stationary: there single-start Newton can stay on the flat boundary while another
			# start reaches the interior MLE (test-ordinal-kk-clmm-stationary-fit-kkt.R), so that
			# case keeps the multistart.
			retry_args$variance_multistart = isTRUE(fit$log_sigma <= -4.5) &&
				isTRUE(fit$gradient_norm > private$clmm_retry_multistart_gradient)
			# Same eps_g as the fit (1e-12 in production), but never looser than 1e-6 so the
			# retry can reach the acceptance threshold when a subclass loosens clmm_eps_g.
			retry_args$eps_g = min(call_args$eps_g %||% 1e-6, 1e-6)
			retry =tryCatch(do.call(fast_ordinal_clmm_cpp, retry_args), error = function(e) NULL)
			no_worse = !is.null(retry) && isTRUE(is.finite(retry$neg_loglik)) &&
				(!isTRUE(is.finite(fit$neg_loglik)) || retry$neg_loglik <= fit$neg_loglik + 1e-10)
			# The retry is judged by its gradient alone: Newton's own `converged` is the strict
			# `gnorm < eps_g`, which a 1e-12 tolerance usually misses (numerical-Hessian floor
			# ~1e-10..1e-6) even at a stationary point. The kernel computes the SE only for a
			# `converged` fit, so when an SE is wanted and missing, re-evaluate once from the
			# retry's optimum with Newton at eps_g = clmm_gradient_accept (met at the start).
			if (!(no_worse && gradient_ok(retry))) return(list(fit = NULL, reason = reason))
			if (!isTRUE(call_args$estimate_only) && !isTRUE(is.finite(retry$ssq_b_T))) {
				se_args = retry_args
				se_args$warm_start_params = as.numeric(c(retry$alpha, retry$b, retry$log_sigma))
				se_args$eps_g = private$clmm_gradient_accept
				se_fit = tryCatch(do.call(fast_ordinal_clmm_cpp, se_args), error = function(e) NULL)
				if (gradient_ok(se_fit) && isTRUE(se_fit$neg_loglik <= retry$neg_loglik + 1e-10)) retry = se_fit
			}
			retry$kernel_converged = retry$converged
			retry$converged = TRUE
			retry$clmm_newton_retry = TRUE
			list(fit = retry, reason = NULL)
		},
		clmm_link = function() stop(class(self)[1], " must implement clmm_link()"),
		# v1.0.6-TODO-238 (DECISION-v1.0.6-TODO-238 (b)): TRUE when the design formed no matched pair (set at
		# construction, kk_ordinal_design_has_no_pairs()); then every kernel call below fits sigma_b = 0.
		kk_ordinal_no_pairs = FALSE,
		# The sigma_b = 0 kernel settings (kk_ordinal_sigma_zero_call_args(), helper_ordinal_mixed_fit.R) when the design
		# formed no matched pair: a one-node rule (the random intercept drops out of the likelihood exactly) and log sigma
		# held at -5; the fit is then the fixed-effects cumulative-link fit. Otherwise call_args unchanged.
		clmm_sigma_zero_args = function(call_args){
			if (!isTRUE(private$kk_ordinal_no_pairs)) return(call_args)
			total = as.integer(call_args$K) - 1L + ncol(as.matrix(call_args$X)) + 1L
			call_args = kk_ordinal_sigma_zero_call_args(call_args, total, KK_ORDINAL_NO_PAIR_LOG_SIGMA[["clmm"]])
			call_args$variance_multistart = FALSE
			call_args
		},
		# v1.1.0-TODO-321: the weighted refit is the native CLMM kernel with case weights (each pair's
		# integrated log-likelihood times its weight, DECISION-v1.1.0-TODO-321c; not ordinal::clmm's
		# inside-the-integral weighting), fit exactly as the unweighted fit (same link, KK_CLMM_N_GH-node rule,
		# fixed-effects warm start, eps_g and stationarity acceptance with its Newton retry). A failed fit
		# is nonestimable (silent inside resampling); ordinal::clmm is never run in its place.
		compute_weighted_clmm_estimate = function(row_weights, estimate_only = FALSE){
			nonestimable = function(reason){
				private$cache_nonestimable_estimate(reason)
				list(beta_hat_T = NA_real_, ssq_b_j = NA_real_)
			}
			rows = kk_ordinal_weighted_refit_rows(private$y, private$clmm_X_for_rcpp(), private$clmm_group_id(), row_weights)
			if (is.null(rows)) return(nonestimable("kk_clmm_weighted_too_few_levels"))
			if (rows$K > 20L) return(nonestimable("kk_clmm_too_many_levels"))
			if (isTRUE(edi_treatment_separated(rows$X, rows$y, 1L, "ordinal"))) return(nonestimable("kk_clmm_extreme_treatment_coefficient"))
			n_alpha = rows$K - 1L
			# v1.0.6-TODO-238: no matched pair -> the sigma_b = 0 fit, as in every other procedure (clmm_sigma_zero_args()).
			call_args = private$clmm_sigma_zero_args(list(
				X             = rows$X,
				y             = rows$y,
				group_id      = rows$group_id,
				K             = rows$K,
				j_T           = 0L,
				link          = private$clmm_link(),
				estimate_only = estimate_only,
				warm_start_params = private$clmm_warm_start(rows$X, rows$y, n_alpha),
				eps_g         = private$clmm_eps_g,
				n_gh          = KK_CLMM_N_GH,
				weights       = rows$weights
			))
			fit = tryCatch(do.call(fast_ordinal_clmm_cpp, call_args), error = function(e) NULL)
			fit = private$clmm_accept_fit(fit, call_args)$fit
			beta_hat_T = if (is.null(fit)) NA_real_ else as.numeric(fit$b[1L])
			if (!is.finite(beta_hat_T) || abs(beta_hat_T) > private$max_abs_reasonable_coef) {
				return(nonestimable("kk_clmm_weighted_fit_failed"))
			}
			private$clear_nonestimable_state()
			list(beta_hat_T = beta_hat_T, ssq_b_j = if (estimate_only) NA_real_ else as.numeric(fit$ssq_b_T))
		},
		clmm_predictors_df = function(){
			full_X = private$create_design_matrix()
			private$clmm_predictors_df_from_design(full_X)
		},
		clmm_predictors_df_from_design = function(full_X){
			X_model = full_X[, -1, drop = FALSE]
			colnames(X_model)[1] = "w"
			# v1.0.7-TODO-53: badly scaled covariates are standardized (beta_T unchanged).
			edi_standardize_badly_scaled_covariates(as.data.frame(X_model), keep = "w")
		},
		# Build X matrix for Rcpp (no intercept, treatment at col 1)
		clmm_X_for_rcpp = function(){
			as.matrix(private$clmm_predictors_df())
		},
		# Build group_id vector (reservoir singletons get unique IDs)
		clmm_group_id = function(){
			m_vec = private$m
			if (is.null(m_vec)) m_vec = rep(NA_integer_, private$n)
			m_vec[is.na(m_vec)] = 0L
			group_id = m_vec
			reservoir_idx = which(group_id == 0L)
			if (length(reservoir_idx) > 0L)
				group_id[reservoir_idx] = max(group_id) + seq_along(reservoir_idx)
			group_id
		},
		# Warm start: fixed-effects ordinal MLE with appropriate link
		clmm_warm_start = function(X_fit, y, n_alpha){
			tryCatch({
				warm_fn = switch(private$clmm_link(),
					logit   = fast_ordinal_regression_cpp,
					probit  = fast_ordinal_probit_regression_cpp,
					cauchit = fast_ordinal_cauchit_regression_cpp,
					cloglog = fast_ordinal_cloglog_regression_cpp,
					stop("Unknown link: ", private$clmm_link())
				)
				nore = warm_fn(X_fit, as.numeric(y) - 1L)
				alpha_direct = as.numeric(nore$alpha)
				beta_nore    = as.numeric(nore$b)
				# The fixed-effects cloglog kernel reports coefficients with the opposite sign to
				# MASS::polr / ordinal::clm (thresholds agree); the CLMM uses the polr/clm convention.
				if (identical(private$clmm_link(), "cloglog")) beta_nore = -beta_nore
				alpha_par = numeric(n_alpha)
				if (n_alpha >= 1L) alpha_par[1L] = alpha_direct[1L]
				if (n_alpha >= 2L) {
					for (k in 2L:n_alpha) {
						diff_k = alpha_direct[k] - alpha_direct[k - 1L]
						alpha_par[k] = if (diff_k > 0) log(diff_k) else 0.0
					}
				}
				c(alpha_par, beta_nore, 0.0)
			}, error = function(e) NULL)
		},
		# v1.1.0-TODO-294 plan TODO-11: edi_wald(se = "CR0" / "CR0b" / "CR1") on KK designs, the cluster sandwich of the
		# CLMM's marginal likelihood (fast_ordinal_clmm_sandwich_parts_cpp(), plan TODO-22, with the fit's own Hessian as
		# the information); log sigma held at its estimate at its boundary (DECISION-v1.1.0-TODO-294am pending).
		wald_cluster_parts = function(){
			private$shared(estimate_only = FALSE)
			fit = private$cached_mod
			if (is.null(fit) || is.null(fit$params)) return(edi_wald_cluster_parts(private, NULL))
			X_fit = private$clmm_X_for_rcpp()
			y_levels = sort(unique(private$y))
			K = length(y_levels)
			y = as.integer(match(private$y, y_levels))
			params = as.numeric(fit$params)
			j = K  # K - 1 thresholds, then the treatment (first column of X_fit)
			if (length(params) != K - 1L + ncol(X_fit) + 1L) return(edi_wald_cluster_parts(private, NULL))
			info = fit$information
			if (is.null(info) || !identical(as.integer(fit$information_param_idx), seq_along(params))) info = NULL
			n_gh = if (isTRUE(private$kk_ordinal_no_pairs)) 1L else KK_CLMM_N_GH
			sp = tryCatch(fast_ordinal_clmm_sandwich_parts_cpp(X_fit, y, as.integer(private$clmm_group_id()), K, params,
				link = private$clmm_link(), n_gh = n_gh, information = info), error = function(e) NULL)
			edi_wald_random_effect_parts(private, sp, n_rows = length(y), j = j, estimate = params[j])
		},
		shared = function(estimate_only = FALSE){
			private$shared_rcpp(estimate_only)
		},
		shared_rcpp = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			private$clear_nonestimable_state()
			group_id = private$clmm_group_id()
			X_fit    = private$clmm_X_for_rcpp()
			y_levels = sort(unique(private$y))
			K        = length(y_levels)
			if (K < 2L) {
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_clmm_too_few_levels")
				return(invisible(NULL))
			}
			if (K > 20L) {
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_clmm_too_many_levels")
				return(invisible(NULL))
			}
			y    = as.integer(match(private$y, y_levels))
			n_alpha  = K - 1L
			j_T      = 0L  # treatment is always first column of X_fit
			if (isTRUE(edi_treatment_separated(X_fit, y, 1L, "ordinal"))) { # v1.0.7-TODO-287
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_clmm_extreme_treatment_coefficient")
				return(invisible(NULL))
			}
			start = private$clmm_warm_start(X_fit, y, n_alpha)
			if (isTRUE(private$kk_ordinal_no_pairs)) edi_warn_kk_ordinal_no_pairs_once(self, private)
			call_args = private$clmm_sigma_zero_args(list(
				X             = X_fit,
				y         = y,
				group_id      = as.integer(group_id),
				K             = K,
				j_T           = j_T,
				link          = private$clmm_link(),
				estimate_only = estimate_only,
				warm_start_params = start,
				warm_start_fisher_info = private$get_fit_warm_start_fisher(n_alpha + ncol(X_fit) + 1L),
				eps_g         = private$clmm_eps_g,
				n_gh          = KK_CLMM_N_GH
			))
			fit = tryCatch(do.call(fast_ordinal_clmm_cpp, call_args), error = function(e) NULL)
			accepted = private$clmm_accept_fit(fit, call_args)
			fit = accepted$fit
			if (is.null(fit)) {
				edi_cache_nonestimable_estimate_and_warn(self, private, accepted$reason)
				return(invisible(NULL))
			}
			# Diagnostic (TODO-31): the variance sits at the lower boundary (sigma -> 0). With
			# the stationarity acceptance above this is a certified KKT point, not a failure.
			private$cached_values$clmm_variance_boundary = isTRUE(fit$log_sigma <= -4.5)
			beta_hat_T = as.numeric(fit$b[j_T + 1L])
			if (!is.finite(beta_hat_T) || abs(beta_hat_T) > private$max_abs_reasonable_coef) {
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_clmm_rcpp_nonestimable")
				return(invisible(NULL))
			}
			private$cached_mod = fit
			private$set_fit_warm_start(as.numeric(fit$params), "params", fisher = fit$fisher_information)
			private$cached_values$beta_hat_T = beta_hat_T
			private$cached_values$df         = Inf
			if (estimate_only) return(invisible(NULL))
			ssq = fit$ssq_b_T
			private$cached_values$s_beta_hat_T = if (!is.null(ssq) && is.finite(ssq) && ssq > 0) sqrt(ssq) else NA_real_
			if (!is.finite(private$cached_values$s_beta_hat_T) ||
			    private$cached_values$s_beta_hat_T <= 0 ||
			    private$cached_values$s_beta_hat_T > private$max_abs_reasonable_coef) {
				private$cache_nonestimable_se("kk_clmm_standard_error_unavailable")
				return(invisible(NULL))
			}
			private$clear_nonestimable_state()
		},
		# @description Compute the ordinal CLMM asymptotic confidence interval for
		#   the treatment coefficient using the fitted-model standard error. See
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param alpha Numeric. Significance level (default 0.05).
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			edi_asymp_ci_from_shared_s_and_df(private, alpha)
		},
		# @description Compute the ordinal CLMM asymptotic two-sided p-value for the
		#   treatment coefficient using the fitted-model standard error. See
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param delta Numeric. Null treatment effect value (default 0), on the
		#   log-odds scale of the treatment coefficient; any finite value is tested.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			private$shared()
			# v1.1.0-TODO-291: the Wald statistic is (beta_hat_T - delta) / s_beta_hat_T for any delta; this used to
			# refuse a nonzero delta (an error with assertions on, a bare NA with them off).
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		},
		# @description Randomization p-value for the treatment effect. With
		#   \code{type = NULL} (the default) it is the shared randomization test
		#   (\code{InferenceRandCI$compute_pval(procedure = edi_randomization())}): every redraw refits the
		#   CLMM and the statistic is the treatment estimate. \code{type = "score"} uses the
		#   score statistic at the null fit instead: the CLMM is fit once with the treatment
		#   coefficient fixed at 0, and each redraw costs one inner product (see the class
		#   details). Both are exact randomization tests of the sharp null of no effect; they
		#   use different statistics, so their p-values and power differ.
		# @param r Number of randomization draws (default 501).
		# @param delta Null treatment effect (default 0). Only 0 is supported, for both the default
		#   statistic and \code{type = "score"}; any other value errors: no sharp null exists on the latent
		#   log-odds scale, and shifting the ordinal levels by \code{delta} would test a different hypothesis.
		# @param transform_responses Response transform for the default statistic (see
		#   \code{InferenceRand$compute_pval(procedure = edi_randomization())}); must be \code{"none"} with
		#   \code{type = "score"}.
		# @param na.rm Drop non-finite draws (they are always dropped; see
		#   \code{InferenceRand$compute_pval(procedure = edi_randomization())}).
		# @param show_progress Whether to show progress (default statistic only).
		# @param permutations Optional pre-generated assignment draws: a list with element
		#   \code{w_mat} (an \eqn{n \times r}{n x r} 0/1 matrix, one column per draw), as for
		#   \code{InferenceRand$compute_pval(procedure = edi_randomization())}. \code{NULL} draws them from the
		#   design; both statistics then use the same draws.
		# @param type \code{NULL} (default) or \code{"score"}, the score-at-the-null-fit statistic
		#   shared with every class that offers it (see \code{InferenceRandCI$compute_pval(procedure = edi_randomization())},
		#   v1.1.0-TODO-300). Here its scores are the CLMM's: the posterior mean, over the unit's pair
		#   random intercept, of \eqn{\partial \log p(y_i \mid \eta_i) / \partial \eta_i} at the fit with
		#   the treatment coefficient fixed at 0. Its refusal and failure reasons are
		#   \code{kk_clmm_score_rand_requires_fixed_pairs} (KK21stepwise replay designs and supplied pairings) and
		#   \code{kk_clmm_score_null_fit_unavailable}; on a KK21 replay design it runs with the observed pairs.
		#   The randomization confidence interval does not use it (and is not offered by these classes).
		# @param args_for_type Must be \code{NULL}.
		# @param zero_one_logit_clamp Passed to the default statistic; unused with
		#   \code{type = "score"}.
		# @param alternative \code{"two.sided"} (default), \code{"greater"} or \code{"less"},
		#   with the same tail counts, tie rule and \eqn{(1 + b)/(1 + B)} counting as the
		#   default statistic.
		# @return A p-value.
		compute_rand_two_sided_pval_private = function(r = 501, delta = 0, transform_responses = "none", na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, args_for_type = NULL, zero_one_logit_clamp = .Machine$double.eps, alternative = "two.sided"){
			edi_estimate_type_gate(self, private, "other", "compute_rand_two_sided_pval")
			# Same delta check as the shared method, before either refusal below, so an NA, non-finite or
			# non-scalar delta gets checkmate's error rather than the delta = 0 refusal.
			if (should_run_asserts()) assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			# v1.1.0-TODO-267 (owner 2026-11-24, DECISION-v1.1.0-TODO-267b (d)): the default statistic tests only
			# delta = 0. The shared delta-shift adds delta to the treated subjects' integer levels (1..K become
			# 1, 1 + delta, ...), which is not the null "latent log-odds coefficient = delta" that this estimand
			# needs, and no sharp null exists on that scale; so refuse instead of testing the wrong hypothesis.
			# type = "score" (DECISION-v1.1.0-TODO-267 (a)) is dispatched by the shared method below, which
			# refuses delta != 0 itself (v1.1.0-TODO-300).
			if (!identical(type, "score") && !isTRUE(all.equal(as.numeric(delta), 0))) {
				stop("compute_pval(procedure = edi_randomization()) for the KK CLMM classes tests only delta = 0: there is no sharp ",
					"null on the latent log-odds scale, and shifting the ordinal levels by delta would test a ",
					"different hypothesis.", call. = FALSE)
			}
			# The shared InferenceRandCI method, as pinned before: it dispatches type = "score" to
			# private$compute_score_rand_pval() (v1.1.0-TODO-300) and rejects any other type.
			core_fn = InferenceRandCI$private_methods$compute_rand_two_sided_pval_private
			environment(core_fn) = environment()
			core_fn(r = r, delta = delta, transform_responses = transform_responses, na.rm = na.rm,
				show_progress = show_progress, permutations = permutations, type = type, args_for_type = args_for_type,
				zero_one_logit_clamp = zero_one_logit_clamp, alternative = alternative)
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
			"approximate_bootstrap_distribution_beta_hat_T_private",
			"compute_basic_match_data",
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
			"get_supported_testing_types_impl",
			"compute_treatment_estimate_during_randomization_inference"
		)
	),
	metadata = list(likelihood_tier = "full")
)
#' Ordinal KK CLMM (Proportional Odds / logit link)
#'
#' Cumulative-link random-intercept mixed model for ordinal responses under a
#' KK matching-on-the-fly design, using the logit link (proportional odds):
#' \eqn{\mathrm{logit}(P(Y_i \le k)) = \alpha_k - (\beta_T W_i + X_i^\top
#' \gamma) - b_{g(i)}}, \eqn{b_g \sim N(0, \sigma_b^2)}, where \eqn{g(i)} is
#' subject \eqn{i}'s matched-pair group id (reservoir subjects get singleton
#' groups). \eqn{\exp(\hat\beta_T)} is the (conditional-on-\eqn{b_g}) treatment
#' odds ratio. See
#' \code{\link[EDI:InferenceAbstractKKOrdinalCLMM]{InferenceAbstractKKOrdinalCLMM}}
#' for the shared model-fitting, caching, and likelihood-tier contract common
#' to all four link-function siblings
#' (\code{\link[EDI:InferenceOrdinalKKCLMMProbit]{...Probit}},
#' \code{\link[EDI:InferenceOrdinalKKCLMMCauchit]{...Cauchit}},
#' \code{\link[EDI:InferenceOrdinalKKCLMMCloglog]{...Cloglog}}); this class
#' supplies only the link-function choice (\code{private$clmm_link() ==
#' "logit"}).
#'
#' When the design formed no matched pair (every subject in the reservoir, e.g. a KK
#' design with no covariates) the pair variance is not identified and this class fits
#' \eqn{\sigma_b = 0}, the fixed-effects logit-link cumulative model on all subjects, in every
#' procedure, with a warning of class \code{edi_kk_no_matched_pairs_warning}; see
#' "No matched pairs" in
#' \code{\link[EDI:InferenceAbstractKKOrdinalCLMM]{InferenceAbstractKKOrdinalCLMM}}.
#' @examples
#' seq_des = DesignSeqOneByOneKK14$new(n = 40, response_type = 'ordinal')
#' for (i in 1:40) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(sample(rep(1:4, length.out = 40)))
#' \donttest{
#' inf = InferenceOrdinalKKCLMM$new(seq_des)
#' inf$compute_estimate()
#' }
#' @eval rd_small_sample_section("InferenceOrdinalKKCLMM")
#' @export
InferenceOrdinalKKCLMM = R6::R6Class("InferenceOrdinalKKCLMM",
	lock_objects = FALSE,
	inherit = InferenceAbstractKKOrdinalCLMM,
	public = list(
		#' @description Initialize the logit-link ordinal KK CLMM subclass; see the
		#'   shared ordinal mixed-model contract in
		#'   \code{\link[EDI:InferenceAbstractKKOrdinalCLMM]{InferenceAbstractKKOrdinalCLMM}}.
		#' @param des_obj A completed \code{Design} object.
		#' @param model_formula Optional formula for covariate adjustment.
		#' @param verbose Print messages?
		#' @param smart_cold_start_default Use smart cold start values?
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, model_formula = model_formula, verbose = verbose, smart_cold_start_default = smart_cold_start_default)
		}
	),
	private = list(
		clmm_link = function() "logit"
	)
)
#' Ordinal KK CLMM (Probit link)
#'
#' Cumulative-link random-intercept mixed model for ordinal responses under a
#' KK matching-on-the-fly design, using the probit link:
#' \eqn{\Phi^{-1}(P(Y_i \le k)) = \alpha_k - (\beta_T W_i + X_i^\top \gamma) -
#' b_{g(i)}}, \eqn{b_g \sim N(0, \sigma_b^2)}, where \eqn{\Phi} is the standard
#' normal CDF and \eqn{g(i)} is subject \eqn{i}'s matched-pair group id. Unlike
#' the logit-link sibling, \eqn{\hat\beta_T} here is not an odds-ratio scale
#' parameter; it is the treatment's effect on the latent standard-normal index
#' underlying the ordinal categories. See
#' \code{\link[EDI:InferenceAbstractKKOrdinalCLMM]{InferenceAbstractKKOrdinalCLMM}}
#' for the shared model-fitting, caching, and likelihood-tier contract common
#' to all four link-function siblings; this class supplies only the
#' link-function choice (\code{private$clmm_link() == "probit"}).
#'
#' When the design formed no matched pair (every subject in the reservoir, e.g. a KK
#' design with no covariates) the pair variance is not identified and this class fits
#' \eqn{\sigma_b = 0}, the fixed-effects probit-link cumulative model on all subjects, in every
#' procedure, with a warning of class \code{edi_kk_no_matched_pairs_warning}; see
#' "No matched pairs" in
#' \code{\link[EDI:InferenceAbstractKKOrdinalCLMM]{InferenceAbstractKKOrdinalCLMM}}.
#' @examples
#' seq_des = DesignSeqOneByOneKK14$new(n = 40, response_type = 'ordinal')
#' for (i in 1:40) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(sample(rep(1:4, length.out = 40)))
#' \donttest{
#' inf = InferenceOrdinalKKCLMMProbit$new(seq_des)
#' inf$compute_estimate()
#' }
#' @eval rd_small_sample_section("InferenceOrdinalKKCLMMProbit")
#' @export
InferenceOrdinalKKCLMMProbit = R6::R6Class("InferenceOrdinalKKCLMMProbit",
	lock_objects = FALSE,
	inherit = InferenceAbstractKKOrdinalCLMM,
	public = list(
		#' @description Initialize the probit-link ordinal KK CLMM subclass; see the
		#'   shared ordinal mixed-model contract in
		#'   \code{\link[EDI:InferenceAbstractKKOrdinalCLMM]{InferenceAbstractKKOrdinalCLMM}}.
		#' @param des_obj A completed \code{Design} object.
		#' @param model_formula Optional formula for covariate adjustment.
		#' @param verbose Print messages?
		#' @param smart_cold_start_default Use smart cold start values?
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, model_formula = model_formula, verbose = verbose, smart_cold_start_default = smart_cold_start_default)
		}
	),
	private = list(
		clmm_link = function() "probit"
	)
)
#' Ordinal KK CLMM (Cauchit link)
#'
#' Cumulative-link random-intercept mixed model for ordinal responses under a
#' KK matching-on-the-fly design, using the cauchit (inverse-Cauchy-CDF) link:
#' \eqn{\tan(\pi (P(Y_i \le k) - 1/2)) = \alpha_k - (\beta_T W_i + X_i^\top
#' \gamma) - b_{g(i)}}, \eqn{b_g \sim N(0, \sigma_b^2)}, where \eqn{g(i)} is
#' subject \eqn{i}'s matched-pair group id. The cauchit link's heavy-tailed
#' latent distribution makes it more robust than logit/probit to a small
#' number of subjects near the response's extreme categories. See
#' \code{\link[EDI:InferenceAbstractKKOrdinalCLMM]{InferenceAbstractKKOrdinalCLMM}}
#' for the shared model-fitting, caching, and likelihood-tier contract common
#' to all four link-function siblings; this class supplies only the
#' link-function choice (\code{private$clmm_link() == "cauchit"}).
#' Bayesian bootstrap requests for this link raise a classed unsupported-procedure error.
#'
#' When the design formed no matched pair (every subject in the reservoir, e.g. a KK
#' design with no covariates) the pair variance is not identified and this class fits
#' \eqn{\sigma_b = 0}, the fixed-effects cauchit-link cumulative model on all subjects, in every
#' procedure, with a warning of class \code{edi_kk_no_matched_pairs_warning}; see
#' "No matched pairs" in
#' \code{\link[EDI:InferenceAbstractKKOrdinalCLMM]{InferenceAbstractKKOrdinalCLMM}}.
#'
#' @examples
#' seq_des = DesignSeqOneByOneKK14$new(n = 24, response_type = 'ordinal')
#' for (i in 1:24) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(sample(rep(1:3, length.out = 24)))
#' inf = InferenceOrdinalKKCLMMCauchit$new(seq_des)
#' \donttest{
#' inf$compute_estimate()
#' }
#' @eval rd_small_sample_section("InferenceOrdinalKKCLMMCauchit")
#' @export
InferenceOrdinalKKCLMMCauchit = R6::R6Class("InferenceOrdinalKKCLMMCauchit",
	lock_objects = FALSE,
	inherit = InferenceAbstractKKOrdinalCLMM,
	public = list(
		#' @description Initialize the cauchit-link ordinal KK CLMM subclass; see the
		#'   shared ordinal mixed-model contract in
		#'   \code{\link[EDI:InferenceAbstractKKOrdinalCLMM]{InferenceAbstractKKOrdinalCLMM}}.
		#' @param des_obj A completed \code{Design} object.
		#' @param model_formula Optional formula for covariate adjustment.
		#' @param verbose Print messages?
		#' @param smart_cold_start_default Use smart cold start values?
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, model_formula = model_formula, verbose = verbose, smart_cold_start_default = smart_cold_start_default)
		}
	),
	private = list(
		clmm_link = function() "cauchit"
	)
)
#' Ordinal KK CLMM (Complementary log-log link)
#'
#' Cumulative-link random-intercept mixed model for ordinal responses under a
#' KK matching-on-the-fly design, using the complementary log-log link:
#' \eqn{\log(-\log(1 - P(Y_i \le k))) = \alpha_k - (\beta_T W_i + X_i^\top
#' \gamma) - b_{g(i)}}, \eqn{b_g \sim N(0, \sigma_b^2)}, where \eqn{g(i)} is
#' subject \eqn{i}'s matched-pair group id. Unlike the symmetric logit/probit/
#' cauchit links, the cloglog link is asymmetric, making it appropriate when
#' the ordinal categories arise from an underlying continuous-time
#' proportional-hazards process discretized into intervals. See
#' \code{\link[EDI:InferenceAbstractKKOrdinalCLMM]{InferenceAbstractKKOrdinalCLMM}}
#' for the shared model-fitting, caching, and likelihood-tier contract common
#' to all four link-function siblings; this class supplies only the
#' link-function choice (\code{private$clmm_link() == "cloglog"}).
#' Bayesian bootstrap requests for this link raise a classed unsupported-procedure error.
#'
#' When the design formed no matched pair (every subject in the reservoir, e.g. a KK
#' design with no covariates) the pair variance is not identified and this class fits
#' \eqn{\sigma_b = 0}, the fixed-effects cloglog-link cumulative model on all subjects, in every
#' procedure, with a warning of class \code{edi_kk_no_matched_pairs_warning}; see
#' "No matched pairs" in
#' \code{\link[EDI:InferenceAbstractKKOrdinalCLMM]{InferenceAbstractKKOrdinalCLMM}}.
#' @examples
#' seq_des = DesignSeqOneByOneKK14$new(n = 40, response_type = 'ordinal')
#' for (i in 1:40) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(sample(rep(1:4, length.out = 40)))
#' \donttest{
#' inf = InferenceOrdinalKKCLMMCloglog$new(seq_des)
#' inf$compute_estimate()
#' }
#' @eval rd_small_sample_section("InferenceOrdinalKKCLMMCloglog")
#' @export
InferenceOrdinalKKCLMMCloglog = R6::R6Class("InferenceOrdinalKKCLMMCloglog",
	lock_objects = FALSE,
	inherit = InferenceAbstractKKOrdinalCLMM,
	public = list(
		#' @description Initialize the cloglog-link ordinal KK CLMM subclass; see the
		#'   shared ordinal mixed-model contract in
		#'   \code{\link[EDI:InferenceAbstractKKOrdinalCLMM]{InferenceAbstractKKOrdinalCLMM}}.
		#' @param des_obj A completed \code{Design} object.
		#' @param model_formula Optional formula for covariate adjustment.
		#' @param verbose Print messages?
		#' @param smart_cold_start_default Use smart cold start values?
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, model_formula = model_formula, verbose = verbose, smart_cold_start_default = smart_cold_start_default)
		}
	),
	private = list(
		clmm_link = function() "cloglog"
	)
)
