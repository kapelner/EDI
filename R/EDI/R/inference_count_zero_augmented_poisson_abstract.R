# Internal base class for non-KK zero-inflated and hurdle Poisson regression
# models fit by EDI's native C++ fitters (the weighted bootstrap refits too,
# v1.1.0-TODO-321). The reported treatment effect is the
# treatment coefficient from the conditional count component, on the log-rate
# scale, \strong{conditional on the response coming from the count process, not
# the structural/excess-zero mechanism}: it is not, and should not be read as,
# the effect on the unconditional mean \eqn{E[Y]}, which also depends on how
# treatment shifts the zero-inflation/hurdle probability. A design where
# treatment shifts only the excess-zero probability, with no change in the
# conditional count rate, will report a null treatment coefficient here even
# though \eqn{E[Y]} changed. A marginal (unconditional-mean) estimand is not
# yet implemented for the negative-binomial variants (see \code{marginal_estimand_report.md}).
#
#' Zero-Augmented Poisson Inference for Count Responses
#'
#'
#' Count-part covariates aliased on the subjects with a positive count are
#' dropped before every fit, the same as what \code{\link[stats]{glm}} does with
#' aliased columns (see
#' \code{zero_augmented_drop_aliased_count_cols()} and the concrete classes'
#' "Aliased count-part covariates" paragraph). The treatment is never dropped.
#'
#' @keywords internal
#' @noRd
ZeroAugmentedCountLikelihoodSource = list(
	public = list(

		#' @description Initialize zero-augmented count-likelihood inference, prepare
		#'   the conditional count and zero/hurdle auxiliary model formulas, and set
		#'   up the shared \code{\link[EDI:InferenceCountLikelihood]{InferenceCountLikelihood}}
		#'   likelihood-test machinery.
		#' @param des_obj A completed \code{Design} object.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param model_formula_zero Formula for the zero/hurdle auxiliary component.
		#'   If \code{NULL} (default), the auxiliary component uses the same formula as
		#'   the conditional count component.
		#' @param verbose Whether to print progress messages.
		#' @param optimization_alg  Optimization algorithm to use. Default is dispatched via policy.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, model_formula_zero = NULL, verbose = FALSE, smart_cold_start_default = NULL, optimization_alg = NULL){
			if (should_run_asserts()) {
				assertFormula(model_formula, null.ok = TRUE)
				assertFormula(model_formula_zero, null.ok = TRUE)
			}
			edi_refuse_formula_offset(model_formula_zero, context = "model_formula_zero")
			self$set_optimization_alg(optimization_alg, allow_irls = FALSE)
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (is.null(model_formula_zero)) {
				model_formula_zero = private$model_formula
			}
			if (should_run_asserts()) {
				assertFormula(model_formula_zero, null.ok = FALSE)
			}
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
			
			private$model_formula_zero = model_formula_zero
			# 2026-11-04: a zero-inflated mixture needs zeros -- with none, the
			# structural-zero probability's MLE is pi = 0 (logits at -Inf) and the
			# zero-inflation submodel is not identified (pscl::zeroinfl() refuses the
			# same data). Refuse up front on the user's data; resampled data are
			# handled by zero_inflation_fixed_args() instead (non-inflated fit).
			if (private$zero_inflation_is_unidentified(private$y) &&
					!zero_augmented_zip_binary_counts(private$za_description(), private$y)) {
				stop(class(self)[1L], ": the response has no zeros, so the zero-inflation submodel is not identified ",
					"(its maximum-likelihood structural-zero probability is 0). Use ",
					if (grepl("Negative Binomial", private$za_description())) "InferenceCountNegBin" else "InferenceCountPoisson",
					" instead.", call. = FALSE)
			}
		},
		#' @description Refits the zero-augmented count model (zero-inflated Poisson,
		#'   zero-inflated negative binomial, or hurdle Poisson, according to the
		#'   class) with subject/block-level weights (Bayesian-bootstrap or
		#'   nonparametric-bootstrap draw weights, expanded to row level via
		#'   \code{private$expand_subject_or_block_weights_to_row_weights()}) with
		#'   EDI's native kernels (each row's log-likelihood, score and information
		#'   contribution multiplied by its weight; zero-weight rows drop out), and
		#'   returns the reweighted count-part treatment coefficient (the log rate
		#'   ratio). Unless \code{estimate_only} is \code{TRUE}, the model-based
		#'   (observed-information) standard error of the weighted treatment
		#'   coefficient is cached for the studentized Bayesian-bootstrap variants. A
		#'   weighted design that is unusable, has an unidentified or non-finite
		#'   count-part treatment effect, or whose native fit fails or does not
		#'   converge is cached as nonestimable (reason
		#'   \code{"zero_augmented_poisson_weighted_fit_failed"} for a failed fit) and
		#'   returns \code{NA}; no other fitter is substituted.
		#' @param subject_or_block_weights Bootstrap weights at the subject or block level.
		#' @param estimate_only If \code{TRUE}, skip the standard-error extraction and
		#'   compute only the weighted point estimate.
		#' @return The reweighted count-part treatment coefficient, or \code{NA_real_}.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = as.numeric(private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights))
			positive_weight = is.finite(row_weights) & row_weights > 0
			if (zero_augmented_zip_binary_counts(private$za_description(), private$y[positive_weight])) {
				edi_cache_nonestimable_estimate_and_warn(self, private, "zip_only_binary_counts")
				return(NA_real_)
			}
			X_fit = private$build_component_matrix(private$model_formula, private$best_X_colnames, treatment_name = "w")
			if (is.null(X_fit)) {
				private$cache_nonestimable_estimate("zero_augmented_poisson_design_unusable")
				return(NA_real_)
			}
			Xzi_fit = private$build_component_matrix(private$model_formula_zero, private$best_Xzi_colnames, treatment_name = "w")
			if (is.null(Xzi_fit)) {
				private$cache_nonestimable_estimate("zero_augmented_poisson_aux_design_unusable")
				return(NA_real_)
			}
			# v1.0.6-TODO-140 (2): same aliased-column drop as the full fit, on the
			# rows with positive weight.
			X_fit = edi_zero_augmented_drop_aliased_count_cols(self, private, X_fit, weights = row_weights)
			# v1.0.6-TODO-132: see zero_augmented_count_treatment_identified().
			if (!zero_augmented_count_treatment_identified(X_fit, private$y, j_treat = 2L, weights = row_weights)) {
				private$cache_nonestimable_estimate("zero_augmented_count_treatment_unidentified")
				return(NA_real_)
			}
			# v1.0.6-TODO-140 (3): no finite hurdle count-part treatment MLE on the
			# rows with positive weight.
			if (identical(private$za_description(), "Hurdle Poisson") &&
				zero_augmented_count_mle_infinite(X_fit, private$y, j_treat = 2L, weights = row_weights)) {
				private$cache_nonestimable_estimate("hurdle_count_mle_not_finite")
				return(NA_real_)
			}
			# v1.1.0-TODO-321: the weighted refit is EDI's native case-weighted kernel
			# (glmmTMB's `weights =` likelihood); a failed fit is nonestimable, never
			# refit by glmmTMB.
			fit = private$fit_zero_augmented_weighted_native(X_fit, Xzi_fit, row_weights, estimate_only = estimate_only)
			if (is.null(fit)) {
				private$cache_nonestimable_estimate("zero_augmented_poisson_weighted_fit_failed")
				return(NA_real_)
			}
			cond_coef = stats::setNames(as.numeric(fit$params[seq_len(ncol(X_fit))]), colnames(X_fit))
			names(cond_coef)[2L] = "w"
			private$clear_nonestimable_state()
			private$cached_mod = fit
			private$cached_values$likelihood_test_context = NULL
			private$cached_values$beta_hat_T = as.numeric(cond_coef[2L])
			private$cached_values$s_beta_hat_T = if (is.finite(fit$se_treatment) && fit$se_treatment > 0) fit$se_treatment else NA_real_
			private$cached_values$df = NA_real_
			private$cached_values$full_coefficients = cond_coef
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		is_a_count_zero_augmented_poisson = function() TRUE,
		# Pinned from their real source generators: composed classes have no
		# real super$ chain, so the 4 super$compute_bootstrap_*/
		# compute_bayesian_bootstrap_* calls above are replaced with calls to
		# these -- the real, self-contained implementations, pinned under
		# non-colliding private names (same pattern used throughout this
		# migration, e.g. InferenceSurvivalDepCensTransformRegr's
		# nonparam_boot_compute_bootstrap_confidence_interval pin).
		nonparam_boot_compute_bootstrap_two_sided_pval = InferenceNonParamBootstrap$private_methods$compute_bootstrap_two_sided_pval_private,
		nonparam_boot_compute_bootstrap_confidence_interval = InferenceNonParamBootstrap$private_methods$compute_bootstrap_confidence_interval_private,
		bayesian_boot_compute_bayesian_bootstrap_two_sided_pval = InferenceBayesianBootstrap$private_methods$compute_bayesian_bootstrap_two_sided_pval_private,
		bayesian_boot_compute_bayesian_bootstrap_confidence_interval = InferenceBayesianBootstrap$private_methods$compute_bayesian_bootstrap_confidence_interval_private,
		supports_reusable_bootstrap_worker = function(){
			TRUE
		},
		# Override the generic design-backed worker to freeze best_X_colnames /
		# best_Xzi_colnames in the worker state.  load_bootstrap_sample_into_design_backed_worker
		# clears best_X_colnames (line 855) which would force a full design-reduction on every
		# BRT draw — saving and restoring it here skips that and goes straight to the C++ fit.
		create_bootstrap_worker_state = function(){
			ws = private$create_design_backed_bootstrap_worker_state()
			ws$base_best_X_colnames   = private$best_X_colnames
			ws$base_best_Xzi_colnames = private$best_Xzi_colnames
			ws
		},
		load_bootstrap_sample_into_worker = function(worker_state, indices){
			private$load_bootstrap_sample_into_design_backed_worker(worker_state, indices)
			worker_state$worker_priv$best_X_colnames   = worker_state$base_best_X_colnames
			worker_state$worker_priv$best_Xzi_colnames = worker_state$base_best_Xzi_colnames
		},
		compute_bootstrap_worker_estimate = function(worker_state){
			private$compute_bootstrap_worker_estimate_via_compute_treatment_estimate(worker_state)
		},
			cached_mod = NULL,
			za_X_cov_all = NULL,
			za_Xzi_cov_all = NULL,
			# v1.0.7-TODO-137: se_vcov is the covariance the Wald path uses (the
			# sandwich for the Poisson variants), so the summary's SE column is the
			# Wald SE rather than the model-based fit$vcov; se_treat (the Wald
			# treatment SE, NA when the Wald path has none) then fills the
			# conditional treatment row exactly. Both NULL keep the fit$vcov SEs.
			record_zero_augmented_fit_summary = function(fit, X_full, Xzi_full, X_fit, Xzi_fit, is_hurdle = FALSE, se_vcov = NULL, se_treat = NULL){
				cond_full_names = colnames(X_full)
				aux_full_names = colnames(Xzi_full)
				cond_fit_names = colnames(X_fit)
				aux_fit_names = colnames(Xzi_fit)
				params = as.numeric(fit$params %||% c(as.numeric(fit$coefficients$cond), as.numeric(fit$coefficients$zi)))
				if (length(params) < length(cond_fit_names) + length(aux_fit_names)) return(invisible(NULL))
				cond_fit = params[seq_along(cond_fit_names)]
				aux_fit = params[length(cond_fit_names) + seq_along(aux_fit_names)]

				cond_full = rep(NA_real_, length(cond_full_names))
				names(cond_full) = cond_full_names
				aux_full = rep(NA_real_, length(aux_full_names))
				names(aux_full) = aux_full_names
				cond_full[match(cond_fit_names, cond_full_names)] = cond_fit
				aux_full[match(aux_fit_names, aux_full_names)] = aux_fit

				# DECISION-v1.0.7-TODO-137 (owner, 2026-11-29): the joint kernel's
				# zero part models P(Y = 0) for a hurdle, but the help pages (and
				# InferenceCountHurdleNegBin) report the hurdle part as
				# P(Y > 0) = logit^-1(X^h gamma^h). The printed hurdle: rows are
				# negated so they show gamma^h; the SEs are unchanged and
				# zero_coefficients keeps the kernel's P(Y = 0) sign.
				coef_all = c(cond_full, if (isTRUE(is_hurdle)) -aux_full else aux_full)
				row_names = c(
					paste0("conditional:", names(cond_full)),
					paste0(if (isTRUE(is_hurdle)) "hurdle:" else "zero:", names(aux_full))
				)
				se_all = rep(NA_real_, length(coef_all))
				vcov_fit = tryCatch({
					vc = se_vcov %||% fit$vcov %||% solve(as.matrix(fit$fisher_information))
					as.matrix(vc)
				}, error = function(e) NULL)
				if (!is.null(vcov_fit) && nrow(vcov_fit) >= length(cond_fit_names) + length(aux_fit_names)) {
					se_fit = sqrt(pmax(0, diag(vcov_fit)[seq_len(length(cond_fit_names) + length(aux_fit_names))]))
					se_cond = rep(NA_real_, length(cond_full_names))
					se_aux = rep(NA_real_, length(aux_full_names))
					se_cond[match(cond_fit_names, cond_full_names)] = se_fit[seq_along(cond_fit_names)]
					se_aux[match(aux_fit_names, aux_full_names)] = se_fit[length(cond_fit_names) + seq_along(aux_fit_names)]
					se_all = c(se_cond, se_aux)
				}
				if (!is.null(se_treat)) {
					j_w = match("w", names(cond_full))
					se_t = suppressWarnings(as.numeric(se_treat)[1L])
					if (!is.na(j_w)) se_all[j_w] = if (is.finite(se_t) && se_t > 0) se_t else NA_real_
				}

				summary_table = matrix(NA_real_, nrow = length(coef_all), ncol = 4L)
				rownames(summary_table) = row_names
				colnames(summary_table) = c("Value", "Std. Error", "z value", "Pr(>|z|)")
				summary_table[, 1L] = coef_all
				summary_table[, 2L] = se_all
				ok = is.finite(coef_all) & is.finite(se_all) & se_all > 0
				summary_table[ok, 3L] = coef_all[ok] / se_all[ok]
				summary_table[ok, 4L] = 2 * stats::pnorm(-abs(summary_table[ok, 3L]))

				private$cached_values$full_coefficients = cond_full
				private$cached_values$zero_coefficients = aux_full
				private$cached_values$summary_table = summary_table
				private$cached_values$model_fit_fallback = NULL
				invisible(NULL)
			},
			invalidate_likelihood_fit = function(reason){
			private$cached_mod = NULL
			private$cached_values$likelihood_test_context = NULL
			private$cache_nonestimable_estimate(reason)
			invisible(NULL)
		},
		get_standard_error = function(){
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			private$shared(estimate_only = FALSE)
			# Under a marginal estimand the information-matrix SE below is the
			# CONDITIONAL coefficient's, not the g-computation functional's:
			# report only the delta-method SE compute_estimate() cached (NA when
			# that is unavailable, e.g. a degenerate zero-inflation fit), so the
			# SE, CI and p-value agree on estimability.
			if (edi_effective_estimand(private) %in% c("marginal_mean_diff", "marginal_ratio")) {
				self$compute_estimate(estimate_only = FALSE)
				se_marg = private$cached_values$s_beta_hat_T
				return(if (is.finite(se_marg) && se_marg > 0) se_marg else NA_real_)
			}
			se_cached = private$cached_values$s_beta_hat_T
			if (is.finite(se_cached) && se_cached > 0) return(se_cached)
			# 2026-09-24 (CI run 36047860251, R-CMD-check windows-latest release,
			# test-adversarial-and-fault-injection.R's "every y == 1" hurdle scenario):
			# zero_augmented_sandwich_se()/safe_zero_augmented_vcov_se() (already tried
			# via se_cached above, through compute_estimate()'s own SE computation) both
			# check zero_augmented_data_has_no_mle()/zero_augmented_fit_is_degenerate()
			# before accepting a SE, but compute_standard_error_from_information_matrix()
			# is a GENERIC fallback shared across unrelated inference classes with no
			# knowledge of that hurdle/ZIP-specific degeneracy -- it inverts the raw
			# information matrix directly, and whether that inversion happens to succeed
			# or fail (returning a spurious finite SE vs. correctly NA) is a
			# LAPACK/BLAS-backend detail confirmed to differ from this environment (this
			# fixture correctly returns NA/nonestimable on every local run) to CI's
			# Windows legs. zero_augmented_data_has_no_mle() is decided from the data
			# alone (every positive count under a hurdle equals 1), so this check itself
			# cannot vary by environment, unlike the generic fallback it now guards.
			if (zero_augmented_data_has_no_mle(private$y, identical(private$za_description(), "Hurdle Poisson"))) {
				return(NA_real_)
			}
			se = private$compute_standard_error_from_information_matrix()
			if (is.finite(se)) {
				za_sync_summary_treatment_se(private, se)
				return(se)
			}
			private$cached_values$s_beta_hat_T
		},
		get_degrees_of_freedom = function(){
			private$shared(estimate_only = FALSE)
			private$cached_values$df %||% NA_real_
		},
		safe_zero_augmented_vcov_se = function(fit, j_treat = 2L, X_fit = NULL){
			v = tryCatch({
				vc = fit$vcov
				params_fit = as.numeric(fit$params %||% NA_real_)
				log_rates = if (!is.null(X_fit) && length(params_fit) >= ncol(X_fit)) {
					drop(X_fit %*% params_fit[seq_len(ncol(X_fit))])
				}
				# 2026-10-22: a zero-INFLATED fit whose zero-inflation block alone
				# is unidentified (e.g. the zi treatment coefficient running to
				# -Inf because one arm has no excess zeros) used to have its whole
				# vcov rejected (rcond ~1e-12), discarding a perfectly estimable
				# count-model treatment SE (pscl/glmmTMB report it finite and equal
				# to the EDI inverse-information entry). Re-test degeneracy on the
				# count-coefficient (+ dispersion) sub-block only. Hurdle fits keep
				# the whole-matrix test (test-degenerate-fit-threshold-calibration).
				degenerate = is.null(vc) || length(dim(vc)) != 2L ||
					nrow(vc) < j_treat || ncol(vc) < j_treat ||
					zero_augmented_data_has_no_mle(private$y, identical(private$za_description(), "Hurdle Poisson")) ||
					zero_augmented_fit_is_degenerate(as.matrix(vc), log_rates)
				# cpp patch 07 (TODO-4 ZINB note): on a singular free information block the
				# kernel returns a pseudo-inverse covariance whose NON-identified
				# coordinates are NaN rows/columns. Then only the count(+theta) sub-block
				# must be finite (tested below by zero_augmented_fit_is_degenerate(), which
				# rejects non-finite input). Current kernels never emit the tag, so the
				# original all(is.finite(vc)) requirement is unchanged for them.
				covariance_type = if (is.list(fit)) fit$covariance_type else NULL
				pinv_identified = is.character(covariance_type) && length(covariance_type) == 1L &&
					covariance_type %in% c("pseudo_inverse_identified_coordinates", "pseudo_inverse_zero_inflation_unidentified",
						# TODO-169: boundary fits carry NaN rows for the pinned (zi / theta) block.
						"observed_conditional_on_poisson_boundary", "observed_conditional_on_zero_inflation_boundary",
						# DECISION-v1.1.0-TODO-326b: a zero part on a separation ridge has NaN zero-part
						# rows; the count(+theta) block is the ridge-limit covariance, not a pseudo-inverse.
						"count_block_zero_part_separated")
				vc_finite_enough = !is.null(vc) && length(dim(vc)) == 2L && (all(is.finite(vc)) || pinv_identified)
				if (degenerate && vc_finite_enough &&
						!grepl("Hurdle", private$za_description(), fixed = TRUE)) {
					p_cond = length(fit$coefficients$cond)
					n_par = length(params_fit)
					if (p_cond >= j_treat && nrow(vc) == n_par && n_par > p_cond) {
						idx = seq_len(p_cond)
						# theta is pinned (NaN row) at the Poisson boundary, so leave it out.
						if (grepl("Negative Binomial", private$za_description(), fixed = TRUE) && !isTRUE(fit$dispersion_at_poisson_boundary)) idx = c(idx, n_par)
						degenerate = zero_augmented_fit_is_degenerate(as.matrix(vc)[idx, idx, drop = FALSE], log_rates)
					}
				}
				if (degenerate) {
					private$cached_values$fit_degenerate = TRUE
					NA_real_
				} else {
					as.numeric(vc[j_treat, j_treat])
				}
			}, error = function(e) NA_real_)
			if (is.finite(v) && v > .Machine$double.eps) sqrt(v) else NA_real_
		},
		best_X_colnames = NULL,
		best_Xzi_colnames = NULL,
		model_formula_zero = NULL,
		get_complexity_tier = function() "light",
		build_component_matrix = function(model_formula, selected_colnames = NULL, treatment_name = "treatment"){
			# Determine if this is the zero-inflation formula or conditional formula
			is_zero_formula = identical(model_formula, private$model_formula_zero)

			if (is_zero_formula) {
				if (is.null(private$za_Xzi_cov_all)) {
					if (identical(model_formula, ~ .)) {
						X_cov_all = private$get_X()
					} else {
						X_imp = private$des_obj$get_X_imp()
						X_cov_all = if (is.null(X_imp)) matrix(NA_real_, nrow = private$n, ncol = 0) else edi_drop_perfect_predictor_cols(private, create_model_matrix_from_features(model_formula, X_imp))  # v1.0.6-TODO-108
					}
					private$za_Xzi_cov_all = X_cov_all
				} else {
					X_cov_all = private$za_Xzi_cov_all
				}
			} else {
				if (is.null(private$za_X_cov_all)) {
					if (identical(model_formula, ~ .)) {
						X_cov_all = private$get_X()
					} else {
						X_imp = private$des_obj$get_X_imp()
						X_cov_all = if (is.null(X_imp)) matrix(NA_real_, nrow = private$n, ncol = 0) else edi_drop_perfect_predictor_cols(private, create_model_matrix_from_features(model_formula, X_imp))  # v1.0.6-TODO-108
					}
					private$za_X_cov_all = X_cov_all
				} else {
					X_cov_all = private$za_X_cov_all
				}
			}

			if (is.null(selected_colnames)) {
				X_cov = X_cov_all
				if (is.null(X_cov) || ncol(as.matrix(X_cov)) == 0L) {
					X_fit = cbind(1, private$w)
					colnames(X_fit) = c("(Intercept)", treatment_name)
					return(X_fit)
				}
				X_cov = as.matrix(X_cov)
				if (isTRUE(private$harden)) {
					X_cov = drop_highly_correlated_cols(X_cov, threshold = 0.999)$M
				}
				X_fit = cbind(1, private$w, X_cov)
				colnames(X_fit)[1:2] = c("(Intercept)", treatment_name)
				if (isTRUE(private$harden)) {
					res = drop_linearly_dependent_cols(X_fit, required_cols = c(1L, 2L))
					X_fit = res$M
					colnames(X_fit) = c("(Intercept)", treatment_name, colnames(X_cov))[res$js]
				}
				X_fit
			} else {
				if (is.null(X_cov_all) || length(selected_colnames) == 0L) {
					X_cov = matrix(NA_real_, nrow = private$n, ncol = 0)
				} else {
					X_cov = as.matrix(X_cov_all[, intersect(selected_colnames, colnames(X_cov_all)), drop = FALSE])
				}
				if (is.null(X_cov) || ncol(as.matrix(X_cov)) == 0L) {
					X_fit = cbind(1, private$w)
					colnames(X_fit) = c("(Intercept)", treatment_name)
					return(X_fit)
				}
				X_fit = cbind(1, private$w, as.matrix(X_cov))
				colnames(X_fit)[1:2] = c("(Intercept)", treatment_name)
				X_fit
			}
		},
		# 2026-08-23 (marginal_estimand_report.md TODO-5): factored out of
		# zero_augmented_sandwich_se() (which used to compute the full
		# sandwich vcov and immediately throw away every entry but
		# [j_treat, j_treat]) so the marginal-estimand delta-method path can
		# reuse the exact same bread/meat construction against the FULL
		# matrix, rather than duplicating it. Poisson-family only (the score
		# formulas below assume a plain exp()-link Poisson/hurdle-Poisson
		# mean with no dispersion parameter) -- NOT valid for the NegBin
		# variants (ZINB/hurdle-NegBin), which is exactly why this plan's
		# TODO-5 wires the marginal estimand onto the two Poisson concretes
		# only and leaves NegBin for a follow-up pass with its own,
		# dispersion-aware score derivation.
		zero_augmented_poisson_sandwich_vcov_full = function(fit, X_fit, Xzi_fit, is_hurdle = FALSE){
			if (zero_augmented_data_has_no_mle(private$y, is_hurdle)) {
				private$cached_values$fit_degenerate = TRUE
				return(NULL)
			}
			params = as.numeric(fit$params %||% NA_real_)
			bread = tryCatch(as.matrix(fit$vcov), error = function(e) NULL)
			if (is.null(bread) || !length(params) || any(!is.finite(params))) return(NULL)
			total_p = ncol(X_fit) + ncol(Xzi_fit)
			if (length(params) != total_p || nrow(bread) != total_p || ncol(bread) != total_p ||
					any(!is.finite(bread))) {
				return(NULL)
			}
			log_rates = drop(X_fit %*% params[seq_len(ncol(X_fit))])
			if (zero_augmented_fit_is_degenerate(bread, log_rates)) {
				private$cached_values$fit_degenerate = TRUE
				return(NULL)
			}
			score = zero_augmented_poisson_score_contributions_cpp(params, as.matrix(X_fit), as.matrix(Xzi_fit), as.numeric(private$y), is_hurdle = is_hurdle)
			meat = crossprod(score)
			tryCatch(bread %*% meat %*% bread, error = function(e) NULL)
		},
		zero_augmented_sandwich_se = function(fit, X_fit, Xzi_fit, j_treat = 2L, is_hurdle = FALSE){
			j_treat = as.integer(j_treat)[1L]
			if (j_treat < 1L || j_treat > ncol(X_fit)) return(NA_real_)
			# A hurdle likelihood factorizes, so its bread is block-diagonal and the
			# count block of the full sandwich is the count-block sandwich. Use that
			# block alone: a separated hurdle part (e.g. data with no zeros) has a
			# ~1e9 variance that made the full matrix fail the degeneracy test, and
			# the Wald SE then fell back to the model-based information SE (Poisson
			# SE 0.10 vs sandwich 0.64 on polyps, Wald size 0.94 under the null).
			if (isTRUE(is_hurdle)) {
				return(zero_augmented_hurdle_count_block_sandwich_se(fit, X_fit, Xzi_fit, private$y, j_treat))
			}
			vcov_robust = private$zero_augmented_poisson_sandwich_vcov_full(fit, X_fit, Xzi_fit, is_hurdle = is_hurdle)
			if (is.null(vcov_robust) || nrow(vcov_robust) < j_treat) return(NA_real_)
			se = sqrt(as.numeric(vcov_robust[j_treat, j_treat]))
			# sqrt(eps) floor: a perfect fit collapses the sandwich to ~0 (see
			# robust_sandwich_variance()), which is non-estimability, not precision.
			if (is.finite(se) && se > sqrt(.Machine$double.eps)) se else NA_real_
		},
			# 2026-08-23 (marginal_estimand_report.md TODO-5): model-implied
			# unconditional mean E[Y | x, w] for the zero-augmented Poisson
			# family, Poisson variants only (ZIP / hurdle Poisson -- NOT
			# NegBin, see zero_augmented_poisson_sandwich_vcov_full()'s
			# comment for why NegBin is deliberately excluded from this
			# pass). theta = [b_cond (p), b_zi (q)], the exact stacked
			# layout fast_zero_augmented_poisson_cpp()'s params/vcov use
			# (matches zero_augmented_sandwich_se()'s own parameter
			# ordering). pi = plogis(Xzi %*% b_zi) is P(structural zero)
			# for ZIP and P(Y = 0) (the hurdle probability) for hurdle --
			# same convention zero_augmented_poisson_sandwich_vcov_full()
			# already uses for its score derivation.
			#
			# ZIP/ZINB-style zero-inflated mean: (1 - pi) * lambda (the
			# untruncated Poisson mean).
			#
			# Hurdle mean: (1 - pi) * E[Y | Y > 0], where the zero-truncated
			# Poisson mean is lambda / (1 - exp(-lambda)) -- verified
			# against the zero-truncated Poisson distribution's standard
			# moment formula (e.g. Cameron & Trivedi, Regression Analysis of
			# Count Data, ch. 4.2): for Y ~ Poisson(lambda) truncated to
			# exclude 0, E[Y | Y > 0] = lambda / P(Y > 0) = lambda / (1 -
			# exp(-lambda)) exactly, because truncating a Poisson does not
			# change its mean-parameter lambda, only the normalizing
			# constant. This Poisson-specific shortcut is NOT valid for
			# NegBin (that family's truncated mean has no such closed form
			# in terms of the untruncated mean alone) -- another reason
			# NegBin needs its own dedicated pass.
			zero_augmented_poisson_mean_from_theta = function(theta, X, Xzi, is_hurdle){
				p = ncol(X)
				b_cond = theta[seq_len(p)]
				b_zi = theta[(p + 1L):length(theta)]
				lambda = exp(pmin(as.numeric(X %*% b_cond), 700))
				pi = stats::plogis(as.numeric(Xzi %*% b_zi))
				if (isTRUE(is_hurdle)) {
					trunc_mean = lambda / pmax(-expm1(-lambda), 1e-15)
					(1 - pi) * trunc_mean
				} else {
					(1 - pi) * lambda
				}
			},
			# G-computation average over the empirical covariate
			# distribution, all subjects plugged in at w = 1 vs. w = 0
			# (column 2 of both design matrices, the fixed "treatment"
			# column convention used throughout this file, e.g.
			# zero_augmented_sandwich_se()'s j_treat = 2L default).
			zero_augmented_poisson_marginal_functional = function(theta, X, Xzi, is_hurdle, estimand){
				X1 = X; X1[, 2L] = 1
				X0 = X; X0[, 2L] = 0
				Xzi1 = Xzi; Xzi1[, 2L] = 1
				Xzi0 = Xzi; Xzi0[, 2L] = 0
				mean1 = mean(private$zero_augmented_poisson_mean_from_theta(theta, X1, Xzi1, is_hurdle))
				mean0 = mean(private$zero_augmented_poisson_mean_from_theta(theta, X0, Xzi0, is_hurdle))
				if (identical(estimand, "marginal_ratio")) log(mean1 / mean0) else mean1 - mean0
			},
			# Full-fit marginal path for compute_estimate(): reuses the
			# single cached ML fit (private$cached_mod, populated by
			# private$shared() via generate_mod()) -- a pure post-fit
			# transform, no refit. SE via marginal_estimand_delta_se()
			# against the sandwich vcov (NOT fit$vcov alone -- the
			# zero-augmented family's Wald SE is already sandwich-corrected
			# for the conditional coefficient, per
			# zero_augmented_sandwich_se(), so the marginal delta-method SE
			# uses the same robust covariance for consistency). Degrees of
			# freedom: Inf, same convention as every other delta-method/
			# sandwich Wald path in this package (ZOIB's marginal path,
			# InferenceIncidGCompAbstract's RD/RR paths).
			compute_marginal_estimand_estimate = function(estimand, estimate_only = FALSE){
				# 2026-08-23 (marginal_estimand_report.md TODO-5, wiring pass):
				# private$cached_mod is NOT the raw backend fit -- shared()
				# (CountLikelihoodPlumbingSource) overwrites private$cached_mod
				# with generate_mod()'s full return value ("out": beta_hat_T/
				# ssq_b_j/params/fisher_information/mod), clobbering the
				# `private$cached_mod = fit` assignment generate_mod() makes
				# internally. The X_fit/Xzi_fit/is_hurdle fields stashed for
				# this marginal path live on the raw fit at out$mod, one level
				# deeper than this function originally assumed (verified via a
				# real fitted instance: mod$X_fit was NULL, mod$mod$X_fit was
				# not). mod$params still resolves correctly at the top level
				# too (out$params is a copy of the raw fit's params), but read
				# it from the same raw object for consistency.
				mod = private$cached_mod
				raw = mod$mod
				if (is.null(raw) || is.null(raw$params) || is.null(raw$X_fit) || is.null(raw$Xzi_fit)) {
					private$cache_nonestimable_estimate("zero_augmented_poisson_marginal_fit_unavailable")
					return(NA_real_)
				}
				is_hurdle = isTRUE(raw$is_hurdle)
				functional = function(theta) private$zero_augmented_poisson_marginal_functional(theta, raw$X_fit, raw$Xzi_fit, is_hurdle, estimand)
				point = tryCatch(functional(raw$params), error = function(e) NA_real_)
				if (!is.finite(point)) {
					private$cache_nonestimable_estimate("zero_augmented_poisson_marginal_point_unavailable")
					return(NA_real_)
				}
				private$cached_values$beta_hat_T = point
				if (estimate_only) return(point)
				vcov_robust = private$zero_augmented_poisson_sandwich_vcov_full(raw, raw$X_fit, raw$Xzi_fit, is_hurdle = is_hurdle)
				if (is.null(vcov_robust)) {
					private$cache_nonestimable_se("zero_augmented_poisson_marginal_vcov_unavailable")
					return(point)
				}
				dm = marginal_estimand_delta_se(raw$params, vcov_robust, functional)
				private$cached_values$df = Inf
				if (is.finite(dm$se) && dm$se >= 0) {
					private$cached_values$s_beta_hat_T = dm$se
					private$clear_nonestimable_state()
				} else {
					private$cache_nonestimable_se("zero_augmented_poisson_marginal_se_unavailable")
				}
				point
			},
			hurdle_poisson_neg_loglik = function(params, X_fit, Xzi_fit){
				y = as.numeric(private$y)
				eta_c = as.numeric(X_fit %*% params[seq_len(ncol(X_fit))])
				eta_z = as.numeric(Xzi_fit %*% params[ncol(X_fit) + seq_len(ncol(Xzi_fit))])
				lambda = exp(pmin(eta_c, 700))
				pi0 = stats::plogis(eta_z)
				is_zero = y == 0
				nll = numeric(length(y))
				nll[is_zero] = -log(pmax(pi0[is_zero], 1e-15))
				if (any(!is_zero)) {
					log1m_pi = stats::plogis(eta_z[!is_zero], lower.tail = FALSE, log.p = TRUE)
					log1m_exp_minus_lambda = log(-expm1(-lambda[!is_zero]))
					nll[!is_zero] = -(log1m_pi + y[!is_zero] * eta_c[!is_zero] - lambda[!is_zero] - log1m_exp_minus_lambda)
				}
				sum(nll)
			},
			zero_augmented_failed_fit_diagnostics = function(fit, exception_message = NULL){
				info = fit[["information"]] %||% fit[["fisher_information"]] %||% fit[["observed_information"]]
				list(
					family = private$za_description(),
					converged = isTRUE(fit[["converged"]]),
					hit_iteration_cap = isTRUE(fit[["hit_iteration_cap"]]),
					num_iter = fit[["num_iter"]] %||% NA_integer_,
					gradient_norm = fit[["gradient_norm"]] %||% NA_real_,
					min_eigenvalue_information = fit[["min_eigenvalue_information"]] %||% NA_real_,
					params = fit[["params"]] %||% NULL,
					params_origin = fit[["params_origin"]] %||% "optimizer terminal state",
					information = info %||% NULL,
					exception_message = exception_message %||% fit[["exception_message"]] %||% NULL
				)
			},
			fit_hurdle_poisson_components_independently = function(X_fit, Xzi_fit, estimate_only = FALSE){
				# The hurdle-Poisson likelihood has disjoint conditional-count and
				# binary-hurdle parameter blocks. Recover a failed joint optimization
				# by optimizing each full-covariate block with the other held fixed.
				p_cond = ncol(X_fit)
				p_aux = ncol(Xzi_fit)
				total_p = p_cond + p_aux
				y = as.numeric(private$y)
				edi_check_count_kernel_inputs("fast_zero_augmented_poisson_cpp", X_fit, y, Xzi_fit)
				component_error = NULL
				fit_cond = tryCatch(
					fast_zero_augmented_poisson_cpp(
						X_fit, y, Xzi_fit, is_hurdle = TRUE,
						fixed_idx = seq.int(p_cond + 1L, total_p),
						fixed_values = rep(0, p_aux),
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = TRUE,
						optimization_alg = private$optimization_alg
					),
					error = function(e){
						component_error <<- conditionMessage(e)
						NULL
					}
				)
				# Do NOT gate on fit_cond$converged/fit_aux$converged here: this
				# whole function exists to recover a fit the C++ optimizer's
				# own internal flag already called "failed" (see the joint
				# optimization this is a fallback for), so requiring its
				# sub-fits to individually pass that same internal flag can
				# throw away a perfectly good solution -- confirmed in
				# practice (2026-08-27, count-likelihood-families-focused
				# smoke test): a component fit reported converged = FALSE
				# (likely an iteration-cap or internal-tolerance mismatch,
				# not a bad optimum) while its recovered joint parameters
				# matched pscl::hurdle() to ~7 significant figures and its
				# combined gradient_norm was 2.4e-7, far inside the 1e-6
				# acceptance threshold already enforced a few lines below.
				# That gradient-norm check is the real, authoritative
				# quality gate for this function; only finiteness/shape need
				# checking on the raw sub-fits themselves.
				if (is.null(fit_cond) ||
						length(fit_cond$params) != total_p ||
						any(!is.finite(fit_cond$params[seq_len(p_cond)]))) return(NULL)

				beta_cond = as.numeric(fit_cond$params[seq_len(p_cond)])
				fit_aux = tryCatch(
					fast_zero_augmented_poisson_cpp(
						X_fit, y, Xzi_fit, is_hurdle = TRUE,
						fixed_idx = seq_len(p_cond),
						fixed_values = beta_cond,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = TRUE,
						optimization_alg = private$optimization_alg
					),
					error = function(e){
						component_error <<- conditionMessage(e)
						NULL
					}
				)
				if (is.null(fit_aux) ||
						length(fit_aux$params) != total_p ||
						any(!is.finite(fit_aux$params[p_cond + seq_len(p_aux)]))) return(NULL)

				params = c(beta_cond, as.numeric(fit_aux$params[p_cond + seq_len(p_aux)]))
				score = tryCatch(
					as.numeric(get_zero_augmented_poisson_score_cpp(X_fit, y, Xzi_fit, params, is_hurdle = TRUE)),
					error = function(e) NULL
				)
				gradient_norm = if (!is.null(score) && all(is.finite(score))) sqrt(sum(score^2)) else NA_real_
				if (!is.finite(gradient_norm) || gradient_norm > 1e-6) return(NULL)
				observed_information = tryCatch(
					-as.matrix(get_zero_augmented_poisson_hessian_cpp(X_fit, y, Xzi_fit, params, is_hurdle = TRUE)),
					error = function(e) NULL
				)
				if (is.null(observed_information) || any(!is.finite(observed_information))) return(NULL)
				vcov = tryCatch(solve(observed_information), error = function(e) NULL)
				if (is.null(vcov)) return(NULL)
				param_names = c(colnames(X_fit), colnames(Xzi_fit))
				names(params) = param_names
				colnames(vcov) = rownames(vcov) = param_names
				neg_loglik = private$hurdle_poisson_neg_loglik(params, X_fit, Xzi_fit)
				list(
					coefficients = list(
						cond = stats::setNames(beta_cond, colnames(X_fit)),
						zi = stats::setNames(params[p_cond + seq_len(p_aux)], colnames(Xzi_fit))
					),
					params = params,
					vcov = vcov,
					converged = TRUE,
					hit_iteration_cap = isTRUE(fit_cond$hit_iteration_cap) || isTRUE(fit_aux$hit_iteration_cap),
					num_iter = sum(as.integer(c(fit_cond$num_iter %||% 0L, fit_aux$num_iter %||% 0L))),
					gradient_norm = gradient_norm,
					neg_ll = neg_loglik,
					neg_loglik = neg_loglik,
					observed_information = observed_information,
					fisher_information = observed_information,
					information = observed_information,
					information_type = "observed",
					hessian = -observed_information,
					componentwise_recovery = TRUE,
					component_fits = list(conditional = fit_cond, auxiliary = fit_aux),
					exception_message = component_error
				)
			},
			compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			if (zero_augmented_zip_binary_counts(private$za_description(), private$y)) {
				edi_cache_nonestimable_estimate_and_warn(self, private, "zip_only_binary_counts")
				return(NA_real_)
			}
			# Ensure we have the best design from the original data
			if (is.null(private$best_X_colnames)){
				private$shared(estimate_only = TRUE)
			}
			# If the initial fit was unavailable, preserve its typed result.
			if (is.null(private$best_X_colnames)){
				return(self$compute_estimate(estimate_only = estimate_only))
			}
			X_fit = private$build_component_matrix(private$model_formula, private$best_X_colnames, treatment_name = "treatment")
			Xzi_fit = private$build_component_matrix(private$model_formula_zero, private$best_Xzi_colnames, treatment_name = "treatment")
			# v1.0.6-TODO-140 (2): same aliased-column drop as the full fit.
			X_fit = edi_zero_augmented_drop_aliased_count_cols(self, private, X_fit)
			# v1.0.6-TODO-132: see zero_augmented_count_treatment_identified().
			if (!zero_augmented_count_treatment_identified(X_fit, private$y, j_treat = 2L)) return(NA_real_)
			# v1.0.6-TODO-140 (3): no finite hurdle count-part treatment MLE.
			if (identical(private$za_description(), "Hurdle Poisson") && zero_augmented_count_mle_infinite(X_fit, private$y, j_treat = 2L)) return(NA_real_)
			if (identical(private$za_description(), "Zero-Inflated Negative Binomial")) {
				n_params = ncol(X_fit) + ncol(Xzi_fit) + 1L
				ws_args = private$get_backend_warm_start_args(n_params)
				vc_start = ncol(X_fit) + 1L
				n_vc = ncol(Xzi_fit) + 1L
				has_vc = !is.null(private$cached_vc_params) && length(private$cached_vc_params) == n_vc && all(is.finite(private$cached_vc_params))
				fit = tryCatch(
					fast_zinb_cpp_guarded(
						X = X_fit, y = as.numeric(private$y), Xzi = Xzi_fit,
						warm_start_params = ws_args$start_params,
						warm_start_fisher_info = ws_args$warm_start_fisher_info,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = estimate_only, optimization_alg = private$optimization_alg,
						fixed_idx    = if (has_vc) as.integer(vc_start:(vc_start + n_vc - 1L)) else NULL,
						fixed_values = if (has_vc) as.numeric(private$cached_vc_params) else NULL
					),
					error = function(e) NULL
				)
				if (is.null(fit) || !isTRUE(fit$converged)) return(NA_real_)
				private$set_fit_warm_start(as.numeric(fit$params), "params")
				return(as.numeric(fit$params[2]))
			} else {
				is_hurdle = identical(private$za_description(), "Hurdle Poisson")
				n_params = ncol(X_fit) + ncol(Xzi_fit)
				ws_args = private$get_backend_warm_start_args(n_params)
					# v1.0.6-TODO-6: the guarded fitter cold-starts when the warm start
					# (the full-data fit) has its zero part on the ridge and adds the
					# pscl-start candidate (v1.0.6-TODO-103), as the full fit does.
					fit = tryCatch(
						fast_zero_augmented_poisson_cpp_guarded(
							X_fit, as.numeric(private$y), Xzi_fit,
						is_hurdle = is_hurdle,
						warm_start_params = ws_args$start_params,
						warm_start_fisher_info = ws_args$warm_start_fisher_info,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = estimate_only, optimization_alg = private$optimization_alg
						),
						error = function(e) NULL
					)
					# v1.0.6-TODO-6: the same plain cold retry the full fit makes
					# (release_v1_0_5.md TODO-4), so a replicate equals a fresh fit.
					if ((is.null(fit) || !isTRUE(fit$converged)) && !is_hurdle) {
						fit_retry = tryCatch(
							fast_zero_augmented_poisson_cpp_guarded(
								X_fit, as.numeric(private$y), Xzi_fit,
								is_hurdle = FALSE,
								smart_cold_start = FALSE,
								estimate_only = estimate_only, optimization_alg = private$optimization_alg
							),
							error = function(e) NULL
						)
						if (!is.null(fit_retry) && isTRUE(fit_retry$converged)) fit = fit_retry
					}
					if ((is.null(fit) || !isTRUE(fit$converged)) && is_hurdle) {
						fit_recovered = private$fit_hurdle_poisson_components_independently(
							X_fit, Xzi_fit, estimate_only = estimate_only
						)
						if (!is.null(fit_recovered) && isTRUE(fit_recovered$converged)) fit = fit_recovered
					}
					if (is.null(fit) || !isTRUE(fit$converged)) return(NA_real_)
					private$set_fit_warm_start(as.numeric(fit$params), "params")
					# v1.0.6-TODO-135: under a marginal estimand (ZIP / hurdle Poisson
					# only) return the g-computed functional, the scale
					# compute_estimate() and the reused worker use.
					estimand = edi_effective_estimand(private)
					if (identical(estimand, "conditional")) return(as.numeric(fit$params[2]))
					return(edi_rand_statistic_marginal_point(function() private$zero_augmented_poisson_marginal_functional(
						as.numeric(fit$params), X_fit, Xzi_fit, is_hurdle, estimand
					)))
			}
		},
		# TRUE for a zero-inflated MIXTURE (not a hurdle: there zeros come only from
		# the binary part, the likelihood factorizes and the count part keeps a finite
		# MLE) whose effective response -- rows with positive weight -- has no zeros.
		zero_inflation_is_unidentified = function(y, weights = NULL){
			desc = tryCatch(private$za_description(), error = function(e) "")
			if (!grepl("^Zero-Inflated", desc)) return(FALSE)
			y = as.numeric(y)
			keep = is.finite(y)
			if (!is.null(weights)) keep = keep & is.finite(weights) & weights > 0
			any(keep) && !any(y[keep] == 0)
		},
		# Inside resampling (bootstrap draws, parametric-bootstrap simulations) a
		# replicate with no zeros gets the non-inflated fit: the zero-inflation
		# intercept is fixed at -40 (pi ~ 4e-18) and its other coefficients at 0, which
		# is the boundary MLE and reproduces the Poisson / negative binomial fit of the
		# count part. Returns list(idx, values) for the C++ fitters' fixed_idx /
		# fixed_values (NULL when the data have zeros and nothing else is fixed);
		# `extra_idx` / `extra_values` are parameters the caller already fixes.
		zero_inflation_fixed_args = function(y, n_cond, n_zi, extra_idx = NULL, extra_values = NULL){
			if (!private$zero_inflation_is_unidentified(y)) {
				if (is.null(extra_idx)) return(NULL)
				return(list(idx = as.integer(extra_idx), values = as.numeric(extra_values)))
			}
			list(
				idx = as.integer(c(extra_idx, n_cond + seq_len(n_zi))),
				values = as.numeric(c(extra_values, -40, rep(0, n_zi - 1L)))
			)
		},
		za_description = function() stop(class(self)[1], " must implement za_description()."),
		supports_likelihood_tests = function(){
			private$za_description() %in% c(
				"Zero-Inflated Negative Binomial",
				"Zero-Inflated Poisson",
				"Hurdle Poisson"
			)
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			beta_hat_T = as.numeric(private$cached_values$beta_hat_T %||% NA_real_)[1L]
			if (!is.finite(beta_hat_T)) {
				private$invalidate_likelihood_fit("zero_augmented_poisson_treatment_missing")
				return(NULL)
			}
			X_fit = ctx$X
			Xzi_fit = ctx$Xzi
			y = as.numeric(private$y)
			j_treat = as.integer(ctx$j_treat)
			is_hurdle = isTRUE(ctx$is_hurdle)
			is_zinb = identical(private$za_description(), "Zero-Inflated Negative Binomial")
			start_len = if (is_zinb) ncol(X_fit) + ncol(Xzi_fit) + 1L else ncol(X_fit) + ncol(Xzi_fit)
			boundary_information = function(fit, information){
				information = as.matrix(information)
				if (is_zinb && isTRUE(fit$dispersion_at_poisson_boundary)) {
					k = nrow(information)
					information[k, ] = 0
					information[, k] = 0
					information[k, k] = 1
				}
				# 2026-09-07 fix (#18): the zero-inflation submodel is not
				# identified once its fitted probability has collapsed to
				# ~0 for every observation (fast_zinb.cpp's
				# zero_inflation_at_boundary reduced-fit path). Neuter the
				# entire zi coefficient block, mirroring the
				# dispersion-boundary handling above -- without this, the
				# information matrix carries near-zero rows/columns for
				# the zi block that destabilize the Wald/score tests and
				# (via the reduced fit's neg_loglik discontinuity when
				# only one of the full/null refits hits the boundary)
				# inflate the LR test's Type-I error.
				if (is_zinb && isTRUE(fit$zero_inflation_at_boundary)) {
					zi_idx = (ncol(X_fit) + 1L):(ncol(X_fit) + ncol(Xzi_fit))
					information[zi_idx, ] = 0
					information[, zi_idx] = 0
					diag(information)[zi_idx] = 1
				} else if (is_zinb && isTRUE(fit$zero_part_separation_ridge)) {
					information = zinb_ridge_limit_information(information, fit$zero_part_identified_basis, ncol(X_fit), ncol(Xzi_fit))
				}
				information
			}
			# The ordinary null fit (beta_j = delta), as fit_null() has always done it.
			ordinary_null = function(delta, start = NULL){
				warm_fisher = private$get_fit_warm_start_fisher(start_len)
				fit_from = function(warm_start_params) if (is_zinb) {
					fast_zinb_cpp_guarded(
						X = X_fit,
						y = y,
						Xzi = Xzi_fit,
						warm_start_params = warm_start_params,
						warm_start_fisher_info = warm_fisher,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = FALSE,
						optimization_alg = private$optimization_alg,
						fixed_idx = j_treat,
						fixed_values = delta
					)
				} else {
					edi_check_count_kernel_inputs("fast_zero_augmented_poisson_cpp", X_fit, y, Xzi_fit)
					fast_zero_augmented_poisson_cpp(
						X_fit,
						y,
						Xzi_fit,
						is_hurdle = is_hurdle,
						warm_start_params = warm_start_params,
						warm_start_fisher_info = warm_fisher,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = FALSE,
						optimization_alg = private$optimization_alg,
						fixed_idx = j_treat,
						fixed_values = delta
					)
				}
				fit = fit_from(start %||% private$get_fit_warm_start_for_length("params", start_len))
				# TODO-169 (2026-10-28): a start chained from the previous CI-search
				# delta can sit where the zero-inflation logits have saturated
				# (pi ~ 0, zero gradient), and the refit then "converges" there at a
				# too-high nll -- the LR/score CI stops being the inversion of the
				# test. Also refit from the full fit with element j set to delta and
				# keep the lower nll.
				# v1.0.6-TODO-240 (2026-12-15): for ZINB this refit also runs for the
				# test's own null fit (start = NULL), and calls the raw kernel. With
				# covariates in the zero formula the zero part is usually separated and
				# the full fit sits on that ridge. fast_zinb_cpp_guarded() drops a warm
				# start on the ridge (v1.0.6-TODO-6), so the refit "from the full fit"
				# had become a second cold start, and the cold start stops far below the
				# ridge (one diamonds-type dataset at delta = 0: nll 179.13 cold vs
				# 169.87 from the full fit, full nll 169.20; LR p 8e-6 vs 0.25). The CI
				# search, chained along the ridge, tracked the full-fit profile, so the
				# test rejected at 0 while the interval contained it.
				full_start = as.numeric(private$cached_mod$params %||% NULL)
				if ((!is.null(start) || is_zinb) && length(full_start) == start_len && all(is.finite(full_start))) {
					full_start[j_treat] = delta
					nll_of = function(f) {
						v = if (is.null(f)) NA_real_ else suppressWarnings(as.numeric(f[["neg_loglik"]] %||% f[["neg_ll"]] %||% NA_real_)[1L])
						if (is.finite(v)) v else Inf
					}
					alt = tryCatch(
						if (is_zinb) {
							alt_fit = fast_zinb_cpp(X = X_fit, y = y, Xzi = Xzi_fit,
								warm_start_params = full_start, warm_start_fisher_info = NULL,
								smart_cold_start = private$smart_cold_start_default, estimate_only = FALSE,
								optimization_alg = private$optimization_alg, fixed_idx = j_treat, fixed_values = delta)
							if (isTRUE(alt_fit$converged)) alt_fit else NULL
						} else fit_from(full_start),
						error = function(e) NULL
					)
					if (nll_of(alt) < nll_of(fit)) fit = alt
				}
				if (!is.null(fit) && is.null(fit$b) && is.null(fit$params) && !is.null(fit$coefficients)) {
					fit$params = as.numeric(c(fit$coefficients$cond, fit$coefficients$zi))
				}
				fit
			}
			# v1.0.6-TODO-240, DECISION-v1.0.6-TODO-240 (b): on a separated zero part the
			# tests use the ridge-limit fit (fast_zinb_ridge_limit_cpp(), see its comment in
			# fast_zinb.cpp) for the full fit and every null fit (zinb_ridge_limit_null_fit()).
			ridge_limit = if (is_zinb) zinb_ridge_limit_full_fit(private, X_fit, Xzi_fit, y, j_treat, ordinary_null) else NULL
			# v1.0.6-TODO-240 (owner request 2026-12-17): the ZINB fallbacks below evaluate at the fit's
			# params with zinb_evaluate_cpp() when a fit object lacks score / information / neg_loglik
			# (they called get_zinb_*_cpp() evaluators that no longer existed and would have errored).
			list(
				X = X_fit,
				Xzi = Xzi_fit,
				y = y,
				j = j_treat,
				full_fit = ridge_limit %||% private$cached_mod,
				fit_null = function(delta, start = NULL){
					if (is.null(ridge_limit)) return(ordinary_null(delta, start))
					zinb_ridge_limit_null_fit(ridge_limit, X_fit, Xzi_fit, y, j_treat, delta, start)
				},
				extract_start = function(fit){
					as.numeric(fit[["params"]] %||% c(as.numeric(fit[["coefficients"]][["cond"]]), as.numeric(fit[["coefficients"]][["zi"]])))
				},
				score = function(fit){
					params = as.numeric(fit[["params"]] %||% c(as.numeric(fit[["coefficients"]][["cond"]]), as.numeric(fit[["coefficients"]][["zi"]])))
					if (is_zinb) {
						as.numeric(fit[["score"]] %||% zinb_evaluate_cpp(X_fit, Xzi_fit, as.numeric(y), params)$score)
					} else {
						as.numeric(fit[["score"]] %||% get_zero_augmented_poisson_score_cpp(X_fit, y, Xzi_fit, params, is_hurdle = is_hurdle))
					}
				},
				observed_information = function(fit){
					params = as.numeric(fit[["params"]] %||% c(as.numeric(fit[["coefficients"]][["cond"]]), as.numeric(fit[["coefficients"]][["zi"]])))
					boundary_information(fit, fit[["observed_information"]] %||% (if (is_zinb) zinb_evaluate_cpp(X_fit, Xzi_fit, as.numeric(y), params)$observed_information else -get_zero_augmented_poisson_hessian_cpp(X_fit, y, Xzi_fit, params, is_hurdle)))
				},
				information = function(fit){
					params = as.numeric(fit[["params"]] %||% c(as.numeric(fit[["coefficients"]][["cond"]]), as.numeric(fit[["coefficients"]][["zi"]])))
					boundary_information(fit, fit[["information"]] %||% fit[["fisher_information"]] %||% fit[["observed_information"]] %||% (if (is_zinb) zinb_evaluate_cpp(X_fit, Xzi_fit, as.numeric(y), params)$observed_information else -get_zero_augmented_poisson_hessian_cpp(X_fit, y, Xzi_fit, params, is_hurdle)))
				},
				neg_loglik = function(fit){
					params = as.numeric(fit[["params"]] %||% c(as.numeric(fit[["coefficients"]][["cond"]]), as.numeric(fit[["coefficients"]][["zi"]])))
					if (is_zinb) {
						as.numeric(fit[["neg_loglik"]] %||% fit[["neg_ll"]] %||% zinb_evaluate_cpp(X_fit, Xzi_fit, as.numeric(y), params)$neg_loglik)
					} else {
						as.numeric(fit[["neg_loglik"]] %||% fit[["neg_ll"]] %||% fit[["mod"]][["neg_ll"]] %||% fit[["mod"]][["neg_loglik"]])
					}
				},
				# v1.1.0-TODO-174: per-subject score contributions and the HC1-type
				# meat scale used by the robust score / LR / gradient tests
				# (set_likelihood_test_variance("robust")).
				# v1.1.0-TODO-25: ZINB's per-unit scores at the fit's parameters (every parameter, the fixed tested one
				# included) come from zinb_score_contributions_cpp(), mirroring boundary_information(): the reduced ZIP
				# fit uses the Poisson-limit scores and a pinned log theta has a zero score column; a zero part fixed at
				# the zero-inflation-off boundary has zero zero-part columns. On a zero-part separation ridge (the
				# ridge-limit fits, DECISION-v1.0.6-TODO-240 (b)) or with non-finite parameters there are no per-unit
				# scores (NULL), so the robust p-value is NA and falls back to the model-based one with a recorded
				# reason (DECISION-v1.1.0-TODO-294af, whether a ridge-limit sandwich should exist, is still open).
				score_contributions = function(fit){
					params = as.numeric(fit[["params"]] %||% c(as.numeric(fit[["coefficients"]][["cond"]]), as.numeric(fit[["coefficients"]][["zi"]])))
					if (!is_zinb) return(zero_augmented_poisson_score_contributions_cpp(params, as.matrix(X_fit), as.matrix(Xzi_fit), y, is_hurdle = is_hurdle))
					if (!is.null(ridge_limit) || isTRUE(fit[["zero_part_separation_ridge"]]) || length(params) != start_len || any(!is.finite(params))) return(NULL)
					S = zinb_score_contributions_cpp(as.matrix(X_fit), as.matrix(Xzi_fit), as.numeric(y), params,
						poisson_limit = identical(fit[["reduced_model"]], "ZIP"))
					if (isTRUE(fit[["dispersion_at_poisson_boundary"]])) S[, ncol(S)] = 0
					if (isTRUE(fit[["zero_inflation_at_boundary"]])) S[, ncol(X_fit) + seq_len(ncol(Xzi_fit))] = 0
					S
				},
				# The hurdle likelihood factorizes, so the tested count-part
				# coefficient's sandwich uses only the positive-count subjects and
				# the count-part columns: scale n_pos / (n_pos - p_count). ZIP:
				# n / (n - p - q).
				# The hurdle information is block-diagonal (count part, hurdle part),
				# so the robust variance of the count-part coefficient needs only the
				# count block.
				robust_parameter_block = if (is_hurdle) seq_len(ncol(X_fit)) else NULL,
				robust_meat_scale = function(fit){
					if (is_hurdle) {
						n_eff = sum(y > 0)
						k = ncol(X_fit)
					} else if (is_zinb) {
						# v1.1.0-TODO-25: n / (n - k) over the ZINB parameters the fit has not pinned at a boundary
						n_eff = length(y)
						k = ncol(X_fit) + (if (isTRUE(fit[["zero_inflation_at_boundary"]])) 0L else ncol(Xzi_fit)) +
							(if (isTRUE(fit[["dispersion_at_poisson_boundary"]])) 0L else 1L)
					} else {
						n_eff = length(y)
						k = ncol(X_fit) + ncol(Xzi_fit)
					}
					if (n_eff > k) n_eff / (n_eff - k) else NA_real_
				}
			)
		},
		supports_robust_likelihood_tests = function(){
			# v1.1.0-TODO-294 plan TODO-25: also the negative-binomial variants listed in
			# EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES (hurdle NegBin and, v1.1.0-TODO-25, ZINB; per-unit scores from
			# their C++ exports at given parameters)
			isTRUE(private$supports_likelihood_tests()) &&
				(private$za_description() %in% c("Zero-Inflated Poisson", "Hurdle Poisson") ||
					length(edi_lik_variance_entry(class(self))$robust_tests) > 0L)
		},
		predictors_df = function(){
			if (ncol(as.matrix(private$get_X())) > 0){
				full_X = private$create_design_matrix()
				X_model = full_X[, -1, drop = FALSE]
				colnames(X_model)[1] = "w"
				as.data.frame(X_model)
			} else {
				data.frame(w = private$w)
			}
		},
		# v1.1.0-TODO-321: case-weighted native fit for the bootstrap refits (replaces
		# the glmmTMB weighted fit). Rows with zero weight are dropped; the ZIP / hurdle
		# fit goes through fast_zero_augmented_poisson_cpp_guarded() and the ZINB fit
		# through fast_zinb_cpp_guarded(), the same multi-start guards as the unweighted
		# fit, with the weights passed to the kernel. A zero-inflated mixture whose
		# positive-weight rows have no zeros gets the non-inflated fit (zero part fixed
		# at the boundary, as zero_inflation_fixed_args() does inside resampling).
		# Returns the fit with $params and $se_treatment (NA unless !estimate_only), or
		# NULL when the fit errors, does not converge, or has a non-finite treatment
		# coefficient.
		fit_zero_augmented_weighted_native = function(X_fit, Xzi_fit, weights, estimate_only = TRUE){
			weights = as.numeric(weights)
			keep = is.finite(weights) & weights > 0
			if (!any(keep)) return(NULL)
			X_k = X_fit[keep, , drop = FALSE]
			Xzi_k = Xzi_fit[keep, , drop = FALSE]
			y_k = as.numeric(private$y)[keep]
			w_k = weights[keep]
			desc = private$za_description()
			is_zinb = identical(desc, "Zero-Inflated Negative Binomial")
			is_hurdle = identical(desc, "Hurdle Poisson")
			zi_fix = private$zero_inflation_fixed_args(y_k, ncol(X_k), ncol(Xzi_k))
			private$cached_values$zero_inflation_fallback = if (!is.null(zi_fix)) TRUE else NULL
			n_params = ncol(X_k) + ncol(Xzi_k) + as.integer(is_zinb)
			ws_args = private$get_backend_warm_start_args(n_params)
			fit = tryCatch(
				if (is_zinb) {
					fast_zinb_cpp_guarded(
						X = X_k, y = y_k, Xzi = Xzi_k,
						warm_start_params = ws_args$start_params,
						warm_start_fisher_info = ws_args$warm_start_fisher_info,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = estimate_only, optimization_alg = private$optimization_alg,
						fixed_idx = zi_fix$idx, fixed_values = zi_fix$values,
						weights = w_k
					)
				} else {
					fast_zero_augmented_poisson_cpp_guarded(
						X_k, y_k, Xzi_k,
						is_hurdle = is_hurdle,
						warm_start_params = ws_args$start_params,
						warm_start_fisher_info = ws_args$warm_start_fisher_info,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = estimate_only, optimization_alg = private$optimization_alg,
						fixed_idx = zi_fix$idx, fixed_values = zi_fix$values,
						weights = w_k
					)
				},
				error = function(e) NULL
			)
			# The warm start (the full-data fit) or the class's optimizer can leave a reweighted ZIP / ZINB
			# fit at a worse local maximum that the guards do not flag (stress set: weighted negative
			# log-likelihood 36.9 vs 30.6). For the mixtures, also fit from the cold start with the class's
			# optimizer and with L-BFGS, and keep the highest weighted likelihood.
			if (!is_hurdle) {
				weighted_nll = function(f) {
					if (is.null(f) || !isTRUE(f$converged)) return(Inf)
					v = if (is_zinb) zinb_neg_loglik_r(f$params, X_k, Xzi_k, y_k, zi_off = isTRUE(f$zero_inflation_at_boundary), weights = w_k)
						else zip_neg_loglik_r(f$params, X_k, Xzi_k, y_k, weights = w_k)
					if (is.finite(v)) v else Inf
				}
				best = weighted_nll(fit)
				for (alg in unique(c(private$optimization_alg %||% "lbfgs", "lbfgs"))) {
					cold = tryCatch(
						if (is_zinb) {
							fast_zinb_cpp_guarded(X = X_k, y = y_k, Xzi = Xzi_k,
								smart_cold_start = private$smart_cold_start_default,
								estimate_only = estimate_only, optimization_alg = alg,
								fixed_idx = zi_fix$idx, fixed_values = zi_fix$values, weights = w_k)
						} else {
							fast_zero_augmented_poisson_cpp_guarded(X_k, y_k, Xzi_k, is_hurdle = FALSE,
								smart_cold_start = private$smart_cold_start_default,
								estimate_only = estimate_only, optimization_alg = alg,
								fixed_idx = zi_fix$idx, fixed_values = zi_fix$values, weights = w_k)
						},
						error = function(e) NULL
					)
					v = weighted_nll(cold)
					if (v < best - 1e-8) {
						fit = cold
						best = v
					}
				}
			}
			if (is.null(fit) || !isTRUE(fit$converged)) return(NULL)
			params = as.numeric(fit$params)
			if (length(params) < 2L || !is.finite(params[2L])) return(NULL)
			fit$se_treatment = NA_real_
			if (!estimate_only) {
				vc = fit$vcov
				if (is.null(vc)) {
					info = fit$observed_information %||% fit$information %||% fit$fisher_information
					vc = if (is.matrix(info)) tryCatch(solve(info), error = function(e) NULL) else NULL
				}
				if (is.matrix(vc) && nrow(vc) >= 2L && is.finite(vc[2L, 2L]) && vc[2L, 2L] > 0) {
					fit$se_treatment = sqrt(vc[2L, 2L])
				}
			}
			fit
		},
			generate_mod = function(estimate_only = FALSE){
				private$cached_values$likelihood_test_context = NULL
				private$cached_values$model_fit_fallback = NULL
				private$cached_values$model_fit_failure = NULL
				private$cached_values$summary_table = NULL
				private$cached_values$zero_part_nonestimable_reason = NULL
				if (zero_augmented_zip_binary_counts(private$za_description(), private$y)) {
					edi_cache_nonestimable_estimate_and_warn(self, private, "zip_only_binary_counts")
					return(NULL)
				}
				X_full = private$build_component_matrix(private$model_formula, treatment_name = "w")
				if (is.null(X_full)){
					private$cache_nonestimable_estimate("zero_augmented_poisson_design_unusable")
					return(NULL)
				}
				# v1.0.6-TODO-80: best_X_colnames is reduced once on the full data, and the
				# reusable bootstrap/jackknife worker restores it on every draw. On a draw
				# where a cached column is constant or collinear (e.g. a stratum dummy on a
				# leave-one-block-out draw), the hardened X_full above has already dropped
				# it, so the cached set no longer fits this sample: reduce afresh, as a
				# refit on the same rows does. X_full is full rank after hardening, so a
				# cached set it still contains is a valid reduction.
				if (!is.null(private$best_X_colnames) && !all(private$best_X_colnames %in% colnames(X_full))) {
					private$best_X_colnames = NULL
				}
				if (is.null(private$best_X_colnames)) {
					res_reduced = private$reduce_design_matrix_preserving_treatment(X_full)
					X_fit = res_reduced$X
					if (is.null(X_fit)){
						private$cache_nonestimable_estimate("zero_augmented_poisson_design_unusable")
					return(NULL)
				}
				colnames(X_fit) = colnames(X_full)[res_reduced$keep]
				private$best_X_colnames = setdiff(colnames(X_fit), c("(Intercept)", "w"))
				} else {
					X_fit = private$build_component_matrix(private$model_formula, private$best_X_colnames, treatment_name = "w")
				}
				Xzi_full = private$build_component_matrix(private$model_formula_zero, treatment_name = "w")
				if (is.null(Xzi_full)){
					private$cache_nonestimable_estimate("zero_augmented_poisson_aux_design_unusable")
					return(NULL)
				}
				if (!is.null(private$best_Xzi_colnames) && !all(private$best_Xzi_colnames %in% colnames(Xzi_full))) {
					private$best_Xzi_colnames = NULL
				}
				if (is.null(private$best_Xzi_colnames)) {
					res_zi = private$reduce_design_matrix_preserving_treatment(Xzi_full)
					Xzi_fit = res_zi$X
					if (is.null(Xzi_fit)){
						private$cache_nonestimable_estimate("zero_augmented_poisson_aux_design_unusable")
					return(NULL)
				}
				colnames(Xzi_fit) = colnames(Xzi_full)[res_zi$keep]
				private$best_Xzi_colnames = setdiff(colnames(Xzi_fit), c("(Intercept)", "w"))
				} else {
					Xzi_fit = private$build_component_matrix(private$model_formula_zero, private$best_Xzi_colnames, treatment_name = "w")
				}
				# v1.0.6-TODO-140 (2): drop count-part covariates aliased on the
				# positive rows, as glm does (warns once, never inside resampling).
				X_fit = edi_zero_augmented_drop_aliased_count_cols(self, private, X_fit, warn = TRUE)
				# v1.0.6-TODO-132: a count-part treatment coefficient the positive rows do
				# not identify is not estimable; fitting would just return the warm start.
				if (!zero_augmented_count_treatment_identified(X_fit, private$y, j_treat = 2L)) {
					private$invalidate_likelihood_fit("zero_augmented_count_treatment_unidentified")
					return(NULL)
				}
				# v1.0.6-TODO-140 (3): a hurdle count part whose positive counts all equal
				# 1 in an arm has no finite treatment MLE; NA with a recorded reason and
				# one edi_procedure_na_warning (silent inside resampling).
				if (identical(private$za_description(), "Hurdle Poisson")) {
					inf_arms = zero_augmented_count_mle_infinite_arms(X_fit, private$y, j_treat = 2L)
					if (length(inf_arms)) {
						private$invalidate_likelihood_fit("hurdle_count_mle_not_finite")
						edi_warn_hurdle_count_mle_not_finite(self, private, inf_arms)
						return(NULL)
					}
				}
				out = list()
				private$cached_values$zero_inflation_fallback = NULL
				zi_fix = private$zero_inflation_fixed_args(private$y, ncol(X_fit), ncol(Xzi_fit))
				if (!is.null(zi_fix)) private$cached_values$zero_inflation_fallback = TRUE
			if (identical(private$za_description(), "Zero-Inflated Negative Binomial")) {
				n_params = ncol(X_fit) + ncol(Xzi_fit) + 1L
				ws_args = private$get_backend_warm_start_args(n_params)
				fit_error = NULL
				fit = tryCatch(
					fast_zinb_cpp_guarded(
						X = X_fit, y = as.numeric(private$y), Xzi = Xzi_fit,
						warm_start_params = ws_args$start_params,
						warm_start_fisher_info = ws_args$warm_start_fisher_info,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = estimate_only, optimization_alg = private$optimization_alg,
						fixed_idx = zi_fix$idx, fixed_values = zi_fix$values
					),
					error = function(e){
						fit_error <<- conditionMessage(e)
						NULL
					}
				)
				if (is.null(fit) || !isTRUE(fit$converged)) {
					private$cached_values$model_fit_failure = private$zero_augmented_failed_fit_diagnostics(
						fit %||% list(), exception_message = fit_error
					)
					private$invalidate_likelihood_fit("zinb_fit_unavailable")
					return(NULL)
				}
				beta_hat_T = as.numeric(fit$params[2])
				if (!is.finite(beta_hat_T)) {
					private$invalidate_likelihood_fit("zinb_treatment_missing")
					return(NULL)
				}

				private$clear_nonestimable_state()
				private$cached_mod = fit
				private$set_fit_warm_start(as.numeric(fit$params), "params")
				vc_vals = as.numeric(fit$params[(ncol(X_fit) + 1L):length(fit$params)])
				if (all(is.finite(vc_vals))) private$cached_vc_params = vc_vals

				private$cached_values$likelihood_test_context = list(
					X = X_fit,
					Xzi = Xzi_fit,
					j_treat = 2L,
					is_hurdle = FALSE
				)
				# v1.0.7-TODO-137: the Wald SE first, so the summary shows it.
				se = NULL
				if (!estimate_only) {
					# v1.1.0-TODO-294 TODO-5 (the ZINB fix): the ZINB class's own SE is the model-based inverse
					# information (registry robust_se_current "classical"). It used to try the Poisson-only score
					# sandwich (zero_augmented_sandwich_se()), whose parameter count never matches a ZINB fit's
					# (log theta), and fell back here silently. The robust SE is edi_wald(se = "HC0" / "HC1"), from
					# fast_zinb_cpp()'s full ZINB per-unit scores (private$wald_likelihood_parts()).
					se = private$safe_zero_augmented_vcov_se(fit, j_treat = 2L, X_fit = X_fit)
				}
				private$record_zero_augmented_fit_summary(
					fit = fit,
					X_full = X_full,
					Xzi_full = Xzi_full,
					X_fit = X_fit,
					Xzi_fit = Xzi_fit,
					is_hurdle = FALSE,
					se_treat = se
				)
				# v1.0.7-TODO-137: an estimate-only fit has no Wald SE, so cache no
				# table; get_summary() then refits with SEs instead of showing SEs
				# that disagree with the Wald CI.
				if (estimate_only) private$cached_values$summary_table = NULL
				# v1.0.6-TODO-103: separated zero part -> NA zero rows + one warning.
				edi_zero_augmented_flag_zero_part_separation(self, private, fit, X_fit, Xzi_fit, is_hurdle = FALSE, is_zinb = TRUE)
				out$beta_hat_T = beta_hat_T
				if (!estimate_only) {
					out$ssq_b_j = if (is.finite(se) && se > 0) se^2 else NA_real_
					# DECISION-v1.1.0-TODO-326b: on a zero-part separation ridge whose count part is not
					# identified either, the kernel returns no covariance; say so.
					if (!is.finite(out$ssq_b_j) && identical(fit$covariance_type, "zero_part_separated_count_unidentified")) {
						out$se_na_reason = "zero_part_separated_count_unidentified"
					}
				}
				out$params = as.numeric(fit$params)
				out$neg_loglik = fit$neg_loglik %||% fit$neg_ll
				out$fisher_information = fit$fisher_information
				out$information_invertible = fit$information_invertible %||% NA
				out$mod = fit
			} else {
				is_hurdle = identical(private$za_description(), "Hurdle Poisson")
				n_params = ncol(X_fit) + ncol(Xzi_fit)
				ws_args = private$get_backend_warm_start_args(n_params)
				fit_error = NULL
				# v1.0.6-TODO-6 / v1.0.6-TODO-103: see fast_zero_augmented_poisson_cpp_guarded().
				fit = tryCatch(
					fast_zero_augmented_poisson_cpp_guarded(
						X_fit, as.numeric(private$y), Xzi_fit,
						is_hurdle = is_hurdle,
						warm_start_params = ws_args$start_params,
						warm_start_fisher_info = ws_args$warm_start_fisher_info,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = estimate_only, optimization_alg = private$optimization_alg,
						fixed_idx = zi_fix$idx, fixed_values = zi_fix$values
					),
					error = function(e){
						fit_error <<- conditionMessage(e)
						NULL
					}
				)
				if (is.null(fit) || !isTRUE(fit$converged)) {
					private$cached_values$model_fit_failure = private$zero_augmented_failed_fit_diagnostics(
						fit %||% list(), exception_message = fit_error
					)
					if (!is_hurdle) {
						# 2026-10-22 (release_v1_0_5.md TODO-4): the default
						# Newton->LBFGS fit can stall just above the gradient
						# tolerance from the smart cold start (|grad| ~5e-8 vs
						# 1e-8, params already equal to pscl's to 6 digits) and
						# be flagged unconverged; one cold retry from the plain
						# start (no warm start, smart_cold_start = FALSE)
						# converges (|grad| ~1e-9..1e-12). Mirrors the hurdle
						# recovery below.
						fit_retry = tryCatch(
							fast_zero_augmented_poisson_cpp_guarded(
								X_fit, as.numeric(private$y), Xzi_fit,
								is_hurdle = FALSE,
								warm_start_params = NULL,
								warm_start_fisher_info = NULL,
								smart_cold_start = FALSE,
								estimate_only = estimate_only, optimization_alg = private$optimization_alg,
								fixed_idx = zi_fix$idx, fixed_values = zi_fix$values
							),
							error = function(e) NULL
						)
						if (!is.null(fit_retry) && isTRUE(fit_retry$converged)) {
							private$cached_values$model_fit_failure$recovered_by = "plain_cold_start_retry"
							fit = fit_retry
						}
					}
					if (is_hurdle) {
						fit_recovered = private$fit_hurdle_poisson_components_independently(
							X_fit, Xzi_fit, estimate_only = estimate_only
						)
						if (!is.null(fit_recovered) && isTRUE(fit_recovered$converged)) {
							private$cached_values$model_fit_failure$recovered_by = "independent_full_model_components"
							fit = fit_recovered
						}
					}
				}
					if (is.null(fit) || !isTRUE(fit$converged)) {
						private$invalidate_likelihood_fit("zero_augmented_poisson_fit_unavailable")
						return(NULL)
				}
				beta_hat_T = as.numeric(fit$params[2])
				if (!is.finite(beta_hat_T)) {
					private$invalidate_likelihood_fit("zero_augmented_poisson_treatment_missing")
					return(NULL)
				}

				private$clear_nonestimable_state()
				# 2026-08-23 (marginal_estimand_report.md TODO-5): stash the
				# design matrices and is_hurdle flag on the cached fit itself
				# (same pattern as ZOIB's mod$X/mod$X_zero_one, TODO-4) so the
				# marginal-estimand post-fit path can rebuild the mean
				# function and its delta-method gradient without a refit.
				fit$X_fit = X_fit
				fit$Xzi_fit = Xzi_fit
				fit$is_hurdle = is_hurdle
				private$cached_mod = fit
				full_params = as.numeric(fit$params)
				private$set_fit_warm_start(full_params, "params")

				private$cached_values$likelihood_test_context = list(
					X = X_fit,
					Xzi = Xzi_fit,
					j_treat = 2L,
					is_hurdle = is_hurdle
				)
				# v1.0.7-TODO-137: the Wald (sandwich) SE and its covariance first, so
				# the summary's SE column is the one the Wald CI / p-value use.
				se = NULL
				vcov_wald = NULL
				if (!estimate_only) {
					se = private$zero_augmented_sandwich_se(fit, X_fit, Xzi_fit, j_treat = 2L, is_hurdle = is_hurdle)
					if (is.finite(se) && se > 0) {
						vcov_wald = private$zero_augmented_poisson_sandwich_vcov_full(fit, X_fit, Xzi_fit, is_hurdle = is_hurdle)
					} else {
						se = private$safe_zero_augmented_vcov_se(fit, j_treat = 2L, X_fit = X_fit)
					}
				}
				private$record_zero_augmented_fit_summary(
					fit = fit,
					X_full = X_full,
					Xzi_full = Xzi_full,
					X_fit = X_fit,
					Xzi_fit = Xzi_fit,
					is_hurdle = is_hurdle,
					se_vcov = vcov_wald,
					se_treat = se
				)
				# v1.0.7-TODO-137: see the ZINB branch above.
				if (estimate_only) private$cached_values$summary_table = NULL
				# v1.0.6-TODO-103: separated zero part -> NA zero rows + one warning.
				edi_zero_augmented_flag_zero_part_separation(self, private, fit, X_fit, Xzi_fit, is_hurdle = is_hurdle)
				out$beta_hat_T = beta_hat_T
				# 2026-08-23 (marginal_estimand_report.md TODO-5, wiring pass):
				# also stash beta_hat_T/ssq_b_j directly onto fit (== private$
				# cached_mod), mirroring ZOIB's mod$beta_hat_T/mod$ssq_b_2
				# (TODO-4) -- lets compute_estimate() re-derive the conditional
				# point/SE from private$cached_mod alone (no refit) after a
				# marginal-estimand computation has overwritten private$
				# cached_values$beta_hat_T/s_beta_hat_T, fixing the same
				# shared()-short-circuit-guard staleness-on-toggle bug ZOIB's
				# own compute_estimate() comment documents.
				fit$beta_hat_T = beta_hat_T
				if (!estimate_only) {
					out$ssq_b_j = if (is.finite(se) && se > 0) se^2 else NA_real_
					fit$ssq_b_j = out$ssq_b_j
				}
				out$params = full_params
				out$fisher_information = fit$fisher_information
				out$information_invertible = fit$information_invertible %||% NA
				out$mod = fit
			}
			out
		},
		supports_lik_ratio_param_bootstrap = function(){
			private$za_description() %in% c(
				"Zero-Inflated Negative Binomial",
				"Zero-Inflated Poisson",
				"Hurdle Poisson"
			)
		},
		supports_lik_ratio_param_bootstrap_confidence_interval = function(){
			FALSE
		},
		simulate_under_lik_null = function(spec, delta, null_fit){
			is_zinb   = identical(private$za_description(), "Zero-Inflated Negative Binomial")
			is_hurdle = identical(private$za_description(), "Hurdle Poisson")
			X   = spec$X
			Xzi = spec$Xzi
			j   = spec$j
			n   = nrow(X)
			if (is_zinb) {
				p_null = as.numeric(null_fit$params)
				b_cond = p_null[seq_len(ncol(X))]
				b_zi   = p_null[ncol(X) + seq_len(ncol(Xzi))]
			} else {
				b_cond = as.numeric(null_fit$coefficients$cond)
				b_zi   = as.numeric(null_fit$coefficients$zi)
			}
			lambda = exp(pmin(as.numeric(X %*% b_cond), 20))
			pi     = plogis(as.numeric(Xzi %*% b_zi))
			if (is_zinb){
				full_params = as.numeric(null_fit$params)
				theta = exp(min(full_params[length(full_params)], 15))
				if (!is.finite(theta) || theta <= 0) return(NULL)
				u = rbinom(n, 1L, pi)
				counts = rnbinom(n, size = theta, mu = lambda)
				y_sim = as.integer(ifelse(u == 1L, 0L, counts))
			} else if (is_hurdle){
				p0 = ppois(0, lambda)
				u  = rbinom(n, 1L, pi)
				y_pos = as.integer(qpois(p0 + (1 - p0) * runif(n), lambda))
				y_pos = pmax(y_pos, 1L)
				y_sim = as.integer(ifelse(u == 1L, 0L, y_pos))
			} else {
				u = rbinom(n, 1L, pi)
				y_sim = as.integer(ifelse(u == 1L, 0L, rpois(n, lambda)))
			}
			n_params = if (is_zinb) ncol(X) + ncol(Xzi) + 1L else ncol(X) + ncol(Xzi)
			# A simulated response with no zeros gets the non-inflated fit (both the
			# full and the null refit), never a dropped replicate.
			sim_fix = private$zero_inflation_fixed_args(y_sim, ncol(X), ncol(Xzi))
			full_res = tryCatch(
				if (is_zinb) {
					fast_zinb_cpp_guarded(
						X = X, y = as.numeric(y_sim), Xzi = Xzi,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = FALSE,
						optimization_alg = private$optimization_alg,
						fixed_idx = sim_fix$idx, fixed_values = sim_fix$values
					)
				} else {
					fast_zero_augmented_poisson_cpp_guarded(
						X, as.numeric(y_sim), Xzi,
						is_hurdle = is_hurdle,
						smart_cold_start = private$smart_cold_start_default,
						estimate_only = FALSE,
						optimization_alg = private$optimization_alg,
						fixed_idx = sim_fix$idx, fixed_values = sim_fix$values
					)
				},
				error = function(e) NULL
			)
			if (is.null(full_res) || !isTRUE(full_res$converged)) return(NULL)
			beta_j = if (is_zinb) as.numeric(full_res$params[j]) else as.numeric(full_res$coefficients$cond[j])
			if (!is.finite(beta_j)) return(NULL)
			if (is.null(full_res$params) && !is.null(full_res$coefficients)){
				full_res$params = as.numeric(c(full_res$coefficients$cond, full_res$coefficients$zi))
			}
			# v1.0.6-TODO-132 / v1.0.6-TODO-140 (3): a simulated hurdle response whose positive rows
			# do not identify the count-part treatment coefficient, or put it at
			# infinity, has no usable estimate: the parametric-bootstrap ESTIMATE
			# replicate reads params[j] and counts it as a failed refit. The LR
			# replicate only uses the two neg-log-likelihoods, whose supremum stays
			# finite, so it is unchanged.
			if (is_hurdle && length(full_res$params) >= j &&
				(!zero_augmented_count_treatment_identified(X, y_sim, j_treat = j) ||
					zero_augmented_count_mle_infinite(X, y_sim, j_treat = j))) {
				full_res$params[j] = NA_real_
			}
			list(
				worker_data = list(y = as.numeric(y_sim)),
				full_fit = full_res,
				fit_null = function(d, start = NULL){
					ws = start %||% private$get_fit_warm_start_for_length("params", n_params)
					null_fix = private$zero_inflation_fixed_args(y_sim, ncol(X), ncol(Xzi), extra_idx = j, extra_values = d)
					fit = tryCatch(
						if (is_zinb) {
							fast_zinb_cpp_guarded(
								X = X, y = as.numeric(y_sim), Xzi = Xzi,
								warm_start_params = ws,
								smart_cold_start = private$smart_cold_start_default,
								estimate_only = FALSE,
								optimization_alg = private$optimization_alg,
								fixed_idx = null_fix$idx, fixed_values = null_fix$values
							)
						} else {
							fast_zero_augmented_poisson_cpp_guarded(
								X, as.numeric(y_sim), Xzi,
								is_hurdle = is_hurdle,
								warm_start_params = ws,
								smart_cold_start = private$smart_cold_start_default,
								estimate_only = FALSE,
								optimization_alg = private$optimization_alg,
								fixed_idx = null_fix$idx, fixed_values = null_fix$values
							)
						},
						error = function(e) NULL
					)
					if (!is.null(fit) && is.null(fit$params) && !is.null(fit$coefficients)){
						fit$params = as.numeric(c(fit$coefficients$cond, fit$coefficients$zi))
					}
					fit
				},
				neg_loglik = function(fit){
					params = as.numeric(fit[["params"]] %||% c(as.numeric(fit[["coefficients"]][["cond"]]), as.numeric(fit[["coefficients"]][["zi"]])))
					if (is_zinb){
						as.numeric(fit[["neg_loglik"]] %||% fit[["neg_ll"]] %||% zinb_evaluate_cpp(X, Xzi, as.numeric(y_sim), params)$neg_loglik)
					} else {
						as.numeric(fit[["neg_loglik"]] %||% fit[["neg_ll"]])
					}
				}
			)
		},
		# @description Compute the zero-augmented count-model asymptotic confidence
		#   interval for the conditional treatment coefficient by the test chosen
		#   with the call's test (\code{edi_asymp(test = )}) (score, gradient, likelihood-ratio or
		#   Bartlett-corrected likelihood-ratio inversion: the same interval as the
		#   matching \code{compute_<type>_confidence_interval()}).
		#   The default Wald interval is \code{NA}, with
		#   the reason recorded and an \code{edi_wald_unavailable_warning}, when a
		#   stable model standard error is unavailable (no bootstrap is substituted). See
		#   \code{\link[EDI:InferenceCountLikelihood]{InferenceCountLikelihood}}.
		# @param alpha The significance level (default 0.05).
		# @return A named numeric vector of length 2 (the percentiles \code{alpha/2} and \code{1 - alpha/2}, in percent, as names), from the procedure chosen with the call's test (\code{edi_asymp(test = )}). Both bounds are \code{NA} when the model standard error is unavailable
		#   (Wald: reason recorded, with an \code{edi_wald_unavailable_warning}, and no bootstrap is substituted) or when the fit is not estimable.
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			if (private$mark_count_likelihood_block_asymp_nonestimable()) {
				return(private$count_likelihood_missing_ci(alpha))
			}
			# v1.0.6-TODO-230: honor edi_asymp(test = ) (this always returned Wald).
			if (!identical(edi_call_testing_type(private), "wald")) {
				return(za_count_asymp_by_testing_type(self, private, ci = TRUE, value = alpha))
			}
			private$shared()
			se = private$get_standard_error()
			if (is.finite(se) && se > 0) {
				private$cached_values$s_beta_hat_T = se
			}
			if (!is.finite(private$cached_values$s_beta_hat_T) || private$cached_values$s_beta_hat_T <= 0){
				# v1.0.6-TODO-225: a Wald request gets Wald or NA, never the bootstrap
				# interval this used to substitute (see edi_wald_unavailable_na()).
				return(edi_wald_unavailable_na(self, private, alpha = alpha, reason = edi_wald_se_na_reason(private)))
			}
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Compute the zero-augmented count-model asymptotic two-sided
		#   p-value for the conditional treatment coefficient by the test chosen with
		#   the call's test (\code{edi_asymp(test = )}) (the same p-value as the matching
		#   \code{compute_<type>_two_sided_pval()}). The default
		#   Wald p-value is \code{NA}, with
		#   the reason recorded and an \code{edi_wald_unavailable_warning}, when a
		#   stable model standard error is unavailable (no bootstrap is substituted). See
		#   \code{\link[EDI:InferenceCountLikelihood]{InferenceCountLikelihood}}.
		# @param delta The null treatment effect (default 0).
		# @return A numeric scalar two-sided p-value in \eqn{[0, 1]} from the procedure chosen with the call's test (\code{edi_asymp(test = )}), or \code{NA_real_} when it is unavailable
		#   (Wald: reason recorded, with an \code{edi_wald_unavailable_warning}, and no bootstrap is substituted) or when the fit is not estimable.
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
			# v1.0.6-TODO-230: see compute_asymp_confidence_interval().
			if (!identical(edi_call_testing_type(private), "wald")) {
				return(za_count_asymp_by_testing_type(self, private, ci = FALSE, value = delta))
			}
			private$shared()
			se = private$get_standard_error()
			if (is.finite(se) && se > 0) {
				private$cached_values$s_beta_hat_T = se
			}
			if (!is.finite(private$cached_values$s_beta_hat_T) || private$cached_values$s_beta_hat_T <= 0){
				# v1.0.6-TODO-225: see compute_asymp_confidence_interval().
				return(edi_wald_unavailable_na(self, private, reason = edi_wald_se_na_reason(private)))
			}
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		},
		# @description Report that the jackknife estimate is unavailable for zero-augmented (hurdle and
		#   zero-inflated) count fits, because delete-one refits of these mixture models are unstable. No
		#   refits are run; this override signals the unsupported-procedure condition (reason
		#   \code{"zero_augmented_poisson_jackknife_not_supported"}). See
		#   \code{\link[EDI:InferenceJackknife]{InferenceJackknife}} for the contract of the
		#   supported jackknife.
		# @param unit Deletion unit; ignored here because no refits are run. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		estimate_type_jackknife_bc = function(unit = "auto"){
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Report that the jackknife bias estimate is unavailable for zero-augmented (hurdle and
		#   zero-inflated) count fits, because delete-one refits of these mixture models are
		#   unstable. No refits are run; this override signals the unsupported-procedure condition
		#   (reason \code{"zero_augmented_poisson_jackknife_not_supported"}). See
		#   \code{\link[EDI:InferenceJackknife]{InferenceJackknife}} for the contract of the
		#   supported jackknife.
		# @param unit Deletion unit; ignored here because no refits are run. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		estimate_type_jackknife_bias = function(unit = "auto"){
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Report that the jackknife standard error is unavailable for zero-augmented (hurdle and
		#   zero-inflated) count fits, because delete-one refits of these mixture models are
		#   unstable. No refits are run; this override signals the unsupported-procedure condition
		#   (reason \code{"zero_augmented_poisson_jackknife_not_supported"}). See
		#   \code{\link[EDI:InferenceJackknife]{InferenceJackknife}} for the contract of the
		#   supported jackknife.
		# @param unit Deletion unit; ignored here because no refits are run. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		compute_jackknife_std_error_private = function(unit = "auto"){
			edi_estimate_type_gate(self, private, "other", "compute_jackknife_std_error")
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Report that the jackknife Wald two-sided p-value is unavailable for zero-augmented
		#   (hurdle and zero-inflated) count fits, because delete-one refits of these mixture models
		#   are unstable. No refits are run; this override signals the unsupported-procedure
		#   condition (reason \code{"zero_augmented_poisson_jackknife_not_supported"}). See
		#   \code{\link[EDI:InferenceJackknife]{InferenceJackknife}} for the contract of the
		#   supported jackknife.
		# @param delta Null treatment-effect value; ignored here. Default 0.
		# @param unit Deletion unit; ignored here because no refits are run. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		compute_jackknife_wald_two_sided_pval_private = function(delta = 0, unit = "auto"){
			edi_estimate_type_gate(self, private, "other", "compute_jackknife_wald_two_sided_pval")
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Report that the jackknife Wald confidence interval is unavailable for zero-augmented
		#   (hurdle and zero-inflated) count fits, because delete-one refits of these mixture models
		#   are unstable. No refits are run; this override signals the unsupported-procedure
		#   condition (reason \code{"zero_augmented_poisson_jackknife_not_supported"}). See
		#   \code{\link[EDI:InferenceJackknife]{InferenceJackknife}} for the contract of the
		#   supported jackknife.
		# @param alpha Significance level, used only to label the returned interval. Default 0.05.
		# @param unit Deletion unit; ignored here because no refits are run. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		compute_jackknife_wald_confidence_interval_private = function(alpha = 0.05, unit = "auto"){
			edi_estimate_type_gate(self, private, "other", "compute_jackknife_wald_confidence_interval")
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Nonparametric-bootstrap two-sided p-value; see
		#   \code{\link[EDI:InferenceNonParamBootstrap]{InferenceNonParamBootstrap}}.
		# @param delta Null treatment-effect value. Default 0.
		# @param B Number of bootstrap replicates. Default 501.
		# @param type Bootstrap p-value type; \code{"bca"} is not supported here
		#   (it needs jackknife refits) and returns \code{NA}.
		# @param na.rm Whether to drop non-finite replicates. Default \code{TRUE}.
		# @param show_progress A flag indicating whether a progress bar should be displayed.
		# @param min_number_usable_samples Minimum number of finite replicates. Default 5.
		# @param min_fraction_usable_samples Minimum fraction of the \code{B} replicates that must
		#   be finite when \code{na.rm = TRUE}. Default 0.95; below it the p-value is \code{NA} with reason
		#   \code{"bootstrap_too_few_valid_replicates_fraction"}. \code{0} turns the check off.
		# @param reimpute_missing_vals_each_resample Missing covariate values in the resamples: \code{FALSE}
		#   (default) keeps the design's original imputation in every resample, \code{TRUE} re-runs it per
		#   resample. See \code{InferenceNonParamBootstrap$compute_bootstrap_confidence_interval}.
		# @param alternative \code{"two.sided"} (default), \code{"greater"} (H1: effect > \code{delta}) or
		#   \code{"less"}. A one-sided p-value is the single tail of the signed statistic,
		#   (1 + count) / (1 + B) for the percentile and studentized types and the BCa-adjusted normal
		#   tail for \code{"bca"}; \code{"symmetric"} has none (v1.1.0-TODO-299, plan §4b).
		# @param bootstrap_type Optional resampling scheme (\code{NULL}, \code{"within_blocks"} or
		#   \code{"resample_blocks"}); see \code{approximate_bootstrap_distribution_beta_hat_T()}.
		# @return A numeric scalar nonparametric-bootstrap two-sided p-value in \eqn{[0, 1]}, or \code{NA_real_} when too few bootstrap replicates are finite
		#   or when \code{type = "bca"} (unsupported here).
		compute_bootstrap_two_sided_pval_private = function(delta = 0, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL){
			edi_estimate_type_gate(self, private, "other", "compute_bootstrap_two_sided_pval")
			if (za_unsupported_bootstrap_type(self, type)) return(NA_real_)
			private$nonparam_boot_compute_bootstrap_two_sided_pval(delta = delta, B = B, type = type, na.rm = na.rm, show_progress = show_progress, min_number_usable_samples = min_number_usable_samples, min_fraction_usable_samples = min_fraction_usable_samples,
				reimpute_missing_vals_each_resample = edi_bootstrap_reimpute_forward(reimpute_missing_vals_each_resample, missing(reimpute_missing_vals_each_resample)),
				alternative = alternative, bootstrap_type = bootstrap_type)
		},
		compute_bootstrap_confidence_interval_private = function(alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL){
			edi_estimate_type_gate(self, private, "other", "compute_bootstrap_confidence_interval")
			if (za_unsupported_bootstrap_type(self, type)) return(za_unavailable_interval(alpha))
			private$nonparam_boot_compute_bootstrap_confidence_interval(alpha = alpha, B = B, type = type, na.rm = na.rm, show_progress = show_progress, min_number_usable_samples = min_number_usable_samples,
				reimpute_missing_vals_each_resample = edi_bootstrap_reimpute_forward(reimpute_missing_vals_each_resample, missing(reimpute_missing_vals_each_resample)),
				bootstrap_type = bootstrap_type)
		},
		# @description Bayesian-bootstrap two-sided p-value; see
		#   \code{\link[EDI:InferenceBayesianBootstrap]{InferenceBayesianBootstrap}}.
		# @param delta Null treatment-effect value. Default 0.
		# @param B Number of bootstrap replicates. Default 501.
		# @param type Bootstrap p-value type; \code{"bca"} is not supported here
		#   (it needs jackknife refits) and returns \code{NA}.
		# @param na.rm Whether to drop non-finite replicates. Default \code{TRUE}.
		# @param show_progress A flag indicating whether a progress bar should be displayed.
		# @param min_number_usable_samples Minimum number of finite replicates. Default 5.
		# @param min_fraction_usable_samples Minimum fraction of the \code{B} replicates that must
		#   be finite when \code{na.rm = TRUE}. Default 0.95; below it the p-value is \code{NA} with reason
		#   \code{"bootstrap_too_few_valid_replicates_fraction"}. \code{0} turns the check off.
		# @param weighting_unit_type Weighting unit; see
		#   \code{\link[EDI:InferenceBayesianBootstrap]{InferenceBayesianBootstrap}}.
		# @param alternative \code{"two.sided"} (default), \code{"greater"} or \code{"less"}: a one-sided
		#   p-value is the single tail of the signed statistic ((1 + count) / (1 + B) for the percentile
		#   and studentized types, the normal tail for \code{"wald"}, the BCa-adjusted normal tail for
		#   \code{"bca"}); \code{"symmetric"} has none (v1.1.0-TODO-299, plan §4b).
		# @return A numeric scalar Bayesian-bootstrap two-sided p-value in \eqn{[0, 1]}, or \code{NA_real_} when too few bootstrap replicates are finite
		#   or when \code{type = "bca"} (unsupported here).
		compute_bayesian_bootstrap_two_sided_pval_private = function(delta = 0, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"){
			edi_estimate_type_gate(self, private, "other", "compute_bayesian_bootstrap_two_sided_pval")
			if (za_unsupported_bootstrap_type(self, type)) return(NA_real_)
			private$bayesian_boot_compute_bayesian_bootstrap_two_sided_pval(delta = delta, B = B, type = type, na.rm = na.rm, show_progress = show_progress, min_number_usable_samples = min_number_usable_samples, weighting_unit_type = weighting_unit_type, min_fraction_usable_samples = min_fraction_usable_samples, alternative = alternative)
		},
		compute_bayesian_bootstrap_confidence_interval_private = function(alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL){
			edi_estimate_type_gate(self, private, "other", "compute_bayesian_bootstrap_confidence_interval")
			if (za_unsupported_bootstrap_type(self, type)) return(za_unavailable_interval(alpha))
			private$bayesian_boot_compute_bayesian_bootstrap_confidence_interval(alpha = alpha, B = B, type = type, na.rm = na.rm, show_progress = show_progress, min_number_usable_samples = min_number_usable_samples, weighting_unit_type = weighting_unit_type)
		}
	)
)

# Estimand-aware methods shared by the hurdle and zero-inflated Poisson leaves.
za_poisson_estimand_estimate = function(self, private, estimate_only) {
	private$shared(estimate_only = estimate_only)
	estimand = edi_effective_estimand(private)
	if (estimand %in% c("marginal_mean_diff", "marginal_ratio")) {
		return(private$compute_marginal_estimand_estimate(estimand, estimate_only = estimate_only))
	}
	# Restore the conditional cache after a marginal estimate without refitting.
	# v1.0.7-TODO-235: an NA estimate says why, on every call (the fit's recorded reason).
	edi_estimate_na_explained(self, private, za_cached_conditional_estimate(private, estimate_only))
}

za_poisson_estimand_ci = function(self, private, alpha) {
	self$compute_estimate(estimate_only = FALSE)
	if (edi_effective_estimand(private) %in% c("marginal_mean_diff", "marginal_ratio")) {
		if (is.finite(private$cached_values$s_beta_hat_T %||% NA_real_)) {
			return(private$compute_z_or_t_ci_from_s_and_df(alpha))
		}
		return(private$count_likelihood_missing_ci(alpha))
	}
	if (should_run_asserts()) {
		assert_open_unit_interval(alpha)
	}
	if (private$mark_count_likelihood_block_asymp_nonestimable()) {
		return(private$count_likelihood_missing_ci(alpha))
	}
	# v1.0.6-TODO-230: honor edi_asymp(test = ) (this always returned Wald).
	if (!identical(edi_call_testing_type(private), "wald")) {
		return(za_count_asymp_by_testing_type(self, private, ci = TRUE, value = alpha))
	}
	se = private$get_standard_error()
	if (is.finite(se) && se > 0) {
		private$cached_values$s_beta_hat_T = se
	}
	if (!is.finite(private$cached_values$s_beta_hat_T) || private$cached_values$s_beta_hat_T <= 0){
		# v1.0.6-TODO-225: a Wald request gets Wald or NA, never the bootstrap
		# interval this used to substitute (see edi_wald_unavailable_na()).
		return(edi_wald_unavailable_na(self, private, alpha = alpha, reason = edi_wald_se_na_reason(private)))
	}
	private$compute_z_or_t_ci_from_s_and_df(alpha)
}

za_poisson_estimand_pval = function(self, private, delta) {
	self$compute_estimate(estimate_only = FALSE)
	if (edi_effective_estimand(private) %in% c("marginal_mean_diff", "marginal_ratio")) {
		if (is.finite(private$cached_values$s_beta_hat_T %||% NA_real_)) {
			return(private$compute_z_or_t_two_sided_pval_from_s_and_df(delta))
		}
		return(NA_real_)
	}
	if (should_run_asserts()) {
		assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
	}
	if (private$mark_count_likelihood_block_asymp_nonestimable()) return(NA_real_)
	# v1.0.6-TODO-230: see compute_asymp_confidence_interval().
	if (!identical(edi_call_testing_type(private), "wald")) {
		return(za_count_asymp_by_testing_type(self, private, ci = FALSE, value = delta))
	}
	se = private$get_standard_error()
	if (is.finite(se) && se > 0) {
		private$cached_values$s_beta_hat_T = se
	}
	if (!is.finite(private$cached_values$s_beta_hat_T) || private$cached_values$s_beta_hat_T <= 0){
		# v1.0.6-TODO-225: see compute_asymp_confidence_interval().
		return(edi_wald_unavailable_na(self, private, reason = edi_wald_se_na_reason(private)))
	}
	private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
}

# v1.0.6-TODO-230: the non-Wald branches of compute_asymp_confidence_interval() /
# compute_asymp_two_sided_pval() on the four zero-augmented count classes
# (ZIP, ZINB, hurdle Poisson, hurdle NegBin). Before 1.0.6 those methods always
# returned Wald whatever edi_asymp(test = ) chose. Each branch calls the same
# public method a direct call reaches, so the two always agree; an unknown type
# stops (as v1.0.6-TODO-208 did for the other likelihood classes). The callers
# keep their own Wald body, so Wald results are unchanged. `value` is alpha when
# `ci` is TRUE, delta otherwise.
za_count_asymp_by_testing_type = function(self, private, ci, value){
	tt = edi_call_testing_type(private)
	if (ci) {
		switch(tt,
			score = private$compute_score_confidence_interval_private(alpha = value),
			gradient = private$compute_gradient_confidence_interval_private(alpha = value),
			lik_ratio = private$compute_lik_ratio_confidence_interval_private(alpha = value),
			lik_ratio_bartlett_approx = private$compute_lik_ratio_bartlett_approx_confidence_interval_private(alpha = value),
			stop("Unsupported testing_type: ", tt)
		)
	} else {
		switch(tt,
			score = private$compute_score_two_sided_pval_private(delta = value),
			gradient = private$compute_gradient_two_sided_pval_private(delta = value),
			lik_ratio = private$compute_lik_ratio_two_sided_pval_private(delta = value),
			lik_ratio_bartlett_approx = private$compute_lik_ratio_bartlett_approx_two_sided_pval_private(delta = value),
			stop("Unsupported testing_type: ", tt)
		)
	}
}

InferenceCountZeroAugmentedPoissonAbstract = define_inference_class(
	classname = "InferenceCountZeroAugmentedPoissonAbstract",
	inherit = Inference,
	# 2026-08-21 (fix_inference_hierarchy.md per-class migration ladder):
	# composes the already-registered ZeroAugmentedCountLikelihood component
	# (source built from inference_count_za_public/_private above as a
	# static plain-list object -- the pre-existing inference_component_
	# source_parts(InferenceCountZeroAugmentedPoissonAbstract) post-hoc
	# harvesting this file used to end with breaks once the class itself is
	# rebuilt via define_inference_class(), since the merged generator's
	# $public_methods/$private_methods would then include every composed
	# component's own methods too -- same fix as InferenceIncidLogRegr's
	# migration earlier in this push). ZeroAugmentedCountLikelihood already
	# declares dependencies = "CountLikelihoodPlumbing"; ParametricLikelihood
	# Bootstrap pulls in LikelihoodTests -> Wald -> NonparametricBootstrap.
	# Since v1.0.5 TODO-97 the randomization CI / rand-bootstrap CI and
	# Jackknife components are listed explicitly (they used to arrive through
	# packaging-only dependency edges).
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"ZeroAugmentedCountLikelihood"
	),
	metadata = list(abstract = TRUE, likelihood_tier = "full", response_types = "count"),
	overrides = list(
		public = c(
			"compute_estimate", "compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"check_testing_type_private",
			"compute_asymp_two_sided_pval_private",
			"get_supported_testing_types_private",
			"compute_wald_confidence_interval_private",
			"compute_score_confidence_interval_private",
			"compute_lik_ratio_confidence_interval_private",
			"compute_gradient_confidence_interval_private",
			"compute_lik_ratio_bootstrap_confidence_interval_private",
			"estimate_type_jackknife_bias",
			"compute_jackknife_wald_two_sided_pval_private",
			"compute_bootstrap_confidence_interval_private",
			"compute_asymp_confidence_interval_private",
			"compute_rand_two_sided_pval_private",
			"compute_wald_two_sided_pval_private",
			"compute_score_two_sided_pval_private",
			"compute_lik_ratio_two_sided_pval_private",
			"compute_gradient_two_sided_pval_private",
			"compute_lik_ratio_bootstrap_two_sided_pval_private",
			"estimate_type_jackknife_bc",
			"compute_jackknife_std_error_private",
			"compute_jackknife_wald_confidence_interval_private",
			"compute_bootstrap_two_sided_pval_private",
			"compute_bayesian_bootstrap_two_sided_pval_private",
			"compute_bayesian_bootstrap_confidence_interval_private",
			"cached_mod", "cached_vc_params", "supports_lik_ratio_param_bootstrap", "supports_likelihood_tests",
			"supports_robust_likelihood_tests",
			"supports_lik_ratio_param_bootstrap_confidence_interval",
			"simulate_under_lik_null", "get_likelihood_test_spec",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"jackknife_always_nonestimable",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate",
			"get_supported_testing_types_impl",
			"supports_bartlett_likelihood_ratio_approx", "get_bartlett_factor_approx",
			"get_standard_error", "get_degrees_of_freedom",
			"compute_score_two_sided_pval_impl", "compute_score_confidence_interval_impl",
			"compute_gradient_two_sided_pval_impl", "compute_gradient_confidence_interval_impl",
			"compute_lik_ratio_two_sided_pval_impl", "compute_lik_ratio_confidence_interval_impl",
			"compute_treatment_estimate_during_randomization_inference", "get_complexity_tier"
		)
	),
	private = list(
		# Delete-1 refits are unstable for this model, so every jackknife method
		# of ZeroAugmentedCountLikelihood reports unsupported for every dataset: a per-class constant (see
		# InferenceJackknife). Read by run_all_inference() (no doomed "jackknife"
		# task) and by get_supported_estimate_types() (no "jackknife_bc").
		# v1.1.0-TODO-5, 2026-12-02.
		jackknife_always_nonestimable = function() TRUE
	)
)

# TRUE when a zero-augmented Poisson fit is degenerate and no SE derived from it
# can be trusted: e.g. every y == 1 under a hurdle, where the zero-truncated
# Poisson likelihood only improves as lambda -> 0 (no MLE; the optimizer stops at
# an arbitrary boundary point with absurd coefficient SEs). Judged on the fit's
# own model-based covariance: it must have a strictly positive diagonal and be
# well conditioned, and at least one fitted count rate must be above the
# lambda ~ 0 boundary when the linear predictors are available. Calibrated 2026-09-22
# (test-degenerate-fit-threshold-calibration.R): across a spectrum of
# increasing hurdle-side separation, legitimate fits' rcond clustered at
# 1e-3..1e-2 and degenerate fits' at 1e-11..1e-15 with no observed case in
# between (a 6-8 order-of-magnitude gap around the 1e-10 threshold); a
# rare-but-real fit (few positive counts, both treatment arms represented)
# stayed >= 6e-4/-1.2 respectively, far from either threshold.
zero_augmented_fit_is_degenerate = function(vcov, log_rates = NULL) {
	vcov = as.matrix(vcov)
	if (!length(vcov) || any(!is.finite(vcov))) return(TRUE)
	if (any(diag(vcov) <= .Machine$double.eps)) return(TRUE)
	rc = tryCatch(rcond(vcov), error = function(e) NA_real_)
	if (!is.finite(rc) || rc < 1e-10) return(TRUE)
	length(log_rates) > 0L && all(is.finite(log_rates)) && max(log_rates) < -15
}

zero_augmented_zip_binary_counts = function(description, y) {
	identical(description, "Zero-Inflated Poisson") && length(y) > 0L && all(y %in% c(0, 1))
}

zero_augmented_randomization_ci_failure = function(self, private, alpha) {
	if (inherits(self, "InferenceCountZeroInflatedPoisson") &&
			zero_augmented_zip_binary_counts("Zero-Inflated Poisson", private$y)) {
		reason = "zip_only_binary_counts"
		detail = edi_nonestimable_estimate_detail(reason)
	} else if (inherits(self, "InferenceCountHurdlePoisson") &&
			zero_augmented_data_has_no_mle(private$y, is_hurdle = TRUE)) {
		reason = "hurdle_count_mle_not_finite"
		detail = "Every positive count equals 1, so the count part has no finite maximum-likelihood estimate."
	} else if (inherits(self, c("InferenceCountZeroInflatedPoisson", "InferenceCountZeroInflatedNegBin")) &&
			!zero_augmented_count_treatment_identified(cbind(1, private$w), private$y)) {
		# v1.0.7-TODO-134: with every positive count in one arm the other arm's zeros can all be structural, so
		# any count-part effect fits the data; the test accepts far shifts on both sides and the search returned
		# one piece of that set (an all-negative interval when only the treated arm had positive counts).
		reason = "zero_augmented_count_treatment_unidentified"
		detail = "The positive counts are all in one arm, so they do not identify the count part's treatment effect."
	} else return(NULL)
	edi_record_procedure_failure(self, private, reason, "se")
	edi_warn_procedure_na(self, private, procedure = "randomization confidence interval", reason = reason, detail = detail)
	edi_na_ci(alpha)
}

# TRUE when a HURDLE fit has no MLE by construction: every positive count equals 1,
# so the zero-truncated Poisson likelihood only improves as lambda -> 0. Decided from
# the data alone, so the outcome cannot depend on what an optimizer/TMB build returns.
# Since v1.0.6-TODO-140 (3) the full fit is NA on such data (and whenever one
# arm's positive counts are all 1, zero_augmented_count_mle_infinite_arms()), so
# this SE-side check is only a backstop.
zero_augmented_data_has_no_mle = function(y, is_hurdle) {
	if (!isTRUE(is_hurdle)) return(FALSE)
	pos = as.numeric(y)
	pos = pos[is.finite(pos) & pos > 0]
	length(pos) > 0L && all(pos == 1)
}

# v1.0.6-TODO-132: TRUE when the rows with a positive count identify the
# count-part treatment coefficient, i.e. dropping the treatment column from
# those rows of the count design lowers its rank. For a hurdle the likelihood
# factors into the binary part and a zero-truncated count part fit to the
# positive rows only; ZIP/ZINB factor the same way (P(y > 0) times the
# zero-truncated density), and since the zero part has its own treatment term,
# the count-part treatment coefficient is again learned from the positive rows
# only. When those rows do not identify it (e.g. one positive count, more count
# parameters than positive rows, or every positive row in one arm), the
# likelihood is flat along the treatment direction. The optimizer then returns
# its warm start, so every randomization replicate equalled the observed estimate
# instead of responding to the permuted assignment. Decided from the design and
# data alone, so the outcome does not depend on the optimizer.
zero_augmented_count_treatment_identified = function(X_fit, y, j_treat = 2L, weights = NULL) {
	X_fit = as.matrix(X_fit)
	y = as.numeric(y)
	if (!is.finite(j_treat) || j_treat < 1L || j_treat > ncol(X_fit) || nrow(X_fit) != length(y)) return(FALSE)
	keep = is.finite(y) & y > 0
	if (!is.null(weights)) keep = keep & is.finite(as.numeric(weights)) & as.numeric(weights) > 0
	if (!any(keep)) return(FALSE)
	X_pos = X_fit[keep, , drop = FALSE]
	if (any(!is.finite(X_pos))) return(FALSE)
	qr(X_pos)$rank > qr(X_pos[, -j_treat, drop = FALSE])$rank
}

# v1.0.6-TODO-140 (4), 2026-11-19: R-side argument check before the zero-augmented
# and hurdle count kernels (fast_zero_augmented_poisson_cpp(),
# fast_hurdle_negbin_cpp() / _with_var_cpp(), fast_truncated_negbin_count_cpp(),
# fast_hurdle_poisson_glmm_cpp()). Until the owner rebuilds with the C++ checks of
# the same item, a NULL / empty y, a y whose length differs from nrow(X), or a
# second design (Xzi / X_hurdle) or group_id of another length crashed R
# (y = numeric(0) segfaulted) or read past the end of y and returned a
# "converged" fit of garbage. The callers wrap the kernels in tryCatch(), so the
# error becomes a failed (NA) fit, never a crash.
edi_check_count_kernel_inputs = function(kernel, X, y, X2 = NULL, group_id = NULL, X2_name = "Xzi") {
	if (is.null(y)) stop(kernel, ": y must be a numeric vector with one entry per row of X (got NULL)", call. = FALSE)
	if (!is.numeric(y) && !is.logical(y)) stop(kernel, ": y must be a numeric vector", call. = FALSE)
	n = NROW(X)
	if (!length(y) || !n) {
		stop(kernel, ": y and X must have at least one row (y has ", length(y), " entries, X has ", n, " rows)", call. = FALSE)
	}
	if (length(y) != n) stop(kernel, ": y has ", length(y), " entries but X has ", n, " rows", call. = FALSE)
	if (!is.null(X2) && NROW(X2) != n) stop(kernel, ": ", X2_name, " has ", NROW(X2), " rows but X has ", n, " rows", call. = FALSE)
	if (!is.null(group_id) && length(group_id) != n) {
		stop(kernel, ": group_id has ", length(group_id), " entries but X has ", n, " rows", call. = FALSE)
	}
	invisible(TRUE)
}

# v1.0.6-TODO-140 (3), 2026-11-19: the arms (values of the treatment column) in
# which every positive count equals 1. A zero-truncated count density (Poisson or
# negative binomial) at y = 1 only increases as the rate goes to 0, so when every
# positive row of one arm has y = 1 the likelihood keeps increasing along the
# direction that lowers that arm's rate alone (-treatment for the treated arm;
# -intercept + treatment for the control arm), whatever the covariates, and the
# count-part treatment coefficient has no finite MLE. pscl::hurdle() then
# "converges" to a coefficient of -13 or +11 with a standard error in the
# hundreds; when every positive count equals 1 the intercept runs off instead and
# the treatment coefficient is arbitrary. Hurdle (and KK hurdle) count parts
# only: a zero-INFLATED count part also models the zeros, so its rate is not
# pushed to 0. Rows are those with y > 0 (and positive weight); an arm with no
# positive rows is the TODO-186 unidentified case, not this one. Decided from the
# data alone, so the outcome does not depend on where an optimizer stops.
zero_augmented_count_mle_infinite_arms = function(X_fit, y, j_treat = 2L, weights = NULL) {
	X_fit = as.matrix(X_fit)
	y = as.numeric(y)
	if (!is.finite(j_treat) || j_treat < 1L || j_treat > ncol(X_fit) || nrow(X_fit) != length(y)) return(numeric())
	rows = is.finite(y) & y > 0
	if (!is.null(weights)) rows = rows & is.finite(as.numeric(weights)) & as.numeric(weights) > 0
	if (!any(rows)) return(numeric())
	arm = as.numeric(X_fit[rows, j_treat])
	arms = sort(unique(arm))
	if (length(arms) != 2L) return(numeric())
	y_pos = y[rows]
	arms[vapply(arms, function(a) all(y_pos[arm == a] == 1), logical(1))]
}

zero_augmented_count_mle_infinite = function(X_fit, y, j_treat = 2L, weights = NULL) {
	length(zero_augmented_count_mle_infinite_arms(X_fit, y, j_treat, weights)) > 0L
}

# Full-data fit only (silent inside resampling): the hurdle count-part treatment
# estimate is NA because its MLE is not finite (see
# zero_augmented_count_mle_infinite_arms()). One edi_procedure_na_warning of
# class edi_hurdle_count_mle_not_finite_warning, procedure "estimate", on every
# public call that refits it, once per call (DECISION-v1.0.7-TODO-234 (a)).
edi_warn_hurdle_count_mle_not_finite = function(self, private, arms, reason = "hurdle_count_mle_not_finite", kk_reservoir = FALSE) {
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	arms = as.numeric(arms)
	which_arms = if (length(arms) >= 2L) "both arms" else if (isTRUE(arms == 1)) "the treated arm (w = 1)" else "the control arm (w = 0)"
	edi_warn_procedure_na(self, private, procedure = "estimate", reason = reason,
		detail = paste0(
			if (isTRUE(kk_reservoir)) paste0("In ", which_arms, " every positive matched count equals 1 and every reservoir count is 0. ")
			else paste0("Every positive count in ", which_arms, " equals 1. "),
			"The count part's likelihood then keeps increasing as the rate in ",
			if (length(arms) >= 2L) "either arm" else "that arm", " goes to 0, so the count-part treatment coefficient ",
			"has no finite maximum likelihood estimate (pscl::hurdle() reports a very large coefficient with a ",
			"standard error in the hundreds). Inference built on this estimate is NA as well",
			if (isTRUE(kk_reservoir) || grepl("^kk_", reason)) "." else "; the hurdle (zero vs. positive) part is unaffected."
		),
		warning_class = "edi_hurdle_count_mle_not_finite_warning")
}

# v1.0.6-TODO-140 item (2), owner decision 2026-11-19: the count-part coefficients
# are learned from the rows with a positive count (see
# zero_augmented_count_treatment_identified()), so a count-part covariate that is
# aliased on those rows (constant there, or a linear combination of the intercept,
# the treatment and the covariates before it) is not identified even when it varies
# over the full sample. Drop such columns before fitting, as stats::glm does with
# its pivoted QR (glm keeps them and reports NA coefficients): the order is the
# intercept, then the treatment, then the covariates in design order, and a column
# is dropped when it adds no rank given the columns kept before it. The treatment
# is never dropped: when it is itself aliased (with the intercept alone, e.g. every
# positive row in one arm), X_fit is returned unchanged and the TODO-186 guard
# makes the fit non-estimable. The QR is the one kk_strat_cox_drop_within_strata_
# aliased_cols() (v1.0.6-TODO-82) uses, with a single stratum: removing the
# column means is the same as putting the intercept first. Rows are those with
# y > 0 (and positive weight). Returns list(X, keep, dropped); with nothing to
# drop, X is X_fit itself.
zero_augmented_drop_aliased_count_cols = function(X_fit, y, j_treat = 2L, weights = NULL) {
	X_fit = as.matrix(X_fit)
	p = ncol(X_fit)
	unchanged = list(X = X_fit, keep = seq_len(p), dropped = character())
	if (p <= 2L || !identical(as.integer(j_treat), 2L) || nrow(X_fit) != length(y)) return(unchanged)
	y = as.numeric(y)
	rows = is.finite(y) & y > 0
	if (!is.null(weights)) rows = rows & is.finite(as.numeric(weights)) & as.numeric(weights) > 0
	if (!any(rows)) return(unchanged)
	X_pos = X_fit[rows, , drop = FALSE]
	if (any(!is.finite(X_pos))) return(unchanged)
	# column 1 is the intercept: centring (one stratum) accounts for it
	cols = seq.int(2L, p)
	X_c = X_pos[, cols, drop = FALSE]
	colnames(X_c) = as.character(cols)
	kept = as.integer(colnames(kk_strat_cox_drop_within_strata_aliased_cols(X_c, rep(1L, nrow(X_c)))))
	if (length(kept) == length(cols) || !(2L %in% kept)) return(unchanged)
	keep = c(1L, sort(kept))
	nms = colnames(X_fit)
	list(X = X_fit[, keep, drop = FALSE], keep = keep,
		dropped = if (is.null(nms)) paste0("column ", setdiff(seq_len(p), keep)) else nms[setdiff(seq_len(p), keep)])
}

# Class-side wrapper used by every fit path of the zero-augmented count classes
# (full fit, randomization refit, weighted bootstrap; the reusable bootstrap
# worker and the slow path refit through the full fit). Only with harden = TRUE
# (the default), like the package's other column drops. warn = TRUE (full fit
# only) raises the edi_covariate_dropped_warning once per object, never inside a
# resampling operation.
edi_zero_augmented_drop_aliased_count_cols = function(self, private, X_fit, weights = NULL, warn = FALSE) {
	if (!isTRUE(private$harden)) return(X_fit)
	res = zero_augmented_drop_aliased_count_cols(X_fit, private$y, j_treat = 2L, weights = weights)
	if (length(res$dropped) && isTRUE(warn)) {
		edi_warn_covariate_dropped_once(self, private, res$dropped, "aliased_on_positive_rows")
	}
	res$X
}

# v1.0.6-TODO-163 (2026-11-19; found under v1.1.0-TODO-217): ZINB negative log-likelihood in R, for comparing two
# fast_zinb_cpp() fits (its estimate_only results carry no neg_loglik). params =
# c(beta_count, beta_zero, log_theta), the C++ layout; zi_off = TRUE evaluates the
# zero-inflation-off limit (pi = 0), which is what a "NegBinNoZI" boundary fit stands for.
zinb_neg_loglik_r = function(params, X, Xzi, y, zi_off = FALSE, weights = NULL) {
	if (is.null(weights)) weights = rep(1, length(y)) # v1.1.0-TODO-321: case weights
	p = ncol(X); pz = ncol(Xzi)
	params = as.numeric(params)
	if (length(params) != p + pz + 1L || any(!is.finite(params))) return(NA_real_)
	mu = exp(drop(X %*% params[seq_len(p)]))
	theta = exp(params[p + pz + 1L])
	ll_nb = stats::dnbinom(y, size = theta, mu = mu, log = TRUE)
	if (isTRUE(zi_off)) return(-sum(weights * ll_nb))
	eta_z = drop(Xzi %*% params[p + seq_len(pz)])
	log_pi = stats::plogis(eta_z, log.p = TRUE)
	log_1mpi = stats::plogis(eta_z, lower.tail = FALSE, log.p = TRUE)
	ll = ifelse(y == 0, pmax(log_pi, log_1mpi + ll_nb) + log1p(exp(-abs(log_pi - (log_1mpi + ll_nb)))), log_1mpi + ll_nb)
	-sum(weights * ll)
}

# v1.0.6-TODO-163 (2026-11-19; found under v1.1.0-TODO-217): fast_zinb_cpp() with a guard against a wrong
# (non-MLE) fit. Newton-Raphson (the class default), started from a warm start
# such as the full-data MLE, has two failure modes on ZINB data whose
# zero-inflation logit is flat or separated:
#   * it steps into the region where every zero-inflation linear predictor is
#     below -10, and fast_zinb.cpp's fit_zinb_zi_boundary_fallback() accepts the
#     zero-inflation-off NegBin fit ("NegBinNoZI", zero_inflation_at_boundary =
#     TRUE) without checking that an interior fit has a lower negative
#     log-likelihood;
#   * it runs off along a separation ridge (zero-inflation coefficients ~1e5)
#     and accept_zinb_near_stationary_gradient() reports converged = TRUE with a
#     gradient norm ~1e-2, at a higher negative log-likelihood than the MLE.
# Randomization draws are warm-started from the full-data fit, so on the
# calibration DGP 13-14% of draws returned a wrong treatment estimate (36% when
# chained, the pre-c28bbb34 loop) and the randomization test was oversized.
# When a fit looks suspect (at the zero-inflation boundary, a zero-inflation
# coefficient beyond +-10, or a gradient norm above 1e-5), the data have zeros
# and no zero-inflation coefficient is fixed, it is refit with L-BFGS from the
# same start and from the cold start (and with the caller's algorithm from the
# cold start when a warm start was given); the fit with the lowest negative
# log-likelihood is kept (a refit must improve it by more than 1e-6). The root
# cause is in C++ (both acceptance paths should compare likelihoods); this R
# guard avoids a rebuild and is local to the ZINB fits. Remove it once both C++
# acceptance paths compare likelihoods (the root fix in v1.0.6-TODO-163).
fast_zinb_cpp_guarded = function(...) {
	args = list(...)
	# v1.0.6-TODO-6: never warm-start from a zero part on the ridge (see
	# zero_augmented_warm_start_on_ridge()); such a start is dropped (cold start).
	if (!is.null(args$warm_start_params) && !is.null(args$X) && !is.null(args$Xzi) &&
			zero_augmented_warm_start_on_ridge(args$Xzi, args$warm_start_params, ncol(args$X))) {
		args["warm_start_params"] = list(NULL)
		args["warm_start_fisher_info"] = list(NULL)
	}
	fit = do.call(fast_zinb_cpp, args)
	X = args$X; Xzi = args$Xzi; y = as.numeric(args$y)
	p = ncol(X); pz = ncol(Xzi)
	if (!any(y == 0) || any(as.integer(args$fixed_idx) %in% (p + seq_len(pz)))) return(fit)
	fit_nll = function(f) {
		if (is.null(f) || !isTRUE(f$converged)) return(Inf)
		v = zinb_neg_loglik_r(f$params, X, Xzi, y, zi_off = isTRUE(f$zero_inflation_at_boundary), weights = args$weights)
		if (is.finite(v)) v else Inf
	}
	params = as.numeric(fit$params)
	gn = suppressWarnings(as.numeric(fit$gradient_norm %||% NA_real_)[1L])
	suspect = !isTRUE(fit$converged) || isTRUE(fit$zero_inflation_at_boundary) ||
		(length(params) == p + pz + 1L && any(abs(params[p + seq_len(pz)]) > 10)) ||
		(is.finite(gn) && gn > 1e-5)
	if (!suspect) return(fit)
	best = fit_nll(fit)
	alg = args$optimization_alg %||% "lbfgs"
	refit = function(start, algorithm) {
		alt_args = args
		alt_args["warm_start_params"] = list(start)
		alt_args["warm_start_fisher_info"] = list(NULL)
		alt_args$optimization_alg = algorithm
		tryCatch(do.call(fast_zinb_cpp, alt_args), error = function(e) NULL)
	}
	alts = list(refit(NULL, "lbfgs"))
	if (!is.null(args$warm_start_params)) {
		alts = c(alts, list(refit(args$warm_start_params, "lbfgs")))
		if (!identical(alg, "lbfgs")) alts = c(alts, list(refit(NULL, alg)))
	}
	for (alt in alts) {
		v = fit_nll(alt)
		if (v < best - 1e-6) {
			fit = alt
			best = v
		}
	}
	fit
}

# v1.0.6-TODO-6 / v1.0.6-TODO-103 (2026-11-19): the zero-inflation (or hurdle)
# part of a zero-augmented Poisson fit often has no finite maximum: some fitted
# zero probabilities run off to 0 or 1 along a flat ridge (e.g. zero intercept
# -23.8 and zero treatment +23.8, or a saturated -234.6 / +121 on plain Poisson
# data). Two consequences, handled by the helpers below:
#   * a fit warm-started from such a point cannot move its zero part (the
#     zero-part gradient there is ~0), so a randomization / bootstrap replicate
#     started from a ridge full-data fit stays near the full-data zero part and
#     lands 0.05-15 log-likelihood units below the fresh fit on the same data.
#     A ridge warm start is therefore dropped and the replicate is cold-started,
#     exactly as a fresh fit is (zero_augmented_warm_start_on_ridge()).
#   * the default (smart) cold start can stop at an interior local maximum while
#     the supremum is out on the ridge, or stop early on the ridge. Each ZIP fit
#     is therefore also run with L-BFGS from pscl::zeroinfl()'s default start (a
#     Poisson GLM for the count part and a logistic GLM of 1(y == 0) for the zero
#     part), and the fit with the lower negative log-likelihood is kept; the
#     candidate must improve it by more than 1e-6, so a fit already at the
#     maximum is returned unchanged (fast_zero_augmented_poisson_cpp_guarded()).
# A warm start is "on the ridge" when any subject's zero-part linear predictor
# is at least ZERO_AUGMENTED_RIDGE_ETA_EDGE = 10 in absolute value (a fitted zero
# probability below 4.5e-5 or above 1 - 4.5e-5). In a 600-dataset sweep (n = 24
# to 150, ZIP / plain Poisson / heavy-inflation DGPs) interior maxima whose
# zero part pscl reproduces stay below 8 except where one covariate-extreme
# subject reaches 10-24; dropping such a start costs one cold start and does
# not change the maximum.
ZERO_AUGMENTED_RIDGE_ETA_EDGE = 10
# v1.0.6-TODO-166 (2026-11-19): with covariates in the zero formula the ZIP
# likelihood often has its supremum on a ridge (zero part separating some zeros
# from every positive count) while the default and pscl starts stop at an
# interior local maximum (gradient ~1e-10, information positive definite), so the
# fit was reported unflagged. pscl::zeroinfl() stops at the same kind of point,
# so comparing with pscl could not see it. Example: TODO-218 sweep seed 101057
# (n = 24, 7 positives): default fit nll 21.073 (count treatment -0.344), pscl
# 20.903 (-0.261, another interior maximum), ridge 20.159 (-0.164). A 30-start
# reference on the 1,197 sweep datasets: 96 of 602 unflagged fits were below a
# higher-likelihood point (40 of the 41 examined in detail were separated zero
# parts). An L-BFGS candidate from pscl's start with the zero part multiplied by
# 10 improves 55 of the 96 and reaches the reference in 41 (x5: 28 / 19; x20:
# 58 / 48 but fails to converge more often at n = 400); the separated fit is then
# flagged by edi_zero_augmented_flag_zero_part_separation(). Not a full fix: the
# rest still stop at an interior maximum (v1.0.6-TODO-166 open item).
ZERO_AUGMENTED_SHARPENED_START_SCALE = 10
# v1.0.6-TODO-159 (1): see zero_augmented_zero_part_separation().
ZERO_AUGMENTED_NO_INFLATION_MAX_LOGIT = stats::qlogis(0.05)

# DECISION-v1.1.0-TODO-326b: the information of a ZINB fit whose zero part is on a separation ridge, with
# the ridge's flat zero-part directions replaced by unit information (as the zero-inflation-off boundary
# neuters the whole zero block above). basis (n_zi x r, orthonormal, from fast_zinb_cpp()'s
# zero_part_identified_basis) spans the zero-part directions still identified off the ridge; with
# T = diag(I, basis, I) the result is T (T' I T) T' + (I - T T'), so the count block of its inverse is
# the kernel's ridge-limit count covariance and every information-based test and SE sees the same
# limit model. NA information (so callers return NA) when the basis is unusable.
zinb_ridge_limit_information = function(information, basis, n_cond, n_zi) {
	information = as.matrix(information)
	k = nrow(information)
	basis = tryCatch(as.matrix(basis), error = function(e) NULL)
	if (is.null(basis) || nrow(basis) != n_zi || k != ncol(information) || k < n_cond + n_zi || any(!is.finite(basis))) {
		information[] = NA_real_
		return(information)
	}
	zi_idx = n_cond + seq_len(n_zi)
	other = setdiff(seq_len(k), zi_idx)
	T = matrix(0, k, length(other) + ncol(basis))
	T[cbind(other, seq_along(other))] = 1
	if (ncol(basis)) T[zi_idx, length(other) + seq_len(ncol(basis))] = basis
	J = crossprod(T, information %*% T)
	out = T %*% J %*% t(T) + (diag(k) - tcrossprod(T))
	dimnames(out) = dimnames(information)
	(out + t(out)) / 2
}

# v1.0.6-TODO-240, DECISION-v1.0.6-TODO-240 (b) (owner, 2026-12-15): the ridge-limit full fit that the ZINB
# score / LR / gradient tests use when the zero part is separated (the definition is in fast_zinb.cpp, above
# fast_zinb_ridge_limit_cpp()). Its face is the one every null fit then uses, so it should be the best face found:
# the class's fit can stop on a poorer face than the null fit at delta = 0 reaches (one diamonds-type dataset: the
# class fit's face gives 202.3, the delta = 0 null fit's face with the treatment effect freed 179.5), so two faces
# are tried: the class fit's, and that of the ordinary null fit at delta = 0 (ordinary_null(0), fit_null()'s
# ordinary path) with the treatment coefficient freed again. Each candidate must
# converge on a certified face; the lowest negative log-likelihood is kept. NULL (the tests keep the ordinary fit)
# when the class fit is not on a separation ridge, its zero part is partly fixed or at the zero-inflation-off
# boundary, or no candidate succeeds, or the best one is worse than the class fit (the limit is the supremum along
# its ridge). theta ranges over (0, infinity] in the full and every null fit: the kernel switches to the Poisson
# limit of the reduced likelihood when theta runs past the ZINB fit's Poisson boundary, so a ridge fit at that
# boundary (also the reduced "ZIP" fit) is handled too. Cached per class fit; the outcome is kept in
# cached_values$zinb_ridge_limit_status ("ridge_limit_used", else the reason for NULL).
zinb_ridge_limit_full_fit = function(private, X, Xzi, y, j = 2L, ordinary_null = NULL) {
	# cached_mod is the class's fit summary; the kernel's own fit list is its $mod.
	fit = private$cached_mod$mod %||% private$cached_mod
	params = as.numeric(fit$params %||% NULL)
	# [[ ]]: exact names (`$` would partially match the status entry).
	cache = private$cached_values[["zinb_ridge_limit_cache"]]
	if (is.list(cache) && identical(cache$params, params)) return(cache$fit)
	reason = NULL
	limit = NULL
	n_par = ncol(X) + ncol(Xzi) + 1L
	limit_of = function(face_params, ws = face_params, face = NULL, fixed = FALSE, delta = 0) tryCatch({
		f = if (fixed) {
			fast_zinb_ridge_limit_cpp(X = X, Xzi = Xzi, y = y, face_params = face_params, warm_start_params = ws,
				face = face, fixed_idx = as.integer(j), fixed_values = delta)
		} else {
			fast_zinb_ridge_limit_cpp(X = X, Xzi = Xzi, y = y, face_params = face_params, warm_start_params = ws, face = face)
		}
		if (!isTRUE(f$converged) || !is.finite(f$neg_loglik)) {
			reason <<- if (nzchar(f$reason %||% "")) f$reason else "ridge_limit_fit_not_converged"
			NULL
		} else f
	}, error = function(e) { reason <<- paste0("ridge_limit_error: ", conditionMessage(e)); NULL })
	if (!isTRUE(fit$zero_part_separation_ridge)) {
		reason = "not_on_ridge"
	} else if (isTRUE(private$cached_values$zero_inflation_fallback) || isTRUE(fit$zero_inflation_at_boundary) ||
			identical(as.character(fit$reduced_model %||% "")[1L], "NegBinNoZI")) {
		reason = "zero_part_fixed_or_boundary"
	} else if (length(params) != n_par || any(!is.finite(params))) {
		reason = "ridge_fit_params_unusable"
	} else {
		candidates = list(limit_of(params))
		if (is.function(ordinary_null)) {
			ord0 = tryCatch(ordinary_null(0), error = function(e) NULL)
			p0 = as.numeric(ord0$params %||% NULL)
			if (isTRUE(ord0$converged) && isTRUE(ord0$zero_part_separation_ridge) && length(p0) == n_par && all(is.finite(p0))) {
				own0 = limit_of(p0, fixed = TRUE, delta = 0)
				if (!is.null(own0)) candidates[[2L]] = limit_of(as.numeric(own0$params), face = own0$ridge_face)
			}
		}
		vals = vapply(candidates, function(f) if (is.null(f)) Inf else as.numeric(f$neg_loglik), numeric(1))
		ridge_nll = suppressWarnings(as.numeric(fit$neg_loglik %||% fit$neg_ll %||% NA_real_)[1L])
		if (any(is.finite(vals))) {
			limit = candidates[[which.min(vals)]]
			if (is.finite(ridge_nll) && min(vals) > ridge_nll + 1e-6 * (1 + abs(ridge_nll))) {
				reason = "ridge_limit_below_ridge_fit"
				limit = NULL
			}
		}
	}
	if (!is.null(limit)) reason = NULL
	private$cached_values[["zinb_ridge_limit_cache"]] = list(params = params, fit = limit)
	private$cached_values[["zinb_ridge_limit_status"]] = reason %||% "ridge_limit_used"
	limit
}

# The null fit (count coefficient j fixed at delta) on a separated zero part: the ridge-limit model on the full
# limit fit's face (ridge_face, never re-detected), so every delta maximizes the same reduced likelihood and the
# profile in delta is smooth (DECISION-v1.0.6-TODO-240 (b)). Started from the full limit fit with element j = delta
# and, when given, from the CI search's chained start; the lower negative log-likelihood among converged fits is
# kept. NULL when neither converges. Re-detecting the face per delta (the best face the ordinary null fit reaches)
# was tried and dropped: the faces it reaches vary erratically with delta, so the profile jumped again and null fits
# beat the full fit; see DECISION-v1.0.6-TODO-240b for the cost of the fixed face.
zinb_ridge_limit_null_fit = function(ridge_limit, X, Xzi, y, j, delta, start = NULL) {
	limit_from = function(ws) tryCatch({
		f = fast_zinb_ridge_limit_cpp(X = X, Xzi = Xzi, y = y, face_params = as.numeric(ridge_limit$params),
			warm_start_params = ws, face = ridge_limit$ridge_face, fixed_idx = as.integer(j), fixed_values = delta)
		if (isTRUE(f$converged) && is.finite(f$neg_loglik)) f else NULL
	}, error = function(e) NULL)
	full_start = as.numeric(ridge_limit$params)
	full_start[j] = delta
	best = limit_from(full_start)
	start = as.numeric(start %||% NULL)
	if (length(start) == length(full_start) && all(is.finite(start))) {
		alt = limit_from(start)
		if (!is.null(alt) && (is.null(best) || alt$neg_loglik < best$neg_loglik)) best = alt
	}
	best
}

# Zero-part linear predictor Xzi %*% gamma for a stacked params vector
# c(beta_count, gamma_zero[, log_theta]); NULL when it cannot be formed.
zero_augmented_zero_part_eta = function(Xzi, params, n_cond) {
	params = as.numeric(params)
	n_zi = ncol(Xzi)
	if (length(params) < n_cond + n_zi) return(NULL)
	gamma = params[n_cond + seq_len(n_zi)]
	if (any(!is.finite(gamma))) return(NULL)
	as.numeric(Xzi %*% gamma)
}

# TRUE when a warm start should not be used for a zero-augmented fit: its zero
# part is on the flat ridge (see above), it cannot be evaluated, or (ZINB) it is
# a zero-inflation-off boundary fit.
zero_augmented_warm_start_on_ridge = function(Xzi, params, n_cond, at_boundary = FALSE, edge = ZERO_AUGMENTED_RIDGE_ETA_EDGE) {
	if (is.null(params)) return(FALSE)
	if (isTRUE(at_boundary)) return(TRUE)
	eta = zero_augmented_zero_part_eta(Xzi, params, n_cond)
	is.null(eta) || any(abs(eta) >= edge)
}

# Sandwich SE of a hurdle Poisson count-part coefficient from the count block alone
# (bread = count block of fit$vcov, meat = count-part score contributions, which
# are zero on the zero rows). Equal to the [j, j] entry of the full sandwich
# whenever that exists, since the hurdle bread is block-diagonal; still defined when
# the hurdle part is separated. NA on the same degeneracy rules as the full path.
zero_augmented_hurdle_count_block_sandwich_se = function(fit, X_fit, Xzi_fit, y, j_treat = 2L) {
	if (zero_augmented_data_has_no_mle(y, TRUE)) return(NA_real_)
	p = ncol(X_fit)
	params = as.numeric(fit$params %||% NA_real_)
	if (length(params) != p + ncol(Xzi_fit)) return(NA_real_)
	idx = seq_len(p)
	if (any(!is.finite(params[idx]))) return(NA_real_)
	vc = tryCatch(as.matrix(fit$vcov), error = function(e) NULL)
	bread = if (!is.null(vc) && nrow(vc) == length(params) && ncol(vc) == length(params)) vc[idx, idx, drop = FALSE]
	# With covariates a separated hurdle part can leave the whole kernel vcov NaN;
	# the count block of the (block-diagonal) information still inverts.
	if (is.null(bread) || any(!is.finite(bread))) {
		info = fit[["information"]] %||% fit[["fisher_information"]] %||% fit[["observed_information"]]
		info = tryCatch(as.matrix(info), error = function(e) NULL)
		if (is.null(info) || nrow(info) != length(params) || ncol(info) != length(params)) return(NA_real_)
		bread = tryCatch(solve(info[idx, idx, drop = FALSE]), error = function(e) NULL)
		if (is.null(bread)) return(NA_real_)
	}
	log_rates = drop(X_fit %*% params[idx])
	if (zero_augmented_fit_is_degenerate(bread, log_rates)) return(NA_real_)
	score = zero_augmented_poisson_score_contributions_cpp(params, as.matrix(X_fit), as.matrix(Xzi_fit), as.numeric(y), is_hurdle = TRUE)[, idx, drop = FALSE]
	v = tryCatch(as.numeric((bread %*% crossprod(score) %*% bread)[j_treat, j_treat]), error = function(e) NA_real_)
	se = if (is.finite(v) && v > 0) sqrt(v) else NA_real_
	if (is.finite(se) && se > sqrt(.Machine$double.eps)) se else NA_real_
}

# Negative log-likelihood of a zero-inflated Poisson mixture (not hurdle) at
# params = c(beta_count, gamma_zero), computed stably on the log scale.
zip_neg_loglik_r = function(params, X, Xzi, y, weights = NULL) {
	if (is.null(X) || is.null(Xzi)) return(NA_real_)
	if (is.null(weights)) weights = rep(1, length(y)) # v1.1.0-TODO-321: case weights
	p = ncol(X); pz = ncol(Xzi)
	params = as.numeric(params)
	if (length(params) != p + pz || any(!is.finite(params))) return(NA_real_)
	eta_c = drop(X %*% params[seq_len(p)])
	ll_pois = stats::dpois(y, exp(eta_c), log = TRUE)
	eta_z = drop(Xzi %*% params[p + seq_len(pz)])
	log_pi = stats::plogis(eta_z, log.p = TRUE)
	log_1mpi = stats::plogis(eta_z, lower.tail = FALSE, log.p = TRUE)
	a = log_pi; b = log_1mpi + ll_pois
	ll = ifelse(y == 0, pmax(a, b) + log1p(exp(-abs(a - b))), b)
	-sum(weights * ll)
}

# pscl::zeroinfl()'s default starting values (dist = "poisson", EM = FALSE),
# reimplemented so pscl is not needed at run time: the count part is a Poisson
# GLM of y on X and the zero part a logistic GLM of 1(y == 0) on Xzi, both on
# all rows. Fitted with EDI's IRLS kernels; under separation the logistic fit
# stops with large coefficients, as glm.fit() does, and that point is still a
# usable start. Coefficients the kernel cannot estimate start at 0. NULL when no
# finite start results.
zero_augmented_pscl_start = function(X, y, Xzi) {
	irls_coef = function(f, M, resp) {
		b = tryCatch(as.numeric(f(M, resp, estimate_only = TRUE)$b), error = function(e) NULL)
		if (length(b) != ncol(M)) return(NULL)
		b[!is.finite(b)] = 0
		b
	}
	b_count = irls_coef(fast_poisson_regression_cpp, X, as.numeric(y))
	b_zero = irls_coef(fast_logistic_regression_cpp, Xzi, as.numeric(y == 0))
	if (is.null(b_count) || is.null(b_zero)) return(NULL)
	c(b_count, b_zero)
}

# fast_zero_augmented_poisson_cpp() with the two guards described above: a
# warm start on the zero-inflation ridge is dropped (cold start), and for a ZIP
# mixture (not hurdle) whose data have zeros and whose zero part is free, two
# more L-BFGS fits, from pscl's start and from that start with its zero part
# scaled by ZERO_AUGMENTED_SHARPENED_START_SCALE (v1.0.6-TODO-166), and the
# lowest negative log-likelihood is kept; a candidate must lower it by more than
# 1e-6. The candidate is tried only when the primary
# fit converged, so an unconverged primary fit still reaches the callers' own
# recovery paths unchanged. The hurdle likelihood factorizes into two concave
# GLM-type parts (no local maxima), so it gets the warm-start guard only.
fast_zero_augmented_poisson_cpp_guarded = function(X, y, Xzi, is_hurdle = FALSE, warm_start_params = NULL,
		warm_start_fisher_info = NULL, smart_cold_start = TRUE, estimate_only = FALSE,
		optimization_alg = "lbfgs", fixed_idx = NULL, fixed_values = NULL, weights = NULL) {
	edi_check_count_kernel_inputs("fast_zero_augmented_poisson_cpp", X, y, Xzi)
	y = as.numeric(y)
	if (!is.null(warm_start_params) && zero_augmented_warm_start_on_ridge(Xzi, warm_start_params, ncol(X))) {
		warm_start_params = NULL
		warm_start_fisher_info = NULL
	}
	fit_from = function(start, fisher, smart, alg) {
		kernel_args = list(X, y, Xzi,
			is_hurdle = is_hurdle,
			warm_start_params = start,
			warm_start_fisher_info = fisher,
			smart_cold_start = smart,
			estimate_only = estimate_only, optimization_alg = alg,
			fixed_idx = fixed_idx, fixed_values = fixed_values)
		# v1.1.0-TODO-321: case weights only when given, so the unweighted call is unchanged.
		if (!is.null(weights)) kernel_args$weights = as.numeric(weights)
		do.call(fast_zero_augmented_poisson_cpp, kernel_args)
	}
	fit = fit_from(warm_start_params, warm_start_fisher_info, smart_cold_start, optimization_alg)
	if (isTRUE(is_hurdle) || !isTRUE(fit$converged) || !any(y == 0 & (if (is.null(weights)) TRUE else weights > 0))) return(fit)
	n_cond = ncol(X)
	if (any(as.integer(fixed_idx) %in% (n_cond + seq_len(ncol(Xzi))))) return(fit)
	start = zero_augmented_pscl_start(X, y, Xzi)
	if (is.null(start)) return(fit)
	if (length(fixed_idx)) start[as.integer(fixed_idx)] = as.numeric(fixed_values)
	# v1.0.6-TODO-166: a second candidate from the same start with its zero part
	# scaled by ZERO_AUGMENTED_SHARPENED_START_SCALE, which reaches a higher ridge
	# the unscaled start misses (see the note above ZERO_AUGMENTED_RIDGE_ETA_EDGE).
	sharpened = start
	iz = n_cond + seq_len(ncol(Xzi))
	sharpened[iz] = ZERO_AUGMENTED_SHARPENED_START_SCALE * start[iz]
	best = fit
	v_best = zip_neg_loglik_r(fit$params, X, Xzi, y, weights = weights)
	candidates = list(pscl_start_lbfgs = start, pscl_start_sharpened_lbfgs = sharpened)
	for (nm in names(candidates)) {
		alt = tryCatch(fit_from(candidates[[nm]], NULL, FALSE, "lbfgs"), error = function(e) NULL)
		if (is.null(alt) || !isTRUE(alt$converged)) next
		v_alt = zip_neg_loglik_r(alt$params, X, Xzi, y, weights = weights)
		if (is.finite(v_alt) && (!is.finite(v_best) || v_alt < v_best - 1e-6)) {
			alt$start_candidate = nm
			best = alt
			v_best = v_alt
		}
	}
	best
}

# v1.0.6-TODO-103 (2026-11-19): is the zero-inflation (or hurdle) part of a
# full-data fit separated, i.e. on the ridge where its likelihood has no finite
# maximum? Two rules, either suffices:
#   * a fitted zero probability is numerically 0 or 1: |Xzi gamma| >=
#     qlogis(1 - 1e-8) ~ 18.4 for some subject, the rule
#     edi_logistic_n_fitted_extreme() applies to logistic fits; or
#   * the fit stopped earlier on the ridge: some |Xzi gamma| >= 10 and the
#     zero-part block of the observed information is not positive definite or
#     has smallest / largest eigenvalue below 1e-5 (a flat direction). Interior
#     maxima with one covariate-extreme subject keep that ratio above ~3e-4.
# A ZINB fit at its zero-inflation-off boundary (zero_inflation_at_boundary) is
# separated by definition. v1.0.6-TODO-159 (1), owner 2026-11-19: a separated
# zero-INFLATION part (not a hurdle) whose ridge points only toward "no
# inflation" -- every subject the ridge drives to the boundary is driven to
# pi -> 0, and no subject has a fitted inflation probability above 5% (zero logit
# <= qlogis(0.05) ~ -2.94, ZERO_AUGMENTED_NO_INFLATION_MAX_LOGIT) -- is the benign
# case of no (or arm-specific no) excess zeros, flagged no_inflation = TRUE; the
# ZINB zero-inflation-off boundary fit is the extreme of this. Callers give a
# message, not a warning. A subject pushed to pi ~ 1, or a sizeable fitted
# inflation anywhere next to subjects pushed to 0 (mixed directions), keeps the
# separation warning. On plain Poisson / negative-binomial data the MLE typically
# sends one arm to pi -> 0 and leaves the other at a small interior pi (0.5-4%),
# hence the 5% bound rather than "every logit <= -10".
# Returns list(separated, no_inflation, n_to_zero, max_pi, n_extreme, max_abs_eta).
# zero_info (v1.0.6-TODO-159 (2)): the zero-part block of the observed
# information, for a caller whose fit is not a ZIP / ZINB / hurdle-Poisson kernel
# fit (InferenceCountHurdleNegBin's separately fitted logistic hurdle part); fit
# then only needs params = c(<n_cond placeholders>, gamma).
zero_augmented_zero_part_separation = function(fit, X, y, Xzi, is_hurdle = FALSE, is_zinb = FALSE, zero_info = NULL) {
	none = list(separated = FALSE, no_inflation = FALSE, n_to_zero = 0L, max_pi = NA_real_, n_extreme = 0L, max_abs_eta = NA_real_)
	params = as.numeric(fit$params)
	n_cond = ncol(X)
	n_zi = ncol(Xzi)
	eta = zero_augmented_zero_part_eta(Xzi, params, n_cond)
	if (is.null(eta)) return(none)
	max_abs_eta = max(abs(eta))
	n_extreme = as.integer(sum(abs(eta) >= stats::qlogis(1 - 1e-8)))
	zinb_off = isTRUE(is_zinb) && isTRUE(fit$zero_inflation_at_boundary)
	out = list(
		separated = TRUE,
		no_inflation = !isTRUE(is_hurdle) && (zinb_off || all(eta <= ZERO_AUGMENTED_NO_INFLATION_MAX_LOGIT)),
		n_to_zero = if (zinb_off) length(eta) else as.integer(sum(eta <= -ZERO_AUGMENTED_RIDGE_ETA_EDGE)),
		max_pi = if (zinb_off) 0 else stats::plogis(max(eta)),
		n_extreme = n_extreme, max_abs_eta = max_abs_eta
	)
	if (zinb_off) return(out)
	# DECISION-v1.1.0-TODO-326b: a ZINB fit with variance carries the kernel's own verdict
	# (fast_zinb.cpp's zinb_zero_part_on_ridge(), the same two rules as below); use it, so the
	# warning, the NA zero-part rows and the kernel's count-block covariance always agree.
	ridge_flag = if (isTRUE(is_zinb) && is.list(fit)) fit$zero_part_separation_ridge else NULL
	if (is.logical(ridge_flag) && length(ridge_flag) == 1L && !is.na(ridge_flag)) return(if (ridge_flag) out else none)
	if (n_extreme > 0L) return(out)
	if (max_abs_eta < ZERO_AUGMENTED_RIDGE_ETA_EDGE) return(none)
	if (!is.null(zero_info)) {
		info = as.matrix(zero_info)
		if (nrow(info) != n_zi || ncol(info) != n_zi) return(out)
	} else {
		# ZINB has no Hessian export (get_zinb_hessian_cpp was removed in c251e84d; calling it
		# errored and every ZINB ridge case was reported as separated without this check), so
		# use the observed information that fast_zinb_cpp() returns with the fit.
		H = tryCatch(
			if (isTRUE(is_zinb)) {
				if (is.null(fit$observed_information)) NULL else -as.matrix(fit$observed_information)
			} else get_zero_augmented_poisson_hessian_cpp(X, as.numeric(y), Xzi, params, isTRUE(is_hurdle)),
			error = function(e) NULL
		)
		idx = n_cond + seq_len(n_zi)
		if (is.null(H) || nrow(as.matrix(H)) < max(idx)) return(out)
		info = -as.matrix(H)[idx, idx, drop = FALSE]
	}
	if (any(!is.finite(info))) return(out)
	ev = eigen((info + t(info)) / 2, symmetric = TRUE, only.values = TRUE)$values
	if (min(ev) <= 0 || min(ev) / max(ev) < 1e-5) out else none
}

# v1.0.6-TODO-103: after an accepted full-data fit (never inside resampling), mark
# a separated zero part nonestimable and warn once per object. The zero-part
# rows of the summary table become NA (the coefficients are wherever the
# optimizer stopped on the ridge, and their standard errors are meaningless);
# the count-part treatment estimate is kept, since the count part is identified
# in the ridge limit (it matches pscl::zeroinfl, which runs further along the
# ridge). The warning has class edi_zero_part_separation_warning, a subclass of
# edi_logistic_separation_warning, so suppressing either class silences it.
# v1.0.6-TODO-159 (1), owner 2026-11-19: when the zero-inflation part is pushed to
# "no inflation" for every subject (no excess zeros; see
# zero_augmented_zero_part_separation()'s no_inflation), the rows are still NA but
# the condition is a message of class edi_no_zero_inflation_message, not the
# warning (reason "no_zero_inflation"). A hurdle part has no such benign case: its
# zero probabilities model observed zeros, so a saturated hurdle part is ordinary
# logistic separation and keeps the warning.
edi_zero_augmented_flag_zero_part_separation = function(self, private, fit, X_fit, Xzi_fit, is_hurdle = FALSE, is_zinb = FALSE, zero_info = NULL) {
	private$cached_values$zero_part_nonestimable_reason = NULL
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	# Data with no zeros get the non-inflated fit with the zero part fixed at
	# pi ~ 0 by design (zero_inflation_fixed_args()); that is not separation.
	if (isTRUE(private$cached_values$zero_inflation_fallback)) return(invisible(FALSE))
	sep = tryCatch(
		zero_augmented_zero_part_separation(fit, X_fit, private$y, Xzi_fit, is_hurdle = is_hurdle, is_zinb = is_zinb, zero_info = zero_info),
		error = function(e) NULL
	)
	if (is.null(sep) || !isTRUE(sep$separated)) return(invisible(FALSE))
	component = if (isTRUE(is_hurdle)) "hurdle" else "zero"
	private$cached_values$zero_part_nonestimable_reason = if (isTRUE(sep$no_inflation)) "no_zero_inflation" else "zero_part_separated"
	if (!is.null(private$cached_values$zero_coefficients)) {
		private$cached_values$zero_coefficients[] = NA_real_
	}
	st = private$cached_values$summary_table
	if (!is.null(st)) {
		rows = startsWith(rownames(st), paste0(component, ":"))
		st[rows, ] = NA_real_
		private$cached_values$summary_table = st
	}
	if (isTRUE(private$cached_values$zero_part_separation_warned)) return(invisible(TRUE))
	private$cached_values$zero_part_separation_warned = TRUE
	if (isTRUE(sep$no_inflation)) {
		# v1.0.6-TODO-159 (1), owner 2026-11-19: no excess zeros is not a fault.
		count_model = if (isTRUE(is_zinb)) "negative binomial" else "Poisson"
		n_all = nrow(as.matrix(Xzi_fit))
		everyone = isTRUE(sep$max_pi <= 0.01)
		msg = paste0(
			class(self)[1], ": no evidence of zero inflation: ",
			if (everyone) "the fitted zero-inflation probability is essentially 0 for every subject"
			else paste0("the fitted zero-inflation probability is driven to 0 for ", sep$n_to_zero, " of ", n_all,
				" subjects (at most ", signif(100 * sep$max_pi, 2), "% for the rest)"),
			", so the zero-inflation coefficients are not identified and are reported as NA; ",
			"the count-part estimate is unaffected",
			if (everyone) paste0(" (a plain ", count_model, " model fits these data)") else "",
			". Suppress with suppressMessages(expr, classes = \"edi_no_zero_inflation_message\")."
		)
		message(structure(
			class = c("edi_no_zero_inflation_message", "message", "condition"),
			list(message = paste0(msg, "\n"), call = NULL, n_to_zero = sep$n_to_zero, n = n_all,
				max_pi = sep$max_pi, max_abs_eta = sep$max_abs_eta, component = component)
		))
		return(invisible(TRUE))
	}
	part = if (isTRUE(is_hurdle)) "hurdle (zero vs. positive)" else "zero-inflation"
	msg = paste0(
		class(self)[1], ": the ", part, " part is separated: ",
		if (sep$n_extreme > 0L) paste0(sep$n_extreme, " of ", nrow(as.matrix(Xzi_fit)), " fitted zero probabilities are numerically 0 or 1")
		else paste0("its likelihood is flat along a direction where a fitted zero logit reaches ", signif(sep$max_abs_eta, 3)),
		", so its maximum likelihood estimate does not exist and its coefficients are reported as NA. ",
		zero_augmented_separation_count_note(fit, is_zinb),
		"Consider randomization or bootstrap inference, or a simpler ", part, " formula. ",
		"Suppress with suppressWarnings(expr, classes = \"edi_zero_part_separation_warning\")."
	)
	warning(structure(
		class = c("edi_zero_part_separation_warning", "edi_logistic_separation_warning", "warning", "condition"),
		list(message = msg, call = NULL, n_extreme = sep$n_extreme, n = nrow(as.matrix(Xzi_fit)),
			max_abs_eta = sep$max_abs_eta, component = component, link = "logit")
	))
	invisible(TRUE)
}

# The count-part sentence of the zero-part separation warning. DECISION-v1.1.0-TODO-326b: a ZINB fit
# with variance on the ridge carries the kernel's ridge-limit count-block covariance (the separated zero
# probabilities held at their limits, no pseudo-inverse), so its standard error is stated as such, or as
# NA when the count part is not identified on the ridge either.
# DECISION-v1.1.0-TODO-325e: a ZIP / hurdle-Poisson fit certified in the separation limit
# (zero_part_ridge_certified, see fast_zero_augmented_poisson.cpp) carries the same covariance types.
zero_augmented_separation_count_note = function(fit, is_zinb = FALSE) {
	ct = if (is.list(fit) && (isTRUE(is_zinb) || isTRUE(fit$zero_part_ridge_certified))) fit$covariance_type else NULL
	if (identical(ct, "count_block_zero_part_separated")) {
		return(paste0("The count-part treatment estimate is still reported, with a standard error from the ",
			"count-part information in the separation limit (the separated zero probabilities held at 0 or 1). "))
	}
	if (identical(ct, "zero_part_separated_count_unidentified")) {
		return(paste0("The count-part treatment estimate is still reported, but its standard error is NA: the ",
			"count part is not identified in the separation limit either. "))
	}
	"The count-part treatment estimate is still reported; its standard error and Wald inference may be unreliable. "
}

# Keep a usable point estimate when the model standard error is unavailable.
# v1.0.7-TODO-137: put the Wald treatment SE into the cached summary's
# conditional treatment row (z and p recomputed), so get_summary() agrees with
# the Wald CI when that SE came from a fallback the table was not built from.
za_sync_summary_treatment_se = function(private, se) {
	st = private$cached_values$summary_table
	if (!is.matrix(st) || !("conditional:w" %in% rownames(st))) return(invisible(NULL))
	se = suppressWarnings(as.numeric(se)[1L])
	if (!is.finite(se) || se <= 0) return(invisible(NULL))
	est = st["conditional:w", 1L]
	st["conditional:w", 2L] = se
	st["conditional:w", 3L] = est / se
	st["conditional:w", 4L] = 2 * stats::pnorm(-abs(est / se))
	private$cached_values$summary_table = st
	invisible(NULL)
}

za_cached_conditional_estimate = function(private, estimate_only) {
	mod = private$cached_mod
	if (!is.null(mod)) {
		private$cached_values$beta_hat_T = as.numeric(mod$beta_hat_T %||% mod$params[2L])[1L]
		if (!estimate_only) {
			ssq = mod$ssq_b_j
			ssq = if (length(ssq) >= 1L) as.numeric(ssq)[1L] else NA_real_
			if (is.finite(ssq) && ssq > .Machine$double.eps) {
				private$cached_values$s_beta_hat_T = sqrt(ssq)
				private$clear_nonestimable_state()
			} else {
				# DECISION-v1.1.0-TODO-326b: a fit-specific reason (zero part separated, count part unidentified) wins.
				if (is.character(mod$se_na_reason)) private$cache_nonestimable_se(mod$se_na_reason)
				else private$cache_nonestimable_se("model_standard_error_unavailable")
			}
		}
	}
	private$cached_values$beta_hat_T
}

za_unsupported_bootstrap_type = function(self, type) {
	if (is.null(type) || !identical(tolower(type), "bca")) return(FALSE)
	edi_stop_unsupported_procedure(self, "bca_bootstrap")
}

za_unavailable_interval = function(alpha) {
	edi_na_ci(alpha)
}
