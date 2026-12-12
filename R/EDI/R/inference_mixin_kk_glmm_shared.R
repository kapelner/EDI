#' GLMM behaviour bundle for KK-design inference classes
#'
#' Pattern-1 mixin (plain list with \code{$public} and \code{$private} slots).
#' Splice into a daughter class via
#' \code{public  = c(InferenceMixinKKGLMMShared$public,  list(...))} and
#' \code{private = c(InferenceMixinKKGLMMShared$private, list(...))}.
#' The daughter must inherit from \code{InferenceAsympLik} and call
#' \code{private$init_kk_glmm_shared(des_obj)} from its \code{initialize}
#' after \code{super$initialize(...)}.  Each daughter is responsible for
#' providing its own \code{shared()} dispatcher that calls either its
#' Rcpp path or \code{private$shared_glmm_tmb()} as the glmmTMB fallback.
#'
#' @keywords internal
#' @noRd
# 2026-09-25: extracted from the mixin's private$compute_weighted_glmm_bootstrap_estimate
# closure so InferenceCountKKGLMM/InferenceCountKKCombined can alias it under a `_generic`
# name (reachable after their own same-named override shadows it -- no callSuper()/super$
# under this flattened component-composition model) WITHOUT splicing raw
# `InferenceMixinKKGLMMShared$private$...` -- the static cleanup guardrail
# (test-static-cleanup-guardrails.R) bans that pattern outside define_inference_class()
# itself. `private` is an explicit parameter here (the real instance's private env, passed
# through by both the mixin's own thin wrapper below and any daughter's `_generic` alias),
# not lexical R6 scoping, so the body is otherwise unchanged.
kk_glmm_shared_compute_weighted_glmm_bootstrap_estimate = function(private, row_weights, estimate_only = TRUE){
	for (predictors_df in private$glmm_predictors_df_candidates()) {
		mod = private$fit_weighted_glmm_on_data(predictors_df, row_weights = row_weights, se = !estimate_only)
		if (!private$.is_usable_glmm_fit(mod, se = FALSE)) next
		beta = tryCatch(glmmTMB::fixef(mod)$cond, error = function(e) NULL)
		if (!is.null(beta) && "w" %in% names(beta) && is.finite(beta["w"])) {
			beta_val = as.numeric(beta["w"])
			if (estimate_only) return(beta_val)
			se = tryCatch({
				ct = summary(mod)$coefficients$cond
				if (!is.null(ct) && "w" %in% rownames(ct)) {
					se_val = suppressWarnings(as.numeric(ct["w", "Std. Error"]))
					if (is.finite(se_val) && se_val > 0) se_val else NA_real_
				} else NA_real_
			}, error = function(e) NA_real_)
			return(list(beta = beta_val, se = se))
		}
	}
	if (estimate_only) NA_real_ else list(beta = NA_real_, se = NA_real_)
}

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
		# Subclasses that provide their own Rcpp fitter set this to TRUE before
		# calling super$initialize() to suppress the glmmTMB package check.
		skip_glmm_pkg_check = FALSE,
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
			if (should_run_asserts() && !isTRUE(private$skip_glmm_pkg_check)) {
				if (!check_package_installed("glmmTMB")){
					stop("Package 'glmmTMB' is required for ", class(self)[1], ". Please install it.")
				}
			}
		},
		# Default (multivariate): all covariates + treatment.
		# Univariate subclasses override this to return data.frame(w = private$w).
		glmm_predictors_df = function(){
			df = as.data.frame(private$create_design_matrix()[, -1, drop = FALSE])
			# create_design_matrix uses "treatment"; glmmTMB path expects "w"
			if ("treatment" %in% colnames(df))
				colnames(df)[colnames(df) == "treatment"] = "w"
			# v1.0.7-TODO-53: badly scaled covariates are standardized (beta_T unchanged).
			edi_standardize_badly_scaled_covariates(df, keep = "w")
		},
		glmm_predictors_df_candidates = function(){
			predictors_df = private$glmm_predictors_df()
			if (!private$harden || is.null(predictors_df) || ncol(predictors_df) <= 1L){
				return(list(predictors_df))
			}
			X_full = as.matrix(predictors_df)
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = match("w", colnames(X_full)),
				fit_fun = function(X_fit){
					private$fit_glmm_on_data(as.data.frame(X_fit), se = TRUE)
				},
				fit_ok = function(mod, X_fit, keep){
					private$.is_usable_glmm_fit(mod, se = TRUE)
				}
			)
			if (is.null(attempt$fit)) return(list(data.frame(w = predictors_df$w)))
			candidates = list(as.data.frame(attempt$X))
			if (ncol(attempt$X) > 1L){
				if (!("w" %in% unlist(lapply(candidates, colnames), use.names = FALSE))){
					candidates[[length(candidates) + 1L]] = data.frame(w = predictors_df$w)
				}
			}
			candidates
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
		# glmmTMB fallback implementation (used by daughter shared() dispatchers).
		# Daughters call private$shared_glmm_tmb() rather than super$shared().
		shared_glmm_tmb = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && isTRUE(private$cached_values$s_beta_hat_T > 0)) return(invisible(NULL))
			private$clear_nonestimable_state()
			mod = private$fit_glmm(se = !estimate_only)
			if (is.null(mod)){
				private$cache_nonestimable_estimate("kk_glmm_fit_failed")
				return(invisible(NULL))
			}
			# glmmTMB fixed effects for the conditional model
			beta = glmmTMB::fixef(mod)$cond
			if ("w" %in% names(beta)){
				private$cached_values$beta_hat_T = as.numeric(beta["w"])
			} else {
				private$cached_values$beta_hat_T = NA_real_
			}
			if (estimate_only) return(invisible(NULL))
			coef_table = summary(mod)$coefficients$cond
			if ("w" %in% rownames(coef_table) && "Std. Error" %in% colnames(coef_table)){
				private$cached_values$s_beta_hat_T = as.numeric(coef_table["w", "Std. Error"])
			} else {
				private$cached_values$s_beta_hat_T = NA_real_
			}
			private$cached_values$df = Inf
			private$cached_values$summary_table = coef_table
		},
		fit_glmm_on_data = function(predictors_df, se = TRUE){
			m_vec = private$m
			if (is.null(m_vec)) m_vec = rep(NA_integer_, private$n)
			m_vec[is.na(m_vec)] = 0L
			group_id = m_vec
			reservoir_idx = which(group_id == 0L)
			if (length(reservoir_idx) > 0L)
				group_id[reservoir_idx] = max(group_id) + seq_along(reservoir_idx)
			if (!check_package_installed("glmmTMB")){
				return(NULL)
			}
			glmm_control = glmmTMB::glmmTMBControl(parallel = 1L) # one TMB thread: core-count invariance (v1.0.6-TODO-26)
			y_dat = private$y
			if (identical(private$glmm_response_type(), "ordinal")) {
				y_dat = ordered(y_dat, levels = sort(unique(y_dat)))
			}
			dat = data.frame(y = y_dat, predictors_df, group_id = factor(group_id))
			fixed_terms = setdiff(colnames(dat), c("y", "group_id"))
			glmm_formula = stats::as.formula(paste("y ~", paste(c(fixed_terms, "(1 | group_id)"), collapse = " + ")))
			tryCatch({
				utils::capture.output(mod <- suppressMessages(suppressWarnings(
					glmmTMB::glmmTMB(
						glmm_formula,
						family  = private$glmm_family(),
						data    = dat,
						control = glmm_control,
						se      = se
					)
				)))
				mod
			}, error = function(e) {
				message(paste("GLMM FIT ERROR:", e$message))
				NULL
			})
		},
		fit_weighted_glmm_on_data = function(predictors_df, row_weights, se = FALSE){
			if (!check_package_installed("glmmTMB")){
				return(NULL)
			}
			m_vec = private$m
			if (is.null(m_vec)) m_vec = rep(NA_integer_, private$n)
			m_vec[is.na(m_vec)] = 0L
			group_id = m_vec
			reservoir_idx = which(group_id == 0L)
			if (length(reservoir_idx) > 0L) {
				group_id[reservoir_idx] = max(group_id) + seq_along(reservoir_idx)
			}
			ok = is.finite(row_weights) & row_weights > 0
			if (identical(private$glmm_response_type(), "ordinal")) {
				ok = ok & is.finite(private$y)
			} else {
				ok = ok & is.finite(as.numeric(private$y))
			}
			if (!any(ok)) return(NULL)
			y_dat = private$y
			if (identical(private$glmm_response_type(), "ordinal")) {
				y_dat = ordered(y_dat, levels = sort(unique(y_dat[ok])))
			}
			dat = data.frame(
				y = y_dat[ok],
				predictors_df[ok, , drop = FALSE],
				group_id = factor(group_id[ok]),
				.bootstrap_weight__ = as.numeric(row_weights[ok])
			)
			fixed_terms = setdiff(colnames(dat), c("y", "group_id", ".bootstrap_weight__"))
			glmm_formula = stats::as.formula(paste("y ~", paste(c(fixed_terms, "(1 | group_id)"), collapse = " + ")))
			glmm_control = glmmTMB::glmmTMBControl(parallel = 1L) # one TMB thread: core-count invariance (v1.0.6-TODO-26)
			tryCatch({
				utils::capture.output(mod <- suppressMessages(suppressWarnings(
					glmmTMB::glmmTMB(
						glmm_formula,
						family = private$glmm_family(),
						data = dat,
						weights = .bootstrap_weight__,
						control = glmm_control,
						se = se
					)
				)))
				mod
			}, error = function(e) NULL)
		},
		fit_glmm = function(se = TRUE){
			for (predictors_df in private$glmm_predictors_df_candidates()){
				mod = private$fit_glmm_on_data(predictors_df, se = se)
				if (private$.is_usable_glmm_fit(mod, se)) return(mod)
			}
			NULL
		},
		compute_weighted_glmm_bootstrap_estimate = function(row_weights, estimate_only = TRUE){
			kk_glmm_shared_compute_weighted_glmm_bootstrap_estimate(private, row_weights, estimate_only)
		},
		.is_usable_glmm_fit = function(mod, se){
			if (is.null(mod)) return(FALSE)
			beta = tryCatch(glmmTMB::fixef(mod)$cond, error = function(e) NULL)
			if (is.null(beta) || !("w" %in% names(beta)) || !is.finite(beta["w"])) return(FALSE)
			if (!se) return(TRUE)
			coef_table = tryCatch(summary(mod)$coefficients$cond, error = function(e) NULL)
			if (is.null(coef_table) || !("w" %in% rownames(coef_table)) || !("Std. Error" %in% colnames(coef_table))) return(FALSE)
			se_w = suppressWarnings(as.numeric(coef_table["w", "Std. Error"]))
			is.finite(se_w) && se_w > 0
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
	if (private$use_rcpp) {
		private$shared_rcpp(estimate_only)
	} else {
		private$shared_glmm_tmb(estimate_only)
	}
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
# zeroed (DECISION-v1.1.0-TODO-300o). The null fit never goes through glmmTMB / geepack, also when the class's own fit
# does (use_rcpp = FALSE; DECISION-v1.1.0-TODO-300j, -302, -304). A hook returns NULL when the null fit is unavailable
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
		s = stats::sd(v)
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

# InferenceCountKKGLMM: the Poisson random-intercept GLMM (60-node rule, as fast_poisson_glmm_cpp) on the null design;
# r_i = the posterior mean of y_i - exp(eta_i + b) over the group's random intercept.
kk_poisson_glmm_rand_score_residuals = function(private, detail = FALSE) {
	lay = kk_mixed_rand_score_layout(private)
	X0 = kk_mixed_rand_score_null_X(private)
	y = as.numeric(private$y)
	b = kk_glmm_rand_score_glm_start(X0, y, "poisson")
	start = if (is.null(b)) NULL else c(b, log(0.5))
	out = kk_glmm_null_unit_scores_cpp("poisson", X0, y, lay$group, n_units = private$n, start = start, n_gh = 60L)
	kk_mixed_rand_score_finish(out, detail, list(X = X0, group = lay$group, start = start, y = y, n_gh = 60L))
}

# InferenceOrdinalKKGLMM: the cumulative-logit random-intercept GLMM (20-node rule, as fast_ordinal_glmm_cpp; the same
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
	out = kk_glmm_null_unit_scores_cpp("cumlogit", X0, y, lay$group, n_units = private$n, K = K, n_gh = 20L)
	kk_mixed_rand_score_finish(out, detail, list(X = X0, group = lay$group, y = y, K = K, n_gh = 20L))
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

# InferenceCountKKHurdlePoissonOneLik: the class's count likelihood with beta_T = 0 (its estimand is the count part's
# conditional log rate ratio; the hurdle part never enters, as in the class's fit): the zero-truncated Poisson
# random-intercept GLMM on the matched rows with a positive count (7-node rule, as fast_hurdle_poisson_glmm_cpp), entered
# only when there are more of them than coefficients (the class's rule; w-free), plus a Poisson row per reservoir unit.
# Matched units with y = 0 score 0. The null design is reduced on the rows that enter.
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
		unit_b = rep(NA_integer_, length(res)), start = start, n_gh = 7L)
	kk_mixed_rand_score_finish(out, detail, list(X = X0, group = lay$group, pos = pos, res = res, start = start,
		y = y, n_gh = 7L))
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
# (reservoir units their own group; 20-node rule, as fast_weibull_frailty_cpp) on the null design; params [log sigma,
# beta, log s_u]; r_i = the posterior mean of (exp(z_i) - delta_i) / sigma, z_i = (log t_i - eta_i - u) / sigma (a
# positive coefficient lengthens times, the class's log time ratio). Start: the Weibull AFT kernel on the null design.
kk_weibull_frailty_rand_score_residuals = function(private, detail = FALSE) {
	lay = kk_mixed_rand_score_layout(private)
	X0 = kk_mixed_rand_score_null_X(private)
	y = as.numeric(private$y)
	dead = as.numeric(private$dead)
	fit = tryCatch(suppressWarnings(fast_weibull_regression_cpp(X0, y, dead, estimate_only = TRUE)), error = function(e) NULL)
	pw = as.numeric(fit$params %||% c(fit$b, fit$log_sigma))
	start = if (length(pw) == ncol(X0) + 1L && all(is.finite(pw))) c(pw[ncol(X0) + 1L], pw[seq_len(ncol(X0))], log(0.5)) else NULL
	out = kk_glmm_null_unit_scores_cpp("weibull", X0, y, lay$group, n_units = private$n, aux = dead, start = start, n_gh = 20L)
	kk_mixed_rand_score_finish(out, detail, list(X = X0, group = lay$group, start = start, y = y, dead = dead, n_gh = 20L))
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
