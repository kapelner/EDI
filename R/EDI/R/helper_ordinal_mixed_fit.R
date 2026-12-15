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

# v1.0.6-TODO-238 (owner ruling DECISION-v1.0.6-TODO-238 (b), 2026-12-15): with no matched pair (every row its own
# group: a KK design whose design formula has no covariate, or whose covariates matched no one, puts every subject in
# the reservoir) the random-intercept variance is not identified by within-pair correlation. For the probit link it is
# not identified at all (P(Y <= k) = Phi((alpha_k - eta) / sqrt(1 + sigma^2)) for a singleton), and for logit /
# cloglog only through the link's shape, so the fit slid along that ridge (diamonds, KK21stepwise, beta 0.5: estimates
# NA, 9.86 and 18.4; the Bayesian-bootstrap CI sat 0.6-0.9 away from the estimate). Every procedure of the ordinal KK
# CLMM / GLMM classes then fits the sigma_b = 0 model, i.e. the fixed-effects cumulative-link model on all subjects,
# through the same kernels: a one-node Gauss-Hermite rule (its only node is 0, so the random intercept drops out of
# the likelihood exactly) with log sigma held fixed at the kernel's lower boundary (fixed_idx), so it is not a free
# parameter (no score, no information, not counted). TRUE when no group has two or more rows.
kk_ordinal_groups_all_singletons = function(group_id){
	group_id = group_id[!is.na(group_id)]
	length(group_id) > 0L && !anyDuplicated(group_id)
}

# The value log sigma is held at in the no-pair (sigma_b = 0) fit: the lower boundary of each kernel's log sigma (the
# CLMM engine's soft penalty starts below -5, where it is still 0; the ordinal GLMM kernel clamps at -8, its
# max_abs_log_sigma default). With the one-node rule the likelihood does not depend on it.
KK_ORDINAL_NO_PAIR_LOG_SIGMA = c(clmm = -5, glmm = -8)

# Whether the design behind this inference object formed no matched pair (every subject in the reservoir). Decided
# once, from the design's own match structure, at construction, so every refit of the object (randomization redraws,
# bootstrap and jackknife samples, likelihood-test null fits) uses the same model.
kk_ordinal_design_has_no_pairs = function(m, n){
	m = if (is.null(m)) rep(NA_integer_, n) else as.integer(m)
	m[is.na(m)] = 0L
	!any(m > 0L & duplicated(m))
}

# Adds the sigma_b = 0 settings to a fast_ordinal_clmm_cpp / fast_ordinal_glmm_cpp argument list: n_gh = 1 and log
# sigma (parameter `total`, 1-based) fixed at `log_sigma`, after any fixed parameters already there.
kk_ordinal_sigma_zero_call_args = function(call_args, total, log_sigma){
	call_args$n_gh = 1L
	fixed_idx = as.integer(call_args$fixed_idx %||% integer(0))
	fixed_values = as.numeric(call_args$fixed_values %||% numeric(0))
	keep = fixed_idx != total
	call_args$fixed_idx = c(fixed_idx[keep], as.integer(total))
	call_args$fixed_values = c(fixed_values[keep], as.numeric(log_sigma))
	if (!is.null(call_args$warm_start_params) && length(call_args$warm_start_params) == total)
		call_args$warm_start_params[total] = as.numeric(log_sigma)
	call_args
}

# One classed warning per inference object (never inside a resampling operation) that no matched pair was formed, so
# the pair random effect is dropped and the fixed-effects model is fitted.
edi_warn_kk_ordinal_no_pairs_once = function(self, private){
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	if (isTRUE(private$kk_ordinal_no_pairs_warned)) return(invisible(FALSE))
	private$kk_ordinal_no_pairs_warned = TRUE
	msg = paste0(
		class(self)[1L], ": the design formed no matched pairs (every subject is in the reservoir, e.g. a KK design ",
		"with no covariates or none that matched), so the pair random-intercept variance is not identified. The pair ",
		"random effect is dropped (sigma_b = 0) and the fixed-effects cumulative-link model is fitted to all subjects in ",
		"every procedure; the estimate is the marginal fixed-effects estimate, with no within-pair correlation used. ",
		"Suppress with suppressWarnings(expr, classes = \"edi_kk_no_matched_pairs_warning\")."
	)
	warning(structure(
		class = c("edi_kk_no_matched_pairs_warning", "warning", "condition"),
		list(message = msg, call = NULL, inference_class = class(self)[1L])
	))
	invisible(TRUE)
}
