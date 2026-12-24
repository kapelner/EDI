#' Dependent-censoring transformation component source
#'
#' Source list for the dependent-censoring transformation survival component.
#'
#' @keywords internal
# DECISION-v1.0.7-TODO-280b (b): the treatment estimate is reported when the maximum has atanh(rho) on the kernel's
# clamp (+-3), with one classed warning per object (field `rho`). Reads the clamp off the parameters, as
# wald_likelihood_parts() does. Never changes a returned value. Silent while a resampling operation is active.
edi_warn_dep_cens_rho_boundary_once = function(self, private, params) {
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	if (isTRUE(private$dep_cens_rho_boundary_warned)) return(invisible(FALSE))
	atanh_rho = as.numeric(params)[length(params)]
	if (!is.finite(atanh_rho) || abs(atanh_rho) < 3 - 1e-6) return(invisible(FALSE))
	private$dep_cens_rho_boundary_warned = TRUE
	rho = tanh(atanh_rho)
	msg = paste0(
		class(self)[1L], ": the estimated correlation between event and censoring times is at its limit (rho = ",
		sprintf("%.3f", rho), "). The treatment estimate is still reported, but its model-based standard error treats ",
		"rho as known, so it may be too small, and the estimate can depend strongly on rho. ",
		"Suppress with suppressWarnings(expr, classes = \"edi_dep_cens_rho_boundary_warning\")."
	)
	warning(structure(
		class = c("edi_dep_cens_rho_boundary_warning", "warning", "condition"),
		list(message = msg, call = NULL, rho = rho)
	))
	invisible(TRUE)
}

SurvivalDepCensTransformSource = list(
	public = list(
		#' @description Initialize inference for the bivariate log-normal
		#'   dependent-censoring transformation model; see
		#'   \code{\link[EDI:InferenceSurvivalDepCensTransformRegr]{InferenceSurvivalDepCensTransformRegr}}
		#'   for the model form. Does not fit the model; the fit is deferred to
		#'   the first call to \code{compute_estimate()} or a method that requires
		#'   it.
		#' @param des_obj A completed \code{Design} object with a survival response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose Whether to print progress messages.
		#' @param smart_cold_start_default Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			if (should_run_asserts()) {
				assertFormula(model_formula, null.ok = TRUE)
			}
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
		},
		#' @description Fits the joint bivariate log-normal event/censoring
		#'   transformation model by maximum likelihood and returns the event-time
		#'   log-time-ratio estimate \eqn{\hat\beta_T}; see
		#'   \code{\link[EDI:InferenceSurvivalDepCensTransformRegr]{InferenceSurvivalDepCensTransformRegr}}
		#'   for the model form.
		#' @param estimate_only If TRUE, skip standard-error computation and cache
		#'   only the point estimate; used by randomization and bootstrap resampling
		#'   paths.
		#' @return The treatment-effect point estimate, a numeric scalar on this class's estimand
		#'   scale (see the class description), or \code{NA_real_} when it cannot be estimated. The value is
		#'   cached on the object for the other inference methods.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		#' @description Reports the Bayesian-bootstrap weighted re-estimate as
		#'   unavailable for this model. The joint dependent-censoring likelihood
		#'   takes no observation weights, and the weighted Cox fit formerly used in
		#'   its place estimates a log hazard ratio under independent censoring, a
		#'   different quantity from this class's log time ratio.
		#' @param subject_or_block_weights Subject-, block-, cluster-, or matched-set
		#'   bootstrap weights (unused).
		#' @param estimate_only Unused; accepted for the shared signature.
		#' @return Does not return: this class never supports the Bayesian bootstrap (declared in the
		#'   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			edi_stop_unsupported_procedure(self, "bayesian_bootstrap")
		}
	),
	private = list(
		# 2026-08-20 (fix_inference_hierarchy.md "Base Deletion" / per-class
		# migration ladders): pinned method (not a private impl, since
		# NonparametricBootstrap's compute_bootstrap_confidence_interval is a
		# full self-contained implementation) -- see
		# compute_bootstrap_confidence_interval's own comment above.
		nonparam_boot_compute_bootstrap_confidence_interval = InferenceNonParamBootstrap$private_methods$compute_bootstrap_confidence_interval_private,
		# See inference_incid_log_regr_private's cached_mod entry
		# (inference_incidence_logit.R) for the eager-NULL-dropping
		# explanation. cached_vc_params was previously undeclared entirely.
		cached_mod = NULL,
		max_abs_reasonable_coef = 1e4,
		# A field, not a cached_values entry: the bootstrap verb swaps cached_values while it runs.
		dep_cens_rho_boundary_warned = FALSE,
		dep_cens_percentile_bootstrap_ci = function(alpha = 0.05, B = 501, min_number_usable_samples = 10, show_progress = TRUE,
				reimpute_missing_vals_each_resample = NULL, bootstrap_type = NULL){
			# v1.1.0-TODO-299: a non-default resampling scheme (`resample`) is passed only when given.
			theta = tryCatch(
				if (is.null(bootstrap_type)) private$approximate_bootstrap_distribution_beta_hat_T_private(B = B, show_progress = show_progress,
					reimpute_missing_vals_each_resample = reimpute_missing_vals_each_resample) else
					private$approximate_bootstrap_distribution_beta_hat_T_private(B = B, show_progress = show_progress, bootstrap_type = bootstrap_type,
						reimpute_missing_vals_each_resample = reimpute_missing_vals_each_resample),
				error = function(e) numeric()
			)
			theta = as.numeric(theta)
			theta = theta[is.finite(theta)]
			if (length(theta) < as.integer(min_number_usable_samples)) {
				edi_record_procedure_failure(self, private, "dep_cens_transform_bootstrap_ci_unstable", "estimate")
				out = edi_na_ci(alpha)
			} else {
				out = as.numeric(edi_quantile(theta, probs = c(alpha / 2, 1 - alpha / 2), names = FALSE, type = 8))
				if (length(out) < 2L || !all(is.finite(out))) {
					edi_record_procedure_failure(self, private, "dep_cens_transform_bootstrap_ci_unstable", "estimate")
					out = c(NA_real_, NA_real_)
				}
			}
			names(out) = edi_ci_names(alpha)
			out
		},
		dep_cens_validate_bootstrap_ci = function(ci, alpha = 0.05){
			ci = as.numeric(ci)
			if (length(ci) >= 2L && all(is.finite(ci[1:2]))) return(edi_name_ci(ci[1:2], alpha))
			# Do not replace a bootstrap interval because of its sign, magnitude, or
			# relation to a Wald interval.  Those data-dependent checks suppress
			# bootstrap rejections selectively.  Genuine numerical failure remains
			# unavailable for every CI type.
			edi_record_procedure_failure(self, private, "dep_cens_transform_bootstrap_ci_unstable", "se")
			out = edi_na_ci(alpha)
			names(out) = edi_ci_names(alpha)
			out
		},
		best_X_colnames = NULL,
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			if (is.null(private$best_X_colnames)){
				private$shared(estimate_only = TRUE)
			}
			if (is.null(private$best_X_colnames)){
				return(self$compute_estimate(estimate_only = estimate_only))
			}
			X_cols = private$best_X_colnames
			X_data = private$get_X()
			if (length(X_cols) == 0L){
				X = cbind(`(Intercept)` = 1, treatment = private$w)
			} else {
				X_cov = X_data[, intersect(X_cols, colnames(X_data)), drop = FALSE]
				X = cbind(`(Intercept)` = 1, treatment = private$w, X_cov)
			}
			n_params = 2 * ncol(X) + 3L
			has_vc = !is.null(private$cached_vc_params) && length(private$cached_vc_params) == 3L && all(is.finite(private$cached_vc_params))
			vc_start = n_params - 2L
			res = fast_dep_cens_transform_optim_cpp(
				y = private$y, dead = private$dead, X = X,
				warm_start_params = private$get_fit_warm_start_for_length("params", n_params),
				warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
				smart_cold_start = private$smart_cold_start_default,
				estimate_only = estimate_only,
				fixed_idx    = if (has_vc) as.integer(vc_start:(vc_start + 2L)) else NULL,
				fixed_values = if (has_vc) as.numeric(private$cached_vc_params) else NULL
			)
			if (is.null(res) || !is.finite(res$b[2])){
				return(NA_real_)
			}
			private$set_fit_warm_start(res$b, "params", fisher = res$fisher_information)
			as.numeric(res$b[2])
		},
		# v1.0.7-TODO-252 (DECISION (b)). Returns a nonestimable reason when the
		# likelihood on design X has no maximum, else NULL. Sufficient condition,
		# checked for the censoring model (status 0) and the event model (status 1):
		# (i) X fits the log-times of the rows with that status exactly, and
		# (ii) some coefficient vector doing so puts every other row's log-time on
		# or below that model's fitted line (X_other beta >= log y_other).
		# Then, with the other parameters fixed, sending that model's sigma -> 0
		# makes each of its own rows' density grow like 1 / sigma while every other
		# row's factor P(that time exceeds y | y) stays bounded away from 0, so the
		# likelihood rises without bound. This is a proof, so the check refuses no
		# design that has an MLE. Example: Sleuth3::ex0431, where the only censored
		# subjects are 3 treated ones all censored at 122.
		dep_cens_unbounded_likelihood_reason = function(X){
			# v1.1.0-TODO-321: the numerics (SVD rank and exact-fit test, null space,
			# feasibility of A (beta0 + N z) >= b) run in C++; see
			# dep_cens_unbounded_likelihood_code_internal() in fast_survival_models_optim.cpp.
			if (!is.double(X)) storage.mode(X) = "double"
			# v1.0.7-TODO-287: a separated treatment (e.g. every treated subject censored): a censored row's factor
			# P(T > c | C = c) keeps rising with its event-time predictor while the event rows stay put.
			if (isTRUE(edi_treatment_separated(X, private$dead, 2L, "survival"))) return("dep_cens_extreme_treatment_coefficient")
			code = dep_cens_unbounded_likelihood_code_cpp(X, as.numeric(private$y), as.numeric(private$dead))
			switch(as.character(code),
				"1" = "dep_cens_censoring_times_fit_exactly",
				"2" = "dep_cens_event_times_fit_exactly",
				NULL)
		},
		# Retry ladder for a non-converged dep-cens fit; see generate_mod().
		dep_cens_fit_retry = function(X_fit, failed = NULL, estimate_only = FALSE){
			n_params = 2L * ncol(X_fit) + 3L
			fit = function(...) tryCatch(fast_dep_cens_transform_optim_cpp(
				y = private$y, dead = private$dead, X = X_fit, ...), error = function(e) NULL)
			cold = fit(warm_start_params = rep(0, n_params), smart_cold_start = FALSE)
			if (!is.null(cold) && isTRUE(cold$converged)) return(cold)
			if (!isTRUE(estimate_only)) return(NULL)
			drift = function(r) if (!is.null(r) && length(r$b) == n_params && is.finite(r$b[n_params])) r$b[n_params] else NA_real_
			a = drift(failed); if (!is.finite(a)) a = drift(cold)
			bound = if (is.finite(a) && a < 0) -3 else 3
			b_ols = tryCatch(as.numeric(dep_cens_log_time_ols_start_cpp(X_fit, as.numeric(private$y))), error = function(e) NULL)
			if (is.null(b_ols) || length(b_ols) != ncol(X_fit) || !all(is.finite(b_ols))) b_ols = rep(0, ncol(X_fit))
			res = fit(warm_start_params = c(b_ols, b_ols, 0, 0, bound), smart_cold_start = FALSE,
				estimate_only = TRUE, fixed_idx = as.integer(n_params), fixed_values = bound)
			if (!is.null(res) && isTRUE(res$converged) && is.finite(res$b[2L])) res else NULL
		},
		supports_reusable_bootstrap_worker = function(){
			TRUE
		},
		supports_likelihood_tests = function(){
			TRUE
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X_fit = ctx$X
			y = as.numeric(private$y)
			dead = as.numeric(private$dead)
			j_treat = 2L  # treatment is second param = beta_event[treatment]
			n_params = 2L * ncol(X_fit) + 3L
			list(
				X = X_fit, y = y, dead = dead, j = j_treat,
				full_fit = private$cached_mod,
				# TODO-180: `start` (the previous delta's null fit, carried by the
				# warm wrapper during CI inversion / repeated p-values) is ignored.
				# Warm-starting from it can converge to a different constrained
				# optimum, so p(delta) depended on what the object computed before
				# (rep 9 `~.`: score p at the upper score-CI endpoint 0.050 on the
				# same object vs 0.771 fresh). Deterministic starts instead: (1) the
				# call a fresh object makes (start = NULL -> the object's own warm
				# start and warm Fisher; bit-identical to the old fresh-object
				# path), (2) the full fit with beta_T = delta and no warm Fisher,
				# (3) a cold start. A later start replaces the first only on a
				# neg-loglik gain > 1e-6 and only if it converged.
				fit_null = function(delta, start = NULL){
					fit_from = function(warm_start_params, warm_fisher) tryCatch(fast_dep_cens_transform_optim_cpp(
						y = y, dead = dead, X = X_fit, warm_start_params = warm_start_params,
						warm_start_fisher_info = warm_fisher,
						estimate_only = TRUE,
						smart_cold_start = private$smart_cold_start_default,
						fixed_idx = j_treat, fixed_values = delta
					), error = function(e) NULL)
					nll_of = function(f){
						if (is.null(f) || length(f$b) != n_params || any(!is.finite(f$b))) return(NA_real_)
						v = as.numeric(f$neg_loglik)
						if (length(v) == 1L && is.finite(v)) v else NA_real_
					}
					best = fit_from(private$get_fit_warm_start_for_length("params", n_params),
						private$get_fit_warm_start_fisher(n_params))
					best_nll = nll_of(best)
					full_b = as.numeric(private$cached_mod$b)
					full_start = if (length(full_b) == n_params && all(is.finite(full_b))) replace(full_b, j_treat, delta) else NULL
					alt_starts = list(full_start, NULL)
					if (is.null(full_start)) alt_starts = list(NULL)
					for (ws in alt_starts){
						cand = fit_from(ws, NULL)
						cand_nll = nll_of(cand)
						if (!is.finite(cand_nll) || isFALSE(cand$converged)) next
						if (!is.finite(best_nll) || cand_nll < best_nll - 1e-6){
							best = cand
							best_nll = cand_nll
						}
					}
					best
				},
				extract_start = function(fit){
					as.numeric(fit$b)
				},
				score = function(fit){
					get_dep_cens_transform_score_cpp(X_fit, y, dead, as.numeric(fit$b))
				},
				observed_information = function(fit){
					-get_dep_cens_transform_hessian_cpp(X_fit, y, dead, as.numeric(fit$b))
				},
				fisher_information = function(fit){
					-get_dep_cens_transform_hessian_cpp(X_fit, y, dead, as.numeric(fit$b))
				},
				information = function(fit){
					-get_dep_cens_transform_hessian_cpp(X_fit, y, dead, as.numeric(fit$b))
				},
				neg_loglik = function(fit){ as.numeric(fit$neg_loglik) }
			)
		},
		generate_mod = function(estimate_only = FALSE){
			# TODO-188 (v1.0.5): the full-data dep-cens likelihood is bimodal in rho.
			# One start (the object's warm start, else the C++ default with
			# atanh(rho) = 0) could stop in the wrong mode. Calibration generator
			# (n = 200, Bernoulli, reps 1-25 x {~1, ~.}): 7 of 49 estimable fits sat
			# in a rho > 0 mode (or short of the clamp) while the MLE had rho ~ -0.9,
			# with nll gains up to 12.3 (`~.` rep 15) and beta_T moving up to 0.31
			# (`~.` rep 9: 0.050 -> -0.262); null fits then landed below the "full"
			# nll. `~1` rep 8 had no converged fit at all (MLE on the rho clamp).
			# Deterministic starts, no RNG: (1) the old call (warm start + warm
			# Fisher, else C++ default), so a fit already at the MLE is
			# bit-identical; (2) the C++ default, if (1) was a warm start; (3)
			# start (1)'s fit with the sign of atanh(rho) flipped; (4-7) OLS betas
			# with atanh(rho) = -2, 2, -3, 3 (+-3 is the C++ clamp; `~1` rep 8's
			# MLE is on it and only the +3 start reaches it); (8) a restart from the
			# best so far (resets the LBFGS memory; fixes stopping-tolerance
			# shortfalls of ~1e-6). In an ablation over those 50 fits, zeros and
			# atanh(rho) = +-1 found no optimum this set misses. A later start
			# replaces the incumbent only if it converged and lowers the nll by
			# > 1e-6. Every start keeps the old call's estimate_only = FALSE (the
			# Fisher information it returns becomes the warm Fisher of later fits).
			# Each fit costs ~1-2 ms at n = 200. Returns list(best, first); best is
			# NULL if no start converged, and dep_cens_fit_retry() then runs on first.
			# (A local closure, not a private method: the component contract in
			# contracts_mixins.R lists every private method.)
			dep_cens_multistart_fit = function(X_fit){
				n_params = 2L * ncol(X_fit) + 3L
				p = ncol(X_fit)
				fit = function(ws, smart = FALSE, fisher = NULL) tryCatch(fast_dep_cens_transform_optim_cpp(
					y = private$y, dead = private$dead, X = X_fit, warm_start_params = ws,
					warm_start_fisher_info = fisher, smart_cold_start = smart), error = function(e) NULL)
				nll_of = function(f){
					if (is.null(f) || !isTRUE(f$converged) || length(f$b) != n_params || any(!is.finite(f$b))) return(NA_real_)
					v = as.numeric(f$neg_loglik)
					if (length(v) == 1L && is.finite(v)) v else NA_real_
				}
				best = NULL
				best_nll = NA_real_
				consider = function(cand){
					cand_nll = nll_of(cand)
					if (!is.finite(cand_nll)) return(invisible(NULL))
					if (!is.finite(best_nll) || cand_nll < best_nll - 1e-6){
						best <<- cand
						best_nll <<- cand_nll
					}
					invisible(NULL)
				}
				ws1 = private$get_fit_warm_start_for_length("params", n_params)
				smart1 = isTRUE(private$smart_cold_start_default)
				first = fit(ws1, smart = smart1, fisher = private$get_fit_warm_start_fisher(n_params))
				consider(first)
				if (!is.null(ws1) || !smart1) consider(fit(NULL, smart = TRUE))
				if (is.finite(nll_of(first))) {
					flip = as.numeric(first$b)
					flip[n_params] = -flip[n_params]
					consider(fit(flip))
				}
				b_ols = tryCatch(as.numeric(dep_cens_log_time_ols_start_cpp(X_fit, as.numeric(private$y))), error = function(e) NULL)
				if (is.null(b_ols) || length(b_ols) != p || !all(is.finite(b_ols))) b_ols = rep(0, p)
				for (a in c(-2, 2, -3, 3)) consider(fit(c(b_ols, b_ols, 0, 0, a)))
				if (!is.null(best)) consider(fit(as.numeric(best$b)))
				list(best = best, first = first)
			}
			X_full = private$build_design_matrix()
			unbounded_reason = NULL
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				# required_cols must protect BOTH the intercept (col 1) and
				# treatment (col 2) from the hardened QR column-dropping
				# fallback. Before this fix, only treatment was pinned, so a
				# failed full-model fit could fall back to dropping the
				# intercept, leaving X = [treatment] alone; with treatment
				# coded {0,1} (not centered), that forces log(T)=0 when
				# w=0, so the treatment coefficient absorbs the entire
				# nonzero baseline log-time. Reproduced directly against
				# fast_dep_cens_transform_optim_cpp: with the intercept
				# present, mean beta_hat under H0 was ~0.005; with it
				# dropped, ~0.71 (matching the baseline), exactly the ~0.6
				# mean bias reported against a coverage truth of ~0.13.
				# Same root cause and fix pattern as the 2026-09-03 fix to
				# SurvivalGLMMWeibullFrailtyNormalOneLikSource.
				required_cols = c(1L, 2L),
				fit_fun = function(X_fit){
					# v1.0.7-TODO-252 (DECISION (b)): refuse a design on which the
					# likelihood provably has no maximum, before any start can stop
					# at an arbitrary point and call it converged.
					unbounded = private$dep_cens_unbounded_likelihood_reason(X_fit)
					if (!is.null(unbounded)) {
						unbounded_reason <<- unbounded
						return(NULL)
					}
					ms = dep_cens_multistart_fit(X_fit)
					res = ms$best
					if (is.null(res)) {
						# TODO-111 (fourth pass): the C++ objective clamps atanh(rho)
						# to [-3, 3] but its analytic gradient is not zeroed there, so
						# whenever the MLE sits on the rho boundary (common on
						# bootstrap resamples of small / zero-covariate fits) LBFGS
						# keeps pushing a flat coordinate and throws -> value NaN,
						# converged = FALSE (~45% of replicates at n = 40).  Retry:
						# (1) a cold zero start (can find an interior optimum), then
						# (2) for estimate-only fits, the smooth constrained problem
						# with atanh(rho) pinned at the boundary the failed fit drifted to.
						# Reached only when no TODO-188 multistart start converged.
						retry = private$dep_cens_fit_retry(X_fit, failed = ms$first, estimate_only = estimate_only)
						if (is.null(retry)) return(NULL)
						res = retry
					}
					list(
						b = as.numeric(res$b),
						neg_loglik = as.numeric(res$neg_loglik),
						fisher_information = res$fisher_information,
						ssq_b_2 = if (estimate_only || is.null(res$vcov) || nrow(res$vcov) < 2L) NA_real_
						          else as.numeric(res$vcov[2L, 2L]),
						# v1.1.0-TODO-294 plan TODO-5: the inverse observed information over every parameter, the bread
						# of edi_wald()'s sandwich types
						# (not named `vcov`: edi_full_fit_pieces() reads a `vcov` as the coefficients' covariance)
						sandwich_vcov = if (estimate_only) NULL else res$vcov
					)
				},
				fit_ok = function(mod, X_fit, keep){
					if (is.null(mod) || length(mod$b) < 2L || !is.finite(mod$b[2]) ||
					    abs(mod$b[2]) > private$max_abs_reasonable_coef) return(FALSE)
					if (estimate_only) return(TRUE)
					is.finite(mod$ssq_b_2) && mod$ssq_b_2 > 0
				}
			)
			# A rejected variance can leave a usable point estimate. A rejected
			# treatment coefficient cannot seed the model or its likelihood tests.
			if (isFALSE(attempt$fit_accepted) && !is.null(attempt$fit)) {
				beta = as.numeric(attempt$fit$b)[2L]
				if (!is.finite(beta) || abs(beta) > private$max_abs_reasonable_coef) {
					private$cached_values$generate_mod_nonestimable_reason = "dep_cens_treatment_coefficient_unusable"
					attempt["fit"] = list(NULL)
				}
			}
			if (!is.null(attempt$fit)){
				private$set_fit_warm_start(attempt$fit$b, "params", fisher = attempt$fit$fisher_information)
				private$best_X_colnames = setdiff(colnames(attempt$X), c("(Intercept)", "treatment"))
				vc_vals = as.numeric(tail(attempt$fit$b, 3L))
				if (all(is.finite(vc_vals))) private$cached_vc_params = vc_vals
				private$cached_values$likelihood_test_context = list(X = attempt$X)
				edi_warn_dep_cens_rho_boundary_once(self, private, attempt$fit$b)
			} else {
				private$cached_values$likelihood_test_context = NULL
				# v1.0.7-TODO-252: name the reason when the fit was refused because
				# the likelihood has no maximum on the design the walk ended on.
				if (!is.null(unbounded_reason))
					private$cached_values$generate_mod_nonestimable_reason = unbounded_reason
			}
			attempt$fit
		},
		supports_lik_ratio_param_bootstrap = function() TRUE,
		simulate_under_lik_null = function(spec, delta, null_fit){
			params_null  = as.numeric(null_fit$b)
			n_params     = length(params_null)
			X_fit        = spec$X
			j            = spec$j
			n            = nrow(X_fit)
			p            = ncol(X_fit)

			beta_event   = params_null[seq_len(p)]
			beta_cens    = params_null[(p + 1L):(2L * p)]
			log_sig_e    = params_null[2L * p + 1L]
			log_sig_c    = params_null[2L * p + 2L]
			atanh_rho    = params_null[2L * p + 3L]

			sigma_event  = exp(min(log_sig_e, 8))
			sigma_cens   = exp(min(log_sig_c, 8))
			rho          = tanh(atanh_rho)
			if (!is.finite(sigma_event) || !is.finite(sigma_cens) || !is.finite(rho)) return(NULL)

			mu_event     = as.numeric(X_fit %*% beta_event)
			mu_cens      = as.numeric(X_fit %*% beta_cens)

			z1           = rnorm(n)
			z_extra      = rnorm(n)
			z2           = rho * z1 + sqrt(max(1 - rho^2, 0)) * z_extra

			T_sim        = exp(mu_event + sigma_event * z1)
			C_sim        = exp(mu_cens  + sigma_cens  * z2)

			# v1.0.7-TODO-216: draw every unit's censoring time from the fitted joint
			# model. The refit models C jointly with T, so keeping the observed
			# censoring times of censored units misspecified each replicate and
			# shifted the parametric-bootstrap estimate by about 0.6 SD at any n.
			y_sim        = pmin(T_sim, C_sim)
			event_sim    = as.integer(T_sim <= C_sim)

			ws           = private$get_fit_warm_start_for_length("beta", n_params) %||% params_null
			warm_fisher  = private$get_fit_warm_start_fisher(n_params)
			capture_dir  = Sys.getenv("EDI_CAPTURE_DEP_CENS_PARAM_BOOT_DRAW", unset = "")
			if (nzchar(capture_dir)) {
				dir.create(capture_dir, recursive = TRUE, showWarnings = FALSE)
				suspicious_reasons = c(
					if (length(unique(event_sim[is.finite(event_sim)])) < 2L) "single_event_class",
					if (any(!is.finite(y_sim))) "nonfinite_y_sim",
					if (any(y_sim <= 0, na.rm = TRUE)) "nonpositive_y_sim",
					if (any(!is.finite(event_sim))) "nonfinite_event_sim",
					if (any(!event_sim %in% c(0L, 1L), na.rm = TRUE)) "nonbinary_event_sim",
					if (any(!is.finite(params_null))) "nonfinite_params_null",
					if (any(!is.finite(ws))) "nonfinite_warm_start",
					if (!is.null(warm_fisher) && any(!is.finite(warm_fisher))) "nonfinite_warm_fisher"
				)
				capture_file = file.path(
					capture_dir,
					sprintf(
						"dep_cens_param_boot_draw_pid%s_%s_%06d.rds",
						Sys.getpid(),
						format(Sys.time(), "%Y%m%d_%H%M%OS3"),
						sample.int(1e6, 1L)
					)
				)
				saveRDS(list(
					X_fit = X_fit,
					y_sim = y_sim,
					event_sim = event_sim,
					params_null = params_null,
					ws = ws,
					warm_start_fisher_info = warm_fisher,
					delta = delta,
					j = j,
					n = n,
					p = p,
					suspicious = length(suspicious_reasons) > 0L,
					suspicious_reasons = suspicious_reasons
				), capture_file)
			}
			full         = tryCatch(
				fast_dep_cens_transform_optim_cpp(
					X = X_fit, y = y_sim, dead = event_sim,
					estimate_only = FALSE,
					warm_start_params = ws,
					warm_start_fisher_info = warm_fisher
				),
				error = function(e) NULL
			)
			if (is.null(full) || !isTRUE(full$converged)) return(NULL)
			list(
				full_fit = full,
				fit_null = function(d, start = NULL){
					ws2 = start %||% private$get_fit_warm_start_for_length("beta", n_params) %||% params_null
					f2  = tryCatch(
						fast_dep_cens_transform_optim_cpp(
							X = X_fit, y = y_sim, dead = event_sim,
							estimate_only = FALSE,
							warm_start_params = ws2,
							warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
							fixed_idx = j, fixed_values = d
						),
						error = function(e) NULL
					)
					if (is.null(f2) || !isTRUE(f2$converged)) return(NULL)
					f2
				},
				neg_loglik = function(fit) as.numeric(fit$neg_loglik %||% fit$neg_ll)
			)
		},
				build_design_matrix = function(){
			X_cov = private$get_X()
			if (is.null(X_cov) || ncol(X_cov) == 0) {
				X = cbind(`(Intercept)` = 1, treatment = private$w)
			} else {
				X = cbind(`(Intercept)` = 1, treatment = private$w, X_cov)
			}
			X
		},
		# @description Reports the Bayesian-bootstrap two-sided p-value as
		#   unavailable for this model (see
		#   \code{compute_estimate_with_bootstrap_weights()}).
		# @param delta Null treatment-effect value. Default 0.
		# @param B Number of Bayesian-bootstrap draws (unused).
		# @param type P-value type (unused).
		# @param na.rm Unused; accepted for the shared signature.
		# @param show_progress Unused; accepted for the shared signature.
		# @param min_number_usable_samples Unused; accepted for the shared signature.
		# @param weighting_unit_type Unused; accepted for the shared signature.
		# @param min_fraction_usable_samples Unused; accepted for the shared signature.
		# @return Does not return: this class never supports the Bayesian bootstrap (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		compute_bayesian_bootstrap_two_sided_pval_private = function(delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95){
			edi_estimate_type_gate(self, private, "other", "compute_bayesian_bootstrap_two_sided_pval")
			# Same argument checks as the shared method, so a bad delta errors here too.
			if (should_run_asserts()) assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			edi_stop_unsupported_procedure(self, "bayesian_bootstrap")
		},
		# @description Reports the Bayesian-bootstrap confidence interval as
		#   unavailable for this model (see
		#   \code{compute_estimate_with_bootstrap_weights()}).
		# @param alpha Significance level. Default 0.05.
		# @param B Number of Bayesian-bootstrap draws (unused).
		# @param type Interval type (unused).
		# @param na.rm Unused; accepted for the shared signature.
		# @param show_progress Unused; accepted for the shared signature.
		# @param min_number_usable_samples Unused; accepted for the shared signature.
		# @param weighting_unit_type Unused; accepted for the shared signature.
		# @return Does not return: this class never supports the Bayesian bootstrap (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		compute_bayesian_bootstrap_confidence_interval_private = function(alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL){
			edi_estimate_type_gate(self, private, "other", "compute_bayesian_bootstrap_confidence_interval")
			# Same argument checks as the shared method, so a bad alpha errors here too.
			if (should_run_asserts()) assert_open_unit_interval(alpha)
			edi_stop_unsupported_procedure(self, "bayesian_bootstrap")
		},
		# @description Reports jackknife bias correction as unavailable for this
		#   model; leave-one-out bias correction is unstable for the
		#   dependent-censoring transformation likelihood on small censored samples.
		# @param unit Deletion unit. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		estimate_type_jackknife_bc = function(unit = "auto"){
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Reports jackknife bias estimate as unavailable for this model.
		# @param unit Deletion unit. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		estimate_type_jackknife_bias = function(unit = "auto"){
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Reports jackknife standard error as unavailable for this model.
		# @param unit Deletion unit. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		compute_jackknife_std_error_private = function(unit = "auto"){
			edi_estimate_type_gate(self, private, "other", "compute_jackknife_std_error")
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Reports jackknife Wald two-sided p-value as unavailable for this model.
		# @param delta Null treatment-effect value. Default 0.
		# @param unit Deletion unit. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		compute_jackknife_wald_two_sided_pval_private = function(delta = 0, unit = "auto"){
			edi_estimate_type_gate(self, private, "other", "compute_jackknife_wald_two_sided_pval")
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Reports jackknife Wald confidence interval as unavailable for this model.
		# @param alpha Significance level. Default 0.05.
		# @param unit Deletion unit. Default \code{"auto"}.
		# @return Does not return: this class never supports the jackknife (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		compute_jackknife_wald_confidence_interval_private = function(alpha = 0.05, unit = "auto"){
			edi_estimate_type_gate(self, private, "other", "compute_jackknife_wald_confidence_interval")
			edi_stop_unsupported_procedure(self, "jackknife")
		},
		# @description Reports randomization inference as unavailable for this
		#   model; each randomization draw requires a full dependent-censoring
		#   likelihood refit and is not stable enough for the comprehensive suite.
		# @param r Number of randomization vectors. Default 501.
		# @param delta Null treatment-effect value. Default 0.
		# @param transform_responses Type of response transformation. Default \code{"none"}.
		# @param na.rm Unused (randomization inference is unavailable here); accepted for the
		#   shared signature, where it means drop non-finite draws.
		# @param show_progress Whether to show a progress bar.
		# @param permutations Optional pre-computed permutations. Default NULL.
		# @param zero_one_logit_clamp Numerical clamp for logit transforms near 0/1.
		# @param alternative \code{"two.sided"} (default), \code{"greater"} or \code{"less"};
		#   accepted for the shared signature (the result is \code{NA} for every value).
		# @return Does not return: this class never supports randomization inference (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		compute_rand_two_sided_pval_private = function(r = 501, delta = 0, transform_responses = "none", na.rm = TRUE, show_progress = TRUE, permutations = NULL, zero_one_logit_clamp = .Machine$double.eps, alternative = "two.sided"){
			edi_estimate_type_gate(self, private, "other", "compute_rand_two_sided_pval")
			# v1.0.6-TODO-209: accept (and validate) `alternative` like InferenceRand's method.
			alternative = match.arg(alternative, EDI_UNIFIED_VERB_SCHEMA$alternative$values)
			edi_stop_unsupported_procedure(self, "randomization_test")
		},
		# @description Reports randomization confidence interval as unavailable for this model.
		# @param alpha Significance level. Default 0.05.
		# @param r Number of randomization vectors. Default 501.
		# @param pval_epsilon Bisection tolerance for the CI search.
		# @param show_progress Whether to show a progress bar.
		# @param ci_search_control Optional control list for the randomization-CI search.
		# @return Does not return: this class never supports the randomization confidence interval (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		compute_rand_confidence_interval_private = function(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, ci_search_control = NULL){
			edi_estimate_type_gate(self, private, "other", "compute_rand_confidence_interval")
			edi_stop_unsupported_procedure(self, "randomization_ci")
		},
		# @description Bootstrap confidence interval with numerical validation only;
		#   finite bootstrap endpoints are never replaced by a Wald interval.
		# @param alpha Significance level. Default 0.05.
		# @param B Number of bootstrap replicates. Default 501.
		# @param min_number_usable_samples Minimum number of usable bootstrap samples. Default 10.
		# @param show_progress Whether to show a progress bar.
		# @param na.rm Whether to remove non-finite bootstrap replicates.
		# @param type Optional bootstrap CI type. Default NULL.
		# @param reimpute_missing_vals_each_resample Missing covariate values in the resamples: \code{FALSE}
		#   (default) keeps the design's original imputation in every resample, \code{TRUE} re-runs it per
		#   resample. See \code{InferenceNonParamBootstrap$compute_bootstrap_confidence_interval}.
		# @param bootstrap_type Optional resampling scheme (\code{NULL}, \code{"within_blocks"} or
		#   \code{"resample_blocks"}); see \code{approximate_bootstrap_distribution_beta_hat_T()}. Not
		#   available for the nested types (\code{"prepivoted"}, \code{"double-bootstrap"},
		#   \code{"calibrated"}), whose inner bootstrap always uses the design default.
		# @return A numeric vector of length 2, the lower and upper bounds of the \eqn{1 - \alpha}
		#   bootstrap confidence interval; \code{c(NA, NA)} (with a recorded procedure failure) when
		#   the interval is not finite.
		compute_bootstrap_confidence_interval_private = function(alpha = 0.05, B = 501, min_number_usable_samples = 10, show_progress = TRUE, na.rm = TRUE, type = NULL, reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL){
			edi_estimate_type_gate(self, private, "other", "compute_bootstrap_confidence_interval")
			reimpute = edi_bootstrap_reimpute_forward(reimpute_missing_vals_each_resample, missing(reimpute_missing_vals_each_resample))
			# 2026-08-20 (fix_inference_hierarchy.md "Base Deletion" / per-class
			# migration ladders): was `super$compute_bootstrap_confidence_interval_private(...)`,
			# relying on classic R6 inheritance reaching NonparametricBootstrap's
			# real implementation. Composed classes have no `super$` chain, and
			# NonparametricBootstrap's version is a full self-contained
			# implementation (not a thin private-impl wrapper like the asymp/
			# likelihood-test dispatchers elsewhere in this migration effort), so
			# there's no private helper to call directly instead -- pinned the
			# real method body from its source generator into a private helper
			# below (nonparam_boot_compute_bootstrap_confidence_interval), the
			# same "pin a method from its named source generator" pattern already
			# used for compute_rand_two_sided_pval everywhere in this effort,
			# just stored under a private name instead of the colliding public
			# one so this override can call it without recursing into itself.
			ci = private$dep_cens_validate_bootstrap_ci(
				private$nonparam_boot_compute_bootstrap_confidence_interval(
					alpha = alpha, B = B, min_number_usable_samples = min_number_usable_samples,
					show_progress = show_progress, na.rm = na.rm, type = type,
					reimpute_missing_vals_each_resample = reimpute, bootstrap_type = bootstrap_type
				),
				alpha = alpha
			)
			if (!is.null(type) && identical(tolower(type), "basic") &&
				(length(ci) < 2L || !all(is.finite(as.numeric(ci[1:2]))))) {
				ci = private$dep_cens_percentile_bootstrap_ci(
					alpha = alpha, B = B, min_number_usable_samples = min_number_usable_samples,
					show_progress = show_progress, reimpute_missing_vals_each_resample = reimpute,
					bootstrap_type = bootstrap_type
				)
			}
			ci
		},
		# @description Basic bootstrap confidence interval with numerical validation only.
		# @param alpha Significance level. Default 0.05.
		# @param B Number of bootstrap replicates. Default 501.
		# @param min_number_usable_samples Minimum number of usable bootstrap samples. Default 10.
		# @param show_progress Whether to show a progress bar.
		# @param na.rm Whether to remove non-finite bootstrap replicates.
		# @param reimpute_missing_vals_each_resample Missing covariate values in the resamples: \code{FALSE}
		#   (default) keeps the design's original imputation in every resample, \code{TRUE} re-runs it per
		#   resample. See \code{InferenceNonParamBootstrap$compute_bootstrap_confidence_interval}.
		# @return A numeric vector of length 2, the lower and upper bounds of the \eqn{1 - \alpha}
		#   bootstrap confidence interval; \code{c(NA, NA)} (with a recorded procedure failure) when
		#   the interval is not finite.
		compute_bootstrap_confidence_interval_basic_private = function(alpha = 0.05, B = 501, min_number_usable_samples = 10, show_progress = TRUE, na.rm = TRUE, reimpute_missing_vals_each_resample = FALSE){
			# v1.0.7-TODO-242: NULL when the caller left it out, so an enclosing call's setting holds.
			reimpute = edi_bootstrap_reimpute_forward(reimpute_missing_vals_each_resample, missing(reimpute_missing_vals_each_resample))
			# `super$compute_bootstrap_confidence_interval_basic_private()`/`_bca()` were
			# pre-existing, genuinely broken calls: no class anywhere in the
			# package -- classic ladder or composed -- has ever defined those two
			# method names (confirmed: `grep -rn
			# "compute_bootstrap_confidence_interval_(basic|bca) = function"`
			# matches only this file), so both always threw "attempt to apply
			# non-function" and this class's own basic/BCa CI methods have never
			# worked. Fixed to call the real generic `type=`-parameterized method
			# (`NonparametricBootstrap`'s own `compute_bootstrap_confidence_
			# interval()`, which already supports `type = "basic"`/`"bca"`) instead
			# of the never-implemented `_basic`/`_bca` name variants -- restoring
			# the evident intent (validate a real basic/BCa bootstrap CI for this
			# model) rather than perpetuating the crash.
			# An NA basic interval falls back to percentile below, so its
			# v1.0.6-TODO-67 NA warning is noise here.
			ci = private$dep_cens_validate_bootstrap_ci(
				suppressWarnings(private$compute_bootstrap_confidence_interval_private(
					alpha = alpha, B = B, type = "basic", min_number_usable_samples = min_number_usable_samples,
					show_progress = show_progress, na.rm = na.rm, reimpute_missing_vals_each_resample = reimpute
				), classes = "edi_procedure_na_warning"),
				alpha = alpha
			)
			if (length(ci) < 2L || !all(is.finite(as.numeric(ci[1:2])))) {
				ci = private$dep_cens_percentile_bootstrap_ci(
					alpha = alpha, B = B, min_number_usable_samples = min_number_usable_samples,
					show_progress = show_progress, reimpute_missing_vals_each_resample = reimpute
				)
			}
			ci
		},
		# @description BCa bootstrap confidence interval with numerical validation only.
		# @param alpha Significance level. Default 0.05.
		# @param B Number of bootstrap replicates. Default 501.
		# @param min_number_usable_samples Minimum number of usable bootstrap samples. Default 10.
		# @param show_progress Whether to show a progress bar.
		# @param na.rm Whether to remove non-finite bootstrap replicates.
		# @param reimpute_missing_vals_each_resample Missing covariate values in the resamples: \code{FALSE}
		#   (default) keeps the design's original imputation in every resample, \code{TRUE} re-runs it per
		#   resample. See \code{InferenceNonParamBootstrap$compute_bootstrap_confidence_interval}.
		# @return A numeric vector of length 2, the lower and upper bounds of the \eqn{1 - \alpha}
		#   bootstrap confidence interval; \code{c(NA, NA)} (with a recorded procedure failure) when
		#   the interval is not finite.
		compute_bootstrap_confidence_interval_bca_private = function(alpha = 0.05, B = 501, min_number_usable_samples = 10, show_progress = TRUE, na.rm = TRUE, reimpute_missing_vals_each_resample = FALSE){
			# v1.0.7-TODO-242: NULL when the caller left it out, so an enclosing call's setting holds.
			reimpute = edi_bootstrap_reimpute_forward(reimpute_missing_vals_each_resample, missing(reimpute_missing_vals_each_resample))
			private$dep_cens_validate_bootstrap_ci(
				private$compute_bootstrap_confidence_interval_private(
					alpha = alpha, B = B, type = "bca", min_number_usable_samples = min_number_usable_samples,
					show_progress = show_progress, na.rm = na.rm, reimpute_missing_vals_each_resample = reimpute
				),
				alpha = alpha
			)
		},
		# @description Studentized bootstrap interface. The dependent-censoring
		#   fit has no replicate standard-error estimator, so this returns the
		#   numerically validated basic-bootstrap interval.
		# @param alpha Significance level. Default 0.05.
		# @param B Number of bootstrap replicates. Default 501.
		# @param min_number_usable_samples Minimum number of usable bootstrap samples. Default 10.
		# @param show_progress Whether to show a progress bar.
		# @param na.rm Whether to remove non-finite bootstrap replicates.
		# @param reimpute_missing_vals_each_resample Missing covariate values in the resamples: \code{FALSE}
		#   (default) keeps the design's original imputation in every resample, \code{TRUE} re-runs it per
		#   resample. See \code{InferenceNonParamBootstrap$compute_bootstrap_confidence_interval}.
		# @return A numeric vector of length 2, the lower and upper bounds of the \eqn{1 - \alpha}
		#   bootstrap confidence interval; \code{c(NA, NA)} (with a recorded procedure failure) when
		#   the interval is not finite.
		compute_bootstrap_confidence_interval_studentized_private = function(alpha = 0.05, B = 501, min_number_usable_samples = 10, show_progress = TRUE, na.rm = TRUE, reimpute_missing_vals_each_resample = FALSE){
			# v1.0.7-TODO-242: NULL when the caller left it out, so an enclosing call's setting holds.
			reimpute = edi_bootstrap_reimpute_forward(reimpute_missing_vals_each_resample, missing(reimpute_missing_vals_each_resample))
			# The tryCatch below turns errors into NA; a refused TRUE must still reach the caller.
			if (isTRUE(reimpute) && !identical(private$des_obj_priv_int$missingness_method, "error") &&
					edi_bootstrap_covariates_have_missingness(private)) {
				edi_assert_bootstrap_reimpute_supported(private)
			}
			ci = tryCatch(
				private$compute_bootstrap_confidence_interval_basic_private(
					alpha = alpha, B = B, min_number_usable_samples = min_number_usable_samples,
					show_progress = show_progress, na.rm = na.rm, reimpute_missing_vals_each_resample = reimpute
				),
				error = function(e) c(NA_real_, NA_real_)
			)
			ci
		},
		# @description Reports the randomization distribution as unavailable for this model.
		# @param r Number of randomization vectors. Default 501.
		# @param delta Null treatment-effect value. Default 0.
		# @param transform_responses Type of response transformation. Default \code{"none"}.
		# @param show_progress Whether to show a progress bar.
		# @param permutations Optional pre-computed permutations. Default NULL.
		# @param debug If \code{TRUE}, return diagnostics.
		# @param zero_one_logit_clamp Numerical clamp for logit transforms near 0/1.
		# @return Does not return: this class never supports randomization inference (declared in the
		#   inference registry), so calling it raises an error of class \code{edi_unsupported_procedure_error}.
		approximate_randomization_distribution_beta_hat_T_private = function(r = 501, delta = 0, transform_responses = "none", show_progress = TRUE, permutations = NULL, debug = FALSE, zero_one_logit_clamp = .Machine$double.eps){
			edi_estimate_type_gate(self, private, "other", "approximate_randomization_distribution_beta_hat_T")
			edi_stop_unsupported_procedure(self, "randomization_test")
		},
		# @description Wald confidence interval for the event-submodel log-time-ratio
		#   \eqn{\beta_T} using the fitted joint model's standard error; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared Wald
		#   contract. Fits the model first if not already cached.
		# @param alpha Two-sided miscoverage rate; the returned interval targets
		#   \code{1 - alpha} coverage.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Two-sided Wald test of \eqn{H_0: \beta_T = \code{delta}} for
		#   the event-submodel log-time-ratio, using the fitted joint model's
		#   standard error; see \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}
		#   for the shared Wald contract. Fits the model first if not already
		#   cached.
		# @param delta Log-time-ratio value under the null hypothesis.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		},
		# @description Computes a score two-sided p-value. Returns \code{NA} when
		#   the score test fails, or when it is implausibly small next to the Wald
		#   p-value (score below 0.01 while Wald is above 0.05); that case is
		#   recorded as a score procedure failure, and the Wald estimate, standard
		#   error and \code{is_nonestimable()} are kept.
		# @param delta Null treatment-effect value. Default 0.
			# @return A numeric scalar two-sided score-test p-value in \eqn{[0, 1]}, or \code{NA_real_}
			#   when the test cannot be computed or its value is judged numerically unstable.
			compute_score_two_sided_pval_private = function(delta = 0){
				# 2026-08-20 (fix_inference_hierarchy.md "Base Deletion" / per-class
				# migration ladders): was `super$compute_score_two_sided_pval_private(...)`/
				# `super$compute_asymp_two_sided_pval_private(...)`; both are real methods
				# whose public bodies just delegate straight to a private impl
				# (see inference_all_abstract_asymp_lik.R/inference_all_abstract_
				# asymp_lik_std_mod_cache.R) -- calling those private impls
				# directly is the exact fix already used throughout this effort.
				p = tryCatch(private$compute_score_two_sided_pval_impl(delta), error = function(e) NA_real_)
				if (!is.finite(p)) return(p)
				# private$compute_asymp_two_sided_pval_private() (not a private impl) since
				# this class doesn't itself override that public method -- it's
				# still the real StandardModelCache-provided testing_type-aware
				# dispatcher, correct regardless of the configured testing_type.
				asymp = tryCatch(private$compute_asymp_two_sided_pval_private(delta), error = function(e) NA_real_)
				if (is.finite(asymp) && asymp > 0.05 && p < 0.01) {
					edi_record_procedure_failure(self, private, "dep_cens_transform_score_pvalue_unstable", stage = "se") # TODO-116 (2026-10-22)
					return(NA_real_)
				}
				p
			},
			# @description Computes a likelihood-ratio confidence interval. If the
			#   inversion fails or is unstable, returns \code{NA} bounds and records a
			#   likelihood-ratio procedure failure; the Wald estimate, standard error
			#   and \code{is_nonestimable()} are kept (unless the Wald fit itself is
			#   unusable).
			# @param alpha Significance level. Default 0.05.
			# @return A named numeric vector of length 2, the lower and upper bounds of the \eqn{1 -
			#   \alpha} likelihood-ratio confidence interval (names are the percentiles, e.g.
			#   \code{"2.5\%"} and \code{"97.5\%"}); \code{c(NA, NA)} when the interval cannot be
			#   computed.
			compute_lik_ratio_confidence_interval_private = function(alpha = 0.05){
				# Same super$-through-a-composed-class fix as elsewhere in this
				# migration effort.
				ci = tryCatch(
					private$compute_lik_ratio_confidence_interval_impl(alpha),
					error = function(e){
						msg = if (length(e$message) == 0L) "" else e$message
						if (!grepl("'names' attribute", msg, fixed = TRUE)) stop(e)
						edi_record_procedure_failure(self, private, "dep_cens_transform_lik_ratio_ci_unavailable", stage = "se") # TODO-116 (2026-10-22)
						c(NA_real_, NA_real_)
					}
				)
				if (length(ci) != 2L || !all(is.finite(as.numeric(ci[1:2])))) {
					edi_record_procedure_failure(self, private, "dep_cens_transform_lik_ratio_ci_unavailable", stage = "se") # TODO-116 (2026-10-22)
					ci = edi_na_ci(alpha)
				}
				names(ci) = edi_ci_names(alpha)
				ci
			}
	)
)

#' Dependent-Censoring Transformation Inference for Survival Responses
#'
#' Fits a joint bivariate log-normal transformation model for a latent event
#' time \eqn{T^E_i} and a latent censoring time \eqn{T^C_i} that are allowed
#' to be \strong{dependent} (a violation of the usual independent-censoring
#' assumption): \eqn{\log T^E_i = X_i^\top \beta_{\mathrm{event}} +
#' \sigma_{\mathrm{event}} \epsilon^E_i}, \eqn{\log T^C_i = X_i^\top
#' \beta_{\mathrm{cens}} + \sigma_{\mathrm{cens}} \epsilon^C_i}, with
#' \eqn{(\epsilon^E_i, \epsilon^C_i)} jointly standard bivariate normal with
#' correlation \eqn{\rho} (estimated via an \code{atanh}-reparameterized,
#' clamped nuisance parameter). \eqn{X_i} includes the treatment indicator
#' \eqn{W_i} as its second column (after an intercept), so \eqn{\hat\beta_T} (the second entry of
#' \eqn{\hat\beta_{\mathrm{event}}}) is a log-time-ratio for the
#' \strong{event} submodel, on the same AFT interpretation scale as
#' \code{\link[EDI:InferenceSurvivalWeibullRegr]{InferenceSurvivalWeibullRegr}}
#' but log-normal rather than Weibull, and jointly modeling the censoring
#' mechanism rather than assuming it independent. This is the correct tool
#' when censoring is suspected to depend on the same latent factors driving
#' the event time (e.g. sicker patients are both more likely to be censored
#' — dropout — and more likely to fail early), a scenario under which
#' ordinary Kaplan-Meier/Cox/AFT methods (which assume independent
#' censoring) are biased. \code{likelihood_tier = "full"}: likelihood-ratio,
#' score, gradient, and Wald tests are available when the model converges,
#' plus parametric-likelihood-bootstrap calibration of the likelihood-ratio
#' test. \strong{Substantial method-support limitations, all deliberate}:
#' randomization inference, the Bayesian bootstrap and jackknife bias
#' correction/standard errors are hard-unsupported (each randomization draw would
#' require a full dependent-censoring likelihood refit, too unstable/slow for the
#' comprehensive test suite; the joint likelihood takes no observation weights,
#' and a weighted Cox fit would estimate a log hazard ratio, not this class's log
#' time ratio; jackknife bias correction is unstable for this likelihood on small
#' censored samples) — every jackknife/randomization/Bayesian-bootstrap
#' method raises an error of class \code{edi_unsupported_procedure_error} (the
#' inference registry declares them unsupported, so the class does not advertise
#' these capabilities). Nonparametric-bootstrap confidence intervals are
#' computed and returned whenever both endpoints are finite; they are never
#' replaced based on width, sign, or agreement with a Wald interval. Numerical
#' failures return \code{NA}.
#'
#' \strong{Fits on a boundary.} When every censored subject is in one arm, the
#' other arm's censoring mean has no finite estimate, and in small samples
#' \eqn{\hat\rho} is often at its limit of \eqn{\pm 0.995}. The treatment estimate
#' is still reported when the rest of the fit has converged. Its model-based
#' standard error then holds those parameters at their limits, so it does not
#' include their uncertainty and can be too small. When \eqn{\hat\rho} is at its
#' limit, a warning of class \code{edi_dep_cens_rho_boundary_warning} says so, once
#' per object.
#'
#' \strong{Small samples.} With covariate adjustment at n = 50, the score test
#' rejected a true null up to 11\% of the time at a nominal 5\% level (intervals
#' covered as little as 88.8\%), the Wald test up to 10\% and the
#' likelihood-ratio test up to 9\%; treatment-only, the score test rejected up
#' to 8\%. The excess is expected to shrink as n grows. With samples this small,
#' use a larger sample or a bootstrap test. Source: the first calibration
#' campaign (2026-11-09-8c32d060; provisional, 1000 screening replicates per
#' cell, Monte Carlo standard error about 0.007; measured at n = 50 only),
#' \url{https://github.com/kapelner/EDI/tree/calibration-results}.
#'
#' @seealso \code{\link[EDI:InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik]{InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik}}
#'   for a different (Clayton-copula, KK-design) approach to dependence
#'   between two survival-type quantities.
#'   \href{https://en.wikipedia.org/wiki/Survival_analysis}{Survival
#'   analysis} (Wikipedia, general orientation; no direct Wikipedia page for
#'   dependent-censoring copula/transformation models specifically).
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'survival')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(runif(10))
#' inf = InferenceSurvivalDepCensTransformRegr$new(seq_des)
#' inf$compute_estimate()
#' }
#' @inheritSection InferenceContinOLS Blocking designs
#' @eval rd_small_sample_section("InferenceSurvivalDepCensTransformRegr")
#' @export
InferenceSurvivalDepCensTransformRegr = define_inference_class(
	classname = "InferenceSurvivalDepCensTransformRegr",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"SurvivalDepCensTransform"
	),
	metadata = list(likelihood_tier = "full", response_types = "survival"),
	overrides = list(
		public = c(
			"compute_estimate", "compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_bayesian_bootstrap_confidence_interval_private",
			"compute_rand_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
			"check_testing_type_private",
			"estimate_type_jackknife_bias",
			"compute_jackknife_wald_two_sided_pval_private",
			"compute_bootstrap_confidence_interval_bca_private",
			"compute_bayesian_bootstrap_two_sided_pval_private",
			"compute_rand_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"get_supported_testing_types_private",
			"estimate_type_jackknife_bc",
			"compute_jackknife_std_error_private",
			"compute_jackknife_wald_confidence_interval_private",
			"compute_bootstrap_confidence_interval_private",
			"compute_bootstrap_confidence_interval_basic_private",
			"compute_bootstrap_confidence_interval_studentized_private",
			"approximate_randomization_distribution_beta_hat_T_private",
			"compute_score_two_sided_pval_private",
			"compute_lik_ratio_confidence_interval_private",
			"compute_treatment_estimate_during_randomization_inference",
			"supports_likelihood_tests", "supports_reusable_bootstrap_worker",
			"generate_mod", "get_likelihood_test_spec",
			"supports_lik_ratio_param_bootstrap", "simulate_under_lik_null",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"jackknife_always_nonestimable",
			"create_bootstrap_worker_state", "load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate", "get_supported_testing_types_impl",
			"get_standard_error", "get_degrees_of_freedom", "make_warm_fit_null_wrapper",
			"compute_likelihood_test_two_sided_pval", "compute_score_two_sided_pval_impl",
			"compute_gradient_two_sided_pval_impl", "compute_lik_ratio_two_sided_pval_impl",
			"supports_bartlett_likelihood_ratio_approx", "get_bartlett_factor_approx",
			"get_complexity_tier"
		)
	),
	private = list(
		# v1.1.0-TODO-294 plan TODO-5: edi_wald(se = "HC0" / "HC1" / CR0a / CR0b / CR1): per-unit scores of the joint
		# bivariate-normal likelihood over every parameter [beta_event, beta_cens, log sigma_event, log sigma_cens,
		# atanh rho] and the fit's inverse observed information. The likelihood is a sum of independent per-subject terms,
		# so unit i's score is the C++ total score get_dep_cens_transform_score_cpp() on that subject's row alone. With
		# atanh rho at its +/-3 clamp the information can be singular and the clamp's coordinate is not a score root:
		# NA with the reason (plan TODO-1).
		wald_likelihood_parts = function(){
			private$shared(estimate_only = FALSE)
			mod = private$cached_mod
			ctx = private$cached_values$likelihood_test_context
			if (!is.list(mod) || is.null(ctx) || is.null(mod$sandwich_vcov)) return(edi_wald_likelihood_parts(private, NULL))
			params = as.numeric(mod$b)
			if (!all(is.finite(params))) return(edi_wald_likelihood_parts(private, NULL))
			if (abs(params[length(params)]) >= 3 - 1e-6) return(list(na_reason = "dep_cens_rho_at_clamp"))
			X = as.matrix(ctx$X); storage.mode(X) = "double"
			y = as.numeric(private$y); dead = as.numeric(private$dead)
			U = tryCatch(t(vapply(seq_len(nrow(X)), function(i) as.numeric(get_dep_cens_transform_score_cpp(X[i, , drop = FALSE], y[i], dead[i], params)),
				numeric(length(params)))), error = function(e) NULL)
			if (is.null(U)) return(edi_wald_likelihood_parts(private, NULL))
			edi_wald_likelihood_parts(private, list(scores = U, bread = as.matrix(mod$sandwich_vcov)), j = 2L)
		},
		# Jackknife is not supported for this model, so every jackknife method
		# of SurvivalDepCensTransform reports unsupported for every dataset: a per-class constant (see
		# InferenceJackknife). Read by run_all_inference() (no doomed "jackknife"
		# task) and by get_supported_estimate_types() (no "jackknife_bc").
		# v1.1.0-TODO-5, 2026-12-02.
		jackknife_always_nonestimable = function() TRUE
	)
)

#' @R6method InferenceSurvivalDepCensTransformRegr$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL
