"""Parity test for edi_kernels.fast_cpoisson_combined against an R-generated fixture.

This does NOT re-verify the statistical correctness of the combined
conditional-Poisson (matched valid pairs) + Poisson (reservoir singletons)
fit itself -- that's the same fast_cpoisson_combined_internal object code
the R package's own test suite already exercises via
fast_cpoisson_combined_with_var_cpp. What this test covers, which nothing
on the R side can: the pybind11 binding layer itself (argument marshaling,
defaults, edi::to_py_dict field conversion) and the EDI_CORE_ONLY compiled
path (this extension links fetched Eigen + LBFGSpp, not the R build's
RcppEigen/RcppNumerical).

The expected values below were computed once via:
    EDI:::fast_cpoisson_combined_with_var_cpp(yT_v, n_k_v, X_diff_v, y_r, w_r, X_r)
in R (the with_var R export is the one with a working R-facing entry point
for this kernel; it shares the same fast_cpoisson_combined_internal call as
the plain Python binding, just also computing the variance) on the exact
same synthetic dataset generated below with numpy.random.default_rng(102)
(see metadata/python_bindings_package_spec.md "Testing"). Do not
regenerate this fixture casually -- if it needs updating, regenerate from R
and update the comment with the date/EDI version.
"""
import numpy as np
import pytest

from edi_kernels import fast_cpoisson_combined

ATOL = 1e-9
RTOL = 1e-9


def _synthetic_data():
    rng = np.random.default_rng(102)

    # Matched valid pairs.
    nd = 40
    p = 1
    X_diff_v = rng.normal(size=(nd, p)) * 0.5
    beta_true_c = np.array([0.4])
    n_k_v = rng.integers(4, 15, nd).astype(float)
    eta = X_diff_v @ beta_true_c
    prob = 1.0 / (1.0 + np.exp(-eta))
    yT_v = rng.binomial(n_k_v.astype(int), prob).astype(float)

    # Reservoir singletons.
    nR = 50
    X_r = rng.normal(size=(nR, p)) * 0.5
    w_r = rng.binomial(1, 0.5, nR).astype(float)
    mu_r = np.exp(0.3 + 0.4 * w_r + 0.4 * X_r[:, 0])
    y_r = rng.poisson(mu_r).astype(float)

    return yT_v, n_k_v, X_diff_v, y_r, w_r, X_r


# R reference, EDI 1.0.0, computed 2026-08-03 via:
#   EDI:::fast_cpoisson_combined_with_var_cpp(yT_v, n_k_v, X_diff_v, y_r, w_r, X_r)
R_B = np.array([0.453730142216324, 0.182136088071295, 0.31087300526784])
R_NEG_LOGLIK = 360.571939250395


def test_matches_r_fixture():
    yT_v, n_k_v, X_diff_v, y_r, w_r, X_r = _synthetic_data()
    res = fast_cpoisson_combined(yT_v, n_k_v, X_diff_v, y_r, w_r, X_r)

    # NOTE (2026-08-17): this loop previously had no gradient-norm check at
    # all (only a step-size check); optimizer_diagnostics_report.md TODO-4
    # added one ahead of the step-size fallback so a fit can now exit one
    # Newton step earlier than before when the gradient is already small.
    # Unlike the other fitters' TODO-4 notes, this can (in principle, not
    # just classification) shift b/neg_loglik slightly, not just converged --
    # re-verify all three against a fresh R run once compiled.
    assert res["converged"] is True
    assert res["b"] == pytest.approx(R_B, abs=ATOL, rel=RTOL)
    assert res["neg_loglik"] == pytest.approx(R_NEG_LOGLIK, abs=ATOL, rel=RTOL)


def test_result_shape_and_types():
    yT_v, n_k_v, X_diff_v, y_r, w_r, X_r = _synthetic_data()
    res = fast_cpoisson_combined(yT_v, n_k_v, X_diff_v, y_r, w_r, X_r)

    assert res["b"].shape == (3,)
    assert isinstance(res["converged"], bool)
    assert isinstance(res["neg_loglik"], float)


def test_estimate_only_still_returns_b():
    yT_v, n_k_v, X_diff_v, y_r, w_r, X_r = _synthetic_data()
    res = fast_cpoisson_combined(yT_v, n_k_v, X_diff_v, y_r, w_r, X_r, estimate_only=True)

    assert res["b"] == pytest.approx(R_B, abs=1e-6, rel=1e-6)


# v1.0.7-TODO-277: reservoir counts around 1e8. One ulp of a coefficient then moves the absolute score by about 1e-6,
# so the score cannot reach tol = 1e-8 at the maximum. Same inputs as the R test
# test-cpoisson-combined-convergence-large-counts-absolute-gradient-tolerance.R (set.seed(7)).
def _large_count_data():
    yT_v = np.array([21, 11, 15, 15, 12, 9, 10, 13, 16, 14, 18, 19, 10, 19, 17], dtype=float)
    n_k_v = np.array([31, 15, 24, 29, 20, 17, 20, 21, 30, 22, 33, 31, 22, 29, 23], dtype=float)
    y_r = np.array([
        100009013, 100018316, 100005830, 100003259, 99997124, 99997239, 100000110, 100005062, 100004099, 99999543,
        99994378, 100003076, 100001705, 99998438, 100012185, 99993006, 99985878, 99996089, 99976094, 100005911,
        105128140, 105136656, 105124415, 105124166, 105144613, 105134530, 105132041, 105111034, 105130489, 105135353,
        105137002, 105126418, 105132684, 105134336, 105130380, 105138482, 105134995, 105138936, 105140035, 105134293,
    ], dtype=float)
    w_r = np.repeat([0.0, 1.0], 20)
    return yT_v, n_k_v, np.zeros((15, 0)), y_r, w_r, np.zeros((40, 0))


# R reference, installed EDI 1.0.6 of 2026-12-23, fast_cpoisson_combined_with_var_cpp() on the same inputs.
R_LARGE_B = np.array([18.42068390599282, 0.05004764951670036])
R_LARGE_SE = np.array([2.236064390976419e-05, 3.123441816093063e-05])


def test_large_counts_report_convergence_at_the_maximum():
    res = fast_cpoisson_combined(*_large_count_data())
    assert res["b"] == pytest.approx(R_LARGE_B, abs=ATOL, rel=RTOL)
    assert np.sqrt(np.diag(np.linalg.inv(res["information"]))) == pytest.approx(R_LARGE_SE, rel=1e-8)
    assert res["converged"] is True


@pytest.mark.parametrize("offset_in_se", [0.001, 0.1, 100.0])
def test_large_counts_small_step_off_the_maximum_is_not_convergence(offset_in_se):
    # An oversized starting information makes the first step tiny wherever the start is.
    start = R_LARGE_B + np.array([offset_in_se * R_LARGE_SE[0], 0.0])
    res = fast_cpoisson_combined(*_large_count_data(), warm_start_params=start,
                                 warm_start_fisher_info=np.diag([1e25, 1e25]))
    assert res["converged"] is False
