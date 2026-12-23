library(testthat)
library(EDI)

# Native stats::binom.test (edi_binom_test() / edi_binom_test_cpp(), src/edi_stats_routines.h):
# exact one- and two-sided p-values (minlike rule with relErr = 1 + 1e-7, the n >= 1234 bisection
# branch, and two.sided.method = "central") and the Clopper-Pearson interval, against the live
# stats::binom.test and a frozen golden file (fixtures/native_stats_routines_golden.json).
#
# Accuracy notes (checked against a 113-bit __float128 summation of the binomial terms while
# writing the kernel): the native incomplete beta agrees with the exact value to ~1 ulp
# (<= 6e-16 relative) for n up to 5000, while R's TOMS 708 pbeta is off by up to ~1.4e-13
# relative at n = 200 and ~7e-13 at n = 5000 in the far tails. So p-value tolerances below are
# set by R's own error, not the native one: 3e-13 relative for n <= 200, 2e-12 beyond. The
# Clopper-Pearson bounds (qbeta) agree with R to <= 1e-14 relative for n <= 1000 (R's qbeta
# residuals are up to ~6e-15; the native root is the exact one to the last bit).

ns <- asNamespace("EDI")
native_available <- function(sym) {
	exists(paste0("_EDI_", sym), envir = ns, inherits = FALSE) || exists(sym, envir = globalenv(), inherits = FALSE)
}
skip_if_not(native_available("edi_binom_test_cpp"), "edi_binom_test_cpp not in the installed EDI build yet")
edi_binom_test <- get("edi_binom_test", envir = ns)

rel_err <- function(a, b) {
	a <- as.numeric(a); b <- as.numeric(b)
	out <- abs(a - b) / pmax(abs(b), 1e-300)
	out[a == b] <- 0
	out
}

compare_case <- function(x, n, p, alt, cl, method = "minlike") {
	r <- stats::binom.test(x, n, p, alternative = alt, conf.level = cl, two.sided.method = method)
	m <- edi_binom_test(x, n, p, alternative = alt, conf.level = cl, two.sided.method = method)
	c(p = rel_err(m$p.value, r$p.value), ci = max(rel_err(m$conf.int, r$conf.int)),
	  est = rel_err(m$estimate, r$estimate),
	  cl = as.numeric(!identical(attr(m$conf.int, "conf.level"), attr(r$conf.int, "conf.level"))))
}

test_that("p-values, Clopper-Pearson bounds and estimates match stats::binom.test for every x in 0..n, n up to 200", {
	set.seed(20261214)
	alts <- c("two.sided", "less", "greater")
	cls <- c(0.95, 0.9, 0.8, 0.99, 0.5, 0, 1)
	worst <- c(p = 0, ci = 0, est = 0, cl = 0)
	n_cases <- 0L
	for (n in c(1:60, seq(65, 200, by = 5))) {
		ps <- c(0.5, runif(1), sample(c(0.01, 0.05, 0.95, 0.99, 1e-6, 1 - 1e-6, 0, 1), 1))
		for (x in 0:n) {
			p <- ps[(x %% 3L) + 1L]
			n_cases <- n_cases + 1L
			v <- compare_case(x, n, p, alts[(n_cases %% 3L) + 1L], cls[(n_cases %% 7L) + 1L])
			worst <- pmax(worst, v)
		}
	}
	expect_gt(n_cases, 5000L)
	expect_lte(worst[["p"]], 3e-13)
	expect_lte(worst[["ci"]], 1e-14)
	expect_identical(worst[["est"]], 0)
	expect_identical(worst[["cl"]], 0)
})

test_that("two.sided.method = 'central' and the n >= 1234 bisection branch match stats::binom.test", {
	set.seed(7)
	worst <- c(p = 0, ci = 0, est = 0, cl = 0)
	for (n in c(1233, 1234, 2000, 5000)) for (x in unique(c(0, 1, round(n * c(0.01, 0.3, 0.49, 0.5, 0.51, 0.9)), n - 1, n))) {
		for (p in c(0.5, 0.3, runif(1))) for (alt in c("two.sided", "less", "greater")) {
			worst <- pmax(worst, compare_case(x, n, p, alt, 0.95))
		}
	}
	for (n in c(1:40, 150)) for (x in 0:n) worst <- pmax(worst, compare_case(x, n, 0.37, "two.sided", 0.9, "central"))
	expect_lte(worst[["p"]], 2e-12)
	expect_lte(worst[["ci"]], 2e-14)
	expect_identical(worst[["est"]], 0)
})

test_that("length-2 x, rounding within 1e-7, and R's argument errors are reproduced", {
	expect_equal(edi_binom_test(c(7, 3))$p.value, stats::binom.test(c(7, 3))$p.value, tolerance = 1e-15)
	expect_equal(edi_binom_test(7 + 1e-8, 10)$conf.int, stats::binom.test(7 + 1e-8, 10)$conf.int, tolerance = 1e-15)
	expect_error(edi_binom_test(-1, 10), "'x' must be nonnegative and integer")
	expect_error(edi_binom_test(11, 10), "'n' must be a positive integer >= 'x'")
	expect_error(edi_binom_test(3, 10, p = 1.5), "'p' must be a single number between 0 and 1")
	expect_error(edi_binom_test(3, 10, conf.level = 2), "'conf.level' must be a single number between 0 and 1")
	expect_error(edi_binom_test(1:3), "incorrect length of 'x'")
})

test_that("frozen golden values (fixtures/native_stats_routines_golden.json) are reproduced", {
	skip_if_not_installed("jsonlite")
	path <- test_path("fixtures", "native_stats_routines_golden.json")
	skip_if_not(file.exists(path))
	g <- jsonlite::fromJSON(path, simplifyVector = FALSE)
	for (cs in g$binom) {
		m <- edi_binom_test(cs$x, cs$n, cs$p, alternative = cs$alternative, conf.level = cs$conf_level,
			two.sided.method = cs$method)
		tol <- if (cs$n <= 200) 3e-13 else 2e-12
		expect_lte(rel_err(m$p.value, cs$p_value), tol, label = cs$id)
		expect_lte(max(rel_err(m$conf.int, unlist(cs$conf_int))), 1e-14, label = cs$id)
	}
})
