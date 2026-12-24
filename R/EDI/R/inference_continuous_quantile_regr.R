# Private methods shared by InferenceContinQuantileRegr and
# InferencePropQuantileRegr (v1.0.7-TODO-54, code-duplication audit
# dup-a82df7b209aa). The classes differ only in the response scale
# (quantile_logit_response: the proportion class fits logit(y)) and the quantreg
# solvers (quantile_estimate_method for the estimate-only rq.fit() call,
# quantile_full_method for the variance-computing rq() fit, NA_character_ =
# quantreg's default). The weighted (bootstrap) rq() fit uses quantreg's default
# solver in both classes. Each class sets those three fields in its own private
# list.
QuantileRegrSharedPrivate = list(
	tau = 0.5,
	fit_warm_keep = integer(0),
	get_standard_error = function() edi_cached_value_after_shared_fit(private, "s_beta_hat_T"),
	get_degrees_of_freedom = function() edi_cached_value_after_shared_fit(private, "df"),
	supports_reusable_bootstrap_worker = function(){
		TRUE
	},
	create_bootstrap_worker_state = function(){
		private$create_design_backed_bootstrap_worker_state()
	},
	load_bootstrap_sample_into_worker = function(worker_state, indices){
		private$load_bootstrap_sample_into_design_backed_worker(worker_state, indices)
	},
	compute_bootstrap_worker_estimate = function(worker_state){
		private$compute_bootstrap_worker_estimate_via_compute_treatment_estimate(worker_state)
	},
	build_design_matrix = function(){
		private$create_design_matrix()
	},
	compute_fast_randomization_distr = function(y, permutations, delta, transform_responses, zero_one_logit_clamp = .Machine$double.eps){
		private$compute_fast_randomization_distr_via_reused_worker(y, permutations, delta, transform_responses, zero_one_logit_clamp = zero_one_logit_clamp)
	},
	set_failed_fit_cache = function(reason = "quantile_fit_failed"){
		private$cached_values$beta_hat_T = NA_real_
		private$cached_values$s_beta_hat_T = NA_real_
		private$cached_values$df = NA_real_
		# v1.0.7-TODO-181: kept so the public methods can say why they return NA.
		private$cached_values$quantile_failure_reason = reason
	},
	get_ci_fit_controls = function(){
		ctrl = private$randomization_mc_control
		list(
			warm_start = !is.null(ctrl) && isTRUE(ctrl$fit_warm_start_enable),
			reuse_factorizations = !is.null(ctrl) && isTRUE(ctrl$fit_reuse_factorizations)
		)
	},
	reduce_design_matrix_for_quantile = function(X_full, reuse_factorizations = FALSE){
		if (is.null(dim(X_full))) X_full = matrix(X_full, ncol = 2L)
		if (ncol(X_full) < 2L) return(list(X = NULL, j_treat = NA_integer_))
		if (reuse_factorizations && !is.null(private$fit_warm_keep) && length(private$fit_warm_keep) > 0L &&
			max(private$fit_warm_keep) <= ncol(X_full) && 2L %in% private$fit_warm_keep) {
			X_try = X_full[, private$fit_warm_keep, drop = FALSE]
			j_try = match(2L, private$fit_warm_keep)
			if (!is.na(j_try) && nrow(X_try) > ncol(X_try) && qr(X_try)$rank == ncol(X_try)) {
				return(list(X = X_try, j_treat = j_try))
			}
		}
		reduced = private$reduce_design_matrix_preserving_treatment_fixed_covariates(X_full)
		if (reuse_factorizations && !is.null(reduced$keep) && length(reduced$keep) > 0L && is.finite(reduced$j_treat)) {
			private$fit_warm_keep = reduced$keep
		}
		reduced
	},
	fit_quantile_model = function(X_fit, estimate_only = FALSE, row_weights = NULL){
		y_fit = private$quantile_fit_response()
		if (estimate_only) {
			fit = tryCatch(
				suppressWarnings(getFromNamespace("rq.fit", "quantreg")(x = X_fit, y = y_fit, tau = private$tau, method = private$quantile_estimate_method)),
				error = function(e) NULL
			)
			if (is.null(fit) || is.null(fit$coefficients)) return(NULL)
			coef_vec = as.numeric(fit$coefficients)
			if (length(coef_vec) != ncol(X_fit)) return(NULL)
			names(coef_vec) = colnames(X_fit)
			fit$coefficients = coef_vec
			return(fit)
		}
		dat = as.data.frame(X_fit)
		dat$y__ = y_fit
		# NA_character_ keeps quantreg's default solver (the continuous class).
		if (is.na(private$quantile_full_method)) {
			return(tryCatch(
				suppressWarnings(quantreg::rq(y__ ~ . - 1, tau = private$tau, data = dat, weights = row_weights)),
				error = function(e) NULL
			))
		}
		tryCatch(
			suppressWarnings(quantreg::rq(y__ ~ . - 1, tau = private$tau, data = dat, weights = row_weights, method = private$quantile_full_method)),
			error = function(e) NULL
		)
	},
	shared = function(estimate_only = FALSE){
		if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
		if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
		fit_controls = private$get_ci_fit_controls()
		X_full = private$build_design_matrix()
		reduced = private$reduce_design_matrix_for_quantile(X_full, reuse_factorizations = fit_controls$reuse_factorizations)
		X_fit = reduced$X
		j_treat = reduced$j_treat
		if (is.null(X_fit) || !is.finite(j_treat) || nrow(X_fit) <= ncol(X_fit)){
			private$set_failed_fit_cache(if (!is.null(X_fit) && is.finite(j_treat)) "quantile_design_no_residual_degrees_of_freedom" else "quantile_design_unusable")
			return(invisible(NULL))
		}
		if (is.null(colnames(X_fit)) || length(colnames(X_fit)) != ncol(X_fit)) {
			if (ncol(X_fit) == 1L && isTRUE(j_treat == 1L)) {
				colnames(X_fit) = "treatment"
			} else if (ncol(X_fit) == 1L) {
				colnames(X_fit) = "(Intercept)"
			} else {
				colnames(X_fit) = c("(Intercept)", "treatment", if (ncol(X_fit) > 2L) paste0("x", seq_len(ncol(X_fit) - 2L)) else NULL)[seq_len(ncol(X_fit))]
			}
		}
		coef_names = colnames(X_fit)
		fit = private$fit_quantile_model(X_fit, estimate_only = estimate_only)
		if (is.null(fit)){
			private$set_failed_fit_cache()
			return(invisible(NULL))
		}
		coef_vec = tryCatch(
			if (estimate_only) as.numeric(fit$coefficients) else as.numeric(stats::coef(fit)),
			error = function(e) NULL
		)
		if (!is.null(coef_vec) && length(coef_vec) == length(coef_names)){
			names(coef_vec) = coef_names
			private$cached_values$full_coefficients = coef_vec
			# v1.1.0-TODO-294 plan TODO-23: the fit the kernel sandwich pieces are taken at.
			.cache_quantile_sandwich_inputs(private, X_fit, private$quantile_fit_response(), coef_vec, j_treat)
		}
		beta = if (!is.null(coef_vec) && length(coef_vec) >= j_treat) as.numeric(coef_vec[j_treat]) else NA_real_
		private$cached_values$beta_hat_T = if (is.finite(beta)) beta else NA_real_
		if (estimate_only) return(invisible(NULL))
		# v1.0.7-TODO-86: the same nid-then-iid rule as .extract_se_from_rq_fit(),
		# with covariance = TRUE so the full coefficient covariance is cached for
		# get_summary(); one summary.rq() call per rule, as before.
		se = NA_real_
		private$cached_values$full_vcov = NULL
		for (se_type in c("nid", "iid")) {
			s_fit = tryCatch(suppressWarnings(summary(fit, se = se_type, covariance = TRUE)), error = function(e) NULL)
			ct = if (!is.null(s_fit)) s_fit$coefficients else NULL
			se_try = if (!is.null(ct) && "treatment" %in% rownames(ct)) as.numeric(ct["treatment", "Std. Error"]) else NA_real_
			if (is.finite(se_try) && se_try > 0 && se_try <= EDI_SEPARATION_THRESHOLD) {
				se = se_try
				V = s_fit$cov
				if (is.matrix(V) && all(dim(V) == length(coef_names))) {
					dimnames(V) = list(coef_names, coef_names)
					private$cached_values$full_vcov = V
				}
				break
			}
		}
		private$cached_values$s_beta_hat_T = if (is.finite(se) && se > 0) se else NA_real_
		private$cached_values$df = nrow(X_fit) - ncol(X_fit)
		if (!is.finite(private$cached_values$s_beta_hat_T)) private$cached_values$quantile_failure_reason = "quantile_sandwich_standard_error_unavailable"
	},
	quantile_fit_response = function(){
		if (isTRUE(private$quantile_logit_response)) logit(private$y) else private$y
	},
	# v1.1.0-TODO-294 plan TODO-12: edi_wald(se = "CR0" / "CR1") on a cluster design (clusters or KK pairs): the
	# Parente & Santos Silva (2016) cluster sandwich at the class's own quantile fit, its rows the design's subjects
	# (edi_quantile_wald_cluster_parts(), helper_matching.R). `density`: edi_wald(quantile_kernel = ,
	# quantile_bandwidth = ) of the call.
	wald_cluster_parts = function(density = NULL){
		edi_quantile_wald_cluster_parts(private, function() private$shared(estimate_only = FALSE), density = density)
	},
	compute_quantile_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
		row_weights = as.numeric(private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights))
		X_full = private$build_design_matrix()
		reduced = private$reduce_design_matrix_for_quantile(X_full, reuse_factorizations = FALSE)
		X_fit = reduced$X
		j_treat = reduced$j_treat
		if (is.null(X_fit) || !is.finite(j_treat) || nrow(X_fit) <= ncol(X_fit)){
			private$cached_values$beta_hat_T = NA_real_
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$df = NA_real_
			return(NA_real_)
		}
		fit = private$fit_quantile_model(X_fit, row_weights = row_weights)
		coef_vec = tryCatch(as.numeric(stats::coef(fit)), error = function(e) NULL)
		if (is.null(coef_vec) || length(coef_vec) < j_treat || !is.finite(coef_vec[j_treat])) {
			private$cached_values$beta_hat_T = NA_real_
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$df = NA_real_
			return(NA_real_)
		}
		private$cached_values$beta_hat_T = as.numeric(coef_vec[j_treat])
		private$cached_values$full_coefficients = stats::setNames(coef_vec, colnames(X_fit))
		.cache_quantile_sandwich_inputs(private, X_fit, private$quantile_fit_response(), coef_vec, j_treat, weights = row_weights)
		private$cached_values$full_vcov = NULL
		if (!estimate_only) {
			coef_name = if (!is.null(colnames(X_fit)) && length(colnames(X_fit)) >= j_treat) colnames(X_fit)[j_treat] else NA_character_
			se = if (!is.null(fit) && !is.na(coef_name)) .extract_se_from_rq_fit(fit, coef_name, X = X_fit, row_weights = row_weights) else NA_real_
			private$cached_values$s_beta_hat_T = if (is.finite(se) && se > 0) se else NA_real_
			private$cached_values$df = nrow(X_fit) - ncol(X_fit)
		} else {
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$df = NA_real_
		}
		private$cached_values$beta_hat_T
	}
)

#' Quantile Regression Inference for Continuous Responses
#'
#' Fits a linear quantile regression, \eqn{Q_\tau(Y_i \mid x_i) = x_i^\top\beta_\tau},
#' for a continuous response, estimating \eqn{\beta_\tau} by minimizing the
#' asymmetric ("pinball" / "check") loss
#' \deqn{\hat\beta_\tau = \operatorname*{arg\,min}_\beta \sum_{i=1}^n \rho_\tau(y_i -
#'   x_i^\top\beta), \qquad \rho_\tau(u) = u\left(\tau - \mathbb{1}[u < 0]\right),}
#' via \pkg{quantreg}'s simplex method (\code{quantreg::rq}/\code{rq.fit(...,
#' method = "br")}). The treatment coefficient is the estimated shift in the
#' \eqn{\tau}-th conditional quantile of the response attributable to treatment,
#' holding any other covariates in \code{model_formula} fixed; by default
#' \code{tau = 0.5}, so this is median regression (robust to outliers and
#' distributional skew relative to mean-based estimators, at the cost of losing
#' the mean-shift interpretation away from \eqn{\tau = 0.5}).
#'
#' Standard errors use \pkg{quantreg}'s Powell-style \code{"nid"} (non-i.i.d.,
#' kernel-based sparsity/local-density estimator) sandwich covariance when
#' available, with fallback to the simpler \code{"iid"} estimator if needed.
#' Inference (confidence intervals, p-values) is based on the resulting
#' asymptotic normal approximation, not an exact finite-sample distribution.
#'
#' This class requires the \pkg{quantreg} package, which is listed under
#' \code{Suggests} and is not installed automatically with \pkg{EDI}.
#' Install \pkg{quantreg} manually before use.
#'
#' @references Koenker, R., and Bassett, G. (1978). "Regression Quantiles."
#'   \emph{Econometrica}, 46(1), 33-50, \doi{10.2307/1913643}, for the
#'   check-loss quantile regression estimator; Koenker, R. (2005).
#'   \emph{Quantile Regression}, Cambridge University Press, for the
#'   Powell-style sandwich standard error estimators used here.
#'
#' @examples
#' if (requireNamespace("quantreg", quietly = TRUE)) {
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'continuous')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(rnorm(10))
#' inf = InferenceContinQuantileRegr$new(seq_des)
#' inf$compute_estimate()
#' }
#' }
#' @concept quantile regression
#' @concept median regression
#' @inheritSection InferenceContinOLS Blocking designs
#' @section Cluster-robust standard errors:
#' On a cluster design (a cluster-randomized design's clusters, or KK matched pairs with
#' reservoir subjects as singletons), \code{edi_wald(se = "CR0")} (\code{"CR0a"}),
#' \code{"CR0b"} and \code{"CR1"} give the cluster-robust quantile-regression sandwich of
#' Parente and Santos Silva (2016),
#' \deqn{\hat V = \hat A^{-1} \Big(\sum_g S_g S_g^\top\Big) \hat A^{-1}, \qquad
#'   S_g = \sum_{i \in g} x_i \left(\tau - 1\{r_i < 0\}\right), \qquad
#'   \hat A = \sum_i \hat f_i x_i x_i^\top,}{V = A^(-1) (sum_g S_g S_g') A^(-1),
#'   S_g = sum_{i in g} x_i (tau - 1{r_i < 0}), A = sum_i f_i x_i x_i',}
#' where the bread \eqn{\hat A^{-1}}{A^(-1)} is Powell's (1991) kernel estimate of the
#' density-weighted information at the fitted quantile, and a point the fit interpolates
#' (a residual within \eqn{\sqrt{\epsilon}}{sqrt(eps)} of zero) is scored \eqn{\tau}{tau}.
#' CR0 has no small-sample factor, CR0b multiplies it by \eqn{G/(G - 1)} and CR1 by
#' \eqn{G/(G - 1) \cdot (n - 1)/(n - p)}{G/(G - 1) (n - 1)/(n - p)}; the Wald test and interval
#' use t(G - 1) (\code{df = "clusters"}). On a cluster design \code{edi_wald()} with its
#' defaults is CR1 with t(G - 1); on a design without clusters it stays the class's own
#' \code{"nid"} SE described above. No HC type applies (quantile regression has its own
#' unit-level SE), and neither do CR2 / CR3 (no hat matrix).
#'
#' \strong{Kernel and bandwidth.} By default the density estimate
#' \eqn{\hat f_i}{f_i} uses the \strong{Gaussian kernel} with the \strong{Hall-Sheather
#' bandwidth}, as \code{quantreg::summary.rq(se = "ker")} (Koenker 2005): with every subject
#' its own cluster, CR0 then has \code{summary.rq(se = "ker")}'s bread. To use the
#' \strong{uniform kernel} \eqn{\hat f_i = 1\{|r_i| \le c\} / (2c)}{f_i = 1{|r_i| <= c} / (2c)}
#' of Powell (1991), Parente and Santos Silva (2016) and Stata's \code{qreg2} (Machado,
#' Parente and Santos Silva), pass \code{edi_wald(se = "CR1", quantile_kernel = "uniform")};
#' for the \strong{Bofinger bandwidth} pass \code{quantile_bandwidth = "bofinger"}, e.g.
#' \code{inf$compute_ci(procedure = edi_wald(se = "CR1", quantile_kernel = "uniform",
#' quantile_bandwidth = "bofinger"))}. The choice applies to that call only. The bandwidth
#' is \code{quantreg::bandwidth.rq()} at \code{alpha = 0.05} on the \eqn{\tau}{tau} scale,
#' converted to the residual scale with \eqn{\min(sd, IQR/1.34)}{min(sd, IQR/1.34)} of the
#' residuals. The two kernels agree asymptotically; in small samples the uniform one gives a
#' rougher bread. See \code{\link{edi_wald}}.
#'
#' References: Parente, P. M. D. C. and Santos Silva, J. M. C. (2016). Quantile regression
#' with clustered data. \emph{Journal of Econometric Methods}, 5(1), 1-15,
#' \doi{10.1515/jem-2014-0011} (the cluster sandwich and the uniform kernel; Stata
#' \code{qreg2}, Machado, Parente and Santos Silva). Koenker, R. (2005). \emph{Quantile
#' Regression}. Cambridge University Press, section 3.4 (the Gaussian kernel of
#' \code{quantreg::summary.rq(se = "ker")}). Powell, J. L. (1991). Estimation of monotonic
#' regression models under quantile restrictions. In W. Barnett, J. Powell and G. Tauchen
#' (eds.), \emph{Nonparametric and Semiparametric Methods in Econometrics and Statistics},
#' Cambridge University Press, 357-384 (the kernel bread).
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged). At \code{delta != 0} it tests the additive sharp null
#' \eqn{Y_i(1) = Y_i(0) + \delta}: the null fit is refit on the imputed control outcomes
#' \eqn{Y_i - \delta W_i}, which do not depend on the assignment either. Transformed
#' responses are refused.
#' Here \eqn{r_i} are the regression rank scores of the null quantile fit at
#' \code{tau} (Koenker's rank-score test): \eqn{\tau - 1\{Y_i < \hat q_0(x_i)\}} for
#' units off the fitted quantile and, for the units the fit passes through, the values
#' that make the scores orthogonal to the null design (the minimum-norm such values
#' when ties leave them undetermined).
#'
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization(statistic = "score"))}
#' inverts this test: the
#' \eqn{\delta} whose score p-value is at least \code{alpha}, all computed on one set of
#' \code{r} reference allocations shared by every \eqn{\delta} (all \code{r} draws at
#' every \eqn{\delta}; a \eqn{\delta} costs one null fit and a dot product per draw).
#' The rank scores are piecewise constant in \eqn{\delta} (one quantile fit per \eqn{\delta}),
#' so the p-value is a step function: each bound is searched outward from the estimate by
#' doubling steps and its step point bisected to \code{pval_epsilon} times a standard-error
#' guess, reporting the rejected end of the final bracket.
#' @eval rd_small_sample_section("InferenceContinQuantileRegr")
#' @export
InferenceContinQuantileRegr = define_inference_class(
	classname = "InferenceContinQuantileRegr",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		# No "Jackknife" (v1.0.7-TODO-156): the delete-1 jackknife is inconsistent for
		# sample quantiles (Efron 1982, ch. 3; Shao & Tu 1995), so it is not offered.
		# BCa still gets its acceleration from the NonparametricBootstrap jackknife.
		"Wald"
	),
	public = list(

		#' @description Initialize a quantile-regression inference object for a
		#'   completed design with a continuous, uncensored response. Requires the
		#'   \pkg{quantreg} package to be installed.
		#' @param des_obj A completed \code{Design} object with a continuous response.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param tau The quantile \eqn{\tau \in (0, 1)} to estimate (default 0.5, i.e. median regression).
		#' @param verbose Whether to print progress messages. Default \code{FALSE}.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, tau = 0.5,  verbose = FALSE){
			if (should_run_asserts()) {
				assert_open_unit_interval(tau, lower = .Machine$double.eps)
				assertFormula(model_formula, null.ok = TRUE)
			}
			if (should_run_asserts()) {
				if (!check_package_installed("quantreg")) {
					stop("Package 'quantreg' is required. Please install it with install.packages(\"quantreg\").")
				}
			}
			super$initialize(des_obj, model_formula = model_formula, verbose = verbose)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}

			
			private$tau = tau
		},
		#' @description Computes the treatment coefficient \eqn{\hat\beta_{T,\tau}}
		#'   from a check-loss quantile regression fit at quantile \code{tau} (see
		#'   class documentation for the full model). Rank-deficient covariate
		#'   columns are dropped before fitting (see
		#'   \code{private$reduce_design_matrix_for_quantile()}); returns \code{NA}
		#'   if the reduced design has no usable treatment column or too few
		#'   residual degrees of freedom.
		#' @param estimate_only If TRUE, skip variance component calculations.
		#' @return The treatment-effect point estimate, a numeric scalar on this class's estimand
		#'   scale (see the class description), or \code{NA_real_} when it cannot be estimated. The value is
		#'   cached on the object for the other inference methods.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			quantile_regr_estimate(private, estimate_only, self = self)
		},
		#' @description Recomputes the quantile-regression treatment estimate under
		#'   subject/block bootstrap weights (\code{quantreg::rq(..., weights =
		#'   row_weights)}), used by the Bayesian bootstrap and related
		#'   weighted-resampling machinery; see
		#'   \code{\link[EDI:InferenceBayesianBootstrap]{InferenceBayesianBootstrap}}.
		#'   Unlike \code{$compute_estimate()}, this always reduces the design
		#'   matrix from scratch (\code{reuse_factorizations = FALSE}) rather than
		#'   reusing a cached rank-reduction from a prior warm-started fit.
		#' @param subject_or_block_weights Bootstrap weights at the subject or block level.
		#' @param estimate_only If TRUE, skip variance calculations.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			private$compute_quantile_estimate_with_bootstrap_weights(subject_or_block_weights, estimate_only = estimate_only)
		}
	),
	# Shared with the other quantile class (QuantileRegrSharedPrivate,
	# v1.0.7-TODO-54); only the response scale and the quantreg solvers differ.
	private = c(QuantileRegrSharedPrivate, list(
		# Pinned, not a function literal: a `#'` block here would land on the next method's section.
		# @description Uses the shared randomization two-sided p-value contract; see
		#   \code{\link[EDI:InferenceRand]{InferenceRand}}.
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# @description Computes a \eqn{1-\alpha} level confidence interval for the
		#   quantile-regression treatment coefficient \eqn{\hat\beta_{T,\tau}},
		#   using \pkg{quantreg}'s Powell-style \code{"nid"} asymptotic standard
		#   error (falling back to \code{"iid"} if unavailable — see class
		#   documentation) and residual degrees of freedom \eqn{n - p}. See
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared
		#   asymptotic confidence-interval contract this delegates to.
		# @param alpha The confidence level in the computed confidence
		#   interval is 1 - \code{alpha}. The default is 0.05.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			quantile_regr_wald_ci(private, alpha, self = self)
		},
		# @description Computes a two-sided Wald p-value testing \eqn{H_0:
		#   \beta_{T,\tau} = \code{delta}}, from the same \pkg{quantreg} sandwich
		#   standard error and degrees of freedom used by
		#   \code{$compute_ci()}. See
		#   \code{\link[EDI:InferenceAsymp]{InferenceAsymp}} for the shared
		#   asymptotic two-sided p-value contract this delegates to.
		# @param delta The null difference to test against. Default is zero.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			quantile_regr_wald_pval(private, delta, self = self)
		},
		quantile_logit_response = FALSE,
		quantile_estimate_method = "br",
		quantile_full_method = NA_character_,
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-3): the score randomization hook read by
		# the shared compute_score_rand_pval(), on this class only (InferencePropQuantileRegr shares the private list
		# above and joins in the proportion step, plan TODO-7). Koenker's rank-score statistic: the null fit is the
		# quantile regression of y on 1 + X at the class's tau (treatment column dropped; quantreg, as the class's own
		# fit), r_i its regression rank scores tau - 1{y_i < q_null(x_i)}, with the units the fit interpolates
		# scored so that X_null' r = 0 (C++ quantile_null_rank_scores_cpp(); ties: DECISION-v1.1.0-TODO-300h).
		# Plan TODO-13: at delta != 0 one rq fit on y - delta w (DECISION-v1.1.0-TODO-300h); the rank scores are
		# piecewise constant in delta, so the score CI bisects the p-value's step points.
		rand_score_residuals = function(delta = 0) continuous_rand_score_cached(private, function(y)
			continuous_rand_score_quantile(continuous_rand_score_null_design(private$build_design_matrix()),
				y, private$tau), delta, response = private$quantile_fit_response())
	)),
	overrides = list(
		public = c(
			"compute_estimate", "compute_estimate_with_bootstrap_weights"
		),
		private = c(
			"compute_asymp_two_sided_pval_private",
			"compute_asymp_confidence_interval_private",
			"compute_rand_two_sided_pval_private",
			"get_standard_error", "get_degrees_of_freedom",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate",
			"compute_fast_randomization_distr",
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported"
		)
	),
	metadata = list(likelihood_tier = "none")
)

# `self` (v1.0.7-TODO-181): when given, an NA result warns with the recorded reason
# (every call, silent inside resampling) instead of being silent. Both quantile
# classes pass it (InferencePropQuantileRegr since v1.0.7-TODO-235).
quantile_regr_estimate = function(private, estimate_only, self = NULL) {
	private$shared(estimate_only = estimate_only)
	est = private$cached_values$beta_hat_T
	if (!is.null(self) && !isTRUE(estimate_only) && length(est) == 1L && !is.finite(est)) {
		return(quantile_regr_estimate_unavailable_na(self, private))
	}
	est
}

quantile_regr_wald_ci = function(private, alpha, self = NULL) {
	if (should_run_asserts()) {
		assert_open_unit_interval(alpha)
	}
	private$shared()
	# v1.0.7-TODO-235: checked first, so the warning names the quantile fit's reason.
	ci = if (is.null(self) || edi_wald_inputs_usable(private$cached_values$beta_hat_T, private$cached_values$s_beta_hat_T)) {
		private$compute_z_or_t_ci_from_s_and_df(alpha)
	} else NA_real_
	if (!is.null(self) && any(!is.finite(ci))) {
		return(edi_wald_unavailable_na(self, private, alpha = alpha, reason = quantile_regr_na_reason(private)))
	}
	ci
}

quantile_regr_wald_pval = function(private, delta, self = NULL) {
	if (should_run_asserts()) {
		assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
	}
	private$shared()
	pval = if (is.null(self) || edi_wald_inputs_usable(private$cached_values$beta_hat_T, private$cached_values$s_beta_hat_T)) {
		private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
	} else NA_real_
	if (!is.null(self) && !is.finite(pval)) {
		return(edi_wald_unavailable_na(self, private, reason = quantile_regr_na_reason(private)))
	}
	pval
}

quantile_regr_na_reason = function(private) {
	private$cached_values$quantile_failure_reason %||% edi_wald_se_na_reason(private)
}

quantile_regr_estimate_unavailable_na = function(self, private) {
	reason = quantile_regr_na_reason(private)
	detail = switch(reason,
		quantile_design_no_residual_degrees_of_freedom = paste0(
			"After collinear columns are dropped the quantile regression has at least as many columns as there are ",
			"subjects (n = ", length(private$y), "), so it is not fit. Use fewer covariates (model_formula)."),
		quantile_fit_failed = "quantreg::rq() did not return a fit for these data.",
		NULL)
	edi_estimate_unavailable_na(self, private, reason = reason, detail = detail)
}
