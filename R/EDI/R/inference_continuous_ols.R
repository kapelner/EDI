#' OLS Inference for Continuous Responses
#'
#' Fits an ordinary least squares regression for continuous responses:
#' \eqn{Y_i = \beta_0 + \beta_T W_i + X_i^\top \gamma + \epsilon_i}, using the
#' treatment indicator and, optionally, all recorded covariates as predictors
#' (uncentered, no treatment-covariate interactions — see
#' \code{\link[EDI:InferenceContinLin]{InferenceContinLin}} for the
#' centered-covariate, interacted variant). \eqn{\hat\beta_T} is a mean
#' difference on the response's natural scale. \code{likelihood_tier =
#' "full"}: Wald, score, gradient, and likelihood-ratio tests are all
#' available (\code{\link{fast_ols_cpp}}/\code{\link{fast_ols_with_var_cpp}}),
#' with the parametric-likelihood bootstrap using the OLS Gaussian-errors
#' model as the generative null. Standard errors are the closed-form OLS
#' variance under homoskedastic errors (unlike
#' \code{\link[EDI:InferenceContinLin]{InferenceContinLin}}'s HC2
#' heteroskedasticity-robust SE). Warm starts are disabled
#' (\code{fit_warm_start_enabled = FALSE} set at construction) because OLS is
#' a closed-form estimator and gains nothing from an iterative optimizer's
#' warm-started initial values. Validity requires the usual OLS assumptions:
#' correctly specified linear predictor, and (for the asymptotic/likelihood
#' inference path specifically) homoskedastic, approximately normal errors;
#' the randomization-inference path relies only on randomization of \eqn{W}.
#'
#' @section Blocking designs:
#' On a blocking design
#' (\code{\link[EDI:DesignFixedBlocking]{DesignFixedBlocking}} and relatives)
#' the regression-type inference classes do \emph{not} add block fixed effects
#' (or block-by-treatment interactions) automatically: the model uses only the
#' covariate matrix. Whether the blocks enter the regression therefore depends
#' on how they were supplied: not at all with \code{m=}; as dummies when the
#' blocking column is a factor/character (or few-level integer) covariate; as a
#' single linear term when it is numeric. Randomization, bootstrap and
#' jackknife inference are block-aware regardless; only the model-based
#' (asymptotic, likelihood) path ignores the blocks.
#'
#' When the proportion treated is the same in every block, the pooled
#' treatment estimate of a linear model is unbiased and its model-based SE is
#' conservative (it is inflated by the block variation it fails to remove), at a
#' cost in power. If the proportion treated differs across blocks (for example
#' \code{equal_block_sizes = FALSE} with very small blocks and an extreme
#' \code{prob_T}, where per-block rounding changes the allocation, or a
#' user-supplied \code{m}), the pooled treated-vs-control comparison is
#' confounded by block (Simpson's paradox) and can be biased; then include the
#' blocking covariate(s) explicitly as factor covariates. For non-linear models
#' (GLM, ordinal, survival) omitting blocks changes the estimand to a
#' block-marginal effect. See \code{DesignFixedBlocking}.
#'
#' @references Rosenbaum, P. R. (2002). \emph{Observational Studies} (2nd
#'   ed.). Springer, for the OLS mean-difference estimator's design-based
#'   justification under randomization.
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'continuous')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rnorm(10))
#' inf = InferenceContinOLS$new(seq_des)
#' inf$compute_estimate()
#' }
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged). At \code{delta != 0} it tests the additive sharp null
#' \eqn{Y_i(1) = Y_i(0) + \delta}: the null fit is refit on the imputed control outcomes
#' \eqn{Y_i - \delta W_i}, which do not depend on the assignment either. Transformed
#' responses are refused.
#' Here \eqn{r_i} are the residuals of the null fit
#' \eqn{Y_i = \beta_0 + X_i^\top\gamma + \epsilon_i} (the factor
#' \eqn{1/\sigma^2} is common to every redraw).
#'
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))}
#' inverts this test: the
#' \eqn{\delta} whose score p-value is at least \code{alpha}, all computed on one set of
#' \code{r} reference allocations shared by every \eqn{\delta} (all \code{r} draws at
#' every \eqn{\delta}; a \eqn{\delta} costs one null fit and a dot product per draw).
#' The scores are linear in \eqn{\delta}, \eqn{r(\delta) = r(0) - \delta M W} with \eqn{M}
#' the null fit's residual projection, so the interval is solved exactly with no search: the
#' hull of the accepted \eqn{\delta}, with infinite ends when the test cannot reject
#' (\eqn{2/(r + 1) \ge \alpha}).
#' @eval rd_small_sample_section("InferenceContinOLS")
#' @export
InferenceContinOLS = define_inference_class(
	classname = "InferenceContinOLS",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap"
	),
	metadata = list(likelihood_tier = "full", response_types = "continuous", supports_additive_delta_shift = TRUE),
	overrides = list(
		public = c(
			"compute_estimate", "compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_two_sided_pval_private",
			"get_supported_testing_types_private",
			"compute_asymp_confidence_interval_private",
			"compute_rand_two_sided_pval_private",
			"check_testing_type_private",
			"cached_mod", "supports_lik_ratio_param_bootstrap", "supports_likelihood_tests",
			"simulate_under_lik_null", "get_likelihood_test_spec", "shared",
			"compute_fast_randomization_distr",
			"compute_fast_non_param_bootstrap_distr",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate",
			"get_supported_testing_types_impl",
			"supports_bartlett_likelihood_ratio_approx", "get_bartlett_factor_approx",
			"get_standard_error", "get_degrees_of_freedom"
		)
	),
	public = list(
		#' @description Initialize inference for the OLS model \eqn{Y_i = \beta_0 +
		#'   \beta_T W_i + X_i^\top \gamma + \epsilon_i}; see
		#'   \code{\link[EDI:InferenceContinOLS]{InferenceContinOLS}} for the model
		#'   form. Disables warm-started optimizer initial values (not applicable to
		#'   this closed-form estimator). Does not fit the model; the fit is
		#'   deferred to the first call to \code{compute_estimate()} or a method
		#'   that requires it.
		#' @param des_obj A completed \code{Design} object with a continuous response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose Whether to print progress messages.
		#' @param max_resample_attempts Maximum number of times a single bootstrap replicate
		#'   may be redrawn when the drawn sample fails validity screening. Default \code{50L}.
		#' @param harden  		Whether to apply robustness measures.
		#' @param smart_cold_start_default Flag for consistent API.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, max_resample_attempts = 50L, harden = TRUE, smart_cold_start_default = NULL){
			if (should_run_asserts()) {
				assertCount(max_resample_attempts, positive = TRUE)
			}
			super$initialize(des_obj = des_obj, verbose = verbose, harden = harden, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			private$fit_warm_start_enabled = FALSE
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}

			private$max_resample_attempts = max_resample_attempts
		},
		#' @description Fits the OLS model
		#'   (\code{\link{fast_ols_cpp}}/\code{\link{fast_ols_with_var_cpp}}) and
		#'   returns \eqn{\hat\beta_T}. If not hardened
		#'   (\code{private$harden == FALSE}), fits directly on the full design
		#'   matrix; otherwise uses QR column-dropping hardening to handle
		#'   rank-deficient designs. A fit with a non-finite treatment coefficient
		#'   is cached as nonestimable rather than returned.
		#' @param estimate_only If TRUE, skip variance component calculations.
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			cv = private$cached_values
			if (!is.null(cv$beta_hat_T)) {
				if (estimate_only || !is.null(cv$s_beta_hat_T)) return(cv$beta_hat_T)
			}
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		#' @description Refits the OLS model with subject/block-level weights applied
		#'   to a weighted least-squares fit (EDI's native kernel) — Bayesian-bootstrap
		#'   or nonparametric-bootstrap draw weights, expanded to row level via
		#'   \code{private$expand_subject_or_block_weights_to_row_weights()} — and
		#'   returns the reweighted estimate \eqn{\hat\beta_T^{(w)}}. When
		#'   \code{estimate_only = FALSE}, also computes a weighted-residual variance
		#'   estimate for internal bootstrap diagnostics. Rows with non-finite or
		#'   non-positive weight, or non-finite response, are dropped from the
		#'   weighted fit; if no rows remain, or the fit fails, the estimate is
		#'   \code{NA}.
		#' @param subject_or_block_weights Bootstrap weights at the subject or block level.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			X_full = private$create_design_matrix()
			weighted_linear_bootstrap_estimate(private, X_full, 2L, row_weights,
				estimate_only, as.numeric)
		}
	),
	private = list(
		cached_mod = NULL,
		max_resample_attempts = NULL,
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-3): the score randomization hook read by
		# the shared compute_score_rand_pval(). Null fit y ~ 1 + X (treatment column dropped); the score of beta_T is
		# sum_i w_i e_i / sigma^2, so r_i = the null least-squares residuals (C++ ols_null_unit_scores_cpp()).
		# Plan TODO-13: at delta != 0 the same null fit on y - delta w; r(delta) = r0 - delta * M w is linear in delta
		# (rand_score_delta_slope() gives M w), so the score CI is solved in closed form (rand_score_linear_ci_cpp()).
		rand_score_residuals = function(delta = 0) continuous_rand_score_cached(private, function(y)
			continuous_rand_score_ols(continuous_rand_score_null_design(private$create_design_matrix()), y), delta),
		rand_score_delta_slope = function() continuous_rand_score_slope(private, function(y)
			continuous_rand_score_ols(continuous_rand_score_null_design(private$create_design_matrix()), y)),
		compute_fast_non_param_bootstrap_distr = function(boot_draws, bootstrap_type = NULL){
			# The compiled kernel implements ordinary row-IID resampling for the
			# additive OLS model only. Keep all structured designs and non-default
			# bootstrap schemes on the existing worker path.
			if (!is.null(bootstrap_type) || is.null(private$des_obj)) return(NULL)
			design_classes = class(private$des_obj)
			if (!any(design_classes %in% c("DesignFixedBernoulli", "DesignSeqOneByOneBernoulli"))) return(NULL)
			des = private$des_obj
			if (isTRUE(des$is_blocking_design()) || isTRUE(des$is_matching_design()) || isTRUE(des$is_a_cluster_capable())) return(NULL)
			n = as.integer(private$n)
			if (length(boot_draws) == 0L || n <= 0L) return(NULL)
			indices = lapply(boot_draws, function(draw){
				if (!is.list(draw) || is.null(draw$i_b) || !is.null(draw$m_vec_b)) return(NULL)
				i_b = as.integer(draw$i_b)
				if (length(i_b) != n || anyNA(i_b) || any(i_b < 1L | i_b > n)) return(NULL)
				i_b
			})
			if (any(vapply(indices, is.null, logical(1)))) return(NULL)
			X_full = private$create_design_matrix()
			w = as.numeric(private$w)
			y = as.numeric(private$y)
			if (nrow(X_full) != n || ncol(X_full) < 2L || length(w) != n || length(y) != n ||
					!identical(as.numeric(X_full[, 2L]), w)) return(NULL)
			# The worker's hardened QR keeps the treatment column and drops
			# collinear covariates. The batch kernel does not implement that policy,
			# so one unsafe draw sends the whole distribution through the worker.
			full_rank_draw = vapply(indices, function(idx){
				length(idx) > ncol(X_full) && qr(X_full[idx, , drop = FALSE])$rank == ncol(X_full)
			}, logical(1))
			if (!all(full_rank_draw)) return(NULL)
			X_covars = if (ncol(X_full) > 2L) {
				as.matrix(X_full[, -(1:2), drop = FALSE])
			} else {
				matrix(numeric(0), nrow = n, ncol = 0L)
			}
			indices0 = do.call(cbind, lapply(indices, function(idx) idx - 1L))
			storage.mode(indices0) = "integer"
			out = tryCatch(
				compute_ols_bootstrap_parallel_cpp(
					X_covars, y, as.integer(w), indices0,
					private$n_cpp_threads(length(boot_draws))
				),
				error = function(e) NULL
			)
			if (is.null(out) || length(out) != length(boot_draws) || any(!is.finite(out))) return(NULL)
			as.numeric(out)
		},
		compute_fast_randomization_distr = function(y, permutations, delta, transform_responses, zero_one_logit_clamp = .Machine$double.eps){
			# The kernel implements the additive sharp-null construction only; the
			# generic worker remains authoritative for transformed outcomes and
			# matching permutations.
			if (!identical(transform_responses, "none") || !is.null(permutations$m_mat)) return(NULL)
			w_mat = permutations$w_mat
			if (is.null(w_mat)) return(NULL)
			w_mat = as.matrix(w_mat)
			if (nrow(w_mat) != as.integer(private$n) || ncol(w_mat) == 0L) return(NULL)
			storage.mode(w_mat) = "integer"
			X_full = private$create_design_matrix()
			X_covars = if (ncol(X_full) > 2L) {
				as.matrix(X_full[, -(1:2), drop = FALSE])
			} else {
				matrix(numeric(0), nrow = as.integer(private$n), ncol = 0L)
			}
			compute_ols_distr_parallel_cpp(
				X_covars, as.numeric(y), w_mat, as.numeric(delta),
				private$n_cpp_threads(ncol(w_mat))
			)
		},
		compute_fast_rand_bootstrap_distr = function(y0_full, rand_bootstrap_draws, delta, transform_responses, zero_one_logit_clamp = .Machine$double.eps){
			# the OLS kernel only implements the additive sharp-null shift
			if (delta != 0 && !identical(transform_responses, "none")) return(NULL)
			mats = private$rand_bootstrap_draw_matrices(rand_bootstrap_draws)
			if (is.null(mats)) return(NULL)
			X_full = private$create_design_matrix()
			Xc = if (ncol(X_full) > 2L) {
				as.matrix(X_full[, -(1:2), drop = FALSE])
			} else {
				matrix(numeric(0), nrow = as.integer(private$n), ncol = 0L)
			}
			compute_rand_bootstrap_ols_parallel_cpp(
				as.numeric(y0_full), Xc, mats$i_mat, mats$w_mat,
				as.numeric(delta), mats$noise_mat, private$n_cpp_threads(ncol(mats$w_mat))
			)
		},
		# Affine decomposition of the BRT null draws for the closed-form CI. The statistic is
		# the treatment coefficient of OLS on [1, w_fresh, Xc]; shifting responses by
		# delta * (w_fresh - w_obs) moves that coefficient by delta * (1 - g_b) where g_b is
		# the w_fresh-coefficient of regressing w_obs on the same design matrix. Both A_b and
		# g_b come from one QR per draw with a two-column response.
		compute_rand_bootstrap_ci_affine_coefs = function(rand_bootstrap_draws){
			n = as.integer(private$n)
			B = length(rand_bootstrap_draws)
			if (B == 0L) return(NULL)
			y_raw = as.numeric(private$y)
			w_obs = as.numeric(private$w)
			# use the same (hardened) covariate columns as the full-data design matrix
			X_full = private$create_design_matrix()
			Xc = if (ncol(X_full) > 2L) as.matrix(X_full[, -(1:2), drop = FALSE]) else NULL
			A = rep(NA_real_, B)
			cc = rep(NA_real_, B)
			for (b in seq_len(B)) {
				draw = rand_bootstrap_draws[[b]]
				if (is.null(draw$w_b) || length(draw$i_b) != n || length(draw$w_b) != n) return(NULL)
				w_f = as.numeric(draw$w_b)
				n_T = sum(w_f == 1)
				if (n_T == 0L || n_T == n) next
				M_b = if (is.null(Xc)) {
					cbind(1, w_f)
				} else {
					cbind(1, w_f, Xc[draw$i_b, , drop = FALSE])
				}
				coefs = tryCatch(
					edi_lm_fit(M_b, cbind(y_raw[draw$i_b], w_obs[draw$i_b]))$coefficients,
					error = function(e) NULL
				)
				if (is.null(coefs) || anyNA(coefs[2L, ])) next
				A[b] = as.numeric(coefs[2L, 1L])
				cc[b] = 1 - as.numeric(coefs[2L, 2L])
			}
			list(A = A, c = cc)
		},
		get_standard_error = function() edi_cached_value_after_shared_fit(private, "s_beta_hat_T"),
		get_degrees_of_freedom = function() edi_cached_value_after_shared_fit(private, "df"),
		# v1.1.0-TODO-294 TODO-2 / TODO-3: the least-squares fit behind edi_wald(se = <"classical", HC, CR>):
		# the design as fitted (after hardening's column dropping), y and the treatment column. The Wald family
		# hands it to the C++ sandwich engine (edi_unified_wald_sandwich_fit()); NULL when there is no usable fit.
		wald_linear_parts = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(ctx$X)) return(NULL)
			list(X = ctx$X, y = as.numeric(private$y), j = as.integer(ctx$j_treat))
		},
		# TODO-103: on cluster-randomized designs replace the homoskedastic
		# independent-subjects SE with a CR2 (Bell-McCaffrey) cluster-robust SE
		# (Satterthwaite df, G - 1 fallback). No-op when the design has no usable cluster ids.
		apply_cluster_robust_se = function(X_fit, j, coef_hat){
			ids = design_cluster_ids_for_inference(private$des_obj, private$des_obj_priv_int, nrow(X_fit))
			if (is.null(ids)) return(invisible(FALSE))
			cr = cluster_robust_cr2_variance_cpp(X_fit, private$y, coef_hat, ids, j)
			if (is.null(cr)) return(invisible(FALSE))
			private$cached_values$s_beta_hat_T = sqrt(cr$ssq)
			private$cached_values$df = cr$df
			private$cached_values$cluster_robust_se_applied = TRUE
			# v1.0.7-TODO-86: the summary table's SEs follow the CR2 covariance too.
			V = cr$vcov
			if (is.matrix(V) && nrow(V) == ncol(X_fit) && ncol(V) == ncol(X_fit) && !is.null(private$cached_values$full_coefficients)) {
				dimnames(V) = list(colnames(X_fit), colnames(X_fit))
				private$cached_values$full_vcov = V
			}
			invisible(TRUE)
		},
		shared = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			X_full = private$create_design_matrix()

			if (!private$harden) {
				if (estimate_only) {
					res = fast_ols_cpp(X_full, private$y)
					private$cached_values$beta_hat_T = as.numeric(res$b[2])
				} else {
					res = fast_ols_with_var_cpp(X_full, private$y, j = 2L)
					private$cached_values$beta_hat_T = as.numeric(res$b[2])
					private$cached_values$s_beta_hat_T = if (is.finite(res$ssq_b_2)) sqrt(res$ssq_b_2) else NA_real_
					private$cached_values$df = nrow(X_full) - ncol(X_full)
					ols_cache_full_coefficients(private, X_full, res)
					private$apply_cluster_robust_se(X_full, 2L, as.numeric(res$b))
					private$cached_values$likelihood_test_context = list(X = X_full, j_treat = 2L, full_fit = res)
					private$cached_mod = res
				}
				return(invisible(NULL))
			}

			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = 2L,
				fit_fun = function(X_fit){
					if (estimate_only) {
						res = fast_ols_cpp(X_fit, private$y)
						list(b = res$b, XtX = res$XtX, ssq_b_2 = NA_real_)
					} else {
						fast_ols_with_var_cpp(X_fit, private$y, j = 2L)
					}
				},
				fit_ok = function(mod, X_fit, keep){
					!is.null(mod) && length(mod$b) >= 2L && is.finite(mod$b[2])
				}
			)
			if (is.null(attempt$fit) || !is.finite(attempt$fit$b[2])){
				private$cached_values$beta_hat_T = NA_real_
				private$cached_values$s_beta_hat_T = NA_real_
				private$cached_values$df = NA_real_
				return(invisible(NULL))
			}
			private$cached_values$beta_hat_T = as.numeric(attempt$fit$b[2])
			if (estimate_only) return(invisible(NULL))

			private$cached_values$s_beta_hat_T = if (is.finite(attempt$fit$ssq_b_2)) sqrt(attempt$fit$ssq_b_2) else NA_real_
			private$cached_values$df = nrow(attempt$X) - ncol(attempt$X)
			ols_cache_full_coefficients(private, attempt$X, attempt$fit)
			private$apply_cluster_robust_se(attempt$X, 2L, as.numeric(attempt$fit$b))

			private$cached_values$likelihood_test_context = list(
				X = attempt$X,
				j_treat = 2L,
				full_fit = attempt$fit
			)
			private$cached_mod = attempt$fit
		},
		supports_lik_ratio_param_bootstrap = function() TRUE,
		supports_likelihood_tests = function() TRUE,
		simulate_under_lik_null = function(spec, delta, null_fit){
			b_null = as.numeric(null_fit$b)
			# Residual variance estimate from full fit
			y_orig = as.numeric(private$y)
			X_orig = spec$X
			# Sigma_hat^2 = RSS / (n - p)
			rss = sum((y_orig - as.numeric(X_orig %*% as.numeric(spec$full_fit$b)))^2)
			sigma = sqrt(rss / (nrow(X_orig) - ncol(X_orig)))

			mu = as.numeric(spec$X %*% b_null)
			y_sim = mu + rnorm(length(mu), mean = 0, sd = sigma)

			X_fit = spec$X
			j = spec$j

			full_fit_boot = fast_ols_cpp(X_fit, y_sim)

			sig2 = spec$full_fit$sigma2_hat
			linear_bootstrap_likelihood_spec(X_fit, y_sim, j, full_fit_boot, sig2,
				linear_native_coefficients)
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X_fit = ctx$X
			y = as.numeric(private$y)
			j_treat = as.integer(ctx$j_treat)
			sig2 = private$cached_mod$sigma2_hat
			linear_likelihood_test_spec(X_fit, y, j_treat, private$cached_mod, sig2,
				linear_native_coefficients)
		},
		# @description Uses the shared asymptotic confidence-interval contract; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param alpha The confidence level in the computed confidence
		#   interval is 1 - \code{alpha}. The default is 0.05.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (should_run_asserts()) assert_open_unit_interval(alpha)
			cv = private$cached_values
			if (is.null(cv$s_beta_hat_T)) {
				private$shared(estimate_only = FALSE)
				cv = private$cached_values
			}
			est = cv$beta_hat_T
			se = cv$s_beta_hat_T
			df = cv$df
			if (is.null(df)) df = NA_real_
			# v1.0.7-TODO-181: NA with a warning (e.g. no residual degrees of freedom), never a silent NA.
			if (length(est) != 1L || !is.finite(est) || !is.finite(se) || se <= 0) {
				return(edi_wald_unavailable_na(self, private, alpha = alpha, reason = edi_wald_se_na_reason(private)))
			}
			mult = if (!is.finite(df)) stats::qnorm(1 - alpha / 2) else stats::qt(1 - alpha / 2, df = df)
			ci = c(est - mult * se, est + mult * se)
			names(ci) = edi_ci_names(alpha)
			ci
		},
		# @description Uses the shared asymptotic two-sided p-value contract; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param delta The null difference to test against. Default is zero.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			cv = private$cached_values
			if (is.null(cv$s_beta_hat_T)) {
				private$shared(estimate_only = FALSE)
				cv = private$cached_values
			}
			est = cv$beta_hat_T
			se = cv$s_beta_hat_T
			df = cv$df
			if (is.null(df)) df = NA_real_
			if (length(est) != 1L || !is.finite(est) || !is.finite(se) || se <= 0) {
				return(edi_wald_unavailable_na(self, private, reason = edi_wald_se_na_reason(private)))
			}
			val = (est - delta) / se
			if (is.finite(df)) 2 * stats::pt(-abs(val), df = df) else 2 * stats::pnorm(-abs(val))
		}
	)
)

# v1.0.7-TODO-86: cache the named coefficient vector and the homoskedastic
# covariance sigma2_hat * (X'X)^{-1} of an OLS fit on X_fit, so get_summary()
# (edi_build_summary_table) prints every coefficient row, not only treatment.
# Columns dropped by hardening are absent from X_fit and so from the table.
# On failure (no names, singular X'X) the entries are cleared and the summary
# falls back to its one-row treatment table.
ols_cache_full_coefficients = function(private, X_fit, fit) {
	private$cached_values$full_coefficients = NULL
	private$cached_values$full_vcov = NULL
	b = as.numeric(fit$b)
	nms = colnames(X_fit)
	if (is.null(nms) || length(b) != ncol(X_fit) || anyNA(nms)) return(invisible(FALSE))
	names(b) = nms
	private$cached_values$full_coefficients = b
	sig2 = suppressWarnings(as.numeric(fit$sigma2_hat))
	XtX = fit$XtX
	if (length(sig2) == 1L && is.finite(sig2) && is.matrix(XtX) && all(dim(XtX) == length(b))) {
		XtX_inv = tryCatch(solve(XtX), error = function(e) NULL)
		if (is.matrix(XtX_inv)) {
			V = sig2 * XtX_inv
			dimnames(V) = list(nms, nms)
			private$cached_values$full_vcov = V
		}
	}
	invisible(TRUE)
}

weighted_linear_bootstrap_estimate = function(private, X_fit, j_treat, row_weights,
		estimate_only, as_response, validate_design = FALSE) {
	# a reweighted fit invalidates the full-data coefficient table (v1.0.7-TODO-86)
	private$cached_values$full_coefficients = NULL
	private$cached_values$full_vcov = NULL
	keep = is.finite(row_weights) & row_weights > 0 & is.finite(private$y)
	if ((validate_design && (is.null(X_fit) || !is.finite(j_treat))) || !any(keep)) {
		private$cached_values$beta_hat_T = NA_real_
		private$cached_values$s_beta_hat_T = NA_real_
		private$cached_values$df = NA_real_
		return(NA_real_)
	}
	w_eff = as.numeric(row_weights[keep])
	X_sub = X_fit[keep, , drop = FALSE]
	y_sub = as.numeric(private$y[keep])
	# Native weighted least squares (edi_lm_fit, owner decision 2026-12-14):
	# aliased columns come back NA as lm.wfit's did.
	fit = tryCatch(edi_lm_fit(X_sub, y_sub, w_eff), error = function(e) NULL)
	coef_hat = if (!is.null(fit)) as.numeric(fit$coefficients) else numeric(0)
	if (length(coef_hat) < j_treat || !is.finite(coef_hat[j_treat])) {
		private$cached_values$beta_hat_T = NA_real_
		private$cached_values$s_beta_hat_T = NA_real_
		private$cached_values$df = NA_real_
		return(NA_real_)
	}
	private$cached_values$beta_hat_T = coef_hat[j_treat]
	if (!estimate_only) {
		df = sum(keep) - length(coef_hat)
		se = if (df > 0L) {
			residuals = fit$residuals
			sigma2_w = sum(w_eff * residuals^2) / df
			var_j = tryCatch(solve(crossprod(X_sub * sqrt(w_eff)))[j_treat, j_treat], error = function(e) NA_real_)
			if (is.finite(var_j) && var_j > 0) sqrt(sigma2_w * var_j) else NA_real_
		} else NA_real_
		private$cached_values$s_beta_hat_T = if (is.finite(se) && se > 0) se else NA_real_
		private$cached_values$df = df
	} else {
		private$cached_values$s_beta_hat_T = NA_real_
		private$cached_values$df = NA_real_
	}
	private$cached_values$beta_hat_T
}

#' Native least-squares fit, a drop-in for stats::lm.fit() / stats::lm.wfit()
#'
#' Owner decision 2026-12-14: package code never calls \code{lm.fit} /
#' \code{lm.wfit}; this wrapper of \code{edi_lm_fit_cpp()} (src/fast_ols.cpp)
#' solves the normal equations by Cholesky and reproduces lm.fit's rank rule:
#' columns are taken left to right, and a column whose norm left after
#' projection onto the kept columns is below 1e-7 times its own norm is aliased
#' (coefficient \code{NA}), so the first columns of a collinear set are kept.
#' When the Cholesky factor leaves any doubt (a remaining-norm ratio below 1e-5,
#' or a column-normalized condition number too large for the ratios to be
#' trusted), the aliased set and the coefficients come from an exact port of
#' lm.fit's LINPACK QR (dqrdc2). Full-rank coefficients can differ from lm.fit's by about
#' \code{kappa(X)^2 * 1e-16}, a difference the owner accepted.
#'
#' @param x Numeric design matrix (n x p).
#' @param y Numeric response vector, or an n x m matrix of responses.
#' @param w Optional nonnegative weights (as \code{lm.wfit}): rows with zero
#'   weight are left out of the fit and of \code{df.residual}.
#' @return A list with \code{coefficients} (named like lm.fit's, \code{NA}
#'   for aliased columns; a p x m matrix when \code{y} is a matrix),
#'   unweighted \code{residuals} and \code{fitted.values} for every row,
#'   \code{rank}, \code{pivot} (kept columns first, as \code{qr()$pivot}),
#'   \code{df.residual} and \code{used_qr} (whether the QR path decided the rank).
#' @keywords internal
#' @noRd
edi_lm_fit = function(x, y, w = NULL){
	if (!is.matrix(x)) x = as.matrix(x)
	if (!is.double(x)) storage.mode(x) = "double"
	y_is_matrix = is.matrix(y)
	if (!is.double(y)) {
		if (y_is_matrix) storage.mode(y) = "double" else y = as.numeric(y)
	}
	res = edi_lm_fit_cpp(x, y, w)
	cn = colnames(x)
	if (y_is_matrix) {
		dim(res$coefficients) = c(ncol(x), ncol(y))
		dimnames(res$coefficients) = list(if (is.null(cn)) paste0("x", seq_len(ncol(x))) else cn, colnames(y))
		dim(res$residuals) = dim(y)
		dim(res$fitted.values) = dim(y)
	} else if (!is.null(cn)) {
		names(res$coefficients) = cn
	}
	res
}

linear_lm_coefficients = function(X, y) edi_lm_fit(X, y)$coefficients

linear_native_coefficients = function(X, y) fast_ols_cpp(X, y)$b

linear_null_fit = function(X, y, j, delta, fit_coefficients) {
	X_null = X[, -j, drop = FALSE]
	y_null = y - as.numeric(X[, j] * delta)
	coef_null = fit_coefficients(X_null, y_null)
	b = numeric(ncol(X))
	b[j] = delta
	b[-j] = as.numeric(coef_null)
	list(b = b, rss = sum((y_null - as.numeric(X_null %*% coef_null))^2))
}

linear_bootstrap_likelihood_spec = function(X, y, j, full_fit, sig2, fit_coefficients) {
	list(
		full_fit = full_fit,
		fit_null = function(d, start = NULL) linear_null_fit(X, y, j, d, fit_coefficients),
		neg_loglik = function(fit) {
			rss = if (!is.null(fit$rss)) fit$rss else sum((y - as.numeric(X %*% as.numeric(fit$b)))^2)
			0.5 * rss / sig2
		}
	)
}

linear_likelihood_test_spec = function(X, y, j, full_fit, sig2, fit_coefficients) {
	list(
		X = X,
		y = y,
		j = j,
		full_fit = full_fit,
		fit_null = function(delta, start = NULL) linear_null_fit(X, y, j, delta, fit_coefficients),
		score = function(fit) as.numeric(t(X) %*% (y - X %*% as.numeric(fit$b)) / sig2),
		observed_information = function(fit) (t(X) %*% X) / sig2,
		fisher_information = function(fit) (t(X) %*% X) / sig2,
		neg_loglik = function(fit) {
			if (!is.null(fit$rss)) return(0.5 * fit$rss / sig2)
			0.5 * sum((y - as.numeric(X %*% as.numeric(fit$b)))^2) / sig2
		}
	)
}
