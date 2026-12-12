#' GEE Inference for KK Designs with Binary Response
#'
#' Fits a Generalized Estimating Equations (GEE) model with a binomial family
#' and logit link, \eqn{\mathrm{logit}\,\Pr(Y_i = 1 \mid x_i) = x_i^\top\beta},
#' for binary (incidence) responses under a KK matching-on-the-fly design, using
#' an \strong{exchangeable} working correlation structure where each cluster is
#' either a matched pair (2 members) or a reservoir singleton (1 member) — see
#' \code{$compute_estimate()}'s method-level documentation for the full fitting
#' contract (internal Rcpp solver vs. \pkg{geepack} fallback, hardening/retry
#' behavior). GEE is used here purely to fit one marginal model jointly across
#' matched-pair and reservoir subjects while accounting for the within-pair
#' correlation the matching induces, not as a longitudinal/repeated-measures
#' tool. Inference is quasi-likelihood/estimating-equation based
#' (\code{likelihood_tier = "quasi"}): standard errors are GEE sandwich (robust)
#' standard errors, not model-likelihood-based.
#'
#' Under (quasi-)complete separation (fitted probabilities numerically 0 or
#' 1) the logit GEE has no finite solution: the fitter stops at a huge estimate and
#' the sandwich standard error collapses with it. The standard error is then treated
#' as unavailable, so the asymptotic p-value and confidence interval are \code{NA}
#' (not a spurious \eqn{p \approx 0}), with one warning of class
#' \code{edi_logistic_separation_warning} per object (silent inside resampling).
#' The point estimate is returned unchanged. Use a randomization test
#' (\code{$compute_pval(procedure = edi_randomization())}), an exact incidence method, or fewer
#' covariates instead.
#'
#' @references Liang, K.-Y., and Zeger, S. L. (1986). "Longitudinal Data
#'   Analysis Using Generalized Linear Models." \emph{Biometrika}, 73(1),
#'   13-22, \doi{10.1093/biomet/73.1.13}, for the GEE estimating-equation
#'   framework and sandwich variance estimator used here.
#'
#' @examples
#' seq_des = DesignSeqOneByOneKK14$new(n = 30, response_type = 'incidence')
#' \donttest{
#' for (i in 1:30) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rbinom(30, 1, 0.5))
#' inf = InferenceIncidKKGEE$new(seq_des)
#' inf$compute_estimate()
#' }
#' @section Subsampling and m-out-of-n:
#' At the default size \eqn{b = m = \lfloor n^{0.7} \rfloor} a draw can be
#' \emph{degenerate}: a treatment arm with no events or only events. Its log odds ratio then sits where the fitter stopped (about \eqn{\pm 20}),
#' not in the sampling law the pivot estimates, so the draw is \code{NaN} in
#' the \code{resampled_draws()} of the \code{edi_subsampling()} and
#' \code{edi_bootstrap(m = "auto")} procedures
#' and is not used. If fewer than \code{min_fraction_usable_samples} (default 0.8) of the \code{B} draws are usable (degenerate and failed draws both count against
#' it), the subsampling / m-out-of-n p-value or interval is \code{NA} with reason
#' \code{"subsampling_too_few_usable_draws_fraction"} or \code{"m_out_of_n_too_few_usable_draws_fraction"}
#' and one \code{edi_procedure_na_warning}. The p-value is symmetric: the share of usable pivot draws
#' \eqn{\sqrt{b}(\hat\theta^* - \hat\theta)} (subsampling also divides by \eqn{\sqrt{1 - b/n}}) at
#' least as large in absolute value as \eqn{\sqrt{n}(\hat\theta - \delta)}, floored at \eqn{1/B}, rather
#' than the equal-tailed \eqn{2\min\{\cdot\}}, because at small \eqn{b} the law of a log ratio is skewed
#' toward the observed effect and the equal-tailed rule doubles the heavy tail. The interval is the basic
#' (equal-tailed) one. Null size at \eqn{n = 80} (200 data sets, \code{B = 199}, nominal 0.05, before and
#' after): Wald 0.055; subsampling 0.000 to 0.005, m-out-of-n 0.000 before and after (the pivot is wider than the Wald scale at this size); intervals that were \code{NA} (2\% and 10\%) are now finite. The ordinary bootstrap is the better resampling method for this estimand.
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed, on the design's pairs, each reservoir
#' unit its own group). The null fit does not depend on the assignment, so it
#' serves every redraw and each redraw is a dot product; the test is exact under
#' the sharp null of no effect. Opt-in (the default statistic is unchanged).
#' p-values at \code{delta = 0} only, so \code{delta != 0} and transformed
#' responses are refused.
#' Here \eqn{r_i = \mu_i(1 - \mu_i) [V_g^{-1}(y_g - \mu_g)]_i}, the treatment
#' component of the logistic GEE estimating function at the null GEE fit, with the
#' exchangeable working correlation estimated at that fit. A null design that
#' separates the responses gives scores 0 and \eqn{p = 1}.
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
#' @eval rd_small_sample_section("InferenceIncidKKGEE")
#' @export
InferenceIncidKKGEE = define_inference_class(
	classname = "InferenceIncidKKGEE",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"Jackknife",
		"KKGEE"
	),
	public = list(
		#' @description Initialize KK binary-response GEE inference, validate the
		#'   matched/reservoir design, and prepare the exchangeable-working-correlation
		#'   binomial (logit-link) GEE fitting machinery used by
		#'   \code{\link[EDI:InferenceIncidKKGEE]{InferenceIncidKKGEE}}.
		#' @param des_obj A completed \code{Design} object with an incidence response.
		#' @param model_formula   Optional formula for covariate adjustment.
		#' @param verbose Whether to print progress messages.
		#' @param use_rcpp Whether to use the internal Rcpp GEE solver (\code{TRUE},
		#'   default) or \code{geepack::geeglm} (\code{FALSE}). When the Rcpp
		#'   solver does not converge the estimate is \code{NA} (reason
		#'   \code{"kk_gee_fit_failed"}); there is no \pkg{geepack} fallback.
		#' @param smart_cold_start_default Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, use_rcpp = TRUE, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			private$init_kk_gee_shared(des_obj, use_rcpp = use_rcpp, model_formula = model_formula)
		}
	),
	private = kk_binomial_gee_private("incidence"),
	metadata = list(likelihood_tier = "quasi"),
	overrides = kk_binomial_gee_overrides
)
