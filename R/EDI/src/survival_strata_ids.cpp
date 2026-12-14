// [[Rcpp::depends(RcppEigen)]]
#include <RcppEigen.h>
#include "icenreg_ic_sp.h"
#include <algorithm>
#include <map>
#include <vector>
#ifdef _OPENMP
#include <omp.h>
#endif

using namespace Rcpp;

namespace {

struct CandidateColumn {
  int index;
  int num_levels;
};

inline bool candidate_less(const CandidateColumn& a, const CandidateColumn& b) {
  if (a.num_levels < b.num_levels) return true;
  if (a.num_levels > b.num_levels) return false;
  return a.index < b.index;
}

}

//' Compute automatic survival strata IDs from low-cardinality covariates
//'
//' Selects numeric covariate columns with a small number of observed levels and
//' combines them into one stratum identifier per subject (row of \code{X}): each
//' distinct combination of the selected columns' values is one stratum. This is used to
//' support automatic stratified Cox models when the design object stores observed
//' covariates but no explicit stratum variable.
//'
//' A column is a candidate only if all its values are finite, it has at least 2 and at
//' most \code{max_unique_per_col} distinct values, and every value occurs at least
//' \code{min_count_per_level} times. Candidates are ordered by number of levels
//' (fewest first, ties broken by column position) and the first
//' \code{max_strata_cols} are kept.
//'
//' @param X Numeric covariate matrix.
//' @param max_unique_per_col Maximum number of unique values allowed for a column
//'   to be considered a stratification candidate.
//' @param max_strata_cols Maximum number of candidate columns to combine.
//' @param min_count_per_level Minimum frequency required for every level in a
//'   candidate column.
//' @return A list with \code{strata_id} (integer vector of length \code{nrow(X)}, ids
//'   numbered \code{1, 2, ...} in order of first appearance; all \code{1} when no column
//'   qualifies), \code{selected_cols} (1-based integer indices of the selected columns,
//'   empty if none), and \code{num_strata} (number of distinct strata; 1 if none selected).
//' @keywords internal
// [[Rcpp::export]]
List compute_survival_strata_ids_cpp( const Eigen::Map<Eigen::MatrixXd>& X,
		int max_unique_per_col = 4,
		int max_strata_cols = 4,
		int min_count_per_level = 2) {

  
  const int n = X.rows();
  const int p = X.cols();
  IntegerVector default_ids(n, 1);

  if (n == 0 || p == 0 || max_unique_per_col < 2 || max_strata_cols < 1) {
    return List::create(
      _["strata_id"] = default_ids,
      _["selected_cols"] = IntegerVector(0),
      _["num_strata"] = 1
    );
  }

  std::vector< std::map<double, int> > level_maps(static_cast<std::size_t>(p));
  std::vector<CandidateColumn> candidates;
  candidates.reserve(static_cast<std::size_t>(p));

  for (int j = 0; j < p; ++j) {
    std::map<double, int> counts;
    bool ok = true;
    for (int i = 0; i < n; ++i) {
      const double xij = X(i, j);
      if (!R_finite(xij)) {
        ok = false;
        break;
      }
      counts[xij] += 1;
      if (static_cast<int>(counts.size()) > max_unique_per_col) {
        ok = false;
        break;
      }
    }
    if (!ok) continue;
    if (static_cast<int>(counts.size()) < 2) continue;

    for (std::map<double, int>::const_iterator it = counts.begin(); it != counts.end(); ++it) {
      if (it->second < min_count_per_level) {
        ok = false;
        break;
      }
    }
    if (!ok) continue;

    level_maps[static_cast<std::size_t>(j)] = counts;
    candidates.push_back(CandidateColumn{j, static_cast<int>(counts.size())});
  }

  if (candidates.empty()) {
    return List::create(
      _["strata_id"] = default_ids,
      _["selected_cols"] = IntegerVector(0),
      _["num_strata"] = 1
    );
  }

  std::sort(candidates.begin(), candidates.end(), candidate_less);
  if (static_cast<int>(candidates.size()) > max_strata_cols) {
    candidates.resize(static_cast<std::size_t>(max_strata_cols));
  }

  IntegerVector selected_cols(static_cast<int>(candidates.size()));
  std::vector< std::map<double, int> > selected_level_codes(candidates.size());
  std::vector<int> multipliers(candidates.size(), 1);

  for (std::size_t k = 0; k < candidates.size(); ++k) {
    const int j = candidates[k].index;
    selected_cols[static_cast<int>(k)] = j + 1;

    int code = 1;
    for (std::map<double, int>::const_iterator it = level_maps[static_cast<std::size_t>(j)].begin();
         it != level_maps[static_cast<std::size_t>(j)].end(); ++it) {
      selected_level_codes[k][it->first] = code;
      ++code;
    }
    if (k > 0) {
      multipliers[k] = multipliers[k - 1] * (candidates[k - 1].num_levels + 1);
    }
  }

  IntegerVector raw_ids(n);
  std::map<int, int> id_lookup;
  int next_id = 1;
  for (int i = 0; i < n; ++i) {
    int combined = 0;
    for (std::size_t k = 0; k < candidates.size(); ++k) {
      const double xij = X(i, candidates[k].index);
      const int code = selected_level_codes[k][xij];
      combined += code * multipliers[k];
    }
    std::map<int, int>::iterator it = id_lookup.find(combined);
    if (it == id_lookup.end()) {
      id_lookup[combined] = next_id;
      raw_ids[i] = next_id;
      ++next_id;
    } else {
      raw_ids[i] = it->second;
    }
  }

  return List::create(
    _["strata_id"] = raw_ids,
    _["selected_cols"] = selected_cols,
    _["num_strata"] = next_id - 1
  );
}

// Semiparametric interval-censored Cox (proportional-hazards) fit with a
// bootstrap covariance: the algorithm of icenReg::ic_sp(model = "ph"), ported
// into icenreg_ic_sp.h (v1.2.0-TODO-282; icenReg (C) Clifford Anderson-Bergman,
// LGPL >= 2 < 3, distributed here under GPL-3 per LGPL-2.1 sec. 3).
// bs_counts: n x B bootstrap multiplicities drawn in R (R-compatible mode), or
// a 0-column matrix to draw n_boot replicates natively from base_seed.
// num_threads < 1 means the OpenMP default; it never changes the result.
// [[Rcpp::export]]
Rcpp::List icsp_ph_fit_cpp(Rcpp::NumericVector y_L, Rcpp::NumericVector y_R, Rcpp::NumericMatrix X,
                           Rcpp::IntegerMatrix bs_counts, int n_boot, double base_seed, int num_threads) {
  const int n = y_L.size();
  if (y_R.size() != n || X.nrow() != n) Rcpp::stop("icsp_ph_fit_cpp: y_L, y_R and X must have the same number of rows.");
  if (!(base_seed >= 0) || !std::isfinite(base_seed)) Rcpp::stop("icsp_ph_fit_cpp: base_seed must be a finite non-negative number.");
  std::vector<double> yl(y_L.begin(), y_L.end()), yr(y_R.begin(), y_R.end());
  Eigen::MatrixXd x = Rcpp::as<Eigen::MatrixXd>(X);
  Eigen::MatrixXi counts = Rcpp::as<Eigen::MatrixXi>(bs_counts);
#ifdef _OPENMP
  if (num_threads < 1) num_threads = omp_get_max_threads();
#endif
  if (num_threads < 1) num_threads = 1;
  edi_icenreg::IcspPhResult r = edi_icenreg::icsp_ph(yl, yr, x, counts, n_boot,
      static_cast<std::uint64_t>(base_seed), num_threads);
  const int k = static_cast<int>(r.fit.mi_l.size());
  Rcpp::NumericMatrix tb(2, k);
  for (int j = 0; j < k; j++) { tb(0, j) = r.fit.mi_l[j]; tb(1, j) = r.fit.mi_r[j]; }
  Rcpp::NumericMatrix bs(r.bs_coef.rows(), r.bs_coef.cols());
  for (int i = 0; i < bs.nrow(); i++) for (int j = 0; j < bs.ncol(); j++) bs(i, j) = r.bs_coef(i, j);
  Rcpp::RObject var = R_NilValue;
  if (r.vcov.size() > 0) var = Rcpp::wrap(r.vcov);
  return Rcpp::List::create(
    _["status"] = r.fit.status,
    _["coefficients"] = Rcpp::wrap(r.fit.coefficients),
    _["llk"] = r.fit.llk,
    _["iterations"] = r.fit.iterations,
    _["score"] = Rcpp::wrap(r.fit.score),
    _["p_hat"] = Rcpp::wrap(r.fit.p_hat),
    _["T_bull_Intervals"] = tb,
    _["bs_coef"] = bs,
    _["var"] = var,
    _["bs_dropped"] = r.bs_dropped
  );
}
