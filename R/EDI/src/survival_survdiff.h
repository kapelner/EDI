#ifndef EDI_SURVIVAL_SURVDIFF_H
#define EDI_SURVIVAL_SURVDIFF_H

// Portable (EDI_CORE_ONLY-safe) two-arm weighted log-rank family test
// G(rho): at each distinct event time t the arms' observed and expected event
// counts are weighted by S(t-)^rho, S the pooled Kaplan-Meier curve just before
// t (rho = 0: the Mantel (1966) log-rank test; rho = 1: the Peto-Peto /
// Prentice generalized Wilcoxon test as Harrington and Fleming (1982) write
// it). Variance: the hypergeometric (Mantel-Haenszel) variance with ties,
// sum_t S(t-)^(2 rho) d (N - d) / (N - 1) * n_0 n_1 / N^2.
//   Mantel, N. (1966). Evaluation of survival data and two new rank order
//     statistics arising in its consideration. Cancer Chemother. Rep. 50, 163-170.
//   Harrington, D. P. and Fleming, T. R. (1982). A class of rank test procedures
//     for censored survival data. Biometrika 69, 553-566.
// Output follows survival::survdiff()'s two-group conventions (verified by the
// golden tests in test-native-survdiff-log-rank-g-rho-golden.R): obs/exp per
// arm (index 0 = w = 0, 1 = w = 1), df = (number of arms with exp > 0) - 1,
// chisq = 0 when df < 1, else (O_1 - E_1)^2 / V. Where survdiff() stops (both
// arms have exp > 0 but V = 0, e.g. every subject at risk dies at one time)
// `singular` is set and chisq / pvalue are NaN. survdiff() also first merges
// times equal to ~1e-8 relative (timefix); this kernel ties exact equality only.

#include <algorithm>
#include <cmath>
#include <limits>
#include <numeric>
#include <vector>

namespace edi_survival {

struct SurvdiffTwoGroup {
  double obs[2] = {0.0, 0.0};
  double exp[2] = {0.0, 0.0};
  double var = 0.0;     // V[1,1] = V[0,0] = -V[0,1]
  double chisq = 0.0;
  int df = -1;
  double pvalue = std::numeric_limits<double>::quiet_NaN();
  bool singular = false;
  int n[2] = {0, 0};
};

// y must be non-NaN; w in {0, 1}; dead in {0, 1}.
inline SurvdiffTwoGroup survdiff_two_group(const double* y, const int* dead, const int* w,
                                           int n, double rho) {
  SurvdiffTwoGroup r;
  if (n <= 0) return r;
  std::vector<int> ord(n);
  std::iota(ord.begin(), ord.end(), 0);
  std::sort(ord.begin(), ord.end(), [y](int a, int b) { return y[a] < y[b]; });
  int risk[2] = {0, 0};
  for (int i = 0; i < n; ++i) { const int g = (w[i] == 1); ++risk[g]; ++r.n[g]; }
  double km = 1.0;
  int i = 0;
  while (i < n) {
    const double t = y[ord[i]];
    int d[2] = {0, 0}, leave[2] = {0, 0};
    int j = i;
    while (j < n && y[ord[j]] == t) {
      const int g = (w[ord[j]] == 1);
      if (dead[ord[j]] == 1) ++d[g];
      ++leave[g];
      ++j;
    }
    const int dt = d[0] + d[1];
    const int nt = risk[0] + risk[1];
    if (dt > 0) {
      const double wt = (rho == 0.0) ? 1.0 : std::pow(km, rho);
      const double D = dt, N = nt;
      for (int g = 0; g < 2; ++g) {
        r.obs[g] += wt * d[g];
        r.exp[g] += wt * D * risk[g] / N;
      }
      if (nt > 1) {
        r.var += wt * wt * D * (N - D) / (N * N * (N - 1.0)) * risk[0] * risk[1];
      }
      km *= (N - D) / N;
    }
    risk[0] -= leave[0];
    risk[1] -= leave[1];
    i = j;
  }
  r.df = (r.exp[0] > 0.0 ? 1 : 0) + (r.exp[1] > 0.0 ? 1 : 0) - 1;
  if (r.df < 1) {
    r.chisq = 0.0;
    r.pvalue = (r.df == 0) ? 1.0 : std::numeric_limits<double>::quiet_NaN();
    return r;
  }
  if (!(r.var > 0.0)) {
    r.singular = true;
    r.chisq = std::numeric_limits<double>::quiet_NaN();
    return r;
  }
  const double oe = r.obs[1] - r.exp[1];
  r.chisq = oe / r.var * oe;
  // Upper chi-square(1) tail: P(Z^2 > x) = erfc(sqrt(x / 2)).
  r.pvalue = std::erfc(std::sqrt(r.chisq / 2.0));
  return r;
}

} // namespace edi_survival

#endif
