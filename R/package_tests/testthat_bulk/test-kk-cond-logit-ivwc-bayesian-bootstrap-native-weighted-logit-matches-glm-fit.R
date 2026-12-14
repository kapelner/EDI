# The Bayesian-bootstrap replicate of InferenceIncidKKCondLogitIVWC
# (private$compute_weighted_estimate_ivwc, R/EDI/R/inference_incidence_KK_cond_logit.R) used to fit
# its two parts with stats::glm.fit(weights =, family = quasibinomial()): the discordant-pair
# conditional logit (pair weights) and the reservoir logistic fit (subject weights), each with the
# unscaled inverse weighted Fisher information as variance, pooled by inverse variance. It now runs
# on the native fast_logistic_regression_weighted_cpp() kernel with edi_classify_fit(). Owner request
# 2026-12-15: remove the last stats::glm.fit in package code.
#
# Golden: on Dirichlet (Bayesian-bootstrap) weights, including zero weights, each part and the pooled
# estimate and SE equal glm.fit(quasibinomial) run to a tight tolerance (epsilon = 1e-14, so glm.fit's
# variance, taken at its penultimate iterate, is at the MLE too). And a draw whose positive-weight
# rows are separated is now rejected: glm.fit reported such fits as converged at huge coefficients,
# and the old code pooled them.

kk_clogit_bb_design = function(seed, n = 120L) {
	set.seed(seed)
	X = data.frame(x1 = stats::rnorm(n), x2 = stats::rnorm(n))
	des = DesignSeqOneByOneKK14$new(n = n, response_type = "incidence", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w = des$get_w()
	des$add_all_subject_responses(stats::rbinom(n, 1L, stats::plogis(-0.3 + 0.8 * w + 0.7 * X$x1 - 0.5 * X$x2)))
	inf = InferenceIncidKKCondLogitIVWC$new(des, verbose = FALSE)
	suppressWarnings(inf$compute_estimate())
	inf
}

# Reference part: glm.fit(quasibinomial) on the positive-weight rows; variance = chol2inv of its QR R
# factor (no dispersion), exactly the removed code but with a tight convergence tolerance. glm.fit's QR
# comes from the working weights of its last iteration's start, so a second call started at the first
# call's coefficients puts that QR at the MLE (the removed code's variance was up to ~1e-3 relative off).
kk_clogit_bb_glm_part = function(X, y, wts, j) {
	ok = is.finite(wts) & wts > 0
	if (sum(ok) <= ncol(X)) return(list(beta = NA_real_, ssq = NA_real_))
	glm_tight = function(start = NULL) suppressWarnings(stats::glm.fit(X[ok, , drop = FALSE], y[ok], weights = wts[ok],
		start = start, family = stats::quasibinomial(), control = list(epsilon = 1e-14, maxit = 100L)))
	fit = glm_tight()
	stopifnot(isTRUE(fit$converged), fit$rank == ncol(X))
	fit = glm_tight(fit$coefficients)
	stopifnot(isTRUE(fit$converged), fit$rank == ncol(X))
	V = chol2inv(fit$qr$qr[seq_len(fit$rank), seq_len(fit$rank), drop = FALSE])
	jj = match(j, fit$qr$pivot)
	list(beta = as.numeric(fit$coefficients[j]), ssq = as.numeric(V[jj, jj]))
}

kk_clogit_bb_parts = function(priv) {
	KK = priv$cached_values$KKstats
	y_m_all = KK$yTs_matched - KK$yCs_matched
	i_disc = which(abs(y_m_all) == 1)
	list(
		i_disc = i_disc,
		X_m = cbind(treatment = 1, KK$X_matched_diffs[i_disc, , drop = FALSE]),
		y_m = (y_m_all[i_disc] + 1) / 2,
		X_r = as.matrix(cbind(1, KK$w_reservoir, KK$X_reservoir)),
		y_r = KK$y_reservoir
	)
}

kk_clogit_bb_w_info = function(priv, row_weights) {
	w_info = EDI:::kk_pair_and_reservoir_bootstrap_weights(priv, row_weights)
	w_info$row_weights = row_weights
	w_info
}

kk_clogit_bb_replicate = function(priv, w_info) {
	est = priv$compute_weighted_estimate_ivwc(w_info, estimate_only = FALSE)
	c(beta = est, se = priv$cached_values$s_beta_hat_T)
}

test_that("KK cond-logit IVWC Bayesian-bootstrap replicate matches glm.fit(quasibinomial) on both parts", {
	inf = kk_clogit_bb_design(6L)
	priv = inf$.__enclos_env__$private
	p = kk_clogit_bb_parts(priv)
	n = length(priv$y)
	# Both parts have an MLE on the full support.
	expect_false(EDI:::edi_binary_data_separated(p$X_m, p$y_m))
	expect_false(EDI:::edi_binary_data_separated(p$X_r, p$y_r))
	set.seed(1)
	for (b in 1:6) {
		rw = stats::rgamma(n, 1)
		if (b >= 4) rw[sample.int(n, 8L)] = 0 # zero weights drop rows from both parts
		rw = rw / sum(rw) * n
		w_info = kk_clogit_bb_w_info(priv, rw)
		if (b >= 4) { # and a zero-weight discordant pair and reservoir subject in every such draw
			w_info$pair_weights[p$i_disc[b]] = 0
			w_info$reservoir_weights[b] = 0
		}
		pos_m = w_info$pair_weights[p$i_disc] > 0
		pos_r = w_info$reservoir_weights > 0
		expect_false(EDI:::edi_binary_data_separated(p$X_m[pos_m, , drop = FALSE], p$y_m[pos_m]))
		expect_false(EDI:::edi_binary_data_separated(p$X_r[pos_r, , drop = FALSE], p$y_r[pos_r]))
		ref_m = kk_clogit_bb_glm_part(p$X_m, p$y_m, w_info$pair_weights[p$i_disc], 1L)
		ref_r = kk_clogit_bb_glm_part(p$X_r, p$y_r, w_info$reservoir_weights, 2L)
		ref = EDI:::kk_ivwc_pool_halves(ref_m$beta, ref_m$ssq, ref_r$beta, ref_r$ssq)
		got = kk_clogit_bb_replicate(priv, w_info)
		expect_equal(unname(got["beta"]), ref$beta, tolerance = 1e-8)
		expect_equal(unname(got["se"]), sqrt(ref$ssq), tolerance = 1e-8)

		# Each part alone: zero weight on every pair (matched part has too few rows) or on every
		# reservoir subject leaves the other part as the pooled estimate.
		w_res_only = w_info
		w_res_only$pair_weights[] = 0
		got_r = kk_clogit_bb_replicate(priv, w_res_only)
		expect_equal(unname(got_r["beta"]), ref_r$beta, tolerance = 1e-8)
		expect_equal(unname(got_r["se"])^2, ref_r$ssq, tolerance = 1e-8)
		w_m_only = w_info
		w_m_only$reservoir_weights[] = 0
		got_m = kk_clogit_bb_replicate(priv, w_m_only)
		expect_equal(unname(got_m["beta"]), ref_m$beta, tolerance = 1e-8)
		expect_equal(unname(got_m["se"])^2, ref_m$ssq, tolerance = 1e-8)
	}
	expect_false(any(grepl("glm.fit", deparse(priv$compute_weighted_estimate_ivwc), fixed = TRUE)))
})

test_that("KK cond-logit IVWC Bayesian-bootstrap replicate rejects a separated part instead of pooling it", {
	inf = kk_clogit_bb_design(6L)
	priv = inf$.__enclos_env__$private
	p = kk_clogit_bb_parts(priv)
	n = length(priv$y)
	set.seed(2)
	rw = stats::rgamma(n, 1)
	rw = rw / sum(rw) * n
	w_info = kk_clogit_bb_w_info(priv, rw)
	# Keep only the reservoir subjects whose response equals their treatment: treatment then separates
	# the reservoir rows completely.
	keep = p$y_r == p$X_r[, 2]
	expect_gt(sum(keep), ncol(p$X_r))
	w_info$reservoir_weights[!keep] = 0
	expect_true(EDI:::edi_binary_data_separated(p$X_r[keep, , drop = FALSE], p$y_r[keep]))
	# The removed code accepted this fit: glm.fit reports convergence at a huge treatment coefficient.
	g = suppressWarnings(stats::glm.fit(p$X_r[keep, , drop = FALSE], p$y_r[keep],
		weights = w_info$reservoir_weights[keep], family = stats::quasibinomial()))
	expect_true(isTRUE(g$converged))
	expect_gt(abs(g$coefficients[2]), 10)
	# Now the reservoir part is dropped and the replicate is the matched part alone.
	ref_m = kk_clogit_bb_glm_part(p$X_m, p$y_m, w_info$pair_weights[p$i_disc], 1L)
	got = kk_clogit_bb_replicate(priv, w_info)
	expect_equal(unname(got["beta"]), ref_m$beta, tolerance = 1e-8)
	expect_equal(unname(got["se"])^2, ref_m$ssq, tolerance = 1e-8)
	# Both parts separated: the replicate is NA, as when both fits fail.
	w_both = w_info
	keep_m = p$y_m == 1
	w_both$pair_weights[p$i_disc[!keep_m]] = 0
	expect_true(EDI:::edi_binary_data_separated(p$X_m[keep_m, , drop = FALSE], p$y_m[keep_m]))
	expect_true(is.na(priv$compute_weighted_estimate_ivwc(w_both, estimate_only = FALSE)))
})
