library(testthat)
library(EDI)

# Native stats::var / sd / cov / cor (Pearson) / median / IQR / quantile(names = TRUE) /
# weighted.mean / mad / ave(FUN = mean) (src/edi_summary_stats.h, R wrappers in
# R/helper_math.R). R's algorithms are reproduced step by step (long double two-pass
# means and cross-products, partial-sort medians, R's mean() for the middle pair), so
# every result must be identical() to the stats function, NA versus NaN included.

ns <- asNamespace("EDI")
native_available <- function(sym) {
	exists(paste0("_EDI_", sym), envir = ns, inherits = FALSE) || exists(sym, envir = globalenv(), inherits = FALSE)
}
skip_if_not(native_available("edi_sd_cpp") && native_available("edi_cov_cpp"),
	"native summary statistics not in the installed EDI build yet")
edi_sd <- get("edi_sd", envir = ns)
edi_var <- get("edi_var", envir = ns)
edi_cov <- get("edi_cov", envir = ns)
edi_cor <- get("edi_cor", envir = ns)
edi_median <- get("edi_median", envir = ns)
edi_iqr <- get("edi_iqr", envir = ns)
edi_quantile <- get("edi_quantile", envir = ns)
edi_weighted_mean <- get("edi_weighted_mean", envir = ns)
edi_mad <- get("edi_mad", envir = ns)
edi_ave <- get("edi_ave", envir = ns)

# Seeded vectors covering the awkward cases: ties, constants, huge / tiny magnitudes
# (long double overflow retry in mean()), +-Inf, NA and NaN, integers.
summary_stat_inputs <- function(seed = 20261214L) {
	set.seed(seed)
	out <- list()
	lens <- c(0:12, 17, 50, 99, 100, 101, 999, 1000, 10000, 100000)
	for (n in lens) for (kind in 1:10) {
		x <- switch(kind,
			rnorm(n),
			sample(0:3, n, TRUE) + 0,
			rep(pi, n),
			rnorm(n) * 1e300,
			rnorm(n, 1e8, 1e-3),
			round(rexp(n), 1),
			{ v <- rnorm(n); v[sample.int(n, n %/% 4)] <- NA; v },
			{ v <- rnorm(n); v[sample.int(n, n %/% 5)] <- NaN; v },
			{ v <- rnorm(n); if (n) v[sample.int(n, max(1L, n %/% 7))] <- sample(c(Inf, -Inf), max(1L, n %/% 7), TRUE); v },
			sample.int(1000L, n, TRUE))
		out[[length(out) + 1L]] <- x
	}
	out[[length(out) + 1L]] <- c(.Machine$double.xmax, .Machine$double.xmax)
	out[[length(out) + 1L]] <- c(-.Machine$double.xmax, .Machine$double.xmax, .Machine$double.xmax)
	out[[length(out) + 1L]] <- c(NA, NaN, 1)
	out[[length(out) + 1L]] <- c(NaN, NA, 1)
	out[[length(out) + 1L]] <- c(1L, NA, 3L)
	out[[length(out) + 1L]] <- c(-0, 0, -0, 0)
	out
}

test_that("sd and var of vectors are identical to stats::sd / stats::var", {
	n_cases <- 0L
	for (x in summary_stat_inputs()) for (na_rm in c(FALSE, TRUE)) {
		n_cases <- n_cases + 1L
		expect_identical(edi_sd(x, na.rm = na_rm), stats::sd(x, na.rm = na_rm), info = paste("n", length(x)))
		expect_identical(edi_var(x, na.rm = na_rm), stats::var(x, na.rm = na_rm), info = paste("n", length(x)))
	}
	expect_identical(edi_sd(c(TRUE, FALSE, TRUE)), stats::sd(c(TRUE, FALSE, TRUE)))
	m <- matrix(c(1, 4, 2, 8, 5, 7), 3)
	expect_identical(edi_sd(m), stats::sd(m))
	expect_error(edi_sd(factor(1:3)), "defunct")
	expect_gt(n_cases, 400L)
})

test_that("median, IQR and mad are identical to the stats functions", {
	n_cases <- 0L
	for (x in summary_stat_inputs(7L)) for (na_rm in c(FALSE, TRUE)) {
		n_cases <- n_cases + 1L
		expect_identical(edi_median(x, na.rm = na_rm), stats::median(x, na.rm = na_rm), info = paste("n", length(x)))
		expect_identical(edi_mad(x, na.rm = na_rm), stats::mad(x, na.rm = na_rm), info = paste("n", length(x)))
		expect_identical(edi_mad(x, center = 0.5, constant = 2, na.rm = na_rm),
			stats::mad(x, center = 0.5, constant = 2, na.rm = na_rm), info = paste("n", length(x)))
		if (na_rm || !anyNA(x)) for (type in c(1L, 7L, 8L)) {
			expect_identical(edi_iqr(x, na.rm = na_rm, type = type), stats::IQR(x, na.rm = na_rm, type = type),
				info = paste("n", length(x), "type", type))
		}
		if (na_rm && length(x) %% 2L == 0L) {
			msg <- function(e) conditionMessage(e)
			expect_identical(tryCatch(edi_mad(x, na.rm = TRUE, low = TRUE), error = msg),
				tryCatch(stats::mad(x, na.rm = TRUE, low = TRUE), error = msg))
			expect_identical(tryCatch(edi_mad(x, na.rm = TRUE, high = TRUE), error = msg),
				tryCatch(stats::mad(x, na.rm = TRUE, high = TRUE), error = msg))
		}
	}
	# integer / logical results keep R's type
	for (x in list(1:5, 1:6, c(3L, NA, 1L), c(TRUE, FALSE, TRUE), c(TRUE, FALSE), integer(0), logical(0), c(x = 2, y = 1))) {
		expect_identical(edi_median(x), stats::median(x))
		expect_identical(edi_median(x, na.rm = TRUE), stats::median(x, na.rm = TRUE))
	}
	expect_error(edi_median(factor(1:3)), "need numeric data")
	expect_error(edi_iqr(c(1, NA)), "missing values and NaN's not allowed if 'na.rm' is FALSE")
	expect_error(edi_mad(1:4, low = TRUE, high = TRUE), "'low' and 'high' cannot be both TRUE")
	expect_gt(n_cases, 400L)
})

test_that("quantile(names = TRUE) gives stats::quantile's values and names", {
	set.seed(99)
	x <- rnorm(57)
	for (probs in list(c(0.1, 0.5, 0.9), 0.45, c(0, 1), c(0.025, NA, 0.975), 1 / 3, c(1e-12, 1 - 1e-12),
		seq(0, 1, length.out = 7), seq(0, 1, length.out = 150), runif(20), numeric(0))) {
		for (type in c(7L, 8L)) {
			expect_identical(edi_quantile(x, probs, names = TRUE, type = type), stats::quantile(x, probs, type = type))
		}
	}
	expect_identical(edi_quantile(x, c(0.1, 0.123456789), names = TRUE, digits = 3),
		stats::quantile(x, c(0.1, 0.123456789), digits = 3))
	expect_identical(unique(edi_quantile(c(1, 1, 2, 5), seq(0, 1, 0.25), na.rm = TRUE)),
		unique(stats::quantile(c(1, 1, 2, 5), seq(0, 1, 0.25), na.rm = TRUE)))
})

test_that("weighted.mean is identical to stats::weighted.mean, zero / NA weights included", {
	set.seed(3)
	n_cases <- 0L
	for (x in summary_stat_inputs(11L)) {
		n <- length(x)
		for (wk in 1:5) {
			w <- switch(wk, runif(n), { v <- runif(n); v[sample.int(n, n %/% 3)] <- 0; v }, rep(0, n),
				{ v <- runif(n); if (n) v[sample.int(n, max(1L, n %/% 6))] <- NA; v }, sample.int(5L, n, TRUE))
			for (na_rm in c(FALSE, TRUE)) {
				n_cases <- n_cases + 1L
				expect_identical(edi_weighted_mean(x, w, na.rm = na_rm), stats::weighted.mean(x, w, na.rm = na_rm),
					info = paste("n", n, "w", wk))
			}
		}
		expect_identical(edi_weighted_mean(x), stats::weighted.mean(x))
		expect_identical(edi_weighted_mean(x, na.rm = TRUE), stats::weighted.mean(x, na.rm = TRUE))
	}
	expect_error(edi_weighted_mean(1:3, 1:2), "'x' and 'w' must have the same length")
	expect_gt(n_cases, 2000L)
})

test_that("var / cov / cor of matrices match stats for every use method, with names and zero-sd columns", {
	set.seed(5)
	uses <- c("everything", "all.obs", "complete.obs", "na.or.complete", "pairwise.complete.obs")
	n_cases <- 0L
	for (n in c(0L, 1L, 2L, 3L, 5L, 10L, 40L, 500L)) for (p in c(1L, 2L, 4L)) for (pat in 1:4) {
		M <- matrix(rnorm(n * p), n, p)
		if (pat >= 2L && n * p > 0L) M[sample.int(n * p, max(1L, (n * p) %/% 6))] <- if (pat == 2L) NA else NaN
		if (pat == 4L && p >= 2L) M[, 2L] <- 3
		if (pat == 3L) colnames(M) <- paste0("v", seq_len(p))
		Y <- matrix(rnorm(n * 2L), n, 2L, dimnames = list(NULL, c("a", "b")))
		for (use in uses) {
			n_cases <- n_cases + 1L
			for (cor in c(FALSE, TRUE)) {
				f_edi <- if (cor) edi_cor else edi_cov
				f_r <- if (cor) stats::cor else stats::cov
				r1 <- tryCatch(suppressWarnings(f_r(M, use = use)), error = function(e) conditionMessage(e))
				e1 <- tryCatch(suppressWarnings(f_edi(M, use = use)), error = function(e) conditionMessage(e))
				expect_identical(e1, r1, info = paste(n, p, pat, use, cor))
				r2 <- tryCatch(suppressWarnings(f_r(M, Y, use = use)), error = function(e) conditionMessage(e))
				e2 <- tryCatch(suppressWarnings(f_edi(M, Y, use = use)), error = function(e) conditionMessage(e))
				expect_identical(e2, r2, info = paste("xy", n, p, pat, use, cor))
				if (n > 0L) {
					r3 <- tryCatch(suppressWarnings(f_r(M[, 1L], Y[, 1L], use = use)), error = function(e) conditionMessage(e))
					e3 <- tryCatch(suppressWarnings(f_edi(M[, 1L], Y[, 1L], use = use)), error = function(e) conditionMessage(e))
					expect_identical(e3, r3, info = paste("vec", n, p, pat, use, cor))
				}
			}
		}
		expect_identical(edi_var(M), stats::var(M))
		expect_identical(edi_var(M, na.rm = TRUE), stats::var(M, na.rm = TRUE))
	}
	Z <- cbind(a = rnorm(10), b = 1)
	expect_warning(edi_cor(Z), "the standard deviation is zero")
	expect_identical(suppressWarnings(edi_cor(Z)), suppressWarnings(stats::cor(Z)))
	df <- data.frame(u = rnorm(8), v = rnorm(8))
	expect_identical(edi_var(df), stats::var(df))
	expect_identical(edi_cor(df), stats::cor(df))
	expect_gt(n_cases, 400L)
})

test_that("ave(x, g) with FUN = mean is identical to stats::ave", {
	set.seed(8)
	for (n in c(1L, 2L, 7L, 100L, 5000L)) for (k in c(1L, 3L, 50L)) {
		x <- rnorm(n) * 10^sample(-3:3, 1)
		g <- sample.int(k, n, TRUE)
		expect_identical(edi_ave(x, g), stats::ave(x, g))
		gf <- factor(g, levels = rev(seq_len(k + 1L)))
		expect_identical(edi_ave(x, gf), stats::ave(x, gf))
		gna <- g; gna[sample.int(n, max(1L, n %/% 5))] <- NA
		expect_identical(edi_ave(x, gna), stats::ave(x, gna))
		expect_identical(edi_ave(x, g, g %% 2L), stats::ave(x, g, g %% 2L))
		xi <- sample.int(9L, n, TRUE)
		expect_identical(edi_ave(xi, g), stats::ave(xi, g))
		names(x) <- paste0("r", seq_len(n))
		expect_identical(edi_ave(x, g), stats::ave(x, g))
	}
	expect_identical(edi_ave(1:3, c(NA, NA, NA)), stats::ave(1:3, c(NA, NA, NA)))
	X <- matrix(rnorm(40), 10, 4, dimnames = list(NULL, letters[1:4])); s <- rep(1:3, length.out = 10)
	expect_identical(X - apply(X, 2L, function(col) edi_ave(col, s)), X - apply(X, 2L, function(col) stats::ave(col, s)))
})

test_that("frozen golden values (fixtures/native_summary_stats_golden.json) are reproduced", {
	skip_if_not_installed("jsonlite")
	path <- test_path("fixtures", "native_summary_stats_golden.json")
	skip_if_not(file.exists(path))
	g <- jsonlite::fromJSON(path, simplifyVector = FALSE)
	num <- function(v) as.numeric(vapply(v, function(e) if (is.null(e)) NA_real_ else as.numeric(e), 0))
	for (cs in g$cases) {
		x <- num(cs$x)
		expect_equal(edi_sd(x), num(list(cs$sd)), tolerance = 0, info = cs$id)
		expect_equal(edi_var(x), num(list(cs$var)), tolerance = 0, info = cs$id)
		expect_equal(edi_median(x), num(list(cs$median)), tolerance = 0, info = cs$id)
		expect_equal(edi_iqr(x), num(list(cs$iqr)), tolerance = 0, info = cs$id)
		expect_equal(edi_mad(x), num(list(cs$mad)), tolerance = 0, info = cs$id)
		expect_equal(edi_weighted_mean(x, num(cs$w)), num(list(cs$weighted_mean)), tolerance = 0, info = cs$id)
	}
})
