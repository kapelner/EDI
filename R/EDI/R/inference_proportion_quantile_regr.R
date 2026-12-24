# Refs: DECISION-v1.1.0-TODO-300f
#' Quantile Regression Inference for Proportion Responses
#'
#' Fits a quantile regression for proportion responses (constrained to (0, 1)) using
#' the treatment indicator and, optionally, all recorded covariates as predictors.
#' Inference is performed on the \strong{logit (log-odds) scale}: responses
#' \eqn{y \in (0,1)} are transformed via \eqn{\text{logit}(y) = \log(y/(1-y))} before
#' quantile regression, so the estimated treatment effect is a \strong{log-odds-ratio
#' shift} at quantile \code{tau}; by default \code{tau = 0.5}, so this is a median
#' log-odds-ratio shift.
#'
#' Fitting is via \pkg{quantreg} (method \code{"fn"}, the Frisch-Newton interior-point
#' algorithm, for both the estimate-only \code{rq.fit} call and the variance-computing
#' \code{\link[quantreg]{rq}} fit; the Bayesian-bootstrap reweighted fit uses
#' \code{rq}'s default \code{"br"} method) on \code{logit(y) ~ w + covariates}
#' with no intercept column (the design matrix already carries one). Standard errors use
#' \pkg{quantreg}'s Powell (1991) kernel sandwich \code{"nid"} estimator (heteroskedasticity-
#' and design-robust, valid under non-i.i.d. errors) when available, falling back to the
#' i.i.d.-errors \code{"iid"} estimator if \code{"nid"} extraction fails. The asymptotic
#' CI/p-value paths are Wald-type (estimate divided by this standard error, not a
#' resampling-based reference distribution):
#' \code{compute_ci(procedure = edi_wald())}/\code{compute_pval(procedure = edi_wald())} use the
#' fit's residual degrees of freedom \eqn{n - p} in a \eqn{t}-reference (via
#' \code{compute_z_or_t_ci_from_s_and_df}) rather than a plain normal reference, so the
#' interval/test remain slightly conservative in small samples relative to a bare Wald z.
#'
#' \strong{Responses of exactly 0 or 1.} Their log-odds are infinite, so the fit uses
#' \eqn{\pm 36} instead (the logit at machine epsilon from the boundary), and the constructor
#' warns with their counts. A quantile depends on such a response only through its side of
#' the fitted quantile, so the estimate is essentially unaffected while the \code{tau}-quantile is
#' well inside the interior responses in both arms. The standard error is reached sooner: it uses fits
#' at quantiles around \code{tau}, so it can become very large while the estimate is still sound. When the
#' \code{tau}-quantile of one arm is itself 0 or 1, the log-odds shift is infinite, and the reported
#' value of about \eqn{\pm 35}, with its tiny p-value, comes from the stand-in value; when both arms'
#' quantiles are at the same boundary the shift is not defined and the reported value is about 0.
#' \code{\link[EDI:InferencePropFractionalLogit]{InferencePropFractionalLogit}} and
#' \code{\link[EDI:InferencePropGCompMeanDiff]{InferencePropGCompMeanDiff}} fit exact 0s and
#' 1s as they are, for a different treatment effect.
#'
#' This class requires the \pkg{quantreg} package, which is listed under
#' \code{Suggests} and is not installed automatically with \pkg{EDI}.
#' Install \pkg{quantreg} manually before use. Only uncensored proportion responses are
#' supported (checked via \code{assertNoCensoring} at construction).
#'
#' @references Koenker, R. and Bassett, G. (1978). "Regression Quantiles."
#'   \emph{Econometrica}, 46(1), 33-50, \doi{10.2307/1913643}, for quantile regression itself.
#'   Powell, J. L. (1991). "Estimation of Monotonic Regression Models under Quantile
#'   Restrictions," in \emph{Nonparametric and Semiparametric Methods in Econometrics and
#'   Statistics}, Cambridge University Press, for the \code{"nid"} sandwich standard error.
#' @seealso \code{\link[EDI:InferenceContinQuantileRegr]{InferenceContinQuantileRegr}} for the
#'   untransformed (continuous-scale) analogue of this class.
#' @examples
#' if (requireNamespace("quantreg", quietly = TRUE)) {
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'proportion')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(runif(10))
#' inf = InferencePropQuantileRegr$new(seq_des)
#' inf$compute_estimate()
#' }
#' }
#' @concept quantile regression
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
#' Here \eqn{r_i} are the regression rank scores of the null quantile fit of
#' \eqn{\mathrm{logit}(Y_i)} at \code{tau} (Koenker's rank-score test), as in
#' \code{\link[EDI:InferenceContinQuantileRegr]{InferenceContinQuantileRegr}};
#' responses of exactly 0 or 1 enter through the class's clamped logit.
#'
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))} inverts this test on
#' one set of \code{r} reference allocations shared by every \eqn{\delta} (all \code{r} draws at every
#' \eqn{\delta}; a \eqn{\delta} costs one null fit and a dot product per draw). The scores are not linear in
#' \eqn{\delta}, so each bound is searched: outward from the estimate by doubling steps, then bisection to
#' \code{pval_epsilon} times a standard-error guess, reporting the rejected end of the final bracket. The
#' interval is for the logit-scale shift \eqn{\delta} (the class's logit-scale estimand; one rank-score fit per
#' \eqn{\delta}, a step-function p-value); exact 0 or 1 responses refuse it.
#' @inheritSection InferenceContinOLS Blocking designs
#' @inheritSection InferenceContinQuantileRegr Cluster-robust standard errors
#' @eval rd_small_sample_section("InferencePropQuantileRegr")
#' @export
InferencePropQuantileRegr = define_inference_class(
	classname = "InferencePropQuantileRegr",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		# No "Jackknife" (v1.0.7-TODO-156): the delete-1 jackknife is inconsistent for
		# sample quantiles (Efron 1982, ch. 3; Shao & Tu 1995), so it is not offered.
		# BCa still gets its acceleration from the NonparametricBootstrap jackknife.
		"Wald"
	),
	public = list(

		#' @description Initialize a quantile-regression inference object for a completed design
		#' with a proportion response.
		#' @param des_obj A completed \code{Design} object with a proportion response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param tau The quantile to estimate. Default 0.5.
		#' @param verbose Whether to print progress messages. Default FALSE.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, tau = 0.5,  verbose = FALSE){
			if (should_run_asserts()) {
				assert_open_unit_interval(tau, lower = .Machine$double.eps)
				assertFormula(model_formula, null.ok = TRUE)
			}
			if (should_run_asserts()) {
				if (!check_package_installed("quantreg")) {
					stop("Package 'quantreg' is required. Please install it with install.packages(\"quantreg\").")
				}
			}
			super$initialize(des_obj, model_formula = model_formula, verbose = verbose)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
			private$tau = tau
			.warn_quantile_logit_exact_zero_one(private$y, tau, "InferencePropFractionalLogit or InferencePropGCompMeanDiff")
		},
		#' @description Computes the fitted treatment coefficient of the \code{tau}-quantile
		#'   regression of \code{logit(y)} on the treatment indicator (plus any adjustment
		#'   covariates) — a \strong{log-odds-ratio shift at quantile \code{tau}} of the
		#'   proportion response, not a difference in means or in the raw-scale quantile.
		#'   Caches \code{beta_hat_T} (and, unless \code{estimate_only}, the standard error
		#'   and residual degrees of freedom) so repeated calls are cheap; returns
		#'   \code{NA_real_} if the reduced design matrix is degenerate (fewer usable rows
		#'   than columns) or the \pkg{quantreg} fit fails/errors.
		#' @param estimate_only If TRUE, skip variance component calculations.
		#' @return The treatment log-odds-ratio shift \eqn{\hat\beta_T} at quantile \code{tau}, a numeric scalar, or \code{NA_real_} when the design matrix is degenerate or the
		#'   \pkg{quantreg} fit fails. The value is cached on the object.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			quantile_regr_estimate(private, estimate_only, self)
		},
		#' @description Recomputes \code{compute_estimate}'s treatment log-odds-ratio-shift
		#'   coefficient with each subject's (or block's) contribution to the \code{tau}-quantile
		#'   fit reweighted by \code{subject_or_block_weights} (expanded to per-row weights and
		#'   passed as \code{quantreg::rq(..., weights = ...)}), for the Bayesian bootstrap
		#'   contract; see \code{\link[EDI:InferenceBayesianBootstrap]{InferenceBayesianBootstrap}}.
		#'   The call runs inside the package's weighted-refit isolation wrapper, which
		#'   restores the cached values afterwards, so a later \code{compute_estimate()}
		#'   still returns the original-data estimate. Returns
		#'   \code{NA_real_} under the same degenerate-design/fit-failure conditions as
		#'   \code{compute_estimate}.
		#' @param subject_or_block_weights Bootstrap weights at the subject or block level.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @return The reweighted treatment log-odds-ratio shift, a numeric scalar, or \code{NA_real_} under the same conditions as \code{compute_estimate()}.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			private$compute_quantile_estimate_with_bootstrap_weights(subject_or_block_weights, estimate_only = estimate_only)
		}
	),
	# Shared with the other quantile class (QuantileRegrSharedPrivate,
	# v1.0.7-TODO-54); only the response scale and the quantreg solvers differ.
	private = c(QuantileRegrSharedPrivate, list(
		# Pinned, not a function literal: a `#'` block here would land on the next method's section.
		# @description Uses the shared randomization two-sided p-value contract; see
		#   \code{\link[EDI:InferenceRand]{InferenceRand}}.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# @description Uses the shared asymptotic confidence-interval contract; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param alpha The confidence level in the computed confidence
		#   interval is 1 - \code{alpha}. The default is 0.05.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			quantile_regr_wald_ci(private, alpha, self)
		},
		# @description Uses the shared asymptotic two-sided p-value contract; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param delta The null difference to test against. Default is zero.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			quantile_regr_wald_pval(private, delta, self)
		},
		quantile_logit_response = TRUE,
		quantile_estimate_method = "fn",
		quantile_full_method = "fn",
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-7): the score randomization hook read by
		# the shared compute_score_rand_pval(), as InferenceContinQuantileRegr's (Koenker's rank-score statistic; the
		# null fit is quantreg::rq.fit(method = "br") of the class's response logit(y) on 1 + X at tau, treatment column
		# dropped; scores by quantile_null_rank_scores_cpp(); DECISION-v1.1.0-TODO-300h), on logit(y) with the class's
		# own clamp of exact 0 / 1. delta = 0 only for now (no `delta` formal): the logit-shift score CI is plan TODO-13.
		rand_score_residuals = function(delta = 0) continuous_rand_score_cached(private, function(y)
			continuous_rand_score_quantile(continuous_rand_score_null_design(private$build_design_matrix()),
				y, private$tau), delta, response = private$quantile_fit_response())
	)),
	overrides = list(
		public = c(
			"compute_estimate", "compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"compute_rand_two_sided_pval_private",
			"get_standard_error", "get_degrees_of_freedom",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate",
			"compute_fast_randomization_distr",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported"
		)
	),
	metadata = list(likelihood_tier = "none")
)
