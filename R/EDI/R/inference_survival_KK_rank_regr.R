#' Rank Regression Inference for Survival Responses under KK Designs
#'
#' Fits a multivariate Gehan-Wilcoxon rank regression for survival outcomes under
#' a KK matching-on-the-fly design. The model adjusts for the treatment indicator
#' and, optionally, all recorded covariates.
#'
#' Each part (the matched pairs, clustered by pair, and the reservoir) is fitted by
#' the induced-smoothed Gehan estimating equations of the accelerated failure time
#' model in native code (the estimator of \code{aftgee::aftsrr()}), with a
#' closed-form sandwich variance, and the two log time ratios are pooled by
#' inverse-variance weighting. See
#' \code{\link[EDI:InferenceSurvivalKKRankRegrOneLik]{InferenceSurvivalKKRankRegrOneLik}}
#' for one estimating equation over every subject.
#'
#' \strong{Legacy class.} Not fully tested in \code{comprehensive_tests.R}.
#'
#' @examples
#' \donttest{
#' set.seed(1)
#' n = 20
#' seq_des = DesignSeqOneByOneKK14$new(n = n, response_type = 'survival')
#' for (i in 1:n) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rexp(n))
#' inf = InferenceSurvivalKKRankRegrIVWC$new(seq_des)
#' inf$compute_estimate()
#' }
#' @export
# Migrated 2026-08-18 (fix_inference_hierarchy.md "KK And IVWC Estimators"):
# formerly a thin R6 leaf on the abstract base
# `InferenceAbstractKKSurvivalRankRegrIVWC`; abstract + leaf were merged into
# the static `SurvivalKKRankRegrIVWCSource` in
# inference_survival_KK_rank_regr_ivwc_abstract.R (that file Collates before
# this one), composed here via the registered `SurvivalKKRankRegrIVWC`
# component (`dependencies = "KKCompound"`).
InferenceSurvivalKKRankRegrIVWC = define_inference_class(
	classname = "InferenceSurvivalKKRankRegrIVWC",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald",
		"SurvivalKKRankRegrIVWC"
	),
	public = list(
	),
	private = list(
		# Pinned from InferenceRand -- same flattened-super$ rationale as every
		# other survival/count KK migration this stretch.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private
	),
	metadata = list(likelihood_tier = "none"),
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
			# stop()-on-missing-SE fallback (see the Source comment).
			"get_standard_error",
			"build_design_matrix"
		)
	)
)

#' @R6method InferenceSurvivalKKRankRegrIVWC$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

