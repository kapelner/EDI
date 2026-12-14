library(testthat)
library(EDI)

# v1.2.0-TODO-282: EDI's C++ port of icenReg::ic_sp(model = "ph") (src/icenreg_ic_sp.h, wrapper
# .fit_icsp_ph()) against icenReg itself. The reference fits are frozen in
# fixtures/icsp_ph_icenreg_golden.rds (icenReg 2.0.16; regenerate with
# fixtures/icsp_ph_icenreg_golden_generate.R), so these run without icenReg installed; only the
# live comparison at the end needs it. Fixtures: current status (n = 200, 1 covariate), mixed
# exact / interval / right / left censoring (n = 50, 2 covariates; n = 1000, 2 covariates) and
# endpoint ties on a visit grid (n = 200, 3 covariates).
#
# Tolerances. The port keeps icenReg's arithmetic step for step, so coefficients, log-likelihood
# and Turnbull masses agree to rounding (observed: bit-identical). The checks use the algorithm's
# own convergence scale: the fit stops when the log-likelihood gain per iteration is <= 1e-10, so
# 1e-8 on the log-likelihood, 1e-6 on the coefficients and 1e-6 on the baseline masses.
# The R-compatible bootstrap (rng = "r_compat") draws the same resamples as icenReg given the same
# set.seed(), so its replicate coefficients and covariance must match to 1e-12.

golden_path <- testthat::test_path("fixtures", "icsp_ph_icenreg_golden.rds")
golden <- readRDS(golden_path)

test_that("the golden fixture records the icenReg version it was made with", {
	expect_identical(attr(golden, "icenReg_version"), "2.0.16")
	expect_length(golden, 4L)
})

test_that("native point fit matches icenReg's coefficients, log-likelihood, Turnbull intervals and baseline masses", {
	skip_if_no_icsp_native()
	for (cs in golden) {
		fit <- EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X)
		expect_false(is.null(fit), info = cs$name)
		expect_equal(unname(fit$coefficients), unname(cs$ref$coefficients), tolerance = 1e-6, scale = 1, info = cs$name)
		expect_equal(fit$llk, cs$ref$llk, tolerance = 1e-8, scale = 1, info = cs$name)
		expect_equal(fit$iterations, cs$ref$iterations, info = cs$name)
		expect_equal(unname(fit$T_bull_Intervals), cs$ref$T_bull_Intervals, tolerance = 0, info = cs$name)
		expect_equal(fit$p_hat, cs$ref$p_hat, tolerance = 1e-6, scale = 1, info = cs$name)
	}
})

test_that("R-compatible bootstrap reproduces icenReg's replicates and covariance under the same set.seed()", {
	skip_if_no_icsp_native()
	for (cs in golden) {
		set.seed(cs$bs_seed)
		fit <- EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X, bs_samples = cs$B, rng = "r_compat")
		expect_equal(unname(fit$coefficients), unname(cs$ref$bs_coefficients), tolerance = 1e-6, scale = 1, info = cs$name)
		ref_bs <- unname(cs$ref$bsMat)
		expect_equal(unname(fit$bs_coef[stats::complete.cases(fit$bs_coef), , drop = FALSE]), ref_bs, tolerance = 1e-12, scale = 1, info = cs$name)
		expect_equal(unname(fit$var), unname(cs$ref$var), tolerance = 1e-12, scale = 1, info = cs$name)
	}
})

test_that("the R-compatible bootstrap restores the caller's RNG stream", {
	skip_if_no_icsp_native()
	cs <- golden[[2L]]
	set.seed(5); u0 <- runif(3)
	set.seed(5); invisible(EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X, bs_samples = 5L, rng = "r_compat")); u1 <- runif(3)
	expect_identical(u1, u0)
})

test_that("EDI-native bootstrap: same point estimate as R-compatible, covariance within Monte Carlo error", {
	skip_if_no_icsp_native()
	# B = 200 replicates in each mode on the current-status fixture. A bootstrap SE from B
	# replicates has relative Monte Carlo SD about 1 / sqrt(2 B) = 0.05, so the ratio of two
	# independent ones has SD about 0.071; accept |SE_native / SE_compat - 1| < 0.3 (> 4 SD).
	cs <- golden[[1L]]
	B <- 200L
	set.seed(cs$bs_seed)
	fa <- EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X, bs_samples = B, rng = "r_compat")
	fb <- EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X, bs_samples = B, base_seed = 12345)
	expect_identical(fb$coefficients, fa$coefficients)
	expect_identical(fb$llk, fa$llk)
	se_a <- sqrt(diag(fa$var)); se_b <- sqrt(diag(fb$var))
	expect_true(all(is.finite(se_b)))
	expect_lt(max(abs(se_b / se_a - 1)), 0.3)
})

test_that("EDI-native bootstrap is identical across thread counts and reproducible from its seed", {
	skip_if_no_icsp_native()
	cs <- golden[[3L]]
	f1 <- EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X, bs_samples = 30L, base_seed = 77, num_threads = 1L)
	f2 <- EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X, bs_samples = 30L, base_seed = 77, num_threads = 2L)
	f3 <- EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X, bs_samples = 30L, base_seed = 77, num_threads = 1L)
	f4 <- EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X, bs_samples = 30L, base_seed = 78, num_threads = 1L)
	expect_identical(f2$bs_coef, f1$bs_coef)
	expect_identical(f2$var, f1$var)
	expect_identical(f3$var, f1$var)
	expect_false(identical(f4$var, f1$var))
	# unseeded uses the fixed default base seed
	f5 <- EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X, bs_samples = 30L, num_threads = 1L)
	f6 <- EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X, bs_samples = 30L, base_seed = EDI:::.icsp_default_base_seed, num_threads = 1L)
	expect_identical(f5$var, f6$var)
})

test_that("EDI-native bootstrap neither reads nor advances .Random.seed", {
	skip_if_no_icsp_native()
	cs <- golden[[2L]]
	set.seed(11); s0 <- .Random.seed
	fa <- EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X, bs_samples = 10L, base_seed = 3)
	expect_identical(.Random.seed, s0)
	invisible(EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X, bs_samples = 10L))
	expect_identical(.Random.seed, s0)
	set.seed(999)
	fb <- EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X, bs_samples = 10L, base_seed = 3)
	expect_identical(fb$var, fa$var)
})

test_that("inputs icenReg rejects return NULL", {
	skip_if_no_icsp_native()
	expect_null(EDI:::.fit_icsp_ph(c(2, 1), c(1, 3), matrix(c(0, 1), 2, 1)))
	expect_null(EDI:::.fit_icsp_ph(c(NA, 1), c(1, 3), matrix(c(0, 1), 2, 1)))
	expect_null(EDI:::.fit_icsp_ph(c(0, 1, 2), c(1, 3, 4), matrix(c(1, 1, 1), 3, 1)))
})

test_that("live: native fit and R-compatible bootstrap equal icenReg::ic_sp(model = \"ph\")", {
	skip_if_no_icsp_native()
	skip_if_not_installed("icenReg")
	cs <- golden[[2L]]
	dat <- as.data.frame(cs$X); dat$.L <- cs$L; dat$.R <- cs$R
	set.seed(31)
	ref <- suppressWarnings(icenReg::ic_sp(cbind(.L, .R) ~ treatment + x1, data = dat, model = "ph", bs_samples = 25))
	set.seed(31)
	fit <- EDI:::.fit_icsp_ph(cs$L, cs$R, cs$X, bs_samples = 25L, rng = "r_compat")
	expect_equal(unname(fit$coefficients), unname(ref$coefficients), tolerance = 1e-6, scale = 1)
	expect_equal(fit$llk, ref$llk, tolerance = 1e-8, scale = 1)
	expect_equal(unname(fit$var), unname(ref$var), tolerance = 1e-12, scale = 1)
	expect_equal(fit$p_hat, ref$p_hat, tolerance = 1e-6, scale = 1)
})
