library(testthat)
library(EDI)

# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-6): the score randomization statistic
# (edi_randomization(statistic = "score"); compute_rand_two_sided_pval(type = "score") where the old method has `type`)
# for the ordinal model classes: InferenceOrdinalPropOddsRegr, InferenceOrdinalOrderedProbitRegr,
# InferenceOrdinalCloglogRegr, InferenceOrdinalCauchitRegr, InferenceOrdinalPartialProportionalOddsRegr,
# InferenceOrdinalAdjCatLogitRegr, InferenceOrdinalContRatioRegr, InferenceOrdinalStereotypeLogitRegr (both branches of
# DECISION-v1.1.0-TODO-300g), InferenceOrdinalGCompMeanDiff and the KK InferenceOrdinalKKCondAdjCatLogitRegr. Each
# class's private rand_score_residuals() returns the per-unit scores r_i of its treatment coefficient at the null fit
# (every term containing w removed), computed by the C++ cores ordinal_null_unit_scores_cpp(),
# stereotype_null_rand_scores_cpp() and kk_cond_adjcat_null_unit_scores_cpp(), which polish the kernels' null fits by
# damped Newton. Checked here: the null fits against MASS::polr / ordinal::clm / VGAM (where installed) and their
# stationarity under test-only R log-likelihoods, the per-unit scores against numeric derivatives of those
# log-likelihoods in each unit's linear predictor, sum_i w_i r_i against the kernels' total treatment score on the
# design that carries w, the g-computation estimand's gradient, w-invariance (KK: flips within pairs), the replay-design
# refusal, p-values against a hand computation on supplied permutations, the delta / transform refusals, the rank
# classes' refusal, sparse / few / many categories, the stereotype sup statistic against the Pearson chi-square, null
# size by simulation and agreement with the refit statistic's p-value.

score_exports_loaded <- function() {
	ok <- tryCatch({
		EDI:::ordinal_null_unit_scores_cpp("cumulative", c(1, 2, 3, 2), matrix(c(0, 1, 2, 1), 4, 1))
		EDI:::stereotype_null_rand_scores_cpp(c(1, 2, 3, 2), matrix(numeric(0), 4, 0))
		EDI:::kk_cond_adjcat_null_unit_scores_cpp(c(1, 2, 3, 2), c(1L, 1L, 0L, 0L), matrix(numeric(0), 4, 0))
		TRUE
	}, error = function(e) FALSE)
	isTRUE(ok)
}
skip_without_score_exports <- function() {
	skip_if_not(score_exports_loaded(),
		"needs the owner's build: the v1.1.0-TODO-300 ordinal score exports are not in the loaded EDI.so")
}

ord_y <- function(eta, K) 1 + rowSums(outer(eta + stats::rlogis(length(eta)), stats::qlogis(seq_len(K - 1L) / K), ">"))

ord_bernoulli <- function(seed, n = 60L, effect = 0, K = 4L, p = 2L, design = DesignFixedBernoulli) {
	set.seed(seed)
	des <- design$new(n = n, response_type = "ordinal", verbose = FALSE)
	X <- as.data.frame(matrix(rnorm(n * max(p, 1L)), n))
	names(X) <- paste0("x", seq_len(ncol(X)))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	des$add_all_subject_responses(ord_y(effect * w + if (p > 0L) 0.8 * X$x1 else 0, K))
	des
}
ord_kk14 <- function(seed, n = 60L, effect = 0, K = 4L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(response_type = "ordinal", n = n, verbose = FALSE)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	des$add_all_subject_responses(ord_y(effect * des$get_w() + 1.2 * X$x1, K))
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
codes <- function(y) match(y, sort(unique(y))) - 1L
verb_score <- function(inf, ...) edi_result_strip(inf$compute_pval(procedure = edi_randomization(statistic = "score", ...),
	control = edi_control(show_progress = FALSE)))

# Test-only R log-likelihoods (the package computes the scores in C++ only, DECISION-v1.1.0-TODO-300b). Each takes
# the per-unit linear predictor eta (the treatment enters it as + beta_T w) so the per-unit score is d ll / d eta_i.
link_cdf <- list(logit = stats::plogis, probit = stats::pnorm, cauchit = stats::pcauchy,
	cloglog = function(z) -expm1(-exp(z)))
ll_cum_units <- function(alpha, eta, c, F, B_eta = NULL) {
	K <- length(alpha) + 1L
	z <- function(k) {
		zk <- alpha[pmin(pmax(k, 1L), K - 1L)] - eta
		if (!is.null(B_eta)) zk <- zk - B_eta[cbind(seq_along(eta), pmin(pmax(k, 1L), K - 1L))]
		zk
	}
	up <- ifelse(c + 1L <= K - 1L, F(z(c + 1L)), 1)
	lo <- ifelse(c >= 1L, F(z(c)), 0)
	log(up - lo)
}
ll_acat_units <- function(alpha, eta, c) {
	K <- length(alpha) + 1L
	L <- vapply(0:(K - 1L), function(k) if (k == K - 1L) rep(0, length(eta)) else sum(alpha[(k + 1L):(K - 1L)]) - (K - 1L - k) * eta,
		numeric(length(eta)))
	L <- matrix(L, ncol = K)
	L[cbind(seq_along(c), c + 1L)] - apply(L, 1L, function(l) max(l) + log(sum(exp(l - max(l)))))
}
ll_cr_units <- function(alpha, eta, c) {
	K <- length(alpha) + 1L
	vapply(seq_along(c), function(i) {
		js <- 0:min(c[i], K - 2L)
		z <- c[i] > js
		t <- alpha[js + 1L] + eta[i]
		sum(ifelse(z, stats::plogis(t, log.p = TRUE), stats::plogis(-t, log.p = TRUE)))
	}, numeric(1))
}
st_phi <- function(gamma) {
	if (!length(gamma)) return(c(0, 1))
	e <- exp(gamma)
	c(0, cumsum(e) / (1 + sum(e)), 1)
}
ll_st_units <- function(alpha, phi, eta, c) {
	L <- cbind(0, outer(rep(1, length(eta)), alpha)) + outer(eta, phi)
	L[cbind(seq_along(c), c + 1L)] - apply(L, 1L, function(l) max(l) + log(sum(exp(l - max(l)))))
}
per_unit_deriv <- function(ll_units, eta, h = 1e-6) (ll_units(eta + h) - ll_units(eta - h)) / (2 * h)

cum_classes <- c(logit = "InferenceOrdinalPropOddsRegr", probit = "InferenceOrdinalOrderedProbitRegr",
	cloglog = "InferenceOrdinalCloglogRegr", cauchit = "InferenceOrdinalCauchitRegr")
model_classes <- c(unname(cum_classes), "InferenceOrdinalPartialProportionalOddsRegr", "InferenceOrdinalAdjCatLogitRegr",
	"InferenceOrdinalContRatioRegr", "InferenceOrdinalStereotypeLogitRegr", "InferenceOrdinalGCompMeanDiff")

test_that("the ordinal model classes are in the generated score class list; rank, KK GLMM / GEE classes are not", {
	cls <- EDI:::edi_rand_score_statistic_classes()
	expect_true(all(c(model_classes, "InferenceOrdinalKKCondAdjCatLogitRegr") %in% cls))
	# InferenceOrdinalKKGLMM joined in plan TODO-9 (test-randomization-score-statistic-kk-mixed.R); KK GEE ordinal refuses
	expect_false(any(c("InferenceOrdinalRidit", "InferenceOrdinalJonckheereTerpstraTest", "InferenceOrdinalPairedSignTest",
		"InferenceOrdinalKKGEE") %in% cls))
})

test_that("rank classes refuse the score statistic (DECISION-v1.1.0-TODO-300d)", {
	des <- ord_bernoulli(1)
	for (cl in c("InferenceOrdinalRidit", "InferenceOrdinalJonckheereTerpstraTest")) {
		inf <- get(cl)$new(des, verbose = FALSE)
		expect_error(verb_score(inf, r = 51L), class = "edi_unsupported_procedure", info = cl)
	}
})

test_that("cumulative links: null fit = clm / polr, stationary, per-unit scores = numeric derivatives, kernel score", {
	skip_without_score_exports()
	des <- ord_bernoulli(2, effect = 0.5)
	for (link in names(cum_classes)) {
		inf <- get(cum_classes[[link]])$new(des, verbose = FALSE)
		p <- priv_of(inf)
		y <- as.numeric(p$y); w <- as.numeric(p$w); c <- codes(y); K <- max(c) + 1L
		r <- scores_of(inf)
		dt <- EDI:::ordinal_rand_score_cumulative(p, link, detail = TRUE)
		expect_equal(r, as.numeric(dt$unit_scores), info = link)
		expect_true(isTRUE(dt$converged) && dt$max_abs_null_score <= 1e-10 * length(y), info = link)
		X <- dt$X
		expect_false(any(c("w", "treatment") %in% colnames(X)), info = link)
		a <- dt$params[seq_len(K - 1L)]; b <- dt$params[K - 1L + seq_len(ncol(X))]
		F <- link_cdf[[link]]
		# stationary for an R log-likelihood (numeric gradient)
		llf <- function(q) sum(ll_cum_units(q[seq_len(K - 1L)], drop(X %*% q[K - 1L + seq_len(ncol(X))]), c, F))
		expect_lt(max(abs(num_grad(llf, dt$params))), 1e-5, label = link)
		eta <- drop(X %*% b)
		expect_equal(r, per_unit_deriv(function(e) ll_cum_units(a, e, c, F), eta), tolerance = 1e-6, info = link)
		expect_equal(num_grad(function(t) sum(ll_cum_units(a, eta + w * t, c, F)), 0), sum(w * r), tolerance = 1e-6, info = link)
		# the reference fit: ordinal::clm on the same null design (same parameterization theta_k - x'beta)
		if (requireNamespace("ordinal", quietly = TRUE)) {
			df <- data.frame(y = ordered(y), X)
			ref <- ordinal::clm(stats::reformulate(colnames(X), "y"), data = df, link = link,
				control = ordinal::clm.control(gradTol = 1e-10))
			expect_equal(unname(c(ref$alpha, ref$beta)), dt$params, tolerance = 1e-5, info = link)
		}
		# the kernel's total treatment score at (alpha, beta_T = 0, beta) on [w | X] (cloglog: the kernel's +x'b sign)
		sgn <- if (link == "cloglog") -1 else 1
		sfun <- switch(link, logit = EDI:::get_ordinal_regression_score_cpp, probit = EDI:::get_ordinal_probit_regression_score_cpp,
			cloglog = EDI:::get_ordinal_cloglog_regression_score_cpp, cauchit = EDI:::get_ordinal_cauchit_regression_score_cpp)
		S <- sfun(cbind(w, X), y, c(a, 0, sgn * b))
		expect_equal(sgn * S[K], sum(w * r), tolerance = 1e-8, info = link)
	}
	if (requireNamespace("MASS", quietly = TRUE)) {
		p <- priv_of(InferenceOrdinalPropOddsRegr$new(des, verbose = FALSE))
		dt <- EDI:::ordinal_rand_score_cumulative(p, "logit", detail = TRUE)
		ref <- MASS::polr(factor(p$y) ~ dt$X, method = "logistic")
		expect_equal(unname(c(ref$zeta, ref$coefficients)), dt$params, tolerance = 1e-4)
	}
})

test_that("partial proportional odds: nonparallel null fit = clm(nominal), scores; empty nonparallel = PO scores", {
	skip_without_score_exports()
	des <- ord_bernoulli(3, n = 120L, effect = 0.5)
	po <- scores_of(InferenceOrdinalPropOddsRegr$new(des, verbose = FALSE))
	expect_equal(scores_of(InferenceOrdinalPartialProportionalOddsRegr$new(des, verbose = FALSE)), po, tolerance = 1e-10)
	inf <- InferenceOrdinalPartialProportionalOddsRegr$new(des, nonparallel = "x1", verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); w <- as.numeric(p$w); c <- codes(y); K <- max(c) + 1L
	r <- scores_of(inf)
	dt <- EDI:::ordinal_rand_score_cumulative(p, "logit", nonparallel = "x1", detail = TRUE)
	expect_equal(r, as.numeric(dt$unit_scores))
	expect_identical(colnames(dt$X_nonparallel), "x1")
	expect_true(isTRUE(dt$converged))
	Xp <- dt$X; Xn <- dt$X_nonparallel
	a <- dt$params[seq_len(K - 1L)]; b <- dt$params[K - 1L + seq_len(ncol(Xp))]
	B <- matrix(dt$params[K - 1L + ncol(Xp) + seq_len(K - 1L)], nrow = 1L)  # one nonparallel column: B_k per threshold
	eta <- drop(Xp %*% b); Beta <- drop(Xn) %o% drop(B)
	llu <- function(e) ll_cum_units(a, e, c, stats::plogis, B_eta = Beta)
	expect_equal(r, per_unit_deriv(llu, eta), tolerance = 1e-6)
	expect_false(isTRUE(all.equal(r, po)))
	if (requireNamespace("ordinal", quietly = TRUE)) {
		df <- data.frame(y = ordered(y), x1 = drop(Xn), x2 = drop(Xp))
		ref <- ordinal::clm(y ~ x2, nominal = ~ x1, data = df, control = ordinal::clm.control(gradTol = 1e-10))
		expect_equal(as.numeric(stats::logLik(ref)), -dt$neg_loglik, tolerance = 1e-7)
	}
	expect_equal(num_grad(function(t) sum(llu(eta + w * t)), 0), sum(w * r), tolerance = 1e-6)
})

test_that("adjacent-category and continuation-ratio: null fit, stationarity, per-unit scores, kernel score, VGAM", {
	skip_without_score_exports()
	des <- ord_bernoulli(4, n = 100L, effect = 0.5)
	for (model in c("adjacent_category", "continuation_ratio")) {
		cl <- if (model == "adjacent_category") "InferenceOrdinalAdjCatLogitRegr" else "InferenceOrdinalContRatioRegr"
		inf <- get(cl)$new(des, verbose = FALSE)
		p <- priv_of(inf)
		y <- as.numeric(p$y); w <- as.numeric(p$w); c <- codes(y); K <- max(c) + 1L
		r <- scores_of(inf)
		dt <- EDI:::ordinal_rand_score_adjcat_contratio(p, model, detail = TRUE)
		expect_equal(r, as.numeric(dt$unit_scores), info = cl)
		expect_true(isTRUE(dt$converged), info = cl)
		X <- dt$X
		a <- dt$params[seq_len(K - 1L)]; b <- dt$params[K - 1L + seq_len(ncol(X))]
		llu <- if (model == "adjacent_category") function(al, e) ll_acat_units(al, e, c) else function(al, e) ll_cr_units(al, e, c)
		llf <- function(q) sum(llu(q[seq_len(K - 1L)], drop(X %*% q[K - 1L + seq_len(ncol(X))])))
		expect_lt(max(abs(num_grad(llf, dt$params))), 1e-5, label = cl)
		eta <- drop(X %*% b)
		expect_equal(r, per_unit_deriv(function(e) llu(a, e), eta), tolerance = 1e-6, info = cl)
		if (model == "adjacent_category") {
			L <- matrix(vapply(0:(K - 1L), function(j) if (j == K - 1L) rep(0, length(eta)) else sum(a[(j + 1L):(K - 1L)]) - (K - 1L - j) * eta,
				numeric(length(eta))), ncol = K)
			P <- exp(L - apply(L, 1L, function(l) max(l) + log(sum(exp(l - max(l))))))
			expect_equal(r, c - drop(P %*% (0:(K - 1L))), tolerance = 1e-10)  # r = y - E[Y] on the category codes
		}
		sfun <- if (model == "adjacent_category") EDI:::get_adjacent_category_logit_score_cpp else EDI:::get_continuation_ratio_regression_score_cpp
		S <- sfun(cbind(w, X), y, c(a, 0, b))
		expect_equal(S[K], sum(w * r), tolerance = 1e-8, info = cl)
		if (requireNamespace("VGAM", quietly = TRUE)) {
			df <- data.frame(y = ordered(y), X)
			fam <- if (model == "adjacent_category") VGAM::acat(parallel = TRUE) else VGAM::cratio(parallel = TRUE)
			ref <- suppressWarnings(VGAM::vglm(stats::reformulate(colnames(X), "y"), family = fam, data = df))
			expect_equal(as.numeric(stats::logLik(ref)), -dt$neg_loglik, tolerance = 1e-6, info = cl)
		}
	}
})

test_that("stereotype with covariates that determine phi: r = phi_y - sum phi_k p_k at the polished null fit, kernel score", {
	skip_without_score_exports()
	des <- ord_bernoulli(5, n = 200L, effect = 0.4)
	inf <- InferenceOrdinalStereotypeLogitRegr$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); w <- as.numeric(p$w); c <- codes(y); K <- max(c) + 1L
	r <- scores_of(inf)
	expect_false(is.matrix(r))
	dt <- EDI:::ordinal_rand_score_stereotype(p, detail = TRUE)
	expect_identical(dt$branch, "phi")
	expect_true(isTRUE(dt$accepted) && isTRUE(dt$information_positive_definite))
	expect_lte(max(dt$phi_se), EDI:::ORDINAL_STEREOTYPE_PHI_SE_BOUND)
	expect_equal(r, as.numeric(dt$unit_scores))
	X <- dt$X; q <- ncol(X)
	a <- dt$params[seq_len(K - 1L)]; b <- dt$params[K - 1L + seq_len(q)]; g <- dt$params[K - 1L + q + seq_len(K - 2L)]
	phi <- st_phi(g)
	expect_equal(as.numeric(dt$phi), phi, tolerance = 1e-10)
	eta <- drop(X %*% b)
	llf <- function(th) sum(ll_st_units(th[seq_len(K - 1L)], st_phi(th[K - 1L + q + seq_len(K - 2L)]), drop(X %*% th[K - 1L + seq_len(q)]), c))
	expect_lt(max(abs(num_grad(llf, dt$params))), 1e-5)
	expect_equal(r, unname(per_unit_deriv(function(e) ll_st_units(a, phi, e, c), eta)), tolerance = 1e-6)
	L <- cbind(0, outer(rep(1, length(eta)), a)) + outer(eta, phi)
	P <- exp(L - apply(L, 1L, function(l) max(l) + log(sum(exp(l - max(l))))))
	expect_equal(r, unname(phi[c + 1L] - drop(P %*% phi)), tolerance = 1e-10)
	S <- EDI:::get_stereotype_logit_score_cpp(cbind(w, X), y, c(a, 0, b, g))
	expect_equal(S[K], sum(w * r), tolerance = 1e-8)
	# the polished fit is at least as good as the class's own kernel with its multistart (lower or equal neg-loglik)
	prim <- EDI:::fast_stereotype_logit_cpp(X, y, estimate_only = TRUE)
	expect_lte(dt$neg_loglik, -llf(prim$params) + 1e-9)
})

test_that("stereotype: no covariates or undetermined phi gives the sup statistic; = Pearson chi-square; two-sided only", {
	skip_without_score_exports()
	des <- ord_bernoulli(6, n = 80L, effect = 0.8, p = 0L, design = DesignFixediBCRD)
	inf <- InferenceOrdinalStereotypeLogitRegr$new(des, model_formula = ~ 1, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); w <- as.numeric(p$w); n <- length(y)
	R <- scores_of(inf)
	expect_true(is.matrix(R) && isTRUE(attr(R, "rand_score_quadratic")))
	dt <- EDI:::ordinal_rand_score_stereotype(p, detail = TRUE)
	expect_identical(dt$branch, "sup"); expect_identical(dt$sup_reason, "no_covariates")
	pearson <- function(wv) unname(suppressWarnings(stats::chisq.test(table(wv, y), correct = FALSE))$statistic)
	n1 <- sum(w); n0 <- n - n1
	expect_equal(sum(crossprod(R, w)^2) * n^2 / (n1 * n0), pearson(w), tolerance = 1e-10)
	# p-value on supplied complete-randomization draws = the Pearson statistic's p-value (n_T fixed)
	W <- p$generate_permutations(199L)$w_mat
	expect_true(all(colSums(W) == n1))
	x2 <- apply(W, 2L, pearson)
	tol <- 1e-8 * max(abs(c(x2, pearson(w))))
	ref <- (1 + sum(x2 >= pearson(w) - tol)) / 200
	expect_equal(verb_score(inf, r = 199L, permutations = list(w_mat = W)), ref)
	expect_error(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 199L, statistic = "score"),
		alternative = "greater", control = edi_control(show_progress = FALSE))), class = "edi_unsupported_procedure")
	# with covariates but phi not determined (here forced through the bound): the sup branch on the null fit's
	# fitted probabilities; a pure-noise covariate leaves phi undetermined under the default bound
	d2 <- ord_bernoulli(7, n = 60L, effect = 0)
	p2 <- priv_of(InferenceOrdinalStereotypeLogitRegr$new(d2, verbose = FALSE))
	forced <- EDI:::ordinal_rand_score_stereotype(p2, detail = TRUE, phi_se_bound = 1e-8)
	expect_identical(forced$branch, "sup"); expect_identical(forced$sup_reason, "phi_standard_error_above_bound")
	E <- forced$residuals; Pf <- forced$fitted
	V <- diag(colSums(Pf)) - crossprod(Pf)
	U <- drop(crossprod(E, p2$w))
	expect_equal(sum(crossprod(forced$score_matrix, p2$w)^2), drop(t(U) %*% MASS::ginv(V) %*% U), tolerance = 1e-8)
	set.seed(8)
	dn <- DesignFixedBernoulli$new(n = 60L, response_type = "ordinal", verbose = FALSE)
	dn$add_all_subjects_to_experiment(data.frame(x1 = rnorm(60)))
	dn$assign_w_to_all_subjects()
	dn$add_all_subject_responses(sample(1:4, 60, replace = TRUE))
	pn <- priv_of(InferenceOrdinalStereotypeLogitRegr$new(dn, verbose = FALSE))
	dn_dt <- EDI:::ordinal_rand_score_stereotype(pn, detail = TRUE)
	expect_identical(dn_dt$branch, "sup")
	expect_true(dn_dt$sup_reason %in% c("phi_standard_error_above_bound", "phi_information_not_positive_definite"))
	# K = 2: no free phi, always the (logistic) score
	d3 <- ord_bernoulli(9, n = 60L, effect = 0.5, K = 2L)
	r3 <- scores_of(InferenceOrdinalStereotypeLogitRegr$new(d3, verbose = FALSE))
	expect_false(is.matrix(r3))
})

test_that("g-computation mean difference: the PO score, and the estimand's gradient at the null points along beta_T", {
	skip_without_score_exports()
	des <- ord_bernoulli(10, effect = 0.5)
	inf <- InferenceOrdinalGCompMeanDiff$new(des, verbose = FALSE)
	p <- priv_of(inf)
	r <- scores_of(inf)
	expect_equal(r, scores_of(InferenceOrdinalPropOddsRegr$new(des, verbose = FALSE)), tolerance = 1e-12)
	dt <- EDI:::ordinal_rand_score_cumulative(p, "logit", detail = TRUE)
	K <- length(unique(p$y))
	X_fit <- cbind(treatment = as.numeric(p$w), dt$X)
	theta <- c(dt$params[seq_len(K - 1L)], 0, dt$params[-seq_len(K - 1L)])
	g <- p$compute_md_gradient(X_fit, theta, K - 1L, 1L)
	expect_gt(abs(g[K]), 0.05)
	expect_lt(max(abs(g[-K])), 1e-6)
})

test_that("KK conditional adjacent-category: sum(w r) is the class's conditional-logit treatment score; pair flips", {
	skip_without_score_exports()
	des <- ord_kk14(11, n = 80L, effect = 0.4)
	inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); w <- as.numeric(p$w); X <- as.matrix(p$get_X())
	r <- scores_of(inf)
	dt <- EDI:::kk_cond_adjcat_rand_score_residuals(p, detail = TRUE)
	expect_gt(dt$n_rows, 3L)
	expect_true(isTRUE(dt$converged))
	pid <- EDI:::kk_rand_score_pair_ids(p)
	expect_true(all(r[pid == 0L] == 0))
	for (k in setdiff(unique(pid), 0L)) expect_equal(sum(r[pid == k]), 0, tolerance = 1e-12)
	# The class's own stacked rows (expand_adjacent_category_data_cpp() + collect_discordant_pairs_cpp())
	setup <- p$ordinal_cond_clogit_compute_setup()
	ex <- EDI:::expand_adjacent_category_data_cpp(as.integer(setup$y_ord), as.integer(w), as.integer(setup$strata_ids), as.integer(setup$K))
	rows_of <- unlist(lapply(seq_along(y), function(i) rep(i, sum(setup$y_ord[i] == seq_len(setup$n_alpha) | setup$y_ord[i] == seq_len(setup$n_alpha) + 1L))))
	cd <- EDI:::collect_discordant_pairs_cpp(as.numeric(ex$y), as.numeric(ex$w), X[rows_of, , drop = FALSE], as.integer(ex$strata))
	expect_equal(cd$nd, dt$n_rows)
	b_full <- numeric(ncol(X)); b_full[as.integer(dt$kept_columns)] <- dt$beta
	S <- sum(cd$t_diffs * (cd$y_01 - stats::plogis(drop(cd$X_diffs %*% b_full))))
	expect_equal(S, sum(w * r), tolerance = 1e-9)
	# stationary for the rows' logistic log-likelihood
	llr <- function(bb) sum(stats::dbinom(cd$y_01, 1, stats::plogis(drop(cd$X_diffs %*% replace(numeric(ncol(X)), as.integer(dt$kept_columns), bb))), log = TRUE))
	expect_lt(max(abs(num_grad(llr, dt$beta))), 1e-6)
	# flip w within pairs and redraw the reservoir: identical r
	b <- InferenceOrdinalKKCondAdjCatLogitRegr$new(des, verbose = FALSE)
	pb <- priv_of(b)
	set.seed(12)
	w_new <- pb$w
	for (k in setdiff(unique(pid), 0L)) if (runif(1) < 0.5) w_new[pid == k] <- 1 - w_new[pid == k]
	w_new[pid == 0L] <- rbinom(sum(pid == 0L), 1, 0.5)
	pb$w <- w_new
	pb$cached_values <- list()
	expect_equal(scores_of(b), r, tolerance = 1e-12)
	# Rows separated by the covariate differences (seed found by search): the null fit runs off to infinity, every
	# score is below 1e-6 and is zeroed (DECISION-v1.1.0-TODO-300o), so the p-value is 1, not NA.
	sep <- InferenceOrdinalKKCondAdjCatLogitRegr$new(ord_kk14(1024L, n = 50L), verbose = FALSE)
	ds <- EDI:::kk_cond_adjcat_rand_score_residuals(priv_of(sep), detail = TRUE)
	expect_true(isTRUE(ds$separated) && isTRUE(ds$accepted))
	expect_true(all(scores_of(sep) == 0))
	expect_identical(verb_score(sep, r = 99L), 1)
})

test_that("the scores do not depend on w (another assignment, same y and X: identical r)", {
	skip_without_score_exports()
	des <- ord_bernoulli(13, n = 120L, effect = 0.5)
	for (cl in model_classes) {
		a <- get(cl)$new(des, verbose = FALSE)
		r_a <- scores_of(a)
		b <- get(cl)$new(des, verbose = FALSE)
		pb <- priv_of(b)
		set.seed(14); pb$w <- sample(pb$w)
		pb$cached_values <- list()
		expect_equal(scores_of(b), r_a, tolerance = 1e-8, info = cl)
	}
	a <- InferenceOrdinalPartialProportionalOddsRegr$new(des, nonparallel = "x1", verbose = FALSE)
	b <- InferenceOrdinalPartialProportionalOddsRegr$new(des, nonparallel = "x1", verbose = FALSE)
	pb <- priv_of(b); pb$w <- 1 - pb$w; pb$cached_values <- list()
	expect_equal(scores_of(b), scores_of(a), tolerance = 1e-8)
})

test_that("replay designs refuse the score statistic (DECISION-v1.1.0-TODO-300e)", {
	for (ctor in list(DesignSeqOneByOneKK21, DesignSeqOneByOneKK21stepwise)) {
		set.seed(3); n <- 40L
		des <- ctor$new(response_type = "ordinal", n = n, verbose = FALSE, condition_on_ws_for_rand_tests = FALSE)
		X <- data.frame(x = rnorm(n)); y <- ord_y(0.8 * X$x, 4L)
		for (t in seq_len(n)) {
			des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
			EDI:::add_bounded_response_to_design(des, t, list(y = y[t], y_L = NA, y_R = NA))
		}
		for (cl in c("InferenceOrdinalKKCondAdjCatLogitRegr", "InferenceOrdinalPropOddsRegr")) {
			inf <- get(cl)$new(des, verbose = FALSE)
			cnd <- NULL
			pv <- withCallingHandlers(verb_score(inf, r = 31L),
				edi_unsupported_procedure = function(cond) { cnd <<- cond; invokeRestart("muffleWarning") })
			expect_true(is.na(pv), info = cl)
			expect_identical(cnd$reason, "rand_score_requires_fixed_pairs", info = cl)
		}
	}
})

test_that("the p-value equals a hand computation on supplied permutations, through the verb and the old method", {
	skip_without_score_exports()
	cases <- list(list(cls = c(model_classes), des = ord_bernoulli(15, n = 80L, effect = 0.5)),
		list(cls = "InferenceOrdinalKKCondAdjCatLogitRegr", des = ord_kk14(15, n = 80L, effect = 0.5)))
	for (cs in cases) for (cl in cs$cls) {
		inf <- get(cl)$new(cs$des, verbose = FALSE)
		p <- priv_of(inf)
		W <- p$generate_permutations(199L)$w_mat
		r <- scores_of(inf)
		ref <- if (is.matrix(r)) {
			t0 <- colSums(crossprod(r, W)^2); t <- sum(crossprod(r, p$w)^2)
			(1 + sum(t0 >= t - EDI:::rand_tie_tolerance(t0, t))) / 200
		} else hand_pval(as.numeric(crossprod(W, r)), sum(p$w * r))
		expect_identical(verb_score(inf, r = 199L, permutations = list(w_mat = W)), ref, info = cl)
		if ("type" %in% names(formals(edi_test_removed_method(inf, "compute_rand_two_sided_pval"))))
			expect_identical(edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 199L, type = "score",
				permutations = list(w_mat = W)), ref, info = cl)
	}
})

test_that("delta != 0 and transformed responses are refused (before any null fit, so no build needed)", {
	des <- ord_bernoulli(16)
	for (cl in model_classes) {
		inf <- get(cl)$new(des, verbose = FALSE)
		expect_error(inf$compute_pval(delta = 0.5, procedure = edi_randomization(r = 51L, statistic = "score"),
			control = edi_control(show_progress = FALSE)), "delta", info = cl)
		expect_error(priv_of(inf)$compute_score_rand_pval(r = 51L, transform_responses = "log"), "transform_responses", info = cl)
		expect_error(priv_of(inf)$compute_score_rand_pval(r = 51L, delta = 0.5), "delta = 0", info = cl)
	}
	kk <- InferenceOrdinalKKCondAdjCatLogitRegr$new(ord_kk14(16), verbose = FALSE)
	expect_error(priv_of(kk)$compute_score_rand_pval(r = 51L, delta = 0.5), "delta = 0")
	expect_error(edi_test_removed_method(kk, "compute_rand_two_sided_pval")(r = 51L, delta = 0.5, type = "score"), "delta = 0")
})

test_that("sparse (empty / near-empty) categories, K = 3 and K = 7: accepted stationary null fits and finite p-values", {
	skip_without_score_exports()
	check <- function(des, label) {
		for (cl in model_classes) {
			inf <- get(cl)$new(des, verbose = FALSE)
			r <- scores_of(inf)
			expect_true(!is.null(r) && NROW(r) == des$get_n() && all(is.finite(r)), info = paste(label, cl))
			pv <- verb_score(inf, r = 99L)
			expect_true(is.finite(pv) && pv > 0 && pv <= 1, info = paste(label, cl))
		}
	}
	# an empty category (levels 1, 2, 4, 5: no 3) and a category with a single unit
	d <- ord_bernoulli(17, n = 80L, effect = 0.5, K = 5L)
	y <- d$get_y(); y[y == 3] <- 4; y[which(y == 1)[-1L]] <- 2
	set.seed(17)
	d2 <- DesignFixedBernoulli$new(n = 80L, response_type = "ordinal", verbose = FALSE)
	d2$add_all_subjects_to_experiment(as.data.frame(d$get_X()))
	d2$assign_w_to_all_subjects()
	d2$add_all_subject_responses(y)
	expect_identical(sort(unique(d2$get_y())), c(1, 2, 4, 5))
	expect_identical(sum(d2$get_y() == 1), 1L)
	check(d2, "sparse")
	check(ord_bernoulli(18, n = 60L, effect = 0.5, K = 3L), "K=3")
	check(ord_bernoulli(19, n = 150L, effect = 0.5, K = 7L), "K=7")
	for (K in c(3L, 7L)) {
		dk <- ord_kk14(20 + K, n = 80L, effect = 0.5, K = K)
		r <- scores_of(InferenceOrdinalKKCondAdjCatLogitRegr$new(dk, verbose = FALSE))
		expect_true(all(is.finite(r)), info = K)
	}
})

test_that("null size by simulation (300 reps, n = 50, alpha = 0.05) is within a loose band", {
	skip_without_score_exports()
	skip_on_cran()
	size_of <- function(cl, make_des, reps = 300L, ...) {
		rej <- vapply(seq_len(reps), function(s) {
			inf <- get(cl)$new(make_des(1000L + s), verbose = FALSE, ...)
			inf$set_seed(s)
			pv <- priv_of(inf)$compute_score_rand_pval(r = 199L)
			isTRUE(pv <= 0.05)
		}, logical(1))
		mean(rej)
	}
	for (cl in c("InferenceOrdinalPropOddsRegr", "InferenceOrdinalCauchitRegr", "InferenceOrdinalAdjCatLogitRegr",
			"InferenceOrdinalContRatioRegr", "InferenceOrdinalStereotypeLogitRegr")) {
		sz <- size_of(cl, function(s) ord_bernoulli(s, n = 50L))
		expect_true(sz >= 0.01 && sz <= 0.10, info = paste(cl, sz))
	}
	sz <- size_of("InferenceOrdinalPartialProportionalOddsRegr", function(s) ord_bernoulli(s, n = 50L), nonparallel = "x1")
	expect_true(sz >= 0.01 && sz <= 0.10, info = paste("PPO nonparallel", sz))
	sz <- size_of("InferenceOrdinalKKCondAdjCatLogitRegr", function(s) ord_kk14(s, n = 50L))
	expect_true(sz >= 0.01 && sz <= 0.10, info = paste("InferenceOrdinalKKCondAdjCatLogitRegr", sz))
})

test_that("the score p-value agrees with the refit statistic's p-value on the same data", {
	skip_without_score_exports()
	skip_on_cran()
	agree <- function(cl, reps = 25L) {
		ps <- t(vapply(seq_len(reps), function(s) {
			des <- ord_bernoulli(2000L + s, n = 50L, effect = 1.2 * (s - 1) / (reps - 1))
			a <- get(cl)$new(des, verbose = FALSE); a$set_seed(s)
			b <- get(cl)$new(des, verbose = FALSE); b$set_seed(s)
			c(score = verb_score(a, r = 199L),
				refit = edi_result_strip(b$compute_pval(procedure = edi_randomization(r = 199L),
					control = edi_control(show_progress = FALSE))))
		}, numeric(2)))
		stats::cor(ps[, "score"], ps[, "refit"], use = "complete.obs")
	}
	for (cl in c("InferenceOrdinalPropOddsRegr", "InferenceOrdinalAdjCatLogitRegr"))
		expect_gt(agree(cl), 0.9, label = cl)
})
