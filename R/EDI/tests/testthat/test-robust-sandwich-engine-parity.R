# v1.1.0-TODO-294 TODO-13 (plan new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md):
# parity of the shared C++ sandwich engine hc_meat_cpp() (src/robust_sandwich_engine.cpp) with
# sandwich::vcovHC / vcovCL, clubSandwich::vcovCR / coef_test and dfadjust::dfadjustSE, and of its
# C++ ports that replaced the old R helpers (OLS/Lin CR2, RiskDiff/Poisson HC0).
#
# The engine is new in v1.1.0: until the package is rebuilt with it, EDI:::hc_meat_cpp does not
# exist and every test here skips.

edi_ns = asNamespace("EDI")
hc_meat = get0("hc_meat_cpp", envir = edi_ns, inherits = FALSE)

skip_without_engine = function() {
	if (is.null(hc_meat)) skip("hc_meat_cpp is not in the installed EDI yet (rebuild needed)")
}

rel_err = function(a, b) max(abs(as.matrix(a) - as.matrix(b))) / max(abs(as.matrix(b)))

# Heteroskedastic continuous data, n = 40, p = 3, one high-leverage point (so HC4 / HC4m / HC5
# differ from HC3), and G = 8 clusters of unequal sizes.
make_sandwich_data = function() {
	set.seed(20261203)
	n = 40L
	x1 = rnorm(n)
	x1[n] = 6
	x2 = rbinom(n, 1, 0.5)
	y = 1 + 0.8 * x1 - 0.5 * x2 + rnorm(n) * (0.5 + abs(x1))
	cl = rep(seq_len(8L), times = c(2L, 3L, 4L, 5L, 6L, 6L, 7L, 7L))
	z = rnorm(8L)[cl] # cluster-level covariate
	ybin = rbinom(n, 1, plogis(-0.3 + 0.7 * x1 - 0.6 * x2))
	data.frame(y = y, ybin = ybin, x1 = x1, x2 = x2, z = z, cl = cl)
}

# OLS: Xw = X, whitened residual = raw residual, theta = 1, unweighted_ols = TRUE (so df_imbens_kolesar is computed)
lm_engine = function(fit, type, cluster = NULL, contrast = NULL, df_type = "bell_mccaffrey") {
	X = model.matrix(fit)
	hc_meat(NULL, as.numeric(residuals(fit)), X, solve(crossprod(X)), type,
		cluster_ids = cluster, contrast = contrast, theta = rep(1, nrow(X)), df_type = df_type,
		unweighted_ols = TRUE, warn = FALSE)
}

lm_engine_warn = function(fit, type) {
	X = model.matrix(fit)
	hc_meat(NULL, as.numeric(residuals(fit)), X, solve(crossprod(X)), type)
}

# GLM: Xw = W^1/2 X, whitened working residual sqrt(w) * working residual = (y - mu) / sqrt(V(mu)),
# theta = V(mu) / prior weight (clubSandwich's targetVariance.glm).
# recompute = TRUE rebuilds the weights and residuals from the fitted values (as clubSandwich does) instead of using
# the working weights glm() stored at its last IRLS step, which lag the final coefficients by one step
# (sandwich::vcovHC / vcovCL use the stored ones).
glm_engine = function(fit, type, cluster = NULL, contrast = NULL, return_adjustments = FALSE, recompute = FALSE) {
	X = model.matrix(fit)
	mu = fitted(fit)
	theta = fit$family$variance(mu) / weights(fit, "prior")
	if (recompute) {
		w = fit$family$mu.eta(fit$linear.predictors)^2 / theta
		r = (fit$y - mu) / sqrt(theta)
	} else {
		w = weights(fit, "working")
		r = sqrt(w) * residuals(fit, "working")
	}
	bread = summary(fit)$cov.unscaled # clubSandwich and sandwich both take the stored bread
	hc_meat(NULL, r, sqrt(w) * X, bread, type,
		cluster_ids = cluster, contrast = contrast, theta = theta, return_adjustments = return_adjustments,
		warn = FALSE)
}

# clubSandwich comparisons also use a tightly converged fit.
tight_glm = function(formula, data, family) {
	glm(formula, data = data, family = family, control = glm.control(epsilon = 1e-14, maxit = 100))
}

# Hand-coded whitened CR2 (CR2a) and its working-independence Satterthwaite df, dense, for reference.
psqrt_inv = function(M) {
	M = (M + t(M)) / 2
	E = eigen(M, symmetric = TRUE)
	keep = E$values > 1e-10 * max(1, max(E$values))
	E$vectors[, keep, drop = FALSE] %*% (t(E$vectors[, keep, drop = FALSE]) / sqrt(E$values[keep]))
}
cr2a_reference = function(Xw, r, B, cl, j) {
	n = nrow(Xw)
	meat = matrix(0, ncol(Xw), ncol(Xw))
	Bc = B[, j]
	H = Xw %*% B %*% t(Xw)
	U = NULL
	for (g in unique(cl)) {
		i = which(cl == g)
		A = psqrt_inv(diag(length(i)) - H[i, i, drop = FALSE])
		s = t(Xw[i, , drop = FALSE]) %*% A %*% r[i]
		meat = meat + s %*% t(s)
		wg = A %*% (Xw[i, , drop = FALSE] %*% Bc)
		ug = numeric(n)
		ug[i] = wg
		U = cbind(U, ug - as.numeric(H %*% ug))
	}
	K = crossprod(U)
	list(vcov = B %*% meat %*% B, df = sum(diag(K))^2 / sum(K^2))
}

hc_types = c("HC0", "HC1", "HC2", "HC3", "HC4", "HC4m", "HC5")

test_that("every HC type on lm matches sandwich::vcovHC", {
	skip_without_engine()
	skip_if_not_installed("sandwich")
	d = make_sandwich_data()
	fit = lm(y ~ x1 + x2, data = d)
	for (type in hc_types) {
		expect_lt(rel_err(lm_engine(fit, type)$vcov, sandwich::vcovHC(fit, type = type)), 1e-8)
	}
	# the high-leverage point makes the HC4-family differ from HC3
	expect_gt(rel_err(lm_engine(fit, "HC4")$vcov, lm_engine(fit, "HC3")$vcov), 1e-3)
})

test_that("every HC type on a logistic glm matches sandwich::vcovHC (weighted hat matrix)", {
	skip_without_engine()
	skip_if_not_installed("sandwich")
	d = make_sandwich_data()
	fit = glm(ybin ~ x1 + x2, data = d, family = binomial())
	for (type in hc_types) {
		expect_lt(rel_err(glm_engine(fit, type)$vcov, sandwich::vcovHC(fit, type = type)), 1e-8)
	}
})

test_that("CR0a / CR0b / CR1 match sandwich::vcovCL; CR1 is the G/(G-1)(n-1)/(n-p) convention", {
	skip_without_engine()
	skip_if_not_installed("sandwich")
	d = make_sandwich_data()
	fit = lm(y ~ x1 + x2, data = d)
	gfit = glm(ybin ~ x1 + x2, data = d, family = binomial())
	for (case in list(list(f = fit, eng = function(t) lm_engine(fit, t, d$cl)),
	                  list(f = gfit, eng = function(t) glm_engine(gfit, t, d$cl)))) {
		expect_lt(rel_err(case$eng("CR0a")$vcov,
			sandwich::vcovCL(case$f, cluster = d$cl, type = "HC0", cadjust = FALSE)), 1e-8)
		expect_lt(rel_err(case$eng("CR0b")$vcov, sandwich::vcovCL(case$f, cluster = d$cl, type = "HC0")), 1e-8)
		expect_lt(rel_err(case$eng("CR1")$vcov, sandwich::vcovCL(case$f, cluster = d$cl, type = "HC1")), 1e-8)
		expect_identical(case$eng("CR0")$vcov, case$eng("CR0a")$vcov)
		expect_identical(case$eng("CR0")$type, "CR0a")
		expect_identical(case$eng("CR0b")$type, "CR0b")
	}
	skip_if_not_installed("clubSandwich")
	expect_lt(rel_err(lm_engine(fit, "CR0a", d$cl)$vcov, as.matrix(clubSandwich::vcovCR(fit, cluster = d$cl, type = "CR0"))), 1e-8)
	tfit = tight_glm(ybin ~ x1 + x2, d, binomial())
	expect_lt(rel_err(glm_engine(tfit, "CR0a", d$cl, recompute = TRUE)$vcov, as.matrix(clubSandwich::vcovCR(tfit, cluster = d$cl, type = "CR0"))), 1e-8)
})

test_that("CR0a / CR1S / CR2a / CR2b / CR3 match clubSandwich::vcovCR on lm, incl. a cluster-level covariate and singular I - H_gg", {
	skip_without_engine()
	skip_if_not_installed("clubSandwich")
	d = make_sandwich_data()
	fits = list(
		plain = lm(y ~ x1 + x2, data = d),
		cluster_covariate = lm(y ~ x1 + x2 + z, data = d),
		# cluster fixed effects: every H_gg has an eigenvalue of 1 (Moore-Penrose path)
		cluster_fe = lm(y ~ x1 + x2 + factor(cl), data = d)
	)
	map = c(CR0a = "CR0", CR1 = "CR1S", CR2a = "CR2", CR2b = "CR2", CR3 = "CR3")
	for (nm in names(fits)) {
		fit = fits[[nm]]
		for (type in names(map)) {
			# clubSandwich's CR3 calls solve() on I - H_gg and errors when it is singular; the engine
			# uses the Moore-Penrose inverse there, so that cell has no reference.
			if (nm == "cluster_fe" && type == "CR3") next
			ref = as.matrix(clubSandwich::vcovCR(fit, cluster = d$cl, type = map[[type]]))
			expect_lt(rel_err(lm_engine(fit, type, d$cl)$vcov, ref), 1e-8, label = paste(nm, type))
		}
		# OLS (theta = 1): CR2a and CR2b are the same computation, and "CR2" is CR2b
		expect_identical(lm_engine(fit, "CR2a", d$cl)$vcov, lm_engine(fit, "CR2b", d$cl)$vcov)
		expect_identical(lm_engine(fit, "CR2", d$cl)$vcov, lm_engine(fit, "CR2b", d$cl)$vcov)
		expect_identical(lm_engine(fit, "CR2", d$cl)$type, "CR2b")
	}
	X = model.matrix(fits$cluster_fe)
	H11 = X[d$cl == 1, ] %*% solve(crossprod(X)) %*% t(X[d$cl == 1, ])
	expect_lt(min(eigen(diag(nrow(H11)) - H11, symmetric = TRUE)$values), 1e-10)
})

test_that("GLM CR2b (= CR2) matches clubSandwich::vcovCR and its Satterthwaite df (logit, Poisson)", {
	skip_without_engine()
	skip_if_not_installed("clubSandwich")
	d = make_sandwich_data()
	set.seed(11)
	d$cnt = rpois(nrow(d), exp(0.2 + 0.3 * d$x1 - 0.4 * d$x2))
	fits = list(logit = tight_glm(ybin ~ x1 + x2, d, binomial()), poisson = tight_glm(cnt ~ x1 + x2, d, poisson()))
	for (nm in names(fits)) {
		fit = fits[[nm]]
		ref = as.matrix(clubSandwich::vcovCR(fit, cluster = d$cl, type = "CR2"))
		# clubSandwich mixes glm()'s stored bread (from the last IRLS step's weights) with weights recomputed
		# from the final fit; that lag is ~1e-13 for the logit but ~1e-8 for the Poisson fit, hence its tolerance.
		tol = if (nm == "poisson") 1e-7 else 1e-8
		expect_lt(rel_err(glm_engine(fit, "CR2b", d$cl, recompute = TRUE)$vcov, ref), tol, label = nm)
		expect_identical(glm_engine(fit, "CR2", d$cl, recompute = TRUE)$vcov, glm_engine(fit, "CR2b", d$cl, recompute = TRUE)$vcov)
		# the two GLM conventions differ when V(mu) varies within clusters
		expect_gt(rel_err(glm_engine(fit, "CR2a", d$cl, recompute = TRUE)$vcov, ref), 1e-5)
		df_ref = clubSandwich::coef_test(fit, vcov = "CR2", cluster = d$cl, test = "Satterthwaite")$df_Satt
		df_eng = vapply(1:3, function(j) glm_engine(fit, "CR2b", d$cl, contrast = diag(3)[, j], recompute = TRUE)$df_bell_mccaffrey, numeric(1))
		expect_lt(max(abs(df_eng - df_ref) / df_ref), 1e-6, label = nm)
		expect_true(all(is.na(vapply(1:3, function(j) glm_engine(fit, "CR2b", d$cl, contrast = diag(3)[, j], recompute = TRUE)$df_imbens_kolesar, numeric(1)))))
	}
})

test_that("GLM CR2a matches the hand-coded whitened formula, vcov and df", {
	skip_without_engine()
	d = make_sandwich_data()
	fit = tight_glm(ybin ~ x1 + x2, d, binomial())
	X = model.matrix(fit)
	w = weights(fit, "working")
	Xw = sqrt(w) * X
	r = sqrt(w) * residuals(fit, "working")
	B = solve(crossprod(Xw))
	for (j in 1:3) {
		ref = cr2a_reference(Xw, r, B, d$cl, j)
		res = hc_meat(NULL, r, Xw, B, "CR2a", cluster_ids = d$cl, contrast = diag(3)[, j], warn = FALSE)
		expect_lt(rel_err(res$vcov, ref$vcov), 1e-10)
		expect_lt(abs(res$df_bell_mccaffrey - ref$df) / ref$df, 1e-10)
		expect_identical(res$type, "CR2a")
	}
})

test_that("CR2 differs from HC2 on paired data (the engine uses full H_gg blocks)", {
	skip_without_engine()
	set.seed(7)
	n = 30L
	pair = rep(seq_len(n / 2L), each = 2L)
	x = rnorm(n) + rnorm(n / 2L)[pair]
	w = rep(c(0, 1), n / 2L)
	y = 1 + w + x + rnorm(n / 2L)[pair] + rnorm(n)
	fit = lm(y ~ w + x)
	expect_gt(rel_err(lm_engine(fit, "CR2", pair)$vcov, lm_engine(fit, "HC2")$vcov), 1e-3)
})

test_that("Bell-McCaffrey df for HC2 matches dfadjust and clubSandwich (unit clusters); df_imbens_kolesar = df_bell_mccaffrey there", {
	skip_without_engine()
	d = make_sandwich_data()
	fit = lm(y ~ x1 + x2, data = d)
	k = ncol(model.matrix(fit))
	res = lapply(seq_len(k), function(j) lm_engine(fit, "HC2", contrast = diag(k)[, j]))
	df_bell_mccaffrey = vapply(res, `[[`, numeric(1), "df_bell_mccaffrey")
	expect_identical(vapply(res, `[[`, numeric(1), "df_imbens_kolesar"), df_bell_mccaffrey)
	if (requireNamespace("dfadjust", quietly = TRUE)) {
		# without clusters dfadjust uses working independence whatever IK is
		for (ik in c(TRUE, FALSE)) {
			ref = unname(dfadjust::dfadjustSE(fit, IK = ik)$coefficients[, "df"])
			expect_lt(max(abs(df_bell_mccaffrey - ref) / ref), 1e-6)
		}
	}
	if (requireNamespace("clubSandwich", quietly = TRUE)) {
		ref = clubSandwich::coef_test(fit, vcov = "CR2", cluster = seq_len(nrow(d)), test = "Satterthwaite")$df_Satt
		expect_lt(max(abs(df_bell_mccaffrey - ref) / ref), 1e-6)
	}
	if (!requireNamespace("dfadjust", quietly = TRUE) && !requireNamespace("clubSandwich", quietly = TRUE)) {
		skip("neither dfadjust nor clubSandwich is installed")
	}
})

test_that("CR2 df_bell_mccaffrey matches clubSandwich / dfadjust(IK = FALSE); df_imbens_kolesar matches dfadjust(IK = TRUE)", {
	skip_without_engine()
	d = make_sandwich_data()
	for (fit in list(lm(y ~ x1 + x2, data = d), lm(y ~ x1 + x2 + factor(cl), data = d))) {
		k = ncol(model.matrix(fit))
		for (type in c("CR2a", "CR2b")) {
			res = lapply(seq_len(k), function(j) lm_engine(fit, type, d$cl, contrast = diag(k)[, j]))
			df_bell_mccaffrey = vapply(res, `[[`, numeric(1), "df_bell_mccaffrey")
			df_imbens_kolesar = vapply(res, `[[`, numeric(1), "df_imbens_kolesar")
			expect_identical(vapply(res, `[[`, numeric(1), "df_bm"), df_bell_mccaffrey)
			expect_identical(lm_engine(fit, type, d$cl, contrast = diag(k)[, 2], df_type = "imbens_kolesar")$df_bm, df_imbens_kolesar[2])
			if (requireNamespace("clubSandwich", quietly = TRUE)) {
				ref = clubSandwich::coef_test(fit, vcov = "CR2", cluster = d$cl, test = "Satterthwaite")$df_Satt
				expect_lt(max(abs(df_bell_mccaffrey - ref) / ref), 1e-6)
			}
			if (requireNamespace("dfadjust", quietly = TRUE) && requireNamespace("collapse", quietly = TRUE)) {
				ref_a = unname(dfadjust::dfadjustSE(fit, clustervar = factor(d$cl), IK = FALSE)$coefficients[, "df"])
				expect_lt(max(abs(df_bell_mccaffrey - ref_a) / ref_a), 1e-6)
				ref_b = dfadjust::dfadjustSE(fit, clustervar = factor(d$cl), IK = TRUE)
				expect_lt(max(abs(df_imbens_kolesar - unname(ref_b$coefficients[, "df"])) / unname(ref_b$coefficients[, "df"])), 1e-6)
				expect_lt(abs(res[[1]]$ik_rho - ref_b$rho) / abs(ref_b$rho), 1e-10)
				expect_lt(abs(res[[1]]$ik_sigma2 - ref_b$sig) / ref_b$sig, 1e-10)
			}
		}
	}
	if (!requireNamespace("dfadjust", quietly = TRUE) && !requireNamespace("clubSandwich", quietly = TRUE)) {
		skip("neither dfadjust nor clubSandwich is installed")
	}
})

test_that("CR types report t(G - 1) df", {
	skip_without_engine()
	d = make_sandwich_data()
	fit = lm(y ~ x1 + x2, data = d)
	for (type in c("CR0", "CR0a", "CR0b", "CR1", "CR2", "CR2a", "CR2b", "CR3")) {
		expect_identical(lm_engine(fit, type, d$cl)$df_clusters, 7)
	}
	expect_true(is.na(lm_engine(fit, "HC2")$df_clusters))
	skip_if_not_installed("clubSandwich")
	expect_equal(clubSandwich::coef_test(fit, vcov = "CR1S", cluster = d$cl, test = "naive-t")$df_t, rep(7, 3))
})

test_that("a cluster with a zero I - H_gg block contributes zero (not NA) and is counted", {
	skip_without_engine()
	d = make_sandwich_data()
	# unit 5 becomes its own cluster and gets its own dummy, so its 1 x 1 block I - H_gg is 0
	d$cl2 = d$cl
	d$cl2[5] = 99L
	d$solo = as.numeric(seq_len(nrow(d)) == 5L)
	fit = lm(y ~ x1 + x2 + solo, data = d)
	for (type in c("CR2a", "CR2b", "CR3")) {
		res = lm_engine(fit, type, d$cl2)
		expect_false(anyNA(res$vcov))
		expect_true(all(is.finite(sqrt(diag(res$vcov)))))
		expect_identical(res$zero_block_clusters, 9L) # 99 sorts last among the 9 cluster ids
		expect_true(is.na(res$na_reason))
	}
	skip_if_not_installed("clubSandwich")
	ref = as.matrix(clubSandwich::vcovCR(fit, cluster = d$cl2, type = "CR2"))
	expect_lt(rel_err(lm_engine(fit, "CR2b", d$cl2)$vcov, ref), 1e-8)
})

test_that("refusals and leverage one", {
	skip_without_engine()
	d = make_sandwich_data()
	fit = lm(y ~ x1 + x2, data = d)
	X = model.matrix(fit)
	B = solve(crossprod(X))
	e = as.numeric(residuals(fit))
	S = X * e
	for (type in c("HC4", "HC4m", "HC5")) {
		expect_error(hc_meat(S, e, X, B, type, cluster_ids = d$cl), "no standard cluster version")
	}
	for (type in c("HC2", "HC3", "HC4", "HC4m", "HC5", "CR2a", "CR2b", "CR3")) {
		expect_error(hc_meat(S, e, NULL, B, type, cluster_ids = if (startsWith(type, "CR")) d$cl,
			theta = rep(1, nrow(X))), "hat matrix")
	}
	# CR2b / CR2 never fall back to the unweighted form: theta is required
	expect_error(hc_meat(NULL, e, X, B, "CR2", cluster_ids = d$cl), "theta")
	expect_error(hc_meat(NULL, e, X, B, "CR2b", cluster_ids = d$cl), "theta")
	# df_imbens_kolesar is defined for unweighted OLS only
	expect_error(hc_meat(NULL, e, X, B, "CR2a", cluster_ids = d$cl, contrast = c(0, 1, 0), df_type = "imbens_kolesar"), "OLS")
	expect_true(is.na(hc_meat(NULL, e, X, B, "CR2a", cluster_ids = d$cl, contrast = c(0, 1, 0))$df_imbens_kolesar))
	expect_error(hc_meat(S, e, X, B, "CR1"), "cluster ids")
	expect_error(hc_meat(S, e, X, B, "HC9"), "unknown sandwich type")
	# tier 3 (no hat matrix): HC0 / HC1 / CR0a / CR0b / CR1 from scores alone
	expect_lt(rel_err(hc_meat(S, NULL, NULL, B, "HC1")$vcov, lm_engine(fit, "HC1")$vcov), 1e-12)
	for (type in c("CR0a", "CR0b", "CR1")) {
		expect_lt(rel_err(hc_meat(S, NULL, NULL, B, type, cluster_ids = d$cl)$vcov, lm_engine(fit, type, d$cl)$vcov), 1e-12)
	}
	# a dummy for one unit puts its leverage at 1
	d$solo = as.numeric(seq_len(nrow(d)) == 5L)
	fit1 = lm(y ~ x1 + x2 + solo, data = d)
	expect_warning(res <- lm_engine_warn(fit1, "HC2"), "leverage")
	expect_true(all(is.na(res$vcov)))
	expect_identical(res$na_reason, "leverage_one")
	expect_identical(res$leverage_one_units, 5L)
	expect_false(anyNA(lm_engine(fit1, "HC1")$vcov))
})

test_that("C++ ports (OLS/Lin CR2, RiskDiff/Poisson HC0) match clubSandwich / sandwich", {
	skip_without_engine()
	cr2_cpp = get0("cluster_robust_cr2_variance_cpp", envir = edi_ns, inherits = FALSE)
	xtwx_cpp = get0("robust_sandwich_variance_from_xtwx_cpp", envir = edi_ns, inherits = FALSE)
	meat_cpp = get0("robust_sandwich_meat_cpp", envir = edi_ns, inherits = FALSE)
	d = make_sandwich_data()
	X = model.matrix(~ x1 + x2, data = d)
	ids = as.character(d$cl)
	fit = lm(y ~ x1 + x2, data = d)
	b = coef(fit)
	if (requireNamespace("clubSandwich", quietly = TRUE)) {
		V = clubSandwich::vcovCR(fit, cluster = d$cl, type = "CR2")
		ct = clubSandwich::coef_test(fit, vcov = V, test = "Satterthwaite")
		for (j in seq_len(ncol(X))) {
			c_res = cr2_cpp(X, d$y, b, ids, j)
			expect_lt(abs(c_res$ssq - V[j, j]) / V[j, j], 1e-10)
			expect_lt(abs(c_res$df - ct$df_Satt[j]) / ct$df_Satt[j], 1e-8)
			expect_lt(rel_err(c_res$vcov, as.matrix(V)), 1e-10)
		}
	}
	expect_null(cr2_cpp(X, d$y, b, rep(c("a", "b"), 20), 2L))
	# RiskDiff-style: LPM on a binary outcome, HC0 with bread (X'X)^-1
	fit_bin = lm(ybin ~ x1 + x2, data = d)
	e = residuals(fit_bin)
	expect_lt(rel_err(meat_cpp(X, e), crossprod(X, X * e^2)), 1e-12)
	if (requireNamespace("sandwich", quietly = TRUE)) {
		V0 = sandwich::vcovHC(fit_bin, type = "HC0")
		for (j in seq_len(ncol(X))) {
			expect_lt(abs(xtwx_cpp(X, e, crossprod(X), j) - V0[j, j]) / V0[j, j], 1e-10)
		}
	}
	expect_true(is.na(xtwx_cpp(X, e, matrix(0, 3, 3), 2L)))
})
