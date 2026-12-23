library(testthat)
library(EDI)

# DECISION-v1.1.0-TODO-326b (owner, 2026-12-15): the ZINB kernel keeps its highest-likelihood fit even when the zero
# part runs onto a separation ridge (zero-part linear predictors diverging, singular information), but reports no
# pseudo-inverse covariance for it. On the ridge (some |eta_z| >= qlogis(1 - 1e-8), or some |eta_z| >= 10 with a
# flat zero-part information block) fast_zinb_cpp() returns covariance_type "count_block_zero_part_separated":
# zero-part rows and columns of vcov are NaN, and the count part (with log(theta)) gets the covariance of the
# ridge-limit model, where the rows with |eta_z| >= 10 have their zero probability held at 0 or 1 and only the
# zero-part directions in the row space of the other rows are estimated. The class warns once
# (edi_zero_part_separation_warning), reports the zero-part rows as NA and the count-part treatment SE from that
# block. Related: DECISION-v1.1.0-TODO-321n (no silent pseudo-inverse variance).

zinb_native_available = function() {
	is.loaded("_EDI_fast_zinb_cpp", PACKAGE = "EDI")
}

# The ridge-limit count-block covariance computed directly from the returned observed information.
ridge_limit_count_vcov = function(fit, X, Xz, wt = NULL) {
	p = ncol(X); q = ncol(Xz); k = p + q + 1L
	eta = drop(Xz %*% fit$params[p + seq_len(q)])
	keep = abs(eta) < 10
	if (!is.null(wt)) keep = keep & wt > 0
	Q = if (any(keep)) {
		s = svd(Xz[keep, , drop = FALSE])
		s$v[, s$d > 1e-9 * s$d[1], drop = FALSE]
	} else matrix(0, q, 0)
	other = c(seq_len(p), k)
	Tm = matrix(0, k, length(other) + ncol(Q))
	Tm[cbind(other, seq_along(other))] = 1
	if (ncol(Q)) Tm[p + seq_len(q), length(other) + seq_len(ncol(Q))] = Q
	solve(t(Tm) %*% fit$observed_information %*% Tm)[seq_along(other), seq_along(other)]
}

zinb_one_arm_no_excess_zeros_design = function(seed) {
	set.seed(seed)
	n = 40L
	des = DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(row.names = seq_len(n)))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	y = rnbinom(n, mu = 3 * exp(0.3 * w), size = 1.5)
	y[runif(n) < 0.3] = 0
	des$add_all_subject_responses(y)
	des
}

test_that("a fit on a zero-part separation ridge reports a count-block covariance, never a pseudo-inverse", {
	skip_if_not(zinb_native_available(), "native fast_zinb_cpp not loaded")
	f = get("fast_zinb_cpp", envir = asNamespace("EDI"))
	# no excess zeros in the treated arm: its zero logit runs off to about -22, the control arm's stays near -2.8
	des = zinb_one_arm_no_excess_zeros_design(1L)
	X = cbind(1, des$get_w()); y = as.numeric(des$get_y())
	r = f(X, X, y)

	expect_true(r$converged)
	expect_true(isTRUE(r$zero_part_separation_ridge))
	expect_identical(r$covariance_type, "count_block_zero_part_separated")
	zero = 3:4; other = c(1:2, 5L)
	expect_true(all(is.nan(r$vcov[zero, ])))
	expect_true(all(is.nan(r$vcov[, zero])))
	# the control rows keep one zero-part direction (intercept + 0 * w) identified
	expect_identical(dim(r$zero_part_identified_basis), c(2L, 1L))
	V = r$vcov[other, other]
	expect_true(all(is.finite(V)))
	expect_equal(V, ridge_limit_count_vcov(r, X, X), tolerance = 1e-8)
	expect_equal(sqrt(V[2L, 2L]), 0.4649979, tolerance = 1e-5)  # count-part treatment SE
})

test_that("the class warns once, reports NA zero-part rows and the count-block treatment SE on the ridge", {
	skip_on_cran()
	skip_if_not(zinb_native_available(), "native fast_zinb_cpp not loaded")
	des = zinb_one_arm_no_excess_zeros_design(1L)
	inf = InferenceCountZeroInflatedNegBin$new(des, verbose = FALSE)
	expect_warning(est <- inf$compute_estimate(), class = "edi_zero_part_separation_warning")
	priv = inf$.__enclos_env__$private
	fit = priv$cached_mod$mod
	expect_true(isTRUE(fit$zero_part_separation_ridge))
	expect_identical(fit$covariance_type, "count_block_zero_part_separated")
	# the treated arm's zero logit runs to about -22; the control arm's stays at about -2.8
	X = cbind(1, des$get_w()); Xz = X
	expect_identical(ncol(fit$zero_part_identified_basis), 1L)

	se = priv$get_standard_error()
	V = ridge_limit_count_vcov(fit, X, Xz)
	expect_equal(se, sqrt(V[2L, 2L]), tolerance = 1e-8)
	expect_equal(est, -0.5396625, tolerance = 1e-5)
	expect_equal(se, 0.4649979, tolerance = 1e-5)

	st = priv$cached_values$summary_table
	expect_true(all(is.na(st[c("zero:(Intercept)", "zero:w"), ])))
	expect_equal(unname(st["conditional:w", "Std. Error"]), se, tolerance = 1e-10)
	expect_identical(priv$cached_values$zero_part_nonestimable_reason, "zero_part_separated")

	# the information-based tests see the same ridge-limit information (finite, and the Wald test agrees with the SE)
	p_wald = as.numeric(inf$compute_pval(procedure = edi_wald()))
	expect_equal(p_wald, 2 * stats::pnorm(-abs(est / se)), tolerance = 1e-8)
	expect_true(is.finite(as.numeric(inf$compute_pval(procedure = edi_asymp(test = "score")))))
	expect_true(is.finite(as.numeric(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio")))))
})

test_that("the ridge-limit information keeps the count block of the inverse equal to the limit-model covariance", {
	f = get("zinb_ridge_limit_information", envir = asNamespace("EDI"))
	set.seed(11)
	A = matrix(rnorm(36), 6); I6 = crossprod(A) + diag(6)  # 2 count, 3 zero, 1 theta
	basis = qr.Q(qr(matrix(rnorm(6), 3, 2)))
	J = f(I6, basis, 2L, 3L)
	Tm = matrix(0, 6, 5); Tm[cbind(c(1, 2, 6), 1:3)] = 1; Tm[3:5, 4:5] = basis
	ref = solve(t(Tm) %*% I6 %*% Tm)[1:3, 1:3]
	expect_equal(solve(J)[c(1, 2, 6), c(1, 2, 6)], ref, tolerance = 1e-10)
	# an unusable basis gives NA information, so information-based SEs are NA rather than silently regularized
	expect_true(all(is.na(f(I6, matrix(NA_real_, 3, 1), 2L, 3L))))
})
