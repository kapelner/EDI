// [[Rcpp::depends(RcppEigen)]]
// C++ replay of the KK21 / KK21stepwise sequential assignment rule for randomization draws
// (condition_on_ws_for_rand_tests = FALSE; v1.0.7-TODO-226). Line for line the R replay in
// DesignSeqOneByOneKK21's replay_sequential_draws_r(), which stays as the reference
// implementation: same branches, same kernels, same R RNG calls in the same order, so the two
// give identical draws for the same seeds.
//
// Everything that depends only on the covariates and on which responses exist at position t
// (the branch, the scaled matrices, KK14's inverse covariance and F cutoff) is computed once per
// position in R (DesignSeqOneByOneKK21's replay_step_plan()) by the design's own code. This file
// runs only what depends on the draw: the null responses picked by the replay's own
// assignments, the weight kernel, the reservoir distances, the bootstrapped matching threshold
// and the Bernoulli draws.
//
// The threshold is the type-7 quantile of the num_boot bootstrapped distances, as
// stats::quantile() computes it, but found by Hoare's (1961) FIND (quickselect) in expected
// O(B) time, with no sort and no round trip to R.
#include <RcppEigen.h>
#include "RNG.h"
#include "design_objective_tolerance.h"
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <limits>
#include <string>
#include <utility>
#include <vector>

using namespace Rcpp;

// Defined in other files (kk21_weights.cpp, kk21_stepwise_survival.cpp, compute_*.cpp,
// sample_bootstrap_distr_weighted_distances.cpp). Declared without default arguments: in a unity
// build this file can share a translation unit with a definition that has defaults.
NumericVector kk21_continuous_weights_cpp(const NumericMatrix& X, const NumericVector& y);
NumericVector kk21_logistic_weights_cpp(const NumericMatrix& X, const NumericVector& y, const int maxit, const double tol);
NumericVector kk21_beta_weights_cpp(const NumericMatrix& X, const NumericVector& y);
NumericVector kk21_negbin_weights_cpp(const NumericMatrix& X, const NumericVector& y);
NumericVector kk21_survival_weights_cpp(const NumericMatrix& X, const NumericVector& y, const NumericVector& delta);
NumericVector kk21_ordinal_weights_cpp(const NumericMatrix& X, const NumericVector& y);
NumericVector kk21_stepwise_continuous_weights_cpp(const NumericMatrix& X, const NumericVector& y, const NumericVector& w);
NumericVector kk21_stepwise_logistic_weights_cpp(const NumericMatrix& X, const NumericVector& y, const NumericVector& w);
NumericVector kk21_stepwise_beta_weights_cpp(const NumericMatrix& X, const NumericVector& y, const NumericVector& w);
NumericVector kk21_stepwise_negbin_weights_cpp(const NumericMatrix& X, const NumericVector& y, const NumericVector& w);
NumericVector kk21_stepwise_ordinal_weights_cpp(const NumericMatrix& X, const NumericVector& y, const NumericVector& w);
NumericVector kk21_stepwise_survival_weights_cpp(const NumericMatrix& X, const NumericVector& y, const NumericVector& delta, const NumericVector& w);
Eigen::VectorXd compute_proportional_mahal_distances_cpp(const Eigen::Map<Eigen::VectorXd>& xt_prev,
	const Eigen::Map<Eigen::MatrixXd>& X_prev, const Eigen::Map<Eigen::VectorXi>& reservoir_indices,
	const Eigen::Map<Eigen::MatrixXd>& S_xs_inv);
NumericVector compute_weighted_sqd_distances_cpp(NumericVector x_new, NumericMatrix X_all_scaled_col_subset,
	IntegerVector reservoir_indices, NumericVector covariate_weights);
Eigen::VectorXd compute_bootstrapped_weighted_sqd_distances_internal(
	const Eigen::Ref<const Eigen::MatrixXd>& X_all_scaled_col_subset,
	const Eigen::Ref<const Eigen::VectorXd>& covariate_weights, int t, int B, std::uint32_t seed);

namespace {

// Hoare's FIND (Comm. ACM 4(7), 1961, Algorithm 65), in Wirth's formulation: rearranges a so
// that a[k] is the (k + 1)-th smallest value, every a[0..k-1] <= a[k] and every a[k+1..] >= a[k].
// Each pass partitions the current range around its middle element and keeps only the side
// holding position k, so the expected work is about 2-3.4 n comparisons. The pivot is
// deterministic (no RNG is consumed, so R's random stream is untouched).
double kk21r_hoare_find(std::vector<double>& a, int k) {
	int l = 0;
	int r = static_cast<int>(a.size()) - 1;
	while (l < r) {
		const double pivot = a[l + (r - l) / 2];
		int i = l;
		int j = r;
		while (i <= j) {
			while (a[i] < pivot) ++i;
			while (pivot < a[j]) --j;
			if (i <= j) {
				std::swap(a[i], a[j]);
				++i;
				--j;
			}
		}
		// Now a[l..j] <= pivot <= a[i..r], and a[j+1..i-1] == pivot.
		if (k <= j) {
			r = j;
		} else if (k >= i) {
			l = i;
		} else {
			break;
		}
	}
	return a[k];
}

// stats::quantile(x, prob) with the default type 7, computed by selection instead of sorting:
// index = 1 + (n - 1) * prob, lo = floor(index), hi = ceiling(index), q = x_(lo), and
// q = (1 - h) * q + h * x_(hi) with h = index - lo when index > lo and x_(hi) != q -- the same
// expression R evaluates, so the result is bit-identical. One FIND for x_(hi) (0-based hi - 1);
// x_(lo) is then the largest value left of it.
double kk21r_quantile_type7(std::vector<double>& x, double prob) {
	const int n = static_cast<int>(x.size());
	for (int i = 0; i < n; ++i) {
		if (std::isnan(x[i])) stop("missing values and NaN's not allowed if 'na.rm' is FALSE");
	}
	if (n == 0) return NA_REAL;
	volatile double scaled = std::max(n - 1, 0) * prob;
	const double index = 1.0 + scaled;
	const double lo = std::floor(index);
	const double hi = std::ceil(index);
	const int hi0 = static_cast<int>(hi) - 1;
	const double x_hi = kk21r_hoare_find(x, hi0);
	double x_lo = x_hi;
	if (hi > lo) {
		x_lo = x[0];
		for (int i = 1; i < hi0; ++i) if (x[i] > x_lo) x_lo = x[i];
	}
	double q = x_lo;
	if (index > lo && x_hi != q) {
		// volatile forces each product to be rounded on its own, as R does; a compiler
		// could otherwise fuse a * b + c into one multiply-add and change the last bit.
		const double h = index - lo;
		volatile double a = (1.0 - h) * q;
		volatile double b = h * x_hi;
		q = a + b;
	}
	return q;
}

// kk21_speedup_proportion_logit() (design_seq_one_by_one_KK21.R) followed by EDI's logit().
NumericVector kk21r_proportion_logit(const NumericVector& ys) {
	const int len = ys.size();
	int n = 0;
	bool has_boundary = false;
	for (int i = 0; i < len; ++i) {
		if (!ISNAN(ys[i])) {
			++n;
			if (ys[i] == 0.0 || ys[i] == 1.0) has_boundary = true;
		}
	}
	NumericVector out(len);
	const double eps = std::numeric_limits<double>::epsilon();
	for (int i = 0; i < len; ++i) {
		double p = ys[i];
		if (n > 0 && has_boundary) {
			volatile double scaled = p * (n - 1);
			p = (scaled + 0.5) / n;
		}
		p = std::max(eps, std::min(1.0 - eps, p));
		out[i] = std::log(p / (1.0 - p));
	}
	return out;
}

struct Kk21rStep {
	int branch = 0; // 0 = randomize into the reservoir, 1 = KK14 matching, 2 = KK21 weighted matching
	// branch 1
	Eigen::MatrixXd X_prev;
	Eigen::VectorXd xt_prev;
	Eigen::MatrixXd S_inv;
	double T_cutoff_sq = 0.0;
	// branch 2
	NumericMatrix Xw;                // X_all_with_y_scaled
	std::vector<int> rows;           // 0-based subjects behind Xw's rows
	std::vector<int> common_idx;     // 0-based positions in the weight vector of the matched features
	Eigen::MatrixXd X_sub;           // X_all_scaled[, common]
	NumericMatrix X_sub_r;           // the same, as the R matrix the distance kernel takes
	std::vector<double> x_new;       // xt_all_scaled[common]
};

Eigen::MatrixXd kk21r_as_eigen(SEXP x) {
	NumericMatrix m(x);
	Eigen::MatrixXd out(m.nrow(), m.ncol());
	for (int j = 0; j < m.ncol(); ++j)
		for (int i = 0; i < m.nrow(); ++i) out(i, j) = m(i, j);
	return out;
}

} // namespace

// plan: list from replay_step_plan(), one entry per position t = 1..n_completed.
// y_state / yL_state: the completed design's y and y_L (only positions 1..n_completed are read).
// y_control / y_treated: each subject's response under the null being tested if assigned control
//   / treatment (both equal to y_state for the observed responses); a missing y_state stays
//   missing.
// Returns list(w_mat, m_mat), n_completed x length(draw_seeds); draw j runs under
// set.seed(draw_seeds[j]).
// [[Rcpp::export]]
List kk21_replay_draws_cpp(const List& plan, const IntegerVector& draw_seeds,
		const NumericVector& y_state, const NumericVector& yL_state,
		const NumericVector& y_control, const NumericVector& y_treated,
		int n_completed, double prob_T, double lambda, int num_boot, bool stepwise,
		std::string response_type, bool count_use_speedup, bool proportion_use_speedup,
		bool survival_use_speedup_for_no_censoring, bool ordinal_use_speedup) {
	if (plan.size() != n_completed) stop("kk21_replay_draws_cpp: plan must have one entry per subject.");
	std::vector<Kk21rStep> steps(n_completed);
	for (int t = 0; t < n_completed; ++t) {
		List e = plan[t];
		Kk21rStep& s = steps[t];
		s.branch = as<int>(e["branch"]);
		if (s.branch == 1) {
			s.X_prev = kk21r_as_eigen(e["X_prev"]);
			NumericVector xt = e["xt_prev"];
			s.xt_prev = Eigen::Map<Eigen::VectorXd>(xt.begin(), xt.size());
			s.S_inv = kk21r_as_eigen(e["S_inv"]);
			s.T_cutoff_sq = as<double>(e["T_cutoff_sq"]);
		} else if (s.branch == 2) {
			s.Xw = NumericMatrix(as<NumericMatrix>(e["Xw"]));
			IntegerVector rows = e["rows"];
			for (int k = 0; k < rows.size(); ++k) s.rows.push_back(rows[k] - 1);
			IntegerVector ci = e["common_idx"];
			for (int k = 0; k < ci.size(); ++k) s.common_idx.push_back(ci[k] - 1);
			s.X_sub = kk21r_as_eigen(e["X_sub"]);
			s.X_sub_r = NumericMatrix(as<NumericMatrix>(e["X_sub"]));
			NumericVector xn = e["x_new"];
			s.x_new.assign(xn.begin(), xn.end());
		}
	}

	const int r = draw_seeds.size();
	NumericMatrix w_mat(n_completed, r);
	IntegerMatrix m_mat(n_completed, r);
	Function set_seed("set.seed");
	std::vector<double> w(n_completed);
	std::vector<int> m(n_completed);
	std::vector<int> reservoir;
	std::vector<double> boot;
	reservoir.reserve(n_completed);

	for (int j = 0; j < r; ++j) {
		set_seed(draw_seeds[j]);
		std::fill(w.begin(), w.end(), NA_REAL);
		std::fill(m.begin(), m.end(), 0);
		int max_match_id = 0;
		for (int t = 1; t <= n_completed; ++t) {
			const Kk21rStep& s = steps[t - 1];
			const int it = t - 1;
			double wt = NA_REAL;
			bool randomize = (s.branch == 0);
			if (s.branch == 1) {
				// KK14 (design_seq_one_by_one_KK14.R assign_wt): Hotelling-type distance to every
				// reservoir subject, nearest one matched if below the F-based cutoff.
				reservoir.clear();
				for (int i = 0; i < it; ++i) if (m[i] == 0) reservoir.push_back(i + 1);
				if (reservoir.empty()) {
					randomize = true;
				} else {
					Eigen::VectorXd xt = s.xt_prev;
					Eigen::MatrixXd Xp = s.X_prev;
					Eigen::MatrixXd Si = s.S_inv;
					Eigen::VectorXi res = Eigen::Map<Eigen::VectorXi>(reservoir.data(), reservoir.size());
					Eigen::Map<Eigen::VectorXd> xt_m(xt.data(), xt.size());
					Eigen::Map<Eigen::MatrixXd> Xp_m(Xp.data(), Xp.rows(), Xp.cols());
					Eigen::Map<Eigen::VectorXi> res_m(res.data(), res.size());
					Eigen::Map<Eigen::MatrixXd> Si_m(Si.data(), Si.rows(), Si.cols());
					Eigen::VectorXd T_sq = compute_proportional_mahal_distances_cpp(xt_m, Xp_m, res_m, Si_m) / 2.0;
					int imin = 0;
					for (int k = 1; k < T_sq.size(); ++k) if (T_sq[k] < T_sq[imin]) imin = k;
					// v1.0.7-TODO-28: the same tie tolerance as KK14's assign_wt(), as a product so that
					// lambda = 1 (an infinite cutoff) still accepts every match.
					const double tmin = T_sq[imin];
					if (tmin < s.T_cutoff_sq * (1.0 - edi_search::objective_relative_tolerance)) {
						const double tmin_window = tmin + edi_search::objective_relative_tolerance * std::fabs(tmin);
						for (int k = 0; k < imin; ++k) {
							if (T_sq[k] <= tmin_window) {
								imin = k;
								break;
							}
						}
						const int partner = reservoir[imin] - 1;
						++max_match_id;
						m[partner] = max_match_id;
						m[it] = max_match_id;
						wt = 1.0 - w[partner];
					} else {
						randomize = true;
					}
				}
			} else if (s.branch == 2) {
				// KK21 (design_seq_one_by_one_KK21.R assign_wt): response-weighted distance to every
				// reservoir subject; nearest one matched if below the bootstrapped lambda-quantile.
				const int nr = static_cast<int>(s.rows.size());
				NumericVector ys(nr), deads(nr), ws(nr);
				bool all_dead = true;
				for (int k = 0; k < nr; ++k) {
					const int i = s.rows[k];
					const bool has_y = !ISNAN(y_state[i]);
					const double y_i = has_y ? (w[i] == 1.0 ? y_treated[i] : y_control[i]) : NA_REAL;
					ys[k] = has_y ? y_i : yL_state[i];
					deads[k] = has_y ? 1.0 : 0.0;
					if (!has_y) all_dead = false;
					ws[k] = w[i];
				}
				NumericVector raw;
				const NumericMatrix& xs = s.Xw;
				if (!stepwise) {
					if (response_type == "continuous") raw = kk21_continuous_weights_cpp(xs, ys);
					else if (response_type == "incidence") raw = kk21_logistic_weights_cpp(xs, ys, 100, 1e-8);
					else if (response_type == "count" && count_use_speedup) raw = kk21_continuous_weights_cpp(xs, NumericVector(log(ys + 1.0)));
					else if (response_type == "proportion" && proportion_use_speedup) raw = kk21_continuous_weights_cpp(xs, kk21r_proportion_logit(ys));
					else if (response_type == "survival") {
						if (survival_use_speedup_for_no_censoring && all_dead) raw = kk21_continuous_weights_cpp(xs, NumericVector(log(ys)));
						else raw = kk21_survival_weights_cpp(xs, ys, deads);
					}
					else if (response_type == "count") raw = kk21_negbin_weights_cpp(xs, ys);
					else if (response_type == "proportion") raw = kk21_beta_weights_cpp(xs, ys);
					else if (response_type == "ordinal" && ordinal_use_speedup) raw = kk21_continuous_weights_cpp(xs, ys);
					else if (response_type == "ordinal") raw = kk21_ordinal_weights_cpp(xs, ys);
					else stop("kk21_replay_draws_cpp: unsupported response type " + response_type);
				} else {
					if (response_type == "continuous") raw = kk21_stepwise_continuous_weights_cpp(xs, ys, ws);
					else if (response_type == "incidence") raw = kk21_stepwise_logistic_weights_cpp(xs, ys, ws);
					else if (response_type == "count" && count_use_speedup) raw = kk21_stepwise_continuous_weights_cpp(xs, NumericVector(log(ys + 1.0)), ws);
					else if (response_type == "proportion" && proportion_use_speedup) raw = kk21_stepwise_continuous_weights_cpp(xs, kk21r_proportion_logit(ys), ws);
					else if (response_type == "survival") {
						if (survival_use_speedup_for_no_censoring && all_dead) raw = kk21_stepwise_continuous_weights_cpp(xs, NumericVector(log(ys)), ws);
						else raw = kk21_stepwise_survival_weights_cpp(xs, ys, deads, ws);
					}
					else if (response_type == "count") raw = kk21_stepwise_negbin_weights_cpp(xs, ys, ws);
					else if (response_type == "proportion") raw = kk21_stepwise_beta_weights_cpp(xs, ys, ws);
					else if (response_type == "ordinal" && ordinal_use_speedup) raw = kk21_stepwise_continuous_weights_cpp(xs, ys, ws);
					else if (response_type == "ordinal") raw = kk21_stepwise_ordinal_weights_cpp(xs, ys, ws);
					else stop("kk21_replay_draws_cpp: unsupported response type " + response_type);
					// na0(): a feature the stepwise search never reached keeps weight 0.
					raw = clone(raw);
					for (int k = 0; k < raw.size(); ++k) if (ISNAN(raw[k])) raw[k] = 0.0;
				}
				// Normalize; with no usable signal fall back to equal weights (v1.0.6-TODO-74).
				// sum() accumulates in long double (R's rsum), so the normalized weights match R's.
				long double sum_acc = 0.0L;
				for (int k = 0; k < raw.size(); ++k) sum_acc += raw[k];
				const double sum_raw = static_cast<double>(sum_acc);
				std::vector<double> cw(raw.size());
				if (!std::isfinite(sum_raw) || sum_raw <= 0.0) {
					for (size_t k = 0; k < cw.size(); ++k) cw[k] = 1.0 / static_cast<double>(cw.size()); // rep(1, k) / k
				} else {
					for (size_t k = 0; k < cw.size(); ++k) cw[k] = raw[k] / sum_raw;
				}
				reservoir.clear();
				for (int i = 0; i < it; ++i) if (m[i] == 0) reservoir.push_back(i);
				if (reservoir.empty() || s.common_idx.empty()) {
					randomize = true;
				} else {
					const int d = static_cast<int>(s.common_idx.size());
					Eigen::VectorXd w_sub(d);
					for (int c = 0; c < d; ++c) w_sub[c] = cw[s.common_idx[c]];
					// The package's own distance kernel, so the distances (and any compiler fusing in it)
					// are exactly the ones the R rule computes.
					NumericVector x_new_r(s.x_new.begin(), s.x_new.end());
					NumericVector w_sub_r(w_sub.data(), w_sub.data() + d);
					IntegerVector res_r(reservoir.size());
					for (size_t k = 0; k < reservoir.size(); ++k) res_r[k] = reservoir[k] + 1;
					NumericVector dist = compute_weighted_sqd_distances_cpp(x_new_r, s.X_sub_r, res_r, w_sub_r);
					// v1.0.7-TODO-28: as assign_wt(), distances within EDI_TIE_REL_TOL (relative) of the
					// minimum are tied and the first reservoir subject wins; the cutoff test below treats a
					// minimum within the same tolerance of the cutoff as equal to it (no match).
					R_xlen_t imin = 0;
					for (R_xlen_t k = 1; k < dist.size(); ++k) if (dist[k] < dist[imin]) imin = k;
					const double dmin = dist[imin];
					// compute_bootstrapped_weighted_sqd_distances_cpp: one unif_rand() seeds the draws.
					const std::uint32_t seed = edi_rng::seed_from_unif01(R::unif_rand());
					Eigen::VectorXd b = compute_bootstrapped_weighted_sqd_distances_internal(s.X_sub, w_sub, t, num_boot, seed);
					boot.assign(b.data(), b.data() + b.size());
					const double cutoff = kk21r_quantile_type7(boot, lambda);
					if (dmin < cutoff - edi_search::objective_relative_tolerance * std::fabs(cutoff)) {
						const double dmin_window = dmin + edi_search::objective_relative_tolerance * std::fabs(dmin);
						for (R_xlen_t k = 0; k < imin; ++k) {
							if (dist[k] <= dmin_window) {
								imin = k;
								break;
							}
						}
						const int partner = reservoir[imin];
						++max_match_id;
						m[partner] = max_match_id;
						m[it] = max_match_id;
						wt = 1.0 - w[partner];
					} else {
						randomize = true;
					}
				}
			}
			if (randomize) {
				m[it] = 0;
				wt = R::rbinom(1.0, prob_T);
			}
			w[it] = wt;
		}
		for (int i = 0; i < n_completed; ++i) {
			w_mat(i, j) = w[i];
			m_mat(i, j) = m[i];
		}
	}
	return List::create(Named("w_mat") = w_mat, Named("m_mat") = m_mat);
}
