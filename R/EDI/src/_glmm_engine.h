#ifndef EDI_GLMM_ENGINE_H
#define EDI_GLMM_ENGINE_H

// See fast_gamma_functions.h for the EDI_CORE_ONLY convention this follows.
#ifdef EDI_CORE_ONLY
#include <Eigen/Dense>
#else
#include <RcppEigen.h>
#endif
#include <vector>
#include <numeric>
#include <algorithm>
#include <cmath>
#include <limits>
// _helper_functions.h is the Rcpp-glue wrapper (always pulls in RcppEigen.h);
// under EDI_CORE_ONLY, go straight to the portable core it wraps instead, so
// this file never transitively re-introduces the Rcpp dependency it just
// guarded out above.
#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#else
#include "_helper_functions.h"
#endif
#include "glmm_cluster_sandwich_parts.h"

namespace glmm {

struct GHRule {
    Eigen::VectorXd nodes;
    Eigen::VectorXd log_norm_weights;
};

inline GHRule gauss_hermite_rule(int n) {
    Eigen::MatrixXd J = Eigen::MatrixXd::Zero(n, n);
    for (int i = 0; i < n - 1; ++i) {
        const double v = std::sqrt((i + 1.0) / 2.0);
        J(i, i + 1) = v;
        J(i + 1, i) = v;
    }
    Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(J);
    GHRule rule;
    rule.nodes = es.eigenvalues();
    rule.log_norm_weights = (std::sqrt(M_PI) * es.eigenvectors().row(0).array().square()).log()
                            - 0.5 * std::log(M_PI);
    return rule;
}

// The same rule with every weight accurate to rounding in relative terms (v1.1.0-TODO-324). The
// eigenvector weights above are accurate only in absolute terms: an outer node's true weight can be
// 1e-80 while the eigenvector gives ~1e-17. The plain rule barely notices (the integrand is small out
// there too), but the adaptive rule multiplies each weight by exp(x_k^2), so it needs this one. The
// Golub-Welsch nodes are refined by two Newton steps on the orthonormal Hermite polynomial p_n, and
// w_k = 1 / (n p_{n-1}(x_k)^2) (Christoffel-Darboux), all from the three-term recurrence
// p_{j+1} = x sqrt(2 / (j + 1)) p_j - sqrt(j / (j + 1)) p_{j-1}, p_0 = pi^(-1/4). No overflow for n <= 300.
inline GHRule gauss_hermite_rule_accurate(int n) {
    GHRule rule = gauss_hermite_rule(n);
    if (n < 2) return rule;
    auto eval = [n](double x, double& pn, double& pn1) {
        double pm1 = 0.0, p = std::pow(M_PI, -0.25);
        for (int j = 0; j < n; ++j) {
            const double next = x * std::sqrt(2.0 / (j + 1.0)) * p - std::sqrt(j / (j + 1.0)) * pm1;
            pm1 = p;
            p = next;
        }
        pn = p;     // p_n(x)
        pn1 = pm1;  // p_{n-1}(x)
    };
    for (int k = 0; k < n; ++k) {
        double x = rule.nodes[k], pn, pn1;
        for (int it = 0; it < 2; ++it) {
            eval(x, pn, pn1);
            const double d = std::sqrt(2.0 * n) * pn1;
            if (d != 0.0 && std::isfinite(pn / d)) x -= pn / d;
        }
        eval(x, pn, pn1);
        rule.nodes[k] = x;
        rule.log_norm_weights[k] = -std::log((double)n) - 2.0 * std::log(std::abs(pn1)) - 0.5 * std::log(M_PI);
    }
    return rule;
}

// Soft quadratic barrier on |log_sigma| beyond `center` (value, gradient,
// Hessian). Shared by the Poisson and hurdle-Poisson GLMM kernels, which used
// to carry byte-identical per-file copies (v1.0.7-TODO-54).
inline double soft_barrier(double log_sigma, double center = 5.0, double scale = 10.0) {
    const double d = std::abs(log_sigma) - center;
    if (d <= 0.0) return 0.0;
    return scale * d * d;
}

inline double soft_barrier_grad(double log_sigma, double center = 5.0, double scale = 10.0) {
    const double d = std::abs(log_sigma) - center;
    if (d <= 0.0) return 0.0;
    return 2.0 * scale * d * (log_sigma > 0 ? 1.0 : -1.0);
}

inline double soft_barrier_hessian(double log_sigma, double center = 5.0, double scale = 10.0) {
    const double d = std::abs(log_sigma) - center;
    if (d <= 0.0) return 0.0;
    return 2.0 * scale;
}

inline double log_sum_exp(const Eigen::VectorXd& x) {
    const double m = x.maxCoeff();
    if (!std::isfinite(m)) return m;
    return m + std::log((x.array() - m).exp().sum());
}

// Fused log_sum_exp + posterior weights: computes lse(x) and fills
// weights[k] = exp(x[k] - lse) in a single pass — avoids recomputing
// exp(x[k] - lse) separately in the gradient accumulation loop.
inline double log_sum_exp_and_weights(const Eigen::VectorXd& x, Eigen::VectorXd& weights) {
    const double m = x.maxCoeff();
    if (!std::isfinite(m)) { weights.setZero(); return m; }
    weights = (x.array() - m).exp();
    const double S = weights.sum();
    weights /= S;
    return m + std::log(S);
}

// Adaptive Gauss-Hermite centring (v1.1.0-TODO-324): the mode of a cluster's strictly concave log
// posterior h(u) = sum_i log f(y_i | eta_i + u) + log phi(u; 0, sigma^2), by Newton's method from u = 0
// with step halving. `log_post(u, h, d1, d2)` fills h(u) and its first two derivatives. On return `mu`
// is the mode and `scale` = (-h''(mu))^(-1/2), the quadrature scale (`fallback_scale`, normally sigma,
// when h'' is not negative and finite). Starting from 0 every time keeps the result independent of
// the evaluation history.
template <typename LogPost>
inline void adaptive_gh_centre(LogPost&& log_post, double fallback_scale, double& mu, double& scale) {
    double u = 0.0, h, d1, d2;
    log_post(u, h, d1, d2);
    for (int it = 0; it < 100; ++it) {
        if (!(std::abs(d1) > 1e-12 * std::max(1.0, std::abs(d2)))) break;
        const double step = -d1 / d2;
        double un = u, hn = h, d1n = d1, d2n = d2;
        bool moved = false;
        double t = 1.0;
        for (int ls = 0; ls < 60; ++ls, t *= 0.5) {
            un = u + t * step;
            log_post(un, hn, d1n, d2n);
            if (std::isfinite(hn) && hn >= h - 1e-13 * std::max(1.0, std::abs(h))) { moved = true; break; }
        }
        if (!moved || un == u) break;
        u = un; h = hn; d1 = d1n; d2 = d2n;
    }
    mu = std::isfinite(u) ? u : 0.0;
    scale = (std::isfinite(d2) && d2 < 0.0) ? 1.0 / std::sqrt(-d2) : fallback_scale;
}

// Third derivative in eta of the zero-truncated Poisson log density y eta - lam - log(1 - exp(-lam)),
// lam = exp(eta) (v1.1.0-TODO-324: the adaptive rule's scale depends on it). With q = 1 - exp(-lam) and
// N = lam q - lam^2 exp(-lam): d3 = -lam (N' q - 2 N exp(-lam)) / q^3, N' = q - lam exp(-lam) + lam^2 exp(-lam);
// a series for small lam (where N cancels) and the Poisson limit -lam for large lam.
inline double ztpoisson_d3(double lam) {
    if (lam > 30.0) return -lam;
    if (lam < 1e-3) return -lam * (0.5 + lam / 3.0 - lam * lam * lam / 45.0);
    const double e = std::exp(-lam);
    const double q = -std::expm1(-lam);
    const double N = lam * q - lam * lam * e;
    const double Np = q - lam * e + lam * lam * e;
    return -lam * (Np * q - 2.0 * N * e) / (q * q * q);
}

// Derivatives of the adaptive rule's centre and scale with respect to the parameters (v1.1.0-TODO-324).
// At the mode, h_u(mu) = 0 with h_uu = H < 0 and s = (-H)^(-1/2); for a parameter t,
//   dmu/dt = -h_ut / H,   ds/dt = s^3 / 2 * (h_uut + h_uuu dmu/dt).
// Inputs are the parameter-gradients h_ut and h_uut (length q), h_uuu, H and s; outputs dmu and ds.
inline void adaptive_gh_centre_derivatives(const Eigen::Ref<const Eigen::VectorXd>& h_ut,
                                           const Eigen::Ref<const Eigen::VectorXd>& h_uut,
                                           double h_uuu, double H, double s,
                                           Eigen::Ref<Eigen::VectorXd> dmu, Eigen::Ref<Eigen::VectorXd> ds) {
    dmu = -h_ut / H;
    ds = (0.5 * s * s * s) * (h_uut + h_uuu * dmu);
}

// DECISION-v1.1.0-TODO-321c: case weights in every native random-effect kernel multiply each
// cluster's integrated log-likelihood, w_g * log int prod_i f(y_gi | u) phi(u) du (outside the
// integral), so an integer weight equals replicating the whole cluster and a zero weight equals
// dropping it. (glmmTMB and ordinal::clmm instead raise each row's density to its weight inside the
// integral; the two agree only when the random-effect variance is zero.) Kernels take row-level
// weights; the one rule mapping them to cluster weights, shared by all of them: rows of weight 0 are
// removed first, and a cluster's weight is the MEAN of its remaining rows' weights. Every EDI caller
// passes weights that are constant within a cluster (Bayesian-bootstrap weights are drawn per
// matched pair and per reservoir singleton, each its own cluster), where the mean is that common
// weight. `w_sorted` holds the kept rows' weights in the sorted (cluster-contiguous) row order.
inline std::vector<double> cluster_case_weights(const double* w_sorted,
                                                const std::vector<int>& grp_start,
                                                const std::vector<int>& grp_size) {
    std::vector<double> out(grp_start.size(), 0.0);
    for (std::size_t g = 0; g < grp_start.size(); ++g) {
        double acc = 0.0;
        for (int r = 0; r < grp_size[g]; ++r) acc += w_sorted[grp_start[g] + r];
        out[g] = grp_size[g] > 0 ? acc / grp_size[g] : 0.0;
    }
    return out;
}

struct GLMMData {
    Eigen::MatrixXd X_s;
    Eigen::VectorXd y_s;
    // Optional case weights (DECISION-v1.1.0-TODO-321c): each cluster's integrated log-likelihood
    // is multiplied by its cluster weight, w_g * log int prod_i f(y_gi | u) phi(u) du (outside the
    // integral), so integer weights equal replicating whole clusters. Row weights map to cluster
    // weights by cluster_case_weights() below: zero-weight rows are dropped and a cluster's weight is
    // the mean of its remaining rows' weights. grp_w is empty (and `weighted` false) when unweighted,
    // which keeps the unweighted objective bit-identical.
    std::vector<double> grp_w;
    bool weighted = false;
    std::vector<int> grp_start, grp_size;
    int n, p, G;
    GHRule gh;
    // v1.0.7-TODO-177: relative-accuracy weights for the adaptive rule GLMMObjective uses on groups larger than 2.
    GHRule gh_acc;
    double max_abs_log_sigma;

    GLMMData(const Eigen::MatrixXd& X, 
             const Eigen::VectorXd& y, 
             const std::vector<int>& gid,
             int n_gh, double max_abs_log_sigma_,
             const Eigen::VectorXd* row_weights = nullptr)
        : n(X.rows()), p(X.cols()), gh(gauss_hermite_rule(n_gh)), gh_acc(gauss_hermite_rule_accurate(n_gh)), max_abs_log_sigma(max_abs_log_sigma_) {
        
        std::vector<int> ord(n);
        std::iota(ord.begin(), ord.end(), 0);
        std::stable_sort(ord.begin(), ord.end(), [&](int a, int b){ return gid[a] < gid[b]; });
        weighted = row_weights != nullptr && row_weights->size() == n;
        std::vector<double> w_sorted;
        if (weighted) {
            // Zero-weight rows leave the fit (a zero-weight cluster == dropping the cluster).
            ord.erase(std::remove_if(ord.begin(), ord.end(),
                [&](int i){ return !((*row_weights)[i] > 0.0); }), ord.end());
            n = static_cast<int>(ord.size());
            w_sorted.resize(n);
            for (int i = 0; i < n; ++i) w_sorted[i] = (*row_weights)[ord[i]];
        }

        X_s.resize(n, p);
        y_s.resize(n);
        for(int i = 0; i < n; ++i) {
            X_s.row(i) = X.row(ord[i]);
            y_s[i] = y[ord[i]];
        }

        int prev = -1;
        for(int i = 0; i < n; ++i) {
            if(gid[ord[i]] != prev) {
                grp_start.push_back(i);
                grp_size.push_back(1);
                prev = gid[ord[i]];
            } else {
                grp_size.back()++;
            }
        }
        G = static_cast<int>(grp_start.size());
        if (weighted) grp_w = cluster_case_weights(w_sorted.data(), grp_start, grp_size);
    }
};

// kSigmaPenaltyCenter doubles as the variance-component boundary threshold
// used by consumers of this engine to flag a fit as having landed near/at
// the soft barrier (distinct from dat.max_abs_log_sigma, the harder wall
// above) -- named once here so that diagnostic can't drift out of sync with
// the penalty it describes.
constexpr double kSigmaPenaltyCenter = 5.0;
constexpr double kSigmaPenaltyScale = 10.0;

inline double sigma_penalty(double log_sigma, double center = kSigmaPenaltyCenter, double scale = kSigmaPenaltyScale) {
    const double d = std::abs(log_sigma) - center;
    if (d <= 0.0) return 0.0;
    return scale * d * d;
}

inline double sigma_penalty_grad(double log_sigma, double center = kSigmaPenaltyCenter, double scale = kSigmaPenaltyScale) {
    const double d = std::abs(log_sigma) - center;
    if (d <= 0.0) return 0.0;
    return 2.0 * scale * d * (log_sigma > 0 ? 1.0 : -1.0);
}

inline double sigma_penalty_hessian(double log_sigma, double center = kSigmaPenaltyCenter, double scale = kSigmaPenaltyScale) {
    const double d = std::abs(log_sigma) - center;
    if (d <= 0.0) return 0.0;
    return 2.0 * scale;
}

// Whether the fitted random-effect log-variance landed at or beyond the
// soft-barrier boundary -- a distinct pathology from separation (a
// collapsing/diverging variance component, not a diverging fixed-effect
// coefficient).
inline bool glmm_variance_boundary_hit(double log_sigma) {
    return std::isfinite(log_sigma) && std::abs(log_sigma) >= kSigmaPenaltyCenter;
}

// A generic GLMM Objective that uses Gauss-Hermite quadrature.
// Model template must provide:
// - int n_model_params() const
// - void fill_alpha(const VectorXd& par, double* buf) const
//     Precompute any per-step model parameters into caller-allocated buf (length n_model_params()).
//     Called once per optimizer step before the inner loops.
// - double log_prob(double y, double eta, const double* buf) const
// - double log_prob_derivs(double y, double eta, const double* buf, double& d_eta, VectorXd& d_par) const
template <typename Model>
class GLMMObjective {
    const GLMMData& dat;
    Model model;
    // Preallocated once at construction — written by fill_alpha before each loop,
    // only read inside the GH quadrature loop (no LICM concern; inner loop never writes it).
    mutable std::vector<double> m_alpha_buf;
    // v1.1.0-TODO-294 plan TODO-22: per-cluster scores, written by operator() only when a capture
    // matrix is set (set_score_capture(); post-fit only, never during optimization).
    glmm_sandwich::ClusterScoreCapture m_capture;

public:
    GLMMObjective(const GLMMData& d, const Model& m)
        : dat(d), model(m), m_alpha_buf(m.n_model_params()) {}

    // G x P matrix that the next operator() calls fill with each cluster's log-likelihood score (the
    // weighted cluster score when the fit is weighted; the sigma penalty excluded); nullptr turns it off.
    void set_score_capture(Eigen::MatrixXd* score_g) { m_capture.rows = score_g; }

    // v1.0.7-TODO-177 (DECISION-v1.0.7-TODO-177): a group larger than 2 is integrated by adaptive Gauss-Hermite
    // quadrature (rule centred at the group's conditional mode, scaled by (-h'')^(-1/2), recentred from u = 0 on every
    // evaluation; relative-accuracy weights), as the Poisson, logistic and ordinal GLMM kernels. Pairs and singletons
    // (all KK designs form) keep the plain rule, so their fits are unchanged. Returns w_g log I_g; with `grad` it
    // subtracts the exact gradient of w_g log I_g, centre and scale terms included. The model supplies
    // adaptive_row(): the row log-probability, its first three eta-derivatives and the model-parameter derivatives
    // of the first three.
    double adaptive_group_ll(const Eigen::VectorXd& par, int gi, double sigma, double log_sigma, double wg,
                             Eigen::VectorXd* grad) const {
        const int nm = model.n_model_params();
        const int P = nm + dat.p + 1;
        const int start = dat.grp_start[gi], sz = dat.grp_size[gi];
        const auto Xg = dat.X_s.middleRows(start, sz);
        const Eigen::VectorXd eta0 = Xg * par.segment(nm, dat.p);
        const double inv_s2 = 1.0 / (sigma * sigma);
        Eigen::VectorXd dl(nm), dl1(nm), dl2(nm);
        auto row = [&](int r, double eta, double& l, double& l1, double& l2, double& l3) {
            model.adaptive_row(dat.y_s[start + r], eta, m_alpha_buf.data(), l, l1, l2, l3, dl, dl1, dl2);
        };
        double mu_g = 0.0, s_g = sigma;
        adaptive_gh_centre([&](double u, double& h, double& d1, double& d2) {
            h = -0.5 * u * u * inv_s2; d1 = -u * inv_s2; d2 = -inv_s2;
            for (int r = 0; r < sz; ++r) { double l, l1, l2, l3; row(r, eta0[r] + u, l, l1, l2, l3); h += l; d1 += l1; d2 += l2; }
        }, sigma, mu_g, s_g);
        const Eigen::VectorXd& x = dat.gh_acc.nodes;
        const int K = (int)x.size();
        const double log_jac = std::log(std::sqrt(2.0) * s_g) - 0.5 * std::log(2.0 * M_PI) - log_sigma;
        Eigen::VectorXd lt(K), post(K), A_k(K);
        Eigen::MatrixXd node_grad(grad ? P : 0, grad ? K : 0);
        for (int k = 0; k < K; ++k) {
            const double b = mu_g + std::sqrt(2.0) * s_g * x[k];
            double ll = dat.gh_acc.log_norm_weights[k] + 0.5 * std::log(M_PI) + x[k] * x[k] + log_jac - 0.5 * b * b * inv_s2;
            double a_k = -b * inv_s2;
            if (grad) node_grad.col(k).setZero();
            for (int r = 0; r < sz; ++r) {
                double l, l1, l2, l3;
                row(r, eta0[r] + b, l, l1, l2, l3);
                ll += l;
                a_k += l1;
                if (grad) {
                    node_grad.col(k).head(nm) += dl;
                    node_grad.col(k).segment(nm, dat.p) += l1 * Xg.row(r).transpose();
                }
            }
            if (grad) node_grad(P - 1, k) = b * b * inv_s2 - 1.0;
            lt[k] = ll;
            A_k[k] = a_k;
        }
        const double ll_g = log_sum_exp_and_weights(lt, post);
        if (!grad || !std::isfinite(ll_g)) return wg * ll_g;
        Eigen::VectorXd g = node_grad * post;
        double S1 = 0.0, S2 = 0.0;
        for (int k = 0; k < K; ++k) { S1 += post[k] * A_k[k]; S2 += post[k] * A_k[k] * std::sqrt(2.0) * x[k]; }
        double H = -inv_s2, h_uuu = 0.0;
        Eigen::VectorXd hut = Eigen::VectorXd::Zero(P), huut = Eigen::VectorXd::Zero(P);
        for (int r = 0; r < sz; ++r) {
            double l, l1, l2, l3;
            row(r, eta0[r] + mu_g, l, l1, l2, l3);
            H += l2; h_uuu += l3;
            hut.head(nm) += dl1; huut.head(nm) += dl2;
            hut.segment(nm, dat.p) += l2 * Xg.row(r).transpose();
            huut.segment(nm, dat.p) += l3 * Xg.row(r).transpose();
        }
        hut[P - 1] = 2.0 * mu_g * inv_s2;
        huut[P - 1] = 2.0 * inv_s2;
        if (std::isfinite(H) && H < 0.0) {
            Eigen::VectorXd dmu(P), ds(P);
            adaptive_gh_centre_derivatives(hut, huut, h_uuu, H, s_g, dmu, ds);
            g += S1 * dmu + (S2 + 1.0 / s_g) * ds;
        }
        *grad -= wg * g;
        return wg * ll_g;
    }

    double value(const Eigen::VectorXd& par) const {
        const int nm = model.n_model_params();
        const double log_sigma = par[nm + dat.p];
        if (!std::isfinite(log_sigma) || std::abs(log_sigma) > dat.max_abs_log_sigma) return 1e100;
        const double sigma = std::exp(log_sigma);
        const double pen = sigma_penalty(log_sigma);

        model.fill_alpha(par, m_alpha_buf.data());

        const Eigen::VectorXd beta = par.segment(nm, dat.p);
        const Eigen::VectorXd b_vals = std::sqrt(2.0) * sigma * dat.gh.nodes;
        const int nn = static_cast<int>(b_vals.size());

        double total_ll = 0.0;
        for (int gi = 0; gi < dat.G; ++gi) {
            const int start = dat.grp_start[gi];
            const int sz = dat.grp_size[gi];
            if (sz > 2 && model.adaptive_ok()) {
                const double c = adaptive_group_ll(par, gi, sigma, log_sigma, dat.weighted ? dat.grp_w[gi] : 1.0, nullptr);
                if (!std::isfinite(c)) return 1e100;
                total_ll += c;
                continue;
            }
            const Eigen::VectorXd eta0 = dat.X_s.middleRows(start, sz) * beta;

            Eigen::VectorXd log_terms(nn);
            for (int k = 0; k < nn; ++k) {
                double ll = dat.gh.log_norm_weights[k];
                for (int r = 0; r < sz; ++r) {
                    ll += model.log_prob(dat.y_s[start + r], eta0[r] + b_vals[k], m_alpha_buf.data());
                }
                log_terms[k] = ll;
            }
            const double ll_g = log_sum_exp(log_terms);
            if (!std::isfinite(ll_g)) return 1e100;
            total_ll += dat.weighted ? dat.grp_w[gi] * ll_g : ll_g;
        }
        return -total_ll + pen;
    }

    double operator()(const Eigen::VectorXd& par, Eigen::VectorXd& grad) {
        const int nm = model.n_model_params();
        const double log_sigma = par[nm + dat.p];
        const double sigma = std::exp(log_sigma);
        const double pen = sigma_penalty(log_sigma);

        model.fill_alpha(par, m_alpha_buf.data());

        const Eigen::VectorXd beta = par.segment(nm, dat.p);
        const Eigen::VectorXd b_vals = std::sqrt(2.0) * sigma * dat.gh.nodes;
        const int nn = static_cast<int>(b_vals.size());

        double total_nll = pen;
        grad.setZero();
        grad[nm + dat.p] += sigma_penalty_grad(log_sigma);
        m_capture.start(dat.G, (int)grad.size());

        for (int gi = 0; gi < dat.G; ++gi) {
            m_capture.begin(grad);
            const int start = dat.grp_start[gi];
            const int sz = dat.grp_size[gi];
            if (sz > 2 && model.adaptive_ok()) {
                const double c = adaptive_group_ll(par, gi, sigma, log_sigma, dat.weighted ? dat.grp_w[gi] : 1.0, &grad);
                if (!std::isfinite(c)) { grad.setZero(); return 1e100; }
                total_nll -= c;
                m_capture.end(gi, grad);
                continue;
            }
            const auto Xg = dat.X_s.middleRows(start, sz);
            const Eigen::VectorXd eta0 = Xg * beta;

            Eigen::VectorXd log_terms(nn);
            Eigen::MatrixXd dL_dp_sum_nodes = Eigen::MatrixXd::Zero(nm, nn);
            Eigen::MatrixXd dL_de_nodes(sz, nn);
            Eigen::VectorXd dp(nm);

            for (int k = 0; k < nn; ++k) {
                double ll = dat.gh.log_norm_weights[k];
                for (int r = 0; r < sz; ++r) {
                    double de;
                    double lp = model.log_prob_derivs(dat.y_s[start + r], eta0[r] + b_vals[k], m_alpha_buf.data(), de, dp);
                    ll += lp;
                    dL_dp_sum_nodes.col(k).noalias() += dp;
                    dL_de_nodes(r, k) = de;
                }
                log_terms[k] = ll;
            }

            Eigen::VectorXd pk_vec(nn);
            const double ll_g = log_sum_exp_and_weights(log_terms, pk_vec);
            // The cluster weight scales the cluster's whole log-likelihood, hence its score.
            const double wg = dat.weighted ? dat.grp_w[gi] : 1.0;
            total_nll -= dat.weighted ? wg * ll_g : ll_g;

            for (int k = 0; k < nn; ++k) {
                if (pk_vec[k] < 1e-15) continue;
                const double pk = dat.weighted ? wg * pk_vec[k] : pk_vec[k];

                const Eigen::VectorXd dLi_db = Xg.transpose() * dL_de_nodes.col(k);
                grad.head(nm) -= pk * dL_dp_sum_nodes.col(k);
                grad.segment(nm, dat.p) -= pk * dLi_db;
                grad[nm + dat.p] -= pk * dL_de_nodes.col(k).sum() * std::sqrt(2.0) * dat.gh.nodes[k] * sigma;
            }
            m_capture.end(gi, grad);
        }
        return total_nll;
    }

    Eigen::MatrixXd hessian(const Eigen::VectorXd& par) {
        return numerical_hessian(*this, par); // Fallback to numerical Hessian for simplicity in generic engine
    }
};

// Only bypass the variance screen when the supplied point is already stationary
// on this exact objective and is away from the flat variance boundaries.
template <typename Objective>
inline bool warm_start_at_interior_optimum(
    Objective& objective, const Eigen::VectorXd& start, const FixedParamSpec& fixed_spec,
    double tolerance, bool check_newton_decrement = true) {
    if (!start.allFinite() || std::abs(start[start.size() - 1]) >= 4.5) return false;
    Eigen::VectorXd gradient(start.size());
    const double value = objective(start, gradient);
    const Eigen::VectorXd free_gradient = subset_vector(gradient, fixed_spec.free_idx);
    if (!std::isfinite(value) || !free_gradient.allFinite()) return false;
    if (free_gradient.norm() <= tolerance) return true;
    if (!check_newton_decrement) return false;

    // The logistic and Poisson optimizers can converge by their Newton
    // decrement rule before meeting the raw gradient threshold.
    FixedParameterFunctor<Objective> fixed_objective(objective, fixed_spec, start);
    const Eigen::VectorXd free_start = subset_vector(start, fixed_spec.free_idx);
    const NewtonDecrementResult decrement = newton_decrement(free_gradient, fixed_objective.hessian(free_start));
    return decrement.ok && newton_decrement_within_tol(decrement.lambda2, value, tolerance);
}

template <typename Objective>
inline LikelihoodFitResult best_multistart_fit(
    Objective& objective, const std::vector<Eigen::VectorXd>& starts, const FixedParamSpec& fixed_spec,
    int maxit, double tolerance, const std::string& optimization_alg, const Eigen::MatrixXd* warm_start_information,
    const char* no_fit_message, std::vector<LikelihoodFitResult>* finite_fits = nullptr) {
    LikelihoodFitResult best;
    bool have_finite_fit = false;
    for (const auto& start : starts) {
        const LikelihoodFitResult fit = optimize_fixed_likelihood(
            objective, start, fixed_spec, maxit, tolerance, optimization_alg, "lbfgs", 0, warm_start_information);
        if (!std::isfinite(fit.value) || !fit.params.allFinite()) continue;
        if (finite_fits) finite_fits->push_back(fit);
        if (!have_finite_fit || fit.value < best.value) {
            best = fit;
            have_finite_fit = true;
        }
    }
    if (!have_finite_fit) throw std::runtime_error(no_fit_message);
    return best;
}

} // namespace glmm

#endif
