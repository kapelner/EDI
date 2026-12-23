library(testthat)
library(EDI)

# Native stats::wilcox.test (edi_wilcox_test() / edi_wilcox_test_cpp(), src/edi_stats_routines.h)
# against the live stats::wilcox.test and a frozen golden file. Covered: one-sample, paired and
# two-sample; exact (incl. R >= 4.6's exact conditional distribution under ties and zeroes, via
# the Streitberg-Roehmel shift algorithm) and normal approximation; correct = TRUE / FALSE and
# the Edgeworth terms correct = 1..3; all alternatives; mu != 0; conf.int with the exact
# (Walsh averages / pairwise differences) and asymptotic (uniroot on the step function)
# Hodges-Lehmann interval and estimate; digits.rank = 7 (R 4.7 default) and Inf (R <= 4.6).
#
# R's own algorithm is ported step by step (rank(), table(), its uniroot / zeroin, qnorm AS 241,
# pnorm Cody, the Wilcoxon / signed-rank count recursions), so statistics are identical and
# p-values / interval ends agree to rounding (tolerance 1e-12 relative). Caveat: the asymptotic
# interval is a uniroot(tol = 1e-4) root of a step function, so it is reproduced exactly only when
# EDI and R do the same floating-point arithmetic. EDI's C++ follows R's Makeconf flags, so that
# holds for a normal build; an EDI built with different contraction / -march flags than R can
# land on another point of the same plateau (differences up to ~1e-4, all inside R's own tolerance).

ns <- asNamespace("EDI")
native_available <- function(sym) {
	exists(paste0("_EDI_", sym), envir = ns, inherits = FALSE) || exists(sym, envir = globalenv(), inherits = FALSE)
}
skip_if_not(native_available("edi_wilcox_test_cpp"), "edi_wilcox_test_cpp not in the installed EDI build yet")
# The semantics reproduced are those of R >= 4.7.0 (digits.zap, exact tests under ties); older R
# versions compute different (pre-4.6) answers, so the live comparison needs a current R.
skip_if_not("digits.zap" %in% names(formals(stats:::wilcox.test.default)), "live comparison needs R >= 4.7.0")
edi_wilcox_test <- get("edi_wilcox_test", envir = ns)

# Relative error with a floor: interval ends and estimates are roots of uniroot() on a search
# interval of width ~ the data range, so a root that happens to sit near 0 is compared on that
# scale (scale = 1 here), not relative to its own tiny magnitude.
rel_err <- function(a, b, scale = 1e-300) {
	a <- as.numeric(a); b <- as.numeric(b)
	if (length(a) != length(b)) return(Inf)
	same <- (is.na(a) & is.na(b)) | (!is.na(a) & !is.na(b) & a == b)
	out <- abs(a - b) / pmax(abs(b), scale)
	out[same] <- 0
	out[is.na(out)] <- Inf
	if (length(out)) max(out) else 0
}

quiet <- function(expr) withCallingHandlers(expr, warning = function(w) invokeRestart("muffleWarning"))

compare_args <- function(args) {
	r <- tryCatch(quiet(do.call(stats::wilcox.test, args)), error = function(e) e)
	m <- tryCatch(quiet(do.call(edi_wilcox_test, args)), error = function(e) e)
	if (inherits(r, "error") || inherits(m, "error"))
		return(c(stat = 0, p = 0, ci = 0, cl = 0, est = 0, err = as.numeric(inherits(r, "error") != inherits(m, "error"))))
	c(stat = rel_err(m$statistic, r$statistic), p = rel_err(m$p.value, r$p.value),
	  ci = rel_err(m$conf.int, r$conf.int, 1), cl = rel_err(attr(m$conf.int, "conf.level"), attr(r$conf.int, "conf.level")),
	  est = rel_err(m$estimate, r$estimate, 1), err = 0)
}

gen <- function(n, kind) switch(kind,
	cont = rnorm(n), ties = sample(0:4, n, TRUE), round1 = round(rnorm(n), 1),
	zeroes = c(rep(0, max(1L, n %/% 4L)), rnorm(n))[seq_len(n)], nearties = 1 + rep(c(0, 1e-12, 2e-9), length.out = n) + rnorm(n) * (n %% 2))

test_that("one-sample, paired and two-sample results match stats::wilcox.test over a seeded grid", {
	set.seed(20261214)
	worst <- c(stat = 0, p = 0, ci = 0, cl = 0, est = 0, err = 0)
	n_cases <- 0L
	cors <- list(TRUE, FALSE, 1L, 2L, 3L)
	for (n in c(1:6, 10, 25, 49, 50, 51, 120)) for (kind in c("cont", "ties", "round1", "zeroes", "nearties")) {
		for (alt in sample(c("two.sided", "less", "greater"), 2)) {
			x <- gen(n, kind)
			y <- gen(max(1L, n + sample(-2:2, 1)), kind) + 0.3
			yp <- x + (if (kind == "cont") rnorm(n) else sample(0:2, n, TRUE))
			for (ex in list(NULL, FALSE, TRUE)) {
				if (isTRUE(ex) && n > 60) next
				for (cfg in list(list(x = x), list(x = x, y = y), list(x = x, y = yp, paired = TRUE))) {
					# R's exact conditional interval under ties re-runs the shift algorithm at every
					# candidate bound (minutes at n = 49); keep those intervals to n <= 10 here.
					exact_path <- isTRUE(ex) || (is.null(ex) && n < 50)
					args <- c(cfg, list(alternative = alt, mu = sample(c(0, 0.25, -1), 1), exact = ex,
						correct = cors[[sample.int(5L, 1L)]], conf.int = !(exact_path && kind != "cont" && n > 10),
						conf.level = sample(c(0.8, 0.9, 0.95, 0.99), 1), digits.rank = sample(c(7, Inf), 1)))
					n_cases <- n_cases + 1L
					worst <- pmax(worst, compare_args(args))
				}
			}
		}
	}
	expect_gt(n_cases, 1000L)
	expect_identical(worst[["err"]], 0)
	expect_identical(worst[["stat"]], 0)
	expect_lte(worst[["p"]], 1e-12)
	expect_lte(worst[["ci"]], 1e-12)
	expect_lte(worst[["cl"]], 1e-12)
	expect_lte(worst[["est"]], 1e-12)
})

test_that("the feature combinations EDI's call sites use match exactly on larger samples", {
	set.seed(99)
	worst <- c(stat = 0, p = 0, ci = 0, cl = 0, est = 0, err = 0)
	for (rep in 1:6) for (n in c(8, 30, 49, 60, 200)) {
		yT <- if (rep %% 3 == 0) sample(1:5, n, TRUE) else rnorm(n, 0.3)
		yC <- if (rep %% 3 == 0) sample(1:5, n + 3, TRUE) else rnorm(n + 3)
		d <- if (rep %% 3 == 0) sample(-3:3, n, TRUE) else rnorm(n, 0.2)
		for (alt in c("two.sided", "less", "greater")) {
			delta <- sample(c(0, 0.4), 1)
			# InferenceAllSimpleWilcox: exact = FALSE, correct = TRUE, two-sample
			worst <- pmax(worst, compare_args(list(x = yT, y = yC, mu = delta, exact = FALSE, alternative = alt)))
			worst <- pmax(worst, compare_args(list(x = yT, y = yC, conf.int = TRUE, exact = FALSE, conf.level = 0.9)))
			# KK Wilcoxon IVWC: defaults with conf.int = TRUE (one-sample and two-sample)
			worst <- pmax(worst, compare_args(list(x = d, conf.int = TRUE)))
			# (two-sample exact interval under ties is the slow shift-algorithm search; small n only)
			if (rep %% 3 != 0 || n <= 8) worst <- pmax(worst, compare_args(list(x = yT, y = yC, conf.int = TRUE)))
		}
	}
	expect_identical(worst[["err"]], 0)
	expect_identical(worst[["stat"]], 0)
	expect_lte(max(worst[c("p", "ci", "cl", "est")]), 1e-12)
})

test_that("R's warnings and errors are raised under the same conditions", {
	expect_warning(edi_wilcox_test(c(1, 1, 1), conf.int = TRUE, exact = FALSE), "all observations are zero or tied")
	# (stats::wilcox.test warns and then stops here too)
	expect_warning(try(edi_wilcox_test(c(1, 1), c(1, 1), conf.int = TRUE, exact = FALSE), silent = TRUE), "all observations are tied")
	expect_warning(edi_wilcox_test(c(1, 2), conf.int = TRUE, exact = FALSE, conf.level = 0.99), "requested conf.level not achievable")
	expect_error(edi_wilcox_test(numeric(0)), "not enough \\(non-missing\\) 'x' observations")
	expect_error(edi_wilcox_test(1:3, c(NA_real_)), "not enough 'y' observations")
	expect_error(edi_wilcox_test(1:3, mu = NA), "'mu' must be a single number")
	expect_error(edi_wilcox_test(1:3, conf.int = TRUE, conf.level = 1), "'conf.level' must be a single number between 0 and 1")
	expect_error(edi_wilcox_test(1:3, 1:2, paired = TRUE), "'x' and 'y' must have the same length")
	expect_error(edi_wilcox_test(1:3, correct = 5L), "'correct' must be an integer between 0 and 3")
})

test_that("frozen golden values (fixtures/native_stats_routines_golden.json) are reproduced", {
	skip_if_not_installed("jsonlite")
	path <- test_path("fixtures", "native_stats_routines_golden.json")
	skip_if_not(file.exists(path))
	g <- jsonlite::fromJSON(path, simplifyVector = FALSE)
	for (cs in g$wilcox) {
		args <- list(x = unlist(cs$x), y = if (isTRUE(cs$has_y)) unlist(cs$y) else NULL, alternative = cs$alternative,
			mu = cs$mu, paired = isTRUE(cs$paired), exact = if (identical(cs$exact, "NULL")) NULL else cs$exact,
			correct = cs$correct, conf.int = isTRUE(cs$conf_int_requested), conf.level = cs$conf_level)
		m <- quiet(do.call(edi_wilcox_test, args))
		expect_identical(unname(m$statistic), as.numeric(cs$statistic), label = cs$id)
		expect_lte(rel_err(m$p.value, cs$p_value), 1e-12, label = cs$id)
		if (!isTRUE(cs$conf_int_requested)) next
		ci_ref <- vapply(cs$conf_int, function(v) suppressWarnings(as.numeric(v)), numeric(1)) # "Inf" / "-Inf" / "NaN" strings
		expect_lte(rel_err(m$conf.int, ci_ref, 1), 1e-12, label = cs$id)
		expect_lte(rel_err(m$estimate, suppressWarnings(as.numeric(cs$estimate)), 1), 1e-12, label = cs$id)
	}
})
