library(testthat)
library(EDI)

# Native weighted IQR (kk_quantile_weighted_iqr() -> kk_quantile_weighted_iqr_cpp(), src/edi_weighted_iqr.h),
# used by the KK quantile-regression IQR standard-error fallback, against the former pure-R implementation
# (copied below as the reference): stable order(), long-double cumsum(), the plotting positions and
# stats::approx(ties = "ordered", rule = 2). Results must be identical.

E = asNamespace("EDI")
skip_if_not(exists("kk_quantile_weighted_iqr_cpp", envir = E), "this EDI build lacks the native weighted IQR (rebuild needed)")
WIQR = get("kk_quantile_weighted_iqr", envir = E)

weighted_iqr_reference = function(x, weights){
	ok = is.finite(x) & is.finite(weights) & weights > 0
	x = x[ok]
	weights = weights[ok]
	n = length(x)
	if (n < 2L) return(NA_real_)
	o = order(x)
	x = x[o]
	weights = weights[o]
	S = cumsum(weights)
	denom = S[n] - weights[1L] / 2 - weights[n] / 2
	if (!is.finite(denom) || denom <= 0) return(NA_real_)
	p = (S - weights / 2 - weights[1L] / 2) / denom
	q = stats::approx(p, x, xout = c(0.25, 0.75), ties = "ordered", rule = 2)$y
	q[2L] - q[1L]
}

expect_same_iqr = function(x, w, info) {
	r = weighted_iqr_reference(x, w)
	e = WIQR(x, w)
	ok = identical(r, e) || (is.finite(r) && is.finite(e) && abs(r - e) <= 1e-15 * max(1, abs(r)))
	if (!ok) expect_identical(e, r, info = info)
	ok
}

draw_x = function(n, kind) switch(kind,
	cont = rnorm(n, sd = 10^runif(1, -3, 3)),
	ties = sample(round(rnorm(max(1L, n %/% 3L)), 1), n, replace = TRUE),
	few = sample(c(-1, 0, 2.5), n, replace = TRUE),
	equal = rep(rnorm(1), n),
	int = as.double(sample.int(5L, n, replace = TRUE)),
	signed_zero = sample(c(0, -0, 1), n, replace = TRUE)
)
draw_w = function(n, kind) switch(kind,
	equal = rep(runif(1, 0.1, 10), n),
	unit = rep(1, n),
	unequal = rexp(n),
	int = as.double(sample.int(4L, n, replace = TRUE)),
	wide = 10^runif(n, -8, 8),
	dyadic = sample(c(0.25, 0.5, 1, 2, 4), n, replace = TRUE)
)
corrupt = function(v, vals) {
	if (length(v) && runif(1) < 0.5) {
		k = sample.int(length(v), sample.int(min(3L, length(v)), 1L))
		v[k] = sample(vals, length(k), replace = TRUE)
	}
	v
}

test_that("native weighted IQR matches the approx() reference on random cases", {
	set.seed(20261214)
	x_kinds = c("cont", "ties", "few", "equal", "int", "signed_zero")
	w_kinds = c("equal", "unit", "unequal", "int", "wide", "dyadic")
	n_ok = 0L; n_cases = 0L; n_na = 0L
	for (it in seq_len(6000L)) {
		n = if (it <= 500L) it else sample(c(1:12, 13:500), 1L)
		x = draw_x(n, sample(x_kinds, 1L))
		w = draw_w(n, sample(w_kinds, 1L))
		x = corrupt(x, c(NA, NaN, Inf, -Inf))
		w = corrupt(w, c(0, -1, -Inf, NA, NaN, Inf))
		n_cases = n_cases + 1L
		n_ok = n_ok + expect_same_iqr(x, w, info = paste("case", it, "n", n))
		if (is.na(weighted_iqr_reference(x, w))) n_na = n_na + 1L
	}
	expect_identical(n_ok, n_cases)
	expect_gt(n_na, 20L) # the NA paths were exercised
})

test_that("native weighted IQR matches the reference at exact 0.25/0.75 hits, ties and extrapolation", {
	cases = list(
		list(1:5, rep(1, 5)),               # p = 0, .25, .5, .75, 1: exact hits
		list(c(3, 1, 2, 5, 4), rep(2, 5)),
		list(1:9, rep(1, 9)),
		list(c(1, 1, 1, 2, 2, 2), c(1, 2, 3, 1, 2, 3)), # tied x, order of weights matters
		list(c(2, 1, 2, 1), c(1, 4, 2, 3)),
		list(c(0, 1), c(1, 1)),             # n = 2
		list(c(0, 1), c(1, 1e-300)),
		list(c(5, 7), c(1e300, 1e300)),     # cumsum overflows -> NA
		list(c(1, 2, 3), c(1e-300, 1, 1e-300)), # p jumps past 0.25/0.75
		list(c(1, 2, 3), c(1, 1e-320, 1)),
		list(c(1, 2, 3, 4), c(1, 0, 0, 1)),
		list(c(4, 4, 4, 4), c(1, 2, 3, 4)), # all-equal x
		list(1, 1), list(numeric(0), numeric(0)),
		list(c(NA, 1, 2), c(1, 1, 1)), list(c(1, 2, 3), c(1, NA, 1)),
		list(c(1, 2, 3), c(-1, -2, -3)), list(c(Inf, 1, 2), c(1, 1, 1)),
		list(c(1, 2, 3, 4, 5), c(1, 3, 1, 3, 1)),
		list(c(-0, 0, 1, -0), c(1, 2, 3, 4))
	)
	for (k in seq_along(cases)) expect_true(expect_same_iqr(cases[[k]][[1]], cases[[k]][[2]], info = paste("fixed case", k)))
	# Uniform weights reproduce stats::IQR() (type 7).
	set.seed(3)
	for (n in 2:60) {
		x = rnorm(n)
		expect_equal(WIQR(x, rep(1, n)), stats::IQR(x), info = paste("n", n))
	}
})
