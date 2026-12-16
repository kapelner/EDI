"""Parity test for edi_kernels.fast_poisson_glmm against an R-generated fixture.

This does NOT re-verify the statistical correctness of the Poisson GLMM fit
itself -- that's the same fast_poisson_glmm_internal object code the R
package's own (much larger) test suite already exercises via
fast_poisson_glmm_cpp. What this test covers, which nothing on the R side
can: the pybind11 binding layer itself (argument marshaling, defaults,
edi::to_py_dict field conversion) and the EDI_CORE_ONLY compiled path (this
extension links fetched Eigen + LBFGSpp, not the R build's RcppEigen/
RcppNumerical).

The expected values below were computed once via:
    EDI:::fast_poisson_glmm_cpp(X, y, group_id, j_T = 1L)
in R, on the exact same synthetic dataset generated below with
numpy.random.default_rng(42) (see R/package_metadata/python_bindings_package_spec.md
"Testing"). Do not regenerate this fixture casually -- if it needs updating,
regenerate from R and update the comment with the date/EDI version.
"""
import numpy as np
import pytest

from edi_kernels import fast_poisson_glmm

ATOL = 1e-9
RTOL = 1e-9


def _synthetic_data():
    rng = np.random.default_rng(42)
    n = 200
    X = np.column_stack([
        np.ones(n),
        rng.binomial(1, 0.5, n),
        rng.normal(size=n),
    ])
    group_id = np.repeat(np.arange(n // 4), 4).astype(np.int32)
    beta_true = np.array([0.5, 0.3, -0.2])
    eta = X @ beta_true
    mu = np.exp(eta + rng.normal(scale=0.3, size=n // 4).repeat(4))
    y = rng.poisson(mu).astype(float)
    return X, y, group_id


# R reference, re-pinned 2026-12-15 when the kernel moved to adaptive Gauss-Hermite quadrature with 40 nodes
# (DECISION-v1.1.0-TODO-324a; the build of 2026-12-15 17:04, which also has the DECISION-v1.1.0-TODO-325 stopping rule).
# Before: 60 plain nodes (re-pinned 2026-10-24 from 20), b = [0.396505411462932, 0.32504298400233,
# -0.181494048503991], log_sigma = -0.98803693350734, neg_loglik = 344.026120170644. Via:
#   EDI:::fast_poisson_glmm_cpp(X, y, group_id, j_T = 1L)
R_B = np.array([0.396487999397213, 0.325085355978889, -0.181512711240533])
R_LOG_SIGMA = -0.988063566993672
R_NEG_LOGLIK = 344.026120050629
R_VCOV_00 = 0.0100496141841041
R_VCOV_11 = 0.0127772566843258


def test_matches_r_fixture():
    X, y, group_id = _synthetic_data()
    res = fast_poisson_glmm(X, y, group_id, j_T=1)

    # NOTE (2026-08-17): converged now derives from the shared LBFGS/Newton
    # machinery's gradient-norm-based redefinition (optimizer_diagnostics_
    # report.md TODO-4) -- re-verify against a fresh R run once compiled.
    assert res["converged"] is True
    assert res["b"] == pytest.approx(R_B, abs=ATOL, rel=RTOL)
    # log_sigma at 1e-8: macOS (Accelerate/libm) lands 1.8e-9 from the Linux/R value. The stopping rule
    # (DECISION-v1.1.0-TODO-325) guarantees only that the fit is within 1e-6 SE of the MLE, so platforms may
    # differ at this level; every other check holds at 1e-9 on all three.
    assert res["log_sigma"] == pytest.approx(R_LOG_SIGMA, abs=1e-8, rel=1e-8)
    assert res["neg_loglik"] == pytest.approx(R_NEG_LOGLIK, abs=ATOL, rel=RTOL)
    assert res["vcov"][0, 0] == pytest.approx(R_VCOV_00, abs=ATOL, rel=RTOL)
    assert res["vcov"][1, 1] == pytest.approx(R_VCOV_11, abs=ATOL, rel=RTOL)


def test_result_shape_and_types():
    X, y, group_id = _synthetic_data()
    res = fast_poisson_glmm(X, y, group_id, j_T=1)

    p = X.shape[1]
    total = p + 1
    assert res["b"].shape == (p,)
    assert res["vcov"].shape == (total, total)
    assert isinstance(res["converged"], bool)
    assert isinstance(res["neg_loglik"], float)


def test_estimate_only_omits_vcov_fields():
    X, y, group_id = _synthetic_data()
    res = fast_poisson_glmm(X, y, group_id, j_T=1, estimate_only=True)

    assert res["vcov"] is None
    assert res["fisher_information"] is None
    assert res["b"] == pytest.approx(R_B, abs=1e-6, rel=1e-6)
