# Refs: DECISION-v1.1.0-TODO-300f
#' G-Computation Mean-Difference Inference for Proportion Responses
#'
#' Fits a fractional-logit working model, \eqn{\mathrm{logit}\,E[Y_i \mid x_i] =
#' x_i^\top\hat\beta} (via \code{\link{fast_logistic_regression_cpp}}, treating
#' the continuous-in-\eqn{(0,1)} proportion as a quasi-binomial mean model —
#' the same mean-model idea as
#' \code{\link[EDI:InferencePropFractionalLogit]{InferencePropFractionalLogit}}),
#' for a proportion outcome using treatment and, optionally, all recorded
#' covariates, then estimates the marginal mean difference by G-computation:
#' standardizing predicted mean proportions under all-treated and all-control
#' assignments over the empirical covariate distribution (see
#' \code{\link{gcomp_fractional_logit_point_estimate_cpp}} for the exact
#' standardization formula). Inference uses a Huber-White sandwich-robust
#' covariance for the regression coefficients and the \strong{delta method}
#' (analytic gradient of the standardized mean-difference functional with
#' respect to \eqn{\hat\beta}, by default) to propagate that covariance onto
#' the mean-difference scale, \eqn{\widehat{\mathrm{Var}}(\widehat{\mathrm{md}})
#' = \nabla^\top \widehat{\mathrm{Var}}(\hat\beta) \nabla}.
#'
#' @details
#' The implementation is optimized for resampling-based inference. It utilizes a
#' fast C++ IRLS solver for the underlying fractional logit regression. During
#' resampling draws, it bypasses the calculation of the sandwich covariance
#' matrix and delta-method standard errors, providing a significant speedup when
#' computing bootstrap or randomization distributions.
#'
#' \strong{Variance fallback cascade.} If the primary analytic-gradient/sandwich-covariance
#' variance is non-finite (e.g. near-boundary fitted probabilities), up to seven
#' progressively more conservative fallback strategies are tried in order (see
#' the \code{variance_fallback_methods} constructor argument for the full list
#' and their individual definitions): stabilized (PSD-projected) sandwich
#' covariance, model-based (Fisher information scaled by the Pearson dispersion,
#' i.e. quasi-binomial) covariance, finite-difference
#' gradients in place of the analytic delta-method gradient, and combinations
#' with progressively stronger probability clipping. The first strategy in the
#' ordered list that yields a finite, positive variance is used; an empty
#' \code{variance_fallback_methods} vector always returns \code{NA} variance
#' rather than erroring.
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'proportion')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(runif(10))
#' inf = InferencePropGCompMeanDiff$new(seq_des)
#' inf$compute_estimate()
#' }
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of the working model's \eqn{\beta_T} at the null
#' fit (the working model with the treatment term removed). The null fit does
#' not depend on the assignment, so it serves every redraw and each redraw is a
#' dot product; the test is exact under the sharp null of no effect. Opt-in
#' (the default statistic is unchanged). At \code{delta != 0} it tests the logit-shift sharp null
#' \eqn{\mathrm{logit}\, Y_i(1) = \mathrm{logit}\, Y_i(0) + \delta}, the one the
#' default randomization CI inverts: the null fit is refit on the imputed control outcomes
#' \eqn{\mathrm{expit}(\mathrm{logit}\, Y_i - \delta W_i)}, which do not depend on the assignment either; refused
#' when any response is exactly 0 or 1 (no logit). Transformed responses are refused.
#' Here the null fit is the fractional-logit working model on the intercept
#' and covariates and \eqn{r_i = Y_i - \hat\mu_i}. At \eqn{\beta_T = 0} the
#' gradient of the marginal mean difference in the coefficients points along
#' \eqn{\beta_T}, so this is the score in the direction of the reported
#' estimand.
#'
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))} inverts this test on
#' one set of \code{r} reference allocations shared by every \eqn{\delta} (all \code{r} draws at every
#' \eqn{\delta}; a \eqn{\delta} costs one null fit and a dot product per draw). The scores are not linear in
#' \eqn{\delta}, so each bound is searched: outward from the estimate by doubling steps, then bisection to
#' \code{pval_epsilon} times a standard-error guess, reporting the rejected end of the final bracket. The
#' \eqn{\delta} interval is mapped to the mean difference: each \eqn{\delta} imputes both potential outcomes of
#' every unit, \eqn{\tau(\delta) = n^{-1} \sum_i (Y_i(1) - Y_i(0))} is strictly increasing in \eqn{\delta}, and
#' \eqn{[\tau(\delta_L), \tau(\delta_U)]} is reported (valid under a constant logit shift; the \eqn{\delta}
#' interval is kept as the attribute \code{rand_score_logit_shift_ci}). Exact 0 or 1 responses refuse it. The
#' default randomization CI is refused for this class (its \eqn{\delta} bounds are not on the mean-difference
#' scale).
#' @inheritSection InferenceContinOLS Blocking designs
#' @eval rd_small_sample_section("InferencePropGCompMeanDiff")
#' @export
InferencePropGCompMeanDiff = define_inference_class(
	classname = "InferencePropGCompMeanDiff",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife"
	),
	public = list(
		#' @description Initialize the g-computation inference object.
		#' @param des_obj A completed \code{DesignSeqOneByOne} object with a proportion response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose Whether to print progress messages.
		#' @param prob_clip_eps Primary probability clamp applied to fitted values during
		#'   model-based variance computation. Predicted probabilities are clipped to
		#'   \code{[prob_clip_eps, 1 - prob_clip_eps]} before computing IWLS weights.
		#'   Must be in \code{[0, 0.5)}. Default \code{1e-6}.
		#' @param prob_clip_strong_eps Stronger clamp used as a fallback when the primary
		#'   variance strategy fails. Predicted probabilities and gradients are clipped to
		#'   \code{[prob_clip_strong_eps, 1 - prob_clip_strong_eps]}. Must be in
		#'   \code{[0, 0.5)} and should be \eqn{\ge} \code{prob_clip_eps}. Default \code{1e-4}.
		#' @param variance_fallback_methods Ordered character vector of variance strategies to
		#'   attempt in sequence. Each name corresponds to a (gradient, covariance-matrix) pair;
		#'   the first strategy that yields a finite, positive variance is used. Allowed values
		#'   (in their default order) are:
		#'   \describe{
		#'     \item{\code{"robust"}}{Analytic delta-method gradient with the sandwich (HC) covariance.}
		#'     \item{\code{"stabilized_robust"}}{Same gradient; covariance projected to the nearest PSD matrix.}
		#'     \item{\code{"model_based"}}{Same gradient; model-based (quasi-binomial) covariance:
		#'       the inverse Fisher information (IWLS) of the working fractional-logit fit multiplied by
		#'       its Pearson dispersion \eqn{\hat\phi = \sum_i (y_i - \hat\mu_i)^2 / \{\hat\mu_i(1-\hat\mu_i)\} / (n - p)},
		#'       the same covariance \code{edi_wald(se = "classical")} uses, so the two SEs agree. (The
		#'       unscaled Bernoulli information overstates the variance of a fractional response;
		#'       earlier versions used it here.) For the information,
		#'       fitted probabilities are first clipped to \code{[prob_clip_eps, 1 - prob_clip_eps]},
		#'       then the binomial variance weight \eqn{w_i = \hat\mu_i(1-\hat\mu_i)} is further
		#'       capped at \code{0.25}. The cap is the global maximum of \eqn{p(1-p)}, attained at
		#'       \eqn{p = 0.5}; it prevents a near-boundary fitted probability that slips through the
		#'       clip from inflating the information matrix, which is mathematically correct because no
		#'       Bernoulli variance can exceed 0.25. The model-based entries are skipped when
		#'       \eqn{\hat\phi} is unavailable.}
		#'     \item{\code{"stabilized_robust_fd"}}{Finite-difference (central-difference) gradient;
		#'       stabilized sandwich covariance. The step size for coefficient \eqn{j} is
		#'       \eqn{h_j = \varepsilon^{1/3}(|\hat\beta_j| + 1)}, where
		#'       \eqn{\varepsilon = } \code{.Machine$double.eps}. The cube-root of machine epsilon
		#'       is the theoretically optimal step that balances truncation error
		#'       (\eqn{O(h^2)} for central differences) against floating-point cancellation
		#'       (\eqn{O(\varepsilon / h)}), giving a total error of \eqn{O(\varepsilon^{2/3})}.}
		#'     \item{\code{"model_based_fd"}}{Finite-difference gradient (same step rule as
		#'       \code{"stabilized_robust_fd"}); dispersion-scaled model-based covariance with the 0.25 weight cap.}
		#'     \item{\code{"stabilized_robust_strong_clip"}}{Strong-clipped analytic gradient; stabilized sandwich covariance.}
		#'     \item{\code{"model_based_strong_clip"}}{Strong-clipped analytic gradient; dispersion-scaled model-based covariance (strong-clipped, same \eqn{\hat\phi}) with the 0.25 weight cap.}
		#'     \item{\code{"model_based_fd_strong_clip"}}{Strong-clipped finite-difference gradient (same step rule); dispersion-scaled model-based covariance (strong-clipped, same \eqn{\hat\phi}) with the 0.25 weight cap.}
		#'   }
		#'   Pass a shorter vector or a single string to restrict which strategies are tried.
		#'   An empty vector always returns \code{NA} variance.
		#' @param max_resample_attempts Maximum number of times a single bootstrap replicate
		#'   may be redrawn when the drawn sample fails validity screening (e.g. near-perfect
		#'   separation, too few observations per arm, excessive boundary mass). If all attempts
		#'   fail the replicate is recorded as \code{NA}, silently reducing the effective \code{B}.
		#'   Can be overridden per-call in the bootstrap procedure (\code{edi_bootstrap()}).
		#'   Must be a positive integer. Default \code{50L}.
		#' @param smart_cold_start_default Whether to use smart cold start values.
		#' @param harden  		Whether to apply robustness measures.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, prob_clip_eps = 1e-6, prob_clip_strong_eps = 1e-4,
			max_resample_attempts = 50L, smart_cold_start_default = NULL, harden = TRUE,
			variance_fallback_methods = c(
				"robust", "stabilized_robust", "model_based",
				"stabilized_robust_fd", "model_based_fd",
				"stabilized_robust_strong_clip", "model_based_strong_clip",
				"model_based_fd_strong_clip"
			)){
			if (should_run_asserts()) {
				assertNumber(prob_clip_eps, lower = 0, upper = 0.5)
				if (prob_clip_eps >= 0.5) stop("prob_clip_eps must be in [0, 0.5): at 0.5 every fitted probability is clipped to 0.5.", call. = FALSE)
				assertNumber(prob_clip_strong_eps, lower = 0, upper = 0.5)
				if (prob_clip_strong_eps >= 0.5) stop("prob_clip_strong_eps must be in [0, 0.5): at 0.5 every fitted probability is clipped to 0.5.", call. = FALSE)
			}
			if (should_run_asserts()) {
				assertSubset(variance_fallback_methods, choices = c(
					"robust", "stabilized_robust", "model_based",
					"stabilized_robust_fd", "model_based_fd",
					"stabilized_robust_strong_clip", "model_based_strong_clip",
					"model_based_fd_strong_clip"
				))
				assertCount(max_resample_attempts, positive = TRUE)
			}
			super$initialize(des_obj, verbose = verbose, harden = harden, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
			private$prob_clip_eps = prob_clip_eps
			private$prob_clip_strong_eps = prob_clip_strong_eps
			private$variance_fallback_methods = variance_fallback_methods
			private$max_resample_attempts = max_resample_attempts
		},
		#' @description Computes the g-computation treatment-effect estimate.
		#' @param estimate_only If TRUE, skip variance component calculations.
		#' @return The g-computation marginal mean difference of the proportion response (mean predicted
		#'   outcome with everyone treated minus with everyone in control), a numeric scalar on the response
		#'   scale, or \code{NA_real_} when it cannot be estimated. The value is cached on the object.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$md
		},
		#' @description Returns the standard error of the g-computation mean-difference
		#'   estimate (\code{NA} if it is unavailable).
		#' @return A single numeric standard error, or \code{NA_real_}.
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			se = private$cached_values$se_md
			if (is.null(se) || length(se) == 0L) {
				return(NA_real_)
			}
			as.numeric(se)[1L]
		},
		#' @description Recomputes the g-computation mean-difference estimate under
		#'   the supplied subject- or block-level bootstrap weights and caches it;
		#'   used by the Bayesian-bootstrap and resampling paths.
		#' @param subject_or_block_weights Numeric vector of bootstrap weights, one per subject
		#'   (or per block when the design is blocked).
		#' @param estimate_only If TRUE, only the point estimate is required (no variance).
		#' @return The weighted mean-difference estimate, or \code{NA_real_} if the weighted fit is unusable.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			effects = private$weighted_gcomp_effects_from_row_weights(row_weights)
			if (is.null(effects) || !private$effects_are_usable(effects, estimate_only = TRUE)) {
				private$set_failed_fit_cache()
				private$cached_values$beta_hat_T = NA_real_
				return(NA_real_)
			}
			private$cached_values$mean1 = effects$mean1
			private$cached_values$mean0 = effects$mean0
			private$cached_values$md = effects$md
			private$cached_values$se_md = NA_real_
			private$cached_values$summary_table = NULL
			private$cached_values$full_coefficients = effects$full_coefficients
			private$cached_values$full_vcov = NULL
			private$cached_values$beta_hat_T = effects$md
			# v1.0.6-TODO-88: the Bayesian-bootstrap studentized path reads this
			# draw's SE (via last_weighted_refit$s_beta_hat_T); it was never set,
			# so every studentized Bayesian replicate was NA.
			private$cached_values$s_beta_hat_T = if (isTRUE(estimate_only)) NA_real_ else
				private$weighted_gcomp_se_md(effects$fit, row_weights)
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# Pinned, not a function literal: a `#'` block here would land on the next method's section.
		# @description Generic (non-screening-modified) bootstrap two-sided
		#   p-value, aliased directly from `InferenceNonParamBootstrap` so
		#   `compute_bootstrap_two_sided_pval()` can dispatch to it without
		#   relying on `super$`, which does not resolve under flat component
		#   composition.
		compute_bootstrap_two_sided_pval_generic = InferenceNonParamBootstrap$private_methods$compute_bootstrap_two_sided_pval_private,
		# Pinned, not a function literal: a `#'` block here would land on the next method's section.
		# @description Generic (non-screening-modified) bootstrap confidence
		#   interval; see `compute_bootstrap_two_sided_pval_generic`.
		compute_bootstrap_confidence_interval_generic = InferenceNonParamBootstrap$private_methods$compute_bootstrap_confidence_interval_private,
		is_a_prop_gcomp = function() TRUE,
		get_supported_testing_types_impl = function() "wald",
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			private$shared(estimate_only = estimate_only)
			private$cached_values$md
		},
		build_design_matrix = function(){
			private$create_design_matrix()
		},
		supports_reusable_bootstrap_worker = function(){
			TRUE
		},
		create_bootstrap_worker_state = function(){
			state = private$create_design_backed_bootstrap_worker_state()
			state$base_X_full = private$build_named_design_matrix()
			state$screening = private$bootstrap_screening_control
			state$runtime = new.env(parent = emptyenv())
			state$runtime$sample_usable = FALSE
			state$runtime$current_X_full = NULL
			state$runtime$current_y = NULL
			state
		},
		load_bootstrap_sample_into_worker = function(worker_state, indices){
			private$load_bootstrap_sample_into_design_backed_worker(worker_state, indices)
			# Blocked/matched draws (jackknife leave-one-block-out, KK/blocking
			# bootstraps) arrive as list(i_b = row indices, m_vec_b = multiplicities);
			# as.integer() on that list is NA, so every such replicate was NA
			# (v1.0.6-TODO-81). Unwrap the row indices the way the design-backed
			# loader above does.
			indices = if (is.list(indices)) as.integer(indices$i_b) else as.integer(indices)
			w_b = worker_state$worker_priv$w
			y_b = worker_state$worker_priv$y
			ctrl = worker_state$screening
			X_full_b = worker_state$base_X_full[indices, , drop = FALSE]
			usable = if (!is.null(ctrl)) {
				private$bootstrap_sample_is_usable(
					w_b, y_b,
					boundary_tol = ctrl$boundary_tol,
					max_boundary_mass = ctrl$max_boundary_mass,
					sep_tol = ctrl$sep_tol,
					min_group_n = ctrl$min_group_n
				)
			} else {
				private$bootstrap_sample_is_usable(w_b, y_b)
			}
			# Also update runtime env for compute_bootstrap_worker_estimate (base-class path)
			worker_state$runtime$current_X_full = X_full_b
			worker_state$runtime$current_y = y_b
			worker_state$runtime$sample_usable = usable
			list(sample_usable = usable, X_full = X_full_b, y = y_b)
		},
		# Fits on the worker's CURRENT (w, y), not the snapshot that
		# load_bootstrap_sample_into_worker() took. The bootstrap randomization
		# test (rand_bootstrap contract) reuses this estimator, and its loader
		# replaces the worker's w with a fresh design draw and y with the
		# sharp-null responses after the row snapshot was taken. Reading the
		# snapshot fit the observed treatment column and observed y, so every
		# BRT "null" draw was an ordinary bootstrap replicate centered at the
		# estimate (p ~ 0.9 at z ~ 4; v1.0.6-TODO-101). On the plain bootstrap
		# path the current (w, y) equal the snapshot, so results are unchanged.
		compute_bootstrap_worker_estimate = function(worker_state){
			X_full_b = worker_state$runtime$current_X_full
			if (is.null(X_full_b)) return(NA_real_)
			w_b = as.numeric(worker_state$worker_priv$w)
			y_b = as.numeric(worker_state$worker_priv$y)
			if (length(w_b) != nrow(X_full_b) || length(y_b) != nrow(X_full_b)) return(NA_real_)
			usable = isTRUE(worker_state$runtime$sample_usable)
			if (!identical(y_b, as.numeric(worker_state$runtime$current_y)) ||
			    !identical(w_b, as.numeric(X_full_b[, 2L]))) {
				X_full_b[, 2L] = w_b
				ctrl = worker_state$screening
				usable = if (!is.null(ctrl)) {
					private$bootstrap_sample_is_usable(w_b, y_b,
						boundary_tol = ctrl$boundary_tol, max_boundary_mass = ctrl$max_boundary_mass,
						sep_tol = ctrl$sep_tol, min_group_n = ctrl$min_group_n)
				} else {
					private$bootstrap_sample_is_usable(w_b, y_b)
				}
			}
			if (!isTRUE(usable)) return(NA_real_)
			worker_state$worker_priv$bootstrap_effect_from_sample(X_full_b, y_b)
		},
		# The generic default (inference_all_abstract_rand.R's
		# compute_randomization_worker_estimate()) delegates to
		# compute_bootstrap_worker_estimate() above, which reads
		# worker_state$runtime$sample_usable/current_X_full/current_y -- fields
		# only load_bootstrap_sample_into_worker() (the BOOTSTRAP row-sample
		# loader) ever populates. load_randomization_perm_into_worker() (the
		# generic, shared-by-every-class randomization loader) has no concept
		# of this class's private `runtime` env and never touches it, so on
		# the rand path `sample_usable` stays stuck at its
		# create_bootstrap_worker_state() init value FALSE forever -- every
		# randomization draw returned NA_real_ (found 2026-09-22; see
		# prop_gcomp_sample_usable_gating.md). Override with a
		# randomization-specific estimator that instead mirrors
		# compute_treatment_estimate_during_randomization_inference()'s
		# (correct, standard-path) logic -- shared() + cached_values$md --
		# applied to the worker clone that load_randomization_perm_into_worker()
		# actually populates (permuted w/y), not self.
		compute_randomization_worker_estimate = function(worker_state){
			inf_priv = if (!is.null(worker_state$worker_inf)) {
				worker_state$worker_inf$.__enclos_env__$private
			} else if (!is.null(worker_state$worker_priv)) {
				worker_state$worker_priv
			} else {
				worker_state$worker$.__enclos_env__$private
			}
			inf_priv$shared(estimate_only = TRUE)
			inf_priv$cached_values$md
		},
		max_resample_attempts = 50L,
		prob_clip_eps = 1e-6,
		prob_clip_strong_eps = 1e-4,
		variance_fallback_methods = c(
			"robust", "stabilized_robust", "model_based",
			"stabilized_robust_fd", "model_based_fd",
			"stabilized_robust_strong_clip", "model_based_strong_clip",
			"model_based_fd_strong_clip"
		),
		build_named_design_matrix = function(){
			gcomp_normalize_treatment_design_matrix(
				private$build_design_matrix(),
				covariate_names = private$get_covariate_names
			)
		},
		get_covariate_names = function(){
			gcomp_covariate_names(private$get_X())
		},
		set_failed_fit_cache = function(){
			private$cached_values$summary_table = NULL
			private$cached_values$full_coefficients = NULL
			private$cached_values$full_vcov = NULL
			private$cached_values$mean1 = NA_real_
			private$cached_values$mean0 = NA_real_
			private$cached_values$md = NA_real_
			private$cached_values$se_md = NA_real_
		},
		effects_are_usable = function(effects, estimate_only = FALSE){
			if (estimate_only) return(is.finite(effects$md))
			is.finite(effects$md) && is.finite(effects$se_md) && effects$se_md > 0
		},
		fit_fractional_logit_with_sandwich = function(X_full, estimate_only = FALSE){
			attempt = if (private$harden) {
				private$fit_with_hardened_qr_column_dropping(
					X_full = X_full,
					required_cols = 2L,
					fit_fun = function(X_fit, keep){
						fast_logistic_regression_cpp(
							X = X_fit, 
							y = as.numeric(private$y),
							warm_start_beta = private$get_fit_warm_start_for_length("beta", ncol(X_fit)),
							warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X_fit)),
							smart_cold_start = private$smart_cold_start_default,
							estimate_only = estimate_only
						)
					},
					fit_ok = function(mod, X_fit, keep){
						!is.null(mod) && all(is.finite(mod$b))
					}
				)
			} else {
				list(
					X = X_full,
					keep = seq_len(ncol(X_full)),
					fit = {
						fast_logistic_regression_cpp(
							X = X_full, 
							y = as.numeric(private$y),
							warm_start_beta = private$get_fit_warm_start_for_length("beta", ncol(X_full)),
							warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X_full)),
							smart_cold_start = private$smart_cold_start_default,
							estimate_only = estimate_only
						)
					}
				)
			}
			mod = attempt$fit
			X_fit = attempt$X
			j_treat = 2L # Standard for build_design_matrix
			if (is.null(mod) || !all(is.finite(mod$b))){
				return(NULL)
			}
			coef_hat = as.numeric(mod$b)
			private$set_fit_warm_start(coef_hat, "beta", fisher = mod$fisher_information)

			if (estimate_only){
				return(list(
					X = X_fit,
					j_treat = j_treat,
					coefficients = coef_hat,
					estimate_only = TRUE
				))
			}
			vcov_robust = post_fit = NULL
			coef_names = colnames(X_fit)
			names(coef_hat) = coef_names
			if (length(private$variance_fallback_methods) > 0L) {
				mu_hat = inv_logit(X_fit %*% coef_hat)
				mu_hat = pmin(pmax(as.numeric(mu_hat), .Machine$double.eps), 1 - .Machine$double.eps)
				post_fit = tryCatch(
					gcomp_fractional_logit_post_fit_cpp(
						X_fit = X_fit,
						y = as.numeric(private$y),
						coef_hat = coef_hat,
						mu_hat = mu_hat,
						j_treat = j_treat
					),
					error = function(e) {
						if (is_edi_control_condition(e)) stop(e)
						NULL
					}
				)
				if (is.null(post_fit)) return(NULL)
				vcov_robust = post_fit$vcov
				colnames(vcov_robust) = rownames(vcov_robust) = coef_names
			}
			return(list(
				X = X_fit,
				j_treat = j_treat,
				coefficients = coef_hat,
				vcov = vcov_robust,
				post_fit = post_fit,
				estimate_only = FALSE
			))
		},
			compute_standardized_effect_components = function(X_fit, coef_hat, j_treat, clip_lower = NULL, clip_upper = NULL){
				X1 = X_fit
				X0 = X_fit
				X1[, j_treat] = 1
				X0[, j_treat] = 0
				eta1 = as.numeric(X1 %*% coef_hat)
				eta0 = as.numeric(X0 %*% coef_hat)
				mean1_i = stats::plogis(eta1)
				mean0_i = stats::plogis(eta0)
				if (!is.null(clip_lower) || !is.null(clip_upper)) {
					if (is.null(clip_lower)) clip_lower = 0
					if (is.null(clip_upper)) clip_upper = 1
					mean1_i = pmin(clip_upper, pmax(clip_lower, mean1_i))
					mean0_i = pmin(clip_upper, pmax(clip_lower, mean0_i))
				}
				list(
					X1 = X1,
					X0 = X0,
					mean1_i = mean1_i,
					mean0_i = mean0_i,
					mean1 = mean(mean1_i),
					mean0 = mean(mean0_i),
					md = mean(mean1_i) - mean(mean0_i)
				)
			},
		stabilize_covariance_matrix = function(vcov_mat, ridge_factor = 1e-8){
			gcomp_regularize_symmetric_matrix(vcov_mat, ridge_factor, inverse = FALSE)
		},
		invert_information_matrix = function(info_mat, ridge_factor = 1e-8){
			gcomp_regularize_symmetric_matrix(info_mat, ridge_factor, inverse = TRUE)
		},
			model_based_covariance_matrix = function(X_fit, coef_hat, clip_lower = 1e-6, clip_upper = 1 - 1e-6){
				eta = as.numeric(X_fit %*% coef_hat)
				mu_hat = stats::plogis(eta)
				mu_hat = pmin(clip_upper, pmax(clip_lower, mu_hat))
				W = pmin(pmax(as.numeric(mu_hat * (1 - mu_hat)), clip_lower * (1 - clip_upper)), 0.25)
				info_mat = crossprod(X_fit, X_fit * W)
				colnames(info_mat) = rownames(info_mat) = names(coef_hat)
				private$invert_information_matrix(info_mat)
			},
			finite_difference_md_gradient = function(X_fit, coef_hat, j_treat, clip_lower = NULL, clip_upper = NULL){
				p = length(coef_hat)
				grad = rep(NA_real_, p)
				base_step = .Machine$double.eps^(1/3)
				for (j in seq_len(p)) {
					h = base_step * (abs(coef_hat[j]) + 1)
					if (!is.finite(h) || h <= 0) h = 1e-6
					beta_plus = coef_hat
					beta_minus = coef_hat
					beta_plus[j] = beta_plus[j] + h
					beta_minus[j] = beta_minus[j] - h
					md_plus = private$compute_standardized_effect_components(X_fit, beta_plus, j_treat, clip_lower = clip_lower, clip_upper = clip_upper)$md
					md_minus = private$compute_standardized_effect_components(X_fit, beta_minus, j_treat, clip_lower = clip_lower, clip_upper = clip_upper)$md
					if (is.finite(md_plus) && is.finite(md_minus)) {
						grad[j] = (md_plus - md_minus) / (2 * h)
					}
				}
				names(grad) = names(coef_hat)
				grad
			},
		variance_from_gradient = function(grad, vcov_mat){
			if (is.null(vcov_mat) || any(!is.finite(grad)) || any(!is.finite(vcov_mat))) return(NA_real_)
			var_md = suppressWarnings(as.numeric(t(grad) %*% vcov_mat %*% grad))
			if (is.finite(var_md) && var_md > 0) var_md else NA_real_
		},
			# DECISION-v1.0.6-TODO-371 (covered by DECISION-v1.1.0-TODO-294k; hc_sandwich_standard_errors_all_classes.md
			# TODO-26): the model-based entries scale the working fractional-logit fit's inverse information by its
			# Pearson dispersion phi_hat, the value the C++ post-fit returns as sandwich_parts$dispersion and that
			# edi_wald(se = "classical") uses (edi_wald_gcomp_parts()), so the class's two model-based SEs agree
			# (quasi-binomial). phi_hat is a property of the fit, so the strong-clip entries use the same value.
			# Without it (an older build) the model-based entries are skipped, as "classical" is NA there.
			resolve_effect_variance = function(X_fit, coef_hat, j_treat, vcov_robust, components, dispersion = NULL){
				phi = suppressWarnings(as.numeric(dispersion))
				phi_ok = length(phi) == 1L && is.finite(phi) && phi > 0
				scale_model = function(v) if (phi_ok && !is.null(v)) phi * v else NULL
				grad1 = as.numeric(crossprod(components$X1, components$mean1_i * (1 - components$mean1_i))) / nrow(components$X1)
				grad0 = as.numeric(crossprod(components$X0, components$mean0_i * (1 - components$mean0_i))) / nrow(components$X0)
				grad_md = grad1 - grad0
				strong_clip = private$prob_clip_strong_eps
				# Lazily initialised intermediates — computed only when first needed.
				vcov_stable     = NULL
				vcov_model      = NULL
				vcov_model_clip = NULL
				grad_fd         = NULL
				grad_md_clip    = NULL
				grad_fd_clip    = NULL
				for (method in private$variance_fallback_methods) {
					# Ensure each required intermediate exists before it is used.
					if (method %in% c("stabilized_robust", "stabilized_robust_fd", "stabilized_robust_strong_clip") && is.null(vcov_stable))
						vcov_stable = private$stabilize_covariance_matrix(vcov_robust)
					if (method %in% c("model_based", "model_based_fd") && is.null(vcov_model))
						vcov_model = scale_model(private$model_based_covariance_matrix(X_fit, coef_hat,
							clip_lower = private$prob_clip_eps, clip_upper = 1 - private$prob_clip_eps))
					if (method %in% c("model_based_strong_clip", "model_based_fd_strong_clip") && is.null(vcov_model_clip))
						vcov_model_clip = scale_model(private$model_based_covariance_matrix(X_fit, coef_hat,
							clip_lower = strong_clip, clip_upper = 1 - strong_clip))
					if (method %in% c("stabilized_robust_fd", "model_based_fd") && is.null(grad_fd))
						grad_fd = private$finite_difference_md_gradient(X_fit, coef_hat, j_treat)
					if (method %in% c("stabilized_robust_strong_clip", "model_based_strong_clip") && is.null(grad_md_clip)) {
						comps_clip = private$compute_standardized_effect_components(X_fit, coef_hat, j_treat,
							clip_lower = strong_clip, clip_upper = 1 - strong_clip)
						g1c = as.numeric(crossprod(comps_clip$X1, comps_clip$mean1_i * (1 - comps_clip$mean1_i))) / nrow(comps_clip$X1)
						g0c = as.numeric(crossprod(comps_clip$X0, comps_clip$mean0_i * (1 - comps_clip$mean0_i))) / nrow(comps_clip$X0)
						grad_md_clip = g1c - g0c
					}
					if (method == "model_based_fd_strong_clip" && is.null(grad_fd_clip))
						grad_fd_clip = private$finite_difference_md_gradient(X_fit, coef_hat, j_treat,
							clip_lower = strong_clip, clip_upper = 1 - strong_clip)
					grad = switch(method,
						robust               = ,
						stabilized_robust    = ,
						model_based          = grad_md,
						stabilized_robust_fd = ,
						model_based_fd       = grad_fd,
						stabilized_robust_strong_clip = ,
						model_based_strong_clip       = grad_md_clip,
						model_based_fd_strong_clip    = grad_fd_clip
					)
					vcov_use = switch(method,
						robust                        = vcov_robust,
						stabilized_robust             = ,
						stabilized_robust_fd          = ,
						stabilized_robust_strong_clip = vcov_stable,
						model_based                   = ,
						model_based_fd                = vcov_model,
						model_based_strong_clip       = ,
						model_based_fd_strong_clip    = vcov_model_clip
					)
					if (is.null(grad) || is.null(vcov_use)) next
					var_md = private$variance_from_gradient(grad, vcov_use)
					if (is.finite(var_md)) return(list(var_md = var_md, vcov = vcov_use, method = method))
				}
				fallback_vcov = if (!is.null(vcov_model_clip)) vcov_model_clip else
				                if (!is.null(vcov_stable))     vcov_stable     else
				                if (!is.null(vcov_model))      vcov_model      else vcov_robust
				list(var_md = NA_real_, vcov = fallback_vcov, method = "failed")
			},
		compute_standardized_effects_r = function(fit){
			X_fit = fit$X
			coef_hat = fit$coefficients
			vcov_robust = fit$vcov
			j_treat = fit$j_treat
			estimate_only = isTRUE(fit$estimate_only)

			if (estimate_only){
				pe = gcomp_fractional_logit_point_estimate_cpp(X_fit, coef_hat, j_treat)
				return(list(
					mean1 = pe$mean1,
					mean0 = pe$mean0,
					md = pe$md,
					se_md = NA_real_,
					full_coefficients = coef_hat,
					full_vcov = NULL,
					summary_table = NULL
				))
			}
			components = private$compute_standardized_effect_components(X_fit, coef_hat, j_treat)
			var_res = private$resolve_effect_variance(X_fit, coef_hat, j_treat, vcov_robust, components,
				dispersion = fit$post_fit$sandwich_parts$dispersion)
			vcov_used = var_res$vcov
			std_err = if (!is.null(vcov_used)) sqrt(pmax(diag(vcov_used), 0)) else rep(NA_real_, length(coef_hat))
			std_err = as.numeric(std_err)
			names(std_err) = names(coef_hat)
			z_vals = rep(NA_real_, length(coef_hat))
			ok_se = is.finite(std_err) & std_err > 0
			z_vals[ok_se] = coef_hat[ok_se] / std_err[ok_se]
			names(z_vals) = names(coef_hat)
			summary_table = cbind(
				Value = coef_hat,
				`Std. Error` = std_err,
				`z value` = z_vals,
				`Pr(>|z|)` = 2 * stats::pnorm(-abs(z_vals))
			)
			list(
				mean1 = components$mean1,
				mean0 = components$mean0,
				md = components$md,
				se_md = if (is.finite(var_res$var_md)) sqrt(var_res$var_md) else NA_real_,
				full_coefficients = coef_hat,
				full_vcov = vcov_used,
				summary_table = summary_table
			)
		},
		compute_standardized_effects = function(fit){
			if (isTRUE(fit$estimate_only)){
				return(private$compute_standardized_effects_r(fit))
			}
			coef_hat = fit$coefficients
			fast = fit$post_fit
			if (is.null(fast)){
				return(private$compute_standardized_effects_r(fit))
			}
			fit$vcov = fast$vcov
			colnames(fit$vcov) = rownames(fit$vcov) = names(coef_hat)
			private$compute_standardized_effects_r(fit)
		},
		bootstrap_sample_is_usable = function(w_b, y_b, boundary_tol = 0.02, max_boundary_mass = 0.95, sep_tol = 0.02, min_group_n = 5L){
				if (length(w_b) != length(y_b) || length(y_b) == 0L) return(FALSE)
				if (any(!is.finite(y_b))) return(FALSE)
				if (!any(w_b == 1, na.rm = TRUE) || !any(w_b == 0, na.rm = TRUE)) return(FALSE)
				boundary_mass = mean(y_b <= boundary_tol | y_b >= 1 - boundary_tol)
				if (!is.finite(boundary_mass) || boundary_mass >= max_boundary_mass) return(FALSE)
				y1 = y_b[w_b == 1]
				y0 = y_b[w_b == 0]
				if (length(y1) < min_group_n || length(y0) < min_group_n) return(FALSE)
				sep_hi = min(y1, na.rm = TRUE) >= max(y0, na.rm = TRUE) + sep_tol
				sep_lo = min(y0, na.rm = TRUE) >= max(y1, na.rm = TRUE) + sep_tol
				if (isTRUE(sep_hi) || isTRUE(sep_lo)) return(FALSE)
				TRUE
			},
			weighted_gcomp_fit = function(X_full, row_weights){
				X_curr = X_full
				repeat {
					reduced = private$reduce_design_matrix_preserving_treatment(X_curr)
					X_fit = reduced$X
					j_treat = reduced$j_treat
					if (is.null(X_fit) || !is.finite(j_treat) || nrow(X_fit) <= ncol(X_fit)){
						return(NULL)
					}
					ok = is.finite(row_weights) & row_weights > 0 & is.finite(private$y)
					if (sum(ok) <= ncol(X_fit)) return(NULL)
					# Only relative weights determine this bootstrap point estimate.
					# Normalize so small scales cannot trigger premature convergence.
					fit_weights = as.numeric(row_weights[ok])
					fit_weights = fit_weights / max(fit_weights)
					mod = tryCatch(
						fast_logistic_regression_weighted_cpp(
							X = X_fit[ok, , drop = FALSE],
							y = as.numeric(private$y[ok]),
							weights = fit_weights,
							warm_start_beta = private$get_fit_warm_start_for_length("beta", ncol(X_fit)),
							warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X_fit))
						),
						error = function(e) NULL
					)
					if (is.null(mod)) return(NULL)
					coef_hat = as.numeric(mod$b)
					if (all(is.finite(coef_hat))) {
						# Only cache this fit as the next replicate's warm start when
						# it used the FULL (undropped) design -- see the matching note
						# in inference_incidence_gcomp_abstract.R's weighted_gcomp_fit().
						if (ncol(X_curr) == ncol(X_full)) {
							private$set_fit_warm_start(coef_hat, "beta", fisher = mod$fisher_information)
						}
						coef_names = colnames(X_fit)
						names(coef_hat) = coef_names
						return(list(X = X_fit, j_treat = j_treat, coefficients = coef_hat, estimate_only = TRUE))
					}
					if (ncol(X_curr) <= 2L) return(NULL)
				drop_col = gcomp_select_covariate_to_drop(X_curr, coef_hat)
					if (!is.finite(drop_col)) return(NULL)
					X_curr = X_curr[, -drop_col, drop = FALSE]
				}
			},
			weighted_gcomp_effects_from_row_weights = function(row_weights){
				# Keep a draw-specific reduced-model fallback from determining
				# the covariates retained by later weighted draws.
				original_keep = private$reduced_design_keep_cache
				on.exit(private$reduced_design_keep_cache <- original_keep, add = TRUE)
				X_full = private$build_named_design_matrix()
				fit = private$weighted_gcomp_fit(X_full, row_weights)
				if (is.null(fit) && private$harden && ncol(X_full) > 2L) {
					fit = private$weighted_gcomp_fit(X_full[, 1:2, drop = FALSE], row_weights)
				}
				if (is.null(fit)) return(NULL)
				effects = private$compute_standardized_effects_r(fit)
				if (!private$effects_are_usable(effects, estimate_only = TRUE)) return(NULL)
				effects$fit = fit
				effects
			},
			# Delta-method SE of the weighted mean difference: the weighted HC0
			# sandwich of the working model through the same standardization
			# gradient as the unweighted fit. Only the cascade's robust-sandwich
			# entries apply (the model-based ones are unweighted), so at unit
			# weights this equals the unweighted se_md (v1.0.6-TODO-88).
			weighted_gcomp_se_md = function(fit, row_weights){
				if (is.null(fit)) return(NA_real_)
				vcov_w = gcomp_weighted_logistic_sandwich_vcov(fit$X, private$y, fit$coefficients, row_weights)
				if (is.null(vcov_w)) return(NA_real_)
				robust_methods = intersect(private$variance_fallback_methods,
					c("robust", "stabilized_robust", "stabilized_robust_fd", "stabilized_robust_strong_clip"))
				if (length(robust_methods) == 0L) return(NA_real_)
				old_methods = private$variance_fallback_methods
				private$variance_fallback_methods = robust_methods
				on.exit(private$variance_fallback_methods <- old_methods, add = TRUE)
				fit$vcov = vcov_w
				fit$estimate_only = FALSE
				se = tryCatch(private$compute_standardized_effects_r(fit)$se_md, error = function(e) NA_real_)
				se = suppressWarnings(as.numeric(se)[1L])
				if (length(se) == 1L && is.finite(se) && se > 0) se else NA_real_
			},
			bootstrap_fit_from_sample = function(X_b_full, y_b){
				X_curr = X_b_full
				repeat {
					reduced = private$reduce_design_matrix_preserving_treatment(X_curr)
					X_fit = reduced$X
					j_treat = reduced$j_treat
					if (is.null(X_fit) || !is.finite(j_treat) || nrow(X_fit) <= ncol(X_fit)){
						return(NULL)
					}
					mod = tryCatch(
						fast_logistic_regression_cpp(
							X = X_fit, 
							y = as.numeric(y_b),
							warm_start_beta = private$get_fit_warm_start_for_length("beta", ncol(X_fit)),
							warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X_fit))
						),
						error = function(e) NULL
					)
					if (is.null(mod)){
						return(NULL)
					}
					coef_hat = as.numeric(mod$b)
					if (all(is.finite(coef_hat))){
						private$set_fit_warm_start(coef_hat, "beta", fisher = mod$fisher_information)
						coef_names = colnames(X_fit)
						names(coef_hat) = coef_names
						return(list(X = X_fit, j_treat = j_treat, coefficients = coef_hat))
					}
					if (ncol(X_curr) <= 2L) return(NULL)
				drop_col = gcomp_select_covariate_to_drop(X_curr, coef_hat)
					if (!is.finite(drop_col)) return(NULL)
					X_curr = X_curr[, -drop_col, drop = FALSE]
				}
			},
			bootstrap_effect_from_sample = function(X_b_full, y_b){
				if (nrow(X_b_full) == 0) return(NA_real_)
				fit = private$bootstrap_fit_from_sample(X_b_full, y_b)
				if (is.null(fit)) return(NA_real_)
				pe = gcomp_fractional_logit_point_estimate_cpp(fit$X, fit$coefficients, fit$j_treat)
				if (!is.finite(pe$md)){
					return(NA_real_)
				}
				pe$md
			},
		compute_effect_confidence_interval = function(alpha){
			z = stats::qnorm(1 - alpha / 2)
			est = private$cached_values$md
			se = private$cached_values$se_md
			if (!is.finite(est) || !is.finite(se) || se <= 0){
				return(edi_na_ci(alpha))
			}
			ci = est + c(-1, 1) * z * se
			names(ci) = edi_ci_names(alpha)
			ci
		},
		compute_effect_pvalue = function(delta){
			est = private$cached_values$md
			se = private$cached_values$se_md
			if (!is.finite(est) || !is.finite(se) || se <= 0){
				return(NA_real_)
			}
			z_stat = (est - delta) / se
			2 * stats::pnorm(-abs(z_stat))
		},
		# v1.1.0-TODO-294 TODO-4: edi_wald(se = <"classical", HC, CR>) by the delta method on the working fit
		wald_glm_parts = function(){
			private$shared(estimate_only = FALSE)
			edi_wald_gcomp_parts(private, "md")
		},
		shared = function(estimate_only = FALSE){
			if (!is.null(private$cached_values$md) && (estimate_only || !is.null(private$cached_values$summary_table))) return(invisible(NULL))
			if (estimate_only && isFALSE(private$harden)) {
				X = private$build_design_matrix()
				b = glm.fit(x = X, y = as.numeric(private$y), family = quasibinomial())$coefficients
				if (length(b) >= 2L && all(is.finite(b))) {
					eta_base = drop(X %*% b) - X[, 2L] * b[2L]
					mean1 = mean(plogis(eta_base + b[2L]))
					mean0 = mean(plogis(eta_base))
					private$gcomp_design_colnames = setdiff(colnames(X), c("(Intercept)", "treatment"))
					private$gcomp_design_j_treat = 2L
					private$cached_values$mean1 = mean1
					private$cached_values$mean0 = mean0
					private$cached_values$md = as.numeric(mean1 - mean0)
					private$cached_values$se_md = NA_real_
					return(invisible(NULL))
				}
			}
			X_full = private$build_named_design_matrix()
			fit = private$fit_fractional_logit_with_sandwich(X_full, estimate_only = estimate_only)
			effects = if (!is.null(fit)) private$compute_standardized_effects(fit) else NULL
			has_point_estimate = !is.null(effects) && private$effects_are_usable(effects, estimate_only = TRUE)
			retry_variance = has_point_estimate && !estimate_only && length(private$variance_fallback_methods) > 0L &&
				!private$effects_are_usable(effects)
			treatment_only_fallback = FALSE
			if (private$harden && ncol(X_full) > 2L && (!has_point_estimate || retry_variance)) {
				initial_fisher = private$fit_warm_start_fisher
				fallback_fit = private$fit_fractional_logit_with_sandwich(X_full[, 1:2, drop = FALSE], estimate_only = estimate_only)
				fallback_effects = if (!is.null(fallback_fit)) private$compute_standardized_effects(fallback_fit) else NULL
				if (!is.null(fallback_effects) &&
					private$effects_are_usable(fallback_effects, estimate_only = estimate_only || !has_point_estimate)) {
					fit = fallback_fit
					effects = fallback_effects
					has_point_estimate = TRUE
					treatment_only_fallback = TRUE
				} else if (has_point_estimate) {
					private$set_fit_warm_start(fit$coefficients, "beta", fisher = initial_fisher)
				}
			}
			if (!has_point_estimate) {
				private$set_failed_fit_cache()
				return(invisible(NULL))
			}
			private$gcomp_design_colnames = setdiff(colnames(fit$X), c("(Intercept)", "treatment"))
			private$gcomp_design_j_treat = fit$j_treat
			# v1.0.6-TODO-92: the treatment-only fallback drops every covariate; say so
			# (drops inside the hardened QR fit warn from fit_with_hardened_qr_column_dropping()).
			if (treatment_only_fallback) edi_warn_covariate_dropped_once(self, private, setdiff(colnames(X_full), colnames(fit$X)), "treatment_only_fallback")
			private$cached_values$summary_table = effects$summary_table
			private$cached_values$full_coefficients = effects$full_coefficients
			private$cached_values$full_vcov = effects$full_vcov
			private$cached_values$mean1 = effects$mean1
			private$cached_values$mean0 = effects$mean0
			private$cached_values$md = effects$md
			private$cached_values$se_md = effects$se_md
			# v1.0.6-TODO-88: the generic studentized bootstrap (replicate SEs and
			# the original SE) reads s_beta_hat_T; mirror se_md into it as
			# InferenceOrdinalGCompMeanDiff does. Full fits only: an estimate-only
			# fit has no SE. beta_hat_T too: the studentized rand-bootstrap's reused
			# worker reads the (t0, se0) pair from beta_hat_T/s_beta_hat_T.
			if (!estimate_only) {
				private$cached_values$beta_hat_T = effects$md
				private$cached_values$s_beta_hat_T = effects$se_md
				# v1.1.0-TODO-294 TODO-4: the working fit's post-fit (sandwich_parts, grad_md) that
				# edi_wald(se = <"classical", HC, CR>) propagates (edi_wald_gcomp_parts(), helper_robust_sandwich.R)
				private$cached_values$gcomp_wald_fit = list(post_fit = fit$post_fit, j_treat = fit$j_treat)
				if (!private$effects_are_usable(effects)) {
					reason = "variance_cascade_exhausted"
					private$cache_nonestimable_se(reason)
					edi_warn_procedure_na(self, private, procedure = "the g-computation standard error",
						reason = reason, detail = "No configured variance method produced a positive finite variance.")
				}
			}
		},
		# Pinned methods below are not function literals, so roxygen would attach a `#'` block on them to
		# the next method (it put set_testing_type's @param on $new()); their text stays as plain comments.
		# @description Uses the shared randomization two-sided p-value contract; see
		#   \code{\link[EDI:InferenceRand]{InferenceRand}}.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-7): the score randomization hook read by the
		# shared compute_score_rand_pval(). The fractional-logit working model without the treatment column; at
		# beta_T = 0 the mean difference's gradient in the coefficients is (mean mu_i (1 - mu_i)) e_T, so the estimand's
		# direction is beta_T and r_i = y_i - mu_i (prop_rand_score_fractional_logit()).
		rand_score_residuals = function(delta = 0) rand_score_at_delta(self, private, "prop_fractional_logit",
			function() prop_rand_score_fractional_logit(private), delta),
		# `Wald` is deliberately not composed: the public `get_standard_error`
		# below would collide with `Wald`'s private `get_standard_error`, and
		# R6 forbids the same name in both slots. Only the specific
		# `InferenceAsymp`-sourced piece this class actually needs
		# (`get_supported_testing_types`) is aliased directly instead.
		get_supported_testing_types_private = InferenceAsymp$private_methods$get_supported_testing_types_private,
		# @description Sets the asymptotic testing type; only \code{"wald"} is
		#   supported (v1.0.7-TODO-138: listed by \code{get_supported_testing_types()}
		#   but used to fail with "attempt to apply non-function"). See
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param testing_type \code{"wald"}.
		# @return The inference object, invisibly.
		check_testing_type_private = InferenceAsymp$private_methods$check_testing_type_private,
		# @description Computes a 1 - \code{alpha} confidence interval.
		# @param alpha The confidence level in the computed confidence interval is 1 - \code{alpha}.
		# @return A named numeric vector of length 2, the lower and upper bounds of the \eqn{1 - \alpha}
		#   Wald interval for the mean difference (names are the percentiles, e.g. \code{"2.5\%"} and
		#   \code{"97.5\%"}). Both bounds are \code{NA_real_} when the standard error is unavailable or the
		#   computation fails (a warning gives the reason).
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			edi_warn_cluster_independence_once(self, private, "wald")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			tryCatch({
				private$shared(estimate_only = FALSE)
				private$compute_effect_confidence_interval(alpha)
			}, error = function(e){
				warning("G-computation mean difference: ", conditionMessage(e))
				c(NA_real_, NA_real_)
			})
		},
		# @description Uses the shared asymptotic two-sided p-value contract; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param delta The null mean difference. Defaults to 0.
		# @return A numeric scalar two-sided Wald p-value in \eqn{[0, 1]} for the null that the mean
		#   difference equals \code{delta}, or \code{NA_real_} when the standard error is unavailable or the
		#   computation fails (a warning gives the reason).
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			edi_warn_cluster_independence_once(self, private, "wald")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			tryCatch({
				private$shared(estimate_only = FALSE)
				private$compute_effect_pvalue(delta)
			}, error = function(e){
				warning("G-computation mean difference: ", conditionMessage(e))
				NA_real_
			})
		},
		# @description Computes a Wald two-sided p-value for the treatment effect.
		# @param delta The null mean difference. Defaults to 0.
		# @return A numeric scalar two-sided Wald p-value in \eqn{[0, 1]} for the null that the mean
		#   difference equals \code{delta}, or \code{NA_real_} when the standard error is unavailable.
		compute_wald_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_two_sided_pval")
			edi_warn_cluster_independence_once(self, private, "wald")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			private$shared(estimate_only = FALSE)
			private$compute_effect_pvalue(delta)
		},
		# @description Computes a Wald confidence interval for the treatment effect.
		# @param alpha The significance level. Default 0.05.
		# @return A named numeric vector of length 2, the lower and upper bounds of the \eqn{1 - \alpha}
		#   Wald interval for the mean difference (names are the percentiles, e.g. \code{"2.5\%"} and
		#   \code{"97.5\%"}). Both bounds are \code{NA_real_} when the standard error is unavailable.
		compute_wald_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_confidence_interval")
			edi_warn_cluster_independence_once(self, private, "wald")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			private$shared(estimate_only = FALSE)
			private$compute_effect_confidence_interval(alpha)
		},
		# @description Computes a bootstrap two-sided p-value for the treatment effect.
		# @param delta The null mean difference. Defaults to 0.
		# @param B Number of bootstrap samples.
		# @param na.rm Whether to remove non-finite bootstrap replicates. Default
		#   \code{FALSE}: any non-finite replicate makes the p-value \code{NA}, with a
		#   once-per-object warning of class \code{edi_bootstrap_nonfinite_na_warning}.
		# @param boundary_tol Resample screening threshold for boundary mass near 0/1.
		# @param max_boundary_mass Reject a resample when at least this fraction is near the boundary.
		# @param sep_tol Separation tolerance used to reject nearly perfectly separated resamples.
		# @param min_group_n Minimum number of observations required in each treatment arm.
		# @param type Bootstrap p-value type. See \code{InferenceNonParamBootstrap$compute_bootstrap_two_sided_pval}.
		# @param show_progress Whether to show a progress bar.
		# @param min_number_usable_samples Minimum number of finite bootstrap samples required.
		# @param min_fraction_usable_samples Minimum fraction of the \code{B} replicates that must be
		#   finite (and pass the screening above) when \code{na.rm = TRUE}. Default 0.95. See
		#   \code{InferenceNonParamBootstrap$compute_bootstrap_two_sided_pval}.
		# @param reimpute_missing_vals_each_resample Missing covariate values in the resamples. Only
		#   \code{FALSE} (default, the design's original imputation in every resample) is available:
		#   this class's screened resampler cannot re-impute, so \code{TRUE} is refused when covariates
		#   are missing. See \code{InferenceNonParamBootstrap$compute_bootstrap_confidence_interval}.
		# @param alternative \code{"two.sided"} (default), \code{"greater"} (H1: effect > \code{delta}) or
		#   \code{"less"}. A one-sided p-value is the single tail of the signed statistic,
		#   (1 + count) / (1 + B) for the percentile and studentized types and the BCa-adjusted normal
		#   tail for \code{"bca"}; \code{"symmetric"} has none (v1.1.0-TODO-299, plan §4b).
		# @return A numeric scalar bootstrap two-sided p-value in \eqn{[0, 1]} for the null that the mean
		#   difference equals \code{delta}, or \code{NA_real_} when too few bootstrap replicates are usable.
		compute_bootstrap_two_sided_pval_private = function(delta = 0, B = 501, type = "symmetric", na.rm = FALSE,
			boundary_tol = 0.02, max_boundary_mass = 0.95, sep_tol = 0.02, min_group_n = 5L,
			show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95,
			reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"){
			edi_assert_bootstrap_reimpute_not_requested(private, reimpute_missing_vals_each_resample,
				missing(reimpute_missing_vals_each_resample), "InferencePropGCompMeanDiff")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			old_bootstrap_screening = private$bootstrap_screening_control
			private$bootstrap_screening_control = list(
				boundary_tol = boundary_tol,
				max_boundary_mass = max_boundary_mass,
				sep_tol = sep_tol,
				min_group_n = as.integer(min_group_n)
			)
			on.exit({private$bootstrap_screening_control = old_bootstrap_screening}, add = TRUE)
			# v1.1.0-TODO-299: no `bootstrap_type` here: this class's screened resampler
			# (approximate_bootstrap_distribution_beta_hat_T()) resamples subjects only.
			private$compute_bootstrap_two_sided_pval_generic(delta = delta, B = B, type = type, na.rm = na.rm, show_progress = show_progress, min_number_usable_samples = min_number_usable_samples, min_fraction_usable_samples = min_fraction_usable_samples,
				reimpute_missing_vals_each_resample = edi_bootstrap_reimpute_forward(reimpute_missing_vals_each_resample, missing(reimpute_missing_vals_each_resample)),
				alternative = alternative)
		},
		# @description Computes a bootstrap confidence interval.
		# @param alpha The confidence level 1 - \code{alpha}.
		# @param B Number of bootstrap samples.
		# @param type Bootstrap CI type.
		# @param na.rm Whether to remove non-finite bootstrap replicates.
		# @param show_progress Whether to show bootstrap progress.
		# @param boundary_tol Resample screening threshold for boundary mass near 0/1.
		# @param max_boundary_mass Reject a resample when at least this fraction is near the boundary.
		# @param sep_tol Separation tolerance used to reject nearly perfectly separated resamples.
		# @param min_group_n Minimum number of observations required in each treatment arm.
		# @param min_number_usable_samples Minimum number of finite bootstrap samples required.
		# @param reimpute_missing_vals_each_resample Missing covariate values in the resamples. Only
		#   \code{FALSE} (default, the design's original imputation in every resample) is available:
		#   this class's screened resampler cannot re-impute, so \code{TRUE} is refused when covariates
		#   are missing. See \code{InferenceNonParamBootstrap$compute_bootstrap_confidence_interval}.
		# @return A numeric vector of length 2, the lower and upper bounds of the \eqn{1 - \alpha} bootstrap
		#   confidence interval for the mean difference, or \code{NA} bounds when too few bootstrap replicates
		#   are usable.
		compute_bootstrap_confidence_interval_private = function(alpha = 0.05, B = 501, type = NULL,
			na.rm = TRUE, show_progress = TRUE, boundary_tol = 0.02, max_boundary_mass = 0.95,
			sep_tol = 0.02, min_group_n = 5L, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE){
			edi_assert_bootstrap_reimpute_not_requested(private, reimpute_missing_vals_each_resample,
				missing(reimpute_missing_vals_each_resample), "InferencePropGCompMeanDiff")
			old_bootstrap_screening = private$bootstrap_screening_control
			private$bootstrap_screening_control = list(
				boundary_tol = boundary_tol,
				max_boundary_mass = max_boundary_mass,
				sep_tol = sep_tol,
				min_group_n = as.integer(min_group_n)
			)
			on.exit({private$bootstrap_screening_control = old_bootstrap_screening}, add = TRUE)
			private$compute_bootstrap_confidence_interval_generic(
				alpha = alpha, B = B, type = type, na.rm = na.rm, show_progress = show_progress,
				min_number_usable_samples = min_number_usable_samples,
				reimpute_missing_vals_each_resample = edi_bootstrap_reimpute_forward(reimpute_missing_vals_each_resample, missing(reimpute_missing_vals_each_resample))
			)
		},
		# @description Abbreviated bootstrap sampler that reuses a bootstrap worker.
		# @param B The number of bootstrap samples (default 501).
		# @param show_progress Whether to show a progress bar.
		# @param max_resample_attempts Maximum redraw attempts per bootstrap replicate before
		#   the replicate is recorded as \code{NA}. \code{NULL} (default) uses the value set
		#   at construction time.
		# @param boundary_tol Resample screening threshold for boundary mass near 0/1.
		# @param max_boundary_mass Reject a resample when at least this fraction is near the boundary.
		# @param sep_tol Separation tolerance used to reject nearly perfectly separated resamples.
		# @param min_group_n Minimum number of observations required in each treatment arm.
		# @param debug If TRUE, return per-replicate diagnostics (values, errors,
		#   warnings) instead of just the bootstrap values.
		# @param reimpute_missing_vals_each_resample Missing covariate values in the resamples. Only
		#   \code{FALSE} (default, the design's original imputation in every resample) is available:
		#   this class's screened resampler cannot re-impute, so \code{TRUE} is refused when covariates
		#   are missing. See \code{InferenceNonParamBootstrap$compute_bootstrap_confidence_interval}.
		# @return When \code{debug = FALSE} (default), a numeric vector of length \code{B} with one
		#   bootstrap mean-difference estimate per replicate (\code{NA} for a replicate whose resample was
		#   still rejected by the screening after \code{max_resample_attempts} redraws). When
		#   \code{debug = TRUE}, a list with \code{values}, \code{errors}, \code{warnings}, \code{num_errors},
		#   \code{num_warnings}, \code{prop_iterations_with_errors}, \code{prop_iterations_with_warnings} and
		#   \code{prop_illegal_values}.
		approximate_bootstrap_distribution_beta_hat_T_private = function(B = 501, show_progress = TRUE, max_resample_attempts = NULL,
			boundary_tol = 0.02, max_boundary_mass = 0.95, sep_tol = 0.02, min_group_n = 5L, debug = FALSE,
			reimpute_missing_vals_each_resample = FALSE){
			if (should_run_asserts()) {
				assertCount(B, positive = TRUE)
			}
			edi_assert_bootstrap_reimpute_not_requested(private, reimpute_missing_vals_each_resample,
				missing(reimpute_missing_vals_each_resample), "InferencePropGCompMeanDiff")
			# The generic CI and p-value methods call this sampler without screening arguments.
			old_bootstrap_screening = private$bootstrap_screening_control
			if (!is.null(old_bootstrap_screening)) {
				if (missing(boundary_tol)) boundary_tol = old_bootstrap_screening$boundary_tol
				if (missing(max_boundary_mass)) max_boundary_mass = old_bootstrap_screening$max_boundary_mass
				if (missing(sep_tol)) sep_tol = old_bootstrap_screening$sep_tol
				if (missing(min_group_n)) min_group_n = old_bootstrap_screening$min_group_n
			}
			if (is.null(max_resample_attempts)) max_resample_attempts = private$max_resample_attempts
			if (should_run_asserts()) {
				assertCount(max_resample_attempts, positive = TRUE)
			}
			if (should_run_asserts()) {
				assertNumber(boundary_tol, lower = 0, upper = 0.5)
				assertNumber(max_boundary_mass, lower = 0, upper = 1)
				assertNumber(sep_tol, lower = 0, finite = TRUE)
			}
			if (should_run_asserts()) {
				assertCount(min_group_n, positive = TRUE)
			}
			private$shared(estimate_only = TRUE)
			private$bootstrap_screening_control = list(
				boundary_tol = boundary_tol,
				max_boundary_mass = max_boundary_mass,
				sep_tol = sep_tol,
				min_group_n = as.integer(min_group_n)
			)
			on.exit({private$bootstrap_screening_control = old_bootstrap_screening}, add = TRUE)
			# v1.0.5 TODO-129 sweep: honour set_seed() like the base class's
			# approximate_bootstrap_distribution_beta_hat_T() (same
			# save/set.seed/restore block). Before, the serial and debug paths
			# drew from the caller's global RNG stream.
			if (!is.null(private$seed)) {
				had_seed = exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
				if (had_seed) old_seed = get(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
				on.exit(
					if (had_seed) assign(".Random.seed", old_seed, envir = .GlobalEnv) else rm(".Random.seed", envir = .GlobalEnv),
					add = TRUE
				)
				set.seed(private$seed)
			}
			# v1.0.6-TODO-4: every replicate's random numbers are fixed here,
			# serially, before any work is split across workers, so replicate b
			# sees the same resamples at any core count and chunking. Its first
			# resample is drawn up front (as the base class does for all of
			# them); a resample rejected by the screening is redrawn from b's own
			# seed, drawn up front too. Before, each worker chunk drew from its
			# own RNG stream, so the seeded distribution changed with
			# set_num_cores(). With no redraws the draws equal the old serial ones.
			first_draws = lapply(seq_len(B), function(b) private$bootstrap_sample_indices(private$n))
			redraw_seeds = sample.int(.Machine$integer.max, B)
			draw_one = function(worker_state, b){
				boot_draw = first_draws[[b]]
				attempt = 1L
				repeat {
					load_res = private$load_bootstrap_sample_into_worker(worker_state, boot_draw$i_b)
					if (isTRUE(load_res$sample_usable)) {
						return(worker_state$worker_priv$bootstrap_effect_from_sample(
							load_res$X_full,
							load_res$y
						))
					}
					attempt = attempt + 1L
					if (attempt > max_resample_attempts) return(NA_real_)
					if (attempt == 2L) {
						# Switch to replicate b's own stream for its redraws,
						# leaving the caller's (or worker's) stream as it was.
						had_rng = exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
						if (had_rng) saved_rng = get(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
						on.exit(
							if (had_rng) assign(".Random.seed", saved_rng, envir = .GlobalEnv) else rm(".Random.seed", envir = .GlobalEnv),
							add = TRUE
						)
						set.seed(redraw_seeds[[b]])
					}
					boot_draw = private$bootstrap_sample_indices(private$n)
				}
			}
			if (isTRUE(debug)) {
				worker_state = private$create_bootstrap_worker_state()
				debug_results = vector("list", B)
				for (b in seq_len(B)) {
					iter_warns = character(0)
					iter_val = withCallingHandlers(
						tryCatch(draw_one(worker_state, b), error = function(e) list(val = NA_real_, error = conditionMessage(e))),
						warning = function(wrn) { iter_warns <<- c(iter_warns, conditionMessage(wrn)); invokeRestart("muffleWarning") }
					)
					debug_results[[b]] = list(
						val = if (is.list(iter_val) && !is.null(iter_val$val)) as.numeric(iter_val$val)[1L] else as.numeric(iter_val)[1L],
						errors = if (is.list(iter_val) && !is.null(iter_val$error)) iter_val$error else character(0),
						warnings = iter_warns
					)
				}
				debug_results = debug_results[!vapply(debug_results, is.null, logical(1))]
				if (length(debug_results) == 0L) {
					if (should_run_asserts()) {
						stop("All bootstrap iterations failed or returned invalid results. Check for worker crashes or out-of-memory issues.")
					}
				}
				values = sapply(debug_results, `[[`, "val")
				errors_list = lapply(debug_results, `[[`, "errors")
				warnings_list = lapply(debug_results, `[[`, "warnings")
				num_errors_vec = lengths(errors_list)
				num_warnings_vec = lengths(warnings_list)
				return(list(
					values = values,
					errors = errors_list,
					warnings = warnings_list,
					num_errors = num_errors_vec,
					num_warnings = num_warnings_vec,
					prop_iterations_with_errors = mean(num_errors_vec > 0),
					prop_iterations_with_warnings = mean(num_warnings_vec > 0),
					prop_illegal_values = mean(!is.finite(values))
				))
			}
			actual_cores = private$effective_parallel_cores("bootstrap", self$num_cores)
			chunk_n = max(1L, min(as.integer(actual_cores), as.integer(B)))
			chunk_id = ceiling(seq_len(B) / ceiling(B / chunk_n))
			chunks = split(seq_len(B), chunk_id)
			run_chunk = function(idxs){
				worker_state = private$create_bootstrap_worker_state()
				out = numeric(length(idxs))
				for (k in seq_along(idxs)) out[k] = draw_one(worker_state, idxs[[k]])
				out
			}
			if (actual_cores <= 1L) {
				return(as.numeric(run_chunk(seq_len(B))))
			}
			as.numeric(unlist(private$par_lapply(
				chunks,
				run_chunk,
				n_cores = actual_cores,
				show_progress = show_progress
			)))
		}
	),
	overrides = list(
		public = c(
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_bootstrap_confidence_interval_private",
			"compute_rand_two_sided_pval_private",
			"compute_bootstrap_two_sided_pval_private",
			"approximate_bootstrap_distribution_beta_hat_T_private",
			"compute_treatment_estimate_during_randomization_inference",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate",
			"compute_randomization_worker_estimate",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported"
		)
	),
	metadata = list(likelihood_tier = "none")
)

gcomp_regularize_symmetric_matrix = function(mat, ridge_factor, inverse) {
	if (is.null(mat) || !is.matrix(mat) || any(!is.finite(mat))) return(NULL)
	sym = (mat + t(mat)) / 2
	eig = tryCatch(eigen(sym, symmetric = TRUE), error = function(e) NULL)
	if (is.null(eig) || any(!is.finite(eig$values))) return(NULL)
	scale = max(1, max(abs(eig$values), na.rm = TRUE))
	floor_val = ridge_factor * scale
	vals = pmax(eig$values, floor_val)
	if (inverse) vals = 1 / vals
	out = eig$vectors %*% diag(vals, nrow = length(vals)) %*% t(eig$vectors)
	out = (out + t(out)) / 2
	dimnames(out) = dimnames(mat)
	out
}
