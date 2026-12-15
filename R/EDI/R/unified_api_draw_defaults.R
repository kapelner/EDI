# Refs: DECISION-v1.1.0-TODO-299g; DECISION-v1.1.0-TODO-299aq; unified_procedure_api.md §5 and R6 (v1.1.0-TODO-299 Phase 5)
#
# Notation (owner 2026-12-15): N_W is the number of assignments (allocations) a design can make.
#
# The number of resampling draws `"auto"` resolves to, and exact enumeration of the randomization
# distribution.
#
# Bootstrap-type families (ordinary, Bayesian, m-out-of-n, subsampling): an interval gets enough draws for
# 25 in each tail (B = 25 / (alpha / 2) - 1, so 999 at alpha = 0.05), 50 per tail for the types that divide by
# a per-replicate SE or adjust the quantiles (BCa, studentized, bootstrap-t, symmetric percentile-t: 1999); a
# p-value gets 999; a standard error keeps the 1.0.x 501 (DECISION-v1.1.0-TODO-299aq). The parametric bootstrap
# keeps 199 (each replicate is a refit pair) and the Monte Carlo Bartlett correction its 99; neither is changed here.
#
# Randomization (edi_randomization()) and bootstrap randomization (edi_rand_bootstrap()): 999 draws for a
# p-value and 1999 for an interval (the inversion reuses the same draws at every delta). With
# edi_randomization(enumeration = "auto") the randomization test instead uses every assignment the design can
# make when the design's assignment law is uniform over a set it can list, and N_W is at most
# edi_randomization(max_N_W_exact_enumeration = ) (default 10,000) when the statistic is cheap per assignment
# (the score statistic, or a closed-form refit statistic registered in EDI_RAND_CHEAP_REFIT_STATISTIC_CLASSES),
# or at most the smaller of that and the Monte Carlo r it replaces otherwise. The cost guard keeps an enumeration
# from ever costing more than the Monte Carlo test it replaces, except where each assignment costs a dot product
# or a closed-form statistic.

EDI_DEFAULT_RESAMPLING_DRAWS = 999L
EDI_DEFAULT_RANDOMIZATION_CI_DRAWS = 1999L
EDI_BOOTSTRAP_DRAWS_PER_TAIL = 25
EDI_BOOTSTRAP_DRAWS_PER_TAIL_ADJUSTED = 50
EDI_DEFAULT_BOOTSTRAP_SE_DRAWS = 501L
# edi_randomization(max_N_W_exact_enumeration = ) default (DECISION-v1.1.0-TODO-299aq).
EDI_RAND_DEFAULT_MAX_N_W_EXACT_ENUMERATION = 10000L
# edi_randomization(enumeration = "exact") on request: the largest N_W listed (a matrix of n x N_W doubles), unless
# max_N_W_exact_enumeration is larger.
EDI_RAND_ENUMERATION_EXACT_MAX = 100000L
EDI_UNIFIED_RAND_ENUMERATION_VALUES = c("exact", "monte_carlo")

#' The bootstrap interval types that get 50 draws per tail (they adjust the quantiles or divide by a
#' per-replicate standard error, so their tails need more draws).
#' @keywords internal
#' @noRd
edi_bootstrap_adjusted_tail_types = function() {
	c("bca", EDI_BOOTSTRAP_FAMILY_VOCABULARY$se_types)
}

#' The `B` that `"auto"` resolves to for a bootstrap-type family (DECISION-v1.1.0-TODO-299g).
#'
#' @param verb "se" (501, DECISION-v1.1.0-TODO-299aq), "pval" (999) or "ci".
#' @param type The resolved bootstrap type (only read for an interval).
#' @param alpha The interval's alpha (only read for an interval; 0.05 when unknown).
#' @return An integer.
#' @keywords internal
#' @noRd
edi_default_bootstrap_B = function(verb, type = NULL, alpha = NULL) {
	if (identical(verb, "se")) return(EDI_DEFAULT_BOOTSTRAP_SE_DRAWS)
	if (!identical(verb, "ci")) return(EDI_DEFAULT_RESAMPLING_DRAWS)
	if (!is.numeric(alpha) || length(alpha) != 1L || !is.finite(alpha) || alpha <= 0 || alpha >= 1) alpha = 0.05
	per_tail = if (isTRUE(type %in% edi_bootstrap_adjusted_tail_types())) EDI_BOOTSTRAP_DRAWS_PER_TAIL_ADJUSTED else EDI_BOOTSTRAP_DRAWS_PER_TAIL
	# round() first: 25 / 0.025 is 1000.0000000000001 in floating point, which ceiling() would make 1001.
	as.integer(ceiling(round(per_tail / (alpha / 2), 8)) - 1)
}

#' The Monte Carlo `r` (randomization) or `B` (bootstrap randomization) that `"auto"` resolves to.
#' @keywords internal
#' @noRd
edi_default_randomization_draws = function(verb) {
	if (identical(verb, "ci")) EDI_DEFAULT_RANDOMIZATION_CI_DRAWS else EDI_DEFAULT_RESAMPLING_DRAWS
}

# ---- exact enumeration of a design's assignments --------------------------------------------------------

#' The units a design randomizes and how many each treats, when the design's assignment law is uniform
#' over the set those units can make.
#'
#' Each unit is list(idx = subject rows, sizes = the numbers of its subjects that can be treated, all equally
#' likely per assignment). A unit with one size treats a uniformly random subset of that size; a singleton unit
#' with sizes 0:1 is a fair coin. The law is uniform over the product set exactly when every unit's law is: a
#' block treating floor or ceiling of N * prob with random rounding is not (its assignments have unequal
#' probabilities), so it returns NULL. `fixed0` are rows never treated (a matching design's unpaired subject).
#'
#' Supported, by exact class: DesignFixediBCRD (round(n prob_T) treated), DesignFixedBernoulli at prob_T = 0.5,
#' DesignFixedBlocking (blocks whose treated count is fixed; a singleton block at prob_T = 0.5), DesignFixedCluster
#' (a fixed number of treated clusters), DesignFixedBinaryMatch (one treated per pair). Every other design
#' (sequential, KK, rerandomization, optimal, greedy, ...) has a law that is not uniform or not listable: NULL.
#' @keywords internal
#' @noRd
edi_design_uniform_assignment_units = function(des) {
	if (is.null(des)) return(NULL)
	cls = class(des)[1L]
	p = des$.__enclos_env__$private
	n = tryCatch(as.integer(des$get_n()), error = function(e) NA_integer_)
	if (length(n) != 1L || is.na(n) || n < 2L) return(NULL)
	prob = suppressWarnings(as.numeric(p$prob_T))
	block_law = function(groups) {
		units = vector("list", length(groups))
		for (g in seq_along(groups)) {
			idx = groups[[g]]; N = length(idx)
			if (N == 1L) {
				if (!isTRUE(all.equal(prob, 0.5))) return(NULL)
				units[[g]] = list(idx = idx, sizes = 0:1)
				next
			}
			m_floor = floor(N * prob); m_ceiling = ceiling(N * prob)
			# block_ra_batch(): floor when ceiling == N, else a random floor / ceiling unless N * prob is whole
			if (!(m_ceiling == N || m_ceiling == m_floor)) return(NULL)
			units[[g]] = list(idx = idx, sizes = as.integer(m_floor))
		}
		units
	}
	out = tryCatch(switch(cls,
		DesignFixediBCRD = list(units = list(list(idx = seq_len(n), sizes = as.integer(round(n * prob)))), fixed0 = integer()),
		DesignFixedBernoulli = if (isTRUE(all.equal(prob, 0.5))) list(units = lapply(seq_len(n), function(i) list(idx = i, sizes = 0:1)), fixed0 = integer()),
		DesignFixedBlocking = {
			blocks = des$get_block_ids()
			if (length(blocks) != n || anyNA(blocks)) NULL else {
				u = block_law(split(seq_len(n), blocks, drop = TRUE))
				if (is.null(u)) NULL else list(units = u, fixed0 = integer())
			}
		},
		DesignFixedCluster = {
			cl = as.character(p$Xraw[[p$cluster_col]])
			if (length(cl) != n || anyNA(cl)) NULL else {
				f = factor(cl)
				u = block_law(list(seq_len(nlevels(f))))
				# one unit over the clusters, expanded to their subjects when enumerated
				if (is.null(u)) NULL else list(units = u, fixed0 = integer(), cluster_of = as.integer(f), n_clusters = nlevels(f))
			}
		},
		DesignFixedBinaryMatch = {
			pairs = p$bms$indicies_pairs
			if (is.null(p$m) || is.null(pairs)) {
				# no covariates: the design falls back to complete randomization of n / 2
				if (n %% 2L) NULL else list(units = list(list(idx = seq_len(n), sizes = as.integer(n / 2L))), fixed0 = integer())
			} else {
				pairs = as.matrix(pairs)
				if (ncol(pairs) != 2L || !nrow(pairs) || anyNA(pairs)) NULL else
					list(units = lapply(seq_len(nrow(pairs)), function(i) list(idx = as.integer(pairs[i, ]), sizes = 1L)),
						fixed0 = setdiff(seq_len(n), as.integer(pairs)))
			}
		},
		NULL), error = function(e) NULL)
	if (is.null(out)) return(NULL)
	out$n = n
	out
}

#' N_W, the number of assignments a design can make, when its law is uniform over a listable set (else NULL).
#' Stops counting past `cap` (returns Inf), so a large design costs nothing.
#' @keywords internal
#' @noRd
edi_design_assignment_count = function(des, cap = EDI_RAND_ENUMERATION_EXACT_MAX) {
	law = edi_design_uniform_assignment_units(des)
	if (is.null(law)) return(NULL)
	total = 1
	for (u in law$units) {
		N = length(u$idx)
		total = total * sum(choose(N, u$sizes))
		if (total > cap) return(Inf)
	}
	total
}

#' Every assignment of a design with a uniform listable law, one column each (n x N_W, 0 / 1 doubles), or NULL.
#' @keywords internal
#' @noRd
edi_design_enumerate_assignments = function(des, cap = EDI_RAND_ENUMERATION_EXACT_MAX) {
	law = edi_design_uniform_assignment_units(des)
	if (is.null(law)) return(NULL)
	N_W = edi_design_assignment_count(des, cap)
	if (is.null(N_W) || !is.finite(N_W)) return(NULL)
	clusters = !is.null(law$cluster_of)
	rows = if (clusters) law$n_clusters else law$n
	W = matrix(0, nrow = rows, ncol = 1L)
	for (u in law$units) {
		N = length(u$idx)
		# the unit's own assignments: N x c_u
		opts = do.call(cbind, lapply(u$sizes, function(k) {
			if (k == 0L) return(matrix(0, N, 1L))
			if (k == N) return(matrix(1, N, 1L))
			cmb = utils::combn(N, k)
			M = matrix(0, N, ncol(cmb))
			M[cbind(as.vector(cmb), rep(seq_len(ncol(cmb)), each = k))] = 1
			M
		}))
		c_u = ncol(opts); c_w = ncol(W)
		W = W[, rep(seq_len(c_w), times = c_u), drop = FALSE]
		W[u$idx, ] = opts[, rep(seq_len(c_u), each = c_w), drop = FALSE]
	}
	if (clusters) W = W[law$cluster_of, , drop = FALSE]
	storage.mode(W) = "double"
	W
}

#' Whether a class's own (refit) randomization statistic is cheap per assignment: closed form, no iterative
#' refit (DECISION-v1.1.0-TODO-299g cost guard, unified_procedure_api.md R6).
#' @keywords internal
#' @noRd
edi_rand_statistic_is_cheap = function(inf, statistic) {
	if (identical(statistic, "score")) return(TRUE)
	any(class(inf) %in% EDI_RAND_CHEAP_REFIT_STATISTIC_CLASSES)
}

#' Resolve edi_randomization(enumeration = , r = ) for one call (DECISION-v1.1.0-TODO-299g).
#'
#' Returns list(enumeration = "exact" / "monte_carlo", r = the number of reference assignments). Under "exact"
#' r is N_W - 1: every assignment except the realized one, which the (1 + b) / (1 + r) rule counts once, so the
#' p-value is the exact b / N_W. "auto" picks "exact" only where N_W <= max_N_W_exact_enumeration (default 10,000)
#' and the statistic is cheap, or N_W <= min(max_N_W_exact_enumeration, the Monte Carlo r) otherwise
#' (DECISION-v1.1.0-TODO-299aq), the call supplies no draws and gives no r, and an interval would still have draws
#' enough to reject at alpha (else Monte Carlo, whose search then falls back as configured). Explicit "exact" lists
#' up to max(EDI_RAND_ENUMERATION_EXACT_MAX, max_N_W_exact_enumeration) assignments.
#' @keywords internal
#' @noRd
edi_resolve_rand_enumeration = function(inf, verb, args, is_auto, statistic, alpha = NULL) {
	mc_r = edi_default_randomization_draws(verb)
	enumeration = args$enumeration
	r_auto = is_auto(args$r)
	if (!is.null(args$permutations)) {
		# supplied draws: Monte Carlo over them; "auto" r takes at most the default number of them
		supplied = tryCatch({
			pm = args$permutations
			if (is.matrix(pm)) ncol(pm) else if (is.list(pm) && !is.null(pm$w_mat)) ncol(pm$w_mat) else length(pm)
		}, error = function(e) NA_integer_)
		r = if (r_auto) as.integer(if (is.finite(supplied) && supplied >= 1L) min(mc_r, supplied) else mc_r) else as.integer(args$r)
		return(list(enumeration = "monte_carlo", r = r))
	}
	if (identical(enumeration, "monte_carlo") || (is_auto(enumeration) && !r_auto)) {
		return(list(enumeration = "monte_carlo", r = if (r_auto) mc_r else as.integer(args$r)))
	}
	des = inf$.__enclos_env__$private$des_obj
	max_N_W = edi_rand_max_N_W_exact_enumeration(args)
	if (identical(enumeration, "exact")) {
		N_W = edi_design_assignment_count(des, max(EDI_RAND_ENUMERATION_EXACT_MAX, max_N_W))
		return(list(enumeration = "exact", r = if (is.numeric(N_W) && is.finite(N_W) && N_W >= 2) as.integer(N_W - 1) else NA_integer_, N_W = N_W))
	}
	# "auto" (DECISION-v1.1.0-TODO-299aq: the user's cap; the cost guard keeps an expensive statistic at most at
	# the Monte Carlo r)
	limit = if (edi_rand_statistic_is_cheap(inf, statistic)) max_N_W else min(max_N_W, mc_r)
	N_W = edi_design_assignment_count(des, limit)
	ok = is.numeric(N_W) && is.finite(N_W) && N_W >= 2 && N_W <= limit
	if (ok && identical(verb, "ci")) ok = (N_W - 1) >= edi_randomization_ci_min_r(if (is.numeric(alpha) && length(alpha) == 1L && is.finite(alpha)) alpha else 0.05)
	if (ok) list(enumeration = "exact", r = as.integer(N_W - 1), N_W = N_W) else list(enumeration = "monte_carlo", r = mc_r)
}

#' edi_randomization(max_N_W_exact_enumeration = ) as given, else its default.
#' @keywords internal
#' @noRd
edi_rand_max_N_W_exact_enumeration = function(args) {
	v = args$max_N_W_exact_enumeration
	if (is.numeric(v) && length(v) == 1L && !is.na(v)) v else EDI_RAND_DEFAULT_MAX_N_W_EXACT_ENUMERATION
}

#' The reference assignments of an exact randomization test: every assignment the design can make except one
#' copy of the realized one (v1.2.0-TODO-263: the +1 counts it), as generate_permutations() returns them.
#' Cached on the design object next to the Monte Carlo draws. NULL when the realized assignment is not among
#' them (then the design's law is not what this file assumes, and the caller refuses).
#' @keywords internal
#' @noRd
edi_rand_enumerated_permutations = function(private, cap = EDI_RAND_ENUMERATION_EXACT_MAX) {
	des_priv = private$des_obj_priv_int
	w = as.numeric(private$w)
	key = paste0("enumeration|", private$stable_signature(list(class = class(private$des_obj), n = private$n,
		prob_T = private$prob_T, m = des_priv$m, strata_cols = des_priv$strata_cols, w = w)))
	cached = des_priv$permutations_cache[[key]]
	if (!is.null(cached)) return(cached)
	W = edi_design_enumerate_assignments(private$des_obj, max(EDI_RAND_ENUMERATION_EXACT_MAX, cap))
	if (is.null(W) || nrow(W) != length(w)) return(NULL)
	is_w = which(colSums(abs(W - w)) == 0)
	if (!length(is_w)) return(NULL)
	perms = list(w_mat = W[, -is_w[1L], drop = FALSE], m_mat = NULL, draw_seeds = NULL)
	des_priv$permutations_cache[[key]] = perms
	perms
}
