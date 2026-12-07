#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include <algorithm>
#include <cmath>
#include <limits>
#include <stdexcept>
#include <string>
#include <vector>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-7): the proportion classes' score randomization
// statistic T(w) = sum_i w_i r_i, where r_i is unit i's contribution to the score of the treatment coefficient at the
// null fit (the class's model with every term that contains w removed, on a w-free null design). The treatment enters
// the mean's linear predictor as beta_T w_i, so r_i = d log f(y_i) / d eta_i at the null fit.
//
// Models:
//   "fractional_logit" (InferencePropFractionalLogit, InferencePropGCompMeanDiff's working model): the Bernoulli
//        quasi-log-likelihood sum_i {y_i eta_i - log(1 + e^eta_i)} with y_i in [0, 1]; r_i = y_i - mu_i. The
//        quasi-binomial dispersion only rescales T, so it does not enter.
//   "beta" (InferencePropBetaRegr): Ferrari and Cribari-Neto's beta regression, mean expit(eta), precision phi (a
//        nuisance parameter estimated in the null fit; parameters [beta, log phi] as fast_beta_regression_cpp()).
//        r_i = phi (y*_i - mu*_i) mu_i (1 - mu_i), y* = logit(y), mu* = digamma(mu phi) - digamma((1 - mu) phi),
//        the same per-unit derivative the kernel's gradient sums. y must lie strictly inside (0, 1) (the class
//        squeezes exact 0 / 1 responses first, sanitize_beta_response()). The fitted mean is clamped at 1e-8 from
//        the bounds, as in the kernel.
//   ZOIB (InferencePropZeroOneInflatedBetaRegr, zoib_null_unit_scores_internal()): the likelihood factorizes into a
//        beta regression of the interior responses (0 < y < 1) and a three-category multinomial logit of
//        (y = 0, y = 1, interior), interior the reference category (the class's softmax). The null fit drops w from
//        all three parts. Plan rule 4: the conditional estimand (the beta part's beta_T) scores the interior units'
//        beta scores (boundary units 0); the marginal mean difference scores the information-weighted direction of
//        DECISION-v1.1.0-TODO-300n (b): with u^b, u^0 = 1{y = 0} - p0, u^1 = 1{y = 1} - p1 the three parts' per-unit
//        eta-derivatives, a the gradient of the marginal mean difference in the three treatment coefficients at the
//        null fit, and I the w-free per-unit expected information of each part's eta summed over all units,
//        r = (a_b / I_b) u^b + [u^0 u^1] I_01^-1 (a_0, a_1)' (the multinomial part's 2 x 2 information, as both
//        categories are one part; an empty category is left out, a part with information at rounding level gets
//        weight 0).
//
// The null fit. The class's own kernel gives the start where it has one (fast_beta_regression_cpp,
// fast_logistic_regression_cpp on the null design); the cores polish it by damped Newton (Levenberg-Marquardt, Armijo
// backtracking, analytic gradient, central-difference Hessian), exactly as the ordinal and survival cores
// (rand_score_ordinal.cpp, rand_score_survival.cpp; DECISION-v1.1.0-TODO-300q). Tolerances (gradient of the null
// log-likelihood, every parameter): converged at max |g| <= 1e-10 max(1, n); accepted (used) at <= 1e-6 max(1, n), or
// when every unit score is below zero_tol (a null fit running off to infinity because a covariate separates every
// unit); otherwise accepted = FALSE and the R hook returns NULL (null fit unavailable). Scores with |r_i| < zero_tol
// (1e-6) are set to 0 (DECISION-v1.1.0-TODO-300o / -300q carried over; for ZOIB each part's scores before weighting).

namespace edi_rand_score_proportion {

constexpr double kInf = std::numeric_limits<double>::infinity();
constexpr double kNaN = std::numeric_limits<double>::quiet_NaN();
constexpr double kMuEps = 1e-8;  // fast_beta_regression.cpp's clamp of the fitted mean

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

inline double expit(double x) {
    if (x >= 0.0) return 1.0 / (1.0 + std::exp(-x));
    const double e = std::exp(x);
    return e / (1.0 + e);
}
inline double log1pexp(double x) { return x > 0.0 ? x + std::log1p(std::exp(-x)) : std::log1p(std::exp(x)); }
inline double clamp_mu(double mu) { return std::min(std::max(mu, kMuEps), 1.0 - kMuEps); }

// Least-squares coefficients of z on X (a default start; X's span normally contains the intercept).
inline Eigen::VectorXd ls_start(const Eigen::MatrixXd& X, const Eigen::VectorXd& z) {
    if (X.cols() == 0) return Eigen::VectorXd(0);
    Eigen::VectorXd b = X.colPivHouseholderQr().solve(z);
    if (!b.allFinite()) b.setZero();
    return b;
}

class NullModel {
public:
    virtual ~NullModel() = default;
    virtual int dim() const = 0;
    virtual double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const = 0;
    virtual Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const = 0;
    virtual Eigen::VectorXd default_start() const = 0;
};

// ---- fractional logit (Bernoulli quasi-likelihood) ----
class FracLogitNull : public NullModel {
    const Eigen::MatrixXd& X;
    const Eigen::VectorXd& y;
    const int n, p;
public:
    FracLogitNull(const Eigen::MatrixXd& X_, const Eigen::VectorXd& y_) :
        X(X_), y(y_), n(static_cast<int>(y_.size())), p(static_cast<int>(X_.cols())) {}
    int dim() const override { return p; }
    double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const override {
        const Eigen::VectorXd eta = X * th;
        if (!eta.allFinite()) return kInf;
        double f = 0.0;
        Eigen::VectorXd res(n);
        for (int i = 0; i < n; ++i) {
            f += log1pexp(eta[i]) - y[i] * eta[i];
            res[i] = expit(eta[i]) - y[i];
        }
        if (grad) *grad = X.transpose() * res;
        return std::isfinite(f) ? f : kInf;
    }
    Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const override {
        const Eigen::VectorXd eta = X * th;
        Eigen::VectorXd r(n);
        for (int i = 0; i < n; ++i) r[i] = y[i] - expit(eta[i]);
        return r;
    }
    Eigen::VectorXd default_start() const override {
        const double ybar = std::min(std::max(y.mean(), 1e-3), 1.0 - 1e-3);
        return ls_start(X, Eigen::VectorXd::Constant(n, std::log(ybar / (1.0 - ybar))));
    }
};

// ---- beta regression, parameters [beta, log phi] ----
class BetaNull : public NullModel {
    const Eigen::MatrixXd& X;
    const Eigen::VectorXd& y;
    const int n, p;
    Eigen::VectorXd log_y, log1_y, y_star;
public:
    BetaNull(const Eigen::MatrixXd& X_, const Eigen::VectorXd& y_) :
        X(X_), y(y_), n(static_cast<int>(y_.size())), p(static_cast<int>(X_.cols())) {
        log_y.resize(n); log1_y.resize(n); y_star.resize(n);
        for (int i = 0; i < n; ++i) {
            if (!(y[i] > 0.0 && y[i] < 1.0)) throw std::invalid_argument("beta null scores: y must lie strictly inside (0, 1)");
            log_y[i] = std::log(y[i]);
            log1_y[i] = std::log1p(-y[i]);
            y_star[i] = log_y[i] - log1_y[i];
        }
    }
    int dim() const override { return p + 1; }
    double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const override {
        const Eigen::VectorXd eta = X * th.head(p);
        const double lphi = th[p];
        if (!eta.allFinite() || !std::isfinite(lphi) || lphi > 30.0 || lphi < -30.0) return kInf;
        const double phi = std::exp(lphi);
        const double lg_phi = std::lgamma(phi), dg_phi = fast_digamma(phi);
        double f = 0.0, d_lphi = 0.0;
        Eigen::VectorXd wg(n);
        for (int i = 0; i < n; ++i) {
            const double mu = clamp_mu(expit(eta[i]));
            const double a = mu * phi, b = (1.0 - mu) * phi;
            f -= lg_phi - std::lgamma(a) - std::lgamma(b) + (a - 1.0) * log_y[i] + (b - 1.0) * log1_y[i];
            const double dga = fast_digamma(a), dgb = fast_digamma(b);
            wg[i] = phi * (dga - dgb - y_star[i]) * mu * (1.0 - mu);
            d_lphi -= phi * (dg_phi - mu * dga - (1.0 - mu) * dgb + mu * log_y[i] + (1.0 - mu) * log1_y[i]);
        }
        if (grad) {
            grad->resize(p + 1);
            grad->head(p) = X.transpose() * wg;
            (*grad)[p] = d_lphi;
        }
        return std::isfinite(f) ? f : kInf;
    }
    Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const override {
        const Eigen::VectorXd eta = X * th.head(p);
        const double phi = std::exp(th[p]);
        Eigen::VectorXd r(n);
        for (int i = 0; i < n; ++i) {
            const double mu = clamp_mu(expit(eta[i]));
            r[i] = phi * (y_star[i] - (fast_digamma(mu * phi) - fast_digamma((1.0 - mu) * phi))) * mu * (1.0 - mu);
        }
        return r;
    }
    // Per-unit expected information of eta_i at th (phi^2 (psi'(a) + psi'(b)) (mu (1 - mu))^2), every row of Xall.
    Eigen::VectorXd eta_information(const Eigen::VectorXd& th, const Eigen::MatrixXd& Xall, Eigen::VectorXd& mu_out) const {
        const Eigen::VectorXd eta = Xall * th.head(p);
        const double phi = std::exp(th[p]);
        Eigen::VectorXd info(eta.size());
        mu_out.resize(eta.size());
        for (int i = 0; i < eta.size(); ++i) {
            const double mu = clamp_mu(expit(eta[i]));
            mu_out[i] = mu;
            const double v = mu * (1.0 - mu);
            info[i] = phi * phi * (fast_trigamma(mu * phi) + fast_trigamma((1.0 - mu) * phi)) * v * v;
        }
        return info;
    }
    Eigen::VectorXd default_start() const override {
        Eigen::VectorXd th(p + 1);
        th.head(p) = ls_start(X, y_star);
        const Eigen::VectorXd eta = X * th.head(p);
        double num = 0.0, den = 0.0;
        for (int i = 0; i < n; ++i) {
            const double mu = clamp_mu(expit(eta[i]));
            num += mu * (1.0 - mu);
            den += (y[i] - mu) * (y[i] - mu);
        }
        double phi = (den > 0.0) ? num / den - 1.0 : 10.0;
        if (!std::isfinite(phi) || phi < 0.5) phi = 0.5;
        th[p] = std::log(std::min(phi, 1e6));
        return th;
    }
};

// ---- multinomial logit of (y = 0, y = 1, interior), interior the reference ----
// Only the categories present in y are modelled (an empty category has probability 0, the boundary MLE).
class ZeroOneNull : public NullModel {
    const Eigen::MatrixXd& Z;
    const int n, q;
    std::vector<int> cats;      // present categories among {0 (y = 0), 1 (y = 1)}
    Eigen::VectorXd z0, z1;
public:
    ZeroOneNull(const Eigen::MatrixXd& Z_, const Eigen::VectorXd& y) :
        Z(Z_), n(static_cast<int>(y.size())), q(static_cast<int>(Z_.cols())) {
        z0 = Eigen::VectorXd::Zero(n); z1 = Eigen::VectorXd::Zero(n);
        for (int i = 0; i < n; ++i) { if (y[i] <= 0.0) z0[i] = 1.0; else if (y[i] >= 1.0) z1[i] = 1.0; }
        if (z0.sum() > 0.0) cats.push_back(0);
        if (z1.sum() > 0.0) cats.push_back(1);
    }
    const std::vector<int>& categories() const { return cats; }
    int dim() const override { return q * static_cast<int>(cats.size()); }
    // p0, p1 (0 for an absent category) and the interior probability at th.
    void probs(const Eigen::VectorXd& th, const Eigen::MatrixXd& Zr, Eigen::VectorXd& p0, Eigen::VectorXd& p1, Eigen::VectorXd& pm) const {
        const int m = static_cast<int>(Zr.rows());
        Eigen::VectorXd e0 = Eigen::VectorXd::Constant(m, -kInf), e1 = Eigen::VectorXd::Constant(m, -kInf);
        for (int k = 0; k < static_cast<int>(cats.size()); ++k) {
            const Eigen::VectorXd eta = Zr * th.segment(k * q, q);
            if (cats[k] == 0) e0 = eta; else e1 = eta;
        }
        p0.resize(m); p1.resize(m); pm.resize(m);
        for (int i = 0; i < m; ++i) {
            const double c = std::max(0.0, std::max(e0[i], e1[i]));
            const double a0 = std::exp(e0[i] - c), a1 = std::exp(e1[i] - c), am = std::exp(-c);
            const double s = a0 + a1 + am;
            p0[i] = a0 / s; p1[i] = a1 / s; pm[i] = am / s;
        }
    }
    double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const override {
        if (!th.allFinite()) return kInf;
        Eigen::VectorXd p0, p1, pm;
        probs(th, Z, p0, p1, pm);
        double f = 0.0;
        for (int i = 0; i < n; ++i) {
            const double pr = z0[i] > 0.5 ? p0[i] : (z1[i] > 0.5 ? p1[i] : pm[i]);
            if (!(pr > 0.0)) return kInf;
            f -= std::log(pr);
        }
        if (grad) {
            grad->resize(dim());
            for (int k = 0; k < static_cast<int>(cats.size()); ++k)
                grad->segment(k * q, q) = (cats[k] == 0) ? Eigen::VectorXd(-Z.transpose() * (z0 - p0))
                                                         : Eigen::VectorXd(-Z.transpose() * (z1 - p1));
        }
        return std::isfinite(f) ? f : kInf;
    }
    // u0 = 1{y = 0} - p0 and u1 = 1{y = 1} - p1 as the two columns (an absent category's column is 0).
    Eigen::MatrixXd part_scores(const Eigen::VectorXd& th) const {
        Eigen::VectorXd p0, p1, pm;
        probs(th, Z, p0, p1, pm);
        Eigen::MatrixXd U(n, 2);
        U.col(0) = z0 - p0;
        U.col(1) = z1 - p1;
        return U;
    }
    Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const override {
        const Eigen::MatrixXd U = part_scores(th);
        return U.col(0) + U.col(1);
    }
    Eigen::VectorXd default_start() const override {
        Eigen::VectorXd th = Eigen::VectorXd::Zero(dim());
        const double fm = std::max(static_cast<double>(n) - z0.sum() - z1.sum(), 0.5);
        for (int k = 0; k < static_cast<int>(cats.size()); ++k) {
            const double fk = std::max(cats[k] == 0 ? z0.sum() : z1.sum(), 0.5);
            th.segment(k * q, q) = ls_start(Z, Eigen::VectorXd::Constant(n, std::log(fk / fm)));
        }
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

// One fitted part: polished fit, its raw and zeroed unit scores and its acceptance.
struct PartFit {
    PolishResult fit;
    Eigen::VectorXd r_raw, r;
    double gmax = kInf;
    bool accepted = false, separated = false;
    int n_starts = 0, n_zeroed = 0;
};

inline PartFit fit_part(const NullModel& m, int n, const Eigen::VectorXd& start, int maxit, double zero_tol) {
    PartFit out;
    out.fit = best_polish(m, start, maxit, gtol_converged(n), out.n_starts);
    const bool finite = std::isfinite(out.fit.nll);
    out.gmax = finite ? max_abs(out.fit.grad) : kInf;
    out.r_raw = finite ? m.unit_scores(out.fit.th) : Eigen::VectorXd::Constant(n, kNaN);
    out.separated = finite && all_below(out.r_raw, zero_tol);
    out.r = zero_small(out.r_raw, zero_tol, out.n_zeroed);
    out.accepted = finite && out.r_raw.allFinite() && (out.gmax <= gtol_accepted(n) || out.separated);
    return out;
}

inline Eigen::MatrixXd rows_of(const Eigen::MatrixXd& X, const std::vector<int>& idx) {
    Eigen::MatrixXd out(static_cast<int>(idx.size()), X.cols());
    for (int k = 0; k < static_cast<int>(idx.size()); ++k) out.row(k) = X.row(idx[k]);
    return out;
}

} // namespace edi_rand_score_proportion

// The null fit of `model` ("beta" or "fractional_logit") on the null design X (its intercept column included, no
// treatment column), polished from `start` (beta: [coefficients, log phi]; fractional logit: coefficients; empty =
// the default start only), and its per-unit treatment scores. Returns unit_scores, params, null_score (the null
// log-likelihood's gradient), max_abs_null_score, converged, accepted, separated, iterations, n_starts, n_zeroed,
// neg_loglik.
edi::ResultMap proportion_null_unit_scores_internal(const std::string& model,
                                                    const Eigen::Ref<const Eigen::MatrixXd>& X,
                                                    const Eigen::Ref<const Eigen::VectorXd>& y,
                                                    const Eigen::Ref<const Eigen::VectorXd>& start,
                                                    int maxit, double zero_tol) {
    namespace ns = edi_rand_score_proportion;
    const int n = static_cast<int>(y.size());
    if (X.rows() != n) throw std::invalid_argument("proportion null scores: X and y must have the same number of units");
    for (int i = 0; i < n; ++i)
        if (!std::isfinite(y[i]) || y[i] < 0.0 || y[i] > 1.0) throw std::invalid_argument("proportion null scores: y must lie in [0, 1]");
    const Eigen::MatrixXd Xd = X;
    const Eigen::VectorXd yv = y;
    ns::PartFit pf;
    if (model == "fractional_logit") {
        ns::FracLogitNull m(Xd, yv);
        pf = ns::fit_part(m, n, Eigen::VectorXd(start), maxit, zero_tol);
    } else if (model == "beta") {
        ns::BetaNull m(Xd, yv);
        pf = ns::fit_part(m, n, Eigen::VectorXd(start), maxit, zero_tol);
    } else {
        throw std::invalid_argument("proportion null scores: unknown model '" + model + "'");
    }
    return edi::ResultMap()
        .set("unit_scores", pf.r)
        .set("params", pf.fit.th)
        .set("null_score", Eigen::VectorXd(-pf.fit.grad))
        .set("max_abs_null_score", pf.gmax)
        .set("converged", std::isfinite(pf.fit.nll) && pf.fit.converged)
        .set("accepted", pf.accepted)
        .set("separated", pf.separated)
        .set("iterations", pf.fit.iterations)
        .set("n_starts", pf.n_starts)
        .set("n_zeroed", pf.n_zeroed)
        .set("neg_loglik", pf.fit.nll);
}

// The zero/one-inflated beta null fit: the beta part on the interior rows of X_beta (every row's null design, the
// intercept included, no treatment column) and the multinomial (y = 0, y = 1, interior) part on X_zero_one, both
// polished, and the per-unit scores in the direction of the estimand ("conditional": the beta part's beta_T;
// "marginal": the information-weighted direction of the marginal mean difference, see the header comment). Returns
// unit_scores, the part scores (beta_scores: 0 for boundary units; zero_scores, one_scores), beta_params,
// zero_one_params (the present categories' coefficients, zero first), categories (0 / 1 present), gradient (a_b, a_0,
// a_1), information (I_b, I_00, I_01, I_11), weights (beta, zero, one), the parts' max_abs_null_score / converged,
// accepted, iterations, n_interior.
edi::ResultMap zoib_null_unit_scores_internal(const Eigen::Ref<const Eigen::VectorXd>& y,
                                              const Eigen::Ref<const Eigen::MatrixXd>& X_beta,
                                              const Eigen::Ref<const Eigen::MatrixXd>& X_zero_one,
                                              const std::string& direction,
                                              const Eigen::Ref<const Eigen::VectorXd>& start_beta,
                                              int maxit, double zero_tol) {
    namespace ns = edi_rand_score_proportion;
    const int n = static_cast<int>(y.size());
    if (X_beta.rows() != n || X_zero_one.rows() != n)
        throw std::invalid_argument("zoib null scores: y, X_beta and X_zero_one must have the same number of units");
    if (direction != "conditional" && direction != "marginal")
        throw std::invalid_argument("zoib null scores: direction must be 'conditional' or 'marginal'");
    std::vector<int> interior;
    for (int i = 0; i < n; ++i) {
        if (!std::isfinite(y[i]) || y[i] < 0.0 || y[i] > 1.0) throw std::invalid_argument("zoib null scores: y must lie in [0, 1]");
        if (y[i] > 0.0 && y[i] < 1.0) interior.push_back(i);
    }
    const int n_int = static_cast<int>(interior.size());
    const int p = static_cast<int>(X_beta.cols());
    const Eigen::MatrixXd Xb_all = X_beta;
    const Eigen::MatrixXd Xb = ns::rows_of(Xb_all, interior);
    Eigen::VectorXd yb(n_int);
    for (int k = 0; k < n_int; ++k) yb[k] = y[interior[k]];
    edi::ResultMap out;
    Eigen::VectorXd beta_scores = Eigen::VectorXd::Zero(n);
    bool beta_ok = false;
    ns::PartFit bf;
    Eigen::VectorXd beta_params = Eigen::VectorXd::Constant(p + 1, ns::kNaN);
    if (n_int > p + 1) {
        ns::BetaNull bm(Xb, yb);
        bf = ns::fit_part(bm, n_int, Eigen::VectorXd(start_beta), maxit, zero_tol);
        beta_ok = bf.accepted;
        beta_params = bf.fit.th;
        for (int k = 0; k < n_int; ++k) beta_scores[interior[k]] = bf.r[k];
    }
    out.set("beta_scores", beta_scores)
       .set("beta_params", beta_params)
       .set("beta_max_abs_null_score", bf.gmax)
       .set("beta_converged", std::isfinite(bf.fit.nll) && bf.fit.converged)
       .set("n_interior", n_int);
    if (direction == "conditional") {
        return out.set("unit_scores", beta_scores)
                  .set("accepted", beta_ok)
                  .set("iterations", bf.fit.iterations);
    }
    // marginal: the multinomial part and the information-weighted combination
    const Eigen::MatrixXd Z = X_zero_one;
    const Eigen::VectorXd yv = y;
    ns::ZeroOneNull zm(Z, yv);
    const std::vector<int>& cats = zm.categories();
    ns::PartFit zf;
    bool zo_ok = true;
    Eigen::VectorXd zo_params(0);
    Eigen::MatrixXd U = Eigen::MatrixXd::Zero(n, 2);
    Eigen::VectorXd p0 = Eigen::VectorXd::Zero(n), p1 = Eigen::VectorXd::Zero(n), pm = Eigen::VectorXd::Ones(n);
    if (!cats.empty()) {
        zf = ns::fit_part(zm, n, Eigen::VectorXd(0), maxit, zero_tol);
        zo_ok = zf.accepted;
        zo_params = zf.fit.th;
        if (std::isfinite(zf.fit.nll)) {
            U = zm.part_scores(zf.fit.th);
            int nz = 0;
            for (int c = 0; c < 2; ++c) U.col(c) = ns::zero_small(U.col(c), zero_tol, nz);
            zm.probs(zf.fit.th, Z, p0, p1, pm);
        }
    }
    Eigen::VectorXd grad = Eigen::VectorXd::Constant(3, ns::kNaN), info = Eigen::VectorXd::Constant(4, ns::kNaN);
    Eigen::VectorXd weights = Eigen::VectorXd::Zero(3);
    Eigen::VectorXd r = Eigen::VectorXd::Constant(n, ns::kNaN);
    const bool ok = beta_ok && zo_ok;
    if (ok) {
        ns::BetaNull bm(Xb, yb);
        Eigen::VectorXd mu;
        const Eigen::VectorXd ib = bm.eta_information(beta_params, Xb_all, mu);
        double a_b = 0.0, a_0 = 0.0, a_1 = 0.0, I_b = 0.0, I00 = 0.0, I01 = 0.0, I11 = 0.0;
        for (int i = 0; i < n; ++i) {
            a_b += pm[i] * mu[i] * (1.0 - mu[i]);
            a_0 -= p0[i] * (p1[i] + pm[i] * mu[i]);
            a_1 += p1[i] * (1.0 - p1[i] - pm[i] * mu[i]);
            I_b += pm[i] * ib[i];
            I00 += p0[i] * (1.0 - p0[i]);
            I01 -= p0[i] * p1[i];
            I11 += p1[i] * (1.0 - p1[i]);
        }
        a_b /= n; a_0 /= n; a_1 /= n;
        grad << a_b, a_0, a_1;
        info << I_b, I00, I01, I11;
        const double tiny = 1e-10 * std::max(1, n);
        if (I_b > tiny) weights[0] = a_b / I_b;
        const bool has0 = std::find(cats.begin(), cats.end(), 0) != cats.end() && I00 > tiny;
        const bool has1 = std::find(cats.begin(), cats.end(), 1) != cats.end() && I11 > tiny;
        if (has0 && has1) {
            Eigen::Matrix2d I2;
            I2 << I00, I01, I01, I11;
            Eigen::LDLT<Eigen::Matrix2d> ldlt(I2);
            const double det = I00 * I11 - I01 * I01;
            if (ldlt.info() == Eigen::Success && det > tiny * std::max(I00, I11)) {
                const Eigen::Vector2d c = ldlt.solve(Eigen::Vector2d(a_0, a_1));
                weights[1] = c[0]; weights[2] = c[1];
            }
        } else if (has0) {
            weights[1] = a_0 / I00;
        } else if (has1) {
            weights[2] = a_1 / I11;
        }
        r = weights[0] * beta_scores + weights[1] * U.col(0) + weights[2] * U.col(1);
    }
    return out.set("unit_scores", r)
              .set("zero_scores", Eigen::VectorXd(U.col(0)))
              .set("one_scores", Eigen::VectorXd(U.col(1)))
              .set("zero_one_params", zo_params)
              .set("categories", [&]() { Eigen::VectorXd c(static_cast<int>(cats.size())); for (int k = 0; k < c.size(); ++k) c[k] = cats[k]; return c; }())
              .set("zero_one_max_abs_null_score", cats.empty() ? 0.0 : zf.gmax)
              .set("zero_one_converged", cats.empty() || (std::isfinite(zf.fit.nll) && zf.fit.converged))
              .set("gradient", grad)
              .set("information", info)
              .set("weights", weights)
              .set("accepted", ok && r.allFinite())
              .set("iterations", bf.fit.iterations + (cats.empty() ? 0 : zf.fit.iterations));
}

#ifndef EDI_CORE_ONLY
// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-7): thin wrapper of
// proportion_null_unit_scores_internal(). model: "beta" or "fractional_logit"; start NULL: default start only.
// [[Rcpp::export]]
List proportion_null_unit_scores_cpp(std::string model, const Rcpp::NumericMatrix& X, const Rcpp::NumericVector& y,
                                     Rcpp::Nullable<Rcpp::NumericVector> start = R_NilValue,
                                     int maxit = 200, double zero_tol = 1e-6) {
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), X.nrow(), X.ncol());
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    Eigen::VectorXd st(0);
    if (start.isNotNull()) {
        Rcpp::NumericVector sv(start.get());
        st = Eigen::Map<const Eigen::VectorXd>(sv.begin(), sv.size());
    }
    edi::ResultMap res;
    try {
        res = proportion_null_unit_scores_internal(model, map_X, map_y, st, maxit, zero_tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

// v1.1.0-TODO-300 (plan TODO-7): thin wrapper of zoib_null_unit_scores_internal(). direction: "conditional" or
// "marginal"; start_beta ([coefficients, log phi] of the interior beta part) NULL: default start only.
// [[Rcpp::export]]
List zoib_null_unit_scores_cpp(const Rcpp::NumericVector& y, const Rcpp::NumericMatrix& X_beta,
                               const Rcpp::NumericMatrix& X_zero_one, std::string direction = "conditional",
                               Rcpp::Nullable<Rcpp::NumericVector> start_beta = R_NilValue,
                               int maxit = 200, double zero_tol = 1e-6) {
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    Eigen::Map<const Eigen::MatrixXd> map_Xb(X_beta.begin(), X_beta.nrow(), X_beta.ncol());
    Eigen::Map<const Eigen::MatrixXd> map_Z(X_zero_one.begin(), X_zero_one.nrow(), X_zero_one.ncol());
    Eigen::VectorXd st(0);
    if (start_beta.isNotNull()) {
        Rcpp::NumericVector sv(start_beta.get());
        st = Eigen::Map<const Eigen::VectorXd>(sv.begin(), sv.size());
    }
    edi::ResultMap res;
    try {
        res = zoib_null_unit_scores_internal(map_y, map_Xb, map_Z, direction, st, maxit, zero_tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}
#endif // EDI_CORE_ONLY
