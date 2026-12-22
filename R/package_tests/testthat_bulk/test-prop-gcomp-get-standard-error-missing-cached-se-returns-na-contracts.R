# Untested-code audit, 2026-12-22: covers R/EDI/R/inference_proportion_gcomp.R:201-201
# (get_standard_error; region unt-0aadce9bf42c).
# Reference: A plain-R HC0 sandwich delta-method SE from stats::glm.fit(quasibinomial) for the normal
# path (tolerance 1e-6 because both sides are iterative fits). For the guard, the documented
# contract: get_standard_error() returns NA_real_ when the SE is unavailable.
# Verified on commit 95196c7b25d0 under pkgload::load_all(compile = FALSE): passed; executed 1 of 1
# target lines (5.8 s).

library(testthat)
library(EDI)

test_that("prop g-comp get_standard_error returns NA_real_ when the cached SE is missing or empty, and the HC0 delta-method SE otherwise", {
	set.seed(20261222)
	n <- 60L
	x <- rnorm(n)
	w <- rep(0:1, n / 2)
	y <- plogis(-0.2 + 0.6 * w + 0.4 * x + rnorm(n, sd = 0.3))
	des <- DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	inf <- InferencePropGCompMeanDiff$new(des, model_formula = ~ x, verbose = FALSE)

	# Independent reference: HC0 sandwich of the quasi-binomial working fit, through the
	# delta-method gradient of the standardized mean difference (plain R, stats::glm.fit).
	X <- cbind("(Intercept)" = 1, treatment = w, x = x)
	fit <- glm.fit(X, y, family = quasibinomial())
	b <- fit$coefficients
	mu <- fitted(fit)
	bread <- solve(crossprod(X, X * (mu * (1 - mu))))
	meat <- crossprod(X * (y - mu))
	vc <- bread %*% meat %*% bread
	X1 <- X; X1[, 2] <- 1
	X0 <- X; X0[, 2] <- 0
	m1 <- plogis(as.numeric(X1 %*% b)); m0 <- plogis(as.numeric(X0 %*% b))
	g <- as.numeric(crossprod(X1, m1 * (1 - m1))) / n - as.numeric(crossprod(X0, m0 * (1 - m0))) / n
	ref_se <- sqrt(as.numeric(t(g) %*% vc %*% g))

	# Iterative IRLS fits on both sides: 1e-6 relative tolerance.
	expect_equal(inf$get_standard_error(), ref_se, tolerance = 1e-6)

	priv <- inf$.__enclos_env__$private
	expect_false(is.null(priv$cached_values$summary_table))
	# Guard: a missing cached SE (summary_table still cached, so shared() does not refit) is NA_real_.
	priv$cached_values$se_md <- NULL
	expect_null(priv$cached_values$se_md)
	expect_identical(inf$get_standard_error(), NA_real_)
	# Guard: an empty cached SE is NA_real_ as well.
	priv$cached_values$se_md <- numeric(0)
	expect_identical(inf$get_standard_error(), NA_real_)
})
