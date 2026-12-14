#ifdef EDI_CORE_ONLY
#include "na_real_core.h"
#else
#include <Rcpp.h>
using namespace Rcpp;
#endif
#include <cmath>
#include <algorithm>
#include "fast_erfc.h"
#include "edi_distributions.h"

struct WilsonCIBounds {
    double lower;
    double upper;
};

// Portable (EDI_CORE_ONLY-safe) core of wilson_score_interval_cpp below --
// identical logic, plain struct instead of Rcpp::NumericVector, so a
// separate Python binding translation unit (and newcombe_independent_ci_
// internal below, in the same TU) can call it directly.
WilsonCIBounds wilson_score_interval_internal(double x, double n, double alpha) {
    if (n <= 0) return WilsonCIBounds{NA_REAL, NA_REAL};
    double p = x / n;
    double z = edi_qnorm(1.0 - alpha / 2.0);
    double z2 = z * z;

    double denom = 2.0 * (n + z2);
    double term1 = 2.0 * n * p + z2;
    double term2 = z * std::sqrt(z2 + 4.0 * n * p * (1.0 - p));

    double lower = (term1 - term2) / denom;
    double upper = (term1 + term2) / denom;

    return WilsonCIBounds{std::max(0.0, lower), std::min(1.0, upper)};
}

#ifndef EDI_CORE_ONLY
//' Wilson Score Interval for a Single Proportion
//' @keywords internal
// [[Rcpp::export]]
NumericVector wilson_score_interval_cpp(double x, double n, double alpha) {
    WilsonCIBounds r = wilson_score_interval_internal(x, n, alpha);
    return NumericVector::create(r.lower, r.upper);
}
#endif

struct NewcombeCIBounds {
    double lower;
    double upper;
};

// Portable (EDI_CORE_ONLY-safe) core of newcombe_independent_ci_cpp below.
NewcombeCIBounds newcombe_independent_ci_internal(double x1, double n1, double x2, double n2, double alpha) {
    if (n1 <= 0 || n2 <= 0) return NewcombeCIBounds{NA_REAL, NA_REAL};

    double p1 = x1 / n1;
    double p2 = x2 / n2;
    double diff = p1 - p2;

    WilsonCIBounds ci1 = wilson_score_interval_internal(x1, n1, alpha);
    WilsonCIBounds ci2 = wilson_score_interval_internal(x2, n2, alpha);

    double l1 = ci1.lower, u1 = ci1.upper;
    double l2 = ci2.lower, u2 = ci2.upper;

    double lower = diff - std::sqrt(std::pow(p1 - l1, 2) + std::pow(u2 - p2, 2));
    double upper = diff + std::sqrt(std::pow(u1 - p1, 2) + std::pow(p2 - l2, 2));

    return NewcombeCIBounds{std::max(-1.0, lower), std::min(1.0, upper)};
}

#ifndef EDI_CORE_ONLY
//' Newcombe Hybrid Score Interval for Independent Proportions (Method 10)
//'
//' Computes Newcombe's "Method 10" hybrid confidence interval for the
//' difference between two \strong{independent} proportions \eqn{p_1 - p_2}
//' (see
//' \code{\link[EDI:InferenceIncidNewcombeRiskDiff]{InferenceIncidNewcombeRiskDiff}}
//' for the class that consumes this function). Separate Wilson score intervals
//' \eqn{[\ell_1, u_1]} and \eqn{[\ell_2, u_2]} are computed for each proportion
//' individually (via \code{\link{wilson_score_interval_cpp}}), then combined as
//' \deqn{\left[\,(p_1-p_2) - \sqrt{(p_1-\ell_1)^2 + (u_2-p_2)^2},\ \ (p_1-p_2) +
//'   \sqrt{(u_1-p_1)^2 + (p_2-\ell_2)^2}\,\right],}
//' clamped to \eqn{[-1, 1]}. This avoids the boundary/coverage problems of the
//' naive normal-approximation (Wald) interval on a risk difference while
//' remaining closed-form (no iterative score-test inversion). Returns
//' \code{c(NA, NA)} if either sample size is non-positive.
//'
//' @param x1 Number of events in group 1.
//' @param n1 Number of subjects in group 1.
//' @param x2 Number of events in group 2.
//' @param n2 Number of subjects in group 2.
//' @param alpha The confidence level is \eqn{1-\alpha}.
//' @return A length-2 numeric vector containing the lower and upper CI bounds
//'   for \eqn{p_1 - p_2}.
//' @references Newcombe, R. G. (1998). "Interval Estimation for the Difference
//'   Between Independent Proportions: Comparison of Eleven Methods."
//'   \emph{Statistics in Medicine}, 17(8), 873-890,
//'   \doi{10.1002/(SICI)1097-0258(19980430)17:8<873::AID-SIM779>3.0.CO;2-I}.
//' @keywords internal
// [[Rcpp::export]]
NumericVector newcombe_independent_ci_cpp(double x1, double n1, double x2, double n2, double alpha) {
    NewcombeCIBounds r = newcombe_independent_ci_internal(x1, n1, x2, n2, alpha);
    return NumericVector::create(r.lower, r.upper);
}
#endif

// ---------------------------------------------------------------------------
// Newcombe paired Method 10 and the MOVER combination used by
// InferenceIncidKKNewcombeRiskDiff (v1.1.0-TODO-303, DECISION-v1.0.7-TODO-64 /
// 64b). Everything below works with the normal quantile z directly, so the
// p-value can invert the interval without calling a quantile function.
// ---------------------------------------------------------------------------

// Wilson score interval at a given z (z = 0 gives the point [p, p]).
static inline WilsonCIBounds wilson_score_interval_at_z(double x, double n, double z) {
    if (!(n > 0)) return WilsonCIBounds{NA_REAL, NA_REAL};
    double p = std::min(1.0, std::max(0.0, x / n));
    double z2 = z * z;
    double denom = 2.0 * (n + z2);
    double term1 = 2.0 * n * p + z2;
    double term2 = z * std::sqrt(z2 + 4.0 * n * p * (1.0 - p));
    return WilsonCIBounds{std::max(0.0, (term1 - term2) / denom), std::min(1.0, (term1 + term2) / denom)};
}

// Newcombe (1998b) paired Method 10 for p1 - p2 from a paired 2 x 2 table:
// a = both events, b = event in arm 1 only, c = event in arm 2 only, d = neither.
// p1 = (a + b) / n, p2 = (a + c) / n; Wilson intervals for p1 and p2 combined
// with the correlation estimate phi = (ad - bc) / sqrt((a+b)(c+d)(a+c)(b+d)),
// phi = 0 when that product is 0 (Fagerland, Lydersen and Laake 2014, eq. for
// the Newcombe hybrid score interval). Counts may be fractional (weighted).
static inline NewcombeCIBounds newcombe_paired_ci_at_z(double a, double b, double c, double d, double z) {
    double n = a + b + c + d;
    if (!(n > 0) || a < 0 || b < 0 || c < 0 || d < 0) return NewcombeCIBounds{NA_REAL, NA_REAL};
    double p1 = (a + b) / n, p2 = (a + c) / n, theta = p1 - p2;
    WilsonCIBounds ci1 = wilson_score_interval_at_z(a + b, n, z);
    WilsonCIBounds ci2 = wilson_score_interval_at_z(a + c, n, z);
    double prod = (a + b) * (c + d) * (a + c) * (b + d);
    double phi = prod > 0 ? (a * d - b * c) / std::sqrt(prod) : 0.0;
    double dl1 = p1 - ci1.lower, du1 = ci1.upper - p1;
    double dl2 = p2 - ci2.lower, du2 = ci2.upper - p2;
    double lower = theta - std::sqrt(std::max(0.0, dl1 * dl1 - 2.0 * phi * dl1 * du2 + du2 * du2));
    double upper = theta + std::sqrt(std::max(0.0, dl2 * dl2 - 2.0 * phi * dl2 * du1 + du1 * du1));
    return NewcombeCIBounds{std::max(-1.0, lower), std::min(1.0, upper)};
}

// Independent Method 10 at a given z (same formula as
// newcombe_independent_ci_internal(), which takes alpha).
static inline NewcombeCIBounds newcombe_independent_ci_at_z(double x1, double n1, double x2, double n2, double z) {
    if (!(n1 > 0) || !(n2 > 0)) return NewcombeCIBounds{NA_REAL, NA_REAL};
    double p1 = std::min(1.0, std::max(0.0, x1 / n1)), p2 = std::min(1.0, std::max(0.0, x2 / n2));
    WilsonCIBounds ci1 = wilson_score_interval_at_z(x1, n1, z);
    WilsonCIBounds ci2 = wilson_score_interval_at_z(x2, n2, z);
    double lower = (p1 - p2) - std::sqrt(std::pow(p1 - ci1.lower, 2) + std::pow(ci2.upper - p2, 2));
    double upper = (p1 - p2) + std::sqrt(std::pow(ci1.upper - p1, 2) + std::pow(p2 - ci2.lower, 2));
    return NewcombeCIBounds{std::max(-1.0, lower), std::min(1.0, upper)};
}

#ifndef EDI_CORE_ONLY
//' Newcombe Hybrid Score Interval for Paired Proportions (Method 10)
//'
//' Computes Newcombe's paired "Method 10" confidence interval for
//' \eqn{p_1 - p_2} from a paired 2 x 2 table, where \code{a} pairs have the
//' event in both arms, \code{b} only in arm 1, \code{c} only in arm 2 and
//' \code{d} in neither. Wilson score intervals for \eqn{p_1 = (a+b)/n} and
//' \eqn{p_2 = (a+c)/n} are combined with the estimated correlation
//' \eqn{\hat\phi = (ad - bc)/\sqrt{(a+b)(c+d)(a+c)(b+d)}} (0 when that product
//' is 0):
//' \deqn{\left[\hat\theta - \sqrt{\delta_1^2 - 2\hat\phi\delta_1\epsilon_2 + \epsilon_2^2},\
//'   \hat\theta + \sqrt{\delta_2^2 - 2\hat\phi\delta_2\epsilon_1 + \epsilon_1^2}\right],}
//' with \eqn{\delta_j = p_j - \ell_j} and \eqn{\epsilon_j = u_j - p_j}, clamped to
//' \eqn{[-1, 1]}. Counts may be fractional (weighted). Returns \code{c(NA, NA)}
//' when there are no pairs.
//'
//' @param a,b,c,d Cell counts of the paired table (see Description).
//' @param alpha The confidence level is \eqn{1-\alpha}.
//' @return A length-2 numeric vector, the lower and upper bounds for \eqn{p_1 - p_2}.
//' @references Newcombe, R. G. (1998). Improved confidence intervals for the
//'   difference between binomial proportions based on paired data.
//'   \emph{Statistics in Medicine}, 17(22), 2635-2650.
//'   Fagerland, M. W., Lydersen, S. and Laake, P. (2014). Recommended tests and
//'   confidence intervals for paired binomial proportions. \emph{Statistics in
//'   Medicine}, 33(16), 2850-2875.
//' @keywords internal
// [[Rcpp::export]]
NumericVector newcombe_paired_ci_cpp(double a, double b, double c, double d, double alpha) {
    NewcombeCIBounds r = newcombe_paired_ci_at_z(a, b, c, d, edi_qnorm(1.0 - alpha / 2.0));
    return NumericVector::create(r.lower, r.upper);
}
#endif

struct KKNewcombeMoverParts {
    bool ok_m, ok_r;
    double theta_m, theta_r;
    double w_m;          // weight on the matched part (1 or 0 when only one part is usable)
    double var_m, var_r; // variances backed out of the 95% intervals
};

// Part estimates and the fixed (95%-interval) inverse-variance weights.
static KKNewcombeMoverParts kk_newcombe_mover_parts(double a, double b, double c, double d,
                                                    double xT, double nT, double xC, double nC) {
    KKNewcombeMoverParts P{false, false, NA_REAL, NA_REAL, NA_REAL, NA_REAL, NA_REAL};
    const double z95 = 1.959963984540054;
    double n_m = a + b + c + d;
    if (n_m > 0) {
        NewcombeCIBounds ci = newcombe_paired_ci_at_z(a, b, c, d, z95);
        double v = std::pow((ci.upper - ci.lower) / (2.0 * z95), 2);
        if (std::isfinite(v) && v > 0) { P.ok_m = true; P.theta_m = (b - c) / n_m; P.var_m = v; }
    }
    if (nT > 0 && nC > 0) {
        NewcombeCIBounds ci = newcombe_independent_ci_at_z(xT, nT, xC, nC, z95);
        double v = std::pow((ci.upper - ci.lower) / (2.0 * z95), 2);
        if (std::isfinite(v) && v > 0) { P.ok_r = true; P.theta_r = xT / nT - xC / nC; P.var_r = v; }
    }
    if (P.ok_m && P.ok_r) P.w_m = (1.0 / P.var_m) / (1.0 / P.var_m + 1.0 / P.var_r);
    else if (P.ok_m) P.w_m = 1.0;
    else if (P.ok_r) P.w_m = 0.0;
    return P;
}

static inline double kk_newcombe_mover_estimate(const KKNewcombeMoverParts& P) {
    if (!P.ok_m && !P.ok_r) return NA_REAL;
    double est = 0.0;
    if (P.ok_m) est += P.w_m * P.theta_m;
    if (P.ok_r) est += (1.0 - P.w_m) * P.theta_r;
    return est;
}

// MOVER (Zou and Donner 2008) interval at z for the weighted sum of the parts.
static NewcombeCIBounds kk_newcombe_mover_ci_at_z(const KKNewcombeMoverParts& P,
                                                 double a, double b, double c, double d,
                                                 double xT, double nT, double xC, double nC, double z) {
    if (!P.ok_m && !P.ok_r) return NewcombeCIBounds{NA_REAL, NA_REAL};
    double est = kk_newcombe_mover_estimate(P);
    double lo2 = 0.0, up2 = 0.0;
    if (P.ok_m) {
        NewcombeCIBounds ci = newcombe_paired_ci_at_z(a, b, c, d, z);
        lo2 += std::pow(P.w_m * std::max(0.0, P.theta_m - ci.lower), 2);
        up2 += std::pow(P.w_m * std::max(0.0, ci.upper - P.theta_m), 2);
    }
    if (P.ok_r) {
        NewcombeCIBounds ci = newcombe_independent_ci_at_z(xT, nT, xC, nC, z);
        lo2 += std::pow((1.0 - P.w_m) * std::max(0.0, P.theta_r - ci.lower), 2);
        up2 += std::pow((1.0 - P.w_m) * std::max(0.0, ci.upper - P.theta_r), 2);
    }
    return NewcombeCIBounds{std::max(-1.0, est - std::sqrt(lo2)), std::min(1.0, est + std::sqrt(up2))};
}

#ifndef EDI_CORE_ONLY
//' MOVER Combination of Newcombe Intervals for the KK Risk Difference
//'
//' The point estimate, standard error and confidence interval of
//' \code{\link[EDI:InferenceIncidKKNewcombeRiskDiff]{InferenceIncidKKNewcombeRiskDiff}}.
//' The matched pairs give a paired Method 10 interval
//' (\code{\link{newcombe_paired_ci_cpp}}) and the reservoir an independent Method 10
//' interval (\code{\link{newcombe_independent_ci_cpp}}). Each part's variance is
//' backed out of its 95\% interval, \eqn{V_j = \{(U_j - L_j)/(2 z_{0.975})\}^2}, and
//' sets the inverse-variance weights \eqn{w_j \propto 1/V_j} (the weights do not
//' depend on \code{alpha}). The estimate is \eqn{\hat\theta = \sum_j w_j\hat\theta_j} and the
//' interval at level \eqn{1-\alpha} is the MOVER interval
//' \eqn{[\hat\theta - \{\sum_j w_j^2(\hat\theta_j - L_j)^2\}^{1/2},\
//' \hat\theta + \{\sum_j w_j^2(U_j - \hat\theta_j)^2\}^{1/2}]}, clamped to \eqn{[-1, 1]}.
//' When only one part is usable it is used alone.
//'
//' @param a,b,c,d Paired table of the matched pairs: both events, treated only,
//'   control only, neither.
//' @param xT,nT Events and subjects among the treated reservoir subjects.
//' @param xC,nC Events and subjects among the control reservoir subjects.
//' @param alpha The confidence level is \eqn{1-\alpha}.
//' @return A list: \code{estimate}, \code{se} (\eqn{\{\sum_j w_j^2 V_j\}^{1/2}}),
//'   \code{lower}, \code{upper}, \code{weight_matched}, \code{estimate_matched},
//'   \code{estimate_reservoir}, \code{matched_used}, \code{reservoir_used}.
//' @references Zou, G. Y. and Donner, A. (2008). Construction of confidence limits
//'   about effect measures: a general approach. \emph{Statistics in Medicine},
//'   27(10), 1693-1702.
//' @keywords internal
// [[Rcpp::export]]
List kk_newcombe_mover_cpp(double a, double b, double c, double d,
                           double xT, double nT, double xC, double nC, double alpha) {
    KKNewcombeMoverParts P = kk_newcombe_mover_parts(a, b, c, d, xT, nT, xC, nC);
    double est = kk_newcombe_mover_estimate(P);
    double se = NA_REAL;
    if (P.ok_m || P.ok_r) {
        double v = 0.0;
        if (P.ok_m) v += P.w_m * P.w_m * P.var_m;
        if (P.ok_r) v += (1.0 - P.w_m) * (1.0 - P.w_m) * P.var_r;
        se = std::sqrt(v);
    }
    NewcombeCIBounds ci = kk_newcombe_mover_ci_at_z(P, a, b, c, d, xT, nT, xC, nC, edi_qnorm(1.0 - alpha / 2.0));
    return List::create(
        _["estimate"] = est, _["se"] = se, _["lower"] = ci.lower, _["upper"] = ci.upper,
        _["weight_matched"] = P.w_m, _["estimate_matched"] = P.theta_m, _["estimate_reservoir"] = P.theta_r,
        _["matched_used"] = P.ok_m, _["reservoir_used"] = P.ok_r);
}

//' P-Values Dual to the KK Newcombe MOVER Interval
//'
//' Inverts the interval of \code{\link{kk_newcombe_mover_cpp}}: the two-sided
//' p-value for \eqn{H_0: \theta = \delta} is the \eqn{\alpha} at which the interval's
//' bound on the side of \eqn{\delta} equals \eqn{\delta} (found by bisection on the
//' normal quantile), so \eqn{\delta} lies inside the \eqn{1-\alpha} interval exactly when
//' the p-value exceeds \eqn{\alpha}. A \eqn{\delta} beyond the interval's limit as
//' \eqn{\alpha \to 0} gets p-value 0 (to double precision); \eqn{\delta} equal to the estimate gets 1.
//' The one-sided p-values are half the two-sided one on the side of the estimate.
//'
//' @inheritParams kk_newcombe_mover_cpp
//' @param delta The null value of the risk difference.
//' @return A named numeric vector: \code{two_sided}, \code{greater}, \code{less}, and
//'   \code{z}, the signed normal quantile equivalent to the two-sided p-value
//'   (positive when the estimate exceeds \code{delta}).
//' @keywords internal
// [[Rcpp::export]]
NumericVector kk_newcombe_mover_pval_cpp(double a, double b, double c, double d,
                                         double xT, double nT, double xC, double nC, double delta) {
    KKNewcombeMoverParts P = kk_newcombe_mover_parts(a, b, c, d, xT, nT, xC, nC);
    double est = kk_newcombe_mover_estimate(P);
    NumericVector out = NumericVector::create(_["two_sided"] = NA_REAL, _["greater"] = NA_REAL,
                                              _["less"] = NA_REAL, _["z"] = NA_REAL);
    if (!std::isfinite(est) || !std::isfinite(delta)) return out;
    if (delta == est) {
        out["two_sided"] = 1.0; out["greater"] = 0.5; out["less"] = 0.5; out["z"] = 0.0;
        return out;
    }
    const bool below = delta < est; // test against the lower bound
    auto gap = [&](double z) {      // > 0 while delta is still outside the bound's side
        NewcombeCIBounds ci = kk_newcombe_mover_ci_at_z(P, a, b, c, d, xT, nT, xC, nC, z);
        return below ? (ci.lower - delta) : (delta - ci.upper);
    };
    const double z_max = 38.0;
    double z_star;
    if (gap(z_max) > 0) {
        z_star = z_max; // delta is beyond the interval's limit: p-value 0 to double precision
    } else {
        double lo = 0.0, hi = z_max;
        for (int it = 0; it < 200 && hi - lo > 1e-13; ++it) {
            double mid = 0.5 * (lo + hi);
            if (gap(mid) > 0) lo = mid; else hi = mid;
        }
        z_star = 0.5 * (lo + hi);
    }
    double p_two = std::erfc(z_star / std::sqrt(2.0));
    double p_toward = p_two / 2.0, p_away = 1.0 - p_two / 2.0;
    out["two_sided"] = p_two;
    out["greater"] = below ? p_toward : p_away;
    out["less"] = below ? p_away : p_toward;
    out["z"] = below ? z_star : -z_star;
    return out;
}
#endif

#ifndef EDI_CORE_ONLY
#include "_helper_functions_core.h" // edi_root_1d

// Wilson score bounds at significance level alpha in the form that stays finite for the tiny alpha the p-value
// inversion below needs: the upper-tail quantile z = qnorm(alpha / 2, upper) is asked for directly (1 - alpha / 2
// rounds to one there). Same arithmetic as the R helper this replaced.
static inline WilsonCIBounds newcombe_univ_wilson_stable(double x, double n, double z) {
    const double p = x / n;
    const double z2 = z * z;
    const double denom = 1.0 + z2 / n;
    const double center = p + z2 / (2.0 * n);
    const double adj = z * std::sqrt(p * (1.0 - p) / n + z2 / (4.0 * (n * n)));
    return WilsonCIBounds{std::max(0.0, std::min(1.0, (center - adj) / denom)),
                          std::max(0.0, std::min(1.0, (center + adj) / denom))};
}

static inline NewcombeCIBounds newcombe_univ_ci_stable(double x_t, double n_t, double x_c, double n_c, double alpha) {
    const double z = edi_qnorm(alpha / 2.0, false);
    const double p_t = x_t / n_t, p_c = x_c / n_c;
    const WilsonCIBounds ci_t = newcombe_univ_wilson_stable(x_t, n_t, z);
    const WilsonCIBounds ci_c = newcombe_univ_wilson_stable(x_c, n_c, z);
    const double diff = p_t - p_c;
    const double lt = p_t - ci_t.lower, uc = ci_c.upper - p_c, ut = ci_t.upper - p_t, lc = p_c - ci_c.lower;
    return NewcombeCIBounds{std::max(-1.0, diff - std::sqrt(lt * lt + uc * uc)),
                            std::min(1.0, diff + std::sqrt(ut * ut + lc * lc))};
}

//' Two-Sided P-Value by Inverting the Newcombe Hybrid Score Interval
//'
//' The p-value of \eqn{H_0: p_T - p_C = \delta} for
//' \code{\link[EDI:InferenceIncidNewcombeRiskDiff]{InferenceIncidNewcombeRiskDiff}}: the
//' significance level \eqn{\alpha} at which \eqn{\delta} lies exactly on the bound of the
//' \eqn{1-\alpha} Newcombe interval on its side (lower bound when \eqn{\delta} is below the
//' estimate, else upper). The root in \eqn{\log\alpha} is found by EDI's native bracketed
//' root finder (tolerance \code{1e-12} on the log scale, so small p-values are resolved to a
//' relative \code{1e-12}). If \eqn{\delta} is already outside the interval at
//' \eqn{\alpha = 10^{-300}} that floor is returned; if it is still inside as \eqn{\alpha \to 1},
//' 1 is returned.
//'
//' @param x_t,n_t Events and subjects in the treatment arm.
//' @param x_c,n_c Events and subjects in the control arm.
//' @param delta The null risk difference.
//' @return A numeric scalar in \eqn{[10^{-300}, 1]}, or \code{NA} when an arm is empty, the
//'   interval is not finite at the search limits or the root search fails.
//' @keywords internal
// [[Rcpp::export]]
double newcombe_independent_pval_cpp(double x_t, double n_t, double x_c, double n_c, double delta) {
    if (!(n_t > 0) || !(n_c > 0) || !std::isfinite(delta)) return NA_REAL;
    const double est = x_t / n_t - x_c / n_c;
    const bool is_lower_boundary = delta < est;
    auto gap = [&](double alpha) {
        NewcombeCIBounds ci = newcombe_univ_ci_stable(x_t, n_t, x_c, n_c, alpha);
        return is_lower_boundary ? ci.lower - delta : ci.upper - delta;
    };
    const double alpha_floor = 1e-300;
    const double alpha_ceiling = 1.0 - std::numeric_limits<double>::epsilon();
    const double at_floor = gap(alpha_floor), at_ceiling = gap(alpha_ceiling);
    if (!std::isfinite(at_floor) || !std::isfinite(at_ceiling)) return NA_REAL;
    if (is_lower_boundary ? at_floor > 0 : at_floor < 0) return alpha_floor;
    if (is_lower_boundary ? at_ceiling <= 0 : at_ceiling >= 0) return 1.0;
    auto f = [&](double log_alpha) { return gap(std::exp(log_alpha)); };
    const double a = std::log(alpha_floor), b = std::log(alpha_ceiling);
    EdiBrentRootResult r = edi_root_1d(f, a, b, f(a), f(b), 1e-12, 1000);
    // A search that ran out of evaluations still returns its best estimate (as uniroot() did, with a warning);
    // a sign problem or a non-finite value means there is no p-value.
    if (r.status != EDI_BRENT_CONVERGED && r.status != EDI_BRENT_MAXIT) return NA_REAL;
    if (!std::isfinite(r.root)) return NA_REAL;
    return std::exp(r.root);
}
#endif
