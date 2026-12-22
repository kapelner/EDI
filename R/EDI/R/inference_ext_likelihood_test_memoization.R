#' Extension for Memoized Likelihood-Test Evaluation
#'
#' A Pattern-1 file-split extension (plain list with code{$public} and
#' code{$private} slots), spliced into exactly one class
#' (\code{InferenceAsympLik}) -- not a reusable mixin. Provides warm
#' constrained fits, per-null cached likelihood-test components, and score,
#' gradient, likelihood-ratio, and Bartlett p-values. Requires
#' code{get_likelihood_test_spec()}, likelihood-test cache helpers from
#' code{Inference}, code{get_score_test_information_matrix()}, and the
#' testing-type capability hooks used by the Bartlett paths, all provided by
#' the host class.
#'
#' Splice into \code{InferenceAsympLik} with
#' code{private = c(InferenceExtLikelihoodTestMemoization$private, list(...))}.
#'
#' @keywords internal
#' @noRd
InferenceExtLikelihoodTestMemoization = list(
	public = list(),
	private = list(
		make_warm_fit_null_wrapper = function(spec, cache_key){
			last_start = NULL
			last_delta = NULL
			fit_null_formals = tryCatch(names(formals(spec$fit_null)), error = function(e) character())
			accepts_start = "start" %in% fit_null_formals
			function(delta){
				warm_enabled = isTRUE(private$null_fit_warm_start_enabled)
				cache_state = if (warm_enabled) private$get_likelihood_null_warm_state(cache_key) else NULL
				start = if (warm_enabled) last_start else NULL
				if (warm_enabled && is.null(start) && !is.null(cache_state)) start = cache_state$start
				# TODO-177 (2026-11-07): an empty / non-finite start is dropped, a
				# failed warm-started refit is retried from start = NULL (as a
				# fresh object), and a failed refit (NULL / converged = FALSE)
				# never overwrites the stored start.
				fit = edi_fit_null_with_warm_retry(private, spec, cache_key, delta, start, accepts_start)
				extract_start = spec$extract_start %||% function(fit_obj) {
					fit_obj[["params"]] %||% fit_obj[["b"]] %||% {
						co = fit_obj[["coefficients"]]
						if (is.numeric(co)) as.numeric(co) else NULL
					}
				}
				last_delta <<- delta
				if (warm_enabled && accepts_start && edi_null_refit_usable(fit)) {
					last_start_val = tryCatch(extract_start(fit), error = function(e) NULL)
					if (!edi_warm_start_usable(last_start_val)) last_start_val = NULL
					last_start <<- last_start_val
					private$set_likelihood_null_warm_state(cache_key, delta = delta, start = last_start_val)
				}
				fit
			}
		},

		get_memoized_likelihood_test_eval = function(delta, testing_type, spec = NULL, warm_cache_key = NULL, include_null_fit = TRUE, include_score = FALSE, include_information = FALSE, include_full_negloglik = FALSE, include_null_negloglik = FALSE){
			if (is.null(spec)) {
				spec = private$get_likelihood_test_spec()
			}
			if (is.null(spec)) {
				stop(class(self)[1], " does not expose a likelihood-test specification.", call. = FALSE)
			}

			if (is.null(warm_cache_key)) warm_cache_key = paste0("likelihood_test:", testing_type)
			delta = private$normalize_likelihood_test_delta(delta)
			entry = private$get_likelihood_test_eval_entry(testing_type, delta)
			if (is.null(entry)) {
				entry = list(
					delta = delta,
					testing_type = testing_type
				)
			}

			j = as.integer(spec$j)
			if (length(j) != 1L || !is.finite(j) || j < 1L) {
				entry$invalid = TRUE
				private$set_likelihood_test_eval_entry(testing_type, delta, entry)
				return(entry)
			}
			entry$j = j

			if (isTRUE(include_null_fit) && is.null(entry$null_fit)) {
				fit_null = private$make_warm_fit_null_wrapper(spec, cache_key = warm_cache_key)
				null_fit = tryCatch(fit_null(delta), error = function(e) { edi_note_lik_test_failure(private, testing_type, e); NULL })
				null_params = if (!is.null(null_fit)) {
					null_fit[["params"]] %||% null_fit[["b"]] %||% {
						co = null_fit[["coefficients"]]
						if (is.numeric(co)) as.numeric(co) else NULL
					}
				} else NULL
				if (is.null(null_fit) || is.null(null_params) || length(null_params) < j || !is.finite(null_params[j])) {
					edi_note_lik_test_failure(private, testing_type, paste0("the null-restricted refit at delta = ", format(delta), " failed or returned no usable fit"), overwrite = FALSE)
					entry$invalid = TRUE
					private$set_likelihood_test_eval_entry(testing_type, delta, entry)
					return(entry)
				}
				attr(null_fit, "edi_likelihood_test_delta") = delta
				attr(null_fit, "edi_likelihood_test_testing_type") = testing_type
				entry$null_fit = null_fit
				entry$null_params = as.numeric(null_params)
				entry$invalid = FALSE
			}
			if (isTRUE(include_null_fit) && !is.null(warm_cache_key) && !is.null(entry$null_params)) {
				cache_state = private$get_likelihood_null_warm_state(warm_cache_key)
				# TODO-177: never seed the warm start from a failed refit.
				if ((is.null(cache_state) || is.null(cache_state$start)) &&
						edi_null_refit_usable(entry$null_fit) && edi_warm_start_usable(as.numeric(entry$null_params))) {
					private$set_likelihood_null_warm_state(warm_cache_key, delta = delta, start = as.numeric(entry$null_params))
				}
			}

			if (isTRUE(include_score) && !is.null(entry$null_fit) && is.null(entry$score)) {
				entry$score = tryCatch(spec$score(entry$null_fit), error = function(e) { edi_note_lik_test_failure(private, testing_type, paste0("score evaluation failed: ", conditionMessage(e))); NULL })
			}

			if (isTRUE(include_information) && !is.null(entry$null_fit) && is.null(entry$information)) {
				entry$information = tryCatch(private$get_score_test_information_matrix(spec, entry$null_fit), error = function(e) { edi_note_lik_test_failure(private, testing_type, paste0("information-matrix evaluation failed: ", conditionMessage(e))); NULL })
			}

			if (isTRUE(include_full_negloglik) && is.null(entry$full_negloglik)) {
				entry$full_negloglik = tryCatch(spec$neg_loglik(spec$full_fit), error = function(e) { edi_note_lik_test_failure(private, testing_type, paste0("full-model log-likelihood failed: ", conditionMessage(e))); NA_real_ })
			}

			if (isTRUE(include_null_negloglik) && !is.null(entry$null_fit) && is.null(entry$null_negloglik)) {
				entry$null_negloglik = tryCatch(spec$neg_loglik(entry$null_fit), error = function(e) { edi_note_lik_test_failure(private, testing_type, paste0("null-model log-likelihood failed: ", conditionMessage(e))); NA_real_ })
			}

			private$set_likelihood_test_eval_entry(testing_type, delta, entry)
			entry
		},

		get_memoized_likelihood_test_pval = function(delta, testing_type, spec = NULL, warm_cache_key = NULL, bartlett_B = NULL, robust_na_fallback = FALSE){
			if (is.null(spec)) {
				spec = private$get_likelihood_test_spec()
			}
			if (is.null(spec)) {
				stop(class(self)[1], " does not expose a likelihood-test specification.", call. = FALSE)
			}

			# v1.1.0-TODO-299: the test names come from the asymptotic family's schema (unified_api_family_wald_asymp.R).
			bartlett_types = EDI_LIKELIHOOD_BARTLETT_TESTING_TYPES
			# v1.1.0-TODO-174: set_likelihood_test_variance("robust") recalibrates
			# score / gradient / LR by the sandwich variance at the null fit, so
			# those need the information matrix too.
			robust = identical(edi_call_likelihood_test_variance(private), "robust") &&
				testing_type %in% EDI_LIKELIHOOD_SIGNED_ROOT_TESTING_TYPES
			need_score = testing_type %in% c("score", "gradient")
			need_information = identical(testing_type, "score") || robust
			need_full_negloglik = testing_type %in% c("lik_ratio", bartlett_types)
			need_null_negloglik = testing_type %in% c("lik_ratio", bartlett_types)
			entry = private$get_memoized_likelihood_test_eval(
				delta = delta,
				testing_type = testing_type,
				spec = spec,
				warm_cache_key = warm_cache_key,
				include_score = need_score,
				include_information = need_information,
				include_full_negloglik = need_full_negloglik,
				include_null_negloglik = need_null_negloglik
			)
			if (isTRUE(entry$invalid) || !is.finite(entry$j)) return(NA_real_)

			is_bartlett_approx = identical(testing_type, "lik_ratio_bartlett_approx")
			bartlett_B_resolved = if (is_bartlett_approx) as.integer(bartlett_B %||% 99L) else NA_integer_
			# A model-based p-value that stood in for an unavailable robust one (below) is reused only by a p-value call,
			# never by a CI inversion, which must not mix the two variances across deltas.
			if (!is.null(entry$p_value) && is.finite(entry$p_value) && (isTRUE(robust_na_fallback) || !isTRUE(entry$robust_fallback))) {
				if (!is_bartlett_approx || identical(entry$bartlett_B, bartlett_B_resolved)) {
					if (isTRUE(entry$robust_fallback)) edi_note_lik_variance_fallback(private, testing_type, entry$robust_fallback_reason)
					return(entry$p_value)
				}
			}

			j = entry$j
			p_value = NA_real_
			# v1.1.0-TODO-299 (plan §4b): the chi-square statistic and its signed root (positive <=> the
			# estimate lies above delta), kept in the entry for one-sided p-values and test_statistic().
			statistic = NA_real_
			signed_root = NA_real_
			robust_fallback = FALSE
			if (robust) {
				rob = edi_robust_likelihood_test_statistic(self, private, spec, entry, delta, testing_type)
				statistic = rob$statistic
				signed_root = rob$signed_root
				p_value = if (is.finite(statistic)) stats::pchisq(statistic, df = 1, lower.tail = FALSE) else NA_real_
				# v1.1.0-TODO-294 plan TODO-25 (DECISION-v1.1.0-TODO-294d / 174b): a robust p-value that is NA (a
				# degenerate small-sample fit: singular information, a nil sandwich variance) falls back to the
				# model-based one, with the reason recorded (likelihood_test_variance_fallback, reported by the result's
				# diagnostics), never silently. P-value calls only (robust_na_fallback); a CI inversion keeps NA.
				if (!is.finite(p_value) && isTRUE(robust_na_fallback)) {
					robust_fallback = TRUE
					robust = FALSE
					entry$robust_fallback_reason = unname(private$cached_values$likelihood_test_failure_reason[testing_type]) %||% NA_character_
					if (is.na(entry$robust_fallback_reason)) entry$robust_fallback_reason =
						"the robust (sandwich) variance of the tested coefficient was not available at the null-restricted fit"
					edi_note_lik_variance_fallback(private, testing_type, entry$robust_fallback_reason)
					if (testing_type == "score" && is.null(entry$score)) entry$score = tryCatch(spec$score(entry$null_fit), error = function(e) NULL)
				}
			}
			if (robust) {
			} else if (testing_type == "score") {
				if (is.null(entry$score) || is.null(entry$information)) return(NA_real_)
				res = score_test_from_score_information_cpp(as.numeric(entry$score), as.matrix(entry$information), j)
				p_value = as.numeric(res$p_value %||% res)
				statistic = as.numeric(res$statistic %||% NA_real_)[1L]
				# The signed score U_j / sqrt(I_eff): U is the log-likelihood gradient at the null fit, so it
				# points from delta towards the estimate.
				signed_root = edi_signed_root(statistic, as.numeric(res$score %||% NA_real_)[1L])
				if (!is.finite(p_value)) {
					# Ridge-regularized fallback (2026-09-07): the C++ score
					# test requires the nuisance-parameter Schur complement
					# to be strictly positive and returns NA otherwise. See
					# score_test_with_ridge_fallback()'s own comment
					# (inference_ext_information_matrix.R) for why this
					# happens routinely for KKGLMM-family null refits and
					# why regularizing here is safe: this branch is reached
					# only after the primary computation already failed.
					p_value = private$score_test_with_ridge_fallback(entry$score, entry$information, j)
					statistic = if (is.finite(p_value)) stats::qchisq(p_value, df = 1, lower.tail = FALSE) else NA_real_
					signed_root = edi_signed_root(statistic, as.numeric(entry$score)[j])
				}
			} else if (testing_type == "gradient") {
				est = self$compute_estimate()
				if (is.null(entry$score) || !is.finite(est)) return(NA_real_)
				res = gradient_test_from_restricted_score_cpp(as.numeric(entry$score), est, delta, j)
				p_value = as.numeric(res$p_value %||% res)
				statistic = as.numeric(res$statistic %||% NA_real_)[1L]
				signed_root = edi_signed_root(statistic, est - delta)
			} else if (testing_type == "lik_ratio") {
				f_nll = entry$full_negloglik
				n_nll = entry$null_negloglik
				if (is.null(f_nll) || !length(f_nll) || is.null(n_nll) || !length(n_nll)) return(NA_real_)
				if (!is.finite(f_nll) || !is.finite(n_nll)) return(NA_real_)
				res = likelihood_ratio_test_from_negloglik_cpp(f_nll, n_nll, df = 1L)
				p_value = as.numeric(res$p_value %||% res)
				statistic = as.numeric(res$statistic %||% NA_real_)[1L]
				# r = sign(beta_hat - delta) sqrt(LR), the sign from the unrestricted fit's tested coefficient.
				signed_root = edi_signed_root(statistic, edi_likelihood_spec_estimate(spec, j, self) - delta)
			} else if (is_bartlett_approx || testing_type == "lik_ratio_bartlett_exact") {
				supported = if (is_bartlett_approx) private$supports_bartlett_likelihood_ratio_approx() else
					private$supports_bartlett_likelihood_ratio_exact()
				if (!isTRUE(supported)) return(NA_real_)
				f_nll = entry$full_negloglik
				n_nll = entry$null_negloglik
				if (is.null(f_nll) || !length(f_nll) || is.null(n_nll) || !length(n_nll)) return(NA_real_)
				if (!is.finite(f_nll) || !is.finite(n_nll)) return(NA_real_)
				factor = tryCatch(
					if (is_bartlett_approx) {
						private$get_bartlett_factor_approx(spec = spec, delta = delta, full_fit = spec$full_fit, null_fit = entry$null_fit, B = bartlett_B_resolved)
					} else {
						private$get_bartlett_factor_exact(spec = spec, delta = delta, full_fit = spec$full_fit, null_fit = entry$null_fit)
					},
					error = function(e) { edi_note_lik_test_failure(private, testing_type, paste0("Bartlett factor failed: ", conditionMessage(e))); NULL }
				)
				if (is.null(factor) || length(factor) != 1L || !is.finite(factor) || factor <= 0) return(NA_real_)
				res = likelihood_ratio_test_from_negloglik_cpp(f_nll, n_nll, df = 1L)
				statistic = as.numeric(res$statistic %||% NA_real_)
				if (!is.finite(statistic)) return(NA_real_)
				statistic = statistic / factor
				p_value = as.numeric(stats::pchisq(statistic, df = 1, lower.tail = FALSE))
				# No signed root: a Bartlett factor corrects the chi-square mean, not the signed root's bias
				# (plan §4b), so one-sided p-values are refused for these tests.
			} else {
				stop("Unsupported testing_type: ", testing_type, call. = FALSE)
			}

			entry$p_value = p_value
			entry$statistic = statistic
			entry$signed_root = signed_root
			entry$robust_fallback = robust_fallback
			if (is_bartlett_approx) entry$bartlett_B = bartlett_B_resolved
			private$set_likelihood_test_eval_entry(testing_type, delta, entry)
			p_value
		},

		# v1.1.0-TODO-174: the misspecification-robust score / gradient / LR
		# p-value at `delta` (set_likelihood_test_variance("robust")). With A the
		# information at the null fit, B the summed outer products of the spec's
		# per-subject score contributions times its HC1-type robust_meat_scale(),
		# a = row j of A^{-1} and V = a' B a (the sandwich variance of the tested
		# coefficient): score = (a' U)^2 / V (the generalized score test of Kent
		# 1982 and Boos 1992; a' U = U_j / Schur complement when the nuisance
		# score is 0), and LR and gradient are multiplied by A^{-1}_jj / V (the
		# scalar case of Kent's 1982 adjusted LR). All three are chi-square(1)
		# whether or not the model is correctly specified, as long as the
		# estimating equations are unbiased.
		compute_robust_likelihood_test_pval = function(spec, entry, delta, testing_type){
			statistic = edi_robust_likelihood_test_statistic(self, private, spec, entry, delta, testing_type)$statistic
			if (!is.finite(statistic)) return(NA_real_)
			stats::pchisq(statistic, df = 1, lower.tail = FALSE)
		},

		compute_likelihood_test_two_sided_pval = function(delta, testing_type, bartlett_B = NULL){
			edi_warn_cluster_independence_once(self, private, "likelihood")
			spec = private$get_likelihood_test_spec()
			if (is.null(spec)) {
				edi_warn_lik_test_unavailable_once(self, private, testing_type, delta, reason = "get_likelihood_test_spec() returned NULL (the model fit exposes no likelihood specification)")
				if (!isTRUE(self$is_nonestimable())) {
					edi_record_procedure_failure(self, private, "likelihood_test_spec_unavailable", stage = "estimate", procedure = edi_lik_test_procedure(testing_type)) # TODO-116 (2026-10-22): spec missing with a valid Wald fit is a lik-test failure
				}
				return(NA_real_)
			}
			p_value = private$get_memoized_likelihood_test_pval(
				delta = delta,
				testing_type = testing_type,
				spec = spec,
				warm_cache_key = paste0("likelihood_test:", testing_type),
				bartlett_B = bartlett_B,
				robust_na_fallback = TRUE
			)
			if (!is.finite(p_value)) edi_warn_lik_test_unavailable_once(self, private, testing_type, delta)
			if (!is.finite(p_value) && !isTRUE(self$is_nonestimable("estimate"))) {
				edi_record_procedure_failure(self, private, paste0(testing_type, "_test_unavailable"), stage = "se") # TODO-116 (2026-10-22): keeps the Wald state
			}
			p_value
		}
	)
)

# v1.1.0-TODO-174: the robust (sandwich) recalibration of a likelihood test of
# coefficient j, from the score U, the information A and the n x p per-subject
# score contributions S, all at the null-restricted fit. Returns
# list(score_statistic = (a' U)^2 / V, variance_ratio = A^{-1}_jj / V), with a =
# row j of A^{-1} and V = meat_scale * a' S' S a; NULL when A is singular, the
# dimensions disagree or V is not positive. See
# compute_robust_likelihood_test_pval().
# DECISION-v1.1.0-TODO-325f: the numerical work (the solve, which refuses A exactly where base
# solve() would, a, V, and the singular-information fallback that drops decoupled parameters,
# with the comment on why that drop is the exact limit, DECISION-v1.1.0-TODO-325) is in
# edi_robust_likelihood_adjustment_cpp() (src/robust_likelihood_adjustment.cpp); this wrapper
# only validates the inputs.
edi_robust_likelihood_adjustment = function(score, information, contributions, j, meat_scale = 1) {
	A = as.matrix(information)
	S = as.matrix(contributions)
	U = as.numeric(score)
	k = nrow(A)
	j = as.integer(j)
	if (ncol(A) != k || ncol(S) != k || length(U) != k || length(j) != 1L || !is.finite(j) || j < 1L || j > k) return(NULL)
	if (any(!is.finite(A)) || any(!is.finite(S)) || any(!is.finite(U))) return(NULL)
	if (length(meat_scale) != 1L || !is.finite(meat_scale) || meat_scale <= 0) return(NULL)
	storage.mode(A) = "double"
	storage.mode(S) = "double"
	edi_robust_likelihood_adjustment_cpp(U, A, S, j, as.numeric(meat_scale))
}

# v1.1.0-TODO-299 (plan §4b): the signed root sign(direction) * sqrt(statistic) of a chi-square(1)
# statistic; positive when the estimate lies above the null value. NA when either is unavailable.
edi_signed_root = function(statistic, direction) {
	statistic = as.numeric(statistic)[1L]
	direction = as.numeric(direction)[1L]
	if (length(statistic) != 1L || !is.finite(statistic) || statistic < 0 || length(direction) != 1L || is.na(direction)) return(NA_real_)
	sign(direction) * sqrt(statistic)
}

# The unrestricted fit's tested coefficient (params[j]) of a likelihood-test spec, else the class
# estimate: the sign of the signed likelihood-ratio root.
edi_likelihood_spec_estimate = function(spec, j, self) {
	est = edi_likelihood_fit_param(spec$full_fit, j)
	if (is.finite(est)) return(est)
	est = tryCatch(as.numeric(self$compute_estimate())[1L], error = function(e) NA_real_)
	if (length(est) == 1L) est else NA_real_
}

# Parameter j of a likelihood fit (params, b or coefficients, as the null refits are read), NA when absent.
edi_likelihood_fit_param = function(fit, j) {
	j = suppressWarnings(as.integer(j)[1L])
	if (!is.list(fit) || length(j) != 1L || is.na(j) || j < 1L) return(NA_real_)
	params = fit[["params"]] %||% fit[["b"]] %||% {
		co = fit[["coefficients"]]
		if (is.numeric(co)) as.numeric(co) else NULL
	}
	if (is.numeric(params) && length(params) >= j && is.finite(params[j])) as.numeric(params[j]) else NA_real_
}

# v1.1.0-TODO-294 plan TODO-25: record that the robust `testing_type` p-value fell back to the model-based one,
# and why (read by edi_unified_lik_variance_diagnostics()).
edi_note_lik_variance_fallback = function(private, testing_type, reason) {
	try({
		cur = private$cached_values$likelihood_test_variance_fallback %||% character()
		cur[as.character(testing_type)[1L]] = as.character(reason)[1L]
		private$cached_values$likelihood_test_variance_fallback = cur
	}, silent = TRUE)
	invisible(NULL)
}

# v1.1.0-TODO-294 plan TODO-25: the per-unit score contributions a likelihood-test spec offers at a fit, as an
# n x k matrix in the spec's own parameter order (the order of spec$score(fit)): spec$score_contributions(fit)
# (v1.1.0-TODO-174), else the `scores` of spec$sandwich_parts(fit) (the ordinal C++ exports, plan TODO-18). NULL
# when the spec has neither or the parts say they are unavailable.
edi_spec_has_score_contributions = function(spec) {
	is.function(spec$score_contributions) || is.function(spec$sandwich_parts) || is.function(spec$robust_cluster_parts)
}
edi_spec_score_contributions = function(spec, fit) {
	S = if (is.function(spec$score_contributions)) spec$score_contributions(fit) else if (is.function(spec$sandwich_parts)) {
		sp = spec$sandwich_parts(fit)
		if (is.null(sp) || isFALSE(sp$available)) NULL else sp$scores
	}
	if (is.null(S)) return(NULL)
	S = as.matrix(S)
	if (!is.numeric(S)) return(NULL)
	S
}
# The HC1-type meat scale n / (n - k) of an n x k score-contribution matrix (rows that are all zero, e.g. the
# zero counts of a hurdle count part, carry no information and are not counted); NA when n <= k.
edi_robust_likelihood_default_meat_scale = function(S) {
	n = sum(rowSums(abs(S)) > 0)
	k = ncol(S)
	if (n > k) n / (n - k) else NA_real_
}

# v1.1.0-TODO-25: the robust likelihood tests of the random-effects classes take their per-cluster scores from the
# class's Wald cluster-sandwich parts at the null fit (spec$robust_cluster_parts(fit), the class's wald_cluster_parts()
# at that fit's parameters, as edi_wald_random_effect_parts() / edi_wald_lmm_gls_parts() lay them out), so the two
# share every rule: which parameters the sandwich keeps (the variance-component row the exports drop,
# DECISION-v1.1.0-TODO-294am pending) and CR1's G / (G - 1) (n - 1) / (n - k) with n the score rows of the layout
# (DECISION-v1.1.0-TODO-294aq pending). The scale is read off hc_meat_cpp()'s CR1 meat over its CR0a meat on the same
# rows, so a later ruling changes the Wald CR1 and the robust tests together. Returns list(S = the G x k cluster score
# sums over the k = `k` spec parameters (zero outside the kept ones), idx = the kept parameters, meat_scale); NULL when
# the parts are unavailable (the robust p-value is then NA and falls back to the model-based one with a reason).
edi_robust_cluster_pieces = function(parts, k) {
	if (is.null(parts) || !is.null(parts$na_reason)) return(NULL)
	sp = parts$sandwich_parts
	if (is.null(sp) || is.null(sp$scores) || is.null(parts$cluster_ids)) return(NULL)
	S = as.matrix(sp$scores)
	idx = as.integer(sp$param_idx %||% seq_len(ncol(S)))
	ids = parts$cluster_ids
	if (length(ids) != nrow(S) || ncol(S) != length(idx) || anyNA(idx) || any(idx < 1L | idx > k) || any(!is.finite(S))) return(NULL)
	kb = length(idx)
	meat = function(type) hc_meat_cpp(S, NULL, NULL, diag(kb), type, cluster_ids = ids, warn = FALSE)$meat
	m0 = meat("CR0a")
	m1 = meat("CR1")
	den = sum(m0 * m0)
	if (!(is.finite(den) && den > 0)) return(NULL)
	U = rowsum(S, as.character(ids), reorder = FALSE)
	S_full = matrix(0, nrow(U), k)
	S_full[, idx] = U
	list(S = S_full, idx = idx, meat_scale = sum(m1 * m0) / den)
}

# v1.1.0-TODO-299: the robust statistic and its signed root, list(statistic, signed_root)
# (NA when unavailable). The signed root of the generalized score test is a'U / sqrt(V); LR and
# gradient take sign(beta_hat - delta).
edi_robust_likelihood_test_statistic = function(self, private, spec, entry, delta, testing_type){
	na = list(statistic = NA_real_, signed_root = NA_real_)
	if (!edi_spec_has_score_contributions(spec) || is.null(entry$null_fit) || is.null(entry$information)) return(na)
	# spec$robust_parameter_block (optional): the parameters whose information
	# block holds the tested one when the information is block-diagonal (the
	# hurdle count part); restricting to it keeps a separated or singular
	# other block out of the inverse.
	adj = tryCatch({
		U = as.numeric(entry$score %||% spec$score(entry$null_fit))
		# v1.1.0-TODO-25: a random-effects spec's per-cluster scores, kept parameters and CR1 scale (edi_robust_cluster_pieces())
		cl = if (is.function(spec$robust_cluster_parts)) edi_robust_cluster_pieces(spec$robust_cluster_parts(entry$null_fit), length(U)) else NULL
		idx = as.integer(cl$idx %||% spec$robust_parameter_block %||% seq_along(U))
		A = as.matrix(entry$information)
		S = if (is.function(spec$robust_cluster_parts)) cl$S else edi_spec_score_contributions(spec, entry$null_fit)
		if (is.null(S) || nrow(S) < 1L || ncol(S) != length(U) || !(entry$j %in% idx)) NULL else
		edi_robust_likelihood_adjustment(
			score = U[idx],
			information = A[idx, idx, drop = FALSE],
			contributions = S[, idx, drop = FALSE],
			j = match(entry$j, idx),
			# v1.1.0-TODO-294 plan TODO-25: a spec without its own meat scale gets the HC1-type n / (n - k) of the
			# score rows and the parameters of the block, as the hurdle / ZIP specs (v1.1.0-TODO-174) define theirs
			meat_scale = if (!is.null(cl)) cl$meat_scale else if (is.function(spec$robust_meat_scale)) spec$robust_meat_scale(entry$null_fit) else
				edi_robust_likelihood_default_meat_scale(S[, idx, drop = FALSE])
		)},
		error = function(e) { edi_note_lik_test_failure(private, testing_type, paste0("robust variance failed: ", conditionMessage(e))); NULL }
	)
	if (is.null(adj)) return(na)
	direction = NA_real_
	statistic = if (testing_type == "score") {
		direction = adj$signed_score
		adj$score_statistic
	} else if (testing_type == "gradient") {
		est = self$compute_estimate()
		if (is.null(entry$score) || !is.finite(est)) return(na)
		direction = est - delta
		res = gradient_test_from_restricted_score_cpp(as.numeric(entry$score), est, delta, entry$j)
		as.numeric(res$statistic %||% NA_real_) * adj$variance_ratio
	} else {
		f_nll = entry$full_negloglik
		n_nll = entry$null_negloglik
		if (!length(f_nll) || !length(n_nll) || !is.finite(f_nll) || !is.finite(n_nll)) return(na)
		direction = edi_likelihood_spec_estimate(spec, entry$j, self) - delta
		res = likelihood_ratio_test_from_negloglik_cpp(f_nll, n_nll, df = 1L)
		as.numeric(res$statistic %||% NA_real_) * adj$variance_ratio
	}
	if (length(statistic) != 1L || !is.finite(statistic) || statistic < 0) return(na)
	list(statistic = statistic, signed_root = edi_signed_root(statistic, direction))
}

# v1.1.0-TODO-299 (plan §4b): the statistic, signed root and df of the likelihood test last
# computed at `delta` (NULL when that test has not run there or left no statistic).
edi_likelihood_test_statistic = function(private, delta, testing_type){
	entry = private$get_likelihood_test_eval_entry(testing_type, delta)
	if (is.null(entry) || is.null(entry$statistic) || !is.finite(entry$statistic)) return(NULL)
	list(statistic = as.numeric(entry$statistic), signed_root = as.numeric(entry$signed_root %||% NA_real_), df = 1)
}
