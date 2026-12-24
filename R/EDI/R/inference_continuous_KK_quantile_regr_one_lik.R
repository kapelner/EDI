#' Quantile Regression Combined-Likelihood Compound Estimator for KK Designs (Continuous)
#'
#' Fits the combined stacked quantile regression (matched-pair differences + reservoir)
#' using the treatment indicator and all recorded covariates for continuous responses.
#' Minimises the joint check-function loss over both data sources simultaneously.
#' Inference is based on the stacked combined-likelihood quantile-regression fit.
#'
#' @details
#' \strong{Model.} Analogous to
#' \code{\link[EDI:InferenceContinKKOLSOneLik]{InferenceContinKKOLSOneLik}}'s single
#' stacked design (matched-pair difference rows plus reservoir rows fit
#' jointly), but the objective is the \code{quantreg} check-function loss
#' \eqn{\rho_\tau(u) = u(\tau - \mathbf{1}_{u<0})} rather than squared error,
#' so the estimand is a median, not a mean. At \code{tau = 0.5} (the default)
#' \eqn{\beta_T} is one shift fitted to both sources: the median of the pairs'
#' treated-minus-control differences (at equal covariates) and the
#' treated-minus-control difference in conditional medians among the reservoir subjects. The
#' two are the same number when treatment shifts the response by a constant. It is
#' more robust to outliers and heavy-tailed responses than the OLS mean-based
#' estimator. Another \code{tau} is accepted only when the design has no matched
#' pairs (see the section on matched pairs); \eqn{\beta_T} is then the treatment effect on the
#' \eqn{\tau}-th conditional quantile of the response. \code{likelihood_tier = "none"}: no
#' likelihood-based (score/gradient/lik_ratio) testing types, only Wald.
#'
#' \strong{Assumptions.} Continuous response; independent matched pairs and/or
#' independent reservoir subjects; no censoring; a KK matching-on-the-fly
#' design. Requires the \pkg{quantreg} package (listed in Suggests, not
#' installed automatically).
#'
#' @references
#' Kapelner, A. and Krieger, A. M. (2014). Matching on-the-fly: Sequential
#' allocation with higher power and efficiency. \emph{Biometrics}, 70(2),
#' 378-388. \doi{10.1111/biom.12148}. (KK14 in \code{REFERENCES.md}.)
#'
#' Koenker, R. (2005). \emph{Quantile Regression}. Cambridge University Press.
#'
#' @seealso \code{\link[EDI:InferenceContinKKQuantileRegrIVWC]{InferenceContinKKQuantileRegrIVWC}}
#'   for the inverse-variance-weighted-combination alternative to this
#'   one-likelihood combined-fit approach.
#'   \href{https://en.wikipedia.org/wiki/Quantile_regression}{Quantile
#'   regression} (orientation).
#'
#' @examples
#' if (requireNamespace("quantreg", quietly = TRUE)) {
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 10, response_type = 'continuous')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rnorm(10))
#' inf = InferenceContinKKQuantileRegrOneLik$new(seq_des)
#' inf$compute_estimate()
#' }
#' }
#' @section Matched pairs need tau = 0.5:
#' With matched pairs, a \code{tau} other than 0.5 is refused when the object is built (an error of
#' class \code{edi_unsupported_procedure_error}, reason \code{"kk_quantile_pairs_require_median"}),
#' so every estimate, p-value and interval is refused with it. Each pair enters the fit as its
#' treated-minus-control difference. Without a treatment effect those differences are
#' symmetric about 0, so their median is 0 but their other quantiles are not: at \code{tau = 0.1}
#' the coefficient would be negative, and at \code{tau = 0.9} positive, with no effect at all. For
#' another quantile on a matched design use
#' \code{\link[EDI:InferenceContinQuantileRegr]{InferenceContinQuantileRegr}}, which fits the subjects rather than
#' the differences and whose default \code{\link{edi_wald}()} standard error is clustered by pair. A
#' design whose subjects are all in the reservoir (no pair was formed) accepts any \code{tau}: the
#' fit is then the ordinary quantile regression of the reservoir.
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
#' Here the null fit is the stacked quantile regression without the treatment column,
#' on the observed pairs, and the scores are its regression rank scores (a pair's two
#' units get \eqn{\pm} its row's score). On a KK21
#' replay design (\code{condition_on_ws_for_rand_tests = FALSE}) it is exact at
#' \code{delta = 0}: KK21's pairs depend on the responses, the covariates and the
#' matching cutoff's own random draws, never on the assignment, so scores built on
#' the observed pairs serve every replayed assignment (the replays' own pairings are
#' ignored); there \code{delta != 0} and the score CI are refused. KK21stepwise
#' replay designs are refused (their weights regress on \code{w}, so their pairs
#' depend on the assignment).
#'
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))}
#' inverts this test: the
#' \eqn{\delta} whose score p-value is at least \code{alpha}, all computed on one set of
#' \code{r} reference allocations shared by every \eqn{\delta} (all \code{r} draws at
#' every \eqn{\delta}; a \eqn{\delta} costs one null fit and a dot product per draw).
#' The rank scores are piecewise constant in \eqn{\delta} (one quantile fit per \eqn{\delta}),
#' so the p-value is a step function: each bound is searched outward from the estimate by
#' doubling steps and its step point bisected to \code{pval_epsilon} times a standard-error
#' guess, reporting the rejected end of the final bracket.
#' @inheritSection InferenceContinQuantileRegr Cluster-robust standard errors
#' @eval rd_small_sample_section("InferenceContinKKQuantileRegrOneLik")
#' @export
# Migrated 2026-08-18 (fix_inference_hierarchy.md "Full-Likelihood
# Estimators" / "KK And IVWC Estimators"): formerly a thin R6 leaf on the
# abstract base `InferenceAbstractKKQuantileRegrOneLik`; the machinery now
# arrives via the registered `KKQuantileRegrOneLik` component (which itself
# depends on `KKCompound` and the estimand-correct generic `RandomizationCI` -- see
# inference_all_KK_quantile_regr_one_lik_abstract.R). `compute_rand_two_sided_
# pval` is pinned from `InferenceRand`, same rationale as every other
# continuous/survival KK migration this stretch.
InferenceContinKKQuantileRegrOneLik = define_inference_class(
	classname = "InferenceContinKKQuantileRegrOneLik",
	inherit = Inference,
	components = c(
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		# No "Jackknife" (v1.0.7-TODO-156): the delete-1 jackknife is inconsistent for
		# sample quantiles (Efron 1982, ch. 3; Shao & Tu 1995), so it is not offered.
		# BCa still gets its acceleration from the NonparametricBootstrap jackknife.
		"Wald",
		"KKQuantileRegrOneLik"
	),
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
			"compute_fast_randomization_distr",
			"get_standard_error"
		)
	),
	public = list(
		#' @description Initialize continuous-response KK combined-likelihood quantile-regression
		#'   inference. The shared stacked matched-pair/reservoir quantile-regression fit and its
		#'   \code{tau} semantics are documented on
		#'   \code{\link[EDI:InferenceContinKKQuantileRegrOneLik]{InferenceContinKKQuantileRegrOneLik}}
		#'   and on the shared \code{compute_estimate()} method it inherits from the
		#'   \code{KKQuantileRegrOneLik} component.
		#' @param des_obj A DesignSeqOneByOne object whose entire n subjects
		#'   are assigned and response y is recorded within.
		#' @param  tau  			The quantile level for regression, strictly between 0 and 1. Default is 0.5. With matched
		#'   pairs only 0.5 is accepted; see the section on matched pairs.
		#' @param  verbose  		Whether to print progress messages.
		#' @examples
		#' set.seed(1)
		#' x_dat <- data.frame(
		#'   x1 = c(-1.2, -0.7, -0.2, 0.3, 0.8, 1.3, 1.8, 2.3),
		#'   x2 = c(0, 1, 0, 1, 0, 1, 0, 1)
		#' )
		#' seq_des <- DesignSeqOneByOneKK14$new(n = nrow(x_dat), response_type = "continuous", verbose =
		#' FALSE)
		#' for (i in seq_len(nrow(x_dat))) {
		#'   seq_des$add_one_subject_to_experiment_and_assign(x_dat[i, , drop = FALSE])
		#' }
		#' seq_des$add_all_subject_responses(c(1.2, 0.9, 1.5, 1.8, 2.1, 1.7, 2.6, 2.2))
		#' infer <- InferenceContinKKQuantileRegrOneLik$new(seq_des, verbose
		#' = FALSE)
		#' infer
		#'
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, tau = 0.5, verbose = FALSE){
			# Calls the KKQuantileRegrOneLik component's shared init logic via
			# the free-function helper, not super$initialize() -- see
			# .init_kk_quantile_regr_one_lik()'s comment in
			# inference_all_KK_quantile_regr_one_lik_abstract.R (Lesson 1
			# corollary for two leaves sharing one component).
			.init_kk_quantile_regr_one_lik(self, private, super, des_obj, model_formula, tau, identity, verbose)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		}
		# The pre-migration leaf's compute_estimate = function(estimate_only =
		# FALSE) super$compute_estimate() was a pure delegating passthrough with
		# no added logic (it did not even forward estimate_only) -- dropped
		# rather than declared as an override collision, letting the composed
		# KKQuantileRegrOneLik component's real compute_estimate win directly
		# (same reasoning as the Lesson 1 corollary: a component-level method
		# is not reachable via super$ in a flat composition, so a leaf override
		# that only ever forwarded to super was already dead weight even
		# pre-migration).
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-3): the score randomization hook read by
		# the shared compute_score_rand_pval(), on this continuous leaf only (InferencePropKKQuantileRegrOneLik shares
		# the component and joins in the proportion step, plan TODO-7). The class's stacked quantile regression with
		# the treatment column removed, on the observed pairs (C++ kk_stacked_null_design_cpp(), fixed pair
		# orientation), fit by quantreg at tau; its regression rank scores (C++ quantile_null_rank_scores_cpp()) go to
		# the pair's units with +- and to reservoir units as they are. Only at tau = 0.5 is the pair rows' check loss
		# symmetric, so that the null fit does not depend on the pairs' orientation (that is, on w); with pairs and
		# tau != 0.5 the constructor refuses (.stop_kk_quantile_pairs_need_median(), DECISION-v1.0.7-TODO-286, which
		# covers DECISION-v1.1.0-TODO-300i).
		# Plan TODO-13: at delta != 0 one stacked rq fit on y - delta w (tau = 0.5 with pairs, as at delta = 0); the
		# score CI bisects the p-value's step points.
		rand_score_residuals = function(delta = 0) continuous_rand_score_cached(private, function(y0)
			kk_continuous_rand_score_residuals(private, function(X, y, d) {
				continuous_rand_score_quantile(X, y, private$tau)
			}, y0), delta),
		# Pinned from InferenceRand -- same flattened-super$ rationale as every
		# other continuous/survival KK migration this stretch.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private
	)
)
