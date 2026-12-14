library(testthat)
library(EDI)

# InferenceCountKKHurdlePoissonOneLik fits its combined likelihood (zero-truncated
# Poisson GLMM on the matched positive counts plus Poisson on the reservoir) with
# the native kernel fast_kk_combined_hurdle_poisson_cpp() on the package's shared
# optimizer, in place of stats::optim(BFGS) over the R-level sum (2026-12-14).
# These checks hold the kernel to the R likelihood and score helpers
# (combined_hurdle_neg_loglik() / combined_hurdle_score(), which stay as the
# reference), check that "lbfgs" and "newton_raphson" reach the same optimum,
# that the class passes its optimization_alg through, and that the fit carries
# the fields the solver diagnostics read.

hpk_fixture = function(seed = 11L, np = 30L, ns = 20L, sigma = 0.5, mu = 0.5) {
	set.seed(seed)
	n = 2L * np + ns
	des = DesignSeqOneByOneKK14$new(n = n, response_type = "count", verbose = FALSE)
	X = data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	des$.__enclos_env__$private$m = c(rep(seq_len(np), each = 2L), rep(0L, ns))
	w = des$get_w()
	g = c(rep(seq_len(np), each = 2L), np + seq_len(ns))
	u = rnorm(max(g), 0, sigma)
	des$add_all_subject_responses(rpois(n, exp(mu + 0.3 * w + 0.2 * X$x1 + u[g])))
	des
}

hpk_private = function(des, ...) {
	inf = InferenceCountKKHurdlePoissonOneLik$new(des, verbose = FALSE, ...)
	p = inf$.__enclos_env__$private
	X = p$build_model_matrix()
	list(inf = inf, p = p, dat = p$build_combined_hurdle_data(X, 2L))
}

hpk_kernel = function(dat, ...) {
	EDI:::fast_kk_combined_hurdle_poisson_cpp(
		X_matched = dat$X_matched, y_matched = dat$y_matched, group_id = as.integer(dat$group_id),
		X_reservoir = dat$X_reservoir, y_reservoir = dat$y_reservoir, j_T = as.integer(dat$j_treat - 1L),
		weights_matched = dat$weights_matched, weights_reservoir = dat$weights_reservoir, ...)
}

test_that("the native fit is a stationary point of the R likelihood and no worse than a tight BFGS of it", {
	f = hpk_private(hpk_fixture())
	fit = f$p$fit_combined_hurdle(f$dat)
	expect_false(is.null(fit))
	expect_true(fit$converged)
	nl = function(par) f$p$combined_hurdle_neg_loglik(par, f$dat)
	gr = function(par) -f$p$combined_hurdle_score(par, f$dat)
	expect_equal(fit$neg_loglik, nl(fit$params), tolerance = 1e-10)
	expect_lt(max(abs(gr(fit$params))), 1e-5)
	opt = stats::optim(c(0, 0, 0, -1), nl, gr, method = "BFGS", control = list(reltol = 1e-14, maxit = 5000))
	expect_lte(fit$neg_loglik, opt$value + 1e-8)
	expect_equal(as.numeric(fit$params[1:3]), as.numeric(opt$par[1:3]), tolerance = 1e-4)
	# Information is the analytic Hessian of the negative log-likelihood.
	H_R = -f$p$combined_hurdle_hessian(fit$params, f$dat)
	expect_equal(unname(fit$fisher_information), unname(H_R), tolerance = 1e-8)
	expect_equal(fit$information, -fit$hessian)
	expect_equal(fit$ssq_b_T, solve(fit$fisher_information)[2, 2], tolerance = 1e-8)
})

test_that("lbfgs and newton_raphson reach the same optimum, from interior and plateau starts", {
	f = hpk_private(hpk_fixture(seed = 12L))
	ref = hpk_kernel(f$dat, start = c(0, 0, 0, -1), optimization_alg = "lbfgs")
	expect_true(ref$converged)
	for (alg in c("lbfgs", "newton_raphson")) {
		# -6 starts on the flat sigma -> 0 plateau of the likelihood.
		for (ls0 in c(-6, -3, -1, 1)) {
			fit = hpk_kernel(f$dat, start = c(0.3, 0, 0, ls0), optimization_alg = alg)
			expect_true(fit$converged, info = paste(alg, ls0))
			expect_equal(fit$params, ref$params, tolerance = 1e-6, info = paste(alg, ls0))
			expect_equal(fit$neg_loglik, ref$neg_loglik, tolerance = 1e-10, info = paste(alg, ls0))
		}
	}
})

test_that("the class passes its optimization_alg to the kernel; the default is lbfgs", {
	des = hpk_fixture(seed = 13L)
	real_kernel = EDI:::fast_kk_combined_hurdle_poisson_cpp
	seen = character(0)
	testthat::local_mocked_bindings(
		fast_kk_combined_hurdle_poisson_cpp = function(...) {
			args = list(...)
			seen <<- c(seen, args$optimization_alg)
			real_kernel(...)
		},
		.package = "EDI"
	)
	est_default = InferenceCountKKHurdlePoissonOneLik$new(des, verbose = FALSE)$compute_estimate()
	expect_true(length(seen) >= 1L)
	expect_true(all(seen == "lbfgs"))
	seen = character(0)
	est_nr = InferenceCountKKHurdlePoissonOneLik$new(des, verbose = FALSE, optimization_alg = "newton_raphson")$compute_estimate()
	expect_true(length(seen) >= 1L)
	expect_true(all(seen == "newton_raphson"))
	expect_equal(est_nr, est_default, tolerance = 1e-6)
})

test_that("the fit carries the solver-diagnostic fields", {
	f = hpk_private(hpk_fixture(seed = 14L))
	fit = f$p$fit_combined_hurdle(f$dat)
	for (field in c("params", "b", "log_sigma", "neg_loglik", "converged", "num_iter", "hit_iteration_cap",
	                "gradient_norm", "fisher_information", "min_eigenvalue_information", "variance_boundary_hit",
	                "ssq_b_T", "score")) {
		expect_false(is.null(fit[[field]]), info = field)
	}
	expect_true(is.logical(fit$converged) && is.logical(fit$hit_iteration_cap))
	expect_false(fit$hit_iteration_cap)
	expect_true(is.finite(fit$gradient_norm))
	expect_equal(dim(fit$fisher_information), c(4L, 4L))
	expect_gt(fit$min_eigenvalue_information, 0)
	expect_equal(fit$min_eigenvalue_information, min(eigen(fit$fisher_information, symmetric = TRUE)$values), tolerance = 1e-8)
})

test_that("weighted fits are stationary points of the weighted R likelihood", {
	f = hpk_private(hpk_fixture(seed = 15L))
	set.seed(1)
	n = nrow(f$dat$X_fit)
	wts = stats::rexp(n)
	X = f$p$build_model_matrix()
	dat_w = f$p$build_weighted_combined_hurdle_data(X, 2L, row_weights = wts)
	fit = f$p$fit_combined_hurdle(dat_w)
	expect_true(fit$converged)
	expect_equal(fit$neg_loglik, f$p$combined_hurdle_neg_loglik(fit$params, dat_w), tolerance = 1e-10)
	expect_lt(max(abs(f$p$combined_hurdle_score(fit$params, dat_w))), 1e-5)
	# All-one weights give the unweighted fit.
	dat_1 = f$p$build_weighted_combined_hurdle_data(X, 2L, row_weights = rep(1, n))
	expect_equal(f$p$fit_combined_hurdle(dat_1)$params, f$p$fit_combined_hurdle(f$dat)$params, tolerance = 1e-8)
})

test_that("fixed coordinates stay fixed and a null fit cannot beat the free optimum", {
	f = hpk_private(hpk_fixture(seed = 16L))
	full = f$p$fit_combined_hurdle(f$dat)
	for (alg in c("lbfgs", "newton_raphson")) {
		null_fit = hpk_kernel(f$dat, start = full$params, fixed_idx = 2L, fixed_values = 0.1, optimization_alg = alg)
		expect_equal(null_fit$params[2], 0.1)
		expect_gte(null_fit$neg_loglik, full$neg_loglik - 1e-10)
		score_free = f$p$combined_hurdle_score(null_fit$params, f$dat)[-2]
		expect_lt(max(abs(score_free)), 1e-5)
	}
})

test_that("without a usable matched part log_sigma is held at its start and the coefficients are the reservoir Poisson fit", {
	f = hpk_private(hpk_fixture(seed = 17L))
	dat = f$dat
	dat$y_matched[] = 0  # no positive matched counts: the matched part drops out
	fit = hpk_kernel(dat, start = c(0, 0, 0, -2.5))
	expect_true(fit$converged)
	expect_false(fit$matched_part_used)
	expect_equal(fit$log_sigma, -2.5)
	pois = EDI:::fast_poisson_regression_weighted_cpp(X = dat$X_reservoir, y = dat$y_reservoir,
		weights = rep(1, length(dat$y_reservoir)))
	expect_equal(as.numeric(fit$b), as.numeric(pois$b), tolerance = 1e-6)
})
