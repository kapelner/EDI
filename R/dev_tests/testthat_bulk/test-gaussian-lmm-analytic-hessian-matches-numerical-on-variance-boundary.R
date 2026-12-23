# v1.0.6-TODO-242 (DECISION-v1.0.6-TODO-241 (a), owner 2026-12-15): the Gaussian LMM analytic Hessian put the
# beta-log sigma_e cross term in the log sigma_b column and left the beta-log sigma_e column at 0. When the fitted pair
# variance sits near zero the matrix became indefinite and the InferenceContinKKGLMM Wald SE collapsed (calibration
# study replicate: 0.105 against a correct 0.2825). The analytic Fisher information must match a numerical Hessian of
# the score, in every entry, also on that boundary.
skip_if_not_installed("numDeriv")

lmm_boundary_fixture = function(seed) {
	set.seed(seed)
	n_pairs = 25L
	group_id = rep(seq_len(n_pairs), each = 2L)
	x1 = stats::rnorm(2L * n_pairs)
	w = as.vector(replicate(n_pairs, sample(c(0, 1))))
	# No pair effect at all: the fitted log sigma_b runs toward -Inf.
	y = 0.3 * w + 0.8 * x1 + stats::rnorm(2L * n_pairs)
	list(X = cbind(1, w, x1), y = y, group_id = group_id)
}

test_that("analytic LMM information equals the numerical Hessian of the score, including at sigma_b near 0", {
	for (seed in c(1L, 7L, 42L)) {
		d = lmm_boundary_fixture(seed)
		p = ncol(d$X)
		for (log_sigma_b in c(0, -3, -6, -8)) {
			par = c(stats::coef(stats::lm.fit(d$X, d$y)), log(stats::sd(d$y)), log_sigma_b)
			fit_info = EDI:::get_gaussian_lmm_fisher_cpp(d$X, d$y, d$group_id, par)
			info = if (is.list(fit_info)) fit_info[[1L]] else fit_info
			sc = function(q) as.numeric(EDI:::get_gaussian_lmm_score_cpp(d$X, d$y, d$group_id, q))
			num = -numDeriv::jacobian(sc, par)
			num = (num + t(num)) / 2
			expect_lt(max(abs(info - num)), 1e-5, label = sprintf("seed %d, log sigma_b %g: max |analytic - numerical|", seed, log_sigma_b))
			# The beta-log sigma_e column is not identically 0.
			expect_gt(max(abs(info[seq_len(p), p + 1L])), 1e-8)
		}
	}
})
