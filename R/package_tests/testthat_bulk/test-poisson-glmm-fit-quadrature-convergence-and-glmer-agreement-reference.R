library(testthat)
library(EDI)

# fast_poisson_glmm_cpp(X, y, group, j_T, n_gh = ...): with enough Gauss-Hermite nodes the ML fit
# reaches lme4::glmer's optimum (same value of the exact marginal likelihood), the reported
# negative log-likelihood is the full likelihood, ssq_b_T is the (0-based j_T) diagonal of vcov, and
# the adaptive rule is converged at 10 nodes (the old plain rule at 20 nodes shifted the intercept
# by ~0.07 on this fixture; DECISION-v1.1.0-TODO-324a). j_T is a 0-based coefficient index (an out-of-range index gives NaN).

skip_if_not_installed("lme4")
K <- function(x) get(x, envir = asNamespace("EDI"))

fx <- function() {
	set.seed(4)
	G <- 12L; g <- rep(seq_len(G), each = 5L)
	X <- cbind(1, rnorm(60)); u <- rnorm(G, 0, 0.6)[g]
	list(X = X, y = as.numeric(rpois(60, exp(X %*% c(0.2, 0.4) + u))), g = as.integer(g), G = G)
}
poisson_glmm_cold_start_fixture <- function(seed) {
	n <- 200L; G <- 40L
	set.seed(seed)
	g <- rep(seq_len(G), each = 5L)
	x <- rnorm(n)
	u <- rnorm(G, sd = 0.9)[g]
	X <- cbind(1, x)
	list(X = X, y = as.numeric(rpois(n, exp(0.4 + 0.3 * x + u))),
		g = as.integer(g), G = G)
}
exact_nll <- function(p, dat) {
	b <- p[1:2]; s <- exp(p[3])
	-sum(vapply(seq_len(dat$G), function(k) {
		i <- dat$g == k
		log(integrate(function(z) vapply(z, function(zz) prod(dpois(dat$y[i], exp(dat$X[i, , drop = FALSE] %*% b + zz))) * dnorm(zz, 0, s), 0),
			-Inf, Inf, rel.tol = 1e-10)$value)
	}, 0))
}

test_that("with 160 nodes the fit equals glmer: coefficients, log sigma, and the exact marginal negative log-likelihood", {
	f <- fx()
	r <- K("fast_poisson_glmm_cpp")(f$X, f$y, f$g, 1L, n_gh = 160L)
	d <- data.frame(y = f$y, x = f$X[, 2], g = factor(f$g))
	m <- suppressMessages(lme4::glmer(y ~ x + (1 | g), family = poisson, data = d, nAGQ = 25))
	expect_true(r$converged)
	expect_equal(as.numeric(r$b), unname(lme4::fixef(m)), tolerance = 2e-2, ignore_attr = TRUE)
	expect_equal(as.numeric(r$b)[2], unname(lme4::fixef(m))[2], tolerance = 1e-3)
	expect_equal(as.numeric(r$log_sigma), log(as.data.frame(lme4::VarCorr(m))$sdcor), tolerance = 2e-2)
	p_pkg <- c(as.numeric(r$b), as.numeric(r$log_sigma))
	expect_equal(as.numeric(r$neg_loglik), exact_nll(p_pkg, f), tolerance = 1e-6)
	# The package optimum is at least as good as glmer's own solution on the exact likelihood.
	p_glmer <- c(unname(lme4::fixef(m)), log(as.data.frame(lme4::VarCorr(m))$sdcor))
	expect_lte(exact_nll(p_pkg, f), exact_nll(p_glmer, f) + 1e-4)
})

test_that("cold Poisson GLMM fit is no worse than the glmer candidate on known local-optimum seeds", {
	# 320 nodes, not the 40 first tried here: the comparison is on the exact
	# marginal likelihood, and at 40 non-adaptive Gauss-Hermite nodes the
	# kernel's own objective is off by ~0.17 nll on these fixtures (it reports
	# 312.75 where the exact value at its optimum is 312.91 for seed 41003),
	# which is larger than the cold-vs-glmer gap being tested. At 160 nodes the
	# gap is still ~6e-3 for seed 41008; 320 brings both seeds within 1e-4.
	for (seed in c(41003L, 41008L)) {
		f <- poisson_glmm_cold_start_fixture(seed)
		d <- data.frame(y = f$y, x = f$X[, 2], g = factor(f$g))
		m <- suppressMessages(lme4::glmer(y ~ x + (1 | g), family = poisson,
			data = d, nAGQ = 25))
		p_glmer <- c(unname(lme4::fixef(m)),
			log(as.data.frame(lme4::VarCorr(m))$sdcor[1L]))
		ref_nll <- exact_nll(p_glmer, f)
		for (algorithm in c("newton", "lbfgs")) {
			r <- K("fast_poisson_glmm_cpp")(f$X, f$y, f$g, 0L,
				n_gh = 320L, optimization_alg = algorithm)
			p_cold <- c(as.numeric(r$b), as.numeric(r$log_sigma))

			expect_true(r$converged, info = paste("seed", seed, algorithm))
			expect_true(exact_nll(p_cold, f) <= ref_nll + 1e-4,
				info = paste("seed", seed, algorithm))
		}
	}
})

test_that("Poisson GLMM multistart honors a fixed log-sigma with a caller warm start", {
	f <- poisson_glmm_cold_start_fixture(41003L)
	fixed_log_sigma <- log(0.6)
	r <- K("fast_poisson_glmm_cpp")(
		f$X, f$y, f$g, 0L,
		warm_start_params = c(0.4, 0.3, log(0.9)),
		smart_cold_start = TRUE,
		n_gh = 320L,
		fixed_idx = 3L,
		fixed_values = fixed_log_sigma,
		optimization_alg = "newton"
	)
	p_fit <- c(as.numeric(r$b), as.numeric(r$log_sigma))

	expect_true(r$converged)
	expect_identical(as.numeric(r$log_sigma), fixed_log_sigma)
	expect_equal(as.numeric(r$neg_loglik), exact_nll(p_fit, f), tolerance = 1e-6)
})

test_that("a valid unconstrained Poisson GLMM warm start reaches the glmer reference", {
	f <- poisson_glmm_cold_start_fixture(41003L)
	d <- data.frame(y = f$y, x = f$X[, 2], g = factor(f$g))
	m <- suppressMessages(lme4::glmer(y ~ x + (1 | g), family = poisson,
		data = d, nAGQ = 25))
	r <- K("fast_poisson_glmm_cpp")(
		f$X, f$y, f$g, 0L,
		warm_start_params = c(0.4, 0.3, log(0.9)),
		smart_cold_start = FALSE,
		n_gh = 320L,
		optimization_alg = "newton"
	)
	p_fit <- c(as.numeric(r$b), as.numeric(r$log_sigma))
	p_glmer <- c(unname(lme4::fixef(m)),
		log(as.data.frame(lme4::VarCorr(m))$sdcor[1L]))
	ref_nll <- exact_nll(p_glmer, f)

	expect_true(r$converged)
	expect_equal(as.numeric(r$b), unname(lme4::fixef(m)), tolerance = 2e-2)
	expect_equal(as.numeric(r$log_sigma), p_glmer[3L], tolerance = 2e-2)
	expect_equal(as.numeric(r$neg_loglik), exact_nll(p_fit, f), tolerance = 1e-6)
	expect_lte(exact_nll(p_fit, f), ref_nll + 1e-4)
})

test_that("Poisson GLMM cold starts on rescaled pairs reach the same quadrature likelihood", {
	# TODO-125: both stressed designs used to land about 0.76 NLL units
	# above the 60-node optimum, despite returning converged = TRUE.
	# DECISION-v1.1.0-TODO-324a: the kernel's rule is now adaptive Gauss-Hermite, so the reference likelihood is the
	# R adaptive rule (helper-poisson-weibull-adaptive-quadrature-reference.R) at 20 nodes, converged to ~1e-9 at this
	# pair SD; it used to be the plain 60-node rule (statmod::gauss.quad.prob).
	set.seed(305L)
	G <- 80L
	g <- rep(seq_len(G), each = 2L)
	treatment <- rep(0:1, G)
	x <- rnorm(2L * G)
	u <- rnorm(G, sd = 0.7)[g]
	y <- rpois(length(g), exp(0.3 + 0.4 * treatment + 0.3 * x + u))
	X <- cbind(1, treatment, as.numeric(scale(x)))
	fixed_nll <- function(par) pw_poisson_adaptive_neg_loglik(X, as.numeric(y), g, par, 20L)
	ref <- lapply(c(-1, -0.3, 0.2), function(z) {
		optim(c(0.3, 0.4, 0.3, z), fixed_nll, method = "BFGS", control = list(reltol = 1e-12))
	})
	ref <- ref[[which.min(vapply(ref, `[[`, 0, "value"))]]
	expect_equal(ref$convergence, 0L)
	ref_vcov <- solve(optimHess(ref$par, fixed_nll))
	age <- 40 + 6 * x
	for (z in list(age * 1000, age + 1e5)) {
		Z <- cbind(1, treatment, z)
		fit <- K("fast_poisson_glmm_cpp")(Z, y, g, 1L, n_gh = 60L)
		expect_true(fit$converged)
		expect_lt(abs(fit$neg_loglik - ref$value), 1e-4)
		expect_lt(abs(fit$log_sigma - ref$par[4L]), 1e-3)
		expect_lt(max(abs(drop(Z %*% fit$b - X %*% ref$par[1:3]))), 2e-3)
		expect_equal(fit$ssq_b_T, ref_vcov[2L, 2L], tolerance = 1e-4)

		# The observed treatment and log sigma remain feasible under this null
		# constraint. Warm curvature and coefficients use the original basis.
		warm <- K("fast_poisson_glmm_cpp")(Z, y, g, 1L, n_gh = 60L,
			warm_start_params = c(fit$b, fit$log_sigma), warm_start_fisher_info = fit$fisher_information,
			fixed_idx = 2L, fixed_values = fit$b[2L], optimization_alg = "newton")
		expect_true(warm$converged)
		expect_identical(warm$b[2L], fit$b[2L])
		expect_lt(abs(warm$neg_loglik - ref$value), 1e-4)
		expect_true(all(is.na(warm$vcov[2L, ])))
	}
})

test_that("ssq_b_T is vcov[j_T + 1, j_T + 1] for a 0-based j_T, and NaN for an out-of-range index", {
	f <- fx()
	r <- K("fast_poisson_glmm_cpp")(f$X, f$y, f$g, 1L)
	expect_equal(r$ssq_b_T, r$vcov[2, 2])
	r0 <- K("fast_poisson_glmm_cpp")(f$X, f$y, f$g, 0L)
	expect_equal(r0$ssq_b_T, r0$vcov[1, 1])
	expect_true(is.nan(K("fast_poisson_glmm_cpp")(f$X, f$y, f$g, 2L)$ssq_b_T))
	expect_true(all(is.finite(diag(r$vcov))) && all(diag(r$vcov) > 0))
})

test_that("the adaptive rule is converged at 10 nodes on this fixture (the plain rule moved the intercept by ~0.07 at 20)", {
	# DECISION-v1.1.0-TODO-324a: with the old plain rule the intercept error was > 0.05 at 10 nodes and < 0.005 only
	# at 80; centred at each group's conditional mode, 10 nodes already agree with 160 to ~1e-6.
	f <- fx()
	fit <- function(ng) as.numeric(K("fast_poisson_glmm_cpp")(f$X, f$y, f$g, 1L, n_gh = ng)$b)
	ref <- fit(160L)
	expect_lt(abs(fit(10L)[1] - ref[1]), 1e-4)
	expect_lt(abs(fit(80L)[1] - ref[1]), 1e-5)
})
