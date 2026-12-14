#ifndef EDI_SUMMARY_STATS_H
#define EDI_SUMMARY_STATS_H

// Native (R-free, EDI_CORE_ONLY-safe) versions of base R's summary statistics:
// sum() and mean() of a double vector, var() / sd() / cov() / cor() (Pearson),
// median(), mad(), weighted.mean() and ave(x, g) with FUN = mean.
//
// Header-only (inline) in namespace edi_stats::sumstats, so it can be included
// from any unity group and from the Python core build (no Rcpp / R API).
//
// Sources (R is GPL (>= 2); EDI is GPL-3, which is compatible):
//   * r_sum()      R src/main/summary.c rsum()     (long double accumulator)
//   * r_mean()     R src/main/summary.c real_mean() (long double, second
//                  correction pass, overflow retry with x[k] / n terms)
//   * cov_cor()    R src/library/stats/src/cov.c corcov() and its helpers
//                  cov_complete1/2, cov_na_1/2 and cov_pairwise1/2 for the
//                  Pearson case: two-pass means and cross-products in long
//                  double, the same NA rules for every `use` method, the same
//                  zero-sd handling and clamping to [-1, 1] for cor
//   * median()     R stats:::median.default (partial sort, mean() of the two
//                  middle order statistics for even n)
//   * mad()        R stats::mad
//   * weighted_mean() R stats:::weighted.mean.default
//                  (sum((x * w)[w != 0]) / sum(w))
//   * ave_mean()   R stats::ave(x, g) with FUN = mean
// The R-level semantics reproduced are those of R 4.7.0-devel r90668; the
// golden tests in
// R/package_tests/testthat_bulk/test-native-summary-statistics-match-stats.R
// pin them bit for bit.
//
// Floating point: every accumulation is in long double exactly where R uses
// LDOUBLE (80-bit x87 on x86-64; plain double where long double == double).
// Element-wise products that R computes as a separate vector operation
// (x * w in weighted.mean, abs(x - center) in mad) are kept uncontracted
// (no fused multiply-add) by EDI_SUMSTATS_ARITH_BEGIN / _END.

#include <algorithm>
#include <cfloat>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <cstring>
#include <limits>
#include <vector>

#if defined(__clang__)
#define EDI_SUMSTATS_ARITH_BEGIN _Pragma("STDC FP_CONTRACT OFF")
#define EDI_SUMSTATS_ARITH_END _Pragma("STDC FP_CONTRACT DEFAULT")
#elif defined(__GNUC__)
#define EDI_SUMSTATS_ARITH_BEGIN _Pragma("GCC push_options") _Pragma("GCC optimize(\"fp-contract=off\")")
#define EDI_SUMSTATS_ARITH_END _Pragma("GCC pop_options")
#else
#define EDI_SUMSTATS_ARITH_BEGIN
#define EDI_SUMSTATS_ARITH_END
#endif

namespace edi_stats {
namespace sumstats {

EDI_SUMSTATS_ARITH_BEGIN

using ldouble = long double;
using index_t = std::ptrdiff_t;  // R_xlen_t

// R's NA_real_ bit pattern (a NaN whose low word is 1954), so that R sees NA
// rather than NaN wherever R itself would have produced NA_REAL.
inline double r_na_real() {
    const std::uint64_t bits = 0x7FF00000000007A2ULL;
    double d;
    std::memcpy(&d, &bits, sizeof d);
    return d;
}

// sum(x, na.rm) for a double vector (rsum).
inline double r_sum(const double* x, index_t n, bool narm) {
    ldouble s = 0.0;
    for (index_t k = 0; k < n; k++)
        if (!narm || !std::isnan(x[k])) s += x[k];
    if (s > DBL_MAX) return std::numeric_limits<double>::infinity();
    if (s < -DBL_MAX) return -std::numeric_limits<double>::infinity();
    return static_cast<double>(s);
}

// mean(x) for a double vector (real_mean); NaN for n == 0 as in R.
inline double r_mean(const double* dx, index_t n) {
    ldouble s = 0.0;
    for (index_t k = 0; k < n; k++) s += dx[k];
    const bool finite_s = std::isfinite(static_cast<double>(s));
    if (finite_s) {
        s /= n;
    } else {
        s = 0.;
        for (index_t k = 0; k < n; k++) s += dx[k] / n;
    }
    if (finite_s && std::isfinite(static_cast<double>(s))) {
        ldouble t = 0.0;
        for (index_t k = 0; k < n; k++) t += (dx[k] - s);
        s += t / n;
    } else if (std::isfinite(static_cast<double>(s))) {
        ldouble t = 0.0;
        for (index_t k = 0; k < n; k++) t += (dx[k] - s) / n;
        s += t;
    }
    return static_cast<double>(s);
}

// ---------------------------------------------------------------------------
// cov / cor (Pearson), R's stats/src/cov.c
// ---------------------------------------------------------------------------

// `use` codes, as pmatch(use, c("all.obs", "complete.obs",
// "pairwise.complete.obs", "everything", "na.or.complete")) in stats::cov.
enum CovUse { kAllObs = 1, kCompleteObs = 2, kPairwise = 3, kEverything = 4, kNaOrComplete = 5 };

// cov_cor() status codes (the R wrapper raises R's message for each).
enum CovStatus {
    kCovOk = 0,
    kCovMissingObs = 1,     // "missing observations in cov/cor"
    kCovNoComplete = 2,     // "no complete element pairs"
    kCovEmpty = 3,          // "'x' is empty"
    kCovInvalidUse = 4      // "invalid 'use' (computational method)"
};

namespace detail {

inline ldouble clamp1(ldouble v) { return v >= 1. ? 1. : (v <= -1. ? -1. : v); }

// MEAN(): two-pass mean over the complete cases ind[k] != 0.
inline double mean_ind(const double* xx, index_t n, const int* ind, int nobs) {
    ldouble sum = 0.;
    for (index_t k = 0; k < n; k++)
        if (ind[k] != 0) sum += xx[k];
    ldouble tmp = sum / nobs;
    if (std::isfinite(static_cast<double>(tmp))) {
        sum = 0.;
        for (index_t k = 0; k < n; k++)
            if (ind[k] != 0) sum += (xx[k] - tmp);
        tmp = tmp + sum / nobs;
    }
    return static_cast<double>(tmp);
}

// MEAN_(): two-pass mean over all n, NA for a column with a missing value.
inline double mean_all(const double* xx, index_t n, bool has_na) {
    ldouble tmp;
    if (has_na) {
        tmp = r_na_real();
    } else {
        ldouble sum = 0.;
        for (index_t k = 0; k < n; k++) sum += xx[k];
        tmp = sum / static_cast<int>(n);
        if (std::isfinite(static_cast<double>(tmp))) {
            sum = 0.;
            for (index_t k = 0; k < n; k++) sum += (xx[k] - tmp);
            tmp = tmp + sum / static_cast<int>(n);
        }
    }
    return static_cast<double>(tmp);
}

// COV_PAIRWISE_BODY for one (xx, yy) pair (Pearson).
inline double pairwise_body(const double* xx, const double* yy, int n, bool cor, bool* sd_0) {
    ldouble sum, xmean = 0., ymean = 0., xsd, ysd, xm, ym;
    int nobs = 0, n1 = -1;
    for (int k = 0; k < n; k++) {
        if (!(std::isnan(xx[k]) || std::isnan(yy[k]))) {
            nobs++;
            xmean += xx[k];
            ymean += yy[k];
        }
    }
    if (nobs < 2) return r_na_real();
    xsd = ysd = sum = 0.;
    xmean /= nobs;
    ymean /= nobs;
    n1 = nobs - 1;
    for (int k = 0; k < n; k++) {
        if (!(std::isnan(xx[k]) || std::isnan(yy[k]))) {
            xm = xx[k] - xmean;
            ym = yy[k] - ymean;
            sum += xm * ym;
            if (cor) {
                xsd += xm * xm;
                ysd += ym * ym;
            }
        }
    }
    if (cor) {
        if (xsd == 0. || ysd == 0.) {
            *sd_0 = true;
            sum = r_na_real();
        } else {
            xsd /= n1;
            ysd /= n1;
            sum /= n1;
            sum /= (std::sqrt(xsd) * std::sqrt(ysd));
            sum = clamp1(sum);
        }
    } else {
        sum /= n1;
    }
    return static_cast<double>(sum);
}

}  // namespace detail

// cov(x, y, use) / cor(x, y, use) with method = "pearson". x is n x ncx
// (column-major); y is n x ncy or nullptr (then y = x, ncy is ignored). ans
// receives the ncx x ncy result (column-major). *sd_0 is set when cor() hit a
// zero standard deviation (R then warns "the standard deviation is zero").
inline int cov_cor(const double* x, index_t n_, index_t ncx_, const double* y, index_t ncy_, int use, bool cor,
                   double* ans, bool* sd_0) {
    const int n = static_cast<int>(n_), ncx = static_cast<int>(ncx_);
    const int ncy = (y == nullptr) ? ncx : static_cast<int>(ncy_);
    *sd_0 = false;
    bool na_fail = false, everything = false, empty_err = true, pair = false;
    switch (use) {
    case kAllObs: na_fail = true; break;
    case kCompleteObs:
        if (static_cast<index_t>(n) * ncx == 0) return kCovNoComplete;
        break;
    case kPairwise: pair = true; break;
    case kEverything: everything = true; empty_err = false; break;
    case kNaOrComplete: empty_err = false; break;
    default: return kCovInvalidUse;
    }
    if (empty_err && static_cast<index_t>(n) * ncx == 0) return kCovEmpty;
    const double NA = r_na_real();
    auto ANS = [&](int i, int j) -> double& { return ans[i + static_cast<index_t>(j) * ncx]; };
    auto col = [n](const double* m, int j) { return m + static_cast<index_t>(j) * n; };

    if (y == nullptr) {
        if (everything) {  // cov_na_1
            std::vector<int> has_na(ncx, 0);
            for (int j = 0; j < ncx; j++) {
                const double* z = col(x, j);
                for (int i = 0; i < n; i++) if (std::isnan(z[i])) { has_na[j] = 1; break; }
            }
            if (n <= 1) {
                for (int i = 0; i < ncx; i++) for (int j = 0; j < ncy; j++) ANS(i, j) = NA;
                return kCovOk;
            }
            std::vector<double> xm(ncx);
            for (int i = 0; i < ncx; i++) xm[i] = detail::mean_all(col(x, i), n, has_na[i] != 0);
            const index_t n1 = n - 1;
            for (int i = 0; i < ncx; i++) {
                if (has_na[i]) {
                    for (int j = 0; j <= i; j++) ANS(j, i) = ANS(i, j) = NA;
                } else {
                    const double* xx = col(x, i);
                    const ldouble xxm = xm[i];
                    for (int j = 0; j <= i; j++) {
                        if (has_na[j]) {
                            ANS(j, i) = ANS(i, j) = NA;
                        } else {
                            const double* yy = col(x, j);
                            const ldouble yym = xm[j];
                            ldouble sum = 0.;
                            for (int k = 0; k < n; k++) sum += static_cast<ldouble>(xx[k] - xxm) * (yy[k] - yym);
                            ANS(j, i) = ANS(i, j) = static_cast<double>(sum / n1);
                        }
                    }
                }
            }
            if (cor) {
                for (int i = 0; i < ncx; i++) if (!has_na[i]) xm[i] = std::sqrt(ANS(i, i));
                for (int i = 0; i < ncx; i++) {
                    if (!has_na[i]) for (int j = 0; j < i; j++) {
                        if (xm[i] == 0 || xm[j] == 0) {
                            *sd_0 = true;
                            ANS(j, i) = ANS(i, j) = NA;
                        } else {
                            const ldouble sum = ANS(i, j) / (xm[i] * xm[j]);
                            ANS(j, i) = ANS(i, j) = static_cast<double>(detail::clamp1(sum));
                        }
                    }
                    ANS(i, i) = 1.0;
                }
            }
        } else if (!pair) {  // complete1 + cov_complete1
            std::vector<int> ind(n, 1);
            for (int j = 0; j < ncx; j++) {
                const double* z = col(x, j);
                for (int i = 0; i < n; i++)
                    if (std::isnan(z[i])) {
                        if (na_fail) return kCovMissingObs;
                        ind[i] = 0;
                    }
            }
            int nobs = 0;
            for (int k = 0; k < n; k++) if (ind[k] != 0) nobs++;
            if (nobs <= 1) {
                for (int i = 0; i < ncx; i++) for (int j = 0; j < ncy; j++) ANS(i, j) = NA;
            } else {
                std::vector<double> xm(ncx);
                for (int i = 0; i < ncx; i++) xm[i] = detail::mean_ind(col(x, i), n, ind.data(), nobs);
                const index_t n1 = nobs - 1;
                for (int i = 0; i < ncx; i++) {
                    const double* xx = col(x, i);
                    const ldouble xxm = xm[i];
                    for (int j = 0; j <= i; j++) {
                        const double* yy = col(x, j);
                        const ldouble yym = xm[j];
                        ldouble sum = 0.;
                        for (int k = 0; k < n; k++)
                            if (ind[k] != 0) sum += static_cast<ldouble>(xx[k] - xxm) * (yy[k] - yym);
                        ANS(j, i) = ANS(i, j) = static_cast<double>(sum / n1);
                    }
                }
                if (cor) {
                    for (int i = 0; i < ncx; i++) xm[i] = std::sqrt(ANS(i, i));
                    for (int i = 0; i < ncx; i++) {
                        for (int j = 0; j < i; j++) {
                            if (xm[i] == 0 || xm[j] == 0) {
                                *sd_0 = true;
                                ANS(j, i) = ANS(i, j) = NA;
                            } else {
                                const ldouble sum = ANS(i, j) / (xm[i] * xm[j]);
                                ANS(j, i) = ANS(i, j) = static_cast<double>(detail::clamp1(sum));
                            }
                        }
                        ANS(i, i) = 1.0;
                    }
                }
            }
            if (empty_err && nobs == 0) return kCovNoComplete;
        } else {  // cov_pairwise1
            for (int i = 0; i < ncx; i++)
                for (int j = 0; j <= i; j++) {
                    ANS(i, j) = detail::pairwise_body(col(x, i), col(x, j), n, cor, sd_0);
                    ANS(j, i) = ANS(i, j);
                }
        }
        return kCovOk;
    }

    // two-argument cov(x, y) / cor(x, y)
    if (everything) {  // cov_na_2
        std::vector<int> has_na_x(ncx, 0), has_na_y(ncy, 0);
        for (int j = 0; j < ncx; j++) {
            const double* z = col(x, j);
            for (int i = 0; i < n; i++) if (std::isnan(z[i])) { has_na_x[j] = 1; break; }
        }
        for (int j = 0; j < ncy; j++) {
            const double* z = col(y, j);
            for (int i = 0; i < n; i++) if (std::isnan(z[i])) { has_na_y[j] = 1; break; }
        }
        if (n <= 1) {
            for (int i = 0; i < ncx; i++) for (int j = 0; j < ncy; j++) ANS(i, j) = NA;
            return kCovOk;
        }
        std::vector<double> xm(ncx), ym(ncy);
        for (int i = 0; i < ncx; i++) xm[i] = detail::mean_all(col(x, i), n, has_na_x[i] != 0);
        for (int i = 0; i < ncy; i++) ym[i] = detail::mean_all(col(y, i), n, has_na_y[i] != 0);
        const index_t n1 = n - 1;
        for (int i = 0; i < ncx; i++) {
            if (has_na_x[i]) {
                for (int j = 0; j < ncy; j++) ANS(i, j) = NA;
            } else {
                const double* xx = col(x, i);
                const ldouble xxm = xm[i];
                for (int j = 0; j < ncy; j++) {
                    if (has_na_y[j]) {
                        ANS(i, j) = NA;
                    } else {
                        const double* yy = col(y, j);
                        const ldouble yym = ym[j];
                        ldouble sum = 0.;
                        for (int k = 0; k < n; k++) sum += static_cast<ldouble>(xx[k] - xxm) * (yy[k] - yym);
                        ANS(i, j) = static_cast<double>(sum / n1);
                    }
                }
            }
        }
        if (cor) {
            auto sdev = [&](const double* m, int nc, std::vector<double>& mm, const std::vector<int>& hn) {
                for (int i = 0; i < nc; i++)
                    if (!hn[i]) {
                        const double* xx = col(m, i);
                        const ldouble xxm = mm[i];
                        ldouble sum = 0.;
                        for (int k = 0; k < n; k++) sum += static_cast<ldouble>(xx[k] - xxm) * (xx[k] - xxm);
                        sum /= n1;
                        mm[i] = static_cast<double>(std::sqrt(sum));
                    }
            };
            sdev(x, ncx, xm, has_na_x);
            sdev(y, ncy, ym, has_na_y);
            for (int i = 0; i < ncx; i++)
                if (!has_na_x[i])
                    for (int j = 0; j < ncy; j++)
                        if (!has_na_y[j]) {
                            if (xm[i] == 0. || ym[j] == 0.) {
                                *sd_0 = true;
                                ANS(i, j) = NA;
                            } else {
                                ANS(i, j) /= (xm[i] * ym[j]);
                                ANS(i, j) = static_cast<double>(detail::clamp1(ANS(i, j)));
                            }
                        }
        }
    } else if (!pair) {  // complete2 + cov_complete2
        std::vector<int> ind(n, 1);
        for (int j = 0; j < ncx; j++) {
            const double* z = col(x, j);
            for (int i = 0; i < n; i++)
                if (std::isnan(z[i])) {
                    if (na_fail) return kCovMissingObs;
                    ind[i] = 0;
                }
        }
        for (int j = 0; j < ncy; j++) {
            const double* z = col(y, j);
            for (int i = 0; i < n; i++)
                if (std::isnan(z[i])) {
                    if (na_fail) return kCovMissingObs;
                    ind[i] = 0;
                }
        }
        int nobs = 0;
        for (int k = 0; k < n; k++) if (ind[k] != 0) nobs++;
        if (nobs <= 1) {
            for (int i = 0; i < ncx; i++) for (int j = 0; j < ncy; j++) ANS(i, j) = NA;
        } else {
            std::vector<double> xm(ncx), ym(ncy);
            for (int i = 0; i < ncx; i++) xm[i] = detail::mean_ind(col(x, i), n, ind.data(), nobs);
            for (int i = 0; i < ncy; i++) ym[i] = detail::mean_ind(col(y, i), n, ind.data(), nobs);
            const index_t n1 = nobs - 1;
            for (int i = 0; i < ncx; i++) {
                const double* xx = col(x, i);
                const ldouble xxm = xm[i];
                for (int j = 0; j < ncy; j++) {
                    const double* yy = col(y, j);
                    const ldouble yym = ym[j];
                    ldouble sum = 0.;
                    for (int k = 0; k < n; k++)
                        if (ind[k] != 0) sum += static_cast<ldouble>(xx[k] - xxm) * (yy[k] - yym);
                    ANS(i, j) = static_cast<double>(sum / n1);
                }
            }
            if (cor) {
                auto sdev = [&](const double* m, int nc, std::vector<double>& mm) {
                    for (int i = 0; i < nc; i++) {
                        const double* xx = col(m, i);
                        const ldouble xxm = mm[i];
                        ldouble sum = 0.;
                        for (int k = 0; k < n; k++)
                            if (ind[k] != 0) sum += static_cast<ldouble>(xx[k] - xxm) * (xx[k] - xxm);
                        sum /= n1;
                        mm[i] = static_cast<double>(std::sqrt(sum));
                    }
                };
                sdev(x, ncx, xm);
                sdev(y, ncy, ym);
                for (int i = 0; i < ncx; i++)
                    for (int j = 0; j < ncy; j++)
                        if (xm[i] == 0. || ym[j] == 0.) {
                            *sd_0 = true;
                            ANS(i, j) = NA;
                        } else {
                            ANS(i, j) /= (xm[i] * ym[j]);
                            ANS(i, j) = static_cast<double>(detail::clamp1(ANS(i, j)));
                        }
            }
        }
        if (empty_err && nobs == 0) return kCovNoComplete;
    } else {  // cov_pairwise2
        for (int i = 0; i < ncx; i++)
            for (int j = 0; j < ncy; j++)
                ANS(i, j) = detail::pairwise_body(col(x, i), col(y, j), n, cor, sd_0);
    }
    return kCovOk;
}

// var(x, na.rm) of a vector: use = "na.or.complete" if na_rm else
// "everything". NA for fewer than two (complete) observations.
inline double var(const double* x, index_t n, bool na_rm) {
    double out;
    bool sd_0;
    cov_cor(x, n, 1, nullptr, 0, na_rm ? kNaOrComplete : kEverything, false, &out, &sd_0);
    return out;
}

// sd(x, na.rm) = sqrt(var(x, na.rm)).
inline double sd(const double* x, index_t n, bool na_rm) { return std::sqrt(var(x, n, na_rm)); }

// ---------------------------------------------------------------------------
// median / mad
// ---------------------------------------------------------------------------

// median of v[0..n) for NaN-free data, n >= 1; v is reordered.
inline double median_inplace(double* v, index_t n) {
    const index_t half = (n + 1) / 2;  // 1-based, as in R
    if (n % 2 == 1) {
        std::nth_element(v, v + (half - 1), v + n);
        return v[half - 1];
    }
    // the half-th and (half + 1)-th order statistics, then mean() of the two
    std::nth_element(v, v + half, v + n);
    const double b = v[half];
    const double a = *std::max_element(v, v + half);
    const double ab[2] = {a, b};
    return r_mean(ab, 2);
}

// median(x, na.rm) of a double vector; NA (R's NA_real_) when x has a missing
// value and !na_rm, or when no values are left.
inline double median(const double* x, index_t n, bool na_rm) {
    std::vector<double> v;
    v.reserve(static_cast<std::size_t>(n));
    for (index_t i = 0; i < n; i++) {
        if (std::isnan(x[i])) {
            if (!na_rm) return r_na_real();
        } else {
            v.push_back(x[i]);
        }
    }
    if (v.empty()) return r_na_real();
    return median_inplace(v.data(), static_cast<index_t>(v.size()));
}

// mad(x, center, constant, na.rm) with low = high = FALSE (the R wrapper does
// the lo-/hi-median branch); has_center = false means the default
// center = median(x), evaluated after the NA removal as in R (lazy default).
inline double mad(const double* x_in, index_t n_in, bool has_center, double center, double constant, bool na_rm) {
    std::vector<double> d;
    d.reserve(static_cast<std::size_t>(n_in));
    for (index_t i = 0; i < n_in; i++)
        if (!na_rm || !std::isnan(x_in[i])) d.push_back(x_in[i]);
    const index_t n = static_cast<index_t>(d.size());
    if (!has_center) center = median(d.data(), n, false);
    for (index_t i = 0; i < n; i++) d[i] = std::fabs(d[i] - center);
    return constant * median(d.data(), n, false);
}

// ---------------------------------------------------------------------------
// weighted.mean / ave
// ---------------------------------------------------------------------------

// weighted.mean(x, w, na.rm) = sum((x * w)[w != 0]) / sum(w) after dropping
// is.na(x) when na_rm; w == nullptr is the missing-w case sum(x) / length(x).
inline double weighted_mean(const double* x, const double* w, index_t n, bool na_rm) {
    if (w == nullptr) {
        index_t len = 0;
        ldouble s = 0.0;
        for (index_t k = 0; k < n; k++) {
            if (na_rm && std::isnan(x[k])) continue;
            s += x[k];
            len++;
        }
        double sx;
        if (s > DBL_MAX) sx = std::numeric_limits<double>::infinity();
        else if (s < -DBL_MAX) sx = -std::numeric_limits<double>::infinity();
        else sx = static_cast<double>(s);
        return sx / static_cast<double>(len);
    }
    // The terms are materialised and summed by r_sum(), exactly as R sums the
    // vector (x * w)[w != 0]: NaN-vs-NA propagation through the x87
    // accumulator depends on how each NaN reaches it, so the summation code
    // path is kept identical to R's rsum().
    const double NA = r_na_real();
    std::vector<double> terms, ws;
    terms.reserve(static_cast<std::size_t>(n));
    if (na_rm) ws.reserve(static_cast<std::size_t>(n));
    for (index_t k = 0; k < n; k++) {
        if (na_rm && std::isnan(x[k])) continue;
        const double wk = w[k];
        if (na_rm) ws.push_back(wk);
        if (std::isnan(wk)) terms.push_back(NA);  // (x * w)[NA] is NA_real_
        else if (wk != 0) terms.push_back(x[k] * wk);
    }
    const double sw = na_rm ? r_sum(ws.data(), static_cast<index_t>(ws.size()), false) : r_sum(w, n, false);
    return r_sum(terms.data(), static_cast<index_t>(terms.size()), false) / sw;
}

// ave(x, g) with FUN = mean: out[i] = mean of x over the group of i (R's
// mean(), elements in input order); g[i] <= 0 marks a missing group, whose
// entries keep x[i] (split() drops NA groups). Groups are 1..n_groups.
inline void ave_mean(const double* x, const int* g, index_t n, int n_groups, double* out) {
    std::vector<index_t> count(static_cast<std::size_t>(n_groups) + 1, 0);
    for (index_t i = 0; i < n; i++) if (g[i] > 0 && g[i] <= n_groups) count[g[i]]++;
    std::vector<index_t> start(static_cast<std::size_t>(n_groups) + 2, 0);
    for (int k = 1; k <= n_groups; k++) start[k + 1] = start[k] + count[k];
    std::vector<index_t> pos(start.begin(), start.end());
    std::vector<double> vals(static_cast<std::size_t>(start[n_groups + 1]));
    std::vector<index_t> idx(vals.size());
    for (index_t i = 0; i < n; i++) {
        const int gi = g[i];
        if (gi > 0 && gi <= n_groups) {
            vals[pos[gi]] = x[i];
            idx[pos[gi]] = i;
            pos[gi]++;
        }
    }
    for (index_t i = 0; i < n; i++) out[i] = x[i];
    for (int k = 1; k <= n_groups; k++) {
        const index_t b = start[k], e = start[k + 1];
        if (e == b) continue;
        const double m = r_mean(vals.data() + b, e - b);
        for (index_t t = b; t < e; t++) out[idx[t]] = m;
    }
}

EDI_SUMSTATS_ARITH_END

}  // namespace sumstats
}  // namespace edi_stats

#undef EDI_SUMSTATS_ARITH_BEGIN
#undef EDI_SUMSTATS_ARITH_END

#endif  // EDI_SUMMARY_STATS_H
