# v1.1.0-TODO-311 (DECISION-v1.1.0-TODO-311h): pval_invert_ci_cpp() used to stop at the first delta inside its bracket
# whose p-value was NA (e.g. a failed null refit) and return the outer bracket end as the CI bound, where p could be
# ~1e-7 (identity-binomial score CI upper 0.644 on the golden incidence fixture; the true root is 0.3798). It now
# tries other interior points and returns a bound only where the bracket collapses onto a crossing of alpha; NA
# otherwise. These tests need the C++ from this change (the owner's rebuild).

pnorm_pval = function(scale) function(d) 2 * stats::pnorm(-abs(d) / scale)
# the crossing tolerances the R dispatch passes (EDI_CI_INVERSION_CROSSING_TOL): deterministic and Monte Carlo
tight = EDI:::edi_ci_inversion_crossing_tol("score", 0.05)
loose = EDI:::edi_ci_inversion_crossing_tol("lik_ratio_bartlett_approx", 0.05)

test_that("an NA p-value inside the bracket does not make the bracket end the bound", {
	base = pnorm_pval(0.1)
	root = stats::qnorm(0.975) * 0.1
	# the first bisection midpoint (0.15) and its neighbourhood are NA
	f = function(d) if (d > 0.14 && d < 0.16) NA_real_ else base(d)
	ci = pval_invert_ci_cpp(f, est = 0, alpha = 0.05, step = 0.15, lower_seed = NA_real_, upper_seed = NA_real_, p_cross_tol = tight)
	expect_equal(ci, c(-root, root), tolerance = 1e-5)
})

test_that("no crossing of alpha inside the bracket gives NA, not the bracket end", {
	base = pnorm_pval(0.1)
	# every delta between 0.15 and the bracket end 0.3 is NA: the crossing (0.196) cannot be located
	f_na = function(d) if (d > 0.15 && d < 0.3) NA_real_ else base(d)
	ci = pval_invert_ci_cpp(f_na, est = 0, alpha = 0.05, step = 0.15, lower_seed = NA_real_, upper_seed = NA_real_, p_cross_tol = tight)
	expect_true(is.finite(ci[1L]))
	expect_true(is.na(ci[2L]))
	# a jump from p = 0.3 straight to 1e-7 is not a crossing of alpha
	f_jump = function(d) if (abs(d) < 0.25) 0.3 else 1e-7
	ci = pval_invert_ci_cpp(f_jump, est = 0, alpha = 0.05, step = 0.15, lower_seed = NA_real_, upper_seed = NA_real_, p_cross_tol = tight)
	expect_true(all(is.na(ci)))
})

test_that("the crossing tolerance: tight for a deterministic p-value, a band for a Monte Carlo one", {
	expect_equal(tight, 1e-3)
	expect_equal(loose, 0.025)
	expect_equal(EDI:::edi_ci_inversion_crossing_tol("lik_ratio_bartlett", 0.1), 0.05)
	expect_equal(EDI:::edi_ci_inversion_crossing_tol("lik_ratio_bartlett_exact", 0.05), tight)
	# deterministic p with a small jump at the bound (0.06 -> 0.04): a loose band would accept the jump as a bound
	f_step = function(d) if (abs(d) < 0.3) max(0.06, 2 * stats::pnorm(-abs(d) / 0.1)) else 0.04 * exp(-(abs(d) - 0.3))
	expect_true(all(is.na(pval_invert_ci_cpp(f_step, est = 0, alpha = 0.05, step = 0.15, lower_seed = NA_real_, upper_seed = NA_real_, p_cross_tol = tight))))
	expect_equal(pval_invert_ci_cpp(f_step, est = 0, alpha = 0.05, step = 0.15, lower_seed = NA_real_, upper_seed = NA_real_, p_cross_tol = loose),
		c(-0.3, 0.3), tolerance = 1e-5)
	# a deterministic p with an isolated wrong value just inside the root (a null refit that landed elsewhere): the
	# bound's own p is at alpha, so the root is still returned under the tight tolerance
	root = stats::qnorm(0.975) * 0.1
	f_glitch = function(d) if (abs(d) > root - 3e-6 && abs(d) < root - 1e-7) 0.0646 else 2 * stats::pnorm(-abs(d) / 0.1)
	expect_equal(pval_invert_ci_cpp(f_glitch, est = 0, alpha = 0.05, step = 0.15, lower_seed = NA_real_, upper_seed = NA_real_, p_cross_tol = tight),
		c(-root, root), tolerance = 1e-5)
	# Monte Carlo-like p: the smooth curve plus jitter of +-0.008 that flips with each delta's sign of sin(1e5 d), so p
	# jumps around alpha near the root; the band accepts the crossing, a tight tolerance would wrongly reject it
	f_mc = function(d) 2 * stats::pnorm(-abs(d) / 0.1) + 0.008 * sign(sin(1e5 * d))
	ci_mc = pval_invert_ci_cpp(f_mc, est = 0, alpha = 0.05, step = 0.15, lower_seed = NA_real_, upper_seed = NA_real_, p_cross_tol = loose)
	expect_true(all(is.finite(ci_mc)))
	expect_equal(abs(ci_mc), rep(stats::qnorm(0.975) * 0.1, 2), tolerance = 0.1)
	# Run with method = "bisection" (DECISION-v1.1.0-TODO-17w): whether the collapsed bracket lands where the jittered p
	# is within the tight tolerance depends on the search path. Brent, the default since v1.1.0-TODO-17w, happens to
	# stop on one of f_mc's many genuine local crossings of alpha (0.1898), which the tight tolerance rightly accepts.
	expect_true(all(is.na(pval_invert_ci_cpp(f_mc, est = 0, alpha = 0.05, step = 0.15, lower_seed = NA_real_, upper_seed = NA_real_, p_cross_tol = tight,
		method = "bisection"))))
})

test_that("identity-binomial score CI on the golden incidence fixture ends at the true root", {
	skip_on_cran()
	des = suppressWarnings(unified_api_fixture_design("incidence", "ibcrd"))
	inf = suppressWarnings(InferenceIncidBinomialIdentityRiskDiff$new(des))
	ci = as.numeric(edi_result_strip(suppressWarnings(inf$compute_ci(procedure = edi_asymp(test = "score")))))
	expect_equal(ci[2L], 0.3797982, tolerance = 1e-5)
	for (d in ci) {
		p = as.numeric(edi_result_strip(suppressWarnings(InferenceIncidBinomialIdentityRiskDiff$new(des)$compute_pval(delta = d,
			procedure = edi_asymp(test = "score")))))
		expect_equal(p, 0.05, tolerance = 1e-3)
	}
})
