library(testthat)
library(EDI)

# v1.2.0-TODO-282: EDI's native interval-censored two-sample score test (edi_ictest(),
# survival_turnbull_npmle.h) against interval::ictest(L, R, group, scores) at its defaults, for
# scores = "logrank1" (Sun's scores; InferenceSurvivalLogRank) and "wmw" (InferenceSurvivalGehanWilcox).
# ictest()'s default method is methodRuleIC1: the exact network-algorithm permutation p-value when
# n <= 20 (no statistic reported), otherwise the permutational central limit theorem ("pclt") Z.
# Frozen outputs: fixtures/turnbull_interval_golden.rds (see the generator for versions).
# Tolerances (internal engine "interval_compat", which reproduces ictest()'s pooled NPMLE): scores,
# estimate, Z and pclt p-values 1e-8 absolute; exact p-values identical. The default engine "emicm"
# (DECISION-v1.2.0-TODO-282c) feeds the scores from the true NPMLE instead; its p-values may move by
# the scores' sensitivity to the masses where icfit() stopped short of the optimum.

skip_if_no_turnbull_native()
E = asNamespace("EDI")

find_turnbull_fixture = function() {
	for (p in c(file.path("fixtures", "turnbull_interval_golden.rds"),
			file.path("R", "package_tests", "testthat_bulk", "fixtures", "turnbull_interval_golden.rds"),
			file.path("..", "testthat_bulk", "fixtures", "turnbull_interval_golden.rds"))) {
		if (file.exists(p)) return(p)
	}
	NULL
}

compare_test = function(nat, ref, info) {
	expect_identical(nat$algorithm, ref$algorithm, info = info)
	expect_identical(names(nat$U), names(ref$U), info = info)
	expect_lte(max(abs(nat$U - unname(ref$U))), 1e-8)
	expect_lte(max(abs(nat$scores - ref$scores)), 1e-8)
	if (is.na(ref$estimate)) expect_null(nat$estimate) else expect_equal(nat$estimate, ref$estimate, tolerance = 1e-8, info = info)
	if (is.na(ref$statistic)) expect_null(nat$statistic) else expect_equal(nat$statistic, ref$statistic, tolerance = 1e-8, info = info)
	if (identical(ref$algorithm, "exact.network")) expect_identical(nat$p.value, ref$p.value, info = info)
	else expect_equal(nat$p.value, ref$p.value, tolerance = 1e-8, info = info)
}

test_that("native score test reproduces every frozen interval::ictest() result (logrank1 and wmw)", {
	path = find_turnbull_fixture()
	skip_if(is.null(path), "turnbull_interval_golden.rds not found")
	G = readRDS(path)
	n_exact = 0L
	for (cs in G) for (sc in c("logrank1", "wmw")) {
		ref = cs$ictest[[sc]]
		n_exact = n_exact + identical(ref$algorithm, "exact.network")
		compare_test(E$edi_ictest(cs$L, cs$R, cs$g, scores = sc, engine = "interval_compat"), ref, info = paste(cs$name, sc))
	}
	expect_gte(n_exact, 6L)  # the n <= 20 cases exercise the exact network p-value
})

test_that("group order follows first appearance, and the treatment-minus-control sign undoes it", {
	path = find_turnbull_fixture()
	skip_if(is.null(path), "turnbull_interval_golden.rds not found")
	cs = readRDS(path)[[which(vapply(readRDS(path), `[[`, "", "name") == "mixed_n50")]]
	o = order(cs$g)            # control rows first
	a = E$edi_ictest(cs$L[o], cs$R[o], cs$g[o], "logrank1")
	b = E$edi_ictest(cs$L[rev(o)], cs$R[rev(o)], cs$g[rev(o)], "logrank1")
	expect_identical(names(a$U), c("0", "1")); expect_identical(names(b$U), c("1", "0"))
	sa = E$ictest_treatment_minus_control_sign(a); sb = E$ictest_treatment_minus_control_sign(b)
	expect_identical(c(sa, sb), c(-1, 1))
	# row order only perturbs the (EMICM, Kuhn-Tucker gap 1e-10) NPMLE at rounding level
	expect_equal(sa * a$estimate, sb * b$estimate, tolerance = 1e-8)
	expect_equal(sa * a$statistic, sb * b$statistic, tolerance = 1e-8)
	expect_equal(a$p.value, b$p.value, tolerance = 1e-8)
})

test_that("live: native score test matches interval::ictest() on fresh seeded fixtures", {
	skip_if_not_installed("interval")
	for (seed in 1:6) {
		set.seed(2000 + seed)
		n = c(14, 20, 21, 60, 150, 40)[seed]
		t = rexp(n, 0.4); g = rbinom(n, 1, c(0.5, 0.3)[1 + seed %% 2]); g[1:2] = c(1L, 0L)
		if (seed %% 2 == 1) t = round(t * 2) / 2
		type = sample(c("exact", "right", "interval", "left"), n, TRUE)
		L = ifelse(type == "exact", t, ifelse(type == "left", 0, t * 0.5))
		R = ifelse(type == "exact", t, ifelse(type == "right", Inf, t * 1.5 + 0.5))
		for (sc in c("logrank1", "wmw")) {
			r = suppressWarnings(interval::ictest(L, R, g, scores = sc))
			ref = list(estimate = if (is.null(r$estimate)) NA_real_ else unname(as.numeric(r$estimate)),
				statistic = if (is.null(r$statistic)) NA_real_ else unname(as.numeric(r$statistic)),
				p.value = as.numeric(r$p.value), U = r$U, scores = as.numeric(r$scores), algorithm = r$algorithm)
			compare_test(E$edi_ictest(L, R, g, scores = sc, engine = "interval_compat"), ref, info = paste("seed", seed, sc))
		}
	}
})

test_that("default EMICM engine: asymptotic p-values move from ictest()'s by no more than the masses do; exact p-values stay valid", {
	path = find_turnbull_fixture()
	skip_if(is.null(path), "turnbull_interval_golden.rds not found")
	cdf_gap = function(a, b) {
		grid = sort(unique(c(a$intmap, b$intmap))); grid = grid[is.finite(grid)]
		cdf = function(f) vapply(grid, function(x) sum(f$pf[f$intmap[2, ] <= x]), 0)
		max(abs(cdf(a) - cdf(b)))
	}
	for (cs in readRDS(path)) {
		dF = cdf_gap(E$edi_icfit(cs$L, cs$R), E$edi_icfit(cs$L, cs$R, engine = "interval_compat"))
		for (sc in c("logrank1", "wmw")) {
			em = E$edi_ictest(cs$L, cs$R, cs$g, scores = sc)
			ref = cs$ictest[[sc]]
			expect_identical(em$algorithm, ref$algorithm)
			expect_true(em$p.value >= 0 && em$p.value <= 1, info = paste(cs$name, sc))
			if (identical(ref$algorithm, "pclt")) expect_lte(abs(em$p.value - ref$p.value), max(1e-8, 10 * dF))
		}
	}
})
