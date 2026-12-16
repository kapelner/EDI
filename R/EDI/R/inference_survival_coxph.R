# Native (C++) Cox fitting helpers used by the Cox inference classes. v1.1.0-TODO-321: the survival::coxph.fit()
# adapters (.edi_coxph_fit_with_convergence(), .fit_survival_coxph_kernel()) were deleted with the fallbacks
# and null refits that used them.

# Cox partial-likelihood fit with one coefficient held at fixed_value: the null refit of the score,
# likelihood-ratio and gradient tests. v1.1.0-TODO-321: on the C++ kernels (fixed_idx / fixed_values),
# no longer survival::coxph.fit() with an offset. With a single column there is no free coefficient,
# and the kernel needs one, so a constant column is appended: it cancels from every risk-set ratio, so
# the partial likelihood (and the information of the real column) is unchanged and the kernel returns
# the partial log-likelihood at fixed_value. The returned information is the full p x p matrix at the
# null fit, the fixed coefficient's row and column included.
.fit_survival_coxph_fixed_kernel = function(X, y, dead, strata = NULL, fixed_idx = 1L, fixed_value = 0, optimization_alg = "newton_raphson"){
	X = as.matrix(X)
	p = ncol(X)
	optimization_alg = optimization_alg %||% "newton_raphson"
	if (p < 1L || fixed_idx < 1L || fixed_idx > p) return(NULL)
	if (is.null(colnames(X))) colnames(X) = paste0("x", seq_len(p))
	y = as.numeric(y)
	dead = as.numeric(dead)
	if (length(y) != nrow(X) || length(dead) != nrow(X)) return(NULL)
	fixed_idx = as.integer(fixed_idx)
	fixed_value = as.numeric(fixed_value)[1L]
	if (!is.finite(fixed_value)) return(NULL)
	X_fit = if (p == 1L) cbind(X, .edi_cox_constant = 1) else X
	fit = tryCatch(
		if (is.null(strata)) {
			fast_coxph_regression_cpp(X_fit, y, dead, smart_cold_start = FALSE, estimate_only = FALSE,
				fixed_idx = fixed_idx, fixed_values = fixed_value, optimization_alg = optimization_alg)
		} else {
			fast_stratified_coxph_regression_cpp(X_fit, y, dead, strata = as.integer(strata), smart_cold_start = FALSE,
				estimate_only = FALSE, fixed_idx = fixed_idx, fixed_values = fixed_value, optimization_alg = optimization_alg)
		},
		error = function(e) NULL
	)
	if (is.null(fit)) return(NULL)
	b = as.numeric(fit$coefficients)[seq_len(p)]
	if (length(b) != p || !all(is.finite(b))) return(NULL)
	b[fixed_idx] = fixed_value
	names(b) = colnames(X)
	neg_ll = as.numeric(fit$neg_ll)
	if (!is.finite(neg_ll)) return(NULL)
	fisher = fit$fisher_information
	fisher = if (!is.null(fisher) && all(dim(as.matrix(fisher)) >= p)) {
		f = as.matrix(fisher)[seq_len(p), seq_len(p), drop = FALSE]
		dimnames(f) = list(colnames(X), colnames(X))
		f
	} else {
		NULL
	}
	list(
		b = b,
		coefficients = b,
		vcov = NULL,
		var = NULL,
		neg_ll = neg_ll,
		neg_loglik = neg_ll,
		neg_log_lik = neg_ll,
		fisher_information = fisher,
		converged = isTRUE(fit$converged)
	)
}

.cox_neg_loglik_breslow_r = function(X, y, dead, beta, strata = NULL){
	X = as.matrix(X)
	y = as.numeric(y)
	dead = as.numeric(dead)
	beta = as.numeric(beta)
	if (length(beta) != ncol(X)) return(NA_real_)
	strata_id = if (is.null(strata)) rep.int(1L, length(y)) else as.integer(strata)
	eta = as.numeric(X %*% beta)
	if (!all(is.finite(eta))) return(NA_real_)
	ll = 0
	for (s in unique(strata_id)) {
		idx = which(strata_id == s)
		if (length(idx) == 0L) next
		event_times = sort(unique(y[idx][dead[idx] == 1L]))
		for (tt in event_times) {
			event_idx = idx[dead[idx] == 1L & y[idx] == tt]
			risk_idx = idx[y[idx] >= tt]
			d = length(event_idx)
			if (d == 0L || length(risk_idx) == 0L) next
			den = sum(exp(eta[risk_idx]))
			if (!is.finite(den) || den <= 0) return(NA_real_)
			ll = ll + sum(eta[event_idx]) - d * log(den)
		}
	}
	-as.numeric(ll)
}

.cox_score_breslow_fd_r = function(X, y, dead, beta, strata = NULL){
	beta = as.numeric(beta)
	p = length(beta)
	score = numeric(p)
	for (j in seq_len(p)) {
		h = 1e-5 * max(1, abs(beta[j]))
		b_hi = beta; b_lo = beta
		b_hi[j] = b_hi[j] + h
		b_lo[j] = b_lo[j] - h
		nll_hi = .cox_neg_loglik_breslow_r(X, y, dead, b_hi, strata = strata)
		nll_lo = .cox_neg_loglik_breslow_r(X, y, dead, b_lo, strata = strata)
		if (!is.finite(nll_hi) || !is.finite(nll_lo)) return(rep(NA_real_, p))
		score[j] = -(nll_hi - nll_lo) / (2 * h)
	}
	score
}

.cox_information_breslow_fd_r = function(X, y, dead, beta, strata = NULL){
	beta = as.numeric(beta)
	p = length(beta)
	info = matrix(NA_real_, p, p)
	nll0 = .cox_neg_loglik_breslow_r(X, y, dead, beta, strata = strata)
	if (!is.finite(nll0)) return(info)
	h = 1e-4 * pmax(1, abs(beta))
	for (i in seq_len(p)) {
		for (j in i:p) {
			if (i == j) {
				b_hi = beta; b_lo = beta
				b_hi[i] = b_hi[i] + h[i]
				b_lo[i] = b_lo[i] - h[i]
				f_hi = .cox_neg_loglik_breslow_r(X, y, dead, b_hi, strata = strata)
				f_lo = .cox_neg_loglik_breslow_r(X, y, dead, b_lo, strata = strata)
				val = (f_hi - 2 * nll0 + f_lo) / (h[i]^2)
			} else {
				b_pp = beta; b_pm = beta; b_mp = beta; b_mm = beta
				b_pp[i] = b_pp[i] + h[i]; b_pp[j] = b_pp[j] + h[j]
				b_pm[i] = b_pm[i] + h[i]; b_pm[j] = b_pm[j] - h[j]
				b_mp[i] = b_mp[i] - h[i]; b_mp[j] = b_mp[j] + h[j]
				b_mm[i] = b_mm[i] - h[i]; b_mm[j] = b_mm[j] - h[j]
				f_pp = .cox_neg_loglik_breslow_r(X, y, dead, b_pp, strata = strata)
				f_pm = .cox_neg_loglik_breslow_r(X, y, dead, b_pm, strata = strata)
				f_mp = .cox_neg_loglik_breslow_r(X, y, dead, b_mp, strata = strata)
				f_mm = .cox_neg_loglik_breslow_r(X, y, dead, b_mm, strata = strata)
				val = (f_pp - f_pm - f_mp + f_mm) / (4 * h[i] * h[j])
			}
			info[i, j] = val
			info[j, i] = val
		}
	}
	info
}

# Indices of the partial-likelihood coefficients that diverged: non-finite or beyond the threshold.
cox_partial_likelihood_diverged_coefficients = function(coefs, threshold = 20) {
	coefs = as.numeric(coefs)
	which(!is.finite(coefs) | abs(coefs) > threshold)
}

# DECISION-v1.0.7-TODO-240 (owner ruling 2026-11-29, option (b)): only the treatment coefficient
# (index treatment_idx, the first column of every Cox fit matrix here) decides estimability. A
# nuisance coefficient that diverges (a factor level or missingness indicator with no events, whose
# partial likelihood is monotone in it) leaves the treatment coefficient well defined, as in
# survival::coxph(); the fit reports it and warns (see warn_coxph_nuisance_diverged()).
cox_partial_likelihood_coefficients_extreme = function(coefs, threshold = 20, treatment_idx = 1L) {
	coefs = as.numeric(coefs)
	if (length(coefs) < treatment_idx) return(FALSE) # no treatment coefficient to judge
	b_T = coefs[treatment_idx]
	!is.finite(b_T) || abs(b_T) > threshold
}

# Wald variance of the treatment coefficient when a nuisance coefficient diverged
# (DECISION-v1.0.7-TODO-240). The information matrix is then nearly singular in the diverged
# direction, so the plain inverse is NaN or noise. This uses the Moore-Penrose generalized
# inverse of the symmetrized information: eigen-directions with eigenvalue below
# tol * (largest eigenvalue) are dropped. The diverged direction need not be a coordinate axis
# (on cgd it is a combination of center and hos.cat levels), which is why the generalized
# inverse is taken on the whole matrix rather than on the block of non-diverged columns. The
# treatment variance is returned only when it is stable:
#   - the treatment coefficient has (numerically) no loading on the dropped directions, so the
#     flat directions are nuisance-only and the treatment block is identified; and
#   - the variance does not move when the tolerance is tightened 100-fold.
# Otherwise list(var = NA, reason = ...). On the four real-data corpus cases (cgd, supraclavicular,
# frailtypack::reduce, udca varices.dt) this equals survival::coxph()'s SE to 6 digits.
cox_partial_likelihood_treatment_variance_generalized = function(information, treatment_idx = 1L,
		tol = 1e-9, max_treatment_loading = 1e-6, max_rel_change = 1e-4) {
	unstable = function(reason) list(var = NA_real_, reason = reason)
	information = tryCatch(as.matrix(information), error = function(e) NULL)
	if (is.null(information) || nrow(information) != ncol(information) || nrow(information) < treatment_idx ||
		!all(is.finite(information))) {
		return(unstable("coxph_treatment_variance_information_unavailable"))
	}
	information = (information + t(information)) / 2
	e = tryCatch(eigen(information, symmetric = TRUE), error = function(err) NULL)
	if (is.null(e) || !all(is.finite(e$values)) || !(max(e$values) > 0)) {
		return(unstable("coxph_treatment_variance_information_unavailable"))
	}
	pinv_var = function(rel_tol) {
		keep = e$values > rel_tol * max(e$values)
		list(var = sum(e$vectors[treatment_idx, keep]^2 / e$values[keep]),
			loading = sqrt(sum(e$vectors[treatment_idx, !keep]^2)))
	}
	main = pinv_var(tol)
	tight = pinv_var(tol / 100)
	if (!is.finite(main$var) || main$var <= 0) return(unstable("coxph_treatment_variance_not_positive"))
	if (main$loading > max_treatment_loading) return(unstable("coxph_treatment_variance_not_identified"))
	if (!is.finite(tight$var) || abs(tight$var - main$var) > max_rel_change * main$var) {
		return(unstable("coxph_treatment_variance_unstable"))
	}
	list(var = main$var, reason = NULL)
}

CoxPartialLikelihoodSource = list(
	public = list(),
	private = list(
		fit_survival_coxph_fixed_kernel = function(X, y, dead, strata = NULL, fixed_idx = 1L, fixed_value = 0) {
			.fit_survival_coxph_fixed_kernel(X, y, dead, strata = strata, fixed_idx = fixed_idx, fixed_value = fixed_value,
				optimization_alg = private$optimization_alg)
		},
		cox_neg_loglik_breslow_r = function(X, y, dead, beta, strata = NULL) {
			.cox_neg_loglik_breslow_r(X, y, dead, beta, strata = strata)
		},
		cox_score_breslow_fd_r = function(X, y, dead, beta, strata = NULL) {
			.cox_score_breslow_fd_r(X, y, dead, beta, strata = strata)
		},
		cox_information_breslow_fd_r = function(X, y, dead, beta, strata = NULL) {
			.cox_information_breslow_fd_r(X, y, dead, beta, strata = strata)
		},
		cox_partial_likelihood_coefficients_extreme = function(coefs, threshold = 20, treatment_idx = 1L) {
			cox_partial_likelihood_coefficients_extreme(coefs, threshold = threshold, treatment_idx = treatment_idx)
		}
	)
)

#' Cox Proportional Hazards Regression Inference for Survival Responses
#'
#' Fits a Cox proportional hazards model, \eqn{\lambda(t \mid x_i) = \lambda_0(t)
#' \exp(x_i^\top\beta)}, for survival responses using the treatment indicator
#' and, optionally, all recorded covariates as predictors, by maximizing the
#' \strong{Breslow-tie-corrected partial likelihood}. For exact/right-censored
#' data, fitting uses this package's internal Newton-Raphson C++ solver
#' (\code{fast_coxph_regression_prebuilt_cpp}). There is no
#' fallback to another fitter: if the native fit does not converge (also after a
#' restart from zero), the estimate is reported as not estimable (\code{NA},
#' reason \code{coxph_fit_failed}) with a warning. For \strong{left- or
#' interval-censored} data (a genuinely different likelihood, with no
#' closed-form partial-likelihood score/information), fitting instead dispatches
#' to \code{icenReg::ic_sp(model = "ph")}, a semiparametric NPMLE Cox fit whose
#' standard errors come from \pkg{icenReg}'s own internal bootstrap (not a
#' closed-form covariance). On that path \code{get_supported_values("asymp", "test")}
#' returns only \code{"wald"}. Use \code{procedure = edi_wald()} with the
#' asymptotic methods. Direct score, gradient, likelihood-ratio, and Bartlett
#' tests and intervals raise an error for such data. This is a partial-likelihood
#' class (\code{likelihood_tier = "partial"}) supporting score, gradient, and
#' likelihood-ratio tests, plus parametric likelihood-ratio bootstrap
#' calibration (both only for the exact/right-censored path), in addition to
#' Wald and resampling-based inference. A treatment coefficient exceeding a
#' fixed magnitude threshold (20, on the log-hazard-ratio scale) is treated as
#' non-estimable (a numerical-divergence guard) rather than returned. A
#' diverged nuisance coefficient (typically a covariate level with no events)
#' leaves the treatment estimate well defined: it is reported, as
#' \code{survival::coxph()} does, with a warning of class
#' \code{edi_coxph_nuisance_diverged_warning} naming the column(s). Its Wald
#' standard error then comes from the generalized inverse of the information
#' matrix, and is \code{NA} when the treatment variance is not stable there.
#' On the \pkg{icenReg} path (left-/interval-censored data) the treatment
#' estimate is likewise kept, but its standard error is \code{NA} (reason
#' \code{coxph_icenreg_nuisance_diverged}), since the internal bootstrap
#' standard error has no such stability check.
#'
#' @references Cox, D. R. (1972). "Regression Models and Life-Tables."
#'   \emph{Journal of the Royal Statistical Society, Series B}, 34(2), 187-220,
#'   for the proportional hazards model and partial likelihood; Breslow, N. E.
#'   (1974). "Covariance Analysis of Censored Survival Data." \emph{Biometrics},
#'   30(1), 89-99, \doi{10.2307/2529620}, for the tied-event partial-likelihood
#'   approximation used for exact/right-censored data.
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'survival')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(runif(10))
#' inf = InferenceSurvivalCoxPHRegr$new(seq_des)
#' inf$compute_estimate()
#' }
#' @concept Cox regression
#' @concept Cox proportional hazards
#' @concept proportional hazards regression
#' @inheritSection InferenceContinOLS Blocking designs
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' the treatment term removed, every unit, censoring indicators as data). The
#' null fit does not depend on the assignment, so it serves every redraw and
#' each redraw is a dot product; the test is exact under the sharp null of no
#' effect. Opt-in (the default statistic is unchanged); p-values at
#' \code{delta = 0} only, so \code{delta != 0} and transformed responses are
#' refused.
#' Here the null fit is the Breslow partial likelihood on the covariates and
#' \eqn{r_i} is its martingale residual \eqn{\delta_i - e^{x_i^\top\hat\gamma}
#' \hat\Lambda_0(y_i)} (Breslow ties, as the class's own fit), so with no
#' covariates \eqn{T} is the log-rank statistic. Refused (reason
#' \code{rand_score_cox_requires_right_censoring}) for left- or
#' interval-censored data, which this class fits with \pkg{icenReg}.
#' @eval rd_small_sample_section("InferenceSurvivalCoxPHRegr")
#' @export
InferenceSurvivalCoxPHRegr = define_inference_class(
	classname = "InferenceSurvivalCoxPHRegr",
	inherit = Inference,
	# BayesianBootstrap listed BEFORE CoxPartialLikelihood so CoxPartialLikelihood's
	# dependency subtree (-> StandardModelCache -> LikelihoodTests -> Wald ->
	# Jackknife) resolves and merges LAST (see resolve_component_dependencies()'s
	# post-order DFS in contracts_mixins.R): combine_component_slot() merges
	# resolved components in order via utils::modifyList(), so a later-resolved
	# component's method body wins any name collision. This ordering is load-
	# bearing, not cosmetic -- getting it backwards (as an earlier attempt at
	# this did, see TODO-13 in interval_censored_survival_response.md) silently
	# lets InferenceRand's generic compute_treatment_estimate_during_randomization_inference()
	# win over StandardModelCache's Cox-aware version (which correctly threads
	# through private$shared()/generate_mod()), breaking every resampling-based
	# method without erroring anywhere.
	# ParametricLikelihoodBootstrap added 2026-09-19 (found via a comprehensive_tests
	# results audit): this class's own private overrides below
	# (supports_lik_ratio_param_bootstrap/simulate_under_lik_null/
	# get_likelihood_test_spec) are written specifically to plug into that
	# component's compute_lik_ratio_bootstrap_two_sided_pval()/
	# compute_lik_ratio_bootstrap_confidence_interval() and their private
	# machinery (use_deterministic_param_bootstrap, compute_param_bootstrap_lr_impl,
	# create_param_bootstrap_worker_state, etc.) -- but the component itself was
	# never listed here, so none of that public+private surface existed on this
	# class at all (supports_lik_ratio_param_bootstrap() unconditionally
	# claimed support anyway, so every call errored with "attempt
	# to apply non-function" instead of the intended "does not support" message).
	# Listed before CoxPartialLikelihood, same relative position as the working
	# InferenceSurvivalWeibullRegr template (inference_survival_weibull.R), so
	# CoxPartialLikelihood's own dependency subtree still resolves/merges last
	# per this class's pre-existing ordering comment below.
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"CoxPartialLikelihood"
	),
	public = list(

		#' @description Initialize a Cox PH inference object for a completed design
		#'   with a survival response. Unlike most survival inference classes in
		#'   this package, this one accepts left- and interval-censored data (via
		#'   an \pkg{icenReg}-backed fallback fit; see class documentation), not
		#'   only exact/right-censored.
		#' @param des_obj A completed \code{Design} object with a survival response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose Whether to print progress messages.
		#' @param smart_cold_start_default Whether to use smart cold start values by default.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			if (should_run_asserts()) {
				assertFormula(model_formula, null.ok = TRUE)
			}
			super$initialize(des_obj, model_formula = model_formula, verbose = verbose, smart_cold_start_default = smart_cold_start_default)
			# DECISION-v1.2.0-TODO-282b: an unseeded object (no inference seed, no design seed) on
			# left-/interval-censored data takes ONE draw from the session RNG here, at construction,
			# as the base seed of every later interval-censored Cox bootstrap on this object. So
			# set.seed() before construction makes its Wald SE reproducible, while the bootstraps
			# themselves never read the session RNG. Seeded designs and right-censored data draw nothing.
			if (is.null(private$effective_draw_seed()) && isTRUE(private$des_obj$has_general_censoring())) {
				private$icen_unseeded_base_seed = sample.int(.Machine$integer.max, 1L)
			}
		},
		#' @description Computes the Cox PH treatment coefficient \eqn{\hat\beta_T}
		#'   (log hazard ratio) — see class documentation for the fitting backend
		#'   used (partial-likelihood C++/\code{survival} solver for exact/
		#'   right-censored data; \pkg{icenReg} NPMLE for left-/interval-censored
		#'   data). \code{NA} if the fit fails or the fitted treatment coefficient
		#'   is numerically extreme.
		#' @param estimate_only If TRUE, skip variance component calculations.
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$warn_coxph_nuisance_diverged() # DECISION-v1.0.7-TODO-240
			private$cached_values$beta_hat_T
		},
		#' @description Recomputes the Cox PH treatment estimate under subject/block
		#'   bootstrap weights (via \code{weighted_cox_bootstrap_surrogate_fit()},
		#'   which assumes ordinary right-censoring semantics), used by the
		#'   Bayesian bootstrap and related weighted-resampling machinery. If the
		#'   weights are effectively constant, short-circuits to the unweighted
		#'   \code{$compute_estimate(estimate_only = TRUE)}. \strong{Not supported}
		#'   for left- or interval-censored data — raises an error immediately,
		#'   since the surrogate weighted fit has no extension for that likelihood.
		#'   Always leaves the standard error unavailable (\code{NA}) regardless of
		#'   \code{estimate_only} — this weighted path never computes a variance.
		#' @param subject_or_block_weights Subject-, block-, cluster-, or matched-set
		#'   bootstrap weights.
		#' @param estimate_only Present for interface parity; this method never
		#'   computes variance components regardless of its value.
		#' @return The reweighted Cox log-hazard-ratio estimate, a numeric scalar, or \code{NA_real_} when the
		#'   weighted fit fails or its treatment coefficient is non-finite or numerically extreme (cached as
		#'   nonestimable). With effectively constant weights it returns the unweighted estimate. Does not return
		#'   for left- or interval-censored data: it raises an error. No standard error is computed.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			if (isTRUE(private$has_general_censoring)) {
				stop(
					"Bayesian-bootstrap weighted re-estimation is not yet supported for left-/",
					"interval-censored survival data (weighted_cox_bootstrap_surrogate_fit() assumes ",
					"ordinary right-censoring semantics, which does not apply here)."
				)
			}
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			if (weights_are_effectively_constant(row_weights)) {
				beta_hat_T = as.numeric(self$compute_estimate(estimate_only = TRUE))[1L]
				if (is.finite(beta_hat_T)) return(beta_hat_T)
			}
			X_cov = private$get_X()
			X_fit = if (!is.null(X_cov) && ncol(X_cov) > 0) cbind(treatment = private$w, X_cov) else matrix(private$w, ncol = 1, dimnames = list(NULL, "treatment"))
			fit = weighted_cox_bootstrap_surrogate_fit(
				private$y, private$dead, X_fit, row_weights,
				warm_start_beta = private$get_fit_warm_start_for_length("params", ncol(X_fit)) %||% private$get_fit_warm_start_for_length("beta", ncol(X_fit))
			)
			beta_hat_T = if (is.null(fit)) NA_real_ else as.numeric(fit$beta_hat)
			if (!is.finite(beta_hat_T) || private$cox_coefficients_extreme(beta_hat_T)) {
				private$cache_nonestimable_estimate("coxph_weighted_extreme_coefficients")
				beta_hat_T = NA_real_
			}
			private$cached_values$beta_hat_T = beta_hat_T
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# v1.1.0-TODO-294 plan TODO-5: edi_wald(se = "HC0" / "HC1" / CR0a / CR0b / CR1): the Breslow score residuals
		# (Lin and Wei 1989; C++ get_coxph_score_residuals_cpp(), plan TODO-20) at the fit and its inverse information, so
		# HC0 = survival::coxph(robust = TRUE) and CR0a = coxph(cluster = ). The interval-censored (icenReg-type) fit has
		# no partial-likelihood score: NA there, and edi_wald()'s "auto" keeps its own SE; a diverged nuisance coefficient
		# (DECISION-v1.0.7-TODO-240, generalized-inverse variance) is NA with that reason.
		wald_likelihood_parts = function(){
			if (isTRUE(private$has_general_censoring)) return(list(na_reason = "sandwich_not_available_for_interval_censored_cox"))
			private$shared(estimate_only = FALSE)
			if (length(private$cached_values$coxph_diverged_nuisance)) return(list(na_reason = "coxph_diverged_nuisance_coefficient"))
			mod = private$cached_mod
			ctx = private$cached_values$likelihood_test_context
			if (!is.list(mod) || is.null(ctx) || is.null(mod$vcov)) return(edi_wald_likelihood_parts(private, NULL))
			X = as.matrix(ctx$X); storage.mode(X) = "double"
			p = ncol(X)
			# the model cache keeps generate_mod()'s output: params = the coefficients, vcov padded with a leading
			# zero row / column for the (absent) intercept; or the raw C++ fit (coefficients, vcov p x p)
			beta = as.numeric(mod$params %||% mod$coefficients)
			V = as.matrix(mod$vcov)
			if (nrow(V) == p + 1L) V = V[-1L, -1L, drop = FALSE]
			if (length(beta) != p || nrow(V) != p) return(edi_wald_likelihood_parts(private, NULL))
			U = tryCatch(get_coxph_score_residuals_cpp(X, as.numeric(private$y), as.numeric(private$dead), beta), error = function(e) NULL)
			if (is.null(U)) return(edi_wald_likelihood_parts(private, NULL))
			edi_wald_likelihood_parts(private, list(scores = as.matrix(U), bread = V), j = 1L, estimate = beta[1L], coef_names = colnames(X))
		},
		# "auto" keeps the class's own Wald where there is no Lin-Wei sandwich (interval-censored fit, a diverged nuisance
		# coefficient with its generalized-inverse variance and warning) or where the class's own SE is not estimable
		# (its own reason, e.g. coxph_treatment_variance_unstable, then reaches the user)
		wald_sandwich_default_unavailable = function(){
			if (isTRUE(private$has_general_censoring)) return(TRUE)
			private$shared(estimate_only = FALSE)
			length(private$cached_values$coxph_diverged_nuisance) > 0L || !isTRUE(is.finite(private$cached_values$s_beta_hat_T))
		},
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-8): the score randomization hook read by the
		# shared compute_score_rand_pval(). The Breslow partial likelihood without the treatment column on the w-free
		# null covariates (every unit); r_i = the null fit's Breslow martingale residual, so with no covariates T(w) is
		# the log-rank statistic. Refused for left- / interval-censored data (icenReg fit, no partial-likelihood score).
		rand_score_residuals = function() {
			cox_rand_score_refuse_general_censoring(self, private)
			count_rand_score_cached(private, "cox", function() cox_rand_score_residuals(private))
		},
		cox_extreme_coef_threshold = 20,
		cox_X_fit_cache = NULL,
		cox_data_cache = NULL,
		cox_w_cache = NULL,
		cox_y_cache = NULL,
		cox_dead_cache = NULL,
		cox_X_cov_cache = NULL,
		# Bootstrap replicates icenReg::ic_sp() uses for its covariance
		# matrix when dispatching on left-/interval-censored data (see
		# generate_mod_icen below); the semi-parametric NPMLE fit has no
		# closed-form SE, so icenReg estimates it this way itself.
		icen_bs_samples = 200L,
		# Base seed for the interval-censored bootstrap of an unseeded object, drawn once at
		# construction (see initialize(); DECISION-v1.2.0-TODO-282b). NULL when not needed.
		icen_unseeded_base_seed = NULL,
		supports_interval_or_left_censored_data = function(){
			TRUE
		},
		cox_coefficients_extreme = function(coefs){
			cox_partial_likelihood_coefficients_extreme(coefs, private$cox_extreme_coef_threshold)
		},
		# v1.0.7-TODO-235 (the v1.0.6-TODO-54 rule): the full-data fit is non-estimable, so say why
		# instead of handing back a silent NA: one edi_estimate_unavailable_warning naming the diverged
		# coefficient(s), on every public call that reruns the fit, once per call (DECISION-v1.0.7-TODO-234 (a);
		# generate_mod() reruns for the Wald, likelihood and resampling calls). Silent inside resampling,
		# whose replicate fits may diverge.
		warn_coxph_nonestimable = function(reason, coefs = NULL, coef_names = NULL){
			if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
			# This warning names the diverged column, so the shared fit path's generic NA-estimate
			# warning (v1.0.7-TODO-145) would only repeat it in the same call.
			edi_na_warning_first_in_call(self, "edi_nonestimable_estimate_warning|explained")
			detail = if (identical(reason, "coxph_extreme_coefficients")) {
				coefs = as.numeric(coefs)
				bad = which(!is.finite(coefs) | abs(coefs) > private$cox_extreme_coef_threshold)
				which_cols = if (length(bad) && length(coef_names) == length(coefs)) {
					paste0(" (", paste(sprintf("%s = %s", coef_names[bad], signif(coefs[bad], 3)), collapse = ", "), ")")
				} else ""
				# DECISION-v1.0.7-TODO-240: only a diverged treatment coefficient gets here.
				paste0("The treatment coefficient diverged (|coefficient| > ", private$cox_extreme_coef_threshold, ")",
					which_cols, ": the partial likelihood is monotone in it, typically because the events in one arm ",
					"all precede (or all follow) those in the other, so its maximum is not finite.")
			} else {
				"The Cox partial-likelihood fit did not converge."
			}
			edi_estimate_unavailable_na(self, private, reason = reason,
				detail = paste(detail, "Results on this object that need the estimate are NA as well."))
			invisible(TRUE)
		},
		# DECISION-v1.0.7-TODO-240 (owner ruling 2026-11-29, option (b) plus a warning): a nuisance
		# coefficient diverged but the treatment coefficient did not, so the treatment estimate is
		# reported. Records the diverged columns for this fit (NULL when none), so the public calls
		# that use the fit can warn (warn_coxph_nuisance_diverged()).
		record_coxph_nuisance_divergence = function(coefs, coef_names){
			coefs = as.numeric(coefs)
			bad = cox_partial_likelihood_diverged_coefficients(coefs, private$cox_extreme_coef_threshold)
			bad = setdiff(bad, 1L)
			private$cached_values$coxph_diverged_nuisance = if (length(bad)) {
				nm = if (length(coef_names) == length(coefs)) coef_names[bad] else paste0("x", bad)
				stats::setNames(coefs[bad], nm)
			} else NULL
			private$warn_coxph_nuisance_diverged()
		},
		# One edi_coxph_nuisance_diverged_warning on every public call whose fit has a diverged nuisance
		# coefficient, once per call (the DECISION-v1.0.7-TODO-234 convention), naming the columns.
		# Silent inside resampling: a replicate whose nuisance coefficient diverges contributes its
		# treatment estimate without a warning per draw.
		warn_coxph_nuisance_diverged = function(){
			if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
			bad = private$cached_values$coxph_diverged_nuisance
			if (!length(bad)) return(invisible(FALSE))
			if (!edi_na_warning_first_in_call(self, "edi_coxph_nuisance_diverged_warning")) return(invisible(FALSE))
			se_reason = private$cached_values$coxph_nuisance_se_reason
			msg = paste0(class(self)[1L], ": a nuisance coefficient of the Cox fit diverged (|coefficient| > ",
				private$cox_extreme_coef_threshold, "): ",
				paste(sprintf("%s = %s", names(bad), signif(as.numeric(bad), 3)), collapse = ", "),
				". The partial likelihood is monotone in it (typically a rare factor level or a missingness indicator ",
				"with no events), but the treatment coefficient is well defined, so the treatment estimate is still ",
				"reported, as survival::coxph() does. ",
				if (!isTRUE(private$cached_values$coxph_nuisance_se_computed)) {
					""
				} else if (is.null(se_reason)) {
					"Its Wald standard error comes from the generalized inverse of the information matrix."
				} else if (identical(se_reason, "coxph_icenreg_nuisance_diverged")) {
					paste0("Its Wald standard error is NA (reason: ", se_reason, "): icenReg's internal bootstrap ",
						"standard error is not checked for stability when a nuisance coefficient diverges.")
				} else {
					paste0("Its Wald standard error is NA (reason: ", se_reason, "): the treatment variance is not ",
						"stable in the near-singular information matrix.")
				},
				" Consider dropping or merging the column(s). Suppress with suppressWarnings(expr, classes = ",
				"\"edi_coxph_nuisance_diverged_warning\").")
			warning(structure(
				class = c("edi_coxph_nuisance_diverged_warning", "warning", "condition"),
				list(message = msg, call = NULL, columns = names(bad), coefficients = bad, se_reason = se_reason)
			))
			invisible(TRUE)
		},
		# The treatment variance of a fit whose treatment coefficient did not diverge, and the record of
		# any diverged nuisance coefficient (DECISION-v1.0.7-TODO-240). With none diverged it returns
		# `default` (the fit's own vcov[1, 1]) unchanged. With one diverged, the plain inverse is NaN or
		# noise, so the variance comes from cox_partial_likelihood_treatment_variance_generalized() on the
		# information at the fit (`information`, else the Breslow Hessian), or is NA with its reason.
		coxph_treatment_ssq = function(X_fit, coefs, estimate_only, default, information = NULL){
			coefs = as.numeric(coefs)
			diverged = setdiff(cox_partial_likelihood_diverged_coefficients(coefs, private$cox_extreme_coef_threshold), 1L)
			private$cached_values$coxph_nuisance_se_reason = NULL
			private$cached_values$coxph_nuisance_se_computed = FALSE
			ssq = default
			if (length(diverged) && !estimate_only) {
				if (is.null(information) || !all(is.finite(information))) {
					information = tryCatch(-get_coxph_hessian_cpp(as.matrix(X_fit), as.numeric(private$y),
						as.numeric(private$dead), coefs), error = function(e) NULL)
				}
				tv = cox_partial_likelihood_treatment_variance_generalized(information)
				ssq = tv$var
				private$cached_values$coxph_nuisance_se_reason = tv$reason
				private$cached_values$coxph_nuisance_se_computed = TRUE
			}
			private$record_coxph_nuisance_divergence(coefs, colnames(X_fit))
			ssq
		},
		# v1.1.0-TODO-305: the Wald SE that compute_wald_confidence_interval() / compute_wald_two_sided_pval()
		# (and so compute_ci(edi_wald())) use. With a diverged nuisance coefficient (DECISION-v1.0.7-TODO-240)
		# it is the generalized-inverse treatment SE the fit cached, or NA with the fit's reason (e.g.
		# coxph_treatment_variance_unstable) recorded as the nonestimable SE reason; never the plain inverse
		# of the near-singular information, which the inherited StandardModelCache version tried first and
		# which gave a finite interval where compute_asymp_confidence_interval() gave NA.
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			if (length(private$cached_values$coxph_diverged_nuisance)) {
				reason = private$cached_values$coxph_nuisance_se_reason
				if (!is.null(reason)) {
					private$cache_nonestimable_se(reason)
					return(NA_real_)
				}
				return(private$cached_values$s_beta_hat_T)
			}
			if (isTRUE(private$supports_information_preference())) {
				se = private$compute_standard_error_from_information_matrix()
				if (is.finite(se)) return(se)
			}
			private$cached_values$s_beta_hat_T
		},
		supports_likelihood_tests = function(){
			!isTRUE(private$has_general_censoring)
		},
		supports_lik_ratio_param_bootstrap = function() TRUE,
		compute_likelihood_test_two_sided_pval = function(delta, testing_type, bartlett_B = NULL){
			coxph_assert_partial_likelihood_available(private)
			private$shared(estimate_only = FALSE)
			private$warn_coxph_nuisance_diverged() # DECISION-v1.0.7-TODO-240
			standard_model_likelihood_test_pval(self, private, delta, testing_type, bartlett_B)
		},
		# StandardModelCache's version plus the DECISION-v1.0.7-TODO-240 warning, so a randomization call
		# whose observed fit has a diverged nuisance coefficient says so (silent for the draws, which run
		# under an active resampling operation).
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			private$shared(estimate_only = estimate_only)
			private$warn_coxph_nuisance_diverged()
			private$cached_values$beta_hat_T
		},
		invert_test_pval_confidence_interval = function(alpha, testing_type = edi_call_testing_type(private),
				bartlett_B = NULL, failure_testing_type = NULL){
			coxph_assert_partial_likelihood_available(private)
			edi_invert_test_pval_confidence_interval(self, private, alpha, testing_type, bartlett_B, failure_testing_type)
		},
		compute_gradient_confidence_interval_impl = function(alpha){
			coxph_assert_partial_likelihood_available(private)
			private$invert_gradient_ci_bisection(alpha)
		},
		compute_lik_ratio_confidence_interval_impl = function(alpha){
			coxph_assert_partial_likelihood_available(private)
			private$invert_lik_ratio_ci_newton(alpha)
		},
		stop_bartlett_unsupported = function(){
			coxph_assert_partial_likelihood_available(private)
			edi_stop_bartlett_unsupported(self)
		},
		# Explicit FALSE (not just the collision declaration above): without a
		# body here, ParametricLikelihoodBootstrap's delegating version
		# (supports_bartlett_likelihood_ratio_approx() = supports_lik_ratio_
		# param_bootstrap()) wins the merge over LikelihoodTests' hardcoded-
		# FALSE default -- silently turning TRUE, a previously-inert, unvalidated Monte-Carlo Bartlett-correction
		# code path this fix was never meant to newly enable. Matches
		# path_audits_source.R's InferenceSurvivalCoxPHRegr row
		# (bartlett_approx_override=FALSE), which documents FALSE as this
		# class's real, confirmed-live behavior.
		supports_bartlett_likelihood_ratio_approx = function() FALSE,
		simulate_under_lik_null = function(spec, delta, null_fit){
			b_null = as.numeric(null_fit$b)
			if (!all(is.finite(b_null))) return(NULL)
			X_fit = spec$X
			y_obs = as.numeric(private$y)
			dead_obs = as.numeric(private$dead)
			breslow = .breslow_hazard(y_obs, dead_obs, X_fit, b_null)
			if (length(breslow$times) == 0L) return(NULL)
			sim = .cox_simulate_from_breslow(breslow, y_obs, dead_obs, X_fit, b_null)
			y_sim = sim$y_sim; dead_sim = sim$dead_sim
			if (!all(is.finite(y_sim)) || any(y_sim <= 0)) return(NULL)
			j = spec$j
			# v1.1.0-TODO-321: the full refit of a simulated data set runs on the C++ kernel, as the class's own fit
			# does (it was survival::coxph.fit()).
			full_res = tryCatch(fast_coxph_regression_cpp(as.matrix(X_fit), as.numeric(y_sim), as.numeric(dead_sim), estimate_only = TRUE),
				error = function(e) NULL)
			if (is.null(full_res) || !isTRUE(full_res$converged) || !is.finite(full_res$coefficients[j])) return(NULL)
			full_fit_boot = list(b = as.numeric(full_res$coefficients), neg_loglik = as.numeric(full_res$neg_ll))
			list(
				full_fit = full_fit_boot,
				fit_null = function(d, start = NULL){
					res = .fit_survival_coxph_fixed_kernel(X_fit, y_sim, dead_sim, fixed_idx = j, fixed_value = d, optimization_alg = private$optimization_alg)
					if (is.null(res) || !isTRUE(res$converged)) return(NULL)
					list(b = as.numeric(res$coefficients), neg_loglik = as.numeric(res$neg_ll))
				},
				neg_loglik = function(fit) as.numeric(fit$neg_loglik)
			)
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X = ctx$X
			y = as.numeric(private$y)
			dead = as.numeric(private$dead)
			full_b_cox = as.numeric(private$cached_mod$b[-1])  # strip Cox no-intercept prefix
			full_fit = list(b = full_b_cox, neg_loglik = ctx$full_neg_loglik)
			list(
				X = X, y = y, j = 1L,
				full_fit = full_fit,
				fit_null = function(delta, start = NULL){
					res = .fit_survival_coxph_fixed_kernel(X, y, dead, fixed_idx = 1L, fixed_value = delta, optimization_alg = private$optimization_alg)
					if (is.null(res) || !isTRUE(res$converged)) return(NULL)
					list(b = as.numeric(res$coefficients), neg_loglik = as.numeric(res$neg_ll), fisher_information = res$fisher_information)
				},
				extract_start = function(fit){
					as.numeric(fit$b)
				},
				score = function(fit){
					get_coxph_score_cpp(X, y, dead, as.numeric(fit$b))
				},
				# v1.1.0-TODO-294 plan TODO-25: per-unit scores at `fit` for the robust score / LR (edi_asymp(variance = "robust")): the
				# Breslow score residuals (Lin and Wei 1989), whose colSums are the score.
				score_contributions = function(fit){
					get_coxph_score_residuals_cpp(X, y, dead, as.numeric(fit$b))
				},
				observed_information = function(fit){
					-get_coxph_hessian_cpp(X, y, dead, as.numeric(fit$b))
				},
				fisher_information = function(fit){
					fit$fisher_information %||% -get_coxph_hessian_cpp(X, y, dead, as.numeric(fit$b))
				},
				information = function(fit){
					fit$information %||% fit$fisher_information %||% -get_coxph_hessian_cpp(X, y, dead, as.numeric(fit$b))
				},
				neg_loglik = function(fit){ as.numeric(fit$neg_loglik) }
			)
		},
		generate_mod = function(estimate_only = FALSE){
			# Top-level dispatch, not a hot-path edit (see the plan's
			# "Zero-Regression Design Principle"): left-/interval-censored
			# data never reaches the Breslow partial-likelihood machinery
			# below at all -- survival::coxph()/the Rcpp kernel have no
			# extension for it. Guaranteed disjoint from the exact/
			# right-censored path by Inference$initialize()'s censoring
			# guard (only classes with supports_interval_or_left_censored_data()
			# == TRUE, i.e. this class, can even construct with such data).
			if (isTRUE(private$has_general_censoring)) {
				return(private$generate_mod_icen(estimate_only))
			}
			private$cached_values$coxph_diverged_nuisance = NULL # set again below by this fit (DECISION-v1.0.7-TODO-240)
			X_cov = private$get_X()
			if (is.null(private$cox_X_fit_cache) || is.null(private$cox_data_cache) ||
				!identical(private$w, private$cox_w_cache) ||
				!identical(private$y, private$cox_y_cache) ||
				!identical(private$dead, private$cox_dead_cache) ||
				!identical(X_cov, private$cox_X_cov_cache)) {
				private$cox_X_fit_cache = if (!is.null(X_cov) && ncol(X_cov) > 0){
					cbind(treatment = private$w, X_cov)
				} else {
					matrix(private$w, ncol = 1, dimnames = list(NULL, "treatment"))
				}
				if (private$harden && ncol(private$cox_X_fit_cache) > 1L) {
					orig_names = colnames(private$cox_X_fit_cache)
					reduced = edi_reduce_preserve_cols(as.matrix(private$cox_X_fit_cache), 1L, treatment_col = 1L, self = self, private = private)
					private$cox_X_fit_cache = as.matrix(reduced$X)
					colnames(private$cox_X_fit_cache) = orig_names[as.integer(reduced$keep)]
				}
				private$cox_data_cache = build_cox_data_cache_cpp(private$cox_X_fit_cache, private$y, private$dead)
				private$cox_w_cache = private$w
				private$cox_y_cache = private$y
				private$cox_dead_cache = private$dead
				private$cox_X_cov_cache = X_cov
			}
			X_fit = private$cox_X_fit_cache

			fit = tryCatch(
				fast_coxph_regression_prebuilt_cpp(
					private$cox_data_cache,
					estimate_only = estimate_only,
					warm_start_beta = private$get_fit_warm_start_for_length("params", ncol(X_fit)),
					warm_start_fisher_info = private$get_fit_warm_start_fisher(ncol(X_fit)),
					smart_cold_start = private$smart_cold_start_default %||% TRUE,
					optimization_alg = "newton_raphson"
				),
				error = function(e) NULL
			)

			# v1.1.0-TODO-321: no survival::coxph.fit() fallback. A Newton fit that fails is retried once on the
			# same C++ kernel from beta = 0 (the partial likelihood is concave, so a failure from a far-off warm
			# or smart start is not a failure of the model); a fit that still fails is nonestimable.
			if (is.null(fit) || !isTRUE(fit$converged)) {
				fit = tryCatch(
					fast_coxph_regression_prebuilt_cpp(
						private$cox_data_cache,
						estimate_only = estimate_only,
						smart_cold_start = FALSE,
						optimization_alg = "newton_raphson"
					),
					error = function(e) NULL
				)
			}
			# An unconverged fit is kept only when its treatment coefficient diverged (a monotone partial
			# likelihood): the extreme-coefficient branch below then names the cause.
			if (!is.null(fit) && !isTRUE(fit$converged)) {
				b_T = as.numeric(fit$coefficients %||% fit$b)[1L]
				if (!(isTRUE(is.finite(b_T)) && private$cox_coefficients_extreme(b_T))) fit = NULL
			}

			if (is.null(fit)) {
				private$cached_values$likelihood_test_context = NULL
				private$warn_coxph_nonestimable("coxph_fit_failed")
				# v1.1.0-TODO-321: a NULL model with this reason, so the shared fit path records coxph_fit_failed.
				private$cached_values$generate_mod_nonestimable_reason = "coxph_fit_failed"
				return(NULL)
			}

			private$cached_mod = fit
			private$cached_values$likelihood_test_context = list(
				X = X_fit,
				full_neg_loglik = fit$neg_ll %||% fit$neg_log_lik
			)

			coefs = as.numeric(fit$coefficients %||% fit$b)
			if (private$cox_coefficients_extreme(coefs)) {
				private$cache_nonestimable_estimate("coxph_extreme_coefficients")
				private$warn_coxph_nonestimable("coxph_extreme_coefficients", coefs, colnames(X_fit))
				private$cached_values$likelihood_test_context = NULL
				return(list(
					beta_hat_T = NA_real_,
					ssq_b_2 = NA_real_,
					b = rep(NA_real_, ncol(X_fit) + 1L),
					params = rep(NA_real_, ncol(X_fit)),
					neg_log_lik = NA_real_,
					fisher_information = NULL,
					vcov = if (estimate_only) NULL else matrix(NA_real_, ncol(X_fit) + 1L, ncol(X_fit) + 1L)
				))
			}
			# DECISION-v1.0.7-TODO-240: a diverged nuisance coefficient no longer voids the fit; the
			# treatment estimate is reported with a generalized-inverse Wald variance (or NA) and a warning.
			ssq_b_2 = private$coxph_treatment_ssq(X_fit, coefs, estimate_only,
				default = if (estimate_only) NA_real_ else fit$vcov[1, 1], information = fit$fisher_information)
			list(
				beta_hat_T = coefs[1L],
				ssq_b_2 = ssq_b_2,
				b = c(0, coefs),
				params = coefs,
				neg_log_lik = as.numeric(fit$neg_ll %||% fit$neg_log_lik),
				fisher_information = fit$fisher_information,
				vcov = if (estimate_only) NULL else {
					v = matrix(0, ncol(X_fit) + 1, ncol(X_fit) + 1)
					v[2:(ncol(X_fit) + 1), 2:(ncol(X_fit) + 1)] = fit$vcov
					v
				}
			)
		},
		# Semiparametric interval-censored Cox fit for left-/interval-censored data (TODO-6,
		# interval_censored_survival_response.md): .fit_icsp_ph(), EDI's C++ port of
		# icenReg::ic_sp(model = "ph") (v1.2.0-TODO-282). Reshapes the fit into the
		# same list(beta_hat_T=, ssq_b_2=, b=, vcov=, neg_log_lik=) shape
		# generate_mod()'s existing branches return, so compute_estimate()
		# and the "wald" testing_type path (compute_asymp_confidence_interval()/
		# compute_asymp_two_sided_pval()) work unchanged. Deliberately does
		# NOT populate cached_values$likelihood_test_context: the
		# score/gradient/lik_ratio/bartlett testing types and the
		# bootstrap-weights/randomization-inference paths are Cox
		# partial-likelihood-specific and don't generalize to this NPMLE fit
		# -- those are explicitly blocked elsewhere rather than silently
		# misapplied to it.
		generate_mod_icen = function(estimate_only = FALSE){
			X_cov = private$get_X()
			X_fit = if (!is.null(X_cov) && ncol(X_cov) > 0){
				cbind(treatment = private$w, X_cov)
			} else {
				matrix(private$w, ncol = 1, dimnames = list(NULL, "treatment"))
			}
			if (private$harden && ncol(X_fit) > 1L) {
				orig_names = colnames(X_fit)
				reduced = edi_reduce_preserve_cols(as.matrix(X_fit), 1L, treatment_col = 1L, self = self, private = private)
				X_fit = as.matrix(reduced$X)
				colnames(X_fit) = orig_names[as.integer(reduced$keep)]
			}
			covariate_names = colnames(X_fit)
			p1 = ncol(X_fit) + 1L
			na_result = list(b = rep(NA_real_, p1), vcov = matrix(NA_real_, p1, p1))
			# Exact rows (private$y non-NA) become a zero-width interval
			# [y, y]; censored rows use their stored y_L/y_R directly --
			# right-censored (y_R = Inf) and left-censored (y_L = 0) both
			# fall out of the same (L, R) interval shape.
			L = ifelse(is.na(private$y), private$y_L, private$y)
			R = ifelse(is.na(private$y), private$y_R, private$y)
			bs_samples = if (isTRUE(estimate_only)) 0L else private$icen_bs_samples
			# The covariance is a bootstrap. Replicate b draws its resample from its own stream seeded
			# from (base seed, b) in C++ (seed per draw index, never per thread), so it neither reads
			# nor advances the session RNG and does not depend on the thread count (owner decision
			# 2026-12-14, v1.2.0-TODO-282; v1.0.6-TODO-195 for the object-seed rule). The base seed
			# is the inference seed (set_seed()), else the design's seed, else (unseeded object) the one
			# session-RNG draw taken at construction (DECISION-v1.2.0-TODO-282b), keyed for this draw.
			draw_seed = private$effective_draw_seed()
			if (is.null(draw_seed)) draw_seed = private$icen_unseeded_base_seed
			base_seed = if (is.null(draw_seed)) NULL else seq_design_draw_seed(draw_seed, "coxph_ic_sp_bootstrap")
			fit = tryCatch(
				suppressWarnings(.fit_icsp_ph(L, R, X_fit, bs_samples = bs_samples, base_seed = base_seed)),
				error = function(e) NULL
			)
			if (is.null(fit)) {
				private$cached_values$likelihood_test_context = NULL
				return(na_result)
			}
			coefs = as.numeric(fit$coefficients[covariate_names])
			# DECISION-v1.0.7-TODO-240b (c): only the treatment coefficient (column 1 here) decides
			# estimability. A diverged nuisance coefficient keeps the treatment estimate, with the
			# edi_coxph_nuisance_diverged_warning, but its SE is NA: icenReg's internal bootstrap SE
			# has no stability check like the generalized-inverse one of the partial-likelihood path.
			private$cached_values$coxph_nuisance_se_reason = NULL
			private$cached_values$coxph_nuisance_se_computed = FALSE
			private$cached_values$coxph_diverged_nuisance = NULL
			if (length(coefs) != ncol(X_fit) || private$cox_coefficients_extreme(coefs)) {
				private$cache_nonestimable_estimate("coxph_icenreg_extreme_coefficients")
				private$cached_values$likelihood_test_context = NULL
				return(list(
					beta_hat_T = NA_real_,
					ssq_b_2 = NA_real_,
					b = rep(NA_real_, p1),
					vcov = if (estimate_only) NULL else matrix(NA_real_, p1, p1),
					neg_log_lik = NA_real_
				))
			}
			private$cached_values$likelihood_test_context = NULL
			nuisance_diverged = length(setdiff(
				cox_partial_likelihood_diverged_coefficients(coefs, private$cox_extreme_coef_threshold), 1L)) > 0L
			if (nuisance_diverged && !isTRUE(estimate_only)) {
				private$cached_values$coxph_nuisance_se_reason = "coxph_icenreg_nuisance_diverged"
				private$cached_values$coxph_nuisance_se_computed = TRUE
			}
			private$record_coxph_nuisance_divergence(coefs, covariate_names)
			if (nuisance_diverged && !isTRUE(estimate_only)) {
				return(list(
					beta_hat_T = coefs[1L],
					ssq_b_2 = NA_real_,
					b = c(0, coefs),
					vcov = matrix(NA_real_, p1, p1),
					neg_log_lik = -as.numeric(fit$llk %||% NA_real_),
					se_na_reason = "coxph_icenreg_nuisance_diverged"
				))
			}
			if (isTRUE(estimate_only)) {
				return(list(
					beta_hat_T = coefs[1L],
					ssq_b_2 = NA_real_,
					b = c(0, coefs),
					vcov = NULL,
					neg_log_lik = NA_real_
				))
			}
			var_mat = tryCatch(as.matrix(fit$var)[covariate_names, covariate_names, drop = FALSE], error = function(e) NULL)
			if (is.null(var_mat) || !all(is.finite(var_mat))) {
				return(list(
					beta_hat_T = coefs[1L],
					ssq_b_2 = NA_real_,
					b = c(0, coefs),
					vcov = matrix(NA_real_, p1, p1),
					neg_log_lik = -as.numeric(fit$llk %||% NA_real_)
				))
			}
			v = matrix(0, p1, p1)
			v[2:p1, 2:p1] = var_mat
			list(
				beta_hat_T = coefs[1L],
				ssq_b_2 = v[2, 2],
				b = c(0, coefs),
				vcov = v,
				neg_log_lik = -as.numeric(fit$llk %||% NA_real_)
			)
		},
		compute_fast_rand_bootstrap_distr = function(y0_full, rand_bootstrap_draws, delta, transform_responses, zero_one_logit_clamp = .Machine$double.eps){
			# The Rcpp fast path assumes ordinary right-censoring (dead in
			# {0,1} against a single y); under general censoring there is no
			# fast path -- returning NULL here (the framework's established
			# "no fast path available" signal) falls back to the generic,
			# slower randomization loop, which re-dispatches through
			# generate_mod() per replicate and so correctly reuses
			# generate_mod_icen() above.
			if (isTRUE(private$has_general_censoring)) return(NULL)
			if (delta != 0 && !identical(transform_responses, "log")) return(NULL)
			mats = private$rand_bootstrap_draw_matrices(rand_bootstrap_draws, y0 = y0_full)
			if (is.null(mats)) return(NULL)
			Xc = if (!is.null(private$cox_X_fit_cache) && ncol(private$cox_X_fit_cache) > 1L) {
				as.matrix(private$cox_X_fit_cache[, -1L, drop = FALSE])
			} else {
				X_cov = private$get_X()
				if (!is.null(X_cov) && ncol(as.matrix(X_cov)) > 0L) as.matrix(X_cov) else matrix(numeric(0), nrow = private$n, ncol = 0L)
			}
			compute_coxph_rand_bootstrap_parallel_cpp(
				as.numeric(y0_full), as.integer(private$dead), Xc, mats$i_mat, mats$w_mat,
				as.numeric(delta), mats$noise_mat, private$n_cpp_threads(ncol(mats$w_mat))
			)
		},
		# Pinned, not a function literal: a `#'` block here would land on the next method's section.
		# @description Uses the shared randomization two-sided p-value contract; see
		#   \code{\link[EDI:InferenceRand]{InferenceRand}}. Deliberately pulled from
		#   \code{InferenceRand}, not \code{InferenceRandCI} -- despite
		#   \code{InferenceRandCI}'s override having a richer signature
		#   (\code{type}/\code{args_for_type}), its body calls \code{super$...()},
		#   which resolves against this class's *actual* R6 superclass
		#   (\code{Inference}, which has no such method) once the method body is
		#   extracted and merged flatly by the component system -- not against
		#   \code{InferenceRand} the way it would inside \code{InferenceRandCI}'s
		#   own real inheritance chain. \code{InferenceRandCI}'s only other content
		#   is an incidence-response special case (Zhang exact test) that never
		#   applies to survival data anyway, so the two are behaviorally identical
		#   for this class -- confirmed by tracing the body, not assumed. Matches
		#   the pattern already used by the sibling migrated classes (LogRank/
		#   GehanWilcox/KMDiff/RestrictedMeanDiff).
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# @description Checks the testing type of a call (v1.1.0-TODO-299; the call-scoped context).
		#   For left- or interval-censored data (fitted by EDI's port of \code{icenReg::ic_sp()})
		#   only \code{"wald"} is available; any other type raises an error here.
		#
		# @param testing_type One of \code{"wald"}, \code{"score"}, \code{"gradient"},
		#   \code{"lik_ratio"}, \code{"lik_ratio_bartlett_approx"} or
		#   \code{"lik_ratio_bartlett_exact"}; see \code{get_supported_testing_types()}.
		#
		# @return The normalized testing type; stops when it is not available.
		check_testing_type_private = function(testing_type = c("wald", "score", "gradient", "lik_ratio",
				"lik_ratio_bartlett_approx", "lik_ratio_bartlett_exact", "lik_ratio_bartlett_approx_design_conservative")){
			if (isTRUE(private$has_general_censoring) && private$normalize_testing_type(testing_type) != "wald") {
				coxph_assert_partial_likelihood_available(private)
			}
			set_type = InferenceAsympLik$private_methods$check_testing_type_private
			environment(set_type) = environment()
			set_type(testing_type)
		},
		# @description Computes an asymptotic confidence interval using the configured likelihood-backed test.
		# @param alpha Significance level 1 - \code{alpha}. Default 0.05.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (coxph_nuisance_diverged_wald_na(self, private)) return(edi_wald_unavailable_na(self, private, alpha,
				reason = private$cached_values$coxph_nuisance_se_reason))
			if (coxph_use_cached_wald(private)) {
				return(private$compute_z_or_t_ci_from_s_and_df(alpha))
			}
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			edi_likelihood_asymp_ci(private, alpha, private$compute_wald_confidence_interval_impl(alpha), unsupported = NULL)
		},
		# @description Computes an asymptotic two-sided p-value using the configured likelihood-backed test.
		# @param delta Null treatment effect to test against. Default 0.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (coxph_nuisance_diverged_wald_na(self, private)) return(edi_wald_unavailable_na(self, private,
				reason = private$cached_values$coxph_nuisance_se_reason))
			if (coxph_use_cached_wald(private)) {
				return(private$compute_z_or_t_two_sided_pval_from_s_and_df(delta))
			}
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			edi_likelihood_asymp_pval(private, delta, private$compute_wald_two_sided_pval_impl(delta), unsupported = NULL)
		}
	),
	metadata = list(likelihood_tier = "partial"),
	overrides = list(
		public = c(
			"compute_estimate",
			# Cox's own weighted_cox_bootstrap_surrogate_fit()-backed
			# implementation (already correctly guards general censoring, see
			# TODO-6) must win over BayesianBootstrap's generic default.
			"compute_estimate_with_bootstrap_weights"
			# RandomizationCI (in BayesianBootstrap's dependency chain) legitimately
			# overrides RandomizationTest's plain version of this method with a
			# richer signature -- a normal subclass override in the old R6 chain
			# but still a name collision the flat component merge must be told is
			# intentional. RandomizationCI is resolved after RandomizationTest (it
			# depends on it), so its version wins the merge automatically; no host
			# entry needed.
		),
		private = c(
			"check_testing_type_private",
			"compute_asymp_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
			"get_supported_testing_types_private",
			"compute_rand_two_sided_pval_private",
			"supports_likelihood_tests",
			"supports_lik_ratio_param_bootstrap",
			# 2026-09-19, surfaced by adding ParametricLikelihoodBootstrap above:
			# LikelihoodTests (source InferenceAsympLik) already provides both of
			# these (hardcoded FALSE default -- "Default FALSE; InferenceParamBootstrap
			# overrides this to delegate to supports_lik_ratio_param_bootstrap()",
			# see that default's own comment), and ParametricLikelihoodBootstrap now
			# provides its own (delegating) version too -- an undeclared collision
			# the framework correctly refused to silently resolve. Declared here
			# rather than given a host body: LikelihoodTests' chain (via
			# CoxPartialLikelihood) still resolves last in this class's component
			# order, so its FALSE default keeps winning, preserving the exact
			# behavior path_audits_source.R's InferenceSurvivalCoxPHRegr row already
			# documents and depends on (bartlett_approx_override=FALSE) -- letting
			# ParametricLikelihoodBootstrap's delegating version win instead would
			# newly enable a Bartlett-approx code path for this class that has never
			# been exercised or validated; out of scope for this fix.
			"supports_bartlett_likelihood_ratio_approx",
			"get_bartlett_factor_approx",
			"simulate_under_lik_null",
			"get_likelihood_test_spec",
			"generate_mod",
			"get_standard_error",
			"get_degrees_of_freedom",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
			"make_warm_fit_null_wrapper",
			"compute_likelihood_test_two_sided_pval",
			"invert_test_pval_confidence_interval",
			"compute_gradient_confidence_interval_impl",
			"compute_lik_ratio_confidence_interval_impl",
			"stop_bartlett_unsupported",
			"compute_score_two_sided_pval_impl",
			"compute_gradient_two_sided_pval_impl",
			"compute_lik_ratio_two_sided_pval_impl",
			"get_supported_testing_types_impl",
			"compute_fast_rand_bootstrap_distr",
			# StandardModelCache (via CoxPartialLikelihood's dependency chain)
			# vs. RandomizationTest (via BayesianBootstrap's chain): both define
			# this name. StandardModelCache's version -- which calls
			# private$shared()/generate_mod(), i.e. Cox's own partial-likelihood
			# fit -- is correct here and wins via the components= ordering above,
			# not via this declaration (which only permits the collision).
			"compute_treatment_estimate_during_randomization_inference",
			# Jackknife (via CoxPartialLikelihood's chain) vs. NonparametricBootstrap
			# (via BayesianBootstrap's chain): both define these with byte-identical
			# bodies (confirmed by direct comparison), so the winner is immaterial.
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			# Wald (via CoxPartialLikelihood's chain) vs. NonparametricBootstrap
			# (via BayesianBootstrap's chain): both return TRUE, so the winner is
			# immaterial.
			"supports_reusable_bootstrap_worker"
		)
	)
)

coxph_assert_partial_likelihood_available = function(private) {
	if (isTRUE(private$has_general_censoring)) {
		stop(
			'Cox partial-likelihood inference is not supported for left-/interval-censored survival data. ',
			'Use procedure = edi_wald() with compute_pval() / compute_ci().',
			call. = FALSE
		)
	}
}

# DECISION-v1.0.7-TODO-240: the fit of a Wald call has a diverged nuisance coefficient. Warns
# (once per call, naming the columns) and returns TRUE when the treatment variance was judged
# unstable, so the Wald CI / p-value is NA with that reason, never a variance from the plain
# inverse of the near-singular information (which the generic Wald fallback would try).
coxph_nuisance_diverged_wald_na = function(self, private) {
	# Also on the icenReg path (DECISION-v1.0.7-TODO-240b (c)), whose SE is always NA in this case.
	if (edi_call_testing_type(private) != "wald") return(FALSE)
	private$shared(estimate_only = FALSE)
	if (!length(private$cached_values$coxph_diverged_nuisance)) return(FALSE)
	private$warn_coxph_nuisance_diverged()
	if (is.null(private$cached_values$coxph_nuisance_se_reason)) return(FALSE)
	private$cache_nonestimable_se(private$cached_values$coxph_nuisance_se_reason)
	TRUE
}

coxph_use_cached_wald = function(private) {
	if (edi_call_testing_type(private) != "wald") coxph_assert_partial_likelihood_available(private)
	if (edi_call_testing_type(private) == "wald") {
		private$shared(estimate_only = FALSE)
		if (is.finite(private$cached_values$s_beta_hat_T %||% NA_real_)) {
			return(TRUE)
		}
	}
	FALSE
}

# ---- v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-8): the survival classes' score ----
# randomization statistic. Each class's private rand_score_residuals() hook (read by the shared
# InferenceRand$compute_score_rand_pval()) returns the per-unit scores r_i of its treatment coefficient at the null
# fit, so T(w) = sum_i w_i r_i. The null model drops the treatment term and is fit on w-free inputs only: the
# covariates reduced to full column rank together with an intercept (count_rand_score_null_design(); for Cox the
# baseline hazard plays the intercept's role), strata from covariates or the design's pairs, every unit (never a
# row subset chosen by w), censoring indicators as data. Cox (every Cox class fits Breslow ties): r_i is the Breslow
# martingale residual of the null partial-likelihood fit, so with no covariates T(w) is the (stratified) log-rank
# statistic. Weibull AFT: r_i = d log L_i / d eta_i (see the Weibull helpers in inference_survival_weibull.R). The
# class's own C++ kernel fits the null model as the start and the C++ cores (src/rand_score_survival.cpp) polish it by
# damped Newton to max |null score| <= 1e-10 n; a fit that does not reach max |null score| <= 1e-6 n (and is not fully
# separated) is not used. Any failure, including an export the loaded EDI.so does not have yet, returns NULL (the
# shared method reports the null fit unavailable); no R fallback (DECISION-v1.1.0-TODO-300b).

# The w-free null covariates: [1 | X_cov] reduced to full column rank (intercept kept, w never present), then the
# intercept dropped (keep_intercept = FALSE, Cox) or kept, and the other columns centred and scaled (the scores are
# invariant to that affine map: the intercept or the baseline hazard absorbs the centring).
survival_rand_score_null_X = function(private, X_cov = count_rand_score_covariates(private), keep_intercept = FALSE) {
	X0 = count_rand_score_null_design(private, X_cov)
	X = X0[, -1L, drop = FALSE]
	if (ncol(X) > 0L) {
		m = colMeans(X)
		s = apply(X, 2L, edi_sd)
		s[!is.finite(s) | s < 1e-12] = 1
		X = sweep(sweep(X, 2L, m, "-"), 2L, s, "/")
	}
	if (keep_intercept) X = cbind(`(Intercept)` = 1, X)
	storage.mode(X) = "double"
	X
}

# The Cox classes' scores (InferenceSurvivalCoxPHRegr, InferenceSurvivalKKLWACoxPHOneLik: strata NULL;
# InferenceSurvivalStratCoxPHRegr: the class's covariate strata; InferenceSurvivalKKStratCoxPHOneLik: the design's
# pairs, the reservoir one stratum). Start: the package's Cox kernel on the null design (stratified kernel with
# strata); cox_null_unit_scores_cpp() drops columns aliased with the strata, polishes and returns the residuals.
cox_rand_score_residuals = function(private, X = survival_rand_score_null_X(private), strata = NULL, detail = FALSE) {
	y = as.numeric(private$y)
	dead = as.numeric(private$dead)
	n = length(y)
	if (sum(dead > 0.5) < 1L || NROW(X) != n) return(NULL)
	strata = if (is.null(strata)) NULL else as.integer(strata)
	start = NULL
	if (ncol(X) > 0L) {
		fit = tryCatch(suppressWarnings(if (is.null(strata) || length(unique(strata)) < 2L) {
			fast_coxph_regression_cpp(X, y, dead, estimate_only = TRUE)
		} else {
			fast_stratified_coxph_regression_cpp(X, y, dead, strata = strata, estimate_only = TRUE)
		}), error = function(e) NULL)
		b = as.numeric(fit$coefficients)
		if (isTRUE(fit$converged) && length(b) == ncol(X) && all(is.finite(b))) start = b
	}
	out = cox_null_unit_scores_cpp(y, dead, X, strata = strata, start = start)
	if (!detail) return(if (isTRUE(out$accepted)) as.numeric(out$unit_scores) else NULL)
	c(out, list(X = X, strata = strata, start = start))
}

# InferenceSurvivalCoxPHRegr with left- / interval-censored data fits through icenReg (no partial likelihood, no C++
# score): the score statistic is refused there.
cox_rand_score_refuse_general_censoring = function(self, private) {
	if (!isTRUE(private$has_general_censoring)) return(invisible(NULL))
	edi_raise_unsupported_procedure(self, "randomization_test", "rand_score_cox_requires_right_censoring",
		why = "with left- or interval-censored data the Cox model is fit by icenReg's semiparametric NPMLE, which has no partial-likelihood score",
		label = "the score randomization statistic (edi_randomization(statistic = \"score\"))",
		alternative = "Use the default randomization statistic, or InferenceSurvivalWeibullRegr, whose score covers general censoring.")
}

# The stratified Cox class's null strata and linear covariates: strata from the covariates
# (compute_survival_strata_ids_cpp(), as the class's own fit; w-free), the remaining covariates linear. Every unit
# enters, also strata with one arm or no event (the class's own fit drops those, a w-dependent row choice; a stratum
# with one arm contributes zero to the observed T but not to every redraw's).
strat_cox_rand_score_residuals = function(private, detail = FALSE) {
	X_full = count_rand_score_covariates(private)
	n = private$n
	info = cox_partial_likelihood_strata_info(X_full, n)
	X_lin = NULL
	if (!is.null(X_full) && ncol(X_full) > 0L) {
		keep = setdiff(seq_len(ncol(X_full)), info$selected_cols)
		if (length(keep)) X_lin = X_full[, keep, drop = FALSE]
	}
	strata = if (isTRUE(info$num_strata > 1L)) as.integer(info$strata_id) else NULL
	cox_rand_score_residuals(private, X = survival_rand_score_null_X(private, X_lin), strata = strata, detail = detail)
}
