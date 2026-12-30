"""Variance outputs of the OLS / logistic / probit / Poisson / NB kernels (v1.0.6-TODO-48).

Python had none of R's *_with_var_cpp twins: fast_ols(estimate_only=False)
returned only b and XtWX, and fast_logistic_regression / fast_probit_regression
returned ssq_b_j, ssq_b_2, dispersion and sigma2_hat fields that the C++ never
fills (always nan). The wrappers now compute the twins' numbers from the
returned information matrix (edi_kernels._variance) and drop the dead keys.

R references, computed 2026-11-19 with the installed EDI 1.0.4 on the data
built by _data() (written to CSV), via
    X = cbind(1, d$w, d$x)
    EDI:::fast_ols_with_var_cpp(X, d$yc)                         # and j = 3; fixed_idx = 3L, fixed_values = -0.3
    EDI:::fast_logistic_regression_with_var_cpp(X, d$yb)          # and j = 3; fixed_idx = 3L, fixed_values = 0.4
    EDI:::fast_probit_regression_with_var_cpp(X, d$yb)            # and j = 1
    EDI:::fast_poisson_regression_with_var_cpp(X, d$yp)           # and j = 3
    diag(EDI:::fast_neg_bin_with_var_cpp(X, d$yn)$vcov)
The two probit references were recomputed 2026-12-12 from the installed EDI (owner build of 2026-12-12 19:42,
which has DECISION-v1.1.0-TODO-311e: the variances invert the observed information).
"""
import numpy as np
import pytest

import edi_kernels as ek

RTOL = 1e-8

R_OLS_SIGMA2 = 0.571388204977042
R_OLS_SSQ2 = 0.0190571715622132
R_OLS_SSQ3 = 0.00462023698403732
R_OLS_FIXED_SIGMA2 = 0.566555984511067
R_OLS_FIXED_SSQ2 = 0.0188904468300439
R_LOGIT_SSQ2 = 0.140443231435037
R_LOGIT_SSQ3 = 0.0377295696578074
R_LOGIT_FIXED_SSQ2 = 0.138811540640593
R_PROBIT_SSQ2 = 0.0540081916612367  # observed information (DECISION-v1.1.0-TODO-311e); was 0.0540228517125502
R_PROBIT_SSQ1 = 0.0273856844525649  # was 0.0275260095285673 (expected information)
R_POIS_SSQ2 = 0.0238379665449047
R_POIS_SSQ3 = 0.0048733685481519
# Recomputed 2026-12-15 after DECISION-v1.1.0-TODO-325 (shared optimizers stop at Newton decrement <= 1e-6).
R_NB_VCOV_DIAG = np.array([0.018483754852009, 0.0354976242236974, 0.00817515379716564, 0.129329320274676])

FIX3 = np.array([3], dtype=np.int32)


def _data():
    rng = np.random.default_rng(87)
    n = 120
    w = rng.binomial(1, 0.5, n).astype(float)
    x = rng.normal(size=n)
    eta = -0.2 + 0.6 * w + 0.4 * x
    yc = 1 + 0.5 * w - 0.3 * x + rng.normal(scale=0.7, size=n)
    yb = (rng.random(n) < 1 / (1 + np.exp(-eta))).astype(float)
    yp = rng.poisson(np.exp(0.3 + 0.4 * w + 0.2 * x)).astype(float)
    yn = rng.negative_binomial(2, 2 / (2 + np.exp(0.3 + 0.4 * w + 0.2 * x))).astype(float)
    X = np.asfortranarray(np.column_stack([np.ones(n), w, x]))
    return X, yc, yb, yp, yn


def test_ols_matches_r_with_var():
    X, yc, *_ = _data()
    res = ek.fast_ols(X, yc, estimate_only=False)
    assert res["sigma2_hat"] == pytest.approx(R_OLS_SIGMA2, rel=RTOL)
    assert res["ssq_b_2"] == pytest.approx(R_OLS_SSQ2, rel=RTOL)
    assert res["vcov"][2, 2] == pytest.approx(R_OLS_SSQ3, rel=RTOL)
    assert np.allclose(res["vcov"], res["vcov"].T)


def test_ols_fixed_coefficient_has_nan_variance():
    X, yc, *_ = _data()
    res = ek.fast_ols(X, yc, fixed_idx=FIX3, fixed_values=np.array([-0.3]), estimate_only=False)
    assert res["sigma2_hat"] == pytest.approx(R_OLS_FIXED_SIGMA2, rel=RTOL)
    assert res["ssq_b_2"] == pytest.approx(R_OLS_FIXED_SSQ2, rel=RTOL)
    assert np.all(np.isnan(res["vcov"][2])) and np.all(np.isnan(res["vcov"][:, 2]))


def test_canonical_ols_converts_fixed_indices_before_variance_postprocessing():
    X, yc, *_ = _data()
    values = np.array([-0.3])
    with pytest.warns(DeprecationWarning, match="api='canonical'"):
        legacy = ek.fast_ols(X, yc, FIX3, values, estimate_only=False)
    fit = ek.fast_ols(X, yc, [2], values, estimate_only=False, api="canonical")
    for old, new in (("b", "coefficients"), ("XtWX", "design_crossproduct"), ("vcov", "covariance")):
        assert old not in fit
        np.testing.assert_array_equal(fit[new], legacy[old])
    assert fit["coefficients"][2] == -0.3
    assert np.all(np.isnan(fit["covariance"][2]))
    with pytest.raises(ValueError, match="fixed_idx"):
        ek.fast_ols(X, yc, fixed_idx=[-1], fixed_values=values, api="canonical")


def test_canonical_logit_information_and_covariance_are_distinct():
    X, _, yb, *_ = _data()
    with pytest.warns(DeprecationWarning, match="api='canonical'"):
        legacy = ek.fast_logistic_regression(X, yb, estimate_only=False)
    fit = ek.fast_logistic_regression(X, yb, estimate_only=False, api="canonical")
    np.testing.assert_array_equal(fit["coefficients"], legacy["b"])
    np.testing.assert_array_equal(fit["information"], legacy["XtWX"])
    np.testing.assert_array_equal(fit["covariance"], legacy["vcov"])
    np.testing.assert_allclose(fit["information"] @ fit["covariance"], np.eye(X.shape[1]), atol=1e-10)


def test_canonical_scalar_index_selects_the_same_coefficient():
    X, yc, *_ = _data()
    coef = np.linalg.lstsq(X, yc, rcond=None)[0]
    with pytest.warns(DeprecationWarning, match="api='canonical'"):
        legacy = ek.ols_hc2_post_fit(X, yc, coef, 3)
    fit = ek.ols_hc2_post_fit(X, yc, coef, j_treat=2, api="canonical")
    np.testing.assert_array_equal(fit["covariance"], legacy["vcov"])
    assert fit["beta_hat"] == legacy["beta_hat"] == pytest.approx(coef[2])
    assert fit["ssq_hat"] == legacy["ssq_hat"]


def test_api_argument_accepts_only_the_two_conventions():
    X, yc, *_ = _data()
    for bad in ("zero-based", None):
        with pytest.raises(ValueError, match="'legacy' or 'canonical'"):
            ek.fast_ols(X, yc, api=bad)


@pytest.mark.parametrize("bad, message", [
    (True, "zero-based integer"),
    (np.bool_(True), "zero-based integer"),
    (1.0, "zero-based integer"),
    ("1", "zero-based integer"),
    (-1, "nonnegative integer index"),
    (np.iinfo(np.int32).max, "nonnegative integer index"),
])
def test_canonical_scalar_index_rejects_invalid_values(bad, message):
    X, yc, *_ = _data()
    coef = np.linalg.lstsq(X, yc, rcond=None)[0]
    with pytest.raises(ValueError, match=f"j_treat must be a {message}"):
        ek.ols_hc2_post_fit(X, yc, coef, j_treat=bad, api="canonical")


def test_canonical_fixed_idx_none_means_nothing_is_fixed():
    X, yc, *_ = _data()
    fit = ek.fast_ols(X, yc, fixed_idx=None, api="canonical")
    np.testing.assert_array_equal(fit["coefficients"], ek.fast_ols(X, yc, api="canonical")["coefficients"])


def test_canonical_non_dict_result_is_returned_unchanged():
    x = np.array([-1.0, 0.0, 2.0])
    np.testing.assert_array_equal(ek.fast_pnorm(x, api="canonical"), ek.fast_pnorm(x))


def test_canonical_result_keeps_colliding_fields_and_shifts_output_indices():
    from edi_kernels._conventions import canonical_result

    out = canonical_result("any_kernel", {
        "XtWX": "working", "fisher_information": "expected", "vcov": "V", "covariance": "C",
        "information_param_idx": np.array([1, 3]),
    })
    # The first legacy field takes the canonical name; no value is dropped or overwritten.
    assert out["information"] == "working" and out["fisher_information"] == "expected"
    assert out["vcov"] == "V" and out["covariance"] == "C"
    np.testing.assert_array_equal(out["information_param_idx"], [0, 2])


def test_ols_estimate_only_adds_nothing():
    X, yc, *_ = _data()
    assert set(ek.fast_ols(X, yc)) == {"b", "XtWX"}


@pytest.mark.parametrize("kernel, y_idx, ssq2, other_j, other_ssq", [
    ("fast_logistic_regression", 2, R_LOGIT_SSQ2, 3, R_LOGIT_SSQ3),
    ("fast_probit_regression", 2, R_PROBIT_SSQ2, 1, R_PROBIT_SSQ1),
    ("fast_poisson_regression", 3, R_POIS_SSQ2, 3, R_POIS_SSQ3),
])
def test_glm_matches_r_with_var(kernel, y_idx, ssq2, other_j, other_ssq):
    data = _data()
    X, y = data[0], data[y_idx]
    res = getattr(ek, kernel)(X, y)
    assert res["ssq_b_2"] == pytest.approx(ssq2, rel=RTOL)
    assert res["vcov"][other_j - 1, other_j - 1] == pytest.approx(other_ssq, rel=RTOL)


@pytest.mark.parametrize("kernel, y_idx", [
    ("fast_logistic_regression", 2), ("fast_probit_regression", 2), ("fast_poisson_regression", 3),
    ("fast_neg_bin", 4),
])
@pytest.mark.parametrize("estimate_only", [False, True])
def test_no_always_nan_variance_fields(kernel, y_idx, estimate_only):
    data = _data()
    res = getattr(ek, kernel)(data[0], data[y_idx], estimate_only=estimate_only)
    for key in ("ssq_b_j", "sigma2_hat"):
        assert key not in res
    if kernel != "fast_neg_bin":  # NB's dispersion is theta, a real value
        assert "dispersion" not in res
    if estimate_only:
        assert "vcov" not in res and "ssq_b_2" not in res
    else:
        assert np.isfinite(res["ssq_b_2"]) and res["ssq_b_2"] > 0


def test_logistic_fixed_coefficient():
    X, _, yb, *_ = _data()
    res = ek.fast_logistic_regression(X, yb, fixed_idx=FIX3, fixed_values=np.array([0.4]))
    assert res["ssq_b_2"] == pytest.approx(R_LOGIT_FIXED_SSQ2, rel=RTOL)
    assert np.all(np.isnan(res["vcov"][2]))


def test_neg_bin_matches_r_with_var():
    X, *_, yn = _data()
    res = ek.fast_neg_bin(X, yn)
    assert res["dispersion_at_poisson_boundary"] is False
    assert res["vcov"].shape == (4, 4)
    assert np.diag(res["vcov"]) == pytest.approx(R_NB_VCOV_DIAG, rel=1e-6)
    assert res["ssq_b_2"] == pytest.approx(R_NB_VCOV_DIAG[1], rel=1e-6)


def test_singular_information_gives_nan_vcov_not_an_error():
    X, yc, *_ = _data()
    X_dup = np.asfortranarray(np.column_stack([X, X[:, 1]]))  # duplicated treatment column
    res = ek.fast_ols(X_dup, yc, estimate_only=False)
    assert np.all(np.isnan(res["vcov"]))
    assert np.isnan(res["ssq_b_2"])


def test_positional_arguments_are_bound_by_name():
    X, yc, *_ = _data()
    res = ek.fast_ols(X, yc, None, None, False)
    assert res["ssq_b_2"] == pytest.approx(R_OLS_SSQ2, rel=RTOL)


# Edge branches of edi_kernels._variance, called directly: the kernels never return these shapes
# on ordinary data, so the public-API tests above cannot reach them.
from edi_kernels import _variance as V  # noqa: E402


def test_inverse_on_free_with_every_coefficient_fixed_is_all_nan():
    vcov = V._inverse_on_free(np.eye(2), np.array([], dtype=int), 2)
    assert vcov.shape == (2, 2) and np.all(np.isnan(vcov))


def test_inverse_on_free_turns_a_linalg_error_into_nan(monkeypatch):
    def boom(_):
        raise np.linalg.LinAlgError("singular")
    monkeypatch.setattr(V.np.linalg, "inv", boom)
    vcov = V._inverse_on_free(np.eye(2), np.arange(2), 2)
    assert np.all(np.isnan(vcov))


@pytest.mark.parametrize("res", [{}, {"XtWX": np.eye(3)}], ids=["missing", "wrong_shape"])
def test_missing_or_misshaped_information_leaves_the_result_alone(res):
    X = np.column_stack([np.ones(4), [0, 1, 0, 1]])
    a = {"X": X, "y": np.arange(4.0), "estimate_only": False}
    assert "vcov" not in V.POST["fast_ols"](dict(res, b=np.zeros(2)), a)
    assert "vcov" not in V.POST["fast_logistic_regression"](dict(res), a)
    nb = {} if not res else {"XtWX": np.eye(4)}  # neg-bin expects (p + 1) x (p + 1)
    assert "vcov" not in V.POST["fast_neg_bin"](dict(nb), a)


def test_neg_bin_at_the_poisson_boundary_drops_log_theta():
    X = np.column_stack([np.ones(4), [0, 1, 0, 1]])
    info = np.diag([2.0, 4.0, 8.0])
    out = V.POST["fast_neg_bin"]({"XtWX": info, "dispersion_at_poisson_boundary": True},
                                 {"X": X, "estimate_only": False})
    np.testing.assert_allclose(np.diag(out["vcov"])[:2], [0.5, 0.25])
    assert np.all(np.isnan(out["vcov"][2, :])) and np.all(np.isnan(out["vcov"][:, 2]))
    assert out["ssq_b_2"] == pytest.approx(0.25)
