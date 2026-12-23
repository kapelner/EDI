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
// Evaluation. Each unordered pair {i, j} is visited once: (i, j) and (j, i) share x_i - x_j up to sign,
// r_ij, phi and, through Phi(-z) = 1 - Phi(z), one tail
// probability of |z|. The kernel h_ij is symmetric in (i, j).
//
// Saturation: at |z| > kGehanSaturationZ = 8.5 the upper Phi is exactly 1 in double precision
// (1 - Phi(8.5) = 9.5e-18 < 2^-54) and the lower one, at most 9.5e-18, is taken as 0. The skipped terms
// are thus at most 9.5e-18 |x_i - x_j| per ordered pair in U and in u_i, and 1.2e-18 r_ij in L, below the
// rounding error of the sums they would enter. In A a skipped pair is worth at most
// phi(8.5) sqrt(G) |x_i - x_j|. That is not negligible when (nearly) every pair is saturated, so the
// evaluation bounds the skipped total and, unless it is below 1e-12 of A's smallest eigenvalue, the pass
// is redone with every term computed (by libm, whose far tails keep their relative accuracy).
//
// Determinism: the pairs (i, j > i) are split by row i into a number of blocks that depends on n only.
// Each block sums into its own storage and the blocks are reduced serially in order, so results are
// bit-identical for any thread count. Only the influence rows need n x p storage per block (pair {i, j}
// also adds to row j): at most 16 n p doubles.

#include "_helper_functions_core.h"
#include <algorithm>
#include <cmath>
#include <limits>
#include <string>
#include <utility>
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

constexpr double kGehanSaturationZ = 8.5;
constexpr double kGehanSaturationHessianTol = 1e-12;

// For 0 <= z <= kGehanSaturationZ: ex = exp(-z^2 / 2) and lo = Phi(-z) = erfc(z / sqrt(2)) / 2, vectorized and
// sharing the one exponential. The erf (z < sqrt(2)) and erfc rational approximations are the Cephes ones of
// fast_erfc.h, with relative error below 4e-16 on this range.
template <typename ZType, typename ExType, typename LoType>
inline void gehan_normal_tail(const ZType& z, ExType&& ex, LoType&& lo) {
  ex = (-0.5 * z.square()).exp();
  lo = z * 0.70710678118654752440;
  lo = (lo < 1.0).select(
    0.5 - 0.5 * lo *
      ((((9.60497373987051638749E0 * lo.square() + 9.00260197203842689217E1) * lo.square() +
         2.23200534594684319226E3) * lo.square() + 7.00332514112805075473E3) * lo.square() +
         5.55923013010394962768E4) /
      (((((lo.square() + 3.35617141647503099647E1) * lo.square() + 5.21357949780152679795E2) * lo.square() +
          4.59432382970980127987E3) * lo.square() + 2.26290000613890934246E4) * lo.square() +
          4.92673942608635921086E4),
    0.5 * ex *
      ((((((((2.46196981473530512524E-10 * lo + 5.64189564831068821977E-1) * lo + 7.46321056442269912687E0) * lo +
             4.86371970985681366614E1) * lo + 1.96520832956077098289E2) * lo + 5.26445194995477358631E2) * lo +
             9.34528527171957607540E2) * lo + 1.02755188689515710272E3) * lo + 5.57535335369399327526E2) /
      ((((((((lo + 1.32281951154744992508E1) * lo + 8.67072140885989742329E1) * lo + 3.54937778887819891062E2) * lo +
             9.75708501743205489753E2) * lo + 1.82390916687909736289E3) * lo + 2.24633760818710981792E3) * lo +
             1.65666309194161341348E3) * lo + 5.57535340817727675546E2));
}

// One pass over all unordered pairs. `need` bit flags: 1 objective, 2 gradient, 4 Hessian,
// 8 influence rows u_i. With `saturate`, terms at |z| > kGehanSaturationZ are taken at their limits and
// *skipped_hess (if given) receives an upper bound on the largest eigenvalue of the Hessian terms left out.
inline GehanAFTEval gehan_aft_evaluate_pairs(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                             const Eigen::Ref<const Eigen::VectorXd>& log_y,
                                             const Eigen::Ref<const Eigen::VectorXd>& delta,
                                             const Eigen::Ref<const Eigen::VectorXd>& weights,
                                             const Eigen::Ref<const Eigen::VectorXd>& beta,
                                             double sqrt_g,
                                             int need,
                                             int n_threads,
                                             bool saturate,
                                             double* skipped_hess) {
  const int n = static_cast<int>(X.rows());
  const int p = static_cast<int>(X.cols());
  const bool need_obj = (need & 1) != 0;
  const bool need_grad = (need & 2) != 0;
  const bool need_hess = (need & 4) != 0;
  const bool need_infl = (need & 8) != 0;
  const Eigen::VectorXd e = log_y - X * beta;
  const double inv_sqrt2pi = 0.39894228040143267794;
  const double sat2 = saturate ? kGehanSaturationZ * kGehanSaturationZ / (sqrt_g * sqrt_g)
                               : std::numeric_limits<double>::infinity();

  // Row blocks of about equal pair counts (row i has n - 1 - i pairs); a function of n only.
  const int n_blocks = n >= 64 ? 16 : 1;
  std::vector<int> block_start(n_blocks + 1, n);
  for (int b = 0; b < n_blocks; ++b) {
    block_start[b] = static_cast<int>(n * (1.0 - std::sqrt(1.0 - static_cast<double>(b) / n_blocks)));
  }
  struct Block {
    double obj = 0.0;
    double skipped = 0.0;
    std::vector<double> grad, hess, infl;
  };
  std::vector<Block> blocks(n_blocks);

  // Row i's partners j > i are taken in chunks of up to `chunk`, column by column, in buffers that always
  // start at the same alignment, so the vectorized sums do not depend on where memory was allocated.
  const int chunk = 256;

#ifdef _OPENMP
#pragma omp parallel for schedule(dynamic, 1) num_threads(std::max(1, n_threads)) if (n_threads > 1 && n_blocks > 1)
#endif
  for (int b = 0; b < n_blocks; ++b) {
    // Block totals are sums of per-row subtotals, which keeps the rounding error of long sums down.
    Block blk;
    blk.grad.assign(need_grad ? p : 0, 0.0);
    blk.hess.assign(need_hess ? p * p : 0, 0.0);
    blk.infl.assign(need_infl ? static_cast<size_t>(n) * p : 0, 0.0);
    // Per chunk: x_i - x_j (one column per coordinate), r^2, e_j - e_i, the coefficient of x_i - x_j in U
    // and h_ij; and, for the unsaturated pairs only, their x_i - x_j and Hessian weight.
    Eigen::MatrixXd xd(chunk, p), xdu(chunk, p);
    Eigen::VectorXd r2(chunk), d(chunk), coef(chunk), hw(chunk), hx(chunk);
    Eigen::ArrayXd z(chunk), ru(chunk), ex(chunk), lo(chunk);
    std::vector<int> unsat(chunk);
    std::vector<double> g_i(p), H_i(p * p), u_i(p);
    for (int i = block_start[b]; i < block_start[b + 1]; ++i) {
      const double wi = weights[i];
      if (wi == 0.0) continue;
      const double di = delta[i];
      const double ei = e[i];
      double obj_i = 0.0;
      double skipped_i = 0.0;
      std::fill(g_i.begin(), g_i.end(), 0.0);
      std::fill(H_i.begin(), H_i.end(), 0.0);
      std::fill(u_i.begin(), u_i.end(), 0.0);
      for (int j0 = i + 1; j0 < n; j0 += chunk) {
        const int m = std::min(chunk, n - j0);
        r2.head(m).setZero();
        for (int k = 0; k < p; ++k) {
          const double xik = X(i, k);
          const double* xk = &X.coeffRef(j0, k);
          double* xdk = xd.data() + static_cast<size_t>(k) * chunk;
          for (int q = 0; q < m; ++q) {
            xdk[q] = xik - xk[q];
            r2[q] += xdk[q] * xdk[q];
          }
        }
        for (int q = 0; q < m; ++q) d[q] = e[j0 + q] - ei;
        int n_unsat = 0;
        for (int q = 0; q < m; ++q) {
          const double dj = delta[j0 + q];
          const double dsum = di + dj;
          const double ww = wi * weights[j0 + q];
          // Two censored times are never compared, and identical covariate rows contribute nothing.
          const bool used = dsum != 0.0 && ww != 0.0 && r2[q] > 0.0;
          const bool saturated = used && d[q] * d[q] > sat2 * r2[q];
          coef[q] = saturated ? (d[q] > 0.0 ? ww * di : -ww * dj) : 0.0;
          if (saturated) {
            obj_i += coef[q] * d[q];
            skipped_i += ww * dsum * (1.0 + r2[q]);
          }
          unsat[n_unsat] = q;
          n_unsat += used && !saturated;
        }
        for (int u = 0; u < n_unsat; ++u) {
          ru[u] = r2[unsat[u]];
          z[u] = std::abs(d[unsat[u]]);
        }
        ru.head(n_unsat) = ru.head(n_unsat).sqrt() / sqrt_g;
        z.head(n_unsat) /= ru.head(n_unsat);
        if (saturate) {
          gehan_normal_tail(z.head(n_unsat), ex.head(n_unsat), lo.head(n_unsat));
        } else {
          // Far tails matter here (the Newton step is then a ratio of tail sums): libm, any |z|.
          for (int u = 0; u < n_unsat; ++u) {
            ex[u] = std::exp(-0.5 * z[u] * z[u]);
            lo[u] = 0.5 * std::erfc(z[u] * 0.70710678118654752440);
          }
        }
        for (int u = 0; u < n_unsat; ++u) {
          const int q = unsat[u];
          const double dj = delta[j0 + q];
          const double ww = wi * weights[j0 + q];
          const double hi = 1.0 - lo[u];
          // Coefficient of x_i - x_j in U and in h_ij: delta_i Phi(z) - delta_j Phi(-z).
          coef[q] = ww * (di * (d[q] > 0.0 ? hi : lo[u]) - dj * (d[q] > 0.0 ? lo[u] : hi));
          const double wphi = ww * (di + dj) * inv_sqrt2pi * ex[u];
          obj_i += wphi * ru[u] + coef[q] * d[q];
          hw[u] = wphi / ru[u];
        }
        if (need_grad) {
          for (int k = 0; k < p; ++k) g_i[k] += xd.col(k).head(m).dot(coef.head(m));
        }
        if (need_infl) {
          for (int k = 0; k < p; ++k) {
            const double* xdk = xd.data() + static_cast<size_t>(k) * chunk;
            double* uk = blk.infl.data() + static_cast<size_t>(k) * n + j0;
            u_i[k] += xd.col(k).head(m).dot(coef.head(m));
            for (int q = 0; q < m; ++q) uk[q] += coef[q] * xdk[q];
          }
        }
        if (need_hess && n_unsat > 0) {
          for (int k = 0; k < p; ++k) {
            const double* xdk = xd.data() + static_cast<size_t>(k) * chunk;
            double* xuk = xdu.data() + static_cast<size_t>(k) * chunk;
            for (int u = 0; u < n_unsat; ++u) xuk[u] = xdk[unsat[u]];
          }
          for (int a = 0; a < p; ++a) {
            hx.head(n_unsat) = hw.head(n_unsat).cwiseProduct(xdu.col(a).head(n_unsat));
            for (int c = 0; c <= a; ++c) H_i[a * p + c] += hx.head(n_unsat).dot(xdu.col(c).head(n_unsat));
          }
        }
      }
      blk.obj += obj_i;
      blk.skipped += skipped_i;
      if (need_grad) {
        for (int k = 0; k < p; ++k) blk.grad[k] += g_i[k];
      }
      if (need_hess) {
        for (int k = 0; k < p * p; ++k) blk.hess[k] += H_i[k];
      }
      if (need_infl) {
        for (int k = 0; k < p; ++k) blk.infl[static_cast<size_t>(k) * n + i] += u_i[k];
      }
    }
    blocks[b] = std::move(blk);
  }

  // Serial reduction in block order: independent of the thread count.
  GehanAFTEval out;
  if (need_grad) out.grad = Eigen::VectorXd::Zero(p);
  if (need_hess) out.hess = Eigen::MatrixXd::Zero(p, p);
  if (need_infl) out.influence = Eigen::MatrixXd::Zero(n, p);
  double skipped = 0.0;
  for (const Block& blk : blocks) {
    if (need_obj) out.objective += blk.obj;
    skipped += blk.skipped;
    if (need_grad) {
      for (int k = 0; k < p; ++k) out.grad[k] += blk.grad[k];
    }
    if (need_hess) {
      for (int a = 0; a < p; ++a)
        for (int c = 0; c <= a; ++c) out.hess(a, c) += blk.hess[a * p + c];
    }
    if (need_infl) {
      for (int k = 0; k < p; ++k)
        for (int i = 0; i < n; ++i) out.influence(i, k) += blk.infl[static_cast<size_t>(k) * n + i];
    }
  }
  if (need_hess) {
    for (int a = 0; a < p; ++a)
      for (int c = a + 1; c < p; ++c) out.hess(a, c) = out.hess(c, a);
  }
  if (skipped_hess != nullptr) {
    // Each skipped pair adds at most phi(z_sat) sqrt(G) |x_i - x_j| <= phi(z_sat) sqrt(G) (1 + r2) / 2.
    *skipped_hess = 0.5 * inv_sqrt2pi * std::exp(-0.5 * kGehanSaturationZ * kGehanSaturationZ) * sqrt_g * skipped;
  }
  return out;
}

// The evaluation used by the fit. *saturate (optional, in and out) says whether saturated terms may be
// skipped; it is cleared, and the pass redone in full, when the skipped Hessian terms could matter.
inline GehanAFTEval gehan_aft_evaluate_guarded(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                               const Eigen::Ref<const Eigen::VectorXd>& log_y,
                                               const Eigen::Ref<const Eigen::VectorXd>& delta,
                                               const Eigen::Ref<const Eigen::VectorXd>& weights,
                                               const Eigen::Ref<const Eigen::VectorXd>& beta,
                                               double sqrt_g,
                                               int need,
                                               int n_threads,
                                               bool& saturate) {
  double skipped_hess = 0.0;
  GehanAFTEval out = gehan_aft_evaluate_pairs(X, log_y, delta, weights, beta, sqrt_g, need, n_threads,
                                              saturate, &skipped_hess);
  if (saturate && (need & 4) != 0 && skipped_hess > 0.0) {
    Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(out.hess, Eigen::EigenvaluesOnly);
    const bool negligible = es.info() == Eigen::Success &&
      skipped_hess <= kGehanSaturationHessianTol * es.eigenvalues().minCoeff();
    if (!negligible) {
      saturate = false;
      out = gehan_aft_evaluate_pairs(X, log_y, delta, weights, beta, sqrt_g, need, n_threads, false, nullptr);
    }
  }
  return out;
}

inline GehanAFTEval gehan_aft_evaluate(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                       const Eigen::Ref<const Eigen::VectorXd>& log_y,
                                       const Eigen::Ref<const Eigen::VectorXd>& delta,
                                       const Eigen::Ref<const Eigen::VectorXd>& weights,
                                       const Eigen::Ref<const Eigen::VectorXd>& beta,
                                       double sqrt_g,
                                       int need,
                                       int n_threads) {
  bool saturate = true;
  return gehan_aft_evaluate_guarded(X, log_y, delta, weights, beta, sqrt_g, need, n_threads, saturate);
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

// Second look at a fit whose line search ended without convergence. Near the minimum the decrease a Newton
// step predicts can be below the rounding error of the objective, which then rejects good steps (or, at an
// exact root, there is no step to take); the gradient still resolves the minimum there. Returns true, with
// b and cur at the certified point, only if
//   1. the objective cannot tell b from the minimum: the Newton decrement g' H^{-1} g is at most n eps L.
//      (Every term of L is nonnegative, so n eps L bounds the rounding error of its sums.)
//   2. H is positive definite and determines the minimum: with e_g = n eps sum |terms of U| bounding the
//      rounding error of U, e_g / lambda_min(H) <= sqrt(tol) (1 + max|b|). A flat, separated or collinear
//      problem, whose zero gradient does not locate b, fails this.
//   3. the Newton step is within tol (1 + max|b|), or cannot be reduced further and is within e_g / lambda_min.
// L is convex, so a zero of U is a global minimizer: only a flat L could make it a false one (2). Full
// Newton steps are taken while each at least halves the decrement. On false, b and cur are unchanged.
template <typename EvalFn>
inline bool gehan_aft_certify(const EvalFn& eval,
                              const Eigen::Ref<const Eigen::MatrixXd>& X,
                              const Eigen::Ref<const Eigen::VectorXd>& delta,
                              const Eigen::Ref<const Eigen::VectorXd>& weights,
                              const Eigen::VectorXi& free_idx,
                              double tol,
                              Eigen::VectorXd& b,
                              GehanAFTEval& cur,
                              int& steps) {
  const int pf = static_cast<int>(free_idx.size());
  const double n_eps = static_cast<double>(X.rows()) * std::numeric_limits<double>::epsilon();
  double range2 = 0.0;
  for (int a = 0; a < pf; ++a) {
    const double range = X.col(free_idx[a]).maxCoeff() - X.col(free_idx[a]).minCoeff();
    range2 += range * range;
  }
  const double grad_error = n_eps * delta.dot(weights) * weights.sum() * std::sqrt(range2);

  Eigen::VectorXd b_k = b;
  GehanAFTEval at_k = cur;
  double previous = std::numeric_limits<double>::infinity();
  for (steps = 0; steps <= 10; ++steps) {
    const Eigen::VectorXd g = subset_vector(at_k.grad, free_idx);
    Eigen::MatrixXd H(pf, pf);
    for (int a = 0; a < pf; ++a)
      for (int c = 0; c < pf; ++c) H(a, c) = at_k.hess(free_idx[a], free_idx[c]);
    if (!std::isfinite(at_k.objective) || !g.allFinite() || !H.allFinite()) return false;
    const Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(H);
    if (es.info() != Eigen::Success || !(es.eigenvalues()[0] > 0.0)) return false;
    const double scale = 1.0 + subset_vector(b_k, free_idx).cwiseAbs().maxCoeff();
    const double b_error = grad_error / es.eigenvalues()[0];
    if (!(b_error <= std::sqrt(tol) * scale)) return false;
    const Eigen::VectorXd step =
      es.eigenvectors() * (es.eigenvectors().transpose() * g).cwiseQuotient(es.eigenvalues());
    const double decrement = g.dot(step);
    if (!step.allFinite() || !(decrement <= n_eps * at_k.objective)) return false;
    const double step_size = step.cwiseAbs().maxCoeff();
    if (step_size <= tol * scale || (decrement > 0.5 * previous && step_size <= b_error)) {
      b = b_k;
      cur = at_k;
      return true;
    }
    if (decrement > 0.5 * previous) return false;
    previous = decrement;
    for (int a = 0; a < pf; ++a) b_k[free_idx[a]] -= step[a];
    at_k = eval(b_k, 1 | 2 | 4);
  }
  return false;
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

  bool saturate = true;  // cleared for the rest of the fit once skipped terms could matter
  auto eval = [&](const Eigen::VectorXd& beta, int need) {
    return gehan_aft_evaluate_guarded(X, log_y, delta, weights, beta, sqrt_g, need, n_threads, saturate);
  };

  GehanAFTEval cur = eval(b, 1 | 2 | 4);
  int it = 0;
  bool converged = false;
  bool stalled = false;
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
      // The variance needs the influence rows at the final point: take them in the same pass.
      GehanAFTEval nxt = eval(b_new, 1 | 2 | 4 | (compute_variance ? 8 : 0));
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
      // The full step is nearly always accepted, so its evaluation is complete and becomes the next
      // iterate's; shorter steps are screened on the objective alone.
      nxt = eval(b_try, ls == 0 ? (1 | 2 | 4) : 1);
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
    // An accepted step that leaves b unchanged would repeat until the cap: the gradient is exactly zero,
    // or the step was cut down until the objective, constant to rounding, no longer rejected it.
    stalled = (b_try.array() == b.array()).all();
    b = b_try;
    cur = t == 1.0 ? nxt : eval(b, 1 | 2 | 4);
    if (stalled) {
      ++it;
      break;
    }
  }
  if (!converged) {
    int extra = 0;
    converged = gehan_aft_certify(eval, X, delta, weights, free_idx, tol, b, cur, extra);
    // A stall that is not certified is reported as the iteration cap it stands for.
    it = converged ? it + extra : (stalled ? maxit : it);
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
    if (cur.influence.rows() != n) cur.influence = eval(b, 8).influence;
    Eigen::MatrixXd S = Eigen::MatrixXd::Zero(G, p);
    for (int i = 0; i < n; ++i) S.row(cl[i]) += cur.influence.row(i);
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
