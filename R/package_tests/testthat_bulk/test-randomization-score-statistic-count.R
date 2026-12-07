library(testthat)
library(EDI)

# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-5): the score randomization statistic
# (edi_randomization(statistic = "score"); compute_rand_two_sided_pval(type = "score") where the old method has `type`)
# for the count model classes: InferenceCountPoisson, InferenceCountQuasiPoisson, InferenceCountRobustPoisson,
# InferenceCountNegBin, InferenceCountHurdlePoisson, InferenceCountHurdleNegBin, InferenceCountZeroInflatedPoisson,
# InferenceCountZeroInflatedNegBin and the KK one-likelihood InferenceCountKKCondPoissonOneLik. Each class's private
# rand_score_residuals() returns the per-unit scores r_i of its treatment coefficient at the null fit (w removed from
# every model part), computed by the C++ cores count_null_unit_scores_cpp() and kk_cpoisson_null_unit_scores_cpp().
# Checked here: the scores against test-only R formulas at the null fit, the null fit's stationarity (R numeric
# gradients of R log-likelihoods), numeric derivatives in beta_T, sum_i w_i r_i against the kernels' total treatment
# score on the design that carries w, the marginal-estimand direction (plan rule 4; DECISION-v1.1.0-TODO-300n (b): the
# estimand's gradient, checked against a numeric gradient of the marginal mean contrast, weighted by each part's inverse
# w-free expected information, checked against an expectation summed over y), w-invariance, KK orientation invariance, the replay-design refusal, p-values against a hand
# computation on supplied permutations (verb and old method), the delta / transform refusals, a low-mean data set with
# many zeros, null size by simulation and agreement with the refit statistic's p-value.

score_exports_loaded <- function() {
	ok <- tryCatch({
		EDI:::count_null_unit_scores_cpp("poisson", c(0, 1, 3), cbind(1, c(0, 1, 2)), c(0.1, 0.2))
		d <- EDI:::kk_stacked_null_design_cpp(c(1, 2, 4), matrix(numeric(0), 3, 0), c(1L, 1L, 0L))
		EDI:::kk_cpoisson_null_unit_scores_cpp(d$X, c(1, 2, 4), d$unit_a, d$unit_b, numeric(ncol(d$X)))
		TRUE
	}, error = function(e) FALSE)
	isTRUE(ok)
}
skip_without_score_exports <- function() {
	skip_if_not(score_exports_loaded(),
		"needs the owner's build: the v1.1.0-TODO-300 count score exports are not in the loaded EDI.so")
}

count_bernoulli <- function(seed, n = 60L, effect = 0, kind = c("pois", "nb", "zi", "low")) {
	kind <- match.arg(kind)
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	mu <- exp(0.6 + effect * w + 0.4 * X$x1)
	y <- switch(kind,
		pois = rpois(n, mu),
		nb = rnbinom(n, size = 1.5, mu = mu),
		zi = ifelse(runif(n) < 0.35, 0L, rnbinom(n, size = 3, mu = mu)),
		low = rpois(n, exp(-1.3 + effect * w + 0.4 * X$x1)))
	des$add_all_subject_responses(y)
	des
}

count_kk14 <- function(seed, n = 60L, effect = 0) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(response_type = "count", n = n, verbose = FALSE)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	des$add_all_subject_responses(rpois(n, exp(0.5 + effect * des$get_w() + 0.6 * X$x1)))
	des
}

priv_of <- function(inf) inf$.__enclos_env__$private
scores_of <- function(inf) priv_of(inf)$rand_score_residuals()
hand_pval <- function(t0s, t) {
	tol <- EDI:::rand_tie_tolerance(t0s, t)
	ge <- sum(t0s >= t - tol); le <- sum(t0s <= t + tol)
	min(1, 2 * (1 + min(ge, le)) / (1 + length(t0s)))
}
num_grad <- function(f, x, h = 1e-5) vapply(seq_along(x), function(k) {
	e <- replace(numeric(length(x)), k, h)
	(f(x + e) - f(x - e)) / (2 * h)
}, numeric(1))
with_w <- function(X0, w) cbind(X0[, 1L, drop = FALSE], treatment = w, X0[, -1L, drop = FALSE])
ins0 <- function(b) c(b[1L], 0, b[-1L])  # coefficients on with_w(): beta_T = 0 after the intercept
expit <- stats::plogis

# Test-only R log-likelihoods (the package computes the scores in C++ only, DECISION-v1.1.0-TODO-300b).
ll_hurdle_pois <- function(eta_c, eta_z, y) {
	p0 <- expit(eta_z); lam <- exp(eta_c)
	sum(ifelse(y == 0, log(p0), log1p(-p0) + dpois(y, lam, log = TRUE) - log(-expm1(-lam))))
}
ll_hurdle_nb <- function(eta_c, y, theta) {
	pos <- y > 0; mu <- exp(eta_c[pos])
	sum(dnbinom(y[pos], size = theta, mu = mu, log = TRUE) - log1p(-dnbinom(0, size = theta, mu = mu)))
}
ll_zi <- function(eta_c, eta_z, y, theta = Inf) {
	p <- expit(eta_z); mu <- exp(eta_c)
	f <- if (is.finite(theta)) function(k, log) dnbinom(k, size = theta, mu = mu, log = log) else function(k, log) dpois(k, mu, log = log)
	sum(ifelse(y == 0, log(p + (1 - p) * f(0, FALSE)), log1p(-p) + f(y, TRUE)))
}

# Per-unit expected information of (count eta, zero eta) at the null fit by summing f(k) s(k) s(k)' over k = 0..K,
# with the eta-derivatives of log f(k) taken numerically (independent of the closed forms in the C++). Returns the
# sums over all units (I_count, I_zero, I_cross).
lf_two_part <- function(k, ec, ez, hurdle) {
	p <- expit(ez); lam <- exp(ec)
	if (k == 0) return(if (hurdle) log(p) else log(p + (1 - p) * exp(-lam)))
	log1p(-p) + dpois(k, lam, log = TRUE) - if (hurdle) log(-expm1(-lam)) else 0
}
expected_info_two_part <- function(ec, ez, hurdle, K = 120L, h = 1e-5) {
	I <- c(0, 0, 0)
	for (k in 0:K) {
		f <- exp(lf_two_part(k, ec, ez, hurdle))
		sc <- (lf_two_part(k, ec + h, ez, hurdle) - lf_two_part(k, ec - h, ez, hurdle)) / (2 * h)
		sz <- (lf_two_part(k, ec, ez + h, hurdle) - lf_two_part(k, ec, ez - h, hurdle)) / (2 * h)
		I <- I + c(sum(f * sc^2), sum(f * sz^2), sum(f * sc * sz))
	}
	I
}

count_classes <- c("InferenceCountPoisson", "InferenceCountQuasiPoisson", "InferenceCountRobustPoisson",
	"InferenceCountNegBin", "InferenceCountHurdlePoisson", "InferenceCountHurdleNegBin",
	"InferenceCountZeroInflatedPoisson", "InferenceCountZeroInflatedNegBin")

test_that("the count model classes are in the generated score class list; KK GLMM / GEE count classes are not (TODO-9)", {
	cls <- EDI:::edi_rand_score_statistic_classes()
	expect_true(all(c(count_classes, "InferenceCountKKCondPoissonOneLik") %in% cls))
	expect_false(any(c("InferenceCountKKGLMM", "InferenceCountPoissonKKGEE", "InferenceCountKKHurdlePoissonOneLik") %in% cls))
})

test_that("Poisson (and quasi / robust): r = y - mu at the null glm, the kernel's treatment score, numeric derivative", {
	skip_without_score_exports()
	des <- count_bernoulli(1, effect = 0.3)
	inf <- InferenceCountPoisson$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); w <- as.numeric(p$w)
	X0 <- cbind(1, as.matrix(p$get_X()))
	ref <- stats::glm.fit(X0, y, family = stats::poisson())
	r <- scores_of(inf)
	expect_equal(r, unname(y - ref$fitted.values), tolerance = 1e-7)
	b <- unname(ref$coefficients)
	expect_equal(EDI:::get_poisson_regression_score_cpp(with_w(X0, w), y, c(b[1], 0, b[-1]))[2], sum(w * r), tolerance = 1e-7)
	eta <- drop(X0 %*% b)
	g <- function(t) sum(dpois(y, exp(eta + w * t), log = TRUE))
	expect_equal(num_grad(g, 0), sum(w * r), tolerance = 1e-6)
	for (cl in c("InferenceCountQuasiPoisson", "InferenceCountRobustPoisson"))
		expect_equal(scores_of(get(cl)$new(des, verbose = FALSE)), r, tolerance = 1e-10, info = cl)
})

test_that("negative binomial: theta from the null fit, r = (y - mu) theta / (theta + mu), kernel score, numeric derivative", {
	skip_without_score_exports()
	des <- count_bernoulli(2, effect = 0.3, kind = "nb")
	inf <- InferenceCountNegBin$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); w <- as.numeric(p$w)
	r <- scores_of(inf)
	dt <- EDI:::count_rand_score_negbin(p, detail = TRUE)
	X0 <- dt$X_count; b <- dt$beta_count; th <- dt$theta
	expect_equal(r, dt$unit_scores)
	expect_false("treatment" %in% colnames(X0))
	# The null fit maximizes the R NB2 log-likelihood over (beta, log theta).
	ll <- function(par) sum(dnbinom(y, size = exp(par[length(par)]), mu = exp(drop(X0 %*% par[-length(par)])), log = TRUE))
	expect_lt(max(abs(num_grad(ll, c(b, log(th))))), 5e-3)
	mu <- exp(drop(X0 %*% b))
	expect_equal(r, unname((y - mu) * th / (th + mu)), tolerance = 1e-10)
	expect_equal(EDI:::get_negbin_regression_score_cpp(with_w(X0, w), y, c(ins0(b), log(th)))[2], sum(w * r), tolerance = 1e-9)
	g <- function(t) sum(dnbinom(y, size = th, mu = mu * exp(w * t), log = TRUE))
	expect_equal(num_grad(g, 0), sum(w * r), tolerance = 1e-6)
	if (requireNamespace("MASS", quietly = TRUE)) {
		mref <- suppressWarnings(MASS::glm.nb(y ~ X0 - 1))
		expect_equal(th, unname(mref$theta), tolerance = 1e-3)
		expect_equal(r, unname((y - mref$fitted.values) * mref$theta / (mref$theta + mref$fitted.values)), tolerance = 1e-3)
	}
})

test_that("hurdle Poisson: count-part score (conditional) and the marginal direction (rule 4) at the w-free null fit", {
	skip_without_score_exports()
	des <- count_bernoulli(3, effect = 0.3, kind = "zi")
	inf <- InferenceCountHurdlePoisson$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); w <- as.numeric(p$w)
	expect_identical(edi_test_get_estimand(inf), "conditional")
	r <- scores_of(inf)
	dt <- EDI:::count_rand_score_zero_augmented(inf, p, detail = TRUE)
	expect_equal(r, dt$unit_scores)
	Xc <- dt$X_count; Xz <- dt$X_zero; bc <- dt$beta_count
	pc <- ncol(Xc); pz <- ncol(Xz)
	eta_c <- drop(Xc %*% bc); lam <- exp(eta_c)
	expect_equal(r, ifelse(y > 0, y - lam / (-expm1(-lam)), 0), tolerance = 1e-10)
	# Conditional: the hurdle part is held at 0 (the likelihood factorizes, so the count part's fit is the same).
	expect_equal(dt$beta_zero, rep(0, pz))
	ll_c <- function(b) ll_hurdle_pois(drop(Xc %*% b), rep(0, length(y)), y)
	expect_lt(max(abs(num_grad(ll_c, bc))), 1e-3)
	S <- EDI:::get_zero_augmented_poisson_score_cpp(with_w(Xc, w), y, with_w(Xz, w), c(ins0(bc), ins0(dt$beta_zero)), TRUE)
	expect_equal(S[2], sum(w * r), tolerance = 1e-9)
	expect_equal(num_grad(function(t) ll_hurdle_pois(eta_c + w * t, rep(0, length(y)), y), 0), sum(w * r), tolerance = 1e-6)
	# Marginal estimand: both parts fitted; r = (a_count / I_count) count + (a_zero / I_zero) zero, a the gradient of the
	# g-computation mean difference in (count beta_T, hurdle gamma_T) at the null fit and I each part's expected
	# information summed over all units (DECISION-v1.1.0-TODO-300n (b)).
	edi_test_set_estimand(inf, "marginal_mean_diff")
	r_m <- scores_of(inf)
	dm <- EDI:::count_rand_score_zero_augmented(inf, p, detail = TRUE)
	expect_equal(r_m, dm$unit_scores)
	eta_c <- drop(Xc %*% dm$beta_count); eta_z <- drop(Xz %*% dm$beta_zero)
	ll <- function(q) ll_hurdle_pois(drop(Xc %*% q[seq_len(pc)]), drop(Xz %*% q[pc + seq_len(pz)]), y)
	expect_lt(max(abs(num_grad(ll, c(dm$beta_count, dm$beta_zero)))), 1e-3)
	m_of <- function(ec, ez) mean((1 - expit(ez)) * exp(ec) / (-expm1(-exp(ec))))
	a <- num_grad(function(t) m_of(eta_c + t[1], eta_z + t[2]) - m_of(eta_c, eta_z), c(0, 0))
	expect_equal(dm$gradient, a, tolerance = 1e-6)
	I <- expected_info_two_part(eta_c, eta_z, hurdle = TRUE)
	expect_equal(dm$information, I, tolerance = 1e-6)
	expect_equal(dm$information[3], 0)  # the hurdle likelihood factorizes
	pz_hat <- expit(eta_z); lam <- exp(eta_c); den <- -expm1(-lam)
	expect_equal(dm$information[1:2], c(sum((1 - pz_hat) * lam * (den - lam * exp(-lam)) / den^2), sum(pz_hat * (1 - pz_hat))),
		tolerance = 1e-10)
	d <- a / I[1:2]
	expect_equal(dm$direction, d, tolerance = 1e-6)
	expect_equal(dm$direction[1], 1 / length(y), tolerance = 1e-10)  # a_count = I_count / n for the hurdle
	expect_equal(r_m, dm$direction[1] * dm$count + dm$direction[2] * dm$zero, tolerance = 1e-12)
	S <- EDI:::get_zero_augmented_poisson_score_cpp(with_w(Xc, w), y, with_w(Xz, w), c(ins0(dm$beta_count), ins0(dm$beta_zero)), TRUE)
	expect_equal(sum(w * r_m), d[1] * S[2] + d[2] * S[pc + 1L + 2L], tolerance = 1e-6)
	# Not the raw gradient any more (option (a) of DECISION-v1.1.0-TODO-300n, rejected).
	expect_gt(max(abs(r_m / sqrt(sum(r_m^2)) - (a[1] * dm$count + a[2] * dm$zero) / sqrt(sum((a[1] * dm$count + a[2] * dm$zero)^2)))), 1e-3)
	edi_test_set_estimand(inf, "marginal_ratio")
	expect_equal(scores_of(inf), r_m, tolerance = 1e-10)
})

test_that("hurdle NB: the zero-truncated NB2 count part's score at its null fit, kernel score, numeric derivative", {
	skip_without_score_exports()
	des <- count_bernoulli(4, effect = 0.3, kind = "zi")
	inf <- InferenceCountHurdleNegBin$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); w <- as.numeric(p$w)
	r <- scores_of(inf)
	dt <- EDI:::count_rand_score_hurdle_negbin(p, detail = TRUE)
	expect_equal(r, dt$unit_scores)
	X0 <- dt$X_count; b <- dt$beta_count; th <- dt$theta; k <- ncol(X0)
	ll <- function(par) ll_hurdle_nb(drop(X0 %*% par[seq_len(k)]), y, exp(par[k + 1L]))
	expect_lt(max(abs(num_grad(ll, c(b, log(th))))), 5e-3)
	eta <- drop(X0 %*% b); mu <- exp(eta)
	f0 <- dnbinom(0, size = th, mu = mu)
	expect_equal(r, ifelse(y > 0, (y - mu) * th / (th + mu) - f0 / (1 - f0) * th * mu / (th + mu), 0), tolerance = 1e-8)
	expect_equal(EDI:::get_hurdle_negbin_count_score_cpp(with_w(X0, w), y, c(ins0(b), log(th)))[2], sum(w * r), tolerance = 1e-8)
	expect_equal(num_grad(function(t) ll_hurdle_nb(eta + w * t, y, th), 0), sum(w * r), tolerance = 1e-6)
})

test_that("ZIP and ZINB: both parts without w; count-part score, ZIP marginal direction, numeric derivatives", {
	skip_without_score_exports()
	des <- count_bernoulli(5, effect = 0.3, kind = "zi")
	for (cl in c("InferenceCountZeroInflatedPoisson", "InferenceCountZeroInflatedNegBin")) {
		inf <- get(cl)$new(des, verbose = FALSE)
		p <- priv_of(inf)
		y <- as.numeric(p$y); w <- as.numeric(p$w)
		nb <- cl == "InferenceCountZeroInflatedNegBin"
		r <- scores_of(inf)
		dt <- EDI:::count_rand_score_zero_augmented(inf, p, detail = TRUE)
		expect_equal(r, dt$unit_scores, info = cl)
		Xc <- dt$X_count; Xz <- dt$X_zero; pc <- ncol(Xc); pz <- ncol(Xz)
		expect_false(any(c("w", "treatment") %in% c(colnames(Xc), colnames(Xz))), info = cl)
		th <- if (nb) dt$theta else Inf
		par <- c(dt$beta_count, dt$beta_zero, if (nb) log(th))
		ll <- function(q) ll_zi(drop(Xc %*% q[seq_len(pc)]), drop(Xz %*% q[pc + seq_len(pz)]), y,
			if (nb) exp(q[pc + pz + 1L]) else Inf)
		expect_lt(max(abs(num_grad(ll, par))), 5e-3, label = cl)
		eta_c <- drop(Xc %*% dt$beta_count); eta_z <- drop(Xz %*% dt$beta_zero)
		expect_equal(num_grad(function(t) ll_zi(eta_c + w * t, eta_z, y, th), 0), sum(w * r), tolerance = 1e-6, info = cl)
		# Per unit: the derivative of each unit's log-likelihood in its count eta (and zero eta).
		h <- 1e-6
		per_unit <- function(part) vapply(seq_along(y), function(i) {
			e <- replace(numeric(length(y)), i, h)
			if (part == "count") (ll_zi(eta_c + e, eta_z, y, th) - ll_zi(eta_c - e, eta_z, y, th)) / (2 * h) else
				(ll_zi(eta_c, eta_z + e, y, th) - ll_zi(eta_c, eta_z - e, y, th)) / (2 * h)
		}, numeric(1))
		expect_equal(r, per_unit("count"), tolerance = 1e-6, info = cl)
		expect_equal(dt$zero, per_unit("zero"), tolerance = 1e-6, info = cl)
		if (!nb) {
			S <- EDI:::get_zero_augmented_poisson_score_cpp(with_w(Xc, w), y, with_w(Xz, w),
				c(ins0(dt$beta_count), ins0(dt$beta_zero)), FALSE)
			expect_equal(S[2], sum(w * r), tolerance = 1e-9)
			edi_test_set_estimand(inf, "marginal_mean_diff")
			r_m <- scores_of(inf)
			m_of <- function(ec, ez) mean((1 - expit(ez)) * exp(ec))
			a <- num_grad(function(t) m_of(eta_c + t[1], eta_z + t[2]) - m_of(eta_c, eta_z), c(0, 0))
			dm <- EDI:::count_rand_score_zero_augmented(inf, p, detail = TRUE)
			expect_equal(r_m, dm$unit_scores)
			expect_equal(dm$gradient, a, tolerance = 1e-6)
			I <- expected_info_two_part(eta_c, eta_z, hurdle = FALSE)
			expect_equal(dm$information, I, tolerance = 1e-6)
			expect_lt(dm$information[3], 0)  # ZIP has cross-part information; the diagonal weights do not use it
			d <- a / I[1:2]
			expect_equal(dm$direction, d, tolerance = 1e-6)
			expect_equal(sum(w * r_m), d[1] * S[2] + d[2] * S[pc + 1L + 2L], tolerance = 1e-6)
		}
	}
})

test_that("the scores do not depend on w (another assignment, same y and X: identical r)", {
	skip_without_score_exports()
	des <- count_bernoulli(6, effect = 0.4, kind = "zi")
	for (cl in count_classes) {
		a <- get(cl)$new(des, verbose = FALSE)
		r_a <- scores_of(a)
		b <- get(cl)$new(des, verbose = FALSE)
		pb <- priv_of(b)
		set.seed(12); pb$w <- sample(pb$w)
		pb$cached_values <- list()
		expect_equal(scores_of(b), r_a, tolerance = 1e-8, info = cl)
	}
	# The marginal direction's information weights are w-free too (DECISION-v1.1.0-TODO-300n (b): all units' expected
	# information, never the realized-w information).
	for (cl in c("InferenceCountHurdlePoisson", "InferenceCountZeroInflatedPoisson")) {
		a <- get(cl)$new(des, verbose = FALSE)
		edi_test_set_estimand(a, "marginal_mean_diff")
		r_a <- scores_of(a)
		da <- EDI:::count_rand_score_zero_augmented(a, priv_of(a), detail = TRUE)
		b <- get(cl)$new(des, verbose = FALSE)
		edi_test_set_estimand(b, "marginal_mean_diff")
		pb <- priv_of(b)
		pb$w <- 1 - pb$w
		pb$cached_values <- list()
		expect_equal(scores_of(b), r_a, tolerance = 1e-8, info = cl)
		db <- EDI:::count_rand_score_zero_augmented(b, pb, detail = TRUE)
		expect_equal(db$direction, da$direction, tolerance = 1e-10, info = cl)
		expect_equal(db$information, da$information, tolerance = 1e-10, info = cl)
	}
})

test_that("KK conditional Poisson: sum(w r) is the combined kernel's treatment score at the null; orientation invariance", {
	skip_without_score_exports()
	des <- count_kk14(7, effect = 0.3)
	inf <- InferenceCountKKCondPoissonOneLik$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); w <- as.numeric(p$w); X <- as.matrix(p$get_X())
	pid <- EDI:::kk_rand_score_pair_ids(p)
	ids <- setdiff(unique(pid), 0L)
	expect_true(length(ids) > 0 && any(pid == 0L))
	r <- scores_of(inf)
	for (k in ids) expect_equal(sum(r[pid == k]), 0, tolerance = 1e-12)
	# The class's own orientation (treated minus control), the observed reservoir w: fit with beta_T = 0.
	tc <- t(vapply(ids, function(k) { u <- which(pid == k); c(u[w[u] == 1], u[w[u] == 0]) }, integer(2)))
	res <- which(pid == 0L)
	dat <- list(yT_v = y[tc[, 1]], n_k_v = y[tc[, 1]] + y[tc[, 2]], X_diff_v = X[tc[, 1], , drop = FALSE] - X[tc[, 2], , drop = FALSE],
		y_r = y[res], w_r = w[res], X_r = X[res, , drop = FALSE])
	fit <- do.call(EDI:::fast_cpoisson_combined_with_var_cpp, c(dat, list(fixed_idx = 2L, fixed_values = 0)))
	S <- do.call(EDI:::get_cpoisson_combined_score_cpp, c(dat, list(params = as.numeric(fit$b))))
	expect_equal(S[2], sum(w * r), tolerance = 1e-7)
	# Flip treatment within pairs and redraw the reservoir: r unchanged.
	b <- InferenceCountKKCondPoissonOneLik$new(des, verbose = FALSE)
	pb <- priv_of(b)
	set.seed(13)
	w_new <- pb$w
	for (k in ids) if (runif(1) < 0.5) w_new[pid == k] <- 1 - w_new[pid == k]
	w_new[pid == 0L] <- rbinom(sum(pid == 0L), 1, 0.5)
	pb$w <- w_new
	pb$cached_values <- list()
	expect_equal(scores_of(b), r, tolerance = 1e-9)
})

test_that("replay designs refuse the score statistic for the KK conditional Poisson class (DECISION-v1.1.0-TODO-300e)", {
	for (ctor in list(DesignSeqOneByOneKK21, DesignSeqOneByOneKK21stepwise)) {
		set.seed(3); n <- 40L
		des <- ctor$new(response_type = "count", n = n, verbose = FALSE, condition_on_ws_for_rand_tests = FALSE)
		X <- data.frame(x = rnorm(n)); y <- rpois(n, exp(0.5 + 0.5 * X$x))
		for (t in seq_len(n)) {
			des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
			EDI:::add_bounded_response_to_design(des, t, list(y = y[t], y_L = NA, y_R = NA))
		}
		inf <- InferenceCountKKCondPoissonOneLik$new(des, verbose = FALSE)
		cnd <- NULL
		pv <- withCallingHandlers(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 31L, statistic = "score"),
			control = edi_control(show_progress = FALSE))),
			edi_unsupported_procedure = function(cond) { cnd <<- cond; invokeRestart("muffleWarning") })
		expect_true(is.na(pv))
		expect_identical(cnd$reason, "rand_score_requires_fixed_pairs")
	}
})

test_that("the p-value equals a hand computation on supplied permutations, through the verb and the old method", {
	skip_without_score_exports()
	cases <- list(list(cls = count_classes, des = count_bernoulli(8, effect = 0.3, kind = "zi")),
		list(cls = "InferenceCountKKCondPoissonOneLik", des = count_kk14(8, effect = 0.3)))
	for (cs in cases) for (cl in cs$cls) {
		inf <- get(cl)$new(cs$des, verbose = FALSE)
		p <- priv_of(inf)
		W <- p$generate_permutations(199L)$w_mat
		r <- scores_of(inf)
		ref <- hand_pval(as.numeric(crossprod(W, r)), sum(p$w * r))
		pv <- edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 199L, statistic = "score",
			permutations = list(w_mat = W)), control = edi_control(show_progress = FALSE)))
		expect_identical(pv, ref, info = cl)
		if ("type" %in% names(formals(edi_test_removed_method(inf, "compute_rand_two_sided_pval"))))
			expect_identical(edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 199L, type = "score", permutations = list(w_mat = W)), ref, info = cl)
	}
})

test_that("delta != 0 and transformed responses are refused (before any null fit, so no build needed)", {
	des <- count_bernoulli(9)
	for (cl in count_classes) {
		inf <- get(cl)$new(des, verbose = FALSE)
		expect_error(inf$compute_pval(delta = 0.5, procedure = edi_randomization(r = 51L, statistic = "score"),
			control = edi_control(show_progress = FALSE)), "delta = 0", info = cl)
		expect_error(priv_of(inf)$compute_score_rand_pval(r = 51L, transform_responses = "log"), "transform_responses", info = cl)
	}
	pois <- InferenceCountPoisson$new(des, verbose = FALSE)
	expect_error(edi_test_removed_method(pois, "compute_rand_two_sided_pval")(r = 51L, delta = 0.5, type = "score"), "delta = 0")
	kk <- InferenceCountKKCondPoissonOneLik$new(count_kk14(9), verbose = FALSE)
	expect_error(kk$compute_pval(delta = 0.5, procedure = edi_randomization(r = 51L, statistic = "score"),
		control = edi_control(show_progress = FALSE)), "delta = 0")
})

test_that("low mean with many zeros: finite scores and p-values for every class", {
	skip_without_score_exports()
	des <- count_bernoulli(10, n = 80L, kind = "low")
	expect_gt(mean(des$get_y() == 0), 0.5)
	for (cl in count_classes) {
		inf <- get(cl)$new(des, verbose = FALSE)
		r <- scores_of(inf)
		expect_true(is.numeric(r) && length(r) == 80L && all(is.finite(r)), info = cl)
		pv <- edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 99L, statistic = "score"),
			control = edi_control(show_progress = FALSE)))
		expect_true(is.finite(pv) && pv > 0 && pv <= 1, info = cl)
	}
})

test_that("null size by simulation (300 reps, n = 50, alpha = 0.05) is within a loose band", {
	skip_without_score_exports()
	skip_on_cran()
	size_of <- function(cl, make_des, reps = 300L, estimand = NULL) {
		rej <- vapply(seq_len(reps), function(s) {
			inf <- get(cl)$new(make_des(1000L + s), verbose = FALSE)
			if (!is.null(estimand)) edi_test_set_estimand(inf, estimand)
			inf$set_seed(s)
			# The shared private method the verb dispatches to (the verb itself is checked above).
			pv <- priv_of(inf)$compute_score_rand_pval(r = 199L)
			isTRUE(pv <= 0.05)
		}, logical(1))
		mean(rej)
	}
	for (cl in c("InferenceCountPoisson", "InferenceCountNegBin", "InferenceCountHurdlePoisson", "InferenceCountZeroInflatedPoisson")) {
		sz <- size_of(cl, function(s) count_bernoulli(s, n = 50L, kind = "zi"))
		expect_true(sz >= 0.01 && sz <= 0.10, info = paste(cl, sz))
	}
	# The marginal estimands' information-weighted direction (DECISION-v1.1.0-TODO-300n (b)).
	for (cl in c("InferenceCountHurdlePoisson", "InferenceCountZeroInflatedPoisson")) {
		sz <- size_of(cl, function(s) count_bernoulli(s, n = 50L, kind = "zi"), estimand = "marginal_mean_diff")
		expect_true(sz >= 0.01 && sz <= 0.10, info = paste(cl, "marginal", sz))
	}
	sz <- size_of("InferenceCountKKCondPoissonOneLik", function(s) count_kk14(s, n = 50L))
	expect_true(sz >= 0.01 && sz <= 0.10, info = paste("InferenceCountKKCondPoissonOneLik", sz))
})

test_that("the score p-value agrees with the refit statistic's p-value on the same data", {
	skip_without_score_exports()
	skip_on_cran()
	agree <- function(cl, make_des, reps = 25L) {
		ps <- t(vapply(seq_len(reps), function(s) {
			des <- make_des(2000L + s, effect = 0.6 * (s - 1) / (reps - 1))
			a <- get(cl)$new(des, verbose = FALSE); a$set_seed(s)
			b <- get(cl)$new(des, verbose = FALSE); b$set_seed(s)
			c(score = edi_result_strip(a$compute_pval(procedure = edi_randomization(r = 199L, statistic = "score"),
					control = edi_control(show_progress = FALSE))),
				refit = edi_result_strip(b$compute_pval(procedure = edi_randomization(r = 199L),
					control = edi_control(show_progress = FALSE))))
		}, numeric(2)))
		stats::cor(ps[, "score"], ps[, "refit"], use = "complete.obs")
	}
	for (cl in c("InferenceCountPoisson", "InferenceCountNegBin"))
		expect_gt(agree(cl, function(s, effect) count_bernoulli(s, n = 50L, effect = effect, kind = "nb")), 0.9, label = cl)
})
