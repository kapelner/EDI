library(testthat)
library(EDI)

# v1.2.0-TODO-282: EDI's native Turnbull NPMLE (survival_turnbull_npmle.h, edi_icfit()) against
# interval::icfit() at its defaults. Frozen reference outputs (fixtures/turnbull_interval_golden.rds,
# written by fixtures/turnbull_interval_golden_generate.R; package versions in attr "versions") let the
# comparison run without 'interval' installed; a live comparison runs on fresh fixtures when it is.
# Tolerances: support intervals exact; masses and the survival curve 1e-8 absolute (the port runs the
# same EM iterations and stopping rule, so differences are rounding only, not the EM tolerance 1e-6);
# the iteration count is identical.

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

# What EDI's helpers read off a fit: median and restricted mean of the pooled sample (the same
# arithmetic as turnbull_npmle_group_stat()), on a fit with icfit()'s intmap / pf fields.
turnbull_reference_stats = function(fit, tau) {
	ord = order(fit$intmap[1, ])
	L_k = fit$intmap[1, ord]; R_k = fit$intmap[2, ord]; pf = fit$pf[ord]
	surv_after = 1 - cumsum(pf)
	idx = which(surv_after <= 0.5 + sqrt(.Machine$double.eps))
	med = if (length(idx) && is.finite(R_k[idx[1L]])) (L_k[idx[1L]] + R_k[idx[1L]]) / 2 else NA_real_
	times = c(0, L_k); sv = c(1, surv_after); keep = times < tau
	times = c(times[keep], tau); sv = sv[keep]
	rm = sum(sv * diff(times))
	c(median = med, restricted_mean = rm)
}

compare_fit = function(nat, ref, info) {
	expect_identical(ncol(nat$intmap), ncol(ref$intmap), info = info)
	if (ncol(nat$intmap) != ncol(ref$intmap)) return(invisible())
	expect_identical(unname(nat$intmap), unname(ref$intmap), info = info)
	expect_lte(max(abs(nat$pf - ref$pf)), 1e-8)
	expect_lte(max(abs(cumsum(nat$pf) - cumsum(ref$pf))), 1e-8)
	expect_identical(as.integer(nat$numit), as.integer(ref$numit), info = info)
	expect_identical(nat$message, ref$message, info = info)
}

test_that("native Turnbull NPMLE reproduces every frozen interval::icfit() fit", {
	path = find_turnbull_fixture()
	skip_if(is.null(path), "turnbull_interval_golden.rds not found")
	G = readRDS(path)
	expect_gte(length(G), 16L)
	for (cs in G) compare_fit(E$edi_icfit(cs$L, cs$R), cs$icfit, info = cs$name)
})

test_that("median and restricted mean from the native NPMLE equal those from the frozen icfit() fits", {
	path = find_turnbull_fixture()
	skip_if(is.null(path), "turnbull_interval_golden.rds not found")
	for (cs in readRDS(path)) {
		tau = E$turnbull_arm_horizon(cs$L, cs$R)
		ref = turnbull_reference_stats(cs$icfit, tau)
		nat_med = E$turnbull_npmle_group_stat(cs$L, cs$R, "median")
		nat_rm = E$turnbull_npmle_group_stat(cs$L, cs$R, "restricted_mean", tau)
		# the median is a support-interval midpoint: identical whenever the crossing interval is
		if (is.na(ref[["median"]])) expect_true(is.na(nat_med), info = cs$name) else expect_identical(nat_med, ref[["median"]], info = cs$name)
		expect_equal(nat_rm, ref[["restricted_mean"]], tolerance = 1e-8, info = cs$name)
	}
})

test_that("unit weights give the unweighted fit exactly; zero weights drop rows; integer weights match replicated rows", {
	set.seed(9)
	n = 60; t = rexp(n); L = t * runif(n, 0.3, 1); R = ifelse(runif(n) < 0.2, Inf, t * runif(n, 1, 2))
	f0 = E$edi_icfit(L, R)
	f1 = E$edi_icfit(L, R, w = rep(1, n))
	expect_identical(f1$pf, f0$pf); expect_identical(f1$intmap, f0$intmap)
	w = rep(1, n); w[c(3, 10)] = 0
	expect_identical(E$edi_icfit(L, R, w = w)$pf, E$edi_icfit(L[-c(3, 10)], R[-c(3, 10)])$pf)
	w = rep(1, n); w[1:15] = 2
	fw = E$turnbull_npmle_cpp(L, R, w, 1e-12, 100000L)
	fr = E$turnbull_npmle_cpp(c(L, L[1:15]), c(R, R[1:15]), numeric(0), 1e-12, 100000L)
	expect_identical(fw$intmap, fr$intmap)
	expect_lte(max(abs(fw$pf - fr$pf)), 1e-7)
	expect_error(E$edi_icfit(c(1, 2), c(0.5, 3)), "R<L")
})

test_that("live: native Turnbull NPMLE matches interval::icfit() on fresh seeded fixtures", {
	skip_if_not_installed("interval")
	for (seed in 1:6) {
		set.seed(1000 + seed)
		n = c(20, 50, 120, 200, 35, 80)[seed]
		t = rexp(n, 0.5)
		type = sample(c("exact", "right", "interval", "left"), n, TRUE)
		if (seed %% 2 == 0) t = round(t, 1)
		L = ifelse(type == "exact", t, ifelse(type == "left", 0, t * 0.6))
		R = ifelse(type == "exact", t, ifelse(type == "right", Inf, t * 1.7 + 0.1))
		ref = suppressWarnings(interval::icfit(L, R))
		compare_fit(E$edi_icfit(L, R), list(intmap = unclass(ref$intmap)[1:2, , drop = FALSE], pf = as.numeric(ref$pf),
			numit = ref$numit, message = ref$message), info = paste("seed", seed))
	}
})
