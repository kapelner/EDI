# Generates fixtures/turnbull_interval_golden.rds: interval::icfit() and interval::ictest()
# reference outputs on seeded interval-censored fixtures, frozen so the native golden tests
# (test-native-turnbull-npmle-icfit-golden.R,
# test-native-interval-censored-score-test-ictest-golden.R) run without 'interval' installed.
# v1.2.0-TODO-282. Run from R/package_tests/testthat_bulk with interval installed:
#   Rscript fixtures/turnbull_interval_golden_generate.R
turnbull_golden_cases = function() {
	mk = function(name, n, kind, seed, p_treat = 0.5) {
		set.seed(seed)
		t = rexp(n, 0.3)
		g = rbinom(n, 1, p_treat)
		if (length(unique(g)) < 2L) g[1:2] = c(0L, 1L)
		if (kind == "current_status") {
			C = runif(n, 0, 6)
			L = ifelse(t <= C, 0, C); R = ifelse(t <= C, C, Inf)
		} else if (kind == "mixed") {
			# exact, right-, interval- and left-censored rows
			type = sample(c("exact", "right", "interval", "left"), n, TRUE, prob = c(0.3, 0.2, 0.35, 0.15))
			a = runif(n, 0.3, 1); b = runif(n, 1, 2.5)
			L = ifelse(type == "exact", t, ifelse(type == "left", 0, t * a))
			R = ifelse(type == "exact", t, ifelse(type == "right", Inf, t * b))
		} else if (kind == "ties") {
			# visit grid: many shared endpoints, exact times on the grid too
			type = sample(c("exact", "right", "interval", "left"), n, TRUE, prob = c(0.2, 0.25, 0.4, 0.15))
			gr = function(x) round(x * 2) / 2
			L = ifelse(type == "exact", gr(t), ifelse(type == "left", 0, gr(t * runif(n, 0.3, 1))))
			R = ifelse(type == "exact", L, ifelse(type == "right", Inf, pmax(gr(t * runif(n, 1, 2.5)), L + 0.5)))
		} else if (kind == "heavy_right") {
			# mostly right-censored (Inf right endpoints), a few interval rows
			type = sample(c("right", "interval", "exact"), n, TRUE, prob = c(0.7, 0.2, 0.1))
			L = ifelse(type == "exact", t, t * runif(n, 0.2, 0.9))
			R = ifelse(type == "exact", t, ifelse(type == "right", Inf, t * runif(n, 1.1, 2)))
		} else if (kind == "single_support") {
			# every interval contains [1, 2]: one Turnbull interval, all scores 0
			L = runif(n, 0, 1); R = ifelse(runif(n) < 0.5, Inf, runif(n, 2, 4))
		} else stop("unknown kind")
		list(name = name, L = as.numeric(L), R = as.numeric(R), g = as.integer(g))
	}
	list(
		mk("cs_n20", 20, "current_status", 101),
		mk("mixed_n20", 20, "mixed", 102),
		mk("ties_n12", 12, "ties", 103),
		mk("ties_n20_unbal", 20, "ties", 104, p_treat = 0.3),
		mk("cs_n50", 50, "current_status", 105),
		mk("mixed_n50", 50, "mixed", 106),
		mk("ties_n50", 50, "ties", 107),
		mk("right_n50", 50, "heavy_right", 108),
		mk("mixed_n50_unbal", 50, "mixed", 109, p_treat = 0.2),
		mk("cs_n200", 200, "current_status", 110),
		mk("mixed_n200", 200, "mixed", 111),
		mk("ties_n200_unbal", 200, "ties", 112, p_treat = 0.25),
		mk("right_n200", 200, "heavy_right", 113),
		mk("mixed_n1000", 1000, "mixed", 114),
		mk("ties_n1000_unbal", 1000, "ties", 115, p_treat = 0.3),
		mk("single_n30", 30, "single_support", 116)
	)
}

if (sys.nframe() == 0L) {
	suppressPackageStartupMessages(library(interval))
	cases = turnbull_golden_cases()
	out = lapply(cases, function(cs) {
		fit = interval::icfit(cs$L, cs$R)
		tests = lapply(c(logrank1 = "logrank1", wmw = "wmw"), function(sc) {
			r = suppressWarnings(interval::ictest(cs$L, cs$R, cs$g, scores = sc))
			list(estimate = if (is.null(r$estimate)) NA_real_ else unname(as.numeric(r$estimate)),
				statistic = if (is.null(r$statistic)) NA_real_ else unname(as.numeric(r$statistic)),
				p.value = as.numeric(r$p.value), U = r$U, scores = as.numeric(r$scores),
				algorithm = r$algorithm)
		})
		c(cs, list(icfit = list(intmap = unclass(fit$intmap)[1:2, , drop = FALSE], pf = as.numeric(fit$pf),
			numit = fit$numit, message = fit$message), ictest = tests))
	})
	attr(out, "versions") = c(interval = as.character(packageVersion("interval")),
		perm = as.character(packageVersion("perm")), Icens = as.character(packageVersion("Icens")),
		R = R.version.string, generated = format(Sys.Date()))
	saveRDS(out, file.path("fixtures", "turnbull_interval_golden.rds"), version = 2)
	cat("wrote", length(out), "cases\n")
}
