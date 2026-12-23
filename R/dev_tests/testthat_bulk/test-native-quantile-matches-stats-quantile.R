library(testthat)
library(EDI)

# Native stats::quantile(names = FALSE) for all nine types (edi_quantile() /
# edi_quantile_cpp(), src/edi_stats_routines.h). The formulas, the fuzz of
# 4 * .Machine$double.eps (0 for type 7) and R's padding of the order statistics
# are reproduced, so results must be bit-identical to stats::quantile.

ns <- asNamespace("EDI")
native_available <- function(sym) {
	exists(paste0("_EDI_", sym), envir = ns, inherits = FALSE) || exists(sym, envir = globalenv(), inherits = FALSE)
}
skip_if_not(native_available("edi_quantile_cpp"), "edi_quantile_cpp not in the installed EDI build yet")
edi_quantile <- get("edi_quantile", envir = ns)

test_that("all nine types are bit-identical to stats::quantile on seeded data, ties, tiny n and edge probs", {
	set.seed(20261214)
	probs_fixed <- c(0, 1, 0.5, 0.25, 0.75, 0.025, 0.975, 0.005, 0.995, 1 / 3, 2 / 3, 0.1, 0.9, 1e-12, 1 - 1e-12)
	n_cases <- 0L
	for (rep in 1:16) for (n in c(1:12, 17, 50, 99, 100, 101, 1000)) {
		x <- switch((rep %% 4L) + 1L, rnorm(n), sample(0:3, n, TRUE), round(rexp(n), 1), c(rep(-Inf, 0), rnorm(n) * 1e6))
		probs <- c(probs_fixed, runif(10), seq(0, 1, length.out = n + 1L)[seq_len(min(n + 1L, 30L))])
		for (type in 1:9) {
			n_cases <- n_cases + 1L
			expect_identical(edi_quantile(x, probs, type = type), stats::quantile(x, probs, names = FALSE, type = type),
				info = paste("n", n, "type", type, "rep", rep))
		}
	}
	expect_gt(n_cases, 2500L)
})

test_that("NA handling, NA probs, empty input and errors follow stats::quantile", {
	x <- c(3, NA, 1, 2, NaN, 5)
	for (type in 1:9) {
		expect_identical(edi_quantile(x, c(0.1, NA, 0.9), na.rm = TRUE, type = type),
			stats::quantile(x, c(0.1, NA, 0.9), na.rm = TRUE, names = FALSE, type = type))
		expect_identical(edi_quantile(numeric(0), c(0, 0.5), type = type),
			stats::quantile(numeric(0), c(0, 0.5), names = FALSE, type = type))
		expect_identical(edi_quantile(c(4, Inf, -Inf, 2), c(0, 0.3, 1), type = type),
			stats::quantile(c(4, Inf, -Inf, 2), c(0, 0.3, 1), names = FALSE, type = type))
	}
	expect_error(edi_quantile(x, 0.5), "missing values and NaN's not allowed if 'na.rm' is FALSE")
	expect_error(edi_quantile(1:3, 1.5), "'probs' outside \\[0,1\\]")
	expect_error(edi_quantile(1:3, 0.5, type = 10), "'type' must be an integer in 1..9")
	expect_identical(edi_quantile(1:3, 1 + 1e-15), stats::quantile(1:3, 1 + 1e-15, names = FALSE))
})

test_that("frozen golden values (fixtures/native_stats_routines_golden.json) are reproduced", {
	skip_if_not_installed("jsonlite")
	path <- test_path("fixtures", "native_stats_routines_golden.json")
	skip_if_not(file.exists(path))
	g <- jsonlite::fromJSON(path, simplifyVector = FALSE)
	for (cs in g$quantile) {
		expect_identical(edi_quantile(as.numeric(unlist(cs$x)), as.numeric(unlist(cs$probs)), type = cs$type), as.numeric(unlist(cs$q)), info = cs$id)
	}
})
