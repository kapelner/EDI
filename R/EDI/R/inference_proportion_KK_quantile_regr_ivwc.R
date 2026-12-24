#' Quantile Regression Compound Estimator for KK Matching-on-the-Fly Designs (Proportion
#' Outcomes)
#'
#' A variance-weighted compound quantile regression estimator for KK matching-on-the-fly
#' designs with proportion responses. Inference is performed on the \strong{logit (log-odds)
#' scale}: responses \eqn{y \in (0,1)} are transformed via \eqn{\text{logit}(y) = \log(y/(1-y))}
#' before quantile regression.
#'
#' The estimator combines:
#' \enumerate{
#'   \item Quantile regression on logit-scale within-pair differences
#'     \eqn{\text{logit}(y_T) - \text{logit}(y_C)} (matched pairs)
#'   \item Quantile regression of \eqn{\text{logit}(y)} on treatment and covariates (reservoir)
#' }
#' using the same variance-weighted combination logic as the OLS compound estimator.
#'
#' At the default \code{tau = 0.5} (median regression) the estimated treatment effect is a
#' \strong{median shift on the logit scale}.
#'
#' \strong{Matched pairs need \code{tau = 0.5}.} With matched pairs, a \code{tau} other than 0.5
#' is refused when the object is built (an error of class \code{edi_unsupported_procedure_error},
#' reason \code{"kk_quantile_pairs_require_median"}). The matched-pair half fits the pairs'
#' treated-minus-control differences on the logit scale. Without a treatment effect those are symmetric about 0,
#' so their median is 0 but their other quantiles are not, and at another \code{tau} the coefficient
#' reflects their spread rather than an effect. For another quantile on a matched design use
#' \code{\link[EDI:InferencePropQuantileRegr]{InferencePropQuantileRegr}}, which fits the subjects rather than
#' the differences and whose default \code{\link{edi_wald}()} standard error is clustered by pair. A
#' design whose subjects are all in the reservoir (no pair was formed) accepts any \code{tau} strictly
#' between 0 and 1.
#'
#' Standard errors use Powell's "nid" sandwich estimator (non-iid), falling back to "iid"
#' on failure. Asymptotic z-based inference is used throughout.
#'
#' This class requires the \pkg{quantreg} package, which is listed in Suggests
#' and is not installed automatically with \pkg{EDI}.
#' Install \pkg{quantreg} before using this class.
#'
#' \strong{Legacy class.} Not fully tested in \code{comprehensive_tests.R}.
#'
#' \strong{Bayesian bootstrap.} Each Bayesian-bootstrap replicate is a weighted refit of
#' this estimator: under the draw's Dirichlet weights (a matched pair's weight is the mean
#' of its two subjects' row weights) both halves are refit by weighted
#' quantile regression (\code{quantreg::rq(weights = )}) (on the logit scale). Each half's standard error comes
#' from its weighted fit (the \code{"nid"} sandwich, then \code{"iid"}, then a weighted-IQR
#' fallback) and the two halves are pooled by inverse variance exactly as in
#' \code{compute_estimate()}. Units with a zero weight, or one below \eqn{10^{-10}} times the
#' mean weight, are dropped from the refit; the
#' remaining weights are rescaled to mean 1 (the coefficients do not depend on the scale, and
#' uniform weights then reproduce the unweighted fit and its standard errors).
#'
#' @examples
#' if (requireNamespace("quantreg", quietly = TRUE)) {
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 10, response_type = 'proportion')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(runif(10))
#' inf = InferencePropKKQuantileRegrIVWC$new(seq_des)
#' inf$compute_estimate()
#' }
#' }
#' @export
# Migrated 2026-08-18 (fix_inference_hierarchy.md "KK And IVWC Estimators"):
# same shape and rationale as InferenceContinKKQuantileRegrIVWC (see that
# file's header comment).
InferencePropKKQuantileRegrIVWC = define_inference_class(
	classname = "InferencePropKKQuantileRegrIVWC",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		# No "Jackknife" (v1.0.7-TODO-156): the delete-1 jackknife is inconsistent for
		# sample quantiles (Efron 1982, ch. 3; Shao & Tu 1995), so it is not offered.
		# BCa still gets its acceleration from the NonparametricBootstrap jackknife.
		"Wald",
		"KKQuantileRegrIVWC"
	),
	# v1.0.6-TODO-169 (2): the Bayesian bootstrap is back (v1.0.6-TODO-158 had opted
	# out); the KKQuantileRegrIVWC component's compute_weighted_estimate_ivwc() refits
	# both halves by weighted quantreg::rq().
	metadata = list(likelihood_tier = "none"),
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
			"compute_rand_confidence_interval_private",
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
			"shared"
		)
	),
	public = list(
		#' @description Initialize proportion-response KK IVWC quantile-regression
		#'   inference on the logit response scale; see
		#'   \code{\link[EDI:InferencePropKKQuantileRegrIVWC]{InferencePropKKQuantileRegrIVWC}}.
		#' @param des_obj A DesignSeqOneByOne object whose entire n subjects
		#'   are assigned and response y is recorded within.
		#' @param tau                             The quantile level for regression on the logit
		#'   scale, strictly between 0 and 1.
		#' 							The default \code{tau = 0.5} estimates the median log-odds-ratio treatment effect.
		#' 							With matched pairs only 0.5 is accepted.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose A flag indicating whether messages should be
		#'   displayed to the user. Default is \code{FALSE}.
		#' @param smart_cold_start_default Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, tau = 0.5,  verbose = FALSE, smart_cold_start_default = NULL){
			# See InferenceContinKKQuantileRegrIVWC's initialize for why this
			# calls the free-function helper rather than super$initialize().
			.init_kk_quantile_regr_ivwc(self, private, super, des_obj, model_formula, tau, qlogis, verbose, smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
			.warn_quantile_logit_exact_zero_one(private$y, tau, "InferencePropKKGEE or InferencePropKKGLMM")
			private$y = .sanitize_proportion_response(private$y, interior = TRUE)
			if (should_run_asserts()) {
				assertNumeric(private$y, any.missing = FALSE, lower = .Machine$double.eps, upper = 1 - .Machine$double.eps)
			}
			# Rebuild KK summary data after sanitizing the response, otherwise the
			# superclass cache can retain raw 0/1 values and qlogis() will produce
			# non-finite values during the quantile fit and its randomization refits.
			private$cached_values$KKstats = NULL
			private$compute_basic_match_data()
		}
	),
	private = list(
		# Pinned from InferenceRand -- same flattened-super$ rationale as every
		# other continuous/survival KK migration this stretch.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private
	)
)
