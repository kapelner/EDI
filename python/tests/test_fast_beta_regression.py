"""Parity test for edi_kernels.fast_beta_regression against an R-generated
fixture.

This does NOT re-verify the statistical correctness of the beta-regression
fit itself -- that's the same fast_beta_regression_internal object code the
R package's own test suite already exercises via fast_beta_regression_cpp.
What this test covers, which nothing on the R side can: the pybind11
binding layer itself (argument marshaling, defaults, dict field conversion)
and the EDI_CORE_ONLY compiled path (this extension links fetched Eigen +
LBFGSpp, not the R build's RcppEigen/RcppNumerical).

res["dispersion"] carries R's $phi.

The expected values below were computed once via:
    EDI:::fast_beta_regression_cpp(X, y, estimate_only = FALSE)
in R, on the exact same synthetic dataset generated below with
numpy.random.default_rng(109).
"""
import numpy as np
import pytest

from edi_kernels import fast_beta_regression

ATOL = 1e-9
RTOL = 1e-9


def _synthetic_data():
    rng = np.random.default_rng(109)
    n = 200
    X = np.column_stack([
        np.ones(n),
        rng.binomial(1, 0.5, n),
        rng.normal(size=n) * 0.3,
    ])
    eta = 0.2 + 0.5 * X[:, 1] - 0.2 * X[:, 2]
    mu = 1 / (1 + np.exp(-eta))
    phi = 8.0
    y = rng.beta(mu * phi, (1 - mu) * phi)
    y = np.clip(y, 1e-6, 1 - 1e-6)
    return X, y


# R reference, EDI 1.0.6 (development), recomputed 2026-12-15 via:
#   EDI:::fast_beta_regression_cpp(X, y, estimate_only = FALSE)
# (the kernel now finishes every fit with Newton steps, so it reaches the optimum the
# 2026-08-04 values, from an L-BFGS stop about 2e-4 short of it, did not)
R_B = np.array([0.156667591690067, 0.635978684526905, 0.191155680469774])
R_DISPERSION = 8.75422493999032  # R's $phi
R_NEG_LOGLIK = -95.516480949798506


def test_matches_r_fixture():
    X, y = _synthetic_data()
    res = fast_beta_regression(X, y, estimate_only=False)

    # NOTE (2026-08-17): converged now derives from the shared LBFGS/Newton
    # machinery's gradient-norm-based redefinition (optimizer_diagnostics_
    # report.md TODO-4) -- re-verify against a fresh R run once compiled.
    assert res["converged"] is True
    assert res["b"] == pytest.approx(R_B, abs=ATOL, rel=RTOL)
    assert res["dispersion"] == pytest.approx(R_DISPERSION, abs=ATOL, rel=RTOL)
    assert res["neg_loglik"] == pytest.approx(R_NEG_LOGLIK, abs=ATOL, rel=RTOL)


def test_result_shape_and_types():
    X, y = _synthetic_data()
    res = fast_beta_regression(X, y, estimate_only=False)

    p = X.shape[1]
    assert res["b"].shape == (p,)
    assert isinstance(res["converged"], bool)
    assert isinstance(res["dispersion"], float)


def test_estimate_only_true_still_returns_b():
    X, y = _synthetic_data()
    res = fast_beta_regression(X, y, estimate_only=True)

    assert res["b"] == pytest.approx(R_B, abs=1e-6, rel=1e-6)
    assert res["neg_loglik"] == pytest.approx(R_NEG_LOGLIK, abs=ATOL, rel=RTOL)
