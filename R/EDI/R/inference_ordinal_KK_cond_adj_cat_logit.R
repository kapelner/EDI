#' Adjacent Category Logit Inference for KK Matching-on-the-fly Designs
#'
#' Fits a conditional (stratified) adjacent-category logit model for ordinal
#' responses under a KK matching-on-the-fly design:
#' \deqn{\log\frac{\Pr(Y_i = j+1 \mid Y_i \in \{j, j+1\})}{\Pr(Y_i = j \mid Y_i
#' \in \{j, j+1\})} = \alpha_j + \beta_T W_i + X_i^\top \gamma,} for adjacent
#' category comparisons \eqn{j = 1, \dots, K-1}, with cut-specific intercepts
#' \eqn{\alpha_j} and a treatment coefficient \eqn{\beta_T} constrained equal
#' across all cuts (the parallel/proportional adjacent-category assumption).
#' \eqn{\exp(\hat\beta_T)} is the common adjacent-category odds ratio. Fitting
#' proceeds by \code{\link{expand_adjacent_category_data_cpp}}'s stacked-binary
#' expansion (each subject contributes a 0/1 row per adjacent cut they border,
#' stratified by matched pair) followed by conditional logistic regression on
#' the expanded data — the matched-pair identity becomes the conditioning
#' stratum, so the pair's shared nuisance intercept is conditioned out exactly
#' as in a single binary conditional-logit KK model, and reservoir (unmatched)
#' subjects each form their own singleton stratum. \code{likelihood_tier =
#' "partial"} (a conditional/partial likelihood, matched-set effects are
#' profiled out rather than estimated); \code{supports_likelihood_tests()} is
#' hard \code{FALSE} — only Wald inference is exposed, not likelihood-ratio,
#' score, or gradient tests. Validity requires the adjacent-category
#' proportionality assumption (a common \eqn{\beta_T} across all \eqn{K-1}
#' cuts) in addition to the usual conditional-logit exchangeability-within-strata
#' assumption induced by the KK design.
#'
#' @references Agresti, A. (2010). \emph{Analysis of Ordinal Categorical Data}
#'   (2nd ed.). Wiley, for the adjacent-category logit model family; Kapelner,
#'   A. and Krieger, A. M. (2014). "Matching on-the-fly: Sequential allocation
#'   with higher power and efficiency." \emph{Biometrics}, 70(2), 378-388,
#'   \doi{10.1111/biom.12148}, for the KK matching-on-the-fly design this
#'   class is built for.
#'
#' @seealso \code{\link[EDI:InferenceOrdinalAdjCatLogitRegr]{InferenceOrdinalAdjCatLogitRegr}}
#'   for the non-KK analog. See also:
#'   \href{https://en.wikipedia.org/wiki/Ordinal_regression}{Ordinal regression}
#'   (Wikipedia).
#'
#' @examples
#' \donttest{
#' seq_des = DesignSeqOneByOneKK14$new(n = 10, response_type = 'ordinal')
#' for (i in 1:10) {
#'   seq_des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
#' }
#' seq_des$add_all_subject_responses(sample(1:4, 10, replace = TRUE))
#' inf = InferenceOrdinalKKCondAdjCatLogitRegr$new(seq_des)
#' inf$compute_estimate()
#' }
#' @section Score randomization test:
#' \code{compute_pval(procedure = edi_randomization(statistic = "score"))} uses
#' the statistic \eqn{T(w) = \sum_i w_i r_i}, where \eqn{r_i} is unit \eqn{i}'s
#' contribution to the score of \eqn{\beta_T} at the null fit (the model with
#' every term containing \eqn{W} removed). The null fit does not depend on the
#' assignment, so it serves every redraw and each redraw is a dot product; the
#' test is exact under the sharp null of no effect. Opt-in (the default
#' statistic is unchanged); p-values at \code{delta = 0} only, so
#' \code{delta != 0} and transformed responses are refused.
#' Here the null fit is the class's conditional adjacent-category likelihood
#' with \eqn{\beta_T = 0} on the observed pairs: only pairs whose units are in
#' adjacent categories carry information (one conditional logistic term each);
#' their two units get \eqn{\pm(y_{ab} - \hat p_k)} (\eqn{y_{ab}} indicating that
#' the lower-indexed unit is the higher one) and every other unit, reservoir
#' units included, 0.
#' @eval rd_small_sample_section("InferenceOrdinalKKCondAdjCatLogitRegr")
#' @export
InferenceOrdinalKKCondAdjCatLogitRegr = define_inference_class(
	classname = "InferenceOrdinalKKCondAdjCatLogitRegr",
	inherit = Inference,
	# 2026-08-19 (fix_inference_hierarchy.md "Partial-Likelihood Estimators",
	# "Migrate KK partial-likelihood classes"): flipped from the hybrid
	# `define_inference_class(inherit = InferenceAsympLik, components =
	# c("OrdinalConditionalLogitPartialLikelihood", "KKPassThrough"))` state
	# (already a factory call composing the right domain components, but
	# still R6-inheriting the deep InferenceAsympLik/InferenceAsymp/.../Wald
	# ladder for compute_z_or_t_*/get_standard_error/etc.) to `inherit =
	# Inference` with `Wald` composed explicitly -- unlike the KKGLMM-family
	# migrations earlier this stretch, `supports_likelihood_tests()` is
	# hard-`FALSE` here (this class never gets ParametricLikelihoodBootstrap,
	# whose LikelihoodTests dependency pulls Wald in transitively), so Wald
	# must be listed directly, same as every other Wald-only KK IVWC class
	# (e.g. InferenceAllKKMeanDiffIVWC's `c("BayesianBootstrap", "Wald",
	# "KKMeanDifferenceIVWC")`).
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald",
		"OrdinalConditionalLogitPartialLikelihood",
		"KKPassThrough",
		"SolverDiagnostics"
	),
	public = list(
		#' @description Initialize inference for the conditional adjacent-category
		#'   logit model \eqn{\log(\Pr(Y_i = j+1 \mid Y_i \in \{j,j+1\}) / \Pr(Y_i =
		#'   j \mid Y_i \in \{j,j+1\})) = \alpha_j + \beta_T W_i + X_i^\top \gamma}
		#'   and prepare KK matched-pair structure for the stratified conditional-logit
		#'   fit. Does not fit the model; the fit is deferred to the first call to
		#'   \code{compute_estimate()} or a method that requires it.
		#' @param des_obj A completed KK \code{DesignSeqOneByOne} object with an
		#'   ordinal response.
		#' @param model_formula   Optional formula for covariate adjustment.
		#' @param verbose Flag for progress messages.
		#' @param smart_cold_start_default Whether to use smart cold start values by default.
		#' @param harden Whether to apply robustness measures.
		#' @template return-new
		initialize = function(des_obj, verbose = FALSE, harden = TRUE, model_formula = NULL, smart_cold_start_default = NULL){
			# No per-class assertResponseType() here: the root
			# Inference$initialize() enforces the registry's response_types
			# metadata for every class uniformly (2026-08-21 -- this class was
			# one of four the discovery-vs-constructibility audit caught with
			# the per-class assert missing, which motivated the root-level gate).
			super$initialize(des_obj, verbose = verbose, harden = harden, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			private$init_kk_passthrough(des_obj)
		},
		#' @description Fits the conditional adjacent-category logit model via
		#'   stacked-binary expansion (\code{\link{expand_adjacent_category_data_cpp}})
		#'   plus conditional logistic regression, and returns the shared
		#'   log-odds-ratio estimate \eqn{\hat\beta_T}.
		#' @param estimate_only If \code{TRUE}, skip standard-error computation and
		#'   cache only the point estimate; used by randomization and bootstrap
		#'   resampling paths.
		#' @return The shared adjacent-category log-odds-ratio \eqn{\hat\beta_T}, a numeric scalar, or \code{NA_real_} when it cannot be estimated
		#'   (fewer than two response categories, or no usable conditional-logit fit). The value is cached on the object.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			edi_estimate_na_explained(self, private, private$cached_values$beta_hat_T)
		},
		#' @description Recomputes the treatment estimate under subject/block-level
		#'   bootstrap weights (Bayesian-bootstrap or nonparametric-bootstrap draw
		#'   weights, expanded to subject level via
		#'   \code{private$expand_subject_or_block_weights_to_row_weights()}). When
		#'   weights are effectively constant, this collapses to the unweighted
		#'   \code{compute_estimate()} call. Otherwise it refits this class's own
		#'   conditional adjacent-category model under the weights: the same
		#'   stacked-binary expansion and matched-pair strata as
		#'   \code{compute_estimate()}, on the design columns the full fit kept, with
		#'   each pair's conditional-likelihood term multiplied by the pair's weight
		#'   (the mean of its two subjects' weights, which are equal under pair-level
		#'   resampling), fitted by weighted maximum likelihood
		#'   (\code{fast_logistic_regression_weighted_cpp()} on the within-pair
		#'   differences) from the full fit's coefficients. Integer weights therefore
		#'   give the estimate on the correspondingly replicated pairs. No standard
		#'   error is computed (\code{s_beta_hat_T} is always \code{NA}). A weighted
		#'   fit that fails, does not converge, or has an implausibly large treatment
		#'   coefficient gives \code{NA}, recorded as non-estimable; no other model is
		#'   substituted.
		#' @param subject_or_block_weights Subject-, block-, cluster-, or matched-set
		#'   bootstrap weights.
		#' @param estimate_only If \code{TRUE}, compute only the weighted point
		#'   estimate.
		#' @return The treatment estimate under \code{subject_or_block_weights}, a numeric scalar on the log-odds-ratio scale, or \code{NA_real_} when the weighted fit fails.
		#'   The cached standard error is set to \code{NA}.
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			kk_cond_adj_cat_weighted_bootstrap_estimate(self, private, subject_or_block_weights)
		}
	),
	private = list(
		compute_basic_match_data = function() private$compute_basic_kk_match_data_impl(),
		# v1.1.0-TODO-294 plan TODO-6: edi_wald(se = <CR type>). The fit is a no-intercept logistic regression on the
		# discordant (pair, cut) difference rows (clogit_helper(); at most one row per KK pair, TODO-1), so the C++
		# sandwich_parts of that logistic fit (W^1/2 X, whitened residuals, V(mu), bread) give CR0-CR3, clustered by
		# the KK pair of each row (H_gg is 1 x 1 when a pair has one row; reservoir subjects carry no information).
		wald_cluster_parts = function(){
			private$shared(estimate_only = FALSE)
			cw = private$cached_values$cond_clogit_wald
			sp = cw$mod$sandwich_parts
			if (is.null(sp)) return(edi_wald_cluster_parts(private, NULL))
			ids = cw$pair_ids
			if (length(ids) != nrow(as.matrix(sp$scores)) || anyNA(ids)) ids = seq_len(nrow(as.matrix(sp$scores)))
			edi_wald_cluster_parts(private, sp, cluster_ids = ids, j = 1L, estimate = as.numeric(cw$mod$b)[1L])
		},
		# v1.1.0-TODO-320 (DECISION-v1.1.0-TODO-320 (a)): the weighted hook refits this
		# class's own expanded, pair-stratified conditional adjacent-category likelihood
		# under the weights (DECISION-v1.1.0-TODO-320b: with the weighted logistic kernel on
		# the within-pair differences, which is that likelihood). It was disabled while the
		# hook fitted an ordinary ordinal-logistic surrogate on the unexpanded design (a
		# different estimator; the severe coverage failures in the v1.0.5 ordinal audit).
		# Offered again, confirmation pending: DECISION-v1.1.0-TODO-320c.
		supports_bayesian_bootstrap = function() TRUE,
		# The full fit's kept columns and coefficients (set by ordinal_cond_clogit_shared_multi()).
		weighted_refit_anchor = NULL,
		supports_likelihood_tests = function() FALSE,
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-6): the score randomization hook read by
		# the shared compute_score_rand_pval(). The class's conditional adjacent-category likelihood with beta_T = 0 on
		# the observed pairs (layout from the design structure, DECISION-v1.1.0-TODO-300k): pairs in adjacent categories
		# give +-(y01 - expit(eta_k)), every other unit 0 (reservoir units are singleton strata, as in the fit)
		# (kk_cond_adjcat_null_unit_scores_cpp()).
		rand_score_residuals = function() ordinal_rand_score_cached(private, "kk_cond_adjcat",
			function() kk_cond_adjcat_rand_score_residuals(private)),
		shared = function(estimate_only = FALSE){
			ordinal_cond_clogit_shared_multi(private, expand_adjacent_category_data_cpp, kk_cond_adj_cat_trials)
		},
		# Pinned from InferenceRandCI (confirmed via the pre-migration R6
		# ancestor walk, same verification step as the KKCondLogitGLMM
		# family's identical pin) -- not InferenceRand's raw version, even
		# though this class is ordinal (not incidence): InferenceRandCI's
		# wrapper still resolves correctly here since
		# should_use_zhang_incidence_randomization() is false for ordinal
		# responses, falling through to the same core permutation logic: the
		# pin is chosen to exactly match the confirmed legacy resolution,
		# not assumed equivalent.
		compute_rand_two_sided_pval_private = InferenceRandCI$private_methods$compute_rand_two_sided_pval_private,
		# @description Wald confidence interval for the shared adjacent-category
		#   log-odds-ratio \eqn{\beta_T}, using the conditional-logit model's
		#   standard error; see \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}
		#   for the shared Wald contract. Fits the model first if not already
		#   cached.
		# @param alpha Two-sided miscoverage rate; the returned interval targets
		#   \code{1 - alpha} coverage.
		# @template return-asymp-confidence-interval
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			private$shared()
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		# @description Return the adjacent-category conditional-logit asymptotic
		#   p-value for the treatment coefficient, using the shared Wald semantics
		#   documented in \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		# @param delta Null hypothesis treatment effect.
		# @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			private$shared()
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
			"approximate_bootstrap_distribution_beta_hat_T_private",
			"compute_basic_match_data",
			"supports_bayesian_bootstrap",
			"resolve_jackknife_unit",
			"jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker",
			"create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker",
			"compute_bootstrap_worker_estimate",
			"get_supported_testing_types_impl"
		)
	),
	metadata = list(likelihood_tier = "partial")
)

# The adjacent cuts subject i's category borders (the rows expand_adjacent_category_data_cpp() gives it), in the
# expansion's ascending order.
kk_cond_adj_cat_trials = function(y_i, n_alpha) {
	trials = integer(0)
	if (y_i <= n_alpha) trials = c(trials, y_i)
	if (y_i > 1) trials = c(trials, y_i - 1L)
	sort(unique(trials))
}

# Discordant two-member strata of the expanded data, in collect_discordant_pairs_cpp()'s order: a stratum's
# pair is emitted at its second member's row (ascending), with i1 the first member; third and later members
# are ignored, as there. Returns list(i1, i2) of expanded-row indices.
kk_cond_clogit_discordant_pairs = function(y, strata) {
	dup = which(duplicated(strata))
	i2 = dup[!duplicated(strata[dup])]
	i1 = match(strata[i2], strata)
	disc = y[i1] != y[i2]
	list(i1 = i1[disc], i2 = i2[disc])
}

# v1.1.0-TODO-320 (DECISION-v1.1.0-TODO-320 (a), DECISION-v1.1.0-TODO-320b): the weighted (Bayesian- /
# nonparametric-bootstrap) replicate refits the class's own estimator under the weights. compute_estimate() is
# a conditional logit on the stacked-binary adjacent-category expansion with (pair, cut) strata; its likelihood
# is a logistic regression without intercept on the discordant pairs' within-pair differences (clogit_helper()).
# Here: the same expansion and kept columns, each expanded row carrying its subject's weight
# (row_subject), each discordant pair's term weighted by the mean of its two rows' weights (equal under the KK
# pair-level weights, so a pair's weight multiplies its conditional term and integer weights equal replicating
# pairs), fitted by fast_logistic_regression_weighted_cpp() (IRLS, to the optimum) from the full fit's coefficients. Reservoir units are
# singleton strata and carry no information, as in the full fit. Before, this hook fitted a proportional-odds
# MASS::polr surrogate on the unexpanded design (weighted_ordinal_bootstrap_surrogate_fit()). No fallback
# (DECISION-v1.1.0-TODO-321): failure is non-estimable, reason "kk_cond_adj_cat_weighted_fit_failed".
#' @keywords internal
#' @noRd
kk_cond_adj_cat_weighted_bootstrap_estimate = function(self, private, subject_or_block_weights){
	row_weights = as.numeric(private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights))
	fail = function(){
		private$cache_nonestimable_estimate("kk_cond_adj_cat_weighted_fit_failed")
		private$cached_values$df = NA_real_
		NA_real_
	}
	if (weights_are_effectively_constant(row_weights)) {
		beta_hat_T = as.numeric(self$compute_estimate(estimate_only = TRUE))[1L]
		if (is.finite(beta_hat_T)) {
			private$cached_values$beta_hat_T = beta_hat_T
			private$cached_values$s_beta_hat_T = NA_real_
			return(private$cached_values$beta_hat_T)
		}
		return(fail())
	}
	if (is.null(private$weighted_refit_anchor)) self$compute_estimate(estimate_only = TRUE)
	anchor = private$weighted_refit_anchor
	if (is.null(anchor)) return(fail())
	design = anchor$design
	if (is.null(design)) {
		setup = ordinal_cond_clogit_compute_setup(private)
		if (setup$K < 2L) return(fail())
		design = ordinal_cond_clogit_expanded_design(private, expand_adjacent_category_data_cpp, kk_cond_adj_cat_trials, setup)
	}
	if (any(anchor$keep > ncol(design$X_full))) return(fail())
	X_fit = design$X_full[, anchor$keep, drop = FALSE]
	if (is.null(design$discordant)) design$discordant = kk_cond_clogit_discordant_pairs(design$expanded$y, design$expanded$strata)
	pairs = design$discordant
	row_w = row_weights[design$row_subject]
	pair_w = (row_w[pairs$i1] + row_w[pairs$i2]) / 2
	pos = is.finite(pair_w) & pair_w > 0
	# clogit_helper()'s minimum: at least p + 5 discordant pairs (p covariates), here counted among the pairs
	# with positive weight.
	if (sum(pos) < (ncol(X_fit) - 1L) + 5L) return(fail())
	i1 = pairs$i1[pos]
	i2 = pairs$i2[pos]
	X_d = X_fit[i1, , drop = FALSE] - X_fit[i2, , drop = FALSE]
	storage.mode(X_d) = "double"
	y_d = as.numeric(design$expanded$y[i1] > design$expanded$y[i2])
	start = if (length(anchor$b) == ncol(X_d) && all(is.finite(anchor$b))) anchor$b else NULL
	mod = tryCatch(
		fast_logistic_regression_weighted_cpp(X_d, y_d, weights = pair_w[pos],
			warm_start_beta = start, optimization_alg = "irls"),
		error = function(e) NULL
	)
	# The full fit's acceptance rule (|beta_T| <= 10, converged short of the iteration cap, finite
	# gradient), without its variance requirement.
	classification = edi_classify_fit(mod, j_treat = 1L,
		policy = edi_fit_usability_policy(max_abs_treatment_coef = 10, variance_from_information = FALSE,
			information_required = FALSE, check_information_dimension = FALSE),
		require_variance = FALSE, require_information_pd = FALSE,
		optimizer = "logistic_regression_weighted")
	if (!isTRUE(classification$usable) || is_separated_coefficient_magnitude(as.numeric(mod$b))) return(fail())
	private$cached_values$beta_hat_T = as.numeric(mod$b[1L])
	private$cached_values$s_beta_hat_T = NA_real_
	private$cached_values$df = NA_real_
	private$clear_nonestimable_state()
	private$cached_values$beta_hat_T
}
