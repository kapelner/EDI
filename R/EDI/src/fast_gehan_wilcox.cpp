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
#include "survival_gehan_aft.h"
#include <algorithm>
#include <cmath>
#include <vector>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

namespace {

ModelResult fast_gehan_wilcox_internal(const Eigen::Ref<const Eigen::VectorXd>& time,
                                const std::vector<int>& dead,
                                const std::vector<int>& w) {
  return edi_survival::rank_test<true>(time, dead, w);
}

} // namespace

// Portable (EDI_CORE_ONLY-safe) sibling of fast_gehan_wilcox_stats_cpp
// below: fast_gehan_wilcox_internal above is already fully portable (plain
// Eigen::VectorXd/std::vector<int>, returns the shared, already-portable
// ModelResult struct) but has internal linkage (anonymous namespace), so it
// can't be called from a separate Python binding translation unit directly.
// This wrapper -- external linkage, same TU, so it CAN see the anonymous-
// namespace function -- just re-exposes it under a stable name.
ModelResult fast_gehan_wilcox_result(const Eigen::Ref<const Eigen::VectorXd>& time,
                                      const std::vector<int>& dead,
                                      const std::vector<int>& w) {
  return fast_gehan_wilcox_internal(time, dead, w);
}

#ifndef EDI_CORE_ONLY
// [[Rcpp::export]]
List fast_gehan_wilcox_stats_cpp(const IntegerVector& w,
                            const NumericVector& y_r,
                            const IntegerVector& dead) {
  Eigen::Map<const Eigen::VectorXd> y(y_r.begin(), y_r.size());
  int n = y.size();
  std::vector<int> dead_std(n), w_std(n);
  for(int i=0; i<n; ++i) { dead_std[i] = dead[i]; w_std[i] = w[i]; }

  ModelResult res = fast_gehan_wilcox_internal(y, dead_std, w_std);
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
#endif // EDI_CORE_ONLY

#ifndef EDI_CORE_ONLY
//' @title Induced-Smoothed Gehan Rank Regression for the AFT Model (C++)
//' @description Solves the induced-smoothed Gehan estimating equations of the accelerated failure
//'   time model (Brown & Wang 2007; Jin, Lin, Wei & Ying 2003) by damped Newton on the convex
//'   smoothed Gehan loss, with case weights, cluster ids and fixed coordinates, and returns the
//'   closed-form sandwich variance (cluster-summed U-statistic influence contributions). The
//'   smoothing is \code{aftgee::aftsrr()}'s default (identity smoothing matrix, bandwidth
//'   \eqn{\|x_i - x_j\| / \sqrt{G}} with \eqn{G} the number of clusters). See
//'   \code{src/survival_gehan_aft.h}.
//' @param X Numeric matrix of predictors without an intercept column.
//' @param y Positive survival times.
//' @param dead Event indicators (1 event, 0 censored).
//' @param weights Optional nonnegative case weights.
//' @param cluster Optional integer cluster ids (each row its own cluster when \code{NULL}).
//' @param warm_start Optional starting coefficients (length \code{ncol(X)}).
//' @param fixed_idx Optional one-based indices of coefficients held fixed.
//' @param fixed_values Values of the fixed coefficients.
//' @param estimate_only If \code{TRUE}, skip the sandwich variance.
//' @param maxit Maximum Newton iterations.
//' @param tol Convergence tolerance on the Newton step (relative to \code{1 + max|b|}).
//' @param num_threads OpenMP threads (results do not depend on it).
//' @param second_order_meat If \code{TRUE}, also return the second-order multiplier term.
//' @return A list: \code{b}, \code{converged}, \code{num_iter}, \code{hit_iteration_cap},
//'   \code{gradient_norm}, \code{objective}, \code{score}, \code{information} (the Jacobian of the
//'   estimating function), \code{min_eigenvalue_information}, \code{n_clusters}, \code{n_events},
//'   \code{message}; unless \code{estimate_only}: \code{meat}, \code{cluster_scores} and
//'   \code{vcov} (\code{NULL} when fixed coordinates are given or the Jacobian is singular).
//' @keywords internal
// [[Rcpp::export]]
List fast_gehan_aft_regression_cpp(const NumericMatrix& X,
                                   const NumericVector& y,
                                   const NumericVector& dead,
                                   Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue,
                                   Rcpp::Nullable<Rcpp::IntegerVector> cluster = R_NilValue,
                                   Rcpp::Nullable<Rcpp::NumericVector> warm_start = R_NilValue,
                                   Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
                                   Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
                                   bool estimate_only = false,
                                   int maxit = 100,
                                   double tol = 1e-10,
                                   int num_threads = 1,
                                   bool second_order_meat = false) {
  const int n = X.nrow();
  const int p = X.ncol();
  if (y.size() != n || dead.size() != n) stop("y and dead must have one entry per row of X");
  Eigen::Map<const Eigen::MatrixXd> Xm(X.begin(), n, p);
  Eigen::VectorXd log_y(n), delta(n), wt = Eigen::VectorXd::Ones(n);
  for (int i = 0; i < n; ++i) {
    if (!(y[i] > 0.0) || !std::isfinite(y[i])) stop("y must be positive and finite");
    log_y[i] = std::log(y[i]);
    delta[i] = dead[i];
  }
  if (weights.isNotNull()) {
    NumericVector w(weights.get());
    if (w.size() != n) stop("weights must have one entry per row of X");
    for (int i = 0; i < n; ++i) wt[i] = w[i];
  }
  std::vector<int> cl;
  if (cluster.isNotNull()) {
    IntegerVector c(cluster.get());
    if (c.size() != n) stop("cluster must have one entry per row of X");
    // Map arbitrary integer ids to 0-based indices in order of first appearance.
    std::vector<int> ids(c.begin(), c.end());
    std::vector<int> sorted = ids;
    std::sort(sorted.begin(), sorted.end());
    sorted.erase(std::unique(sorted.begin(), sorted.end()), sorted.end());
    cl.resize(n);
    for (int i = 0; i < n; ++i) {
      if (ids[i] == NA_INTEGER) stop("cluster must not contain NA");
      cl[i] = static_cast<int>(std::lower_bound(sorted.begin(), sorted.end(), ids[i]) - sorted.begin());
    }
  }
  Eigen::VectorXd start;
  if (warm_start.isNotNull()) {
    NumericVector s(warm_start.get());
    if (s.size() != p) stop("warm_start must have length ncol(X)");
    start = Eigen::Map<const Eigen::VectorXd>(s.begin(), p);
  }
  FixedParamSpec spec;
  try {
    spec = make_fixed_param_spec(p, nullable_to_optional<Eigen::VectorXi>(fixed_idx),
                                 nullable_to_optional<Eigen::VectorXd>(fixed_values));
  } catch (const std::invalid_argument& e) {
    stop(e.what());
  }
  edi_survival::GehanAFTFit fit;
  try {
    fit = edi_survival::gehan_aft_fit(Xm, log_y, delta, wt, cl, start, spec, maxit, tol,
                                      !estimate_only, second_order_meat, std::max(1, num_threads));
  } catch (const std::invalid_argument& e) {
    stop(e.what());
  }
  List out = List::create(
    Named("b") = fit.b,
    Named("converged") = fit.converged,
    Named("num_iter") = fit.num_iter,
    Named("hit_iteration_cap") = fit.hit_iteration_cap,
    Named("gradient_norm") = fit.gradient_norm,
    Named("objective") = fit.objective,
    Named("score") = fit.score,
    Named("information") = fit.information,
    Named("min_eigenvalue_information") = fit.min_eigenvalue_information,
    Named("n_clusters") = fit.n_clusters,
    Named("n_events") = fit.n_events,
    Named("message") = fit.message);
  if (!estimate_only && fit.meat.size() > 0) {
    out["meat"] = fit.meat;
    out["cluster_scores"] = fit.cluster_scores;
    if (fit.vcov_ok) out["vcov"] = fit.vcov; else out["vcov"] = R_NilValue;
    if (second_order_meat) out["meat_second_order"] = fit.meat_second_order;
  }
  return out;
}
#endif // EDI_CORE_ONLY
