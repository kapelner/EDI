library(testthat)
library(EDI)

# InferenceNonParamBootstrap's private compute_bootstrap_confidence_interval() (inference_all_
# abstract_non_param_boot.R) checks, after computing the bootstrap CI, whether both bounds came out
# identical (`if (isTRUE(all(ci[1:2] == ci[1L])))`) -- a degenerate interval, which happens when the
# bootstrap replicate distribution has zero variance. Under harden = TRUE (the default for most
# concrete classes) this is caught and converted to `missing_bootstrap_ci(alpha,
# "bootstrap_degenerate_confidence_interval", stage = "se")` (caching a nonestimable SE, not
# estimate, and returning c(NA, NA)); under harden = FALSE it instead raises `stop("Degenerate
# bootstrap confidence interval")` directly. A codebase-wide grep confirms neither the harden = TRUE
# reason string nor the harden = FALSE raw error message had any test reference anywhere (distinct
# from the file's already-tested sibling guards for too-few-finite-estimates, extreme estimates, and
# NA bounds). Reached by unlockBinding-replacing the public approximate_bootstrap_distribution_
# beta_hat_T() with a stub returning a constant vector (zero variance by construction), on
# InferenceAllSimpleAverageDiff (a simple, non-hardening-required class), independent of the real
# bootstrap-resampling machinery (already tested elsewhere).

fx <- function(seed = 1L, n = 30L) {
	set.seed(seed)
	des <- DesignFixediBCRD$new(n = n, response_type = "continuous", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	y <- rnorm(n) + 0.5 * w + 0.3 * X$x1
	des$add_all_subject_responses(y)
	des
}

test_that("harden = TRUE: a degenerate (zero-variance) bootstrap distribution caches the documented nonestimable SE reason and returns c(NA, NA)", {
	inf <- InferenceAllSimpleAverageDiff$new(fx(1L), verbose = FALSE)
	edi_test_removed_method(inf, "approximate_bootstrap_distribution_beta_hat_T") <- function(B, show_progress = TRUE) rep(0.5, B)

	ci <- inf$compute_ci(procedure = edi_bootstrap(type = "percentile", B = 50L), control = edi_control(show_progress = FALSE))
	expect_true(all(is.na(ci)))
	expect_false(inf$is_nonestimable("any"))  # TODO-116: procedure failure keeps the Wald state
	expect_identical(unname(unlist(attr(ci, "diagnostics")$procedure_failure_reason)), "bootstrap_degenerate_confidence_interval")
})

test_that("harden = FALSE: the same degenerate bootstrap distribution raises the raw error instead", {
	inf <- InferenceAllSimpleAverageDiff$new(fx(2L), verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	unlockBinding("harden", priv)
	priv$harden <- FALSE
	edi_test_removed_method(inf, "approximate_bootstrap_distribution_beta_hat_T") <- function(B, show_progress = TRUE) rep(0.5, B)

	expect_error(
		inf$compute_ci(procedure = edi_bootstrap(type = "percentile", B = 50L), control = edi_control(show_progress = FALSE)),
		"Degenerate bootstrap confidence interval"
	)
})

test_that("a genuinely varying bootstrap distribution does not trigger the guard", {
	inf <- InferenceAllSimpleAverageDiff$new(fx(3L), verbose = FALSE)
	ci <- inf$compute_ci(procedure = edi_bootstrap(type = "percentile", B = 100L), control = edi_control(show_progress = FALSE))
	expect_true(all(is.finite(ci)))
	expect_false(isTRUE(identical(inf$get_nonestimable_reason(), "bootstrap_degenerate_confidence_interval")))
})

test_that("Bayesian bootstrap refuses intervals whose endpoints collapse", {
	for (type in c("percentile", "basic", "wald")) {
		inf <- InferenceAllSimpleAverageDiff$new(fx(), verbose = FALSE)
		# A constant draw distribution has identical quantiles. For Wald, a
		# positive but sub-ULP SE makes both endpoints round to the estimate.
		edi_test_removed_method(inf, "approximate_bayesian_bootstrap_distribution_beta_hat_T") <-
			if (type == "wald") function(B, ...) rep(c(-1e-30, 1e-30), length.out = B) else function(B, ...) rep(0.5, B)
		expect_warning(ci <- inf$compute_ci(
			procedure = edi_bootstrap(weights = "bayesian", type = type, B = 20L),
			control = edi_control(show_progress = FALSE)
		), class = "edi_procedure_na_warning")
		expect_true(all(is.na(ci)))
		expect_identical(unname(unlist(attr(ci, "diagnostics")$procedure_failure_reason)),
			"bayesian_bootstrap_degenerate_confidence_interval")
		expect_false(inf$is_nonestimable("any"))
	}
})

test_that("a varying Bayesian bootstrap distribution keeps its ordinary percentile interval", {
	inf <- InferenceAllSimpleAverageDiff$new(fx(), verbose = FALSE)
	draws <- seq(0.25, 0.75, length.out = 20L)
	edi_test_removed_method(inf, "approximate_bayesian_bootstrap_distribution_beta_hat_T") <- function(...) draws
	ci <- inf$compute_ci(procedure = edi_bootstrap(weights = "bayesian", B = length(draws)),
		control = edi_control(show_progress = FALSE))
	expect_equal(as.numeric(ci), as.numeric(stats::quantile(draws, c(0.025, 0.975), type = 8)), tolerance = 1e-12)
})

# v1.0.7-TODO-186: the collapsed intervals of a separated conditional Poisson model had widths of 2e-8 to 8e-8, so a test
# for identical endpoints let them through.
log_ratio_inference <- function() {
	set.seed(4L)
	des <- DesignFixediBCRD$new(n = 60L, response_type = "count", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(60L)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rpois(60L, 2))
	InferenceCountPoisson$new(des, model_formula = ~1, verbose = FALSE)
}

test_that("on a log-ratio scale draws that differ only by round-off give no interval", {
	draws <- function(B, ...) -1.5 + seq(-1, 1, length.out = B) * 2e-8
	for (weights in c("bayesian", "multinomial")) for (type in c("percentile", "basic", "wald")) {
		if (weights == "multinomial" && type == "wald") next
		inf <- log_ratio_inference()
		edi_test_removed_method(inf, if (weights == "bayesian") "approximate_bayesian_bootstrap_distribution_beta_hat_T" else
			"approximate_bootstrap_distribution_beta_hat_T") <- draws
		p <- if (weights == "bayesian") edi_bootstrap(weights = "bayesian", type = type, B = 50L) else edi_bootstrap(type = type, B = 50L)
		ci <- suppressWarnings(inf$compute_ci(procedure = p, control = edi_control(show_progress = FALSE)))
		expect_true(all(is.na(ci)), info = paste(weights, type))
		expect_match(unname(unlist(attr(ci, "diagnostics")$procedure_failure_reason)), "bootstrap_degenerate_confidence_interval")
	}
})

test_that("in outcome units a narrow interval is kept, whatever the units", {
	priv <- InferenceAllSimpleAverageDiff$new(fx(), verbose = FALSE)$.__enclos_env__$private
	expect_false(priv$bootstrap_confidence_interval_degenerate(c(1e-9, 3e-9)))
	expect_true(priv$bootstrap_confidence_interval_degenerate(c(2, 2)))
	expect_false(priv$bootstrap_confidence_interval_degenerate(c(NA, NA)))
})

test_that("m-out-of-n and subsampling refuse an interval without width", {
	for (kind in c("m_out_of_n", "subsampling")) {
		inf <- log_ratio_inference()
		p <- if (kind == "subsampling") edi_subsampling(B = 21L, b = 20L) else edi_bootstrap(m = 20L, B = 21L)
		ok <- suppressWarnings(inf$compute_ci(procedure = p, control = edi_control(show_progress = FALSE)))
		expect_true(all(is.finite(ok)), info = kind)
		inf <- log_ratio_inference() # a new object: compute_ci() keeps its results
		priv <- inf$.__enclos_env__$private
		unlockBinding("resampling_ci_from_centered_distribution", priv)
		priv$resampling_ci_from_centered_distribution <- function(centered_scaled, alpha, est, n_units, ...) c(est, est + 1e-8)
		ci <- suppressWarnings(inf$compute_ci(procedure = p, control = edi_control(show_progress = FALSE)))
		expect_true(all(is.na(ci)), info = kind)
		expect_match(unname(unlist(attr(ci, "diagnostics")$procedure_failure_reason)), paste0(kind, "_degenerate_confidence_interval"))
	}
})
