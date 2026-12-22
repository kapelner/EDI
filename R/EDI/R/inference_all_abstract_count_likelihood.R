# Until 2026-08-23 this file hoisted `inference_count_likelihood_public/
# _private` list objects that were spliced both into this Source (with 12
# composition-safe public overrides layered on via `utils::modifyList()`) and
# into the classic `InferenceCountLikelihood` R6 ladder generator, which had
# zero remaining inheritors (every count class composes CountLikelihoodPlumbing
# through define_inference_class()). fix_inference_hierarchy.md "Static
# Cleanup" / "Ban raw component splicing" (2026-08-23): the ladder generator
# is deleted, the 12 superseded base bodies (whose `super$compute_X(...)`
# fallbacks only resolved through the deleted ladder) are dropped, and the
# Source is now one plain literal: `compute_estimate` plus the 12
# composition-safe methods (private$..._impl direct calls, with the two
# compute_lik_ratio_bootstrap_* methods and the two asymp dispatchers pinned
# from their real source generators under `cl_plumbing_*` names), plus the
# count-specific private helpers. The `@name InferenceCountLikelihood` roxygen
# topic is kept so existing `\link[EDI:InferenceCountLikelihood]` cross-
# references stay valid.
#' Count-Specific Likelihood Inference
#'
#' @name InferenceCountLikelihood
#' @description Component source (\code{CountLikelihoodPlumbingSource}) for the
#' count-based likelihood families (Poisson, Negative Binomial, Zero-Inflated,
#' Hurdle): centralizes count-specific parameter packing, warm starts, and
#' likelihood dispatch. Composed by every count class through the registered
#' \code{CountLikelihoodPlumbing} component.
#'
#' @keywords internal
CountLikelihoodPlumbingSource = list(
	public = list(
		#' @description Computes the treatment-effect estimate using the underlying
		#'   count likelihood model. Concrete subclasses fit a Poisson, negative
		#'   binomial, zero-inflated, hurdle, or combined likelihood model and cache
		#'   the treatment coefficient for related
		#'   \code{\link[EDI:InferenceCountLikelihood]{InferenceCountLikelihood}}
		#'   p-value and confidence-interval methods.
		#' @param estimate_only If TRUE, skip variance component calculations.
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			# v1.0.7-TODO-235: an NA estimate says why, on every call (the fit's recorded reason).
			edi_estimate_na_explained(self, private, private$cached_values$beta_hat_T)
		}
	),
	private = list(

		shared = function(estimate_only = FALSE){
			if (estimate_only &&
					!is.null(private$cached_values$beta_hat_T) &&
					is.finite(as.numeric(private$cached_values$beta_hat_T)[1L])) {
				return(invisible(NULL))
			}
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T) && is.finite(private$cached_values$s_beta_hat_T)) return(invisible(NULL))

			model_output = private$generate_mod(estimate_only = estimate_only)
			private$cached_mod = model_output

			if (is.null(model_output)) {
				private$cached_values$beta_hat_T = NA_real_
				private$cached_values$s_beta_hat_T = NA_real_
				private$cached_values$df = NA_real_
				return(invisible(NULL))
			}

			# Count models usually return treatment effect at index 2 of the cond component
			# or in a specific field. We allow models to set beta_hat_T directly in output.
			private$cached_values$beta_hat_T = model_output$beta_hat_T %||% model_output$b[2]

			if (!is.null(model_output$params) || !is.null(model_output$b)) {
				private$set_fit_warm_start(
					as.numeric(model_output$params %||% model_output$b),
					type = if (!is.null(model_output$params)) "params" else "beta",
					fisher = model_output$fisher_information %||% model_output$XtWX,
					weights = model_output$w %||% model_output$mu,
					force_pd = TRUE
				)
			}

			if (estimate_only) return(invisible(NULL))

			ssq = model_output$ssq_b_j %||% model_output$ssq_b_2
			if (!is.null(ssq) && is.finite(ssq) && ssq > 0) {
				private$cached_values$s_beta_hat_T = sqrt(ssq)
			} else {
				private$cached_values$s_beta_hat_T = NA_real_
			}
			private$cached_values$df = model_output$df %||% Inf
		},

		get_standard_error = function(){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			private$shared(estimate_only = FALSE)
			# Try information-based SE first if supported
			if (isTRUE(private$supports_information_preference())) {
				se = tryCatch(private$compute_standard_error_from_information_matrix(), error = function(e) NA_real_)
				if (is.finite(se)) return(se)
			}
			private$cached_values$s_beta_hat_T
		},

		get_degrees_of_freedom = function(){
			private$shared(estimate_only = FALSE)
			private$cached_values$df %||% Inf
		},
		get_backend_warm_start_args = function(expected_length, expected_fisher_dim = expected_length) {
			private$get_optimal_warm_start_config(expected_length, expected_fisher_dim)
		},

		# --- Likelihood test support ---

		supports_lik_ratio_param_bootstrap = function() TRUE,
		supports_likelihood_tests = function(){
			TRUE
		},

		get_likelihood_test_spec = function(){
			# This is still abstract, but we provide the structure
			NULL
		},

		compute_score_two_sided_pval_impl = function(delta){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			private$compute_likelihood_test_two_sided_pval(delta = delta, testing_type = "score")
		},
		compute_gradient_two_sided_pval_impl = function(delta){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			private$compute_likelihood_test_two_sided_pval(delta = delta, testing_type = "gradient")
		},
		compute_lik_ratio_two_sided_pval_impl = function(delta){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			private$compute_likelihood_test_two_sided_pval(delta = delta, testing_type = "lik_ratio")
		},
		compute_score_confidence_interval_impl = function(alpha){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(private$count_likelihood_missing_ci(alpha))
			private$invert_test_pval_confidence_interval(alpha, testing_type = "score")
		},
		compute_gradient_confidence_interval_impl = function(alpha){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(private$count_likelihood_missing_ci(alpha))
			private$invert_test_pval_confidence_interval(alpha, testing_type = "gradient")
		},
		compute_lik_ratio_confidence_interval_impl = function(alpha){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(private$count_likelihood_missing_ci(alpha))
			private$invert_test_pval_confidence_interval(alpha, testing_type = "lik_ratio")
		},
		count_likelihood_block_asymp_unsupported = function(){
			private$jackknife_block_size_gt_one_unsupported(unit = "auto")
		},
		mark_count_likelihood_block_asymp_nonestimable = function(){
			if (!private$count_likelihood_block_asymp_unsupported()) return(FALSE)
			if (is.null(private$cached_values$beta_hat_T)) {
				try(private$shared(estimate_only = TRUE), silent = TRUE)
			}
			private$cache_procedure_failure("count_likelihood_asymp", "count_likelihood_asymp_block_size_gt_one_not_supported")
			# A documented design gate, not a data failure: say so instead of a
			# silent NA (v1.0.6-TODO-67).
			edi_warn_procedure_na(self, private,
				procedure = "asymptotic / likelihood-based inference",
				reason = "count_likelihood_asymp_block_size_gt_one_not_supported",
				detail = paste0(
					"It is not supported on a blocked-cluster design whose blocks hold more than one cluster ",
					"(its design-based variance step has no leave-one-cluster-out version within blocks). ",
					"Use compute_ci(procedure = edi_bootstrap()) / compute_pval(procedure = edi_bootstrap()) or ",
					"compute_pval(procedure = edi_randomization()), which resample or re-randomize whole clusters."
				),
				warning_class = "edi_unsupported_procedure")
			TRUE
		},
			count_likelihood_missing_ci = function(alpha = 0.05){
				ci = edi_na_ci(alpha)
				names(ci) = edi_ci_names(alpha)
				ci
			},
		# v1.0.6-TODO-225: count_bootstrap_fallback_ci()/_pval(), the bootstrap
		# interval/p-value the zero-augmented classes' Wald path returned when the
		# asymptotic SE was unavailable, were removed: that path now returns NA via
		# edi_wald_unavailable_na() (helper_robust_sandwich.R).
		is_a_count_likelihood = function() TRUE,
		cl_plumbing_asymp_lik_compute_asymp_confidence_interval = InferenceAsympLik$private_methods$compute_asymp_confidence_interval_private,
		cl_plumbing_asymp_lik_compute_asymp_two_sided_pval = InferenceAsympLik$private_methods$compute_asymp_two_sided_pval_private,
		cl_plumbing_param_boot_compute_lik_ratio_bootstrap_two_sided_pval = InferenceParamBootstrap$private_methods$compute_lik_ratio_bootstrap_two_sided_pval_private,
		cl_plumbing_param_boot_compute_lik_ratio_bootstrap_confidence_interval = InferenceParamBootstrap$private_methods$compute_lik_ratio_bootstrap_confidence_interval_private,
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(private$count_likelihood_missing_ci(alpha))
			if (edi_call_testing_type(private) == "wald") {
				private$shared(estimate_only = FALSE)
				if (is.finite(private$cached_values$s_beta_hat_T %||% NA_real_)) {
					return(private$compute_z_or_t_ci_from_s_and_df(alpha))
				}
			}
			private$cl_plumbing_asymp_lik_compute_asymp_confidence_interval(alpha)
		},
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			if (edi_call_testing_type(private) == "wald") {
				private$shared(estimate_only = FALSE)
				if (is.finite(private$cached_values$s_beta_hat_T %||% NA_real_)) {
					return(private$compute_z_or_t_two_sided_pval_from_s_and_df(delta))
				}
			}
			private$cl_plumbing_asymp_lik_compute_asymp_two_sided_pval(delta)
		},
		compute_wald_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_two_sided_pval")
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			private$compute_wald_two_sided_pval_impl(delta)
		},
		compute_wald_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_wald_confidence_interval")
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(private$count_likelihood_missing_ci(alpha))
			private$compute_wald_confidence_interval_impl(alpha)
		},
		compute_score_two_sided_pval_private = function(delta = 0){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			private$compute_score_two_sided_pval_impl(delta)
		},
		compute_score_confidence_interval_private = function(alpha = 0.05){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(private$count_likelihood_missing_ci(alpha))
			private$compute_score_confidence_interval_impl(alpha)
		},
		compute_lik_ratio_two_sided_pval_private = function(delta = 0){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			private$compute_lik_ratio_two_sided_pval_impl(delta)
		},
		compute_lik_ratio_confidence_interval_private = function(alpha = 0.05){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(private$count_likelihood_missing_ci(alpha))
			private$compute_lik_ratio_confidence_interval_impl(alpha)
		},
		compute_gradient_two_sided_pval_private = function(delta = 0){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			private$compute_gradient_two_sided_pval_impl(delta)
		},
		compute_gradient_confidence_interval_private = function(alpha = 0.05){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(private$count_likelihood_missing_ci(alpha))
			private$compute_gradient_confidence_interval_impl(alpha)
		},
		compute_lik_ratio_bootstrap_two_sided_pval_private = function(delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L){
			edi_estimate_type_gate(self, private, "likelihood", "compute_lik_ratio_bootstrap_two_sided_pval")
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			private$cl_plumbing_param_boot_compute_lik_ratio_bootstrap_two_sided_pval(
				delta = delta,
				B = B,
				show_progress = show_progress,
				min_number_usable_samples = min_number_usable_samples,
				max_attempts_per_replicate = max_attempts_per_replicate
			)
		},
		compute_lik_ratio_bootstrap_confidence_interval_private = function(alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L, root_tolerance = NULL, max_root_iterations = 8L){
			edi_estimate_type_gate(self, private, "likelihood", "compute_lik_ratio_bootstrap_confidence_interval")
			edi_assert_lik_ratio_bootstrap_ci_B(B, alpha)
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(private$count_likelihood_missing_ci(alpha))
			private$cl_plumbing_param_boot_compute_lik_ratio_bootstrap_confidence_interval(
				alpha = alpha,
				B = B,
				show_progress = show_progress,
				min_number_usable_samples = min_number_usable_samples,
				max_attempts_per_replicate = max_attempts_per_replicate,
				root_tolerance = root_tolerance,
				max_root_iterations = max_root_iterations
			)
		}
	)
)

# The InferenceCountLikelihoodNoParamBootstrap R6 generator that used to be
# assembled here (inherit = InferenceAsympLik, same public/private lists as
# CountLikelihoodPlumbingSource above plus an is_a_ marker) was deleted
# 2026-08-17 (fix_inference_hierarchy.md, "Base Deletion"): it had zero
# remaining inheritors anywhere in the package -- every count class either
# still descended through InferenceCountLikelihood (the with-param-bootstrap
# base, since deleted) or had already migrated to
# define_inference_class() composing the CountLikelihoodPlumbing/
# CountCompositeLikelihood components, which read the Source lists directly.

# ---- v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-5): the count classes' score ----
# randomization statistic. Each class's private rand_score_residuals() hook (read by the shared
# InferenceRand$compute_score_rand_pval()) returns the per-unit scores r_i of its treatment coefficient at the null
# fit, so T(w) = sum_i w_i r_i. The null fit drops w from every model part (rule-3 corollary of the plan: a nuisance
# parameter fitted with w present would make r depend on the realized assignment) and runs on the classes' existing
# C++ fitting kernels; the per-unit scores are C++ (count_null_unit_scores_cpp(), kk_cpoisson_null_unit_scores_cpp()).
# These helpers only build the w-free null designs, call the kernels and cache. Any failure, including an export the
# loaded EDI.so does not have yet, returns NULL, which the shared method reports as the null fit unavailable (NA with
# a warning); there is no R fallback (DECISION-v1.1.0-TODO-300b).

# The scores, cached on the object under `key` (they depend on y, X, the design structure and, for the two-part
# classes, the estimand; never on w).
count_rand_score_cached = function(private, key, compute) {
	cache = private$cached_values$rand_score_null_scores_by_key
	if (!is.null(cache[[key]])) return(cache[[key]])
	res = tryCatch(compute(), error = function(e) {
		if (inherits(e, "edi_unsupported_procedure")) stop(e)
		NULL
	})
	if (is.null(res) || length(res) != private$n || !all(is.finite(as.numeric(res)))) return(NULL)
	res = as.numeric(res)
	cache[[key]] = res
	private$cached_values$rand_score_null_scores_by_key = cache
	res
}

# The covariate columns of one model part, without the treatment: a formula part (zero-augmented and hurdle classes)
# is built from the design's imputed covariates as the classes' own build_component_matrix() does, `~ .` or NULL is
# the class's covariate matrix (private$get_X()). With harden, nearly duplicated columns are dropped as the classes
# do; both steps read no w.
count_rand_score_covariates = function(private, model_formula = NULL, drop_correlated = FALSE) {
	X = if (is.null(model_formula) || identical(model_formula, ~ .)) private$get_X() else {
		X_imp = private$des_obj$get_X_imp()
		if (is.null(X_imp)) NULL else edi_drop_perfect_predictor_cols(private, create_model_matrix_from_features(model_formula, X_imp))
	}
	if (is.null(X) || length(X) == 0L || ncol(as.matrix(X)) == 0L) return(NULL)
	X = as.matrix(X)
	if (drop_correlated && isTRUE(private$harden) && ncol(X) > 1L) X = as.matrix(drop_highly_correlated_cols(X, threshold = 0.999)$M)
	X
}

# The null design [1 | X_cov] reduced to full column rank (intercept kept) on the rows `rows` (the positive rows for
# a hurdle count part, which is fit on them only). No w column is ever present, so the reduction is w-free.
count_rand_score_null_design = function(private, X_cov, rows = NULL) {
	n = private$n
	X0 = if (is.null(X_cov)) matrix(1, nrow = n, ncol = 1L) else cbind(1, X_cov)
	colnames(X0) = c("(Intercept)", if (!is.null(X_cov)) colnames(X_cov) %||% paste0("x", seq_len(ncol(X_cov))))
	storage.mode(X0) = "double"
	if (ncol(X0) > 1L) {
		X_chk = if (is.null(rows)) X0 else X0[rows, , drop = FALSE]
		keep = edi_reduce_preserve_cols(X_chk, required_cols = 1L)$keep
		X0 = X0[, sort(unique(c(1L, keep))), drop = FALSE]
	}
	X0
}

# The per-unit scores from the null fit's parameters (C++). detail = TRUE returns the C++ result (unit_scores, count,
# zero, direction, gradient, information, eta_count) with the null fit's designs and parameters (used by the tests).
count_rand_score_units = function(model, y, X_count, beta_count, X_zero = NULL, beta_zero = NULL, theta = NA_real_,
		direction = "conditional", detail = FALSE) {
	out = count_null_unit_scores_cpp(model, as.numeric(y), X_count, as.numeric(beta_count),
		X_zero = X_zero, beta_zero = if (is.null(X_zero)) NULL else as.numeric(beta_zero),
		theta = as.numeric(theta), direction = direction)
	if (!detail) return(as.numeric(out$unit_scores))
	c(out, list(model = model, X_count = X_count, beta_count = as.numeric(beta_count), X_zero = X_zero,
		beta_zero = if (is.null(X_zero)) NULL else as.numeric(beta_zero), theta = as.numeric(theta)))
}

count_rand_score_fit_ok = function(fit, k) {
	b = as.numeric(fit$params %||% fit$b)
	!is.null(fit) && isTRUE(fit$converged) && length(b) >= k && all(is.finite(b[seq_len(k)]))
}

# Poisson (also the quasi- and robust-Poisson classes: the same mean model, so the same score; the dispersion or the
# sandwich only rescales T, which leaves the randomization p-value unchanged): r_i = y_i - mu_i at the Poisson fit of
# y on [1 | X].
count_rand_score_poisson = function(private, detail = FALSE) {
	y = as.numeric(private$y)
	X0 = count_rand_score_null_design(private, count_rand_score_covariates(private))
	fit = fast_poisson_regression_cpp(X = X0, y = y, smart_cold_start = isTRUE(private$smart_cold_start_default),
		estimate_only = TRUE)
	if (!count_rand_score_fit_ok(fit, ncol(X0))) return(NULL)
	count_rand_score_units("poisson", y, X0, fit$b, detail = detail)
}

# Negative binomial (NB2): beta and theta from the null fit; r_i = (y_i - mu_i) theta / (theta + mu_i). A null fit at
# the Poisson boundary (theta -> Inf) gives the Poisson scores.
count_rand_score_negbin = function(private, detail = FALSE) {
	y = as.numeric(private$y)
	X0 = count_rand_score_null_design(private, count_rand_score_covariates(private))
	fit = negbin_fit_cpp(X = X0, y = as.integer(y), smart_cold_start = isTRUE(private$smart_cold_start_default),
		optimization_alg = private$optimization_alg %||% "lbfgs", eps_g = NEGBIN_FIT_EPS_G, estimate_only = TRUE,
		convergence_tol = private$convergence_tol %||% edi_convergence_tol_policy())
	if (!count_rand_score_fit_ok(fit, ncol(X0))) return(NULL)
	theta = if (isTRUE(fit$dispersion_at_poisson_boundary)) Inf else as.numeric(fit$theta_hat)
	if (!(is.finite(theta) && theta > 0) && !identical(theta, Inf)) return(NULL)
	count_rand_score_units("negbin", y, X0, fit$b, theta = theta, detail = detail)
}

# The zero-augmented Poisson classes (InferenceCountHurdlePoisson, InferenceCountZeroInflatedPoisson) and
# InferenceCountZeroInflatedNegBin: both parts on their null designs (the count part on model_formula, the zero part
# on model_formula_zero, neither with w). Plan rule 4: the conditional estimand scores the count part's beta_T; the
# marginal estimands (hurdle Poisson / ZIP) score the gradient of the marginal mean contrast in both parts' treatment
# coefficients at the null fit, each part's score weighted by its inverse w-free treatment information (all units'
# expected information at the null fit; DECISION-v1.1.0-TODO-300n (b), count_null_unit_scores_cpp(direction =
# "marginal")). The hurdle likelihood factorizes,
# so under the conditional estimand the hurdle part is not fitted (its coefficients are held at 0 and do not enter
# the count part's scores). A zero-inflation part with no zeros in y is held at the non-inflated boundary, as the
# classes' own fits do (zero_inflation_fixed_args()).
count_rand_score_zero_augmented = function(self, private, detail = FALSE) {
	desc = private$za_description()
	if (zero_augmented_zip_binary_counts(desc, private$y)) {
		edi_cache_nonestimable_estimate_and_warn(self, private, "zip_only_binary_counts")
		return(NULL)
	}
	model = switch(desc, "Hurdle Poisson" = "hurdle_poisson", "Zero-Inflated Poisson" = "zip",
		"Zero-Inflated Negative Binomial" = "zinb", NULL)
	if (is.null(model)) return(NULL)
	estimand = edi_effective_estimand(private)
	direction = if (identical(estimand, "conditional")) "conditional" else "marginal"
	y = as.numeric(private$y)
	pos = y > 0
	if (!any(pos)) return(NULL)
	is_hurdle = identical(model, "hurdle_poisson")
	X0 = count_rand_score_null_design(private, count_rand_score_covariates(private, private$model_formula, TRUE),
		rows = if (is_hurdle) which(pos) else NULL)
	Xz0 = count_rand_score_null_design(private, count_rand_score_covariates(private, private$model_formula_zero, TRUE))
	pc = ncol(X0); pz = ncol(Xz0)
	if (is_hurdle) {
		fixed = if (identical(direction, "conditional")) list(idx = pc + seq_len(pz), values = rep(0, pz)) else NULL
		fit = fast_zero_augmented_poisson_cpp_guarded(X0, y, Xz0, is_hurdle = TRUE, smart_cold_start = TRUE,
			estimate_only = TRUE, optimization_alg = private$optimization_alg %||% "lbfgs",
			fixed_idx = fixed$idx, fixed_values = fixed$values)
	} else {
		zi_fix = private$zero_inflation_fixed_args(y, pc, pz)
		fit = if (identical(model, "zip")) {
			fast_zero_augmented_poisson_cpp_guarded(X0, y, Xz0, is_hurdle = FALSE, smart_cold_start = TRUE,
				estimate_only = TRUE, optimization_alg = private$optimization_alg %||% "lbfgs",
				fixed_idx = zi_fix$idx, fixed_values = zi_fix$values)
		} else {
			fast_zinb_cpp_guarded(X = X0, y = y, Xzi = Xz0, smart_cold_start = TRUE, estimate_only = TRUE,
				optimization_alg = private$optimization_alg %||% "lbfgs", fixed_idx = zi_fix$idx, fixed_values = zi_fix$values)
		}
	}
	if (!count_rand_score_fit_ok(fit, pc + pz)) return(NULL)
	params = as.numeric(fit$params)
	theta = NA_real_
	if (identical(model, "zinb")) {
		theta = if (identical(fit$reduced_model, "ZIP") || isTRUE(fit$dispersion_at_poisson_boundary)) Inf else exp(params[pc + pz + 1L])
		if (!(theta > 0)) return(NULL)
	}
	count_rand_score_units(model, y, X0, params[seq_len(pc)], X_zero = Xz0, beta_zero = params[pc + seq_len(pz)],
		theta = theta, direction = direction, detail = detail)
}

# InferenceCountHurdleNegBin (conditional estimand only): the zero-truncated NB2 count part on the positive rows of
# the null design, theta from that fit; zeros score 0 (the hurdle part does not enter the count part's score).
count_rand_score_hurdle_negbin = function(private, detail = FALSE) {
	y = as.numeric(private$y)
	pos = which(y > 0)
	if (!length(pos)) return(NULL)
	X0 = count_rand_score_null_design(private, count_rand_score_covariates(private, private$model_formula), rows = pos)
	if (length(pos) <= ncol(X0) + 1L) return(NULL)
	fit = suppressWarnings(fast_truncated_negbin_count_cpp(X = X0[pos, , drop = FALSE], y = y[pos], smart_cold_start = TRUE,
		estimate_only = TRUE, optimization_alg = private$optimization_alg %||% "lbfgs"))
	params = as.numeric(fit$params %||% c(as.numeric(fit$b), log(as.numeric(fit$theta_hat))))
	if (!isTRUE(fit$converged) || length(params) != ncol(X0) + 1L || !all(is.finite(params[seq_len(ncol(X0))]))) return(NULL)
	theta = if (isTRUE(fit$dispersion_at_poisson_boundary)) Inf else exp(params[ncol(X0) + 1L])
	if (!(theta > 0)) return(NULL)
	count_rand_score_units("hurdle_negbin", y, X0, params[seq_len(ncol(X0))], theta = theta, detail = detail)
}

# InferenceCountKKCondPoissonOneLik: the class's combined model (conditional Poisson within pairs, i.e. the binomial
# of one unit's count given the pair total, plus a Poisson model for the reservoir, shared covariate coefficients)
# with beta_T = 0, on the observed pairs written in a fixed orientation (kk_stacked_null_design_cpp(); the pair
# likelihood at beta_T = 0 is the same for either orientation, so the fit is w-free), fitted by the class's kernel
# fast_cpoisson_combined_with_var_cpp() with beta_T fixed at 0 (and the reservoir intercept at 0 when there is no
# reservoir). The layout comes from the design structure (pairs present, unmatched units present), never from the
# reservoir's arm counts (as DECISION-v1.1.0-TODO-300k for the continuous KK classes). Pair units get
# +-(y_a - n_k expit(eta_k)), reservoir units y_i - mu_i (kk_cpoisson_null_unit_scores_cpp()).
kk_cpoisson_rand_score_residuals = function(private, detail = FALSE) {
	y = as.numeric(private$y)
	n = length(y)
	X = private$get_X()
	X = if (is.null(X) || length(X) == 0L) matrix(numeric(0), nrow = n, ncol = 0L) else as.matrix(X)
	storage.mode(X) = "double"
	if (nrow(X) != n) return(NULL)
	d = kk_stacked_null_design_cpp(y, X, kk_rand_score_pair_ids(private))
	has_res = d$n_reservoir > 0L
	Xs = as.matrix(d$X)
	if (ncol(Xs) > 0L) {
		keep = edi_reduce_preserve_cols(Xs, required_cols = if (has_res) 1L else integer(0))$keep
		Xs = Xs[, sort(unique(c(if (has_res) 1L, keep))), drop = FALSE]
	}
	cov = if (has_res) seq_len(ncol(Xs))[-1L] else seq_len(ncol(Xs))
	pr = seq_len(d$m)
	rr = d$m + seq_len(d$n_reservoir)
	beta = numeric(ncol(Xs))
	if (ncol(Xs) > 0L) {
		p = length(cov)
		fixed = if (has_res) 2L else c(1L, 2L)
		fit = fast_cpoisson_combined_with_var_cpp(
			yT_v = y[d$unit_a[pr]], n_k_v = y[d$unit_a[pr]] + y[d$unit_b[pr]],
			X_diff_v = Xs[pr, cov, drop = FALSE],
			y_r = y[d$unit_a[rr]], w_r = numeric(length(rr)), X_r = Xs[rr, cov, drop = FALSE],
			fixed_idx = fixed, fixed_values = rep(0, length(fixed)), estimate_only = TRUE)
		if (!count_rand_score_fit_ok(fit, p + 2L)) return(NULL)
		b = as.numeric(fit$b)
		beta = c(if (has_res) b[1L], b[2L + seq_len(p)])
	}
	out = kk_cpoisson_null_unit_scores_cpp(Xs, y, d$unit_a, d$unit_b, beta)
	if (!detail) return(as.numeric(out$unit_scores))
	c(out, list(X_stack = Xs, beta = beta, design = d))
}
