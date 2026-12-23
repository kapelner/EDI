library(testthat)
library(EDI)

# Golden tests: the native two-arm G(rho) test survdiff_two_group_cpp() (src/survival_survdiff.h,
# wrapper in src/fast_logrank.cpp) against survival::survdiff(Surv(y, dead) ~ w, rho = rho), live, for
# rho in {0, 1} on a seeded grid (n from 2 to 2000, censoring 0-90%, no / mild / heavy ties, unequal
# arms, arms with no events, all censored, every subject dying at one time). obs, exp, var, chisq and
# p-value <= 1e-12 relative (chisq and O - E relative to max(|value|, 1) / the event count, since
# they cancel to rounding noise when O = E); df identical; where survdiff() stops on a singular variance the native
# result is flagged `singular` with NA chisq / p-value. Also checks that the fused rank-test kernels
# behind InferenceSurvivalLogRank / InferenceSurvivalGehanWilcox (fast_logrank_stats_cpp,
# fast_gehan_wilcox_stats_cpp) give the same score (O - E of the treated arm) and variance.

skip_if_not_installed("survival")

native_or_skip <- function(name, probe) {
	f <- get0(name, envir = asNamespace("EDI"))
	if (!is.function(f)) skip(paste0(name, "() is not in this EDI build (RcppExports not regenerated yet)"))
	ok <- tryCatch({ probe(f); TRUE }, error = function(e) FALSE)
	if (!ok) skip(paste0("the native symbol behind ", name, "() is not in the installed EDI.so (rebuild pending)"))
	f
}
SD <- native_or_skip("survdiff_two_group_cpp", function(f) f(c(1, 2), c(1L, 1L), c(0L, 1L), 0))
LR <- get("fast_logrank_stats_cpp", envir = asNamespace("EDI"))
GW <- get("fast_gehan_wilcox_stats_cpp", envir = asNamespace("EDI"))

max_rel <- function(a, b) {
	a <- as.numeric(a); b <- as.numeric(b)
	if (!identical(is.na(a), is.na(b))) return(Inf)
	k <- !is.na(a)
	if (!any(k)) return(0)
	max(abs(a[k] - b[k]) / pmax(abs(b[k]), .Machine$double.xmin))
}
# Relative to max(|ref|, scale): O - E and chisq cancel to rounding noise (~1e-16 of the event
# count) when observed equals expected, so they are compared relative to the event count / to 1.
max_rel_or_abs <- function(a, b, scale) {
	a <- as.numeric(a); b <- as.numeric(b)
	if (!identical(is.na(a), is.na(b))) return(Inf)
	k <- !is.na(a)
	if (!any(k)) return(0)
	max(abs(a[k] - b[k]) / pmax(abs(b[k]), scale))
}

gen <- function(n, cens, ties, p_treat = 0.5) {
	t <- rexp(n, 0.25)
	c <- if (cens <= 0) rep(Inf, n) else rexp(n, 0.25 * cens / max(1 - cens, 0.02))
	y <- pmin(t, c); dead <- as.integer(t <= c)
	y <- switch(ties, none = (floor(y * 1e6) + 1) / 1e6, mild = (round(y * 10) + 1) / 10, heavy = pmin(ceiling(y / 3), 6) + 0)
	w <- as.integer(stats::runif(n) < p_treat)
	if (n >= 2 && length(unique(w)) < 2) w[1:2] <- c(0L, 1L)
	list(y = y, dead = dead, w = w)
}
grid <- expand.grid(n = c(2L, 3L, 5L, 8L, 13L, 25L, 60L, 150L, 500L, 2000L), cens = c(0, 0.3, 0.6, 0.9),
	ties = c("none", "mild", "heavy"), p_treat = c(0.5, 0.2), stringsAsFactors = FALSE)
set.seed(20261215)
cases <- lapply(seq_len(nrow(grid)), function(i) gen(grid$n[i], grid$cens[i], grid$ties[i], grid$p_treat[i]))
cases <- c(cases, list(
	all_censored    = list(y = c(1, 2, 3, 4), dead = c(0L, 0L, 0L, 0L), w = c(0L, 1L, 0L, 1L)),
	control_only_ev = list(y = c(1, 2, 3, 4), dead = c(0L, 0L, 1L, 1L), w = c(1L, 1L, 0L, 0L)),
	all_die_at_once = list(y = c(3, 3, 3, 3), dead = c(1L, 1L, 1L, 1L), w = c(0L, 1L, 0L, 1L)),
	single_event    = list(y = c(1, 2, 3, 4, 5), dead = c(0L, 0L, 1L, 0L, 0L), w = c(0L, 1L, 0L, 1L, 1L)),
	two_subjects    = list(y = c(1, 2), dead = c(1L, 1L), w = c(0L, 1L))
))

ref_survdiff <- function(d, rho) {
	tryCatch(suppressWarnings(survival::survdiff(survival::Surv(d$y, d$dead) ~ d$w, rho = rho)), error = function(e) e)
}

test_that("obs, exp, var, chisq, df and p-value equal survdiff() for rho = 0 and rho = 1", {
	worst <- 0
	n_singular <- 0L
	for (k in seq_along(cases)) {
		d <- cases[[k]]
		for (rho in c(0, 1)) {
			sd <- ref_survdiff(d, rho)
			nv <- SD(d$y, d$dead, d$w, rho)
			info <- paste("case", k, "rho", rho)
			if (inherits(sd, "error")) {
				# survdiff() stops on a singular variance; the native kernel flags it instead.
				expect_true(nv$singular, info = info)
				expect_true(is.na(nv$chisq) && is.na(nv$pvalue), info = info)
				n_singular <- n_singular + 1L
				next
			}
			expect_false(nv$singular, info = info)
			expect_identical(nv$n, as.integer(sd$n), info = info)
			r <- max(max_rel(nv$obs, sd$obs), max_rel(nv$exp, sd$exp), max_rel(nv$var, sd$var),
				max_rel_or_abs(nv$chisq, sd$chisq, 1), max_rel(nv$pvalue, sd$pvalue))
			expect_lte(r, 1e-12, label = info)
			worst <- max(worst, r)
			expect_identical(nv$df, as.integer(sum(sd$exp > 0) - 1L), info = info)
		}
	}
	expect_gte(n_singular, 1L)
	expect_lte(worst, 1e-12)
})

test_that("the fused LogRank / GehanWilcox kernels' score and variance are survdiff's (rho = 0 / 1) treated O - E and V", {
	worst <- 0
	for (k in seq_along(cases)) {
		d <- cases[[k]]
		if (length(unique(d$w)) < 2) next
		for (rho in c(0, 1)) {
			nv <- SD(d$y, d$dead, d$w, rho)
			fk <- if (rho == 0) LR(d$w, d$y, d$dead) else GW(d$w, d$y, d$dead)
			expect_lte(max_rel_or_abs(fk$score, nv$obs[2] - nv$exp[2], max(1, sum(nv$obs))), 1e-12, label = paste("case", k, rho))
			# var_score is NA when the variance is 0 (the case the Gehan-Wilcox survdiff fallback handled).
			v <- nv$var[2, 2]
			if (v > 0) {
				r <- max_rel(fk$var_score, v)
				expect_lte(r, 1e-12, label = paste("case", k, rho))
				worst <- max(worst, r)
			} else {
				expect_true(is.na(fk$var_score), info = paste("case", k, rho))
			}
		}
	}
	expect_lte(worst, 1e-12)
})

test_that("frozen golden fixture still matches (survdiff part)", {
	skip_if_not_installed("jsonlite")
	path <- test_path("fixtures", "native_km_survdiff_golden.json")
	skip_if_not(file.exists(path), "golden fixture missing")
	fx <- jsonlite::fromJSON(path, simplifyVector = FALSE)
	# Doubles are stored as "%.17g" strings (exact round trip).
	nn <- function(x) vapply(x, function(v) suppressWarnings(as.numeric(as.character(v))), numeric(1))
	for (cs in fx$cases$survdiff) {
		nv <- SD(nn(cs$y), as.integer(nn(cs$dead)), as.integer(nn(cs$w)), nn(cs$rho))
		expect_lte(max_rel(c(nv$obs, nv$exp, nv$var[2, 2], nv$pvalue),
			c(nn(cs$obs), nn(cs$exp), nn(cs$var22), nn(cs$pvalue))), 1e-12)
		expect_lte(max_rel_or_abs(nv$chisq, nn(cs$chisq), 1), 1e-12)
	}
})

test_that("guards: NA times and non-0/1 arms stop", {
	expect_error(SD(c(1, NA), c(1L, 1L), c(0L, 1L), 0), "NA/NaN")
	expect_error(SD(c(1, 2), c(1L, 1L), c(0L, 2L), 0), "0/1")
	expect_error(SD(c(1, 2), c(1L, 1L), c(0L, 1L), -1), "rho")
})
