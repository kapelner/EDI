"""pnorm_fast / dnorm_fast were renamed fast_pnorm / fast_dnorm in edi_kernels 1.0.6 to match the
other fast_* utilities. The old names stay as deprecated aliases: same result, plus a
DeprecationWarning that names the replacement. They are not in __all__."""
import numpy as np
import pytest
import scipy.stats

import edi_kernels

Z = np.array([-9.0, -2.5, -0.3, 0.0, 0.7, 3.1, 9.0])


def test_new_names_match_scipy():
    np.testing.assert_allclose(edi_kernels.fast_pnorm(Z), np.clip(scipy.stats.norm.cdf(Z), 6e-16, 1 - 6e-16),
                               rtol=1e-9, atol=1e-15)
    np.testing.assert_allclose(edi_kernels.fast_dnorm(Z), scipy.stats.norm.pdf(Z), rtol=1e-9, atol=0)


@pytest.mark.parametrize("old, new", [("pnorm_fast", "fast_pnorm"), ("dnorm_fast", "fast_dnorm")])
def test_old_name_warns_and_returns_the_same_values(old, new):
    with pytest.warns(DeprecationWarning, match=rf"edi_kernels\.{old}\(\) is deprecated.*edi_kernels\.{new}\(\)"):
        got = getattr(edi_kernels, old)(Z)
    np.testing.assert_array_equal(got, getattr(edi_kernels, new)(Z))
    assert getattr(edi_kernels, old).__name__ == old


@pytest.mark.parametrize("old", ["pnorm_fast", "dnorm_fast"])
def test_old_names_are_not_exported(old):
    assert old not in edi_kernels.__all__


def test_alias_still_checks_inputs():
    with pytest.warns(DeprecationWarning), pytest.raises(ValueError):
        edi_kernels.pnorm_fast("not numeric")
