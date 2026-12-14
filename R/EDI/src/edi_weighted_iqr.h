#ifndef EDI_WEIGHTED_IQR_H
#define EDI_WEIGHTED_IQR_H

// Weighted interquartile range used by the KK quantile-regression IQR
// standard-error fallback (R: kk_quantile_weighted_iqr()). Pure numerics, no
// R/Rcpp API, so it builds under EDI_CORE_ONLY.
//
// Reproduces the former R implementation bit for bit:
//   ok = is.finite(x) & is.finite(w) & w > 0; n < 2 -> NA
//   o = order(x)                  (stable: tied x keep their input order)
//   S = cumsum(w)                 (R accumulates in long double)
//   denom = S[n] - w[1]/2 - w[n]/2   (NA unless finite and > 0)
//   p = (S - w/2 - w[1]/2) / denom
//   q = approx(p, x, xout = c(.25, .75), ties = "ordered", rule = 2)$y
//   q[2] - q[1]
// approx(ties = "ordered") neither sorts nor collapses tied p; it runs the
// bisection of R's C approx1() directly, so this file copies that routine:
// below p[1] -> x[1], above p[n] -> x[n] (rule = 2), an exact hit on the
// bracketing p[j] (then p[i]) returns that x, otherwise linear interpolation.

#include <algorithm>
#include <cmath>
#include <cstddef>
#include <limits>
#include <numeric>
#include <vector>

namespace edi_weighted_iqr {

// R's approx1() for method = "linear", given ylow/yhigh from rule = 2.
inline double approx1_linear(double v, const double* x, const double* y, std::size_t n) {
    std::size_t i = 0, j = n - 1;
    if (v < x[i]) return y[0];
    if (v > x[j]) return y[n - 1];
    while (i + 1 < j) {
        const std::size_t ij = (i + j) / 2;
        if (v < x[ij]) j = ij; else i = ij;
    }
    if (v == x[j]) return y[j];
    if (v == x[i]) return y[i];
    return y[i] + (y[j] - y[i]) * ((v - x[i]) / (x[j] - x[i]));
}

// Returns q(0.75) - q(0.25), or NaN (R's NA) when undefined.
inline double weighted_iqr(const double* x_in, const double* w_in, std::size_t len) {
    const double na = std::numeric_limits<double>::quiet_NaN();
    std::vector<double> xs, ws;
    xs.reserve(len);
    ws.reserve(len);
    for (std::size_t k = 0; k < len; ++k) {
        const double xk = x_in[k], wk = w_in[k];
        if (std::isfinite(xk) && std::isfinite(wk) && wk > 0) {
            xs.push_back(xk);
            ws.push_back(wk);
        }
    }
    const std::size_t n = xs.size();
    if (n < 2) return na;
    std::vector<std::size_t> o(n);
    std::iota(o.begin(), o.end(), std::size_t(0));
    std::stable_sort(o.begin(), o.end(),
                     [&xs](std::size_t a, std::size_t b) { return xs[a] < xs[b]; });
    std::vector<double> x(n), w(n), S(n);
    long double acc = 0.0L;
    for (std::size_t k = 0; k < n; ++k) {
        x[k] = xs[o[k]];
        w[k] = ws[o[k]];
        acc += w[k];
        S[k] = static_cast<double>(acc);
    }
    const double w1h = w[0] / 2;
    const double denom = S[n - 1] - w1h - w[n - 1] / 2;
    if (!std::isfinite(denom) || denom <= 0) return na;
    std::vector<double> p(n);
    for (std::size_t k = 0; k < n; ++k) p[k] = (S[k] - w[k] / 2 - w1h) / denom;
    const double q25 = approx1_linear(0.25, p.data(), x.data(), n);
    const double q75 = approx1_linear(0.75, p.data(), x.data(), n);
    return q75 - q25;
}

}  // namespace edi_weighted_iqr

#endif
