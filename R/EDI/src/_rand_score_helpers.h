#ifndef EDI_RAND_SCORE_HELPERS_H
#define EDI_RAND_SCORE_HELPERS_H

// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-3): small R-free helpers shared by the
// continuous classes' null-fit per-unit score cores (fast_ols.cpp, fast_robust_regression.cpp,
// rand_score_continuous.cpp). Header-only, inline, in their own namespace so a unity group that merges those
// files sees one definition.

#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#else
#include "_helper_functions.h"
#endif
#include <algorithm>
#include <cmath>
#include <limits>
#include <stdexcept>
#include <vector>

namespace edi_rand_score {

// The columns of X kept by a rank-revealing (column-pivoted Householder) QR of the column-normalized copy:
// the first rank(X) pivots, returned in their original order. All-zero columns are never kept.
inline std::vector<int> independent_columns(const Eigen::Ref<const Eigen::MatrixXd>& X, double tol = 1e-9) {
    std::vector<int> keep;
    const int p = static_cast<int>(X.cols());
    if (p == 0 || X.rows() == 0) return keep;
    Eigen::MatrixXd Xs = X;
    std::vector<int> nonzero;
    for (int j = 0; j < p; ++j) {
        const double nrm = Xs.col(j).norm();
        if (nrm > 0.0 && std::isfinite(nrm)) {
            Xs.col(j) /= nrm;
            nonzero.push_back(j);
        }
    }
    if (nonzero.empty()) return keep;
    Eigen::MatrixXd Xn(Xs.rows(), static_cast<int>(nonzero.size()));
    for (int k = 0; k < static_cast<int>(nonzero.size()); ++k) Xn.col(k) = Xs.col(nonzero[k]);
    Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr(Xn);
    qr.setThreshold(tol);
    const int rank = static_cast<int>(qr.rank());
    for (int k = 0; k < rank; ++k) keep.push_back(nonzero[qr.colsPermutation().indices()[k]]);
    std::sort(keep.begin(), keep.end());
    return keep;
}

inline Eigen::MatrixXd select_columns(const Eigen::Ref<const Eigen::MatrixXd>& X, const std::vector<int>& keep) {
    Eigen::MatrixXd out(X.rows(), static_cast<int>(keep.size()));
    for (int k = 0; k < static_cast<int>(keep.size()); ++k) out.col(k) = X.col(keep[k]);
    return out;
}

// Least-squares residuals of y on the column space of X (rank-deficient X allowed: the projection is onto the
// span of its independent columns). With no columns the residuals are y itself.
inline Eigen::VectorXd projection_residuals(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                            const Eigen::Ref<const Eigen::VectorXd>& y,
                                            int* rank_out = nullptr) {
    const std::vector<int> keep = independent_columns(X);
    if (rank_out) *rank_out = static_cast<int>(keep.size());
    if (keep.empty()) return Eigen::VectorXd(y);
    const Eigen::MatrixXd Xk = select_columns(X, keep);
    Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr(Xk);
    const Eigen::VectorXd b = qr.solve(y);
    return y - Xk * b;
}

// Median absolute value / 0.6745 (MASS::rlm's MAD scale, as fast_robust_regression_internal computes it).
inline double mad_scale(const Eigen::Ref<const Eigen::VectorXd>& r) {
    const int n = static_cast<int>(r.size());
    if (n == 0) return std::numeric_limits<double>::quiet_NaN();
    std::vector<double> a(n);
    for (int i = 0; i < n; ++i) a[i] = std::abs(r[i]);
    std::sort(a.begin(), a.end());
    const double med = (n % 2 == 0) ? (a[n / 2 - 1] + a[n / 2]) / 2.0 : a[n / 2];
    return med / 0.6745;
}

// Huber psi (method "M", tuning c) and Tukey bisquare psi (method "MM", tuning c) of a standardized residual u.
inline double huber_psi(double u, double c) { return std::max(-c, std::min(c, u)); }
inline double bisquare_psi(double u, double c) {
    if (std::abs(u) > c) return 0.0;
    const double t = 1.0 - (u / c) * (u / c);
    return u * t * t;
}

} // namespace edi_rand_score

#endif // EDI_RAND_SCORE_HELPERS_H
