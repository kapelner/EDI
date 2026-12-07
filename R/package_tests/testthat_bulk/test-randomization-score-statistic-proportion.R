library(testthat)
library(EDI)

# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-7): the score randomization statistic
# (edi_randomization(statistic = "score")) for the proportion classes: InferencePropBetaRegr (beta regression, phi from
# the null fit), InferencePropFractionalLogit and InferencePropGCompMeanDiff (Bernoulli quasi-likelihood score
# y - mu), InferencePropZeroOneInflatedBetaRegr (plan rule 4: the beta part's score under the conditional estimand,
# the information-weighted direction of the marginal mean difference over the three parts under
# "marginal_mean_diff"), InferencePropQuantileRegr and InferencePropKKQuantileRegrOneLik (Koenker rank scores of the
# null quantile fit of logit(y); KK: stacked on the observed pairs, tau = 0.5 with pairs, DECISION-v1.1.0-TODO-300i).
# Each class's private rand_score_residuals() returns the per-unit scores r_i; the beta / fractional-logit / ZOIB ones
# come from the C++ cores proportion_null_unit_scores_cpp() and zoib_null_unit_scores_cpp(), the quantile ones from
# the continuous family's quantile_null_rank_scores_cpp() / kk_stacked_null_design_cpp(). Checked here: null fits
# against betareg / glm(quasibinomial) / quantreg references, per-unit scores against numeric derivatives of test-only
# R log-likelihoods, sum_i w_i r_i against the kernels' total treatment score on the design that carries w,
# w-invariance (KK: flips within pairs), the replay-design refusal, p-values against a hand computation on supplied
# permutations, the delta / transform refusals, responses near and exactly at 0 / 1, null size by simulation and
# agreement / timing against the refit statistic.

score_exports_loaded <- function() {
	ok <- tryCatch({
		EDI:::proportion_null_unit_scores_cpp("fractional_logit", matrix(1, 4, 1), c(0.2, 0.4, 0.6, 0.5))
		EDI:::zoib_null_unit_scores_cpp(c(0.2, 0.4, 0.6, 0.5, 0), matrix(1, 5, 1), matrix(1, 5, 1))
		TRUE
	}, error = function(e) FALSE)
	isTRUE(ok)
}
skip_without_score_exports <- function() {
	skip_if_not(score_exports_loaded(),
		"needs the owner's build: the v1.1.0-TODO-300 proportion score exports are not in the loaded EDI.so")
}

# Beta responses with mean expit(0.2 + effect w + 0.5 x1), precision 12; `zeros` / `ones` responses set to exactly
# 0 / 1; `near` pushes responses to within 1e-6 of the bounds.
prop_bernoulli <- function(seed, n = 60L, effect = 0, zeros = 0L, ones = 0L, near = FALSE, phi = 12) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "proportion", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	mu <- stats::plogis(0.2 + effect * w + 0.5 * X$x1)
	y <- stats::rbeta(n, mu * phi, (1 - mu) * phi)
	if (near) y <- pmin(pmax(y, 1e-6), 1 - 1e-6)
	if (zeros > 0L) y[sample(n, zeros)] <- 0
	if (ones > 0L) y[sample(which(y > 0), ones)] <- 1
	des$add_all_subject_responses(y)
	des
}
prop_kk14 <- function(seed, n = 60L, effect = 0) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(response_type = "proportion", n = n, verbose = FALSE)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	mu <- stats::plogis(effect * w + 0.8 * X$x1)
	des$add_all_subject_responses(stats::rbeta(n, mu * 12, (1 - mu) * 12))
	des
}

priv_of <- function(inf) inf$.__enclos_env__$private
scores_of <- function(inf) priv_of(inf)$rand_score_residuals()
hand_pval <- function(t0s, t) {
	tol <- EDI:::rand_tie_tolerance(t0s, t)
	ge <- sum(t0s >= t - tol); le <- sum(t0s <= t + tol)
	min(1, 2 * (1 + min(ge, le)) / (1 + length(t0s)))
}
verb_score <- function(inf, ..., estimand = NULL) {
	edi_result_strip(if (is.null(estimand)) {
		inf$compute_pval(procedure = edi_randomization(statistic = "score", ...), control = edi_control(show_progress = FALSE))
	} else {
		inf$compute_pval(procedure = edi_randomization(statistic = "score", ...), estimand = estimand,
			control = edi_control(show_progress = FALSE))
	})
}
# numeric derivative of a scalar function at 0
nd <- function(f, h = 1e-5) (f(h) - f(-h)) / (2 * h)
# insert a 0 treatment coefficient after the intercept
with_zero_treat <- function(b) c(b[1L], 0, b[-1L])

# Test-only R log-likelihoods (the package computes the scores in C++ only, DECISION-v1.1.0-TODO-300b).
beta_ll_units <- function(eta, y, phi) {
	mu <- pmin(pmax(stats::plogis(eta), 1e-8), 1 - 1e-8)
	stats::dbeta(y, mu * phi, (1 - mu) * phi, log = TRUE)
}
fraclogit_ll_units <- function(eta, y) y * eta - log1p(exp(eta))

model_classes <- c("InferencePropBetaRegr", "InferencePropFractionalLogit", "InferencePropZeroOneInflatedBetaRegr",
	"InferencePropGCompMeanDiff", "InferencePropQuantileRegr")
kk_classes <- "InferencePropKKQuantileRegrOneLik"

test_that("the proportion classes are in the generated score class list; IVWC and KK GLMM / GEE classes are not", {
	cls <- EDI:::edi_rand_score_statistic_classes()
	expect_true(all(c(model_classes, kk_classes) %in% cls))
	expect_false("InferencePropKKQuantileRegrIVWC" %in% cls)
	# InferencePropKKGLMM and InferencePropKKGEE joined in plan TODO-9 (test-randomization-score-statistic-kk-mixed.R)
})

test_that("beta regression: null fit = betareg, stationary, per-unit numeric derivatives, kernel total score", {
	skip_without_score_exports()
	des <- prop_bernoulli(2, effect = 0.5)
	inf <- InferencePropBetaRegr$new(des, verbose = FALSE)
	p <- priv_of(inf)
	w <- as.numeric(p$w)
	r <- scores_of(inf)
	dt <- EDI:::prop_rand_score_beta(p, detail = TRUE)
	expect_true(isTRUE(dt$converged) && isTRUE(dt$accepted))
	expect_lt(dt$max_abs_null_score, 1e-10 * length(r))
	X0 <- dt$X_null; y <- dt$y; th <- as.numeric(dt$params); k <- ncol(X0)
	beta <- th[seq_len(k)]; phi <- exp(th[k + 1L])
	expect_equal(unname(drop(crossprod(X0, r))), rep(0, k), tolerance = 1e-8)
	# per-unit: d log f_i / d eta_i
	eta <- drop(X0 %*% beta)
	for (j in c(1L, 9L, 33L)) {
		expect_equal(nd(function(h) beta_ll_units(eta[j] + h, y[j], phi)), r[j], tolerance = 1e-6, info = j)
	}
	# the total treatment score: numeric derivative in beta_T and the kernel's score on [1 | w | X]
	expect_equal(nd(function(h) sum(beta_ll_units(eta + h * w, y, phi))), sum(w * r), tolerance = 1e-6)
	Xw <- cbind(X0[, 1L], w, X0[, -1L])
	expect_equal(EDI:::get_beta_regression_score_cpp(Xw, y, c(with_zero_treat(beta), log(phi)))[2L], sum(w * r), tolerance = 1e-8)
	if (requireNamespace("betareg", quietly = TRUE)) {
		fit <- betareg::betareg(y ~ X0[, -1L], control = betareg::betareg.control(fstol = 1e-12, reltol = 1e-12))
		expect_equal(-dt$neg_loglik, as.numeric(stats::logLik(fit)), tolerance = 1e-8)
		expect_equal(beta, unname(stats::coef(fit)[seq_len(k)]), tolerance = 1e-5)
		expect_equal(phi, unname(stats::coef(fit)[k + 1L]), tolerance = 1e-4)
	}
	# exact 0 / 1: the scores are those of the squeezed response the class fits
	d01 <- prop_bernoulli(3, effect = 0.5, zeros = 4L, ones = 3L)
	p01 <- priv_of(InferencePropBetaRegr$new(d01, verbose = FALSE))
	dt01 <- EDI:::prop_rand_score_beta(p01, detail = TRUE)
	expect_equal(dt01$y, EDI:::sanitize_beta_response(as.numeric(p01$y)))
	expect_true(isTRUE(dt01$accepted) && all(is.finite(dt01$unit_scores)))
})

test_that("fractional logit and g-computation: null fit = glm(quasibinomial), r = y - mu, gradient of the mean difference along beta_T", {
	skip_without_score_exports()
	des <- prop_bernoulli(4, effect = 0.5, zeros = 3L, ones = 2L)
	fl <- InferencePropFractionalLogit$new(des, verbose = FALSE)
	gc <- InferencePropGCompMeanDiff$new(des, verbose = FALSE)
	p <- priv_of(fl)
	w <- as.numeric(p$w)
	r <- scores_of(fl)
	dt <- EDI:::prop_rand_score_fractional_logit(p, detail = TRUE)
	expect_true(isTRUE(dt$converged) && isTRUE(dt$accepted))
	X0 <- dt$X_null; y <- dt$y
	g <- suppressWarnings(stats::glm.fit(X0, y, family = stats::quasibinomial(), control = list(epsilon = 1e-14, maxit = 100)))
	expect_equal(as.numeric(dt$params), unname(g$coefficients), tolerance = 1e-8)
	expect_equal(r, unname(y - g$fitted.values), tolerance = 1e-8)
	eta <- drop(X0 %*% dt$params)
	expect_equal(nd(function(h) sum(fraclogit_ll_units(eta + h * w, y))), sum(w * r), tolerance = 1e-6)
	expect_equal(scores_of(gc), r, tolerance = 1e-12)
	# the g-computation mean difference's gradient at (beta_T = 0, beta): along beta_T only
	Xw <- cbind(X0[, 1L], w, X0[, -1L])
	b0 <- with_zero_treat(as.numeric(dt$params))
	md <- function(b) EDI:::gcomp_fractional_logit_point_estimate_cpp(Xw, b, 2L)$md
	grad <- vapply(seq_along(b0), function(j) nd(function(h) md(replace(b0, j, b0[j] + h))), numeric(1))
	expect_gt(abs(grad[2L]), 0.05)
	expect_lt(max(abs(grad[-2L])), 1e-8)
	expect_equal(grad[2L], mean(stats::plogis(eta) * (1 - stats::plogis(eta))), tolerance = 1e-6)
})

test_that("zero/one-inflated beta, conditional estimand: the interior beta part's scores, boundary units 0, kernel score", {
	skip_without_score_exports()
	des <- prop_bernoulli(5, n = 80L, effect = 0.5, zeros = 6L, ones = 5L)
	inf <- InferencePropZeroOneInflatedBetaRegr$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); w <- as.numeric(p$w)
	r <- scores_of(inf)
	dt <- EDI:::prop_rand_score_zoib(p, detail = TRUE)
	expect_identical(dt$direction, "conditional")
	expect_true(isTRUE(dt$accepted))
	mid <- y > 0 & y < 1
	expect_true(all(r[!mid] == 0))
	# = a beta regression of the interior responses on the null design
	Xb <- dt$X_beta
	ob <- EDI:::proportion_null_unit_scores_cpp("beta", Xb[mid, , drop = FALSE], y[mid])
	expect_equal(r[mid], as.numeric(ob$unit_scores), tolerance = 1e-7)
	expect_equal(as.numeric(dt$beta_params), as.numeric(ob$params), tolerance = 1e-6)
	# the kernel's total score in the beta part's treatment coefficient (the zero/one part's values do not enter it)
	k <- ncol(Xb); th <- as.numeric(dt$beta_params)
	Xw <- cbind(Xb[, 1L], w, Xb[, -1L]); Zw <- cbind(1, w)
	params <- c(with_zero_treat(th[seq_len(k)]), th[k + 1L], -2, 0, -2, 0)
	expect_equal(EDI:::get_zero_one_inflated_beta_score_cpp(Xw, Zw, y, params)[2L], sum(w * r), tolerance = 1e-7)
})

test_that("zero/one-inflated beta, marginal mean difference: gradient, information, weights and the weighted kernel score", {
	skip_without_score_exports()
	des <- prop_bernoulli(6, n = 90L, effect = 0.5, zeros = 8L, ones = 6L)
	inf <- InferencePropZeroOneInflatedBetaRegr$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); w <- as.numeric(p$w); n <- length(y)
	edi_test_set_estimand(inf, "marginal_mean_diff")
	on.exit(edi_test_set_estimand(inf, "conditional"), add = TRUE)
	dt <- EDI:::prop_rand_score_zoib(p, detail = TRUE)
	expect_identical(dt$direction, "marginal")
	expect_true(isTRUE(dt$accepted))
	expect_lt(dt$zero_one_max_abs_null_score, 1e-6 * n)
	Xb <- dt$X_beta; Z <- dt$X_zero_one; k <- ncol(Xb); q <- ncol(Z)
	th <- as.numeric(dt$beta_params); g <- as.numeric(dt$zero_one_params)
	expect_equal(as.numeric(dt$categories), c(0, 1))
	# the multinomial null fit = the class's own weighted softmax fit (unit weights) on the null design
	sm <- p$zoib_weighted_inflation_softmax_fit(Z, as.numeric(y == 0), as.numeric(y == 1), rep(1, n), maxit = 200L, tol = 1e-14)
	expect_equal(g, unname(c(sm$b_zero, sm$b_one)), tolerance = 1e-6)
	# gradient of the class's marginal mean difference in the three treatment coefficients at the null fit
	Xw <- cbind(Xb[, 1L], w, Xb[, -1L]); Zw <- cbind(Z[, 1L], w, Z[, -1L])
	theta0 <- c(with_zero_treat(th[seq_len(k)]), th[k + 1L], with_zero_treat(g[seq_len(q)]), with_zero_treat(g[q + seq_len(q)]))
	functional <- function(t) p$zoib_marginal_mean_diff_functional(t, Xw, Zw, k + 1L, q + 1L)
	idx <- c(2L, k + 4L, k + q + 5L)  # beta_T, gamma0_T, gamma1_T in [beta, log phi, gamma0, gamma1]
	a_num <- vapply(idx, function(j) nd(function(h) functional(replace(theta0, j, theta0[j] + h))), numeric(1))
	expect_equal(as.numeric(dt$gradient), a_num, tolerance = 1e-6)
	# information (w-free): beta part p_mid phi^2 (psi'(a) + psi'(b)) (mu (1 - mu))^2, multinomial 2 x 2
	mu <- stats::plogis(drop(Xb %*% th[seq_len(k)])); phi <- exp(th[k + 1L])
	pr <- p$zoib_softmax_probabilities(Z, g[seq_len(q)], g[q + seq_len(q)])
	I_b <- sum(pr$p_mid * phi^2 * (trigamma(mu * phi) + trigamma((1 - mu) * phi)) * (mu * (1 - mu))^2)
	I2 <- matrix(c(sum(pr$p0 * (1 - pr$p0)), -sum(pr$p0 * pr$p1), -sum(pr$p0 * pr$p1), sum(pr$p1 * (1 - pr$p1))), 2)
	expect_equal(as.numeric(dt$information), c(I_b, I2[1, 1], I2[1, 2], I2[2, 2]), tolerance = 1e-8)
	wts <- c(a_num[1L] / I_b, solve(I2, a_num[2:3]))
	expect_equal(as.numeric(dt$weights), wts, tolerance = 1e-6)
	r <- scores_of(inf)
	expect_equal(r, wts[1L] * dt$beta_scores + wts[2L] * dt$zero_scores + wts[3L] * dt$one_scores, tolerance = 1e-8)
	# sum(w r) = the weights times the kernel's total scores of the three treatment coefficients at the null fit
	S <- EDI:::get_zero_one_inflated_beta_score_cpp(Xw, Zw, y, theta0)[idx]
	expect_equal(sum(w * r), sum(wts * S), tolerance = 1e-7)
	# the estimand keys the cache: the conditional scores are the beta part's
	edi_test_set_estimand(inf, "conditional")
	expect_equal(scores_of(inf), as.numeric(dt$beta_scores), tolerance = 1e-8)
	# no exact 0s: that category is left out (weight 0), the one category's 1 x 1 information is used
	d1 <- prop_bernoulli(7, n = 80L, effect = 0.5, ones = 6L)
	i1 <- InferencePropZeroOneInflatedBetaRegr$new(d1, verbose = FALSE)
	edi_test_set_estimand(i1, "marginal_mean_diff")
	dt1 <- EDI:::prop_rand_score_zoib(priv_of(i1), detail = TRUE)
	expect_true(isTRUE(dt1$accepted))
	expect_equal(as.numeric(dt1$categories), 1)
	expect_identical(as.numeric(dt1$weights[2L]), 0)
	expect_equal(as.numeric(dt1$weights[3L]), dt1$gradient[3L] / dt1$information[4L], tolerance = 1e-10)
	expect_true(is.finite(verb_score(i1, r = 99L, estimand = "marginal_mean_diff")))
})

test_that("quantile classes: rank scores of the null quantile fit of logit(y) (quantreg's dual), X_null' r = 0", {
	skip_without_score_exports()
	skip_if_not_installed("quantreg")
	des <- prop_bernoulli(8, effect = 0.5)
	for (tau in c(0.5, 0.3)) {
		inf <- InferencePropQuantileRegr$new(des, tau = tau, verbose = FALSE)
		p <- priv_of(inf)
		r <- scores_of(inf)
		X0 <- EDI:::continuous_rand_score_null_design(p$build_design_matrix())
		yl <- EDI:::logit(as.numeric(p$y))
		fit <- quantreg::rq.fit(X0, yl, tau = tau, method = "br")
		expect_equal(r, as.numeric(fit$dual) - (1 - tau), tolerance = 1e-8, info = tau)
		expect_equal(unname(drop(crossprod(X0, r))), rep(0, ncol(X0)), tolerance = 1e-8, info = tau)
	}
	# exact 0 / 1 enter through the class's clamped logit; scores stay in [tau - 1, tau]
	d01 <- prop_bernoulli(9, effect = 0.5, zeros = 4L, ones = 4L)
	r01 <- scores_of(InferencePropQuantileRegr$new(d01, verbose = FALSE))
	expect_true(all(is.finite(r01)) && all(r01 >= -0.5 - 1e-12 & r01 <= 0.5 + 1e-12))
	# KK: the continuous KK helper on the class's logit(y)
	dk <- prop_kk14(10, effect = 0.5)
	ik <- InferencePropKKQuantileRegrOneLik$new(dk, verbose = FALSE)
	pk <- priv_of(ik)
	ref <- EDI:::kk_continuous_rand_score_residuals(pk, function(X, y, d) EDI:::continuous_rand_score_quantile(X, y, 0.5),
		stats::qlogis(as.numeric(pk$y)))
	expect_equal(scores_of(ik), ref, tolerance = 1e-12)
	expect_equal(sum(scores_of(ik)[EDI:::kk_rand_score_pair_ids(pk) > 0L]), 0, tolerance = 1e-10)
})

test_that("the KK quantile class with pairs at tau != 0.5 refuses (DECISION-v1.1.0-TODO-300i)", {
	skip_if_not_installed("quantreg")
	dk <- prop_kk14(11)
	inf <- InferencePropKKQuantileRegrOneLik$new(dk, tau = 0.3, verbose = FALSE)
	err <- tryCatch(verb_score(inf, r = 51L), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "rand_score_kk_quantile_requires_median")
})

test_that("the scores do not depend on w (another assignment, same y and X: identical r); KK: flips within pairs", {
	skip_without_score_exports()
	skip_if_not_installed("quantreg")
	des <- prop_bernoulli(12, n = 80L, effect = 0.5, zeros = 5L, ones = 4L)
	for (cl in model_classes) for (est in c("conditional", "marginal_mean_diff")) {
		if (identical(est, "marginal_mean_diff") && !(cl %in% c("InferencePropBetaRegr", "InferencePropZeroOneInflatedBetaRegr"))) next
		a <- get(cl)$new(des, verbose = FALSE)
		b <- get(cl)$new(des, verbose = FALSE)
		if (!identical(est, "conditional")) { edi_test_set_estimand(a, est); edi_test_set_estimand(b, est) }
		pb <- priv_of(b)
		set.seed(13); pb$w <- sample(pb$w)
		pb$cached_values <- list()
		expect_equal(scores_of(b), scores_of(a), tolerance = 1e-8, info = paste(cl, est))
	}
	dk <- prop_kk14(14, n = 80L, effect = 0.5)
	for (cl in kk_classes) {
		a <- get(cl)$new(dk, verbose = FALSE)
		b <- get(cl)$new(dk, verbose = FALSE)
		pb <- priv_of(b)
		pid <- EDI:::kk_rand_score_pair_ids(pb)
		set.seed(15)
		w_new <- pb$w
		for (k in setdiff(unique(pid), 0L)) if (runif(1) < 0.5) w_new[pid == k] <- 1 - w_new[pid == k]
		w_new[pid == 0L] <- rbinom(sum(pid == 0L), 1, 0.5)
		pb$w <- w_new
		pb$cached_values <- list()
		expect_equal(scores_of(b), scores_of(a), tolerance = 1e-10, info = cl)
	}
})

test_that("replay designs refuse the score statistic (DECISION-v1.1.0-TODO-300e)", {
	skip_if_not_installed("quantreg")
	for (ctor in list(DesignSeqOneByOneKK21, DesignSeqOneByOneKK21stepwise)) {
		set.seed(3); n <- 40L
		des <- ctor$new(response_type = "proportion", n = n, verbose = FALSE, condition_on_ws_for_rand_tests = FALSE)
		X <- data.frame(x = rnorm(n))
		for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		des$add_all_subject_responses(stats::rbeta(n, 3, 4))
		for (cl in c(kk_classes, "InferencePropBetaRegr", "InferencePropFractionalLogit")) {
			inf <- get(cl)$new(des, verbose = FALSE)
			cnd <- NULL
			pv <- withCallingHandlers(verb_score(inf, r = 31L),
				edi_unsupported_procedure = function(cond) { cnd <<- cond; invokeRestart("muffleWarning") })
			expect_true(is.na(pv), info = cl)
			expect_identical(cnd$reason, "rand_score_requires_fixed_pairs", info = cl)
		}
	}
})

test_that("the p-value equals a hand computation on supplied permutations (verb; two-sided and one-sided)", {
	skip_without_score_exports()
	skip_if_not_installed("quantreg")
	cases <- list(list(cls = model_classes, des = prop_bernoulli(16, n = 80L, effect = 0.4, zeros = 3L, ones = 3L)),
		list(cls = kk_classes, des = prop_kk14(16, n = 80L, effect = 0.4)))
	for (cs in cases) for (cl in cs$cls) {
		inf <- get(cl)$new(cs$des, verbose = FALSE)
		p <- priv_of(inf)
		W <- p$generate_permutations(199L)$w_mat
		r <- scores_of(inf)
		t0 <- as.numeric(crossprod(W, r)); t <- sum(p$w * r)
		expect_identical(verb_score(inf, r = 199L, permutations = list(w_mat = W)), hand_pval(t0, t), info = cl)
		tol <- EDI:::rand_tie_tolerance(t0, t)
		for (alt in c("greater", "less")) {
			ref1 <- (1 + if (alt == "greater") sum(t0 >= t - tol) else sum(t0 <= t + tol)) / 200
			expect_equal(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 199L, statistic = "score",
				permutations = list(w_mat = W)), alternative = alt, control = edi_control(show_progress = FALSE))), ref1,
				info = paste(cl, alt))
		}
	}
	# ZOIB under the marginal estimand (verb estimand argument)
	des <- cases[[1L]]$des
	inf <- InferencePropZeroOneInflatedBetaRegr$new(des, verbose = FALSE)
	p <- priv_of(inf)
	W <- p$generate_permutations(199L)$w_mat
	edi_test_set_estimand(inf, "marginal_mean_diff")
	r <- scores_of(inf)
	edi_test_set_estimand(inf, "conditional")
	expect_identical(verb_score(inf, r = 199L, permutations = list(w_mat = W), estimand = "marginal_mean_diff"),
		hand_pval(as.numeric(crossprod(W, r)), sum(p$w * r)))
	# the fractional logit's private old method with type = "score" (its old method takes `type`) gives the same
	fl <- InferencePropFractionalLogit$new(des, verbose = FALSE)
	pf <- priv_of(fl)
	expect_identical(pf$compute_rand_two_sided_pval_private(r = 199L, type = "score", show_progress = FALSE,
		permutations = list(w_mat = W)), verb_score(fl, r = 199L, permutations = list(w_mat = W)))
})

test_that("transformed responses are refused; delta != 0 is the logit shift (before any null fit, so no build needed)", {
	skip_if_not_installed("quantreg")
	des <- prop_bernoulli(17)
	dk <- prop_kk14(17)
	for (cl in c(model_classes, kk_classes)) {
		inf <- get(cl)$new(if (cl %in% kk_classes) dk else des, verbose = FALSE)
		# Plan TODO-13 (DECISION-v1.1.0-TODO-300f, amended): delta != 0 is the logit shift and the score CI is offered
		# (test-randomization-score-statistic-ci-survival-proportion-count.R).
		expect_true(EDI:::rand_score_hook_takes_delta(priv_of(inf)), info = cl)
		expect_error(priv_of(inf)$compute_score_rand_pval(r = 51L, transform_responses = "logit"), "transform_responses", info = cl)
	}
})

test_that("responses near 0 / 1 and exactly 0 / 1: accepted null fits and finite p-values; ZOIB with no interior refuses", {
	skip_without_score_exports()
	skip_if_not_installed("quantreg")
	check <- function(des, label, classes = model_classes) {
		for (cl in classes) {
			inf <- get(cl)$new(des, verbose = FALSE)
			r <- scores_of(inf)
			expect_true(!is.null(r) && length(r) == des$get_n() && all(is.finite(r)), info = paste(label, cl))
			pv <- verb_score(inf, r = 99L)
			expect_true(is.finite(pv) && pv > 0 && pv <= 1, info = paste(label, cl))
		}
	}
	check(prop_bernoulli(18, n = 70L, effect = 0.4, near = TRUE, phi = 1.5), "near the bounds")
	check(prop_bernoulli(19, n = 70L, effect = 0.4, zeros = 12L, ones = 10L), "31% exact 0 / 1")
	# a ZOIB data set with no exact 0 or 1: the marginal direction is the beta part's alone
	d <- prop_bernoulli(20, n = 60L, effect = 0.4)
	z <- InferencePropZeroOneInflatedBetaRegr$new(d, verbose = FALSE)
	edi_test_set_estimand(z, "marginal_mean_diff")
	dt <- EDI:::prop_rand_score_zoib(priv_of(z), detail = TRUE)
	expect_true(isTRUE(dt$accepted))
	expect_equal(as.numeric(dt$weights[2:3]), c(0, 0))
	expect_equal(as.numeric(dt$unit_scores), dt$weights[1L] * dt$beta_scores, tolerance = 1e-12)
	# only 0s and 1s: no interior responses, so no beta part to score (NA with "null fit unavailable")
	set.seed(21)
	db <- DesignFixedBernoulli$new(n = 30L, response_type = "proportion", verbose = FALSE)
	db$add_all_subjects_to_experiment(data.frame(x1 = rnorm(30L)))
	db$assign_w_to_all_subjects()
	db$add_all_subject_responses(rbinom(30L, 1, 0.5))
	zb <- InferencePropZeroOneInflatedBetaRegr$new(db, verbose = FALSE)
	cnd <- NULL
	pv <- withCallingHandlers(verb_score(zb, r = 31L), warning = function(w) { cnd <<- w; invokeRestart("muffleWarning") })
	expect_true(is.na(pv))
	expect_match(conditionMessage(cnd), "rand_score_null_fit_unavailable|null fit", all = FALSE)
})

test_that("null size by simulation (300 reps, n = 50, alpha = 0.05) is within a loose band", {
	skip_without_score_exports()
	skip_on_cran()
	skip_if_not_installed("quantreg")
	size_of <- function(cl, make_des, reps = 300L, estimand = "conditional") {
		rej <- vapply(seq_len(reps), function(s) {
			inf <- get(cl)$new(make_des(1000L + s), verbose = FALSE)
			if (!identical(estimand, "conditional")) edi_test_set_estimand(inf, estimand)
			inf$set_seed(s)
			pv <- suppressWarnings(priv_of(inf)$compute_score_rand_pval(r = 199L))
			isTRUE(pv <= 0.05)
		}, logical(1))
		mean(rej)
	}
	for (cl in model_classes) {
		sz <- size_of(cl, function(s) prop_bernoulli(s, n = 50L, zeros = if (cl == "InferencePropZeroOneInflatedBetaRegr") 4L else 0L,
			ones = if (cl == "InferencePropZeroOneInflatedBetaRegr") 3L else 0L))
		expect_true(sz >= 0.01 && sz <= 0.10, info = paste(cl, sz))
	}
	sz <- size_of("InferencePropZeroOneInflatedBetaRegr", function(s) prop_bernoulli(s, n = 50L, zeros = 4L, ones = 3L),
		estimand = "marginal_mean_diff")
	expect_true(sz >= 0.01 && sz <= 0.10, info = paste("ZOIB marginal", sz))
	for (cl in kk_classes) {
		sz <- size_of(cl, function(s) prop_kk14(s, n = 50L))
		expect_true(sz >= 0.01 && sz <= 0.10, info = paste(cl, sz))
	}
})

test_that("the score p-value agrees with the refit statistic's p-value on the same data, and is faster", {
	skip_without_score_exports()
	skip_on_cran()
	agree <- function(cl, reps = 25L) {
		res <- t(vapply(seq_len(reps), function(s) {
			des <- prop_bernoulli(2000L + s, n = 50L, effect = 1.2 * (s - 1) / (reps - 1))
			a <- get(cl)$new(des, verbose = FALSE); a$set_seed(s)
			b <- get(cl)$new(des, verbose = FALSE); b$set_seed(s)
			t0 <- proc.time()[["elapsed"]]
			ps <- verb_score(a, r = 199L)
			t1 <- proc.time()[["elapsed"]]
			pr <- edi_result_strip(b$compute_pval(procedure = edi_randomization(r = 199L), control = edi_control(show_progress = FALSE)))
			t2 <- proc.time()[["elapsed"]]
			c(score = ps, refit = pr, t_score = t1 - t0, t_refit = t2 - t1)
		}, numeric(4)))
		list(cor = stats::cor(res[, "score"], res[, "refit"], use = "complete.obs"),
			t_score = sum(res[, "t_score"]), t_refit = sum(res[, "t_refit"]))
	}
	for (cl in c("InferencePropBetaRegr", "InferencePropFractionalLogit")) {
		a <- agree(cl)
		expect_gt(a$cor, 0.9, label = cl)
		expect_lt(a$t_score, a$t_refit, label = cl)
	}
})
