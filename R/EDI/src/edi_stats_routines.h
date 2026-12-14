#ifndef EDI_STATS_ROUTINES_H
#define EDI_STATS_ROUTINES_H

// Native (R-free, EDI_CORE_ONLY-safe) versions of the base-R statistical
// routines EDI calls: stats::binom.test (with the Clopper-Pearson interval and
// the regularized incomplete beta it needs), stats::quantile (types 1-9),
// and stats::wilcox.test (one-/two-sample, exact and asymptotic, with the
// Hodges-Lehmann estimate and confidence interval).
//
// Everything lives in namespace edi_stats and is header-only (inline), so the
// header can be included from any unity group without symbol collisions and
// from the Python core build (no Rcpp / R API is used).
//
// Sources and licences
// --------------------
// Several pieces are line-by-line ports of R's own C code, so the results agree
// with R to the last bit or nearly so (R is GPL (>= 2); EDI is GPL-3, which is
// compatible; the ported routines keep their original attribution):
//   * stirlerr(), bd0(), dbinom_raw(), pow1p()        R src/nmath/{stirlerr,bd0,dbinom}.c
//     (Catherine Loader's saddle-point binomial density, as revised by R Core)
//   * lgammacor(), chebyshev_eval(), lbeta(), choose() R src/nmath/{lgammacor,chebyshev,lbeta,choose}.c
//     (W. Fullerton's SLATEC routines as translated in R)
//   * pnorm_both()                                    R src/nmath/pnorm.c (W. J. Cody, 1993, ACM TOMS 715 / Cody 1969)
//   * qnorm()                                         R src/nmath/qnorm.c (Wichura 1988, AS 241)
//   * zeroin2()                                       R src/library/stats/src/zeroin.c (Brent's
//     method as in netlib's C zeroin, used by stats::uniroot)
//   * cwilcox()/pwilcox()/qwilcox(),
//     csignrank()/psignrank()/qsignrank()            R src/nmath/{wilcox,signrank}.c (Loeffler's
//     recursion for the Wilcoxon distribution)
//   * dpermdist1()/dpermdist2()                       R src/library/stats/src/permdist.c (Streitberg
//     and Roehmel shift algorithm, contributed to R by Torsten Hothorn, GPL >= 2)
//   * fround()/fprec()                                R src/nmath/{fround,fprec}.c (R's round()/signif())
// The regularized incomplete beta is NOT R's TOMS 708 port: it is the classical
// continued fraction (Abramowitz & Stegun 26.5.8; evaluated with the modified
// Lentz algorithm, Press et al., Numerical Recipes 3rd ed. Sec. 6.4 / Lentz 1976,
// Thompson & Barnett 1986) with the prefactor x^a (1-x)^b / B(a, b) computed
// through Loader's dbinom_raw() so that it keeps full relative accuracy for
// large a, b. Its inverse is a bracketed Newton iteration on the log scale.
//
// The R-level semantics reproduced (argument handling, defaults, branch choices,
// tolerances such as uniroot(tol = 1e-4) and binom.test's relErr = 1 + 1e-7) are
// those of R 4.7.0-devel r90668 (stats namespace as of 2026-10); the golden tests
// in R/package_tests/testthat_bulk/test-native-*-matches-stats-*.R pin this.
//
// NOTE for later consolidation: zeroin2() below is a private copy of Brent's
// root finder kept bit-compatible with R's uniroot; a shared edi_brent_root()
// is being added to _helper_functions_core.h separately.

#include <algorithm>
#include <cfloat>
#include <cmath>
#include <cstdint>
#include <limits>
#include <numeric>
#include <vector>

// Floating-point contraction (fused multiply-add). Two kinds of code live here:
//  * line-by-line ports of R's C sources (nmath, zeroin, rank, the Wilcoxon
//    count recursions): left to the compiler's default contraction, i.e. to
//    the same flags R's Makeconf gives R's own C code, so an R built with
//    -march=native (GCC then fuses multiply-adds in R's C code exactly as it
//    does here) and a stock R (no FMA) are both reproduced bit for bit;
//  * ports of R-level code (quantile.default, the wilcox.test helpers,
//    binom.test) and EDI's own incomplete beta: wrapped in
//    EDI_STATS_R_ARITH_BEGIN / _END, which turn contraction off, because R's
//    interpreter evaluates every arithmetic operator separately and never
//    fuses.
// This matters for uniroot(): R's asymptotic Hodges-Lehmann interval is found
// by Brent's method on a step function, so a one-ulp difference in an iterate
// can move the returned root by up to tol.root = 1e-4 (observed while writing
// the golden tests on an -march=native R). Define EDI_STATS_NO_FP_CONTRACT to
// force uncontracted arithmetic everywhere (stock-R results on an FMA build).
#if defined(EDI_STATS_NO_FP_CONTRACT)
#if defined(__clang__)
#pragma STDC FP_CONTRACT OFF
#elif defined(__GNUC__)
#pragma GCC push_options
#pragma GCC optimize("fp-contract=off")
#define EDI_STATS_POP_GCC_OPTIONS 1
#endif
#define EDI_STATS_R_ARITH_BEGIN
#define EDI_STATS_R_ARITH_END
#elif defined(__clang__)
#define EDI_STATS_R_ARITH_BEGIN _Pragma("STDC FP_CONTRACT OFF")
#define EDI_STATS_R_ARITH_END _Pragma("STDC FP_CONTRACT DEFAULT")
#elif defined(__GNUC__)
#define EDI_STATS_R_ARITH_BEGIN _Pragma("GCC push_options") _Pragma("GCC optimize(\"fp-contract=off\")")
#define EDI_STATS_R_ARITH_END _Pragma("GCC pop_options")
#else
#define EDI_STATS_R_ARITH_BEGIN
#define EDI_STATS_R_ARITH_END
#endif

namespace edi_stats {

constexpr double kNaN = std::numeric_limits<double>::quiet_NaN();
constexpr double kInf = std::numeric_limits<double>::infinity();
constexpr double kLn2Pi = 1.837877066409345483560659472811;      // log(2 pi)
constexpr double kLnSqrt2Pi = 0.918938533204672741780329736406;  // log(sqrt(2 pi))
constexpr double kInvSqrt2Pi = 0.398942280401432677939946059934; // 1/sqrt(2 pi)
constexpr double kSqrt32 = 5.656854249492380195206754896838;     // sqrt(32)
constexpr double kLn2 = 0.693147180559945309417232121458;        // log(2)
constexpr double kLog10_2 = 0.301029995663981195213738894724;    // log10(2)
constexpr double kSqrt2 = 1.414213562373095048801688724210;      // sqrt(2)
constexpr double k2Pi = 6.283185307179586476925286766559;        // 2 pi

// ---------------------------------------------------------------------------
// Small R arithmetic helpers
// ---------------------------------------------------------------------------

// R_pow_di (src/main/arithmetic.c): x^n by repeated squaring.
inline double r_pow_di(double x, int n) {
    double xn = 1.0;
    if (std::isnan(x)) return x;
    if (n != 0) {
        if (!std::isfinite(x)) return std::pow(x, static_cast<double>(n));
        const bool is_neg = (n < 0);
        if (is_neg) n = -n;
        for (;;) {
            if (n & 01) xn *= x;
            if (n >>= 1) x *= x; else break;
        }
        if (is_neg) xn = 1. / xn;
    }
    return xn;
}

// R's x ^ y for finite arguments (R_POW / R_pow in src/main/arithmetic.c):
// squares, and cubes / fourth powers of |x| <= 11, are plain products.
inline double r_pow(double x, double y) {
    if (y == 2.) return x * x;
    if (x == 1. || y == 0.) return 1.;
    if (x == 0.) return (y > 0.) ? 0. : ((y < 0) ? kInf : y);
    if (x >= -11. && x <= 11.) {
        if (y == 4.) return x * x * x * x;
        if (y == 3.) return x * x * x;
    }
    return std::pow(x, y);
}

inline bool r_nonint(double x) {
    return std::fabs(x - std::nearbyint(x)) > 1e-9 * std::max(1., std::fabs(x));
}

// R's round(x, digits) (src/nmath/fround.c, R >= 4.0.0 algorithm).
inline double fround(double x, double digits) {
    const int max_digits = DBL_MAX_10_EXP + DBL_DIG;
    const int max10e = DBL_MAX_10_EXP;
    if (std::isnan(x) || std::isnan(digits)) return x + digits;
    if (!std::isfinite(x)) return x;
    if (digits > max_digits || x == 0.) return x;
    else if (digits < -max10e) return 0.;
    else if (digits == 0.) return std::nearbyint(x);
    const int dig = static_cast<int>(std::floor(digits + 0.5));
    double sgn = +1.;
    if (x < 0.) { sgn = -1.; x = -x; }
    const double l10x = kLog10_2 * (0.5 + std::logb(x));
    if (l10x + dig > DBL_DIG) return sgn * x;
    double pow10, x10, i10, xd, xu;
    if (dig <= max10e) {
        pow10 = r_pow_di(10., dig);
        x10 = x * pow10;
        i10 = std::floor(x10);
        xd = i10 / pow10;
        xu = std::ceil(x10) / pow10;
    } else {
        const int e10 = dig - max10e;
        const double p10 = r_pow_di(10., e10);
        pow10 = r_pow_di(10., max10e);
        x10 = (x * pow10) * p10;
        i10 = std::floor(x10);
        xd = i10 / pow10 / p10;
        xu = std::ceil(x10) / pow10 / p10;
    }
    const double du = xu - x, dd = x - xd;
    return sgn * ((du < dd || (std::fmod(i10, 2.) == 1 && du == dd)) ? xu : xd);
}

// R's signif(x, digits) (src/nmath/fprec.c).
inline double fprec(double x, double digits) {
    const int max_digits = 22;
    if (std::isnan(x) || std::isnan(digits)) return x + digits;
    if (!std::isfinite(x)) return x;
    if (!std::isfinite(digits)) {
        if (digits > 0.) return x;
        else digits = 1.;
    }
    if (x == 0) return x;
    int dig = static_cast<int>(std::round(digits));
    if (dig > max_digits) return x;
    else if (dig < 1) dig = 1;
    double sgn = 1.;
    if (x < 0.0) { sgn = -sgn; x = -x; }
    const double l10 = std::log10(x);
    int e10 = dig - 1 - static_cast<int>(std::floor(l10));
    const int max10e = DBL_MAX_10_EXP;
    if (std::fabs(l10) < max10e - 2) {
        double p10 = 1.;
        if (e10 > max10e) {
            p10 = r_pow_di(10., e10 - max10e);
            e10 = max10e;
        }
        double pow10;
        if (e10 > 0) {
            pow10 = r_pow_di(10., e10);
            return (sgn * (std::nearbyint((x * pow10) * p10) / pow10) / p10);
        } else {
            pow10 = r_pow_di(10., -e10);
            return (sgn * (std::nearbyint((x / pow10)) * pow10));
        }
    } else {
        const bool do_round = std::log10(DBL_MAX) - l10 >= r_pow_di(10., -dig);
        const int e2 = dig + ((e10 > 0) ? 1 : -1) * max_digits;
        const double p10 = r_pow_di(10., e2), P10 = r_pow_di(10., e10 - e2);
        x *= p10;
        x *= P10;
        if (do_round) x += 0.5;
        x = std::floor(x) / p10;
        return (sgn * x / P10);
    }
}

// ---------------------------------------------------------------------------
// Loader's binomial density (R src/nmath/stirlerr.c, bd0.c, dbinom.c)
// ---------------------------------------------------------------------------

// stirlerr(n) = log(n!) - log( sqrt(2*pi*n)*(n/e)^n ).
// Exact port for n >= 1 and for half-integers; for non-half-integer n < 1 R
// uses lgamma1p(n), here std::lgamma(1 + n) (not reached by the binomial and
// beta routines below, whose arguments are integers or >= 1).
inline double stirlerr(double n) {
    const double S0 = 0.083333333333333333333;
    const double S1 = 0.00277777777777777777778;
    const double S2 = 0.00079365079365079365079365;
    const double S3 = 0.000595238095238095238095238;
    const double S4 = 0.0008417508417508417508417508;
    const double S5 = 0.0019175269175269175269175262;
    const double S6 = 0.0064102564102564102564102561;
    const double S7 = 0.029550653594771241830065352;
    const double S8 = 0.17964437236883057316493850;
    const double S9 = 1.3924322169059011164274315;
    const double S10 = 13.402864044168391994478957;
    const double S11 = 156.84828462600201730636509;
    const double S12 = 2193.1033333333333333333333;
    const double S13 = 36108.771253724989357173269;
    const double S14 = 691472.26885131306710839498;
    const double S15 = 15238221.539407416192283370;
    const double S16 = 382900751.39141414141414141;
    static const double sferr_halves[31] = {
        0.0,
        0.1534264097200273452913848,
        0.0810614667953272582196702,
        0.0548141210519176538961390,
        0.0413406959554092940938221,
        0.03316287351993628748511048,
        0.02767792568499833914878929,
        0.02374616365629749597132920,
        0.02079067210376509311152277,
        0.01848845053267318523077934,
        0.01664469118982119216319487,
        0.01513497322191737887351255,
        0.01387612882307074799874573,
        0.01281046524292022692424986,
        0.01189670994589177009505572,
        0.01110455975820691732662991,
        0.010411265261972096497478567,
        0.009799416126158803298389475,
        0.009255462182712732917728637,
        0.008768700134139385462952823,
        0.008330563433362871256469318,
        0.007934114564314020547248100,
        0.007573675487951840794972024,
        0.007244554301320383179543912,
        0.006942840107209529865664152,
        0.006665247032707682442354394,
        0.006408994188004207068439631,
        0.006171712263039457647532867,
        0.005951370112758847735624416,
        0.005746216513010115682023589,
        0.005554733551962801371038690
    };
    double nn;
    if (n <= 23.5) {
        nn = n + n;
        if (n <= 15. && (nn == static_cast<int>(nn))) return sferr_halves[static_cast<int>(nn)];
        if (n <= 5.25) {
            if (n >= 1.) {
                const double l_n = std::log(n);
                return std::lgamma(n) + n * (1 - l_n) + std::ldexp(l_n - kLn2Pi, -1);
            } else {
                return std::lgamma(1.0 + n) - (n + 0.5) * std::log(n) + n - kLnSqrt2Pi;
            }
        }
        nn = n * n;
        if (n > 12.8) return (S0-(S1-(S2-(S3-(S4-(S5 -S6/nn)/nn)/nn)/nn)/nn)/nn)/n;
        if (n > 12.3) return (S0-(S1-(S2-(S3-(S4-(S5-(S6 -S7/nn)/nn)/nn)/nn)/nn)/nn)/nn)/n;
        if (n > 8.9) return (S0-(S1-(S2-(S3-(S4-(S5-(S6-(S7 -S8/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/n;
        if (n > 7.3) return (S0-(S1-(S2-(S3-(S4-(S5-(S6-(S7-(S8-(S9-S10/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/n;
        if (n > 6.6) return (S0-(S1-(S2-(S3-(S4-(S5-(S6-(S7-(S8-(S9-(S10-(S11-S12/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/n;
        if (n > 6.1) return (S0-(S1-(S2-(S3-(S4-(S5-(S6-(S7-(S8-(S9-(S10-(S11-(S12-(S13-S14/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/n;
        return (S0-(S1-(S2-(S3-(S4-(S5-(S6-(S7-(S8-(S9-(S10-(S11-(S12-(S13-(S14-(S15-S16/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/nn)/n;
    } else {
        nn = n * n;
        if (n > 15.7e6) return S0 / n;
        if (n > 6180) return (S0 - S1 / nn) / n;
        if (n > 205) return (S0 - (S1 - S2 / nn) / nn) / n;
        if (n > 86) return (S0 - (S1 - (S2 - S3 / nn) / nn) / nn) / n;
        if (n > 27) return (S0 - (S1 - (S2 - (S3 - S4 / nn) / nn) / nn) / nn) / n;
        return (S0 - (S1 - (S2 - (S3 - (S4 - S5 / nn) / nn) / nn) / nn) / nn) / n;
    }
}

// bd0(x, np) = x log(x/np) + np - x, computed stably.
inline double bd0(double x, double np) {
    if (!std::isfinite(x) || !std::isfinite(np) || np == 0.0) return kNaN;
    if (std::fabs(x - np) < 0.1 * (x + np)) {
        const double d = x - np;
        double v = d / (x + np);
        if ((d != 0.0) && (v == 0.0)) {
            const double x_ = std::ldexp(x, -2), n_ = std::ldexp(np, -2);
            v = (x_ - n_) / (x_ + n_);
        }
        double s = std::ldexp(d, -1) * v;
        if (std::fabs(std::ldexp(s, 1)) < DBL_MIN) return std::ldexp(s, 1);
        double ej = x * v;
        v *= v;
        for (int j = 1; j < 1000; j++) {
            ej *= v;
            const double s_ = s;
            s += ej / ((j << 1) + 1);
            if (s == s_) return std::ldexp(s, 1);
        }
    }
    const double lg_x_n = std::isfinite(x / np) ? std::log(x / np) : (std::log(x) - std::log(np));
    return (x > np) ? x * (lg_x_n - 1.) + np : x * lg_x_n + np - x;
}

// (1 + x)^y accurately for small |x| (R src/nmath/dbinom.c).
inline double pow1p(double x, double y) {
    if (std::isnan(y)) return (x == 0) ? 1. : y;
    if (0 <= y && y == std::trunc(y) && y <= 4.) {
        switch (static_cast<int>(y)) {
        case 0: return 1;
        case 1: return x + 1.;
        case 2: return x * (x + 2.) + 1.;
        case 3: return x * (x * (x + 3.) + 3.) + 1.;
        case 4: return x * (x * (x * (x + 4.) + 6.) + 4.) + 1.;
        }
    }
    volatile double xp1 = x + 1., x_ = xp1 - 1.;
    if (x_ == x || std::fabs(x) > 0.5 || std::isnan(x)) return std::pow(xp1, y);
    return std::exp(y * std::log1p(x));
}

// dbinom_raw(x, n, p, q, log): binomial density with p and q = 1 - p given
// separately; does not check integrality (also used for the beta density).
inline double dbinom_raw(double x, double n, double p, double q, bool give_log) {
    const double d0 = give_log ? -kInf : 0.;
    const double d1 = give_log ? 0. : 1.;
    if (p == 0) return (x == 0) ? d1 : d0;
    if (q == 0) return (x == n) ? d1 : d0;
    if (x == 0) {
        if (n == 0) return d1;
        if (p > q) return give_log ? n * std::log(q) : std::pow(q, n);
        else return give_log ? n * std::log1p(-p) : pow1p(-p, n);
    }
    if (x == n) {
        if (p > q) return give_log ? n * std::log1p(-q) : pow1p(-q, n);
        else return give_log ? n * std::log(p) : std::pow(p, n);
    }
    if (x < 0 || x > n) return d0;
    if (!std::isfinite(n)) {
        if (std::isfinite(x)) return d0;
        else n = DBL_MAX;
    }
    const double lc = stirlerr(n) - stirlerr(x) - stirlerr(n - x) - bd0(x, n * p) - bd0(n - x, n * q);
    const double lf = kLn2Pi + std::log(x) + std::log1p(-x / n);
    return give_log ? (lc - 0.5 * lf) : std::exp(lc - 0.5 * lf);
}

// stats::dbinom(x, n, p, log) for integer-valued x, n (R src/nmath/dbinom.c).
inline double dbinom(double x, double n, double p, bool give_log) {
    if (std::isnan(x) || std::isnan(n) || std::isnan(p)) return x + n + p;
    if (p < 0 || p > 1 || n < 0 || r_nonint(n)) return kNaN;
    if (r_nonint(x)) return give_log ? -kInf : 0.;
    if (x < 0 || !std::isfinite(x)) return give_log ? -kInf : 0.;
    n = std::nearbyint(n);
    x = std::nearbyint(x);
    return dbinom_raw(x, n, p, 1 - p, give_log);
}

// ---------------------------------------------------------------------------
// lgammacor / lbeta / choose (R src/nmath/{lgammacor,chebyshev,lbeta,choose}.c)
// ---------------------------------------------------------------------------

inline double chebyshev_eval(double x, const double* a, int n) {
    if (n < 1 || n > 1000) return kNaN;
    if (x < -1.1 || x > 1.1) return kNaN;
    const double twox = x * 2;
    double b2 = 0, b1 = 0, b0 = 0;
    for (int i = 1; i <= n; i++) {
        b2 = b1;
        b1 = b0;
        b0 = twox * b1 - b2 + a[n - i];
    }
    return (b0 - b2) * 0.5;
}

inline double lgammacor(double x) {
    static const double algmcs[5] = {
        +.1666389480451863247205729650822e+0,
        -.1384948176067563840732986059135e-4,
        +.9810825646924729426157171547487e-8,
        -.1809129475572494194263306266719e-10,
        +.6221098041892605227126015543416e-13
    };
    const double xbig = 94906265.62425156;
    if (x < 10) return kNaN;
    else if (x < xbig) {
        const double tmp = 10 / x;
        return chebyshev_eval(tmp * tmp * 2 - 1, algmcs, 5) / x;
    }
    return 1 / (x * 12);
}

// lbeta(a, b): exact port of R's branches for min(a, b) >= 10 and for
// max(a, b) >= 10; for a, b both < 10 R uses its own gammafn(), here
// std::lgamma (relative agreement ~1e-15, not on any golden-tested path).
inline double lbeta(double a, double b) {
    if (std::isnan(a) || std::isnan(b)) return a + b;
    double p = a, q = a;
    if (b < p) p = b;
    if (b > q) q = b;
    if (p < 0) return kNaN;
    else if (p == 0) return kInf;
    else if (!std::isfinite(q)) return -kInf;
    if (p >= 10) {
        const double corr = lgammacor(p) + lgammacor(q) - lgammacor(p + q);
        return std::log(q) * -0.5 + kLnSqrt2Pi + corr
            + (p - 0.5) * std::log(p / (p + q)) + q * std::log1p(-p / (p + q));
    } else if (q >= 10) {
        const double corr = lgammacor(q) - lgammacor(p + q);
        return std::lgamma(p) + corr + p - p * std::log(p + q)
            + (q - 0.5) * std::log1p(-p / (p + q));
    }
    return std::lgamma(p) + (std::lgamma(q) - std::lgamma(p + q));
}

// choose(n, k) for integer n >= 0 (R src/nmath/choose.c).
inline double choose(double n, double k) {
    const int k_small_max = 30;
    k = std::nearbyint(k);
    if (std::isnan(n) || std::isnan(k)) return n + k;
    if (k < k_small_max) {
        if (n - k < k && n >= 0 && !r_nonint(n)) k = std::nearbyint(n - k);
        if (k < 0) return 0.;
        if (k == 0) return 1.;
        double r = n;
        for (int j = 2; j <= k; j++) r *= (n - j + 1) / j;
        return !r_nonint(n) ? std::nearbyint(r) : r;
    }
    if (!r_nonint(n) && n >= 0) {
        n = std::nearbyint(n);
        if (n < k) return 0.;
        if (n - k < k_small_max) return choose(n, n - k);
        return std::nearbyint(std::exp(-std::log(n + 1.) - lbeta(n - k + 1., k + 1.)));
    }
    return kNaN; // non-integer / negative n: not needed by EDI
}

EDI_STATS_R_ARITH_BEGIN

// ---------------------------------------------------------------------------
// Regularized incomplete beta I_x(a, b) and its inverse
// ---------------------------------------------------------------------------

// The incomplete-beta kernels run in long double (80-bit on x86-64 Linux /
// Windows-gcc; plain double where long double == double, e.g. arm64 macOS).
// Loader's saddle-point density sums terms of size O(a + b) that cancel, so in
// double its relative error grows like (a + b) * eps (about 5e-13 at
// a + b = 5000, the same order as R's own TOMS 708 pbeta error there); in long
// double that is ~2000x smaller and pbeta here tracks a 113-bit reference to
// ~1e-15 for a + b up to several thousand.
using ldouble = long double;

inline ldouble bd0_ld(ldouble x, ldouble np) {
    if (std::fabs(x - np) < 0.1L * (x + np)) {
        ldouble v = (x - np) / (x + np);
        ldouble s = (x - np) * v;
        ldouble ej = 2 * x * v;
        v = v * v;
        for (int j = 1; j < 2000; j++) {
            ej *= v;
            const ldouble s1 = s + ej / ((j << 1) + 1);
            if (s1 == s) return s1;
            s = s1;
        }
        return s;
    }
    return x * std::log(x / np) + np - x;
}

// Long-double Stirling error (same series as stirlerr(); exact table values
// for integers / half-integers <= 15, lgamma otherwise).
inline ldouble stirlerr_ld(ldouble n) {
    if (n <= 15.0L) {
        const ldouble nn = n + n;
        if (nn == std::floor(nn)) return static_cast<ldouble>(stirlerr(static_cast<double>(n)));
        return std::lgamma(n + 1.0L) - (n + 0.5L) * std::log(n) + n - 0.918938533204672741780329736406L;
    }
    const ldouble nn = n * n;
    const ldouble S0 = 1.0L / 12, S1 = 1.0L / 360, S2 = 1.0L / 1260, S3 = 1.0L / 1680,
        S4 = 1.0L / 1188, S5 = 691.0L / 360360, S6 = 1.0L / 156, S7 = 3617.0L / 122400;
    return (S0 - (S1 - (S2 - (S3 - (S4 - (S5 - (S6 - S7 / nn) / nn) / nn) / nn) / nn) / nn) / nn) / n;
}

// dbinom_raw(x, n, p, q) in long double for 0 <= x <= n (non-log).
inline ldouble dbinom_raw_ld(ldouble x, ldouble n, ldouble p, ldouble q) {
    if (p == 0) return (x == 0) ? 1.0L : 0.0L;
    if (q == 0) return (x == n) ? 1.0L : 0.0L;
    if (x == 0) return (n == 0) ? 1.0L : std::pow(q, n);
    if (x == n) return std::pow(p, n);
    if (x < 0 || x > n) return 0.0L;
    const ldouble lc = stirlerr_ld(n) - stirlerr_ld(x) - stirlerr_ld(n - x) - bd0_ld(x, n * p) - bd0_ld(n - x, n * q);
    const ldouble lf = 1.837877066409345483560659472811L + std::log(x) + std::log1p(-x / n);
    return std::exp(lc - 0.5L * lf);
}

// x^a (1-x)^b / B(a, b), with y = 1 - x supplied separately.
inline ldouble beta_front(ldouble x, ldouble y, double a, double b) {
    if (a >= 1 && b >= 1) {
        // x * y * dbeta(x; a, b), dbeta = (a + b - 1) * dbinom_raw(a-1, a+b-2, x, y)
        return x * y * ((static_cast<ldouble>(a) + b - 1) * dbinom_raw_ld(a - 1.0L, a + b - 2.0L, x, y));
    }
    return std::exp(static_cast<ldouble>(a) * std::log(x) + static_cast<ldouble>(b) * std::log(y) - lbeta(a, b));
}

// Beta density with y = 1 - x supplied separately.
inline double dbeta_xy(double x, double y, double a, double b) {
    if (x <= 0 || y <= 0) {
        if (x == 0 && a == 1) return b;
        if (y == 0 && b == 1) return a;
        return (x == 0 && a < 1) || (y == 0 && b < 1) ? kInf : 0.;
    }
    if (a >= 1 && b >= 1) return static_cast<double>((static_cast<ldouble>(a) + b - 1) * dbinom_raw_ld(a - 1.0L, a + b - 2.0L, x, y));
    return std::exp((a - 1) * std::log(x) + (b - 1) * std::log(y) - lbeta(a, b));
}

// Continued fraction for I_x(a, b) (A&S 26.5.8), modified Lentz.
inline ldouble betacf(double a_, double b_, ldouble x) {
    const int max_iter = 1000000;
    const ldouble a = a_, b = b_;
    const ldouble eps = std::numeric_limits<ldouble>::epsilon() * 0.5L;
    const ldouble fpmin = std::numeric_limits<ldouble>::min() / std::numeric_limits<ldouble>::epsilon();
    const ldouble qab = a + b, qap = a + 1.0L, qam = a - 1.0L;
    ldouble c = 1.0L;
    ldouble d = 1.0L - qab * x / qap;
    if (std::fabs(d) < fpmin) d = fpmin;
    d = 1.0L / d;
    ldouble h = d;
    for (int m = 1; m <= max_iter; m++) {
        const ldouble dm = static_cast<ldouble>(m);
        const ldouble m2 = 2.0L * dm;
        ldouble aa = dm * (b - dm) * x / ((qam + m2) * (a + m2));
        d = 1.0L + aa * d;
        if (std::fabs(d) < fpmin) d = fpmin;
        c = 1.0L + aa / c;
        if (std::fabs(c) < fpmin) c = fpmin;
        d = 1.0L / d;
        h *= d * c;
        aa = -(a + dm) * (qab + dm) * x / ((a + m2) * (qap + m2));
        d = 1.0L + aa * d;
        if (std::fabs(d) < fpmin) d = fpmin;
        c = 1.0L + aa / c;
        if (std::fabs(c) < fpmin) c = fpmin;
        d = 1.0L / d;
        const ldouble del = d * c;
        h *= del;
        if (std::fabs(del - 1.0L) <= eps) break;
    }
    return h;
}

// pbeta(x; a, b) with y = 1 - x given exactly; lower_tail selects I_x(a,b)
// or 1 - I_x(a,b). Each tail is computed from its own continued fraction
// whenever that tail is the small one, so both keep full relative accuracy.
inline ldouble pbeta_xy_ld(ldouble x, ldouble y, double a, double b, bool lower_tail) {
    if (std::isnan(x) || std::isnan(a) || std::isnan(b)) return kNaN;
    if (a <= 0 || b <= 0) return kNaN;
    if (x <= 0) return lower_tail ? 0. : 1.;
    if (y <= 0) return lower_tail ? 1. : 0.;
    if (x < (a + 1.0L) / (a + b + 2.0L)) {
        const ldouble lower = beta_front(x, y, a, b) * betacf(a, b, x) / a;
        return lower_tail ? lower : 1.0L - lower;
    }
    const ldouble upper = beta_front(y, x, b, a) * betacf(b, a, y) / b;
    return lower_tail ? 1.0L - upper : upper;
}

inline double pbeta_xy(ldouble x, ldouble y, double a, double b, bool lower_tail) {
    return static_cast<double>(pbeta_xy_ld(x, y, a, b, lower_tail));
}

inline double pbeta(double x, double a, double b, bool lower_tail) {
    if (std::isnan(x)) return x;
    if (x <= 0) return lower_tail ? 0. : 1.;
    if (x >= 1) return lower_tail ? 1. : 0.;
    // 1 - x is exact in long double (x80) for any double x in (0, 1)
    return pbeta_xy(x, 1.0L - static_cast<ldouble>(x), a, b, lower_tail);
}

// Solve I_z(al, be) = t for z (t in (0, 1)) by safeguarded Newton steps in
// u = log(z) (long double, so z keeps ~1e-19 relative resolution even when
// u is in the hundreds); returns u so the caller can form z = exp(u) or
// 1 - z = -expm1(u) with full relative accuracy.
inline ldouble qbeta_solve_log(double t, double al, double be) {
    const ldouble lt = std::log(static_cast<ldouble>(t));
    ldouble u_lo = -kInf, u_hi = 0.0L;
    // I_z <= z^al / (al B(al, be)) when be >= 1, so this u is a lower bound.
    const ldouble lb = lbeta(al, be);
    const ldouble u_tail = (lt + std::log(static_cast<ldouble>(al)) + lb) / al;
    if (be >= 1 && u_tail < 0) u_lo = u_tail;
    const ldouble lmean = std::log(static_cast<ldouble>(al) / (static_cast<ldouble>(al) + be));
    ldouble u = std::min(u_tail, lmean);
    if (!std::isfinite(u)) u = lmean;
    if (std::isfinite(u_lo) && u < u_lo) u = u_lo;
    ldouble best_u = u, best_abs_h = kInf;
    const ldouble tiny = 4 * std::numeric_limits<ldouble>::epsilon();
    for (int iter = 0; iter < 400; iter++) {
        const ldouble z = std::exp(u);
        const ldouble w = -std::expm1(u);
        const ldouble F = pbeta_xy_ld(z, w, al, be, true);
        ldouble u_new;
        if (!(F > 0)) {
            u_lo = u;
            u_new = 0.5L * (u + u_hi);
        } else {
            const ldouble h = std::log(F) - lt;
            if (std::fabs(h) < best_abs_h) { best_abs_h = std::fabs(h); best_u = u; }
            if (h == 0) return u;
            if (h < 0) u_lo = u; else u_hi = u;
            const ldouble dens = (al >= 1 && be >= 1)
                ? (static_cast<ldouble>(al) + be - 1) * dbinom_raw_ld(al - 1.0L, al + be - 2.0L, z, w)
                : std::exp((al - 1.0L) * std::log(z) + (be - 1.0L) * std::log(w) - lb);
            const ldouble hp = z * dens / F;
            u_new = u - h / hp;
            if (!(u_new > u_lo && u_new < u_hi) || !std::isfinite(u_new)) {
                u_new = std::isfinite(u_lo) ? 0.5L * (u_lo + u_hi) : u_hi - 2.0L * std::max(1.0L, std::fabs(u_hi));
            }
        }
        if (std::fabs(u_new - u) <= tiny * std::max(1.0L, std::fabs(u)) ||
            (std::isfinite(u_lo) && (u_hi - u_lo) <= tiny * std::max(1.0L, std::fabs(u_hi)))) {
            const ldouble F2 = pbeta_xy_ld(std::exp(u_new), -std::expm1(u_new), al, be, true);
            if (F2 > 0 && std::fabs(std::log(F2) - lt) <= best_abs_h) return u_new;
            return best_u;
        }
        u = u_new;
    }
    return best_u;
}

// stats::qbeta(p, a, b) (lower tail, non-log) for a, b > 0.
inline double qbeta(double p, double a, double b) {
    if (std::isnan(p) || std::isnan(a) || std::isnan(b)) return p + a + b;
    if (p < 0 || p > 1 || a <= 0 || b <= 0) return kNaN;
    if (p == 0) return 0.;
    if (p == 1) return 1.;
    if (p <= 0.5) {
        return static_cast<double>(std::exp(qbeta_solve_log(p, a, b)));
    }
    // upper problem: 1 - I_x(a, b) = I_{1-x}(b, a) = 1 - p (exact in double)
    const double q = 0.5 - p + 0.5;
    return static_cast<double>(-std::expm1(qbeta_solve_log(q, b, a)));
}

// stats::pbinom(x, n, p, lower.tail) for integer n >= 0 (R src/nmath/pbinom.c).
inline double pbinom(double x, double n, double p, bool lower_tail) {
    if (std::isnan(x) || std::isnan(n) || std::isnan(p)) return x + n + p;
    if (!std::isfinite(n) || !std::isfinite(p)) return kNaN;
    if (r_nonint(n)) return kNaN;
    n = std::nearbyint(n);
    if (n < 0 || p < 0 || p > 1) return kNaN;
    if (x < 0) return lower_tail ? 0. : 1.;
    x = std::floor(x + 1e-7);
    if (n <= x) return lower_tail ? 1. : 0.;
    return pbeta(p, x + 1, n - x, !lower_tail);
}

// ---------------------------------------------------------------------------
// stats::binom.test
// ---------------------------------------------------------------------------

enum Alternative { kTwoSided = 0, kLess = 1, kGreater = 2 };

struct BinomTestResult {
    double p_value = kNaN;
    double conf_low = kNaN;
    double conf_high = kNaN;
    double estimate = kNaN;
    int status = 0; // 0 ok; 1 invalid input
};

inline double binom_two_sided_pval_central(double x, double n, double p) {
    return std::min(2 * std::min(pbinom(x, n, p, true), pbinom(x - 1, n, p, false)), 1.0);
}

inline double binom_two_sided_pval_minlike(double x, double n, double p) {
    const bool bisect = (n >= 1234);
    if (p == 0) return (x == 0) ? 1. : 0.;
    if (p == 1) return (x == n) ? 1. : 0.;
    const double log_dx = dbinom(x, n, p, true);
    if (!std::isfinite(log_dx)) return 0.;
    const double relErr = 1 + 1e-07;
    const double log_thresh = log_dx + std::log(relErr);
    if (bisect) {
        const double mode = std::floor((n + 1) * p);
        if (x == mode) return 1.;
        double yL, yR;
        if (x < mode) {
            yL = x;
        } else {
            double lo = 0, hi = mode;
            while (lo < hi) {
                const double mid = std::floor((lo + hi + 1) / 2);
                if (dbinom(mid, n, p, true) > log_thresh) hi = mid - 1; else lo = mid;
            }
            yL = lo;
        }
        if (x > mode) {
            yR = x;
        } else {
            double lo = mode, hi = n;
            while (lo < hi) {
                const double mid = std::floor((lo + hi) / 2);
                if (dbinom(mid, n, p, true) > log_thresh) lo = mid + 1; else hi = mid;
            }
            yR = lo;
        }
        return pbinom(yL, n, p, true) + pbinom(yR - 1, n, p, false);
    }
    const double m = n * p;
    if (x == m) return 1.;
    if (x < m) {
        double y = 0;
        for (double i = std::ceil(m); i <= n; i += 1) if (dbinom(i, n, p, true) <= log_thresh) y += 1;
        return pbinom(x, n, p, true) + pbinom(n - y, n, p, false);
    }
    double y = 0;
    for (double i = 0; i <= std::floor(m); i += 1) if (dbinom(i, n, p, true) <= log_thresh) y += 1;
    return pbinom(y - 1, n, p, true) + pbinom(x - 1, n, p, false);
}

// stats::binom.test(x, n, p, alternative, conf.level, two.sided.method).
// x, n are already-rounded counts (R rounds them and validates within 1e-7);
// two_sided_central selects two.sided.method = "central".
inline BinomTestResult binom_test(double x, double n, double p, int alternative,
                                  double conf_level, bool two_sided_central = false) {
    BinomTestResult out;
    if (!(x >= 0) || !(n >= 1) || x > n || !(p >= 0 && p <= 1) ||
        !std::isfinite(conf_level) || conf_level < 0 || conf_level > 1 ||
        alternative < 0 || alternative > 2) {
        out.status = 1;
        return out;
    }
    switch (alternative) {
    case kLess: out.p_value = pbinom(x, n, p, true); break;
    case kGreater: out.p_value = pbinom(x - 1, n, p, false); break;
    default:
        out.p_value = two_sided_central ? binom_two_sided_pval_central(x, n, p)
                                        : binom_two_sided_pval_minlike(x, n, p);
    }
    auto p_L = [&](double alpha) { return (x == 0) ? 0. : qbeta(alpha, x, n - x + 1); };
    auto p_U = [&](double alpha) { return (x == n) ? 1. : qbeta(1 - alpha, x + 1, n - x); };
    if (alternative == kLess) {
        out.conf_low = 0;
        out.conf_high = p_U(1 - conf_level);
    } else if (alternative == kGreater) {
        out.conf_low = p_L(1 - conf_level);
        out.conf_high = 1;
    } else {
        const double alpha = (1 - conf_level) / 2;
        out.conf_low = p_L(alpha);
        out.conf_high = p_U(alpha);
    }
    out.estimate = x / n;
    return out;
}

// ---------------------------------------------------------------------------
// stats::quantile (quantile.default), types 1-9, names = FALSE
// ---------------------------------------------------------------------------

// Status codes: 0 ok; 1 invalid type; 2 missing values with na_rm = false;
// 3 probs outside [0, 1] (beyond R's 100 * eps slack).
// NaN entries of probs give NaN entries (R returns NA there). fuzz < 0 means
// R's default: 0 for type 7, 4 * DBL_EPSILON otherwise.
inline int quantile(const double* x_in, std::size_t n_in, const double* probs, std::size_t np,
                    int type, bool na_rm, double* out, double fuzz = -1.0) {
    if (type < 1 || type > 9) return 1;
    if (fuzz < 0) fuzz = (type == 7) ? 0.0 : 4 * DBL_EPSILON;
    std::vector<double> x;
    x.reserve(n_in);
    for (std::size_t i = 0; i < n_in; i++) {
        if (std::isnan(x_in[i])) {
            if (!na_rm) return 2;
            continue;
        }
        x.push_back(x_in[i]);
    }
    const double eps = 100 * DBL_EPSILON;
    std::vector<double> pr(np);
    std::vector<char> p_ok(np);
    for (std::size_t k = 0; k < np; k++) {
        p_ok[k] = !std::isnan(probs[k]);
        if (p_ok[k] && (probs[k] < -eps || probs[k] > 1 + eps)) return 3;
        pr[k] = p_ok[k] ? std::max(0.0, std::min(1.0, probs[k])) : probs[k];
    }
    std::sort(x.begin(), x.end());
    const double n = static_cast<double>(x.size());
    const std::ptrdiff_t ni = static_cast<std::ptrdiff_t>(x.size());
    auto floorF = [fuzz](double v) { return std::floor(v * (1 + fuzz)); };
    // 1-based access with R's out-of-range -> NA
    auto at = [&](double idx1) -> double {
        const std::ptrdiff_t i = static_cast<std::ptrdiff_t>(idx1);
        return (i >= 1 && i <= ni) ? x[static_cast<std::size_t>(i - 1)] : kNaN;
    };
    for (std::size_t k = 0; k < np; k++) {
        if (!p_ok[k]) { out[k] = pr[k]; continue; }
        const double p = pr[k];
        if (type == 7) {
            const double index = 1 + std::max(n - 1, 0.0) * p;
            const double lo = floorF(index);
            const double hi = std::ceil(index);
            double qs = at(lo);
            const double xhi = at(hi);
            if (index > lo && xhi != qs) {
                const double h = index - lo;
                qs = (1 - h) * qs + h * xhi;
            }
            out[k] = qs;
            continue;
        }
        double j, h;
        if (type <= 3) {
            const double nppm = (type == 3) ? n * p - 0.5 : n * p;
            j = floorF(nppm);
            if (type == 1) h = (nppm > j) ? 1.0 : 0.0;
            else if (type == 2) h = ((nppm > j ? 1.0 : 0.0) + 1) / 2;
            else h = ((nppm != j) || (std::fmod(j, 2.0) == 1 || std::fmod(j, 2.0) == -1)) ? 1.0 : 0.0;
        } else {
            double a, b;
            switch (type) {
            case 4: a = 0; b = 1; break;
            case 5: a = b = 0.5; break;
            case 6: a = b = 0; break;
            case 7: a = b = 1; break;
            case 8: a = b = 1.0 / 3; break;
            default: a = b = 3.0 / 8; break;
            }
            const double nppm = a + p * (n + 1 - a - b);
            j = floorF(nppm);
            h = nppm - j;
            if (std::fabs(h) < fuzz) h = 0;
        }
        // R pads x as c(x[1], x[1], x, x[n], x[n]) and reads x[j + 2], x[j + 3].
        auto padded = [&](double idx1) -> double {
            const std::ptrdiff_t i = static_cast<std::ptrdiff_t>(idx1);
            if (ni == 0) return kNaN;
            if (i == 1 || i == 2) return x.front();
            if (i == ni + 3 || i == ni + 4) return x.back();
            if (i >= 3 && i <= ni + 2) return x[static_cast<std::size_t>(i - 3)];
            return kNaN;
        };
        const double xa = padded(j + 2), xb = padded(j + 3);
        double qs = xa;
        if (h == 1) qs = xb;
        const bool other = (0 < h) && (h < 1) && (xa != xb);
        const bool other_na = std::isnan(xa) || std::isnan(xb);
        if (other || ((0 < h) && (h < 1) && other_na)) qs = (1 - h) * xa + h * xb;
        out[k] = qs;
    }
    return 0;
}


EDI_STATS_R_ARITH_END

// ---------------------------------------------------------------------------
// Normal distribution (R src/nmath/pnorm.c, qnorm.c, dnorm.c), non-log scale
// ---------------------------------------------------------------------------

// Cody's algorithm (ACM TOMS 715) as implemented in R's pnorm_both().
// i_tail: 0 lower, 1 upper, 2 both.
inline void pnorm_both(double x, double* cum, double* ccum, int i_tail) {
    static const double a[5] = {
        2.2352520354606839287, 161.02823106855587881, 1067.6894854603709582,
        18154.981253343561249, 0.065682337918207449113
    };
    static const double b[4] = {
        47.20258190468824187, 976.09855173777669322, 10260.932208618978205,
        45507.789335026729956
    };
    static const double c[9] = {
        0.39894151208813466764, 8.8831497943883759412, 93.506656132177855979,
        597.27027639480026226, 2494.5375852903726711, 6848.1904505362823326,
        11602.651437647350124, 9842.7148383839780218, 1.0765576773720192317e-8
    };
    static const double d[8] = {
        22.266688044328115691, 235.38790178262499861, 1519.377599407554805,
        6485.558298266760755, 18615.571640885098091, 34900.952721145977266,
        38912.003286093271411, 19685.429676859990727
    };
    static const double p[6] = {
        0.21589853405795699, 0.1274011611602473639, 0.022235277870649807,
        0.001421619193227893466, 2.9112874951168792e-5, 0.02307344176494017303
    };
    static const double q[5] = {
        1.28426009614491121, 0.468238212480865118, 0.0659881378689285515,
        0.00378239633202758244, 7.29751555083966205e-5
    };
    double xden, xnum, temp, del, xsq, y;
    if (std::isnan(x)) { *cum = *ccum = x; return; }
    const double eps = DBL_EPSILON * 0.5;
    const bool lower = i_tail != 1, upper = i_tail != 0;
    y = std::fabs(x);
    auto do_del = [&](double X) {
        xsq = std::ldexp(std::trunc(std::ldexp(X, 4)), -4);
        del = (X - xsq) * (X + xsq);
        *cum = std::exp(-xsq * std::ldexp(xsq, -1)) * std::exp(-std::ldexp(del, -1)) * temp;
        *ccum = 1.0 - *cum;
    };
    auto swap_tail = [&]() {
        if (x > 0.) {
            temp = *cum;
            if (lower) *cum = *ccum;
            *ccum = temp;
        }
    };
    if (y <= 0.67448975) {
        if (y > eps) {
            xsq = x * x;
            xnum = a[4] * xsq;
            xden = xsq;
            for (int i = 0; i < 3; ++i) {
                xnum = (xnum + a[i]) * xsq;
                xden = (xden + b[i]) * xsq;
            }
        } else {
            xnum = xden = 0.0;
        }
        temp = x * (xnum + a[3]) / (xden + b[3]);
        if (lower) *cum = 0.5 + temp;
        if (upper) *ccum = 0.5 - temp;
    } else if (y <= kSqrt32) {
        xnum = c[8] * y;
        xden = y;
        for (int i = 0; i < 7; ++i) {
            xnum = (xnum + c[i]) * y;
            xden = (xden + d[i]) * y;
        }
        temp = (xnum + c[7]) / (xden + d[7]);
        do_del(y);
        swap_tail();
    } else if ((lower && -38.4674 < x && x < 8.2924) || (upper && -8.2924 < x && x < 38.4674)) {
        xsq = 1.0 / (x * x);
        xnum = p[5] * xsq;
        xden = xsq;
        for (int i = 0; i < 4; ++i) {
            xnum = (xnum + p[i]) * xsq;
            xden = (xden + q[i]) * xsq;
        }
        temp = xsq * (xnum + p[4]) / (xden + q[4]);
        temp = (kInvSqrt2Pi - temp) / y;
        do_del(x);
        swap_tail();
    } else {
        if (x > 0) { *cum = 1.; *ccum = 0.; }
        else { *cum = 0.; *ccum = 1.; }
    }
}

inline double pnorm(double x, bool lower_tail = true) {
    if (std::isnan(x)) return x;
    if (!std::isfinite(x)) return (x < 0) ? (lower_tail ? 0. : 1.) : (lower_tail ? 1. : 0.);
    double p, cp;
    pnorm_both(x, &p, &cp, lower_tail ? 0 : 1);
    return lower_tail ? p : cp;
}

inline double dnorm(double x) {
    if (std::isnan(x)) return x;
    if (!std::isfinite(x)) return 0.;
    x = std::fabs(x);
    if (x >= 2 * std::sqrt(DBL_MAX)) return 0.;
    if (x < 5) return kInvSqrt2Pi * std::exp(-0.5 * x * x);
    if (x > std::sqrt(-2 * kLn2 * (DBL_MIN_EXP + 1 - DBL_MANT_DIG))) return 0.;
    const double x1 = std::ldexp(std::nearbyint(std::ldexp(x, 16)), -16);
    const double x2 = x - x1;
    return kInvSqrt2Pi * (std::exp(-0.5 * x1 * x1) * std::exp((-0.5 * x2 - x1) * x2));
}

// Wichura's AS 241 as implemented in R's qnorm() (non-log p).
inline double qnorm(double p, bool lower_tail = true) {
    if (std::isnan(p)) return p;
    if (p < 0 || p > 1) return kNaN;
    if (p == 0) return lower_tail ? -kInf : kInf;
    if (p == 1) return lower_tail ? kInf : -kInf;
    const double p_ = lower_tail ? p : (0.5 - p + 0.5);
    const double q = p_ - 0.5;
    double r, val;
    if (std::fabs(q) <= .425) {
        r = .180625 - q * q;
        val = q * (((((((r * 2509.0809287301226727 +
                       33430.575583588128105) * r + 67265.770927008700853) * r +
                     45921.953931549871457) * r + 13731.693765509461125) * r +
                   1971.5909503065514427) * r + 133.14166789178437745) * r +
                 3.387132872796366608)
            / (((((((r * 5226.495278852854561 +
                     28729.085735721942674) * r + 39307.89580009271061) * r +
                   21213.794301586595867) * r + 5394.1960214247511077) * r +
                 687.1870074920579083) * r + 42.313330701600911252) * r + 1.);
        return val;
    }
    const double cval = lower_tail ? (0.5 - p + 0.5) : p; // R_DT_CIv(p)
    const double lp = std::log((q > 0) ? cval : p_);
    r = std::sqrt(-lp);
    if (r <= 5.) {
        r += -1.6;
        val = (((((((r * 7.7454501427834140764e-4 +
                   .0227238449892691845833) * r + .24178072517745061177) *
                 r + 1.27045825245236838258) * r +
                3.64784832476320460504) * r + 5.7694972214606914055) *
              r + 4.6303378461565452959) * r +
             1.42343711074968357734)
            / (((((((r *
                     1.05075007164441684324e-9 + 5.475938084995344946e-4) *
                    r + .0151986665636164571966) * r +
                   .14810397642748007459) * r + .68976733498510000455) *
                 r + 1.6763848301838038494) * r +
                2.05319162663775882187) * r + 1.);
    } else if (r <= 27) {
        r += -5.;
        val = (((((((r * 2.01033439929228813265e-7 +
                   2.71155556874348757815e-5) * r +
                  .0012426609473880784386) * r + .026532189526576123093) *
                r + .29656057182850489123) * r +
               1.7848265399172913358) * r + 5.4637849111641143699) *
             r + 6.6579046435011037772)
            / (((((((r *
                     2.04426310338993978564e-15 + 1.4215117583164458887e-7) *
                    r + 1.8463183175100546818e-5) * r +
                   7.868691311456132591e-4) * r + .0148753612908506148525)
                 * r + .13692988092273580531) * r +
                .59983220655588793769) * r + 1.);
    } else {
        if (r >= 6.4e8) {
            val = r * kSqrt2;
        } else {
            const double s2 = -std::ldexp(lp, 1);
            double x2 = s2 - std::log(k2Pi * s2);
            if (r < 36000.) {
                x2 = s2 - std::log(k2Pi * x2) - 2. / (2. + x2);
                if (r < 840.) {
                    x2 = s2 - std::log(k2Pi * x2) + 2 * std::log1p(-(1 - 1 / (4 + x2)) / (2. + x2));
                    if (r < 109.) {
                        x2 = s2 - std::log(k2Pi * x2) +
                            2 * std::log1p(-(1 - (1 - 5 / (6 + x2)) / (4. + x2)) / (2. + x2));
                        if (r < 55.) {
                            x2 = s2 - std::log(k2Pi * x2) +
                                2 * std::log1p(-(1 - (1 - (5 - 9 / (8. + x2)) / (6. + x2)) / (4. + x2)) / (2. + x2));
                        }
                    }
                }
            }
            val = std::sqrt(x2);
        }
    }
    if (q < 0.0) val = -val;
    return val;
}

// ---------------------------------------------------------------------------
// Brent root finder as in R's uniroot() (R src/library/stats/src/zeroin.c)
// ---------------------------------------------------------------------------

// Not a template, and never inlined: a template would be instantiated (and an
// inlined copy compiled) under the caller's contraction setting, i.e. inside
// the R-level EDI_STATS_R_ARITH region, while R's zeroin is C code compiled
// with R's own flags.
#if defined(__GNUC__) || defined(__clang__)
__attribute__((noinline))
#endif
inline double zeroin2(double ax, double bx, double fa, double fb, double (*f)(double, void*), void* info,
                      double* Tol, int* Maxit) {
    const double EPSILON = DBL_EPSILON;
    double a = ax, b = bx;
    double c = a, fc = fa;
    int maxit = *Maxit + 1;
    const double tol = *Tol;
    if (fa == 0.0) { *Tol = 0.0; *Maxit = 0; return a; }
    if (fb == 0.0) { *Tol = 0.0; *Maxit = 0; return b; }
    while (maxit--) {
        const double prev_step = b - a;
        double tol_act, p, q, new_step;
        if (std::fabs(fc) < std::fabs(fb)) {
            a = b; b = c; c = a;
            fa = fb; fb = fc; fc = fa;
        }
        tol_act = 2 * EPSILON * std::fabs(b) + tol / 2;
        new_step = (c - b) / 2;
        if (std::fabs(new_step) <= tol_act || fb == 0.0) {
            *Maxit -= maxit;
            *Tol = std::fabs(c - b);
            return b;
        }
        if (std::fabs(prev_step) >= tol_act && std::fabs(fa) > std::fabs(fb)) {
            double t1, cb, t2;
            cb = c - b;
            if (a == c) {
                t1 = fb / fa;
                p = cb * t1;
                q = 1.0 - t1;
            } else {
                q = fa / fc; t1 = fb / fc; t2 = fb / fa;
                p = t2 * (cb * q * (q - t1) - (b - a) * (t1 - 1.0));
                q = (q - 1.0) * (t1 - 1.0) * (t2 - 1.0);
            }
            if (p > 0.0) q = -q;
            else p = -p;
            if (p < (0.75 * cb * q - std::fabs(tol_act * q) / 2) && p < std::fabs(prev_step * q / 2))
                new_step = p / q;
        }
        if (std::fabs(new_step) < tol_act) {
            if (new_step > 0.0) new_step = tol_act;
            else new_step = -tol_act;
        }
        a = b; fa = fb;
        b += new_step; fb = (*f)(b, info);
        if ((fb > 0 && fc > 0) || (fb < 0 && fc < 0)) {
            c = a; fc = fa;
        }
    }
    *Tol = std::fabs(c - b);
    *Maxit = -1;
    return b;
}

// Bits of WilcoxTestResult::warnings (R's warning() conditions).
enum WilcoxWarning {
    kWarnCiAllTied = 1,          // "cannot compute confidence interval when all observations are (zero or) tied"
    kWarnConfLevelNotAchievable = 2, // "requested conf.level not achievable"
    kWarnRootNonFinite = 4,      // uniroot: "NA/Inf replaced by maximum positive value" (or -Inf)
    kWarnRootNotConverged = 8,   // uniroot: "_NOT_ converged in 1000 iterations"
    kWarnQnormNaN = 16           // qnorm(p > 1) in the conf.level search ("NaNs produced")
};

// Status codes of WilcoxTestResult::status (R's stop() conditions).
enum WilcoxStatus {
    kWilcoxOk = 0,
    kWilcoxBadArgs = 1,          // invalid mu / conf.level / correct / lengths
    kWilcoxNotEnoughX = 2,       // "not enough (non-missing) 'x' observations"
    kWilcoxNotEnoughY = 3,       // "not enough 'y' observations"
    kWilcoxRootFailed = 4,       // uniroot() stop(): NA end-point value / no sign change / lower >= upper
    kWilcoxOverflow = 5,         // "overflow error; cannot compute exact distribution"
    kWilcoxRError = 6            // a condition where R itself errors (e.g. if (NA)) in the CI search
};

// R's uniroot(f, lower, upper, f.lower, f.upper, tol = tol, maxiter = 1000)$root
// for extendInt = "no". Returns NaN with *status = kWilcoxRootFailed where R stops.
template <class F>
double r_uniroot(F f, double lower, double upper, double f_lower, double f_upper, double tol,
                 int* status, int* warnings, int maxiter = 1000) {
    if (!(lower < upper) || std::isnan(f_lower) || std::isnan(f_upper)) {
        *status = kWilcoxRootFailed;
        return kNaN;
    }
    auto sgn = [](double v) { return (v > 0) - (v < 0); };
    if (!(sgn(f_lower) * sgn(f_upper) <= 0)) {
        *status = kWilcoxRootFailed;
        return kNaN;
    }
    const double fl = std::max(std::min(f_lower, DBL_MAX), -DBL_MAX);
    const double fu = std::max(std::min(f_upper, DBL_MAX), -DBL_MAX);
    struct Info {
        F* f;
        int* warnings;
    } info{&f, warnings};
    auto wrapped = [](double xx, void* p) -> double {
        Info* in = static_cast<Info*>(p);
        const double v = (*in->f)(xx);
        if (!std::isfinite(v)) {
            *in->warnings |= kWarnRootNonFinite;
            return (v == -kInf) ? -DBL_MAX : DBL_MAX;
        }
        return v;
    };
    double t = tol;
    int it = maxiter;
    const double root = zeroin2(lower, upper, fl, fu, +wrapped, &info, &t, &it);
    if (it < 0) *warnings |= kWarnRootNotConverged;
    return root;
}

// ---------------------------------------------------------------------------
// Wilcoxon distributions (R src/nmath/wilcox.c, signrank.c) and the
// Streitberg-Roehmel shift algorithm (R src/library/stats/src/permdist.c)
// ---------------------------------------------------------------------------

// Counts of the Mann-Whitney statistic for samples m, n, k = 0..floor(mn/2),
// by Loeffler's recursion exactly as R's w_fill_to_k().
class WilcoxCounts {
public:
    WilcoxCounts(int m, int n) {
        i_ = std::min(m, n);
        j_ = std::max(m, n);
        u_ = i_ * j_;
        c_ = u_ / 2;
        if (i_ == 0 || j_ == 0) return;
        w_.assign(static_cast<std::size_t>(c_) + 1, 0.0);
        std::vector<int> sigma(static_cast<std::size_t>(c_) + 1, 0);
        for (int k = 0; k <= c_; k++) sigma[k] = sigma_of(k, i_, j_);
        for (int k = 0; k <= c_; k++) {
            if (k == 0) {
                w_[0] = 1;
            } else {
                double s = 0;
                for (int ii = 0; ii < k; ii++) s += w_[ii] * sigma[k - ii];
                w_[k] = s / k;
            }
        }
    }
    double operator()(int k) const {
        if (k < 0 || k > u_) return 0;
        if (k > c_) k = u_ - k;
        if (i_ == 0 || j_ == 0 || k == 0) return (k == 0);
        return w_[k];
    }
private:
    static int sigma_of(int k, int m, int n) {
        int s = 0;
        const int iter1 = m < k ? m : k;
        const int iter2 = m + n < k ? m + n : k;
        for (int d = 1; d <= iter1; d++) s += (k % d == 0) * d;
        for (int d = n + 1; d <= iter2; d++) s -= (k % d == 0) * d;
        return s;
    }
    int i_ = 0, j_ = 0, u_ = 0, c_ = 0;
    std::vector<double> w_;
};

inline double pwilcox(double q, double m, double n, bool lower_tail) {
    if (std::isnan(q) || std::isnan(m) || std::isnan(n)) return q + m + n;
    if (!std::isfinite(m) || !std::isfinite(n)) return kNaN;
    m = std::nearbyint(m);
    n = std::nearbyint(n);
    if (m <= 0 || n <= 0) return kNaN;
    q = std::floor(q + 1e-7);
    if (q < 0.0) return lower_tail ? 0. : 1.;
    if (q >= m * n) return lower_tail ? 1. : 0.;
    const int mm = static_cast<int>(m), nn = static_cast<int>(n);
    WilcoxCounts cw(mm, nn);
    const double c = choose(m + n, n);
    double p = 0;
    if (q <= (m * n / 2)) {
        for (int i = 0; i <= q; i++) p += cw(i) / c;
    } else {
        q = m * n - q;
        for (int i = 0; i < q; i++) p += cw(i) / c;
        lower_tail = !lower_tail;
    }
    return lower_tail ? p : (0.5 - p + 0.5);
}

inline double qwilcox(double x, double m, double n) {
    if (std::isnan(x) || std::isnan(m) || std::isnan(n)) return x + m + n;
    if (!std::isfinite(x) || !std::isfinite(m) || !std::isfinite(n)) return kNaN;
    if (x < 0 || x > 1) return kNaN;
    m = std::nearbyint(m);
    n = std::nearbyint(n);
    if (m <= 0 || n <= 0) return kNaN;
    if (x == 0) return 0;
    if (x == 1) return m * n;
    const int mm = static_cast<int>(m), nn = static_cast<int>(n);
    WilcoxCounts cw(mm, nn);
    const double c = choose(m + n, n);
    double p = 0.;
    int q = 0;
    if (x <= 0.5) {
        x = x - 10 * DBL_EPSILON;
        for (;;) {
            p += cw(q) / c;
            if (p >= x) break;
            q++;
        }
    } else {
        x = 1 - x + 10 * DBL_EPSILON;
        for (;;) {
            p += cw(q) / c;
            if (p > x) {
                q = static_cast<int>(m * n - q);
                break;
            }
            q++;
        }
    }
    return q;
}

// Counts of the signed-rank statistic, k = 0..floor(n(n+1)/4) (R's csignrank()).
class SignrankCounts {
public:
    explicit SignrankCounts(int n) : n_(n) {
        u_ = n * (n + 1) / 2;
        c_ = u_ / 2;
        w_.assign(static_cast<std::size_t>(c_) + 1, 0.0);
        if (n == 1) return;
        w_[0] = 1.;
        if (c_ >= 1) w_[1] = 1.;
        for (int j = 2; j < n + 1; ++j) {
            const int end = std::min(j * (j + 1) / 2, c_);
            for (int i = end; i >= j; --i) w_[i] += w_[i - j];
        }
    }
    double operator()(int k) const {
        if (k < 0 || k > u_) return 0;
        if (k > c_) k = u_ - k;
        if (n_ == 1) return 1.;
        return w_[k];
    }
private:
    int n_, u_, c_;
    std::vector<double> w_;
};

inline double psignrank(double x, double n, bool lower_tail) {
    if (std::isnan(x) || std::isnan(n)) return x + n;
    if (!std::isfinite(n)) return kNaN;
    n = std::nearbyint(n);
    if (n <= 0) return kNaN;
    x = std::floor(x + 1e-7);
    if (x < 0.0) return lower_tail ? 0. : 1.;
    if (x >= n * (n + 1) / 2) return lower_tail ? 1. : 0.;
    const int nn = static_cast<int>(n);
    SignrankCounts cs(nn);
    const double f = std::exp(-n * kLn2);
    double p = 0;
    if (x <= (n * (n + 1) / 4)) {
        for (int i = 0; i <= x; i++) p += cs(i) * f;
    } else {
        x = n * (n + 1) / 2 - x;
        for (int i = 0; i < x; i++) p += cs(i) * f;
        lower_tail = !lower_tail;
    }
    return lower_tail ? p : (0.5 - p + 0.5);
}

inline double qsignrank(double x, double n) {
    if (std::isnan(x) || std::isnan(n)) return x + n;
    if (!std::isfinite(x) || !std::isfinite(n)) return kNaN;
    if (x < 0 || x > 1) return kNaN;
    n = std::nearbyint(n);
    if (n <= 0) return kNaN;
    if (x == 0) return 0;
    if (x == 1) return n * (n + 1) / 2;
    const int nn = static_cast<int>(n);
    SignrankCounts cs(nn);
    const double f = std::exp(-n * kLn2);
    double p = 0;
    int q = 0;
    if (x <= 0.5) {
        x = x - 10 * DBL_EPSILON;
        for (;;) {
            p += cs(q) * f;
            if (p >= x) break;
            q++;
        }
    } else {
        x = 1 - x + 10 * DBL_EPSILON;
        for (;;) {
            p += cs(q) * f;
            if (p > x) {
                q = static_cast<int>(n * (n + 1) / 2 - q);
                break;
            }
            q++;
        }
    }
    return q;
}

// dpermdist1(sorted integer scores): density of sum of the positive-signed
// scores, support 0..sum(scores). Returns false on overflow.
inline bool dpermdist1(const std::vector<int>& sc, std::vector<double>& dH) {
    long long sum_a = 0;
    for (int v : sc) {
        sum_a += v;
        if (sum_a >= INT32_MAX) return false;
    }
    dH.assign(static_cast<std::size_t>(sum_a) + 1, 0.0);
    dH[0] = 1.0;
    long long s_a = 0;
    for (std::size_t k = 0; k < sc.size(); k++) {
        s_a += sc[k];
        for (long long i = s_a; i >= sc[k]; i--) dH[i] += dH[i - sc[k]];
    }
    double msum = 0.0;
    for (long long i = 0; i <= sum_a; i++) {
        if (!std::isfinite(dH[i])) return false;
        msum += dH[i];
    }
    if (!std::isfinite(msum) || msum == 0.0) return false;
    for (long long i = 0; i <= sum_a; i++) dH[i] /= msum;
    return true;
}

// dpermdist2(sorted integer scores, m): density of the sum of the first m
// scores under permutation; out[k-1] = P(sum = k), k = 1..sum_b.
inline bool dpermdist2(const std::vector<int>& sc, int m, std::vector<double>& out) {
    const long long n = static_cast<long long>(sc.size());
    const long long sum_a = m;
    long long sum_b = 0;
    for (long long i = n - sum_a; i < n; i++) {
        sum_b += sc[i];
        if (sum_b >= INT32_MAX) return false;
    }
    const long long sum_bp1 = sum_b + 1;
    if ((sum_a + 1) > INT32_MAX / sum_bp1) return false;
    std::vector<double> dH(static_cast<std::size_t>((sum_a + 1) * sum_bp1), 0.0);
    dH[0] = 1.0;
    long long s_a = 0, s_b = 0;
    for (long long k = 0; k < n; k++) {
        s_a += 1;
        s_b += sc[k];
        const long long min_b = std::min(sum_b, s_b);
        for (long long i = std::min(sum_a, s_a); i >= 1; i--) {
            const long long idx = i * sum_bp1;
            const long long idx2 = (i - 1) * sum_bp1 - sc[k];
            for (long long j = min_b; j >= sc[k]; j--) dH[idx + j] += dH[idx2 + j];
        }
    }
    out.assign(static_cast<std::size_t>(sum_b), 0.0);
    const long long idx = sum_a * sum_bp1 + 1;
    double msum = 0.0;
    for (long long j = 0; j < sum_b; j++) {
        if (!std::isfinite(dH[idx + j])) return false;
        out[j] = dH[idx + j];
        msum += out[j];
    }
    if (!std::isfinite(msum) || msum == 0.0) return false;
    for (long long j = 0; j < sum_b; j++) out[j] /= msum;
    return true;
}

// ---------------------------------------------------------------------------
// Ranking helpers
// ---------------------------------------------------------------------------

// rank(v, ties.method = "average"); returns sum over tie groups of t^3 - t
// (R's sum(table(r)^3 - table(r))) and whether any ties exist.
inline double rank_average(const std::vector<double>& v, std::vector<double>& r,
                           std::vector<std::size_t>& idx, bool* ties = nullptr) {
    const std::size_t n = v.size();
    r.resize(n);
    idx.resize(n);
    std::iota(idx.begin(), idx.end(), std::size_t(0));
    std::sort(idx.begin(), idx.end(), [&](std::size_t a, std::size_t b) { return v[a] < v[b]; });
    long double tsum = 0.0L;
    bool any_ties = false;
    std::size_t i = 0;
    while (i < n) {
        std::size_t j = i;
        while (j + 1 < n && v[idx[j + 1]] == v[idx[i]]) j++;
        const double rk = static_cast<double>(i + j + 2) / 2.;
        for (std::size_t k = i; k <= j; k++) r[idx[k]] = rk;
        const double t = static_cast<double>(j - i + 1);
        if (j > i) any_ties = true;
        tsum += static_cast<long double>(r_pow(t, 3.0) - t);
        i = j + 1;
    }
    if (ties) *ties = any_ties;
    return static_cast<double>(tsum);
}

// R's median() of a vector (sorted copy, mean of the two middle values).
inline double median_of(std::vector<double> v) {
    const std::size_t n = v.size();
    if (n == 0) return kNaN;
    const std::size_t half = (n + 1) / 2; // 1-based
    std::sort(v.begin(), v.end());
    if (n % 2 == 1) return v[half - 1];
    const long double s = (static_cast<long double>(v[half - 1]) + v[half]) / 2.0L;
    return static_cast<double>(s);
}

EDI_STATS_R_ARITH_BEGIN

// stats:::.zapsmall.r(x, digits): round to digits significant to the 75%
// quantile of the finite non-zero |x|.
inline void zapsmall_r(std::vector<double>& x, double digits) {
    if (x.empty()) return;
    std::vector<double> ax;
    ax.reserve(x.size());
    for (double v : x) if (std::isfinite(v) && std::fabs(v) > 0) ax.push_back(std::fabs(v));
    double mx = 0;
    if (!ax.empty()) {
        const double pr = 0.75;
        quantile(ax.data(), ax.size(), &pr, 1, 7, false, &mx);
    }
    if (std::isinf(mx) && std::isinf(digits)) return;
    const double dg = (mx > 0) ? std::max(-324.0, digits - std::log10(mx)) : digits;
    for (double& v : x) v = fround(v, dg);
}

// ---------------------------------------------------------------------------
// stats::wilcox.test (R 4.7.0-devel semantics; see the file header)
// ---------------------------------------------------------------------------

struct WilcoxTestOptions {
    int alternative = kTwoSided;
    double mu = 0.0;
    bool paired = false;
    int exact = -1;          // -1: NULL (exact iff n < 50 [both n < 50]); 0: FALSE; 1: TRUE
    int correct = 0;         // R's internal coding: TRUE -> 0, FALSE -> -1, or 0..3 (Edgeworth terms)
    bool conf_int = false;
    double conf_level = 0.95;
    double tol_root = 1e-4;
    double digits_rank = 7;  // +Inf for the pre-4.7 default
    double digits_zap = kNaN; // NaN: same as digits_rank (R's default digits.zap = digits.rank)
};

struct WilcoxTestResult {
    double statistic = kNaN;  // V (one-sample / paired) or W (two-sample)
    double p_value = kNaN;
    double conf_low = kNaN;
    double conf_high = kNaN;
    double conf_level = kNaN; // attr(conf.int, "conf.level") (achieved for exact CIs)
    double estimate = kNaN;   // (pseudo)median / difference in location
    bool exact = false;       // the exact branch was used
    bool two_sample = false;
    int warnings = 0;         // WilcoxWarning bits
    int status = kWilcoxOk;   // WilcoxStatus
};

namespace detail {

inline void signif_in_place(std::vector<double>& v, double digits) {
    if (std::isfinite(digits)) for (double& e : v) e = fprec(e, digits);
}

// .psignrank(q, n, z, lower.tail) with a tie-aware rank vector z.
inline bool psignrank_ties(double q, double n, const std::vector<double>& z, bool lower_tail, double* out) {
    bool all_int = true;
    for (double e : z) if (e != std::floor(e)) { all_int = false; break; }
    const int f = all_int ? 1 : 2;
    std::vector<int> sc(z.size());
    for (std::size_t i = 0; i < z.size(); i++) sc[i] = static_cast<int>(f * z[i]);
    std::sort(sc.begin(), sc.end());
    std::vector<double> d;
    if (!dpermdist1(sc, d)) return false;
    const long long smax = static_cast<long long>(n * (n + 1) / 2) * (f == 1 ? 1 : 2); // grid size - 1
    const long long dlen = static_cast<long long>(d.size());
    long double ylow = 0.0L;
    for (long long g = 0; g <= smax; g++) {
        const double s = (f == 1) ? static_cast<double>(g) : static_cast<double>(g) / 2;
        const long long xi = static_cast<long long>(f * s);
        const double dens = (xi < dlen) ? d[xi] : 0.0;
        if (s < q + 1e-08) ylow += dens;
    }
    const double y = static_cast<double>(ylow);
    if (lower_tail) { *out = std::min(y, 1.0); return true; }
    double r = 1 - y;
    if (std::fabs(y - 1) < 0.015625) {
        long double yu = 0.0L;
        for (long long g = 0; g <= smax; g++) {
            const double s = (f == 1) ? static_cast<double>(g) : static_cast<double>(g) / 2;
            const long long xi = static_cast<long long>(f * s);
            const double dens = (xi < dlen) ? d[xi] : 0.0;
            if (s >= q + 1e-08) yu += dens;
        }
        r = static_cast<double>(yu);
    }
    *out = r;
    return true;
}

// Density of the tie-aware rank-sum statistic over its grid (shared by the
// two-sample exact p-value and CI); returns false on overflow.
struct PermDist2 {
    int f = 1;
    double m = 0, n = 0;
    std::vector<double> d;
    bool build(const std::vector<double>& z, double m_, double n_) {
        m = m_; n = n_;
        bool all_int = true;
        for (double e : z) if (e != std::floor(e)) { all_int = false; break; }
        f = all_int ? 1 : 2;
        std::vector<int> sc(z.size());
        for (std::size_t i = 0; i < z.size(); i++) sc[i] = static_cast<int>(f * z[i]);
        std::sort(sc.begin(), sc.end());
        return dpermdist2(sc, static_cast<int>(m), d);
    }
    // .pwilcox(q, m, n, z, lower.tail)
    double p(double q, bool lower_tail) const {
        const long long gmax = static_cast<long long>(m * n) * (f == 1 ? 1 : 2);
        const long long dlen = static_cast<long long>(d.size());
        auto dens_at = [&](double s) {
            const double xv = f * (s + m * (m + 1) / 2);
            const long long xi = static_cast<long long>(xv);
            return (xi >= 1 && xi <= dlen && static_cast<double>(xi) == xv) ? d[xi - 1] : 0.0;
        };
        long double ylow = 0.0L;
        for (long long g = 0; g <= gmax; g++) {
            const double s = (f == 1) ? static_cast<double>(g) : static_cast<double>(g) / 2;
            if (s < q + 1e-08) ylow += dens_at(s);
        }
        const double y = static_cast<double>(ylow);
        if (lower_tail) return std::min(y, 1.0);
        double r = 1 - y;
        if (std::fabs(y - 1) < 0.015625) {
            long double yu = 0.0L;
            for (long long g = 0; g <= gmax; g++) {
                const double s = (f == 1) ? static_cast<double>(g) : static_cast<double>(g) / 2;
                if (s >= q + 1e-08) yu += dens_at(s);
            }
            r = static_cast<double>(yu);
        }
        return r;
    }
};

inline double cont_correction(int alternative, double z) {
    switch (alternative) {
    case kGreater: return 0.5;
    case kLess: return -0.5;
    default: return ((z > 0) - (z < 0)) * 0.5;
    }
}

// Exact CI search over the sorted Walsh averages / pairwise differences
// (R's lower()/upper() closures for the tie-aware exact CI).
template <class PT>
inline void exact_ci_search(const std::vector<double>& diffs, PT&& ptail, int alternative, double alpha,
                            double toler, double* lo, double* hi, double* achieved, int* status) {
    const std::size_t n_d = diffs.size();
    auto lower = [&](double a, double* pi_out) -> double {
        a = a + toler;
        double pi = 0, mu = -kInf;
        double pv;
        if (!ptail(diffs[0] - 1, false, &pv)) { *status = kWilcoxOverflow; return kNaN; }
        if (pv > a) { *pi_out = pi; return mu; }
        for (std::size_t k = 0; k + 1 < n_d; k++) {
            if (!ptail((diffs[k] + diffs[k + 1]) / 2, false, &pv)) { *status = kWilcoxOverflow; return kNaN; }
            if (pv > a) { mu = diffs[k]; break; }
            pi = pv;
        }
        if (!std::isfinite(mu)) mu = diffs[n_d - 1];
        *pi_out = pi;
        return mu;
    };
    auto upper = [&](double a, double* pi_out) -> double {
        a = a + toler;
        double pi = 0, mu = kInf;
        double pv;
        if (!ptail(diffs[n_d - 1] + 1, true, &pv)) { *status = kWilcoxOverflow; return kNaN; }
        if (pv > a) { *pi_out = pi; return mu; }
        // R: for (k in seq(n.d - 1L, 1L)); seq(0, 1) when n.d == 1 visits k = 0, 1
        if (n_d >= 2) {
            for (std::size_t k = n_d - 1; k >= 1; k--) {
                if (!ptail((diffs[k - 1] + diffs[k]) / 2, true, &pv)) { *status = kWilcoxOverflow; return kNaN; }
                if (pv > a) { mu = diffs[k]; break; }
                pi = pv;
            }
        } else {
            // k = 0: (diffs[0] + diffs[1]) / 2 is NA in R -> ptail(NA) -> error in `if`
            *status = kWilcoxRError;
            return kNaN;
        }
        if (!std::isfinite(mu)) mu = diffs[0];
        *pi_out = pi;
        return mu;
    };
    double pl = 0, pu = 0;
    switch (alternative) {
    case kTwoSided:
        *lo = lower(alpha / 2, &pl);
        if (*status) return;
        *hi = upper(alpha / 2, &pu);
        *achieved = pl + pu;
        break;
    case kGreater:
        *lo = lower(alpha, &pl);
        *hi = kInf;
        *achieved = pl;
        break;
    default:
        *lo = -kInf;
        *hi = upper(alpha, &pu);
        *achieved = pu;
        break;
    }
}

} // namespace detail

inline WilcoxTestResult wilcox_test(const double* x_in, std::size_t nx_in, const double* y_in, std::size_t ny_in,
                                    bool has_y, const WilcoxTestOptions& opt) {
    WilcoxTestResult res;
    const int alternative = opt.alternative;
    const double mu = opt.mu;
    if (!std::isfinite(mu) || alternative < 0 || alternative > 2 || opt.correct < -1 || opt.correct > 3) {
        res.status = kWilcoxBadArgs;
        return res;
    }
    if (opt.conf_int && !(std::isfinite(opt.conf_level) && opt.conf_level > 0 && opt.conf_level < 1)) {
        res.status = kWilcoxBadArgs;
        return res;
    }
    if (!has_y && opt.paired) { res.status = kWilcoxBadArgs; return res; }
    const double digits_rank = opt.digits_rank;
    const double digits_zap = std::isnan(opt.digits_zap) ? digits_rank : opt.digits_zap;
    const double tol_root = opt.tol_root;
    const int correct = opt.correct;
    std::vector<double> x, y;
    bool two_sample = false;
    if (has_y) {
        if (opt.paired) {
            if (nx_in != ny_in) { res.status = kWilcoxBadArgs; return res; }
            for (std::size_t i = 0; i < nx_in; i++)
                if (!std::isnan(x_in[i]) && !std::isnan(y_in[i])) x.push_back(x_in[i] - y_in[i]);
        } else {
            for (std::size_t i = 0; i < ny_in; i++) if (!std::isnan(y_in[i])) y.push_back(y_in[i]);
            two_sample = true;
            for (std::size_t i = 0; i < nx_in; i++) x.push_back(x_in[i]);
        }
    } else {
        for (std::size_t i = 0; i < nx_in; i++) x.push_back(x_in[i]);
    }
    x.erase(std::remove_if(x.begin(), x.end(), [](double v) { return std::isnan(v); }), x.end());
    if (x.size() < 1) { res.status = kWilcoxNotEnoughX; return res; }
    res.two_sample = two_sample;
    std::vector<double> r;
    std::vector<std::size_t> idx;
    const double alpha0 = 1 - opt.conf_level;
    const double toler = 10 * DBL_EPSILON;

    if (!two_sample) {
        // ---------------- one-sample / paired ----------------
        const double n = static_cast<double>(x.size());
        const bool exact = (opt.exact < 0) ? (n < 50) : (opt.exact == 1);
        res.exact = exact;
        std::vector<double> xs(x);
        for (double& v : xs) v -= mu;
        detail::signif_in_place(xs, digits_rank);
        if (std::isfinite(digits_zap)) zapsmall_r(xs, digits_zap);
        std::vector<double> ax(xs.size());
        for (std::size_t i = 0; i < xs.size(); i++) ax[i] = std::fabs(xs[i]);
        bool ties = false;
        const double tie_sum = rank_average(ax, r, idx, &ties);
        bool zero = false;
        double k0 = 0;
        long double vsum = 0.0L;
        std::vector<double> w_nonzero;
        for (std::size_t i = 0; i < xs.size(); i++) {
            if (xs[i] == 0) { zero = true; k0 += 1; }
            else w_nonzero.push_back(r[i]);
            if (xs[i] > 0) vsum += r[i];
        }
        const double V = static_cast<double>(vsum);
        res.statistic = V;
        if (exact) {
            const bool use_z = ties || zero;
            // p-value
            auto ps = [&](double q, bool lower_tail, double* out) -> bool {
                if (!use_z) { *out = psignrank(q, n, lower_tail); return true; }
                return detail::psignrank_ties(q, n, w_nonzero, lower_tail, out);
            };
            double pv = kNaN, p1;
            if (alternative == kTwoSided) {
                double m;
                if (!use_z) m = n * (n + 1) / 4;
                else {
                    long double sz = 0.0L;
                    for (double e : w_nonzero) sz += e;
                    m = static_cast<double>(sz) / 2;
                }
                const bool ok = (V > m) ? ps(V - 1.0 / 4, false, &p1) : ps(V, true, &p1);
                if (!ok) { res.status = kWilcoxOverflow; return res; }
                pv = std::min(2 * p1, 1.0);
            } else if (alternative == kGreater) {
                if (!ps(V - 1.0 / 4, false, &pv)) { res.status = kWilcoxOverflow; return res; }
            } else {
                if (!ps(V, true, &pv)) { res.status = kWilcoxOverflow; return res; }
            }
            res.p_value = pv;
            if (opt.conf_int) {
                const double alpha = alpha0;
                const std::size_t nn = x.size();
                std::vector<double> diffs;
                diffs.reserve(nn * (nn + 1) / 2);
                for (std::size_t i = 0; i < nn; i++)
                    for (std::size_t j = i; j < nn; j++) diffs.push_back(x[i] + x[j]);
                std::sort(diffs.begin(), diffs.end());
                for (double& dv : diffs) dv /= 2;
                double achieved = 0, lo = kNaN, hi = kNaN;
                if (!use_z) {
                    const double N2 = n * (n + 1) / 2;
                    auto run = [&](double a, bool two, int side) {
                        double qu = qsignrank(a, n);
                        if (psignrank(qu, n, true) <= a + toler) qu = qu + 1;
                        if (qu == 0) { achieved = 0; lo = -kInf; hi = kInf; return; }
                        const double ql = N2 - qu;
                        achieved = (two ? 2 : 1) * psignrank(std::trunc(qu) - 1, n, true);
                        if (side <= 0) lo = diffs[static_cast<std::size_t>(qu) - 1];
                        if (side >= 0) hi = diffs[static_cast<std::size_t>(ql + 1) - 1];
                        if (side > 0) lo = -kInf;
                        if (side < 0) hi = kInf;
                    };
                    if (alternative == kTwoSided) run(alpha / 2, true, 0);
                    else if (alternative == kGreater) run(alpha, false, -1);
                    else run(alpha, false, 1);
                } else {
                    std::vector<double> xt(nn), at(nn), zt;
                    std::vector<std::size_t> it;
                    auto ptail = [&](double m, bool lower_tail, double* out) -> bool {
                        for (std::size_t i = 0; i < nn; i++) xt[i] = x[i] - m;
                        detail::signif_in_place(xt, digits_rank);
                        if (std::isfinite(digits_zap)) zapsmall_r(xt, digits_zap);
                        for (std::size_t i = 0; i < nn; i++) at[i] = std::fabs(xt[i]);
                        rank_average(at, zt, it);
                        long double vs = 0.0L;
                        for (std::size_t i = 0; i < nn; i++) if (xt[i] > 0) vs += zt[i];
                        const double v = static_cast<double>(vs);
                        return lower_tail ? detail::psignrank_ties(v, n, zt, true, out)
                                          : detail::psignrank_ties(v, n, zt, false, out);
                    };
                    detail::exact_ci_search(diffs, ptail, alternative, alpha, toler, &lo, &hi, &achieved, &res.status);
                    if (res.status) return res;
                }
                res.conf_low = lo;
                res.conf_high = hi;
                res.conf_level = 1 - achieved;
                res.estimate = median_of(diffs);
            }
        } else {
            // asymptotic
            double MEAN = n * (n + 1) / 4;
            double Var = MEAN * (2 * n + 1) / 6;
            if (ties) Var = Var - tie_sum / 48;
            if (zero) {
                MEAN = MEAN - k0 * (k0 + 1) / 4;
                Var = Var - k0 * ((k0 + 1) * (k0 + 1)) / 16; // R: k * (k + 1)^2 / 16
            }
            const double sd = std::sqrt(Var);
            double z = V - MEAN;
            if (z == 0 && sd == 0) {
                res.p_value = 1;
            } else {
                const double CORRECTION = (correct >= 0) ? detail::cont_correction(alternative, z) : 0;
                z = (z - CORRECTION) / sd;
                const bool simplify = !(ties || zero);
                auto F = [&](double zz, bool lower_tail) {
                    const double yv = pnorm(zz, lower_tail);
                    if (correct < 1) return yv;
                    double la4, la6 = 0, nn2n = 0;
                    if (simplify) {
                        const double n4 = (n + 1) * 3 * n - 1;
                        nn2n = n * (n + 1) * (2 * n + 1);
                        const double d4 = 10 * nn2n;
                        la4 = -n4 / d4;
                    } else {
                        long double s4 = 0.0L;
                        for (double e : w_nonzero) s4 += r_pow(e, 4.0);
                        la4 = -static_cast<double>(s4) / r_pow(sd, 4.0) / 192;
                    }
                    const double z2 = zz * zz;
                    double e = la4 * zz * (z2 - 3);
                    if (correct > 1) {
                        if (simplify) {
                            const double n6 = 4 * (((3 * n + 6) * (n * n) - 3) * n + 1);
                            const double d6 = 35 * (nn2n * nn2n);
                            la6 = n6 / d6;
                        } else {
                            long double s6 = 0.0L;
                            for (double ee : w_nonzero) s6 += r_pow(ee, 6.0);
                            la6 = static_cast<double>(s6) / r_pow(sd, 6.0) / 2880;
                        }
                        e = e + la6 * zz * ((z2 - 10) * z2 + 15);
                    }
                    if (correct > 2) e = e + (la4 * la4) / 2 * zz * (((z2 - 21) * z2 + 105) * z2 - 105);
                    return std::min(1.0, std::max(yv + (lower_tail ? -e : e) * dnorm(zz), 0.0));
                };
                if (alternative == kLess) res.p_value = F(z, true);
                else if (alternative == kGreater) res.p_value = F(z, false);
                else {
                    const double p = F(z, true);
                    res.p_value = 2 * std::min(p, (p < 0.99999) ? 1 - p : F(z, false));
                }
            }
            if (opt.conf_int) {
                double alpha = alpha0;
                double conf_level = opt.conf_level;
                const std::size_t nn = x.size();
                double mumin = x[0], mumax = x[0];
                for (double v : x) { mumin = std::min(mumin, v); mumax = std::max(mumax, v); }
                bool corr_on = (correct >= 0);
                std::vector<double> xd, axd, dr;
                std::vector<std::size_t> it;
                auto W = [&](double d) -> double {
                    xd.clear();
                    for (std::size_t i = 0; i < nn; i++) { const double v = x[i] - d; if (v != 0) xd.push_back(v); }
                    const double nxd = static_cast<double>(xd.size());
                    axd.resize(xd.size());
                    for (std::size_t i = 0; i < xd.size(); i++) axd[i] = std::fabs(xd[i]);
                    detail::signif_in_place(axd, digits_rank); // abs(signif(xd)) == signif(abs(xd))
                    const double ts = rank_average(axd, dr, it);
                    long double s = 0.0L;
                    for (std::size_t i = 0; i < xd.size(); i++) if (xd[i] > 0) s += dr[i];
                    const double zd = static_cast<double>(s) - nxd * (nxd + 1) / 4;
                    const double SIGMA = std::sqrt(nxd * (nxd + 1) * (2 * nxd + 1) / 24 - ts / 48);
                    if (SIGMA == 0) res.warnings |= kWarnCiAllTied;
                    const double CORR = corr_on ? detail::cont_correction(alternative, zd) : 0;
                    return (zd - CORR) / SIGMA;
                };
                const double Wmumin = W(mumin);
                const double Wmumax = std::isfinite(Wmumin) ? W(mumax) : kNaN;
                if (!std::isfinite(Wmumax)) {
                    res.conf_low = (alternative == kLess) ? -kInf : kNaN;
                    res.conf_high = (alternative == kGreater) ? kInf : kNaN;
                    res.conf_level = 0;
                    res.estimate = (mumin + mumax) / 2;
                } else {
                    auto root = [&](double zq) {
                        auto wdiff = [&](double d) { return W(d) - zq; };
                        return r_uniroot(wdiff, mumin, mumax, Wmumin - zq, Wmumax - zq, tol_root,
                                         &res.status, &res.warnings);
                    };
                    double lo = kNaN, hi = kNaN;
                    auto qn = [&](double p, bool lower_tail) {
                        if (p > 1 || p < 0) { res.status = kWilcoxRError; return kNaN; }
                        return qnorm(p, lower_tail);
                    };
                    if (alternative == kTwoSided) {
                        for (;;) {
                            const double mindiff = Wmumin - qn(alpha / 2, false);
                            const double maxdiff = Wmumax - qn(alpha / 2, true);
                            if (res.status) return res;
                            if (mindiff < 0 || maxdiff > 0) alpha = alpha * 2; else break;
                        }
                    } else if (alternative == kGreater) {
                        for (;;) {
                            const double mindiff = Wmumin - qn(alpha, false);
                            if (res.status) return res;
                            if (mindiff < 0) alpha = alpha * 2; else break;
                        }
                    } else {
                        for (;;) {
                            const double maxdiff = Wmumax - qn(alpha / 2, true);
                            if (res.status) return res;
                            if (maxdiff > 0) alpha = alpha * 2; else break;
                        }
                    }
                    if (alpha >= 1 || 1 - conf_level < alpha * 0.75) {
                        conf_level = 1 - std::min(1.0, alpha);
                        res.warnings |= kWarnConfLevelNotAchievable;
                    }
                    if (alternative == kTwoSided) {
                        if (alpha < 1) {
                            lo = root(qnorm(alpha / 2, false));
                            if (res.status) return res;
                            hi = root(qnorm(alpha / 2, true));
                        } else {
                            lo = hi = median_of(x);
                        }
                    } else if (alternative == kGreater) {
                        lo = (alpha < 1) ? root(qnorm(alpha, false)) : median_of(x);
                        hi = kInf;
                    } else {
                        hi = (alpha < 1) ? root(qnorm(alpha, true)) : median_of(x);
                        lo = -kInf;
                    }
                    if (res.status) return res;
                    res.conf_low = lo;
                    res.conf_high = hi;
                    res.conf_level = conf_level;
                    corr_on = false;
                    const double fl = W(mumin), fu = W(mumax);
                    res.estimate = r_uniroot(W, mumin, mumax, fl, fu, tol_root, &res.status, &res.warnings);
                }
            }
        }
        return res;
    }

    // ---------------- two-sample ----------------
    if (y.size() < 1) { res.status = kWilcoxNotEnoughY; return res; }
    const double n_x = static_cast<double>(x.size()), n_y = static_cast<double>(y.size());
    const std::size_t nxs = x.size(), nys = y.size();
    const bool exact = (opt.exact < 0) ? ((n_x < 50) && (n_y < 50)) : (opt.exact == 1);
    res.exact = exact;
    std::vector<double> comb(nxs + nys);
    for (std::size_t i = 0; i < nxs; i++) comb[i] = x[i] - mu;
    for (std::size_t i = 0; i < nys; i++) comb[nxs + i] = y[i];
    detail::signif_in_place(comb, digits_rank);
    bool ties = false;
    const double tie_sum = rank_average(comb, r, idx, &ties);
    long double rs = 0.0L;
    for (std::size_t i = 0; i < nxs; i++) rs += r[i];
    const double Wst = static_cast<double>(rs) - n_x * (n_x + 1) / 2;
    res.statistic = Wst;
    if (exact) {
        detail::PermDist2 pd;
        if (ties && !pd.build(r, n_x, n_y)) { res.status = kWilcoxOverflow; return res; }
        auto pw = [&](double q, bool lower_tail) { return ties ? pd.p(q, lower_tail) : pwilcox(q, n_x, n_y, lower_tail); };
        if (alternative == kTwoSided) {
            res.p_value = std::min(std::min(2 * pw(Wst, true), 2 * pw(Wst - 1.0 / 4, false)), 1.0);
        } else if (alternative == kGreater) {
            res.p_value = pw(Wst - 1.0 / 4, false);
        } else {
            res.p_value = pw(Wst, true);
        }
        if (opt.conf_int) {
            const double alpha = alpha0;
            std::vector<double> diffs;
            diffs.reserve(nxs * nys);
            for (std::size_t j = 0; j < nys; j++)
                for (std::size_t i = 0; i < nxs; i++) diffs.push_back(x[i] - y[j]);
            std::sort(diffs.begin(), diffs.end());
            double achieved = 0, lo = kNaN, hi = kNaN;
            if (!ties) {
                const double MN = n_x * n_y;
                auto run = [&](double a, bool two, int side) {
                    double qu = qwilcox(a, n_x, n_y);
                    if (pwilcox(qu, n_x, n_y, true) <= a + toler) qu = qu + 1;
                    if (qu == 0) { achieved = 0; lo = -kInf; hi = kInf; return; }
                    const double ql = MN - qu;
                    achieved = (two ? 2 : 1) * pwilcox(std::trunc(qu) - 1, n_x, n_y, true);
                    if (side <= 0) lo = diffs[static_cast<std::size_t>(qu) - 1];
                    if (side >= 0) hi = diffs[static_cast<std::size_t>(ql + 1) - 1];
                    if (side > 0) lo = -kInf;
                    if (side < 0) hi = kInf;
                };
                if (alternative == kTwoSided) run(alpha / 2, true, 0);
                else if (alternative == kGreater) run(alpha, false, -1);
                else run(alpha, false, 1);
            } else {
                std::vector<double> ct(nxs + nys), zt;
                std::vector<std::size_t> it;
                auto ptail = [&](double m, bool lower_tail, double* out) -> bool {
                    for (std::size_t i = 0; i < nxs; i++) ct[i] = x[i] - m;
                    for (std::size_t i = 0; i < nys; i++) ct[nxs + i] = y[i];
                    rank_average(ct, zt, it);
                    long double s = 0.0L;
                    for (std::size_t i = 0; i < nxs; i++) s += zt[i];
                    const double w = static_cast<double>(s) - n_x * (n_x + 1) / 2;
                    detail::PermDist2 pt;
                    if (!pt.build(zt, n_x, n_y)) return false;
                    *out = lower_tail ? pt.p(w, true) : pt.p(w - 1.0 / 4, false);
                    return true;
                };
                detail::exact_ci_search(diffs, ptail, alternative, alpha, toler, &lo, &hi, &achieved, &res.status);
                if (res.status) return res;
            }
            res.conf_low = lo;
            res.conf_high = hi;
            res.conf_level = 1 - achieved;
            res.estimate = median_of(diffs);
        }
        return res;
    }
    // asymptotic two-sample
    const double MEAN = n_x * n_y / 2;
    const double SIGMA = std::sqrt((n_x * n_y / 12) * ((n_x + n_y + 1) - tie_sum / ((n_x + n_y) * (n_x + n_y - 1))));
    {
        double z = Wst - MEAN;
        if (z == 0 && SIGMA == 0) {
            res.p_value = 1;
        } else {
            int corr = correct;
            if (corr > 0 && ties) corr = 0;
            const double CORRECTION = (corr >= 0) ? detail::cont_correction(alternative, z) : 0;
            z = (z - CORRECTION) / SIGMA;
            auto F = [&](double zz, bool lower_tail) {
                const double yv = pnorm(zz, lower_tail);
                if (corr < 1) return yv;
                const double m = n_x, nn = n_y;
                const double mn = m * nn, m2 = m * m, n2 = nn * nn, mpn = m + nn;
                const double mpn1 = mpn + 1;
                const double n3 = mpn1 * mpn - mn;
                const double d3 = 20 * mn * mpn1;
                const double c3 = -n3 / d3;
                const double z2 = zz * zz;
                double e = c3 * zz * (z2 - 3);
                if (corr > 1) {
                    const double n5 = 2 * (m2 * m2 + n2 * n2) + 4 * mn * (m2 + n2) + 6 * m2 * n2 +
                        4 * (m2 * m + n2 * nn) + (7 * mn + mpn - 1) * mpn;
                    const double d5 = 210 * m2 * n2 * (mpn1 * mpn1);
                    const double c5 = n5 / d5;
                    e = e + c5 * zz * ((z2 - 10) * z2 + 15);
                }
                if (corr > 2) e = e + 0.5 * (c3 * c3) * zz * (((z2 - 21) * z2 + 105) * z2 - 105);
                e = e * dnorm(zz);
                return std::min(1.0, std::max(lower_tail ? yv - e : yv + e, 0.0));
            };
            if (alternative == kLess) res.p_value = F(z, true);
            else if (alternative == kGreater) res.p_value = F(z, false);
            else {
                const double p = F(z, true);
                res.p_value = 2 * std::min(p, (p < 0.99999) ? 1 - p : F(z, false));
            }
        }
    }
    if (opt.conf_int) {
        const double alpha = alpha0;
        double xmin = x[0], xmax = x[0], ymin = y[0], ymax = y[0];
        for (double v : x) { xmin = std::min(xmin, v); xmax = std::max(xmax, v); }
        for (double v : y) { ymin = std::min(ymin, v); ymax = std::max(ymax, v); }
        const double mumin = xmin - ymax, mumax = xmax - ymin;
        bool corr_on = (correct >= 0);
        std::vector<double> ct(nxs + nys), dr;
        std::vector<std::size_t> it;
        auto W = [&](double d) -> double {
            for (std::size_t i = 0; i < nxs; i++) ct[i] = x[i] - d;
            for (std::size_t i = 0; i < nys; i++) ct[nxs + i] = y[i];
            detail::signif_in_place(ct, digits_rank);
            const double ts = rank_average(ct, dr, it);
            long double s = 0.0L;
            for (std::size_t i = 0; i < nxs; i++) s += dr[i];
            const double dz = static_cast<double>(s) - n_x * (n_x + 1) / 2 - n_x * n_y / 2;
            const double CORR = corr_on ? detail::cont_correction(alternative, dz) : 0;
            const double SIG = std::sqrt((n_x * n_y / 12) * ((n_x + n_y + 1) - ts / ((n_x + n_y) * (n_x + n_y - 1))));
            if (SIG == 0) res.warnings |= kWarnCiAllTied;
            return (dz - CORR) / SIG;
        };
        const double Wmumin = W(mumin), Wmumax = W(mumax);
        auto root = [&](double zq) -> double {
            const double f_lower = Wmumin - zq;
            if (f_lower <= 0) return mumin;
            const double f_upper = Wmumax - zq;
            if (f_upper >= 0) return mumax;
            auto wdiff = [&](double d) { return W(d) - zq; };
            return r_uniroot(wdiff, mumin, mumax, f_lower, f_upper, tol_root, &res.status, &res.warnings);
        };
        if (alternative == kTwoSided) {
            res.conf_low = root(qnorm(alpha / 2, false));
            if (res.status) return res;
            res.conf_high = root(qnorm(alpha / 2, true));
        } else if (alternative == kGreater) {
            res.conf_low = root(qnorm(alpha, false));
            res.conf_high = kInf;
        } else {
            res.conf_low = -kInf;
            res.conf_high = root(qnorm(alpha, true));
        }
        if (res.status) return res;
        res.conf_level = opt.conf_level;
        corr_on = false;
        const double fl = W(mumin), fu = W(mumax);
        res.estimate = r_uniroot(W, mumin, mumax, fl, fu, tol_root, &res.status, &res.warnings);
    }
    return res;
}

EDI_STATS_R_ARITH_END

} // namespace edi_stats

#if defined(EDI_STATS_POP_GCC_OPTIONS)
#pragma GCC pop_options
#undef EDI_STATS_POP_GCC_OPTIONS
#endif

#undef EDI_STATS_R_ARITH_BEGIN
#undef EDI_STATS_R_ARITH_END

#endif // EDI_STATS_ROUTINES_H
