#' GLMM behaviour bundle for KK-design inference classes
#'
#' Pattern-1 mixin (plain list with \code{$public} and \code{$private} slots).
#' Splice into a daughter class via
#' \code{public  = c(InferenceMixinKKGLMMShared$public,  list(...))} and
#' \code{private = c(InferenceMixinKKGLMMShared$private, list(...))}.
#' The daughter must inherit from \code{InferenceAsympLik} and call
#' \code{private$init_kk_glmm_shared(des_obj)} from its \code{initialize}
#' after \code{super$initialize(...)}.  Each daughter is responsible for
#' providing its own \code{shared()} dispatcher that calls its Rcpp path.
#' Weighted (bootstrap) refits are the host's native kernels; nothing here calls glmmTMB.
#'
#' @keywords internal
#' @noRd
InferenceMixinKKGLMMShared = list(
	public = list(
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			if (weights_are_effectively_constant(row_weights)) {
				self$compute_estimate(estimate_only = estimate_only)
				beta_hat_T = as.numeric(private$cached_values$beta_hat_T)[1L]
				if (is.finite(beta_hat_T)) {
					private$cached_values$df = Inf
					private$cached_values$summary_table = NULL
					return(private$cached_values$beta_hat_T)
				}
			}
			result = private$compute_weighted_glmm_bootstrap_estimate(row_weights, estimate_only = estimate_only)
			if (is.list(result)) {
				private$cached_values$beta_hat_T = result$beta
				private$cached_values$s_beta_hat_T = result$se
			} else {
				private$cached_values$beta_hat_T = as.numeric(result)[1L]
				private$cached_values$s_beta_hat_T = NA_real_
			}
			private$cached_values$df = Inf
			private$cached_values$summary_table = NULL
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		max_abs_reasonable_coef = 1e4,
		kk_glmm_engine = TRUE,
		is_a_glmm_family = function() TRUE,
		init_kk_glmm_shared = function(des_obj){
			# Same root-owned-state rule as KKPassThrough's init_kk_passthrough():
			# the GLMM engine's historical "lbfgs" private-list redeclaration is
			# now set through the root setter unless the host already chose.
			if (is.null(private$optimization_alg)) {
				self$set_optimization_alg(NULL, default = "lbfgs")
			}
			# Unconditional: ensure_matching_structure_computed() is a no-op by default
			# (DesignMatching's base implementation) and only DesignFixedBinaryMatch
			# overrides it with real (lazy) work, so calling it here for every
			# kk-matching-capable design (already asserted above) is behavior-preserving
			# and avoids a DesignFixedBinaryMatch class-identity check
			# (fix_design_hierarchy.md, "Class-Identity Dispatch Replacement").
			des_obj$.__enclos_env__$private$ensure_matching_structure_computed()
			private$m = des_obj$.__enclos_env__$private$m
			if (identical(private$glmm_response_type(), "proportion")) {
				private$y = .sanitize_proportion_response(private$y, interior = FALSE)
			}
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		# Default (multivariate): all covariates + treatment.
		# Univariate subclasses override this to return data.frame(w = private$w).
		glmm_predictors_df = function(){
			df = as.data.frame(private$create_design_matrix()[, -1, drop = FALSE])
			# create_design_matrix uses "treatment"; the ordinal weighted refit expects "w"
			if ("treatment" %in% colnames(df))
				colnames(df)[colnames(df) == "treatment"] = "w"
			# v1.0.7-TODO-53: badly scaled covariates are standardized (beta_T unchanged).
			edi_standardize_badly_scaled_covariates(df, keep = "w")
		},
		# v1.0.6-TODO-161 (2): the SE of the Wald CI / p-value of compute_asymp_*()
		# (one source of truth). It used to come from the likelihood-test spec's
		# information, which is not the Wald SE: InferenceContinKKGLMM's spec
		# zeroes the beta x variance-parameter blocks for the score test
		# (v1.0.5 TODO-167) while the Wald SE inverts the full observed Hessian
		# (4.5% apart near sigma_b = 0), and InferenceCountKKGLMM's Wald SE is
		# raised to the jackknife SE when that is larger (up to 26% apart).
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			private$cached_values$s_beta_hat_T
		},
		get_degrees_of_freedom = function(){
			private$shared(estimate_only = FALSE)
			private$cached_values$df
		},
		# v1.1.0-TODO-321: the default weighted refit for a host without a native weighted kernel is
		# nonestimable (no glmmTMB refit). InferenceCountKKCombined overrides it with its native weighted
		# Poisson GLMM; InferenceContinKKGLMM and InferenceOrdinalKKGLMM override the public weighted method.
		compute_weighted_glmm_bootstrap_estimate = function(row_weights, estimate_only = TRUE){
			private$cache_nonestimable_estimate("kk_glmm_weighted_refit_unavailable")
			if (estimate_only) NA_real_ else list(beta = NA_real_, se = NA_real_)
		},
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			if (!identical(edi_call_testing_type(private), "wald")) {
				return(super$compute_asymp_confidence_interval_private(alpha = alpha))
			}
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			if (!identical(edi_call_testing_type(private), "wald")) {
				return(super$compute_asymp_two_sided_pval_private(delta = delta))
			}
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		}
	)
)

fit_kk_glmm = function(private, estimate_only) {
	private$shared_rcpp(estimate_only)
}

prepare_kk_glmm_fit = function(private, estimate_only) {
	if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(FALSE)
	if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(FALSE)
	private$clear_nonestimable_state()
	private$cached_mod = NULL
	private$cached_values$likelihood_test_context = NULL
	TRUE
}

kk_glmm_group_ids = function(group_id, n) {
	if (is.null(group_id)) group_id = rep(NA_integer_, n)
	group_id[is.na(group_id)] = 0L
	reservoir_idx = which(group_id == 0L)
	if (length(reservoir_idx) > 0L) {
		group_id[reservoir_idx] = max(group_id) + seq_along(reservoir_idx)
	}
	group_id
}

# ---------------------------------------------------------------------------------------------------------------------
# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-9): the score randomization statistic of the KK
# mixed-model, GEE and compound classes. Each class's private rand_score_residuals() hook (read by the shared
# private$compute_score_rand_pval(), R/inference_all_abstract_rand.R) returns the per-unit scores r_i of its null fit:
# the class's model with every treatment term removed, on the design's pair / reservoir layout (DECISION-v1.1.0-TODO-300k:
# from the design structure, never from the realized arms), so r does not depend on w and T(w) = sum_i w_i r_i. The null
# fit and the scores are C++ (src/rand_score_kk_mixed.cpp; DECISION-v1.1.0-TODO-300b: no R fallback): the class's own
# C++ kernel (or the GLM kernel of its family, on the null design) gives the start, the core polishes it by damped
# Newton to max |null score| <= 1e-10 n and accepts it at <= 1e-6 n (DECISION-v1.1.0-TODO-300q); scores below 1e-6 are
# zeroed (DECISION-v1.1.0-TODO-300o). The null fit never goes through glmmTMB / geepack (DECISION-v1.1.0-TODO-300j,
# -302, -304). A hook returns NULL when the null fit is unavailable
# (the shared method then returns NA with reason rand_score_null_fit_unavailable).
# ---------------------------------------------------------------------------------------------------------------------

# The design's pairs (a pair id held by other than two units counts as reservoir, as kk_stacked_null_design_cpp()) and
# the random-intercept groups / GEE clusters: one per pair, one per reservoir unit.
kk_mixed_rand_score_layout = function(private) {
	n = private$n
	m = kk_rand_score_pair_ids(private)
	if (any(m > 0L)) {
		tab = table(m[m > 0L])
		m[m %in% as.integer(names(tab)[tab != 2L])] = 0L
	}
	list(pair = m, group = as.integer(kk_glmm_group_ids(m, n)), pairs = .complete_pair_index_matrix(m))
}

# The w-free null design: the class's covariates reduced to full rank with an intercept (count_rand_score_null_design(),
# shared with the count / incidence / ordinal / proportion / survival families), the covariates centred and scaled (the
# scores are invariant to that: every null model here has an intercept or thresholds). rows: the units whose rows the
# rank reduction checks (e.g. the positive counts of a hurdle count part). intercept = FALSE drops the intercept column
# (cumulative logit: the thresholds carry it).
kk_mixed_rand_score_null_X = function(private, rows = NULL, intercept = TRUE) {
	X_cov = count_rand_score_covariates(private, drop_correlated = TRUE)
	X0 = count_rand_score_null_design(private, X_cov, rows)
	if (ncol(X0) > 1L) for (j in 2:ncol(X0)) {
		v = X0[, j]
		s = edi_sd(v)
		X0[, j] = if (is.finite(s) && s > 0) (v - mean(v)) / s else v - mean(v)
	}
	if (!intercept) X0 = X0[, -1L, drop = FALSE]
	storage.mode(X0) = "double"
	X0
}

kk_mixed_rand_score_finish = function(out, detail, extra) {
	if (!detail) return(if (isTRUE(out$accepted)) as.numeric(out$unit_scores) else NULL)
	c(out, extra)
}

# KK GEE (InferenceCountPoissonKKGEE, InferenceIncidKKGEE, InferencePropKKGEE): the exchangeable-within-pairs GEE on the
# null design, started from the classes' own C++ GEE (gee_pairs_singletons_cpp) and solved to the 1e-10 n tolerance with
# the working correlation re-estimated at the null fit (w-free); r_i = d_i [V_g^-1 (y_g - mu_g)]_i, the treatment
# component of the GEE estimating function.
kk_gee_rand_score_residuals = function(private, detail = FALSE) {
	lay = kk_mixed_rand_score_layout(private)
	X0 = kk_mixed_rand_score_null_X(private)
	y = as.numeric(private$y)
	family = if (identical(private$gee_family()$family, "poisson")) "poisson" else "binomial"
	fit = tryCatch(suppressWarnings(gee_pairs_singletons_cpp(X0, y, lay$group, family)), error = function(e) NULL)
	start = as.numeric(fit$beta)
	if (length(start) != ncol(X0) || !all(is.finite(start))) start = NULL
	out = kk_gee_null_unit_scores_cpp(X0, y, lay$group, family, start = start)
	kk_mixed_rand_score_finish(out, detail, list(X = X0, group = lay$group, family = family, start = start, y = y))
}

# InferenceContinKKGLMM: the Gaussian random-intercept LMM (maximum likelihood) on the null design, started from the
# class's kernel (fast_gaussian_lmm_cpp); r_i = [V_g^-1 (y_g - X_g b)]_i.
kk_lmm_rand_score_residuals = function(private, y = as.numeric(private$y), detail = FALSE) {
	lay = kk_mixed_rand_score_layout(private)
	X0 = kk_mixed_rand_score_null_X(private)
	fit = tryCatch(suppressWarnings(fast_gaussian_lmm_cpp(X0, y, lay$group, estimate_only = TRUE)), error = function(e) NULL)
	start = as.numeric(fit$b)
	if (length(start) != ncol(X0) + 2L || !all(is.finite(start))) start = NULL
	out = kk_lmm_null_unit_scores_cpp(X0, y, lay$group, start = start)
	kk_mixed_rand_score_finish(out, detail, list(X = X0, group = lay$group, start = start, y = y))
}

# The GLMM cores' start from a w-free GLM fit (the package's C++ GLM kernels) of the GH rows, log s = log(0.5).
kk_glmm_rand_score_glm_start = function(X, y, family) {
	fit = tryCatch(suppressWarnings(if (identical(family, "poisson")) {
		fast_poisson_regression_cpp(X, as.numeric(y), smart_cold_start = TRUE, estimate_only = TRUE)
	} else {
		fast_logistic_regression_cpp(X, as.numeric(y), smart_cold_start = TRUE, estimate_only = TRUE)
	}), error = function(e) NULL)
	b = as.numeric(fit$b)
	if (length(b) != ncol(X) || !all(is.finite(b))) return(NULL)
	b
}

# The node counts of the Poisson GLMM and normal-frailty Weibull kernels' adaptive rules (the n_gh defaults of
# fast_poisson_glmm_cpp() and fast_weibull_frailty_cpp(), DECISION-v1.1.0-TODO-324a).
KK_POISSON_GLMM_N_GH = 40L
KK_WEIBULL_FRAILTY_N_GH = 30L
# The node count of every InferenceOrdinalKKGLMM fit (full, null, weighted, simulated), its cluster sandwich and its score
# randomization null fit (DECISION-v1.0.7-TODO-244b), the same plain rule as KK_CLMM_N_GH. The kernel's own default is 20,
# whose likelihood has false optima at a large random-effect SD, so pass this constant on every call.
KK_ORDINAL_GLMM_N_GH = 60L

# InferenceCountKKGLMM: the Poisson random-intercept GLMM on the null design, integrated with the class kernel's own rule:
# adaptive Gauss-Hermite with fast_poisson_glmm_cpp()'s default 40 nodes (DECISION-v1.1.0-TODO-324a), the Poisson rows of
# rand_score_kk_mixed.cpp mirroring the kernel term by term, so the statistic is the class likelihood's treatment score
# at the null fit (follow-up of DECISION-v1.1.0-TODO-324b); r_i = the exact eta_i-derivative of that quadrature.
kk_poisson_glmm_rand_score_residuals = function(private, detail = FALSE) {
	lay = kk_mixed_rand_score_layout(private)
	X0 = kk_mixed_rand_score_null_X(private)
	y = as.numeric(private$y)
	b = kk_glmm_rand_score_glm_start(X0, y, "poisson")
	start = if (is.null(b)) NULL else c(b, log(0.5))
	out = kk_glmm_null_unit_scores_cpp("poisson", X0, y, lay$group, n_units = private$n, start = start,
		n_gh = KK_POISSON_GLMM_N_GH)
	kk_mixed_rand_score_finish(out, detail, list(X = X0, group = lay$group, start = start, y = y, n_gh = KK_POISSON_GLMM_N_GH))
}

# InferenceOrdinalKKGLMM: the cumulative-logit random-intercept GLMM (the class's KK_ORDINAL_GLMM_N_GH-node rule; the same
# model as the KK CLMM logit class) on the null design without intercept; params [K - 1 thresholds, beta, log s];
# r_i = the posterior mean of d log P(Y_i = y_i | eta_i + b) / d eta_i (larger eta, higher categories). The start: the
# thresholds at the logits of the cumulative proportions (the core's default), beta 0.
kk_ordinal_glmm_rand_score_residuals = function(private, detail = FALSE) {
	lay = kk_mixed_rand_score_layout(private)
	X0 = kk_mixed_rand_score_null_X(private, intercept = FALSE)
	y_levels = sort(unique(as.numeric(private$y)))
	K = length(y_levels)
	if (K < 2L) return(NULL)
	y = as.numeric(match(as.numeric(private$y), y_levels))
	# v1.0.6-TODO-238 (DECISION-v1.0.6-TODO-238 (b)): no matched pair -> the sigma_b = 0 null fit (a one-node rule, whose
	# only node is 0, so the random intercept drops out and log s has no effect).
	n_gh = if (isTRUE(private$kk_ordinal_no_pairs)) 1L else KK_ORDINAL_GLMM_N_GH
	out = kk_glmm_null_unit_scores_cpp("cumlogit", X0, y, lay$group, n_units = private$n, K = K, n_gh = n_gh)
	kk_mixed_rand_score_finish(out, detail, list(X = X0, group = lay$group, y = y, K = K, n_gh = n_gh))
}

# InferencePropKKGLMM: the class's joint likelihood with beta_T = 0. Pairs whose responses are exactly 0 and 1
# (discordant) are conditional-logit rows in a fixed orientation (lower-indexed unit a first: design x_a - x_b, response
# y_a; at beta_T = 0 the pair binomial is the same in either orientation), scoring +-(y_a - p) to the pair; every other
# unit (concordant pairs and the reservoir, combine_reservoir_into_glmm()) is a logistic quasi-likelihood GH row with
# its group's random intercept (20 nodes, as fast_clogit_plus_glmm_cpp). Which pairs are discordant depends on y only.
kk_prop_glmm_rand_score_residuals = function(private, detail = FALSE) {
	lay = kk_mixed_rand_score_layout(private)
	X0 = kk_mixed_rand_score_null_X(private)
	y = as.numeric(private$y)
	n = private$n
	P = lay$pairs
	disc = if (nrow(P)) abs(y[P[, 1L]] - y[P[, 2L]]) == 1 else logical(0)
	Pd = P[disc, , drop = FALSE]
	in_disc = seq_len(n) %in% as.vector(Pd)
	in_glmm = !in_disc
	if (!isTRUE(private$combine_reservoir_into_glmm())) in_glmm = in_glmm & lay$pair > 0L
	Xg = X0[in_glmm, , drop = FALSE]
	Xf = if (nrow(Pd)) X0[Pd[, 1L], , drop = FALSE] - X0[Pd[, 2L], , drop = FALSE] else matrix(0, 0L, ncol(X0))
	if (!nrow(Xg) && !nrow(Xf)) return(NULL)
	b = if (nrow(Xg)) kk_glmm_rand_score_glm_start(Xg, y[in_glmm], "logistic") else NULL
	start = if (!is.null(b)) c(b, log(0.5)) else if (!nrow(Xg)) numeric(ncol(X0)) else NULL
	out = kk_glmm_null_unit_scores_cpp("logistic", Xg, y[in_glmm], lay$group[in_glmm], n_units = n,
		unit = which(in_glmm), fixed_family = if (nrow(Pd)) "logistic" else "none", X_fixed = Xf,
		y_fixed = y[Pd[, 1L]], unit_a = Pd[, 1L], unit_b = Pd[, 2L], start = start, n_gh = 20L)
	kk_mixed_rand_score_finish(out, detail, list(X = X0, group = lay$group, pairs_disc = Pd, in_glmm = in_glmm,
		start = start, y = y, n_gh = 20L))
}

# The node count of the KK hurdle-Poisson kernel's adaptive rule (the n_gh default of fast_kk_combined_hurdle_poisson_cpp()).
KK_HURDLE_POISSON_N_GH = 40L

# InferenceCountKKHurdlePoissonOneLik: the class's count likelihood with beta_T = 0 (its estimand is the count part's
# conditional log rate ratio; the hurdle part never enters, as in the class's fit): the zero-truncated Poisson
# random-intercept GLMM on the matched rows with a positive count, entered only when there are more of them than
# coefficients (the class's rule; w-free), plus a Poisson row per reservoir unit. Matched units with y = 0 score 0. The
# null design is reduced on the rows that enter. The null fit integrates with the class kernel's own rule: adaptive
# Gauss-Hermite with the kernel's default 40 nodes (fast_hurdle_poisson_glmm_cpp() / fast_kk_combined_hurdle_poisson_cpp(),
# v1.1.0-TODO-324), the ZTP rows of rand_score_kk_mixed.cpp mirroring the kernel term by term, so the statistic is the
# class likelihood's treatment score at the null fit (DECISION-v1.1.0-TODO-324b).
kk_hurdle_onelik_rand_score_residuals = function(private, detail = FALSE) {
	lay = kk_mixed_rand_score_layout(private)
	y = as.numeric(private$y)
	n = private$n
	res = which(lay$pair == 0L)
	pos = which(lay$pair > 0L & y > 0)
	X_all = kk_mixed_rand_score_null_X(private)
	p_class = ncol(X_all) + 1L
	if (length(pos) <= p_class) pos = integer(0)
	rows = sort(c(pos, res))
	if (!length(rows)) return(NULL)
	X0 = kk_mixed_rand_score_null_X(private, rows = rows)
	Xg = X0[pos, , drop = FALSE]
	Xf = X0[res, , drop = FALSE]
	b = kk_glmm_rand_score_glm_start(X0[rows, , drop = FALSE], y[rows], "poisson")
	start = if (is.null(b)) NULL else if (length(pos)) c(b, log(0.5)) else b
	out = kk_glmm_null_unit_scores_cpp("ztpoisson", Xg, y[pos], lay$group[pos], n_units = n, unit = pos,
		fixed_family = if (length(res)) "poisson" else "none", X_fixed = Xf, y_fixed = y[res], unit_a = res,
		unit_b = rep(NA_integer_, length(res)), start = start, n_gh = KK_HURDLE_POISSON_N_GH)
	kk_mixed_rand_score_finish(out, detail, list(X = X0, group = lay$group, pos = pos, res = res, start = start,
		y = y, n_gh = KK_HURDLE_POISSON_N_GH))
}

# The Weibull frailty classes score right-censored data only (their kernels take event / censoring times).
kk_frailty_rand_score_refuse_general_censoring = function(self, private) {
	if (!isTRUE(private$has_general_censoring)) return(invisible(NULL))
	edi_raise_unsupported_procedure(self, "randomization_test", "rand_score_frailty_requires_right_censoring",
		why = "the frailty null fit is the right-censored Weibull likelihood of the class's own kernel",
		label = "the score randomization statistic (edi_randomization(statistic = \"score\"))",
		alternative = "Use the default randomization statistic, or InferenceSurvivalWeibullRegr, whose score covers general censoring.")
}

# InferenceSurvivalGLMMWeibullFrailtyNormalOneLik: the Weibull AFT with a normal random intercept on log time per pair
# (reservoir units their own group) on the null design, integrated with the class kernel's own rule: adaptive
# Gauss-Hermite with fast_weibull_frailty_cpp()'s default 30 nodes (DECISION-v1.1.0-TODO-324a; the Weibull rows of
# rand_score_kk_mixed.cpp mirror the kernel term by term); params [log sigma, beta, log s_u]; r_i = the exact
# eta_i-derivative of that quadrature, the posterior mean of (exp(z_i) - delta_i) / sigma, z_i = (log t_i - eta_i - u) /
# sigma, plus the centre and scale terms (a positive coefficient lengthens times, the class's log time ratio). Start: the
# Weibull AFT kernel on the null design.
kk_weibull_frailty_rand_score_residuals = function(private, detail = FALSE) {
	lay = kk_mixed_rand_score_layout(private)
	X0 = kk_mixed_rand_score_null_X(private)
	y = as.numeric(private$y)
	dead = as.numeric(private$dead)
	fit = tryCatch(suppressWarnings(fast_weibull_regression_cpp(X0, y, dead, estimate_only = TRUE)), error = function(e) NULL)
	pw = as.numeric(fit$params %||% c(fit$b, fit$log_sigma))
	start = if (length(pw) == ncol(X0) + 1L && all(is.finite(pw))) c(pw[ncol(X0) + 1L], pw[seq_len(ncol(X0))], log(0.5)) else NULL
	out = kk_glmm_null_unit_scores_cpp("weibull", X0, y, lay$group, n_units = private$n, aux = dead, start = start,
		n_gh = KK_WEIBULL_FRAILTY_N_GH)
	kk_mixed_rand_score_finish(out, detail, list(X = X0, group = lay$group, start = start, y = y, dead = dead,
		n_gh = KK_WEIBULL_FRAILTY_N_GH))
}

# InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik: the Clayton-copula Weibull AFT on the design's pairs, reservoir units
# independent Weibull terms (as fast_clayton_weibull_aft_optim_cpp), on the null design; params [beta, log sigma,
# log theta]; r_i = d log L / d eta_i. The independence boundary is fitted as its limit (see the core).
kk_clayton_rand_score_residuals = function(private, detail = FALSE) {
	lay = kk_mixed_rand_score_layout(private)
	X0 = kk_mixed_rand_score_null_X(private)
	y = as.numeric(private$y)
	dead = as.numeric(private$dead)
	fit = tryCatch(suppressWarnings(fast_weibull_regression_cpp(X0, y, dead, estimate_only = TRUE)), error = function(e) NULL)
	pw = as.numeric(fit$params %||% c(fit$b, fit$log_sigma))
	start = if (length(pw) == ncol(X0) + 1L && all(is.finite(pw))) c(pw, log(0.5)) else NULL
	P = lay$pairs
	storage.mode(P) = "integer"
	out = kk_clayton_null_unit_scores_cpp(X0, y, dead, P, start = start)
	kk_mixed_rand_score_finish(out, detail, list(X = X0, pairs = P, start = start, y = y, dead = dead))
}
