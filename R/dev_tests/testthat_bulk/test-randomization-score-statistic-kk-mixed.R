library(testthat)
library(EDI)

# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-9): the score randomization statistic
# (edi_randomization(statistic = "score")) for the KK mixed-model, GEE and compound classes:
#   GEE: InferenceCountPoissonKKGEE, InferenceIncidKKGEE, InferencePropKKGEE (the null GEE's estimating-function
#        contributions, the working correlation estimated at the null fit); InferenceOrdinalKKGEE refuses (no C++ core).
#   GLMM: InferenceContinKKGLMM (Gaussian LMM, V^-1 residuals), InferenceCountKKGLMM (Poisson GLMM),
#        InferenceOrdinalKKGLMM (cumulative-logit GLMM), InferenceSurvivalGLMMWeibullFrailtyNormalOneLik (Weibull AFT,
#        normal frailty): posterior-mean scores at the null fit.
#   Compound: InferencePropKKGLMM (conditional logit on discordant pairs + logistic GLMM), InferenceIncidKKCondLogitGLMMOneLik
#        (= InferenceIncidKKCondLogitOneLik's likelihood), InferenceCountKKHurdlePoissonOneLik (zero-truncated Poisson
#        GLMM on positive matched counts + Poisson reservoir rows), InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik
#        (Clayton-copula Weibull AFT).
# The per-unit scores come from the C++ cores of src/rand_score_kk_mixed.cpp (kk_gee_null_unit_scores_cpp,
# kk_lmm_null_unit_scores_cpp, kk_glmm_null_unit_scores_cpp, kk_clayton_null_unit_scores_cpp). Checked here: null fits
# against geepack (fixed working correlation), lme4, ordinal::clmm and test-only R likelihoods; per-unit scores against
# numeric derivatives of the null marginal log-likelihoods / the R estimating function; sum_i w_i r_i against the
# kernels' total treatment score at the null; w-invariance (flips within pairs, a redrawn reservoir); KK21 / KK21stepwise replay rules (DECISION-v1.0.7-TODO-229);
# hand p-values on supplied draws; delta / transform refusals; all-pairs and pairs-plus-reservoir layouts; a random-
# intercept variance at the boundary; null size by simulation; agreement and timing against the refit statistic.

score_exports_loaded <- function() {
	ok <- tryCatch({
		EDI:::kk_gee_null_unit_scores_cpp(cbind(1, c(0, 1, 0, 1)), c(1, 2, 0, 3), 1:4, "poisson")
		EDI:::kk_lmm_null_unit_scores_cpp(matrix(1, 4, 1), c(1, 2, 0, 3), c(1L, 1L, 2L, 3L))
		EDI:::kk_glmm_null_unit_scores_cpp("poisson", matrix(1, 4, 1), c(1, 2, 0, 3), c(1L, 1L, 2L, 3L), n_units = 4L)
		EDI:::kk_clayton_null_unit_scores_cpp(matrix(1, 4, 1), c(1, 2, 3, 4), c(1, 0, 1, 1), matrix(c(1L, 2L), 1))
		TRUE
	}, error = function(e) FALSE)
	isTRUE(ok)
}
skip_without_score_exports <- function() {
	skip_if_not(score_exports_loaded(),
		"needs the owner's build: the v1.1.0-TODO-300 KK mixed-model score exports are not in the loaded EDI.so")
}

add_surv <- function(des, y, d) {
	des$add_all_subject_responses(ys = ifelse(d == 1, y, NA_real_), y_Ls = ifelse(d == 1, NA_real_, y),
		y_Rs = ifelse(d == 1, NA_real_, Inf))
}
# Responses given w, covariates X and a pair effect u (reservoir units their own u).
gen_y <- list(
	continuous = function(w, X, u, effect) 1 + effect * w + X$x1 + u + stats::rnorm(nrow(X)),
	count = function(w, X, u, effect) stats::rpois(nrow(X), exp(0.4 + effect * w + 0.4 * X$x1 + u)),
	incidence = function(w, X, u, effect) stats::rbinom(nrow(X), 1, stats::plogis(effect * w + 0.6 * X$x1 + u)),
	proportion = function(w, X, u, effect) stats::plogis(0.3 + effect * w + 0.5 * X$x1 + u + stats::rnorm(nrow(X), 0, 0.5)),
	ordinal = function(w, X, u, effect) as.integer(cut(effect * w + X$x1 + u + stats::rlogis(nrow(X)), c(-Inf, -1, 0, 1, Inf))),
	survival = function(w, X, u, effect) {
		t <- stats::rweibull(nrow(X), 1.5, exp(effect * w + 0.5 * X$x1 + u))
		cz <- stats::rexp(nrow(X), 0.3)
		list(y = pmin(t, cz), d = as.numeric(t <= cz))
	}
)
add_response <- function(des, rt, y) {
	if (identical(rt, "survival")) return(add_surv(des, y$y, y$d))
	if (identical(rt, "proportion")) {
		# exact 0 / 1 in the first three pairs (discordant pairs: the conditional-logit rows of InferencePropKKGLMM) and
		# one exact 0 elsewhere
		m <- replace(as.integer(des$.__enclos_env__$private$m), is.na(des$.__enclos_env__$private$m), 0L)
		for (k in utils::head(setdiff(unique(m[m > 0L]), 0L), 3L)) y[which(m == k)] <- c(0, 1)
		y[which(m == 0L | m > 3L)[1L]] <- 0
	}
	des$add_all_subject_responses(y)
}
pair_effect <- function(des, n, sd_u) {
	m <- des$.__enclos_env__$private$m
	m <- if (is.null(m)) integer(n) else replace(as.integer(m), is.na(m), 0L)
	g <- ifelse(m > 0L, m, max(c(0L, m)) + seq_len(n))
	stats::rnorm(max(g), 0, sd_u)[g]
}
kk_des <- function(seed, rt, n = 50L, effect = 0, sd_u = 0.6) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(response_type = rt, n = n, verbose = FALSE)
	X <- data.frame(x1 = stats::rnorm(n), x2 = stats::rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	add_response(des, rt, gen_y[[rt]](des$get_w(), X, pair_effect(des, n, sd_u), effect))
	des
}
# Every unit in a pair (DesignFixedBinaryMatch): the all-pairs layout.
bm_des <- function(seed, rt, n = 40L, effect = 0, sd_u = 0.6) {
	set.seed(seed)
	des <- DesignFixedBinaryMatch$new(response_type = rt, n = n, verbose = FALSE)
	X <- data.frame(x1 = stats::rnorm(n), x2 = stats::rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	add_response(des, rt, gen_y[[rt]](des$get_w(), X, pair_effect(des, n, sd_u), effect))
	des
}

classes <- c(
	InferenceCountPoissonKKGEE = "count", InferenceIncidKKGEE = "incidence", InferencePropKKGEE = "proportion",
	InferenceContinKKGLMM = "continuous", InferenceCountKKGLMM = "count", InferenceOrdinalKKGLMM = "ordinal",
	InferencePropKKGLMM = "proportion", InferenceIncidKKCondLogitGLMMOneLik = "incidence",
	InferenceCountKKHurdlePoissonOneLik = "count", InferenceSurvivalGLMMWeibullFrailtyNormalOneLik = "survival",
	InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik = "survival")
helper_of <- c(
	InferenceCountPoissonKKGEE = "kk_gee_rand_score_residuals", InferenceIncidKKGEE = "kk_gee_rand_score_residuals",
	InferencePropKKGEE = "kk_gee_rand_score_residuals", InferenceContinKKGLMM = "kk_lmm_rand_score_residuals",
	InferenceCountKKGLMM = "kk_poisson_glmm_rand_score_residuals", InferenceOrdinalKKGLMM = "kk_ordinal_glmm_rand_score_residuals",
	InferencePropKKGLMM = "kk_prop_glmm_rand_score_residuals", InferenceIncidKKCondLogitGLMMOneLik = "kk_clogit_rand_score_residuals",
	InferenceCountKKHurdlePoissonOneLik = "kk_hurdle_onelik_rand_score_residuals",
	InferenceSurvivalGLMMWeibullFrailtyNormalOneLik = "kk_weibull_frailty_rand_score_residuals",
	InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik = "kk_clayton_rand_score_residuals")
# The classes whose 1.0.x compute_rand_two_sided_pval() takes `type` (the rest get the score through the verb only).
classes_with_type <- c("InferenceCountPoissonKKGEE", "InferenceIncidKKGEE", "InferencePropKKGEE", "InferencePropKKGLMM",
	"InferenceIncidKKCondLogitGLMMOneLik")

priv_of <- function(inf) inf$.__enclos_env__$private
scores_of <- function(inf) priv_of(inf)$rand_score_residuals()
detail_of <- function(cl, inf) get(helper_of[[cl]], envir = asNamespace("EDI"))(priv_of(inf), detail = TRUE)
new_inf <- function(cl, des) get(cl)$new(des, verbose = FALSE)
hand_pval <- function(t0s, t) {
	tol <- EDI:::rand_tie_tolerance(t0s, t)
	ge <- sum(t0s >= t - tol); le <- sum(t0s <= t + tol)
	min(1, 2 * (1 + min(ge, le)) / (1 + length(t0s)))
}
verb_score <- function(inf, ...) edi_result_strip(inf$compute_pval(procedure = edi_randomization(statistic = "score", ...),
	control = edi_control(show_progress = FALSE)))
# The full design of a null fit with the treatment column inserted after the intercept (index 2).
with_w <- function(X0, w) cbind(X0[, 1L], w, X0[, -1L, drop = FALSE])
# Test-only Gauss-Hermite rule (Golub-Welsch, weights summing to 1): the package's GLMM cores use the same rule.
gh_rule <- function(k) {
	J <- matrix(0, k, k)
	for (i in seq_len(k - 1L)) J[i, i + 1L] <- J[i + 1L, i] <- sqrt(i / 2)
	e <- eigen(J, symmetric = TRUE)
	list(nodes = e$values, weights = e$vectors[1L, ]^2)
}
# Test-only marginal log-likelihood of random-intercept groups: lp(eta) the per-row log density vector.
gh_loglik <- function(eta, group, log_sigma, lp, k) {
	g <- gh_rule(k)
	b <- sqrt(2) * exp(log_sigma) * g$nodes
	sum(vapply(split(seq_along(eta), group), function(i) {
		l <- vapply(b, function(bk) sum(lp(eta[i] + bk, i)), numeric(1))
		m <- max(l + log(g$weights)); m + log(sum(exp(l + log(g$weights) - m)))
	}, numeric(1)))
}
num_unit_derivs <- function(ll, eta, idx, h = 1e-5) vapply(idx, function(i) {
	e1 <- eta; e1[i] <- e1[i] + h; e2 <- eta; e2[i] <- e2[i] - h
	(ll(e1) - ll(e2)) / (2 * h)
}, numeric(1))
flip_within_pairs <- function(p, seed) {
	pid <- EDI:::kk_rand_score_pair_ids(p)
	set.seed(seed)
	w_new <- p$w
	for (k in setdiff(unique(pid), 0L)) if (stats::runif(1) < 0.5) w_new[pid == k] <- 1 - w_new[pid == k]
	w_new[pid == 0L] <- stats::rbinom(sum(pid == 0L), 1, 0.5)
	w_new
}

test_that("the KK mixed / GEE / compound classes are in the generated score class list; KK GEE ordinal and IVWC classes are not", {
	cls <- EDI:::edi_rand_score_statistic_classes()
	expect_true(all(names(classes) %in% cls))
	expect_false(any(c("InferenceOrdinalKKGEE", "InferenceIncidKKCondLogitGLMMIVWC", "InferenceCountKKHurdlePoissonIVWC",
		"InferenceSurvivalGLMMWeibullFrailtyNormalIVWC", "InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC") %in% cls))
})

test_that("InferenceOrdinalKKGEE refuses the score statistic (multgee fit, no C++ core: plan rule 5)", {
	des <- kk_des(1, "ordinal")
	inf <- new_inf("InferenceOrdinalKKGEE", des)
	expect_error(verb_score(inf, r = 51L), class = "edi_unsupported_procedure")
	expect_error(priv_of(inf)$compute_score_rand_pval(r = 51L), class = "edi_unsupported_procedure")
})

test_that("KK GEE: null fit = geepack with the fixed working correlation, the R estimating function, the kernel's score", {
	skip_without_score_exports()
	skip_if_not_installed("geepack")
	for (cl in c("InferenceCountPoissonKKGEE", "InferenceIncidKKGEE", "InferencePropKKGEE")) {
		inf <- new_inf(cl, kk_des(2, classes[[cl]], n = 60L, effect = 0.4))
		p <- priv_of(inf)
		r <- scores_of(inf)
		dt <- detail_of(cl, inf)
		w <- as.numeric(p$w)
		X0 <- dt$X; y <- dt$y; grp <- dt$group; a <- dt$alpha
		expect_true(isTRUE(dt$converged) && isTRUE(dt$accepted), info = cl)
		expect_lt(dt$max_abs_null_score, 1e-10 * length(y))
		expect_equal(r, as.numeric(dt$unit_scores))
		# geepack with corstr = "fixed" at the null fit's alpha solves the same estimating equation
		ord <- order(grp)
		dat <- data.frame(y = y, X0[, -1L, drop = FALSE])[ord, , drop = FALSE]
		waves <- stats::ave(seq_along(ord), grp[ord], FUN = seq_along)
		zc <- geepack::fixed2Zcor(matrix(c(1, a, a, 1), 2), id = grp[ord], waves = waves)
		fam <- if (identical(dt$family, "poisson")) stats::poisson() else stats::binomial()
		f <- suppressWarnings(geepack::geeglm(y ~ ., data = dat, id = grp[ord], family = fam, corstr = "fixed", zcor = zc,
			waves = waves, control = geepack::geese.control(epsilon = 1e-12, maxit = 100)))
		expect_equal(as.numeric(dt$beta), unname(stats::coef(f)), tolerance = 1e-7, info = cl)
		# r_i = d_i [V_g^-1 (y_g - mu_g)]_i (test-only R estimating function), stationary on the null design
		mu <- as.numeric(if (identical(dt$family, "poisson")) exp(X0 %*% dt$beta) else stats::plogis(X0 %*% dt$beta))
		v <- if (identical(dt$family, "poisson")) mu else mu * (1 - mu)
		r_ref <- numeric(length(y))
		for (g in unique(grp)) {
			i <- which(grp == g)
			R <- if (length(i) == 2L) matrix(c(1, a, a, 1), 2) else matrix(1)
			V <- diag(sqrt(v[i]), length(i)) %*% R %*% diag(sqrt(v[i]), length(i))
			r_ref[i] <- v[i] * solve(V, y[i] - mu[i])
		}
		expect_equal(r, ifelse(abs(r_ref) < 1e-6, 0, r_ref), tolerance = 1e-9, info = cl)
		expect_equal(unname(drop(crossprod(X0, r))), rep(0, ncol(X0)), tolerance = 1e-8)
		# sum(w r) = the class kernel's treatment score at (beta_T = 0, beta) with the kernel's own alpha
		b_full <- c(dt$beta[1L], 0, dt$beta[-1L])
		k0 <- EDI:::gee_pairs_singletons_cpp(with_w(X0, w), y, grp, dt$family, warm_start_beta = b_full, maxit = 0L)
		o2 <- EDI:::kk_gee_null_unit_scores_cpp(X0, y, grp, dt$family, start = dt$beta, alpha = k0$alpha, maxit = 0L, zero_tol = 0)
		expect_equal(sum(w * o2$unit_scores), k0$score[2L], tolerance = 1e-9, info = cl)
	}
})

test_that("KK LMM: null fit = lme4::lmer(REML = FALSE), r = V^-1 residuals = numeric derivatives, kernel score", {
	skip_without_score_exports()
	skip_if_not_installed("lme4")
	inf <- new_inf("InferenceContinKKGLMM", kk_des(3, "continuous", n = 60L, effect = 0.5))
	p <- priv_of(inf)
	r <- scores_of(inf)
	dt <- detail_of("InferenceContinKKGLMM", inf)
	X0 <- dt$X; y <- dt$y; grp <- dt$group; w <- as.numeric(p$w); k <- ncol(X0)
	expect_true(isTRUE(dt$converged) && isTRUE(dt$accepted))
	f <- lme4::lmer(y ~ X0[, -1L] + (1 | g), data = data.frame(y = y, g = factor(grp)), REML = FALSE,
		control = lme4::lmerControl(optimizer = "bobyqa", optCtrl = list(rhoend = 1e-12)))
	expect_equal(-dt$neg_loglik, as.numeric(stats::logLik(f)), tolerance = 1e-7)
	expect_equal(as.numeric(dt$params[seq_len(k)]), unname(lme4::fixef(f)), tolerance = 1e-5)
	ve <- exp(2 * dt$params[k + 1L]); vb <- exp(2 * dt$params[k + 2L])
	e <- y - drop(X0 %*% dt$params[seq_len(k)])
	ll <- function(mu) sum(vapply(split(seq_along(y), grp), function(i) {
		V <- diag(ve, length(i)) + vb
		-0.5 * (length(i) * log(2 * pi) + log(det(V)) + drop(crossprod(y[i] - mu[i], solve(V, y[i] - mu[i]))))
	}, numeric(1)))
	mu0 <- drop(X0 %*% dt$params[seq_len(k)])
	expect_equal(r[1:12], num_unit_derivs(ll, mu0, 1:12), tolerance = 1e-6)
	expect_equal(sum(w * r), EDI:::get_gaussian_lmm_score_cpp(with_w(X0, w), y, grp,
		c(dt$params[1L], 0, dt$params[-1L]))[2L], tolerance = 1e-9)
})

test_that("KK Poisson GLMM: the null fit is the class kernel's constrained fit, r = the kernel likelihood's unit scores, kernel score, cluster scores, glmer (AGQ)", {
	# DECISION-v1.1.0-TODO-324a / -324b: the Poisson null fit uses the class kernel's adaptive 40-node rule
	# (fast_poisson_glmm.cpp), so the references are the kernel itself.
	skip_without_score_exports()
	inf <- new_inf("InferenceCountKKGLMM", kk_des(4, "count", n = 60L, effect = 0.3))
	p <- priv_of(inf)
	r <- scores_of(inf)
	dt <- detail_of("InferenceCountKKGLMM", inf)
	X0 <- dt$X; y <- dt$y; grp <- dt$group; w <- as.numeric(p$w); k <- ncol(X0)
	expect_identical(dt$n_gh, 40L)
	expect_true(isTRUE(dt$converged) && isTRUE(dt$accepted))
	be <- dt$params[seq_len(k)]; ls <- dt$params[k + 1L]
	theta <- c(be[1L], 0, be[-1L], ls)
	# the class kernel with beta_T fixed at 0 lands on the same null fit
	kf <- EDI:::fast_poisson_glmm_cpp(with_w(X0, w), y, grp, j_T = 2L, warm_start_params = theta, fixed_idx = 2L,
		fixed_values = 0)
	expect_true(isTRUE(kf$converged))
	expect_equal(c(as.numeric(kf$b), kf$log_sigma), theta, tolerance = 1e-6)
	# per-unit scores: the kernel's score along a unit's own indicator column at coefficient 0
	for (i in 1:8) expect_equal(r[i], EDI:::get_poisson_glmm_score_cpp(cbind(X0, as.numeric(seq_along(y) == i)), y, grp,
		c(be, 0, ls))[k + 1L], tolerance = 1e-8, info = i)
	expect_equal(sum(w * r), EDI:::get_poisson_glmm_score_cpp(with_w(X0, w), y, grp, theta)[2L], tolerance = 1e-8)
	cs <- EDI:::kk_glmm_cluster_scores_cpp(with_w(X0, w), y, grp, grp, theta, 40L, 0L, length(unique(grp)),
		matrix(0, 0, k + 1L), numeric(0), integer(0))
	expect_equal(as.numeric(tapply(w * r, grp, sum)[as.character(unique(grp))]), cs$S[, 2L], tolerance = 1e-8)
	# the null scores are stationary on the null design; deterministic across fresh null fits
	expect_lt(max(abs(drop(crossprod(X0, r)))), 1e-6 * length(y))
	expect_identical(scores_of(new_inf("InferenceCountKKGLMM", kk_des(4, "count", n = 60L, effect = 0.3))), r)
	skip_if_not_installed("lme4")
	g <- lme4::glmer(y ~ X0[, -1L] + (1 | g), family = stats::poisson, data = data.frame(y = y, g = factor(grp)), nAGQ = 25)
	expect_equal(as.numeric(dt$params[seq_len(k)]), unname(lme4::fixef(g)), tolerance = 2e-3)
})

test_that("KK ordinal GLMM: = the KK CLMM logit unit scores at the same parameters, ordinal::clmm, kernel score", {
	skip_without_score_exports()
	inf <- new_inf("InferenceOrdinalKKGLMM", kk_des(5, "ordinal", n = 60L, effect = 0.5))
	p <- priv_of(inf)
	r <- scores_of(inf)
	dt <- detail_of("InferenceOrdinalKKGLMM", inf)
	X0 <- dt$X; y <- as.integer(dt$y); grp <- dt$group; w <- as.numeric(p$w); K <- dt$K; k <- ncol(X0)
	expect_true(isTRUE(dt$converged) && isTRUE(dt$accepted))
	al <- dt$params[seq_len(K - 1L)]; be <- dt$params[K - 1L + seq_len(k)]; ls <- dt$params[K + k]
	raw <- c(al[1L], log(diff(al)))
	expect_identical(dt$n_gh, 60L) # DECISION-v1.0.7-TODO-244b
	cl <- EDI:::fast_ordinal_clmm_unit_scores_cpp(X = cbind(w, X0), y = y, group_id = grp, K = K, j_T = 0L,
		params = c(raw, 0, be, ls), link = "logit", n_gh = 60L)
	expect_equal(r, ifelse(abs(cl$unit_scores) < 1e-6, 0, cl$unit_scores), tolerance = 1e-9)
	expect_equal(sum(w * r), cl$total_score, tolerance = 1e-8)
	expect_equal(sum(w * r), EDI:::get_ordinal_glmm_score_cpp(cbind(w, X0), y, grp, c(raw, 0, be, ls), K, n_gh = 60L)[K], tolerance = 1e-8)
	skip_if_not_installed("ordinal")
	cm <- ordinal::clmm(factor(y, ordered = TRUE) ~ X0 + (1 | g), data = data.frame(y = y, g = factor(grp)), nAGQ = 20)
	expect_equal(unname(cm$beta), be, tolerance = 2e-3)
})

test_that("KK proportion GLMM: numeric derivatives of the clogit + GH logistic likelihood, the kernel's score", {
	skip_without_score_exports()
	inf <- new_inf("InferencePropKKGLMM", kk_des(6, "proportion", n = 60L, effect = 0.3))
	p <- priv_of(inf)
	r <- scores_of(inf)
	dt <- detail_of("InferencePropKKGLMM", inf)
	X0 <- dt$X; y <- dt$y; grp <- dt$group; w <- as.numeric(p$w); k <- ncol(X0)
	Pd <- dt$pairs_disc; ig <- dt$in_glmm
	expect_gt(nrow(Pd), 0L)
	expect_true(isTRUE(dt$converged) && isTRUE(dt$accepted))
	be <- dt$params[seq_len(k)]; ls <- dt$params[k + 1L]
	ll <- function(e) {
		lg <- gh_loglik(e[ig], grp[ig], ls, function(et, i) y[ig][i] * et - log1p(exp(et)), 20L)
		ed <- e[Pd[, 1L]] - e[Pd[, 2L]]
		lg + sum(y[Pd[, 1L]] * ed - log1p(exp(ed)))
	}
	# the conditional-logit rows have no intercept: eta_a - eta_b drops it
	eta <- drop(X0 %*% be)
	idx <- c(as.vector(Pd[seq_len(min(2L, nrow(Pd))), ]), which(ig)[1:6])
	expect_equal(r[idx], num_unit_derivs(ll, eta, idx), tolerance = 1e-6)
	# the class kernel's treatment score at the null, its own (treated minus control) pair orientation
	TC <- t(apply(Pd, 1L, function(ab) if (w[ab[1L]] == 1) ab else rev(ab)))
	Xd <- cbind(1, X0[TC[, 1L], -1L, drop = FALSE] - X0[TC[, 2L], -1L, drop = FALSE])
	ordg <- order(grp[ig])
	Xc <- with_w(X0, w)[ig, , drop = FALSE][ordg, , drop = FALSE]
	sc <- EDI:::get_clogit_plus_glmm_score_cpp(Xd, y[TC[, 1L]], Xc, y[ig][ordg], grp[ig][ordg],
		c(be[1L], 0, be[-1L], ls), TRUE, TRUE)
	expect_equal(sum(w * r), sc[2L], tolerance = 1e-8)
})

test_that("KK conditional logit GLMM OneLik: the KK conditional logit OneLik scores (same likelihood)", {
	skip_without_score_exports()
	des <- kk_des(7, "incidence", n = 60L, effect = 0.5)
	expect_equal(scores_of(new_inf("InferenceIncidKKCondLogitGLMMOneLik", des)),
		scores_of(new_inf("InferenceIncidKKCondLogitOneLik", des)), tolerance = 1e-12)
})

test_that("KK hurdle Poisson OneLik: the null fit is the class kernel's constrained fit, r = the kernel likelihood's unit derivatives, sum(w r) = the kernel's treatment score", {
	# DECISION-v1.1.0-TODO-324b (b): the zero-truncated Poisson null fit uses the class kernel's adaptive 40-node rule
	# (fast_hurdle_poisson_glmm.cpp, v1.1.0-TODO-324), so every reference here is the kernel itself.
	skip_without_score_exports()
	inf <- new_inf("InferenceCountKKHurdlePoissonOneLik", kk_des(8, "count", n = 60L, effect = 0.3))
	p <- priv_of(inf)
	r <- scores_of(inf)
	dt <- detail_of("InferenceCountKKHurdlePoissonOneLik", inf)
	X0 <- dt$X; y <- dt$y; grp <- dt$group; w <- as.numeric(p$w); k <- ncol(X0)
	expect_identical(dt$n_gh, 40L)
	expect_true(isTRUE(dt$converged) && isTRUE(dt$accepted))
	pid <- EDI:::kk_rand_score_pair_ids(p)
	expect_true(all(r[pid > 0L & y == 0] == 0))
	be <- dt$params[seq_len(k)]; ls <- dt$params[k + 1L]
	pos <- dt$pos; res <- dt$res
	expect_gt(length(pos), 0L); expect_gt(length(res), 0L)
	theta <- c(be[1L], 0, be[-1L], ls)
	Xw <- with_w(X0, w)
	gp <- as.integer(grp[pos])
	# the class kernel with beta_T fixed at 0 lands on the same null fit
	kf <- EDI:::fast_kk_combined_hurdle_poisson_cpp(X_matched = Xw[pos, , drop = FALSE], y_matched = y[pos], group_id = gp,
		X_reservoir = Xw[res, , drop = FALSE], y_reservoir = y[res], j_T = 1L, start = theta, fixed_idx = 2L,
		fixed_values = 0)
	expect_true(isTRUE(kf$converged))
	expect_equal(as.numeric(kf$params), theta, tolerance = 1e-6)
	# sum(w r) = the kernel's treatment score at the null: the matched part (get_hurdle_poisson_glmm_score_cpp) plus the
	# reservoir's Poisson score, and the combined kernel's reported score
	eta <- drop(X0 %*% be)
	sc_m <- EDI:::get_hurdle_poisson_glmm_score_cpp(Xw[pos, , drop = FALSE], y[pos], gp, theta)[2L]
	sc_r <- sum(w[res] * (y[res] - exp(eta[res])))
	expect_equal(sum(w[pos] * r[pos]), sc_m, tolerance = 1e-8)
	expect_equal(sum(w * r), sc_m + sc_r, tolerance = 1e-8)
	expect_equal(sum(w * r), as.numeric(kf$score[2L]), tolerance = 1e-6)
	# per-unit scores: the derivative of the kernel's log-likelihood along a unit's own indicator column
	h <- 1e-5
	Xm <- X0[pos, , drop = FALSE]
	ker_ll <- function(i, t) -EDI:::get_hurdle_poisson_glmm_neg_loglik_cpp(cbind(Xm, as.numeric(pos == i)), y[pos], gp,
		c(be, t, ls))
	for (i in pos[1:5]) expect_equal(r[i], (ker_ll(i, h) - ker_ll(i, -h)) / (2 * h), tolerance = 1e-6, info = i)
	expect_equal(unname(r[res]), unname(y[res] - exp(eta[res])), tolerance = 1e-10)
	# the null scores are stationary on the null design
	expect_lt(max(abs(drop(crossprod(X0, r)))), 1e-6 * length(y))
	# deterministic: a second inference object (fresh null fit) gives identical scores
	expect_identical(scores_of(new_inf("InferenceCountKKHurdlePoissonOneLik", kk_des(8, "count", n = 60L, effect = 0.3))), r)
})

test_that("KK hurdle Poisson OneLik: the score p-value does not depend on the core count", {
	skip_without_score_exports()
	des <- kk_des(8, "count", n = 60L, effect = 0.3)
	pv <- vapply(c(1L, 2L), function(nc) {
		inf <- new_inf("InferenceCountKKHurdlePoissonOneLik", des)
		inf$num_cores <- nc
		inf$set_seed(17)
		verb_score(inf, r = 199L)
	}, numeric(1))
	expect_identical(pv[1L], pv[2L])
})

test_that("KK Poisson GLMM and Weibull normal frailty: the score p-value does not depend on the core count", {
	skip_without_score_exports()
	for (cl in c("InferenceCountKKGLMM", "InferenceSurvivalGLMMWeibullFrailtyNormalOneLik")) {
		des <- kk_des(if (identical(cl, "InferenceCountKKGLMM")) 4 else 9, classes[[cl]], n = 60L, effect = 0.3)
		pv <- vapply(c(1L, 2L), function(nc) {
			inf <- new_inf(cl, des)
			inf$num_cores <- nc
			inf$set_seed(17)
			verb_score(inf, r = 199L)
		}, numeric(1))
		expect_identical(pv[1L], pv[2L], info = cl)
	}
})

test_that("Weibull frailty classes: normal frailty and Clayton copula scores = the kernels' unit derivatives and scores", {
	skip_without_score_exports()
	des <- kk_des(9, "survival", n = 60L, effect = 0.3)
	# normal frailty: the null fit uses the class kernel's adaptive 30-node rule (fast_weibull_frailty.cpp,
	# DECISION-v1.1.0-TODO-324a / -324b), so the references are the kernel itself
	inf <- new_inf("InferenceSurvivalGLMMWeibullFrailtyNormalOneLik", des)
	p <- priv_of(inf)
	r <- scores_of(inf)
	dt <- detail_of("InferenceSurvivalGLMMWeibullFrailtyNormalOneLik", inf)
	X0 <- dt$X; y <- dt$y; d <- dt$dead; grp <- dt$group; w <- as.numeric(p$w); k <- ncol(X0)
	expect_identical(dt$n_gh, 30L)
	expect_true(isTRUE(dt$converged) && isTRUE(dt$accepted))
	lse <- dt$params[1L]; be <- dt$params[1L + seq_len(k)]; lsu <- dt$params[k + 2L]
	theta <- c(be[1L], 0, be[-1L], lse, lsu)
	kf <- EDI:::fast_weibull_frailty_cpp(with_w(X0, w), y, d, grp, warm_start_params = theta, fixed_idx = 2L,
		fixed_values = 0)
	expect_true(isTRUE(kf$converged))
	expect_equal(as.numeric(kf$params), theta, tolerance = 1e-6)
	# per-unit scores: the derivative of the kernel's log-likelihood along a unit's own indicator column
	h <- 1e-5
	ker_ll <- function(i, t) -EDI:::get_weibull_frailty_neg_loglik_cpp(cbind(X0, as.numeric(seq_along(y) == i)), y, d,
		grp, c(be, t, lse, lsu))
	for (i in 1:8) expect_equal(r[i], (ker_ll(i, h) - ker_ll(i, -h)) / (2 * h), tolerance = 1e-6, info = i)
	expect_equal(sum(w * r), EDI:::get_weibull_frailty_score_cpp(with_w(X0, w), y, d, grp, theta)[2L], tolerance = 1e-8)
	expect_lt(max(abs(drop(crossprod(X0, r)))), 1e-6 * length(y))
	expect_identical(scores_of(new_inf("InferenceSurvivalGLMMWeibullFrailtyNormalOneLik", des)), r)
	# Clayton copula: independent data (independence boundary) and dependent pairs (shared gamma frailty)
	set.seed(10); n <- 60L
	dk <- DesignSeqOneByOneKK14$new(response_type = "survival", n = n, verbose = FALSE)
	X <- data.frame(x1 = stats::rnorm(n), x2 = stats::rnorm(n))
	for (i in seq_len(n)) dk$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	m <- replace(as.integer(dk$.__enclos_env__$private$m), is.na(dk$.__enclos_env__$private$m), 0L)
	z <- stats::rgamma(max(m) + n, 0.5, 0.5)[ifelse(m > 0L, m, max(m) + seq_len(n))]
	t <- stats::rweibull(n, 1.5, exp(0.5 * X$x1) / z); cz <- stats::rexp(n, 0.2)
	add_surv(dk, pmin(t, cz), as.numeric(t <= cz))
	for (dd in list(des, dk)) {
		inf <- new_inf("InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik", dd)
		p <- priv_of(inf)
		r <- scores_of(inf)
		dt <- detail_of("InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik", inf)
		X0 <- dt$X; w <- as.numeric(p$w); k <- ncol(X0); P <- dt$pairs
		expect_true(isTRUE(dt$accepted))
		lt <- if (isTRUE(dt$independence)) -20 else dt$params[k + 2L]
		theta <- c(dt$params[1L], 0, dt$params[2L:(k + 1L)])
		singles <- setdiff(seq_len(n), as.vector(P)) - 1L
		sc <- EDI:::get_clayton_weibull_aft_score_cpp(with_w(X0, w), dt$y, dt$dead, P - 1L, as.integer(singles), c(theta, lt))
		expect_equal(sum(w * r), sc[2L], tolerance = 1e-6)
	}
})

test_that("the scores do not depend on w: flips within pairs and a redrawn reservoir give identical r (every class)", {
	skip_without_score_exports()
	for (cl in names(classes)) {
		des <- kk_des(11, classes[[cl]], n = 60L, effect = 0.4)
		a <- new_inf(cl, des); b <- new_inf(cl, des)
		pb <- priv_of(b)
		pb$w <- flip_within_pairs(pb, 12)
		expect_false(identical(pb$w, priv_of(a)$w))
		pb$cached_values <- list()
		expect_equal(scores_of(b), scores_of(a), tolerance = 1e-8, info = cl)
	}
})

test_that("KK21 replay runs the score statistic at delta = 0 and refuses delta != 0; KK21stepwise replay refuses (DECISION-v1.0.7-TODO-229)", {
	skip_without_score_exports()
	for (cl in c("InferenceCountPoissonKKGEE", "InferenceCountKKGLMM", "InferenceContinKKGLMM")) {
		rt <- classes[[cl]]
		build <- function(ctor) {
			set.seed(3); n <- 40L
			des <- ctor$new(response_type = rt, n = n, verbose = FALSE, condition_on_ws_for_rand_tests = FALSE)
			X <- data.frame(x = stats::rnorm(n))
			for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
			des$add_all_subject_responses(if (rt == "count") stats::rpois(n, 2) else stats::rnorm(n))
			des
		}
		expect_score_kk21_replay_pval_rules(build, cl, new_inf = new_inf, pval = function(inf, r) verb_score(inf, r = r))
	}
})

test_that("the p-value equals a hand computation on supplied draws (verb; old method where it takes type)", {
	skip_without_score_exports()
	for (cl in names(classes)) {
		inf <- new_inf(cl, kk_des(13, classes[[cl]], n = 60L, effect = 0.4))
		p <- priv_of(inf)
		W <- p$generate_permutations(199L)$w_mat
		r <- scores_of(inf)
		t0 <- as.numeric(crossprod(W, r)); t <- sum(p$w * r)
		expect_identical(verb_score(inf, r = 199L, permutations = list(w_mat = W)), hand_pval(t0, t), info = cl)
		tol <- EDI:::rand_tie_tolerance(t0, t)
		expect_equal(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 199L, statistic = "score",
			permutations = list(w_mat = W)), alternative = "greater", control = edi_control(show_progress = FALSE))),
			(1 + sum(t0 >= t - tol)) / 200, info = cl)
		if (cl %in% classes_with_type) {
			b <- new_inf(cl, kk_des(13, classes[[cl]], n = 60L, effect = 0.4))
			expect_identical(priv_of(b)$compute_rand_two_sided_pval_private(r = 199L, type = "score",
				permutations = list(w_mat = W), show_progress = FALSE), hand_pval(t0, t), info = cl)
		}
	}
})

test_that("delta != 0 and transformed responses are refused; the KK LMM (additive) tests delta != 0 on y - delta w", {
	# Plan TODO-13 (DECISION-v1.1.0-TODO-300f): the count classes (rounded log shift) and the Weibull frailty classes
	# (log-time shift) take delta too (test-randomization-score-statistic-ci-survival-proportion-count.R).
	shift_classes <- c("InferenceContinKKGLMM", "InferenceCountKKGLMM", "InferenceCountPoissonKKGEE", "InferenceCountKKHurdlePoissonOneLik",
		"InferenceSurvivalGLMMWeibullFrailtyNormalOneLik", "InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik")
	for (cl in names(classes)) {
		inf <- new_inf(cl, kk_des(14, classes[[cl]]))
		expect_error(priv_of(inf)$compute_score_rand_pval(r = 51L, transform_responses = "log"), "transform_responses", info = cl)
		if (cl %in% shift_classes) {
			expect_true(EDI:::rand_score_hook_takes_delta(priv_of(inf)), info = cl)
			next
		}
		expect_error(priv_of(inf)$compute_score_rand_pval(r = 51L, delta = 0.5), "delta = 0", info = cl)
	}
	skip_without_score_exports()
	des <- kk_des(14, "continuous")
	inf <- new_inf("InferenceContinKKGLMM", des)
	p <- priv_of(inf)
	W <- p$generate_permutations(99L)$w_mat
	r1 <- p$rand_score_residuals(delta = 0.7)
	expect_equal(r1, EDI:::kk_lmm_rand_score_residuals(p, y = as.numeric(p$y) - 0.7 * as.numeric(p$w)), tolerance = 1e-10)
	expect_identical(p$compute_score_rand_pval(r = 99L, delta = 0.7, permutations = list(w_mat = W)),
		hand_pval(as.numeric(crossprod(W, r1)), sum(p$w * r1)))
	expect_error(p$compute_score_rand_pval(r = 51L, transform_responses = "log"), "transform_responses")
})

test_that("layouts: all pairs (binary match) and pairs plus reservoir both give accepted null fits and finite p-values", {
	skip_without_score_exports()
	for (cl in names(classes)) {
		for (des in list(bm_des(15, classes[[cl]]), kk_des(15, classes[[cl]]))) {
			inf <- new_inf(cl, des)
			pid <- EDI:::kk_rand_score_pair_ids(priv_of(inf))
			r <- scores_of(inf)
			expect_true(!is.null(r) && all(is.finite(r)), info = paste(cl, mean(pid > 0)))
			pv <- verb_score(inf, r = 99L)
			expect_true(is.finite(pv) && pv > 0 && pv <= 1, info = paste(cl, mean(pid > 0)))
		}
		expect_true(all(EDI:::kk_rand_score_pair_ids(priv_of(new_inf(cl, bm_des(15, classes[[cl]])))) > 0L))
	}
})

test_that("a random-intercept variance at the boundary (no pair effect) gives an accepted null fit near the GLM scores", {
	skip_without_score_exports()
	glmm <- c("InferenceContinKKGLMM", "InferenceCountKKGLMM", "InferenceOrdinalKKGLMM", "InferencePropKKGLMM",
		"InferenceCountKKHurdlePoissonOneLik", "InferenceSurvivalGLMMWeibullFrailtyNormalOneLik")
	for (cl in glmm) {
		hit <- FALSE
		for (s in 16:25) {
			inf <- new_inf(cl, kk_des(s, classes[[cl]], sd_u = 0))
			dt <- detail_of(cl, inf)
			k <- length(dt$params)
			ls <- dt$params[k]
			if (ls > -4) next
			hit <- TRUE
			expect_true(isTRUE(dt$accepted), info = cl)
			expect_true(all(is.finite(scores_of(inf))), info = cl)
			expect_true(is.finite(verb_score(inf, r = 99L)), info = cl)
			break
		}
		expect_true(hit, info = paste(cl, "no data set with the variance at the boundary in 10 tries"))
	}
	# the LMM at the boundary: r -> the least-squares residuals / sigma_e^2
	for (s in 16:40) {
		inf <- new_inf("InferenceContinKKGLMM", kk_des(s, "continuous", sd_u = 0))
		dt <- detail_of("InferenceContinKKGLMM", inf)
		k <- ncol(dt$X)
		if (dt$params[k + 2L] > -8) next
		e <- stats::lm.fit(dt$X, dt$y)$residuals
		expect_equal(as.numeric(dt$unit_scores), e / exp(2 * dt$params[k + 1L]), tolerance = 1e-4)
		break
	}
})

test_that("null size by simulation (300 reps, n = 50, KK14, r = 199, alpha = 0.05) is within a loose band", {
	skip_without_score_exports()
	skip_on_cran()
	for (cl in names(classes)) {
		rej <- vapply(seq_len(300L), function(s) {
			inf <- new_inf(cl, kk_des(1000L + s, classes[[cl]]))
			inf$set_seed(s)
			isTRUE(suppressWarnings(priv_of(inf)$compute_score_rand_pval(r = 199L)) <= 0.05)
		}, logical(1))
		expect_true(mean(rej) >= 0.01 && mean(rej) <= 0.10, info = paste(cl, mean(rej)))
	}
})

test_that("the score p-value agrees with the refit statistic's p-value on the same data, and is faster", {
	skip_without_score_exports()
	skip_on_cran()
	for (cl in c("InferenceCountPoissonKKGEE", "InferenceCountKKGLMM")) {
		res <- t(vapply(seq_len(12L), function(s) {
			des <- kk_des(2000L + s, classes[[cl]], effect = 0.6 * (s - 1) / 11)
			a <- new_inf(cl, des); a$set_seed(s); b <- new_inf(cl, des); b$set_seed(s)
			t0 <- proc.time()[["elapsed"]]
			ps <- verb_score(a, r = 199L)
			t1 <- proc.time()[["elapsed"]]
			pr <- suppressWarnings(edi_result_strip(b$compute_pval(procedure = edi_randomization(r = 199L, statistic = "estimate"),
				control = edi_control(show_progress = FALSE))))
			t2 <- proc.time()[["elapsed"]]
			c(ps, pr, t1 - t0, t2 - t1)
		}, numeric(4)))
		expect_gt(stats::cor(res[, 1L], res[, 2L], use = "complete.obs"), 0.85, label = cl)
		expect_lt(sum(res[, 3L]), sum(res[, 4L]), label = cl)
	}
})
