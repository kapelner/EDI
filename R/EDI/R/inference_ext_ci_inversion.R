#' Extension for Likelihood-Test Confidence-Interval Inversion
#'
#' A Pattern-1 file-split extension (plain list with \code{$public} and
#' \code{$private} slots), spliced into exactly one class
#' (\code{InferenceAsympLik}) -- not a reusable mixin. Bundles
#' \code{InferenceAsympLik}'s three CI-inversion engines --
#' \code{invert_test_pval_confidence_interval()} (score / lik-ratio / Bartlett
#' pval inversion via root-finding on a supplied \code{pval_fn}),
#' \code{invert_gradient_ci_bisection()} (gradient-test CI via the same
#' root-finding machinery), and \code{invert_lik_ratio_ci_newton()} (likelihood-ratio CI via
#' the dedicated Newton-Raphson C++ inverter). All three seed from the Wald CI,
#' invert a per-testing-type p-value function, and then validate/clamp the
#' result against the same fallback-to-Wald-or-give-up policy -- that shared
#' policy was previously copy-pasted three times (differing only in the
#' nonestimable-reason string) and now lives once, in
#' \code{finalize_inverted_ci()}.
#'
#' Splice into \code{InferenceAsympLik} (the only host) via
#' \code{private = c(InferenceExtCIInversion$private, list(...))}.
#' All 13 direct \code{InferenceAsympLik} subclasses (and everything below
#' them) get these through ordinary R6 private-environment inheritance.
#'
#' @keywords internal
#' @noRd
InferenceExtCIInversion = list(
	public = list(),
	private = list(
		# Shared "accept, fall back to Wald, or give up" policy for an inverted CI.
		# `ci_vals` is the raw two-element (possibly empty/non-finite) root-finder
		# output; `wald_ci` is the already-computed Wald CI used as a fallback when
		# the inverted CI is missing, out of order, doesn't bracket `est`, or is
		# absurdly wide. `unavailable_reason` is the nonestimable-SE reason cached
		# when neither the inverted CI nor the Wald fallback is usable.
		finalize_inverted_ci = function(ci_vals, alpha, est, wald_ci, unavailable_reason, testing_type = NULL, procedure = edi_lik_test_procedure(testing_type)){
			ci = if (length(ci_vals) == 2L) sort(as.numeric(ci_vals[1:2]), na.last = TRUE) else edi_na_ci(alpha)
			names(ci) = edi_ci_names(alpha)
			# An exact ci[1] == ci[2] is the root-finder's "test rejects at its own
			# estimate" sentinel (e.g. pval_invert_ci_cpp's p(est) < alpha short
			# circuit), not a genuine zero-width CI -- a real bisection/Newton result
			# converges to within `tol` of the true bound but is not exactly equal to
			# `est`. Route it through the same fallback-to-Wald-or-give-up policy as
			# any other unusable inversion instead of reporting a confident point
			# estimate as a "confidence interval".
			# Tolerance, not exact equality: both Newton/bisection ends can converge onto the
			# estimate to within ~1e-4..1e-6 without being bit-identical (observed on flat
			# likelihoods, e.g. stereotype logit), which is the same "test rejects at its own
			# estimate" failure. A real LR interval is comparable in width to the Wald one, so
			# a width below 0.1% of it (or of the estimate's scale, absent a Wald width) is not
			# a genuine interval.
			wald_width = if (length(wald_ci) >= 2L && all(is.finite(wald_ci[1:2]))) abs(diff(as.numeric(wald_ci[1:2]))) else NA_real_
			width_floor = if (is.finite(wald_width) && wald_width > 0) 1e-3 * wald_width else sqrt(.Machine$double.eps) * max(1, abs(est))
			max_abs = edi_likelihood_ci_abs_cap(private)
			degenerate = length(ci) == 2L && all(is.finite(ci[1:2])) && (ci[2L] - ci[1L]) <= width_floor
			bad_reason = if (length(ci) < 2L || !all(is.finite(ci[1:2]))) {
				"the root search returned no finite bounds"
			} else if (degenerate) {
				"the root search returned a zero-width interval (the test rejects at its own estimate)"
			} else if (ci[1L] > est || ci[2L] < est) {
				"the inverted interval does not contain the estimate"
			} else if (any(abs(ci[1:2]) > max_abs)) {
				"the inverted interval is implausibly wide"
			} else NULL
			if (!is.null(bad_reason)) {
				fallback = sort(as.numeric(wald_ci[1:2]), na.last = TRUE)
				# DECISION-v1.0.7-TODO-7a (b): a class may withhold the Wald fallback (InferenceIncidLogBinomial's LR
				# interval at a boundary MLE, where its Wald interval is NA itself); the hook records the reason and
				# warns, and the interval is NA.
				withhold = !is.null(testing_type) && is.function(private$inverted_ci_wald_fallback_withheld) &&
					isTRUE(private$inverted_ci_wald_fallback_withheld(testing_type, bad_reason))
				if (withhold) {
					ci = edi_na_ci(alpha)
				} else if (length(fallback) >= 2L && all(is.finite(fallback)) && fallback[1L] <= est && fallback[2L] >= est && all(abs(fallback[1:2]) <= max_abs)) {
					ci = fallback
					# TODO-115: the Wald interval is returned under a likelihood label; say so.
					if (!is.null(testing_type)) edi_warn_ci_wald_fallback_once(self, private, testing_type, bad_reason)
				} else {
					# 2026-10-22 (TODO-116): a failed inversion is a failure of the
					# likelihood test, not of the primary fit -- record it under
					# procedure_failure_reason[[testing_type]] and keep the Wald state
					# (falls back to cache_nonestimable_se when Wald itself is invalid).
					edi_record_procedure_failure(self, private, unavailable_reason, stage = "se", procedure = procedure)
					# DECISION-v1.0.7-TODO-234 (a): the NA interval warns on every call (v1.0.7-TODO-230:
					# InferenceSurvivalKKStratCoxPHOneLik's score / LR / gradient intervals were NA with no warning).
					edi_warn_procedure_na(self, private,
						procedure = paste0(testing_type %||% "likelihood-test", " confidence interval"),
						reason = unavailable_reason,
						detail = paste0("Inverting the test did not give a usable interval (", bad_reason,
							"), and the Wald interval cannot stand in for it."))
					ci = edi_na_ci(alpha)
				}
				names(ci) = edi_ci_names(alpha)
			}
			ci
		},
		# `failure_testing_type` (TODO-116, 2026-10-22): the likelihood test a caller
		# actually asked for when it falls back here with the configured (possibly
		# "wald") testing_type -- the gradient / LR inverters on a NULL spec or a
		# non-finite full log-likelihood. It only changes how a failure is RECORDED
		# (reason + procedure_failure_reason owner), never the p-value function
		# inverted or when a Wald-fallback warning is issued.
		invert_test_pval_confidence_interval = function(alpha, testing_type = edi_call_testing_type(private), bartlett_B = NULL, failure_testing_type = NULL){
			edi_invert_test_pval_confidence_interval(self, private, alpha, testing_type, bartlett_B, failure_testing_type)
		},

		invert_gradient_ci_bisection = function(alpha){
			edi_warn_cluster_independence_once(self, private, "likelihood")
			spec = private$get_likelihood_test_spec()
			if (is.null(spec)) return(private$invert_test_pval_confidence_interval(alpha, failure_testing_type = "gradient"))

			est = self$compute_estimate()
			if (!is.finite(est)) return(edi_na_ci(alpha))

			j = as.integer(spec$j)
			if (length(j) != 1L || !is.finite(j) || j < 1L) return(edi_na_ci(alpha))

			se = private$get_standard_error()
			step = if (is.finite(se) && se > 0) se else max(abs(est), 1)
			step = max(step, 1e-4)
			wald_ci = private$compute_wald_confidence_interval_impl(alpha)
			lower_seed = if (length(wald_ci) >= 1L && is.finite(wald_ci[[1L]])) wald_ci[[1L]] else est - step
			upper_seed = if (length(wald_ci) >= 2L && is.finite(wald_ci[[2L]])) wald_ci[[2L]] else est + step

			pval_fn = function(delta){
				private$get_memoized_likelihood_test_pval(
					delta = delta,
					testing_type = "gradient",
					spec = spec,
					warm_cache_key = "gradient_ci"
				)
			}

			p_est = tryCatch(pval_fn(est), error = function(e) { edi_note_lik_test_failure(private, "gradient", e); NA_real_ })
			if (!is.finite(p_est)) {
				edi_warn_lik_test_unavailable_once(self, private, "gradient", est)
				edi_record_procedure_failure(self, private, "gradient_test_unavailable", stage = "se") # TODO-116 (2026-10-22)
				return(edi_na_ci(alpha))
			}
			# p_est < alpha (test rejects at its own estimate) is left to
			# pval_invert_ci_cpp's own short circuit, which returns the [est, est]
			# sentinel; finalize_inverted_ci() below recognizes that sentinel and
			# falls back to the Wald CI or non-estimable instead of reporting a
			# zero-width "confidence interval".

			p_cross_tol = edi_ci_inversion_crossing_tol("gradient", alpha) # DECISION-v1.1.0-TODO-311h
			max_bracket = edi_ci_inversion_max_bracket(private, step)
			ci_vals = tryCatch(
				edi_ci_inversion_cold_check(private,
					pval_invert_ci_cpp(
						pval_fn    = pval_fn,
						est        = est,
						alpha      = alpha,
						step       = step,
						lower_seed = lower_seed,
						upper_seed = upper_seed,
						p_cross_tol = p_cross_tol,
						max_bracket = max_bracket
					),
					pval_fn = pval_fn, testing_type = "gradient", est = est, alpha = alpha, step = step,
					p_cross_tol = p_cross_tol, max_bracket = max_bracket), # DECISION-v1.1.0-TODO-17w
				error = function(e) {
					edi_note_lik_test_failure(private, "gradient", paste0("CI root search failed: ", conditionMessage(e)), overwrite = FALSE)
					edi_record_procedure_failure(self, private, "gradient_ci_inversion_failed", stage = "se") # TODO-116 (2026-10-22)
					numeric(0)
				}
			)
			private$finalize_inverted_ci(ci_vals, alpha, est, wald_ci, "gradient_confidence_interval_unavailable", testing_type = "gradient")
		},

		invert_lik_ratio_ci_newton = function(alpha){
			edi_warn_cluster_independence_once(self, private, "likelihood")
			spec = private$get_likelihood_test_spec()
			if (identical(private$cached_values$nonestimable_reason, "ordinal_cumulative_separation")) {
				edi_warn_procedure_na(self, private, "likelihood-ratio confidence interval", "ordinal_cumulative_separation",
					detail = "The interval inversion requires a finite maximum-likelihood estimate.")
				return(edi_na_ci(alpha))
			}
			if (is.null(spec)) return(private$invert_test_pval_confidence_interval(alpha, failure_testing_type = "lik_ratio"))
			# v1.1.0-TODO-174: the robust LR rescales the statistic by a variance
			# ratio that moves with delta, so the Newton search on the raw
			# log-likelihood below does not invert it; invert its p-value instead.
			if (identical(edi_call_likelihood_test_variance(private), "robust")) {
				return(private$invert_test_pval_confidence_interval(alpha, testing_type = "lik_ratio"))
			}

			est = self$compute_estimate()
			if (!is.finite(est)) return(edi_na_ci(alpha))

			full_eval =tryCatch(private$get_memoized_likelihood_test_eval(
				delta = est,
				testing_type = "lik_ratio",
				spec = spec,
				warm_cache_key = "lik_ratio_ci",
				include_null_fit = FALSE,
				include_full_negloglik = TRUE
			), error = function(e) list(full_negloglik = NA_real_))
			full_negloglik = full_eval$full_negloglik %||% NA_real_
			if (!is.finite(full_negloglik)) return(private$invert_test_pval_confidence_interval(alpha, failure_testing_type = "lik_ratio"))

			se = private$get_standard_error()
			step = if (is.finite(se) && se > 0) se else max(abs(est), 1)
			step = max(step, 1e-4)
			wald_ci = private$compute_wald_confidence_interval_impl(alpha)
			lower_seed = if (length(wald_ci) >= 1L && is.finite(wald_ci[[1L]])) wald_ci[[1L]] else est - step
			upper_seed = if (length(wald_ci) >= 2L && is.finite(wald_ci[[2L]])) wald_ci[[2L]] else est + step

			j = as.integer(spec$j)
				fit_null_fn = function(delta){
					eval = tryCatch(
						private$get_memoized_likelihood_test_eval(
							delta = delta,
							testing_type = "lik_ratio",
							spec = spec,
							warm_cache_key = "lik_ratio_ci",
							include_score = FALSE,
							include_full_negloglik = FALSE,
							include_null_negloglik = FALSE
						),
						error = function(e) NULL
					)
					if (is.null(eval) || isTRUE(eval$invalid) || is.null(eval$null_fit)) return(NULL)
					eval$null_fit
				}
				neg_loglik_fn = function(fit){
					delta_fit = attr(fit, "edi_likelihood_test_delta", exact = TRUE)
					eval = if (is.finite(delta_fit %||% NA_real_)) {
						tryCatch(
							private$get_memoized_likelihood_test_eval(
								delta = delta_fit,
								testing_type = "lik_ratio",
								spec = spec,
								warm_cache_key = "lik_ratio_ci",
								include_score = FALSE,
								include_full_negloglik = FALSE,
								include_null_negloglik = TRUE
							),
							error = function(e) NULL
						)
					} else NULL
					if (!is.null(eval) && is.finite(eval$null_negloglik %||% NA_real_)) return(eval$null_negloglik)
					tryCatch(spec$neg_loglik(fit), error = function(e) NA_real_)
				}
				score_fn = function(fit){
					delta_fit = attr(fit, "edi_likelihood_test_delta", exact = TRUE)
					eval = if (is.finite(delta_fit %||% NA_real_)) {
						tryCatch(
							private$get_memoized_likelihood_test_eval(
								delta = delta_fit,
								testing_type = "lik_ratio",
								spec = spec,
								warm_cache_key = "lik_ratio_ci",
								include_score = TRUE,
								include_full_negloglik = FALSE,
								include_null_negloglik = FALSE
							),
							error = function(e) NULL
						)
					} else NULL
					if (!is.null(eval) && !is.null(eval$score)) return(eval$score)
					tryCatch(spec$score(fit), error = function(e) NULL)
				}

			ci_vals = tryCatch(lrt_ci_nr_cpp(
				fit_null_fn    = fit_null_fn,
				neg_loglik_fn  = neg_loglik_fn,
				score_fn       = score_fn,
				est            = est,
				full_negloglik = full_negloglik,
				alpha          = alpha,
				step           = step,
				lower_seed     = lower_seed,
				upper_seed     = upper_seed,
				j              = j,
				p_cross_tol    = edi_ci_inversion_crossing_tol("lik_ratio", alpha) # DECISION-v1.1.0-TODO-311h
			), error = function(e) { edi_note_lik_test_failure(private, "lik_ratio", paste0("CI Newton inversion failed: ", conditionMessage(e)), overwrite = FALSE); numeric(0) })

			private$finalize_inverted_ci(ci_vals, alpha, est, wald_ci, "lik_ratio_confidence_interval_unavailable", testing_type = "lik_ratio")
		}
	)
)

# v1.1.0-TODO-174: the robust (sandwich) score / LR / gradient statistics are
# bounded in delta (the null-fit sandwich variance grows as the null moves away
# from the estimate), so on some small samples a robust test never rejects on
# one side. The default 60-doubling bracket search then refits the null model at
# absurd deltas for about a minute before the Wald fallback. Under
# set_likelihood_test_variance("robust") the search stops once it passes
# likelihood_ci_max_abs (the cap the LR Newton search uses); otherwise the
# historical 60 doublings are unchanged.
# DECISION-v1.1.0-TODO-311h (owner addendum 2026-12-13): the crossing tolerance pval_invert_ci_cpp() and
# lrt_ci_nr_cpp() apply to a collapsed bracket (|p - alpha| at the returned bound). A deterministic p-value (score, gradient,
# likelihood ratio, exact Bartlett, or the Wald p-value of a class without a likelihood spec) gets `deterministic`.
# With the bisection stopping at a bracket width of 1e-6 in delta, a smooth p would sit within |dp/d delta| * 1e-6 of
# alpha, but the p-values are computed from warm-started null refits, and the refits' path dependence moves p at a
# fixed delta by up to ~5e-4 (measured 2026-12-13 on the golden fixtures: InferencePropBetaRegr /
# InferencePropZeroOneInflatedBetaRegr score CI ends 0.05044 vs 0.04997 within 1e-6 of each other, likewise
# InferencePropKKGLMM, InferenceCountHurdleNegBin, InferenceCountNegBin LR); 1e-3 is twice that, while the jumps this
# check exists for (a failed or wandering refit) are 1e-2 or more (identity-binomial 0.05 -> 5e-7, log-binomial
# 0.05 -> 0.001, zero-inflated NB 0.05 -> 0.01). A tighter value (1e-4, the LR kernel's LRT_CI_TOL_P_ACCEPT for a
# non-collapsed bound) turned those real roots into Wald fallbacks. A Monte Carlo p-value (the registry's
# EDI_UNIFIED_BARTLETT_MC_TESTS: approximate / Monte Carlo Bartlett) jitters by ~0.01 at alpha = 0.05 and its
# crossings sit on such steps, so it gets the band `monte_carlo_rel` * alpha.
EDI_CI_INVERSION_CROSSING_TOL = list(deterministic = 1e-3, monte_carlo_rel = 0.5)

# The absolute crossing tolerance for inverting `testing_type` at level `alpha` (see EDI_CI_INVERSION_CROSSING_TOL).
edi_ci_inversion_crossing_tol = function(testing_type, alpha) {
	is_mc = length(testing_type) == 1L && !is.na(testing_type) && testing_type %in% EDI_UNIFIED_BARTLETT_MC_TESTS
	if (is_mc) EDI_CI_INVERSION_CROSSING_TOL$monte_carlo_rel * alpha else EDI_CI_INVERSION_CROSSING_TOL$deterministic
}

# DECISION-v1.1.0-TODO-17w (owner 2026-12-14, option (c)): the p-values a CI inversion evaluates come from warm-started
# null refits, each started from the previous delta's fit. On a flat likelihood ridge a refit started far away can land
# on the wrong solution and report p ~ alpha where the true p is not (InferenceCountZeroInflatedNegBin gradient CI:
# warm p ~ 0.05 at -0.7173, cold p 0.040, true root -0.6967), and the root search accepts it. Each returned bound is
# therefore re-checked with one cold refit (no warm start, not read from or left in the memo).

# p at `delta` from a cold null refit: warm starts off, and the memoized entry for (testing_type, delta) moved aside
# for the call and restored afterwards, so neither the memo nor the warm-start chain is read or changed.
edi_cold_lik_test_pval = function(private, pval_fn, testing_type, delta) {
	old_ws = private$null_fit_warm_start_enabled
	saved = private$get_likelihood_test_eval_entry(testing_type, delta)
	private$set_likelihood_test_eval_entry(testing_type, delta, NULL)
	on.exit({
		private$null_fit_warm_start_enabled = old_ws
		private$set_likelihood_test_eval_entry(testing_type, delta, saved)
	}, add = TRUE)
	private$null_fit_warm_start_enabled = FALSE
	p = tryCatch(as.numeric(pval_fn(delta))[1L], error = function(e) NA_real_)
	if (length(p) == 1L) p else NA_real_
}

# Accept each finite bound of `ci_vals` whose cold p is within p_cross_tol of alpha (one extra refit per bound). A
# bound that fails is searched again on its side with cold p-values only (pval_invert_ci_cpp() with the other side
# disabled, starting from the bound itself when its cold p is at or below alpha); that search's own crossing check
# then accepts the new bound or returns NA. A cold refit that fails outright (NA p) cannot judge the bound, so the bound
# is kept. Monte Carlo p-values (approximate Bartlett) are not re-checked: one cold evaluation is a full bootstrap and
# their crossing band already absorbs jitter of this size.
edi_ci_inversion_cold_check = function(private, ci_vals, pval_fn, testing_type, est, alpha, step, p_cross_tol, max_bracket) {
	if (length(ci_vals) != 2L || testing_type %in% EDI_UNIFIED_BARTLETT_MC_TESTS) return(ci_vals)
	ci = as.numeric(ci_vals)
	if (all(is.finite(ci)) && ci[1L] == ci[2L]) return(ci_vals) # the "rejects at its own estimate" sentinel
	cold = function(d) edi_cold_lik_test_pval(private, pval_fn, testing_type, d)
	for (k in 1:2) {
		bound = ci[k]
		if (!is.finite(bound)) next
		p_bound = cold(bound)
		if (!is.finite(p_bound) || abs(p_bound - alpha) <= p_cross_tol) next
		direction = if (k == 1L) -1 else 1
		p_est = tryCatch(as.numeric(pval_fn(est))[1L], error = function(e) NA_real_) # memoized
		side_fn = function(d) {
			if (identical(d, est)) return(p_est)
			if ((d - est) * direction <= 0) return(NA_real_) # the other side is not searched again
			if (identical(d, bound)) return(p_bound)
			cold(d)
		}
		seed = if (p_bound <= alpha) bound else NA_real_
		redo = tryCatch(as.numeric(pval_invert_ci_cpp(side_fn, est = est, alpha = alpha, step = step,
			lower_seed = if (k == 1L) seed else NA_real_, upper_seed = if (k == 2L) seed else NA_real_,
			p_cross_tol = p_cross_tol, max_bracket = max_bracket)), error = function(e) c(NA_real_, NA_real_))
		ci[k] = if (length(redo) == 2L) redo[k] else NA_real_
	}
	ci
}

edi_likelihood_ci_abs_cap = function(private) {
	cap = private$likelihood_ci_max_abs %||% 10
	if (!identical(private$des_obj_priv_int$response_type, "continuous")) return(cap)
	# Continuous treatment effects are measured in the outcome's units.
	outcome_sd = edi_sd(private$y, na.rm = TRUE)
	if (is.finite(outcome_sd) && outcome_sd > 1) cap * outcome_sd else cap
}

edi_ci_inversion_max_bracket = function(private, step) {
	if (!identical(edi_call_likelihood_test_variance(private), "robust")) return(60L)
	cap = edi_likelihood_ci_abs_cap(private)
	if (!is.finite(cap) || !is.finite(step) || step <= 0 || cap <= step) return(1L)
	as.integer(ceiling(log2(cap / step)) + 1L)
}

# The body of InferenceExtCIInversion's private invert_test_pval_confidence_interval(), as a function so a class that
# overrides that method (InferenceSurvivalCoxPHRegr adds a precondition) can still run the shared inversion
# without reading another generator's private methods (banned by test-static-cleanup-guardrails.R).
edi_invert_test_pval_confidence_interval = function(self, private, alpha, testing_type = edi_call_testing_type(private), bartlett_B = NULL, failure_testing_type = NULL){
		edi_warn_cluster_independence_once(self, private, "likelihood")
		est = self$compute_estimate()
		if (!is.finite(est)) return(edi_na_ci(alpha))

		se = private$get_standard_error()
		step = if (is.finite(se) && se > 0) se else max(abs(est), 1)
		step = max(step, 1e-4)
		wald_ci = private$compute_wald_confidence_interval_impl(alpha)
		lower_seed = if (length(wald_ci) >= 1L && is.finite(wald_ci[[1L]])) wald_ci[[1L]] else NA_real_
		upper_seed = if (length(wald_ci) >= 2L && is.finite(wald_ci[[2L]])) wald_ci[[2L]] else NA_real_

		testing_type = private$normalize_testing_type(testing_type)
		testing_type_for_note = testing_type
		spec = private$get_likelihood_test_spec()
		# v1.1.0-TODO-299: the test names come from the asymptotic family's schema.
		pval_fn = if (!is.null(spec) && testing_type %in% c(EDI_LIKELIHOOD_SIGNED_ROOT_TESTING_TYPES, EDI_LIKELIHOOD_BARTLETT_TESTING_TYPES)) {
			function(delta) {
				private$get_memoized_likelihood_test_pval(
					delta = delta,
					testing_type = testing_type,
					spec = spec,
					warm_cache_key = if (identical(testing_type, "score")) {
						"likelihood_test:score"
					} else {
						paste0(testing_type, "_ci")
					},
					bartlett_B = bartlett_B
				)
			}
		} else {
			# TODO-115: no likelihood specification -> Wald p-values are inverted under a
			# likelihood label (the returned CI is Wald-based). Keep the value, say so.
			if (is.null(spec) && !identical(testing_type, "wald")) {
				edi_warn_ci_wald_fallback_once(self, private, testing_type, "get_likelihood_test_spec() returned NULL (the model fit exposes no likelihood specification), so Wald p-values were inverted")
			}
			function(delta) private$compute_asymp_two_sided_pval_private(delta)
		}

		# A likelihood-backed CI cannot be inverted when the test is unavailable
		# at the fitted estimate.  In particular, some Cox score paths expose
		# an explicit non-estimable standard error and otherwise pass NA values
		# into the C++ root search, which may return an empty endpoint vector.
		p_est = tryCatch(pval_fn(est), error = function(e) { edi_note_lik_test_failure(private, testing_type_for_note, e); NA_real_ })
		if (!is.finite(p_est)) {
			if (!identical(testing_type, "wald")) edi_warn_lik_test_unavailable_once(self, private, testing_type, est)
			failure_type = if (identical(testing_type, "wald") && !is.null(edi_lik_test_procedure(failure_testing_type))) failure_testing_type else testing_type
			edi_record_procedure_failure(self, private, paste0(failure_type, "_test_unavailable"), stage = "se") # TODO-116 (2026-10-22)
			return(edi_na_ci(alpha))
		}

		# DECISION-v1.1.0-TODO-311h: tight for a deterministic p-value, a band for a Monte Carlo one; the Wald
		# p-value inverted without a likelihood spec is deterministic
		p_cross_tol = edi_ci_inversion_crossing_tol(if (is.null(spec)) "wald" else testing_type, alpha)
		max_bracket = edi_ci_inversion_max_bracket(private, step)
		ci_vals = pval_invert_ci_cpp(
			pval_fn    = pval_fn,
			est        = est,
			alpha      = alpha,
			step       = step,
			lower_seed = lower_seed,
			upper_seed = upper_seed,
			p_cross_tol = p_cross_tol,
			max_bracket = max_bracket
		)
		# DECISION-v1.1.0-TODO-17w: re-check each bound with a cold null refit (likelihood-backed p-values only; a Wald
		# p-value has no refit)
		if (!is.null(spec) && testing_type %in% c(EDI_LIKELIHOOD_SIGNED_ROOT_TESTING_TYPES, EDI_LIKELIHOOD_BARTLETT_TESTING_TYPES)) {
			ci_vals = edi_ci_inversion_cold_check(private, ci_vals, pval_fn = pval_fn, testing_type = testing_type, est = est,
				alpha = alpha, step = step, p_cross_tol = p_cross_tol, max_bracket = max_bracket)
		}

		private$finalize_inverted_ci(ci_vals, alpha, est, wald_ci, "test_inversion_confidence_interval_unavailable", testing_type = testing_type_for_note,
			procedure = edi_lik_test_procedure(testing_type) %||% edi_lik_test_procedure(failure_testing_type))
}
