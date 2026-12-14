#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#include "na_real_core.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include "survival_rank_test.h"
#include "survival_survdiff.h"
#include "survival_turnbull_npmle.h"
#include <algorithm>
#include <cmath>
#include <vector>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

namespace {

ModelResult fast_logrank_internal(const Eigen::Ref<const Eigen::VectorXd>& time,
                                const std::vector<int>& dead,
                                const std::vector<int>& w) {
  return edi_survival::rank_test<false>(time, dead, w);
}

} // namespace

// Portable (EDI_CORE_ONLY-safe) sibling of fast_logrank_stats_cpp below:
// fast_logrank_internal above is already fully portable (plain
// Eigen::VectorXd/std::vector<int>, returns the shared, already-portable
// ModelResult struct) but has internal linkage (anonymous namespace), so it
// can't be called from a separate Python binding translation unit directly.
// This wrapper -- external linkage, same TU, so it CAN see the anonymous-
// namespace function -- just re-exposes it under a stable name.
ModelResult fast_logrank_result(const Eigen::Ref<const Eigen::VectorXd>& time,
                                 const std::vector<int>& dead,
                                 const std::vector<int>& w) {
  return fast_logrank_internal(time, dead, w);
}

#ifndef EDI_CORE_ONLY
// [[Rcpp::export]]
List fast_logrank_stats_cpp(const IntegerVector& w,
                            const NumericVector& y_r,
                            const IntegerVector& dead) {
  Eigen::Map<const Eigen::VectorXd> y(y_r.begin(), y_r.size());
  int n = y.size();
  std::vector<int> dead_std(n), w_std(n);
  for(int i=0; i<n; ++i) { dead_std[i] = dead[i]; w_std[i] = w[i]; }

  ModelResult res = fast_logrank_internal(y, dead_std, w_std);
  int n_treat = 0;
  for(int val : w_std) if (val == 1) n_treat++;

  return edi::to_rcpp_list(edi::ResultMap()
    .set("score", res.dispersion)
    .set("var_score", (res.sigma2_hat > 0.0) ? res.sigma2_hat : NA_REAL)
    .set("beta_hat", res.b[0])
    .set("se_beta_hat", res.ssq_b_2)
    .set("n_treat", n_treat)
    .set("n_control", n - n_treat));
}

// BRT variant of the log-rank martingale-residual mean difference: each replicate b
// resamples rows i_mat(., b) of the sharp-null survival times y0 (and censoring
// indicators dead) and pairs them with the fresh assignment w_mat(., b); the sharp-null
// shift is multiplicative on the treated times (delta on the log scale).
// [[Rcpp::export]]
NumericVector compute_logrank_rand_bootstrap_parallel_cpp(
    const NumericVector& y0,
    const IntegerVector& dead,
    const IntegerMatrix& i_mat,
    const IntegerMatrix& w_mat,
    double delta,
    Rcpp::Nullable<Rcpp::NumericMatrix> noise_mat,
    int num_cores) {

  const int n = i_mat.nrow();
  const int nsim = i_mat.ncol();
  std::vector<double> results_vec(nsim, NA_REAL);
  const double* y0_ptr = y0.begin();
  const int* dead_ptr = dead.begin();
  const int* i_ptr = i_mat.begin();
  const int* w_ptr = w_mat.begin();
  double* res_ptr = results_vec.data();
  const double mult = std::exp(delta);
  const bool use_parallel = should_parallelize_replicates(nsim, n, num_cores);

  // An empty (0-length) matrix, e.g. matrix(0, 0, 0), is Nullable::isNotNull() == TRUE
  // but has no data: treat it as absent so noise_ptr[b * n + i] is never read OOB.
  NumericMatrix noise_m;
  if (noise_mat.isNotNull()) noise_m = NumericMatrix(noise_mat);
  const bool has_noise = noise_m.size() > 0;
  const double* noise_ptr = has_noise ? noise_m.begin() : nullptr;

#pragma omp parallel if(use_parallel) num_threads(EDI_KERNEL_NUM_THREADS(num_cores))
  {
    Eigen::VectorXd time_b(n);
    std::vector<int> dead_b(n), w_b(n);

#pragma omp for schedule(static)
    for (int b = 0; b < nsim; ++b) {
      const int* i_col = i_ptr + (size_t)b * n;
      const int* w_col = w_ptr + (size_t)b * n;
      for (int i = 0; i < n; ++i) {
        const int row0 = i_col[i] - 1; // i_mat is 1-based
        const int is_t = (w_col[i] == 1);
        double yv = y0_ptr[row0];
        if (has_noise) yv += noise_ptr[(size_t)b * n + i];
        time_b[i] = (is_t && delta != 0.0) ? yv * mult : yv;
        dead_b[i] = dead_ptr[row0];
        w_b[i] = is_t;
      }
      ModelResult r = fast_logrank_internal(time_b, dead_b, w_b);
      res_ptr[b] = (r.b.size() > 0) ? r.b[0] : NA_REAL;
    }
  }

  return wrap(results_vec);
}
#endif // EDI_CORE_ONLY

#ifndef EDI_CORE_ONLY
//' Two-arm G(rho) weighted log-rank test with survdiff()'s outputs
//'
//' Native replacement for \code{survival::survdiff(Surv(y, dead) ~ w, rho = rho)} with
//' two arms (see survival_survdiff.h for the definitions and conventions).
//' @param y Numeric survival times (no NA).
//' @param dead Integer event indicators (1 = event, 0 = censored).
//' @param w Integer arm labels (0 = control, 1 = treatment).
//' @param rho Weight exponent: 0 = log-rank, 1 = Peto-Peto / Prentice (G(1)).
//' @return A list with \code{n}, \code{obs}, \code{exp} (arm order w = 0, w = 1), the
//'   2 x 2 \code{var}, \code{chisq}, \code{df}, \code{pvalue} and \code{singular}
//'   (TRUE where survdiff() stops on a zero variance; chisq and pvalue are NA then).
//' @keywords internal
// [[Rcpp::export]]
List survdiff_two_group_cpp(const NumericVector& y, const IntegerVector& dead,
                            const IntegerVector& w, double rho = 0.0) {
  const int n = y.size();
  if (dead.size() != n || w.size() != n) Rcpp::stop("survdiff_two_group_cpp: y, dead and w must have the same length.");
  for (int i = 0; i < n; ++i) {
    if (std::isnan(y[i])) Rcpp::stop("survdiff_two_group_cpp: y contains NA/NaN event times.");
    if (w[i] != 0 && w[i] != 1) Rcpp::stop("survdiff_two_group_cpp: w must be 0/1.");
  }
  if (!std::isfinite(rho) || rho < 0.0) Rcpp::stop("survdiff_two_group_cpp: rho must be finite and non-negative.");
  const edi_survival::SurvdiffTwoGroup r = edi_survival::survdiff_two_group(y.begin(), dead.begin(), w.begin(), n, rho);
  NumericMatrix V(2, 2);
  V(0, 0) = r.var; V(1, 1) = r.var; V(0, 1) = -r.var; V(1, 0) = -r.var;
  return List::create(
    _["n"] = IntegerVector::create(r.n[0], r.n[1]),
    _["obs"] = NumericVector::create(r.obs[0], r.obs[1]),
    _["exp"] = NumericVector::create(r.exp[0], r.exp[1]),
    _["var"] = V,
    _["chisq"] = std::isnan(r.chisq) ? NA_REAL : r.chisq,
    _["df"] = r.df,
    _["pvalue"] = std::isnan(r.pvalue) ? NA_REAL : r.pvalue,
    _["singular"] = r.singular);
}
#endif // EDI_CORE_ONLY

// Turnbull NPMLE and interval-censored two-sample score tests (survival_turnbull_npmle.h;
// v1.2.0-TODO-282, native replacements for interval::icfit() / interval::ictest()).
#ifndef EDI_CORE_ONLY
//' Turnbull NPMLE for interval-censored data (interval::icfit() defaults)
//'
//' @param L,R interval endpoints (R may be Inf; L == R is an exact time).
//' @param w optional case weights (length 0 = unweighted, exactly interval::icfit()).
//' @param epsilon,maxit interval_compat convergence tolerance (icfitControl() default) and the
//'   iteration cap of either engine.
//' @param engine "emicm" (default: EMICM to the true NPMLE) or "interval_compat" (interval::icfit()'s
//'   own EM, bit for bit; internal, for golden tests).
//' @param kkt_tol emicm stopping rule: relative Kuhn-Tucker gap.
//' @return list(intmap = 2 x k matrix, Lin, Rin, pf, numit, error, converge, message,
//'   anypzero, rows (1-based rows used), row_lo, row_hi (1-based kept-column range per used row)).
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List turnbull_npmle_cpp(const NumericVector& L, const NumericVector& R, const NumericVector& w,
                        double epsilon = 1e-6, int maxit = 10000, std::string engine = "emicm",
                        double kkt_tol = 1e-10) {
  edi_turnbull::TurnbullControl ctl;
  ctl.epsilon = epsilon;
  ctl.maxit = maxit;
  ctl.kkt_tol = kkt_tol;
  if (engine == "emicm") ctl.engine = edi_turnbull::TurnbullEngine::emicm;
  else if (engine == "interval_compat") ctl.engine = edi_turnbull::TurnbullEngine::interval_compat;
  else Rcpp::stop("turnbull_npmle_cpp: engine must be 'emicm' or 'interval_compat'.");
  edi_turnbull::TurnbullFit f;
  try {
    f = edi_turnbull::turnbull_npmle(std::vector<double>(L.begin(), L.end()), std::vector<double>(R.begin(), R.end()),
                                     std::vector<double>(w.begin(), w.end()), ctl);
  } catch (const std::exception& e) {
    Rcpp::stop(std::string("turnbull_npmle_cpp: ") + e.what());
  }
  const int k = (int)f.pf.size();
  NumericMatrix intmap(2, k);
  LogicalVector Lin(k), Rin(k);
  for (int j = 0; j < k; ++j) {
    intmap(0, j) = f.int_L[j];
    intmap(1, j) = f.int_R[j];
    Lin[j] = f.int_Lin[j] != 0;
    Rin[j] = f.int_Rin[j] != 0;
  }
  const int n = (int)f.rows.size();
  IntegerVector rows(n), lo(n), hi(n);
  for (int i = 0; i < n; ++i) { rows[i] = f.rows[i] + 1; lo[i] = f.row_lo[i] + 1; hi[i] = f.row_hi[i] + 1; }
  return List::create(
    _["intmap"] = intmap, _["Lin"] = Lin, _["Rin"] = Rin,
    _["pf"] = NumericVector(f.pf.begin(), f.pf.end()),
    _["numit"] = f.numit, _["error"] = f.error, _["converge"] = f.converge,
    _["message"] = f.message, _["anypzero"] = f.anypzero,
    _["rows"] = rows, _["row_lo"] = lo, _["row_hi"] = hi);
}

//' Two-sample interval-censored score test (interval::ictest(L, R, group, scores) defaults)
//'
//' @param group integer labels with exactly two distinct values.
//' @param scores "logrank1" (Sun's scores) or "wmw".
//' @param engine NPMLE engine under the pooled null, as in turnbull_npmle_cpp().
//' @return list(estimate, statistic, p.value, first_group, second_group, U, N, exact,
//'   all_scores_zero, scores). estimate / statistic are for the group that appears first,
//'   as ictest() reports them; statistic is NA on the exact (n <= 20) path and both are NA
//'   when every score is 0 (p.value 1).
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List ictest_two_sample_cpp(const NumericVector& L, const NumericVector& R, const IntegerVector& group,
                           const std::string& scores, std::string engine = "emicm") {
  edi_turnbull::TurnbullControl ctl;
  if (engine == "emicm") ctl.engine = edi_turnbull::TurnbullEngine::emicm;
  else if (engine == "interval_compat") ctl.engine = edi_turnbull::TurnbullEngine::interval_compat;
  else Rcpp::stop("ictest_two_sample_cpp: engine must be 'emicm' or 'interval_compat'.");
  edi_turnbull::IcScores sc;
  if (scores == "logrank1") sc = edi_turnbull::IcScores::logrank1;
  else if (scores == "wmw") sc = edi_turnbull::IcScores::wmw;
  else Rcpp::stop("ictest_two_sample_cpp: scores must be 'logrank1' or 'wmw'.");
  for (int i = 0; i < group.size(); ++i) {
    if (group[i] == NA_INTEGER) Rcpp::stop("ictest_two_sample_cpp: group contains NA.");
  }
  edi_turnbull::IcTestResult r;
  try {
    r = edi_turnbull::ictest_two_sample(std::vector<double>(L.begin(), L.end()), std::vector<double>(R.begin(), R.end()),
                                        std::vector<int>(group.begin(), group.end()), sc, ctl);
  } catch (const std::exception& e) {
    Rcpp::stop(std::string("ictest_two_sample_cpp: ") + e.what());
  }
  auto na_if_nan = [](double v) { return std::isnan(v) ? NA_REAL : v; };
  return List::create(
    _["estimate"] = na_if_nan(r.estimate), _["statistic"] = na_if_nan(r.statistic),
    _["p.value"] = na_if_nan(r.p_value),
    _["first_group"] = r.first_group, _["second_group"] = r.second_group,
    _["U"] = NumericVector::create(r.U[0], r.U[1]), _["N"] = IntegerVector::create(r.N[0], r.N[1]),
    _["exact"] = r.exact, _["all_scores_zero"] = r.all_scores_zero,
    _["scores"] = NumericVector(r.scores.begin(), r.scores.end()));
}
#endif // EDI_CORE_ONLY
