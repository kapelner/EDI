#' GEE Inference for KK Designs with Ordinal Response
#'
#' Fits a \strong{proportional-odds local-odds-ratio} Generalized Estimating
#' Equations model for ordinal responses under a
#' KK matching-on-the-fly design, using the treatment indicator and,
#' optionally, all recorded covariates as predictors. Each GEE cluster is
#' either a matched pair (2 members) or a reservoir singleton (1 member) — GEE
#' is used here purely to fit one marginal cumulative-logit model jointly
#' across matched-pair and reservoir subjects while accounting for the
#' within-pair correlation the matching induces, not as a
#' longitudinal/repeated-measures tool. Unlike the other \verb{Inference*KKGEE}
#' classes in this family (continuous/count/incidence/proportion, which use an
#' internal Rcpp solver with an exchangeable working correlation), this ordinal
#' class models the category indicators of each subject with a cumulative-logit
#' marginal model and a working association of one common ("uniform") log local
#' odds ratio within a pair, estimated from the pairs' cross-classified responses
#' by a linear-by-linear log-linear model; the pair's joint category
#' probabilities follow by iterative proportional fitting. This is the
#' local-odds-ratio GEE of Touloumis, Agresti and Kateri (2013), the model of
#' \code{multgee::ordLORgee(LORstr = "uniform")}, fitted by EDI's own C++ solver
#' (\pkg{multgee} is not needed). The fitted treatment coefficient (on
#' \eqn{\mathrm{logit}\,P(Y \le j) = \alpha_j + x'\beta}) is negated when
#' reported so that, consistently with EDI's other ordinal estimators, a positive
#' estimate means movement toward higher response categories. Inference is quasi-likelihood/
#' estimating-equation based (\code{likelihood_tier = "quasi"}): standard
#' errors are GEE sandwich (robust) standard errors, not model-likelihood-based.
#' Bayesian-bootstrap inference is temporarily unavailable because the ordinal
#' GEE solver does not yet accept the non-uniform observation weights needed to
#' refit the same clustered estimator. It will remain
#' disabled until the weighted ordinal-GEE implementation planned for v1.1.0
#' is complete.
#'
#' When the two responses within the matched pairs are perfectly ordered (for
#' example every treated subject is in the top category, so one member of every
#' pair is), the local odds ratio of the working association is infinite and the
#' model cannot be fitted: the estimate is \code{NA} with reason
#' \code{ordinal_kk_gee_association_infinite} and one
#' \code{edi_nonestimable_estimate_warning}, and so are the inferences built on it.
#' Under other (quasi-)complete separation (for example by a covariate), the fit
#' has no finite solution and the sandwich standard error collapses. The class
#' then warns once (\code{edi_logistic_separation_warning}) and returns \code{NA}
#' for the asymptotic p-value and confidence interval, and the jackknife methods
#' return \code{NA} with an \code{edi_procedure_na_warning} (reason
#' \code{jackknife_full_data_separation}); the point estimate is unchanged. Merge
#' sparse categories, fit fewer covariates, or use another ordinal class.
#'
#' @references Touloumis, A., Agresti, A., and Kateri, M. (2013). "GEE for
#'   Multinomial Responses Using a Local Odds Ratios Parameterization."
#'   \emph{Biometrics}, 69(3), 633-640, \doi{10.1111/biom.12054}, for the
#'   local-odds-ratio GEE fitted here; Touloumis, A. (2015). "R Package multgee: A
#'   Generalized Estimating Equations Solver for Multinomial Responses."
#'   \emph{Journal of Statistical Software}, 64(8), 1-14,
#'   \doi{10.18637/jss.v064.i08}, for the reference implementation it reproduces; Liang, K.-Y., and Zeger, S. L.
#'   (1986). "Longitudinal Data Analysis Using Generalized Linear Models."
#'   \emph{Biometrika}, 73(1), 13-22, \doi{10.1093/biomet/73.1.13}, for the
#'   underlying GEE estimating-equation framework.
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 10, response_type = 'ordinal')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(sample(1:4, 10, replace = TRUE))
#' inf = InferenceOrdinalKKGEE$new(seq_des)
#' inf$compute_estimate()
#' }
#' @section Score randomization test:
#' Not offered: \code{compute_pval(procedure = edi_randomization(statistic = "score"))}
#' is refused (\code{edi_unsupported_procedure}), because the local-odds-ratio GEE
#' has no null-fit score hook for that statistic yet. The default randomization statistic is available.
#' @eval rd_small_sample_section("InferenceOrdinalKKGEE")
#' @export
InferenceOrdinalKKGEE = define_inference_class(
	classname = "InferenceOrdinalKKGEE",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"Jackknife",
		"KKGEE"
	),
	public = list(
		#' @description Initialize KK ordinal GEE inference, validate the ordinal
		#'   matched/reservoir design, and prepare the proportional-odds
		#'   local-odds-ratio GEE fitting machinery used by
		#'   \code{\link[EDI:InferenceOrdinalKKGEE]{InferenceOrdinalKKGEE}}.
		#' @param des_obj A completed \code{Design} object with an ordinal response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose Whether to print progress messages.
		#' @param smart_cold_start_default Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			private$init_kk_gee_shared(des_obj)
		},
		#' @description Recomputes the KK ordinal treatment estimate under
		#'   subject/block bootstrap weights. In EDI this hook is called only by the
		#'   Bayesian bootstrap, which is disabled for this class (see the class
		#'   description), so no built-in inference method reaches it; it runs only
		#'   when called directly. If the supplied weights are all
		#'   (numerically) equal, this short-circuits to the unweighted
		#'   \code{$compute_estimate(estimate_only = TRUE)} (the
		#'   proportional-odds GEE fit) rather than refitting. Otherwise, since
		#'   the ordinal GEE solver does not yet take observation weights, this
		#'   falls back to a \strong{different, approximating} model: a plain
		#'   (non-GEE, no matched-pair clustering) weighted proportional-odds
		#'   ordinal logistic regression via
		#'   \code{\link{fast_ordinal_regression_weighted_cpp}}, treating the
		#'   coefficient on the first predictor column as the treatment effect.
		#'   This always leaves the standard error and degrees of freedom
		#'   unavailable (\code{s_beta_hat_T = NA}, \code{df = Inf}) regardless of
		#'   \code{estimate_only}, since it is a point-estimate-only fallback path.
		#' @param subject_or_block_weights Subject-, block-, cluster-, or matched-set
		#'   bootstrap weights.
		#' @param estimate_only If \code{TRUE}, compute only the weighted point
		#'   estimate. Has no effect on the weighted (non-uniform-weight) fallback
		#'   path, which never computes a standard error regardless.
		#' @return The treatment estimate (log odds ratio) under \code{subject_or_block_weights}, a numeric scalar. With effectively constant weights it is the unweighted GEE estimate;
		#'   otherwise it comes from the approximating weighted proportional-odds fit, and the standard error is left \code{NA}. \code{NA_real_} when no row has a positive finite weight and a finite response, or the weighted fit fails.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			if (length(row_weights) > 0L && all(is.finite(row_weights)) &&
			    (max(row_weights) - min(row_weights)) <= sqrt(.Machine$double.eps)) {
				beta_hat_T = as.numeric(self$compute_estimate(estimate_only = TRUE))[1L]
				if (is.finite(beta_hat_T)) {
					private$cached_values$beta_hat_T = beta_hat_T
					private$cached_values$s_beta_hat_T = NA_real_
					private$cached_values$df = Inf
					private$cached_values$summary_table = NULL
					return(private$cached_values$beta_hat_T)
				}
			}
			pred_df = private$gee_predictors_df()
			ok = is.finite(row_weights) & row_weights > 0 & is.finite(private$y)
			if (!any(ok)) {
				private$cached_values$beta_hat_T = NA_real_
				private$cached_values$s_beta_hat_T = NA_real_
				return(NA_real_)
			}
			X_fit = as.matrix(pred_df[ok, , drop = FALSE])
			y_fit = as.numeric(private$y[ok])
			n_params = ncol(X_fit) + length(sort(unique(y_fit))) - 1L
			mod = tryCatch(
				fast_ordinal_regression_weighted_cpp(
					X = X_fit,
					y = y_fit,
					weights = as.numeric(row_weights[ok]),
					warm_start_params = private$get_fit_warm_start_for_length("params", n_params),
					warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
					smart_cold_start = private$smart_cold_start_default
				),
				error = function(e) NULL
			)
			if (!is.null(mod) && !is.null(mod$params)) {
				private$set_fit_warm_start(as.numeric(mod$params), "params", fisher = mod$observed_information)
			}
			beta_hat_T = if (is.null(mod) || length(mod$b) < 1L) NA_real_ else as.numeric(mod$b[1L])
			private$cached_values$beta_hat_T = beta_hat_T
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$df = Inf
			private$cached_values$summary_table = NULL
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# Bayesian bootstrap is deliberately disabled for this class because the
		# primary estimator is the local-odds-ratio GEE whereas non-uniform weighted
		# refits currently use a non-GEE surrogate. See the v1.1.0 implementation
		# plan in ../metadata/new_feature_plans.
		supports_bayesian_bootstrap = function() FALSE,
		gee_response_type = function() "ordinal",
		gee_family        = function() stats::binomial(link = "logit"),
		# Ordinal response: the native proportional-odds local-odds-ratio GEE
		# (ordinal_lor_gee_cpp(), fast_ordinal_lor_gee.cpp), which replaced
		# multgee::ordLORgee(LORstr = "uniform", link = "logit") per
		# DECISION-v1.1.0-TODO-294y (v1.1.0-TODO-294, plan TODO-24). The returned
		# list keeps the fields the rest of the class read from the multgee fit
		# (coefficients in multgee's parameterization, robust.variance,
		# naive.variance, linear.predictors) and adds sandwich_parts (per-subject
		# and per-pair scores, pair ids, bread) for the CR0 / CR1 types.
		# NULL when the fit fails (rank-deficient design, fewer than three
		# observed categories, no pair, or a robust covariance that is not
		# positive definite), as multgee's errors did. A diverging (separated)
		# fit is returned with converged = FALSE, as multgee returned its
		# iteration-15 value; the separation check below then clears the SE.
		# When the pairs' response table is perfectly ordered, the local odds
		# ratio is infinite and the fit is refused: the result is then
		# list(available = FALSE, unavailable_reason = "association_infinite")
		# (DECISION-v1.1.0-TODO-294ag, owner 2026-12-16; multgee went on with
		# gnm's arbitrary large value).
		fit_ordinal_gee_mod = function(bstart = NULL, predictors_df = NULL){
			group_id = kk_glmm_group_ids(private$m, private$n)
			pred_df = predictors_df %||% private$gee_predictors_df()
			X_fit = as.matrix(pred_df)
			storage.mode(X_fit) = "double"
			fit = tryCatch(
				ordinal_lor_gee_cpp(
					X = X_fit,
					y = as.numeric(private$y),
					cluster_id = as.numeric(group_id),
					start = if (is.null(bstart)) NULL else as.numeric(bstart)
				),
				error = function(e) NULL
			)
			if (!is.null(fit) && isFALSE(fit$available)) {
				return(list(available = FALSE, unavailable_reason = fit$unavailable_reason))
			}
			# A warm start from a fit that did not converge (a diverged, separated
			# fit) must not move the result: retry from the default start.
			if (!is.null(fit) && !isTRUE(fit$converged) && !is.null(bstart)) {
				fit_cold = tryCatch(
					ordinal_lor_gee_cpp(X = X_fit, y = as.numeric(private$y), cluster_id = as.numeric(group_id)),
					error = function(e) NULL
				)
				if (!is.null(fit_cold)) fit = fit_cold
			}
			if (is.null(fit)) return(NULL)
			if (!all(is.finite(fit$robust_vcov)) || !(fit$robust_min_eigen > 0)) return(NULL)
			K = length(fit$levels)
			xnames = c(paste0("beta", seq_len(K - 1L), "0"), colnames(pred_df))
			names(fit$coefficients) = xnames
			dimnames(fit$robust_vcov) = list(xnames, xnames)
			dimnames(fit$naive_vcov) = list(xnames, xnames)
			fit$robust.variance = fit$robust_vcov
			fit$naive.variance = fit$naive_vcov
			fit$linear.predictors = fit$linear_predictors
			colnames(fit$sandwich_parts$scores) = xnames
			colnames(fit$sandwich_parts$score_g) = xnames
			dimnames(fit$sandwich_parts$bread) = list(xnames, xnames)
			fit
		},
		# summary table of the ordinal GEE fit, in the layout multgee's
		# summary.LORgee() gave: estimate, robust SE, robust z and its two-sided
		# normal p-value per coefficient. The fit's slopes are positive toward
		# LOWER categories, logit P(Y <= k) = alpha_k + x'b; the table shows them
		# in EDI's convention, logit P(Y <= k) = alpha_k - x'beta, so the
		# treatment row has compute_estimate()'s sign (v1.0.7-TODO-296). Not
		# rounded, so its SE is the one the Wald test uses.
		ordinal_gee_summary_table = function(mod){
			b = mod$coefficients
			slopes = seq_along(b) >= private$gee_treatment_index(b)
			b[slopes] = -b[slopes]
			se = sqrt(diag(mod$robust.variance))
			z = b / se
			tab = cbind(b, se, z, 2 * stats::pnorm(-abs(z)))
			dimnames(tab) = list(names(b), c("Estimate", "san.se", "san.z", "Pr(>|san.z|)"))
			tab
		},
		# Unlike the mixin's own geeglm-based GEE fits (fit_gee_with_fallback,
		# approximate_bootstrap_distribution_beta_hat_T's GEE loop), which
		# already iterate over private$gee_predictors_df_candidates() -- a
		# QR-hardened sequence of rank-reduced candidate design matrices --
		# fit_ordinal_gee_mod() used to be called directly on the raw,
		# unreduced gee_predictors_df(). Some fixture covariate matrices
		# (e.g. the "diamonds" dataset's `~0+.` model.matrix, which keeps
		# every level of its first categorical factor -- an implicit
		# intercept column) are then rank-deficient, and the ordinal GEE
		# refuses any non-full-rank design (multgee::ordLORgee()'s vglm()
		# backend did too: "vglm() only handles full-rank models"), an error
		# fit_ordinal_gee_mod() turns into a plain NULL fit --
		# reproduced exactly with a diamonds-shaped 148x24 design (74-89%
		# NA rate on that dataset in the comprehensive-results survey).
		# This wrapper mirrors the mixin's own fallback pattern: try each
		# QR-hardened candidate predictor set in turn, keeping the original
		# bstart only when its length still matches (a different candidate
		# has a different parameter count).
		fit_ordinal_gee_mod_with_fallback = function(bstart = NULL){
			base_pred_df = private$gee_predictors_df()
			base_ncol = ncol(base_pred_df)
			for (predictors_df in private$gee_predictors_df_candidates()) {
				bstart_try = if (!is.null(bstart) && ncol(predictors_df) == base_ncol) bstart else NULL
				mod = private$fit_ordinal_gee_mod(bstart = bstart_try, predictors_df = predictors_df)
				if (is.null(mod)) next
				# The association depends on the responses and pairs only, not on the
				# predictors: no other candidate can fit either.
				if (isFALSE(mod$available)) return(mod)
				beta = tryCatch(stats::coef(mod), error = function(e) NULL)
				if (!is.null(beta) && private$gee_coefficients_are_usable(beta)) {
					attr(mod, "edi_fit_predictors") = predictors_df
					return(mod)
				}
			}
			NULL
		},
		# Randomization inference must reuse the ordinal GEE fit (not the generic
		# geeglm-based mixin fallback, which errors on >2-level responses and
		# silently returns NA for every permutation replicate) and must not
		# write into cached_values, since permuted data is fit repeatedly.
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			mod = private$fit_ordinal_gee_mod_with_fallback()
			if (is.null(mod) || isFALSE(mod$available)) return(NA_real_)
			beta = stats::coef(mod)
			j_treat = private$gee_treatment_index(beta)
			if (!is.finite(j_treat) || is.na(j_treat) || j_treat < 1L || j_treat > length(beta)) return(NA_real_)
			# The ordinal GEE (like multgee) parameterizes cumulative links as
			#   F^{-1}{Pr(Y <= j | x)} = alpha_j + x' beta,
			# whereas EDI's ordinal estimand convention uses alpha_j - x' beta,
			# so positive effects consistently mean movement toward higher categories.
			-as.numeric(beta[[j_treat]])
		},
		shared_gee_dispatch = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			n_beta = ncol(private$gee_predictors_df()) + length(unique(private$y)) - 1L
			bstart = private$get_fit_warm_start_for_length("beta", n_beta)
			mod = private$fit_ordinal_gee_mod_with_fallback(bstart = bstart)
			# v1.0.6-TODO-76: a warm start taken from a diverged (separated)
			# earlier fit made multgee::ordLORgee fail outright, which used to turn
			# compute_estimate(estimate_only = TRUE) followed by any SE-based call
			# into a silent NA fit. Retry from a cold start before giving up.
			if (is.null(mod) && !is.null(bstart)) mod = private$fit_ordinal_gee_mod_with_fallback(bstart = NULL)
			if (!is.null(mod) && isFALSE(mod$available)) {
				edi_cache_nonestimable_estimate_and_warn(self, private,
					paste0("ordinal_kk_gee_", mod$unavailable_reason %||% "fit_unavailable"))
				return(invisible(NULL))
			}
			if (is.null(mod)){
				edi_cache_nonestimable_estimate_and_warn(self, private, "ordinal_kk_gee_fit_unavailable")
				return(invisible(NULL))
			}
			beta = stats::coef(mod)
			private$set_fit_warm_start(beta, "beta")

			j_treat = private$gee_treatment_index(beta)
			# Convert the fit's positive-toward-lower cumulative-link coefficient
			# to EDI's positive-toward-higher ordinal estimand convention.
			private$cached_values$beta_hat_T = -as.numeric(beta[j_treat])
			if (estimate_only) return(invisible(NULL))
			vcov_robust = mod$robust.variance
			if (is.null(vcov_robust)) {
				private$cached_values$s_beta_hat_T = NA_real_
			} else {
				private$cached_values$s_beta_hat_T = sqrt(as.numeric(vcov_robust[j_treat, j_treat]))
			}
			private$cached_values$df = Inf
			private$cached_values$summary_table = private$ordinal_gee_summary_table(mod)
			# Pieces for the CR0 / CR1 sandwich types (plan TODO-6): per-pair
			# scores, pair ids and bread, in multgee's parameterization.
			private$cached_values$ordinal_gee_sandwich_parts = mod$sandwich_parts
			# v1.0.6-TODO-76: the ordinal analogue of the v1.0.6-TODO-72 check in
			# shared_gee_default(). Under (quasi-)complete separation (e.g. every
			# treated subject in the top category) the cumulative-logit GEE has no
			# finite solution: the fit stops at a huge beta_hat_T with a sandwich
			# SE that is not an estimate of anything (repro: estimate 23.6, CI
			# (21.33, 25.80), p ~ 1e-95). When a subject's fitted cumulative
			# probabilities are numerically 0 or 1, check the fitted predictors
			# and all cutpoints jointly before flagging separation. Only a
			# confirmed case clears the SE, asymptotic p-value and CI.
			private$cached_values$gee_full_fit_separated = FALSE
			s = private$cached_values$s_beta_hat_T
			if (is.finite(s) && s > 0) {
				eta = private$ordinal_gee_max_abs_cumulative_logit(mod)
				n_extreme = if (length(eta)) edi_logistic_n_fitted_extreme(matrix(eta, ncol = 1L), 1) else NA_integer_
				if (!is.na(n_extreme) && n_extreme > 0L &&
					isTRUE(edi_ordinal_cumulative_data_separated(attr(mod, "edi_fit_predictors"), private$y))) {
					edi_warn_logistic_separation_once(self, private, matrix(eta, ncol = 1L), 1, advice = paste0(
						"The sandwich standard error is degenerate, so the asymptotic p-value and confidence interval are ",
						"returned as NA. Use a randomization test (compute_pval(procedure = edi_randomization())), merge sparse ",
						"categories, or use fewer covariates."
					))
					private$cached_values$gee_full_fit_separated = TRUE
					private$cache_nonestimable_se("ordinal_kk_gee_separation")
				}
			}
			invisible(NULL)
		},
		# v1.0.6-TODO-76: per subject, the largest |cumulative logit| of an
		# ordinal GEE fit (its linear.predictors, one column per cutpoint). A value
		# beyond qlogis(1 - eps) means some fitted cumulative probability, hence
		# some category probability, is numerically 0 or 1. NULL if unavailable.
		ordinal_gee_max_abs_cumulative_logit = function(mod){
			lp = tryCatch(as.matrix(mod$linear.predictors), error = function(e) NULL)
			if (is.null(lp) || !length(lp) || anyNA(lp)) return(NULL)
			as.numeric(apply(abs(lp), 1L, max))
		}
	),
	metadata = list(likelihood_tier = "quasi"),
	overrides = list(
		public = c(
			"compute_estimate",
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
			"compute_rand_two_sided_pval_private",
			"supports_bayesian_bootstrap",
			"shared",
			"compute_treatment_estimate_during_randomization_inference",
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"jackknife_full_fit_is_separated",
			"supports_reusable_bootstrap_worker",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
			"compute_wald_confidence_interval_impl",
			"compute_wald_two_sided_pval_impl",
			"get_complexity_tier"
		)
	)
)
#' GLMM Inference for KK Designs with Ordinal Response
#'
#' Fits a cumulative-logit random-intercept mixed model (proportional odds) for
#' ordinal responses under a KK matching-on-the-fly design:
#' \eqn{\mathrm{logit}(P(Y_i \le k \mid w_i, x_i, b_{g(i)})) = \alpha_k - (\beta_T
#' w_i + x_i^\top \gamma) - b_{g(i)}}, for cutpoints \eqn{\alpha_1 < \cdots <
#' \alpha_{K-1}}, treatment indicator \eqn{w_i}, covariates \eqn{x_i}, and a
#' matched-pair random intercept \eqn{b_g \sim N(0, \sigma_b^2)} that is
#' integrated out of the marginal likelihood by Gauss-Hermite quadrature with
#' 60 fixed nodes (the rule of \code{\link[EDI:InferenceOrdinalKKCLMM]{InferenceOrdinalKKCLMM}}) in every
#' fit, test and resampling refit. Fixed nodes are inaccurate when \eqn{\sigma_b} is very large, so in
#' small samples with strong pair effects a fit, or a jackknife or bootstrap refit, can stop at an
#' extreme estimate. The native implementation is documented in
#' \code{\link{fast_ordinal_glmm_cpp}}. \eqn{g(i)} is
#' subject \eqn{i}'s matched-pair group id; reservoir
#' (unmatched) subjects each get their own singleton group, contributing no
#' within-group correlation but still entering the joint likelihood. The
#' treatment coefficient \eqn{\beta_T} is a log-odds-ratio: \eqn{\exp(\beta_T)}
#' is the (conditional-on-\eqn{b_g}) odds ratio of being at or above any given
#' response category. \code{likelihood_tier = "full"}: likelihood-ratio, score,
#' Wald, and gradient tests are available when the fit converges.
#' Validity requires the random-intercept
#' structure to correctly capture the design's matching dependence, proportional
#' odds (the treatment/covariate effect is constant across cutpoints), and
#' correct specification of the fixed-effects formula.
#'
#' This differs from the GEE sibling
#' \code{\link[EDI:InferenceOrdinalKKGEE]{InferenceOrdinalKKGEE}} in estimand
#' and inference basis: the GLMM's \eqn{\beta_T} is a
#' subject-specific (conditional) log-odds-ratio with model-likelihood-based
#' inference, while the GEE's is a population-averaged (marginal) log-odds-ratio
#' with sandwich-based inference; the two need not numerically agree even on the
#' same data, and the correct choice depends on whether a
#' subject-specific/conditional or population-averaged/marginal treatment
#' effect is of interest.
#'
#' \strong{No matched pairs.} A KK design can form no matched pair at all: with
#' no covariates (\code{design_formula = ~ 1}) or with covariates under which no
#' subject matched, every subject goes to the reservoir and every random-intercept
#' group is a single subject. \eqn{\sigma_b^2} is then identified only through
#' the shape of the logit link, not by any within-pair correlation, and the fit
#' can slide to an arbitrary \eqn{\sigma_b}, which rescales \eqn{\hat\beta_T}.
#' In that case the class fits \eqn{\sigma_b = 0}: the fixed-effects
#' proportional-odds model on all subjects (the model of \code{ordinal::clm()} and
#' \code{\link[EDI:InferenceOrdinalPropOddsRegr]{InferenceOrdinalPropOddsRegr}}), in
#' every procedure: the estimate, the Wald, score, likelihood-ratio and gradient
#' tests and their intervals (whose null fits also have \eqn{\sigma_b = 0}, so
#' \eqn{\sigma_b} is not a free parameter), the parametric bootstrap (simulated
#' without a pair effect), the randomization tests, the other bootstraps and the
#' jackknife. \eqn{\sigma_b} is then not estimated and has no standard error. The
#' estimate is the marginal fixed-effects estimate, with no within-pair
#' correlation used. A warning of class \code{edi_kk_no_matched_pairs_warning}
#' says so, once per object.
#'
#' @references Hedeker, D., and Gibbons, R. D. (1994). "A Random-Effects
#'   Ordinal Regression Model for Multilevel Analysis." \emph{Biometrics},
#'   50(4), 933-944, \doi{10.2307/2533433}, for the random-effects
#'   cumulative-logit model; Pinheiro, J. C., and Bates, D. M. (1995).
#'   "Approximations to the Log-Likelihood Function in the Nonlinear
#'   Mixed-Effects Model." \emph{Journal of Computational and Graphical
#'   Statistics}, 4(1), 12-35, \doi{10.1080/10618600.1995.10474663}, for the
#'   Gauss-Hermite quadrature approximations used to integrate out the
#'   random intercept.
#'
#' @seealso Comparable Python API:
#'   \href{https://www.statsmodels.org/stable/mixed_linear.html}{statsmodels
#'   MixedLM} (continuous analog; no ordinal-GLMM in \pkg{statsmodels}).
#'   See also: \href{https://en.wikipedia.org/wiki/Ordinal_regression}{Ordinal
#'   regression} and \href{https://en.wikipedia.org/wiki/Mixed_model}{Mixed
#'   model} (Wikipedia).
#'
#' @examples
#' seq_des = DesignSeqOneByOneKK14$new(n = 40, response_type = 'ordinal')
#' for (i in 1:40) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(sample(1:4, 40, replace = TRUE))
#' \donttest{
#' inf = InferenceOrdinalKKGLMM$new(seq_des)
#' inf$compute_estimate()
#' }
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed, on the design's pairs, each reservoir
#' unit its own group). The null fit does not depend on the assignment, so it
#' serves every redraw and each redraw is a dot product; the test is exact under
#' the sharp null of no effect. Opt-in (the default statistic is unchanged).
#' p-values at \code{delta = 0} only, so \code{delta != 0} and transformed
#' responses are refused.
#' Here \eqn{r_i} is the posterior mean, over unit \eqn{i}'s pair random
#' intercept, of \eqn{\partial \log P(Y_i = y_i \mid \eta_i + b) / \partial \eta_i}
#' at the null cumulative-logit GLMM fit, as for the KK CLMM logit class.
#' The null fit is computed in C++ (the package's own kernels) and polished to a stationary point; when it is not
#' available the p-value is \code{NA} (reason \code{rand_score_null_fit_unavailable}).
#' Exact on designs whose redraws keep the observed pairs (KK14, and KK21 /
#' KK21stepwise with \code{condition_on_ws_for_rand_tests = TRUE}, which is
#' approximate for KK21stepwise exactly as the default statistic is). On a KK21
#' replay design (\code{condition_on_ws_for_rand_tests = FALSE}) it is exact at
#' \code{delta = 0}: KK21's pairs depend on the responses, the covariates and the
#' matching cutoff's own random draws, never on the assignment, so scores built on
#' the observed pairs serve every replayed assignment (the replays' own pairings are
#' ignored); there \code{delta != 0} and the score CI are refused. KK21stepwise
#' replay designs are refused (their weights regress on \code{w}, so their pairs
#' depend on the assignment).
#' @eval rd_small_sample_section("InferenceOrdinalKKGLMM")
#' @export
InferenceOrdinalKKGLMM = define_inference_class("InferenceOrdinalKKGLMM",
	inherit = Inference,
	# 2026-08-19 (fix_inference_hierarchy.md "KK And IVWC Estimators", "Migrate
	# KK GEE and GLMM classes"): flipped from the raw-splice
	# `utils::modifyList(as.list(InferenceMixinKKGLMMShared$public), list(...))`
	# state (manual harvesting of the KKGLMM raw source under
	# `inherit = InferenceParamBootstrap`) to composing the registered `KKGLMM`
	# component directly, plus `BayesianBootstrap`/`ParametricLikelihoodBootstrap`
	# -- same hybrid-state fix as InferenceContinKKGLMM/InferenceCountKKGLMM
	# earlier this stretch.
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"ParametricLikelihoodBootstrap",
		"KKGLMM"
	),
	metadata = list(likelihood_tier = "full"),
	public = list(
		#' @description Initialize inference for the cumulative-logit random-intercept
		#'   mixed model \eqn{\mathrm{logit}(P(Y_i \le k)) = \alpha_k - (\beta_T W_i +
		#'   X_i^\top \gamma) - b_{g(i)}}, \eqn{b_g \sim N(0, \sigma_b^2)}, where
		#'   \eqn{g(i)} is subject \eqn{i}'s matched-pair group id (reservoir subjects
		#'   get singleton groups). Does not fit the model; the fit is deferred to
		#'   the first call to \code{compute_estimate()} or a method that requires it.
		#' @param des_obj A completed \code{Design} object with an ordinal response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose Whether to print progress messages.
		#' @param smart_cold_start_default Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			if (should_run_asserts()) {
				assertFormula(model_formula, null.ok = TRUE)
			}
			super$initialize(des_obj, model_formula = model_formula, verbose = verbose, smart_cold_start_default = smart_cold_start_default)
			private$init_kk_glmm_shared(des_obj)
			# v1.0.6-TODO-238 (DECISION-v1.0.6-TODO-238 (b)): no matched pair -> every procedure fits sigma_b = 0.
			private$kk_ordinal_no_pairs = kk_ordinal_design_has_no_pairs(private$m, private$n)
		},
		#' @description Fits the cumulative-logit random-intercept mixed model by
		#'   60-node Gauss-Hermite quadrature and
		#'   returns \eqn{\hat\beta_T}, the estimated treatment log-odds-ratio,
		#'   conditional on the matched-pair random intercept. The fit caches
		#'   the estimate and, when requested, the Wald standard error, and also
		#'   caches the fitted model and full parameter vector for
		#'   likelihood tests. A native fit that fails the projected-gradient convergence check,
		#'   produces non-finite parameters, reaches the upper random-effect variance
		#'   boundary, or has an estimate or standard error above
		#'   \code{private$max_abs_reasonable_coef} is cached as
		#'   nonestimable rather than returned. A valid fit without a finite positive
		#'   model variance for the treatment coefficient keeps its estimate; its Wald
		#'   standard error, p-value and interval are \code{NA}, with a warning of class
		#'   \code{edi_wald_unavailable_warning}. A valid near-zero random-effect variance boundary
		#'   is accepted using conditional fixed-effect information. The native
		#'   optimizer retains multistart L-BFGS for basin selection and, only when
		#'   its finite selected point fails the projected-score tolerance, applies
		#'   a damped-Newton polish using the numerical Hessian. The polished point
		#'   is retained only if it remains finite and does not increase the
		#'   negative log-likelihood; at a valid lower variance boundary, the
		#'   KKT-satisfied variance coordinate is excluded from that Newton system.
		#' @param estimate_only If \code{TRUE}, skip standard-error/variance-component
		#'   computation and cache only the point estimate; used by randomization and
		#'   bootstrap resampling paths where only \eqn{\hat\beta_T} is needed per
		#'   replicate.
		#' @return The treatment log-odds-ratio estimate \eqn{\hat\beta_T} from the ordinal random-intercept model, a numeric scalar, or \code{NA_real_} when it cannot be estimated.
		#'   The value is cached on the object.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			# DECISION-v1.0.7-TODO-234 (a): re-warn when handing back a cached non-estimable NA (v1.0.7-TODO-194).
			edi_warn_cached_nonestimable_estimate(self, private)
			private$cached_values$beta_hat_T
		},
		#' @description Refits the ordinal random-intercept model with
		#'   subject/block-level weights applied to each row's contribution to the
		#'   marginal likelihood (Bayesian-bootstrap or nonparametric-bootstrap
		#'   draw weights, expanded from subject/block level to individual rows via
		#'   \code{private$expand_subject_or_block_weights_to_row_weights()}). The
		#'   weighted refit is the same native cumulative-logit random-intercept fit
		#'   (60-point Gauss-Hermite quadrature) as the unweighted one, with each row's
		#'   conditional log-likelihood term multiplied by its weight, so it keeps the
		#'   conditional treatment-coefficient estimand reported by the unweighted fit.
		#'   A failed weighted fit is nonestimable (\code{NA}, reason
		#'   \code{"kk_glmm_weighted_fit_failed"}); no other fitter is substituted. When the design formed no
		#'   matched pair (every group a singleton), the weighted refit is the fixed-effects (\eqn{\sigma_b = 0})
		#'   fit, as in every other procedure (see the class details). When weights are effectively constant, this
		#'   collapses to the unweighted \code{compute_estimate()} call (returns
		#'   \code{df = Inf} to signal a degenerate/skipped bootstrap replicate
		#'   rather than refitting). Rows with non-finite or non-positive weight, or
		#'   non-finite response, are dropped from the weighted fit; if no rows
		#'   remain, the estimate is \code{NA}.
		#' @param subject_or_block_weights Subject-, block-, cluster-, or matched-set
		#'   bootstrap weights.
		#' @param estimate_only If \code{TRUE}, compute only the weighted point
		#'   estimate.
		#' @template return-estimate-with-bootstrap-weights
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
			result = private$weighted_ordinal_glmm_fit(row_weights, estimate_only = estimate_only)
			private$cached_values$beta_hat_T = result$beta
			private$cached_values$s_beta_hat_T = result$se
			private$cached_values$df = Inf
			private$cached_values$summary_table = NULL
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-9): the score randomization statistic's null
		# scores, the cumulative-logit random-intercept GLMM on the null design (kk_ordinal_glmm_rand_score_residuals()).
		rand_score_residuals = function() count_rand_score_cached(private, "kk_ordinal_glmm", function() kk_ordinal_glmm_rand_score_residuals(private)),
		glmm_response_type  = function() "ordinal",
		# v1.0.6-TODO-238 (DECISION-v1.0.6-TODO-238 (b)): TRUE when the design formed no matched pair (set at
		# construction, kk_ordinal_design_has_no_pairs()); then every kernel call fits sigma_b = 0.
		kk_ordinal_no_pairs = FALSE,
		# The sigma_b = 0 kernel settings (kk_ordinal_sigma_zero_call_args(), helper_ordinal_mixed_fit.R) when the design
		# formed no matched pair: a one-node rule (the random intercept drops out of the likelihood exactly) and log sigma
		# held at the kernel's lower bound -8, so it is not estimated, scored or counted (its information row is
		# decoupled from the others). Otherwise call_args unchanged.
		glmm_sigma_zero_args = function(call_args){
			if (!isTRUE(private$kk_ordinal_no_pairs)) return(call_args)
			total = as.integer(call_args$K) - 1L + ncol(as.matrix(call_args$X)) + 1L
			kk_ordinal_sigma_zero_call_args(call_args, total, KK_ORDINAL_NO_PAIR_LOG_SIGMA[["glmm"]])
		},
		# v1.1.0-TODO-321: the Bayesian-bootstrap refit is the native kernel of shared_rcpp() with case
		# weights (fast_ordinal_glmm_cpp(weights = ): each pair's integrated log-likelihood times its weight,
		# DECISION-v1.1.0-TODO-321c; not ordinal::clmm's inside-the-integral weighting), with the same
		# fixed-effects warm start, eps_g and acceptance rules. A failed fit is nonestimable (silent inside
		# resampling); ordinal::clmm is never run in its place.
		weighted_ordinal_glmm_fit = function(row_weights, estimate_only = FALSE){
			nonestimable = function(reason){
				private$cache_nonestimable_estimate(reason)
				list(beta = NA_real_, se = NA_real_)
			}
			X_all = if (ncol(as.matrix(private$get_X())) > 0) {
				as.matrix(private$glmm_predictors_df())
			} else {
				matrix(private$w, ncol = 1L, dimnames = list(NULL, "w"))
			}
			rows = kk_ordinal_weighted_refit_rows(private$y, X_all, kk_glmm_group_ids(private$m, private$n), row_weights)
			if (is.null(rows)) return(nonestimable("kk_glmm_weighted_too_few_levels"))
			if (isTRUE(edi_treatment_separated(rows$X, rows$y, 1L, "ordinal"))) return(nonestimable("kk_glmm_extreme_treatment_coefficient"))
			n_alpha = rows$K - 1L
			start = tryCatch({
				nore = fast_ordinal_regression_cpp(rows$X, as.numeric(rows$y) - 1L)
				alpha_direct = as.numeric(nore$alpha)
				alpha_par = numeric(n_alpha)
				if (n_alpha >= 1L) alpha_par[1L] = alpha_direct[1L]
				if (n_alpha >= 2L) {
					for (k in 2L:n_alpha) {
						diff_k = alpha_direct[k] - alpha_direct[k - 1L]
						alpha_par[k] = if (diff_k > 0) log(diff_k) else 0.0
					}
				}
				c(alpha_par, as.numeric(nore$b), -3.0)
			}, error = function(e) NULL)
			if (!is.null(start) && !all(is.finite(start))) start = NULL
			# v1.0.6-TODO-238: no matched pair -> the sigma_b = 0 fit, as in every other procedure (glmm_sigma_zero_args()).
			fit = tryCatch(
				do.call(fast_ordinal_glmm_cpp, private$glmm_sigma_zero_args(list(
					X          = rows$X,
					y          = rows$y,
					group_id   = rows$group_id,
					K          = rows$K,
					j_T        = 0L,
					smart_cold_start = private$smart_cold_start_default,
					estimate_only = estimate_only,
					warm_start_params = start,
					n_gh       = KK_ORDINAL_GLMM_N_GH,
					eps_g      = 1e-6,
					optimization_alg = private$optimization_alg,
					weights    = rows$weights
				))),
				error = function(e) NULL
			)
			beta_hat_T = if (is.null(fit)) NA_real_ else as.numeric(fit$b[1L])
			if (is.null(fit) || !isTRUE(fit$converged) || !isFALSE(fit$hit_iteration_cap) ||
				!is.finite(as.numeric(fit$gradient_norm)[1L]) || !is.finite(beta_hat_T) ||
				abs(beta_hat_T) > private$max_abs_reasonable_coef ||
				isTRUE(is.finite(fit$log_sigma) && fit$log_sigma >= 8.0 - 1e-4)) {
				return(nonestimable("kk_glmm_weighted_fit_failed"))
			}
			private$clear_nonestimable_state()
			ssq = as.numeric(fit$ssq_b_T)[1L]
			list(beta = beta_hat_T, se = if (!estimate_only && is.finite(ssq) && ssq > 0) sqrt(ssq) else NA_real_)
		},
		glmm_group_id = function(){
			group_id = private$m
			if (is.null(group_id)) group_id = rep(NA_integer_, private$n)
			group_id[is.na(group_id)] = 0L
			reservoir_idx = which(group_id == 0L)
			if (length(reservoir_idx) > 0L) {
				group_id[reservoir_idx] = max(group_id) + seq_along(reservoir_idx)
			}
			as.integer(group_id)
		},
		supports_likelihood_tests = function() TRUE,
		# v1.1.0-TODO-294 plan TODO-11: edi_wald(se = "CR0" / "CR0b" / "CR1") on KK designs, the cluster sandwich of the
		# cumulative-logit GLMM's marginal likelihood (ordinal_glmm_cluster_sandwich_parts_cpp(), plan TODO-22, the fit's
		# rule: KK_ORDINAL_GLMM_N_GH nodes, or the one-node sigma_b = 0 rule without pairs); params [K - 1 thresholds, beta, log sigma], log
		# sigma held at its estimate at its boundary (DECISION-v1.1.0-TODO-294am pending).
		# v1.1.0-TODO-25: `params` (default the class fit's) evaluates the parts at another fit, a null fit of the robust
		# score / LR (the spec's robust_cluster_parts()), so those tests and the Wald CR types share one layout.
		wald_cluster_parts = function(params = NULL){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			fit = private$cached_mod
			if (is.null(ctx) || is.null(fit)) return(edi_wald_cluster_parts(private, NULL))
			params = as.numeric(params %||% fit$params %||% ctx$start)
			j = as.integer(ctx$j_treat)
			if (length(params) != as.integer(ctx$K) - 1L + ncol(ctx$X) + 1L) return(edi_wald_cluster_parts(private, NULL))
			sp = tryCatch(ordinal_glmm_cluster_sandwich_parts_cpp(as.matrix(ctx$X), as.numeric(ctx$y), as.integer(ctx$group_id), params,
				as.integer(ctx$K), as.integer(ctx$n_gh %||% KK_ORDINAL_GLMM_N_GH), 8.0), error = function(e) NULL)
			edi_wald_random_effect_parts(private, sp, n_rows = length(ctx$y), j = j, estimate = params[j])
		},
		shared = function(estimate_only = FALSE){
			private$shared_rcpp(estimate_only)
		},
		shared_rcpp = function(estimate_only = FALSE){
			if (!prepare_kk_glmm_fit(private, estimate_only)) return(invisible(NULL))
			group_id = kk_glmm_group_ids(private$m, private$n)
			# X WITHOUT intercept (cutpoints serve as intercepts)
			if (ncol(as.matrix(private$get_X())) > 0){
				X_fit = as.matrix(private$glmm_predictors_df())  # [w, cov1, ...]
			} else {
				X_fit = matrix(private$w, ncol = 1L, dimnames = list(NULL, "w"))
			}
			# Convert y to 1-indexed integers
			y_levels = sort(unique(private$y))
			K = length(y_levels)
			y = as.integer(match(private$y, y_levels))
			n_alpha = K - 1L
			# Treatment is always the first column of X_fit (j_T = 0, 0-based)
			j_T = 0L
			if (isTRUE(edi_treatment_separated(X_fit, y, 1L, "ordinal"))) { # v1.0.7-TODO-287
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_glmm_extreme_treatment_coefficient")
				return(invisible(NULL))
			}
			
			start_len = n_alpha + ncol(X_fit) + 1L
			warm_start = private$get_fit_warm_start_for_length("params", start_len)
			if (isTRUE(private$kk_ordinal_no_pairs)) edi_warn_kk_ordinal_no_pairs_once(self, private)
			
			# Warm start from fixed-effects ordinal MLE to avoid divergence if no cache
			start = if (!is.null(warm_start)) warm_start else tryCatch({
				nore = fast_ordinal_regression_cpp(X_fit, as.numeric(y) - 1L)
				alpha_direct = as.numeric(nore$alpha)  # K-1 direct cutpoints
				beta_nore    = as.numeric(nore$b)      # p betas
				# Convert direct alphas to log-diff parameterization
				alpha_par = numeric(n_alpha)
				if (n_alpha >= 1L) alpha_par[1L] = alpha_direct[1L]
				if (n_alpha >= 2L) {
					for (k in 2L:n_alpha) {
						diff_k = alpha_direct[k] - alpha_direct[k - 1L]
						alpha_par[k] = if (diff_k > 0) log(diff_k) else 0.0
					}
				}
				c(alpha_par, beta_nore, -3.0)  # log_sigma = -3 (small random effect)
			}, error = function(e) NULL)
			
			fit = tryCatch(
				do.call(fast_ordinal_glmm_cpp, private$glmm_sigma_zero_args(list(
					X          = X_fit,
					y          = y,
					group_id   = as.integer(group_id),
					K          = K,
					j_T        = j_T,
					smart_cold_start = private$smart_cold_start_default,
					estimate_only = estimate_only,
					warm_start_params = start,
					n_gh       = KK_ORDINAL_GLMM_N_GH,
					eps_g      = 1e-6,
					warm_start_fisher_info = private$get_fit_warm_start_fisher(start_len),
					optimization_alg = private$optimization_alg
				))),
				error = function(e) NULL
			)
			private$cached_values$optimizer_diagnostics = if (is.null(fit)) NULL else list(
				converged = fit$converged %||% FALSE,
				num_iter = fit$num_iter %||% NA_integer_,
				hit_iteration_cap = fit$hit_iteration_cap %||% NA,
				gradient_norm = fit$gradient_norm %||% NA_real_,
				neg_loglik = fit$neg_loglik %||% NA_real_,
				log_sigma = fit$log_sigma %||% NA_real_,
				newton_polish_attempted = fit$newton_polish_attempted %||% FALSE,
				newton_polish_accepted = fit$newton_polish_accepted %||% FALSE,
				newton_polish_iterations = fit$newton_polish_iterations %||% 0L,
				variance_boundary_hit = fit$variance_boundary_hit %||% NA
			)
			if (is.null(fit) || !isTRUE(fit$converged) ||
				!isFALSE(fit$hit_iteration_cap) || !is.finite(as.numeric(fit$gradient_norm)[1L])) {
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_glmm_rcpp_failed")
				return(invisible(NULL))
			}
			# b is the beta vector (no cutpoints); treatment is at index j_T+1 (1-based R)
			beta_hat_T = as.numeric(fit$b[j_T + 1L])
			fit_params = as.numeric(c(fit$alpha, fit$b, fit$log_sigma))
			upper_variance_boundary = is.finite(fit$log_sigma) &&
				fit$log_sigma >= 8.0 - 1e-4
			if (any(!is.finite(fit_params)) || !is.finite(beta_hat_T) ||
				abs(beta_hat_T) > private$max_abs_reasonable_coef || upper_variance_boundary) {
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_glmm_rcpp_nonestimable")
				return(invisible(NULL))
			}
			private$cached_mod = fit
			full_params = fit_params
			private$set_fit_warm_start(full_params, "params", fisher = fit$fisher_information)

			private$cached_values$likelihood_test_context = list(
				X = X_fit,
				y = y,
				group_id = as.integer(group_id),
				K = K,
				j_treat = length(fit$alpha) + 1L,
				# v1.0.6-TODO-238: the one-node (sigma_b = 0) rule when the design formed no matched pair.
				n_gh = if (isTRUE(private$kk_ordinal_no_pairs)) 1L else KK_ORDINAL_GLMM_N_GH,
				start = full_params
			)
			private$cached_values$beta_hat_T = beta_hat_T
			private$cached_values$df   = Inf
			if (estimate_only) return(invisible(NULL))
			ssq = as.numeric(fit$ssq_b_T)[1L]
			if (!is.null(ssq) && is.finite(ssq) && ssq > 0) {
				private$cached_values$s_beta_hat_T = sqrt(ssq)
			} else {
				j_in_full = length(fit$alpha) + 1L
				hess = tryCatch(as.matrix(fit$fisher_information), error = function(e) NULL)
				se_fallback = NA_real_
				if (!is.null(hess) && is.matrix(hess) && nrow(hess) >= j_in_full) {
					vcov_hess = tryCatch(solve(hess), error = function(e) NULL)
					if (!is.null(vcov_hess) && is.finite(vcov_hess[j_in_full, j_in_full]) && vcov_hess[j_in_full, j_in_full] > 0) {
						se_fallback = sqrt(vcov_hess[j_in_full, j_in_full])
					}
				}
				private$cached_values$s_beta_hat_T = se_fallback
			}
			# A finite SE beyond the plausibility cap is a diverged fit (sigma_b and the coefficients running off together),
			# not a missing SE: refused.
			if (isTRUE(is.finite(private$cached_values$s_beta_hat_T) && private$cached_values$s_beta_hat_T > private$max_abs_reasonable_coef)) {
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_glmm_rcpp_variance_nonestimable")
				return(invisible(NULL))
			}
			if (!is.finite(private$cached_values$s_beta_hat_T) || private$cached_values$s_beta_hat_T <= 0) {
				# DECISION-v1.0.7-TODO-244 (M2): the fit is valid, only its model SE is missing, so the estimate stays and
				# Wald is unavailable, as in the KK CLMM classes.
				private$cache_nonestimable_se("kk_glmm_standard_error_unavailable")
				return(invisible(NULL))
			}
		},
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			X_fit = ctx$X
			y = as.integer(ctx$y)
			group_id = as.integer(ctx$group_id)
			K = as.integer(ctx$K)
			j_treat = as.integer(ctx$j_treat)
			n_gh = as.integer(ctx$n_gh %||% KK_ORDINAL_GLMM_N_GH)
			list(
				X = X_fit,
				y = y,
				group_id = group_id,
				K = K,
				j = j_treat,
				n_gh = n_gh,
				full_fit = private$cached_mod,
				fit_null = function(delta, start = NULL){
					run_fit = function(s){
						n_params = length(ctx$start)
						tryCatch(
							do.call(fast_ordinal_glmm_cpp, private$glmm_sigma_zero_args(list(
								X = X_fit,
								y = y,
								group_id = group_id,
								K = K,
								j_T = 0L,
								smart_cold_start = private$smart_cold_start_default,
								estimate_only = FALSE,
								n_gh = n_gh,
								max_abs_log_sigma = 8.0,
								maxit = 300L,
								eps_g = 1e-6,
								warm_start_params = s,
								warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
								optimization_alg = private$optimization_alg %||% "lbfgs",
								fixed_idx = j_treat,
								fixed_values = delta
							))),
							error = function(e) NULL
						)
					}
					warm_start = start %||% private$get_fit_warm_start_for_length("params", length(ctx$start)) %||% ctx$start
					fit = run_fit(warm_start)
					# If warm start caused failure, retry with the canonical default start
					if (is.null(fit) || !isTRUE(fit$converged)) {
						if (!identical(warm_start, ctx$start)) {
							fit2 = run_fit(ctx$start)
							if (!is.null(fit2) && isTRUE(fit2$converged)) fit = fit2
						}
					}
					fit_ok = !is.null(fit) && isTRUE(fit$converged) &&
						isFALSE(fit$hit_iteration_cap) &&
						all(is.finite(as.numeric(c(fit$alpha, fit$b, fit$log_sigma)))) &&
						is.finite(as.numeric(fit$neg_loglik)[1L]) &&
						is.finite(as.numeric(fit$gradient_norm)[1L]) &&
						is.finite(as.numeric(fit$b[1L])) &&
						abs(as.numeric(fit$b[1L])) <= private$max_abs_reasonable_coef &&
						as.numeric(fit$log_sigma)[1L] < 8.0 - 1e-4
					if (!fit_ok) return(NULL)
					if (!is.null(fit)) {
						fit$params = tryCatch(as.numeric(c(fit$alpha, fit$b, fit$log_sigma)), error = function(e) NULL)
					}
					fit
				},
				extract_start = function(fit){
					as.numeric(c(fit$alpha, fit$b, fit$log_sigma))
				},
				score = function(fit){
					as.numeric(fit$score)
				},
				# v1.1.0-TODO-25: per-cluster scores for the robust score / LR (edi_robust_cluster_pieces())
				robust_cluster_parts = function(fit) private$wald_cluster_parts(params = as.numeric(fit$params %||% c(fit$alpha, fit$b, fit$log_sigma))),
				observed_information = function(fit){
					as.matrix(fit$fisher_information %||% fit$information %||% fit$observed_information)
				},
				fisher_information = function(fit){
					as.matrix(fit$fisher_information %||% fit$information %||% fit$observed_information)
				},
				information = function(fit){
					as.matrix(fit$fisher_information %||% fit$information %||% fit$observed_information)
				},
				neg_loglik = function(fit){
					as.numeric(fit$neg_loglik %||% fit$neg_ll)
				}
			)
		},
		supports_lik_ratio_param_bootstrap = function() TRUE,
		simulate_under_lik_null = function(spec, delta, null_fit){
			params_null = as.numeric(c(null_fit$alpha, null_fit$b, null_fit$log_sigma))
			y = as.integer(spec$y)
			K = as.integer(spec$K)
			group_id = as.integer(spec$group_id)
			X_fit = spec$X
			j_treat = spec$j
			n = nrow(X_fit)
			G = max(group_id)
			n_alpha = K - 1L
			n_gh = as.integer(spec$n_gh %||% KK_ORDINAL_GLMM_N_GH)
			n_params = length(params_null)

			alpha_par = params_null[seq_len(n_alpha)]
			alpha_direct = numeric(n_alpha)
			alpha_direct[1L] = alpha_par[1L]
			if (n_alpha >= 2L) {
				for (k in seq(2L, n_alpha))
					alpha_direct[k] = alpha_direct[k - 1L] + exp(alpha_par[k])
			}
			betas = params_null[(n_alpha + 1L):(n_alpha + ncol(X_fit))]
			log_sigma = params_null[length(params_null)]
			sigma = exp(min(log_sigma, 8.0))
			if (!is.finite(sigma) || sigma <= 0) return(NULL)
			# v1.0.6-TODO-238: no matched pair -> the null model has no pair random effect (sigma_b = 0).
			if (isTRUE(private$kk_ordinal_no_pairs)) sigma = 0

			u = rnorm(G, 0, sigma)
			eta = as.numeric(X_fit %*% betas) + u[group_id]
			y_sim = integer(n)
			for (i in seq_len(n)) {
				cum_p = plogis(alpha_direct - eta[i])
				cat_p = pmax(c(cum_p[1L], diff(cum_p), 1 - cum_p[n_alpha]), 0)
				s = sum(cat_p)
				y_sim[i] = if (is.finite(s) && s > 0) sample.int(K, 1L, prob = cat_p / s) else 1L
			}
			if (length(unique(y_sim)) < K) return(NULL)

			warm_start = private$get_fit_warm_start_for_length("params", n_params) %||% params_null
			fit = tryCatch(
				do.call(fast_ordinal_glmm_cpp, private$glmm_sigma_zero_args(list(
					X = X_fit, y = y_sim, group_id = group_id, K = K,
					j_T = 0L,
					smart_cold_start = private$smart_cold_start_default,
					estimate_only = FALSE,
					n_gh = n_gh,
					warm_start_params = warm_start,
					warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
					optimization_alg = private$optimization_alg %||% "lbfgs"
				))),
				error = function(e) NULL
			)
			if (is.null(fit) || !isTRUE(fit$converged) || !isFALSE(fit$hit_iteration_cap) ||
				any(!is.finite(as.numeric(c(fit$alpha, fit$b, fit$log_sigma)))) ||
				!is.finite(as.numeric(fit$gradient_norm)[1L]) ||
				as.numeric(fit$log_sigma)[1L] >= 8.0 - 1e-4 ||
				abs(as.numeric(fit$b[1L])) > private$max_abs_reasonable_coef) return(NULL)
			full_fit_boot = list(
				alpha = fit$alpha, b = fit$b, log_sigma = fit$log_sigma,
				params = as.numeric(c(fit$alpha, fit$b, fit$log_sigma)),
				neg_loglik = as.numeric(fit$neg_loglik %||% fit$neg_ll)
			)
			if (!is.finite(full_fit_boot$neg_loglik)) return(NULL)

			list(
				full_fit = full_fit_boot,
				fit_null = function(d, start = NULL){
					ws = start %||% private$get_fit_warm_start_for_length("params", n_params) %||% params_null
					fit2 = tryCatch(
						do.call(fast_ordinal_glmm_cpp, private$glmm_sigma_zero_args(list(
							X = X_fit, y = y_sim, group_id = group_id, K = K,
							j_T = 0L,
							smart_cold_start = TRUE,
							estimate_only = FALSE,
							n_gh = n_gh,
							warm_start_params = ws,
							warm_start_fisher_info = private$get_fit_warm_start_fisher(n_params),
							optimization_alg = private$optimization_alg %||% "lbfgs",
							fixed_idx = j_treat, fixed_values = d
						))),
						error = function(e) NULL
					)
					if (is.null(fit2) || !isTRUE(fit2$converged) || !isFALSE(fit2$hit_iteration_cap) ||
						any(!is.finite(as.numeric(c(fit2$alpha, fit2$b, fit2$log_sigma)))) ||
						!is.finite(as.numeric(fit2$gradient_norm)[1L]) ||
						as.numeric(fit2$log_sigma)[1L] >= 8.0 - 1e-4 ||
						abs(as.numeric(fit2$b[1L])) > private$max_abs_reasonable_coef) return(NULL)
					list(
						alpha = fit2$alpha, b = fit2$b, log_sigma = fit2$log_sigma,
						params = as.numeric(c(fit2$alpha, fit2$b, fit2$log_sigma)),
						neg_loglik = as.numeric(fit2$neg_loglik %||% fit2$neg_ll)
					)
				},
				neg_loglik = function(fit) as.numeric(fit$neg_loglik)
			)
		},
		# Pinned from InferenceRand -- same flattened-super$ rationale as
		# every other KK GLMM migration this stretch.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# @description Wald confidence interval for \eqn{\beta_T} using the fitted
		#   model's standard error and degrees of freedom; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared
		#   \eqn{\hat\beta_T \pm t_{\alpha/2, df} \cdot \widehat{se}(\hat\beta_T)}
		#   (or z-based when \code{df = Inf}) contract. Fits the model first if not
		#   already cached.
		# @param alpha Two-sided miscoverage rate; the returned interval targets
		#   \code{1 - alpha} coverage.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Two-sided Wald test of \eqn{H_0: \beta_T = \code{delta}}
		#   against \eqn{H_1: \beta_T \ne \code{delta}}, using the fitted model's
		#   standard error and degrees of freedom; see
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared
		#   \eqn{t}/\eqn{z} test contract. Fits the model first if not already
		#   cached.
		# @param delta Treatment log-odds-ratio value under the null hypothesis.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		}
	),
	overrides = list(
		public = c(
			"compute_estimate",
			"compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
			"compute_rand_two_sided_pval_private",
			"get_supported_testing_types_private",
			"check_testing_type_private",
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
			"get_supported_testing_types_impl",
			"compute_treatment_estimate_during_randomization_inference",
			"get_standard_error",
			"get_degrees_of_freedom",
			"supports_likelihood_tests",
			"supports_lik_ratio_param_bootstrap",
			"supports_information_preference",
			"supports_observed_information",
			"get_supported_information_preferences_impl",
			"supports_bartlett_likelihood_ratio_approx",
			"get_bartlett_factor_approx",
			"get_likelihood_test_spec",
			"simulate_under_lik_null",
			"shared",
			"get_complexity_tier"
		)
	)
)
