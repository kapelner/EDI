"""Parity test for edi_kernels.fast_zinb against an R-generated fixture.

This does NOT re-verify the statistical correctness of the zero-inflated
negative binomial fit itself -- that's the same fast_zinb_internal object
code the R package's own test suite already exercises via fast_zinb_cpp.
What this test covers, which nothing on the R side can: the pybind11
binding layer itself (argument marshaling, defaults, edi::to_py_dict field
conversion) and the EDI_CORE_ONLY compiled path (this extension links
fetched Eigen + LBFGSpp, not the R build's RcppEigen/RcppNumerical).

Xc is the conditional (count-model) design matrix, Xz is the zero-inflation
design matrix (here the same matrix, both with an intercept column).
Returned 'params' packs [beta_cond, beta_zi, log_theta].

The expected values below were computed once via:
    EDI:::fast_zinb_cpp(Xc, Xz, y)
in R, on the exact same synthetic dataset generated below with
numpy.random.default_rng(61). Do not regenerate this fixture casually -- if
it needs updating, regenerate from R and update the comment with the
date/EDI version.
"""
import numpy as np
import pytest

from edi_kernels import fast_zinb, fast_zinb_with_var

ATOL = 1e-9
RTOL = 1e-9


def _synthetic_data():
    rng = np.random.default_rng(61)
    n = 300
    X = np.column_stack([
        np.ones(n),
        rng.binomial(1, 0.5, n).astype(float),
        rng.normal(size=n),
    ])
    Xz = X.copy()
    mu = np.exp(0.5 + 0.3 * X[:, 1] - 0.2 * X[:, 2])
    r = 5.0
    p_nb = r / (r + mu)
    y_count = rng.negative_binomial(r, p_nb).astype(float)
    infl_p = 1.0 / (1.0 + np.exp(-(0.2 - 0.5 * Xz[:, 1])))
    zero_infl = rng.binomial(1, infl_p, n)
    y = np.where(zero_infl == 1, 0.0, y_count)
    return X, Xz, y


# Re-pinned 2026-12-15 from the installed R package after DECISION-v1.1.0-TODO-325 (the shared optimizers
# now stop at Newton decrement <= 1e-6, i.e. at the MLE; every re-fit's log-likelihood is equal or better).
# R reference, EDI 1.0.0, computed 2026-08-04 via:
#   EDI:::fast_zinb_cpp(Xc, Xz, y)
# params = [beta_cond (3), beta_zi (3), log_theta]
R_PARAMS = np.array([0.54840861966776, 0.45272843043852, -0.0943452465611393, 0.209776074606925,
                     -0.349704775103203, -0.111977056602113, 2.93280398742844])
R_NEG_LOGLIK = 413.74139922111


def test_matches_r_fixture():
    Xc, Xz, y = _synthetic_data()
    res = fast_zinb(Xc, Xz, y)

    # NOTE (2026-08-17): converged now derives from the shared LBFGS/Newton
    # machinery's gradient-norm-based redefinition (optimizer_diagnostics_
    # report.md TODO-4) -- re-verify against a fresh R run once compiled.
    assert res["converged"] is True
    assert res["params"] == pytest.approx(R_PARAMS, abs=ATOL, rel=RTOL)
    assert res["neg_loglik"] == pytest.approx(R_NEG_LOGLIK, abs=ATOL, rel=RTOL)


def test_result_shape_and_types():
    Xc, Xz, y = _synthetic_data()
    res = fast_zinb(Xc, Xz, y)

    assert res["params"].shape == (7,)  # 3 + 3 + 1
    assert isinstance(res["converged"], bool)
    assert isinstance(res["neg_loglik"], float)
    assert isinstance(res["dispersion_at_poisson_boundary"], bool)


def test_with_var_rejects_a_duplicated_information_column():
    # The kernel keeps information_invertible False on a singular block but now
    # returns the pseudo-inverse covariance of the identified coordinates, so
    # only the unidentified ones are NaN: the duplicated count column and its
    # copy, plus the zero-inflation block when the fit sits on that boundary.
    # Mirrors R's test-information-inverse-guard.R.
    Xc, Xz, y = _synthetic_data()
    Xc_singular = np.column_stack([Xc, Xc[:, -1]])
    res = fast_zinb_with_var(Xc_singular, Xz, y)

    assert res["information_invertible"] is False
    assert res["covariance_type"] == "pseudo_inverse_identified_coordinates"
    vcov = res["vcov"]
    n_cond = Xc_singular.shape[1]
    unidentified = {n_cond - 2, n_cond - 1}
    if res["zero_inflation_at_boundary"]:
        unidentified |= set(range(n_cond, n_cond + Xz.shape[1]))
    identified = sorted(set(range(vcov.shape[0])) - unidentified)

    for i in unidentified:
        assert np.isnan(vcov[i, :]).all()
        assert np.isnan(vcov[:, i]).all()
    assert np.isfinite(vcov[np.ix_(identified, identified)]).all()
