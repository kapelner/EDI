"""Parity test for edi_kernels.fast_logistic_glmm against an R-generated fixture.

This does NOT re-verify the statistical correctness of the Logistic GLMM
fit itself -- that's the same fast_logistic_glmm_internal object code the R
package's own test suite already exercises via fast_logistic_glmm_cpp.
What this test covers, which nothing on the R side can: the pybind11
binding layer itself (argument marshaling, defaults, edi::to_py_dict field
conversion) and the EDI_CORE_ONLY compiled path (this extension links
fetched Eigen + LBFGSpp, not the R build's RcppEigen/RcppNumerical).

X INCLUDES an intercept column (unlike fast_ordinal_glmm/fast_ordinal_clmm,
which do not) -- see the comment on fast_logistic_glmm_cpp's X_r parameter
in R/EDI/src/fast_logistic_glmm.cpp. j_T is the 0-based treatment column
index.

*** group_id must partition observations into groups of size EXACTLY 1 or
2 (matched pairs / singleton reservoir subjects) *** -- this whole GLMM/
CLMM/LMM family uses an internal fixed-size-2 Eigen type (SM2/SV2) as an
analytical shortcut for the random-intercept covariance structure; a
larger group causes silent memory corruption (a real, confirmed,
thoroughly root-caused bug from earlier development on this package). This
fixture uses all-pairs data (group size exactly 2, no singletons).

The expected values below were computed once via:
    EDI:::fast_logistic_glmm_cpp(X, y, group_id, j_T = 1L)
in R, on the exact same synthetic dataset generated below with
numpy.random.default_rng(11). Do not regenerate this fixture casually -- if
it needs updating, regenerate from R and update the comment with the
date/EDI version.
"""
import numpy as np
import pytest

from edi_kernels import fast_logistic_glmm

# The optimizer stops once the Newton decrement is at most 1e-6, that is within about 1e-6 standard errors of the
# maximum. Builds with different compilers stop at slightly different points inside that range, so each parameter is
# compared within 1e-6 times its standard error (DECISION-v1.0.7-TODO-177b); a 1e-9 comparison would test the platform,
# not the fit. The log-likelihood is flat at the maximum, so it stays at 1e-9.
ATOL = 1e-9
SE_TOL = 1e-6


def _synthetic_data():
    rng = np.random.default_rng(11)
    n = 300
    X = np.column_stack([
        np.ones(n),
        rng.binomial(1, 0.5, n).astype(float),
        rng.normal(size=n),
    ])
    group_id = (np.repeat(np.arange(n // 2), 2) + 1).astype(np.int32)
    beta_true = np.array([0.3, 0.6, -0.4])
    b_re = np.repeat(rng.normal(scale=0.5, size=n // 2), 2)
    eta = X @ beta_true + b_re
    p = 1.0 / (1.0 + np.exp(-eta))
    y = rng.binomial(1, p, n).astype(float)
    return X, y, group_id


# R reference, EDI 1.0.6, re-pinned 2026-12-24 from the installed R package (build of 2026-12-24) after the kernel
# moved to adaptive Gauss-Hermite quadrature (DECISION-v1.0.7-TODO-177); the values before that differ by up to 1.6e-9. Via:
#   EDI:::fast_logistic_glmm_cpp(X, y, group_id, j_T = 1L)
R_B = np.array([0.52717786812305, 0.471144115017332, -0.578377736345925])
R_LOG_SIGMA = -0.152196978034868
R_SE_B = np.array([0.203323, 0.290356, 0.159668])
R_SE_LOG_SIGMA = 0.423183
R_NEG_LOGLIK = 183.783659517574


def test_matches_r_fixture():
    X, y, group_id = _synthetic_data()
    res = fast_logistic_glmm(X, y, group_id, j_T=1)

    # NOTE (2026-08-17): converged now derives from the shared LBFGS/Newton
    # machinery's gradient-norm-based redefinition (optimizer_diagnostics_
    # report.md TODO-4) -- re-verify against a fresh R run once compiled.
    assert res["converged"] is True
    assert np.all(np.abs(res["b"] - R_B) <= SE_TOL * R_SE_B)
    assert abs(res["log_sigma"] - R_LOG_SIGMA) <= SE_TOL * R_SE_LOG_SIGMA
    assert res["neg_loglik"] == pytest.approx(R_NEG_LOGLIK, abs=ATOL, rel=ATOL)


def test_result_shape_and_types():
    X, y, group_id = _synthetic_data()
    res = fast_logistic_glmm(X, y, group_id, j_T=1)

    p = X.shape[1]
    assert res["b"].shape == (p,)
    assert isinstance(res["converged"], bool)
    assert isinstance(res["neg_loglik"], float)


def test_invalid_group_size_is_avoided_by_construction():
    """Documents the matched-pairs-only constraint this whole family shares
    (see module docstring) -- group sizes > 2 are invalid input, not
    exercised here on purpose (would risk memory corruption, not a clean
    assertion failure)."""
    _, _, group_id = _synthetic_data()
    _, counts = np.unique(group_id, return_counts=True)
    assert set(counts.tolist()) <= {1, 2}
