# v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-17: the tier-3 likelihood fits return
# `sandwich_parts` (src/likelihood_sandwich_parts.h): per-unit `scores` over the parameters the fit's vcov covers
# (`param_idx`, 1-based into the fit's full parameter vector), the observed `information` over them and the `bread`
# (its inverse, the free block of vcov). The fits: beta regression (fast_beta_regression_with_var_cpp), zero-one-
# inflated beta (fast_zero_one_inflated_beta_cpp), hurdle NegBin (fast_hurdle_negbin_cpp / _with_var_cpp; count part
# + logistic zero part, block-diagonal bread), ZINB (fast_zinb_cpp) and zero-inflated / hurdle Poisson
# (fast_zero_augmented_poisson_cpp).
#
# For each fit, at EDI's own estimate:
#   * scores equal numDeriv::jacobian of the per-unit log-likelihood, written independently here from the
#     d* densities (1e-7: numDeriv's Richardson error);
#   * colSums(scores) equal the fit's exported total score (get_*_score_cpp, or the fit's own `score`) to 1e-8;
#   * bread equals the fit's vcov block exactly (1e-12) and solve(-numDeriv::hessian) of the summed
#     log-likelihood (1e-5; 1e-4 for ZINB, whose own Hessian is numerical);
#   * the engine's HC0 (hc_meat_cpp) on the parts equals bread (S'S) bread built from the numDeriv pieces.
# Where a reference package fit exists (betareg, pscl::hurdle, pscl::zeroinfl), its sandwich::estfun agrees with the
# scores at the shared estimate (the reference fits stop on their own tolerances, so 1e-4).

edi_ns = asNamespace("EDI")
K = function(name) get(name, envir = edi_ns, inherits = FALSE)

expect_hc0_matches = function(sp, S_ref, B_ref) {
	V = K("hc_meat_cpp")(scores = sp$scores, resid = NULL, Xw = NULL, bread = sp$bread, type = "HC0")$vcov
	expect_equal(V, B_ref %*% crossprod(S_ref) %*% B_ref, tolerance = 1e-5)
}

# ---- beta regression -------------------------------------------------------------------------------------------------

beta_data = local({
	set.seed(1701)
	n = 120
	X = cbind(1, rnorm(n), rbinom(n, 1, 0.5))
	mu = plogis(as.numeric(X %*% c(0.2, 0.5, -0.4)))
	list(X = X, y = rbeta(n, mu * 15, (1 - mu) * 15))
})

beta_ll_i = function(par, X, y) {
	p = ncol(X)
	mu = plogis(as.numeric(X %*% par[seq_len(p)]))
	phi = exp(par[p + 1])
	dbeta(y, mu * phi, (1 - mu) * phi, log = TRUE)
}

test_that("beta regression sandwich_parts: per-unit scores in (beta, log phi) and the observed-information bread", {
	skip_if_not_installed("numDeriv")
	X = beta_data$X
	y = beta_data$y
	fit = K("fast_beta_regression_with_var_cpp")(X, y)
	sp = fit$sandwich_parts
	expect_true(sp$available)
	expect_identical(sp$model, "beta")
	expect_identical(sp$param_idx, as.numeric(1:4))
	par = c(as.numeric(fit$coefficients), log(fit$phi))
	S_ref = numDeriv::jacobian(function(par) beta_ll_i(par, X, y), par)
	B_ref = solve(-numDeriv::hessian(function(par) sum(beta_ll_i(par, X, y)), par))
	expect_equal(sp$scores, S_ref, tolerance = 1e-7)
	expect_equal(colSums(sp$scores), as.numeric(K("get_beta_regression_score_cpp")(X, y, par)), tolerance = 1e-8)
	expect_equal(sp$bread, unname(fit$vcov), tolerance = 1e-12)
	expect_equal(sp$information, unname(fit$fisher_information), tolerance = 1e-12)
	expect_equal(sp$bread, B_ref, tolerance = 1e-5)
	expect_hc0_matches(sp, S_ref, B_ref)
})

test_that("beta regression sandwich_parts agree with sandwich::estfun(betareg) and drop fixed parameters", {
	skip_if_not_installed("betareg")
	skip_if_not_installed("sandwich")
	X = beta_data$X
	y = beta_data$y
	fit = K("fast_beta_regression_with_var_cpp")(X, y)
	ref = betareg::betareg(y ~ X - 1, link.phi = "log", control = betareg::betareg.control(fstol = 1e-12))
	expect_equal(unname(suppressWarnings(coef(ref))), c(as.numeric(fit$coefficients), log(fit$phi)), tolerance = 1e-5)
	expect_equal(unname(suppressWarnings(sandwich::estfun(ref))), fit$sandwich_parts$scores, tolerance = 1e-4)

	fixed = K("fast_beta_regression_with_var_cpp")(X, y, fixed_idx = 3L, fixed_values = 0)
	sp = fixed$sandwich_parts
	expect_identical(sp$param_idx, c(1, 2, 4))
	expect_identical(dim(sp$scores), c(nrow(X), 3L))
	expect_equal(sp$bread, unname(fixed$vcov[c(1, 2, 4), c(1, 2, 4)]), tolerance = 1e-12)
})

# ---- zero-one-inflated beta ------------------------------------------------------------------------------------------

zoib_data = local({
	set.seed(2203)
	n = 200
	X = cbind(1, rnorm(n))
	X01 = cbind(1, rbinom(n, 1, 0.5))
	e0 = exp(as.numeric(X01 %*% c(-1.5, 0.4)))
	e1 = exp(as.numeric(X01 %*% c(-1.8, -0.3)))
	pi0 = e0 / (1 + e0 + e1)
	pi1 = e1 / (1 + e0 + e1)
	u = runif(n)
	mu = plogis(as.numeric(X %*% c(0.1, 0.6)))
	y = rbeta(n, mu * 8, (1 - mu) * 8)
	y[u < pi0] = 0
	y[u >= pi0 & u < pi0 + pi1] = 1
	list(X = X, X01 = X01, y = y)
})

zoib_ll_i = function(par, X, X01, y) {
	p = ncol(X)
	q = ncol(X01)
	mu = plogis(as.numeric(X %*% par[seq_len(p)]))
	phi = exp(par[p + 1])
	e0 = exp(as.numeric(X01 %*% par[p + 1 + seq_len(q)]))
	e1 = exp(as.numeric(X01 %*% par[p + 1 + q + seq_len(q)]))
	den = 1 + e0 + e1
	ifelse(y <= 0, log(e0 / den), ifelse(y >= 1, log(e1 / den),
		log(1 / den) + dbeta(pmin(pmax(y, 1e-12), 1 - 1e-12), mu * phi, (1 - mu) * phi, log = TRUE)))
}

test_that("zero-one-inflated beta sandwich_parts: per-unit scores and the observed-information bread", {
	skip_if_not_installed("numDeriv")
	X = zoib_data$X
	X01 = zoib_data$X01
	y = zoib_data$y
	expect_true(any(y == 0) && any(y == 1))
	fit = K("fast_zero_one_inflated_beta_cpp")(X, X01, y)
	sp = fit$sandwich_parts
	expect_true(sp$available)
	expect_identical(sp$model, "zoib")
	expect_identical(sp$param_idx, as.numeric(1:7))
	par = as.numeric(fit$params)
	S_ref = numDeriv::jacobian(function(par) zoib_ll_i(par, X, X01, y), par)
	B_ref = solve(-numDeriv::hessian(function(par) sum(zoib_ll_i(par, X, X01, y)), par))
	expect_equal(sp$scores, S_ref, tolerance = 1e-7)
	# The boundary rows carry no beta-part score.
	expect_true(all(sp$scores[y == 0 | y == 1, 1:3] == 0))
	expect_equal(colSums(sp$scores), as.numeric(K("get_zero_one_inflated_beta_score_cpp")(X, X01, y, par)), tolerance = 1e-8)
	expect_equal(sp$bread, unname(fit$vcov), tolerance = 1e-12)
	expect_equal(sp$bread, B_ref, tolerance = 1e-5)
	expect_hc0_matches(sp, S_ref, B_ref)
	# estimate_only fits carry no sandwich_parts.
	expect_null(K("fast_zero_one_inflated_beta_cpp")(X, X01, y, estimate_only = TRUE)$sandwich_parts)
})

# ---- hurdle negative binomial ----------------------------------------------------------------------------------------

hnb_data = local({
	set.seed(3407)
	n = 220
	X = cbind(1, rbinom(n, 1, 0.5), rnorm(n))
	Xh = cbind(1, rbinom(n, 1, 0.5))
	mu = exp(as.numeric(X %*% c(0.8, 0.4, 0.3)))
	ph = plogis(as.numeric(Xh %*% c(0.3, 0.6)))
	y = numeric(n)
	for (i in seq_len(n)) {
		if (runif(1) < ph[i]) {
			repeat {
				yi = rnbinom(1, size = 1.5, mu = mu[i])
				if (yi > 0) break
			}
			y[i] = yi
		}
	}
	list(X = X, Xh = Xh, y = y)
})

hnb_ll_i = function(par, X, Xh, y) {
	p = ncol(X)
	q = ncol(Xh)
	mu = exp(as.numeric(X %*% par[seq_len(p)]))
	size = exp(par[p + 1])
	ph = plogis(as.numeric(Xh %*% par[p + 1 + seq_len(q)]))
	ifelse(y == 0, log(1 - ph),
		log(ph) + dnbinom(y, size = size, mu = mu, log = TRUE) - log1p(-dnbinom(0, size = size, mu = mu)))
}

test_that("hurdle NegBin sandwich_parts: count + zero-part scores and the joint block-diagonal bread", {
	skip_if_not_installed("numDeriv")
	X = hnb_data$X
	Xh = hnb_data$Xh
	y = hnb_data$y
	fit = K("fast_hurdle_negbin_with_var_cpp")(X, y, Xh)
	sp = fit$sandwich_parts
	expect_true(sp$available)
	expect_identical(sp$model, "hurdle_negbin")
	expect_identical(sp$param_idx, as.numeric(1:6))
	par = c(as.numeric(fit$b), log(fit$theta_hat), as.numeric(fit$hurdle_b))
	S_ref = numDeriv::jacobian(function(par) hnb_ll_i(par, X, Xh, y), par)
	B_ref = solve(-numDeriv::hessian(function(par) sum(hnb_ll_i(par, X, Xh, y)), par))
	expect_equal(sp$scores, S_ref, tolerance = 1e-7)
	expect_true(all(sp$scores[y == 0, 1:4] == 0))
	# Count block: the exported zero-truncated NB score; zero block: the logistic score.
	expect_equal(colSums(sp$scores[, 1:4]), as.numeric(K("get_hurdle_negbin_count_score_cpp")(X, y, par[1:4])), tolerance = 1e-8)
	expect_equal(colSums(sp$scores[, 5:6]), as.numeric(K("get_logistic_regression_score_cpp")(Xh, as.numeric(y > 0), par[5:6])), tolerance = 1e-8)
	# Bread: the count block is the inverse of the count part's observed information, the zero block the
	# logistic covariance, and the cross blocks are zero (the likelihood factorizes).
	expect_equal(sp$bread[1:4, 1:4], solve(fit$observed_information), tolerance = 1e-10)
	expect_true(all(sp$bread[1:4, 5:6] == 0))
	expect_equal(sp$bread, B_ref, tolerance = 1e-5)
	expect_hc0_matches(sp, S_ref, B_ref)
	# The estimate-plus-variance and plain exports give the same parts.
	plain = K("fast_hurdle_negbin_cpp")(X, y, Xh)
	expect_equal(plain$sandwich_parts$scores, sp$scores, tolerance = 1e-10)
	expect_equal(plain$sandwich_parts$bread, sp$bread, tolerance = 1e-10)
	expect_null(K("fast_hurdle_negbin_cpp")(X, y, Xh, estimate_only = TRUE)$sandwich_parts)
})

test_that("hurdle NegBin sandwich_parts: case weights scale each row; fixed parameters are dropped", {
	skip_if_not_installed("numDeriv")
	X = hnb_data$X
	Xh = hnb_data$Xh
	y = hnb_data$y
	w = rep(c(1, 2, 0, 3), length.out = length(y))
	fit = K("fast_hurdle_negbin_cpp")(X, y, Xh, weights = w)
	sp = fit$sandwich_parts
	par = c(as.numeric(fit$b), log(fit$theta_hat), as.numeric(fit$hurdle_b))
	S_ref = w * numDeriv::jacobian(function(par) hnb_ll_i(par, X, Xh, y), par)
	expect_equal(sp$scores, S_ref, tolerance = 1e-7)
	expect_true(all(sp$scores[w == 0, ] == 0))

	fixed = K("fast_hurdle_negbin_cpp")(X, y, Xh, fixed_idx = 2L, fixed_values = 0)$sandwich_parts
	expect_identical(fixed$param_idx, c(1, 3, 4, 5, 6))
	expect_identical(dim(fixed$bread), c(5L, 5L))
})

test_that("hurdle NegBin sandwich_parts agree with sandwich::estfun(pscl::hurdle)", {
	skip_if_not_installed("pscl")
	skip_if_not_installed("sandwich")
	X = hnb_data$X
	Xh = hnb_data$Xh
	y = hnb_data$y
	fit = K("fast_hurdle_negbin_with_var_cpp")(X, y, Xh)
	# pscl warns "Replacing special names '.Names' is deprecated" under recent R; not about these fits.
	ref = suppressWarnings(pscl::hurdle(y ~ X - 1 | Xh - 1, dist = "negbin", control = pscl::hurdle.control(reltol = 1e-14)))
	expect_equal(unname(suppressWarnings(coef(ref))), c(as.numeric(fit$b), as.numeric(fit$hurdle_b)), tolerance = 1e-4)
	# pscl's estfun covers the count and zero coefficients (not log theta).
	expect_equal(unname(suppressWarnings(sandwich::estfun(ref))), fit$sandwich_parts$scores[, -4], tolerance = 1e-4)
})

# ---- zero-inflated negative binomial ---------------------------------------------------------------------------------

zinb_data = local({
	set.seed(4111)
	n = 250
	X = cbind(1, rbinom(n, 1, 0.5), rnorm(n))
	Xzi = cbind(1, rnorm(n))
	mu = exp(as.numeric(X %*% c(1, 0.5, 0.3)))
	pz = plogis(as.numeric(Xzi %*% c(-1, 0.5)))
	y = ifelse(runif(n) < pz, 0, rnbinom(n, size = 1.2, mu = mu))
	list(X = X, Xzi = Xzi, y = y)
})

zinb_ll_i = function(par, X, Xzi, y) {
	p = ncol(X)
	q = ncol(Xzi)
	mu = exp(as.numeric(X %*% par[seq_len(p)]))
	pz = plogis(as.numeric(Xzi %*% par[p + seq_len(q)]))
	size = exp(par[p + q + 1])
	ifelse(y == 0, log(pz + (1 - pz) * dnbinom(0, size = size, mu = mu)),
		log(1 - pz) + dnbinom(y, size = size, mu = mu, log = TRUE))
}

test_that("ZINB sandwich_parts: per-unit scores in (beta, gamma, log theta) and the observed-information bread", {
	skip_if_not_installed("numDeriv")
	X = zinb_data$X
	Xzi = zinb_data$Xzi
	y = zinb_data$y
	fit = K("fast_zinb_cpp")(X, Xzi, y)
	sp = fit$sandwich_parts
	expect_true(sp$available)
	expect_identical(sp$model, "zinb")
	expect_identical(fit$reduced_model, "")
	expect_identical(sp$param_idx, as.numeric(1:6))
	par = as.numeric(fit$params)
	S_ref = numDeriv::jacobian(function(par) zinb_ll_i(par, X, Xzi, y), par)
	B_ref = solve(-numDeriv::hessian(function(par) sum(zinb_ll_i(par, X, Xzi, y)), par))
	expect_equal(sp$scores, S_ref, tolerance = 1e-7)
	expect_equal(colSums(sp$scores), as.numeric(fit$score), tolerance = 1e-8)
	expect_equal(sp$bread, unname(fit$vcov), tolerance = 1e-8)
	expect_equal(sp$information, unname(fit$observed_information), tolerance = 1e-12)
	expect_equal(sp$bread, B_ref, tolerance = 1e-4)
	expect_hc0_matches(sp, S_ref, B_ref)
	# The sandwich differs from the model-based vcov on these overdispersed, zero-inflated data.
	V = K("hc_meat_cpp")(scores = sp$scores, resid = NULL, Xw = NULL, bread = sp$bread, type = "HC0")$vcov
	expect_gt(max(abs(V - sp$bread)), 1e-4)
})

test_that("ZINB sandwich_parts: case weights scale each row", {
	skip_if_not_installed("numDeriv")
	X = zinb_data$X
	Xzi = zinb_data$Xzi
	y = zinb_data$y
	w = rep(c(1, 2, 0.5), length.out = length(y))
	fit = K("fast_zinb_cpp")(X, Xzi, y, weights = w)
	sp = fit$sandwich_parts
	expect_true(sp$available)
	S_ref = w * numDeriv::jacobian(function(par) zinb_ll_i(par, X, Xzi, y), as.numeric(fit$params))
	expect_equal(sp$scores, S_ref, tolerance = 1e-7)
})

test_that("ZINB sandwich_parts agree with sandwich::estfun(pscl::zeroinfl)", {
	skip_if_not_installed("pscl")
	skip_if_not_installed("sandwich")
	X = zinb_data$X
	Xzi = zinb_data$Xzi
	y = zinb_data$y
	fit = K("fast_zinb_cpp")(X, Xzi, y)
	ref = suppressWarnings(pscl::zeroinfl(y ~ X - 1 | Xzi - 1, dist = "negbin", control = pscl::zeroinfl.control(reltol = 1e-14)))
	expect_equal(unname(suppressWarnings(coef(ref))), as.numeric(fit$params)[1:5], tolerance = 1e-4)
	expect_equal(unname(suppressWarnings(sandwich::estfun(ref))), fit$sandwich_parts$scores[, 1:5], tolerance = 1e-4)
})

# ---- zero-inflated and hurdle Poisson --------------------------------------------------------------------------------

zap_data = local({
	set.seed(5051)
	n = 220
	X = cbind(1, rbinom(n, 1, 0.5), rnorm(n))
	Xzi = cbind(1, rnorm(n))
	lambda = exp(as.numeric(X %*% c(0.9, 0.4, 0.2)))
	pz = plogis(as.numeric(Xzi %*% c(-0.8, 0.6)))
	y = ifelse(runif(n) < pz, 0, rpois(n, lambda))
	list(X = X, Xzi = Xzi, y = y)
})

zap_ll_i = function(par, X, Xzi, y, is_hurdle) {
	p = ncol(X)
	q = ncol(Xzi)
	lambda = exp(as.numeric(X %*% par[seq_len(p)]))
	pz = plogis(as.numeric(Xzi %*% par[p + seq_len(q)]))
	if (is_hurdle) {
		ifelse(y == 0, log(pz), log(1 - pz) + dpois(y, lambda, log = TRUE) - log1p(-exp(-lambda)))
	} else {
		ifelse(y == 0, log(pz + (1 - pz) * exp(-lambda)), log(1 - pz) + dpois(y, lambda, log = TRUE))
	}
}

test_that("zero-inflated and hurdle Poisson fits return sandwich_parts with per-unit scores and the bread", {
	skip_if_not_installed("numDeriv")
	X = zap_data$X
	Xzi = zap_data$Xzi
	y = zap_data$y
	for (is_hurdle in c(FALSE, TRUE)) {
		lab = if (is_hurdle) "hurdle" else "zip"
		fit = K("fast_zero_augmented_poisson_cpp")(X, y, Xzi, is_hurdle = is_hurdle)
		sp = fit$sandwich_parts
		expect_true(sp$available, label = lab)
		expect_identical(sp$model, if (is_hurdle) "hurdle_poisson" else "zip")
		expect_identical(sp$param_idx, as.numeric(1:5))
		par = as.numeric(fit$params)
		S_ref = numDeriv::jacobian(function(par) zap_ll_i(par, X, Xzi, y, is_hurdle), par)
		B_ref = solve(-numDeriv::hessian(function(par) sum(zap_ll_i(par, X, Xzi, y, is_hurdle)), par))
		expect_equal(sp$scores, S_ref, tolerance = 1e-7, label = lab)
		expect_equal(colSums(sp$scores),
			as.numeric(K("get_zero_augmented_poisson_score_cpp")(X, y, Xzi, par, is_hurdle)), tolerance = 1e-8, label = lab)
		expect_equal(sp$scores, K("zero_augmented_poisson_score_contributions_cpp")(par, X, Xzi, y, is_hurdle), tolerance = 1e-15)
		expect_equal(sp$bread, unname(fit$vcov), tolerance = 1e-12, label = lab)
		expect_equal(sp$bread, B_ref, tolerance = 1e-5, label = lab)
		expect_hc0_matches(sp, S_ref, B_ref)
	}
	# The hurdle likelihood factorizes: its bread is block-diagonal.
	sp = K("fast_zero_augmented_poisson_cpp")(X, y, Xzi, is_hurdle = TRUE)$sandwich_parts
	expect_lt(max(abs(sp$bread[1:3, 4:5])), 1e-10)
})

test_that("zero-inflated Poisson sandwich_parts: weights scale rows, fixed parameters are dropped, estfun(zeroinfl) agrees", {
	skip_if_not_installed("numDeriv")
	X = zap_data$X
	Xzi = zap_data$Xzi
	y = zap_data$y
	w = rep(c(1, 0, 2), length.out = length(y))
	fit = K("fast_zero_augmented_poisson_cpp")(X, y, Xzi, is_hurdle = FALSE, weights = w)
	S_ref = w * numDeriv::jacobian(function(par) zap_ll_i(par, X, Xzi, y, FALSE), as.numeric(fit$params))
	expect_equal(fit$sandwich_parts$scores, S_ref, tolerance = 1e-7)
	fixed = K("fast_zero_augmented_poisson_cpp")(X, y, Xzi, is_hurdle = FALSE, fixed_idx = 2L, fixed_values = 0)
	expect_identical(fixed$sandwich_parts$param_idx, c(1, 3, 4, 5))
	expect_equal(fixed$sandwich_parts$bread, unname(fixed$vcov[-2, -2]), tolerance = 1e-12)
	skip_if_not_installed("pscl")
	skip_if_not_installed("sandwich")
	fit = K("fast_zero_augmented_poisson_cpp")(X, y, Xzi, is_hurdle = FALSE)
	ref = suppressWarnings(pscl::zeroinfl(y ~ X - 1 | Xzi - 1, dist = "poisson", control = pscl::zeroinfl.control(reltol = 1e-14)))
	expect_equal(unname(suppressWarnings(coef(ref))), as.numeric(fit$params), tolerance = 1e-4)
	expect_equal(unname(suppressWarnings(sandwich::estfun(ref))), fit$sandwich_parts$scores, tolerance = 1e-4)
})
