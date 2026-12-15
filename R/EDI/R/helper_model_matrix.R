# Model-matrix construction helpers: building a model matrix from a formula/feature spec and dropping (near-)collinear columns.

# Refs: v1.0.7-TODO-52
#' Build an Intercept-Free, Full-Rank Covariate Design Matrix from a Formula
#'
#' Expands \code{formula} against \code{data} (via \code{\link[stats]{model.matrix}}) into
#' a purely numeric covariate design matrix suitable for the package's own \code{fast_*}
#' GLM/survival/ordinal fitting routines, which manage their own intercept and treatment
#' columns separately rather than relying on the formula/model-matrix machinery for them.
#' This is the standard covariate-matrix builder used throughout EDI's inference classes
#' (e.g. \code{Inference$private$X}) whenever adjustment covariates need to go from a
#' user-facing formula/data-frame representation to a numeric matrix the C++ backends can
#' consume.
#'
#' @details
#' \strong{What it does.} (1) If \code{data} has zero columns, returns a logical-storage
#' \code{nrow(data) x 0} matrix immediately (no covariates to expand). (2) Otherwise calls
#' \code{\link[stats]{model.matrix}(formula, data = data)}, which performs standard
#' formula expansion: factor variables are dummy-coded against their reference level (the
#' first level of \code{\link[base]{levels}}, or the level ordering already present in
#' \code{data}), interactions (\code{a:b}, \code{a*b}) are expanded to product columns, and
#' any \code{model.matrix} contrasts option in effect at call time applies. (3) If the
#' first resulting column is named \code{"(Intercept)"} (i.e. the formula was not given
#' \code{- 1} / \code{+ 0}), that column is dropped — this function always returns a
#' covariate-only matrix with no intercept column, since EDI's design and inference classes
#' add their own intercept/treatment columns at a fixed position. (4) The result is passed
#' through \code{drop_linearly_dependent_cols}, which detects the numeric rank of a
#' centred, unit-norm copy of the matrix (via \code{matrix_rank_cpp()} at tolerance
#' \code{1e-7}; the copy makes the test independent of covariate units and offsets)
#' and, if the matrix is rank-deficient, greedily retains a full-rank
#' subset of columns using the pivot order from \code{\link[base]{qr}} on that copy at
#' \code{tol = 1e-7} (dropping the same tolerance's worth of
#' redundant/aliased columns, e.g. from collinear dummy expansions or an over-specified
#' interaction structure); this rank-reduction step is silent — no warning is issued when
#' columns are dropped, and the dropped columns' identity/names are not returned to the
#' caller, only the reduced matrix.
#'
#' \strong{Input conventions.} \code{data} is expected to already be free of missing
#' values at call time (imputation, when configured, happens upstream in the design/
#' inference class before this function is called); this function does not impute or warn
#' about \code{NA}s, and \code{model.matrix} will drop incomplete rows or error, per its
#' own \code{na.action} default, if \code{NA}s remain. Column order and names in the
#' returned matrix follow \code{model.matrix}'s expansion order (all factor/interaction
#' columns for a term before the next term), possibly reduced by the rank-deficiency step;
#' callers relying on stable column identity (e.g. warm-starting coefficients across calls)
#' should not assume the set or order of columns is invariant if \code{data}'s factor
#' levels or rank change between calls.
#'
#' \strong{Failure semantics.} If \code{drop_linearly_dependent_cols} detects the matrix is
#' non-numeric or contains non-finite values, it returns the matrix unchanged (rank
#' reduction is skipped rather than erroring); a downstream fitting routine operating on a
#' rank-deficient or non-finite design matrix may then fail to converge or report
#' non-finite coefficients/standard errors, which is where such problems will actually
#' surface to the user.
#'
#' @param formula A formula object giving the covariate specification to expand (e.g.
#'   \code{~ age + sex + age:sex}); should not include the response.
#' @param data A data frame or data table supplying the variables referenced in
#'   \code{formula}, with one row per subject.
#' @return A numeric matrix with \code{nrow(data)} rows and one column per retained,
#'   full-rank expanded covariate term (no intercept column). If \code{data} has zero
#'   columns, a logical-storage \code{nrow(data) x 0} matrix instead. If \code{data}
#'   still contains \code{NA}s, \code{model.matrix} may drop those rows, so fewer than
#'   \code{nrow(data)} rows can be returned.
#' @seealso \code{\link[stats]{model.matrix}}, which performs the formula expansion this
#'   function wraps; \code{drop_linearly_dependent_cols} (internal, same file) for the
#'   rank-deficiency cleanup step. Analogous Python API:
#'   \href{https://patsy.readthedocs.io/en/latest/}{patsy}/
#'   \href{https://www.statsmodels.org/stable/gettingstarted.html}{statsmodels formula API}
#'   for formula-based design matrix construction.
#' @keywords internal
#' @export
create_model_matrix_from_features = function(formula, data){
	# For blank data frames...
	if (ncol(data) == 0){
		return(matrix(NA, nrow = nrow(data), ncol = 0))
	}
	
	# now we need to update the numeric model matrix which may have expanded due to new factors, new missingness cols, etc
	mm = model.matrix(formula, data = data)
	
	# Packaged designs/inferences typically handle their own intercept separately (at the front),
	# so we drop the one from model.matrix if it's there.
	if (ncol(mm) > 0 && colnames(mm)[1] == "(Intercept)") {
		mm = mm[, -1, drop = FALSE]
	}
	
	# Standard cleanup: drop linearly dependent columns
	drop_linearly_dependent_cols(mm)$M
}

edi_all_missing_covariates = function(data, columns){
	columns = intersect(columns, names(data))
	columns[vapply(columns, function(name) {
		values = data[[name]]
		length(values) > 0L && all(is.na(values))
	}, logical(1))]
}

# v1.1.0-TODO-330: the design-level cache of Inference model_formula matrices. Every Inference
# object built on one design with one formula builds the same matrix from the same Ximp, so the
# first one stores it and the rest reuse it. The key holds the design's Ximp/Xraw objects
# (identical() is immediate on the same object, and a rebuilt or reassigned Ximp differs), t,
# the design's data_version, the formula's text and the functions it calls as resolved in its
# environment, and the options model.matrix() reads. NULL (no caching) when the formula names
# a variable that is not an analysis column of Ximp: that variable would come from the
# formula's environment, which the key cannot see.
edi_inference_model_matrix_cache_key = function(des_priv, model_formula) {
	if (!is.environment(des_priv) || !exists("inference_model_matrix_cache", envir = des_priv, inherits = FALSE)) return(NULL)
	Ximp = des_priv$Ximp
	env = environment(model_formula)
	if (is.null(Ximp) || !inherits(model_formula, "formula") || !is.environment(env)) return(NULL)
	vars = all.vars(model_formula)
	nms = names(Ximp)
	if (!all(setdiff(vars, ".") %in% nms[!startsWith(nms, ".assignment_only_")])) return(NULL)
	fun_names = setdiff(all.names(model_formula), vars)
	list(
		formula = paste(deparse(model_formula), collapse = "\n"),
		funs = lapply(stats::setNames(fun_names, fun_names), function(f) get0(f, envir = env, mode = "function")),
		Ximp = Ximp,
		Xraw = des_priv$Xraw,
		t = des_priv$t,
		data_version = des_priv$data_version,
		missingness_method = des_priv$missingness_method,
		asserts = should_run_asserts(),
		contrasts = getOption("contrasts"),
		na_action = getOption("na.action")
	)
}

edi_inference_model_matrix_cache_get = function(des_priv, key) {
	if (is.null(key)) return(NULL)
	for (entry in des_priv$inference_model_matrix_cache) {
		if (identical(entry$key, key)) return(entry$X)
	}
	NULL
}

# Stores X under key. Entries built from another Ximp can never match again, so they are dropped;
# at most 16 formulas are kept per design.
edi_inference_model_matrix_cache_put = function(des_priv, key, X) {
	if (is.null(key)) return(invisible(NULL))
	keep = Filter(function(entry) identical(entry$key$Ximp, key$Ximp) && !identical(entry$key, key),
		des_priv$inference_model_matrix_cache)
	des_priv$inference_model_matrix_cache = c(utils::tail(keep, 15L), list(list(key = key, X = X)))
	invisible(NULL)
}

# The one R entry point for dropping design-matrix columns for exact or numerical
# rank deficiency (owner request 2026-11-29, v1.0.7-TODO-251): every inference path
# that reduces a matrix to a full-rank column set calls this, and it calls the
# shared kernel qr_reduce_preserve_cols_cpp(), so the required columns (intercept,
# treatment) are kept whenever they add rank and every path keeps a set spanning
# the same column space. The pieces:
# * Rank is evaluated on a centred, unit-norm copy when an intercept is
#   present and on a unit-norm copy otherwise. The returned columns use the
#   original values and names, including on the full-rank path.
# * `keep_hint` (a keep set from an earlier call, e.g. the previous resampling draw):
#   reused when it holds every required column and still has the full matrix's
#   rank (one more qr()), so the kernel does not rerun on every draw.
# * Otherwise the kernel picks the set, greedily in priority order (below). Its Eigen rank threshold is stricter than
#   `tol`; when it keeps more columns than qr(X, tol) has rank (near-collinear
#   columns), its set is pruned with qr(, tol), required columns first, so a
#   near-collinear column is still dropped as before (v1.0.7-TODO-253: give the
#   kernel a tol argument).
# * implicit_intercept = TRUE: the model has an intercept that X does not carry
#   (threshold models, AFT frailty fits, regressions on pair differences). A
#   constant column is added as required column 1 for the rank check and the
#   kernel, and removed from the result.
# * treatment_col (an index into X): when the treatment is kept but lies in the span
#   of the other columns (a covariate set aliased with the treatment, e.g.
#   xw = w + x1), beta_T is not identified and the kept set (design order, owner
#   ruling DECISION-v1.0.7-TODO-254) decides it. The result says so
#   (treatment_not_identified) and, given the Inference object's self/private,
#   warns once per object, never inside a resampling operation. Checked only on
#   rank-deficient input (one more qr()), so full-rank input costs nothing extra.
# Returns list(X, keep, rank_deficient, treatment_not_identified, dropped); keep is
# sorted, dropped names the removed columns. A required column that adds no rank
# (e.g. a constant treatment) is not in keep: callers check.
edi_reduce_preserve_cols = function(X, required_cols = integer(0), tol = 1e-7, implicit_intercept = FALSE, keep_hint = NULL,
		treatment_col = NULL, self = NULL, private = NULL){
	X = as.matrix(X)
	p = ncol(X)
	unchanged = list(X = X, keep = seq_len(p), rank_deficient = FALSE, treatment_not_identified = FALSE, dropped = character())
	if (p == 0L || nrow(X) == 0L || !is.numeric(X) || any(!is.finite(X))) return(unchanged)
	required_cols = unique(as.integer(required_cols))
	required_cols = required_cols[!is.na(required_cols) & required_cols >= 1L & required_cols <= p]
	offset = if (isTRUE(implicit_intercept)) 1L else 0L
	X_chk = edi_rank_test_scaled_copy(if (offset) cbind(1, X) else X)
	req_chk = if (offset) c(1L, required_cols + 1L) else required_cols
	rank = qr(X_chk, tol = tol)$rank
	if (rank == ncol(X_chk)) return(unchanged)
	finish = function(keep_chk){
		keep_chk = sort(unique(as.integer(keep_chk)))
		keep = if (offset) keep_chk[keep_chk > 1L] - 1L else keep_chk
		nms = colnames(X)
		gone = setdiff(seq_len(p), keep)
		dropped = if (is.null(nms)) paste0("column ", gone) else ifelse(nzchar(nms[gone]), nms[gone], paste0("column ", gone))
		not_identified = FALSE
		t_col = suppressWarnings(as.integer(treatment_col)[1L])
		if (length(t_col) && !is.na(t_col) && t_col >= 1L && t_col <= p && t_col %in% keep) {
			t_chk = t_col + offset
			not_identified = qr(X_chk[, -t_chk, drop = FALSE], tol = tol)$rank == rank
		}
		if (not_identified && !is.null(private)) edi_warn_treatment_not_identified_once(self, private, dropped)
		list(X = X[, keep, drop = FALSE], keep = keep, rank_deficient = TRUE,
			treatment_not_identified = not_identified, dropped = dropped)
	}
	hint = suppressWarnings(sort(unique(as.integer(keep_hint))))
	if (length(hint) && !anyNA(hint) && all(hint >= 1L & hint <= p) && all(required_cols %in% hint)) {
		hint_chk = if (offset) c(1L, hint + 1L) else hint
		if (length(hint_chk) == rank && qr(X_chk[, hint_chk, drop = FALSE], tol = tol)$rank == rank) return(finish(hint_chk))
	}
	# Every column is passed as required, in priority order (the required columns,
	# then the rest in design order), so the kernel's first loop keeps each column
	# that adds rank given the ones before it: the same columns the old qr()$pivot
	# reductions kept. Passing only the required columns would let the kernel pick
	# the rest by residual norm, and when a covariate is aliased with the treatment
	# plus other covariates (beta_T is then not identified) that choice moves beta_T.
	priority = c(req_chk, setdiff(seq_len(ncol(X_chk)), req_chk))
	keep_chk = as.integer(qr_reduce_preserve_cols_cpp(X_chk, as.integer(priority))$keep)
	if (length(keep_chk) > rank) {
		ord = priority[priority %in% keep_chk]
		qr_k = qr(X_chk[, ord, drop = FALSE], tol = tol)
		keep_chk = ord[qr_k$pivot[seq_len(qr_k$rank)]]
	}
	finish(keep_chk)
}

# Warn-once for edi_reduce_preserve_cols() (DECISION-v1.0.7-TODO-254): once per
# Inference object, silent inside a resampling operation; the estimate is still
# returned. Classed edi_treatment_not_identified_warning (field dropped).
edi_warn_treatment_not_identified_once = function(self, private, dropped){
	if (!is.environment(private)) return(invisible(FALSE))
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	if (isTRUE(private$cached_values$treatment_not_identified_warned)) return(invisible(FALSE))
	private$cached_values$treatment_not_identified_warned = TRUE
	who = if (!is.null(self)) paste0(class(self)[1L], ": ") else ""
	dropped = as.character(dropped)
	msg = paste0(
		who, "the treatment effect is not identified from the covariates: the treatment column lies in the span of ",
		"the other columns (a covariate set is aliased with the treatment). Dropped ",
		if (length(dropped)) paste(dropped, collapse = ", ") else "no column",
		" (columns are kept in design order), and the estimate depends on which columns were kept. ",
		"Suppress with suppressWarnings(expr, classes = \"edi_treatment_not_identified_warning\")."
	)
	warning(structure(
		class = c("edi_treatment_not_identified_warning", "warning", "condition"),
		list(message = msg, call = NULL, dropped = dropped)
	))
	invisible(TRUE)
}

# required_cols = NULL (the design-side covariate model matrices, which have no
# intercept or treatment column) keeps the original R qr() reduction; any other
# value routes the rank-deficient case through edi_reduce_preserve_cols().
# Copy of M for the rank test only (v1.0.7-TODO-52): each nonconstant column
# centred (when M has a nonzero constant column, so the span is unchanged) and
# scaled to unit norm; a nonzero constant column becomes a column of ones. The
# rank and the pivot order then do not depend on covariate units or offsets. The
# raw M lost an innocent column once its singular-value ratio fell below ~1e-8
# (survival::colon with age + 3e4: Eigen rank 10 of 11, `surg` dropped silently,
# InferenceContinOLS 167.94 vs lm 163.77). A column that is exactly constant
# keeps its identity; an all-zero column stays zero.
edi_rank_test_scaled_copy = function(M){
	is_const = apply(M, 2L, function(x) all(x == x[1L]))
	has_intercept = any(is_const & M[1L, ] != 0)
	S = M
	for (j in seq_len(ncol(M))) {
		if (is_const[j]) {
			S[, j] = if (M[1L, j] != 0) 1 else 0
		} else {
			x = M[, j]
			x = x / max(abs(x))
			if (has_intercept) x = x - mean(x)
			nx = sqrt(sum(x^2))
			S[, j] = if (nx > 0) x / nx else 0
		}
	}
	S
}

drop_linearly_dependent_cols = function(M, required_cols = NULL){
	M = as.matrix(M)
	js = seq_len(ncol(M))
	if (nrow(M) == 0L || ncol(M) == 0L) {
		return(list(M = M, js = js))
	}
	if (!is.numeric(M) || any(!is.finite(M))) {
		return(list(M = M, js = js))
	}
	if (ncol(M) > 0){
		# Use a standard tolerance for rank detection, on a unit-free copy
		# (edi_rank_test_scaled_copy(), v1.0.7-TODO-52).
		tol = 1e-7
		S = edi_rank_test_scaled_copy(M)
		rank = matrix_rank_cpp(S, tol = tol)
		if (rank != ncol(M) && !is.null(required_cols)){
			reduced = edi_reduce_preserve_cols(M, required_cols, tol = tol)
			return(list(M = reduced$X, js = reduced$keep))
		}
		if (rank != ncol(M)){
			# Use the same tolerance for R's qr() to be consistent
			qrX = qr(S, tol = tol)
			# QR pivot contains indices of columns in order of their 'independence'
			# but we should trust our matrix_rank_cpp's rank estimate.
			actual_rank = min(rank, qrX$rank)
			js = qrX$pivot[seq_len(actual_rank)]
			M = M[, js, drop = FALSE]
		}
	}
	list(M = M, js = js)
}

drop_highly_correlated_cols = function(M, threshold = 0.99){
	M = as.matrix(M)
	js = seq_len(ncol(M))
	if (ncol(M) <= 1) return(list(M = M, js = js))
	# Drop zero-variance (constant) columns first so they don't produce NA
	# correlations that could accidentally flag the treatment column for removal
	const_cols = which(apply(M, 2, edi_var) == 0)
	if (length(const_cols) > 0) {
		M = M[, -const_cols, drop = FALSE]
		js = js[-const_cols]
		if (ncol(M) <= 1) return(list(M = M, js = js))
	}
	repeat {
		R = suppressWarnings(edi_cor(M))
		pairs = which(abs(R) > threshold, arr.ind = TRUE)
		pairs = pairs[pairs[, 1] < pairs[, 2], , drop = FALSE]
		if (nrow(pairs) == 0) break
		j_kill = unique(pairs[, 2])
		M = M[, -j_kill, drop = FALSE]
		js = js[-j_kill]
		if (ncol(M) <= 1) break
	}
	list(M = M, js = js)
}


# v1.0.6-TODO-61: names of the analysis columns that the design formula names
# explicitly but that are constant among the rows seen so far (e.g. a factor
# whose second level has not been enrolled yet). These are dropped before
# model.matrix() like any constant column, so the formula would not find them.
constant_formula_named_columns = function(formula, data, is_constant_analysis_col){
	if (!any(is_constant_analysis_col)) return(character(0))
	formula_vars = setdiff(all.vars(formula), ".")
	if (length(formula_vars) == 0L) return(character(0))
	intersect(formula_vars, names(data)[is_constant_analysis_col])
}

# v1.0.6-TODO-61: build the model matrix when some formula-named columns are
# constant. Each such column goes back in as a numeric placeholder (its value if
# numeric or logical, else 0, since model.matrix() refuses a one-level factor);
# every model-matrix column it produces is then constant and is dropped, as a
# constant covariate carries no information. Used only on that path, so designs
# whose formula columns all vary build their model matrix exactly as before.
create_model_matrix_with_constant_formula_columns = function(formula, data, full_data, const_cols){
	# A zero-column data.table has nrow() == 0, so rebuild the row count.
	data = if (ncol(data) == 0L) data.frame(row.names = seq_len(length(full_data[[const_cols[1L]]]))) else as.data.frame(data)
	for (col in const_cols){
		v = full_data[[col]]
		data[[col]] = if (is.numeric(v) || is.logical(v)) as.numeric(v) else rep(0, length(v))
	}
	mm = model.matrix(formula, data = data)
	if (ncol(mm) > 0 && colnames(mm)[1] == "(Intercept)") {
		mm = mm[, -1, drop = FALSE]
	}
	if (ncol(mm) > 0){
		is_const = vapply(seq_len(ncol(mm)), function(j) length(unique(mm[, j])) <= 1L, logical(1))
		mm = mm[, !is_const, drop = FALSE]
	}
	if (ncol(mm) == 0L) return(matrix(NA_real_, nrow = nrow(data), ncol = 0L))
	drop_linearly_dependent_cols(mm)$M
}

# Build a count or proportion model component using the full fit's retained columns.
edi_build_component_matrix = function(private, model_formula, selected_colnames, treatment_name) {
	if (identical(model_formula, ~ .)) {
		X_cov = private$get_X()
	} else {
		X_imp = private$des_obj$get_X_imp()
		X_cov = if (is.null(X_imp)) matrix(NA_real_, nrow = private$n, ncol = 0) else
			edi_drop_perfect_predictor_cols(private, create_model_matrix_from_features(model_formula, X_imp))
	}
	if (!is.null(selected_colnames)) {
		X_cov = if (is.null(X_cov) || !length(selected_colnames)) matrix(NA_real_, nrow = private$n, ncol = 0) else
			as.matrix(X_cov[, intersect(selected_colnames, colnames(X_cov)), drop = FALSE])
	}
	if (is.null(X_cov) || ncol(as.matrix(X_cov)) == 0L) {
		X_fit = cbind(1, private$w)
		colnames(X_fit) = c("(Intercept)", treatment_name)
		return(X_fit)
	}
	X_fit = cbind(1, private$w, as.matrix(X_cov))
	colnames(X_fit)[1:2] = c("(Intercept)", treatment_name)
	X_fit
}

# Refs: v1.1.0-TODO-272
#' Intercept + Treatment (+ Covariates) Design Matrix
#'
#' Shared body of \code{private$build_design_matrix} for classes whose design is
#' an intercept column, a treatment column and, when present, the covariate matrix
#' Used by InferenceCountQuasiPoisson, InferenceIncidGCompAbstract,
#' InferenceIncidRiskDiff, InferenceOrdinalGCompMeanDiff and InferencePropBetaRegr.
#'
#' @param X_cov covariate matrix (\code{private$get_X()}); \code{NULL} or zero columns
#'   gives the two-column design.
#' @param w treatment vector (\code{private$w}).
#' @keywords internal
#' @noRd
intercept_treatment_covariate_design_matrix = function(X_cov, w){
	if (is.null(X_cov) || ncol(X_cov) == 0) {
		X = cbind(`(Intercept)` = 1, treatment = w)
	} else {
		X = cbind(`(Intercept)` = 1, treatment = w, X_cov)
	}
	X
}

# v1.0.7-TODO-53: the random-intercept GLMM / CLMM kernels (L-BFGS on the raw
# columns) stop short on badly scaled covariates: on survival::colon with
# age x 1000 or age + 1e5, fast_ordinal_glmm_cpp and fast_ordinal_clmm_cpp return
# converged = FALSE (gradient norm 10-70), and the KK ordinal classes return NA.
# Centring and scaling a covariate column changes only the cutpoints / intercept
# and that column's own coefficient, never beta_T, so the columns of `df` other
# than `keep` whose scale is far from 1 (sd > 100 or < 0.01, or
# |mean| > 100 * max(1, sd)) are replaced by (x - mean) / sd. Ordinary covariates
# (e.g. age in years) are left alone, so their fits are unchanged bit for bit.
edi_standardize_badly_scaled_covariates = function(df, keep = "w"){
	if (is.null(df) || !NCOL(df)) return(df)
	for (nm in setdiff(colnames(df), keep)) {
		x = df[[nm]]
		if (!is.numeric(x) || anyNA(x) || any(!is.finite(x)) || length(x) < 2L) next
		m = mean(x)
		s = edi_sd(x)
		if (!(s > 0)) next
		if (s > 100 || s < 0.01 || abs(m) > 100 * max(1, s)) df[[nm]] = (x - m) / s
	}
	df
}
