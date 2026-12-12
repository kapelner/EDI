#' GEE Inference for KK Designs with Proportion Response
#'
#' Fits a Generalized Estimating Equations model with a binomial (quasi-likelihood,
#' fractional-response) family and logit link, \eqn{\mathrm{logit}\,E[Y_i \mid x_i]
#' = x_i^\top\beta}, for proportion (continuous values in \verb{(0, 1)}) responses
#' under a KK matching-on-the-fly design — the same fractional-logit mean-model
#' idea as \code{\link[EDI:InferencePropFractionalLogit]{InferencePropFractionalLogit}},
#' extended to jointly account for matched-pair and reservoir clustering via GEE.
#' Each GEE cluster is either a matched pair (2 members) or a reservoir singleton
#' (1 member), with an \strong{exchangeable} working correlation structure — see
#' \code{$compute_estimate()}'s method-level documentation for the full fitting
#' contract (internal Rcpp solver vs. \pkg{geepack} fallback, hardening/retry
#' behavior). Inference is quasi-likelihood/estimating-equation based
#' (\code{likelihood_tier = "quasi"}): standard errors are GEE sandwich (robust)
#' standard errors, not model-likelihood-based.
#'
#' Under (quasi-)complete separation (fitted means numerically 0 or
#' 1) the logit GEE has no finite solution: the fitter stops at a huge estimate and
#' the sandwich standard error collapses with it. The standard error is then treated
#' as unavailable, so the asymptotic p-value and confidence interval are \code{NA}
#' (not a spurious \eqn{p \approx 0}), with one warning of class
#' \code{edi_logistic_separation_warning} per object (silent inside resampling).
#' The point estimate is returned unchanged. Use a randomization test
#' (\code{$compute_pval(procedure = edi_randomization())}) or fewer
#' covariates instead.
#'
#' @references Liang, K.-Y., and Zeger, S. L. (1986). "Longitudinal Data
#'   Analysis Using Generalized Linear Models." \emph{Biometrika}, 73(1),
#'   13-22, \doi{10.1093/biomet/73.1.13}, for the GEE estimating-equation
#'   framework and sandwich variance estimator used here.
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 10, response_type = 'proportion')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(runif(10))
#' inf = InferencePropKKGEE$new(seq_des)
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
#' Here \eqn{r_i = \mu_i(1 - \mu_i) [V_g^{-1}(y_g - \mu_g)]_i}, the treatment
#' component of the quasi-binomial GEE estimating function at the null GEE fit,
#' with the exchangeable working correlation estimated at that fit.
#' The null fit is computed in C++ (the package's own kernels, never
#' glmmTMB / geepack) and polished to a stationary point; when it is not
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
#' @eval rd_small_sample_section("InferencePropKKGEE")
#' @export
InferencePropKKGEE = define_inference_class(
	classname = "InferencePropKKGEE",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"Jackknife",
		"KKGEE"
	),
	public = list(
		#' @description Initialize KK proportion-response GEE inference, validate
		#'   the matched/reservoir design, and prepare the exchangeable-working-correlation
		#'   fractional-logit GEE fitting machinery used by
		#'   \code{\link[EDI:InferencePropKKGEE]{InferencePropKKGEE}}.
		#' @param des_obj A completed \code{Design} object with a proportion response.
		#' @param model_formula   Optional formula for covariate adjustment.
		#' @param verbose Whether to print progress messages.
		#' @param use_rcpp Whether to use the internal Rcpp GEE solver (\code{TRUE},
		#'   default) or \code{geepack::geeglm} (\code{FALSE}, requires
		#'   \pkg{geepack} to be installed). When the Rcpp solver does not
		#'   converge the estimate is \code{NA} (reason \code{"kk_gee_fit_failed"});
		#'   there is no \pkg{geepack} fallback.
		#' @param smart_cold_start_default Whether to use smart cold start values.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, use_rcpp = TRUE, verbose = FALSE, smart_cold_start_default = NULL){
			if (should_run_asserts() && !use_rcpp) {
				if (!check_package_installed("geepack")){
					stop("Package 'geepack' is required for ", class(self)[1], ". Please install it.")
				}
			}
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			private$init_kk_gee_shared(des_obj, use_rcpp = use_rcpp, model_formula = model_formula)
		}
	),
	private = kk_binomial_gee_private("proportion"),
	metadata = list(likelihood_tier = "quasi"),
	overrides = kk_binomial_gee_overrides
)
#' KK GLMM Inference for Proportion Responses
#'
#' Fits a combined conditional-logit-plus-random-intercept-GLMM likelihood for
#' proportion responses under a KK matching-on-the-fly design. Matched pairs
#' with a discordant pair-difference are handled by a conditional (fixed
#' pair-effect) logistic term, while concordant/reservoir subjects are handled
#' by a random-intercept logistic mixed model with intercept
#' \eqn{b_g \sim N(0, \sigma_b^2)} per matched-set/reservoir group \eqn{g};
#' both terms share the same treatment coefficient \eqn{\beta_T}, jointly
#' maximized by the internal \code{fast_clogit_plus_glmm_cpp} routine. This combines the
#' design-exact conditional-logit treatment of matched pairs (no nuisance
#' pair-intercept to estimate) with a GLMM's ability to still contribute
#' information from concordant pairs and reservoir subjects, which a pure
#' conditional-logit-on-discordant-pairs-only approach would discard.
#' \eqn{\exp(\hat\beta_T)} is the common treatment odds ratio.
#' \code{likelihood_tier = "full"}: likelihood-ratio, score, and Wald tests
#' are all available when the model converges. See
#' \code{\link[EDI:InferenceAbstractKKCondLogitGLMM]{InferenceAbstractKKCondLogitGLMM}}
#' for the shared model-fitting and caching contract used by this class's
#' incidence-response siblings
#' (\code{\link[EDI:InferenceIncidKKCondLogitGLMMIVWC]{InferenceIncidKKCondLogitGLMMIVWC}},
#' \code{\link[EDI:InferenceIncidKKCondLogitGLMMOneLik]{InferenceIncidKKCondLogitGLMMOneLik}}).
#'
#' @references Kapelner, A. and Krieger, A. M. (2014). "Matching on-the-fly:
#'   Sequential allocation with higher power and efficiency." \emph{Biometrics},
#'   70(2), 378-388, \doi{10.1111/biom.12148}, for the KK matching-on-the-fly
#'   design this class is built for; Breslow, N. E., and Clayton, D. G. (1993).
#'   "Approximate Inference in Generalized Linear Mixed Models." \emph{Journal
#'   of the American Statistical Association}, 88(421), 9-25,
#'   \doi{10.2307/2290687}, for the GLMM likelihood framework combined with the
#'   conditional-logit term here.
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 20, response_type = 'proportion')
#' for (i in 1:20) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(runif(20, 0.05, 0.95))
#' inf = InferencePropKKGLMM$new(seq_des)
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
#' Here the null fit is the class's joint likelihood with \eqn{\beta_T = 0}:
#' a pair with responses exactly 0 and 1 is a conditional-logit row (in a fixed
#' orientation, its units get \eqn{\pm(y_a - \hat p)}), every other unit a
#' logistic quasi-likelihood row with its group's random intercept; \eqn{r_i} is
#' the posterior mean of \eqn{y_i - \mathrm{expit}(\eta_i + b)} over that
#' intercept.
#' The null fit is computed in C++ (the package's own kernels, never
#' glmmTMB / geepack) and polished to a stationary point; when it is not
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
#' @eval rd_small_sample_section("InferencePropKKGLMM")
#' @export
InferencePropKKGLMM = R6::R6Class("InferencePropKKGLMM",
	lock_objects = FALSE,
	inherit = InferenceAbstractKKCondLogitGLMM,
	public = list(
		#' @description Initialize inference for the combined conditional-logit
		#'   (discordant matched pairs) plus random-intercept-GLMM (concordant
		#'   pairs/reservoir) proportion model; see
		#'   \code{\link[EDI:InferencePropKKGLMM]{InferencePropKKGLMM}} for the model
		#'   form. Does not fit the model; the fit is deferred to the first call to
		#'   \code{compute_estimate()} or a method that requires it.
		#' @param des_obj A completed \code{Design} object with a proportion response.
		#' @param model_formula Optional formula for covariate adjustment.
		#' @param max_abs_reasonable_coef Cap for reasonable coefficient estimates.
		#' @param max_abs_reasonable_treatment_coef Largest believable |treatment logit-scale effect|
		#'   (default 10). A fit whose treatment coefficient is larger is reported non-estimable
		#'   (\code{NA}, with one warning) instead of returning a diverged estimate.
		#' @param max_abs_log_sigma Cap for reasonable log random effect variance.
		#' @param verbose Whether to print progress messages.
		#' @param smart_cold_start_default   Whether to use smart cold start values.
		#' @param optimization_alg Character. Optimization algorithm (default "lbfgs").
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, max_abs_reasonable_coef = 1e4, max_abs_reasonable_treatment_coef = 10, max_abs_log_sigma = 8, verbose = FALSE, smart_cold_start_default = NULL, optimization_alg = NULL){
			super$initialize(des_obj, model_formula = model_formula, max_abs_reasonable_coef = max_abs_reasonable_coef, max_abs_reasonable_treatment_coef = max_abs_reasonable_treatment_coef, max_abs_log_sigma = max_abs_log_sigma, verbose = verbose, smart_cold_start_default = smart_cold_start_default, optimization_alg = optimization_alg)
		}
	),
	private = list(
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-9): the score randomization statistic's null
		# scores, the conditional-logit + random-intercept logistic likelihood with beta_T = 0 on the design's pairs
		# (kk_prop_glmm_rand_score_residuals()).
		rand_score_residuals = function() count_rand_score_cached(private, "kk_prop_glmm", function() kk_prop_glmm_rand_score_residuals(private)),
		combine_reservoir_into_glmm = function() TRUE,
		supports_likelihood_tests = function() TRUE,
		get_likelihood_test_spec = function(){
			private$shared(estimate_only = FALSE)
			ctx = private$cached_values$likelihood_test_context
			if (is.null(ctx) || is.null(private$cached_mod)) return(NULL)
			clogit_plus_glmm_likelihood_spec(private, ctx, include_d = TRUE)
		},
		supports_lik_ratio_param_bootstrap = function() TRUE,
		simulate_under_lik_null = function(spec, delta, null_fit){
			d = spec$d
			params_null = as.numeric(null_fit$params)
			p = ncol(d$X_conc)
			beta_null = params_null[seq_len(p)]
			log_sigma = params_null[p + 1L]
			sigma = exp(min(log_sigma, private$max_abs_log_sigma))
			if (!is.finite(sigma) || sigma < 0) return(NULL)
			j = spec$j
			n_params = length(params_null)

			y_disc_sim = if (d$has_discordant && nrow(d$X_disc) > 0) {
				eta_disc = as.numeric(d$X_disc %*% beta_null)
				as.numeric(rbinom(length(eta_disc), 1L, plogis(eta_disc)))
			} else {
				d$y_disc
			}

			y_conc_sim = if (d$has_concordant && nrow(d$X_conc) > 0) {
				G = max(d$group_conc)
				u = rnorm(G, 0, sigma)
				eta_conc = as.numeric(d$X_conc %*% beta_null) + u[d$group_conc]
				as.numeric(rbinom(length(eta_conc), 1L, plogis(eta_conc)))
			} else {
				d$y_conc
			}

			d_sim = utils::modifyList(d, list(y_disc = y_disc_sim, y_conc = y_conc_sim))

			full_res = tryCatch(
				fast_clogit_plus_glmm_cpp(
					X_disc_r = d_sim$X_disc, y_disc_r = d_sim$y_disc,
					X_conc_r = d_sim$X_conc, y_conc_r = d_sim$y_conc,
					group_conc_r = d_sim$group_conc,
					has_discordant = d_sim$has_discordant,
					has_concordant = d_sim$has_concordant,
					warm_start_params = params_null,
					max_abs_log_sigma = private$max_abs_log_sigma,
					optimization_alg = private$optimization_alg
				),
				error = function(e) NULL
			)
			if (is.null(full_res) || !isTRUE(full_res$converged)) return(NULL)
			full_fit_boot = list(params = as.numeric(full_res$params), neg_loglik = as.numeric(full_res$neg_loglik %||% full_res$neg_ll))
			if (!is.finite(full_fit_boot$neg_loglik)) return(NULL)

			list(
				full_fit = full_fit_boot,
				fit_null = function(d2, start = NULL){
					res = tryCatch(
						fast_clogit_plus_glmm_cpp(
							X_disc_r = d_sim$X_disc, y_disc_r = d_sim$y_disc,
							X_conc_r = d_sim$X_conc, y_conc_r = d_sim$y_conc,
							group_conc_r = d_sim$group_conc,
							has_discordant = d_sim$has_discordant,
							has_concordant = d_sim$has_concordant,
							warm_start_params = start %||% full_fit_boot$params,
							max_abs_log_sigma = private$max_abs_log_sigma,
							fixed_idx = j, fixed_values = d2,
							optimization_alg = private$optimization_alg
						),
						error = function(e) NULL
					)
					if (is.null(res) || !isTRUE(res$converged)) return(NULL)
					list(params = as.numeric(res$params), neg_loglik = as.numeric(res$neg_loglik %||% res$neg_ll))
				},
				neg_loglik = function(fit) as.numeric(fit$neg_loglik)
			)
		}
	)
)
