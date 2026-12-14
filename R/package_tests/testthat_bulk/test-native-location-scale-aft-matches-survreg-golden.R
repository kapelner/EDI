library(testthat)
library(EDI)

# EDI's native exact/right-censored location-scale AFT kernel, fast_location_scale_aft_regression_cpp()
# (fast_weibull_regression.cpp; dist = "weibull", "lognormal", "loglogistic"), against
# survival::survreg(dist = ...), and the KK21 / KK21stepwise survival covariate weights it now
# computes against the survreg-based weights they replaced.
#
# Frozen references: fixtures/aft_survreg_golden.rds (generator: fixtures/aft_survreg_golden_generate.R,
# which records survival's version). 45 seeded cases: n 10..1000, censoring 0 / ~30% / ~80%, ties in
# every third case, 1-3 covariates. survreg was run at rel.tolerance = 1e-12, maxiter = 200.
# Tolerances, where both fits converged: coefficients and log(scale) 1e-6 absolute, loglik 1e-8
# absolute, vcov 1e-5 relative to max(1, |entry|) (vcov inherits the optimum's error times the
# third derivative of the log-likelihood, so it is limited by how tightly survreg's own Newton
# stops, not by the native kernel). KK21 weights: 1e-5 relative. Cases with too few events to
# identify the fit (n = 10, ~80% censoring) compare loglik only (fits) or are skipped (weights).
# A live survreg comparison on fresh fixtures runs too when survival is installed.

edi_has_native_aft = function() exists("fast_location_scale_aft_regression_cpp", envir = asNamespace("EDI"))
skip_if_not(edi_has_native_aft(), "EDI build predates fast_location_scale_aft_regression_cpp (needs a rebuild)")
E = asNamespace("EDI")
aft = get("fast_location_scale_aft_regression_cpp", envir = E)

find_aft_fixture = function() {
	for (p in c(file.path("fixtures", "aft_survreg_golden.rds"),
			file.path("R", "package_tests", "testthat_bulk", "fixtures", "aft_survreg_golden.rds"),
			file.path("..", "testthat_bulk", "fixtures", "aft_survreg_golden.rds"))) {
		if (file.exists(p)) return(p)
	}
	NULL
}

compare_fit = function(nat, ref, info) {
	expect_true(isTRUE(nat$converged), info = info)
	expect_lte(max(abs(nat$params - ref$params)), 1e-6)
	expect_lte(abs(nat$loglik - ref$loglik), 1e-8)
	expect_lte(max(abs(nat$vcov - ref$vcov) / pmax(1, abs(ref$vcov))), 1e-5)
}

test_that("native Weibull / lognormal / log-logistic AFT fits reproduce every frozen converged survreg fit", {
	path = find_aft_fixture()
	skip_if(is.null(path), "aft_survreg_golden.rds not found")
	gold = readRDS(path)
	n_compared = 0L
	for (k in seq_along(gold$cases)) {
		cs = gold$cases[[k]]
		for (dist in names(cs$survreg)) {
			ref = cs$survreg[[dist]]
			if (!isTRUE(ref$ok)) next
			# Too few events to identify the fit (n = 10 at ~80% censoring): the likelihood has a flat ridge, so
			# survreg and the native fit stop at different points with equal loglik (checked to 1e-8 below).
			if (sum(cs$dead) <= ncol(cs$X) + 1L) {
				expect_lte(abs(aft(cbind(1, cs$X), cs$y, cs$dead, dist = dist)$loglik - ref$loglik), 1e-8)
				next
			}
			nat = aft(cbind(1, cs$X), cs$y, cs$dead, dist = dist)
			compare_fit(nat, ref, info = sprintf("case %d (n = %d, p = %d, censoring %.1f), %s", k, cs$n, cs$p, cs$target_censoring, dist))
			n_compared = n_compared + 1L
		}
	}
	expect_gte(n_compared, 115L)
})

test_that("KK21 and KK21stepwise survival weights reproduce the frozen survreg-based weights", {
	path = find_aft_fixture()
	skip_if(is.null(path), "aft_survreg_golden.rds not found")
	gold = readRDS(path)
	kk = EDI:::DesignSeqOneByOneKK21$new(n = 6L, response_type = "survival")$.__enclos_env__$private
	sw = EDI:::DesignSeqOneByOneKK21stepwise$new(n = 6L, response_type = "survival")$.__enclos_env__$private
	for (k in seq_along(gold$cases)) {
		cs = gold$cases[[k]]
		# n = 10 with 2 events: the weight fits are not identified (the old survreg fits there stopped at
		# arbitrary points of a flat likelihood), so the weights are not comparable.
		if (sum(cs$dead) <= cs$p + 2L) next
		for (j in seq_len(cs$p)) {
			old = cs$kk21_old_weights[j]
			if (is.na(old)) next  # the old code fell back to OLS on log(y), unchanged
			expect_equal(kk$compute_weight_KK21_survival(cs$X, cs$y, cs$dead, j), old, tolerance = 1e-5,
				info = sprintf("KK21 case %d covariate %d", k, j))
		}
		expect_equal(as.numeric(sw$compute_weights_KK21stepwise_survival(cs$X, cs$y, cs$w, cs$dead)), cs$kk21_stepwise_old_weights,
			tolerance = 1e-5, info = sprintf("KK21stepwise case %d", k))
	}
})

test_that("native AFT fits match a live survreg on fresh fixtures", {
	skip_if_not_installed("survival")
	ctrl = survival::survreg.control(maxiter = 200, rel.tolerance = 1e-12)
	for (s in 1:6) {
		set.seed(s)
		n = c(15L, 40L, 120L, 300L, 800L, 50L)[s]
		x1 = rnorm(n); x2 = rbinom(n, 1, 0.4)
		t_ev = exp(1 + 0.3 * x1 - 0.5 * x2 + 0.6 * log(rexp(n)))
		ct = rexp(n, c(0.01, 0.2, 0.5, 0.1, 0.3, 0.05)[s])
		y = pmin(t_ev, ct); dead = as.numeric(t_ev <= ct)
		for (dist in c("weibull", "lognormal", "loglogistic")) {
			r = survival::survreg(survival::Surv(y, dead) ~ x1 + x2, dist = dist, control = ctrl)
			skip_if(r$iter >= ctrl$maxiter)
			ref = list(params = unname(c(r$coefficients, log(r$scale))), vcov = unname(r$var), loglik = r$loglik[2])
			compare_fit(aft(cbind(1, x1, x2), y, dead, dist = dist), ref, info = paste(s, dist))
		}
	}
})

test_that("native AFT kernel input contracts", {
	expect_error(aft(cbind(1, 1:3), c(1, 2, 3), c(1, 1, 1), dist = "exponential"), "dist must be one of")
	expect_error(aft(cbind(1, 1:3), c(1, -2, 3), c(1, 1, 1), dist = "weibull"), "positive")
	expect_error(aft(cbind(1, 1:3), c(1, 2), c(1, 1, 1), dist = "weibull"), "one entry per row")
})
