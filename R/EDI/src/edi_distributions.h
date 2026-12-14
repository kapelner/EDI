#ifndef EDI_DISTRIBUTIONS_H
#define EDI_DISTRIBUTIONS_H

// EDI-native, full-precision deterministic distribution functions.
//
// Pure C++ (no Rcpp / R API), so it compiles under EDI_CORE_ONLY and is shared by the R package and the Python
// core. These replace the calls into R's nmath library (R::qnorm, R::pnorm, R::pchisq, R::dbinom, R::dchisq) in
// kernels whose outputs are reported (p-values, critical values, CIs). Each function is implemented from the
// published algorithm cited at it, not from R's source; the golden tests in
// R/package_tests/testthat_bulk/test-edi-native-distribution-functions-match-r-nmath.R check them against R's nmath
// to 1e-14 relative.
//
// Not a replacement for the fast_* approximations (fast_erfc.h, fast_gamma_functions.h): those trade accuracy for
// speed inside optimizers and heuristics. Use the edi_* functions here wherever the value is reported.
//
// Random draws (R::rbinom, R::rbeta, ...) deliberately stay on R's RNG for seeded reproducibility; nothing here
// draws random numbers.

#include <algorithm>
#include <cmath>
#include <limits>

namespace edi_dist_detail {

constexpr double kLnSqrt2Pi = 0.918938533204672741780329736406;  // log(sqrt(2*pi))
constexpr double kLn2Pi     = 1.837877066409345483560659472811;  // log(2*pi)
constexpr double k1Sqrt2Pi  = 0.398942280401432677939946059934;  // 1/sqrt(2*pi)
constexpr double kSqrt32    = 5.656854249492380195206754896838;  // sqrt(32)

// Cody's rational Chebyshev approximation to the normal CDF, returning both tails (and their logs on request)
// without cancellation. W. J. Cody (1969), "Rational Chebyshev approximations for the error function",
// Mathematics of Computation 23(107), 631-637; coefficients from Cody's ANORM routine in the public-domain SPECFUN
// package (W. J. Cody (1993), "Algorithm 715: SPECFUN", ACM TOMS 19(1), 22-32). Three ranges: |x| <= 0.67448975,
// |x| <= sqrt(32), and beyond, where the asymptotic series in 1/x^2 is used. In the two outer ranges
// exp(-x^2/2) is evaluated as exp(-xs^2/2) * exp(-(x - xs)(x + xs)/2) with xs = x rounded down to a multiple of
// 1/16, so the large exponent is formed exactly.
struct NormalTails {
    double lower;      // P(Z <= x)
    double upper;      // P(Z > x)
    double log_lower;  // log P(Z <= x), only when want_log
    double log_upper;  // log P(Z > x), only when want_log
};

inline NormalTails normal_tails(double x, bool want_log) {
    static constexpr double a[5] = {
        2.2352520354606839287, 161.02823106855587881, 1067.6894854603709582,
        18154.981253343561249, 0.065682337918207449113};
    static constexpr double b[4] = {
        47.20258190468824187, 976.09855173777669322, 10260.932208618978205, 45507.789335026729956};
    static constexpr double c[9] = {
        0.39894151208813466764, 8.8831497943883759412, 93.506656132177855979,
        597.27027639480026226, 2494.5375852903726711, 6848.1904505362823326,
        11602.651437647350124, 9842.7148383839780218, 1.0765576773720192317e-8};
    static constexpr double d[8] = {
        22.266688044328115691, 235.38790178262499861, 1519.377599407554805,
        6485.558298266760755, 18615.571640885098091, 34900.952721145977266,
        38912.003286093271411, 19685.429676859990727};
    static constexpr double p[6] = {
        0.21589853405795699, 0.1274011611602473639, 0.022235277870649807,
        0.001421619193227893466, 2.9112874951168792e-5, 0.02307344176494017303};
    static constexpr double q[5] = {
        1.28426009614491121, 0.468238212480865118, 0.0659881378689285515,
        0.00378239633202758244, 7.29751555083966205e-5};

    NormalTails out{0.0, 0.0, 0.0, 0.0};
    const double y = std::fabs(x);

    if (y <= 0.67448975) {
        // Central range: Phi(x) = 1/2 + x R(x^2).
        double xsq = 0.0;
        if (y > 0.5 * std::numeric_limits<double>::epsilon()) xsq = x * x;
        double xnum = a[4] * xsq, xden = xsq;
        for (int i = 0; i < 3; ++i) {
            xnum = (xnum + a[i]) * xsq;
            xden = (xden + b[i]) * xsq;
        }
        const double temp = x * (xnum + a[3]) / (xden + b[3]);
        out.lower = 0.5 + temp;
        out.upper = 0.5 - temp;
        if (want_log) {
            out.log_lower = std::log(out.lower);
            out.log_upper = std::log(out.upper);
        }
        return out;
    }

    double small_tail;      // the tail on the far side of zero from x: Phi(-|x|)
    double log_small_tail;  // its log, computed without forming small_tail when it underflows
    if (y <= kSqrt32) {
        double xnum = c[8] * y, xden = y;
        for (int i = 0; i < 7; ++i) {
            xnum = (xnum + c[i]) * y;
            xden = (xden + d[i]) * y;
        }
        const double temp = (xnum + c[7]) / (xden + d[7]);
        const double xs = std::trunc(y * 16.0) / 16.0;
        const double del = (y - xs) * (y + xs);
        small_tail = std::exp(-xs * xs * 0.5) * std::exp(-del * 0.5) * temp;
        log_small_tail = want_log ? (-xs * xs * 0.5) + (-del * 0.5) + std::log(temp) : 0.0;
    } else if (std::isnan(x)) {
        const double nan = std::numeric_limits<double>::quiet_NaN();
        return NormalTails{nan, nan, nan, nan};
    } else {
        // Far tails: Phi(-y) = phi(y)/y * (1 - R(1/y^2)/y^2 ...) via Cody's asymptotic rational fit.
        const double xsq0 = 1.0 / (x * x);
        double xnum = p[5] * xsq0, xden = xsq0;
        for (int i = 0; i < 4; ++i) {
            xnum = (xnum + p[i]) * xsq0;
            xden = (xden + q[i]) * xsq0;
        }
        double temp = xsq0 * (xnum + p[4]) / (xden + q[4]);
        temp = (k1Sqrt2Pi - temp) / y;
        if (std::isinf(y)) {
            small_tail = 0.0;
            log_small_tail = -std::numeric_limits<double>::infinity();
        } else {
            const double xs = std::trunc(y * 16.0) / 16.0;
            const double del = (y - xs) * (y + xs);
            small_tail = std::exp(-xs * xs * 0.5) * std::exp(-del * 0.5) * temp;
            log_small_tail = want_log ? (-xs * xs * 0.5) + (-del * 0.5) + std::log(temp) : 0.0;
        }
    }
    const double big_tail = 1.0 - small_tail;
    if (x > 0.0) {
        out.upper = small_tail;
        out.lower = big_tail;
        if (want_log) {
            out.log_upper = log_small_tail;
            out.log_lower = std::log1p(-small_tail);
        }
    } else {
        out.lower = small_tail;
        out.upper = big_tail;
        if (want_log) {
            out.log_lower = log_small_tail;
            out.log_upper = std::log1p(-small_tail);
        }
    }
    return out;
}

// Loader's Stirling-formula error: stirlerr(n) = log(n!) - log(sqrt(2*pi*n) * (n/e)^n).
// C. Loader (2000), "Fast and Accurate Computation of Binomial Probabilities". Integer n <= 15 come from a table
// (values computed for EDI as sum(log k) - (n + 1/2) log n + n - log sqrt(2*pi) in 64-bit-mantissa arithmetic,
// rounded to double); larger n use the Stirling series 1/(12n) - 1/(360n^3) + 1/(1260n^5) - ..., truncated with
// Loader's cutoffs. Non-integer n <= 15 (unused by the integer binomial below) fall back to lgamma.
inline double stirlerr(double n) {
    static constexpr double S0 = 1.0 / 12.0;
    static constexpr double S1 = 1.0 / 360.0;
    static constexpr double S2 = 1.0 / 1260.0;
    static constexpr double S3 = 1.0 / 1680.0;
    static constexpr double S4 = 1.0 / 1188.0;
    static constexpr double table[16] = {
        0.0,
        8.106146679532725819696e-02, 4.134069595540929405392e-02, 2.767792568499833938704e-02,
        2.079067210376509266005e-02, 1.664469118982119243437e-02, 1.387612882307074773118e-02,
        1.189670994589176925655e-02, 1.041126526197209593112e-02, 9.255462182712733451139e-03,
        8.330563433362871389020e-03, 7.573675487951841186606e-03, 6.942840107209530514220e-03,
        6.408994188004207739461e-03, 5.951370112758848959344e-03, 5.554733551962799914092e-03};
    if (n <= 15.0) {
        const double r = std::nearbyint(n);
        if (r == n && n >= 0.0) return table[static_cast<int>(r)];
        return std::lgamma(n + 1.0) - (n + 0.5) * std::log(n) + n - kLnSqrt2Pi;
    }
    const double nn = n * n;
    if (n > 500.0) return (S0 - S1 / nn) / n;
    if (n > 80.0) return (S0 - (S1 - S2 / nn) / nn) / n;
    if (n > 35.0) return (S0 - (S1 - (S2 - S3 / nn) / nn) / nn) / n;
    return (S0 - (S1 - (S2 - (S3 - S4 / nn) / nn) / nn) / nn) / n;
}

// Loader's deviance term bd0(x, M) = x log(x/M) + M - x, evaluated by its series in v = (x - M)/(x + M) when x is
// near M (where the direct formula cancels). Loader (2000), same reference as stirlerr.
inline double bd0(double x, double np) {
    if (std::fabs(x - np) < 0.1 * (x + np)) {
        double v = (x - np) / (x + np);
        double s = (x - np) * v;
        double ej = 2.0 * x * v;
        v = v * v;
        for (int j = 1; j < 1000; ++j) {
            ej *= v;
            const double s1 = s + ej / static_cast<double>(2 * j + 1);
            if (s1 == s) return s1;
            s = s1;
        }
        return s;
    }
    // Direct form, written as x log1p((x - M)/M) + (M - x) with a fused multiply-add: x - M is exact when x and M
    // are within a factor of 2 (Sterbenz), and the fma removes the rounding of the product before the cancelling
    // addition, roughly halving the error of the textbook x log(x/M) + M - x in the moderate-deviation range.
    return std::fma(x, std::log1p((x - np) / np), np - x);
}

}  // namespace edi_dist_detail

// Standard normal density phi(x) (or its log).
inline double edi_dnorm(double x, bool log_p = false) {
    if (std::isnan(x)) return x;
    if (log_p) return -0.5 * x * x - edi_dist_detail::kLnSqrt2Pi;
    if (!std::isfinite(x)) return 0.0;
    const double ax = std::fabs(x);
    if (ax < 5.0) return edi_dist_detail::k1Sqrt2Pi * std::exp(-0.5 * x * x);
    if (ax > 40.0) return 0.0;  // phi(40) ~ 1e-348 underflows
    // Far out, the rounding of x*x is amplified by x^2/2 inside exp(). Split x = x1 + x2 with x1 on a 2^-16 grid so
    // x1*x1 is exact, and use exp(-x^2/2) = exp(-x1^2/2) * exp(-(x1 + x2/2) x2) (Loader's device; C. Loader (2000),
    // as for edi_dbinom).
    const double x1 = std::ldexp(std::nearbyint(std::ldexp(ax, 16)), -16);
    const double x2 = ax - x1;
    return edi_dist_detail::k1Sqrt2Pi * (std::exp(-0.5 * x1 * x1) * std::exp((-0.5 * x2 - x1) * x2));
}

// Standard normal CDF at full double precision, either tail, optionally on the log scale. Both tails are accurate
// far out (P(Z > 37) ~ 6e-300 is returned to full relative precision; the log scale stays finite past underflow).
// Cody (1969/1993) rational approximations; see edi_dist_detail::normal_tails.
inline double edi_pnorm(double x, bool lower_tail = true, bool log_p = false) {
    if (std::isnan(x)) return x;
    const edi_dist_detail::NormalTails t = edi_dist_detail::normal_tails(x, log_p);
    if (log_p) return lower_tail ? t.log_lower : t.log_upper;
    return lower_tail ? t.lower : t.upper;
}

// Standard normal quantile (inverse CDF) at full double precision: Wichura's algorithm AS 241 (PPND16).
// M. J. Wichura (1988), "Algorithm AS 241: The percentage points of the normal distribution", Applied Statistics
// 37(3), 477-484; about 1e-16 relative accuracy. p is a probability for the lower tail (or the upper tail when
// lower_tail = false), or its log when log_p = true; the tail actually given is used directly, so
// edi_qnorm(1e-300, false) is accurate where edi_qnorm(1 - 1e-300) cannot be. Edge cases: p = 0 / 1 give -Inf /
// +Inf (mirrored for the upper tail); NaN or p outside [0, 1] (log_p: p > 0) give NaN.
// Beyond AS 241's range (log tail probability below about -729, i.e. only reachable with log_p = true) the AS 241
// value is polished by Newton steps on the log-CDF.
inline double edi_qnorm(double p, bool lower_tail = true, bool log_p = false) {
    const double inf = std::numeric_limits<double>::infinity();
    const double nan = std::numeric_limits<double>::quiet_NaN();
    if (std::isnan(p)) return p;
    // Boundaries: the probability of the requested tail being 0 or 1.
    double left_edge, right_edge;
    if (log_p) {
        if (p > 0.0) return nan;
        left_edge = -inf;  // log 0
        right_edge = 0.0;  // log 1
    } else {
        if (p < 0.0 || p > 1.0) return nan;
        left_edge = 0.0;
        right_edge = 1.0;
    }
    if (p == left_edge) return lower_tail ? -inf : inf;
    if (p == right_edge) return lower_tail ? inf : -inf;

    // Lower- and upper-tail probabilities, each formed as accurately as the input allows.
    const double given = log_p ? std::exp(p) : p;
    const double other = log_p ? -std::expm1(p) : (0.5 - p) + 0.5;
    const double p_lower = lower_tail ? given : other;
    const double q = p_lower - 0.5;

    if (std::fabs(q) <= 0.425) {
        const double r = 0.180625 - q * q;
        return q * (((((((r * 2509.0809287301226727 + 33430.575583588128105) * r + 67265.770927008700853) * r +
                        45921.953931549871457) * r + 13731.693765509461125) * r + 1971.5909503065514427) * r +
                     133.14166789178437745) * r + 3.387132872796366608) /
               (((((((r * 5226.495278852545925 + 28729.085735721942674) * r + 39307.89580009271061) * r +
                    21213.794301586595867) * r + 5394.1960214247511077) * r + 687.1870074920579083) * r +
                 42.313330701600911252) * r + 1.0);
    }

    // Tails: r = sqrt(-log(smaller tail probability)), using the given log directly when it is that tail.
    const bool given_is_small_tail = lower_tail ? (q < 0.0) : (q > 0.0);
    double log_small;
    if (given_is_small_tail) {
        log_small = log_p ? p : std::log(p);
    } else {
        log_small = log_p ? std::log(-std::expm1(p)) : std::log(other);
    }
    double r = std::sqrt(-log_small);
    double val;
    if (r <= 5.0) {
        r -= 1.6;
        val = (((((((r * 7.7454501427834140764e-4 + 0.0227238449892691845833) * r + 0.24178072517745061177) * r +
                   1.27045825245236838258) * r + 3.64784832476320460504) * r + 5.7694972214606914055) * r +
                4.6303378461565452959) * r + 1.42343711074968357734) /
              (((((((r * 1.05075007164441684324e-9 + 5.475938084995344946e-4) * r + 0.0151986665636164571966) * r +
                   0.14810397642748007459) * r + 0.68976733498510000455) * r + 1.6763848301838038494) * r +
                2.05319162663775882187) * r + 1.0);
    } else {
        const double r5 = r - 5.0;
        val = (((((((r5 * 2.01033439929228813265e-7 + 2.71155556874348757815e-5) * r5 + 0.0012426609473880784386) *
                       r5 + 0.026532189526576123093) * r5 + 0.29656057182850489123) * r5 +
                 1.7848265399172913358) * r5 + 5.4637849111641143699) * r5 + 6.6579046435011037772) /
              (((((((r5 * 2.04426310338993978564e-15 + 1.4215117583164458887e-7) * r5 + 1.8463183175100546818e-5) *
                       r5 + 7.868691311456132591e-4) * r5 + 0.0148753612908506148525) * r5 +
                 0.13692988092273580531) * r5 + 0.59983220655588793769) * r5 + 1.0);
        if (r > 27.0) {
            // Outside AS 241's fitted range: Newton on g(z) = log Phi(-z) - log_small for z = |quantile| > 0,
            // g'(z) = -phi(z)/Phi(-z) = -exp(log phi(z) - log Phi(-z)).
            for (int it = 0; it < 4; ++it) {
                const double lt = edi_pnorm(-val, true, true);
                const double step = (lt - log_small) / std::exp(edi_dnorm(val, true) - lt);
                val += step;
                if (std::fabs(step) <= 1e-16 * val) break;
            }
        }
    }
    return (q < 0.0) ? -val : val;
}

// Upper tail P(X > x) of the chi-square distribution with 4 degrees of freedom: exp(-x/2) (1 + x/2), exact in
// closed form (the Gamma(2, 2) survival function).
inline double edi_pchisq_upper_df4(double x) {
    if (std::isnan(x)) return x;
    if (x <= 0.0) return 1.0;
    if (std::isinf(x)) return 0.0;
    const double h = 0.5 * x;
    return std::exp(-h) * (1.0 + h);
}

// Density of the chi-square distribution with 1 degree of freedom: exp(-x/2) / sqrt(2*pi*x), x > 0 (+Inf at 0,
// 0 for x < 0).
inline double edi_dchisq_df1(double x) {
    if (std::isnan(x)) return x;
    if (x < 0.0) return 0.0;
    if (x == 0.0) return std::numeric_limits<double>::infinity();
    if (std::isinf(x)) return 0.0;
    return edi_dist_detail::k1Sqrt2Pi * std::exp(-0.5 * x) / std::sqrt(x);
}

namespace edi_dist_detail {

// Loader's binomial density with p and q = 1 - p passed separately (q keeps its low bits when p is near 1) and no
// argument checks: 0 <= x <= n assumed, x and n need not be integers (edi_stats_routines.h uses it for the beta
// density x^(a-1) (1-x)^(b-1) / B(a, b) as dbinom_raw(a - 1, a + b - 2, x, 1 - x)). Loader (2000):
//   log P = stirlerr(n) - stirlerr(x) - stirlerr(n-x) - bd0(x, n p) - bd0(n-x, n q) - log(2 pi x (n-x)/n) / 2.
inline double dbinom_raw(double x, double n, double p, double q, bool log_p) {
    const double zero = log_p ? -std::numeric_limits<double>::infinity() : 0.0;
    const double one = log_p ? 0.0 : 1.0;
    if (p == 0.0) return (x == 0.0) ? one : zero;
    if (q == 0.0) return (x == n) ? one : zero;
    double lc;
    if (x == 0.0) {
        if (n == 0.0) return one;
        lc = (p < 0.1) ? -bd0(n, n * q) - n * p : n * std::log(q);
        return log_p ? lc : std::exp(lc);
    }
    if (x == n) {
        lc = (q < 0.1) ? -bd0(n, n * p) - n * q : n * std::log(p);
        return log_p ? lc : std::exp(lc);
    }
    if (x < 0.0 || x > n) return zero;
    lc = stirlerr(n) - stirlerr(x) - stirlerr(n - x) - bd0(x, n * p) - bd0(n - x, n * q);
    // log(2 pi x (n - x) / n), written to avoid overflow of x (n - x).
    const double lf = kLn2Pi + std::log(x) + std::log1p(-x / n);
    return log_p ? lc - 0.5 * lf : std::exp(lc - 0.5 * lf);
}

}  // namespace edi_dist_detail

// Binomial probability mass P(X = x), X ~ Bin(n, prob), or its log, at full precision for any n (Loader's
// saddle-point form, no cancellation for large n or for prob near 0 or 1; see edi_dist_detail::dbinom_raw).
// C. Loader (2000), "Fast and Accurate Computation of Binomial Probabilities" (technical report; the algorithm
// R's dbinom uses). x and n are whole numbers (x outside 0..n gives probability 0); prob outside [0, 1] or a
// non-integer / negative n gives NaN. q = 1 - prob is formed here.
inline double edi_dbinom(double x, double n, double prob, bool log_p = false) {
    const double nan = std::numeric_limits<double>::quiet_NaN();
    if (std::isnan(x) || std::isnan(n) || std::isnan(prob)) return nan;
    if (prob < 0.0 || prob > 1.0 || n < 0.0 || std::nearbyint(n) != n || !std::isfinite(n)) return nan;
    if (std::nearbyint(x) != x || x < 0.0 || x > n || !std::isfinite(x)) {
        return log_p ? -std::numeric_limits<double>::infinity() : 0.0;
    }
    return edi_dist_detail::dbinom_raw(x, n, prob, 1.0 - prob, log_p);
}

#endif  // EDI_DISTRIBUTIONS_H
