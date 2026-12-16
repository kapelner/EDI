#' LWA-style Marginal Cox IVWC Compound Inference for KK Designs
#'
#' Fits a compound (IVWC) estimator for KK matching-on-the-fly designs with
#' survival responses: matched pairs are analyzed with a marginal Cox model
#' \eqn{\lambda(t \mid w) = \lambda_0(t)\exp(\beta_T w)} whose robust variance
#' uses the Lee-Wei-Amato (1992) cluster-robust sandwich (treating each matched
#' pair as an independent cluster of correlated failure times), while reservoir
#' subjects are analyzed with a standard (independent-subjects) Cox partial
#' likelihood; the two log-hazard-ratio estimates are then combined by
#' inverse-variance weighting. It has \code{likelihood_tier = "partial"} (Cox partial
#' likelihood), but likelihood-ratio/score/gradient tests are not exposed on
#' this IVWC compound (only on the
#' \code{\link[EDI:InferenceSurvivalKKLWACoxPHOneLik]{OneLik}} sibling, which
#' fits one combined partial likelihood across both sources instead of pooling
#' two separate fits).
#'
#' \strong{Legacy class.} Not fully tested in \code{comprehensive_tests.R}.
#'
#' @references Lee, E. W., Wei, L. J., Amato, D. A., and Leurgans, S. (1992). "Cox-Type
#'   Regression Analysis for Large Numbers of Small Groups of Correlated
#'   Failure Time Observations." In \emph{Survival Analysis: State of the Art},
#'   237-247. Springer. \doi{10.1007/978-94-015-7983-4_14}
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 30, response_type = 'survival')
#' for (i in 1:30) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(runif(30))
#' inf = InferenceSurvivalKKLWACoxPHIVWC$new(seq_des)
#' inf$compute_estimate()
#' }
#' @export
# Migrated 2026-08-18 (fix_inference_hierarchy.md "KK And IVWC Estimators"):
# formerly a thin R6 leaf on the abstract base `InferenceAbstractKKLWACoxIVWC`;
# abstract + leaf were merged into the (previously shim-only) registered
# component source `KKLWACoxIVWCPartialLikelihoodSource` in
# inference_survival_KK_lwa_cox_ivwc_abstract.R (that file Collates before
# this one), composed here with `dependencies = "KKCompound"`.
InferenceSurvivalKKLWACoxPHIVWC = define_inference_class(
	classname = "InferenceSurvivalKKLWACoxPHIVWC",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald",
		"KKLWACoxIVWCPartialLikelihood"
	),
	public = list(
	),
	private = list(
		# Pinned from InferenceRand -- same flattened-super$ rationale as every
		# other survival/count KK migration this stretch.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private
	),
	metadata = list(likelihood_tier = "partial"),
	overrides = list(
		public = c(
			"initialize",
			"compute_estimate",
			# KKCompound chain vs bootstrap/Wald chain: the KK-aware versions win
			# via component order (KKCompound resolves after BayesianBootstrap/
			# Wald), matching the old ladder's inherited behavior -- the merged
			# source dropped the abstract's no-op eval(body(...)) restatement of
			# approximate_bootstrap_distribution_beta_hat_T.
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_rand_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
			"approximate_bootstrap_distribution_beta_hat_T_private",
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
			"get_supported_testing_types_impl",
			"compute_treatment_estimate_during_randomization_inference",
			"compute_basic_match_data",
			"shared",
			# MLEorKM's graceful-NA version wins over the Wald component's
			# stop()-on-missing-SE fallback (Lesson 5, see the Source comment).
			"get_standard_error"
		)
	)
)

#' @R6method InferenceSurvivalKKLWACoxPHIVWC$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

#' LWA-style Marginal Cox Combined-Likelihood Inference for KK Designs
#'
#' Fits a single combined Cox partial likelihood
#' \eqn{\lambda(t \mid w, x) = \lambda_0(t)\exp(\beta_T w + \beta_X^\top x)}
#' jointly over matched-pair and reservoir subjects for KK matching-on-the-fly
#' designs with survival responses (a marginal, not stratified, Cox model:
#' matched pairs do not get pair-specific baseline hazards). This is the
#' one-likelihood combined-fit analog of
#' \code{\link[EDI:InferenceSurvivalKKLWACoxPHIVWC]{InferenceSurvivalKKLWACoxPHIVWC}},
#' which instead fits and pools two separate estimators. \code{likelihood_tier
#' = "partial"}: exposes likelihood-ratio and parametric-likelihood-bootstrap
#' inference in addition to Wald/asymptotic and Bayesian-bootstrap paths.
#'
#' @references Cox, D. R. (1972). "Regression Models and Life-Tables."
#'   \emph{Journal of the Royal Statistical Society, Series B}, 34(2), 187-220.
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 10, response_type = 'survival')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(runif(10))
#' inf = InferenceSurvivalKKLWACoxPHOneLik$new(seq_des)
#' inf$compute_estimate()
#' }
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' the treatment term removed, every unit, censoring indicators as data). The
#' null fit does not depend on the assignment, so it serves every redraw and
#' each redraw is a dot product; the test is exact under the sharp null of no
#' effect. Opt-in (the default statistic is unchanged); p-values at
#' \code{delta = 0} only, so \code{delta != 0} and transformed responses are
#' refused.
#' The class's estimate is the marginal Cox fit over every unit (the pairs
#' enter only its standard error), so the null fit is the Breslow partial
#' likelihood on the covariates and \eqn{r_i} its martingale residual, as for
#' \code{\link[EDI:InferenceSurvivalCoxPHRegr]{InferenceSurvivalCoxPHRegr}}.
#' On KK21stepwise with the default
#' \code{condition_on_ws_for_rand_tests = TRUE} the test is approximate, as the default
#' statistic is. On a KK21
#' replay design (\code{condition_on_ws_for_rand_tests = FALSE}) it is exact at
#' \code{delta = 0}: KK21's pairs depend on the responses, the covariates and the
#' matching cutoff's own random draws, never on the assignment, so scores built on
#' the observed pairs serve every replayed assignment (the replays' own pairings are
#' ignored); there \code{delta != 0} and the score CI are refused. KK21stepwise
#' replay designs are refused (their weights regress on \code{w}, so their pairs
#' depend on the assignment).
#' @eval rd_small_sample_section("InferenceSurvivalKKLWACoxPHOneLik")
#' @export
# Migrated 2026-08-18 (fix_inference_hierarchy.md "Partial-Likelihood
# Estimators" / "KK And IVWC Estimators"): formerly a thin R6 leaf on the
# abstract base `InferenceAbstractKKLWACoxOneLik`; abstract + leaf were merged
# into the (previously shim-only) registered component source
# `KKLWACoxOneLikPartialLikelihoodSource` in
# inference_survival_KK_lwa_cox_one_lik_abstract.R (that file Collates before
# this one), composed here with `dependencies = c("KKPassThrough",
# "ParametricLikelihoodBootstrap")`.
InferenceSurvivalKKLWACoxPHOneLik = define_inference_class(
	classname = "InferenceSurvivalKKLWACoxPHOneLik",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"KKLWACoxOneLikPartialLikelihood"
	),
	public = list(
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-8): the score randomization hook read by the
		# shared compute_score_rand_pval(). The class's point estimate is the marginal Cox fit over every unit (the
		# pairs enter only its cluster-robust SE), so the null model is the Breslow partial likelihood without the
		# treatment column on the w-free covariates, as InferenceSurvivalCoxPHRegr; r_i = martingale residuals.
		rand_score_residuals = function() count_rand_score_cached(private, "kk_lwa_cox", function() cox_rand_score_residuals(private)),
		# v1.1.0-TODO-294 plan TODO-6: edi_wald(se = "CR0" / "CR1"): the Breslow score residuals (Lin-Wei) of the
		# marginal Cox fit (C++ get_coxph_score_residuals_cpp()) and its model-based inverse information
		# (fast_coxph_regression_cpp()'s vcov_model, plan TODO-20), clustered by the class's own clusters (KK pairs,
		# reservoir subjects as singletons). CR0 is the class's own SE (= survival::coxph(cluster = )); no hat
		# matrix, so CR0 / CR1 only.
		wald_cluster_parts = function(){
			private$shared_combined_likelihood(estimate_only = FALSE)
			mod = private$cached_mod
			ctx = private$cached_values$likelihood_test_context
			if (is.null(mod) || is.null(ctx) || is.null(mod$vcov_model)) return(edi_wald_cluster_parts(private, NULL))
			X = as.matrix(ctx$X)
			storage.mode(X) = "double"
			beta = as.numeric(mod$coefficients)
			U = tryCatch(get_coxph_score_residuals_cpp(X, as.numeric(ctx$y), as.numeric(ctx$dead), beta), error = function(e) NULL)
			if (is.null(U)) return(edi_wald_cluster_parts(private, NULL))
			j = as.integer(ctx$j_treat %||% 1L)
			edi_wald_cluster_parts(private, list(scores = as.matrix(U), bread = as.matrix(mod$vcov_model), param_idx = seq_len(ncol(X))),
				cluster_ids = ctx$group_id, j = j, estimate = beta[j])
		},
		# Pinned from InferenceRand -- same flattened-super$ rationale as every
		# other survival/count KK migration this stretch.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private
	),
	metadata = list(likelihood_tier = "partial"),
	overrides = list(
		public = c(
			"initialize",
			"compute_estimate",
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_rand_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
			"approximate_bootstrap_distribution_beta_hat_T_private",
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
			"compute_treatment_estimate_during_randomization_inference",
			"compute_basic_match_data",
			"get_standard_error",
			"get_degrees_of_freedom",
			"supports_likelihood_tests",
			"supports_lik_ratio_param_bootstrap",
			"simulate_under_lik_null",
			"get_likelihood_test_spec",
			"design_matrix_candidates",
			"shared_combined_likelihood",
			"max_abs_reasonable_coef",
			"optimization_alg",
			"supports_information_preference",
			"supports_observed_information",
			"get_supported_information_preferences_impl",
			"supports_bartlett_likelihood_ratio_approx",
			"get_bartlett_factor_approx"
		)
	)
)

#' @R6method InferenceSurvivalKKLWACoxPHOneLik$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

