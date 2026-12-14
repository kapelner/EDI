# Regenerates fixtures/native_stats_routines_golden.json: stats::binom.test, stats::quantile and
# stats::wilcox.test outputs on seeded cases, frozen so the native kernels in
# R/EDI/src/edi_stats_routines.h can be checked independent of the running R version (R and
# Python test suites). The R version used is recorded in the file ("r_version").
# Run from R/package_tests/testthat_bulk:
#   Rscript fixtures/make_native_stats_routines_golden.R
stopifnot(requireNamespace("jsonlite"))
set.seed(20261214)
alts <- c("two.sided", "less", "greater")

binom <- list()
for (n in c(1:12, 20, 49, 50, 100, 200, 1000, 1234, 5000)) {
	xs <- unique(c(0, 1, round(n * c(0.1, 0.5, 0.9)), n))
	for (x in xs) for (p in c(0.5, 0.3, 0.02)) {
		alt <- alts[(length(binom) %% 3L) + 1L]
		cl <- c(0.95, 0.9, 0.99, 0.8)[(length(binom) %% 4L) + 1L]
		method <- if (alt == "two.sided" && length(binom) %% 5L == 0L) "central" else "minlike"
		r <- stats::binom.test(x, n, p, alternative = alt, conf.level = cl, two.sided.method = method)
		binom[[length(binom) + 1L]] <- list(id = sprintf("binom_%d", length(binom) + 1L), x = x, n = n, p = p,
			alternative = alt, conf_level = cl, method = method, p_value = r$p.value,
			conf_int = as.numeric(r$conf.int))
	}
}

quant <- list()
for (n in c(1, 2, 3, 5, 10, 11, 50)) for (kind in 1:2) {
	x <- if (kind == 1L) round(rnorm(n), 3) else sample(0:3, n, TRUE)
	probs <- c(0, 0.01, 0.025, 0.1, 0.25, 1 / 3, 0.5, 0.75, 0.9, 0.975, 0.99, 1)
	for (type in 1:9) {
		quant[[length(quant) + 1L]] <- list(id = sprintf("quantile_%d", length(quant) + 1L), x = x, probs = probs,
			type = type, q = stats::quantile(x, probs, names = FALSE, type = type))
	}
}

wil <- list()
gen <- function(n, kind) switch(kind, round(rnorm(n), 4), sample(0:4, n, TRUE), c(rep(0, max(1L, n %/% 4L)), round(rnorm(n), 3))[seq_len(n)])
for (n in c(1, 2, 3, 5, 8, 15, 30, 49, 50, 80)) for (kind in 1:3) for (design in c("one", "two", "paired")) {
	x <- gen(n, kind)
	y <- if (design == "one") NULL else if (design == "paired") x + gen(n, kind) else gen(max(1L, n - 1L), kind) + 0.5
	alt <- alts[(length(wil) %% 3L) + 1L]
	exact <- list(NULL, FALSE, TRUE)[[(length(wil) %% 3L) + 1L]]
	if (isTRUE(exact) && n > 50) exact <- NULL
	correct <- list(TRUE, FALSE, 2L)[[(length(wil) %/% 3L %% 3L) + 1L]]
	mu <- c(0, 0.2)[(length(wil) %% 2L) + 1L]
	cl <- c(0.95, 0.9, 0.8)[(length(wil) %% 3L) + 1L]
	# R's exact interval under ties (kinds 2-3) is a slow search; keep it to small n
	exact_path <- isTRUE(exact) || (is.null(exact) && n < 50)
	ci <- !(exact_path && kind != 1L && n > 15)
	args <- list(x = x, y = y, alternative = alt, mu = mu, paired = design == "paired", exact = exact,
		correct = correct, conf.int = ci, conf.level = cl)
	r <- tryCatch(suppressWarnings(do.call(stats::wilcox.test, args)), error = function(e) NULL)
	if (is.null(r)) next
	wil[[length(wil) + 1L]] <- list(id = sprintf("wilcox_%d", length(wil) + 1L), x = x, y = if (is.null(y)) list() else y,
		has_y = !is.null(y), alternative = alt, mu = mu, paired = design == "paired",
		exact = if (is.null(exact)) "NULL" else exact, correct = correct, conf_int_requested = ci, conf_level = cl,
		statistic = unname(r$statistic), p_value = r$p.value,
		conf_int = if (ci) as.numeric(r$conf.int) else list(),
		achieved_conf_level = if (ci) attr(r$conf.int, "conf.level") else list(),
		estimate = if (ci) unname(r$estimate) else list())
}

out <- list(r_version = R.version.string, svn_rev = R.version[["svn rev"]], generated = format(Sys.Date()),
	binom = binom, quantile = quant, wilcox = wil)
path <- file.path("fixtures", "native_stats_routines_golden.json")
txt <- jsonlite::toJSON(out, auto_unbox = TRUE, digits = I(17), null = "null", na = "string")
writeLines(txt, path)
# round-trip check: every double must come back bit-identical
back <- jsonlite::fromJSON(path, simplifyVector = FALSE)
for (k in seq_along(binom)) stopifnot(identical(as.numeric(unlist(back$binom[[k]]$conf_int)), binom[[k]]$conf_int), identical(as.numeric(back$binom[[k]]$p_value), binom[[k]]$p_value))
cat("wrote", path, ":", length(binom), "binom,", length(quant), "quantile,", length(wil), "wilcox cases\n")
