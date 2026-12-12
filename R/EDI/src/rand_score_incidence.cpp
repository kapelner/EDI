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

// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-4): the incidence classes' score randomization
// statistic T(w) = sum_i w_i r_i, where r_i is unit i's contribution to the score of the treatment coefficient at the
// null fit (the class's model with the treatment column removed, fitted by the classes' existing C++ kernels on the
// w-free null design). The treatment enters the linear predictor as beta_T w_i, so unit i's contribution is w_i times
// d log f(y_i) / d eta_i at the null fit; the cores below take the null fit's coefficients and return those per-unit
// eta-derivatives. sum_i w_i r_i equals the kernels' total treatment score (get_logistic_regression_score_cpp(),
// get_probit_regression_score_cpp(), get_log_binomial_regression_score_cpp(),
// get_identity_binomial_regression_score_cpp(), get_poisson_regression_score_cpp()) at the null coefficients with
// beta_T = 0 on the design that carries the observed w (the package's tests check this).
//
// Links (`link`), y in {0, 1}, mu the fitted P(Y = 1) (the Poisson working mean for "poisson"):
//   "logit"     mu = expit(eta):              r = y - mu
//   "probit"    mu = Phi(eta):                r = y phi(eta) / Phi(eta) - (1 - y) phi(eta) / (1 - Phi(eta))
//                                             (inverse Mills ratios in log space, finite in both tails)
//   "log"       mu = exp(eta), eta < 0:       r = (y - mu) / (1 - mu) = 1 for y = 1, -1 / expm1(-eta) for y = 0
//   "identity"  mu = eta in (0, 1):           r = (y - mu) / (mu (1 - mu)) = 1 / mu for y = 1, -1 / (1 - mu) for y = 0
//   "poisson"   log mu = eta (the modified-Poisson working model): r = y - mu
// The log and identity links constrain the mean to [0, 1]; their fitting kernel (fit_constrained_binomial_cpp_impl)
// clamps mu at 1e-8 from the bounds, and so do these cores. A null fit can sit on that boundary (a unit with
// mu = 1 for the log link, mu in {0, 1} for the identity link). Such a unit has y = 1 at mu = 1 (r = 1, the
// one-sided derivative from inside the feasible region) or, for the identity link, y = 0 at mu = 0 (r = -1); its score
// is finite and does not depend on w, so the test stays exact. n_boundary counts those units (the kernels' numeric
// total score is -Inf there, since a step outward leaves the feasible region).
//
// Separation. When the null design separates some units (their fitted mean tends to y, e.g. a covariate region with no
// events), the null fit's coefficients run off to infinity and those units' scores tend to exactly 0, but a fit that
// stops at finite coefficients leaves them at rounding level (1e-8 or so). Scores with |r_i| < zero_tol (default
// 1e-6) are set to exactly 0 (n_zeroed counts them), so T does not order the redraws by that noise; a fully separated
// null fit gives r = 0 and the p-value 1 (no information). Scores of interior units are far larger (|r| >= 1 for the
// identity link and for y = 1 under the log link; y - mu for the others).

namespace edi_rand_score_incidence {

constexpr double kBoundEps = 1e-8;  // fast_log_binomial_regression.cpp's kEps

inline double expit(double x) {
    if (x >= 0.0) return 1.0 / (1.0 + std::exp(-x));
    const double e = std::exp(x);
    return e / (1.0 + e);
}

enum class Link { logit, probit, log, identity, poisson };

inline Link parse_link(const std::string& s) {
    if (s == "logit") return Link::logit;
    if (s == "probit") return Link::probit;
    if (s == "log") return Link::log;
    if (s == "identity") return Link::identity;
    if (s == "poisson") return Link::poisson;
    throw std::invalid_argument("incidence_null_unit_scores: unknown link '" + s + "'");
}

// d log f(y) / d eta for one unit; *mu_out gets the fitted mean, *on_bound whether the mean sits on the support
// boundary (log / identity links only).
inline double unit_score(Link link, double y, double eta, double* mu_out, bool* on_bound) {
    *on_bound = false;
    switch (link) {
    case Link::logit: {
        const double mu = expit(eta);
        *mu_out = mu;
        return y - mu;
    }
    case Link::probit: {
        *mu_out = std::exp(fast_log_pnorm(eta));
        const double ld = fast_log_dnorm(eta);
        return (y > 0.5) ? std::exp(ld - fast_log_pnorm(eta)) : -std::exp(ld - fast_log_pnorm(-eta));
    }
    case Link::log: {
        const double e = std::min(eta, -kBoundEps);
        *on_bound = eta >= -kBoundEps - 1e-6;
        *mu_out = std::exp(e);
        return (y > 0.5) ? 1.0 : -1.0 / std::expm1(-e);
    }
    case Link::identity: {
        const double mu = std::min(std::max(eta, kBoundEps), 1.0 - kBoundEps);
        *on_bound = eta <= kBoundEps + 1e-6 || eta >= 1.0 - kBoundEps - 1e-6;
        *mu_out = mu;
        return (y > 0.5) ? 1.0 / mu : -1.0 / (1.0 - mu);
    }
    case Link::poisson: {
        const double mu = std::exp(std::min(eta, 700.0));
        *mu_out = mu;
        return y - mu;
    }
    }
    return std::numeric_limits<double>::quiet_NaN();
}

inline void check_binary(const Eigen::Ref<const Eigen::VectorXd>& y, const char* who) {
    for (int i = 0; i < y.size(); ++i)
        if (!(y[i] == 0.0 || y[i] == 1.0))
            throw std::invalid_argument(std::string(who) + ": y must hold 0 / 1 values");
}

} // namespace edi_rand_score_incidence

// Per-unit treatment scores of the incidence GLM classes at the null fit (see the table above). X_null is the null
// design (no treatment column), beta its null-fit coefficients. Returns unit_scores (r), mu, eta, n_boundary, n_zeroed and
// null_score (X_null' r, the null fit's own score: zero at an interior MLE; the callers use it to accept a null fit
// whose iterations stopped on a direction the null design separates, where the separated units' r tends to 0).
edi::ResultMap incidence_null_unit_scores_internal(const std::string& link_name,
                                                   const Eigen::Ref<const Eigen::VectorXd>& y,
                                                   const Eigen::Ref<const Eigen::MatrixXd>& X_null,
                                                   const Eigen::Ref<const Eigen::VectorXd>& beta,
                                                   double zero_tol) {
    using namespace edi_rand_score_incidence;
    const Link link = parse_link(link_name);
    const int n = static_cast<int>(y.size());
    if (n == 0) throw std::invalid_argument("incidence_null_unit_scores: no observations");
    if (X_null.rows() != n || X_null.cols() != beta.size())
        throw std::invalid_argument("incidence_null_unit_scores: X_null must have length(y) rows and length(beta) columns");
    if (!y.allFinite() || !X_null.allFinite() || !beta.allFinite())
        throw std::invalid_argument("incidence_null_unit_scores: y, X_null and beta must be finite");
    check_binary(y, "incidence_null_unit_scores");
    const Eigen::VectorXd eta = X_null.cols() > 0 ? Eigen::VectorXd(X_null * beta) : Eigen::VectorXd::Zero(n);
    Eigen::VectorXd r(n), mu(n);
    if (!(zero_tol >= 0.0)) throw std::invalid_argument("incidence_null_unit_scores: zero_tol must be >= 0");
    int n_boundary = 0, n_zeroed = 0;
    for (int i = 0; i < n; ++i) {
        bool on_bound = false;
        double m = 0.0;
        r[i] = unit_score(link, y[i], eta[i], &m, &on_bound);
        mu[i] = m;
        if (on_bound) ++n_boundary;
    }
    if (!r.allFinite()) throw std::runtime_error("incidence_null_unit_scores: non-finite scores at the null fit");
    // The null fit's own score, before the separated units are zeroed (it is what an interior MLE sets to 0).
    const Eigen::VectorXd null_score = X_null.cols() > 0 ? Eigen::VectorXd(X_null.transpose() * r) : Eigen::VectorXd(0);
    for (int i = 0; i < n; ++i) if (r[i] != 0.0 && std::abs(r[i]) < zero_tol) { r[i] = 0.0; ++n_zeroed; }
    return edi::ResultMap()
        .set("unit_scores", r)
        .set("mu", mu)
        .set("eta", eta)
        .set("n_boundary", n_boundary)
        .set("n_zeroed", n_zeroed)
        .set("null_score", null_score);
}

// The KK conditional-logistic one-likelihood class (InferenceIncidKKCondLogitOneLik) on its null stacked design
// (kk_stacked_null_design_cpp(): pair rows [0 | x_a - x_b] in a fixed orientation, a the pair's lower-indexed unit;
// reservoir rows [1 | x_i]; the intercept column only when there is a reservoir). A discordant pair's conditional
// likelihood P(y_a = 1 | y_a + y_b = 1) = expit(s_k beta_T + (x_a - x_b)' beta), s_k = w_a - w_b, is at beta_T = 0 the
// same for either orientation, so the null fit does not depend on w; its score of beta_T is s_k (y_a - expit(eta_k)),
// written per unit as r_a = y_a - expit(eta_k), r_b = -r_a (w_a r_a + w_b r_b = s_k (y_a - expit(eta_k))). A
// concordant pair carries no information (its conditional likelihood is 1): both units score 0. A reservoir unit gets
// its logistic residual y_i - expit(eta_i). unit_a / unit_b 0-based, unit_b = -1 on reservoir rows. Returns
// unit_scores, row_scores (0 on concordant pair rows) and the row-use indicator `informative` (discordant pair rows
// and reservoir rows: the rows the null fit uses). Row scores with |s| < zero_tol are set to 0, as in
// incidence_null_unit_scores_internal() (separated rows).
edi::ResultMap kk_clogit_null_unit_scores_internal(const Eigen::Ref<const Eigen::MatrixXd>& X_stack,
                                                   const Eigen::Ref<const Eigen::VectorXd>& y,
                                                   const std::vector<int>& unit_a,
                                                   const std::vector<int>& unit_b,
                                                   const Eigen::Ref<const Eigen::VectorXd>& beta,
                                                   double zero_tol) {
    using edi_rand_score_incidence::expit;
    if (!(zero_tol >= 0.0)) throw std::invalid_argument("kk_clogit_null_unit_scores: zero_tol must be >= 0");
    const int rows = static_cast<int>(X_stack.rows());
    const int n = static_cast<int>(y.size());
    if (static_cast<int>(unit_a.size()) != rows || static_cast<int>(unit_b.size()) != rows)
        throw std::invalid_argument("kk_clogit_null_unit_scores: unit_a and unit_b must have one entry per row of X_stack");
    if (X_stack.cols() != beta.size())
        throw std::invalid_argument("kk_clogit_null_unit_scores: beta must have one entry per column of X_stack");
    if (!X_stack.allFinite() || !y.allFinite() || !beta.allFinite())
        throw std::invalid_argument("kk_clogit_null_unit_scores: X_stack, y and beta must be finite");
    edi_rand_score_incidence::check_binary(y, "kk_clogit_null_unit_scores");
    const Eigen::VectorXd eta = X_stack.cols() > 0 ? Eigen::VectorXd(X_stack * beta) : Eigen::VectorXd::Zero(rows);
    Eigen::VectorXd row_scores = Eigen::VectorXd::Zero(rows);
    Eigen::VectorXd informative = Eigen::VectorXd::Zero(rows);
    Eigen::VectorXd r = Eigen::VectorXd::Zero(n);
    for (int k = 0; k < rows; ++k) {
        const int a = unit_a[k], b = unit_b[k];
        if (a < 0 || a >= n || b >= n) throw std::invalid_argument("kk_clogit_null_unit_scores: unit index out of range");
        if (b >= 0) {
            if (y[a] == y[b]) continue;
            informative[k] = 1.0;
            row_scores[k] = y[a] - expit(eta[k]);
            if (std::abs(row_scores[k]) < zero_tol) row_scores[k] = 0.0;
            r[a] += row_scores[k];
            r[b] -= row_scores[k];
        } else {
            informative[k] = 1.0;
            row_scores[k] = y[a] - expit(eta[k]);
            if (std::abs(row_scores[k]) < zero_tol) row_scores[k] = 0.0;
            r[a] += row_scores[k];
        }
    }
    return edi::ResultMap().set("unit_scores", r).set("row_scores", row_scores).set("informative", informative);
}

#ifndef EDI_CORE_ONLY
// v1.1.0-TODO-300: thin wrapper of incidence_null_unit_scores_internal().
// [[Rcpp::export]]
List incidence_null_unit_scores_cpp(std::string link, const Rcpp::NumericVector& y, const Rcpp::NumericMatrix& X_null,
                                    const Rcpp::NumericVector& beta, double zero_tol = 1e-6) {
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    Eigen::Map<const Eigen::MatrixXd> map_X(X_null.begin(), X_null.rows(), X_null.cols());
    Eigen::Map<const Eigen::VectorXd> map_b(beta.begin(), beta.size());
    edi::ResultMap res;
    try {
        res = incidence_null_unit_scores_internal(link, map_y, map_X, map_b, zero_tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

// v1.1.0-TODO-300: thin wrapper of kk_clogit_null_unit_scores_internal(); unit_a / unit_b 1-based as
// kk_stacked_null_design_cpp() returns them (unit_b = 0 on reservoir rows).
// [[Rcpp::export]]
List kk_clogit_null_unit_scores_cpp(const Rcpp::NumericMatrix& X_stack, const Rcpp::NumericVector& y,
                                    const Rcpp::IntegerVector& unit_a, const Rcpp::IntegerVector& unit_b,
                                    const Rcpp::NumericVector& beta, double zero_tol = 1e-6) {
    Eigen::Map<const Eigen::MatrixXd> map_X(X_stack.begin(), X_stack.rows(), X_stack.cols());
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    Eigen::Map<const Eigen::VectorXd> map_b(beta.begin(), beta.size());
    std::vector<int> ua(unit_a.size()), ub(unit_b.size());
    for (R_xlen_t k = 0; k < unit_a.size(); ++k) ua[k] = unit_a[k] - 1;
    for (R_xlen_t k = 0; k < unit_b.size(); ++k) ub[k] = unit_b[k] - 1;
    edi::ResultMap res;
    try {
        res = kk_clogit_null_unit_scores_internal(map_X, map_y, ua, ub, map_b, zero_tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}
#endif // EDI_CORE_ONLY
