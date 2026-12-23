library(testthat)
library(EDI)
# edi_wald(se = "class_default") pins the class's own Wald SE here: since hc_sandwich_standard_errors_all_classes.md TODO-10 the default
# edi_wald() is the ruled robust type (HC2 / CR2) on the tier-1 / tier-2 classes (DECISION-v1.1.0-TODO-294).

# inference_proportion_gcomp.R's dominant untested surface is the full
# (estimate_only = FALSE) sandwich-covariance/delta-method path: shared(),
# fit_fractional_logit_with_sandwich(), compute_standardized_effects_r() and the
# public compute_estimate/get_standard_error/compute_asymp_confidence_interval/
# compute_wald_two_sided_pval contracts built on them, plus the 8-strategy
# variance_fallback_methods cascade and the estimate_only harden=FALSE fast path.
# Existing coverage (test-proportion-gcomp-weighted-standardization-reference.R)
# only exercises the estimate_only = TRUE bootstrap-weights point-estimate path,
# which explicitly skips this covariance machinery.
# v1.1.0-TODO-299 (DECISION-v1.1.0-TODO-299ac): the Wald calls go through the verbs. The class declares
# "wald" again: edi_wald(se = "class_default") runs its HC0 delta-method sandwich (compute_wald_*()), and the native
# asymptotic test (edi_asymp(test = "native"), the "auto" default) runs compute_asymp_*(), as in 1.0.x.
pg_wald <- function(inf, verb, ...) edi_result_strip(inf[[paste0("compute_", verb)]](..., procedure = edi_wald(se = "class_default")))
pg_native <- function(inf, verb, ...) edi_result_strip(inf[[paste0("compute_", verb)]](..., procedure = edi_asymp(test = "native")))

prop_gcomp_asymp_fixture <- function(seed, ...) {
	withr::local_seed(seed, .local_envir = parent.frame())
	n <- 60L
	x <- rnorm(n)
	w <- rep(0:1, n / 2)
	y <- plogis(-0.3 + 0.7 * w + 0.5 * x + rnorm(n, sd = 0.3))
	des <- DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	list(inf = InferencePropGCompMeanDiff$new(des, model_formula = ~ x, verbose = FALSE, ...),
		X = cbind("(Intercept)" = 1, treatment = w, x = x), y = y, n = n)
}

# Same HC0 sandwich/delta-method formula as the analogous incidence g-comp
# reference (bread = (X'WX)^-1 with W = mu(1-mu), meat = X' diag((y-mu)^2) X;
# see gcomp_speedups.cpp's compute_gcomp_logistic_post_fit, shared by both the
# binary and fractional-logit exports) -- the formula does not depend on y
# being binary, only on the fitted mu.
prop_gcomp_hc0_sandwich_reference <- function(fixture) {
	fit <- glm.fit(fixture$X, fixture$y, family = quasibinomial())
	b <- fit$coefficients
	mu <- fitted(fit)
	bread <- solve(t(fixture$X) %*% diag(mu * (1 - mu)) %*% fixture$X)
	meat <- t(fixture$X) %*% diag((fixture$y - mu)^2) %*% fixture$X
	vcov <- bread %*% meat %*% bread
	X1 <- fixture$X; X1[, 2] <- 1
	X0 <- fixture$X; X0[, 2] <- 0
	mean1_i <- plogis(X1 %*% b); mean0_i <- plogis(X0 %*% b)
	mean1 <- mean(mean1_i); mean0 <- mean(mean0_i)
	grad1 <- as.numeric(crossprod(X1, mean1_i * (1 - mean1_i))) / fixture$n
	grad0 <- as.numeric(crossprod(X0, mean0_i * (1 - mean0_i))) / fixture$n
	grad_md <- grad1 - grad0
	se_md <- sqrt(as.numeric(t(grad_md) %*% vcov %*% grad_md))
	list(md = mean1 - mean0, se_md = se_md)
}

test_that("mean-difference sandwich estimate/SE/CI/p-value match an independent HC0-sandwich delta-method reference", {
	f <- prop_gcomp_asymp_fixture(99)
	ref <- prop_gcomp_hc0_sandwich_reference(f)
	est <- f$inf$compute_estimate(estimate_only = FALSE)
	se <- pg_wald(f$inf, "se")
	expect_equal(est, ref$md, tolerance = 1e-7)
	expect_equal(se, ref$se_md, tolerance = 1e-7)
	# The default SE is the sandwich Wald SE again (1.0.x), not the jackknife.
	expect_equal(edi_result_strip(f$inf$compute_se(procedure = edi_wald(se = "class_default"))), se)
	z <- qnorm(0.975)
	expect_equal(unname(pg_native(f$inf, "ci", alpha = 0.05)), ref$md + c(-1, 1) * z * ref$se_md, tolerance = 1e-6)
	expect_equal(pg_wald(f$inf, "pval", delta = 0), 2 * pnorm(-abs(ref$md / ref$se_md)), tolerance = 1e-7)
	# The native asymptotic p-value shares the same contract as the Wald p-value.
	expect_equal(pg_native(f$inf, "pval", delta = 0), pg_wald(f$inf, "pval", delta = 0))
	# A nonzero null shifts the Wald statistic accordingly.
	expect_equal(pg_wald(f$inf, "pval", delta = 0.1), 2 * pnorm(-abs((ref$md - 0.1) / ref$se_md)), tolerance = 1e-7)
	expect_equal(unname(pg_wald(f$inf, "ci", alpha = 0.05)), unname(pg_native(f$inf, "ci", alpha = 0.05)))
})

test_that("degenerate cached standard error leaves the asymptotic CI/p-value non-estimable rather than erroring", {
	f <- prop_gcomp_asymp_fixture(101)
	f$inf$compute_estimate(estimate_only = FALSE)
	priv <- f$inf$.__enclos_env__$private
	priv$cached_values$se_md <- 0
	expect_true(all(is.na(suppressWarnings(pg_native(f$inf, "ci", alpha = 0.05)))))
	priv$cached_values$se_md <- NA_real_
	expect_true(is.na(suppressWarnings(pg_wald(f$inf, "pval", delta = 0))))
})

test_that("prob_clip_eps and prob_clip_strong_eps are validated to [0, 0.5) at construction", {
	withr::local_seed(42)
	n <- 20L
	des <- DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$overwrite_all_subject_assignments(rep(0:1, n / 2))
	des$add_all_subject_responses(plogis(rnorm(n)))
	expect_error(InferencePropGCompMeanDiff$new(des, prob_clip_eps = 0.5000001), "not <= 0.5")
	# 0.5 clips every fitted probability to 0.5, so it is rejected.
	expect_error(InferencePropGCompMeanDiff$new(des, prob_clip_eps = 0.5, verbose = FALSE), "prob_clip_eps must be in")
	expect_error(InferencePropGCompMeanDiff$new(des, prob_clip_strong_eps = -0.1), "not >= 0")
	expect_silent(InferencePropGCompMeanDiff$new(des, prob_clip_strong_eps = 0.499, verbose = FALSE))
})

test_that("variance_fallback_methods is validated against the known strategy set at construction", {
	withr::local_seed(43)
	n <- 20L
	des <- DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$overwrite_all_subject_assignments(rep(0:1, n / 2))
	des$add_all_subject_responses(plogis(rnorm(n)))
	expect_error(InferencePropGCompMeanDiff$new(des, variance_fallback_methods = "not_a_real_method"), "not_a_real_method|subset")
	expect_silent(InferencePropGCompMeanDiff$new(des, variance_fallback_methods = "model_based", verbose = FALSE))
	expect_silent(InferencePropGCompMeanDiff$new(des, variance_fallback_methods = character(0), verbose = FALSE))
})

test_that("an empty variance cascade preserves the adjusted mean difference", {
	for (estimate_first in c(FALSE, TRUE)) {
		f <- prop_gcomp_asymp_fixture(99, variance_fallback_methods = character(0))
		inf <- f$inf
		ref <- prop_gcomp_hc0_sandwich_reference(f)
		if (estimate_first) expect_equal(inf$compute_estimate(estimate_only = TRUE), ref$md, tolerance = 1e-7)
		expect_warning(est <- inf$compute_estimate(), "variance_cascade_exhausted")
		expect_equal(est, ref$md, tolerance = 1e-7)
		expect_false(inf$is_nonestimable("estimate"))
		expect_true(inf$is_nonestimable("se"))
		expect_identical(inf$get_nonestimable_reason(), "variance_cascade_exhausted")
		expect_identical(inf$get_standard_error(), NA_real_)
		expect_true(is.na(suppressWarnings(pg_wald(inf, "se"))))
		expect_true(all(is.na(suppressWarnings(pg_native(inf, "ci")))))
		expect_true(is.na(suppressWarnings(pg_wald(inf, "pval", delta = 0))))
		expect_identical(inf$compute_estimate(), est)
	}
})

# DECISION-v1.0.6-TODO-371 (hc_sandwich_standard_errors_all_classes.md TODO-26): the model-based entries scale the
# Fisher-information covariance by the working fit's Pearson dispersion (quasi-binomial), as edi_wald(se = "classical").
test_that("model_based-only fallback matches an independent quasi-binomial (non-robust) delta-method reference", {
	f <- prop_gcomp_asymp_fixture(99, variance_fallback_methods = "model_based")
	f$inf$compute_estimate(estimate_only = FALSE)
	actual_se <- f$inf$get_standard_error()

	fit <- glm.fit(f$X, f$y, family = quasibinomial())
	b <- fit$coefficients
	mu <- fitted(fit)
	info <- t(f$X) %*% diag(mu * (1 - mu)) %*% f$X
	phi <- sum((f$y - mu)^2 / (mu * (1 - mu))) / (f$n - ncol(f$X))
	vcov_model <- phi * solve(info)
	X1 <- f$X; X1[, 2] <- 1
	X0 <- f$X; X0[, 2] <- 0
	mean1_i <- plogis(X1 %*% b); mean0_i <- plogis(X0 %*% b)
	grad1 <- as.numeric(crossprod(X1, mean1_i * (1 - mean1_i))) / f$n
	grad0 <- as.numeric(crossprod(X0, mean0_i * (1 - mean0_i))) / f$n
	grad_md <- grad1 - grad0
	expected_se <- sqrt(as.numeric(t(grad_md) %*% vcov_model %*% grad_md))

	expect_equal(actual_se, expected_se, tolerance = 1e-6)
	# The model-based (Fisher-information) SE differs from the robust sandwich SE
	# under the misspecified fractional-logit working model used to generate y.
	expect_false(isTRUE(all.equal(actual_se, prop_gcomp_hc0_sandwich_reference(f)$se_md, tolerance = 1e-6)))
})

test_that("estimate_only=TRUE with harden=FALSE uses the fast glm.fit-based path and matches the full estimate", {
	f <- prop_gcomp_asymp_fixture(2024, harden = FALSE)
	fast_est <- f$inf$compute_estimate(estimate_only = TRUE)
	ref <- prop_gcomp_hc0_sandwich_reference(f)
	expect_equal(fast_est, ref$md, tolerance = 1e-7)
	# se_md is explicitly left NA on this fast path.
	expect_true(is.na(f$inf$.__enclos_env__$private$cached_values$se_md))
})

# docs-claims audit, finding docs-claims-d55fb24f7 (inference_proportion_gcomp.R:85): the variance strategies
# are tried in order and the first finite, positive variance is used. A non-finite robust covariance makes
# robust and stabilized_robust fail, so model_based is next; a negative-definite robust covariance makes
# robust fail but stabilized_robust (PSD projection) succeed.
test_that("variance fallback cascade: an earlier strategy that fails hands over to the next one in order", {
	f <- prop_gcomp_asymp_fixture(99)
	p <- f$inf$.__enclos_env__$private
	fit <- glm.fit(f$X, f$y, family = quasibinomial())
	b <- fit$coefficients
	names(b) <- colnames(f$X)
	comps <- p$compute_standardized_effect_components(f$X, b, 2L)

	# the model-based entries need the post-fit's Pearson dispersion (DECISION-v1.0.6-TODO-371); without it they are skipped
	phi <- sum((f$y - fitted(fit))^2 / (fitted(fit) * (1 - fitted(fit)))) / (f$n - ncol(f$X))
	expect_identical(p$resolve_effect_variance(f$X, b, 2L, matrix(NA_real_, 3, 3), comps)$method, "failed")
	res_na <- p$resolve_effect_variance(f$X, b, 2L, matrix(NA_real_, 3, 3), comps, dispersion = phi)
	expect_identical(res_na$method, "model_based")
	mu <- pmin(1 - 1e-6, pmax(1e-6, fitted(fit)))
	X1 <- f$X; X1[, 2] <- 1
	X0 <- f$X; X0[, 2] <- 0
	m1 <- plogis(X1 %*% b); m0 <- plogis(X0 %*% b)
	grad <- as.numeric(crossprod(X1, m1 * (1 - m1))) / f$n - as.numeric(crossprod(X0, m0 * (1 - m0))) / f$n
	expect_equal(res_na$var_md, phi * as.numeric(t(grad) %*% solve(crossprod(f$X, f$X * mu * (1 - mu))) %*% grad), tolerance = 1e-6)

	res_neg <- p$resolve_effect_variance(f$X, b, 2L, -diag(3), comps)
	expect_identical(res_neg$method, "stabilized_robust")

	# Restricting the list skips earlier strategies: with stabilized_robust removed, model_based is used.
	f2 <- prop_gcomp_asymp_fixture(99, variance_fallback_methods = c("robust", "model_based"))
	p2 <- f2$inf$.__enclos_env__$private
	expect_identical(p2$resolve_effect_variance(f$X, b, 2L, -diag(3), comps, dispersion = phi)$method, "model_based")
})
