library(testthat)
library(EDI)

# DECISION-v1.0.7-TODO-244b: InferenceOrdinalKKGLMM integrates the pair random intercept on 60 Gauss-Hermite nodes in every
# fit, as InferenceOrdinalKKCLMM. The 20-node likelihood has false optima at a large random-effect SD. References: the
# marginal likelihood by direct (trapezoid) integration, and the KK CLMM class.

ordinal_pair_design <- function(seed, n, sd, effect) {
	set.seed(seed)
	x <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", seed = seed, verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(x[i, , drop = FALSE])
	g <- as.integer(factor(des$get_matching_cluster_ids()))
	w <- as.numeric(des$get_w())
	if (any(w < 0)) w <- (w + 1) / 2
	eta <- 0.4 * x$x1 - 0.3 * x$x2 + rnorm(max(g), sd = sd)[g] + effect * w
	des$add_all_subject_responses(findInterval(eta + rlogis(n), c(-0.65, 0.7)) + 1L)
	des
}

# -log L of the cumulative-logit random-intercept model at par = (alpha_1, log threshold differences, beta, log sigma)
direct_neg_loglik <- function(par, X, y, group, K) {
	alpha <- c(-Inf, cumsum(c(par[1L], exp(par[seq_len(K - 2L) + 1L]))), Inf)
	sigma <- exp(par[length(par)])
	eta <- drop(X %*% par[K:(length(par) - 1L)])
	step <- min(0.02, sigma / 50)
	b <- seq(-9 * sigma, 9 * sigma, by = step)
	-sum(vapply(split(seq_along(y), group), function(rows) {
		L <- dnorm(b, 0, sigma) * step
		for (i in rows) L <- L * (plogis(alpha[y[i] + 1L] - eta[i] - b) - plogis(alpha[y[i]] - eta[i] - b))
		log(sum(L))
	}, 0))
}

test_that("every kernel call of the class uses 60 nodes", {
	nodes <- list(fit = integer(), sandwich = integer(), score = integer())
	fit0 <- EDI:::fast_ordinal_glmm_cpp
	sand0 <- EDI:::ordinal_glmm_cluster_sandwich_parts_cpp
	score0 <- EDI:::kk_glmm_null_unit_scores_cpp
	node_count <- function(a, default) as.integer(if (is.null(a$n_gh)) default else a$n_gh)
	local_mocked_bindings(
		fast_ordinal_glmm_cpp = function(...) { a <- list(...); nodes$fit <<- c(nodes$fit, node_count(a, 20L)); fit0(...) },
		ordinal_glmm_cluster_sandwich_parts_cpp = function(X, y, group_id, params, K, n_gh = 20L, max_abs_log_sigma = 8.0) {
			nodes$sandwich <<- c(nodes$sandwich, as.integer(n_gh)); sand0(X, y, group_id, params, K, n_gh, max_abs_log_sigma) },
		kk_glmm_null_unit_scores_cpp = function(...) { a <- list(...); nodes$score <<- c(nodes$score, node_count(a, 20L)); score0(...) },
		.package = "EDI")
	# a fixed matched design: the bootstraps refuse sequential ones
	set.seed(11L)
	n <- 40L
	x <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des <- DesignFixedBinaryMatch$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(x)
	des$assign_w_to_all_subjects()
	g <- as.integer(factor(des$get_matching_cluster_ids()))
	des$add_all_subject_responses(findInterval(0.4 * x$x1 + rnorm(max(g))[g] + rlogis(n), c(-0.65, 0.7)) + 1L)
	new_inf <- function() {
		inf <- InferenceOrdinalKKGLMM$new(des, verbose = FALSE)
		inf$num_cores <- 1L
		inf
	}
	runs <- list(
		wald = function(i) i$compute_ci(),
		lik_ratio = function(i) i$compute_pval(procedure = edi_asymp(test = "lik_ratio")),
		score_robust = function(i) i$compute_pval(procedure = edi_asymp(test = "score", variance = "robust")),
		randomization = function(i) i$compute_pval(procedure = edi_randomization(statistic = "estimate", r = 9)),
		rand_score = function(i) i$compute_pval(procedure = edi_randomization(statistic = "score", r = 9)),
		bootstrap = function(i) i$compute_pval(procedure = edi_bootstrap(B = 9)),
		bayesian = function(i) i$compute_pval(procedure = edi_bootstrap(weights = "bayesian", B = 9)),
		rand_bootstrap = function(i) i$compute_pval(procedure = edi_rand_bootstrap(B = 9)),
		jackknife = function(i) i$compute_se(procedure = edi_jackknife()),
		param_bootstrap = function(i) i$compute_pval(procedure = edi_param_bootstrap(B = 5))
	)
	for (nm in names(runs)) {
		nodes <- list(fit = integer(), sandwich = integer(), score = integer())
		suppressWarnings(tryCatch(runs[[nm]](new_inf()), error = function(e) fail(paste(nm, conditionMessage(e)))))
		used <- unlist(nodes, use.names = FALSE)
		expect_gt(length(used), 0L, label = nm)
		expect_identical(unique(used), 60L, info = nm)
		if (nm %in% c("bootstrap", "bayesian", "rand_bootstrap", "jackknife", "randomization")) expect_gt(length(nodes$fit), 5L, label = nm)
	}
})

test_that("the fitted likelihood equals direct integration, and the fit equals the KK CLMM class", {
	for (sd in c(0.7, 2, 4)) {
		des <- ordinal_pair_design(500L + 10 * sd, 80L, sd, 0.8)
		glmm <- InferenceOrdinalKKGLMM$new(des, verbose = FALSE)
		clmm <- InferenceOrdinalKKCLMM$new(des, verbose = FALSE)
		est <- as.numeric(glmm$compute_estimate())
		expect_equal(est, as.numeric(clmm$compute_estimate()), tolerance = 1e-4, info = sd)
		for (se in c("class_default", "CR1")) expect_equal(as.numeric(glmm$compute_se(procedure = edi_wald(se = se))),
			as.numeric(clmm$compute_se(procedure = edi_wald(se = se))), tolerance = 1e-3, info = paste(sd, se))
		p <- glmm$.__enclos_env__$private
		ctx <- p$cached_values$likelihood_test_context
		expect_identical(ctx$n_gh, 60L)
		expect_equal(as.numeric(p$cached_mod$neg_loglik), direct_neg_loglik(ctx$start, ctx$X, ctx$y, ctx$group_id, ctx$K),
			tolerance = 1e-5, info = sd)
	}
})

test_that("deleting one pair no longer sends the refit to a false optimum", {
	# With 20 nodes one of these refits stopped at beta = -167, sigma = 1192, and the jackknife SE was 160.7.
	des <- ordinal_pair_design(244000651L, 50L, 0.7, 0)
	glmm <- InferenceOrdinalKKGLMM$new(des, model_formula = ~., verbose = FALSE)
	glmm$num_cores <- 1L
	est <- as.numeric(glmm$compute_estimate())
	p <- glmm$.__enclos_env__$private
	jack <- suppressWarnings(p$compute_jackknife_summary(unit = "auto"))
	draws <- as.numeric(jack$distribution)
	expect_true(all(is.finite(draws)))
	expect_lt(max(abs(draws - est)), 2)
	# reference: ordinal::clmm (25 adaptive nodes) refitted without each pair or reservoir subject
	skip_if_not_installed("ordinal")
	ctx <- p$cached_values$likelihood_test_context
	ref <- vapply(unique(ctx$group_id), function(u) {
		keep <- ctx$group_id != u
		d <- data.frame(y = factor(ctx$y[keep], ordered = TRUE), g = factor(ctx$group_id[keep]))
		d$X <- ctx$X[keep, , drop = FALSE]
		unname(suppressWarnings(ordinal::clmm(y ~ X + (1 | g), data = d, nAGQ = 25, Hess = FALSE))$beta[1L])
	}, 0)
	expect_equal(jack$std_error, sqrt((length(ref) - 1) / length(ref) * sum((ref - mean(ref))^2)), tolerance = 1e-2)
})
