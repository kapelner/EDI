#' Gehan-Wilcoxon (Peto-Prentice) Inference for Survival Data with Censoring
#'
#' Non-parametric inference for survival outcomes supporting censored data, using
#' the Peto-Prentice modification of the Gehan-Wilcoxon test. The treatment effect
#' estimate is the mean difference in Peto-Prentice weighted martingale residuals
#' between the treatment and control groups. Specifically, for each subject the
#' weighted residual is \eqn{M_i^w = \hat{S}(t_i^-) \cdot M_i}, where
#' \eqn{M_i = \delta_i - \hat\Lambda_0(t_i)} is the martingale residual and
#' \eqn{\hat{S}(t_i^-)} is the overall Kaplan-Meier survival estimate just before
#' time \eqn{t_i}. These weights downweight late events, analogously to the
#' Wilcoxon rank-sum test for uncensored data (which also weights early observations
#' more heavily via their larger rank denominator).
#'
#' The p-value is the Peto-Prentice / Harrington-Fleming \eqn{G^\rho} test with \eqn{\rho = 1}
#' (the statistic of \code{survival::survdiff(rho = 1)}, computed natively), which is distinct
#' from the log-rank test (\eqn{\rho = 0}) used in \code{InferenceSurvivalKMDiff}.
#'
#' The Bayesian bootstrap
#' (\code{procedure = edi_bootstrap(weights = "bayesian")} in
#' \code{$compute_ci()}, \code{$compute_pval()} and
#' \code{$compute_se()}) stops
#' with an error on left- or interval-censored data, because the weighted Peto-Prentice re-estimate assumes
#' right-censoring (\code{coxph()}/\code{survfit()}) and the interval-censored
#' fit takes no case weights; use the
#' nonparametric bootstrap there instead. On right-censored data it is
#' unaffected.
#'
#' @references Gehan, E. A. (1965). "A generalized Wilcoxon test for
#'   comparing arbitrarily singly-censored samples." \emph{Biometrika},
#'   52(1-2), 203-223, \doi{10.1093/biomet/52.1-2.203}, for the original
#'   generalized (Gehan) Wilcoxon test for censored data. Peto, R., and Peto,
#'   J. (1972). "Asymptotically Efficient Rank Invariant Test Procedures."
#'   \emph{Journal of the Royal Statistical Society, Series A}, 135(2),
#'   185-207, \doi{10.2307/2344317}, for the survival-weighted (Peto-Prentice)
#'   modification this class implements via \eqn{\rho=1}.
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'survival')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(runif(10))
#' inf = InferenceSurvivalGehanWilcox$new(seq_des)
#' inf$compute_estimate()
#' }
#' @concept Gehan-Wilcoxon test
#' @concept Peto-Prentice test
#' @eval rd_small_sample_section("InferenceSurvivalGehanWilcox")
#' @export
InferenceSurvivalGehanWilcox = define_inference_class(
	classname = "InferenceSurvivalGehanWilcox",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald"
	),
	public = list(
		#' @description Initialize Gehan-Wilcoxon survival inference and prepare the
		#'   rank-based treatment statistic used by
		#'   \code{\link[EDI:InferenceSurvivalGehanWilcox]{InferenceSurvivalGehanWilcox}}.
		#'
		#' @param des_obj The design object.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose If TRUE, print additional information.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE) {
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula)
		},
		#' @description Returns the mean difference in Peto-Prentice weighted martingale residuals
		#' between the treatment and control groups. Positive values indicate that treatment
		#' subjects experienced more early events than expected (worse early survival).
		#' For left- or interval-censored data, dispatches instead to the interval-censored score test with
		#' Wilcoxon-Mann-Whitney scores (Fay and Shaw 2010; EDI's native port of \code{interval::ictest(...,
		#' scores = "wmw")}; the Wilcoxon-Mann-Whitney interval-censored
		#' generalization of the Peto-Prentice test) and returns its estimate.
		#'
		#' @return  A numeric scalar (the Peto-Prentice weighted score treatment effect estimate).
		#'
		#' @examples
		#' seq_des = DesignSeqOneByOneBernoulli$new(n = 6, response_type = "survival")
		#' seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[1, 2:10])
		#' seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[2, 2:10])
		#' seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[3, 2:10])
		#' seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[4, 2:10])
		#' seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[5, 2:10])
		#' seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[6, 2:10])
		#' seq_des$add_all_subject_responses(
		#'   ys = c(4.71, NA, 4.78, 6.11, NA, 8.43),
		#'   y_Ls = c(NA, 1.23, NA, NA, 5.95, NA),
		#'   y_Rs = c(NA, Inf, NA, NA, Inf, NA)
		#' )
		#'
		#' seq_des_inf = InferenceSurvivalGehanWilcox$new(seq_des)
		#' seq_des_inf$compute_estimate()
		#' @param estimate_only If TRUE, skip variance component calculations.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$compute_shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		#' @description Recomputes the class-specific treatment estimate under bootstrap weights; see
		#'   \code{\link[EDI:InferenceBayesianBootstrap]{InferenceBayesianBootstrap}}.
		#' @param subject_or_block_weights Bootstrap weights at the subject or block level.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @return The Peto-Prentice weighted martingale-residual mean difference refit under
		#'   \code{subject_or_block_weights}, a numeric scalar on the same scale as
		#'   \code{compute_estimate()}. The cached standard error is reset to \code{NA}. Raises an error
		#'   for left- or interval-censored data, which the weighted fit does not support.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			if (isTRUE(private$has_general_censoring)) {
				stop(
					"Bayesian bootstrap is not yet supported for left-/interval-censored survival data ",
					"(weighted_peto_prentice_mean_difference() assumes ordinary right-censoring semantics ",
					"via coxph()/survfit()/Surv(), which does not apply here)."
				)
			}
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			private$cached_values$beta_hat_T = private$weighted_peto_prentice_mean_difference(row_weights)
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# v1.1.0-TODO-299 (unified_procedure_api.md §4b, DECISION-v1.1.0-TODO-299a): one-sided p-values and the
		# test statistic for the unified verbs (protocol: unified_api_family_exact_jackknife.R). Positive statistic
		# <=> estimate above delta.
		unified_one_sided_tests = function() c("wald", "native"),
		unified_one_sided_pval = function(test, delta, alternative){
			if (identical(test, "wald")) {
				private$compute_shared()
				return(edi_unified_cached_wald_pval(self, private, delta, alternative))
			}
			edi_stop_nonzero_delta_unsupported(self, "wald", delta)
			private$compute_shared()
			# The Peto-Prentice score for the treatment arm over its null variance (interval censoring:
			# ictest()'s Z, oriented treatment minus control, variance 1); same sign as the estimate.
			out = edi_unified_score_pval(private$cached_values$gw_score, private$cached_values$gw_var, alternative)
			if (!is.null(out)) return(out)
			if (isTRUE(private$has_general_censoring)) return(list(value = edi_rank_test_unavailable_na(self, private), statistic = NULL))
			# The kernel's variance is the G(1) hypergeometric variance itself, so it is NA only when
			# that variance is 0 (no event with both arms at risk): no signed test exists. (A survdiff()
			# fallback used to sit here; with a zero variance it returned NA too, or stopped.)
			list(value = edi_rank_test_unavailable_na(self, private, reason = gehan_wilcox_zero_variance_reason(private)), statistic = NULL)
		},
		supports_interval_or_left_censored_data = function() TRUE,
		weighted_peto_prentice_mean_difference = function(row_weights){
			# Shared with InferenceSurvivalLogRank (v1.0.7-TODO-54); the Peto-Prentice
			# KM weights are the only difference.
			survival_null_martingale_mean_difference(private$y, private$dead, private$w, row_weights, peto_prentice = TRUE)
		},
		# Interval-censored score-test dispatch (native port of interval::ictest(),
		# v1.2.0-TODO-282) for left-/interval-censored data (TODO-7,
		# interval_censored_survival_response.md). Wilcoxon-Mann-Whitney scores
		# (scores = "wmw"), the interval-censored generalization of the
		# right-censored Peto-Prentice (Gehan-Wilcoxon) test above. Same
		# (L, R)/y_L/y_R encoding as InferenceSurvivalLogRank's
		# compute_shared_icen() -- see its comment for the empirical check.
		compute_shared_icen = function(estimate_only = FALSE){
			survival_ictest_compute_shared(private, class(self)[1L], estimate_only,
				scores = "wmw", score_key = "gw_score", var_key = "gw_var")
		},
		# Computes the Peto-Prentice weighted martingale residual estimate, its SE, and
		# the survdiff(rho=1) score/variance, via a single fused C++ sweep equivalent to
		# coxph(~1) martingale residuals + survfit(~1) KM weights + survdiff(rho=1).
		# Results are cached in private$cached_values.
		compute_shared = function(estimate_only = FALSE){
			if (isTRUE(private$has_general_censoring)) {
				return(private$compute_shared_icen(estimate_only = estimate_only))
			}
			survival_fast_stats_compute_shared(private, estimate_only,
				stats_fn = function() fast_gehan_wilcox_stats_cpp(
					w = as.integer(private$w),
					y_r = as.numeric(private$y),
					dead = as.integer(private$dead)
				),
				score_key = "gw_score", var_key = "gw_var")
		},
		# Pinned, not a function literal: a `#'` block here would land on the next method's section.
		# @description Uses the shared randomization two-sided p-value contract; see
		#   \code{\link[EDI:InferenceRand]{InferenceRand}}.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# @description Computes a (1 - alpha)-level confidence interval based on the asymptotic normality
		# of the Peto-Prentice weighted martingale residual mean difference. When the SE
		# is unavailable the interval is \code{NA}, with the reason recorded and an
		# \code{edi_wald_unavailable_warning}; no bootstrap interval is substituted
		# (call \code{compute_bootstrap_confidence_interval()} for one).
		#
		# @param  alpha  Significance level. Default is 0.05.
		#
		# @return  A numeric vector of length 2: (lower, upper) confidence bounds.
		#
		# @examples
		# seq_des = DesignSeqOneByOneBernoulli$new(n = 6, response_type = "survival")
		# seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[1, 2:10])
		# seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[2, 2:10])
		# seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[3, 2:10])
		# seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[4, 2:10])
		# seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[5, 2:10])
		# seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[6, 2:10])
		# seq_des$add_all_subject_responses(
		#   ys = c(4.71, NA, 4.78, 6.11, NA, 8.43),
		#   y_Ls = c(NA, 1.23, NA, NA, 5.95, NA),
		#   y_Rs = c(NA, Inf, NA, NA, Inf, NA)
		# )
		#
		# seq_des_inf = InferenceSurvivalGehanWilcox$new(seq_des)
		# seq_des_inf$compute_ci()
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			private$compute_shared()
			if (is.na(private$cached_values$s_beta_hat_T) || private$cached_values$s_beta_hat_T <= 0){
				# v1.0.6-TODO-225: was a bootstrap fallback; a Wald request gets Wald or NA.
				return(edi_wald_unavailable_na(self, private, alpha = alpha))
			}
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Computes the Peto-Prentice (Gehan-Wilcoxon) two-sided p-value of the
		# \eqn{G^1} test (the statistic of \code{survival::survdiff(rho = 1)}, computed natively), which puts greater weight on early events
		# relative to the standard log-rank test (\code{rho = 0}).
		# For delta != 0, not yet implemented. On left- or interval-censored data
		# this is the interval-censored score test's p-value; when that is unavailable the
		# p-value is \code{NA}, with the reason recorded under
		# \code{procedure_failure_reason$rank_test} and an
		# \code{edi_rank_test_unavailable_warning}; no bootstrap p-value is
		# substituted (call \code{compute_bootstrap_two_sided_pval()}
		# for one).
		#
		# @param  delta  Null treatment effect to test against. Default is 0.
		#
		# @return  A p-value in [0, 1], or \code{NA} as above.
		#
		# @examples
		# seq_des = DesignSeqOneByOneBernoulli$new(n = 6, response_type = "survival")
		# seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[1, 2:10])
		# seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[2, 2:10])
		# seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[3, 2:10])
		# seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[4, 2:10])
		# seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[5, 2:10])
		# seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[6, 2:10])
		# seq_des$add_all_subject_responses(
		#   ys = c(4.71, NA, 4.78, 6.11, NA, 8.43),
		#   y_Ls = c(NA, 1.23, NA, NA, 5.95, NA),
		#   y_Rs = c(NA, Inf, NA, NA, Inf, NA)
		# )
		#
		# seq_des_inf = InferenceSurvivalGehanWilcox$new(seq_des)
		# seq_des_inf$compute_pval()
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			# Owner ruling 2026-12-03: refused through the registry, whether or not assertions are on.
			edi_stop_nonzero_delta_unsupported(self, "wald", delta)
			private$compute_shared()
			if (isTRUE(private$has_general_censoring)) {
				pv = private$cached_values$icen_pval
				# v1.0.6-TODO-231 (DECISION-v1.0.6-TODO-380d): was a bootstrap fallback.
				if (!is.finite(pv)) return(edi_rank_test_unavailable_na(self, private))
				return(pv)
			}
			if (!is.finite(private$cached_values$gw_var) || private$cached_values$gw_var <= 0){
				# The fused kernel's variance is NA exactly when the G(1) hypergeometric variance is 0:
				# no event time has both arms at risk with a surviving subject (no events at all, every
				# event in one arm's sole risk set, or every at-risk subject dying together). The native
				# G(rho = 1) test keeps survdiff()'s convention p = 1 when only one arm has expected
				# events (chi-square 0 on 0 df); otherwise there is no test, and the p-value is NA with
				# the reason recorded. (This replaced a survival::survdiff(rho = 1) fallback, which
				# gave the same p = 1, NaN, or stopped.)
				surv_diff = edi_survdiff_two_group(private$y, private$dead, private$w, rho = 1)
				if (is.finite(surv_diff$pvalue)) return(surv_diff$pvalue)
				return(edi_rank_test_unavailable_na(self, private, reason = gehan_wilcox_zero_variance_reason(private)))
			}
			chisq_stat = private$cached_values$gw_score ^ 2 / private$cached_values$gw_var
			stats::pchisq(chisq_stat, df = 1, lower.tail = FALSE)
		},
		# @description Randomization confidence intervals are not supported for this class because
		# the Peto-Prentice weighted score scale is not commensurate with the time-ratio
		# null used by the randomization CI bisection algorithm.
		#
		# @param  alpha  		Unused.
		# @param  r  Unused.
		# @param  pval_epsilon  Unused.
		# @param  show_progress  Unused.
		# @param ci_search_control Unused.
		# @return Does not return; always raises an error, because randomization confidence intervals are not
		#   supported for this class.
		compute_rand_confidence_interval_private = function(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, ci_search_control = NULL){
			edi_estimate_type_gate(self, private, "other", "compute_rand_confidence_interval")
			edi_stop_unsupported_procedure(self, "randomization_ci")
		}
	),
	overrides = list(
		public = c(
			"compute_estimate", "compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"compute_rand_confidence_interval_private",
			"compute_rand_two_sided_pval_private",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate"
		)
	),
	metadata = list(likelihood_tier = "none")
)

# Why the Gehan-Wilcoxon (G(1)) null variance is 0 on right-censored data: no events at all, or
# no event time at which both arms are at risk with someone surviving it.
#' @keywords internal
#' @noRd
gehan_wilcox_zero_variance_reason = function(private) {
	if (!any(private$dead == 1, na.rm = TRUE)) return("gehan_wilcox_no_events")
	"gehan_wilcox_null_variance_zero"
}
