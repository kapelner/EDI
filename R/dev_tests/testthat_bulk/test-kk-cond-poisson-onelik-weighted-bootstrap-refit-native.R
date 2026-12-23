library(testthat)
library(EDI)

# InferenceCountKKCondPoissonOneLik Bayesian-bootstrap refit: the weighted combined conditional-Poisson
# likelihood is now minimised natively (fast_cpoisson_combined_with_var_cpp(weights = ...), EDI's shared
# optimizer) instead of stats::optim(BFGS) over R-level likelihood and score closures (owner request
# 2026-12-15; inference_optimizer_audit.md finding 6). Golden checks:
#   - the native weighted fit matches optim(BFGS, tight reltol) on a verbatim copy of the old R objective,
#     and its weighted log-likelihood is at least optim's;
#   - integer weights equal replicating the pair / reservoir records;
#   - weights = NULL is exactly the unweighted fit;
#   - a failed native refit is NA with a nonestimable reason, never another engine.

# Verbatim copies of the removed private$weighted_cpoisson_neg_loglik / weighted_cpoisson_score.
old_weighted_cpoisson_neg_loglik <- function(params, dat){
	p = ncol(dat$X_diff_v)
	beta_0 = params[1]
	beta_T = params[2]
	beta_x = if (p > 0L) params[seq.int(3L, p + 2L)] else numeric(0)
	ll = 0
	if (length(dat$pair_weights) > 0L) {
		eta_p = beta_T + if (p > 0L) as.numeric(dat$X_diff_v %*% beta_x) else 0
		ll = ll + sum(dat$pair_weights * (dat$yT_v * eta_p - dat$n_k_v * ifelse(eta_p > 0, eta_p + log1p(exp(-eta_p)), log1p(exp(eta_p)))))
	}
	if (length(dat$reservoir_weights) > 0L) {
		eta_r = beta_0 + beta_T * dat$w_r + if (p > 0L) as.numeric(dat$X_r %*% beta_x) else 0
		ll = ll + sum(dat$reservoir_weights * (dat$y_r * eta_r - exp(pmin(eta_r, 20)) - lgamma(dat$y_r + 1)))
	}
	-as.numeric(ll)
}
old_weighted_cpoisson_score <- function(params, dat){
	p = ncol(dat$X_diff_v)
	score = numeric(p + 2L)
	beta_0 = params[1]
	beta_T = params[2]
	beta_x = if (p > 0L) params[seq.int(3L, p + 2L)] else numeric(0)
	if (length(dat$pair_weights) > 0L) {
		eta_p = beta_T + if (p > 0L) as.numeric(dat$X_diff_v %*% beta_x) else 0
		prob = plogis(eta_p)
		resid = dat$pair_weights * (dat$yT_v - dat$n_k_v * prob)
		score[2] = score[2] + sum(resid)
		if (p > 0L) score[seq.int(3L, p + 2L)] = score[seq.int(3L, p + 2L)] + as.numeric(crossprod(dat$X_diff_v, resid))
	}
	if (length(dat$reservoir_weights) > 0L) {
		eta_r = beta_0 + beta_T * dat$w_r + if (p > 0L) as.numeric(dat$X_r %*% beta_x) else 0
		mu_r = exp(pmin(eta_r, 20))
		resid = dat$reservoir_weights * (dat$y_r - mu_r)
		score[1] = score[1] + sum(resid)
		score[2] = score[2] + sum(resid * dat$w_r)
		if (p > 0L) score[seq.int(3L, p + 2L)] = score[seq.int(3L, p + 2L)] + as.numeric(crossprod(dat$X_r, resid))
	}
	score
}

cpw_fx <- function(seed = 5L, np = 25L, ns = 16L) {
	set.seed(seed)
	n <- 2L * np + ns
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "count", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n)); for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	m <- c(rep(seq_len(np), each = 2L), rep(0L, ns)); des$.__enclos_env__$private$m <- m
	w <- des$get_w(); g <- c(rep(seq_len(np), each = 2L), np + seq_len(ns)); u <- rnorm(max(g), 0, 0.4)
	y <- rpois(n, exp(0.4 + 0.3 * w + 0.2 * X$x1 + u[g])); des$add_all_subject_responses(y)
	inf <- InferenceCountKKCondPoissonOneLik$new(des, verbose = FALSE)
	p <- inf$.__enclos_env__$private
	Xf <- p$build_model_matrix()
	list(inf = inf, p = p, dat = p$build_combined_cpoisson_data(Xf, 2L), n = n)
}

cpw_native <- function(dat, weights = NULL, ...) {
	EDI:::fast_cpoisson_combined_with_var_cpp(dat$yT_v, dat$n_k_v, as.matrix(dat$X_diff_v), dat$y_r, dat$w_r,
		as.matrix(dat$X_r), weights = weights, ...)
}

# Skip on the native routine, not the R wrapper: the compiled kernel must accept and honour `weights`
# (a stale EDI.so with a regenerated wrapper errors on the extra argument; one that ignored it would
# return the unweighted fit).
skip_without_native_weighted_cpoisson <- function(dat) {
	ok <- tryCatch({
		n_rec <- length(dat$yT_v) + length(dat$y_r)
		a <- cpw_native(dat, estimate_only = TRUE)
		b <- cpw_native(dat, weights = c(rep(3, length(dat$yT_v)), rep(1, length(dat$y_r))), estimate_only = TRUE)
		n_rec > 0L && isTRUE(b$converged) && !isTRUE(all.equal(a$b, b$b))
	}, error = function(e) FALSE)
	if (!ok) skip("native weighted fast_cpoisson_combined_with_var_cpp not available in this EDI build")
}

old_optim_fit <- function(dat, pair_weights, reservoir_weights, start) {
	dat$pair_weights <- pair_weights; dat$reservoir_weights <- reservoir_weights
	stats::optim(start, function(b) old_weighted_cpoisson_neg_loglik(b, dat),
		gr = function(b) -old_weighted_cpoisson_score(b, dat),
		method = "BFGS", control = list(maxit = 5000, reltol = 1e-15))
}

test_that("native weighted refit matches optim(BFGS) on the old R objective and reaches at least its log-likelihood", {
	f <- cpw_fx(); d <- f$dat
	skip_without_native_weighted_cpoisson(d)
	npar <- ncol(d$X_diff_v) + 2L
	for (s in 1:6) {
		set.seed(100 + s)
		pw <- rexp(length(d$yT_v)); rw <- rexp(length(d$y_r))
		mx <- max(pw, rw); pw <- pw / mx; rw <- rw / mx
		nat <- cpw_native(d, weights = c(pw, rw), maxit = 300L)
		expect_true(isTRUE(nat$converged))
		opt <- old_optim_fit(d, pw, rw, rep(0, npar))
		dd <- d; dd$pair_weights <- pw; dd$reservoir_weights <- rw
		nll_nat <- old_weighted_cpoisson_neg_loglik(nat$b, dd)
		# The native neg log-likelihood is the old objective (no eta > 20 here, so the old cap is inactive).
		expect_equal(nat$neg_loglik, nll_nat, tolerance = 1e-10)
		expect_lte(nll_nat, opt$value + 1e-10)
		if (opt$convergence == 0L) expect_equal(as.numeric(nat$b), opt$par, tolerance = 1e-6)
		# Weighted score is ~0 at the native optimum.
		expect_lt(max(abs(old_weighted_cpoisson_score(nat$b, dd))), 1e-6)
	}
})

test_that("the class's bootstrap refit returns the native weighted estimate", {
	f <- cpw_fx(); d <- f$dat
	skip_without_native_weighted_cpoisson(d)
	set.seed(7); rw_rows <- rexp(f$n)
	est <- f$p$compute_weighted_combined_estimate(rw_rows)
	rwn <- rw_rows / max(rw_rows)
	pw <- vapply(d$pair_rows, function(r) mean(rwn[r]), numeric(1)); rw <- rwn[d$reservoir_idx]
	opt <- old_optim_fit(d, pw, rw, rep(0, ncol(d$X_diff_v) + 2L))
	expect_equal(est, opt$par[2], tolerance = 1e-6)
	expect_false(isTRUE(f$p$cached_values$nonestimable))
})

test_that("integer weights equal replicating the pair and reservoir records", {
	f <- cpw_fx(); d <- f$dat
	skip_without_native_weighted_cpoisson(d)
	set.seed(11)
	pk <- sample(0:3, length(d$yT_v), replace = TRUE); rk <- sample(0:3, length(d$y_r), replace = TRUE)
	pk[1] <- 1L; rk[1] <- 1L; rk[which(d$w_r != d$w_r[1])[1]] <- 1L   # both reservoir arms kept
	ip <- rep(seq_along(pk), pk); ir <- rep(seq_along(rk), rk)
	rep_dat <- list(yT_v = d$yT_v[ip], n_k_v = d$n_k_v[ip], X_diff_v = d$X_diff_v[ip, , drop = FALSE],
		y_r = d$y_r[ir], w_r = d$w_r[ir], X_r = d$X_r[ir, , drop = FALSE])
	wt <- cpw_native(d, weights = as.numeric(c(pk, rk)))
	rp <- cpw_native(rep_dat)
	expect_true(isTRUE(wt$converged)); expect_true(isTRUE(rp$converged))
	expect_equal(as.numeric(wt$b), as.numeric(rp$b), tolerance = 1e-8)
	expect_equal(wt$neg_loglik, rp$neg_loglik, tolerance = 1e-8)
	expect_equal(wt$ssq_b_j, rp$ssq_b_j, tolerance = 1e-6)
})

test_that("weights = NULL is exactly the unweighted fit; unit weights give the same optimum", {
	f <- cpw_fx(); d <- f$dat
	skip_without_native_weighted_cpoisson(d)
	a <- EDI:::fast_cpoisson_combined_with_var_cpp(d$yT_v, d$n_k_v, d$X_diff_v, d$y_r, d$w_r, d$X_r)
	b <- cpw_native(d, weights = NULL)
	expect_identical(a, b)
	u <- cpw_native(d, weights = rep(1, length(d$yT_v) + length(d$y_r)))
	expect_equal(as.numeric(u$b), as.numeric(a$b), tolerance = 1e-7)
	expect_equal(u$neg_loglik, a$neg_loglik, tolerance = 1e-9)
	expect_equal(u$ssq_b_j, a$ssq_b_j, tolerance = 1e-6)
})

test_that("bad weights are rejected and a failed native refit is NA with a nonestimable reason", {
	f <- cpw_fx(); d <- f$dat
	skip_without_native_weighted_cpoisson(d)
	n_rec <- length(d$yT_v) + length(d$y_r)
	expect_error(cpw_native(d, weights = rep(1, n_rec - 1L)), "length")
	expect_error(cpw_native(d, weights = c(-1, rep(1, n_rec - 1L))), "non-negative")
	expect_error(cpw_native(d, weights = c(NA, rep(1, n_rec - 1L))), "finite")
	# maxit = 1 cannot converge: reported, not rescued.
	nc <- cpw_native(d, weights = c(rep(2, length(d$yT_v)), rep(1, length(d$y_r))), maxit = 1L, estimate_only = TRUE)
	expect_false(isTRUE(nc$converged))
	expect_true(is.na(f$p$compute_weighted_combined_estimate(rep(0, f$n))))
	expect_identical(f$p$cached_values$nonestimable_reason, "kk_cpoisson_weighted_no_positive_weights")
	# A non-converging kernel call inside the class gives kk_cpoisson_weighted_fit_failed.
	ns <- asNamespace("EDI"); real <- get("fast_cpoisson_combined_with_var_cpp", ns)
	unlockBinding("fast_cpoisson_combined_with_var_cpp", ns)
	assign("fast_cpoisson_combined_with_var_cpp", function(...) { r <- real(...); r$converged <- FALSE; r }, envir = ns)
	on.exit({ assign("fast_cpoisson_combined_with_var_cpp", real, envir = ns); lockBinding("fast_cpoisson_combined_with_var_cpp", ns) }, add = TRUE)
	set.seed(3)
	expect_true(is.na(f$p$compute_weighted_combined_estimate(rexp(f$n))))
	expect_identical(f$p$cached_values$nonestimable_reason, "kk_cpoisson_weighted_fit_failed")
})

test_that("the verbatim old objective is the weighted conditional-binomial + Poisson likelihood (reference sanity)", {
	f <- cpw_fx(); d <- f$dat
	d$pair_weights <- rep(1, length(d$yT_v)); d$reservoir_weights <- rep(1, length(d$y_r))
	par <- c(0.3, 0.25, 0.15)
	eta_p <- par[2] + drop(d$X_diff_v %*% par[3]); eta_r <- par[1] + par[2] * d$w_r + drop(d$X_r %*% par[3])
	ref_pairs <- sum(dbinom(d$yT_v, d$n_k_v, plogis(eta_p), log = TRUE)) - sum(lchoose(d$n_k_v, d$yT_v))
	ref_res <- sum(dpois(d$y_r, exp(eta_r), log = TRUE))
	expect_equal(-old_weighted_cpoisson_neg_loglik(par, d), ref_pairs + ref_res, tolerance = 1e-10)
	d2 <- d; d2$pair_weights[] <- 2; d2$reservoir_weights[] <- 0.5
	expect_equal(-old_weighted_cpoisson_neg_loglik(par, d2), 2 * ref_pairs + 0.5 * ref_res, tolerance = 1e-10)
	skip_if_not_installed("numDeriv")
	set.seed(1); d$pair_weights <- runif(length(d$yT_v), 0.2, 2); d$reservoir_weights <- runif(length(d$y_r), 0.2, 2)
	expect_equal(old_weighted_cpoisson_score(par, d), -numDeriv::grad(function(b) old_weighted_cpoisson_neg_loglik(b, d), par), tolerance = 1e-5)
})
