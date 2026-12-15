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

# The weighted draw of test-zinb-zip-limit-fit-also-tries-full-zinb-start.R: the multistart's best fit has the zero
# part (about 323, -1184, 1378) on a ridge where every fitted zero probability is 0 or 1.
zinb_ridge_weighted_case = function() {
	X = cbind(1,
		c(1, 0, 1, 0, 0, 1, 0, 1, 0, 1, 1, 0, 1, 1, 1, 0, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0, 1, 0, 1, 1, 1, 1, 0, 1, 0, 1, 1, 0, 0, 0),
		c(0.11713669855841, 0.331902984203362, -0.219743199833013, -0.404341987829203, -0.646019089757559,
		  -1.10092669762085, -0.020241069043869, -0.859630180877858, -1.24813589456517, 2.08046467872013,
		  0.63564931626228, -0.474171062957135, -0.0181417348527479, 0.441775611781082, -1.14360648545507,
		  -0.172139535375201, 0.716705365915455, -0.300312640739018, 0.261740459312881, 1.04684836534501,
		  -0.916638037096082, 0.586896707329168, 0.138686722500672, -1.93711314195595, 0.673225746062365,
		  0.560845429943011, 1.23830017767695, 1.56466927198394, -0.779781577827863, 0.501977447226336,
		  0.403897028225053, 0.301689808510134, 2.0292713810532, 0.238581797721261, 0.655855469527304,
		  -0.234534097763191, 0.547983778406361, -0.612386508252508, 0.038265931888127, 1.26865712441251))
	y = c(0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1, 3, 0, 5, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0,
		0, 1, 0, 0, 2, 0, 2, 0, 0, 0, 2, 0, 0)
	wt = c(1.69001846370679, 0.180974125942043, 0.517717763522554, 1.22349552246221, 3.0535662676109,
		2.93643430060511, 0.0406948930691507, 0.236604932102845, 0.022410811987554, 0.525534987744399,
		4.87168328744437, 1.45432085126537, 0.556635675247435, 0.379152244850155, 0.321650352600835,
		0.608436558610979, 0.220862772548032, 0.0968633839497344, 0.0437674799869406, 0.0252944798506789,
		0.230572662926941, 0.366303482102809, 1.09729678259403, 0.676701779549123, 0.288382550432127,
		1.12067539355233, 0.60935718510632, 1.38712467500172, 1.93026901986688, 0.186993076401202,
		0.156855001412838, 0.269362989843659, 2.54229707141537, 4.72049818731651, 0.987496780416747,
		0.821805742819635, 0.31283790821649, 0.435100856896998, 2.72342882861804, 0.13052087040213)
	list(X = X, y = y, wt = wt)
}

test_that("a fit on a zero-part separation ridge reports a count-block covariance, never a pseudo-inverse", {
	skip_if_not(zinb_native_available(), "native fast_zinb_cpp not loaded")
	f = get("fast_zinb_cpp", envir = asNamespace("EDI"))
	cs = zinb_ridge_weighted_case()
	r = f(cs$X, cs$X, cs$y, weights = cs$wt)

	expect_true(r$converged)
	expect_equal(r$neg_ll, 30.34353, tolerance = 1e-5)
	expect_true(isTRUE(r$zero_part_separation_ridge))
	expect_false(r$information_invertible)
	expect_identical(r$covariance_type, "count_block_zero_part_separated")
	zero = 4:6; other = c(1:3, 7L)
	expect_true(all(is.nan(r$vcov[zero, ])))
	expect_true(all(is.nan(r$vcov[, zero])))
	# every row is on the ridge here, so no zero-part direction stays identified
	expect_identical(dim(r$zero_part_identified_basis), c(3L, 0L))
	V = r$vcov[other, other]
	expect_true(all(is.finite(V)))
	expect_equal(V, ridge_limit_count_vcov(r, cs$X, cs$X, cs$wt), tolerance = 1e-8)
	expect_equal(sqrt(V[2L, 2L]), 0.636982, tolerance = 1e-4)  # count-part treatment SE
})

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
