library(testthat)
library(EDI)

# DesignSeqOneByOneKK21$compute_weight_KK21_count() (design_seq_one_by_one_KK21.R), non-speedup
# path: fits EDI's native NB2 regression (kk21_negbin_weights_cpp, theta estimated) of y on
# (1, x_j) and returns |b_1 / SE(b_1)|, the model-based z value that summary(MASS::glm.nb()) reports
# (dispersion 1). It falls back to the OLS |t| on log(y + 1) when the native fit errors or is
# non-finite, and returns .Machine$double.eps for a constant covariate. compute_weights() never
# calls this per-covariate method for counts (it runs the kernels over the whole matrix), so
# designs are unaffected by it under either count_use_speedup setting; that is checked last.

kk21_count_priv <- function(count_use_speedup = FALSE) {
	des <- DesignSeqOneByOneKK21$new(n = 6L, response_type = "count", count_use_speedup = count_use_speedup)
	des$.__enclos_env__$private
}

glm_nb_abs_z_and_theta <- function(x, y) {
	m <- suppressWarnings(MASS::glm.nb(y ~ x))
	c(z = abs(stats::coef(summary(m))[2, 3]), theta = m$theta)
}
glm_nb_abs_z <- function(x, y) glm_nb_abs_z_and_theta(x, y)[["z"]]

test_that("the non-speedup count weight equals MASS::glm.nb's |z| on overdispersed, zero-heavy and small-signal fixtures", {
	skip_if_not_installed("MASS")
	priv <- kk21_count_priv(FALSE)
	set.seed(1)
	n_checked <- 0L
	for (n in c(10L, 20L, 50L, 200L)) {
		x <- rnorm(n)
		xb <- rbinom(n, 1, 0.5)
		fixtures <- list(
			overdispersed = list(x = x, y = rnbinom(n, mu = exp(1 + 0.4 * x), size = 1.5)),
			small_t = list(x = x, y = rnbinom(n, mu = 3, size = 2)),
			zeros_heavy = list(x = x, y = rnbinom(n, mu = exp(-1.5 + 0.3 * x), size = 0.3)),
			binary_x = list(x = xb, y = rnbinom(n, mu = exp(1 + 0.5 * xb), size = 3))
		)
		for (nm in names(fixtures)) {
			d <- fixtures[[nm]]
			ref <- glm_nb_abs_z_and_theta(d$x, d$y)
			# The kernel stops at a 1e-6 change in the coefficients, so small samples agree to ~1e-5
			# relative (worst seen: 4.5e-5 at n = 10), larger ones to ~1e-7.
			# Only genuinely overdispersed fits: when glm.nb's theta runs off towards Inf the native
			# kernel stops at its theta cap (see the Poisson test below).
			if (ref[["theta"]] > 100) next
			n_checked <- n_checked + 1L
			expect_equal(priv$compute_weight_KK21_count(cbind(d$x), d$y, rep(1, n), 1L), ref[["z"]],
				tolerance = 1e-4, info = paste(nm, n))
		}
	}
	expect_gte(n_checked, 12L)
})

test_that("on Poisson data (theta -> Inf) the non-speedup count weight stays finite and near glm.nb's |z|", {
	skip_if_not_installed("MASS")
	priv <- kk21_count_priv(FALSE)
	set.seed(1)
	for (n in c(10L, 50L, 200L)) {
		x <- rnorm(n)
		y <- rpois(n, exp(1 + 0.4 * x))
		w <- priv$compute_weight_KK21_count(cbind(x), y, rep(1, n), 1L)
		expect_true(is.finite(w))
		# The native kernel caps theta at 1000, so when glm.nb's theta runs off to 1e4+ the two
		# |z| values differ by the remaining NB-vs-Poisson variance gap (about 1e-3 relative).
		expect_equal(w, glm_nb_abs_z(x, y), tolerance = 5e-3, info = n)
	}
})

test_that("the non-speedup count weight falls back to the OLS |t| on log(y + 1) when the native fit fails", {
	priv <- kk21_count_priv(FALSE)
	set.seed(9)
	x <- matrix(rnorm(12), 12, 1)
	y <- rnbinom(12, mu = 3, size = 2)
	ref <- priv$compute_weight_KK21_continuous(x, log(y + 1), rep(1, 12), 1L)
	expect_true(is.finite(ref))

	local_mocked_bindings(kk21_negbin_weights_cpp = function(X, y) stop("native fit failed"))
	expect_equal(priv$compute_weight_KK21_count(x, y, rep(1, 12), 1L), ref)

	local_mocked_bindings(kk21_negbin_weights_cpp = function(X, y) NaN)
	expect_equal(priv$compute_weight_KK21_count(x, y, rep(1, 12), 1L), ref)
})

test_that("a constant covariate gets weight .Machine$double.eps on the non-speedup count path", {
	priv <- kk21_count_priv(FALSE)
	set.seed(2)
	y <- rpois(10, 3)
	expect_identical(priv$compute_weight_KK21_count(matrix(rep(1.3, 10), 10, 1), y, rep(1, 10), 1L), .Machine$double.eps)
})

test_that("seeded KK21 count designs never call the per-covariate count weight, so allocations do not depend on it", {
	for (speedup in c(TRUE, FALSE)) {
		set.seed(11)
		des <- DesignSeqOneByOneKK21$new(n = 40L, response_type = "count", count_use_speedup = speedup, verbose = FALSE)
		priv <- des$.__enclos_env__$private
		calls <- 0L
		orig <- priv$compute_weight_KK21_count
		unlockBinding("compute_weight_KK21_count", priv)
		priv$compute_weight_KK21_count <- function(...) { calls <<- calls + 1L; orig(...) }
		for (i in 1:40) {
			x <- data.frame(x1 = rnorm(1), x2 = rnorm(1), x3 = rbinom(1, 1, 0.5))
			w <- des$add_one_subject_to_experiment_and_assign(x)
			des$add_one_subject_response(i, rnbinom(1, mu = exp(0.5 + 0.4 * x$x1 + 0.3 * w), size = 2))
		}
		expect_identical(calls, 0L, info = speedup)
		expect_length(des$get_w(), 40L)
	}
})
