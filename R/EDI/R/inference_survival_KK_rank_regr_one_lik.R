#' KK induced-smoothed Gehan rank-regression (one estimating equation) component source
#'
#' Source list for the KK survival rank-regression component that fits one induced-smoothed
#' Gehan estimating equation over every subject, matched pairs as clusters.
#'
#' @keywords internal
SurvivalKKRankRegrOneLikSource = list(
	public = list(
		#' @description Initialize the KK induced-smoothed Gehan rank-regression inference object.
		#' @param des_obj A completed KK or binary-match design with a survival response.
		#' @param model_formula Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used.
		#' @param verbose Whether to print progress messages.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL, verbose = FALSE){
			super$initialize(des_obj = des_obj, verbose = verbose, model_formula = model_formula)
			private$init_kk_passthrough(des_obj)
		},
		#' @description Returns the treatment coefficient of the rank-regression AFT fit (log time
		#'   ratio scale).
		#' @param estimate_only If TRUE, skip the sandwich variance.
		#' @template return-compute-estimate
		compute_estimate = function(estimate_only = FALSE){
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		#' @description Recomputes the treatment estimate under Bayesian-bootstrap weights: the same
		#'   smoothed Gehan equation with the draw's weights as case weights.
		#' @param subject_or_block_weights Bootstrap weights at the subject or block level.
		#' @param estimate_only If TRUE, cache only the weighted point estimate; otherwise also the
		#'   weighted fit's pair-cluster sandwich standard error.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			if (weights_are_effectively_constant(row_weights)) {
				beta_hat_T = as.numeric(self$compute_estimate(estimate_only = estimate_only))[1L]
				if (is.finite(beta_hat_T)) return(beta_hat_T)
			}
			private$cached_values$beta_hat_T = NA_real_
			private$cached_values$s_beta_hat_T = NA_real_
			if (!private$treatment_arms_have_events(row_weights)) {
				private$cache_nonestimable_estimate("kk_rank_regr_onelik_treatment_arm_no_events")
				return(NA_real_)
			}
			fit = private$fit_rank_regr_onelik(private$rank_regr_design(), weights = row_weights,
				estimate_only = estimate_only, cluster_ids = private$get_cluster_ids())
			if (is.null(fit)) return(NA_real_)
			private$cached_values$beta_hat_T = fit$beta_T
			if (!estimate_only) private$cached_values$s_beta_hat_T = fit$se_T
			fit$beta_T
		}
	),
	private = list(
		max_abs_reasonable_coef = 1e4,
		compute_basic_match_data = function() private$compute_basic_kk_match_data_impl(),
		# Wald only: an estimating equation, not a likelihood, so there is nothing for a likelihood-ratio,
		# score or gradient test to be taken against. The KK passthrough mixin's
		# get_supported_testing_types_impl() reads this.
		supports_likelihood_tests = function() FALSE,
		treatment_arms_have_events = function(row_weights = NULL){
			w = as.numeric(private$w)
			dead = as.numeric(private$dead)
			keep = is.finite(w) & is.finite(dead)
			if (!is.null(row_weights)) {
				row_weights = as.numeric(row_weights)
				if (length(row_weights) != length(w)) return(FALSE)
				keep = keep & is.finite(row_weights) & row_weights > 0
			}
			arms = sort(unique(w[keep]))
			length(arms) == 2L && all(vapply(arms, function(arm) any(keep & w == arm & dead > 0), logical(1L)))
		},
		# Matched-pair members share a cluster id; reservoir subjects are singleton clusters (the
		# same ids InferenceSurvivalKKWeibullMarginal clusters on).
		get_cluster_ids = function(){
			des_priv = private$des_obj_priv_int
			m_vec_int = as.integer(private$m %||% rep(NA_integer_, private$n))
			m_vec_int[is.na(m_vec_int)] = 0L
			des_m_int = as.integer(des_priv$m %||% rep(NA_integer_, private$n))
			des_m_int[is.na(des_m_int)] = 0L
			if (!is.null(des_priv$cluster_id) && identical(m_vec_int, des_m_int)) return(des_priv$cluster_id)
			if (!is.null(private$cached_values$cluster_id) &&
				identical(m_vec_int, private$cached_values$cluster_id_m_vec)) {
				return(private$cached_values$cluster_id)
			}
			cluster_id = des_priv$compute_matching_cluster_ids(m_vec_int)
			private$cached_values$cluster_id = cluster_id
			private$cached_values$cluster_id_m_vec = m_vec_int
			cluster_id
		},
		# Treatment plus the covariates the hardened walk kept (all of them before the first fit).
		rank_regr_design = function(){
			X_cov = private$get_X()
			if (!is.null(private$best_X_colnames)) {
				cols = intersect(private$best_X_colnames, colnames(X_cov))
				X_cov = if (length(cols)) as.matrix(X_cov[, cols, drop = FALSE]) else NULL
			}
			if (is.null(X_cov) || ncol(as.matrix(X_cov)) == 0L) {
				matrix(as.numeric(private$w), ncol = 1L, dimnames = list(NULL, "treatment"))
			} else {
				cbind(treatment = as.numeric(private$w), as.matrix(X_cov))
			}
		},
		rank_regr_num_threads = function(){
			if (!is.null(private$active_resampling_operation)) return(1L)
			as.integer(private$n_cpp_threads(private$n))
		},
		# One smoothed Gehan fit over every subject (edi_gehan_aft_fit(), the native kernel
		# fast_gehan_aft_regression_cpp()); NULL when the fit fails or is unusable.
		fit_rank_regr_onelik = function(X_fit, weights = NULL, estimate_only = FALSE, cluster_ids = private$get_cluster_ids()){
			j_treat = match("treatment", colnames(X_fit))
			if (is.na(j_treat)) return(NULL)
			fit = edi_gehan_aft_fit(
				y = private$y, dead = private$dead, X = X_fit, j_treat = j_treat,
				weights = weights, cluster = cluster_ids, estimate_only = estimate_only,
				warm_start = private$get_fit_warm_start_for_length("beta", ncol(X_fit)),
				num_threads = private$rank_regr_num_threads(),
				max_abs_coef = private$max_abs_reasonable_coef
			)
			if (is.null(fit)) return(NULL)
			if (is.null(weights)) private$set_fit_warm_start(fit$b, "beta")
			fit
		},
		shared = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			private$clear_nonestimable_state()
			if (sum(private$dead) == 0L) {
				private$cache_nonestimable_estimate("kk_rank_regr_onelik_no_events")
				return(invisible(NULL))
			}
			if (!private$treatment_arms_have_events()) {
				private$cache_nonestimable_estimate("kk_rank_regr_onelik_treatment_arm_no_events")
				return(invisible(NULL))
			}
			X_cov = private$get_X()
			X_full = if (is.null(X_cov) || ncol(as.matrix(X_cov)) == 0L) {
				matrix(as.numeric(private$w), ncol = 1L, dimnames = list(NULL, "treatment"))
			} else {
				cbind(treatment = as.numeric(private$w), as.matrix(X_cov))
			}
			# The clusters enter the estimate too, not only the sandwich: the smoothing bandwidth is
			# ||x_i - x_j|| / sqrt(G) with G the number of clusters (as in aftsrr(id = )).
			cluster_ids = private$get_cluster_ids()
			# The Gehan equations have no intercept (it cancels in x_i - x_j), so the QR walk adds a
			# constant column to its rank check: a covariate that is constant, or a set that sums to a
			# constant, is dropped rather than left to make the Jacobian singular.
			attempt = private$fit_with_hardened_qr_column_dropping(
				X_full = X_full,
				required_cols = 1L,
				implicit_intercept = TRUE,
				fit_fun = function(X_fit) {
					private$fit_rank_regr_onelik(X_fit, estimate_only = estimate_only, cluster_ids = cluster_ids)
				},
				fit_ok = function(mod, X_fit, keep) {
					if (is.null(mod) || !is.finite(mod$beta_T)) return(FALSE)
					if (estimate_only) return(TRUE)
					is.finite(mod$se_T) && mod$se_T > 0
				}
			)
			fit = attempt$fit
			if (is.null(fit) || !isTRUE(attempt$fit_accepted %||% TRUE)) {
				edi_cache_nonestimable_estimate_and_warn(self, private, "kk_rank_regr_onelik_fit_failed")
				return(invisible(NULL))
			}
			private$best_X_colnames = setdiff(colnames(attempt$X), "treatment")
			private$cached_mod = fit$fit
			private$cached_values$beta_hat_T = fit$beta_T
			if (!estimate_only) {
				private$cached_values$s_beta_hat_T = fit$se_T
				private$cached_values$df = Inf
			}
			invisible(NULL)
		},
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			se = private$cached_values$s_beta_hat_T
			if (is.null(se) || length(se) == 0L) return(NA_real_)
			se
		},
		get_degrees_of_freedom = function() Inf,
		# Point estimate under a re-randomized private$w, reusing the covariate columns the
		# observed-data fit kept; warm-started from the last fit.
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			if (is.null(private$best_X_colnames)) private$shared(estimate_only = TRUE)
			if (is.null(private$best_X_colnames)) return(self$compute_estimate(estimate_only = estimate_only))
			fit = private$fit_rank_regr_onelik(private$rank_regr_design(), estimate_only = TRUE,
				cluster_ids = private$get_cluster_ids())
			if (is.null(fit)) return(NA_real_)
			fit$beta_T
		},
		# @description Computes the Wald confidence interval from the pair-cluster sandwich SE.
		# @param alpha The significance level. Default 0.05.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Computes the two-sided Wald p-value from the pair-cluster sandwich SE.
		# @param delta Null treatment effect value. Default 0.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			private$shared(estimate_only = FALSE)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		}
	)
)

#' Induced-Smoothed Gehan Rank Regression for KK Matched-Pair Survival Designs
#'
#' Fits the semiparametric accelerated failure time (AFT) model
#' \eqn{\log T_i = \beta_T W_i + x_i^\top \beta + \varepsilon_i}, with the error distribution left
#' unspecified, by one induced-smoothed Gehan rank estimating equation over every subject of a KK
#' matching-on-the-fly or binary-match design: the matched pairs and the reservoir enter the same
#' equation, and the pairs enter its variance as clusters. The estimate \eqn{\hat\beta_T} is a log
#' time ratio (\eqn{e^{\hat\beta_T}} multiplies survival times).
#'
#' @details
#' \strong{Estimating equation.} With residuals \eqn{e_i = \log y_i - x_i^\top\beta} (\eqn{x_i}
#' holds the treatment and the covariates, no intercept) the estimate solves
#' \deqn{U(\beta) = \sum_i \sum_{j \neq i} \delta_i (x_i - x_j)\,
#'   \Phi\!\left(\frac{e_j - e_i}{r_{ij}}\right) = 0, \qquad
#'   r_{ij} = \|x_i - x_j\| / \sqrt{G},}
#' the Gehan rank estimating function smoothed by a normal kernel (Brown and Wang 2007), with
#' \eqn{G} the number of clusters (pairs plus reservoir subjects). This is the default estimator of
#' \code{aftgee::aftsrr()} (Chiou, Kang and Yan 2014) with the pairs as its cluster \code{id}.
#' \eqn{U} is the gradient of a convex smoothed Gehan loss, which a damped Newton method minimizes
#' in native code with the analytic Jacobian, so the fit has no spurious roots.
#'
#' \strong{Standard error.} The closed-form sandwich \eqn{A^{-1} B A^{-1}}: \eqn{A} is the Jacobian
#' of \eqn{U} at the estimate and \eqn{B = \sum_c s_c s_c^\top}, where \eqn{s_c} sums the
#' U-statistic influence contributions of the subjects of cluster \eqn{c} (Jin, Lin, Wei and Ying
#' 2003). It needs no resampling and draws no random numbers. \code{aftsrr()}'s induced-smoothing
#' multiplier bootstrap (\code{se = "ISMB"}) is a simulation estimate of the same quantity.
#'
#' \strong{Testing.} Wald is the only asymptotic test (an estimating equation has no likelihood for a
#' likelihood-ratio, score or gradient test). Randomization tests and CIs (the log time ratio is the AFT shift the
#' randomization CI inverts), the nonparametric, randomization and Bayesian bootstraps (the
#' Bayesian bootstrap refits the equation with the draw's weights as case weights) and the
#' jackknife are available.
#'
#' \strong{Randomization test.} The default statistic (\code{edi_randomization(statistic = "auto")}) is the score
#' statistic; see the section below. \code{statistic = "estimate"} refits the rank regression at every redraw, which
#' costs one \eqn{O(n^2)} fit per draw.
#'
#' \strong{Covariates.} Under \code{harden = TRUE} the treatment column is always kept and
#' collinear covariates are dropped (a constant covariate included, since the equation has no
#' intercept); if even the treatment-only fit fails, the estimate is reported as not estimable.
#'
#' @references
#' Brown, B. M. and Wang, Y.-G. (2007). Induced smoothing for rank regression with censored
#' survival times. \emph{Statistics in Medicine}, 26(4), 828-836. \doi{10.1002/sim.2576}.
#'
#' Jin, Z., Lin, D. Y., Wei, L. J. and Ying, Z. (2003). Rank-based inference for the accelerated
#' failure time model. \emph{Biometrika}, 90(2), 341-353. \doi{10.1093/biomet/90.2.341}.
#'
#' Chiou, S. H., Kang, S. and Yan, J. (2014). Fast accelerated failure time modeling for
#' case-cohort data. \emph{Statistics and Computing}, 24(4), 559-568.
#' \doi{10.1007/s11222-013-9388-2}.
#'
#' @seealso \code{\link[EDI:InferenceSurvivalKKRankRegrIVWC]{InferenceSurvivalKKRankRegrIVWC}}
#'   for the inverse-variance-weighted combination of separate pair and reservoir fits, and
#'   \code{\link[EDI:InferenceSurvivalKKWeibullMarginal]{InferenceSurvivalKKWeibullMarginal}}
#'   for the parametric (Weibull) AFT analogue.
#'
#' @examples
#' \donttest{
#' set.seed(1)
#' des = DesignSeqOneByOneKK14$new(n = 30, response_type = 'survival')
#' for (i in 1:30) {
#'   des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
#' }
#' des$add_all_subject_responses(rexp(30))
#' inf = InferenceSurvivalKKRankRegrOneLik$new(des)
#' inf$compute_estimate()
#' # randomization test and interval: the score statistic by default, the refit on request
#' inf$compute_pval(procedure = edi_randomization(r = 199))
#' inf$compute_pval(procedure = edi_randomization(r = 19, statistic = "estimate"))
#' }
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization())} uses the statistic \eqn{T(w) = \sum_i w_i r_i},
#' the treatment component of the class's estimating function \eqn{U} at \eqn{\beta_T = 0} with its sign
#' changed. The covariate coefficients are fitted once, by the same smoothed Gehan equation without the
#' treatment column, on every unit. With \eqn{e_i} the log-time residuals of that fit,
#' \deqn{r_i = \sum_{j \neq i} \{\delta_j \Phi_{ji} - \delta_i \Phi_{ij}\}, \qquad
#'   \Phi_{ij} = \Phi\!\left(\sqrt{G}\,\frac{e_j - e_i}{\sqrt{1 + \|x_i - x_j\|^2}}\right).}
#' Only units in opposite arms contribute to \eqn{T}, and their treatment values differ by 1, so the 1 under the root
#' reproduces the bandwidth \eqn{r_{ij}} of the full equation without using the assignment. Tied residuals get
#' \eqn{\Phi = 1/2}, as in the fit. Without covariates the \eqn{r_i} are smoothed Gehan scores, which tend to the
#' ordinary Gehan (generalized Wilcoxon) scores as \eqn{G} grows. A large \eqn{T} means longer times under treatment,
#' the sign of \eqn{\hat\beta_T}, which one-sided tests use.
#'
#' The null fit does not depend on the assignment, so it serves every redraw and each redraw is a dot product; the test
#' is exact under the sharp null of no effect (on the times and on the censoring). If the null fit fails, the p-value is
#' \code{NA} (reason \code{rand_score_null_fit_unavailable}). At \code{delta != 0} it tests the log-time sharp null
#' \eqn{Y_i(1) = Y_i(0) e^{\delta}}, the one the refit statistic's interval inverts: event and censoring times are
#' shifted alike (the censoring indicators unchanged), and the null fit is refit on the imputed control times
#' \eqn{Y_i e^{-\delta W_i}}, which do not depend on the assignment either. Transformed responses are refused.
#'
#' On KK21stepwise with the default \code{condition_on_ws_for_rand_tests = TRUE} the test is approximate, as the refit
#' statistic is. On a KK21 replay design (\code{condition_on_ws_for_rand_tests = FALSE}) it is exact at \code{delta = 0}:
#' KK21's pairs never depend on the assignment, so the observed pairs serve every replayed assignment (the replays' own
#' pairings are ignored); there \code{delta != 0} and the interval use the refit statistic, and an explicit
#' \code{statistic = "score"} is refused. KK21stepwise replay designs, whose pairs depend on the assignment, use the refit
#' statistic for every call.
#'
#' \strong{Score CI.} \code{compute_ci(procedure = edi_randomization())} inverts this test on one set of \code{r}
#' reference allocations shared by every \eqn{\delta} (a \eqn{\delta} costs one null fit and a dot product per draw).
#' The scores are not linear in \eqn{\delta}, so each bound is searched: outward from the estimate by doubling steps,
#' then bisection to \code{pval_epsilon} times a standard-error guess, reporting the rejected end of the final bracket.
#' @export
InferenceSurvivalKKRankRegrOneLik = define_inference_class(
	classname = "InferenceSurvivalKKRankRegrOneLik",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald",
		"SurvivalKKRankRegrOneLik"
	),
	public = list(
	),
	private = list(
		# Pinned from InferenceRand (same reason as InferenceSurvivalKKWeibullMarginal's factory call).
		compute_rand_two_sided_pval_private = InferenceRand$private_methods$compute_rand_two_sided_pval_private,
		# v1.1.0-TODO-342: the score randomization hook read by the shared compute_score_rand_pval() and the score CI;
		# with it edi_randomization(statistic = "auto") resolves to "score" (edi_unified_score_statistic_by_default()).
		# The smoothed Gehan equation without the treatment column on the w-free covariates; r_i = minus unit i's
		# coefficient in the treatment component of the class's estimating function at beta_T = 0.
		rand_score_residuals = function(delta = 0) rand_score_at_delta(self, private, "kk_gehan", function() gehan_rand_score_residuals(private), delta)
	),
	metadata = list(likelihood_tier = "none"),
	overrides = list(
		public = c(
			"compute_estimate_with_bootstrap_weights",
			"compute_estimate",
			"initialize"
		),
		private = c(
			"compute_rand_two_sided_pval_private",
			"approximate_bootstrap_distribution_beta_hat_T_private",
			"compute_asymp_confidence_interval_private",
			"compute_asymp_two_sided_pval_private",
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
			"compute_basic_match_data",
			"supports_likelihood_tests",
			"shared"
		)
	)
)

# v1.1.0-TODO-342: the per-unit scores of InferenceSurvivalKKRankRegrOneLik's score randomization statistic, one native
# call (src/rand_score_gehan.cpp has the derivation: bandwidth, ties, sign). Null design: every covariate of the class
# that is independent given an intercept, w never present, on the class's own scale (unlike the Cox / Weibull helpers it
# is not standardized: the smoothing bandwidth is a distance between covariate rows, so rescaling them would give another
# estimator than the class's). Clusters: the design's pairs, as in the class's fit; they enter through G only. Zero times
# are moved as edi_gehan_aft_fit() moves them. NULL (null fit unavailable) without events or when the fit is not usable.
gehan_rand_score_residuals = function(private, detail = FALSE) {
	y = as.numeric(private$y)
	dead = as.numeric(private$dead)
	X = count_rand_score_null_design(private, count_rand_score_covariates(private))[, -1L, drop = FALSE]
	if (sum(dead > 0.5) < 1L || NROW(X) != length(y)) return(NULL)
	if (any(y == 0)) {
		if (!any(y > 0)) return(NULL)
		y[y == 0] = min(min(y[y > 0]) / 2, 1e-5)
	}
	cluster = as.integer(private$get_cluster_ids())
	out = gehan_null_unit_scores_cpp(y, dead, X, cluster = cluster, num_threads = private$rank_regr_num_threads())
	if (!detail) return(if (isTRUE(out$accepted)) as.numeric(out$unit_scores) else NULL)
	c(out, list(X = X, y = y, dead = dead, cluster = cluster))
}
