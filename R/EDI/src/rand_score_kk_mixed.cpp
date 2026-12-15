#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include "_glmm_engine.h"
#include <algorithm>
#include <cmath>
#include <limits>
#include <map>
#include <numeric>
#include <stdexcept>
#include <string>
#include <vector>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-9): the score randomization statistic
// T(w) = sum_i w_i r_i of the KK mixed-model, GEE and compound classes. r_i is unit i's contribution to the score of the
// treatment coefficient at the null fit (the class's model with every treatment term removed, on the design's fixed
// pair / reservoir layout: the random-intercept groups and GEE clusters are the design's pairs, each reservoir unit its
// own group, so nothing here reads w). Under the sharp null y does not change with w, so the one null fit serves every
// redraw and each redraw is a dot product.
//
// Models (each core is R-free; the exports below are thin wrappers):
//   GEE (InferenceCountPoissonKKGEE, InferenceIncidKKGEE, InferencePropKKGEE). Exchangeable working correlation
//        within pairs, singletons alone, Poisson-log or binomial-logit marginal mean (binomial also for proportions,
//        quasi-likelihood). The null GEE solves sum_g D_g' V_g^-1 (y_g - mu_g) = 0 on the null design, the working
//        correlation alpha re-estimated at every step by the moment estimator of fast_gee.cpp (Pearson dispersion,
//        n_params = the null design's columns), so alpha is w-free too. r_i = d_i [V_g^-1 (y_g - mu_g)]_i with d_i
//        = dmu_i / deta_i: the treatment component of the GEE estimating function is sum_i w_i r_i.
//   Gaussian LMM (InferenceContinKKGLMM). y = X b + u_g + e, u_g ~ N(0, s_b^2), e ~ N(0, s_e^2), maximum likelihood
//        as fast_gaussian_lmm.cpp. r_i = [V_g^-1 (y_g - X_g b)]_i = (e_i - (v_b / a_g) S_g) / v_e, closed form
//        (a_g = v_e + m_g v_b, S_g the group's residual sum).
//   Random-intercept GLMMs by Gauss-Hermite quadrature (InferenceCountKKGLMM: Poisson; InferenceOrdinalKKGLMM:
//        cumulative logit, logit P(Y <= k) = alpha_k - eta; InferencePropKKGLMM: logistic quasi-likelihood rows plus
//        the conditional-logit rows of its discordant pairs; InferenceCountKKHurdlePoissonOneLik: zero-truncated
//        Poisson rows of the positive matched counts plus Poisson reservoir rows; InferenceSurvivalGLMMWeibullFrailty-
//        NormalOneLik: Weibull AFT rows, normal frailty on log time). r_i = d log L_g / d eta_i, the posterior mean
//        over the group's random intercept (the n_gh-node rule) of d log p(y_i | eta_i + b) / d eta_i, as the KK CLMM
//        core fast_ordinal_clmm_unit_scores_internal() (TODO-1). The zero-truncated Poisson, Poisson and Weibull rows use
//        their class kernels' adaptive rule, and r_i is the exact eta_i-derivative of that quadrature
//        (DECISION-v1.1.0-TODO-324b, DECISION-v1.1.0-TODO-324a; see MixedNull). "Fixed rows" carry no random intercept: a Poisson
//        row scores its unit with y - mu, a conditional-logit pair row (design x_a - x_b, response y_a, the pair in a
//        fixed orientation, lower-indexed unit first: at beta_T = 0 the pair binomial is the same either way) scores
//        +(y_a - p) to unit a and -(y_a - p) to unit b. The log random-intercept SD carries the soft barrier of the
//        package's GLMM engine (_glmm_engine.h: 10 (|log s| - 5)^2 beyond |log s| = 5) and a wall at |log s| = 8, so a
//        near-zero variance (the boundary) gives a stationary point near log s = -5, where the scores are the GLM's.
//   Clayton-copula Weibull AFT (InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik). Pairs share a Clayton copula of
//        their Weibull survival functions, reservoir units are independent Weibull terms, as
//        fast_survival_models_optim.cpp's ClaytonWeibullLikelihood. r_i = d log L / d eta_i in closed form. The
//        independence boundary (theta -> 0) is fitted as its limit: when the free fit runs to log theta < -12 the
//        null is refitted with theta = 0 (the plain Weibull AFT), used when its one-sided theta-derivative at 0 is
//        not positive.
//
// Null fits: the class's own C++ kernel on the null design gives the start (R side); the cores here polish it by damped
// Newton (Levenberg-Marquardt, Armijo backtracking, analytic gradient, central-difference Hessian; GEE: Fisher scoring
// with step halving on max |U|), exactly as rand_score_ordinal.cpp / rand_score_survival.cpp
// (DECISION-v1.1.0-TODO-300q): converged at max |null score| <= 1e-10 max(1, n), used at <= 1e-6 max(1, n) or when every
// unit score is below zero_tol (all units separated: p = 1); otherwise accepted = FALSE and the R hook returns NULL (null
// fit unavailable, NA). Scores with |r_i| < zero_tol (1e-6) are set to 0 (DECISION-v1.1.0-TODO-300o).

namespace edi_rand_score_kk_mixed {

constexpr double kInf = std::numeric_limits<double>::infinity();
constexpr double kNaN = std::numeric_limits<double>::quiet_NaN();
constexpr double kSqrt2 = 1.41421356237309504880;

inline double max_abs(const Eigen::VectorXd& v) { return v.size() ? v.cwiseAbs().maxCoeff() : 0.0; }
inline double gtol_converged(int n) { return 1e-10 * std::max(1, n); }
inline double gtol_accepted(int n) { return 1e-6 * std::max(1, n); }

inline bool all_below(const Eigen::VectorXd& r, double tol) {
    return r.size() > 0 && r.allFinite() && r.cwiseAbs().maxCoeff() < tol;
}

inline Eigen::VectorXd zero_small(Eigen::VectorXd r, double zero_tol, int& n_zeroed) {
    n_zeroed = 0;
    for (int i = 0; i < r.size(); ++i)
        if (std::abs(r[i]) < zero_tol && r[i] != 0.0) { r[i] = 0.0; ++n_zeroed; }
    return r;
}

inline double log1pexp(double x) { return x > 0.0 ? x + std::log1p(std::exp(-x)) : std::log1p(std::exp(x)); }
inline double expit(double x) {
    if (x >= 0.0) { const double e = std::exp(-x); return 1.0 / (1.0 + e); }
    const double e = std::exp(x); return e / (1.0 + e);
}

inline double log_sum_exp_weights(const Eigen::VectorXd& x, Eigen::VectorXd& w) {
    const double m = x.maxCoeff();
    if (!std::isfinite(m)) { w.setZero(); return m; }
    w = (x.array() - m).exp();
    const double s = w.sum();
    w /= s;
    return m + std::log(s);
}

struct GHRule {
    Eigen::VectorXd nodes;
    Eigen::VectorXd log_norm_weights;
};

// The Golub-Welsch rule for weight exp(-t^2), normalized to sum 1 (as glmm::gauss_hermite_rule()).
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
    rule.log_norm_weights = (std::sqrt(M_PI) * es.eigenvectors().row(0).array().square()).log() - 0.5 * std::log(M_PI);
    return rule;
}

// The soft barrier of _glmm_engine.h on the log random-intercept SD.
inline double sigma_penalty(double ls) { const double d = std::abs(ls) - 5.0; return d > 0.0 ? 10.0 * d * d : 0.0; }
inline double sigma_penalty_grad(double ls) { const double d = std::abs(ls) - 5.0; return d > 0.0 ? 20.0 * d * (ls > 0 ? 1.0 : -1.0) : 0.0; }
constexpr double kMaxAbsLogSigma = 8.0;

// Contiguous groups of a vector of ids: rows sorted by id (stable), then runs.
struct Groups {
    std::vector<int> order;      // sorted position -> original row
    std::vector<int> start, size;
};
inline Groups make_groups(const std::vector<int>& gid) {
    Groups g;
    const int n = static_cast<int>(gid.size());
    g.order.resize(n);
    std::iota(g.order.begin(), g.order.end(), 0);
    std::stable_sort(g.order.begin(), g.order.end(), [&](int a, int b) { return gid[a] < gid[b]; });
    for (int k = 0; k < n; ++k) {
        if (k == 0 || gid[g.order[k]] != gid[g.order[k - 1]]) { g.start.push_back(k); g.size.push_back(1); }
        else ++g.size.back();
    }
    return g;
}

// A null model: dim() parameters, the negative log-likelihood with its gradient (+Inf where not finite), the per-unit
// treatment scores at a parameter value and a default start.
class NullModel {
public:
    virtual ~NullModel() = default;
    virtual int dim() const = 0;
    virtual double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const = 0;
    virtual Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const = 0;
    virtual Eigen::VectorXd default_start() const = 0;
};

struct PolishResult {
    Eigen::VectorXd th;
    Eigen::VectorXd grad;  // gradient of the negative log-likelihood
    double nll = kInf;
    int iterations = 0;
    bool converged = false;
};

// Central-difference Hessian of the analytic gradient (one-sided, or a smaller step, where the objective is not finite).
inline Eigen::MatrixXd numeric_hessian(const NullModel& m, const Eigen::VectorXd& th, const Eigen::VectorXd& g0) {
    const int d = m.dim();
    Eigen::MatrixXd H(d, d);
    Eigen::VectorXd gp(d), gm(d);
    for (int j = 0; j < d; ++j) {
        double h = 1e-5 * std::max(1.0, std::abs(th[j]));
        bool done = false;
        for (int a = 0; a < 6 && !done; ++a, h *= 0.25) {
            Eigen::VectorXd tp = th, tm = th;
            tp[j] += h; tm[j] -= h;
            const bool okp = std::isfinite(m.nll(tp, &gp));
            const bool okm = std::isfinite(m.nll(tm, &gm));
            if (okp && okm) { H.col(j) = (gp - gm) / (2.0 * h); done = true; }
            else if (a == 5 && okp) { H.col(j) = (gp - g0) / h; done = true; }
            else if (a == 5 && okm) { H.col(j) = (g0 - gm) / h; done = true; }
        }
        if (!done) H.col(j).setZero();
    }
    return 0.5 * (H + H.transpose());
}

// Damped Newton from th0 (as edi_rand_score_survival::polish()). Stops when max |g| <= gtol, or when no step lowers
// the objective.
inline PolishResult polish(const NullModel& m, const Eigen::VectorXd& th0, int maxit, double gtol) {
    PolishResult out;
    const int d = m.dim();
    out.th = th0;
    out.grad = Eigen::VectorXd::Zero(d);
    if (th0.size() != d || !th0.allFinite()) return out;
    out.nll = m.nll(out.th, &out.grad);
    if (!std::isfinite(out.nll)) return out;
    if (d == 0) { out.converged = true; return out; }
    Eigen::VectorXd gn(d);
    for (int it = 0; it < maxit; ++it) {
        out.iterations = it;
        const double gmax = max_abs(out.grad);
        if (gmax <= gtol) { out.converged = true; return out; }
        const Eigen::MatrixXd H = numeric_hessian(m, out.th, out.grad);
        const double hscale = std::max(1e-12, H.diagonal().cwiseAbs().maxCoeff());
        double lambda = 0.0;
        bool stepped = false;
        for (int attempt = 0; attempt < 25 && !stepped; ++attempt) {
            Eigen::MatrixXd A = H;
            A.diagonal().array() += lambda;
            Eigen::LLT<Eigen::MatrixXd> llt(A);
            if (llt.info() == Eigen::Success) {
                Eigen::VectorXd step = -llt.solve(out.grad);
                if (step.allFinite()) {
                    const double smax = max_abs(step), cap = std::max(5.0, max_abs(out.th));
                    if (smax > cap) step *= cap / smax;
                    const double slope = out.grad.dot(step);
                    double t = 1.0;
                    for (int ls = 0; ls < 40; ++ls, t *= 0.5) {
                        const Eigen::VectorXd tn = out.th + t * step;
                        const double fn = m.nll(tn, &gn);
                        if (!std::isfinite(fn)) continue;
                        const bool armijo = fn <= out.nll + 1e-4 * t * slope;
                        const bool flat = fn <= out.nll + 1e-12 * std::max(1.0, std::abs(out.nll)) &&
                            max_abs(gn) < gmax;
                        if (armijo || flat) {
                            out.th = tn; out.nll = fn; out.grad = gn;
                            stepped = true;
                            break;
                        }
                    }
                }
            }
            lambda = (lambda == 0.0) ? 1e-8 * hscale : lambda * 10.0;
        }
        if (!stepped) break;
    }
    out.converged = max_abs(out.grad) <= gtol;
    return out;
}

// Polish the supplied start (if usable) and the model's default start; keep the lowest polished neg-loglik.
inline PolishResult best_polish(const NullModel& m, const Eigen::VectorXd& start, int maxit, double gtol, int& n_starts) {
    std::vector<Eigen::VectorXd> cand;
    if (start.size() == m.dim() && start.allFinite()) cand.push_back(start);
    cand.push_back(m.default_start());
    n_starts = static_cast<int>(cand.size());
    PolishResult best;
    for (const auto& st : cand) {
        PolishResult r = polish(m, st, maxit, gtol);
        if (!std::isfinite(r.nll)) continue;
        if (!std::isfinite(best.nll) || r.nll < best.nll - 1e-9 * std::max(1.0, std::abs(r.nll)) ||
            (r.nll <= best.nll + 1e-9 * std::max(1.0, std::abs(r.nll)) && max_abs(r.grad) < max_abs(best.grad)))
            best = r;
        if (best.converged) break;
    }
    return best;
}

// The common summary of a polished null fit.
inline edi::ResultMap null_fit_summary(const NullModel& m, const PolishResult& fit, int n, int n_starts, double zero_tol) {
    const bool finite = std::isfinite(fit.nll);
    const double gmax = finite ? max_abs(fit.grad) : kInf;
    const Eigen::VectorXd r_raw = finite ? m.unit_scores(fit.th) : Eigen::VectorXd::Constant(n, kNaN);
    const bool separated = finite && all_below(r_raw, zero_tol);
    int n_zeroed = 0;
    const Eigen::VectorXd r = zero_small(r_raw, zero_tol, n_zeroed);
    return edi::ResultMap()
        .set("unit_scores", r)
        .set("params", fit.th)
        .set("null_score", Eigen::VectorXd(-fit.grad))
        .set("max_abs_null_score", gmax)
        .set("converged", finite && fit.converged)
        .set("accepted", finite && r_raw.allFinite() && (gmax <= gtol_accepted(n) || separated))
        .set("separated", separated)
        .set("iterations", fit.iterations)
        .set("n_starts", n_starts)
        .set("n_zeroed", n_zeroed)
        .set("neg_loglik", fit.nll);
}

// ---- Gaussian LMM (random intercept), maximum likelihood; th = [beta (p), log s_e, log s_b] ----
class LMMNull : public NullModel {
    const Eigen::MatrixXd& X;
    const Eigen::VectorXd& y;
    const int n, p;
    Groups gr;
public:
    LMMNull(const Eigen::MatrixXd& X_, const Eigen::VectorXd& y_, const std::vector<int>& gid) :
        X(X_), y(y_), n(static_cast<int>(y_.size())), p(static_cast<int>(X_.cols())), gr(make_groups(gid)) {}
    int dim() const override { return p + 2; }
    double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const override {
        const double lse = th[p], lsb = th[p + 1];
        const double ve = std::exp(2.0 * lse), vb = std::exp(2.0 * lsb);
        if (!std::isfinite(ve) || !std::isfinite(vb) || ve < 1e-300 || std::abs(lse) > 50 || lsb > 50) return kInf;
        const Eigen::VectorXd e = y - X * th.head(p);
        double out = 0.5 * n * std::log(2.0 * M_PI), d_lse = 0.0, d_lsb = 0.0;
        Eigen::VectorXd gb = Eigen::VectorXd::Zero(p);
        for (size_t g = 0; g < gr.start.size(); ++g) {
            const int m = gr.size[g];
            double S = 0.0, Q = 0.0;
            for (int k = 0; k < m; ++k) { const double v = e[gr.order[gr.start[g] + k]]; S += v; Q += v * v; }
            const double a = ve + m * vb, vba = vb / a, W = Q - vba * S * S;
            out += 0.5 * ((m - 1) * 2.0 * lse + std::log(a)) + W / (2.0 * ve);
            for (int k = 0; k < m; ++k) {
                const int i = gr.order[gr.start[g] + k];
                gb += ((e[i] - vba * S) / ve) * X.row(i).transpose();
            }
            d_lse += (m - 1) + ve / a + vba * S * S / a - W / ve;
            d_lsb += m * vb / a - vba * S * S / a;
        }
        if (grad) {
            grad->resize(p + 2);
            grad->head(p) = -gb;
            (*grad)[p] = d_lse;
            (*grad)[p + 1] = d_lsb;
        }
        return std::isfinite(out) ? out : kInf;
    }
    Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const override {
        const double ve = std::exp(2.0 * th[p]), vb = std::exp(2.0 * th[p + 1]);
        const Eigen::VectorXd e = y - X * th.head(p);
        Eigen::VectorXd r(n);
        for (size_t g = 0; g < gr.start.size(); ++g) {
            const int m = gr.size[g];
            double S = 0.0;
            for (int k = 0; k < m; ++k) S += e[gr.order[gr.start[g] + k]];
            const double vba = vb / (ve + m * vb);
            for (int k = 0; k < m; ++k) { const int i = gr.order[gr.start[g] + k]; r[i] = (e[i] - vba * S) / ve; }
        }
        return r;
    }
    Eigen::VectorXd default_start() const override {
        Eigen::VectorXd th = Eigen::VectorXd::Zero(p + 2);
        if (p > 0) {
            Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr(X);
            th.head(p) = qr.solve(y);
            if (!th.head(p).allFinite()) th.head(p).setZero();
        }
        const Eigen::VectorXd e = y - X * th.head(p);
        const double sd = std::sqrt(std::max(1e-12, e.squaredNorm() / std::max(1, n - p)));
        th[p] = std::log(sd * 0.8);
        th[p + 1] = std::log(sd * 0.5);
        return th;
    }
};

// ---- Row families of the Gauss-Hermite GLMM rows ----
enum class Fam { POISSON, ZTPOISSON, LOGISTIC, CUMLOGIT, WEIBULL };

inline Fam parse_family(const std::string& f) {
    if (f == "poisson") return Fam::POISSON;
    if (f == "ztpoisson") return Fam::ZTPOISSON;
    if (f == "logistic") return Fam::LOGISTIC;
    if (f == "cumlogit") return Fam::CUMLOGIT;
    if (f == "weibull") return Fam::WEIBULL;
    throw std::invalid_argument("kk mixed null scores: unknown family '" + f + "'");
}

struct RowFamily {
    Fam fam;
    int K;  // cumulative logit: categories 1..K
    int n_model() const { return fam == Fam::CUMLOGIT ? K - 1 : (fam == Fam::WEIBULL ? 1 : 0); }
    // log p(y | eta) with d/d eta (de) and d/d model parameters (dmp, n_model() entries, added to); aux = the event
    // indicator for WEIBULL. Returns -Inf where the parameters are infeasible (thresholds not increasing).
    double logp(double y, double aux, double eta, const double* mp, double& de, double* dmp) const {
        switch (fam) {
        case Fam::POISSON: {
            const double mu = std::exp(std::min(eta, 700.0));
            de = y - mu;
            return y * eta - mu - std::lgamma(y + 1.0);
        }
        case Fam::ZTPOISSON: {
            const double mu = std::exp(std::min(eta, 700.0));
            // log(1 - exp(-mu)), and mu / (1 - exp(-mu)), stable for small mu.
            const double l1m = (mu < 0.693) ? std::log(-std::expm1(-mu)) : std::log1p(-std::exp(-mu));
            const double ratio = (mu < 1e-8) ? 1.0 + 0.5 * mu : mu / (-std::expm1(-mu));
            de = y - ratio;
            return y * eta - mu - l1m - std::lgamma(y + 1.0);
        }
        case Fam::LOGISTIC: {
            de = y - expit(eta);
            return y * eta - log1pexp(eta);
        }
        case Fam::CUMLOGIT: {
            const int j = static_cast<int>(std::lround(y));
            for (int k = 1; k < K - 1; ++k) if (!(mp[k] > mp[k - 1])) return -kInf;
            const bool has_u = j < K, has_l = j > 1;
            const double u = has_u ? mp[j - 1] - eta : kInf, l = has_l ? mp[j - 2] - eta : -kInf;
            // P = F(u) - F(l), computed on the side where it does not cancel.
            double P;
            if (!has_l) P = expit(u);
            else if (!has_u) P = expit(-l);
            else if (l > 0.0) P = expit(-l) - expit(-u);
            else P = expit(u) - expit(l);
            if (!(P > 0.0)) return -kInf;
            const double fu = has_u ? expit(u) * expit(-u) : 0.0, fl = has_l ? expit(l) * expit(-l) : 0.0;
            de = (fl - fu) / P;
            if (has_u) dmp[j - 1] += fu / P;
            if (has_l) dmp[j - 2] -= fl / P;
            return std::log(P);
        }
        case Fam::WEIBULL: {
            const double ls = mp[0], s = std::exp(ls), ly = std::log(y);
            const double z = (ly - eta) / s, ez = std::exp(std::min(z, 700.0));
            de = (ez - aux) / s;
            dmp[0] += ez * z - aux * (z + 1.0);
            return aux * (z - ls - ly) - ez;
        }
        }
        return -kInf;
    }
};

// The zero-truncated Poisson row terms exactly as fast_hurdle_poisson_glmm.cpp's kernel computes them (same guards), so the
// adaptive null fit below is the class kernel's likelihood: log(1 - exp(-lam)) (log lam = eta for tiny lam), and the
// eta-score with the second derivative.
inline double ztp_log1mexp(double lam, double eneg, double eta) {
    if (lam < 1e-10) return eta;
    return (eneg < 1e-7) ? -eneg : std::log1p(-eneg);
}
inline double ztp_res(double y, double lam, double eneg) {
    return (lam > 30.0) ? (y - lam) : (lam < 1e-8) ? (y - 1.0) : (y - lam / (1.0 - eneg));
}
inline void ztp_res_d2(double y, double lam, double eneg, double& res, double& d2e) {
    if (lam > 30.0) { res = y - lam; d2e = -lam; }
    else if (lam < 1e-8) { res = y - 1.0; d2e = -lam / 2.0; }
    else { const double om = 1.0 - eneg; res = y - lam / om; d2e = -lam * (om - lam * eneg) / (om * om); }
}

// ---- Random-intercept GLMM rows (Gauss-Hermite) plus fixed rows; th = [model params, beta (p), log s (if GH rows)] ----
// DECISION-v1.1.0-TODO-324b: the "ztpoisson" rows (InferenceCountKKHurdlePoissonOneLik, the only caller) integrate by
// the class kernel's adaptive rule (fast_hurdle_poisson_glmm.cpp, v1.1.0-TODO-324): each group's rule is centred at its
// conditional mode mu_g and scaled by s_g = (-h_g''(mu_g))^(-1/2), weights accurate in relative terms
// (glmm::gauss_hermite_rule_accurate()), the centre found from u = 0 at every evaluation (glmm::adaptive_gh_centre()).
// The gradient and the per-unit scores are the exact derivatives of that quadrature, the centre and scale terms included
// (glmm::adaptive_gh_centre_derivatives(), with h_ut = d2_i, h_uut = d3_i for eta_i, glmm::ztpoisson_d3()), as the
// kernel's gradient: so r_i summed against the treatment column is the kernel's treatment score at beta_T = 0 (the
// kernel's notes on the two simpler schemes that failed apply here too). The "poisson" rows (InferenceCountKKGLMM) and the
// "weibull" rows (InferenceSurvivalGLMMWeibullFrailtyNormalOneLik) do the same since their kernels moved to the adaptive
// rule (DECISION-v1.1.0-TODO-324a; follow-up of DECISION-v1.1.0-TODO-324b): "poisson" mirrors PoissonGLMMObjective of
// fast_poisson_glmm.cpp (the ztpoisson scheme with d2 = d3 = -mu), "weibull" mirrors WeibullFrailtyNormalLikelihood of
// fast_weibull_frailty.cpp (its log sigma_eps also moves the centre and scale). Two differences from those kernels,
// neither active at an interior fit: the soft barrier on log s (sigma_penalty(), |log s| > 5; the Weibull kernel has
// none) and the wall at |log s| = 8 (the Weibull kernel clamps both log SDs at 8 instead). The "logistic" and
// "cumlogit" families keep the plain rule, still the rule of their classes' kernels.
class MixedNull : public NullModel {
    const RowFamily fam;
    const Eigen::MatrixXd& Xg;  // GH rows
    const Eigen::VectorXd& yg;
    const Eigen::VectorXd& auxg;
    const std::vector<int>& unit_g;  // 0-based unit of each GH row
    Groups gr;
    const bool fixed_logistic;  // fixed rows: logistic (true) or Poisson (false)
    const Eigen::MatrixXd& Xf;
    const Eigen::VectorXd& yf;
    const std::vector<int>& ua;  // 0-based unit scored +
    const std::vector<int>& ub;  // 0-based unit scored -, or -1
    const int n_units, p, nm;
    const bool has_gh;
    GHRule gh;
    const bool adaptive;        // ztpoisson / poisson / weibull rows: the class kernel's adaptive rule
    glmm::GHRule agh;           // accurate weights (adaptive only)
    Eigen::VectorXd agh_base;   // log(w_k) + x_k^2, w_k the raw Gauss-Hermite weight
    Eigen::VectorXd lfact_g;    // lgamma(y + 1) of the GH rows (adaptive only)
public:
    MixedNull(const RowFamily& fam_, const Eigen::MatrixXd& Xg_, const Eigen::VectorXd& yg_, const Eigen::VectorXd& auxg_,
              const std::vector<int>& gid, const std::vector<int>& unit_g_, bool fixed_logistic_,
              const Eigen::MatrixXd& Xf_, const Eigen::VectorXd& yf_, const std::vector<int>& ua_,
              const std::vector<int>& ub_, int n_units_, int n_gh) :
        fam(fam_), Xg(Xg_), yg(yg_), auxg(auxg_), unit_g(unit_g_), gr(make_groups(gid)), fixed_logistic(fixed_logistic_),
        Xf(Xf_), yf(yf_), ua(ua_), ub(ub_), n_units(n_units_), p(static_cast<int>(std::max(Xg_.cols(), Xf_.cols()))),
        nm(fam_.n_model()), has_gh(Xg_.rows() > 0), gh(gauss_hermite_rule(std::max(1, n_gh))),
        adaptive(fam_.fam == Fam::ZTPOISSON || fam_.fam == Fam::POISSON || fam_.fam == Fam::WEIBULL) {
        if (adaptive) {
            agh = glmm::gauss_hermite_rule_accurate(std::max(1, n_gh));
            agh_base = agh.log_norm_weights.array() + 0.5 * std::log(M_PI) + agh.nodes.array().square();
            lfact_g.resize(yg.size());
            for (int i = 0; i < yg.size(); ++i) lfact_g[i] = std::lgamma(yg[i] + 1.0);
        }
    }
    int dim() const override { return nm + p + (has_gh ? 1 : 0); }

    // The objective, its gradient and (when r != nullptr) the per-unit eta-derivatives.
    double eval(const Eigen::VectorXd& th, Eigen::VectorXd* grad, Eigen::VectorXd* r) const {
        const double* mp = th.data();
        const Eigen::VectorXd beta = th.segment(nm, p);
        Eigen::VectorXd g = Eigen::VectorXd::Zero(dim());
        Eigen::VectorXd ru = Eigen::VectorXd::Zero(n_units);
        double out = 0.0;
        if (has_gh) {
            const double ls = th[nm + p];
            if (!std::isfinite(ls) || std::abs(ls) > kMaxAbsLogSigma) return kInf;
            const double s = std::exp(ls);
            out += sigma_penalty(ls);
            g[nm + p] += sigma_penalty_grad(ls);
            if (adaptive) {
                const bool ok = (fam.fam == Fam::WEIBULL) ? eval_adaptive_weibull(mp[0], beta, ls, out, g, ru)
                                                          : eval_adaptive_count(beta, ls, out, g, ru);
                if (!ok) return kInf;
            } else {
            const int nn = static_cast<int>(gh.nodes.size());
            const Eigen::VectorXd bk = kSqrt2 * s * gh.nodes;
            const Eigen::VectorXd eta0 = Xg * beta;
            Eigen::VectorXd lt(nn), post(nn);
            std::vector<double> dmp(std::max(1, nm));
            for (size_t gi = 0; gi < gr.start.size(); ++gi) {
                const int sz = gr.size[gi];
                Eigen::MatrixXd de(sz, nn);
                Eigen::MatrixXd dm = Eigen::MatrixXd::Zero(std::max(1, nm), nn);
                for (int k = 0; k < nn; ++k) {
                    double l = gh.log_norm_weights[k];
                    std::fill(dmp.begin(), dmp.end(), 0.0);
                    for (int a = 0; a < sz; ++a) {
                        const int row = gr.order[gr.start[gi] + a];
                        double d = 0.0;
                        l += fam.logp(yg[row], auxg.size() ? auxg[row] : 0.0, eta0[row] + bk[k], mp, d, dmp.data());
                        de(a, k) = d;
                    }
                    for (int q = 0; q < nm; ++q) dm(q, k) = dmp[q];
                    lt[k] = l;
                }
                const double lg = log_sum_exp_weights(lt, post);
                if (!std::isfinite(lg)) return kInf;
                out -= lg;
                const Eigen::VectorXd rg = de * post;
                for (int a = 0; a < sz; ++a) {
                    const int row = gr.order[gr.start[gi] + a];
                    ru[unit_g[row]] += rg[a];
                    g.segment(nm, p) -= rg[a] * Xg.row(row).transpose();
                }
                if (nm > 0) g.head(nm) -= dm.topRows(nm) * post;
                double dls = 0.0;
                for (int k = 0; k < nn; ++k) dls += post[k] * de.col(k).sum() * bk[k];
                g[nm + p] -= dls;
            }
            }
        }
        if (Xf.rows() > 0) {
            const Eigen::VectorXd etaf = Xf * beta;
            for (int k = 0; k < Xf.rows(); ++k) {
                double res, lp;
                if (fixed_logistic) { res = yf[k] - expit(etaf[k]); lp = yf[k] * etaf[k] - log1pexp(etaf[k]); }
                else {
                    const double mu = std::exp(std::min(etaf[k], 700.0));
                    res = yf[k] - mu; lp = yf[k] * etaf[k] - mu - std::lgamma(yf[k] + 1.0);
                }
                out -= lp;
                g.segment(nm, p) -= res * Xf.row(k).transpose();
                ru[ua[k]] += res;
                if (ub[k] >= 0) ru[ub[k]] -= res;
            }
        }
        if (!std::isfinite(out) || !g.allFinite()) return kInf;
        if (grad) *grad = g;
        if (r) *r = ru;
        return out;
    }

    // The adaptive-rule count groups (nm = 0): zero-truncated Poisson ("ztpoisson") or Poisson ("poisson") rows. Adds the
    // groups' negative log-likelihood to `out`, its gradient to g (beta block and log s) and each row's exact
    // eta-derivative to its unit in ru. False when a group's integral is not finite. Mirrors, term by term (node skip at
    // posterior < 1e-15 included), HurdlePoissonGLMMObjective::operator() of fast_hurdle_poisson_glmm.cpp (ztpoisson) or
    // PoissonGLMMObjective::operator() of fast_poisson_glmm.cpp (poisson: d2 = d3 = -mu).
    bool eval_adaptive_count(const Eigen::VectorXd& beta, double ls, double& out, Eigen::VectorXd& g,
                             Eigen::VectorXd& ru) const {
        const bool zt = fam.fam == Fam::ZTPOISSON;
        const double s = std::exp(ls), inv_s2 = 1.0 / (s * s);
        const int nn = static_cast<int>(agh.nodes.size());
        const double log_c = -0.5 * std::log(2.0 * M_PI) - ls;
        const Eigen::VectorXd eta0 = Xg * beta;
        Eigen::VectorXd lt(nn), post(nn), bk(nn);
        for (size_t gi = 0; gi < gr.start.size(); ++gi) {
            const int sz = gr.size[gi];
            std::vector<int> rows(sz);
            Eigen::VectorXd e0(sz), ee0(sz);
            for (int a = 0; a < sz; ++a) {
                rows[a] = gr.order[gr.start[gi] + a];
                e0[a] = eta0[rows[a]];
                ee0[a] = std::exp(std::min(e0[a], 700.0));
            }
            double mu = 0.0, sc = s;
            glmm::adaptive_gh_centre([&](double u, double& h, double& d1, double& d2) {
                h = -0.5 * u * u * inv_s2; d1 = -u * inv_s2; d2 = -inv_s2;
                for (int a = 0; a < sz; ++a) {
                    const double eta = e0[a] + u, lam = std::exp(std::min(eta, 700.0));
                    const double yy = yg[rows[a]];
                    if (!zt) { h += yy * eta - lam; d1 += yy - lam; d2 -= lam; continue; }
                    const double eneg = std::exp(-lam);
                    h += yy * eta - lam - ztp_log1mexp(lam, eneg, eta);
                    double res, d2e;
                    ztp_res_d2(yy, lam, eneg, res, d2e);
                    d1 += res; d2 += d2e;
                }
            }, s, mu, sc);
            const double log_jac = std::log(kSqrt2 * sc) + log_c;
            Eigen::MatrixXd de(sz, nn);
            for (int k = 0; k < nn; ++k) {
                const double b = mu + kSqrt2 * sc * agh.nodes[k], eb = std::exp(std::min(b, 700.0));
                bk[k] = b;
                double l = agh_base[k] + log_jac - 0.5 * b * b * inv_s2;
                for (int a = 0; a < sz; ++a) {
                    const int row = rows[a];
                    const double eta = e0[a] + b;
                    if (!zt) {
                        const double lam = std::exp(std::min(eta, 700.0));
                        l += yg[row] * eta - lam - lfact_g[row];
                        de(a, k) = yg[row] - lam;
                        continue;
                    }
                    const double lam = ee0[a] * eb, eneg = std::exp(-lam);
                    l += yg[row] * eta - lam - lfact_g[row] - ztp_log1mexp(lam, eneg, eta);
                    de(a, k) = ztp_res(yg[row], lam, eneg);
                }
                lt[k] = l;
            }
            const double lg = log_sum_exp_weights(lt, post);
            if (!std::isfinite(lg)) return false;
            out -= lg;
            // direct terms; S1 = E[A_k], S2 = E[A_k sqrt(2) x_k], A_k = d(node log-integrand) / d u_gk
            Eigen::VectorXd rg = Eigen::VectorXd::Zero(sz);
            double dls = 0.0, S1 = 0.0, S2 = 0.0;
            for (int k = 0; k < nn; ++k) {
                if (post[k] < 1e-15) continue;
                rg.noalias() += post[k] * de.col(k);
                dls += post[k] * (bk[k] * bk[k] * inv_s2 - 1.0);
                const double A = de.col(k).sum() - bk[k] * inv_s2;
                S1 += post[k] * A;
                S2 += post[k] * A * kSqrt2 * agh.nodes[k];
            }
            // centre and scale terms: parameters eta_1..eta_sz and log s
            Eigen::VectorXd hut(sz + 1), huut(sz + 1), dmu(sz + 1), ds(sz + 1);
            double sum_d2 = 0.0, sum_d3 = 0.0;
            for (int a = 0; a < sz; ++a) {
                const double lam = std::exp(std::min(e0[a] + mu, 700.0));
                double d2e, d3e;
                if (zt) {
                    double res;
                    ztp_res_d2(yg[rows[a]], lam, std::exp(-lam), res, d2e);
                    d3e = glmm::ztpoisson_d3(lam);
                } else {
                    d2e = -lam; d3e = -lam;
                }
                hut[a] = d2e; huut[a] = d3e;
                sum_d2 += d2e; sum_d3 += d3e;
            }
            const double Hc = sum_d2 - inv_s2;
            if (std::isfinite(Hc) && Hc < 0.0) {
                hut[sz] = 2.0 * mu * inv_s2;
                huut[sz] = 2.0 * inv_s2;
                glmm::adaptive_gh_centre_derivatives(hut, huut, sum_d3, Hc, sc, dmu, ds);
                const double cs = S2 + 1.0 / sc;
                for (int a = 0; a < sz; ++a) rg[a] += S1 * dmu[a] + cs * ds[a];
                dls += S1 * dmu[sz] + cs * ds[sz];
            }
            for (int a = 0; a < sz; ++a) {
                const int row = rows[a];
                ru[unit_g[row]] += rg[a];
                g.segment(nm, p) -= rg[a] * Xg.row(row).transpose();
            }
            g[nm + p] -= dls;
        }
        return true;
    }

    // The adaptive-rule Weibull AFT groups (nm = 1, th = [log sigma_eps, beta, log s_u]), mirroring
    // WeibullFrailtyNormalLikelihood::operator() of fast_weibull_frailty.cpp term by term (node skip at posterior < 1e-15
    // included). Per row z = (log t - eta - u) / sigma_eps, log f = dead (z - log sigma_eps - log t) - exp(z); in u:
    // d1 = (exp(z) - dead) / sigma_eps, d2 = -exp(z) / sigma_eps^2, d3 = exp(z) / sigma_eps^3. The centre and scale
    // depend on eta_i, log sigma_eps and log s_u. Adds to out, g (log sigma_eps, beta, log s_u) and ru as above.
    bool eval_adaptive_weibull(double lse, const Eigen::VectorXd& beta, double lsu, double& out, Eigen::VectorXd& g,
                               Eigen::VectorXd& ru) const {
        if (!std::isfinite(lse) || std::abs(lse) > kMaxAbsLogSigma) return false;
        const double eps = std::exp(lse), inv_eps = 1.0 / eps;
        const double su = std::exp(lsu), inv_su2 = 1.0 / (su * su);
        const int nn = static_cast<int>(agh.nodes.size());
        const double log_c = -0.5 * std::log(2.0 * M_PI) - lsu;
        const Eigen::VectorXd eta0 = Xg * beta;
        Eigen::VectorXd lt(nn), post(nn), bk(nn);
        for (size_t gi = 0; gi < gr.start.size(); ++gi) {
            const int sz = gr.size[gi];
            std::vector<int> rows(sz);
            Eigen::VectorXd bw(sz), bex(sz), dd(sz);  // (log t - eta) / sigma_eps, its exp, the event indicator
            double const_g = 0.0;
            for (int a = 0; a < sz; ++a) {
                const int row = gr.order[gr.start[gi] + a];
                rows[a] = row;
                const double lyy = std::log(yg[row]);
                bw[a] = (lyy - eta0[row]) * inv_eps;
                bex[a] = std::exp(bw[a]);
                dd[a] = auxg.size() ? auxg[row] : 0.0;
                const_g += dd[a] * (-lse) - dd[a] * lyy;
            }
            // exp(z) at random intercept u, overflow-guarded as the kernel's exp_z()
            auto exp_z = [&](int a, double u) {
                double r = bex[a] * std::exp(-u * inv_eps);
                if (!std::isfinite(r)) r = std::exp(std::min(bw[a] - u * inv_eps, 700.0));
                return r;
            };
            double mu = 0.0, sc = su;
            glmm::adaptive_gh_centre([&](double u, double& h, double& d1, double& d2) {
                h = -0.5 * u * u * inv_su2; d1 = -u * inv_su2; d2 = -inv_su2;
                for (int a = 0; a < sz; ++a) {
                    const double r = exp_z(a, u);
                    h += dd[a] * (bw[a] - u * inv_eps) - r;
                    d1 += (r - dd[a]) * inv_eps;
                    d2 -= r * inv_eps * inv_eps;
                }
            }, su, mu, sc);
            const double log_jac = std::log(kSqrt2 * sc) + log_c;
            Eigen::MatrixXd rk(sz, nn), zk(sz, nn);
            for (int k = 0; k < nn; ++k) {
                const double b = mu + kSqrt2 * sc * agh.nodes[k];
                bk[k] = b;
                double l = agh_base[k] + log_jac - 0.5 * b * b * inv_su2 + const_g;
                for (int a = 0; a < sz; ++a) {
                    const double z = bw[a] - b * inv_eps, r = exp_z(a, b);
                    l += dd[a] * z - r;
                    rk(a, k) = r; zk(a, k) = z;
                }
                lt[k] = l;
            }
            const double lg = log_sum_exp_weights(lt, post);
            if (!std::isfinite(lg)) return false;
            out -= lg;
            // direct terms (log-likelihood sense): rg = E[d log f / d eta], dlse = E[d / d log sigma_eps], dlsu
            Eigen::VectorXd rg = Eigen::VectorXd::Zero(sz);
            double dlse = 0.0, dlsu = 0.0, S1 = 0.0, S2 = 0.0;
            for (int k = 0; k < nn; ++k) {
                const double pw = post[k];
                if (pw < 1e-15) continue;
                double sum_s = 0.0;
                for (int a = 0; a < sz; ++a) {
                    const double r = rk(a, k), z = zk(a, k), dlf = (r - dd[a]) * inv_eps;
                    sum_s += dlf;
                    rg[a] += pw * dlf;
                    dlse += pw * (r * z - dd[a] * (z + 1.0));
                }
                dlsu += pw * (bk[k] * bk[k] * inv_su2 - 1.0);
                const double A = sum_s - bk[k] * inv_su2;
                S1 += pw * A;
                S2 += pw * A * kSqrt2 * agh.nodes[k];
            }
            // centre and scale terms: parameters eta_1..eta_sz, log sigma_eps, log s_u
            Eigen::VectorXd hut(sz + 2), huut(sz + 2), dmu(sz + 2), ds(sz + 2);
            hut[sz] = 0.0; huut[sz] = 0.0;
            double sum_d2 = 0.0, sum_d3 = 0.0;
            for (int a = 0; a < sz; ++a) {
                const double z = bw[a] - mu * inv_eps, r = exp_z(a, mu);
                const double d2 = -r * inv_eps * inv_eps, d3 = r * inv_eps * inv_eps * inv_eps;
                hut[a] = d2; huut[a] = d3;
                hut[sz] += (dd[a] - (z + 1.0) * r) * inv_eps;
                huut[sz] += (z + 2.0) * r * inv_eps * inv_eps;
                sum_d2 += d2; sum_d3 += d3;
            }
            const double Hc = sum_d2 - inv_su2;
            if (std::isfinite(Hc) && Hc < 0.0) {
                hut[sz + 1] = 2.0 * mu * inv_su2;
                huut[sz + 1] = 2.0 * inv_su2;
                glmm::adaptive_gh_centre_derivatives(hut, huut, sum_d3, Hc, sc, dmu, ds);
                const double cs = S2 + 1.0 / sc;
                for (int a = 0; a < sz; ++a) rg[a] += S1 * dmu[a] + cs * ds[a];
                dlse += S1 * dmu[sz] + cs * ds[sz];
                dlsu += S1 * dmu[sz + 1] + cs * ds[sz + 1];
            }
            for (int a = 0; a < sz; ++a) {
                const int row = rows[a];
                ru[unit_g[row]] += rg[a];
                g.segment(nm, p) -= rg[a] * Xg.row(row).transpose();
            }
            g[0] -= dlse;
            g[nm + p] -= dlsu;
        }
        return true;
    }
    double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const override { return eval(th, grad, nullptr); }
    Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const override {
        Eigen::VectorXd r;
        if (!std::isfinite(eval(th, nullptr, &r))) return Eigen::VectorXd::Constant(n_units, kNaN);
        return r;
    }
    Eigen::VectorXd default_start() const override {
        Eigen::VectorXd th = Eigen::VectorXd::Zero(dim());
        if (fam.fam == Fam::CUMLOGIT && has_gh) {
            const int K = fam.K;
            std::vector<double> cnt(K, 0.0);
            for (int i = 0; i < yg.size(); ++i) {
                const int j = static_cast<int>(std::lround(yg[i]));
                if (j >= 1 && j <= K) cnt[j - 1] += 1.0;
            }
            double cum = 0.0;
            const double tot = static_cast<double>(yg.size());
            for (int k = 0; k < K - 1; ++k) {
                cum += cnt[k];
                const double pk = std::min(std::max((cum + 0.5) / (tot + 1.0), 1e-4), 1.0 - 1e-4);
                th[k] = std::log(pk / (1.0 - pk)) + 1e-3 * k;
            }
        }
        if (has_gh) th[nm + p] = std::log(0.5);
        return th;
    }
};

// ---- Clayton-copula Weibull AFT on pairs plus independent Weibull terms; th = [beta (p), log sigma, log theta] ----
class ClaytonNull : public NullModel {
    const Eigen::MatrixXd& X;
    const Eigen::VectorXd& y;
    const Eigen::VectorXd& dead;
    const std::vector<int>& p1;  // 0-based pair members
    const std::vector<int>& p2;
    std::vector<int> single;
    const int n, p;
    const bool independence;  // theta fixed at 0: th = [beta, log sigma]
public:
    static constexpr double kMaxLogTheta = 6.0;
    ClaytonNull(const Eigen::MatrixXd& X_, const Eigen::VectorXd& y_, const Eigen::VectorXd& dead_,
                const std::vector<int>& p1_, const std::vector<int>& p2_, bool independence_) :
        X(X_), y(y_), dead(dead_), p1(p1_), p2(p2_), n(static_cast<int>(y_.size())), p(static_cast<int>(X_.cols())),
        independence(independence_) {
        std::vector<char> in_pair(n, 0);
        for (size_t k = 0; k < p1.size(); ++k) { in_pair[p1[k]] = 1; in_pair[p2[k]] = 1; }
        for (int i = 0; i < n; ++i) if (!in_pair[i]) single.push_back(i);
        if (independence) { single.clear(); for (int i = 0; i < n; ++i) single.push_back(i); }
    }
    int dim() const override { return p + (independence ? 1 : 2); }
    static double log_A(double a, double b) {  // log(e^a + e^b - 1), a, b >= 0 (as log_sum_exp_clayton)
        const double m = std::max(0.0, std::max(a, b));
        if (m <= 1.0) {
            const double s = std::expm1(a) + std::expm1(b);
            if (s > -1.0) return std::log1p(s);
        }
        const double inner = std::exp(a - m) + std::exp(b - m) - std::exp(-m);
        if (inner <= 0) return m + std::log(std::numeric_limits<double>::min());
        return m + std::log(inner);
    }
    double eval(const Eigen::VectorXd& th, Eigen::VectorXd* grad, Eigen::VectorXd* r) const {
        const double ls = th[p];
        if (!std::isfinite(ls) || std::abs(ls) > 20.0) return kInf;
        const double sig = std::exp(ls);
        double theta = 0.0, lt = -kInf;
        if (!independence) {
            lt = th[p + 1];
            if (!std::isfinite(lt) || lt > kMaxLogTheta || lt < -40.0) return kInf;
            theta = std::exp(lt);
        }
        const Eigen::VectorXd eta = X * th.head(p);
        Eigen::VectorXd lH(n), H(n), lf(n);
        for (int i = 0; i < n; ++i) {
            lH[i] = std::min((std::log(y[i]) - eta[i]) / sig, 700.0);
            H[i] = std::exp(lH[i]);
            lf[i] = lH[i] - ls - std::log(y[i]) - H[i];
        }
        double ll = 0.0, d_ls = 0.0, d_lt = 0.0;
        Eigen::VectorXd de = Eigen::VectorXd::Zero(n);
        if (!independence) {
            for (size_t k = 0; k < p1.size(); ++k) {
                const int i1 = p1[k], i2 = p2[k];
                const double h1 = H[i1], h2 = H[i2], d1 = dead[i1], d2 = dead[i2];
                const double logA = log_A(theta * h1, theta * h2);
                const double r1 = std::exp(theta * h1 - logA), r2 = std::exp(theta * h2 - logA);
                const double dA1 = theta * r1, dA2 = theta * r2, dAt = h1 * r1 + h2 * r2;
                double c, dh1, dh2;  // coefficient on logA; d ll / d h1, h2
                if (d1 < 0.5 && d2 < 0.5) {
                    ll -= logA / theta;
                    d_lt += (logA / (theta * theta) - dAt / theta) * theta;
                    dh1 = -dA1 / theta; dh2 = -dA2 / theta;
                } else if (d1 > 0.5 && d2 < 0.5) {
                    c = -1.0 / theta - 1.0;
                    ll += lf[i1] + c * logA + (theta + 1.0) * h1;
                    d_lt += (logA / (theta * theta) + c * dAt + h1) * theta;
                    dh1 = (theta + 1.0) + c * dA1; dh2 = c * dA2;
                    de[i1] += (H[i1] - 1.0) / sig; d_ls += -1.0 + (H[i1] - 1.0) * lH[i1];
                } else if (d1 < 0.5 && d2 > 0.5) {
                    c = -1.0 / theta - 1.0;
                    ll += lf[i2] + c * logA + (theta + 1.0) * h2;
                    d_lt += (logA / (theta * theta) + c * dAt + h2) * theta;
                    dh1 = c * dA1; dh2 = (theta + 1.0) + c * dA2;
                    de[i2] += (H[i2] - 1.0) / sig; d_ls += -1.0 + (H[i2] - 1.0) * lH[i2];
                } else {
                    c = -1.0 / theta - 2.0;
                    ll += std::log(theta + 1.0) + lf[i1] + lf[i2] + c * logA + (theta + 1.0) * (h1 + h2);
                    d_lt += (1.0 / (theta + 1.0) + logA / (theta * theta) + c * dAt + h1 + h2) * theta;
                    dh1 = (theta + 1.0) + c * dA1; dh2 = (theta + 1.0) + c * dA2;
                    de[i1] += (H[i1] - 1.0) / sig; de[i2] += (H[i2] - 1.0) / sig;
                    d_ls += -2.0 + (H[i1] - 1.0) * lH[i1] + (H[i2] - 1.0) * lH[i2];
                }
                // dh/deta = -h / sigma; dh/dlog sigma = -h lH.
                de[i1] += dh1 * (-h1 / sig); de[i2] += dh2 * (-h2 / sig);
                d_ls += dh1 * (-h1 * lH[i1]) + dh2 * (-h2 * lH[i2]);
            }
        }
        for (int i : single) {
            if (dead[i] > 0.5) { ll += lf[i]; de[i] += (H[i] - 1.0) / sig; d_ls += -1.0 + (H[i] - 1.0) * lH[i]; }
            else { ll -= H[i]; de[i] += H[i] / sig; d_ls += H[i] * lH[i]; }
        }
        if (!std::isfinite(ll)) return kInf;
        if (grad) {
            grad->resize(dim());
            grad->head(p) = -X.transpose() * de;
            (*grad)[p] = -d_ls;
            if (!independence) (*grad)[p + 1] = -d_lt;
            if (!grad->allFinite()) return kInf;
        }
        if (r) *r = de;
        return -ll;
    }
    double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const override { return eval(th, grad, nullptr); }
    Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const override {
        Eigen::VectorXd r;
        if (!std::isfinite(eval(th, nullptr, &r))) return Eigen::VectorXd::Constant(n, kNaN);
        return r;
    }
    Eigen::VectorXd default_start() const override {
        Eigen::VectorXd th = Eigen::VectorXd::Zero(dim());
        Eigen::VectorXd ly(n);
        for (int i = 0; i < n; ++i) ly[i] = std::log(y[i]);
        if (p > 0) {
            Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr(X);
            th.head(p) = qr.solve(ly);
            if (!th.head(p).allFinite()) th.head(p).setZero();
        }
        const Eigen::VectorXd e = ly - X * th.head(p);
        const double sd = std::sqrt(e.squaredNorm() / std::max(1, n - 1));
        th[p] = std::log(std::max(0.1, std::isfinite(sd) ? sd : 1.0));
        if (!independence) th[p + 1] = std::log(0.5);
        return th;
    }
};

// ---- GEE (exchangeable within pairs) ----
inline double gee_var(double mu, bool binomial) { return binomial ? std::max(mu * (1.0 - mu), 1e-10) : std::max(mu, 1e-10); }
inline double gee_dmu(double mu, bool binomial) { return binomial ? mu * (1.0 - mu) : mu; }
inline double gee_mean(double eta, bool binomial) { return binomial ? expit(eta) : std::exp(std::min(eta, 700.0)); }

struct GEEState {
    Eigen::VectorXd mu, resid, U, r;  // U: estimating function on X; r: per-unit treatment-direction weights
    Eigen::MatrixXd B;                // D' V^-1 D
    double alpha = 0.0;
};

// alpha by fast_gee.cpp's moment estimator (n_params = p), unless fixed.
inline double gee_alpha(const GEEState& s, const Groups& gr, bool binomial, int p) {
    const int n = static_cast<int>(s.resid.size());
    double num = 0.0, pearson = 0.0;
    int pairs = 0;
    for (int i = 0; i < n; ++i) { const double ri = s.resid[i] / std::sqrt(gee_var(s.mu[i], binomial)); pearson += ri * ri; }
    for (size_t g = 0; g < gr.start.size(); ++g) {
        if (gr.size[g] < 2) continue;
        for (int a = 0; a < gr.size[g]; ++a)
            for (int b = a + 1; b < gr.size[g]; ++b) {
                const int i = gr.order[gr.start[g] + a], j = gr.order[gr.start[g] + b];
                num += s.resid[i] / std::sqrt(gee_var(s.mu[i], binomial)) * s.resid[j] / std::sqrt(gee_var(s.mu[j], binomial));
                ++pairs;
            }
    }
    const double phi_den = static_cast<double>(n - p), a_den = static_cast<double>(pairs - p);
    if (phi_den <= 0.0 || a_den <= 0.0) return 0.0;
    const double phi = pearson / phi_den;
    if (!std::isfinite(phi) || phi <= 0.0) return 0.0;
    return std::min(std::max(num / (a_den * phi), -0.95), 0.95);
}

inline GEEState gee_eval(const Eigen::MatrixXd& X, const Eigen::VectorXd& y, const Groups& gr, bool binomial,
                         const Eigen::VectorXd& beta, double alpha_fixed) {
    const int n = static_cast<int>(y.size()), p = static_cast<int>(X.cols());
    GEEState s;
    const Eigen::VectorXd eta = X * beta;
    s.mu.resize(n); s.resid.resize(n); s.r = Eigen::VectorXd::Zero(n);
    for (int i = 0; i < n; ++i) { s.mu[i] = gee_mean(eta[i], binomial); s.resid[i] = y[i] - s.mu[i]; }
    s.alpha = std::isfinite(alpha_fixed) ? alpha_fixed : gee_alpha(s, gr, binomial, p);
    s.U = Eigen::VectorXd::Zero(p);
    s.B = Eigen::MatrixXd::Zero(p, p);
    for (size_t g = 0; g < gr.start.size(); ++g) {
        const int sz = gr.size[g];
        if (sz == 1) {
            const int i = gr.order[gr.start[g]];
            const double v = gee_var(s.mu[i], binomial), d = gee_dmu(s.mu[i], binomial);
            s.r[i] = d * s.resid[i] / v;
            s.U += s.r[i] * X.row(i).transpose();
            s.B += (d * d / v) * X.row(i).transpose() * X.row(i);
        } else {
            const int i1 = gr.order[gr.start[g]], i2 = gr.order[gr.start[g] + 1];
            const double v1 = gee_var(s.mu[i1], binomial), v2 = gee_var(s.mu[i2], binomial);
            const double d1 = gee_dmu(s.mu[i1], binomial), d2 = gee_dmu(s.mu[i2], binomial);
            const double det = v1 * v2 * (1.0 - s.alpha * s.alpha);
            const double V11 = v2 / det, V22 = v1 / det, V12 = -(s.alpha * std::sqrt(v1) * std::sqrt(v2)) / det;
            const double z1 = V11 * s.resid[i1] + V12 * s.resid[i2], z2 = V12 * s.resid[i1] + V22 * s.resid[i2];
            s.r[i1] = d1 * z1; s.r[i2] = d2 * z2;
            s.U += s.r[i1] * X.row(i1).transpose() + s.r[i2] * X.row(i2).transpose();
            const Eigen::VectorXd a1 = d1 * X.row(i1).transpose(), a2 = d2 * X.row(i2).transpose();
            s.B += V11 * a1 * a1.transpose() + V22 * a2 * a2.transpose() + V12 * (a1 * a2.transpose() + a2 * a1.transpose());
        }
    }
    return s;
}

} // namespace edi_rand_score_kk_mixed

// The GEE null fit (X with its intercept, y, cluster ids: pairs share an id, singletons their own) from `start` (or the
// independence-GLM-free default: intercept at the link of mean(y)) by Fisher scoring, the working correlation
// re-estimated each step (or fixed at `alpha_fixed` when finite), and the per-unit treatment-direction scores
// r_i = d_i [V_g^-1 (y_g - mu_g)]_i. Returns unit_scores, beta, alpha, null_score (U on X), max_abs_null_score,
// converged, accepted, separated, iterations, n_zeroed.
edi::ResultMap kk_gee_null_unit_scores_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                                const Eigen::Ref<const Eigen::VectorXd>& y,
                                                const std::vector<int>& gid, const std::string& family,
                                                const Eigen::Ref<const Eigen::VectorXd>& start, double alpha_fixed,
                                                int maxit, double zero_tol) {
    namespace ns = edi_rand_score_kk_mixed;
    const int n = static_cast<int>(y.size()), p = static_cast<int>(X.cols());
    if (X.rows() != n || static_cast<int>(gid.size()) != n)
        throw std::invalid_argument("kk gee null scores: X, y and group_id must have the same number of units");
    if (family != "binomial" && family != "poisson")
        throw std::invalid_argument("kk gee null scores: family must be 'binomial' or 'poisson'");
    const bool binomial = family == "binomial";
    for (int i = 0; i < n; ++i)
        if (!std::isfinite(y[i]) || y[i] < 0.0 || (binomial && y[i] > 1.0))
            throw std::invalid_argument("kk gee null scores: y out of range for the family");
    const ns::Groups gr = ns::make_groups(gid);
    for (int s : gr.size) if (s > 2) throw std::invalid_argument("kk gee null scores: a cluster has more than two units");
    const Eigen::MatrixXd Xd = X;
    const Eigen::VectorXd yd = y;
    Eigen::VectorXd beta = Eigen::VectorXd::Zero(p);
    if (start.size() == p && start.allFinite()) beta = start;
    else if (p > 0) {
        const double m = std::min(std::max(yd.mean(), 1e-6), binomial ? 1.0 - 1e-6 : 1e300);
        beta[0] = binomial ? std::log(m / (1.0 - m)) : std::log(m);
    }
    ns::GEEState s = ns::gee_eval(Xd, yd, gr, binomial, beta, alpha_fixed);
    const double gtol = ns::gtol_converged(n);
    int it = 0;
    for (; it < maxit; ++it) {
        if (!s.U.allFinite() || ns::max_abs(s.U) <= gtol) break;
        Eigen::LDLT<Eigen::MatrixXd> ldlt(s.B);
        Eigen::VectorXd step = (ldlt.info() == Eigen::Success) ? Eigen::VectorXd(ldlt.solve(s.U)) : Eigen::VectorXd(s.B.colPivHouseholderQr().solve(s.U));
        if (!step.allFinite()) break;
        const double smax = ns::max_abs(step), cap = std::max(5.0, ns::max_abs(beta));
        if (smax > cap) step *= cap / smax;
        bool moved = false;
        double t = 1.0;
        const double cur = ns::max_abs(s.U);
        for (int ls = 0; ls < 40; ++ls, t *= 0.5) {
            const Eigen::VectorXd bn = beta + t * step;
            ns::GEEState sn = ns::gee_eval(Xd, yd, gr, binomial, bn, alpha_fixed);
            if (sn.U.allFinite() && ns::max_abs(sn.U) < cur) { beta = bn; s = sn; moved = true; break; }
        }
        if (!moved) break;
    }
    const bool finite = s.U.allFinite() && s.r.allFinite();
    const double gmax = finite ? ns::max_abs(s.U) : ns::kInf;
    const bool separated = finite && ns::all_below(s.r, zero_tol);
    int n_zeroed = 0;
    const Eigen::VectorXd r = ns::zero_small(s.r, zero_tol, n_zeroed);
    return edi::ResultMap()
        .set("unit_scores", r)
        .set("beta", beta)
        .set("alpha", s.alpha)
        .set("null_score", s.U)
        .set("max_abs_null_score", gmax)
        .set("converged", finite && gmax <= gtol)
        .set("accepted", finite && (gmax <= ns::gtol_accepted(n) || separated))
        .set("separated", separated)
        .set("iterations", it)
        .set("n_zeroed", n_zeroed);
}

// The Gaussian LMM null fit (X with its intercept; params [beta, log s_e, log s_b] as fast_gaussian_lmm_cpp's `b`)
// polished from `start` and its per-unit scores. Returns the null_fit_summary fields.
edi::ResultMap kk_lmm_null_unit_scores_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                                const Eigen::Ref<const Eigen::VectorXd>& y,
                                                const std::vector<int>& gid,
                                                const Eigen::Ref<const Eigen::VectorXd>& start,
                                                int maxit, double zero_tol) {
    namespace ns = edi_rand_score_kk_mixed;
    const int n = static_cast<int>(y.size());
    if (X.rows() != n || static_cast<int>(gid.size()) != n)
        throw std::invalid_argument("kk lmm null scores: X, y and group_id must have the same number of units");
    if (!y.allFinite()) throw std::invalid_argument("kk lmm null scores: y must be finite");
    const Eigen::MatrixXd Xd = X;
    const Eigen::VectorXd yd = y;
    ns::LMMNull m(Xd, yd, gid);
    int n_starts = 0;
    const ns::PolishResult fit = ns::best_polish(m, Eigen::VectorXd(start), maxit, ns::gtol_converged(n), n_starts);
    return ns::null_fit_summary(m, fit, n, n_starts, zero_tol);
}

// The random-intercept GLMM null fit: GH rows (design Xg, response yg, aux = event indicator for "weibull", group ids,
// 0-based unit of each row) of row family `family` ("poisson", "ztpoisson", "logistic", "cumlogit" with K categories,
// "weibull"), plus fixed rows (Xf, yf; "logistic" or "poisson"; unit_a scored +, unit_b scored -, -1 none), on n_units
// units. Params [model params (cumulative logit: K - 1 increasing thresholds; weibull: log sigma), beta, log s (when GH
// rows)]. Returns the null_fit_summary fields.
edi::ResultMap kk_glmm_null_unit_scores_internal(const std::string& family, int K,
                                                 const Eigen::Ref<const Eigen::MatrixXd>& Xg,
                                                 const Eigen::Ref<const Eigen::VectorXd>& yg,
                                                 const Eigen::Ref<const Eigen::VectorXd>& auxg,
                                                 const std::vector<int>& gid, const std::vector<int>& unit_g,
                                                 const std::string& fixed_family,
                                                 const Eigen::Ref<const Eigen::MatrixXd>& Xf,
                                                 const Eigen::Ref<const Eigen::VectorXd>& yf,
                                                 const std::vector<int>& unit_a, const std::vector<int>& unit_b,
                                                 int n_units, const Eigen::Ref<const Eigen::VectorXd>& start,
                                                 int n_gh, int maxit, double zero_tol) {
    namespace ns = edi_rand_score_kk_mixed;
    ns::RowFamily fam{ns::parse_family(family), K};
    const int ng = static_cast<int>(Xg.rows()), nf = static_cast<int>(Xf.rows());
    if (yg.size() != ng || static_cast<int>(gid.size()) != ng || static_cast<int>(unit_g.size()) != ng ||
        (auxg.size() != 0 && auxg.size() != ng))
        throw std::invalid_argument("kk glmm null scores: the GH rows' inputs must have one entry per row");
    if (yf.size() != nf || static_cast<int>(unit_a.size()) != nf || static_cast<int>(unit_b.size()) != nf)
        throw std::invalid_argument("kk glmm null scores: the fixed rows' inputs must have one entry per row");
    if (ng > 0 && nf > 0 && Xg.cols() != Xf.cols())
        throw std::invalid_argument("kk glmm null scores: Xg and Xf must have the same columns");
    if (ng == 0 && nf == 0) throw std::invalid_argument("kk glmm null scores: no rows");
    if (fam.fam == ns::Fam::CUMLOGIT && K < 2) throw std::invalid_argument("kk glmm null scores: K must be at least 2");
    if (fixed_family != "logistic" && fixed_family != "poisson" && fixed_family != "none")
        throw std::invalid_argument("kk glmm null scores: fixed_family must be 'logistic', 'poisson' or 'none'");
    if (nf > 0 && fixed_family == "none") throw std::invalid_argument("kk glmm null scores: fixed rows need a fixed_family");
    for (int k = 0; k < ng; ++k) {
        if (unit_g[k] < 0 || unit_g[k] >= n_units) throw std::invalid_argument("kk glmm null scores: unit index out of range");
        if (!std::isfinite(yg[k])) throw std::invalid_argument("kk glmm null scores: y must be finite");
        if (fam.fam == ns::Fam::WEIBULL && !(yg[k] > 0.0)) throw std::invalid_argument("kk glmm null scores: survival times must be positive");
        if (fam.fam == ns::Fam::CUMLOGIT && (yg[k] < 1.0 || yg[k] > K)) throw std::invalid_argument("kk glmm null scores: y must be in 1..K");
    }
    for (int k = 0; k < nf; ++k)
        if (unit_a[k] < 0 || unit_a[k] >= n_units || unit_b[k] >= n_units)
            throw std::invalid_argument("kk glmm null scores: unit index out of range");
    const Eigen::MatrixXd Xgd = Xg, Xfd = Xf;
    const Eigen::VectorXd ygd = yg, auxd = auxg, yfd = yf;
    ns::MixedNull m(fam, Xgd, ygd, auxd, gid, unit_g, fixed_family == "logistic", Xfd, yfd, unit_a, unit_b, n_units, n_gh);
    int n_starts = 0;
    const ns::PolishResult fit = ns::best_polish(m, Eigen::VectorXd(start), maxit, ns::gtol_converged(n_units), n_starts);
    return ns::null_fit_summary(m, fit, n_units, n_starts, zero_tol);
}

// The Clayton-copula Weibull AFT null fit (X with its intercept; pairs 0-based; params [beta, log sigma, log theta] as
// fast_clayton_weibull_aft_optim_cpp) and its per-unit scores. When the free fit runs to log theta < -12 (or does not
// converge there) the independence fit (theta = 0, params [beta, log sigma]) is used if its one-sided theta score at 0,
// taken as the free model's log-theta gradient at log theta = -20 divided by theta, is not positive. Returns the
// null_fit_summary fields plus independence.
edi::ResultMap kk_clayton_null_unit_scores_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                                    const Eigen::Ref<const Eigen::VectorXd>& y,
                                                    const Eigen::Ref<const Eigen::VectorXd>& dead,
                                                    const std::vector<int>& p1, const std::vector<int>& p2,
                                                    const Eigen::Ref<const Eigen::VectorXd>& start,
                                                    int maxit, double zero_tol) {
    namespace ns = edi_rand_score_kk_mixed;
    const int n = static_cast<int>(y.size());
    if (X.rows() != n || dead.size() != n || p1.size() != p2.size())
        throw std::invalid_argument("kk clayton null scores: X, y, dead and the pairs must agree");
    for (int i = 0; i < n; ++i) if (!(y[i] > 0.0) || !std::isfinite(y[i])) throw std::invalid_argument("kk clayton null scores: times must be positive");
    for (size_t k = 0; k < p1.size(); ++k)
        if (p1[k] < 0 || p1[k] >= n || p2[k] < 0 || p2[k] >= n || p1[k] == p2[k])
            throw std::invalid_argument("kk clayton null scores: pair index out of range");
    const Eigen::MatrixXd Xd = X;
    const Eigen::VectorXd yd = y, dd = dead;
    ns::ClaytonNull free_m(Xd, yd, dd, p1, p2, false);
    int n_starts = 0;
    ns::PolishResult fit = ns::best_polish(free_m, Eigen::VectorXd(start), maxit, ns::gtol_converged(n), n_starts);
    const int p = static_cast<int>(X.cols());
    const bool free_ok = std::isfinite(fit.nll) && ns::max_abs(fit.grad) <= ns::gtol_accepted(n);
    if (!p1.empty() && (!free_ok || fit.th[p + 1] < -12.0)) {
        ns::ClaytonNull ind_m(Xd, yd, dd, p1, p2, true);
        Eigen::VectorXd st;
        if (std::isfinite(fit.nll)) st = fit.th.head(p + 1);
        int ns_ind = 0;
        const ns::PolishResult fi = ns::best_polish(ind_m, st, maxit, ns::gtol_converged(n), ns_ind);
        if (std::isfinite(fi.nll)) {
            Eigen::VectorXd th_b(p + 2), gb(p + 2);
            th_b.head(p + 1) = fi.th; th_b[p + 1] = -20.0;
            const double fb = free_m.nll(th_b, &gb);
            const double theta_score = std::isfinite(fb) ? -gb[p + 1] / std::exp(-20.0) : ns::kNaN;
            if (std::isfinite(theta_score) && theta_score <= 1e-6 * std::max(1, n)) {
                edi::ResultMap out = ns::null_fit_summary(ind_m, fi, n, n_starts + ns_ind, zero_tol);
                out.set("independence", true);
                out.set("theta_score_at_zero", theta_score);
                return out;
            }
        }
    }
    edi::ResultMap out = ns::null_fit_summary(free_m, fit, n, n_starts, zero_tol);
    out.set("independence", false);
    return out;
}

#ifndef EDI_CORE_ONLY
namespace {
std::vector<int> rs_kkm_ivec(Rcpp::Nullable<Rcpp::IntegerVector> v, int n, int offset, int fill) {
    std::vector<int> out(n, fill);
    if (v.isNull()) return out;
    Rcpp::IntegerVector iv(v.get());
    if (iv.size() != n) Rcpp::stop("an index vector has the wrong length");
    for (int i = 0; i < n; ++i) out[i] = (iv[i] == NA_INTEGER) ? fill : iv[i] - offset;
    return out;
}
Eigen::VectorXd rs_kkm_dvec(Rcpp::Nullable<Rcpp::NumericVector> v) {
    if (v.isNull()) return Eigen::VectorXd(0);
    Rcpp::NumericVector nv(v.get());
    return Eigen::Map<const Eigen::VectorXd>(nv.begin(), nv.size());
}
Eigen::MatrixXd rs_kkm_dmat(Rcpp::Nullable<Rcpp::NumericMatrix> v, int ncol) {
    if (v.isNull()) return Eigen::MatrixXd(0, ncol);
    Rcpp::NumericMatrix m(v.get());
    return Eigen::Map<const Eigen::MatrixXd>(m.begin(), m.nrow(), m.ncol());
}
} // namespace

// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-9): thin wrapper of
// kk_gee_null_unit_scores_internal(). alpha NULL: estimated (the null fit's working correlation).
// [[Rcpp::export]]
List kk_gee_null_unit_scores_cpp(const Rcpp::NumericMatrix& X, const Rcpp::NumericVector& y,
                                 const Rcpp::IntegerVector& group_id, std::string family,
                                 Rcpp::Nullable<Rcpp::NumericVector> start = R_NilValue,
                                 Rcpp::Nullable<Rcpp::NumericVector> alpha = R_NilValue,
                                 int maxit = 200, double zero_tol = 1e-6) {
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), X.nrow(), X.ncol());
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    std::vector<int> gid(group_id.begin(), group_id.end());
    const Eigen::VectorXd a = rs_kkm_dvec(alpha);
    edi::ResultMap res;
    try {
        res = kk_gee_null_unit_scores_internal(map_X, map_y, gid, family, rs_kkm_dvec(start),
            a.size() ? a[0] : std::numeric_limits<double>::quiet_NaN(), maxit, zero_tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

// v1.1.0-TODO-300: thin wrapper of kk_lmm_null_unit_scores_internal().
// [[Rcpp::export]]
List kk_lmm_null_unit_scores_cpp(const Rcpp::NumericMatrix& X, const Rcpp::NumericVector& y,
                                 const Rcpp::IntegerVector& group_id,
                                 Rcpp::Nullable<Rcpp::NumericVector> start = R_NilValue,
                                 int maxit = 200, double zero_tol = 1e-6) {
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), X.nrow(), X.ncol());
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    std::vector<int> gid(group_id.begin(), group_id.end());
    edi::ResultMap res;
    try {
        res = kk_lmm_null_unit_scores_internal(map_X, map_y, gid, rs_kkm_dvec(start), maxit, zero_tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

// v1.1.0-TODO-300: thin wrapper of kk_glmm_null_unit_scores_internal(). unit (GH rows), unit_a and unit_b are 1-based
// (unit_b NA or 0: none); unit NULL: GH row k is unit k.
// [[Rcpp::export]]
List kk_glmm_null_unit_scores_cpp(std::string family, const Rcpp::NumericMatrix& X, const Rcpp::NumericVector& y,
                                  const Rcpp::IntegerVector& group_id, int n_units,
                                  Rcpp::Nullable<Rcpp::IntegerVector> unit = R_NilValue,
                                  Rcpp::Nullable<Rcpp::NumericVector> aux = R_NilValue, int K = 0,
                                  std::string fixed_family = "none",
                                  Rcpp::Nullable<Rcpp::NumericMatrix> X_fixed = R_NilValue,
                                  Rcpp::Nullable<Rcpp::NumericVector> y_fixed = R_NilValue,
                                  Rcpp::Nullable<Rcpp::IntegerVector> unit_a = R_NilValue,
                                  Rcpp::Nullable<Rcpp::IntegerVector> unit_b = R_NilValue,
                                  Rcpp::Nullable<Rcpp::NumericVector> start = R_NilValue,
                                  int n_gh = 20, int maxit = 200, double zero_tol = 1e-6) {
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), X.nrow(), X.ncol());
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    const int ng = X.nrow();
    std::vector<int> gid(group_id.begin(), group_id.end());
    std::vector<int> ug(ng);
    if (unit.isNull()) std::iota(ug.begin(), ug.end(), 0); else ug = rs_kkm_ivec(unit, ng, 1, -1);
    const Eigen::MatrixXd Xf = rs_kkm_dmat(X_fixed, X.ncol());
    const int nf = static_cast<int>(Xf.rows());
    const Eigen::VectorXd yf = rs_kkm_dvec(y_fixed);
    std::vector<int> ua = rs_kkm_ivec(unit_a, nf, 1, -1), ub = rs_kkm_ivec(unit_b, nf, 1, -1);
    for (int& b : ub) if (b < 0) b = -1;
    edi::ResultMap res;
    try {
        res = kk_glmm_null_unit_scores_internal(family, K, map_X, map_y, rs_kkm_dvec(aux), gid, ug, fixed_family, Xf, yf,
            ua, ub, n_units, rs_kkm_dvec(start), n_gh, maxit, zero_tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

// v1.1.0-TODO-300: thin wrapper of kk_clayton_null_unit_scores_internal(). pair_idx: 1-based, one row per pair.
// [[Rcpp::export]]
List kk_clayton_null_unit_scores_cpp(const Rcpp::NumericMatrix& X, const Rcpp::NumericVector& y,
                                     const Rcpp::NumericVector& dead, const Rcpp::IntegerMatrix& pair_idx,
                                     Rcpp::Nullable<Rcpp::NumericVector> start = R_NilValue,
                                     int maxit = 200, double zero_tol = 1e-6) {
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), X.nrow(), X.ncol());
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    Eigen::Map<const Eigen::VectorXd> map_d(dead.begin(), dead.size());
    if (pair_idx.nrow() > 0 && pair_idx.ncol() != 2) Rcpp::stop("pair_idx must have two columns");
    std::vector<int> p1(pair_idx.nrow()), p2(pair_idx.nrow());
    for (int k = 0; k < pair_idx.nrow(); ++k) { p1[k] = pair_idx(k, 0) - 1; p2[k] = pair_idx(k, 1) - 1; }
    edi::ResultMap res;
    try {
        res = kk_clayton_null_unit_scores_internal(map_X, map_y, map_d, p1, p2, rs_kkm_dvec(start), maxit, zero_tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}
#endif // EDI_CORE_ONLY
