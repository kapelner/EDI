#' Likelihood-Backed Asymptotic Inference
#'
#' @name InferenceAsympLik
#' @description Intermediate base class for asymptotic inference families that expose
#' likelihood / partial-likelihood / working-likelihood test paths in addition
#' to Wald inference. The term "likelihood" is used broadly: subclasses may be
#' backed by a true full likelihood, a partial likelihood (e.g. Cox PH), a
#' quasi-likelihood (e.g. GEE, quasi-Poisson), or a composite/combined
#' likelihood. Classes requiring a full generative likelihood — i.e. those
#' supporting parametric-bootstrap LR calibration — inherit instead from
#' \code{InferenceParamBootstrap}.
#'
#' @details
#' \strong{Information source.} Wald standard errors, p-values and confidence intervals always
#' use the observed information (the negative Hessian of the
#' log-likelihood at the MLE), the usual choice for Wald inference (Efron
#' and Hinkley 1978) and what \code{MASS::polr()} and
#' \code{ordinal::clm()} report; for a canonical-link GLM (logistic,
#' Poisson) the observed and expected information coincide, so it is also
#' what \code{glm()} reports. The information preference (the
#' \code{information} argument of \code{edi_asymp()}) affects only score (Rao) tests and
#' score confidence intervals; \code{"fisher"} (expected information) is
#' the default there where the class supports it, \code{"observed"}
#' otherwise.
#'
#' @references Efron, B., and Hinkley, D. V. (1978). "Assessing the accuracy
#' of the maximum likelihood estimator: Observed versus expected Fisher
#' information." \emph{Biometrika}, 65(3), 457-483. \doi{10.1093/biomet/65.3.457}
#'
#' @keywords internal
InferenceAsympLik = R6::R6Class("InferenceAsympLik",
	lock_objects = FALSE,
	inherit = InferenceMLEorKMSummaryTable,
	public = list(
		#' @description Gets the actual information source (\code{"fisher"},
		#'   \code{"observed"} or \code{"legacy"}) used by the most recent score-test
		#'   computation, or \code{NULL} before one. Wald standard errors always
		#'   use the observed information and do not change this value.
		#' @return A character string (\code{"fisher"}, \code{"observed"} or \code{"legacy"}), or \code{NULL} before any score-test computation.
		get_information_source_used = function(){
			private$information_source_used
		}










	),
	private = c(InferenceExtCIInversion$private, InferenceExtInformationMatrix$private, InferenceExtLikelihoodTestMemoization$private, list(
		# @description Computes an asymptotic confidence interval for the treatment
		#   effect using the configured likelihood-backed test. Wald intervals use
		#   the fitted estimate and standard error; score, likelihood-ratio,
		#   gradient, and Bartlett-corrected likelihood-ratio intervals are obtained
		#   by inverting the corresponding test. For purely Wald asymptotic dispatch,
		#   see \code{\link[EDI:InferenceAsymp]{InferenceAsymp}}. Wald inference always uses the observed information; the
		#   information preference (the call's \code{information} argument) applies to
		#   score tests and score confidence intervals only.
		#
		# @param alpha Significance level; the interval has confidence level 1 - \code{alpha}. Default 0.05.
		#
		# @return A confidence interval.
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_confidence_interval")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			edi_likelihood_asymp_ci(private, alpha, private$compute_wald_confidence_interval_impl(alpha))
		},
		# @description Computes an asymptotic two-sided p-value for the treatment
		#   effect using the configured likelihood-backed test. Depending on
		#   \code{testing_type}, this evaluates a Wald, score, likelihood-ratio,
		#   gradient, or Bartlett-corrected likelihood-ratio statistic under the
		#   null value \code{delta}. For count-specific likelihood families, see
		#   \code{\link[EDI:InferenceCountLikelihood]{InferenceCountLikelihood}}.
		#   Wald inference always uses the observed information; the
		#   information preference (the call's \code{information} argument) applies to
		#   score tests and score confidence intervals only.
		#
		# @param delta Null treatment effect to test against. Default 0.
		#
		# @return The asymptotic p-value.
		compute_asymp_two_sided_pval_private = function(delta = 0){
			edi_estimate_type_gate(self, private, "wald", "compute_asymp_two_sided_pval")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
			}
			edi_likelihood_asymp_pval(private, delta, private$compute_wald_two_sided_pval_impl(delta))
		},
		# @description Checks a testing type for a call on this object (v1.1.0-TODO-299: the testing type is
		#   the call's edi_asymp(test = ) / edi_wald() choice, applied as the call-scoped context
		#   \code{call_testing_type} by edi_enter_asymp_call_context(); nothing is stored on the object).
		#
		# @param testing_type One of \code{"wald"}, \code{"score"}, \code{"gradient"}, \code{"lik_ratio"}, \code{"lik_ratio_bartlett_approx"}, \code{"lik_ratio_bartlett_exact"}, or \code{"lik_ratio_bartlett_approx_design_conservative"}.
		#   The last is offered only by classes that combine a model-based test with a
		#   design-based Wald test (\code{InferenceCountPoisson},
		#   \code{InferenceCountKKCondPoissonOneLik},
		#   \code{InferenceCountKKHurdlePoissonOneLik}): the larger of the
		#   approximate Bartlett-corrected likelihood-ratio p-value and the design
		#   Wald p-value, and the union of the two intervals. Each class accepts only
		#   the types its supported testing types list.
		#
		# @return The normalized testing type; stops when this object does not support it.
		check_testing_type_private = function(testing_type = EDI_LIKELIHOOD_TESTING_TYPES){
			testing_type = private$normalize_testing_type(testing_type)
			supported = private$get_supported_testing_types_with_bartlett()
			if (!testing_type %in% supported) {
				stop(
					class(self)[1], " does not support testing_type = \"", testing_type,
					"\". Supported values are: ", paste(supported, collapse = ", "),
					call. = FALSE
				)
			}
			testing_type
		},
		# @description Checks the information matrix preference of a call (the \code{information} argument of
		#   edi_asymp() / edi_wald(), applied as the call-scoped context \code{call_information_preference};
		#   v1.1.0-TODO-299). It is used by score (Rao) tests and score confidence intervals; Wald
		#   standard errors, p-values and confidence intervals use the observed information by default
		#   (edi_wald(information = "fisher") asks for the Fisher hook at the MLE, DECISION-v1.1.0-TODO-313b) (the
		#   negative Hessian of the log-likelihood at the MLE), the usual choice for Wald inference (Efron
		#   and Hinkley 1978) and what \code{MASS::polr()} and \code{ordinal::clm()} report; for a
		#   canonical-link GLM (logistic, Poisson) the observed and expected information coincide, so it is
		#   also what \code{glm()} reports. \code{"fisher"} (expected information) is the default for score
		#   tests where the class supports it, \code{"observed"} otherwise (the log- and identity-binomial
		#   classes too since DECISION-v1.1.0-TODO-311g; they used to keep their IRLS fits' expected information).
		#
		# @param information_preference One of \code{"auto"}, \code{"fisher"}, or \code{"observed"}.
		#
		# @return The normalized preference; stops when this object does not support it.
		check_information_preference_private = function(information_preference = EDI_LIKELIHOOD_INFORMATION_PREFERENCES){
			information_preference = private$normalize_information_preference(information_preference)
			supported = private$get_supported_information_preferences_impl()
			if (!information_preference %in% supported) {
				stop(
					class(self)[1], " does not support information_preference = \"", information_preference,
					"\". Supported values are: ", paste(supported, collapse = ", "),
					call. = FALSE
				)
			}
			information_preference
		},
		# @description Checks the variance of a call (the \code{variance} argument of edi_asymp(), applied as
		#   the call-scoped context \code{call_likelihood_test_variance}; v1.1.0-TODO-299) that the score, gradient and likelihood-ratio
		#   tests (p-values and the confidence intervals that invert them) are
		#   calibrated with. \code{"model"} (the default) uses the model-based
		#   information and is valid when the model is correctly specified.
		#   \code{"robust"} uses the misspecification-robust (sandwich) variance
		#   of the tested coefficient, \eqn{V = A^{-1} B A^{-1}} with \eqn{A} the
		#   information and \eqn{B} the summed outer products of the per-subject
		#   score contributions (with an HC1-type \eqn{n / (n - k)} small-sample
		#   factor), evaluated at the null-restricted fit: the score test becomes
		#   the generalized score test \eqn{((A^{-1} U)_j)^2 / V_{jj}} (Kent 1982;
		#   Boos 1992), and the likelihood-ratio and gradient statistics are
		#   multiplied by \eqn{(A^{-1})_{jj} / V_{jj}}, the scalar case of Kent's
		#   (1982) adjusted likelihood-ratio statistic. Under correct
		#   specification the factor tends to 1, so the robust tests agree with
		#   the model-based ones asymptotically. The robust statistics are
		#   bounded as the null value moves away from the estimate, so on small
		#   samples a robust likelihood-ratio or gradient interval may not be
		#   obtainable by inversion; it then falls back to the Wald interval with
		#   an \code{edi_lik_test_wald_fallback} warning. The Wald test and the
		#   Bartlett-corrected likelihood-ratio tests are not affected. Only
		#   classes listed below support \code{"robust"}; the others accept
		#   \code{"model"} only. Supported: \code{InferenceCountHurdlePoisson},
		#   \code{InferenceCountZeroInflatedPoisson}.
		#
		# @references Kent, J. T. (1982). "Robust properties of likelihood ratio
		#   tests." \emph{Biometrika}, 69(1), 19-27, \doi{10.1093/biomet/69.1.19}.
		#   Boos, D. D. (1992). "On generalized score tests." \emph{The American
		#   Statistician}, 46(4), 327-333, \doi{10.1080/00031305.1992.10475921}.
		#
		# @param likelihood_test_variance One of \code{"model"} or \code{"robust"}.
		#
		# @return The variance; stops when this object does not support it.
		check_likelihood_test_variance_private = function(likelihood_test_variance = EDI_LIKELIHOOD_TEST_VARIANCES){
			# v1.1.0-TODO-299 (plan §4c): the legal values are the edi_asymp(variance = ) schema's.
			likelihood_test_variance = edi_match_registry_choice(likelihood_test_variance, EDI_LIKELIHOOD_TEST_VARIANCES, "likelihood_test_variance")
			if (identical(likelihood_test_variance, "robust") && !isTRUE(private$supports_robust_likelihood_tests())) {
				edi_raise_unsupported_procedure_message(self, "robust_likelihood_tests", "robust_likelihood_tests_not_supported",
					paste0(class(self)[1], " does not support likelihood_test_variance = \"robust\". Supported values are: model"))
			}
			likelihood_test_variance
		},
		# @description Gets the asymptotic testing methods supported by this inference object.
		# @return A character vector of the testing types the call's test (\code{edi_asymp(test = )}) accepts for this object.
		get_supported_testing_types_private = function(){
			private$get_supported_testing_types_with_bartlett()
		},
		# @description Gets the information matrix preferences supported by this
		#   inference object for score tests and score confidence intervals
		#   (\code{"auto"}, plus \code{"observed"} and, where the class has the
		#   expected information, \code{"fisher"}). Wald standard errors, p-values and confidence intervals
		#   use the observed information by default (the Fisher hook at the MLE on request,
		#   DECISION-v1.1.0-TODO-313b; the negative Hessian of the
		#   log-likelihood at the MLE), the usual choice for Wald inference (Efron
		#   and Hinkley 1978) and what \code{MASS::polr()} and
		#   \code{ordinal::clm()} report; for a canonical-link GLM (logistic,
		#   Poisson) the observed and expected information coincide, so it is also
		#   what \code{glm()} reports. The information preference set with
		#   the call's \code{information} argument affects only score (Rao) tests and
		#   score confidence intervals; \code{"fisher"} (expected information) is
		#   the default there where the class supports it, \code{"observed"}
		#   otherwise. (DECISION-v1.1.0-TODO-311d / -311e / -311g: probit and the log- and identity-binomial
		#   classes follow the observed-information rule too.)
		# @return A character vector of the preferences the call's \code{information} argument accepts for this object.
		get_supported_information_preferences_private = function(){
			private$get_supported_information_preferences_impl()
		},
		# @description Computes the score two-sided p-value regardless of configured
		#   testing type. The score test evaluates the null-restricted fit and uses
		#   the configured information matrix preference (\code{"fisher"} by
		#   default where supported); Wald inference uses the observed
		#   information by default instead (DECISION-v1.1.0-TODO-313b). Compare with
		#   \code{compute_asymp_two_sided_pval()} for configured-test dispatch.
		# @param delta Null treatment effect.
		# @template return-asymp-two-sided-pval
		compute_score_two_sided_pval_private = function(delta = 0){
			# v1.0.7-TODO-221: a Wald-only instance refuses instead of computing the test.
			if (edi_testing_type_refuse(private, "score")) return(edi_testing_type_unsupported_na(self, private, "score", 1L))
			private$compute_score_two_sided_pval_impl(delta)
		},
		# @description Computes the score confidence interval regardless of configured
		#   testing type by inverting score-test p-values over candidate treatment
		#   effects, each with the configured information matrix preference
		#   (\code{"fisher"} by default where supported; Wald inference uses
		#   the observed information by default, DECISION-v1.1.0-TODO-313b). Compare with
		#   \code{compute_asymp_confidence_interval()} for configured-test
		#   dispatch.
		# @param alpha Significance level. Default 0.05.
		# @template return-asymp-confidence-interval
		compute_score_confidence_interval_private = function(alpha = 0.05){
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			if (edi_testing_type_refuse(private, "score")) return(edi_name_ci(edi_testing_type_unsupported_na(self, private, "score", 2L), alpha))
			edi_name_ci(private$compute_score_confidence_interval_impl(alpha), alpha)
		},
		# @description Computes the likelihood-ratio two-sided p-value regardless of
		#   configured testing type. This compares unrestricted and null-restricted
		#   fits at \code{delta}; subclasses may use a full, partial, quasi-, or
		#   composite likelihood as described in
		#   \code{\link[EDI:InferenceAsympLik]{InferenceAsympLik}}.
		# @param delta Null treatment effect.
		# @template return-asymp-two-sided-pval
		compute_lik_ratio_two_sided_pval_private = function(delta = 0){
			if (edi_testing_type_refuse(private, "lik_ratio")) return(edi_testing_type_unsupported_na(self, private, "lik_ratio", 1L))
			private$compute_lik_ratio_two_sided_pval_impl(delta)
		},
		# @description Computes the likelihood-ratio confidence interval regardless of
		#   configured testing type by inverting likelihood-ratio p-values over
		#   candidate treatment effects. Compare with score and gradient intervals
		#   in this class.
		# @param alpha Significance level. Default 0.05.
		# @template return-asymp-confidence-interval
		compute_lik_ratio_confidence_interval_private = function(alpha = 0.05){
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			if (edi_testing_type_refuse(private, "lik_ratio")) return(edi_name_ci(edi_testing_type_unsupported_na(self, private, "lik_ratio", 2L), alpha))
			edi_name_ci(private$compute_lik_ratio_confidence_interval_impl(alpha), alpha)
		},
		# @description Computes the approximate (Monte-Carlo) Bartlett-corrected likelihood-ratio
		# two-sided p-value regardless of configured testing type. Raises an error of class
		# \code{edi_unsupported_procedure_error} for subclasses that do not implement an approximate
		# Bartlett correction factor.
		#
		# The approximate Bartlett factor is estimated by Monte Carlo (e.g. the generic
		# \code{InferenceParamBootstrap} factor): \code{B} datasets are simulated under
		# the null-restricted fit at \code{delta} and refit to approximate
		# \code{E[LR | H0]}, the quantity a classical analytic Bartlett correction
		# targets exactly. The Monte-Carlo draws are seeded from this object's own
		# \code{seed} (see \code{set_seed()}), so repeated calls at the same
		# \code{delta} with the same \code{B} are reproducible; there is no separate
		# seed argument here.
		#
		# See \code{compute_lik_ratio_bartlett_exact_two_sided_pval()} for the
		# closed-form analytic counterpart (no simulation, no \code{B}).
		#
		# @param delta Null treatment effect. Default 0.
		# @param B Number of Monte-Carlo replicates used to estimate the Bartlett
		#   factor. Default 99.
		# @template return-asymp-two-sided-pval
		compute_lik_ratio_bartlett_approx_two_sided_pval_private = function(delta = 0, B = 99){
			# v1.0.7-TODO-138: say why instead of running into an unexplained NA.
			if (edi_bartlett_refuse_up_front(private, "lik_ratio_bartlett_approx")) {
				return(edi_bartlett_unsupported_na(self, private, "lik_ratio_bartlett_approx", 1L))
			}
			private$compute_lik_ratio_bartlett_approx_two_sided_pval_impl(delta, B = B)
		},
		# @description Computes the approximate (Monte-Carlo) Bartlett-corrected likelihood-ratio
		# confidence interval regardless of configured testing type. Returns
		# \code{c(NA_real_, NA_real_)} for subclasses that do not implement an
		# approximate Bartlett correction factor.
		#
		# See \code{compute_lik_ratio_bartlett_approx_two_sided_pval()} for what
		# \code{B} controls and how the Monte-Carlo seed is inherited from this
		# object's own \code{seed}. Each p-value evaluation during the
		# confidence-interval search re-simulates \code{B} replicates, so this can
		# be substantially more expensive than the p-value alone.
		#
		# @param alpha Significance level. Default 0.05.
		# @param B Number of Monte-Carlo replicates used to estimate the Bartlett
		#   factor. Default 99.
		# @template return-asymp-confidence-interval
		compute_lik_ratio_bartlett_approx_confidence_interval_private = function(alpha = 0.05, B = 99){
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			if (edi_bartlett_refuse_up_front(private, "lik_ratio_bartlett_approx")) {
				return(edi_name_ci(edi_bartlett_unsupported_na(self, private, "lik_ratio_bartlett_approx", 2L), alpha))
			}
			edi_name_ci(private$compute_lik_ratio_bartlett_approx_confidence_interval_impl(alpha, B = B), alpha)
		},
		# @description Computes the exact (closed-form analytic) Bartlett-corrected
		# likelihood-ratio two-sided p-value regardless of configured testing type.
		# Raises an error of class \code{edi_unsupported_procedure_error}, naming the
		# reason, for subclasses that do not implement an exact, bespoke analytic
		# Bartlett correction factor. Concrete families opt in
		# through \code{get_bartlett_factor_exact()}.
		#
		# Unlike \code{compute_lik_ratio_bartlett_approx_two_sided_pval()}, this path
		# involves no simulation and no Monte-Carlo replicate count.
		#
		# @param delta Null treatment effect. Default 0.
		# @template return-asymp-two-sided-pval
		compute_lik_ratio_bartlett_exact_two_sided_pval_private = function(delta = 0){
			# v1.0.7-TODO-138: say why instead of running into an unexplained NA.
			if (edi_bartlett_refuse_up_front(private, "lik_ratio_bartlett_exact")) {
				return(edi_bartlett_unsupported_na(self, private, "lik_ratio_bartlett_exact", 1L))
			}
			private$compute_lik_ratio_bartlett_exact_two_sided_pval_impl(delta)
		},
		# @description Computes the exact (closed-form analytic) Bartlett-corrected
		# likelihood-ratio confidence interval regardless of configured testing type.
		# Raises an error of class \code{edi_unsupported_procedure_error} for subclasses that do not
		# implement an exact, bespoke analytic Bartlett correction factor.
		#
		# @param alpha Significance level. Default 0.05.
		# @template return-asymp-confidence-interval
		compute_lik_ratio_bartlett_exact_confidence_interval_private = function(alpha = 0.05){
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			if (edi_bartlett_refuse_up_front(private, "lik_ratio_bartlett_exact")) {
				return(edi_name_ci(edi_bartlett_unsupported_na(self, private, "lik_ratio_bartlett_exact", 2L), alpha))
			}
			edi_name_ci(private$compute_lik_ratio_bartlett_exact_confidence_interval_impl(alpha), alpha)
		},
		# @description Computes "the best available" Bartlett-corrected likelihood-ratio
		# two-sided p-value regardless of configured testing type: uses the exact
		# (closed-form analytic) factor if this class implements one, otherwise
		# falls back to the approximate (Monte-Carlo) factor. Errors if the class
		# supports neither (see \code{supports_bartlett_likelihood_ratio_exact()}/
		# \code{supports_bartlett_likelihood_ratio_approx()}).
		#
		# This is a convenience entry point for callers who want a Bartlett-corrected
		# p-value without caring which mechanism produced it. \strong{Because exact and
		# approximate factors are computed differently} (deterministic closed form vs.
		# seeded Monte-Carlo simulation), \strong{the same call can silently start
		# returning different numeric results on a future package version} once a
		# family gains an exact implementation where previously only the
		# approximate path existed. Callers who need results stable across package
		# versions (e.g. for reproducibility or regression tests) should call
		# \code{compute_lik_ratio_bartlett_approx_two_sided_pval()} or
		# \code{compute_lik_ratio_bartlett_exact_two_sided_pval()} directly instead.
		#
		# @param delta Null treatment effect. Default 0.
		# @param B Number of Monte-Carlo replicates, used only when the exact factor
		#   is unavailable and the approximate factor is used instead. If explicitly
		#   supplied but the exact factor is used (so \code{B} has no effect), a
		#   warning is issued; \code{B} left at its default is silently ignored in
		#   that case. Default 99.
		# @template return-asymp-two-sided-pval
		compute_lik_ratio_bartlett_two_sided_pval_private = function(delta = 0, B = 99){
			private$compute_lik_ratio_bartlett_two_sided_pval_impl(delta, B = B, B_missing = missing(B))
		},
		# @description Computes "the best available" Bartlett-corrected likelihood-ratio
		# confidence interval regardless of configured testing type: uses the exact
		# (closed-form analytic) factor if this class implements one, otherwise
		# falls back to the approximate (Monte-Carlo) factor. Errors if the class
		# supports neither.
		#
		# See \code{compute_lik_ratio_bartlett_two_sided_pval()} for the exact-over-approx
		# selection rule, the \code{B}-ignored warning behavior, and why callers who
		# need version-to-version reproducibility should prefer the explicit
		# \code{_approx}/\code{_exact} methods instead.
		#
		# @param alpha Significance level. Default 0.05.
		# @param B Number of Monte-Carlo replicates, used only when the exact factor
		#   is unavailable and the approximate factor is used instead. Default 99.
		# @template return-asymp-confidence-interval
		compute_lik_ratio_bartlett_confidence_interval_private = function(alpha = 0.05, B = 99){
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			private$compute_lik_ratio_bartlett_confidence_interval_impl(alpha, B = B, B_missing = missing(B))
		},
		# @description Computes the gradient two-sided p-value regardless of configured testing type.
		# @param delta Null treatment effect.
		# @template return-asymp-two-sided-pval
		compute_gradient_two_sided_pval_private = function(delta = 0){
			if (edi_testing_type_refuse(private, "gradient")) return(edi_testing_type_unsupported_na(self, private, "gradient", 1L))
			private$compute_gradient_two_sided_pval_impl(delta)
		},
		# @description Computes the gradient confidence interval regardless of configured testing type.
		# @param alpha Significance level. Default 0.05.
		# @template return-asymp-confidence-interval
		compute_gradient_confidence_interval_private = function(alpha = 0.05){
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
			}
			if (edi_testing_type_refuse(private, "gradient")) return(edi_name_ci(edi_testing_type_unsupported_na(self, private, "gradient", 2L), alpha))
			edi_name_ci(private$compute_gradient_confidence_interval_impl(alpha), alpha)
		},
		likelihood_ci_max_abs = 10,
		# v1.1.0-TODO-299: the call's testing type, information preference and likelihood-test variance are
		# call-scoped (NULL outside a verb call): edi_enter_asymp_call_context() sets them for one call from its
		# resolved spec and restores them after; readers use edi_call_testing_type() /
		# edi_call_information_preference() / edi_call_likelihood_test_variance(), which give the defaults
		# ("wald", "auto", the class's likelihood_test_variance_default) outside a call.
		call_testing_type = NULL,
		call_information_preference = NULL,
		call_likelihood_test_variance = NULL,
		information_source_used = NULL,
		# v1.1.0-TODO-174: the class's default likelihood-test variance, "model" or "robust" (what
		# edi_asymp(variance = "auto") resolves to); a constant of the class, never written.
		likelihood_test_variance_default = "model",
		# v1.1.0-TODO-294 plan TODO-25: the classes of EDI_LIKELIHOOD_TEST_VARIANCE_PROPERTIES (inference_class_registry.R)
		# offer edi_asymp(variance = "robust") on the tests listed there.
		supports_robust_likelihood_tests = function(){
			length(edi_lik_variance_entry(class(self))$robust_tests) > 0L
		},

		compute_score_two_sided_pval_impl = function(delta){
			private$compute_likelihood_test_two_sided_pval(delta = delta, testing_type = "score")
		},
		compute_score_confidence_interval_impl = function(alpha){
			private$invert_test_pval_confidence_interval(alpha, testing_type = "score")
		},
		compute_gradient_two_sided_pval_impl = function(delta){
			private$compute_likelihood_test_two_sided_pval(delta = delta, testing_type = "gradient")
		},
		compute_gradient_confidence_interval_impl = function(alpha){
			private$invert_gradient_ci_bisection(alpha)
		},
		compute_lik_ratio_two_sided_pval_impl = function(delta){
			private$compute_likelihood_test_two_sided_pval(delta = delta, testing_type = "lik_ratio")
		},
		compute_lik_ratio_confidence_interval_impl = function(alpha){
			private$invert_lik_ratio_ci_newton(alpha)
		},
		compute_lik_ratio_bartlett_approx_two_sided_pval_impl = function(delta, B = 99){
			private$compute_likelihood_test_two_sided_pval(delta = delta, testing_type = "lik_ratio_bartlett_approx", bartlett_B = B)
		},
		compute_lik_ratio_bartlett_approx_confidence_interval_impl = function(alpha, B = 99){
			private$invert_test_pval_confidence_interval(alpha, testing_type = "lik_ratio_bartlett_approx", bartlett_B = B)
		},
		compute_lik_ratio_bartlett_exact_two_sided_pval_impl = function(delta){
			private$compute_likelihood_test_two_sided_pval(delta = delta, testing_type = "lik_ratio_bartlett_exact")
		},
		compute_lik_ratio_bartlett_exact_confidence_interval_impl = function(alpha){
			private$invert_test_pval_confidence_interval(alpha, testing_type = "lik_ratio_bartlett_exact")
		},
		warn_bartlett_B_ignored_by_exact = function(){
			warning(
				class(self)[1], " has an exact Bartlett correction factor for this class; ",
				"B is ignored (no simulation is performed).",
				call. = FALSE
			)
		},
		stop_bartlett_unsupported = function(){
			edi_stop_bartlett_unsupported(self)
		},
		compute_lik_ratio_bartlett_two_sided_pval_impl = function(delta, B = 99, B_missing = TRUE){
			if (isTRUE(private$supports_bartlett_likelihood_ratio_exact())) {
				if (!B_missing) private$warn_bartlett_B_ignored_by_exact()
				return(private$compute_lik_ratio_bartlett_exact_two_sided_pval_impl(delta))
			}
			if (isTRUE(private$supports_bartlett_likelihood_ratio_approx())) {
				return(private$compute_lik_ratio_bartlett_approx_two_sided_pval_impl(delta, B = B))
			}
			private$stop_bartlett_unsupported()
		},
		compute_lik_ratio_bartlett_confidence_interval_impl = function(alpha, B = 99, B_missing = TRUE){
			if (isTRUE(private$supports_bartlett_likelihood_ratio_exact())) {
				if (!B_missing) private$warn_bartlett_B_ignored_by_exact()
				return(private$compute_lik_ratio_bartlett_exact_confidence_interval_impl(alpha))
			}
			if (isTRUE(private$supports_bartlett_likelihood_ratio_approx())) {
				return(private$compute_lik_ratio_bartlett_approx_confidence_interval_impl(alpha, B = B))
			}
			private$stop_bartlett_unsupported()
		},


		# Base-class default implementation of the likelihood-test extension
		# point: returns NULL, meaning "no likelihood surface available" --
		# the score, likelihood-ratio, gradient, and Bartlett-corrected
		# testing paths in this class hierarchy all check this method's
		# return value first and fall back to (or error out of)
		# non-likelihood inference when it is NULL. Concrete subclasses that
		# actually back a likelihood-tested model override this to return a
		# list describing the likelihood surface at the fitted point,
		# consumed by InferenceExtInformationMatrix,
		# InferenceExtLikelihoodTestMemoization, and (optionally)
		# InferenceMixinOffOptimumLikelihoodEval. Concrete classes typically
		# include X, y, j, full_fit, fit_null(delta, start),
		# extract_start(fit), score(fit), observed_information(fit),
		# fisher_information(fit), and neg_loglik(fit) -- all evaluated at a
		# completed fit object, never at an arbitrary theta.
		#
		# Two additional fields are optional and independent of the above:
		# neg_loglik_at(theta) and information_at(theta, source) evaluate the
		# negative log-likelihood / information matrix at an arbitrary
		# parameter vector rather than a completed fit. Subclasses should
		# only add these if a genuine f(theta) native evaluator already
		# backs the *_information(fit) closures above (see e.g.
		# get_negbin_regression_hessian_cpp(X, y, theta) in
		# inference_count_negbin.R) -- never synthesize one via numerical
		# differentiation just to satisfy this contract. Classes that add
		# these two fields may splice in InferenceMixinOffOptimumLikelihoodEval
		# to get evaluate_penalized_neg_loglik_at() for free.
		#
		# Returns NULL in this base-class default; a list describing the
		# likelihood surface (see above) in overriding subclasses. This is a
		# private R6 method (an internal extension point, not part of the
		# public API), so it is documented as a plain comment rather than a
		# roxygen block -- roxygen2's R6 method-doc extraction only ever
		# looks at public_methods and can never attach a doc block to a
		# private method.
		get_likelihood_test_spec = function(){
			NULL
		},

		supports_likelihood_tests = function(){
			TRUE
		},

		supports_information_preference = function(){
			isTRUE(private$supports_likelihood_tests())
		},

		supports_observed_information = function(){
			isTRUE(private$supports_information_preference())
		},

		# Derived from the registry (v1.1.0-TODO-313): TRUE only when the class's Fisher hook is the
		# expected information (or equals it everywhere by theory) and nothing withholds it
		# (edi_information_offers_fisher(), EDI_INFERENCE_INFORMATION_PROVENANCE). Never overridden per class.
		supports_fisher_information = function(){
			edi_information_offers_fisher(class(self))
		},

		# Whether this class exposes an approximate (Monte-Carlo) Bartlett-corrected
		# likelihood-ratio test/CI via get_bartlett_factor_approx(). Default FALSE;
		# InferenceParamBootstrap overrides this to delegate to
		# supports_lik_ratio_param_bootstrap().
		supports_bartlett_likelihood_ratio_approx = function(){
			FALSE
		},

		# Monte-Carlo estimate of the Bartlett correction factor c(delta), such that
		# LR_B(delta) = LR(delta) / c(delta) is referred to chi-square(1). B controls
		# the number of null-simulated replicates (ignored by classes that don't
		# simulate). Default NULL (unimplemented).
		get_bartlett_factor_approx = function(spec, delta, full_fit, null_fit, B = 99){
			NULL
		},

		# Whether this class exposes an exact (closed-form analytic) Bartlett-corrected
		# likelihood-ratio test/CI via get_bartlett_factor_exact(). Default FALSE;
		# individual families opt in once their bespoke analytic factor is derived.
		supports_bartlett_likelihood_ratio_exact = function(){
			FALSE
		},

		# Closed-form analytic Bartlett correction factor c(delta) (e.g. a
		# Cordeiro-style GLM correction). No simulation, no replicate count.
		# Default NULL (unimplemented).
		get_bartlett_factor_exact = function(spec, delta, full_fit, null_fit){
			NULL
		},

		get_supported_testing_types_impl = function(){
			if (isTRUE(private$supports_likelihood_tests())) {
				c("wald", EDI_LIKELIHOOD_SIGNED_ROOT_TESTING_TYPES)
			} else {
				"wald"
			}
		},

		# Wraps get_supported_testing_types_impl() to conditionally append the
		# Bartlett testing types. Kept as a separate wrapper (rather than folded
		# into get_supported_testing_types_impl() itself) because many concrete
		# and abstract subclasses across the codebase override
		# get_supported_testing_types_impl() directly with a hard-coded vector;
		# appending here means those overrides don't each need to be touched to
		# pick up Bartlett support.
		#
		# Estimand-aware (marginal_estimand_report.md TODO-6): a class composing
		# both LikelihoodTests and MarginalEstimand has no single coefficient to
		# profile once switched off the conditional estimand -- fixed_idx-style
		# constrained refits (score/gradient/lik_ratio/Bartlett) do not apply, so
		# the supported set shrinks to Wald-via-delta-method only. Checked via
		# self$supports("marginal_estimand") -- the sanctioned capability query,
		# not a private-method-name probe (Source Invariant #19 bans
		# has_private_method()-based semantic classification) -- so classes that
		# do not compose MarginalEstimand pay no cost and see no behavior change.
		get_supported_testing_types_with_bartlett = function(){
			if (isTRUE(self$supports("marginal_estimand")) &&
					!identical(edi_effective_estimand(private), "conditional")) {
				return("wald")
			}
			types = private$get_supported_testing_types_impl()
			if (isTRUE(private$supports_bartlett_likelihood_ratio_approx())) {
				types = c(types, "lik_ratio_bartlett_approx")
			}
			if (isTRUE(private$supports_bartlett_likelihood_ratio_exact())) {
				types = c(types, "lik_ratio_bartlett_exact")
			}
			unique(types)
		},

		get_supported_information_preferences_impl = function(){
			if (isTRUE(private$supports_information_preference())) {
				edi_information_preferences(private$supports_fisher_information())
			} else {
				"auto"
			}
		},

		# What "auto" resolves to: the first source the class offers in
		# EDI_INFORMATION_CLASS_DEFAULT_ORDER (v1.1.0-TODO-313).
		get_default_information_source = function(){
			edi_information_class_default(private$supports_fisher_information(), private$supports_observed_information())
		},

		normalize_testing_type = function(testing_type){
			if (length(testing_type) != 1L) testing_type = testing_type[1L]
			testing_type = tolower(as.character(testing_type))
			switch(
				testing_type,
				wald = "wald",
				score = "score",
				gradient = "gradient",
				lr = "lik_ratio",
				lrt = "lik_ratio",
				lik_ratio = "lik_ratio",
				likelihood_ratio = "lik_ratio",
				lik_ratio_bartlett_approx = "lik_ratio_bartlett_approx",
				lr_bartlett_approx = "lik_ratio_bartlett_approx",
				lrb_approx = "lik_ratio_bartlett_approx",
				bartlett_approx = "lik_ratio_bartlett_approx",
				lik_ratio_bartlett_exact = "lik_ratio_bartlett_exact",
				lr_bartlett_exact = "lik_ratio_bartlett_exact",
				lrb_exact = "lik_ratio_bartlett_exact",
				bartlett_exact = "lik_ratio_bartlett_exact",
				# v1.0.6-TODO-225: the design-conservative Bartlett option of the classes
				# that combine a model test with a design Wald test (see edi_asymp(test = )).
				lik_ratio_bartlett_approx_design_conservative = "lik_ratio_bartlett_approx_design_conservative",
				{
					# v1.0.7-TODO-138: name only the types this object accepts (what
					# edi_asymp(test = ) would then allow), not every type any class has.
					supported = tryCatch(private$get_supported_testing_types_with_bartlett(), error = function(e) NULL)
					if (!is.character(supported) || !length(supported)) supported = EDI_LIKELIHOOD_TESTING_TYPES
					stop(class(self)[1L], ": testing_type = \"", testing_type, "\" is not recognized. ",
						"Supported values are: ", paste(supported, collapse = ", "), call. = FALSE)
				}
			)
		},
		normalize_information_preference = function(information_preference){
			if (length(information_preference) != 1L) information_preference = information_preference[1L]
			information_preference = tolower(as.character(information_preference))
			switch(
				information_preference,
				auto = "auto",
				fisher = "fisher",
				observed = "observed",
				obs = "observed",
				stop("information_preference must be one of: auto, fisher, observed", call. = FALSE)
			)
		}
	))
)

# ---- the call's asymptotic context (v1.1.0-TODO-299) --------------------------------------------------
# The testing type, the information preference and the likelihood-test variance are per-call spec arguments
# (edi_asymp(test = , information = , variance = ), edi_wald(information = )), resolved by edi_resolve_spec().
# They reach the private implementations as a call-scoped context (the private$rand_call_shift pattern), not
# as arguments: the asymptotic dispatch reads them in ~30 classes' compute_asymp_*_private() overrides and in
# helpers far below them (CI inversion, the likelihood-test memo, the information matrix), whose 1.0.x
# signatures (delta) / (alpha) are harvested into the class-support table's method_defaults; threading an
# argument would change those formals. The context is NULL outside a verb call.

#' Whether an object carries the asymptotic call context (the likelihood tier, InferenceAsympLik).
#' @keywords internal
#' @noRd
edi_has_asymp_call_context = function(private) is.function(private$get_supported_testing_types_with_bartlett)

#' The testing type of the current call ("wald" outside a call).
#' @keywords internal
#' @noRd
edi_call_testing_type = function(private) private$call_testing_type %||% "wald"

#' The information preference of the current call ("auto" outside a call).
#' @keywords internal
#' @noRd
edi_call_information_preference = function(private) private$call_information_preference %||% "auto"

#' The likelihood-test variance of the current call (the class default outside a call).
#' @keywords internal
#' @noRd
edi_call_likelihood_test_variance = function(private) {
	private$call_likelihood_test_variance %||% private$likelihood_test_variance_default %||% EDI_LIKELIHOOD_TEST_VARIANCES[1L]
}

#' Enter a call's asymptotic context on an object: each non-NULL argument that differs from the value in
#' effect is checked by the class (check_*_private(): normalization, support, the class's own preconditions)
#' and set for the call. Returns a function that restores the previous context, or NULL when nothing was
#' set. Objects without the likelihood tier carry no context (a no-op). The order is the 1.0.x setters'
#' (information preference, then testing type).
#' @keywords internal
#' @noRd
edi_enter_asymp_call_context = function(private, testing_type = NULL, information_preference = NULL, likelihood_test_variance = NULL) {
	if (!edi_has_asymp_call_context(private)) return(NULL)
	prev = list(call_information_preference = private$call_information_preference, call_testing_type = private$call_testing_type,
		call_likelihood_test_variance = private$call_likelihood_test_variance)
	changed = character()
	enter = function(field, target, current, check) {
		if (is.null(target) || identical(current, target)) return(invisible(NULL))
		v = check(target)
		changed <<- c(changed, field)
		assign(field, v, envir = private)
		invisible(NULL)
	}
	ok = FALSE
	on.exit(if (!ok) for (f in changed) assign(f, prev[[f]], envir = private), add = TRUE)
	enter("call_information_preference", information_preference, edi_call_information_preference(private), private$check_information_preference_private)
	enter("call_testing_type", testing_type, edi_call_testing_type(private), private$check_testing_type_private)
	enter("call_likelihood_test_variance", likelihood_test_variance, edi_call_likelihood_test_variance(private), private$check_likelihood_test_variance_private)
	ok = TRUE
	if (!length(changed)) return(NULL)
	function() for (f in changed) assign(f, prev[[f]], envir = private)
}

#' What the likelihood-test memo (cached_values$likelihood_test_eval_cache, keyed by testing type and
#' delta) was computed under besides those: the information preference and the likelihood-test variance in
#' effect. get_likelihood_test_eval_cache() drops the memo when this changes (as the 1.0.x setters cleared it).
#' @keywords internal
#' @noRd
edi_likelihood_test_cache_context = function(private) {
	if (!edi_has_asymp_call_context(private)) return(NULL)
	c(information = edi_call_information_preference(private), variance = edi_call_likelihood_test_variance(private))
}

edi_likelihood_asymp_ci = function(private, alpha, wald,
		unsupported = stop("Unsupported testing_type: ", edi_call_testing_type(private)),
		lik_ratio = private$compute_lik_ratio_confidence_interval_impl(alpha),
		score = private$compute_score_confidence_interval_impl(alpha),
		gradient = private$compute_gradient_confidence_interval_impl(alpha)) {
	switch(
		edi_call_testing_type(private),
		wald = wald,
		score = score,
		gradient = gradient,
		lik_ratio = lik_ratio,
		lik_ratio_bartlett_approx = private$compute_lik_ratio_bartlett_approx_confidence_interval_impl(alpha),
		lik_ratio_bartlett_exact = private$compute_lik_ratio_bartlett_exact_confidence_interval_impl(alpha),
		unsupported
	)
}

edi_likelihood_asymp_pval = function(private, delta, wald,
		unsupported = stop("Unsupported testing_type: ", edi_call_testing_type(private))) {
	switch(
		edi_call_testing_type(private),
		wald = wald,
		score = private$compute_score_two_sided_pval_impl(delta),
		gradient = private$compute_gradient_two_sided_pval_impl(delta),
		lik_ratio = private$compute_lik_ratio_two_sided_pval_impl(delta),
		lik_ratio_bartlett_approx = private$compute_lik_ratio_bartlett_approx_two_sided_pval_impl(delta),
		lik_ratio_bartlett_exact = private$compute_lik_ratio_bartlett_exact_two_sided_pval_impl(delta),
		unsupported
	)
}

edi_stacked_likelihood_ci = function(private, alpha, fit, ...) {
	if (should_run_asserts()) {
		assert_open_unit_interval(alpha)
	}
	edi_likelihood_asymp_ci(private, alpha, {
		force(fit)
		private$compute_z_or_t_ci_from_s_and_df(alpha)
	}, ...)
}

# InferenceAsympLik's private stop_bartlett_unsupported(), as a function so an override that adds a precondition
# (InferenceSurvivalCoxPHRegr) can raise the same error without reading another generator's private methods.
edi_stop_bartlett_unsupported = function(self){
	stop(
		class(self)[1], " does not support Bartlett-corrected likelihood-ratio inference ",
		"(neither an exact nor an approximate factor is implemented). ",
		"See supports_bartlett_likelihood_ratio_exact() / supports_bartlett_likelihood_ratio_approx().",
		call. = FALSE
	)
}

# Refs: v1.0.7-TODO-221
#' Whether a direct score / lik_ratio / gradient call should be refused.
#'
#' The public \code{compute_score_*()},
#' \code{compute_lik_ratio_*()} and \code{compute_gradient_*()} methods ran the
#' shared likelihood-test machinery whatever \code{get_supported_testing_types()}
#' said, so a Wald-only class that composes the likelihood-test component
#' returned results it does not offer (\code{InferenceIncidModifiedPoisson}: tests
#' of the Poisson working model with its model-based variance, not the
#' sandwich variance the class reports; \code{InferencePropFractionalLogit}: an
#' NA p-value next to a "score" interval equal to the Wald one). TRUE when the
#' instance's supported testing types are known and lack \code{testing_type}.
#'
#' On left- or interval-censored data (\code{has_general_censoring}) a class
#' keeps its own, more specific refusal, raised further down the call
#' (\code{InferenceSurvivalCoxPHRegr} stops with "Cox partial-likelihood
#' inference is not supported for left-/interval-censored survival data"), as
#' \code{edi_bartlett_refuse_up_front()} does for the Bartlett methods.
#'
#' @keywords internal
#' @noRd
edi_testing_type_refuse = function(private, testing_type) {
	if (isTRUE(private$has_general_censoring)) return(FALSE)
	supported = tryCatch(private$get_supported_testing_types_with_bartlett(), error = function(e) NULL)
	is.character(supported) && length(supported) > 0L && !(testing_type %in% supported)
}

#' Refuse a score / lik_ratio / gradient call the class does not offer (see \code{edi_testing_type_refuse()}).
#'
#' Owner ruling 2026-12-03: a testing type the class never supports is a programming mistake, so this raises an
#' error of class \code{edi_unsupported_procedure_error} (also \code{edi_unsupported_procedure} and
#' \code{edi_lik_test_unavailable}), with fields \code{testing_type}, \code{reason} and \code{procedure}. It used
#' to warn and return \code{NA}. The name is kept for its callers; it never returns.
#'
#' @keywords internal
#' @noRd
edi_testing_type_unsupported_na = function(self, private, testing_type, len = 1L) {
	supported = tryCatch(private$get_supported_testing_types_with_bartlett(), error = function(e) character())
	reason = paste0(testing_type, "_test_not_supported")
	private$cached_values$unsupported_procedure_reason = reason
	stop(structure(
		class = c("edi_unsupported_procedure_error", "edi_unsupported_procedure", "edi_lik_test_unavailable", "error", "condition"),
		list(
			message = paste0(
				class(self)[1L], " does not support the ", testing_type, " test (supported testing types: ",
				paste(supported, collapse = ", "), ") (unsupported procedure, reason \"", reason, "\")."
			),
			call = NULL,
			testing_type = testing_type,
			procedure = testing_type,
			reason = reason,
			inference_class = class(self)[1L]
		)
	))
}
