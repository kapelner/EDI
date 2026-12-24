# Interim class (documentation demoted to plain comments): only consumed via
# inference_component_source_parts() below; the composed class is documented on the
# final define_inference_class() assignment.
# @inheritSection InferenceContinOLS Blocking designs
InferenceOrdinalPropOddsRegr = R6::R6Class("InferenceOrdinalPropOddsRegr",
	lock_objects = FALSE,
	inherit = InferenceAsympLikStdModCache,
	public = list(
		# @description Initialize a proportional-odds inference object for a
		#   completed design with an ordinal, uncensored response.
		# @param des_obj A completed \code{Design} object with an ordinal response.
		# @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#   the formula from the design object is used and its pre-computed design matrix is
		#   reused. If a formula is provided, a new design matrix is constructed from the
		#   design's imputed covariates.
		# @param verbose Whether to print progress messages.
		# @param smart_cold_start_default Whether to use smart cold start values by default.
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE, smart_cold_start_default = NULL){
			ordinal_cumlink_initialize(super, private, des_obj, model_formula, verbose, smart_cold_start_default)
		}
		,
		# @description Recomputes the proportional-odds treatment estimate under
		#   subject/block bootstrap weights (via
		#   \code{\link{fast_ordinal_regression_weighted_cpp}}), used by the
		#   Bayesian bootstrap and related weighted-resampling machinery; see
		#   \code{\link[EDI:InferenceBayesianBootstrap]{InferenceBayesianBootstrap}}.
		#   When \code{estimate_only = FALSE}, also wires through the already-
		#   computed weighted variance (fixed 2026-09-07 -- see below).
		# @param subject_or_block_weights Bootstrap weights at the subject or block level.
		# @param estimate_only If TRUE, skip variance calculations.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			X_fit = private$build_design_matrix()
			# v1.0.7-TODO-186: refit on the columns the full fit kept, as the other cumulative-link classes do. A
			# covariate set collinear with the cutpoints made every weighted fit singular (no draw, or identical draws).
			if (!is.null(private$best_X_colnames)) {
				X_fit = X_fit[, c("treatment", intersect(private$best_X_colnames, colnames(X_fit))), drop = FALSE]
			}
			n_params = ncol(X_fit) + length(sort(unique(private$y))) - 1L
			ws_args = private$get_backend_warm_start_args(n_params)
			res = tryCatch(
				ordinal_fit_scaled(fast_ordinal_regression_weighted_cpp,
					X = X_fit,
					y = as.numeric(private$y),
					weights = as.numeric(row_weights),
					warm_start_params = ws_args$start_params,
					warm_start_fisher_info = ws_args$warm_start_fisher_info,
					smart_cold_start = private$smart_cold_start_default
				),
				error = function(e) NULL
			)
			# Two bugs fixed 2026-09-07:
			# (1) build_design_matrix() puts `treatment` in column 1, so `res$b`
			#     (length == ncol(X_fit), the K-1 alpha cutpoints are returned
			#     separately -- see fast_ordinal_regression.cpp's
			#     .set("b", params.tail(p))) has the treatment coefficient at
			#     b[1], NOT b[length(b)]; the two only coincide when there are
			#     no extra covariates (p == 1). With covariates present, this
			#     silently returned a DIFFERENT covariate's coefficient as
			#     beta_hat_T.
			# (2) The weighted fit's `ssq_b_j` (already the variance of that
			#     same b[1] treatment coefficient -- see
			#     fast_ordinal_regression.cpp's ssq_b_j = vcov_full(n_alpha,
			#     n_alpha), the first beta block entry) was discarded and
			#     always replaced with NA, starving the Bayesian-bootstrap
			#     studentized/BCa variants of a per-replicate SE.
			if (is.null(res) || length(res$b) < 1L || !is.finite(res$b[1L])){
				private$cached_values$beta_hat_T = NA_real_
				private$cached_values$s_beta_hat_T = NA_real_
				private$cached_values$df = NA_real_
				return(NA_real_)
			}
			if (!is.null(res$converged) && !isTRUE(res$converged)) {
				private$cached_values$beta_hat_T = NA_real_
				private$cached_values$s_beta_hat_T = NA_real_
				private$cached_values$df = NA_real_
				return(NA_real_)
			}
			private$set_fit_warm_start(res$params, "params", fisher = res$observed_information)
			private$cached_values$beta_hat_T = as.numeric(res$b[1L])
			ssq = res$ssq_b_j
			private$cached_values$s_beta_hat_T = if (!estimate_only && !is.null(ssq) && is.finite(ssq) && ssq > 0) sqrt(ssq) else NA_real_
			private$cached_values$df = NA_real_
			private$cached_values$beta_hat_T
		}
	),
	private = list(
		best_X_colnames = NULL,
		get_complexity_tier = function() "heavy",
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-6): the score randomization hook read by
		# the shared compute_score_rand_pval(). Null fit: the cumulative-logit model on the w-free covariates (the
		# kernel's fit polished in C++); r_i = d log P(Y_i = y_i) / d eta_i in the reported direction
		# (ordinal_null_unit_scores_cpp("cumulative")).
		rand_score_residuals = function() ordinal_rand_score_cached(private, "cumulative|logit",
			function() ordinal_rand_score_cumulative(private, "logit")),
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			ordinal_cumlink_rand_estimate(self, private, estimate_only, fast_ordinal_regression_cpp,
				warm_start_args = private$get_backend_warm_start_args)
		},
		supports_reusable_bootstrap_worker = function(){
			TRUE
		},
		supports_lik_ratio_param_bootstrap = function(){
			TRUE
		},
		supports_likelihood_tests = function(){
			TRUE
		},
		# Expected (Fisher) information from ordinal_cumlink_expected_information(),
		# as in the probit / cauchit / cloglog siblings (v1.0.6-TODO-142); "fisher" is offered
		# because the registry's provenance says so (v1.1.0-TODO-313, no override).
		simulate_under_lik_null = function(spec, delta, null_fit){
			ordinal_cumlink_simulate_under_lik_null(private, spec, null_fit, fast_ordinal_regression_cpp, stats::plogis)
		},
		get_likelihood_test_spec = function(){
			ordinal_cumlink_likelihood_test_spec(private, fast_ordinal_regression_cpp,
				score_fn = get_ordinal_regression_score_cpp,
				hessian_fn = get_ordinal_regression_hessian_cpp, link = "logit",
				sandwich_parts_fn = get_ordinal_regression_sandwich_parts_cpp)
		},
		generate_mod = function(estimate_only = FALSE){
			# v1.0.7-TODO-145: with fewer than 2 observed categories there are no
			# cutpoints to fit and the kernel reported a treatment estimate of 0.
			# NULL here makes the shared model cache return NA, flag
			# "ordinal_single_category" and warn once.
			if (length(unique(stats::na.omit(private$y))) < 2L) {
				private$cached_values$generate_mod_nonestimable_reason = "ordinal_single_category"
				private$cached_values$likelihood_test_context = NULL
				return(NULL)
			}
			ordinal_cumlink_generate_mod(self, private, estimate_only, function(X_fit){
				n_params = ncol(X_fit) + length(sort(unique(private$y))) - 1L
				ws_args = private$get_backend_warm_start_args(n_params)
				if (estimate_only) {
					ws_fisher = ws_args$warm_start_fisher_info
					res = tryCatch(
						ordinal_fit_scaled(fast_ordinal_regression_cpp,
							X_fit, private$y,
							warm_start_params = ws_args$start_params,
							warm_start_fisher_info = ws_fisher,
							smart_cold_start = private$smart_cold_start_default,
							estimate_only = TRUE
						),
						error = function(e) NULL
					)
					list(b = res$b, ssq_b_j = NA_real_, params = res$params, observed_information = ws_fisher)
				} else {
					res = tryCatch(
						ordinal_fit_scaled(fast_ordinal_regression_with_var_cpp,
							X_fit, private$y,
							warm_start_params = ws_args$start_params,
							warm_start_fisher_info = ws_args$warm_start_fisher_info,
							smart_cold_start = private$smart_cold_start_default
						),
						error = function(e) NULL
					)
					# TODO-107: an explicitly unconverged fit is not reported as the
					# MLE; retry cold on centered/scaled covariates (maps back exactly).
					if (!is.null(res) && !is.null(res$converged) && !isTRUE(res$converged)) {
						res = ordinal_po_refit_centered_scaled(X_fit, private$y, private$smart_cold_start_default)
					}
					list(converged = res$converged, b = res$b, ssq_b_j = res$ssq_b_j, params = res$params, neg_loglik = res$neg_loglik, observed_information = res$observed_information)
				}
			}, require_convergence = TRUE, cast_context = TRUE)
		},
		build_design_matrix = function(){
			ordinal_cumlink_design_matrix(private)
		}
	)
)

OrdinalProportionalOddsLikelihoodSource = inference_component_source_parts(InferenceOrdinalPropOddsRegr)

#' Proportional Odds Regression Inference for Ordinal Responses
#'
#' Fits a proportional-odds (cumulative-logit) regression, via
#' \code{\link{fast_ordinal_regression_with_var_cpp}} (see that page for the
#' full model), for ordinal responses using the treatment indicator and,
#' optionally, all recorded covariates as predictors. This is a full-likelihood
#' class (\code{likelihood_tier = "full"}) supporting score, gradient, and
#' likelihood-ratio tests, plus parametric likelihood-ratio bootstrap
#' calibration, in addition to Wald and resampling-based inference.
#'
#' @references McCullagh, P. (1980). "Regression Models for Ordinal Data."
#'   \emph{Journal of the Royal Statistical Society, Series B}, 42(2),
#'   109-127, \doi{10.1111/j.2517-6161.1980.tb01109.x}, for the
#'   proportional-odds cumulative-logit model fit here.
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneBernoulli$new(n = 10, response_type = 'ordinal')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(sample(1:4, 10, replace = TRUE))
#' inf = InferenceOrdinalPropOddsRegr$new(seq_des)
#' inf$compute_estimate()
#' }
#' \donttest{
#' inf$set_seed(1)
#' inf$compute_pval(delta = 0, procedure = edi_param_bootstrap(B = 9))
#' }
#' @concept proportional odds
#' @concept ordinal logistic regression
#' @concept cumulative logit model
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged); p-values at \code{delta = 0} only, so
#' \code{delta != 0} and transformed responses are refused.
#' Here the null fit is the cumulative-logit model on the covariates (the kernel's fit,
#' polished by Newton steps to a stationary point), and \eqn{r_i = (f(z_{i,y_i-1}) -
#' f(z_{i,y_i})) / \hat P(Y_i = y_i)} with \eqn{z_{ik} = \hat\alpha_k - x_i^\top\hat\gamma}
#' and \eqn{f} the link density (the derivative of unit \eqn{i}'s log-likelihood in
#' its linear predictor).
#' @eval rd_small_sample_section("InferenceOrdinalPropOddsRegr")
#' @export
InferenceOrdinalPropOddsRegr = define_ordinal_cumulative_likelihood_class(
	"InferenceOrdinalPropOddsRegr", "OrdinalProportionalOddsLikelihood", "get_complexity_tier"
)


#' @R6method InferenceOrdinalPropOddsRegr$supports_rand_pval_for_incidence
#' @template rand-supports-pval-incidence
NULL

#' @R6method InferenceOrdinalPropOddsRegr$compute_estimate_with_bootstrap_weights
#' @description Recomputes the proportional-odds treatment estimate under
#'   subject/block resampling weights, used by the nonparametric- and
#'   Bayesian-bootstrap machinery; see
#'   \code{\link[EDI:InferenceBayesianBootstrap]{InferenceBayesianBootstrap}}.
#'   Unlike the surrogate fits of the other ordinal link classes, this refits the
#'   full weighted proportional-odds likelihood (\code{fast_ordinal_regression_weighted_cpp()}),
#'   copying each subject's weight onto that subject's rows and warm-starting from
#'   the previous fit. The treatment coefficient is the first slope coefficient.
#'   When \code{estimate_only = FALSE} the weighted standard error of that
#'   coefficient is also stored; if the fit fails or does not converge the
#'   estimate is \code{NA}.
#' @param subject_or_block_weights Numeric vector of resampling weights at the
#'   subject or block level (expanded to one weight per row internally).
#' @param estimate_only If \code{TRUE}, skip the standard error and compute only the
#'   weighted point estimate.
#' @return The weighted treatment coefficient, or \code{NA_real_} on failure.
NULL

#' @R6method InferenceOrdinalPropOddsRegr$initialize
#' @description Initialize a proportional-odds inference object for a completed design
#'   with an ordinal, uncensored response. Does not fit the model; the fit is
#'   deferred to the first call that needs it (for example \code{compute_estimate()}).
#' @param des_obj A completed \code{Design} object with an ordinal response.
#' @param model_formula Optional formula for covariate adjustment. If \code{NULL}
#'   (default), the formula from the design object is used and its pre-computed
#'   design matrix is reused. If a formula is provided, a new design matrix is
#'   constructed from the design's imputed covariates.
#' @param verbose Whether to print progress messages. Default \code{FALSE}.
#' @param smart_cold_start_default Whether to use smart cold start values by default
#'   for the likelihood fit. \code{NULL} (default) consults the global cold-start
#'   dispatch policy.
#' @return A new \code{InferenceOrdinalPropOddsRegr} object.
NULL

# TODO-107: the C++ ordinal solver's convergence test is not scale-aware, so on
# uncentred covariates (e.g. mean 100) it stops early while still reporting
# converged = TRUE, with a treatment coefficient off by up to ~0.7. These
# helpers centre and scale every non-treatment column (all but column 1) before
# calling any of fast_ordinal_regression_{,with_var_,weighted_}cpp and map the
# fit back to the ORIGINAL parameterization exactly. Parameters are
# theta = (alpha, beta) under eta_k = alpha_k - x'beta; with X_s = (X - m) / sc the scaled parameters are
# alpha_s = alpha - sum(beta m), beta_s = beta * sc, i.e. theta_s = M theta.
# The treatment column is untouched (m = 0, sc = 1) so its coefficient, SE and
# neg_loglik are identical. Warm starts given in the original parameterization
# are mapped forward (theta_s = M theta, I_s = M^-T I M^-1). When every column
# is already well scaled (|mean| <= sd and sd in [0.25, 4]) the data are passed
# through untouched, so well-scaled inputs keep bit-identical behaviour.
ordinal_center_scale_plan = function(X, force = FALSE){
	p = ncol(X)
	if (p < 2L) return(NULL)
	Xc = X[, -1L, drop = FALSE]
	m = colMeans(Xc)
	sc = apply(Xc, 2L, edi_sd)
	bad = !is.finite(sc) | sc < 1e-12
	if (!force && all(is.finite(m)) && all(bad | (abs(m) <= sc & sc >= 0.25 & sc <= 4))) return(NULL)
	m[!is.finite(m)] = 0
	sc[bad] = 1
	list(m = c(0, m), sc = c(1, sc), sgn = -1)
}

ordinal_center_scale_M = function(plan, n_par, p){
	n_alpha = n_par - p
	M = diag(n_par)
	M[seq_len(n_alpha), n_alpha + seq_len(p)] = plan$sgn * matrix(plan$m, n_alpha, p, byrow = TRUE)
	M[cbind(n_alpha + seq_len(p), n_alpha + seq_len(p))] = plan$sc
	M
}

# `linpred_sign` is the sign of x'beta in the solver's linear predictor
# (-1: eta_k = alpha_k - x'beta, the logit/cauchit/probit solvers; +1: the
# cloglog solver, eta_k = alpha_k + x'beta).
# `warm_arg` is the NAME of the solver's full-parameter warm-start argument
# ("warm_start_params" for the cumulative/adjacent-category solvers,
# "warm_start_beta" for the continuation-ratio solvers, where it also holds the
# FULL c(alpha, beta) vector). The adjacent-category logit solver uses
# linpred_sign = -1 (log p~_k = sum_{j>=k}(alpha_j - x'beta)); the
# continuation-ratio solvers use linpred_sign = +1 (logit P(continue past j) =
# alpha_j + x'beta).
# DECISION-v1.0.7-TODO-148b: the ordinal classes honour set_optimization_alg().
# ordinal_fit_scaled() takes the algorithm from its `optimization_alg` argument
# or, when that is not given, from the calling inference object's
# private$optimization_alg (the R6 method's enclosing environments are searched,
# never past the package namespace, so a helper called from outside a class uses
# the kernel default).
ordinal_caller_optimization_alg = function(env){
	top = topenv(env)
	e = env
	while (!identical(e, top) && !identical(e, emptyenv())) {
		if (exists("private", envir = e, inherits = FALSE)) {
			p = get("private", envir = e, inherits = FALSE)
			if (is.environment(p) && exists("optimization_alg", envir = p, inherits = FALSE)) {
				alg = get("optimization_alg", envir = p, inherits = FALSE)
				if (is.character(alg) && length(alg) == 1L && !is.na(alg)) return(alg)
			}
			return(NULL)
		}
		e = parent.env(e)
	}
	NULL
}

# DECISION-v1.1.0-TODO-325: the calling object's convergence_tol (its set_convergence_tol() value, else the
# package-wide policy), found the way ordinal_caller_optimization_alg() finds the optimizer; NULL (the kernels'
# default, 1e-6) when no inference object is on the call stack.
ordinal_caller_convergence_tol = function(env){
	top = topenv(env)
	e = env
	while (!identical(e, top) && !identical(e, emptyenv())) {
		if (exists("private", envir = e, inherits = FALSE)) {
			p = get("private", envir = e, inherits = FALSE)
			if (is.environment(p) && exists("convergence_tol", envir = p, inherits = FALSE)) {
				return(get("convergence_tol", envir = p, inherits = FALSE) %||% edi_convergence_tol_policy())
			}
			return(NULL)
		}
		e = parent.env(e)
	}
	NULL
}

# v1.0.7-TODO-148 / DECISION-v1.0.7-TODO-148a (e): at the kernels' default relative tolerance (1e-6) L-BFGS
# stopped 1e-5 to 1e-3 short of the MLE (cauchit worst, against ordinal::clm). Ordinal L-BFGS fits now run at
# tol = 1e-14 with up to 5000 iterations (unless the caller sets tol / maxit): on 80 well-scaled fits that ended
# within 3.7e-7 of the Newton-Raphson MLE in at most 20 iterations. Only the chosen algorithm runs.
ORDINAL_LBFGS_TOL = 1e-14
ORDINAL_LBFGS_MAXIT = 5000L

# Runs one ordinal fit with the chosen algorithm. A Newton-Raphson fit that errors, does not converge or returns
# non-finite parameters (it is less robust than L-BFGS from a cold start) is redone with L-BFGS, so choosing
# Newton-Raphson never turns a fit that L-BFGS can do into an NA.
ordinal_fit_run = function(fit_fun, args, warm_arg){
	alg = args$optimization_alg
	is_nr = !is.null(alg) && identical(.normalize_optimizer_algorithm(alg, allow_irls = FALSE, default = "lbfgs"), "newton_raphson")
	takes = names(formals(fit_fun))
	lbfgs_args = function(a) {
		a$optimization_alg = if (is.null(alg)) NULL else "lbfgs"
		# Every fit_fun used here takes tol / maxit (the cauchit, cloglog and probit *_with_var_cpp kernels gained
		# them for this); the check keeps a caller-supplied kernel without them working.
		if ("tol" %in% takes && is.null(a$tol)) a$tol = ORDINAL_LBFGS_TOL
		if ("maxit" %in% takes && is.null(a$maxit)) a$maxit = ORDINAL_LBFGS_MAXIT
		a
	}
	if (!is_nr) return(do.call(fit_fun, lbfgs_args(args)))
	res = tryCatch(do.call(fit_fun, args), error = function(e) NULL)
	if (is.list(res) && isTRUE(res$converged) && !is.null(res$params) && all(is.finite(res$params))) return(res)
	do.call(fit_fun, lbfgs_args(args))
}

# Calls `fit_fun` (one of the fast ordinal C++ solvers) on centred/scaled
# covariates and returns its result in the original parameterization.
ordinal_fit_scaled = function(fit_fun, X, y, warm_start_params = NULL, warm_start_fisher_info = NULL,
		fixed_idx = NULL, fixed_values = NULL, force = FALSE, linpred_sign = -1,
		warm_arg = "warm_start_params", optimization_alg = ordinal_caller_optimization_alg(parent.frame()),
		convergence_tol = ordinal_caller_convergence_tol(parent.frame()), ...){
	p = ncol(X)
	# DECISION-v1.1.0-TODO-325: passed only when it differs from the kernels' default (see edi_call_kernel_ct()) and
	# the kernel takes it.
	ct_arg = if (is.null(convergence_tol) || identical(as.numeric(convergence_tol), 1e-6) ||
		!("convergence_tol" %in% names(formals(fit_fun)))) list() else list(convergence_tol = convergence_tol)
	plan = ordinal_center_scale_plan(X, force = force)
	if (!is.null(plan)) plan$sgn = linpred_sign
	# a fixed non-treatment parameter would need its own value mapped; only the
	# treatment coefficient (index n_alpha + 1) is ever fixed, which is unchanged
	if (!is.null(plan) && length(fixed_idx) > 0L) {
		n_alpha_guess = length(unique(y)) - 1L
		if (any(fixed_idx != n_alpha_guess + 1L)) plan = NULL
	}
	if (is.null(plan)) {
		args = c(list(X, y, warm_start_fisher_info = warm_start_fisher_info,
			fixed_idx = fixed_idx, fixed_values = fixed_values, ...), ct_arg)
		args[warm_arg] = list(warm_start_params)
		if (!is.null(optimization_alg)) args$optimization_alg = optimization_alg
		return(ordinal_fit_run(fit_fun, args, warm_arg))
	}
	X_s = sweep(sweep(X, 2L, plan$m, "-"), 2L, plan$sc, "/")
	ws = NULL
	wf = NULL
	if (!is.null(warm_start_params) && length(warm_start_params) >= p + 1L) {
		n_par = length(warm_start_params)
		M0 = ordinal_center_scale_M(plan, n_par, p)
		ws = as.numeric(M0 %*% as.numeric(warm_start_params))
		if (!is.null(warm_start_fisher_info) && all(dim(warm_start_fisher_info) == n_par)) {
			Mi = solve(M0)
			wf = crossprod(Mi, warm_start_fisher_info %*% Mi)
		}
	}
	args = c(list(X_s, y, warm_start_fisher_info = wf,
		fixed_idx = fixed_idx, fixed_values = fixed_values, ...), ct_arg)
	args[warm_arg] = list(ws)
	if (!is.null(optimization_alg)) args$optimization_alg = optimization_alg
	res = ordinal_fit_run(fit_fun, args, warm_arg)
	if (is.null(res) || is.null(res$params)) return(res)
	n_par = length(res$params)
	n_alpha = n_par - p
	M = ordinal_center_scale_M(plan, n_par, p)
	res$params = as.numeric(solve(M, as.numeric(res$params)))
	res$b = res$params[n_alpha + seq_len(p)]
	if (n_alpha > 0L) res$alpha = res$params[seq_len(n_alpha)]
	# continuation-ratio solvers also return the full vector as beta_full and
	# the augmented design (whose covariate columns were the scaled ones)
	if (!is.null(res$beta_full)) res$beta_full = res$params
	if (is.matrix(res$X_aug) && ncol(res$X_aug) == n_par) {
		jj = n_alpha + seq_len(p)
		res$X_aug[, jj] = sweep(sweep(res$X_aug[, jj, drop = FALSE], 2L, plan$sc, "*"), 2L, plan$m, "+")
	}
	Mi = NULL
	for (nm in c("fisher_information", "observed_information", "information")) {
		A = res[[nm]]
		if (is.matrix(A) && all(dim(A) == n_par)) res[[nm]] = crossprod(M, A %*% M)
	}
	V = res$vcov
	if (is.matrix(V) && all(dim(V) == n_par)) {
		Mi = solve(M)
		res$vcov = Mi %*% V %*% t(Mi)
	}
	res
}

# Cold refit of the unweighted proportional-odds model on centered and
# scaled covariate columns (all but column 1 = treatment), with the fit
# mapped back to the original parameterization. The treatment coefficient and
# SE are unaffected by rescaling the other columns.
ordinal_po_refit_centered_scaled = function(X_fit, y, smart_cold_start){
	if (ncol(X_fit) < 2L) return(NULL)
	tryCatch(
		ordinal_fit_scaled(fast_ordinal_regression_with_var_cpp, X_fit, y, force = TRUE, smart_cold_start = smart_cold_start),
		error = function(e) NULL
	)
}
