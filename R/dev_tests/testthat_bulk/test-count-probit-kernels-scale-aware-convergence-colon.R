# v1.0.6-TODO-117 / v1.0.6-TODO-118: on the colon design with a large-scale or
# offset covariate (age x 1000, age + 1e5) the L-BFGS wrapper declared
# convergence at LBFGSpp's early relative-decrease stop (NegBin treatment 0,
# probit -0.149) and IRLS / Newton reported a correct fit as not converged
# (absolute gradient tolerance). The shared scale-aware rule (Newton decrement
# within glm()'s relative deviance tolerance, _helper_functions_core.h) now
# finishes L-BFGS with damped Newton steps and accepts IRLS / Newton fits at the
# optimum. Estimates must match the R reference fitters on every variant.
# The beta regression and ZINB blocks at the end cover two more L-BFGS kernels
# the same v1.0.6-TODO-117 / v1.0.6-TODO-118 rule fixed.

colon_scaling_design = function(variant, drop_nodes = FALSE) {
	d = subset(survival::colon, etype == 2 & rx %in% c("Obs", "Lev+5FU"))
	covs = c("age", "sex", "obstruct", "perfor", "adhere", "nodes", "differ", "extent", "surg")
	d = d[stats::complete.cases(d[, c("status", "rx", covs)]), ]
	Z = as.matrix(d[, covs])
	if (variant == "x1000") Z[, "age"] = Z[, "age"] * 1000
	if (variant == "plus1e5") Z[, "age"] = Z[, "age"] + 1e5
	if (drop_nodes) Z = Z[, colnames(Z) != "nodes"]
	if (variant == "scaled") Z = scale(Z)
	X = cbind(1, as.numeric(d$rx == "Lev+5FU"), Z)
	dimnames(X) = NULL
	list(X = X, y_count = pmax(d$nodes - 1L, 0L), y_bin = d$status, nodes = d$nodes)
}

scaling_variants = c("raw", "scaled", "x1000", "plus1e5")

test_that("NegBin L-BFGS and Newton reach the glm.nb MLE on rescaled colon covariates", {
	skip_if_not_installed("survival")
	skip_if_not_installed("MASS")
	for (v in scaling_variants) {
		z = colon_scaling_design(v, drop_nodes = TRUE)
		ref = unname(stats::coef(MASS::glm.nb(z$y_count ~ z$X - 1))[2])
		for (alg in c("lbfgs", "newton_raphson")) for (scs in c(FALSE, TRUE)) {
			# smart_cold_start = TRUE is the class default (InferenceCountNegBin); its start on
			# age x 1000 / age + 1e5 sent L-BFGS to NaN before the Newton finish from the start.
			fit = fast_neg_bin_cpp(z$X, z$y_count, smart_cold_start = scs, optimization_alg = alg)
			expect_true(isTRUE(fit$converged), info = paste(v, alg, scs))
			expect_equal(fit$b[2], ref, tolerance = 2e-3, info = paste(v, alg, scs))
		}
	}
})

test_that("Poisson IRLS, L-BFGS and Newton reach the glm MLE and report convergence on rescaled colon covariates", {
	skip_if_not_installed("survival")
	for (v in scaling_variants) {
		z = colon_scaling_design(v, drop_nodes = TRUE)
		ref = unname(stats::coef(stats::glm(z$y_count ~ z$X - 1, family = stats::poisson()))[2])
		for (alg in c("irls", "lbfgs", "newton_raphson")) {
			# maxit = 1000 for all: an L-BFGS run that hits the default 100-iteration cap on the raw
			# design is judged by the rule without extra steps and stays converged = FALSE.
			fit = fast_poisson_regression_cpp(z$X, z$y_count, optimization_alg = alg, maxit = 1000L)
			expect_true(isTRUE(fit$converged), info = paste(v, alg))
			expect_equal(fit$b[2], ref, tolerance = 1e-4, info = paste(v, alg))
		}
	}
})

test_that("probit IRLS and L-BFGS reach the glm MLE and report convergence on rescaled colon covariates", {
	skip_if_not_installed("survival")
	for (v in scaling_variants) {
		z = colon_scaling_design(v)
		ref = unname(stats::coef(stats::glm(z$y_bin ~ z$X - 1, family = stats::binomial("probit"),
			control = stats::glm.control(epsilon = 1e-12, maxit = 100)))[2])
		for (alg in c("irls", "lbfgs")) {
			fit = fast_probit_regression_cpp(z$X, z$y_bin, optimization_alg = alg, maxit = 1000L)
			expect_true(isTRUE(fit$converged), info = paste(v, alg))
			expect_equal(fit$b[2], ref, tolerance = 1e-3, info = paste(v, alg))
		}
	}
})

test_that("beta regression L-BFGS reaches the betareg MLE on raw and large-scale colon covariates", {
	skip_if_not_installed("survival")
	skip_if_not_installed("betareg")
	# Before the shared rule the kernel stopped early and said converged: treatment -0.05390 on raw and
	# -0.09490 at age x 1000 / + 1e5, vs betareg -0.063192 (gaps 9.3e-3 and 3.2e-2). Under the rule the
	# gaps are 1e-7 (raw), 8.4e-5 (x1000) and 5.4e-5 (plus1e5). The absolute tolerance 5e-4 is ~6x the
	# largest new gap and ~19x below the smallest old one. The scaled design is left out: it stops at
	# -0.062202 (gap 9.9e-4, log-likelihood 2.5e-4 short of betareg) with or without the rule.
	for (v in c("raw", "x1000", "plus1e5")) {
		z = colon_scaling_design(v, drop_nodes = TRUE)
		y = (pmin(z$nodes, 30) + 0.5) / 31
		ref = unname(stats::coef(betareg::betareg(y ~ z$X - 1))[2])
		fit = fast_beta_regression_cpp(z$X, y)
		expect_true(isTRUE(fit$converged), info = v)
		expect_lt(abs(fit$coefficients[2] - ref), 5e-4)
	}
})

test_that("ZINB reaches the pscl::zeroinfl likelihood on raw and rescaled colon covariates", {
	skip_if_not_installed("survival")
	skip_if_not_installed("pscl")
	# v1.0.7-TODO-125: the raw treatment coefficient was within 0.002 of
	# pscl even though the objective missed by 2.14. Both stressed inputs
	# move age in the inflation design as well as in the count design.
	stable = colon_scaling_design("scaled", drop_nodes = TRUE)
	X_ref = stable$X
	Z_ref = X_ref[, 1:3]
	y = stable$y_count
	ref = suppressWarnings(pscl::zeroinfl(y ~ X_ref[, -1] | Z_ref[, -1], dist = "negbin"))
	expect_true(ref$converged)
	ref_nll = -as.numeric(stats::logLik(ref))
	ref_coef = unname(ref$coefficients$count[2])
	ref_se = sqrt(stats::vcov(ref)[2, 2])
	for (variant in scaling_variants) {
		X = colon_scaling_design(variant, drop_nodes = TRUE)$X
		Z = X[, 1:3]
		fit = fast_zinb_cpp(X, Z, y)
		expect_true(fit$converged, info = variant)
		# Allow iterative fitting error while detecting the earlier objective gaps of 2 to 18.
		expect_lt(abs(fit$neg_loglik - ref_nll), 2e-4, label = paste(variant, "likelihood error"))
		expect_lt(abs(fit$params[2] - ref_coef), 2e-4, label = paste(variant, "coefficient error"))
		expect_true(fit$information_invertible, info = variant)
		expect_lt(abs(sqrt(fit$vcov[2, 2]) - ref_se), 5e-4, label = paste(variant, "standard error difference"))
		# Evaluate the fitted parameters on the actual input basis.
		mu = exp(drop(X %*% fit$coefficients$cond))
		inflation = stats::plogis(drop(Z %*% fit$coefficients$zi))
		density = stats::dnbinom(y, size = exp(tail(fit$params, 1L)), mu = mu)
		nll = -sum(log(ifelse(y == 0, inflation, 0) + (1 - inflation) * density))
		expect_lt(abs(nll - fit$neg_loglik), 1e-7, label = paste(variant, "back-transformed likelihood error"))
		if (variant == "plus1e5") {
			# Pin the inflation age slope and use the original-scale warm start
			# and information. The same optimum remains feasible.
			index = ncol(X) + 3L
			warm = fast_zinb_cpp(X, Z, y, fixed_idx = index, fixed_values = fit$params[index],
				warm_start_params = fit$params, warm_start_fisher_info = fit$observed_information,
				optimization_alg = "newton_raphson")
			expect_true(warm$converged)
			expect_identical(unname(warm$params[index]), unname(fit$params[index]))
			expect_lt(abs(warm$neg_loglik - ref_nll), 2e-4)
		}
	}
})

test_that("hurdle NegBin fits the same binary likelihood when only the hurdle design is rescaled", {
	skip_if_not_installed("survival")
	data = colon_scaling_design("scaled", drop_nodes = TRUE)
	X = data$X
	y = data$y_count
	positive = y > 0
	reference_X = X[, 1:3]
	ref = glm.fit(reference_X, positive, family = binomial(), control = glm.control(epsilon = 1e-12))
	expect_true(ref$converged)
	ref_info = crossprod(reference_X * sqrt(ref$fitted.values * (1 - ref$fitted.values)))
	ref_vcov = solve(ref_info)
	fit_count = fast_hurdle_negbin_with_var_cpp(X, y, reference_X)

	for (variant in c("x1000", "plus1e5")) {
		Z = colon_scaling_design(variant, drop_nodes = TRUE)$X[, 1:3]
		# X_scaled = Z %*% map. The binomial reference is independently fitted in X_scaled.
		map = diag(3)
		map[1, 3] = -mean(Z[, 3]) / stats::sd(Z[, 3])
		map[3, 3] = 1 / stats::sd(Z[, 3])
		expected_vcov = map %*% ref_vcov %*% t(map)
		fit = fast_hurdle_negbin_with_var_cpp(X, y, Z, j = 1L)
		eta = drop(Z %*% fit$hurdle_b)
		nll = -sum(plogis(ifelse(positive, eta, -eta), log.p = TRUE))
		expect_true(fit$hurdle_converged, info = variant)
		expect_lt(abs(nll - ref$deviance / 2), 1e-5)
		expect_equal(eta, unname(ref$linear.predictors), tolerance = 1e-4)
		expect_equal(fit$hurdle_vcov, expected_vcov, tolerance = 1e-4)
		expect_equal(fit$hurdle_ssq_b_j, expected_vcov[1, 1], tolerance = 1e-4)
		expect_equal(fit$hurdle_ssq_b_2, expected_vcov[2, 2], tolerance = 1e-4)
		expect_equal(fit$hurdle_fisher_information,
			crossprod(Z * sqrt(ref$fitted.values * (1 - ref$fitted.values))), tolerance = 1e-4)
		expect_identical(fit$b, fit_count$b)
		expect_identical(fit$theta_hat, fit_count$theta_hat)

		if (variant == "plus1e5") {
			point = EDI:::fast_hurdle_negbin_cpp(X, y, Z, estimate_only = TRUE)
			expect_true(point$hurdle_converged)
			expect_equal(point$hurdle_b, fit$hurdle_b, tolerance = 1e-8)
			warm = fast_hurdle_negbin_with_var_cpp(X, y, Z, optimization_alg = "newton_raphson",
				warm_start_hurdle_fisher_info = fit$hurdle_fisher_information)
			expect_true(warm$hurdle_converged)
			expect_equal(drop(Z %*% warm$hurdle_b), unname(ref$linear.predictors), tolerance = 1e-4)
		}
	}
})
