library(testthat)
library(EDI)

# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-3): the score randomization statistic
# (edi_randomization(statistic = "score"); compute_rand_two_sided_pval(type = "score") where the old method has `type`)
# for the continuous model classes: InferenceContinOLS, InferenceContinLin, InferenceContinRobustRegr,
# InferenceContinQuantileRegr and the KK one-likelihood InferenceContinKKOLSOneLik, InferenceContinKKRobustRegrOneLik,
# InferenceContinKKQuantileRegrOneLik. Each class's private rand_score_residuals() returns the per-unit scores r_i of
# its treatment coefficient at the null fit (every term containing w removed), computed by the C++ cores
# ols_null_unit_scores_cpp(), robust_null_unit_scores_cpp(), quantile_null_rank_scores_cpp() and (KK)
# kk_stacked_null_design_cpp() / kk_stacked_row_scores_to_units_cpp(). Checked here: the scores against test-only R
# references and the classes' own stacked fits (sum_i w_i r_i equals the stacked model's treatment score), numeric
# derivatives, the Lin null without the w x Xc interactions, KK orientation invariance, the replay-design refusal
# (KK21 and KK21stepwise), p-values against a hand
# computation on supplied permutations (verb and old method), the transform refusal (delta != 0 is the additive shift,
# plan TODO-13), the KK quantile tau
# refusal, null size by simulation and agreement with the refit statistic's p-value.

score_exports_loaded <- function() {
	ok <- tryCatch({
		EDI:::ols_null_unit_scores_cpp(cbind(1, c(0, 1, 2)), c(1, 2, 4))
		EDI:::robust_null_unit_scores_cpp(cbind(1, c(0, 1, 2)), c(1, 2, 4))
		EDI:::quantile_null_rank_scores_cpp(cbind(1, c(0, 1, 2)), c(0, 1, -1), 0.5)
		d <- EDI:::kk_stacked_null_design_cpp(c(1, 2, 4), matrix(numeric(0), 3, 0), c(1L, 1L, 0L))
		EDI:::kk_stacked_row_scores_to_units_cpp(c(1, 1), d$unit_a, d$unit_b, 3L)
		TRUE
	}, error = function(e) FALSE)
	isTRUE(ok)
}
skip_without_score_exports <- function() {
	skip_if_not(score_exports_loaded(),
		"needs the owner's build: the v1.1.0-TODO-300 continuous score exports are not in the loaded EDI.so")
}
skip_if_not_installed("quantreg")

cont_bernoulli <- function(seed, n = 50L, effect = 0, errors = c("normal", "t3")) {
	errors <- match.arg(errors)
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	eps <- if (errors == "normal") rnorm(n) else rt(n, df = 3)
	des$add_all_subject_responses(effect * des$get_w() + 0.6 * X$x1 + eps)
	des
}

cont_kk14 <- function(seed, n = 50L, effect = 0, errors = c("normal", "t3")) {
	errors <- match.arg(errors)
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(response_type = "continuous", n = n, verbose = FALSE)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	eps <- if (errors == "normal") rnorm(n) else rt(n, df = 3)
	des$add_all_subject_responses(effect * des$get_w() + 0.8 * X$x1 + eps)
	des
}

priv_of <- function(inf) inf$.__enclos_env__$private
scores_of <- function(inf) priv_of(inf)$rand_score_residuals()
null_design_of <- function(inf) {
	p <- priv_of(inf)
	X <- if (is.function(p$build_lin_design_matrix)) p$build_lin_design_matrix() else p$create_design_matrix()
	EDI:::continuous_rand_score_null_design(X)
}

hand_pval <- function(t0s, t) {
	tol <- EDI:::rand_tie_tolerance(t0s, t)
	ge <- sum(t0s >= t - tol); le <- sum(t0s <= t + tol)
	min(1, 2 * (1 + min(ge, le)) / (1 + length(t0s)))
}

# Test-only R references (the package computes these in C++ only, DECISION-v1.1.0-TODO-300b).
huber_psi <- function(u, c = 1.345) pmax(-c, pmin(c, u))
huber_rho <- function(u, c = 1.345) ifelse(abs(u) <= c, u^2 / 2, c * abs(u) - c^2 / 2)
bisq_psi <- function(u, c = 4.685) ifelse(abs(u) <= c, u * (1 - (u / c)^2)^2, 0)
bisq_rho <- function(u, c = 4.685) ifelse(abs(u) <= c, c^2 / 6 * (1 - (1 - (u / c)^2)^3), c^2 / 6)
mad0 <- function(e) median(abs(e)) / 0.6745
# "MM" as the kernel runs it: least-squares start, scale fixed at the start's MAD, bisquare IRLS.
mm_reference <- function(X, y, maxit = 50L, tol = 1e-7) {
	b <- qr.coef(qr(X), y); s <- mad0(y - X %*% b)
	for (it in seq_len(maxit)) {
		u <- drop(y - X %*% b) / s
		wt <- ifelse(abs(u) <= 4.685, (1 - (u / 4.685)^2)^2, 0)
		b_new <- qr.coef(qr(X * sqrt(wt)), y * sqrt(wt))
		done <- sqrt(sum((b_new - b)^2)) / (sqrt(sum(b_new^2)) + 1e-10) < tol
		b <- b_new
		if (done) break
	}
	e <- drop(y - X %*% b)
	list(e = e, s = s, r = unname(bisq_psi(e / s)))
}

model_classes <- c("InferenceContinOLS", "InferenceContinLin", "InferenceContinRobustRegr", "InferenceContinQuantileRegr")
kk_classes <- c("InferenceContinKKOLSOneLik", "InferenceContinKKRobustRegrOneLik", "InferenceContinKKQuantileRegrOneLik")

test_that("the continuous model classes are in the generated score class list", {
	cls <- EDI:::edi_rand_score_statistic_classes()
	expect_true(all(c(model_classes, kk_classes) %in% cls))
	expect_false(any(c("InferenceAllSimpleAverageDiff", "InferenceAllSimpleMeanDiffPooledVar", "InferenceAllSimpleWilcox",
		"InferenceBaiAdjustedTKK14", "InferenceBaiAdjustedTKK21") %in% cls))
	# InferenceContinKKGLMM joined in plan TODO-9 (test-randomization-score-statistic-kk-mixed.R)
	# the proportion quantile classes joined in plan TODO-7 (test-randomization-score-statistic-proportion.R)
})

test_that("OLS: r is the null residual vector, sum(w * r) / sigma^2 is the class's score at the null, numeric derivative", {
	skip_without_score_exports()
	des <- cont_bernoulli(1, effect = 0.4)
	inf <- InferenceContinOLS$new(des, verbose = FALSE)
	p <- priv_of(inf)
	r <- scores_of(inf)
	X0 <- null_design_of(inf)
	expect_equal(r, unname(stats::lm.fit(X0, p$y)$residuals), tolerance = 1e-10)
	spec <- p$get_likelihood_test_spec()
	expect_equal(sum(p$w * r) / p$cached_mod$sigma2_hat, spec$score(spec$fit_null(0))[spec$j], tolerance = 1e-9)
	g <- function(b) -0.5 * sum((r - p$w * b)^2)
	h <- 1e-5
	expect_equal((g(h) - g(-h)) / (2 * h), sum(p$w * r), tolerance = 1e-6)
	expect_equal(EDI:::ols_null_unit_scores_cpp(X0, p$y)$rank, ncol(X0))
})

test_that("Lin: the null fit drops the w x Xc interactions, so the scores do not depend on w", {
	skip_without_score_exports()
	des <- cont_bernoulli(2, effect = 0.4)
	lin <- InferenceContinLin$new(des, verbose = FALSE)
	p <- priv_of(lin)
	X0 <- null_design_of(lin)
	expect_false(any(colnames(X0) == "treatment" | startsWith(colnames(X0), "treatment:")))
	r <- scores_of(lin)
	expect_equal(r, unname(stats::lm.fit(cbind(1, as.matrix(p$get_X())), p$y)$residuals), tolerance = 1e-10)
	expect_equal(r, scores_of(InferenceContinOLS$new(des, verbose = FALSE)), tolerance = 1e-10)
	# Same responses and covariates, another assignment: identical scores.
	lin2 <- InferenceContinLin$new(des, verbose = FALSE)
	p2 <- priv_of(lin2)
	set.seed(99); p2$w <- sample(p$w)
	p2$cached_values <- list()
	expect_equal(scores_of(lin2), r, tolerance = 1e-12)
	# A null that kept the interactions (fitted with the observed w) would not be w-free.
	X_int <- p$build_lin_design_matrix()
	keep_int <- X_int[, colnames(X_int) != "treatment", drop = FALSE]
	expect_gt(max(abs(stats::lm.fit(keep_int, p$y)$residuals - r)), 1e-6)
})

test_that("robust regression: psi(e / s) at the null fit against MASS::rlm (M) and an R IRLS (MM); numeric derivative", {
	skip_without_score_exports()
	skip_if_not_installed("MASS")
	des <- cont_bernoulli(3, effect = 0.4, errors = "t3")
	for (method in c("M", "MM")) {
		inf <- InferenceContinRobustRegr$new(des, method = method, verbose = FALSE)
		p <- priv_of(inf)
		X0 <- null_design_of(inf)
		r <- scores_of(inf)
		fit <- EDI:::robust_null_unit_scores_cpp(X0, p$y, method = method)
		expect_true(fit$converged, info = method)
		expect_equal(r, fit$unit_scores, info = method)
		if (method == "M") {
			ref <- MASS::rlm(x = X0, y = p$y, method = "M", scale.est = "MAD", maxit = 50, acc = 1e-7)
			expect_equal(r, unname(huber_psi(ref$residuals / ref$s)), tolerance = 1e-5, info = method)
			rho <- huber_rho
		} else {
			ref <- mm_reference(X0, p$y)
			expect_equal(r, ref$r, tolerance = 1e-5, info = method)
			rho <- bisq_rho
		}
		# The null fit solves its estimating equations: X_null' psi = 0.
		expect_lt(max(abs(crossprod(X0, r))), 1e-4 * length(r))
		# d/d beta_T of -sum rho((e - w b) / s) at 0 is sum(w psi(e / s)) / s.
		e <- fit$residuals; s <- fit$scale
		g <- function(b) -sum(rho((e - p$w * b) / s))
		h <- 1e-6 * s
		expect_equal((g(h) - g(-h)) / (2 * h) * s, sum(p$w * r), tolerance = 1e-5, info = method)
	}
})

test_that("quantile regression: Koenker rank scores equal quantreg's dual, subgradient check, ties", {
	skip_without_score_exports()
	des <- cont_bernoulli(4, effect = 0.4)
	for (tau in c(0.5, 0.3)) {
		inf <- InferenceContinQuantileRegr$new(des, tau = tau, verbose = FALSE)
		p <- priv_of(inf)
		X0 <- null_design_of(inf)
		r <- scores_of(inf)
		fit <- quantreg::rq.fit(X0, p$y, tau = tau, method = "br")
		expect_equal(r, fit$dual - (1 - tau), tolerance = 1e-8, info = tau)
		expect_lt(max(abs(crossprod(X0, r))), 1e-8)
		expect_true(all(r >= tau - 1 - 1e-12 & r <= tau + 1e-12))
		# Right derivative of -sum rho_tau(e - w b) at b = 0: units off the fit give w_i r_i, units on it w_i (tau - 1).
		e <- as.numeric(fit$residuals)
		on_fit <- abs(e) < 1e-9
		rho_tau <- function(u) u * (tau - (u < 0))
		h <- 1e-8
		expect_equal((-sum(rho_tau(e - p$w * h)) + sum(rho_tau(e))) / h,
			sum(p$w[!on_fit] * r[!on_fit]) + sum(p$w[on_fit]) * (tau - 1), tolerance = 1e-5, info = tau)
	}
	# Tied responses: more units on the fit than parameters; scores stay in [tau - 1, tau] and tied units on the
	# fit get one common (minimum-norm) value.
	set.seed(5); n <- 40
	X0 <- cbind(1, rep(0:1, each = n / 2))
	y <- round(rnorm(n))
	e <- as.numeric(suppressWarnings(quantreg::rq.fit(X0, y, tau = 0.5, method = "br"))$residuals)
	out <- EDI:::quantile_null_rank_scores_cpp(X0, e, 0.5)
	expect_gt(out$n_basic, ncol(X0))
	expect_true(all(out$unit_scores >= -0.5 - 1e-12 & out$unit_scores <= 0.5 + 1e-12))
	expect_lt(out$dual_residual, 1e-8)
	on_fit <- abs(e) < 1e-9
	for (g in 0:1) {
		idx <- on_fit & X0[, 2] == g
		if (sum(idx) > 1L) expect_lt(diff(range(out$unit_scores[idx])), 1e-10)
	}
})

# The class's own stacked model (pair-difference rows + reservoir rows; treatment column j) fit without the
# treatment column: its treatment score sum_rows X[, j] psi(e_row) must equal sum_i w_i r_i.
kk_stacked_reference_score <- function(inf, row_psi) {
	data <- EDI:::kk_stacked_linear_model_data(priv_of(inf), "test_reference_design")
	row_psi(data$X[, -data$j_treat, drop = FALSE], data$y, data$X[, data$j_treat])
}

test_that("KK one-likelihood classes: sum(w * r) is the stacked model's treatment score at the null; w-free pairs", {
	skip_without_score_exports()
	skip_if_not_installed("MASS")
	des <- cont_kk14(6, effect = 0.5, errors = "t3")
	ols <- InferenceContinKKOLSOneLik$new(des, verbose = FALSE)
	p <- priv_of(ols)
	if (is.null(p$cached_values$KKstats)) p$compute_basic_match_data()
	kk <- p$cached_values$KKstats
	expect_true(kk$m > 0 && kk$nRT > 0 && kk$nRC > 0)
	r_ols <- scores_of(ols)
	ref_ols <- kk_stacked_reference_score(ols, function(X0, y, xj) sum(xj * stats::lm.fit(X0, y)$residuals))
	expect_equal(sum(p$w * r_ols), ref_ols, tolerance = 1e-9)
	rob <- InferenceContinKKRobustRegrOneLik$new(des, method = "M", verbose = FALSE)
	r_rob <- scores_of(rob)
	ref_rob <- kk_stacked_reference_score(rob, function(X0, y, xj) {
		f <- MASS::rlm(x = X0, y = y, method = "M", scale.est = "MAD", maxit = 100, acc = 1e-10)
		sum(xj * huber_psi(f$residuals / f$s))
	})
	expect_equal(sum(p$w * r_rob), ref_rob, tolerance = 1e-4)
	qr <- InferenceContinKKQuantileRegrOneLik$new(des, verbose = FALSE)
	r_qr <- scores_of(qr)
	ref_qr <- kk_stacked_reference_score(qr, function(X0, y, xj) sum(xj * (quantreg::rq.fit(X0, y, tau = 0.5, method = "br")$dual - 0.5)))
	expect_equal(sum(p$w * r_qr), ref_qr, tolerance = 1e-8)
	# Pair members get opposite scores; flipping treatment within pairs and re-drawing the reservoir leaves r unchanged.
	pid <- EDI:::kk_rand_score_pair_ids(p)
	for (k in setdiff(unique(pid), 0L)) expect_equal(sum(r_ols[pid == k]), 0, tolerance = 1e-12)
	for (cl in kk_classes) {
		a <- get(cl)$new(des, verbose = FALSE)
		r_a <- scores_of(a)
		b <- get(cl)$new(des, verbose = FALSE)
		pb <- priv_of(b)
		set.seed(11)
		w_new <- pb$w
		for (k in setdiff(unique(pid), 0L)) if (runif(1) < 0.5) w_new[pid == k] <- 1 - w_new[pid == k]
		w_new[pid == 0L] <- rbinom(sum(pid == 0L), 1, 0.5)
		pb$w <- w_new
		pb$cached_values <- list()
		expect_equal(scores_of(b), r_a, tolerance = 1e-10, info = cl)
	}
})

test_that("KK quantile regression refuses the score statistic with pairs at tau != 0.5", {
	skip_without_score_exports()
	inf <- InferenceContinKKQuantileRegrOneLik$new(cont_kk14(7), tau = 0.3, verbose = FALSE)
	err <- tryCatch(inf$compute_pval(procedure = edi_randomization(r = 51L, statistic = "score")), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "rand_score_kk_quantile_requires_median")
})

test_that("replay designs refuse the score statistic for the KK classes, KK21stepwise included (DECISION-v1.1.0-TODO-300e)", {
	for (ctor in list(DesignSeqOneByOneKK21, DesignSeqOneByOneKK21stepwise)) {
		set.seed(3); n <- 40L
		des <- ctor$new(response_type = "continuous", n = n, verbose = FALSE, condition_on_ws_for_rand_tests = FALSE)
		X <- data.frame(x = rnorm(n)); y <- 0.5 * X$x + rnorm(n)
		for (t in seq_len(n)) {
			des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
			EDI:::add_bounded_response_to_design(des, t, list(y = y[t], y_L = NA, y_R = NA))
		}
		for (cl in kk_classes) {
			inf <- get(cl)$new(des, verbose = FALSE)
			w <- NULL
			pv <- withCallingHandlers(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 31L, statistic = "score"),
				control = edi_control(show_progress = FALSE))),
				edi_unsupported_procedure = function(cond) { w <<- cond; invokeRestart("muffleWarning") })
			expect_true(is.na(pv), info = cl)
			expect_identical(w$reason, "rand_score_requires_fixed_pairs", info = cl)
		}
	}
})

test_that("the p-value equals a hand computation on supplied permutations, through the verb and the old method", {
	skip_without_score_exports()
	cases <- list(list(cls = model_classes, des = cont_bernoulli(8, effect = 0.3)),
		list(cls = kk_classes, des = cont_kk14(8, effect = 0.3)))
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
		# The default statistic is unchanged (opt-in): a different, refit-based value on the same draws.
		pv_default <- edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 199L, permutations = list(w_mat = W)),
			control = edi_control(show_progress = FALSE)))
		expect_true(is.finite(pv_default), info = cl)
	}
})

# Plan TODO-13 (2026-12-06): these classes are additive-shift classes, so delta != 0 is now the sharp null
# y(1) = y(0) + delta (checked in test-randomization-score-statistic-continuous-ci.R); transforms stay refused.
test_that("transformed responses are refused; delta != 0 is the additive shift", {
	skip_without_score_exports()
	des <- cont_bernoulli(9)
	for (cl in model_classes) {
		inf <- get(cl)$new(des, verbose = FALSE)
		pv <- edi_result_strip(inf$compute_pval(delta = 0.5, procedure = edi_randomization(r = 51L, statistic = "score"),
			control = edi_control(show_progress = FALSE)))
		expect_true(is.finite(pv) && pv > 0 && pv <= 1, info = cl)
		expect_error(priv_of(inf)$compute_score_rand_pval(r = 51L, transform_responses = "log"), "transform_responses", info = cl)
	}
	ols <- InferenceContinOLS$new(des, verbose = FALSE)
	expect_true(is.finite(edi_test_removed_method(ols, "compute_rand_two_sided_pval")(r = 51L, delta = 0.5, type = "score")))
	expect_error(edi_test_removed_method(ols, "compute_rand_two_sided_pval")(r = 51L, delta = 0.5, type = "score", transform_responses = "log"), "transform_responses")
	kk <- InferenceContinKKOLSOneLik$new(cont_kk14(9), verbose = FALSE)
	expect_true(is.finite(edi_result_strip(kk$compute_pval(delta = 0.5, procedure = edi_randomization(r = 51L, statistic = "score"),
		control = edi_control(show_progress = FALSE)))))
})

test_that("null size by simulation (300 reps, n = 50, alpha = 0.05) is within a loose band", {
	skip_without_score_exports()
	skip_on_cran()
	size_of <- function(cl, make_des, reps = 300L) {
		rej <- vapply(seq_len(reps), function(s) {
			inf <- get(cl)$new(make_des(1000L + s), verbose = FALSE)
			inf$set_seed(s)
			# The shared private method the verb dispatches to (the verb itself is checked above); keeps 1,200 p-values cheap.
			pv <- priv_of(inf)$compute_score_rand_pval(r = 199L)
			isTRUE(pv <= 0.05)
		}, logical(1))
		mean(rej)
	}
	for (cl in c("InferenceContinOLS", "InferenceContinRobustRegr", "InferenceContinQuantileRegr")) {
		sz <- size_of(cl, function(s) cont_bernoulli(s, errors = "t3"))
		expect_true(sz >= 0.01 && sz <= 0.10, info = paste(cl, sz))
	}
	sz <- size_of("InferenceContinKKOLSOneLik", function(s) cont_kk14(s))
	expect_true(sz >= 0.01 && sz <= 0.10, info = paste("InferenceContinKKOLSOneLik", sz))
})

test_that("the score p-value agrees with the refit statistic's p-value on the same data", {
	skip_without_score_exports()
	skip_on_cran()
	agree <- function(cl, make_des, reps = 25L) {
		ps <- t(vapply(seq_len(reps), function(s) {
			des <- make_des(2000L + s, effect = 0.8 * (s - 1) / (reps - 1))
			a <- get(cl)$new(des, verbose = FALSE); a$set_seed(s)
			b <- get(cl)$new(des, verbose = FALSE); b$set_seed(s)
			c(score = edi_result_strip(a$compute_pval(procedure = edi_randomization(r = 199L, statistic = "score"),
					control = edi_control(show_progress = FALSE))),
				refit = edi_result_strip(b$compute_pval(procedure = edi_randomization(r = 199L),
					control = edi_control(show_progress = FALSE))))
		}, numeric(2)))
		stats::cor(ps[, "score"], ps[, "refit"])
	}
	for (cl in c("InferenceContinOLS", "InferenceContinLin", "InferenceContinRobustRegr"))
		expect_gt(agree(cl, function(s, effect) cont_bernoulli(s, effect = effect)), 0.9, label = cl)
	expect_gt(agree("InferenceContinKKOLSOneLik", function(s, effect) cont_kk14(s, effect = effect)), 0.9)
})
