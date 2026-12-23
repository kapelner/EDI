library(testthat)
library(EDI)

# Native exact conditional test for one 2x2 table (edi_fisher_exact_test() -> edi_fisher_exact_cpp(),
# src/edi_fisher_exact.h) against stats::fisher.test(): p-value at any null odds ratio and alternative, the
# conditional MLE of the odds ratio and the exact confidence interval.
#
# Tolerances. p-values: 1e-13 relative (5e-12 for p < 1e-100, where both R's dhyper and EDI's log pmf carry
# ~1e-16 relative error in log weights of size ~1e3). Estimate and limits: R solves them with uniroot() at its
# default tol = .Machine$double.eps^0.25 (~1.2e-4 absolute on the bounded scale t = psi for psi < 1, t = 1/psi
# otherwise), and EDI takes uniroot()'s exact evaluation sequence, so the two agree to 1e-10 relative except when
# a last-bit difference in a tail probability moves uniroot() onto a different path; then both are still roots to
# uniroot()'s tolerance, which is what the fallback check asserts (|t_R - t_EDI| <= 2 tol). The share of such
# path flips is checked to stay small, and a tightly solved EDI root (tol = 1e-300) is checked to satisfy the
# defining equation.

E = asNamespace("EDI")
skip_if_not(exists("edi_fisher_exact_cpp", envir = E), "this EDI build lacks the native exact conditional test (rebuild needed)")
FX = get("edi_fisher_exact_test", envir = E)
UNIROOT_TOL = .Machine$double.eps^0.25

rel_diff = function(x, y) {
	if (identical(x, y) || (is.infinite(x) && isTRUE(x == y))) return(0)
	abs(x - y) / max(abs(y), .Machine$double.xmin)
}
t_scale = function(q) ifelse(q <= 1, q, 1 / q)
# 0 = agree to 1e-10; 1 = uniroot path flip, both within uniroot's tolerance; fails otherwise
root_agreement = function(r, e, info) {
	if (rel_diff(e, r) <= 1e-10) return(0L)
	expect_true(is.finite(r) && is.finite(e) && abs(t_scale(r) - t_scale(e)) <= 2 * UNIROOT_TOL, info = info)
	1L
}
compare_one = function(tab, or, alt, cl) {
	info = paste(deparse(c(tab)), or, alt, cl)
	r = stats::fisher.test(tab, or = or, alternative = alt, conf.level = cl)
	e = FX(tab, or = or, alternative = alt, conf.level = cl)
	tol_p = if (r$p.value < 1e-100) 5e-12 else 1e-13
	expect_lte(rel_diff(e$p.value, r$p.value), tol_p, label = paste("p-value", info))
	expect_identical(unname(e$null.value), unname(r$null.value))
	flips = root_agreement(unname(r$estimate), unname(e$estimate), paste("estimate", info))
	for (j in 1:2) flips = flips + root_agreement(r$conf.int[j], e$conf.int[j], paste("limit", j, info))
	flips
}
ALTS = c("two.sided", "less", "greater")
LEVELS = c(0.8, 0.9, 0.95, 0.99)
ORS = c(1, 1e-6, 1e-3, 0.37, 2.9, 1e3, 1e6)

test_that("every 2x2 table with n <= 10 matches fisher.test (cycling odds ratio, alternative, level)", {
	flips = 0L; n_q = 0L
	for (n in 0:10) for (a in 0:n) for (b in 0:(n - a)) for (c in 0:(n - a - b)) {
		d = n - a - b - c
		i = a + 3L * b + 5L * c + 7L * d
		flips = flips + compare_one(matrix(c(a, c, b, d), 2), ORS[i %% 7 + 1], ALTS[i %% 3 + 1], LEVELS[(a + b + d) %% 4 + 1])
		n_q = n_q + 3L
	}
	expect_lte(flips / n_q, 0.005)
})

test_that("random tables with n up to 2000, log-uniform odds ratios in [1e-6, 1e6], all alternatives and levels match fisher.test", {
	set.seed(20261214)
	flips = 0L
	for (i in 1:200) {
		N = sample(c(25, 60, 200, 700, 2000), 1); r1 = sample(1:(N - 1), 1); c1 = sample(0:N, 1)
		lo = max(0, r1 - (N - c1)); hi = min(r1, c1); a = if (hi > lo) sample(lo:hi, 1) else lo
		tab = matrix(c(a, c1 - a, r1 - a, N - r1 - c1 + a), 2)
		or = if (runif(1) < 0.3) 1 else 10^runif(1, -6, 6)
		flips = flips + compare_one(tab, or, sample(ALTS, 1), sample(LEVELS, 1))
	}
	expect_lte(flips / 600, 0.01)
})

test_that("zero cells, zero margins and the boundary odds ratios 0 and Inf match fisher.test", {
	tabs = list(c(0, 0, 0, 0), c(0, 0, 3, 4), c(3, 4, 0, 0), c(0, 5, 0, 3), c(5, 0, 3, 0), c(7, 0, 0, 9), c(0, 7, 9, 0),
		c(1, 0, 0, 0), c(0, 0, 0, 1), c(40, 0, 1, 30), c(1, 30, 40, 0), c(1000, 0, 0, 1000))
	for (v in tabs) for (or in c(0, 1, 2.5, Inf)) for (alt in ALTS) for (cl in c(0.8, 0.99)) {
		tab = matrix(v, 2)
		r = tryCatch(stats::fisher.test(tab, or = or, alternative = alt, conf.level = cl), error = function(e) NULL)
		if (is.null(r)) next
		e = FX(tab, or = or, alternative = alt, conf.level = cl)
		info = paste(deparse(v), or, alt, cl)
		expect_equal(e$p.value, r$p.value, tolerance = 1e-13, info = info)
		expect_equal(unname(e$estimate), unname(r$estimate), tolerance = 1e-10, info = info)
		expect_equal(as.numeric(e$conf.int), as.numeric(r$conf.int), tolerance = 1e-10, info = info)
	}
})

test_that("two-sided membership at R's 1 + 1e-7 tie rule: exact ties and odds ratios just inside / outside the fuzz", {
	# symmetric central hypergeometric (m = n, k = m): P(x) = P(k - x) exactly, so the mirror outcome must count
	for (m in c(4, 10, 25)) for (a in 0:m) {
		tab = matrix(c(a, m - a, m - a, a), 2)
		expect_equal(FX(tab)$p.value, stats::fisher.test(tab)$p.value, tolerance = 1e-13, info = paste(m, a))
	}
	# support {0, 1}: with m = 1, n = 4, k = 2, P0 / P1 = 3 / 2 at psi = 1; at psi = (3/2) (1 + 1e-7 (1 + delta)) the
	# unobserved outcome's probability sits just above (delta > 0) or below (delta < 0) the fuzzed threshold
	tab = matrix(c(0, 1, 2, 2), 2)
	for (delta in c(-1e-3, -1e-5, 1e-5, 1e-3)) {
		or = 1.5 * (1 + 1e-7 * (1 + delta))
		r = stats::fisher.test(tab, or = or)$p.value
		expect_equal(FX(tab, or = or)$p.value, r, tolerance = 1e-13, info = format(delta))
		expect_true(if (delta > 0) r < 0.6 else r > 1 - 1e-12, info = format(delta))  # outcome 1 excluded / included
	}
})

test_that("tightly solved roots (tol = 1e-300) satisfy the score and tail equations; R's uniroot roots are coarser", {
	set.seed(7)
	for (i in 1:40) {
		N = sample(c(20, 100, 500), 1); r1 = sample(2:(N - 2), 1); c1 = sample(2:(N - 2), 1)
		lo = max(0, r1 - (N - c1)); hi = min(r1, c1); if (hi - lo < 2) next
		a = sample((lo + 1):(hi - 1), 1)
		tab = matrix(c(a, c1 - a, r1 - a, N - r1 - c1 + a), 2)
		cl = sample(LEVELS, 1); alpha = (1 - cl) / 2
		e = FX(tab, conf.level = cl, tol = 1e-300)
		s = lo:hi; ld = stats::dhyper(s, c1, N - c1, r1, log = TRUE)
		dens = function(psi) { w = exp(ld + s * log(psi) - max(ld + s * log(psi))); w / sum(w) }
		expect_equal(sum(s * dens(e$estimate)), a, tolerance = 1e-10, info = i)
		expect_equal(sum(dens(e$conf.int[1])[s >= a]), alpha, tolerance = 1e-9, info = i)
		expect_equal(sum(dens(e$conf.int[2])[s <= a]), alpha, tolerance = 1e-9, info = i)
	}
})

test_that("conf.int = FALSE / estimate = FALSE skip the root finding and leave the p-value unchanged", {
	tab = matrix(c(12, 5, 7, 19), 2)
	full = FX(tab, or = 2, alternative = "greater")
	lean = FX(tab, or = 2, alternative = "greater", conf.int = FALSE, estimate = FALSE)
	expect_identical(lean$p.value, full$p.value)
	expect_null(lean$conf.int)
	expect_null(lean$estimate)
	expect_s3_class(full, "htest")
	expect_identical(attr(full$conf.int, "conf.level"), 0.95)
})
