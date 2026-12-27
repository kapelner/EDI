#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include "ordinal_fixed_link_helpers.h"
#include "_rand_score_helpers.h"
#include <algorithm>
#include <cmath>
#include <limits>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-6): the ordinal classes' score randomization
// statistic T(w) = sum_i w_i r_i, where r_i is unit i's contribution to the score of the treatment coefficient at the
// null fit (the class's model with every term containing w removed; the null design never carries w, so the fit does
// not depend on the assignment). The treatment enters each model's linear predictor eta_i as beta_T w_i, so r_i is
// d log f(y_i) / d eta_i at the null fit, in the direction of the class's reported coefficient (positive pushes y to
// higher categories). y's distinct values, sorted, are the K categories c = 0..K-1 (as every ordinal kernel codes them).
//
// Models (`model`; parameters in the order of the package's kernels, so a null fit from a kernel is a start here):
//   "cumulative"  P(Y <= k) = F(z_k), z_k = alpha_k - x' beta - x_np' B_k (B only with X_nonparallel: the partial
//                 proportional-odds model, one coefficient vector per threshold, stored threshold-major), F the link
//                 CDF ("logit", "probit", "cloglog", "cauchit"; edi_ordinal::cdf / pdf). r = (f(z_{c-1}) - f(z_c)) / pi
//                 with f(z_{-1}) = f(z_{K-1}) = 0 and pi = F(z_c) - F(z_{c-1}). The cloglog kernel writes alpha_k + x'b
//                 and its class reports -b; here every link uses the reported sign.
//   "adjacent_category"  log p_k = sum_{j >= k} (alpha_j - eta) - log-normalizer (fast_adjacent_category_logit.cpp):
//                 r = c - E[c].
//   "continuation_ratio" logit P(Y > j | Y >= j) = alpha_j + eta on the rows j = 0..min(c, K-2)
//                 (fast_continuation_ratio_regression.cpp): r = sum over the unit's rows of (1{c > j} - mu_j).
//   stereotype    P(Y = k) proportional to exp(alpha_k + phi_k eta), alpha_0 = 0, phi_0 = 0, phi_{K-1} = 1, interior phi
//                 from gamma by the cumulative softmax of fast_stereotype_logit.cpp: r = phi_c - sum_k phi_k p_k.
//   KK conditional adjacent-category (InferenceOrdinalKKCondAdjCatLogitRegr): logistic rows on the pairs whose two
//                 units sit in adjacent categories (the only strata of expand_adjacent_category_data_cpp() that are
//                 complete and discordant), y01 = 1{lower-indexed unit is the upper one}, no intercept.
//
// The null fit. Each class's kernel (cumulative, adjacent-category and continuation-ratio solvers; the stereotype
// solver with its multistart) gives the start; the cores here then polish it by damped Newton (Levenberg-Marquardt,
// Armijo backtracking) on the null log-likelihood with its analytic gradient and a central-difference Hessian of that
// gradient. The package's L-BFGS ordinal fits stop short of the MLE (v1.0.7-TODO-148: about 1e-4; the stereotype
// solver's gradient ~5e-3), and the score is a derivative at the null fit, so a fit short of its stationary point
// shifts every r_i. Tolerances (gradient of the null log-likelihood, every parameter): converged when
// max |g| <= 1e-10 max(1, n); the fit is accepted (used) when max |g| <= 1e-6 max(1, n), the stationarity rule of
// the incidence classes (DECISION-v1.1.0-TODO-300o), which also admits a null fit running off to infinity (categories
// separated by a covariate); otherwise the export reports accepted = FALSE and the R hook returns NULL (null fit
// unavailable); a fit whose every score is already below zero_tol (all units separated) is accepted too. Every model's null log-likelihood is concave in its parameters except the cauchit link and the
// stereotype model; for those the start matters and the kernels' starts (stereotype: multistart, polished one by one,
// lowest polished neg-loglik wins) are used. Scores with |r_i| < zero_tol (1e-6) are set to 0, as for the incidence
// classes (DECISION-v1.1.0-TODO-300o: units a covariate separates score ~0 at rounding level).

namespace edi_rand_score_ordinal {

constexpr double kInf = std::numeric_limits<double>::infinity();

inline double expit(double x) {
    if (x >= 0.0) return 1.0 / (1.0 + std::exp(-x));
    const double e = std::exp(x);
    return e / (1.0 + e);
}
// log(expit(x)), stable in both tails.
inline double log_expit(double x) {
    return x >= 0.0 ? -std::log1p(std::exp(-x)) : x - std::log1p(std::exp(x));
}

// Category codes 0..K-1 of y (sorted distinct values).
inline std::vector<int> level_codes(const Eigen::Ref<const Eigen::VectorXd>& y, int& K) {
    std::vector<double> lev(y.data(), y.data() + y.size());
    std::sort(lev.begin(), lev.end());
    lev.erase(std::unique(lev.begin(), lev.end()), lev.end());
    K = static_cast<int>(lev.size());
    std::vector<int> c(y.size());
    for (int i = 0; i < static_cast<int>(y.size()); ++i)
        c[i] = static_cast<int>(std::lower_bound(lev.begin(), lev.end(), y[i]) - lev.begin());
    return c;
}

inline std::vector<double> category_proportions(const std::vector<int>& c, int K) {
    std::vector<double> pr(K, 0.0);
    for (int ci : c) pr[ci] += 1.0;
    for (double& v : pr) v /= static_cast<double>(c.size());
    return pr;
}

inline edi_ordinal::Link parse_link(const std::string& link) {
    if (link == "logit") return edi_ordinal::Link::Logit;
    if (link == "probit") return edi_ordinal::Link::Probit;
    if (link == "cloglog") return edi_ordinal::Link::Cloglog;
    if (link == "cauchit") return edi_ordinal::Link::Cauchit;
    throw std::invalid_argument("ordinal null scores: unknown link \"" + link + "\"");
}

inline double link_quantile(edi_ordinal::Link link, double q) {
    q = std::min(std::max(q, 1e-10), 1.0 - 1e-10);
    switch (link) {
    case edi_ordinal::Link::Logit: return std::log(q / (1.0 - q));
    case edi_ordinal::Link::Probit: return fast_qnorm(q);
    case edi_ordinal::Link::Cloglog: return std::log(-std::log1p(-q));
    case edi_ordinal::Link::Cauchit: return std::tan(M_PI * (q - 0.5));
    }
    return 0.0;
}

// A null model: dim() parameters, the negative log-likelihood with its gradient (+Inf outside the model's support,
// e.g. crossing cumulative probabilities), and the per-unit treatment scores at a parameter value.
class NullModel {
public:
    virtual ~NullModel() = default;
    virtual int dim() const = 0;
    virtual double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const = 0;
    virtual Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const = 0;
    virtual Eigen::VectorXd default_start() const = 0;
};

class CumulativeNull : public NullModel {
    const Eigen::MatrixXd& Xp;
    const Eigen::MatrixXd& Xn;
    const std::vector<int>& c;
    const int K, n, p1, p2;
    const edi_ordinal::Link link;
    // z_k for unit i; dz_k / d(alpha_k) = 1, d / d(beta) = -x, d / d(B_k) = -x_np.
    double z(const Eigen::VectorXd& th, int i, int k, double xb) const {
        double v = th[k] - xb;
        const int off = (K - 1) + p1 + k * p2;
        for (int j = 0; j < p2; ++j) v -= Xn(i, j) * th[off + j];
        return v;
    }
    double xbeta(const Eigen::VectorXd& th, int i) const {
        double v = 0.0;
        for (int j = 0; j < p1; ++j) v += Xp(i, j) * th[(K - 1) + j];
        return v;
    }
    // d log pi / d z_c (gu) and d log pi / d z_{c-1} (-gl); returns log pi, or -Inf when pi <= 0.
    double unit_terms(const Eigen::VectorXd& th, int i, double& gu, double& gl) const {
        const int ci = c[i];
        const double xb = xbeta(th, i);
        double Fu = 1.0, fu = 0.0, Fl = 0.0, fl = 0.0;
        if (ci < K - 1) edi_ordinal::cdf_and_pdf(link, z(th, i, ci, xb), Fu, fu);
        if (ci > 0) edi_ordinal::cdf_and_pdf(link, z(th, i, ci - 1, xb), Fl, fl);
        const double pi = Fu - Fl;
        if (!(pi > 0.0) || !std::isfinite(pi)) { gu = gl = 0.0; return -kInf; }
        gu = fu / pi;
        gl = fl / pi;
        return std::log(pi);
    }
public:
    CumulativeNull(const Eigen::MatrixXd& Xp_, const Eigen::MatrixXd& Xn_, const std::vector<int>& c_, int K_,
                   edi_ordinal::Link link_) :
        Xp(Xp_), Xn(Xn_), c(c_), K(K_), n(static_cast<int>(c_.size())), p1(static_cast<int>(Xp_.cols())),
        p2(static_cast<int>(Xn_.cols())), link(link_) {}
    int dim() const override { return (K - 1) + p1 + p2 * (K - 1); }
    double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const override {
        if (grad) grad->setZero(dim());
        double f = 0.0;
        for (int i = 0; i < n; ++i) {
            double gu, gl;
            const double lp = unit_terms(th, i, gu, gl);
            if (!std::isfinite(lp)) return kInf;
            f -= lp;
            if (!grad) continue;
            const int ci = c[i];
            // gradient of -log pi: -(gu dz_c - gl dz_{c-1})
            if (ci < K - 1) {
                (*grad)[ci] -= gu;
                for (int j = 0; j < p1; ++j) (*grad)[(K - 1) + j] += gu * Xp(i, j);
                const int off = (K - 1) + p1 + ci * p2;
                for (int j = 0; j < p2; ++j) (*grad)[off + j] += gu * Xn(i, j);
            }
            if (ci > 0) {
                (*grad)[ci - 1] += gl;
                for (int j = 0; j < p1; ++j) (*grad)[(K - 1) + j] -= gl * Xp(i, j);
                const int off = (K - 1) + p1 + (ci - 1) * p2;
                for (int j = 0; j < p2; ++j) (*grad)[off + j] -= gl * Xn(i, j);
            }
        }
        return f;
    }
    Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const override {
        Eigen::VectorXd r(n);
        for (int i = 0; i < n; ++i) {
            double gu, gl;
            const double lp = unit_terms(th, i, gu, gl);
            r[i] = std::isfinite(lp) ? gl - gu : std::numeric_limits<double>::quiet_NaN();
        }
        return r;
    }
    Eigen::VectorXd default_start() const override {
        Eigen::VectorXd th = Eigen::VectorXd::Zero(dim());
        const std::vector<double> pr = category_proportions(c, K);
        double cum = 0.0;
        for (int k = 0; k < K - 1; ++k) { cum += pr[k]; th[k] = link_quantile(link, cum); }
        return th;
    }
};

class AdjacentCategoryNull : public NullModel {
    const Eigen::MatrixXd& X;
    const std::vector<int>& c;
    const int K, n, p;
    // category probabilities of unit i; returns log p_{c_i}
    double probs(const Eigen::VectorXd& th, int i, std::vector<double>& pk) const {
        double eta = 0.0;
        for (int j = 0; j < p; ++j) eta += X(i, j) * th[(K - 1) + j];
        std::vector<double> lu(K);
        lu[K - 1] = 0.0;
        for (int k = K - 2; k >= 0; --k) lu[k] = lu[k + 1] + (th[k] - eta);
        const double mx = *std::max_element(lu.begin(), lu.end());
        double s = 0.0;
        for (int k = 0; k < K; ++k) { pk[k] = std::exp(lu[k] - mx); s += pk[k]; }
        for (int k = 0; k < K; ++k) pk[k] /= s;
        return lu[c[i]] - mx - std::log(s);
    }
public:
    AdjacentCategoryNull(const Eigen::MatrixXd& X_, const std::vector<int>& c_, int K_) :
        X(X_), c(c_), K(K_), n(static_cast<int>(c_.size())), p(static_cast<int>(X_.cols())) {}
    int dim() const override { return (K - 1) + p; }
    double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const override {
        if (grad) grad->setZero(dim());
        std::vector<double> pk(K);
        double f = 0.0;
        for (int i = 0; i < n; ++i) {
            f -= probs(th, i, pk);
            if (!grad) continue;
            double cdf = 0.0, ec = 0.0;
            for (int k = 0; k < K; ++k) ec += k * pk[k];
            for (int j = 0; j < K - 1; ++j) {
                cdf += pk[j];
                (*grad)[j] -= (c[i] <= j ? 1.0 : 0.0) - cdf;
            }
            const double s = c[i] - ec;
            for (int j = 0; j < p; ++j) (*grad)[(K - 1) + j] -= X(i, j) * s;
        }
        return std::isfinite(f) ? f : kInf;
    }
    Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const override {
        Eigen::VectorXd r(n);
        std::vector<double> pk(K);
        for (int i = 0; i < n; ++i) {
            probs(th, i, pk);
            double ec = 0.0;
            for (int k = 0; k < K; ++k) ec += k * pk[k];
            r[i] = c[i] - ec;
        }
        return r;
    }
    Eigen::VectorXd default_start() const override {
        Eigen::VectorXd th = Eigen::VectorXd::Zero(dim());
        const std::vector<double> pr = category_proportions(c, K);
        for (int k = 0; k < K - 1; ++k) th[k] = std::log(pr[k] / pr[k + 1]);
        return th;
    }
};

class ContinuationRatioNull : public NullModel {
    const Eigen::MatrixXd& X;
    const std::vector<int>& c;
    const int K, n, p;
public:
    ContinuationRatioNull(const Eigen::MatrixXd& X_, const std::vector<int>& c_, int K_) :
        X(X_), c(c_), K(K_), n(static_cast<int>(c_.size())), p(static_cast<int>(X_.cols())) {}
    int dim() const override { return (K - 1) + p; }
    double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const override {
        if (grad) grad->setZero(dim());
        double f = 0.0;
        for (int i = 0; i < n; ++i) {
            double eta = 0.0;
            for (int j = 0; j < p; ++j) eta += X(i, j) * th[(K - 1) + j];
            const int rows = std::min(c[i] + 1, K - 1);
            double s = 0.0;
            for (int j = 0; j < rows; ++j) {
                const double t = th[j] + eta;
                const bool z = c[i] > j;
                f -= z ? log_expit(t) : log_expit(-t);
                const double res = (z ? 1.0 : 0.0) - expit(t);
                if (grad) (*grad)[j] -= res;
                s += res;
            }
            if (grad) for (int j = 0; j < p; ++j) (*grad)[(K - 1) + j] -= X(i, j) * s;
        }
        return std::isfinite(f) ? f : kInf;
    }
    Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const override {
        Eigen::VectorXd r(n);
        for (int i = 0; i < n; ++i) {
            double eta = 0.0;
            for (int j = 0; j < p; ++j) eta += X(i, j) * th[(K - 1) + j];
            const int rows = std::min(c[i] + 1, K - 1);
            double s = 0.0;
            for (int j = 0; j < rows; ++j) s += (c[i] > j ? 1.0 : 0.0) - expit(th[j] + eta);
            r[i] = s;
        }
        return r;
    }
    Eigen::VectorXd default_start() const override {
        Eigen::VectorXd th = Eigen::VectorXd::Zero(dim());
        std::vector<double> at_least(K, 0.0), at(K, 0.0);
        for (int ci : c) { at[ci] += 1.0; for (int k = 0; k <= ci; ++k) at_least[k] += 1.0; }
        for (int j = 0; j < K - 1; ++j) th[j] = std::log((at_least[j] - at[j] + 0.5) / (at[j] + 0.5));
        return th;
    }
};

// Stereotype logit. phi_param = false: the kernel's parameters (alpha_1..alpha_{K-1}, beta, gamma_0..gamma_{K-3}),
// interior phi_k = sum_{t < k} e^{gamma_t} / (1 + sum_t e^{gamma_t}), k = 1..K-2 (ordered in [0, 1] by construction).
// phi_param = true: (alpha, beta, phi_1..phi_{K-2}) unconstrained, used only for the information (standard errors) of
// phi at a fit.
class StereotypeNull : public NullModel {
    const Eigen::MatrixXd& X;
    const std::vector<int>& c;
    const int K, n, p;
    const bool phi_param;
public:
    StereotypeNull(const Eigen::MatrixXd& X_, const std::vector<int>& c_, int K_, bool phi_param_) :
        X(X_), c(c_), K(K_), n(static_cast<int>(c_.size())), p(static_cast<int>(X_.cols())), phi_param(phi_param_) {}
    int dim() const override { return (K - 1) + p + std::max(0, K - 2); }
    // phi (length K) and, for the gamma parameterization, dphi[k][t] = d phi_k / d gamma_t.
    void phi_of(const Eigen::VectorXd& th, std::vector<double>& phi, std::vector<std::vector<double>>* dphi) const {
        const int ng = std::max(0, K - 2);
        const int off = (K - 1) + p;
        phi.assign(K, 0.0);
        phi[K - 1] = 1.0;
        if (dphi) dphi->assign(K, std::vector<double>(ng, 0.0));
        if (ng == 0) return;
        if (phi_param) {
            for (int k = 1; k <= K - 2; ++k) phi[k] = th[off + k - 1];
            return;
        }
        double mx = 0.0;
        for (int t = 0; t < ng; ++t) mx = std::max(mx, th[off + t]);
        std::vector<double> v(ng);
        double denom = std::exp(-mx);
        for (int t = 0; t < ng; ++t) { v[t] = std::exp(th[off + t] - mx); denom += v[t]; }
        double cum = 0.0;
        for (int k = 1; k <= K - 2; ++k) {
            cum += v[k - 1];
            phi[k] = cum / denom;
        }
        if (dphi) {
            for (int k = 1; k <= K - 2; ++k)
                for (int t = 0; t < ng; ++t)
                    (*dphi)[k][t] = v[t] / denom * ((t <= k - 1 ? 1.0 : 0.0) - phi[k]);
        }
    }
    // category probabilities of unit i at phi; returns log p_{c_i} and eta_i
    double probs(const Eigen::VectorXd& th, const std::vector<double>& phi, int i, std::vector<double>& pk,
                 double& eta) const {
        eta = 0.0;
        for (int j = 0; j < p; ++j) eta += X(i, j) * th[(K - 1) + j];
        std::vector<double> l(K);
        l[0] = 0.0;
        for (int k = 1; k < K; ++k) l[k] = th[k - 1] + phi[k] * eta;
        const double mx = *std::max_element(l.begin(), l.end());
        double s = 0.0;
        for (int k = 0; k < K; ++k) { pk[k] = std::exp(l[k] - mx); s += pk[k]; }
        for (int k = 0; k < K; ++k) pk[k] /= s;
        return l[c[i]] - mx - std::log(s);
    }
    double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const override {
        if (grad) grad->setZero(dim());
        std::vector<double> phi;
        std::vector<std::vector<double>> dphi;
        phi_of(th, phi, grad && !phi_param ? &dphi : nullptr);
        const int ng = std::max(0, K - 2);
        const int off = (K - 1) + p;
        std::vector<double> pk(K);
        double f = 0.0;
        for (int i = 0; i < n; ++i) {
            double eta;
            f -= probs(th, phi, i, pk, eta);
            if (!grad) continue;
            double ephi = 0.0;
            for (int k = 0; k < K; ++k) ephi += phi[k] * pk[k];
            for (int k = 1; k < K; ++k) (*grad)[k - 1] -= (c[i] == k ? 1.0 : 0.0) - pk[k];
            const double s = phi[c[i]] - ephi;
            for (int j = 0; j < p; ++j) (*grad)[(K - 1) + j] -= X(i, j) * s;
            if (ng == 0) continue;
            // d loglik / d phi_k = (1{c = k} - p_k) eta
            if (phi_param) {
                for (int k = 1; k <= K - 2; ++k) (*grad)[off + k - 1] -= ((c[i] == k ? 1.0 : 0.0) - pk[k]) * eta;
            } else {
                for (int t = 0; t < ng; ++t) {
                    double d = 0.0;
                    for (int k = 1; k <= K - 2; ++k) d += ((c[i] == k ? 1.0 : 0.0) - pk[k]) * eta * dphi[k][t];
                    (*grad)[off + t] -= d;
                }
            }
        }
        return std::isfinite(f) ? f : kInf;
    }
    Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const override {
        std::vector<double> phi;
        phi_of(th, phi, nullptr);
        Eigen::VectorXd r(n);
        std::vector<double> pk(K);
        for (int i = 0; i < n; ++i) {
            double eta;
            probs(th, phi, i, pk, eta);
            double ephi = 0.0;
            for (int k = 0; k < K; ++k) ephi += phi[k] * pk[k];
            r[i] = phi[c[i]] - ephi;
        }
        return r;
    }
    // n x K fitted category probabilities.
    Eigen::MatrixXd fitted(const Eigen::VectorXd& th) const {
        std::vector<double> phi;
        phi_of(th, phi, nullptr);
        Eigen::MatrixXd P(n, K);
        std::vector<double> pk(K);
        for (int i = 0; i < n; ++i) {
            double eta;
            probs(th, phi, i, pk, eta);
            for (int k = 0; k < K; ++k) P(i, k) = pk[k];
        }
        return P;
    }
    Eigen::VectorXd default_start() const override {
        Eigen::VectorXd th = Eigen::VectorXd::Zero(dim());
        std::vector<double> cnt(K, 0.5);
        for (int ci : c) cnt[ci] += 1.0;
        for (int k = 1; k < K; ++k) th[k - 1] = std::log(cnt[k] / cnt[0]);
        return th;
    }
};

// Logistic regression without intercept on rows (X_rows, y01); scores are per row.
class LogisticRowsNull : public NullModel {
    const Eigen::MatrixXd& X;
    const Eigen::VectorXd& y;
public:
    LogisticRowsNull(const Eigen::MatrixXd& X_, const Eigen::VectorXd& y_) : X(X_), y(y_) {}
    int dim() const override { return static_cast<int>(X.cols()); }
    double nll(const Eigen::VectorXd& th, Eigen::VectorXd* grad) const override {
        if (grad) grad->setZero(dim());
        double f = 0.0;
        for (int i = 0; i < X.rows(); ++i) {
            const double t = X.row(i).dot(th);
            f -= y[i] > 0.5 ? log_expit(t) : log_expit(-t);
            if (grad) grad->noalias() -= X.row(i).transpose() * (y[i] - expit(t));
        }
        return std::isfinite(f) ? f : kInf;
    }
    Eigen::VectorXd unit_scores(const Eigen::VectorXd& th) const override {
        Eigen::VectorXd r(X.rows());
        for (int i = 0; i < X.rows(); ++i) r[i] = y[i] - expit(X.row(i).dot(th));
        return r;
    }
    Eigen::VectorXd default_start() const override { return Eigen::VectorXd::Zero(dim()); }
};

struct PolishResult {
    Eigen::VectorXd th;
    Eigen::VectorXd grad;  // gradient of the negative log-likelihood
    double nll = kInf;
    int iterations = 0;
    bool converged = false;
};

inline double max_abs(const Eigen::VectorXd& v) { return v.size() ? v.cwiseAbs().maxCoeff() : 0.0; }

// Central-difference Hessian of the analytic gradient (one-sided, or a smaller step, near the model's support edge).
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

// Damped Newton from th0. Stops when max |g| <= gtol, or when no step lowers the objective.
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
                    // step cap: 5, or the current parameter size (so a fit running off to infinity under
                    // separation can grow geometrically rather than by 5 per step)
                    const double smax = max_abs(step), cap = std::max(5.0, max_abs(out.th));
                    if (smax > cap) step *= cap / smax;
                    const double slope = out.grad.dot(step);
                    double t = 1.0;
                    for (int ls = 0; ls < 40; ++ls, t *= 0.5) {
                        const Eigen::VectorXd tn = out.th + t * step;
                        const double fn = m.nll(tn, &gn);
                        if (!std::isfinite(fn)) continue;
                        const bool armijo = fn <= out.nll + 1e-4 * t * slope;
                        // Near the optimum the decrease is below the rounding of the objective; accept a step that
                        // keeps the objective (to rounding) and shrinks the gradient.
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

inline Eigen::VectorXd zero_small(Eigen::VectorXd r, double zero_tol, int& n_zeroed) {
    n_zeroed = 0;
    for (int i = 0; i < r.size(); ++i)
        if (std::abs(r[i]) < zero_tol && r[i] != 0.0) { r[i] = 0.0; ++n_zeroed; }
    return r;
}

// Polish each start (rows of `starts`; none: the model's default start), keep the lowest polished neg-loglik.
inline PolishResult best_polish(const NullModel& m, const Eigen::MatrixXd& starts, int maxit, double gtol, int& n_starts) {
    PolishResult best;
    std::vector<Eigen::VectorXd> cand;
    for (int s = 0; s < starts.rows(); ++s) {
        Eigen::VectorXd st = starts.row(s).transpose();
        if (st.size() == m.dim() && st.allFinite()) cand.push_back(st);
    }
    cand.push_back(m.default_start());
    n_starts = static_cast<int>(cand.size());
    for (const auto& st : cand) {
        PolishResult r = polish(m, st, maxit, gtol);
        if (!std::isfinite(r.nll)) continue;
        if (!std::isfinite(best.nll) || r.nll < best.nll - 1e-9 * std::max(1.0, std::abs(r.nll)) ||
            (r.nll <= best.nll + 1e-9 * std::max(1.0, std::abs(r.nll)) && max_abs(r.grad) < max_abs(best.grad)))
            best = r;
    }
    return best;
}

inline double gtol_converged(int n) { return 1e-10 * std::max(1, n); }

// A null fit running off to infinity because the null design separates every unit (each fitted probability of the
// observed outcome tends to 1) has scores tending to exactly 0, but its gradient decays slowly (exponentially in a
// coefficient that grows by at most the step cap per Newton step), so it may stop above the stationarity rule. Such a
// fit is accepted when every score is already below zero_tol: the zeroed scores are all 0 and the p-value is 1, as for
// the incidence classes (DECISION-v1.1.0-TODO-300o).
inline bool all_below(const Eigen::VectorXd& r, double tol) {
    return r.size() > 0 && r.allFinite() && r.cwiseAbs().maxCoeff() < tol;
}
inline double gtol_accepted(int n) { return 1e-6 * std::max(1, n); }

} // namespace edi_rand_score_ordinal

// The null fit (polished from `starts`) and per-unit scores of the cumulative-link (also partial proportional odds via
// X_nonparallel), adjacent-category and continuation-ratio models. Returns unit_scores, params (the polished null
// fit), null_score (the gradient of the null log-likelihood there), max_abs_null_score, converged, accepted,
// iterations, n_starts, n_zeroed, K and neg_loglik.
edi::ResultMap ordinal_null_unit_scores_internal(const std::string& model,
                                                 const Eigen::Ref<const Eigen::VectorXd>& y,
                                                 const Eigen::Ref<const Eigen::MatrixXd>& X,
                                                 const Eigen::Ref<const Eigen::MatrixXd>& starts,
                                                 const std::string& link,
                                                 const Eigen::Ref<const Eigen::MatrixXd>& X_nonparallel,
                                                 int maxit, double zero_tol) {
    namespace ns = edi_rand_score_ordinal;
    const int n = static_cast<int>(y.size());
    if (X.rows() != n) throw std::invalid_argument("ordinal_null_unit_scores: nrow(X) must equal length(y)");
    if (X_nonparallel.cols() > 0 && X_nonparallel.rows() != n)
        throw std::invalid_argument("ordinal_null_unit_scores: nrow(X_nonparallel) must equal length(y)");
    if (!y.allFinite() || !X.allFinite() || !X_nonparallel.allFinite())
        throw std::invalid_argument("ordinal_null_unit_scores: y and X must be finite");
    int K = 0;
    const std::vector<int> c = ns::level_codes(y, K);
    if (K < 2) throw std::invalid_argument("ordinal_null_unit_scores: y needs at least two categories");
    const Eigen::MatrixXd Xd = X;
    const Eigen::MatrixXd Xn = X_nonparallel.rows() == n ? Eigen::MatrixXd(X_nonparallel) : Eigen::MatrixXd(n, 0);
    std::unique_ptr<ns::NullModel> m;
    if (model == "cumulative") {
        m = std::make_unique<ns::CumulativeNull>(Xd, Xn, c, K, ns::parse_link(link));
    } else if (model == "adjacent_category") {
        if (Xn.cols() > 0) throw std::invalid_argument("ordinal_null_unit_scores: X_nonparallel is for the cumulative model only");
        m = std::make_unique<ns::AdjacentCategoryNull>(Xd, c, K);
    } else if (model == "continuation_ratio") {
        if (Xn.cols() > 0) throw std::invalid_argument("ordinal_null_unit_scores: X_nonparallel is for the cumulative model only");
        m = std::make_unique<ns::ContinuationRatioNull>(Xd, c, K);
    } else {
        throw std::invalid_argument("ordinal_null_unit_scores: unknown model \"" + model + "\"");
    }
    int n_starts = 0;
    const ns::PolishResult fit = ns::best_polish(*m, starts, maxit, ns::gtol_converged(n), n_starts);
    const bool finite = std::isfinite(fit.nll);
    const double gmax = finite ? ns::max_abs(fit.grad) : ns::kInf;
    const Eigen::VectorXd r_raw = finite ? m->unit_scores(fit.th) :
        Eigen::VectorXd::Constant(n, std::numeric_limits<double>::quiet_NaN());
    const bool separated = finite && ns::all_below(r_raw, zero_tol);
    int n_zeroed = 0;
    Eigen::VectorXd r = ns::zero_small(r_raw, zero_tol, n_zeroed);
    return edi::ResultMap()
        .set("unit_scores", r)
        .set("params", fit.th)
        .set("null_score", Eigen::VectorXd(-fit.grad))
        .set("max_abs_null_score", gmax)
        .set("converged", finite && fit.converged)
        .set("accepted", finite && (gmax <= ns::gtol_accepted(n) || separated))
        .set("separated", separated)
        .set("iterations", fit.iterations)
        .set("n_starts", n_starts)
        .set("n_zeroed", n_zeroed)
        .set("K", K)
        .set("neg_loglik", fit.nll);
}

// The stereotype logit (InferenceOrdinalStereotypeLogitRegr; DECISION-v1.1.0-TODO-300g). With covariates the null
// model (treatment dropped) identifies phi through phi_k x' beta: branch "phi", r_i = phi_{c_i} - sum_k phi_k p_ik at
// the null fit. The null fit "does not determine phi" (branch "sup") when any of these holds:
//   (1) K >= 3 and no covariates (p = 0): phi is not in the null model at all;
//   (2) the null fit is not accepted (max |gradient| > 1e-6 n after polishing every start);
//   (3) the observed information of the null fit in the (alpha, beta, phi_1..phi_{K-2}) parameterization (phi free,
//       unordered; its numeric Hessian) is not positive definite, or the largest standard error of an interior phi_k
//       exceeds phi_se_bound (0.5 by default: a 95% Wald interval for phi_k wider than twice the whole [0, 1] range).
// K = 2 has no free phi (phi = (0, 1)): branch "phi" (the logistic score) when the null fit is accepted, else "none".
// Branch "sup": the statistic is the maximum over phi in R^K of the standardized score (phi' U(w))^2 / (phi' V phi),
// U(w)_k = sum_i w_i (1{c_i = k} - p_ik), V = sum_i (diag(p_i) - p_i p_i') (all units, so w-free), which is
// U(w)' V^+ U(w). With no covariates (p_ik = n_k / n) it is the Pearson chi-square of the 2 x K table of w by y times
// n_T n_C / n^2 (the same p-values when n_T is fixed). p_ik: the null fit's fitted probabilities when it is accepted,
// else the marginal proportions. Returned as score_matrix R = E Q diag(lambda^-1/2) (n x rank(V), E the residuals,
// V = Q diag(lambda) Q', eigenvalues above 1e-10 max), so T(w) = ||R' w||^2.
edi::ResultMap stereotype_null_rand_scores_internal(const Eigen::Ref<const Eigen::VectorXd>& y,
                                                    const Eigen::Ref<const Eigen::MatrixXd>& X,
                                                    const Eigen::Ref<const Eigen::MatrixXd>& starts,
                                                    double phi_se_bound, int maxit, double zero_tol) {
    namespace ns = edi_rand_score_ordinal;
    const int n = static_cast<int>(y.size());
    if (X.rows() != n) throw std::invalid_argument("stereotype_null_rand_scores: nrow(X) must equal length(y)");
    if (!y.allFinite() || !X.allFinite()) throw std::invalid_argument("stereotype_null_rand_scores: y and X must be finite");
    if (!(phi_se_bound > 0.0)) throw std::invalid_argument("stereotype_null_rand_scores: phi_se_bound must be > 0");
    int K = 0;
    const std::vector<int> c = ns::level_codes(y, K);
    if (K < 2) throw std::invalid_argument("stereotype_null_rand_scores: y needs at least two categories");
    const Eigen::MatrixXd Xd = X;
    const int p = static_cast<int>(Xd.cols());
    edi::ResultMap out;
    Eigen::VectorXd phi_out = Eigen::VectorXd::Zero(K);
    phi_out[K - 1] = 1.0;
    Eigen::VectorXd phi_se = Eigen::VectorXd::Constant(std::max(0, K - 2), std::numeric_limits<double>::quiet_NaN());
    Eigen::MatrixXd P = Eigen::MatrixXd(n, K);
    bool accepted = false, converged = false, info_pd = false;
    double gmax = ns::kInf, nll = ns::kInf;
    int iterations = 0, n_starts = 0;
    Eigen::VectorXd params(0), null_score(0);
    ns::StereotypeNull m(Xd, c, K, false);
    if (p > 0 || K == 2) {
        const ns::PolishResult fit = ns::best_polish(m, starts, maxit, ns::gtol_converged(n), n_starts);
        if (std::isfinite(fit.nll)) {
            gmax = ns::max_abs(fit.grad);
            nll = fit.nll;
            converged = fit.converged;
            accepted = gmax <= ns::gtol_accepted(n);
            iterations = fit.iterations;
            params = fit.th;
            null_score = -fit.grad;
            std::vector<double> phi;
            m.phi_of(fit.th, phi, nullptr);
            for (int k = 0; k < K; ++k) phi_out[k] = phi[k];
            P = m.fitted(fit.th);
            if (accepted && K >= 3) {
                // the information in the phi parameterization at the same point
                ns::StereotypeNull mp(Xd, c, K, true);
                Eigen::VectorXd thp = fit.th;
                for (int k = 1; k <= K - 2; ++k) thp[(K - 1) + p + k - 1] = phi[k];
                Eigen::VectorXd gp(mp.dim());
                mp.nll(thp, &gp);
                const Eigen::MatrixXd H = ns::numeric_hessian(mp, thp, gp);
                Eigen::LLT<Eigen::MatrixXd> llt(H);
                if (llt.info() == Eigen::Success && H.allFinite()) {
                    const Eigen::MatrixXd V = llt.solve(Eigen::MatrixXd::Identity(H.rows(), H.cols()));
                    info_pd = V.allFinite();
                    for (int k = 0; k < K - 2; ++k) {
                        const double v = V((K - 1) + p + k, (K - 1) + p + k);
                        phi_se[k] = v > 0.0 ? std::sqrt(v) : std::numeric_limits<double>::quiet_NaN();
                        if (!(v > 0.0)) info_pd = false;
                    }
                }
            }
        }
    }
    const bool determined = (K == 2) ? accepted :
        (p > 0 && accepted && info_pd && phi_se.allFinite() && ns::max_abs(phi_se) <= phi_se_bound);
    std::string branch = determined ? "phi" : "sup";
    std::string reason = determined ? "" :
        (K >= 3 && p == 0) ? "no_covariates" :
        (!accepted) ? "null_fit_not_stationary" :
        (!info_pd) ? "phi_information_not_positive_definite" : "phi_standard_error_above_bound";
    if (K == 2 && !accepted) {
        // no free phi, and no usable null fit: no scores
        branch = "none";
    }
    out.set("branch", branch).set("sup_reason", reason).set("phi", phi_out).set("phi_se", phi_se)
        .set("phi_se_bound", phi_se_bound).set("params", params).set("null_score", null_score)
        .set("max_abs_null_score", gmax).set("converged", converged).set("accepted", accepted)
        .set("information_positive_definite", info_pd).set("iterations", iterations).set("n_starts", n_starts)
        .set("K", K).set("neg_loglik", nll);
    if (branch == "phi") {
        int n_zeroed = 0;
        out.set("unit_scores", ns::zero_small(m.unit_scores(params), zero_tol, n_zeroed)).set("n_zeroed", n_zeroed);
        out.set("fitted", P);
        return out;
    }
    if (branch == "none") {
        out.set("unit_scores", Eigen::VectorXd::Constant(n, std::numeric_limits<double>::quiet_NaN()));
        return out;
    }
    if (!accepted || p == 0) {
        const std::vector<double> pr = ns::category_proportions(c, K);
        for (int i = 0; i < n; ++i) for (int k = 0; k < K; ++k) P(i, k) = pr[k];
    }
    Eigen::MatrixXd E = -P;
    for (int i = 0; i < n; ++i) E(i, c[i]) += 1.0;
    Eigen::MatrixXd V = Eigen::MatrixXd::Zero(K, K);
    for (int i = 0; i < n; ++i) {
        const Eigen::VectorXd pi = P.row(i).transpose();
        V.diagonal() += pi;
        V.noalias() -= pi * pi.transpose();
    }
    Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(0.5 * (V + V.transpose()));
    const Eigen::VectorXd lam = es.eigenvalues();
    const double lmax = lam.size() ? lam.maxCoeff() : 0.0;
    std::vector<int> keep;
    for (int k = 0; k < K; ++k) if (lam[k] > 1e-10 * lmax && lam[k] > 0.0) keep.push_back(k);
    Eigen::MatrixXd L(K, static_cast<int>(keep.size()));
    for (int j = 0; j < static_cast<int>(keep.size()); ++j)
        L.col(j) = es.eigenvectors().col(keep[j]) / std::sqrt(lam[keep[j]]);
    out.set("score_matrix", Eigen::MatrixXd(E * L)).set("fitted", P).set("residuals", E)
        .set("V", V).set("unit_scores", Eigen::VectorXd::Constant(n, std::numeric_limits<double>::quiet_NaN()));
    return out;
}

// InferenceOrdinalKKCondAdjCatLogitRegr: the class fits a conditional logistic model on its stacked adjacent-category
// rows, stratified by pair and cut (expand_adjacent_category_data_cpp(); a reservoir unit is its own stratum, so it
// adds nothing). A pair contributes exactly when its two units sit in adjacent categories (|c_a - c_b| = 1): one row,
// written here in the class's own orientation (a the lower-indexed unit, y01 = 1{c_a > c_b}), with no intercept and
// covariates x_a - x_b; the row's treatment covariate is w_a - w_b. At beta_T = 0 the row's likelihood does not depend
// on w, so the null fit (logistic on those rows; columns reduced by a pivoted QR of the rows' covariate differences, a
// w-free choice) is w-free. Row score y01 - expit(eta); units: r_a = +s, r_b = -s, so sum_i w_i r_i is the class's
// total treatment score at the null; every other unit scores 0. pair_ids: 1..m on matched units, 0 on the reservoir
// (layout from the design structure, DECISION-v1.1.0-TODO-300k).
edi::ResultMap kk_cond_adjcat_null_unit_scores_internal(const Eigen::Ref<const Eigen::VectorXd>& y,
                                                        const std::vector<int>& pair_ids,
                                                        const Eigen::Ref<const Eigen::MatrixXd>& X,
                                                        int maxit, double zero_tol) {
    namespace ns = edi_rand_score_ordinal;
    const int n = static_cast<int>(y.size());
    if (X.rows() != n || static_cast<int>(pair_ids.size()) != n)
        throw std::invalid_argument("kk_cond_adjcat_null_unit_scores: y, pair_ids and X must have n rows");
    if (!y.allFinite() || !X.allFinite()) throw std::invalid_argument("kk_cond_adjcat_null_unit_scores: y and X must be finite");
    int K = 0;
    const std::vector<int> c = ns::level_codes(y, K);
    // pairs: units of each positive id, in index order
    std::vector<int> first(n + 1, -1);
    std::vector<int> ua, ub;
    std::vector<int> count(n + 1, 0);
    for (int i = 0; i < n; ++i) if (pair_ids[i] > 0) {
        if (pair_ids[i] > n) throw std::invalid_argument("kk_cond_adjcat_null_unit_scores: pair id out of range");
        ++count[pair_ids[i]];
    }
    for (int i = 0; i < n; ++i) {
        const int id = pair_ids[i];
        if (id <= 0 || count[id] != 2) continue;
        if (first[id] < 0) { first[id] = i; continue; }
        const int a = first[id], b = i;
        if (std::abs(c[a] - c[b]) == 1) { ua.push_back(a); ub.push_back(b); }
    }
    const int rows = static_cast<int>(ua.size());
    const int p = static_cast<int>(X.cols());
    Eigen::MatrixXd D(rows, p);
    Eigen::VectorXd y01(rows);
    for (int k = 0; k < rows; ++k) {
        D.row(k) = X.row(ua[k]) - X.row(ub[k]);
        y01[k] = c[ua[k]] > c[ub[k]] ? 1.0 : 0.0;
    }
    std::vector<int> keep = rows > 0 ? edi_rand_score::independent_columns(D) : std::vector<int>();
    const Eigen::MatrixXd Dk = edi_rand_score::select_columns(D, keep);
    ns::LogisticRowsNull m(Dk, y01);
    const ns::PolishResult fit = ns::polish(m, m.default_start(), maxit, ns::gtol_converged(n));
    const bool finite = std::isfinite(fit.nll);
    const double gmax = finite ? ns::max_abs(fit.grad) : ns::kInf;
    Eigen::VectorXd r = Eigen::VectorXd::Zero(n);
    Eigen::VectorXd row_scores = finite ? m.unit_scores(fit.th) : Eigen::VectorXd::Constant(rows, std::numeric_limits<double>::quiet_NaN());
    const bool separated = finite && ns::all_below(row_scores, zero_tol);
    int n_zeroed = 0;
    row_scores = ns::zero_small(row_scores, zero_tol, n_zeroed);
    for (int k = 0; k < rows; ++k) { r[ua[k]] += row_scores[k]; r[ub[k]] -= row_scores[k]; }
    Eigen::VectorXd ua_out(rows), ub_out(rows), kept(keep.size());
    for (int k = 0; k < rows; ++k) { ua_out[k] = ua[k] + 1; ub_out[k] = ub[k] + 1; }
    for (int j = 0; j < static_cast<int>(keep.size()); ++j) kept[j] = keep[j] + 1;
    return edi::ResultMap()
        .set("unit_scores", r).set("row_scores", row_scores).set("unit_a", ua_out).set("unit_b", ub_out)
        .set("X_rows", Dk).set("y01", y01).set("kept_columns", kept).set("beta", fit.th)
        .set("null_score", Eigen::VectorXd(-fit.grad)).set("max_abs_null_score", gmax)
        .set("converged", finite && fit.converged).set("accepted", finite && (gmax <= ns::gtol_accepted(n) || separated))
        .set("separated", separated).set("n_rows", rows).set("n_zeroed", n_zeroed).set("K", K);
}

#ifndef EDI_CORE_ONLY
namespace {
Eigen::MatrixXd rand_score_ordinal_starts(const Rcpp::Nullable<Rcpp::NumericMatrix>& starts) {
    if (starts.isNull()) return Eigen::MatrixXd(0, 0);
    Rcpp::NumericMatrix S(starts.get());
    return Eigen::Map<const Eigen::MatrixXd>(S.begin(), S.nrow(), S.ncol());
}
}

// v1.1.0-TODO-300: thin wrapper of ordinal_null_unit_scores_internal(). `starts`: one start per row (NULL: the model's
// default start only; the default start is always tried too).
// [[Rcpp::export]]
List ordinal_null_unit_scores_cpp(std::string model, const Rcpp::NumericVector& y, const Rcpp::NumericMatrix& X,
                                  Rcpp::Nullable<Rcpp::NumericMatrix> starts = R_NilValue, std::string link = "logit",
                                  Rcpp::Nullable<Rcpp::NumericMatrix> X_nonparallel = R_NilValue,
                                  int maxit = 200, double zero_tol = 1e-6) {
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), X.nrow(), X.ncol());
    const Eigen::MatrixXd S = rand_score_ordinal_starts(starts);
    Eigen::MatrixXd Xn(0, 0);
    if (X_nonparallel.isNotNull()) {
        Rcpp::NumericMatrix M(X_nonparallel.get());
        Xn = Eigen::Map<const Eigen::MatrixXd>(M.begin(), M.nrow(), M.ncol());
    }
    edi::ResultMap res;
    try {
        res = ordinal_null_unit_scores_internal(model, map_y, map_X, S, link, Xn, maxit, zero_tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

// v1.1.0-TODO-300: thin wrapper of stereotype_null_rand_scores_internal().
// [[Rcpp::export]]
List stereotype_null_rand_scores_cpp(const Rcpp::NumericVector& y, const Rcpp::NumericMatrix& X,
                                     Rcpp::Nullable<Rcpp::NumericMatrix> starts = R_NilValue,
                                     double phi_se_bound = 0.5, int maxit = 200, double zero_tol = 1e-6) {
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), X.nrow(), X.ncol());
    const Eigen::MatrixXd S = rand_score_ordinal_starts(starts);
    edi::ResultMap res;
    try {
        res = stereotype_null_rand_scores_internal(map_y, map_X, S, phi_se_bound, maxit, zero_tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

// v1.1.0-TODO-300: thin wrapper of kk_cond_adjcat_null_unit_scores_internal(); pair_ids 1..m (0 = reservoir).
// [[Rcpp::export]]
List kk_cond_adjcat_null_unit_scores_cpp(const Rcpp::NumericVector& y, const Rcpp::IntegerVector& pair_ids,
                                         const Rcpp::NumericMatrix& X, int maxit = 200, double zero_tol = 1e-6) {
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), X.nrow(), X.ncol());
    std::vector<int> ids(pair_ids.begin(), pair_ids.end());
    for (int& v : ids) if (v == NA_INTEGER || v < 0) v = 0;
    edi::ResultMap res;
    try {
        res = kk_cond_adjcat_null_unit_scores_internal(map_y, ids, map_X, maxit, zero_tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}
#endif // EDI_CORE_ONLY
