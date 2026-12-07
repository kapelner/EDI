#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include "_rand_score_helpers.h"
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

// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-8): the survival classes' score randomization
// statistic T(w) = sum_i w_i r_i, where r_i is unit i's contribution to the score of the treatment coefficient at the
// null fit (the class's model with the treatment term removed; the null design never carries w, and the censoring
// indicators are data, so the fit does not depend on the assignment).
//
// Models:
//   Cox (InferenceSurvivalCoxPHRegr, InferenceSurvivalStratCoxPHRegr, InferenceSurvivalKKLWACoxPHOneLik,
//        InferenceSurvivalKKStratCoxPHOneLik). The Breslow partial likelihood (every Cox class fits Breslow ties:
//        risk set {j : y_j >= t}, d_k tied events at t_k share one denominator), optionally stratified. At beta_T = 0
//        the treatment score is sum_i w_i M_i with M_i = dead_i - exp(eta_i) Lambda_0s(y_i), the Breslow martingale
//        residual of the null fit (Lambda_0s(t) = sum over the stratum's event times t_k <= t of d_k / S0(t_k)): with
//        no covariates and one stratum, sum_i w_i M_i is the log-rank statistic (observed minus expected treated
//        events); with strata, the stratified log-rank statistic. r_i = M_i.
//   Weibull AFT (InferenceSurvivalWeibullRegr, InferenceSurvivalKKWeibullMarginal). log T = eta + sigma eps, eps
//        standard extreme-value (minimum), eta = x' beta (intercept in x), parameters [beta, log sigma] as the
//        package's Weibull kernels. With z = (log t - eta) / sigma, unit i's log-likelihood derivative in eta is
//        (exp(z) - 1) / sigma for an event, exp(z) / sigma for a right-censored time, and
//        (u_L S_L - u_R S_R) / (sigma (S_L - S_R)) for a time censored in (L, R] (u = exp(z) at the bound, S = exp(-u),
//        left-censored: L = 0, S_L = 1, u_L S_L = 0), the general-censoring likelihood of
//        fast_weibull_regression.cpp. The treatment enters eta as + beta_T w (a positive coefficient lengthens times,
//        the class's reported log time ratio), so r_i = d log L_i / d eta_i at the null fit.
//
// The null fit. Each class's own C++ kernel (fast_coxph_regression_cpp / fast_stratified_coxph_regression_cpp /
// fast_weibull_regression_cpp / fast_weibull_regression_general_cpp on the w-free null design) gives the start; the
// cores here polish it by damped Newton (Levenberg-Marquardt, Armijo backtracking) on the null log-likelihood with its
// analytic gradient and a central-difference Hessian of that gradient, exactly as the ordinal cores
// (rand_score_ordinal.cpp; DECISION-v1.1.0-TODO-300q). The Cox kernel's convergence test is on the change of the
// objective, not the gradient, and the Weibull L-BFGS stops at a gradient tolerance, so neither is guaranteed at the
// stationary point the score needs. Tolerances (gradient of the null log-likelihood, every parameter): converged when
// max |g| <= 1e-10 max(1, n); accepted (used) when max |g| <= 1e-6 max(1, n), or when every unit score is already
// below zero_tol (a null fit running off to infinity because a covariate separates every unit); otherwise the export
// reports accepted = FALSE and the R hook returns NULL (null fit unavailable). Scores with |r_i| < zero_tol (1e-6)
// are set to 0, as for the incidence and ordinal classes (DECISION-v1.1.0-TODO-300o / -300q). The Cox partial
// log-likelihood is concave; covariates that are linearly dependent once each stratum's baseline absorbs a constant
// (constant within every stratum, or collinear after within-stratum centring) are dropped first (rank-revealing QR,
// w-free), and the Newton step is damped, so a coefficient running off to infinity (a covariate level with no events)
// grows geometrically while its gradient decays.

namespace edi_rand_score_survival {

constexpr double kInf = std::numeric_limits<double>::infinity();
constexpr double kNaN = std::numeric_limits<double>::quiet_NaN();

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

// ---- Cox (Breslow ties, optional strata) ----
class CoxNull : public NullModel {
    const Eigen::MatrixXd& X;
    const Eigen::VectorXd& y;
    const Eigen::VectorXd& dead;
    const int n, p;
    // Each stratum's units sorted by time, ascending; groups of equal times (start offsets into the sorted list).
    std::vector<std::vector<int>> order;
    std::vector<std::vector<int>> group_start;
public:
    CoxNull(const Eigen::MatrixXd& X_, const Eigen::VectorXd& y_, const Eigen::VectorXd& dead_, const std::vector<int>& strata) :
        X(X_), y(y_), dead(dead_), n(static_cast<int>(y_.size())), p(static_cast<int>(X_.cols())) {
        std::map<int, std::vector<int>> by;
        for (int i = 0; i < n; ++i) by[strata[i]].push_back(i);
        for (auto& kv : by) {
            std::vector<int> idx = kv.second;
            std::stable_sort(idx.begin(), idx.end(), [&](int a, int b) { return y[a] < y[b]; });
            std::vector<int> gs;
            for (int k = 0; k < static_cast<int>(idx.size()); ++k)
                if (k == 0 || y[idx[k]] != y[idx[k - 1]]) gs.push_back(k);
            gs.push_back(static_cast<int>(idx.size()));
            order.push_back(idx);
            group_start.push_back(gs);
        }
    }
    int n_strata() const { return static_cast<int>(order.size()); }
    int dim() const override { return p; }
    // eta and exp(eta - c_s) per unit (c_s the stratum's maximum eta, so the largest term is 1).
    void linear_predictor(const Eigen::VectorXd& th, Eigen::VectorXd& eta, Eigen::VectorXd& e) const {
        eta = (p > 0) ? Eigen::VectorXd(X * th) : Eigen::VectorXd::Zero(n);
        e.resize(n);
        for (const auto& idx : order) {
            double c = -kInf;
            for (int i : idx) c = std::max(c, eta[i]);
            for (int i : idx) e[i] = std::exp(eta[i] - c);
        }
    }
    double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const override {
        if (grad) grad->setZero(p);
        Eigen::VectorXd eta, e;
        linear_predictor(th, eta, e);
        if (!eta.allFinite()) return kInf;
        double f = 0.0;
        Eigen::VectorXd S1(p), sx(p);
        for (int s = 0; s < n_strata(); ++s) {
            const auto& idx = order[s];
            const auto& gs = group_start[s];
            double c = -kInf;
            for (int i : idx) c = std::max(c, eta[i]);
            double S0 = 0.0;
            S1.setZero();
            for (int g = static_cast<int>(gs.size()) - 2; g >= 0; --g) {
                double se = 0.0;
                int d = 0;
                sx.setZero();
                for (int k = gs[g]; k < gs[g + 1]; ++k) {
                    const int i = idx[k];
                    S0 += e[i];
                    if (p > 0) S1.noalias() += e[i] * X.row(i).transpose();
                    if (dead[i] > 0.5) { ++d; se += eta[i]; if (p > 0) sx.noalias() += X.row(i).transpose(); }
                }
                if (d == 0) continue;
                if (!(S0 > 0.0)) return kInf;
                f -= se - d * (std::log(S0) + c);
                if (grad && p > 0) grad->noalias() -= sx - (static_cast<double>(d) / S0) * S1;
            }
        }
        return std::isfinite(f) ? f : kInf;
    }
    // Breslow martingale residuals M_i = dead_i - exp(eta_i) Lambda_0s(y_i).
    Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const override {
        Eigen::VectorXd eta, e;
        linear_predictor(th, eta, e);
        Eigen::VectorXd r = Eigen::VectorXd::Constant(n, kNaN);
        if (!eta.allFinite()) return r;
        for (int s = 0; s < n_strata(); ++s) {
            const auto& idx = order[s];
            const auto& gs = group_start[s];
            const int G = static_cast<int>(gs.size()) - 1;
            std::vector<double> dlam(G, 0.0);
            double S0 = 0.0;
            for (int g = G - 1; g >= 0; --g) {
                int d = 0;
                for (int k = gs[g]; k < gs[g + 1]; ++k) { S0 += e[idx[k]]; if (dead[idx[k]] > 0.5) ++d; }
                if (d > 0) dlam[g] = (S0 > 0.0) ? d / S0 : kNaN;
            }
            double cum = 0.0;
            for (int g = 0; g < G; ++g) {
                cum += dlam[g];
                for (int k = gs[g]; k < gs[g + 1]; ++k) {
                    const int i = idx[k];
                    r[i] = (dead[i] > 0.5 ? 1.0 : 0.0) - e[i] * cum;
                }
            }
        }
        return r;
    }
    Eigen::VectorXd default_start() const override { return Eigen::VectorXd::Zero(p); }
};

// ---- Weibull AFT (exact, right-, left- and interval-censored rows) ----
class WeibullNull : public NullModel {
    const Eigen::MatrixXd& X;
    const int n, p;
    // kind: 0 exact (time t), 1 right-censored at t, 2 censored in (L, R] (L = 0: left-censored; R = Inf: right)
    std::vector<int> kind;
    std::vector<double> t, L, R;
    // per-unit log-likelihood and its derivatives in eta (de) and log sigma (ds); false when not finite
    bool unit(int i, double eta, double sigma, double& ll, double& de, double& ds) const {
        const double ls = std::log(sigma);
        if (kind[i] == 0 || kind[i] == 1) {
            const double z = std::min((std::log(t[i]) - eta) / sigma, 700.0);
            const double u = std::exp(z);
            if (kind[i] == 0) {
                ll = z - ls - std::log(t[i]) - u;
                de = (u - 1.0) / sigma;
                ds = u * z - z - 1.0;
            } else {
                ll = -u;
                de = u / sigma;
                ds = z * u;
            }
        } else {
            const bool left = !(L[i] > 0.0);
            const bool right = !std::isfinite(R[i]);
            double SL = 1.0, uSL = 0.0, wuSL = 0.0, SR = 0.0, uSR = 0.0, wuSR = 0.0;
            if (!left) {
                const double a = std::min((std::log(L[i]) - eta) / sigma, 700.0);
                const double u = std::exp(a);
                SL = std::exp(-u); uSL = u * SL; wuSL = a * uSL;
            }
            if (!right) {
                const double b = std::min((std::log(R[i]) - eta) / sigma, 700.0);
                const double u = std::exp(b);
                SR = std::exp(-u); uSR = u * SR; wuSR = b * uSR;
            }
            const double D = SL - SR;
            if (!(D > 0.0)) return false;
            ll = std::log(D);
            de = (uSL - uSR) / (sigma * D);
            ds = (wuSL - wuSR) / D;
        }
        return std::isfinite(ll) && std::isfinite(de) && std::isfinite(ds);
    }
public:
    WeibullNull(const Eigen::MatrixXd& X_, const Eigen::VectorXd& y, const Eigen::VectorXd& dead,
                const Eigen::VectorXd& y_L, const Eigen::VectorXd& y_R, bool general) :
        X(X_), n(static_cast<int>(X_.rows())), p(static_cast<int>(X_.cols())), kind(n), t(n, kNaN), L(n, kNaN), R(n, kNaN) {
        for (int i = 0; i < n; ++i) {
            if (!general) {
                if (!(y[i] > 0.0) || !std::isfinite(y[i])) throw std::invalid_argument("weibull null scores: times must be positive and finite");
                kind[i] = dead[i] > 0.5 ? 0 : 1;
                t[i] = y[i];
            } else if (std::isfinite(y[i])) {
                if (!(y[i] > 0.0)) throw std::invalid_argument("weibull null scores: exact times must be positive");
                kind[i] = 0; t[i] = y[i];
            } else {
                kind[i] = 2;
                L[i] = std::isfinite(y_L[i]) ? y_L[i] : 0.0;
                R[i] = y_R[i];
                if (std::isnan(R[i])) R[i] = kInf;
                if (!(R[i] > L[i])) throw std::invalid_argument("weibull null scores: a censoring interval needs y_L < y_R");
            }
        }
    }
    int dim() const override { return p + 1; }
    double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const override {
        const double sigma = std::exp(th[p]);
        if (!(sigma > 0.0) || !std::isfinite(sigma)) return kInf;
        const Eigen::VectorXd eta = X * th.head(p);
        Eigen::VectorXd de_v(n);
        double f = 0.0, gs = 0.0;
        for (int i = 0; i < n; ++i) {
            double ll, de, ds;
            if (!unit(i, eta[i], sigma, ll, de, ds)) return kInf;
            f -= ll; de_v[i] = de; gs += ds;
        }
        if (grad) {
            grad->resize(p + 1);
            grad->head(p) = -(X.transpose() * de_v);
            (*grad)[p] = -gs;
        }
        return f;
    }
    Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const override {
        const double sigma = std::exp(th[p]);
        const Eigen::VectorXd eta = X * th.head(p);
        Eigen::VectorXd r(n);
        for (int i = 0; i < n; ++i) {
            double ll, de, ds;
            r[i] = unit(i, eta[i], sigma, ll, de, ds) ? de : kNaN;
        }
        return r;
    }
    // Least squares of log time (event / censoring / interval lower bound, else upper bound) on X; log sigma from the
    // residual standard deviation.
    Eigen::VectorXd default_start() const override {
        Eigen::VectorXd ly(n);
        for (int i = 0; i < n; ++i) {
            const double v = (kind[i] < 2) ? t[i] : (L[i] > 0.0 ? L[i] : R[i]);
            ly[i] = std::log(v);
        }
        Eigen::VectorXd th = Eigen::VectorXd::Zero(p + 1);
        Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr(X);
        if (p > 0) th.head(p) = qr.solve(ly);
        if (!th.allFinite()) th.setZero();
        const Eigen::VectorXd e = ly - X * th.head(p);
        const double sd = std::sqrt(e.squaredNorm() / std::max(1, n - 1));
        th[p] = std::log(std::max(0.1, std::isfinite(sd) ? sd : 1.0));
        return th;
    }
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

// Damped Newton from th0 (as edi_rand_score_ordinal::polish()). Stops when max |g| <= gtol, or when no step lowers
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

} // namespace edi_rand_score_survival

// The Cox null fit (Breslow ties; strata: one integer id per unit, NULL / all equal = unstratified) polished from
// `start` (coefficients of the columns of X, or empty) and its per-unit Breslow martingale residuals. Columns of X that
// are linearly dependent once each stratum absorbs a constant are dropped first (kept_columns, 1-based). Returns
// unit_scores, beta (on the kept columns), kept_columns, null_score (the null log-likelihood's gradient),
// max_abs_null_score, converged, accepted, separated, iterations, n_starts, n_zeroed, n_strata, neg_loglik.
edi::ResultMap cox_null_unit_scores_internal(const Eigen::Ref<const Eigen::VectorXd>& y,
                                             const Eigen::Ref<const Eigen::VectorXd>& dead,
                                             const Eigen::Ref<const Eigen::MatrixXd>& X,
                                             const std::vector<int>& strata,
                                             const Eigen::Ref<const Eigen::VectorXd>& start,
                                             int maxit, double zero_tol) {
    namespace ns = edi_rand_score_survival;
    const int n = static_cast<int>(y.size());
    if (dead.size() != n || X.rows() != n || static_cast<int>(strata.size()) != n)
        throw std::invalid_argument("cox null scores: y, dead, X and strata must have the same number of units");
    for (int i = 0; i < n; ++i)
        if (!std::isfinite(y[i]) || !std::isfinite(dead[i])) throw std::invalid_argument("cox null scores: y and dead must be finite");
    // Within-stratum centring, then a rank-revealing QR: the kept columns.
    std::vector<int> kept;
    if (X.cols() > 0) {
        Eigen::MatrixXd Xc = X;
        std::map<int, std::vector<int>> by;
        for (int i = 0; i < n; ++i) by[strata[i]].push_back(i);
        for (const auto& kv : by) {
            Eigen::RowVectorXd mean = Eigen::RowVectorXd::Zero(X.cols());
            for (int i : kv.second) mean += X.row(i);
            mean /= static_cast<double>(kv.second.size());
            for (int i : kv.second) Xc.row(i) -= mean;
        }
        kept = edi_rand_score::independent_columns(Xc);
    }
    const Eigen::MatrixXd Xk = edi_rand_score::select_columns(X, kept);
    Eigen::VectorXd st;
    if (start.size() == X.cols() && X.cols() > 0) {
        st.resize(static_cast<int>(kept.size()));
        for (int k = 0; k < static_cast<int>(kept.size()); ++k) st[k] = start[kept[k]];
    }
    const Eigen::VectorXd yv = y, dv = dead;
    ns::CoxNull m(Xk, yv, dv, strata);
    int n_starts = 0;
    const ns::PolishResult fit = ns::best_polish(m, st, maxit, ns::gtol_converged(n), n_starts);
    const bool finite = std::isfinite(fit.nll);
    const double gmax = finite ? ns::max_abs(fit.grad) : ns::kInf;
    const Eigen::VectorXd r_raw = finite ? m.unit_scores(fit.th) : Eigen::VectorXd::Constant(n, ns::kNaN);
    const bool separated = finite && ns::all_below(r_raw, zero_tol);
    int n_zeroed = 0;
    const Eigen::VectorXd r = ns::zero_small(r_raw, zero_tol, n_zeroed);
    Eigen::VectorXi kept_out(static_cast<int>(kept.size()));
    for (int k = 0; k < static_cast<int>(kept.size()); ++k) kept_out[k] = kept[k] + 1;
    return edi::ResultMap()
        .set("unit_scores", r)
        .set("beta", fit.th)
        .set("kept_columns", kept_out)
        .set("null_score", Eigen::VectorXd(-fit.grad))
        .set("max_abs_null_score", gmax)
        .set("converged", finite && fit.converged)
        .set("accepted", finite && r_raw.allFinite() && (gmax <= ns::gtol_accepted(n) || separated))
        .set("separated", separated)
        .set("iterations", fit.iterations)
        .set("n_starts", n_starts)
        .set("n_zeroed", n_zeroed)
        .set("n_strata", m.n_strata())
        .set("neg_loglik", fit.nll);
}

// The Weibull AFT null fit (X with its intercept column, parameters [beta, log sigma]) polished from `start` (or the
// least-squares default) and its per-unit eta-derivatives. general = FALSE: y the event / right-censoring times with
// dead; general = TRUE: y exact times (NA when censored) with the censoring bounds y_L (0 or NA: left-censored) and y_R
// (Inf: right-censored), the convention of fast_weibull_regression_general_cpp(). Returns unit_scores, params,
// null_score, max_abs_null_score, converged, accepted, separated, iterations, n_starts, n_zeroed, neg_loglik.
edi::ResultMap weibull_null_unit_scores_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                                 const Eigen::Ref<const Eigen::VectorXd>& y,
                                                 const Eigen::Ref<const Eigen::VectorXd>& dead,
                                                 const Eigen::Ref<const Eigen::VectorXd>& y_L,
                                                 const Eigen::Ref<const Eigen::VectorXd>& y_R,
                                                 bool general,
                                                 const Eigen::Ref<const Eigen::VectorXd>& start,
                                                 int maxit, double zero_tol) {
    namespace ns = edi_rand_score_survival;
    const int n = static_cast<int>(X.rows());
    if (y.size() != n || (!general && dead.size() != n) || (general && (y_L.size() != n || y_R.size() != n)))
        throw std::invalid_argument("weibull null scores: X, y and the censoring inputs must have the same number of units");
    const Eigen::MatrixXd Xd = X;
    const Eigen::VectorXd yv = y, dv = dead, lv = y_L, rv = y_R;
    ns::WeibullNull m(Xd, yv, dv, lv, rv, general);
    int n_starts = 0;
    const ns::PolishResult fit = ns::best_polish(m, Eigen::VectorXd(start), maxit, ns::gtol_converged(n), n_starts);
    const bool finite = std::isfinite(fit.nll);
    const double gmax = finite ? ns::max_abs(fit.grad) : ns::kInf;
    const Eigen::VectorXd r_raw = finite ? m.unit_scores(fit.th) : Eigen::VectorXd::Constant(n, ns::kNaN);
    const bool separated = finite && ns::all_below(r_raw, zero_tol);
    int n_zeroed = 0;
    const Eigen::VectorXd r = ns::zero_small(r_raw, zero_tol, n_zeroed);
    return edi::ResultMap()
        .set("unit_scores", r)
        .set("params", fit.th)
        .set("null_score", Eigen::VectorXd(-fit.grad))
        .set("max_abs_null_score", gmax)
        .set("converged", finite && fit.converged)
        .set("accepted", finite && r_raw.allFinite() && (gmax <= ns::gtol_accepted(n) || separated))
        .set("separated", separated)
        .set("iterations", fit.iterations)
        .set("n_starts", n_starts)
        .set("n_zeroed", n_zeroed)
        .set("neg_loglik", fit.nll);
}

#ifndef EDI_CORE_ONLY
// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-8): thin wrapper of
// cox_null_unit_scores_internal(). strata NULL: one stratum.
// [[Rcpp::export]]
List cox_null_unit_scores_cpp(const Rcpp::NumericVector& y, const Rcpp::NumericVector& dead, const Rcpp::NumericMatrix& X,
                              Rcpp::Nullable<Rcpp::IntegerVector> strata = R_NilValue,
                              Rcpp::Nullable<Rcpp::NumericVector> start = R_NilValue,
                              int maxit = 200, double zero_tol = 1e-6) {
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    Eigen::Map<const Eigen::VectorXd> map_d(dead.begin(), dead.size());
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), X.nrow(), X.ncol());
    std::vector<int> s(y.size(), 1);
    if (strata.isNotNull()) {
        Rcpp::IntegerVector sv(strata.get());
        if (sv.size() != y.size()) Rcpp::stop("cox_null_unit_scores_cpp: strata must have one id per unit");
        for (int i = 0; i < sv.size(); ++i) s[i] = (sv[i] == NA_INTEGER) ? 0 : sv[i];
    }
    Eigen::VectorXd st(0);
    if (start.isNotNull()) {
        Rcpp::NumericVector sv(start.get());
        st = Eigen::Map<const Eigen::VectorXd>(sv.begin(), sv.size());
    }
    edi::ResultMap res;
    try {
        res = cox_null_unit_scores_internal(map_y, map_d, map_X, s, st, maxit, zero_tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

// v1.1.0-TODO-300: thin wrapper of weibull_null_unit_scores_internal(). y_L / y_R are used only when general = TRUE;
// dead only when general = FALSE.
// [[Rcpp::export]]
List weibull_null_unit_scores_cpp(const Rcpp::NumericMatrix& X, const Rcpp::NumericVector& y,
                                  Rcpp::Nullable<Rcpp::NumericVector> dead = R_NilValue,
                                  Rcpp::Nullable<Rcpp::NumericVector> y_L = R_NilValue,
                                  Rcpp::Nullable<Rcpp::NumericVector> y_R = R_NilValue,
                                  bool general = false,
                                  Rcpp::Nullable<Rcpp::NumericVector> start = R_NilValue,
                                  int maxit = 200, double zero_tol = 1e-6) {
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), X.nrow(), X.ncol());
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    auto vec = [](Rcpp::Nullable<Rcpp::NumericVector> v) {
        if (v.isNull()) return Eigen::VectorXd(0);
        Rcpp::NumericVector vv(v.get());
        return Eigen::VectorXd(Eigen::Map<const Eigen::VectorXd>(vv.begin(), vv.size()));
    };
    const Eigen::VectorXd d = vec(dead), l = vec(y_L), r = vec(y_R), st = vec(start);
    if (!general && d.size() != y.size()) Rcpp::stop("weibull_null_unit_scores_cpp: dead is required when general = FALSE");
    if (general && (l.size() != y.size() || r.size() != y.size()))
        Rcpp::stop("weibull_null_unit_scores_cpp: y_L and y_R are required when general = TRUE");
    edi::ResultMap res;
    try {
        res = weibull_null_unit_scores_internal(map_X, map_y, d, l, r, general, st, maxit, zero_tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}
#endif // EDI_CORE_ONLY
