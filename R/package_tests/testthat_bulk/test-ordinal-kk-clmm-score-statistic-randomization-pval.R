library(testthat)
library(EDI)

# v1.1.0-TODO-267 (owner 2026-11-24, DECISION-v1.1.0-TODO-267 (a)): the KK CLMM classes offer an opt-in
# randomization statistic, compute_rand_two_sided_pval(type = "score"): the score for the treatment
# coefficient at the null fit (treatment coefficient fixed at 0), T(w) = sum_i w_i r_i, one inner product per
# redraw. Checked: the analytic score equals a numeric derivative of the null log-likelihood; the p-value equals
# a hand computation on the same draws (+1 rule, both tails, one-sided); seeded reproducibility and its own
# cache entry; the default (type = NULL) is unchanged; other types, nonzero delta and non-CLMM classes refuse it.

gen <- function(seed, n = 80L, sb = 0.6, effect = 0) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(response_type = "ordinal", n = n, verbose = FALSE)
	X <- data.frame(x = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w(); m <- des$.__enclos_env__$private$m[seq_len(n)]
	u <- ifelse(m > 0, rnorm(max(c(m, 1)))[pmax(m, 1)], 0) * sb
	eta <- effect * w + 0.4 * X$x + u
	cp <- sapply(c(-1, 0, 1), function(t) plogis(t - eta)); uu <- runif(n)
	des$add_all_subject_responses(1L + rowSums(uu > cp))
	des
}

# Marginal log-likelihood of the CLMM (same 20-node Gauss-Hermite rule as the kernel) at the null fit's
# thresholds, covariate effects and sigma, with the treatment coefficient set to b_T.
link_cdf <- list(logit = plogis, probit = pnorm, cauchit = pcauchy, cloglog = function(z) -expm1(-exp(z)))
null_loglik <- function(p, b_T) {
	Fc <- link_cdf[[p$clmm_link()]]
	X <- p$clmm_X_for_rcpp(); gid <- as.integer(p$clmm_group_id())
	yl <- sort(unique(p$y)); y <- match(p$y, yl); K <- length(yl)
	a <- list(X = X, y = as.integer(y), group_id = gid, K = K, j_T = 0L, link = p$clmm_link(), estimate_only = TRUE,
		eps_g = 1e-12, fixed_idx = K, fixed_values = 0)
	f <- do.call(EDI:::fast_ordinal_clmm_cpp, a)
	alpha <- cumsum(c(f$alpha[1], exp(f$alpha[-1]))); b <- f$b; b[1] <- b_T
	J <- matrix(0, 20, 20); for (k in 1:19) { J[k, k + 1] <- J[k + 1, k] <- sqrt(k / 2) }
	es <- eigen(J, symmetric = TRUE); lw <- log(sqrt(pi) * es$vectors[1, ]^2) - 0.5 * log(pi)
	E <- outer(drop(X %*% b), sqrt(2) * exp(f$log_sigma) * es$values, "+")
	lp <- log(pmax(Fc(c(alpha, Inf)[y] - E) - Fc(c(-Inf, alpha)[y] - E), 1e-15))
	G <- sweep(rowsum(lp, gid), 2, lw, "+")
	sum(apply(G, 1, function(v) max(v) + log(sum(exp(v - max(v))))))
}

test_that("the score residuals give the derivative of the null log-likelihood in the treatment coefficient", {
	des <- gen(1)
	for (cls in c("InferenceOrdinalKKCLMM", "InferenceOrdinalKKCLMMProbit", "InferenceOrdinalKKCLMMCauchit",
			"InferenceOrdinalKKCLMMCloglog")) {
		p <- get(cls)$new(des, verbose = FALSE)$.__enclos_env__$private
		r <- p$clmm_score_residuals()
		expect_length(r, 80L)
		h <- 1e-5
		numeric_score <- (null_loglik(p, h) - null_loglik(p, -h)) / (2 * h)
		expect_equal(sum(p$w * r), numeric_score, tolerance = 1e-5, scale = 1, info = cls)
	}
})

test_that("the score p-value is the +1 randomization p-value of sum(w * r) on the same draws", {
	inf <- InferenceOrdinalKKCLMM$new(gen(2), verbose = FALSE)
	inf$set_seed(5)
	p <- inf$.__enclos_env__$private
	perms <- p$generate_permutations(199L)
	r <- p$clmm_score_residuals()
	t0 <- drop(crossprod(perms$w_mat, r)); t <- sum(p$w * r)
	tol <- EDI:::rand_tie_tolerance(t0, t)
	ge <- sum(t0 >= t - tol); le <- sum(t0 <= t + tol); B <- length(t0)
	expect_equal(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 199L, statistic = "score"))), min(1, 2 * (1 + min(ge, le)) / (1 + B)))
	expect_equal(edi_result_strip(inf$compute_pval(alternative = "greater", procedure = edi_randomization(r = 199L, statistic = "score"))), (1 + ge) / (1 + B))
	expect_equal(edi_result_strip(inf$compute_pval(alternative = "less", procedure = edi_randomization(r = 199L, statistic = "score"))), (1 + le) / (1 + B))
	# Supplied draws give the same answer as the design's own.
	expect_equal(edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 199L, statistic = "score", permutations = perms))),
		edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 199L, statistic = "score"))))
})

test_that("score p-values are seeded, cached under their own key, and leave the refit statistic unchanged", {
	des <- gen(3)
	a <- InferenceOrdinalKKCLMM$new(des, verbose = FALSE); a$set_seed(9)
	b <- InferenceOrdinalKKCLMM$new(des, verbose = FALSE); b$set_seed(9)
	p_default_before <- edi_result_strip(a$compute_pval(procedure = edi_randomization(r = 41L, statistic = "estimate"), control = edi_control(show_progress = FALSE)))
	p_score <- edi_result_strip(a$compute_pval(procedure = edi_randomization(r = 41L, statistic = "score")))
	expect_identical(edi_result_strip(a$compute_pval(procedure = edi_randomization(r = 41L, statistic = "estimate"), control = edi_control(show_progress = FALSE))), p_default_before)
	expect_identical(edi_result_strip(b$compute_pval(procedure = edi_randomization(r = 41L, statistic = "score"))), p_score)
	keys <- names(a$.__enclos_env__$private$cached_values$resampling_distribution_cache$rand %||% list())
	if (length(keys)) expect_true(any(startsWith(keys, "type=score|")) && any(!startsWith(keys, "type=score|")))
	fresh <- InferenceOrdinalKKCLMM$new(des, verbose = FALSE); fresh$set_seed(9)
	expect_identical(edi_result_strip(fresh$compute_pval(procedure = edi_randomization(r = 41L, statistic = "estimate"), control = edi_control(show_progress = FALSE))), p_default_before)
})

test_that("every KK CLMM link offers type = 'score'; other types, delta != 0 and other classes refuse it", {
	des <- gen(4)
	for (cls in c("InferenceOrdinalKKCLMM", "InferenceOrdinalKKCLMMProbit", "InferenceOrdinalKKCLMMCauchit",
			"InferenceOrdinalKKCLMMCloglog")) {
		inf <- get(cls)$new(des, verbose = FALSE); inf$set_seed(1)
		pv <- inf$compute_pval(procedure = edi_randomization(r = 99L, statistic = "score"))
		expect_true(is.finite(pv) && pv > 0 && pv <= 1, info = cls)
	}
	inf <- InferenceOrdinalKKCLMM$new(des, verbose = FALSE)
	expect_error(inf$compute_pval(delta = 0.5, procedure = edi_randomization(statistic = "score")), "delta = 0")
	# DECISION-v1.1.0-TODO-267b (d): the refit statistic also refuses delta != 0 (the level shift would
	# test a different hypothesis than "log-odds coefficient = delta").
	expect_error(inf$compute_pval(delta = 0.5, procedure = edi_randomization(r = 99L, statistic = "estimate")), "only delta = 0")
	# v1.1.0-TODO-299 Phase 4 item R2 (DECISION-v1.1.0-TODO-299t (c)): no `shift` argument to combine with the score
	# statistic any more (1.0.x refused transform_responses with type = "score"); the shift is the estimand's.
	expect_error(edi_randomization(statistic = "score", shift = "multiplicative"))
	expect_error(inf$compute_pval(procedure = edi_randomization(type = "Zhang")))
	# v1.1.0-TODO-300 plan TODO-6: the ordinal model classes offer the score now; a rank class refuses it (-300d).
	other <- InferenceOrdinalRidit$new(des, verbose = FALSE)
	expect_error(other$compute_pval(procedure = edi_randomization(statistic = "score")))
})
