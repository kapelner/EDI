# Null fit when every parameter is fixed (beta_T is the only column, TODO-115):
# no optimization, b = delta. Minimal fit object for the LR/score code.
kk_clogit_fully_fixed_null_fit = function(delta){
	delta = as.numeric(delta)[1L]
	if (!is.finite(delta)) return(NULL)
	list(b = delta, params = delta, converged = TRUE, hit_iteration_cap = FALSE,
		gradient_norm = 0, fixed_all = TRUE)
}

conditional_logit_prepare_combined_design = function(private_env, KKstats) {
	m = KKstats$m
	nRT = KKstats$nRT
	nRC = KKstats$nRC
	p = ncol(as.matrix(private_env$get_X()))
	has_reservoir = nRT > 0 && nRC > 0
	X_comb = NULL
	y_comb = NULL
	j_beta_T = 2L
	split = split_kk_matched_reservoir_idx(private_env$m, private_env$n)
	m_vec = split$m_vec
	if (m > 0) {
		i_matched = split$matched_idx
		y_m = private_env$y[i_matched]
		w_m = private_env$w[i_matched]
		strata_m = m_vec[i_matched]
		X_mat = if (p > 0L) as.matrix(private_env$get_X()[i_matched, , drop = FALSE]) else matrix(numeric(0), nrow = length(y_m), ncol = 0L)
		if (has_reservoir) {
			y_r = KKstats$y_reservoir
			w_r = KKstats$w_reservoir
			X_r = if (p > 0L) as.matrix(KKstats$X_reservoir) else matrix(numeric(0), nrow = length(y_r), ncol = 0L)
			design = build_matching_combined_clogit_design_cpp(
				as.double(y_m), as.double(w_m), X_mat, as.integer(strata_m),
				as.double(y_r), as.double(w_r), X_r
			)
			X_comb = design$X_comb
			y_comb = design$y_comb
			j_beta_T = 2L
		} else {
			res = collect_discordant_pairs_cpp(
				as.double(y_m), as.double(w_m), X_mat, as.integer(strata_m)
			)
			if (res$nd > 0) {
				X_comb = if (p > 0L) cbind(res$t_diffs, res$X_diffs) else matrix(res$t_diffs, ncol = 1L)
				y_comb = res$y_01
				j_beta_T = 1L
			}
		}
	} else if (has_reservoir) {
		y_r = KKstats$y_reservoir
		w_r = KKstats$w_reservoir
		X_comb = if (p > 0L) cbind(1, w_r, as.matrix(KKstats$X_reservoir)) else cbind(1, w_r)
		y_comb = y_r
	}
	if (!is.null(X_comb)) {
		colnames(X_comb) = paste0("x", seq_len(ncol(X_comb)))
		colnames(X_comb)[j_beta_T] = "beta_T"
	}
	list(X = X_comb, y = y_comb, j_beta_T = j_beta_T, has_reservoir = has_reservoir)
}

conditional_logit_weighted_combined_estimate = function(private_env, KKstats, row_weights, estimate_only = TRUE) {
	design = conditional_logit_prepare_combined_design(private_env, KKstats)
	if (is.null(design$X)) {
		private_env$cache_nonestimable_estimate("kk_clogit_combined_weighted_no_informative_data")
		return(NA_real_)
	}
	kk_w = kk_pair_and_reservoir_bootstrap_weights(private_env, row_weights)
	# The combined design contains only discordant pairs, ordered by when
	# their second member occurs. Match weights to those rows, not all pairs.
	pair_rows = lapply(kk_w$pair_ids, function(pid) which(private_env$m == pid))
	pair_rows = Filter(function(rows) length(rows) == 2L &&
		private_env$y[rows[1L]] != private_env$y[rows[2L]], pair_rows)
	if (length(pair_rows)) pair_rows = pair_rows[order(vapply(pair_rows, max, integer(1)))]
	discordant_weights = vapply(pair_rows, function(rows) mean(row_weights[rows]), numeric(1))
	w_comb = if (isTRUE(design$has_reservoir) && KKstats$m > 0) {
		c(discordant_weights, kk_w$reservoir_weights)
	} else if (KKstats$m > 0) {
		discordant_weights
	} else {
		kk_w$reservoir_weights
	}
	ok = is.finite(w_comb) & w_comb > 0 & is.finite(design$y)
	if (!any(ok)) {
		private_env$cache_nonestimable_estimate("kk_clogit_combined_weighted_no_positive_weights")
		return(NA_real_)
	}
	X_comb = design$X[ok, , drop = FALSE]
	y_comb = design$y[ok]
	w_comb = w_comb[ok]
	weight_scale = max(w_comb)
	w_comb = w_comb / weight_scale
	mod = tryCatch(
		fast_logistic_regression_weighted_cpp(
			X = X_comb,
			y = y_comb,
			weights = w_comb,
			warm_start_beta = private_env$get_fit_warm_start_for_length("beta", ncol(X_comb)),
			warm_start_fisher_info = private_env$get_fit_warm_start_fisher(ncol(X_comb)),
			optimization_alg = private_env$optimization_alg
		),
		error = function(e) NULL
	)
	j_beta_fit = match("beta_T", colnames(X_comb))
	assessment = private_env$assess_combined_fit(
		mod,
		j_beta_fit,
		require_variance = !estimate_only
	)
	if (!isTRUE(assessment$usable)) {
		private_env$cache_nonestimable_estimate(paste0("kk_clogit_combined_weighted_", assessment$reason))
		return(NA_real_)
	}
	private_env$set_fit_warm_start(
		as.numeric(mod$b), "beta",
		fisher = mod$fisher_information %||% mod$XtWX
	)
	private_env$cached_values$s_beta_hat_T = if (estimate_only) NA_real_ else sqrt(assessment$variance) / sqrt(weight_scale)
	private_env$clear_nonestimable_state()
	as.numeric(mod$b[j_beta_fit])
}

conditional_logit_neg_loglik = function(X, y, b) {
	eta = as.numeric(X %*% as.numeric(b))
	log_denom = ifelse(eta > 0, eta + log1p(exp(-eta)), log1p(exp(eta)))
	-sum(y * eta - log_denom)
}

conditional_logit_fit_matched_pairs = function(KKstats) {
	y_m_all = KKstats$yTs_matched - KKstats$yCs_matched
	i_m_disc = which(abs(y_m_all) == 1)
	if (length(i_m_disc) == 0L) return(NULL)
	X_m = cbind(treatment = 1, KKstats$X_matched_diffs[i_m_disc, , drop = FALSE])
	y_m = (y_m_all[i_m_disc] + 1) / 2
	tryCatch(fast_logistic_regression_with_var_cpp(X_m, y_m, j = 1L), error = function(e) NULL)
}

conditional_logit_fit_reservoir = function(KKstats, X_covars) {
	y_r = KKstats$y_reservoir
	w_r = KKstats$w_reservoir
	X_r = if (is.null(X_covars) || ncol(X_covars) == 0) {
		cbind(`(Intercept)` = 1, treatment = w_r)
	} else {
		cbind(`(Intercept)` = 1, treatment = w_r, KKstats$X_reservoir)
	}
	tryCatch(fast_logistic_regression_with_var_cpp(X_r, y_r, j = 2L), error = function(e) NULL)
}

ConditionalLogitPartialLikelihoodSource = list(
	public = list(),
	private = list(
		conditional_logit_prepare_combined_design = function(KKstats) {
			conditional_logit_prepare_combined_design(private, KKstats)
		},
		conditional_logit_weighted_combined_estimate = function(KKstats, row_weights) {
			conditional_logit_weighted_combined_estimate(private, KKstats, row_weights)
		},
		conditional_logit_neg_loglik = function(X, y, b) {
			conditional_logit_neg_loglik(X, y, b)
		},
		conditional_logit_fit_matched_pairs = function(KKstats) {
			conditional_logit_fit_matched_pairs(KKstats)
		},
		conditional_logit_fit_reservoir = function(KKstats, X_covars) {
			conditional_logit_fit_reservoir(KKstats, X_covars)
		}
	)
)

#' Conditional Logistic Combined-Likelihood Inference for KK Designs with Binary Responses
#'
#' Fits a single joint likelihood over all KK design data for incidence responses.
#' The matched-pair component uses the conditional logistic likelihood, and the
#' reservoir component uses the standard Bernoulli log-likelihood.
#'
#' @keywords internal
# Static leaf source (2026-08-19 migration, fix_inference_hierarchy.md
# "Full-Likelihood Estimators" / "KK And IVWC Estimators"): formerly a
# single-layer R6 leaf raw-splicing InferenceMixinKKPassThrough$public/
# private onto InferenceParamBootstrap. This class's own
# compute_asymp_confidence_interval/compute_asymp_two_sided_pval fast-path
# the "wald" testing type directly and fall back to `super$...()` for
# score/gradient/lik_ratio (reaching InferenceAsympLik's generic switch
# dispatch, harvested verbatim as the LikelihoodTests component) -- unlike
# the count OneLik classes' six-method "design-conservative" pattern, only
# these two methods need the generic-`self$`-aliased-override fix (same
# pattern as CountKKHurdlePoissonOneLikLikelihoodSource/
# CountKKCondPoissonOneLikLikelihoodSource; see either's header comment for
# the full rationale). This class's own compute_basic_match_data = function()
# private$compute_basic_kk_match_data_impl() is a verified no-op restatement
# of InferenceMixinKKPassThrough's own default body -- dropped. This class
# already defined get_standard_error itself, so no Lesson-5 fix is needed
# here (unlike the count OneLik classes). Registered as
# `IncidKKCondLogitOneLikLikelihood` (`dependencies = c("KKPassThrough",
# "ParametricLikelihoodBootstrap")` -- fits one joint combined logistic
# likelihood directly, no KKCompound-style variance-weighted combination).
IncidKKCondLogitOneLikLikelihoodSource = list(
	public = list(
		#' @description Initialize conditional-logistic combined-likelihood inference
		#'   for KK binary responses and prepare matched-pair conditional-logit plus
		#'   reservoir Bernoulli likelihood components. See
		#'   \code{\link[EDI:InferenceAsympLik]{InferenceAsympLik}} for shared
		#'   likelihood-test methods.
		#' @param des_obj A completed \code{Design} object.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param max_abs_reasonable_treatment_coef Largest believable |treatment log odds ratio|
		#'   (default 10). A fit whose treatment coefficient is larger is reported non-estimable
		#'   (\code{NA}, with one warning) instead of returning a diverged estimate.
		#' @param verbose  		Whether to print progress messages.
		#' @param smart_cold_start_default   Whether to use smart optimizer start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, max_abs_reasonable_treatment_coef = 10, verbose = FALSE, smart_cold_start_default = NULL){
			if (should_run_asserts()) {
				checkmate::assertNumber(max_abs_reasonable_treatment_coef, lower = 0, finite = TRUE)
			}
			private$max_abs_reasonable_treatment_coef = max_abs_reasonable_treatment_coef
			super$initialize(des_obj = des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
			private$init_kk_passthrough(des_obj)
		},
		#' @description Computes the class-specific treatment-effect estimate; see
		#'   \code{\link[EDI:Inference]{Inference}}.
		#' @param estimate_only Logical. If TRUE, skip variance component calculations.
		#' @return The treatment-effect point estimate, a numeric scalar on this class's estimand
		#'   scale (see the class description), or \code{NA_real_} when it cannot be estimated. The value is
		#'   cached on the object for the other inference methods.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared_combined_likelihood(estimate_only = estimate_only)
			# DECISION-v1.0.7-TODO-234 (a): re-warn when handing back a cached non-estimable NA.
			edi_warn_cached_nonestimable_estimate(self, private)
			private$cached_values$beta_hat_T
		},
		#' @description Recomputes the combined conditional-logistic estimate under
		#'   Bayesian-bootstrap weights.
		#' @param subject_or_block_weights Numeric vector. Row weights for bootstrap.
		#' @param estimate_only Logical. If TRUE, skip variance component calculations.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			if (weights_are_effectively_constant(row_weights)) {
				beta_hat_T = as.numeric(self$compute_estimate(estimate_only = estimate_only))[1L]
				if (is.finite(beta_hat_T)) {
					private$cached_values$beta_hat_T = beta_hat_T
					return(private$cached_values$beta_hat_T)
				}
				return(NA_real_)
			}
			private$cached_values$beta_hat_T = private$compute_weighted_combined_estimate(
				row_weights,
				estimate_only = estimate_only
			)
			private$cached_values$beta_hat_T
		}
		# approximate_bootstrap_distribution_beta_hat_T's old eval(body(...))
		# restatement dropped as a verified no-op (same argument as the count
		# OneLik Sources).
	),
	private = list(
		# Generic-`self$`-aliased overrides -- see this Source's header
		# comment (same pattern as the count OneLik Sources).
		compute_asymp_confidence_interval_generic = InferenceAsympLik$private_methods$compute_asymp_confidence_interval_private,
		compute_asymp_two_sided_pval_generic = InferenceAsympLik$private_methods$compute_asymp_two_sided_pval_private,
		# compute_basic_match_data's old restatement (`function()
		# private$compute_basic_kk_match_data_impl()`) dropped as a verified
		# no-op -- InferenceMixinKKPassThrough's own default body is
		# identical.
		cached_mod = NULL,
		assess_combined_fit = function(mod, j_treat, require_variance = FALSE, check_treatment = TRUE, fixed_idx = NULL){
			fail = function(reason) list(usable = FALSE, reason = reason, variance = NA_real_)
			if (is.null(mod)) return(fail("fit_unavailable"))
			if (!isTRUE(mod$converged)) return(fail("not_converged"))
			if (!identical(mod$hit_iteration_cap, FALSE)) return(fail("iteration_cap_reached"))
			gradient_norm = suppressWarnings(as.numeric(mod$gradient_norm)[1L])
			if (!is.finite(gradient_norm)) return(fail("gradient_norm_nonfinite"))

			b = suppressWarnings(as.numeric(mod$b))
			j_treat = suppressWarnings(as.integer(j_treat)[1L])
			if (!is.finite(j_treat) || j_treat < 1L || j_treat > length(b) || any(!is.finite(b))) {
				return(fail("coefficients_nonfinite"))
			}
			if (check_treatment && abs(b[j_treat]) > private$max_abs_reasonable_treatment_coef) {
				return(fail("extreme_treatment_coefficient"))
			}

			information = mod$fisher_information %||% mod$XtWX %||% mod$information
			information = tryCatch(as.matrix(information), error = function(e) NULL)
			if (is.null(information) || nrow(information) < 1L ||
					nrow(information) != ncol(information) || nrow(information) != length(b) ||
					any(!is.finite(information))) {
				return(fail("information_unavailable"))
			}
			information = (information + t(information)) / 2

			# Parameters held fixed during optimization (a delta-constrained null
			# fit, e.g. fit_null()'s fixed_idx = j_treat) are structurally
			# unidentified in the returned information matrix -- excluding the
			# fixed dimension(s) can in turn leave OTHER parameters unidentified
			# too (e.g. a stereotype-model loading whose only nonzero information
			# entries were cross-terms with the now-fixed treatment coefficient,
			# so its row collapses to all-zero once that column is dropped).
			# Cascade the exclusion until no further all-zero rows remain, then
			# check PD/conditioning only over the parameters that are genuinely
			# identified at this fit.
			free_idx = seq_len(nrow(information))
			if (!is.null(fixed_idx)) {
				fixed_idx = suppressWarnings(as.integer(fixed_idx))
				fixed_idx = fixed_idx[is.finite(fixed_idx) & fixed_idx >= 1L & fixed_idx <= nrow(information)]
				free_idx = setdiff(free_idx, fixed_idx)
				repeat {
					if (length(free_idx) < 1L) break
					sub = information[free_idx, free_idx, drop = FALSE]
					row_max = apply(abs(sub), 1L, max)
					zero_local = which(row_max <= 1e-8)
					if (length(zero_local) == 0L) break
					free_idx = free_idx[-zero_local]
				}
			}
			if (length(free_idx) < 1L) return(fail("information_unavailable"))
			information_free = information[free_idx, free_idx, drop = FALSE]
			chol_information_free = tryCatch(chol(information_free), error = function(e) NULL)
			if (is.null(chol_information_free)) return(fail("information_not_positive_definite"))
			reciprocal_condition = tryCatch(rcond(information_free), error = function(e) NA_real_)
			if (!is.finite(reciprocal_condition) || reciprocal_condition <= sqrt(.Machine$double.eps)) {
				return(fail("information_ill_conditioned"))
			}

			variance = suppressWarnings(as.numeric(mod$ssq_b_j)[1L])
			if ((!is.finite(variance) || variance <= 0) && j_treat %in% free_idx) {
				j_free_pos = match(j_treat, free_idx)
				variance = tryCatch(chol2inv(chol_information_free)[j_free_pos, j_free_pos], error = function(e) NA_real_)
			}
			if (require_variance && (!is.finite(variance) || variance <= 0)) {
				return(fail("treatment_variance_unavailable"))
			}
			list(usable = TRUE, reason = NA_character_, variance = variance)
		},
		shared_combined_likelihood = function(estimate_only = FALSE){
			# A rejected primary fit is terminal for this inference object. Do not
			# let a later variance, likelihood-test, or resampling request refit the
			# same model and replace the typed nonestimable result.
			if (isTRUE(self$is_nonestimable("estimate"))) return(invisible(NULL))
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			private$cached_values$likelihood_test_context = NULL
			if (is.null(private$cached_values$KKstats)){
				private$compute_basic_match_data()
			}
			KKstats = private$cached_values$KKstats
			if (is.null(KKstats)) {
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_clogit_combined_match_data_unavailable") # v1.0.7-TODO-145
				return(invisible(NULL))
			}

			design = conditional_logit_prepare_combined_design(private, KKstats)
			X_comb = design$X
			y_comb = design$y
			j_beta_T = design$j_beta_T

			if (is.null(X_comb)){
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_clogit_combined_no_informative_data") # v1.0.7-TODO-145
				return(invisible(NULL))
			}

			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_comb,
				required_cols = j_beta_T,
				fit_fun = function(X_fit){
					j_beta_fit = match("beta_T", colnames(X_fit))
					tryCatch({
						res = if (estimate_only) {
							fast_logistic_regression_cpp(
								X = X_fit,
								y = as.numeric(y_comb),
								optimization_alg = private$optimization_alg,
								warm_start_beta = private$get_fit_warm_start_for_length("beta", ncol(X_fit)),
								warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X_fit)),
								estimate_only = FALSE
							)
						} else {
							fast_logistic_regression_with_var_cpp(
								X = X_fit,
								y = as.numeric(y_comb),
								j = j_beta_fit,
								optimization_alg = private$optimization_alg,
								warm_start_beta = private$get_fit_warm_start_for_length("beta", ncol(X_fit)),
								warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X_fit))
							)
						}
						res$params = as.numeric(res$b)
						res$neg_loglik = res$neg_loglik %||% res$neg_ll
						res
					}, error = function(e) NULL)
				},
				fit_ok = function(mod, X_fit, keep){
					j_beta_fit = match("beta_T", colnames(X_fit))
					isTRUE(private$assess_combined_fit(
						mod,
						j_beta_fit,
						require_variance = !estimate_only
					)$usable)
				}
			)
			mod = attempt$fit
			j_beta_T = if (!is.null(attempt$X)) match("beta_T", colnames(attempt$X)) else NA_integer_
			assessment = private$assess_combined_fit(
				mod,
				j_beta_T,
				require_variance = !estimate_only
			)
			if (!isTRUE(assessment$usable)){
				private$cached_mod = NULL
				private$cached_values$likelihood_test_context = NULL
				edi_cache_nonestimable_estimate_and_warn(self, private, paste0("kk_clogit_combined_", assessment$reason)) # v1.0.7-TODO-145
				return(invisible(NULL))
			}

			private$cached_values$beta_hat_T   = as.numeric(mod$b[j_beta_T])
			private$cached_mod = mod
			private$set_fit_warm_start(
				as.numeric(mod$b), "beta",
				fisher = mod$fisher_information %||% mod$XtWX
			)
			private$cached_values$likelihood_test_context = list(
				X = attempt$X,
				y = y_comb,
				j_treat = j_beta_T
			)
			if (!estimate_only) {
				private$cached_values$s_beta_hat_T = sqrt(assessment$variance)
			}
			private$clear_nonestimable_state()
			private$cached_values$df = NA_real_
			invisible(NULL)
		},
		get_standard_error = function(){
			private$shared_combined_likelihood(estimate_only = FALSE)
			se = private$cached_values$s_beta_hat_T
			if (is.null(se) || length(se) == 0L) {
				return(NA_real_)
			}
			as.numeric(se)[1L]
		},
		supports_likelihood_tests = function() TRUE,
		compute_likelihood_test_two_sided_pval = function(delta, testing_type, bartlett_B = NULL){
			edi_warn_cluster_independence_once(self, private, "likelihood")
			spec = private$get_likelihood_test_spec()
			if (is.null(spec)) {
				edi_warn_lik_test_unavailable_once(self, private, testing_type, delta, reason = "get_likelihood_test_spec() returned NULL (the model fit exposes no likelihood specification)")
				if (!isTRUE(self$is_nonestimable())) {
					edi_record_procedure_failure(self, private, "kk_clogit_combined_likelihood_test_spec_unavailable", stage = "estimate", procedure = edi_lik_test_procedure(testing_type)) # TODO-116 (2026-10-22): spec missing with a valid Wald fit is a lik-test failure
				}
				return(NA_real_)
			}
			p_value = private$get_memoized_likelihood_test_pval(
				delta = delta,
				testing_type = testing_type,
				spec = spec,
				warm_cache_key = paste0("likelihood_test:", testing_type),
				bartlett_B = bartlett_B
			)
			if (!is.finite(p_value)) edi_warn_lik_test_unavailable_once(self, private, testing_type, delta)
			if (!is.finite(p_value) && !isTRUE(self$is_nonestimable("estimate"))) {
				edi_record_procedure_failure(self, private, paste0(testing_type, "_test_unavailable"), stage = "se") # TODO-116 (2026-10-22): keeps the Wald state
			}
			p_value
		},
		get_likelihood_test_spec = function(){
			private$shared_combined_likelihood(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X_fit = ctx$X
			y = as.numeric(ctx$y)
			j_treat = as.integer(ctx$j_treat)
			list(
				X = X_fit,
				y = y,
				j = j_treat,
				full_fit = private$cached_mod,
				fit_null = function(delta, start = NULL){
					# TODO-115: beta_T is the only parameter -> nothing is free, so
					# the null "fit" is the fixed point b = delta (the solver rejects
					# an empty free set).
					if (ncol(X_fit) == 1L) return(kk_clogit_fully_fixed_null_fit(delta))
					fit = tryCatch(
						fast_logistic_regression_with_var_cpp(
							X = X_fit,
							y = y,
							j = j_treat,
							warm_start_beta = start,
							fixed_idx = j_treat,
							fixed_values = delta,
							optimization_alg = private$optimization_alg
						),
						error = function(e) NULL
					)
					assessment = private$assess_combined_fit(
						fit,
						j_treat,
						require_variance = FALSE,
						check_treatment = FALSE,
						fixed_idx = j_treat
					)
					if (!isTRUE(assessment$usable)) return(NULL)
					fit
				},
				extract_start = function(fit) as.numeric(fit$b),
				score = function(fit){
					get_logistic_regression_score_cpp(X_fit, y, as.numeric(fit$b))
				},
				observed_information = function(fit){
					-get_logistic_regression_hessian_cpp(X_fit, as.numeric(fit$b))
				},
				fisher_information = function(fit){
					-get_logistic_regression_hessian_cpp(X_fit, as.numeric(fit$b))
				},
				information = function(fit){
					-get_logistic_regression_hessian_cpp(X_fit, as.numeric(fit$b))
				},
				neg_loglik = function(fit){
					conditional_logit_neg_loglik(X_fit, y, fit$b)
				}
			)
		},
		supports_lik_ratio_param_bootstrap = function() TRUE,
		compute_weighted_combined_estimate = function(row_weights, estimate_only = TRUE){
			if (is.null(private$cached_values$KKstats)){
				private$compute_basic_match_data()
			}
			KKstats = private$cached_values$KKstats
			if (is.null(KKstats)) {
				private$cache_nonestimable_estimate("kk_clogit_combined_weighted_match_data_unavailable")
				return(NA_real_)
			}
			conditional_logit_weighted_combined_estimate(
				private,
				KKstats,
				row_weights,
				estimate_only = estimate_only
			)
		},
		simulate_under_lik_null = function(spec, delta, null_fit){
			X = spec$X
			j = spec$j
			n = nrow(X)
			b_null = as.numeric(null_fit$b)
			pi = plogis(as.numeric(X %*% b_null))
			y_sim = as.integer(rbinom(n, 1L, pi))
			full_res = tryCatch(
				fast_logistic_regression_cpp(
					X = X, y = y_sim,
					optimization_alg = private$optimization_alg %||% "lbfgs",
					estimate_only = FALSE
				),
				error = function(e) NULL
			)
			full_assessment = private$assess_combined_fit(
				full_res,
				j,
				require_variance = FALSE
			)
			if (!isTRUE(full_assessment$usable)) return(NULL)
			list(
				full_fit = full_res,
				fit_null = function(d, start = NULL){
					if (ncol(X) == 1L) return(kk_clogit_fully_fixed_null_fit(d))
					fit = tryCatch(
						fast_logistic_regression_with_var_cpp(
							X = X, y = y_sim, j = j,
							warm_start_beta = start %||% as.numeric(full_res$b),
							fixed_idx = j, fixed_values = d,
							optimization_alg = private$optimization_alg %||% "lbfgs"
						),
						error = function(e) NULL
					)
					assessment = private$assess_combined_fit(
						fit,
						j,
						require_variance = FALSE,
						check_treatment = FALSE,
						fixed_idx = j
					)
					if (!isTRUE(assessment$usable)) return(NULL)
					fit
				},
				neg_loglik = function(fit){
					conditional_logit_neg_loglik(X, y_sim, fit$b)
				}
			)
		},
		# @description Uses the shared asymptotic confidence-interval contract; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param alpha Numeric. Significance level (default 0.05).
		# @return A named numeric vector of length 2, the lower and upper bounds of the \eqn{1 -
		#   \alpha} confidence interval for the conditional log odds ratio (names are the percentiles,
		#   e.g. \code{"2.5\%"} and \code{"97.5\%"}). The interval is a Wald interval when
		#   \code{get_testing_type()} is \code{"wald"}, otherwise it is obtained by inverting the
		#   configured likelihood-based test. The bounds are \code{NA} when the interval cannot be
		#   computed.
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (!identical(edi_call_testing_type(private), "wald")) {
				return(private$compute_asymp_confidence_interval_generic(alpha = alpha))
			}
			private$shared_combined_likelihood(estimate_only = FALSE)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Uses the shared asymptotic two-sided p-value contract; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param delta Numeric. Null treatment effect value (default 0).
		# @return A numeric scalar two-sided p-value in \eqn{[0, 1]} for the null hypothesis that the
		#   treatment log odds ratio equals \code{delta}, from the Wald test when
		#   \code{get_testing_type()} is \code{"wald"} and from the configured likelihood-based test
		#   otherwise; \code{NA_real_} when the test cannot be computed.
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (!identical(edi_call_testing_type(private), "wald")) {
				return(private$compute_asymp_two_sided_pval_generic(delta = delta))
			}
			private$shared_combined_likelihood(estimate_only = FALSE)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		}
	)
)

#' One-Likelihood Conditional-Logistic Inference for KK Binary Designs
#'
#' Estimates a treatment log-odds-ratio \eqn{\beta_T} for binary
#' (incidence) outcomes collected under a KK matching-on-the-fly design
#' (\code{\link[EDI:DesignSeqOneByOneKK14]{DesignSeqOneByOneKK14}} or
#' subclass) by maximizing one combined likelihood that couples a
#' conditional-logistic (intercept-free, within-matched-pair) likelihood
#' for matched subjects with an ordinary logistic likelihood for reservoir
#' subjects, sharing a single treatment coefficient across both pieces.
#' This is the "one-likelihood" counterpart to
#' \code{\link[EDI:InferenceIncidKKCondLogitIVWC]{InferenceIncidKKCondLogitIVWC}},
#' which instead fits the matched and reservoir pieces separately and
#' pools them by inverse-variance weighting; here the treatment coefficient
#' is a single joint MLE. \code{likelihood_tier = "partial"}: the matched-pair
#' piece is a conditional likelihood (the pair intercepts are conditioned
#' away, not modeled), so the joint objective is not a full model
#' likelihood; it still exposes likelihood-ratio, score, and gradient
#' inference plus a parametric likelihood bootstrap in addition to Wald.
#'
#' \strong{Estimand.} \eqn{\beta_T}, the treatment coefficient of a
#' logistic mean model \eqn{\mathrm{logit}(P(Y=1 \mid w,x)) = \beta_0 +
#' \beta_T w + x\beta}; \eqn{\exp(\hat\beta_T)} is the treatment-vs-control
#' odds ratio.
#'
#' \strong{Model.} Matched pairs contribute McFadden-style conditional
#' logistic likelihood terms that condition away the pair-specific nuisance
#' intercept (see \code{build_matching_combined_clogit_design_cpp}/
#' \code{collect_discordant_pairs_cpp}); reservoir subjects contribute an
#' ordinary logistic likelihood with one shared intercept. The combined
#' negative log-likelihood is minimized jointly in
#' \eqn{(\beta_0, \beta_T, \beta)} via \code{fast_logistic_regression_cpp}/
#' \code{fast_logistic_regression_with_var_cpp}. When
#' the procedure is an \code{edi_asymp()} test other than \code{"wald"}, asymptotic CI/p-value calls are
#' routed through \code{\link[EDI:InferenceAsympLik]{InferenceAsympLik}}'s
#' generic score/likelihood-ratio/gradient dispatch instead of the
#' design's own Wald machinery.
#'
#' \strong{Assumptions.} Independence across matched pairs and reservoir
#' subjects given covariates; correct logistic mean specification; a KK
#' matching-on-the-fly design supplying the matched/reservoir partition.
#' No response censoring is supported (checked at construction via
#' \code{assertNoCensoring()}).
#'
#' \strong{Small samples.} With covariate adjustment at n = 50, the gradient
#' test rejected a true null 14.5\% of the time at a nominal 5\% level on a
#' binary-match design (likelihood-ratio 9.3\%, score 7.4\%), since its
#' chi-squared reference is only an asymptotic approximation. The excess is
#' expected to shrink as n grows. With samples this small, use a larger sample
#' or a randomization or bootstrap test. Source: the first calibration campaign
#' (2026-11-09-8c32d060; provisional, 1000 screening replicates per cell, Monte
#' Carlo standard error about 0.007; measured at n = 50 only),
#' \url{https://github.com/kapelner/EDI/tree/calibration-results}.
#'
#' @references
#' Kapelner, A., and Krieger, A. M. (2014). "Matching on-the-fly: Sequential
#' allocation with higher power and efficiency." \emph{Biometrics}, 70(2),
#' 378-388. \doi{10.1111/biom.12148}. (KK14 in \code{REFERENCES.md}.)
#'
#' @seealso Analogous Python API for conditional logistic regression:
#'   \href{https://www.statsmodels.org/stable/discretemod.html}{statsmodels
#'   discrete models} (\code{ConditionalLogit}).
#'   \href{https://en.wikipedia.org/wiki/Logistic_regression}{Logistic
#'   regression} (orientation).
#' @eval rd_small_sample_section("InferenceIncidKKCondLogitOneLik")
#' @examples
#' \donttest{
#' set.seed(1)
#' seq_des = DesignSeqOneByOneKK14$new(n = 30, response_type = 'incidence')
#' for (i in 1:30) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rbinom(30, 1, 0.5))
#' inf = InferenceIncidKKCondLogitOneLik$new(seq_des)
#' inf$compute_estimate()
#' inf$compute_ci()
#' }
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged); p-values at \code{delta = 0} only, so
#' \code{delta != 0} and transformed responses are refused.
#' Here the null fit is the class's combined model (conditional logistic
#' likelihood of the discordant pairs plus a logistic likelihood of the
#' reservoir) with \eqn{\beta_T = 0} on the observed pairs: a discordant pair's
#' two units get \eqn{\pm(y_a - \hat p_k)} (\eqn{\hat p_k} the fitted
#' conditional probability that unit \eqn{a} has the event), a concordant
#' pair's units 0 and a reservoir unit its logistic residual.
#' Under separation (the treatment's maximum-likelihood estimate does not
#' exist) the null fit still exists, so this p-value stays finite where the
#' refit statistic is \code{NA}. Units the null fit separates (fitted mean
#' numerically equal to \eqn{y}) score 0; if every unit is separated the
#' p-value is 1.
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
#' @export
# Migrated 2026-08-19 (fix_inference_hierarchy.md "Full-Likelihood
# Estimators" / "KK And IVWC Estimators"): see
# IncidKKCondLogitOneLikLikelihoodSource above.
InferenceIncidKKCondLogitOneLik = define_inference_class(
	classname = "InferenceIncidKKCondLogitOneLik",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"IncidKKCondLogitOneLikLikelihood"
	),
	public = list(
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-4): the score randomization hook read by
		# the shared compute_score_rand_pval(). The class's combined model with beta_T = 0 on the observed pairs in a
		# fixed orientation (kk_clogit_rand_score_residuals()): discordant pair units +-(y_a - expit(eta_k)),
		# concordant pair units 0, reservoir units y_i - expit(eta_i).
		rand_score_residuals = function() count_rand_score_cached(private, "kk_clogit", function() kk_clogit_rand_score_residuals(private)),
		# Separation ceiling on |treatment log odds ratio| used by
		# assess_combined_fit(); constructor argument
		# max_abs_reasonable_treatment_coef, same name and default (10) as the KK
		# GLMM classes (DECISION-v1.0.7-TODO-145). A class-level field, not a
		# Source one: component private members are locked bindings.
		max_abs_reasonable_treatment_coef = 10,
		# Pinned from InferenceRandCI (incidence class -- Lesson 3): the
		# non-KK sibling InferenceIncidRiskDiff and every other incidence KK
		# migration this stretch pin RandCI for the Zhang randomization
		# dispatch, not InferenceRand. Preflight the observed model statistic
		# before RandCI can take its incidence-specific Zhang shortcut: an exact
		# p-value must not be reported for a class whose declared primary
		# treatment statistic is nonestimable.
		# @description Computes a randomization-based two-sided p-value for the
		#   treatment effect, preflighting the observed combined-likelihood
		#   treatment statistic (see the class-header note above) before
		#   delegating to \code{\link[EDI:InferenceRandCI]{InferenceRandCI}}'s
		#   Zhang-dispatch-aware implementation.
		# @param r Number of randomization (permutation) draws.
		# @param delta The null treatment effect. Default 0.
		# @param transform_responses Optional response transform applied before
		#   the randomization statistic is computed. Default \code{"none"}.
		# @param na.rm Drop non-finite draws. They are always dropped (\code{na.rm = FALSE} does not keep
		#   them); at least \eqn{\max(10, \lfloor r/10 \rfloor)}{max(10, floor(r/10))} finite draws are
		#   required, otherwise \code{NA}. See \code{InferenceRand$compute_pval(procedure = edi_randomization())}.
		# @param show_progress Whether to show a progress bar.
		# @param permutations Optional pre-generated permutation matrix/list to
		#   reuse instead of drawing new permutations.
		# @param type Optional randomization-statistic type override.
		# @param args_for_type Optional list of extra arguments for \code{type}.
		# @param zero_one_logit_clamp Clamp applied to responses at the 0/1
		#   boundary before a logit-scale transform, to avoid infinite values.
		#   Default \code{.Machine$double.eps}.
		# @param alternative \code{"two.sided"} (default), \code{"greater"} or \code{"less"};
		#   see \code{InferenceRand$compute_pval(procedure = edi_randomization())}.
		# @return A numeric scalar randomization p-value in \eqn{[0, 1]} (the exact combined test for
		#   eligible incidence designs, otherwise a permutation p-value; one-sided when
		#   \code{alternative} is not \code{"two.sided"}), or \code{NA_real_} when the observed
		#   combined-likelihood estimate is not estimable or too few randomization draws give a finite
		#   statistic.
		compute_rand_two_sided_pval_private = function(
				r = 501, delta = 0, transform_responses = "none", na.rm = TRUE,
				show_progress = TRUE, permutations = NULL, type = NULL,
				args_for_type = NULL, zero_one_logit_clamp = .Machine$double.eps,
				alternative = "two.sided"){
			# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-4): the score statistic needs no observed
			# estimate (it is taken at the null fit, so it stays finite under separation, where the estimate does not
			# exist); straight to the shared method.
			if (identical(type, "score")) {
				return(private$compute_score_rand_pval(r = r, delta = delta, transform_responses = transform_responses,
					permutations = permutations, args_for_type = args_for_type, alternative = alternative))
			}
			private$shared_combined_likelihood(estimate_only = TRUE)
			observed = suppressWarnings(as.numeric(private$cached_values$beta_hat_T)[1L])
			if (isTRUE(self$is_nonestimable("estimate")) || !is.finite(observed)) {
				if (!isTRUE(self$is_nonestimable("estimate"))) {
					private$cache_nonestimable_estimate("kk_clogit_combined_randomization_observed_statistic_unavailable")
				}
				return(NA_real_)
			}
			rand_fn = InferenceRandCI$private_methods$compute_rand_two_sided_pval_private
			environment(rand_fn) = environment()
			rand_fn(
				r = r, delta = delta, transform_responses = transform_responses,
				na.rm = na.rm, show_progress = show_progress,
				permutations = permutations, type = type,
				args_for_type = args_for_type,
				zero_one_logit_clamp = zero_one_logit_clamp,
				alternative = alternative # v1.0.6-TODO-209
			)
		}
	),
	metadata = list(likelihood_tier = "partial"),
	overrides = list(
		public = c(
			"initialize",
			"compute_estimate",
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"check_testing_type_private",
			"compute_rand_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
			"get_supported_testing_types_private",
			"approximate_bootstrap_distribution_beta_hat_T_private",
			"compute_asymp_two_sided_pval_generic",
			"compute_asymp_confidence_interval_generic",
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
			"get_supported_testing_types_impl",
			"compute_treatment_estimate_during_randomization_inference",
			"get_standard_error",
			"supports_likelihood_tests",
			"compute_likelihood_test_two_sided_pval",
			"supports_lik_ratio_param_bootstrap",
			"supports_information_preference",
			"supports_observed_information",
			"get_supported_information_preferences_impl",
			"supports_bartlett_likelihood_ratio_approx",
			"get_bartlett_factor_approx",
			"get_likelihood_test_spec",
			"simulate_under_lik_null"
		)
	)
)

# Static leaf source (2026-08-18 migration, fix_inference_hierarchy.md "KK And
# IVWC Estimators"): formerly a plain leaf on
# `InferenceKKPassThroughCompoundNoParamBootstrap`; the KK compound layer now
# arrives via the registered KKCompound component (this component's declared
# dependency). The estimator privates call the free functions
# conditional_logit_fit_matched_pairs()/conditional_logit_fit_reservoir()
# directly, so no ConditionalLogitPartialLikelihood component methods are
# needed here (the discovery-era target composition named that component; the
# factory reality below supersedes it, mirroring the LWA Cox IVWC target
# update). The `eval(body(...))` bootstrap override was dropped as a verified
# no-op (same argument as SurvivalKKRankRegrIVWCSource). The factory call is
# below the source. The OneLik sibling earlier in this file is untouched
# (one-likelihood phase).
#' KK conditional-logit IVWC component source
#'
#' Source list for the KK conditional-logit inverse-variance-weighted-combination (IVWC) incidence component.
#'
#' @keywords internal
IncidKKCondLogitIVWCSource = list(
	public = list(
		#' @description Initialize conditional-logistic IVWC inference for KK binary
		#'   responses and prepare separate matched-pair and reservoir likelihood
		#'   components used by \code{\link[EDI:InferenceIncidKKCondLogitIVWC]{InferenceIncidKKCondLogitIVWC}}.
		#' @param des_obj A completed \code{Design} object.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose  		Whether to print progress messages.
		#' @param smart_cold_start_default   Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj = des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
			private$init_kk_passthrough(des_obj)
		},
			#' @description Computes the class-specific treatment-effect estimate; see
			#'   \code{\link[EDI:Inference]{Inference}}.
			#' @param estimate_only Logical. If TRUE, skip variance component calculations.
			#' @return The treatment-effect point estimate, a numeric scalar on this class's estimand
			#'   scale (see the class description), or \code{NA_real_} when it cannot be estimated. The value is
			#'   cached on the object for the other inference methods.
			compute_estimate = function(estimate_only = FALSE){
				# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
				if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
				private$shared(estimate_only = estimate_only)
				# DECISION-v1.0.7-TODO-234 (a): a cached non-estimable fit warned when it was fitted; a later public
				# call that hands back the same cached NA says why again (once per call, silent inside resampling).
				edi_warn_cached_nonestimable_estimate(self, private)
				private$cached_values$beta_hat_T
			}
	),
	private = list(
		compute_basic_match_data = function() private$compute_basic_kk_match_data_impl(),
		# Copied verbatim from InferenceMLEorKMSummaryTable (the old ladder's
		# ancestor) -- Lesson 5 (see SurvivalKKRankRegrIVWCSource): the Wald
		# component's own get_standard_error() fallback stop()s when the SE is
		# missing (shared() below has an extra early-return on cached
		# beta_hat_T and NA-out failure paths), whereas the old ladder's
		# version (this one) calls shared() and then degrades to NA_real_.
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			se = private$cached_values$s_beta_hat_T
			if (is.null(se) || length(se) != 1L) NA_real_ else se
		},
		shared = function(estimate_only = FALSE){
			if (kk_ivwc_cache_is_current(private, estimate_only, full_fit_cached = TRUE)) return(invisible(NULL))
			KKstats = kk_ivwc_match_stats(private, refresh = TRUE)
			if (is.null(KKstats)) return(invisible(NULL))
			X_covars = private$get_X()
			fit_and_pool_kk_ivwc_halves(private, KKstats,
				private$clogit_for_matched_pairs(KKstats, X_covars),
				private$logistic_for_reservoir(KKstats, X_covars),
				cache_se = TRUE)
			private$cached_values$df = Inf
			pair_y = KKstats$yTs_matched - KKstats$yCs_matched
			discordant = which(abs(pair_y) == 1)
			matched_separated = length(discordant) > 0L && isTRUE(edi_binary_data_separated(
				cbind(treatment = 1, KKstats$X_matched_diffs[discordant, , drop = FALSE]), (pair_y[discordant] + 1) / 2))
			reservoir_separated = KKstats$nRT > 0L && KKstats$nRC > 0L && isTRUE(edi_binary_data_separated(
				cbind(1, KKstats$w_reservoir, KKstats$X_reservoir), KKstats$y_reservoir))
			if (matched_separated || reservoir_separated) {
				private$cache_nonestimable_se("kk_clogit_ivwc_separation")
				piece = paste(c("matched pairs"[matched_separated], "reservoir"[reservoir_separated]), collapse = " and ")
				edi_warn_separation_once(self, private, paste("separation in the", piece),
					link = "logit", advice = "Consider an exact incidence method or a randomization test.")
			}
		},
		# v1.0.6-TODO-158: the Bayesian-bootstrap replicate. It used to fall through to
		# the KK compound's generic fallback, a weighted risk difference (0.30 for a
		# log-odds-ratio estimate of 2.66). Now it is the same estimator as shared():
		# the discordant-pair conditional logistic fit (weighted by pair) and the
		# reservoir logistic fit (weighted by subject), each with the inverse of its
		# weighted information as variance, pooled by inverse variance.
		compute_weighted_estimate_ivwc = function(w_info, estimate_only = FALSE){
			row_weights = kk_ivwc_row_weights(w_info, private$n)
			if (weights_are_effectively_constant(row_weights)) {
				return(as.numeric(self$compute_estimate(estimate_only = TRUE))[1L])
			}
			if (is.null(private$cached_values$KKstats)) private$compute_basic_match_data()
			KKstats = private$cached_values$KKstats
			if (is.null(KKstats)) return(NA_real_)
			weighted_logit = function(X, y, wts, j){
				ok = is.finite(wts) & wts > 0
				if (sum(ok) <= ncol(X)) return(NULL)
				fit = tryCatch(
					suppressWarnings(stats::glm.fit(X[ok, , drop = FALSE], y[ok], weights = wts[ok], family = stats::quasibinomial())),
					error = function(e) NULL
				)
				if (is.null(fit) || !isTRUE(fit$converged) || anyNA(fit$coefficients) || fit$rank < ncol(X)) return(NULL)
				V = tryCatch(chol2inv(fit$qr$qr[seq_len(fit$rank), seq_len(fit$rank), drop = FALSE]), error = function(e) NULL)
				if (is.null(V)) return(NULL)
				jj = match(j, fit$qr$pivot)
				list(beta = as.numeric(fit$coefficients[j]), ssq = as.numeric(V[jj, jj]))
			}
			beta_m = NA_real_; ssq_m = NA_real_
			if (KKstats$m > 0) {
				# KKstats rows are the pairs in increasing pair id, as w_info$pair_ids.
				y_m_all = KKstats$yTs_matched - KKstats$yCs_matched
				i_disc = which(abs(y_m_all) == 1)
				if (length(i_disc) > 0L && length(w_info$pair_weights) == length(y_m_all)) {
					X_m = cbind(treatment = 1, KKstats$X_matched_diffs[i_disc, , drop = FALSE])
					fit_m = weighted_logit(X_m, (y_m_all[i_disc] + 1) / 2, w_info$pair_weights[i_disc], 1L)
					if (!is.null(fit_m)) { beta_m = fit_m$beta; ssq_m = fit_m$ssq }
				}
			}
			beta_r = NA_real_; ssq_r = NA_real_
			if (KKstats$nRT > 0 && KKstats$nRC > 0) {
				w_r = KKstats$w_reservoir
				X_covars = private$get_X()
				X_r = if (is.null(X_covars) || ncol(X_covars) == 0) cbind(1, w_r) else cbind(1, w_r, KKstats$X_reservoir)
				fit_r = weighted_logit(as.matrix(X_r), KKstats$y_reservoir, w_info$reservoir_weights, 2L)
				if (!is.null(fit_r)) { beta_r = fit_r$beta; ssq_r = fit_r$ssq }
			}
			pooled = kk_ivwc_pool_halves(beta_m, ssq_m, beta_r, ssq_r)
			private$cached_values$beta_hat_T = pooled$beta
			private$cached_values$s_beta_hat_T = if (estimate_only) NA_real_ else sqrt(pooled$ssq)
			pooled$beta
		},
		clogit_for_matched_pairs = function(KKstats, X_covars){
			fit = conditional_logit_fit_matched_pairs(KKstats)
			if (is.null(fit) || !isTRUE(fit$converged)){
				private$cached_values$beta_T_matched = NA_real_
				private$cached_values$ssq_beta_T_matched = NA_real_
				return(invisible(NULL))
			}
			private$cached_values$beta_T_matched = as.numeric(fit$b[1])
			private$cached_values$ssq_beta_T_matched = as.numeric(fit$ssq_b_j)
		},
		logistic_for_reservoir = function(KKstats, X_covars){
			fit = conditional_logit_fit_reservoir(KKstats, X_covars)
			if (is.null(fit) || !isTRUE(fit$converged)){
				private$cached_values$beta_T_reservoir = NA_real_
				private$cached_values$ssq_beta_T_reservoir = NA_real_
				return(invisible(NULL))
			}
			private$cached_values$beta_T_reservoir = as.numeric(fit$b[2])
			private$cached_values$ssq_beta_T_reservoir = as.numeric(fit$ssq_b_j)
		},
			# @description Uses the shared asymptotic confidence-interval contract; see
			#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
			# @param alpha Numeric. Significance level (default 0.05).
			# @template return-asymp-confidence-interval
			compute_asymp_confidence_interval_private = function(alpha = 0.05){
				edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Uses the shared asymptotic two-sided p-value contract; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param delta Numeric. Null treatment effect value (default 0).
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		}
	)
)

#' Conditional Logistic IVWC Inference (KK Designs, Binary Response)
#'
#' Inverse-variance-weighted combination (IVWC) of two independently fit
#' conditional-likelihood pieces for KK matched-pair-plus-reservoir binary
#' designs: matched pairs are analyzed with exact conditional logistic
#' regression (\code{conditional_logit_fit_matched_pairs()}, which
#' conditions out the pair-specific nuisance intercept and estimates only the
#' treatment log-odds-ratio \eqn{\beta_T} from discordant pairs, or the joint
#' \code{clogit}-style likelihood when covariates are present), and reservoir
#' subjects are analyzed with ordinary logistic regression
#' (\code{conditional_logit_fit_reservoir()}). If \eqn{\hat\beta_m,
#' \hat\sigma^2_m} and \eqn{\hat\beta_r, \hat\sigma^2_r} are the matched-pair
#' and reservoir estimates and their variances, the combined estimate is the
#' variance-weighted average
#' \deqn{\hat\beta_T = w^\star \hat\beta_m + (1-w^\star) \hat\beta_r, \quad
#' w^\star = \frac{\hat\sigma^2_r}{\hat\sigma^2_r + \hat\sigma^2_m},}
#' with combined variance \eqn{\hat\sigma^2_m \hat\sigma^2_r / (\hat\sigma^2_m
#' + \hat\sigma^2_r)}. This is the classical fixed-effects inverse-variance
#' meta-analysis pooling formula (see the Cochrane Handbook's fixed-effect
#' inverse-variance method; not the DerSimonian-Laird random-effects method),
#' applied here to combine the two conditionally-independent likelihood
#' contributions of a KK design rather than to pool separate studies. When
#' only one of the two components is estimable the combined estimate falls
#' back to that component alone. Contrast this with
#' \code{InferenceIncidKKCondLogitOneLik}, which instead fits a single joint
#' likelihood over both pieces (see that class's documentation) --
#' \code{likelihood_tier = "partial"} here reflects that the matched-pair
#' piece is a genuine conditional (partial) likelihood, but the two-piece
#' combination itself is a closed-form Wald/meta-analytic step, not a further
#' likelihood evaluation.
#'
#' \strong{Legacy class.} Not fully tested in \code{comprehensive_tests.R}.
#'
#' @seealso \code{\link[EDI:InferenceIncidKKCondLogitOneLik]{InferenceIncidKKCondLogitOneLik}}
#'   for the one-likelihood alternative combining strategy.
#' @references
#' Fleiss, J.L., Levin, B., Paik, M.C. (2003). \emph{Statistical Methods for
#' Rates and Proportions}, 3rd ed. Wiley. (conditional logistic regression for
#' matched pairs)
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 30, response_type = 'incidence')
#' for (i in 1:30) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rbinom(30, 1, 0.5))
#' inf = InferenceIncidKKCondLogitIVWC$new(seq_des)
#' inf$compute_estimate()
#' }
#' @export
InferenceIncidKKCondLogitIVWC = define_inference_class(
	classname = "InferenceIncidKKCondLogitIVWC",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald",
		"IncidKKCondLogitIVWC"
	),
	public = list(
	),
	private = list(
		# Pinned from InferenceRandCI (NOT InferenceRand): incidence classes
		# keep RandCI's Zhang-dispatch-aware version -- Lesson 3, same as the
		# KK Newcombe migration.
		compute_rand_two_sided_pval_private = InferenceRandCI$private_methods$compute_rand_two_sided_pval_private
	),
	metadata = list(likelihood_tier = "partial"),
	overrides = list(
		public = c(
			"initialize",
			"compute_estimate",
			# KKCompound chain vs bootstrap/Wald chain: the KK-aware versions win
			# via component order, matching the old ladder's inherited behavior
			# -- the source dropped the class's no-op eval(body(...)) restatement
			# of approximate_bootstrap_distribution_beta_hat_T.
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
			"shared",
			# MLEorKM's graceful-NA version wins over the Wald component's
			# stop()-on-missing-SE fallback (Lesson 5, see the Source comment).
			"get_standard_error"
		)
	)
)


#' @R6method InferenceIncidKKCondLogitIVWC$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL
