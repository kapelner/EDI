#' KK Newcombe risk-difference IVWC component source
#'
#' Source list for the KK Newcombe risk-difference IVWC incidence component.
#'
#' @keywords internal
KKNewcombeRiskDiffIVWCSource = list(
	public = list(
		#' @description Initialize KK risk-difference IVWC inference and
		#'   prepare matched/reservoir paired-binomial components used by
		#'   \code{\link[EDI:InferenceIncidKKNewcombeRiskDiff]{InferenceIncidKKNewcombeRiskDiff}}.
		#' @param des_obj A completed KK \code{DesignSeqOneByOne} object.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose Flag for progress messages.
		#' @param smart_cold_start_default Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL,  verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			# Post-migration super$ is root Inference, so the KK match-structure
			# setup the old ladder parent used to run (private$m, initial match
			# data) must be invoked explicitly -- same as the
			# KKMeanDifferenceIVWCSource template's initialize.
			private$init_kk_passthrough(des_obj)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		#' @description Computes the compound risk-difference point estimate
		#'   \eqn{\hat\theta = w_1 \hat\theta_1 + w_2 \hat\theta_2} on the risk-difference
		#'   (probability) scale, where \eqn{\hat\theta_1} is the paired discordant-pair
		#'   estimate from matched pairs and \eqn{\hat\theta_2} is the two-sample
		#'   estimate from reservoir subjects, combined by inverse-variance weighting
		#'   \eqn{w_j \propto 1/V_j}, with each \eqn{V_j} backed out of that part's 95\%
		#'   Newcombe interval (see the class Details; falls back to the single available
		#'   component when one has zero subjects).
		#'   Caches intermediate match/reservoir statistics for reuse by
		#'   \code{compute_ci(procedure = edi_wald())} and
		#'   \code{compute_pval(procedure = edi_wald())}.
		#' @param estimate_only If \code{TRUE}, skip caching the variance components
		#'   needed for inference and return only the point estimate (cheaper for
		#'   simulation/power-calculation callers that never request a CI or p-value).
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			est = private$cached_values$beta_hat_T
			if (is.null(est) || length(est) != 1L) NA_real_ else est
		}
	),
	private = list(
		compute_basic_match_data = function(){
			# Use the optimized Zhang helper to get counts
			private$cached_values$KKstats = compute_zhang_match_data_cpp(private$get_X(), private$y, private$w, private$m)
		},
		shared = function(estimate_only = FALSE){
			private$shared_combined()
		},
		weighted_empirical_risk_difference = function(row_weights){
			ok_t = is.finite(private$w) & private$w == 1 & is.finite(row_weights) & row_weights > 0
			ok_c = is.finite(private$w) & private$w == 0 & is.finite(row_weights) & row_weights > 0
			if (!any(ok_t) || !any(ok_c)) return(NA_real_)
			p_t = stats::weighted.mean(as.numeric(private$y[ok_t]), as.numeric(row_weights[ok_t]))
			p_c = stats::weighted.mean(as.numeric(private$y[ok_c]), as.numeric(row_weights[ok_c]))
			if (!is.finite(p_t) || !is.finite(p_c)) return(NA_real_)
			p_t - p_c
		},
		# The two Newcombe parts as counts for the C++ kernels: the matched pairs'
		# paired 2 x 2 table (a = both events, b = treated only, c = control only,
		# d = neither; m = a + b + c + d) and the reservoir's events / subjects per arm.
		newcombe_counts = function(KKstats){
			m = KKstats$m
			a = 0
			if (m > 0) {
				yT = KKstats$yTs_matched; yC = KKstats$yCs_matched
				a = sum(is.finite(yT) & is.finite(yC) & yT == 1 & yC == 1)
			}
			b = KKstats$d_plus; c_ = KKstats$d_minus
			list(a = a, b = b, c = c_, d = max(0, m - a - b - c_),
				xT = KKstats$n11, nT = KKstats$nRT, xC = KKstats$n01, nC = KKstats$nRC)
		},
		# v1.1.0-TODO-303 (DECISION-v1.0.7-TODO-64 / 64b): every procedure of this class
		# goes through two C++ kernels (kk_newcombe_mover_cpp() for the estimate, SE and
		# interval, kk_newcombe_mover_pval_cpp() for the dual p-value); R only counts.
		newcombe_mover = function(cnt, alpha = 0.05){
			kk_newcombe_mover_cpp(cnt$a, cnt$b, cnt$c, cnt$d, cnt$xT, cnt$nT, cnt$xC, cnt$nC, alpha)
		},
		newcombe_mover_pval = function(delta){
			private$shared()
			cnt = private$cached_values$newcombe_counts
			if (is.null(cnt)) return(c(two_sided = NA_real_, greater = NA_real_, less = NA_real_, z = NA_real_))
			kk_newcombe_mover_pval_cpp(cnt$a, cnt$b, cnt$c, cnt$d, cnt$xT, cnt$nT, cnt$xC, cnt$nC, delta)
		},
		# v1.0.6-TODO-158: the Bayesian-bootstrap replicate. Same estimator as
		# shared_combined(), at the weighted data: the matched pairs' weighted paired
		# table (pair weights normalized to sum to m) and the reservoir's weighted event
		# proportions, each part weighted by the variance backed out of its 95% Newcombe
		# interval.
		compute_weighted_estimate_ivwc = function(w_info, estimate_only = FALSE){
			row_weights = kk_ivwc_row_weights(w_info, private$n)
			if (weights_are_effectively_constant(row_weights)) {
				return(as.numeric(self$compute_estimate(estimate_only = TRUE))[1L])
			}
			if (is.null(private$cached_values$KKstats)) private$compute_basic_match_data()
			KKstats = private$cached_values$KKstats
			if (is.null(KKstats)) return(NA_real_)
			m = KKstats$m; nRT = KKstats$nRT; nRC = KKstats$nRC
			cnt = list(a = 0, b = 0, c = 0, d = 0, xT = 0, nT = 0, xC = 0, nC = 0)
			if (m > 0 && length(w_info$pair_weights) == m) {
				# KKstats rows are the pairs in increasing pair id, as w_info$pair_ids.
				pw = m * w_info$pair_weights / sum(w_info$pair_weights)
				yT = KKstats$yTs_matched; yC = KKstats$yCs_matched
				cnt$a = sum(pw[yT == 1 & yC == 1])
				cnt$b = sum(pw[yT == 1 & yC == 0])
				cnt$c = sum(pw[yT == 0 & yC == 1])
				cnt$d = max(0, m - cnt$a - cnt$b - cnt$c)
			}
			if (nRT > 0 && nRC > 0) {
				y_r = KKstats$y_reservoir; w_r = KKstats$w_reservoir; wt_r = w_info$reservoir_weights
				cnt$xT = nRT * stats::weighted.mean(y_r[w_r == 1], wt_r[w_r == 1]); cnt$nT = nRT
				cnt$xC = nRC * stats::weighted.mean(y_r[w_r == 0], wt_r[w_r == 0]); cnt$nC = nRC
			}
			res = private$newcombe_mover(cnt)
			est = as.numeric(res$estimate)
			private$cached_values$beta_hat_T = est
			private$cached_values$s_beta_hat_T = if (estimate_only) NA_real_ else as.numeric(res$se)
			est
		},
		shared_combined = function(){
			if (!isTRUE(private$has_match_structure)) {
				private$cache_nonestimable_estimate("kk_design_required")
				return(invisible(NULL))
			}
			if (!is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (is.null(private$cached_values$KKstats)) private$compute_basic_match_data()
			if (is.null(private$cached_values$KKstats)) return(invisible(NULL))
			cnt = private$newcombe_counts(private$cached_values$KKstats)
			res = private$newcombe_mover(cnt)
			private$cached_values$newcombe_counts = cnt
			private$cached_values$beta_hat_T = as.numeric(res$estimate)
			private$cached_values$s_beta_hat_T = as.numeric(res$se)
			private$cached_values$df = NA_real_
		},
		# The Wald procedures of this class are the MOVER interval and its dual p-value
		# (not estimate +- z * SE); the generic Wald component's impls are overridden.
		compute_wald_confidence_interval_impl = function(alpha){
			est = self$compute_estimate()
			se = private$cached_values$s_beta_hat_T %||% NA_real_
			edi_warn_cluster_independence_once(self, private, "wald")
			cnt = private$cached_values$newcombe_counts
			if (length(est) != 1L || !is.finite(est) || is.null(cnt)) {
				return(edi_wald_na_explained(self, private, est, se, alpha = alpha, df = NA_real_))
			}
			res = private$newcombe_mover(cnt, alpha)
			ci = c(as.numeric(res$lower), as.numeric(res$upper))
			names(ci) = edi_ci_names(alpha)
			ci
		},
		compute_wald_two_sided_pval_impl = function(delta){
			est = self$compute_estimate()
			se = private$cached_values$s_beta_hat_T %||% NA_real_
			edi_warn_cluster_independence_once(self, private, "wald")
			if (length(est) != 1L || !is.finite(est) || is.null(private$cached_values$newcombe_counts)) {
				return(edi_wald_na_explained(self, private, est, se, df = NA_real_))
			}
			as.numeric(private$newcombe_mover_pval(delta)[["two_sided"]])
		},
		# Unified verbs: one-sided Wald p-values from the same inversion, with the signed
		# normal quantile equivalent to the two-sided p-value as the statistic.
		unified_one_sided_tests = function() "wald",
		unified_one_sided_pval = function(test, delta, alternative){
			est = self$compute_estimate()
			if (length(est) != 1L || !is.finite(est) || is.null(private$cached_values$newcombe_counts)) {
				return(list(value = edi_wald_na_explained(self, private, est, private$cached_values$s_beta_hat_T %||% NA_real_, df = NA_real_), statistic = NULL))
			}
			pv = private$newcombe_mover_pval(delta)
			value = switch(alternative, greater = pv[["greater"]], less = pv[["less"]], pv[["two_sided"]])
			list(value = as.numeric(value), statistic = list(statistic = as.numeric(pv[["z"]]), df = Inf, name = "z"))
		}
	)
)

#' KK Newcombe Risk-Difference IVWC Inference for Binary Responses
#'
#' Implements a compound risk-difference estimator for KK designs. It combines a
#' matched-pair part and a reservoir part, each with its own Newcombe
#' Wilson-score (Method 10) interval, and joins the two intervals by the method
#' of variance estimates recovery (MOVER).
#'
#' @details
#' \strong{The two parts.} The matched pairs form a paired 2 x 2 table: \eqn{a}
#' pairs with the event in both arms, \eqn{b} in the treated subject only,
#' \eqn{c} in the control subject only and \eqn{d} in neither (\eqn{m} pairs in
#' all). Their risk difference is \eqn{\hat\theta_1 = (b - c)/m}, with Newcombe's
#' paired Method 10 interval \eqn{[L_1, U_1]}: Wilson score intervals for the two
#' paired proportions combined with their estimated correlation
#' \eqn{\hat\phi = (ad - bc)/\sqrt{(a+b)(c+d)(a+c)(b+d)}} (Newcombe 1998b;
#' Fagerland, Lydersen and Laake 2014). The unmatched (reservoir) subjects are two
#' independent binomial samples, \eqn{\hat\theta_2 = \hat p_T - \hat p_C}, with
#' Newcombe's independent Method 10 interval \eqn{[L_2, U_2]} (Newcombe 1998a), as
#' in \code{\link[EDI:InferenceIncidNewcombeRiskDiff]{InferenceIncidNewcombeRiskDiff}}.
#'
#' \strong{Weights and estimate.} Each part's variance is backed out of the width
#' of its 95\% interval, \eqn{V_j = \{(U_j - L_j)/(2 z_{0.975})\}^2}, and the
#' estimate is the inverse-variance weighted combination
#' \eqn{\hat\theta = w_1 \hat\theta_1 + w_2 \hat\theta_2},
#' \eqn{w_j = (1/V_j)/\sum_k (1/V_k)}. The weights always come from the 95\%
#' intervals, so the estimate does not change with the requested confidence
#' level. Unlike a Wald variance, \eqn{V_j} is not zero when a part has all or no
#' events, so a degenerate part cannot take all the weight.
#'
#' \strong{Confidence interval (MOVER).} At level \eqn{1-\alpha} the interval is
#' \deqn{\left[\hat\theta - \sqrt{\textstyle\sum_j w_j^2 (\hat\theta_j - L_j)^2},\ \
#'   \hat\theta + \sqrt{\textstyle\sum_j w_j^2 (U_j - \hat\theta_j)^2}\right],}
#' with each part's interval at that level, clamped to \eqn{[-1, 1]} (Zou and
#' Donner 2008). It keeps the asymmetry of the Wilson intervals, so it is not
#' \eqn{\hat\theta \pm z\,\mathrm{SE}}. This is the interval returned by
#' \code{compute_ci(procedure = edi_wald())}.
#'
#' \strong{p-value.} The Wald p-value inverts the interval: for
#' \eqn{H_0: \theta = \delta} it is the \eqn{\alpha} at which the interval's bound on
#' the side of \eqn{\delta} equals \eqn{\delta}. The test therefore rejects at level
#' \eqn{\alpha} exactly when \eqn{\delta} is outside the \eqn{1-\alpha} interval, at every
#' level. One-sided p-values are half the two-sided p-value on the side of the
#' estimate (and one minus that on the other side).
#'
#' \strong{Standard error.} \code{compute_se()} reports
#' \eqn{\sqrt{\sum_j w_j^2 V_j}}, a symmetric summary of the interval's spread; the
#' interval and the p-value do not use it.
#'
#' \code{likelihood_tier = "none"}: this is a closed-form estimator, not a fitted
#' likelihood model, so no likelihood-ratio or parametric-bootstrap methods are
#' exposed. If a design has no matched pairs or no reservoir subjects, the single
#' usable part is used alone (its own Newcombe interval). Bootstrap replicates
#' recompute the same estimator on the weighted data, with fractional counts.
#'
#' \strong{Small reservoirs.} With 50 subjects, KK designs often leave about five
#' reservoir subjects per treatment arm. The Wilson-based reservoir interval is
#' then wide, so the reservoir gets little weight.
#'
#' @references
#' Newcombe, R. G. (1998a). Interval Estimation for the Difference Between
#' Independent Proportions: Comparison of Eleven Methods. \emph{Statistics in
#' Medicine}, 17(8), 873-890.
#' \doi{10.1002/(SICI)1097-0258(19980430)17:8<873::AID-SIM779>3.0.CO;2-I}
#'
#' Newcombe, R. G. (1998b). Improved Confidence Intervals for the Difference
#' Between Binomial Proportions Based on Paired Data. \emph{Statistics in
#' Medicine}, 17(22), 2635-2650.
#'
#' Fagerland, M. W., Lydersen, S. and Laake, P. (2014). Recommended Tests and
#' Confidence Intervals for Paired Binomial Proportions. \emph{Statistics in
#' Medicine}, 33(16), 2850-2875.
#'
#' Zou, G. Y. and Donner, A. (2008). Construction of Confidence Limits About
#' Effect Measures: A General Approach. \emph{Statistics in Medicine}, 27(10),
#' 1693-1702. \doi{10.1002/sim.3095}
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 10, response_type = 'incidence')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rbinom(10, 1, 0.5))
#' inf = InferenceIncidKKNewcombeRiskDiff$new(seq_des)
#' inf$compute_estimate()
#' }
#' @eval rd_small_sample_section("InferenceIncidKKNewcombeRiskDiff")
#' @export
InferenceIncidKKNewcombeRiskDiff = define_inference_class(
	classname = "InferenceIncidKKNewcombeRiskDiff",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald",
		"KKNewcombeRiskDiffIVWC"
	),
	public = list(
	),
	private = list(
		# Pinned from InferenceRandCI (NOT InferenceRand, breaking with the
		# continuous InferenceAllKKMeanDiffIVWC template): for incidence
		# responses the RandCI version dispatches to the working Zhang exact
		# randomization test, while InferenceRand's version refuses incidence
		# outright -- the old ladder reached InferenceRandCI, so pinning
		# InferenceRand's copy would silently regress working behavior. Same
		# reasoning and verification as InferenceIncidRiskDiff's migration
		# (fix_inference_hierarchy.md, "Asymptotic (Wald) No-Likelihood
		# Migration"); all Zhang privates arrive via the composed
		# RandomizationTest/RandomizationCI components.
		compute_rand_two_sided_pval_private = InferenceRandCI$private_methods$compute_rand_two_sided_pval_private
	),
	metadata = list(likelihood_tier = "none"),
	overrides = list(
		public = c(
			"initialize",
			"compute_estimate",
			# KKCompound chain vs BayesianBootstrap/NonparametricBootstrap chain:
			# the KK-aware versions win via component ordering (the estimator
			# component's KKCompound dependency resolves last), matching the
			# InferenceAllKKMeanDiffIVWC template and old-ladder behavior.
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_rand_two_sided_pval_private",
			"approximate_bootstrap_distribution_beta_hat_T_private",
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
			"get_supported_testing_types_impl",
			"supports_likelihood_tests",
			"compute_basic_match_data",
			"compute_fast_bootstrap_distr",
			"compute_fast_randomization_distr",
			"shared",
			"compute_wald_confidence_interval_impl",
			"compute_wald_two_sided_pval_impl",
			"unified_one_sided_tests",
			"unified_one_sided_pval"
		)
	)
)
