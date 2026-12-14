#' Log-Rank Inference for Survival Data with Censoring
#'
#' Non-parametric all-subject inference for survival outcomes supporting right
#' censoring, based on the standard two-sample log-rank test. The treatment effect
#' estimate is the difference in mean martingale residuals between the treatment and
#' control groups under the pooled null hazard. The p-value uses the classic
#' log-rank score statistic with its hypergeometric tie-adjusted variance. For
#' left- or interval-censored data, this class dispatches instead to the
#' interval-censored score test with Sun's log-rank scores (Fay and Shaw 2010; EDI's
#' native port of \code{interval::ictest(..., scores = "logrank1")}, the interval-censored
#' generalization of the log-rank test) for both the point estimate and testing.
#' The Bayesian bootstrap
#' (\code{procedure = edi_bootstrap(weights = "bayesian")} in
#' \code{$compute_ci()}, \code{$compute_pval()} and
#' \code{$compute_se()}) stops
#' with an error on left- or interval-censored data, because the interval-censored score test takes no case weights; use the
#' nonparametric bootstrap there instead. On right-censored data it is
#' unaffected.
#'
#' \strong{Small samples.} With unequal allocation (\code{prob_T = 0.2}, about
#' 10 treated subjects at n = 50), the Wald test and interval for the
#' martingale-residual difference rejected a true null 7.1\% of the time at a
#' nominal 5\% level (intervals covered 92.9\%), with or without covariates. The
#' excess is expected to shrink as n grows. With so few subjects in one arm, use
#' a larger or more balanced sample, or a randomization test. Source: the first
#' calibration campaign (2026-11-09-8c32d060; provisional, 1000 screening
#' replicates per cell, Monte Carlo standard error about 0.007; measured at n =
#' 50 only), \url{https://github.com/kapelner/EDI/tree/calibration-results}.
#'
#' @references Mantel, N. (1966). "Evaluation of survival data and two new
#'   rank order statistics arising in its consideration." \emph{Cancer
#'   Chemotherapy Reports}, 50(3), 163-170, for the log-rank test. Peto, R.,
#'   and Peto, J. (1972). "Asymptotically Efficient Rank Invariant Test
#'   Procedures." \emph{Journal of the Royal Statistical Society, Series A},
#'   135(2), 185-207, \doi{10.2307/2344317}, for its asymptotic-efficiency
#'   properties and the \eqn{\rho=0} case of the Fleming-Harrington family
#'   this class corresponds to (see also
#'   \code{\link[EDI:InferenceSurvivalGehanWilcox]{InferenceSurvivalGehanWilcox}}
#'   for the \eqn{\rho=1} member of the same family). Sun, J. (1996). "A
#'   non-parametric test for interval-censored failure time data with
#'   application to AIDS studies." \emph{Statistics in Medicine}, 15(13),
#'   1387-1395, for the interval-censored generalization used on the
#'   left-/interval-censored path.
#' @concept log-rank test
#' @concept survival analysis
#' @eval rd_small_sample_section("InferenceSurvivalLogRank")
#' @export
#' @examples
#' set.seed(1)
#' x_dat <- data.frame(
#'   x1 = c(-1.2, -0.7, -0.2, 0.3, 0.8, 1.3, 1.8, 2.3),
#'   x2 = c(0, 1, 0, 1, 0, 1, 0, 1)
#' )
#' seq_des <- DesignSeqOneByOneBernoulli$
#'   new(
#'   n = nrow(x_dat),
#'   response_type = "survival",
#'   verbose = FALSE
#' )
#' for (i in seq_len(nrow(x_dat))) {
#'   seq_des$
#'   add_one_subject_to_experiment_and_assign(x_dat[i, , drop = FALSE])
#' }
#' seq_des$
#'   add_all_subject_responses(
#'   ys = c(1.2, 2.4, NA, 3.1, NA, 4.0, 3.3, NA),
#'   y_Ls = c(NA, NA, 1.8, NA, 2.7, NA, NA, 4.5),
#'   y_Rs = c(NA, NA, Inf, NA, Inf, NA, NA, Inf)
#' )
#' infer <- InferenceSurvivalLogRank$
#'   new(
#'   seq_des,
#'   verbose = FALSE
#' )
#' infer
#' infer$compute_estimate()
#' infer$compute_pval(procedure = edi_asymp(test = "log_rank"))
#'
InferenceSurvivalLogRank = define_inference_class(
	classname = "InferenceSurvivalLogRank",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald"
	),
	public = list(
		#' @description Initialize log-rank survival inference and prepare the
		#'   treatment-group survival data used by
		#'   \code{\link[EDI:InferenceSurvivalLogRank]{InferenceSurvivalLogRank}}.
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
		#' @description Computes the treatment-effect estimate on the martingale-residual mean-difference scale.
		#'   Under left-/interval-censored data, dispatched instead through
		#'   the interval-censored Sun's-scores log-rank score test (Fay and Shaw 2010); its \code{estimate} field
		#'   (mean score difference between groups) is on the same "difference of
		#'   group-mean scores" scale as the right-censored martingale-residual
		#'   difference this method otherwise returns.
		#' @param estimate_only If TRUE, skip variance component calculations.
		#' @return The treatment-effect estimate, a numeric scalar on the martingale-residual
		#'   mean-difference scale (the difference in group-mean log-rank scores), or
		#'   \code{NA_real_} when it cannot be computed. The value is cached on the object.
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
		#' @return The martingale-residual mean difference refit under \code{subject_or_block_weights}, a
		#'   numeric scalar on the same scale as \code{compute_estimate()}. The cached standard error and
		#'   log-rank score are reset to \code{NA}. Raises an error for left- or interval-censored data,
		#'   which the weighted fit does not support.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			if (isTRUE(private$has_general_censoring)) {
				stop(
					"Bayesian bootstrap is not yet supported for left-/interval-censored survival data ",
					"(weighted_logrank_mean_difference() assumes ordinary right-censoring semantics via ",
					"coxph()/Surv(), which does not apply here)."
				)
			}
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			private$cached_values$beta_hat_T = private$weighted_logrank_mean_difference(row_weights)
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$logrank_score = NA_real_
			private$cached_values$logrank_var = NA_real_
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# v1.1.0-TODO-299 (unified_procedure_api.md §4b, DECISION-v1.1.0-TODO-299a): one-sided p-values and the
		# test statistic for the unified verbs (protocol: unified_api_family_exact_jackknife.R). Positive statistic
		# <=> estimate above delta.
		unified_one_sided_tests = function() c("wald", "log_rank"),
		unified_one_sided_pval = function(test, delta, alternative){
			private$compute_shared()
			if (identical(test, "log_rank")) {
				edi_stop_nonzero_delta_unsupported(self, "log_rank", delta)
				# O - E for the treatment arm over its null variance: same sign as the martingale-residual
				# difference (interval censoring: ictest()'s Z, oriented treatment minus control, variance 1).
				out = edi_unified_score_pval(private$cached_values$logrank_score, private$cached_values$logrank_var, alternative)
				if (is.null(out)) {
					und = if (isTRUE(private$has_general_censoring)) NULL else
						survival_rank_test_undefined(private$y, private$dead, private$w, 0, "log_rank")
					if (!is.null(und)) return(list(value = survival_rank_test_undefined_na(self, private, und), statistic = NULL))
					return(list(value = edi_rank_test_unavailable_na(self, private), statistic = NULL))
				}
				return(out)
			}
			# Wald: the z / t of compute_z_or_t_ci_from_s_and_df(), which compute_asymp_two_sided_pval() inverts.
			edi_unified_cached_wald_pval(self, private, delta, alternative)
		},
		supports_interval_or_left_censored_data = function() TRUE,
		compute_fast_rand_bootstrap_distr = function(y0_full, rand_bootstrap_draws, delta, transform_responses, zero_one_logit_clamp = .Machine$double.eps){
			# compute_logrank_rand_bootstrap_parallel_cpp() assumes ordinary
			# right-censoring (dead in {0,1} against a single y); under general
			# censoring there is no fast path -- NULL is this codebase's
			# established "no fast path available" signal, which falls back to
			# the generic randomization loop that re-dispatches through
			# compute_estimate()/compute_shared() (and so through ictest()) per
			# replicate.
			if (isTRUE(private$has_general_censoring)) return(NULL)
			# survival sharp-null shift is multiplicative (delta on the log scale)
			if (delta != 0 && !identical(transform_responses, "log")) return(NULL)
			mats = private$rand_bootstrap_draw_matrices(rand_bootstrap_draws)
			if (is.null(mats)) return(NULL)
			compute_logrank_rand_bootstrap_parallel_cpp(
				as.numeric(y0_full), as.integer(private$dead), mats$i_mat, mats$w_mat,
				as.numeric(delta), mats$noise_mat, private$n_cpp_threads(ncol(mats$w_mat))
			)
		},
		weighted_logrank_mean_difference = function(row_weights){
			# Shared with InferenceSurvivalGehanWilcox (v1.0.7-TODO-54).
			survival_null_martingale_mean_difference(private$y, private$dead, private$w, row_weights, peto_prentice = FALSE)
		},
		# Interval-censored score-test dispatch (native port of interval::ictest(),
		# v1.2.0-TODO-282) for left-/interval-censored data (TODO-7,
		# interval_censored_survival_response.md). Sun's-scores log-rank test
		# (scores = "logrank1"), the interval-censored generalization of the
		# right-censored log-rank test above. Exact rows (private$y non-NA)
		# become a zero-width [y, y] interval; censored rows use y_L/y_R
		# directly -- right-censored (y_R = Inf) and left-censored (y_L = 0)
		# both fall out of the same (L, R) shape ictest() expects, confirmed
		# empirically against a live ictest() call mixing all three shapes
		# before writing this dispatch (same check TODO-6 did for icenReg).
		compute_shared_icen = function(estimate_only = FALSE){
			survival_ictest_compute_shared(private, class(self)[1L], estimate_only,
				scores = "logrank1", score_key = "logrank_score", var_key = "logrank_var")
		},
		compute_shared = function(estimate_only = FALSE){
			if (isTRUE(private$has_general_censoring)) {
				return(private$compute_shared_icen(estimate_only = estimate_only))
			}
			survival_fast_stats_compute_shared(private, estimate_only,
				stats_fn = function() fast_logrank_stats_cpp(
					w = as.integer(private$w),
					y = as.numeric(private$y),
					dead = as.integer(private$dead)
				),
				score_key = "logrank_score", var_key = "logrank_var")
		},
		# Pinned, not a function literal: a `#'` block here would land on the next method's section.
		# @description Uses the shared randomization two-sided p-value contract; see
		#   \code{\link[EDI:InferenceRand]{InferenceRand}}.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# @description Computes a (1 - alpha)-level confidence interval based on the asymptotic
		# normality of the martingale-residual mean-difference estimate.
		# When the estimated standard error is unavailable the interval is \code{NA},
		# with the reason recorded and an \code{edi_wald_unavailable_warning}; no
		# bootstrap interval is substituted (call
		# \code{compute_bootstrap_confidence_interval()} for one).
		# @param alpha Significance level.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			private$compute_shared()
			if (!is.finite(private$cached_values$s_beta_hat_T) || private$cached_values$s_beta_hat_T <= 0){
				# v1.0.6-TODO-225: was a bootstrap fallback; a Wald request gets Wald or NA.
				return(edi_wald_unavailable_na(self, private, alpha = alpha))
			}
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Computes the Wald 2-sided p-value that inverts the confidence interval
		#   above: the CI is the symmetric z (or t) interval, so the alpha at which \code{delta}
		#   is on its boundary is the z (or t) p-value in closed form, with no root search.
		#   When the standard error is unavailable the p-value is \code{NA}, with the same
		#   reason and warning as the interval.
		#
		# @param delta The null difference to test against. Default is 0.
		#
		# @return  The approximate frequentist p-value
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			est = self$compute_estimate()
			if (!is.finite(est)) return(NA_real_)
			private$compute_shared()
			s_beta_hat_T = private$cached_values$s_beta_hat_T
			if (length(s_beta_hat_T) != 1L || !is.finite(s_beta_hat_T) || s_beta_hat_T <= 0){
				return(edi_wald_unavailable_na(self, private))
			}
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		},
		# @description Computes the standard two-sided log-rank p-value for a zero treatment effect.
		#   Under left-/interval-censored data, this is \code{interval::ictest()}'s
		#   own p-value rather than a re-derived chi-squared statistic.
		#   When the log-rank null variance (or the interval-censored p-value) is
		#   unavailable the p-value is \code{NA}, with the reason recorded under
		#   \code{procedure_failure_reason$rank_test} and an
		#   \code{edi_rank_test_unavailable_warning}; no bootstrap p-value is
		#   substituted (call \code{compute_bootstrap_two_sided_pval()}
		#   for one).
		# @param delta Null treatment effect to test against. Only \code{0} is supported.
		# @return A numeric scalar two-sided log-rank p-value in \eqn{[0, 1]} (the chi-squared p-value with
		#   one degree of freedom, or the interval-censored score test's p-value under left- or interval-censoring),
		#   or \code{NA_real_} when the null variance or p-value is unavailable. A non-zero
		#   \code{delta} raises an error.
		compute_asymp_log_rank_two_sided_pval_for_treatment_effect_private = function(delta = 0){
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			private$compute_shared()
			# Owner ruling 2026-12-03: refused through the registry, whether or not assertions are on.
			edi_stop_nonzero_delta_unsupported(self, "log_rank", delta)
			# v1.0.6-TODO-231 (DECISION-v1.0.6-TODO-380d): both branches used to fall back
			# to the bootstrap p-value; the asymptotic rank test is that test or NA.
			if (isTRUE(private$has_general_censoring)) {
				pv = private$cached_values$icen_pval
				if (!is.finite(pv)) return(edi_rank_test_unavailable_na(self, private))
				return(pv)
			}
			if (!is.finite(private$cached_values$logrank_var) || private$cached_values$logrank_var <= 0){
				und = survival_rank_test_undefined(private$y, private$dead, private$w, 0, "log_rank")
				if (!is.null(und)) return(survival_rank_test_undefined_na(self, private, und))
				return(edi_rank_test_unavailable_na(self, private))
			}
			chisq_stat = private$cached_values$logrank_score ^ 2 / private$cached_values$logrank_var
			stats::pchisq(chisq_stat, df = 1, lower.tail = FALSE)
		},
		# @description Randomization confidence intervals are not supported for this class because
		# the martingale-residual score scale is not commensurate with the transformed
		# time-ratio null used by the randomization CI algorithm.
		# @param alpha Unused.
		# @param r Unused.
		# @param pval_epsilon Unused.
		# @param show_progress Unused.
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

# interval::ictest() (and edi_ictest(), which reproduces it) turns a two-level group into character and orders the
# groups by first appearance (unique()), so its two-sample estimate and Z are
# "mean score of the arm that appears first minus the other arm". Which arm
# comes first depends on row order, so on a bootstrap or randomization draw it
# is random (v1.0.6-TODO-71). This returns +1 when the treatment arm came
# first and -1 when control did, so multiplying fit$estimate and
# fit$statistic by it gives treatment minus control. NA if the fit does not
# name exactly the two arms 0/1.
#' @keywords internal
#' @noRd
ictest_treatment_minus_control_sign = function(fit) {
	g = names(fit$U)
	if (length(g) != 2L) return(NA_real_)
	g = ifelse(g == "TRUE", "1", ifelse(g == "FALSE", "0", g))
	if (identical(g, c("1", "0"))) return(1)
	if (identical(g, c("0", "1"))) return(-1)
	NA_real_
}

# Shared by InferenceSurvivalLogRank and InferenceSurvivalGehanWilcox
# (v1.0.7-TODO-54, code-duplication audit dup-47b3c5848e6a): the two classes
# differ only in the ictest() score, the fused C++ kernel and the Peto-Prentice
# weights, so a fix here (e.g. the v1.0.6-TODO-71 / v1.0.6-TODO-75 arm-sign fixes) lands in
# both.

# Weighted difference in mean null-model martingale residuals (treatment minus
# control), the Bayesian-bootstrap re-estimate. coxph(method = "breslow") matches
# the fused C++ kernels' cumulative hazard convention (d_all / risk_all per tied
# time group, i.e. Nelson-Aalen); coxph()'s default "efron" tie handling gives a
# genuinely different martingale residual under tied event times even for this
# null model. peto_prentice = TRUE multiplies each residual by the overall KM
# survival just before its time (the Gehan-Wilcoxon / rho = 1 weights).
#' @keywords internal
#' @noRd
survival_null_martingale_mean_difference = function(y, dead, w, row_weights, peto_prentice = FALSE) {
	# Native (survival_km.h): Breslow / Nelson-Aalen null martingale residuals on the weighted
	# counts (what coxph(~ 1, weights, method = "breslow") gives) times, with peto_prentice,
	# the pooled weighted KM S(y_i-); same filtering (non-finite rows and weights <= 0 dropped)
	# and NA when an arm has no positive weight. Golden test against coxph()/survfit():
	# test-native-kaplan-meier-survfit-golden.R.
	survival_null_martingale_mean_difference_cpp(
		as.numeric(y), as.integer(dead), as.integer(w), as.numeric(row_weights), isTRUE(peto_prentice)
	)
}

# Two-arm G(rho) weighted log-rank test, natively (survival_survdiff.h), with
# survival::survdiff(Surv(y, dead) ~ w, rho = rho)'s outputs: obs / exp per arm (w = 0, w = 1),
# the 2 x 2 var, chisq, df, pvalue, plus `singular` where survdiff() would stop on a zero
# variance (chisq / pvalue NA then). Rows with a missing y, dead or w are dropped, as
# survdiff()'s model frame does. Golden test: test-native-survdiff-log-rank-g-rho-golden.R.
#' @keywords internal
#' @noRd
edi_survdiff_two_group = function(y, dead, w, rho = 0) {
	keep = !is.na(y) & !is.na(dead) & !is.na(w)
	survdiff_two_group_cpp(as.numeric(y[keep]), as.integer(dead[keep]), as.integer(w[keep]), as.numeric(rho))
}

# Why a right-censored two-arm G(rho) rank test (prefix "log_rank" for rho = 0, "gehan_wilcox" for
# rho = 1) has no p-value on these data, or NULL when it has one. Owner decision 2026-12-14: the
# case where only one arm has expected events (survdiff()'s chi-square 0 on 0 df, p = 1) is NA with
# a reason too, not p = 1. Cases, from the native survdiff quantities: no events at all; only one
# arm ever at risk at an event time (one arm has expected events); both arms expect events but
# every event time takes everyone at risk (zero hypergeometric variance).
#' @keywords internal
#' @noRd
survival_rank_test_undefined = function(y, dead, w, rho, prefix) {
	sd = edi_survdiff_two_group(y, dead, w, rho = rho)
	n_pos = sum(sd$exp > 0)
	if (n_pos == 0L) {
		return(list(reason = paste0(prefix, "_no_events"),
			why = "There are no events, so the test is undefined."))
	}
	if (n_pos == 1L) {
		return(list(reason = paste0(prefix, "_one_arm_expected_events"),
			why = paste0("Only one arm had expected events (the other arm was never at risk at an event time), ",
				"so the test is undefined.")))
	}
	if (isTRUE(sd$singular) || !(sd$var[2L, 2L] > 0)) {
		return(list(reason = paste0(prefix, "_null_variance_zero"),
			why = paste0("Every event time removed everyone at risk, so the null variance is 0 and the ",
				"test is undefined.")))
	}
	NULL
}

# The NA (with the reason recorded and the rank-test warning) for an undefined right-censored rank test.
#' @keywords internal
#' @noRd
survival_rank_test_undefined_na = function(self, private, undefined) {
	edi_rank_test_unavailable_na(self, private, reason = undefined$reason, why = undefined$why)
}

# Native interval-censored two-sample score test (survival_turnbull_npmle.h,
# v1.2.0-TODO-282): a port of interval::ictest(L, R, group, scores) at its defaults (Fay
# and Shaw 2010), golden-tested in test-native-interval-censored-score-test-ictest-golden.R.
# Returns ictest()'s fields as EDI reads them: estimate and statistic for the group that
# appears first in `group` (NULL statistic on the exact n <= 20 network path, NULL estimate
# and statistic when every score is 0, as ictest() gives), p.value, and U named by the group
# labels in order of appearance (what ictest_treatment_minus_control_sign() reads).
# engine: the pooled-null NPMLE engine; the default "emicm" (DECISION-v1.2.0-TODO-282c) feeds the
# scores from the true NPMLE, "interval_compat" reproduces ictest() bit for bit (golden tests).
#' @keywords internal
#' @noRd
edi_ictest = function(L, R, group, scores = c("logrank1", "wmw"), engine = c("emicm", "interval_compat")) {
	scores = match.arg(scores)
	engine = match.arg(engine)
	if (is.logical(group)) group = as.integer(group)
	if (!is.numeric(group) || any(is.na(group)) || any(group != round(group))) {
		stop("edi_ictest: group must be integer-valued with two levels.")
	}
	r = ictest_two_sample_cpp(as.numeric(L), as.numeric(R), as.integer(group), scores, engine)
	U = r$U
	names(U) = as.character(c(r$first_group, r$second_group))
	list(
		estimate = if (isTRUE(r$all_scores_zero)) NULL else r$estimate,
		statistic = if (isTRUE(r$all_scores_zero) || isTRUE(r$exact)) NULL else r$statistic,
		p.value = r$p.value, U = U, N = r$N, scores = r$scores,
		algorithm = if (isTRUE(r$exact)) "exact.network" else "pclt"
	)
}

# compute_shared_icen() body: the interval-censored score test with the given scores on
# left-/interval-censored data, cached into private$cached_values under the
# class's score/variance keys. Exact rows (private$y non-NA) become a zero-width
# [y, y] interval; censored rows use y_L/y_R directly (right-censored y_R = Inf
# and left-censored y_L = 0 both fit the (L, R) shape ictest() expects).
# class_name is unused since the 'interval' guard went (v1.2.0-TODO-282).
#' @keywords internal
#' @noRd
survival_ictest_compute_shared = function(private, class_name, estimate_only, scores, score_key, var_key) {
	if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
	if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
	L = ifelse(is.na(private$y), private$y_L, private$y)
	R = ifelse(is.na(private$y), private$y_R, private$y)
	fit = tryCatch(edi_ictest(L, R, private$w, scores = scores), error = function(e) NULL)
	if (is.null(fit)) {
		private$cached_values$beta_hat_T = NA_real_
		if (estimate_only) return(invisible(NULL))
		private$cached_values$s_beta_hat_T = NA_real_
		private$cached_values[[score_key]] = NA_real_
		private$cached_values[[var_key]] = NA_real_
		private$cached_values$icen_pval = NA_real_
		return(invisible(NULL))
	}
	# ictest()'s estimate and Z are "first group minus second group", where the
	# first group is whichever arm appears first in the data, not a fixed arm
	# (v1.0.6-TODO-71, v1.0.6-TODO-75). Orient both as treatment minus control.
	arm_sign = ictest_treatment_minus_control_sign(fit)
	# DECISION-v1.2.0-TODO-282e: ictest() reports no estimate when every score is 0 (one support
	# interval: no information to separate the arms; the mean score difference is 0) and no statistic
	# on its exact n <= 20 path. Both used to crash here ("missing value where TRUE/FALSE needed").
	# Now: estimate as usual (0 in the all-zero case), NA standard error and score (so the Wald CI is
	# NA with the class's standard reason and warning), and the exact permutation p-value is kept.
	beta_hat = if (is.null(fit$estimate)) 0 else arm_sign * as.numeric(fit$estimate)
	private$cached_values$beta_hat_T = beta_hat
	if (estimate_only) return(invisible(NULL))
	z_stat = if (is.null(fit$statistic)) NA_real_ else arm_sign * as.numeric(fit$statistic)
	private$cached_values$s_beta_hat_T = if (is.finite(z_stat) && z_stat != 0) abs(beta_hat / z_stat) else NA_real_
	private$cached_values[[score_key]] = z_stat
	private$cached_values[[var_key]] = if (is.finite(z_stat)) 1 else NA_real_
	private$cached_values$icen_pval = as.numeric(fit$p.value)
}

# compute_shared() right-censored body: one fused C++ sweep (stats_fn() returns
# beta_hat, se_beta_hat, score and var_score) cached into private$cached_values.
#' @keywords internal
#' @noRd
survival_fast_stats_compute_shared = function(private, estimate_only, stats_fn, score_key, var_key) {
	if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
	if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
	if (!is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
	stats = tryCatch(stats_fn(), error = function(e) NULL)
	if (is.null(stats)) {
		private$cached_values$beta_hat_T = NA_real_
		if (estimate_only) return(invisible(NULL))
		private$cached_values$s_beta_hat_T = NA_real_
		private$cached_values[[score_key]] = NA_real_
		private$cached_values[[var_key]] = NA_real_
		return(invisible(NULL))
	}
	private$cached_values$beta_hat_T = as.numeric(stats$beta_hat)
	private$cached_values$s_beta_hat_T = as.numeric(stats$se_beta_hat)
	private$cached_values[[score_key]] = as.numeric(stats$score)
	private$cached_values[[var_key]] = as.numeric(stats$var_score)
}
