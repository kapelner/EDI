// [[Rcpp::depends(RcppEigen)]]
#include <RcppEigen.h>
#include <algorithm>
#include <cmath>
#include <limits>
#include <vector>
using namespace Rcpp;
using namespace Eigen;

// [[Rcpp::export]]
List qr_reduce_full_rank_cpp( const Eigen::Map<Eigen::MatrixXd>& X) {

	
	const int p = X.cols();
	const int n = X.rows();
	if (p == 0) {
		return List::create(
			Named("X_reduced") = X,
			Named("keep") = IntegerVector(0)
		);
	}

	ColPivHouseholderQR<MatrixXd> qr(X);
	const int rank = qr.rank();
	const auto& pivot = qr.colsPermutation().indices();
	std::vector<int> keep(rank);
	for (int i = 0; i < rank; ++i) {
		keep[i] = pivot(i);
	}
	std::sort(keep.begin(), keep.end());

	MatrixXd X_reduced(n, rank);
	IntegerVector keep_r(rank);
	for (int i = 0; i < rank; ++i) {
		X_reduced.col(i) = X.col(keep[i]);
		keep_r[i] = keep[i] + 1;
	}

	return List::create(
		Named("X_reduced") = X_reduced,
		Named("keep") = keep_r
	);
}

namespace {

// Incremental rank test for qr_reduce_preserve_cols_cpp (v1.0.7-TODO-251).
//
// The kernel used to decide each candidate column by building X_trial = [kept
// columns, candidate] and running a fresh ColPivHouseholderQR on it: keep the
// candidate iff ColPivHouseholderQR(X_trial).rank() > k, k = number kept so far.
// That is one full QR per candidate, O(n p^3) in all, and with every column
// passed as required (edi_reduce_preserve_cols()) it ran once per column.
//
// This basis keeps an orthonormal Q of the kept columns (classical Gram-Schmidt
// with one reorthogonalization pass, "twice is enough") and keeps a candidate x
// iff its residual r = x - Q Q'x satisfies
//     ||r|| > eps * max(n, k + 1) * max_norm,
// with max_norm the largest column norm among the kept columns and x (the
// maxPivot() Eigen's trial QR measured against). Total cost is about one QR,
// O(n p^2).
//
// The factor is max(n, k + 1), not Eigen's default threshold() = eps *
// min(n, k + 1): the roundoff left in the residual of an exactly dependent
// column grows with n (about eps * sqrt(n) * ||x||), so at n in the thousands
// the old rule kept, for example, the last of a set of dummies summing to the
// intercept. A kept roundoff direction then made every later independent column
// look dependent on the trial QR, and the old kernel dropped them all (6 of 119
// columns kept on a 4,000-row matrix). Residuals between the two thresholds are
// below 1e-12 relative, far under the tol = 1e-7 that edi_reduce_preserve_cols()
// uses to set the rank, so nothing it would keep is lost.
//
// With tol >= 0 (v1.0.7-TODO-253) the rule is instead the one R's qr(, tol) uses:
// keep x iff ||r|| > tol * ||x||, each column against its own norm, so the
// decision does not depend on the other columns' scale. tol is floored at
// eps * max(n, k + 1), below which the residual is only roundoff.
class IncrementalRankBasis {
public:
	IncrementalRankBasis(const Eigen::Map<Eigen::MatrixXd>& X, double tol)
		: X_(X), tol_(tol), n_(X.rows()), Q_(X.rows(), std::min<Eigen::Index>(X.rows(), X.cols())),
		  k_(0), max_norm_(0.0) {}

	const std::vector<int>& kept() const { return kept_; }

	// Returns true and adds col to the basis iff its residual clears the threshold.
	bool try_add(int col) {
		if (k_ >= n_ || k_ >= Q_.cols()) return false;
		Eigen::VectorXd r = X_.col(col);
		const double x_norm = r.norm();
		const double m = std::max(max_norm_, x_norm);
		if (k_ > 0) {
			const auto Qk = Q_.leftCols(k_);
			for (int pass = 0; pass < 2; ++pass) {
				const Eigen::VectorXd c = Qk.transpose() * r;
				r.noalias() -= Qk * c;
			}
		}
		const double r_norm = r.norm();
		const double eps = std::numeric_limits<double>::epsilon();
		const double eps_factor = eps * static_cast<double>(std::max<Eigen::Index>(n_, k_ + 1));
		const double threshold = tol_ >= 0.0 ? std::max(tol_, eps_factor) * x_norm : eps_factor * m;
		if (!(r_norm > threshold)) return false;
		Q_.col(k_) = r / r_norm;
		kept_.push_back(col);
		++k_;
		max_norm_ = m;
		return true;
	}

private:
	const Eigen::Map<Eigen::MatrixXd>& X_;
	const double tol_;
	const Eigen::Index n_;
	Eigen::MatrixXd Q_;
	Eigen::Index k_;
	double max_norm_;
	std::vector<int> kept_;
};

} // namespace

// tol: relative residual tolerance, as in R's qr(, tol); negative (the default)
// keeps the machine-precision rule. See IncrementalRankBasis.
// [[Rcpp::export]]
List qr_reduce_preserve_cols_cpp( const Eigen::Map<Eigen::MatrixXd>& X,
		IntegerVector required_cols, double tol = -1.0) {

	if (std::isnan(tol)) stop("tol must not be NaN");
	const int p = X.cols();
	const int n = X.rows();
	if (p == 0) {
		return List::create(
			Named("X_reduced") = X,
			Named("keep") = IntegerVector(0)
		);
	}

	std::vector<int> required;
	required.reserve(required_cols.size());
	for (int j : required_cols) {
		if (j < 1 || j > p) stop("required column index is out of bounds");
		const int col = j - 1;
		bool seen = false;
		for (int kept : required) {
			if (kept == col) {
				seen = true;
				break;
			}
		}
		if (!seen) required.push_back(col);
	}

	// Required columns in the given order: each is kept iff it adds rank to
	// the ones kept before it.
	IncrementalRankBasis basis(X, tol);
	for (int col : required) {
		basis.try_add(col);
	}
	const std::vector<int> keep_required = basis.kept();

	std::vector<char> is_kept(p, 0);
	for (int kept : keep_required) is_kept[kept] = 1;
	std::vector<int> remaining;
	remaining.reserve(p - keep_required.size());
	for (int j = 0; j < p; ++j) {
		if (!is_kept[j]) remaining.push_back(j);
	}

	if (!remaining.empty()) {
		MatrixXd X_remaining(n, remaining.size());
		for (size_t i = 0; i < remaining.size(); ++i) {
			X_remaining.col(i) = X.col(remaining[i]);
		}

		MatrixXd X_residual = X_remaining;
		if (!keep_required.empty()) {
			MatrixXd X_required(n, keep_required.size());
			for (size_t i = 0; i < keep_required.size(); ++i) {
				X_required.col(i) = X.col(keep_required[i]);
			}
			ColPivHouseholderQR<MatrixXd> qr_required(X_required);
			X_residual -= X_required * qr_required.solve(X_remaining);
		}

		// The pivoted QR of the residualised remaining columns gives the
		// candidate order; each candidate is then kept iff it adds rank.
		ColPivHouseholderQR<MatrixXd> qr_residual(X_residual);
		// With a tolerance every candidate is tried: qr_residual.rank() is relative to
		// the largest residual, so it would cut independent columns in small units.
		const int n_candidates = tol >= 0.0 ? static_cast<int>(remaining.size()) : static_cast<int>(qr_residual.rank());
		const auto& residual_pivot = qr_residual.colsPermutation().indices();
		for (int i = 0; i < n_candidates; ++i) {
			basis.try_add(remaining[residual_pivot(i)]);
		}
	}

	std::vector<int> keep = basis.kept();
	std::sort(keep.begin(), keep.end());
	int final_p = keep.size();
	MatrixXd X_reduced(n, final_p);
	IntegerVector keep_r(final_p);
	for (int i = 0; i < final_p; ++i) {
		X_reduced.col(i) = X.col(keep[i]);
		keep_r[i] = keep[i] + 1;
	}

	return List::create(
		Named("X_reduced") = X_reduced,
		Named("keep") = keep_r
	);
}
