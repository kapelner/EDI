// Gaussian Linear Mixed Model for KK designs
// Model: y_ij = X_ij β + u_i + ε_ij
//   u_i ~ N(0, σ²_b)  (random intercept per matched pair / singleton)
//   ε_ij ~ N(0, σ²_e) (residual)
//
// Parameter vector: par = (β[0..p-1], log_σ_e, log_σ_b)
//   log_σ_e = log(σ_e),  log_σ_b = log(σ_b)
//
// Groups: matched pairs have size 2; reservoir subjects have size 1.

#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include <cmath>
#include <vector>
#include <algorithm>
#include <numeric>
#include <limits>
#include <stdexcept>
#include <string>
#include "glmm_cluster_sandwich_parts.h"

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

static const double LOG2PI = std::log(2.0 * M_PI);

namespace {

// ── Pre-computed, design-fixed quantities per group ─────────────────────────
struct GroupInfo {
    int    size;       // m_i  (1 or 2)
    int    warm_start_params;      // index into sorted-obs arrays
    double w;          // case weight for this group (1.0 = unweighted)
};

// ── Core data object (passed by const-ref to all functions) ──────────────────
struct LMMData {
    // Observations sorted so that obs within each group are contiguous
    Eigen::VectorXd y_s;         // n sorted responses
    Eigen::MatrixXd X_s;         // n × p sorted design (includes intercept at col 0)
    std::vector<GroupInfo> grps; // one entry per group
    int n;
    int p;
    int G;  // number of groups
    // Case weights (DECISION-v1.1.0-TODO-321c): each group's marginal Gaussian log-density is
    // multiplied by its group weight GroupInfo::w (the "outside the integral" convention; integer
    // weights equal replicating whole groups). Rows of weight 0 are dropped and a group's weight is
    // the mean of its remaining rows' weights (the common weight when weights are constant within a
    // group, as every EDI caller passes). weighted_n = sum_g w_g m_g replaces n in the 2*pi constant.
    bool weighted = false;
    double weighted_n = 0.0;

    LMMData(const Eigen::Ref<const VectorXd>& y,
            const Eigen::Ref<const MatrixXd>& X,
            const std::vector<int>& gid,              // 0-based group ids, length n
            const std::vector<double>& obs_weights = {}) // per-obs case weights (empty = uniform 1)
        : n(y.size()), p(X.cols())
    {
        // Sort observations by group id
        std::vector<int> ord(n);
        std::iota(ord.begin(), ord.end(), 0);
        std::stable_sort(ord.begin(), ord.end(),
                         [&](int a, int b){ return gid[a] < gid[b]; });
        const bool have_weights = ((int)obs_weights.size() == n);
        weighted = have_weights;
        if (have_weights) {
            for (double wi : obs_weights)
                if (!std::isfinite(wi) || wi < 0.0)
                    throw std::invalid_argument("fast_gaussian_lmm: weights must be finite and nonnegative");
            ord.erase(std::remove_if(ord.begin(), ord.end(),
                                     [&](int i){ return !(obs_weights[i] > 0.0); }), ord.end());
            n = (int)ord.size();
            if (n == 0)
                throw std::invalid_argument("fast_gaussian_lmm: weights must have a positive sum");
        }

        y_s.resize(n);
        X_s.resize(n, p);
        for (int i = 0; i < n; ++i) {
            y_s[i]   = y[ord[i]];
            X_s.row(i) = X.row(ord[i]);
        }

        // Build group list (group weights summed here, averaged below)
        int prev = -1;
        for (int i = 0; i < n; ++i) {
            int g = gid[ord[i]];
            if (g != prev) {
                GroupInfo info;
                info.warm_start_params = i;
                info.size  = 1;
                info.w     = have_weights ? obs_weights[ord[i]] : 1.0;
                grps.push_back(info);
                prev = g;
            } else {
                grps.back().size++;
                if (have_weights) grps.back().w += obs_weights[ord[i]];
                // This model is a closed-form solution specific to KK-design
                // groups (matched pairs / reservoir singletons -- see the
                // file header comment); a group of size > 2 is out of scope
                // and, uncaught, corrupts memory downstream rather than
                // failing cleanly. std::invalid_argument (not Rcpp::stop)
                // to stay usable from the EDI_CORE_ONLY/Python build too.
                if (grps.back().size > 2) {
                    throw std::invalid_argument(
                        "fast_gaussian_lmm: group " + std::to_string(g) +
                        " has more than 2 observations; only matched pairs "
                        "(size 2) and reservoir singletons (size 1) are "
                        "supported.");
                }
            }
        }
        G = (int)grps.size();
        if (have_weights) {
            for (GroupInfo& g : grps) {
                g.w /= g.size;
                weighted_n += g.w * g.size;
            }
        }
    }
};

// ── Neg log-likelihood with analytical gradient ──────────────────────────────
//
// neg_ll = (n/2)log(2π)
//        + Σ_g [ (m_g-1)/2 · log(v_e) + 1/2 · log(a_g) ]
//        + 1/(2 v_e) · Σ_g [ Q_g - (v_b/a_g)·S_g² ]
//
// where a_g = v_e + m_g · v_b,  S_g = Σ r,  Q_g = Σ r²,  r = y - Xβ
//
// Analytical gradients:
//   ∂/∂β       = -(1/v_e)·X^T·r + (v_b/v_e) Σ_g (S_g/a_g)·Σ_{j∈g} x_j
//   ∂/∂log_σ_e = Σ_g(m_g-1) + v_e·Σ_g(1/a_g) + v_b·Σ_g(S_g²/a_g²) - (1/v_e)·Σ_g W_g
//   ∂/∂log_σ_b = Σ_g(m_g·v_b/a_g) - v_b·Σ_g(S_g²/a_g²)
//
// where W_g = Q_g - (v_b/a_g)·S_g²

// neg_ll_and_grad with caller-supplied scratch vectors (avoids per-call heap alloc).
double neg_ll_and_grad(const LMMData& dat,
                       const Eigen::Ref<const Eigen::VectorXd>& par,
                       Eigen::Ref<VectorXd> grad,
                       Eigen::VectorXd& r,          // scratch n (preallocated)
                       Eigen::VectorXd& grad_beta,   // scratch p  (preallocated)
                       Eigen::MatrixXd* score_g = nullptr) // v1.1.0-TODO-294 plan TODO-22: G x (p + 2)
                                                         // per-group log-likelihood scores, post-fit only
{
    const int p = dat.p, n = dat.n;
    const double lse = par[p];
    const double lsb = par[p + 1];

    const double v_e = std::exp(2.0 * lse);
    const double v_b = std::exp(2.0 * lsb);

    if (!std::isfinite(v_e) || !std::isfinite(v_b) || v_e < 1e-300)
        return 1e300;

    r.noalias() = dat.y_s - dat.X_s * par.head(p);

    double d_lse = 0.0;
    double d_lsb = 0.0;

    grad_beta.setZero();

    double neg_ll = (dat.weighted ? dat.weighted_n : n) * 0.5 * LOG2PI;
    if (score_g) score_g->setZero(dat.G, p + 2);

    for (int gi = 0; gi < dat.G; ++gi) {
        const GroupInfo& g = dat.grps[gi];
        const int m = g.size;
        const int s = g.warm_start_params;
        const double a = v_e + m * v_b;

        double S = 0.0, Q = 0.0;
        for (int j = s; j < s + m; ++j) {
            S += r[j];
            Q += r[j] * r[j];
        }

        const double vb_over_a = v_b / a;   // ∈ [0, 1]: avoids v_e*a underflow below
        const double W      = Q - vb_over_a * S * S;
        const double inv_a  = 1.0 / a;
        const double gw     = g.w;  // case weight for this group

        // --- neg_ll contribution (weighted) ---
        neg_ll += gw * (0.5 * ((m - 1) * 2.0 * lse + std::log(a)) + W / (2.0 * v_e));

        // --- gradient for β (weighted) ---
        // Use (v_b/a)/v_e instead of v_b/(v_e*a) to avoid v_e*a underflowing to 0
        // which would produce Inf, and then Inf*0 = NaN when S≈0.
        const double coeff_S = gw * (vb_over_a / v_e) * S;
        for (int j = s; j < s + m; ++j) {
            const double w_j = gw * (-r[j] / v_e) + coeff_S;
            // grad_beta -= w_j * x_j  (remember: neg_ll, so ∂neg_ll/∂β = -score)
            grad_beta -= w_j * dat.X_s.row(j).transpose();
            if (score_g) score_g->row(gi).head(p) -= w_j * dat.X_s.row(j);
        }

        // --- gradient for log σ_e (weighted) ---
        d_lse += gw * ((m - 1) + v_e * inv_a + vb_over_a * (S * S) * inv_a - W / v_e);

        // --- gradient for log σ_b (weighted) ---
        d_lsb += gw * ((m * v_b * inv_a) - vb_over_a * (S * S) * inv_a);
        if (score_g) {
            (*score_g)(gi, p) = -gw * ((m - 1) + v_e * inv_a + vb_over_a * (S * S) * inv_a - W / v_e);
            (*score_g)(gi, p + 1) = -gw * ((m * v_b * inv_a) - vb_over_a * (S * S) * inv_a);
        }
    }

    grad.head(p) = -grad_beta;
    grad[p]     = d_lse;
    grad[p + 1] = d_lsb;

    return neg_ll;
}

// Scratch-allocating wrapper for non-hot callers (score export, fisher export).
double neg_ll_and_grad(const LMMData& dat,
                       const Eigen::Ref<const Eigen::VectorXd>& par,
                       Eigen::Ref<VectorXd> grad)
{
    Eigen::VectorXd r(dat.n), gb(dat.p);
    return neg_ll_and_grad(dat, par, grad, r, gb);
}

// v1.1.0-TODO-294 plan TODO-22: the LMM's GLS pieces at `par` for the CR2 / CR3 adjustments. With
// V_g = v_e I + v_b J the marginal covariance of group g, Xw_g = V_g^(-1/2) X_g and
// resid_g = V_g^(-1/2) (y_g - X_g beta) (symmetric inverse square root, closed form for m <= 2), so
// Xw'Xw = X'V^-1 X is the GLS information of beta and Xw_i * resid_i the per-row GLS score of beta.
// Rows in dat's (group-sorted) order; unweighted.
void lmm_gls_whitened(const LMMData& dat, const Eigen::Ref<const Eigen::VectorXd>& par,
                      Eigen::MatrixXd& Xw, Eigen::VectorXd& resid) {
    const int p = dat.p;
    const double v_e = std::exp(2.0 * par[p]);
    const double v_b = std::exp(2.0 * par[p + 1]);
    const Eigen::VectorXd r = dat.y_s - dat.X_s * par.head(p);
    Xw.resize(dat.n, p);
    resid.resize(dat.n);
    for (const GroupInfo& g : dat.grps) {
        const int s = g.warm_start_params;
        if (g.size == 1) {
            const double c = 1.0 / std::sqrt(v_e + v_b);
            Xw.row(s) = c * dat.X_s.row(s);
            resid[s] = c * r[s];
        } else {
            // V^(-1/2) = a J/2 + b (I - J/2), a = (v_e + 2 v_b)^(-1/2), b = v_e^(-1/2).
            const double a = 1.0 / std::sqrt(v_e + 2.0 * v_b);
            const double b = 1.0 / std::sqrt(v_e);
            const double d = 0.5 * (a + b), o = 0.5 * (a - b);
            Xw.row(s) = d * dat.X_s.row(s) + o * dat.X_s.row(s + 1);
            Xw.row(s + 1) = o * dat.X_s.row(s) + d * dat.X_s.row(s + 1);
            resid[s] = d * r[s] + o * r[s + 1];
            resid[s + 1] = o * r[s] + d * r[s + 1];
        }
    }
}

// Stack-allocated 2×2 matrix/vector — no heap alloc for group-level temporaries.
// MaxRows=2, MaxCols=2 tells Eigen to use internal fixed storage even for dynamic size.
using SM2 = Eigen::Matrix<double, Eigen::Dynamic, Eigen::Dynamic, Eigen::ColMajor, 2, 2>;
using SV2 = Eigen::Matrix<double, Eigen::Dynamic, 1,              Eigen::ColMajor, 2, 1>;

// out = A * r for an m x m SM2 A (m <= 2) and the m doubles at r, as an explicit loop.
// out(i) = A(i,0)*r[0] + A(i,1)*r[1], the same products summed in the same order as
// Eigen's lazy small product, so results are bit-identical. Written out because GCC 16
// vectorizes the Eigen product `sv.noalias() = A * buf_r.segment(s, m)` into 2-double
// loads/stores on SV2's fixed-capacity storage and, unable to prove m <= 2, reports a
// false -Warray-bounds that R CMD check counts as a significant warning (CRAN gcc16
// check, v1.0.6-TODO-241; same false positive as v1.0.6-TODO-426).
inline void lmm_small_matvec(SV2& out, const SM2& A, const double* r) {
    const int m = static_cast<int>(A.rows());
    for (int i = 0; i < m; ++i) {
        double acc = A(i, 0) * r[0];
        for (int k = 1; k < m; ++k) acc += A(i, k) * r[k];
        out(i) = acc;
    }
}

// H(0:p-1, col) -= gw * Xg^T * sv with Xg = X.middleRows(s, m), as an explicit loop, for the
// same GCC 16 false -Warray-bounds on SV2 (v1.0.6-TODO-241). Eigen folds the scalar gw into
// the lhs of this small (lazy) product, so each entry is sum_i (gw * X(s+i, j)) * sv(i); the
// loop keeps that order, which is bit-identical (gw * dot(...) is not).
inline void lmm_sub_scaled_Xt_sv(Eigen::MatrixXd& H, int col, const Eigen::MatrixXd& X,
                                 int s, double gw, const SV2& sv) {
    const int m = static_cast<int>(sv.size());
    const int p = static_cast<int>(X.cols());
    for (int j = 0; j < p; ++j) {
        double acc = (gw * X(s, j)) * sv(0);
        for (int i = 1; i < m; ++i) acc += (gw * X(s + i, j)) * sv(i);
        H(j, col) -= acc;
    }
}

// r[0..m-1] . sv as an explicit loop (r[0]*sv(0) + r[1]*sv(1), Eigen's order for m <= 2),
// for the same GCC 16 false -Warray-bounds on SV2 (v1.0.6-TODO-241).
inline double lmm_small_dot(const double* r, const SV2& sv) {
    const int m = static_cast<int>(sv.size());
    double acc = r[0] * sv(0);
    for (int i = 1; i < m; ++i) acc += r[i] * sv(i);
    return acc;
}

// Analytical inverse of V = v_e*I + v_b*J (m×m, m ∈ {1,2}).
// For m=1: P = 1/(v_e+v_b).
// For m=2: det = v_e*(v_e+2*v_b), P_diag=(v_e+v_b)/det, P_off=-v_b/det.
inline SM2 lmm_P_analytic(int m, double v_e, double v_b) {
    SM2 P(m, m);
    if (m == 1) {
        P(0, 0) = 1.0 / (v_e + v_b);
    } else {
        const double det = v_e * (v_e + 2.0 * v_b);
        P(0,0) = P(1,1) = (v_e + v_b) / det;
        P(0,1) = P(1,0) = -v_b / det;
    }
    return P;
}

// lmm_analytic_hessian: uses preallocated scratch (buf_r: n, buf_XtA: p×max_m).
// All per-group temporaries are SM2/SV2 (stack-allocated ≤2×2) — no per-group heap alloc.
Eigen::MatrixXd lmm_analytic_hessian(const LMMData& dat,
                                     const Eigen::Ref<const Eigen::VectorXd>& par,
                                     Eigen::VectorXd& buf_r,    // scratch n
                                     Eigen::MatrixXd& buf_XtA)  // scratch p × max_m
{
    const int p = dat.p;
    const int k = (int)par.size();
    const double v_e = std::exp(2.0 * par[p]);
    const double v_b = std::exp(2.0 * par[p + 1]);

    Eigen::MatrixXd H = Eigen::MatrixXd::Zero(k, k);
    if (!std::isfinite(v_e) || !std::isfinite(v_b) || v_e < 1e-300) {
        H.setConstant(std::numeric_limits<double>::quiet_NaN());
        return H;
    }

    buf_r.noalias() = dat.y_s - dat.X_s * par.head(p);

    for (int gi = 0; gi < dat.G; ++gi) {
        const int m = dat.grps[gi].size;
        const int s = dat.grps[gi].warm_start_params;
        const double gw = dat.grps[gi].w;  // case weight for this group

        // All per-group matrices are SM2 (stack-allocated ≤2×2)
        const SM2 P = lmm_P_analytic(m, v_e, v_b);

        // Derivative matrices w.r.t. log σ_e and log σ_b
        SM2 dV_e(m, m); dV_e  = 2.0 * v_e * SM2::Identity(m, m);
        SM2 dV_b(m, m); dV_b.setConstant(2.0 * v_b);  // 2*v_b*J (J = all-ones)
        SM2 d2V_ee(m, m); d2V_ee = 4.0 * v_e * SM2::Identity(m, m);
        SM2 d2V_bb(m, m); d2V_bb.setConstant(4.0 * v_b);
        SM2 d2V_zero(m, m); d2V_zero.setZero();

        // dP/d(log σ) = -P * dV * P
        // dP_e = -2*v_e * P²
        SM2 tmp(m, m), dP_e(m, m), dP_b(m, m);
        tmp.noalias() = P * P;
        dP_e = (-2.0 * v_e) * tmp;

        // dP_b = -2*v_b * P * J * P  (P*J: row i = row_sum_of_P[i] broadcast across cols)
        SM2 PJ(m, m);
        for (int i = 0; i < m; ++i) PJ.row(i).setConstant(P.row(i).sum());
        tmp.noalias() = PJ * P;
        dP_b = (-2.0 * v_b) * tmp;

        // β-β block: gw * Xg^T * P * Xg  (buf_XtA reused, no Xg copy)
        // Built column by column as sum_i P(i,j) * Xg.row(i)^T rather than as the product
        // Xg^T * P: GCC 16 at -O3 vectorizes that product into 2-double loads from P's
        // inline storage and, unable to prove m <= 2, reports a false -Warray-bounds that
        // R CMD check counts as a significant warning (CRAN gcc16 check, v1.0.6-TODO-233).
        for (int j = 0; j < m; ++j) {
            buf_XtA.col(j).noalias() = P(0, j) * dat.X_s.row(s).transpose();
            for (int i = 1; i < m; ++i)
                buf_XtA.col(j).noalias() += P(i, j) * dat.X_s.row(s + i).transpose();
        }
        H.topLeftCorner(p, p).noalias() += gw * (buf_XtA.leftCols(m) * dat.X_s.middleRows(s, m));

        // β-σ blocks: -gw * Xg^T * dP_a * rg  (SV2 on stack, no rg copy)
        SV2 sv(m);
        lmm_small_matvec(sv, dP_e, buf_r.data() + s);
        // The dP_e term goes in column p (beta-log sigma_e). Before v1.0.6-TODO-242 it was written
        // with `H.topRightCorner(p, 1)`, which is the LAST column (log sigma_b), so the beta-log sigma_e
        // column stayed 0 and the beta-log sigma_b column carried the wrong term. On the sigma_b = 0
        // boundary that made H indefinite and the Wald SE collapse (owner ruling 2026-12-15,
        // DECISION-v1.0.6-TODO-241 (a); checked against a numerical Hessian).
        lmm_sub_scaled_Xt_sv(H, p, dat.X_s, s, gw, sv);
        lmm_small_matvec(sv, dP_b, buf_r.data() + s);
        lmm_sub_scaled_Xt_sv(H, p + 1, dat.X_s, s, gw, sv);

        // σ-σ block: loop (a,b) ∈ {(e,e),(e,b),(b,b)}
        const SM2* dV_arr[2]  = {&dV_e,   &dV_b};
        const SM2* dP_arr[2]  = {&dP_e,   &dP_b};
        const SM2* d2V_arr[2][2] = {{&d2V_ee, &d2V_zero}, {&d2V_zero, &d2V_bb}};

        SM2 term(m, m), tmp2(m, m), tmp3(m, m);
        for (int a = 0; a < 2; ++a) {
            for (int b = a; b < 2; ++b) {
                tmp2.noalias() = *dP_arr[a] * *dV_arr[b];    // dP[a]*dV[b]
                tmp3.noalias() = P * *d2V_arr[a][b];          // P*d2V[a][b]
                const double h_tr = 0.5 * (tmp2 + tmp3).trace();

                // term = dP[a]*dV[b]*P + P*d2V[a][b]*P + P*dV[b]*dP[a]
                term.noalias()  = tmp2 * P;
                term.noalias() += tmp3 * P;
                tmp.noalias()   = P * *dV_arr[b];
                term.noalias() += tmp * *dP_arr[a];

                lmm_small_matvec(sv, term, buf_r.data() + s);
                const double h_ab = h_tr - 0.5 * lmm_small_dot(buf_r.data() + s, sv);
                H(p + a, p + b) += gw * h_ab;
                if (a != b) H(p + b, p + a) += gw * h_ab;
            }
        }
    }

    H.bottomLeftCorner(2, p) = H.topRightCorner(p, 2).transpose();
    return (H + H.transpose()) / 2.0;
}

// ── Wrapper satisfying LBFGSpp operator() signature ─────────────────────────
class GaussianLMMObjective {
public:
    const LMMData& dat;

private:
    static int max_grp_size(const LMMData& d) {
        int mm = 1;
        for (const auto& g : d.grps) mm = std::max(mm, g.size);
        return mm;
    }

    Eigen::VectorXd m_r;        // scratch n  — reused across operator() and hessian()
    Eigen::VectorXd m_grad_beta; // scratch p  — reused across operator() calls
    Eigen::MatrixXd m_buf_XtA;  // scratch p × max_m — reused in hessian()

public:
    explicit GaussianLMMObjective(const LMMData& d)
        : dat(d),
          m_r(d.n),
          m_grad_beta(d.p),
          m_buf_XtA(d.p, max_grp_size(d)) {}

    double operator()(const Eigen::VectorXd& par, Eigen::VectorXd& grad) {
        if ((int)grad.size() != dat.p + 2) grad.resize(dat.p + 2);
        double nll = neg_ll_and_grad(dat, par, grad, m_r, m_grad_beta);
        if (!std::isfinite(nll) || nll >= 1e299) {
            grad.setZero();
            return 1e300;
        }
        return nll;
    }

    Eigen::MatrixXd hessian(const Eigen::VectorXd& par) {
        return lmm_analytic_hessian(dat, par, m_r, m_buf_XtA);
    }
};

// ── Hessian of neg_ll (for Fisher info / vcov) ─────────────────────────────
Eigen::MatrixXd lmm_fisher_hessian(const LMMData& dat,
                                   const Eigen::Ref<const Eigen::VectorXd>& par,
                                   double h_rel = 1e-4)
{
    (void)h_rel;
    // Non-hot path: allocate scratch locally
    Eigen::VectorXd buf_r(dat.n);
    int mm = 1;
    for (const auto& g : dat.grps) mm = std::max(mm, g.size);
    Eigen::MatrixXd buf_XtA(dat.p, mm);
    return lmm_analytic_hessian(dat, par, buf_r, buf_XtA);
}

// ── Starting values: OLS β, residual-based σ_e, σ_b = σ_e/2 ─────────────────
Eigen::VectorXd make_start(const LMMData& dat)
{
    const int p = dat.p;
    // OLS: β = (X^T X)^{-1} X^T y
    Eigen::MatrixXd XtX = dat.X_s.transpose() * dat.X_s;
    Eigen::VectorXd Xty = dat.X_s.transpose() * dat.y_s;
    Eigen::VectorXd beta = XtX.ldlt().solve(Xty);

    // Residual SD
    Eigen::VectorXd res = dat.y_s - dat.X_s * beta;
    double sigma2_e = res.squaredNorm() / std::max(dat.n - p, 1);
    double sigma_e  = std::sqrt(std::max(sigma2_e, 1e-8));

    Eigen::VectorXd warm_start_params(p + 2);
    warm_start_params.head(p)   = beta;
    warm_start_params[p]     = std::log(sigma_e);        // log σ_e
    warm_start_params[p + 1] = std::log(sigma_e * 0.5);  // log σ_b ≈ σ_e/2
    return warm_start_params;
}

} // anonymous namespace

static std::vector<int> remap_lmm_group_ids(const int* labels, int n) {
    std::vector<int> groups(n);
    std::vector<int> unique_ids(labels, labels + n);
    std::sort(unique_ids.begin(), unique_ids.end());
    unique_ids.erase(std::unique(unique_ids.begin(), unique_ids.end()), unique_ids.end());
    for (int i = 0; i < n; ++i) {
        groups[i] = static_cast<int>(std::lower_bound(unique_ids.begin(), unique_ids.end(), labels[i]) - unique_ids.begin());
    }
    return groups;
}

// Portable core. Unlike the R wrapper below, "b" here is a plain (unnamed)
// Eigen::VectorXd -- R's b_r carries a names() attribute (b0, b1, ...,
// log_sigma_e, log_sigma_b) that has no ResultMap equivalent; the Python
// caller indexes positionally instead (same convention every other bound
// kernel already uses).
edi::ResultMap fast_gaussian_lmm_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXi>& group_id,
    std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
    std::optional<Eigen::VectorXd> warm_start_beta = std::nullopt,
    bool estimate_only = false,
    int maxit = 300,
    double eps_g = 1e-6,
    std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
    std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
    std::string optimization_alg = "lbfgs",
    std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt,
    std::optional<Eigen::VectorXd> weights = std::nullopt
) {
    const int n = (int)y.size(), p = (int)X.cols();
    if (warm_start_beta.has_value() && warm_start_beta->size() != p && warm_start_beta->size() != p + 2)
        throw std::invalid_argument("warm_start_beta must have length ncol(X) or ncol(X) + 2");

    const auto gid = remap_lmm_group_ids(group_id.data(), n);

    std::vector<double> w_vec;
    if (weights.has_value()) {
        w_vec.assign(weights->data(), weights->data() + weights->size());
    }
    LMMData dat(y, X, gid, w_vec);
    GaussianLMMObjective obj(dat);

    Eigen::VectorXd par = make_start(dat);
    if (warm_start_params.has_value()) {
        const Eigen::VectorXd& sp = *warm_start_params;
        if (sp.size() != p + 2)
            throw std::invalid_argument("warm_start_params must have length ncol(X) + 2");
        if (!sp.allFinite())
            throw std::invalid_argument("warm_start_params must contain only finite values");
        par = sp;
    } else if (warm_start_beta.has_value()) {
        const Eigen::VectorXd& sb = *warm_start_beta;
        if (sb.size() == p + 2) {
            par = sb;
        } else if (sb.size() == p) {
            par.head(p) = sb;
        }
    }
    FixedParamSpec fixed_spec = make_fixed_param_spec(p + 2, fixed_idx, fixed_values);

    Eigen::MatrixXd info_start;
    const Eigen::MatrixXd* info_start_ptr = nullptr;
    if (warm_start_fisher_info.has_value()) {
        info_start = *warm_start_fisher_info;
        if (info_start.rows() != p + 2 || info_start.cols() != p + 2)
            throw std::invalid_argument("warm_start_fisher_info must be square with ncol(X) + 2 rows");
        if (!info_start.allFinite())
            throw std::invalid_argument("warm_start_fisher_info must contain only finite values");
        info_start_ptr = &info_start;
    }

    double neg_ll = 1e300;
    int niter = maxit;
    bool converged = false;
    bool hit_iteration_cap = false;
    double gradient_norm = std::numeric_limits<double>::quiet_NaN();
    try {
        LikelihoodFitResult fit = optimize_fixed_likelihood(obj, par, fixed_spec, maxit, eps_g, optimization_alg, "lbfgs", 0, info_start_ptr);
        par = fit.params;
        neg_ll = fit.value;
        niter = fit.niter;
        converged = std::isfinite(neg_ll) && fit.converged;
        // Same isfinite(neg_ll) gate as converged: a non-finite objective is
        // a distinct failure, not "ran out of iterations"
        // (optimizer_diagnostics_report.md TODO-4).
        hit_iteration_cap = std::isfinite(neg_ll) && fit.hit_iteration_cap;
        gradient_norm = fit.gradient_norm;
    } catch (...) {
        converged = false;
        hit_iteration_cap = false;
    }

    if (estimate_only) {
        return edi::ResultMap()
            .set("b", par)
            .set("ssq_b_T", std::numeric_limits<double>::quiet_NaN())
            .set("neg_loglik", neg_ll)
            .set("converged", converged)
            .set("niter", niter)
            .set("hit_iteration_cap", hit_iteration_cap)
            .set("gradient_norm", gradient_norm);
    }

    Eigen::MatrixXd H = obj.hessian(par);
    Eigen::MatrixXd H_free = subset_matrix(H, fixed_spec.free_idx, fixed_spec.free_idx);
    Eigen::LDLT<Eigen::MatrixXd> ldlt(H_free);

    double ssq_b_T = std::numeric_limits<double>::quiet_NaN();
    Eigen::MatrixXd vcov_r = Eigen::MatrixXd::Constant(p + 2, p + 2, std::numeric_limits<double>::quiet_NaN());

    if (ldlt.info() == Eigen::Success) {
        Eigen::MatrixXd V_free = ldlt.solve(Eigen::MatrixXd::Identity(H_free.rows(), H_free.cols()));
        Eigen::MatrixXd V = expand_free_covariance(p + 2, fixed_spec, V_free, true);
        if (V.allFinite()) {
            ssq_b_T = V(1, 1);
            vcov_r = V;
        }
    }

    return edi::ResultMap()
        .set("b", par)
        .set("params", par)
        .set("ssq_b_T", ssq_b_T)
        .set("vcov", vcov_r)
        .set("neg_loglik", neg_ll)
        .set("converged", converged)
        .set("niter", niter)
        .set("hit_iteration_cap", hit_iteration_cap)
        .set("gradient_norm", gradient_norm)
        .set("fisher_information", H);
}

#ifndef EDI_CORE_ONLY
// ── R-exported: fit Gaussian LMM ─────────────────────────────────────────────
// X_r: n x p, intercept in col 0, treatment in col 1
// group_id_r: 1-based group IDs (length n)
// weights: per-obs case weights (NULL = uniform)
// [[Rcpp::export]]
List fast_gaussian_lmm_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, Rcpp::Nullable<Rcpp::NumericVector> warm_start_params = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> warm_start_beta = R_NilValue, bool  estimate_only = false, int   maxit  = 300, double eps_g = 1e-6, Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue, std::string optimization_alg = "lbfgs", Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue, Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());


    const int p = (int)X_r.cols();

    edi::ResultMap res = fast_gaussian_lmm_internal(
        X_r, y_r_vec_coerced, group_id_r,
        nullable_to_optional<Eigen::VectorXd>(warm_start_params),
        nullable_to_optional<Eigen::VectorXd>(warm_start_beta),
        estimate_only, maxit, eps_g,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values),
        optimization_alg,
        nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info),
        nullable_to_optional<Eigen::VectorXd>(weights));

    const Eigen::VectorXd& par = *res.get_if<Eigen::VectorXd>("b");

    // Return par names: β[0..p-1], log_sigma_e, log_sigma_b
    NumericVector b_r(p + 2);
    for (int i = 0; i < p + 2; ++i) b_r[i] = par[i];
    CharacterVector b_names(p + 2);
    for (int i = 0; i < p; ++i) b_names[i] = "b" + std::to_string(i);
    b_names[p]   = "log_sigma_e";
    b_names[p+1] = "log_sigma_b";
    b_r.names() = b_names;

    List out = edi::to_rcpp_list(res);
    out["b"] = b_r;
    if (out.containsElementNamed("params")) out["params"] = b_r;
    return out;
}

// ── Shared input handling for the GLS / score / Fisher exports (v1.0.7-TODO-54) ──
// Coerces y, checks dimensions, remaps group ids to 0-based contiguous ids and
// builds the sorted LMMData.
static LMMData build_lmm_data(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
	NumericVector y_r_r_coerced(y_r); Eigen::Map<const Eigen::VectorXd> y_r_vec_coerced(y_r_r_coerced.begin(), y_r_r_coerced.size());
	if (X_r.rows() != y_r_vec_coerced.size() || X_r.rows() != group_id_r.size()) {
		Rcpp::stop("Dimension mismatch: X_r has %d rows, y_r has %d elements, group_id_r has %d elements",
		           X_r.rows(), y_r_vec_coerced.size(), group_id_r.size());
	}
    const int n = y_r_vec_coerced.size();
    const auto gid = remap_lmm_group_ids(group_id_r.data(), n);
    std::vector<double> w_vec;
    if (weights.isNotNull()) {
        NumericVector wts(weights);
        w_vec.assign(wts.begin(), wts.end());
    }
    return LMMData(y_r_vec_coerced, X_r, gid, w_vec);
}

// ── R-exported: GLS estimator with fixed variance components ─────────────────
// Given fixed log_sigma_e and log_sigma_b (from a prior full fit), solve for
// beta via GLS without any L-BFGS optimization.  ~100x faster than full MLE.
// Valid for permutation tests (VC fixed at null-fit MLE — exact test by
// exchangeability) and for non-studentized bootstrap (VC approximated).
//
// GLS normal equations with V_g = v_e*I + v_b*J:
//   A     = sum_g gw * [ X_g'X_g - c_g * sx_g sx_g' ]   (common 1/v_e factor dropped; it cancels in A^{-1} b)
//   b_rhs = sum_g gw * [ X_g'y_g - c_g * sx_g sy_g  ]
// where a_g = v_e + m_g*v_b,  c_g = v_b/a_g,
//       sx_g = X_g'1_m,  sy_g = 1_m'y_g.
// Refs: v1.1.0-TODO-294 plan TODO-22
//' Cluster Sandwich Parts of the Random-Intercept Gaussian LMM (C++)
//'
//' The pieces of the cluster sandwich of the marginal (ML) likelihood of \code{fast_gaussian_lmm_cpp()} at
//' \code{par}: one score row per group over (beta, log sigma_e, log sigma_b) (written by the kernel's own
//' gradient loop), the observed information (the kernel's analytic Hessian, as the fit's
//' \code{fisher_information}) and its inverse; log sigma_b is held at its estimate when
//' |log sigma_b| >= 5 or when the full information is not positive definite. For CR2 / CR3 on the fixed
//' effects it also returns the GLS pieces: \code{Xw} = V_g^(-1/2) X_g and \code{resid_working} =
//' V_g^(-1/2) (y_g - X_g beta) per row (symmetric inverse square root of the group's marginal covariance
//' v_e I + v_b J), \code{bread_gls} = (Xw'Xw)^(-1) = (X'V^(-1)X)^(-1), \code{row_cluster_ids} and
//' \code{row_order} (1-based input row of each Xw row; rows are grouped by cluster), and \code{theta}
//' (v_e + v_b per row) and \code{theta_rho} (v_b / (v_e + v_b)), the exchangeable marginal covariance that
//' \code{hc_meat_cpp(type = "CR2b", theta = , theta_rho = )} takes (= \code{clubSandwich::vcovCR()}'s CR2
//' on the equivalent \code{lme4::lmer} fit; \code{"CR2a"} is the symmetric-whitening form).
//'
//' @param X_r,y_r,group_id_r As in \code{fast_gaussian_lmm_cpp()} (unweighted).
//' @param par \code{c(beta, log_sigma_e, log_sigma_b)}.
//' @return A list as \code{fast_ordinal_clmm_sandwich_parts_cpp()} (\code{model = "gaussian_lmm"}) plus
//'   \code{Xw}, \code{resid_working}, \code{bread_gls}, \code{theta}, \code{theta_rho},
//'   \code{row_cluster_ids}, \code{row_order}.
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List gaussian_lmm_cluster_sandwich_parts_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, const Eigen::Map<Eigen::VectorXd>& par) {
    NumericVector y_rc(y_r);
    Eigen::Map<const Eigen::VectorXd> y(y_rc.begin(), y_rc.size());
    const int n = (int)X_r.rows(), p = (int)X_r.cols();
    if (y.size() != n || group_id_r.size() != n) Rcpp::stop("X_r, y_r and group_id_r must have one entry per row");
    if (par.size() != p + 2) Rcpp::stop("par must have length ncol(X_r) + 2");
    edi::ResultMap res;
    try {
        const auto gid = remap_lmm_group_ids(group_id_r.data(), n);
        LMMData dat(y, X_r, gid);
        Eigen::VectorXd grad(p + 2), r(dat.n), gb(dat.p);
        Eigen::MatrixXd score_g;
        neg_ll_and_grad(dat, par, grad, r, gb, &score_g);
        const Eigen::MatrixXd H = lmm_fisher_hessian(dat, par);
        res = glmm_sandwich::cluster_sandwich_parts("gaussian_lmm", score_g, H,
            glmm_sandwich::log_variance_at_boundary(par[p + 1]),
            glmm_sandwich::sorted_unique_ids(group_id_r, n));
        Eigen::MatrixXd Xw;
        Eigen::VectorXd resid;
        lmm_gls_whitened(dat, par, Xw, resid);
        Eigen::MatrixXd bread_gls;
        if (!glmm_sandwich::symmetric_pd_inverse(Xw.transpose() * Xw, bread_gls))
            bread_gls = Eigen::MatrixXd::Constant(p, p, std::numeric_limits<double>::quiet_NaN());
        // The same stable sort by id that LMMData applies.
        std::vector<int> ord(n);
        std::iota(ord.begin(), ord.end(), 0);
        std::stable_sort(ord.begin(), ord.end(), [&](int a, int b) { return gid[a] < gid[b]; });
        Eigen::VectorXd row_ids(n), row_order(n);
        for (int i = 0; i < n; ++i) { row_ids[i] = group_id_r[ord[i]]; row_order[i] = ord[i] + 1.0; }
        // V_g = (v_e + v_b) R(rho), R exchangeable with rho = v_b / (v_e + v_b): the engine's CR2b Theta_g
        // (hc_meat_cpp(theta = , theta_rho = )), which is clubSandwich::vcovCR()'s CR2 on lme4::lmer.
        const double v_e = std::exp(2.0 * par[p]), v_b = std::exp(2.0 * par[p + 1]);
        res.set("Xw", Xw).set("resid_working", resid).set("bread_gls", bread_gls)
           .set("theta", Eigen::VectorXd::Constant(n, v_e + v_b)).set("theta_rho", v_b / (v_e + v_b))
           .set("row_cluster_ids", row_ids).set("row_order", row_order);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

// [[Rcpp::export]]
Rcpp::NumericVector fast_gaussian_lmm_gls_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, double log_sigma_e, double log_sigma_b, Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
    const int p = X_r.cols();
    const auto dat = build_lmm_data(X_r, y_r, group_id_r, weights);

    const double v_e = std::exp(2.0 * log_sigma_e);
    const double v_b = std::exp(2.0 * log_sigma_b);
    if (!std::isfinite(v_e) || !std::isfinite(v_b) || v_e < 1e-300)
        return Rcpp::NumericVector(p, NA_REAL);

    Eigen::MatrixXd A     = Eigen::MatrixXd::Zero(p, p);
    Eigen::VectorXd b_rhs = Eigen::VectorXd::Zero(p);
    Eigen::VectorXd sx(p);

    for (int gi = 0; gi < dat.G; ++gi) {
        const GroupInfo& g = dat.grps[gi];
        const int m = g.size, s = g.warm_start_params;
        const double gw = g.w;
        const double a_g = v_e + m * v_b;
        const double c_g = v_b / a_g;

        sx.noalias() = dat.X_s.middleRows(s, m).colwise().sum().transpose();
        const double sy = dat.y_s.segment(s, m).sum();

        A.noalias()     += gw * (dat.X_s.middleRows(s, m).transpose() * dat.X_s.middleRows(s, m)
                                 - c_g * (sx * sx.transpose()));
        b_rhs.noalias() += gw * (dat.X_s.middleRows(s, m).transpose() * dat.y_s.segment(s, m)
                                 - c_g * (sx * sy));
    }

    Eigen::LDLT<Eigen::MatrixXd> ldlt(A);
    if (ldlt.info() != Eigen::Success)
        return Rcpp::NumericVector(p, NA_REAL);
    Eigen::VectorXd beta = ldlt.solve(b_rhs);

    NumericVector result(p);
    CharacterVector names(p);
    for (int i = 0; i < p; ++i) {
        if (!std::isfinite(beta[i])) return Rcpp::NumericVector(p, NA_REAL);
        result[i] = beta[i];
        names[i]  = "b" + std::to_string(i);
    }
    result.names() = names;
    return result;
}

// ── R-exported: score (gradient of log_lik) at arbitrary par ─────────────────
// [[Rcpp::export]]
NumericVector get_gaussian_lmm_score_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, const Eigen::Map<Eigen::VectorXd>& par) {
    LMMData dat = build_lmm_data(X_r, y_r, group_id_r);
    const int k = X_r.cols() + 2;  // p betas + log_sigma_e + log_sigma_b
    if (par.size() != k) {
        return NumericVector(k, NA_REAL);
    }
    Eigen::VectorXd grad = Eigen::VectorXd::Zero(k);
    neg_ll_and_grad(dat, par, grad);
    // score = -grad of neg_ll
    Eigen::VectorXd score = -grad;
    // Safety net: if any component is non-finite, return all-NA.
    for (int i = 0; i < k; ++i) {
        if (!std::isfinite(score[i])) {
            return NumericVector(k, NA_REAL);
        }
    }
    return wrap(score);
}

// ── R-exported: observed Fisher information (Hessian of neg_ll) at par ───────
// [[Rcpp::export]]
NumericMatrix get_gaussian_lmm_fisher_cpp(const Eigen::Map<Eigen::MatrixXd>& X_r, SEXP y_r, const Eigen::Map<Eigen::VectorXi>& group_id_r, const Eigen::Map<Eigen::VectorXd>& par, double h_rel = 1e-4) {
    LMMData dat = build_lmm_data(X_r, y_r, group_id_r);
    Eigen::MatrixXd H = lmm_fisher_hessian(dat, par, h_rel);
    return wrap(H);
}
#endif // EDI_CORE_ONLY
