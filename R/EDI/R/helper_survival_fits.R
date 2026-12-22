# Internal fitters for dependent-censoring/Weibull-AFT and Cox-related simulation machinery.
# `jitter_seed` (G6 #50, 2026-10-23): the calling object's seed (inference seed, else design seed; NULL when
# unseeded). Since v1.1.0-TODO-321 nothing here calls survival::survreg, so it is unused; the callers keep
# passing it.

# v1.1.0-TODO-321: the R Clayton / Weibull-margin likelihood pieces (.weibull_aft_margin_terms(),
# .clayton_copula_logA()) and .extract_lognormal_start() were deleted with the R optim fallbacks that used them.

# Start values for a Weibull AFT fit on [1 | X]: the native C++ Weibull fit (fast_weibull_regression), else the
# zero start (beta = 0, log sigma = 0). v1.1.0-TODO-321 (owner 2026-12-14): replaces .extract_survreg_start(),
# whose survival::survreg rung between the two is gone.
.weibull_aft_native_start = function(y, dead, X){
	full_names = c("(Intercept)", colnames(X))
	warm_start_beta = stats::setNames(rep(0, length(full_names)), full_names)
	start_log_sigma = 0
	# With zero events the Weibull MLE does not exist; a fit can still report convergence at a degenerate
	# point, so return the zero start (TODO-129).
	if (sum(as.numeric(dead) > 0, na.rm = TRUE) == 0L) return(list(beta = warm_start_beta, log_sigma = start_log_sigma))
	mod_fast = tryCatch(fast_weibull_regression(y, dead, X), error = function(e) NULL)
	if (!is.null(mod_fast) && !is.null(mod_fast$coefficients)){
		common = intersect(names(warm_start_beta), names(mod_fast$coefficients))
		warm_start_beta[common] = mod_fast$coefficients[common]
		if (!is.null(mod_fast$log_sigma) && is.finite(mod_fast$log_sigma)){
			start_log_sigma = mod_fast$log_sigma
		}
	}
	list(beta = warm_start_beta, log_sigma = start_log_sigma)
}

# Treatment coefficient and variance of a standard Weibull AFT fit on [1 | X] (X must name the treatment
# column "w"). v1.1.0-TODO-321: C++ only. The survival::survreg fallback is gone; it had served every
# full fit (see treatment_fit()) and, where the C++ fit really failed, it was used without a convergence
# check. A fit that fails from the warm start is retried on the C++ kernel from a cold start
# and with Newton-Raphson; if all fail the result is NULL, the callers' existing failure signal (they
# drop covariates, then report the half or the estimate unavailable). jitter_seed is kept for the
# callers' signature; it seeded the removed survreg restarts.
.fit_standard_weibull_aft_from_matrix = function(y, dead, X, estimate_only = FALSE, starts = NULL, warm_start_fisher_info = NULL, jitter_seed = NULL){
	if (length(y) == 0L || sum(dead) == 0L) return(NULL)
	warm = if (length(starts) > 0) starts[[1]] else NULL
	# fast_weibull_regression() names the coefficients ("(Intercept)", colnames(X)) but not vcov's rows, whose
	# first entries are the coefficients in the same order (then log sigma). The old code looked "w" up in
	# vcov's rownames, so every full fit (not estimate_only) went to the survreg fallback.
	treatment_fit = function(mod_fast) {
		if (is.null(mod_fast) || is.null(mod_fast$coefficients)) return(NULL)
		j = match("w", names(mod_fast$coefficients))
		if (is.na(j)) return(NULL)
		beta = as.numeric(mod_fast$coefficients[j])
		ssq = NA_real_
		if (!isTRUE(estimate_only)) {
			V = mod_fast$vcov
			if (is.null(V) || NROW(V) < j || NCOL(V) < j) return(NULL)
			ssq = as.numeric(if (!is.null(rownames(V)) && "w" %in% rownames(V)) V["w", "w"] else V[j, j])
		}
		if (!is.finite(beta) || (!isTRUE(estimate_only) && !(is.finite(ssq) && ssq > 0))) return(NULL)
		list(beta = beta, ssq = ssq)
	}
	attempts = list(
		list(warm = warm, fisher = warm_start_fisher_info, alg = "lbfgs"),
		if (!is.null(warm) || !is.null(warm_start_fisher_info)) list(warm = NULL, fisher = NULL, alg = "lbfgs"),
		list(warm = NULL, fisher = NULL, alg = "newton_raphson")
	)
	for (a in Filter(Negate(is.null), attempts)) {
		mod_fast = tryCatch(
			fast_weibull_regression(y, dead, X, warm_start_params = a$warm, warm_start_fisher_info = a$fisher,
				estimate_only = estimate_only, optimization_alg = a$alg),
			error = function(e) NULL
		)
		res = treatment_fit(mod_fast)
		if (!is.null(res)) return(res)
	}
	NULL
}

# .fit_dep_cens_transform_model() was deleted (v1.1.0-TODO-321): it had no callers and carried an
# R stats::optim fallback. InferenceSurvivalDepCensTransformRegr calls fast_dep_cens_transform_optim_cpp directly.

.fit_clayton_weibull_aft = function(y, dead, X, pair_id, include_singletons = FALSE, starts = NULL, estimate_only = FALSE, optimization_alg = "lbfgs", warm_start_fisher_info = NULL, jitter_seed = NULL){
	optimization_alg = .normalize_optimizer_algorithm(optimization_alg, allow_irls = FALSE, default = "lbfgs")
	y = as.numeric(y)
	dead = as.integer(dead > 0)
	X = as.matrix(X)
	if (is.null(colnames(X))){
		full_names = c("w", paste0("x", seq_len(max(ncol(X) - 1L, 0L))))
		colnames(X) = full_names[seq_len(ncol(X))]
	}
	if (length(y) != nrow(X) || length(dead) != nrow(X) || length(pair_id) != nrow(X)){
		stop("Clayton copula fit inputs must have matching row counts.")
	}

	pair_idx = .complete_pair_index_matrix(pair_id)
	if (nrow(pair_idx) == 0L && !include_singletons) return(NULL)

	pair_rows = if (nrow(pair_idx) > 0L) sort(unique(as.vector(pair_idx))) else integer(0)
	singleton_rows = if (include_singletons) setdiff(seq_len(nrow(X)), pair_rows) else integer(0)
	rows_used = sort(unique(c(pair_rows, singleton_rows)))
	if (length(rows_used) == 0L || sum(dead[rows_used]) == 0L) return(NULL)

	X = cbind("(Intercept)" = 1, X)
	num_beta = ncol(X)

	has_pairs = nrow(pair_idx) > 0L
	has_singletons = length(singleton_rows) > 0L

	if (is.null(starts)){
		X_no_int = X[rows_used, -1L, drop = FALSE]
		start = .weibull_aft_native_start(y[rows_used], dead[rows_used], X_no_int)
		start_par_base = c(unname(start$beta), start$log_sigma)
		starts = list(
			c(start_par_base, log(0.10)),
			c(start_par_base, log(0.50)),
			c(start_par_base, log(1.50))
		)
	}

	best = NULL
	# v1.1.0-TODO-321: the C++ multistart is the only fitter. The stats::optim fallbacks (BFGS, then
	# Nelder-Mead) are gone: on the stress set they fired where the likelihood has no interior maximum
	# (the Weibull scale -> 0 with few events per parameter, or the Clayton dependence -> infinity) and
	# returned a point near the start, held there by their parameter box, not an optimum. A NULL result
	# lets the caller drop covariates or report the estimate nonestimable.
	for (start_par in starts) {
		fit = tryCatch(
			fast_clayton_weibull_aft_optim_cpp(
				y = y, dead = dead, X = X,
				pair_idx = if (has_pairs) pair_idx - 1L else matrix(0L, 0, 2),
				singleton_rows = if (has_singletons) singleton_rows - 1L else integer(0),
				warm_start_params = start_par,
				maxit = 2000, reltol = 1e-9,
				optimization_alg = optimization_alg,
				warm_start_fisher_info = warm_start_fisher_info
			),
			error = function(e) NULL
		)
		if (!is.null(fit) && isTRUE(fit$converged) && is.finite(fit$value)) {
			if (is.null(best) || fit$value < best$value) best = fit
		}
	}

	if (is.null(best)) return(NULL)

	beta_hat = best$par[seq_len(num_beta)]
	names(beta_hat) = colnames(X)
	
	if (isTRUE(estimate_only)){
			return(list(
				beta = as.numeric(beta_hat["w"]),
				ssq = NA_real_,
				theta = exp(best$par[num_beta + 2L]),
				log_sigma = best$par[num_beta + 1L],
				best_par = best$par,
				best_fit = best
			))
	}

	vcov_full = NULL
	if (!is.null(best$vcov)) {
		vcov_cpp = tryCatch(as.matrix(best$vcov), error = function(e) NULL)
		if (!is.null(vcov_cpp) && nrow(vcov_cpp) == num_beta + 2L && all(is.finite(diag(vcov_cpp)))) {
			vcov_full = vcov_cpp
		}
	}
	if (is.null(vcov_full) || any(!is.finite(diag(vcov_full)))) {
		X_no_int = X[, -1L, drop = FALSE]
		hess_cpp = tryCatch(
			get_clayton_weibull_aft_hessian_cpp(
				X_no_int, y, dead,
				if (has_pairs) pair_idx - 1L else matrix(0L, 0, 2),
				if (has_singletons) singleton_rows - 1L else integer(0),
				best$par
			),
			error = function(e) NULL
		)
		if (!is.null(hess_cpp)) {
			vcov_full = tryCatch(solve(-hess_cpp), error = function(e) NULL)
			if (!is.null(vcov_full) && any(!is.finite(diag(vcov_full)))) vcov_full = NULL
		}
	}
	if (is.null(vcov_full) || any(!is.finite(diag(vcov_full)))){
			return(list(
				beta = as.numeric(beta_hat["w"]),
				ssq = NA_real_,
				theta = exp(best$par[num_beta + 2L]),
				log_sigma = best$par[num_beta + 1L],
				best_par = best$par,
				best_fit = best
			))
	}

	rownames(vcov_full) = colnames(vcov_full) = c(colnames(X), "log_sigma", "log_theta")
	ssq = as.numeric(vcov_full["w", "w"])
	if (!is.finite(beta_hat["w"]) || !is.finite(ssq) || ssq <= 0) {
		# If w is not finite or ssq is not valid, we still return the best_par for potential reuse
			return(list(
				beta = as.numeric(beta_hat["w"]),
				ssq = NA_real_,
				theta = exp(best$par[num_beta + 2L]),
				log_sigma = best$par[num_beta + 1L],
				best_par = best$par,
				best_fit = best
			))
	}

	list(
		beta = as.numeric(beta_hat["w"]),
		ssq = ssq,
		theta = exp(best$par[num_beta + 2L]),
		log_sigma = best$par[num_beta + 1L],
		best_par = best$par,
		best_fit = best
	)
}

# Design matrix for the log-normal-frailty Weibull AFT likelihood
# (fast_weibull_frailty_cpp), which does NOT add an intercept itself. Column
# order is [w, (Intercept), covariates...]: `w` stays column 1 so every
# `b[1L]` / `j_treat = 1L` read in the callers is unchanged, and the intercept
# sits at column 2 so callers can pin `required_cols = c(1L, 2L)` in
# fit_with_hardened_qr_column_dropping() and it can never be dropped.
#
# The intercept was missing until 2026-09-03. Without it the control arm's
# log-time location was fixed at 0 and the mean-zero Gaussian frailty could
# only partly absorb the true baseline; the remainder (plus the Gumbel
# error's nonzero mean, -0.577 * sigma_eps) leaked into beta_hat_T. Under H0
# that biased the estimate in the direction of the baseline log-time and
# inflated Wald/score/LR/bootstrap rejection to ~50-70%.
.weibull_frailty_design_matrix = function(w, X_cov = NULL){
	X_full = cbind(w = as.numeric(w), "(Intercept)" = 1)
	if (!is.null(X_cov)){
		X_cov = as.matrix(X_cov)
		if (ncol(X_cov) > 0L){
			X_cov = X_cov[, setdiff(colnames(X_cov), c("w", "(Intercept)")), drop = FALSE]
			if (ncol(X_cov) > 0L) X_full = cbind(X_full, X_cov)
		}
	}
	X_full
}

.fit_weibull_frailty = function(y, dead, X, pair_id, estimate_only = FALSE, optimization_alg = "lbfgs", warm_start_params = NULL, warm_start_fisher_info = NULL){
	.fit_weibull_frailty_rcpp(
		y = y,
		dead = dead,
		X = X,
		pair_id = pair_id,
		estimate_only = estimate_only,
		optimization_alg = optimization_alg,
		warm_start_params = warm_start_params,
		warm_start_fisher_info = warm_start_fisher_info
	)
}

.fit_weibull_frailty_rcpp = function(y, dead, X, pair_id, estimate_only = FALSE, optimization_alg = "lbfgs", warm_start_params = NULL, warm_start_fisher_info = NULL){
	optimization_alg = .normalize_optimizer_algorithm(optimization_alg, allow_irls = FALSE, default = "lbfgs")
	if (length(y) == 0L || sum(dead) == 0L) return(NULL)

	X = as.matrix(X)
	if (!("w" %in% colnames(X))){
		stop("X must include a treatment column named 'w'.")
	}
	if (!identical(colnames(X)[1L], "w")){
		X = X[, c("w", setdiff(colnames(X), "w")), drop = FALSE]
	}
	if (!("(Intercept)" %in% colnames(X))){
		# Defensive: the AFT likelihood needs an intercept (see
		# .weibull_frailty_design_matrix); insert it after `w` so b[1L] is
		# still the treatment coefficient.
		X = .weibull_frailty_design_matrix(X[, "w"], X[, setdiff(colnames(X), "w"), drop = FALSE])
	}

	group_id = as.integer(factor(pair_id))
	if (anyNA(group_id)) return(NULL)

	mod = tryCatch(
		fast_weibull_frailty_cpp(
			y = as.numeric(y),
			dead = as.numeric(dead),
			X = X,
			group_id = group_id,
			warm_start_params = warm_start_params,
			warm_start_fisher_info = warm_start_fisher_info,
			estimate_only = estimate_only,
			optimization_alg = optimization_alg
		),
		error = function(e) NULL
	)
	if (is.null(mod) || !isTRUE(mod$converged) || length(mod$b) < 1L) return(NULL)

	beta = as.numeric(mod$b[1L])
	if (!is.finite(beta)) return(NULL)

	ssq = if (estimate_only) NA_real_ else as.numeric(mod$ssq_b_T)
	if (!estimate_only && (!is.finite(ssq) || ssq <= 0)) return(NULL)

	list(
		beta = beta,
		ssq = ssq,
		log_sigma_eps = as.numeric(mod$log_sigma_eps),
		log_sigma_u = as.numeric(mod$log_sigma_u),
		neg_loglik = as.numeric(mod$neg_loglik),
		best_par = c(as.numeric(mod$b), as.numeric(mod$log_sigma_eps), as.numeric(mod$log_sigma_u)),
		mod = mod
	)
}

# Breslow non-parametric baseline hazard estimate for Cox PH simulation.
# Returns list(times, cumhaz) with the cumulative baseline hazard at each unique event time.
.breslow_hazard = function(y, dead, X, b_null){
	if (length(y) == 0L || sum(dead) == 0L) return(list(times = numeric(0), cumhaz = numeric(0)))
	eta = as.numeric(X %*% b_null)
	risk = exp(eta - max(eta))
	o = order(y, -dead)
	y_o = y[o]; dead_o = dead[o] > 0.5; risk_o = risk[o]
	event_times = unique(y_o[dead_o])
	if (length(event_times) == 0L) return(list(times = numeric(0), cumhaz = numeric(0)))
	eta_o = eta[o]
	eta_max = max(eta)
	cumhaz = numeric(length(event_times))
	h_acc = 0
	for (k in seq_along(event_times)){
		at_risk = y_o >= event_times[k]
		R_k = sum(risk_o[at_risk])
		d_k = sum(dead_o[y_o == event_times[k]])
		# v1.0.6-TODO-16: no absolute floor on R_k. The rescaled sum is exact
		# whenever it is a normal double, so use it directly (byte-identical to
		# the old path whenever the old 1e-10 floor did not bind). Only when it
		# underflows (late risk set far below the global maximum linear
		# predictor) rescale by the risk set's own maximum on the log scale:
		# d_k / R_k = d_k * exp(eta_max - m_k) / sum(exp(eta - m_k)).
		if (is.na(R_k) || R_k >= .Machine$double.xmin){
			h_acc = h_acc + d_k / R_k
		} else {
			eta_k = eta_o[at_risk]
			m_k = max(eta_k)
			h_acc = h_acc + if (is.finite(m_k)) d_k * exp(eta_max - m_k) / sum(exp(eta_k - m_k)) else Inf
		}
		cumhaz[k] = h_acc
	}
	list(times = event_times, cumhaz = cumhaz)
}

# Simulate survival times under a stratified Cox model using per-stratum Breslow baselines.
.cox_simulate_stratified = function(y_obs, dead_obs, X_null, b_null, strata){
	n = nrow(X_null)
	eta = as.numeric(X_null %*% b_null)
	max_time = max(y_obs) * 2
	T_sim = rep(max_time, n)
	for (s in unique(strata)){
		idx = which(strata == s)
		# .breslow_hazard() rescales each stratum's risk set by that stratum's
		# maximum linear predictor.  Use the same scale here; a global maximum
		# changes the inversion threshold for every other stratum.
		risk_i = exp(eta[idx] - max(eta[idx]))
		breslow_s = .breslow_hazard(y_obs[idx], dead_obs[idx], X_null[idx, , drop = FALSE], b_null)
		if (length(breslow_s$times) == 0L) next
		for (j in seq_along(idx)){
			i = idx[j]
			U = runif(1L)
			tgt = -log(max(U, 1e-10)) / risk_i[j]
			j_k = which(breslow_s$cumhaz >= tgt)
			T_sim[i] = if (length(j_k) == 0L) max_time else breslow_s$times[j_k[1L]]
		}
	}
	C_i = ifelse(dead_obs == 0, y_obs, Inf)
	y_sim = pmin(T_sim, C_i)
	dead_sim = as.numeric(T_sim <= C_i)
	list(y_sim = y_sim, dead_sim = dead_sim)
}

# Simulate survival times by inverting the Breslow baseline hazard.
# Returns list(y_sim, dead_sim) applying observed censoring times.
.cox_simulate_from_breslow = function(breslow, y_obs, dead_obs, X_null, b_null, max_time = NULL){
	n = nrow(X_null)
	eta = as.numeric(X_null %*% b_null)
	risk_i = exp(eta - max(eta))
	U = runif(n)
	target = -log(pmax(U, 1e-10))
	times = breslow$times
	cumhaz = breslow$cumhaz
	# Defaults to this call's own y_obs, as before; .cox_simulate_stratified()
	# (callers may pass max_time explicitly) so the
	# "no event time covers this draw" ceiling stays on one consistent scale
	# across strata rather than jumping with each stratum's own local max.
	if (is.null(max_time)) max_time = max(y_obs) * 2
	T_sim = vapply(seq_len(n), function(i){
		tgt = target[i] / risk_i[i]
		idx = which(cumhaz >= tgt)
		if (length(idx) == 0L) max_time else times[idx[1L]]
	}, numeric(1L))
	C_i = ifelse(dead_obs == 0, y_obs, Inf)
	y_sim = pmin(T_sim, C_i)
	dead_sim = as.numeric(T_sim <= C_i)
	list(y_sim = y_sim, dead_sim = dead_sim)
}

# Semiparametric interval-censored Cox (proportional-hazards) fit: the algorithm of
# icenReg::ic_sp(model = "ph") (Clifford Anderson-Bergman; Pan 1999's extended ICM with a
# conditional Newton-Raphson step for the coefficients and a constrained gradient-ascent step
# for the baseline), ported into src/icenreg_ic_sp.h (v1.2.0-TODO-282). L / R are the interval
# ends (L == R for an exact time, R = Inf or NA for right censoring, L = 0 for left censoring),
# X the covariate matrix without intercept. Returns NULL where ic_sp() would error (L > R, NA
# ends or covariates, singular covariates). The covariance is a bootstrap with bs_samples
# replicates, as in ic_sp().
#
# Bootstrap seeding (owner decision 2026-12-14):
#   rng = "edi" (default): replicate b draws its resample from its own SplitMix64 stream seeded
#     from (base_seed, b) inside the C++ kernel -- seed per draw index, never per thread -- so the
#     result does not depend on the thread count, and R's .Random.seed is neither read nor
#     advanced. base_seed comes from the inference object (its seed, else the design's seed,
#     else one session-RNG draw taken when an unseeded object is constructed; see
#     InferenceSurvivalCoxPHRegr's initialize() and generate_mod_icen(), DECISION-v1.2.0-TODO-282b).
#     NULL (direct internal calls only) uses a fixed base seed.
#   rng = "r_compat" (internal, golden tests only): draws the resamples through R's RNG with the
#     same calls in the same order as icenReg::ic_sp() (one runif() seed per replicate, then
#     set.seed() + sample() per replicate), from the current stream or, when base_seed is given,
#     after set.seed(base_seed); the caller's .Random.seed is restored on exit. With the same
#     set.seed() it reproduces icenReg's bootstrap covariance.
# @keywords internal
.icsp_default_base_seed = 20141119L
.fit_icsp_ph = function(L, R, X, bs_samples = 0L, base_seed = NULL, rng = c("edi", "r_compat"), num_threads = 0L){
	rng = match.arg(rng)
	L = as.numeric(L)
	R = as.numeric(R)
	X = as.matrix(X)
	storage.mode(X) = "double"
	n = length(L)
	if (length(R) != n || nrow(X) != n) stop(".fit_icsp_ph: L, R and X must have the same number of rows.")
	R[is.na(R)] = Inf
	if (anyNA(L) || anyNA(X) || any(L > R)) return(NULL)
	bs_samples = as.integer(bs_samples)
	counts = matrix(0L, nrow = 0L, ncol = 0L)
	seed_num = 0
	if (bs_samples > 0L && rng == "r_compat") {
		had_seed = exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
		if (had_seed) old_seed = get(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
		on.exit({
			if (had_seed) {
				assign(".Random.seed", old_seed, envir = .GlobalEnv)
			} else if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) {
				rm(".Random.seed", envir = .GlobalEnv)
			}
		}, add = TRUE)
		if (!is.null(base_seed)) set.seed(base_seed)
		# icenReg::ic_sp(): seeds = as.integer(runif(bs_samples, 0, 2^31)); per seed, set.seed(seed)
		# and bs_sampleData(): sample(1:n, ceiling(sum(weights)), replace = TRUE, prob = weights).
		seeds = as.integer(stats::runif(bs_samples, 0, 2^31))
		wts = rep(1, n)
		counts = vapply(seeds, function(s) {
			set.seed(s)
			tabulate(sample(1:n, ceiling(sum(wts)), replace = TRUE, prob = wts), nbins = n)
		}, integer(n))
		counts = matrix(as.integer(counts), nrow = n)
	} else if (bs_samples > 0L) {
		seed_num = as.numeric(if (is.null(base_seed)) .icsp_default_base_seed else base_seed)
		if (length(seed_num) != 1L || !is.finite(seed_num)) stop(".fit_icsp_ph: base_seed must be one finite number.")
		seed_num = abs(round(seed_num))
	}
	res = icsp_ph_fit_cpp(L, R, X, counts, if (rng == "edi") bs_samples else 0L, seed_num, as.integer(num_threads))
	if (!identical(as.integer(res$status), 0L)) return(NULL)
	nms = colnames(X)
	if (is.null(nms)) nms = paste0("x", seq_len(ncol(X)))
	names(res$coefficients) = nms
	if (!is.null(res$var)) dimnames(res$var) = list(nms, nms)
	if (length(res$bs_coef)) colnames(res$bs_coef) = nms
	res
}

#' Randomization/Bootstrap Reference Distribution of the Treatment Log-Hazard-Ratio for a
#' Treatment-Only Cox PH Model (C++ Backend, Single-Covariate)
#'
#' Builds an empirical reference (null or shifted-null) distribution of the treatment
#' log-hazard-ratio \eqn{\hat\beta_T} from a treatment-only (single-covariate, no other
#' adjustment covariates) Cox proportional-hazards model, by refitting the model on
#' \code{B = ncol(i_mat)} pre-generated resample-and-reassign draws. This backs bootstrap
#' randomization test (BRT) inversion for confidence intervals and p-values on the Cox
#' log-hazard-ratio: repeated calls at different \code{delta} values (or a single call at
#' \code{delta = 0} for a null/reference distribution) let the caller invert the empirical
#' distribution of \eqn{\hat\beta_T} against a target quantile or tail probability. This is
#' a single-covariate special case; \code{compute_coxph_rand_bootstrap_parallel_cpp} (used
#' by \code{\link{fast_coxph_regression}}'s survival inference class) generalizes this to
#' models with additional adjustment covariates and to Gaussian smoothing noise on the
#' resampled log-hazard-ratio, and is the version actually wired into
#' \code{InferenceCoxPH}; \strong{this treatment-only function currently has no in-package
#' caller and should be treated as a lighter-weight standalone utility or superseded
#' building block} rather than part of the primary inference path.
#'
#' @details
#' \strong{Deprecated.} Use \code{InferenceSurvivalCoxPHRegr} for Cox model inference.
#'
#' \strong{Per-draw model.} For each draw \eqn{b = 1, \dots, B}, this function forms a
#' resampled dataset of size \eqn{n} = \code{length(y0)} by taking row indices
#' \code{i_mat[, b]} (1-based, into the original \code{y0}/\code{dead}) and treatment
#' labels \code{w_mat[, b]}, applies the sharp-null time shift (see below), and fits an
#' unstratified, single-covariate (treatment-only) Cox partial-likelihood model — the
#' \eqn{p = 1} case of the model documented in \code{\link{build_cox_data_cache_cpp}} and
#' \code{\link{fast_coxph_regression}} — via Newton-Raphson (\code{cox_fit()} with
#' \code{estimate_only = true}, \code{maxit = 20}, \code{tol = 1e-9}, no warm start,
#' \code{smart_cold_start = false}). Only the fitted coefficient \eqn{\hat\beta_T} (the log
#' hazard ratio for treatment) is returned per draw; no variance-covariance matrix is
#' computed (this function is for building a resampling distribution, not for single-fit
#' inference).
#'
#' \strong{Sharp-null shift.} \code{delta} encodes a sharp null hypothesis of a constant
#' multiplicative shift on the time scale for treated subjects: for draw \eqn{b}, subject
#' \eqn{i} with resampled treatment label \eqn{w_i \in \{0, 1\}}, the working survival time
#' is \eqn{y_i \cdot e^{\delta}} if \eqn{w_i = 1} and \eqn{y_i} (unchanged) if \eqn{w_i = 0};
#' \code{dead} status is carried over from the original row unchanged. This is an
#' accelerated-failure-time-style sharp null (\eqn{\delta = 0} recovers the unshifted
#' resample), not a proportional-hazards sharp null; \code{delta} is on the same log-time
#' scale used elsewhere in the package's AFT/Weibull machinery, not the log-hazard-ratio
#' scale of the returned \eqn{\hat\beta_T}.
#'
#' \strong{Resampling scheme.} \code{i_mat} and \code{w_mat} are assumed pre-generated by
#' the caller (e.g. via the package's bootstrap or randomization-draw machinery) and are
#' not validated here: \code{i_mat} need not be a permutation (indices may repeat, as in a
#' nonparametric bootstrap draw with replacement, or may be a permutation, as in a
#' randomization test) and \code{w_mat} need not respect any particular design's
#' assignment-probability structure — whatever exchangeability or randomization-validity
#' properties the resulting reference distribution has are entirely a property of how the
#' caller generated \code{i_mat}/\code{w_mat}, not of this function.
#'
#' \strong{Non-convergence and missingness.} A draw's entry in the output is \code{NA} if
#' the Newton-Raphson fit fails to converge within \code{maxit} iterations or the fitted
#' coefficient is non-finite; callers must handle \code{NA} entries (e.g. by omission) when
#' computing empirical quantiles or tail probabilities from the returned vector.
#'
#' \strong{Parallelism and reproducibility.} When compiled with OpenMP support and
#' \code{num_cores > 1}, draws are processed in parallel via
#' \code{#pragma omp parallel for schedule(dynamic)}; each draw is a self-contained fit with
#' no shared mutable state across draws (aside from writing to disjoint output slots), so
#' results are deterministic given \code{i_mat}/\code{w_mat} regardless of the number of
#' threads or scheduling order — this function consumes no RNG state itself, since the
#' randomness lives entirely in how the caller generated \code{i_mat} and \code{w_mat}.
#'
#' \strong{Complexity.} \eqn{O(B \cdot n \log n)} for the \eqn{B} independent single-
#' covariate Cox fits (dominated by the per-draw \code{CoxData} sort), parallelized across
#' \code{num_cores} threads when available; memory use is \eqn{O(n)} per in-flight draw.
#'
#' @param y0 Numeric vector of original survival times (event or censoring time), length
#'   \eqn{n}; not itself resampled — \code{i_mat} indexes into this vector per draw.
#' @param dead Numeric vector of length \eqn{n} with values in \code{{0, 1}} giving the
#'   event indicator (1 = event, 0 = right-censored) for each original row, indexed by
#'   \code{i_mat} per draw.
#' @param i_mat Integer matrix (\eqn{n \times B}) of 1-based row indices into \code{y0}/
#'   \code{dead}, one resampled dataset per column.
#' @param w_mat Integer matrix (\eqn{n \times B}) of treatment assignments in \code{{0, 1}},
#'   one resampled assignment vector per column, aligned with the corresponding column of
#'   \code{i_mat}.
#' @param delta Sharp-null log-time shift applied multiplicatively (\eqn{e^\delta}) to the
#'   working survival time of treated (\code{w == 1}) resampled subjects; \code{delta = 0}
#'   leaves times unshifted. The shift is applied to event and censoring times alike, with
#'   \code{dead} carried over unchanged — the residual construction of rank-based AFT
#'   inference (Tsiatis 1990, \doi{10.1214/aos/1176347504}; Wei, Ying and Lin 1990,
#'   \doi{10.1093/biomet/77.4.845}; Jin, Lin, Wei and Ying 2003,
#'   \doi{10.1093/biomet/90.2.341}), valid under independent censoring and exact in finite
#'   samples only when censoring times share the accelerated clock. Note that \eqn{\delta}
#'   is a log time-ratio while the returned \eqn{\hat\beta_T} is a log hazard ratio; the
#'   two coincide only under a parametric link the Cox model does not supply (see
#'   \code{\link[EDI:InferenceSurvivalStratCoxPHRegr]{InferenceSurvivalStratCoxPHRegr}}).
#' @param num_cores Number of OpenMP threads to use for parallelizing across draws
#'   (ignored, and draws run sequentially, when the package is built without OpenMP
#'   support).
#' @return Numeric vector of length \code{B = ncol(i_mat)} with the fitted treatment
#'   log-hazard-ratio \eqn{\hat\beta_T} for each draw, or \code{NA_real_} for draws whose
#'   Cox fit failed to converge.
#' @seealso \code{\link{fast_coxph_regression}} for the underlying Cox partial-likelihood
#'   model and its references; \code{\link{build_cox_data_cache_cpp}} for the per-draw
#'   sorted risk-set construction each draw performs internally.
#'   See also \href{https://en.wikipedia.org/wiki/Randomization_test}{randomization test}
#'   and \href{https://en.wikipedia.org/wiki/Bootstrapping_(statistics)}{bootstrap} for
#'   background on resampling-based reference distributions.
#' @export
#' @keywords internal
compute_coxph_rand_bootstrap_cpp = function(y0, dead, i_mat, w_mat, delta, num_cores){
	.Deprecated(msg = "`compute_coxph_rand_bootstrap_cpp()` is deprecated. Use `InferenceSurvivalCoxPHRegr` for Cox model inference.")
	.compute_coxph_rand_bootstrap_cpp(y0, dead, i_mat, w_mat, delta, num_cores)
}
