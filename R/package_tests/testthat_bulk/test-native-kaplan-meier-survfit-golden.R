library(testthat)
library(EDI)

# Golden tests: EDI's native Kaplan-Meier kernels (src/survival_km.h, Rcpp wrappers in
# src/fast_survival_stats.cpp) against survival::survfit(), quantile.survfit(),
# summary(rmean =) and coxph(~ 1, method = "breslow") martingale residuals, live, on a seeded grid:
# n from 2 to 2000, censoring 0-90%, no / mild / heavy ties, all-censored arms, a single event,
# S(t) sitting exactly at 0.5 over an interval, medians and limits not reached, several
# confidence levels, integer and non-integer (Bayesian-bootstrap) case weights including zeros.
# Tolerances: curve, Greenwood SE, RMST and its SE <= 1e-12 relative, the martingale contrast
# <= 1e-12 relative to max(|value|, 1);
# medians and Brookmeyer-Crowley limits identical (data time points or midpoints of two), NA
# pattern included. Times are k / 10 or integers so ties are bit-identical (survfit() merges
# times within ~1e-8 relative, the native kernels tie exact doubles only).

skip_if_not_installed("survival")

native_fn <- function(name) {
	f <- get0(name, envir = asNamespace("EDI"))
	if (!is.function(f)) skip(paste0(name, "() is not in this EDI build (RcppExports not regenerated yet)"))
	f
}
native_or_skip <- function(name, probe) {
	f <- native_fn(name)
	ok <- tryCatch({ probe(f); TRUE }, error = function(e) FALSE)
	if (!ok) skip(paste0("the native symbol behind ", name, "() is not in the installed EDI.so (rebuild pending)"))
	f
}
KMC <- native_or_skip("km_curve_cpp", function(f) f(c(1, 2), c(1L, 0L)))
KMQ <- native_or_skip("km_median_ci_cpp", function(f) f(c(1, 2), c(1L, 0L)))
KMA <- native_or_skip("km_median_ci_by_arm_cpp", function(f) f(c(1, 2), c(1L, 0L), c(0L, 1L)))
KMR <- native_or_skip("km_rmst_cpp", function(f) f(c(1, 2), c(1L, 0L)))
KMW <- native_or_skip("km_weighted_stat_cpp", function(f) f(c(1, 2), c(1L, 0L), NULL, "median"))
MMD <- native_or_skip("survival_null_martingale_mean_difference_cpp", function(f) f(c(1, 2), c(1L, 0L), c(0L, 1L), c(1, 1)))

# Max elementwise relative difference after requiring the same NA / Inf pattern.
max_rel <- function(a, b) {
	a <- as.numeric(a); b <- as.numeric(b)
	stopifnot(length(a) == length(b))
	if (!identical(is.na(a), is.na(b))) return(Inf)
	keep <- !is.na(a)
	a <- a[keep]; b <- b[keep]
	if (!identical(is.infinite(a), is.infinite(b)) || any(a[is.infinite(a)] != b[is.infinite(b)])) return(Inf)
	keep <- is.finite(a)
	a <- a[keep]; b <- b[keep]
	if (!length(a)) return(0)
	max(abs(a - b) / pmax(abs(b), .Machine$double.xmin))
}
# Relative to max(|ref|, 1): martingale contrasts are differences of O(1) means and cancel to
# rounding noise near 0.
max_rel_or_abs <- function(a, b) {
	if (!identical(is.na(a), is.na(b))) return(Inf)
	keep <- !is.na(a)
	max(c(0, abs(a[keep] - b[keep]) / pmax(abs(b[keep]), 1)))
}

gen_case <- function(n, cens, ties) {
	t <- rexp(n, 0.25)
	c <- if (cens <= 0) rep(Inf, n) else rexp(n, 0.25 * cens / max(1 - cens, 0.02))
	y <- pmin(t, c)
	dead <- as.integer(t <= c)
	y <- switch(ties,
		none  = (floor(y * 1e6) + 1) / 1e6,
		mild  = (round(y * 10) + 1) / 10,
		heavy = pmin(ceiling(y / 3), 6) + 0)
	list(y = y, dead = dead)
}

grid <- expand.grid(n = c(2L, 3L, 5L, 8L, 13L, 25L, 60L, 150L, 500L, 2000L), cens = c(0, 0.3, 0.6, 0.9),
	ties = c("none", "mild", "heavy"), rep = 1:2, stringsAsFactors = FALSE)
set.seed(20261214)
cases <- lapply(seq_len(nrow(grid)), function(i) gen_case(grid$n[i], grid$cens[i], grid$ties[i]))
special <- list(
	all_censored   = list(y = c(1, 2, 3, 4), dead = c(0L, 0L, 0L, 0L)),
	single_event   = list(y = c(1, 2, 3, 4, 5), dead = c(0L, 0L, 1L, 0L, 0L)),
	one_subject_ev = list(y = 2.5, dead = 1L),
	one_subject_c  = list(y = 2.5, dead = 0L),
	half_to_end    = list(y = c(1, 2, 3, 4), dead = c(1L, 1L, 0L, 0L)),          # S = 0.5 flat to the end
	half_interval  = list(y = c(1, 2, 3, 4), dead = c(1L, 1L, 1L, 1L)),          # S = 0.5 on [2, 3)
	half_censor_gap = list(y = c(1, 2, 2.5, 3, 4, 5), dead = c(1L, 1L, 0L, 0L, 1L, 0L)),
	all_die_at_once = list(y = c(3, 3, 3), dead = c(1L, 1L, 1L)),
	not_reached    = list(y = c(1, 2, 3, 4, 5, 6), dead = c(1L, 0L, 0L, 1L, 0L, 0L)),
	time_zero      = list(y = c(0, 0, 1, 2, 3), dead = c(1L, 0L, 1L, 1L, 0L))
)
cases <- c(cases, special)
levels_ <- c(0.8, 0.9, 0.95, 0.99)

test_that("the unweighted KM curve and Greenwood SE equal survfit()", {
	worst <- 0
	for (k in seq_along(cases)) {
		d <- cases[[k]]
		sf <- survival::survfit(survival::Surv(d$y, d$dead) ~ 1)
		nv <- KMC(d$y, d$dead)
		expect_identical(nv$time, sf$time, info = paste("case", k))
		expect_identical(nv$n_risk, as.numeric(sf$n.risk), info = paste("case", k))
		expect_identical(nv$n_event, as.numeric(sf$n.event), info = paste("case", k))
		r <- max(max_rel(nv$surv, sf$surv), max_rel(nv$std_err, sf$std.err))
		expect_lte(r, 1e-12, label = paste("case", k, "curve/SE rel diff"))
		worst <- max(worst, r)
	}
	expect_lte(worst, 1e-12)
})

test_that("medians and Brookmeyer-Crowley limits are identical to quantile(survfit(), 0.5) at several levels", {
	n_checked <- 0L
	for (k in seq_along(cases)) {
		d <- cases[[k]]
		for (cl in levels_) {
			sf <- survival::survfit(survival::Surv(d$y, d$dead) ~ 1, conf.int = cl)
			q <- stats::quantile(sf, 0.5)
			ref <- unname(c(q$quantile, q$lower, q$upper))
			got <- unname(KMQ(d$y, d$dead, NULL, cl))
			expect_identical(got, as.numeric(ref), info = paste("case", k, "level", cl))
			n_checked <- n_checked + 1L
		}
	}
	expect_gt(n_checked, 900L)
})

test_that("the point-estimate median kernels (get_survival_stat_for_group, the BRT kernel) equal quantile(survfit(), 0.5)", {
	G <- get("get_survival_stat_for_group", envir = asNamespace("EDI"))
	P <- get("compute_survival_stat_diff_rand_bootstrap_parallel_cpp", envir = asNamespace("EDI"))
	for (k in seq_along(cases)) {
		d <- cases[[k]]
		ref <- as.numeric(unname(stats::quantile(survival::survfit(survival::Surv(d$y, d$dead) ~ 1), 0.5, conf.int = FALSE)))
		expect_identical(G(d$y, d$dead, "median"), ref, info = paste("case", k))
		# BRT kernel, identity resample, all rows "control" against a one-row treated arm at time 0 dead:
		# its median is 0, so the replicate equals 0 - ref.
		n <- length(d$y)
		yy <- c(d$y, 0); dd <- c(d$dead, 1L)
		got <- P(yy, dd, matrix(seq_len(n + 1L), ncol = 1), matrix(c(rep(0L, n), 1L), ncol = 1), 0, FALSE, NULL, 1L)
		expect_identical(got, if (is.na(ref)) NA_real_ else 0 - ref, info = paste("case", k, "BRT"))
	}
})

test_that("per-arm medians and limits equal the grouped survfit(~ w) quantiles KMDiff used", {
	set.seed(7)
	for (k in seq_len(120)) {
		g <- grid[((k - 1) %% nrow(grid)) + 1, ]
		n <- max(4L, g$n)
		d <- gen_case(n, g$cens, g$ties)
		w <- sample(rep(0:1, length.out = n))
		cl <- levels_[(k %% 4) + 1]
		fit <- survival::survfit(survival::Surv(d$y, d$dead) ~ w, conf.int = cl)
		q <- stats::quantile(fit, 0.5)
		i1 <- which(rownames(q$lower) == "w=1"); i0 <- which(rownames(q$lower) == "w=0")
		ref <- c(m_T = q$quantile[i1, 1], l_T = q$lower[i1, 1], u_T = q$upper[i1, 1],
			m_C = q$quantile[i0, 1], l_C = q$lower[i0, 1], u_C = q$upper[i0, 1])
		expect_identical(unname(KMA(d$y, d$dead, w, cl)), unname(as.numeric(ref)), info = paste("case", k))
	}
})

test_that("RMST and its SE equal summary(survfit(), rmean = tau) for tau inside, at and past the last time", {
	worst <- 0
	for (k in seq_along(cases)) {
		d <- cases[[k]]
		sf <- survival::survfit(survival::Surv(d$y, d$dead) ~ 1)
		for (tau in unique(c(max(d$y), stats::median(d$y), max(d$y) * 1.5 + 1))) {
			if (!(tau > 0)) next
			tab <- summary(sf, rmean = tau)$table
			got <- KMR(d$y, d$dead, NULL, tau)
			r <- max_rel(got, c(tab[["rmean"]], tab[["se(rmean)"]]))
			expect_lte(r, 1e-12, label = paste("case", k, "tau", tau))
			worst <- max(worst, r)
		}
	}
	expect_lte(worst, 1e-12)
})

test_that("weighted KM (integer, zero and Bayesian-bootstrap weights) equals survfit(weights =)", {
	set.seed(99)
	worst <- 0
	for (k in seq_along(cases)) {
		d <- cases[[k]]
		n <- length(d$y)
		for (scheme in c("int", "dirichlet", "with_zeros")) {
			wt <- switch(scheme,
				int = as.numeric(sample(0:3, n, replace = TRUE)),
				dirichlet = { e <- rexp(n); e / sum(e) * n },
				with_zeros = { e <- rexp(n); e[sample.int(n, floor(n / 3))] <- 0; e })
			if (sum(wt) <= 0) wt[1] <- 1
			sf <- survival::survfit(survival::Surv(d$y, d$dead) ~ 1, weights = wt)
			nv <- KMC(d$y, d$dead, wt)
			expect_identical(nv$time, sf$time, info = paste("case", k, scheme))
			r <- max(max_rel(nv$surv, sf$surv), max_rel(nv$n_risk, sf$n.risk), max_rel(nv$n_event, sf$n.event))
			# Integer weights keep survfit's Greenwood SE (non-integer weights switch it to the IJ SE).
			if (scheme == "int") r <- max(r, max_rel(nv$std_err, sf$std.err))
			expect_lte(r, 1e-12, label = paste("case", k, scheme))
			worst <- max(worst, r)
			# The weighted median the Bayesian bootstrap uses: quantile() of the weighted fit.
			expect_identical(KMW(d$y, d$dead, wt, "median"), as.numeric(unname(stats::quantile(sf, 0.5, conf.int = FALSE))),
				info = paste("case", k, scheme, "median"))
			expect_lte(max_rel(KMW(d$y, d$dead, wt, "min_surv"), if (length(sf$surv)) min(sf$surv) else 1), 1e-12)
		}
	}
	expect_lte(worst, 1e-12)
})

# The weighted-bootstrap area the R helpers integrated over survfit(weights =) (pre-native code).
old_area <- function(y, dead, wt, tau = NULL) {
	keep <- is.finite(y) & is.finite(dead) & is.finite(wt) & wt > 0
	y <- y[keep]; dead <- dead[keep]; wt <- wt[keep]
	fit <- survival::survfit(survival::Surv(y, dead) ~ 1, weights = wt)
	tau <- if (is.null(tau)) max(y) else min(tau, max(y))
	times <- c(0, fit$time); s <- c(1, fit$surv); area <- 0
	for (i in seq_along(times)) {
		if (times[i] >= tau) break
		end <- if (i < length(times)) min(times[i + 1L], tau) else tau
		area <- area + s[i] * (end - times[i])
	}
	area
}

test_that("the weighted restricted-mean area equals the survfit-based loop it replaces", {
	set.seed(5)
	worst <- 0
	for (k in seq_along(cases)) {
		d <- cases[[k]]
		n <- length(d$y)
		e <- rexp(n); wt <- e / sum(e) * n
		for (tau in list(NULL, stats::median(d$y))) {
			if (!is.null(tau) && !(tau > 0)) next
			ref <- old_area(d$y, d$dead, wt, tau)
			got <- KMW(d$y, d$dead, wt, "restricted_mean", if (is.null(tau)) NA_real_ else tau)
			r <- max_rel(got, ref)
			expect_lte(r, 1e-12, label = paste("case", k))
			worst <- max(worst, r)
		}
	}
	expect_lte(worst, 1e-12)
})

# The pre-native R reference (coxph(~ 1, breslow) martingale residuals + survfit(weights) S(t-)).
old_mmd <- function(y, dead, w, row_weights, peto_prentice = FALSE) {
	keep <- is.finite(y) & is.finite(dead) & is.finite(row_weights) & row_weights > 0
	y <- y[keep]; dead <- dead[keep]; w <- w[keep]; row_weights <- row_weights[keep]
	so <- survival::Surv(y, dead)
	cx <- survival::coxph(so ~ 1, weights = row_weights, method = "breslow")
	M <- as.numeric(stats::residuals(cx, type = "martingale"))
	if (peto_prentice) {
		km <- survival::survfit(so ~ 1, weights = row_weights)
		M <- c(1, km$surv)[findInterval(y, km$time, left.open = TRUE) + 1L] * M
	}
	sum(row_weights[w == 1] * M[w == 1]) / sum(row_weights[w == 1]) -
		sum(row_weights[w == 0] * M[w == 0]) / sum(row_weights[w == 0])
}

test_that("the weighted null martingale contrast equals coxph(~ 1, breslow) residuals (with and without Peto-Prentice weights)", {
	set.seed(11)
	worst <- 0
	for (k in seq_along(cases)) {
		d <- cases[[k]]
		n <- length(d$y)
		if (n < 4 || sum(d$dead) == 0) next
		w <- sample(rep(0:1, length.out = n))
		e <- rexp(n); wt <- e / sum(e) * n
		if (k %% 3 == 0) wt[sample.int(n, floor(n / 4))] <- 0
		if (sum(wt[w == 1]) <= 0 || sum(wt[w == 0]) <= 0) next
		for (pp in c(FALSE, TRUE)) {
			r <- max_rel_or_abs(MMD(d$y, d$dead, w, wt, pp), old_mmd(d$y, d$dead, w, wt, pp))
			expect_lte(r, 1e-12, label = paste("case", k, "peto", pp))
			worst <- max(worst, r)
		}
	}
	expect_lte(worst, 1e-12)
})

test_that("guards: NA times stop, empty input gives NA, a missing arm gives NA limits", {
	expect_error(KMC(c(1, NA), c(1L, 0L)), "NA/NaN")
	expect_true(all(is.na(KMQ(numeric(0), integer(0)))))
	expect_true(all(is.na(KMA(c(1, 2, 3), c(1L, 1L, 0L), c(1L, 1L, 1L))[c("m_C", "l_C", "u_C")])))
	expect_true(is.na(MMD(c(1, 2), c(1L, 1L), c(1L, 1L), c(1, 1))))
	expect_error(KMQ(c(1, 2), c(1L, 1L), NULL, 1), "conf_level")
})

# Frozen golden fixture (also for the Python test suite): survival outputs recorded once, so this
# check runs without the survival package. Regenerate with fixtures/make_native_km_survdiff_golden.R.
test_that("the frozen golden fixture still matches", {
	skip_if_not_installed("jsonlite")
	path <- test_path("fixtures", "native_km_survdiff_golden.json")
	skip_if_not(file.exists(path), "golden fixture missing")
	fx <- jsonlite::fromJSON(path, simplifyVector = FALSE)
	# The fixture stores doubles as "%.17g" / "NA" / "Inf" strings (exact round trip).
	num <- function(x) if (is.null(x)) NA_real_ else suppressWarnings(as.numeric(as.character(x)))
	nn <- function(x) vapply(x, num, numeric(1))
	for (cs in fx$cases$km) {
		y <- nn(cs$y); dead <- as.integer(nn(cs$dead))
		wt <- if (length(nn(cs$weights))) nn(cs$weights) else NULL
		nv <- KMC(y, dead, wt)
		expect_lte(max_rel(nv$surv, nn(cs$surv)), 1e-12)
		if (is.null(wt)) {
			expect_lte(max_rel(nv$std_err, nn(cs$std_err)), 1e-12)
			q <- KMQ(y, dead, NULL, num(cs$conf_level))
			expect_identical(unname(q), c(num(cs$median), num(cs$lower), num(cs$upper)))
			expect_lte(max_rel(KMR(y, dead, NULL, num(cs$tau)), c(num(cs$rmean), num(cs$se_rmean))), 1e-12)
		}
	}
})
