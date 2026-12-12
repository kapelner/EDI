library(testthat)
library(EDI)

# Bootstrap-randomization studentized machinery (InferenceRandBootstrap):
# compute_two_sided_brt_pval_studentized() against hand-written formulas (one-sided
# tail counts doubled for the asymmetric form, |z| exceedance count for the symmetric
# form, both counting the observed statistic as one draw (v1.2.0-TODO-207:
# (1 + b) / (1 + n_ok)), invalid-input NA rules) and run_rand_bootstrap_iteration_with_se()
# (one bootstrap null draw -> (t0, se0)) against a hand-computed Welch difference.

fx <- function(n = 30L) {
	set.seed(3)
	des <- DesignFixediBCRD$new(n = n, response_type = "continuous", verbose = FALSE, seed = 3L)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	y <- rnorm(n) + 0.5 * w
	des$add_all_subject_responses(y)
	inf <- InferenceAllSimpleAverageDiff$new(des, verbose = FALSE)
	inf$num_cores <- 1L
	list(inf = inf, priv = inf$.__enclos_env__$private, y = y, n = n)
}

test_that("asymmetric studentized p is twice the smaller tail proportion of the studentized null draws", {
	f <- fx()
	set.seed(1)
	t0 <- rnorm(200, sd = 0.5); se0 <- runif(200, 0.2, 0.6)
	for (t_obs in c(-1, 0.1, 0.9)) {
		delta <- 0.05; se_obs <- 0.4
		z0 <- (t0 - delta) / se0; zo <- (t_obs - delta) / se_obs
		ref <- min(1, 2 * (1 + min(sum(z0 >= zo), sum(z0 <= zo))) / (1 + 200))
		expect_equal(f$priv$compute_two_sided_brt_pval_studentized(t_obs, t0, se0, delta, se_obs), ref, info = t_obs)
	}
})

test_that("symmetric studentized p is the proportion of |z| exceedances", {
	f <- fx()
	set.seed(2)
	t0 <- rnorm(150); se0 <- runif(150, 0.5, 1.5)
	ref <- function(t_obs, delta, se_obs) min(1, (1 + sum(abs(t0 - delta) / se0 >= abs(t_obs - delta) / se_obs)) / (1 + 150))
	for (t_obs in c(0.2, 1.5, 4)) {
		expect_equal(f$priv$compute_two_sided_brt_pval_studentized(t_obs, t0, se0, 0.1, 0.7, symmetric = TRUE), ref(t_obs, 0.1, 0.7), info = t_obs)
	}
	# Symmetric form is invariant to reflecting the observed statistic about delta.
	expect_equal(f$priv$compute_two_sided_brt_pval_studentized(0.1 + 1, t0, se0, 0.1, 0.7, TRUE),
		f$priv$compute_two_sided_brt_pval_studentized(0.1 - 1, t0, se0, 0.1, 0.7, TRUE))
})

test_that("the smallest values and the cap at one apply, and unusable draws are excluded from n_ok", {
	f <- fx()
	# No draw as extreme as the observation: 2 / (n_ok + 1) signed, 1 / (n_ok + 1) symmetric,
	# with n_ok counting only usable draws (v1.2.0-TODO-207; both were the 2 / n_ok floor).
	t0 <- c(rep(0, 8), NA, Inf); se0 <- c(rep(1, 8), 1, 1)
	expect_equal(f$priv$compute_two_sided_brt_pval_studentized(50, t0, se0, 0, 1), 2 / 9)
	expect_equal(f$priv$compute_two_sided_brt_pval_studentized(50, t0, se0, 0, 1, symmetric = TRUE), 1 / 9)
	# Everything at the null centre: capped at 1.
	expect_equal(f$priv$compute_two_sided_brt_pval_studentized(0, rep(0, 10), rep(1, 10), 0, 1), 1)
	# Non-positive / non-finite draw SEs are dropped.
	t0b <- c(0, 0, 0, 5); se0b <- c(1, 1, 1, 0)
	expect_equal(f$priv$compute_two_sided_brt_pval_studentized(3, t0b, se0b, 0, 1), 2 / 4)   # 2 * (1 + 0) / (1 + 3); was 2 / 3
})

test_that("invalid observed statistic / SE or no usable draws give NA", {
	f <- fx()
	p <- f$priv$compute_two_sided_brt_pval_studentized
	expect_true(is.na(p(1, rnorm(5), rep(1, 5), 0, 0)))
	expect_true(is.na(p(1, rnorm(5), rep(1, 5), 0, -1)))
	expect_true(is.na(p(1, rnorm(5), rep(1, 5), 0, NA_real_)))
	expect_true(is.na(p(NA_real_, rnorm(5), rep(1, 5), 0, 1)))
	expect_true(is.na(p(1, rnorm(5), rep(0, 5), 0, 1)))
	expect_true(is.na(p(1, rep(NA_real_, 5), rep(1, 5), 0, 1)))
})

test_that("unstudentized OLS warns for a large fitted model, but studentized OLS does not", {
	set.seed(179L)
	n <- 60L
	X <- as.data.frame(matrix(rnorm(n * 7L), ncol = 7L))
	des <- DesignFixediBCRD$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rnorm(n) + X[[1L]])
	full <- InferenceContinOLS$new(des, model_formula = ~ ., verbose = FALSE)
	reduced <- InferenceContinOLS$new(des, model_formula = ~ 1, verbose = FALSE)
	# DECISION-v1.1.0-TODO-299af (a): the warning fires once per verb call (a repeated identical call is a
	# memo hit that replays it), never once per draw. The injected draws of 1.0.x are replaced by a fixed
	# spec seed (DECISION-v1.1.0-TODO-299k dropped `rand_bootstrap_draws`).
	pval <- function(inf, type) inf$compute_pval(procedure = edi_rand_bootstrap(B = 29L, type = type, seed = 3L),
		control = edi_control(show_progress = FALSE))
	count_hd <- function(expr) {
		n <- 0L
		val <- withCallingHandlers(expr, edi_rand_bootstrap_high_dimension_warning = function(w) { n <<- n + 1L; invokeRestart("muffleWarning") })
		list(value = val, n = n)
	}
	first <- count_hd(pval(full, "percentile"))
	second <- count_hd(pval(full, "percentile"))
	expect_identical(first$n, 1L)
	expect_identical(second$n, 1L)
	expect_identical(edi_result_strip(first$value), edi_result_strip(second$value))
	expect_warning(pval(reduced, "percentile"), NA)
	expect_warning(pval(InferenceContinOLS$new(des, model_formula = ~ ., verbose = FALSE), "studentized"), NA)
})

test_that("one null draw returns the Welch mean difference and SE of the resampled, shifted data", {
	f <- fx()
	set.seed(8)
	for (delta in c(0, 0.3, -0.7)) {
		d <- list(i_b = sample(f$n, f$n, TRUE), w_b = sample(rep(0:1, length.out = f$n)))
		out <- f$priv$run_rand_bootstrap_iteration_with_se(d, delta, "none", f$y)
		ys <- f$y[d$i_b]; ww <- d$w_b
		ys[ww == 1] <- ys[ww == 1] + delta
		a <- ys[ww == 1]; b <- ys[ww == 0]
		expect_equal(unname(out["t0"]), mean(a) - mean(b), tolerance = 1e-10, info = delta)
		expect_equal(unname(out["se0"]), sqrt(var(a) / length(a) + var(b) / length(b)), tolerance = 1e-10, info = delta)
		expect_named(out, c("t0", "se0"))
	}
})

test_that("a draw whose assignment length does not match its resample yields NA statistics", {
	f <- fx()
	set.seed(9)
	i_b <- sample(f$n, f$n, TRUE)
	out <- f$priv$run_rand_bootstrap_iteration_with_se(list(i_b = i_b[-1], w_b = sample(rep(0:1, length.out = f$n))), 0, "none", f$y)
	expect_true(all(is.na(out)))
})
