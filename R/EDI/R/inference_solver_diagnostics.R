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
		conditioning = match.arg(conditioning),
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
	reciprocal_condition = NA_real_
	b = if (is.null(mod)) numeric(0) else suppressWarnings(as.numeric(mod$b))
	result = function(reason, variance = NA_real_){
		usable = is.na(reason)
		boundary_hit = if (is.null(mod)) NA else .edi_scalar_or_na(mod$variance_boundary_hit, as.logical)
		category = if (usable) {
			if (isTRUE(boundary_hit)) "variance_boundary" else NA_character_
		} else unname(EDI_SOLVER_DIAGNOSTIC_CODES[reason])
		severity = if (!usable) "failure" else if (isTRUE(boundary_hit)) "warning" else "ok"
		finite_b = b[is.finite(b)]
		list(
			usable = usable,
			reason = reason,
			category = category,
			severity = severity,
			variance = variance,
			diagnostics = list(
				converged = if (is.null(mod)) NA else .edi_scalar_or_na(mod$converged, as.logical),
				hit_iteration_cap = if (is.null(mod)) NA else .edi_scalar_or_na(mod$hit_iteration_cap, as.logical),
				iterations = if (is.null(mod)) NA_integer_ else .edi_scalar_or_na(mod$num_iter %||% mod$iterations, as.integer),
				gradient_norm = if (is.null(mod)) NA_real_ else .edi_scalar_or_na(mod$gradient_norm),
				information_min_eigenvalue = if (is.null(mod)) NA_real_ else .edi_scalar_or_na(mod$min_eigenvalue_information),
				information_condition_number = if (is.finite(reciprocal_condition) && reciprocal_condition > 0) 1 / reciprocal_condition else NA_real_,
				coefficient_abs_max = if (length(finite_b)) max(abs(finite_b)) else NA_real_,
				boundary_hit = boundary_hit,
				boundary_type = if (isTRUE(boundary_hit)) "variance_component" else NULL,
				optimizer = optimizer,
				optimizer_code = NA_integer_,
				diagnostic_category = category,
				diagnostic_severity = severity
			)
		)
	}

	if (is.null(mod)) return(result("fit_unavailable"))
	if (!isTRUE(mod$converged)) return(result("not_converged"))
	if (policy$require_iteration_cap_clear && !identical(mod$hit_iteration_cap, FALSE)) return(result("iteration_cap_reached"))
	if (policy$require_finite_gradient) {
		gradient_norm = suppressWarnings(as.numeric(mod$gradient_norm)[1L])
		if (length(gradient_norm) == 0L || !is.finite(gradient_norm)) return(result("gradient_norm_nonfinite"))
	}

	j_treat = suppressWarnings(as.integer(j_treat)[1L])
	if (policy$check_all_coefficients) {
		if (!is.finite(j_treat) || j_treat < 1L || j_treat > length(b) || any(!is.finite(b))) {
			return(result("coefficients_nonfinite"))
		}
	}
	if (check_treatment) {
		beta = if (is.finite(j_treat) && j_treat >= 1L && j_treat <= length(b)) b[j_treat] else NA_real_
		if (!is.finite(beta)) return(result("coefficients_nonfinite"))
		if (abs(beta) > policy$max_abs_treatment_coef) return(result("extreme_treatment_coefficient"))
	}

	information = NULL
	for (field in policy$information_fields) {
		if (!is.null(mod[[field]])) {
			information = mod[[field]]
			break
		}
	}
	chol_information_free = NULL
	free_idx = integer(0)
	if (is.null(information)) {
		if (policy$information_required) return(result("information_unavailable"))
	} else {
		information = tryCatch(as.matrix(information), error = function(e) NULL)
		if (is.null(information) || nrow(information) < 1L || nrow(information) != ncol(information) ||
				(policy$check_information_dimension && nrow(information) != length(b)) ||
				any(!is.finite(information))) {
			return(result("information_unavailable"))
		}
		information = (information + t(information)) / 2

		if (require_information_pd) {
			# Parameters held fixed during optimization (a delta-constrained null
			# fit, e.g. fit_null()'s fixed_idx = j_treat) are structurally
			# unidentified in the returned information matrix -- excluding the
			# fixed dimension(s) can in turn leave OTHER parameters unidentified
			# too (e.g. a stereotype-model loading whose only nonzero information
			# entries were cross-terms with the now-fixed treatment coefficient,
			# so its row collapses to all-zero once that column is dropped).
			# Cascade the exclusion until no further all-zero rows remain, then
			# check PD/conditioning only over the parameters that are genuinely
			# identified at this fit.
			free_idx = seq_len(nrow(information))
			if (!is.null(fixed_idx)) {
				fixed_idx = suppressWarnings(as.integer(fixed_idx))
				fixed_idx = fixed_idx[is.finite(fixed_idx) & fixed_idx >= 1L & fixed_idx <= nrow(information)]
				free_idx = setdiff(free_idx, fixed_idx)
				repeat {
					if (length(free_idx) < 1L) break
					sub = information[free_idx, free_idx, drop = FALSE]
					row_max = apply(abs(sub), 1L, max)
					zero_local = which(row_max <= 1e-8)
					if (length(zero_local) == 0L) break
					free_idx = free_idx[-zero_local]
				}
			}
			if (length(free_idx) < 1L) return(result("information_unavailable"))
			information_free = information[free_idx, free_idx, drop = FALSE]
			if (is.null(fixed_idx) && is.function(policy$reduce_information)) {
				reduced = policy$reduce_information(information_free, mod)
				if (is.character(reduced)) return(result(reduced[1L]))
				information_free = reduced
				free_idx = integer(0) # reduced coordinates no longer map to b
			}
			if (identical(policy$conditioning, "correlation")) {
				# Conditioning should measure dependence between directions, not their units.
				information_diagonal = diag(information_free)
				if (any(information_diagonal <= 0)) return(result("information_not_positive_definite"))
				information_scale = sqrt(information_diagonal)
				information_check = t(information_free / information_scale) / information_scale
				if (any(!is.finite(information_check))) return(result("information_not_positive_definite"))
			} else {
				information_check = information_free
			}
			chol_check = tryCatch(chol(information_check), error = function(e) NULL)
			if (is.null(chol_check)) return(result("information_not_positive_definite"))
			reciprocal_condition = tryCatch(rcond(information_check), error = function(e) NA_real_)
			if (!is.finite(reciprocal_condition) || reciprocal_condition <= sqrt(.Machine$double.eps)) {
				return(result("information_ill_conditioned"))
			}
			if (identical(policy$conditioning, "raw")) chol_information_free = chol_check
		}
	}

	variance = NA_real_
	for (field in policy$variance_fields) {
		if (!is.null(mod[[field]])) {
			variance = suppressWarnings(as.numeric(mod[[field]])[1L])
			break
		}
	}
	if (length(variance) == 0L) variance = NA_real_
	if (policy$variance_from_information && (!is.finite(variance) || variance <= 0) &&
			!is.null(chol_information_free) && j_treat %in% free_idx) {
		j_free_pos = match(j_treat, free_idx)
		variance = tryCatch(chol2inv(chol_information_free)[j_free_pos, j_free_pos], error = function(e) NA_real_)
	}
	if (require_variance && (!is.finite(variance) || variance <= 0)) {
		return(result("treatment_variance_unavailable", variance))
	}
	result(NA_character_, variance)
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
		#'   \code{optimizer_code}, \code{diagnostic_category} and \code{diagnostic_severity}
		#'   (\code{"ok"}, \code{"warning"} or \code{"failure"}). A field the fit does not report is
		#'   \code{NA}. When the fit failed, \code{diagnostic_category} says how: for example
		#'   \code{"separation"} (the treatment coefficient diverged), \code{"near_singular_information"}
		#'   (a moderate estimate whose standard error is not usable), \code{"iteration_cap"} or
		#'   \code{"not_converged"}.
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
