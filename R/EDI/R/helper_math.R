# Small numeric utilities: logit/inverse-logit transforms and mode calculation.

#' Logit (Log-Odds) Transform
#'
#' Computes the logit (log-odds) function \eqn{\mathrm{logit}(p) = \log\left(p /
#' (1-p)\right)}, the canonical link function for binomial/logistic-family
#' models throughout this package. \code{p} is first clamped to
#' \eqn{[\code{zero\_one\_logit\_clamp}, 1 - \code{zero\_one\_logit\_clamp}]}
#' before transforming, so exact \code{0} or \code{1} inputs (which would
#' otherwise map to \eqn{-\infty}/\eqn{\infty}) instead return a large but
#' finite value; this is what lets proportion/fractional responses with mass
#' exactly at the boundary be used as pseudo-continuous inputs to logit-scale
#' machinery elsewhere in the package (e.g. \code{\link{fast_ols_cpp}}-backed
#' logit-transform-then-OLS shortcuts) without producing non-finite values.
#'
#' @param p The value(s) to transform, nominally in \verb{(0, 1)} (values
#'   outside that range, or exactly 0/1, are clamped rather than rejected).
#' @param zero_one_logit_clamp The clamping distance from the 0/1 boundaries
#'   applied to \code{p} before transforming. Default \code{.Machine$double.eps}.
#' @return The logit-transformed value(s) as a real number (or vector), the same
#'   length as \code{p}.
#' @seealso \code{\link{inv_logit}} for the inverse transform.
#' @examples
#' logit(0.25)
#' @export
logit = function(p, zero_one_logit_clamp = .Machine$double.eps){
	p = pmax(zero_one_logit_clamp, pmin(1 - zero_one_logit_clamp, p))
	log(p / (1 - p))
}

#' Inverse Logit (Logistic) Function
#'
#' Computes the inverse logit (standard logistic sigmoid) function,
#' \eqn{\mathrm{logit}^{-1}(x) = 1/(1 + e^{-x})}, the canonical mean function
#' for binomial/logistic-family models throughout this package (mapping a
#' linear predictor on the log-odds scale back to a probability). The result is
#' clamped to \eqn{[\code{zero\_one\_logit\_clamp}, 1 -
#' \code{zero\_one\_logit\_clamp}]} before being returned, so an extreme
#' \code{x} (e.g. from a poorly identified or diverging fit) cannot produce an
#' exact \code{0} or \code{1} probability that would later cause a \code{-Inf}/
#' \code{NaN} when log-transformed downstream (e.g. in a log-likelihood).
#'
#' @param x Any real number (or vector), typically a fitted linear predictor
#'   \eqn{\eta = x_i^\top\beta} on the log-odds scale.
#' @param zero_one_logit_clamp The clamping distance from the 0/1 boundaries
#'   applied to the result. Default \code{.Machine$double.eps}.
#' @return The inverse-logit-transformed value(s), in \verb{(0, 1)}, the same
#'   length as \code{x}.
#' @seealso \code{\link{logit}} for the forward transform.
#' @examples
#' inv_logit(0)
#' @export
inv_logit = function(x, zero_one_logit_clamp = .Machine$double.eps){
	p = 1 / (1 + exp(-x))
	pmax(zero_one_logit_clamp, pmin(1 - zero_one_logit_clamp, p))
}

#' Sample Mode
#'
#' Thin R wrapper around \code{sample_mode_cpp()}, which returns the most
#' frequently occurring value in \code{data}. Integer, logical, double,
#' character, and factor vectors are all supported (dispatched internally on
#' \code{TYPEOF(data)}; factors preserve their \code{class}/\code{levels}
#' attributes on the returned value). \code{NA} (and, for doubles, \code{NaN}
#' as a category distinct from \code{NA}) is counted like any other value and
#' can itself be returned as "the mode" if it is the most frequent entry.
#' Ties are broken by \strong{first occurrence}: among values tied for the
#' highest count, the one that appears earliest in \code{data} is returned —
#' this is a positional, not a numeric/lexicographic, tie-break rule.
#'
#' @param  data  A vector (integer, logical, double, character, or factor) to compute the mode of.
#' @return  A length-1 vector (same type as \code{data}) holding the most frequently occurring
#'   value, with ties broken in favor of whichever tied value occurs earliest in \code{data}.
#' @examples
#' sample_mode(c(1, 2, 2, 3))
#' @export
sample_mode = function(data){
	sample_mode_cpp(data)
}


# Package-wide relative tolerance for treating two floating-point values as
# tied: sqrt(.Machine$double.eps) (about 1.49e-8), the convention of
# all.equal() and coin. Values that agree in exact arithmetic but were computed
# along different code paths, summation orders or libm/FMA builds differ by a
# few ulps (~1e-16 relative), far inside it. Genuinely distinct values of a
# discrete statistic (a rank-sum contrast moves in steps of 1 / (n_T n_C))
# stay apart up to n of about 1e4; beyond that, values closer than the
# tolerance are merged, which can only make a p-value larger (both tails
# count a tie) and by a negligible mass. Used for randomization p-value tail
# counts (rand_tail_counts(); cross_platform_reproducibility.md TODO-3) and
# optimizer near-ties (TODO-6).
EDI_TIE_REL_TOL = sqrt(.Machine$double.eps)

edi_objective_tie_upper = function(value){
	if (is.finite(value)) value + EDI_TIE_REL_TOL * max(1, abs(value)) else value
}

# ---------------------------------------------------------------------------
# Native replacements for stats::binom.test(), stats::quantile() and
# stats::wilcox.test(). The numerics are C++ (src/edi_stats_routines.h,
# exported as edi_binom_test_cpp / edi_quantile_cpp / edi_wilcox_test_cpp);
# these wrappers repeat R's argument checks and messages and return the same
# structure as the stats functions (an "htest" list, or a plain numeric vector
# for quantile with names = FALSE). Golden tests against the stats functions:
# R/package_tests/testthat_bulk/test-native-*-matches-stats-*.R.
# ---------------------------------------------------------------------------

#' @keywords internal
#' @noRd
edi_alternative_code = function(alternative){
	match(alternative, c("two.sided", "less", "greater")) - 1L
}

# stats::binom.test(x, n, p, alternative, conf.level, two.sided.method).
#
#' @keywords internal
#' @noRd
edi_binom_test = function(x, n, p = 0.5, alternative = c("two.sided", "less", "greater"),
                          conf.level = 0.95, two.sided.method = c("minlike", "central")){
	xr = round(x)
	if (any(is.na(x) | (x < 0)) || max(abs(x - xr)) > 1e-07)
		stop("'x' must be nonnegative and integer")
	x = xr
	if (length(x) == 2L) {
		n = sum(x)
		x = x[1L]
	} else if (length(x) == 1L) {
		nr = round(n)
		if ((length(n) > 1L) || is.na(n) || (n < 1) || abs(n - nr) > 1e-07 || (x > nr))
			stop("'n' must be a positive integer >= 'x'")
		n = nr
	} else {
		stop("incorrect length of 'x'")
	}
	if (length(p) > 1L || is.na(p) || p < 0 || p > 1)
		stop("'p' must be a single number between 0 and 1")
	alternative = match.arg(alternative)
	if (length(conf.level) != 1 || !is.finite(conf.level) || conf.level < 0 || conf.level > 1)
		stop("'conf.level' must be a single number between 0 and 1")
	two.sided.method = match.arg(two.sided.method)
	r = edi_binom_test_cpp(as.numeric(x), as.numeric(n), as.numeric(p), edi_alternative_code(alternative),
		as.numeric(conf.level), identical(two.sided.method, "central"))
	cint = r[2:3]
	attr(cint, "conf.level") = conf.level
	structure(list(
		statistic = c("number of successes" = x), parameter = c("number of trials" = n),
		p.value = r[1L], conf.int = cint, estimate = c("probability of success" = r[4L]),
		null.value = c("probability of success" = p), alternative = alternative,
		method = "Exact binomial test", data.name = "x and n"
	), class = "htest")
}

# stats::quantile(x, probs, na.rm, names = FALSE, type) for numeric x.
#
#' @keywords internal
#' @noRd
edi_quantile = function(x, probs = seq(0, 1, 0.25), na.rm = FALSE, names = FALSE, type = 7L){
	if (!isFALSE(names)) stop("edi_quantile() supports names = FALSE only")
	if (length(type) != 1L || is.na(type) || !is.numeric(type) || !any(type == 1:9))
		stop("'type' must be an integer in 1..9")
	x = as.numeric(x)
	out = edi_quantile_cpp(x, as.numeric(probs), as.integer(type), isTRUE(na.rm))
	# R indexes an empty x and gets NA_real_ (not NaN) for every finite prob
	if (length(out) && !any(!is.na(x))) out[!is.na(probs)] = NA_real_
	out
}

# stats::wilcox.test(x, y, alternative, mu, paired, exact, correct, conf.int,
# conf.level, tol.root, digits.rank, digits.zap) for numeric vectors, with the
# semantics of R 4.7.0 (exact conditional inference under ties, Edgeworth
# corrections via correct = 1..3, digits.rank = 7). digits.rank = Inf gives the
# R <= 4.6 default ranking of the raw values.
#
#' @keywords internal
#' @noRd
edi_wilcox_test = function(x, y = NULL, alternative = c("two.sided", "less", "greater"), mu = 0,
                           paired = FALSE, exact = NULL, correct = TRUE, conf.int = FALSE,
                           conf.level = 0.95, tol.root = 1e-4, digits.rank = 7, digits.zap = digits.rank){
	alternative = match.arg(alternative)
	if (!missing(mu) && ((length(mu) > 1L) || !is.finite(mu)))
		stop("'mu' must be a single number")
	if (conf.int && !((length(conf.level) == 1L) && is.finite(conf.level) && (conf.level > 0) && (conf.level < 1)))
		stop("'conf.level' must be a single number between 0 and 1")
	if (!is.numeric(x)) stop("'x' must be numeric")
	if (!is.null(y)) {
		if (!is.numeric(y)) stop("'y' must be numeric")
		if (paired && length(x) != length(y)) stop("'x' and 'y' must have the same length")
	} else if (paired) {
		stop("'y' is missing for paired test")
	}
	if (is.numeric(correct)) {
		if (!(correct %in% (0:3))) stop("'correct' must be an integer between 0 and 3")
	} else {
		correct = (isTRUE(correct) - 1)
	}
	exact_code = if (is.null(exact)) -1L else as.integer(isTRUE(exact))
	r = edi_wilcox_test_cpp(as.numeric(x), if (is.null(y)) NULL else as.numeric(y),
		edi_alternative_code(alternative), as.numeric(mu), isTRUE(paired), exact_code, as.integer(correct),
		isTRUE(conf.int), as.numeric(conf.level), as.numeric(tol.root), as.numeric(digits.rank),
		as.numeric(digits.zap))
	two_sample = isTRUE(r$two_sample)
	w = r$warnings
	if (bitwAnd(w, 1L)) warning(if (two_sample) "cannot compute confidence interval when all observations are tied"
		else "cannot compute confidence interval when all observations are zero or tied", call. = FALSE)
	if (bitwAnd(w, 2L)) warning("requested conf.level not achievable")
	if (bitwAnd(w, 4L)) warning("NA/Inf replaced by maximum positive value")
	if (bitwAnd(w, 8L)) warning("_NOT_ converged in 1000 iterations")
	switch(as.character(r$status),
		"0" = NULL,
		"2" = stop("not enough (non-missing) 'x' observations"),
		"3" = stop("not enough 'y' observations"),
		"4" = stop("f() values at end points not of opposite sign"),
		"5" = stop("overflow error; cannot compute exact distribution"),
		"6" = stop("missing value where TRUE/FALSE needed"),
		stop("invalid arguments to wilcox.test")
	)
	method = if (two_sample) "Wilcoxon rank sum" else "Wilcoxon signed rank"
	method = if (isTRUE(r$exact)) paste(method, "exact test") else paste0(method, " test",
		if (correct >= 0) " with continuity correction" else "")
	statistic = r$statistic
	names(statistic) = if (two_sample) "W" else "V"
	names(mu) = if (paired || !is.null(y)) "location shift" else "location"
	out = list(statistic = statistic, parameter = NULL, p.value = r$p_value, null.value = mu,
		alternative = alternative, method = method, data.name = if (is.null(y)) "x" else "x and y")
	if (isTRUE(conf.int)) {
		cint = r$conf_int
		attr(cint, "conf.level") = r$conf_level
		est = r$estimate
		names(est) = if (two_sample) "difference in location" else "(pseudo)median"
		out$conf.int = cint
		out$estimate = est
	}
	class(out) = "htest"
	out
}
