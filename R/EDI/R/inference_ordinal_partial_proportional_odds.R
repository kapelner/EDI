#' Partial Proportional-Odds Regression Inference for Ordinal Responses
#'
#' @name InferenceOrdinalPartialProportionalOddsRegr
#' @description Fits a \strong{partial} proportional-odds cumulative-logit model
#' for an ordinal response: a subset of covariates named in \code{nonparallel}
#' are allowed a separate coefficient at each cumulative threshold (relaxing the
#' proportional-odds/parallel-lines assumption for exactly those covariates),
#' while every other covariate — including the \strong{treatment} indicator,
#' which is \emph{always} fit as a parallel (proportional) term regardless of
#' \code{nonparallel} — keeps one shared coefficient across all thresholds. The
#' reported treatment effect is therefore always a single proportional
#' (threshold-invariant) log-odds shift, even when other covariates' effects
#' are allowed to vary by threshold. When \code{nonparallel} is empty, fitting
#' uses this package's fast Rcpp full-proportional-odds solver
#' (\code{\link{fast_ordinal_regression_with_var_cpp}}); otherwise it falls back,
#' in order, to \code{VGAM::vglm(family = VGAM::cumulative(parallel = ...))},
#' \code{ordinal::clm(nominal = ...)}, and (only when \code{nonparallel} is
#' empty and the earlier fast/VGAM/clm attempts failed) \code{MASS::polr}. Each
#' fallback requires its corresponding package to be installed; unavailable
#' packages are silently skipped in favor of the next fallback.
#'
#' @details
#' \strong{Information source of the Wald standard error.} The Wald standard
#' error, p-value and confidence interval always use the \emph{observed}
#' information (the negative Hessian of the log-likelihood at the estimate;
#' Efron and Hinkley, 1978), whichever backend fitted: the fast solver and
#' \code{ordinal::clm} report it directly, and for a \code{VGAM::vglm} fit
#' (whose own covariance is the \emph{expected} information from Fisher
#' scoring) it is computed analytically at VGAM's estimate. The estimate is
#' VGAM's either way. Before v1.0.6 the VGAM path reported VGAM's
#' expected-information standard error; on simulated data (40 data sets per
#' \eqn{n}, one nonparallel covariate, four categories) the
#' observed-information treatment SE differs from it by a median of
#' 0.1--0.8\% (at most 5.7\%) at \eqn{n = 40}--\eqn{60}, 0.3\% (at most
#' 1.6\%) at \eqn{n = 100} and 0.2\% (at most 0.9\%) at \eqn{n = 300}, with
#' every estimate unchanged. If the observed information at
#' VGAM's estimate is not positive definite (VGAM did not stop at a maximum of
#' the likelihood), the VGAM fit has no standard error and the cascade moves
#' on to \code{ordinal::clm} for the estimate and its (observed-information)
#' standard error; the expected information is never used as a substitute.
#' Bootstrap-weighted refits report no standard error on any backend.
#'
#' @references Efron, B., and Hinkley, D. V. (1978). "Assessing the Accuracy
#'   of the Maximum Likelihood Estimator: Observed Versus Expected Fisher
#'   Information." \emph{Biometrika}, 65(3), 457-483,
#'   \doi{10.1093/biomet/65.3.457}, for the observed-information standard
#'   error. Peterson, B., and Harrell, F. E. (1990). "Partial Proportional
#'   Odds Models for Ordinal Response Variables." \emph{Journal of the Royal
#'   Statistical Society, Series C (Applied Statistics)}, 39(2), 205-217,
#'   \doi{10.2307/2347760}, for the partial (non-parallel-covariate)
#'   proportional-odds model fit here. McCullagh, P. (1980). "Regression
#'   Models for Ordinal Data." \emph{Journal of the Royal Statistical
#'   Society, Series B}, 42(2), 109-127,
#'   \doi{10.1111/j.2517-6161.1980.tb01109.x}, for the full proportional-odds
#'   model this generalizes (see
#'   \code{\link[EDI:InferenceOrdinalPropOddsRegr]{InferenceOrdinalPropOddsRegr}}).
#' @inheritSection InferenceContinOLS Blocking designs
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged); p-values at \code{delta = 0} only, so
#' \code{delta != 0} and transformed responses are refused.
#' Here the null fit is the partial proportional-odds model without the
#' treatment (a parallel term), the \code{nonparallel} covariates keeping one
#' coefficient per threshold, fitted in C++ (also when the class's own fit uses
#' \code{VGAM} or \code{ordinal}); \eqn{r_i} is the derivative of unit \eqn{i}'s
#' log-likelihood in its linear predictor at that fit.
#' @eval rd_small_sample_section("InferenceOrdinalPartialProportionalOddsRegr")
#' @examples
#' \donttest{
#' set.seed(1)
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 30, response_type = 'ordinal')
#' for (i in 1:30) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(sample(1:4, 30, replace = TRUE))
#' inf = InferenceOrdinalPartialProportionalOddsRegr$new(seq_des)
#' inf$compute_estimate()
#' }
#' @export
InferenceOrdinalPartialProportionalOddsRegr = define_inference_class(
	classname = "InferenceOrdinalPartialProportionalOddsRegr",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald"
	),
	public = list(
		#' @description Initialize partial proportional-odds ordinal regression
		#'   inference for a completed design with an ordinal, uncensored response.
		#' @param des_obj A completed \code{DesignSeqOneByOne} object with an ordinal
		#'   response.
		#' @param nonparallel Names of covariates (not including \code{"treatment"},
		#'   which is always fit as a parallel/proportional term) allowed a separate
		#'   coefficient at each cumulative threshold, relaxing the proportional-odds
		#'   assumption for those covariates specifically. Unknown covariate names
		#'   raise an error.
		#' @param model_formula Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose Whether to print progress messages.
		#' @param smart_cold_start_default Whether to use smart cold start values by default.
		#' @param harden Whether to apply robustness measures.
		#' @template return-new
		initialize = function(des_obj, verbose = FALSE, harden = TRUE, model_formula = NULL, nonparallel = character(0), smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, harden = harden, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
				assertCharacter(nonparallel, any.missing = FALSE, null.ok = TRUE)
			}
			if ("treatment" %in% nonparallel) {
				warning("'treatment' in `nonparallel` is ignored: the treatment effect is always fit as a single parallel (proportional-odds) term.", call. = FALSE)
				nonparallel = setdiff(nonparallel, "treatment")
			}
			if (length(nonparallel)) {
				unknown = setdiff(nonparallel, colnames(private$ppo_covariate_matrix()))
				if (length(unknown)) {
					stop("Unknown covariates in `nonparallel`: ", paste(unknown, collapse = ", "), call. = FALSE)
				}
			}
			private$nonparallel = unique(nonparallel)
		},

		#' @description Retrieves the estimated (always-parallel) treatment
		#'   log-odds shift from the partial proportional-odds fit (see class
		#'   documentation for the fitting backend cascade).
		#'
		#' @return The estimated treatment effect.
		#' @param estimate_only If TRUE, skip variance component calculations.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		#' @description Recomputes the partial-proportional-odds treatment estimate
		#'   under subject/block bootstrap weights, used by the Bayesian bootstrap
		#'   and related weighted-resampling machinery. If the weights are
		#'   effectively constant, short-circuits to the unweighted
		#'   \code{$compute_estimate(estimate_only = TRUE)}. Otherwise refits with
		#'   weights via the same backend cascade as the unweighted fit
		#'   (\code{VGAM}/\code{ordinal}/\code{MASS::polr}, each weighted), and if
		#'   \strong{all} of those fail, tries a weighted proportional-odds
		#'   surrogate (\code{MASS::polr} with a logistic link). If that fails,
		#'   it fits weighted least squares on the numeric category codes
		#'   (EDI's native kernel). All weighted paths return \code{NA} for
		#'   the standard error (\code{s_beta_hat_T}), regardless of \code{estimate_only}.
		#' @param subject_or_block_weights Subject-, block-, cluster-, or matched-set
		#'   bootstrap weights.
		#' @param estimate_only Present for interface parity; this method never
		#'   computes variance components regardless of its value.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			if (weights_are_effectively_constant(row_weights)) {
				beta_hat_T = as.numeric(self$compute_estimate(estimate_only = TRUE))[1L]
				if (is.finite(beta_hat_T)) {
					private$cached_values$beta_hat_T = beta_hat_T
					private$cached_values$s_beta_hat_T = NA_real_
					return(private$cached_values$beta_hat_T)
				}
			}
			X_cov = private$ppo_covariate_matrix()
			fit = private$fit_partial_proportional_odds_from_covariates_weighted(X_cov, row_weights)
			private$cached_values$beta_hat_T = if (is.null(fit)) NA_real_ else as.numeric(fit$beta)
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$beta_hat_T
		},




		#' @description Diagnostic helper for performance investigation: runs the
		#'   same computation as \code{$compute_pval(procedure = edi_wald())} (fit the
		#'   partial proportional-odds model requiring a standard error, cache the
		#'   estimate/SE/df, compute the two-sided Wald p-value) but separately
		#'   times each of the three stages — model fit, cache materialization, and
		#'   final p-value arithmetic — via \code{proc.time()}. If the fit fails or
		#'   has no usable standard error, returns immediately with only
		#'   \code{fit_time} populated and every other timing/result field
		#'   \code{NA}.
		#'
		#' @param delta Null treatment effect to test.
		#'
		#' @return A named list: \code{fit_time}, \code{cache_time},
		#'   \code{pval_math_time}, \code{total_time} (all in seconds), \code{pval},
		#'   \code{beta_hat_T}, and \code{s_beta_hat_T}.
		benchmark_asymp_two_sided_pval_breakdown = function(delta = 0){
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
				}

				# v1.0.7-TODO-148: time a cold refit and leave the object as it was. The
				# breakdown used to refit from the warm start, so it returned a different
				# estimate from the public methods and wrote it into the cache.
				saved_state = list(
					cached_values = private$cached_values,
					best_X_colnames = private$best_X_colnames,
					fit_warm_start = private$fit_warm_start,
					fit_warm_start_fisher = private$fit_warm_start_fisher,
					fit_warm_start_type = private$fit_warm_start_type,
					fit_warm_start_weights = private$fit_warm_start_weights
				)
				on.exit({
					for (nm in names(saved_state)) private[[nm]] = saved_state[[nm]]
				}, add = TRUE)
				private$fit_warm_start = NULL
				private$fit_warm_start_fisher = NULL
				private$fit_warm_start_type = NULL
				private$fit_warm_start_weights = NULL

				t0 = proc.time()[["elapsed"]]
				fit = private$fit_partial_proportional_odds(require_se = TRUE)
				fit_time = round(proc.time()[["elapsed"]] - t0, 6)

				if (is.null(fit) || !private$ppo_fit_is_usable(fit, require_se = TRUE)){
					return(list(
						fit_time = fit_time,
						cache_time = NA_real_,
						pval_math_time = NA_real_,
						total_time = fit_time,
						pval = NA_real_,
						beta_hat_T = NA_real_,
						s_beta_hat_T = NA_real_
					))
				}

			t1 = proc.time()[["elapsed"]]
			private$cached_values$beta_hat_T = fit$beta
			private$cached_values$s_beta_hat_T = fit$se
			private$cached_values$df = NA_real_
			cache_time = round(proc.time()[["elapsed"]] - t1, 6)

			t2 = proc.time()[["elapsed"]]
			pval = private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
			pval_math_time = round(proc.time()[["elapsed"]] - t2, 6)

			list(
				fit_time = fit_time,
				cache_time = cache_time,
				pval_math_time = pval_math_time,
				total_time = round(fit_time + cache_time + pval_math_time, 6),
				pval = pval,
				beta_hat_T = private$cached_values$beta_hat_T,
				s_beta_hat_T = private$cached_values$s_beta_hat_T
			)
		}
	),
	private = list(
		# v1.1.0-TODO-294 plan TODO-5: edi_wald(se = "HC0" / "HC1" / CR0a / CR0b / CR1): the fit's parameters mapped into
		# the C++ kernels (get_partial_proportional_odds_sandwich_parts_cpp(): alpha_k + x_np'gamma_k - x_par'beta, the
		# ordinal::clm nominal-effects form; get_ordinal_regression_sandwich_parts_cpp() for a proportional-odds fit), its
		# per-unit scores and inverse observed information. The fit backends record their parameters
		# (sandwich_inputs: the fast solver, VGAM, clm, polr).
		wald_likelihood_parts = function(){
			private$shared(estimate_only = FALSE)
			inp = private$cached_values$ppo_sandwich_inputs
			if (is.null(inp)) return(list(na_reason = "sandwich_parts_unavailable_for_fit_backend"))
			sp = tryCatch(if (identical(inp$kind, "po")) {
				get_ordinal_regression_sandwich_parts_cpp(as.matrix(inp$X), as.numeric(inp$y), as.numeric(inp$params))
			} else {
				get_partial_proportional_odds_sandwich_parts_cpp(as.matrix(inp$X_parallel), as.matrix(inp$X_nonparallel),
					as.numeric(inp$y), as.numeric(inp$params), "logit")
			}, error = function(e) NULL)
			if (is.null(sp)) return(edi_wald_likelihood_parts(private, NULL))
			edi_wald_likelihood_parts(private, sp, j = as.integer(inp$j)[1L])
		},
		wald_sandwich_default_unavailable = function(){
			private$shared(estimate_only = FALSE)
			is.null(private$cached_values$ppo_sandwich_inputs)
		},
		nonparallel = character(0),
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-6): the score randomization hook read by
		# the shared compute_score_rand_pval(). Null fit: the partial proportional-odds model without the treatment (a
		# parallel term), the nonparallel covariates keeping one coefficient per threshold, fitted in C++ (the
		# proportional-odds kernel's fit as the start, then damped Newton on the partial model; the class's own fit
		# uses VGAM / ordinal when `nonparallel` is non-empty, and the null fit does not, as DECISION-v1.1.0-TODO-300j);
		# r_i = d log P(Y_i = y_i) / d eta_i (ordinal_null_unit_scores_cpp("cumulative", X_nonparallel = ...)).
		rand_score_residuals = function() ordinal_rand_score_cached(private,
			paste0("cumulative|logit|nonparallel=", paste(sort(private$nonparallel), collapse = ",")),
			function() ordinal_rand_score_cumulative(private, "logit", nonparallel = private$nonparallel)),

		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			if (is.null(private$best_X_colnames)){
				private$shared(estimate_only = TRUE)
			}
			if (is.null(private$best_X_colnames)){
				return(self$compute_estimate(estimate_only = estimate_only))
			}

			X_cols = private$best_X_colnames
			X_data = private$get_X()

			X_cov = if (length(X_cols) == 0L){
				matrix(0, nrow = private$n, ncol = 0)
			} else {
				X_data[, intersect(X_cols, colnames(X_data)), drop = FALSE]
			}

			fit = private$fit_partial_proportional_odds_from_covariates(X_cov)
			if (is.null(fit) || !is.finite(fit$beta)){
				return(NA_real_)
			}
			as.numeric(fit$beta)
		},

		ppo_covariate_matrix = function(){
			X_cov = private$get_X()
			if (is.null(X_cov) || length(X_cov) == 0L) {
				return(matrix(0, nrow = private$n, ncol = 0))
			}
			as.matrix(X_cov)
		},

			shared = function(estimate_only = FALSE){
				if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
				if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))

				fit = private$fit_partial_proportional_odds(require_se = !estimate_only)
				if (is.null(fit) || !is.finite(fit$beta)){
					if (!estimate_only) {
						estimate_fit = private$fit_partial_proportional_odds(require_se = FALSE)
						if (!is.null(estimate_fit) && is.finite(estimate_fit$beta)) {
							private$cached_values$beta_hat_T = estimate_fit$beta
							private$cached_values$df = NA_real_
							private$cache_nonestimable_se("ppor_standard_error_unavailable")
						} else {
							private$cache_nonestimable_estimate("ppor_fit_unavailable")
							private$cached_values$df = NA_real_
						}
					} else {
						private$cache_nonestimable_estimate("ppor_fit_unavailable")
					}
					return(invisible(NULL))
				}

				private$cached_values$beta_hat_T = fit$beta
				private$cached_values$s_beta_hat_T = fit$se
				private$cached_values$df = NA_real_
				# v1.1.0-TODO-294 plan TODO-5: the fit's parameters for edi_wald()'s sandwich types (NULL from a backend
				# that does not record them)
				private$cached_values$ppo_sandwich_inputs = fit$sandwich_inputs
				if (!estimate_only && !private$has_finite_se()) {
					private$cache_nonestimable_se("ppor_standard_error_unavailable")
				} else {
					private$clear_nonestimable_state()
				}
			},

		has_finite_se = function(){
			is.finite(private$cached_values$s_beta_hat_T) &&
				private$cached_values$s_beta_hat_T > 0
		},
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			private$cached_values$s_beta_hat_T %||% NA_real_
		},
		get_degrees_of_freedom = function(){
			private$shared(estimate_only = FALSE)
			private$cached_values$df %||% NA_real_
		},

			missing_asymp_pval = function(reason = "ppor_standard_error_unavailable"){
				if (isTRUE(private$harden)) {
					private$cache_nonestimable_se(reason)
					return(NA_real_)
				}
				stop("Partial proportional-odds regression could not compute a finite model-based standard error.", call. = FALSE)
			},

			missing_asymp_ci = function(alpha = 0.05, reason = "ppor_standard_error_unavailable"){
				if (isTRUE(private$harden)) {
					private$cache_nonestimable_se(reason)
					ci = edi_na_ci(alpha)
					names(ci) = edi_ci_names(alpha)
					return(ci)
				}
				stop("Partial proportional-odds regression could not compute a finite model-based standard error.", call. = FALSE)
			},

			fit_partial_proportional_odds = function(require_se = FALSE){
				X_cov = private$ppo_covariate_matrix()
				X_full = cbind(treatment = private$w, X_cov)
				attempt = private$fit_with_hardened_qr_column_dropping(implicit_intercept = TRUE, 
					X_full = X_full,
					required_cols = 1L,
					fit_fun = function(X_fit){
						X_cov_fit = X_fit[, -1, drop = FALSE]
						private$fit_partial_proportional_odds_from_covariates(X_cov_fit, require_se = require_se)
					},
					fit_ok = function(fit, X_fit, keep){
						private$ppo_fit_is_usable(fit, require_se = require_se)
					}
				)
				if (!private$ppo_fit_is_usable(attempt$fit, require_se = require_se)) return(NULL)
				if (!is.null(attempt$fit)){
					private$best_X_colnames = setdiff(colnames(attempt$X), "treatment")
				}
				attempt$fit
			},

			ppo_fit_is_usable = function(fit, require_se = FALSE){
				!is.null(fit) &&
					is.finite(fit$beta) &&
					(!isTRUE(require_se) || (is.finite(fit$se) && fit$se > 0))
			},

			fit_partial_proportional_odds_from_covariates = function(X_cov, require_se = FALSE){
				covar_names = colnames(X_cov)
				if (is.null(covar_names)) covar_names = character(0)
				nonparallel_covars = intersect(private$nonparallel, covar_names)
				parallel_covars = setdiff(covar_names, nonparallel_covars)

				if (length(nonparallel_covars) == 0){
					fit = private$fit_fast_proportional_odds(X_cov)
					if (private$ppo_fit_is_usable(fit, require_se = require_se)) return(fit)
				}

			dat = data.frame(
				y = ordered(private$y, levels = sort(unique(private$y))),
				treatment = private$w,
				as.data.frame(X_cov, check.names = FALSE),
				check.names = FALSE
			)
			if (nlevels(dat$y) < 2) return(NULL)

				fit = private$fit_vgam(dat, parallel_covars, nonparallel_covars)
				if (private$ppo_fit_is_usable(fit, require_se = require_se)) return(fit)

				fit = private$fit_clm(dat, parallel_covars, nonparallel_covars)
				if (private$ppo_fit_is_usable(fit, require_se = require_se)) return(fit)

				fit = private$fit_polr(dat, parallel_covars, nonparallel_covars)
				if (private$ppo_fit_is_usable(fit, require_se = require_se)) return(fit)

				NULL
			},
		fit_partial_proportional_odds_from_covariates_weighted = function(X_cov, row_weights){
			covar_names = colnames(X_cov)
			if (is.null(covar_names)) covar_names = character(0)
			nonparallel_covars = intersect(private$nonparallel, covar_names)
			parallel_covars = setdiff(covar_names, nonparallel_covars)
			if (length(nonparallel_covars) == 0){
				fit = private$fit_fast_proportional_odds_weighted(X_cov, row_weights)
				if (!is.null(fit)) return(fit)
			}
			dat = data.frame(
				y = ordered(private$y, levels = sort(unique(private$y))),
				treatment = private$w,
				as.data.frame(X_cov, check.names = FALSE),
				.bootstrap_weight__ = as.numeric(row_weights),
				check.names = FALSE
			)
			ok = is.finite(dat$.bootstrap_weight__) & dat$.bootstrap_weight__ > 0
			dat = dat[ok, , drop = FALSE]
			if (nrow(dat) == 0L || nlevels(dat$y) < 2) return(NULL)
			fit = private$fit_vgam_weighted(dat, parallel_covars, nonparallel_covars)
			if (!is.null(fit)) return(fit)
			fit = private$fit_clm_weighted(dat, parallel_covars, nonparallel_covars)
			if (!is.null(fit)) return(fit)
			fit = private$fit_polr_weighted(dat, parallel_covars, nonparallel_covars)
			if (!is.null(fit)) return(fit)
			sur = weighted_ordinal_bootstrap_surrogate_fit(
				X = cbind(treatment = dat$treatment, as.matrix(dat[, setdiff(colnames(dat), c("y", "treatment", ".bootstrap_weight__")), drop = FALSE])),
				y = as.integer(dat$y),
				row_weights = dat$.bootstrap_weight__,
				method = "logistic"
			)
			if (is.null(sur)) return(NULL)
			list(beta = as.numeric(sur$beta_hat), se = NA_real_)
		},

		fit_fast_proportional_odds = function(X_cov){
			X_fit = cbind(treatment = private$w, X_cov)
			if (is.null(dim(X_fit))){
				X_fit = matrix(X_fit, ncol = 1)
				colnames(X_fit) = "treatment"
			}

			X_fit = private$center_scale_covariates(X_fit)
			start_len = ncol(X_fit) + nlevels(ordered(private$y)) - 1L
			# Through ordinal_fit_scaled() for the optimizer setting and the Newton polish (v1.0.7-TODO-148).
			res = tryCatch(
				ordinal_fit_scaled(fast_ordinal_regression_with_var_cpp,
					X = X_fit,
					y = as.numeric(private$y),
					warm_start_params = private$get_fit_warm_start_for_length("params", start_len),
					warm_start_fisher_info = private$get_fit_warm_start_fisher(start_len)
				),
				error = function(e) NULL
			)
			if (is.null(res) || length(res$b) < 1 || !is.finite(res$b[1]) || (!is.null(res$converged) && !isTRUE(res$converged))){
				return(NULL)
			}
			private$set_fit_warm_start(as.numeric(res$params), "params", fisher = res$observed_information)

			se_beta = if (is.finite(res$ssq_b_j) && res$ssq_b_j > 0) {
				sqrt(res$ssq_b_j)
			} else {
				NA_real_
			}

			# v1.1.0-TODO-294 plan TODO-5: the proportional-odds fit for edi_wald()'s sandwich types, at its own
			# (centred / scaled covariate) parameterization; the treatment column is not rescaled, so its sandwich
			# variance is the same as on the raw covariates
			params = as.numeric(res$params)
			list(beta = as.numeric(res$b[1]), se = se_beta,
				sandwich_inputs = list(kind = "po", X = X_fit, y = as.numeric(private$y), params = params,
					j = length(params) - ncol(X_fit) + 1L))
		},
		fit_fast_proportional_odds_weighted = function(X_cov, row_weights){
			X_fit = cbind(treatment = private$w, X_cov)
			if (is.null(dim(X_fit))){
				X_fit = matrix(X_fit, ncol = 1)
				colnames(X_fit) = "treatment"
			}
			ok = is.finite(row_weights) & row_weights > 0 & is.finite(as.numeric(private$y))
			if (!any(ok)) return(NULL)
			X_fit = private$center_scale_covariates(X_fit[ok, , drop = FALSE])
			y_fit = as.numeric(private$y[ok])
			w_fit = as.numeric(row_weights[ok])
			start_len = ncol(X_fit) + length(sort(unique(y_fit))) - 1L
			res = tryCatch(
				ordinal_fit_scaled(fast_ordinal_regression_weighted_cpp,
					X = X_fit,
					y = y_fit,
					weights = w_fit,
					warm_start_params = private$get_fit_warm_start_for_length("params", start_len),
					warm_start_fisher_info = private$get_fit_warm_start_fisher(start_len)
				),
				error = function(e) NULL
			)
			if (is.null(res) || length(res$b) < 1 || !is.finite(res$b[1])) return(NULL)
			if (!is.null(res$converged) && !isTRUE(res$converged)) return(NULL)
			list(beta = as.numeric(res$b[1]), se = NA_real_)
		},

		# Centers and scales every covariate column (all but column 1, the
		# treatment indicator) before the fast solver. The solver's tolerance is
		# not scale-invariant: on uncentred covariates (e.g. mean 100) it stops
		# early while still reporting converged = TRUE and returns a treatment
		# coefficient that is off by up to ~0.7 (TODO-107). Centering/scaling the
		# OTHER columns leaves the treatment coefficient and its SE unchanged.
		center_scale_covariates = function(X_fit){
			if (ncol(X_fit) < 2L) return(X_fit)
			cols = 2:ncol(X_fit)
			for (j in cols){
				v = X_fit[, j]
				m = mean(v)
				s = edi_sd(v)
				if (!is.finite(s) || s < 1e-12) s = 1
				X_fit[, j] = (v - m) / s
			}
			X_fit
		},

		main_formula = function(term_names){
			stats::reformulate(termlabels = term_names, response = "y")
		},

		parallel_formula = function(term_names){
			stats::reformulate(termlabels = term_names)
		},

		extract_common_treatment_fit = function(mod, coef_getter, vcov_getter){
			coefs = tryCatch(coef_getter(mod), error = function(e) NULL)
			if (is.null(coefs) || !"treatment" %in% names(coefs)) return(NULL)

			beta_hat = as.numeric(coefs[["treatment"]])
			var_beta = tryCatch(
				vcov_getter(mod)["treatment", "treatment"],
				error = function(e) NA_real_
			)
			se_beta = if (is.finite(var_beta) && var_beta > 0) sqrt(var_beta) else NA_real_

			list(beta = beta_hat, se = se_beta)
		},

		fit_vgam = function(dat, parallel_covars, nonparallel_covars){
			if (!check_package_installed("VGAM")) return(NULL)

			all_terms = unique(c("treatment", parallel_covars, nonparallel_covars))
			# When every term is parallel, VGAM::cumulative()'s formula-based
			# `parallel = ~a+b+c` spec is semantically equivalent to `parallel =
			# TRUE` but numerically more fragile for this model (confirmed:
			# IRLS can terminate early on "half-step sizes are very small" and
			# land several percent off the formula route's own correctly-
			# converged value under `parallel = TRUE`, even on unweighted
			# data). Use the boolean form whenever there is no nonparallel
			# split to express.
			parallel_spec = private$vgam_parallel_spec(nonparallel_covars)

			mod = tryCatch(
				suppressWarnings(
					VGAM::vglm(
						formula = private$main_formula(all_terms),
						family = VGAM::cumulative(
							link = "logitlink",
							parallel = parallel_spec
						),
						data = dat,
						trace = FALSE,
						model = FALSE
					)
				),
				error = function(e) NULL
			)
			if (is.null(mod)) return(NULL)

			out = private$extract_common_treatment_fit(
				mod,
				coef_getter = VGAM::Coef,
				vcov_getter = VGAM::vcov
			)
			# VGAM's vcov is the expected information (Fisher scoring). The
			# published Wald SE is the observed information at VGAM's estimate,
			# as for the fast solver and clm (v1.0.6-TODO-156 item 3, owner
			# decision 2026-11-20). If the observed information is not positive
			# definite (VGAM did not stop at a maximum) the SE is NA, and a
			# caller that needs an SE falls through to clm.
			if (!is.null(out)) {
				out$se = ordinal_partial_po_vgam_observed_se(mod, dat, all_terms, nonparallel_covars)
				# v1.1.0-TODO-294 plan TODO-5: VGAM's fit in the C++ partial-proportional-odds parameterization
				out$sandwich_inputs = ordinal_partial_po_vgam_params(mod, dat, all_terms, nonparallel_covars)
			}
			private$finalize_vgam_fit(out, mod)
		},
		fit_vgam_weighted = function(dat, parallel_covars, nonparallel_covars){
			if (!check_package_installed("VGAM")) return(NULL)
			all_terms = unique(c("treatment", parallel_covars, nonparallel_covars))
			# See fit_vgam()'s identical comment: prefer the boolean `parallel =
			# TRUE` over the equivalent-but-more-fragile formula form whenever
			# there is no nonparallel split to express.
			parallel_spec = private$vgam_parallel_spec(nonparallel_covars)
			mod = tryCatch(
				suppressWarnings(
					VGAM::vglm(
						formula = private$main_formula(all_terms),
						family = VGAM::cumulative(link = "logitlink", parallel = parallel_spec),
						data = dat,
						weights = .bootstrap_weight__,
						trace = FALSE,
						model = FALSE
					)
				),
				error = function(e) NULL
			)
			if (is.null(mod)) return(NULL)
			out = private$finalize_vgam_fit(
				private$extract_common_treatment_fit(mod, coef_getter = VGAM::Coef, vcov_getter = VGAM::vcov),
				mod
			)
			if (is.null(out)) return(NULL)
			out$se = NA_real_
			out
		},

		# VGAM::cumulative() models logit P(Y <= j) = alpha_j + beta' x, whereas
		# the fast solver, ordinal::clm and MASS::polr use alpha_j - beta' x.
		# The VGAM treatment coefficient is therefore negated (the SE is
		# unchanged) so every backend reports the same sign. TODO-107.
		# A fit with a non-finite log-likelihood or a numerically-zero SE (the
		# signature of a degenerate/unidentified VGAM fit) is rejected so the
		# cascade falls through to clm/polr instead of reporting a ~1e-6-wide CI.
		finalize_vgam_fit = function(out, mod){
			if (is.null(out)) return(NULL)
			ll = tryCatch(as.numeric(VGAM::logLik(mod)), error = function(e) NA_real_)
			if (length(ll) != 1L || !is.finite(ll)) return(NULL)
			if (is.finite(out$se) && out$se < 1e-6) return(NULL)
			out$beta = -out$beta
			out
		},

		# `parallel = FALSE ~ <nonparallel terms>` frees ONLY the named
		# covariates across thresholds; every other term (treatment included)
		# stays parallel and the intercepts keep their per-threshold values.
		# The previous `parallel = ~ treatment + <parallel covars>` also made the
		# intercepts parallel, which degenerates the fit (TODO-107).
		vgam_parallel_spec = function(nonparallel_covars){
			if (length(nonparallel_covars) == 0L) return(TRUE)
			rhs = stats::reformulate(termlabels = nonparallel_covars)[[2L]]
			f = stats::as.formula(call("~", FALSE, rhs), env = baseenv())
			f
		},

		fit_clm = function(dat, parallel_covars, nonparallel_covars){
			if (!check_package_installed("ordinal")) return(NULL)

			main_terms = unique(c("treatment", parallel_covars))
			nominal_form = if (length(nonparallel_covars) == 0) {
				NULL
			} else {
				stats::reformulate(termlabels = nonparallel_covars)
			}

			mod = tryCatch(
				suppressWarnings(
					ordinal::clm(
						formula = private$main_formula(main_terms),
						nominal = nominal_form,
						data = dat,
						link = "logit",
						Hess = TRUE
					)
				),
				error = function(e) NULL
			)
			if (is.null(mod)) return(NULL)

			out = private$extract_common_treatment_fit(
				mod,
				coef_getter = stats::coef,
				vcov_getter = stats::vcov
			)
			# v1.1.0-TODO-294 plan TODO-5: clm's nominal-effects fit in the C++ parameterization (by name)
			if (!is.null(out)) out$sandwich_inputs = ordinal_partial_po_clm_params(mod, dat, main_terms, nonparallel_covars)
			out
		},
		fit_clm_weighted = function(dat, parallel_covars, nonparallel_covars){
			if (!check_package_installed("ordinal")) return(NULL)
			main_terms = unique(c("treatment", parallel_covars))
			nominal_form = if (length(nonparallel_covars) == 0) NULL else stats::reformulate(termlabels = nonparallel_covars)
			mod = tryCatch(
				suppressWarnings(
					ordinal::clm(
						formula = private$main_formula(main_terms),
						nominal = nominal_form,
						data = dat,
						link = "logit",
						weights = .bootstrap_weight__,
						Hess = FALSE
					)
				),
				error = function(e) NULL
			)
			if (is.null(mod)) return(NULL)
			out = private$extract_common_treatment_fit(mod, coef_getter = stats::coef, vcov_getter = stats::vcov)
			if (is.null(out)) return(NULL)
			out$se = NA_real_
			out
		},

		fit_polr = function(dat, parallel_covars, nonparallel_covars){
			if (length(nonparallel_covars) > 0) return(NULL)
			main_terms = unique(c("treatment", parallel_covars))
			mod = tryCatch(
				suppressWarnings(
					MASS::polr(
						formula = private$main_formula(main_terms),
						data = dat,
						method = "logistic",
						Hess = TRUE
					)
				),
				error = function(e) NULL
			)
			if (is.null(mod)) return(NULL)

			out = private$extract_common_treatment_fit(
				mod,
				coef_getter = stats::coef,
				vcov_getter = stats::vcov
			)
			# v1.1.0-TODO-294 plan TODO-5: polr's logit P(Y <= k) = zeta_k - x'beta is the C++ proportional-odds
			# parameterization (thresholds first)
			if (!is.null(out)) {
				cf = tryCatch(stats::coef(mod), error = function(e) NULL)
				zeta = tryCatch(as.numeric(mod$zeta), error = function(e) NULL)
				if (!is.null(cf) && !is.null(zeta) && all(main_terms %in% names(cf))) {
					out$sandwich_inputs = list(kind = "po", X = as.matrix(dat[, main_terms, drop = FALSE]), y = as.numeric(as.integer(dat$y)),
						params = c(zeta, unname(cf[main_terms])), j = length(zeta) + which(main_terms == "treatment"))
				}
			}
			out
		},
		fit_polr_weighted = function(dat, parallel_covars, nonparallel_covars){
			if (length(nonparallel_covars) > 0) return(NULL)
			main_terms = unique(c("treatment", parallel_covars))
			mod = tryCatch(
				suppressWarnings(
					MASS::polr(
						formula = private$main_formula(main_terms),
						data = dat,
						method = "logistic",
						# model.frame evaluates weights in the data and formula
						# environments; dat is local to this method, but the
						# weight column is present in the supplied data frame.
						weights = .bootstrap_weight__,
						Hess = FALSE,
						control = list(reltol = 1e-10)
					)
				),
				error = function(e) NULL
			)
			if (is.null(mod)) return(NULL)
			out = private$extract_common_treatment_fit(mod, coef_getter = stats::coef, vcov_getter = stats::vcov)
			if (is.null(out)) return(NULL)
			out$se = NA_real_
			out
		},
		# Pinned, not a function literal: a `#'` block here would land on the next method's section.
		# @description Uses the shared randomization two-sided p-value contract; see
		#   \code{\link[EDI:InferenceRand]{InferenceRand}}.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
			# @description Computes a Wald-style confidence interval for the
			#   treatment log-odds shift, using the model-based standard error
			#   from whichever backend (fast Rcpp solver, \code{VGAM},
			#   \code{ordinal}, or \code{MASS::polr}) successfully fit the
			#   unweighted model (see class documentation). If that standard
			#   error is unavailable (\code{NA}, non-finite, or 0) — e.g. because
			#   the fit succeeded via a fallback path that doesn't report one —
			#   the interval is explicitly marked non-estimable
			#   (\code{c(NA, NA)}) when \code{private$harden} is \code{TRUE}, or
			#   raises an error otherwise, rather than silently returning a
			#   misleading result. Identical to \code{$compute_ci(procedure = edi_wald())}.
			# @param alpha Significance level for the interval.
			#
			# @return A confidence interval for the treatment effect.
			compute_asymp_confidence_interval_private = function(alpha = 0.05){
				edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
				if (should_run_asserts()) {
					assertNumeric(
						alpha,
						len = 1,
						lower = .Machine$double.xmin,
						upper = 1 - .Machine$double.eps,
						any.missing = FALSE
					)
				}
				private$shared()
				if (!private$has_finite_se()){
					return(private$missing_asymp_ci(alpha))
				}
				private$compute_z_or_t_ci_from_s_and_df(alpha)
			},
			# @description Computes a Wald-style two-sided p-value testing
			#   \eqn{H_0: \beta_T = \code{delta}}, using the same model-based
			#   standard error as \code{$compute_ci()}; if
			#   unavailable, marked non-estimable (\code{NA}) or an error is
			#   raised, per \code{private$harden} — see that method's
			#   documentation. Identical to \code{$compute_pval(procedure = edi_wald())}.
			# @param delta Null treatment effect to test.
			#
			# @return A two-sided p-value.
			compute_asymp_two_sided_pval_private = function(delta = 0){
				edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
				if (should_run_asserts()) {
					assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
				}
				private$shared()
				if (!private$has_finite_se()){
					return(private$missing_asymp_pval())
				}
				private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
			},
			# @description Identical to \code{$compute_ci()};
			#   provided as an explicit alias for callers that want to name the
			#   Wald method directly rather than via the generic "asymptotic"
			#   dispatch.
			# @param alpha Significance level for the interval.
			#
			# @return A confidence interval for the treatment effect.
			compute_wald_confidence_interval_private = function(alpha = 0.05){
				edi_estimate_type_gate(self, private, "wald", "compute_wald_confidence_interval")
				if (should_run_asserts()) {
					assertNumeric(
						alpha,
						len = 1,
						lower = .Machine$double.xmin,
						upper = 1 - .Machine$double.eps,
						any.missing = FALSE
					)
				}
				private$shared()
				if (!private$has_finite_se()){
					return(private$missing_asymp_ci(alpha))
				}
				private$compute_z_or_t_ci_from_s_and_df(alpha)
			},
			# @description Identical to \code{$compute_pval()};
			#   provided as an explicit alias for callers that want to name the
			#   Wald method directly rather than via the generic "asymptotic"
			#   dispatch.
			# @param delta Null treatment effect to test.
			#
			# @return A two-sided p-value.
			compute_wald_two_sided_pval_private = function(delta = 0){
				edi_estimate_type_gate(self, private, "wald", "compute_wald_two_sided_pval")
				if (should_run_asserts()) {
					assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
				}
				private$shared()
				if (!private$has_finite_se()){
					return(private$missing_asymp_pval())
				}
				private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
			}
	),
	overrides = list(
		public = c(
			"compute_estimate", "compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_two_sided_pval_private",
			"compute_wald_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"compute_wald_confidence_interval_private",
			"compute_rand_two_sided_pval_private",
			"get_standard_error", "get_degrees_of_freedom",
			"compute_treatment_estimate_during_randomization_inference",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate"
		)
	),
	metadata = list(likelihood_tier = "none")
)

# Observed or expected (Fisher) information of the partial proportional-odds
# cumulative-logit model, in ordinal::clm's `nominal` parameterization
# (v1.0.6-TODO-156 item 3):
#
#   logit P(Y <= k | x) = alpha_k + x_np' gamma_k - x_par' beta,  k = 1..K-1,
#
# params = c(alpha_1..alpha_{K-1}, beta (ncol(X_par)), gamma_1, ..., gamma_{K-1})
# with each gamma_k of length ncol(X_np). With z_ik the linear predictor,
# v_ik = dz_ik / dparams and g_ik = f(z_ik) v_ik - f(z_i,k-1) v_i,k-1 the
# gradient of pi_ik = F(z_ik) - F(z_i,k-1), the expected information is
# sum_i sum_k g_ik g_ik' / pi_ik and the observed information is
# sum_i [g g' / pi^2 - (f'(z_iy) v_iy v_iy' - f'(z_i,y-1) v_i,y-1 v_i,y-1') / pi]
# at the observed category y = y_i (f' = f (1 - 2F) for the logit). The
# treatment SE from the expected information equals VGAM::vglm()'s
# (cumulative(), Fisher scoring) and the one from the observed information
# equals ordinal::clm()'s, at a common MLE. The category probabilities use the
# same 1e-12 floor as the fast solver. Returns NULL for fewer than two
# categories, a length mismatch or non-finite parameters. The class uses the
# observed information for its VGAM-path Wald SE
# (ordinal_partial_po_vgam_observed_se()).
#' @keywords internal
#' @noRd
ordinal_partial_po_information = function(X_par, X_np, y, params, type = c("observed", "expected")) {
	type = match.arg(type)
	X_par = as.matrix(X_par)
	n = nrow(X_par)
	X_np = if (is.null(X_np) || length(X_np) == 0L) matrix(0, n, 0L) else as.matrix(X_np)
	params = as.numeric(params)
	p = ncol(X_par)
	q = ncol(X_np)
	lev = sort(unique(as.numeric(y)))
	K = length(lev)
	n_alpha = K - 1L
	n_par = n_alpha + p + n_alpha * q
	if (n_alpha < 1L || nrow(X_np) != n || length(params) != n_par || any(!is.finite(params))) return(NULL)
	yi = match(as.numeric(y), lev)
	beta = params[n_alpha + seq_len(p)]
	G = matrix(params[n_alpha + p + seq_len(n_alpha * q)], nrow = q, ncol = n_alpha)
	Z = matrix(params[seq_len(n_alpha)], n, n_alpha, byrow = TRUE) - as.numeric(X_par %*% beta)
	if (q > 0L) Z = Z + X_np %*% G
	Fz = stats::plogis(Z)
	fz = Fz * (1 - Fz)
	Fext = cbind(0, Fz, 1)
	fext = cbind(0, fz, 0)
	fpext = cbind(0, fz * (1 - 2 * Fz), 0)
	# v_k = dz_.k / dparams (n x n_par); the same for every row except the
	# covariate blocks
	V = lapply(seq_len(n_alpha), function(k){
		M = matrix(0, n, n_par)
		M[, k] = 1
		M[, n_alpha + seq_len(p)] = -X_par
		if (q > 0L) M[, n_alpha + p + (k - 1L) * q + seq_len(q)] = X_np
		M
	})
	grad_pi = function(k, rows){
		out = matrix(0, length(rows), n_par)
		if (k <= n_alpha) out = out + fext[rows, k + 1L] * V[[k]][rows, , drop = FALSE]
		if (k >= 2L) out = out - fext[rows, k] * V[[k - 1L]][rows, , drop = FALSE]
		out
	}
	info = matrix(0, n_par, n_par)
	for (k in seq_len(K)) {
		rows = if (type == "expected") seq_len(n) else which(yi == k)
		if (!length(rows)) next
		pk = pmax(Fext[rows, k + 1L] - Fext[rows, k], 1e-12)
		g = grad_pi(k, rows)
		if (type == "expected") {
			info = info + crossprod(g / sqrt(pk))
			next
		}
		info = info + crossprod(g / pk)
		if (k <= n_alpha) {
			Vk = V[[k]][rows, , drop = FALSE]
			info = info - crossprod(Vk, Vk * (fpext[rows, k + 1L] / pk))
		}
		if (k >= 2L) {
			Vl = V[[k - 1L]][rows, , drop = FALSE]
			info = info + crossprod(Vl, Vl * (fpext[rows, k] / pk))
		}
	}
	info
}

# Treatment SE from the observed information of a VGAM::vglm(cumulative())
# partial-PO fit, at VGAM's estimate (v1.0.6-TODO-156 item 3, owner decision
# 2026-11-20). VGAM orders its coefficients as the K-1 intercepts, then each
# term of `all_terms` in order: one coefficient for a parallel term, K-1 for a
# nonparallel one; it models logit P(Y <= k) = a_k + b'x + g_k'x_np, so
# alpha = a, beta = -b and gamma_k = g_k in ordinal_partial_po_information()'s
# parameterization. Returns NA when the coefficients cannot be mapped, the
# information is not finite, or it is not positive definite (Cholesky fails),
# i.e. VGAM did not stop at a maximum of the log-likelihood.
#' @keywords internal
#' @noRd
# v1.1.0-TODO-294 plan TODO-5: a VGAM::vglm(cumulative()) fit's parameters in the C++ partial-proportional-odds
# parameterization (as ordinal_partial_po_vgam_observed_se() maps them): list(kind = "ppo", X_parallel, X_nonparallel,
# y, params = (alpha, beta, gamma by cut), j = the treatment's position), or NULL.
ordinal_partial_po_vgam_params = function(mod, dat, all_terms, nonparallel_covars){
	cf = tryCatch(as.numeric(VGAM::Coef(mod)), error = function(e) NULL)
	y = as.integer(dat$y)
	K = length(unique(y))
	M = K - 1L
	np = all_terms %in% nonparallel_covars
	if (is.null(cf) || M < 1L || length(cf) != M + sum(!np) + M * sum(np) || any(!is.finite(cf))) return(NULL)
	X_terms = as.matrix(dat[, all_terms, drop = FALSE])
	pos = M
	beta = numeric(0)
	G = matrix(0, M, 0L)
	for (t in seq_along(all_terms)) {
		if (np[t]) {
			G = cbind(G, cf[pos + seq_len(M)])
			pos = pos + M
		} else {
			beta = c(beta, -cf[pos + 1L])
			pos = pos + 1L
		}
	}
	j = M + which(all_terms[!np] == "treatment")
	if (length(j) != 1L) return(NULL)
	list(kind = "ppo", X_parallel = X_terms[, !np, drop = FALSE], X_nonparallel = X_terms[, np, drop = FALSE], y = as.numeric(y),
		params = c(cf[seq_len(M)], beta, as.vector(t(G))), j = j)
}

# v1.1.0-TODO-294 plan TODO-5: an ordinal::clm(nominal = ) fit's parameters in the same parameterization (clm's own:
# logit P(Y <= k) = alpha_k + x_np'gamma_k - x_par'beta), mapped by coefficient name; NULL if a name is missing.
ordinal_partial_po_clm_params = function(mod, dat, main_terms, nonparallel_covars){
	co = tryCatch(stats::coef(mod), error = function(e) NULL)
	y = as.integer(dat$y)
	levs = levels(dat$y)
	M = length(levs) - 1L
	if (is.null(co) || M < 1L) return(NULL)
	cuts = paste0(levs[-length(levs)], "|", levs[-1L])
	a_names = if (length(nonparallel_covars)) paste0(cuts, ".(Intercept)") else cuts
	g_names = as.vector(outer(cuts, nonparallel_covars, function(k, v) paste0(k, ".", v)))
	g_names = if (length(nonparallel_covars)) as.vector(t(matrix(g_names, M))) else character(0)
	need = c(a_names, main_terms, g_names)
	if (!all(need %in% names(co)) || any(!is.finite(co[need]))) return(NULL)
	list(kind = "ppo", X_parallel = as.matrix(dat[, main_terms, drop = FALSE]), X_nonparallel = as.matrix(dat[, nonparallel_covars, drop = FALSE]),
		y = as.numeric(y), params = unname(co[need]), j = M + which(main_terms == "treatment"))
}

ordinal_partial_po_vgam_observed_se = function(mod, dat, all_terms, nonparallel_covars){
	cf = tryCatch(as.numeric(VGAM::Coef(mod)), error = function(e) NULL)
	y = as.integer(dat$y)
	K = length(unique(y))
	M = K - 1L
	np = all_terms %in% nonparallel_covars
	if (is.null(cf) || M < 1L || length(cf) != M + sum(!np) + M * sum(np) || any(!is.finite(cf))) return(NA_real_)
	X_terms = as.matrix(dat[, all_terms, drop = FALSE])
	alpha = cf[seq_len(M)]
	pos = M
	beta = numeric(0)
	G = matrix(0, M, 0L)
	for (t in seq_along(all_terms)) {
		if (np[t]) {
			G = cbind(G, cf[pos + seq_len(M)])
			pos = pos + M
		} else {
			beta = c(beta, -cf[pos + 1L])
			pos = pos + 1L
		}
	}
	params = c(alpha, beta, as.vector(t(G)))
	info = ordinal_partial_po_information(X_terms[, !np, drop = FALSE], X_terms[, np, drop = FALSE], y, params, "observed")
	if (is.null(info) || any(!is.finite(info))) return(NA_real_)
	R = tryCatch(chol(info), error = function(e) NULL)
	if (is.null(R)) return(NA_real_)
	j_treat = M + which(all_terms[!np] == "treatment")
	if (length(j_treat) != 1L) return(NA_real_)
	v = chol2inv(R)[j_treat, j_treat]
	if (is.finite(v) && v > 0) sqrt(v) else NA_real_
}
