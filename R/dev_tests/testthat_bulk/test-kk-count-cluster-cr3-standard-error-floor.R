library(testthat)
library(EDI)

# v1.2.0-TODO-269 step 1a (DECISION-v1.2.0-TODO-269a / -269b): InferenceCountKKGLMM, InferenceCountKKHurdlePoissonOneLik
# and InferenceCountKKCondPoissonOneLik floor their Wald SE at the CR3-type pair-clustered SE: the one-step
# delete-one-unit jackknife built from per-unit scores and Hessian blocks at the MLE (kk_cluster_sandwich.cpp), one
# unit per KK pair and per reservoir subject, with log_sigma held fixed when an information matrix is not positive
# definite. It replaced the refitted delete-one-unit jackknife. Checked here: the per-unit scores / Hessians against
# numerical derivatives of a reference R likelihood, the SE against a reference R implementation of the one-step
# formula, the floor, the absence of refits and of the jackknife, and the sigma-fixed fallback.

Z <- function(x) get(x, envir = asNamespace("EDI"))

cr3_kk_design <- function(seed, n = 60L, sd_u = 0.4) {
	set.seed(seed)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "count", verbose = FALSE)
	u <- rnorm(n, 0, sd_u)
	for (i in seq_len(n)) {
		w_i <- des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		des$add_one_subject_response(i, rpois(1L, exp(0.5 + 0.3 * w_i + 0.2 * X$x1[i] + u[i])))
	}
	des
}

# Reference CR3: theta_(-g) - theta_hat = (H - H_g)^{-1} s_g, variance (G - 1) / G * sum (d_g - mean d)^2.
ref_cr3_se <- function(S, H_list, j, free = seq_len(ncol(S))) {
	G <- nrow(S)
	Hs <- lapply(H_list, function(h) h[free, free, drop = FALSE])
	H <- Reduce(`+`, Hs)
	jf <- match(j, free)
	d <- vapply(seq_len(G), function(g) solve(H - Hs[[g]], S[g, free])[jf], 0)
	sqrt((G - 1) / G * sum((d - mean(d))^2))
}
unflatten_H <- function(Hflat, q) lapply(seq_len(nrow(Hflat)), function(g) matrix(Hflat[g, ], q, q))

# Reference per-group log-likelihood of the Poisson random-intercept GLMM by adaptive Gauss-Hermite quadrature
# (DECISION-v1.1.0-TODO-324a: family 0 uses the adaptive rule of fast_poisson_glmm.cpp; the reference is
# pw_poisson_adaptive_neg_loglik() in helper-poisson-weibull-adaptive-quadrature-reference.R).
gh_rule <- function(k) k
ref_group_ll <- function(par, Xg, yg, rule) -pw_poisson_adaptive_neg_loglik(Xg, yg, rep(1L, length(yg)), par, rule)
num_grad <- function(f, x, h = 1e-5) vapply(seq_along(x), function(i) { e <- replace(numeric(length(x)), i, h); (f(x + e) - f(x - e)) / (2 * h) }, 0)
num_hess <- function(f, x, h = 1e-4) {
	q <- length(x)
	sapply(seq_len(q), function(i) { e <- replace(numeric(q), i, h); (num_grad(f, x + e) - num_grad(f, x - e)) / (2 * h) })
}

test_that("per-unit GLMM scores and Hessians match numerical derivatives of the reference quadrature likelihood", {
	set.seed(11)
	n_g <- 12L
	gid <- rep(seq_len(n_g), each = 2L)
	X <- cbind(1, rep(0:1, n_g), rnorm(2L * n_g))
	y <- rpois(2L * n_g, exp(0.4 + 0.3 * X[, 2] + 0.2 * X[, 3] + rnorm(n_g, 0, 0.5)[gid]))
	par <- c(0.35, 0.25, 0.15, log(0.45))
	cs <- Z("kk_glmm_cluster_scores_cpp")(X, as.numeric(y), gid, gid, par, 20L, 0L, n_g, matrix(0, 0, 3), numeric(0), integer(0))
	rule <- gh_rule(20L)
	Hs <- unflatten_H(cs$H, 4L)
	for (g in c(1L, 5L, 12L)) {
		rows <- which(gid == g)
		f <- function(pp) ref_group_ll(pp, X[rows, , drop = FALSE], y[rows], rule)
		expect_equal(cs$ll[g], f(par), tolerance = 1e-10)
		expect_equal(as.numeric(cs$S[g, ]), num_grad(f, par), tolerance = 1e-6)
		expect_equal(Hs[[g]], num_hess(f, par), tolerance = 1e-4)
	}
	# the unit sums are the existing total score / Hessian (log_sigma inside the barrier, so no barrier term)
	expect_equal(colSums(cs$S), as.numeric(Z("get_poisson_glmm_score_cpp")(X, as.numeric(y), gid, par, 20L)), tolerance = 1e-10)
	# both are central differences of the same exact scores (step 6e-6 max(1, |par_j|))
	expect_equal(Reduce(`+`, Hs), unname(as.matrix(Z("get_poisson_glmm_hessian_cpp")(X, as.numeric(y), gid, par, 20L))), tolerance = 1e-8)
})

test_that("the Count KK GLMM CR3 SE equals the reference one-step pair-deletion formula at the fitted MLE", {
	inf <- InferenceCountKKGLMM$new(cr3_kk_design(3L), verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	se <- priv$get_standard_error()
	ctx <- priv$cached_values$likelihood_test_context
	fit <- priv$cached_mod
	par <- as.numeric(c(fit$b, fit$log_sigma))
	gid <- as.integer(ctx$group_id)
	cs <- Z("kk_glmm_cluster_scores_cpp")(ctx$X, ctx$y, gid, gid, par, 40L, 0L, length(unique(gid)),
		matrix(0, 0, ncol(ctx$X)), numeric(0), integer(0))
	cr3 <- priv$cached_values$cluster_cr3
	expect_false(is.null(cr3))
	free <- if (isTRUE(cr3$sigma_fixed)) seq_len(length(par) - 1L) else seq_along(par)
	expect_equal(cr3$se, ref_cr3_se(cs$S, unflatten_H(cs$H, length(par)), ctx$j_treat, free), tolerance = 1e-8)
	expect_equal(se, max(sqrt(fit$ssq_b_T), cr3$se), tolerance = 1e-12)
})

test_that("the KK conditional-Poisson CR3 SE equals a closed-form reference (pairs = binomial logit, reservoir = Poisson)", {
	inf <- InferenceCountKKCondPoissonOneLik$new(cr3_kk_design(4L), verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	priv$get_standard_error()
	ctx <- priv$cached_values$likelihood_test_context
	expect_null(ctx$fallback)
	b <- as.numeric(priv$cached_mod$params %||% priv$cached_mod$b)
	Zp <- cbind(0, 1, ctx$X_diff_v); Zr <- cbind(1, ctx$w_r, ctx$X_r)
	pr <- plogis(drop(Zp %*% b)); mu <- exp(drop(Zr %*% b))
	S <- rbind(Zp * (ctx$yT_v - ctx$n_k_v * pr), Zr * (ctx$y_r - mu))
	H <- c(lapply(seq_len(nrow(Zp)), function(i) -ctx$n_k_v[i] * pr[i] * (1 - pr[i]) * tcrossprod(Zp[i, ])),
		lapply(seq_len(nrow(Zr)), function(i) -mu[i] * tcrossprod(Zr[i, ])))
	K <- priv$cached_values$KKstats
	n_zero <- K$m + K$nRT + K$nRC - nrow(S)                     # pairs with n_k = 0: units with no likelihood rows
	S <- rbind(S, matrix(0, n_zero, ncol(S))); H <- c(H, rep(list(matrix(0, ncol(S), ncol(S))), n_zero))
	expect_equal(priv$cached_values$cluster_cr3$se, ref_cr3_se(S, H, 2L), tolerance = 1e-8)
	expect_equal(priv$cached_values$cluster_cr3$n_units, K$m + K$nRT + K$nRC)
})

test_that("the KK hurdle-Poisson per-unit terms sum to the class's combined score / Hessian, and its CR3 SE is the reference", {
	inf <- InferenceCountKKHurdlePoissonOneLik$new(cr3_kk_design(5L), verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	priv$get_standard_error()
	dat <- priv$cached_values$likelihood_test_context
	par <- as.numeric(priv$cached_mod$params)
	pos <- dat$y_matched > 0
	n_res <- length(dat$reservoir_idx)
	cs <- Z("kk_glmm_cluster_scores_cpp")(dat$X_matched[pos, , drop = FALSE], dat$y_matched[pos], dat$group_id[pos],
		dat$group_id[pos], par, 40L, 1L, length(unique(dat$group_id)) + n_res, dat$X_reservoir, dat$y_reservoir, -seq_len(n_res))
	Hs <- unflatten_H(cs$H, length(par))
	expect_equal(colSums(cs$S), as.numeric(priv$combined_hurdle_score(par, dat)), tolerance = 1e-8)
	expect_equal(Reduce(`+`, Hs), unname(priv$combined_hurdle_hessian(par, dat)), tolerance = 1e-8)
	cr3 <- priv$cached_values$cluster_cr3
	free <- if (isTRUE(cr3$sigma_fixed)) seq_len(length(par) - 1L) else seq_along(par)
	expect_equal(cr3$se, ref_cr3_se(cs$S, Hs, dat$j_treat, free), tolerance = 1e-8)
})

test_that("the Wald SE is the larger of the model SE and the CR3 SE, and the source is recorded", {
	for (cls in c("InferenceCountKKGLMM", "InferenceCountKKHurdlePoissonOneLik", "InferenceCountKKCondPoissonOneLik")) {
		for (seed in 1:3) {
			inf <- get(cls)$new(cr3_kk_design(seed), verbose = FALSE)
			priv <- inf$.__enclos_env__$private
			se <- priv$get_standard_error()
			cv <- priv$cached_values
			se_model <- cv$s_beta_hat_T_model %||% se
			cr3 <- cv$cluster_cr3$se
			expect_true(is.finite(cr3), info = paste(cls, seed))
			expect_gte(se, se_model * (1 - 1e-12))
			expect_equal(se, max(se_model, cr3), tolerance = 1e-12, info = paste(cls, seed))
			if (cr3 > se_model) expect_identical(cv$s_beta_hat_T_source, "cluster_cr3")
		}
	}
})

test_that("compute_estimate() and the Wald SE run no refits and never call the jackknife", {
	n_glmm <- 0L; n_cpois <- 0L
	orig_glmm <- Z("fast_poisson_glmm_cpp"); orig_cpois <- Z("fast_cpoisson_combined_with_var_cpp")
	local_mocked_bindings(
		fast_poisson_glmm_cpp = function(...) { n_glmm <<- n_glmm + 1L; orig_glmm(...) },
		fast_cpoisson_combined_with_var_cpp = function(...) { n_cpois <<- n_cpois + 1L; orig_cpois(...) },
		.package = "EDI")
	des <- cr3_kk_design(6L)
	for (cls in c("InferenceCountKKGLMM", "InferenceCountKKHurdlePoissonOneLik", "InferenceCountKKCondPoissonOneLik")) {
		inf <- get(cls)$new(des, verbose = FALSE)
		priv <- inf$.__enclos_env__$private
		jack_calls <- 0L
		jk <- priv$compute_jackknife_summary
		unlockBinding("compute_jackknife_summary", priv)
		priv$compute_jackknife_summary <- function(...) { jack_calls <<- jack_calls + 1L; jk(...) }
		inf$compute_estimate()
		se <- priv$get_standard_error()
		expect_true(is.finite(se))
		expect_identical(jack_calls, 0L, info = cls)
		expect_null(priv$cached_values$jackknife_summary)
		expect_identical(priv$cached_values$s_beta_hat_T_source %||% "model" %in% c("model", "cluster_cr3"), TRUE)
	}
	expect_identical(n_glmm, 1L)     # one full fit; the old jackknife added one refit per unit (~30 here)
	expect_identical(n_cpois, 1L)
})

test_that("the sigma-fixed fallback fires when the information is not positive definite with log_sigma at the barrier", {
	# Overdispersed pair totals with log_sigma pinned at the soft barrier (-5): the log-likelihood is convex in
	# log_sigma there, so the full information is not positive definite and log_sigma must be held fixed.
	set.seed(21)
	n_g <- 20L
	gid <- rep(seq_len(n_g), each = 2L)
	X <- cbind(1, rep(0:1, n_g))
	y <- as.numeric(rpois(2L * n_g, exp(0.5 + 0.2 * X[, 2] + rnorm(n_g, 0, 1.2)[gid])))
	b <- unname(coef(glm(y ~ X[, 2], family = poisson)))
	par <- c(b, -5)
	cs <- Z("kk_glmm_cluster_scores_cpp")(X, y, gid, gid, par, 60L, 0L, n_g, matrix(0, 0, 2), numeric(0), integer(0))
	Hs <- unflatten_H(cs$H, 3L)
	expect_lt(min(eigen(-Reduce(`+`, Hs), symmetric = TRUE, only.values = TRUE)$values), 0)
	r <- Z("kk_glmm_cluster_cr3_se_cpp")(X, y, gid, gid, par, 2L, 60L, 0L, n_g, matrix(0, 0, 2), numeric(0), integer(0), 5L)
	expect_true(r$sigma_fixed)
	expect_equal(r$se, ref_cr3_se(cs$S, Hs, 2L, free = 1:2), tolerance = 1e-8)
	# fewer units than EDI_JACKKNIFE_MIN_DELETION_UNITS: no SE
	keep <- gid <= 4L
	r4 <- Z("kk_glmm_cluster_cr3_se_cpp")(X[keep, ], y[keep], gid[keep], gid[keep], par, 2L, 60L, 0L, 4L,
		matrix(0, 0, 2), numeric(0), integer(0), 5L)
	expect_true(is.na(r4$se))
})

test_that("a class without a usable CR3 context keeps the jackknife floor (glmmTMB fallback path)", {
	f <- Z(".inflate_kk_onelik_standard_error_with_jackknife")
	e <- new.env()
	e$active_resampling_operation <- NULL
	e$cached_values <- list(beta_hat_T = 1, s_beta_hat_T = 0.2, likelihood_test_context = NULL)
	e$cached_mod <- structure(list(), class = "glmmTMB")
	e$compute_jackknife_summary <- function(unit) list(std_error = 0.5)
	f(e, structure(list(), class = c("InferenceCountKKGLMM", "R6")))
	expect_equal(e$cached_values$s_beta_hat_T, 0.5)
	expect_identical(e$cached_values$s_beta_hat_T_source, "jackknife")
})

# DECISION-v1.1.0-TODO-294ak (owner 2026-12-24): the default of edi_wald() on a KK design is this SE with the normal
# reference for InferenceCountKKGLMM, and CR1 with t(G - 1) for the other two classes. CR0 / CR1 stay available per call.
test_that("InferenceCountKKGLMM defaults to its own SE with a normal reference; the other two classes default to CR1", {
	val <- function(x) suppressWarnings(as.numeric(x))
	des <- cr3_kk_design(1L, sd_u = 2)
	defaults <- c(InferenceCountKKGLMM = "class_default", InferenceCountKKCondPoissonOneLik = "CR1", InferenceCountKKHurdlePoissonOneLik = "CR1")
	for (cls in names(defaults)) {
		inf <- get(cls)$new(des, verbose = FALSE)
		named <- edi_wald(se = defaults[[cls]])
		expect_equal(val(inf$compute_se()), val(inf$compute_se(procedure = named)), tolerance = 1e-12, info = cls)
		expect_equal(val(inf$compute_ci()), val(inf$compute_ci(procedure = named)), tolerance = 1e-12, info = cls)
		expect_equal(val(inf$compute_pval()), val(inf$compute_pval(procedure = named)), tolerance = 1e-12, info = cls)
	}
	inf <- InferenceCountKKGLMM$new(des, verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	est <- val(inf$compute_estimate())
	se <- val(inf$compute_se())
	expect_equal(se, max(sqrt(priv$cached_mod$ssq_b_T), priv$cached_values$cluster_cr3$se), tolerance = 1e-12)
	expect_equal(val(inf$compute_ci()), est + c(-1, 1) * qnorm(0.975) * se, tolerance = 1e-10)
	expect_equal(val(inf$compute_pval()), 2 * pnorm(-abs(est / se)), tolerance = 1e-10)
	G <- length(unique(priv$cached_values$likelihood_test_context$group_id))
	cr1 <- val(inf$compute_se(procedure = edi_wald(se = "CR1")))
	expect_false(isTRUE(all.equal(cr1, se, tolerance = 1e-3)))
	expect_equal(val(inf$compute_ci(procedure = edi_wald(se = "CR1"))), est + c(-1, 1) * qt(0.975, G - 1) * cr1, tolerance = 1e-8)
	expect_true(is.finite(val(inf$compute_se(procedure = edi_wald(se = "CR0")))))
})

test_that("a studentized bootstrap of InferenceCountKKGLMM uses the larger-of-two SE in the replicates too", {
	set.seed(1L)
	n <- 60L
	x <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des <- DesignFixedBinaryMatch$new(n = n, response_type = "count", verbose = FALSE)
	des$add_all_subjects_to_experiment(x)
	des$assign_w_to_all_subjects()
	g <- as.integer(factor(des$get_matching_cluster_ids()))
	des$add_all_subject_responses(rpois(n, exp(0.45 + 0.4 * x$x1 + rnorm(max(g), sd = 2)[g])))
	inf <- InferenceCountKKGLMM$new(des, verbose = FALSE)
	inf$num_cores <- 1L
	seen <- NULL
	floor0 <- Z(".inflate_kk_onelik_standard_error_with_jackknife")
	local_mocked_bindings(.inflate_kk_onelik_standard_error_with_jackknife = function(private_env, self_obj, in_resampling = FALSE) {
		out <- floor0(private_env, self_obj, in_resampling)
		if (in_resampling) seen <<- rbind(seen, c(sqrt(private_env$cached_mod$ssq_b_T), private_env$cached_values$cluster_cr3$se,
			private_env$cached_values$s_beta_hat_T))
		out
	}, .package = "EDI")
	ci <- suppressWarnings(as.numeric(inf$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 41, seed = 1))))
	expect_true(all(is.finite(ci)))
	expect_gt(nrow(seen), 35L)
	expect_equal(seen[, 3L], pmax(seen[, 1L], seen[, 2L]), tolerance = 1e-12)
	expect_true(any(seen[, 2L] > seen[, 1L]))
})
