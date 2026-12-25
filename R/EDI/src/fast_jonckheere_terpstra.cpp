#include "_helper_functions.h"
#include "result_map_rcpp.h"
// [[Rcpp::depends(RcppEigen)]]
#include <RcppEigen.h>
#include <algorithm>
#include <cstdint>
#include <cmath>
#include <limits>
#include <unordered_map>
#include <vector>

using namespace Rcpp;

namespace {

struct LogChooseTable {
  std::vector<int> offsets;
  std::vector<double> values;
};

constexpr std::uint64_t kMaxJTExactLeaves = 1000000ULL;

// The statistics that occur, with their probabilities, in the order the enumeration first meets them (v1.0.7-TODO-292).
// At most kMaxJTExactLeaves of them, whatever the arm sizes, and local to one call. It replaces a table over every
// value up to 2 * n_treat * n_control, 18 GiB for arms of 32,767, that stayed allocated for the session.
struct JTDistribution {
  std::unordered_map<std::int64_t, std::size_t> index;
  std::vector<std::int64_t> stats;
  std::vector<double> probs;
  void add(std::int64_t stat2, double prob) {
    const auto at = index.emplace(stat2, stats.size());
    if (at.second) {
      stats.push_back(stat2);
      probs.push_back(prob);
    } else {
      probs[at.first->second] += prob;
    }
  }
};

bool jt_exact_leaf_count_exceeds_limit(const std::vector<int>& total_counts,
                                       int n_treat,
                                       std::uint64_t limit) {
  std::vector<std::uint64_t> ways(static_cast<std::size_t>(n_treat + 1), 0ULL);
  ways[0] = 1ULL;
  std::vector<std::uint64_t> cumulative(static_cast<std::size_t>(n_treat + 2), 0ULL);
  for (int nk : total_counts) {
    // next[t] = min(limit + 1, ways[t - nk] + ... + ways[t]). Every ways[] is at most limit + 1, so the running sums
    // stay far below 2^64.
    for (int t = 0; t <= n_treat; ++t)
      cumulative[static_cast<std::size_t>(t + 1)] = cumulative[static_cast<std::size_t>(t)] + ways[static_cast<std::size_t>(t)];
    std::vector<std::uint64_t> next(static_cast<std::size_t>(n_treat + 1), 0ULL);
    for (int t = 0; t <= n_treat; ++t)
      next[static_cast<std::size_t>(t)] = std::min<std::uint64_t>(limit + 1ULL,
        cumulative[static_cast<std::size_t>(t + 1)] - cumulative[static_cast<std::size_t>(std::max(0, t - nk))]);
    ways.swap(next);
  }
  return ways[static_cast<std::size_t>(n_treat)] > limit;
}

std::vector<double> build_log_factorials(int n) {
  std::vector<double> log_factorial(static_cast<std::size_t>(n + 1), 0.0);
  for (int i = 2; i <= n; ++i) {
    log_factorial[static_cast<std::size_t>(i)] =
      log_factorial[static_cast<std::size_t>(i - 1)] + std::log(static_cast<double>(i));
  }
  return log_factorial;
}

inline double log_choose_from_factorials(const std::vector<double>& log_factorial,
                                         int n,
                                         int k) {
  if (k < 0 || k > n) return R_NegInf;
  return log_factorial[static_cast<std::size_t>(n)] -
    log_factorial[static_cast<std::size_t>(k)] -
    log_factorial[static_cast<std::size_t>(n - k)];
}

LogChooseTable build_log_choose_table(const std::vector<int>& total_counts,
                                      const std::vector<double>& log_factorial) {
  const int K = static_cast<int>(total_counts.size());
  LogChooseTable table;
  table.offsets.resize(static_cast<std::size_t>(K + 1), 0);
  int total_size = 0;
  for (int k = 0; k < K; ++k) {
    table.offsets[static_cast<std::size_t>(k)] = total_size;
    total_size += total_counts[static_cast<std::size_t>(k)] + 1;
  }
  table.offsets[static_cast<std::size_t>(K)] = total_size;
  table.values.resize(static_cast<std::size_t>(total_size));

  for (int k = 0; k < K; ++k) {
    const int nk = total_counts[static_cast<std::size_t>(k)];
    const int offset = table.offsets[static_cast<std::size_t>(k)];
    for (int tk = 0; tk <= nk; ++tk) {
      table.values[static_cast<std::size_t>(offset + tk)] =
        log_choose_from_factorials(log_factorial, nk, tk);
    }
  }
  return table;
}

inline double log_choose_from_table(const LogChooseTable& table, int k, int t) {
  return table.values[static_cast<std::size_t>(table.offsets[static_cast<std::size_t>(k)] + t)];
}

std::int64_t compute_jt_statistic2_from_counts(const std::vector<int>& treat_counts,
                                      const std::vector<int>& total_counts) {
  const int K = static_cast<int>(total_counts.size());
  int treated_seen = 0;
  int total_seen = 0;
  std::int64_t stat2 = 0;

  for (int k = 0; k < K; ++k) {
    const int tk = treat_counts[static_cast<std::size_t>(k)];
    const int nk = total_counts[static_cast<std::size_t>(k)];
    const int lower_controls = total_seen - treated_seen;
    stat2 += static_cast<std::int64_t>(tk) * (2 * static_cast<std::int64_t>(lower_controls) + (nk - tk));
    treated_seen += tk;
    total_seen += nk;
  }
  return stat2;
}

void recurse_jt_distribution(int idx,
                             int remaining_treated,
                             const std::vector<int>& total_counts,
                             const LogChooseTable& log_choose_table,
                             int treated_seen,
                             int total_seen,
                             std::int64_t stat2_so_far,
                             double log_weight,
                             JTDistribution& distribution,
                             double log_norm,
                             std::uint64_t& leaf_count) {
  const int K = static_cast<int>(total_counts.size());
  const int nk = total_counts[static_cast<std::size_t>(idx)];
  const int lower_controls = total_seen - treated_seen;

  if (idx == K - 1) {
    if (remaining_treated < 0 || remaining_treated > nk) return;
    ++leaf_count;
    if ((leaf_count & 4095ULL) == 0ULL) Rcpp::checkUserInterrupt();
    const std::int64_t stat2 = stat2_so_far +
      static_cast<std::int64_t>(remaining_treated) * (2 * static_cast<std::int64_t>(lower_controls) + (nk - remaining_treated));
    const double lw = log_weight + log_choose_from_table(log_choose_table, idx, remaining_treated) - log_norm;
    distribution.add(stat2, std::exp(lw));
    return;
  }

  const int max_take = std::min(nk, remaining_treated);
  for (int tk = 0; tk <= max_take; ++tk) {
    const std::int64_t stat2_next = stat2_so_far +
      static_cast<std::int64_t>(tk) * (2 * static_cast<std::int64_t>(lower_controls) + (nk - tk));
    recurse_jt_distribution(
      idx + 1,
      remaining_treated - tk,
      total_counts,
      log_choose_table,
      treated_seen + tk,
      total_seen + nk,
      stat2_next,
      log_weight + log_choose_from_table(log_choose_table, idx, tk),
      distribution,
      log_norm,
      leaf_count
    );
  }
}

// An R integer when it fits, else a double (exact up to 2^53).
void set_stat2(edi::ResultMap& out, std::int64_t stat2) {
  if (stat2 <= std::numeric_limits<int>::max()) out.set("stat2", static_cast<int>(stat2));
  else out.set("stat2", static_cast<double>(stat2));
}

}  // namespace

// [[Rcpp::export]]
List exact_jonckheere_terpstra_pval_cpp(SEXP y,
                                        SEXP w) {
  IntegerVector y_r(y);
  IntegerVector w_r(w);
  Eigen::Map<const Eigen::VectorXi> y_vec(y_r.begin(), y_r.size());
  Eigen::Map<const Eigen::VectorXi> w_vec(w_r.begin(), w_r.size());
  const int n = y_vec.size();
  if (w_vec.size() != n) stop("dimension mismatch in exact_jonckheere_terpstra_pval_cpp");
  if (n == 0) stop("empty input in exact_jonckheere_terpstra_pval_cpp");

  const int* y_ptr = y_vec.data();
  const int* w_ptr = w_vec.data();

  int n_treat = 0;
  int n_control = 0;
  for (int i = 0; i < n; ++i) {
    if (y_ptr[i] == NA_INTEGER || w_ptr[i] == NA_INTEGER) {
      stop("missing values are not allowed in exact_jonckheere_terpstra_pval_cpp");
    }
    if (w_ptr[i] == 1) {
      ++n_treat;
    } else if (w_ptr[i] == 0) {
      ++n_control;
    } else {
      stop("treatment assignments must be 0/1 in exact_jonckheere_terpstra_pval_cpp");
    }
  }

  if (n_treat == 0 || n_control == 0) {
    stop("both treatment arms must be present in exact_jonckheere_terpstra_pval_cpp");
  }

  std::vector<int> levels(n);
  for(int i=0; i<n; ++i) levels[i] = y_ptr[i];
  std::sort(levels.begin(), levels.end());
  levels.erase(std::unique(levels.begin(), levels.end()), levels.end());
  const int K = static_cast<int>(levels.size());

  std::vector<int> total_counts(static_cast<std::size_t>(K), 0);
  std::vector<int> treat_counts_obs(static_cast<std::size_t>(K), 0);

  for (int i = 0; i < n; ++i) {
    const int yi = y_ptr[i];
    const int k = static_cast<int>(std::lower_bound(levels.begin(), levels.end(), yi) - levels.begin());
    ++total_counts[static_cast<std::size_t>(k)];
    if (w_ptr[i] == 1) ++treat_counts_obs[static_cast<std::size_t>(k)];
  }

  if (jt_exact_leaf_count_exceeds_limit(total_counts, n_treat, kMaxJTExactLeaves)) {
    stop("exact_jonckheere_terpstra_pval_cpp: exact enumeration exceeds the 1,000,000-allocation limit; use asymptotic inference");
  }

  if (K == 1) {
    // Fully tied: one allocation of counts, with probability 1, so every tail is exactly 1 (what the enumeration
    // below gives), whatever the arm sizes. The statistic n_treat * n_control is an integer unless it exceeds int.
    edi::ResultMap tied;
    set_stat2(tied, static_cast<std::int64_t>(n_treat) * n_control);
    return edi::to_rcpp_list(tied
      .set("n_treat", n_treat)
      .set("n_control", n_control)
      .set("superiority", 0.5)
      .set("p_lower", 1.0)
      .set("p_upper", 1.0)
      .set("p_exact", 1.0));
  }

  const std::int64_t stat2_obs = compute_jt_statistic2_from_counts(treat_counts_obs, total_counts);
  const std::vector<double> log_factorial = build_log_factorials(n);
  const double log_norm = log_choose_from_factorials(log_factorial, n, n_treat);
  const LogChooseTable log_choose_table = build_log_choose_table(total_counts, log_factorial);
  JTDistribution distribution;
  std::uint64_t leaf_count = 0ULL;
  recurse_jt_distribution(0, n_treat, total_counts, log_choose_table, 0, 0, 0, 0.0, distribution, log_norm, leaf_count);

  double p_lower = 0.0;
  double p_upper = 0.0;
  for (std::size_t i = 0; i < distribution.stats.size(); ++i) {
    const std::int64_t stat2 = distribution.stats[i];
    const double prob = distribution.probs[i];
    if (stat2 <= stat2_obs) p_lower += prob;
    if (stat2 >= stat2_obs) p_upper += prob;
  }

  const double p_exact = std::min(1.0, 2.0 * std::min(p_lower, p_upper));
  const double superiority = static_cast<double>(stat2_obs) / (2.0 * n_treat * n_control);

  edi::ResultMap out;
  set_stat2(out, stat2_obs);
  return edi::to_rcpp_list(out
    .set("n_treat", n_treat)
    .set("n_control", n_control)
    .set("superiority", superiority)
    .set("p_lower", p_lower)
    .set("p_upper", p_upper)
    .set("p_exact", p_exact));
}

// BRT variant of the two-group superiority statistic P(Y_T > Y_C) + 0.5 P(Y_T = Y_C) - 0.5
// (the Jonckheere-Terpstra effect estimate). Each replicate b resamples rows i_mat(., b)
// and pairs them with the fresh assignment w_mat(., b); no sharp-null shift is supported
// (ordinal responses; the R hook declines delta != 0).
// [[Rcpp::export]]
NumericVector compute_jt_rand_bootstrap_parallel_cpp(
    const NumericVector& y0,
    const IntegerMatrix& i_mat,
    const IntegerMatrix& w_mat,
    int num_cores) {

  const int n = i_mat.nrow();
  const int nsim = i_mat.ncol();
  std::vector<double> results_vec(nsim, NA_REAL);
  const double* y0_ptr = y0.begin();
  const int* i_ptr = i_mat.begin();
  const int* w_ptr = w_mat.begin();
  double* res_ptr = results_vec.data();
  const bool use_parallel = should_parallelize_replicates(nsim, n, num_cores);

#pragma omp parallel if(use_parallel) num_threads(EDI_KERNEL_NUM_THREADS(num_cores))
  {
    std::vector<double> y_t, y_c;

#pragma omp for schedule(static)
    for (int b = 0; b < nsim; ++b) {
      const int* i_col = i_ptr + (size_t)b * n;
      const int* w_col = w_ptr + (size_t)b * n;
      y_t.clear(); y_c.clear();
      for (int i = 0; i < n; ++i) {
        const double yv = y0_ptr[i_col[i] - 1]; // i_mat is 1-based
        if (!std::isfinite(yv)) continue;
        if (w_col[i] == 1) y_t.push_back(yv); else y_c.push_back(yv);
      }
      if (y_t.empty() || y_c.empty()) continue;
      std::sort(y_c.begin(), y_c.end());
      double num = 0.0;
      for (double yt : y_t) {
        const std::size_t less = std::lower_bound(y_c.begin(), y_c.end(), yt) - y_c.begin();
        const std::size_t leq = std::upper_bound(y_c.begin(), y_c.end(), yt) - y_c.begin();
        num += static_cast<double>(less) + 0.5 * static_cast<double>(leq - less);
      }
      res_ptr[b] = num / (static_cast<double>(y_t.size()) * static_cast<double>(y_c.size())) - 0.5;
    }
  }

  return wrap(results_vec);
}
