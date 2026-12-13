# Refs: DECISION-v1.1.0-TODO-300f
#' GEE Inference for KK Designs with Count Response
#'
#' Fits a Generalized Estimating Equations (GEE) model with a Poisson family and
#' log link, \eqn{\log E[Y_i \mid x_i] = x_i^\top\beta}, for count responses
#' under a KK matching-on-the-fly design, using an \strong{exchangeable} working
#' correlation structure where each cluster is either a matched pair (2 members)
#' or a reservoir singleton (1 member) — see
#' \code{$compute_estimate()}'s method-level documentation for the full fitting
#' contract (internal Rcpp solver vs. \pkg{geepack} fallback, hardening/retry
#' behavior). GEE is used here purely to fit one marginal model jointly across
#' matched-pair and reservoir subjects while accounting for the within-pair
#' correlation the matching induces, not as a longitudinal/repeated-measures
#' tool. Inference is quasi-likelihood/estimating-equation based
#' (\code{likelihood_tier = "quasi"}): standard errors are GEE sandwich (robust)
#' standard errors, not model-likelihood-based.
#'
#' @references Liang, K.-Y., and Zeger, S. L. (1986). "Longitudinal Data
#'   Analysis Using Generalized Linear Models." \emph{Biometrika}, 73(1),
#'   13-22, \doi{10.1093/biomet/73.1.13}, for the GEE estimating-equation
#'   framework and sandwich variance estimator used here.
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 10, response_type = 'count')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rpois(10, 2))
#' inf = InferenceCountPoissonKKGEE$new(seq_des)
#' inf$compute_estimate()
#' }
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed, on the design's pairs, each reservoir
#' unit its own group). The null fit does not depend on the assignment, so it
#' serves every redraw and each redraw is a dot product; the test is exact under
#' the sharp null of no effect. Opt-in (the default statistic is unchanged).
#' At \code{delta != 0} it tests the rounded log shift \eqn{Y_i(1) = \mathrm{round}(Y_i(0) e^{\delta})}
#', the one the default randomization CI inverts: the null fit is refit on the
#' imputed control counts (\eqn{\mathrm{round}(Y_i e^{-\delta})} for treated units). This null is
#' \strong{approximate}: rounding is not invertible and zero counts never move under a multiplicative shift, so
#' with many zeros it is a poor model of a rate change. Transformed responses are refused.
#' Here \eqn{r_i = \mu_i [V_g^{-1}(y_g - \mu_g)]_i}, the treatment component of
#' the Poisson GEE estimating function at the null GEE fit, with the exchangeable
#' working correlation estimated at that fit.
#' The null fit is computed in C++ (the package's own kernels, never
#' glmmTMB / geepack) and polished to a stationary point; when it is not
#' available the p-value is \code{NA} (reason \code{rand_score_null_fit_unavailable}).
#' Exact on designs whose redraws keep the observed pairs (KK14, and KK21 /
#' KK21stepwise with \code{condition_on_ws_for_rand_tests = TRUE}, which is
#' approximate for KK21stepwise exactly as the default statistic is). On a KK21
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
#' interval is for the log rate ratio \eqn{\delta} and is approximate, as the null is (through the rounding the
#' p-value is a step function of \eqn{\delta}).
#' @eval rd_small_sample_section("InferenceCountPoissonKKGEE")
#' @export
InferenceCountPoissonKKGEE = define_inference_class(
	classname = "InferenceCountPoissonKKGEE",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"Jackknife",
		"KKGEE"
	),
	public = list(
		#' @description Initialize KK count-response GEE inference, validate the
		#'   matched/reservoir design, and prepare the exchangeable-working-correlation
		#'   Poisson (log-link) GEE fitting machinery used by
		#'   \code{\link[EDI:InferenceCountPoissonKKGEE]{InferenceCountPoissonKKGEE}}.
		#' @param des_obj A completed \code{Design} object with a count response.
		#' @param model_formula   Optional formula for covariate adjustment.
		#' @param use_rcpp Whether to use the internal Rcpp GEE solver (\code{TRUE},
		#'   default) or \code{geepack::geeglm} (\code{FALSE}). When the Rcpp
		#'   solver does not converge the estimate is \code{NA} (reason
		#'   \code{"kk_gee_fit_failed"}); there is no \pkg{geepack} fallback.
		#' @param verbose Whether to print progress messages.
		#' @param smart_cold_start_default   Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, use_rcpp = TRUE, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			private$init_kk_gee_shared(des_obj, use_rcpp = use_rcpp, model_formula = model_formula)
		}
	),
	private = list(
		gee_response_type = function() "count",
		gee_family        = function() stats::poisson(link = "log"),
		shared_gee_dispatch = function(estimate_only = FALSE) private$shared_gee_default(estimate_only),
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-9): the score randomization statistic's null
		# scores, the Poisson-log GEE on the null design (kk_gee_rand_score_residuals()).
		rand_score_residuals = function(delta = 0) rand_score_at_delta(self, private, "kk_gee", function() kk_gee_rand_score_residuals(private), delta)
	),
	metadata = list(likelihood_tier = "quasi"),
	overrides = list(
		public = c(
			"compute_estimate",
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
			"compute_rand_two_sided_pval_private",
			"shared",
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"jackknife_full_fit_is_separated",
			"supports_reusable_bootstrap_worker",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
			"compute_treatment_estimate_during_randomization_inference",
			"compute_wald_confidence_interval_impl",
			"compute_wald_two_sided_pval_impl",
			"get_complexity_tier"
		)
	)
)
