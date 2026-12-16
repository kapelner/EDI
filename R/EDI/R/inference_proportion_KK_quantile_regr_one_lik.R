# Refs: DECISION-v1.1.0-TODO-300f
#' Quantile Regression Combined-Likelihood Compound Estimator for KK Designs (Proportion)
#'
#' Fits the combined stacked quantile regression (matched-pair differences + reservoir)
#' using the treatment indicator and all recorded covariates for proportion responses.
#' Responses \eqn{y \in (0,1)} are transformed via
#' \eqn{\mathrm{logit}(y) = \log(y/(1-y))} before regression; the estimated
#' treatment effect \eqn{\hat\beta_T} is a log-odds-ratio shift at quantile
#' \code{tau} of the logit-transformed response. Minimizes the joint
#' check-function (pinball) loss \eqn{\rho_\tau(u) = u(\tau - \mathbb{1}\{u<0\})}
#' over both data sources simultaneously in one \pkg{quantreg} fit, unlike the
#' \code{\link[EDI:InferencePropKKQuantileRegrIVWC]{IVWC}} sibling, which fits
#' matched-pair and reservoir quantile regressions separately and pools them by
#' inverse-variance weighting. Standard errors use Powell's sandwich estimator.
#' \code{likelihood_tier = "none"}: quantile regression minimizes an
#' asymmetric-loss objective, not a proper likelihood, so no likelihood-ratio or
#' parametric-bootstrap methods are exposed. Requires the \pkg{quantreg}
#' package.
#'
#' @references Koenker, R. (2005). \emph{Quantile Regression}. Cambridge
#'   University Press. \doi{10.1017/CBO9780511754098}
#'
#' @examples
#' if (requireNamespace("quantreg", quietly = TRUE)) {
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 10, response_type = 'proportion')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(runif(10))
#' inf = InferencePropKKQuantileRegrOneLik$new(seq_des)
#' inf$compute_estimate()
#' }
#' }
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' the treatment term removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged). At \code{delta != 0} it tests the logit-shift sharp null \eqn{\mathrm{logit}\, Y_i(1)
#' = \mathrm{logit}\, Y_i(0) + \delta}, the one the default randomization CI inverts:
#' the null fit is refit on the imputed control outcomes \eqn{\mathrm{expit}(\mathrm{logit}\, Y_i - \delta W_i)},
#' which do not depend on the assignment either; refused when any response is exactly 0 or 1 (no logit).
#' Transformed responses are refused.
#' Here the null fit is the stacked quantile regression of
#' \eqn{\mathrm{logit}(Y)} without the treatment column, on the observed pairs,
#' and the scores are its regression rank scores (a pair's two units get
#' \eqn{\pm} its row's score), as in
#' \code{\link[EDI:InferenceContinKKQuantileRegrOneLik]{InferenceContinKKQuantileRegrOneLik}}.
#' With matched pairs it needs \code{tau = 0.5} (only then does the null fit not
#' depend on which unit of a pair was treated) and is refused otherwise. On a KK21
#' replay design (\code{condition_on_ws_for_rand_tests = FALSE}) it is exact at
#' \code{delta = 0}: KK21's pairs depend on the responses, the covariates and the
#' matching cutoff's own random draws, never on the assignment, so scores built on
#' the observed pairs serve every replayed assignment (the replays' own pairings are
#' ignored); there \code{delta != 0} and the score CI are refused. KK21stepwise
#' replay designs are refused (their weights regress on \code{w}, so their pairs
#' depend on the assignment).
#'
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))} inverts this test on
#' one set of \code{r} reference allocations shared by every \eqn{\delta} (all \code{r} draws at every
#' \eqn{\delta}; a \eqn{\delta} costs one null fit and a dot product per draw). The scores are not linear in
#' \eqn{\delta}, so each bound is searched: outward from the estimate by doubling steps, then bisection to
#' \code{pval_epsilon} times a standard-error guess, reporting the rejected end of the final bracket. The
#' interval is for the logit-scale shift \eqn{\delta} (the class's logit-scale estimand; one rank-score fit per
#' \eqn{\delta}, a step-function p-value); exact 0 or 1 responses refuse it.
#' @inheritSection InferenceContinQuantileRegr Cluster-robust standard errors
#' @eval rd_small_sample_section("InferencePropKKQuantileRegrOneLik")
#' @export
# Migrated 2026-08-18 (fix_inference_hierarchy.md "Full-Likelihood
# Estimators" / "KK And IVWC Estimators"): formerly a thin R6 leaf on the
# abstract base `InferenceAbstractKKQuantileRegrOneLik`; the machinery now
# arrives via the registered `KKQuantileRegrOneLik` component (see
# inference_all_KK_quantile_regr_one_lik_abstract.R). `compute_rand_two_sided_
# pval` is pinned from `InferenceRand`, same rationale as every other
# continuous/survival KK migration this stretch.
InferencePropKKQuantileRegrOneLik = define_inference_class(
	classname = "InferencePropKKQuantileRegrOneLik",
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
		#' @description Initialize proportion-response KK combined-likelihood quantile-regression inference.
		#'   Responses are fitted on the logit scale; the shared stacked quantile-regression
		#'   fit is documented in
		#'   \code{\link[EDI:InferenceContinKKQuantileRegrOneLik]{InferenceContinKKQuantileRegrOneLik}}
		#'   (this class's continuous-response sibling, sharing the same
		#'   \code{KKQuantileRegrOneLik} component).
		#' @param des_obj A DesignSeqOneByOne object whose entire n subjects
		#'   are assigned and response y is recorded within.
		#' @param tau                             The quantile level on the logit scale, strictly
		#'   between 0 and 1. Default is 0.5.
		#' @param  verbose  		Whether to print progress messages.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, tau = 0.5,  verbose = FALSE){
			# See InferenceContinKKQuantileRegrOneLik's initialize for why this
			# calls the free-function helper rather than super$initialize().
			.init_kk_quantile_regr_one_lik(self, private, super, des_obj, model_formula, tau, qlogis, verbose)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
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
		# The pre-migration leaf's compute_estimate = function(estimate_only =
		# FALSE) super$compute_estimate() was a pure delegating passthrough --
		# dropped rather than declared as an override collision, same reasoning
		# as InferenceContinKKQuantileRegrOneLik.
	),
	private = list(
		# Pinned from InferenceRand -- same flattened-super$ rationale as every
		# other continuous/survival KK migration this stretch.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-7): the score randomization hook read by
		# the shared compute_score_rand_pval(), as InferenceContinKKQuantileRegrOneLik's, on the class's logit(y): the
		# stacked quantile regression without the treatment column on the observed pairs (C++
		# kk_stacked_null_design_cpp(), fixed pair orientation, layout from the design structure,
		# DECISION-v1.1.0-TODO-300k), fit by quantreg at tau; regression rank scores to the pairs' units with +-. With
		# pairs and tau != 0.5 the null fit would depend on the pairs' orientation (on w), so the score statistic is
		# refused (DECISION-v1.1.0-TODO-300i). delta = 0 only for now (the logit-shift score CI is plan TODO-13).
		rand_score_residuals = function(delta = 0) continuous_rand_score_cached(private, function(y0)
			kk_continuous_rand_score_residuals(private, function(X, y, d) {
				if (d$m > 0L && !isTRUE(all.equal(private$tau, 0.5))) {
					edi_raise_unsupported_procedure(self, "randomization_test", "rand_score_kk_quantile_requires_median",
						why = paste0("with matched pairs the null fit of the stacked quantile regression depends on the pairs' ",
							"treated-minus-control orientation unless tau = 0.5 (here tau = ", format(private$tau), ")"),
						label = "the score randomization statistic (edi_randomization(statistic = \"score\"))",
						alternative = "Use tau = 0.5 or the default randomization statistic.")
				}
				continuous_rand_score_quantile(X, y, private$tau)
			}, y0), delta, response = private$transform_y_fn_list$fn(private$y))
	)
)
