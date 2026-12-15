"""Parity test for edi_kernels.fast_hurdle_negbin against an R-generated fixture.

This does NOT re-verify the statistical correctness of the hurdle negative
binomial fit itself -- that's the same fast_hurdle_negbin_internal object
code the R package's own test suite already exercises via
fast_hurdle_negbin_cpp. What this test covers, which nothing on the R side
can: the pybind11 binding layer itself (argument marshaling, defaults,
edi::to_py_dict field conversion) and the EDI_CORE_ONLY compiled path (this
extension links fetched Eigen + LBFGSpp, not the R build's RcppEigen/
RcppNumerical).

X_hurdle is the design matrix for the hurdle (zero/positive) part, fit as
an INDEPENDENT logistic regression -- structurally different from
statsmodels' HurdleCountModel, which uses a censored-count likelihood for
the same split (see python_bindings_package_spec.md's TODO-4 status note).
This kernel's own result shape reflects that split explicitly: "b"/
"converged" describe the truncated-NegBin count part, "hurdle_b"/
"hurdle_converged" describe the logistic hurdle part, "theta_hat" is the
count part's dispersion -- there is no single unified "params"/"neg_loglik"
pair the way most other kernels in this suite have.

The expected values below were computed once via:
    EDI:::fast_hurdle_negbin_cpp(X, y, X_hurdle)
in R, on the exact same synthetic dataset generated below with
numpy.random.default_rng(81). Do not regenerate this fixture casually -- if
it needs updating, regenerate from R and update the comment with the
date/EDI version.
"""
import numpy as np
import pytest

from edi_kernels import fast_hurdle_negbin

ATOL = 1e-9
RTOL = 1e-9


def _synthetic_data():
    rng = np.random.default_rng(81)
    n = 300
    X = np.column_stack([
        np.ones(n),
        rng.binomial(1, 0.5, n).astype(float),
        rng.normal(size=n),
    ])
    X_hurdle = X.copy()
    mu = np.exp(0.6 + 0.3 * X[:, 1] - 0.2 * X[:, 2])
    r = 4.0
    p_nb = r / (r + mu)
    y_count = rng.negative_binomial(r, p_nb).astype(float)
    zero_p = 1.0 / (1.0 + np.exp(-(0.1 - 0.4 * X_hurdle[:, 1])))
    is_zero = rng.binomial(1, zero_p, n)
    y = np.where(is_zero == 1, 0.0, y_count)
    return X, y, X_hurdle


# Re-pinned 2026-12-15 from the installed R package after DECISION-v1.1.0-TODO-325 (the shared optimizers
# now stop at Newton decrement <= 1e-6, i.e. at the MLE; every re-fit's log-likelihood is equal or better).
# R reference, EDI 1.0.0, computed 2026-08-04 via:
#   EDI:::fast_hurdle_negbin_cpp(X, y, X_hurdle)
R_B = np.array([0.444389379421926, 0.483441754349889, -0.257047671962814])
R_HURDLE_B = np.array([-0.559786163693934, 0.653845209813157, -0.142486350222408])
R_THETA_HAT = 2.62144030868504


def test_matches_r_fixture():
    X, y, X_hurdle = _synthetic_data()
    res = fast_hurdle_negbin(X, y, X_hurdle)

    # NOTE (2026-08-17): converged/hurdle_converged now derive from the
    # shared LBFGS/Newton machinery's gradient-norm-based redefinition
    # (optimizer_diagnostics_report.md TODO-4) -- re-verify against a fresh R
    # run once compiled. Separately, this fitter has a known unrelated
    # heap-corruption bug tracked in bootstrap_calibrated_lr_report.md
    # TODO-1 (not touched by this change).
    assert res["converged"] is True
    assert res["hurdle_converged"] is True
    assert res["b"] == pytest.approx(R_B, abs=ATOL, rel=RTOL)
    assert res["hurdle_b"] == pytest.approx(R_HURDLE_B, abs=ATOL, rel=RTOL)
    assert res["theta_hat"] == pytest.approx(R_THETA_HAT, abs=ATOL, rel=RTOL)


def test_result_shape_and_types():
    X, y, X_hurdle = _synthetic_data()
    res = fast_hurdle_negbin(X, y, X_hurdle)

    p = X.shape[1]
    assert res["b"].shape == (p,)
    assert res["hurdle_b"].shape == (p,)
    assert isinstance(res["converged"], bool)
    assert isinstance(res["hurdle_converged"], bool)
    assert isinstance(res["dispersion_at_poisson_boundary"], bool)
