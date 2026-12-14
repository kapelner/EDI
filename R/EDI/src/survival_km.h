#ifndef EDI_SURVIVAL_KM_H
#define EDI_SURVIVAL_KM_H

// Portable (EDI_CORE_ONLY-safe, no R headers) Kaplan-Meier machinery shared by
// the nonparametric survival classes (InferenceSurvivalKMDiff,
// InferenceSurvivalRestrictedMeanDiff, InferenceSurvivalLogRank,
// InferenceSurvivalGehanWilcox): the (case-weighted) product-limit curve, its
// Greenwood standard error, pointwise log-scale confidence bands, quantiles
// with the step-function conventions of survival::quantile.survfit, the
// Brookmeyer-Crowley median interval, the restricted mean and its variance, and
// the Breslow (Nelson-Aalen) null martingale residual contrast.
//
// Written from the definitions, not from the survival package's sources:
//   Kaplan, E. L. and Meier, P. (1958). Nonparametric estimation from incomplete
//     observations. JASA 53, 457-481 (product-limit estimator).
//   Greenwood, M. (1926). The natural duration of cancer. Reports on Public
//     Health and Medical Subjects 33, HMSO (variance of the product limit).
//   Brookmeyer, R. and Crowley, J. (1982). A confidence interval for the median
//     survival time. Biometrics 38, 29-41 (median CI = the set of t whose
//     pointwise test of S(t) = 0.5 is not rejected, read off the pointwise band).
//   Klein, J. P. and Moeschberger, M. L. (2003). Survival Analysis, 2nd ed.,
//     Sec. 4.5 (restricted mean and its Greenwood-type variance).
//   Breslow, N. (1972). Discussion of Cox (1972), JRSS-B 34, 216-217 (cumulative
//     hazard under ties); Therneau, Grambsch and Fleming (1990), Biometrika 77,
//     147-160 (martingale residuals).
// The boundary conventions (midpoint rule when the curve sits at 0.5 over an
// interval, the tolerance sqrt(DBL_EPSILON), reading the median interval off the
// pointwise band) were matched to survival::quantile.survfit by golden tests
// (R/package_tests/testthat_bulk/test-native-kaplan-meier-*.R), not copied.
// One documented difference: survfit()/survdiff() first merge times that agree
// to about 1e-8 relative (survival::aeqSurv, timefix = TRUE); these kernels tie
// only exactly equal times.

#include <algorithm>
#include <cmath>
#include <limits>
#include <numeric>
#include <unordered_set>
#include <vector>

namespace edi_km {

inline double km_nan() { return std::numeric_limits<double>::quiet_NaN(); }

// The product-limit curve at every distinct observed time (event or censoring),
// survfit()'s layout. n_risk / n_event / n_censor are case-weight sums (counts
// when every weight is 1). std_err is Greenwood's standard error of log S(t),
// sqrt(sum_{t_j <= t} d_j / (n_j (n_j - d_j))); +Inf once n_j == d_j (S = 0).
// With non-integer case weights survfit() reports an infinitesimal-jackknife
// standard error instead, so std_err is only the Greenwood value there.
struct KMCurve {
  std::vector<double> time, n_risk, n_event, n_censor, surv, std_err;
  bool empty() const { return time.empty(); }
  double last_time() const { return time.empty() ? km_nan() : time.back(); }
};

// y: times (must be non-NaN), dead: 1 = event, wt: case weights or nullptr.
inline void km_fit(const double* y, const int* dead, const double* wt, int n, KMCurve& out) {
  out.time.clear(); out.n_risk.clear(); out.n_event.clear();
  out.n_censor.clear(); out.surv.clear(); out.std_err.clear();
  if (n <= 0) return;
  std::vector<int> ord(n);
  std::iota(ord.begin(), ord.end(), 0);
  std::sort(ord.begin(), ord.end(), [y](int a, int b) { return y[a] < y[b]; });
  // Group tied times: per-time event / censoring weight sums.
  int i = 0;
  while (i < n) {
    const double t = y[ord[i]];
    double d = 0.0, c = 0.0;
    int j = i;
    while (j < n && y[ord[j]] == t) {
      const double wj = wt ? wt[ord[j]] : 1.0;
      if (dead[ord[j]] == 1) d += wj; else c += wj;
      ++j;
    }
    out.time.push_back(t);
    out.n_event.push_back(d);
    out.n_censor.push_back(c);
    i = j;
  }
  // Risk sets as suffix sums (no cancellation from repeated subtraction).
  const size_t m = out.time.size();
  out.n_risk.assign(m, 0.0);
  double acc = 0.0;
  for (size_t k = m; k-- > 0;) {
    acc += out.n_event[k] + out.n_censor[k];
    out.n_risk[k] = acc;
  }
  out.surv.resize(m);
  out.std_err.resize(m);
  double s = 1.0, gw = 0.0;
  for (size_t k = 0; k < m; ++k) {
    const double nr = out.n_risk[k], d = out.n_event[k];
    if (d > 0.0) {
      s *= (nr - d) / nr;
      gw += (nr > d) ? d / (nr * (nr - d)) : std::numeric_limits<double>::infinity();
    }
    out.surv[k] = s;
    out.std_err[k] = std::sqrt(gw);
  }
}

// Pointwise log-scale band ("log", survfit()'s default conf.type):
// exp(log S -/+ z * se(log S)), the upper limit capped at 1; NaN where S = 0;
// the band collapses to S where se = 0 (before the first event).
inline void km_log_band(const KMCurve& km, double z,
                        std::vector<double>& lower, std::vector<double>& upper) {
  const size_t m = km.surv.size();
  lower.assign(m, km_nan());
  upper.assign(m, km_nan());
  for (size_t k = 0; k < m; ++k) {
    const double p = km.surv[k], se = km.std_err[k];
    if (se == 0.0) { lower[k] = p; upper[k] = p; continue; }
    if (p == 0.0 || std::isnan(se)) continue;
    lower[k] = std::exp(std::log(p) - z * se);
    upper[k] = std::min(std::exp(std::log(p) + z * se), 1.0);
  }
}

// The p-quantile of a (possibly non-monotone, NaN-containing) step curve c(t),
// i.e. the time F(t) = 1 - c(t) first reaches p, prefixed by (0, F = 0).
// Conventions (matched to survival::quantile.survfit):
//  * NA when F never reaches p;
//  * repeated F values are collapsed to their first occurrence (the curve is
//    flat there), NaN values are ignored;
//  * t_lo = the time whose F is the smallest value with F + tol >= p,
//    t_hi = the time whose F is the smallest value with F - tol >= p,
//    quantile = (t_lo + t_hi) / 2 -- equal to the crossing time when F jumps
//    over p, and the midpoint of the flat stretch when F sits at p (within
//    tol); NA when t_hi does not exist;
//  * when the last collapsed value sits at p (within tol), the stretch runs to
//    the end of follow-up: (t_lo + last observed time) / 2.
// xmax is the last observed time (event or censoring); pass NaN to use the
// last entry of `time` (correct when `time` lists every observed time).
inline double km_step_quantile(const std::vector<double>& time,
                               const std::vector<double>& curve,
                               double p,
                               double xmax_in = std::numeric_limits<double>::quiet_NaN(),
                               double tol = std::sqrt(std::numeric_limits<double>::epsilon())) {
  const size_t m = time.size();
  // F with the (0, 0) prefix.
  double fmax = 0.0;
  for (size_t k = 0; k < m; ++k) {
    const double f = 1.0 - curve[k];
    if (!std::isnan(f) && f > fmax) fmax = f;
  }
  if (fmax < p) return km_nan();
  const double xmax = !std::isnan(xmax_in) ? xmax_in : ((m > 0) ? time[m - 1] : 0.0);
  // Entry k = 0 is the (0, F = 0) prefix, entry k >= 1 is curve point k - 1. A value
  // is "kept" at its first occurrence only (NaN counts as one value).
  auto f_at = [&](size_t k) { return k == 0 ? 0.0 : 1.0 - curve[k - 1]; };
  auto x_at = [&](size_t k) { return k == 0 ? 0.0 : time[k - 1]; };
  bool monotone = true; // F non-decreasing without NaN: repeats are then consecutive
  for (size_t k = 1; k <= m && monotone; ++k) {
    const double f = f_at(k);
    if (std::isnan(f) || f < f_at(k - 1)) monotone = false;
  }
  std::vector<char> kept(m + 1, 0);
  if (monotone) {
    kept[0] = 1;
    for (size_t k = 1; k <= m; ++k) kept[k] = (f_at(k) != f_at(k - 1));
  } else {
    std::unordered_set<double> seen;
    seen.reserve(2 * (m + 1));
    bool seen_nan = false;
    for (size_t k = 0; k <= m; ++k) {
      const double f = f_at(k);
      if (std::isnan(f)) { kept[k] = !seen_nan; seen_nan = true; }
      else kept[k] = seen.insert(f).second;
    }
  }
  // Smallest F + tol >= p and smallest F - tol >= p over kept non-NaN entries.
  int i_lo = -1, i_hi = -1;
  double best_lo = 0.0, best_hi = 0.0;
  size_t last_kept = 0;
  for (size_t k = 0; k <= m; ++k) {
    if (!kept[k]) continue;
    last_kept = k;
    const double f = f_at(k);
    if (std::isnan(f)) continue;
    const double a = f + tol, b = f - tol;
    if (a >= p && (i_lo < 0 || a < best_lo)) { i_lo = (int)k; best_lo = a; }
    if (b >= p && (i_hi < 0 || b < best_hi)) { i_hi = (int)k; best_hi = b; }
  }
  double q = km_nan();
  if (i_lo >= 0 && i_hi >= 0) q = (x_at(i_lo) + x_at(i_hi)) / 2.0;
  if (p == 0.0) q = 0.0;
  const double flast = f_at(last_kept);
  if (!std::isnan(flast) && std::abs(p - flast) < tol) {
    q = (i_lo >= 0) ? (x_at(i_lo) + xmax) / 2.0 : km_nan();
  }
  return q;
}

// Kaplan-Meier median with its Brookmeyer-Crowley interval at the normal
// quantile z (log band): lower limit = where the lower band reaches 0.5,
// upper limit = where the upper band does (the set of t whose pointwise test of
// S(t) = 0.5 is not rejected). Each entry NaN when not reached.
struct KMMedianCI { double median, lower, upper; };

inline KMMedianCI km_median_ci(const KMCurve& km, double z) {
  KMMedianCI r{km_nan(), km_nan(), km_nan()};
  if (km.empty()) return r;
  std::vector<double> lo, hi;
  km_log_band(km, z, lo, hi);
  r.median = km_step_quantile(km.time, km.surv, 0.5);
  r.lower = km_step_quantile(km.time, lo, 0.5);
  r.upper = km_step_quantile(km.time, hi, 0.5);
  return r;
}

// Restricted mean survival time to tau, integral_0^tau S(u) du, and its
// Greenwood-type variance sum_{t_j <= tau} A_j^2 d_j / (n_j (n_j - d_j)) with
// A_j = integral_{t_j}^tau S(u) du (terms with n_j == d_j are 0). This is the
// quantity survival's print.survfit(rmean = tau) reports (tau may exceed the
// last time; S is then carried forward).
struct KMRmst { double rmst, var; };

inline KMRmst km_rmst(const KMCurve& km, double tau) {
  // Rectangles r_k = (t_k - t_{k-1}) S(t_{k-1}) over the times <= tau, then tau.
  std::vector<double> tt, hh, ss;
  for (size_t k = 0; k < km.time.size(); ++k) {
    if (!(km.time[k] <= tau)) continue;
    tt.push_back(km.time[k]);
    ss.push_back(km.surv[k]);
    const double nr = km.n_risk[k], ne = km.n_event[k];
    hh.push_back((nr - ne) == 0.0 ? 0.0 : ne / (nr * (nr - ne)));
  }
  const double s_last = ss.empty() ? 1.0 : ss.back();
  tt.push_back(tau); ss.push_back(s_last); hh.push_back(0.0);
  const size_t n = tt.size();
  std::vector<double> rect(n);
  double prev_t = 0.0, prev_s = 1.0, mean = 0.0;
  for (size_t k = 0; k < n; ++k) {
    rect[k] = (tt[k] - prev_t) * prev_s;
    mean += rect[k];
    prev_t = tt[k]; prev_s = ss[k];
  }
  double var = 0.0, tail = 0.0;
  for (size_t k = n - 1; k >= 1; --k) {
    tail += rect[k];
    var += tail * tail * hh[k - 1];
  }
  return KMRmst{mean, var};
}

// Area under the curve on [0, tau] by left-endpoint rectangles over every
// curve time (the loop the R weighted-bootstrap helpers used).
inline double km_area_to(const KMCurve& km, double tau) {
  double area = 0.0, t_prev = 0.0, s_prev = 1.0;
  for (size_t k = 0; k <= km.time.size(); ++k) {
    if (t_prev >= tau) break;
    const double t_next = (k < km.time.size()) ? std::min(km.time[k], tau) : tau;
    area += s_prev * (t_next - t_prev);
    if (k < km.time.size()) { t_prev = km.time[k]; s_prev = km.surv[k]; }
  }
  return area;
}

// Case-weighted difference (treatment minus control) in the mean null-model
// martingale residual M_i = dead_i - Lambda(y_i), with the Breslow /
// Nelson-Aalen cumulative hazard Lambda(t) = sum_{t_j <= t} d_j / n_j on
// weighted counts (coxph(~ 1, weights, method = "breslow") residuals). With
// peto_prentice each residual is multiplied by the pooled weighted KM S(y_i-)
// (the Peto-Prentice / G(rho = 1) weight). Rows with non-finite input or a
// non-positive weight are dropped. NaN when an arm has no positive weight.
inline double null_martingale_mean_difference(const double* y, const int* dead, const int* w,
                                              const double* wt, int n, bool peto_prentice) {
  std::vector<int> keep;
  keep.reserve(n);
  for (int i = 0; i < n; ++i) {
    if (std::isfinite(y[i]) && std::isfinite(wt[i]) && wt[i] > 0.0 &&
        (dead[i] == 0 || dead[i] == 1)) keep.push_back(i);
  }
  if (keep.empty()) return km_nan();
  std::sort(keep.begin(), keep.end(), [y](int a, int b) { return y[a] < y[b]; });
  // Tied-time groups [gs[g], gs[g + 1]) with suffix-sum risk sets.
  const int m = (int)keep.size();
  std::vector<int> gs;
  std::vector<double> gd, gleave;
  for (int a = 0; a < m;) {
    const double t = y[keep[a]];
    double d = 0.0, leave = 0.0;
    int b = a;
    while (b < m && y[keep[b]] == t) {
      const double wj = wt[keep[b]];
      if (dead[keep[b]] == 1) d += wj;
      leave += wj;
      ++b;
    }
    gs.push_back(a); gd.push_back(d); gleave.push_back(leave);
    a = b;
  }
  gs.push_back(m);
  const int ng = (int)gd.size();
  std::vector<double> risk(ng);
  double acc = 0.0;
  for (int g = ng; g-- > 0;) { acc += gleave[g]; risk[g] = acc; }
  double cum_haz = 0.0, s_km = 1.0;
  double sum_t = 0.0, sum_c = 0.0, wsum_t = 0.0, wsum_c = 0.0;
  for (int g = 0; g < ng; ++g) {
    const double s_before = s_km;
    if (gd[g] > 0.0) {
      cum_haz += gd[g] / risk[g];
      s_km *= (risk[g] - gd[g]) / risk[g];
    }
    for (int k = gs[g]; k < gs[g + 1]; ++k) {
      const int i = keep[k];
      double mres = static_cast<double>(dead[i]) - cum_haz;
      if (peto_prentice) mres *= s_before;
      if (w[i] == 1) { sum_t += wt[i] * mres; wsum_t += wt[i]; }
      else if (w[i] == 0) { sum_c += wt[i] * mres; wsum_c += wt[i]; }
    }
  }
  if (!(wsum_t > 0.0) || !(wsum_c > 0.0)) return km_nan();
  return sum_t / wsum_t - sum_c / wsum_c;
}

} // namespace edi_km

#endif
