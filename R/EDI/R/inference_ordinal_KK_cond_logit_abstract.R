ordinal_cond_clogit_compute_setup = function(private_env){
	m_vec = private_env$m
	if (is.null(m_vec)) m_vec = rep(NA_integer_, private_env$n)
	m_vec[is.na(m_vec)] = 0L

	strata_ids = m_vec
	reservoir_idx = which(strata_ids == 0L)
	if (length(reservoir_idx) > 0L){
		strata_ids[reservoir_idx] = max(strata_ids) + seq_along(reservoir_idx)
	}

	y_ord = as.integer(factor(private_env$y, ordered = TRUE))
	K = max(y_ord)

	list(
		strata_ids = strata_ids,
		y_ord = y_ord,
		K = K,
		n_alpha = K - 1L
	)
}





# The expanded (stacked-binary) conditional data the full fit and the weighted
# bootstrap refit both use: expand_fun()'s rows (subject i's trials in ascending
# cut order, subjects in order) with each subject's covariates repeated on its
# rows; row_subject maps every expanded row to its subject (v1.1.0-TODO-320).
ordinal_cond_clogit_expanded_design = function(private_env, expand_fun, trials_fun, setup){
	expanded = expand_fun(
		as.integer(setup$y_ord),
		as.integer(private_env$w),
		as.integer(setup$strata_ids),
		as.integer(setup$K)
	)

	X = private_env$get_X()
	X_stack_list = list()
	n_trials = integer(private_env$n)
	for (i in seq_len(private_env$n)) {
		trials_i = trials_fun(setup$y_ord[i], setup$n_alpha)
		n_trials[i] = length(trials_i)
		if (length(trials_i) > 0L) {
			X_stack_list[[i]] = matrix(rep(X[i, ], each = length(trials_i)), nrow = length(trials_i))
		}
	}
	X_stack = do.call(rbind, X_stack_list)
	list(
		expanded = expanded,
		X_full = cbind(treatment = expanded$w, X_stack),
		row_subject = rep(seq_len(private_env$n), n_trials)
	)
}

ordinal_cond_clogit_shared_multi = function(private_env, expand_fun, trials_fun){
	if (!is.null(private_env$cached_values$beta_hat_T)) return(invisible(NULL))
	private_env$weighted_refit_anchor = NULL

	setup = ordinal_cond_clogit_compute_setup(private_env)
	if (setup$K < 2L){
		private_env$cache_nonestimable_estimate("ordinal_cond_clogit_too_few_categories")
		return(invisible(NULL))
	}

	design = ordinal_cond_clogit_expanded_design(private_env, expand_fun, trials_fun, setup)
	expanded = design$expanded
	X_full = design$X_full
	# The kernel's own variance only (no fallback through the information), as the |beta| /
	# positive-variance guard this replaced required.
	classify = function(mod) edi_classify_fit(mod, j_treat = 1L,
		policy = edi_fit_usability_policy(max_abs_treatment_coef = 10, variance_from_information = FALSE),
		require_variance = TRUE, optimizer = "logistic_regression_with_var")
	attempt = private_env$fit_with_hardened_qr_column_dropping(
		X_full = X_full,
		required_cols = 1L,
		fit_fun = function(X_fit){
			clogit_helper(
				expanded$y,
				as.data.frame(X_fit[, -1, drop = FALSE]),
				X_fit[, 1],
				expanded$strata
			)
		},
		fit_ok = function(mod, X_fit, keep){
			# The |beta| <= 10 ceiling mirrors the divergence guard used by
			# InferenceOrdinalStereotypeLogitRegr's stereotype_fit_is_usable():
			# a conditional-logit MLE under quasi-complete separation (small
			# strata, sparse categories) can converge to a large but
			# technically finite, technically-estimable coefficient. Finiteness
			# and a positive variance alone don't catch that; reject it as
			# unusable the same way the stereotype model does.
			# optimizer_diagnostics_report.md TODO-2 (v1.1.0-TODO-3): the fit must
			# also have converged short of the iteration cap with a finite
			# gradient, and its information must be positive definite and not
			# ill-conditioned (rcond > sqrt(eps)). Near-singular information is
			# the moderate-estimate / huge-finite-SE failure the |beta| bound
			# misses. Same classifier as InferenceIncidKKCondLogitOneLik.
			isTRUE(classify(mod)$usable)
		}
	)
	mod = attempt$fit
	# v1.0.7-TODO-222: the walk returns its fit even when fit_ok rejected it (a
	# treatment-only fit is never walked, and a covariate fit whose every column
	# subset fails comes back last-tried). Honour fit_ok's verdict, so the
	# |beta_T| <= 10 separation guard holds for `~ 1` as it does for covariate fits.
	# optimizer_diagnostics_report.md TODO-3: classify the fit the walk settled on, record it for
	# get_last_fit_diagnostics() (classes composing SolverDiagnostics), and name a rejection
	# "ordinal_cond_clogit_<code>" (DECISION-v1.1.0-TODO-3a).
	classification = classify(mod)
	if (is.function(private_env$solver_diagnostics_record)) private_env$solver_diagnostics_record(classification)
	if (is.null(mod) || isFALSE(attempt$fit_accepted) || !isTRUE(classification$usable)){
		reason = if (isTRUE(classification$usable)) "fit_unavailable" else classification$reason
		private_env$cache_nonestimable_estimate(paste0("ordinal_cond_clogit_", reason))
		return(invisible(NULL))
	}

	private_env$cached_values$beta_hat_T   = as.numeric(mod$b[1])
	private_env$cached_values$s_beta_hat_T = sqrt(as.numeric(mod$ssq_b_j))
	# v1.1.0-TODO-320: the kept columns and coefficients, for the weighted bootstrap
	# refit's design and start. A private field, not cached_values: the weighted-refit
	# isolation wrapper rolls cached_values back after each draw.
	# keep: column indices into the expanded design's X_full. clogit_helper() can drop
	# covariates itself on separation, so b may be shorter than keep; the refit then
	# starts cold on the kept columns.
	# The expanded design does not depend on the weights, so it is kept for the per-draw refits.
	private_env$weighted_refit_anchor = list(keep = as.integer(attempt$keep), b = as.numeric(mod$b), design = design)
	# v1.1.0-TODO-294 plan TODO-6: the fit (with its C++ logistic sandwich_parts over the discordant difference
	# rows) and the KK pair of each of those rows, for edi_wald(se = <CR type>).
	disc = kk_cond_clogit_discordant_pairs(expanded$y, expanded$strata)
	pair_of_row = private_env$m[design$row_subject[disc$i1]]
	private_env$cached_values$cond_clogit_wald = list(mod = mod, pair_ids = as.integer(pair_of_row))
}

OrdinalConditionalLogitPartialLikelihoodSource = list(
	public = list(),
	private = list(
		ordinal_cond_clogit_compute_setup = function() {
			ordinal_cond_clogit_compute_setup(private)
		},
		ordinal_cond_clogit_shared_multi = function(expand_fun, trials_fun) {
			ordinal_cond_clogit_shared_multi(private, expand_fun, trials_fun)
		}
	)
)
