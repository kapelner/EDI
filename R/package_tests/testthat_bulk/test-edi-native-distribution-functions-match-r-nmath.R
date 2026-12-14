library(testthat)

# EDI's own full-precision distribution functions (R/EDI/src/edi_distributions.h: edi_qnorm, edi_pnorm, edi_dbinom,
# edi_pchisq_upper_df4, edi_dchisq_df1) replace the calls into R's nmath library in the Zhang exact kernels
# (zhang_exact_speedups.cpp), the LR-CI derivative (lrt_ci_newton.cpp) and the Newcombe/Wilson critical value
# (newcombe_speedups.cpp). The header has no Rcpp export of its own, so this file compiles a small wrapper around it
# with Rcpp::sourceCpp and compares it live to R's nmath on large grids, to 1e-14 relative. It also checks the frozen
# fixture fixtures/edi_distribution_functions_golden.csv (R's outputs, R version recorded in the file), which the
# Python tests can reuse without R.
#
# Points where 1e-14 relative against R is not the right yardstick (documented, and tested at the stated level):
#   * log binomial pmf: compared as |a - b| <= 1e-14 * max(1, |b|) (absolute for |log p| <= 1, relative beyond).
#     For n in the thousands both EDI and R carry ~1e-13 absolute error on log values of ~40 (the bd0 deviance terms
#     cancel); against a 64-bit-mantissa reference EDI's error is the smaller of the two on n <= 1e4.
#   * chi-square(4) upper tail below ~1e-290 (x > ~1340): R's pgamma loses relative accuracy there (6e-14 to 1e-13
#     at x ~ 1377), while the closed form exp(-x/2)(1 + x/2) stays at a few ulp; compared on x <= 1300 only.

src_dir <- normalizePath(file.path(testthat::test_path(), "..", "..", "EDI", "src"), mustWork = FALSE)
header <- file.path(src_dir, "edi_distributions.h")

edi_dist <- local({
	cache <- NULL
	function() {
		if (!is.null(cache)) return(cache)
		skip_if_not(file.exists(header), "edi_distributions.h not found next to the test tree")
		skip_if_not_installed("Rcpp")
		code <- paste0('#include <Rcpp.h>\n#include "', header, '"\n', '
// [[Rcpp::export]]
Rcpp::NumericVector w_qnorm(Rcpp::NumericVector p, bool lt, bool lg) {
	Rcpp::NumericVector o(p.size()); for (R_xlen_t i = 0; i < p.size(); ++i) o[i] = edi_qnorm(p[i], lt, lg); return o; }
// [[Rcpp::export]]
Rcpp::NumericVector w_pnorm(Rcpp::NumericVector x, bool lt, bool lg) {
	Rcpp::NumericVector o(x.size()); for (R_xlen_t i = 0; i < x.size(); ++i) o[i] = edi_pnorm(x[i], lt, lg); return o; }
// [[Rcpp::export]]
Rcpp::NumericVector w_dnorm(Rcpp::NumericVector x, bool lg) {
	Rcpp::NumericVector o(x.size()); for (R_xlen_t i = 0; i < x.size(); ++i) o[i] = edi_dnorm(x[i], lg); return o; }
// [[Rcpp::export]]
Rcpp::NumericVector w_dbinom(Rcpp::NumericVector x, Rcpp::NumericVector n, Rcpp::NumericVector p, bool lg) {
	Rcpp::NumericVector o(x.size()); for (R_xlen_t i = 0; i < x.size(); ++i) o[i] = edi_dbinom(x[i], n[i], p[i], lg); return o; }
// [[Rcpp::export]]
Rcpp::NumericVector w_pchisq4(Rcpp::NumericVector x) {
	Rcpp::NumericVector o(x.size()); for (R_xlen_t i = 0; i < x.size(); ++i) o[i] = edi_pchisq_upper_df4(x[i]); return o; }
// [[Rcpp::export]]
Rcpp::NumericVector w_dchisq1(Rcpp::NumericVector x) {
	Rcpp::NumericVector o(x.size()); for (R_xlen_t i = 0; i < x.size(); ++i) o[i] = edi_dchisq_df1(x[i]); return o; }
')
		env <- new.env()
		ok <- tryCatch({
			Rcpp::sourceCpp(code = code, env = env, cacheDir = file.path(tempdir(), "edi_dist_golden"))
			TRUE
		}, error = function(e) FALSE)
		skip_if_not(ok, "could not compile the edi_distributions.h test wrapper")
		cache <<- env
		env
	}
})

# Relative difference with exact agreement (incl. matching Inf / NaN) counted as 0.
rel_diff <- function(a, b) {
	same <- (a == b) | (is.nan(a) & is.nan(b)) | (is.na(a) & is.na(b) & !is.nan(a) & !is.nan(b))
	same[is.na(same)] <- FALSE
	d <- abs(a - b) / pmax(abs(b), .Machine$double.xmin)
	d[same] <- 0
	d[is.na(d)] <- Inf
	d
}

expect_rel_le <- function(a, b, tol, what, at) {
	d <- rel_diff(a, b)
	i <- which.max(d)
	expect_true(max(d) <= tol, info = sprintf("%s: max rel diff %.3g at %s (EDI %.17g, R %.17g)",
		what, max(d), format(at[i], digits = 17), a[i], b[i]))
}

prob_grid <- function() {
	set.seed(20261214)
	sort(unique(c(10^-seq(0, 300, by = 0.25), 1 - 10^-seq(0.01, 16, by = 0.01), runif(5000),
		0, 1, 0.5, 0.075, 0.925, 1e-320, 4.9e-324)))
}

test_that("edi_qnorm matches qnorm to 1e-14 relative on both tails, plain and log scale, incl. 1e-300 and 1 - 1e-16", {
	E <- edi_dist()
	p <- prob_grid()
	lp <- c(-10^seq(-16, 2.8, by = 0.01), log(p[p > 0]), -800, -1e4, -1e5, 0)
	for (lt in c(TRUE, FALSE)) {
		expect_rel_le(E$w_qnorm(p, lt, FALSE), qnorm(p, lower.tail = lt), 1e-14, paste("qnorm lower.tail", lt), p)
		expect_rel_le(E$w_qnorm(lp, lt, TRUE), qnorm(lp, lower.tail = lt, log.p = TRUE), 1e-14,
			paste("qnorm log.p lower.tail", lt), lp)
	}
})

test_that("edi_qnorm edge cases: 0 and 1 give -Inf / Inf (mirrored for the upper tail); NaN and out of range give NaN", {
	E <- edi_dist()
	expect_identical(E$w_qnorm(c(0, 1), TRUE, FALSE), c(-Inf, Inf))
	expect_identical(E$w_qnorm(c(0, 1), FALSE, FALSE), c(Inf, -Inf))
	expect_identical(E$w_qnorm(c(-Inf, 0), TRUE, TRUE), c(-Inf, Inf))
	expect_identical(E$w_qnorm(c(-Inf, 0), FALSE, TRUE), c(Inf, -Inf))
	expect_true(all(is.nan(E$w_qnorm(c(NaN, -0.1, 1.1, -Inf, Inf), TRUE, FALSE))))
	expect_true(all(is.nan(E$w_qnorm(c(NaN, 0.1, Inf), TRUE, TRUE))))
	expect_identical(E$w_qnorm(0.5, TRUE, FALSE), 0)
})

test_that("edi_pnorm matches pnorm to 1e-14 relative on both tails and the log scale, far tails included", {
	E <- edi_dist()
	set.seed(1)
	x <- c(seq(-40, 40, by = 0.001), runif(20000, -39, 39), -Inf, Inf, NaN, 0, 1e-300, -1e-300, 1e10, -1e10,
		-1e200, 1e200, 0.67448975, sqrt(32), 38.4, -38.4)
	for (lt in c(TRUE, FALSE)) for (lg in c(FALSE, TRUE)) {
		expect_rel_le(E$w_pnorm(x, lt, lg), pnorm(x, lower.tail = lt, log.p = lg), 1e-14,
			sprintf("pnorm lower.tail %s log.p %s", lt, lg), x)
	}
})

test_that("edi_dnorm matches dnorm to 1e-14 relative, plain and log", {
	E <- edi_dist()
	x <- c(seq(-38, 38, by = 0.003), -Inf, Inf, NaN, 0)
	expect_rel_le(E$w_dnorm(x, FALSE), dnorm(x), 1e-14, "dnorm", x)
	expect_rel_le(E$w_dnorm(x, TRUE), dnorm(x, log = TRUE), 1e-14, "dnorm log", x)
})

test_that("edi_pchisq_upper_df4 matches pchisq(x, 4, lower.tail = FALSE) to 1e-14 relative on 0 <= x <= 1300", {
	E <- edi_dist()
	set.seed(2)
	x <- c(0, 10^seq(-300, log10(1300), by = 0.005), runif(5000, 0, 200), -1, -Inf)
	expect_rel_le(E$w_pchisq4(x), pchisq(x, 4, lower.tail = FALSE), 1e-14, "pchisq df 4 upper", x)
	expect_identical(E$w_pchisq4(c(Inf, 2000)), c(0, 0))
	expect_true(is.nan(E$w_pchisq4(NaN)))
})

test_that("edi_dchisq_df1 matches dchisq(x, 1) to 1e-14 relative incl. x = 0, x < 0 and the underflow range", {
	E <- edi_dist()
	set.seed(3)
	x <- c(0, 10^seq(-300, 3.2, by = 0.005), runif(5000, 0, 200), -1, -Inf, Inf)
	expect_rel_le(E$w_dchisq1(x), dchisq(x, 1), 1e-14, "dchisq df 1", x)
	expect_true(is.nan(E$w_dchisq1(NaN)))
})

binom_grid <- function() {
	set.seed(4)
	ns <- c(0:60, 100, 150, 500, 1000, 2000, 5000, 1e4, 1e5, 1e6)
	ps <- c(0, 1e-300, 1e-12, 1e-6, 1e-3, 0.01, 0.05, 0.0999, 0.1, 0.25, 1 / 3, 0.5, 0.7, 0.9, 0.9001, 0.95,
		0.999, 1 - 1e-6, 1 - 1e-12, 1, runif(10))
	do.call(rbind, lapply(ns, function(n) {
		xs <- if (n <= 200) 0:n else unique(round(c(0:5, n - 0:5, seq(0, n, length.out = 300))))
		expand.grid(x = xs, n = n, p = ps)
	}))
}

test_that("edi_dbinom (log) matches dbinom(log = TRUE) to 1e-14 * max(1, |log p|) for n up to 1e6, edges included", {
	E <- edi_dist()
	g <- binom_grid()
	a <- E$w_dbinom(g$x, g$n, g$p, TRUE)
	b <- dbinom(g$x, g$n, g$p, log = TRUE)
	fin <- is.finite(b)
	expect_identical(a[!fin], b[!fin])
	err <- abs(a[fin] - b[fin]) / pmax(1, abs(b[fin]))
	i <- which.max(err)
	expect_true(max(err) <= 1e-14, info = sprintf("log dbinom worst %.3g at x=%g n=%g p=%.17g", max(err),
		g$x[fin][i], g$n[fin][i], g$p[fin][i]))
})

test_that("edi_dbinom (probability scale) matches dbinom to 1e-14 relative where the log value is within [-1, 0]", {
	E <- edi_dist()
	g <- binom_grid()
	b <- dbinom(g$x, g$n, g$p)
	keep <- b >= exp(-1)
	expect_rel_le(E$w_dbinom(g$x[keep], g$n[keep], g$p[keep], FALSE), b[keep], 1e-14, "dbinom", g$x[keep])
})

test_that("edi_dbinom edge cases: x outside 0..n or non-integer is 0; invalid n or p is NaN; p in {0, 1} is a point mass", {
	E <- edi_dist()
	expect_identical(E$w_dbinom(c(-1, 2.5, 4), c(3, 3, 3), c(0.5, 0.5, 0.5), TRUE), rep(-Inf, 3))
	expect_identical(E$w_dbinom(c(0, 3, 1), c(3, 3, 3), c(0, 1, 0), FALSE), c(1, 1, 0))
	expect_identical(E$w_dbinom(0, 0, 0.3, FALSE), 1)
	expect_true(all(is.nan(E$w_dbinom(c(1, 1, 1, NaN), c(3, 2.5, -1, 3), c(1.2, 0.5, 0.5, 0.5), FALSE))))
})

test_that("frozen golden fixture of R's nmath outputs still matches edi_* to 1e-14 (and documents its R version)", {
	E <- edi_dist()
	path <- testthat::test_path("fixtures", "edi_distribution_functions_golden.csv")
	skip_if_not(file.exists(path), "golden fixture missing")
	header_lines <- readLines(path, n = 3)
	expect_true(any(grepl("^# R version", header_lines)))
	gf <- utils::read.csv(path, comment.char = "#", stringsAsFactors = FALSE)
	got <- vapply(seq_len(nrow(gf)), function(i) {
		r <- gf[i, ]
		switch(r$fn,
			qnorm = E$w_qnorm(r$a1, as.logical(r$lower_tail), as.logical(r$log_p)),
			pnorm = E$w_pnorm(r$a1, as.logical(r$lower_tail), as.logical(r$log_p)),
			pchisq_upper_df4 = E$w_pchisq4(r$a1),
			dchisq_df1 = E$w_dchisq1(r$a1),
			dbinom = E$w_dbinom(r$a1, r$a2, r$a3, as.logical(r$log_p)))
	}, numeric(1))
	tol_scale <- ifelse(gf$fn == "dbinom" & as.logical(gf$log_p), pmax(1, abs(gf$value)), abs(gf$value))
	ok <- (got == gf$value) | (is.nan(got) & is.nan(gf$value)) | abs(got - gf$value) <= 1e-14 * tol_scale
	ok[is.na(ok)] <- FALSE
	expect_true(all(ok), info = paste("fixture rows off:", paste(which(!ok), collapse = ",")))
})
