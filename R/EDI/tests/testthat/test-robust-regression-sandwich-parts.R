# v1.1.0-TODO-294 TODO-19 (hc_sandwich_standard_errors_all_classes.md, plan TODO-19): fast_robust_regression_cpp()
# returns `sandwich_parts`, the M-estimator sandwich pieces at its coefficients b and scale s (held fixed):
# scores x_i psi(r_i / s), psi, psi', the bread (X' diag(psi') X / s)^-1 and sandwich's |psi'| bread.
#
# 1. Huber ("M"): EDI's fit and MASS::rlm(method = "M", scale.est = "MAD") are run to a tight tolerance, so they
#    reach the same fixed point; the scores equal sandwich::estfun(), the bread sandwich::bread() / n, and the
#    engine's HC0 on the parts sandwich::sandwich(), to 1e-8. HC1 = HC0 n / (n - p).
# 2. Bisquare ("MM"): EDI's fast-S search and MASS::lqs's random S search need not land on the same S scale to
#    1e-8, so EDI's MM fit is compared with MASS::rlm(method = "MM") only loosely, and the parts are checked
#    exactly against (a) the analytic formulas at EDI's own b and s and (b) sandwich's own estfun / bread / sandwich
#    applied to the rlm MM object with EDI's coefficients, residuals and scale put in. The data have units in the
#    bisquare's descending zone (psi' < 0), so `bread` (signed psi', the M-estimator bread) and
#    `bread_abs_psi_prime` (sandwich 3.1.1's |psi'| form) differ there, and each is pinned to its own reference.
# 3. The scores sum to ~0 at the fitted solution (the estimating equation), for both methods.
# 4. Fixed coefficients: the parts cover the free columns only (`param_idx`).
# 5. The classes cache the fit with its parts (InferenceContinRobustRegr, InferenceContinKKRobustRegrOneLik)
#    without changing their own SE.

edi_ns = asNamespace("EDI")
K = function(name) get(name, envir = edi_ns, inherits = FALSE)

robust_sandwich_data = function(n = 80L, seed = 20261216) {
	set.seed(seed)
	x1 = rnorm(n)
	x2 = rbinom(n, 1, 0.5)
	X = cbind("(Intercept)" = 1, x1 = x1, x2 = x2)
	# heteroskedastic heavy-tailed errors plus a few outliers
	y = as.numeric(X %*% c(1, 0.5, -1) + (0.5 + abs(x1)) * rt(n, df = 3))
	y[c(3L, 17L, 41L)] = y[c(3L, 17L, 41L)] + c(9, -12, 15)
	list(X = X, y = y, df = data.frame(y = y, x1 = x1, x2 = x2))
}

psi_ref = function(u, method, c = if (method == "M") 1.345 else 4.685) {
	# MASS::psi.*(u) returns the weight psi(u) / u
	if (method == "M") MASS::psi.huber(u, k = c) * u else MASS::psi.bisquare(u, c = c) * u
}
psi_prime_ref = function(u, method, c = if (method == "M") 1.345 else 4.685) {
	as.numeric(if (method == "M") MASS::psi.huber(u, k = c, deriv = 1) else MASS::psi.bisquare(u, c = c, deriv = 1))
}

engine_hc = function(sp, type) K("hc_meat_cpp")(scores = sp$scores, resid = NULL, Xw = NULL, bread = sp$bread, type = type)$vcov

check_parts_formula = function(fit, X, y, method) {
	sp = fit$sandwich_parts
	b = as.numeric(fit$coefficients)
	s = fit$scale
	r = as.numeric(y - X %*% b)
	u = r / s
	psi = psi_ref(u, method)
	psip = psi_prime_ref(u, method)
	expect_identical(sp$method, method)
	expect_identical(sp$psi_function, if (method == "M") "huber" else "bisquare")
	expect_equal(sp$scale, s)
	expect_equal(as.numeric(sp$param_idx), seq_len(ncol(X)))
	expect_equal(as.numeric(sp$residuals), r, tolerance = 1e-12)
	expect_equal(as.numeric(sp$u), u, tolerance = 1e-12)
	expect_equal(as.numeric(sp$psi), psi, tolerance = 1e-12)
	expect_equal(as.numeric(sp$psi_prime), psip, tolerance = 1e-12)
	expect_equal(unname(sp$scores), unname(X * psi), tolerance = 1e-12)
	info = crossprod(X, X * psip) / s
	expect_equal(unname(sp$information), unname(info), tolerance = 1e-12)
	expect_equal(unname(sp$bread), unname(solve(info)), tolerance = 1e-10)
	expect_equal(unname(sp$bread_abs_psi_prime), unname(solve(crossprod(X, X * abs(psip)) / s)), tolerance = 1e-10)
	invisible(sp)
}

test_that("Huber M fit: sandwich_parts match sandwich::estfun / bread / sandwich on MASS::rlm", {
	skip_if_not_installed("MASS")
	skip_if_not_installed("sandwich")
	d = robust_sandwich_data()
	n = nrow(d$X)
	p = ncol(d$X)
	fit = K("fast_robust_regression_cpp")(d$X, d$y, method = "M", maxit = 500L, tol = 1e-13)
	expect_true(isTRUE(fit$converged))
	sp = check_parts_formula(fit, d$X, d$y, "M")

	ref = MASS::rlm(y ~ x1 + x2, data = d$df, method = "M", psi = MASS::psi.huber, scale.est = "MAD",
		maxit = 500L, acc = 1e-13)
	expect_true(isTRUE(ref$converged))
	# Same start (least squares), same scale update, same fixed point: the fits agree to rounding.
	expect_equal(as.numeric(fit$coefficients), unname(coef(ref)), tolerance = 1e-10)
	expect_equal(fit$scale, ref$s, tolerance = 1e-10)

	expect_equal(unname(sp$scores), unname(sandwich::estfun(ref)), tolerance = 1e-8)
	expect_equal(unname(sp$bread), unname(sandwich::bread(ref) / n), tolerance = 1e-8)
	# Huber: psi' is 0 / 1, so the signed and |psi'| breads coincide
	expect_equal(sp$bread_abs_psi_prime, sp$bread, tolerance = 1e-14)
	V0 = engine_hc(sp, "HC0")
	expect_equal(unname(V0), unname(sandwich::sandwich(ref)), tolerance = 1e-8)
	expect_equal(unname(engine_hc(sp, "HC1")), unname(V0 * n / (n - p)), tolerance = 1e-12)
	expect_equal(unname(engine_hc(sp, "HC1")), unname(sandwich::sandwich(ref, adjust = TRUE)), tolerance = 1e-8)
	# HC0 is B (S'S) B
	expect_equal(unname(V0), unname(sp$bread %*% crossprod(sp$scores) %*% sp$bread), tolerance = 1e-12)
	# no hat matrix: the leverage types are refused
	expect_error(engine_hc(sp, "HC2"))
})

test_that("bisquare MM fit: sandwich_parts match the formulas and sandwich at EDI's solution", {
	skip_if_not_installed("MASS")
	skip_if_not_installed("sandwich")
	d = robust_sandwich_data()
	n = nrow(d$X)
	fit = K("fast_robust_regression_cpp")(d$X, d$y, method = "MM", maxit = 500L, tol = 1e-13)
	expect_true(isTRUE(fit$converged))
	sp = check_parts_formula(fit, d$X, d$y, "MM")
	# the data reach the bisquare's descending zone (psi' < 0), so the two breads differ
	expect_true(any(sp$psi_prime < 0))
	expect_gt(max(abs(sp$bread - sp$bread_abs_psi_prime)), 1e-6)

	set.seed(1)
	ref = MASS::rlm(y ~ x1 + x2, data = d$df, method = "MM", maxit = 500L, acc = 1e-13)
	# Loose: MASS::lqs's random S search and EDI's fast-S search agree on the S scale only to the search's
	# precision, not 1e-8 (the MM coefficients follow the scale).
	expect_equal(as.numeric(fit$coefficients), unname(coef(ref)), tolerance = 1e-2)
	expect_equal(fit$scale, ref$s, tolerance = 1e-2)

	# sandwich's own estfun / bread / sandwich at EDI's solution: the rlm object with EDI's coefficients,
	# residuals and scale put in (the bisquare psi and the model matrix stay rlm's).
	at_edi = ref
	at_edi$coefficients = stats::setNames(as.numeric(fit$coefficients), names(coef(ref)))
	at_edi$residuals = stats::setNames(as.numeric(sp$residuals), names(ref$residuals))
	at_edi$s = fit$scale
	expect_equal(unname(sp$scores), unname(sandwich::estfun(at_edi)), tolerance = 1e-10)
	expect_equal(unname(sp$bread_abs_psi_prime), unname(sandwich::bread(at_edi) / n), tolerance = 1e-10)
	V_abs = K("hc_meat_cpp")(scores = sp$scores, resid = NULL, Xw = NULL, bread = sp$bread_abs_psi_prime,
		type = "HC0")$vcov
	expect_equal(unname(V_abs), unname(sandwich::sandwich(at_edi)), tolerance = 1e-10)
	# the signed bread gives the analytic M-estimator sandwich s^2 (X'DX)^-1 (sum psi^2 x x') (X'DX)^-1
	XtDX_inv = solve(crossprod(d$X, d$X * as.numeric(sp$psi_prime)))
	V_analytic = fit$scale^2 * XtDX_inv %*% crossprod(d$X * as.numeric(sp$psi)) %*% XtDX_inv
	expect_equal(unname(engine_hc(sp, "HC0")), unname(V_analytic), tolerance = 1e-10)
	# and, against rlm's own MM fit, the HC0 is close (loose, as the fits are)
	expect_equal(unname(V_abs), unname(sandwich::sandwich(ref)), tolerance = 5e-2)
})

test_that("the scores sum to zero at the fitted solution", {
	d = robust_sandwich_data()
	for (method in c("M", "MM")) {
		fit = K("fast_robust_regression_cpp")(d$X, d$y, method = method, maxit = 500L, tol = 1e-13)
		expect_true(isTRUE(fit$converged))
		S = fit$sandwich_parts$scores
		# relative to the size of the per-unit scores; the IRLS stops at a relative change of 1e-13
		expect_lt(max(abs(colSums(S))) / max(abs(S)), 1e-8, label = paste(method, "score sum"))
	}
})

test_that("with a fixed coefficient the parts cover the free columns", {
	d = robust_sandwich_data()
	fit = K("fast_robust_regression_cpp")(d$X, d$y, method = "M", fixed_idx = 3L, fixed_values = -1,
		maxit = 500L, tol = 1e-13)
	sp = fit$sandwich_parts
	expect_equal(as.numeric(sp$param_idx), c(1, 2))
	expect_equal(dim(sp$scores), c(nrow(d$X), 2L))
	expect_equal(dim(sp$bread), c(2L, 2L))
	r = as.numeric(d$y - d$X %*% as.numeric(fit$coefficients))
	expect_equal(unname(sp$scores), unname(d$X[, 1:2] * psi_ref(r / fit$scale, "M")), tolerance = 1e-12)
	expect_lt(max(abs(colSums(sp$scores))) / max(abs(sp$scores)), 1e-8)
	# estimate_only fits carry no parts
	expect_null(K("fast_robust_regression_cpp")(d$X, d$y, method = "M", estimate_only = TRUE)$sandwich_parts)
})

test_that("the robust-regression classes cache their fit's sandwich_parts and keep their own SE", {
	set.seed(20261216)
	n = 60L
	des = DesignSeqOneByOneBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	priv_d = des$.__enclos_env__$private
	y = 1 + 0.7 * priv_d$w + 0.4 * as.numeric(priv_d$X[, 1]) + rt(n, df = 3)
	y[c(2L, 9L)] = y[c(2L, 9L)] + c(10, -8)
	des$add_all_subject_responses(y)
	for (method in c("M", "MM")) {
		inf = InferenceContinRobustRegr$new(des, method = method)
		inf$compute_estimate()
		priv = inf$.__enclos_env__$private
		se = priv$get_standard_error()
		mod = priv$cached_values$robust_regr_mod
		expect_false(is.null(mod$sandwich_parts), label = paste(method, "cached parts"))
		expect_identical(mod$j_treat, 2L)
		expect_equal(se, sqrt(mod$ssq_b_j))
		sp = mod$sandwich_parts
		expect_equal(nrow(sp$scores), n)
		expect_equal(as.numeric(mod$coefficients)[mod$j_treat], inf$compute_estimate())
		expect_lt(max(abs(colSums(sp$scores))) / max(abs(sp$scores)), 1e-4)
	}

	n_pairs = 20L
	n_single = 12L
	n = 2L * n_pairs + n_single
	des = DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	priv_d = des$.__enclos_env__$private
	priv_d$m = c(rep(seq_len(n_pairs), each = 2L), rep(0L, n_single))
	priv_d$w[seq(2L, 2L * n_pairs, 2L)] = 1 - priv_d$w[seq(1L, 2L * n_pairs, 2L)]
	y = 0.4 - 0.5 * priv_d$w + 0.3 * as.numeric(priv_d$X[, 1]) + 0.5 * rt(n, df = 4)
	y[1:2] = y[1:2] + 12
	des$add_all_subject_responses(y)
	inf = InferenceContinKKRobustRegrOneLik$new(des, method = "M")
	inf$compute_estimate()
	priv = inf$.__enclos_env__$private
	se = priv$get_standard_error()
	mod = priv$cached_values$robust_regr_mod
	expect_false(is.null(mod$sandwich_parts))
	expect_equal(se, sqrt(mod$ssq_b_j))
	sp = mod$sandwich_parts
	# one row per matched-pair difference and per reservoir unit
	expect_equal(nrow(sp$scores), nrow(sp$X))
	expect_equal(as.numeric(mod$coefficients)[mod$j_treat], inf$compute_estimate())
	expect_equal(unname(sp$scores), unname(sp$X[, as.integer(sp$param_idx), drop = FALSE] * as.numeric(sp$psi)),
		tolerance = 1e-12)
})
