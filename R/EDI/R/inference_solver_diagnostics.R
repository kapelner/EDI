# Solver diagnostics: the shared fit classifier and the SolverDiagnostics component
# (optimizer_diagnostics_report.md TODO-3, v1.1.0-TODO-3).
#
# edi_classify_fit() turns a native fit's result list (converged, hit_iteration_cap, gradient_norm,
# b, the information matrix, ssq_b_j) into a verdict, a fixed reason code, a taxonomy category and
# the fit-diagnostic schema of public_diagnostics_api_spec.md ("Expected fit diagnostic schema").
# edi_classify_optim_result() does the same for a stats::optim() result. A policy
# (edi_fit_usability_policy()) holds the per-class acceptance rule, so each adopting class keeps its
# exact pre-existing verdicts: the KK conditional-logit default, and the stereotype-logit policy
# (no iteration-cap or gradient check, optional information, correlation-scaled conditioning, the
# loading-boundary reduction).
#
# Reason strings (owner ruling 2026-12-13, DECISION-v1.1.0-TODO-3a): a class's non-estimable reason
# is "<family prefix>_<code>", the code taken from EDI_SOLVER_DIAGNOSTIC_CODES.
#
# Classification is cheap: it reuses the information the kernel returned (a Cholesky and rcond on a
# p x p matrix) and never refits or decomposes anything the acceptance check did not already need.

# Fixed reason codes -> taxonomy category (optimizer_diagnostics_report.md "Failure Taxonomy").
#' @keywords internal
#' @noRd
EDI_SOLVER_DIAGNOSTIC_CODES = c(
	fit_unavailable = "fit_unavailable",
	not_converged = "not_converged",
	iteration_cap_reached = "iteration_cap",
	gradient_norm_nonfinite = "not_converged",
	coefficients_nonfinite = "nonfinite_estimate",
	extreme_treatment_coefficient = "separation",
	loading_boundary_treatment_only = "separation",
	information_unavailable = "information_unavailable",
	information_not_positive_definite = "near_singular_information",
	information_ill_conditioned = "near_singular_information",
	treatment_variance_unavailable = "standard_error_unavailable",
	simplex_degenerate = "simplex_degenerate",
	optimizer_error = "optimizer_error",
	optimizer_warning = "optimizer_warning"
)

#' A fit-acceptance policy for edi_classify_fit().
#'
#' Defaults are the KK conditional-logit rule (InferenceIncidKKCondLogitOneLik's former
#' assess_combined_fit()).
#'
#' @param max_abs_treatment_coef Separation ceiling on |b[j_treat]|.
#' @param require_iteration_cap_clear Reject a fit whose \code{hit_iteration_cap} is not \code{FALSE}.
#' @param require_finite_gradient Reject a fit whose \code{gradient_norm} is not finite.
#' @param check_all_coefficients Require every entry of \code{b} to be finite (else only the treatment
#'   coefficient, and only when the treatment is checked).
#' @param information_required Reject a fit with no information matrix (else skip the information
#'   checks when it is absent).
#' @param check_information_dimension Require the information to be \code{length(b)} square.
#' @param conditioning \code{"raw"}: Cholesky and \code{rcond()} of the free information;
#'   \code{"correlation"}: of its correlation scaling, so units do not count as dependence.
#' @param reduce_information \code{NULL} or \code{function(information, mod)} applied to the
#'   unconstrained fit's free information; returns a matrix, or a reason code to reject.
#' @param information_fields Fields read, in order, for the information matrix (the first non-NULL).
#' @param variance_fields Fields read, in order, for the treatment variance.
#' @param variance_from_information Derive a missing variance from the accepted information.
#' @keywords internal
#' @noRd
edi_fit_usability_policy = function(max_abs_treatment_coef = Inf, require_iteration_cap_clear = TRUE,
		require_finite_gradient = TRUE, check_all_coefficients = TRUE, information_required = TRUE,
		check_information_dimension = TRUE, conditioning = c("raw", "correlation"),
		reduce_information = NULL, information_fields = c("fisher_information", "XtWX", "information"),
		variance_fields = "ssq_b_j", variance_from_information = TRUE){
	list(
		max_abs_treatment_coef = max_abs_treatment_coef,
		require_iteration_cap_clear = isTRUE(require_iteration_cap_clear),
		require_finite_gradient = isTRUE(require_finite_gradient),
		check_all_coefficients = isTRUE(check_all_coefficients),
		information_required = isTRUE(information_required),
		check_information_dimension = isTRUE(check_information_dimension),
		# match.arg() with its common answers short-cut: the policy is built on every classification.
		conditioning = if (identical(conditioning, "raw") || identical(conditioning, c("raw", "correlation"))) "raw" else
			if (identical(conditioning, "correlation")) "correlation" else match.arg(conditioning, c("raw", "correlation")),
		reduce_information = reduce_information,
		information_fields = as.character(information_fields),
		variance_fields = as.character(variance_fields),
		variance_from_information = isTRUE(variance_from_information)
	)
}

.edi_scalar_or_na = function(x, type = as.numeric){
	v = suppressWarnings(type(x)[1L])
	if (length(v) == 0L) NA else v
}

#' Classify a native fit.
#'
#' @param mod The kernel's result list, or \code{NULL}.
#' @param j_treat 1-based position of the treatment coefficient in \code{mod$b}.
#' @param policy From \code{edi_fit_usability_policy()}.
#' @param require_variance Reject when no finite positive treatment variance is available.
#' @param check_treatment Apply the separation ceiling (\code{FALSE} for a fixed-null fit, whose
#'   treatment coefficient is the caller's null value).
#' @param fixed_idx Parameters held fixed in the fit; excluded (with any parameters left
#'   unidentified by excluding them) from the positive-definiteness and conditioning checks.
#' @param require_information_pd Run the positive-definiteness and conditioning checks.
#' @param optimizer Optional optimizer label recorded in the diagnostics.
#' @return \code{list(usable, reason, category, severity, variance, diagnostics)}: \code{reason} is a
#'   code from \code{EDI_SOLVER_DIAGNOSTIC_CODES} (\code{NA} when usable); \code{diagnostics} is the
#'   public fit-diagnostic schema.
#' @keywords internal
#' @noRd
edi_classify_fit = function(mod, j_treat, policy = edi_fit_usability_policy(), require_variance = FALSE,
		check_treatment = TRUE, fixed_idx = NULL, require_information_pd = TRUE, optimizer = NULL){
	# v1.1.0-TODO-3: the checks and the matrix work run in edi_classify_fit_core_cpp()
	# (src/_helper_functions.cpp), which reads the fit's fields itself and calls the policy's
	# reduce_information hook back.
	cls = edi_classify_fit_core_cpp(mod, NULL, j_treat, policy, require_variance, check_treatment, fixed_idx,
		require_information_pd, optimizer, EDI_SOLVER_DIAGNOSTIC_CODES)
	if (is.null(cls)) cls = .edi_classify_fit_coerced(mod, j_treat, policy, require_variance, check_treatment,
		fixed_idx, require_information_pd, optimizer)
	# DECISION-v1.1.0-TODO-325: the Newton decrement (gradient in standard-error units) the shared optimizers
	# reached, and whether the fit was accepted on the rounding-plateau rule; NA when the kernel does not report it.
	if (is.list(cls$diagnostics)) {
		cls$diagnostics$newton_decrement = if (is.list(mod)) .edi_scalar_or_na(mod$newton_decrement) else NA_real_
		cls$diagnostics$decrement_plateau = if (is.list(mod)) .edi_scalar_or_na(mod$decrement_plateau, as.logical) else NA
	}
	cls
}

# The rare path: the fit is not a plain list, or a field is not a plain logical / integer / double
# vector (a string, factor, data frame, ...). Coerce every field the way base R does, then classify.
.edi_classify_fit_coerced = function(mod, j_treat, policy, require_variance, check_treatment, fixed_idx,
		require_information_pd, optimizer){
	information = NULL
	for (field in policy$information_fields) if (!is.null(information <- mod[[field]])) break
	if (!is.null(information)) {
		information = tryCatch(as.matrix(information), error = function(e) NULL)
		information = if (is.null(information) || !(is.numeric(information) || is.logical(information))) {
			matrix(0, 0L, 0L) # rejected as information_unavailable, as any(!is.finite()) would
		} else {
			matrix(as.double(information), nrow(information), ncol(information))
		}
	}
	variance = NULL
	for (field in policy$variance_fields) if (!is.null(variance <- mod[[field]])) break
	converged = mod$converged
	hit_iteration_cap = mod$hit_iteration_cap
	fields = list(
		b = suppressWarnings(as.numeric(mod$b)),
		converged = isTRUE(converged),
		hit_iteration_cap = !identical(hit_iteration_cap, FALSE),
		gradient_norm = .edi_scalar_or_na(mod$gradient_norm),
		iterations = .edi_scalar_or_na(mod$num_iter %||% mod$iterations, as.integer),
		min_eigenvalue = .edi_scalar_or_na(mod$min_eigenvalue_information),
		boundary_hit = .edi_scalar_or_na(mod$variance_boundary_hit, as.logical),
		information = information,
		variance = if (is.null(variance)) NULL else .edi_scalar_or_na(variance)
	)
	cls = edi_classify_fit_core_cpp(mod, fields, suppressWarnings(as.integer(j_treat)[1L]), policy,
		require_variance, check_treatment, if (is.null(fixed_idx)) NULL else suppressWarnings(as.integer(fixed_idx)),
		require_information_pd, optimizer, EDI_SOLVER_DIAGNOSTIC_CODES)
	if (!is.null(mod)) {
		cls$diagnostics$converged = .edi_scalar_or_na(converged, as.logical)
		cls$diagnostics$hit_iteration_cap = .edi_scalar_or_na(hit_iteration_cap, as.logical)
	}
	cls
}

#' The KK conditional-logit verdict as list(usable, reason, variance) (optimizer_diagnostics_report.md
#' TODO-2); kept as the narrow interface InferenceIncidKKCondLogitOneLik calls.
#' @keywords internal
#' @noRd
edi_assess_fit_usability = function(mod, j_treat, max_abs_treatment_coef = Inf, require_variance = FALSE,
		check_treatment = TRUE, fixed_idx = NULL){
	cls = edi_classify_fit(mod, j_treat, edi_fit_usability_policy(max_abs_treatment_coef = max_abs_treatment_coef),
		require_variance = require_variance, check_treatment = check_treatment, fixed_idx = fixed_idx)
	list(usable = cls$usable, reason = cls$reason, variance = cls$variance, classification = cls)
}

#' Classify a stats::optim() result: its convergence code (0 ok, 1 iteration limit, 10 degenerate
#' Nelder-Mead simplex, 51 warning, 52 error) mapped into the same taxonomy as native fits.
#'
#' @param opt The list stats::optim() returned, or \code{NULL} (an error).
#' @param optimizer The method name.
#' @return Same shape as \code{edi_classify_fit()}.
#' @keywords internal
#' @noRd
edi_classify_optim_result = function(opt, optimizer = NULL){
	code = if (is.null(opt)) NA_integer_ else .edi_scalar_or_na(opt$convergence, as.integer)
	reason = if (is.null(opt) || !is.finite(code)) "fit_unavailable" else switch(as.character(code),
		"0" = NA_character_,
		"1" = "iteration_cap_reached",
		"10" = "simplex_degenerate",
		"51" = NA_character_,
		"52" = "optimizer_error",
		"optimizer_error")
	if (!is.null(opt) && !all(is.finite(suppressWarnings(as.numeric(opt$par))))) reason = "coefficients_nonfinite"
	if (!is.null(opt) && !is.finite(suppressWarnings(as.numeric(opt$value)[1L]))) reason = "coefficients_nonfinite"
	usable = is.na(reason)
	warned = usable && identical(code, 51L)
	category = if (!usable) unname(EDI_SOLVER_DIAGNOSTIC_CODES[reason]) else if (warned) "optimizer_warning" else NA_character_
	severity = if (!usable) "failure" else if (warned) "warning" else "ok"
	par = if (is.null(opt)) numeric(0) else suppressWarnings(as.numeric(opt$par))
	par = par[is.finite(par)]
	counts = if (is.null(opt)) NULL else opt$counts
	list(
		usable = usable,
		reason = reason,
		category = category,
		severity = severity,
		variance = NA_real_,
		diagnostics = list(
			converged = if (is.null(opt) || !is.finite(code)) NA else identical(code, 0L),
			hit_iteration_cap = if (is.null(opt) || !is.finite(code)) NA else identical(code, 1L),
			iterations = if (is.null(counts)) NA_integer_ else .edi_scalar_or_na(counts[1L], as.integer),
			gradient_norm = NA_real_,
			information_min_eigenvalue = NA_real_,
			information_condition_number = NA_real_,
			coefficient_abs_max = if (length(par)) max(abs(par)) else NA_real_,
			boundary_hit = NA,
			boundary_type = NULL,
			optimizer = optimizer,
			optimizer_code = code,
			diagnostic_category = category,
			diagnostic_severity = severity
		)
	)
}

#' Solver Diagnostics
#'
#' @name InferenceSolverDiagnostics
#' @description Component that records how the reported model fit ended: whether the optimizer
#'   converged, the terminal gradient norm, the conditioning of the information matrix, the largest
#'   coefficient, and a classification of any failure (separation, iteration cap, near-singular
#'   information, and so on). Only the fit behind the reported estimate is recorded; the refits run
#'   inside randomization, bootstrap and confidence-interval searches are not.
#' @keywords internal
InferenceSolverDiagnostics = R6::R6Class("InferenceSolverDiagnostics",
	lock_objects = FALSE,
	public = list(
		#' @description Returns diagnostics for the model fit behind the most recent estimate.
		#' @return \code{NULL} before any fit. Otherwise a named list with one entry per recorded fit
		#'   (\code{fit} for the main fit), each a list with fields \code{converged},
		#'   \code{hit_iteration_cap}, \code{iterations}, \code{gradient_norm},
		#'   \code{information_min_eigenvalue}, \code{information_condition_number},
		#'   \code{coefficient_abs_max}, \code{boundary_hit}, \code{boundary_type}, \code{optimizer},
		#'   \code{optimizer_code}, \code{newton_decrement} (the gradient in standard-error units at the
		#'   returned estimate, which a converged fit keeps at or below the object's
		#'   \code{get_convergence_tol()}), \code{decrement_plateau} (\code{TRUE} when the fit was accepted
		#'   because rounding stopped progress above that tolerance, at most \code{1e-4}),
		#'   \code{diagnostic_category} and \code{diagnostic_severity}
		#'   (\code{"ok"}, \code{"warning"} or \code{"failure"}). A field the fit does not report is
		#'   \code{NA}. When the fit failed, \code{diagnostic_category} says how: for example
		#'   \code{"separation"} (the treatment coefficient diverged beyond the class's ceiling; reported
		#'   whether or not the optimizer converged, since a diverging fit usually stops unconverged),
		#'   \code{"near_singular_information"} (a moderate estimate whose standard error is not usable),
		#'   \code{"iteration_cap"} or \code{"not_converged"} (a fit that stopped short of the maximum with
		#'   a treatment coefficient within the ceiling).
		get_last_fit_diagnostics = function(){
			private$cached_values$solver_diagnostics
		}
	),
	private = list(
		# Record a classification (edi_classify_fit() / edi_classify_optim_result()) under `role`.
		# Skipped while a resampling operation runs, so draws never overwrite the reported fit's entry.
		solver_diagnostics_record = function(classification, role = "fit"){
			if (!is.null(private$active_resampling_operation) || is.null(classification)) return(invisible(classification))
			diagnostics = private$cached_values$solver_diagnostics
			if (!is.list(diagnostics)) diagnostics = list()
			diagnostics[[role]] = classification$diagnostics
			private$cached_values$solver_diagnostics = diagnostics
			invisible(classification)
		},
		# The class's non-estimable reason for a rejected classification: "<prefix>_<code>"
		# (DECISION-v1.1.0-TODO-3a).
		solver_nonestimable_reason = function(prefix, classification){
			paste0(prefix, "_", classification$reason %||% "fit_unavailable")
		}
	)
)
