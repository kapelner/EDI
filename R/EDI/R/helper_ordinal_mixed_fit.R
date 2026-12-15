# v1.1.0-TODO-321 (DECISION-v1.1.0-TODO-321: no R fallback, C++ only): the ordinal KK CLMM and KK GLMM
# Bayesian-bootstrap refits are EDI's native random-intercept kernels with case weights
# (fast_ordinal_clmm_cpp / fast_ordinal_glmm_cpp, `weights =`), which multiply each cluster's integrated
# log-likelihood by its weight (DECISION-v1.1.0-TODO-321c: outside the integral, so integer weights equal
# replicating whole clusters; ordinal::clmm(weights = ) weights each row inside the integral instead). The
# ordinal::clmm / ordinal::clm refit that used to live here, and the cloglog link-name probe it needed
# (ordinal::clmm's "cloglog" and "loglog" names are swapped upstream), are gone; the golden tests call
# ordinal::clmm directly with the mapping in their own helper.

# The rows a weighted ordinal random-intercept refit uses: positive, finite weight and a finite
# response. The response is recoded to 1..K over the categories those rows contain (a category with
# no positive-weight row has no identified threshold), as the old clmm refit's ordered() did.
# Returns NULL when fewer than two categories remain.
kk_ordinal_weighted_refit_rows = function(y, X, group_id, row_weights){
	row_weights = as.numeric(row_weights)
	y = as.numeric(y)
	ok = is.finite(row_weights) & row_weights > 0 & is.finite(y)
	if (!any(ok)) return(NULL)
	levels_y = sort(unique(y[ok]))
	if (length(levels_y) < 2L) return(NULL)
	X = as.matrix(X)[ok, , drop = FALSE]
	storage.mode(X) = "double"
	list(
		X = X,
		y = as.integer(match(y[ok], levels_y)),
		group_id = as.integer(group_id[ok]),
		weights = row_weights[ok],
		K = length(levels_y)
	)
}

# v1.0.6-TODO-238: with no matched pair (every row its own group: a KK design whose design formula has no
# covariate, e.g. KK21stepwise with design_formula = ~1, puts every subject in the reservoir) the
# random-intercept variance is not identified by within-pair correlation. For the probit link it is not
# identified at all (P(Y <= k) = Phi((alpha_k - eta) / sqrt(1 + sigma^2)) for a singleton), and for logit /
# cloglog only through the link's shape, so a reweighted refit can slide along the ridge to a large sigma and
# rescale beta_T: the Bayesian-bootstrap percentile CI sat 0.6-0.9 from the estimate. In that case the weighted
# refit holds log sigma at the observed fit's own value, so it re-estimates the same model the estimate came
# from. TRUE when no group has two or more rows.
kk_ordinal_groups_all_singletons = function(group_id){
	group_id = group_id[!is.na(group_id)]
	length(group_id) > 0L && !anyDuplicated(group_id)
}

# The observed (unweighted) fit's log sigma when every group is a singleton, else NULL; NULL as well when
# the observed fit failed. Read from private$cached_mod (the estimate's fit) when it is there, otherwise
# the class's own unweighted fit is run once (private$shared(estimate_only = TRUE)) with the cached
# values put back afterwards, so a weighted draw's beta_hat_T is not lost. Cached per object.
kk_ordinal_unpaired_observed_log_sigma = function(private, group_id){
	if (!kk_ordinal_groups_all_singletons(group_id)) return(NULL)
	cached = private$cached_values$kk_unpaired_observed_log_sigma
	if (is.null(cached)) {
		log_sigma = if (is.null(private$cached_mod)) NULL else private$cached_mod$log_sigma
		if (is.null(log_sigma)) {
			saved = private$cached_values
			private$cached_values$beta_hat_T = NULL
			private$cached_values$s_beta_hat_T = NULL
			suppressWarnings(tryCatch(private$shared(estimate_only = TRUE), error = function(e) NULL))
			log_sigma = if (is.null(private$cached_mod)) NULL else private$cached_mod$log_sigma
			private$cached_values = saved
		}
		cached = as.numeric(log_sigma %||% NA_real_)[1L]
		private$cached_values$kk_unpaired_observed_log_sigma = cached
	}
	if (is.finite(cached)) cached else NULL
}
