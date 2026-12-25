# InferenceIncidNewcombeRiskDiff's two-sided p-value inverts the Newcombe hybrid score interval in alpha.
# The inversion now runs in native code (newcombe_independent_pval_cpp(), EDI's bracketed 1-D root finder on
# log(alpha), tolerance 1e-12) instead of stats::uniroot() on an R closure. These tests pin the p-values the
# R/uniroot version gave (to its 1e-12 relative precision), including p-values at the 1e-300 floor, p = 1,
# zero cells and tiny arms, and check that stats::uniroot() is no longer called.

newcombe_native_pval_available = function() {
	# Skips (rather than fails) until the package is rebuilt with the new native routine.
	f = get0("newcombe_independent_pval_cpp", envir = asNamespace("EDI"))
	is.function(f) && !is.null(tryCatch(f(1, 2, 1, 2, 0), error = function(e) NULL))
}

# The R/uniroot inversion this replaced, kept here as the reference.
newcombe_reference_pval = function(x_t, n_t, x_c, n_c, delta) {
	wilson = function(x, n, alpha) {
		p = x / n
		z = stats::qnorm(alpha / 2, lower.tail = FALSE)
		z2 = z^2
		pmax(0, pmin(1, c(p + z2 / (2 * n) - z * sqrt(p * (1 - p) / n + z2 / (4 * n^2)),
			p + z2 / (2 * n) + z * sqrt(p * (1 - p) / n + z2 / (4 * n^2))) / (1 + z2 / n)))
	}
	est = x_t / n_t - x_c / n_c
	gap = function(a) {
		ci_t = wilson(x_t, n_t, a)
		ci_c = wilson(x_c, n_c, a)
		p_t = x_t / n_t
		p_c = x_c / n_c
		ci = c(max(-1, est - sqrt((p_t - ci_t[1])^2 + (ci_c[2] - p_c)^2)),
			min(1, est + sqrt((ci_t[2] - p_t)^2 + (p_c - ci_c[1])^2)))
		if (delta < est) ci[1] - delta else ci[2] - delta
	}
	lo = gap(1e-300)
	hi = gap(1 - .Machine$double.eps)
	if (if (delta < est) lo > 0 else lo < 0) return(1e-300)
	if (if (delta < est) hi <= 0 else hi >= 0) return(1)
	exp(stats::uniroot(function(la) gap(exp(la)), interval = log(c(1e-300, 1 - .Machine$double.eps)), tol = 1e-12)$root)
}

newcombe_pval_fixtures = function() {
	rbind(
		c(0, 1, 0, 1, 0), c(1, 1, 0, 1, 0), c(0, 5, 5, 5, 0), c(3, 10, 7, 10, 0), c(50, 100, 20, 100, 0),
		c(500, 1000, 100, 1000, 0), c(999, 1000, 1, 1000, 0), c(0, 3, 0, 4, 0.2), c(2, 2, 0, 2, -0.5),
		c(10, 20, 10, 20, 0), c(10, 20, 10, 20, 0.3), c(1, 1000, 0, 1000, 0), c(5, 7, 2, 9, 0.999),
		c(5, 7, 2, 9, -0.999), c(4000, 5000, 1000, 5000, 0), c(121, 365, 54, 280, -0.5705958),
		c(54, 214, 77, 188, 0.5650703), c(3, 11, 139, 144, 0.3525707)
	)
}

test_that("native Newcombe p-value matches the uniroot inversion to 1e-12 relative", {
	skip_if_not(newcombe_native_pval_available(), "EDI not yet rebuilt with newcombe_independent_pval_cpp")
	fx = newcombe_pval_fixtures()
	for (i in seq_len(nrow(fx))) {
		a = do.call(newcombe_reference_pval, as.list(fx[i, ]))
		b = do.call(EDI:::newcombe_independent_pval_cpp, as.list(fx[i, ]))
		expect_lte(abs(b / a - 1), 1e-12, label = paste("fixture", i))
	}
	set.seed(20261214)
	for (i in 1:60) {
		n1 = sample(1:400, 1)
		n2 = sample(1:400, 1)
		args = list(sample(0:n1, 1), n1, sample(0:n2, 1), n2, runif(1, -0.6, 0.6))
		expect_lte(abs(do.call(EDI:::newcombe_independent_pval_cpp, args) / do.call(newcombe_reference_pval, args) - 1), 1e-12)
	}
})

test_that("native Newcombe p-value keeps the floor, p = 1 and empty-arm conventions", {
	skip_if_not(newcombe_native_pval_available(), "EDI not yet rebuilt with newcombe_independent_pval_cpp")
	pv = EDI:::newcombe_independent_pval_cpp
	# Beyond the interval at alpha = 1e-300. Compared as a ratio: R on macOS arm64 reads the literal 1e-300 a few ulps low
	# (it has no extended precision there), while the kernel's constant is the correctly rounded one.
	expect_lt(abs(pv(999, 1000, 1, 1000, 0) / 1e-300 - 1), 1e-13)
	expect_lt(abs(pv(1000, 1000, 0, 1000, -0.99) / 1e-300 - 1), 1e-13)
	expect_identical(pv(10, 20, 10, 20, 0), 1)             # delta equal to the estimate
	expect_identical(pv(0, 1, 0, 1, 0), 1)
	expect_true(is.na(pv(1, 0, 1, 2, 0)))                  # empty arm
	expect_true(is.na(pv(1, 2, 1, 2, NaN)))
	p = pv(3, 10, 7, 10, 0)
	expect_gt(p, 0)
	expect_lt(p, 1)
})

test_that("InferenceIncidNewcombeRiskDiff's p-value no longer calls stats::uniroot", {
	skip_if_not(newcombe_native_pval_available(), "EDI not yet rebuilt with newcombe_independent_pval_cpp")
	set.seed(20261214L)
	n = 30L
	des = DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(n, 1, 0.4))
	inf = InferenceIncidNewcombeRiskDiff$new(des, verbose = FALSE)
	inf$num_cores = 1L
	w = des$get_w()
	y = des$get_y()
	ref = newcombe_reference_pval(sum(y[w == 1]), sum(w == 1), sum(y[w == 0]), sum(w == 0), 0.1)
	testthat::local_mocked_bindings(uniroot = function(...) stop("stats::uniroot called"), .package = "stats")
	p = edi_result_strip(inf$compute_pval(delta = 0.1))
	expect_lte(abs(p / ref - 1), 1e-12)
})
