#' Lin (2013) Covariate-Adjusted OLS Inference for Continuous Responses
#'
#' Fits Lin's (2013) covariate-adjusted linear estimator for continuous
#' responses: OLS of \eqn{Y_i} on \eqn{[1, W_i, X_i^c, W_i X_i^c]}, where
#' \eqn{X_i^c = X_i - \bar X} are covariates centered at their sample means
#' and \eqn{W_i X_i^c} are treatment-by-centered-covariate interactions
#' (omitted when there are no covariates, reducing to plain OLS with
#' \eqn{\hat\beta_T} the simple mean difference). Centering makes
#' \eqn{\hat\beta_T} interpretable as the average treatment effect regardless
#' of whether interactions are included, following the design-based
#' reinterpretation of Freedman's critique of ANCOVA in randomized
#' experiments. Standard errors use the HC2 heteroskedasticity-consistent
#' (Huber-White-type) covariance estimator (\code{\link{ols_hc2_post_fit_cpp}}),
#' not classical OLS SEs assuming homoskedasticity — this is the estimator
#' Lin (2013) recommends since it remains conservative under treatment-effect
#' heterogeneity, unlike the classical or HC0 sandwich variants.
#' \code{likelihood_tier = "full"}: Wald, score, gradient, and
#' likelihood-ratio tests are all available, with the parametric-likelihood
#' bootstrap using the OLS Gaussian-errors model
#' (\eqn{Y_i \mid x_i \sim N(x_i^\top \beta, \sigma^2)}) as the generative
#' null even though the design-based HC2 standard error does not itself
#' assume homoskedastic Gaussian errors — the likelihood-ratio/score/gradient
#' machinery is a secondary, model-based inference path alongside the primary
#' HC2-Wald and randomization paths. Validity of \eqn{\hat\beta_T} as an
#' average-treatment-effect estimator relies on randomization (of \eqn{W}),
#' not on any particular outcome model; the working linear model need not be
#' correctly specified.
#'
#' \strong{Small samples.} With unequal allocation (\code{prob_T = 0.2}, about
#' 10 treated subjects at n = 50) and covariate adjustment, the HC2 Wald test
#' rejected a true null 17\% of the time at a nominal 5\% level (intervals
#' covered 83\%); treatment-only it rejected 6.4\%. The excess is expected to
#' shrink as n grows. With so few subjects in one arm, use a larger or more
#' balanced sample, or a randomization or bootstrap test. Source: the first
#' calibration campaign (2026-11-09-8c32d060; provisional, 1000 screening
#' replicates per cell, Monte Carlo standard error about 0.007; measured at n =
#' 50 only), \url{https://github.com/kapelner/EDI/tree/calibration-results}.
#'
#' @inheritSection InferenceContinOLS Blocking designs
#'
#' @references Lin, W. (2013). "Agnostic notes on regression adjustments to
#'   experimental data: Reexamining Freedman's critique." \emph{The Annals of
#'   Applied Statistics}, 7(1), 295-318, \doi{10.1214/12-AOAS583}.
#'
#' @seealso \code{\link[EDI:InferenceContinOLS]{InferenceContinOLS}} for the
#'   uncentered, non-interacted OLS estimator this class generalizes.
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'continuous')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rnorm(10))
#' inf = InferenceContinLin$new(seq_des)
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
#' Here the null fit drops the treatment column and its treatment-by-centered-covariate
#' interactions, so \eqn{r_i} are the residuals of \eqn{Y_i} on \eqn{[1, X_i^c]}
#' (the same scores as \code{InferenceContinOLS}).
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
#' @eval rd_small_sample_section("InferenceContinLin")
#' @export
InferenceContinLin = define_inference_class(
	classname = "InferenceContinLin",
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
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate",
			"get_supported_testing_types_impl",
			"supports_bartlett_likelihood_ratio_approx", "get_bartlett_factor_approx",
			"get_standard_error", "get_degrees_of_freedom",
			"compute_treatment_estimate_during_randomization_inference"
		)
	),
	public = list(
		#' @description Initialize inference for Lin's (2013) covariate-adjusted OLS
		#'   estimator (intercept, treatment, centered covariates, and
		#'   treatment-by-centered-covariate interactions); see
		#'   \code{\link[EDI:InferenceContinLin]{InferenceContinLin}} for the model
		#'   form. Does not fit the model; the fit is deferred to the first call to
		#'   \code{compute_estimate()} or a method that requires it.
		#' @param des_obj A completed \code{Design} object with a continuous response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose Whether to print progress messages.
		#' @param harden Flag for consistent API.
		#' @param smart_cold_start_default Flag for consistent API.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL,  verbose = FALSE, harden = TRUE, smart_cold_start_default = NULL){
			if (should_run_asserts()) {
				assertFormula(model_formula, null.ok = TRUE)
			}
			super$initialize(des_obj = des_obj, verbose = verbose, harden = harden, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		#' @description Fits Lin's covariate-adjusted OLS model
		#'   (EDI's native least-squares kernel on the centered-covariate design
		#'   matrix) and returns \eqn{\hat\beta_T}, the estimated average treatment
		#'   effect. A design matrix that is rank-deficient or has fewer usable rows
		#'   than columns, or a fit with non-finite coefficients, is cached as
		#'   nonestimable rather than returned.
		#' @param estimate_only If \code{TRUE}, skip HC2 variance computation and
		#'   cache only the point estimate; used by randomization and bootstrap
		#'   resampling paths.
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			est = private$cached_values$beta_hat_T
			# v1.0.7-TODO-181: say why instead of a silent NA (warns on every call, silent in resampling).
			if (!isTRUE(estimate_only) && length(est) == 1L && !is.finite(est)) return(lin_estimate_unavailable_na(self, private))
			est
		},
		#' @description Refits Lin's model with subject/block-level weights applied
		#'   to a weighted least-squares fit (EDI's native kernel) — Bayesian-bootstrap
		#'   or nonparametric-bootstrap draw weights, expanded to row level via
		#'   \code{private$expand_subject_or_block_weights_to_row_weights()} — and
		#'   returns the reweighted estimate \eqn{\hat\beta_T^{(w)}}. When
		#'   \code{estimate_only = FALSE}, also computes a weighted-residual variance
		#'   estimate (not the HC2 estimator used by
		#'   \code{compute_ci(procedure = edi_wald())}) for internal bootstrap
		#'   diagnostics. Rows with non-finite or non-positive weight, or non-finite
		#'   response, are dropped from the weighted fit; if no rows remain, or the
		#'   fit fails, the estimate is \code{NA}.
		#' @param subject_or_block_weights Bootstrap weights at the subject or block level.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			X_full = private$build_lin_design_matrix()
			reduced = private$reduce_design_matrix_preserving_treatment(X_full)
			weighted_linear_bootstrap_estimate(private, reduced$X, reduced$j_treat, row_weights,
				estimate_only, as.vector, validate_design = TRUE)
		}
	),
	private = list(
		cached_mod = NULL,
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-3): the score randomization hook read by
		# the shared compute_score_rand_pval(). The null fit drops every term containing w (rule-3 corollary): the
		# treatment column AND its w x Xc interactions, leaving y ~ 1 + Xc; at that null the score of beta_T is
		# sum_i w_i e_i / sigma^2, so r_i = the null least-squares residuals (C++ ols_null_unit_scores_cpp()). The
		# interactions' coefficients are 0 at the null too, so nothing fitted depends on the realized w.
		# Plan TODO-13: at delta != 0 the same null fit on y - delta w, linear in delta (slope M w), closed-form CI.
		rand_score_residuals = function(delta = 0) continuous_rand_score_cached(private, function(y)
			continuous_rand_score_ols(continuous_rand_score_null_design(private$build_lin_design_matrix()), y), delta),
		rand_score_delta_slope = function() continuous_rand_score_slope(private, function(y)
			continuous_rand_score_ols(continuous_rand_score_null_design(private$build_lin_design_matrix()), y)),
		get_standard_error = function() edi_cached_value_after_shared_fit(private, "s_beta_hat_T"),
		# v1.1.0-TODO-294 TODO-2 / TODO-3: the least-squares fit behind edi_wald(se = <"classical", HC, CR>):
		# Lin's design as fitted (centered covariates and their treatment interactions, after column dropping),
		# y and the treatment column, for the C++ sandwich engine (edi_unified_wald_sandwich_fit()).
		wald_linear_parts = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(ctx$X)) return(NULL)
			list(X = ctx$X, y = as.numeric(private$y), j = as.integer(ctx$j_treat))
		},
		get_degrees_of_freedom = function() edi_cached_value_after_shared_fit(private, "df"),
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		compute_fast_randomization_distr = function(y, permutations, delta, transform_responses, zero_one_logit_clamp = .Machine$double.eps){
			private$compute_fast_randomization_distr_via_reused_worker(y, permutations, delta, transform_responses, zero_one_logit_clamp = zero_one_logit_clamp)
		},
		# Affine decomposition of the BRT null draws for the closed-form CI. The Lin estimator
		# is OLS on [1, w_fresh, Xc_b, w_fresh*Xc_b]. Under the additive sharp-null shift,
		# t0_b(delta) = A_b + delta * c_b where A_b = coef_2(lm(y ~ M_b)) and
		# c_b = 1 - g_b, with g_b = coef_2(lm(w_obs ~ M_b)). The slope is 1 - g_b because
		# h_b = coef_2(lm(w_fresh ~ M_b)) = 1 for any full-rank M_b that contains w_fresh as
		# its second column (algebraic identity: (M'M)^{-1}M'M[:,2] = e_2). Both A_b and g_b
		# are recovered from one QR per draw with a two-column response.
		compute_rand_bootstrap_ci_affine_coefs = function(rand_bootstrap_draws){
			n = as.integer(private$n)
			B = length(rand_bootstrap_draws)
			if (B == 0L) return(NULL)
			y_raw = as.numeric(private$y)
			w_obs = as.numeric(private$w)
			Xc_info = private$get_centered_covariates()
			has_covariates = !is.null(Xc_info)
			A = rep(NA_real_, B)
			cc = rep(NA_real_, B)
			for (b in seq_len(B)) {
				draw = rand_bootstrap_draws[[b]]
				if (is.null(draw$w_b) || length(draw$i_b) != n || length(draw$w_b) != n) return(NULL)
				w_f = as.numeric(draw$w_b)
				n_T = sum(w_f == 1)
				if (n_T == 0L || n_T == n) next
				M_b = if (!has_covariates) {
					cbind(1, w_f)
				} else {
					Xc_b = Xc_info$Xc[draw$i_b, , drop = FALSE]
					cbind(1, w_f, Xc_b, w_f * Xc_b)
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
		build_lin_design_matrix = function(){
			Xc_info = private$get_centered_covariates()
			if (is.null(Xc_info)){
				X_lin = cbind(1, private$w)
				colnames(X_lin) = c("(Intercept)", "treatment")
				return(X_lin)
			}
			Xc = Xc_info$Xc
			X_int = Xc * private$w
			colnames(X_int) = paste0("treatment:", colnames(Xc))
			X_lin = cbind(1, private$w, Xc, X_int)
			colnames(X_lin)[1:2] = c("(Intercept)", "treatment")
			X_lin
		},
		get_centered_covariates = function(){
			des_priv = private$des_obj_priv_int
			# get_X(), not private$X (v1.0.6-TODO-62): a reusable bootstrap/jackknife worker
			# sets private$X = NULL on a rank-deficient draw (e.g. leave-one-block-out on a
			# DesignFixedBlocking whose design_formula names the strata column) so the matrix
			# is rebuilt; as.matrix(NULL) errored and every such replicate was a silent NA.
			X = as.matrix(private$get_X())
			p = ncol(X)
			# Design-level cache keyed on the covariate matrix actually used (TODO-104):
			# a second Lin object on the same design with a different model_formula must
			# not reuse the first one's centered covariates.
			cache_key = list(dim = dim(X), colnames = colnames(X), s1 = colSums(X), s2 = colSums(X * X))
			cached = des_priv$lin_centered_covariates
			if (!is.null(cached) && identical(cached$key, cache_key)) {
				return(if (p == 0L) NULL else cached$result)
			}
			if (p == 0L){
				des_priv$lin_centered_covariates = list(key = cache_key, result = NULL)
				return(NULL)
			}
			if (is.null(colnames(X))){
				colnames(X) = paste0("x", seq_len(p))
			}
			Xc = scale(X, center = TRUE, scale = FALSE)
			Xc = as.matrix(Xc)
			colnames(Xc) = colnames(X)
			result = list(Xc = Xc)
			des_priv$lin_centered_covariates = list(key = cache_key, result = result)
			result
		},
		shared = function(estimate_only = FALSE){
			if (estimate_only && isTRUE(private$cached_values$lin_estimate_only_complete)) return(invisible(NULL))
			if (!estimate_only && isTRUE(private$cached_values$lin_full_complete)) return(invisible(NULL))
			X_full = private$build_lin_design_matrix()
			reduced = private$reduce_design_matrix_preserving_treatment(X_full)
			X_fit = reduced$X
			j_treat = reduced$j_treat
			# v1.0.7-TODO-86: the native QR reduction drops column names, which left
			# get_summary()'s coefficient table without row names.
			if (!is.null(X_fit) && is.null(colnames(X_fit)) && length(reduced$keep) == ncol(X_fit) && !is.null(colnames(X_full))) {
				colnames(X_fit) = colnames(X_full)[reduced$keep]
			}
			if (is.null(X_fit) || !is.finite(j_treat) || nrow(X_fit) <= ncol(X_fit)){
				private$cache_nonestimable_estimate("linear_model_design_unusable")
				if (estimate_only) private$cached_values$lin_estimate_only_complete = TRUE
				private$cached_values$lin_full_complete = TRUE
				return(invisible(NULL))
			}
			mod = edi_lm_fit(X_fit, private$y)
			coef_hat = as.numeric(mod$coefficients)
			if (length(coef_hat) != ncol(X_fit) || any(!is.finite(coef_hat))){
				private$cache_nonestimable_estimate("linear_model_coefficients_unavailable")
				if (estimate_only){
					private$cached_values$lin_estimate_only_complete = TRUE
				} else {
					private$cached_values$lin_full_complete = TRUE
				}
				return(invisible(NULL))
			}
			beta_hat = coef_hat[j_treat]
			private$cached_values$beta_hat_T = beta_hat
			if (estimate_only){
				private$cached_values$lin_estimate_only_complete = TRUE
				return(invisible(NULL))
			}
			post_fit = tryCatch(
				ols_hc2_post_fit_cpp(X_fit, as.numeric(private$y), coef_hat, j_treat),
				error = function(e) NULL
			)
			if (is.null(post_fit)){
				private$cache_nonestimable_estimate("linear_model_post_fit_unavailable")
				private$cached_values$lin_full_complete = TRUE
				return(invisible(NULL))
			}
			coef_names = colnames(X_fit)
			vcov_hc2 = post_fit$vcov
			ssq_hat = post_fit$ssq_hat
			if (!is.finite(beta_hat) || !is.finite(ssq_hat) || ssq_hat < 0){
				beta_hat = NA_real_
				ssq_hat = NA_real_
			}
			names(coef_hat) = coef_names
			colnames(vcov_hc2) = rownames(vcov_hc2) = coef_names
			std_err = post_fit$std_err
			names(std_err) = coef_names
			z_vals = post_fit$z_vals
			names(z_vals) = coef_names
			private$cached_values$beta_hat_T = beta_hat
			private$cached_values$s_beta_hat_T = if (is.finite(ssq_hat)) sqrt(ssq_hat) else NA_real_
			private$cached_values$df = nrow(X_fit) - ncol(X_fit)
			# TODO-103: CR2 cluster-robust SE for the treatment coefficient on
			# cluster-randomized designs (replaces subject-level HC2).
			cluster_ids = design_cluster_ids_for_inference(private$des_obj, private$des_obj_priv_int, nrow(X_fit))
			if (!is.null(cluster_ids)) {
				cr = cluster_robust_cr2_variance_cpp(X_fit, private$y, coef_hat, cluster_ids, j_treat)
				if (!is.null(cr)) {
					private$cached_values$s_beta_hat_T = sqrt(cr$ssq)
					private$cached_values$df = cr$df
					private$cached_values$cluster_robust_se_applied = TRUE
					vcov_hc2 = cr$vcov
					colnames(vcov_hc2) = rownames(vcov_hc2) = coef_names
					std_err = sqrt(pmax(diag(vcov_hc2), 0))
					names(std_err) = coef_names
					z_vals = coef_hat / std_err
				}
			}
			private$cached_values$full_coefficients = coef_hat
			private$cached_values$full_vcov = vcov_hc2
			private$cached_values$lin_estimate_only_complete = TRUE
			summary_table = cbind(
				Value = coef_hat,
				`Std. Error` = std_err,
				`z value` = z_vals,
				`Pr(>|z|)` = 2 * stats::pnorm(-abs(z_vals))
			)
			private$cached_values$summary_table = summary_table
			private$cached_values$lin_full_complete = TRUE

			private$cached_values$likelihood_test_context = list(
				X = X_fit,
				j_treat = j_treat,
				full_fit = list(b = coef_hat)
			)
			private$cached_mod = list(b = coef_hat)
		},
		supports_lik_ratio_param_bootstrap = function() TRUE,
		supports_likelihood_tests = function() TRUE,
		simulate_under_lik_null = function(spec, delta, null_fit){
			# Using OLS as generative model for Lin PB
			b_null = as.numeric(null_fit$b)
			y_orig = as.numeric(private$y)
			X_orig = spec$X
			rss = sum((y_orig - as.numeric(X_orig %*% as.numeric(spec$full_fit$b)))^2)
			sig2 = rss / (nrow(X_orig) - ncol(X_orig))
			sigma = sqrt(sig2)

			mu = as.numeric(spec$X %*% b_null)
			y_sim = mu + rnorm(length(mu), mean = 0, sd = sigma)

			X_fit = spec$X
			j = spec$j

			# full fit for simulated data
			mod_boot = edi_lm_fit(X_fit, y_sim)
			full_fit_boot = list(b = as.numeric(mod_boot$coefficients))

			linear_bootstrap_likelihood_spec(X_fit, y_sim, j, full_fit_boot, sig2,
				linear_lm_coefficients)
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X_fit = ctx$X
			y = as.numeric(private$y)
			j_treat = as.integer(ctx$j_treat)
			b_full = as.numeric(private$cached_mod$b)
			rss_full = sum((y - X_fit %*% b_full)^2)
			sig2 = rss_full / (length(y) - ncol(X_fit))
			linear_likelihood_test_spec(X_fit, y, j_treat, private$cached_mod, sig2,
				linear_lm_coefficients)
		},
		# @description Wald confidence interval for \eqn{\beta_T} using the HC2
		#   heteroskedasticity-robust standard error
		#   (\code{\link{ols_hc2_post_fit_cpp}}); see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared
		#   \eqn{t}/\eqn{z} interval contract. Fits the model first if not already
		#   cached.
		# @param alpha The confidence level in the computed confidence interval is
		#   1 - \code{alpha}. The default is 0.05.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			private$shared()
			# v1.0.7-TODO-181: an unavailable estimate or HC2 standard error is NA with a warning
			# (checked first, so the warning names this fit's reason; v1.0.7-TODO-235).
			ci = if (edi_wald_inputs_usable(private$cached_values$beta_hat_T, private$cached_values$s_beta_hat_T)) {
				private$compute_z_or_t_ci_from_s_and_df(alpha)
			} else NA_real_
			if (any(!is.finite(ci))) {
				return(edi_wald_unavailable_na(self, private, alpha = alpha, reason = edi_wald_se_na_reason(private)))
			}
			ci
		},
		# @description Two-sided Wald test of \eqn{H_0: \beta_T = \code{delta}}
		#   using the HC2 heteroskedasticity-robust standard error; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared
		#   \eqn{t}/\eqn{z} test contract. Fits the model first if not already
		#   cached.
		# @param delta The null treatment effect. Defaults to 0.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			private$shared()
			pval = if (edi_wald_inputs_usable(private$cached_values$beta_hat_T, private$cached_values$s_beta_hat_T)) {
				private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
			} else NA_real_
			if (!is.finite(pval)) {
				return(edi_wald_unavailable_na(self, private, reason = edi_wald_se_na_reason(private)))
			}
			pval
		}
	)
)

# v1.0.7-TODO-181: the NA InferenceContinLin$compute_estimate() returns, with the reason the
# fit recorded (every call; silent inside resampling).
lin_estimate_unavailable_na = function(self, private) {
	reason = private$cached_values$nonestimable_reason %||% "linear_model_coefficients_unavailable"
	detail = switch(reason,
		linear_model_design_unusable = paste0(
			"After collinear columns are dropped, Lin's model (intercept, treatment, the centered covariates and ",
			"their interactions with treatment) has at least as many columns as there are subjects (n = ",
			length(private$y), "), so it has no residual degrees of freedom. Use fewer covariates (model_formula) ",
			"or a class without the interactions, e.g. InferenceContinOLS."),
		NULL)
	edi_estimate_unavailable_na(self, private, reason = reason, detail = detail)
}
