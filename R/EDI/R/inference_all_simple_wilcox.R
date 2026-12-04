# TRUE when both arms are non-empty and each is constant (finite values), the
# case where stats::wilcox.test(conf.int = TRUE) cannot invert the rank-sum test
# (v1.0.6-TODO-23).
#
#' @keywords internal
#' @noRd
wilcox_each_arm_constant = function(yT, yC){
	yT = as.numeric(yT); yC = as.numeric(yC)
	length(yT) > 0L && length(yC) > 0L && all(is.finite(yT)) && all(is.finite(yC)) &&
		all(yT == yT[1L]) && all(yC == yC[1L])
}

# Order statistics D_(k) (1-based) of the n_T * n_C pairwise differences
# D = yT_i - yC_j, without forming D when it is large (bisection on the count
# #(D <= t), then a snap to the exact difference just above the bracket).
#
#' @keywords internal
#' @noRd
wilcox_pairwise_diff_order_stats = function(x, y, k){
	x = sort(as.numeric(x)); y = sort(as.numeric(y))
	nx = length(x); ny = length(y); N = as.numeric(nx) * ny
	k = as.numeric(k)
	if (N <= 4e6) {
		d = as.numeric(outer(x, y, "-"))
		return(sort(d, partial = sort(unique(k)))[k])
	}
	count_le = function(t) sum(ny - findInterval(x - t, y, left.open = TRUE))
	vapply(k, function(kk){
		lo = x[1L] - y[ny]; hi = x[nx] - y[1L]
		if (kk <= 1 || count_le(lo) >= kk) return(lo)
		if (kk >= N) return(hi)
		# invariant: count_le(lo) < kk <= count_le(hi), so D_(kk) is in (lo, hi]
		for (it in 1:200) {
			mid = lo + 0.5 * (hi - lo)
			if (mid <= lo || mid >= hi) break
			if (count_le(mid) >= kk) hi = mid else lo = mid
		}
		# the smallest pairwise difference strictly above lo
		j = findInterval(x - lo, y, left.open = TRUE)
		ok = j >= 1L
		min(x[ok] - y[j[ok]])
	}, numeric(1))
}

# v1.0.7-TODO-218: the rank-sum test-inversion CI computed exactly on tied data.
#
# stats::wilcox.test(conf.int = TRUE, exact = FALSE) finds each bound with
# uniroot(tol = 1e-4) on the continuity-corrected, ties-corrected z(delta). That z
# is a step function of delta that jumps only at the pairwise differences D. On
# untied data each jump is one count wide and uniroot lands within 1e-4 of it,
# which is harmless. On lattice data (ordinal, count) the jumps are huge and sit on
# the lattice, the Hodges-Lehmann estimate (the median of D) sits on a jump too, and
# the 1e-4 fuzz puts the root on either side of it: [2.1e-05, 0.99997] around an
# estimate of 0, or both bounds around the same jump and inverted
# ([4.0e-05, 1.1e-05]).
#
# Exact version: between jumps there are no cross-arm ties, so z depends on delta
# only through c(delta) = #(D > delta), with the within-arm ties correction sigma0:
# z = (c - N/2 - 0.5 sign(c - N/2)) / sigma0. The lower bound is the jump where z
# falls below z_{1-alpha/2}, the upper the jump where it reaches -z_{1-alpha/2}; both
# are order statistics D_(k) of the pairwise differences (the closure of the
# acceptance region, as in the classical Hodges-Lehmann / Moses interval, with the
# normal-approximation k). Since z >= 0 just left of the median of D and <= 0 just
# right of it, lower <= HL estimate <= upper always. On untied data this agrees
# with stats::wilcox.test to its uniroot tolerance (1e-4); the class uses it only
# when the responses have ties, so untied results are unchanged.
#
#' @keywords internal
#' @noRd
wilcox_rank_sum_step_ci = function(yT, yC, alpha = 0.05, correct = TRUE){
	x = as.numeric(yT); y = as.numeric(yC)
	x = x[is.finite(x)]; y = y[is.finite(y)]
	nx = length(x); ny = length(y); n1 = nx + ny; N = as.numeric(nx) * ny
	if (nx == 0L || ny == 0L) return(edi_na_ci(alpha))
	tx = rle(sort(x))$lengths; ty = rle(sort(y))$lengths
	sigma0 = sqrt((nx * ny / 12) * ((n1 + 1) - (sum(tx^3 - tx) + sum(ty^3 - ty)) / (n1 * (n1 - 1))))
	if (!is.finite(sigma0) || sigma0 <= 0) return(edi_na_ci(alpha))
	zq = stats::qnorm(alpha / 2, lower.tail = FALSE)
	cc = if (correct) 0.5 else 0
	# largest count c with z(c) < zq, and largest count c with z(c) <= -zq
	t_hi = ceiling(N / 2 + cc + zq * sigma0) - 1
	s_lo = floor(N / 2 - cc - zq * sigma0)
	# like stats, truncate an unbounded side to the extreme pairwise difference
	k_lo = max(1, N - t_hi)
	k_hi = if (s_lo < 0) N else min(N, N - s_lo)
	wilcox_pairwise_diff_order_stats(x, y, c(k_lo, k_hi))
}

# The class's asymptotic CI: stats::wilcox.test's interval on untied responses
# (unchanged), the exact step-function inversion above when the responses are tied.
#
#' @keywords internal
#' @noRd
wilcox_ci_with_tie_fix = function(yT, yC, stats_ci, alpha = 0.05){
	stats_ci = as.numeric(stats_ci)
	if (length(stats_ci) != 2L || !all(is.finite(stats_ci))) return(stats_ci)
	pooled = c(as.numeric(yT), as.numeric(yC))
	pooled = pooled[is.finite(pooled)]
	if (anyDuplicated(pooled) == 0L) return(stats_ci)
	ci = wilcox_rank_sum_step_ci(yT, yC, alpha = alpha)
	if (length(ci) == 2L && all(is.finite(ci))) ci else stats_ci
}

#' Classed warning for the Wilcoxon CI that does not exist when each arm is
#' constant.
#' @keywords internal
#' @noRd
# When every observation in both arms is tied (after shifting yT by the null delta),
# the rank-sum statistic equals its null mean and the test cannot reject: p = 1.
# R-devel (2026-10) returns 1 here; R 4.6.2 returns NaN from 0/0 in the
# ties-corrected z. Return 1 on every R version.
wilcox_all_tied_pval = function(yT_shifted, yC, pv){
	pooled = c(yT_shifted, yC)
	if (!is.finite(pv) && length(pooled) > 0L && all(is.finite(pooled)) &&
	    isTRUE(all.equal(min(pooled), max(pooled)))) return(1)
	pv
}

warn_wilcox_ci_each_arm_constant = function(class_name = "InferenceAllSimpleWilcox"){
	warning(structure(
		class = c("edi_wilcox_ci_unavailable_warning", "warning", "condition"),
		list(
			message = paste0(
				class_name, ": each arm is constant, so every pairwise difference equals ",
				"the Hodges-Lehmann estimate and the rank-sum test cannot be inverted into a confidence ",
				"interval; returning NA (the estimate and p-value are still reported)."
			),
			call = NULL,
			reason = "wilcox_ci_each_arm_constant"
		)
	))
	invisible(NULL)
}

#' Simple Wilcoxon inference component source.
#'
#' @noRd
SimpleWilcoxSource = list(
	public = list(
		# @description Initialize simple Wilcoxon inference and prepare the
		#   rank-based treatment statistic used by
		#   \code{\link[EDI:InferenceAllSimpleWilcox]{InferenceAllSimpleWilcox}}.
		#   Rejects \code{response_type = "incidence"} (Hodges-Lehmann degenerates
		#   on binary data) and rejects censored survival data at construction; see
		#   the class-level documentation for recommended alternatives in both
		#   cases. Legal \code{response_type} values are \code{"continuous"},
		#   \code{"count"}, \code{"proportion"}, \code{"survival"} (uncensored
		#   only), and \code{"ordinal"}.
		# @param des_obj  A completed \code{DesignSeqOneByOne} object.
		# @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#   the formula from the design object is used and its pre-computed design matrix is
		#   reused. If a formula is provided, a new design matrix is constructed from the
		#   design's imputed covariates.
		# @param verbose      Whether to print progress messages. Default \code{FALSE}.
		# @param max_resample_attempts Maximum number of times a single bootstrap replicate
		#   may be redrawn when the drawn sample fails validity screening. If all attempts
		#   fail the replicate is recorded as \code{NA}, silently reducing the effective \code{B}.
		#   Must be a positive integer. Default \code{50L}.
		# @param smart_cold_start_default Flag for consistent API.
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, max_resample_attempts = 50L, smart_cold_start_default = NULL, estimate_type = "raw"){
			# DECISION-v1.1.0-TODO-5a (a'): the estimate types this class can take.
			checkmate::assert_choice(estimate_type, edi_estimate_type_choices(self))
			if (should_run_asserts()) {
				assertCount(max_resample_attempts, positive = TRUE)
			}
			if (should_run_asserts()) {
				stop_if_design_incompatible(private$design_compatibility_reason, des_obj, list(
					wilcoxon_incidence_response_unsupported = paste0(
						"Wilcoxon rank-sum inference is not implemented for incidence (binary) ",
						"responses: the Hodges-Lehmann estimator is degenerate (almost always 0) ",
						"on 0/1 data. Use InferenceAllSimpleAverageDiff or a clogit estimator instead."
					),
					wilcoxon_censored_survival_unsupported = paste0(
						"Wilcoxon rank-sum inference does not support censored survival data. ",
						"Use InferenceSurvivalGehanWilcox for censored survival outcomes."
					)
				))
			}
			res_type = des_obj$get_response_type()
			super$initialize(des_obj = des_obj, verbose = verbose, harden = TRUE, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default, estimate_type = estimate_type)
			private$max_resample_attempts = max_resample_attempts
		},
		# @description Returns the \strong{Hodges-Lehmann} estimate of location
		#   shift: the median of all pairwise treatment-minus-control differences
		#   \eqn{y_{T,i} - y_{C,j}} (via \code{wilcox_hl_point_estimate_cpp()}), the
		#   standard point estimate associated with the Wilcoxon rank-sum test.
		#   Robust to outliers and does not assume normality or equal variances.
		# @param estimate_only If TRUE, skip variance component calculations.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		# @description Wilcoxon rank-sum test two-sided p-value testing
		#   \eqn{H_0: \beta_T = \code{delta}} (via \code{stats::wilcox.test(yT, yC -
		#   delta, exact = FALSE)$p.value}, the normal approximation with
		#   continuity correction) — a genuine rank-based test, \strong{not} a
		#   Wald test built from the Hodges-Lehmann estimate and its standard
		#   error, despite living alongside \code{$compute_asymp_confidence_interval()}
		#   in this class's "asymptotic" method family. For \code{delta != 0}, the
		#   control arm's values are shifted by \code{delta} before testing, so the
		#   test checks whether \eqn{y_T} and \eqn{y_C + \code{delta}} come from
		#   the same distribution.
		# @param delta Null treatment effect. Default 0.
		compute_asymp_two_sided_pval = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			edi_warn_cluster_independence_once(self, private, "wald")
			private$shared(estimate_only = FALSE)
			yT = as.numeric(private$y[private$w == 1])
			yC = as.numeric(private$y[private$w == 0])
			if (length(yT) == 0L || length(yC) == 0L) return(NA_real_)
			if (delta == 0 && !is.null(private$cached_values$wilcox_asymp_pval) && is.finite(private$cached_values$wilcox_asymp_pval)) {
				return(private$cached_values$wilcox_asymp_pval)
			}
				pv = tryCatch(
					stats::wilcox.test(yT, yC, mu = delta, exact = FALSE)$p.value,
					error = function(e) {
						if (is_edi_control_condition(e)) stop(e)
						NA_real_
					}
				)
			wilcox_all_tied_pval(yT - delta, yC, as.numeric(pv))
		},
		# @description Returns the Hodges-Lehmann confidence interval directly from
		#   \code{stats::wilcox.test(yT, yC, conf.int = TRUE, exact = FALSE,
		#   conf.level = 1 - alpha)} — the standard nonparametric interval
		#   associated with the Wilcoxon rank-sum test, based on inverting the
		#   rank-sum test statistic rather than a Wald normal-approximation
		#   interval around \code{$compute_estimate()}'s point estimate (though the
		#   two coincide asymptotically). On tied responses the bounds come from
		#   the exact step-function inversion wilcox_rank_sum_step_ci() instead
		#   (v1.0.7-TODO-218).
		# @param alpha Significance level. Default 0.05.
		compute_asymp_confidence_interval = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			edi_warn_cluster_independence_once(self, private, "wald")
			private$shared(estimate_only = FALSE)
			ci = private$cached_values$wilcox_conf_int
			# The cached interval is the 95% one computed in shared(); reusing it for any other
			# alpha silently returned a 95% interval whatever level was requested.
			if (isTRUE(all.equal(as.numeric(alpha), 0.05)) && !is.null(ci) && length(ci) == 2L && all(is.finite(ci))) return(edi_name_ci(as.numeric(ci), alpha))
			yT = as.numeric(private$y[private$w == 1])
			yC = as.numeric(private$y[private$w == 0])
			if (length(yT) == 0L || length(yC) == 0L) return(edi_na_ci(alpha))
			# v1.0.6-TODO-23: no test-inversion interval exists when each arm is constant
			# (see shared()); say so instead of handing back a silent NA.
			if (wilcox_each_arm_constant(yT, yC)) {
				warn_wilcox_ci_each_arm_constant(class(self)[1L])
				return(edi_na_ci(alpha))
			}
			mod = tryCatch(
				stats::wilcox.test(yT, yC, conf.int = TRUE, exact = FALSE, conf.level = 1 - alpha),
				error = function(e) {
					if (is_edi_control_condition(e)) stop(e)
					NULL
				}
			)
			if (is.null(mod)) return(edi_na_ci(alpha))
			# v1.0.7-TODO-218: exact step-function inversion on tied responses.
			edi_name_ci(wilcox_ci_with_tie_fix(yT, yC, mod$conf.int, alpha = alpha), alpha)
		},
		# @description Delegates to the genuine rank-based
		#   \code{$compute_asymp_two_sided_pval()} rather than the generic
		#   Wald-component z/t formula.
		#
		#   Fixed 2026-09-06: this class did not override
		#   \code{compute_wald_two_sided_pval}, so it fell through to the
		#   composed \code{Wald} component's generic
		#   \code{(estimate - delta) / se} formula built from
		#   \code{compute_estimate()} (the Hodges-Lehmann median-of-pairwise-
		#   differences) and \code{get_standard_error()}. On heavily tied,
		#   small-integer count/ordinal data the Hodges-Lehmann estimate lands
		#   on exactly 0 far more often than a continuous estimator would, so
		#   the Wald statistic came out exactly \code{0/se = 0} regardless of
		#   \code{se}, forcing \code{p = 1} deterministically (observed:
		#   pinned at 1 in ~75-98% of runs). The rank-based
		#   \code{compute_asymp_two_sided_pval()} does not have this failure
		#   mode.
		# @param delta Null treatment effect. Default 0.
		compute_wald_two_sided_pval = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_two_sided_pval")
			self$compute_asymp_two_sided_pval(delta = delta)
		},
		# @description Delegates to the genuine rank-based
		#   \code{$compute_asymp_confidence_interval()} rather than the
		#   generic Wald normal-approximation interval, for the same reason
		#   as \code{compute_wald_two_sided_pval} above.
		#
		#   Fixed 2026-09-06: the generic Wald component's normal-approximation
		#   interval is built from \code{get_standard_error()}, which this
		#   class derives by back-solving \code{se = (ci[2]-ci[1]) /
		#   (2*1.96)} from \code{stats::wilcox.test()}'s own asymptotic CI
		#   width. Under heavy ties, that root search can converge to a
		#   numerically near-zero-width interval as a search artifact, not a
		#   real sampling-uncertainty statement; that spurious near-zero SE
		#   then produced a near-\code{[0,0]} Wald interval (observed in
		#   over 1,200 rows of comprehensive-results data). The rank-based
		#   \code{compute_asymp_confidence_interval()} inverts the rank-sum
		#   test directly and does not go through this derived SE at all.
		# @param alpha Significance level. Default 0.05.
		compute_wald_confidence_interval = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_confidence_interval")
			self$compute_asymp_confidence_interval(alpha = alpha)
		},
		# @description Reports the jackknife point-estimate as explicitly
		#   non-estimable for this Hodges-Lehmann estimator, rather than computing
		#   a leave-one-out jackknife: the median-of-pairwise-differences
		#   functional is not smooth enough for the delete-1 jackknife's
		#   linear-approximation machinery to be reliable. This method exists
		#   purely to record that unavailability (via
		#   \code{private$cache_nonestimable_estimate()}) rather than silently
		#   returning a misleading number; see
		#   \code{\link[EDI:InferenceJackknife]{InferenceJackknife}} for the shared
		#   jackknife contract this method participates in.
		# @param unit Deletion unit. Default \code{"auto"}.
		compute_jackknife_estimate = function(unit = "auto"){
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Reports the jackknife bias-correction estimate as
		#   non-estimable for this simple Wilcoxon estimator, for the same reason
		#   as \code{$compute_jackknife_estimate()} (the Hodges-Lehmann functional
		#   is not smooth enough for the delete-1 jackknife); see
		#   \code{\link[EDI:InferenceJackknife]{InferenceJackknife}} for the shared
		#   jackknife contract.
		# @param unit Deletion unit. Default \code{"auto"}.
		compute_jackknife_bias_estimate = function(unit = "auto"){
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Reports the jackknife standard error as non-estimable for
		#   this simple Wilcoxon estimator, for the same reason as
		#   \code{$compute_jackknife_estimate()}; see
		#   \code{\link[EDI:InferenceJackknife]{InferenceJackknife}} for the shared
		#   jackknife contract.
		# @param unit Deletion unit. Default \code{"auto"}.
		compute_jackknife_std_error = function(unit = "auto"){
			edi_estimate_type_gate(self, private, "other", "compute_jackknife_std_error")
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Reports the jackknife-Wald p-value as non-estimable here,
		#   for the same reason as \code{$compute_jackknife_estimate()}; see
		#   \code{\link[EDI:InferenceJackknife]{InferenceJackknife}}.
		# @param delta Null treatment-effect value. Default 0.
		# @param unit Deletion unit. Default \code{"auto"}.
		compute_jackknife_wald_two_sided_pval = function(delta = 0, unit = "auto"){
			edi_estimate_type_gate(self, private, "other", "compute_jackknife_wald_two_sided_pval")
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Reports the jackknife-Wald confidence interval as
		#   non-estimable here, for the same reason as
		#   \code{$compute_jackknife_estimate()}; see
		#   \code{\link[EDI:InferenceJackknife]{InferenceJackknife}}.
		# @param alpha Significance level. Default 0.05.
		# @param unit Deletion unit. Default \code{"auto"}.
		compute_jackknife_wald_confidence_interval = function(alpha = 0.05, unit = "auto"){
			edi_estimate_type_gate(self, private, "other", "compute_jackknife_wald_confidence_interval")
			edi_stop_unsupported_procedure(self, "jackknife")
		}
	),
	private = list(
		# v1.1.0-TODO-299 (unified_procedure_api.md §4b, DECISION-v1.1.0-TODO-299a): one-sided p-values and the
		# test statistic for the unified verbs (protocol: unified_api_family_exact_jackknife.R). Positive statistic
		# <=> estimate above delta.
		unified_one_sided_tests = function() "wald",
		unified_one_sided_pval = function(test, delta, alternative){
			edi_warn_cluster_independence_once(self, private, "wald")
			private$shared(estimate_only = FALSE)
			yT = as.numeric(private$y[private$w == 1])
			yC = as.numeric(private$y[private$w == 0])
			if (length(yT) == 0L || length(yC) == 0L) return(list(value = NA_real_, statistic = NULL))
			# compute_asymp_two_sided_pval()'s rank-sum test (normal approximation with continuity and tie
			# corrections), in the requested tail: "greater" = yT shifted above yC + delta.
			mod = tryCatch(stats::wilcox.test(yT, yC, mu = delta, exact = FALSE, alternative = alternative),
				error = function(e) {
					if (is_edi_control_condition(e)) stop(e)
					NULL
				})
			pv = if (is.null(mod)) NA_real_ else as.numeric(mod$p.value)
			W = if (is.null(mod)) NA_real_ else as.numeric(mod$statistic)
			list(value = wilcox_all_tied_pval(yT - delta, yC, pv),
				statistic = list(statistic = W, df = NA_real_, name = "W", null_mean = length(yT) * length(yC) / 2))
		},
		# Discovery-time counterpart of the two initialize()-time stop()s above
		# (incidence response, censored survival) -- self/private-free so it's
		# safe to call unbound against a candidate des_obj before construction,
		# same "safe invoke without construction" contract as
		# supports_interval_or_left_censored_data()/requires_blocking_design().
		# See infer_inference_design_compatibility_reason_fn() in
		# inference_class_registry.R.
		design_compatibility_reason = function(des_obj){
			if (isTRUE(des_obj$get_response_type() == "incidence")) {
				return("wilcoxon_incidence_response_unsupported")
			}
			if (isTRUE(des_obj$any_censoring())) {
				return("wilcoxon_censored_survival_unsupported")
			}
			NA_character_
		},
		supports_bayesian_bootstrap = function() FALSE,
		# Self/private-free literal, same "safe invoke without construction"
		# contract as `design_compatibility_reason()` just above -- see
		# `inference_all_abstract_jackknife.R`'s `jackknife_always_
		# nonestimable()` default (`FALSE`) for why this override exists:
		# every jackknife method on this class unconditionally reports
		# non-estimable regardless of data (the Hodges-Lehmann functional
		# isn't smooth enough for the delete-1 jackknife), so `run_all_
		# inference()` can skip generating that doomed task entirely.
		jackknife_always_nonestimable = function() TRUE,
		compute_fast_rand_bootstrap_distr = function(y0_full, rand_bootstrap_draws, delta, transform_responses, zero_one_logit_clamp = .Machine$double.eps){
			transform_code = private$rand_bootstrap_transform_code(transform_responses)
			if (is.null(transform_code)) return(NULL)
			mats = private$rand_bootstrap_draw_matrices(rand_bootstrap_draws)
			if (is.null(mats)) return(NULL)
			compute_wilcox_hl_rand_bootstrap_parallel_cpp(
				as.numeric(y0_full), mats$i_mat, mats$w_mat, as.numeric(delta),
				transform_code, as.numeric(zero_one_logit_clamp), mats$noise_mat, private$n_cpp_threads(ncol(mats$w_mat))
			)
		},
		max_resample_attempts = 50L,
		hl_point_estimate = function(y_vals, w_vals, row_weights = NULL){
			if (is.null(row_weights)) {
				return(wilcox_hl_point_estimate_cpp(as.integer(w_vals), as.numeric(y_vals)))
			}
			private$check_bootstrap_replicate_deadline("Wilcox weighted HL setup")
			# Weighted implementation
			y_vals = as.numeric(y_vals)
			w_vals = as.integer(w_vals)
			row_weights = as.numeric(row_weights)
			i_t = which(w_vals == 1L & is.finite(y_vals) & is.finite(row_weights) & row_weights > 0)
			i_c = which(w_vals == 0L & is.finite(y_vals) & is.finite(row_weights) & row_weights > 0)
			if (length(i_t) == 0L || length(i_c) == 0L) return(NA_real_)
			diffs = as.numeric(outer(y_vals[i_t], y_vals[i_c], "-"))
			private$check_bootstrap_replicate_deadline("Wilcox weighted HL differences")
			wdiff = as.numeric(outer(row_weights[i_t], row_weights[i_c], "*"))
			private$check_bootstrap_replicate_deadline("Wilcox weighted HL weights")
			ok = is.finite(diffs) & is.finite(wdiff) & wdiff > 0
			if (!any(ok)) return(NA_real_)
			diffs = diffs[ok]
			wdiff = wdiff[ok]
			o = order(diffs)
			private$check_bootstrap_replicate_deadline("Wilcox weighted HL order")
			diffs = diffs[o]
			wdiff = wdiff[o]
			cw = cumsum(wdiff) / sum(wdiff)
			idx = which(cw >= 0.5)[1L]
			if (!is.finite(idx) || is.na(idx)) return(NA_real_)
			as.numeric(diffs[idx])
		},
		compute_fast_bootstrap_distr = function(B, ...) NULL,
		get_standard_error = function() edi_cached_value_after_shared_fit(private, "s_beta_hat_T"),
		get_degrees_of_freedom = function(){
			NA_real_
		},
		compute_fast_randomization_distr = function(y, permutations, delta, transform_responses, zero_one_logit_clamp = .Machine$double.eps) {
			w_mat = as.matrix(permutations$w_mat)
			storage.mode(w_mat) = "integer"
			res = compute_wilcox_hl_distr_parallel_cpp(
				w_mat = w_mat,
				y = as.numeric(y),
				delta = as.numeric(delta),
				transform_code = 0L,
				zero_one_logit_clamp = as.numeric(zero_one_logit_clamp),
				num_cores = private$n_cpp_threads(ncol(w_mat))
			)
			return(res)
		},
		shared = function(estimate_only = FALSE){
			# `estimate_only = TRUE` is the hot path for randomization/bootstrap
			# replicate workers (`compute_treatment_estimate_during_randomization_inference()`
			# calls this once per replicate, potentially thousands of times per
			# suite run): it must skip `stats::wilcox.test(conf.int = TRUE)`
			# entirely, since that call runs an internal `uniroot()` search over
			# the rank statistic and dominates runtime otherwise. The point
			# estimate alone is available cheaply via `hl_point_estimate()`
			# (a vectorized C++ call) independent of the CI/SE machinery below.
			if (estimate_only) {
				if (!is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
				yT = private$y[private$w == 1]
				yC = private$y[private$w == 0]
				if (length(yT) == 0L || length(yC) == 0L){
					private$cache_nonestimable_estimate("wilcox_empty_treatment_arm")
					return(invisible(NULL))
				}
				beta = private$hl_point_estimate(private$y, private$w)
				private$cached_values$beta_hat_T = if (length(beta) == 1L && is.finite(beta)) beta else NA_real_
				return(invisible(NULL))
			}
			if (!is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			yT = private$y[private$w == 1]
			yC = private$y[private$w == 0]
			if (length(yT) == 0L || length(yC) == 0L){
				private$cache_nonestimable_estimate("wilcox_empty_treatment_arm")
				return(invisible(NULL))
			}
			each_arm_constant = wilcox_each_arm_constant(yT, yC)
			mod = tryCatch(
				withCallingHandlers(
					stats::wilcox.test(yT, yC, conf.int = TRUE, exact = FALSE),
					warning = function(wn) {
						# With each arm constant, stats warns "cannot compute confidence interval
						# when all observations are tied" (twice) and then errors; the classed
						# warning from compute_asymp_confidence_interval() replaces both.
						if (each_arm_constant && grepl("all observations are tied", conditionMessage(wn), fixed = TRUE)) invokeRestart("muffleWarning")
					}
				),
				error = function(e) {
					if (is_edi_control_condition(e)) stop(e)
					NULL
				}
			)
			if (is.null(mod) && each_arm_constant){
				# v1.0.6-TODO-23: with each arm constant every pairwise difference equals
				# yT[1] - yC[1], so the Hodges-Lehmann estimate is defined and the rank-sum
				# test is still defined (ties-corrected), but the test-inversion CI is not:
				# the rank statistic only takes its extreme values off delta = yT[1] - yC[1]
				# and is all-tied at it, so the inverted interval collapses to that point.
				# Keep the estimate and p-value; report the CI (and its back-solved SE) as
				# unavailable, recorded as a procedure failure, not a nonestimable fit.
				mod = tryCatch(
					stats::wilcox.test(yT, yC, exact = FALSE),
					error = function(e) {
						if (is_edi_control_condition(e)) stop(e)
						NULL
					}
				)
				if (!is.null(mod)) {
					mod$p.value = wilcox_all_tied_pval(yT, yC, mod$p.value)
					mod$conf.int = c(NA_real_, NA_real_)
					private$cache_procedure_failure("wald", "wilcox_ci_each_arm_constant")
				}
			}
			if (is.null(mod)){
				private$cache_nonestimable_estimate("wilcox_fit_unavailable")
				return(invisible(NULL))
			}
			beta = private$hl_point_estimate(private$y, private$w)
			# v1.0.7-TODO-218: exact step-function inversion on tied responses.
			ci   = wilcox_ci_with_tie_fix(yT, yC, mod$conf.int, alpha = 0.05)
			se   = if (length(ci) == 2L) (ci[2] - ci[1]) / (2 * 1.96) else NA_real_
			private$cached_values$beta_hat_T       = if (length(beta) == 1L && is.finite(beta)) beta else NA_real_
			private$cached_values$s_beta_hat_T     = if (length(se)   == 1L && is.finite(se) && se > 0) se else NA_real_
			private$cached_values$wilcox_asymp_pval = as.numeric(mod$p.value)
			private$cached_values$wilcox_conf_int   = as.numeric(ci)

			beta_hl = private$cached_values$beta_hat_T
			private$cached_values$likelihood_test_context = list(
				X = cbind(1, private$w),
				j = 2L,
				full_fit = list(b = c(mean(private$y - beta_hl * private$w), beta_hl), vt = var(yT), vc = var(yC))
			)
		},
		supports_lik_ratio_param_bootstrap = function() FALSE,
		supports_likelihood_tests = function() FALSE,
		get_supported_testing_types_impl = function(){
			"wald"
		},
		simulate_under_lik_null = function(spec, delta, null_fit){
			simulate_gaussian_two_arm_null(spec, null_fit,
				function(y_sim, w) {
				hl_sim = private$hl_point_estimate(y_sim, w)
				c(mean(y_sim - hl_sim * w), hl_sim)
			})
		},
		get_likelihood_test_spec = function(){
			NULL
		}
	)
)

#' Simple Wilcoxon Rank-Sum (Hodges-Lehmann) Inference
#'
#' Fits a non-parametric treatment-effect estimator based on the two-sample
#' Wilcoxon rank-sum test: the point estimate is the \strong{Hodges-Lehmann}
#' location-shift estimate (the median of all pairwise treatment-minus-control
#' differences \eqn{y_{T,i} - y_{C,j}}), and both the confidence interval and
#' two-sided p-value are the standard rank-based Wilcoxon quantities from
#' \code{stats::wilcox.test()} (normal approximation with continuity correction),
#' not Wald intervals/tests built around the point estimate and a separately
#' estimated standard error. Robust to outliers and does not assume normality or
#' equal arm variances. Not supported for incidence (binary) responses (the
#' Hodges-Lehmann estimator degenerates on 0/1 data — use
#' \code{\link[EDI:InferenceAllSimpleAverageDiff]{InferenceAllSimpleAverageDiff}} or a
#' conditional-logistic estimator instead) or censored survival data (use
#' \code{\link[EDI:InferenceSurvivalGehanWilcox]{InferenceSurvivalGehanWilcox}}
#' instead). This class has no likelihood tier (\code{likelihood_tier = "none"})
#' and does not support the Bayesian bootstrap; its jackknife methods all report
#' explicit non-estimability rather than computing a (statistically unreliable)
#' delete-1 jackknife of the Hodges-Lehmann functional.
#'
#' @section Heavily tied count and ordinal data:
#' On small-integer count or ordinal data the Hodges-Lehmann estimate often
#' lands exactly on 0. The randomization and bootstrap-family p-values then use
#' the package's deterministic inclusive-tail rule, which returns exactly 1 for
#' every such draw: in a direct reproduction, every zero-estimate null draw gave
#' \code{p_rand == 1}. These p-values are therefore conservative (discrete and
#' coarse), not anti-conservative. The asymptotic and Wald p-values are the same
#' rank-sum test (\code{stats::wilcox.test(exact = FALSE)}, normal approximation
#' with continuity correction) and do not use the Hodges-Lehmann estimate, so
#' they are not degenerate: in a true-null simulation (n = 40, 600 replicates;
#' Poisson(0.5), Poisson(2) and a 3-level ordinal response, where the estimate
#' was exactly 0 in 98\%, 73\% and 99\% of replicates) their rejection rates at
#' 0.05 were 0.052, 0.042 and 0.038. The same degeneracy makes resampling-family confidence
#' intervals unreliable on such data (coverage was observed well below nominal,
#' about 48-57\% against 95\%), so prefer the rank-based interval or
#' \code{\link[EDI:InferenceAllSimpleAverageDiff]{InferenceAllSimpleAverageDiff}}
#' when the data are heavily tied. A Wilcoxon-specific randomized remedy is
#' deferred. On such data the rank-sum p-value is a step function of
#' \code{delta}, and the rank-based interval's endpoints sit on its jumps, so
#' the p-value evaluated exactly at an endpoint can be far from \code{alpha}.
#'
#' @references Hodges, J. L., and Lehmann, E. L. (1963). "Estimates of Location
#'   Based on Rank Tests." \emph{The Annals of Mathematical Statistics}, 34(2),
#'   598-611, \doi{10.1214/aoms/1177704172}, for the Hodges-Lehmann estimator;
#'   Wilcoxon, F. (1945). "Individual Comparisons by Ranking Methods."
#'   \emph{Biometrics Bulletin}, 1(6), 80-83, \doi{10.2307/3001968}, for the
#'   underlying rank-sum test.
#'
#' @examples
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 6, response_type = "continuous")
#' seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[1, 2 : 10])
#' seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[2, 2 : 10])
#' seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[3, 2 : 10])
#' seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[4, 2 : 10])
#' seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[5, 2 : 10])
#' seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[6, 2 : 10])
#' seq_des$add_all_subject_responses(c(4.71, 1.23, 4.78, 6.11, 5.95, 8.43))
#'
#' seq_des_inf = InferenceAllSimpleWilcox$new(seq_des)
#' seq_des_inf$compute_estimate()
#' @name InferenceAllSimpleWilcox
#' @eval rd_small_sample_section("InferenceAllSimpleWilcox")
#' @export
InferenceAllSimpleWilcox = define_inference_class(
	classname = "InferenceAllSimpleWilcox",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"Jackknife",
		"Wald",
		"SimpleWilcox"
	),
	public = list(
		compute_rand_two_sided_pval = InferenceRand$public_methods$compute_rand_two_sided_pval
	),
	metadata = list(likelihood_tier = "none"),
	overrides = list(
		public = c(
			"compute_rand_two_sided_pval",
			"initialize",
			"compute_estimate",
			"compute_asymp_confidence_interval",
			"compute_asymp_two_sided_pval",
			"compute_wald_two_sided_pval",
			"compute_wald_confidence_interval",
			"compute_jackknife_estimate",
			"compute_jackknife_bias_estimate",
			"compute_jackknife_std_error",
			"compute_jackknife_wald_two_sided_pval",
			"compute_jackknife_wald_confidence_interval"
		),
		private = c(
			"compute_fast_rand_bootstrap_distr",
			"jackknife_always_nonestimable",
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
			"get_standard_error",
			"get_degrees_of_freedom",
			"compute_fast_bootstrap_distr",
			"compute_fast_randomization_distr",
			"shared",
			"supports_lik_ratio_param_bootstrap",
			"supports_likelihood_tests",
			"get_supported_testing_types_impl",
			"simulate_under_lik_null",
			"get_likelihood_test_spec"
		)
	)
)

#' @R6method InferenceAllSimpleWilcox$initialize
#' @template simple-wilcox-initialize
#' @template return-new
NULL

#' @R6method InferenceAllSimpleWilcox$compute_estimate
#' @template simple-wilcox-compute-estimate
#' @return The Hodges-Lehmann estimate of the location shift, the median of all
#'   treatment-minus-control pairwise differences, as a numeric scalar on the response scale.
#'   \code{NA_real_} when an arm is empty or the estimate is not finite. The value is cached on the
#'   object for the other inference methods.
NULL

#' @R6method InferenceAllSimpleWilcox$compute_asymp_two_sided_pval
#' @template simple-wilcox-asymp-two-sided-pval
#' @return A numeric scalar two-sided Wilcoxon rank-sum p-value in \eqn{[0, 1]} for
#'   \eqn{H_0: \beta_T = \code{delta}}, or \code{NA_real_} when an arm is empty or the test cannot be
#'   computed.
NULL

#' @R6method InferenceAllSimpleWilcox$compute_asymp_confidence_interval
#' @template simple-wilcox-asymp-confidence-interval
#' @return A numeric vector of length 2, the lower and upper bounds of the
#'   \eqn{1 - \alpha} Hodges-Lehmann interval, named by percentile (\code{"2.5\%"} and \code{"97.5\%"} at \code{alpha = 0.05}), on the response scale. Both bounds are \code{NA_real_}
#'   when an arm is empty, when each arm is constant (a classed warning is signalled), or when
#'   \code{stats::wilcox.test()} fails.
NULL

#' @R6method InferenceAllSimpleWilcox$compute_wald_two_sided_pval
#' @template simple-wilcox-wald-two-sided-pval
#' @return The same numeric scalar as \code{compute_asymp_two_sided_pval()}: the rank-sum
#'   p-value in \eqn{[0, 1]}, or \code{NA_real_} when it cannot be computed.
NULL

#' @R6method InferenceAllSimpleWilcox$compute_wald_confidence_interval
#' @template simple-wilcox-wald-confidence-interval
#' @return The same named length-2 numeric vector as \code{compute_asymp_confidence_interval()}:
#'   the lower and upper bounds, both \code{NA_real_} when the interval cannot be computed.
NULL

#' @R6method InferenceAllSimpleWilcox$compute_jackknife_estimate
#' @template simple-wilcox-jackknife-estimate
#' @return Does not return: this class never supports the jackknife (declared in the
#'   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
NULL

#' @R6method InferenceAllSimpleWilcox$compute_jackknife_bias_estimate
#' @template simple-wilcox-jackknife-bias-estimate
#' @return Does not return: this class never supports the jackknife (declared in the
#'   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
NULL

#' @R6method InferenceAllSimpleWilcox$compute_jackknife_std_error
#' @template simple-wilcox-jackknife-std-error
#' @return Does not return: this class never supports the jackknife (declared in the
#'   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
NULL

#' @R6method InferenceAllSimpleWilcox$compute_jackknife_wald_two_sided_pval
#' @template simple-wilcox-jackknife-wald-two-sided-pval
#' @return Does not return: this class never supports the jackknife (declared in the
#'   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
NULL

#' @R6method InferenceAllSimpleWilcox$compute_jackknife_wald_confidence_interval
#' @template simple-wilcox-jackknife-wald-confidence-interval
#' @return Does not return: this class never supports the jackknife (declared in the
#'   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
NULL
