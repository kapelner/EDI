# Random-forest covariate imputation, native.
#
# A port of the chained random-forest imputation of the R package missRanger
# (version 2.6.1, Michael Mayer, GPL >= 2; functions missRanger(),
# predict.missRanger() and imputeUnivariate()), which is the algorithm of
# Stekhoven and Buehlmann's missForest run on ranger forests. The forests come
# from the ranger 0.18.0 C++ core vendored in src/ranger/ (Marvin N. Wright et
# al.), through edi_ranger_train_cpp() / edi_ranger_predict_cpp(). See
# inst/COPYRIGHTS.
#
# Ported: formula . ~ . (every column), pmm.k = 0 (no predictive mean matching),
# num.trees / mtry / min.node.size / max.depth / replace / sample.fraction /
# maxiter, no case weights, and predict(iter = ...). The public entry points are
# edi_missranger() and edi_missranger_predict() (always rng = "edi"); EDI's
# designs and the golden tests call the internal .edi_missranger_impl() /
# .edi_missranger_predict_impl().
#
# Seeding (rng):
#   "edi"      (default) every forest seed and every univariate draw is derived
#              from base_seed and a draw counter (SplitMix64, then EDI's
#              portable Mersenne-Twister); R's RNG is never used, so
#              .Random.seed is untouched and results do not depend on the
#              thread count.
#   "r_compat" (tests only) the seeds are drawn from R's RNG exactly as
#              missRanger + ranger draw them when seed = NULL (one runif() per
#              forest fit and per prediction, sample() for univariate
#              imputation). Since the forest core draws from EDI's portable
#              generator (2026-12-15) the imputed values are no longer
#              bit-identical to missRanger's; only the seeding scheme matches.

# Counter offset for the draws of the incremental predict step under rng = "edi",
# so they never reuse a full fit's streams.
edi_forest_imputation_predict_stream = 2^40

# A draw source shared by one imputation call: next_seed() gives the next forest
# seed, sample_from(x, k) draws k values with replacement from x.
edi_forest_rng = function(rng, base_seed, counter_start = 0) {
	counter = counter_start
	if (identical(rng, "r_compat")) {
		list(
			next_seed = function() {
				s = floor(stats::runif(1, 0, .Machine$integer.max))
				if (s < 1) 1 else s
			},
			# sample() as missRanger calls it (including its length-one quirk)
			sample_from = function(x, k) sample(x, k, replace = TRUE)
		)
	} else {
		base = if (is.null(base_seed) || is.na(base_seed)) 1 else as.numeric(base_seed)
		list(
			next_seed = function() {
				counter <<- counter + 1
				edi_imputation_seed_cpp(base, counter)
			},
			sample_from = function(x, k) {
				counter <<- counter + 1
				x[edi_sample_with_replacement_cpp(length(x), as.integer(k), edi_imputation_seed_cpp(base, counter))]
			}
		)
	}
}

# ranger()'s conversion of a feature data frame to its numeric matrix under
# respect.unordered.factors = "ignore": characters become factors, factors are
# re-levelled to the training levels at prediction time (new levels appended),
# then data.matrix() takes factor / logical codes.
edi_forest_feature_matrix = function(x, covariate_levels = NULL) {
	char_cols = vapply(x, is.character, logical(1L))
	if (any(char_cols)) x[char_cols] = lapply(x[char_cols], factor)
	if (!is.null(covariate_levels)) {
		for (j in seq_along(x)) {
			lev = covariate_levels[[j]]
			if (!is.null(lev)) {
				xx = x[[j]]
				x[[j]] = factor(xx, levels = c(lev, setdiff(levels(xx), lev)), exclude = NULL)
			}
		}
	}
	x = data.matrix(x)
	storage.mode(x) = "double"
	x
}

# Forest settings (missRanger's / ranger's defaults; NULL = ranger's default).
edi_forest_settings = function(num_trees = 500L, mtry = NULL, min_node_size = NULL, max_depth = NULL,
		replace = TRUE, sample_fraction = if (replace) 1 else 0.632) {
	list(num_trees = as.integer(num_trees), mtry = mtry, min_node_size = min_node_size, max_depth = max_depth,
		replace = isTRUE(replace), sample_fraction = as.numeric(sample_fraction))
}

# One forest: the native counterpart of ranger(x = x, y = y, ...). Returns what
# the imputation loop needs. A user mtry larger than the number of features for
# this variable is capped at that number (ranger would stop).
edi_forest_fit = function(x, y, seed, num_threads, settings = edi_forest_settings()) {
	is_class = is.factor(y) || is.logical(y)
	covariate_levels = NULL
	char_cols = vapply(x, is.character, logical(1L))
	if (any(char_cols)) x[char_cols] = lapply(x[char_cols], factor)
	if (any(vapply(x, is.factor, logical(1L)))) covariate_levels = lapply(x, levels)
	xm = edi_forest_feature_matrix(x)
	mtry = if (is.null(settings$mtry)) 0L else as.integer(min(settings$mtry, ncol(xm)))
	res = edi_ranger_train_cpp(xm, as.numeric(y), if (is_class) 1L else 3L, settings$num_trees, mtry,
		if (is.null(settings$min_node_size)) 0L else as.integer(settings$min_node_size),
		if (is.null(settings$max_depth)) 0L else as.integer(settings$max_depth),
		settings$replace, settings$sample_fraction, as.integer(num_threads), seed)
	if (is_class) {
		oob = res$predictions
		err = res$prediction.error
	} else {
		# missRanger: 1 - r.squared, with ranger's r.squared = 1 - MSE / var(y)
		r_squared = 1 - res$prediction.error / edi_var(y)
		err = 1 - r_squared
		oob = res$predictions
	}
	list(forest = res$forest, independent_variable_names = colnames(x), covariate_levels = covariate_levels,
		classification = is_class, levels = if (is.factor(y)) levels(y) else NULL, oob_predictions = oob,
		pred_error = err)
}

# Predictions of a forest from edi_forest_fit() for the rows of newdata
# (factor responses come back as factors, as predict.ranger() returns them).
edi_forest_predict = function(fit, newdata, seed, num_threads) {
	x = newdata[, fit$independent_variable_names, drop = FALSE]
	xm = edi_forest_feature_matrix(x, fit$covariate_levels)
	pred = edi_ranger_predict_cpp(fit$forest, xm, seed, as.integer(num_threads))
	if (fit$classification && !is.null(fit$levels)) {
		pred = factor(pred, levels = seq_along(fit$levels), labels = fit$levels)
	}
	pred
}

# missRanger's .check_response() / .check_feature()
edi_forest_check_response = function(x) is.numeric(x) || is.factor(x) || is.character(x) || is.logical(x)
edi_forest_check_feature = function(x) mode(x) %in% c("numeric", "character", "logical")

# missRanger(data, formula = . ~ ., pmm.k = 0, num.trees, mtry, min.node.size,
# max.depth, replace, sample.fraction, maxiter, verbose = 0, num.threads,
# keep_forests, data_only = !keep_forests), seeded as described at the top of
# this file. Returns the imputed data frame, or (keep_forests = TRUE) an
# "edi_missranger" list with the imputed data and what the predict step needs.
.edi_missranger_impl = function(data, num_trees = 500L, mtry = NULL, min_node_size = NULL, max_depth = NULL,
		replace = TRUE, sample_fraction = if (replace) 1 else 0.632, maxiter = 10L, num_threads = 1L,
		keep_forests = FALSE, rng = c("edi", "r_compat"), base_seed = 1L) {
	rng = match.arg(rng)
	draws = edi_forest_rng(rng, base_seed)
	settings = edi_forest_settings(num_trees, mtry, min_node_size, max_depth, replace, sample_fraction)
	new_fit = function(data, data_raw, forests, to_impute, impute_by, best_iter, pred_errors) {
		structure(list(data = data, data_raw = data_raw, forests = forests, to_impute = to_impute,
			impute_by = impute_by, best_iter = best_iter, pred_errors = pred_errors, settings = settings,
			seed = base_seed), class = "edi_missranger")
	}
	data = as.data.frame(data)
	stopifnot(
		"'data' should have at least one row and one column!" = dim(data) >= 1L
	)
	data_raw = data

	to_impute = colnames(data)
	impute_by = colnames(data)

	# Variables with some but not all missings, of a type ranger can use as response
	ok = vapply(data[, to_impute, drop = FALSE], function(z) anyNA(z) && !all(is.na(z)), logical(1L))
	to_impute = to_impute[ok]
	ok = vapply(data[, to_impute, drop = FALSE], edi_forest_check_response, logical(1L))
	to_impute = to_impute[ok]

	nothing = function() {
		if (!keep_forests) return(data)
		new_fit(data, data_raw, NULL, character(0), character(0), 0L, NULL)
	}
	if (length(to_impute) == 0L) return(nothing())

	# Sort variables by increasing number of missings
	data_NA = is.na(data[, to_impute, drop = FALSE])
	to_impute = names(sort(colSums(data_NA)))

	# Variables used to impute: in to_impute or complete; usable as features; not constant
	ok = impute_by %in% to_impute | !vapply(data[, impute_by, drop = FALSE], anyNA, logical(1L))
	impute_by = impute_by[ok]
	ok = vapply(data[, impute_by, drop = FALSE], edi_forest_check_feature, logical(1L))
	impute_by = impute_by[ok]
	ok = vapply(data[, impute_by, drop = FALSE], function(z) length(unique(z[!is.na(z)])) > 1L, logical(1L))
	impute_by = impute_by[ok]

	completed = setdiff(impute_by, to_impute)
	j = 1L
	crit = TRUE
	pred_error = rep(1, length(to_impute))
	names(pred_error) = to_impute
	pred_errors = list()
	forests = list()
	forests_last = list()

	while (crit && j <= maxiter) {
		data_last = data
		pred_error_last = pred_error
		if (keep_forests) forests_last = forests

		for (v in to_impute) {
			v.na = data_NA[, v]
			xvars = setdiff(completed, v)

			if (length(xvars) == 0L) {
				# missRanger's imputeUnivariate()
				z = data[[v]]
				na = is.na(z)
				if ((s = sum(na))) z[na] = draws$sample_from(z[!na], s)
				data[[v]] = z
			} else {
				y = data[[v]][!v.na]
				is_char = is.character(y)
				if (is_char) y = as.factor(y)

				fit = edi_forest_fit(data[!v.na, xvars, drop = FALSE], y, draws$next_seed(), num_threads, settings)
				pred = edi_forest_predict(fit, data[v.na, xvars, drop = FALSE], draws$next_seed(), num_threads)
				if (is.logical(y)) {
					pred = as.logical(pred)
				} else if (is_char) {
					pred = as.character(pred)
				}
				data[v.na, v] = pred

				pred_error[[v]] = fit$pred_error
				if (is.nan(pred_error[[v]])) pred_error[[v]] = 0

				if (keep_forests) {
					fit$oob_predictions = NULL
					forests[[v]] = fit
				}
			}

			if (j == 1L && (v %in% impute_by)) completed = union(completed, v)
		}

		pred_errors[[j]] = pred_error
		crit = mean(pred_error) < mean(pred_error_last)
		j = j + 1L
	}

	# Take the current iteration if (a) the iteration before did not impute yet
	# or (b) we had to stop before performance worsened
	if (j == 2L || (j > maxiter && crit)) {
		data_last = data
		best_iter = j - 1L
		if (keep_forests) forests_last = forests
	} else {
		best_iter = j - 2L
	}

	if (!keep_forests) return(data_last)
	new_fit(data_last, data_raw, forests_last, to_impute, impute_by, best_iter, do.call(rbind, pred_errors))
}

# predict.missRanger(object, newdata, pmm.k = 0, iter = iter, seed = seed,
# verbose = 0, num.threads = num_threads): imputes the missing values of
# newdata from the forests of .edi_missranger_impl(keep_forests = TRUE). Under
# rng = "r_compat" the caller passes the seed missRanger would set.seed() with.
.edi_missranger_predict_impl = function(object, newdata, seed, num_threads = 1L, iter = 4L,
		rng = c("edi", "r_compat")) {
	rng = match.arg(rng)
	newdata = as.data.frame(newdata)
	stopifnot(
		"'newdata' should have at least one row!" = nrow(newdata) >= 1L
	)
	data_raw = object$data_raw

	to_impute = intersect(object$to_impute, colnames(newdata))
	to_fill = is.na(newdata[, to_impute, drop = FALSE])
	missing_counts = colSums(to_fill)
	to_impute = to_impute[missing_counts > 0L]
	to_fill = to_fill[, to_impute, drop = FALSE]
	if (length(to_impute) == 0L) return(newdata)

	impute_by = object$impute_by
	if (!all(impute_by %in% colnames(newdata))) {
		stop("Variables not present in 'newdata': ", paste(setdiff(impute_by, colnames(newdata)), collapse = ", "))
	}
	only_impute_by = setdiff(impute_by, to_impute)
	if (length(only_impute_by) > 0L && anyNA(newdata[, only_impute_by])) {
		stop("Missing values in ", paste(only_impute_by, collapse = ", "), " not allowed.")
	}
	for (v in union(to_impute, impute_by)) {
		v_new = newdata[[v]]
		v_orig = data_raw[[v]]
		if (all(is.na(v_new))) next
		if (!identical(class(v_new), class(v_orig))) {
			stop("Inconsistency between 'newdata' and original data in variable ", v)
		}
		if (v %in% to_impute && is.factor(v_new) && !identical(levels(v_new), levels(v_orig))) {
			if (all(levels(v_new) %in% levels(v_orig))) {
				newdata[[v]] = factor(v_new, levels(v_orig), ordered = is.ordered(v_orig))
			} else {
				stop("New factor levels seen in variable to impute: ", v)
			}
		}
	}

	if (identical(rng, "r_compat")) {
		set.seed(seed)
		draws = edi_forest_rng("r_compat", NULL)
	} else {
		draws = edi_forest_rng("edi", seed, counter_start = edi_forest_imputation_predict_stream)
	}

	# Univariate imputation
	for (v in to_impute) {
		bad = to_fill[, v]
		v_orig = data_raw[[v]]
		donors = draws$sample_from(v_orig[!is.na(v_orig)], sum(bad))
		if (all(bad)) {
			newdata[[v]] = donors
		} else {
			newdata[[v]][bad] = donors
		}
	}

	if (length(impute_by) == 0L || iter == 0L) return(newdata)

	if (is.null(object$forests)) stop("No random forests in 'object'.")

	forests_missing = setdiff(to_impute, names(object$forests))
	if (length(forests_missing) > 0L) to_impute = setdiff(to_impute, forests_missing)

	# Rows of "hard case"? If not, one iteration suffices
	hard_cols = intersect(to_impute, impute_by)
	hard_rows = rowSums(to_fill[, hard_cols, drop = FALSE]) > 1L
	if (!any(hard_rows)) iter = 1L

	hard_counts = colSums(to_fill[hard_rows, hard_cols, drop = FALSE])
	to_impute = c(hard_cols[order(hard_counts, decreasing = TRUE)], setdiff(to_impute, hard_cols))

	for (j in seq_len(iter)) {
		for (v in to_impute) {
			pred = edi_forest_predict(object$forests[[v]], newdata[to_fill[, v], , drop = FALSE], draws$next_seed(),
				num_threads)
			if (is.logical(newdata[[v]])) {
				pred = as.logical(pred)
			} else if (is.character(newdata[[v]])) {
				pred = as.character(pred)
			}
			newdata[[v]][to_fill[, v]] = pred
		}
		if (j == 1L && iter > 1L) {
			to_fill = to_fill & hard_rows
			hard_counts = colSums(to_fill[, to_impute, drop = FALSE])
			to_impute = to_impute[hard_counts > 0L]
		}
	}
	newdata
}

#' Chained random-forest imputation of missing values
#'
#' Fills in the missing values of a data frame by chained random-forest imputation: the
#' algorithm of \pkg{missForest} (Stekhoven and Buehlmann, 2012) as implemented by
#' \pkg{missRanger} (Mayer, 2025), run natively on EDI's random-forest engine, which is
#' derived from the C++ core of \pkg{ranger} (Wright and Ziegler, 2017). This is the
#' imputation EDI's designs use for \code{missingness_method = "impute"}; it needs neither
#' \pkg{missRanger} nor \pkg{ranger} installed.
#'
#' Each variable with some (but not all) values missing is imputed in turn, in order of
#' increasing number of missing values, by a random forest grown on the other variables
#' (regression for numeric variables, classification for factors, logicals and characters).
#' A variable joins the predictors once it has been imputed. The sweep is repeated until
#' the mean out-of-bag prediction error stops improving or \code{maxiter} sweeps have run,
#' and the imputation of the best sweep is returned. The out-of-bag error is
#' \eqn{1 - R^2} for a numeric variable and the misclassification rate otherwise. A
#' variable with no usable predictors is imputed by drawing from its observed values.
#' Observed values are never changed. Columns of other types (for example lists) are left
#' as they are.
#'
#' \strong{Reproducibility.} Every forest seed and every random draw is derived from
#' \code{seed} and a draw counter, so the same data and \code{seed} always give the same
#' imputed values, whatever \code{num_threads} is. R's random number generator is not used:
#' \code{.Random.seed} is left untouched.
#'
#' \strong{Differences from \pkg{missRanger}.} All columns are imputed and used as
#' predictors (the formula \code{. ~ .}); predictive mean matching (\code{pmm.k}) and case
#' weights are not supported; the forests use \pkg{ranger}'s default split rules (variance
#' for regression, Gini for classification) with unordered factors split on their integer
#' codes, as \pkg{missRanger} does by default. The random numbers come from EDI's own
#' seeding rather than from R's generator, so imputed values differ from \pkg{missRanger}'s
#' for the same \code{set.seed()}, though they are draws of the same procedure.
#'
#' @param data A data frame (or \code{data.table}) with missing values.
#' @param num_trees Number of trees per forest.
#' @param mtry Number of candidate predictors at each split; \code{NULL} (default) uses
#'   the square root of the number of predictors, rounded down. Capped at the number of
#'   predictors available for each variable.
#' @param min_node_size Minimal node size to split at; \code{NULL} (default) uses 5 for
#'   regression and 1 for classification.
#' @param max_depth Maximal tree depth; \code{NULL} (default) means unlimited.
#' @param replace Draw each tree's sample with replacement (default) or without.
#' @param sample_fraction Fraction of the rows drawn for each tree; defaults to 1 with
#'   replacement and 0.632 without.
#' @param maxiter Maximal number of imputation sweeps.
#' @param keep_forests If \code{TRUE}, return an \code{edi_missranger} object that keeps the
#'   forests of the selected sweep, so that \code{\link{edi_missranger_predict}()} can impute
#'   new rows later; if \code{FALSE} (default), return only the imputed data.
#' @param seed A nonnegative integer that determines all random draws.
#' @param num_threads Number of threads used to grow and apply each forest. Results do not
#'   depend on it.
#' @return With \code{keep_forests = FALSE}, the imputed data, of the same class as
#'   \code{data}. With \code{keep_forests = TRUE}, an object of class \code{edi_missranger}:
#'   a list with \code{data} (the imputed data as a data frame), \code{data_raw} (the input),
#'   \code{forests} (one forest per imputed variable), \code{to_impute} (the imputed
#'   variables, in imputation order), \code{impute_by} (the variables used as predictors),
#'   \code{best_iter} (the selected sweep), \code{pred_errors} (out-of-bag errors, one row
#'   per sweep), \code{settings} and \code{seed}.
#' @references
#' Stekhoven, D. J. and Buehlmann, P. (2012). MissForest: non-parametric missing value
#' imputation for mixed-type data. \emph{Bioinformatics} 28(1), 112-118.
#'
#' Wright, M. N. and Ziegler, A. (2017). ranger: a fast implementation of random forests
#' for high dimensional data in C++ and R. \emph{Journal of Statistical Software} 77(1), 1-17.
#'
#' Mayer, M. (2025). missRanger: Fast Imputation of Missing Values. R package version
#' 2.6.1, \url{https://CRAN.R-project.org/package=missRanger}.
#' @seealso \code{\link{edi_missranger_predict}()}
#' @examples
#' set.seed(1)
#' X = data.frame(x1 = rnorm(60), g = factor(sample(c("a", "b"), 60, TRUE)))
#' X$x2 = X$x1 + rnorm(60, sd = 0.3)
#' X$x1[c(3, 8, 20)] = NA
#' X$g[c(5, 9)] = NA
#' imputed = edi_missranger(X, num_trees = 50, seed = 7)
#' anyNA(imputed)
#'
#' fit = edi_missranger(X[1:50, ], num_trees = 50, keep_forests = TRUE, seed = 7)
#' fit
#' edi_missranger_predict(fit, X[51:60, ])
#' @export
edi_missranger = function(data, num_trees = 500L, mtry = NULL, min_node_size = NULL, max_depth = NULL,
		replace = TRUE, sample_fraction = if (replace) 1 else 0.632, maxiter = 10L, keep_forests = FALSE,
		seed = 1L, num_threads = 1L) {
	assertDataFrame(data, min.rows = 1L, min.cols = 1L)
	assertCount(num_trees, positive = TRUE)
	assertCount(mtry, positive = TRUE, null.ok = TRUE)
	assertCount(min_node_size, positive = TRUE, null.ok = TRUE)
	assertCount(max_depth, positive = TRUE, null.ok = TRUE)
	assertFlag(replace)
	assertNumber(sample_fraction, lower = 0, upper = 1)
	if (sample_fraction <= 0) stop("edi_missranger(): sample_fraction must be greater than 0.", call. = FALSE)
	assertCount(maxiter, positive = TRUE)
	assertFlag(keep_forests)
	assertCount(seed)
	assertCount(num_threads, positive = TRUE)
	out = .edi_missranger_impl(data, num_trees = num_trees, mtry = mtry, min_node_size = min_node_size,
		max_depth = max_depth, replace = replace, sample_fraction = sample_fraction, maxiter = maxiter,
		num_threads = num_threads, keep_forests = keep_forests, rng = "edi", base_seed = seed)
	if (keep_forests) return(out)
	edi_forest_restore_class(out, data)
}

#' Impute new rows from a kept random-forest imputation
#'
#' Imputes the missing values of new rows from the forests kept by
#' \code{\link{edi_missranger}(keep_forests = TRUE)}, without refitting: the counterpart of
#' \pkg{missRanger}'s \code{predict()} method. Each missing value is first drawn from the
#' observed values of its variable in the original data; then the variables are predicted
#' from their forests, repeated \code{iter} times when a row misses more than one predictor.
#' Rows already complete are returned unchanged.
#'
#' Draws are derived from \code{seed} (by default the seed of the fit), so results are
#' reproducible, do not depend on \code{num_threads}, and leave \code{.Random.seed}
#' untouched.
#'
#' @param object An \code{edi_missranger} object from \code{edi_missranger(keep_forests = TRUE)}.
#' @param newdata A data frame with the same columns (names and classes) as the data the
#'   forests were fit on. Factor levels of an imputed variable must be among the original ones.
#' @param iter Number of prediction sweeps for rows that miss several variables.
#' @param seed A nonnegative integer that determines the random draws; \code{NULL} (default)
#'   uses the seed \code{object} was fit with.
#' @param num_threads Number of threads used to apply each forest.
#' @return \code{newdata} with its missing values imputed, of the same class as \code{newdata}.
#' @seealso \code{\link{edi_missranger}()}
#' @examples
#' set.seed(2)
#' X = data.frame(x1 = rnorm(80), x2 = rnorm(80))
#' X$x3 = X$x1 - X$x2 + rnorm(80, sd = 0.2)
#' X$x3[c(4, 15, 66, 70)] = NA
#' fit = edi_missranger(X[1:60, ], num_trees = 50, keep_forests = TRUE, seed = 3)
#' edi_missranger_predict(fit, X[61:80, ])
#' @export
edi_missranger_predict = function(object, newdata, iter = 4L, seed = NULL, num_threads = 1L) {
	assertClass(object, "edi_missranger")
	assertDataFrame(newdata, min.rows = 1L)
	assertCount(iter)
	assertCount(seed, null.ok = TRUE)
	assertCount(num_threads, positive = TRUE)
	if (is.null(seed)) seed = object$seed
	out = .edi_missranger_predict_impl(object, newdata, seed = seed, num_threads = num_threads, iter = iter,
		rng = "edi")
	edi_forest_restore_class(out, newdata)
}

# Return imputed data with the class of the input (data.table in, data.table out).
edi_forest_restore_class = function(out, like) {
	if (data.table::is.data.table(like)) return(data.table::as.data.table(out))
	out
}

#' @export
print.edi_missranger = function(x, ...) {
	cat("Chained random-forest imputation (edi_missranger)\n")
	cat("  rows:", NROW(x$data), " columns:", NCOL(x$data), "\n")
	if (!length(x$to_impute)) {
		cat("  nothing to impute\n")
		return(invisible(x))
	}
	n_missing = colSums(is.na(x$data_raw[, x$to_impute, drop = FALSE]))
	cat("  imputed variables:", paste0(x$to_impute, " (", n_missing, ")", collapse = ", "), "\n")
	cat("  predictors:", if (length(x$impute_by)) paste(x$impute_by, collapse = ", ") else "none", "\n")
	cat("  selected sweep:", x$best_iter, " trees per forest:", x$settings$num_trees, " seed:", x$seed, "\n")
	if (!is.null(x$pred_errors) && x$best_iter >= 1L && x$best_iter <= NROW(x$pred_errors)) {
		cat("  mean out-of-bag error at the selected sweep:", format(mean(x$pred_errors[x$best_iter, ]), digits = 4), "\n")
	}
	cat("  forests kept:", length(x$forests), "(use edi_missranger_predict() on new rows)\n")
	invisible(x)
}
