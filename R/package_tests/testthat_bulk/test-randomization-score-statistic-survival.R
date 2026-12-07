library(testthat)
library(EDI)

# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-8): the score randomization statistic
# (edi_randomization(statistic = "score")) for the survival model classes: InferenceSurvivalCoxPHRegr,
# InferenceSurvivalStratCoxPHRegr, InferenceSurvivalKKLWACoxPHOneLik, InferenceSurvivalKKStratCoxPHOneLik (Breslow
# martingale residuals of the treatment-free null partial-likelihood fit: the (stratified) log-rank-type score) and
# InferenceSurvivalWeibullRegr, InferenceSurvivalKKWeibullMarginal (d log L_i / d eta_i at the treatment-free Weibull AFT
# null fit, general censoring included). Each class's private rand_score_residuals() returns the per-unit scores r_i,
# computed by the C++ cores cox_null_unit_scores_cpp() and weibull_null_unit_scores_cpp(), which polish the kernels'
# null fits by damped Newton. Checked here: the null fits and residuals against survival::coxph(ties = "breslow") /
# survival::survreg(dist = "weibull"), the no-covariate score against survival::survdiff's log-rank statistic, the
# per-unit scores against numeric derivatives of test-only R log-likelihoods, sum_i w_i r_i against the kernels' total
# treatment score on the design that carries w, w-invariance (KK: flips within pairs), the replay-design refusal,
# p-values against a hand computation on supplied permutations, the delta / transform refusals, the model-free classes'
# refusal (DECISION-v1.1.0-TODO-300d), the interval-censored Cox refusal, heavy censoring, heavy ties, strata with one
# event, null size by simulation and agreement / timing against the refit statistic.

score_exports_loaded <- function() {
	ok <- tryCatch({
		EDI:::cox_null_unit_scores_cpp(c(1, 2, 3, 4), c(1, 0, 1, 1), matrix(numeric(0), 4, 0))
		EDI:::weibull_null_unit_scores_cpp(matrix(1, 4, 1), c(1, 2, 3, 4), dead = c(1, 0, 1, 1))
		TRUE
	}, error = function(e) FALSE)
	isTRUE(ok)
}
skip_without_score_exports <- function() {
	skip_if_not(score_exports_loaded(),
		"needs the owner's build: the v1.1.0-TODO-300 survival score exports are not in the loaded EDI.so")
}

add_surv <- function(des, y, d) {
	des$add_all_subject_responses(ys = ifelse(d == 1, y, NA_real_), y_Ls = ifelse(d == 1, NA_real_, y),
		y_Rs = ifelse(d == 1, NA_real_, Inf))
}
# Weibull event times (shape 1.5) with exponential censoring at rate cens (0.3: ~30% censored); `ties` rounds the
# observed times up to that many distinct values; `strat` adds a three-level covariate s.
surv_bernoulli <- function(seed, n = 60L, effect = 0, cens = 0.3, ties = NULL, strat = FALSE, p = 2L) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	X <- as.data.frame(matrix(rnorm(n * p), n))
	names(X) <- paste0("x", seq_len(ncol(X)))
	if (strat) X$s <- sample(1:3, n, replace = TRUE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	lp <- effect * w + 0.5 * X$x1 + (if (strat) 0.4 * X$s else 0)
	t <- stats::rweibull(n, 1.5, exp(lp))
	cz <- if (cens > 0) stats::rexp(n, cens) else rep(Inf, n)
	y <- pmin(t, cz); d <- as.numeric(t <= cz)
	if (!is.null(ties)) y <- ceiling(y / max(y) * ties)
	add_surv(des, y, d)
	des
}
surv_kk14 <- function(seed, n = 60L, effect = 0, cens = 0.3) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(response_type = "survival", n = n, verbose = FALSE)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	t <- stats::rweibull(n, 1.5, exp(effect * w + 0.8 * X$x1))
	cz <- stats::rexp(n, cens)
	add_surv(des, pmin(t, cz), as.numeric(t <= cz))
	des
}

priv_of <- function(inf) inf$.__enclos_env__$private
scores_of <- function(inf) priv_of(inf)$rand_score_residuals()
hand_pval <- function(t0s, t) {
	tol <- EDI:::rand_tie_tolerance(t0s, t)
	ge <- sum(t0s >= t - tol); le <- sum(t0s <= t + tol)
	min(1, 2 * (1 + min(ge, le)) / (1 + length(t0s)))
}
verb_score <- function(inf, ...) edi_result_strip(inf$compute_pval(procedure = edi_randomization(statistic = "score", ...),
	control = edi_control(show_progress = FALSE)))
surv_of <- function(p) survival::Surv(as.numeric(p$y), as.numeric(p$dead))
coxph_ctrl <- survival::coxph.control(eps = 1e-11, toler.chol = 1e-13, iter.max = 100)

# Test-only R log-likelihoods (the package computes the scores in C++ only, DECISION-v1.1.0-TODO-300b).
cox_ll <- function(Z, y, d, beta, strata = NULL) -EDI:::.cox_neg_loglik_breslow_r(Z, y, d, beta, strata = strata)
weib_ll_units <- function(eta, sigma, kind, t, L, R) {
	z <- function(v) pmin((log(v) - eta) / sigma, 700)
	S <- function(v, lim) ifelse(is.finite(v) & v > 0, exp(-exp(z(v))), lim)
	out <- numeric(length(eta))
	e <- kind == 0; out[e] <- (z(t) - log(sigma) - log(t) - exp(z(t)))[e]
	rc <- kind == 1; out[rc] <- (-exp(z(t)))[rc]
	g <- kind == 2; out[g] <- log(S(L, 1) - S(R, 0))[g]
	out
}

cox_classes <- c("InferenceSurvivalCoxPHRegr", "InferenceSurvivalStratCoxPHRegr")
weib_classes <- "InferenceSurvivalWeibullRegr"
kk_classes <- c("InferenceSurvivalKKLWACoxPHOneLik", "InferenceSurvivalKKStratCoxPHOneLik", "InferenceSurvivalKKWeibullMarginal")
model_classes <- c(cox_classes, weib_classes)
model_free <- c("InferenceSurvivalLogRank", "InferenceSurvivalGehanWilcox", "InferenceSurvivalKMDiff",
	"InferenceSurvivalRestrictedMeanDiff")

test_that("the survival model classes are in the generated score class list; model-free, frailty and IVWC classes are not", {
	cls <- EDI:::edi_rand_score_statistic_classes()
	expect_true(all(c(model_classes, kk_classes) %in% cls))
	# the normal / log-gamma frailty OneLik classes joined in plan TODO-9 (test-randomization-score-statistic-kk-mixed.R)
	expect_false(any(c(model_free, "InferenceSurvivalKKStratCoxPHIVWC",
		"InferenceSurvivalKKLWACoxPHIVWC", "InferenceSurvivalKKRankRegrIVWC", "InferenceSurvivalDepCensTransformRegr") %in% cls))
})

test_that("model-free survival classes refuse the score statistic (DECISION-v1.1.0-TODO-300d)", {
	des <- surv_bernoulli(1)
	for (cl in model_free) {
		inf <- get(cl)$new(des, verbose = FALSE)
		expect_error(verb_score(inf, r = 51L), class = "edi_unsupported_procedure", info = cl)
	}
})

test_that("Cox: null fit and residuals = coxph(ties = 'breslow'), stationary, per-unit numeric derivatives, kernel score", {
	skip_without_score_exports()
	des <- surv_bernoulli(2, effect = 0.5)
	inf <- InferenceSurvivalCoxPHRegr$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); d <- as.numeric(p$dead); w <- as.numeric(p$w)
	r <- scores_of(inf)
	dt <- EDI:::cox_rand_score_residuals(p, detail = TRUE)
	expect_true(isTRUE(dt$converged) && isTRUE(dt$accepted))
	expect_lt(dt$max_abs_null_score, 1e-10 * length(y))
	X <- dt$X[, as.integer(dt$kept_columns), drop = FALSE]
	fit <- survival::coxph(surv_of(p) ~ X, ties = "breslow", control = coxph_ctrl)
	expect_equal(as.numeric(dt$beta), unname(stats::coef(fit)), tolerance = 1e-8)
	expect_equal(r, unname(stats::residuals(fit, type = "martingale")), tolerance = 1e-8)
	expect_equal(sum(r), 0, tolerance = 1e-10)
	expect_equal(unname(drop(crossprod(X, r))), rep(0, ncol(X)), tolerance = 1e-8)
	# sum(w r) is the kernel's total treatment score at (beta_T = 0, beta)
	expect_equal(sum(w * r), EDI:::get_coxph_score_cpp(cbind(w, X), y, d, c(0, dt$beta))[1], tolerance = 1e-9)
	# r_j is the derivative of the null partial log-likelihood in a coefficient on the unit indicator e_j
	for (j in c(1L, 7L, which(d == 0)[1L], which.max(y))) {
		ej <- replace(numeric(length(y)), j, 1)
		f <- function(b) cox_ll(cbind(ej, X), y, d, c(b, dt$beta))
		expect_equal((f(1e-5) - f(-1e-5)) / 2e-5, r[j], tolerance = 1e-6, info = j)
	}
	# and in the treatment coefficient: the numeric total score
	f <- function(b) cox_ll(cbind(w, X), y, d, c(b, dt$beta))
	expect_equal((f(1e-5) - f(-1e-5)) / 2e-5, sum(w * r), tolerance = 1e-6)
})

test_that("Cox with no covariates: sum(w r) is the log-rank statistic (survdiff observed - expected, treated arm)", {
	skip_without_score_exports()
	for (seed in 3:5) {
		des <- surv_bernoulli(seed, effect = 0.4, ties = if (seed == 5) 8 else NULL)
		inf <- InferenceSurvivalCoxPHRegr$new(des, model_formula = ~ 1, verbose = FALSE)
		p <- priv_of(inf)
		r <- scores_of(inf)
		w <- as.numeric(p$w)
		sd <- survival::survdiff(surv_of(p) ~ w)
		expect_equal(sum(w * r), unname(sd$obs[2] - sd$exp[2]), tolerance = 1e-9, info = seed)
	}
})

test_that("stratified Cox: covariate strata, coxph(strata()) residuals, stratified log-rank, every unit kept", {
	skip_without_score_exports()
	des <- surv_bernoulli(6, n = 90L, effect = 0.5, strat = TRUE, p = 1L)
	inf <- InferenceSurvivalStratCoxPHRegr$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); d <- as.numeric(p$dead); w <- as.numeric(p$w)
	r <- scores_of(inf)
	dt <- EDI:::strat_cox_rand_score_residuals(p, detail = TRUE)
	expect_true(!is.null(dt$strata) && length(unique(dt$strata)) == 3L)
	expect_equal(dt$n_strata, 3L)
	X <- dt$X[, as.integer(dt$kept_columns), drop = FALSE]
	s <- dt$strata
	fit <- survival::coxph(surv_of(p) ~ X + strata(s), ties = "breslow", control = coxph_ctrl)
	expect_equal(as.numeric(dt$beta), unname(stats::coef(fit)), tolerance = 1e-8)
	expect_equal(r, unname(stats::residuals(fit, type = "martingale")), tolerance = 1e-8)
	for (k in unique(s)) expect_equal(sum(r[s == k]), 0, tolerance = 1e-10)
	expect_equal(sum(w * r), EDI:::get_stratified_coxph_score_cpp(cbind(w, X), y, d, as.integer(s), c(0, dt$beta))[1],
		tolerance = 1e-9)
	# no linear covariates: the stratified log-rank statistic
	X0 <- matrix(numeric(0), length(y), 0)
	r0 <- EDI:::cox_rand_score_residuals(p, X = X0, strata = s)
	sd <- survival::survdiff(surv_of(p) ~ w + strata(s))
	expect_equal(sum(w * r0), unname(sum(as.matrix(sd$obs)[2, ]) - sum(as.matrix(sd$exp)[2, ])), tolerance = 1e-9)
})

test_that("KK stratified Cox: pair strata (reservoir one stratum) = coxph(strata(pair)); KK LWA Cox = the marginal Cox", {
	skip_without_score_exports()
	des <- surv_kk14(7, n = 80L, effect = 0.4)
	inf <- InferenceSurvivalKKStratCoxPHOneLik$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); d <- as.numeric(p$dead); w <- as.numeric(p$w)
	pid <- EDI:::kk_rand_score_pair_ids(p)
	expect_gt(sum(pid > 0L), 10L); expect_gt(sum(pid == 0L), 3L)
	r <- scores_of(inf)
	dt <- EDI:::cox_rand_score_residuals(p, strata = pid, detail = TRUE)
	X <- dt$X[, as.integer(dt$kept_columns), drop = FALSE]
	fit <- survival::coxph(surv_of(p) ~ X + strata(pid), ties = "breslow", control = coxph_ctrl)
	expect_equal(as.numeric(dt$beta), unname(stats::coef(fit)), tolerance = 1e-7)
	expect_equal(r, unname(stats::residuals(fit, type = "martingale")), tolerance = 1e-7)
	for (k in unique(pid)) expect_equal(sum(r[pid == k]), 0, tolerance = 1e-10)
	expect_equal(sum(w * r), EDI:::get_stratified_coxph_score_cpp(cbind(w, X), y, d, as.integer(pid), c(0, dt$beta))[1],
		tolerance = 1e-9)
	lwa <- InferenceSurvivalKKLWACoxPHOneLik$new(des, verbose = FALSE)
	r_lwa <- scores_of(lwa)
	fit_m <- survival::coxph(surv_of(p) ~ as.matrix(p$get_X()), ties = "breslow", control = coxph_ctrl)
	expect_equal(r_lwa, unname(stats::residuals(fit_m, type = "martingale")), tolerance = 1e-7)
})

test_that("Weibull AFT: null fit = survreg, stationary, per-unit numeric derivatives, kernel score; KK marginal = pooled", {
	skip_without_score_exports()
	des <- surv_bernoulli(8, effect = 0.5)
	inf <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); d <- as.numeric(p$dead); w <- as.numeric(p$w)
	r <- scores_of(inf)
	dt <- EDI:::weibull_rand_score_residuals(p, detail = TRUE)
	expect_true(isTRUE(dt$converged) && isTRUE(dt$accepted) && !isTRUE(dt$general))
	X <- dt$X
	fit <- survival::survreg(surv_of(p) ~ X[, -1L], dist = "weibull",
		control = survival::survreg.control(rel.tolerance = 1e-13, maxiter = 200))
	expect_equal(as.numeric(dt$params), unname(c(stats::coef(fit), log(fit$scale))), tolerance = 1e-6)
	expect_equal(-dt$neg_loglik, as.numeric(stats::logLik(fit)), tolerance = 1e-8)
	sigma <- exp(dt$params[ncol(X) + 1L])
	eta <- drop(X %*% dt$params[seq_len(ncol(X))])
	kind <- ifelse(d == 1, 0L, 1L)
	ll <- function(e) weib_ll_units(e, sigma, kind, y, NA, NA)
	expect_equal(r, (ll(eta + 1e-6) - ll(eta - 1e-6)) / 2e-6, tolerance = 1e-6)
	expect_equal(unname(drop(crossprod(X, r))), rep(0, ncol(X)), tolerance = 1e-8)
	theta <- c(dt$params[1L], 0, dt$params[-1L])
	expect_equal(sum(w * r), EDI:::get_weibull_regression_score_cpp(cbind(X[, 1L], w, X[, -1L]), y, d, theta)[2], tolerance = 1e-9)
	# sign: a positive score means longer treated times (the reported log time ratio)
	expect_gt(sum(w * r), 0)
	dk <- surv_kk14(8, n = 70L, effect = 0.4)
	expect_equal(scores_of(InferenceSurvivalKKWeibullMarginal$new(dk, verbose = FALSE)),
		scores_of(InferenceSurvivalWeibullRegr$new(dk, verbose = FALSE)), tolerance = 1e-10)
})

test_that("Weibull AFT with left- / interval-censored times: general-censoring scores and kernel score; Cox refuses", {
	skip_without_score_exports()
	set.seed(9); n <- 80L
	des <- DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	t <- stats::rweibull(n, 1.5, exp(0.4 * w + 0.5 * X$x1))
	kind <- sample(c("exact", "right", "interval", "left"), n, replace = TRUE, prob = c(0.4, 0.2, 0.3, 0.1))
	ys <- ifelse(kind == "exact", t, NA_real_)
	yL <- ifelse(kind == "right", t * 0.8, ifelse(kind == "interval", t * 0.7, ifelse(kind == "left", 0, NA_real_)))
	yR <- ifelse(kind == "right", Inf, ifelse(kind == "interval", t * 1.4, ifelse(kind == "left", t * 1.3, NA_real_)))
	des$add_all_subject_responses(ys = ys, y_Ls = yL, y_Rs = yR)
	inf <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	p <- priv_of(inf)
	expect_true(isTRUE(p$has_general_censoring))
	r <- scores_of(inf)
	dt <- EDI:::weibull_rand_score_residuals(p, detail = TRUE)
	expect_true(isTRUE(dt$general) && isTRUE(dt$accepted))
	Xn <- dt$X
	sigma <- exp(dt$params[ncol(Xn) + 1L])
	eta <- drop(Xn %*% dt$params[seq_len(ncol(Xn))])
	k <- ifelse(kind == "exact", 0L, 2L)
	ll <- function(e) weib_ll_units(e, sigma, k, ys, ifelse(kind == "exact", NA, yL), ifelse(kind == "exact", NA, yR))
	expect_equal(r, (ll(eta + 1e-6) - ll(eta - 1e-6)) / 2e-6, tolerance = 1e-6)
	# survreg on the same interval data
	L2 <- ifelse(kind == "exact", ys, ifelse(kind == "left", NA, yL)); R2 <- ifelse(kind == "exact", ys, ifelse(kind == "right", NA, yR))
	fit <- survival::survreg(survival::Surv(L2, R2, type = "interval2") ~ Xn[, -1L], dist = "weibull",
		control = survival::survreg.control(rel.tolerance = 1e-13, maxiter = 200))
	expect_equal(-dt$neg_loglik, as.numeric(stats::logLik(fit)), tolerance = 1e-8)
	theta <- c(dt$params[1L], 0, dt$params[-1L])
	expect_equal(sum(w * r), EDI:::get_weibull_regression_general_score_cpp(cbind(Xn[, 1L], w, Xn[, -1L]), as.numeric(p$y),
		as.numeric(p$y_L), as.numeric(p$y_R), theta)[2], tolerance = 1e-9)
	pv <- verb_score(inf, r = 99L)
	expect_true(is.finite(pv) && pv > 0 && pv <= 1)
	cox <- InferenceSurvivalCoxPHRegr$new(des, verbose = FALSE)
	err <- tryCatch(verb_score(cox, r = 51L), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "rand_score_cox_requires_right_censoring")
})

test_that("the scores do not depend on w (another assignment, same y and X: identical r); KK: flips within pairs", {
	skip_without_score_exports()
	des <- surv_bernoulli(10, n = 90L, effect = 0.5, strat = TRUE)
	for (cl in model_classes) {
		a <- get(cl)$new(des, verbose = FALSE)
		b <- get(cl)$new(des, verbose = FALSE)
		pb <- priv_of(b)
		set.seed(11); pb$w <- sample(pb$w)
		pb$cached_values <- list()
		expect_equal(scores_of(b), scores_of(a), tolerance = 1e-8, info = cl)
	}
	dk <- surv_kk14(12, n = 80L, effect = 0.5)
	for (cl in kk_classes) {
		a <- get(cl)$new(dk, verbose = FALSE)
		b <- get(cl)$new(dk, verbose = FALSE)
		pb <- priv_of(b)
		pid <- EDI:::kk_rand_score_pair_ids(pb)
		set.seed(13)
		w_new <- pb$w
		for (k in setdiff(unique(pid), 0L)) if (runif(1) < 0.5) w_new[pid == k] <- 1 - w_new[pid == k]
		w_new[pid == 0L] <- rbinom(sum(pid == 0L), 1, 0.5)
		pb$w <- w_new
		pb$cached_values <- list()
		expect_equal(scores_of(b), scores_of(a), tolerance = 1e-8, info = cl)
	}
})

test_that("replay designs refuse the score statistic (DECISION-v1.1.0-TODO-300e)", {
	for (ctor in list(DesignSeqOneByOneKK21, DesignSeqOneByOneKK21stepwise)) {
		set.seed(3); n <- 40L
		des <- ctor$new(response_type = "survival", n = n, verbose = FALSE, condition_on_ws_for_rand_tests = FALSE)
		X <- data.frame(x = rnorm(n)); t <- stats::rexp(n, exp(0.5 * X$x)); cz <- stats::rexp(n, 0.3)
		y <- pmin(t, cz); d <- t <= cz
		for (i in seq_len(n)) {
			des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
			EDI:::add_bounded_response_to_design(des, i, if (d[i]) list(y = y[i], y_L = NA, y_R = NA) else list(y = NA, y_L = y[i], y_R = Inf))
		}
		for (cl in c(kk_classes, "InferenceSurvivalCoxPHRegr")) {
			inf <- get(cl)$new(des, verbose = FALSE)
			cnd <- NULL
			pv <- withCallingHandlers(verb_score(inf, r = 31L),
				edi_unsupported_procedure = function(cond) { cnd <<- cond; invokeRestart("muffleWarning") })
			expect_true(is.na(pv), info = cl)
			expect_identical(cnd$reason, "rand_score_requires_fixed_pairs", info = cl)
		}
	}
})

test_that("the p-value equals a hand computation on supplied permutations (verb)", {
	skip_without_score_exports()
	cases <- list(list(cls = model_classes, des = surv_bernoulli(15, n = 80L, effect = 0.4, strat = TRUE)),
		list(cls = kk_classes, des = surv_kk14(15, n = 80L, effect = 0.4)))
	for (cs in cases) for (cl in cs$cls) {
		inf <- get(cl)$new(cs$des, verbose = FALSE)
		p <- priv_of(inf)
		W <- p$generate_permutations(199L)$w_mat
		r <- scores_of(inf)
		ref <- hand_pval(as.numeric(crossprod(W, r)), sum(p$w * r))
		expect_identical(verb_score(inf, r = 199L, permutations = list(w_mat = W)), ref, info = cl)
		for (alt in c("greater", "less")) {
			t0 <- as.numeric(crossprod(W, r)); t <- sum(p$w * r); tol <- EDI:::rand_tie_tolerance(t0, t)
			ref1 <- (1 + if (alt == "greater") sum(t0 >= t - tol) else sum(t0 <= t + tol)) / 200
			expect_equal(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 199L, statistic = "score",
				permutations = list(w_mat = W)), alternative = alt, control = edi_control(show_progress = FALSE))), ref1, info = paste(cl, alt))
		}
	}
})

test_that("delta != 0 is refused by the Cox classes, transformed responses by all (before any null fit, so no build needed)", {
	des <- surv_bernoulli(16)
	dk <- surv_kk14(16)
	# Plan TODO-13 (DECISION-v1.1.0-TODO-300f): the Weibull AFT classes test the log-time shift at delta != 0
	# (test-randomization-score-statistic-ci-survival-proportion-count.R); the Cox classes (log hazard ratio) do not.
	aft <- c("InferenceSurvivalWeibullRegr", "InferenceSurvivalKKWeibullMarginal")
	for (cl in c(model_classes, kk_classes)) {
		inf <- get(cl)$new(if (cl %in% kk_classes) dk else des, verbose = FALSE)
		expect_error(priv_of(inf)$compute_score_rand_pval(r = 51L, transform_responses = "log"), "transform_responses", info = cl)
		if (cl %in% aft) {
			expect_true(EDI:::rand_score_hook_takes_delta(priv_of(inf)), info = cl)
			next
		}
		expect_error(inf$compute_pval(delta = 0.5, procedure = edi_randomization(r = 51L, statistic = "score"),
			control = edi_control(show_progress = FALSE)), "delta", info = cl)
		expect_error(priv_of(inf)$compute_score_rand_pval(r = 51L, delta = 0.5), "delta = 0", info = cl)
	}
})

test_that("heavy censoring (~70%), heavy ties, strata with one event: accepted null fits, Breslow ties, finite p-values", {
	skip_without_score_exports()
	check <- function(des, label, classes = model_classes) {
		for (cl in classes) {
			inf <- get(cl)$new(des, verbose = FALSE)
			r <- scores_of(inf)
			expect_true(!is.null(r) && length(r) == des$get_n() && all(is.finite(r)), info = paste(label, cl))
			pv <- verb_score(inf, r = 99L)
			expect_true(is.finite(pv) && pv > 0 && pv <= 1, info = paste(label, cl))
		}
	}
	heavy <- surv_bernoulli(17, n = 80L, effect = 0.4, cens = 2.5, strat = TRUE)
	expect_gt(mean(heavy$get_effective_dead() == 0), 0.6)
	check(heavy, "70% censored")
	tied <- surv_bernoulli(18, n = 80L, effect = 0.4, ties = 5, strat = TRUE)
	expect_lte(length(unique(tied$get_effective_time())), 5L)
	check(tied, "5 distinct times")
	# Breslow on the heavily tied times: residuals = coxph(ties = "breslow"), not Efron
	p <- priv_of(InferenceSurvivalCoxPHRegr$new(tied, verbose = FALSE))
	dt <- EDI:::cox_rand_score_residuals(p, detail = TRUE)
	X <- dt$X[, as.integer(dt$kept_columns), drop = FALSE]
	fb <- survival::coxph(surv_of(p) ~ X, ties = "breslow", control = coxph_ctrl)
	fe <- survival::coxph(surv_of(p) ~ X, ties = "efron", control = coxph_ctrl)
	expect_equal(as.numeric(dt$unit_scores), unname(stats::residuals(fb, type = "martingale")), tolerance = 1e-8)
	expect_gt(max(abs(dt$unit_scores - stats::residuals(fe, type = "martingale"))), 1e-3)
	check(surv_kk14(19, n = 70L, cens = 2.5), "KK 70% censored", kk_classes)
	# a stratum with exactly one event
	des1 <- surv_bernoulli(20, n = 60L, effect = 0.3, strat = TRUE, p = 1L)
	s <- des1$get_X()[, "s"]
	y <- des1$get_effective_time(); d <- des1$get_effective_dead()
	one <- which(s == 1)
	d[one] <- 0; d[one[1L]] <- 1
	set.seed(20)
	d1 <- DesignFixedBernoulli$new(n = 60L, response_type = "survival", verbose = FALSE)
	d1$add_all_subjects_to_experiment(as.data.frame(des1$get_X()))
	d1$assign_w_to_all_subjects()
	add_surv(d1, y, d)
	inf <- InferenceSurvivalStratCoxPHRegr$new(d1, verbose = FALSE)
	dt1 <- EDI:::strat_cox_rand_score_residuals(priv_of(inf), detail = TRUE)
	expect_true(isTRUE(dt1$accepted))
	expect_equal(sum(dt1$unit_scores[dt1$strata == dt1$strata[one[1L]]]), 0, tolerance = 1e-10)
	check(d1, "stratum with one event", "InferenceSurvivalStratCoxPHRegr")
})

test_that("null size by simulation (300 reps, n = 50, alpha = 0.05) is within a loose band", {
	skip_without_score_exports()
	skip_on_cran()
	size_of <- function(cl, make_des, reps = 300L) {
		rej <- vapply(seq_len(reps), function(s) {
			inf <- get(cl)$new(make_des(1000L + s), verbose = FALSE)
			inf$set_seed(s)
			pv <- priv_of(inf)$compute_score_rand_pval(r = 199L)
			isTRUE(pv <= 0.05)
		}, logical(1))
		mean(rej)
	}
	for (cl in model_classes) {
		sz <- size_of(cl, function(s) surv_bernoulli(s, n = 50L, strat = TRUE))
		expect_true(sz >= 0.01 && sz <= 0.10, info = paste(cl, sz))
	}
	for (cl in kk_classes) {
		sz <- size_of(cl, function(s) surv_kk14(s, n = 50L))
		expect_true(sz >= 0.01 && sz <= 0.10, info = paste(cl, sz))
	}
})

test_that("the score p-value agrees with the refit statistic's p-value on the same data, and is faster", {
	skip_without_score_exports()
	skip_on_cran()
	agree <- function(cl, reps = 25L) {
		res <- t(vapply(seq_len(reps), function(s) {
			des <- surv_bernoulli(2000L + s, n = 50L, effect = 0.8 * (s - 1) / (reps - 1))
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
	for (cl in c("InferenceSurvivalCoxPHRegr", "InferenceSurvivalWeibullRegr")) {
		a <- agree(cl)
		expect_gt(a$cor, 0.9, label = cl)
		expect_lt(a$t_score, a$t_refit, label = cl)
	}
})
