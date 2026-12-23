library(testthat)
library(EDI)

# v1.0.5 TODO-31 (bug_fix_plans/v1_0_5/clmm_sigma_collapse_false_convergence.md TODO-1, E2; owner
# decision G6 #45 (i)/(ii)(a), 2026-10-22). ordinal::clmm fits the log-log model when asked for
# link = "cloglog" and the cloglog model when asked for "loglog" (ordinal 2026.7.26; clm is
# correct). v1.1.0-TODO-321 removed EDI's runtime probe of this (EDI no longer calls ordinal); the
# golden tests use the constant mapping edi_test_clmm_link_name() (helper-ordinal-clmm-link-names.R).
# This file pins (1) that mapping against an independent stats::integrate() true-cloglog oracle and
# (2) that EDI's native cloglog CLMM equals ordinal::clmm under the mapped name and is a better
# true-cloglog fit than clmm's mislabelled "cloglog" fit.

skip_if_not_installed("ordinal")

F_cloglog <- function(z) -expm1(-exp(z))

# True-cloglog integrated NLL: groups g, thresholds th, linear predictor eta, sigma sig.
cloglog_oracle_nll <- function(y, eta, g, th, sig) {
	up <- c(th, Inf)[y]; lo <- c(-Inf, th)[y]
	tot <- 0
	for (gg in unique(g)) {
		ii <- which(g == gg)
		f <- function(bb) vapply(bb, function(b1) prod(
			F_cloglog(up[ii] - eta[ii] - b1) - F_cloglog(lo[ii] - eta[ii] - b1)), numeric(1L)) * dnorm(bb, 0, sig)
		tot <- tot + log(integrate(f, -10 * sig, 10 * sig, rel.tol = 1e-10)$value)
	}
	-tot
}

test_that("the mapped clmm name fits the true cloglog model (independent integrate() oracle); the other name does not", {
	# Deterministic, RNG-free fixture (the old EDI probe's): normal-quantile random intercepts.
	G <- 40L; m <- 5L; n <- G * m
	g <- rep(seq_len(G), each = m)
	b_g <- 1.5 * stats::qnorm((seq_len(G) - 0.5) / G)[order((seq_len(G) * 0.6180339887498949) %% 1)]
	w <- rep(c(0, 1, 0, 1, 0), G)
	x <- sin(seq_len(n) * 1.3)
	u <- (seq_len(n) * 0.7548776662466927 + 0.1) %% 1
	eta <- 0.6 * w + 0.4 * x + b_g[g]
	y <- 1L + rowSums(u > vapply(c(-1, 0, 1), function(t) F_cloglog(t - eta), numeric(n)))
	d <- data.frame(y = ordered(y), w = w, x = x, g = factor(g))
	for (nm in c("cloglog", "loglog")) {
		fit <- suppressWarnings(ordinal::clmm(y ~ w + x + (1 | g), data = d, link = nm, nAGQ = 10L))
		cf <- coef(fit)
		oracle <- cloglog_oracle_nll(y, drop(cbind(w, x) %*% unname(cf[c("w", "x")])), g, unname(cf[1:3]),
			fit$ST[[1L]][1L])
		gap <- abs(oracle + as.numeric(logLik(fit)))
		if (nm == edi_test_clmm_link_name("cloglog")) expect_lt(gap, 1e-3) else expect_gt(gap, 1)
	}
	for (lk in c("logit", "probit", "cauchit")) expect_identical(edi_test_clmm_link_name(lk), lk)
})

test_that("EDI's cloglog CLMM equals ordinal::clmm under the mapped name and beats clmm's mislabelled fit", {
	set.seed(1)
	G <- 400L; n <- 2L * G; g <- rep(seq_len(G), each = 2L)
	w <- rbinom(n, 1, 0.5); b <- rnorm(G, 0, 1.2)[g]
	eta <- 0.6 * w + b; th <- c(-1, 0, 1); u <- runif(n)
	y <- 1L + rowSums(u > sapply(th, function(t) F_cloglog(t - eta)))
	d <- data.frame(y = factor(y, ordered = TRUE), w = w, g = factor(g))
	k <- EDI:::fast_ordinal_clmm_cpp(X = cbind(w = w), y = as.integer(y), group_id = as.integer(g),
		K = 4L, j_T = 0L, link = "cloglog", estimate_only = TRUE, eps_g = 1e-12)
	expect_true(isTRUE(k$converged))
	ref <- suppressWarnings(ordinal::clmm(y ~ w + (1 | g), data = d,
		link = edi_test_clmm_link_name("cloglog"), nAGQ = 10))
	expect_equal(k$b[1L], unname(coef(ref)["w"]), tolerance = 2e-3, scale = 1)
	expect_equal(k$log_sigma, log(ref$ST[[1L]][1L]), tolerance = 2e-2, scale = 1)
	expect_lt(abs(k$neg_loglik + as.numeric(logLik(ref))), 1e-2)
	# Independent oracle: true-cloglog NLL at EDI's fit vs at clmm's "cloglog"-named fit.
	wrong <- suppressWarnings(ordinal::clmm(y ~ w + (1 | g), data = d,
		link = setdiff(c("cloglog", "loglog"), edi_test_clmm_link_name("cloglog")), nAGQ = 10))
	th_edi <- cumsum(c(k$alpha[1L], exp(k$alpha[-1L])))
	nll_edi <- cloglog_oracle_nll(y, k$b[1L] * w, g, th_edi, exp(k$log_sigma))
	nll_wrong <- cloglog_oracle_nll(y, unname(coef(wrong)["w"]) * w, g,
		unname(coef(wrong)[1:3]), wrong$ST[[1L]][1L])
	expect_lt(nll_edi, nll_wrong)
	expect_lt(abs(nll_edi - k$neg_loglik), 1e-2)                  # 20-node GH vs exact integration
})
