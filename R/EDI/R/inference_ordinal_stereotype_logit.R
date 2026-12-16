.stereotype_multistart_data_seed = function(X, y){
	# A small, platform-stable hash supplies local pseudo-random starts without
	# reading or changing R's global RNG state. Keep the arithmetic below 2^53
	# so doubles represent every intermediate integer exactly.
	modulus = 2147483647
	state = 104729
	values = c(as.numeric(y), as.numeric(X))
	values[!is.finite(values)] = 0
	for (i in seq_along(values)) {
		term = abs(round(values[i] * 1e6)) %% modulus
		state = (state * 48271 + term + (i %% 65521)) %% modulus
	}
	as.numeric(max(1, state))
}

.stereotype_multistart_normals = function(seed, n){
	if (n <= 0L) return(numeric())
	modulus = 2147483647
	state = as.numeric(max(1, seed %% modulus))
	uniforms = numeric(2L * ceiling(n / 2L))
	for (i in seq_along(uniforms)) {
		state = (state * 48271) %% modulus
		uniforms[i] = max(state / modulus, .Machine$double.eps)
	}
	pairs = matrix(uniforms, ncol = 2L, byrow = TRUE)
	z = c(
		sqrt(-2 * log(pairs[, 1L])) * cos(2 * pi * pairs[, 2L]),
		sqrt(-2 * log(pairs[, 1L])) * sin(2 * pi * pairs[, 2L])
	)
	z[seq_len(n)]
}

.stereotype_multistart_candidates = function(primary_params, X, y){
	K = length(sort(unique(y)))
	n_alpha = K - 1L
	p = ncol(X)
	n_gamma = K - 2L
	n_params = n_alpha + p + max(0L, n_gamma)
	primary_params = as.numeric(primary_params)
	if (K < 3L || length(primary_params) != n_params || any(!is.finite(primary_params))) {
		return(list())
	}

	gamma_idx = n_alpha + p + seq_len(n_gamma)
	candidates = list()
	add_gamma = function(label, offsets){
		start = primary_params
		start[gamma_idx] = start[gamma_idx] + offsets
		candidates[[label]] <<- start
	}
	for (offset in c(-3, -1.5, 1.5, 3)) {
		add_gamma(paste0("gamma_joint_", format(offset, trim = TRUE)), rep(offset, n_gamma))
	}
	if (n_gamma > 1L) {
		alternating = rep(c(-2, 2), length.out = n_gamma)
		add_gamma("gamma_alternating", alternating)
		add_gamma("gamma_alternating_reverse", -alternating)
	}

	# Two data-seeded starts broaden the search beyond the hand-picked loading
	# directions. This generator is deliberately local; it never calls
	# set.seed(), runif(), or rnorm().
	seed = .stereotype_multistart_data_seed(X, y)
	for (j in seq_len(2L)) {
		z = .stereotype_multistart_normals(seed + j * 104729, n_params)
		start = primary_params
		start[seq_len(n_alpha)] = start[seq_len(n_alpha)] + .35 * z[seq_len(n_alpha)]
		beta_idx = n_alpha + seq_len(p)
		start[beta_idx] = start[beta_idx] + .5 * z[beta_idx]
		start[gamma_idx] = start[gamma_idx] + 1.5 * z[gamma_idx]
		candidates[[paste0("data_seeded_", j)]] = start
	}
	candidates
}

.stereotype_multistart_nll = function(fit){
	value = suppressWarnings(as.numeric(fit$neg_loglik %||% fit$neg_ll)[1L])
	if (length(value) != 1L || !is.finite(value)) Inf else value
}

# Boundary (saturated) loadings. phi_1 = 0, phi_K = 1 and the interior scores are
# phi_j = sum_{r <= j-2} exp(gamma_r) / (1 + sum_r exp(gamma_r)), so phi is ordered
# by construction and the ordered-score MLE is on the boundary whenever the
# unconstrained scores are not monotone: some gamma combination runs to +-Inf
# (phi_k merged with a neighbor, or with 0 / 1) and its information is ~0.
# That is a nuisance at its boundary, not covariate rank deficiency. Flat
# directions are eigen-directions of the gamma block with eigenvalue <=
# tol * max diag; the reduced information keeps every alpha/beta and the
# remaining gamma directions (TODO-176).
.stereotype_boundary_reduced_information = function(information, n_alpha, p, tol = 1e-6){
	information = (information + t(information)) / 2
	n_par = nrow(information)
	n_gamma = n_par - n_alpha - p
	if (n_gamma < 1L) return(list(information = information, n_flat = 0L))
	ab = seq_len(n_alpha + p)
	gi = n_alpha + p + seq_len(n_gamma)
	eg = eigen(information[gi, gi, drop = FALSE], symmetric = TRUE)
	flat = eg$values <= tol * max(abs(diag(information)))
	if (!any(flat)) return(list(information = information, n_flat = 0L))
	T = matrix(0, n_par, length(ab) + sum(!flat))
	T[ab, ab] = diag(length(ab))
	if (any(!flat)) T[gi, length(ab) + seq_len(sum(!flat))] = eg$vectors[, !flat, drop = FALSE]
	list(information = crossprod(T, information %*% T), n_flat = sum(flat))
}

# Number of intercepts K - 1 from the parameter count (K - 1) + p + (K - 2).
.stereotype_n_alpha = function(information, p){
	as.integer(max(1, (nrow(information) - p + 1) %/% 2))
}

# Variance of beta_T from the boundary-reduced information, or NA when it is not
# positive definite / well conditioned. With no flat loading direction it is the
# C++ ssq_b_1 unchanged.
.stereotype_boundary_ssq_b_1 = function(fit, n_alpha, p){
	information = suppressWarnings(as.matrix(fit$fisher_information))
	if (!length(information) || any(!is.finite(information))) return(suppressWarnings(as.numeric(fit$ssq_b_1)[1L]))
	red = .stereotype_boundary_reduced_information(information, n_alpha, p)
	if (red$n_flat == 0L) return(suppressWarnings(as.numeric(fit$ssq_b_1)[1L]))
	ch = tryCatch(chol(red$information), error = function(e) NULL)
	rc = tryCatch(rcond(red$information), error = function(e) NA_real_)
	if (is.null(ch) || !is.finite(rc) || rc <= sqrt(.Machine$double.eps)) return(NA_real_)
	chol2inv(ch)[n_alpha + 1L, n_alpha + 1L]
}

# Information and (with_se) the variance of beta_T at a fit's own parameters,
# without re-optimizing: fisher_information = observed information (minus the
# log-likelihood Hessian, as the C++ *_with_var fit reports it); ssq_b_j from
# its inverse, with flat loading directions held at the boundary (TODO-176);
# NA when that is not positive definite / well conditioned.
.stereotype_attach_information = function(fit, X, y, n_alpha, with_se = TRUE, weights = NULL){
	if (is.null(fit) || is.null(fit$params) || any(!is.finite(fit$params))) return(fit)
	# weights (v1.1.0-TODO-320): the weighted information of a weighted (bootstrap) refit.
	information = tryCatch(
		if (is.null(weights)) -get_stereotype_logit_hessian_cpp(X, as.numeric(y), as.numeric(fit$params))
		else -get_stereotype_logit_hessian_cpp(X, as.numeric(y), as.numeric(fit$params), weights = as.numeric(weights)),
		error = function(e) NULL)
	if (is.null(information)) return(fit)
	fit$fisher_information = information
	fit$ssq_b_j = NA_real_
	if (with_se && all(is.finite(information))) {
		red = .stereotype_boundary_reduced_information(information, n_alpha, ncol(X))
		ch = tryCatch(chol(red$information), error = function(e) NULL)
		rc = tryCatch(rcond(red$information), error = function(e) NA_real_)
		if (!is.null(ch) && is.finite(rc) && rc > sqrt(.Machine$double.eps)) {
			fit$ssq_b_j = chol2inv(ch)[n_alpha + 1L, n_alpha + 1L]
		}
	}
	fit
}

# v1.0.6-TODO-119: centre and scale the covariate columns (all but column 1 =
# treatment) before any stereotype fit, using the same rule as the other ordinal
# classes (ordinal_center_scale_plan(): nothing changes when every column is
# already well scaled). The C++ solver's convergence test is not scale-aware:
# with age x 1000 every covariate was dropped and the estimate was NA, and the
# raw colon data gave beta_T 0.443 against 0.475 on scaled data. The stereotype
# model logit_j = alpha_j + phi_j x'beta is closed under x -> (x - m) / sc (alpha_j
# absorbs phi_j m'beta, beta_s = beta * sc), so the fitted model, beta_T, its SE
# and every likelihood statistic are unchanged; only the nuisance alpha / beta
# are reparameterized. ordinal_fit_scaled()'s linear map cannot be used here:
# the alpha shift depends on the loadings phi(gamma). Scaling the design once
# is exact because every stereotype fit starts from data-only starts (no warm
# start crosses fits, TODO-175/178) and the only fixed parameters are beta_T
# and the loadings gamma, which the map leaves unchanged.
.stereotype_center_scale_design = function(X){
	if (!is.matrix(X) || ncol(X) < 2L) return(X)
	plan = ordinal_center_scale_plan(X)
	if (is.null(plan)) return(X)
	sweep(sweep(X, 2L, plan$m, "-"), 2L, plan$sc, "/")
}

.stereotype_full_data_multistart = function(
	X, y, primary_fit, estimate_only, fit_is_usable,
	fit_cpp = fast_stereotype_logit_cpp,
	fit_with_var_cpp = fast_stereotype_logit_with_var_cpp,
	improvement_tol = 1e-6
){
	primary_nll = .stereotype_multistart_nll(primary_fit)
	candidates = .stereotype_multistart_candidates(primary_fit$params, X, y)
	# Adjacent-category start: all loadings fixed at gamma = 0 (equally spaced
	# phi), then released. The other candidates are offsets of the primary fit;
	# the cold primary (beta = 0, where the loadings carry no information) walks a
	# loading to +-Inf at a non-optimal stationary point in 39/40 null fits at
	# n = 200 (median 2.4, max 12.2 neg-loglik units above the MLE), and offsets
	# around that point never leave its basin (TODO-176).
	K = length(sort(unique(y)))
	n_alpha = K - 1L
	if (K >= 3L && length(primary_fit$params) == n_alpha + ncol(X) + (K - 2L)) {
		gamma_idx = n_alpha + ncol(X) + seq_len(K - 2L)
		adjcat = tryCatch(
			fit_cpp(X, y, fixed_idx = gamma_idx, fixed_values = rep(0, K - 2L), estimate_only = TRUE),
			error = function(e) NULL
		)
		if (!is.null(adjcat) && all(is.finite(adjcat$params))) {
			candidates = c(list(adjcat_two_stage = as.numeric(adjcat$params)), candidates)
		}
	}
	best_screen = NULL
	best_label = "primary"
	best_start = NULL
	best_nll = primary_nll
	n_tried = 1L

	for (label in names(candidates)) {
		n_tried = n_tried + 1L
		candidate = tryCatch(
			fit_cpp(
				X, y,
				smart_cold_start = FALSE,
				warm_start_params = candidates[[label]],
				warm_start_fisher_info = NULL,
				estimate_only = TRUE
			),
			error = function(e) NULL
		)
		if (is.null(candidate) || !fit_is_usable(candidate, require_standard_error = FALSE)) next
		candidate_nll = .stereotype_multistart_nll(candidate)
		if (candidate_nll < best_nll - improvement_tol) {
			best_screen = candidate
			best_label = label
			best_start = candidates[[label]]
			best_nll = candidate_nll
		}
	}

	selected = primary_fit
	selected_label = "primary"
	if (!is.null(best_screen)) {
		if (estimate_only) {
			best_screen$ssq_b_j = NA_real_
			selected = best_screen
			selected_label = best_label
		} else {
			candidate_full = tryCatch(
				fit_with_var_cpp(
					X, y,
					smart_cold_start = FALSE,
					warm_start_params = best_start,
					warm_start_fisher_info = NULL
				),
				error = function(e) NULL
			)
			if (!is.null(candidate_full)) {
				candidate_full$ssq_b_j = .stereotype_boundary_ssq_b_1(candidate_full, n_alpha, ncol(X))
				lik_fit = tryCatch(
					fit_cpp(
						X, y,
						warm_start_params = candidate_full$params,
						warm_start_fisher_info = candidate_full$fisher_information,
						estimate_only = TRUE
					),
					error = function(e) NULL
				)
				candidate_full$neg_loglik = .stereotype_multistart_nll(lik_fit)
				if (
					fit_is_usable(candidate_full, require_standard_error = TRUE) &&
					.stereotype_multistart_nll(candidate_full) < primary_nll - improvement_tol
				) {
					selected = candidate_full
					selected_label = best_label
				}
			}
		}
	}

	selected$multistart_n_tried = n_tried
	selected$multistart_selected_start = selected_label
	selected$multistart_primary_neg_loglik = primary_nll
	selected$multistart_improvement = max(0, primary_nll - .stereotype_multistart_nll(selected))
	selected
}

# Delta-constrained null refit from deterministic, data-only starts (TODO-175).
# The constrained profile has a branch per sign of beta_T (the loadings saturate
# at gamma ~ -13 for beta_T > 0 and ~ +13 for beta_T < 0), plus occasional extra
# optima, so a single start -- in particular the previous delta's null fit,
# which the warm-start chain used to pass in -- can land on the wrong branch and
# make p(delta) depend on which deltas were evaluated before. Starts, in order:
# the full fit with the treatment coordinate at delta (nudged by 1e-3: started
# exactly at an optimum the C++ takes no step and reports converged = FALSE),
# a cold start, an adjacent-category two-stage start, then the full-data
# multistart offsets of the first start. A
# later start wins only on a neg-loglik improvement > improvement_tol, so ties
# (e.g. at delta = 0, where the loadings are not identified) keep the full fit's
# loadings. `fit_one(start)` returns a usable fit with $neg_loglik or NULL;
# start = NULL means a cold start. `extra_starts` (data-only, e.g. the observed
# null fit for a parametric-bootstrap replicate) go after the cold start. The
# caller's warm start is never used.
.stereotype_null_refit_multistart = function(fit_one, full_params, j, delta, X, y, extra_starts = list(),
	improvement_tol = 1e-6, fit_cpp = fast_stereotype_logit_cpp){
	full_start = as.numeric(full_params) + 1e-3
	full_start[j] = delta
	extra_starts = lapply(extra_starts, function(st){ st = as.numeric(st); st[j] = delta; st })
	# Adjacent-category start (TODO-176's two-stage start, constrained): the
	# null fit with the loadings fixed at gamma = 0 (equally spaced phi), then
	# released. Offsets of the full fit stay on the full fit's beta_T-sign
	# branch and the cold start does not always leave it: n = 200 null rep 25,
	# full beta_T -0.26, delta = 0.375: full-fit offsets 271.449, cold 271.449,
	# this start 269.740.
	K = length(sort(unique(y)))
	n_alpha = K - 1L
	adjcat = NULL
	if (K >= 3L && length(full_start) == n_alpha + ncol(X) + (K - 2L)) {
		gamma_idx = n_alpha + ncol(X) + seq_len(K - 2L)
		adjcat = tryCatch(
			fit_cpp(X, y, fixed_idx = c(j, gamma_idx), fixed_values = c(delta, rep(0, K - 2L)), estimate_only = TRUE),
			error = function(e) NULL
		)
		adjcat = if (!is.null(adjcat) && all(is.finite(adjcat$params))) list(adjcat_two_stage = as.numeric(adjcat$params)) else NULL
	}
	starts = c(list(full = full_start, cold = NULL), adjcat, extra_starts,
		lapply(.stereotype_multistart_candidates(full_start, X, y), function(st){ st[j] = delta; st }))
	best = NULL
	best_nll = Inf
	for (k in seq_along(starts)) {
		fit = fit_one(starts[[k]])
		if (is.null(fit)) next
		nll = .stereotype_multistart_nll(fit)
		if (!is.finite(nll)) next
		if (is.null(best) || nll < best_nll - improvement_tol) {
			best = fit
			best_nll = nll
		}
	}
	best
}

OrdinalStereotypeLikelihoodSource = list(
	public = list(
		# @description Initialize inference for the stereotype logit model; see
		#   \code{\link[EDI:InferenceOrdinalStereotypeLogitRegr]{InferenceOrdinalStereotypeLogitRegr}}
		#   for the model form. Does not fit the model; the fit is deferred to the
		#   first call to \code{compute_estimate()} or a method that requires it.
		# @param des_obj A completed \code{Design} object with an ordinal response.
		# @param model_formula   Optional formula for covariate adjustment.
		# @param verbose Whether to print progress messages.
		# @param harden Whether to apply robustness measures.
		# @param smart_cold_start_default Whether to use smart cold starts.
		initialize = function(des_obj, verbose = FALSE, harden = TRUE, model_formula = NULL, smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, harden = harden, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		# @description Recomputes the treatment estimate under subject/block-level
		#   bootstrap weights (Bayesian-bootstrap or nonparametric-bootstrap draw
		#   weights). Refits the full stereotype model, the \eqn{\phi_k} category
		#   scores included, by weighted maximum likelihood
		#   (\code{fast_stereotype_logit_cpp(weights = )}) on the design columns
		#   the full fit kept, started from the full fit's parameters, with the
		#   same deterministic multistart and usability rule as the full fit. No
		#   standard error is computed (\code{s_beta_hat_T} is always \code{NA});
		#   a weighted fit that fails or is unusable gives \code{NA}.
		# @param subject_or_block_weights Subject-, block-, cluster-, or matched-set
		#   bootstrap weights.
		# @param estimate_only If \code{TRUE}, compute only the weighted point
		#   estimate.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			stereotype_weighted_bootstrap_estimate(self, private, subject_or_block_weights)
		}
	),
	private = list(
		supports_likelihood_tests = function(){ TRUE },
		# v1.1.0-TODO-320 (DECISION-v1.1.0-TODO-320 (a)): the weighted hook refits this
		# class's own stereotype model (phi re-estimated) with the native weighted kernel,
		# so the Bayesian bootstrap is offered again (it was disabled while the hook fitted
		# a cumulative-logit surrogate; confirmation pending, DECISION-v1.1.0-TODO-320c).
		supports_bayesian_bootstrap = function() TRUE,
		best_Xmm_colnames = NULL,
		# The full fit's parameters (on the centred/scaled design) and kept design
		# columns, for the weighted (bootstrap) refit. Not in cached_values: the
		# weighted-refit isolation wrapper rolls cached_values back after each draw.
		weighted_refit_anchor = NULL,
		get_complexity_tier = function() "heavy",
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-6; DECISION-v1.1.0-TODO-300g): the score
		# randomization hook read by the shared compute_score_rand_pval(). With covariates that determine phi in the
		# null fit (treatment dropped): r_i = phi_{y_i} - sum_k phi_k p_ik. Otherwise (no covariates; null fit not
		# stationary; phi information not positive definite; an interior phi_k with standard error above 0.5) the
		# maximum standardized score over phi, returned as a matrix R with T(w) = ||R' w||^2 (about a Pearson
		# chi-square of w by y). stereotype_null_rand_scores_cpp(); see ordinal_rand_score_stereotype().
		rand_score_residuals = function() ordinal_rand_score_cached(private, "stereotype",
			function() ordinal_rand_score_stereotype(private)),
		# The |beta_T| <= 10 ceiling on a bare estimate. Every fit, the weighted bootstrap refit
		# included (v1.1.0-TODO-320), is classified by stereotype_classify_fit() below; this
		# predicate is kept for callers that hold only an estimate.
		stereotype_treatment_estimate_is_usable = function(beta){
			beta = suppressWarnings(as.numeric(beta)[1L])
			is.finite(beta) && abs(beta) <= 10
		},
		stereotype_fit_is_usable = function(fit, require_standard_error = FALSE, check_treatment = TRUE, fixed_idx = NULL, require_information_pd = TRUE){
			isTRUE(private$stereotype_classify_fit(fit, require_standard_error = require_standard_error,
				check_treatment = check_treatment, fixed_idx = fixed_idx,
				require_information_pd = require_information_pd)$usable)
		},
		# optimizer_diagnostics_report.md TODO-3 (v1.1.0-TODO-3): the stereotype acceptance rule as an
		# edi_classify_fit() policy, verdict for verdict the former class-local guard:
		# - converged required; no iteration-cap or gradient check (the kernel can report
		#   converged = FALSE exactly at an optimum, handled where the fits are made);
		# - the treatment coefficient b[1] finite with |b[1]| <= 10 (unless check_treatment = FALSE);
		# - fisher_information only, and optional: absent, the information checks are skipped;
		#   present, it must be square and finite (its dimension is the parameter count, not length(b));
		# - require_information_pd = FALSE: this fit is only ever going to
		#   supply a neg_loglik value (a parametric-bootstrap LR replicate's
		#   full/unconstrained refit -- see simulate_under_lik_null() below),
		#   never a variance/SE. The stereotype model's gamma (loading)
		#   parameters are a textbook Davies-type non-regular case: they are
		#   NOT identified when the treatment coefficient beta is at/near
		#   zero -- exactly the neighborhood every null-simulated bootstrap
		#   replicate's true DGP sits in, so the Fisher information is
		#   expected to be near-singular in the gamma directions on this
		#   refit, not a sign of a broken fit;
		# - unconstrained fit: a saturated loading is a boundary MLE, not a
		#   failed fit -- check the information with its flat loading
		#   directions held at the boundary (TODO-176). Owner ruling
		#   2026-10-31: a treatment-only fit (`~ 1`, or every covariate
		#   dropped) at the boundary is reported non-estimable instead: its
		#   2 x K table is nearly saturated and the Wald SE is ~25% too
		#   small there (null size 9.3% at n = 200);
		# - conditioning on the correlation scaling (dependence between directions, not units);
		# - the SE from ssq_b_j (else ssq_b_1) only, never derived from the information.
		stereotype_classify_fit = function(fit, require_standard_error = FALSE, check_treatment = TRUE, fixed_idx = NULL, require_information_pd = TRUE){
			edi_classify_fit(fit, j_treat = 1L,
				policy = edi_fit_usability_policy(
					max_abs_treatment_coef = 10,
					require_iteration_cap_clear = FALSE,
					require_finite_gradient = FALSE,
					check_all_coefficients = FALSE,
					information_required = FALSE,
					check_information_dimension = FALSE,
					conditioning = "correlation",
					reduce_information = function(information, mod){
						n_b = length(mod$b)
						reduced = .stereotype_boundary_reduced_information(
							information, .stereotype_n_alpha(information, n_b), n_b)
						if (reduced$n_flat == 0L) return(information)
						if (n_b < 2L) return("loading_boundary_treatment_only")
						reduced$information
					},
					information_fields = "fisher_information",
					variance_fields = c("ssq_b_j", "ssq_b_1"),
					variance_from_information = FALSE
				),
				require_variance = require_standard_error, check_treatment = check_treatment,
				fixed_idx = fixed_idx, require_information_pd = require_information_pd,
				optimizer = "stereotype_logit_multistart")
		},
		# The observed randomization statistic is the class's own estimate: the
		# workers compute every draw with compute_estimate() (full generate_mod(),
		# column selection and multistart), so t must be the same estimator.
		# Before TODO-178 this hook refit single-start from the object's warm
		# start and then wrote its "params" result back as the warm start; later
		# fits on the object (the SE fit, bootstrap draws, likelihood null refits)
		# then started from it and could land in another optimum or fail
		# (compute_estimate(estimate_only = FALSE) NA after a randomization p).
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			beta = self$compute_estimate(estimate_only = estimate_only)
			if (is.null(beta)) NA_real_ else as.numeric(beta)[1L]
		},
		supports_reusable_bootstrap_worker = function(){
			TRUE
		},
		get_bootstrap_worker_spec = function(){
			private$shared(estimate_only = FALSE)
			list(
				X_full = .stereotype_center_scale_design(private$build_design_matrix()),
				best_X_cols = private$best_Xmm_colnames,
				fit_fun = function(X_fit, keep){
					K = length(sort(unique(private$y)))
					n_params = (K - 1L) + ncol(X_fit)
					if (K >= 3) n_params = n_params + (K - 2L)
					# Cold start (TODO-178): a draw's fit is a function of the
					# draw only, never of a warm start another procedure wrote.
					res = fast_stereotype_logit_cpp(
						X_fit, private$y,
						warm_start_params = NULL,
						warm_start_fisher_info = NULL
					)
					# Same deterministic multistart as generate_mod() (v1.0.6-TODO-119):
					# with the centred/scaled design a lone cold start can stop in a
					# worse local optimum (b_T 1.93, nll 178.99 vs the class's 3.32,
					# nll 171.84 on the reference fixture), so the worker would not
					# reproduce the class estimator.
					if (!is.null(res) && !is.null(res$params) && all(is.finite(res$params))) {
						res = .stereotype_full_data_multistart(
							X = X_fit, y = private$y, primary_fit = res,
							estimate_only = TRUE, fit_is_usable = private$stereotype_fit_is_usable
						)
					}
					res$ssq_b_j = NA_real_
					if (!private$stereotype_fit_is_usable(res)) return(NULL)
					res
				}
			)
		},
		generate_mod = function(estimate_only = FALSE){
			private$cached_values$generate_mod_nonestimable_reason = NULL
			X_full = .stereotype_center_scale_design(private$build_design_matrix())
			# Owner ruling 2026-11-08: with 3+ categories a treatment-only fit
			# (`~ 1`, or every covariate dropped) is always non-estimable. The
			# model is then saturated in the 2 x K table and the loadings are not
			# identified at beta_T = 0, so the tests are not chi-square(1)
			# (15-21% Type-I error even at n = 1000).
			K_levels = length(unique(private$y))
			treatment_only_not_identified = function(){
				private$weighted_refit_anchor = NULL
				private$cached_values$likelihood_test_context = NULL
				private$cached_values$generate_mod_nonestimable_reason = "stereotype_treatment_only_fit_not_identified"
				NULL
			}
			if (K_levels >= 3L && ncol(X_full) <= 1L) return(treatment_only_not_identified())
			attempt = private$fit_with_hardened_qr_column_dropping(implicit_intercept = TRUE,
				X_full = X_full,
				required_cols = 1L,
				fit_fun = function(X_fit){
					K = length(sort(unique(private$y)))
					# One estimator for both modes (TODO-178): a cold primary fit,
					# the deterministic multistart, the lowest neg-loglik wins, and
					# only then the information at the selected parameters. The
					# primary fit always starts cold, so the estimate is a function
					# of the data only, whatever warm start earlier procedures left
					# on the object. Before, estimate_only = TRUE kept a screening
					# fit without an information matrix (so the loading-boundary
					# and PD checks never ran: 38/40 `~ 1` null fits finite vs 5/40
					# with estimate_only = FALSE), and estimate_only = FALSE kept
					# the C++ fit's early stop (up to 0.007 off in beta_T) because
					# its neg-loglik came from a further-iterated refit. Workers
					# (randomization, bootstrap) use estimate_only = TRUE, so the
					# draws and the reported estimate now agree.
					res = fast_stereotype_logit_cpp(
						X_fit, private$y,
						warm_start_params = NULL,
						warm_start_fisher_info = NULL,
						estimate_only = TRUE
					)
					sel = .stereotype_full_data_multistart(
						X = X_fit,
						y = private$y,
						primary_fit = res,
						estimate_only = TRUE,
						fit_is_usable = private$stereotype_fit_is_usable
					)
					.stereotype_attach_information(sel, X_fit, private$y, K - 1L, with_se = !estimate_only)
				},
				fit_ok = function(mod, X_fit, keep){
					private$stereotype_fit_is_usable(mod, require_standard_error = !estimate_only)
				}
			)
			if (K_levels >= 3L && ncol(attempt$X) <= 1L) return(treatment_only_not_identified())
			# fit_with_hardened_qr_column_dropping() falls back to its best/last
			# attempt even when NO candidate ever satisfied fit_ok (e.g. every
			# column-dropped refit still diverges under quasi-separation) --
			# see its own comment. Re-check usability here so a fit the
			# stereotype_fit_is_usable() guard has already flagged as unusable
			# (the |beta| <= 10 divergence ceiling, an unfinished info matrix,
			# etc.) is never silently accepted as the point estimate.
			# optimizer_diagnostics_report.md TODO-3: classify the fit the walk settled on, record it for
			# get_last_fit_diagnostics(), and name a rejection "stereotype_logit_<code>"
			# (DECISION-v1.1.0-TODO-3a; it was the generic "model_fit_unavailable").
			classification = private$stereotype_classify_fit(attempt[["fit"]], require_standard_error = !estimate_only)
			private$solver_diagnostics_record(classification)
			if (!isTRUE(classification$usable)) {
				attempt["fit"] = list(NULL)
				private$cached_values$generate_mod_nonestimable_reason = private$solver_nonestimable_reason("stereotype_logit", classification)
			}
			if (!is.null(attempt[["fit"]])){
				# No "params" warm start is written: nothing in this class reads one
				# (every fit starts from data-only starts, TODO-175/178). The weighted
				# bootstrap refit starts from this fit (v1.1.0-TODO-320): it is a function of
				# the data only.
				private$best_Xmm_colnames = setdiff(colnames(attempt$X), "treatment")
				private$weighted_refit_anchor = list(params = as.numeric(attempt[["fit"]]$params), X_colnames = colnames(attempt$X))
				if (!estimate_only) {
					n_alpha = length(sort(unique(private$y))) - 1L
					private$cached_values$likelihood_test_context = list(
						X = attempt$X,
						j_treat = as.integer(n_alpha + 1L),
						full_params = attempt[["fit"]]$params,
						full_neg_loglik = attempt[["fit"]]$neg_loglik
					)
				} else {
					private$cached_values$likelihood_test_context = NULL
				}
				list(
					b = c(0, attempt[["fit"]]$b[1]),
					ssq_b_2 = attempt[["fit"]]$ssq_b_j,
					multistart_n_tried = attempt[["fit"]]$multistart_n_tried,
					multistart_selected_start = attempt[["fit"]]$multistart_selected_start,
					multistart_primary_neg_loglik = attempt[["fit"]]$multistart_primary_neg_loglik,
					multistart_improvement = attempt[["fit"]]$multistart_improvement
				)
			} else {
				private$weighted_refit_anchor = NULL
				private$cached_values$likelihood_test_context = NULL
				NULL
			}
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx)) return(NULL)
			X_fit = ctx$X
			y = as.numeric(private$y)
			j_treat = as.integer(ctx$j_treat)
			full_fit = list(params = ctx$full_params, neg_loglik = ctx$full_neg_loglik)
			list(
				X = X_fit, y = y, j = j_treat,
				K = length(sort(unique(y))),
				full_fit = full_fit,
				fit_null = function(delta, start = NULL){
					# `start` (the warm-start chain's previous null fit) and the
					# object's warm Fisher are ignored on purpose: the refit must
					# be a function of (data, delta) only (TODO-175). See
					# .stereotype_null_refit_multistart() for the starts.
					fit_from = function(st){
						res = tryCatch(
							fast_stereotype_logit_cpp(
								X_fit, y,
								fixed_idx = j_treat, fixed_values = delta,
								warm_start_params = st,
								warm_start_fisher_info = NULL,
								smart_cold_start = private$smart_cold_start_default
							),
							error = function(e) NULL
						)
						# require_information_pd = FALSE: this null refit, like the
						# parametric-bootstrap null refit below, is only ever
						# consumed for its neg_loglik (see the returned list) --
						# never a variance/SE. Same Davies-type non-identification
						# near beta_T=0 documented on stereotype_fit_is_usable()
						# applies equally here on real data, not just simulated
						# bootstrap replicates. Before this fix the PD gate
						# defaulted to TRUE here (inconsistent with the bootstrap
						# path), spuriously marking this refit unusable and
						# returning NA for compute_lik_ratio_two_sided_pval on
						# ~2/3 of real fits (200/300 in a direct reproduction).
						if (!private$stereotype_fit_is_usable(res, check_treatment = FALSE, fixed_idx = j_treat, require_information_pd = FALSE)) return(NULL)
						list(params = as.numeric(res$params), neg_loglik = as.numeric(res$neg_loglik))
					}
					# Multi-start: the delta-constrained refit is multimodal. A
					# cold (or otherwise poor) start can stall in a much worse local
					# optimum -- e.g. neg_loglik 131.3 vs the full fit's 118.9 even at
					# delta = the MLE itself -- which inflates the LR statistic at the
					# point estimate, drives the bootstrap p-value there below alpha,
					# and makes compute_lik_ratio_bootstrap_confidence_interval()
					# collapse to the zero-width c(est, est).
					.stereotype_null_refit_multistart(fit_from, ctx$full_params, j_treat, delta, X_fit, y)
				},
				extract_start = function(fit){ as.numeric(fit$params) },
				score = function(fit){
					get_stereotype_logit_score_cpp(X_fit, y, as.numeric(fit$params))
				},
				observed_information = function(fit){
					-get_stereotype_logit_hessian_cpp(X_fit, y, as.numeric(fit$params))
				},
				# Per-unit log-likelihood scores, observed information and bread in the kernel's parameterization at
				# fit$params (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-18).
				sandwich_parts = function(fit){
					get_stereotype_logit_sandwich_parts_cpp(X_fit, y, as.numeric(fit$params))
				},
				fisher_information = function(fit){
					fit$fisher_information %||% (-get_stereotype_logit_hessian_cpp(X_fit, y, as.numeric(fit$params)))
				},
				information = function(fit){
					fit$information %||% fit$fisher_information %||% (-get_stereotype_logit_hessian_cpp(X_fit, y, as.numeric(fit$params)))
				},
				neg_loglik = function(fit){ as.numeric(fit$neg_loglik) }
			)
		},
		supports_lik_ratio_param_bootstrap = function() TRUE,
		simulate_under_lik_null = function(spec, delta, null_fit){
			params_null = as.numeric(null_fit$params)
			n_params    = length(params_null)
			K           = as.integer(spec$K)
			n_alpha     = K - 1L
			n_gamma     = K - 2L
			p           = n_params - n_alpha - n_gamma
			X_fit       = spec$X
			j           = spec$j
			n           = nrow(X_fit)
			if (p < 1L) return(NULL)

			alphas = params_null[seq_len(n_alpha)]
			betas  = params_null[(n_alpha + 1L):(n_alpha + p)]
			gammas = params_null[n_alpha + p + seq_len(n_gamma)]

			eg   = exp(gammas)
			seg  = sum(eg)
			phi  = c(0, cumsum(eg) / (1 + seg), 1)

			eta  = as.numeric(X_fit %*% betas)
			y_sim = integer(n)
			for (i in seq_len(n)){
				logits = c(0, alphas + phi[seq(2L, K)] * eta[i])
				logits = logits - max(logits)
				cat_p = exp(logits)
				s = sum(cat_p)
				y_sim[i] = if (is.finite(s) && s > 0) sample.int(K, 1L, prob = cat_p / s) else 1L
			}
			if (length(unique(y_sim)) < K) return(NULL)

			# Data-only starts (TODO-175): the replicate's fits never read the
			# object's warm start, which other procedures (randomization,
			# earlier refits) may have written.
			replicate_usable = function(f, require_standard_error = FALSE){
				private$stereotype_fit_is_usable(f, require_information_pd = FALSE)
			}
			full = tryCatch(
				fast_stereotype_logit_cpp(
					X = X_fit, y = y_sim,
					estimate_only = FALSE,
					warm_start_params = params_null,
					warm_start_fisher_info = NULL
				),
				error = function(e) NULL
			)
			# require_information_pd = FALSE: this refit (and its fit_null below)
			# feed only into neg_loglik() for the LR statistic, never a
			# variance/SE -- see stereotype_fit_is_usable()'s own comment on
			# this flag for why the gamma-direction near-singularity expected
			# here (data simulated under H0: beta = 0) doesn't invalidate the
			# refit.
			if (!replicate_usable(full)) return(NULL)
			# The replicate's unconstrained fit gets the same multistart as the
			# observed full fit, so its LR statistic is not deflated by a full
			# fit that stopped short of the optimum its null refit can reach.
			full = .stereotype_full_data_multistart(
				X = X_fit, y = y_sim, primary_fit = full,
				estimate_only = TRUE, fit_is_usable = replicate_usable
			)
			list(
				full_fit = full,
				fit_null = function(d, start = NULL){
					fit_from = function(ws2){
						f2 = tryCatch(
							fast_stereotype_logit_cpp(
								X = X_fit, y = y_sim,
								estimate_only = FALSE,
								warm_start_params = ws2,
								warm_start_fisher_info = NULL,
								fixed_idx = j, fixed_values = d
							),
							error = function(e) NULL
						)
						if (!private$stereotype_fit_is_usable(f2, check_treatment = FALSE, fixed_idx = j, require_information_pd = FALSE)) return(NULL)
						f2
					}
					# Same deterministic multistart as get_likelihood_test_spec()'s
					# fit_null(), from this replicate's own full fit, plus the
					# observed null fit the replicate was simulated from; `start`
					# is ignored.
					.stereotype_null_refit_multistart(fit_from, full$params, j, d, X_fit, y_sim,
						extra_starts = list(observed_null = params_null))
				},
				neg_loglik = function(fit) as.numeric(fit$neg_loglik %||% fit$neg_ll)
			)
		},
				build_design_matrix = function(){
			X_cov = private$get_X()
			if (is.null(X_cov) || ncol(X_cov) == 0) {
				X = matrix(private$w, ncol = 1L)
				colnames(X) = "treatment"
			} else {
				X = cbind(treatment = private$w, X_cov)
			}
			X
		}
	)
)

#' Stereotype Logit Regression Inference for Ordinal Responses
#'
#' Fits Anderson's (1984) stereotype logit model for ordinal responses (see
#' \code{\link{fast_stereotype_logit_cpp}} for the full reduced-rank
#' multinomial-softmax formula and reparameterization): a single linear
#' predictor \eqn{\eta_i = \beta_T W_i + X_i^\top \gamma} is scaled by a
#' category-specific \strong{score} \eqn{\phi_k \in [0,1]} (jointly estimated,
#' monotone in \eqn{k}) in a softmax over all \eqn{K} categories, rather than
#' assuming a single proportional/parallel effect across cuts as
#' \code{\link[EDI:InferenceOrdinalContRatioRegr]{InferenceOrdinalContRatioRegr}}/
#' \code{\link[EDI:InferenceOrdinalKKCondAdjCatLogitRegr]{InferenceOrdinalKKCondAdjCatLogitRegr}}
#' do. This makes the stereotype model a genuinely more flexible
#' (multinomial-logit-like, reduced-rank) alternative to the standard
#' proportional-odds/adjacent-category/continuation-ratio ordinal families,
#' at the cost of a less directly interpretable treatment coefficient
#' (\eqn{\beta_T} enters multiplicatively through the \eqn{\phi_k} scores
#' rather than as a single additive log-odds-ratio). \code{likelihood_tier =
#' "full"}: likelihood-ratio, score, gradient, and Wald tests are all
#' available when the model converges, plus parametric-likelihood-bootstrap
#' calibration of the likelihood-ratio test.
#'
#' \strong{\code{compute_pval(procedure = edi_asymp(test = "lik_ratio"))} can be
#' anti-conservative at small \eqn{n}.} The stereotype model's category-score
#' parameters \eqn{\phi_k} are a Davies (1977) non-regular case, not identified
#' when \eqn{\beta_T} is at/near zero -- exactly the neighborhood every null
#' hypothesis test sits in -- so the LR statistic's null distribution need not
#' be the chi-square(1) this method assumes. The size of the problem depends
#' on the constrained refit: before 2026-09-21 the delta-constrained refit
#' started cold and could stall in a much worse local optimum (e.g.
#' neg-log-likelihood 131.3 vs the full fit's 118.9 at \eqn{\delta} equal to
#' the MLE itself), which inflated the LR statistic and produced ~18-23\%
#' Type-I error at \eqn{n = 100}; it also collapsed the bootstrap and
#' inverted-LR confidence intervals to zero width. The refit now also starts
#' from the full-fit parameters and keeps the better fit. Measured after that
#' change (400 simulated null datasets, 5 response categories, a continuous
#' covariate): about 6.5\% Type-I error and 0.93 confidence-interval coverage
#' at \eqn{n = 100}, with no zero-width intervals, and about 13\% Type-I error
#' at \eqn{n = 50} with 3 categories (169 converged fits). Part of the
#' small-sample excess comes from the likelihood being multimodal: in a few
#' percent of \eqn{n = 50} fits the reported point estimate sits at a local
#' optimum whose likelihood is below that of another optimum, which makes the
#' LR statistic at the estimate positive rather than zero. Since 2026-10-08
#' the ordinary full-data fit screens deterministic and data-seeded local
#' starts and keeps the lowest converged negative log-likelihood. Since EDI
#' 1.0.5 every fit starts only from deterministic, data-only starts (never
#' from a previous fit on the object), and randomization and bootstrap draws
#' use exactly the same estimator as the reported estimate, so all results
#' are functions of the data (and draws) only, not of the order in which
#' methods were called.
#' Re-measured with that change (EDI 1.0.5 null study, 400 datasets per
#' cell, nominal 5\%): 12.9\% Type-I error at \eqn{n = 100} with 5
#' categories (11.5\% even with 41 starts and every fit kept, with
#' non-uniform null p-values), so with this many parameters the chi-square(1)
#' reference is anti-conservative at that \eqn{n}; about 5-6\% at
#' \eqn{n = 50} with 3 categories. In those runs 30-38\% of fits were
#' reported non-estimable by the fit-usability check, and in roughly 10-12\%
#' of the reported results the rank-deficiency fallback had dropped the
#' covariate, leaving a treatment-only model. Both came from the category
#' loadings: the ordered-score MLE is often on the boundary (a loading merged
#' with a neighboring category), where the information has a flat loading
#' direction, and the cold start (at \eqn{\beta = 0}, where the loadings
#' carry no information) usually stopped at such a point short of the MLE.
#' Since EDI 1.0.5 the full-data fit also starts from the adjacent-category
#' fit (all loadings equally spaced, then released), and a covariate-adjusted
#' fit whose loadings are on the boundary is accepted, with the treatment
#' standard error taken from the information with the flat loading
#' directions held at the boundary. Covariates are then dropped only for real
#' rank deficiency. In a null study (\eqn{n = 200}, 4 categories, two
#' covariates) this kept both covariates in 40 of 40 fits (5 before) with no
#' non-estimable fits, and gave 5.8\% Wald Type-I error over 400 datasets.
#' With 3 or more response categories, a treatment-only fit (formula
#' \code{~ 1}, or every covariate dropped) is always reported non-estimable
#' (reason \code{stereotype_treatment_only_fit_not_identified}). With a single
#' binary regressor the model is saturated in the \eqn{2 \times K} table and
#' the loadings are not identified at \eqn{\beta_T = 0}, so its Wald,
#' likelihood-ratio, score and gradient tests are not calibrated (15-21\%
#' Type-I error even at \eqn{n = 1000}). Use a covariate-adjusted formula,
#' or a class such as \code{InferenceOrdinalPropOddsRegr} for an unadjusted
#' analysis.
#'
#' \strong{Score test at small n.} With a covariate-adjusted formula the
#' score test rejects too often in small samples (10\% to 12\% at a nominal
#' 5\% with n = 50 in the first calibration campaign, 2026-11-09-8c32d060,
#' provisional, against up to about 9\% for Wald), because the loadings are
#' weakly identified near \eqn{\beta_T = 0} and the null information is
#' unreliable. The excess shrinks with n (about 6-7\% at n = 200). Prefer the
#' Wald (default) or likelihood-ratio test and intervals at small n.
#'
#' The delta-constrained null refits behind the likelihood-ratio, score and
#' gradient tests and their confidence intervals also start only from
#' deterministic starts: the full fit with \eqn{\beta_T = \delta}, a cold
#' start, the adjacent-category two-stage start and fixed offsets of the
#' loadings, keeping the lowest negative log-likelihood. Before EDI 1.0.5 they
#' started from the previous \eqn{\delta}'s refit, so a p-value could depend on
#' which values of \eqn{\delta} had been tested earlier on the same object.
#' Two limitations remain. At \eqn{\delta = 0} the loadings are not
#' identified, so the score statistic there depends on which of the equally
#' good loadings the refit returns. And the constrained optimum can switch
#' between branches (one per sign of \eqn{\beta_T}) as \eqn{\delta} moves, so
#' the score p-value can jump, the score and likelihood-ratio p-values need not
#' be monotone in \eqn{\delta}, and the set of accepted \eqn{\delta} need not be
#' an interval. The likelihood-ratio confidence interval is the most reliable
#' interval for this class.
#' For small samples,
#' prefer the better-calibrated alternatives on this class:
#' \code{compute_pval(procedure = edi_param_bootstrap())} (parametric-bootstrap
#' calibration via the class's own null simulation; ~6-7\% Type-I error) and
#' the cheaper \code{compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett"))}
#' (Monte-Carlo Bartlett correction; ~4\% Type-I error); those two figures
#' predate the refit change and were not re-measured. Both are
#' roughly 20-40x slower per call than the raw chi-square test (a fresh
#' bootstrap/Monte-Carlo refit at every delta candidate). Of the two, only the
#' Bartlett p-value is excluded from this package's own routine comprehensive
#' test suite (its \code{bartlett_pval} entry in
#' \code{comprehensive_slow_paths.R}); the likelihood-ratio bootstrap p-value
#' is not listed there.
#' The \code{edi_asymp(test = "lik_ratio")} p-value
#' itself is left unchanged (not silently recalibrated) to avoid an
#' undocumented behavior change to an existing procedure's contract.
#' Bayesian-bootstrap draws refit this stereotype model, category scores
#' included, by weighted maximum likelihood (see
#' \code{compute_estimate_with_bootstrap_weights()}).
#'
#' @references Anderson, J. A. (1984). "Regression and Ordered Categorical
#'   Variables." \emph{Journal of the Royal Statistical Society, Series B},
#'   46(1), 1-30, \doi{10.1111/j.2517-6161.1984.tb01276.x}, for the
#'   stereotype logit model.
#'
#' @seealso \code{\link[EDI:InferenceOrdinalContRatioRegr]{InferenceOrdinalContRatioRegr}}
#'   for a proportional (non-reduced-rank) ordinal alternative. See also:
#'   \href{https://en.wikipedia.org/wiki/Ordinal_regression}{Ordinal
#'   regression} (Wikipedia).
#'
#' @name InferenceOrdinalStereotypeLogitRegr
#' @inheritSection InferenceContinOLS Blocking designs
#' @examples
#' set.seed(1)
#' n = 80
#' seq_des = DesignSeqOneByOneBernoulli$new(n = n, response_type = 'ordinal')
#' x = matrix(rnorm(2 * n), ncol = 2)
#' for (i in 1:n) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = x[i, 1], x2 = x[i, 2]))
#' }
#' \donttest{
#' latent = x[, 1] + 0.5 * x[, 2] + 0.5 * seq_des$get_w() + rlogis(n)
#' seq_des$add_all_subject_responses(as.integer(cut(latent, c(-Inf, -1, 0, 1, Inf))))
#' inf = InferenceOrdinalStereotypeLogitRegr$new(seq_des)
#' inf$compute_estimate()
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
#' Here the null fit is the stereotype model on the covariates (treatment
#' dropped; multistart, polished to a stationary point), which identifies the
#' category scores \eqn{\phi} through \eqn{\phi_k x_i^\top\gamma}, and
#' \eqn{r_i = \hat\phi_{y_i} - \sum_k \hat\phi_k \hat p_{ik}}. When the null fit does
#' not determine \eqn{\phi} (no covariates; the fit not stationary; its
#' information in \eqn{\phi} not positive definite; or a standard error of an
#' interior \eqn{\hat\phi_k} above 0.5), the statistic is instead the maximum
#' standardized score over \eqn{\phi}, \eqn{U(w)^\top V^{+} U(w)} with
#' \eqn{U_k(w) = \sum_i w_i (1\{y_i = k\} - \hat p_{ik})} and
#' \eqn{V = \sum_i (\mathrm{diag}(\hat p_i) - \hat p_i \hat p_i^\top)}: with no
#' covariates this is the Pearson chi-square of the 2 x K table of treatment by
#' response (up to a factor fixed when the number treated is fixed). Its p-value
#' is the upper tail, so only \code{alternative = "two.sided"} is offered there.
#' @eval rd_small_sample_section("InferenceOrdinalStereotypeLogitRegr")
#' @export
InferenceOrdinalStereotypeLogitRegr = define_inference_class(
	classname = "InferenceOrdinalStereotypeLogitRegr",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"OrdinalStereotypeLikelihood",
		"SolverDiagnostics"
	),
	metadata = list(likelihood_tier = "full", response_types = "ordinal"),
	overrides = ordinal_likelihood_leaf_overrides(
		extra_before = "supports_bayesian_bootstrap", extra_after = "get_bootstrap_worker_spec"
	),
	public = list(
		#' @description Computes the treatment estimate and explains a non-estimable treatment-only fit.
		#' @param estimate_only If TRUE, skip variance component calculations.
		#' @return The treatment-effect estimate, a numeric scalar on the stereotype-logit
		#'   treatment-coefficient scale, cached for the other inference methods. \code{NA_real_}
		#'   (with an explanatory warning) when the model cannot be fitted, including a
		#'   treatment-only fit with three or more outcome categories, where the stereotype loadings
		#'   are not identified.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			reason = private$cached_values$nonestimable_reason
			if (identical(reason, "stereotype_treatment_only_fit_not_identified")) {
				return(edi_estimate_unavailable_na(self, private, reason,
					detail = paste0("With three or more outcome categories, treatment alone leaves the stereotype ",
						"loadings unidentified under the null. Include a usable covariate or choose another ordinal model.")))
			}
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# v1.1.0-TODO-294 plan TODO-5: edi_wald(se = "HC0" / "HC1" / CR0a / CR0b / CR1): the per-unit scores and inverse
		# observed information of the full fit (get_likelihood_test_spec()$sandwich_parts, plan TODO-18).
		wald_likelihood_parts = function() edi_wald_likelihood_parts_from_spec(private),
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private
	)
)


#' @R6method InferenceOrdinalStereotypeLogitRegr$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

#' @R6method InferenceOrdinalStereotypeLogitRegr$compute_estimate_with_bootstrap_weights
#' @description Recomputes the treatment estimate under subject/block resampling
#'   weights, used by the nonparametric- and Bayesian-bootstrap machinery; see
#'   \code{\link[EDI:InferenceBayesianBootstrap]{InferenceBayesianBootstrap}}.
#'   Refits this class's own stereotype model, the category scores
#'   \eqn{\phi_k} included, by weighted maximum likelihood
#'   (\code{\link{fast_stereotype_logit_cpp}} with \code{weights}: each row's
#'   log-likelihood, score and information multiplied by its weight; rows with
#'   weight zero drop out) on the design columns the full fit kept. The refit
#'   starts from the full fit's parameters and runs the same deterministic
#'   multistart as the full fit, keeping the lowest weighted negative
#'   log-likelihood; the estimate is the same treatment coefficient as
#'   \code{compute_estimate()}. No standard error is computed (the standard error
#'   is always \code{NA}). A weighted fit that fails, does not converge, has an
#'   implausibly large treatment coefficient (absolute value above 10) or an
#'   information matrix that is not positive definite (loadings at their boundary
#'   excepted) is recorded as a non-estimable replicate and returns \code{NA}; no
#'   other model is substituted.
#' @param subject_or_block_weights Numeric vector of resampling weights, one per
#'   subject or resampling block.
#' @param estimate_only Accepted for interface compatibility; no standard error is
#'   computed.
#' @return The weighted treatment coefficient, or \code{NA_real_} when the weighted
#'   fit fails or is unusable.
NULL

# v1.1.0-TODO-320 (DECISION-v1.1.0-TODO-320 (a)): the weighted (Bayesian- / nonparametric-bootstrap)
# replicate refits the class's own stereotype model, phi re-estimated, by weighted maximum likelihood
# (fast_stereotype_logit_cpp(weights = )) on the full fit's centred/scaled design and kept columns. Primary
# start: the full fit's parameters (a function of the data only, so TODO-175/178's data-only-start rule
# holds; a cold start when a category has no positive-weight row). Then the full fit's deterministic
# multistart (.stereotype_full_data_multistart(), every candidate fitted under the same weights; lowest
# weighted neg-loglik wins) and the weighted information at the selected parameters, classified by
# stereotype_classify_fit() as the estimate-only full fit is. Before, this hook fitted a proportional-odds
# MASS::polr surrogate (weighted_ordinal_bootstrap_surrogate_fit()) that did not re-estimate phi. No
# fallback (DECISION-v1.1.0-TODO-321): failure is non-estimable, reason "stereotype_logit_weighted_fit_failed".
#' @keywords internal
#' @noRd
stereotype_weighted_bootstrap_estimate = function(self, private, subject_or_block_weights){
	row_weights = as.numeric(private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights))
	fail = function(){
		private$cache_nonestimable_estimate("stereotype_logit_weighted_fit_failed")
		private$cached_values$df = NA_real_
		NA_real_
	}
	if (is.null(private$weighted_refit_anchor)) self$compute_estimate(estimate_only = TRUE)
	anchor = private$weighted_refit_anchor
	if (is.null(anchor)) return(fail())
	X_full = .stereotype_center_scale_design(private$build_design_matrix())
	if (!all(anchor$X_colnames %in% colnames(X_full))) return(fail())
	X_fit = X_full[, anchor$X_colnames, drop = FALSE]
	y = as.numeric(private$y)
	positive = is.finite(row_weights) & row_weights > 0
	K_pos = length(unique(y[positive]))
	if (!any(positive) || K_pos < 2L) return(fail())
	# The full fit's treatment-only refusal applies to the weighted refit too.
	if (K_pos >= 3L && ncol(X_fit) <= 1L) return(fail())
	same_levels = K_pos == length(unique(y))
	fit_weighted = function(X, y, ...) fast_stereotype_logit_cpp(X, y, ..., weights = row_weights)
	primary = tryCatch(
		fit_weighted(X_fit, y,
			smart_cold_start = FALSE,
			warm_start_params = if (same_levels) anchor$params else NULL,
			warm_start_fisher_info = NULL,
			estimate_only = TRUE
		),
		error = function(e) NULL
	)
	if (is.null(primary) || is.null(primary$params) || any(!is.finite(primary$params))) return(fail())
	sel = tryCatch(
		.stereotype_full_data_multistart(
			X = X_fit, y = y, primary_fit = primary,
			estimate_only = TRUE, fit_is_usable = private$stereotype_fit_is_usable,
			fit_cpp = fit_weighted
		),
		error = function(e) NULL
	)
	if (is.null(sel)) return(fail())
	K = length(unique(y[positive]))
	sel = .stereotype_attach_information(sel, X_fit, y, K - 1L, with_se = FALSE, weights = row_weights)
	classification = private$stereotype_classify_fit(sel, require_standard_error = FALSE)
	if (!isTRUE(classification$usable)) return(fail())
	private$cached_values$beta_hat_T = as.numeric(sel$b[1L])
	private$cached_values$s_beta_hat_T = NA_real_
	private$cached_values$df = NA_real_
	private$cached_values$summary_table = NULL
	private$clear_nonestimable_state()
	private$cached_values$beta_hat_T
}

OrdinalContinuationRatioLikelihoodSource = list(
	public = list(
		# @description Initialize inference for the continuation-ratio ordinal
		#   regression model; see
		#   \code{\link[EDI:InferenceOrdinalContRatioRegr]{InferenceOrdinalContRatioRegr}}
		#   for the model form. Does not fit the model; the fit is deferred to the
		#   first call to \code{compute_estimate()} or a method that requires it.
		# @param des_obj A completed \code{Design} object with an ordinal response.
		# @param model_formula   Optional formula for covariate adjustment.
		# @param verbose Whether to print progress messages.
		# @param harden Whether to apply robustness measures.
		# @param smart_cold_start_default Whether to use smart cold starts.
		initialize = function(des_obj, verbose = FALSE, harden = TRUE, model_formula = NULL, smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, harden = harden, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		# @description Recomputes the treatment estimate under subject/block-level
		#   bootstrap weights (Bayesian-bootstrap or nonparametric-bootstrap draw
		#   weights). Refits the same continuation-ratio likelihood used by the
		#   unweighted estimator, copying each subject's weight onto all of that
		#   subject's augmented binary rows. No standard error is computed
		#   (\code{s_beta_hat_T} is always \code{NA}); returns \code{NA} if the
		#   weighted fit fails.
		# @param subject_or_block_weights Subject-, block-, cluster-, or matched-set
		#   bootstrap weights.
		# @param estimate_only If \code{TRUE}, compute only the weighted point
		#   estimate.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = as.numeric(private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights))
			X_fit = private$build_design_matrix()
			if (!is.null(private$best_Xmm_colnames)) {
				keep = c("treatment", intersect(private$best_Xmm_colnames, colnames(X_fit)))
				X_fit = X_fit[, keep, drop = FALSE]
			}
			n_params = (length(sort(unique(private$y))) - 1L) + ncol(X_fit)
			ws_args = private$get_backend_warm_start_args(n_params)
			res = tryCatch(
				ordinal_fit_scaled(fast_continuation_ratio_regression_weighted_cpp, linpred_sign = 1, warm_arg = "warm_start_beta", X = X_fit,
					y = as.numeric(private$y),
					weights = row_weights,
					warm_start_params = ws_args$warm_start_beta,
					warm_start_fisher_info = ws_args$warm_start_fisher_info
				),
				error = function(e) NULL
			)
			if (is.null(res) || length(res$b) < 1L || !is.finite(res$b[1L])) {
				private$cached_values$beta_hat_T = NA_real_
				private$cached_values$s_beta_hat_T = NA_real_
				private$cached_values$df = NA_real_
				return(NA_real_)
			}
			private$set_fit_warm_start(res$params, "beta", fisher = res$fisher_information)
			private$cached_values$beta_hat_T = as.numeric(res$b[1L])
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$df = NA_real_
			private$cached_values$full_coefficients = as.numeric(res$params)
			private$cached_values$summary_table = NULL
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		supports_likelihood_tests = function(){ TRUE },
		best_Xmm_colnames = NULL,
		get_complexity_tier = function() "heavy",
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-6): the score randomization hook read by
		# the shared compute_score_rand_pval(). Null fit: the continuation-ratio logit on the w-free covariates (the
		# kernel's fit polished in C++); r_i = sum over unit i's continuation rows j of (1{y_i > j} - mu_ij)
		# (ordinal_null_unit_scores_cpp("continuation_ratio")).
		rand_score_residuals = function() ordinal_rand_score_cached(private, "continuation_ratio",
			function() ordinal_rand_score_adjcat_contratio(private, "continuation_ratio")),
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			if (is.null(private$best_Xmm_colnames)){
				private$shared(estimate_only = TRUE)
			}
			if (is.null(private$best_Xmm_colnames)){
				return(self$compute_estimate(estimate_only = estimate_only))
			}
			X_cols = private$best_Xmm_colnames
			X_data = private$get_X()
			if (length(X_cols) == 0L){
				X = as.matrix(private$w)
				colnames(X) = "treatment"
			} else {
				X_cov = X_data[, intersect(X_cols, colnames(X_data)), drop = FALSE]
				X = cbind(treatment = private$w, X_cov)
			}

			n_params = (length(sort(unique(private$y))) - 1L) + ncol(X)
			ws_args = private$get_backend_warm_start_args(n_params)
			res = tryCatch(
				ordinal_fit_scaled(fast_continuation_ratio_regression_cpp, linpred_sign = 1, warm_arg = "warm_start_beta", X = X, y = as.numeric(private$y),
					warm_start_params = ws_args$warm_start_beta,
					warm_start_fisher_info = ws_args$warm_start_fisher_info
				),
				error = function(e) NULL
			)
			# treatment is X's first column (cbind(treatment = ..., X_cov)
			# above); res$b[1] is the treatment slope, matching generate_mod()'s
			# own extraction. res$b[length(res$b)] (the last covariate's slope
			# whenever design_formula includes covariates) fed the
			# randomization test a covariate's coefficient instead of
			# treatment's.
			if (is.null(res) || length(res$b) < 1L || !is.finite(res$b[1])){
				return(NA_real_)
			}
			private$set_fit_warm_start(res$b, "beta", fisher = res$fisher_information)
			as.numeric(res$b[1])
		},
		generate_mod = function(estimate_only = FALSE){
			X_full = private$build_design_matrix()
			attempt = private$fit_with_hardened_qr_column_dropping(implicit_intercept = TRUE, 
				X_full = X_full,
				required_cols = 1L,
				fit_fun = function(X_fit){
					n_params = ncol(X_fit) + length(sort(unique(private$y))) - 1L
					ws_args = private$get_backend_warm_start_args(n_params)
					if (estimate_only) {
						res = ordinal_fit_scaled(fast_continuation_ratio_regression_cpp, linpred_sign = 1, warm_arg = "warm_start_beta", X_fit, private$y,
							warm_start_params = ws_args$warm_start_beta,
							warm_start_fisher_info = ws_args$warm_start_fisher_info
						)
						list(b = res$b, ssq_b_j = NA_real_, fisher_information = res$fisher_information)
					} else {
						res = ordinal_fit_scaled(fast_continuation_ratio_regression_with_var_cpp, linpred_sign = 1, warm_arg = "warm_start_beta", X_fit, private$y,
							warm_start_params = ws_args$warm_start_beta,
							warm_start_fisher_info = ws_args$warm_start_fisher_info
						)
						list(
							b = res$b,
							ssq_b_j = res$ssq_b_j %||% res$ssq_b_1,
							ssq_b_2 = res$ssq_b_2 %||% res$ssq_b_j %||% res$ssq_b_1,
							params = res$params,
							neg_loglik = res$neg_loglik,
							fisher_information = res$fisher_information
						)
					}
				},
				fit_ok = function(mod, X_fit, keep){
					if (is.null(mod) || length(mod$b) < 1L || !is.finite(mod$b[1])) return(FALSE)
					if (estimate_only) return(TRUE)
					is.finite(mod$ssq_b_j) && mod$ssq_b_j > 0
				}
			)
			if (!is.null(attempt[["fit"]])){
				private$set_fit_warm_start(attempt[["fit"]]$b, "beta", fisher = attempt[["fit"]]$fisher_information)
				private$best_Xmm_colnames = setdiff(colnames(attempt$X), "treatment")
				if (!estimate_only) {
					n_alpha = length(sort(unique(private$y))) - 1L
					private$cached_values$likelihood_test_context = list(
						X = attempt$X,
						j_treat = as.integer(n_alpha + 1L),
						full_params = attempt[["fit"]]$params,
						full_neg_loglik = attempt[["fit"]]$neg_loglik
					)
				} else {
					private$cached_values$likelihood_test_context = NULL
				}
				list(
					b = c(0, attempt[["fit"]]$b[1]),
					ssq_b_2 = attempt[["fit"]]$ssq_b_2 %||% attempt[["fit"]]$ssq_b_j
				)
			} else {
				private$cached_values$likelihood_test_context = NULL
				NULL
			}
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx)) return(NULL)
			X_fit = ctx$X
			y = as.numeric(private$y)
			j_treat = as.integer(ctx$j_treat)
			full_fit = list(b = ctx$full_params, params = ctx$full_params, neg_loglik = ctx$full_neg_loglik)
			list(
				X = X_fit, y = y, K = length(sort(unique(private$y))), j = j_treat,
				full_fit = full_fit,
				fit_null = function(delta, start = NULL){
					n_params = length(ctx$full_params)
					fit_from = function(ws){
						res = tryCatch(
							ordinal_fit_scaled(fast_continuation_ratio_regression_cpp, linpred_sign = 1, warm_arg = "warm_start_beta", X_fit, y,
								fixed_idx = j_treat, fixed_values = delta,
								warm_start_params = ws,
								warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
								smart_cold_start = private$smart_cold_start_default
							),
							error = function(e) NULL
						)
						if (is.null(res) || length(res) == 0L || !is.finite(res$neg_loglik)) return(NULL)
						list(params = as.numeric(res$params), neg_loglik = as.numeric(res$neg_loglik))
					}
					full_start = as.numeric(ctx$full_params) + 1e-3
					full_start[j_treat] = delta
					fits = Filter(Negate(is.null), list(
						fit_from(start %||% private$get_fit_warm_start_for_length("beta", n_params)),
						fit_from(full_start)
					))
					if (!length(fits)) return(NULL)
					fits[[which.min(vapply(fits, function(f) f$neg_loglik, numeric(1)))]]
				},
				extract_start = function(fit){ as.numeric(fit$params) },
				score = function(fit){
					get_continuation_ratio_regression_score_cpp(X_fit, y, as.numeric(fit$params))
				},
				observed_information = function(fit){
					-get_continuation_ratio_regression_hessian_cpp(X_fit, y, as.numeric(fit$params))
				},
				# Per-unit log-likelihood scores, observed information and bread in the kernel's parameterization at
				# fit$params (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-18).
				sandwich_parts = function(fit){
					get_continuation_ratio_regression_sandwich_parts_cpp(X_fit, y, as.numeric(fit$params))
				},
				fisher_information = function(fit){
					fit$fisher_information %||% (-get_continuation_ratio_regression_hessian_cpp(X_fit, y, as.numeric(fit$params)))
				},
				information = function(fit){
					fit$information %||% fit$fisher_information %||% (-get_continuation_ratio_regression_hessian_cpp(X_fit, y, as.numeric(fit$params)))
				},
				neg_loglik = function(fit){ as.numeric(fit$neg_loglik) }
			)
		},
		supports_lik_ratio_param_bootstrap = function() TRUE,
		simulate_under_lik_null = function(spec, delta, null_fit){
			params_null = as.numeric(null_fit$b %||% null_fit$params)
			n_params    = length(params_null)
			K           = as.integer(spec$K)
			n_alpha     = K - 1L
			X_fit       = spec$X
			j           = spec$j
			n           = nrow(X_fit)
			p           = n_params - n_alpha
			if (!is.finite(K) || K < 2L || p < 1L || length(params_null) < n_alpha + p) return(NULL)

			alphas = params_null[seq_len(n_alpha)]
			betas  = params_null[(n_alpha + 1L):n_params]
			eta    = as.numeric(X_fit %*% betas)

			y_sim = integer(n)
			for (i in seq_len(n)){
				k = 1L
				assigned = FALSE
				while (k <= n_alpha){
					# plogis(alphas[k] + eta[i]) = Pr(continue past k | reached k);
					# stop at k (y = k) on the complementary event.
					if (runif(1) >= plogis(alphas[k] + eta[i])){
						y_sim[i] = k
						assigned  = TRUE
						break
					}
					k = k + 1L
				}
				if (!assigned) y_sim[i] = K
			}
			if (length(unique(y_sim)) < K) return(NULL)

			ws   = private$get_fit_warm_start_for_length("beta", n_params) %||% params_null
			full = tryCatch(
				ordinal_fit_scaled(fast_continuation_ratio_regression_cpp, linpred_sign = 1, warm_arg = "warm_start_beta", X = X_fit, y = y_sim,
					warm_start_params = ws,
					warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params)
				),
				error = function(e) NULL
			)
			if (is.null(full) || !isTRUE(full$converged)) return(NULL)
			full_fit_boot = list(b = as.numeric(full$params), params = as.numeric(full$params), neg_loglik = as.numeric(full$neg_loglik))
			list(
				worker_data = list(y = y_sim),
				full_fit = full_fit_boot,
				fit_null = function(d, start = NULL){
					fit_from = function(ws){
						f2 = tryCatch(
							ordinal_fit_scaled(fast_continuation_ratio_regression_cpp, linpred_sign = 1, warm_arg = "warm_start_beta", X = X_fit, y = y_sim,
								warm_start_params = ws,
								warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
								fixed_idx = j, fixed_values = d
							),
							error = function(e) NULL
						)
						if (is.null(f2) || !isTRUE(f2$converged) || !is.finite(f2$neg_loglik)) return(NULL)
						list(b = as.numeric(f2$params), params = as.numeric(f2$params), neg_loglik = as.numeric(f2$neg_loglik))
					}
					full_start = as.numeric(full_fit_boot$params) + 1e-3
					full_start[j] = d
					fits = Filter(Negate(is.null), list(
						fit_from(start %||% private$get_fit_warm_start_for_length("beta", n_params) %||% params_null),
						fit_from(full_start)
					))
					if (!length(fits)) return(NULL)
					fits[[which.min(vapply(fits, function(f) f$neg_loglik, numeric(1)))]]
				},
				neg_loglik = function(fit) as.numeric(fit$neg_loglik %||% fit$neg_ll)
			)
		},
				build_design_matrix = function(){
			X_cov = private$get_X()
			if (is.null(X_cov) || ncol(X_cov) == 0) {
				X = matrix(private$w, ncol = 1L)
				colnames(X) = "treatment"
			} else {
				X = cbind(treatment = private$w, X_cov)
			}
			X
		}
	)
)

#' Continuation Ratio Regression Inference for Ordinal Responses
#'
#' Fits a conditional (stratified) continuation-ratio logit model for ordinal
#' responses: for cut \eqn{j = 1, \dots, K-1}, among subjects who have
#' reached at least category \eqn{j}, \deqn{\log\frac{\Pr(Y_i > j \mid Y_i
#' \ge j)}{\Pr(Y_i = j \mid Y_i \ge j)} = \alpha_j + \beta_T W_i + X_i^\top
#' \gamma,} a discrete-time-hazard-model analog for ordinal data, with a
#' treatment coefficient \eqn{\beta_T} constrained equal across all cuts.
#' \eqn{\exp(\hat\beta_T)} is the common "continue vs. stop here" odds ratio:
#' a positive \eqn{\beta_T} means treatment pushes subjects toward higher
#' categories of \eqn{Y}, matching the sign convention of every other ordinal
#' estimator in the package.
#' Fitting proceeds by \code{\link{expand_continuation_ratio_data_cpp}}'s
#' stacked-binary expansion followed by conditional logistic regression on
#' the expanded data. \code{likelihood_tier = "full"}: likelihood-ratio,
#' score, gradient, and Wald tests are all available when the model
#' converges, plus parametric-likelihood-bootstrap calibration of the
#' likelihood-ratio test. Validity requires the continuation-ratio
#' proportionality assumption (a common \eqn{\beta_T} across all \eqn{K-1}
#' cuts).
#'
#' @references Agresti, A. (2010). \emph{Analysis of Ordinal Categorical
#'   Data} (2nd ed.). Wiley, for the continuation-ratio model family.
#'
#' @seealso \code{\link[EDI:InferenceOrdinalStereotypeLogitRegr]{InferenceOrdinalStereotypeLogitRegr}}
#'   and
#'   \code{\link[EDI:InferenceOrdinalKKCondAdjCatLogitRegr]{InferenceOrdinalKKCondAdjCatLogitRegr}}
#'   for related ordinal-logit expansions. See also:
#'   \href{https://en.wikipedia.org/wiki/Ordinal_regression}{Ordinal
#'   regression} (Wikipedia).
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'ordinal')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(sample(1:4, 10, replace = TRUE))
#' inf = InferenceOrdinalContRatioRegr$new(seq_des)
#' inf$compute_estimate()
#' }
#' @inheritSection InferenceContinOLS Blocking designs
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged); p-values at \code{delta = 0} only, so
#' \code{delta != 0} and transformed responses are refused.
#' Here the null fit is the continuation-ratio logit model on the covariates
#' (polished to a stationary point), and \eqn{r_i = \sum_j (1\{y_i > j\} -
#' \hat\mu_{ij})} over unit \eqn{i}'s continuation steps \eqn{j}.
#' @eval rd_small_sample_section("InferenceOrdinalContRatioRegr")
#' @export
InferenceOrdinalContRatioRegr = define_inference_class(
	classname = "InferenceOrdinalContRatioRegr",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"OrdinalContinuationRatioLikelihood"
	),
	metadata = list(likelihood_tier = "full", response_types = "ordinal"),
	overrides = list(
		public = c(
			"compute_estimate", 
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_two_sided_pval_private",
			"compute_rand_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"get_supported_testing_types_private",
			"check_testing_type_private",
			"compute_treatment_estimate_during_randomization_inference",
			"supports_likelihood_tests", "supports_reusable_bootstrap_worker",
			"generate_mod", "get_likelihood_test_spec",
			"supports_lik_ratio_param_bootstrap", "simulate_under_lik_null",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"create_bootstrap_worker_state", "load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate", "get_supported_testing_types_impl",
			"get_standard_error", "get_degrees_of_freedom", "make_warm_fit_null_wrapper",
			"compute_likelihood_test_two_sided_pval", "compute_score_two_sided_pval_impl",
			"compute_gradient_two_sided_pval_impl", "compute_lik_ratio_two_sided_pval_impl",
			"supports_bartlett_likelihood_ratio_approx", "get_bartlett_factor_approx",
			"get_complexity_tier"
		)
	),
	public = list(
	),
	private = list(
		# v1.1.0-TODO-294 plan TODO-5: edi_wald(se = "HC0" / "HC1" / CR0a / CR0b / CR1): the per-unit scores and inverse
		# observed information of the full fit (get_likelihood_test_spec()$sandwich_parts, plan TODO-18).
		wald_likelihood_parts = function() edi_wald_likelihood_parts_from_spec(private),
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private
	)
)


#' @R6method InferenceOrdinalContRatioRegr$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

#' @R6method InferenceOrdinalContRatioRegr$compute_estimate_with_bootstrap_weights
#' @description Recomputes the continuation-ratio treatment estimate under
#'   subject/block resampling weights, used by the nonparametric- and
#'   Bayesian-bootstrap machinery; see
#'   \code{\link[EDI:InferenceBayesianBootstrap]{InferenceBayesianBootstrap}}.
#'   Refits the same continuation-ratio likelihood as the unweighted estimator
#'   (\code{fast_continuation_ratio_regression_weighted_cpp()}), copying each
#'   subject's weight onto all of that subject's augmented binary rows and
#'   warm-starting from the previous fit. No standard error is computed (the
#'   standard error and degrees of freedom are always \code{NA}); if the weighted
#'   fit fails the estimate is \code{NA}.
#' @param subject_or_block_weights Numeric vector of resampling weights, one per
#'   subject or resampling block.
#' @param estimate_only Accepted for interface compatibility; no standard error is
#'   computed.
#' @return The weighted treatment coefficient, or \code{NA_real_} on failure.
NULL

# DECISION-v1.1.0-TODO-272h: this class's constructor comes from a component or abstract
# parent documented on another page, so its arguments are documented here too.
#' @R6method InferenceOrdinalStereotypeLogitRegr$initialize
#' @description Initialize inference for the stereotype logit model; see
#'   \code{\link[EDI:InferenceOrdinalStereotypeLogitRegr]{InferenceOrdinalStereotypeLogitRegr}} for the model form. Does
#'   not fit the model; the fit is deferred to the first call that needs it (for example
#'   \code{compute_estimate()}).
#' @param des_obj A completed \code{Design} object with an ordinal, uncensored response.
#' @param verbose Whether to print progress messages. Default \code{FALSE}.
#' @param harden Whether to apply robustness measures (default \code{TRUE}): QR-based rank reduction of
#'   the design matrix, correlation-threshold column dropping and fallback fits; see
#'   \code{\link[EDI:Inference]{Inference}}.
#' @param model_formula Optional formula for covariate adjustment. If \code{NULL} (default), the formula from
#'   the design object is used and its pre-computed design matrix is reused. If a formula
#'   is provided, a new design matrix is constructed from the design's imputed covariates.
#' @param smart_cold_start_default Whether to use smart cold start values by default for the model fit. \code{NULL}
#'   (default) consults the global cold-start dispatch policy.
#' @return A new \code{InferenceOrdinalStereotypeLogitRegr} object.
NULL

# DECISION-v1.1.0-TODO-272h: this class's constructor comes from a component or abstract
# parent documented on another page, so its arguments are documented here too.
#' @R6method InferenceOrdinalContRatioRegr$initialize
#' @description Initialize inference for the continuation-ratio ordinal regression model; see
#'   \code{\link[EDI:InferenceOrdinalContRatioRegr]{InferenceOrdinalContRatioRegr}} for the
#'   model form. Does not fit the model; the fit is deferred to the first call that needs
#'   it (for example \code{compute_estimate()}).
#' @param des_obj A completed \code{Design} object with an ordinal, uncensored response.
#' @param verbose Whether to print progress messages. Default \code{FALSE}.
#' @param harden Whether to apply robustness measures (default \code{TRUE}): QR-based rank reduction of
#'   the design matrix, correlation-threshold column dropping and fallback fits; see
#'   \code{\link[EDI:Inference]{Inference}}.
#' @param model_formula Optional formula for covariate adjustment. If \code{NULL} (default), the formula from
#'   the design object is used and its pre-computed design matrix is reused. If a formula
#'   is provided, a new design matrix is constructed from the design's imputed covariates.
#' @param smart_cold_start_default Whether to use smart cold start values by default for the model fit. \code{NULL}
#'   (default) consults the global cold-start dispatch policy.
#' @return A new \code{InferenceOrdinalContRatioRegr} object.
NULL
