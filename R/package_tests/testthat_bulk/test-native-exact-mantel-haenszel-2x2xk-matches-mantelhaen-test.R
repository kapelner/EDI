library(testthat)
library(EDI)

# Native exact conditional test for the common odds ratio of a 2x2xK table (edi_fisher_exact_test() on an array
# -> edi_fisher_exact_cpp(stratified = TRUE), src/edi_fisher_exact.h) against
# stats::mantelhaen.test(exact = TRUE): p-value, conditional MLE and exact interval, K = 2..20, mixed stratum
# sizes, strata with a zero margin, all alternatives and levels. Tolerances as in
# test-native-fisher-exact-2x2-matches-fisher-test.R (p-values 1e-13 relative; estimate and limits 1e-10 relative,
# or within uniroot()'s tolerance on the rare uniroot path flip). Also: a non-null common odds ratio (which
# mantelhaen.test() does not offer) against a direct convolution of noncentral hypergeometric laws in R.

E = asNamespace("EDI")
skip_if_not(exists("edi_fisher_exact_cpp", envir = E), "this EDI build lacks the native exact conditional test (rebuild needed)")
FX = get("edi_fisher_exact_test", envir = E)
UNIROOT_TOL = .Machine$double.eps^0.25
ALTS = c("two.sided", "less", "greater")
LEVELS = c(0.8, 0.9, 0.95, 0.99)

rel_diff = function(x, y) {
	if (identical(x, y) || (is.infinite(x) && isTRUE(x == y))) return(0)
	abs(x - y) / max(abs(y), .Machine$double.xmin)
}
t_scale = function(q) ifelse(q <= 1, q, 1 / q)
root_agreement = function(r, e, info) {
	if (rel_diff(e, r) <= 1e-10) return(0L)
	expect_true(is.finite(r) && is.finite(e) && abs(t_scale(r) - t_scale(e)) <= 2 * UNIROOT_TOL, info = info)
	1L
}
random_array = function(K) {
	arr = array(0, c(2L, 2L, K))
	for (k in seq_len(K)) {
		sz = sample(c(2, 2, 2, 3, 5, 10, 40, 120), 1)
		u = runif(1)
		arr[, , k] = if (u < 0.1) c(sample(0:sz, 1), 0, sample(0:sz, 1), 0)      # no non-cases: zero column margin
			else if (u < 0.15) c(0, 0, sample(1:sz, 1), sample(1:sz, 1))       # no treated subjects: zero row margin
			else stats::rmultinom(1, sz, runif(4))
		if (sum(arr[, , k]) < 2) arr[, , k] = c(1, 0, 0, 1)
	}
	arr
}

test_that("random 2x2xK tables (K = 2..20) match mantelhaen.test(exact = TRUE)", {
	set.seed(20261214)
	flips = 0L; n_q = 0L
	for (i in 1:250) {
		arr = random_array(sample(2:20, 1)); alt = sample(ALTS, 1); cl = sample(LEVELS, 1)
		r = tryCatch(stats::mantelhaen.test(arr, exact = TRUE, alternative = alt, conf.level = cl), error = function(e) NULL)
		if (is.null(r)) next
		e = FX(arr, alternative = alt, conf.level = cl)
		info = paste(i, alt, cl)
		expect_lte(rel_diff(e$p.value, r$p.value), 1e-13, label = paste("p-value", info))
		expect_identical(unname(e$statistic), unname(r$statistic))
		flips = flips + root_agreement(unname(r$estimate), unname(e$estimate), paste("estimate", info))
		for (j in 1:2) flips = flips + root_agreement(r$conf.int[j], e$conf.int[j], paste("limit", j, info))
		n_q = n_q + 3L
	}
	expect_gt(n_q, 600)
	expect_lte(flips / n_q, 0.01)
})

test_that("matched-pair shaped tables (many 2-subject strata plus one reservoir stratum) match mantelhaen.test", {
	set.seed(99)
	for (K in c(5, 20, 60)) for (alt in ALTS) {
		arr = array(0, c(2L, 2L, K + 1L))
		for (k in seq_len(K)) { yt = rbinom(1, 1, 0.6); yc = rbinom(1, 1, 0.4); arr[, , k] = c(yt, yc, 1 - yt, 1 - yc) }
		arr[, , K + 1L] = c(7, 4, 9, 12)
		r = stats::mantelhaen.test(arr, exact = TRUE, alternative = alt)
		e = FX(arr, alternative = alt)
		expect_lte(rel_diff(e$p.value, r$p.value), 1e-13, label = paste(K, alt))
		root_agreement(unname(r$estimate), unname(e$estimate), paste(K, alt))
		for (j in 1:2) root_agreement(r$conf.int[j], e$conf.int[j], paste(K, alt, j))
	}
})

test_that("a single stratum on the stratified path agrees with fisher.test", {
	set.seed(3)
	for (i in 1:60) {
		tab = matrix(stats::rmultinom(1, sample(c(6, 30, 200), 1), runif(4)), 2)
		alt = sample(ALTS, 1)
		r = stats::fisher.test(tab, alternative = alt)
		e = FX(array(tab, c(2L, 2L, 1L)), alternative = alt)
		expect_equal(e$p.value, r$p.value, tolerance = 1e-12, info = i)
		root_agreement(unname(r$estimate), unname(e$estimate), i)
		for (j in 1:2) root_agreement(r$conf.int[j], e$conf.int[j], paste(i, j))
	}
})

test_that("non-null common odds ratio: p-values equal a direct convolution of noncentral hypergeometric laws", {
	set.seed(11)
	for (i in 1:40) {
		arr = random_array(sample(2:8, 1)); or = 10^runif(1, -2, 2); alt = sample(ALTS, 1)
		f = 1
		for (k in seq_len(dim(arr)[3])) {
			x = arr[, , k]; m = sum(x[, 1]); n = sum(x[, 2]); t = sum(x[1, ])
			u = max(0, t - n):min(m, t); w = stats::dhyper(u, m, n, t) * or^u
			g = c(rep(0, min(u)), w / sum(w)); h = numeric(length(f) + length(g) - 1)
			for (j in seq_along(g)) h[j - 1 + seq_along(f)] = h[j - 1 + seq_along(f)] + g[j] * f
			f = h
		}
		f = f / sum(f); s = sum(arr[1, 1, ]); sup = seq_along(f) - 1
		ref = switch(alt, less = sum(f[sup <= s]), greater = sum(f[sup >= s]), two.sided = sum(f[f <= f[s + 1] * (1 + 1e-7)]))
		expect_equal(FX(arr, or = or, alternative = alt, conf.int = FALSE)$p.value, ref, tolerance = 1e-9, info = paste(i, alt))
	}
})
