library(testthat)
library(EDI)

# v1.1.0-TODO-342 (DECISION-v1.1.0-TODO-342 (a)): the score randomization statistic of
# InferenceSurvivalKKRankRegrOneLik, T(w) = sum_i w_i r_i with r_i from one smoothed Gehan fit without the treatment
# column (gehan_null_unit_scores_cpp()), and its use as the class's default randomization statistic. Checked here: the
# scores against a brute-force R computation (~ 1 and ~ ., ties, censoring, zero times); T(w) against the treatment
# component of the class's own estimating function for the observed and redrawn w (this fixes the bandwidth); the
# ordinary Gehan scores as the zero-bandwidth limit; the null fit's root and its independence of w; p-values and
# one-sided tails by hand; sign and p-value agreement with the refit; delta != 0; the CI; seeds; the default and its
# fallbacks on replay designs; null fit failures.

skip_without_gehan_score_export <- function() {
	ok <- tryCatch(isTRUE(EDI:::gehan_null_unit_scores_cpp(c(1, 2, 3), c(1, 0, 1), matrix(numeric(0), 3, 0))$accepted),
		error = function(e) FALSE)
	skip_if_not(ok, "needs a build with gehan_null_unit_scores_cpp()")
}

gs_cl <- "InferenceSurvivalKKRankRegrOneLik"
gs_quiet <- edi_control(show_progress = FALSE)
gs_priv <- function(inf) inf$.__enclos_env__$private
gs_T <- function(inf, w = gs_priv(inf)$w, delta = 0) sum(as.numeric(w) * gs_priv(inf)$rand_score_residuals(delta = delta))
gs_statistic <- function(res) procedure_used(res)$args$statistic
gs_pval <- function(inf, statistic = "auto", r = 199L, seed = 1L, delta = 0, alternative = "two.sided", ...)
	inf$compute_pval(delta = delta, alternative = alternative, control = gs_quiet,
		procedure = edi_randomization(r = r, seed = seed, statistic = statistic, ...))

gs_data <- function(seed, n, effect, cens, ties, w_fun) {
	set.seed(seed)
	X <- data.frame(x1 = rnorm(n), x2 = 2 * rnorm(n))
	w <- w_fun(X)
	t <- stats::rweibull(n, 1.5, exp(effect * w + 0.6 * X$x1))
	cz <- if (cens > 0) stats::rexp(n, cens) else rep(Inf, n)
	y <- pmin(t, cz)
	if (!is.null(ties)) y <- ceiling(y / max(y) * ties)
	list(y = y, d = as.numeric(t <= cz))
}
gs_respond <- function(des, o) des$add_all_subject_responses(ys = ifelse(o$d == 1, o$y, NA_real_),
	y_Ls = ifelse(o$d == 1, NA_real_, o$y), y_Rs = ifelse(o$d == 1, NA_real_, Inf))
gs_kk14 <- function(seed, n = 40L, effect = 0.4, cens = 0.3, ties = NULL) {
	des <- DesignSeqOneByOneKK14$new(response_type = "survival", n = n, verbose = FALSE)
	gs_respond(des, gs_data(seed, n, effect, cens, ties, function(X) {
		for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		des$get_w()
	}))
	des
}
gs_pairs <- function(seed, n = 40L, effect = 0.4, cens = 0.3, ties = NULL) {
	des <- DesignFixedBinaryMatch$new(response_type = "survival", n = n, verbose = FALSE)
	gs_respond(des, gs_data(seed, n, effect, cens, ties, function(X) {
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
		des$get_w()
	}))
	des
}
gs_replay <- function(ctor, seed = 6L, n = 40L) {
	set.seed(seed)
	des <- ctor$new(response_type = "survival", n = n, verbose = FALSE, condition_on_ws_for_rand_tests = FALSE)
	X <- data.frame(x = rnorm(n))
	y <- stats::rexp(n, exp(-0.5 * X$x))
	for (t in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
		EDI:::add_bounded_response_to_design(des, t, list(y = y[t], y_L = NA, y_R = NA))
	}
	des
}
gs_inf <- function(des, formula = ~ .) get(gs_cl)$new(des, model_formula = formula, verbose = FALSE)
gs_cases <- function() list(kk14 = gs_kk14(1), kk14_ties = gs_kk14(2, ties = 5), kk14_uncensored = gs_kk14(3, cens = 0),
	pairs = gs_pairs(4), pairs_heavy = gs_pairs(5, cens = 1.5))

# Brute force, straight from the definition: opposite-arm pairs only, the bandwidth of the design matrix that carries w.
brute_T <- function(e, d, X, w, G) {
	n <- length(e); Z <- cbind(w, X); s <- 0
	for (i in seq_len(n)) for (j in seq_len(n)) if (i != j && w[i] != w[j])
		s <- s + d[i] * (w[i] - w[j]) * stats::pnorm((e[j] - e[i]) * sqrt(G) / sqrt(sum((Z[i, ] - Z[j, ])^2)))
	-s
}
brute_scores <- function(e, d, X, G) {
	n <- length(e)
	vapply(seq_len(n), function(i) -sum(vapply(setdiff(seq_len(n), i), function(j) {
		z <- (e[j] - e[i]) * sqrt(G) / sqrt(1 + sum((X[i, ] - X[j, ])^2))
		d[i] * stats::pnorm(z) - d[j] * stats::pnorm(-z)
	}, numeric(1))), numeric(1))
}

test_that("the unit scores and T(w) equal the brute-force smoothed Gehan treatment score, for observed and redrawn w", {
	skip_without_gehan_score_export()
	cases <- gs_cases()
	for (nm in names(cases)) for (f in list(~ 1, ~ .)) {
		inf <- gs_inf(cases[[nm]], f)
		p <- gs_priv(inf)
		det <- EDI:::gehan_rand_score_residuals(p, detail = TRUE)
		lab <- paste(nm, deparse(f))
		expect_true(det$accepted, info = lab)
		expect_identical(ncol(det$X), if (identical(f, ~ 1)) 0L else 2L, info = lab)
		G <- length(unique(p$get_cluster_ids()))
		expect_equal(det$n_clusters, G, info = lab)
		e <- as.numeric(log(det$y) - det$X %*% det$beta)
		r <- p$rand_score_residuals()
		expect_equal(r, brute_scores(e, det$dead, det$X, G), tolerance = 1e-10, info = lab)
		expect_equal(sum(r), 0, tolerance = 1e-9, info = lab)
		W <- cbind(p$w, p$generate_permutations(4L)$w_mat)
		for (k in seq_len(ncol(W)))
			expect_equal(sum(W[, k] * r), brute_T(e, det$dead, det$X, W[, k], G), tolerance = 1e-10, info = lab)
	}
})

test_that("T(w) is minus the treatment component of the class's own kernel score at (0, null coefficients)", {
	skip_without_gehan_score_export()
	for (des in gs_cases()) {
		p <- gs_priv(gs_inf(des))
		det <- EDI:::gehan_rand_score_residuals(p, detail = TRUE)
		k <- EDI:::fast_gehan_aft_regression_cpp(cbind(p$w, det$X), det$y, det$dead, cluster = det$cluster,
			warm_start = c(0, det$beta), fixed_idx = 1L, fixed_values = 0, estimate_only = TRUE, maxit = 0L)
		expect_equal(sum(p$w * det$unit_scores), -k$score[1], tolerance = 1e-9)
	}
})

test_that("without covariates the scores tend to the ordinary Gehan scores (ties count one half) as the bandwidth vanishes", {
	skip_without_gehan_score_export()
	set.seed(7)
	n <- 30L
	y <- sample(1:12, n, replace = TRUE); d <- rbinom(n, 1, 0.7)
	gehan <- vapply(seq_len(n), function(i) sum(d[-i] * ((y[-i] < y[i]) + 0.5 * (y[-i] == y[i]))) -
		d[i] * sum((y[i] < y[-i]) + 0.5 * (y[i] == y[-i])), numeric(1))
	none <- matrix(numeric(0), n, 0L)
	# stretching the log times by s is the bandwidth 1 / sqrt(G) divided by s
	dist <- vapply(c(1, 3, 100), function(s) max(abs(EDI:::gehan_null_unit_scores_cpp(y^s, d, none)$unit_scores - gehan)), numeric(1))
	expect_true(all(diff(dist) < 0))
	expect_equal(dist[3], 0, tolerance = 1e-12)
})

test_that("the null fit solves the equation without the treatment, does not see w, and starts cold", {
	skip_without_gehan_score_export()
	des <- gs_kk14(8)
	inf <- gs_inf(des); p <- gs_priv(inf)
	det <- EDI:::gehan_rand_score_residuals(p, detail = TRUE)
	expect_lt(det$max_abs_null_score, 1e-6)
	r <- p$rand_score_residuals()
	other <- gs_inf(des); po <- gs_priv(other)
	other$compute_estimate()
	po$w <- 1 - as.numeric(po$w)
	expect_identical(po$rand_score_residuals(), r)
	expect_equal(EDI:::gehan_null_unit_scores_cpp(det$y, det$dead, det$X, cluster = det$cluster, num_threads = 2L)$unit_scores, r,
		tolerance = 1e-12)
})

test_that("two-sided and one-sided p-values are the tail counts of T over the supplied draws", {
	skip_without_gehan_score_export()
	for (f in list(~ 1, ~ .)) {
		inf <- gs_inf(gs_kk14(9), f); p <- gs_priv(inf)
		W <- p$generate_permutations(199L)$w_mat
		t0 <- as.numeric(crossprod(W, p$rand_score_residuals())); t <- gs_T(inf)
		tol <- EDI:::rand_tie_tolerance(t0, t)
		ge <- (1 + sum(t0 >= t - tol)) / 200; le <- (1 + sum(t0 <= t + tol)) / 200
		pv <- function(alt) as.numeric(gs_pval(inf, "score", alternative = alt, permutations = list(w_mat = W)))
		expect_equal(pv("two.sided"), min(1, 2 * min(ge, le)))
		expect_equal(pv("greater"), ge)
		expect_equal(pv("less"), le)
	}
})

test_that("a strong effect gives T the estimate's sign, and one-sided p-values point the same way as the refit's", {
	skip_without_gehan_score_export()
	for (eff in c(-1.5, 1.5)) for (des in list(gs_kk14(10, effect = eff), gs_pairs(10, effect = eff))) {
		inf <- gs_inf(des)
		expect_equal(sign(gs_T(inf)), sign(eff))
		expect_equal(sign(as.numeric(inf$compute_estimate())), sign(eff))
		toward <- if (eff > 0) "greater" else "less"; away <- setdiff(c("greater", "less"), toward)
		for (st in c("score", "estimate")) {
			expect_lt(as.numeric(gs_pval(inf, st, r = 99L, alternative = toward)), 0.05)
			expect_gt(as.numeric(gs_pval(inf, st, r = 99L, alternative = away)), 0.9)
		}
	}
})

test_that("score and refit p-values agree closely on the same draws", {
	skip_without_gehan_score_export()
	skip_on_cran()
	res <- t(vapply(1:16, function(s) {
		inf <- gs_inf(gs_kk14(100L + s, effect = 0.6 * (s - 1) / 15))
		c(as.numeric(gs_pval(inf, "score", r = 99L)), as.numeric(gs_pval(inf, "estimate", r = 99L)))
	}, numeric(2)))
	expect_gt(stats::cor(res[, 1], res[, 2]), 0.95)
	expect_lt(mean(abs(res[, 1] - res[, 2])), 0.06)
})

test_that("delta != 0 scores the imputed control times and restores the object", {
	skip_without_gehan_score_export()
	delta <- 0.5
	for (f in list(~ 1, ~ .)) {
		inf <- gs_inf(gs_kk14(17), f); p <- gs_priv(inf)
		y <- p$y
		r0 <- p$rand_score_residuals()
		rd <- p$rand_score_residuals(delta = delta)
		expect_identical(p$y, y)
		expect_identical(p$rand_score_residuals(), r0)
		y0 <- y * exp(-delta * as.numeric(p$w))
		X <- EDI:::gehan_rand_score_residuals(p, detail = TRUE)$X
		expect_equal(rd, EDI:::gehan_null_unit_scores_cpp(y0, p$dead, X, cluster = as.integer(p$get_cluster_ids()))$unit_scores,
			tolerance = 1e-10)
		expect_gt(max(abs(rd - r0)), 0.1)
		a <- gs_pval(inf, "auto", delta = delta)
		expect_identical(gs_statistic(a), "score")
		expect_lt(abs(as.numeric(a) - as.numeric(gs_pval(inf, "estimate", r = 199L, delta = delta))), 0.15)
	}
})

test_that("the default interval is the score interval: finite, holds the estimate, and its ends are rejected shifts", {
	skip_without_gehan_score_export()
	skip_on_cran()
	inf <- gs_inf(gs_kk14(12))
	ci <- inf$compute_ci(procedure = edi_randomization(r = 199L, seed = 1L), control = gs_quiet)
	expect_identical(gs_statistic(ci), "score")
	b <- as.numeric(ci)
	expect_true(all(is.finite(b)) && b[1] < as.numeric(inf$compute_estimate()) && as.numeric(inf$compute_estimate()) < b[2])
	expect_lt(as.numeric(gs_pval(inf, "score", delta = b[1])), 0.05)
	expect_lt(as.numeric(gs_pval(inf, "score", delta = b[2])), 0.05)
	expect_gte(as.numeric(gs_pval(inf, "score", delta = mean(b))), 0.05)
})

test_that("statistic = \"auto\" is the score statistic; \"estimate\" still refits at every draw", {
	skip_without_gehan_score_export()
	inf <- gs_inf(gs_kk14(13))
	a <- gs_pval(inf); s <- gs_pval(gs_inf(gs_kk14(13)), "score"); e <- gs_pval(inf, "estimate", r = 49L)
	expect_identical(gs_statistic(a), "score")
	expect_identical(as.numeric(a), as.numeric(s))
	expect_identical(gs_statistic(e), "estimate")
	expect_equal(unname(procedure_used(e)$args$r), 49)
	# the refit's draws are estimates: the statistic it reports is the class's estimate
	p <- gs_priv(inf)
	W <- p$generate_permutations(12L)$w_mat
	refit <- vapply(seq_len(12L), function(k) EDI:::edi_gehan_aft_fit(p$y, p$dead, cbind(W[, k], p$get_X()),
		cluster = p$get_cluster_ids(), estimate_only = TRUE)$beta_T, numeric(1))
	d <- as.numeric(resampled_draws(gs_pval(inf, "estimate", r = 12L, permutations = list(w_mat = W))))
	expect_equal(d, refit, tolerance = 1e-6)
})

test_that("a seed reproduces the p-value and interval on fresh objects", {
	skip_without_gehan_score_export()
	one <- function() {
		inf <- gs_inf(gs_pairs(14))
		c(as.numeric(gs_pval(inf, seed = 9L)), as.numeric(inf$compute_ci(procedure = edi_randomization(r = 99L, seed = 9L), control = gs_quiet)))
	}
	expect_identical(one(), one())
})

test_that("replay designs: KK21 scores at delta = 0 only, KK21stepwise refuses the score and defaults to the refit", {
	skip_without_gehan_score_export()
	expect_score_kk21_replay_pval_rules(gs_replay, gs_cl)
	expect_score_kk21_replay_ci_rules(gs_replay, gs_cl)
	kk21 <- gs_inf(gs_replay(DesignSeqOneByOneKK21))
	expect_identical(gs_statistic(gs_pval(kk21, r = 19L)), "score")
	expect_identical(gs_statistic(gs_pval(kk21, r = 19L, delta = 0.3)), "estimate")
	step <- gs_pval(gs_inf(gs_replay(DesignSeqOneByOneKK21stepwise)), r = 19L)
	expect_identical(gs_statistic(step), "estimate")
	expect_true(is.finite(as.numeric(step)))
})

test_that("transformed responses are refused; no events and an unusable null fit give NA, not an error", {
	skip_without_gehan_score_export()
	inf <- gs_inf(gs_kk14(15)); p <- gs_priv(inf)
	expect_error(p$compute_score_rand_pval(r = 51L, transform_responses = "log"), "transform_responses")
	p$dead <- rep(0, length(p$dead))
	expect_null(p$rand_score_residuals())
	expect_warning(pv <- p$compute_score_rand_pval(r = 51L), "score")
	expect_true(is.na(pv))
	bad <- EDI:::gehan_null_unit_scores_cpp(c(1, 2, 3, 4), c(1, 1, 1, 0), cbind(c(1, 2, 3, 5), c(1, 2, 3, 5)))
	expect_false(bad$accepted)
	expect_error(EDI:::gehan_null_unit_scores_cpp(c(0, 1), c(1, 1), matrix(0, 2, 0)), "positive")
})

test_that("zero times are moved off zero as in the class's fit", {
	skip_without_gehan_score_export()
	inf <- gs_inf(gs_kk14(16)); p <- gs_priv(inf)
	y <- as.numeric(p$y); p$y[3] <- 0
	expect_equal(EDI:::gehan_rand_score_residuals(p, detail = TRUE)$y[3], min(min(y[-3]) / 2, 1e-5))
	expect_true(all(is.finite(p$rand_score_residuals())))
})
