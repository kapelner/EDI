#ifndef EDI_SURVIVAL_GEHAN_AFT_H
#define EDI_SURVIVAL_GEHAN_AFT_H

// Induced-smoothed Gehan rank regression for the accelerated failure time (AFT) model
// (Brown & Wang 2007; Jin, Lin, Wei & Ying 2003; Chiou, Kang & Yan 2014).
//
// Model: log T_i = x_i' beta + eps_i, right-censored (y_i, delta_i). With residuals
// e_i = log y_i - x_i' beta and case weights W_i, the smoothed Gehan estimating function is
//
//   U(beta) = sum_i sum_{j != i} delta_i W_i W_j (x_i - x_j) Phi((e_j - e_i) / r_ij),
//   r_ij    = ||x_i - x_j|| / sqrt(G),
//
// where G is the number of independent clusters (the number of subjects when every subject is
// its own cluster). This is aftgee::aftsrr()'s default "gehan" / "is" engine exactly: its
// gehan_s_est() uses Phi(sqrt(nc) (e_j - e_i) / ||(x_i - x_j)' chol(Sigma)||) with Sigma = I and
// nc = the number of clusters, and sums the same terms over unordered pairs. The estimate does not
// depend on an intercept (it cancels in x_i - x_j), so X carries no intercept column.
//
// U is the gradient of the convex smoothed Gehan loss
//
//   L(beta) = sum_i sum_{j != i} delta_i W_i W_j [ d_ij Phi(d_ij / r_ij) + r_ij phi(d_ij / r_ij) ],
//   d_ij    = e_j - e_i,
//
// (d/dd [d Phi(d/r) + r phi(d/r)] = Phi(d/r), and d d_ij / d beta = x_i - x_j), whose Hessian is
//
//   A(beta) = sum_i sum_{j != i} delta_i W_i W_j phi(d_ij / r_ij) / r_ij (x_i - x_j)(x_i - x_j)',
//
// positive semidefinite (aftgee's abargehanfunC()). The solver is damped Newton on L with
// backtracking (Armijo) on L, so every step decreases a convex objective and the root of U is its
// minimizer; fixed_idx holds coordinates at given values (the constrained root solves U_free = 0).
//
// Sandwich variance A^{-1} B A^{-1}. Writing U = sum_{i<j} h_ij with the symmetric pair kernel
//   h_ij = W_i W_j (x_i - x_j) [ (delta_i + delta_j) Phi((e_j - e_i)/r_ij) - delta_j ],
// subject i's influence contribution is u_i = sum_{j != i} h_ij = dU / dZ_i at Z = 1 for
// multiplier weights W_i Z_i (the first-order Hajek projection of the U-statistic), and
//   B = sum_c s_c s_c',  s_c = sum_{i in cluster c} u_i.
// This is the closed form that aftsrr's ISMB multiplier bootstrap (exp(1) multipliers per cluster,
// variance of U over draws) estimates by simulation; ISMB additionally carries the second-order
// second-order term (sum_{i<j} h_ij h_ij' for independent subjects, O(1/n) relative to B), returned
// here as `meat_second_order` for golden comparisons only.
//
// Determinism: every row i is evaluated independently (all j != i, so each unordered pair is
// visited twice) into per-row storage, then reduced serially in index order. Results are therefore
// bit-identical for any thread count.

#include "_helper_functions_core.h"
#include <algorithm>
#include <cmath>
#include <limits>
#include <string>
#include <vector>
#ifdef _OPENMP
#include <omp.h>
#endif

namespace edi_survival {

struct GehanAFTFit {
  Eigen::VectorXd b;
  bool converged = false;
  int num_iter = 0;
  bool hit_iteration_cap = false;
  double gradient_norm = std::numeric_limits<double>::quiet_NaN();
  double objective = std::numeric_limits<double>::quiet_NaN();
  Eigen::VectorXd score;               // U(b) (full p)
  Eigen::MatrixXd information;         // A(b), the Jacobian of U (full p x p)
  double min_eigenvalue_information = std::numeric_limits<double>::quiet_NaN();
  Eigen::MatrixXd meat;                // B (full p x p), clustered
  Eigen::MatrixXd meat_second_order;   // sum_{i<j} h_ij h_ij' (golden comparisons only)
  Eigen::MatrixXd vcov;                // A^{-1} B A^{-1} (only without fixed coordinates)
  bool vcov_ok = false;
  Eigen::MatrixXd cluster_scores;      // G x p rows s_c (the meat's ingredients)
  int n_clusters = 0;
  int n_events = 0;
  std::string message;
};

struct GehanAFTEval {
  double objective = 0.0;
  Eigen::VectorXd grad;
  Eigen::MatrixXd hess;
  Eigen::MatrixXd influence;  // n x p rows u_i (only when requested)
};

// One pass over all ordered pairs. `need` bit flags: 1 objective, 2 gradient, 4 Hessian,
// 8 influence rows u_i.
inline GehanAFTEval gehan_aft_evaluate(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                       const Eigen::Ref<const Eigen::VectorXd>& log_y,
                                       const Eigen::Ref<const Eigen::VectorXd>& delta,
                                       const Eigen::Ref<const Eigen::VectorXd>& weights,
                                       const Eigen::Ref<const Eigen::VectorXd>& beta,
                                       double sqrt_g,
                                       int need,
                                       int n_threads) {
  const int n = static_cast<int>(X.rows());
  const int p = static_cast<int>(X.cols());
  const bool need_obj = (need & 1) != 0;
  const bool need_grad = (need & 2) != 0;
  const bool need_hess = (need & 4) != 0;
  const bool need_infl = (need & 8) != 0;
  const Eigen::VectorXd e = log_y - X * beta;
  // Row-major copy so x_i is contiguous.
  const Eigen::Matrix<double, Eigen::Dynamic, Eigen::Dynamic, Eigen::RowMajor> Xr = X;

  std::vector<double> row_obj(need_obj ? n : 0, 0.0);
  Eigen::MatrixXd row_grad = need_grad ? Eigen::MatrixXd::Zero(p, n) : Eigen::MatrixXd();
  const int pp = p * p;
  Eigen::MatrixXd row_hess = need_hess ? Eigen::MatrixXd::Zero(pp, n) : Eigen::MatrixXd();
  Eigen::MatrixXd row_infl = need_infl ? Eigen::MatrixXd::Zero(p, n) : Eigen::MatrixXd();
  const double inv_sqrt2 = 0.70710678118654752440;
  const double inv_sqrt2pi = 0.39894228040143267794;

#ifdef _OPENMP
#pragma omp parallel for schedule(static) num_threads(std::max(1, n_threads)) if (n_threads > 1 && n >= 64)
#endif
  for (int i = 0; i < n; ++i) {
    const double wi = weights[i];
    if (wi == 0.0) continue;
    const double di = delta[i];
    const bool row_event = di != 0.0;
    if (!row_event && !need_infl) continue;
    std::vector<double> xd(p);
    double obj_i = 0.0;
    Eigen::VectorXd g_i = Eigen::VectorXd::Zero(need_grad ? p : 0);
    Eigen::MatrixXd H_i = Eigen::MatrixXd::Zero(need_hess ? p : 0, need_hess ? p : 0);
    Eigen::VectorXd u_i = Eigen::VectorXd::Zero(need_infl ? p : 0);
    for (int j = 0; j < n; ++j) {
      if (j == i) continue;
      const double wj = weights[j];
      if (wj == 0.0) continue;
      double r2 = 0.0;
      for (int k = 0; k < p; ++k) {
        xd[k] = Xr(i, k) - Xr(j, k);
        r2 += xd[k] * xd[k];
      }
      if (!(r2 > 0.0)) continue;  // identical covariate rows: x_i - x_j = 0, no contribution
      const double r = std::sqrt(r2) / sqrt_g;
      const double d = e[j] - e[i];
      const double z = d / r;
      const double Phi = 0.5 * std::erfc(-z * inv_sqrt2);
      const double ww = wi * wj;
      if (row_event) {
        const double c = di * ww;
        if (need_obj) {
          const double phi = inv_sqrt2pi * std::exp(-0.5 * z * z);
          obj_i += c * (d * Phi + r * phi);
        }
        if (need_grad) {
          const double cg = c * Phi;
          for (int k = 0; k < p; ++k) g_i[k] += cg * xd[k];
        }
        if (need_hess) {
          const double phi = inv_sqrt2pi * std::exp(-0.5 * z * z);
          const double ch = c * phi / r;
          if (ch != 0.0) {
            for (int a = 0; a < p; ++a) {
              const double ca = ch * xd[a];
              for (int b = 0; b <= a; ++b) H_i(a, b) += ca * xd[b];
            }
          }
        }
      }
      if (need_infl) {
        const double dj = delta[j];
        const double ch = ww * ((di + dj) * Phi - dj);
        if (ch != 0.0) {
          for (int k = 0; k < p; ++k) u_i[k] += ch * xd[k];
        }
      }
    }
    if (need_obj) row_obj[i] = obj_i;
    if (need_grad) row_grad.col(i) = g_i;
    if (need_hess) {
      for (int a = 0; a < p; ++a)
        for (int b = 0; b <= a; ++b) row_hess(a * p + b, i) = H_i(a, b);
    }
    if (need_infl) row_infl.col(i) = u_i;
  }

  // Serial reduction in index order: independent of the thread count.
  GehanAFTEval out;
  if (need_obj) {
    double s = 0.0;
    for (int i = 0; i < n; ++i) s += row_obj[i];
    out.objective = s;
  }
  if (need_grad) {
    out.grad = Eigen::VectorXd::Zero(p);
    for (int i = 0; i < n; ++i) out.grad += row_grad.col(i);
  }
  if (need_hess) {
    out.hess = Eigen::MatrixXd::Zero(p, p);
    for (int i = 0; i < n; ++i) {
      for (int a = 0; a < p; ++a)
        for (int b = 0; b <= a; ++b) out.hess(a, b) += row_hess(a * p + b, i);
    }
    for (int a = 0; a < p; ++a)
      for (int b = a + 1; b < p; ++b) out.hess(a, b) = out.hess(b, a);
  }
  if (need_infl) out.influence = row_infl.transpose();
  return out;
}

// Second-order multiplier term (golden comparisons with ISMB only). With independent subjects it is
// sum_{i<j} h_ij h_ij'. With clusters sharing one multiplier, the cross-cluster quadratic part is
// sum_{c<c'} H_cc' H_cc'' with H_cc' = sum_{i in c, j in c'} h_ij; within-cluster pairs (whose
// multiplier enters squared) are left out, a lower-order remainder at cluster size 2.
inline Eigen::MatrixXd gehan_aft_second_order_meat(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                                   const Eigen::Ref<const Eigen::VectorXd>& log_y,
                                                   const Eigen::Ref<const Eigen::VectorXd>& delta,
                                                   const Eigen::Ref<const Eigen::VectorXd>& weights,
                                                   const Eigen::Ref<const Eigen::VectorXd>& beta,
                                                   const std::vector<int>& cluster,
                                                   int n_clusters,
                                                   double sqrt_g) {
  const int n = static_cast<int>(X.rows());
  const int p = static_cast<int>(X.cols());
  const Eigen::VectorXd e = log_y - X * beta;
  Eigen::MatrixXd C = Eigen::MatrixXd::Zero(p, p);
  const bool clustered = !cluster.empty();
  const int G = n_clusters;
  std::vector<double> Hcc(clustered ? static_cast<size_t>(G) * G * p : 0, 0.0);
  Eigen::VectorXd xd(p);
  for (int i = 0; i < n; ++i) {
    for (int j = i + 1; j < n; ++j) {
      xd = X.row(i).transpose() - X.row(j).transpose();
      const double r2 = xd.squaredNorm();
      if (!(r2 > 0.0)) continue;
      const double r = std::sqrt(r2) / sqrt_g;
      const double Phi = 0.5 * std::erfc(-((e[j] - e[i]) / r) * 0.70710678118654752440);
      const double c = weights[i] * weights[j] * ((delta[i] + delta[j]) * Phi - delta[j]);
      if (!clustered) {
        C.noalias() += (c * c) * (xd * xd.transpose());
      } else {
        int a = cluster[i], b = cluster[j];
        if (a == b) continue;
        if (a > b) std::swap(a, b);
        double* h = &Hcc[(static_cast<size_t>(a) * G + b) * p];
        for (int k = 0; k < p; ++k) h[k] += c * xd[k];
      }
    }
  }
  if (clustered) {
    Eigen::VectorXd h(p);
    for (int a = 0; a < G; ++a)
      for (int b = a + 1; b < G; ++b) {
        const double* hp = &Hcc[(static_cast<size_t>(a) * G + b) * p];
        for (int k = 0; k < p; ++k) h[k] = hp[k];
        C.noalias() += h * h.transpose();
      }
  }
  return C;
}

// Fit. X: n x p (no intercept); log_y: log times; delta: 0/1; weights: case weights (>= 0);
// cluster: 0-based cluster index per row (empty = every row its own cluster); start: length p
// (NaN entries or empty = OLS of log_y on X among events); fixed_spec over the p coefficients.
inline GehanAFTFit gehan_aft_fit(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                 const Eigen::Ref<const Eigen::VectorXd>& log_y,
                                 const Eigen::Ref<const Eigen::VectorXd>& delta,
                                 const Eigen::Ref<const Eigen::VectorXd>& weights,
                                 const std::vector<int>& cluster,
                                 const Eigen::VectorXd& start,
                                 const FixedParamSpec& fixed_spec,
                                 int maxit,
                                 double tol,
                                 bool compute_variance,
                                 bool second_order_meat,
                                 int n_threads) {
  const int n = static_cast<int>(X.rows());
  const int p = static_cast<int>(X.cols());
  GehanAFTFit fit;
  if (log_y.size() != n || delta.size() != n || weights.size() != n) {
    throw std::invalid_argument("log_y, delta and weights must have one entry per row of X");
  }
  if (!cluster.empty() && static_cast<int>(cluster.size()) != n) {
    throw std::invalid_argument("cluster must be empty or have one entry per row of X");
  }
  if (p < 1) throw std::invalid_argument("X must have at least one column");
  for (int i = 0; i < n; ++i) {
    if (!std::isfinite(log_y[i]) || !std::isfinite(weights[i]) || weights[i] < 0.0 ||
        !(delta[i] == 0.0 || delta[i] == 1.0)) {
      throw std::invalid_argument("log_y must be finite, weights finite and nonnegative, delta 0/1");
    }
    if (delta[i] == 1.0 && weights[i] > 0.0) ++fit.n_events;
  }
  if (!X.allFinite()) throw std::invalid_argument("X must be finite");

  // Cluster count G (smoothing bandwidth sqrt(G) and the meat's grouping).
  int G = n;
  std::vector<int> cl(n);
  if (cluster.empty()) {
    for (int i = 0; i < n; ++i) cl[i] = i;
  } else {
    int mx = -1;
    for (int i = 0; i < n; ++i) {
      if (cluster[i] < 0) throw std::invalid_argument("cluster indices must be nonnegative");
      mx = std::max(mx, cluster[i]);
    }
    std::vector<int> remap(mx + 1, -1);
    G = 0;
    for (int i = 0; i < n; ++i) {
      if (remap[cluster[i]] < 0) remap[cluster[i]] = G++;
      cl[i] = remap[cluster[i]];
    }
  }
  fit.n_clusters = G;
  const double sqrt_g = std::sqrt(static_cast<double>(G));

  Eigen::VectorXd b(p);
  bool have_start = start.size() == p && start.allFinite();
  if (have_start) {
    b = start;
  } else {
    // OLS of log y on [1, X] (aftsrr's own default start), all rows.
    Eigen::MatrixXd Z(n, p + 1);
    Z.col(0).setOnes();
    Z.rightCols(p) = X;
    Eigen::VectorXd coef = Z.colPivHouseholderQr().solve(log_y);
    b = coef.tail(p);
    if (!b.allFinite()) b.setZero();
  }
  b = apply_fixed_values(b, fixed_spec);
  const Eigen::VectorXi& free_idx = fixed_spec.free_idx;
  const int pf = static_cast<int>(free_idx.size());

  if (fit.n_events == 0) {
    fit.b = b;
    fit.message = "no events";
    return fit;
  }

  auto eval = [&](const Eigen::VectorXd& beta, int need) {
    return gehan_aft_evaluate(X, log_y, delta, weights, beta, sqrt_g, need, n_threads);
  };

  GehanAFTEval cur = eval(b, 1 | 2 | 4);
  int it = 0;
  bool converged = false;
  for (; it < maxit; ++it) {
    edi_check_R_user_interrupt_every(it, 4);
    const Eigen::VectorXd g = subset_vector(cur.grad, free_idx);
    Eigen::MatrixXd H(pf, pf);
    for (int a = 0; a < pf; ++a)
      for (int c = 0; c < pf; ++c) H(a, c) = cur.hess(free_idx[a], free_idx[c]);
    Eigen::LDLT<Eigen::MatrixXd> ldlt(H);
    Eigen::VectorXd step;
    bool newton_ok = ldlt.info() == Eigen::Success && ldlt.isPositive();
    if (newton_ok) {
      step = ldlt.solve(g);
      newton_ok = step.allFinite() && g.dot(step) > 0.0;
    }
    if (!newton_ok) {
      // Levenberg-type ridge toward gradient descent on a flat or singular Hessian.
      const double ridge = std::max(1e-8, 1e-6 * H.diagonal().cwiseAbs().maxCoeff());
      Eigen::MatrixXd Hr = H;
      Hr.diagonal().array() += ridge;
      Eigen::LDLT<Eigen::MatrixXd> l2(Hr);
      step = l2.solve(g);
      if (!step.allFinite() || !(g.dot(step) > 0.0)) step = g / std::max(1.0, g.norm());
    }
    const double step_size = step.cwiseAbs().maxCoeff();
    const double scale = 1.0 + subset_vector(b, free_idx).cwiseAbs().maxCoeff();
    // Converged when the Newton step is within tolerance, or when the Newton decrement
    // g' H^{-1} g (twice the decrease a full step predicts) is below the objective's rounding
    // level, so no further progress is representable.
    const double decrement = newton_ok ? g.dot(step) : std::numeric_limits<double>::infinity();
    if (newton_ok && (step_size <= tol * scale ||
                      decrement <= 1e-15 * std::max(1.0, std::abs(cur.objective)))) {
      // Newton point is within tolerance: take it (no worse than the current point by
      // convexity up to rounding) and stop.
      Eigen::VectorXd b_new = b;
      for (int a = 0; a < pf; ++a) b_new[free_idx[a]] -= step[a];
      GehanAFTEval nxt = eval(b_new, 1 | 2 | 4);
      if (nxt.objective <= cur.objective + 1e-12 * (1.0 + std::abs(cur.objective))) {
        b = b_new;
        cur = nxt;
      }
      converged = true;
      ++it;
      break;
    }
    // Backtracking (Armijo) on the convex objective.
    const double slope = g.dot(step);
    double t = 1.0;
    bool accepted = false;
    Eigen::VectorXd b_try = b;
    GehanAFTEval nxt;
    for (int ls = 0; ls < 60; ++ls) {
      b_try = b;
      for (int a = 0; a < pf; ++a) b_try[free_idx[a]] -= t * step[a];
      nxt = eval(b_try, 1);
      if (std::isfinite(nxt.objective) && nxt.objective <= cur.objective - 1e-4 * t * slope) {
        accepted = true;
        break;
      }
      t *= 0.5;
    }
    if (!accepted) {
      // No decrease is representable: the current point is a minimizer to rounding.
      converged = newton_ok && step_size <= std::sqrt(tol) * scale;
      ++it;
      break;
    }
    b = b_try;
    cur = eval(b, 1 | 2 | 4);
  }
  fit.num_iter = it;
  fit.hit_iteration_cap = !converged && it >= maxit;
  fit.converged = converged;
  fit.b = b;
  fit.objective = cur.objective;
  fit.score = cur.grad;
  fit.information = cur.hess;
  fit.gradient_norm = subset_vector(cur.grad, free_idx).norm();
  {
    Eigen::MatrixXd Hf(pf, pf);
    for (int a = 0; a < pf; ++a)
      for (int c = 0; c < pf; ++c) Hf(a, c) = cur.hess(free_idx[a], free_idx[c]);
    Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(Hf, Eigen::EigenvaluesOnly);
    if (es.info() == Eigen::Success) fit.min_eigenvalue_information = es.eigenvalues().minCoeff();
  }

  if (compute_variance) {
    GehanAFTEval inf = eval(b, 8);
    Eigen::MatrixXd S = Eigen::MatrixXd::Zero(G, p);
    for (int i = 0; i < n; ++i) S.row(cl[i]) += inf.influence.row(i);
    fit.cluster_scores = S;
    fit.meat = S.transpose() * S;
    if (second_order_meat) {
      fit.meat_second_order = gehan_aft_second_order_meat(X, log_y, delta, weights, b,
                                                         cluster.empty() ? std::vector<int>() : cl, G, sqrt_g);
    }
    if (!fixed_spec.has_fixed && converged) {
      Eigen::FullPivLU<Eigen::MatrixXd> lu(fit.information);
      if (lu.isInvertible() && std::isfinite(fit.min_eigenvalue_information) &&
          fit.min_eigenvalue_information > 0.0) {
        const Eigen::MatrixXd Ainv = lu.inverse();
        fit.vcov = Ainv * fit.meat * Ainv.transpose();
        fit.vcov = 0.5 * (fit.vcov + fit.vcov.transpose());
        fit.vcov_ok = fit.vcov.allFinite();
      }
    }
  }
  if (!converged && fit.message.empty()) {
    fit.message = fit.hit_iteration_cap ? "iteration cap reached" : "line search failed";
  }
  return fit;
}

}  // namespace edi_survival

#endif
