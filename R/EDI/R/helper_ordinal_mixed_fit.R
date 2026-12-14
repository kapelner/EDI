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
