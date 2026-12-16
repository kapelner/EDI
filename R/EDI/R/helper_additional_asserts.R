# Internal cross-argument assertions promoted from the public argument
# combination runner. These helpers intentionally remain unexported.

assert_open_unit_interval = function(x, name = paste(deparse(substitute(x)), collapse = ""), lower = .Machine$double.xmin){
	assertNumeric(x, len = 1, finite = TRUE, any.missing = FALSE, .var.name = name)
	if (x <= 0 || x >= 1) {
		stop(name, " must be strictly between 0 and 1 (got ",
			format(x, digits = 17L, trim = TRUE), ").", call. = FALSE)
	}
	# Retain the numerical margins used by the callers' computations.
	if (x < lower || x > 1 - .Machine$double.eps) {
		stop(name, " is too close to 0 or 1 for this computation.", call. = FALSE)
	}
	invisible(NULL)
}

assertBootstrapArgs = function(B, min_number_usable_samples = NULL, type = NULL, allowed_types = NULL, context = "bootstrap"){
	if (!should_run_asserts()) return(invisible(NULL))
	assertCount(B, positive = TRUE)
	if (!is.null(min_number_usable_samples)) {
		assertCount(min_number_usable_samples, positive = TRUE)
		if (as.integer(min_number_usable_samples) > as.integer(B)) {
			stop(
				"min_number_usable_samples must be less than or equal to B for ",
				edi_procedure_display(context),
				", but min_number_usable_samples = ",
				as.integer(min_number_usable_samples),
				" and B = ",
				as.integer(B),
				".",
				call. = FALSE
			)
		}
	}
	if (!is.null(type) && !is.null(allowed_types)) {
		assertChoice(type, allowed_types)
	}
	invisible(NULL)
}

# v1.0.6-TODO-217 (2026-11-24): no inference class honours an offset() term in
# a model formula; create_model_matrix_from_features() silently dropped it, so a
# fit "with" an offset equalled the fit without it. Refuse it, whatever the
# assertion setting (offset support is v1.1.0-TODO-17a).
edi_refuse_formula_offset = function(model_formula, context = "model_formula"){
	if (is.null(model_formula) || !inherits(model_formula, "formula")) return(invisible(NULL))
	# Walk the call tree rather than calling terms(): terms() errors on a `.`
	# formula without data.
	has_offset_call = function(e) {
		if (!is.call(e)) return(FALSE)
		if (identical(e[[1L]], as.name("offset"))) return(TRUE)
		any(vapply(as.list(e)[-1L], has_offset_call, logical(1)))
	}
	if (has_offset_call(model_formula)) {
		stop(
			context, " contains an offset() term; offsets are not supported yet ",
			"(they would be ignored). Remove offset() from the formula.",
			call. = FALSE
		)
	}
	invisible(NULL)
}

# Check incoming rows before enrollment mutates the design.
assert_complete_enrollment_covariates = function(data, first_subject = 1L){
	if (!anyNA(data)) return(invisible(NULL))
	missing = is.na(data)
	rows = which(rowSums(missing) > 0L)
	details = vapply(utils::head(rows, 5L), function(row) {
		sprintf("subject %d (%s)", first_subject + row - 1L,
			paste(names(data)[missing[row, ]], collapse = ", "))
	}, character(1L))
	stop("Missing values detected in covariates for ", paste(details, collapse = "; "),
		if (length(rows) > length(details)) sprintf("; and %d more subjects", length(rows) - length(details)),
		". Set missingness_method = \"impute\" or \"drop_column\" to handle missing data automatically.",
		call. = FALSE)
}

# v1.0.7-TODO-83 (owner ruling 2026-12-16, DECISION-v1.0.6-TODO-317 option (a)): an Inf / -Inf
# in a numeric covariate used to be stored, and inference later failed in qr.default ("NA/NaN/Inf
# in foreign function call"). Refuse it at entry, before enrollment mutates the design, whatever
# missingness_method is and whatever the assertion setting. NA / NaN are not infinite and still go
# to missingness_method; factor, character and logical columns cannot hold Inf.
assert_finite_enrollment_covariates = function(data, first_subject = 1L){
	is_inf_col = vapply(data, function(col) is.numeric(col) && any(is.infinite(col)), logical(1L))
	if (!any(is_inf_col)) return(invisible(NULL))
	inf_cols = names(data)[is_inf_col]
	inf_rows_by_col = lapply(inf_cols, function(col) which(is.infinite(data[[col]])))
	rows = sort(unique(unlist(inf_rows_by_col, use.names = FALSE)))
	details = vapply(utils::head(rows, 5L), function(row) {
		cols_here = inf_cols[vapply(inf_rows_by_col, function(r) row %in% r, logical(1L))]
		sprintf("subject %d (%s)", first_subject + row - 1L, paste(cols_here, collapse = ", "))
	}, character(1L))
	msg = paste0("Infinite values (Inf or -Inf) detected in covariates for ", paste(details, collapse = "; "),
		if (length(rows) > length(details)) sprintf("; and %d more subjects", length(rows) - length(details)),
		". Covariates must be finite: replace each infinite value with a finite one, or with NA to have it ",
		"handled by missingness_method.")
	stop(structure(
		class = c("edi_infinite_covariate_error", "error", "condition"),
		list(message = msg, call = NULL, columns = inf_cols, subjects = as.integer(first_subject + rows - 1L))
	))
}

assertFormulaContext = function(model_formula, data, context = "model_formula"){
	if (!should_run_asserts()) return(invisible(NULL))
	assertFormula(model_formula, null.ok = TRUE)
	if (is.null(model_formula) || is.null(data)) return(invisible(NULL))
	all_features = names(data)
	required_vars = setdiff(all.vars(model_formula), ".")
	missing_vars = setdiff(required_vars, all_features)
	if (length(missing_vars) > 0L) {
		stop(
			context,
			" contains variables not present in the available covariates: ",
			paste(missing_vars, collapse = ", "),
			".",
			call. = FALSE
		)
	}
	invisible(NULL)
}

assertStrataClusterArgs = function(strata_cols = NULL, cluster_col = NULL, data = NULL, strata_cols_must_be_factor = FALSE, context = "strata/cluster arguments"){
	if (!should_run_asserts()) return(invisible(NULL))
	if (!is.null(strata_cols)) assertCharacter(strata_cols, min.len = 1, any.missing = FALSE)
	if (!is.null(cluster_col)) assertCharacter(cluster_col, len = 1, any.missing = FALSE)
	if (!is.null(strata_cols) && !is.null(cluster_col) && cluster_col %in% strata_cols) {
		stop("cluster_col must not also appear in strata_cols for ", context, ".", call. = FALSE)
	}
	if (is.null(data)) return(invisible(NULL))
	data_names = names(data)
	needed_cols = c(strata_cols %||% character(), cluster_col %||% character())
	missing_cols = setdiff(needed_cols, data_names)
	if (length(missing_cols) > 0L) {
		stop(
			context,
			" references column(s) not present in the supplied covariates: ",
			paste(missing_cols, collapse = ", "),
			".",
			call. = FALSE
		)
	}
	if (isTRUE(strata_cols_must_be_factor) && length(strata_cols)) {
		is_categorical = vapply(strata_cols, function(col) is.factor(data[[col]]) || is.character(data[[col]]), logical(1))
		non_categorical_cols = strata_cols[!is_categorical]
		if (length(non_categorical_cols) > 0L) {
			stop(
				"strata_cols must refer to factor/categorical columns for ",
				context,
				"; non-categorical column(s): ",
				paste(non_categorical_cols, collapse = ", "),
				".",
				call. = FALSE
			)
		}
	}
	invisible(NULL)
}
