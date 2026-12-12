# User-callable lookup of procedure validity (v1.0.5 TODO-197).
#
# Resolves, for a design x inference class x procedure triple, what the
# convergence registry (inference_procedure_regime.R) says about validity, and,
# when a design with data is available, the realised effective n (counting
# helper shared with run_all_inference(): inference_validity_n_eff.R). Backs the
# public method Inference$get_procedure_validity() and the exported function
# get_inference_procedure_validity(). Nothing here keeps its own copy of a
# regime, rate, rule or reference: every value is read from the registry.

# Note attached to the `measured` element when the shipped table has no row for
# the requested design and class (v1.0.7-TODO-16).
#
#' @keywords internal
#' @noRd
EDI_PROCEDURE_VALIDITY_MEASURED_NOTE = paste(
	"No measured calibration values are shipped for this design and inference",
	"class (the calibration campaign did not run this combination, or the shipped",
	"table is missing). Only the registry expectation is reported."
)

# Shipped measured table (inst/extdata/calibration_measured.csv.gz, written by
# R/package_tests/calibration/export_calibration_measured.R) and its sidecar
# (campaign id, EDI commit), read once per session. NULL when not installed.
edi_procedure_validity_measured_cache = new.env(parent = emptyenv())

#' @keywords internal
#' @noRd
edi_procedure_validity_measured_table = function() {
	if (exists("table", envir = edi_procedure_validity_measured_cache, inherits = FALSE)) {
		return(get("table", envir = edi_procedure_validity_measured_cache))
	}
	path = system.file("extdata", "calibration_measured.csv.gz", package = "EDI")
	meta_path = system.file("extdata", "calibration_measured.csv.dcf", package = "EDI")
	tab = NULL
	if (nzchar(path) && file.exists(path)) {
		tab = tryCatch(utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE), error = function(e) NULL)
		if (!is.null(tab)) {
			meta = if (nzchar(meta_path) && file.exists(meta_path)) tryCatch(read.dcf(meta_path), error = function(e) NULL) else NULL
			get_meta = function(k) if (!is.null(meta) && k %in% colnames(meta)) unname(meta[1L, k]) else NA_character_
			attr(tab, "campaign") = get_meta("campaign")
			attr(tab, "edi_commit") = get_meta("edi_commit")
		}
	}
	assign("table", tab, envir = edi_procedure_validity_measured_cache)
	tab
}

# Measured size / coverage / bias for the requested triples (v1.0.7-TODO-16),
# from the shipped table of the latest complete calibration campaign. `design`
# is the registry design key (class name, optional `@prob_T=` suffix), as in
# the table. Returns NULL when the table has no row for any requested triple;
# otherwise one row per (response type, design, class, procedure, formula, n)
# with every campaign n and both formulas. Size is rej / reps with an exact
# (Clopper-Pearson) 95% interval; coverage likewise (NA where the procedure has
# no interval in the campaign). `closest_n` marks, per (procedure, formula),
# the largest campaign n at or below the realised subject count (the smallest
# campaign n when the subject count is below all of them); it is FALSE everywhere when
# the subject count is unknown. Campaign id and EDI commit are columns so a reader can tell
# whether an estimator changed since.
#
#' @keywords internal
#' @noRd
edi_procedure_validity_measured = function(design, class, procedure, n_subjects = NA_real_) {
	tab = edi_procedure_validity_measured_table()
	if (is.null(tab) || !length(procedure)) return(NULL)
	n_subjects = rep_len(as.numeric(n_subjects), length(procedure))
	keys = unique(data.frame(design = design, class = class, procedure = procedure, n_subjects = n_subjects, stringsAsFactors = FALSE))
	cp = function(x, m, lower) ifelse(m > 0, if (lower) ifelse(x == 0, 0, stats::qbeta(0.025, x, m - x + 1)) else
		ifelse(x == m, 1, stats::qbeta(0.975, x + 1, m - x)), NA_real_)
	out = lapply(seq_len(nrow(keys)), function(i) {
		k = keys[i, ]
		rows = tab[tab$design == k$design & tab$class == k$class & tab$procedure == k$procedure, , drop = FALSE]
		if (!nrow(rows)) return(NULL)
		rows = rows[order(rows$response_type, rows$formula, rows$n), , drop = FALSE]
		rows$closest_n = FALSE
		if (is.finite(k$n_subjects)) {
			for (g in split(seq_len(nrow(rows)), paste(rows$response_type, rows$formula))) {
				ns = rows$n[g]
				target = if (any(ns <= k$n_subjects)) max(ns[ns <= k$n_subjects]) else min(ns)
				rows$closest_n[g] = ns == target
			}
		}
		rows
	})
	out = do.call(rbind, out)
	if (is.null(out) || !nrow(out)) return(NULL)
	data.frame(
		design = out$design, class = out$class, procedure = out$procedure,
		response_type = out$response_type, formula = out$formula, n = out$n, effect = out$effect,
		closest_n = out$closest_n,
		size = ifelse(out$reps > 0, out$rej / out$reps, NA_real_),
		size_lower = cp(out$rej, out$reps, TRUE), size_upper = cp(out$rej, out$reps, FALSE),
		reps = out$reps,
		coverage = ifelse(out$reps_ci > 0, out$cov / out$reps_ci, NA_real_),
		coverage_lower = cp(out$cov, out$reps_ci, TRUE), coverage_upper = cp(out$cov, out$reps_ci, FALSE),
		reps_ci = out$reps_ci,
		bias = out$bias, sd = out$sd, n_est = out$n_est, stage = out$stage,
		campaign = attr(tab, "campaign") %||% NA_character_,
		edi_commit = attr(tab, "edi_commit") %||% NA_character_,
		stringsAsFactors = FALSE
	)
}

# Measured-value columns that run_all_inference() puts next to the expected
# rate (regime / n_eff) on each task's estimate row (v1.0.7-TODO-16 item 3).
#
#' @keywords internal
#' @noRd
EDI_INFERENCE_SUITE_MEASURED_COLUMNS = c(
	"measured_n", "measured_formula", "measured_size", "measured_size_lower", "measured_size_upper",
	"measured_coverage", "measured_coverage_lower", "measured_coverage_upper", "measured_campaign"
)

# The campaign formula a task's covariate formula corresponds to: "~1" when it
# has no covariates on the right-hand side (or the class does not adjust:
# `cov_model` blank / NA), otherwise "~.". The campaign ran only these two, so
# a formula with a subset of the covariates is shown the "~." cell.
#
#' @keywords internal
#' @noRd
edi_procedure_validity_campaign_formula = function(cov_model) {
	cm = gsub("\\s+", "", as.character(cov_model))
	rhs = sub("^[^~]*~", "", cm)
	ifelse(is.na(cm) | !nzchar(cm) | !grepl("~", cm, fixed = TRUE) | rhs %in% c("", "1", "+1"), "~1", "~.")
}

# Effective time includes recorded censoring bounds. For other response types
# the response vector is sufficient. Keep this count separate from n_eff.
edi_procedure_validity_subject_count = function(des_obj) {
	if (is.null(des_obj)) return(NA_real_)
	y = if (identical(des_obj$get_response_type(), "survival")) des_obj$get_effective_time() else des_obj$get_y()
	if (is.null(y)) return(as.numeric(des_obj$get_n()))
	as.numeric(sum(!is.na(y)))
}

# Measured columns for run_all_inference() tasks on one design (v1.0.7-TODO-16
# item 3). `class`, `procedure` and `cov_model` are recycled to a common
# length. Each task gets the campaign cell with the same design key, response
# type, class, procedure and formula (edi_procedure_validity_campaign_formula())
# at the campaign n closest at or below the design's realised number of
# subjects (the smallest campaign n when there are fewer): the campaign's n
# counts subjects, as the realised count does, while the design key already
# carries the allocation / matching. Values are NA when the shipped table has
# no such cell (or is missing). Never errors.
#
#' @keywords internal
#' @noRd
edi_inference_validity_measured_columns = function(des_obj, class, procedure, cov_model = NA_character_) {
	n = if (length(class) == 0L || length(procedure) == 0L) 0L else max(length(class), length(procedure))
	num = rep(NA_real_, n)
	out = data.frame(measured_n = num, measured_formula = rep(NA_character_, n), measured_size = num, measured_size_lower = num, measured_size_upper = num,
		measured_coverage = num, measured_coverage_lower = num, measured_coverage_upper = num,
		measured_campaign = rep(NA_character_, n), stringsAsFactors = FALSE)
	if (!n) return(out)
	tab = edi_procedure_validity_measured_table()
	if (is.null(tab)) return(out)
	cls = as.character(rep_len(class, n)); proc = as.character(rep_len(procedure, n))
	form = edi_procedure_validity_campaign_formula(rep_len(cov_model, n))
	ok = !is.na(cls) & !is.na(proc)
	if (!any(ok)) return(out)
	safe = function(expr) tryCatch(expr, error = function(e) NA)
	design = safe(edi_inference_validity_design_label(des_obj))
	rt = safe(des_obj$get_response_type())
	n_subj = safe(edi_procedure_validity_subject_count(des_obj))
	if (is.na(design) || is.na(rt)) return(out)
	m = tryCatch(edi_procedure_validity_measured(design, cls[ok], proc[ok], n_subj), error = function(e) NULL)
	if (is.null(m)) return(out)
	m = m[m$closest_n & m$response_type == rt & m$effect == "null", , drop = FALSE]
	if (!nrow(m)) return(out)
	hit = match(paste(cls, proc, form, sep = "\r"), paste(m$class, m$procedure, m$formula, sep = "\r"))
	has = !is.na(hit)
	if (!any(has)) return(out)
	h = hit[has]
	out$measured_n[has] = m$n[h]
	out$measured_formula[has] = m$formula[h]
	out$measured_size[has] = m$size[h]
	out$measured_size_lower[has] = m$size_lower[h]
	out$measured_size_upper[has] = m$size_upper[h]
	out$measured_coverage[has] = m$coverage[h]
	out$measured_coverage_lower[has] = m$coverage_lower[h]
	out$measured_coverage_upper[has] = m$coverage_upper[h]
	out$measured_campaign[has] = ifelse(is.na(m$edi_commit[h]), m$campaign[h],
		sprintf("%s (EDI %s)", m$campaign[h], substr(m$edi_commit[h], 1L, 8L)))
	out
}

#' Sentinel procedures a concrete inference class supports by default, in
#' `EDI_INFERENCE_SUITE_METHOD_SENTINELS` order. Same applicability rule as
#' `run_all_inference()` (capability tags, randomization support of the design
#' instance, incidence rand exclusion, permanently non-estimable jackknife).
#' With `des_obj = NULL` the answer is capability-level only. With a live
#' object, `lik_ratio_bartlett_exact` is decided by that object (not by a
#' freshly constructed default one).
#' @keywords internal
#' @noRd
edi_procedure_validity_supported = function(class_name, des_obj = NULL, live_obj = NULL) {
	sentinels = EDI_INFERENCE_SUITE_METHOD_SENTINELS
	bartlett = "lik_ratio_bartlett_exact"
	if (is.null(live_obj)) {
		return(run_all_inference_class_applicable_methods(class_name, sentinels, des_obj))
	}
	out = run_all_inference_class_applicable_methods(class_name, setdiff(sentinels, bartlett), des_obj)
	if (bartlett %in% sentinels && inference_class_has_method(class_name, bartlett, des_obj)) {
		priv = live_obj$.__enclos_env__$private
		if (isTRUE(tryCatch(priv$supports_bartlett_likelihood_ratio_exact(), error = function(e) FALSE))) {
			out = c(out, bartlett)
		}
	}
	intersect(sentinels, out)
}

#' Builds the lookup result for one design key and class.
#'
#' @param design_label Registry design key (class name, optionally with `@prob_T=`).
#' @param class_name Concrete inference class name.
#' @param procedures Sentinel labels to report.
#' @param supported Sentinel labels the class supports (for the `supported` column).
#' @param counts Named realised counts (`edi_inference_validity_counts()`), or `NULL`.
#' @param n_subjects Number of subjects with a recorded response, or `NA` for a design name.
#' @return A list: `expectation` (data.frame), `measured`, `measured_note`.
#' @keywords internal
#' @noRd
edi_procedure_validity_build = function(design_label, class_name, procedures, supported, counts = NULL, n_subjects = NA_real_) {
	exp = inference_convergence_expectation(design_label, class_name, procedures)
	n_eff = if (is.null(counts)) rep(NA_real_, NROW(exp)) else
		as.numeric(unname(counts[as.character(exp$n_eff)]))
	expectation = data.frame(
		design = exp$design, class = exp$class, procedure = exp$procedure,
		supported = exp$procedure %in% supported,
		regime = exp$regime,
		size_order = exp$size_order,
		size_order_label = edi_inference_validity_render_order(exp$size_order),
		bias_order = exp$bias_order,
		n_eff_rule = exp$n_eff,
		n_eff = n_eff,
		regularity = exp$regularity,
		basis = exp$basis, reference = exp$reference,
		bias_basis = exp$bias_basis, bias_reference = exp$bias_reference,
		size_layer = exp$size_layer, bias_layer = exp$bias_layer,
		n_eff_layer = exp$n_eff_layer, regularity_layer = exp$regularity_layer,
		stringsAsFactors = FALSE
	)
	rownames(expectation) = NULL
	measured = edi_procedure_validity_measured(exp$design, exp$class, exp$procedure, n_subjects)
	list(expectation = expectation, measured = measured,
		measured_note = if (is.null(measured)) EDI_PROCEDURE_VALIDITY_MEASURED_NOTE else NULL)
}

#' Validates a user-supplied `procedure` against the registry's labels; `NULL`
#' passes through.
#' @keywords internal
#' @noRd
edi_procedure_validity_check_procedure = function(procedure) {
	if (is.null(procedure)) return(NULL)
	if (!is.character(procedure) || length(procedure) < 1L || anyNA(procedure)) {
		stop("`procedure` must be NULL or a non-empty character vector of procedure labels.", call. = FALSE)
	}
	bad = setdiff(procedure, names(EDI_INFERENCE_PROCEDURE_REGIME))
	if (length(bad)) {
		stop("Unknown procedure(s): ", paste(bad, collapse = ", "), ". Valid labels: ",
			paste(names(EDI_INFERENCE_PROCEDURE_REGIME), collapse = ", "), ".", call. = FALSE)
	}
	unique(procedure)
}

#' Implementation behind `Inference$get_procedure_validity()`.
#' @keywords internal
#' @noRd
edi_procedure_validity_for_object = function(inf, procedure = NULL) {
	procedure = edi_procedure_validity_check_procedure(procedure)
	priv = inf$.__enclos_env__$private
	des_obj = priv$des_obj
	# External and test subclasses are not in the registry: resolve through the
	# nearest registered ancestor, as Inference$capabilities() does.
	class_name = Find(function(nm) exists(nm, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE), class(inf))
	supported = if (is.null(class_name)) character() else
		edi_procedure_validity_supported(class_name, des_obj, live_obj = inf)
	if (is.null(procedure)) procedure = supported
	edi_procedure_validity_build(
		edi_inference_validity_design_label(des_obj), class(inf)[1L], procedure, supported,
		counts = edi_inference_validity_counts(des_obj), n_subjects = edi_procedure_validity_subject_count(des_obj)
	)
}

#' Procedure validity expectations for a design, inference class and procedure
#'
#' Looks up, without fitting anything, what EDI's validity registry says about
#' how an inference procedure behaves for an inference class on a design: its
#' regime (\code{"asymptotic"}: valid as the effective sample size grows, so
#' small-sample excess is expected; \code{"finite_sample"}: valid at every
#' sample size by construction), the expected order of the size error, the rule
#' for the effective sample size, the regularity of the problem, and the basis
#' and reference of each claim.
#'
#' For the same lookup on a fitted object, including the realised effective
#' sample size of its data, use the method
#' \code{get_procedure_validity()} of the inference object.
#'
#' @param design A design class name such as \code{"DesignFixedBernoulli"}. The
#'   calibration study's label \code{"DesignFixedBernoulli@prob_T=0.2"} selects
#'   the unequal-allocation entries. A \code{Design} object is also accepted; its
#'   realised data then fill in \code{n_eff}.
#' @param inference_class The name of a concrete inference class, such as
#'   \code{"InferenceContinLin"}.
#' @param procedure \code{NULL} (default) for every procedure the class supports
#'   by default, otherwise one or more procedure labels as used in the
#'   \code{method} column of \code{\link[=InferenceSuite]{run_all_inference}()} results, such as
#'   \code{"wald"}, \code{"rand"} or \code{"bootstrap"}.
#'
#' @details Without a design object there is no data, so \code{n_eff} is
#'   \code{NA}; \code{n_eff_rule} still names the rule (for example
#'   \code{"n_pairs"}). Which procedures a class supports is decided from its
#'   capabilities only; a specific design or object can rule out more. With
#'   an explicit \code{procedure} the registry expectation is returned even if
#'   the class does not support it (\code{supported} is then \code{FALSE}).
#'
#'   Values with basis \code{"assumed_default"} are the regular-parametric-model
#'   default for the procedure, not something established for this class;
#'   basis \code{"unknown"} means the order is not known (\code{size_order} is
#'   \code{NA}).
#'
#' @return A list with elements
#'   \describe{
#'     \item{\code{expectation}}{A data frame with one row per procedure:
#'       \code{design}, \code{class}, \code{procedure}, \code{supported},
#'       \code{regime}, \code{size_order} (the size error is
#'       O(n_eff^-size_order); \code{Inf} for exact procedures, \code{NA} when
#'       unknown), \code{size_order_label} (the same, rendered), \code{bias_order},
#'       \code{n_eff_rule}, \code{n_eff} (realised value, or \code{NA}),
#'       \code{regularity}, \code{basis}, \code{reference}, \code{bias_basis},
#'       \code{bias_reference}, and the registry layer that supplied each field.}
#'     \item{\code{measured}}{Measured null size, coverage and bias of the
#'       estimate from the latest complete calibration campaign shipped with EDI,
#'       or \code{NULL} when the campaign has no row for this design and class.
#'       A data frame with one row per procedure, response type, formula
#'       (\code{~1} or \code{~.}) and campaign \code{n}: \code{size}
#'       (rejection rate at level 0.05 under the null) with an exact 95\%
#'       interval (\code{size_lower}, \code{size_upper}) over \code{reps}
#'       replicates, \code{coverage} of the 95\% interval with its exact interval
#'       over \code{reps_ci}, \code{bias} and \code{sd} of the estimate,
#'       \code{closest_n} (the campaign \code{n} nearest at or below the
#'       number of subjects with a recorded response, or the smallest available
#'       campaign \code{n} when there are fewer), and the \code{campaign} id and \code{edi_commit}
#'       it was measured at. Values measured at an older commit do not reflect
#'       later estimator fixes.}
#'     \item{\code{measured_note}}{A sentence saying why \code{measured} is
#'       \code{NULL}, or \code{NULL} when it is not.}
#'   }
#' @seealso \code{\link[=InferenceSuite]{run_all_inference}} for the same information as columns
#'   of a fitted comparison.
#' @examples
#' v = get_inference_procedure_validity("DesignFixedBernoulli", "InferenceContinLin")
#' v$expectation[, c("procedure", "regime", "size_order_label", "n_eff_rule")]
#' get_inference_procedure_validity(
#'   "DesignFixedBernoulli@prob_T=0.2", "InferenceContinLin", "wald"
#' )$expectation$n_eff_rule
#' @export
get_inference_procedure_validity = function(design, inference_class, procedure = NULL) {
	if (!is.character(inference_class) || length(inference_class) != 1L || is.na(inference_class)) {
		stop("`inference_class` must be a single inference class name.", call. = FALSE)
	}
	procedure = edi_procedure_validity_check_procedure(procedure)
	meta = tryCatch(get_inference_class_metadata(inference_class), error = function(e) {
		stop("`inference_class` '", inference_class, "' is not a registered EDI inference class.", call. = FALSE)
	})
	if (!identical(meta$abstract, FALSE)) {
		stop("`inference_class` '", inference_class, "' is abstract; give a concrete inference class.", call. = FALSE)
	}
	counts = NULL
	if (inherits(design, "Design")) {
		counts = edi_inference_validity_counts(design)
		design_label = edi_inference_validity_design_label(design)
		des_obj = design
	} else {
		if (!is.character(design) || length(design) != 1L || is.na(design)) {
			stop("`design` must be a single design class name or a Design object.", call. = FALSE)
		}
		design_label = design
		des_obj = NULL
		base = sub("@.*$", "", design)
		tryCatch(get_design_class_metadata(base), error = function(e) {
			stop("`design` '", design, "' is not a registered EDI design class.", call. = FALSE)
		})
	}
	supported = edi_procedure_validity_supported(inference_class, des_obj)
	if (is.null(procedure)) procedure = supported
	edi_procedure_validity_build(design_label, inference_class, procedure, supported, counts = counts,
		n_subjects = edi_procedure_validity_subject_count(des_obj))
}
