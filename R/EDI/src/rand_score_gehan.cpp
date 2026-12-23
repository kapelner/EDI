#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include "survival_gehan_aft.h"
#include <algorithm>
#include <cmath>
#include <limits>
#include <optional>
#include <stdexcept>
#include <vector>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

// v1.1.0-TODO-342: the score randomization statistic T(w) = sum_i w_i r_i of the induced-smoothed Gehan rank
// regression (InferenceSurvivalKKRankRegrOneLik), from one null fit without the treatment column.
//
// The treatment component of the class's estimating function (survival_gehan_aft.h) at (beta_T, beta) = (0, b) is
//
//   U_T(w) = sum_i sum_{j != i} d_i (w_i - w_j) Phi((e_j - e_i) / r_ij),   e = log y - X b.
//
// Bandwidth: r_ij is ||(w_i - w_j, x_i - x_j)|| / sqrt(G), which contains w. But only pairs in opposite arms have
// w_i != w_j, and for them (w_i - w_j)^2 = 1 whatever the allocation. So with r_ij = sqrt(1 + ||x_i - x_j||^2) / sqrt(G)
// for every pair, U_T(w) = sum_i w_i u_i exactly, with the w-free
//
//   u_i = sum_{j != i} [d_i Phi_ij - d_j Phi_ji] = sum_{j != i} [(d_i + d_j) Phi_ij - d_j].
//
// sum_i u_i = 0, so T needs no centring when the arm sizes vary over the draws. Pairs with identical covariates
// count (their bandwidth is 1 / sqrt(G)), as they do in the class's own fit, and tied residuals get Phi = 1/2, its
// handling of ties. As G -> infinity Phi tends to the indicator (1/2 at a tie) and u_i to the ordinary Gehan scores.
//
// Sign: U is the gradient of a convex loss, positive at 0 when the estimate is negative. r_i = -u_i, so a large T
// means longer times under treatment, the sign of the class's log time ratio (one-sided tests rely on it).
//
// The nuisance coefficients b solve the class's equation without the treatment column (gehan_aft_fit() on the
// covariates only, bandwidth ||x_i - x_j|| / sqrt(G)), so b does not depend on w. The covariates are on the class's
// own scale: the bandwidth, hence the fit, is not invariant to rescaling them.

namespace edi_rand_score_gehan {

inline Eigen::VectorXd treatment_scores(const Eigen::MatrixXd& X, const Eigen::VectorXd& e,
                                        const Eigen::VectorXd& d, double sqrt_g) {
    const int n = static_cast<int>(e.size());
    const int p = static_cast<int>(X.cols());
    const Eigen::MatrixXd Xt = X.transpose();  // one unit per column, contiguous
    Eigen::VectorXd u = Eigen::VectorXd::Zero(n);
    for (int i = 0; i < n; ++i) {
        for (int j = i + 1; j < n; ++j) {
            const double ev = d[i] + d[j];
            if (ev == 0.0) continue;  // two censored units: no contribution
            double r2 = 1.0;  // (w_i - w_j)^2 of an opposite-arm pair
            for (int k = 0; k < p; ++k) {
                const double g = Xt(k, i) - Xt(k, j);
                r2 += g * g;
            }
            const double z = (e[j] - e[i]) * sqrt_g / std::sqrt(r2);
            const double Phi = 0.5 * std::erfc(-z * 0.70710678118654752440);
            const double h = ev * Phi - d[j];  // antisymmetric in (i, j)
            u[i] += h;
            u[j] -= h;
        }
    }
    return u;
}

}  // namespace edi_rand_score_gehan

// X: the null covariates (no treatment, no intercept; zero columns allowed); log_y: log times; dead: 0/1; cluster:
// 0-based cluster ids, empty = every unit its own. Returns unit_scores (r_i), beta (the null coefficients),
// n_clusters, n_events, converged, accepted, iterations, max_abs_null_score, n_zeroed.
edi::ResultMap gehan_null_unit_scores_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                               const Eigen::Ref<const Eigen::VectorXd>& log_y,
                                               const Eigen::Ref<const Eigen::VectorXd>& dead,
                                               const std::vector<int>& cluster,
                                               int maxit, double tol, double zero_tol, int num_threads) {
    const int n = static_cast<int>(log_y.size());
    const int p = static_cast<int>(X.cols());
    if (X.rows() != n || dead.size() != n || (!cluster.empty() && static_cast<int>(cluster.size()) != n))
        throw std::invalid_argument("gehan null scores: X, y, dead and cluster must have the same number of units");
    if (!log_y.allFinite() || !X.allFinite())
        throw std::invalid_argument("gehan null scores: log times and covariates must be finite");
    int n_events = 0;
    for (int i = 0; i < n; ++i) {
        if (!(dead[i] == 0.0 || dead[i] == 1.0)) throw std::invalid_argument("gehan null scores: dead must be 0/1");
        n_events += dead[i] == 1.0;
    }
    int G = n;
    if (!cluster.empty()) {
        std::vector<int> ids = cluster;
        std::sort(ids.begin(), ids.end());
        if (ids.front() < 0) throw std::invalid_argument("gehan null scores: cluster ids must be nonnegative");
        G = static_cast<int>(std::unique(ids.begin(), ids.end()) - ids.begin());
    }
    const Eigen::MatrixXd Xd = X;
    const Eigen::VectorXd ly = log_y, d = dead;
    Eigen::VectorXd b(p);
    bool converged = true, accepted = n_events > 0;
    int iterations = 0;
    double gmax = 0.0;
    if (p > 0 && accepted) {
        const Eigen::VectorXd wt = Eigen::VectorXd::Ones(n);
        const FixedParamSpec spec = make_fixed_param_spec(p, std::nullopt, std::nullopt);
        // Cold start (least squares), so the scores depend on the data only, not on the object's earlier fits.
        const edi_survival::GehanAFTFit fit = edi_survival::gehan_aft_fit(
            Xd, ly, d, wt, cluster, Eigen::VectorXd(), spec, maxit, tol, false, false, std::max(1, num_threads));
        b = fit.b;
        converged = fit.converged;
        iterations = fit.num_iter;
        gmax = fit.score.size() ? fit.score.cwiseAbs().maxCoeff() : std::numeric_limits<double>::quiet_NaN();
        // the class's own acceptance rule for a fit (edi_gehan_aft_fit())
        accepted = converged && b.allFinite() && std::isfinite(fit.min_eigenvalue_information) &&
            fit.min_eigenvalue_information > 0.0;
    } else {
        b.setZero();
    }
    Eigen::VectorXd r = Eigen::VectorXd::Constant(n, std::numeric_limits<double>::quiet_NaN());
    int n_zeroed = 0;
    if (accepted) {
        const Eigen::VectorXd e = p > 0 ? Eigen::VectorXd(ly - Xd * b) : ly;
        r = -edi_rand_score_gehan::treatment_scores(Xd, e, d, std::sqrt(static_cast<double>(G)));
        for (int i = 0; i < n; ++i) {
            if (r[i] != 0.0 && std::abs(r[i]) < zero_tol) ++n_zeroed;
            if (std::abs(r[i]) < zero_tol) r[i] = 0.0;
        }
    }
    return edi::ResultMap()
        .set("unit_scores", r)
        .set("beta", b)
        .set("n_clusters", G)
        .set("n_events", n_events)
        .set("converged", converged)
        .set("accepted", accepted && r.allFinite())
        .set("iterations", iterations)
        .set("max_abs_null_score", gmax)
        .set("n_zeroed", n_zeroed);
}

#ifndef EDI_CORE_ONLY
// v1.1.0-TODO-342: thin wrapper of gehan_null_unit_scores_internal(). cluster: any integer ids (NULL: every unit its
// own cluster). Zero times must already have been moved off 0.
// [[Rcpp::export]]
List gehan_null_unit_scores_cpp(const Rcpp::NumericVector& y, const Rcpp::NumericVector& dead, const Rcpp::NumericMatrix& X,
                                Rcpp::Nullable<Rcpp::IntegerVector> cluster = R_NilValue,
                                int maxit = 100, double tol = 1e-10, double zero_tol = 1e-6, int num_threads = 1) {
    const int n = y.size();
    if (X.nrow() != n || dead.size() != n) Rcpp::stop("gehan_null_unit_scores_cpp: y, dead and X must have the same number of units");
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), n, X.ncol());
    Eigen::Map<const Eigen::VectorXd> map_d(dead.begin(), n);
    Eigen::VectorXd log_y(n);
    for (int i = 0; i < n; ++i) {
        if (!(y[i] > 0.0) || !std::isfinite(y[i])) Rcpp::stop("gehan_null_unit_scores_cpp: y must be positive and finite");
        log_y[i] = std::log(y[i]);
    }
    std::vector<int> cl;
    if (cluster.isNotNull()) {
        Rcpp::IntegerVector c(cluster.get());
        if (c.size() != n) Rcpp::stop("gehan_null_unit_scores_cpp: cluster must have one id per unit");
        std::vector<int> sorted(c.begin(), c.end());
        std::sort(sorted.begin(), sorted.end());
        sorted.erase(std::unique(sorted.begin(), sorted.end()), sorted.end());
        cl.resize(n);
        for (int i = 0; i < n; ++i) {
            if (c[i] == NA_INTEGER) Rcpp::stop("gehan_null_unit_scores_cpp: cluster must not contain NA");
            cl[i] = static_cast<int>(std::lower_bound(sorted.begin(), sorted.end(), c[i]) - sorted.begin());
        }
    }
    edi::ResultMap res;
    try {
        res = gehan_null_unit_scores_internal(map_X, log_y, map_d, cl, maxit, tol, zero_tol, num_threads);
    } catch (const std::invalid_argument& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}
#endif // EDI_CORE_ONLY
