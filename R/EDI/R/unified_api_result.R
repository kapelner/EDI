# v1.1.0-TODO-299, Phase 1 (unified_procedure_api.md TODO-3, §6; DECISION-v1.1.0-TODO-299h (a)):
# edi_result, a classed numeric carrying its fully resolved specification, and its accessors.

#' Build an edi_result.
#' @keywords internal
#' @noRd
new_edi_result = function(value, quantity, spec = NULL, estimand = "conditional", estimand_spec = NULL, estimate_type = "raw",
                          seed = NULL, alpha = NULL, delta = NULL, alternative = NULL, control = NULL,
                          nonestimable_reason = NULL, diagnostics = list(), draws = NULL,
                          statistic = NULL, bias = NULL, inference_class = NULL, fit = NULL) {
	v = value
	nms = names(v)
	v = as.numeric(v)
	if (!is.null(nms) && length(nms) == length(v)) names(v) = nms
	structure(v,
		class = "edi_result",
		quantity = quantity, spec = spec, estimand = estimand, estimate_type = estimate_type,
		# Phase 4 item R2: the resolved edi_estimand() spec, arguments included (attr "estimand" is its name)
		estimand_spec = estimand_spec,
		seed = seed, alpha = alpha, delta = delta, alternative = alternative, control = control,
		nonestimable_reason = nonestimable_reason, diagnostics = diagnostics,
		edi_draws = draws, edi_statistic = statistic, edi_bias = bias,
		inference_class = inference_class,
		# DECISION-v1.1.0-TODO-5i (c): the fit spec the result was computed under (edi_ml() in v1.1.0).
		fit = fit)
}

# Refs: unified_procedure_api.md §6; v1.1.0-TODO-299; DECISION-v1.1.0-TODO-313a; DECISION-v1.1.0-TODO-299ad (b)
#' Accessors for unified inference results
#'
#' \code{procedure_used()} returns the resolved procedure specification (every \code{"auto"} filled in),
#' carrying the resolved estimand spec (\code{edi_estimand()}, arguments included) as its \code{"estimand"}
#' attribute, which \code{print()} shows;
#' \code{resampled_draws()} the resampling draws the result was computed from (drawn first with the result's
#' seed and reused by the procedure; for a studentized bootstrap type, the first-level replicate estimates;
#' not offered yet for second-level bootstrap types or where a class's own implementation records none); \code{test_statistic()} the test
#' statistic of a p-value result where the procedure has one; \code{estimated_bias()} the bias estimate (raw
#' minus corrected) of an estimate computed with a bias-correcting \code{estimate_type}.
#'
#' A randomization, randomization-bootstrap or bootstrap result whose procedure recorded its draws carries
#' them itself (no reference to the inference object, so \code{saveRDS()} stays small). A resampling
#' result from a procedure that does not record them yet keeps a reference to its inference object until
#' \code{resampled_draws()} is first called (the draws are computed from it on demand), so \code{saveRDS()}
#' of such a result also saves the object; call \code{resampled_draws()} first, or keep
#' \code{as.numeric(result)}, to store only the numbers.
#'
#' \code{attr(result, "diagnostics")} is a list of what the computation recorded, with these stable fields
#' where they apply: \code{procedure_failure_reason} (named by procedure, why a resampling or test procedure
#' returned NA), \code{usable_replicates}, \code{draws_note}, \code{ci_search_fallback}, \code{ci_bound_source}
#' and \code{bound_note} (the parametric-bootstrap LR interval), \code{information_source_used} (the information
#' matrix of a score test: "fisher", "observed" or "legacy") with \code{information_note} where the class's Fisher and
#' observed information are equal by theory (e.g. "fisher (equal to the observed information by theory for this
#' class)", also on \code{procedure_used(result)} as its \code{"information_note"} attribute and in
#' \code{get_summary()}'s notes), and for parametric-bootstrap calls
#' \code{param_bootstrap} (the likelihood-ratio replicate run: \code{B},
#' \code{n_success}, \code{n_failure}, \code{success_fraction}, \code{mean_attempts}, \code{reason_counts}, the
#' \code{prop_*} failure shares, \code{replicate_results}, \code{used_reusable_worker},
#' \code{used_deterministic_mode}) and \code{param_bootstrap_estimate} (the replicate-estimate run: \code{B},
#' \code{raw_estimate}, \code{replicate_estimates}, \code{n_success}, \code{n_failure}, \code{n_extreme},
#' \code{used_deterministic_mode}). A nonestimable result carries its reason in
#' \code{attr(result, "nonestimable_reason")}.
#'
#' @param x An \code{edi_result}.
#' @param ... Unused.
#' @return See Description.
#' @export
procedure_used = function(x, ...) UseMethod("procedure_used")

#' @export
procedure_used.edi_result = function(x, ...) {
	sp = attr(x, "spec", exact = TRUE)
	es = attr(x, "estimand_spec", exact = TRUE)
	if (inherits(sp, "edi_spec") && !is.null(es)) attr(sp, "estimand") = es
	# DECISION-v1.1.0-TODO-313a: the information source equals the other one by theory for the class
	inote = attr(x, "diagnostics", exact = TRUE)$information_note
	if (inherits(sp, "edi_spec") && !is.null(inote)) attr(sp, "information_note") = inote
	sp
}

#' @rdname procedure_used
#' @export
resampled_draws = function(x, ...) UseMethod("resampled_draws")

#' @export
resampled_draws.edi_result = function(x, ...) {
	d = attr(x, "edi_draws", exact = TRUE)
	if (is.environment(d)) d = edi_unified_draws_get(d)
	if (is.null(d)) {
		note = attr(x, "diagnostics", exact = TRUE)$draws_note
		stop(structure(class = c("edi_no_draws", "error", "condition"), list(
			message = paste0("This result has no resampling draws", if (!is.null(note)) paste0(": ", note) else
				" (it is not from a resampling procedure)", "."), call = NULL)))
	}
	d
}

#' @rdname procedure_used
#' @export
test_statistic = function(x, ...) UseMethod("test_statistic")

#' @export
test_statistic.edi_result = function(x, ...) attr(x, "edi_statistic", exact = TRUE)

#' @rdname procedure_used
#' @export
estimated_bias = function(x, ...) UseMethod("estimated_bias")

#' @export
estimated_bias.edi_result = function(x, ...) attr(x, "edi_bias", exact = TRUE)

#' @export
as.numeric.edi_result = function(x, ...) {
	# as base as.numeric(): every attribute (names included) is dropped
	as.vector(unclass(x), mode = "numeric")
}

#' @export
as.double.edi_result = as.numeric.edi_result

#' @export
`[.edi_result` = function(x, i, ...) {
	nms = names(x)
	v = as.vector(unclass(x), mode = "numeric")
	if (!is.null(nms)) names(v) = nms
	v[i, ...]
}

#' @export
format.edi_result = function(x, digits = 4L, ...) {
	v = as.numeric.edi_result(x)
	q = attr(x, "quantity", exact = TRUE) %||% ""
	sp = attr(x, "spec", exact = TRUE)
	head_line = switch(q,
		ci = sprintf("%g%% CI for the treatment effect: [%s, %s]", 100 * (1 - (attr(x, "alpha") %||% 0.05)),
			format(v[1L], digits = digits), format(v[2L], digits = digits)),
		pval = sprintf("p-value (%s, H0: effect = %s): %s", attr(x, "alternative") %||% "two.sided",
			format(attr(x, "delta") %||% 0), format(v[1L], digits = digits)),
		se = sprintf("Standard error of the treatment effect: %s", format(v[1L], digits = digits)),
		estimate = sprintf("Treatment effect estimate: %s", format(v[1L], digits = digits)),
		paste(format(v, digits = digits), collapse = " "))
	proc_line = paste0("procedure: ", if (inherits(sp, "edi_spec")) format(sp) else "none",
		", estimate: ", attr(x, "estimate_type") %||% "raw", ", estimand: ", attr(x, "estimand") %||% "conditional")
	seed = attr(x, "seed", exact = TRUE)
	if (!is.null(seed) && !identical(seed, "not_applicable")) proc_line = paste0(proc_line, ", seed: ", seed)
	# hc_sandwich_standard_errors_all_classes.md TODO-9: a Wald result whose df is a rule (bell_mccaffrey, residual, ...)
	# also prints the reference distribution that rule gave (t(33.3), normal), so the resolved df is shown as a number.
	ref = edi_result_wald_reference(x, sp)
	if (!is.null(ref)) proc_line = paste0(proc_line, ", reference: ", ref)
	out = c(head_line, proc_line)
	nr = attr(x, "nonestimable_reason", exact = TRUE)
	if (!is.null(nr)) out = c(out, paste0("non-estimable: ", nr))
	# DECISION-v1.1.0-TODO-299o: a CI search that fell back to another interval says so.
	fb = attr(x, "diagnostics", exact = TRUE)$ci_search_fallback
	if (!is.null(fb)) out = c(out, paste0("note: ", fb))
	# DECISION-v1.1.0-TODO-313a: the information choice did not matter for this class
	inote = attr(x, "diagnostics", exact = TRUE)$information_note
	if (!is.null(inote)) out = c(out, paste0("information: ", inote))
	out
}

#' The reference distribution of an edi_wald() result, as printed by format.edi_result(): "t(<df>)" or "normal",
#' from the df the computation recorded (attr "diagnostics"$df, else the test statistic's df), or NULL when the
#' spec's df is already a number / "normal", is "not_applicable" (compute_se()), or no df was recorded.
#' @keywords internal
#' @noRd
edi_result_wald_reference = function(x, sp) {
	if (!inherits(sp, "edi_spec") || !identical(sp$family, "wald")) return(NULL)
	dfa = sp$args$df
	if (!is.character(dfa) || length(dfa) != 1L || dfa %in% c("normal", "not_applicable")) return(NULL)
	dfv = attr(x, "diagnostics", exact = TRUE)$df
	if (!(is.numeric(dfv) && length(dfv) == 1L && !is.na(dfv))) dfv = attr(x, "edi_statistic", exact = TRUE)$df
	if (!(is.numeric(dfv) && length(dfv) == 1L && !is.na(dfv) && dfv > 0)) return(NULL)
	if (is.infinite(dfv)) "normal" else sprintf("t(%s)", format(signif(dfv, 4L)))
}

#' @export
print.edi_result = function(x, ...) {
	cat(format(x, ...), sep = "\n")
	invisible(x)
}

edi_result_strip = function(x) {
	if (!inherits(x, "edi_result")) return(x)
	nms = names(x)
	v = as.vector(unclass(x), mode = "numeric")
	if (!is.null(nms)) names(v) = nms
	v
}

#' Arithmetic, comparisons and math on an edi_result give plain numerics / logicals: the result's
#' spec describes the number the verb returned, not a number derived from it (1 - p, ci - est).
#' @param e1,e2 The operands; either may be an \code{edi_result} (\code{e2} is missing for a unary operator).
#' @export
Ops.edi_result = function(e1, e2) {
	f = get(.Generic, envir = baseenv())
	if (missing(e2)) f(edi_result_strip(e1)) else f(edi_result_strip(e1), edi_result_strip(e2))
}

#' @export
Math.edi_result = function(x, ...) get(.Generic, envir = baseenv())(edi_result_strip(x), ...)

#' @export
Summary.edi_result = function(..., na.rm = FALSE) {
	get(.Generic, envir = baseenv())(unlist(lapply(list(...), edi_result_strip)), na.rm = na.rm)
}
