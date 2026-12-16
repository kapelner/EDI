"""Parity test for edi_kernels.fast_clayton_weibull_aft_optim against an
R-generated fixture.

This does NOT re-verify the statistical correctness of the Clayton-copula
Weibull AFT fit itself -- that's the same
fast_clayton_weibull_aft_optim_internal object code the R package's own
test suite already exercises via fast_clayton_weibull_aft_optim_cpp. What
this test covers, which nothing on the R side can: the pybind11 binding
layer itself (argument marshaling, defaults, edi::to_py_dict field
conversion) and the EDI_CORE_ONLY compiled path (this extension links
fetched Eigen + LBFGSpp, not the R build's RcppEigen/RcppNumerical).

pair_idx and singleton_rows are 0-based row indices into X/y/dead in BOTH
the Python binding and the R export (confirmed directly: the R fixture
below was computed with 0-based pair_idx/singleton_rows and matches the
Python side to float precision -- there is no off-by-one index-base
mismatch between the two languages for this kernel).

warm_start_params has no default on either side (length p + 2: beta, then
log_sigma, then log_theta -- see ClaytonWeibullLikelihood::operator() in
R/EDI/src/fast_survival_models_optim.cpp) -- a zero vector is used here.

The expected values below were computed once via:
    EDI:::fast_clayton_weibull_aft_optim_cpp(X, y, dead, pair_idx, singleton_rows, warm_start_params)
in R, on the exact same synthetic dataset generated below with
numpy.random.default_rng(104) (see R/package_metadata/python_bindings_package_spec.md
"Testing"). Do not regenerate this fixture casually -- if it needs
updating, regenerate from R and update the comment with the date/EDI version.
"""
import numpy as np
import pytest

from edi_kernels import fast_clayton_weibull_aft_optim

ATOL = 1e-9
RTOL = 1e-9


def _synthetic_data():
    rng = np.random.default_rng(104)

    n_pairs = 30
    n_single = 20
    n_tot = 2 * n_pairs + n_single
    p = 1
    X = rng.normal(size=(n_tot, p))
    beta_true = np.array([0.3])
    sigma_true = 0.7
    eps = rng.gumbel(size=n_tot) * sigma_true
    log_y = 0.5 + X[:, 0] * beta_true[0] + eps
    y = np.exp(log_y)
    dead = rng.binomial(1, 0.85, n_tot).astype(float)

    pair_idx = np.column_stack(
        [np.arange(0, 2 * n_pairs, 2), np.arange(1, 2 * n_pairs, 2)]
    ).astype(np.int32)
    singleton_rows = np.arange(2 * n_pairs, n_tot).astype(np.int32)
    warm_start_params = np.zeros(p + 2)

    return X, y, dead, pair_idx, singleton_rows, warm_start_params


# Re-pinned 2026-12-15 from the installed R package after DECISION-v1.1.0-TODO-325 (the shared optimizers
# now stop at Newton decrement <= 1e-6, i.e. at the MLE; every re-fit's log-likelihood is equal or better).
# R reference, EDI 1.0.0, computed 2026-08-03 via:
#   EDI:::fast_clayton_weibull_aft_optim_cpp(X, y, dead, pair_idx, singleton_rows, warm_start_params)
# (pair_idx/singleton_rows passed 0-based, matching the Python/binding convention)
R_PARAMS = np.array([0.276882264063991, 0.592847762206661, 0.113353274197946])
R_NEG_LOGLIK = 207.431114195564


def test_matches_r_fixture():
    X, y, dead, pair_idx, singleton_rows, warm_start_params = _synthetic_data()
    res = fast_clayton_weibull_aft_optim(X, y, dead, pair_idx, singleton_rows, warm_start_params)

    # NOTE (2026-08-17): converged now derives from the shared LBFGS/Newton
    # machinery's gradient-norm-based redefinition (optimizer_diagnostics_
    # report.md TODO-4) -- re-verify against a fresh R run once compiled.
    assert res["converged"] is True
    assert res["params"] == pytest.approx(R_PARAMS, abs=ATOL, rel=RTOL)
    assert res["neg_loglik"] == pytest.approx(R_NEG_LOGLIK, abs=ATOL, rel=RTOL)


def test_result_shape_and_types():
    X, y, dead, pair_idx, singleton_rows, warm_start_params = _synthetic_data()
    res = fast_clayton_weibull_aft_optim(X, y, dead, pair_idx, singleton_rows, warm_start_params)

    assert res["params"].shape == (3,)  # beta (1) + log_sigma + log_theta
    assert isinstance(res["converged"], bool)
    assert isinstance(res["neg_loglik"], float)


def test_estimate_only_still_returns_params():
    X, y, dead, pair_idx, singleton_rows, warm_start_params = _synthetic_data()
    res = fast_clayton_weibull_aft_optim(
        X, y, dead, pair_idx, singleton_rows, warm_start_params, estimate_only=True
    )

    assert res["params"] == pytest.approx(R_PARAMS, abs=1e-6, rel=1e-6)


def test_log_theta_upper_bound_stops_a_flat_objective_start():
    X, y, dead, pair_idx, singleton_rows, warm_start_params = _synthetic_data()
    probe = fast_clayton_weibull_aft_optim(
        X, y, dead, pair_idx, singleton_rows, warm_start_params,
        estimate_only=True,
    )
    unsafe_start = probe["params"].copy()
    unsafe_start[-1] = 20.0
    # Native fixed-parameter indices follow the R kernel contract and are
    # therefore one-based even at the Python binding boundary.
    fixed_idx = np.arange(1, unsafe_start.size, dtype=np.int32)
    res = fast_clayton_weibull_aft_optim(
        X, y, dead, pair_idx, singleton_rows, unsafe_start,
        estimate_only=True, maxit=20,
        fixed_idx=fixed_idx, fixed_values=unsafe_start[:-1],
    )

    # The start lies on the flat region above the bound, so the fit stops there at once without running to
    # maxit. It is not converged: the bound is far from the optimum on this data, and under
    # DECISION-v1.1.0-TODO-325 a point with no positive-definite curvature gets no converged verdict.
    assert res["converged"] is False
    assert res["hit_iteration_cap"] is False
    assert res["niter"] < 20
    assert res["log_theta_at_upper_bound"] is True
    assert res["params"][-1] == pytest.approx(6.0, abs=0.0, rel=0.0)
