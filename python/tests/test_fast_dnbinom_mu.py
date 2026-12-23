"""Precision of edi_kernels.fast_dnbinom_mu from ordinary sizes to the Poisson limit (v1.0.7-TODO-278).

The kernel used to subtract terms of order size * log(size), so at size 1e15 and mean 3 the log density was wrong by
whole units. For integer counts the negative-binomial probability is a finite product, so the reference is computed
here in 180-digit decimal arithmetic instead of being stored. The R counterpart is
test-dnbinom-mu-kernel-large-size-precision.R.
"""
import math
from decimal import Decimal, localcontext

import numpy as np
import pytest

from edi_kernels import fast_dnbinom_mu

COUNTS = [*range(13), 50, 400]
# 1e4 is where the kernel changes formula: both sides of it are checked.
SIZES = [0.3, 2.5, 50.0, 1e3, 1e4, math.nextafter(1e4, math.inf), 1e5, 1e8, 1e12, 1e15, 1e100, math.inf]
MEANS = [1e-3, 0.7, 3.0, 60.0]


def _exact_log_density(x, size, mu):
    with localcontext() as ctx:
        ctx.prec = 180
        m = Decimal(mu)
        log_p = x * m.ln() - Decimal(math.factorial(x)).ln()
        if math.isinf(size):
            return float(log_p - m)
        s = Decimal(size)
        ratio = Decimal(1)
        for k in range(x):
            ratio *= (s + k) / (s + m)
        return float(log_p + ratio.ln() - s * (1 + m / s).ln())


@pytest.mark.parametrize("size", SIZES)
@pytest.mark.parametrize("mu", MEANS)
def test_log_density_matches_the_exact_value(size, mu):
    ref = np.array([_exact_log_density(x, size, mu) for x in COUNTS])
    x = np.array(COUNTS, dtype=float)
    # Absolute error, since the log density itself is as small as 0.001 here; the direct form used up to
    # size 1e4 rounds to about 1e-11.
    np.testing.assert_allclose(fast_dnbinom_mu(x, size, mu, return_log=True), ref, rtol=1e-12, atol=1e-10)
    np.testing.assert_allclose(fast_dnbinom_mu(x, size, mu), np.exp(ref), rtol=1e-9, atol=0.0)


def test_no_jump_where_the_formula_changes():
    x = np.array(COUNTS, dtype=float)
    for mu in MEANS:
        below = fast_dnbinom_mu(x, 1e4, mu, return_log=True)
        above = fast_dnbinom_mu(x, math.nextafter(1e4, math.inf), mu, return_log=True)
        np.testing.assert_allclose(above, below, rtol=0.0, atol=1e-10)
