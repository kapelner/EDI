# Binary/KK matching structure builders and the KK matched-pair reservoir/bootstrap internals.

# Compute non-bipartite pair-matching structure from a covariate matrix.
# Returns a list with $indicies_pairs (n/2 x 2 integer matrix, 1-based row indices).
# Uses Euclidean distance by default; Mahalanobis if mahal_match = TRUE.
# `match_objective = "squared_distance"` preserves the EDI <= 1.0.4 objective.
# For p == 1 the subjects are simply ordered and paired consecutively.
compute_binary_match_structure = function(X, mahal_match = FALSE,
		match_objective = c("distance", "squared_distance")) {
	match_objective = match.arg(match_objective)
	assert_nbpmatching_installed("compute_binary_match_structure")
	n = nrow(X)
	p = ncol(X)
	if (n %% 2L != 0L) {
		stop("Design matrix must have an even number of rows for binary matching.")
	}
	if (p == 1L) {
		indicies_pairs = matrix(order(X[, 1L]), ncol = 2L, byrow = TRUE)
	} else {
		if (mahal_match) {
			S = edi_var(X)
			S_inv = tryCatch(solve(S), error = function(e) NULL)
			if (is.null(S_inv)) {
				ridge = 1e-8
				for (i in seq_len(6L)) {
					S_inv = tryCatch(solve(S + diag(ridge, ncol(S))), error = function(e) NULL)
					if (!is.null(S_inv)) break
					ridge = ridge * 10
				}
			}
			if (is.null(S_inv)) stop("Covariance matrix is singular; cannot compute Mahalanobis distances.")
			# d_Mahal(xi,xj)^2 = ||U(xi-xj)||^2 where U = chol(S_inv) (U'U = S_inv).
			# Transform X -> X %*% t(U) so squared Euclidean == squared Mahalanobis.
			U = chol(S_inv)
			D = as.matrix(stats::dist(X %*% t(U)))^2
		} else {
			D = as.matrix(stats::dist(X))^2
		}
		if (match_objective == "distance") D = sqrt(D)
		# nbpMatching::distancematrix documents that diagonal entries are ignored
		# and explicitly prefers zero because very large values distort its scaling.
		diag(D) = 0
		indicies_pairs = as.matrix(
			nbpMatching::nonbimatch(nbpMatching::distancematrix(D))$matches[, c("Group1.Row", "Group2.Row")]
		)
		for (i in seq_len(n)) {
			indicies_pairs[i, ] = sort(indicies_pairs[i, ])
		}
		indicies_pairs = unique(indicies_pairs)
	}
	list(indicies_pairs = indicies_pairs, indices_pairs = indicies_pairs, n = n, p = p)
}

# Classifies which custom-DGP hooks (if any) are active for a run/cell.
# Shared by the SimulationFramework worker (tags each result row) and the
# report's reference-combo grid (must agree on the same value to join on it).
compute_simulation_mode = function(custom_dgp, custom_replication_data_generator, custom_apply_treatment_and_noise, make_estimand_fn) {
	if (!is.null(custom_dgp)) {
		return("custom_dgp")
	}
	parts = c(
		if (!is.null(custom_replication_data_generator)) "crdg",
		if (!is.null(custom_apply_treatment_and_noise))  "catn",
		if (!is.null(make_estimand_fn))                  "cte"
	)
	if (length(parts) == 0L) "standard" else paste(parts, collapse = "+")
}

.compute_kk_basic_match_data = function(X, n, y, w, m_vec){
	if (is.null(m_vec)){
		m_vec = rep(NA_integer_, n)
	}
	m_vec[is.na(m_vec)] = 0
	compute_zhang_match_data_cpp(X, y, w, m_vec)
}

# Normalizes a raw KK matching-on-the-fly pair-id vector (possibly NULL, possibly
# containing NAs for unmatched subjects) and splits it into matched vs. reservoir
# subject indices. This is the boilerplate every IVWC-style KK inference class
# repeats before fitting a matched-pairs component and a separate reservoir
# component (interval_censored_survival_response.md TODO-25): normalize m_vec,
# then matched_idx/i_matched = which(m_vec > 0L), reservoir_idx/i_reservoir =
# which(m_vec == 0L). Deliberately does NOT also subset y/dead/w/X — call sites
# need those sliced into different shapes (some build a KKstats-style list, some
# call straight into a fit_cox_model()-style helper, some need bare X[idx, ]), so
# only the index computation itself is centralized here.
split_kk_matched_reservoir_idx = function(m_vec, n){
	if (is.null(m_vec)) m_vec = rep(NA_integer_, n)
	m_vec = as.integer(m_vec)
	m_vec[is.na(m_vec)] = 0L
	list(
		m_vec = m_vec,
		matched_idx = which(m_vec > 0L),
		reservoir_idx = which(m_vec == 0L)
	)
}

# Cached variant: the X/m structural part (X_matched_diffs, X_matched_diffs_full,
# X_reservoir, m) depends only on m_vec and X, never on y or w.
#
# Reuse structure across inference objects on the same design when their match
# vector agrees with the design's. Bootstrap samples with a different match
# structure are computed afresh.
.compute_kk_match_data_cached = function(des_priv, X, n, y, w, m_vec,
		structure_key, match_key, structural_fields, compute_full, compute_wy) {
	if (is.null(m_vec)) m_vec = rep(NA_integer_, n)
	m_vec[is.na(m_vec)] = 0L

	if (!is.null(des_priv) &&
	    !is.null(des_priv[[structure_key]]) &&
	    identical(m_vec, des_priv[[match_key]]) &&
	    ncol(X) == ncol(des_priv[[structure_key]]$X_reservoir)) {
		wy = compute_wy(as.integer(w), as.numeric(y), as.integer(m_vec))
		return(c(des_priv[[structure_key]], wy))
	}

	full = compute_full(as.matrix(X), as.numeric(y), as.integer(w), as.integer(m_vec))
	if (!is.null(des_priv)) {
		des_m = des_priv$m
		if (is.null(des_m)) des_m = rep(NA_integer_, n)
		des_m[is.na(des_m)] = 0L
		if (identical(m_vec, des_m)) {
			des_priv[[structure_key]] = full[structural_fields]
			des_priv[[match_key]] = m_vec
		}
	}
	full
}

.compute_kk_basic_match_data_cached = function(private_env, des_priv, X, n, y, w, m_vec){
	.compute_kk_match_data_cached(des_priv, X, n, y, w, m_vec, "xm_structural", "xm_m_vec",
		c("m", "X_matched_diffs", "X_matched_diffs_full", "X_reservoir"),
		compute_zhang_match_data_cpp, compute_matching_wy_stats_cpp)
}

.compute_kk_lin_basic_match_data = function(X, n, y, w, m_vec){
	if (is.null(m_vec)){
		m_vec = rep(NA_integer_, n)
	}
	m_vec[is.na(m_vec)] = 0
	compute_matching_lin_match_data_cpp(X, y, w, m_vec)
}

# Cached variant for the lin (means + diffs) C++ path. Same hierarchy as above.
.compute_kk_lin_basic_match_data_cached = function(private_env, des_priv, X, n, y, w, m_vec){
	.compute_kk_match_data_cached(des_priv, X, n, y, w, m_vec, "lin_xm_structural", "lin_xm_m_vec",
		c("m", "X_matched_diffs_full", "X_matched_means_full", "X_reservoir"),
		compute_matching_lin_match_data_cpp, compute_matching_lin_wy_stats_cpp)
}

# `X`, `row_weights`: the design and weights of one bootstrap draw's refit. summary.rq()
# reads weights as sampling weights (meat tau (1 - tau) sum_i w_i^2 x_i x_i'); a bootstrap
# draw's are row multiplicities, so its meat is tau (1 - tau) sum_i w_i x_i x_i'
# (v1.0.7-TODO-184; with w_i^2 the replicate variance is about twice the observed fit's).
.extract_se_from_rq_fit = function(fit, coef_name, X = NULL, row_weights = NULL){
	if (!is.null(row_weights)) return(.extract_bootstrap_se_from_rq_fit(fit, coef_name, X, row_weights))
	is_bad_se = function(x) !is.finite(x) || x <= 0 || x > EDI_SEPARATION_THRESHOLD

	se = tryCatch({
		s_fit = suppressWarnings(summary(fit, se = "nid"))
		ct = s_fit$coefficients
		if (coef_name %in% rownames(ct)) ct[coef_name, "Std. Error"] else NA_real_
	}, error = function(e) NA_real_)

	if (is_bad_se(se)){
		se = tryCatch({
			s_fit = suppressWarnings(summary(fit, se = "iid"))
			ct = s_fit$coefficients
			if (coef_name %in% rownames(ct)) ct[coef_name, "Std. Error"] else NA_real_
		}, error = function(e) NA_real_)
	}

	if (is_bad_se(se)) NA_real_ else se
}

.extract_bootstrap_se_from_rq_fit = function(fit, coef_name, X, row_weights){
	is_bad_se = function(x) length(x) != 1L || !is.finite(x) || x <= 0 || x > EDI_SEPARATION_THRESHOLD
	j = match(coef_name, names(stats::coef(fit)))
	if (is.na(j)) return(NA_real_)
	w = as.numeric(row_weights)
	w_scale = mean(w)
	if (!is.finite(w_scale) || w_scale <= 0) return(NA_real_)
	XtX = crossprod(X * sqrt(w)) # sum_i w_i x_i x_i'
	tau = fit$tau
	se = tryCatch({
		s_fit = suppressWarnings(summary(fit, se = "nid", covariance = TRUE))
		# Hinv = (sum_i w_i f_i x_i x_i')^-1 and the meat are both linear in the weights' scale
		sqrt(w_scale * tau * (1 - tau) * (s_fit$Hinv %*% XtX %*% s_fit$Hinv)[j, j])
	}, error = function(e) NA_real_)
	if (is_bad_se(se)){
		se = tryCatch({
			s_fit = suppressWarnings(summary(fit, se = "iid", covariance = TRUE))
			sqrt(tau * (1 - tau) * solve(XtX)[j, j] / w_scale) / s_fit$scale # the sparsity is on w * residual
		}, error = function(e) NA_real_)
	}
	if (is_bad_se(se)) NA_real_ else se
}

# v1.1.0-TODO-294 plan TODO-23: the quantile-regression classes
# (InferenceContinQuantileRegr, InferencePropQuantileRegr and the KK quantile OneLik
# classes) record the design, response, coefficients and case weights of the fit
# behind their current estimate, so the kernel sandwich pieces are taken at exactly
# that fit. The numbers are computed in C++ (quantile_regr_sandwich_parts_cpp).
.cache_quantile_sandwich_inputs = function(private, X, y, coefficients, j_treat, weights = NULL){
	private$cached_values$quantile_sandwich_inputs = list(
		X = X,
		y = as.numeric(y),
		coefficients = as.numeric(coefficients),
		j_treat = as.integer(j_treat),
		weights = if (is.null(weights)) NULL else as.numeric(weights)
	)
	invisible(NULL)
}

# The sandwich pieces (Powell kernel bread, Hall-Sheather / Bofinger bandwidth,
# subgradient scores) of the quantile fit cached by .cache_quantile_sandwich_inputs();
# NULL when no fit is cached (fit the class first). With the cached coefficients,
# `vcov_ker` is quantreg::summary.rq(se = "ker", hs = hs)$cov, and the engine's
# HC0 / CR0a on `scores` and `bread` give the unit-level and cluster
# (Parente & Santos Silva 2016) score sandwiches.
# Defaults (DECISION-v1.1.0-TODO-294z, owner 2026-12-16): Gaussian kernel as
# quantreg::summary.rq(se = "ker"); kernel = "uniform" gives the Powell kernel of
# Stata's qreg2 (Machado, Parente & Santos Silva; Parente & Santos Silva 2016);
# Hall-Sheather bandwidth (hs = TRUE); interpolated points scored tau.
edi_quantile_regr_sandwich_parts = function(private, hs = TRUE, kernel = c("gaussian", "uniform")){
	kernel = match.arg(kernel)
	inp = private$cached_values$quantile_sandwich_inputs
	if (is.null(inp)) return(NULL)
	parts = quantile_regr_sandwich_parts_cpp(inp$X, inp$y, inp$coefficients, private$tau,
		hs = isTRUE(hs), kernel = kernel, weights = inp$weights)
	cn = colnames(inp$X)
	if (!is.null(cn)) {
		if (!is.null(parts$scores)) colnames(parts$scores) = cn
		for (nm in c("information", "bread", "meat_iid", "vcov_ker")) {
			if (!is.null(parts[[nm]])) dimnames(parts[[nm]]) = list(cn, cn)
		}
	}
	parts$coefficients = stats::setNames(inp$coefficients, cn)
	parts$j_treat = inp$j_treat
	parts$X = inp$X
	parts
}

# v1.1.0-TODO-294 plan TODO-12: the quantile classes' private$wald_cluster_parts() hook (registry sandwich_fit
# "cluster", wald_quantile_options_supported): edi_wald(se = "CR0" / "CR0b" / "CR1") is the cluster sandwich of Parente &
# Santos Silva (2016) -- the subgradient scores w_i x_i (tau - 1{r_i < 0}) summed per cluster, with the Powell (1991)
# kernel-density bread (sum_i f_i x_i x_i')^-1 -- computed by the C++ engine hc_meat_cpp() on the C++ pieces of
# quantile_regr_sandwich_parts_cpp() (edi_unified_wald_glm_sandwich_fit(kind = "cluster")). `fit` refits the class's
# own (full) quantile fit first, so the pieces are taken at the fit behind compute_estimate(). `density` is the call's
# list(kernel, bandwidth) from edi_wald(quantile_kernel = , quantile_bandwidth = ) (NULL: the defaults, Gaussian kernel
# and Hall-Sheather, DECISION-v1.1.0-TODO-294z). `stacked = TRUE` for the KK stacked fits: their rows (one per
# matched-pair difference, one per reservoir subject) are independent, so each row is its own cluster
# (DECISION-v1.1.0-TODO-294ah pending); otherwise the rows are the design's subjects and the design's clusters (or KK
# pairs) are used. Interpolated points (|residual| <= sqrt(eps)) are scored tau.
edi_quantile_wald_cluster_parts = function(private, fit, density = NULL, stacked = FALSE){
	fit()
	kernel = density$kernel %||% "gaussian"
	bandwidth = density$bandwidth %||% "hall_sheather"
	parts = tryCatch(edi_quantile_regr_sandwich_parts(private, hs = identical(bandwidth, "hall_sheather"), kernel = kernel),
		error = function(e) list(available = FALSE, reason = "quantile_sandwich_parts_unavailable"))
	if (is.null(parts)) return(edi_wald_cluster_parts(private, NULL))
	if (isFALSE(parts$available)) return(edi_wald_cluster_parts(private, parts))
	j = as.integer(parts$j_treat)
	sp = list(scores = parts$scores, bread = parts$bread, param_idx = seq_len(ncol(as.matrix(parts$bread))), X = parts$X)
	edi_wald_cluster_parts(private, sp, cluster_ids = if (stacked) seq_len(nrow(as.matrix(parts$scores))) else NULL, j = j,
		estimate = as.numeric(parts$coefficients)[j],
		# the non-KK fit's columns are the summary table's coefficients; the stacked fit's are not
		coef_names = if (stacked) NULL else colnames(parts$X))
}

.complete_pair_index_matrix = function(pair_id){
	pair_id = as.integer(pair_id)
	valid = !is.na(pair_id) & pair_id > 0L
	if (!any(valid)) return(matrix(integer(0), ncol = 2))
	pair_rows = split(which(valid), pair_id[valid])
	pair_rows = pair_rows[lengths(pair_rows) == 2L]
	if (length(pair_rows) == 0L) return(matrix(integer(0), ncol = 2))
	pair_mat = do.call(rbind, lapply(pair_rows, function(idx) sort(as.integer(idx))))
	storage.mode(pair_mat) = "integer"
	pair_mat
}

