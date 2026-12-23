# Untested-code audit, 2026-12-02: covers R/EDI/R/inference_all_abstract.R:348-349 (get_summary;
# region unt-653ce189bfd5).
# Reference: stats::print(summary(lm)) output for the identical lm call (via capture.output), and the
# normal-equations OLS estimate and SE of the treatment coefficient.
# Verified on commit 5cf7c37ab791 under pkgload::load_all(compile = FALSE): passed; executed 2 of 2
# target lines (4.9 s).
# Updated 2026-12-12 for v1.1.0-TODO-298 part 1: the returned table has two 95% Wald interval columns
# after the four summary(lm) columns (t quantile on the fit's residual df); it holds the treatment row. A custom class has no
# sandwich default, so DECISION-v1.1.0-TODO-294u leaves its printed summary (lm's own) unchanged.

library(testthat)
library(EDI)

test_that("get_summary prints the fitted model's own summary when a custom fit returns an lm object", {
	ext_env <- new.env(parent = globalenv())
	ext_env$R6Class <- R6::R6Class
	ext_env$InferenceCustomAsymp <- getFromNamespace("InferenceCustomAsymp", "EDI")
	evalq({
		AuditLmCustom <- R6Class(
			"AuditLmCustom",
			inherit = InferenceCustomAsymp,
			lock_objects = FALSE,
			public = list(
				fit = function(estimate_only = FALSE) {
					dat = self$get_analysis_data()
					m = stats::lm(y ~ w + x, data = dat)
					cs = summary(m)$coefficients
					list(estimate = unname(cs["w", 1L]), se = unname(cs["w", 2L]),
						df = m$df.residual, model = m)
				}
			)
		)
	}, envir = ext_env)

	set.seed(20261202L)
	n <- 20L
	w <- rep(c(0, 1), each = 10L)
	x <- rnorm(n)
	y <- 1 + 2 * w + 0.5 * x + rnorm(n)
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	inf <- ext_env$AuditLmCustom$new(des, verbose = FALSE)

	out <- utils::capture.output(tab <- inf$get_summary())

	# Reference 1: stats' own printed summary of the same lm call on the same data.
	dat <- inf$get_analysis_data()
	ref_fit <- stats::lm(y ~ w + x, data = dat)
	ref_out <- utils::capture.output(print(summary(ref_fit)))
	expect_identical(out, ref_out)

	# Reference 2: closed-form OLS for the treatment coefficient and its SE.
	X <- cbind(1, dat$w, dat$x)
	b <- solve(crossprod(X), crossprod(X, dat$y))
	res <- dat$y - X %*% b
	sigma2 <- sum(res^2) / (n - 3L)
	se_w <- sqrt(sigma2 * solve(crossprod(X))[2L, 2L])
	# Tolerance 1e-8: QR (lm) vs normal equations differ only by rounding.
	expect_equal(unname(tab["treatment", "Estimate"]), b[2L, 1L], tolerance = 1e-8)
	expect_equal(unname(tab["treatment", "Std. Error"]), se_w, tolerance = 1e-8)
	expect_identical(colnames(tab), c("Estimate", "Std. Error", "t value", "Pr(>|t|)", "95% lower", "95% upper"))
	expect_null(attr(tab, "se_header"))
	# Reference 3: the returned treatment row is lm's w row plus estimate -/+ qt(0.975, n - 3) * SE.
	ref_w <- summary(ref_fit)$coefficients["w", ]
	q <- stats::qt(0.975, n - 3L)
	expect_equal(unname(tab["treatment", 1:4]), unname(ref_w), tolerance = 1e-8)
	expect_equal(unname(tab["treatment", 5:6]), unname(ref_w[1] + c(-1, 1) * q * ref_w[2]), tolerance = 1e-8)
})
