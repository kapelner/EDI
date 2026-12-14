#ifndef EDI_SURVIVAL_TURNBULL_NPMLE_H
#define EDI_SURVIVAL_TURNBULL_NPMLE_H

// Portable (EDI_CORE_ONLY-safe) Turnbull NPMLE for interval-censored survival data and the
// two-sample interval-censored weighted log-rank tests built on it (v1.2.0-TODO-282: replaces
// EDI's calls into the 'interval' package).
//
// Methods:
//   Turnbull, B. W. (1976). The empirical distribution function with arbitrarily grouped,
//     censored and truncated data. JRSS-B 38, 290-295. (Support on the maximal intersections
//     ("Turnbull intervals"), self-consistency EM.)
//   Fay, M. P. and Shaw, P. A. (2010). Exact and asymptotic weighted logrank tests for interval
//     censored data: the interval R package. J. Stat. Softw. 36(2), 1-34. (Score tests: scores
//     from the pooled NPMLE, "logrank1" = Sun's scores, "wmw" = Wilcoxon-Mann-Whitney scores;
//     permutation central-limit ("pclt") and exact network-algorithm permutation p-values.)
//
// Two NPMLE engines (TurnbullControl::engine), both on the same support construction:
//   * emicm (the default, DECISION-v1.2.0-TODO-282c): EMICM (Wellner and Zhan 1997) run to the
//     true NPMLE, stopping when the Kuhn-Tucker / Frank-Wolfe gap (max_j d_j - W) / W <= 1e-10.
//     Much faster than interval's EM where that EM crawls (current-status data), and closer to the
//     maximum: masses agree with interval::icfit() to its own tolerance, not bit for bit.
//   * interval_compat (internal, golden tests only): interval::icfit()'s own EM and stopping rule,
//     reproduced iteration for iteration as described next.
// The interval_compat computations follow the 'interval' package (Michael P. Fay; GPL >= 2) and its
// dependency 'perm' (Michael P. Fay; GPL >= 2) step for step so that results agree with
// interval::icfit() / interval::ictest() at their defaults to rounding error, including the
// details that decide which iterate is reported:
//   * Aintmap(): maximal intersections with the default open/closed conventions (L == R is an
//     exact time [L, L]; otherwise (L, R], and (L, Inf) when R = Inf), via the half-gap eps shift.
//   * icfitCalc(): start at the column means of A / rowSums(A); plain self-consistency EM;
//     stop when max_j(d_j - n) over the positive masses is below epsilon = 1e-6 (d_j the
//     score of mass j); masses below a lower bound are zeroed each iteration, the bound
//     stepping down 10^0, 10^-1, ..., 10^ceiling(log10(epsilon)) restricted to <= max(1/n,
//     epsilon) whenever zeroing leaves some observation with no mass; maxit = 10000 in total;
//     Kuhn-Tucker repair; zero masses dropped at the end.
//   * scoresFromFit(), ictest()'s two-group branch, perm::permTS() with methodRuleIC1 (exact
//     network algorithm when n <= 20, otherwise the permutational central limit theorem),
//     twosample.pclt(), twosample.exact.network() and calcPvals() (12 significant digits; sums
//     within a tiny tolerance of the observed one also count as ties on the exact path, see
//     twosample_exact_network()).
// R's long-double accumulators (sum, mean with its second-pass correction, cumsum) are
// mirrored with long double so the EM path, and so the stopping iteration, is the same.
// Golden tests: test-native-turnbull-npmle-icfit-golden.R and
// test-native-interval-censored-score-test-ictest-golden.R.
//
// Optional case weights (not in 'interval'): the weighted self-consistency EM maximises
// sum_i w_i log(sum_j A_ij p_j). Rows with w_i <= 0 are dropped before the support is built,
// the remaining weights are rescaled to mean 1, and the same iteration is run with
// A_ij replaced by w_i A_ij in the score sums. All-unit weights give exactly the unweighted path.

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <limits>
#include <numeric>
#include <stdexcept>
#include <string>
#include <vector>

#include "edi_distributions.h"

namespace edi_turnbull {

typedef long double ldouble;

// R's mean(): long-double sum / n plus the second-pass correction sum(x - s) / n.
inline double r_mean(const double* x, std::size_t n) {
  ldouble s = 0.0L;
  for (std::size_t i = 0; i < n; ++i) s += x[i];
  s /= (ldouble)n;
  if (std::isfinite((double)s)) {
    ldouble t = 0.0L;
    for (std::size_t i = 0; i < n; ++i) t += (x[i] - s);
    s += t / (ldouble)n;
  }
  return (double)s;
}
inline double r_mean(const std::vector<double>& x) { return r_mean(x.data(), x.size()); }

inline double r_sum(const std::vector<double>& x) {
  ldouble s = 0.0L;
  for (double v : x) s += v;
  return (double)s;
}

// R's R_pow_di (repeated squaring) and fprec() (signif()).
inline double r_pow_di(double x, int n) {
  double xn = 1.0;
  if (std::isnan(x)) return x;
  if (n != 0) {
    if (!std::isfinite(x)) return std::pow(x, (double)n);
    const bool is_neg = (n < 0);
    if (is_neg) n = -n;
    for (;;) {
      if (n & 01) xn *= x;
      if (n >>= 1) x *= x; else break;
    }
    if (is_neg) xn = 1.0 / xn;
  }
  return xn;
}

inline double r_signif(double x, int dig) {
  if (std::isnan(x) || !std::isfinite(x) || x == 0.0) return x;
  if (dig > 22) return x;
  if (dig < 1) dig = 1;
  const int max10e = std::numeric_limits<double>::max_exponent10;  // 308
  double sgn = 1.0;
  if (x < 0.0) { sgn = -1.0; x = -x; }
  const double l10 = std::log10(x);
  int e10 = (int)(dig - 1 - std::floor(l10));
  if (std::fabs(l10) < max10e - 2) {
    double p10 = 1.0;
    if (e10 > max10e) { p10 = r_pow_di(10.0, e10 - max10e); e10 = max10e; }
    if (e10 > 0) {
      const double pow10 = r_pow_di(10.0, e10);
      return sgn * (std::nearbyint((x * pow10) * p10) / pow10) / p10;
    }
    const double pow10 = r_pow_di(10.0, -e10);
    return sgn * (std::nearbyint(x / pow10) * pow10);
  }
  // Extreme magnitudes (|log10 x| >= 306): scale in two steps as R does.
  const bool do_round = max10e - l10 >= r_pow_di(10.0, -dig);
  const int e2 = dig + ((e10 > 0) ? 1 : 6);
  const double p10 = r_pow_di(10.0, e2);
  const double P10 = r_pow_di(10.0, e10 - e2);
  x *= p10;
  x *= P10;
  if (do_round) x += 0.5;
  x = std::floor(x) / p10;
  return sgn * x / P10;
}

// as.numeric(as.character(x)) for a double: R prints 15 significant digits.
inline double r_char_roundtrip(double x, std::string* key = nullptr) {
  char buf[64];
  std::snprintf(buf, sizeof(buf), "%.15g", x);
  if (key) *key = buf;
  return std::strtod(buf, nullptr);
}

// --------------------------------------------------------------------------------------------
// Turnbull NPMLE (interval::icfit() at icfitControl() defaults).

struct TurnbullFit {
  std::vector<double> int_L, int_R;    // support intervals (kept columns), increasing
  std::vector<char> int_Lin, int_Rin;  // closed at the left / right end?
  std::vector<double> pf;              // masses
  std::vector<int> row_lo, row_hi;     // each (used) row covers kept columns row_lo..row_hi
  std::vector<int> rows;               // original (0-based) index of each used row
  std::vector<double> row_w;           // weights (rescaled to mean 1) of the used rows
  int numit = 0;
  double error = 0.0;
  bool converge = false;
  bool anypzero = false;
  std::string message;
};

// emicm (default, DECISION-v1.2.0-TODO-282c): EMICM to the true NPMLE (Wellner and Zhan 1997).
// interval_compat: interval::icfit()'s own EM and stopping rule, bit for bit (golden tests).
enum class TurnbullEngine { emicm, interval_compat };

struct TurnbullControl {
  TurnbullEngine engine = TurnbullEngine::emicm;
  double epsilon = 1e-6;     // interval_compat: icfitControl()$epsilon
  int maxit = 10000;         // both engines: iteration cap
  double kkt_tol = 1e-10;    // emicm: stop when (max_j d_j - W) / W <= kkt_tol
};

namespace detail {

// Aintmap(L, R) with Lin = (L == R), Rin = (R != Inf). Fills the interval map and each row's
// column range. Throws when some row covers no column.
inline void aintmap(const std::vector<double>& L, const std::vector<double>& R,
                    std::vector<double>& iL, std::vector<double>& iR,
                    std::vector<char>& iLin, std::vector<char>& iRin,
                    std::vector<int>& lo, std::vector<int>& hi) {
  const std::size_t n = L.size();
  const double inf = std::numeric_limits<double>::infinity();
  std::vector<char> Lin(n), Rin(n);
  for (std::size_t i = 0; i < n; ++i) {
    Lin[i] = (L[i] == R[i]);
    Rin[i] = !(R[i] == inf);
  }
  std::vector<double> vals;
  vals.reserve(2 * n + 2);
  vals.push_back(0.0);
  vals.insert(vals.end(), L.begin(), L.end());
  vals.insert(vals.end(), R.begin(), R.end());
  vals.push_back(inf);
  std::sort(vals.begin(), vals.end());
  vals.erase(std::unique(vals.begin(), vals.end()), vals.end());
  double eps = inf;
  for (std::size_t j = 1; j < vals.size(); ++j) eps = std::min(eps, vals[j] - vals[j - 1]);
  eps = eps / 2.0;
  std::vector<double> Le(L), Re(R);
  for (std::size_t i = 0; i < n; ++i) {
    if (!Lin[i]) Le[i] = L[i] + eps;
    if (!Rin[i]) Re[i] = R[i] - eps;
  }
  // order(c(Le, Re + eps/2)), stable on ties (L's before R's, then by index).
  std::vector<double> key(2 * n);
  for (std::size_t i = 0; i < n; ++i) { key[i] = Le[i]; key[n + i] = Re[i] + eps / 2.0; }
  std::vector<std::size_t> o(2 * n);
  std::iota(o.begin(), o.end(), 0);
  std::stable_sort(o.begin(), o.end(), [&](std::size_t a, std::size_t b) { return key[a] < key[b]; });
  iL.clear(); iR.clear(); iLin.clear(); iRin.clear();
  for (std::size_t p = 1; p < 2 * n; ++p) {
    const bool cur_is_R = o[p] >= n, prev_is_L = o[p - 1] < n;
    if (cur_is_R && prev_is_L) {
      const std::size_t a = o[p - 1], b = o[p];
      iL.push_back(L[a]);
      iR.push_back(R[b - n]);
      iLin.push_back(Lin[a]);
      iRin.push_back(Rin[b - n]);
    }
  }
  const std::size_t k = iL.size();
  std::vector<double> iLe(iL), iRe(iR);
  for (std::size_t j = 0; j < k; ++j) {
    if (!iLin[j]) iLe[j] = iL[j] + eps;
    if (!iRin[j]) iRe[j] = iR[j] - eps;
  }
  lo.assign(n, 0);
  hi.assign(n, -1);
  // A[i, j] = Le[i] <= iRe[j] & Re[i] >= iLe[j]; iLe and iRe increase in j, so the set is
  // the contiguous range [first j with iRe[j] >= Le[i], last j with iLe[j] <= Re[i]].
  for (std::size_t i = 0; i < n; ++i) {
    const int j1 = (int)(std::lower_bound(iRe.begin(), iRe.end(), Le[i]) - iRe.begin());
    const int j2 = (int)(std::upper_bound(iLe.begin(), iLe.end(), Re[i]) - iLe.begin()) - 1;
    lo[i] = j1;
    hi[i] = j2;
  }
  // interval: if k == 1 and the only interval is [0, Inf), A is all ones.
  if (k == 1 && iL[0] == 0.0 && iR[0] == inf) {
    for (std::size_t i = 0; i < n; ++i) { lo[i] = 0; hi[i] = 0; }
  }
  for (std::size_t i = 0; i < n; ++i) {
    if (hi[i] < lo[i]) throw std::invalid_argument("A row all zeros. Appears that there are some R<L");
  }
}

// Weighted pool-adjacent-violators: isotonic (non-decreasing) least squares fit of y with
// weights w; returns the fitted values.
inline std::vector<double> weighted_pava(const std::vector<double>& y, const std::vector<double>& w) {
  const std::size_t m = y.size();
  std::vector<double> val, wt;
  std::vector<std::size_t> len;
  val.reserve(m); wt.reserve(m); len.reserve(m);
  for (std::size_t i = 0; i < m; ++i) {
    val.push_back(y[i]); wt.push_back(w[i]); len.push_back(1);
    while (val.size() > 1 && val[val.size() - 2] > val.back()) {
      const double w2 = wt.back(), v2 = val.back();
      const std::size_t l2 = len.back();
      val.pop_back(); wt.pop_back(); len.pop_back();
      const double wsum = wt.back() + w2;
      val.back() = (wsum > 0.0) ? (wt.back() * val.back() + w2 * v2) / wsum : 0.5 * (val.back() + v2);
      wt.back() = wsum;
      len.back() += l2;
    }
  }
  std::vector<double> out;
  out.reserve(m);
  for (std::size_t b = 0; b < val.size(); ++b) out.insert(out.end(), len[b], val[b]);
  return out;
}

// EMICM (Wellner, J. A. and Zhan, Y. (1997). A hybrid algorithm for computation of the
// nonparametric maximum likelihood estimator from censored data. JASA 92, 945-959), written from
// the paper: each iteration takes one iterative-convex-minorant step on the cumulative masses
// F_m = p_0 + ... + p_m, m < k - 1 (Groeneboom and Wellner 1992; Jongbloed 1998: the Newton step
// with the Hessian's diagonal, i.e. a weighted isotonic regression of F + g / h on weights h,
// clipped to [0, 1], accepted with step halving only if the log-likelihood does not fall), then
// one self-consistency EM step. Maximises sum_i w_i log(sum_{j = lo_i}^{hi_i} p_j), sum w_i = W.
// Stops when the Frank-Wolfe / Kuhn-Tucker gap (max_j d_j - W) / W <= kkt_tol, where
// d_j = sum_{i covers j} w_i / P_i; the gap bounds loglik(NPMLE) - loglik(p) by kkt_tol * W.
inline void emicm(const std::vector<int>& lo, const std::vector<int>& hi, const std::vector<double>& wt,
                  std::vector<double>& p, double kkt_tol, int maxit,
                  int& numit, double& gap, bool& converged, std::string& message) {
  const std::size_t n = lo.size();
  const int k = (int)p.size();
  ldouble Wl = 0.0L;
  for (double v : wt) Wl += v;
  const double W = (double)Wl;
  std::vector<double> F(k), Fs(k), Fn(k), pr(n), d(k), dd(k + 1), g(k), h(k), y(k), hw(k);
  auto cum = [&](const std::vector<double>& q, std::vector<double>& out) {
    ldouble c = 0.0L;
    for (int j = 0; j < k; ++j) { c += q[j]; out[j] = (double)c; }
    out[k - 1] = 1.0;
  };
  auto probs_from_F = [&](const std::vector<double>& FF, ldouble& ll) {
    ll = 0.0L;
    for (std::size_t i = 0; i < n; ++i) {
      const double v = FF[hi[i]] - (lo[i] > 0 ? FF[lo[i] - 1] : 0.0);
      if (!(v > 0.0)) return false;
      pr[i] = v;
      ll += wt[i] * std::log((ldouble)v);
    }
    return true;
  };
  auto scores_d = [&]() {  // d_j from pr, by a difference array
    std::fill(dd.begin(), dd.end(), 0.0);
    for (std::size_t i = 0; i < n; ++i) { const double b = wt[i] / pr[i]; dd[lo[i]] += b; dd[hi[i] + 1] -= b; }
    ldouble run = 0.0L;
    for (int j = 0; j < k; ++j) { run += dd[j]; d[j] = (double)run; }
  };
  converged = false;
  message = "maxit reached";
  numit = 0;
  gap = std::numeric_limits<double>::infinity();
  for (int it = 1; it <= maxit; ++it) {
    numit = it;
    // Kuhn-Tucker gap at the current p.
    ldouble ll0;
    cum(p, F);
    if (!probs_from_F(F, ll0)) throw std::invalid_argument("EMICM: an observation has zero probability");
    scores_d();
    double dmax = -std::numeric_limits<double>::infinity();
    for (int j = 0; j < k; ++j) dmax = std::max(dmax, d[j]);
    gap = (dmax - W) / W;
    if (gap <= kkt_tol) { converged = true; message = "normal convergence"; numit = it - 1; break; }
    // ICM step on F_0..F_{k-2}.
    std::fill(g.begin(), g.end(), 0.0);
    std::fill(h.begin(), h.end(), 0.0);
    for (std::size_t i = 0; i < n; ++i) {
      const double a = wt[i] / pr[i], a2 = a / pr[i];
      if (hi[i] < k - 1) { g[hi[i]] += a; h[hi[i]] += a2; }
      if (lo[i] > 0) { g[lo[i] - 1] -= a; h[lo[i] - 1] += a2; }
    }
    const int m = k - 1;
    double hmax = 0.0;
    for (int j = 0; j < m; ++j) hmax = std::max(hmax, h[j]);
    std::vector<double> ym(m), wm(m);
    for (int j = 0; j < m; ++j) {
      const double hh = std::max(h[j], hmax > 0.0 ? 1e-12 * hmax : 1e-300);
      ym[j] = F[j] + g[j] / hh;
      wm[j] = hh;
    }
    std::vector<double> Fiso = weighted_pava(ym, wm);
    for (int j = 0; j < m; ++j) Fs[j] = std::min(1.0, std::max(0.0, Fiso[j]));
    Fs[k - 1] = 1.0;
    double alpha = 1.0;
    ldouble ll_new;
    bool accepted = false;
    while (alpha >= 1e-12) {
      for (int j = 0; j < k; ++j) Fn[j] = F[j] + alpha * (Fs[j] - F[j]);
      Fn[k - 1] = 1.0;
      if (probs_from_F(Fn, ll_new) && ll_new >= ll0) { accepted = true; break; }
      alpha *= 0.5;
    }
    if (accepted) {
      double prev = 0.0;
      for (int j = 0; j < k; ++j) { p[j] = std::max(0.0, Fn[j] - prev); prev = std::max(prev, Fn[j]); }
    }
    // EM step.
    cum(p, F);
    if (!probs_from_F(F, ll0)) throw std::invalid_argument("EMICM: an observation has zero probability");
    scores_d();
    ldouble s = 0.0L;
    for (int j = 0; j < k; ++j) { p[j] = p[j] * d[j] / W; s += p[j]; }
    for (int j = 0; j < k; ++j) p[j] = (double)(p[j] / s);
  }
}

}  // namespace detail

// L, R: interval endpoints (R may be +Inf). w: optional case weights (empty = unweighted,
// exactly interval::icfit()). Throws std::invalid_argument on NaN endpoints, R < L, or no
// usable rows.
inline TurnbullFit turnbull_npmle(const std::vector<double>& L_in, const std::vector<double>& R_in,
                                  const std::vector<double>& w_in = std::vector<double>(),
                                  const TurnbullControl& ctl = TurnbullControl()) {
  if (L_in.size() != R_in.size()) throw std::invalid_argument("length of L and R must be the same");
  const bool weighted = !w_in.empty();
  if (weighted && w_in.size() != L_in.size()) throw std::invalid_argument("weights must have the length of L");
  TurnbullFit fit;
  std::vector<double> L, R, wt;
  for (std::size_t i = 0; i < L_in.size(); ++i) {
    if (std::isnan(L_in[i]) || std::isnan(R_in[i])) throw std::invalid_argument("L and R must not be NA/NaN");
    if (weighted) {
      if (!std::isfinite(w_in[i]) || w_in[i] < 0.0) throw std::invalid_argument("weights must be finite and non-negative");
      if (!(w_in[i] > 0.0)) continue;
    }
    L.push_back(L_in[i]);
    R.push_back(R_in[i]);
    fit.rows.push_back((int)i);
    if (weighted) wt.push_back(w_in[i]);
  }
  const std::size_t n = L.size();
  if (n == 0) throw std::invalid_argument("no observations with positive weight");
  if (weighted) {
    const double sw = r_sum(wt);
    for (double& v : wt) v = v * (double)n / sw;
  } else {
    wt.assign(n, 1.0);
  }
  fit.row_w = wt;
  std::vector<double> iL, iR;
  std::vector<char> iLin, iRin;
  std::vector<int> lo, hi;
  detail::aintmap(L, R, iL, iR, iLin, iRin, lo, hi);
  const int k = (int)iL.size();
  std::vector<double> pbar;
  if (k == 1) {
    pbar.assign(1, 1.0);
    fit.error = 0.0;
    fit.numit = 0;
    fit.converge = true;
    fit.message = "normal convergence";
  } else {
    // pbar = apply(A / rowSums(A), 2, mean) (weighted: mean of w_i A_ij / rowSums(A)_i).
    {
      std::vector<double> colv(n);
      pbar.assign(k, 0.0);
      for (int j = 0; j < k; ++j) {
        for (std::size_t i = 0; i < n; ++i) {
          const bool in = (lo[i] <= j && j <= hi[i]);
          const double a_over_rs = in ? 1.0 / (double)(hi[i] - lo[i] + 1) : 0.0;
          colv[i] = weighted ? wt[i] * a_over_rs : a_over_rs;
        }
        pbar[j] = r_mean(colv);
      }
      const double s = r_sum(pbar);
      for (double& v : pbar) v = v / s;
    }
    if (ctl.engine == TurnbullEngine::emicm) {
      detail::emicm(lo, hi, wt, pbar, ctl.kkt_tol, ctl.maxit, fit.numit, fit.error, fit.converge, fit.message);
    } else {
    const double nd = (double)n;
    const double inv_n = 1.0 / nd;
    std::vector<double> Apbar(n), newpbar(k), d(k), u(k);
    // Speed without changing a bit: zero masses stay zero under EM, and adding an exact 0 to a
    // positive running sum is a no-op, so A p and the new masses are summed over the columns
    // with positive mass only ("act", ascending; [act_a[i], act_b[i]) are row i's entries),
    // in the same order as the dense products. Only the score d_j of a zero-mass column (used
    // for the Kuhn-Tucker check alone) comes from a difference array, which may differ from the
    // dense sum in the last bits.
    std::vector<int> act, act_a(n), act_b(n);
    auto set_active = [&](const std::vector<double>& p) {
      act.clear();
      for (int j = 0; j < k; ++j) if (p[j] != 0.0) act.push_back(j);
      for (std::size_t i = 0; i < n; ++i) {
        act_a[i] = (int)(std::lower_bound(act.begin(), act.end(), lo[i]) - act.begin());
        act_b[i] = (int)(std::upper_bound(act.begin(), act.end(), hi[i]) - act.begin());
      }
    };
    auto compute_Apbar = [&](const std::vector<double>& p) {
      set_active(p);
      bool any_zero = false;
      for (std::size_t i = 0; i < n; ++i) {
        double s = 0.0;
        for (int a = act_a[i]; a < act_b[i]; ++a) s += p[act[a]];
        Apbar[i] = s;
        if (s == 0.0) any_zero = true;
      }
      return any_zero;
    };
    std::vector<double> d_diff(k + 1);
    // Self-consistency EM for one lower bound (interval's em()). Returns via the captured state.
    int count = 0;
    double error = 0.0;
    bool converge = false;
    std::string message;
    auto em = [&](double lower_bound, int startcount) {
      converge = false;
      message = "normal convergence";
      if (compute_Apbar(pbar)) throw std::invalid_argument("initfit$pf does not have nonzero values associated with needed intmap spaces");
      int i_it = startcount;
      // R's for (i in startcount:maxit); startcount <= maxit whenever this is reached.
      for (i_it = startcount; i_it <= ctl.maxit; ++i_it) {
        // act / act_a / act_b describe pbar here (set by the last compute_Apbar(pbar or newpbar)).
        std::vector<double> np_d(k, 0.0), d_d(k, 0.0);
        const bool all_active = ((int)act.size() == k);
        if (!all_active) std::fill(d_diff.begin(), d_diff.end(), 0.0);
        for (std::size_t i = 0; i < n; ++i) {
          const double b = 1.0 / Apbar[i];       // (A / A.pbar)[i, j] for A_ij = 1
          const double bw = weighted ? b * wt[i] : b;
          const double fac = weighted ? wt[i] * inv_n : inv_n;
          for (int a = act_a[i]; a < act_b[i]; ++a) {
            const int j = act[a];
            np_d[j] += (b * pbar[j]) * fac;
            d_d[j] += bw;
          }
          if (!all_active) { d_diff[lo[i]] += bw; d_diff[hi[i] + 1] -= bw; }
        }
        if (!all_active) {
          ldouble run = 0.0L;
          for (int j = 0; j < k; ++j) {
            run += d_diff[j];
            if (pbar[j] == 0.0) d_d[j] = (double)run;
          }
        }
        for (int j = 0; j < k; ++j) { newpbar[j] = np_d[j]; d[j] = d_d[j]; }
        error = -std::numeric_limits<double>::infinity();
        bool any_u_neg = false;
        for (int j = 0; j < k; ++j) {
          u[j] = -d[j] + nd;
          if (newpbar[j] > 0.0) u[j] = 0.0;
          const double e = (d[j] + u[j]) - nd;
          if (e > error) error = e;
          if (u[j] < 0.0) any_u_neg = true;
        }
        if (error < ctl.epsilon) {
          pbar = newpbar;
          converge = true;
          if (any_u_neg) {
            message = "Kuhn-Tucker conditions not met, self-consistent estimator not MLE";
            for (int j = 0; j < k; ++j) if (u[j] < 0.0) pbar[j] = lower_bound;
            const double s = r_sum(pbar);
            for (double& v : pbar) v = v / s;
          }
          break;
        }
        for (int j = 0; j < k; ++j) if (newpbar[j] < lower_bound) newpbar[j] = 0.0;
        if (compute_Apbar(newpbar)) {
          message = "lower bound too high";
          break;
        }
        pbar = newpbar;
        if (i_it == ctl.maxit) message = "maxit reached";
      }
      count = (i_it > ctl.maxit) ? ctl.maxit : i_it;
    };
    std::vector<double> lower_bounds;
    {
      const int top = (int)std::ceil(std::log10(ctl.epsilon));
      const double cap = std::max(1.0 / nd, ctl.epsilon);
      for (int e = 0; e >= top; --e) {
        const double lb = std::pow(10.0, (double)e);
        if (lb <= cap) lower_bounds.push_back(lb);
      }
    }
    for (double lb : lower_bounds) {
      em(lb, count + 1);
      if (message == "normal convergence") break;
      if (count == ctl.maxit) { message = "problem with convergence, increase maxit"; break; }
    }
    fit.numit = count;
    fit.error = error;
    fit.converge = converge;
    fit.message = message;
    }  // interval_compat
  }
  // Drop zero masses (interval keeps pf != 0) and re-index each row's column range.
  std::vector<int> new_index(k, -1);
  int kk = 0;
  for (int j = 0; j < k; ++j) {
    if (pbar[j] != 0.0) {
      new_index[j] = kk++;
      fit.int_L.push_back(iL[j]);
      fit.int_R.push_back(iR[j]);
      fit.int_Lin.push_back(iLin[j]);
      fit.int_Rin.push_back(iRin[j]);
      fit.pf.push_back(pbar[j]);
    }
  }
  fit.anypzero = (kk < k);
  fit.row_lo.resize(n);
  fit.row_hi.resize(n);
  for (std::size_t i = 0; i < n; ++i) {
    int a = -1, b = -2;
    for (int j = lo[i]; j <= hi[i]; ++j) {
      if (new_index[j] >= 0) { if (a < 0) a = new_index[j]; b = new_index[j]; }
    }
    fit.row_lo[i] = a;
    fit.row_hi[i] = b;  // b < a: the row carries no mass (cannot happen at a converged fit)
  }
  return fit;
}

// --------------------------------------------------------------------------------------------
// Interval-censored two-sample score tests (interval::ictest(L, R, group, scores) defaults).

enum class IcScores { logrank1, wmw };

// interval:::scoresFromFit(): one score per used row of the fit.
inline std::vector<double> ic_scores_from_fit(const TurnbullFit& fit, IcScores scores) {
  const int k = (int)fit.pf.size();
  std::vector<double> phat(k + 1), Shat(k + 1), ck(k);
  phat[0] = 0.0;
  for (int j = 0; j < k; ++j) phat[j + 1] = fit.pf[j];
  {
    ldouble s = 0.0L;
    for (int j = 0; j <= k; ++j) { s += phat[j]; Shat[j] = 1.0 - (double)s; }
  }
  if (scores == IcScores::logrank1) {
    std::vector<double> Stilde(k + 1);
    Stilde[0] = std::exp(-0.0);
    ldouble s = 0.0L;
    for (int j = 0; j < k; ++j) {
      s += phat[j + 1] / Shat[j];
      Stilde[j + 1] = std::exp(-(double)s);
    }
    for (int j = 0; j < k; ++j) {
      ck[j] = (1.0 / phat[j + 1]) * (Shat[j] * std::log(Stilde[j]) - Shat[j + 1] * std::log(Stilde[j + 1]));
    }
  } else {
    for (int j = 0; j < k; ++j) ck[j] = Shat[j] + Shat[j + 1] - 1.0;
  }
  bool all_finite = true;
  for (double v : ck) if (!std::isfinite(v)) { all_finite = false; break; }
  const std::size_t n = fit.row_lo.size();
  std::vector<double> cc(n);
  for (std::size_t i = 0; i < n; ++i) {
    ldouble num = 0.0L, den = 0.0L;
    const int a = all_finite ? fit.row_lo[i] : 0;
    const int b = all_finite ? fit.row_hi[i] : k - 1;
    for (int j = a; j <= b; ++j) {
      const double Aij = (j >= fit.row_lo[i] && j <= fit.row_hi[i]) ? 1.0 : 0.0;
      num += (Aij * phat[j + 1]) * ck[j];
      den += Aij * phat[j + 1];
    }
    cc[i] = (double)num / (double)den;
  }
  return cc;
}

namespace detail {

// perm:::twosample.pclt(): Z for the first group (x) of W = c(x, y).
inline void twosample_pclt(const std::vector<double>& x, const std::vector<double>& y,
                           double& Z, double& p_twosided) {
  std::vector<double> W(x);
  W.insert(W.end(), y.begin(), y.end());
  std::vector<double> grp(W.size(), 0.0);
  for (std::size_t i = 0; i < x.size(); ++i) grp[i] = 1.0;
  const std::size_t n = W.size();
  ldouble t0 = 0.0L;
  for (std::size_t i = 0; i < n; ++i) t0 += W[i] * grp[i];
  const double T0 = (double)t0;
  const double ms = r_mean(W), mg = r_mean(grp);
  ldouble sse_s = 0.0L, sse_g = 0.0L;
  for (std::size_t i = 0; i < n; ++i) {
    const double a = W[i] - ms, b = grp[i] - mg;
    sse_s += a * a;
    sse_g += b * b;
  }
  const double nd = (double)n;
  Z = std::sqrt(nd - 1.0) * (T0 - nd * ms * mg) / std::sqrt((double)sse_s * (double)sse_g);
  const double p_lte = edi_pnorm(Z);
  const double p_gte = 1.0 - edi_pnorm(Z);
  p_twosided = std::min(1.0, 2.0 * std::min(p_lte, p_gte));
}

inline double choose_int(int n, int k) {
  if (k < 0 || k > n) return 0.0;
  if (k > n - k) k = n - k;
  std::uint64_t r = 1;
  for (int j = 1; j <= k; ++j) r = r * (std::uint64_t)(n - k + j) / (std::uint64_t)j;
  return (double)r;
}

// perm:::twosample.exact.network() + calcPvals(digits = 12): the exact permutation
// distribution of sum(x) given the pooled scores, as a two-sided "central" p-value.
inline double twosample_exact_network(const std::vector<double>& x, const std::vector<double>& y) {
  // table(group, scores): columns are the distinct 15-significant-digit score strings,
  // ordered by value; V their numeric value, M the x-counts, T the totals.
  struct Lev { double v; std::string key; int M; int T; };
  std::vector<Lev> lev;
  auto add = [&](double s, bool in_x) {
    std::string key;
    const double v = r_char_roundtrip(s, &key);
    for (Lev& l : lev) if (l.key == key) { l.T += 1; if (in_x) l.M += 1; return; }
    lev.push_back(Lev{v, key, in_x ? 1 : 0, 1});
  };
  for (double s : x) add(s, true);
  for (double s : y) add(s, false);
  std::stable_sort(lev.begin(), lev.end(), [](const Lev& a, const Lev& b) { return a.v < b.v; });
  const int k = (int)lev.size();
  const int m = (int)x.size();
  int N = 0;
  for (const Lev& l : lev) N += l.T;
  ldouble t0 = 0.0L;
  for (const Lev& l : lev) t0 += l.v * (double)l.M;
  const double T0_raw = (double)t0;
  if (k < 2) return 1.0;
  // Enumerate count vectors c (0 <= c_j <= T_j, sum c = m) lexicographically, c_1 most
  // significant, as the network's path list is ordered.
  std::vector<int> suffix_T(k + 1, 0);
  for (int j = k - 1; j >= 0; --j) suffix_T[j] = suffix_T[j + 1] + lev[j].T;
  std::vector<double> Tj, wg;
  std::vector<int> c(k, 0);
  // Iterative DFS.
  struct Frame { int j; int cum; double t; double wgt; int c; int cmax; };
  std::vector<Frame> st;
  auto push_stage = [&](int j, int cum, double t, double wgt) {
    const int cmin = std::max(0, m - cum - suffix_T[j + 1]);
    const int cmax = std::min(lev[j].T, m - cum);
    st.push_back(Frame{j, cum, t, wgt, cmin, cmax});
  };
  push_stage(0, 0, 0.0, 1.0);
  while (!st.empty()) {
    Frame& f = st.back();
    if (f.c > f.cmax) { st.pop_back(); continue; }
    const int cj = f.c++;
    const double term = (double)cj * lev[f.j].v;
    const double t = (f.j == 0) ? term : f.t + term;
    const double wgt = (f.j == 0) ? choose_int(lev[0].T, cj) : f.wgt * choose_int(lev[f.j].T, cj);
    const int cum = f.cum + cj;
    if (f.j == k - 1) {
      Tj.push_back(t);
      wg.push_back(wgt);
    } else {
      push_stage(f.j + 1, cum, t, wgt);
    }
  }
  (void)N;
  ldouble den = 0.0L, mus = 0.0L;
  for (std::size_t p = 0; p < Tj.size(); ++p) { den += wg[p]; mus += wg[p] * Tj[p]; }
  const double denom = (double)den;
  const double mu = (double)mus / denom;
  const double T0 = r_signif(T0_raw - mu, 12);
  // perm compares the sums after signif(., 12) only. Two configurations whose sums are equal in
  // exact arithmetic can still differ there by the ~1e-16 rounding noise carried by the scores
  // (it depends on the BLAS that ran the EM), so whether such a tie counts flips between
  // machines. EDI also counts sums within tie_tol of T0 as ties: 1e-11 times the total absolute
  // score mass, far above rounding noise and far below the gap between genuinely distinct sums
  // (a deliberate deviation from perm, which only shows on those knife-edge ties; accepted by the
  // owner, DECISION-v1.2.0-TODO-282f).
  ldouble abs_mass = 0.0L;
  for (const Lev& l : lev) abs_mass += std::fabs(l.v) * (double)l.T;
  const double tie_tol = 1e-11 * std::max(1.0, (double)abs_mass);
  ldouble lte = 0.0L, gte = 0.0L;
  for (std::size_t p = 0; p < Tj.size(); ++p) {
    const double tj = r_signif(Tj[p] - mu, 12);
    const bool tie = std::fabs(tj - T0) <= tie_tol;
    if (tie || tj <= T0) lte += wg[p];
    if (tie || tj >= T0) gte += wg[p];
  }
  const double p_lte = (double)lte / denom, p_gte = (double)gte / denom;
  return std::min(1.0, 2.0 * std::min(p_lte, p_gte));
}

}  // namespace detail

struct IcTestResult {
  double estimate = std::numeric_limits<double>::quiet_NaN();   // mean(first group) - mean(second)
  double statistic = std::numeric_limits<double>::quiet_NaN();  // pclt Z (first group); NaN for exact
  double p_value = std::numeric_limits<double>::quiet_NaN();
  int first_group = -1;   // the group label that appears first in the data (ictest's ug[1])
  int second_group = -1;
  double U[2] = {0.0, 0.0};   // score sums, in ug order
  int N[2] = {0, 0};
  bool exact = false;         // n <= 20: exact network p-value, no statistic
  bool all_scores_zero = false;
  std::vector<double> scores;
  TurnbullFit fit;
};

// group: two distinct integer labels. Throws when there are not exactly two groups or the
// NPMLE fails.
inline IcTestResult ictest_two_sample(const std::vector<double>& L, const std::vector<double>& R,
                                      const std::vector<int>& group, IcScores scores,
                                      const TurnbullControl& ctl = TurnbullControl()) {
  if (group.size() != L.size()) throw std::invalid_argument("group must have the length of L");
  IcTestResult out;
  out.fit = turnbull_npmle(L, R, std::vector<double>(), ctl);
  out.scores = ic_scores_from_fit(out.fit, scores);
  const std::vector<double>& cc = out.scores;
  const std::size_t n = cc.size();
  // ug = unique(as.character(group)) in order of appearance.
  if (n == 0) throw std::invalid_argument("no observations");
  out.first_group = group[0];
  for (int g : group) if (g != out.first_group) { out.second_group = g; break; }
  if (out.second_group == out.first_group || std::find(group.begin(), group.end(), out.second_group) == group.end()) {
    throw std::invalid_argument("group variable same for every individual");
  }
  for (int g : group) {
    if (g != out.first_group && g != out.second_group) throw std::invalid_argument("group must have exactly two levels");
  }
  std::vector<double> x, y;
  for (std::size_t i = 0; i < n; ++i) (group[i] == out.first_group ? x : y).push_back(cc[i]);
  out.U[0] = r_sum(x);
  out.U[1] = r_sum(y);
  out.N[0] = (int)x.size();
  out.N[1] = (int)y.size();
  out.exact = (n <= 20);  // methodRuleIC1(Nbound = 20)
  bool all_zero = true;
  for (double v : cc) if (v != 0.0) { all_zero = false; break; }
  if (all_zero) {
    out.all_scores_zero = true;
    out.p_value = 1.0;
    return out;  // ictest() reports no estimate / statistic here
  }
  out.estimate = r_mean(x) - r_mean(y);
  if (out.exact) {
    out.p_value = detail::twosample_exact_network(x, y);
  } else {
    detail::twosample_pclt(x, y, out.statistic, out.p_value);
  }
  return out;
}

}  // namespace edi_turnbull

#endif  // EDI_SURVIVAL_TURNBULL_NPMLE_H
