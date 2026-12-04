#' Jonckheere-Terpstra (JT) Test for Ordinal Responses
#'
#' Two-arm Jonckheere-Terpstra (JT) rank test for an ordinal response — for two
#' groups, this reduces to the Mann-Whitney \eqn{U} statistic. The point
#' estimate is the \strong{stochastic superiority} probability, centered at 0
#' under the null: \eqn{\hat\beta_T = \widehat{\Pr}(Y_T > Y_C) +
#' \tfrac{1}{2}\widehat{\Pr}(Y_T = Y_C) - \tfrac{1}{2}}, computed from category
#' counts as \eqn{U/(n_T n_C) - 1/2}. Asymptotic inference
#' (\code{$compute_asymp_confidence_interval()}, \code{$compute_asymp_two_sided_pval()})
#' uses the classical null variance of the Mann-Whitney \eqn{U} statistic,
#' \eqn{\mathrm{Var}(U) = n_T n_C (n_T+n_C+1)/12} (no tie correction), matching
#' \code{clinfun::jonckheere.test()}'s normal approximation. This class also
#' provides an \strong{exact}, permutation-distribution-based two-sided p-value
#' via \code{$compute_exact_two_sided_pval_for_treatment_effect()}
#' (\code{exact_jonckheere_terpstra_pval_cpp}). The exact null distribution is
#' the permutation distribution of the statistic given the observed category
#' totals \eqn{n_1, \dots, n_K} and \eqn{n_T}. It is computed without listing the
#' \eqn{\binom{n}{n_T}} individual allocations: the statistic depends only on how
#' many treated subjects fall in each category, so the code enumerates the vectors
#' \eqn{(t_1, \dots, t_K)} with \eqn{\sum_k t_k = n_T}, \eqn{0 \le t_k \le n_k},
#' each with the hypergeometric probability
#' \eqn{\prod_k \binom{n_k}{t_k} / \binom{n}{n_T}}. Their number depends on
#' \eqn{K} and \eqn{n_T}, not on \eqn{\binom{n}{n_T}}: with a few ordinal
#' categories it stays small even when \eqn{\binom{n}{n_T}} is astronomically
#' large (e.g. \eqn{n = 90}, \eqn{n_T = 53}). The cap is one million such count
#' vectors; above it (many categories with large \eqn{n_T}) the method warns and
#' returns the asymptotic normal p-value instead. The two-sided p-value is
#' \eqn{\min\{1, 2 \min(P_{\le}, P_{\ge})\}}, twice the smaller one-sided exact
#' tail probability. This differs from tests that order the reference
#' distribution by \eqn{|U - E(U)|} (such as \pkg{coin}'s exact Wilcoxon test),
#' which can give a different value when ties make the null distribution of
#' \eqn{U} asymmetric.
#'
#' @references Jonckheere, A. R. (1954). "A Distribution-Free k-Sample Test
#'   Against Ordered Alternatives." \emph{Biometrika}, 41(1-2), 133-145,
#'   \doi{10.1093/biomet/41.1-2.133}; Terpstra, T. J. (1952). "The Asymptotic
#'   Normality and Consistency of Kendall's Test Against Trend, When Ties Are
#'   Present in One Ranking." \emph{Indagationes Mathematicae}, 14, 327-333.
#'
#' @eval rd_small_sample_section("InferenceOrdinalJonckheereTerpstraTest")
#' @export
#' @examples
#' set.seed(1)
#' x_dat <- data.frame(
#'   x1 = c(-1.2, -0.7, -0.2, 0.3, 0.8, 1.3, 1.8, 2.3),
#'   x2 = c(0, 1, 0, 1, 0, 1, 0, 1)
#' )
#' seq_des <- DesignSeqOneByOneBernoulli$new(n = nrow(x_dat), response_type = "ordinal",
#'   verbose = FALSE)
#' for (i in seq_len(nrow(x_dat))) {
#'   seq_des$add_one_subject_to_experiment_and_assign(x_dat[i, , drop = FALSE])
#' }
#' seq_des$add_all_subject_responses(as.integer(c(1, 2, 2, 3, 3, 4, 4, 5)))
#' infer <- InferenceOrdinalJonckheereTerpstraTest$
#'   new(seq_des, verbose = FALSE)
#' infer
#' infer$compute_estimate()
#' infer$compute_asymp_two_sided_pval()
#' infer$compute_exact_two_sided_pval_for_treatment_effect()
#'
InferenceOrdinalJonckheereTerpstraTest = define_inference_class(
	classname = "InferenceOrdinalJonckheereTerpstraTest",
	inherit = Inference,
	components = c(
		"RandomizationCI",
		"RandomizationBootstrapCI",
		"BayesianBootstrap",
		"Jackknife",
		"Wald"
	),
	public = list(
		# Pinned, not a function literal: a `#'` block here would land on the next method's section.
		# @description Uses the shared randomization two-sided p-value contract; see
		#   \code{\link[EDI:InferenceRand]{InferenceRand}}.
		compute_rand_two_sided_pval = InferenceRand$public_methods$compute_rand_two_sided_pval,
		#' @description Initialize the JT test object for a completed design with
		#'   an ordinal, uncensored response.
		#' @param des_obj A completed \code{DesignSeqOneByOne} object.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates.
		#' @param verbose Whether to print progress.
		#' @template return-new
		initialize = function(des_obj, model_formula = NULL,  verbose = FALSE, estimate_type = "raw"){
			# DECISION-v1.1.0-TODO-5a (a'): the estimate types this class can take.
			checkmate::assert_choice(estimate_type, edi_estimate_type_choices(self))
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, estimate_type = estimate_type)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		#' @description Returns the estimated treatment effect: the stochastic
		#'   superiority measure \eqn{\widehat{\Pr}(Y_T > Y_C) +
		#'   \tfrac12\widehat{\Pr}(Y_T=Y_C) - \tfrac12}, computed from the
		#'   Mann-Whitney \eqn{U} statistic (see class documentation).
		#' @param estimate_only If TRUE, skip variance component calculations.
		#' @return The stochastic-superiority treatment effect
		#'   \eqn{\widehat{\Pr}(Y_T > Y_C) + \tfrac12\widehat{\Pr}(Y_T=Y_C) - \tfrac12}, a numeric
		#'   scalar in \eqn{[-1/2, 1/2]} (0 under no effect), or \code{NA_real_} when an arm is empty.
		#'   The value is cached on the object.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$compute_asymptotic_jt_components(estimate_only = estimate_only)
			private$cached_values$beta_hat_T
		},
		#' @description Recomputes the JT superiority estimate under subject/block
		#'   bootstrap weights: the weighted version of the same stochastic
		#'   superiority quantity, \eqn{\sum_{i,j} w_i w_j\left(\mathbb{1}[y_{T,i} >
		#'   y_{C,j}] + \tfrac12\mathbb{1}[y_{T,i}=y_{C,j}]\right) \big/ \sum_{i,j}
		#'   w_i w_j - \tfrac12}, used by the Bayesian bootstrap and related
		#'   weighted-resampling machinery. Always leaves the standard error
		#'   unavailable (\code{NA}) regardless of \code{estimate_only} — this
		#'   weighted path never computes the null-variance approximation.
		#' @param subject_or_block_weights Bootstrap weights at the subject/block level.
		#' @param estimate_only Present for interface parity; this method never
		#'   computes variance components regardless of its value.
		#' @template return-estimate-with-bootstrap-weights
		compute_estimate_with_bootstrap_weights = function(subject_or_block_weights, estimate_only = FALSE){
			row_weights = private$expand_subject_or_block_weights_to_row_weights(subject_or_block_weights)
			private$cached_values$beta_hat_T = private$weighted_superiority(private$y, private$w, row_weights) - 0.5
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$beta_hat_T
		},
		#' @description Returns the \strong{exact}, permutation-distribution-based
		#'   two-sided p-value (\code{exact_jonckheere_terpstra_pval_cpp}), twice the
		#'   smaller exact one-sided tail probability, capped at 1. The enumeration is over
		#'   the per-category treated counts, not the individual allocations (see the class
		#'   description); when there are more than one million such count vectors, this
		#'   method warns and returns the asymptotic normal p-value instead.
		#' @return A numeric scalar exact two-sided p-value in \eqn{[0, 1]}. When the enumeration is
		#'   too large it warns and returns the asymptotic normal p-value instead.
		compute_exact_two_sided_pval_for_treatment_effect = function(){
			edi_estimate_type_gate(self, private, "other", "compute_exact_two_sided_pval_for_treatment_effect")
			private$compute_exact_jt_components()
			private$cached_values$p_exact
		},
		#' @description Computes the asymptotic normal confidence interval, using the
		#'   same Mann-Whitney \eqn{U} null-variance approximation
		#'   (\eqn{n_T n_C(n_T+n_C+1)/12}, no tie correction) as
		#'   \code{clinfun::jonckheere.test()}; see class documentation.
		#' @param alpha The significance level (default 0.05).
		#' @template return-asymp-confidence-interval
		compute_asymp_confidence_interval = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			private$compute_asymptotic_jt_components()
			if (!is.finite(private$cached_values$s_beta_hat_T)) return(edi_na_ci(alpha))
			private$compute_z_or_t_ci_from_s_and_df(alpha)
		},
		#' @description Computes the asymptotic normal two-sided p-value, using the
		#'   same \eqn{Z}-approximation as \code{clinfun::jonckheere.test()}; see
		#'   class documentation and \code{$compute_exact_two_sided_pval_for_treatment_effect()}
		#'   for the exact (non-approximate) alternative.
		#' @param delta The null treatment effect (default 0).
		#' @template return-asymp-two-sided-pval
		compute_asymp_two_sided_pval = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			private$compute_asymptotic_jt_components()
			if (!is.finite(private$cached_values$s_beta_hat_T)) return(NA_real_)
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		}
	),
	private = list(
		# v1.1.0-TODO-299 (unified_procedure_api.md §4b, DECISION-v1.1.0-TODO-299a): one-sided p-values and the
		# test statistic for the unified verbs (protocol: unified_api_family_exact_jackknife.R). Positive statistic
		# <=> estimate above delta.
		# DECISION-v1.1.0-TODO-299q: the exact JT test is edi_exact(type = "Jonckheere_Terpstra") (a test of no
		# effect; no exact CI). The unified exact family calls compute_exact_pval_impl().
		default_exact_type = "Jonckheere_Terpstra",
		supported_exact_types = function() private$default_exact_type,
		# The exact permutation p-value for any alternative: "greater" is the upper tail P(U >= u_obs) of the
		# Mann-Whitney statistic (the superiority estimate rises with it), "less" the lower tail, "two.sided"
		# twice the smaller tail (the public method's value). Past the enumeration limit the asymptotic z
		# replaces it, with the public method's warning. Only delta = 0 (no shifted null exists).
		compute_exact_pval_impl = function(delta = 0, type = NULL, args_for_type = NULL, alternative = "two.sided"){
			type = type %||% private$default_exact_type
			if (should_run_asserts()) {
				assertChoice(type, private$supported_exact_types())
				assertChoice(alternative, EDI_UNIFIED_VERB_SCHEMA$alternative$values)
			}
			# Refused here directly: EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED (coordinator-owned) has no JT row yet.
			if (isTRUE(is.numeric(delta) && length(delta) == 1L && !is.na(delta) && delta != 0)) {
				edi_raise_unsupported_procedure(self, "exact_test", "exact_test_nonzero_delta_not_supported",
					"the exact Jonckheere-Terpstra test is a permutation test of no effect; it has no shifted-null version",
					label = "the exact Jonckheere-Terpstra test at a nonzero delta",
					alternative = "Test delta = 0, or use edi_wald() / the bootstrap for a shifted null.")
			}
			private$compute_exact_jt_components()
			cv = private$cached_values
			stat = list(statistic = cv$jt_stat2 / 2, df = NA_real_, name = "U", reference = "exact permutation distribution (per-category treated counts)")
			if (identical(alternative, "two.sided")) return(structure(cv$p_exact, statistic = stat))
			if (is.finite(cv$p_lower %||% NA_real_) && is.finite(cv$p_upper %||% NA_real_)) {
				return(structure(if (identical(alternative, "greater")) cv$p_upper else cv$p_lower, statistic = stat))
			}
			z = cv$beta_hat_T / cv$s_beta_hat_T
			structure(edi_unified_signed_pval(z, alternative), statistic = list(statistic = z, df = Inf, name = "z", reference = "normal (exact enumeration too large)"))
		},
		unified_one_sided_tests = function() "wald",
		unified_one_sided_pval = function(test, delta, alternative){
			private$compute_asymptotic_jt_components()
			if (!is.finite(private$cached_values$s_beta_hat_T %||% NA_real_)) return(list(value = NA_real_, statistic = NULL))
			edi_unified_cached_wald_pval(self, private, delta, alternative)
		},
		compute_fast_rand_bootstrap_distr = function(y0_full, rand_bootstrap_draws, delta, transform_responses, zero_one_logit_clamp = .Machine$double.eps){
			# ordinal: no sharp-null shift supported
			if (delta != 0) return(NULL)
			# "smoothed" adds continuous Gaussian noise, which is not meaningful for integer
			# ordinal category codes; decline and let the R-level fallback (which truncates
			# via as.integer()) handle it, unchanged from before this kernel existed.
			if (length(rand_bootstrap_draws) > 0L && !is.null(rand_bootstrap_draws[[1L]][["smooth_noise"]])) return(NULL)
			mats = private$rand_bootstrap_draw_matrices(rand_bootstrap_draws)
			if (is.null(mats)) return(NULL)
			compute_jt_rand_bootstrap_parallel_cpp(
				as.numeric(y0_full), mats$i_mat, mats$w_mat, private$n_cpp_threads(ncol(mats$w_mat))
			)
		},
		weighted_superiority = function(y_vals, w_vals, row_weights){
			y_vals = as.numeric(y_vals)
			w_vals = as.integer(w_vals)
			row_weights = as.numeric(row_weights)
			i_t = which(w_vals == 1L & is.finite(y_vals) & is.finite(row_weights) & row_weights > 0)
			i_c = which(w_vals == 0L & is.finite(y_vals) & is.finite(row_weights) & row_weights > 0)
			if (length(i_t) == 0L || length(i_c) == 0L) return(NA_real_)
			y_t = y_vals[i_t]
			y_c = y_vals[i_c]
			w_t = row_weights[i_t]
			w_c = row_weights[i_c]
			diffs = outer(y_t, y_c, "-")
			comp = (diffs > 0) + 0.5 * (diffs == 0)
			w_pair = outer(w_t, w_c, "*")
			den = sum(w_pair)
			if (!is.finite(den) || den <= 0) return(NA_real_)
			sum(comp * w_pair) / den
		},
		compute_asymptotic_jt_components = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$s_beta_hat_T)) return(invisible(NULL))
			y = as.integer(private$y)
			w = as.integer(private$w)
			ok = is.finite(y) & is.finite(w)
			y = y[ok]
			w = w[ok]
			n_treat = sum(w == 1L)
			n_control = sum(w == 0L)
			if (n_treat == 0L || n_control == 0L) {
				private$cache_nonestimable_estimate("jt_empty_treatment_arm")
				return(invisible(NULL))
			}
			levs = sort(unique(y))
			treat_counts = tabulate(match(y[w == 1L], levs), nbins = length(levs))
			control_counts = tabulate(match(y[w == 0L], levs), nbins = length(levs))
			control_below = cumsum(c(0, head(control_counts, -1L)))
			u_stat = sum(treat_counts * (control_below + 0.5 * control_counts))
			superiority = u_stat / (n_treat * n_control)
			private$cached_values$superiority = superiority
			private$cached_values$beta_hat_T = superiority - 0.5
			private$cached_values$jt_u_stat = u_stat
			private$cached_values$jt_n_treat = n_treat
			private$cached_values$jt_n_control = n_control
			if (estimate_only) return(invisible(NULL))
			jtvar = n_treat * n_control * (n_treat + n_control + 1) / 12
			se = sqrt(jtvar) / (n_treat * n_control)
			private$cached_values$s_beta_hat_T = if (is.finite(se) && se > 0) se else NA_real_
			private$cached_values$df = NA_real_
			invisible(NULL)
		},
		compute_exact_jt_components = function(){
			if (!is.null(private$cached_values$p_exact)) return(invisible(NULL))
			res = tryCatch(
				exact_jonckheere_terpstra_pval_cpp(as.integer(private$y), as.integer(private$w)),
				error = function(e) e
			)
			if (is.null(private$cached_values$s_beta_hat_T)) {
				private$compute_asymptotic_jt_components()
			}
			if (inherits(res, "error")) {
				if (!grepl("exact enumeration exceeds", conditionMessage(res), fixed = TRUE)) stop(res)
				warning("JT exact enumeration exceeds its safe allocation limit; using the asymptotic normal p-value.", call. = FALSE)
				z = private$cached_values$beta_hat_T / private$cached_values$s_beta_hat_T
				private$cached_values$p_exact = 2 * stats::pnorm(-abs(z))
				private$cached_values$p_lower = NA_real_
				private$cached_values$p_upper = NA_real_
				private$cached_values$jt_stat2 = NA_real_
				return(invisible(NULL))
			}
			private$cached_values$superiority = res$superiority
			private$cached_values$beta_hat_T = res$superiority - 0.5
			private$cached_values$p_exact = res$p_exact
			private$cached_values$p_lower = res$p_lower
			private$cached_values$p_upper = res$p_upper
			private$cached_values$jt_stat2 = res$stat2
			invisible(NULL)
		}
	),
	overrides = list(
		public = c(
			"compute_estimate", "compute_estimate_with_bootstrap_weights",
			"compute_asymp_confidence_interval", "compute_asymp_two_sided_pval",
			"compute_rand_two_sided_pval"
		),
		private = c(
			"resolve_jackknife_unit", "jackknife_block_size_gt_one_unsupported",
			"mark_jackknife_nonestimable_if_block_unsupported",
			"supports_reusable_bootstrap_worker", "create_bootstrap_worker_state",
			"load_bootstrap_sample_into_worker", "compute_bootstrap_worker_estimate"
		)
	),
	metadata = list(likelihood_tier = "none")
)
