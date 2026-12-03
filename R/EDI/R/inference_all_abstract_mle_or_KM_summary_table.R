#' Inference for A Sequential Design
#'
#' An abstract R6 Class that provides asymptotic tests and intervals for a
#' treatment effect in a sequential design
#' where the common denominator is a summary table from a glm.
#'
#' @keywords internal
InferenceMLEorKMSummaryTable = R6::R6Class("InferenceMLEorKMSummaryTable",
	lock_objects = FALSE,
	inherit = InferenceAsymp,
	public = list(
		#' @description Computes the treatment-effect estimate (the treatment
		#'   coefficient) from the fitted model or Kaplan-Meier summary. Its scale
		#'   depends on the model (e.g. a mean difference, or a log-scale effect for
		#'   survival and log-link models).
		#'
		#' @return 	The cached treatment coefficient, or \code{NA_real_} if it is
		#'   unavailable.
		#'
		#' @examples
		#' set.seed(1)
		#' seq_des = DesignSeqOneByOneBernoulli$new(n = 30, response_type = "continuous")
		#' for (i in 1:30) {
		#'   seq_des$add_one_subject_to_experiment_and_assign(MASS::biopsy[i, 2 : 10])
		#' }
		#' seq_des$add_all_subject_responses(round(rnorm(30, mean = 5), 2))
		#'
		#' seq_des_inf = InferenceContinOLS$new(seq_des)
		#' seq_des_inf$compute_estimate()
		#'
		#' @param estimate_only If TRUE, skip variance component calculations.
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$shared(estimate_only = estimate_only)
			est = private$cached_values$beta_hat_T
			if (is.null(est) || length(est) != 1L) NA_real_ else est
		},
		#' @description Computes a 1-alpha level frequentist confidence interval
		#'
		#' @param alpha                                   The confidence level in the computed
		#'   confidence interval is 1 - \code{alpha}. The default is 0.05.
		#'
		#' @return 	A (1 - alpha)-sized frequentist confidence interval for the treatment effect
		compute_asymp_confidence_interval = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			edi_asymp_ci_from_shared_s_and_df(private, alpha)
		},
		#' @description Compute a two-sided p-value for model-summary-table
		#'   inference by using the cached treatment estimate and standard error from
		#'   the fitted model or Kaplan-Meier summary. See
		#'   \code{\link[EDI:InferenceMLEorKMSummaryTable]{InferenceMLEorKMSummaryTable}}
		#'   and \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}.
		#'
		#' @param delta                                   The null difference to test against. The
		#'   default of zero tests for any treatment effect at all; any finite value is
		#'   tested (the Wald statistic is \eqn{(\hat\beta_T - \code{delta}) / \widehat{\mathrm{SE}}}).
		#'
		#' @return 	The approximate frequentist p-value
		compute_asymp_two_sided_pval = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			private$shared()
			# v1.1.0-TODO-291: the Wald statistic is (beta_hat_T - delta) / s_beta_hat_T for any delta; this used to
			# refuse a nonzero delta (an error with assertions on, a bare NA with them off).
			private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
		}
	),
	private = list(
		is_a_mle_or_km_summary_table = function() TRUE,
		generate_mod = function(estimate_only = FALSE) stop(class(self)[1], " must implement generate_mod()"),
		# Extract a vcov matrix from a model object. For R model objects (coxph, survreg, glm, etc.)
		# vcov() is called lazily. For plain lists (Rcpp-backed models), falls back to $vcov.
		extract_vcov = function(model_output){
			if (!identical(class(model_output), "list")) {
				vcov_mat = tryCatch(stats::vcov(model_output), error = function(e) NULL)
				if (!is.null(vcov_mat)) return(as.matrix(vcov_mat))
			}
			model_output$vcov
		},
		get_standard_error = function(){
			private$shared(estimate_only = FALSE)
			se = private$cached_values$s_beta_hat_T
			if (is.null(se) || length(se) != 1L) NA_real_ else se
		},
		shared = function(estimate_only = FALSE){
			if (estimate_only && !is.null(private$cached_values$beta_hat_T)) return(invisible(NULL))
			if (!estimate_only && !is.null(private$cached_values$summary_table)) return(invisible(NULL))

			# Fit exactly once; subsequent calls reuse the cached model object.
			if (is.null(private$cached_mod)) {
				private$cached_mod = private$generate_mod()
			}
			model_output = private$cached_mod

			# Extract coefficients eagerly (cheap; needed for both estimate-only and full paths).
			if (is.null(private$cached_values$beta_hat_T)) {
				if (should_run_asserts() && is.null(model_output$coefficients)) {
					stop("Model output $coefficients is NULL from generate_mod() in ", class(self)[1], ".")
				}
				full_coefficients = model_output$coefficients
				treatment_coef_name = "treatment"
				if (!treatment_coef_name %in% names(full_coefficients)){
					treatment_coef_name = names(full_coefficients)[length(full_coefficients)]
				}
				private$cached_values$beta_hat_T = as.numeric(full_coefficients[treatment_coef_name])
				private$cached_values$full_coefficients = full_coefficients
				private$cached_values$treatment_coef_name_used = treatment_coef_name
			}

			if (estimate_only) return(invisible(NULL))

			# Extract vcov lazily — only reached when SE / CI / p-value is actually needed.
			full_vcov = private$extract_vcov(model_output)
			if (should_run_asserts() && is.null(full_vcov)) {
				stop("Could not extract vcov from model output in ", class(self)[1], ".")
			}
			full_coefficients = private$cached_values$full_coefficients
			treatment_coef_name = private$cached_values$treatment_coef_name_used
			diag_vcov = diag(full_vcov)
			full_std_errs = ifelse(diag_vcov > 0, sqrt(diag_vcov), NA_real_)
			summary_table = matrix(NA, nrow = length(full_coefficients), ncol = 4)
			rownames(summary_table) = names(full_coefficients)
			colnames(summary_table) = c("Value", "Std. Error", "z value", "Pr(>|z|)")
			summary_table[, 1] = full_coefficients
			summary_table[, 2] = full_std_errs
			summary_table[, 3] = full_coefficients / full_std_errs
			summary_table[, 4] = 2 * stats::pnorm(-abs(summary_table[, 3]))
			private$cached_values$summary_table = summary_table
			private$cached_values$full_vcov = full_vcov
			private$cached_values$s_beta_hat_T = as.numeric(full_std_errs[treatment_coef_name])
		}
	)
)
